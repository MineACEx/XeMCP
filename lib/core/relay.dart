import 'signature_guard.dart';
import 'app_locale.dart';
import 'api_client.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_settings.dart';
import 'auth_service.dart';
import 'native_bridge.dart';
import 'privileged.dart';
import 'rust_bridge.dart';

class DeviceRelay extends ChangeNotifier {
  static final instance = DeviceRelay._();
  DeviceRelay._();
  static const bridge = MethodChannel('com.xehttp.mcp/native');
  String status = 'MCP 中继未接入';
  bool online = false;
  String? requestId, requestName;
  String? pairId, pairLabel;
  final _seen = <String>{};
  final noticeQueue = <Map<String, String>>[];
  final _seenNotices = <String>{};

  void _enqueueNotice(Map<String, dynamic> msg) {
    final id = (msg['id'] ?? '').toString();
    if (id.isEmpty || _seenNotices.contains(id)) return;
    _seenNotices.add(id);
    if (_seenNotices.length > 64) _seenNotices.remove(_seenNotices.first);
    final kind = (msg['kind'] ?? 'notice').toString();
    noticeQueue.add({
      'id': id,
      'title': (msg['title'] ?? '').toString(),
      'body': (msg['body'] ?? '').toString(),
      'kind': kind == 'ban' || kind == 'kick' ? kind : 'notice',
    });
    notifyListeners();
  }
  String last = '';
  int waitSeconds = 20;
  DateTime? deadline;
  String _historyKey = '';
  final history = <Map<String, String>>[];
  Future<void> _loadLocal(UserSession session, int epoch) async {
    final key = serverKey(
      session.serverUrl,
      'approval_log_v1_${session.userId}_${session.deviceId}',
    );
    final raw = await NativeBridge.getPref(key);
    final seconds = int.tryParse(
      await NativeBridge.getPref('approval_wait') ?? '',
    );
    if (epoch != _epoch) return;
    _historyKey = key;
    waitSeconds = (seconds ?? 20).clamp(5, 120);
    try {
      for (final row in (jsonDecode(raw ?? '[]') as List).take(200)) {
        history.add(Map<String, String>.from(row));
      }
    } catch (_) {}
    notifyListeners();
    await _connect(session, epoch, 0);
  }

  void saveWait(int seconds) {
    waitSeconds = seconds.clamp(5, 120);
    unawaited(NativeBridge.setPref('approval_wait', waitSeconds.toString()));
    if (online) _sendWs({'type': 'approval_wait', 'seconds': waitSeconds});
    notifyListeners();
  }

  void _record(String action, String result, String client) {
    if (_historyKey.isEmpty) return;
    history.insert(0, {
      'action': action,
      'result': result,
      'client': client,
      'time': DateTime.now().toString().substring(0, 19),
    });
    if (history.length > 200) history.removeLast();
    unawaited(NativeBridge.setPref(_historyKey, jsonEncode(history)));
    notifyListeners();
  }

  WebSocket? _socket;
  int _epoch = 0;
  Timer? _retry, _heartbeat, _pairTimer;
  Completer<String>? _decision;
  void _status(String label, bool connected) {
    status = label;
    online = connected;
    notifyListeners();
  }

  void resolve(String id, bool allow) {
    if (requestId == id && _decision?.isCompleted == false) {
      _decision!.complete(allow ? 'ALLOW' : 'DENIED');
    }
  }

  void stop() {
    _epoch++;
    history.clear();
    noticeQueue.clear();
    _seenNotices.clear();
    _historyKey = "";
    deadline = null;
    _retry?.cancel();
    _heartbeat?.cancel();
    _clearPairing();
    if (requestId != null) resolve(requestId!, false);
    _socket?.close();
    _socket = null;
    online = false;
    status = 'MCP 中继已断开';
    last = '';
  }

  void start(UserSession session) {
    stop();
    if (session.deviceToken.isEmpty ||
        !session.serverUrl.startsWith('https://')) {
      return;
    }
    bridge.setMethodCallHandler((call) async {
      if (call.method == 'decision') {
        final id = call.arguments['id'];
        final allow = call.arguments['allow'] == true;
        if (pairId != null && id == pairId) {
          unawaited(resolvePairing(pairId!, allow));
        } else {
          resolve(id, allow);
        }
      }
    });
    unawaited(_loadLocal(session, _epoch));
  }

  Future<void> _connect(UserSession session, int epoch, int attempt) async {
    if (epoch != _epoch) return;
    _status('正在连接 MCP 中继', false);
    WebSocket? socket;
    HttpClient? transport;
    try {
      final uri = Uri.parse(session.serverUrl)
          .replace(scheme: 'wss', path: '/device/connect');
      transport = serverClient(session.serverUrl);
      final ws = await WebSocket.connect(
        uri.toString(),
        customClient: transport,
        headers: {
          'Authorization': 'Bearer ${session.deviceToken}',
          'X-Device-ID': session.deviceId,
        },
        compression: CompressionOptions.compressionOff,
      ).timeout(const Duration(seconds: 12));
      socket = ws;
      if (epoch != _epoch) {
        await ws.close();
        return;
      }
      _socket = ws;
      _heartbeat = Timer.periodic(const Duration(seconds: 20), (_) {
        if (ws.readyState == WebSocket.open) ws.add('{"type":"ping"}');
      });
      await for (final raw in ws.timeout(const Duration(seconds: 52))) {
        if (epoch != _epoch) break;
        if (raw is! String || raw.length > 4096) break;
        final msg = jsonDecode(raw) as Map<String, dynamic>;
        if (msg['type'] == 'ready') {
          attempt = 0;
          _sendWs({'type': 'approval_wait', 'seconds': waitSeconds});
          _status('MCP 已连接', true);
        } else if (msg['type'] == 'pair' && online) {
          final pid = msg['id'];
          if (pid is String && RegExp(r'^[0-9a-f]{32}$').hasMatch(pid)) {
            unawaited(
              _handlePair(
                ws,
                pid,
                (msg['label'] ?? '').toString().trim(),
                epoch,
              ),
            );
          }
        } else if (msg['type'] == 'call' && online) {
          unawaited(_handle(ws, msg, epoch));
        } else if (msg['type'] == 'notice') {
          _enqueueNotice(msg);
        }
      }
    } catch (_) {
      // Network changes and suspended apps resume through the retry loop.
    } finally {
      socket?.close();
      transport?.close(force: true);
      if (epoch == _epoch) {
        _heartbeat?.cancel();
        _socket = null;
        _clearPairing();
        if (requestId != null) resolve(requestId!, false);
        _status('MCP 已断开 · 自动重连中', false);
        _retry = Timer(
          Duration(seconds: 1 << min(attempt, 5)),
          () => _connect(session, epoch, attempt + 1),
        );
      }
    }
  }

  String _controlPolicy(bool paired) {
    final write = PermissionSettings.instance.writePolicy;
    if (write == 'deny') return 'deny';
    if (!paired) return 'confirm';
    return write;
  }

  Future<void> _dismissPairNotification() async {
    try {
      await bridge.invokeMethod('dismissPair');
    } catch (_) {}
  }

  void _sendWs(Map<String, dynamic> payload) {
    final ws = _socket;
    if (ws != null && ws.readyState == WebSocket.open) {
      ws.add(jsonEncode(payload));
    }
  }

  void _clearPairing() {
    _pairTimer?.cancel();
    _pairTimer = null;
    if (pairId != null || pairLabel != null) {
      pairId = null;
      pairLabel = null;
      notifyListeners();
      unawaited(_dismissPairNotification());
    }
  }

  Future<void> _handlePair(
    WebSocket ws,
    String id,
    String label,
    int epoch,
  ) async {
    if (epoch != _epoch || ws != _socket) return;
    if (pairId != null) {
      _sendWs({'type': 'pair', 'id': id, 'allow': false});
      return;
    }
    pairId = id;
    pairLabel = label;
    notifyListeners();
    _pairTimer?.cancel();
    _pairTimer = Timer(const Duration(seconds: 26), () {
      if (pairId == id) {
        _record('控制端配对', '已超时', label);
        _clearPairing();
      }
    });
    try {
      await bridge.invokeMethod('notifyPair', {
        'id': id,
        'label': label,
        'strings': {
          'title': AppLocale.instance.t('pair_title'),
          'desc': AppLocale.instance.t('pair_body', args: {'label': label}),
          'deny': AppLocale.instance.t('pair_deny'),
          'allow': AppLocale.instance.t('pair_allow'),
        },
      });
    } catch (_) {}
  }

  /// Answers the currently shown pairing request (from the in-app dialog or
  /// the notification action).
  Future<void> resolvePairing(String id, bool allow) async {
    if (pairId != id) return;
    if (allow && kReleaseMode) {
      allow = await SignatureGuard.verify();
      if (pairId != id) return;
    }
    _record('控制端配对', allow ? '已允许' : '已拒绝', pairLabel ?? '');
    pairId = null;
    pairLabel = null;
    _pairTimer?.cancel();
    _pairTimer = null;
    _sendWs({'type': 'pair', 'id': id, 'allow': allow});
    notifyListeners();
    await _dismissPairNotification();
  }

  Future<void> _handle(
    WebSocket ws,
    Map<String, dynamic> msg,
    int epoch,
  ) async {
    final id = msg['id'], name = msg['name'];
    final paired = msg['paired'] == true;
    if (id is! String || !RegExp(r'^[0-9a-f]{32}$').hasMatch(id)) return;
    final health = name == 'get_device_health';
    final args = msg['arguments'] as Map? ?? {};
    final flash = name == 'set_flashlight';
    final note = name == 'send_notification';
    final modules = name == 'list_modules';
    final shell = name == 'shell';
    final copyIn = name == 'copy_to_sandbox';
    final copyOut = name == 'copy_from_sandbox';
    final copyTool = copyIn || copyOut;
    const reads = {
      'get_memory': '内存用量',
      'get_storage': '存储空间',
      'get_display': '屏幕参数',
      'get_power': '省电和温控状态',
      'get_network': '网络类型',
      'get_clock': '系统时间',
      'get_audio': '音量状态',
      'get_capabilities': '应用能力',
    };
    const writes = {
      'set_media_volume': ('percent', '媒体音量（%）'),
      'set_brightness': ('percent', '屏幕亮度（%）'),
      'vibrate': ('milliseconds', '振动（毫秒）'),
      'open_settings': ('page', '打开系统设置'),
      'open_timer': ('seconds', '打开计时器（秒）'),
      'open_alarm': ('time', '打开闹钟'),
      'open_calendar': ('title', '新建日历草稿'),
    };
    final write = writes[name];
    final read = reads[name];
    final value = write == null ? null : args[write.$1];
    final control = flash || note || write != null;
    if (read == null &&
        !control &&
        !health &&
        !modules &&
        !shell &&
        !copyTool &&
        name != 'get_status') {
      return;
    }
    if (flash && args['enabled'] is! bool) return;
    if (note &&
        (args['message'] is! String ||
            (args['message'] as String).runes.length > 120)) {
      return;
    }
    if (shell) {
      final cmd = args['command'];
      if (cmd is! String ||
          cmd.trim().isEmpty ||
          cmd.length > 500 ||
          cmd.contains('\u0000')) {
        return;
      }
    }
    if (copyIn) {
      final src = args['source'];
      if (src is! String ||
          !src.startsWith('/') ||
          src.length > 500 ||
          src.contains('\u0000')) {
        return;
      }
    }
    if (copyOut) {
      final src = args['source'];
      final target = args['target'];
      if (src is! String ||
          src.isEmpty ||
          src.length > 500 ||
          src.startsWith('/') ||
          src.contains('\u0000') ||
          src.split('/').contains('..')) {
        return;
      }
      if (target is! String ||
          !target.startsWith('/') ||
          target.length > 500 ||
          target.contains('\u0000')) {
        return;
      }
    }
    if (_seen.contains(id)) return;
    _seen.add(id);
    if (_seen.length > 256) _seen.remove(_seen.first);
    if (requestId != null) return;
    final title =
        read ??
        (write != null
            ? '${write.$2}：$value${name.toString().startsWith("open_") ? "（请在应用内允许）" : ""}'
            : flash
            ? (args['enabled'] == true ? '打开手电筒' : '关闭手电筒')
            : note
            ? '发送通知：${args["message"]}'
            : shell
            ? '执行 Shell 命令：${_clipText(args["command"] as String, 80)}'
            : copyIn
            ? '复制真实文件到沙箱：${_clipText(args["source"] as String, 80)}'
            : copyOut
            ? '写回真实文件：${_clipText(args["source"] as String, 40)} → ${_clipText(args["target"] as String, 60)}'
            : modules
            ? '扫描已授权目录中的模块信息'
            : health
            ? '设备健康信息'
            : '设备状态');
    String resolvePolicy() {
      if (copyTool) return 'confirm';
      if (shell) {
        if (PermissionSettings.instance.sandboxEnabled) {
          return PermissionSettings.instance.sandboxPolicy == 'silent'
              ? 'silent'
              : 'notify';
        }
        return PermissionSettings.instance.adminPolicy;
      }
      return control
          ? _controlPolicy(paired)
          : PermissionSettings.instance.readPolicy == "deny"
          ? "deny"
          : modules
          ? 'confirm'
          : PermissionSettings.instance.readPolicy;
    }

    final policy = resolvePolicy();
    final client = (msg['client'] ?? '').toString();
    final temporaryUntil = msg['temporaryUntil'] as int?;
    final seconds = msg['wait'] is int
        ? (msg['wait'] as int).clamp(temporaryUntil == null ? 5 : 1, 120)
        : waitSeconds;
    final answer = <String, dynamic>{'id': id};
    try {
      var result = 'USER_DENIED';
      var denyMessage = '';
      if (policy == 'deny') {
        result = 'POLICY_DENIED';
        denyMessage = '本机审批策略禁止了该操作';
      } else if (policy == 'confirm') {
        requestId = id;
        deadline = DateTime.now().add(Duration(seconds: seconds));
        requestName = client.isEmpty ? title : '$client · $title';
        final waiter = Completer<String>();
        _decision = waiter;
        notifyListeners();
        try {
          await bridge.invokeMethod('notifyRead', {
            'strings': notificationText(title, seconds),
            'id': id,
            'health': health,
            'ask': true,
            'seconds': seconds,
            'operation': control || modules || read != null || shell || copyTool
                ? title
                : null,
          });
          result = await waiter.future.timeout(
            Duration(seconds: seconds),
            onTimeout: () => 'TIMEOUT',
          );
          if (result == 'TIMEOUT') {
            denyMessage = '等待确认超时';
          } else if (result != 'ALLOW') {
            denyMessage = '用户拒绝了该操作';
          }
        } finally {
          deadline = null;
          requestId = null;
          requestName = null;
          _decision = null;
          notifyListeners();
          await bridge.invokeMethod('dismissRead');
        }
      } else if (policy == 'silent') {
        result = 'ALLOW';
      } else if (policy == 'notify') {
        if (await bridge.invokeMethod<bool>('notifyRead', {
              'strings': notificationText(title, null),
              'id': id,
              'health': health,
              'ask': false,
              'operation':
                  control || modules || read != null || shell || copyTool
                  ? title
                  : null,
            }) ==
            true) {
          result = 'ALLOW';
        } else {
          result = 'POLICY_DENIED';
          denyMessage = '通知权限未开启，无法发送执行通知';
        }
      }
      if (epoch != _epoch || ws != _socket) return;
      if (result == 'ALLOW' && kReleaseMode && !await SignatureGuard.verify()) {
        result = 'POLICY_DENIED';
      }
      if (epoch != _epoch || ws != _socket) return;
      if (temporaryUntil != null &&
          DateTime.now().millisecondsSinceEpoch >= temporaryUntil * 1000) {
        result = 'TIMEOUT';
        denyMessage = '等待确认超时';
      }
      if (result != 'ALLOW' || resolvePolicy() != policy) {
        answer['error'] = result != 'ALLOW' ? result : 'POLICY_DENIED';
        if (result == 'ALLOW') {
          answer['message'] = '审批策略在执行前发生了变化';
        } else if (denyMessage.isNotEmpty) {
          answer['message'] = denyMessage;
        }
      } else if (write != null || read != null) {
        answer['data'] = await bridge.invokeMapMethod<String, dynamic>(
          'utility',
          {'name': name, 'value': value},
        );
      } else if (control) {
        final ok = await bridge.invokeMethod<bool>(
          flash ? 'flash' : 'postMessage',
          flash ? args['enabled'] : args['message'],
        );
        if (ok == true) {
          answer['data'] = {'accepted': true};
        } else {
          answer['error'] = 'FAILED';
        }
      } else if (shell) {
        final command = args['command'] as String;
        final sandbox = PermissionSettings.instance.sandboxEnabled;
        GuardBlock? blocked;
        if (!sandbox) {
          final status = await Privileged.status();
          final root = status['root'];
          final shizuku = status['shizuku'];
          final tier = (root is Map && root['granted'] == true)
              ? 'root'
              : (shizuku is Map && shizuku['granted'] == true)
              ? 'shizuku'
              : null;
          if (tier != null) blocked = RustCore.guardCommand(command, tier);
        }
        if (blocked != null) {
          answer['error'] = blocked.code;
          answer['message'] = blocked.message;
        } else {
          try {
            final res = await bridge.invokeMapMethod<String, dynamic>(
              sandbox ? 'execSandbox' : 'execShell',
              {'command': command},
            );
            var out = (res?['stdout'] ?? '').toString();
            var err = (res?['stderr'] ?? '').toString();
            final outCut = out.length >= 32000;
            final errCut = err.length >= 32000;
            if (outCut) {
              out = '$out\n…（stdout 已截断，超过 32KB，可用 tail -c 32768 查看末尾）';
            }
            if (errCut) {
              err = '$err\n…（stderr 已截断，超过 32KB）';
            }
            answer['data'] = {
              'tier': res?['tier'] ?? (sandbox ? 'sandbox' : ''),
              'exitCode': res?['code'],
              'stdout': out,
              'stderr': err,
              'truncated': outCut || errCut,
            };
          } on PlatformException catch (e) {
            answer['error'] = e.code.isEmpty ? 'FAILED' : e.code;
            answer['message'] = e.message ?? '';
          }
        }
      } else if (copyIn) {
        try {
          final res = await bridge.invokeMapMethod<String, dynamic>(
            'copyToSandbox',
            {'source': args['source']},
          );
          answer['data'] = {'path': res?['path'], 'bytes': res?['bytes']};
        } on PlatformException catch (e) {
          answer['error'] = e.code.isEmpty ? 'FAILED' : e.code;
          answer['message'] = e.message ?? '';
        }
      } else if (copyOut) {
        GuardBlock? blocked;
        final status = await Privileged.status();
        final root = status['root'];
        final shizuku = status['shizuku'];
        final tier = (root is Map && root['granted'] == true)
            ? 'root'
            : (shizuku is Map && shizuku['granted'] == true)
            ? 'shizuku'
            : null;
        if (tier != null) {
          blocked = RustCore.guardWritePath(
            (args['target'] ?? '').toString(),
            tier,
          );
        }
        if (blocked != null) {
          answer['error'] = blocked.code;
          answer['message'] = blocked.message;
        } else {
          try {
            final res = await bridge.invokeMapMethod<String, dynamic>(
              'copyFromSandbox',
              {'source': args['source'], 'target': args['target']},
            );
            answer['data'] = {'target': res?['target'], 'bytes': res?['bytes']};
          } on PlatformException catch (e) {
            answer['error'] = e.code.isEmpty ? 'FAILED' : e.code;
            answer['message'] = e.message ?? '';
          }
        }
      } else if (modules) {
        answer['data'] = await bridge.invokeMapMethod<String, dynamic>(
          'listModules',
        );
      } else if (health) {
        answer['data'] = await bridge.invokeMapMethod<String, dynamic>(
          'health',
        );
      } else {
        final info = await NativeBridge.getDeviceInfo();
        answer['data'] = {
          for (final key in [
            'model',
            'manufacturer',
            'androidRelease',
            'androidSdk',
            'kernel',
            'versionName',
          ])
            key: info[key],
        };
      }
    } catch (_) {
      answer['error'] = 'FAILED';
    }
    if (epoch != _epoch || ws != _socket || ws.readyState != WebSocket.open) {
      return;
    }
    // Only store operation categories, never command arguments or notification bodies.
    final action = shell
        ? 'Shell 命令'
        : note
        ? '发送通知'
        : copyIn
        ? '复制到沙箱'
        : copyOut
        ? '写回文件'
        : title;
    last =
        '$action · ${switch (answer["error"]) {
          "DENIED" => "已拒绝",
          "USER_DENIED" => "已拒绝",
          "POLICY_DENIED" => "被策略拦截",
          "TIMEOUT" => "已超时",
          "PROTECTED_PATH" => "被保护拦截",
          "OBFUSCATED" => "被保护拦截",
          "FAILED" => "查询失败",
          "NO_TIER" => "未授权 ROOT/Shizuku",
          null => policy == "confirm" ? "已允许" : "自动允许",
          _ => "执行失败",
        }}';
    _record(action, last.split(' · ').last, client);
    ws.add(jsonEncode(answer));
  }
}

String _clipText(String value, int max) {
  final flat = value.replaceAll(RegExp(r'\s+'), ' ').trim();
  return flat.length <= max ? flat : '${flat.substring(0, max)}…';
}

Map<String, String> notificationText(String title, int? seconds) {
  final loc = AppLocale.instance;
  final operation = translateOperation(loc, title);
  return {
    'title': seconds == null
        ? 'XeMCP'
        : loc.t('ap_allow_name', args: {'name': operation}),
    'desc': seconds == null
        ? operation
        : "$operation · $seconds ${loc.t('秒后失效')}",
    'allow': loc.t('ap_allow_once'),
    'deny': loc.t('ap_deny'),
  };
}

import 'package:crypto/crypto.dart';

import 'app_locale.dart';

import 'dart:convert';

import 'api_client.dart';
import 'captcha.dart';
import 'native_bridge.dart';
import 'rust_bridge.dart';

class UserSession {
  UserSession({
    required this.serverUrl,
    required this.userId,
    required this.username,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
    required this.refreshExpiresAt,
    required this.deviceId,
    required this.deviceName,
    required this.deviceToken,
    required this.deviceRegisteredAt,
    this.deleteRequestedAt,
    this.scheduledDeleteAt,
  });

  final String serverUrl;
  final String userId;
  final String username;
  final String email;
  final String accessToken;
  final String refreshToken;
  final int accessExpiresAt;
  final int refreshExpiresAt;
  final String deviceId;
  final String deviceName;
  final String deviceToken;
  final int deviceRegisteredAt;
  final int? deleteRequestedAt;
  final int? scheduledDeleteAt;

  bool get deletionPending => deleteRequestedAt != null;

  UserSession copyWith({
    String? username,
    String? accessToken,
    String? refreshToken,
    int? accessExpiresAt,
    int? refreshExpiresAt,
    String? email,
    String? deviceName,
    bool clearDelete = false,
    int? deleteRequestedAt,
    int? scheduledDeleteAt,
  }) {
    return UserSession(
      serverUrl: serverUrl,
      userId: userId,
      username: username ?? this.username,
      email: email ?? this.email,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      accessExpiresAt: accessExpiresAt ?? this.accessExpiresAt,
      refreshExpiresAt: refreshExpiresAt ?? this.refreshExpiresAt,
      deviceId: deviceId,
      deviceName: deviceName ?? this.deviceName,
      deviceToken: deviceToken,
      deviceRegisteredAt: deviceRegisteredAt,
      deleteRequestedAt: clearDelete
          ? null
          : (deleteRequestedAt ?? this.deleteRequestedAt),
      scheduledDeleteAt: clearDelete
          ? null
          : (scheduledDeleteAt ?? this.scheduledDeleteAt),
    );
  }

  Map<String, dynamic> toJson() => {
    'serverUrl': serverUrl,
    'userId': userId,
    'username': username,
    'email': email,
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'accessExpiresAt': accessExpiresAt,
    'refreshExpiresAt': refreshExpiresAt,
    'deviceId': deviceId,
    'deviceName': deviceName,
    'deviceToken': deviceToken,
    'deviceRegisteredAt': deviceRegisteredAt,
    'deleteRequestedAt': deleteRequestedAt,
    'scheduledDeleteAt': scheduledDeleteAt,
  };

  static UserSession fromJson(Map<String, dynamic> json) => UserSession(
    serverUrl: json['serverUrl'] as String,
    userId: json['userId'] as String,
    username: json['username'] as String,
    email: (json['email'] as String?) ?? '',
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
    accessExpiresAt: json['accessExpiresAt'] as int,
    refreshExpiresAt: json['refreshExpiresAt'] as int,
    deviceId: json['deviceId'] as String,
    deviceName: json['deviceName'] as String,
    deviceToken: json['deviceToken'] as String,
    deviceRegisteredAt: json['deviceRegisteredAt'] as int,
    deleteRequestedAt: json['deleteRequestedAt'] as int?,
    scheduledDeleteAt: json['scheduledDeleteAt'] as int?,
  );
}

class AuthService {
  AuthService({ApiClient? api}) : api = api ?? ApiClient();

  final ApiClient api;

  String get _sessionKey => serverKey(api.baseUrl, 'session_v1');
  static const _originKey = 'api_origin_v1';
  // Match only the retired official origin, never redirect custom-server accounts.
  static bool _legacyOrigin(String value) {
    final h = sha256.convert(utf8.encode(value)).toString();
    return h ==
            'dd2322ee67a2e4f6c965cafac0f724efcf2ee0fdcf640ddec304bc25d418f564' ||
        h == '75d1998668c053c07ae64dfca728ec4f7864b45d76251d0f0b06ba16cf4d5908';
  }
  static Future<void> loadOrigin() async {
    final raw = await NativeBridge.secureGet(_originKey);
    if (raw == null) return;
    try {
      _instance = AuthService(
        api: ApiClient(
          baseUrl: _legacyOrigin(raw)
              ? kDefaultApiBaseUrl
              : normalizeServer(raw),
        ),
      );
    } on FormatException {
      return;
    }
  }

  static Future<void> selectOrigin(String raw) async {
    final origin = normalizeServer(raw);
    await NativeBridge.secureSet(_originKey, origin);
    if (await NativeBridge.secureGet(_originKey) != origin) {
      throw StateError(AppLocale.instance.t('无法保存服务器'));
    }
    Captcha.invalidate();
    _instance = AuthService(api: ApiClient(baseUrl: origin));
  }

  Future<void> archive(UserSession session) async {
    await _withAuth(session, (token) => api.archiveSettings(token));
  }

  String get _deviceIdKey => serverKey(api.baseUrl, 'device_id_v1');

  static AuthService? _instance;
  static AuthService get instance => _instance ??= AuthService();

  Future<T> _withCaptcha<T>(
    Future<T> Function(Map<String, String> captcha) action,
  ) async {
    var captcha = await Captcha.acquire(api);
    try {
      return await action(captcha);
    } on ApiException catch (e) {
      if (!e.code.startsWith('CAPTCHA_')) rethrow;
      Captcha.invalidate();
      captcha = await Captcha.acquire(api, force: true);
      return await action(captcha);
    }
  }

  Future<void> sendEmailCode(String email, String purpose) async {
    await _withCaptcha((c) => api.sendEmailCode(email, purpose, c));
  }

  Future<UserSession> register({
    required String username,
    required String email,
    required String password,
    required String code,
  }) async {
    final data = await _withCaptcha(
      (c) => api.registerAccount(
        username: username,
        email: email,
        password: password,
        code: code,
        captcha: c,
      ),
    );
    return _completeAuth(data);
  }

  Future<UserSession> login({
    required String account,
    required String password,
  }) async {
    final data = await _withCaptcha((c) => api.login(account, password, c));
    return _completeAuth(data);
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _withCaptcha(
      (c) => api.resetPassword(
        email: email,
        code: code,
        newPassword: newPassword,
        captcha: c,
      ),
    );
  }

  Future<UserSession> _completeAuth(Map<String, dynamic> data) async {
    final user = data['user'] as Map<String, dynamic>;
    final tokens = data['tokens'] as Map<String, dynamic>;
    final accessToken = tokens['accessToken'] as String;
    final previousId = await NativeBridge.secureGet(_deviceIdKey);
    final deviceId = await _deviceId();
    final info = await NativeBridge.getDeviceInfo();
    final maker = (info['manufacturer'] ?? '').toString();
    final model = (info['model'] ?? '').toString();
    final fallbackName = [maker, model].where((s) => s.isNotEmpty).join(' ');
    final registration = await api.registerDevice(
      accessToken: accessToken,
      deviceId: deviceId,
      name: fallbackName.isEmpty
          ? AppLocale.instance.t('Android 设备')
          : fallbackName,
      info: info,
    );
    if (previousId != null &&
        previousId != deviceId &&
        _legacyUuidPattern.hasMatch(previousId)) {
      try {
        await api.deleteDevice(accessToken, previousId);
      } on ApiException {
        // Best effort cleanup of the old long-UUID device entry.
      }
    }
    final device =
        registration['device'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final session = UserSession(
      serverUrl: api.baseUrl,
      userId: user['id'] as String,
      username: user['username'] as String,
      email: (user['email'] as String?) ?? '',
      accessToken: accessToken,
      refreshToken: tokens['refreshToken'] as String,
      accessExpiresAt: tokens['accessExpiresAt'] as int,
      refreshExpiresAt: tokens['refreshExpiresAt'] as int,
      deviceId: deviceId,
      deviceName: (device['name'] as String?) ?? fallbackName,
      deviceToken: (registration['deviceToken'] as String?) ?? '',
      deviceRegisteredAt:
          (device['createdAt'] as int?) ??
          DateTime.now().millisecondsSinceEpoch ~/ 1000,
      deleteRequestedAt: user['deleteRequestedAt'] as int?,
      scheduledDeleteAt: user['scheduledDeleteAt'] as int?,
    );
    await _saveSession(session);
    return session;
  }

  static final RegExp _shortIdPattern = RegExp(r'^[a-z0-9]{12}$');
  static final RegExp _legacyUuidPattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  Future<String> _deviceId() async {
    final existing = await NativeBridge.secureGet(_deviceIdKey);
    if (existing != null && _shortIdPattern.hasMatch(existing)) return existing;
    final fresh = RustCore.newDeviceId() ?? ApiClient.fallbackShortDeviceId();
    await NativeBridge.secureSet(_deviceIdKey, fresh);
    return fresh;
  }

  /// Returns the stored session when it is still usable, refreshing the access
  /// token if it has expired. Returns null if there is no valid session.
  Future<UserSession?> tryRestore() async {
    final raw = await NativeBridge.secureGet(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    UserSession session;
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      var migrated = false;
      if (api.baseUrl == kDefaultApiBaseUrl &&
          _legacyOrigin(data['serverUrl'] as String)) {
        data['serverUrl'] = kDefaultApiBaseUrl;
        migrated = true;
      }
      session = UserSession.fromJson(data);
      if (migrated) await _saveSession(session);
    } catch (_) {
      return null;
    }
    if (session.serverUrl != api.baseUrl) return null;
    if (session.deviceName == 'OnePlus PLZ110') {
      final info = await NativeBridge.getDeviceInfo();
      if (info['manufacturer'] == 'REDMI' && info['model'] == 'K90') {
        session = session.copyWith(deviceName: 'REDMI K90');
        await _saveSession(session);
      }
    }
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (session.accessExpiresAt > nowSeconds + 60) return session;
    try {
      return await _refreshSession(session);
    } on ApiException {
      return null;
    }
  }

  Future<UserSession> _refreshSession(UserSession session) async {
    try {
      final data = await api.refresh(session.refreshToken);
      final tokens = data['tokens'] as Map<String, dynamic>;
      final updated = session.copyWith(
        accessToken: tokens['accessToken'] as String,
        refreshToken: tokens['refreshToken'] as String,
        accessExpiresAt: tokens['accessExpiresAt'] as int,
        refreshExpiresAt: tokens['refreshExpiresAt'] as int,
      );
      await _saveSession(updated);
      return updated;
    } on ApiException catch (e) {
      if (e.code == 'USER_DISABLED') {
        await _clearSession();
        rethrow;
      }
      if (e.code == 'INVALID_REFRESH' ||
          e.code == 'REFRESH_EXPIRED' ||
          e.statusCode == 401) {
        await _clearSession();
        throw ApiException(
          'SESSION_EXPIRED',
          AppLocale.instance.t('登录已过期，请重新登录'),
          statusCode: 401,
        );
      }
      rethrow;
    }
  }

  Future<(T, UserSession)> _withAuth<T>(
    UserSession session,
    Future<T> Function(String accessToken) action,
  ) async {
    if (session.serverUrl != api.baseUrl) {
      throw StateError(AppLocale.instance.t('服务器与会话不匹配'));
    }
    var current = session;
    final nowSeconds = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    if (current.accessExpiresAt <= nowSeconds + 30) {
      current = await _refreshSession(current);
    }
    try {
      final result = await action(current.accessToken);
      return (result, current);
    } on ApiException catch (e) {
      if (e.statusCode != 401) rethrow;
      current = await _refreshSession(current);
      final result = await action(current.accessToken);
      return (result, current);
    }
  }

  UserSession _applyUser(UserSession session, Map<String, dynamic> user) {
    final requested = user['deleteRequestedAt'] as int?;
    return session.copyWith(
      username: user['username'] as String?,
      email: (user['email'] as String?) ?? session.email,
      clearDelete: requested == null,
      deleteRequestedAt: requested,
      scheduledDeleteAt: user['scheduledDeleteAt'] as int?,
    );
  }

  Future<(Map<String, dynamic>, UserSession)> manageRelay(
    UserSession session,
    bool revoke,
    bool control,
  ) => _withAuth(
    session,
    (token) => api.manageRelay(token, session.deviceId, revoke, control),
  );

  Future<(Map<String, dynamic>, UserSession)> temporaryRelay(
    UserSession session,
    int? seconds,
  ) => _withAuth(
    session,
    (token) => api.temporaryRelay(token, session.deviceId, seconds),
  );
  Future<(Map<String, dynamic>, UserSession)> relayStatus(
    UserSession session,
  ) => _withAuth(session, (token) => api.relayStatus(token, session.deviceId));

  Future<(Map<String, dynamic>, UserSession)> pullUserSettings(
    UserSession session,
  ) => _withAuth(session, (token) => api.getUserSettings(token));

  Future<(List<Map<String, dynamic>>, UserSession)> fetchMyNotices(
    UserSession session,
  ) => _withAuth(session, (token) async {
    final data = await api.getMyNotices(token);
    return [
      for (final e in (data['items'] as List? ?? const []))
        Map<String, dynamic>.from(e as Map),
    ];
  });

  Future<UserSession> pushUserSettings(
    UserSession session,
    Map<String, dynamic> settings,
  ) async {
    final (_, updated) = await _withAuth(session, (token) async {
      await api.putUserSettings(token, settings);
      return <String, dynamic>{};
    });
    return updated;
  }

  Future<UserSession> unpairRelay(
    UserSession session, {
    String? controller,
  }) async {
    final (_, updated) = await _withAuth(session, (token) async {
      await api.unpairRelay(token, session.deviceId, controller: controller);
      return <String, dynamic>{};
    });
    return updated;
  }

  Future<UserSession> refreshMe(UserSession session) async {
    final (result, updated) = await _withAuth(
      session,
      (token) => api.me(token),
    );
    final user = result['user'] as Map<String, dynamic>;
    final next = _applyUser(updated, user);
    await _saveSession(next);
    return next;
  }

  Future<UserSession> sendChangeEmailCode(
    UserSession session,
    String email,
  ) async {
    final (_, updated) = await _withCaptcha(
      (captcha) => _withAuth(
        session,
        (token) => api.sendChangeEmailCode(token, email, captcha),
      ),
    );
    return updated;
  }

  Future<UserSession> changeUsername(
    UserSession session,
    String username,
  ) async {
    final (result, updated) = await _withAuth(
      session,
      (token) => api.changeUsername(token, username),
    );
    final next = _applyUser(updated, result['user'] as Map<String, dynamic>);
    await _saveSession(next);
    return next;
  }

  Future<UserSession> changeEmail(
    UserSession session,
    String email,
    String code,
  ) async {
    final (result, updated) = await _withCaptcha(
      (captcha) => _withAuth(
        session,
        (token) => api.changeEmail(token, email, code, captcha),
      ),
    );
    final user = result['user'] as Map<String, dynamic>;
    final next = _applyUser(updated, user);
    await _saveSession(next);
    return next;
  }

  Future<UserSession> requestDelete(UserSession session) async {
    final (result, updated) = await _withAuth(
      session,
      (token) => api.requestDelete(token),
    );
    final next = updated.copyWith(
      deleteRequestedAt: result['deleteRequestedAt'] as int?,
      scheduledDeleteAt: result['scheduledDeleteAt'] as int?,
    );
    await _saveSession(next);
    return next;
  }

  Future<UserSession> cancelDelete(UserSession session) async {
    final (_, updated) = await _withAuth(
      session,
      (token) => api.cancelDelete(token),
    );
    final next = updated.copyWith(clearDelete: true);
    await _saveSession(next);
    return next;
  }

  Future<void> logout(UserSession session) async {
    if (session.serverUrl != api.baseUrl) return;
    try {
      await api.logout(session.accessToken);
    } on ApiException {
      // Best effort: always clear local session even if the server is unreachable.
    }
    await _clearSession();
  }

  Future<void> _saveSession(UserSession session) =>
      NativeBridge.secureSet(_sessionKey, jsonEncode(session.toJson()));

  Future<void> _clearSession() => NativeBridge.secureRemove(_sessionKey);
}

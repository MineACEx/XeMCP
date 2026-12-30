import 'repository.dart';
import 'native_bridge.dart';
import 'official_roots.dart';
import 'app_locale.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

const String kDefaultApiBaseUrl = 'https://23.238.32.200:8443';

final _officialTls = SecurityContext(withTrustedRoots: false)
  ..setTrustedCertificatesBytes(utf8.encode(officialRoots));

HttpClient serverClient(String base) {
  final origin = normalizeServer(base);
  final client = HttpClient(
    context: origin == kDefaultApiBaseUrl ? _officialTls : null,
  );
  client.connectionTimeout = const Duration(seconds: 10);
  return client;
}

String serverLabel(String origin) =>
    origin == kDefaultApiBaseUrl ? AppLocale.instance.t('官方服务器') : origin;

String normalizeServer(String value) {
  final raw = value.trim();
  final u = Uri.tryParse(raw);
  if (u == null ||
      u.scheme != 'https' ||
      u.host.isEmpty ||
      u.userInfo.isNotEmpty ||
      u.authority.contains('@') ||
      u.hasQuery ||
      u.hasFragment ||
      (u.path.isNotEmpty && u.path != '/') ||
      u.port < 1 ||
      u.port > 65535 ||
      raw.contains(RegExp(r'[\s\\]'))) {
    throw FormatException(AppLocale.instance.t('请输入 HTTPS 服务器地址，可带端口，不含路径或凭据'));
  }
  return u.origin;
}

String serverKey(String base, String key) => base == kDefaultApiBaseUrl
    ? key
    : '${key}_${base64Url.encode(utf8.encode(base))}';

class ApiException implements Exception {
  ApiException(this.code, this.message, {this.statusCode = 0});

  final String code;
  final String message;
  final int statusCode;

  @override
  String toString() => 'ApiException($code, $statusCode): $message';
}

class ApiClient {
  ApiClient({this.baseUrl = kDefaultApiBaseUrl});

  final String baseUrl;

  Future<Map<String, dynamic>> manageRelay(
    String token,
    String device,
    bool revoke,
    bool control,
  ) => _request(
    revoke ? 'DELETE' : 'POST',
    '/v1/relay/$device?scope=${control ? 'control' : 'read'}',
    bearer: token,
  );

  Future<Map<String, dynamic>> temporaryRelay(
    String token,
    String device,
    int? seconds,
  ) {
    if (seconds != null && (seconds < 30 || seconds > 1800)) {
      throw RangeError.range(seconds, 30, 1800);
    }
    final query = seconds == null
        ? 'scope=cancel_temporary'
        : 'scope=temporary&seconds=$seconds';
    return _request('POST', '/v1/relay/$device?$query', bearer: token);
  }

  Future<Map<String, dynamic>> relayStatus(String token, String device) =>
      _request('GET', '/v1/relay/$device', bearer: token);

  Future<Map<String, dynamic>> getUserSettings(String token) =>
      _request('GET', '/api/v1/me/settings', bearer: token);

  Future<Map<String, dynamic>> getMyNotices(String token) =>
      _request('GET', '/api/v1/me/notices', bearer: token);

  Future<Map<String, dynamic>> putUserSettings(
    String token,
    Map<String, dynamic> settings,
  ) => _request(
    'PUT',
    '/api/v1/me/settings',
    bearer: token,
    body: {'settings': settings},
  );

  Future<void> unpairRelay(
    String token,
    String device, {
    String? controller,
  }) async {
    final suffix = controller == null
        ? ''
        : '?controller=${Uri.encodeQueryComponent(controller)}';
    await _request('POST', '/v1/relay/$device/unpair$suffix', bearer: token);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? bearer,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final client = serverClient(baseUrl);
    try {
      final uri = Uri.parse(baseUrl).resolve(path);
      if (uri.origin != Uri.parse(baseUrl).origin || uri.userInfo.isNotEmpty) {
        throw const FormatException('Invalid API origin');
      }
      final request = await client.openUrl(method, uri).timeout(timeout);
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      if (bearer != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $bearer');
      }
      if (body != null) {
        final bytes = utf8.encode(jsonEncode(body));
        request.contentLength = bytes.length;
        request.add(bytes);
      }
      final response = await request.close().timeout(timeout);
      final text = await utf8.decodeStream(response).timeout(timeout);

      Map<String, dynamic>? decoded;
      try {
        final parsed = jsonDecode(text);
        if (parsed is Map<String, dynamic>) decoded = parsed;
      } catch (_) {
        decoded = null;
      }
      if (decoded == null) {
        throw ApiException(
          'BAD_RESPONSE',
          AppLocale.instance.t('服务器返回了无法解析的响应'),
          statusCode: response.statusCode,
        );
      }
      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          decoded['ok'] == true) {
        final data = decoded['data'];
        return data is Map<String, dynamic> ? data : <String, dynamic>{};
      }
      final error = decoded['error'];
      if (error is Map) {
        throw ApiException(
          (error['code'] ?? 'UNKNOWN').toString(),
          (error['message'] ?? AppLocale.instance.t('请求失败')).toString(),
          statusCode: response.statusCode,
        );
      }
      throw ApiException(
        'HTTP_${response.statusCode}',
        "${AppLocale.instance.t('请求失败')} (${response.statusCode})",
        statusCode: response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('TIMEOUT', AppLocale.instance.t('连接服务器超时，请检查网络'));
    } on HandshakeException {
      throw ApiException(
        'NETWORK_ERROR',
        AppLocale.instance.t('安全连接失败，无法验证服务器证书'),
      );
    } on SocketException {
      throw ApiException(
        'NETWORK_ERROR',
        AppLocale.instance.t('err_NETWORK_ERROR'),
      );
    } on HttpException {
      throw ApiException(
        'NETWORK_ERROR',
        AppLocale.instance.t('err_NETWORK_ERROR'),
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> fetchCaptcha() =>
      _request('GET', '/api/v1/captcha/challenge');

  Future<Map<String, dynamic>> sendEmailCode(
    String email,
    String purpose,
    Map<String, String> captcha,
  ) => _request(
    'POST',
    '/api/v1/auth/email-code',
    body: {'email': email, 'purpose': purpose, 'captcha': captcha},
  );

  Future<Map<String, dynamic>> registerAccount({
    required String username,
    required String email,
    required String password,
    required String code,
    required Map<String, String> captcha,
  }) => _request(
    'POST',
    '/api/v1/auth/register',
    body: {
      'username': username,
      'email': email,
      'password': password,
      'code': code,
      'captcha': captcha,
    },
  );

  Future<Map<String, dynamic>> login(
    String account,
    String password,
    Map<String, String> captcha,
  ) => _request(
    'POST',
    '/api/v1/auth/login',
    body: {'account': account, 'password': password, 'captcha': captcha},
  );

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required Map<String, String> captcha,
  }) => _request(
    'POST',
    '/api/v1/auth/reset-password',
    body: {
      'email': email,
      'code': code,
      'newPassword': newPassword,
      'captcha': captcha,
    },
  );

  Future<Map<String, dynamic>> refresh(String refreshToken) => _request(
    'POST',
    '/api/v1/auth/refresh',
    body: {'refreshToken': refreshToken},
  );

  Future<void> archiveSettings(String token) async {
    await _request(
      'POST',
      '/api/v1/me/settings/archive',
      bearer: token,
      timeout: const Duration(seconds: 5),
    );
  }

  Future<void> logout(String accessToken) async {
    await _request('POST', '/api/v1/auth/logout', bearer: accessToken);
  }

  Future<Map<String, dynamic>> me(String accessToken) =>
      _request('GET', '/api/v1/me', bearer: accessToken);

  Future<Map<String, dynamic>> sendChangeEmailCode(
    String accessToken,
    String email,
    Map<String, String> captcha,
  ) => _request(
    'POST',
    '/api/v1/me/email-code',
    bearer: accessToken,
    body: {'email': email, 'captcha': captcha},
  );

  Future<Map<String, dynamic>> changeUsername(String token, String username) =>
      _request(
        'POST',
        '/api/v1/me/username',
        bearer: token,
        body: {'username': username},
      );

  Future<Map<String, dynamic>> changeEmail(
    String accessToken,
    String email,
    String code,
    Map<String, String> captcha,
  ) => _request(
    'POST',
    '/api/v1/me/email',
    bearer: accessToken,
    body: {'email': email, 'code': code, 'captcha': captcha},
  );

  Future<Map<String, dynamic>> requestDelete(String accessToken) =>
      _request('POST', '/api/v1/me/delete', bearer: accessToken);

  Future<Map<String, dynamic>> cancelDelete(String accessToken) =>
      _request('POST', '/api/v1/me/delete/cancel', bearer: accessToken);

  Future<void> deleteDevice(String accessToken, String deviceId) async {
    await _request('DELETE', '/api/v1/devices/$deviceId', bearer: accessToken);
  }

  Future<Map<String, dynamic>> registerDevice({
    required String accessToken,
    required String deviceId,
    required String name,
    required Map<String, dynamic> info,
  }) => _request(
    'POST',
    '/api/v1/devices/register',
    bearer: accessToken,
    body: {
      'deviceId': deviceId,
      'name': name,
      'model': info['model'] ?? '',
      'manufacturer': info['manufacturer'] ?? '',
      'androidSdk': info['androidSdk'] ?? 0,
      'androidRelease': info['androidRelease'] ?? '',
      'appVersion': info['versionName'] ?? '',
      'abis': info['abis'] ?? const <String>[],
    },
  );

  static List<Map<String, dynamic>> parseNews(String raw) {
    final rows = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    if (rows.length > 200 ||
        rows.any(
          (r) =>
              r['title'] is! String ||
              r['body'] is! String ||
              r['publishedAt'] is! int,
        )) {
      throw const FormatException();
    }
    return rows.toList();
  }

  Future<List<Map<String, dynamic>>?> savedNews() async {
    if (baseUrl != kDefaultApiBaseUrl) return null;
    try {
      final raw = await NativeBridge.getPref('news.github.v1');
      return raw == null ? null : parseNews(raw);
    } catch (_) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> news() async {
    if (baseUrl != kDefaultApiBaseUrl) return _customNews();
    final cached = await savedNews();
    final now = DateTime.now().millisecondsSinceEpoch;
    final stamp =
        int.tryParse(await NativeBridge.getPref('news.checked') ?? '') ?? 0;
    if (cached != null && now >= stamp && now - stamp < 900000) return cached;
    final sources = GitHubSources.file('news.json');
    for (final source in sources) {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 3);
      try {
        return await _fetchNews(
          client,
          source,
          cached,
          now,
        ).timeout(const Duration(seconds: 6));
      } catch (_) {
        if (source == sources.last && cached == null) rethrow;
      } finally {
        client.close(force: true);
      }
    }
    return cached!;
  }

  Future<List<Map<String, dynamic>>> _fetchNews(
    HttpClient client,
    Uri uri,
    List<Map<String, dynamic>>? cached,
    int now,
  ) async {
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    final key = 'news.etag.${uri.host}';
    final tag = await NativeBridge.getPref('news.source') == uri.host
        ? await NativeBridge.getPref(key)
        : null;
    if (cached != null && tag != null && tag.isNotEmpty) {
      request.headers.set('If-None-Match', tag);
    }
    final response = await request.close().timeout(const Duration(seconds: 10));
    if (response.statusCode == 304 && cached != null) {
      await NativeBridge.setPref('news.checked', now.toString());
      return cached;
    }
    if (response.statusCode != 200) throw const FormatException();
    final bytes = <int>[];
    await for (final part in response.timeout(const Duration(seconds: 8))) {
      bytes.addAll(part);
      if (bytes.length > 524288) throw const FormatException();
    }
    final raw = utf8.decode(bytes);
    final items = parseNews(raw);
    await NativeBridge.setPref('news.github.v1', raw);
    await NativeBridge.setPref('news.source', uri.host);
    await NativeBridge.setPref(key, response.headers.value('etag') ?? '');
    await NativeBridge.setPref('news.checked', now.toString());
    return items;
  }

  Future<List<Map<String, dynamic>>> _customNews() async {
    final data = await _request('GET', '/api/v1/news');
    final items = data['items'];
    if (items is List) {
      return items
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return const [];
  }

  static const String _idAlphabet = '0123456789abcdefghjkmnpqrstvwxyz';

  /// 12-char device id used only when the Rust core is unavailable.
  static String fallbackShortDeviceId() {
    final rng = Random.secure();
    return List.generate(12, (_) => _idAlphabet[rng.nextInt(32)]).join();
  }
}

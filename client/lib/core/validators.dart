import 'app_locale.dart';

class Validators {
  Validators._();

  static final RegExp username = RegExp(r'^[A-Za-z0-9_.-]{3,32}$');
  static final RegExp email = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp code = RegExp(r'^\d{6}$');

  static bool isStrongPassword(String password) {
    if (password.length < 8 || password.length > 128) return false;
    final hasUpper = password.contains(RegExp(r'[A-Z]'));
    final hasLower = password.contains(RegExp(r'[a-z]'));
    final hasSymbol = password.contains(RegExp(r'[^A-Za-z0-9]'));
    return hasUpper && hasLower && hasSymbol;
  }

  /// Returns a user-facing error, or null when the password is acceptable.
  static String? passwordError(String password, {bool requireStrong = true}) {
    if (password.length < 8 || password.length > 128) {
      return AppLocale.instance.t('密码长度需为 8-128 位');
    }
    if (requireStrong && !isStrongPassword(password)) {
      return AppLocale.instance.t('密码需同时包含大写字母、小写字母和符号');
    }
    return null;
  }
}

import 'package:flutter/widgets.dart';

import 'app_locale.dart';
import 'validators.dart';

String? passwordErrorText(
  BuildContext context,
  String password, {
  bool requireStrong = true,
}) {
  if (password.length < 8 || password.length > 128) {
    return tr(context, 'val_password_short');
  }
  if (requireStrong && !Validators.isStrongPassword(password)) {
    return tr(context, 'val_password_weak');
  }
  return null;
}

import 'package:flutter/widgets.dart';

import '../../core/app_locale.dart';

String policyLabel(BuildContext context, String policy) {
  final key = switch (policy) {
    'silent' => 'policy_silent',
    'notify' => 'policy_notify',
    'confirm' => 'policy_confirm',
    _ => 'policy_deny',
  };
  return tr(context, key);
}

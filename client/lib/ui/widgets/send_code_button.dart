import 'button_hold.dart';
import 'type_weight.dart';

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../core/app_locale.dart';

/// "获取验证码" text button with a 60s resend countdown.
class SendCodeButton extends StatefulWidget {
  const SendCodeButton({super.key, required this.onSend});

  /// Should throw on failure; the countdown only starts when it completes.
  final Future<void> Function() onSend;

  @override
  State<SendCodeButton> createState() => _SendCodeButtonState();
}

class _SendCodeButtonState extends State<SendCodeButton> {
  int _remaining = 0;
  bool _sending = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handle() async {
    if (_remaining > 0 || _sending) return;
    setState(() => _sending = true);
    var ok = true;
    try {
      await widget.onSend();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (ok) _remaining = 60;
    });
    if (!ok) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _remaining--;
        if (_remaining <= 0) timer.cancel();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final blue = CupertinoColors.activeBlue.resolveFrom(context);
    final disabled = _remaining > 0 || _sending;
    return ButtonHold(
      enabled: !disabled,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: Size.zero,
        onPressed: disabled ? null : _handle,
        child: _sending
            ? CupertinoActivityIndicator(radius: 7, color: blue)
            : Text(
                _remaining > 0
                    ? trArgs(context, 'resend_in', {'s': '$_remaining'})
                    : tr(context, 'send_code'),
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: disabled
                      ? CupertinoColors.tertiaryLabel.resolveFrom(context)
                      : blue,
                ).withAppWeight(context),
              ),
      ),
    );
  }
}

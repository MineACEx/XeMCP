import 'widgets/type_weight.dart';
import '../core/app_locale.dart';
import 'widgets/scroll_collapse_page.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

enum LegalDoc { terms, disclaimer }

class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.doc});

  final LegalDoc doc;

  String get _title => doc == LegalDoc.terms ? '用户协议' : '免责声明';

  List<(String, String)> get _sections {
    if (doc == LegalDoc.terms) {
      return const [
        ('一、服务说明', 'XeMCP（“本应用”）配合云端中继服务，让你在 AI 客户端中查询本人设备的状态，并在你明确授权后执行受控操作。'),
        (
          '二、账号与设备',
          '你需要妥善保管账号、密码及设备令牌。通过你的账号或已注册设备令牌发起的操作，视为你本人的行为。如发现令牌泄露，请立即在应用内重新注册设备或轮换令牌。',
        ),
        (
          '三、授权与权限',
          '本应用提供沙箱、Shizuku（ADB）与 ROOT 三档能力。是否接入更高档位完全由你在设备上自行决定；你可以随时撤销授权、断开云端连接或吊销设备令牌。',
        ),
        (
          '四、使用规范',
          '你承诺仅对本人拥有或已获得合法授权的设备使用本应用，不得将其用于侵犯他人隐私、破坏计算机信息系统、绕过安全机制或其他违反法律法规的用途。',
        ),
        (
          '五、数据说明',
          '账号密码仅以加盐哈希形式保存在服务端；设备令牌在服务端仅保存不可逆摘要，明文只保存在你的设备上。云端审计日志仅记录操作时间、设备、工具名与结果状态，不记录令牌与密码。',
        ),
        ('六、协议变更与终止', '我们可能根据功能变化更新本协议并在应用内提示。如不同意更新后的条款，请停止使用并注销设备接入。'),
      ];
    }
    return const [
      ('一、按现状提供', '本应用及云端中继服务按“现状”提供，不作任何明示或默示的担保，包括但不限于适销性、特定用途适用性与不侵权担保。'),
      (
        '二、高权限操作风险',
        '接入 Shizuku（ADB）或 ROOT 等高权限后，相关操作可能修改系统设置、应用权限或数据。由此产生的数据丢失、系统异常、保修失效或账号风险由你自行承担，请谨慎授权。',
      ),
      (
        '三、审批与确认',
        '云端中继仅转发请求并校验令牌，写入、删除及高危操作是否执行，以设备本地的审批策略与你的确认为准。请勿将设备令牌交给不受信任的第三方，也不要为来路不明的请求点击“允许”。',
      ),
      (
        '四、AI 指令风险',
        'AI 客户端生成的指令可能存在错误或误解你的意图。执行前请核对审批通知中的请求方、工具名与目标对象；对不确定的操作请选择拒绝。',
      ),
      (
        '五、服务中断',
        '因不可抗力、网络故障、第三方服务异常或你自身配置不当造成的服务中断或损失，开发者不承担责任，但会尽合理努力保障服务的安全与可用。',
      ),
      ('六、合法使用', '请勿将本应用用于任何非法用途。一经发现滥用行为，我们有权暂停或终止相关账号与设备的接入。'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final label = CupertinoColors.label.resolveFrom(context);
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final tertiary = CupertinoColors.tertiaryLabel.resolveFrom(context);
    return ScrollCollapsePage(
      title: tr(context, _title),
      back: true,
      children: [
        if (!AppLocale.instance.resolved.startsWith('zh'))
          Text(tr(context, '服务条款译文仅供参考')),
        for (final (heading, body) in _sections) ...[
          Text(
            tr(context, heading),
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w600,
              color: label,
            ).withAppWeight(context),
          ),
          const SizedBox(height: 6),
          Text(
            tr(context, body),
            style: TextStyle(
              fontSize: 14.5,
              height: 1.55,
              color: secondary,
            ).withAppWeight(context),
          ),
          const SizedBox(height: 18),
        ],
        const SizedBox(height: 4),
        Text(
          tr(context, '最后更新：2026-12-26'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: tertiary,
          ).withAppWeight(context),
        ),
      ],
    );
  }
}

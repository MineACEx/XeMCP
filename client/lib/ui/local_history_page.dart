import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;

import '../core/app_locale.dart';
import '../core/local_history.dart';
import 'widgets/glass.dart';
import 'widgets/g2_shape.dart';
import 'widgets/inset_section.dart';
import 'widgets/scroll_collapse_page.dart';

String decisionText(BuildContext context, Decision d) =>
    tr(context, switch (d) {
      Decision.allowed => '已允许',
      Decision.denied => '已拒绝',
      Decision.blocked => '通知权限未开启，无法发送执行通知',
      Decision.failed => '执行失败',
    });

Future<bool?> askLocal(BuildContext context, String title) =>
    showCupertinoDialog<bool>(
      context: context,
      builder: (c) => CupertinoAlertDialog(
        title: Text(title),
        actions: [
          for (final allow in [false, true])
            CupertinoDialogAction(
              onPressed: () => Navigator.pop(c, allow),
              child: Text(tr(c, allow ? '允许' : '拒绝')),
            ),
        ],
      ),
    );

class LocalHistoryPage extends StatefulWidget {
  const LocalHistoryPage({super.key});
  @override
  State<LocalHistoryPage> createState() => _HistoryState();
}

class _HistoryState extends State<LocalHistoryPage> {
  final input = TextEditingController();
  final focus = FocusNode();
  String query = '';
  late Future<List<LocalEntry>> items = LocalHistory.read();
  void search(String value) => setState(() => query = value);
  @override
  void dispose() {
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> clear() async {
    if (await askLocal(
          context,
          '${tr(context, "删除操作")} · ${tr(context, "审批历史")}',
        ) !=
        true)
      return;
    await LocalHistory.clear();
    if (mounted) setState(() => items = LocalHistory.read());
  }

  @override
  Widget build(BuildContext context) {
    final hint = tr(context, '搜索审批历史');
    return Stack(
      children: [
        FutureBuilder<List<LocalEntry>>(
          future: items,
          builder: (context, snapshot) {
            final entries = snapshot.data ?? [];
            final rows = <Widget>[];
            for (final row in entries) {
              final title = tr(context, '发送通知');
              final result = decisionText(context, row.decision);
              if (row.matches(query, '$title $result'))
                rows.add(
                  SettingRow(
                    title: title,
                    subtitle: '$result · ${row.time}',
                    showChevron: false,
                  ),
                );
            }
            return ScrollCollapsePage(
              title: tr(context, '审批历史'),
              back: true,
              children: [
                if (snapshot.hasError)
                  CupertinoButton(
                    onPressed: () =>
                        setState(() => items = LocalHistory.read()),
                    child: Text(tr(context, 'load_failed_retry')),
                  )
                else if (!snapshot.hasData)
                  const CupertinoActivityIndicator()
                else if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(36),
                    child: Text(tr(context, '暂无审批记录')),
                  )
                else
                  InsetCard(children: rows),
                if (entries.isNotEmpty && query.isEmpty)
                  CupertinoButton(
                    onPressed: clear,
                    child: Text(tr(context, '删除操作')),
                  ),
                const SizedBox(height: 108),
              ],
            );
          },
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
          child: SafeArea(
            top: false,
            child: CardCorners.isModern(context)
                ? ListenableBuilder(
                    listenable: Listenable.merge([focus, input]),
                    builder: (context, _) {
                      final ink = CupertinoColors.label.resolveFrom(context);
                      final active = focus.hasFocus;
                      return TextFieldTapRegion(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: active ? 1 : 0),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : Duration(milliseconds: active ? 340 : 260),
                          curve: const Cubic(.22, .72, .16, 1),
                          builder: (context, t, _) => lg.LiquidGlassLayer(
                            settings: glassSettings(context),
                            child: lg.LiquidGlassBlendGroup(
                              blend: 18 * (1 - t),
                              child: SizedBox(
                                height: 50,
                                child: Stack(
                                  alignment: Alignment.centerRight,
                                  children: [
                                    if (t > 0)
                                      Positioned(
                                        right: 24 * (1 - t),
                                        child: IgnorePointer(
                                          ignoring: !active,
                                          child: Transform.scale(
                                            scale: .42 + .58 * t,
                                            child: lg.GlassButton.custom(
                                              width: 50,
                                              height: 50,
                                              shape: const lg.LiquidOval(),
                                              label: tr(context, '取消搜索'),
                                              onTap: () {
                                                input.clear();
                                                search('');
                                                focus.unfocus();
                                              },
                                              child: Icon(
                                                CupertinoIcons.xmark,
                                                size: 22,
                                                color: ink,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    Positioned(
                                      key: const ValueKey("search-field"),
                                      left: 0,
                                      right: 60 * t,
                                      child: lg.GlassSearchBar(
                                        controller: input,
                                        focusNode: focus,
                                        placeholder: hint,
                                        onChanged: search,
                                        height: 50,
                                        searchIconColor: ink,
                                        clearIconColor: ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : CupertinoSearchTextField(
                    placeholder: hint,
                    onChanged: search,
                  ),
          ),
        ),
      ],
    );
  }
}

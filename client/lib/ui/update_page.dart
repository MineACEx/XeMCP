import 'widgets/app_route.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../core/app_locale.dart';
import 'widgets/inset_section.dart';
import 'widgets/scroll_collapse_page.dart';

const _words = {
  'zh_CN': '软件更新|检查更新|已是最新版本|下载并安装|更新内容',
  'zh_TW': '軟體更新|檢查更新|已是最新版本|下載並安裝|更新內容',
  'en': 'Software Update|Check for updates|Up to date|Download and install|What’s new',
  'ja': 'ソフトウェアアップデート|更新を確認|最新です|ダウンロードしてインストール|更新内容',
  'ko': '소프트웨어 업데이트|업데이트 확인|최신 버전입니다|다운로드 및 설치|변경 사항',
  'es': 'Actualización|Buscar actualizaciones|Al día|Descargar e instalar|Novedades',
  'fr': 'Mise à jour|Vérifier les mises à jour|À jour|Télécharger et installer|Nouveautés',
  'de': 'Softwareupdate|Nach Updates suchen|Aktuell|Laden und installieren|Neuerungen',
  'it': 'Aggiornamento|Verifica aggiornamenti|Aggiornato|Scarica e installa|Novità',
  'pt':
      'Atualização|Buscar atualizações|Atualizado|Baixar e instalar|Novidades',
  'ru': 'Обновление ПО|Проверить обновления|Актуальная версия|Загрузить и установить|Что нового',
  'tr': 'Yazılım güncelleme|Güncellemeleri denetle|Güncel|İndir ve yükle|Yenilikler',
  'id': 'Pembaruan|Periksa pembaruan|Versi terbaru|Unduh dan instal|Yang baru',
  'vi': 'Cập nhật|Kiểm tra cập nhật|Đã cập nhật|Tải về và cài đặt|Điểm mới',
  'ar': 'تحديث البرنامج|التحقق من التحديثات|محدّث|تنزيل وتثبيت|ما الجديد',
  'hi': 'सॉफ़्टवेयर अपडेट|अपडेट जाँचें|अप टू डेट|डाउनलोड और इंस्टॉल करें|नया क्या है',
};
String updateText(BuildContext context, int i) =>
    (_words[LocaleScope.of(context).resolved] ?? _words['en']!).split('|')[i];

class UpdatePage extends StatefulWidget {
  const UpdatePage({super.key});
  @override
  State<UpdatePage> createState() => _UpdateState();
}

class _UpdateState extends State<UpdatePage> {
  late final notes = rootBundle.loadString('changes.md');
  Animation<double>? entrance;
  bool ready = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    final animation = route is AppRoute ? route.entrance : route?.animation;
    if (ready) return;
    if (animation == null || animation.isCompleted) {
      ready = true;
      return;
    }
    if (animation != entrance) {
      entrance?.removeStatusListener(status);
      entrance = animation..addStatusListener(status);
    }
  }

  void status(AnimationStatus value) {
    if (value == AnimationStatus.completed && mounted) {
      entrance?.removeStatusListener(status);
      setState(() => ready = true);
    }
  }

  @override
  void dispose() {
    entrance?.removeStatusListener(status);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScrollCollapsePage(
    title: updateText(context, 4),
    back: true,
    children: [
      InsetCard(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: !ready
                ? const CupertinoActivityIndicator()
                : FutureBuilder<String>(
                    future: notes,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) return Text(tr(context, '执行失败'));
                      if (!snapshot.hasData)
                        return const CupertinoActivityIndicator();
                      return MarkdownBody(
                        data: snapshot.requireData,
                        imageBuilder: (_, _, _) => const SizedBox.shrink(),
                      );
                    },
                  ),
          ),
        ],
      ),
    ],
  );
}

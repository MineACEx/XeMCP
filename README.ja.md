<p align="center">
  <img src="docs/xemcp.svg" width="100%" alt="XeMCP">
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README.en.md">English</a> · <a href="README.ja.md">日本語</a>
</p>

<p align="center"><strong>AI で Android 端末の状態を確認し、操作はスマホで承認できます。</strong></p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk"><strong>APK</strong></a> · <a href="CHANGELOG.md"><strong>更新履歴</strong></a> · <a href="https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@23c25cdd07d34db34b7d8b9f1fca77b84fc21929/xemcp-skill.zip"><strong>スキル</strong></a> · <a href="client/"><strong>ソース</strong></a>
</p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Release v1.0.0" src="docs/badges/release.svg"></a>
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Android 13+" src="docs/badges/android.svg"></a>
  <a href="xemcp/SKILL.md"><img alt="MCP Streamable HTTP" src="docs/badges/mcp.svg"></a>
  <a href="LICENSE.md"><img alt="Apache License 2.0" src="docs/badges/license.svg"></a>
</p>

## Android スマホだけで AI に接続する

同じ Android 端末で [XeMCP 正式版](https://github.com/MineACEx/XeMCP/releases/latest) と AI アプリを使います。AI 側にはリモート MCP、または安全な認証情報で HTTPS リクエストを送りセッションを維持する機能が必要です。[XeMCP Local](client/) はオフラインで動作し、リモート接続先を提供しません。

### 1. トークンを発行する前に確認する

> パソコンを使わず Android で XeMCP に接続したいです。まず利用可能な XeMCP ツールを確認してください。未接続なら、接続先とクライアントトークンを安全に受け取り、Bearer 認証とセッション維持ができるか確認してください。アプリの安全な入力画面を開くか、場所を教えてください。チャットにはどちらも入力しません。

### 2. スマホで使える方法を選ぶ

| 利用できる機能 | 手順 |
| :-- | :-- |
| 認証情報の保管庫 | 可能なら XeMCP の接続設定に URL とトークンを別々の項目として保存します。 |
| 専用の接続設定のみ | 非公開の URL 欄と保護された Bearer 欄に分けて入力します。今回のみ使用できる場合は、保存せず次回再入力できます。 |
| チャット、添付、スキルのみ | トークンを発行せず、対応する Android アプリを使うか、端末上で情報を確認します。チャットやファイルには書き込まないでください。 |

**Muse** · [Meta の案内](https://www.meta.com/en-gb/help/superintelligence/1687253048996149/)ではカスタムコネクターと認証情報の保管庫を説明しています。作成を依頼し、保管庫がトークン専用なら URL は非公開の接続先欄に入力します。保存機能だけでは接続できるとは限りません。

**WorkBuddy** · Android 単体での XeMCP 対応は未確認です。[パソコン接続モード](https://www.workbuddy.cn/docs/workbuddyapp/features/Multidevice)ではスマホでパソコン側のコネクターを選択できますが、新規認証にはパソコンが必要です。

### 3. 2 項目を個別に入力する

正式版にログインし、ホーム画面の端末カードから MCP 接続を開きます。中継サービスとの接続を確認し、安全な入力画面に 1 項目ずつコピーします。

- **URL** · 末尾の `/mcp` を含む HTTPS 接続先全体を入力します。通信方式は `Streamable HTTP` です。
- **トークン** · 既存のクライアントトークンを使うか、初回のみ発行します。Bearer 専用欄にはトークンだけを入力し、URL に追加しないでください。端末トークンやパスワードは使えません。再発行すると他の接続にも影響します。

一時トークン（30 秒から 30 分）を推奨します。個別に失効できます。通常トークンの有効期間は 30 日です。再発行は同じ種類にのみ影響します。項目がない場合はアプリと中継サービスを更新するか、既存のトークンを使ってください。

### 4. 接続を確認する

> XeMCP の `get_status` だけを呼び出し、機種名と Android バージョンを教えてください。応答がなければ、どこで止まったか教えてください。

端末で接続元を確認してからペアリングを承認します。[スキル](xemcp/SKILL.md)の読み込みやツール一覧の取得だけでは端末の応答を確認できません。問題があれば[接続診断（中国語）](xemcp/SKILL.md#连接诊断)を参照してください。

## 端末での管理

承認画面ではタイムアウトの設定や履歴の検索ができます。接続元の一覧でセッションを展開すると、個別にペアリングを解除できます。設定画面ではテーマを調整したり、更新履歴を確認したりできます。

リモート操作には中継サービスとオンラインの端末が必要です。利用可能な機能は端末の権限によって異なります。トークンや接続先の完全な URL は公開しないでください。

## 公開範囲

現在は署名済み APK、[お知らせ](https://github.com/MineACEx/XeMCP/blob/main/news.json)、更新履歴、利用ガイドを配布しています。 [XeMCP Local](client/) は単独でビルドできる Android クライアントです。端末情報、権限設定、通知の承認、履歴検索、テーマ保存に対応し、端末名を処理する Rust ライブラリも公開しています。アカウント、リレー、サーバーの実装は非公開です。

[不具合報告](https://github.com/MineACEx/XeMCP/issues/new)には Android と XeMCP のバージョン、再現手順を記載してください。[安全上の注意](https://github.com/MineACEx/XeMCP/blob/main/SECURITY.md)もご確認ください。

## ライセンス

公開した独自のクライアント部品、文書、お知らせ、AI スキルには **Apache License 2.0** を適用します。

現在配布している APK と未公開のクライアントおよびサーバーのコードは対象外です。第三者の著作物にはそれぞれのライセンスが適用されます。

### Contributors

- [MineACEx](https://github.com/MineACEx)
- [ChatGPT](https://chatgpt.com/) · AI-assisted development
- [DeepSeek](https://www.deepseek.com/) · AI-assisted development

### テスター

- **Muse** · Meta AI

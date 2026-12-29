<p align="center">
  <img src="docs/xemcp.svg" width="100%" alt="XeMCP">
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README.en.md">English</a> · <a href="README.ja.md">日本語</a>
</p>

<p align="center"><strong>AI で Android 端末の状態を確認し、操作はスマホで承認できます。</strong></p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk"><strong>APK</strong></a> · <a href="CHANGELOG.md"><strong>更新履歴</strong></a> · <a href="https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@main/xemcp-skill.zip"><strong>スキル</strong></a> · <a href="client/"><strong>ソース</strong></a>
</p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Release v1.0.0" src="docs/badges/release.svg"></a>
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Android 13+" src="docs/badges/android.svg"></a>
  <a href="xemcp/SKILL.md"><img alt="MCP Streamable HTTP" src="docs/badges/mcp.svg"></a>
  <a href="LICENSE.md"><img alt="Apache License 2.0" src="docs/badges/license.svg"></a>
</p>

## バージョンを選ぶ

AI から端末に接続するには[正式版 APK](https://github.com/MineACEx/XeMCP/releases/latest) を使います。[XeMCP Local](client/) はアカウントもサーバーも不要で、リモート MCP の接続先は提供しません。

## Muse と WorkBuddy での接続

「クラウド MCP」というメニューを探す必要はありません。**コネクター**で任意の HTTPS 接続先を指定できるか、Bearer トークンを安全に扱えるか、セッションを維持できるかを確認します。

| クライアント | 確認方法 |
| :-- | :-- |
| **Muse（Meta AI）** | [Meta の案内](https://www.meta.com/en-gb/help/superintelligence/1687253048996149/)に従い、下の文例でカスタムコネクターの作成を依頼します。 |
| **WorkBuddy** | [コネクター管理画面](https://www.workbuddy.ai/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Connector)の右上でカスタムコネクターを探し、リモート HTTP と認証ヘッダーを設定できるか確認します。[開発者向け設定](https://open.workbuddy.cn/docs/connector)のすべてが画面に表示されるとは限りません。 |
| **その他** | Streamable HTTP と Bearer 認証、または安全な Authorization ヘッダーの設定に対応しているか確認します。 |

> XeMCP 用のカスタムコネクターを作り、指定した HTTPS 接続先に MCP リクエストを送り、Bearer トークンを安全に保存して Mcp-Session-Id を再利用できますか？ 対応状況と認証情報の入力場所を教えてください。チャットでトークンを求めたり、端末を操作したりしないでください。

<details>
<summary><strong>スキルやローカルコマンドしか使えない場合</strong></summary>

中国語の [SKILL.md](xemcp/SKILL.md) と [ZIP](https://github.com/MineACEx/XeMCP/raw/refs/heads/main/xemcp-skill.zip) は操作ガイドです。読み込んでも通信権限の付与やペアリングは行われません。ローカルの stdio コマンド欄には HTTPS の URL を入力できません。対応クライアントを使うか、認証情報とセッションを安全に管理できるコネクターを用意してください。トークンはチャットや URL、共有設定に書き込まないでください。

</details>

## 初回接続の確認

1. 正式版にログインし、ホーム画面の端末カードから MCP 接続を開きます。中継サービスへの接続を確認し、エンドポイント全体をコピーします。
2. コネクターの接続先に貼り付け、`Streamable HTTP` を選びます。`Bearer` 専用欄にはクライアントトークンだけを入力します。再発行すると他の接続にも影響します。
3. AI に読み取り専用の `get_status` を依頼し、端末にペアリング要求が届いたら接続元を確認します。機種名と Android バージョンが返ることを確認してください。ツール一覧だけでは端末の応答を確認できません。

接続できたら「電池残量と充電状態を教えて」と聞いてみてください。認証や接続に失敗した場合は[接続診断（中国語）](xemcp/SKILL.md#连接诊断)を参照してください。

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

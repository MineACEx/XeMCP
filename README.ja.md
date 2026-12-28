# XeMCP

[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md)

[![Release](https://img.shields.io/github/v/release/MineACEx/XeMCP-Releases?style=flat-square&color=1463ff)](https://github.com/MineACEx/XeMCP-Releases/releases/latest)
![Android](https://img.shields.io/badge/Android-13%2B-24855b?style=flat-square)
![MCP](https://img.shields.io/badge/MCP-Streamable_HTTP-555?style=flat-square)
[![License](https://img.shields.io/badge/License-See_terms-7055b5?style=flat-square)](LICENSE.md)

AI クライアントで Android 端末のバッテリー残量や空き容量を確認し、操作の許可を端末側で管理できます。

**[APK をダウンロード](https://github.com/MineACEx/XeMCP-Releases/releases/latest/download/XeMCP-Release.apk)** · [更新履歴（中国語・英語）](CHANGELOG.md) · [スキルを入手](https://cdn.jsdelivr.net/gh/MineACEx/XeMCP-Releases@main/xemcp-skill.zip) · [利用条件](LICENSE.md)

## 接続方法

1. XeMCP にログインし、ホーム画面の端末カードを開きます。MCP の中継接続を確認し、エンドポイント全体をコピーします。
2. AI クライアントにリモート MCP サーバーを追加します。接続方式は **Streamable HTTP**、認証は **Bearer** を選び、専用の認証欄にクライアントトークンを入力します。再発行すると、同じトークンを使う他の接続にも影響します。
3. 「スマホの電池残量と充電状態を教えて」と尋ねます。承認画面ではクライアント名と操作内容を確認してください。

[SKILL.md](https://raw.githubusercontent.com/MineACEx/XeMCP-Releases/main/xemcp/SKILL.md) を AI に添付するか、対応クライアントに ZIP をインポートできます。スキルは中国語の操作ガイドです。接続設定と認証は別途必要です。

## 端末での管理

承認画面ではタイムアウトの設定や履歴の検索ができます。接続元の一覧でセッションを展開すると、個別にペアリングを解除できます。設定画面ではテーマを調整したり、更新履歴を確認したりできます。

リモート操作には中継サービスとオンラインの端末が必要です。利用可能な機能は端末の権限によって異なります。トークンや接続先の完全な URL は公開しないでください。

## 公開範囲

現在は署名済み APK、[お知らせ](news.json)、更新履歴、利用ガイドを配布しています。将来はサーバーに依存しないクライアント機能の一部を公開する予定です。現時点でアプリとサーバーのソースコードは公開していません。各コンポーネントのライセンスは公開時に明記します。

[不具合報告](https://github.com/MineACEx/XeMCP-Releases/issues)には Android と XeMCP のバージョン、再現手順を記載してください。[安全上の注意](SECURITY.md)もご確認ください。

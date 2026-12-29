<p align="center">
  <img src="docs/xemcp.svg" width="100%" alt="XeMCP">
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README.en.md">English</a> · <a href="README.ja.md">日本語</a>
</p>

<p align="center"><strong>Check your Android phone’s status from an AI client. Approve actions on your phone.</strong></p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk"><strong>Download&nbsp;APK</strong></a> · <a href="CHANGELOG.md"><strong>Release&nbsp;notes</strong></a> · <a href="https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@main/xemcp-skill.zip"><strong>Skill</strong></a> · <a href="client/"><strong>Source</strong></a>
</p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Release v1.0.0" src="docs/badges/release.svg"></a>
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Android 13+" src="docs/badges/android.svg"></a>
  <a href="xemcp/SKILL.md"><img alt="MCP Streamable HTTP" src="docs/badges/mcp.svg"></a>
  <a href="LICENSE.md"><img alt="Apache License 2.0" src="docs/badges/license.svg"></a>
</p>

## Choose an edition

Use the [signed Android app](https://github.com/MineACEx/XeMCP/releases/latest) for remote access. [XeMCP Local](client/) runs without an account or server and provides no remote MCP endpoint.

## Connect Muse, WorkBuddy or another client

Look for **Connectors**. A menu called “Cloud MCP” is unnecessary. Check that your client can reach a custom HTTPS endpoint, send a Bearer token from secure storage and retain the MCP session.

| Client | Where to start |
| :-- | :-- |
| **Muse (Meta AI)** | [Meta describes custom connectors](https://www.meta.com/en-gb/help/superintelligence/1687253048996149/). Ask Muse to create one using the prompt below. Check the available authentication options before sharing any credentials. |
| **WorkBuddy** | In [connector management](https://www.workbuddy.ai/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Connector), look for **Custom connector**. Check for remote HTTP and authorization headers. The [developer configuration](https://open.workbuddy.cn/docs/connector) may expose options your interface lacks. |
| **Other clients** | Look for Streamable HTTP with Bearer authentication or secure injection of the Authorization header. |

> Can you create a custom connector for XeMCP, send MCP requests to a custom HTTPS endpoint, store a Bearer token securely and reuse Mcp-Session-Id? Tell me which features are available and where to enter credentials. Do not ask for secrets in chat or perform any phone actions.

<details>
<summary><strong>What if the client only accepts skills or local commands?</strong></summary>

The Chinese [SKILL.md](xemcp/SKILL.md) and [ZIP](https://github.com/MineACEx/XeMCP/raw/refs/heads/main/xemcp-skill.zip) explain the tools. Importing them grants no network access or pairing. A local stdio command field cannot run an HTTPS URL. Choose a compatible client or implement a connector that securely handles credentials and sessions. Never put tokens in chat, URLs or shared configuration.

</details>

## Verify the first connection

1. Sign in to the Android app. Open **This device → MCP connection**, check the relay and copy the entire endpoint.
2. Paste it into the connector’s server URL field. Choose `Streamable HTTP`. In a dedicated `Bearer` field, enter only the client token. Rotating it affects other clients.
3. Ask for a read-only `get_status` call. Review any pairing request on the phone. Verify the model and Android version in the response. Listing tools alone does not verify the phone connection.

Then try “How much battery is left, and is my phone charging?” See [connection diagnostics in Chinese](xemcp/SKILL.md#连接诊断) for authentication, session and pairing errors.

## On the phone

- Review requests, adjust timeouts and search approval history. Expand a controller’s sessions to unpair one.
- Preview blur and refraction in theme settings. Open **Settings → Software Update** for the installed version and its release notes.
- Remote access requires the relay and an online phone. Available tools depend on permissions. Grant Shizuku or ROOT access only when you understand the consequences.

## Repository scope

This repository distributes signed builds, [localized announcements](https://github.com/MineACEx/XeMCP/blob/main/news.json), release notes and client guidance. [XeMCP Local](client/) is a standalone Android client with device metrics, permission settings, notification decisions, searchable history and persistent appearance preferences. It includes a separate Rust device-name library. Account, relay and backend code remain private.

For [bug reports](https://github.com/MineACEx/XeMCP/issues/new), include the Android and XeMCP versions and steps to reproduce. Read [security guidance](https://github.com/MineACEx/XeMCP/blob/main/SECURITY.md) before sharing logs.

## License

Original client components, documentation, announcements and the AI skill in this repository use the **Apache License 2.0**.

This grant excludes the current APK and unpublished client and server code. Third-party materials retain their original licenses.

### Contributors

- [MineACEx](https://github.com/MineACEx)
- [ChatGPT](https://chatgpt.com/) · AI-assisted development
- [DeepSeek](https://www.deepseek.com/) · AI-assisted development

### Tester

- **Muse** · Meta AI

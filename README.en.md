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

## Connect your first client

1. Install XeMCP and sign in. Open the device card on the home screen. Under **MCP connection**, check that the relay is connected and copy the entire endpoint.
2. Add a remote **Streamable HTTP** MCP server in your AI client. Paste the endpoint and choose **Bearer** authentication. Enter the client token in the credentials field. Rotating a token affects other clients using it.
3. Ask “How much battery is left, and is my phone charging?” Review the client name and requested action on the phone before approving any pairing or operation.

You can attach [SKILL.md](https://github.com/MineACEx/XeMCP/raw/refs/heads/main/xemcp/SKILL.md?download=1) to a conversation or import the ZIP into a compatible client. The guide does not establish a connection or grant access. The included skill is in Chinese.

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

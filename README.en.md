# XeMCP

[简体中文](https://github.com/MineACEx/XeMCP/blob/main/README.md) · [English](https://github.com/MineACEx/XeMCP/blob/main/README.en.md) · [日本語](https://github.com/MineACEx/XeMCP/blob/main/README.ja.md)

[![Release v1.0.0](docs/badges/release.svg)](https://github.com/MineACEx/XeMCP/releases/latest)
[![Android 13+](docs/badges/android.svg)](https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk)
[![MCP Streamable HTTP](docs/badges/mcp.svg)](https://github.com/MineACEx/XeMCP/blob/main/xemcp/SKILL.md)
[![Apache License 2.0](docs/badges/license.svg)](https://github.com/MineACEx/XeMCP/blob/main/LICENSE.md)

Ask your AI client about your Android phone’s battery, storage or device status. Review requests and manage access on the phone.

**[Download the Android APK](https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk)** · [Release notes](https://github.com/MineACEx/XeMCP/blob/main/CHANGELOG.md) · [Download the skill](https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@main/xemcp-skill.zip)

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

<p align="center">
  <img src="docs/xemcp.svg" width="100%" alt="XeMCP">
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README.en.md">English</a> · <a href="README.ja.md">日本語</a>
</p>

<p align="center"><strong>Check your Android phone’s status from an AI client. Approve actions on your phone.</strong></p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk"><strong>Download&nbsp;APK</strong></a> · <a href="CHANGELOG.md"><strong>Release&nbsp;notes</strong></a> · <a href="https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@23c25cdd07d34db34b7d8b9f1fca77b84fc21929/xemcp-skill.zip"><strong>Skill</strong></a> · <a href="client/"><strong>Source</strong></a>
</p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Release v1.0.0" src="docs/badges/release.svg"></a>
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Android 13+" src="docs/badges/android.svg"></a>
  <a href="xemcp/SKILL.md"><img alt="MCP Streamable HTTP" src="docs/badges/mcp.svg"></a>
  <a href="LICENSE.md"><img alt="Apache License 2.0" src="docs/badges/license.svg"></a>
</p>

## Connect from an Android phone

Use the [signed XeMCP app](https://github.com/MineACEx/XeMCP/releases/latest) and your AI app on the same Android phone. XeMCP handles device requests and approvals. The AI app needs remote MCP support or secure HTTPS requests with session handling. [XeMCP Local](client/) works offline and provides no remote endpoint.

### 1. Ask before generating a token

> I want to use XeMCP from Android without a computer. Check for existing XeMCP tools first. Otherwise, can this session securely accept an endpoint and client token, use Bearer authentication and retain the MCP session? Open the app’s secure form or tell me where to find it on Android. If something is missing, explain what. Do not ask me to paste either value into chat.

### 2. Choose the option available on your phone

| Available feature | What to do |
| :-- | :-- |
| Secure credential store | If supported, save the full endpoint and client token in separate fields of one XeMCP connection. |
| No vault, but private connection settings | Enter the endpoint in the private server URL field and the token in the protected Bearer field. Choose session-only storage if available and re-enter it next time. |
| Only chat, attachments or skills | Do not generate a token. Use a compatible Android client or view device information locally. Keep both values out of chat, files and prompts. |

**Muse** · [Meta describes custom connectors and secure credential storage](https://www.meta.com/en-gb/help/superintelligence/1687253048996149/). Ask Muse to create a XeMCP connector. If the secure form accepts only a token, use the connector’s private URL field for the endpoint. Storage alone does not establish compatibility.

**WorkBuddy** · Check whether the Android session can connect independently. In [Connect to computer mode](https://www.workbuddy.cn/docs/workbuddyapp/features/Multidevice), mobile users select desktop connectors and must authorize new ones on the computer. Standalone Android support for XeMCP remains unverified.

### 3. Enter the two values separately

Sign in to the full app, open **This device → MCP connection** and confirm the relay is connected. Copy one value at a time into the secure form.

- **Server URL** · Copy the full HTTPS endpoint including the final `/mcp`. Select `Streamable HTTP` if asked.
- **Client token** · Reuse an existing client token or generate one for first use. Enter only the token in the dedicated Bearer field. Never append it to the URL or substitute a device token or password. Rotation affects other clients.

Prefer a temporary token (30 seconds to 30 minutes). It can be revoked separately. Standard tokens last 30 days. Reissuing one type leaves the other valid. If the option is missing, update the app and relay or use your existing token.

### 4. Verify the connection

> Call only XeMCP’s `get_status`. Report the phone model and Android version or explain where the request stopped.

Check the client name before approving pairing on the phone. Importing the [skill](xemcp/SKILL.md) or listing tools does not verify a device response. See [connection diagnostics in Chinese](xemcp/SKILL.md#连接诊断).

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

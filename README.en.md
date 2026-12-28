# XeMCP

[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md)

[![Release](https://img.shields.io/github/v/release/MineACEx/XeMCP-Releases?style=flat-square&color=1463ff)](https://github.com/MineACEx/XeMCP-Releases/releases/latest)
![Android](https://img.shields.io/badge/Android-13%2B-24855b?style=flat-square)
![MCP](https://img.shields.io/badge/MCP-Streamable_HTTP-555?style=flat-square)
[![License](https://img.shields.io/badge/License-See_terms-7055b5?style=flat-square)](LICENSE.md)

Ask your AI client about your Android phone’s battery, storage or device status. Review requests and manage access on the phone.

**[Download the Android APK](https://github.com/MineACEx/XeMCP-Releases/releases/latest/download/XeMCP-Release.apk)** · [Release notes](CHANGELOG.md) · [Download the skill](https://cdn.jsdelivr.net/gh/MineACEx/XeMCP-Releases@main/xemcp-skill.zip) · [Terms](LICENSE.md)

## Connect your first client

1. Install XeMCP and sign in. Open the device card on the home screen. Under **MCP connection**, check that the relay is connected and copy the entire endpoint.
2. Add a remote **Streamable HTTP** MCP server in your AI client. Paste the endpoint and choose **Bearer** authentication. Enter the client token in the credentials field. Rotating a token affects other clients using it.
3. Ask “How much battery is left, and is my phone charging?” Review the client name and requested action on the phone before approving any pairing or operation.

You can attach [SKILL.md](https://raw.githubusercontent.com/MineACEx/XeMCP-Releases/main/xemcp/SKILL.md) to a conversation or import the ZIP into a compatible client. The guide does not establish a connection or grant access. The included skill is in Chinese.

## On the phone

- Review requests, adjust timeouts and search approval history. Expand a controller’s sessions to unpair one.
- Preview blur and refraction in theme settings. Open **Settings → Software Update** for the installed version and its release notes.
- Remote access requires the relay and an online phone. Available tools depend on permissions. Grant Shizuku or ROOT access only when you understand the consequences.

## Repository scope

This repository distributes signed builds, [localized announcements](news.json), release notes and client guidance. We plan to publish selected client components that work independently of the server. No application or server source is published here yet. Each future component will specify its own license.

For [bug reports](https://github.com/MineACEx/XeMCP-Releases/issues), include the Android and XeMCP versions and steps to reproduce. Read [security guidance](SECURITY.md) before sharing logs.

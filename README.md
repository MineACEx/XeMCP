# XeMCP

[简体中文](README.md) · [English](README.en.md) · [日本語](README.ja.md)

[![Release](https://img.shields.io/github/v/release/MineACEx/XeMCP-Releases?style=flat-square&color=1463ff)](https://github.com/MineACEx/XeMCP-Releases/releases/latest)
![Android](https://img.shields.io/badge/Android-13%2B-24855b?style=flat-square)
![MCP](https://img.shields.io/badge/MCP-Streamable_HTTP-555?style=flat-square)
[![License](https://img.shields.io/badge/License-See_terms-7055b5?style=flat-square)](LICENSE.md)

用你熟悉的 AI 客户端查询 Android 手机的状态，并在手机上决定哪些操作可以执行。

**[下载 Android 安装包](https://github.com/MineACEx/XeMCP-Releases/releases/latest/download/XeMCP-Release.apk)** · [更新日志](CHANGELOG.md) · [下载 Skill](https://cdn.jsdelivr.net/gh/MineACEx/XeMCP-Releases@main/xemcp-skill.zip) · [使用与许可](LICENSE.md)

## 第一次连接

1. 在手机上安装 XeMCP，登录后点首页的 **本机设备**。在 **MCP 连接** 中确认中继已连接，复制完整端点。
2. 在支持远程 MCP 的 AI 客户端添加 **Streamable HTTP** 连接，粘贴端点，认证选择 **Bearer**。将客户端令牌填入专用凭据栏。已有令牌可以沿用，轮换会影响其他客户端。
3. 对 AI 说「看看手机还剩多少电，正在充电吗？」如果手机出现配对或审批请求，核对控制端和操作后再决定是否允许。

[单文件 SKILL.md](https://raw.githubusercontent.com/MineACEx/XeMCP-Releases/main/xemcp/SKILL.md) 可以直接作为附件交给 AI。支持技能导入的客户端也可以使用上方 ZIP。技能提供操作指南，连接和授权仍需单独配置。详见[配对与故障排查](xemcp/SKILL.md)。

## 手机上的控制

| 想做什么 | 在哪里操作 |
| --- | --- |
| 查看型号、电池、可用存储 | 在已连接的 AI 客户端发起只读查询 |
| 管理请求、调整超时、搜索记录 | 审批 |
| 停止某个客户端的访问 | 在控制端列表展开对应会话并解除配对 |
| 选择界面材质、预览模糊和折射 | 设置 → 主题 |
| 查看当前版本和更新说明 | 设置 → 软件更新 |

远程连接依赖中继和在线的手机。实际可用工具取决于手机授权和运行环境。仅在了解影响时授予 Shizuku 或 ROOT 权限。不要把令牌、完整端点或未脱敏日志发到聊天或公开议题。

## 仓库范围

这里提供签名安装包、[多语言首页公告](news.json)、更新日志和 AI 使用指南。计划逐步开放能独立于服务器运行的客户端组件。当前仓库尚未包含应用或服务端源码，未来开放范围和许可证会随相应组件公布。

[反馈问题](https://github.com/MineACEx/XeMCP-Releases/issues) 时请附 Android 版本、XeMCP 版本和复现步骤。提交前请先阅读[安全说明](SECURITY.md)。

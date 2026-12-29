<p align="center">
  <img src="docs/xemcp.svg" width="100%" alt="XeMCP">
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README.en.md">English</a> · <a href="README.ja.md">日本語</a>
</p>

<p align="center"><strong>AI 查询手机状态，操作由你审批。</strong></p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk"><strong>下载 APK</strong></a> · <a href="CHANGELOG.md"><strong>更新日志</strong></a> · <a href="https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@main/xemcp-skill.zip"><strong>下载 Skill</strong></a> · <a href="client/"><strong>源码</strong></a>
</p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Release v1.0.0" src="docs/badges/release.svg"></a>
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Android 13+" src="docs/badges/android.svg"></a>
  <a href="xemcp/SKILL.md"><img alt="MCP Streamable HTTP" src="docs/badges/mcp.svg"></a>
  <a href="LICENSE.md"><img alt="Apache License 2.0" src="docs/badges/license.svg"></a>
</p>

## 选择版本

| 你想做什么 | 从这里开始 |
| :-- | :-- |
| 在 AI 客户端查询手机状态、发起操作 | [**XeMCP 正式版**](https://github.com/MineACEx/XeMCP/releases/latest) · 安装签名 APK，登录并连接中继 |
| 在本机查看设备信息、管理权限或参与开发 | [**XeMCP Local**](client/) · 从源码构建，无需账号和服务器 |

## 第一次连接 AI

> **试着问一句**　「我的手机还剩多少电？现在在充电吗？」

1. **手机端**　登录正式版，打开 **本机设备 → MCP 连接**。确认中继已连接，复制完整的 MCP 端点。
2. **AI 客户端**　添加远程 MCP 服务器，选择 `Streamable HTTP`，粘贴端点。认证方式选 `Bearer`，把客户端令牌填入专用凭据栏。
3. **确认配对**　向 AI 发送上面的问题。手机弹出请求时，核对客户端名称和操作内容，再决定是否允许。

已有可用令牌时可以直接沿用。轮换令牌会影响其他已连接的客户端。

<details>
<summary><strong>如何把 XeMCP 的使用指南交给 AI？</strong></summary>

把 [SKILL.md](https://github.com/MineACEx/XeMCP/raw/refs/heads/main/xemcp/SKILL.md?download=1) 作为附件发送给 AI，或在支持技能导入的客户端使用 [ZIP 包](xemcp-skill.zip)。指南说明如何调用工具，连接和授权仍需单独配置。

遇到连接或配对问题，请查看[操作指南与故障排查](xemcp/SKILL.md)。

</details>

## 在手机上管理访问

| 功能 | 操作入口 |
| :-- | :-- |
| 审批请求、调整超时、搜索记录 | **审批** |
| 撤销某个客户端的访问权 | **控制端列表** → 展开会话 → 解除配对 |
| 切换高斯模糊和液态玻璃，预览折射效果 | **设置 → 主题** |
| 查看当前版本和更新说明 | **设置 → 软件更新** |

> [!IMPORTANT]
> 远程连接需要手机在线且中继可用。请勿在聊天或公开议题中粘贴令牌、完整端点或未脱敏日志。仅在了解权限范围后授予 Shizuku 或 ROOT 访问权。

## 开源与贡献

[本机客户端](client/) 包含设备和电池信息、内存与存储查询、权限设置、通知确认、审批历史搜索和主题偏好保存。开发者可以从 [Android 实现](client/android/app/src/main/kotlin/org/xemcp/offline/MainActivity.kt)、[Flutter 界面](client/lib/ui/) 或 [Rust 设备名处理库](client/rust/) 开始阅读。

本仓库原创客户端组件、文档、公告和 AI Skill 采用 [Apache License 2.0](LICENSE.md)。正式版 APK、未公开的客户端代码和服务端代码不在授权范围内。第三方内容保留原有许可。

[反馈问题](https://github.com/MineACEx/XeMCP/issues/new) 时，请提供 Android 版本、XeMCP 版本和复现步骤。提交前请阅读[安全说明](SECURITY.md)。

### Contributors

| 项目维护 | AI 辅助开发 |
| :-- | :-- |
| [MineACEx](https://github.com/MineACEx) | [ChatGPT](https://chatgpt.com/) · [DeepSeek](https://www.deepseek.com/) |

### 测试者

**Muse** · Meta AI

---

<p align="center">
  <a href="news.json">多语言公告</a> · <a href="CHANGELOG.md">更新日志</a> · <a href="SECURITY.md">安全说明</a>
</p>

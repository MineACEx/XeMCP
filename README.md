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

## 从哪里开始

| 你的目标 | 选择 |
| :-- | :-- |
| 让 AI 查询或操作手机 | [下载正式版 APK](https://github.com/MineACEx/XeMCP/releases/latest)，先按下表检查 AI 客户端的能力 |
| 只在手机上看设备状态、管理权限 | [从源码构建 XeMCP Local](client/)，无需账号或服务器，不提供远程 MCP 端点 |

## Muse 和 WorkBuddy 怎么接入？

不用找名叫「云端 MCP」的菜单。**先确认当前客户端能否连接指定的 HTTPS 地址、安全地发送 Bearer 令牌，并在多次请求间保留会话。** 有连接器或能导入 Skill，都不足以证明这三项可用。

| 你使用的客户端 | 先做这一步 |
| :-- | :-- |
| **Muse（Meta AI）** | 按 [Meta 的说明](https://www.meta.com/en-gb/help/superintelligence/1687253048996149/)，直接请 Muse 创建自定义连接器。可以复制下方提示词，先不提供任何凭据。 |
| **WorkBuddy** | 打开[连接器管理](https://www.workbuddy.cn/docs/workbuddy/From-Beginner-to-Expert-Guide/Function-Description/Connector)，查看右上角是否有「自定义连接器」。如能添加 MCP 服务，检查是否支持远程 HTTP 和认证请求头。[开发者文档](https://open.workbuddy.cn/docs/connector)中的配置项不一定出现在当前界面。 |
| **其他 MCP 客户端** | 查看能否添加 `Streamable HTTP` 服务，并使用 `Bearer` 认证或安全注入 `Authorization` 请求头。 |

**可直接发给 AI**

> 我想用 XeMCP 连接自己的 Android 手机。请先确认你能否创建自定义连接器，向我指定的 HTTPS 端点发送 MCP 请求，通过安全凭据栏设置 Bearer 令牌，并保留 Mcp-Session-Id。先告诉我支持哪些能力、在哪里填写凭据。不要让我把令牌贴进聊天，也不要执行手机操作。

<details>
<summary><strong>只有 Skill、本地命令或普通对话，怎么办？</strong></summary>

- **只能导入 Skill**　[SKILL.md](xemcp/SKILL.md) 和 [ZIP 包](https://github.com/MineACEx/XeMCP/raw/refs/heads/main/xemcp-skill.zip) 提供操作说明，不会新增网络权限、创建连接器或完成配对。
- **只支持本地命令（stdio）**　XeMCP 提供的是 HTTPS 端点，不能把网址填到命令栏。可改用支持远程 HTTP 的客户端。
- **能发 HTTP 请求，但不能保存凭据或会话**　先停在这里。不要把令牌放进提示词、网址或公开配置。若能安全保存两者，可按 [协议说明](xemcp/SKILL.md)实现自定义连接器。

</details>

## 首次连接与验证

1. **手机端**　登录正式版，打开 **本机设备 → MCP 连接**。确认中继已连接，复制完整端点。
2. **连接器**　把端点填入服务地址栏。传输方式选 `Streamable HTTP`。如果有 `Bearer` 凭据栏，只填客户端令牌。已有令牌可以沿用，轮换会影响其他客户端。
3. **只读验证**　请 AI 调用 `get_status` 并返回手机型号和 Android 版本。若出现配对请求，核对控制端名称后再决定是否允许。仅列出工具还不能证明手机已响应。

验证通过后可以问「手机还剩多少电？正在充电吗？」如果遇到 401、会话丢失或配对超时，请看[连接诊断](xemcp/SKILL.md#连接诊断)。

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

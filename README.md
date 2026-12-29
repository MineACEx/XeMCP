<p align="center">
  <img src="docs/xemcp.svg" width="100%" alt="XeMCP">
</p>

<p align="center">
  <a href="README.md">简体中文</a> · <a href="README.en.md">English</a> · <a href="README.ja.md">日本語</a>
</p>

<p align="center"><strong>AI 查询手机状态，操作由你审批。</strong></p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest/download/XeMCP-Release.apk"><strong>下载 APK</strong></a> · <a href="CHANGELOG.md"><strong>更新日志</strong></a> · <a href="https://cdn.jsdelivr.net/gh/MineACEx/XeMCP@23c25cdd07d34db34b7d8b9f1fca77b84fc21929/xemcp-skill.zip"><strong>下载 Skill</strong></a> · <a href="client/"><strong>源码</strong></a>
</p>

<p align="center">
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Release v1.0.0" src="docs/badges/release.svg"></a>
  <a href="https://github.com/MineACEx/XeMCP/releases/latest"><img alt="Android 13+" src="docs/badges/android.svg"></a>
  <a href="xemcp/SKILL.md"><img alt="MCP Streamable HTTP" src="docs/badges/mcp.svg"></a>
  <a href="LICENSE.md"><img alt="Apache License 2.0" src="docs/badges/license.svg"></a>
</p>

## 用安卓手机连接 AI

在同一台 Android 手机上安装 [XeMCP 正式版](https://github.com/MineACEx/XeMCP/releases/latest) 和 AI 应用。XeMCP 负责连接手机、处理请求和显示审批。AI 应用需要能安全地调用远程 MCP，或能用受保护的凭据发送 HTTPS 请求并维持会话。**无需先找「云端 MCP」菜单。**

只想在手机上查看设备状态？[XeMCP Local](client/) 可以独立运行，无需账号或服务器，也不提供远程端点。

### 1. 先问 AI，再生成令牌

把下面这段话发给手机上的 AI。里面不需要填写任何秘密。

> 我想只用安卓手机连接 XeMCP。请检查当前对话有没有可用的 XeMCP 工具。如果没有，请确认你能否安全接收完整的 MCP 端点和客户端令牌，向该端点发送带 Bearer 认证的请求并保持会话。请打开应用自带的安全填写界面，或告诉我手机上具体在哪里填写。如果不支持，请说明缺少哪项能力。不要让我把网址或令牌发到聊天里。

### 2. 根据手机上的实际入口选择

| 你看到的功能 | 怎么做 |
| :-- | :-- |
| **安全凭据库**，例如 Muse | 请 AI 为 XeMCP 打开安全填写界面。若支持两个字段，将端点和令牌放在同一条连接记录的不同字段里。 |
| **没有凭据库，有专用连接设置** | 在私有的服务器地址栏填端点，在受保护的 Bearer 或 Token 栏填令牌。若支持仅本次会话使用，可选择不保存，下次再填。 |
| **只有聊天、附件或 Skill** | 先不要生成令牌。可换用支持上述能力的安卓客户端，或只在本机查看设备信息。不要把凭据写进聊天、文件或提示词。 |

**Muse**　[Meta 说明](https://www.meta.com/en-gb/help/superintelligence/1687253048996149/)提到自定义连接器和安全凭据库。可先请 Muse 创建 XeMCP 连接器。若安全表单只能存令牌，网址填连接器的私有地址栏。能保存凭据并不保证当前版本能调用 XeMCP。

**WorkBuddy**　只用手机时，先检查当前会话能否独立完成上面的步骤。[「连接电脑」模式](https://www.workbuddy.cn/docs/workbuddyapp/features/Multidevice)下，手机只能选用电脑端的连接器，未授权的连接器需要在电脑上授权。尚未确认安卓独立模式支持自定义 XeMCP 接入。

### 3. 回到 XeMCP，分别填写两项

登录正式版，点 **本机设备 → MCP 连接**，确认显示「MCP 已连接」。每次复制一项，切回 AI 应用的安全表单填写。

| 字段 | 在 XeMCP 里取什么 |
| :-- | :-- |
| 服务地址 / URL | 点 **复制 MCP 端点**，保留整个 HTTPS 网址和末尾的 `/mcp` |
| 客户端令牌 / Token | 短时连接选 **临时令牌**，长期使用选 **生成或轮换读写令牌**。将仅显示一次的令牌填入受保护的字段 |

如果需要选择传输方式，选 `Streamable HTTP`。专用 Bearer 栏只填令牌本身。**不要把令牌拼进网址**，也不要使用设备令牌或登录密码。轮换会影响使用旧令牌的其他客户端。

优先用「临时令牌」设置 30 秒至 30 分钟的有效期，可提前单独撤销。普通令牌有效期 30 天。两种令牌可同时使用，重新生成只替换同类令牌。若未看到临时入口，请更新应用与中继或使用现有令牌。

### 4. 验证手机是否真的连上了

> 请只调用 XeMCP 的 `get_status`，告诉我手机型号和 Android 版本。如果没有收到手机返回的数据，请说明卡在哪一步。

手机出现配对请求时，核对控制端名称后再决定是否允许。仅导入 [Skill](xemcp/SKILL.md) 或列出工具，还不能证明手机已经响应。验证成功后可以问「手机还剩多少电？正在充电吗？」遇到 401、会话丢失或配对超时，请看[连接诊断](xemcp/SKILL.md#连接诊断)。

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

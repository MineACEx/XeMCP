## XeMCP v1.0.0

### 简体中文

- 管理员弹窗与全服广播支持打开 App 或切回前台时立即拉取展示，无需等待轮询周期，离线补发更及时。
- 邮箱验证码邮件升级为精美 HTML 卡片样式（保留纯文本兼容），并增加单设备每日验证码发送次数上限保护。
- 支持接收管理员后台弹窗通知（设备长连接实时送达 + 轮询兜底）；iOS 16 与 iOS 27 主题分别使用各自的经典模糊与液态玻璃 Modal 弹窗，被管理员封号或强制下线时会弹窗提示并自动退回登录页。
- 默认服务器切换为 IP 直连加速线路（HTTP/2 长连接、直连 IP 证书，省去中转跳数与慢 DNS，国内连接更稳更快）。
- 仅「退出登录」「注销账号」液态玻璃胶囊底色跟随卡片颜色，文字改为浅红；包含 R8/原生库混淆、资源混淆、Rust 危险命令拦截与签名校验等完整客户端防御。

- 调整弹窗淡出与首页设备卡背景绘制，更新页底部按钮从首帧显示。

- 新增服务更新公告，可关闭或选择本条不再提醒，支持 GitHub 加速。

- 优化技能下载与软件更新页面进场，减少重复排版。
- 主题预览支持 8 张背景并记住选择，新增三档玻璃质量及 TAB 饱和度。
- 补齐沙箱命令审批偏好，优化弹窗选择和搜索动画，调整图标打包方式。

- 我的设备默认隐藏设备 ID，长按 3 秒查看，轻点或切至后台重新隐藏。卡片说明与小标题对齐。

- 提前解码主题预览图，减少首次进入主题设置时的卡顿，保留原有清晰度和动画。

- 网络设置增加副标题，令牌操作根据有效期区分生成与替换，更新控制端空列表图标。
- 首页按需加载卡片，减少标题栏重复刷新。

- 支持 30 秒至 30 分钟的临时令牌，可与固定令牌并用。
- 新增技能下载、版本检查和签名校验。GitHub 加速移至「设置 → 偏好 → 网络设置」。
- 临时令牌倒计时移至生成按钮右侧，主题预览实时显示审批红点。
- 优化更新按钮、版本显示和液态玻璃胶囊折射。

- 登录与注册输入区采用 30 dp 平滑圆角，右上角仅保留图标本体。
- 修复关于页等信息行的文字对齐和检查更新按钮的加载动画。

- 主题设置新增连续字重调节，支持 16 种语言。
- 优化胶囊按钮与卡片的平滑圆角。按住操作按钮拖动时，页面保持静止。
- 补充修改系统设置权限声明，改进自启动设置入口。

- 配对多个 AI 客户端，在手机上审批操作、搜索历史记录或解除配对。
- 在 iOS 16 高斯模糊和 iOS 27 液态玻璃之间切换，实时预览材质。
- 在 **设置 → 软件更新** 检查签名更新，离线时也能阅读本版日志。
- 用户设置隐藏已绑定的邮箱地址。轻点用户名下方的「更换邮箱」即可修改。

### English

- Admin popups and broadcasts now load immediately when opening the app or returning to the foreground, with no polling delay.
- Verification emails now use a clean HTML card layout (with plain-text fallback) and per-device daily send limits.
- Added admin popup notifications from the web console (instant push over the device connection plus polling fallback). Popups use the classic Cupertino dialog on iOS 16 and the liquid-glass dialog on iOS 27; bans and forced sign-outs show a popup and return to the login screen.
- Default server now uses direct IP acceleration (HTTP/2 keep-alive, valid IP TLS certificate, fewer relay hops for faster mainland connections).
- Only the liquid-glass logout and delete-account capsule buttons now match the card background with light red text; client hardening includes R8/native/resource obfuscation, Rust command guards and APK signature verification.

- Refined dialog dismissal and device card rendering. Update actions now appear from the first frame.

- Service notices support GitHub acceleration. Dismiss a notice for this session or mute it until the next one.

- Improved opening transitions for skill downloads and software updates and reduced repeated layout work.
- Theme previews remember your choice of eight photos. Added three glass quality levels and tab bar saturation.
- Added sandbox command preferences, refined policy selection and search animations, and updated icon packaging.

- My Device now masks the device ID. Hold for 3 seconds to reveal it, then tap or leave the app to hide it. Card notes align with section headings.

- Preload the theme preview to reduce stutter on first entry without changing image resolution or animations.

- Added a network settings subtitle, distinct actions for new and existing tokens, and a new empty controller list icon.
- Home cards now render on demand, with fewer header rebuilds while scrolling.

- Temporary tokens last 30 seconds to 30 minutes and coexist with permanent tokens.
- Added skill downloads, version checks and signature verification. GitHub acceleration is now under Settings → Preferences → Network settings.
- The temporary token countdown now sits beside the action. Theme previews reflect the approval badge setting.
- Improved update buttons, version labels and glass refraction on pill buttons.

- Updated sign-in and registration with smooth 30 dp corners and a standalone logo.
- Restored trailing alignment in information rows and the update button spinner.

- Adjust font weight continuously across 16 languages in Theme settings.
- Smoother button and card corners. Dragging a held action button keeps the page still.
- Added the system settings permission declaration and improved access to auto-start settings.

- Pair multiple AI clients, review requests on your phone, search approval history and revoke access.
- Switch between iOS 16 Gaussian blur and iOS 27 Liquid Glass styles with a live preview.
- Check for signed updates under **Settings → Software Update**. These release notes are available offline.
- Your account email stays hidden in User Settings. Tap **Change email** below your username to update it.

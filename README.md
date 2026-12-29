<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="此刻">
</p>

<p align="center">
  <strong>此刻</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/releases/tag/v2.2.0"><img src="https://img.shields.io/badge/iOS%20%E4%B8%8B%E8%BD%BD-2.2.0%20%28292%29-brightgreen?logo=apple&logoColor=white" alt="下载 iOS"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/%E6%89%93%E5%BC%80-Web%20%E7%89%88-blue?logo=safari&logoColor=white" alt="打开 Web 版"></a>
  <a href="./docs/user/guide.md"><img src="https://img.shields.io/badge/%E4%BD%BF%E7%94%A8-%E8%AF%B4%E6%98%8E-blue?logo=readthedocs&logoColor=white" alt="使用说明"></a>
  <a href="./README.en.md"><img src="https://img.shields.io/badge/%E8%AF%AD%E8%A8%80-English-blue?logo=googletranslate&logoColor=white" alt="English"></a>
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue?logo=opensourceinitiative&logoColor=white" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-black?logo=apple&logoColor=white" alt="iOS 17+">
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment?logo=github&logoColor=white" alt="Last Commit"></a>
</p>

## 此刻是什么

有时候你只是想记一句话、存一张图、贴一个链接。
不想先建目录，不想被一堆按钮打断，也不想为了记点东西先登录账号。
「此刻」就是为这种场景做的：iPhone / iPad 原生应用（iOS 17 及以上）与 Web 版双端，打开就写，数据归你。两端之间复制粘贴保留块结构——标题、待办、引用、列表与卡片混排粘过去还是原样，不会变成一坨纯文本。

音乐链接贴进去自动变卡片——这种顺手的小惊喜，用着用着还会发现更多。

**大版本**：此刻从单机笔记跃迁为可被 AI 与插件调用的笔记——配对后 AI 经端到端加密通道读写、官方插件商店现收 **42 件**全官方插件、声明式界面操控、离线指令队列与后台持续处理、分享内容卡；同时笔记锁定双端落地，扩展、设置、权限与使用指南全面状态优先重构，首页按更新时间分组，编辑页新增页内查找。下载徽章认已交付包（build 285），源码 build 286 出包中；宿主 API 二期（插件配置与密钥、网络、系统分享、附件句柄）与三期（斜杠命令位、触发调度、应用内 AI、作者工具链）已合入主线、随 build 276 交付，下文分开标注，不与现行包已装内容混报。

- 🚇 地铁上突然想到一个点子，想马上记下
- 🎵 刷到一首歌，想留个卡片以后再听
- 📋 记会议要点、待办、灵感碎片，不想切来切去
- ✨ 对日常碎片化记录，想做个好看的排版

<p align="center">
  <img src="./screenshots/iphone-home.jpg?v=20261220" width="240" alt="iPhone 首页">
  <img src="./screenshots/duo-home.jpg?v=20261220" width="360" alt="Duo 首页">
  <img src="./screenshots/web-home.jpg" width="360" alt="Web 首页">
</p>

## 产品亮点

- **组织体系**：不做文件夹 / 标签树 / 数据库，打开就写，时间流。
- **账号**：不强制注册登录，无需登录。
- **外观**：不止功能优先，iOS 原生感（毛玻璃、过渡、圆角）。
- **双端同规**：iOS 与 Web 同一套编辑口径，跨端复制粘贴保留块结构；Web 版浏览器打开即用，也可添加到主屏幕当应用用。
- **与系统打通**：笔记进入系统下拉搜索与 Spotlight 聚合条目；App Intents 支持在快捷指令中打开 / 新建笔记与运行插件触发，Siri 五种语言都能用日常说法新建和打开；端侧 Foundation Models 在支持的系统与设备上提供笔记摘要，不可用时自动降级、不影响记笔记。
- **选区认系统**：点按定位、双击选词、三击选段、全选与菜单都认 iOS 原生行为；卡片块长按拾起拖拽排序，文本块长按选字。
- **扩展与插件**：配对后 AI 经端到端加密通道访问，插件只能用「它声明 ∩ 你授权」的交集；官方商店 42 件，商店管安装、已安装管更新与启停，运行状态与队列记录各归其位。
- **笔记锁定**：单篇可锁，解锁认设备验证（Web 认平台验证或 PIN），离开或切后台自动重锁；锁定篇在卡面、搜索与系统面只露标题，AI 与插件拒读。锁定是遮蔽与验证门，不是内容加密。
- **数据默认在本机**：无需注册登录、没有云端同步，换设备靠 ZIP 备份迁移；联网面只在你开启扩展、天气或链接抓取时才出现（见「存」与「隐私」）。
- **随屏幕形态排版**：手机竖屏单栏时间流，宽屏自动多列卡片网格（组内卡片全部展开、不折叠）；编辑器在足够宽时变双栏。

## 功能

细则认[使用说明](./docs/user/guide.md)，现行口径认[产品规格册](./docs/SPEC.md)。

### 📝 记

- 段落、标题、待办、引用、列表、分割线、代码块、Callout 提示块；图文卡片、图片卡片、画廊、文件附件、音乐卡片（粘贴链接或斜杠命令插入）
- 斜杠命令面板插入排版块，支持搜索筛选与最近使用；Markdown 语法块编辑态 / 渲染态双态，点到别处提交渲染、点渲染结果再编辑
- Markdown 自动渲染：粗体、斜体、删除线、行内代码、高亮、数学公式、脚注、上下标；`[[双链]]` 点按跳转、反向链接自动算出；`#标签` 正文蓝色文本、卡片上胶囊
- 标题胶囊居中点按即改；加图换图先长按卡片进入编辑状态（防误触，头像同理）
- 卡片块长按拾起拖拽排序；文本与 Markdown 块长按认原生选区
- 编辑页内查找：更多菜单「查找」或 Cmd/Ctrl+F，命中计数与上 / 下跳转
- 导出 Markdown、HTML、PDF（iOS 应用内生成，Web 走浏览器打印）；首页多选批量导出（ZIP 打包或合并一份，进系统分享面）

### 👀 看

- 首页按更新时间分组、置顶、全文搜索（中文英文都能搜）；卡片左滑删除、置顶或锁定，长按多选；锁定篇搜索只按标题，会话解锁后才并入正文
- 手机竖屏单栏时间流，宽屏多列网格；编辑器双栏按设备尺寸分档（开关在编辑页菜单，含两栏独立滚动），设置里没有这一项
- 图片页看原图，双击或捏合缩放，GIF 自动播放

### 💾 存

- 笔记只存本机，无需登录、没有云端同步，离线可记（天气、链接卡片抓取、扩展配对等联网功能除外）
- ZIP 备份迁移：导出走系统分享面板，导入走系统文件选择器，导入可合并预览或全量替换（口径与风险见[数据安全](./docs/user/data-safety.md)）；删除先进回收站可恢复，30 天自动清理默认开启、可关，自动清理跳过锁定篇
- **锁定**：编辑菜单锁定单篇（多选可一次验证锁多篇），首次锁定先说明标题仍可见、离开重锁、非加密；导出、分享、整库备份与彻底删除涉及锁定篇时先验证，隐私遮屏只在锁定正文在屏时切后台才出现，不遮首页与设置

### 🔌 扩展与插件

- **连接与授权**：扩展主页一页看清连接状态与权限——iOS 四层（查看 / 修改 / 维护 / 界面操控，2×2 格逐层调整），Web 插件在本机运行、无配对、认前三层，离线队列与界面操控只在原生 App 提供；有效权限恒为插件声明与你的授权的交集，安装、配对、吊销、配置与确认面不可被界面操控驱动点击
- **官方商店 42 件**：审计与清理（导出核对、标签审计、附件大户、备份新鲜度、索引健康等）、模板与汇总（今日日记、周报、月度回顾）、连接器（Telegram、Threads、微博、公众号、RSS 订阅、网页剪藏）与天气、音乐分享卡等，全部官方签名；连接器现行只准备待发内容或拉起系统分享，不冒充直发
- **宿主二期（主线已合入，随 276）**：插件配置由宿主原生渲染、密钥只存本机安全存储（iOS Keychain 不同步 / Web 本机加密）且脚本只见句柄与非密配置；网络是独立第五维授权、默认关，须逐项声明精确域名与方法、外发逐次确认；系统分享默认开、可在插件页关；附件句柄 Web 已注入、iOS 注入未落地如实分端。锁定篇对插件默认不可读
- **宿主三期（主线已合入，随 276）**：插件命令进编辑器斜杠位由宿主渲染、点按运行（工具栏 / 笔记菜单 / 首页三位未开，不虚报）；触发可定时或经快捷指令调度并留运行账，定时不预授权外发与删除；应用内 AI 端侧优先、也可自带密钥，独立授权默认关并留本机用量账；作者工具链可初始化、模拟与发布插件
- **运行状态**：离线指令队列、后台持续处理、自动化与记录诊断各归其位，推送标注来源，灵动岛与锁屏进度开关独立于系统通知授权

### 🎨 调

设置双端同构五组：**通用**（外观：主题、文字大小、语言；编辑：双栏、灵动岛与锁屏进度；通知）→ **扩展**（Moment 扩展、插件与自动化）→ **数据**（备份与恢复、回收站、存储占用）→ **权限**（应用权限摘要与未授权项，AI 与插件授权只在扩展页管）→ **其他**（使用指南、诊断日志、关于与版本、联系）；旧高级页已退役，天气、自动化与扩展诊断不再在设置里重复出现，宽屏设置双列排布。

- **文字大小**：iOS 跟随系统字号或选一档应用内字号覆盖；Web 三档直接切换
- **界面语言**：简体中文、繁体中文、English、日本語、한국어，可跟随系统；语言行认小写代码字图标（zh / tw / us / jp / kr，取国旗主色单色呈现、无徽章包裹），跟随系统保留地球图标；扩展入口认枢纽形图标，拼图只归插件面
- **背景与毛玻璃**：8 种背景色、单篇背景图（iOS）；Web 主题跟随系统 / 浅色 / 深色三档，iOS 认系统深浅；减少透明度时自动降级实色
- **头像**：默认恐龙头像可换图；逐篇头像随备份迁移，首页个人头像仅存本机
- **天气**：首页天气需联网，归扩展页插件段呈现；iOS 可看状态并填自己的天气服务密钥，Web 无天气设置项
- **使用指南**：设置其他组直达，四组（编辑与排版 / 导出与分享 / Moment 扩展 / 快捷与手势）加搜索与常用问题，手势说明并在指南里
- **诊断日志**：同一日志引擎两个入口——设置其他组直达应用视图、扩展高级段直达扩展视图；按全部 / 应用 / 扩展 / 警告（含错误）/ 错误五档分类筛选，当日摘要与预览共认此分类，导出全部日志恒全量不随筛选缩水；资料库状态（篇数、附件数）与救援动作同页

### 界面预览

<details>
<summary>iPhone / Duo / iPad / Web 全套截图</summary>

**iPhone**：[首页](./screenshots/iphone-home.jpg?v=20261220) · [设置页](./screenshots/iphone-settings.jpg?v=20261220) · [手势预览](./screenshots/iphone-gestures.jpg?v=20261220) · [音乐卡](./screenshots/iphone-music.jpg?v=20261220) · [编辑页](./screenshots/iphone-editor-studio.jpg?v=20261220)

**Duo**：[首页](./screenshots/duo-home.jpg?v=20261220) · [设置页](./screenshots/duo-settings.jpg?v=20261220) · [手势预览](./screenshots/duo-gestures.jpg?v=20261220) · [音乐卡](./screenshots/duo-music.jpg?v=20261222) · [编辑页](./screenshots/duo-editor-studio.jpg?v=20261220)

**iPad**：[首页](./screenshots/ipad-home.jpg?v=20261220) · [设置页](./screenshots/ipad-settings.jpg?v=20261220) · [手势预览](./screenshots/ipad-gestures.jpg?v=20261220) · [音乐卡](./screenshots/ipad-music.jpg?v=20261222) · [编辑页](./screenshots/ipad-editor-studio.jpg?v=20261220)

**Web**：[首页](./screenshots/web-home.jpg) · [设置页](./screenshots/web-settings.jpg) · [手势预览](./screenshots/web-gestures.jpg) · [音乐卡](./screenshots/web-music.jpg) · [编辑页](./screenshots/web-editor-studio.jpg)

</details>

### 隐私

笔记默认只存本机、不上传。联网面都是你主动开启的：天气（定位查天气）、链接卡片抓取（把你粘贴的链接发给代理服务）、扩展配对后 AI 经端到端加密通道读写（中继不可读正文）、以及你逐项授权的插件网络请求（默认关、逐次确认）。ZIP 备份目前无客户端加密，笔记锁定是验证门与遮蔽、也不是内容加密——备份文件请按明文保管。细节与保管方式见[数据安全](./docs/user/data-safety.md)。

## 快速开始

- **装 iOS**：[GitHub Releases](https://github.com/Overtrees/Moment/releases/tag/v2.2.0) 下载最新版 IPA，自行签名后安装（iOS 17 及以上）。
- **开 Web**：[canopies-moment.pages.dev](https://canopies-moment.pages.dev) 浏览器打开即写，可添加到主屏幕；两端数据彼此独立，跨端搬运走 ZIP 备份。
- **上手**：[使用说明](./docs/user/guide.md)（怎么记、怎么找、怎么导出）、[数据安全](./docs/user/data-safety.md)（备份与迁移）、[故障自救](./docs/user/troubleshooting.md)。

## 开发者入口

iOS 端 SwiftUI 界面经 UniFFI 调 Rust 核心（文档模型、存储、备份、公式都在核心里），Web 端同核心编译为 WASM。接手先认场景、只读对应文档：[文档索引与场景路由](./docs/DOCS.md)；产品裁定查[裁定日志](./docs/DECISIONS.md)，现行规格查[规格册](./docs/SPEC.md)。插件与宿主 API 认[宿主 API 升级方案](./docs/HOST-API-UPGRADE.md)与 `bridge/contract/` 契约，官方插件索引认 `bridge/plugins/index.json`，作者工具链在 `bridge/plugins/plugin-cli.mjs`（init / simulate / publish）。

<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="此刻">
</p>

<h1 align="center">此刻</h1>

<p align="center">打开就写，数据归你。</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/releases/tag/v2.2.0"><img src="https://img.shields.io/badge/iOS%20%E4%B8%8B%E8%BD%BD-2.2.0%20%28326%29-brightgreen?logo=apple&logoColor=white" alt="下载 iOS"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/%E6%89%93%E5%BC%80-Web%20%E7%89%88-blue?logo=safari&logoColor=white" alt="打开 Web 版"></a>
  <a href="./docs/user/guide.md"><img src="https://img.shields.io/badge/%E4%BD%BF%E7%94%A8-%E8%AF%B4%E6%98%8E-blue?logo=readthedocs&logoColor=white" alt="使用说明"></a>
  <a href="./README.en.md"><img src="https://img.shields.io/badge/%E8%AF%AD%E8%A8%80-English-blue?logo=googletranslate&logoColor=white" alt="English"></a>
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue?logo=opensourceinitiative&logoColor=white" alt="MIT License"></a>
  <img src="https://img.shields.io/badge/iOS-17%2B-blue?logo=apple&logoColor=white" alt="iOS 17+">
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment?logo=github&logoColor=white" alt="Last Commit"></a>
</p>

## 此刻是什么

有时候你只是想记一句话、存一张图、贴一个链接。
不想先建目录，不想被一堆按钮打断，也不想为了记点东西先登录账号。
「此刻」就是为这种场景做的：iPhone / iPad 原生应用（iOS 17 及以上）与 Web 版双端。两端之间复制粘贴保留块结构——标题、待办、引用、列表与卡片混排粘过去还是原样，不会退化成纯文本。

音乐链接贴进去自动变卡片——这种顺手的小惊喜，用着用着还会发现更多。

**不止记笔记**：此刻也可被 AI 与插件调用——配对后 AI 经端到端加密通道读写，官方插件商店收 **61 件**全官方插件。

- **地铁上**：突然想到一个点子，想马上记下
- **刷到一首歌**：留个卡片以后再听
- **会议与待办**：要点、灵感碎片，不想切来切去
- **日常碎片**：记录下来，还要排得好看

<p align="center">
  <img src="./screenshots/iphone-home.jpg?v=20261220" width="240" alt="iPhone 首页">
  <img src="./screenshots/duo-home.jpg?v=20261220" width="360" alt="Duo 首页">
  <img src="./screenshots/web-home.jpg" width="360" alt="Web 首页">
</p>

## 产品亮点

- **组织与账号**：不做文件夹 / 标签树 / 数据库，打开就写、时间流；不强制注册登录
- **双端同规**：iOS 与 Web 同一套编辑口径，跨端复制粘贴保留块结构；Web 浏览器打开即用，也可添加到主屏幕
- **与系统打通**：笔记进入系统下拉搜索与 Spotlight；快捷指令与 Siri（五种语言）可新建/打开笔记与运行插件触发；端侧 Foundation Models 在支持的设备上提供摘要，不可用时自动降级
- **选区认系统**：点按定位、双击选词、三击选段、全选与菜单认 iOS 原生行为；卡片块长按拾起拖拽，文本块长按选字
- **扩展与插件**：配对后 AI 经端到端加密通道访问，插件只能用「它声明 ∩ 你授权」的交集；官方商店全官方签名
- **锁定与数据**：单篇可锁（验证门与遮蔽、非加密），锁定篇只露标题、AI 与插件拒读；数据默认只存本机、无云端同步，换设备靠 ZIP 备份，联网面只在你开启扩展、天气或链接抓取时出现
- **随屏幕形态排版**：手机竖屏单栏时间流，宽屏多列卡片网格，编辑器足够宽时双栏

## 功能

### 记

- **块类型**：段落、标题、待办、引用、列表、分割线、代码块、Callout 提示块；图文卡片、图片卡片、画廊、文件附件、音乐卡片（粘贴链接或斜杠命令插入）
- **斜杠命令**：面板插入排版块，支持搜索筛选与最近使用；Markdown 语法块编辑态 / 渲染态双态，点到别处提交渲染、点渲染结果再编辑
- **Markdown 渲染**：粗体、斜体、删除线、行内代码、高亮、数学公式、脚注、上下标；`[[双链]]` 点按跳转、反向链接自动算出；`#标签` 正文蓝色文本、卡片上胶囊
- **标题与图片**：标题胶囊居中点按即改；加图换图先长按卡片进入编辑状态（防误触，头像同理）
- **拖拽与选区**：卡片块长按拾起拖拽排序；文本与 Markdown 块长按认原生选区
- **页内查找**：编辑页内查找，更多菜单「查找」或 Cmd/Ctrl+F，命中计数与上 / 下跳转
- **导出**：Markdown、HTML、PDF（iOS 应用内生成，Web 走浏览器打印）；首页多选批量导出（ZIP 打包或合并一份，进系统分享面）

### 看

- **首页与搜索**：按更新时间分组、置顶、全文搜索（中文英文都能搜）；卡片左滑删除、置顶或锁定，长按多选；锁定篇搜索只按标题，会话解锁后才并入正文
- **形态排版**：手机竖屏单栏时间流，宽屏多列网格；编辑器双栏按设备尺寸分档（开关在编辑页菜单，含两栏独立滚动），设置里没有这一项
- **看图**：图片页看原图，双击或捏合缩放，GIF 自动播放

### 存

- **只存本机**：笔记只存本机，无需登录、没有云端同步，离线可记（天气、链接卡片抓取、扩展配对等联网功能除外）
- **ZIP 备份**：导出走系统分享面板，导入走系统文件选择器，导入可合并预览或全量替换（口径与风险见[数据安全](./docs/user/data-safety.md)）；删除先进回收站可恢复，30 天自动清理默认开启、可关，自动清理跳过锁定篇
- **锁定**：编辑菜单锁定单篇（多选可一次验证锁多篇），首次锁定先说明标题仍可见、离开重锁、非加密；导出、分享、整库备份与彻底删除涉及锁定篇时先验证，隐私遮屏只在锁定正文在屏时切后台才出现，不遮首页与设置

### 扩展与插件

- **连接与授权**：扩展主页一页看清连接状态与权限（iOS 四层：查看 / 修改 / 维护 / 界面操控；Web 插件本机运行、无配对、认前三层）；有效权限恒为插件声明与你的授权的交集，安装、配对、吊销、配置与确认面不可被界面操控驱动点击
- **官方商店 61 件**：审计清理、模板汇总、连接器（Telegram、Threads、微博、公众号、RSS、网页剪藏）与天气、音乐分享卡等，全部官方签名；连接器现行只准备待发内容或拉起系统分享，不冒充直发。离线指令队列、后台持续处理与运行记录各归其位
- **插件能力**：插件配置宿主原生渲染、密钥只存本机安全存储且脚本只见句柄；网络为独立授权、默认关、逐项声明域名与方法并逐次确认；插件命令四位（斜杠 / 工具栏 / 笔记菜单 / 首页）、触发调度、应用内 AI（端侧优先、独立授权默认关）与作者工具链。锁定篇对插件默认不可读

### 调

设置双端同构，宽屏双列排布。

- **文字与语言**：iOS 跟随系统字号或选一档覆盖，Web 三档切换；界面语言简体/繁体/English/日本語/한국어，可跟随系统
- **背景与头像**：8 种背景色、单篇背景图（iOS），Web 主题三档、iOS 认系统深浅，减少透明度自动降级实色；默认恐龙头像可换图，逐篇头像随备份迁移
- **天气与指南**：首页天气归扩展页插件段呈现，多天气源自动切换并显示生效源；使用指南四组加搜索与常用问题
- **诊断日志**：同一日志引擎两个入口（设置应用视图、扩展高级段扩展视图），五档分类筛选，导出恒全量；资料库状态与救援动作同页

## 界面预览

<details>
<summary><strong>iPhone / Duo / iPad / Web 全套截图</strong></summary>

| 形态 | 首页 | 设置页 | 手势预览 | 音乐卡 | 编辑页 |
|---|---|---|---|---|---|
| **iPhone** | <img src="./screenshots/iphone-home.jpg?v=20261220" width="160" alt="iPhone 首页"> | <img src="./screenshots/iphone-settings.jpg?v=20261220" width="160" alt="iPhone 设置页"> | <img src="./screenshots/iphone-gestures.jpg?v=20261220" width="160" alt="iPhone 手势预览"> | <img src="./screenshots/iphone-music.jpg?v=20261220" width="160" alt="iPhone 音乐卡"> | <img src="./screenshots/iphone-editor-studio.jpg?v=20261220" width="160" alt="iPhone 编辑页"> |
| **Duo** | <img src="./screenshots/duo-home.jpg?v=20261220" width="160" alt="Duo 首页"> | <img src="./screenshots/duo-settings.jpg?v=20261220" width="160" alt="Duo 设置页"> | <img src="./screenshots/duo-gestures.jpg?v=20261220" width="160" alt="Duo 手势预览"> | <img src="./screenshots/duo-music.jpg?v=20261222" width="160" alt="Duo 音乐卡"> | <img src="./screenshots/duo-editor-studio.jpg?v=20261220" width="160" alt="Duo 编辑页"> |
| **iPad** | <img src="./screenshots/ipad-home.jpg?v=20261220" width="160" alt="iPad 首页"> | <img src="./screenshots/ipad-settings.jpg?v=20261220" width="160" alt="iPad 设置页"> | <img src="./screenshots/ipad-gestures.jpg?v=20261220" width="160" alt="iPad 手势预览"> | <img src="./screenshots/ipad-music.jpg?v=20261222" width="160" alt="iPad 音乐卡"> | <img src="./screenshots/ipad-editor-studio.jpg?v=20261220" width="160" alt="iPad 编辑页"> |
| **Web** | <img src="./screenshots/web-home.jpg" width="160" alt="Web 首页"> | <img src="./screenshots/web-settings.jpg" width="160" alt="Web 设置页"> | <img src="./screenshots/web-gestures.jpg" width="160" alt="Web 手势预览"> | <img src="./screenshots/web-music.jpg" width="160" alt="Web 音乐卡"> | <img src="./screenshots/web-editor-studio.jpg" width="160" alt="Web 编辑页"> |

</details>

## 隐私

- **只存本机**：笔记默认不上传
- **联网均主动开启**：天气（定位查询）、链接卡抓取（链接经代理服务）、扩展配对后 AI 读写（端到端加密，中继不可读正文）、插件网络（逐项授权，默认关、逐次确认）
- **备份按明文保管**：ZIP 备份无客户端加密；笔记锁定是验证门与遮蔽，非内容加密
- 细节见[数据安全](./docs/user/data-safety.md)

## 快速开始

```bash
git clone https://github.com/Overtrees/Moment.git
cd Moment

# Rust 核心回归（改核心先跑）
cd rust && cargo test && cd ..

# Web 构建（产物 rust/apps/web/dist）+ 静态门
bash rust/apps/web/build.sh
bash scripts/verify_rustweb.sh

# Web 部署到 Cloudflare Pages（换成自己的项目名）
python3 scripts/deploy_api.py rust/apps/web/dist <pages-project>

# iOS 静态断言 + 出包（需本地 iOS 工具链，环境见 docs/WORKFLOW.md 第二章）
bash rust/apps/ios/app/verify_ios.sh
bash rust/apps/ios/build-ipa.sh

# 文档门（改文档后跑）
bash scripts/verify_docs.sh

# 插件开发：脚手架 / 模拟 / 发布
node bridge/plugins/plugin-cli.mjs init <目录>
node bridge/plugins/plugin-cli.mjs simulate <插件.mplugin>
node bridge/plugins/plugin-cli.mjs publish <插件.mplugin>
```

> **只想用、不构建**：iOS 从 [GitHub Releases](https://github.com/Overtrees/Moment/releases/tag/v2.2.0) 下载 IPA 自行签名安装（iOS 17+）；Web 打开 [canopies-moment.pages.dev](https://canopies-moment.pages.dev) 即写、可添加到主屏幕。两端数据独立、无云同步，跨端迁移走 ZIP 备份；上手见[使用说明](./docs/user/guide.md)、[数据安全](./docs/user/data-safety.md)、[故障自救](./docs/user/troubleshooting.md)。

## 项目细节

- **架构**：iOS 端 SwiftUI 界面经 UniFFI 调 Rust 核心（文档模型、存储、备份、公式都在核心里），Web 端同核心编译为 WASM
- **文档**：按场景只读对应文档，见[文档索引与场景路由](./docs/DOCS.md)；产品裁定查[裁定日志](./docs/DECISIONS.md)，现行规格查[规格册](./docs/SPEC.md)
- **扩展**：插件与宿主 API 认[宿主 API 升级方案](./docs/HOST-API-UPGRADE.md)与 `bridge/contract/` 契约，官方插件索引认 `bridge/plugins/index.json`，作者工具链在 `bridge/plugins/plugin-cli.mjs`（init / simulate / publish）

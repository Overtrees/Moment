<p align="center">
  <img src="./rust/apps/ios/app/icon-src/Assets.xcassets/AppIcon.appiconset/any.png" width="80" alt="此刻">
</p>

<p align="center">
  <strong>此刻</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/releases/tag/v2.1.0"><img src="https://img.shields.io/badge/iOS%20%E4%B8%8B%E8%BD%BD-2.1.0%20%28271%29-brightgreen?logo=apple&logoColor=white" alt="下载 iOS"></a>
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

**大版本首发**：此刻从单机笔记跃迁为可被 AI 与插件调用的笔记——配对后 AI 经加密通道读写、官方插件生态、声明式界面操控、离线指令队列与后台持续处理、分享内容卡；同时扩展、设置、权限与使用指南全面状态优先重构，首页按更新时间分组，编辑页新增页内查找。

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
- **与系统打通**：笔记进入系统下拉搜索与 Spotlight 聚合条目；App Intents 支持在快捷指令中打开 / 新建笔记、Siri 短语新建；端侧 Foundation Models 在支持的系统与设备上提供笔记摘要，不可用时自动降级、不影响记笔记。
- **选区认系统**：点按定位、双击选词、三击选段、全选与菜单都认 iOS 原生行为；卡片块长按拾起拖拽排序，文本块长按选字。
- **数据只在本机**：无需注册登录、没有云端同步，换设备靠 ZIP 备份迁移（见「存」与「隐私」）。
- **随屏幕形态排版**：手机竖屏单栏时间流，宽屏自动多列卡片网格（组内卡片全部展开、不折叠）；编辑器在足够宽时变双栏。

## 功能

细则认[使用说明](./docs/user/guide.md)，现行口径认[产品规格册](./docs/SPEC.md)。

### 📝 记

- 段落、标题、待办、引用、列表、分割线、代码块、Callout 提示块；图文卡片、图片卡片、画廊、文件附件、音乐卡片（粘贴链接或斜杠命令插入）
- 斜杠命令面板插入排版块，支持搜索筛选与最近使用；Markdown 语法块编辑态 / 渲染态双态，点到别处提交渲染、点渲染结果再编辑
- Markdown 自动渲染：粗体、斜体、删除线、行内代码、高亮、数学公式、脚注、上下标；`[[双链]]` 点按跳转、反向链接自动算出；`#标签` 正文蓝色文本、卡片上胶囊
- 标题胶囊居中点按即改；加图换图先长按卡片进入编辑状态（防误触，头像同理）
- 卡片块长按拾起拖拽排序；文本与 Markdown 块长按认原生选区
- 导出 Markdown、HTML、PDF（应用内生成）；首页多选批量导出（ZIP 打包或合并一份，进系统分享面）

### 👀 看

- 首页按时间分组、置顶、全文搜索（中文英文都能搜）；卡片左滑删除或置顶，长按多选
- 手机竖屏单栏时间流，宽屏多列网格；编辑器宽屏双栏（可选两栏独立滚动）
- 图片页看原图，双击或捏合缩放，GIF 自动播放

### 💾 存

- 笔记只存本机，无需登录、没有云端同步，离线可记（天气、链接卡片抓取等联网功能除外）
- ZIP 备份迁移：导出走系统分享面板，导入走系统文件选择器（口径与风险见[数据安全](./docs/user/data-safety.md)）；删除先进回收页可恢复，30 天自动清理默认开启、可关

### 🎨 调

- **文字大小**：跟随系统字号，或在设置里选一档应用内字号覆盖
- **界面语言**：简体中文、繁体中文、English、日本語、한국어，可跟随系统
- **背景与毛玻璃**：多种背景色、单篇背景图；跟随系统深浅色，减少透明度时自动降级实色
- **头像**：默认恐龙头像可换图；逐篇头像随备份迁移，首页个人头像仅存本机
- **天气**：首页天气需联网，设置数据区可看状态、填自己的天气服务密钥

### 界面预览

<details>
<summary>iPhone / Duo / iPad / Web 全套截图</summary>

**iPhone**：[首页](./screenshots/iphone-home.jpg?v=20261220) · [设置页](./screenshots/iphone-settings.jpg?v=20261220) · [手势预览](./screenshots/iphone-gestures.jpg?v=20261220) · [音乐卡](./screenshots/iphone-music.jpg?v=20261220) · [编辑页](./screenshots/iphone-editor-studio.jpg?v=20261220)

**Duo**：[首页](./screenshots/duo-home.jpg?v=20261220) · [设置页](./screenshots/duo-settings.jpg?v=20261220) · [手势预览](./screenshots/duo-gestures.jpg?v=20261220) · [音乐卡](./screenshots/duo-music.jpg?v=20261222) · [编辑页](./screenshots/duo-editor-studio.jpg?v=20261220)

**iPad**：[首页](./screenshots/ipad-home.jpg?v=20261220) · [设置页](./screenshots/ipad-settings.jpg?v=20261220) · [手势预览](./screenshots/ipad-gestures.jpg?v=20261220) · [音乐卡](./screenshots/ipad-music.jpg?v=20261222) · [编辑页](./screenshots/ipad-editor-studio.jpg?v=20261220)

**Web**：[首页](./screenshots/web-home.jpg) · [设置页](./screenshots/web-settings.jpg) · [手势预览](./screenshots/web-gestures.jpg) · [音乐卡](./screenshots/web-music.jpg) · [编辑页](./screenshots/web-editor-studio.jpg)

</details>

### 隐私

笔记只存本机、不上传；联网的只有天气（定位查天气）与链接卡片抓取（把你粘贴的链接发给代理服务），ZIP 备份目前无客户端加密。细节与保管方式见[数据安全](./docs/user/data-safety.md)。

## 快速开始

- **装 iOS**：[GitHub Releases](https://github.com/Overtrees/Moment/releases/tag/v2.1.0) 下载最新版 IPA，自行签名后安装（iOS 17 及以上）。
- **开 Web**：[canopies-moment.pages.dev](https://canopies-moment.pages.dev) 浏览器打开即写，可添加到主屏幕；两端数据彼此独立，跨端搬运走 ZIP 备份。
- **上手**：[使用说明](./docs/user/guide.md)（怎么记、怎么找、怎么导出）、[数据安全](./docs/user/data-safety.md)（备份与迁移）、[故障自救](./docs/user/troubleshooting.md)。

## 开发者入口

iOS 端 SwiftUI 界面经 UniFFI 调 Rust 核心（文档模型、存储、备份、公式都在核心里），Web 端同核心编译为 WASM。接手先认场景、只读对应文档：[文档索引与场景路由](./docs/DOCS.md)；产品裁定查[裁定日志](./docs/DECISIONS.md)，现行规格查[规格册](./docs/SPEC.md)。

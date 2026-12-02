<p align="center">
  <a href="https://canopies-moment.pages.dev"><img src="./rust/apps/web/Mynoteicon.png" width="80" alt="此刻"></a>
</p>

<p align="center">
  <strong>此刻</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/App-%E5%9C%A8%E7%BA%BF%E4%BD%93%E9%AA%8C-brightgreen" alt="App"></a>
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment" alt="Last Commit"></a>
</p>

<p align="center">
  中文 · <a href="./README.en.md">English</a>
</p>

有时候你只是想记一句话、存一张图、贴一个链接。  
不想先建目录，不想被一堆按钮打断，也不想为了记点东西先登录账号。  
「此刻」就是为这种场景做的：无需选择模版，打开就写，数据归你。

音乐链接贴进去自动变卡片、标题点一下就能改、顶部渐变随背景色自适应——这些细节你可能用着用着才会发现。

> 当前生产版本为 Rust 重构版：Web 端为 Rust Core + Dioxus Web，生产地址 [canopies-moment.pages.dev](https://canopies-moment.pages.dev)；另有 iOS 原生版（SwiftUI + UniFFI 接同一 Rust Core），现行版本 0.9.102（build 129）。原版实现已整栈退役移出仓库（仓库外只读归档），行为规格口径沉淀在《设计规范》与 `docs/` 两份原版规范。项目上下文一览见 [`CONTEXT.md`](./CONTEXT.md)，全部文档见文末[文档索引](#文档索引)。
>
> 在途（未交付）：Web 开屏重构与 Index 整体 Rust 化在独立 worktree 进行中，尚未并入本仓库、未部署，不得按已完成计。

## 这个 App 想解决什么问题

不是做一个"最强笔记系统"，而是做一个你愿意每天顺手打开的记录工具。

你会在这些时刻用到它：

- 🚇 地铁上突然想到一个点子，想马上记下
- 🎵 刷到一首歌，想留个卡片以后再听
- 📋 记会议要点、待办、灵感碎片，不想切来切去
- ✨ 对日常碎片化记录，想做个好看的排版

---

## 日常会用到的功能

### 📝 记
- 段落、标题、待办、引用、分割线、代码块、Callout 提示块
- 图文卡片、图片卡片、文件附件（图片自动渲染，PDF/Word 等文件支持点击系统分享）、音乐卡片（粘贴链接 / 斜杠命令插入，通过 Cloudflare Worker 抓取元数据，部分地区可能受限）
- 标题胶囊：文本居中，点按即改，编辑时从中心弹性变宽
- 斜杠命令面板：22 种排版命令，支持搜索筛选和最近使用
- Markdown 自动渲染（**粗体**、*斜体*、~~删除线~~、`行内代码`；应用内额外支持 ==高亮==、提示块、数学公式、双链、脚注、上标与下标）
- 单篇笔记可导出为 Markdown、HTML 或 PDF：Markdown 导出语义化内容与可表示的媒体链接；HTML/PDF 保留编辑器当前的卡片结构与样式，PDF 由浏览器打印生成

```md
> [!TIP]- 自定义标题
> 这里是可折叠的 **提示正文**。

行内公式 $x^2 + y^2 = z^2$，双链 [[另一篇笔记|自定义文字]]，脚注[^来源]，上标 ^(高1)^、下标 ~(低1)~。

$$
\frac{1}{2}
$$

[^来源]: 这里是脚注正文。
```

`> [!TIP]+ 标题` 会默认展开，`-` 会默认折叠。旧笔记里的 `:smile:` 等 emoji 短码，以及已停用的自定义标记（如 `!!提示`、`#标签`、`$标签$`、`->居中<-`），都会按原文显示，不会被转换或改写。

### 👀 看
- 首页按时间分组，信息一眼就能找到
- 手机竖屏保留时间线列表；手机横屏与平板使用三列方卡，宽桌面（1280px 起）使用四列
- 支持置顶、展开/收起长分组
- 图文卡片自动识别文件类型，图片显示原图，非图片文件可点击打开
- 平板和桌面编辑器采用双栏布局：两栏是各自独立的容器，可分别编辑、滚动与混排，任何块不整幅跨栏；笔记保存、撤销/重做及导出保留从左到右的内容顺序。较窄的手机横屏保持单栏
- 从编辑页返回时，首页从右侧跟随滑入，过渡自然

### 💾 存
- 默认本地保存（Web 端：SQLite 为主存、IndexedDB 镜像双写，均在本机浏览器内；双写观察期至 2026-12-12，期满按对账判据再定切换）
- ZIP 导出/导入（含所有图片、附件与头像），导入经整包校验后全量替换
- 本地记录、单篇导出和 ZIP 备份都无需注册登录

### 🎨 调
- 字号切换
- 笔记背景色（8 色可选，顶部渐变自适应背景色）
- 头像（默认恐龙头像，可自定义，随 ZIP 备份导出/导入）
- 毛玻璃样式按明暗主题、透明度偏好和浏览器能力回退，并保留可读边界

---

## 和常见笔记工具不一样的地方

| | 其他笔记 | 此刻 |
|---|---|---|
| **组织体系** | 文件夹 / 标签树 / 数据库 | 打开就写，时间流 |
| **账号** | 强制注册登录 | 无需登录 |
| **数据** | 默认存服务端 | 默认存本地，ZIP 备份由你自己保管 |
| **外观** | 功能优先 | iOS 原生感（毛玻璃、过渡、圆角） |

---

## 界面预览

<details>
<summary>点击展开截图</summary>

### 首页
![首页列表](./screenshots/list-view.jpg)

### 编辑页
![编辑页面](./screenshots/editor-view.jpg)

### 设置页
![设置页面](./screenshots/settings-view.jpg)

### 备份页
![备份页面](./screenshots/backup-view.jpg)

### 音乐卡片
![音乐卡片](./screenshots/music-card.jpg)

</details>

---

## 快速开始

```bash
bash rust/apps/web/build.sh        # 构建 Rust 版到 dist/
bash scripts/verify_rustweb.sh     # 静态一致性检查（38 节）
bash tests/run_all_tests.sh              # 浏览器回归全量（测试分工见 CONTEXT.md）
```

部署与推送是带判据的流程，不在此展开：Web 端以完整构建部署到 Cloudflare Pages（生产 [canopies-moment.pages.dev](https://canopies-moment.pages.dev)），部署后须核对线上与归档一致；iOS 出包以 tree 云机优先、本机兜底（构建与冒烟流程见 `rust/apps/ios/app/build-app2.sh` 与 `smoke_ios.sh`）。全景见 [`CONTEXT.md`](./CONTEXT.md) 的「构建 / 验证 / 部署（一行版）」，推送细节见 [`PUSH.md`](./PUSH.md)。

---

## 隐私

- 默认笔记和附件保存在本机浏览器存储（SQLite + IndexedDB）；导出的 ZIP 备份目前没有客户端加密。
- 天气功能会自动请求浏览器定位；定位不可用时会尝试 IP 定位，并把坐标发送给天气服务查询天气与城市（和风主用、彩云兜底）。此功能需要网络与部署时注入的 API 配置。
- 链接元数据和图片代理请求会把目标 URL 发送到 `mynote.overtrees.workers.dev`；Worker 实现不在本仓库中，无法从此仓库确认其日志、转发或保留策略。
- 当前版本不提供云备份：笔记只在本机与你手动导出的 ZIP 之间移动，不会上传到任何账号。
- 自定义头像保存在本机（并包含在 ZIP 备份中）；浏览器本身也会向天气服务和 Worker 等发送必要请求。

---

## 技术概要

- 生产实现：Web 端为 Rust（Dioxus 0.7 DOM Web + Rust Core）构建为 WebAssembly；静态资源全部使用仓库内资源，不依赖运行时 CDN；Service Worker 预缓存本地资源，首次缓存完成后支持离线编辑。系统结构与数据流见 [`ARCHITECTURE.md`](./ARCHITECTURE.md)。
- iOS 原生版：SwiftUI 应用经 UniFFI（`rust/crates/ffi`）接同一 Rust Core，bundle id `com.canopies.moment`，现行 0.9.102（build 129）；当前为测试签名（TEST SIGNING，Team ZP7KP7TN22）分发——卖家签名路线已于 2026-11-28 关闭，iCloud、正式推送等能力等个人 Developer 账号就绪后一次办齐。出包以 tree 云机优先、本机兜底。
- 本地存储：SQLite（OPFS SAHPool，存储 Worker 化）主写 + IndexedDB 镜像双写（观察期至 2026-12-12），附件为文件式存储；写路径、迁移与对账纪律见 [`DEVELOPMENT.md`](./DEVELOPMENT.md#二数据与存储纪律)。
- 数学公式：Web 端由 Rust Core 纯 Rust 渲染为 MathML，不依赖 KaTeX 的 JS 运行时；iOS 原生版口径不同，经 JavaScriptCore 内 MathJax 渲染为 SVG。
- 天气查询、链接元数据与图片代理是联网服务（Cloudflare Worker），断网时不可用；本地笔记编辑与存储不受影响。
- 原版（React 18 UMD）已整栈退役、不再是线上实现，规格口径以《设计规范》为准（原版规范已降级证据层，见 `docs/reports/engineering-notes.md` 等）；目录地图见 [`CONTEXT.md`](./CONTEXT.md#架构与目录地图)。Rust 版回归矩阵见 [`TESTING.md`](./TESTING.md)。

目录结构（仓库实际）：

- `rust/crates/core`（`moment-core`：文档模型、迁移、备份 ZIP、公式 MathML）、`rust/crates/storage`（`moment-storage`：SQLite/FTS5）、`rust/crates/ffi`（`moment-ffi`：UniFFI 导出面）
- `rust/apps/web`（Dioxus Web 应用）、`rust/apps/storage-worker`（存储 Worker）、`rust/apps/ios`（SwiftUI 应用与构建/冒烟脚本）、`rust/apps/sqlite-spike`（已退役，仅留 `SPIKE_REPORT.md`）
- `docs/`（工作流、原版规范与 `reports/` 过程报告）、`scripts/`（静态门与检查脚本）、`tests/`（浏览器回归探针）、`screenshots/`（界面预览图）

---

## 文档索引

本仓库的事实源按主题分工在下列文档中，README 只作总入口，不另存第二份细节。

| 文档 | 何时读它 |
|---|---|
| [`使用说明`](./docs/user/guide.md) | 使用者先读：怎么写、卡片与图片、搜索、双栏、单篇导出、设置项 |
| [`数据安全`](./docs/user/data-safety.md) | 数据存在哪、ZIP 备份怎么保全与迁移、哪些操作会丢数据 |
| [`故障自救`](./docs/user/troubleshooting.md) | 打不开、空白、变慢时：救援面板步骤与找开发者要带什么 |
| [`README.en.md`](./README.en.md) | English version of this page |
| [`CONTEXT.md`](./CONTEXT.md) | 接入首读：一页看完项目现状、地址、架构地图、红线速查 |
| [`docs/retrospect-2026-11-21-27.md`](./docs/retrospect-2026-11-21-27.md) | 查 2026-11-21→27 阶段回顾：Web/iOS 分章的改进、修复定因、机制建设与 reports 索引 |
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | 查系统结构、模块分工与数据流 |
| [`DEVELOPMENT.md`](./DEVELOPMENT.md) | 动代码前：工程红线、数据与存储纪律、测试与部署纪律 |
| [`DESIGN.md`](./DESIGN.md) | 动界面前：已定案的 UI/UX 口径及每项出处 |
| [`DEVELOPMENT.md`](./DEVELOPMENT.md)（教训沉淀章节） | 排障与评审时：已实证的坑（现象 → 根因 → 规矩）与验证纪律（原《教训沉淀》已合并入《开发规范》独立章节，不再有独立文件） |
| [`CHANGELOG.md`](./CHANGELOG.md) | 查版本沿革：Rust 版生产里程碑 + 原版 2.x 历史 |
| [`TESTING.md`](./TESTING.md) | 跑回归时：现行测试矩阵与守门清单 |
| [`PUSH.md`](./PUSH.md) | 推送 GitHub 时：经典 PAT 钥匙串流程与核对判据 |
| 过程性报告（`docs/reports/`，索引见 [`docs/DOCS.md`](./docs/DOCS.md)） | 历史审计与确诊记录，保留原样；追溯某项决策的原始证据时查 |

原版工程与视觉规范均已降级证据层（[`engineering-notes.md`](./docs/reports/engineering-notes.md)、[`moment-visual-language.md`](./docs/reports/moment-visual-language.md)，视觉规范的现行内容已并入《设计规范》）；与 Rust 口径冲突时以 [`DESIGN.md`](./DESIGN.md) 与 [`DEVELOPMENT.md`](./DEVELOPMENT.md) 为准。

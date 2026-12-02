<p align="center">
  <a href="https://canopies-moment.pages.dev"><img src="./rust/apps/web/Mynoteicon.png" width="80" alt="此刻"></a>
</p>

<p align="center">
  <strong>此刻</strong>
</p>

<p align="center">
  <a href="https://github.com/Overtrees/Moment/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT License"></a>
  <a href="https://canopies-moment.pages.dev"><img src="https://img.shields.io/badge/App-%E5%9C%A8%E7%BA%BF%E4%BD%93%9A%8C-brightgreen" alt="App"></a>
  <a href="https://github.com/Overtrees/Moment/commits/main"><img src="https://img.shields.io/github/last-commit/Overtrees/Moment" alt="Last Commit"></a>
</p>

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-02
> 定位：项目门面（用户向）：这是什么、先看哪几页、功能与双端差异总览。
> 事实源：门面事实以现行版本与 CONTEXT 为准，本文只作总览；更新触发：功能面、现行版本或入口链接变化时。


<p align="center">
  中文 · <a href="./README.en.md">English</a>
</p>

有时候你只是想记一句话、存一张图、贴一个链接。
不想先建目录，不想被一堆按钮打断，也不想为了记点东西先登录账号。
「此刻」就是为这种场景做的：无需选择模版，打开就写，数据归你。

音乐链接贴进去自动变卡片、标题点一下就能改、顶部渐变随背景色自适应——这些细节你可能用着用着才会发现。

「此刻」有两个版本，功能对齐、数据各自保存在本机：

- **Web 版**：打开 [canopies-moment.pages.dev](https://canopies-moment.pages.dev) 就能用，不用安装。
- **iOS 版**：装在 iPhone / iPad 上的原生应用，现行版本 0.9.102。

下文凡是两端有别的地方都会标明是哪一端；没标的，就是两端一致。

## 这个 App 想解决什么问题

不是做一个"最强笔记系统"，而是做一个你愿意每天顺手打开的记录工具。

你会在这些时刻用到它：

- 🚇 地铁上突然想到一个点子，想马上记下
- 🎵 刷到一首歌，想留个卡片以后再听
- 📋 记会议要点、待办、灵感碎片，不想切来切去
- ✨ 对日常碎片化记录，想做个好看的排版

---

## 先看这几页

- [使用说明](./docs/user/guide.md)：日常怎么记、怎么找、怎么导出，一页上手。
- [数据安全](./docs/user/data-safety.md)：笔记存在哪、怎么备份、换设备怎么迁移、哪些操作会丢数据。
- [故障自救](./docs/user/troubleshooting.md)：打不开、变慢、显示异常时，先试这几步。
- English: [README in English](./README.en.md).

---

## 日常会用到的功能

### 📝 记（两端一致）

- 段落、标题、待办、引用、分割线、代码块、Callout 提示块
- 图文卡片、图片卡片、画廊、文件附件（图片自动渲染，PDF / Word 等文件点击用系统方式打开或分享）、音乐卡片（粘贴链接或用斜杠命令插入，联网抓取封面与信息，部分地区可能受限）
- 标题胶囊：文本居中，点按即改，编辑时从中心弹性变宽
- 斜杠命令面板：22 种排版命令，支持搜索筛选和最近使用
- Markdown 自动渲染（**粗体**、*斜体*、~~删除线~~、`行内代码`；应用内额外支持 ==高亮==、提示块、数学公式、双链、脚注、上标与下标）
- 加图和换图要先长按卡片进入编辑状态，才能添加、更换、删除图片——这是有意的防误触设计，头像换图同理（长按头像进入编辑状态再换）
- 长按块可以拖动排序；正在编辑的块长按是选文字，不会误触发拖动
- 单篇笔记可导出为 Markdown、HTML 或 PDF：Markdown 导出语义化内容与可表示的媒体链接；HTML / PDF 保留编辑器当前的卡片结构与样式（PDF 由打印生成）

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

### 👀 看（两端一致）

- 首页按时间分组，支持置顶、展开 / 收起长分组，顶部搜索全文检索（中文、英文都能搜）
- 手机上是单栏时间流；横屏、平板与宽屏桌面上首页变多列方卡，编辑器变双栏——两栏是各自独立的容器，可分别编辑、滚动与混排，任何块不整幅跨栏；保存、撤销 / 重做及导出保留从左到右的内容顺序
- 点开图片进入图片页看原图，可双击或双指捏合缩放，GIF 自动播放

### 💾 存（两端有别，逐项标明）

- **保存在哪**：Web 版存在你浏览器的本机存储里；iOS 版存在 App 的本机数据库与文件区里。两端都是「只在这台设备上」。
- **账号与同步（两端一致）**：无需注册登录，没有云端同步——一端写的内容不会自动出现在另一端。
- **备份与迁移（两端一致）**：设置里导出 ZIP 备份（含全部笔记、图片、附件与头像），导入时整包校验后全量替换；换设备、两端之间搬数据都靠它。细节和风险提示见 [数据安全](./docs/user/data-safety.md)。

### 🎨 调（两端有别，逐项标明）

- **文字大小**：Web 版是应用内三档（小 / 中 / 大）；iOS 版默认跟随系统的文字大小设置，也可以在设置里选应用内档位。
- **笔记背景色（两端一致）**：8 色可选，顶部渐变随背景色自适应。
- **头像（两端一致）**：默认是恐龙头像，可换成自己的图片，随 ZIP 备份一起导出 / 导入。
- **天气（两端一致）**：首页天气需要定位与联网，拒绝定位不影响记笔记。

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

以下截图为现行版本在生产站的重拍（2026-12-02），均为完整展示：长内容面（首页、音乐卡）用全页长截图或单幅全入镜拍摄，不放分页裁切图充数。首页与音乐卡的数据为独立环境中的种子/示例数据。

**首页**

![首页](./screenshots/list-view.jpg)

**编辑页**

![编辑页](./screenshots/editor-view.jpg)

**设置页**

![设置页](./screenshots/settings-view.jpg)

**备份与恢复**

![备份与恢复](./screenshots/backup-view.jpg)

**音乐卡**

![音乐卡](./screenshots/music-card.jpg)

---

## 隐私

一句话：你的笔记只在本机和你手动导出的 ZIP 之间移动，不会上传到任何账号。展开说：

- 导出的 ZIP 备份目前没有客户端加密，文件落在谁手里谁能打开，保管方式见 [数据安全](./docs/user/data-safety.md)。
- 天气功能会请求定位（Web 版用浏览器定位，iOS 版用系统定位），并把坐标发送给天气服务查询天气与城市（和风主用、彩云兜底）；拒绝定位不影响记笔记。
- 生成音乐 / 链接卡片时，会把你粘贴的链接地址发送给代理服务抓取标题、封面等信息；图片代理同理。代理服务的实现不在本仓库中，其日志与保留策略无法从本仓库确认。

---

## 开发者向

架构一句话：Web 与 iOS 共用同一个 Rust 核心（文档模型、存储、备份、公式都在核心里），Web 端用 Dioxus 把核心编译成 WebAssembly 跑在浏览器里，iOS 端是 SwiftUI 界面经 UniFFI 调用同一个核心。系统结构与数据流见 [`ARCHITECTURE.md`](./ARCHITECTURE.md)，项目现状一页通览见 [`CONTEXT.md`](./CONTEXT.md)。

### 按端办事

| | Web | iOS |
|---|---|---|
| 构建 | `bash rust/apps/web/build.sh`（构建到 `dist/`） | 在 tree 云机（本机兜底）跑 `rust/apps/ios/app/build-app2.sh` |
| 验证 | `bash scripts/verify_rustweb.sh`（静态一致性检查）；`bash tests/run_all_tests.sh`（浏览器回归全量） | `rust/apps/ios/app/smoke_ios.sh`（全量冒烟，含静态门 `verify_ios.sh` 与核心测试） |
| 部署 / 分发 | 完整构建部署到 Cloudflare Pages，部署后核对线上与归档一致 | 出 ipa 安装包，当前为测试签名分发（正式签名与 iCloud、推送等能力待个人开发者账号就绪后办理） |
| 流程细节 | [`CONTEXT.md`](./CONTEXT.md) 的「构建 / 验证 / 部署（一行版）」与 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) | 同左，出包纪律见 [`DEVELOPMENT.md`](./DEVELOPMENT.md) |

### 两端实现有别的三处（效果一致，做法不同）

- **本地存储**：Web 版是浏览器里的 SQLite（OPFS）主存 + IndexedDB 镜像双写（双写观察期至 2026-12-12，期满按对账判据再定）；iOS 版是 App 内的 SQLite 单存。写路径与迁移纪律见 [`DEVELOPMENT.md`](./DEVELOPMENT.md)。
- **数学公式**：Web 版由 Rust 核心直接渲染为 MathML；iOS 版经 JavaScriptCore 内的 MathJax 渲染为 SVG。
- **开屏**：Web 版开屏总时长 1.5 秒（含就绪等待）；iOS 版用原生开屏，两端时长口径有意不同。

推送 GitHub 走经典 PAT 的钥匙串流程，见 [`PUSH.md`](./PUSH.md)。测试矩阵见 [`TESTING.md`](./TESTING.md)。

---

## 文档索引

本仓库的事实源按主题分工在下列文档中，README 只作总入口，不另存第二份细节。

| 文档 | 何时读它 |
|---|---|
| [`docs/user/guide.md`](./docs/user/guide.md)（使用说明） | 使用者先读：怎么写、卡片与图片、搜索、双栏、单篇导出、设置项 |
| [`docs/user/data-safety.md`](./docs/user/data-safety.md)（数据安全） | 数据存在哪、ZIP 备份怎么保全与迁移、哪些操作会丢数据 |
| [`docs/user/troubleshooting.md`](./docs/user/troubleshooting.md)（故障自救） | 打不开、空白、变慢时：救援面板步骤与找开发者要带什么 |
| [`README.en.md`](./README.en.md) | 本页英文版 |
| [`CONTEXT.md`](./CONTEXT.md) | 接入首读：一页看完项目现状、地址、架构地图、红线速查 |
| [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) | 做事流程：构建、部署、出包与文档回写的操作链 |
| [`ARCHITECTURE.md`](./ARCHITECTURE.md) | 查系统结构、模块分工与数据流 |
| [`DEVELOPMENT.md`](./DEVELOPMENT.md) | 动代码前：工程红线、数据与存储纪律、测试与部署纪律；其教训沉淀章节收录已实证的坑（现象 → 根因 → 规矩）与验证纪律（原《教训沉淀》已合并入此文件，不再有独立文件） |
| [`DESIGN.md`](./DESIGN.md) | 动界面前：已定案的 UI/UX 口径及每项出处 |
| [`CHANGELOG.md`](./CHANGELOG.md) | 查版本沿革：Rust 版生产里程碑 + 原版 2.x 历史 |
| [`TESTING.md`](./TESTING.md) | 跑回归时：现行测试矩阵与守门清单 |
| [`PUSH.md`](./PUSH.md) | 推送 GitHub 时：经典 PAT 钥匙串流程与核对判据 |
| [`docs/retrospect-2026-11-25-12-02.md`](./docs/retrospect-2026-11-25-12-02.md) | 查 2026-11-25 → 12-02 阶段回顾：Web / iOS 分章的改进、修复定因、机制建设与 reports 索引 |
| 过程性报告（`docs/reports/`，索引见 [`docs/DOCS.md`](./docs/DOCS.md)） | 历史审计与确诊记录，保留原样；追溯某项决策的原始证据时查 |

原版（React 实现）已整栈退役、不再是线上实现；原版工程与视觉规范已降级为证据层（[`engineering-notes.md`](./docs/reports/engineering-notes.md)、[`moment-visual-language.md`](./docs/reports/moment-visual-language.md)），视觉规范的现行内容已并入《设计规范》；与 Rust 口径冲突时以 [`DESIGN.md`](./DESIGN.md) 与 [`DEVELOPMENT.md`](./DEVELOPMENT.md) 为准。

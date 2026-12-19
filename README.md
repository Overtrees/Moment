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
  <a href="./docs/DOCS.md">文档索引</a>
</p>

有时候你只是想记一句话、存一张图、贴一个链接。
不想先建目录，不想被一堆按钮打断，也不想为了记点东西先登录账号。
「此刻」就是为这种场景做的：无需选择模板，打开就写，数据归你。

音乐链接贴进去自动变卡片——这种顺手的小惊喜，用着用着还会发现更多。

「此刻」有两个版本：**Web 版**（[canopies-moment.pages.dev](https://canopies-moment.pages.dev)，不用安装）与 **iOS 版**（iPhone / iPad 上的原生应用，iOS 17 及以上）。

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

### 📝 记

- 段落、标题、待办、引用、无序列表、有序列表、分割线、代码块、Callout 提示块
- 图文卡片、图片卡片、画廊、文件附件（图片自动渲染，PDF / Word 等文件点击用系统方式打开或分享）、音乐卡片（粘贴链接或用斜杠命令插入，经代理服务联网抓取封面与信息，部分地区可能受限）
- 标题胶囊：文本居中，点按即改，编辑时从中心弹性变宽
- 斜杠命令面板：可插入排版块，支持搜索筛选和最近使用。两端的 Markdown 语法块（含标题、列表、待办、引用、代码、分割线、提示块、行内/块级公式等；卡片/媒体除外）采用编辑态 / 渲染态双态：插入后先出编辑态保留语法骨架，焦点离开本块（点到别处）即提交渲染，点渲染结果可再编辑；待办、列表、代码、公式按回车续项（空项 / 空行回车才提交），其余块回车即提交，Shift+Enter 只换行不提交；分割线先出 `---`、提交后成线。Web 版预览态点待办勾选可翻勾且留在预览，点文字仍进编辑；导出 HTML 的勾选与界面同为圆圈
- Markdown 自动渲染（**粗体**、*斜体*、~~删除线~~、`行内代码`；应用内额外支持 ==高亮==、提示块、数学公式、脚注、上标与下标；[[双链]] 点按即可跳到对应笔记，引用了本篇的笔记会自动算出反向链接）
- 加图和换图要先长按卡片进入编辑状态，才能添加、更换、删除图片——这是有意的防误触设计，头像换图同理（长按头像进入编辑状态再换）
- 长按块可以拖动排序；正在编辑的块长按是选文字，不会误触发拖动
- 笔记可导出为 Markdown、HTML 或 PDF；首页长按进入多选后也可批量导出，多篇可打包为 ZIP（每篇一个文件）或合并为一份。Markdown 导出语义化内容与可表示的媒体链接；HTML 尽量保留编辑器当前的卡片结构与样式，PDF 尽量保留并按纸面分页适配

```md
> [!TIP]- 自定义标题
> 这里是可折叠的 **提示正文**。

行内公式 $x^2 + y^2 = z^2$，双链 [[另一篇笔记|自定义文字]]，脚注[^来源]，上标 ^(高1)^、下标 ~(低1)~。

$$
\frac{1}{2}
$$

[^来源]: 这里是脚注正文。
```

`> [!TIP]+ 标题` 会默认展开，`-` 会默认折叠。`#标签` 是现行标签写法：iOS 版正文显示为蓝色文本、卡片上显示为胶囊；Web 版正文显示为带 `#` 的胶囊。旧笔记里的 `:smile:` 等 emoji 短码，以及已停用的自定义标记（如 `!!提示`、`$标签$`、`->居中<-`），都会按原文显示，不会被转换或改写。

### 👀 看

- 首页按时间分组，支持置顶、展开 / 收起长分组，顶部搜索全文检索（中文、英文都能搜）
- 手机竖屏是单栏时间流；宽度达到 600px 起首页为二列方卡，768px 起三列，1100px 起四列（横屏小宽同公式）。编辑器在足够宽时变双栏，窄横屏仍为单栏——双栏时两栏是各自独立的容器，可分别编辑、滚动与混排，任何块不整幅跨栏；保存、撤销 / 重做及导出保留从左到右的内容顺序
- 点开图片进入图片页看原图，可双击或双指捏合缩放，GIF 自动播放
- 图文卡会自动识别文件类型：图片显示原图，其他文件点击打开
- 从编辑页返回时，首页从右侧跟随滑入
- iOS 版与系统打通：笔记进入 Spotlight 系统搜索；App Intents 支持在快捷指令中打开 / 新建笔记；端侧 Foundation Models 在支持的系统与设备上提供摘要、标题与标签建议，不可用时自动降级、不影响记笔记

### 💾 存

- **保存在哪**：笔记只保存在这台设备上（Web 版在浏览器的本机存储里，iOS 版在 App 的本机数据区里），不上传任何账号。
- **账号与同步**：无需注册登录，没有云端同步——一端写的内容不会自动出现在另一端。
- **备份与迁移**：设置里导出 ZIP 备份（含全部笔记、图片、附件与逐篇笔记头像；首页个人头像仅保存在本机，不随备份迁移），导入时整包校验后可选择合并（先预览新增，相同内容跳过，冲突内容以副本并入）或全量替换覆盖；换设备、两端之间搬数据都靠它。细节和风险提示见 [数据安全](./docs/user/data-safety.md)。
- **回收页**：删掉的笔记先进回收页（设置 → 数据区 → 回收页），可以恢复任意一篇；待删超过 30 天的笔记会在启动时自动彻底删除（默认开启，可在回收页关闭），也可手动彻底删除。
- **离线可用**：Web 版首次打开后，静态资源由 Service Worker 预缓存，之后没网也能打开、编辑与保存（天气、音乐 / 链接卡片抓取等联网功能除外）。

### 🎨 调

- **文字大小**：可按喜好调整（两端的调法见[使用说明](./docs/user/guide.md)）。
- **界面语言**：简体中文、繁体中文、English、日本語、한국어 五种可选，可跟随系统。
- **笔记背景**：8 种背景色可选，顶部渐变随背景色自适应；iOS 版还可为单篇笔记设置背景图。
- **毛玻璃**：界面跟随系统深浅色；控件与卡片带毛玻璃质感，会随系统减少透明度的设置与浏览器支持情况自动降级为实色，保证边缘始终可读。
- **头像**：默认是恐龙头像，可换成自己的图片。逐篇笔记头像随 ZIP 备份一起导出 / 导入；首页个人头像仅保存在本机，不随备份迁移。
- **天气**：首页天气需要联网，并会使用设备 / 浏览器定位或 IP 粗略定位（定位数据怎么用，见「隐私」节）。

---

## 和常见笔记工具不一样的地方

| | 其他笔记 | 此刻 |
|---|---|---|
| **组织体系** | 文件夹 / 标签树 / 数据库 | 打开就写，时间流 |
| **账号** | 强制注册登录 | 无需登录 |
| **外观** | 功能优先 | iOS 原生感（毛玻璃、过渡、圆角） |

---

## 界面预览

**首页**

![首页](./screenshots/list-view.jpg?v=20261219)

**编辑页**

![编辑页](./screenshots/editor-view.jpg?v=20261219)

**搜索（Duo 展开态）**

![搜索](./screenshots/search-duo.jpg?v=20261219)

**设置页**

![设置页](./screenshots/settings-view.jpg?v=20261202)

**备份与恢复**

![备份与恢复](./screenshots/backup-view.jpg?v=20261202)

**音乐卡**

![音乐卡](./screenshots/music-card.jpg?v=20261202)

---

## 隐私

存放与备份的口径见上「存」节，这里只补三件容易忽略的事：

- 导出的 ZIP 备份目前没有客户端加密，文件落在谁手里谁能打开，保管方式见数据安全页。
- 天气功能会先请求设备 / 浏览器定位；定位不可用时改用 IP 粗略定位，并把坐标发送给天气服务查询天气与城市（和风主用、彩云兜底）。拒绝定位不影响记笔记，但天气仍可能使用 IP 定位。
- 生成音乐 / 链接卡片时，会把你粘贴的链接地址发送给代理服务（`mynote.overtrees.workers.dev`）抓取标题、封面等信息；图片代理同理（同一域名）。代理服务的实现不在本仓库中，其日志与保留策略无法从本仓库确认。

---

## 开发者向

架构一句话：Web 与 iOS 共用同一个 Rust 核心（文档模型、存储、备份、公式都在核心里），Web 端用 Dioxus 0.7 把核心编译成 WebAssembly 跑在浏览器里，iOS 端是 SwiftUI 界面经 UniFFI 调用同一个核心（bundle id `com.canopies.moment`，部署目标 iOS 17.0）。系统结构与数据流见 [`ARCHITECTURE.md`](./ARCHITECTURE.md)，项目现状一页通览见 [`CONTEXT.md`](./CONTEXT.md)。

Web 版静态资源全部随仓库交付、无运行时 CDN 依赖，Service Worker 预缓存本地资源，首次缓存后离线可编辑。天气查询、链接元数据与图片代理是联网服务（Cloudflare Workers），离线不可用，本地记笔记与存储不受影响。原 React 18 实现已完全退役、不再是生产运行形态；旧规格已降入证据层，现行口径以根规范为准（见 `docs/reports/engineering-notes.md` 等）。

### 按端办事

| | Web | iOS |
|---|---|---|
| 构建 | `bash rust/apps/web/build.sh`（构建到 `dist/`） | 在构建机上跑 `rust/apps/ios/app/build-app2.sh` |
| 验证 | `bash scripts/verify_rustweb.sh`（静态一致性检查）；`bash tests/run_all_tests.sh`（浏览器回归全量） | `rust/apps/ios/app/smoke_ios.sh`（出包门：默认按改动范围跑契约与相关断言，`--full` 全量，含静态门 `verify_ios.sh` 与核心测试） |
| 部署 / 分发 | Web 版构建产物部署于 Cloudflare Pages | iOS 版以 .ipa 安装包形式分发 |
| 流程细节 | [`CONTEXT.md`](./CONTEXT.md) 的「构建 / 验证 / 部署（一行版）」与 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) | 同左，出包纪律见 [`DEVELOPMENT.md`](./DEVELOPMENT.md) |

### 两端实现有别的三处（效果一致，做法不同）

- **本地存储**：Web 版以浏览器里的 SQLite（OPFS SAHPool，存储在 Worker 中）为唯一主存（纯 SQLite 默认）；IndexedDB 只留 OPFS 不可用时的会话降级与 `?backend=idb` 救援 / 回滚入口，旧镜像不再更新；附件以文件形式存储。iOS 版是 App 内的 SQLite 单存。写路径与迁移纪律见 [`DEVELOPMENT.md`](./DEVELOPMENT.md)。
- **数学公式**：Web 版由 Rust 核心以纯 Rust 直接渲染为 MathML（无 KaTeX 运行时）；iOS 版经 JavaScriptCore 内的 MathJax 渲染为 SVG。
- **开屏**：Web 版开屏总时长 1.5 秒（含就绪等待）；iOS 版用原生开屏，两端时长口径有意不同。

开发规范见 [`DEVELOPMENT.md`](./DEVELOPMENT.md)；测试矩阵见 [`TESTING.md`](./TESTING.md)。

### 仓库布局

按实际结构：

- `rust/crates/core`（moment-core：文档模型、迁移、备份 ZIP、MathML 公式）、`rust/crates/storage`（moment-storage：SQLite / FTS5）、`rust/crates/ffi`（moment-ffi：UniFFI 接口面）
- `rust/apps/web`（Dioxus Web 应用）、`rust/apps/storage-worker`（存储 Worker）、`rust/apps/ios`（SwiftUI 应用与其构建 / 冒烟脚本）、`rust/apps/sqlite-spike`（已退役，仅余 `SPIKE_REPORT.md`）
- `docs/`（`DOCS.md` 总索引、`user/` 用户文档、WORKFLOW 工作流、`archive/` 旧规格、`reports/` 过程报告）、`scripts/`（静态门禁与检查）、`tests/`（浏览器回归探针）、`screenshots/`（界面预览图）
- `bridge/relay`（中继 Worker）、`tools/`（探针与本地工具）、`.github/workflows/`（CI：Web 构建、iOS 模拟器、Assets.car 编译）

---

## 两端差异

上面的功能总览两端通用；两端具体差异的总览见 [`PLATFORM.md`](./PLATFORM.md)，分端的操作说明见[使用说明](./docs/user/guide.md)。

---


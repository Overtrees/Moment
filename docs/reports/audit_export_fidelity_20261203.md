# 排查报告：原生导出三格式（MD / HTML / PDF）与编辑页复刻一致性

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：已被 docs/reports/impl_export_snapshot_rewrite_20261203.md 取代

日期：2026-12-03。范围：原生（iOS）单篇导出链 vs 编辑页当前页面，逐项 × 逐格式。
方法：① 三条导出链与编辑页六面源码通读；② 生成器级实证——`ExportGen` 原码以本地
swiftc + 桩 BlockState（成员语义逐项照 MomentLibraryTypes.swift 真实派生）编译实跑，
喂含 16 类块的合成文档，MD/HTML 输出逐字入账（/tmp/exportprobe，输出摘录见 §4）；
③ 桥实证：两轮 `bridge_status` 均回 `app_offline`（App 未在前台），且桥工具/场景
清单无任何导出工具——真机导出物对照本轮不可达（见 §6 待验清单）。
证据分级：proven = 源码通读 + 生成器实跑/全仓核查坐实；inferred = 代码推断未真机验；
unknown = 需真机/用户动作。

## 0. 总定性（先行）

**原生导出链不是编辑页的复刻，而是独立的极简语义生成器，且从未与 Web 导出口径对齐。**

- 原生：`ExportGen`（MomentExport.swift，全 232 行）自写块映射 + 一行硬编码 CSS
  （`body{font-family:-apple-system…;max-width:720px;color:#1a1a1a}`），**零引用**
  MomentTokens 令牌单源、零引用编辑页任何视图/样式。PDF = 同一份 HTML 经离屏
  WKWebView（612×792pt、baseURL nil）createPDF，无独立排版。
- Web 同功能（rust/apps/web/src/editor/export.rs，1890 行）是**快照复刻**口径：正文
  优先取编辑页实时 DOM 快照、页眉取真实坞克隆（chrome 快照 + 实测高度）、主题变量
  与页面底色（effective_bg）钉入文档、本地图/附件以 data: URL 内嵌、缺失出「图片
  未能导出」占位、恐龙头像 SVG 兜底与应用内共用 DINO_PATHS 单源。
- 原生导出入口注释自称「Web 口径：MD/HTML/PDF 三路」（MomentEditorModelDragExport
  .swift），与 Web 实际口径完全不是一回事。编辑页历经头像（72 圆 + 恐龙/自定义）、
  标题胶囊、自定义背景图 + 模糊面纱、双栏、卡片形态多次改版，**导出侧从未同步过
  任何一轮**——本报告的差异属同一型：不是某处漏改，而是整链未对齐（见 §5 归类）。

数据面决定项（proven）：`exportFile(format:)` / `exportPDF` 只把 `title + blocks`
传给生成器——头像数据、bgColor、bgImageFileId、meta（日期·字数）、栏布局在调用点
即被丢弃，生成器内部无论如何也复刻不出来。

## 1. 逐项对照表

编辑页基准（均 proven，源码见 §3 索引）：页眉 = 左 46 玻璃圆返回钮（chevron）/
中标题坞（72 头像圆 + 66 高玻璃胶囊，标题 14 粗体居中、非编辑态超 10 标量截断
前 10 + 「…」、副行 10px meta = 相对时间 · 字数）/ 右 46 玻璃圆 ••• 钮（键盘态
延展为完成胶囊）；背景 = UIKit 合成层三级派生（图 > 色 > 默认），图面为模糊图
+ BgVeilPolicy 自适应面纱 + BgFillPolicy 三态铺满，无背景时根色浅 #DAE3F0 /
深 #000000；正文上距 155、横距 16，宽屏双栏（flow 整页滚 / independent 栏内滚，
文本块 72ch≈640 居中、媒体满栏），尾部有反向链接区。

| # | 项 | MD | HTML | PDF |
|---|---|---|---|---|
| 1 | 头像（自定义） | 无此元素（形态必然，Web MD 同） | **缺失** | **缺失**（同 HTML） |
| 1 | 头像（默认恐龙） | 无此元素（形态必然） | **缺失**（Web 有 SVG 兜底同源路径） | **缺失** |
| 2 | 标题胶囊形态 | 无（标题作 `# 标题`，语义格式必然） | **缺失**：裸 `<h1>` 全文，无胶囊/玻璃/居中/截断 | **缺失**（同 HTML） |
| 2 | 标题 meta 行（日期·字数） | **缺失**（Web MD 同样无，可接受） | **缺失**（Web 页眉含 subtitle） | **缺失** |
| 3 | 返回按钮 | 无此元素（形态必然） | **缺失**（Web 导出页眉含静态返回字形） | **缺失** |
| 4 | 更多按钮/菜单 | 无此元素（形态必然） | 钮**缺失**（Web 含静态 ••• 字形）；菜单面板为交互件，静态导出无此元素属必然（Web 同） | 同 HTML |
| 5 | 自定义背景图 + 面纱/模糊 | 无此元素（形态必然） | **缺失**：bgImageFileId 根本不入导出链 | **缺失** |
| 5 | 自定义背景色 | 无此元素（形态必然） | **缺失**：bgColor 不入导出链（Web 带 effective_bg） | **缺失** |
| 5 | 无背景时根色 | — | **不一致**：无背景色声明，渲染为白（编辑页浅 #DAE3F0/深黑）；且硬编码深色字、无深色模式面 | **不一致**：白纸面 |
| 6 | 双栏布局 | 线性化（语义必然；但 independent 模式下数据序 ≠ 视觉栏序，见 §2-S4 注） | **缺失**：恒单列线性，max-width 720（编辑页宽屏文本 640 居中/媒体满栏亦无） | **缺失**（同 HTML） |
| 6 | 块序 | 数据序一致 ✓ | 数据序一致 ✓ | 数据序一致 ✓ |
| 6 | 卡片/块形态 | 见 §2-S2/S3（语义降级多处） | 见 §2-S1/S2/S3（形态全降级 + 本地图必死） | 同 HTML |

## 2. 差异清单（按严重度）

### S1-a 本地图片/附件在 HTML/PDF 中必死、MD 中为死引用（proven）
fileId 图（image/gallery/imgTextCard/attachment）在三格式一律输出
`attachment://<fileId>`。全仓核查：App 内**没有任何 WKURLSchemeHandler**
（grep 零命中），PdfMaker 又以 baseURL nil 加载——HTML 在任何浏览器、PDF 在
WKWebView 内都无法解析该 scheme，呈现为破图/空框。生成器实跑坐实（一篇合成
文档出 5 处 attachment://）。编辑页中自有图恰是最常见情形，故 HTML/PDF 导出
对含本地图的篇**系统性丢图**。Web 口径：解析为 data: URL 内嵌，缺失出占位。

### S1-b 背景全缺（proven）
自定义背景图、背景色、面纱、默认根色、深色模式——HTML/PDF 全无（MD 属形态
必然）。调用点只传 title+blocks，背景两值（bgColor/bgImageFileId）在
EditorModel 上存在但从未被导出链读取。Web HTML/PDF 带 effective_bg 页面底色。

### S2-a 页眉 chrome 全缺（HTML/PDF，proven）
头像（两种情形）、标题胶囊、meta 行、返回钮、••• 钮静态形——全无，只剩裸
`<h1>`。Web 导出页眉五件俱全（chrome 快照或手工页眉：返回字形 + 72 头像圆 +
66 标题 pill + meta + ••• 字形，aria-hidden 静态呈现）。

### S2-b 卡片形态全降级（HTML/PDF，proven，生成器实跑逐项坐实）
- 画廊：编辑页 2 列网格（4pt 缝、裁切填满）→ 导出逐图竖排 `<p><img></p>` 全幅堆叠。
- 图文卡/图文行：编辑页卡面（图满幅 + 文区内距、图文行左右对半）→ 图 + 普通段落，无卡。
- 音乐卡/链接卡：编辑页封面（2.4:1）+ 标题 + 副标题 + 来源行卡面 → 纯文字链接
  一行，封面/副标题/来源全失（MD 同为纯链接——此项与 Web MD 一致，MD 可接受；
  HTML/PDF 与 Web 的卡面渲染不一致）。
- 附件：编辑页文件行卡（图标/名/大小）→ HTML 仅「📎 名称」纯文本（连链接都无，
  大小/类型失）；MD 为 attachment:// 死链（Web MD 非图附件作「📎 名称」、图附件
  作 data: 图）。
- 视频：fileId 视频导出为空链接——MD 实跑出 `[视频]()`、HTML 出 `<a href="">视频</a>`
  （imageURL 只读 attrs.url/src，fileId 视频恒空）；编辑页为可播块带封面。

### S3 行内与细节丢失（proven，实跑坐实）
- **高亮（highlight）三格式全丢**：编辑页有黄底高亮呈现（Marks.attributed），
  mdRuns/htmlRuns 均无 highlight 分支，实跑输出为无标记纯文本。Web HTML 有
  .moment-highlight 口径。
- **上/下标（sup/sub）全丢**：实跑 `x` + sup `2` 拼成「x2」纯文本。
- **列表项行内格式全丢**：MD/HTML 列表项均只拼 children 纯文本（实跑粗体项出
  「条目一 粗」无 `**`）；正文段落的行内格式则保留——同篇内口径自相矛盾。
- **行内公式**：HTML/PDF 中以 `$…$` 原码呈现（无 MathJax/公式图链），编辑页
  渲染为公式图；MD 保留原码与 MD 惯例一致、可接受。
- callout MD 正文与 `[!WARNING]` 同行（Web 为标题行 + 正文逐行 `>` 引用）；
  图文卡 MD 无「说明：」前缀（Web 有）——两处小差。
- 导出 HTML `lang="zh-CN"` 固定，与 App 当前语言无关。

### S4 标题层级 +1（proven，需裁）
ExportGen 标题级 = `level + 1`：H1 → `##`/`<h2>`、H3 → `####`/`<h4>`（实跑
坐实）。编辑器 level 1/2/3 即 H1/H2/H3，Web MD/HTML 均按 level 直出。可辩护的
读法是「文档标题占 H1、块标题顺降一级」，但与 Web 两端不一致、且原生侧无任何
登记说明此为有意口径——**哪边为准需用户裁**。

注（independent 双栏的块序，inferred）：independent 模式视觉序 = 左栏名单 +
右栏名单（layout 锚），数据序与之可不一致；导出恒按数据序线性化，读者所见
顺序可能与编辑页左右栏阅读序不同。flow 模式与单栏无此问题。

### S5 断言与检测面缺口（proven）
- verify_ios.sh 对 ExportGen **输出内容零保真断言**：现有锁只有文件位置普查
  （[96] 迁文件对账）与 PdfMaker 两条失败记行存在性——导出长什么样无任何锁。
- Diag 记行在位（「单篇导出 <fmt> ok/失败」+ PDF 失败原因行），但桥侧无导出
  工具/场景，**无桥检测路径**（红线第 9 条 gap；与既有登记的「PDF 导出只有
  Diag 无桥检测路」为同一面，本次坐实其全貌）。

## 3. 源码索引（通读账）

- 导出链：MomentExport.swift（PdfMaker + ExportGen 全 297 行）、
  MomentEditorModelDragExport.swift（exportFile/exportPDF/exportBaseName）、
  MomentEditorViewPanels.swift（menuPanel/exportPanel 入口与三格式行）。
- 编辑页：MomentEditorHeader.swift（页眉/头像/胶囊/meta/返回/更多全量）、
  MomentEditorView.swift（body 装配/头像门禁）、MomentEditorViewContent.swift
  （正文/双栏两模式/反向链接）、MomentMemoBackground.swift（背景三级合成/
  BgFillPolicy/BgVeilPolicy）、MomentHomeAvatar.swift（AvatarView 恐龙构图常数/
  自定义头像）、MomentBlockKind.swift + MomentBlockViews*.swift（18 块型与卡面）、
  MomentMarks.swift（行内标记全集）、MomentLibraryTypes.swift（BlockState 派生）。
- 对照源：rust/apps/web/src/editor/export.rs（Web 导出口径全量）、
  rust/apps/web/src/editor/layers.rs（page_bg/subtitle/avatar 调用点）。

## 4. 生成器实跑摘录（proven 证据，合成文档 16 块）

MD 关键行：`## 一级标题` / `#### 三级标题`（+1）；`![图片](attachment://
att-localimg01)` 等 5 处死引用；`[视频]()`（空）；`- 条目一 粗`（列表粗体丢）；
段落「高亮」无标记、「x2」上下标拼平；音乐/链接卡各剩一行纯链接。
HTML 关键行：`<style>` 仅一行硬编码、无背景/页眉任何标记；`<p>📎 报告.pdf</p>`
（附件无链接）；`<p><a href="">视频</a></p>`；画廊四图逐行 `<p><img>` 堆叠。
完整输出留 /tmp/exportprobe（probe 二进制 + 三源文件，复跑一条命令）。

## 5. 归类

全部差异归一型：**导出模板未随编辑页改版同步**——且为该型的极端形态。编辑页
六面（头像/胶囊/页眉钮/背景/双栏/卡面）在 0.9.x 期间多轮改版并与 Web 逐项对齐，
原生导出链自 B2 拆分前即为独立极简生成器、注释自称 Web 口径而实未对齐，历轮
改版无一触及导出侧，亦无断言拦截其漂移。MD 的 chrome/背景缺失属语义格式形态
必然（Web MD 同），不入此型；MD 的内容层差异（死引用/标记丢失/层级 +1）入型。

## 6. 待验清单（真机，本轮 app_offline 不可达）

需用户将 App 置前台开桥后，或由用户手动导出回传文件，再做逐项截图对照：
1. 含背景图 + 自定义头像 + 双栏 + 画廊/音乐卡/附件的篇：编辑页截图 vs PDF
   渲染截图（验 S1/S2 的实际观感与 PDF 分页形态——612×792pt 帧下长篇是单张
   长页还是多页，代码面 unknown）。
2. 远程 URL 图在 PDF 中是否真呈现（离屏 WKWebView 网络图加载与 createPDF
   时机竞态，inferred：通常可达、未验）。
3. 深色模式下导出 HTML/PDF 的实际呈现（代码面为固定浅色，观感未验）。

## 7. 结论一句话

三格式中只有 MD 达到了「语义导出」的及格线（且带死引用/标记丢失/层级三笔
账）；HTML/PDF 与「一比一复刻编辑页」相距整条链——头像、胶囊、页眉钮、背景、
双栏、卡面、本地图六面全缺或全降级，与同仓 Web 导出的快照复刻口径完全脱节。
是否将原生导出口径改判为对齐 Web 快照复刻（或至少先补本地图 data: 内嵌与
页眉/背景），需用户裁；本报告只排查、未落码。

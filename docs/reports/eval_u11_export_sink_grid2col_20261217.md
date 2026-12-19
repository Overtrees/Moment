# U11 评估：导出卡臂/video 臂下沉与 600–767 二列网格（2026-12-17）

> 状态：证据层评估记录 · 适用端双端 · 最近核对 2026-12-17
> 结论状态：已被 docs/reports/fix_grid_smooth_20261218.md 取代

§一导出下沉已由用户 2026-12-17 09:59 裁定方案 A
并落地（见 `feat_export_sink_a_20261217.md`）；§二
二列网格同裁定按 600 阈值落码（另线）。以下为评估
原文留档。证据层级：
导出面为代码通读 + 既有金值账；网格面为 Web 生产
域实测（canopies-moment.pages.dev，生产戳
1689723aca 同线）+ iOS 代码量测与既有模拟器 run
交叉（Duo/iPad 无真机，按模拟器+代码层口径）。

## 一、导出卡臂/video 臂下沉评估

### 现落点与消费方

12-08 分臂批已把 13 个等价模板臂下沉 core
`export_html.rs`（现 524 行，13 模板 + 音乐骨架
判定/模板单源），双端删副本。未下沉面现况：

- HTML 卡臂：Web `editor/export.rs`
  `export_link_card_html` / `export_file_card_html`
  / imgTextCard / imageTextRow 内联臂 /
  `export_video_html`；iOS
  `MomentExportBlocks.swift`（717 行）
  `linkCardHTML` / `attachmentHTML` /
  `imgTextHTML` / `videoHTML`。消费方：双端 HTML
  导出（模型渲染路 + 兜底路）。
- MD 卡臂：Web `card_block_md`、iOS
  `ExportMarkdown.cardBlock`，经 core
  `card_blocks` 按下标注入（`EXPORT_MD_CARD_TYPES`
  五型）。消费方：双端语义 MD 导出。
- 已单源面（不重复动）：音乐骨架判定/模板、
  `safe_http_only_url`、`safe_image_url`、图片臂
  `export_img_html`、MD 图片式 `export_md_image`
  （非卡面）。

### 分叉账（逐项核实）

模板骨架双端已逐字同构（iOS 注释自记「Web
export_link_card_html 逐项同构」），分叉只剩
下列可参数化或可统一项：

| 面 | 分叉 | 性质 |
|---|---|---|
| 链接卡 | Web `lkc-body has-cover` 类，iOS 无 | 参数化或删类统一 |
| 链接卡 | 哔哩哔哩副标题隐：iOS 导出隐、Web 导出不隐；Web 编辑面（blocks.rs:1561）隐 | Web 导出与自家编辑面不一致，统一方向明确（双端隐） |
| 文件卡 | 名回退键 Web `export.att_name` / iOS `media.attachment`；meta 拼法 Web size>0 才拼 mime·大小、iOS mime 空只出大小 | 标签入参 + 拼法统一（mime 空→只大小；size=0 且 mime 非空→只 mime） |
| 文件卡分发 | 带 fileId 的 musicCard：Web 走文件卡（带下载链），iOS 走链接卡 | 语义分叉，统一至 Web（文件在位即文件卡） |
| 图文卡 | 图片 URL 回退：iOS 文件→URL→占位，Web 文件→占位（无 URL 回退）；空文案键 `itc_empty` vs `card_text_hint` | 统一至 iOS 链（Web 编辑面本就渲染 URL 图，导出补回退属对齐修复）；标签入参 |
| video | 优先序 iOS URL→文件 / Web 文件→URL；白名单 iOS `safe_http_url` 全集（mailto/相对引用放行）/ Web `safe_http_only_url` 仅 http(s)；preload iOS 有 Web 无；aria-label Web 文件形有 iOS 无；占位键 `media.video_no_src` vs `export.video_failed` | 统一：文件优先 + `safe_http_only_url` 双端 + preload 双端 + aria-label 双端；占位标签入参 |
| MD 图文卡 | 题注拼法 Web `export.md_caption` 模板参 / iOS `itc_caption_prefix` 前缀拼接；iOS `mdImage` 本地副本与 core `export_md_image` 同逻辑 | 统一至 core 标签面，删 iOS 本地副本 |
| MD 链接卡 | 非 http(s) 回退：iOS runs 折回 / Web 纯文本 | 统一至 core 行内渲染（core 非卡臂已同路） |
| MD 音乐卡 | 带 fileId：Web 📎 文件行 / iOS 链接臂 | 统一至 Web |
| embedCard | 双端默认臂直通 | 保持直通（core 默认臂承接） |

### 方案

- **HTML 面**：core `export_html.rs` 新增
  `export_link_card_html`（哔哩哔哩隐双端统一、
  has-cover 类删或参数）、`export_file_card_html`
  （名回退/meta 标签入参、拼法统一）、
  `export_img_text_html`（is_row 入参、img 内层
  平台预渲染注入——文件→URL→占位链双端统一后
  内层亦可入 core）、`export_video_html`（文件
  优先、`safe_http_only_url`、preload、
  aria-label、占位标签入参）。Web 直消费；iOS
  经 FFI 新增 4 函数消费，删本地四臂。
- **MD 面**：core `export_md.rs` 新增
  `card_block_md` 单源，五型臂整体入 core，
  `card_blocks` 注入面退役（或保留为兜底注入
  口、默认走 core）；iOS `mdImage` 本地副本删，
  统一 `export_md_image`。
- **FFI 面**：+5 函数（HTML 4 + MD 1），bindings
  重生、checksum 锁与计数行同步（DB208 类锁
  改判、verify_ios [6] 文案、WORKFLOW/ARCH 计数）。

### 收益 / 风险 / 止损门

- 收益：双端卡臂模板副本清零（现双端约 450 行
  同构模板 → core 约 250 行 + 薄调用）；分叉漂移
  类根除——哔哩哔哩隐已实证漂移（Web 导出与
  Web 编辑面不一致）；卡面后续改动单点。
- 风险：FFI 面扩大与金值 churn；MD runs 折回
  细节（包裹序）须逐字对账；统一项中两项属
  行为变更（Web 哔哩哔哩隐、Web 图文 URL 回退、
  iOS video 白名单收紧、iOS musicCard 文件分发）
  ——均为「向编辑面/另一端已验行为对齐」，但
  仍须逐项列明经裁定，不静默统一。
- 止损门：①下沉前先把双端现行输出钉为金值
  （沿 `arm_templates_golden` 同法），下沉后
  逐字复现，统一项 diff 逐项列账、未裁定项
  参数承接保等价；②Web 往返探针
  smoke-rustweb-export + iOS Swift FFI 宿主实跑
  双过才合流；③任一臂需触及卡块派生（meta
  解析/文件表）超出「模板+参数」面即停该臂，
  卡块机制冻结边界不破（本方案只动导出臂，
  不动卡判定/编辑机制）；④FFI 计数锁改判与
  bindings 并集双向一致复验。

## 二、600–767 二列网格核实

### 现行形态实测（Web 生产域，2026-12-17）

量测脚本 `u11-grid-measure.mjs`（probe-env，
WebKit），截图与原始账在
`your_files/u11-grid-20261217/`：

| 视口 | 形态 | 卡/行宽 | 行高 |
|---|---|---|---|
| 600×900 竖 | 单列时间线 | 行宽 568 | 73–80 |
| 669×951 竖（Duo 展开竖同宽） | 单列时间线 | 行宽 637 | 73–80 |
| 720×900 竖 | 单列时间线 | 行宽 688 | 73–80 |
| 767×900 竖 | 单列时间线 | 行宽 735 | 73–80 |
| 768×1024 竖 | 网格 3 列 | 卡 230.7 方卡 | 230.7 |
| 820×1180 竖 | 网格 3 列 | 卡 248 | 248 |
| 667×375 横 | 网格 3 列 | 卡 197 | 197 |
| 852×393 横 | 网格 3 列 | 卡 258.7 | 258.7 |

判读：600–767 竖屏现行是手机时间线形态——行宽
568–735、行高仅 73–80，预览文本单行横贯全宽，
一屏约 6–7 条；同宽横屏已是方卡网格。Duo 展开
竖（669×951，模拟器 run 49700093932 实证尺寸，
form=duoRail、chromeScale 已入 1.18 大屏档）首页
却停留在手机时间线，与其大屏身份不一致；iOS
代码量测同结论（`syncHomeSize` wide 谓词
w≥768 或横屏 h≤560，669 竖不入 wide）。

### 卡宽账（双端同常量：内距 24×2、间隙 14、
容器封顶 1240；iOS 横屏另右预留竖栏 90）

| 宽 | 现行 | 2 列卡宽 | 3 列卡宽 |
|---|---|---|---|
| 600 | 行 568 | 269 | 181 |
| 669 | 行 637 | 303.5 | 204 |
| 720 | 行 688 | 329 | 221 |
| 767 | 行 735 | 352.5 | 237 |
| 768 | 3 列 230.7 | — | 230.7 |
| 667 横 | 3 列 197（iOS 竖栏预留后 175） | 302.5（iOS 269.5） | 197 |

3 列下探 600 时卡宽 181–237，低于现行 3 列带
下限 230.7，方卡内容（标题+预览+图）过挤；
2 列卡宽 269–352.5，落在现行方卡舒适带
（230.7–341）内。边界跳变：767→768 卡宽
352.5→230.7（−35%），与现行 1099→1100 的
341→252（−26%）同量级；599→600 为列表→网格
形态切换，与现行 767→768 同类。横屏小宽
（667）现行 3 列卡 197 已低于舒适带下限，
2 列公式顺带修复。

### 建议方案（待裁定）

- 宽谓词：`w≥600` 入网格（竖屏），横屏
  h≤560 入网格不变；列数公式
  `w≥1100 ? 4 : (w≥768 ? 3 : 2)`。
- 阈值 600 与 chromeScale 1.18 档同界
  （DuoChrome 宽≥600、Web --chrome-scale 同
  谓词），大屏身份单界收敛；Duo 折叠 466、
  iPad 分屏 1/2（≈414）与 2/3（≈554）仍单列，
  Stage Manager 600+ 窗口入网格。
- 双端同值点：iOS `syncHomeSize`
  （MomentHomeListRows.swift:27,44）谓词与公式；
  Web base.css 网格媒体段（现 768 段拆
  600→2 列 / 768→3 列 / 1100→4 列，横屏段
  列数同公式）。HOME grid Diag 行已有
  wide/cols/w/h，景断言可直接锁 669→cols=2。
- 风险与验证：网格形态在 600–767 新露面
  （新建方格、组头、收纳折叠的网格内呈现）
  须模拟器景覆盖（Duo 展开竖 home 景 cols=2
  断言+截图、iPad 分屏景、Web 669 视口断言
  入 verify_live 视口集）；搜索形态不随网格
  媒体动（Duo 竖栏胶囊、Web 竖屏原地展开
  各自谓词独立，669 搜索命中景复验）；编辑页
  双栏谓词（768&600）不动。Duo 景 display
  port 基础设施抖动为已知证据限制，景红先分
  基础设施/产品账。

## 三、裁定入口

- 导出下沉：方案 A（HTML+MD 全下沉，统一项
  逐项裁定）/ 方案 B（仅 HTML 下沉，MD 维持
  注入）/ 暂缓。
- 二列网格：按 600 阈值双端落码 / 改阈值
  （如 640）/ 暂缓维持单列。

# HTML 导出块渲染分臂：等价模板下沉 core 单源（2026-12-08）

> 状态：证据层历史记录 · 适用端双端 · 最近核对 2026-12-08
> 结论状态：现行

基线：分支 `feat/export-chain` @ `b5eec8d` 起步，
提交前 merge main `c0102e1`（批一）与 `fe6a577`
（Phase 3b：导出可达 5 件 ZIP/md_wrap_marks/
md_quote_lines/join_md_document/safe_http_only_url
已落，本批避让无重复——卡链收紧判定取其单源、
本批只做块模板剩余面；FFI 计数合流 72+13=85，
checksum/bindings 并集双向一致）。未部署、未推送、未合
main。依据 Phase 4 消融报告
`refactor_phase4_ablation_20261207.md` §3 不可消融
登记的推进口径：HTML 导出块渲染双端约 1,100 行
（Web `editor/export.rs` block_html + 辅助臂约
400 行、iOS `MomentExportBlocks.swift` 685 行含
MD 解析树臂约 340 行）逐臂分诊——逐字等价模板下
沉 core、双端删副本；分叉臂参数承接、呈现逐字不
变；卡块臂冻结只登记。

## 1. 下沉账

core 新增 `export_html.rs`（362 行，含金值/往返
单测约 150 行）13 个模板函数：heading / paragraph
/ quote / todo / decorative_divider / list / img /
media_placeholder / callout / code_block / divider
/ figure / gallery。模板只收已渲染 inner 与已本地
化标签，块派生（level / checked / 变体白名单 /
文件表 / 语言键）留各端。Web 直消费 core、iOS 经
FFI 十三函数 `export*Html` 消费（契约本批 +13，合流后 85，
bindings 重生纯增量 +205/+143 行、零删除，原 56
项 checksum 逐值不变；锁面同步 verify_ios [6]
文案、DB208-4 计数 85、WORKFLOW 4.4 / ARCHITECTURE
/ TESTING 计数行）。

消费点：Web block_html 的 heading / quote / todo /
paragraph / image / gallery / codeBlock / divider /
decorative_divider / 列表十臂 + export_img_html；
iOS typed 臂同集（callout 变体卡另含）+ MD 解析树
臂的 Divider / Heading / Para / Code / Quote /
Callout 六处（callout 模板 iOS 内双副本归一为一）。
双端本地模板副本删除：Web export.rs 净 +47 行
（多行调用格式 + 新增金值测 47 行，产品模板净删）、
iOS MomentExportBlocks.swift 685→667 行。行数净增
主因 core 单测与 FFI/bindings 生成面，消融账看
「双端模板副本清零、共核单源」：grep 双端产品面
`todo-checkbox` / `note-callout` / `gallery-grid`
模板字面只剩 core 定义（CSS 规则与金值测字面
除外）。

## 2. 分叉登记（参数承接，未统一）

普查实证双端多臂已分叉（Web 原版口径 vs iOS 保真
口径），本批不擅自统一，参数承接保逐字等价，统一
须另行裁定：

- todo 勾形 Web 裸 ✓ / iOS span.todo-check；正文
  Web 纯文本+br / iOS runs 行内（check_html / inner
  入参）。
- codeBlock Web `<pre>` / iOS `<pre><code>`
  （nested_code 入参）。
- divider Web 裸 hr / iOS hr.note-divider 渐变类
  （note_class 入参）；MD 树嵌套形无外层 div
  （wrapped 入参，quote 同）。
- callout：Web note-markdown 臂 vs iOS 变体卡——
  变体卡模板已下沉 core，Web 未改消费，待裁。
- paragraph 空壳：Web 恒出 div / iOS 空跳过；MD
  源段落 Web 行内直出 / iOS MD 解析树渲染——分发
  留各端。
- 装饰线文字派生：Web attrs.text 在场即用（含空
  串）/ iOS 空串回退横线剥除——派生留各端。
- 列表嵌套：Web 项内不递归子列表 / iOS 递归入
  li——items 入参承接；MD 树任务项 li.md-task 形
  与 core list 的 li 包裹不合，MD 树列表臂未下沉。
- 画廊/图片：语言键（gallery_label/empty/img_alt
  vs gallery_aria/img_failed）、URL 图 alt、image
  块 URL 回退（iOS 有、Web 无）——标签入参承接，
  条目派生留各端。

## 3. 未下沉臂登记

- **卡块臂（冻结，零触碰）**：link-card / musicCard
  （含文件卡形）/ imgTextCard / imageTextRow /
  attachment 卡。双端分叉点备查：链接卡副标题
  哔哩哔哩隐（iOS 独有）、has-cover 类（Web 独
  有）；图文卡空文案键 card_text_hint vs itc_empty、
  URL 图回退（iOS 独有）；附件卡名回退键
  att_name vs media.attachment、meta 拼法（Web
  size>0 才拼 mime·大小 / iOS mime 空只出大小）。
  解冻前置：卡面形态裁定后按本批同法分臂。
- **video 臂**：文件/URL 优先序、preload、aria-label、
  占位键（video_failed vs media.video_no_src）全
  分叉，无等价模板可下沉；前置 = 形态统一裁定。
- **MD 解析树独有臂**：Table / Footnotes / 任务
  列表项 / 公式与图片段分组——iOS 单副本、无 Web
  对应面，下沉只是搬家；前置 = Web 采 MD 树导出
  裁定后整树下沉（行内面 ExportInlines 与公式
  SVG 面一并议）。
- **导出整链拼装**（文档骨架/页眉/样式）：不在本
  批，双端各持。

## 4. 等价证据

- core 金值测 `arm_templates_golden`：13 臂逐字对
  照下沉前双端模板，含 level 钳制、start 属性、
  转义与分叉双形；负对照未办 todo 不读 check_html。
- core 往返探针 `inner_roundtrip_through_templates`：
  行内渲染 → 五类块模板 → inner 恰出现一次，
  html_to_inlines 回读文本/加粗不丢。
- Web 金值测 `export_arms_golden_after_core_sink`
  + 既有 fallback/list 测：doc_to_html 全臂逐字，
  负对照 iOS 分叉形（pre>code / note-divider）
  不串入 Web。
- FFI 契约测 `export_html_ffi_contract`：十三函
  数 FFI 面 == core 面逐值；checksum 表 85 项（合流后）与
  bindings 双向一致。
- Swift 真链路宿主实跑：真 bindings + libmoment_ffi
  链接，13 函数金值全过
  （EXPORT_HTML_SWIFT_FFI_PASS）；改动 Swift 文件
  swiftc -parse 过。iOS 整包构建/真机未跑（未出包）。
- 浏览器往返探针 smoke-rustweb-export 未跑（需
  dist 构建与服务面，本批以 cargo 金值 + 往返测
  锁行为，登记待合流全量门）。

## 5. 门禁结果

merge main `c0102e1` 后隔离树实测（fe6a577 合流后复跑见下）（同树另两线
在飞、共享树 cargo 被其半成品阻断，故本批在
detached worktree 验证、提交回移共享分支）：

- `cargo test -p moment-core --lib export_html`：
  2 passed。
- `cargo test -p moment-ffi --lib`（契约两测）：
  export_html_ffi_contract +
  checksum_contract_matches_bindings 2 passed。
- `cargo test -p moment-web export`：21 passed
  （含新金值测与既有导出测，测试编译在内）。
- `verify_docs`：全绿（DOCS §三重生成 reports
  551 + archive 147）。
- Swift 宿主真链路 EXPORT_HTML_SWIFT_FFI_PASS；
  MomentExportBlocks.swift swiftc -parse 过。
- 未跑：cargo 全量 workspace、verify_rustweb /
  verify_ios_static 整档、smoke 往返探针、iOS
  整包/真机——登记待合流全量门（同树并行线
  收口后统一跑）。

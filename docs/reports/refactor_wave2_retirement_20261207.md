# 波次 2 线 A：退役清零·产品面（2026-12-07）

> 状态：证据层历史记录（波次 2 线 A 报告）· 适用端 双端 · 最近核对 2026-12-07
> 结论状态：现行

基线 feat/editor-state-overhaul @ 2ae03bd。依据退役审计
（moment-retirement-gate-audit）与 2026-12-07 裁定：PDF 自绘链
保留排期、CloudKit 预留保留、其余按审计处理。卡块机制冻结
未触碰。本线只改产品代码面 + 本报告；门禁/文档连带列清单
交协调者（见 §7），未越界改 tests/、scripts/verify*、
WORKFLOW/DEVELOPMENT/CONTEXT/DOCS。

## 1. 可直接删小件（逐条删净）

| 项 | 处置 | 证据 |
|---|---|---|
| FFI 公式 MathML 过桥函数 | 删（ffi lib.rs，含注释）；core 本体保留（Web blocks.rs 仍消费） | Swift 产品面 0 调用（iOS 走 MathJax）；删后 bindings 重生 diff 仅删该函数+checksum |
| FFI 阶段 0 自检链 | 删（函数本体约 180 行 + 孤儿 sample_memos/step 53 行 + 宿主测试 + 文件头段） | 生产+Bridge Swift 0 调用（阶段 0 探针壳已不存在）；删后 cargo 警告清零（此前 sample_memos/step dead_code） |
| FFI 契约表 | 35→33 项，删两条 checksum 断言并注血统 | bindgen 对宿主 cdylib generate，bindings diff = swift -32 行、FFI.h -22 行、modulemap 零差，其余 checksum 逐值不变 |
| web is_readonly_open | 删 14 行 | 全仓仅定义处；READONLY_OPEN 本体仍有读写点保留 |
| Swift 死件 7 处 | isSeated、cachedExtendStrips、videoCenter（连带删 AVFoundation 导入+文件头视频条目）、envHeader（实例面，envHeaderText 本体保留）、firstBlockId、createdDate、checkmarkSquareFill | 逐个 token 全 app 计数 = 定义处 1 次；删后 grep 0 |
| MergePreviewInfo 未读字段 | alreadyMergedCount、duplicateAttachmentCount、conflictingAttachmentIds 共 3 字段删（审计记 4，复核 identicalCount 有 2 读点保留） | 逐字段计数：三者仅定义处；Decodable 忽略未知键，FFI JSON 形不变 |
| CSS 死类 6 个 | .page-title.scrolling（空规则）、.backup-hero-desc、.backup-stat-label（玻璃标签组内两选择器）、.editor-export-entry、.editor-export-back（四组选择器内删名，.editor-export-choice 保留）、.editor-avatar-button .dino-wrap | 生成点 0（动态拼接 blk-h*/callout-* 已排除，dino_markup 只出裸 svg 无 dino-wrap 类）；删后五表括号配平 |

小件合计约删 380 行（含 phase0 孤儿与 bindings 54 行）。

## 2. Bridge 测试面隔离（33,693 行）

机制：编译旗 `MOMENT_BRIDGE_TESTS`（DEBUG 等价、独立 flavor）。

- 52 个测试面文件（MomentBridgeUITest* / MomentBridgeScenarios*
  / MomentBridgeExportProbe*，合计 33,693 行与审计一致）整文件
  `#if MOMENT_BRIDGE_TESTS` 包裹。
- build-app2.sh 默认不定义该旗（生产包，启动打印明示）；
  `MOMENT_BRIDGE_TESTS=1` 时经 COMMON 注入 `-D`（全部 201 处
  swift-frontend 编译遍同走 COMMON，静态可验）。
  smoke_ios.sh 显式开旗（桥验证包）；生产出包走默认。
- 生产桩两处（产品引用面不断裂）：
  - MomentBridgeUITest.swift #else：UITestSurfaceEntry/
    UITestRegistry（空注册）/UITestAnchor/UITestScrollAnchor
    （同形 0 尺寸空锚）+ UITestFixture/UITestFixtureSweep
    真实现保留（内部包残留夹具在生产包启动链仍可清）。
  - MomentBridgeScenariosEngine.swift #else：引擎续跑钩子
    空操作、journal 读面回空集（生产无引擎可续跑，夹具扫
    不设保护集、残留一律按孤儿清）。
- 分发器（MomentBridgeTools）：13 件测试工具（uitest 4 +
  scenarios 3 + metrics 4 + export_probe 2）生产包调用诚实回
  `bridge_tests_disabled`；工具名仍在清单，清单哈希双 flavor
  同值，中继面不动。场景受理门与测试工具 case 段 #if 包裹。
- 防护口径变化（文档同步交协调者）：生产包不再含测试面实现，
  防护由「默认关+配对+scope+两段提交」变为「生产包结构性
  不在位」；桥验证/smoke 包仍含全量测试面，防护口径同旧。
  read scope 回读正文面属产品桥面、不在本隔离范围。
- 静态验证：双 flavor 对 19 个相关文件 primary typecheck
  （build 同款参数）全绿，负对照（故意类型错）判红实证量法
  有效。待 tree 出包实证：生产包产物 strings/nm 查测试面
  符号缺席 + smoke 包桥工具可用（见 §8）。

## 3. 斜杠源码规格双轨收口

二选一取「执行层消费 core 规格表」（删规格表会丢 C1 单源
资产且双端字面量仍双份，故不取）。行为等价：模板值逐字
同旧字面量，形态语义（逐行/折行/保勾选/保 callout 头/保
围栏原文/起始号/落点换算）全留执行层。

- Web：md_source_for 改按 spec.source_shape 分流，前缀/围栏/
  恒定形/种子键全读 slash_source_spec；todo 已勾形与 callout
  续行前缀由规格派生；imgTextCard/imageTextRow 种子键读规格。
  editor.js SRC_MARKS 手写表删除，改 bridge_wire 装载时由
  core inline_mark/inline_wrap 规格派生注入 __mnSrcMarks；
  行内/链接种子文按规格 seed_key 解析注入。
- iOS：SlashCmds.spec(act) 查表读面新增；forgeMd 前缀/围栏/
  恒定形/编号模板读规格行；applyInlineSlash 标记与种子读
  规格；图文卡种子、applyLink 种子读规格 seedKey。规格缺席
  时回落旧字面量（解码失败时面板为空、act 不可达，兜底
  只防空串骨架）。
- core slash_spec 模块文档口径同步（执行层已消费）。
- 验证：cargo test -p moment-web md_source 14/14 绿（骨架形
  与落点断言全过）、moment-core slash_spec 3/3 绿。斜杠探针
  基线（40 绿 1 红）归线 B 复跑，本线未跑探针。

## 4. manifest 启动色

manifest.json background_color/theme_color #4DA6E8 → #1462C4，
与开屏根色（index.html body / splash SPLASH_COLOR_LIGHT）同源
对齐，消除启动闪色。入锁（色值对账门）归线 B，见 §7。

## 5. phase0 / dualwatch / sqlite_bench

- phase0 链：已删（见 §1）。
- dualwatch（314 行）：按审计保留。出口判据未达成（≥14 天
  且 ≥30 次全等对账、零 drift/fail，计数器 dualwatch.rs
  ready 判读）；达成翻旗批整模块退役（连带 persist 三记账
  点、index.html 救援快照读面、probe_dualwatch）。本线未动。
- tools/sqlite_bench（2,242 行）：按审计保留至双写观察期
  出口达成后整目录退役；不入任何门。本线未动（tools/ 在
  本线界内但处置为保留登记）。

## 6. PDF 自绘链（保留）+ CloudKit（保留）

PDF 自绘链不动代码：MomentExportPdfDraw.swift（926 行）+
MomentExportPdfDrawBlocks.swift（616 行），生产导出仍走
PdfMaker（MomentEditorModelDragExport / MomentHomeMultiSelect
三处），自绘仅桥探针调用（现归 MOMENT_BRIDGE_TESTS 面）。
全链路通缺口清单（阶段二排期登记）：

1. 生产换核未做：导出入口切 PdfDrawMaker + 失败回落
   PdfMaker 的决策与 Diag 记账未立。
2. 块型覆盖未全：gallery/link/music/attachment/video/
   embed/list 等走文本降级（fallbackCount 记账），阶段二
   矩阵逐块型补绘。
3. 公式面：块级/行内公式以 mono 原码保内容，未接 SVG
   渲染面（快照侧走 SVG），策略未决（设计报告 §五）。
4. 双栏：阶段一单栏流（cols 记账），真双栏未做。
5. 高亮口径差：自绘侧 == 字面保留、快照侧切成 mark，
   文本普查须双侧同口径（已登记）。
6. 渲染恒主线程：后台渲染须改 CGPDFContext 直建。
7. 验收面：T1 真分页/T2 背景逐页/T3 文本层可抽取的
   全量矩阵验收（探针直绘段 + 真机）未跑满，换核前须
   以 export_probe 全夹具 + 真机导出对照收口。

CloudKit 预留不动（本线未改任何 CloudKit 相关面）。

## 7. 界外连带清单（交协调者/线 B/C）

- 门禁文本锁改判（verify_ios.d，线 B）：HT224-2、TH227-3
  锁旧字面量（hashtag 选区 run `"#"`、无选区
  `"#\(Lang.t("editor.inline_seed"))"`），斜杠规格消费后
  判据须改指 SlashCmds.spec/sourcePrefix/seedKey 消费面
  （verify_ios_static 实跑此两组红，余组在超时截断前绿）。
- FFI 项数 35→33：WORKFLOW.md:465、CONTEXT.md:82-83 及
  verify_ios [1] 导出名清单含 renderMathml（01-g001-g015.sh:143）
  须同步删名/改数；[189] 零残留锁含 renderMathml 名可保留
  （仍为负对照）或同步。
- manifest 色值入锁：verify_rustweb 增 manifest 双色 ==
  开屏根色对账（线 B）。
- Bridge 隔离文档口径：WORKFLOW/TESTING/DEVELOPMENT/
  CONTEXT/PLATFORM 桥面章节补 flavor 口径（生产包不含
  测试面、smoke 包开旗、bridge_tests_disabled 码）；
  构建名单计数钉（199 文件）不变（文件未增删）。
- dualwatch/sqlite_bench 退役时点随观察期出口，文档
  CONTEXT/DEVELOPMENT/PLATFORM/DOCS 同批（届时）。
- PDF 阶段二排期登记入方案 §9/波次表（协调者）。

## 8. 验证与遗留

已跑：
- cargo test -p moment-ffi 全绿（13 passed，含 checksum
  契约 33 项）；-p moment-core slash_spec 3/3；
  -p moment-web md_source 14/14。
- Swift 双 flavor primary typecheck 19 文件全绿（生产 +
  MOMENT_BRIDGE_TESTS），负对照判红。
- grep 零残留：已删标识（isSeated/cachedExtendStrips/
  videoCenter/firstBlockId/createdDate/checkmarkSquareFill/
  三未读字段/CSS 六类/FFI 两函数名）产品面 0 命中。
- verify_ios_static 实跑至超时（240s 截断）：截断前仅
  HT224-2、TH227-3 两红（§7 文本锁），其余所见组绿；
  全量终判归合流批。
- verify_rustweb 全绿（VERIFY RUSTWEB ALL PASS，含 §83/§84
  MD 双态与 §85 登记普查）。

遗留（tree 出包项）：
- 生产包（默认 build-app2）产物查 Bridge 测试面符号缺席
  + 桥工具回 bridge_tests_disabled；smoke 包（开旗）桥
  uitest/scenarios/export_probe 全链可用。
- iOS 斜杠套用真机/桥景复验（forge/行内/种子规格消费
  后骨架逐字不变）。
- FFI 33 项真机首次调用 checksum 不闪退（bindings 已重生）。

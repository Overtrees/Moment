# iOS 同行混排点击统一编辑框面板（线 E，2026-12-14）

## 用户症状与裁定
Web 图同行混排粗体高亮/#标签/小芯片 7 点击无反应；裁定同行混排原子块（含标题、标签、粗体等）点击渲染预览态统一采用编辑框面板（引用、提示已具备）。iOS 同口径。

## 日志还原（~/workspace/user/files/2026-12-14_15-21.log，1999 行）
- 14:24:18 冷启 v1.2.0 后，14:24:27–14:26:25 数十次 `EDIT atom tap miss`（x=196 y=33 起，y 多 20–33 行带，另 y=60–116 第二行带），12:16 v1.1.9 亦有，09:53/09:56 亦有。
- miss 后恒 `tap-step pre caret=17/18` + `gesture=tap verdict=focus/move`：光标落标记偏移、只落焦移光标，无面板。
- 同段 `typing inherit marks=bold`、`hashtag form/preview-paint`、`slash bold/italic/hashtag`：被点面为粗体/斜体/标签标记段。
- 对照：`atom edit open type=heading/codeBlock` 多次成功——原子面在账内可开面板；标记面不在账内。
- 14:25:31 `mix materialize marks=1` 后 codeBlock 原子插入、点开正常，邻近标记段点按仍 miss（x=23/57/62/39 y=60–78）。

## 根因
`EditorTextView.handleAtomTap` 命中账只枚举 `Marks.atomKey` 原子面；标记 run（bold/italic/highlight/code/strikethrough/underline/link/sup/sub/wiki）与标签字面段（hashtag 涂装派生、无 run 标记键）不在账内，点之 miss 落焦。审计线 B「编辑面单识别器显式落焦、标记 run 无死区无同病」与日志冲突：落焦≠进编辑面板，标记面是面板死区；预览面 .link 点按开 URL 不回编辑为登记死区（本线保留开链语义，编辑入口在游程面链接标记面板，见未闭项）。

## 命中账全型（修复后）
认模型 runs 单源 `InlineTapFaces`（MomentEditorHashtag.swift）：原子 run（quote/callout/codeBlock/heading/todo/bulleted/numbered/mathBlock/formula/divider/image/imageTextRow/gallery，除表格）、标记 run（link/code/highlight/bold/italic/strikethrough/underline/sup/sub/wiki，多标记一面保全集）、纯文本 run 内标签段（HashtagScan 文法单源）。骨架字面（**文字** 无标记键）不入账，块级进源码口径不变。面帧 selectionRects 实际帧 contains、多面重叠中心最近、热区随面收敛（既有口径不变）。miss Diag 记 faces 数/最近面型@距离，hit 记 type/atom。

## 修复
- `InlineTapFaces.faces` 三族同账；`handleAtomTap` 整替枚举源，命中原子开 openAtomEdit、标记开 openMarkEdit，同面板会话 atomEdit 单源。
- AtomEditState 增 markKind/markStart/markLen/markRun/url；面板标题认 slash.<type>，link 型附 URL 位。
- commitMarkEdit：原文对账防漂移、整替保标记集、空草稿整删、链接空 URL 摘链、标签去 # 回纯文本、历史/保存/落点同原子口径。
- 模拟器景 mark-tap-real：图同形混排 8 面（quote/bold/highlight/italic/hashtag/code/strikethrough/link）idb 真 tap 逐面 opened 型对账，workflow 分支入账，合流整档统一跑 Actions。
- 断言 TAPFACE-1..6 入 verify_ios.d/11（负对照：旧 atomKey 枚举残留即红）。

## 验证
- 静态门禁：verify_ios_static.sh STATIC ALL PASS（含 TAPFACE-1..6；R31-9 cornerRadius:10 计数锚 5→7 改判注血统）。
- Swift 编译：swift-frontend 全量 typecheck（-D MOMENT_SIM_SCREENSHOTS，除 widget 扩展文件）error=0。
- 模拟器真触摸：未单独 dispatch，合流整档跑 mark-tap-real + atom-tap-real。
- 真机终判未报，不记通过。

## 未闭项
- 预览 MD 面（无原子标记段）点按仍进源码双态、.link 开 URL：与「预览统一面板」字面口径的差异登记——混排段（含原子）恒留游程面已统一面板；纯标记预览段物化开面板涉及点按改数据模型，待用户/合流裁定。
- 脚注引用芯片（预览面 footDef 跳转）无编辑面板入口，登记。
- 编辑态（键盘升起）点标记亦开面板，为统一口径的直接后果，真机手感终判归用户。

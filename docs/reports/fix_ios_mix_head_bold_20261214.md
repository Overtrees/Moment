# 混排两问题根治：行首混排与加粗原始骨架（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

分支 `fix/ios-mix-head-bold`，基线 main `57faf837`，不合 main。卡块冻结未碰，表格维持块级。避开并行线 caretRect/deliver 文件面（MomentEditorTextView/RunLayout 未碰；SlashDetect 与 verify 11 号文件与 caret 线同文件不同区，合流时对账）。

## 症状（用户真机 1.1.9/178，2026-12-14 09:54，日志 2026-12-14_09-54.log）

1. 代码块/提示块/样式块在行首开头插入后，该行依旧无法做混排。
2. 加粗与其他块（引用/提示/标题等）同行混排，加粗渲染不生效、显示原始骨架（`**文字**` 字面）。

日志形态：已有长段（b-e64e25bf skeleton n=6、lines=11）内斜杠 bold/italic/hashtag seed 选中（len=2 src=1、typing inherit marks=bold），随后 atom insert quote/codeBlock/heading1（via=token、kind-gate none、md skeleton n=6 body=0 反复记行）；b-45c5350a/b-5b8b5b7e 同形态。注：日志 `atom insert … sel=0` 是 slashSelLen=0（无选区），非 caret 在行首。

## 定因（代码层 proven）

两项同一机制：**原子入段后段永不进 MD 预览，段内字面 MD 恒以源码面渲染**。

- iOS `mdKind(for:)`（MomentEditorModelMd.swift）含原子段恒 return "none" 并记 `EDIT atom kind-gate none`（预览管线只吃 text、runs/_atom 无通道，防原子面消失）；`mdSessionState` 随之恒 source，RunFormation 含原子段恒游程面。Web `has_inline_atom` 同门（model.rs is_block_preview_para）。
- 骨架升格只承接单型骨架整段：iOS `promoteSkeletonAtom` 守卫段内无既有原子且 kind ∈ quote/callout/heading/list/code/divider（或短引用原始形），Rich/多行混合 MD 段 kind 不在集内直接 return false；Web `promote_skeleton_atom` 同口径，Rich 段 host_atom=None 直接同行插入。于是已有长段（多行混合）行首/任意位插原子时，原子 placeholder 直接落 MD 源码文本，整段退回骨架源码态——该行样式块与文本无法混排渲染（症状 1）。
- 行内标记同病：iOS 斜杠 bold/italic/code/strikethrough/highlight 恒落字面定界符（轮4 载体统一），纯文本段靠 MD 预览渲染去定界符；含原子段预览被 kind-gate 关死，游程面 `paintInlineMarks` 只涂内文、定界符恒字面可见（骨架弱化只改色/字号）。Web 字面标记同理（涂装面内文涂装、定界符骨架可见），且 Web Node 无 highlight 字段。症状 2。
- 四面不同账实证：`InlineDerive.mdKindString` 不查原子门，含原子段仍按 FFI kind 涂骨架弱化（日志 md skeleton n=6 反复记行即此），与 mdKind(for:) 的 atom gate 不一致。

## 根治（机制单源：混排物化）

原子/行内标记落段前，把段内字面 MD 转真混排形态，段分类/渲染四面同账：

- iOS `materializeMixSegment`（MomentAtomKind.swift 单点）：块骨架行逐行升格对应原子（heading1-3/quote/callout 组/单行代码围栏/todo 保勾选/bullet/number/divider/单行 $$ mathBlock），行内标记定界符剥除落 runs 标记（bold/italic/strikethrough/code/highlight，formula 升公式原子，内文递归剥定界符），既有原子与 runs 标记原样保留。返回旧→新字符偏移映射表，落点/选区按表换算（行首落点居升格原子前、行尾居后，与骨架升格同口径）。表格行/多行代码围栏无原子形整段回 nil 不物化（表格恒块级、多行代码维持围栏双态），Diag 记 `EDIT mix materialize … lineAtoms=/marks=/len=` 与 veto 原因。
- iOS 接入两路：`applyInlineAtomSlash` 骨架升格失败后、原子插入前物化；原子段行内标记斜杠改落 runs 标记（`applyInlineMarkInAtomSegment`：选区 markRunRange、无选区标记种子选中打字替换，段内既有字面 MD 先物化），纯文本段字面双态不变。
- Web 同病双修：`materialize_mix_inlines`（ops.rs）同口径——全纯文本段骨架行逐行升格+标记落 Node 标记（bold/italic/code/strikethrough，formula 升公式原子；highlight 无 Node 字段维持字面涂装），含既有原子/标记段只物化文本节点内字面标记；`insert_inline_atom` split 前物化并换算 tok_pos。Web 原子段行内标记斜杠本就落元素（apply.js <b> 等）无同病。

## 型别覆盖账

- 行首/段内混排逐型：quote/callout/codeBlock（单行）/heading1-3/todo/bulletList/numberList/mathBlock/formula/divider 骨架行升格；image/gallery/imageTextRow 无骨架行形态、原子插入路不变。段形态：空段骨架（既有升格）、单行骨架（既有升格）、Rich 单行（物化标记）、多行混合（逐行升格）、已含原子段（物化余字面）。表格恒块级否决；多行代码围栏否决维持双态。
- 逐标记型：bold/italic/strikethrough/code/highlight（iOS runs 标记；Web highlight 字面涂装登记）、formula（升原子）、hashtag（字面 # 涂装不变）、link（表单路不变）。

## 验证

- iOS 静态门禁 `verify_ios_static.sh` STATIC ALL PASS，新增 MIXHEAD-1..6 锁（物化单点/原子插入物化序/原子段标记/否决面/标记型集/行升格型集）；负对照 main 旧代码 MIXHEAD-1..4 全红。
- Web ops.rs 单测改判 Rich 物化断言并新增加粗行首插引用、多行混合标题行升格两例（本地内存低未跑 cargo，CI 验）；rustfmt 解析通过（未全文件格式化，仓库非 fmt 干净口径）。
- 未验：Swift 编译/模拟器真路径（Actions 严格 27.2 待合流整档测：已有长段行首插 code/callout/heading 后同行追加文本/异型、加粗+引用/提示/标题同行预览渲染、修复前后同景截图）、Web 探针真斜杠序列、真机终判。直接手打 `**` 入已含原子段仍字面涂装（斜杠路已物化），登记未闭。

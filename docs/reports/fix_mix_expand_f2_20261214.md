# 混排扩大根治 F2：iOS 物化接入面扩展（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-expand-f2`，基线 `fix/ios-mix-head-bold` `6ddb3a79`，不合 main。卡块冻结未碰（imgTextCard/musicCard 只改斜杠落段分流、不改卡面机制），表格维持块级。本地只跑静态。

## 审计实证（接入面缺口）

`materializeMixSegment` 仅两调用点（原子斜杠/五标记斜杠）：手打定界符、粘贴、并/拆块、hashtag/link/paragraph 斜杠、forge 整段套用入含原子段均不物化字面残留；imgTextCard/musicCard 段内有文整段换卡吞文；物化表格/多行围栏整段否决过宽；工具栏选区回投按 sourcePrefix 错移。

## 根治（机制扩展，不逐点补丁）

物化本体单点不变（MomentAtomKind.materializeMixSegment），接入面收口 MomentEditorModelMdHandoff（commitMaterializeMixSegment/materializeAtomSegment/forgeAtomSegmentGuard/splitSegmentForCard，applyInlineMarkInAtomSegment 同迁入）。

1. **提交边界物化**：含原子段在 endEditingToPreview（handoff）/commitMdEdit（mdcommit）/会话转移 landEditingSession（transfer，拆块/落点/游程折叠光标选区转移统一承接）交接时物化字面 MD，手打/粘贴/导入存量懒物化统一承接。评估：组字 marked 未提交不物化（Diag skip marked，下次交接承接）；交接后本段无 caret，焦点转移落他段时他段落点按块身份+块内偏移锚还原、源段长度变化不扰（非零选区拖拽中不物化、交接承接）；撤销不另压步（undo=fold，Diag 明示）——文本爆发/结构 op 返回点快照恒在物化前，物化并入既有步一次撤销同回，无编辑存量懒物化与尾随段物化同口径不设步；纯文本段不物化保双态。Diag `EDIT mix commit materialize … via= undo=fold`。
2. **斜杠缺口**：hashtag 入含原子段先物化（# 字面涂装不变）；link 提交时先物化（取消零副作用不变），无选区落 `_link` runs 种子（childrenFrom 重组 link 节点）而非字面 `[种子](url)`，纯文本段字面双态不变；paragraph 入含原子段先物化即脱骨架（forge 守卫）；table 拆段前后段含原子+字面先物化、选区/落点按表换算。
3. **forge 守卫裁决**（forgeMd 首判单点）：整段选区/多段套用入含原子段——heading/quote/callout/todo/bullet/number 先物化再整段原子化套用（内层原子压平入正文、文本全保，与选区包原子同口径，todo 勾选保真）；codeBlock/mathBlock 多行无原子形明确否决保原文（Diag veto atom-multiline）；table/divider 禁骨架压平——单段入口先行分流（table 拆段保文本、含选区含原子不压平入表头 sel-atom-preserve；divider 原子插入保内容），多段套用逐段跳过计数（atomSkipped），forge 守卫兜直调否决（Diag veto atom-segment）。
4. **卡拆段保文本**：imgTextCard/musicCard 比照 table 按落点拆前后段（runs 逐字保、原子身份随段、含原子+字面先物化、选区文随段保留），卡插中间、空侧不留空段；空段维持整段换卡本体。Diag `EDIT card split …`。
5. **物化否决改逐行豁免**：表格组（表头/分隔/含 | 数据行）与多行/空围栏组逐字保留（围栏内不物化标记）、余行照常物化，不再整段回 nil；表格判据收紧验分隔行——core `table_aligns` 无 FFI 直出，经同源 `mdClassify(表头+分隔行)=="table"` 复用（分类层表格支即 table_aligns 单源；表头恰被列表/缩进代码支先行命中的极端形不豁免、照常物化）；未闭合围栏按段尾闭合（单行正文升格、多行豁免，尾随空行不计正文）。Diag 物化账加 `exempt=`。表格渲染拆段不在本线。
6. **工具栏选区回投**：执行体回写真实套用区间（SlashSession.appliedStart/appliedLen，物化映射/前缀位移已含），选区入口只读真实区间回投（Diag src=applied），sourcePrefix 推算退役；执行体未回写（如 formula 原子替换选区）不重投、落点归执行体。

## 验证

- iOS 静态门禁 `verify_ios_static.sh` STATIC ALL PASS；MIXHEAD 续号至 12（4 改判逐行豁免、7 提交边界、8 斜杠缺口、9 forge 守卫、10 卡拆段、11 未闭合围栏、12 真实区间），RD253-21/FS200-3 随机制改判计数。负对照：新锁在基线 `6ddb3a79` 旧代码 MIXHEAD-3/4/5/7-12 全红（3/5 为函数迁文件）、新代码全绿。
- 改动 Swift 文件 swiftc -parse 通过（语法层）；未跑编译/模拟器（本地只跑静态口径）。

## 止损登记（未闭/未验）

- 未验：Swift 全量编译、Actions 严格 27.2 模拟器真路径（手打 `**` 入原子段失焦物化、焦点转移物化不扰他段落点、hashtag/link/paragraph 入原子段、整段 forge 原子化、table/divider 整段保内容、imgTextCard/musicCard 段内有文拆段、表格/多行围栏豁免余行物化、工具栏原子段标记回投罩原文）、修复前后同景截图、真机终判。
- 未聚焦的导入存量含原子+字面段不物化（开篇不改文档，聚焦进出后提交边界承接）。
- list-item 内含原子段：table 斜杠拆段不达（宿主非顶层）走 forge 否决保原文；提交边界只承接顶层 paragraph/todo。
- link 选区罩原子格时 `_link` 落原子 run、落盘随原子节点还原不带链（既有形态，本线未扩）。
- 表格组数据行以含 `|` 为界（空行后表格行不再属组）；表格行内字面标记豁免保留不渲染（表格渲染拆段另线）。
- Web 同病面不在本线（F2 为 iOS 物化接入面）。

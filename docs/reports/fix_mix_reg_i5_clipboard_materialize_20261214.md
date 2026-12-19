# 登记线 I5：剪贴板 FFFC 原子身份恢复 + 未聚焦导入存量物化（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/mix-reg-i5-clipboard-materialize`，基线 `fix/ios-mix-head-bold` 3cf44fad，不合 main。卡块冻结未碰；避开 caret/permission/backup/repro 文件面（MomentEditorTextView 只动 copy/cut/paste 区）。I1 highlight/I2 lang/I3 文法/I4 原子身份并行同触面未预合，合流对账点：MomentEditorRunPaste（I4 原子身份可能同触）、ops.rs insert_cols（I3 文法可能同触 materialize）、dispatch pasteInlines。

## 定性（代码层 proven）

1. **剪贴板身份丢失**：iOS `copy` 含原子选区只写展开纯文本（`UIPasteboard.general.string`），`cut` 无覆写走系统（attachment 图 + U+FFFC 入剪贴板，粘回被图片分流或摘占位）；`paste` 遇 FFFC 摘占位纯文本。Web copy/cut 只供 `spanText` 纯文本或原生 DOM 序列化，paste 只取 `text/plain`（html 里的 `data-mn-atom` 从不回读），跨段粘贴 `replaceRange` 只带文本。双端原子身份在剪贴板层整段丢失，粘回只剩展开字面。
2. **未聚焦存量不物化**：物化承接点只有斜杠插入与提交边界（iOS handoff/mdcommit/transfer、Web blurBlock），打开路径（iOS EditorModel.init、Web doc 初始化）只做尾随段/行内归一/围栏合并。导入/存量含原子段字面 MD 未聚焦只读面恒字面 `**`，聚焦进出才收敛。
3. **表格/多行代码豁免字面**：物化逐行豁免（F2/F3）后，含原子段永不进 MD 预览，豁免行在只读/编辑面恒字面骨架。评估见下，止损登记不硬上。

## 根治

### ① 结构化载荷（双端同 schema）

载荷 `{v:1, kind:"moment-inlines", plain, inlines}`，inlines 为 core children 形（文本标记/link/原子原节点逐字），plain 为展开面（原子正文代占位）。双写恒带纯文本回落：跨 App 只见展开正文，不带占位字、不损毁。

- iOS（MomentEditorRunPaste.swift `ClipboardInlines`）：私有 UTI `com.canopies.moment.inlines` + `public.utf8-plain-text` 同 item `setItems` 整替（防旧载荷与新纯文本错配）；copy/cut 共用 `writeAtomSelection`（cut 新增覆写：双写后 `deleteBackward` 走 shouldChange 漏斗）；选区 runs 经协调器按段基准字体提取（游程逐段、段间单 `\n`，标题粗体不误入 bold）。粘贴私有载荷优先，校验过交模型 splice；载荷超限/提取失败回落展开纯文本（旧行为）。
- Web（js/core.js 提取/双通道、canvas/selection 接线）：选区 DOM 提取行内列（`span.mn-atom` 认 `data-mn-atom` 原节点、标记元素落 bool 键、高亮回裹 `==` 字面存储口径、跨段边界单 `\n`）；copy/cut 事件 `setData` 自定义 MIME `application/x-moment-inlines+json` + `text/html` 属性载体（`data-moment-inlines=base64`，正文可见）+ plain；keydown 跨段复制走 ClipboardItem（`web ` 前缀自定义格式，逐级回落 html/plain、纯文本）。粘贴读 MIME 优先、html 载体兜底；单段发 `pasteInlines`、跨段随 `replaceRange` 载荷列恢复（ops insert_cols 单点，纯文本按行切列行为逐字不变）；原子选中粘贴结构化载荷放行 canvas splice 不进子编辑草稿。
- 校验门（双端同口径，Diag 记拒绝原因）：schema/界限（inlines ≤512、节点 ≤2048、plain ≤20 万字、iOS 载荷 ≤1MB）/块级卡块型黑名单（table/musicCard/link-card/imgTextCard/embedCard/attachment/video/audio/paragraph/list-item 顶层整载拒绝，卡块冻结与表格块级不压进行内）/plain 三方对账（载荷 plain == 行内列展开面 == 剪贴板 plain，防陈旧/伪造载荷与可见文本分叉）。任一不过回落剪贴板纯文本，保真不损毁。未知 typed 型走不透明原子保真（任务32）。
- 身份恢复：splice before+载荷+after 落模型（选区替换语义），实例 id 全续号（同篇复制粘贴原子不与原原子同 id，防 childrenFrom 同身份预合并吞一枚）；splice 后含原子即物化字面 MD（宿主/载荷既有字面标记同承接），落点按物化映射换算；撤销压一步。代码块宿主（iOS 含 MD 源码态 `pasteStaysLiteral`）恒字面回落纯文本；列表项宿主同承接。highlight：iOS runs 键往返，Web 无 Node 字段回裹 `==` 字面（字段落地仍登记另线）。

### ② 打开时有界批量物化（双端同口径）

- iOS `materializeImportedSegmentsOnOpen`（EditorModel.init，尾随段物化前）：顶层 paragraph/todo + 列表项含原子段，廉价预筛（原子在场 + 字面定界/骨架行迹象，宁宽勿漏）后物化本体单点 `materializeMixSegment`。
- Web `clipmat::materialize_atom_segments_on_open`（doc 初始化，normalize 之后、初始快照前）：同宿主集、同预筛、物化本体单点 `materialize_mix_inlines`。
- 有界：段数 ≤200、字符 ≤20 万双预算；超限段不物化、留提交边界/失焦懒物化承接，Diag 记 `scanned/changed/deferred` 账不静默。语义等价归一不设撤销步（尾随段物化/undo=fold 同口径）；纯文本段双态不动（预览渲染承接）；幂等（再开零扫描）。
- 导入路径全经打开单点（iOS EditorModel.init / Web doc 初始化），导入存量未聚焦即物化，只读面与编辑涂装/导出同账。

### ③ 表格/多行代码拆段渲染评估（止损登记）

结论：**不硬上，登记另线**。拆段渲染 = 物化时把豁免行组拆为独立 paragraph 段（表格骨架段/围栏段自进 MD 预览渲染表/代码面），技术上可行但止损门不过：

- 结构变更面大：块 id/块数/尾随段/选区跨段端点/撤销快照/collectSync 同步账全随拆段漂移，打开时拆段还会改写用户未编辑的文档结构（与②语义等价归一不同，拆段是结构事实变更）。
- 宿主受限：列表项/todo 宿主内豁免行无法拆顶层段；豁免行与原子同行混排时行组边界与原子面交错，拆点不唯一。
- 回并语义未定：拆出段与前后段的删除/合并/回车行为、再编辑表格骨架后与原段关系，无现行口径，须先裁定再落码（未定因不落码）。
- 现状保真：豁免行逐字保留、导出 MD/HTML 走骨架真值不丢字，只是含原子段内只读面字面呈现——登记为呈现差，非数据损毁。

## 止损账

| 项 | 判据 | 结果 |
|---|---|---|
| 保真零损毁 | 校验不过/超限/块级型入载荷整载回落纯文本；跨 App 只见展开面 | 单测负对照（plain 不一致/表格/卡块/陈旧 plain 全拒）+ 静态锁 CLIPMAT-1/3 |
| 往返 | 复制含原子段 → 载荷 → 粘贴型别/变体/正文/标记全保、id 续号 | 单测 clipmat_roundtrip_atom_identity + highlight 回裹 + 切列保原子 |
| 身份恢复 | splice 后原子为真节点非占位/字面，落点映射 | op_paste_inlines/insertPastedInlines + CLIPMAT-4；真路径未验（见未验） |
| 未聚焦物化 | 打开即物化、纯文本双态不动、幂等、有界 deferred 记账 | 单测 clipmat_open_materialize_unfocused/bounded（205 段：200 物化 + 5 deferred） |
| 表格拆段 | 评估定性 | 止损登记（上节），不实施 |

## 验证

- Web 定向单测：`cargo test -p moment-web clipmat` 6/6；既有 `mix_materialize_expand_f3` 1/1（insert_cols 重构回归）。
- iOS 静态门禁 `verify_ios_static.sh` STATIC ALL PASS，新增 CLIPMAT-1..8（载荷双写/copy-cut/校验续号/splice/打开有界/双端同 schema/Web 打开物化/Diag 决策）；负对照基线 3cf44fad 代码 CLIPMAT 判据全红（载荷/writeAtomSelection/打开物化/Web clipmat 均不存在）。
- JS 拼接语法 `node --check` 过；改动 Swift 文件 swift-frontend -parse 过（非类型检）。
- 未验：Swift 全量编译/模拟器真路径（复制含原子段粘回同篇/跨篇、剪切、跨段选区复制粘贴、导入存量打开只读面、修复前后同景截图）、Web 探针真序列（copy/paste 事件、ClipboardItem 自定义格式引擎差异）、真机终判——统一合流整档测。本地内存低未跑全量构建/wasm/整档探针。

## 未闭/登记

- 表格/多行代码行豁免字面渲染：拆段评估止损登记（上节），另线先裁回并语义。
- 拖放（dragstart/drop）未接结构化载荷：原生拖放仍纯文本/html 面，原子身份不恢复，登记观察。
- highlight core Node 字段仍另线（Web 回裹 `==` 字面不丢标记）。
- 超预算存量段（>200 段/20 万字）打开不物化，留提交边界承接，Diag deferred 可读。
- MD 源码态宿主（iOS）/代码块宿主结构化粘贴回落展开纯文本，身份不恢复（字面宿主口径）。

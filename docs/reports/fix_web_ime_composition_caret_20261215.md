# Web 九宫格拼音组词预览光标压文本根治（2026-12-15）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

证据标注：用户真机照片（2026-12-15 12:23，Web 生产戳 110893374d）为故障真值；桌面双引擎同景实测不复现；修复机制与探针量测为本线实测；iOS Safari 真机终判待用户回报，不记通过。

## 现象

混排行（文本「你定你的」+ 引用原子 hey 后）九宫格拼音组词预览长串下划线「ji jing de ge ge gei de heng ming min」折行，蓝光标压在第二行 min 的 i/n 之间（末字字形中间），应贴 min 末尾之后。放大判读：光标高约一行（28pt 量级），x 恰在末字之前一字位。

## 排查账（逐路证实/证伪）

- 夹具双引擎：原子+ZWSP 锚后长拼音组词折行，Chromium CDP `Input.imeSetComposition` 逐拍、WebKit 合成 composition 事件+insertText 替换，四落点（原子后/段首锚/文本尾锚/普通文本）光标恒贴末字右缘（caret.left ≈ lastChar.right），不复现。
- 真应用 dist（110893374d）：新建笔记→文本→斜杠引用原子→同串拼音逐拍组字，双引擎光标恒贴末字右缘、选词上屏保真，不复现。
- 代码审计：组字中选区守卫齐备——selectionchange 规范化 composing 早退、beforeinput 规范化跳 isComposing、ensureCaretVisible composing 早退、__mnPaint composing 跳过、collectSync/collectInputSyncMap 组字段落延后。无组字中改选区/重绘路径。
- 差异面收敛：iOS Safari IME 的 marked text 与尾随 ZWSP 锚同居一文本节点（原子后锚形态），组字选区亲和把 ZWSP 计入组字尾、光标绘在末字之前；普通文本组字（无尾锚）无此形态。另两处同族守卫洞：beforeinput/input 的 isComposing 在部分 Safari 组字更新拍可为 false，inputType 带 Composition 时旧口径会误规范化选区/误复位组字标志让 processInput 中途介入。

## 根治（机制整替，非消费方补丁）

- `selection.js`：compositionstart 规范化/跨段收拢后摘除光标正后方 ZWSP 锚（`detachCompAnchor`），marked text 落无尾锚节点、与普通文本组字同形；compositionend 空节点恢复锚保几何落点（`restoreCompAnchor`），已上屏文本自身即锚不恢复。
  - 删锚走 `deleteData`：`data` 整赋会把节点内选区复位到 0（双引擎探针实证，文本尾锚组字落段首）。
  - 空段唯一内容摘后换 br 占位：空文本节点/空块上 Chromium IME 组字丢选区（探针实证），br 让 IME 附着、marked 落 br 前；结束恒摘 br（残留入同步 HTML 成尾换行），取消组字重建 ZWSP 锚。
  - Diag 决策行：`ime caret anchor detach/restore`、`ime caret zwsp-after-caret`（组字更新拍光标后仍现 ZWSP 时记，真机日志可判读）。
- `selection.js` beforeinput 钩 + `md-session.js` input-stale 自愈：inputType 带 Composition 一律按组字自有放行，不误规范化、不误复位组字标志。
- iOS 原生端同族静态对照：原生文本系统 marked text 无 ZWSP 锚形态，不动。

## 验证

- 新探针 `tests/probe_ime_composition_caret.mjs`（入册 l1_manifest nightly）：双引擎四落点逐拍真组字断言 marked 节点无 ZWSP、光标贴末字右缘不压字、选词上屏保真、摘锚 Diag 在册/无锚负对照、取消组字锚恢复——ALL PASS。
- verify_rustweb 新增 §118 锁（摘锚/恢复/br 占位/组字型守卫/探针入册 + data 整赋负对照）。
- 未验：合流后 Web 重部署 + verify_live + 生产 e2e + 云端复测；真机 Safari 九宫格组词终判归用户（同景长拼音折行光标贴末字后、选词上屏、删改）。

## 回归修复（2026-12-15，cf0657c2 合 main 9ec43003 后 verify_live 35/36）

唯一红 `probe_md_blur_commit` bc-ime-confirm 三断言：分段上屏期望「# 标题」实得「题# 」、上屏后回车转渲染 FAIL、Diag marked text FAIL。真序列逐拍定因（CDP imeSetComposition biao → Enter → insertText 标 → ime ti → insertText 题，选区/节点/Diag 全程快照）：

- 标题骨架 DOM 为 `DIV.mdsrc > SPAN.md-heading-line > [SPAN.md-skel「# nbsp」, 文本 ZWSP]`，块内唯一子节点是包裹 span。旧 br 占位判据只看 `el.childNodes.length===1`，把标题骨架误判真空段：锚节点换 br、选区复位到包裹 span 起点（骨架之前），marked text「biao」落段首 DIV 层、光标坠 md-skel 内；insertText「标」无事件不上屏，ti/题在段首顶替，最终「题# 」且 kind=none，回车提交不成标题、marked text Diag 亦因组字选区已破不发。
- 根治：br 占位只许锚节点是块的唯一直接子节点（真空段）；嵌套骨架形态摘锚后留空文本节点、光标原地组字（form=node，与原子后锚同形，marked 节点仍无尾锚，九宫格修复不回退）。摘锚 Diag 带 form=br|node。
- 附带同族：WebKit 取消组字会把删空的锚节点摘出 DOM，旧恢复只认活节点直接 bail、锚丢失。恢复改以 compositionend data 判上屏/取消（非空不塞 ZWSP 分隔正文），取消且节点已脱离时按摘除记录的父/后兄弟原位重建 ZWSP 锚、光标在父内才回锚前。
- 因子隔离附记：骨架尾空格若为普通空格，Chromium 组字上屏亦丢（compositionend 有 data、无 input、marked 变普通文本）；真 DOM 以 nbsp 承载（push_skel_span_locked）上屏正常，探针夹具已按 nbsp 复刻。
- 验证：`probe_ime_composition_caret` 扩标题骨架嵌套形态双引擎分段上屏（biao→标落点、ti→题成「# 标题」、form=node）+ WebKit 取消锚恢复，105 断言全绿；verify §118 扩锁 br 真空段判据/form Diag/data 判据/脱离重建 + 旧误判据负对照。`probe_md_blur_commit` 全绿见本线提交说明。真机 Safari 九宫格终判仍归用户，未记通过。

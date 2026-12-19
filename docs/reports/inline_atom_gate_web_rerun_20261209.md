# 行内原子止损门 Web 补跑回填（2026-12-09）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

背景：止损门复跑（e9bbf179，inline_atom_gate_rerun_20261209.md）
判过门附覆盖前提，但 Web 本批复跑未取得、证据未全闭，登记
「开原子三路前须补跑，补跑若红则判读作废」。本批即该补跑：
现 main Web 端真浏览器实测五段构造，只测不落产品码、不开
原子、卡块冻结零触碰。

## 判读结论：过门（Web 面证据闭合，覆盖前提不变）

判读标准同任务 30/复跑：内容不丢、不崩、保存往返不吞 = 过；
任一面吞文本或保存丢节点 = 不过（呈现降级可接受）。

Web 五面全过（探针 11/11 checks true，`[fidelity] ALL PASS`，
exit 0）：编辑进入五段全显且两原子为占位 span、尾键入保存
落盘 children 五段逐段恒等、整页重开五段+尾字全显占位仍
两枚、导出 MD/HTML 五段文本序全保。e9bbf179 §2 的
「Web 复跑未取得」至此回填闭合，总判读「过门附覆盖前提」
成立、不作废。

覆盖前提不变（复跑报告首节）：只覆盖已含任务 32 保真改造
的旧端（≥0.9.133-fix iOS、第五合流生产戳起 Web）；≤0.9.132
读原子文档仍按任务 30 损毁。存量覆盖风险认账仍属开原子前
产品裁定，不在本批。

## 构造与基线

构造同任务 30/32/复跑：标题「原子门探针」，单段落 p1
children = 文本「前文甲」+ quote 原子（id=q1，子文本
「引用乙独有词」）+ 文本「中段丙」+ callout 原子（id=c1，
calloutType=warning，子文本「标注丁独有词」）+ 文本
「尾文戊」；编辑时段尾键入 Z。

- 基线：main 1938154e（构建时点 main；其后 main 合入
  duo 折叠批 0c599fc4，仅 iOS 面 8 文件，不触 Web 原子路）。
  此前同探针已在 abc47af8 基线跑过一轮 ALL PASS
  （wasm 4,577,744 B），本报告以 1938154e 轮为据。
- 构建：worktree `Moment-atomgate-web` 内
  `rust/apps/web/build.sh` 生产口径（MOMENT_SQLITE 默认 1，
  cargo release wasm32 + sqlite-backend → wasm-bindgen →
  wasm-opt -Oz），exit 0，dist ready 7.3M，主 wasm
  `moment-web-3e2660980f_bg.wasm` 4,580,432 B。
- 探针：`tools/atom_gate_probe.mjs`（本批扩面：落盘
  children 逐段断言、重开呈现、真 UI 导出 MD/HTML 下载
  内容断言；扩面提交 5191bdce 已随 c3fa6429 入 main）。
  probe-env（source ensure-env，TMPDIR ~/workspace/.tmp-probes），
  headless Chromium 真浏览器，IDB 同源播种旧全量键形态、
  `?backend=idb` 面打开（编辑保存与默认 SQLite 面同路，
  既有口径；落盘 JSON 可直读）。
- 过程登记：首轮 worktree 在二次构建中被主线合并清理
  （探针提交已入 main），重建 worktree 于 1938154e 重跑
  全程，证据为第二轮原始输出。

## 逐面证据（原始输出节录，2026-12-09 21:24 CST 轮）

- 列表：`[list] title visible: true`；摘要含「前文甲」、
  不含两原子文本（首子取材既有降级，复跑 §4 口径不变）。
- 编辑进入：五段全 true；p1 DOM 为文本与两枚
  `<span class="mn-atom" contenteditable="false"
  data-mn-atom="{原节点JSON}">` 交错，span 文本依次
  「引用乙独有词」「标注丁独有词」，attr 内 quote/q1、
  callout/c1/calloutType=warning 原样。
- 编辑保存：段尾键入 Z，Diag 决策链
  `EDIT focus block p1` → `EDIT input sync applied
  (1 blocks, total 1)` → `IDB save_memo ok up=1 del=0
  bytes=419`；落盘 children 逐段 =
  `[{text:前文甲},{type:quote,id:q1,children:[引用乙独有词]},
  {text:中段丙},{type:callout,id:c1,calloutType:warning,
  children:[标注丁独有词]},{text:尾文戊Z}]`，五段序/型/
  id/文/calloutType 全保（任务 30 同面为单文本节点、
  节点全丢——止损点已除的 Web 侧直接对照）。
- 重开：整页重载深链，五段+「尾文戊Z」全 true，
  mn-atom span 仍 2 枚、attr 原节点不变；Diag
  `SQLITE backend mode=idb source=url`、
  `EDIT open memo=atomgate1`。
- 导出 MD：真 UI 更多菜单 → 导出笔记 → Markdown，
  下载 84 B，正文「# 原子门探针 / 前文甲引用乙独有词
  中段丙标注丁独有词尾文戊Z」压平全保序对，Diag
  `EDIT export md memo=atomgate1 84B`。
- 导出 HTML：同路径 HTML 项，下载 160,982 B，五段
  文本序全保（探针 orderedAll 断言）。
- 汇总：`[fidelity checks] {quote,callout,calloutType,
  quoteText,calloutText,storedFiveSegs,editorSpans2,
  reopenAll,reopenSpans2,exportMd,exportHtml} 全 true`
  → `[fidelity] ALL PASS`，exit 0。负对照血统：同构造
  任务 30 旧端 storedFiveSegs/editorSpans2 必红
  （节点压平、无占位 span），断言锁行为非文本。

## 未验项（如实登记）

- 默认 SQLite 后端面未单独跑（本轮 ?backend=idb 面，
  同任务 30/32 口径；编辑保存逻辑同路，任务 30 首轮
  默认面呈现一致在案）。
- iOS 设备面仍未验（同复跑 §3：无 UI 造法、无种子注入
  通道；代码层链全通在案），待原子一期真实文档真机判读。
- 摘要/标签首子取材不含原子文本：既有降级，本轮列表面
  复证，一期落点须裁定是否下钻（复跑 §4）。
- 占位删除/光标跨占位/组字邻接属原子一期落点面，
  本批只验旧端保真，不冒充。

## 结论回填

e9bbf179 总判读维持：**过门（附覆盖前提）**，Web 面
由「依任务 32 推定」升为本批现 main 实测闭合。开原子
三路（core/Web/iOS 落点）的前置证据至此齐备；开路时
仍须带：存量旧版本覆盖风险认账、摘要首子下钻裁定、
iOS 设备面首验。

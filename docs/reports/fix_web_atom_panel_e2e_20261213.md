# Web 原子单击面板生产 e2e 未闭核查（2026-12-13）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据

状态：已定因 · 探针根治待合入；真机终判未报。基线 main c3a09672，分支 fix/web-atom-panel-e2e。

## 应然形态判定

- 行内原子（同行混排 span.mn-atom）单击直开对应子编辑浮层面板（apply.js click 分流，2026-12-13 裁定；iOS atomEditPanel 同为行内原子口径）。
- 块级 MD 骨架（空段斜杠落块级本体，如引用 `> 同文测`）渲染态 .md-hit 单击进源码双态编辑，不开原子面板（render.rs enter_md_source；改面板则源码编辑与骨架内再斜杠混排无入口，与双态设计冲突）。

## 定因（复现 proven，本机现行 dist 真点击）

- 生产 e2e 三面非同行原子：引用骨架内再斜杠内联代码落源码 `>同文测\`同文测\``，提示/独立代码同为块级骨架/源码标记，单击进内联源码编辑是双态应然，非面板失效。
- 真斜杠同行三原子（文本尾依次斜杠代码块/Callout/引用）逐面单击：面板标题代码块/Callout/引用逐一对应，改同文 The 提交后再逐面单击不串面、不整选，末面真触摸 tap 同过。
- 探针缺口：probe_atom_selected 的 multi 同文三原子为导入夹具构造，真用户斜杠路径未锁——夹具绿不证明真路径（历次假绿同型）。

## 根治

- probe_atom_selected 扩 realslash 景：真斜杠建同行三原子→逐面单击直开面板→改同文提交→逐面再单击标题/内文对应（末面 touchscreen tap）。
- 扩 blocksrc 景锁分流：块级引用渲染态无原子、单击进源码双态且面板恒不在场，防误判/误改方向。
- 产品代码零改动（行为已达应然）。

## 验证

- 本机现行 dist（8098）Chromium 真点击 probe_atom_selected ALL PASS（typing/paste/composition/backspace/multi/realslash/blocksrc/second-slash，零 pageerror）。
- 未验：生产域云端浏览器按同行原子形态复测（父线）、真机 Safari 触摸终判归用户。

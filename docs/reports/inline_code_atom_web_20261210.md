# 行内原子二期短代码 Web 路（2026-12-10）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

基于 core 支 `feat/inline-code-atom-core` 7d610d66，
分支 `feat/inline-code-atom-web` 独立 worktree 落地，
不合 main；卡块冻结未动（drag.js 零触碰），时间流
分组未硬分。接口约定见
inline_code_atom_core_20261210.md：单行 codeBlock
原子、无语言字段、MD 语法 `[[moment-code:]]`。

## 落点与面

- 插入：段内已有他文时 `/codeBlock` 在令牌位落行内
  原子混排（普通段落与列表项宿主，与一期 quote/
  callout 同构），种子字面 `code`（与块级围栏种子
  同字），光标落原子后；空段/纯令牌段仍走块级围栏
  双态（多行代码维持块级），MD 源码段不承接。
- 面：`blocks::atom_face_class` 补 codeBlock →
  `mn-atom mn-atom-code`；编辑面桥 decorateAtoms 按
  data-mn-atom type 派生同名类；CSS 等宽字 +
  --md-face-code-bg/边框/内圆角令牌（MdFace 单源），
  inline-block 同行、超宽封顶面内自折、基线对齐。
- kind 分发：MD 预览 InlineSeg::Atom 改按 kind 分发
  quote/callout/codeBlock（callout 变体白名单外回落
  note、未知 kind 恒基面），退役 callout_type 有无
  猜型——旧口径 codeBlock（callout_type=None）误落
  quote 面，verify §100 负对照锁零残留。
- 子编辑：双击开浮层（恒一行、等宽字），Enter 含
  Shift 恒提交不换行、Esc 取消、失焦提交；atomEdit
  认 codeBlock，只换 children 文本、id/type 全保、
  空文本删原子；单行不变式在 dispatch 单点守卫，
  粘入换行折空格并落 Diag 决策行，不产多行原子。
- 光标：一格语义沿一期通用机制（ce=false、rangePoint
  钳近侧边界、方向键跨格、单击整选、退格整删、选区
  跨原子原生），code 原子同为 span.mn-atom 自动承接，
  探针逐项实证。
- 导出：HTML 原子面补 codeBlock（span.mn-atom-code
  包 `<code>`、字面标记不解析、尖括号转义，与 core
  保真面同形），兜底 CSS 同步；MD 导出走 core
  `[[moment-code:]]` 扩展语法。

## 验证（本机，定向合批）

- Rust 行为测：`cargo test -p moment-web inline_atom`
  2 passed（insert 混排形状/无 calloutType/空段·MD
  源码段·标题表格负对照、export code 面字面转义）。
- 生产构建 build.sh exit 0：dist 7.4M，主 wasm
  4,683,583 B；wasm 预算按实测+3,000 续更 4,686,583
  并注归因（core+Web 二期入链，合流后按合流实测
  再续）。
- 桥 JS 六文件拼接 node --check 过；探针语法过。
- verify_rustweb 全量 ALL PASS（235 ✓）：§97 act 集
  负对照同批改判 quote/callout/codeBlock 注血统，
  新增 §100 锁二期面/kind 分发/探针入册。
- 真浏览器探针 tests/probe_inline_code_atom_web.mjs
  15/15 ALL PASS（headless Chromium，?backend=idb）：
  预览 [[moment-code:]] kind 分发 code 面、段中
  /codeBlock 同行等宽面、落盘三段恒等无 calloutType、
  原子后键入、ArrowLeft 跨格、选区跨原子、单击整选、
  双击子编辑字面 `let x = **字面** <tag>` 保真、换行
  粘入折空格、Shift+Enter 提交、重开面在、导出 MD
  扩展语法/HTML mn-atom-code、退格整删、空段
  /codeBlock 负对照走围栏零原子。探针入 l1_manifest
  nightly L2。一期 probe_inline_atom_web 同 dist
  回归 13/13 ALL PASS。

## 未验/遗留

- 默认 SQLite 后端面未单独跑（探针 ?backend=idb，
  与一期同口径；编辑保存逻辑同路）。
- 组字邻接原子、触摸长按拾起含原子段、真机终判
  未验；「短」呈现封顶沿面内自折，无数值上限
  （core 口径）。
- iOS 面（ExportInlines mn-atom-code 臂等）归 iOS
  路；合流/部署/CI 未跑（合流时合批），不记全绿
  已上线。旧端覆盖前提同一期（不透明占位保真）。

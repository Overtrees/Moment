# 线 AW：引用探针契约漂移根治 + 同类面扫（2026-12-20）

> 状态：证据层线报告 · 适用端 Web + core · 最近核对 2026-12-20
> 结论状态：现行
证据层：本地探针串行复现（worktree dist 起服）+ 代码层通读定因 + 修复后逐支探针复证与负对照 + 混排矩阵 198 对全跑。生产域复证随下次 Web 部署的 verify_live 执行。

## 结论

- 主探针 `probe_quote_enter_cursor` 已按原子机制设计意图重写判据，ALL PASS，负对照两项咬住。
- 同类面扫 30 支探针：红 14 支全部对账收口（探针契约漂移 11 支、量法漂移 2 支、深链前缀相撞 1 支），绿 16 支确认无漂移。
- 面扫中发现并根治 6 处产品缺陷：代码跨度变长定界、原子面板点击后键入无响应、块公式预览面贴左跳变、IDB 批量请求事件丢失致导入挂死（附 Blob 不支持引擎的字节回落）、选区起点亲和致后一标记面被吞、斜杠令牌剥离坐标错位。
- 门禁：verify_rustweb + verify_docs 全绿（见「验证账」）；moment-core 相关测试全绿。

## 主探针定因与重写

定因（线 AV 量测复现）：斜杠引用空段首插已改内联原子 + 子编辑面板
（`EMPTY_HEAD_ATOM_ACTS`，ops.rs），探针仍等 `[data-btype="mdsrc"]`
超时。旧契约「mdsrc 块编辑回车落下一段段首」随原子化退役。

新判据按原子机制设计意图锁行为（R51）：

- A 段：斜杠引用 → 面板开（种子全选）→ 打字替换 → Enter 提交；
  不变量：提交后光标不在引用面内、段内偏移 ≥ 引用面结束位
  （atomEnd）；续打落段内同行；A2 段尾回车建新段光标落新段段首；
  A3 原子再编辑提交后光标仍落原子后。
- 负对照 NC1/NC2：光标强制落引用面内 / 引用面之前，判据必须拒绝
  （实测 NC1 选区被规范化至原子前 off=0 < atomEnd=6，咬住）。
- B（MD 引用段再编辑）/ C（标题 mdsrc 负对照）/ D（真型引用块）/
  E（手打 `> `）保留，等待改严格（去 catch 兜底）。

实测关键量：A 提交后 off=4=atomEnd；续打 off=7；A3 后 off=5=atomEnd。

## 产品缺陷根治（面扫发现）

### 1. 代码跨度反引号变长定界（core）

代码标记文本含双反引号串时编辑面往返损坏：`literal_wraps` 与
`md_wrap_marks` 只升级双定界，内含 `` `` `` 被提前闭合（实测夹具
`let s = "``";` 渲染错位、同步回读改写模型、MD 导出围栏损坏）。
修复：单源 `code_span_wraps(text)`（export_text.rs，定界长 =
最长反引号串 + 1，首尾贴反引号/空格时内衬空格），编辑面与导出
共用；涂装解析 `emit_painted` 改同长串扫描（`find_code_span_close`，
与 preview::try_code_span 同口径）。测试：inline_editor 新增
`code_with_backtick_run_uses_longer_delimiter`，export_text 补
`a``b` / 纯双串用例。

### 2. 原子面板点击后键入无响应（Web）

根点击处理先 `openAtomEditor`（聚焦 + 全选文本框）再
`sel.removeAllRanges()`，WebKit 下连带杀掉文本框编辑选区：
光标钉 0、键入无响应，须再点文本框才活（dbg 实证 selectionStart
恒 0、insertText 无效；点文本框后恢复）。修复：清选区移到开面板
之前（apply.js）。

### 3. 块公式预览面贴左、进编辑居中跳变（Web CSS）

`.md-hit` 与 `.md-preview.block` 均 fit-content shrink-wrap，
`.math-block` 的 margin:auto 失效贴左；编辑态 `.md-edit-math`
居中 → 进编辑公式横跳。修复：含公式的热区与预览撑满列宽
（editor.css），两态同轴（实测 faceCx=196.5 与编辑盒中心一致）。

### 4. IDB 批量请求事件丢失致导入挂死（Web）

导入事务批量发请求后逐个 await：WebKit 批量派发 success 时，
后发请求可能在挂处理器前已完成，事件只派发一次 → 承诺永不
落定、整笔导入挂死（实证：16 请求事务 reqs 全过后 tx 永不
落定、后续事务全堵；Chromium 未复现）。同类 tx complete 迟挂
同病。修复三处（idb.rs）：

- `request_promise` 先认 readyState=done（直接取结果/错误）；
- 新增 `await_reqs_tx`：tx 处理器在 await 任一请求前挂好，
  5 处批量点 + 2 处单请求点统一走此路；
- `open_db` 单飞（并发开库各自跑改名搬运互堵）+ 开库超时
  迟到连接即关（泄漏连接堵死删除队列）+ 落定清超时计时器
  （此前每次成功开库 4s 后误报一行 open timeout）。

附：部分 WebKit 构建 IDB 不支持 Blob 值（put 报 UnknownError
「Error preparing Blob/File data」）：会话内探一次形态，
不支持时附件改存 ArrayBuffer 字节（读侧存量双读本就兼容），
单事务原子性不变（实证：附件导入由挂死 → `IMPORT ok atts=1`）。

## 同类面扫对账表

| 探针 | 结论 | 处置 |
|---|---|---|
| probe_quote_enter_cursor | 原子化契约漂移 | 判据重写 + 负对照 |
| probe_atom_selected | 空段斜杠引用产骨架假设退役 | 夹具改导入 MD 引用段 |
| probe_insert_caret_multiline | 深链 id 前缀相撞 + 粘贴点命中原子面 | 用例 id 改 codeMark；粘贴改点段首 |
| probe_block_compat | 斜杠 callout/codeBlock 转真型块期望退役；导出子面板 | 改原子判据 + 导出确认步 |
| probe_char_md_transitions | 进编辑落点认点击映射（线 X 项5）+ ZWSP 量法 | 打字前 End；editState 剥 ZWSP |
| probe_char_slash_items | 面板新增 table；五项原子化；em/del 标签 | ACTS 补 table；原子段改判；正则认语义标签 |
| probe_slash_head_mix | 原子标签认类名 | 改认 data-mn-atom type |
| probe_slash_e2e | 五项原子化 + 行内面面板统一 | 新增 atom kind；面板流 R1/R2/R3 |
| probe_first_line_mix | 空段引用开面板未提交 | 面板 Enter 提交后再续混排 |
| probe_md_chain_edit_render | 边框盒量法（8px 内衬补偿）+ 公式居中面 | 文本起点/中心量法；产品 CSS 根治（缺陷 3） |
| probe_slash_multidevice | 五项原子化；editbox 认 mdsrc；todo 整宽逐像素锁 | construct/SEL 改原子；面板几何；整宽区间判据 |
| probe_slash_ui_styles | 五项原子化 | 选择器/样式令牌改原子面；面板载文判据 |
| probe_mdchain_insert | md-edit-quote/code 骨架假设；链接落 md-hit 假设；深链前缀相撞 | 改原子/锚点判据；id 加 x 后缀 |
| probe_md_compose_hold | quote 组字在 mdsrc 假设 | 组字认面板 |
| probe_editor_web_matrix | 列表组提交合并首 bid；跳变逐像素锁 | 回渲染认首 bid + 全文保真；容差按组员数 |
| probe_md_todo_toggle | 列表 DOM 入口（首页网格化）+ Range 中心量法 | 深链直开；圆心锚文本行中心相对判据 |
| probe_mix_matrix | 浏览器崩溃假红 137 + 产品红 24（选区亲和 7、斜杠剥离坐标 9、面编辑判据 8） | 产品根治缺陷 5 两处；A2/B2 判据按面编辑语义回退认输入字；198 对全绿 |
| probe_md_blur_commit / probe_md_mix_chain / probe_md_preview_caret / probe_heading_caret / probe_caret_landing / probe_caret_cover_seq / probe_md_bistate / probe_web_inline_click / probe_hybrid_render / probe_char_p0_fence_hr / probe_char_kill_restore / probe_slash_anchor / probe_table_enter_chip / probe_seed_todo_edit / probe_mix_adjacent_extra / probe_ime_composition_caret / probe_slash_atom_ime | 无漂移 | 实跑 PASS，未改 |

### 5. 混排矩阵面产品缺陷两处（Web）

- 选区起点亲和：种子选区起点经 rangePoint 落前一标记外边界
  （零宽锚节点），打字替换整段删除后一标记面、字被前一面吸入
  （bold×italic 等 7 对样式丢B）。修复：rangePoint 增 forStart
  亲和——选区起点落偏移处首个可见文本节点（跳零宽锚），
  折叠光标口径不变（selection.js + __mnFocus 传 len>0）。
- 斜杠令牌剥离坐标错位：stripSlash 以 innerText 坐标
  （空原子计 0）经 rangePoint（空原子计 1）删区间，空原子
  （divider）前错位一格——删错字、'/' 残留（divider×B 9 对）。
  修复：剥离端点按可见文本游走同口径定位（core.js）。

## 验证账

- 主探针：ALL PASS（负对照 NC1/NC2 咬住）。
- 面扫逐支实跑 PASS。
- 混排矩阵 probe_mix_matrix：198 对全跑 PASS 176 + PASS-SPLIT 22（table 拆段），零 pageerror。
- moment-core：`cargo test -p moment-core` 全绿（含 inline_editor 33 passed）。
- verify_rustweb：ALL PASS。
- verify_docs：全绿（报告入册后重生成 DOCS §三）。

## 部署说明

探针面为 nightly 面；产品改动（core 定界、apply.js、editor.css、idb.rs、Cargo 特性）随下版 Web 部署 / 192 包生效，生产戳 ac7567c632 尚未含本批修复（IDB 挂死与面板键入两项为用户可感缺陷，建议随 192 前的下一次 Web 部署一并上线，由父代理排期）。

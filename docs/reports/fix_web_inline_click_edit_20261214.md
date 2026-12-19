# Web 同行混排点击进编辑根治 + 面板统一（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

- 基线：main `a42e398a`（1.2.0/179），分支 `fix/web-inline-click-edit`，worktree `~/workspace/Moment-webclick`。
- 症状：用户真机图（12:11 Web 生产域）同行混排一行中粗体/高亮「文字文字」、`#文字` 标签、小芯片「7」点击无法进入编辑态；iOS 日志（`2026-12-14_15-21.log`）同段大量 `EDIT atom tap miss`，双端同病（iOS 另线 E）。
- 追加裁定（15:18）：同行混排原子/标记型单击预览面统一开编辑框面板（引用/提示既有面板同形），全型覆盖，点面外文本落光标不串。

## 定因

审计账 `~/workspace/your_files/web-inline-click-audit.md` 代码层已证：

1. 标记 run（strong/mark/span.mn-tag-text/code/sup）**无专属点击处理、未被任何父层拦截**，面板只覆盖 typed 原子 10 型，标记双面缺面板且无回写路径（无 markEdit op）。
2. 两形态两链：形态 A（typed children 编辑面）标记靠宿主 contenteditable 原生落光标，tapLand 守卫只在原生已落选区时武装、无显式落焦兜底（iOS 有单识别器显式落焦，Web 无）；形态 B（MD 预览 `.md-hit`）进编辑只挂 Dioxus onclick（click 阶段合成事件，iOS 非可信激活不带键盘/未达同族，画布落焦主路已前移 pointerup 而 md-hit 未跟）。
3. iOS 日志对照：`mix materialize lineAtoms=0 marks=1` + `hashtag form n=1` 段上数十次 `atom tap miss`——命中注册表只有原子面，标记/标签/脚注面不在表内，点按落空。Web 判据同构：面身份表缺标记型。
4. 本机 WebKit 真触摸复现（生产同基线 dist，构造同形混排两形态逐面 tap）：两形态均可进编辑（形态 A 落光标、形态 B 冒泡进源码），**原缺陷在本机 WebKit 未复现**——与审计根因①②的 iOS Safari 触摸投递差异一致；构造数据与真路径差异：夹具直种 IDB（非真斜杠逐项插入），面形态/命中链与生产同构。根治不押原生投递：判据单源化到 pointerup 手势内 + 面面板显式入口，与 iOS 单识别器显式分流对齐。

## 修复机制（单源，不逐型另造）

- **面命中判据单源**（`editor/js/apply.js` `faceOf/faceKind`）：认 DOM 身份与型——粗/斜/粗斜/删/高亮/行内代码/下划线/标签/链接/脚注/wiki/公式面 + 预览态原子面（`data-moment-atom`）；编辑面 typed 原子仍归既有 atom 面板（`data-mn-atom` JSON 身份）；mdsrc 源码态/codeBlock/音乐胶囊/checkbox/斜杠面板不入面路。触发主路 pointerup 手势内（位移≤10px、时长≤600ms、选区折叠），click 兜底同坐标去重；面 click 捕获 stopPropagation，不再冒泡进源码/导航。
- **面板复用**：与引用/提示子编辑浮层同 DOM 类/几何钳视口/提交取消语义（保存钮/Enter/失焦提交，取消钮/Esc 取消，标题认型经 `__mnAtomLabels` 同源注入、标记型复用 slash.* 键）。
- **回写双路**：预览面新 op `markEdit`（dispatch.rs）按型+同型序位+旧文三重身份定位源码跨度，core `replace_inline_face`（mark_grammar.rs）单源只换内文、定界符/原子头/变体/url 全保，脚注引用与定义同步换标，定位不到不落盘记 Diag；编辑面改面文本后派 input 同步（标记元素保形、读回折字面，空文删面）。
- **面外文本**：预览普通文本 pointerup 手势内发 `mdEnter` op 进源码（与 `enter_md_source` 同单点语义、幂等，落点源码末尾既有口径）；编辑面普通文本 tapLand 增显式落焦兜底（原生未落本段时手势内 `__mnFocus(bid, off)`，与 iOS handleEditTap 同口径）。
- Diag：`inline face edit open/save/cancelled/unchanged kind=… occ=… preview=…`、`inline face edit {bid} kind=…` / `miss`、`md preview pointerup enter`、`tap land explicit focus`。

## 口径对账

- 块级 MD 骨架单击进源码双态不开面板（2026-12-13 定性）维持：本裁定只覆盖行内原子/标记面；预览普通文本/块级子型（标题/引用/callout/列表/表格/代码块预览）仍冒泡/pointerup 进源码。表格维持块级。
- 无文型原子（divider/image/gallery）维持整选退格整删，无面板（无文可编）。
- 链接面板只改显示文、url 全保；脚注面板改标签、引用与定义同步；wiki 改标签保目标。标签改出文法即自然退化普通文本（涂装派生口径）。
- iOS 对照建议（本线只做 Web）：iOS 命中注册表同扩标记/标签/脚注面开 atomEditPanel 同形面板，判据与 Web faceOf 型集对齐；预览面 link 字符 return 死区一并收口。线 E 执行。

## 验证

- core 单测 `replace_inline_face_marks/atoms`：标记/标签/脚注/链接/代码/公式/原子/wiki 回写保定界、旧文对不上/序位越界不改写（负对照）、同文同型序位不串、空文删面。
- 探针 `tests/probe_web_inline_click.mjs`（WebKit iPhone UA 真触摸 tap 坐标命中）：两形态逐面矩阵（普通文本落光标/进源码，粗/高亮/标签/脚注/引用/公式/斜/删/代码/链接/提示/代码原子/标题/待办开面板）+ 预览粗体保存回写 + 标签取消不改 + 编辑面高亮保存回写。截图 `~/workspace/your_files/web-inline-click/`。
- 结果见分支提交说明与线汇报（构建/探针/静态门禁实测数）。

## 未闭项

- 真机终判未报：iOS Safari 真触摸下面板开/保存/键盘、原箭头三处是否销账，待部署后用户真机判读（本线不部署）。
- 嵌套标记面板保存压平内层标记（如高亮内粗体改高亮文丢粗）；链接 url 不在面板内改（只改显示文）；下划线预览面（`<u>` 源码形）无源码跨度回写、markEdit miss 记 Diag 不落盘。
- 行首斜杠混排（审计 §6）不在本线范围，另线复现定因。

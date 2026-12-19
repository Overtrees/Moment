# 行内原子二期短代码 iOS 路（2026-12-10）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

基于 core 支 `feat/inline-code-atom-core`
`7d610d66`，分支 `feat/inline-code-atom-ios`
（独立 worktree `~/workspace/Moment-codeatom-ios`），
不合 main；卡块冻结未动。单行、无语言。

## 落地（feature 提交 fdde5fba，8 文件）

- `isInlineAtom` 三型（quote/callout/codeBlock，
  与 core `INLINE_ATOM_TYPES` 同集）：代码臂内容
  门——单行才升格真面，多行嵌段 codeBlock 维持
  不透明占位显纯文本保真（不丢字、不冒充短代码
  面）；空内文升格（面可见可点删改，空只来自导
  入）。一格占位坐标账/点按子编辑/复制展开/
  PDF 面全经既有通用单点自动承接，零新机制。
- `InlineAtomFace` 代码臂：等宽 13（导出
  `--font-code` 同值）、代码面底 `mdFaceCodeBgUI`
  + 0.5 边、圆角 `mdFaceInlineRadius`、无领标/
  无语言 chip；内文字面量直绘不解标记；长 token
  字符折行、面宽封顶 320 不裁字。
- 斜杠分流：`codeBlock` 与 quote/callout 同门
  （段内有他文/部分选区落原子，空段/整段选区回
  块级围栏 forge）；内容门——选区展开文含换行
  （多行）不升格、回围栏 forge，否决记 Diag
  `EDIT atom insert veto codeBlock multiline`；
  无选区种子恒字面 `code`（core 规格 seed 为空、
  公式种子 x 同式，点按子编辑改）。
- 子编辑：标题认 `slash.code_block`、正文等宽
  13；输入/提交双面换行折空格守单行门（提交归
  一记 Diag `EDIT atom edit code newline-fold`），
  草稿清空整删同既有语义。
- HTML：`mn-atom mn-atom-inline mn-atom-code`
  + `data-moment-atom="codeBlock"` + 内包
  `<code>` 字面转义直出（不递归标记/标签涂装，
  与 core inline_html 同构）；CSS `.mn-atom-code`
  代码底/等宽 `--font-code`/pre-wrap，内层 code
  去底去距防双涂。
- 锁改判：RD253-57 由「代码不入白名单」两型负
  对照改判三型 + 内容门 + 等宽 13 + mn-atom-code
  （血统注记入锁注释）；负对照保留标题/表格不
  入、多行不升格、未知原子不透明保真。

## 验证（分层，不冒充）

- 定向锁：`verify_ios_select.sh 253` SELECT
  PASS（含 RD253-57 改判）。全量 verify_ios 本
  路未跑完（240s 超时止于 [116]，合流合批口径）。
- Actions 严格 27 模拟器：run 48510450960
  success（xcode-27 runner，实测 Xcode 27.2 /
  SDK 27.2，iPhone 18 Pro）；构建步 success
  （Swift 全量编译含 harness 场景）；code-atom
  场景截图实看：短代码面等宽同行混排、基线与
  正文齐、quote/callout 对照面不变、长代码面
  内字符折行不裁字。截图
  `~/workspace/your_files/moment-code-atom-ios-sim27.png`。
- 验证提交 53e40b53（严格27 workflow + sim
  harness + code-atom 场景，取自 verify27 线）
  仅供出图，合流摘除、只取 feature 提交。
- 未验登记：斜杠真触摸插入/子编辑点按/光标跨
  格/组字邻接/真机终判未取得（非交互模拟器不
  冒充）；Web 面不在本路。旧端覆盖前提同一期
  （≥0.9.133-fix 不透明占位保真）。

## 数据四维

- 实时：呈现/插入均既有事件面，无新缓存（面栅
  格缓存键含型/正文/字号/外观，既有单点）。
- 准确：代码内文全程字面量（面/HTML/子编辑不
  解标记），单行门三面同判（判定/斜杠/子编辑）。
- 完整：多行/未知 typed 保真降级不丢字；原子
  id/type/正文往返走既有 _atom 单点。
- 可靠：内容门否决与换行归一均 Diag 记决策行；
  空/多行坏形不拒读。

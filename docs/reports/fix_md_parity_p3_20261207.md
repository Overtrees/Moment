# MD 预览 P3 四项边界根治（2026-12-07）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-07）
> 结论状态：现行
>
> 适用端：Rust core（双端共源）× Web × iOS 原生。前序：`fix_md_parity_p1p2_20261207.md`（P1-1/P1-2/P2-3/P2-4）。

## 一、背景与裁定

P1/P2 四项落地后，排查报告 §P3 余四项「已知边界」原拟登记不改。用户
2026-12-07 裁定：**按行为规范处理、不留尾巴**。四项均为解析层口径问题，
改点集中在 `crates/core`（双端共源），Web/原生只在渲染侧各接一行。

| 项 | 现象 | 旧口径来源 |
|---|---|---|
| P3-1 | 行末 `\` 留在正文 | 转义分支只认「`\` + ASCII 标点」，行末落普通字符 |
| P3-2 | `$5 和 $6` 被当行内公式 | 启发式「内容含数字即认」 |
| P3-3 | Callout 默认标题恒中文 | 沿 `editor.md.js CALLOUT_TITLE` 硬编码 15 条 |
| P3-4 | `a == b == c` 误高亮 | `==` 无 flanking 约束，首对定界符直接吃 ` b ` |

## 二、四项改动

### P3-1 行末反斜杠 = 硬换行

`parse_inline_chars_raw` 在转义分支前新增行末判定：`\` 紧跟行尾
（`\n` / `\r\n` / 串尾）时产出 `InlineSeg::Break`、不落字面。
CommonMark 与 marked 同规（`breaks:true` 下 `\` 行末即 `<br>`）。
行中 `\` + 标点的转义行为逐字不变（回归对照在测）。

### P3-2 数字条收紧（三处同规）

`looks_like_math_expression` 的「含数字即认」改为**紧凑数字形态**：
含 ASCII 数字时须**既无空白也无 CJK 文字**。`$3.14$`、`$1,000$`、
`$2x$` 仍认；价格句 `$5 和 $6` 的候选内容 `5 和 `（含空格与汉字）
出局、整句回落字面。

同规三处同步（谓词文档明令「改本函数必须三处同步」）：

| 位置 | 改动 |
|---|---|
| `crates/core/src/mathml.rs` | 新增 `has_cjk`，数字条前置判断 |
| `apps/web/src/list.rs` | 新增 `is_cjk_char`，同序同判 |
| `apps/ios/app/MomentHomeDerive.swift` | 新增 `stripIsCJK`，同序同判 |

原测试 `split_price_with_two_dollars_is_math_by_spec`（明确断言旧口径）
改判为 `split_price_with_two_dollars_plain`，并补 `$3.14$` 正对照。

### P3-3 Callout 标题入语言包

`callout_style_title` 的 15 条中文标题改为 **i18n 键** `md.callout.<type>`
（note/info/todo/abstract/quote/tip/success/example/question/warning/
important/failure/bug/caution/danger）。

- 键语义：`title` 字段 = 「i18n 键或用户自定义标题原文」。自定义标题与
  未知类型（`[!FOO]` 回退 rawType，C-21）都不带 `md.callout.` 前缀，
  渲染端按前缀判定是否查表，不会误查用户文本。
- 消费点四处：Web `blocks.rs`（`aside`/`details` 共用一处局部量）、
  iOS `MdCalloutView` 调用点、iOS 导出 HTML `calloutHTML`、core 分类层
  `MdKind::Callout.title`（供编辑器读取，语义同）。
- 五语各补 15 键（591 → 606）。同值豁免 10 对登记入
  `scripts/i18n_7c_exemptions.txt`（zh-TW 繁简同形 7 对、ja-JP 日汉同形
  3 对），`verify_ios.sh [9]` 棘轮断言随之对齐。
- 编辑器侧（`editor/render.rs` / `MomentLibraryTypes.calloutTitle`）本就走
  5 变体 `callout.*` 语言包、无硬编码，未动；预览侧细分 15 类与编辑器
  5 变体并存是既有分层（编辑模型只存 5 变体，无法显示细分题头）。

### P3-4 `==` 高亮 flanking

新增两条约束（`eq_open_ok` / `eq_close_tight`）：

1. **内容紧贴**：开定界符后紧跟空白或行尾不成高亮，闭定界符前是空白
   也不收口（通行 mark 扩展 / Obsidian 口径）。`a == b == c` 因此整句
   字面。
2. **比较运算保护**：`==` 两侧都是 ASCII 操作数（标识符/数字/右括号）
   时判二元比较符，即使紧贴也不作定界符（`1==2==3`、`x==y`）。

`~~` 无双义（无语言以 `~~` 作二元比较），不加此约束，行为零变化。

## 三、验证

### 3.1 单测

`cargo test --workspace`：26 组 test result 全 ok、exit 0（core lib 87
含新增 `p3_trailing_backslash_and_eq_comparison`）。

### 3.2 Web 渲染面实证（本机 headless）

新增临时探针（不入库，实跑后撤）对 `dist` 实测六项：

| 断言 | 实测 |
|---|---|
| Callout 标题（zh-CN） | `笔记` |
| Callout 标题（切 en-US） | `Note` |
| 价格段 `.math-inline` 数 | 0，文本 `价格 $5 和 $6 元` 原样 |
| `a == b == c` 段 `.moment-highlight` 数 | 0 |
| 正对照 `==重点==` | 1 个 `.moment-highlight`，文本 `重点` |
| 行末 `\` | 字面 0 个、`innerText` 为两行 |

### 3.3 三个既有 Web 探针（本机实跑）

本机缺构建机环境，按等价方式补齐后实跑：chromium 版本对齐用软链
（`chromium_headless_shell-1255` → `-1248`）、`wasm-opt` 用 npm 包
（binaryen 132，`WASM_OPT` 显式传入；构建机钉版 133 不变）。

| 探针 | 结果 |
|---|---|
| `probe_md_bistate.mjs` | **ALL PASS**（28 项，含 `acts` 含 `formula`/`mathBlock`） |
| `probe_md_todo_toggle.mjs` | **ALL PASS**（3 项） |
| `probe_slash_anchor.mjs` | 38 绿 / 6 红，红集 = K5a、K5b×1、K5d×2、K5e×2 |

K5 族 6 红与 `probe_drift_rootfix_20261206.md` §103 记载的「补门版 4 跑
恒 6 红、为本 dist 既有红（原版在场、非补门引入）」逐项一致，与本轮
改动无交集（选区块删除、尾随段 `materialize_trails`、Ctrl+A 单块语义）。
该报告已定级「请主线另行定级」，本线不代改。

### 3.4 门禁

| 门 | 结果 |
|---|---|
| `cargo test --workspace` | 全绿（26 组） |
| `scripts/verify_rustweb.sh` | 见 §五复跑账 |
| `verify_ios.sh` | 见 §五复跑账 |
| `python3 scripts/i18n_deep_check.py` | 全绿（606 键零僵尸、同值 117 对全登记） |

i18n 深检配套：新增 D8「前缀族认领」规则——键字面量不进源码（前缀查表），
按锚点串 `"md.callout."` 在位认领全族并打一条 log，与 D2/D7 同守卫。
（脚本头注释明令「新增动态形态时须同步扩展本节解析」，本次即按此落。）

## 四、未验证

真机行为（无模拟器）留装机自检：

1. Callout 卡片题头随系统语言切换（英/日/韩各一眼）；
2. 正文行末 `\` 后确实换行、无残留字符；
3. 含价格句的备忘在预览态无半个公式；
4. `a == b == c` 类文本在预览态无高亮底色。

## 五、复跑账

| 门 | 结果 |
|---|---|
| `cargo test --workspace` | 26 组全绿（exit 0） |
| `bash scripts/verify_rustweb.sh` | **VERIFY RUSTWEB ALL PASS**（exit 0） |
| `bash verify_ios.sh` | **ALL PASS**、`✗` 计数 0（exit 0；产物语言包一项随 0.9.127 重出包转绿） |
| `python3 scripts/i18n_deep_check.py` | 606 键零僵尸；同值 117 对全登记 |
| 出包 | 0.9.127 / build 155，15,349,114 B，md5 `bb05064d4692a414259f96775050cb9c` |

P1/P2 那轮遗留的「产物面两项红」随本次重出包一并消失（包内语言包 606 键
与 Web 源逐值一致）。

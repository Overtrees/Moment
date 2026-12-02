# 斜杠菜单新加入项渲染全面排查与根治（fix_slash_menu_new_items）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 触发：用户 2026-11-30 15:01 报「/」斜杠菜单新加入的几项存在渲染问题、以行内公式为典型例，授权不行就重构；15:03 追加同面规格：标题 1/2/3 三项图标按标题层级梯度尺寸（H1 最大、H2 次之、H3 最小）。
- 基线：worktree `Moment-slash-menu`、分支 `fix/slash-menu-new-items`，基线 main `5bda6c6`（0.9.83 尖）。不推送、不出包，随下一组版（0.9.85）。
- 沿革注：排查期间一张菜单截图的面板顶部首行半露形态，经用户澄清为其自行滚动菜单后的静止状态、非缺陷，未立项；同截图的图标槽裁切说法同为转述误读，代码层核查（槽 24×24、字形字号封顶 24、居中呈现）亦无裁切证据，一并销账。

## 一、新项盘点（proven）

| 面 | 条目数 | 出处 |
|---|---|---|
| 原版斜杠命令 | 22 | 原版存档 `src/app/editor/commands.js` 直读，无任何公式项 |
| Web `SLASH_CMDS` | 22 | `rust/apps/web/src/editor/render.rs:26`，与原版逐项同集、零新项 |
| 原生 `SlashCmds.all` | 24 | `rust/apps/ios/app/MomentEditorModel.swift`，= Web 22 + 2 新项 |

**新项全集 = {行内公式 `mathInline`、公式块 `mathBlock`}，均原生独有**，于 0.9.46 commit `65fac086` 加入，源码注释自标「原生增强，原版无」。Web 无公式菜单项（Web 用户手打 `$…$` / `$$…$$`，走同一 core 解析面，见第三节健康面）。

## 二、逐项缺陷表

| 项 | 缺陷 | 定界 | 级别 |
|---|---|---|---|
| 公式块 mathBlock | **D1：插入产出自带空行、自产自撕**。插入产出恰 `$$\n\n$$`（围栏间一空行待填），而 core 块解析无 `$$` 围栏分支、段落收集遇空行即断段 → 解析成两段字面 `$$` 段落，失焦后呈现两行裸 `$$`、永不渲染。围栏内含任一空行的多行公式同病（如 `$$\na+b\n\nc+d\n$$` 撕成两段字面段） | core 探针实跑：修复前 `$$\n\n$$` → `Para[T("$$")]` × 2；无空行形 `$$\nx^2+y^2=z^2\n$$` → `MdBlock::Math` 正常 | proven |
| 行内公式 mathInline | **D2：无选区占位永不渲染**。无选区插入占位 `$文字$`，纯 CJK 内容过不了 core 内容启发式 `looks_like_math_expression`（无 `\命令`/数字/运算符/希腊字母、非单 ASCII 字母）→ `has_math_syntax=false` → `md_classify=None` → 该块永不转 MD 预览，插入后失焦仍是字面 `$文字$`，视觉上如无操作。对照同族高亮项占位 `==文字==` → classify Rich + Highlight 段正常渲染——同族两项占位命运不对称 | core 探针实跑：`$文字$` → classify None；`==文字==` → Rich | proven |
| 两项共用 | 编辑态无公式面反馈：`==` 高亮字面在编辑态有底色 tint（`applyHighlightTint`），`$…$` 无对应反馈，编辑中公式区与普通文本无别 | 全仓 grep 无 math tint 类实现 | proven（观察项，见第五节登记） |

### 健康面（proven，勿误修）

手打/选区包裹的良构公式全管线（classify → parse → `render_mathml`）正常：`质能方程 $E=mc^2$ 很有名`、`$x$`、`$\frac{1}{2}$`、同段双式、段中 `$$a+b$$` 混排、未闭合 `$x^2` 降级字面、`\$` 转义不成式、`$$\n$$`（空内容无空行）成 Math 块；`render_mathml("")`/`"\n\n"` 返 Ok 空 MathML 不报错。「价格 $5 和 $10 元」被配成公式段与 core 既有测试同口径、属原版规格（防误判边界），非缺陷。

### 边界登记（模型边界，不修）

1. 选区包裹纯文字（如选中中文词）不过内容启发式 → 保持字面。与键入公式同一规格门控（原版 `hasMathSyntax` 同口径）；为占位放宽门控会破坏防货币误判规格与双端一致性，故 D2 只改占位串本身、不动门控。
2. 非段落块（标题/引用/待办/列表项）内插入的 `$…$` 永不渲染——插入面 `inlineActs` 无块型限制、但只有 paragraph 有 MD 预览路径，与高亮 `==` 同模型边界，非公式独有。
3. `**$x$**` 中粗体标记被 `split_math` 先行切分切断、成字面 `**`（跨公式段标记不配对）——探针实测形态如此，是否与原版管线同序未核，记 inferred 边界。

## 三、公式定因：实现缺陷，非模型缺陷

公式链路三层（双端同构）：

- **插入层**（原生 `MomentEditorModel.swift`）：mathInline 在 `applyInlineSlash`——字面 `$` 文本包裹（与高亮 `==` 同族，不入 runs 标记模型）；mathBlock——`$$` 围栏三行夹既有 runs、转 paragraph 块。
- **解析层**（core 共用，双端同源）：`rust/crates/core/src/mathml.rs`（`split_math` 字符级切分 + 内容启发式 + TeX 子集 → MathML）+ `md.rs`（`md_classify` 经 `has_math_syntax` 归 Rich；`parse_inlines` 先 `split_math` 切公式段再解析文本段；独占段单 display Math 段 → `MdBlock::Math`）。
- **呈现层**：原生段落失焦 → `MdPreviewView` → 行内公式经 `mathTex` run → `MathImageStore`（WKWebView 快照成图）→ `MdTextGroupView` 只读文本承载；块级公式走 `MdMathView`。Web 对称：`BlockView`/`MdPreview` + MathML 直出 HTML。

**模型判定**：不需要行内段模型重构。`InlineSeg::Math` 在 MD 解析树本是一等原子段；编辑器富文本 runs 不载它，是全部 MD 段落（高亮 `==`、粗体、链接皆然）的统一「字面文本 + 失焦重解析」模型，非公式独有特判硬撑。D1/D2 均为单点实现缺陷——解析缺一个围栏分支、占位串选错——按红线单点根治，用户「不行就重构」的授权条件不成立。

历史断环已修、不再办：行内公式图 ready 后在 SwiftUI Text 中空白（0.9.44 J1 批换 `MdTextGroupView` 承载，见 `docs/reports/deepdive_inline_math.md`）；`mdKind`/`mdBlocks` 缓存陈旧（`invalidateMdCache` 单点根治，见 `docs/reports/fix_md_cache_stale.md`）。现行代码均在位。

## 四、修法

### D1（core 单点，双端同受益）— `rust/crates/core/src/md.rs`

`parse_md_blocks` 块起始处、代码围栏分支旁新增 `$$` 围栏原子分支（与代码围栏同层）：行 `trim()=="$$"` 时向前找 `trim()=="$$"` 闭合行；**仅当**整段围栏文本经 `split_math` 恰产出单个 display Math 段时，emit `MdBlock::Math`（tex 取 `split_math` 产出原样、保既有 `"\n…\n"` 形态）并推进至闭合行之后；未闭合或不合单段条件 → 完全回退现行段落路径、零行为漂移。引用/Callout 内层经递归解析自动受益。`md_classify` 与 `md_is_block_preview` 对相关形态前后同值，不动。mathBlock 插入形态不改：D1 后空块直达 Math 块，空 tex 渲为空公式块（`MdMathView` 默认高 28、可点回源码续编）。

落盘往返：持久化的是节点 JSON（字面文本），解析纯读侧——存量已撕数据无落盘损坏，重开经新解析即正确成块，无迁移。

### D2（原生单点）— `MomentEditorModel.swift` `applyInlineSlash`

无选区占位 `$文字$` → `$x$`（单 ASCII 字母恒过内容启发式、插入即渲染），`pendingCaretOffset` 由 `at+4` 改 `at+3`（占位全长 3，与高亮占位「光标落占位其后」口径一致）。有选区分支不动；Web 无此项、不涉。注释已记明改判理由（门控规格不动、只换占位串）。

## 五、登记不办

编辑态 `$…$` 无 tint 反馈（第二节观察项）：实现需 Swift 侧 `$` 扫描或新增 FFI 切分面，前者与 core `split_math` 双轨易漂、后者是独立批次面；本批不动，留账待组版线评估。

## 六、标题 1/2/3 图标梯度（用户 15:03 规格，单列）

### 定界（proven）

- 原生：三项共用同一 SF Symbol `Icons.textformatSize`（`"textformat.size"`），`slashRow` 全行统一字号 `min(f20, 24)` + 固定槽 24×24 → 三者同尺寸，与层级无关。
- Web：`rust/apps/web/src/icons.rs` 三条 SVG 路径与原版 `src/utils/svg.js` 逐字同，但 H1/H2 的 H 主体同尺寸（仅下划线长短异）、H3 仅内缩一档——非单调梯度，属同问题弱形态，同批同口径处理。
- 消费面普查：三图标名在 Web 仅斜杠面板经 `SLASH_CMDS.icon` 消费；原生三行仅 `slashRow` 消费。改形不外溢。

### 修法（尺寸由标题层级文字度量单一派生，消费方零写死数）

- **原生**：① `Marks` 抽梯度单点 `headingPointSize(level:)` = 28/23/20（level≥4 回 17），`baseFont` 非双栏支改委托之、逐值不变（编辑器标题字号与图标映射从此同源一份数字）；② `SlashCmd` 加计算属性 `iconScale`：标题三项 = `headingPointSize(level)/28`、其余恒 1（派生落在命令表数据单点）；③ `slashRow` 字号改 `min(f20, 24) * cmd.iconScale`。标准档实效 **24 / 19.7 / 17.1**（梯度比 1 / 0.82 / 0.71，相邻差 ≥ 2.5pt），三档肉眼可辨。`MomentIcons.swift` 章程明载只收符号名、呈现参数不入该文件——尺寸派生不放图标集，放梯度单点与命令表，合章程。
- **Web**：三路径绕 viewBox 中心 (12,12) 按同一梯度比缩放重算坐标：`heading` 为梯度顶、原路径逐字不动（锚点）；`heading2` ×23/28、`heading3` ×20/28（自梯度顶字形派生，非旧内缩形）。字形包围盒 14 / 11.5 / 10（宽高同值），单调递减。

## 七、断言账

| 锁 | 位置 | 内容 |
|---|---|---|
| core `math_fence_blank_lines` | `md.rs` 单测 | 空行围栏成块、含空行多行公式成块、围栏后紧随文字、无空行既有形态 tex 逐值不变、未闭合回退与修复前逐字一致（负对照）、段内另有公式外内容不接管（负对照）、段中 display 混排不被吞、文档流中段守恒 |
| core `slash_math_placeholder_contract` | `md.rs` 单测 | `$x$` 过门控成 Rich、纯 CJK 占位保持 None（规格边界双向锁）、选区包裹真公式/纯文本同门控、门控与原版逐项同规（`$jdjdjdj$`/`$abc$` 为 None、`$a-b$`/`$3$` 为 Rich）、display 不经门控成 Math 块 |
| core `render_ampersand_escaped` | `mathml.rs` 单测 | `&` 渲染恰为 `<mo>&amp;</mo>`（不裸出、不双重转义），防未来真泄漏 |
| verify_ios [166] SL166-1 | `verify_ios.sh` | 占位 = `$x$` + 光标 `at+3` + 旧 CJK 占位零残留（负对照） |
| verify_ios [166] SL166-2 | `verify_ios.sh` | 梯度单点在位且 baseFont 委托之；iconScale 三档由源码抽梯度值实算——互不相等、单调递减、相邻步差 ≥ 0.10（行标准字号计 ≥ 2pt）；slashRow 乘值接线 + 旧无缩放形态在 slashRow 段内零残留（负对照）；三标题图标名仍同指单字形源（负对照） |
| verify_rustweb §45 | `verify_rustweb.sh` | 解析三路径逐命令走点算包围盒：宽高双维单调递减、比值合 23/28 与 20/28（±0.02）；H1 原形逐字锚定（负对照） |

组号沿革：本线自编 [164] SL164 / §45；0.9.84 已发占用 [164] BG164、[165] LA165，故 iOS 组改判 **[166] SL166**；§45 与 main 现行 §44 不撞、保留。组版（0.9.85）合流时 verify_ios 汇总行组表须把 [166] 续在 [165] 之后。

## 八、15:23 真机一手证据三形态定界（0.9.84，背景图备忘内键入公式测试串）

用户在 0.9.84 真机以测试串复现并截图，三形态逐项对账如下。结论先行：**三形态均非新缺陷、与 D1/D2 不同根**——①③ 落在与原版逐字同规的门控/降级规格内，② 不存在转义泄漏层；本线真缺陷只在菜单插入的默认产出（D1/D2，已修）。

| 形态 | 定界 | 级别 |
|---|---|---|
| ① `$jdjdjdj$` 粗体原文、`$` 外露未渲染 | 内容门控规格：`jdjdjdj` 为纯字母连打，不含命令/数字/运算符/希腊字母。core `looks_like_math_expression` 与原版 `editor.md.js` 同名函数**逐项同规**（单 ASCII 字母 ∨ 含 `\[A-Za-z]`/数字/`=+*/^_{}<>`/希腊字母），原版对此串同样不认——防词形/货币误判的设计，非移植走样、非回归。截图中粗大字形另提示该行可能位于标题块（非段落块本无公式预览路径，第二节边界 2），两路均归字面 | proven（core 探针 + 原版源码直读对账） |
| ② 公式已渲染，但 `&` 呈 `&;`/`&:` 样碎片 | **无转义泄漏**：(a) core `render_mathml` 对 `&` 恰输出 `<mo>&amp;</mo>`（探针实跑 + `escape.rs` 单点）；(b) 原生两嵌入面（`MathImageStore.html`、`MdMathView.html`）与 Web 预览面均为 MathML **逐字直通**（Swift 字符串插值 / `dangerous_inner_html`），全管线无任何编码-解码变换层能把纯 `&` 变出 `;`/`:`。碎片即键入字符本身：display 公式不经内容门控（探针：`$$&:&:&$$` 直成 Math 块，原版 `preprocessMath` display 支同形无门控），用户测试串中的 `;`、`:` 与 `&` 被逐字排版，`&;` 为相邻 `<mo>` 的紧凑字距观感 | 管线无泄漏 = proven；「键入串含 `;`/`:`」为 inferred（键位不可复原，但不存在其他能产生该字形的路径） |
| ③ 白卡内 `:$&:&:&:&` 原文外露 | 未闭合定界的设计降级：该串只有一个 `$`、无闭合符，core 与原版（行内正则须成对）同规保持字面（探针：split 全文为纯文本段、classify None）。白卡为背景图备忘中块的容器呈现，与公式链无关 | proven |

留待用户裁的一项（不在本批擅自变更）：若希望 `$abc$`、`$jdjdjdj$` 类纯字母词形也渲染为公式，须放宽内容门控——那是与原版分叉的规格变更，且会同步放开词形文本误判面（原版刻意不认），需用户一词裁定后另批处理。

## 九、验证结果（本机编译级；类型级/冒烟留组版构建段）

- `cargo +1.99.0 test --workspace`：**296 passed / 0 failed**（含新增 `math_fence_blank_lines`、`slash_math_placeholder_contract`、`render_ampersand_escaped`）。
- `verify_ios.sh`（本机全量）：新增 **[166] SL166-1/SL166-2 均 ✓**；全脚本仅 6 红，全为产物缺失环境红（ipa 不存在、Assets.car/开屏产物/产物语言包缺失、SG49-4 无样本）——本 worktree 未构建产物所致、与基线同集，源码级零新红。
- `verify_rustweb.sh`：新增 **§45 ✓**；14 红全为 dist 缺失环境红（新 worktree 无构建产物），源码节全过。
- Swift 改动面（`MomentEditorModel/MomentEditorView/MomentMarks.swift`）以本机 Swift 6.4.2 + iPhoneOS 27.2 SDK `swiftc -parse` 零诊断；类型级全量构建与 tree 冒烟留 0.9.85 组版段。

## 十、装机目检格（随 0.9.85 装机）

- [ ] 斜杠选「行内公式」→ 插入 `$x$` → 失焦即渲染为公式图；点回该段可编辑字面；重开备忘仍渲染。
- [ ] 斜杠选「公式块」→ 空块失焦呈现为空公式块（非两行裸 `$$`）；填入多行公式（含空行）失焦成完整公式块；点回可续编；重开仍渲染。
- [ ] 标题 1/2/3 三行图标梯度可辨（H1 最大、H2 次之、H3 最小），槽内完整不裁。
- [ ] 三形态复合格（15:23 同串复现）：手打 `$jdjdjdj$` 保持字面为**规格判读**（门控与原版同规、非缺陷）；display 公式 `$$&; &: &$$` 排版中 `&` 呈 & 字形、无 `amp` 残字、无源码外露；` :$&:&:&:&` 未闭合保持字面为降级规格判读，补上闭合 `$` 后应成式渲染。

# 公式渲染机制整替：WKWebView 快照链退役 → JavaScriptCore 出 SVG + 原生栅格化

- 立项：用户 2026-12-01 08:43 裁定（WKWebView 快照链整类退役、改 JSC 出 SVG + 原生栅格化），08:44 终令「根治，不接受再做返工」+ 前置门「改之前确认清楚是否会影响其他消费方」，08:46 阶段门令（六门逐门过、顺序不可跳）。
- 分支：`refactor/math-jsc-svg`（worktree ~/workspace/Moment-math-jsc），基线 main 88eb7fdc（0.9.91）。不出包、不推送。
- 本报告按门推进、逐门即时落账（红线⑥）。**当前进度：门一已过；门二已落账并触发停报条件（见 §0.4 与 §0.5 末），待主线/用户确认后才进门三。**

---

## 门一 · 通读账（公式全链完整源码）

通读范围 = 与公式成像相关的全部文件。逐文件职责/关键机制：

| 文件 | 职责与关键机制（一句话） |
|---|---|
| `rust/crates/core/src/mathml.rs`（约 3200 行） | core 自研 TeX 子集 → MathML 发射器：字符级切分 `split_math`（门控/防误判）+ 词法/递归下降解析 + MathML 发射；纯 std、无外部资产；`render_mathml(tex, display) -> Result<String, MathError>`，硬错误整式失败、未知命令式内红字续渲；38 个单元测试。 |
| `rust/crates/core/src/lib.rs` | FFI 导出面：`render_mathml` 等经 UniFFI 暴露（bindings 生成 `renderMathml(tex:display:)`）。 |
| `rust/apps/ios/bindings/moment_ffi.swift` | UniFFI 生成绑定，Swift 侧 `renderMathml(tex: String, display: Bool) -> String`（失败回空串）。 |
| `rust/apps/ios/app/MomentMdViews.swift`（2264 行） | 原生公式成像全链所在：MdRender（解析树→runs，Math 段产 `mathTex` run / display 段分流）、MdTextGroupView（只读 UITextView 承载 + Coordinator 直订 store 失效 + swap 单点）、MdDisplayRegistry（活承载附件数注册表，display 判读源）、MdSegsView（分段：文本组/图/display 公式块；MD build 记行）、MdBlockView（块分发，含 Table 单元格两处 MdTextGroupView + mathRebuild、顶层 Math 块）、**MathImageStore**（行内成像：FFI MathML → 托管 WKWebView → JS 量测 → 三面级联快照 → 双口径验墨 → ready 唯一写入；串行单 webview、6s 看门狗、缓存键 (字号×2, 明暗， tex)、内存缓存无持久化）、**MathCaptureProbe**（探针：生产格 + 三承载×三面因子格 + ASCII 墨图）、**MdMathView/MathWebView**（块级：可见 WKWebView 直渲 MathML + scrollHeight 高度回读，无快照）、MdPreviewView（预览面组装）。 |
| `rust/apps/ios/app/MomentMarks.swift` | 行内公式贴附消费点：`mathTex` run → MathImageStore.entry 三态（ready→NSTextAttachment，bounds y=-descent；failed→红色原码 mono 0.85；pending→原码占位 mono 正文色）；编辑面 runs 无 mathTex 键。 |
| `rust/apps/ios/app/MomentEditorModel.swift` | 判读面：`mdMathSurfaceState`（行内走 store peek 无副作用读态、块级记 display）、`mdDisplaySurfaceState`（MdDisplayRegistry attach 合计）、`mdCollectMath(Pairs)`（解析树 Math 段收集）；`beginMdEdit` 等编辑迁移记行。 |
| `rust/apps/ios/app/MomentEditorView.swift` | `editor.blockRow` 注册面 state 字典：branch / math / display / video 四判读键的装配点。 |
| `rust/apps/ios/app/MomentSvgRaster.swift`（393 行） | SVG **图片文件**光栅化器（图片解码漏斗旁路）：内容嗅探分流 + 离屏（-4000）WKWebView 全幅快照 + scale 回填；**本身仍是 WebView 快照**，非原生 SVG 路径渲染器；仓内无任何原生 SVG 渲染件。消费点仅 MomentMediaDecode（图片漏斗）。 |
| `rust/apps/ios/app/MomentMediaDecode.swift` | 图片解码漏斗：SVG 字节 → SvgRasterizer 改道点（与公式链无耦合，边界证据）。 |
| `rust/apps/ios/app/MomentExport.swift` | 导出（MD/HTML/PDF）：mdRuns/htmlRuns 消费 MdRender.runs 的 text/样式键，**全文零 Math/MathImageStore/renderMathml 引用**（grep 实证）；公式在导出中以 tex 原文（run text）呈现，不嵌图。PdfMaker 的 WKWebView 是 HTML→PDF 通用路、与公式成像无关。 |
| `rust/apps/ios/app/MomentDelimClose.swift` | 定界符自动闭合：源码文本层，镜像 core `split_math` 切分口径 + `MemoItem.stripLooksLikeMath` 门控移植；只产/改源码 tex，不触成像。 |
| `rust/apps/ios/app/MomentOps.swift` / `MomentBridgeOps.swift` / `MomentBridgeScenarios.swift` | OpsStep.mathPreheat（「公式预热」）步名登记与场景禁用步引用——现无预热调用（store 懒加载），仅登记面。 |
| `rust/apps/ios/app/MomentDiagCoverage.swift` | 普查清单 `md` 模块条目：files=[MomentMdViews, MomentMarks]，anchors=[MATH inline queued/ready/failed/inkdiverge、MATH host、MATH probe、MD textgroup attach]，无 readout 键。 |
| `rust/apps/ios/app/MomentBridgeUITest.swift` | 场景两景：`math_render_roundtrip`（.math 夹具：$q$、混排 $E=mc^2$、块级 $$\n\frac{a}{b}\n$$、定界符闭合七格 $x+y$/$a+b$/$a$ 等；对照五态 + Done/回车/斜杠三路 + 重进格）与 `math_capture_probe`（生产格 + 因子格判读）。 |
| `rust/apps/ios/app/verify_ios.sh` | 公式相关断言组：[11] J1 批（MD 公式初代）、[166] SL166（斜杠公式占位/core 围栏）、[167] MG167（门控放宽三移植面）、[174] FC174（回车消失·焦点认领）、[176] MR176（判读面+看门狗，锁 MATH inline queued/ready/timeout、MD textgroup attach 字面）、[180] MD180（验证式收口+呈现失效下沉，锁 MATH inline blank、MD build、ready 唯一写入）、[181] DC181（普查锁，md 条目锚）、[183] MC183（捕获级联+探针，锁 inkdiverge/MATH probe 字面、承载 alpha 纪律）。 |
| `rust/apps/web/src/blocks.rs` | Web 公式路：同一 core `render_mathml` → `.math-inline` 包裹 MathML 入 DOM、浏览器引擎原生排版；失败回退红色原码——**Web 与 iOS 的排版规格同源（core MathML + 平台 MathML 引擎）**。 |
| `rust/apps/ios/app/MomentHome.swift` | 首页摘要剥除面 `stripLooksLikeMath`（core 门控谓词三移植之一）——只涉源码门控、不涉成像。 |

门一结论：全链已通读。成像链单点 = `MathImageStore`（行内）与 `MdMathView/MathWebView`（块级）；排版真源 = core MathML + WebKit MathML 引擎（见门二 §0）。

---

## 门二 · §0 排版器定案

### §0.1 现行排版器（proven，源码实证）

**现行既非 KaTeX、亦非 MathJax，仓内无任何 JS 排版资产。** 排版分两段：

1. **TeX → MathML**：Rust core 自研转换器（`crates/core/src/mathml.rs`，纯 std、零依赖零资产），iOS 经 FFI `renderMathml`、Web 经 `mathml_cached` 共用同一实现。
2. **MathML → 成像**：平台 MathML 排版引擎——iOS = WebKit（行内走隐藏/托管 WKWebView 排版后快照；块级走可见 WKWebView 直呈），Web = 浏览器引擎在 DOM 内直呈。

即：字形与度量由 **WebKit 的 MathML 布局 + 系统数学字体**决定；基线（descent）由 JS strut 量测（行内）/scrollHeight 回读（块级）取得。

### §0.2 裁定落点（分叉实证）

用户裁定「JSC 出 SVG」要求一个能在 JavaScriptCore 内把 tex 变成 SVG 的排版器：

- **KaTeX 不能出 SVG**（只出 HTML/MathML），且仓内从未用过 KaTeX——原任务书的 KaTeX 分叉前提不成立（proven：全仓 grep `katex|mathjax` 零命中，含资产与构建脚本）。
- 能在 JSC 内 tex → SVG 的生产级排版器只有 **MathJax（SVG 输出）**。故裁定的唯一落点 = **引入 MathJax**，且替换的不止快照面：MathJax 自带 TeX 解析与排版（其 TeX 字体路径字形），**core MathML 发射器与 WebKit MathML 布局同时退出成像链**（core 的 `split_math`/门控属源码切分面、不退役，见 §0.5）。
- MathJax SVG 输出为纯路径字形（glyph 以 `<defs>` 路径 + `<use>` 引用 + transform 组织，无外部字体依赖）——栅格化须原生实现该 SVG 子集（仓内现无原生 SVG 渲染件；MomentSvgRaster 是 WebView 快照器、按裁定口径不可复用为栅格面，仅其 scale 回填口径可鉴）。

### §0.3 分叉的后果（待确认项）

1. **排版全量变更**：字形（MathJax TeX 字体路径 vs 系统数学字体）、尺寸、基线全部随排版器变——存量笔记的公式呈现会整体换貌（非逐式微调）。基线改由 MathJax 度量直接给出（SVG `vertical-align`/viewBox），strut 量测退役。
2. **与 Web 分叉**：Web 维持 core MathML + 浏览器 MathML 排版，iOS 改 MathJax——双端公式不再同貌。此分叉是裁定的结构性后果，须主线知情（Web 是否同换不在本线范围、不擅自扩围）。
3. **未知命令行为差异**：core 口径 = 未知命令式内红字续渲、硬错误才整式失败；MathJax 默认对未知宏报错（可配 `renderActions`/自定义宏缓解但语义不同）——语料对照须含未知命令样本逐条入账。
4. **资产与体积**：MathJax 运行时（mathjax-full 精简打包，量级约 1MB 级 JS）须作为新资产入仓 + JSC 引导层——仓内此前零 JS 资产，引入方式（打包工具/资产落点/构建接线）在门三方案定。

### §0.4 语料对照（实测回填，2026-12-01）

**语料集（111 条，全量非抽样）**：core mathml.rs 38 测试的全部 render/split 输入 tex（85 条）+ iOS 场景夹具（q、E=mc^2、\frac{a}{b}、x+y、a+b、a、x）+ 用户实报/真机已知 tex（x66、jdjdjdj、w_85357）+ 探针集 22 条（常用构造与未知命令，故意置入、分开计账）。设备端备忘语料不在仓内、本地不可取——仓内集为可得全量，设备集如需扩充由主线经桥提取后补跑（同脚本可复跑，脚本存 /tmp/mathcorpus，入仓与否门三定）。

**两侧真跑**：core 侧以 moment-core 本体对 111 条逐条跑 `render_mathml`（inline/display 双模）；MathJax 侧以 mathjax-full 3.2.2（TeX 输入 AllPackages + SVG 输出 fontCache=local + liteAdaptor 无头文档）在 Node 真跑逐条 convert。成败对账（inline 口径）：

| 分区 | 条数 | 内容 |
|---|---|---|
| 两侧同渲 | 98 | 含全部常用构造（分数/根式/上下标/求和积分/矩阵/cases/希腊/黑板粗体/花体/underbrace/binom/lim 等探针全过） |
| 两侧同败 | 10 | core 硬错误集（括号不配平、缺参、环境不匹配、双上标等）——MathJax 侧以 merror SVG 呈现（`data-mjx-error` 可检出 → 产品可映射回 .failed 红码，行为等价点存在） |
| core 渲 / MathJax 败 | 2 | `&`、`a & b`（环境外裸 &）：core 宽容成字面符，MathJax 报 Misplaced &。**行为变更点**：$a & b$ 类输入新链将回退红码（缓解选项：入链前裸 & 转义，门三评估；此输入在真实笔记中属误写形态） |
| core 败 / MathJax 渲 | 1 | `\begin{align}…\end{align}`（探针）：core 不支持 align 环境（硬错误），MathJax 正常排版——新链能力增项、亦属行为变更（如实记账） |

未知命令（\foo、\unknowncmd）：两侧均不整式失败——core 式内红字续渲；MathJax 字面字形续渲（SVG 内含 red fill 10 处与 merror 同族着色）——语义近似等价，着色细节差异标 unknown（门三处理）。

**尺寸/基线对照**（MathJax @16px，1ex=8px 换算；WebKit 侧仅真机 Diag 三样本、0.9.89 旧机制 ready 行）：

| tex | WebKit 真机 (px) | MathJax (px) | descent 对照 |
|---|---|---|---|
| x | 9x8, d=0.2 | 10.4x8.2 | 0.2 vs 0.2（同） |
| x66 | 25x10, d=0.2 | 28.5x12.5 | 0.2 vs 0.4 |
| jdjdjdj | 54x15, d=3.6 | 58.1x16.3 | 3.6 vs 3.7（近同） |
| E=mc^2 | 无真机行 | 69.6x16.6, d=1.5 | — |
| \frac{a}{b}（行内） | 无真机行 | 14.7x19.2, d=6.4 | — |
| w_85357（探针式） | 无（0.9.91 探针 fullall 墨 1684、裁切恒空） | 57.1x15.2, d=3.0 | — |

判读：MathJax 度量较 WebKit 系统性偏大（宽 +8~16%、高 +2~25%），量级相同、非换世界；基线（descent）三样本近同（差 ≤0.2px@16px 两条、x66 差 0.2）。**存量笔记的公式会整体略变大、字形换为 MathJax TeX 字体**——此即待裁 A 的具体量级。全量 WebKit 度量本地不可得（无 WebKit 环境），其余 tex 的 WebKit 尺寸标 unknown，不外推。

**字形**：MathJax 字形 = TeX 字体矢量路径（与 LaTeX 印刷貌同族）；现行 = 系统数学字体经 MathML 布局。风格差异肉眼可辨（尤其斜体字母与符号粗细），无量化口径、如实定性记账。

**SVG 方言普查（栅格可行性，222 份输出全量统计）**：元素仅 svg/defs/g/path/use/rect/line/text/title；路径命令仅 **M L H V Q T Z**（无三次曲线、无弧段）；变换仅 translate/scale；fill 仅 currentColor/red/none。→ 原生栅格子集 = CGPath（直线+二次曲线原生对应）+ use/defs 解析 + transform 合成 + rect/line + **text 须 CoreText 兜底**（\text{中文} 类：MathJax 对文本段出 `<text font-family=serif>` 而非路径——路径-only 栅格会渲空，此为栅格面硬需求，字形由系统字体出、与现行 WebKit 文本段同理）。子集边界 proven 可行（方言普查全量为据），栅格实现本体归门四。

**性能（本地代理量级）**：Node/V8 热态单式转换中位 1.5ms、p95 5.6ms、max 22.8ms（222 次转换总 409ms）；旧链单式为 webview 载入+量测+快照的百 ms 级异步作业（真机等待梯 0.15–0.9s）。JSC 真机耗时 = unknown（装机判读格验），量级预期不劣于旧链（同步确定性、无绘制等待）。

**资产量级**：mathjax-full 未打包源 8.8MB（含未用组件）；按需组件（core + TeX 输入 + SVG 输出 + liteAdaptor + TeX 字体路径数据）打包量级约 1–2MB（inferred，门三打包实测落数）。

---

## 门二 · §0.5 消费方普查

枚举法：grep（`MathImageStore|renderMathml|MdMathView|mathTex|MATH |mdMath|MdDisplayRegistry`）+ 调用链（MdRender→Marks→承载→判读面）双路。判读三档：**不受影响**（给出边界证据）/ **随本线同换** / **需适配**（写明适配点）。

| # | 消费方 | 消费面 | 判读 | 证据 / 适配点 |
|---|---|---|---|---|
| 1 | Marks 贴附（MomentMarks.swift mathTex 支） | entry 三态 → NSTextAttachment（bounds y=-descent）/ 红码 / 占位 | **需适配（轻）** | 消费的是 store 的 (图， descent) 契约——新链保持 Entry 三态与 (UIImage, descent) 形状即零改动；descent 改由 SVG 度量产出，产出点在 store 内。边界：Marks 不触 webview/量测（grep 实证只调 entry）。 |
| 2 | MdTextGroupView 承载 + Coordinator（MdViews） | 直订 store $version → swap 换串；MdDisplayRegistry.sync | **不受影响** | 只依赖 store 的 version 发布与 attributed 串内容；成像机制在 store 内部替换，失效链逐字保留（红线⑤复用评估：失效链 proven 可用、保留）。 |
| 3 | MdDisplayRegistry + EditorModel.mdDisplaySurfaceState + blockRow display 键 | 活承载附件数 | **不受影响** | 数据源是承载 attributedText 的附件计数，与成像来源无关。 |
| 4 | EditorModel.mdMathSurfaceState + blockRow math 键 | 行内 peek 三态；块级恒记 display | **需适配** | 块级判读现以「MdMathView 自有 WebView 路」为据记 `=display`；块级同换后判读语义须改判为新链终态（见 #6 块级裁定）。行内 peek 面不变。 |
| 5 | MdSegsView（分段 + MD build 记行） | display 段 → MdMathView；行内组构建记 states/attach/bounds | **随块级裁定** | 分段口径（core 解析树）不变；MD build 行的 states 取自 peek、bounds 取自首附件——新链下逐字可续。 |
| 6 | **块级公式路 MdMathView / MathWebView / MathHeightBox** | 可见 WKWebView 直渲 core MathML + 高度回读 | **随本线同换（建议，待确认）** | 若块级留旧路：同篇内行内（MathJax 字形）与块级（WebKit MathML 字形）两套排版并存、且 WebKit 依赖只退一半。 同换 = display tex 走同一 JSC 链（display 模式）→ 原生栅格图居中呈（长公式横滚由滚动容器承接，现 webview 横滚的等价点在门三方案落实）。留用理由找不出 proven 级的——其「proven 能绘」只证 WebKit 直呈可用，不证与新行内链并存可接受。**此项与 §0.3 同属待确认。** |
| 7 | MathImageStore 缓存与持久化 | 内存 entries（键 字号×2\|明暗\|tex）、无磁盘持久化 | **需适配（内部）** | 无存量图文件/键迁移问题（proven：entries 仅内存、进程重启自然重建）。新链缓存键须纳入排版器版本维度（防同进程内新旧混杂——整替后同进程只有新链，键形状可保留；门三定）。明暗维度：SVG 路径字形须按明暗喂色（现行靠 webview 配色 + overrideUserInterfaceStyle；新链栅格时以当前正文色描路径——适配点在 store/栅格面，消费方无感）。 |
| 8 | 导出 MomentExport（MD/HTML/PDF） | runs 的 text/样式键；零公式成像引用 | **不受影响** | 边界证据：MomentExport.swift 全文 grep `Math` 零命中；公式导出恒为 tex 原文（mdRuns 以 run text 输出），不嵌图不嵌 MathML，成像链替换不及其面。PDF 路 PdfMaker 为通用 HTML 排版、与公式无关。 |
| 9 | 斜杠插入 / 定界符闭合（MomentDelimClose、slash mathInline） | 源码层产 tex（占位 $x$、补闭合） | **不受影响** | 只操作源码文本与 core 切分/门控的 Swift 移植，不触成像（MomentDelimClose.swift 头注与调用点实证）。其场景格（闭合七格）的**呈现判读**经 roundtrip 场景间接受益于新链，格本身不改判据。 |
| 10 | core split_math / 门控三移植（core、Web list.rs、Home stripLooksLikeMath、DelimClose 移植） | 源码切分与公式认定 | **不受影响** | 本线只换成像段（MathML 发射之后）；`render_mathml` 的 FFI 面在新链下无 iOS 消费方后如何处置（保留供 Web/他端 vs iOS 侧停用）属 core 资产面——iOS 侧停调即可，core 函数本身 Web 仍在用，**不删**。 |
| 11 | 场景 math_render_roundtrip | 五态对照 + 三路 + 重进格；断言含 MATH inline ready/attach/display/MD build 行 | **需适配** | 判读行名与状态语义大部可续（ready/failed/attach/display 同名同义）；mathSettleMs 的推导依据（绘制等待梯 + 级联快照）随新链改判为 JSC 渲染耗时口径；斜杠身份选中等场景侧已修项不动。 |
| 12 | 场景 math_capture_probe + MathCaptureProbe | 三承载×三面因子格分判 | **随本线改指/退役** | 因子面（承载×捕获面）随旧链退役整段删；按任务书改指新链：生产格 = 唯一 tex 经新链 ready+ink>0 + display attach:1，另加泄漏零残留格（宿主面无可见残留——新链无宿主，格改为「渲染全程无新增可见视图」断言面或以 Diag 事实行判读，门三定）。 |
| 13 | 覆盖普查清单（MomentDiagCoverage md 条目） | anchors 含 MATH host / MATH probe / inkdiverge 等旧链行名 | **需适配** | 新链记行改判后清单锚同步改判（DC181 双向对账锁会逐项核）；MATH host（承载事实行）随承载退役删锚、inkdiverge（双口径分歧行）随捕获面退役删锚——删锚须与记行退役同笔，普查锁判读。 |
| 14 | verify 断言组 [176] MR176 / [180] MD180 / [183] MC183（及 [11] J1 残面） | 锁旧链字面（queued/ready/timeout/blank/inkdiverge/host/级联/alpha 纪律等） | **需适配** | 随新链改判：保留「ready 唯一写入 / ready ⟹ ink>0 / 判读行成链」的机制锁，退役捕获面字面锁（snap/full/draw/host/alpha）；新组锁新机制（JSC 确定性、SVG 尺寸真值、旧面零残留）。组号合流顺延、锁值迁移在报告逐项对账。 |
| 15 | OpsStep.mathPreheat 登记（MomentOps/BridgeOps/BridgeScenarios） | 步名登记、无调用 | **不受影响** | 仅登记面；新链若将来加预热仍须先查该步禁用（store 头注纪律平移）。 |
| 16 | SvgRasterizer / 图片漏斗（MomentMediaDecode） | SVG 图片文件光栅 | **不受影响** | 独立链（图片字节面），与公式成像零共享代码（grep 实证公式链不引用 SvgRasterizer、反之亦然）；本线不动它。其「WebView 快照」形态属图片面既定案，不在本线退役范围（范围外记账、不顺手改，红线③）。 |
| 17 | Web 端公式（apps/web blocks.rs） | core MathML + 浏览器排版 | **不受影响（但产生分叉，见 §0.3-2）** | 本线零改动 Web；分叉为已知后果、报主线知情，不在本线处置。 |
| 18 | 首页摘要/搜索等源码面（stripLooksLikeMath 等） | 门控谓词 | **不受影响** | 同 #10，源码层。 |

### §0.5 停报点（按前置门与门二纪律）

普查牵出**两项待裁**，本线停在门二、待主线转用户确认后进门三：

- **待裁 A（排版器替换本身）**：§0.2/§0.3——「JSC 出 SVG」的唯一落点是引入 MathJax 并全量更换排版（字形/尺寸/基线全变、与 Web 分叉）。这与任务书预想的「现行 KaTeX」前提不同（现行是 core MathML + WebKit），差异账（§0.4 语料对照）随本报告同呈，请主线确认「接受 MathJax 排版全量替换」后再锁方案。
- **待裁 B（块级同换）**：§0.5 #6——建议块级随行内同换（同篇两套排版并存不可接受、且无 proven 留用理由）；若主线裁定块级留用，门三方案按留用形态收窄（但须在案明示双排版并存的后果由裁定承担）。

两项确认前，不进门三、不写实现。

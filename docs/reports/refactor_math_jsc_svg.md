# 公式渲染机制整替：WKWebView 快照链退役 → JavaScriptCore 出 SVG + 原生栅格化

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 立项：用户 2026-12-01 08:43 裁定（WKWebView 快照链整类退役、改 JSC 出 SVG + 原生栅格化），08:44 终令「根治，不接受再做返工」+ 前置门「改之前确认清楚是否会影响其他消费方」，08:46 阶段门令（六门逐门过、顺序不可跳）。
- 分支：`refactor/math-jsc-svg`（worktree ~/workspace/Moment-math-jsc），基线 main 88eb7fdc（0.9.91）。不出包、不推送。
- 本报告按门推进、逐门即时落账（红线⑥）。**当前进度：门一、门二已过；待裁 A/B 均已裁（见门三 §3.0）；门三方案已成文，停报主线评审，过评审才进门四实现。**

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
| `MomentExport.swift`（旧导出生成器，已于 2026-12-03 导出整链重写时退役删除） | 导出（MD/HTML/PDF）：mdRuns/htmlRuns 消费 MdRender.runs 的 text/样式键，**全文零 Math/MathImageStore/renderMathml 引用**（grep 实证）；公式在导出中以 tex 原文（run text）呈现，不嵌图。PdfMaker 的 WKWebView 是 HTML→PDF 通用路、与公式成像无关。 |
| ~~`rust/apps/ios/app/MomentDelimClose.swift`~~（已退役删除：MD 双态线 2026-12-05 整删——回车统一 commit、不补闭合靠派生重切，见 fix_editor_md_dual_state_20261205.md） | 定界符自动闭合：源码文本层，镜像 core `split_math` 切分口径 + `MemoItem.stripLooksLikeMath` 门控移植；只产/改源码 tex，不触成像。 |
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
| 8 | 导出 MomentExport（MD/HTML/PDF） | runs 的 text/样式键；零公式成像引用 | **不受影响** | 边界证据：MomentExport.swift（已退役）全文 grep `Math` 零命中；公式导出恒为 tex 原文（mdRuns 以 run text 输出），不嵌图不嵌 MathML，成像链替换不及其面。PDF 路 PdfMaker 为通用 HTML 排版、与公式无关。 |
| 9 | 斜杠插入 / 定界符闭合（MomentDelimClose 已于 2026-12-05 双态线退役删除、slash mathInline） | 源码层产 tex（占位 $x$、补闭合） | **不受影响** | 只操作源码文本与 core 切分/门控的 Swift 移植，不触成像。其场景格（闭合七格）已随双态线清零、判读面退役。 |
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

---

## 门三 · 方案

### §3.0 前提落定（裁定记录）

- **待裁 A 已裁（用户 2026-12-01 08:55）**：接受 MathJax 整替——排版换貌（字形/尺寸/基线全变、存量公式整体换貌）与 iOS/Web 分叉（Web 维持 core MathML + 浏览器排版）均接受；core 切分/门控源码面不退役，core MathML 发射与 WebKit MathML 布局退出 iOS 成像链。
- **待裁 B 已裁（用户 2026-12-01 08:56）**：块级随行内同换（按线建议）。§3.4 按主形态（同换）定稿，「留旧路」差异点保留为历史记录。
- **生产配置锁定 = §0.4 验证配置逐项同值**：mathjax-full **3.2.2**、TeX 输入 **AllPackages**、SVG 输出 **fontCache=local**、liteAdaptor 文档面。此条为硬约束：语料对照的结论只对验证过的配置成立，门四若需偏离任一项（如减包裁剪 Packages），须先以同一语料复跑对照、全量结论不劣化才可变更，并在本报告补记。

### §3.1 行为等价对照表

旧链对外行为逐项落名 → 新链等价点。行号对应 §0.5 消费方编号处一并标注。

| # | 旧链对外行为 | 新链等价点 |
|---|---|---|
| E0 | **数据层**：文档/备份/导出只承载 tex 原文，公式图为派生缓存 | **零变更**，证据单列 §3.2（本行写不出证据即停报——已写出，见 §3.2） |
| E1 | `MathImageStore.entry(tex:fontSize:)` 三态（ready(图, descent) / failed / pending），Marks 据此贴附/红码/占位（消费方 #1） | store API 与三态形状逐字保留（产出点移入 §3.3 的 MomentMathStore.swift）；Marks 零改动 |
| E2 | `peek` 无副作用读态（未请求回 nil、在飞回 pending、终态回终态），供行面/场景判读（#4） | peek 语义逐字保留（只读 entries/在飞集，绝不入队） |
| E3 | ready 唯一写入：只有 finishCurrent 写 ready，且 ready ⟹ ink>0（验墨门） | 唯一写入点仍为 finishCurrent（store 适配面内）；新链在写入前对**栅格成图**跑既有 inkPixels 验墨，ink>0 才准 ready——验墨件复用（红线⑤），守的对象由快照图换为栅格图 |
| E4 | 失败终态 .failed → Marks 红色原码（mono 0.85、T.mathFail）；失败 reason 分面记行（ffi/nav/measure/blank/timeout） | MathJax 错误经 JS 包装层以 `formatError` 抛错 + `data-mjx-error` 双检出 → 映射 .failed，reason=**mjx**；reason 集改判为 {mjx, raster, blank, timeout, jscinit}，旧 reason（ffi/nav/measure）随旧链退役（[176] 锁改判见 E17） |
| E5 | 同败 10 条（core 硬错误集）→ .failed 红码 | 10 条在 MathJax 侧均产 merror（§0.4 实测）→ E4 映射承接；门五语料复跑逐条断言 .failed，不许有一条漏成 ready 或空白 |
| E6 | 裸 `&` / `a & b`（环境外）core 宽容渲为字面符 | **入链前转义缓解**（规则见 §3.1.1）恢复等价：转义后 MathJax 渲出字面 &；语料 2 条门五复跑须 ready |
| E7 | 未知命令（\foo 等）式内红字续渲、不整式失败 | MathJax 字面字形 + red fill 续渲（§0.4 实测 red fill 在位）——语义等价（续渲 + 红色标示）；字形/着色像素级差异无精确等价点，单列 §3.7-1 |
| E8 | `\begin{align}` core 硬错误 → .failed | MathJax 可排 → ready（**能力增项**，行为变更已随待裁 A 接受）；呈现走 display/行内同一成像路，无额外适配 |
| E9 | pending 占位：原码 mono、正文色，就绪后 version 发布 → 承载 swap 换图（#2） | 异步形状逐字保留：entry 首见仍回 pending、作业异步收口、version 发布与 Coordinator swap 链零改动（失效链 proven 可用、保留——红线⑤） |
| E10 | 尺寸/基线：JS strut 量测给 (w, h, descent)，图为设备倍率像素、size 为点 | 度量真源换为 SVG 自带度量：convert 以 em=字号、ex=字号/2 调用（与 §0.4 验证换算 1ex=8px@16px 同式），SVG 的 width/height（ex）与 vertical-align（descent，ex）换算为点；descent 产出点移入 store；Marks 的 bounds y=-descent 契约不变。尺寸系统性偏大账见 §0.4、已随 A 接受 |
| E11 | 行高/行面：UITextView 按附件 bounds 自适应行高；MD build 记行含首附件 bounds | 同机制（附件 bounds 驱动）零改动；MD build 行格式不变、bounds 值随新度量（#5） |
| E12 | 明暗：缓存键含 dark；webview 以 overrideUserInterfaceStyle + color-scheme 配色 | 键含 dark 保留；栅格时以当前 trait 解析的正文色描 currentColor 路径（literal fill 原样、red 原样）；overrideUserInterfaceStyle 为 webview 专属机制、随之退役（#7 适配点在栅格面，消费方无感） |
| E13 | 缓存：内存 entries（键 字号×2\|明暗\|tex）、无持久化；进程重启自然全量重建 | 键保留并**新增 display 维度**（块级入 store 后同 tex 行内/块级度量不同、必须分键）；不加排版器版本维度——判据：entries 仅内存、单进程内只有一条链，无新旧混杂面（#7）；存量图无磁盘件、无迁移 |
| E14 | 在飞作业 6s 看门狗：回调丢失强制 failed reason=timeout、迟到结果以 key 守卫丢弃 | 看门狗保留（6s、key 守卫同式）；守的对象换为 JSC 作业（串行队列阻塞为其「丢失」形态）；迟到收口丢弃语义不变 |
| E15 | 块级呈现：可见 WKWebView 直呈、居中、长公式 webview 内横滚、高度 scrollHeight 回读（初始 28 后跳变）、失败红码居中 | 主形态见 §3.4：store display entry → 栅格图居中 + 横滚容器承接长公式；高度由 SVG 度量在 ready 时直给（回读时滞与 28→真高跳变消除，记为更优项、终局高度等价模排版度量差）；失败红码形态逐字保留 |
| E16 | 块级判读：blockRow math 键块级支恒记 `=display`；display 键（MdDisplayRegistry 附件计数）（#3/#4） | math 键块级支**改判**为 peek(display) 三态（ready/failed/pending/未请求）；display 键数据源与块级无关、逐字不变 |
| E17 | 场景 roundtrip：五态对照 + Done/回车/斜杠三路 + 定界符七格 + 重进格；判读行 queued/ready/failed；mathSettleMs=6000 由捕获链常数推导（#11） | 判读行名与状态语义保留（ready 行 via= 值改判为 jsc）；mathSettleMs **改判推导**：单作业 = JSC convert（语料 max 22.8ms，V8 口径）+ 栅格（子集路径、毫秒级）+ 首作业 init（见 §3.5，device unknown），同场至多 3 作业在途 → 初值 **3000ms**，门六装机实测后回填收口；斜杠身份选中等场景侧已修项不动；定界符七格判据不变 |
| E18 | 场景 math_capture_probe：生产格 + 三承载×三面因子格（#12） | 因子面随旧链整段退役；场景名保留、改指新链：生产格 = 唯一 tex 经 store entry ready + ink>0 + ready 行 via=jsc；新增**无宿主格**（渲染全程窗口层级无新增可见视图——以渲染前后窗口子视图计数 + 无 WKWebView 归属公式链断言，判读法门四落）；新增度量格（ready 行 WxH/d 与 SVG 度量自洽） |
| E19 | 覆盖普查 md 锚：MATH inline queued/ready/failed/inkdiverge、MATH host、MATH probe、MD textgroup attach（#13） | queued/ready/failed/textgroup attach 锚保留；inkdiverge / MATH host / MATH probe 锚随记行退役**同笔删锚**；新增锚 `MATH jsc init`（引擎就绪事实行，见 §3.5）；DC181 双向对账锁逐项核 |
| E20 | verify [176] MR176 / [180] MD180 / [183] MC183 / [11] J1 残面（#14） | 改判点逐组列 §3.6；机制锁（ready 唯一写入、ready ⟹ ink>0、判读行成链）保留、捕获面字面锁退役、新机制锁新立 |
| E21 | OpsStep.mathPreheat 步名登记、无调用（#15） | 登记保留、仍无调用；store 头注纪律平移（将来预热须先查该步禁用） |
| E22 | Web 端公式（#17） | 零改动；分叉已随 A 接受在案 |

#### §3.1.1 裸 `&` 转义规则（E6 缓解定案）

- **位置**：引擎面单点（MomentMathEngine 的入链归一化，convert 调用前唯一入口）；store 与消费方不感知（红线③：不在消费方打补丁）。
- **规则**：扫描 tex，维护环境栈与 `\text{}`/`\mbox{}` 参数跨度：
  1. 已转义 `\&` ——不动；
  2. `\text{...}` / `\mbox{...}` 参数内 `&` ——不动（MathJax 按文本段处理、字面呈现，与 core 口径同）；
  3. 对齐环境内 `&` ——不动。对齐环境集 = {array, matrix, pmatrix, bmatrix, Bmatrix, vmatrix, Vmatrix, smallmatrix, align, aligned, alignat, alignedat, split, tabular, cases 不含（cases 无 & 分隔）}，以 `\begin{...}`/`\end{...}` 栈判定，嵌套按最内层环境；
  4. 其余一切裸 `&`（环境外、或非对齐环境内）→ `\&`。
- **不误伤边界**：`&&` 逐个按单 & 处理（环境外 → `\&\&`，MathJax 渲双字面符，与 core 宽容口径同）；`&` 出现在 `\begin`/`\end` 环境名内不可能（环境名为字母）；转义只增反斜杠、不改其余字节，tex 哈希/缓存键以**归一化后** tex 为准（同一原文恒同键）。
- **验证**：规则函数纯函数化，门四带单元用例（裸 &、a & b、pmatrix 内 &、align 内 &、\&、\text{含 &}、嵌套 array 内 \text 外 & 共 7 类）；门五语料复跑含 §0.4 的 2 条裸 & 须 ready。

### §3.2 数据层零变更（E0 证据）

用户 2026-12-01 08:56 追问数据同步保障。本行逐项证据（grep/调用点，门四以同式复跑为零残留式对账）：

1. **文档数据只承载 tex 原文**：备忘正文以源码文本存于 SQLite memos 表（`rust/crates/storage/src/lib.rs` CREATE TABLE memos；模型序列化的是块源码）；公式在数据层只是 `$…$` 源码跨度——`mathTex` run 由 MdRender 在渲染期从块源码派生（MomentMarks.swift:254-257 头注「mathTex 只由 MdRender 产生」+ MdRender 产 run 处）。成像链只读 tex、从不回写文档：MathImageStore 的全部状态 = 内存字典 `entries: [String: Entry]`（MomentMdViews.swift:1169）+ 队列/版本号，无 FileManager / UserDefaults / FFI 存储调用（pump/finish 全路径实读）。
2. **备份 ZIP 只承载 tex 原文**：`export_backup`（storage/src/lib.rs:833）序列化 `BackupFile{version: 2, memos, avatars}` + attachments 表字节（按 id）；对 backup.rs / backup_zip.rs / storage lib.rs 三文件 grep `math|MathML|render_mathml` **零命中**（2026-12-01 复跑）。公式图永不进 attachments 表：其唯一入库路径是附件上传 API，公式链产出的 UIImage 只存内存字典、无入库调用点。
3. **导出只承载 tex 原文**：MomentExport.swift（已退役）全文 grep `Math` 零命中（§0.5 #8）；公式以 run text（tex 原文）输出，不嵌图不嵌 MathML。
4. **core 切分/门控与文档格式零改动**：本线不动 core 任何文件；`split_math` / 门控谓词 / `render_mathml` 源码逐字保留——iOS 仅**停调** `renderMathml`（Web 仍在用，不删）；bindings 文件（moment_ffi.swift）不重生、FFI 导出面不变 → UniFFI checksum 契约不受影响（改 ffi 导出面才须重跑 bindgen，本线不改）。
5. **结论**：本线改动面被限制在 iOS 成像段（排版器 + 栅格 + store 内部 + 块级呈现 + 判读/场景/普查的随动改判）；文档格式、备份格式、导出内容、core 全部零变更。存量笔记在新版打开时**数据不动、仅呈现层按新排版重渲**（换貌已随 A 接受）。门四收官前以第 1–3 条同式 grep 复跑对账，任一条出现反证即停报主线。

### §3.3 文件拆分规划（红线④）与退役面

新机制按作用独立成文件，均置 `rust/apps/ios/app/`，登记入 build-app2.sh 源文件清单全部编译遍（现行清单多遍复用、逐遍对账；构建文件数由 verify 既有对账锁承接，门四落数）。

| 文件 | 作用 | 职责与边界 |
|---|---|---|
| `MomentMathEngine.swift`（新） | **JSC 渲染面** | JSContext 生命周期（懒建、渲染队列禁锢，见 §3.5）；MathJax 资产加载 + 版本断言；入链归一化（§3.1.1 转义，纯函数 `MathTexNormalize`）；`convert(tex:display:em:) -> Result<MathSvg, MathRenderError>`（同步、只在渲染队列上调）；MathSvg = (svg 字符串， wPt/hPt/descentPt 度量)。不触 UIKit 成像、不触缓存 |
| `MomentMathSvgRaster.swift`（新） | **SVG 原生栅格面** | MathJax SVG 子集解析（svg/defs/g/path/use/rect/line/text，§0.4 方言普查为界）→ CGPath（M L H V Q T Z）+ transform 合成 + fill 解析（currentColor→入参色、literal 原样）；`<text>` 段 CoreText 兜底（系统 serif、按元素 font-size/transform 绘制）；入参 (MathSvg, 目标色， scale) → UIImage。不解析 tex、不触 JSC。与图片漏斗的 MomentSvgRaster.swift **零关系、零共享**（其 WebView 快照形态不在本线范围，§0.5 #16） |
| `MomentMathStore.swift`（新） | **store 适配面** | MathImageStore 自 MomentMdViews.swift 迁入：entries/queue/peek/finishCurrent/验墨/看门狗逐字保留骨架，作业体由「FFI MathML → webview 量测快照」换为「引擎 convert → 栅格」；缓存键加 display 维度（E13）；Diag 记行 queued/ready/failed 保留、ready 行 via=jsc、新增 init 失败 reason=jscinit 的收口 |
| `MomentMathViews.swift`（新） | **块级呈现面** | §3.4 的块级视图（store display entry 消费 + 居中 + 横滚容器 + 失败红码）；只依赖 store 与令牌，不触引擎/栅格 |
| `MomentMdViews.swift`（瘦身） | 保留 MdRender / MdTextGroupView / MdDisplayRegistry / MdSegsView / MdBlockView / MdPreviewView | 迁出 MathImageStore / MathCaptureProbe / MdMathView / MathWebView / MathHeightBox（约千行），块级分发改指 MomentMathViews |

**退役面清单**（逐个落名，门四整段删、零兼容层——红线⑤）：

- MathImageStore 内的 WKWebView 全套：ensureWebView / hostInViewTree / keyWindow / ensureHosted / logHostFactsOnce（承载系）、Self.html / measureJS（量测系）、captureAttempt / captureSurfaces / cropToRect / drawHierarchyImage（级联捕获系）、webView didFinish/didFail 导航回调系；
- MathCaptureProbe 整类（因子格探针）；
- MdMathView / MathWebView / MathHeightBox（块级旧路，§3.4）；
- inkVerdict / inkPixelsRaw 双口径系与 inkdiverge 记行（计数器分歧面随捕获退役；inkPixels 单口径保留为验墨件）；
- MomentMdViews 内 `renderMathml` 的全部 iOS 调用点（行内 pump + 块级 body 两处）。

**grep 零残留判据**（门四收官对账，verify 新组锁）：在 MomentMdViews.swift + 新四文件内 grep `WKWebView|takeSnapshot|drawHierarchy|hostInViewTree|measureJS|MathCaptureProbe|renderMathml|inkdiverge` ——公式链相关命中须为 0（MomentSvgRaster.swift / PdfMaker 等图片与 PDF 面的 WKWebView 不在判据范围，逐文件限定）。

### §3.4 待裁 B 专项（块级同换 · 主形态定稿）

B 已裁同换（2026-12-01 08:56），本节按主形态定稿；「留旧路」差异点仅作历史记录（节末）。

**主形态**：

- 块级 tex 走同一链：store `entry(tex:, fontSize: 16, display: true)`。em=16 固定——等价依据：现行块级 HTML body font-size 恒 16px、不随 Dynamic Type（MdMathView 仅失败文案用 @ScaledMetric f14），新链逐值保留此口径，不借整替改行为。
- 呈现（MomentMathViews.swift）：ready → 栅格图居中（`frame(maxWidth:.infinity)` + 图自然尺寸）；图宽超容器时以横滚容器（ScrollView .horizontal、indicators 隐藏）承接——等价点 = 旧 webview 内横滚的「长公式可达」行为，滚动手感差异记为呈现层差异（Web 口径同为 overflow-x auto）；pending → 高 28 占位（旧 MathHeightBox 初始值逐值保留）；failed → 现行红码形态逐字保留（mono、T.mathFail、居中、上下 padding 6）。
- 高度承接：旧 = didFinish 后 evaluateJavaScript(scrollHeight) 异步回读、初始 28 → 真高跳变；新 = SVG 度量在 ready 时已直给、frame 高 = 图高 + 4（旧口径 scrollHeight + 4 的填充量逐值保留）。跳变消除记为**更优项**（红线②），终局高度等价（模 §0.4 排版度量差、已随 A 接受）。
- 判读改判（E16）：mdMathSurfaceState 块级支改读 peek(display) 三态；roundtrip 块级断言随之改判（门四锁值迁移表逐项对账）。
- MdSegsView / MdBlockView 分发点：`MdMathView(tex:)` 改指新块级视图，签名不变（tex 单参），分发面零改动（#5）。

**历史记录（留旧路差异点，未采用）**：若 B 裁留旧路——块级保留 MdMathView/MathWebView 直呈：同篇行内（MathJax TeX 字形）与块级（WebKit MathML + 系统字体）两套排版并存；WKWebView 依赖只退行内一半，§3.3 退役清单缩减（块级三件保留）；块级判读维持恒 `=display`；高度回读跳变保留。此形态因双排版并存不可接受而未采用（§0.5 #6），仅存档。

### §3.5 资产与体积；JSC 生命周期与线程模型

**资产清单**（核实结论）：

- MathJax SVG 输出的字形为**路径数据**（defs/path），**无 web font 依赖**（§0.2/§0.4 普查：fill 与字形均走 path/use，字体数据以 JS 内路径表形式随包）——资产面只有 JS 本体，无字体文件、无 CSS。
- 打包：以锁定版本 mathjax-full 3.2.2 经打包脚本（`tools/build_mathjax_bundle.mjs` 入仓，esbuild 单文件 IIFE，组件 = core + TeX 输入 AllPackages + SVG 输出 + liteAdaptor）产出 `mathjax-svg.js`，**产物连同 `VERSION` 文件（版本号 + sha256）入仓**为真源资产，置 `rust/apps/ios/app/assets/mathjax/`；构建时由 build-app2.sh 按五语语言包同式拷入 `$APP/mathjax/`（真源在仓、构建只拷不打——iOS 构建链不引入 Node 依赖）；verify 新增资产对账（VERSION 版本钉 3.2.2、sha256 与产物一致、产物含版本标记串）。
- 体积口径：§0.4 未打包源 8.8MB、按需量级约 1–2MB 为 inferred；门四打包实测落数回填本节（ipa 增量以打包产物字节为准，不外推）。
- 语料资产：/tmp/mathcorpus 的语料与双侧跑批脚本**入仓** `rust/apps/ios/app/tests/mathcorpus/`（corpus.json + 跑批脚本 + 期望账），门五本地全验以仓内件复跑，不依赖 /tmp 存量。

**JSC 生命周期与线程模型**：

- **线程归属**：新建串行队列 `math.render`（store 适配面持有）。JSContext 懒建于该队列首个作业、此后**终身禁锢该队列**（JSC 对象非线程安全，上下文与 MathJax 文档实例不跨线程）；convert 为队列上同步调用（语料量级毫秒级，无绘制等待）。
- **调用形状**：entry（主线程）→ 入队 → 渲染队列 convert + 栅格 → 主线程 finishCurrent 写 entries + version 发布（与旧链收口点逐点同位）。栅格在渲染队列执行（CGContext/CoreText 均可离主线程），UIImage 回主线程消费。
- **并发串行化点**：唯一串行点 = `math.render` 队列本身；同 tex 重复请求由 entries/在飞集去重（旧机制保留）；块级与行内共用同一队列同一上下文（MathJax 文档实例单例，fontCache=local 使每份 SVG 自包含、文档实例无跨式状态污染）。
- **init 失败面**：资产缺失/版本断言失败/上下文创建失败 → 引擎置死标记，全部作业以 reason=jscinit 收口 .failed（红码呈现，行为与旧 ffi 失败同形），并记 `MATH jsc init failed` 行；成功记 `MATH jsc init version=3.2.2` 一次行（普查新锚，E19）。
- **init 耗时**：首作业付资产解析 + MathJax 初始化（本地不可测、device unknown，门六判读格量测）；mathPreheat 仍不接线（E21），首付形态与旧链首个公式付 webview 载入同类。
- **看门狗**：6s 守主线程侧在飞账（E14）——渲染队列真阻塞时到点强制 failed、迟到结果 key 守卫丢弃，队列本身不重启（JSC 同步调用无安全中断面，此为已知边界：语料 max 22.8ms 与 6s 之间有 260 倍余量，触发即记 timeout 行可判读）。

### §3.6 verify 锁改判点（E20 逐组）

- **[176] MR176**：记行齐备锁保留（queued/ready/failed 行名不变）；MR176-3 看门狗锁改判 reason 集 {mjx, raster, blank, timeout, jscinit}；peek/行面键锁（MR176-4/5/6）不变。
- **[180] MD180**：ready 唯一写入 + ready ⟹ ink>0 机制锁保留（守栅格图）；blank 行改判为栅格零墨形态（`MATH inline blank` 行保留、snap/full/draw 字段退役、改记 raster ink 值）；MD build 锁不变。
- **[183] MC183**：捕获级联/承载/alpha 字面锁**整组退役**；新组（组号合流定号）锁新机制：JSC 确定性（同 tex 两次 convert 的 SVG 字节一致）、SVG 度量真值（ready 行 WxH/d 与 SVG 换算自洽）、§3.3 零残留 grep、转义规则 7 类用例、资产对账（§3.5）。
- **[11] J1 残面**：门四逐项普查其公式相关锁，凡锁 webview 字面者按上式迁移、锁呈现行为者保留，迁移账入实现报告。
- **[181] DC181**：按 E19 删锚/加锚同笔落，清单 files 增新四文件中的记行持有者（store/engine），双向对账逐项核。

### §3.7 写不出精确等价点的单列项

1. **未知命令的着色与字形像素面**（E7）：语义等价（红字续渲不整式失败）成立，但 core 的系统字体红字与 MathJax 的 TeX 字体红字在像素面不是同一呈现，无精确等价点；量级仅有语料样本定性账（§0.4），随 A 的「排版全量变更」接受面在案，不单独阻断。
2. **JSC init 首付耗时**（§3.5）：旧链首付（webview 载入 + 量测 + 快照梯）与新链首付（资产解析 + init）量级均无 device 实测对账，精确等价点写不出；门六判读格以「含新公式备忘首开 ready 延迟」实测量测后回填，超旧链体感量级才另议。

除以上两项，对照表每行均有等价点落点。

### §3.8 装机判读格预列（门六用）

1. **探针生产格**（math_capture_probe 改指后）：唯一 tex → ready、ink>0、via=jsc；无宿主格绿（窗口无新增可见视图）；度量格绿（ready 行与 SVG 度量自洽）。
2. **roundtrip 五路**：对照（行内组/其余组）+ Done + 回车 + 斜杠 + 定界符七格 + 重进格全绿；run 总时长 < 90s 且非 run_timeout（新链失败路顶格随 settle 改判收窄）。
3. **普通语境格**：开一篇含**从未渲染过的新公式**的备忘（行内 + 块级各一）→ 两路 ready、呈现正常（关闭 0.9.90 起「普通语境无 fresh 样本」的 unknown）。
4. **存量换貌目检格**：开用户既有含公式笔记——字形换 TeX 字体、尺寸略增（§0.4 量级内）、基线对齐正常、无错位/重叠；主线桥读截图 + 用户目检双确认。
5. **泄漏零残留格**：设置页左上角（0.9.91 泄漏点）与各页扫视无公式残影；渲染后窗口层级无公式链 WKWebView（探针无宿主格同源）。
6. **明暗格**：切换深色模式 → 已渲公式按 dark 键重渲、颜色正确（currentColor 喂色生效）、无白底/黑块。
7. **性能格**：含多公式备忘首开——首 ready 延迟（init 首付）与整页全 ready 时长入账，与 0.9.91 旧链体感对比记行判读（§3.7-2 回填）。

**门三停报点**：本方案待主线评审（重点：§3.1 对照表完整性、§3.4 主形态、§3.5 线程模型与资产接线）。评审通过才进门四实现；评审有改判，先修订本节再进。

## 门四 · 实现回填

### E0–E22 实际落点

| 等价点 | 落点（文件/函数） | 状态 |
|---|---|---|
| E0 数据层零变更 | 收官复跑 §3.2 第 1–3 条同式 grep：新 store（MomentMathStore.swift）零 FileManager/UserDefaults/存储写调用、entries 为内存字典；crates/core/src/backup.rs + backup_zip.rs + crates/storage/src/lib.rs 对 `math\|MathML\|render_mathml` 零命中（§3.2 原文路径作 storage/src、实际在 core/src，门四复跑核正）；MomentExport.swift 对 `Math` 零命中；rust/crates 与 bindings 的 git diff 为空 | proven（复跑无反证） |
| E1 排版器整替 | MomentMathEngine.swift `MathJaxEngine.convert`（JSC + 资产胶水 momentMathConvert） | 已落 |
| E2 SVG 度量直给 | 引擎 convert 回 MathSvg(svg, w, h, descent)；descent = clamp(−vaEx×ex, 0, h)、ex = 字号/2 | 已落 |
| E3 ready ⟹ 有墨 | MomentMathStore.pump 栅格后 `inkPixels` 验墨、ink>0 才准 ready（verify MD180-3 改判续锁，含 `if ink > 0` 本体腿） | 已落 |
| E4 失败分面 | reason 集 {mjx, raster, blank, timeout, jscinit}（store pump/finishCurrent + 引擎 MathRenderError{mjx, jscInit}）；verify MR176-3 改判续锁五值 | 已落 |
| E5 queued/ready/failed 记行 | MomentMathStore（entry 入队行 / finishCurrent ready·failed 行） | 已落 |
| E6 裸 & 等价 | MomentMathEngine.MathTexNormalize（§3.1.1 四规则）+ MJ189-4 表驱动 | 已落 |
| E7 未知命令红字续渲 | 资产 formatError 语义（门二实证）；语料复跑含未知命令条目、不整式失败 | 已落（语料账） |
| E8 \text 文本段 | MomentMathSvgRaster 的 `<text>` CoreText 兜底（serif 设计字体、data-variant 粗/斜、自带 scale(1,−1) 抵根组翻转） | 已落 |
| E9 分数条等填充形 | 栅格 rect 填充路径（fill 继承 + paint） | 已落 |
| E10 点换算 | 引擎：w/h = ex 值 × 字号/2（换算在我方；convert 的 em/ex 选项不改 SVG 属性——门二实证） | 已落 |
| E11 确定性 | 资产胶水内 MJX-N 剥前缀 + MJ189-2 双转恒等探针 + 语料全量双转 | 已落 |
| E12 喂色/倍率 | store pump 在主线程按作业明暗 trait 以 resolvedColor 定格正文色、UIScreen.main.scale 定格倍率后入渲染队列 | 已落 |
| E13 缓存键 display 维度 | MomentMathStore.cacheKey = 字号×2\|明暗\|display\|归一化 tex；MJ189-6 锁 display 分键 | 已落 |
| E14 看门狗/迟到守卫 | store jobWatchdog 6s + generation 守卫、迟到结果丢弃（骨架保留） | 已落 |
| E15 行内贴附形态 | MomentMarks.swift 零改动（mathTex 贴附支、bounds y=−descent、failed 红码形态逐字保留） | 已落 |
| E16 块级判读改读 peek | MomentEditorModel.mdMathSurfaceState 块级支改 peek(tex:, fontSize: 16, display: true) 三态；UITEST 期望 =display → =ready（disp_math + autoclose 两格） | 已落 |
| E17 等待口径 | UITestScenarioMathRender.mathSettleMs 6000 → 3000 + 推导注改写；MJ189-8 续锁 | 已落 |
| E18 探针场景改指新链 | UITestScenarioMathProbe 整段改写：生产格（store entry/peek 轮询 ≤8s → ready + ink>0 + ready 行 via=jsc）/ 无宿主格（渲染前后窗口子树视图总数与网页视图数 delta == 0、按类名计不引框架）/ 度量格（ready 行 WxH/d 与 store 终态自洽） | 已落 |
| E19 普查锚改判 | MomentDiagCoverage md 条目：files 增新四文件；anchors 删 inkdiverge/MATH host/MATH probe、增 MATH jsc init | 已落 |
| E20 体积 | 资产 mathjax-svg.js = 1,819,747 B（sha256 `899e4d23711a02eb5137a574cfb949b430e55cc9e11978971bdd64a191b22379`），构建拷入 .app/mathjax/；ipa 增量以组版实测为准（门六） | 已落 |
| E21 预热纪律 | store 头注保留 OpsStep.mathPreheat 纪律（现无预热调用、引擎首用懒建） | 已落 |
| E22 构建接线 | build-app2.sh：新四文件入全部 69 遍清单（每文件计数 66 → 70）+ 4 个 primary 遍（math_engine/math_raster/math_store/math_views .o）+ 链接行 + mathjax 资产拷贝块；DT46-6 集合对账自动验（目录集 == 每遍输入集 == primary 集） | 已落 |

### 文件与退役面

- 新四文件：MomentMathEngine.swift（引擎 + 归一化）/ MomentMathSvgRaster.swift（SVG 子集栅格）/ MomentMathStore.swift（store 适配面）/ MomentMathViews.swift（块级呈现），分工同 §3.3。
- MomentMdViews.swift 瘦身 2264 → 1163 行：MathImageStore 段、MathCaptureProbe 段、MathHeightBox/MdMathView/MathWebView 段整段删除，`import WebKit` 随删；MdRender / MdTextGroupView / MdDisplayRegistry / MdSegsView / MdBlockView / MdCalloutView / MdPreviewView 保留。
- 零残留判据（§3.3 逐文件限定）：五文件对 `WKWebView|takeSnapshot|drawHierarchy|hostInViewTree|measureJS|MathCaptureProbe|renderMathml|inkdiverge` 命中恒 0（门四实测 0、MJ189-3 续锁）。
- 资产入仓：rust/apps/ios/tools/build_mathjax_bundle.mjs（依赖装仓外 /tmp/mjbuild：mathjax-full@3.2.2 + esbuild@0.24.2）→ app/assets/mathjax/{mathjax-svg.js, VERSION}；构建只拷不打。生产配置与 §0.4 验证配置逐项同值（3.2.2 / AllPackages / fontCache=local / liteAdaptor），无偏离。

### verify 改判账

- 计数锁：41 处 `= 66 ]` → `= 70 ]`、40 处「65 遍」→「69 遍」、TS95-7 python `!= 66` → 70 与消息 65 → 69、DC181-1 随动。
- 改指/改写：MR176-1（queued/ready 改指 $MSTORE）、MR176-3（看门狗随 store 保留 + reason 集改判五值）、MR176-4（peek 改指 $MSTORE）、MD180-3（ink 门改指 $MSTORE、captureAttempt 腿删除、补 `if ink > 0` 本体腿）、MD180-6（disp 期望 =display → =ready）、J1-3（store/横滚/失败色改指 $MSTORE/$MMVIEWS、HTML 三腿 mnwrap/max-content/font-size:16px 退役）、GS106-1（MathImageStore 改指 $MSTORE 恰一、MdMathView 改指 $MMVIEWS 恰一、MathHeightBox 三文件恒零）、DT46-7（普查扩读 $MMVIEWS 尾加 want 1、$MDVIEWS 总量 7 → 6、want_sm 的 MdMathView 1 改自新文件计）。
- [183] 整组退役为存根回声（MC183-1..4 锁面随旧链删除；MC183-5 斜杠身份选中 / MC183-6 时间账迁入 [189] 续锁为 MJ189-7/8）；中段 ALL PASS 的 incl 清单仍含 [183]、不动。
- 新组 [189] MJ189-1..9：JSC 接线与版本断言、确定性 + SVG 度量（node 真跑生产 bundle 探针）、五文件零残留、归一化表驱动（宿主 swiftc 编生产提取码真跑 9 例 + 逐例幂等）、资产对账（VERSION 版本 + sha256 实算 + 构建拷贝块）、store 收口单点（entries 赋值恰一 + via=jsc + display 分键）、斜杠身份选中（迁入）、时间账 mathSettleMs=3000（迁入 + E17 改判）、块级同换 + 判读改判 + 普查锚改判。末行 ALL PASS 清单增 [189]。

## 门五 · 本地全验四账

### 账一 · 语料全量复跑

`rust/apps/ios/app/tests/mathcorpus/` 入仓（corpus.json 111 条 + expected.json + run_corpus.sh / run_corpus.mjs + probe_determinism.mjs）。跑法：归一化取生产源码（awk 提取 MomentMathEngine.swift 的 MathTexNormalize、宿主 swiftc 编 normtool、零复刻）；convert 取生产资产（vm 无头载入、em/ex = 16/8 与生产调用同值）。结果：**111 条 × 行内/块级两态，同渲 98 / 同败 10 / 变更 3、failures = 0（CORPUS ALL PASS）**——含全量双转字节确定性、方言普查（元素/路径命令/变换/fill/stroke 不出原生栅格子集）、结构墨量代理全 >0；3 条变更按门三定案承接（`&` 与 `a & b` 归一化后可渲、`\begin{align}` 增项可渲）。probe_determinism.mjs 单跑 DETERMINISM PASS。

### 账二 · 逐文件 primary 真类型检

本机 ~/ios-native 工具链（Swift 6.4.2）、build-app2.sh 的 COMMON 原参数、全 69 文件清单逐个 -primary-file 真编译（非 parse 级）：

| 文件 | 结果 |
|---|---|
| MomentMathEngine.swift | 零 error |
| MomentMathSvgRaster.swift | 首跑 3 处类型漂移（PenState 字段作 SvgPaint? 与 SvgPaint.parse/color 回 CGColor 不一致）→ 字段改 CGColor? 根治（消费点 setFillColor/setStrokeColor 本就 CGColor 口径）后复检零 error |
| MomentMathStore.swift | 零 error |
| MomentMathViews.swift | 零 error |
| MomentMdViews.swift | 零 error |
| MomentEditorModel.swift | 零 error |
| MomentDiagCoverage.swift | 零 error |
| MomentBridgeUITest.swift | 零 error |

### 账三 · 新断言组全绿 + 负对照恰红

- [189] 全组随 verify 全量跑（结果见账四）。
- 负对照（变异副本实测、生产文件未动，逐项恰红）：
  1. 归一化摘规则：alignEnvs 删 "matrix" → 表驱动恰红于 matrix 两例（NORM_TABLE_FAIL、其余例仍过）；
  2. 零残留回潮：store 副本尾加 `// WKWebView` → MJ189-3 计数 1 ≠ 0 恰红；
  3. 摘 ink 门：store 副本 `if ink > 0` → `if ink >= 0` → MD180-3 本体腿恰红；
  4. 时间账回退：UITEST 副本 mathSettleMs 3000 → 6000 → MJ189-8 腿恰红。

### 账四 · verify 全量对账

- 前置构建：build-app2.sh 本机全量跑通（69 遍全编 + 链接 + .app 组装 + 语言包与 mathjax 资产注入，日志账 objects ok / lang packs injected / mathjax asset injected (3.2.2)，产出 Moment-stage2.ipa 13,829,307 B 仅作本地构建证据、不出包）。本机原缺 /usr/lib/llvm-18 路径（脚本钉的 clang/lld 位置），以符号链接指回 ~/ios-native 工具链补齐后跑通；该路径在系统区、VM 回收后需重补，属本机环境账、非构建脚本问题（tree 侧路径原生在位）。
- verify_ios.sh 全量：**1065 ✓ / 0 ✗，ALL PASS（incl [65]…[189]）**。
- 总数对账：0.9.91 基线 1062 ✓；本线增减 = [189] 新增 9（MJ189-1..9）− [183] 退役 6（MC183-1..6，其中 5/6 以 MJ189-7/8 续锁计入新增侧）= 净 +3 → 1065 ✓，逐项闭合。
- 改判组全绿点名：J1-3、GS106-1、DT46-6（集合对账：目录集 == 每遍输入集 == primary 集，含新四文件）、DT46-7、TS95-1..7、MR176-1..6、MD180-3/6、DC181-1/2（23 模块双向对账含改判后的 md 条目）、[183] 存根回声在位、MJ189-1..9。

## 门四/门五收官状态

门四实现与门五本地全验四账齐（语料 98/10/3 零失败、逐文件真类型检零 error、新组全绿 + 负对照四项恰红、verify 1065 ✓/0 ✗）。生产配置无偏离（3.2.2 / AllPackages / fontCache=local / liteAdaptor 与 §0.4 逐项同值）；E0 数据层证据收官复跑无反证。停报主线：归组版（合流 main + tree 冒烟）与门六装机判读（§3.8 格：math_capture_probe 三格 → roundtrip 五路 + 闭合七格 → 普通语境格）。


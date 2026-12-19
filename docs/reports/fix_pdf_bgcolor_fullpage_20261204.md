# PDF/HTML 背景全页覆盖根治（fix_pdf_bgcolor_fullpage_20261204）

> 状态：证据层记录——本线定因与修复的落码账，形成于落码时点；装机判读以 §八确认清单为准，现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

- 线别：背景全页覆盖根治线收官复核与交付（前线落码未交账终局、主线抢救 WIP 提交 49508891；本线逐文件复核 + 缺口补齐 + 全验证后成笔）
- 分支：fix/pdf-bgcolor-fullpage-20261204（基点 b50accca）
- 用户令沿革（2026-12-04）：16:29 默认/自定义背景**色** PDF 半白实报 → 16:31 背景**图**短篇同病、「只有小暑前这篇正常」→ 16:36 HTML 同病、统一收敛根治 → 16:41 问题矩阵钉死 + 红线十条逐条绑定 → 16:44 覆盖不全就加（Diag 与桥探针同令）→ 16:47 测试测不出的面全面逐一通读完整相关代码、从代码层定因根治
- 总判据（12-03 定案、16:34 重申）：导出 = 当前编辑页状态一比一；编辑页背景铺满整页，导出两格式两形态必须同然

## 一、问题矩阵（用户 16:41 钉死）

| 面 | 背景图 | 自定义色 | 默认色 |
|---|---|---|---|
| HTML | ✗ 止于内容尾 | ✓ 正常 | ✓ 正常 |
| PDF | ✗ 短篇半白 | ✗ 短篇半白 | ✗ 短篇半白 |

唯一全正常基线 = 长篇《随手记｜小暑前》（内容高 612x6800 ≥ 页框高、病不现形）；其余文档不得当正常参照。

## 二、代码层故障清单（全面通读定因，文件/行号级）

通读范围：MomentExportHtml / MomentExportStyles / MomentExportContext / MomentExportPdf / MomentExportChrome（背景层装配）/ MomentBridgeExportProbe{,Pdf,Fixture} / MomentDiagCoverage + 全部消费方（编辑页导出 MomentEditorModelDragExport、多选 MomentHomeMultiSelect、场景 MomentBridgeScenariosWrite）。

- **C1 · PDF 色形态绘画盒止于内容高**（原病主犯）：旧 `MomentExportStyles.swift` @media print 段以壳规则 `body:not(:has(.export-bg)) .moment-export-shell{background:var(--page-bg)}` 任纯色绘画者——壳盒高 = 壳内容盒（padding 24/40 + 内容），页框高于内容时壳以下无绘画者。0.9.112/0.9.113 装机 pdf_bg_color 恒红即此（PR234-9 锁齐而真值未变）。
- **C2 · 图层包含块 = 内容盒**（PDF/HTML 图形态同根）：旧 `.moment-export-page{position:relative}`（Styles:181 旧形）无任何高度定义，`.export-bg{position:absolute;inset:0}` 贴的即内容盒——图高恒等于内容高；长篇内容高 ≥ 页框高故不现形、短篇现形，与用户矩阵逐字吻合。
- **C3 · 纸面一次估计 + 堆叠尾段无绘画者**（PDF 全形态几何面）：旧 `MomentExportPdf.swift` render 以屏面实测 contentSize 一次定纸面（+2pt）；打印布局高与屏面实测无恒等保证（print 段 shell padding 24/40、break-inside 推移均可增高）→ 格式化器报多页 → 旧形逐页堆叠出件，绘画域（内容盒，见 C1/C2）不及堆叠总高，页间带与尾带无人绘画。
- **C4 · HTML 色面无病的原因不在导出侧**：浏览器对 body 背景做画布传播、自动铺满视口——HTML 色面（含自定义色）正常是浏览器兜底的结果；图层无此兜底、止于内容尾即全貌。修法不得依赖此兜底去动色面（矩阵：HTML 色面不许乱动）。
- **C5 · 合并 PDF 尾段无绘画者**：旧 mergedDocument 各 section 内联底色只盖各自内容盒；末篇之后至页框底的文档级尾段无主，body 色打印面不传播（与 C1 同根）。屏面因 C4 兜底无病。
- **C6 · 背景图未解析静默降级**（覆盖盲区）：`MomentExportContext.swift` build 旧形——bgImageFileId 在位但文件收集缺失时 bgImageDataURL 恒 nil、零记行，形态自「图」无声退「平色」，定因无账。
- **C7 · 纯色形态上下文侧无记行**（覆盖盲区）：build 旧形只有图形态落 `EXPORT bg` 行；默认/自定义色形态的形态判定与有效底色落值（pageBgCSS）无任何记行，历次定因只能靠探针众数反推。
- **C8 · 探针量测盲区**：旧 pdf_bg_color 以全页众数判读——只给份额、不定位页底；探针三制夹具皆长/高内容，短篇形态（用户实报原形）无夹具、无检查；HTML 屏面只有字符串级在位检查（html_bg_image_layer），几何面无检测路。
- **C9 · WIP 缺陷（收官复核抓获）**：① `MomentDiagCoverage.swift` 导出条目 files 清单被 WIP 误加重复条目（MomentExportContext.swift 原已在册）——已清零；② `MomentBridgeExportProbe.swift` htmlBgFillChecks 的 ck 参数被异步量测闭包捕获未标 @escaping——真类型检首跑实红、已修；③ WIP 的 PdfMaker 收敛循环无无进展守卫——若 numberOfPages 不随 paperRect 刷新（陈旧读），页高连乘可产出比基线更坏的巨页几何——已加守卫（见 §三）。
- **C10 · 行为变化点名**：合并 PDF 篇间 8px 间隔带的绘画者由「无（露白）」变为合并包装层（末篇色）；合并 HTML 屏面呈现零变化（包装层无屏面规则、section 仍同级相邻、+ 选择器照旧命中）。

## 三、根治形态（快照构造单点收敛，禁分面补丁）

1. **绘画者收敛单点**：背景唯一绘画者 = `.moment-export-page` 包装层本体（Styles:181）——`background:var(--page-bg)` 直画底色、`.export-bg` 贴同一盒画图，色/图同构；旧壳规则删净（verify PR234-9 零残留断言）、`--page-bg` 保留为画源单点（单篇根声明唯一定义点，MomentExportHtml.swift document)。
2. **绘画域 = 画布全域、与内容高解耦**：屏面 `.moment-export-page{min-height:100vh}`；打印面 `html,body{height:100%}` 高度链 + `.moment-export-page{min-height:100%}` 取页框高（Styles:262）。HTML 色面零改动——body 内联色与包装层同值同源、屏面呈现等价，包装层只补图层一直缺的视口域。
3. **纸面收敛**（MomentExportPdf.swift:176-262 render）：纸面以落定实测起步，格式化器报多页即按页数放大纸面重排至单页（有界 3 轮）——纸面 ≥ 打印内容高、绘画域 = 页框由构造恒立；**无进展守卫**：放大后页数纹丝不动即回落基线几何走旧堆叠出件（收敛失败的行为下限 = 旧形态、不误报失败、不产巨页）；原始页数以 `rawpages=` 入渲染记行供装机判读收敛是否生效。
4. **合并尾部绘画者**（MomentExportHtml.swift:87/106/121-123）：分段外加 `.moment-export-merged` 包装层，仅 @media print 消费 `min-height:100%;background:var(--merged-tail)`，值 = 末篇有效底色（根声明单点）；屏面零规则、零呈现变化。
5. **自绘面分工不变**：本线只修格式化器路径（现行生产面）；自绘阶段二落地后由其逐页填底接管，两面不叠加维护。

## 四、覆盖补齐成账（用户 16:44 令，盲区当线补齐）

Diag 记行新增/扩充（均已登记 MomentDiagCoverage 导出条目锚集与 decision 集）：
- `EXPORT ctx form=<image|color|default> bg=<有效底色> dark= cols= missing=`（MomentExportContext.swift:217，构建单点、两入口三格式共用）——补 C7
- `EXPORT bg missing fid=`（MomentExportContext.swift:187，error 级）——补 C6
- 渲染记行加 `rawpages=`（MomentExportPdf.swift:255）——纸面收敛判读锚
- `EXPORT pdf bgshort` / `EXPORT pdf mergedbg` / `EXPORT html bgfill` 三条探针判读行（失败分支同落行，不再有「成功行在位、普查行全无」面）

桥探针新增 13 项检查（短篇形态从此有检测路，补 C8）：
- `pdf_bgs_{light,dark,custom,image}_{made,bottom}` ×8：短夹具四形态（Fixture:152，内容高 ≈450pt 量级 + 标准页框）页底带三行 ×12 列采样 ≥65% 对账有效底色/面纱合成期望
- `pdf_merged_{made,bottom}` ×2：两微篇合并（Fixture:197）页底带对账末篇底色
- `html_merged_sections` ×1：合并组装字符串级（包装层 + 两分段 + 末篇底色在位）
- `html_bgfill_{color,image}` ×2：612×1000 高视口实测包装层/背景层几何（Probe:567；量测器 10s 超时落红不挂起）

静态锁：PR234-14（矩阵检测路）/ PR234-15（纸面收敛 + merged-tail）/ PR234-16（覆盖补齐记行）新立；PR234-9 / PR234-11 按新构造改判（壳规则零残留断言入锁）。

## 五、红线十项逐条交代

1. **改前通读**：落码前通读导出全链 9 文件 + 全部消费方（§二通读范围），原设计意图（快照复刻、单长页纸面、合并分段保真）先行确认再动。
2. **行为等价为底线**：判据 = 编辑页一比一；HTML 色面零改动、长篇形态零改动、合并屏面零改动；唯一行为变化 C10 已点名（8px 带、由白变末篇色、属向编辑页语义靠拢）。
3. **根治不打补丁**：断点收敛于快照构造单点（包装层绘画者 + 画布域定义 + 纸面收敛），无一处按格式/形态在消费方局部绕。
4. **拒绝上帝文件**：改动按作用分置既有 9 文件、无新文件需求；行数账——ProbePdf 899 / Probe 677 / Fixture 442 / 其余皆 ≤800，SZ216 千行锁内（ProbePdf 余量 101 行、再加检查先拆分）。
5. **复用优先、替换果断、尾巴清零**：f88b 的 absolute 包装构造复用为绘画者本体；PR234-9 已证伪壳规则直接删除（grep 零残留、锁断言守）、不留兼容层；--page-bg 变量保留为画源单点而非双轨。
6. **即时沉淀**：本报告即当线沉淀；DOCS 索引同批重生成。
7. **数据四维**：见 §六。
8. **断言红线**：机制断言（绘画者单点/画布域双面/壳规则清零/收敛迭代/记行锚）+ 负对照（壳规则回潮即红、合并文档定义 --page-bg 即红、图层 fixed 回潮由 PR234-11 守）；判读以真机实篇为准、静态绿不冒充（§八清单）。
9. **诊断全覆盖**：§四成账——形态判定（ctx 行）、降级（bg missing 行）、几何收敛（rawpages）、探针三面判读行（失败同落行）；非事件可由 Diag 读出断点。
10. **等待有界 + 停滞必报**：探针新增量测自带 10s 上限落红收口；本线各验证段均设超时（静态 280s / 类型检逐文件），无无界等待。

## 六、数据四维逐项

- **实时性**：导出恒取点击时刻经 ExportContextBuilder 单点构建的当前页面真状态（形态/底色/背景图同刻解析），无缓存旧值面。
- **准确性**：所画底色 = pageBgCSS 落值（与编辑页 MemoBackgroundLayerView 同序三级：图 > 色 > 默认、同令牌解析）；探针期望色与 ctx 落值逐值对账、图形态与生成面同式合成。
- **完整性**：绘画域 = 画布全域（视口/页框），内容高不再截断绘画；纸面收敛保证内容零丢失（收敛失败回落堆叠、内容面下限 = 旧形态）；合并逐篇底色不压平（--page-bg 不入合并根、尾部色只取末篇）。
- **可靠性**：收敛有界（3 轮）+ 无进展守卫 + 基线回落，失败确定性；全部决策点 Diag 有账（§四），探针失败分支同落判读行。

## 七、验证账（本机段）

- `verify_ios_static.sh`：**STATIC ALL PASS**（含 PR234-9/11 改判、PR234-14/15/16 新锁）——WIP 原样首跑亦全绿（其静态锁与落码同批自洽），故静态绿不作 WIP 正确性证据、以类型检与通读为准。
- 改动 8 个 Swift 文件以 build-app2.sh 原参数逐个 primary 真编译：**8/8 零 error、.o 皆产出**；首跑抓获 WIP 真错 1 处（ck @escaping，C9②）修复后复检通过。
- `verify_ios_merge_gate.sh`：见本线交账戳（提交后跑、戳随交账给出）。
- 证据分级：C1–C8 定因为代码构造层 **proven**（通读 + 历代装机实报互证）；打印面 % 高度链解析与 numberOfPages 随纸面重排的刷新语义为 **inferred**（UIKit 内部语义、本机不可证）——已以无进展守卫把该不确定性的最坏后果钳回基线，装机以 `rawpages=` 读数 + 页底采样判读（§八）。

## 八、装机确认清单（确认清单而非发现清单）

装机后桥跑 export_probe 一趟 + 用户实篇各一，逐项判读：
1. 探针 `pdf_bgs_light/dark/custom/image_bottom` 四项全 ✓（match ≥24/36 量级、阈值 65%）；Diag 四行 `EXPORT pdf bgshort variant=* made=1`。
2. 探针 `pdf_merged_bottom` ✓ + `html_merged_sections` ✓；`html_bgfill_color/image` ✓（pageH ≈ innerH、bgH ≈ pageH）。
3. Diag `EXPORT pdf render` 各行 `rawpages=` 在位：短篇形态应为 rawpages=1 或收敛后 pages=1；若 rawpages>1 且 pages=rawpages → 收敛未生效（守卫回落），按 C3 几何面回主线分流、不作本线已愈判读。
4. 用户实篇：《装修踩坑清单》默认色 PDF 页底满色、换自定义色再导一趟、换背景图再导一趟（三形态短篇）；同篇 HTML 导出浏览器打开、背景图满视口；《随手记｜小暑前》长篇回归（色/图满页如旧）。
5. 多选合并导出两短篇：PDF 尾段为末篇底色、无露白。
6. 旧红项回归：pdf_bg_color 应转 ✓（众数回有效底色）；pdf_bgimg_*（671d 线口径）与 pdf_long_* 不因纸面收敛回退。

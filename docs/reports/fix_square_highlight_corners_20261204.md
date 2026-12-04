# 直角高亮全面排查根治（fix_square_highlight_corners_20261204）

用户 2026-12-04 09:23 原生真机截图实报：多选态下已选文本卡背后垫了一层浅蓝矩形高亮，矩形四角为直角、突出于胶囊卡圆角之外（红勾标记处在卡片左上）。本线定因先行、双端普查、根治落码；全量验证归合流批，本报告为定向验证账。

## 一、定因（原生，proven · 读码闭合）

- 首页多选行尾修饰器两处（`MomentHomeMultiSelect.swift` 的 `MultiListRowTail` 与 `MultiGridCardTail`）以裸 `Color` 作 `.background(...)` 呈现选中底：`store.selection.contains(memo.id) ? T.accent.opacity(0.08) : Color.clear`。
- 裸色层没有形状：`Color` 视图按宿主帧矩形填充，四角恒直角。该 background 挂在行尾组合视图上、位于卡面（`GlassCard`）之外；卡自身的 `clipShape` 只裁卡子树，管不到这层外挂背景——于是浅蓝矩形以整行帧出角，突出于卡面圆角（列表行卡 `Radius.cardL` 32 / 网格方卡 `Radius.grid` 26）之外，与用户截图逐项吻合（左缘与上下角皆直角、色为 accent 8% 淡蓝）。
- 全仓 grep 证实：以裸色三元式作选中底的写法仅此两处（`accent.opacity(0.08)` 字面原共 2 处、均在本文件）；不是逐面散布的通病，是多选行尾一处形态写错、两形态（列表/网格）各复制一份。

## 二、双端普查（选中/按压/高亮类背景面逐项量「高亮形状 vs 宿主表面半径」）

### 原生

| 面 | 呈现机制 | 形状 vs 宿主半径 | 结论 |
|---|---|---|---|
| 多选选中底（列表行/网格卡） | 裸 Color background 挂卡外 | 矩形 vs 卡 32/26 | **缺陷本体，本线根治** |
| 回收页选中态 | 仅勾选图标、无底色面 | 无面 | 无此问题 |
| 编辑页块行底 | `RoundedRectangle` 形状面 | 同心（块半径口径） | 合格 |
| 跨块选区高亮（xsel） | 形状面 | 同心 | 合格 |
| 原子块选中描边 | 描边形状 | 随块半径 | 合格 |
| 拖拽拾起框 LiftFrame | `glassCard(radius: Radius.lift(face:))` | 视觉面半径 ⊕ LIFT_INSET 同心族 | 合格 |
| RowPressStyle 按压面 | `RoundedRectangle` 按压面、调用点按宿主给半径 | 同心；radius 0 用法在带 clipShape 的卡内、由父级裁切 | 合格 |
| 首页 pressing | 仅 `scaleEffect 0.98`、无面 | 无面 | 无此问题 |
| 搜索 | 过滤式列表、无命中高亮面 | 无面 | 无此问题 |

### Web

| 面 | 呈现机制 | 形状 vs 宿主半径 | 结论 |
|---|---|---|---|
| 多选选中态 | 卡本体 `box-shadow: inset 0 0 0 2px var(--color-accent)`（base.css，选择子覆盖 `.img-card`/`.list-item`） | inset 描边画在卡自身边框盒内、随卡 `border-radius`（--radius-32）成形；wrapper 无背景层 | 合格（探针锁，见四） |
| pressing 充能面 | `filter: brightness(...)` + 充能帧，无背景面 | 无面 | 无此问题 |
| 拾起框 `.mn-lifted::before` | `--mn-lift-r`（视觉面半径 ⊕ inset） | 同心 | 合格 |
| slash-row hover/selected | 背景落元素本体、元素自带 `border-radius: var(--radius-14)` | 同径 | 合格 |
| `.block:hover` 填充 | 宿主即矩形行盒 | 半径 0 = 宿主半径 0 | 合格（同径） |

结论：缺陷为原生单点形态错误；Web 无同型缺陷，Web 侧交付为普查结论 + 防回潮探针/锁（不虚报改码）。

## 三、修法（根治）

原生（分支 `fix/square-highlight-corners-20261204`，基点 release/0.9.108 尖 289de701）：

- 新增选中底单点 `SelectionTint: ViewModifier`（`MomentTokens.swift`，与 `GlassCard`/`EditStroke` 同族同文件）：选中时以 `RoundedRectangle(cornerRadius: radius).fill(T.accent.opacity(0.08))` 作 background，未选中不落任何层；`View.selectionTint(_:radius:)` 门面。半径由调用点按宿主面令牌传入——与 `glassCard(radius:)` 同口径，禁逐面写死。
- 两调用点改走单点：列表行 `radius: Radius.cardL`（与行卡 `.glassCard()` 默认半径同值）、网格卡 `radius: Radius.grid`（与方卡 `.glassCard(radius: Radius.grid)` 同值）。裸色三元式两处清零；`accent.opacity(0.08)` 字面全仓收敛为单点 1 处。
- 结构口径：高亮仍是 background 层位（不改行布局、不动卡右移让位 +32 机制），但形状由矩形改归宿主面同心圆角形——缺陷的根是「无形状的裸色层」，根治即给该层唯一的形状单点，而非逐面套圆角补丁。

Web（分支 `fix/square-highlight-corners-web-20261204`，基点生产尖 8ac1bc6a）：无代码缺陷，落防回潮资产——几何探针 `tests/probe_selected_highlight.mjs` + verify_rustweb §69 锁（本线原取 §67，合流批四按 §65–§69 重排）+ run_all 登记。

## 四、验证账（定向；全量归合流批）

原生：

- 机制锁 [223] SH223（`verify_ios.d/11-g200-g217.sh`，组号避开 0.9.109 分支已用 [222]、合流不撞号）：SH223-1 单点本体（圆角形填充 + `if selected` 守卫先于填充 + 门面在位）；SH223-2 两调用点半径令牌（cardL/grid）；SH223-3 半径同值对账（GlassCard 默认 cardL、方卡 grid 在位）；SH223-4 负对照锁（`accent.opacity(0.08)` 字面全仓恰 1 处、多选文件无三元裸色形态）。
- 负对照实跑：未修复树（0.9.108 基线）恰红 SH223-1 body/facade、SH223-2 list/grid、SH223-4 两项；半径改错令牌（Radius.panel）恰红 SH223-2 list；摘 `if selected` 守卫恰红 SH223-1 body——量法咬得住缺陷本体与两种回潮形态。
- `verify_ios_static.sh` 修复树实跑 STATIC ALL PASS（含 [223]）。
- 真类型检：改动两文件以 build-app2.sh 同款参数逐个 primary 真编译（06-media-math 遍 MomentTokens / 07-editor-lib 遍 MomentHomeMultiSelect，本机兜底机位——tree 正忙 0.9.109 冒烟重跑、不抢串行令牌，参数与构建同款不降格）：均 exit 0、零 error、.o 产出。

Web：

- `probe_selected_highlight` 本机实跑 ALL PASS：已选卡四角 computed 逐角 32px；box-shadow 为 `rgb(0, 122, 255) 0px 0px 0px 2px inset`（图卡/文本卡同）；wrapper 背景透明；像素逐角采样——已选卡四角弧外像素与页面底色 maxΔ=0（直角高亮零检出）、顶边中点环内像素为纯 accent（描边贴弧在位）、未选卡无描边；负对照缺陷克隆（卡后直角淡色垫层）四角被检出 minΔ=18 ≥ 8，量法有效。
- §69 锁正例过（本线当时节号 §67）；负对照（描边规则改 background 垫层）恰红两项。

未检面（如实登记）：原生像素级逐角终判（已选卡四角与卡面同心等径、直角像素零检出、未选中无高亮层）须等合流组版装机后经桥/真机截图采样，与 0.9.109 装机待验清单同批执行；本线静态锁 + 同值对账锁的是机制与半径来源，像素终判不冒充已过。既有列表/多选探针回归归合流批全量。

## 五、四维交代

- 实时性：呈现为选中态的纯函数（`selection.contains` 驱动），状态变更即时收敛，无缓存/驻留层。
- 准确性：半径不新造值——列表行与网格卡分别取宿主卡面同一令牌（cardL/grid），SH223-3 对账锁同值来源，杜绝「高亮半径与卡半径各自演化」的脱钩复发。
- 完整性：缺陷形态全仓普查闭合（裸色选中底仅两处、已清零）；新单点外无第二处 `accent.opacity(0.08)`（SH223-4 计数锁）；未选中态不落层（守卫 + 负对照 C 锁）。
- 可靠性：三组负对照（未修复树/半径脱钩/摘守卫）+ Web 两组负对照（缺陷克隆像素检出/§69 垫层回潮）均按预期红；失败回落无涉（纯呈现层、无数据面）。

Diag 面：本改动为纯呈现形状修复、无新决策点；多选进入/切换的既有 Diag 记行不增不减，红线第 9 条无新增义务面。

## 五、合流与部署账（2026-12-04 批四回填，Web 防回潮面）

- 合流：本线 Web 面 098f3c40 以合流笔 ec9c75a0 入 deploy/web-merge-batch4-20261204，verify 节由 §67 重排为 §69（撞号让位）；Web 无产品码、wasm 增量归因零。
- 全量：probe_selected_highlight 在合流树与生产域各 ALL PASS 一次。
- 部署：随批四上线，生产戳 8c4edbb84a。终局报告见 docs/reports/deploy_web_merge_batch4_20261204.md。

# 更多/斜杠面板图标深色可视性根治（线 AT，2026-12-19）

> 状态：证据层线报告 · 适用端 iOS+Web · 最近核对 2026-12-19
> 结论状态：现行
证据层：代码层通读定因 + WCAG 对比度实算（常态/最坏界双背板）+ Web 真类名像素采样探针（负对照）+ iOS 模拟器景截图判读。真机终判留用户（192 包清单）。

## 结论

面板图标颜色链定因在令牌层：深色图标令牌与浅色同值（accent/purple/danger 明暗同值、弱字形 0.45 稀释），在深色玻璃面亮内容透出合成底上对比度跌破图形元素 3:1 下限。根治为面板图标令牌族深色提亮一档（同色相族、只提明度），双端同值同账；面板结构与交互不动。修复后深色两背板景逐图标采样对比度全 ≥3.0（探针 ALL PASS，含负对照）。

## 定因（代码通读 + 量测）

面板面为浮层玻璃档：Web 深色 `--glass-overlay-bg: rgba(28,28,30,0.84)` + blur，iOS `OverlayCard` 系统玻璃/回退合成同档。图标前景令牌（修复前）：

| 图标面 | 令牌 | 深色值 | 常态深底（#1C1C1E） | 最坏界（玻璃压白背板 ≈ #404042） |
|---|---|---|---|---|
| 菜单/斜杠/双栏/导出徽章图标 | accent | #007AFF（明暗同值） | 4.24 | **2.58** |
| 背景行 palette | purple | #AF52DE（明暗同值） | 4.12 | **2.50** |
| 卡菜单删除图标/标题 | danger | #E0433A（明暗同值） | 4.08 | **2.48** |
| 菜单 chevron / 斜杠空态图标 | glassSubtitle×0.45（Web text-secondary×0.45） | #D8D8DE@0.45 | 3.50 | **2.78** |
| 禁用档（撤销/重做不可用） | 整行 opacity 0.3 | — | 1.44 | — |
| 导出 chevron | placeholderStrong | #C0C0C6 / Web #AEAEB2 | 9.40 / 7.69 | 达标，不动 |
| 导出返回钮 / 面板标题文 | textMain | #FFFFFF | 17.01 | 达标，不动 |

消费面普查（双端同账）：

- iOS：`menuItem` 图标（MomentEditorViewPanels.swift，更多菜单 5 项 + 卡菜单编辑/删除共用）、`twoPaneRow` 图标、导出徽章、背景底表（选中环/换图/加图行）、斜杠行图标与空态图标（MomentEditorMenus.swift）。附件选择为系统 confirmationDialog 无自绘图标，不在令牌面。
- Web：`.menu-icon` + layers.rs 七处显式 stroke、`.slash-row-icon`（currentColor 走 `--editor-menu-icon-color`）、`.editor-column-mode-icon`、`.export-badge`、`.menu-chevron`/`.row-chevron`、`.slash-empty-state > svg`、`.bg-dot.sel` 边、`.menu-item.danger .menu-title`。
- 背景底表色点对勾保留 accent：对勾面为浅色色点本体（双态恒浅），accent 对色点约 3.11:1 达标；提亮档对色点反而降至约 2.19:1，故不随面板令牌。

## 修复（令牌层单点）

新增面板图标令牌族（iOS `T.panelIcon*` / Web `--editor-menu-icon-color` 深色档 + `--panel-icon-*`，双端逐值同账）：

| 令牌 | 浅色 | 深色 | 深色最坏界 | 深色常态 |
|---|---|---|---|---|
| panelIcon / --editor-menu-icon-color | #007AFF（恒 accent） | #409CFF | 3.65 | 6.01 |
| panelIconPurple / --panel-icon-purple | #AF52DE（恒 purple） | #C77DFF | 3.85 | 6.32 |
| panelIconDanger / --panel-icon-danger | #E0433A（恒 danger） | #FF453A | 3.04 | 4.99 |
| panelGlyphMuted / --panel-glyph-muted | #68686D@0.72 | #D8D8DE@0.72 | 4.63 | 6.77 |

- accent/purple/danger 本体不动：accent 兼实色填充面（白字对比由深值保障），面板图标与填充面分工，避免全局提亮伤填充面。
- 弱字形 alpha 双态 0.45→0.72：浅色旧值白底约 2.0:1 同低于下限，一并提至约 3.9:1，仍弱于正文保层级。
- 禁用档整行 opacity 0.3→0.45：深色图标对比约 1.4→2.2:1，与常态（≥3.65:1）仍分档可辨；WCAG 对禁用元素无下限要求，此档为可视性优化。
- 消费面改引新令牌：iOS menuItem/斜杠行/双栏行/导出徽章/底表三处/chevron/空态图标；Web .menu-icon 颜色、layers.rs 七处 stroke、导出徽章、危险标题、chevron 两处、空态图标、色点选中边。

## 验证

- 新探针 `tests/probe_panel_icon_contrast.mjs`（L2 入册 l1_manifest）：真实类名 harness（菜单/导出/斜杠/卡菜单/底表色点），面板底走 `--glass-overlay-bg` + backdrop-filter 真合成，两背板景（黑根底常态 + 白背板最坏界）逐图标像素采样。断言锁行为：深色两景逐图标 ≥3.0（区间判据，不锁精确色值）；浅色白背板同账 ≥3.0；禁用档弱于常态且 ≥1.5；负对照压回旧令牌值须 <3.0 且降幅 ≥0.3（实测 2.58/2.50/2.48/2.48，量法咬住），清除后回 ≥3.0。结果 ALL PASS。
- 静态锁 verify_rustweb §123：令牌深值最坏合成对比由值实算 ≥3.0（不锁字面色值）、iOS/Web 深值同账、消费面单点与旧形态零残留、探针入册。
- 同景图：`~/workspace/your_files/more-panel-contrast-20261219/`（web-dark-before/after、web-light-after；iOS 景 panel-menu-dark/panel-export-dark/panel-slash-dark/panel-menu-light 入 sim_scenes.tsv 截图判读，亮备忘底最坏界同景）。
- 门禁：verify_rustweb、verify_ios_static、verify_docs 合批（见合入账）；Web 合入即部署 verify_live。

## CI 账（2026-12-19 22:3x 定因）

- 首轮 `50496490918` build 红：AO 景 `largeChecks` ck 闭包缺第三参（main `50491594016` 同红，AO 合入未过 build），本线补参（`6d4e64bb`）。
- 次轮 `50497008885` build 过、scenes 红三组定性：①`md_title/md_bom/md_large_bom` 真红——core 恒出 BOM（Rust 侧 FFI 测试实证），但 UniFFI Swift 提升 `String(bytes:encoding:.utf8)` 被 Foundation 解码吞首 BOM，iOS 落盘字节实际无 BOM（AO 修复在 iOS 未达文件）；根治于平台门面单点恢复 BOM（`d68004fe`），文件写 `.utf8` 保留 FEFF 字节。②`pdf_todo_*` 三项为 191 已登记景层假红（`docs/ci-false-red-registry.md` 期限 2026-12-26），非本线引入。③`bridge-uitest-enter-split`「tail tv unavailable」：focus/caret 前置断言全过后尾文本视图查找失败，与本线改动面无交集，待复跑分性（main `fc255d22` 同景绿）。
- 复证轮：dispatch `50499416841`（显式 audit 四 panel 景+export-probe+enter-split）——panel 四景出图判读通过（深色菜单/导出/斜杠图标清晰、禁用档分档可辨，图落 `more-panel-contrast-20261219/sim-iphone-panel-*.png`），enter-split 同码 PASS（前红为景层抖动）；push `50500321369`（BOM 修复码）md 三项全过，余红仅 pdf_todo 登记假红三项。本地门禁：verify_rustweb ALL PASS（含 §123）、verify_ios_static ALL PASS、verify_docs 全绿、探针 `probe_panel_icon_contrast` ALL PASS。合入 main `2906af32`（2026-12-19 23:0x）；Web 部署与 verify_live 待父代理执行（见收口回报）。

## 边界登记

- 浅色玻璃压纯黑内容背板景（合成约 #CCCCCC）accent 约 2.50:1 为既有形态：浅色令牌值本批逐值不变，浅色典型背板（根底 #DAE3F0/白卡）≥3.9:1；探针该景只记不判。
- 选中工具栏/格式面板不在本批范围（用户点名面为更多面板+子面板+斜杠面板）；其图标走 accent 同族，如需同账另行点名。

# 1.3.8 合流账（2026-12-17，build 189）

> 状态：证据层历史记录（release 报告）· 适用端 iOS（Web 同树部署另账）· 最近核对 2026-12-17

合流树 merge/1.3.8，基线 main 9030652c。营销版本 1.3.8、build 189。

## 合流内容

- 线 H 背景色回默认根治（fix/ios-editor-bgcolor @ e8af5491）：定因为线 D 清链误清备忘背景层底色，背景层加标识豁免清链；H 侧同步生效修复退役，留 Diag 双行与渲染断言（bg-color-hold 景）。
- 自验批（verify/selfbatch-1217 @ 9738bf63）：深色三项、头像长按、S1 导出失败探针、Duo/iPad 模拟器+代码层交叉验证（含 iPad 横屏空态揭示修复）、清链豁免同树对账。
- 线 G 卡片空白建行避让根治（fix/ios-card-blank-avoid @ 1bf77680）：段首基线认字形中心单源+动画后落点复检（kb-card-blank 景）；Web 同组合探针 probe_card_blank_kb 入册。
- 线 L 导出下沉 A（feat/export-sink-a @ f4226103）：HTML+MD 导出全下沉单源形态（§89 改判）。
- 线 M 首页网格二列（feat/grid-2col @ e3840fad）：600–767 宽二列（home-grid-cols 景）。
- 线 X 编辑面七项尾巴（子线直取最新提交，父线汇总职责由合流线承接，逐项状态见下表）。
- 门禁三线：线 I B1′/B2′ 省时变体落码（gate/b1b2-variant @ 114d4188）、线 J B4 同景图 D6+B5 包内核对 ARTIFACT [265]（gate/b4b5 @ 3e93dc00）、线 K B3 L1 src 全域化（gate/b3-src @ ee30f852，iOS/Web 双端普查锁）。
- 线 P 光标落点双异常根治（fix/web-caret-landing @ 6f586f66）：Web 方向键导航纳入 md 预览段+替换终点段首归一（probe_caret_landing 入部署必跑档、§121 锁）；iOS 同病三面归一+方向键入预览段按向落点（linex-c2 案7/案8、CARETLAND 锁）。Web 生产部署随合流入 main 后执行。
- 合流树工程账：SZ216 拆分（MomentHomeGridEmpty、MomentEditorPanelFocus、MomentEditorRunSig、MomentScalarGrapheme、MomentEditorMdPreviewMap、MomentMdTextGroupView、MomentMdPreviewView、MomentEditorModelMdEnter 等分册，纯搬移零行为变更）、构建遍锚 233→247、SCALAR [266] 归 TREE 宿主真跑、MDPREV [267]、DD211 src 普查随合流补齐 G/C2 新增 L1 记行点、CI 构建步 pipefail 防 tee 掩红、SimHomeGrid 跨文件调 openHomeManyScene 去 private。

## 线 X 七项逐项状态

| 项 | 内容 | 子线 | 状态 |
|---|---|---|---|
| 1 | 浏览斜杠快照陈旧 | 路 A @ b1e02893 | 已根治入包（SLASHBRW 锁+linex-a 景） |
| 2 | 物化原子内塌陷 | 路 A @ b1e02893 | 已根治入包（MIXMAP 锁+linex-a 景） |
| 3 | scalar/grapheme 混算 | 路 B @ 5aa3ee62 | 已根治入包（ScalarGrapheme 单点+SCALAR [266] 宿主真跑+linex-b 景；CI 49976627708 红判别为景判读缺陷、产品无误，5aa3ee62 修景） |
| 4 | 面板保存不夺焦 | 路 C1 @ 6287d87e | 已根治入包（PanelFocus 单点+closePanel 先夺焦/下一拍重试+PANELFOCUS 锁+linex-c1 景） |
| 5 | MD 预览点按恒段尾 | 路 B @ 5aa3ee62 | 已根治入包（mdPreviewSourceCaret 映射单点+MDPREV [267]+linex-b 景） |
| 6 | 粘贴/撤销跨段截断 | 路 C2 @ a3d3c1d7 | 已根治入包（跨段选区恢复投递序+列表项文本单元判据+SPANPASTE 锁+linex-c2 景） |
| 7 | handleLayout 属性级陈旧 | 路 C1 @ 6287d87e | 已根治入包（RunSig 影子账对账+ATTRGEN 锁+linex-c1 景） |

caret 高 26 不随字号、斜杠令牌撤销粒度两项为待裁定项，不在本包范围。

## 同景图账（B4，verify_docs D6 机器核对）

同景图账：线 P 光标落点 `~/workspace/your_files/web-caret-landing/`（修复后：A-mdnext-typed.png、A-mdup-typed.png、A-mdedge-landed.png、B-drag-pasted.png、B-enter-entered.png、B-single-pasted.png；修复前证据为负对照日志落点账，见 fix_web_caret_landing_20261217.md）。其余线同景图指针出包门达成后回填。

## 验证

（出包门达成后回填：静态整档、tree 真编译、Web 整档、CI 固定包 run 号与景判定、IPA 字节数与 sha256、包内核对 [265]、同景图指针。）

未验项：真机终判全部未报——卡片空白建行上推（caret reveal 终局 caretBottom≤kbTop-41）、背景色 8 色保持与重进保持、避让三路全账、头像长按换图、深色+降低透明度、搜索久置首点与旋转手感、S1 export_fail_probe 真机实跑、线 X 七项真机手感（斜杠浏览/物化/预览点按/跨段粘贴撤销/面板保存）、Web geom-settle Safari 三点、iOS 27 面（Siri/Shortcuts/Foundation Models）。Duo/iPad 按 2026-12-17 裁定以模拟器+代码层交叉验证为准，不列真机终判。

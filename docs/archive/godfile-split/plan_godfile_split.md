# 上帝文件拆分总图（plan_godfile_split）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


对象：`rust/apps/ios/app/MomentApp.swift`，基线 d4447e7（0.9.72）时 26,289 行，
为全仓最大单文件。AGENTS.md 红线④「拒绝上帝文件、按作用分类独立成文件」
的渐进执行计划：逐批整段外拆、每批纯搬移零行为变更，拆完一批验一批。
既有先例模式（MomentImageFace / MomentCappedScroll / MomentFontFactory 等）：
新文件按作用命名 `Moment<作用>.swift`，build-app2.sh 全遍登记（每遍次级
输入 + 自有 primary 遍产出 .o + 主链接行），verify_ios.sh 立文件变量
（如 `$FACE`/`$CAPF`）供取段锁引用，构建计数锁随文件实数改判并注沿革。

## 一、基线结构普查（行号 = d4447e7 的 MomentApp.swift）

| # | 段 | 行 | 行数 | 目标文件 | 风险 |
|---|----|----|------|----------|------|
| 1 | 文件头 + Clock | 1–61 | 61 | 留 MomentApp.swift | — |
| 2 | BlockState | 62–406 | 345 | MomentLibrary.swift（与 4 同批） | 中 |
| 3 | MemoItem + BootMode | 407–448 | 42 | MomentLibrary.swift | 中 |
| 4 | Library | 449–2692 | 2,244 | MomentLibrary.swift | 高 |
| 5 | Marks | 2693–3015 | 323 | MomentMarks.swift | 中低 |
| 6 | EditorTextView + BlockTextView | 3016–4034 | 1,019 | MomentEditorText.swift | 中 |
| 7 | MediaDecode + AnimImageView + ImageLoader + imgToneHex | 4035–4548 | 514 | MomentMediaDecode.swift | 中 |
| 8 | ZoomableImageView + ItemImageView + ImageBlockView + 选图器族 | 4549–5181 | 633 | MomentImageViews.swift | 中（冻结，见三） |
| 9 | Fmt | 5182–5244 | 63 | MomentDiag.swift（随 11）或独立 | 低 |
| 10 | Diag 数据与日志（DiagLevel/DiagEntry/DiagArchive/ErrBadge/ErrBadgeOverlay/DiagLog/diagFiltered） | 5245–5905 | 661 | MomentDiag.swift | 中 |
| 11 | FlowLayout | 5906–5960 | 55 | MomentDiag.swift（随 10） | 中 |
| 12 | LangStore + Lang | 5961–6162 | 202 | MomentLang.swift | 中低 |
| 13 | DiagView + DiagLogPage | 6163–6942 | 780 | MomentDiagView.swift | 中 |
| 14 | ListBlockView | 6943–7011 | 69 | MomentBlockViews.swift（随块视图批） | 中 |
| 15 | SlashCmd + SlashCmds | 7012–7190 | 179 | MomentEditorModel.swift（随 16） | 高 |
| 16 | ImageTarget + EditorScrollState + EditorModel | 7191–11341 | 4,151 | MomentEditorModel.swift | 最高 |
| 17 | PdfMaker + ExportGen | 11342–11638 | 297 | MomentExport.swift | 低 |
| 18 | CardEditSheets | 11639–11722 | 84 | MomentEditorView.swift（随 20） | 高 |
| 19 | BlockRow | 11723–12652 | 930 | MomentEditorView.swift | 高 |
| 20 | EditorView（+ scalarPrefix） | 12653–14093 | 1,441 | MomentEditorView.swift | 高 |
| 21 | EditorHeaderView | 14094–15781 | 1,688 | MomentEditorView.swift | 高 |
| 22 | GalleryBlockView + GalleryTileDropDelegate | 15782–16103 | 322 | MomentBlockViews.swift | 中 |
| 23 | MusicPillView | 16104–16164 | 61 | MomentBlockViews.swift | 中 |
| 24 | Md 族（MdRender…MdPreviewView） | 16165–17335 | 1,171 | MomentMdViews.swift | 中 |
| 25 | CardBlockView | 17336–17770 | 435 | MomentBlockViews.swift | 中 |
| 26 | 视频族（VideoHolder/InlinePlayerView/VideoBlockView） | 17771–18032 | 262 | MomentVideoViews.swift | 低中 |
| 27 | 分享/附件族（ShareState/shareAttachmentFile/AttachmentRow/AttachmentBlockView） | 18033–18250 | 218 | MomentBlockViews.swift | 中 |
| 28 | ImgTextBlockView | 18251–18551 | 301 | MomentBlockViews.swift | 中 |
| 29 | 令牌与玻璃族（HeightCappedLayout/MediaGeom/T/UIColor 扩展/Radius/View 扩展/Glass 族/形状/按压样式） | 18552–19334 | 783 | MomentTokens.swift | 中 |
| 30 | MemoItem 首页派生扩展 | 19335–20226 | 892 | MomentHome.swift | 冻结 |
| 31 | DinoView | 20227–20303 | 77 | MomentHome.swift | 冻结 |
| 32 | AvatarHolder + AvatarView | 20304–20392 | 89 | MomentHome.swift | 冻结 |
| 33 | Notification.Name 扩展（头像） | 20393–20396 | 4 | 随 32 同步 | 冻结 |
| 34 | **WeatherService** | **20398–20903** | **506** | **MomentWeather.swift** | **低（第一步已落）** |
| 35 | 首页探针/页眉数学/消毒器（HomeScrollProbe/HomeHeaderMath/ScrollOffsetSanitizer） | 20905–21257 | 353 | MomentHome.swift | 冻结 |
| 36 | ListView（首页） | 21258–23475 | 2,218 | MomentHome.swift | 冻结 |
| 37 | 设置原子（CompactTitle/ChromeView/SectionHeader/BackupSectionTitle/SetRow/BackupRow） | 23476–23712 | 237 | MomentSettings.swift | 中 |
| 38 | SettingsView | 23713–24063 | 351 | MomentSettings.swift | 中 |
| 39 | BackupView | 24064–24593 | 530 | MomentSettings.swift | 中 |
| 40 | GesturesView | 24594–24694 | 101 | MomentSettings.swift | 中 |
| 41 | WeatherView | 24695–25069 | 375 | MomentSettings.swift 或天气二期并入 MomentWeather.swift | 低中 |
| 42 | LanguageView | 25070–25166 | 97 | MomentSettings.swift | 中 |
| 43 | ImagePageView | 25167–25385 | 219 | MomentImagePage.swift | 低中 |
| 44 | App 入口 MomentApp | 25386–25546 | 161 | 留 MomentApp.swift | — |
| 45 | 开屏族（NativeMomentSplash/SplashBandData/NativeFailureSplashIcon） | 25547–26289 | 743 | 不拆（见三） | — |

依赖方向（消费关系记账，同模块编译无 import）：视图族 → 模型/服务 →
令牌/工具，单向。搬移不引入新引用：迁出段的符号引用集与被引用集在
搬移前后恒等，是纯搬移的等价证据之一（另两项：段文本哈希一致、
verify 红集对账零新红）。

## 二、批序（风险升序，每批独立成笔、独立验收）

- **B1（本批已落）**：段 34 WeatherService → MomentWeather.swift。低。
- B2：段 17 导出族 → MomentExport.swift。低（verify 耦合：PdfMaker 提及
  4、ExportGen 0，逐点审计取段来源后落）。（已落，记录见四之三）
- B3：段 26 视频族 → MomentVideoViews.swift；段 43 ImagePageView →
  MomentImagePage.swift 可并入本批或紧随。低中。（已落，记录见四之四）
- B4：段 9+10+11+13 诊断族 → MomentDiag.swift + MomentDiagView.swift。
  中（DiagLog 提及 37 为全文件最高耦合之一：逐组改指取段来源；FlowLayout
  是 verify 两处段界地标，迁出须同步迁地标）。（已落，记录见四之五）
- B5：段 5 Marks → MomentMarks.swift；段 12 Lang 族 → MomentLang.swift。中低。（已落，记录见四之六）
- B6：段 7 媒体解码族 → MomentMediaDecode.swift。中（耦合提及 20）。（已落，记录见四之七）
- B7：段 29 令牌与玻璃族 → MomentTokens.swift。中（消费面最广的纯值/
  修饰器面，搬移本身低危，但断言面广，单独成批）。（已落，记录见四之八）
- B8：段 24 Md 族 → MomentMdViews.swift。中。（已落，记录见四之九）
- B9：段 14+22+23+25+27+28 块视图余族 → MomentBlockViews.swift。中。（已落，记录见四之十）
- B10：段 6 编辑器文本族 → MomentEditorText.swift。中。（已落，记录见四之十一）
- B11：段 37–42 设置族 → MomentSettings.swift（段 41 WeatherView 去向
  本批定：并入设置文件或天气二期）。中。（已落，记录见四之十二）
- B12：段 2+3+4 数据层 → MomentLibrary.swift。高（Library 消费面最广、
  桥直读，单独成批且只做这一件事）。（已落，记录见四之十三）
- B13：段 18+19+20+21 编辑器视图族 → MomentEditorView.swift。高。（已落，记录见四之十四）
- B14（末批）：段 15+16 EditorModel → MomentEditorModel.swift。最高
  （4,151 行单类、状态共享最密），全文件其余段落定后最后动。（已落，记录见四之十五）

**批序补记（2026-11-29 用户裁定：样式变量与图标集各独立成文件、做
全局统一环境）**：
① 样式变量单源 = B7 的 MomentTokens.swift，定位升为全局样式环境
（令牌 + 玻璃族全量收于此、消费面只引此源）；
② 图标集新增独立批 → MomentIcons.swift（全局图标环境单源），批位
在 B7 前后按图标现状普查的耦合定，普查为该批第一步（现图标定义散
在大文件段内、无独立文件）；
③ 形态参照 = Web 既有 styles/tokens.css + src/icons.rs；
④ 两批均须带「消费面全量收口 + 散落字面量零残留」断言（与下述
七项准入并行）。
⑤ 图标批位（B7 附带普查定，2026-11-29）：图标批排 B14 之后独立
成批——全文件拆分收官、各图标定义点随段落定后再做「定义收编 +
消费面引单源 + 散落零残留」一次到位。普查要点：消费面
Image(systemName:) 全仓 55 处 / 8 文件、字面量符号 17 种 + 变量
驱动约 21 处，SF 符号名全仓约 122 个不同值；定义点散落且与未拆
段深度绑定（SlashCmds.all 24 条 icon 字段在段 15、B14 才迁；
BlockState.calloutIcon 在段 2、B12 迁；多处视图内 var icon 局部
派生），若 B7 后立即成批只能收字面量直写面、定义面仍散在未拆段
内，且后续每批拆分都要与图标批交叉改指、返工面大。判外自持：
MomentLiveOpsWidget 的 LiveOpStyle.symbol（扩展目标跨进程、天
然不可引主 App 文件）；CheckmarkGlyph 已随 B7 迁 MomentTokens
.swift（属既定段界、不预支图标批）；开屏 NativeFailureSplash
Icon（段 45 不拆）与 DinoView（段 31 冻结）不在图标批面内。

**拆分链收官小结（2026-11-29，B14 落地同笔）**：B1–B14 全链办结，
提交链（基线 d4447e7 → 末批）：B1 da44df6（段 34 天气）→ B2 e2ab151
（段 17 导出）→ B3 62ac6c8（段 26 视频 + 段 43 图片页）→ B4 fbcac00
（段 9+10+11+13 诊断）→ B5 1d487b5（段 5 标记 + 段 12 语言）→
B6 dd51e2e（段 7 媒体解码）→ B7 eccdfd1（段 29 令牌与玻璃，立全局
样式变量单源）→ B8 ba84500（段 24 Md 族）→ B9 4c37734（段
14+22+23+25+27+28 块视图余族）→ B10 8e32ed1（段 6 编辑器文本）→
B11 da701f4（段 37–42 设置族）→ B12 1968d07（段 2+3+4 数据层）→
B13 eaeeeed（段 18+19+20+21 编辑器视图族）→ B14 本笔（段 15+16
编辑器模型层）。MomentApp.swift 自基线 26,289 行降至 **5,336 行**，
拆出 17 个按作用独立的文件（行数见四之十五）。终态构成与留置理由：
段 1 文件头 + Clock（1–66，计划定留原文件）；段 8 图像视图族
（67–706）与段 30–36 首页族（737–4431：首页派生/DinoView/头像/
Notification.Name/探针页眉数学/ListView）为**首页冻结区**——首页线
（字重/chip/搜索图标/CoverImg）落码与装机收官前不动，解冻后另排
MomentHome.swift + MomentImageViews.swift 两批；ShareSheet（707 起）
为 B9 定判留置的薄封装残留；段 44 App 入口（4432–4593，计划定留
原文件）；段 45 开屏族（4594–5336）裁定不拆（开屏暂时不动、
MomentSplashHost 已承载宿主面）。后续独立批：图标集 MomentIcons
.swift（批序补记 ⑤，定义收编 + 消费面引单源 + 散落零残留；
已落，见四之十六）。

每批固定动作（准入清单，缺一不落码）：
1. 段耦合普查：verify_ios.sh 中该段符号提及数 + 全部 `$SRC` 取段点列全。
2. 段文本哈希搬移：迁出前后段 sha256 恒等；原文件 diff 只删不增
   （接缝空行整理除外）。
3. 构建登记：全遍次级输入 + 自有 primary 遍 + .o 入主链接行；
   计数锁随文件实数改判并注沿革（DT46-6 为目录派生集合对账，
   新文件入目录自动入期望集，不改判、只须登记齐备）。
4. 取段锁改指：凡从 `$SRC` 取该段内容的断言改指新文件变量，
   锁内容逐字不变、逐组注沿革。
5. I5 CJK 门：FUNC_SPANS 归类按函数段计算（B1 已改判为全文件口径），
   迁出段若含归类函数（如 cityToCn）随迁自动归类，仍须实跑确认。
6. verify 双跑对账：基线独立 worktree vs 本批 worktree 同法全跑，
   红集差集恰为预期（计数改判/改指项转绿 + 新增组绿），零新红。
7. 负对照至少两件：迁出段锚符号回植原文件须恰红（残留锁）；
   摘除一遍构建登记须恰红（DT46-6/新组构建锁）。

## 三、避让与不拆

- **首页冻结区**（段 8、30、31、32、33、35、36）：首页线 B 在跑
  （字重/chip/搜索图标/CoverImg），其落码与装机收官前一律不动；
  解冻后按 B9/B12 之间的风险位另行排批。
- **MomentBridgeUITest.swift**：桥场景文件，不在本计划动。
- **开屏族（段 45）不拆**：开屏「暂时不动」为现行裁定（停点表/底色/
  降级件不碰），且已有 MomentSplashHost.swift 承载宿主面；维持现状，
  裁定变更后再议。
- **留原文件**：段 1（Clock 与文件头）、段 44（App 入口）。

## 四、第一步落地记录（B1，分支 refactor/godfile-split-step1）

- 迁出段：WeatherService（基线 20398–20903，506 行，含节注释头），
  选段理由：叶子服务（单例 + 定位/网络/缓存自闭环，外部依赖仅
  DiagLog 同模块内引用）；verify 耦合全文件最低（符号提及 1 处且为
  注释）；已有跨文件消费方（MomentBridgeTools/MomentBridgeScenarios
  直读 WeatherService.shared），跨文件可见性已被现行代码证明；
  与首页冻结区零交集。
- 段哈希：迁出前后 sha256 恒等
  `f58992644d5bb1a818645427bac07db5b5c574a440fa22477617ac157ee83d97`；
  MomentApp.swift 26,289 → 25,782 行，git diff 只删（507 行含接缝
  空行整理 1 行）零新增；新文件 MomentWeather.swift 514 行（8 行
  文件头含 import Foundation/SwiftUI/CoreLocation + 506 行原段）。
- 构建登记：build-app2.sh 36 遍全加次级输入 + 新增 primary 遍
  （weather.o）+ 主链接行；全文件计数 36 → 37。
- verify 改判/改指（内容不变、逐处注沿革）：
  - 计数锁 8 处 12 个值 36 → 37（B16-23 / E47-8 / X50-7 / SB-2 /
    PD71-4 / PD72-3 / TM85-4 / CS88-4），ok 串数字同步。
  - 取段改指 4 组：W18-3、W18-10、W18-11、K22-11 的 `$SRC` 取段
    改为 `$WEATHER`（新增文件变量），锁内容逐字不变。
  - I5 CJK 门：FUNC_SPANS 函数段归类由「仅 MomentApp.swift」改判
    为全文件计算（cityToCn/caiyunCondition 随迁归类，81 条字面量
    恢复归类）；seedMemos 段仍仅 MomentApp.swift；值集豁免不变。
  - 新增组 [93] GS93：GS93-1 迁出单点 + 原文件段锚零残留；
    GS93-2 构建接线（37 遍 + weather.o ×2 + primary 在位）；
    ALL PASS 清单同步 [93]。
- 负对照三件实跑恰红：① 摘除一遍次级登记 → DT46-6 + GS93-2 红；
  ② `final class WeatherService` 回植 MomentApp.swift → GS93-1 红；
  ③ MomentWeather.swift 内 cityToCn 段外植入未归类 CJK 字面量 →
  I5 红。还原后复绿。
- 对账（本机，基线主仓 792 ✓ / 2 ✗ 产物陈旧类）：本批 worktree
  785 ✓ / 7 ✗——6 红为新 worktree 无构建产物的环境类（ipa 不存在/
  Assets.car/开屏向量 ×2/语言包/SG49-4，与历批新 worktree 同类），
  1 红 B16-24 为外部并发变更（见留账），与本批改动面无交集；
  本批涉及的全部锁（计数 8 处、改指 4 组、I5、DT46-6、GS93）全绿。

## 四之二、接手复核补记（2026-11-29，前任线中断后由接手线复核办结）

- 段哈希独立复算：基线 d4447e7 原段（20398–20903）与新文件
  MomentWeather.swift 第 9–514 行 sha256 均为
  `f58992644d5bb1a818645427bac07db5b5c574a440fa22477617ac157ee83d97`，
  逐字恒等；git diff 对 MomentApp.swift 为单一连续删除块（507 行，
  含接缝空行 1），零新增。迁出符号全仓恰定义一次（WeatherService，
  含嵌套 Now/KeySource），消费面引用（MomentApp 内 10 处 + 桥文件
  直读）同模块不断裂。
- verify 双跑同类环境对账（基线 = ~/workspace 下同置新 worktree
  @d4447e7，与本批 worktree 同为无产物环境）：基线 783 ✓ / 7 ✗，
  本批 785 ✓ / 7 ✗；**红集逐字一致**（6 红产物缺失类 + B16-24 外部
  漂移，两侧同红、与本批无交集）；绿集差集恰为预期 8 行——计数锁
  ok 串 36→37 改判 6 条（CS88/PD71-4/PD72-3/SB-2/TM85-4/X50-7）
  + 新增 GS93-1/GS93-2。棘轮两侧逐字一致 CNT=406 / PRES=1408 /
  FLOOR=34，零增量。
  注：B16-24 的 connector 腿按仓相对路径解析连接器，基线 worktree
  须与主仓同置 ~/workspace 下才同口径（置 /tmp 时该腿 absent 跳过、
  呈假绿），后续各批双跑对账照此办理。
- 负对照接手复跑两件（/tmp 副本突变）：回植
  `final class WeatherService` 入 MomentApp.swift → GS93-1 恰红；
  摘除 build-app2.sh 一遍 MomentWeather.swift 次级登记（37→36）
  → GS93-2 恰红。还原口径与前任记录一致。

## 四之三、B2 落地记录（分支 refactor/godfile-split-b2，基线 af9fb97）

- 迁出段：段 17 导出族 PdfMaker + ExportGen（基线 11416–11704，
  289 行），消费面仅 EditorView 导出动作 5 点（11363 属性 +
  11375/11376/11395/11396），其他 .swift 零引用；verify 耦合 =
  AU54-4 一处取段（PdfMaker 提及 4 含组题/注释/ok/bad，ExportGen 0）。
- 段哈希：迁出前后 sha256 恒等
  `4096518463722f00d802d8a891d8bb3ecb837ce61afbf4143b4c8d1010bd9dd1`；
  MomentApp.swift 26,021 → 25,731 行，git diff 只删（290 行 =
  段 289 + 接缝空行 1）零新增；新文件 MomentExport.swift 297 行
  （8 行文件头含 import Foundation/WebKit + 289 行原段）。
- 构建登记：build-app2.sh 38 遍全加次级输入 + 新增 primary 遍
  （export.o）+ 主链接行；全文件计数 38 → 39（脚本 +78 行）。
- verify 改判/改指（锁内容不变、逐处注沿革）：
  - 计数锁 10 处 14 个值 38 → 39（B16-23 / E47-8 / X50-7×2 /
    SB-2×4 / PD71-4 / PD72-3 / TM85-4 / CS88 / GS93-2 /
    TS95-7）；带当前基数的 ok 串 7 处同步（SB-2 / PD71-4 /
    PD72-3 / TM85-4 / CS88 / GS93-2 / TS95）；E47-8「35」、
    X50-7「各 37」ok 串为历史沿革文案、与检查值脱钩已久，
    照前批先例不动。
  - 取段改指 1 处：AU54-4 两 grep 由 $SRC 改指 $EXPORT。
  - 新增组 [96] GS96：GS96-1 迁出单点 + 原文件段锚零残留；
    GS96-2 构建接线（39 遍 + export.o ×2 + primary 在位）；
    ALL PASS 清单同步 [96]；文件变量新增 $EXPORT。
- 负对照两件实跑恰红（/tmp 副本突变）：① `final class PdfMaker`
  回植 MomentApp.swift → GS96-1 红、GS96-2 仍绿；② 摘除
  build-app2.sh 一遍 MomentExport.swift 次级登记（39→38）→
  GS96-2 红、GS96-1 仍绿。
- 对账（本机，基线与本批 worktree 均无产物环境）：基线 804 ✓ /
  6 ✗，本批 806 ✓ / 6 ✗；红集逐字一致（6 红产物缺失类）；
  绿集差集恰为预期 9 行——计数锁 ok 串改判 7 行 + 新增
  GS96-1/2，零新红；棘轮两侧逐字一致 CNT=406 / PRES=1408 /
  FLOOR=34。I5 CJK 门随全文件口径自动归类（mdBlock/htmlBlock
  的 CJK 字面量随迁），双跑无漂移。swiftc -parse 两文件均过；
  Swift 真编译归下一批组版 smoke（同 B1 口径）。
- 落码注记：段删除经 muse.edit 外科落码——old_text 先写 /tmp
  候选文件与段原文 diff 至逐字节零差异（sha256 同为普查值）
  后才落码；首试一处转写误（htmlBlock 图文卡行）被该 diff
  抓出、未触文件。大段搬移照此办理：转写文本先机械对账、
  不凭肉眼。

## 四之四、B3 落地记录（分支 refactor/godfile-split-b3，基线 e2ab151）

- 迁出两段（符号锚定位，计划行号为 B2 前口径不用）：段 26 视频
  族（VideoHolder + InlinePlayerView + VideoBlockView）261 行，
  sha256 `1768093d3713596330c13ce1ed072b73caeef0d500673509d58
  e5f237dfc8384`——计划一、段表记 262 行，差 1 行系段界计数口
  径（含接缝空行与否），三声明完整、以段哈希为准；段 43
  ImagePageView 219 行（含节注释头 2 行），sha256 `2afaba499
  aa8a45057710aca7e346886cfcc0653c8dc298cb9d6e02b93854f6b`。
  新文件 MomentVideoViews.swift（270 行）/ MomentImagePage
  .swift（227 行）= 文件头（沿革注释 + import）+ 段原文机械
  拼接，拼接后段哈希复验恒等。原文件 25,731 → 25,249 行，
  git diff 纯删 482 行（段 261+219 + 接缝空行 2）、零新增。
- 构建登记：两新文件各以全遍次级输入 + 自有 primary 遍 +
  .o 入主链接行登记（build-app2.sh 纯增 162 行）；登记计数
  39→41 随实数改判 11 处（B16-23、E47-8、X50-7、SB-2、
  PD71-4、PD72-3、TM85-4、CS88、GS93-2、TS95-7、GS96-2）；
  ok 串中历史沿革数字（如 E47-8 串首「35」）照 B2 先例不动。
  结构复核：41 主遍 × 41 文件集全一致、2 widget 遍未动。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段改指
  7 处（IMGPG、IPVSEG、IPG、PFSEG_IMG、SA78-1 源、VB、
  TP70-3 视频腿）；迁出段原为下游段界地标者尾锚改判 6 处
  （LV、PFSEG_LAN 尾锚改 @main；CB、CBK、CB（S23-4）、
  CB72 尾锚改 ShareState；GA77-4 python 尾锚同步）；$SRC
  直查改指/合计改判 11 处（T-2、图片页判定高、K22-3、W18-8
  顶 126 腿、U68-6、IMG55-3、IMG55-5、MD64-5、SK89 普查
  源扩 $SRC+$VIDEO、SA78-2 合计改判、S7 式改指）。普查附
  记：DT46-6 为目录派生自动入集不改；I5 CJK 门 glob 全文
  件、段内唯一 CJK 字面量在 DiagLog 调用内（全文件豁免）无
  碍；T17-9、PF61-2 逐项核过不受影响。
- 变量名冲突实证（本批新教训）：SA78-1 取段变量 IMGPAGE 与
  本批新设文件变量同名，取段赋值覆盖文件变量——首跑 GS99-1
  假红且 SA78-2 因算术展开错误连 bad 回显一并被吞、静默消
  失（绿数差 1 定位）。文件变量改名 IPAGE 根治并注记。规
  矩：新增文件变量先查与既有取段变量的命名空间冲突。
- S7 留账：`has '40 + geo.safeAreaInsets.bottom' "$SRC"` 一
  锁名为日志页口径，基线全仓唯一命中恒在图片页段内（日志
  页本体式由 DL59/LOGSEG 段锁另行锁定）——本批改指 $IPAGE
  保事实内容并注诚实沿革；锚名与命中面不符留原线修正。
- 新断言组 [98] GS98（视频）/ [99] GS99（图片页）：各 -1 迁
  出单点 + 原文件零残留、-2 构建接线（41 遍 + .o ×2 +
  primary 在位）。组号自 98 起：main 侧种子线已有 [97]
  SD97、本链基线无之，防日后合并撞号。
- 棘轮中性实测：PD73 stock 双跑同值 CNT=406 / FLOOR=34 /
  PRES=1408（T-2 硬编码腿刻意同行扩两文件查、TP70-3 新增
  两行经分类器规则核验不入计数、MD64-5 的 .mov 行仍单行）。
- 双跑对账：基线（B2 worktree）806 ✓ / 6 ✗（产物缺失类环境
  红）→ B3 810 ✓ / 6 ✗；红集逐字一致，绿差集恰 = 计数 ok
  串改判 8 行 + 新组 4 绿，零预期外变化。
- 负对照四件（/tmp 副本外的工作区内突变 + 还原逐字节复
  验）：视频锚回植 → GS98-1 红（SK89-4 连带红：其取段跟随
  同锚、桩体无面型式，机制耦合非锁缺陷）；图片页锚回植 →
  GS99-1 单点红；摘一遍视频登记（41→40）→ GS98-2 +
  DT46-6 红（与 B2 先例同型）；摘一遍图片页登记 →
  GS99-2 + DT46-6 红。还原后复跑 810 ✓ / 6 ✗。
- swiftc -parse 三文件（两新文件 + MomentApp.swift）全过；
  Swift 真编译归组版 smoke，同 B2 口径。

## 四之五、B4 落地记录（分支 refactor/godfile-split-b4，基线 62ac6c8）

- 迁出两段（符号锚定位，计划行号为拆分前口径不用）：段 A 诊断
  管线（段 9 Fmt + 段 10 诊断数据/日志 DiagLevel/DiagEntry/
  DiagArchive/ErrBadge/ErrBadgeOverlay/DiagLog/diagFiltered +
  段 11 FlowLayout；基线行 5230–6010）781 行，sha256
  `8f87452278a4c007d9af433e01537f85900d4ffefffd674c9c5359cb5167
  9271`；段 B 诊断视图（段 13 DiagView + DiagLogPage；基线行
  6222–7013）792 行，sha256 `b214a91a2efb0112b0c500da31066e80
  95604e8cbae51935f4b8cee`。分工判据：段 12 Lang 夹在两段之间
  留原文件（B5 迁出），诊断族按管线本体/视图两文件分置——段
  9/10/11 入 MomentDiag.swift（790 行 = 文件头 9 + 段原文）、
  段 13 入 MomentDiagView.swift（800 行 = 文件头 8 + 段原
  文）；拼接后段哈希复验恒等。原文件 25,249 → 23,674 行，
  git diff 纯删 1,575 行（781+792 + 接缝空行 2）、零新增。
- 构建登记：两新文件各以全遍次级输入 + 自有 primary 遍 +
  .o 入主链接行登记（build-app2.sh 纯增 170 行）；登记计数
  41→43 改判 13 处锁（B16-23、E47-8、X50-7、SB-2、PD71-4、
  PD72-3、TM85-4、CS88、GS93-2、TS95-7、GS96-2、GS98-2、
  GS99-2），带当前基数的 ok 串同步 10 行，历史沿革数字
  （E47-8 串首「35」、X50-7「各 37」等）照前批先例不动。
  结构复核：43 主遍 × 文件集全一致、2 widget 遍未动。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段改指
  （G7、G8 ErrBadgeOverlay 定义腿、S2 DV、J12 DIAGBODY、
  R19-9 DIAGSEG、J20-11/K22-9/DT36-3 的 EB/EBK/EBO、IPAD39-5
  SEG39、AU54-1 DW54、DG56-2/3、[59] DL59、L520 CJK python、
  [76] DP76-1/2、DC81 python、BC82 python、R13-6 DIAGLD、
  DT46-6/DT46-7 扫描面扩两文件）；段界地标随迁（DIAGBODY 与
  DIAGSEG 的尾锚 FlowLayout 随段 11 同迁 $DIAG、锚文本不
  变；DL36/DL73/DL59SEG 三处尾锚原为 ListBlockView（留
  $SRC、无对）改判抽至 $DIAGVIEW 文件尾）；$SRC 直查改指
  （R13-11 入口行、R19-7 导出附段、U68-6 settings.diag 注册、
  DP76-4/5、R31-6 utsname、DM45-5 term 两腿）；全文件普查
  合计改判（W18-8 调用合计 8、R31-3 pill 合计 15、R31-8
  Capsule 合计 9、R31-9 cornerRadius 6 合计 5、DM45-2
  onAccent 合计 5、IPAD39-8 46 方合计 8、SA78-1 普查文件
  表扩四文件、SA78-2 底/顶读四文件合计、R13-17 skip 配对
  扫描扩 $DIAG）。新文件变量名 DIAG/DIAGVIEW 落码前普查与
  既有取段变量（DIAGSEG/DIAGBODY/DIAGLD/DL59SEG 等）无同
  名（B3 命名冲突教训复核通过）。段内 DT_LIT 字面字号与
  @ScaledMetric 皆 0：DT46-7 want_tot 尾加 0,0、DT46-6 观
  察点扫描扩两文件（dynFont 委托段内恒 0）。
- 棘轮教训（本批新增）：合计改判初版以双腿分行落码，PD73
  CNT 406→412 超帽（六处各 +1）；改判照 SA78-2 合计式
  （同行算术和、总量锁不变）后归零。规矩：拆分批普查合计
  改判一律同行算术和式落码，不分行双腿。双跑棘轮同值
  CNT=406 / FLOOR=34 / PRES=1408。
- 新断言组 [100] GS100（诊断管线）/ [101] GS101（诊断
  页）：各 -1 迁出单点 + 原文件零残留、-2 构建接线（43
  遍 + .o ×2 + primary 在位）。组号承 [98]/[99] 顺延，
  与 main 侧 [97] SD97 不撞。
- 双跑对账：基线（B3 worktree）810 ✓ / 6 ✗（产物缺失类环
  境红）→ B4 814 ✓ / 6 ✗；红集逐字一致，绿差集恰 = 计数
  ok 串改判 10 行 + DP76-2 ok 改判 1 行 + 新组 4 绿，零
  预期外变化。
- 负对照四件（worktree 内突变 + 还原 sha256 复验恒等）：
  DiagLog 锚回植 → GS100-1 单点红；摘一遍 Diag 登记
  （43→42）→ GS100-2 + DT46-6 红；DiagView 锚回植 →
  GS101-1 单点红；摘一遍 DiagView 登记 → GS101-2 +
  DT46-6 红（与 B2/B3 先例同型）。
- swiftc -parse 三文件（两新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。

## 四之六、B5 落地记录（分支 refactor/godfile-split-b5，基线 fbcac00）

- 迁出两段（符号锚定位，计划行号为拆分前口径不用）：段 5
  Marks（基线行 2708–3028）321 行，sha256
  `b2ec169f327e0761ddea8a38976c3e917b7343a05e81b0399b07cadc
  3b481946`；段 12 Lang 族（LangStore + Lang；基线行
  5230–5438）209 行，sha256 `c202fe3ca937845c9077207ec462
  a11c4ccb705532500edac2ca42630cf78c50`。段 12 在 B4 后与诊
  断段相邻，段界按现行符号锚（段 8 收尾至 ListBlockView 节
  注释头）定位。MomentMarks.swift 329 行、MomentLang.swift
  217 行（各文件头 8 行 + 段原文），拼接后段哈希复验恒
  等（cmp 逐字节一致）。原文件 23,674 → 23,142 行，git
  diff 纯删 532 行（321+209 + 接缝空行 2）、零新增。
- 构建登记：两新文件各以全遍次级输入 + 自有 primary 遍 +
  .o 入主链接行登记（build-app2.sh 纯增 178 行）；登记计数
  43→45 改判 15 处锁（B16-23、E47-8、X50-7、SB-2、PD71-4、
  PD72-3、TM85-4、CS88、GS93-2、TS95-7、GS96-2、GS98-2、
  GS99-2、GS100-2、GS101-2），带当前基数的 ok 串同步 12
  行，历史沿革数字（E47-8 串首「35」、X50-7「各 37」）照
  前批先例不动。结构复核：45 主遍 × 文件集全一致（DT46-6
  集合对账）、2 widget 遍未动。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段改指
  （T-4 LANGSEG → $LANGF）；$SRC 直查改指（[4]
  launchInProgress 哨兵腿 → $LANGF；LV 检查 LANG 三打点腿
  → $LANGF；J1-5 fillHighlightUI → $MARKS；J20-6
  patternDash / T.fillHoverUI → $MARKS；DT46-6 委托在位腿
  FontFactory.uiFont( → $MARKS）；合计改判（DM45-3
  baseColor 签名计数 $SRC+$MARKS 合计恒 2；DM45-5
  linkBlueUI 计数改判合计恒 2，见下条）；I5 CJK 分类器
  AUTONYMS 豁免随数据迁 MomentLang.swift（文件名限定、集
  合与三值不变，照 FUNC_SPANS 全文件化先例的随迁法）。新
  文件变量 MARKS/LANGF 落码前普查与全部文件变量及取段变
  量（LANGSEG/EVLANG 等）无同名；语言文件不用 LANG 名
  （避 shell 环境变量同名）。
- 普查漏项教训（本批新增）：首轮双跑出两件预期外新红——
  DM45-5 的 linkBlueUI 腿数的是 $CODE（去注释 $SRC）派
  生面而非 $SRC 原文，Marks 的一用点随迁出使合计 2→1；
  I5 分类器的 AUTONYMS 豁免按文件名 MomentApp.swift 限
  定，数据迁出后三值失去归类。两面皆不在「$SRC 取段点 +
  grep 计数模式」普查口径内。规矩：拆分批普查面须含派生
  文本面（$CODE 类去注释全文计数）与文件名限定分类面
  （I5 分类器豁免表）。两红按合计式改判 / 豁免随迁根治后
  复跑归零，棘轮同值 CNT=406 / FLOOR=34 / PRES=1408。
- 新断言组 [102] GS102（行内标记）/ [103] GS103（语言
  族）：各 -1 迁出单点 + 原文件零残留（四锚）、-2 构建接
  线（45 遍 + .o ×2 + primary 在位）。ALL PASS 清单同步
  增 [102][103]。
- 双跑对账：基线（B4 worktree）814 ✓ / 6 ✗（产物缺失类
  环境红）→ B5 818 ✓ / 6 ✗；红集逐字一致，绿差集恰 =
  计数 ok 串改判 12 行 + 新组 4 绿，零预期外变化。
- 负对照四件（/tmp 副本突变，worktree 文件 sha256 复验
  恒等）：enum Marks 锚回植 → GS102-1 恰红；摘一遍 Marks
  登记（45→44）→ GS102-2 恰红（全量口径另触 DT46-6 集
  合对账，代码面 proven）；LangStore 锚回植 → GS103-1 恰
  红；摘一遍 Lang 登记 → GS103-2 恰红。还原后四项全绿。
- swiftc -parse 三文件（两新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。

## 四之七、B6 落地记录（分支 refactor/godfile-split-b6，基线 1d487b5）

- 迁出一段（符号锚定位，计划行号为拆分前口径不用）：段 7
  媒体解码族（基线行 3711–4236）526 行，sha256
  `3ab6c726dfd31cd26ca5a318c7a622f94d4a42350719d94720b014d3f80b682f`。
  内容：节头注释 + kCGImagePropertyAPNGDictionary 自备
  常量 + MediaDecode + AnimImageView + ImageLoader +
  imgToneHex；下锚为段 8 ZoomableImageView 文档注释。
  MomentMediaDecode.swift 537 行（文件头 11 行 + 段原
  文），落码后段哈希复验恒等（cmp 逐字节一致）。原文件
  23,142 → 22,615 行，git diff 纯删 527 行（526 + 接缝
  空行 1）、零新增。
- 构建登记：新文件以全遍次级输入（45 遍，含 lang
  primary 遍内 MomentMarks.swift 行后一位）+ 自有
  primary 遍（置 lang primary 遍之后）+ mediadecode.o
  入主链接行（lang.o 之后）登记（build-app2.sh 纯增 92
  行、零删改）；登记计数 45→46 改判 17 处锁（B16-23、
  E47-8、X50-7、SB-2、PD71-4、PD72-3、TM85-4、CS88、
  GS93-2、TS95-7、GS96-2、GS98-2、GS99-2、GS100-2、
  GS101-2、GS102-2、GS103-2），带当前基数的 ok 串与基
  数沿革注同步，历史沿革数字（E47-8 串首「35」等）照
  前批先例不动。结构复核：46 主遍 × 文件集全一致
  （DT46-6 集合对账）、2 widget 遍未动。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段
  改指（SVG42-1 PUB42 → $MDEC；TP70-2 TPSEG_ANIM →
  $MDEC；IX83-1 IXSEG / IX83-2 IXPRIME / IX83-3 IXANIM
  → $MDEC；SF84-1/2/3 python 入参 → $MDEC）；$SRC 直
  查改指（SVG42-1 MediaDecode.image( 全文件计数；
  IMG55-1 ImageLoadGate 接闸门点；IMG55-5 IMG 三 Diag
  行计数；MD64-1 管线六 has；MD64-3 AnimImageView 定
  义；MD64-4 双入口默认参数；IX83-2 prime/cachedImage
  定义；IX83-3 transitionCrossDissolve 全文件计数）；
  留 $SRC 不动面逐一核实（消费/调用点：MediaDecode
  .prime 调用点、带桶 10 调用点、AnimImageView( 消费
  5、decodeImage( 恒零哨兵、SF84-4 经 $UITEST 读
  viaCache）。I5 CJK 分类器 failNote 行豁免随
  ImageLoader 迁 MomentMediaDecode.swift（文件名限定
  分支新增，口径不变：同行 failNote: 标记）。B5 普查补
  规两面本批去向：派生文本面（$CODE 类计数模式）段内
  全零、无合计改判；文件名限定分类面即此 failNote 豁
  免，本批真实命中并随迁。DT46-7 普查扩读 $MDEC（段
  内 ScaledMetric/scaledSize/fontHub 皆 0，want_tot 同
  行尾加 0）。新文件变量 MDEC 落码前普查与全部文件变
  量及取段变量无同名。
- 新断言组 [104] GS104（媒体解码族）：-1 迁出单点 +
  原文件零残留（四锚：MediaDecode / AnimImageView /
  ImageLoader / imgToneHex）、-2 构建接线（46 遍 +
  mediadecode.o ×2 + primary 在位）。ALL PASS 清单同
  步增 [104]。
- 双跑对账：基线（B5 worktree）818 ✓ / 6 ✗（产物缺失
  类环境红）→ B6 两跑皆 820 ✓ / 6 ✗；红集逐字一致，
  绿差集恰 = 新组 2 绿，棘轮同值 CNT=406 / FLOOR=34
  / PRES=1408。
- 负对照两件（worktree 内突变、还原后行数与 diff 逐值
  复验恒等）：enum MediaDecode 锚回植 $SRC → GS104-1
  恰红（819 ✓）；摘一遍 MediaDecode 次级登记（46→45）
  → GS104-2 恰红 + DT46-6 集合对账（全量口径、代码
  面 proven，同 B5 先例）。还原后复跑与首跑一致。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。

## 四之八、B7 落地记录（分支 refactor/godfile-split-b7，基线 dd51e2e）

- 迁出一段（符号锚定位，计划行号为拆分前口径不用）：段 29
  令牌与玻璃族（基线行 15481–16271）791 行，sha256
  `050a60a2d622f2e67c326e3b419d1da92c7664f9aa38d4151806799c7ec1a5a5`。
  内容：HeightCappedLayout + MediaGeom（gap=4）+ enum T
  （约 60 令牌，含 bg/bgUI=0xDAE3F0、玻璃三档 dynA 浅
  0.60/暗 0.543）+ extension UIColor init(rgb:) + enum
  Radius + View 扩展一（wideNarrowClamp/settingsContent
  Frame）+ GlassCard/GlassCompositeFace/CheckmarkGlyph/
  CornerRect/LiftFrame/EditStroke/ContentCard/OverlayCard
  + View 扩展二 + RowPressStyle/CardPressStyle。
  MomentTokens.swift 803 行（文件头 12 行 + 段原文），文件
  头载明定位 = 全局样式变量单源（用户 2026-11-29 裁定：
  样式变量独立成文件做全局统一环境、消费面全量引此单
  源、不散落字面量）；本批只搬移立单源、不改任何数值。
  落码后段哈希复验恒等（cmp 逐字节一致）。原文件
  22,615 → 21,823 行，git diff 纯删 792 行（791 + 接缝空
  行 1）、零新增（以基线减段重构期望文件 cmp 复证）。
- 构建登记：新文件以全遍次级输入（46 遍）+ 自有 primary
  遍（置 mediadecode primary 遍之后）+ tokens.o 入主链接
  行（mediadecode.o 之后）登记（build-app2.sh 纯增 94
  行、零删改）；登记计数 46→47 改判 18 处既有锁
  （B16-23、E47-8、X50-7、SB-2、PD71-4、PD72-3、TM85-4、
  CS88、GS93-2、TS95-7（python 内计数）、GS96-2、GS98-2、
  GS99-2、GS100-2、GS101-2、GS102-2、GS103-2、GS104-2），
  带当前基数的 ok 串与 GS93-2/TS95-7 基数沿革注同步，
  历史沿革数字（E47-8 串首「35」、X50-7「各 37」）不动；
  widget 两遍未动。结构复核：47 主遍 × 文件集全一致
  （DT46-6 集合对账）。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段改
  指（[21]/[23] IT 两处尾锚 GlassCard→extension MemoItem；
  F29 GLY29 → $TOKENS；DG56 DGDEF/SCFDEF → $TOKENS；
  GL80 GCSEG/OCSEG → $TOKENS；J20-7 CA → $TOKENS；
  SA78-1 SETDEF → $TOKENS 且调用普查文件表扩至五文件、
  总量恒 9）；$SRC 直查改指（前提组 LiftFrame 两腿、J1-5
  令牌值腿、S4 success 值、J20-2 四令牌、F30-8 chip 值、
  W18-8 定义/顶 81 两腿、R21-1 全腿、R21-2 正腿、R21-7
  正腿 + 负腿扩两文件、R21-9 定义两腿、S23-4 定义腿、
  R31-1 定义四腿 + 零残留扫描扩 $TOKENS（ok 串三文件→
  四文件）、GA77-3 定义两腿、GL80-2 全 11 腿、GL80-3 负
  腿扩 $TOKENS、SB-16 末两腿）；合计改判（DM45-1 两计数
  = CODE($SRC) + 去注释 $TOKENS 合计恒 6/3；X50-6 令牌
  计数 $SRC+$TOKENS 合计恒 7 + 色值计数扩两文件；W18-8
  调用计数三文件合计恒 8——皆同行算术和式、不增棘轮存
  量）；python 改指（GA77-4 尾锚、IT79 入参 + 双尾锚 +
  高钳式改读 $TOKENS、TM85 尾锚、BG74 三读面、CE86 四
  读面、SK89 普查源扩三文件拼接、X51-4 ui 具名集扩读
  $TOKENS、DT46-7 普查扩读 $TOKENS（段内 ScaledMetric/
  scaledSize/fontHub 皆 0，want_tot 同行尾加 0））。新文
  件变量 TOKENS 落码前普查与全部文件变量及取段变量无
  同名。
- 普查补规三（本批实证立规，后续批沿用）：首轮人工枚举
  符号名的普查漏掉 9 处「令牌值字面」面锁（S4/J20-2/
  J20-7/F30-8/X50-6/X51-4/SB-16/SA78-1/PD73 连带）与
  1 处假绿弱化（J1-4 fillAccent18：$SRC 仅余消费点同名
  在位、不证定义，已改指定义所在 $TOKENS）。根因：断言
  模式多为令牌的「值」（dyn(0x34C759, …) 类）而非「名」，
  按名枚举必漏。补规：每批改指后须以旧/新两版原文件对
  verify 全部 $SRC 字面模式做计数差机械扫掠（shell 模
  式 + python 块字面两面），凡计数下降者逐一处置（改指
  /合计改判/判外注记），再以 verify 全跑红集对基线收
  口——双保险，不只依赖人工枚举。
- 棘轮处置：R21-2 零残留腿由两行 has 合并为两文件单
  grep（PRES 净 0）；终值 CNT=406 / FLOOR=34 /
  PRES=1408 与基线同值。
- 段外散落样式字面量列账（同源/重复候选，本批不收编、
  另派收编线）：全仓已近单源，段外仅 3 点——①
  MomentApp.swift 约 22227 行 `private extension Color
  { init(hex:) }`（含回落字面 0xFFFFFF），与 T.rgbOf/
  colorOf 功能同源，属收编候选；② MomentLiveOpsWidget
  .swift 约 38 行 0x007AFF 仅注释提及、非代码（扩展跨进
  程自持判外）；③ MomentSplashHost.swift 开屏色十进制
  字面对（DM45-1 已单源锁于开屏文件，用户裁定开屏暂不
  动，判外）。其余文件无 extension UIColor / init(rgb:)
  第二定义，段外无 dyn/dynA 定义、无 0xDAE3F0 第三写点。
- 图标集普查（只查不迁）：结论与批位建议见批序补记
  ⑤——排 B14 之后独立成批。
- 新断言组 [105] GS105（令牌与玻璃族）：-1 迁出单点 +
  原文件零残留（十四锚：HeightCappedLayout / MediaGeom
  / enum T / Radius / GlassCard / GlassCompositeFace /
  CheckmarkGlyph / CornerRect / LiftFrame / EditStroke /
  ContentCard / OverlayCard / RowPressStyle / CardPress
  Style）、-2 构建接线（47 遍 + tokens.o ×2 + primary
  在位）。ALL PASS 清单同步增 [105]。
- 双跑对账：基线（B6 worktree）820 ✓ / 6 ✗（产物缺失类
  环境红）→ B7 两跑皆 822 ✓ / 6 ✗；红集逐字一致，绿差
  集恰 = 计数改判 ok 串 15 行 + R31-1 ok 串（四文件）+
  新组 2 绿，棘轮同值 CNT=406 / FLOOR=34 / PRES=1408。
- 负对照两件（worktree 内突变、还原后 sha256 复验恒
  等）：enum Radius 桩回植 $SRC → GS105-1 恰红；摘一
  遍 MomentTokens.swift 次级登记（47→46）→ GS105-2 恰
  红 + DT46-6 集合对账连带红（全量口径，同 B5/B6 先
  例）。还原后终跑与首跑逐字一致（822 ✓ / 6 ✗）。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。

## 四之九、B8 落地记录（分支 refactor/godfile-split-b8，基线 eccdfd1）

- 迁出一段（符号锚定位，计划行号为拆分前口径不用）：段 24
  Md 族（基线行 13309–14486）1,178 行，sha256
  `757cbd4cdaf5b5b2a777b62429212bcd85265e88ccd280f87b84681836b74c23`。
  内容：MdRender + EnvironmentValues 扩展（wikiTap）+
  MdImageView + MdTextGroupView + MdSegsView + MdBlockView
  + MdCalloutView + MathImageStore + MathHeightBox +
  MdMathView + MdPreviewView。MomentMdViews.swift 1,190 行
  （文件头 12 行 = 沿革注释 + Foundation/SwiftUI/UIKit/
  WebKit + 段原文），落码后段哈希复验恒等（tail 段 cmp
  逐字节一致）。原文件 21,823 → 20,644 行，git diff 纯删
  1,179 行（1,178 + 接缝空行 1）、零新增。
- 构建登记：新文件以全遍次级输入（47 遍）+ 自有 primary
  遍（置 tokens primary 遍之后）+ mdviews.o 入主链接行
  （tokens.o 之后）登记（build-app2.sh 纯增 96 行、零删
  改）；登记计数 47→48 改判 19 处锁（B16-23、E47-8、
  X50-7、SB-2、PD71-4、PD72-3、TM85-4、CS88、GS93-2、
  TS95-7（python 内计数）、GS96-2、GS98-2、GS99-2、
  GS100-2、GS101-2、GS102-2、GS103-2、GS104-2、
  GS105-2），带当前基数的 ok 串同步 16 行，历史沿革数字
  （E47-8 串首「35」、X50-7「各 37」）不动；widget 两遍
  未动。结构复核：48 主遍 × 文件集全一致（DT46-6 集合
  对账）。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段
  改指（J1-6 MDJ1、J1-10 SEG1/SEG2、J20-9 TB、J20-15
  MB、TP70-3 MdImageView 腿 → $MDVIEWS）；$SRC 直查改指
  （J1-3 七腿、J1-5 highlight 键、J1-6 两 has、J1-10 四
  has、J20-6 wiki 键、J20-8 两腿、J20-10 两腿、J20-12
  三腿、R21-6 mdImage 半径腿、DT36-4 scaledBase 首腿）；
  合计改判（DM45-3 baseColor 签名计数 $SRC+$MARKS+
  $MDVIEWS 合计恒 2 + quoteTextUI 喂点腿改指；DT46-2
  adjustsFont $SRC+$MDVIEWS 合计恒 2；DM45-7
  checkBorder 合计恒 2；R31-9 cornerRadius 1.5 合计
  恒 2；DT36-4 markerW 框合计恒 2；MD64-3 AnimImageView
  消费合计恒 5；MD64-4 带桶调用合计恒 10——皆同行算术
  和式、不增棘轮存量）；python 改指（DT46-6 扫描面扩
  $MDVIEWS（argv + 切片 4:7）；DT46-7 扩读 $MDVIEWS、
  want_tot 58→51 尾加 7（段内 @ScaledMetric 恰 7 逐名
  守恒）；SK89 普查源扩四文件拼接）。判外注记（计数下
  降而锁语义在段外、has 恒立）：段距前提组 VStack
  spacing 6（段内 2 处系 MdSegsView/Quote 巧合面）、
  DM45-3 'baseColor: baseColor' has（$SRC 仍 1）、
  J20-15 外 'topLevel' 派生面。新文件变量 MDVIEWS 落码
  前普查与全部文件变量及取段变量无同名。
- 普查补规三本批实证：符号名普查外，机械扫掠（verify
  全部 $SRC 壳模式 598 条正则计数 + 84 条 -F 定串计数，
  新旧原文件计数差）另抓出 6 处值字面/消费面锁
  （R21-6、DM45-7、R31-9、DT36-4、MD64-3、MD64-4），
  皆在首轮全跑前处置毕——首跑即零预期外新红。I5 CJK
  门：段内 CJK 字面量仅符号类（•/↩，不在归类面），
  无豁免随迁、双跑无漂移。
- 新断言组 [106] GS106（Md 族）：-1 迁出单点 + 原文件
  零残留（十锚：MdRender / MdImageView / MdTextGroupView
  / MdSegsView / MdBlockView / MdCalloutView /
  MathImageStore / MathHeightBox / MdMathView /
  MdPreviewView）、-2 构建接线（48 遍 + mdviews.o ×2 +
  primary 在位）。ALL PASS 清单同步增 [106]。
- 双跑对账：基线（B7 worktree）822 ✓ / 6 ✗（产物缺失类
  环境红）→ B8 两跑皆 824 ✓ / 6 ✗ 且逐字一致；红集逐
  字一致，绿差集恰 = 计数 ok 串改判 16 行 + 新组 2 绿，
  棘轮同值 CNT=406 / FLOOR=34 / PRES=1408。
- 负对照两件（副本/备份突变、还原 sha256 复验恒等）：
  enum MdRender 桩回植 $SRC → GS106-1 恰红（823 ✓）；
  摘一遍 MdViews 次级登记（48→47）→ GS106-2 + DT46-6
  恰红。操作教训：本批负对照一曾误用 git checkout 还原
  ——未提交的段删除被一并回退，当场以段哈希重删并逐值
  复验恢复（终态哈希与双跑时一致）；规矩：批内负对照
  还原一律用落码前文件副本，不用 git checkout（本批
  改动未提交时 HEAD 即基线）。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。

## 四之十、B9 落地记录（分支 refactor/godfile-split-b9，基线 ba84500）

- 迁出两段（符号锚定位，计划行号为拆分前口径不用）：段 14
  （基线行 4381–4448）68 行，sha256
  `5557a479228e24fa12108649949c918f02844b432b58451da24e869c17a4a886`；
  连片段 22+23+25+27+28（基线行 12932–14300）1,369 行，
  sha256
  `3eff4c13841332a5eb1fd345898cb56d43da201b67026abbe90372d478c57c03`。
  内容：ListBlockView（段 14）+ GalleryBlockView /
  GalleryTileDropDelegate / GalleryTileEntry + MusicPillView
  （PillState / PulseState）+ CardBlockView + ShareState +
  AttachmentRow + AttachmentBlockView + ImgTextBlockView
  （ImgTextUI）。ShareSheet 不在本批、留原文件。
  MomentBlockViews.swift 1,449 行（文件头 11 行 = 沿革注释
  + Foundation/SwiftUI/UIKit + 段 14 + 空行 + 连片段），
  落码后两段哈希在新文件复验恒等。原文件 20,644 → 19,205
  行，git diff 纯删 1,439 行（段本体 1,437 + 接缝空行 2）、
  零新增。
- 构建登记：新文件以全遍次级输入（47 遍）+ mdviews
  primary 遍内 1 次级 + 自有 primary 遍（置 mdviews 遍
  之后）+ blockviews.o 入主链接行（mdviews.o 之后）登记
  （build-app2.sh 纯增 98 行、零删改）；登记计数 48→49
  改判 46 处精确替换（23 检查值，含 TS95 python 内
  sh.count，ok 串同步；E47-8「35」、X50-7「各 37」等历史
  数字不动，GS 组注释保留创建时基数）；GS93-2 / TS95-7 /
  CS88 沿革链续 B9 句。结构复核：全主遍输入集 = 49 文件
  期望集、零差集（DT46-6 集合对账口径本地复算）。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段
  改指（R21-5 IT/CB、R21-6 GB、R21-9 AR、K22 CBK、
  S23-4 IT/CB/GB、M33 GB 与 GalleryTileDropDelegate、
  DT36-4 LB36、PD72-5 CB72/AB72、TP70-3 卡腿、IMG55-4、
  IX83-4 IXIT → $BVIEWS；DT36-6 HDR36 尾锚改
  extension MemoItem 留 $SRC）；$SRC 直查改指（K22-4
  实现/ATT 行/shareCompletion 三腿 + 负腿扩两文件、
  K22-5 paste_hint 与 click_hint、K22-6 retry、K22-7
  preview_unavailable + 旧字面量负腿扩两文件、DT36-7
  188/366 两腿、GA77-3 gridGap 腿）；合计改判（前提组
  366 $CODE+$BVIEWS 恒 2、R31-3 pill 三文件合计恒 15、
  R31-5 CornerRect 合计恒 7 + 裸数字负腿扩两文件、
  R31-8 Capsule/Circle 合计恒 9/8、R31-9 cornerRadius 6
  合计恒 5、GA77-3 36 内缩零残留腿合计恒 0、IMG55-3
  双钩三文件合计恒 3、MD64-3 AnimImageView 消费三文件
  合计恒 5、MD64-4 带桶调用三文件合计恒 10、SVG42-3
  路由入口 $SRC+$BVIEWS+$FACE 合计恒 5、DT36-4 markerW
  三文件合计恒 2——皆同行算术和式、不增棘轮存量）；
  python 改指/扩源（DT46-7 argv 增 $BVIEWS、切片 1:13、
  want_tot [51…] → [28,0,0,0,1,1,0,0,0,0,7,23]；
  GA77-1/IT79 段源改 $BVIEWS；GA77-4 双源分读；TM85 /
  CE86 / SK89 / BF87A / DV90 拼接扩 $BVIEWS；SF84B
  普查源扩 $SRC+$BVIEWS（viaCache 三面键含
  image.imgtext）；TP70-1 行集改 $SRC+$BVIEWS 拼接
  （点名集不变）；FW94 AttachmentRow 锚改读
  MomentBlockViews.swift 文本（searchCapsule 锚仍读原
  文件））。DT46-6 扫描面经段普查核实不扩（段内
  @ScaledMetric(relativeTo 23 处皆代码行、scaledSize 与
  fontHub 观察皆 0）。新文件变量 BVIEWS 落码前普查与
  全部文件变量及取段变量无同名。
- 普查补规三本批实证：壳面机械扫掠（旧 verify 全部
  $SRC 壳模式 593 条，新旧原文件计数差）下降 29 条全数
  处置（上列改指/合计 + 判外注记三条：MemoItem
  .attIsImage( 4→3、block.cardFace 5→3、
  galleryDragTileIndex 5→2，BVIEWS 侧皆消费面、定义与
  $SRC 消费在位、has 恒立）；python 字面面扫掠另抓
  SF84B 与 TP70-1 两处扩源；CE86B / HB91 两 python 经
  逐项计数核验与迁出段无关（BVIEWS 侧相关字面皆 0）。
  全跑首轮新红恰 2：I5 CJK 门（平台名「哔哩哔哩」随
  CardBlockView 迁出，PLATFORM_NAMES 豁免按 B5/B6 先例
  随迁 MomentBlockViews.swift、口径不变）与 SVG42-3
  （文件行分发腿求和扩 $BVIEWS），处置后复跑零新红。
- 新断言组 [107] GS107（块视图余族）：-1 迁出单点 +
  原文件零残留（九锚：ListBlockView / GalleryBlockView /
  GalleryTileDropDelegate / MusicPillView / CardBlockView /
  ShareState / AttachmentRow / AttachmentBlockView /
  ImgTextBlockView）、-2 构建接线（49 遍 +
  blockviews.o ×2 + primary 在位）。ALL PASS 清单同步
  增 [107]。
- 双跑对账：基线（B8 worktree）824 ✓ / 6 ✗（产物缺失类
  环境红）→ B9 终跑 826 ✓ / 6 ✗；红集逐字一致，绿差集
  恰 = 计数 ok 串改判 + 新组 2 绿，棘轮同值 CNT=406 /
  FLOOR=34 / PRES=1408。
- 负对照两件（落码后文件副本突变、还原 sha256 复验恒
  等）：ListBlockView 桩回植 $SRC → GS107-1 恰红
  （825 ✓）；摘一遍 BlockViews 次级登记（49→48）→
  GS107-2 + DT46-6 恰红（824 ✓）。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。
- 操作注记：执行中途运行环境重启一次，/tmp 临时件
  （落码前备份与首轮基线输出）全失；以 git diff 纯删形
  态、新文件段哈希复验与 B8 worktree 基线复生（824 ✓ /
  6 ✗、红集逐字同）重建证据链，终态不受影响。负对照一
  的首次突变亦被重启打断于还原前，以尾行精确摘除恢复
  并以 diff 纯删形态复验后重做全程。

## 四之十一、B10 落地记录（分支 refactor/godfile-split-b10，基线 4c37734）

- 迁出一段（符号锚定位，计划行号为拆分前口径不用）：段 6
  编辑器文本族（基线行 2708–3709）1,002 行，sha256
  `1fc8001221ff17bad8b5b578a9906789b8da63cb6a8be08aeed99798f26db458`。
  内容：节头注释 + EditorTextView（自适应高度 UITextView，
  系统输入法组字：粘贴分流/三指撤销重做手势/undoManager
  钉 nil/noteXSelSelection）+ BlockTextView（UIViewRepre-
  sentable + Coordinator：didChange 组字守卫/认领入窗/
  智能前缀调用/前向合并 delegate 支/xsel 分段着色/
  contentH 自守卫）。下锚为段 8 ZoomableImageView 文档注释。
  MomentEditorText.swift 1,011 行（文件头 9 行 = 沿革注释
  + Foundation/SwiftUI/UIKit + 段原文），落码后段哈希在新
  文件复验恒等。原文件 19,205 → 18,202 行，git diff 纯删
  1,003 行（段 1,002 + 接缝空行 1）、零新增（删除前后头尾
  分段哈希复证）。本段为编辑器核心文本面、拼音组字生死
  门所在——纯搬移零行为变更，段哈希恒等即等价证据。
- 构建登记：新文件以全遍次级输入（49 遍）+ 自有 primary
  遍（置 blockviews primary 遍之后）+ editortext.o 入主
  链接行（blockviews.o 之后）登记（build-app2.sh 纯增 100
  行、零删改）；登记计数 49→50 改判 25 处检查值（B16-23、
  E47-8、X50-7×2、SB-2×4、PD71-4、PD72-3、TM85-4、
  CS88、GS93-2、TS95-7（python 内 sh.count）、GS96-2、
  GS98-2、GS99-2、GS100-2、GS101-2、GS102-2、GS103-2、
  GS104-2、GS105-2、GS106-2、GS107-2），带当前基数的
  ok 串同步 18 行，GS93-2 与 TS95-7 基数沿革链续 B10 句、
  CS88 ok 串沿革链续 B10 句；历史沿革数字（E47-8「35」、
  X50-7「各 37」）与 GS 组创建时基数注释照前批先例不动。
  结构复核：50 主遍 × 文件集全一致（DT46-6 集合对账）、
  2 widget 遍未动。
- verify 改指总账（锁内容逐字不变、逐处注沿革）：取段改
  指（T17-4 CLAIMSEG → $ETEXT；PD71-6 ETSEG → $ETEXT
  且 attemptInitialClaim/installWindowClaim 两计数改指；
  E43-1 E43SEG_DIDCHANGE → $ETEXT）；$SRC 直查改指（段
  距前提组 inset 腿、J14-11 dragInteraction 腿、T15-5
  claimInitialFocus 腿、J20-6 T.linkBlueUI 腿、DM45-3 三
  腿（.foregroundColor/baseColorUI/baseColor 喂点）、
  DM45-4 喂点腿、DT46-3 协调器四腿、E47-4 消费末腿、
  E47-5 正文侧两腿、E47-6 feedUndoCheckpoint 腿（bad 回
  显同步）、X50-3 菜单覆写四腿 + 在位分流腿、X50-4 收
  拢点/对账入口腿、EB63-9 传参腿、U68-8 contentH 腿）；
  合计改判（E43-2 调用点 $SRC+$ETEXT 恒 11、DM45-5
  doneTextUI 改指 $ETEXT + linkBlueUI 改判 CODE($SRC)+
  去注释 $MARKS+去注释 $ETEXT 恒 2、DT46-2 adjustsFont
  $SRC+$MDVIEWS+$ETEXT 恒 2、X50-3 全选/替换 $SRC+
  $ETEXT 恒 3/6、X50-4 收拢全集 $SRC+$ETEXT 恒 5、
  X50-6 令牌计数 $SRC+$TOKENS+$ETEXT 恒 7、FD58-2 两
  计数 $SRC+$ETEXT 恒 3——皆同行算术和式、不增棘轮存
  量）；python 改指/扩源（E47-1 普查行集改 $SRC+$ETEXT
  拼接（手势两入口随迁、点名集不变）、X51-3 普查行集改
  $SRC+$ETEXT 拼接、X51-4 主读面改指 $ETEXT（refresh/
  seg/ui.use 随 BlockTextView 迁）、DT46-7 扩读 $ETEXT、
  want_tot 尾加 0（段内 ScaledMetric/scaledSize/fontHub
  皆 0））。DT46-6 扫描面经段普查核实不扩（段内 fontHub
  观察 0、want_obs 无段内类型；集合对账为目录派生自动
  入集）。新文件变量 ETEXT 落码前普查与全部文件变量及
  取段变量（ETSEG 等）无同名。
- 普查补规三本批实证：壳面 + python 字面面机械扫掠（旧
  verify 全部 $SRC 字面模式 1,345 条，新旧原文件计数差）
  下降 72 条：空白/泛词碎片为提取伪影（非锁模式），其余
  逐一对应上列改指/合计/拼接处置；首跑真实新红 23 条全
  数在扫掠清单内、处置后复跑零新红。I5 CJK 门：段内
  CJK 字面量随全文件口径自动归类，无文件名限定豁免随
  迁，双跑无漂移。
- 新断言组 [108] GS108（编辑器文本族）：-1 迁出单点 +
  原文件零残留（两锚：EditorTextView / BlockTextView）、
  -2 构建接线（50 遍 + editortext.o ×2 + primary 在位）。
  ALL PASS 清单同步增 [108]。
- 双跑对账：基线（B9 worktree）826 ✓ / 6 ✗（产物缺失类
  环境红）→ B10 终跑 828 ✓ / 6 ✗；红集逐字一致，绿差
  集恰 = 计数 ok 串改判 18 行 + 新组 2 绿，棘轮同值
  CNT=406 / FLOOR=34 / PRES=1408。
- 负对照两件（落码后文件副本突变、副本还原后 sha256 复
  验恒等）：EditorTextView 桩回植 $SRC → GS108-1 恰红
  （827 ✓）；摘一遍 EditorText 次级登记（50→49）→
  GS108-2 + DT46-6 恰红（826 ✓，全量口径、同 B5/B6/B9
  先例）。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。
- 操作注记：本批备份与基线/各跑输出按补规六置持久目录
  ~/workspace/.scratch/b10（落码前三文件备份、段文本、
  基线与首跑/复跑/负对照/终跑输出全量留存），未用 /tmp
  承载证据件（/tmp 仅作文件头临时拼接、即用即弃）。

## 四之十二、B11 落地记录（分支 refactor/godfile-split-b11，基线 8e32ed1）

- 段界（符号锚）：段 37–42 = 基线 MomentApp.swift 第
  15556–17296 行（起于「子页骨架」节注释、终于
  LanguageView 闭合），共 1,741 行，sha256
  `bcab41d6f0c52e85b930a16df6926756fbdaae56b035cdb3c1a177bedf3c99af`。
  段内顶层声明恰 11 个：CompactTitle / ChromeView /
  SectionHeader / BackupSectionTitle / SetRow / BackupRow /
  SettingsView / BackupView / GesturesView / WeatherView /
  LanguageView（嵌套 BackupUI、SettingsNav、Sub、Toast、
  WeatherKeyEditor、Field 随行）。
- WeatherView 去向定判：**随设置族入 MomentSettings.swift**。
  普查证据：SettingsView 段内导航引用 WeatherView ×2、与各
  设置子页同列；其全部文案走 settings.weather* 键 11 处；
  骨架用设置原子 ChromeView + settingsContentFrame；嵌套
  WeatherKeyEditor 随行；对 WeatherService 的引用仅
  customKey / invalidateAfterKeyChange 消费关系（与
  BackupView 消费备份引擎同型），MomentWeather.swift 为
  纯服务、无视图——与设置族的耦合显著强于与服务文件。
- 搬移恒等：新文件 MomentSettings.swift 1,753 行 = 文件头
  12 行（沿革注释 + import Foundation/SwiftUI/UIKit）+ 段
  原文 1,741 行，尾 1741 行 sha256 与段哈希逐值恒等；
  MomentApp.swift 18,202 → 16,460 行，git diff 纯删 1,742
  行（段 1,741 + 接缝空行 1）、零新增，接缝 = ListView
  闭合 + 空行 + @main。
- 构建登记：build-app2.sh 纯插入 104 行、零删改（2,898 →
  3,002 行）——全 50 主遍次级输入各加 MomentSettings.swift
  一行、自有 primary 遍（settings.o）、主链接行加
  settings.o；各文件提及数齐 51。登记教训：
  MomentLiveOpsAttributes.swift 同名 primary 既是主遍
  （全量输入集）又是小组件遍（2 文件输入集）——widget 遍
  判别须以输入集为准、不得以 primary 名为准（首版脚本按名
  排除误伤主遍、计数 49/50 当场抓回）。
- verify 改判总账（新文件变量 SETVIEWS，定义块置 ETEXT
  之后，变量名已普查无同名覆盖）：
  - 计数锁 50→51 共 25 个条件位：B16-23（BridgeRestore）、
    E47-8、X50-7 ×2、SB-2 ×4、PD71-4、PD72-3、TM85-4、
    CS88、GS93-2、TS95-7（python）、GS96-2/GS98-2/GS99-2/
    GS100-2/GS101-2/GS102-2/GS103-2/GS104-2/GS105-2/
    GS106-2/GS107-2/GS108-2；带当前基数的 ok 串同步改判，
    CS88/GS93-2/TS95-7 沿革链续 B11 句；E47-8「35」、
    X50-7「各 37」为历史沿革数字不动；`-ge` 型下限锁
    （LiveOps/SvgRaster/Permissions 等）不受影响。
  - 取段改指 $SRC → $SETVIEWS：LV、SV、SHDR、BV、BV2、
    WV、SV2、CT30、BV36、BV40、SHT40、BTOASTSEG、
    PFSEG_SET/BAK/GES/WEA/LAN、CHROME（SA78-1）；直查改
    指：[1] 版本串 v_sw、[10] G 组序五行、S3/S6、W18-1
    四腿、B16-7 三腿、PC44-6 三腿、U68-6 两腿、SR-3
    python argv、TS95-4 落点计数（改自新文件计）。
  - 尾锚随迁（段留 $SRC、尾锚原指段内符号）：LV13、[30]
    LV、EMP30、PFSEG_HOME、I5 python ListView 块、F30-25
    python——尾锚一律改 /^@main/（基线文件内恰一处）。
  - $CODE 派生面重定义：$SRC + $SETVIEWS 两文件去注释行
    拼接（段只是换文件、内容恒等），保 [2] 工具链禁区与
    W18-2 对天气面的牙口；段内全部 $CODE 计数消费模式
    基线为 0、计数不变（已逐一实查）。
  - 合计改判（同行算术和式）：W18-8 调用合计（$SETVIEWS
    项替换 $SRC 项、总量恒 8）、SA78-1 调用普查文件表扩
    至六文件（恒 9）、SA78-2 底读/顶读合计各加 $SETVIEWS
    项（恒 10 / 恒 0）、R31-2 panel 合计恒 3、R31-3 pill
    合计恒 15、R31-8 Circle 合计恒 8、IPAD39-1 600 合计
    恒 2、IPAD39-6 toast 引用合计恒 2、IPAD39-7
    fileImporter 合计 ≥2、IPAD39-8 46 方合计恒 8、DM45-2
    onAccent 合计恒 5、DT46-5 封顶出现次合计恒 9、DT36-3
    frame(height: 44) 零残留腿扩两文件合计、BK40-2
    stagedStats 零残留腿扩两文件合计。
  - 分项改指：DT36-2 八 spec 拆两组——设置族四位点
    （min(f16, 24)/min(f17, 28)/min(f15, 28)/min(f25,
    25)，段内各恰一）改自 $SETVIEWS 计数，余四位点留
    $SRC。
  - 普查面扩读：DT46-6 扫描面 argv 增 $SETVIEWS（切片
    [4:7]→[4:8]，段内 fontHub 观察点恰 11、want_obs 名集
    不变）；DT46-7 argv 增 $SETVIEWS（13→14 文件、切片
    [1:14]→[1:15]，want_tot 尾加 0——段内 @ScaledMetric
    恰 0、scaledSize 派生 32 与 want 逐名守恒）。
  - 负腿防假绿：[4] meta 写死负腿与 M8 零残留腿扩查两
    文件（折入原 grep 行多文件形，PD73 PRES 不增、棘轮
    1408 不动——首跑 PRES 1410 系两腿各增一行 grep -q
    所致，折回后复原）。
  - 判外注记：SA78-3 / SA78-4——段内其全部模式基线为 0
    且 SA78-3 注释明定「MomentApp 内」口径，两锁不动、
    判外理由已注于各锁注释。
  - BK40 归属纠正：STG40/CSI40 留 $SRC——stageImport /
    commitStagedImport 定义是 Library 方法（基线 1950 /
    2003 行）、不在段内，段内仅调用点（普查一度误判、
    以定义锚实查纠正）。
- 补规三机械扫掠：基线 verify 字面模式 805 条（壳正则 +
  定串 + python 字面面），新 $SRC 计数下降 50 条、union
  （$SRC+$SETVIEWS）全部复原（唯一差 = 注释剔除模式本
  身计入新文件头注释行，属预期）；下降条逐一对账至上列
  改指/合计/取段消费/判外。首跑 817 ✓ / 19 ✗，预期外红
  13 格（R31-2/R31-3/R31-8、IPAD39-1/6/7/8、PC44-6、
  DM45-2、DT46-5、U68-6、PD73-1、TS95）逐格按上账处置
  后全绿。
- 新组 [109] GS109：-1 设置族迁出单点 + 原文件零残留
  （六锚 $SRC 恒 0 / $SETVIEWS 恒 1）、-2 构建接线
  （51 遍 + settings.o ×2 + primary 在位）；ALL PASS
  清单同步增 [109]。
- 双跑对账：基线（B10 worktree）828 ✓ / 6 ✗（产物缺失类
  环境红）→ B11 终跑 830 ✓ / 6 ✗；红集逐字一致，绿差集
  恰 = GS109 新组 2 绿，棘轮同值 CNT=406 / FLOOR=34 /
  PRES=1408；终跑双跑输出逐字一致。
- 负对照两件（落码后文件副本突变、副本还原后 sha256 复
  验恒等）：SettingsView 桩回植 $SRC → GS109-1 恰红
  （829 ✓）；摘一遍 MomentSettings.swift 次级登记
  （51→50）→ GS109-2 + DT46-6 恰红（828 ✓）。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。
- 操作注记：本批备份与各跑输出按补规六置持久目录
  ~/workspace/.scratch/b11（落码前三文件备份、段文本与
  六分块、基线/首跑/复跑/负对照/终跑输出、扫掠脚本与
  结果、落码后 sha 清单全量留存）。

## 四之十三、B12 落地记录（分支 refactor/godfile-split-b12，基线 da701f4）

- 段界（符号锚）：段 2+3+4 = 基线 MomentApp.swift 第
  61–2706 行（起于「块状态」节注释、终于 Library 闭
  合），共 2,646 行，sha256
  `7b93059a86ee06f9a7065acda45200975e882bfda176c7f495857eefb08a5ffc`。
  段内顶层声明恰 4 个：BlockState / MemoItem / BootMode /
  Library（嵌套 BridgeRestoreOutcome、ImportOutcome、
  OpenMode、BackupOp 随行）。段前邻 = Clock（留 $SRC）、
  段后邻 = ZoomableImageView（留 $SRC）。
- 搬移恒等：新文件 MomentLibrary.swift 2,657 行 = 文件头
  11 行（沿革注释 + import Foundation/SwiftUI/UIKit；段内
  无框架符号直用、仅注释提及 UITextView）+ 段原文 2,646
  行，尾段 sha256 与段哈希逐值恒等；MomentApp.swift
  16,460 → 13,813 行，git diff 纯删 2,647 行（段 2,646 +
  接缝空行 1）、零新增，删除内容与「段 + 空行」逐字节一
  致（两侧哈希同值），接缝 = Clock 闭合 + 空行 +
  ZoomableImageView 文档注释。
- 桥面普查（本批特别项）：MomentBridgeUITest / Tools /
  Scenarios 对 Library / BlockState / MemoItem 提及
  44 / 52 / 38 处、Library 成员引用 30 个互异名——全为
  同模块编译期引用；桥三文件零 `MomentApp.swift` 文件
  名引用、无段位置假设 → 桥文件不动、无停点。
- 构建登记：build-app2.sh 纯增 104 行、零删改（3,002 →
  3,106 行）——全 51 主遍次级输入各加 MomentLibrary.swift
  一行、自有 primary 遍（library.o）、主链接行加
  library.o；各文件提及数齐 52。DT46-6 同口径本地复算：
  52 主遍输入集全 == 目录派生期望集 E、widget 两遍未动。
- verify 改判总账（新文件变量 LIBRARY，定义块置 SETVIEWS
  之后，变量名已普查无同名覆盖）：
  - 计数锁 51→52 共 25 个条件位：B16-23（BridgeRestore）、
    E47-8、X50-7 ×2、SB-2 ×4、PD71-4、PD72-3、TM85-4、
    CS88、GS93-2、TS95-7（python）、GS96-2/GS98-2/GS99-2/
    GS100-2/GS101-2/GS102-2/GS103-2/GS104-2/GS105-2/
    GS106-2/GS107-2/GS108-2/GS109-2；带当前基数的 ok 串
    同步改判，CS88/GS93-2/TS95-7 沿革链续 B12 句；E47-8
    「35」、X50-7「各 37」为历史沿革数字不动；`-ge` 型下
    限锁不受影响。
  - 取段改指 $SRC → $LIBRARY：TP（H5）、RL13、JUDGE13、
    BOOTSEG、LD13、SUSP13、RESU13、PS37、CSI40、STG40、
    HS54、AVT、RL73、BR73、SEG35A、RF30；python 入参改
    指：R13-2、R13-18、R19-3、R19-13、MC92（第三入参）、
    [6] CJK 普查（增第三入参、Library 块改自 liblines）。
  - 直查改指 $LIBRARY：[4] quarantined/SMOKE/
    attachmentNamesJson、H5 updatedAt 腿、微差16 两腿、
    J1-7 三腿、J1-8 两腿、R13-11 三腿、R13-12 两腿、
    SH-1/2/3 三计数、T15-1 两计数 + memosVersion 腿、
    T15-6 CREATE avatar 腿、B16-6 两腿、B16-23 内部同路
    腿、R19-2 五腿、R19-4、R19-5 四腿、R19-6 四腿、
    R19-7 两腿、R19-11 两腿、R19-14（P2-4）两腿、
    R19-15a 两腿、BK40-1 ImportOutcome 计数、U68-1 两定
    义腿、U68-8 contentH 腿、IX83-2 prime 计数、LV62-4
    三计数、PD72-5 cardFace 计数、CG66-4 两定义腿、
    MD35-1 计数。
  - 合计改判（同行算术和式）：R13-7 guard 计数
    $SRC+$LIBRARY ≥3（段 2 + 原文件 1）、CG66-4
    cardMenuTypes.contains 两文件合计恒 2（各 1）、
    B34-6 LiveOps start/end 四文件合计（基数 4/5 不
    变）、BK40-2 stagedStats 零残留和式增 $LIBRARY 项
    （恒 0）。
  - 负腿折入两文件同查（零残留保牙口、段内现皆 0）：
    微差16 deletionWork、J1-7 inner.count、J1-8
    imageExts、MD35-2 点式散写两腿、LV62-4 step 机器词
    两腿、PD72-5 isImageAttachment；R19-11 横幅键腿改两
    文件 OR 在位（Library 同源文案函数 + ListView 渲染
    点、与原 has 等价）。
  - $CODE 派生面重定义：$SRC + $SETVIEWS + $LIBRARY 三
    文件去注释行拼接；段内全部 $CODE 消费模式实测含量
    恒 0（frame366/wantsInitialFocus/Color(red:/linkBlueUI/
    launchMark( 等逐项为 0），扩面零计数影响、禁区牙口
    不变。
  - 普查面扩读：DT46-7 argv 增 $LIBRARY（14→15 文件、
    切片 [1:15]→[1:16]，want_tot 尾加 0——段内
    fontHub/ScaledMetric/scaledSize 皆 0 实测）；DT46-6
    不扩面（同三项段内皆 0、其禁区集为文件名字面集、
    新文件经 DT46-6 集合对账自动在册）；R13-17 配对扫
    描增 $LIBRARY 为第三入参拼接（attachTypes/watchdog
    两 skip 行随段迁出）。
  - I5 文件名限定分类面随迁：seedMemos 声明域自
    MomentApp.swift 扩至 MomentLibrary.swift（段归类同
    迁）；文件名限定豁免中 timing 赋值与「此刻备份_」
    前缀两面随迁 MomentLibrary.swift；AUTONYMS/哔哩哔
    哩/点击输入/failNote/kw 五面段内实测零命中、不迁；
    「无标题」经 wikiKey（FUNC_SPANS 全文件口径）自动
    归类。
  - 判外注记：F30 census（ListView 段内定义锚 find、
    段内同名提及为调用/注释伪影）、SK89/DV90（段内提及
    为纯文本、锚提取在 $BVIEWS）、E47-1（段内 undo()
    恒 0）、HM65-5/TM85（机制模式段内恒 0）、CE86B
    （"delete" 为 UITEST 侧检查）、T-1/F29/DT36-2（段内
    模式恒 0）、R19-15b（段内 readonlyEntryBlocked 调
    用恒 0）、TS95（段内无文字大小面）——各锁不动、理
    由已注于相关锁注释或本记录。
- 补规三机械扫掠：两轮（首轮正则在 `"$(...' 嵌套引号处
  漏提 IX83-2 prime 一条、双通道重扫补正——扫掠脚本提
  取口径本身亦须防嵌套引号吞模式，本批立此注记）：壳
  面 849 + 双通道 1,174 模式、python 面 66 块两轮，计数
  下降逐一对账至上列改指/合计/扩读/判外；首跑 830 ✓ /
  8 ✗，预期外红 2 格（B16-6 bootApplied 两腿漏改指、
  PD73-1 棘轮 +5 CNT/+3 PRES——新增两文件负腿分行所
  致，按 B5 先例改同行算术和式/同行折入收口、不抬帽）
  处置后全绿、棘轮复原 406/34/1408。
- 新组 [110] GS110：-1 数据层迁出单点 + 原文件零残留
  （四锚 $SRC 恒 0 / $LIBRARY 恒 1）、-2 构建接线
  （52 遍 + library.o ×2 + primary 在位）；ALL PASS
  清单同步增 [110]。
- 双跑对账：基线（B11 worktree）830 ✓ / 6 ✗（产物缺失
  类环境红）→ B12 终跑 832 ✓ / 6 ✗；红集逐字一致，绿
  差集恰 = 计数改判 ok 串（51→52）+ GS110 新组 2 绿，
  棘轮同值 CNT=406 / FLOOR=34 / PRES=1408。
- 负对照两件（落码后文件副本突变、副本还原后 cmp 恒
  等）：Library 定义回植 $SRC → GS110-1 恰红；摘一遍
  MomentLibrary.swift 次级登记（52→51）→ GS110-2 +
  DT46-6 恰红（余文件计数锁不受扰——摘单文件单遍只
  降该文件计数，判别精确）。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。
- 操作注记：本批备份与各跑输出按补规六置持久目录
  ~/workspace/.scratch/b12（落码前三文件备份、段文本、
  基线/首跑/复跑/负对照/终跑输出、双轮扫掠脚本与结
  果、构建登记脚本、删除行存证全量留存）。

## 四之十四、B13 落地记录（分支 refactor/godfile-split-b13，基线 1968d07）

- 段界（符号锚）：段 18+19+20+21 = 基线 MomentApp.swift
  第 5068–9211 行（起于 CardEditSheets 文档注释、终于
  EditorHeaderView 闭合），共 4,144 行，sha256
  `9c386a4ba1bb4f35978f3c95945ae7a47af38597e4a1e6efd57272c30eebeab1`。
  段内顶层声明恰 5 个：CardEditSheets / BlockRow /
  scalarPrefix / EditorView / EditorHeaderView。段前邻 =
  DragPressEngine 墓碑注释（留 $SRC）、段后邻 = 首页派
  生 extension MemoItem（留 $SRC）。
- 搬移恒等：新文件 MomentEditorView.swift 4,154 行 = 文
  件头 10 行（沿革注释 + import Foundation/SwiftUI/
  UIKit/UniformTypeIdentifiers；段内 UTType 直用 1 处）
  + 段原文 4,144 行，尾段（第 11 行起）sha256 与段哈希
  逐值恒等；MomentApp.swift 13,813 → 9,668 行，git diff
  纯删 4,145 行（段 4,144 + 接缝空行 1）、零新增，以备
  份重构期望文件 cmp 逐字节一致，接缝 = Drag 注释 + 空
  行 + 首页派生节注释。
- 段耦合普查：@ScaledMetric 27（EditorView 14 /
  EditorHeaderView 8 / BlockRow 5）；fontHub 观察
  EditorView、EditorHeaderView 各 1；@State 仅
  @StateObject 与一处注释（禁区安全）；段内 min(f…)
  封顶 5 处与 DT36-2 首组四 spec 恰合。
- 构建登记：build-app2.sh 纯增 106 行、零删改——全 52
  主遍次级输入各加 MomentEditorView.swift 一行、自有
  primary 遍（editorview.o）、主链接行加 editorview.o；
  各文件提及数齐 53。DT46-6 同口径：53 主遍输入集全 ==
  目录派生期望集 E、widget 两遍以输入集判别未动（补规七）。
- verify 改判总账（新文件变量 EVIEW，定义块置 LIBRARY
  之后，变量名已普查与 EVSTART 等无同名覆盖）：
  - 计数锁 52→53：grep -c 检查值 27 处、ok 串 21 处、
    TS95 python `!= 52` 与消息、GS110-2 注释改判（52 遍
    次级 + primary = 53）；沿革链续句四处（CS88 ok 串、
    GS93-2 注释链、TS95-7 注释、B16-23 后置注释）。
  - $CODE 派生面扩为四文件拼接（+$EVIEW）；errBadgeLayer
    负腿同行折入两文件。
  - 取段改指 $EVIEW：前提组 hstart/hend/HDR/HDR2（hend
    无后继以文件尾兜底）、BROW、BR、LF、MP、CAP、HDR、
    HDR29、HDR36（尾锚在 $EVIEW 无对、抽至文件尾等价）、
    EDHDR、WC（T17-11）、SL（J20-13）、ACTSEG、ent
    （T26-3）、CW、DOCKDEF、EXP29、FIN29、CT37、
    E43SEG_ESC、SLASHROW、EB63SEG_DS、EB63SEG_SL、
    OL66、SBEDT。
  - IB 尾锚改判（两处：R21-6、S23-7）：EditorHeaderView
    随段迁出后，IB（ImageBlockView 段，留 $SRC）尾锚由
    EditorHeaderView 改判其后继 extension MemoItem（三
    腿命中皆在 ImageBlockView 本体、锁内容不变）。
  - 直查/计数改指 $EVIEW（逐处注沿革）：AUD-C-04
    EVSTART/EVLANG、J14-5 两打点腿、J14-6 三腿、
    PFSEG_EDIT、段距前提组 gap/VStack 两腿、拾起框前
    提组 (dim−8)/dim 腿、#52 斜杠两腿（负腿折入两文
    件）、J1-2 五腿（负腿折入）、J1-7 形态腿、T15-4
    三腿、T15-8 三腿、T17-9 两腿、T17-11 原点账两腿、
    T17-12 155 两计数 + viewH 三腿（168 零残留两腿改
    两文件合计恒 0）、J20-1 三腿、J20-3 两腿、J20-4
    公式两腿（slashAnchorX/SLASH 打点在 EditorModel
    留 $SRC）、J20-5 四腿、J20-14、R21-9 两三元腿
    （写死负腿同扩）、S23-8 menuPanelH 腿（撑满负腿
    同扩）、T24-12 同源计数 + titleGeometry 腿、B25-5
    三腿、B25-U4a-5 五腿、B25-U4a-6 调用腿、F29-2 四
    计数腿（旧喂入零腿改两文件合计恒 0）、F29-6 两计
    数腿、F29-7 三计数腿、E4-3 两腿、M33-3、M33-5
    allowVideo 计数（UTType/loadFileRepresentation 留
    $SRC）、DT36-5 正腿（零腿改两文件合计恒 0）、
    DT36-6 四计数腿、DT36-7 216/246 两腿、TC37-2 计
    数、IPAD39-2 两腿、IPAD39-3 计数、IPAD39-4 两腿、
    E47-5 onUndoKey 接线腿（keyboardZ 留 $SRC）、
    EB63-5 四腿、EB63-6 调用计数、U68-2 三腿、U68-4
    五腿、PD71-8 双消费两腿、PD72-5 分发两腿、
    SA78-2 safeBottom 写点、SA78-3 键盘式、SA78-4 顶
    59、GA77-2 消费计数、DT46-1 SF46A 改自 $EVIEW 计
    数（白名单 2 随 capsuleHeight 同迁）。
  - 合计改判（同行算术和式）：R21-4 旧判别零残留两腿
    两文件合计恒 0 + 共消费腿改指、CG66-4
    cardMenuTypes.contains 三文件合计恒 2、R31-2
    panel 计数三文件合计恒 3（清零腿同扩）、R31-3
    pill 五文件合计恒 15、R31-8 Capsule/Circle 含
    $EVIEW 合计恒 9/8、R31-9（4/14 改指 $EVIEW；
    6/10/18 改判含 $EVIEW 合计恒 5/3/0；1.5 改判
    $SRC+$MDVIEWS+$EVIEW 合计恒 2）、M33-4 调用计数
    两文件合计恒 3 + movie 判据腿改指、DM45-2
    onAccent 四文件合计恒 5、DM45-7 checkBorder 三
    文件合计恒 2、IPAD39-1 600 三文件合计恒 2、
    IPAD39-7 fileImporter 三文件合计 ≥2、IPAD39-8
    46 四文件合计恒 8、X50-6 令牌四文件合计恒 7 +
    覆盖判定计数改指、SA78-2 底读六文件合计恒 10 /
    顶读六文件合计恒 0、SA78-3 裸式两文件合计恒 5、
    SA78-4 三零腿两文件合计恒 0、SB-19 inputChanged
    两文件去注释合计恒 8 + bandTriggerProbe 两腿改
    自 SBAPP2E、U68-8 两写腿改指 + 负腿同扩。
  - python 普查面扩：E47-1 行集扩 $SRC+$ETEXT+$EVIEW
    拼接（菜单两入口随 EditorHeaderView 同迁、点名集
    与归名口径不变）；CE86 源扩 $SRC+$BVIEWS+$EVIEW
    拼接、CE86B 源扩 $SRC+$EVIEW 拼接（计数与零残留
    期望不变）；TM85 源已含 $EVIEW 拼接，ImgText 段
    尾锚由 extension MemoItem 改判 $EVIEW 首声明
    struct CardEditSheets（B9 的「抽至拼接尾」口径随
    拼接序变更失效，锚前仅新文件头、计数期望不变）；
    DT46-5 同行加 $EVIEW 项（总量恒 9）；DT46-6 argv
    增 $EVIEW、切片 [4:8]→[4:9]；DT46-7 argv 增
    $EVIEW、切片 [1:16]→[1:17]、want_tot 改判
    [1,0,0,0,1,1,0,0,0,0,7,23,0,0,0,27]（$SRC
    ScaledMetric 28−27=1 仅 ImageBlockView）；DT36-1
    普查文件集扩 MomentEditorView.swift（白名单 2 处
    随 capsuleHeight 同迁、口径不变）；DT36-2 首组四
    spec 整组改自 $EVIEW 计数。
  - 判外注记：F30 census / F30MR25 / HM65 / R19-15 /
    SK89 / DV90 / HB91 / TP70——python 普查源内段内
    字面虽有下降，逐锁核对其锚与计数域皆不涉段内落
    点（F30 census 锚在 ListView、SK89/DV90 body 提
    取在 $BVIEWS、HB91 段内检查为零残留式、TP70 段
    归属计数口径不变），全跑实证不红、锁不动。
- 补规三机械扫掠：壳面 1,092 模式 + python 面 66 块
  （双通道提取防嵌套引号吞模式），计数下降 148 条逐
  一对账至上列改指/合计/扩面/判外，余皆泛词碎片提取
  伪影；首跑 758 ✓ / 82 ✗（环境红 6 + 新红 76）→ 逐
  组处置后终跑收口。
- 新组 [111] GS111：-1 编辑器视图族单点落位（五锚
  $SRC 恒 0 / $EVIEW 恒 1）、-2 构建接线（53 遍 +
  editorview.o ×2 + primary 在位）；ALL PASS 清单同
  步增 [111]。
- 双跑对账：基线（B12 worktree）832 ✓ / 6 ✗（产物缺
  失类环境红）→ B13 终跑 834 ✓ / 6 ✗；红集逐字一致，
  绿差集恰 = 计数改判 ok 串（52→53，21 条）+ GS111
  新组 2 绿，棘轮同值 CNT=406 / FLOOR=34 / PRES=1408。
- 负对照两件（落码后文件副本突变、副本还原后
  sha256 恒等）：EditorView 定义桩回植 $SRC →
  GS111-1 恰红；摘一遍 MomentEditorView.swift 次级
  登记（53→52）→ GS111-2 + DT46-6 恰红。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全
  过；Swift 真编译归组版 smoke，同前批口径。
- 操作注记：本批备份与各跑输出按补规六置持久目录
  ~/workspace/.scratch/b13（落码前三文件备份、段文
  本、基线/首跑/三轮复跑/负对照/终跑输出、扫掠脚本
  与结果、计数锁与构建登记脚本、落码后副本全量留存）。

## 四之十五、B14 落地记录（分支 refactor/godfile-split-b14，基线 eaeeeed）

- 段界（符号锚）：段 15+16 = 基线 MomentApp.swift 第
  731–5061 行（起于「斜杠命令表」节注释、终于 EditorModel
  闭合），共 4,331 行，sha256
  `ceabb30e61f6d8f562d4156e1420a2184f30f6597acbab75e5b2b9c77afcda97`。
  段内顶层声明恰 5 个：SlashCmd / SlashCmds / ImageTarget /
  EditorScrollState / EditorModel。段前邻 = ShareSheet
  （留 $SRC）、段后邻 = DragPressEngine 墓碑注释 + 首页派
  生 extension MemoItem（留 $SRC、冻结区）。
- 搬移恒等：新文件 MomentEditorModel.swift 4,341 行 = 文件
  头 10 行（沿革注释 + import Foundation/SwiftUI/UIKit；
  段内 UTType 仅注释提及、无直用，不引 UniformTypeIden-
  tifiers）+ 段原文 4,331 行，尾段 sha256 与段哈希逐值恒
  等；MomentApp.swift 9,668 → 5,336 行，git diff 纯删
  4,332 行（段 4,331 + 接缝空行 1）、零新增，删除内容与
  「段 + 空行」逐字节一致，接缝 = ShareSheet 闭合 + 空行
  + Drag 墓碑注释。
- 桥面普查（本批特别项，结论：不动、无停点）：桥三文件
  （UITest/Tools/Scenarios）对 EditorModel 提及 17/1/2 处、
  SlashCmd(s) 2/0/0 处——全为同模块编译期类型/成员引用
  （函数签名形参、扩展归属注释）；桥全文件零
  `MomentApp.swift` 文件名引用、无段位置假设 → 桥文件不动。
- 构建登记：build-app2.sh 纯增 106 行、零删改——全 53 主
  遍次级输入各加 MomentEditorModel.swift 一行、自有 primary
  遍（editormodel.o）、主链接行加 editormodel.o；各文件提
  及数齐 54。DT46-6 同口径本地复算：54 主遍输入集全 ==
  目录派生期望集 E、widget 两遍以输入集判别未动（补规七；
  登记脚本首轮漏 editorview 自有遍的次级输入一行、复算当
  场抓出补正——主遍输入集逐遍复算不可省）。
- verify 改判总账（新文件变量 EMODEL，定义块置 EVIEW 之
  后，变量名已普查无同名覆盖）：
  - 计数锁 53→54：grep -c 条件位 28 处（$SH 21 +
    build-app2.sh 直引 7）、ok 串「53 遍」23 处、TS95
    python `!= 53` 与消息、GS110-2/GS111-2 头注基数改判
    （53 遍次级 + primary = 54）；沿革链续句四处（CS88
    ok 串、GS93-2 注释链、TS95-7 注释、B16-23 后置注释）。
  - 取段改指 $SRC → $EMODEL（24 处，改指后取段与基线逐
    字节同值）：SLSEG、E3SEG_MENU/SLASH/SMART、SEG35B、
    SEG35C、SS37、E43SEG_SMART/SLASH/PASTE、FD58SEG_B/L、
    EB63SEG_US/AL/MB/AIS/AS/CD、CM66、EC66、MB66、MF66、
    LB66、LF66。IB 两处（R21-6/S23-7）区间因段迁出收缩
    （166,264 → 11,954 字）——三腿命中皆在 ImageBlockView
    本体、锁内容不变，补 B14 沿革注、不改指。
  - 直查改指 $EMODEL（逐处注沿革，含脚本批量注 55 锁）：
    I4/J1-1/J1-4/0.9.46 斜杠面、J20-4 两腿（slashAnchorX/
    SLASH 打点）、T15-5 两腿、T15-7 两腿、T17-4/T17-8、
    B25-U4a-6、B25-E3-1/3/4/5/6（含 swappos/prompos/
    calloutpos 位置提取与 sed 窗口同迁）、E4-2/E4-4、
    M33-1/M33-2、E43-2/E43-3（第三腿转义模式
    `blocks\[li - 1\]` 定串扫掠漏网、终轮红集抓出补指）、
    EB63-4/6/9、FD58-1/4/5、E47-2/4/5/6/9、AU54-2、
    J14-6/J14-11 相关腿、DM45-6、PD71-7/PD71-8、PD72-2
    三腿、CG66 取段面、X50-4、TC37-3（SS37 已含）。
  - 合计改判（同行算术和式、项换文件、合计值不变）：
    M33-4 addVideoBlock(fileId: 计数 $SRC 项 → $EMODEL
    项（定义随段迁、调用留 $EVIEW）；X50-3 三式
    （selectAllXSel/replaceXSel/collapseXSel）$SRC 项 →
    $EMODEL 项；FD58-2 两式（mergeBlockForward(/
    mergeListItemForward()$SRC 项 → $EMODEL 项；TP70-1
    直拼计数式 $SRC 项 → $EMODEL 项（editor.presentImage-
    Page( 定义随段迁）。
  - T15-6 七腿分流：dest 日志本体在 $EMODEL（$SRC 仅余
    注释提及）改指 $EMODEL；claim/kb/settle/traceBody-
    Passes 改指 $EMODEL；listpass 留 $SRC；avatar 留
    $LIBRARY（B12 口径不变）。
  - T-1 改判：正腿（imgpage.untitled 恰 1）改指 $EMODEL；
    负腿（?? "图片" 零残留）扩查 $SRC + $EMODEL 两文件。
  - E47-7 第二腿 merged= 计数改指 $EMODEL（承接行腿已随
    批量改指）。
  - X50-1 点名集改判：xsel 声明登记集文件名 MomentApp
    .swift → MomentEditorModel.swift（声明行逐字不变、
    头注同步改判）。
  - python 普查面扩：CE86 源 +$EMODEL 拼接（谓词本体
    isCardEditing/enterCardEdit 随段迁）、CE86B 源
    +$EMODEL 拼接（noteRowTap/退出接线随段迁）、E47-1
    行集 +$EMODEL 拼接（undo/redo 定义 + handleKey 段随
    段迁）、TP70 行集 +$EMODEL 拼接（presentImagePage
    定义 + ImageTarget 构造点随段迁；段内无调用点、归属
    口径不变）、X51-3 行集 +$EMODEL 拼接（tvForBlock/
    hitOffset 两定义随段迁）；Lang 键齐全 python 增收
    $EMODEL（段独占键 errbadge.pdf_failed/imgpage.
    untitled/slash.recent 三键防覆盖静默丢失）。
  - I5 文件名限定分类面随迁：kw 行豁免（SlashCmds 24 条
    关键词行）与 PH_TEMPLATES 两值（图文卡占位模板）随
    迁 MomentEditorModel.swift；AUTONYMS/平台名/timing/
    failNote/此刻备份_ 五面段内实测零命中、不迁。
    FUNC_SPANS 中 applyInlineSlash/applyLink 两函数段随
    段迁出后由全文件口径自动归类（口径不变）。
  - $CODE 派生面扩为五文件拼接（+$EMODEL）；段内全部
    $CODE 消费模式实测含量恒 0（Section/@State/Photos-
    Picker/VideoPlayer/frame366/Color(red:/linkBlueUI/
    launchMark( 等逐项为 0），扩面零计数影响、禁区牙口
    不变。
  - 普查面扩读：DT46-7 argv 增 $EMODEL（17→18 文件、切
    片 [1:17]→[1:18]，want_tot 尾加 0——段内 Scaled-
    Metric/scaledSize/fontHub 皆 0 实测）；DT46-6 不扩面
    （同三项段内皆 0、观察点名集不涉段内落点、新文件经
    DT46-6 集合对账自动在册，同 B12 处置）。
  - 判外注记：F30 census/F30MR25（锚在 ListView、计数域
    不涉段内落点）、R19-15b（段内 readonlyEntryBlocked
    调用恒 0）、[6] I3 块（范围为 Fmt/ErrBadge/MemoItem
    扩展/ListView/Library notice，段不在域内）、TM85/
    BF87A/DV90/HB91/SK89（全跑实证不红、计数域不涉段内
    落点）、D7 动态键深检（全文件扫描、48 条 slash.* 键
    归属随段自动改挂新文件、键集不变）——各锁不动、理由
    如注。
- 补规三机械扫掠：四通道——定串通道（486 模式、下降 108
  条全 MOVED-ALL 零丢失）、双引号 + 正则通道（225 模式、
  下降 41 条全 MOVED-ALL，1 条字符级提取伪影）、取段通
  道（53 处 $SRC 取段逐一实跑对账：24 处改指、IB 2 处判
  外、余不变）、负腿专项通道（零残留腿模式在段内者仅
  GS112-1 自身五腿）；双落点模式仅 'CREATE dest' 一条
  （已按 T15-6 分流处置）。首跑 740 ✓ / 100 ✗ → 逐组处
  置后终跑收口（中途红集 94 → 53 → 4 → 0 新红）。
- 新组 [112] GS112：-1 编辑器模型层迁出单点 + 原文件零
  残留（五锚 $SRC 恒 0 / $EMODEL 恒 1）、-2 构建接线
  （54 遍 + editormodel.o ×2 + primary 在位）；ALL PASS
  清单同步增 [112]。
- 双跑对账：基线（B13 worktree）834 ✓ / 6 ✗（产物缺失类
  环境红）→ B14 终跑 836 ✓ / 6 ✗；红集逐字一致，绿差集
  恰 = 计数改判 ok 串 21 条 + D7 动态键归属改挂 48 条 +
  GS112 新组 2 绿，棘轮同值 CNT=406 / FLOOR=34 /
  PRES=1408。
- 负对照两件（落码后文件副本突变、副本还原后 sha256 恒
  等）：EditorModel 定义桩回植 $SRC → GS112-1 恰红；摘
  一遍 MomentEditorModel.swift 次级登记（54→53）→
  GS112-2 + DT46-6 恰红。
- swiftc -parse 两文件（新文件 + MomentApp.swift）全过；
  Swift 真编译归组版 smoke，同前批口径。
- 拆分后文件清单（app 目录 *.swift 全 54 件，行数）：
  MomentApp.swift 5,336（终态构成见收官小结）；
  拆分链产物 17 件——MomentWeather.swift 514、
  MomentExport.swift 297、MomentVideoViews.swift 270、
  MomentImagePage.swift 227、MomentDiag.swift 790、
  MomentDiagView.swift 800、MomentMarks.swift 329、
  MomentLang.swift 217、MomentMediaDecode.swift 537、
  MomentTokens.swift 803、MomentMdViews.swift 1,190、
  MomentBlockViews.swift 1,449、MomentEditorText.swift
  1,011、MomentSettings.swift 1,753、MomentLibrary.swift
  2,657、MomentEditorView.swift 4,154、MomentEditorModel
  .swift 4,341；其余 36 件为既有独立文件（桥族 11、状态
  栏 3、LiveOps 3、XSel 2、Title 2 与 Launch/Ops/Rescue/
  Drag/EditorTransition/FontFactory/ImageFace/ImageLoad/
  CappedScroll/SplashHost/Permissions/SvgRaster/TextSize/
  TreeWait/Undo/BlockKind 各 1），全目录合计 55,925 行。
- 操作注记：本批备份与各跑输出按补规六置持久目录
  ~/workspace/.scratch/b14（落码前三文件备份、段文本、
  基线/四轮跑/负对照/终跑输出、四通道扫掠脚本与结果、
  处置表、构建登记与改指脚本、落码后副本全量留存）。

## 四之十六、图标批落地记录（分支 refactor/icons-single-source，基线 90d029e）

- 批序补记 ⑤ 销账：图标集 MomentIcons.swift 独立成批办结，全文
  见 docs/archive/godfile-split/refactor_icons_single_source.md。现行重普查
  （54 文件）：直接消费 43 点 + 定义点 86 点 = 129 点 / 76 个
  不同符号值 / 13 个消费文件；`enum Icons` 静态常量 76 个为唯
  一定义点，消费面改引后 Icons.* 引用 138 处、两形态字面量零
  残留；只收符号名一维，呈现参数（字号/字重/颜色/渲染模式）
  留消费点不动。判外三类自持不变（widget LiveOpStyle 单独编
  译不可引、开屏 Canvas 路径、DinoView SVG 路径，均零或自持
  SF 字面）。
- 构建登记 54→55（build-app2.sh 纯增 110 行）；verify 计数锁
  改判 29 条件位 + ok 串 23 行，新组 [113] GS113（单源定义/
  零残留普查/判外自持/构建接线）；既有锁改指 5 组（W18-4/
  M33-1/DL59-1/PU60-1/MD64-5，锁值不变、值腿折入同行）。
- 双跑对账：基线 836 ✓ / 6 ✗ → 终跑 840 ✓ / 6 ✗，红集逐字
  一致、绿差集恰为预期，棘轮同值 CNT=406 / FLOOR=34 /
  PRES=1408。负对照三件恰红（消费点回植字面 → GS113-1b；
  摘 bellBadge 定义 → GS113-1a + PU60-1；摘一遍登记 →
  GS113-3 + DT46-6）。swiftc -parse 14 文件全过，真编译归
  组版 smoke。证据 ~/workspace/.scratch/b15。

## 四之十九、B17（Color(hex:) 收编）落地记录（分支 refactor/godfile-split-b17，基线 418daec）

- 性质：拆分附带收编（非整段迁移）——段 45 开屏族「不拆」裁定不动，只删
  MomentApp.swift 内的重复 hex 解析器（原 5034–5048 的 `private extension
  Color { init(hex:) }`，14 行整段删除），在 MomentTokens.swift 立全仓单源
  `extension Color { init(hex:) }`（T 枚举后、extension UIColor 前）。
- 等价要点（报告 refactor_colorhex_consolidate.md 有三处语义对表）：旧 init
  与 T.rgbOf/colorOf 有两处分叉——失败回退旧回白 0xFFFFFF、colorOf 回
  .clear；接受形态旧为任意长度 UInt64 低 24 位掩码、rgbOf 只收规范 6 位。
  单源采双支：规范形（去 # 恰 6 位全 hex 数字）走 T.rgbOf 同一解析核；其余
  形态走旧本体 UInt64 掩码支 + 回白，逐值等价、不借收编改判。colorOf 回清
  分工保持不动。
- 消费面：9 点全在段 45 开屏族、签名同形、文本一字未动（2 运行时入参实查
  捆绑资源：tagline fill 两值 + 渐变停点 100 值，全规范 6 位）。
- 残留 grep：`init(hex:` 全仓恰 1 @ MomentTokens；`private extension Color`
  全仓 0；`Color(hex:` 消费恰 9 @ MomentApp。
- 断言：verify 新组 [116] CH116 两锁（定义单源/零残留/消费 9 点 + 双支
  等价与回白锁）；既有 DM45-1 涉面计数无需改指（实现避 `Color(red:` 形、
  双跑不变）；负对照两件恰红（回植 private 扩展 → CH116-1；改坏回退值
  → CH116-2）。棘轮同值 CNT=406 / FLOOR=34 / PRES=1408。
- 双跑对账：基线 843 ✓ / 6 ✗（产物缺失类）→ 终跑 845 ✓ / 6 ✗，红集逐字
  一致、绿差集恰 CH116 两锁；swiftc -parse 全文件过。证据
  ~/workspace/.scratch/b17。
- 待合流：本笔不合流、不推送、不出包；与 B15/B16 段范围互斥（本笔动段 45
  的 5034–5048 与 MomentTokens.swift + verify [116] 组 + 本计划本节）。

## 五、留账

- B16-24 外部红：本批 pre/post 两跑之间，仓外连接器
  `custom-connectors/custom.moment-bridge/bin/client.py` 被其他在跑
  工作改动（mtime 2026-11-29 01:14 UTC，在本批两跑之间）：
  ALLOWED_TOOLS 增至 43 件、比端内清单多 6 件 ops 工具，
  B16-24 四方对账因此漂移。本批未触桥面与连接器任何文件，
  该红随对应工作落定后端内清单对齐后自愈，不在本批处置。
- Swift 真编译归下一批组版 tree smoke（本机无工具链）：本批以
  段哈希 + 结构锁 + DT46-6 集合对账为等价证据，组版时若编译红
  先回读本计划四的落点定性。
- WeatherView（段 41）去向已由 B11 定判并落：随设置族入
  MomentSettings.swift（定判证据见四之十二），本条销账。

## 四之十七、B15 落地记录（分支 refactor/godfile-split-b15，基线 418daec）

- 段界（现行行号复核）：段 30–36 = 基线 MomentApp.swift 第
  818–4519 行（起于「首页派生」节注释头——任务口径 819 为首
  声明 extension MemoItem、节头按历批惯例入段；终于 ListView
  闭合），共 3,702 行，sha256
  `47521730e1c6c78bb7bfe7126d738bb91e5f5d2a07c8c894c90a0e8b89e64680`。
  段内地标：MemoItem 首页派生扩展 819、DinoView 1711、
  AvatarHolder 1788、AvatarView 1805、Notification.Name 扩展
  1877、HomeScrollProbe 1917、HomeHeaderMath 2107、
  ScrollOffsetSanitizer 2179、ListView 2235–4519。段前邻 =
  ShareSheet（B9 定判留置、不在本批），段后邻 = @main 段 44。
- 搬移恒等：新文件 MomentHome.swift 3,713 行 = 文件头 11 行
  （沿革注释 + import Foundation/SwiftUI/UIKit）+ 段原文
  3,702 行，尾段 sha256 与段哈希逐值恒等；MomentApp.swift
  5,425 → 1,722 行，git diff 纯删 3,703 行（段 + 接缝空行
  1）、零新增。app 目录 .swift 55 → 56。
- 构建登记：build-app2.sh 纯增 111 行——全 55 主遍次级输入
  + 自有 primary 遍（home.o）+ 主链接行；56 主遍输入集逐遍
  复算全一致（目录 56 − widget 自持）。
- 桥面普查：桥文件对本段符号引用仅 2 处（UITest 直读
  HomeHeaderMath.compactP 编译期引用、BridgeSettings 注释
  提及），零文件名/段位置假设 → 桥文件不动、无停点。
- verify 改判总账（新文件变量 HOMEF，避环境变量 HOME）：
  计数锁 55→56 共 32 条件位 + ok 串 24 行；取段改指 27 处
  （尾锚 @main 改判文件尾、IB 尾锚改判 ShareSheet）；has 直
  查改指 41 腿；合计改判（R13-7/R31-2/3/5/8/DM45-2/SB-19/
  IPAD39-6 等同行算术和式）；python 改指/扩面（I3/R13-17/
  R19-15b/F30-2/24/25/HM65-5/GA77-4/SK89/BF87/HB91/FW94/
  DT46-6/DT46-7）；$CODE 扩六文件；派生文本面 1 处
  （MomentIcons 判外注释 DinoView 所在文件改指）。补规三机
  械扫掠：旧 verify 全部 $SRC 壳模式 297 条，计数下降逐一
  对账、终轮未解释下降 0 条。I5 CJK 门 FUNC_SPANS 全文件
  口径随迁自动归类、实跑绿。
- 新组 [116] GS116（[114]/[115] 已被 IF114/BR115 占用顺
  延）：-1 八锚单点落位、-2 构建接线（56 遍 + home.o ×2 +
  primary 在位）；ALL PASS 清单同步增 [116]。
- 双跑对账：基线（独立 worktree @418daec）843 ✓ / 6 ✗（产
  物缺失类环境红）→ 本批 845 ✓ / 6 ✗；红集逐字一致，绿差
  集恰 = 计数改判 ok 串 + GS116 新组 2 绿，棘轮同值
  CNT=406 / FLOOR=34 / PRES=1408。
- 负对照两件（文件副本突变、还原 sha256 恒等）：ListView
  桩回植 $SRC → GS116-1 恰红；摘一遍 MomentHome 次级登记
  （56→55）→ GS116-2 + DT46-6 恰红。
- swiftc -parse 全 56 文件全过；Swift 真编译归组版 smoke。
- 路径注记：指定 worktree 路径 Moment-godfile-b15 已被图标
  批 worktree 占用，本批改置 Moment-godfile-b15home（分支名
  不变）。
- **待合流对账项**：本批不合流、不推送、不出包；0.9.76 组
  版尖落 main 后 rebase，段恒等以新基线（搜索字重线改后
  searchCapsule 文本）为准重跑；组版另有 +1 文件在飞，计数
  锁与 GS116-2 遍数以合流时新尖实数（或 57）再对齐。全文
  见 docs/archive/godfile-split/refactor_home_split.md。

## 四之十八、B16 落地记录（分支 refactor/godfile-split-b16，基线 418daec）

- 段界（符号锚复核）：段 8 = 基线 MomentApp.swift 第 68–787 行
  （720 行，sha256 `84e49f405ba97eff7c276ba5fe798322952793f69
  d5778e54c14c379c5450705`），起于 ZoomableImageView 文档注释、
  终于 MultiPhotoPicker 闭合；段内地标 ZoomableImageView 74 /
  FaceOwnerBox 271 / ItemImageView 275 / ImageBlockView 488 /
  pickerFileName 660 / PhotoPicker 675 / MultiPhotoPicker 743。
  ShareSheet（789 起，B9 定判留置）不在本批。全文见
  docs/archive/godfile-split/refactor_imageviews_split.md。
- 搬移恒等：新文件 MomentImageViews.swift 732 行 = 文件头 12 行
  （沿革注释 + Foundation/SwiftUI/UIKit/PhotosUI/UniformType-
  Identifiers）+ 段原文，尾段 sha256 与段哈希逐值恒等；
  MomentApp.swift 5,425 → 4,704 行，git diff 纯删 721 行（段
  720 + 接缝空行 1）、零新增。
- 桥面普查：桥文件对本段符号仅 UITest 1 处注释提及、其余皆 0，
  零 `MomentApp.swift` 文件名引用、无段位置假设 → 桥文件不动。
  image.item 注册面专列：FaceOwnerBox/IF 注册表构造面整段随
  迁、文本一字不动，专锁 [114] IF114 普查改读 $IMGV、计数口
  径逐值不变；BF87-1 键空间普查源扩 $IMGV 拼接。
- 构建登记：build-app2.sh 纯增 110 行——全遍次级输入 + 自有
  primary 遍（imgviews.o）+ 主链接行；各文件提及数齐 56，
  DT46-6 本地复算 56 主遍输入集全 == 目录派生期望集、widget
  两遍未动。计数锁随实数改判 55→56（.swift 文件 55→56）。
- verify 改指总账（新文件变量 IMGV）：计数锁 30 条件位 + TS95
  python + ok 串 25 处 55→56（CS88/B16-23 沿革链续 B16 句）；
  取段改指（IB ×2 尾锚改判 pickerFileName、SBZOOM、IXITEM、
  IXBLOCK、TPSEG_IMG）；直查改指（SVG42-5、K22-2、K22-13、
  M33-5 两腿、IPAD39-7 PHPicker 腿、IMG55-3 瓦面双钩、SB-14
  imagePoint 腿、IX83-4 swapID 计数）；合计改判（IMG55-3 块
  钩四文件恒 3、MD64-3 消费四文件恒 5、MD64-4 带桶四文件恒
  10、SB-19 inputChanged 三文件去注释合计恒 8）；普查源扩
  （TM85/SK89/DV90/BF87A/SF84B 拼接 +$IMGV、$CODE 扩六文件
  拼接、DT46-7 扩读 $IMGV——want_tot 首项 1→0 尾加 1，
  ImageBlockView 的 @ScaledMetric 恰 1 随段守恒）。
- 新断言组 [116] GS116：-1 图像视图族单点落位（七锚）、-2 构
  建接线（56 遍 + imgviews.o ×2 + primary 在位）；ALL PASS
  清单同步增 [116]。
- 双跑对账：基线 843 ✓ / 6 ✗（产物缺失类环境红）→ B16 终跑
  845 ✓ / 6 ✗；红集逐字一致，绿差集恰 = CS88 沿革串 + GS116
  新组 2 绿，棘轮同值 CNT=406 / FLOOR=34 / PRES=1408；I5
  CJK 门实跑绿。
- 负对照两件（落码前文件副本回植）：ItemImageView 桩回植
  $SRC → GS116-1 恰红（SK89-1/DV90-2 连带红，body 提取先遇
  桩体的机制耦合，同 B9 先例口径）；摘一遍 IMGV 次级登记
  （56→55）→ GS116-2 + DT46-6 恰红。还原后 sha256 恒等。
- swiftc -parse 两文件全过；Swift 真编译归组版 smoke。
- 待合流：本批未合流、未推送、未出包；组版尖落 main 后
  rebase、段恒等对新基线重跑，计数基数与组号 [116] 与
  0.9.76 组版/B17 在飞变动合流时按序再对齐（预期）。

## 四之二十、B15/B16/B17 三批合流 0.9.77 落地记录（分支 release/0.9.77，基线 96e1b47）

- 合流方式：三批依次 rebase --onto 96e1b47（序 B15 → B16 → B17，
  后者基前者合流尖），逐批 ff 合入 release/0.9.77 + 各一笔合流
  对账笔。总账见 docs/archive/godfile-split/refactor_split_merge_0977.md。
- 段恒等基准更新：B15 段 30–36 以新基线文本重跑 = 3,711 行、
  sha256 `0788cf08…`（旧 47521730 作废，差 = searchCapsule 搜
  索字重改后字面等 0.9.76 在段改动）；B16 段 8 = 720 行、
  sha256 `8273afcc…`（旧 84e49f40 作废，差 = 段内 2 处字重行）；
  两段在新文件中的尾段哈希与新段逐值恒等。
- 计数锁对齐：文件数 56 → 57（B15）→ 58（B16），B17 不增；
  计数锁两轮对齐（56→57、57→58），分解注释/ok 串/CS88 沿革
  链随行；DT46-6 集合对账每批实跑绿。
- 组号改判：B15 GS116 → [122] GS122、B16 GS116 → [123]
  GS123、B17 CH116 → [124] CH124（[116] 守 SF116、0.9.76 已
  用至 [121]）；锁值/判据一字不动，ALL PASS 清单纳 [122]
  [123][124]；全脚本组号唯一性机械扫过（唯一双现 [73] 为
  PD73 棘轮自扫字面、基线既有）。
- 终态账：MomentApp.swift 5,440 → 993 行；app .swift 58 个；
  残留构成 = 文件头 + Clock 67 行 / ShareSheet 29 行 / 段 44
  @main 入口 192 行（含 0.9.76 看门狗 +6）/ 段 45 开屏族
  705 行（B17 删 private Color(hex:) 扩展 −14 后）。
- 验收：swiftc -parse 全 58 过；verify 双跑 859 ✓ / 6 ✗，
  红集 md5 与 96e1b47 基线双跑逐字一致（6 红全为产物缺失环
  境红），零新红；棘轮 CNT=406 / FLOOR=34 / PRES=1408 不抬帽。
- 拆分链至此收官：MomentApp.swift 自 26,021 行（拆分前）降
  至 993 行残留（文件头/Clock/ShareSheet/@main/开屏族，皆为
  定判留置面），后续如需再拆以新批另行立项。

# 三档标题上下留白过大修复（2026-12-10）

状态：证据 · 已修复，分支 fix/heading-gap，未合 main；卡块冻结未触；真机终判未报。
> 结论状态：现行

## 现象（用户 1.0.1 真机判读）

三档标题渲染后与上下行留行过大，此前无此问题；补充：不如表格
parity 图（your_files/table-style-parity/web-light.png）效果好，
现比图大很多，以图节奏为基准修复。

## 定因（量测）

图内标题序列字形间隙 H1→H2 30px、H2→H3 25px（像素量测）。
现行各面净顶距（盒到盒）却达整空行量级且多口径并存：

| 面 | H1/H2/H3 净顶距 | 净底距 |
|---|---|---|
| Web 真型 .blk-h* | 28.6 / 8 / 8 | 9.1 / 10.2 / 9.4 |
| Web MD 多块预览 h* | 28.6 / 23.1 / 19.7 | 9.1 / 7.4 / 6.3 |
| Web MD 单标题预览 | 8 / 8 / 8 | 4 / 4 / 4 |
| Web MD 编辑态 | 8 / 8 / 8 | 11.1 / 9.4 / 8.3 |
| iOS 游程 topPad+段间 6 | 31 / 25 / 22 | 6 |
| iOS SwiftUI 行盒 padding+6 | 30 / 26 / 24 | 6 |
| iOS MD 多块预览补差+6 | 28.6 / 23.1 / 19.8 | 6 |

根源：2026-12-09 节奏调优把标题顶距定 1.1em（净 28.6/23.1/19.8，
≈一整行正文高 28），iOS 三面各按旧档折值且互不一致（31/25/22、
30/26/24、28.6/23.1/19.8）；编辑态/单标题预览紧凑（8），提交转
渲染顶距跳变 +20px，感知为多留一行。导出壳与 PDF 自绘回落
（1.25em）同步旧值。

模拟器帧账另定因主因：MD 预览块后物化的尾随空段（materialize-
MdTrails，落盘真实空段落）在 Web 空 <p> 高 ≈0（仅段距），iOS
空段行高 1.75 倍撑 37.7pt + 行间 12，标题上下各叠一整空行——
混搭种子实测标题→引用字形间隙 76pt、callout→标题 144pt，
远超图内 25–30px。表格图为单 MD 块内多标题、无尾随空段，
故图紧凑而真机大很多。

## 修复（统一节奏，四面同值）

标题顶距 .65em、底距 .3em，净顶距 16.9/13.6/11.7、净底距
7.8/6.3/5.4，分层保留、不再接近整行空白：

- Web `editor.css`：通用 h1..h4、真型 .blk-h1..h4、编辑态
  .md-edit-heading 同改 .65em/.3em（编辑补偿与渲染同值零跳变）。
- Web 导出壳 `export.rs`、iOS 导出样式 `MomentExportStyles.swift`
  同步 .65em/.3em。
- iOS `RunStyle.topPad` 25/19/16/13 → 11/8/6/5（+段间 6 =
  净 17/14/12/11，与 Web 同档）；`headingExtraTop`
  22.6/17.1/13.8/12.7 → 11/8/6/5；SwiftUI 行盒标题 padding
  24/20/18 → 11/8/6，三面收敛单值。
- iOS PDF 自绘回落标题 advance 1.25em/.4em → .65em/.3em。
- iOS 空段落行高钳制（RunStyle.paragraphStyle 单点）：空段
  lineHeightMultiple=1、maximumLineHeight=10，与 Web 空段
  ≈0 高同口径；首字落入 didChange 同步恢复正常行高，落焦
  空段光标随钳制行高、打字即展开。尾随空段数据/落点不变。
- 静态锁改判注血统：verify_rustweb §90、iOS RD253-45、J20-8，
  负对照旧 1.1em/22.6 零残留。

## 验证

- 新探针 `tests/probe_heading_gap.mjs`（l1_manifest 入册，
  自服务）：真型/MD 多块/编辑三态 H1/H2/H3 净顶距
  16.9/13.6/11.7、净底距 7.8/6.3/5.4，三态同值差 0，
  24 断言 ALL PASS。截图 your_files/heading-gap/heading-gap-web.png。
- verify_rustweb §90 绿（整档仅 dist 缺失 14 红，worktree 无
  构建产物基线同形）；iOS 静态组 20/253 SELECT PASS。
- iOS 模拟器：Revyl 27.2 云构建成功（标题距改动全量 Swift
  真编译），混搭种子截图 your_files/heading-gap/ios-03-mix.png
  帧账定因尾随空段（见上）；空段钳制改动后复建时 Revyl
  本月免费额度用完，钳制效果模拟器复验未取得，待额度恢复
  或真机判读，不得记模拟器已验。
- 保留差：MD 单标题预览首子块顶距归零（净 8/4）与多块形态
  差约 9px，系首块不留顶距的既有口径，未改；真机终判归用户。

## 续：真机三档仍巨大（2026-12-10 12:57 图）

定因：MD 预览标题块间的尾随空段独占一游程，零长串无字符承载段样式，UITextView sizeThatFits 按字体行高回报约 37.7pt，段内钳制（maximumLineHeight）失效。修复：空段钳制行高单点 `RunStyle.emptyParagraphLineHeight`，整游程皆空段落时量测回钳制高+内距（14pt）；首字落入恢复正常量测。锁 RD253-45 扩腿。

## 三期（1.0.3 真机依旧过大，2026-12-10）

逐层定因（严格 27.2 模拟器 headings 场景镜像斜杠真结构
`# the`/空/`## the`/空/`### The`/空/正文，字形顶距量测）：

1. gapHotZone 双计：热区 6pt + `.padding(.bottom,6)` = 每行尾
   12pt，注释口径 6。单列+双栏两处同病，删 padding。
2. 标题行高双重放大：Web line-height 乘字号（26×1.2=31.2），
   iOS lineHeightMultiple 乘字体自然行高（约31×1.2=37）。
   标题改定值行高 = 字号×倍数（min/max 同值）。
3. 空段双份留白：钳制行高 10→6、空段不叠段间 gap、整游程
   皆空段行盒定高（落焦展开 24 保光标）、空段与 MD 标题后
   不再叠 6pt 行间热区。

量测（字形顶距 pt，Actions Xcode 27.2 / SDK 27.2）：
基线 H1→H2 74.0、H2→H3 66.3、H3→正文 58.7；
终局 50.0、42.3、48.7。截图 sim-iphone-headings7.png。
真机终判归用户。

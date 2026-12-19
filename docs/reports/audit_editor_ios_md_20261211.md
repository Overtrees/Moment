# 编辑页全面体检分面 2：iOS MD 块 26 项 + 同页混排（2026-12-11）


状态：证据 · 体检分面报告（2026-12-11 大合流入册）。
> 结论状态：历史证据
基线：main `4a3e1b01`，分支 `audit/editor-ios-md`（worktree `Moment-audit-ios-md`）。
线 E（`Moment-firstline`）文件未碰。卡块只验不改。

## 方法与证据层级

- 源码通读：`MomentEditorModelMd.swift`（双态/回车路由）、`MomentEditorModelSlash.swift`
  + `SlashDetect`（forge/行内/卡片分流）、`MomentEditorRunMap.swift`（RunStyle 编辑面规格）、
  `MomentEditorRunDecor.swift`（面层 fit-content）、`MomentMdBlockViews.swift`（预览面）、
  `MomentEditorBlockRowDrag.swift`（拾起留白）、`MomentMathViews.swift`（公式面）。
- 既有证据对账：`~/workspace/your_files/slash-e2e-ios/`（2026-12-09 03:51–04:34，
  25 项 insert/edit/render 图，缺 table 与媒体卡；基线在任务 39 MD 样式融合之前，
  几何口径已过期，只作链路存在性对账）、`slash-table/`（12-09 表格项图）。
- 缺口补测：Actions 严格 Xcode 27.2 / iOS 27.2 模拟器（iPhone 18 Pro，行宽 370pt），
  harness 场景 `audit-md-a`（forge 13 项）/`audit-md-b`（行内 8 + 卡片媒体 5）/
  `audit-md-mix`（混排+pressing）/`audit-md-lift`（混排拾起），sim-only 编入
  （`MomentSimAuditMd.swift`，生产零残留）。每项走：斜杠插入骨架 → 委托链键入
  单/多行 → 回车链完成渲染 → `beginMdEdit` 点进编辑 → 再输入 → 回车/`commitMdEdit`
  完成，逐阶段量测 branch/kind/高/y/段帧/面层帧/mdContent 账，写回
  `sim-shots-audit-md` 分支。驱动经具名入口与委托链，**真实触摸命中、键盘呈现、
  真机体感不在证据面**（未验，见末节）。
- 三轮 run：48708872895（基线，success）、48711045602（两修复后复验，success）、
  第三轮逐字键入定因段帧滞后 run 48713521814（04:28:46Z 起，构建步 8 分钟、截图步 04:37:14Z 起，收口时仍 in_progress，未取得登记未验，见 A5）。

## 结论速览

26 项全链（插入→输入→回车完成→再编辑→完成）除行内公式回车破对（已修）外全部走通。
定因并修复 2 处小异常（行内公式回车、空骨架最小高误罩）；登记未修异常 6 处
（拾起墨迹账满宽、纯表格不渲染、代码/公式空行提交残留空行、面型双态顶距跳变、
标题下段距 0、段帧量测滞后待定因）。

## 逐项账（量测实数，pt；编辑高/渲染高，Δh=渲染−编辑，Δy=渲染 y−编辑 y）

### forge 13 项

| 项 | 骨架/链路 | 编辑 h | 渲染 h | Δh | Δy | 面宽（编辑→渲染） | 判定 |
|---|---|---:|---:|---:|---:|---|---|
| heading1 | `# `→输入→回车提交→再编辑→回车 | 48.2 | 54.3 | +6.1 | +2.3 | 无面，段宽 111.2 | 达标（跳变见 A4） |
| heading2 | 同上 | 40.1 | 44.0 | +3.9 | +2.3 | 无面，段宽 100.8 | 达标 |
| heading3 | 同上 | 33.5 | 44.0→**37.7** | +10.5→+4.2 | +2.3 | 无面，段宽 100.4 | 异常 A2 已修 |
| paragraph | 脱骨架→输入→回车拆新块（blocks 3→4） | 33.4 | 27.4 | −6.0 | 0 | 无面 | 达标（盒账差） |
| quote | `> ` 空骨架 kind=none 面已出→输入→回车 | 48.6 | 52.0 | +3.4 | −6.7 | 166.2→156.0 | 达标（面顶距 A4） |
| callout | `> [!NOTE] `→输入→回车 | 54.5 | 48.0 | −6.5 | −6.7 | 221.6→179.3 | 达标（骨架宽差） |
| todo | 续项→空项回车删行提交 | 66.8 | 69.3 | +2.5 | +2.3 | 无面（例外） | 达标 |
| bulletList | 续项→空项提交 | 66.8 | 69.3 | +2.5 | +2.3 | 无面 | 达标 |
| numberList | 序号自增 1.→2.→3. 空项提交 | 66.8 | 69.3 | +2.5 | +2.3 | 无面 | 达标 |
| codeBlock | 空围栏→两行代码→空行回车提交 | 120.0 | 86.3 | −33.7 | −6.7 | 106.3→100.3 | 达标+异常 A3 |
| mathBlock | `$$` 骨架→输入→空行提交 | 106.5/137.0* | 45.7 | −91.3* | −6.7 | 122.0→居中收宽 | 达标+异常 A3 |
| table | 种子选中→表头回车落数据行→空行删行提交 | 100.2 | 42.0 | −58.2 | +2.3 | 无面→165.3 收宽 | 达标（见注） |
| divider | 选即渲染+尾随落焦→再编辑→回车 | 22.4 | 44.0 | +21.6 | +2.3 | 无面，内容高 13.0 | 达标（最小高保留） |

\* mathBlock 编辑高含提交残留空行（4 源行 137.0）；输入态 3 源行 106.5。
codeBlock 同理再编辑 126.7（5 源行）。双态高差主体是源行数 vs 渲染行数，
属双态模型固有；残留空行多撑一行见 A3。
table 注：空数据行回车删行提交后渲染只剩表头（h42.0）；混排带数据行表 h84.7、
面宽 160.0 收宽。编辑态无面层（段宽 182.3，tv 满宽 370）。

### 行内 8 项

bold/italic/highlight/hashtag/code/strikethrough：种子选中→打字覆盖→回车整块提交
→再编辑→完成，全达标。编辑 h33.4（code 29.4）→渲染 h33.7（code 29.7），
Δh+0.3、Δy+2.3，无面层，段宽随文本（41.3–65.6）。
link：斜杠开表单（linkFormBlockId 置位、原文 `/` 不剥）→`applyLink` 插入
`[Link text](https://example.com/a)`→回车提交→再编辑，全达标，Δh+0.3。
formula：**异常 A1 已修**（见下）。

### 卡片/媒体 5 项（只验）

imgTextCard h228.0/imageTextRow h188.0（面半径 22、满宽 370）、musicCard 输入胶囊
h46.0（半径 999、focusMusicId 置位）、image 空占位 h68.7、gallery h366.0；
均落占位块+尾随空段承接焦点（blocks 3→4），pressing 充能态几何不变。达标。

## 编辑框缩宽 / 面几何

- 有面型（quote/callout/code/math）编辑面层 fit-content 实证：面左缘 0、
  宽=段帧右缘+右内距 14（quote 文起点 21、余 14），短文本面宽 44.9–221.6
  均远小于行宽 370，封顶容器。预览面同口径收宽（quote 141.0–156.0、
  callout 164.3–179.3、code 100.3–156.3、table 160.0–165.3）。
- 无面型（标题/待办/列表/表格编辑态/行内/分隔线）无编辑框，tv 满宽 370，
  段宽随文本——「编辑框缩至文本宽」只对有面型成立，无面型靠段帧/墨迹账
  表达收宽（拾起面见 A6）。待办为例外口径，编辑/渲染均无面、文起点 62。
- 面顶距：有面型编辑 y=212.4 vs 渲染 y=205.7（Δy −6.7），源于编辑段
  `faceRowGapExtra=9`（RunMap paragraphStyle）与预览 spacing 6+面内距的账差；
  无面型 Δy 恒 +2.3。两态切换整页下文随之跳 2.3–6.7pt（A4）。

## 同页混排（audit-md-mix/lift 实测）

15 块交替（正文/H1/正文/引用/正文/callout/代码/公式/H3/单待办/表格/纯表格/
待办/无序/有序/分隔线/图文卡/正文）：段距账 gap 多为 6.0–6.3；
异常：标题→下文 gap=0.0（H1、H3 皆然，A7）、公式→表格与卡→正文 12.3
（面/卡下附加）、纯表格→待办 −0.2（源码段高账 104.2 vs 段帧 100.2）。
点击命中分工：`focusBelowMd(quote)` 焦点落下段、引用保持 preview（具名入口
实证）；内容底缘判据（MdPreviewView SpatialTapGesture）代码对账无误，
真实触摸未验。pressing 引用面亮度充能、拾起代码块面框随面收宽+等距留白
（截图判读），图文卡面 370×228 半径 22 只验。

## 异常清单

- **A1（高，已修）行内公式回车破对**：`$x^2+1$` 独占段分类 kind=formula，
  `mdEnterRoute` 对 formula 一律续行，回车把闭合 `$` 劈到下一行，
  kind 降 none、永不提交。定因：回车路由未分块公式/行内公式。
  修复：formula 且非 `RunStyle.isMathBlockSource` → 整块提交
  （`MomentEditorModelMd.swift`，Diag why=inline-formula-commit）。
  复验：formula enter→editing=nil、branch=preview、h33.7。Web 同口径待对账。
- **A2（中，已修）空骨架最小高误罩有内容块**：预览 minHeight 44 判据用
  `mdSkeletonShaped`（有正文的单行标题/待办/列表亦真），H3 预览盒 44.0
  vs 内容 37.7、双态跳变 10.5。修复：新增 `mdSkeletonEmpty`（整行即骨架
  前缀才算空），分隔线/空骨架仍 44。复验：H3 渲染 37.7、单项待办 33.7、
  分隔线仍 44.0。
- **A3（低，未修）代码/公式空行提交残留空行**：空行回车提交不删该空行
  （列表空项删行、表格空行删行均删），渲染代码多一空行（h86.3 含空行）、
  公式 tex 拖尾空行，再编辑源行数 +1。建议与 dropItem 同口径删空行后提交，
  涉双端同规未擅改。
- **A4（低，未修）双态顶距跳变**：无面型 Δy+2.3、有面型 Δy−6.7 系统性存在，
  下文整页跟跳。定因：游程段盒账（gap 6/faceRowGapExtra 9）与预览
  VStack spacing 6+内距两套账。根治须统一段距账，超出小修范围登记。
- **A5（待定因）段帧/面层量测滞后**：整串键入后 1.4s 段帧仍停骨架宽
  （mathBlock 面宽 44.9 vs 应 ~122、callout/heading3 段宽不随再输入增长），
  再编辑时自愈。逐字键入定因轮 run 48713521814 收口时未完成，
  harness 整串 replace 分叉 vs 产品布局签名缓存不收敛**未定因/未验**，
  量测文件回仓 `sim-shots-audit-md` 后可补判。
- **A6（中，未修）拾起墨迹账满宽**：heading/rich/list/todo/math/divider
  预览 `mdContentW=370`（满宽帧），拾起框按墨迹账满宽罩面，不随文本收宽；
  quote/callout/code/table 收宽正确（141.0–165.3）。待办为例外可满宽，
  其余应以内容右缘入账。定因：MdSegsView 顶层 fitWidth=false 满宽帧 +
  MdMathView 居中满宽帧，frameStore 以子块帧 maxX 入账。
- **A7（低，未修）标题下段距 0**：混排标题→下文 gap=0.0（其余 6.0–6.3），
  标题盒内含顶距账、底缘与下文顶贴合，下文行 leading 仅约 2。
- **A8（中，已知门控）纯表格不渲染**：无行内信号的表格
  （`| 甲列 | 乙列 |`）kind=none 源码态 h104.2 混排中裸源码；
  斜杠种子表（粗体表头）渲染正常。looks_like_markdown 门控既有口径
  （fix_slash_table_item 登记），导入/手打纯表格用户面仍裸源码，登记待裁定。

## 未验

- 真实触摸命中（预览点按分工、待办勾选钮、公式图点按）、键盘呈现/胶囊贴合、
  组字（IME）序列、长按拾起手势仲裁——模拟器 harness 经具名入口，不冒充。
- Duo/iPad/横屏形态、大字号 Dynamic Type、深色面、长文本折行/超宽横滚面。
- 真机终判（体感、光标、视觉）归用户装机判读。
- Web 侧 A1 同口径、A3 双端同规待 Web 线对账。

## 产物

- harness：`rust/apps/ios/app/MomentSimAuditMd.swift` + `MomentSimScenes.swift`
  场景注册 + workflow `audit` 输入（回仓 `sim-shots-audit-md`）。
- 修复：`MomentEditorModelMd.swift`（A1 路由 + A2 判据）、
  `MomentMdBlockViews.swift`（A2 消费点）。

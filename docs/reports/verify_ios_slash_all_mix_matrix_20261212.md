# iOS 斜杠全项 + 混排矩阵验证（2026-12-12）

状态：证据 · 待合入；真机终判未报。基线 main e1f8c450（1.1.0/172），分支 verify/ios-slash-all-items。
> 结论状态：历史证据
卡片块 imgTextCard/musicCard 冻结除外，余 24 项。

## 代码层盘点（插入路径三路）

- forge 13：heading1/2/3、paragraph、quote、callout、todo、bulletList、numberList、
  codeBlock、mathBlock、table、divider（mdForgeActs 单源，MomentEditorModelSlashDetect）。
  空段/整段选区走 forge 双态；quote/callout/codeBlock 段内有他文走行内原子。
- 行内 8：bold、italic、highlight、hashtag、code、strikethrough、formula、link
  （slashInlineActs；link 表单例外，formula 字面 $x$ 种子选中）。
- 媒体 3：imageTextRow、image、gallery（占位块+尾随承接段）。
- 执行体单点 executeSlash，未知 act 首判否决；骨架模板读 core slash_spec 单源。

## 模拟器（严格 27.2，Xcode/SDK 27.2）

- run 48924100890 success：audit-md-a（forge 13）+ audit-md-b（行内 8+媒体 3）
  全链「/选择-插入-输入单/多行-回车/点空行完成-渲染-点进编辑-再输入-提交」，
  逐项 insert/render/reedit 快照 69 张 + 量测账 DONE（a 228 行 / b 121 行）。
  回车语义：标题/引用/callout 单回车提交预览；todo/列表/代码/公式块/表格
  回车续项、空行回车提交；divider 选即渲染尾随段承光标；段落回车拆段。
- run 48926256628 success：audit-md-mix 块级相邻 11 块逐块点进编辑-输入-提交
  渲染全过（branch editing→preview，面宽 fit-content 非全宽，faceW=rowW 为
  热区账、mdCW 为面宽账）；行内原子同行 quote/callout/codeBlock 面在场随文宽，
  formula 续打非法 tex 致面不可见为 harness 口径已修正（合法 tex 复跑）。
  媒体尾随段输入+回车 blocks 4→5 全过。

## 混排真机病定因（proven）与修复

用户真机：引用/代码/公式/提示同行后样式消失、点原处出现、点它无反应；
单独本体占满整行。

1. 样式消失：含原子段再有 MD 信号（公式/粗体/标签）→ mdKind=rich → 失焦
   preview；预览管线只吃 text 解析、runs/_atom 无通道，原子面消失只剩隐形
   占位格；点进编辑面 attachment 重建故样式出现。修复：含行内原子段
   mdKind 恒 none 不进预览（Web has_inline_atom 门同口径），恒留游程编辑面。
2. 点它无反应：预览含链接/公式组开交互，UITextView 认领点按、父级
   SpatialTap 不达，非公式非链接落点静默。修复：同识别器分流，链接优先、
   公式走源区间、其余落点回编辑（onPlainTap）。
3. 原子点按矩形：旧 caret 首尾差高只及 caret 高、折行宽塌缩，面上下部
   必 miss。修复：layout 字形包围盒认附件实际帧。
4. 单独本体全宽：行单元=块、无同行排版位（结构性）；面本身 fit-content
   （模拟器量测 mdCW<rowW），占满的是行热区。非原子块 act 中段插入整段
   forge 吞前后文（双端同口径，Web 亦然）；全块原子化与既定「标题/表格/
   块公式维持块级」裁定冲突，未擅自扩围，待裁定。

锁：verify_ios_static MIX-1..3，STATIC ALL PASS。

## 全对矩阵

audit-md-matrix 景：文本×24 项中段插入全链 + 块×块 12 对二次插入
（原子×原子/行内×原子/公式×原子/原子×forge 压平面），逐对快照+量测。
run 48928140584 success（修复后树 8b83c980，matrix+mix 两景 DONE，
matrix 量测 264 行、快照 96 张）：
- 文本×原子/行内：quote/callout/codeBlock 原子面同行在场 kind=none 不翻预览；
  bold/italic/highlight/hashtag/code/strikethrough/link rich 预览；
  formula preview（快照拍 math 附件未就绪显原码 y^2，单独项 render 面正常）。
- 文本×forge：heading 全文成标题、todo/列表逐行成项、mathBlock 全文入围栏、
  table 首行成表头——整段接管无同行混排（双端同口径）；divider 整段换 ---
  正文不保留；image/gallery/imageTextRow 整块替换占位、正文不显。
- 块×块 12 对：原子×原子/行内×原子/公式×原子双面同行在场（图
  slash-matrix-quote-x-callout-insert）；原子×heading/todo 骨架入段但
  kind 门保原子面、骨架不翻预览（Web 压平丢原子，iOS 保真更优）；
  callout×table 表头含占位格、codeBlock×mathBlock 围栏包原子段。

## 未验

真机终判（混排面/点按/全宽观感）归用户；真实触摸命中不在 harness 证据面
（具名入口驱动）；附件 picker 系统面、搜索横屏/Duo 属下期线。

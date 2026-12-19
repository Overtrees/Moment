# 分面 1 体检：iOS 普通文本 + 光标 + 焦点（2026-12-11）

状态：证据 · 体检报告 · 基线 main `4a3e1b01` · 分支 `audit/editor-ios-plain`
（harness 场景 `audit-plain` + 本报告，不改产品码）· 卡块冻结只验不改 ·
线 E 首行回车（`Moment-firstline` `0178509d`）只读对账、不重复修。
> 结论状态：历史证据
证据分级：代码通读（文件:行）/ 定向静态门 / Actions 严格 Xcode 27.2
模拟器精简景实测（合成委托链，不冒充真触摸/真机）/ 未验明示。

## 结论摘要

- 达标面：后续行输入与回车分行、行距步长、删除合并、空行光标
  36pt、组字守卫、点按原生落点、AL-5 焦点转移提交与三不提交、
  todo/列表/代码/公式续项、选中工具栏居中显 4、胶囊贴键盘
  间距公式 =1pt。
- 异常 7 项（中 3 / 低 4），均定因到行、给修复方式，未在本线改码：
  A1 键盘帧变化不跟随、A2 空段 ↑↓ 行判定误认、A3 滚动跟随
  选区移动不触发+宽屏无跟随+大屏余量写死、A4 失焦不即时落盘
  （0.6s 窗）、A5 MD 列表续项丢缩进（双端同规）、A6 hitOffset
  可落字素簇内、A7 选中工具栏标题项标签截断不可辨。
- 未验：真机组字/键盘升降手感、硬件键盘实键、Duo/iPad 形态
  截图、选中工具栏横滑手感（原因见逐项）。

## 量测实数（模拟器）

Actions run 48711113287 success（Xcode 27.2 / SDK 27.2 /
iPhone 18 Pro iOS 27.2，402×874pt @3x，场景 audit-plain，
委托链真发回车/输入/退格，截图 sim-shots-audit-plain 分支）：

- 段账 segs=0+9,10+0,11+9,21+9；段帧 seg0 Y=2.0 H=33.4，
  空段 seg1 Y=35.4 H=10.0，seg2 Y=51.4 H=33.4。步长：
  正文→空段 33.4pt（空段免 gap），空段→正文 16.0pt
  （10 钳高+6 gap），正文→正文推算 39.4pt（33.4+6）。
- 光标：非空段末 caretFull H=35.3pt Y=274.3；空段
  caretEmpty H=36.0pt Y=246.0。空段高与原生差 +0.7pt，
  达 36pt 口径（像素级 108px）。
- 行盒 lines=226.0-259.4, 259.4-269.4（空段）, 
  275.4-308.8, 314.8-348.2；空段光标 minY=246.0 落
  第 0 行，emptyLi=0/4（应为 1）——A2 实证。
- MD 路由：todo=next[- [ ] ]、todoEmpty=drop、
  nest=next[- [ ] ]（缩进丢失，A5 实证）、star=commit
  （`*` 项形不分类为 list）、ord=next[3. ]、code=newline；
  codeEmpty/formula/quote 路由行被键盘遮挡未读出，
  以代码+既有场景对账（未冒充实测）。
- 后续行回车+新行输入+段首退格合并后截图呈
  「后续行对照乙行文字新行文字」单段，合并落位成立；
  enterBlocks/afterMerge 数值行被键盘遮挡未读出。
- 选中工具栏像素：四胶囊 x=10–101/107–198/204–295/
  301–392pt，槽宽 91、间距 6、左右边距各 10，恰显 4
  且居中；底边约 545pt、键盘顶 546pt，间距约 1pt
  （3px）。非选中 AA 胶囊同量：高 32pt（513–545）、
  底距键盘顶约 1pt。


## 逐项三档

### 一、普通文本（未编辑态 + 编辑态）

| # | 项 | 档 | 证据 |
|---|---|---|---|
| 1 | 后续行输入 | 达标 | 游程单 UITextView 原生输入，didChange 经 flushUnsyncedEdit 单点同步段账/模型（RunSpan:249），typingAttributes 按光标段刷新（RunCoordinator:154）；场景乙行后回车+新行输入实测见量测 |
| 2 | 回车分行（后续行） | 达标 | enterDispatch 分发序斜杠→Shift→MD→标题/引用→空待办/空引用退出→splitBlock（RunCoordinator:537）；splitBlock before/after 切分、新块同型（todo 未勾选、heading/quote 降段落）（ModelBlocks:243） |
| 3 | 行距 | 达标 | 正文 16pt×1.75 行高倍数（Marks:88），段间 gap 顶层 6/列表 2（RunView reloadRun），typing 样式单点防步长 33/45 漂移（RunCoordinator:154 注）；段帧步长实测见量测 |
| 4 | 删除合并 | 达标 | 段首退格分隔符形/游程首 (0,0) 形、块末前删分隔符形/(len,0) 形四路（RunCoordinator:387），mergeBlockBackward/Forward 接合点落光标、空块跳原子、原子前驱只选中不删（ModelBlocks:515/606）；场景退格合并实测见量测 |
| 5 | 空行光标原生高 36pt | 达标 | 空段行高钳 10pt 收间距（RunMap:276/366），caretRect 仅空段按 ceil(字体行高×倍数)+2 展开居中、原点取整（TextView:84）；非空段原生直通。实测见量测（既有 fix_caret_blank_line 量测 108px/3x=36.0pt 与本景复核） |
| 6 | 组字 | 达标（代码+静态门）/未验真机 | shouldChange 组字放行原生（RunCoordinator:323）、didChange marked 段账平移认 marked 起点段（:599）、选区回调组字不迁移会话（:661）、present 组字 deferred（RunLayout:404）、方向键/撤销组字守卫（RunKeys:32/58）；门 [43] E43-1/6 绿。真机拼音组字序列未验（模拟器无真输入法序列） |
| 7 | 未编辑态呈现 | 达标 | MD 预览/普通段同游程呈现，空段钳高不撑整空行；点预览回源码光标落末尾（ModelMd beginMdEdit） |

### 二、光标

| # | 项 | 档 | 证据 |
|---|---|---|---|
| 8 | 点按渲染落点 | 达标（代码）/未验真触摸 | 点按归 UIKit 原生（可选性恒开、旁观识别器退役，TextView:140；门 [239] 绿）；6pt 行间热区点落下一行行首（ViewContent:317 gapHotZone→focusBelowMd）；下方空白新建空段行首/末空段直焦（:349）。合成点按不冒充真触摸，真机落点精度未验 |
| 9 | 方向键跨块 | 异常 A2（中）+ 其余达标 | 游程内原生、边缘 ←→ 跳相邻单元、↑↓ 首/末视觉行跳相邻单元目标列 hit-test（RunKeys:117）；单块面 crossBlockArrow 同构（ModelNav:299）。空段例外见 A2 |
| 10 | 滚动锚光标 | 异常 A3（中） | 见 A3 |
| 11 | 键盘升降胶囊跟随间距 ≤1 | 异常 A1（中）；稳态达标 | 稳态 padding.bottom=kbHeight+1（Menus:902）、ignoresSafeArea 双免疫、kbVisible 时挂载（View:356），公式间距恰 1pt；帧变化与动画跟随见 A1。截图量测见量测 |
| 12 | 选中态工具栏居中显 4 | 达标 | slotW=min(96·scale, max(64·scale,(viewW−38)/4))，容器宽 4·slotW+18 居中（Menus:805）；402pt 屏 slot=91、容器 382、左右各 10 恰显 4；390→88/370/10，375→84.3/355/10，320→70.5/300/10；≥700 scale1.18 封顶 113.3、容器 471 居中仍恰 4。截图见量测。横滑手感未验 |

### 三、焦点

| # | 项 | 档 | 证据 |
|---|---|---|---|
| 13 | AL-5 焦点转移即提交 | 达标 | 游程内光标移他段记 EDIT md leave via=commit-other-block 并迁 editingBlockId 派生转预览（RunCoordinator:712）；跨视图失焦 didEndEditing→endEditingToPreview+尾随物化（RunCoordinator:255、TextCoordinator:114）；离页 onDisappear saveNow（View:713） |
| 14 | 同块移动不提交 | 达标 | 转移判定 prev!=caret.block.id 才记 leave（RunCoordinator:729），同段移光标只刷 typing/选区账 |
| 15 | 斜杠不提交 | 达标 | 斜杠会话属本块时 updateSlash 只刷 token/锚（SlashDetect:44 浏览位、token 跟随），面板在位回车执行命令不拆块（RunCoordinator:545）；焦点移他块才整关（:41 selectionOnly） |
| 16 | Shift+Enter 不提交 | 达标 | shiftHeld 先行臂软换行放行原生、块内 \n 归本段（RunCoordinator:552；块面 TextCoordinator:213）；presses 三法同式赋值防陈旧（TextView:311） |
| 17 | 续项 todo | 达标 | 真型 todo 回车 split 同型未勾选（ModelBlocks:258）、空 todo 回车转段落退出（exitEmptyBlock:280）；MD 任务项续项恒 `- [ ] `（ModelMd:286），空项删行提交 |
| 18 | 续项列表 | 达标（A5 低例外） | 真型列表项回车 insertLines 续项、空项 exitListItem 劈表（ModelBlocks:743/845）；MD 列表非空续项/有序序号自增/空项 drop（ModelMd:340）。缩进见 A5 |
| 19 | 续项代码 | 达标 | MD 代码非空行回车原生续行、空行提交（ModelMd:326）；真型 codeBlock 回车恒块内换行（TextCoordinator:205） |
| 20 | 续项公式 | 达标 | formula 与 code 同规：非空续行、空行提交（ModelMd:326，2026-12-08 改判双端同规） |
| 21 | 续项引用 | 达标（既定口径） | 真型 quote 非空回车 headingEnter 整段保留+后插空段（不拆文本，Web 口径 ModelSlashDetect:792）、空 quote 转段落退出；MD 引用 kind 回车提交转渲染（ModelMd default commit，与 Web mdEnterRoute 逐式一致）。注：引用中段回车后半文本不随光标下移，为既定口径非缺陷，如需改判归用户裁定 |
| 22 | 失焦保存不丢 | 异常 A4（低） | 见 A4 |

## 异常清单（定因 + 修复方式 + 严重度）

### A1 键盘帧变化不跟随（中）
EditorUI 只监听 keyboardWillShow/Hide（MomentEditorView.swift:166），
无 keyboardWillChangeFrame；注释自述「可见期换输入法等帧高变化同步
更新」（:198）与实现不符。切表情/听写条/浮动键盘/旋转致帧高变化
而 WillShow 不重发时，kbHeight/kbTopWinY 陈旧：胶囊间距 ≠1（可
重叠键盘或悬空）、滚动跟随 targetBottom 错位。首页搜索已用
WillChangeFrame（MomentHomeHeader.swift:428），双面不一致。
另 kbHeight 在 WillShow 瞬时置终值、无动画事务，胶囊先于键盘
动画到位，升降过程间距不恒 ≤1（稳态 =1）。
修复：EditorUI 增 WillChangeFrame 观察同点喂 setKbVisible/
kbTopWinY（hide 时帧高归 0 的 ChangeFrame 须甄别），或以
keyboardAnimationDuration/Curve 同步 withAnimation；Diag 增
EDIT kb frame 行。断言：静态锁三通知齐全 + 场景切帧高量测。

### A2 空段 ↑↓ 行判定误认、边缘跨块失效（中，硬件键盘）
runEdgeArrow 以 caretRect.minY 落 lineBoxes 行区间判当前行
（RunKeys:145），crossBlockArrow 同式（ModelNav:326）。空段
caretRect 被展开至 36pt 并居中于钳制 10pt 行（TextView:101），
minY 上移约 13pt 落入上一行行盒：空段为游程末段时 ↓ 判 li=
倒数第二行、非边缘→放行原生、永不跨到下一单元；空段为首段
且其下有行时 ↑ 无行命中、li 退化为末行→同样不跨。量测实数
见量测节。修复：行判定认光标行中心（midY）或段账 locate 段
序，不认展开后 minY；两面共用单点。断言：场景空段首/末
↑↓ 跨块落点。

### A3 滚动跟随三缺口（中）
① 纯选区移动不更新 caretWinBottom：RunCoordinator 选区回调
仅斜杠在位时 refreshSlash 更新（:779），同块内点按/方向键
下移到键盘下行、caretScrollSig 不变（ViewContent:185），
不滚动；块面选区回调同样不更新（TextCoordinator:505）。
② 宽屏双栏分支无 caret 滚动跟随（ViewContent:16 wideColumns
无 onChange caretScrollSig），Duo 展开/iPad 编辑下行沉键盘
后不滚。③ targetBottom=kbTop−41 写死胶囊 32+1+8
（ViewContent:125），大屏 scale 1.18 胶囊高 37.8 需 46.8、
1.3 高 41.6 需 50.6，光标行底被胶囊压 5.8/9.6pt；选中
工具栏高亦非 32。另只向下滚、光标上移出视口不回滚。
修复：选区回调同点 noteCaretWinBottom；跟随逻辑抽单点供
单列/双栏共用；余量按 chromeScale 派生胶囊高。

### A4 失焦不即时落盘（低）
finishEditingSession 与两协调器 didEndEditing 均不 saveNow/
scheduleSave（Header:900 注释称「失焦链自理」与实现不符），
靠编辑时 onChange→scheduleSave 0.6s 防抖（History:553）+
离页 saveNow + 退后台/内存警告冲刷（App:328）。残余窗：
打字后 0.6s 内点完成且前台进程被杀，最后编辑丢失。
修复：didEndEditing/finish 单点 saveNow（幂等、同步串行）。

### A5 MD 列表续项丢缩进（低，双端同规）
mdListItem 解析缩进但 nextPrefix 不带缩进（ModelMd:274），
嵌套项 `  - [x] 乙` 回车续项落顶层 `- [ ] `，层级丢失；
Web mdItemOf 逐式相同（md-session.js:87），属双端既定
口径。`*`/`+`/`1)` 项形两端均不续项（回车原生续行）。
修复（如裁定改）：nextPrefix 带原缩进、双端同改+断言。

### A6 hitOffset 可落字素簇内（低）
目标列 hit-test 逐 UTF-16 偏移取 caretRect（ModelNav:485），
最近者可落在 emoji/组合字簇中间，selectedRange 劈簇；
长行逐偏移 caretRect 亦为 O(n) 布局。修复：偏移集先经
字素簇界过滤。

### A7 选中工具栏标题项标签截断不可辨（低）
槽宽 91pt（402 屏）下前三项同呈「AA Headin…」，H1/H2/H3
截图不可区分（minimumScaleFactor 0.8 仍截断，Menus:838）。
修复：标题项短标签（H1/H2/H3）或图标区分。

## 静态门与场景账

- 定向门（本机，基线树）：[43][128][129][191][238][239]
  SELECT PASS；[29][253][254][256] 绿；[24] T24-7 红
  （标题截断 census `unicodeScalars.count > 10 &&
  !titleFocused` 缺失，基线既有、属标题面不在本分面，
  登记不修）。
- 既有场景对账：enter_split（回车拆段+Shift 负对照）、
  md_dual_state/cycles（双态+续项循环）、done_capsule_cycle
  （kb 三行序）覆盖本面状态机；本景 audit-plain 补几何量测。
- Diag：EDIT kb visible / md route / md leave / sel run /
  compose shift / caret scroll 均已登记 DiagCoverage；
  A1 帧变化、A3 选区滚动无记行（修复时同批补）。

## 未验清单

- 真机：拼音组字全序列、键盘升降胶囊跟随手感、点按落点
  精度、选中工具栏横滑、硬件键盘实键跨块（A2 以量测+
  代码定因，未实键）。
- Duo 折/展、iPad、手机横屏形态本景未跑（精简景单 iPhone）；
  A3②宽屏缺口为代码定因。
- 首行回车抖动归线 E，本面未重复验。

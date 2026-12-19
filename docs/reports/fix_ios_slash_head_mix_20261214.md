# iOS 空段斜杠首插同行混排根治（2026-12-14，线 G）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

## 症状与根因对照

用户报斜杠引用/提示块插入行开头依旧无法同行混排。Web 线 D
（af9dafad）已定因根治：空段斜杠落块级 MD 骨架占整行，后续
打字无物化承接；段内有他文才产原子。

iOS 同病同机制，日志实证（2026-12-14_15-21.log）：

- 14:25:31 段内有标记时 `/codeBlock`：`mix materialize
  marks=1` + `atom insert codeBlock`，原子混排正常。
- 14:28:30 空段 `/callout`：`md apply callout via=token` →
  `md forge callout` → `md skeleton n=1` 骨架段，随后反复
  md enter/leave、canvas focus 点按尝试，无原子产生。
- 代码层：`shouldInsertInlineAtom`
  （MomentEditorModelSlashDetect.swift）无选区时恒
  `return !restTrimmed.isEmpty`，空段回 false → executeSlash
  落 forgeMd 骨架。分流判据按插入位置分叉即根因。

## 修复（Web 同口径）

- `EditorModel.emptyHeadAtomActs`
  （MomentAtomKind.swift，与 atomSlashActs 同处单源）：
  quote/callout/codeBlock/formula/mathBlock 五型，与 Web
  `EMPTY_HEAD_ATOM_ACTS` 逐项一致。标题/列表/待办块续行型
  维持骨架，表格/分隔线/媒体不变。
- `shouldInsertInlineAtom` 空段（token 外无非空白）且 act
  入五型集时回 true，同产原子；整段选区、骨架否决门
  （表格/多行代码/H4-6）不变。
- `applyInlineAtomSlash` 插入前判 emptyHead（无选区+五型+
  段内无他文），插入后 Diag 记
  `EDIT slash head atom insert {act} {bid} form=atom
  panel=open`（Web 同行式）并 `openAtomEdit` 开子编辑面板
  改种子；提交走既有 commitAtomEdit，光标落原子后同行
  续打/再斜杠。取消面板种子原子保留、光标落原子后。
- 存量骨架段不变，再斜杠仍走骨架升格/物化既有路。
- 宿主面与 shouldInsertInlineAtom 既有门一致
  （paragraph/todo/list-item）；Web host_para 含列表项，
  口径对齐。

取舍同 Web 登记：空段 `/codeBlock` 由多行围栏骨架改短代码
原子+单行面板，多行代码仍可经粘贴/导入/手打围栏；空段
引用/提示不再产整行块级形态。

## 断言与验证

- 门禁 `verify_ios.d/11-g200-g217.sh` 新增 SLASHHEAD-1..6：
  集精确（五型+标题三档/待办/双列表）、负对照（表格/
  分隔线/媒体/卡块/paragraph 不入集）、空段门、面板
  开启+Diag 行、续项、模拟器景登记。定向跑段
  SLASHHEAD OK。
- 模拟器真序列景 `slash-head`
  （MomentSimCaretEnter.planSlashHead，注册
  MomentSimScenes/MomentSimAuditMd）：八型逐型空段真键入
  `/` → applySlash 选单 → 断言产原子+面板开 → 面板改
  种子提交 → 同行续打乙 → 再斜杠引用 → 断言双原子同行；
  table 负对照恒块级无原子无面板。合流整档统一跑
  Actions 严格 27.2，本线未单独 dispatch。
- 改动 Swift 文件 parse 全过；全模块 typecheck 两轮：首轮仅 widget 双 @main 清单误纳一错（与本线无关），排除后二轮 600s 超时未完、日志零 error（多线抢 CPU），完整 typecheck 待合流整档 CI。
- 单文件体量：SlashDetect/AuditMd 压注释回 1000 行限内，
  AtomKind 982、SimScenes 999。

## 与线 E 冲突面

线 E（Moment-iostap）改动：workflow、Hashtag、Model、
SlashDetect、TextView、ViewPanels、SimAuditMd、
SimMixHeadBold、SimScenes、verify 11 段。本线重叠文件：
SlashDetect（E 改 openAtomEdit/commitAtomEdit 注释与标记
分流，本线改 shouldInsertInlineAtom/applyInlineAtomSlash
及注释压缩，不同 hunk）、SimAuditMd（E +4 行，本线
switch +1 行并压头注释）、SimScenes（同 case 行各加一景
名，合流时同行合并）、verify 11 段（双线均尾部追加，
合流顺序拼接）。AtomKind/CaretEnter 本线独占。

## 未闭项

- 模拟器 slash-head 景未跑（合流整档 Actions），真机终判
  未报：空段八型产原子/面板/同行追加/续项须真机确认。
- comp_tail 组字尾空段首插：iOS 无 Web comp_tail 门，
  组字查询在 executeSlash 首清 marked，真 IME 序列真机
  终判覆盖。
- Web 线 D 续作结论未落地，标题/列表/待办原子化为
  双端一致预判，合流与 D 对账。
- 待办/列表续项仅段内单原子段末回车；混排段（原子+
  他文）回车仍普通 split，不续项。

## 续作对账：三型与 Web 定案对齐（2026-12-14）

Web D 续作实测定案（1ad6bacf）：空段标题/列表/待办
保留块级骨架续行——原子单项+面板 Enter 提交破坏标题
层级/列表多项编号递增/待办多项勾选，多项升格余项
丢失。iOS 首轮选原子化与之冲突，本续作改判对齐。

iOS 原子化三型实测（代码层，本机无模拟器）：空段三型
产单项原子+面板，续项靠 splitBlock contAct 单原子段末
回车产下一同型原子开面板——每项必经面板、Enter 即
提交，无原生续行手感；标题原子无整行层级渲染；
promoteSkeletonAtom 多项列表塞一原子 body 以 \n  joined、
草稿 atomDraftText 只取首项 children，余项提交即丢；
多项待办 checked 只单项承接、多项串 bullet 且字面
[ ] 入正文；编号 start 升格不落 attrs 恒 1。与 Web
实测同病同机制，定案成立。

改判落码：emptyHeadAtomActs 只留胶囊五型，三型空段
恢复 forge 块级续行（回车续项/标题下行原生）；
splitBlock contAct 原子续项整删；promoteSkeletonAtom
列表逐项单项原子（待办逐项保 checked、编号逐项
start=首号+序、普通项不串型），物化逐行升格本已
逐项保 checked/start 不变。五型原子化保留。

断言 SLASHHEAD 改判注血统：-1 集精确五型、-2 负对照
扩三型、-5 改锁升格逐项+contAct 零残留。静态
verify_ios_static.sh STATIC ALL PASS。模拟器景
slash-head 更新：五型产原子+面板，三型 forge 无原子
无面板、打字后再斜杠升格混排，表格负对照；合流
整档跑 Actions，本线未单独 dispatch。Swift 编译
本机无工具链，靠合流 CI。真机终判未报。

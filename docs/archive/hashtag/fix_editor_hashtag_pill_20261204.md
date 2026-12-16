# 正文行内 hashtag 胶囊根治（HT236）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

用户 2026-12-04 15:06 于 0.9.113 真机实报：编辑页正文区输入/存在
`#标签` 时正文内不渲染。15:07 钉死目标形态：正文 hashtag 呈现为
**胶囊（pill）包裹文本**，与卡面蓝胶囊同语义形态，非仅变色/高亮；
15:07 补定时机：**输入成形、回车后即时渲染**（键入 `#标题` 按回车
后该标记即时转胶囊，与 Web 编辑器 Enter 臂口径对齐），非逐字键入
过程中变形。15:09 收口标准：不以落码+静态绿为完成态，实跑证据与
装机确认清单见 §五、§七。分支 fix/editor-hashtag-realtime-20261204
自 release/0.9.113 尖（9dcf2fc1）拉，归 0.9.114 队列。

## 一、定因（proven，源码实证）

通读原生编辑器行内渲染全链与 Web 对照后，缺口在两层、且双端均无
正文胶囊先例（本项为用户钉死的新增产品口径，行为基准 = 卡面
`.glass-tag` 令牌族 + Web Enter 臂成形时机）：

1. **解析/模型层未收编**：编辑面行内渲染唯一通道是 runs 模型
   （`Marks.attributed(runs:)` 建串、`Marks.runs(from:)` 回读），
   runs 键集（bold/italic/code/underline/strikethrough/highlight/
   _link/sup/sub/mathTex）无 hashtag 通道，纯文本 `#标题` 不产生
   任何标记。
2. **渲染层亦缺**：字面语法 acts 的既有呈现机制是「显示层涂装、
   不入 runs」（`==…==` 经 `Marks.applyHighlightTint` 在建串时涂
   `.backgroundColor`）；hashtag 连涂装函数都不存在。
3. **Web 对照**：editor.js `INLINE_ACTS` 同样不含 hashtag，Web 标
   签呈现只在列表卡面（list.rs `scan_tags`/`is_tag_char` 派生）；
   core md.rs 与原生导出内联渲染均无 hashtag 呈现（MD 预览/导出
   不在本线作用域，用户口径只点名编辑页正文区）。
4. **成形触发点现成**：回车在 Coordinator.shouldChangeTextIn 走
   splitBlock → 源块 nodeVersion 变更 → updateUIView 的
   versionChanged 支强制 reloadContent——Enter 臂收敛路径无需新
   造事件链。
5. **TextKit 世代 = TextKit 2**（在产代码多处依赖
   `tv.textLayoutManager`）：胶囊须走 TK2 布局片段绘制；附件
   （NSTextAttachment）方案否决——会以 U+FFFC 污染 runs 回读落盘
   （粘贴图片旧 bug 的在仓伤疤），与「attributedText ⇄ runs ⇄
   text 同串」架构不兼容。

## 二、落码（解析/渲染单点，不在消费方打补丁）

- **新文件 MomentEditorHashtag.swift**（单点全包）：
  - `HashtagScan`：纯扫描器，与 Web `scan_tags`/`is_tag_char` 及
    原生卡面派生 `MomentHomeDerive.tags` **逐字同口径**（`#` 起、
    其后 ≥1 个标签字即成段；标签字 = alphanumerics ∪ {`_`,`-`}；
    任意位置无前置边界；段含 `#` 本体；UTF-16 NSRange 返回）。
    正文胶囊与卡面胶囊对同一文本判定一致（同语义单源）。
  - `HashtagPillPaint`：显示层涂装（自定义键
    `NSAttributedString.Key.momentHashtag`，**不入 runs、不落
    盘**，与高亮涂装同层）；资格守卫：段首带附件/链接/等宽字
    体/删除线者不涂（与代码/链接/删除线 acts 不抢面）；`apply`
    （建串时全涂）与 `refresh`（段集逐值比对、无变化零写回防
    闪烁）两面。
  - `HashtagPillLayoutFragment`（NSTextLayoutFragment 子类）：
    draw 时先按文本段矩形画**真胶囊**（glass 令牌填充+描边、
    横向内距与高按正文字号比例派生、半径 = 高/2 全圆角），再
    super.draw 绘制字形；`HashtagPillLayout.install` 把布局委
    托装到编辑器各文本视图（委托位已被占用绝不覆盖，两态
    Diag 记行）。
- **接线**（MomentEditorText.swift 三处）：makeUIView 装委托；
  reloadContent 建串后非代码块涂装（完成态灰字后置覆写、顺序
  有意）；updateUIView 非编辑态刷新（失焦后外部变更亦收敛，
  编辑中不刷新 = 回车前保持字面的时序构造）。
- **令牌**（MomentTokens.swift）：新增 `glassLabelAccentUI`
  （与卡面字色令牌逐值同源的动态 UIColor 变体；linkBlue 同值
  不同令牌、不可代用，注释钉死）；填充/描边复用既有
  glassControlTintUI/glassBorderUI。
- **Diag**（红线第 9 条）：`EDIT hashtag form <块> n=<段数>`（回
  车成形）、`EDIT hashtag pills <块> n=<段数>`（非编辑态收
  敛）、`EDIT hashtag layout delegate=1/0`（机制在位判读，
  logOnce）三记行；DiagCoverage editor 条目认领新文件/锚/决
  策键、bridge 条目认领新场景文件（登记册 #5）。

## 三、时机口径（用户 15:07 钉死）

- 编辑中（聚焦）键入 `#标题`：**保持字面**（updateUIView 编辑
  态不刷新涂装，构造保证、非守卫侥幸）。
- 按回车：splitBlock → 源块版本变更 → reloadContent 重建并涂
  装——**同拍成胶囊**。
- 胶囊后续编辑：聚焦即回到字面可编辑（编辑态不涂装）；退格删
  `#` 后失焦/回车重建时段集变化、涂装自动消解（refresh 段集
  比对收敛）；选区可在胶囊内任意落点（文本本体未动、非附件
  语义，光标/选区行为与普通文本一致）。

## 四、四维交代

- **实时性**：成形走既有版本变更事件链（回车 → 重建 → 涂装，
  无轮询无 TTL）；非编辑态变更经 updateUIView 刷新收敛；刷新
  段集不变零写回（不闪烁、不触发无谓重排）。
- **准确性**：标记范围与字面严格对应——扫描口径与卡面派生/Web
  搜索单源同口径，双实现同语料交叉对账全等（§五）；涂装只加
  显示层键，runs 回读与落盘文本逐字不变（场景断言锁）。
- **完整性**：不丢不串不外加——源文本零改动（断言
  source_text_intact/runs_unpolluted）；代码块排除；与高亮并
  存不互扰（场景断言 coexist_*）；委托位被占时不覆盖、Diag
  明示（delegate=0 即机制被阻、不得当作通过）。
- **可靠性**：布局委托安装幂等（已装跳过）；涂装刷新失败面 =
  段集比对回落全量重涂；像素判读有负对照（圆角外点色距小、
  段外点色距大）；Diag 三记行使「该成形而未成形」可直接读出
  断点（成形记行缺失 = 建串面未达、delegate=0 = 布局面被
  阻、pills 记行缺失 = 收敛面未达）。

**口径出入点名（请主线/用户裁）**：任务书负对照写「井号数字不
误染」，但既有单源口径（Web is_tag_char 的 alphanumeric + 原生
卡面派生）下 `#123` **成段**——数字是标签字、卡面会派生为标
签。本线按单源口径实现（正文与卡面判定一致、同语义优先），
harness 以 digits 用例锁此口径；若产品口径要改「纯数字不成标
签」，须双端单源同改、另行立项，不在本线擅自另立。

## 五、实跑证据（与故障环境匹配面）

1. **扫描器宿主实跑**（本机 Linux Swift 6.4.2，swiftc -O）：自
   MomentEditorHashtag.swift 原样抽出 HashtagScan 本体 + 20 用
   例（CJK/中段/粘连/裸 #/# 后空格/行尾 #/字符集/数字段/中英
   标点截断/空格截断/双 #/多段/emoji 前缀与截断/空串/无标签/
   尾段/重复段/与高亮并存）→ **20/20 PASS**。如实记：首跑唯一
   FAIL 是用例期望写错（「结尾是 #末段」中 # 的 UTF-16 下标
   为 4、期望误写 5），扫描器输出正确、改期望后全绿。
2. **双实现交叉对账**：Web scan_tags/is_tag_char 原样移植为
   Rust 宿主程序，同语料 19 例（去重例除外）→ **19/19 PASS**，
   与 Swift 侧逐值一致。唯一设计内差异：卡面派生对标签值去重
   （展示列表口径），正文涂装逐段呈现（含重复段）——呈现面口
   径、非判定分叉。
3. **真类型检**（构建同款参数逐文件 primary 真编译，本机
   Swift 6.4.2 + SDK 27.2）：新文件 2 件 + 改动文件 4 件
   （MomentEditorText/MomentTokens/MomentDiagCoverage/
   MomentBridgeUITestDriver）**全零 error、.o 产出**。过程如
   实记：首轮抓出 7 处真实 API 形态错误（textContentStorage
   不存在→textContentManager as? NSTextContentStorage、
   enumerateTextSegments 标签 for→in、SegmentOptions
   .ensuresLayout 不存在→空集、rangeInElement→range、
   attributedString 可选解包等），逐处对 SDK overlay 修正后
   全过——未经此检这些错误会留到组版冒烟才暴露。
4. **静态段全绿**：verify_ios_static.sh **STATIC ALL PASS
   （1029 ✓）**，含新组 [236] HT236-1..7、[231]/[232] 治理
   组、B25-11 目录普查（新景入册）、DC181 双向对账、DT46-6
   构建接线集合对账、[9] I5 归类。
5. **桥场景**（装机面，§七判读）：`hashtag_pill_roundtrip`
   经 UITextInput 真 delegate 链输入（insertText 走
   shouldChangeTextIn 全链，与真键入同路）——回车前字面、回
   车后同拍成段、源文本/runs 零污染、布局片段类命中、成形
   Diag 在位、窗口渲染像素判读（填充在位+圆角负对照）、胶囊
   内选区落点、删 # 后失焦消解、与高亮并存，全步 collect-all
   逐断言判读。

## 六、登记册逐册打勾（REGISTRY_CHECKLIST）

- #1 断言组：新组 **[236] HT236** 入静态段（11-g200-g217.sh，
  源码扫描 7 项含负对照）；组号取舍：[235] 已被 diag 线 DG235
  占用，本线取 236；与跨行选择线自编 SEL236 同号不同前缀，
  合流时若撞号按先例顺延改判（锁值不动）。
- #2 FFI 契约：不涉（零 FFI 变更）。
- #3 桥工具面：工具数不变（46 件基线不动），仅新增 UITest 场
  景（app 内目录、非桥工具）。
- #4 活体场景：桥 Scenarios 不涉；UITest 场景新增 1 件（下
  #10）。
- #5 DiagCoverage：editor 条目认领新文件+锚+决策键；bridge 条
  目认领新场景文件；DC181 双向对账绿。
- #6 桥场景 gs 目检面：不涉（UITest 景非桥景）。
- #7 构建接线：两新文件各入全 **178** 遍清单 + 各一遍
  primary + 两 .o 入链接表；**遍数基数 176→178 全册改判**
  （计数锁 44 处 + python 计数 3 处 + 遍数文 5 处 + DC181-1
  与 REGISTRY #7 账面同步）；DT46-6 集合对账绿。
- #8 verify 组数账：静态段组清单增 [236]（ALL PASS 行含
  [236]）；全量 verify 组数归合流批对账。
- #9 DOCS 索引：本报告入 §三（gen_docs_index 已重跑、
  verify_docs 终绿，见提交笔）。
- #10 UITest 目录：Driver catalog 新增 hashtag_pill_roundtrip
  （fixture.title）；B25-11 普查 want 集同步；UITESTALL 合读
  面 24→25 件（verify_ios.sh 清单与沿革注同步）；I5 豁免集
  增新场景文件（夹具字面量面随新文件）。

## 七、装机确认清单（0.9.114 装机后逐项判读）

桥侧（app 前台在线后跑 uitest_run 景 hashtag_pill_roundtrip，
逐断言名判读，任一红即该面未收敛、回本线）：

1. `literal_before_enter` ✓ = 回车前保持字面（时序口径成立）；
   红 → 编辑态刷新面被误触发。
2. `pill_formed_on_enter` + `diag_form_logged` ✓ = 回车同拍成
   段且 Diag 有 `EDIT hashtag form` 行；前红后绿 = 涂装面未
   达、前绿后红 = 记行面缺。
3. `source_text_intact` + `runs_unpolluted` ✓ = 落盘文本与
   runs 零污染（胶囊纯显示层）。
4. `pill_fragment_class` ✓ = 定制布局片段真在位；红 → 委托
   未装（配合第 8 项判读）。
5. `pill_fill_present` + `pill_corner_rounded` ✓ = 像素面真
   胶囊（填充+全圆角，负对照成立）；仅前红 = 绘制未达、仅
   后红 = 圆角几何错。
6. `selection_inside_pill` ✓ = 胶囊内选区落点与普通文本一
   致；`pill_dissolved_on_blur` ✓ = 删 # 后失焦消解。
7. `coexist_pill_formed` + `coexist_highlight_kept` ✓ = 与高
   亮行内 acts 并存不回归。

Diag 直读（桥 diag 工具或诊断页）：

8. 冷启后应见 `EDIT hashtag layout delegate=1`（logOnce）；
   若为 `delegate=0` = 布局委托位已被他方占用、胶囊机制被
   阻——**不得当作通过**，回主线定因。

真机手验（桥景覆盖外、终判归用户）：

9. 物理键盘/软键盘真键入 `#标题` 回车：成形无闪烁、光标落
   点正常；拼音组字过程中不误成形（组字文本经 markedText 守
   卫、桥景不覆盖 IME 组字面）。
10. 深色模式下胶囊填充/描边/字色目检与卡面胶囊一致（令牌动
    态色、桥景像素判读只验浅色面）。
11. 与跨行选择线（SEL）同批装机互不冲突：胶囊为显示层涂装
    + 布局绘制、不动选区/手势仲裁面；编辑块内跨行选择走系
    统面，胶囊段内起止点按普通文本处理（第 6 项桥景已锁段
    内落点，跨行拖拽手感归 SEL 线判读面）。

## 八、未竟面

- 全量 verify + tree 组版冒烟：按验证合并跑口径归 0.9.114 合
  流批统一树执行（本线只做落码+本线定向证据如上）。
- 装机景 hashtag_pill_roundtrip 真机实跑：随 114 装机按 §七
  判读（本机无真机面、桥景代码已经真类型检与静态锁）。

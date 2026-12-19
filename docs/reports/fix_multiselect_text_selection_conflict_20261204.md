# Web 多选与系统文本选择冲突（fix_multiselect_text_selection_conflict_20261204）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：现行

状态：已落码 + 本线定向验证全绿（2026-12-04）；未部署，按「验证合并跑」口径随下一轮 Web 合流批（与展开计数 Web 面 §65 同批）一次全量后上线。

分支 `fix/web-multiselect-selection-conflict`，基点 = 生产分支 `feat/web-splash-rust-page` 尖 `8ac1bc6a`（生产戳 ac9654c792 对应树）。

## 一、缘起与定因

用户 2026-12-04 08:54 真机截图实报：Web 首页多选态下，置顶《使用指南》卡标题「使用指南」被 iOS Safari 系统文本选区抓走——蓝色选区手柄 + 高亮压在已选中（蓝框）卡片上，与长按进多选的手势并发冲突。

**证据（proven）**

- 触发面 = 首页时间流卡片整卡（文本卡 `.list-item` 与图文卡 `.img-card` 同面）：press 路径（list.rs `arm_longpress`，450ms）在 pointerdown 挂载，无 selectstart/contextmenu 防护，全靠 CSS 禁选兜底。
- CSS 缺口逐项回码：`.list-item` 只有标准属性 `user-select: none`，无 `-webkit-user-select`、无 `-webkit-touch-callout`；`.img-card` 连标准属性都没有（仅 `.img-cover` 子元素有 callout 抑制，卡身/标题不在内）。
- 机制实测（tree Playwright WebKit，对生产域）：`.list-item` 计算样式 `userSelect="none"` 而 `webkitUserSelect="text"`，标题文本节点 `.item-title-text` 为 `userSelect="auto" / webkitUserSelect="text"`——WebKit 把标准与 prefixed 当两个属性分开计算，其选区机理（iOS 长按选区即其 UI 层手势）只认 prefixed；Chromium 两属性别名同值（标题节点双 none），同探针真实触摸长按全程选区为空、450ms 正常进多选——缺陷为 WebKit/iOS 专属，与真机截图互证。
- 口径标注：iOS 长按选区是 WKWebView UI 层手势，无头 WebKit 无此面，行为级复现以用户真机截图为准（proven）；无头侧可锁的是选区机理的 CSS 前提（计算样式逐值）与按压下 DOM 选区行为。曾有一度把「双击标题选出字」记为复现，经定位实为双击第一击打开备忘、第二击落在编辑页内选词（锚链 blk-p/editor-body），已撤回该读数——编辑页可选反而是负对照的正证。

**判读**：根因 = 卡面禁选声明不完整（WebKit prefixed 缺失 + callout 未抑制 + 图文卡整面未禁），非手势时序问题；长按机本身（充能/触发/取消，§64）无恙。

## 二、修法（根治、单点、作用域精确）

全局样式单点（styles/base.css），不内联、不逐卡打补丁、不加 JS 抑制：

- `.list-item` 主规则：`user-select: none` 旁补 `-webkit-user-select: none; -webkit-touch-callout: none;`（三件套 + 机制注释）。
- `.img-card` 主规则：补齐三件套（同式 + 注释互引）。
- 作用域 = 首页时间流卡面这一非编辑表面两规则；编辑面（`.editor-body` 本体、输入框）零触碰，§66 锁带负对照守之。分组头（.section-header）非 press 表面、无长按语义，不在作用域（决策点记录在案）。

## 三、断言与验证

- **新锁 §66**（verify_rustweb）：两卡主规则三件齐备（剥注释后解析声明本体，防注释蒙混）+ 编辑面负对照（.editor-body 本体无禁选、全局通配无 user-select）+ 探针登记。基线（生产尖）恰红 5 项声明缺失 + 探针缺失，修复树全绿。
- **新探针 tests/probe_multiselect_selection.mjs**（登记 run_all）：双引擎 25 项。
  - WebKit：卡面/标题计算样式三值全 none；鼠标按压保持（充能→进多选）与多选内拖过标题，DOM 选区恒空；负对照编辑页双击选词成立（选出「演示」）。
  - Chromium（CDP 真实触摸整串）：长按标题 300ms 充能呈现、700ms 进多选、1200ms 选区仍恒空；多选内点按切换勾选（1→2）；退出后纵滑滚动正常、未误入多选；短按打开进编辑页；负对照编辑页单击+ Shift 方向键选词成立（选出「备忘演」）。选词法按引擎分：Chromium 下编辑器自有指针机吞鼠标双击/拖选，键盘选择为其真实路径（隔离实验定版）。
  - 对生产域（修复前）WebKit 段负跑：恰红机制两项（cardWk/titleWk = "text"），其余全过——探针判别点与根因声明逐一对应。
- **回归子集**（修复 dist，tree 构建）：probe_multiselect ALL PASS、probe_longpress_feel ALL PASS（§64 充能/震动不回归）。
- **verify_rustweb 本机全跑**：208 ✓；14 红全为「dist 缺失」环境项（本机工作树未建 dist，dist 存在性预检段；与本改动零交集）。§8 预算以 tree 构建产物核：wasm 4,769,417 B ≤ 顶 4,770,073（余 656 B；增量 128 B = 两规则新增声明字节，注释在构建期剥除不计）——合流批带 dist 复跑 §8 为准。

## 四、数据四维

- 实时性：纯呈现层 CSS，无数据路径；多选进入/切换的呈现时序由 §64 与 probe_multiselect 回归守恒。
- 准确性：禁选只作用于卡面计算样式，探针以标题文本节点的 computed 值逐值验真（非声明文本自比）。
- 完整性：编辑面/输入面选择能力零损伤（双引擎负对照实证）；卡面点按、左滑、键盘打开等既有交互经回归子集守恒。
- 可靠性：§66 锁机制（声明本体 + 作用域负对照 + 探针登记），后续删任一声明或外溢到编辑面即红；真机终判（iOS 长按选区不再出现）归合流批部署后装机手验。

## 五、未竟面

- iOS 真机终判：部署后长按卡片标题进多选，确认无系统选区手柄/高亮、无 callout（本线无头面到此为止，已如实分级）。
- 全量 run_all 归合流批（合并跑口径），本线未抢跑。

## 六、合流与部署账（2026-12-04 批四回填）

- 合流：本线 169f3cb9 以合流笔 9244c91e 入 deploy/web-merge-batch4-20261204，verify 节 §66 在位。
- 全量：probe_multiselect_selection 在合流树与生产域各 ALL PASS 一次（双引擎）；wasm 增量归因 +128 B。
- 部署：随批四上线，生产戳 8c4edbb84a。终局报告见 docs/archive/deploy-web/deploy_web_merge_batch4_20261204.md。

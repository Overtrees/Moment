# 线 AI：子页全量适配排查与补齐（2026-12-19）

> 状态：证据层线报告 · 适用端 iOS+Web · 最近核对 2026-12-19
> 结论状态：现行

## 范围

用户 2026-12-19 11:53 以 1.3.9/190 真机四项实报立项（照片
证据：日志预览页滚动条贴右缘压圆角）：①备份页/诊断日志页/
MCP 桥页双列遗漏；②今日日志预览页页眉手机横屏未按其他页
同款适配，扩至全部子页页眉逐形态排查；③日志预览黑底卡滚
动条隐藏，同类滚动面同口径；④日志预览页手机横屏返回钮偶
发无响应（竖屏正常），定因并根治。

执行口径（用户 2026-12-19 12:23 调整）：验证以代码层通读
排查 + 静态门禁 + 本地探针/像素量测为主；景断言照常落码
登记锁行为，景执行合并到出包固定包一次跑消费方景，不逐
改动开景轮。已在跑的复现轮（返回钮真点景 dispatch
50440451165）跑完即停。Duo/iPad 按模拟器+代码层终判（用户
2026-12-17 裁定）。

## 一、排查账（逐页：双列 / 页眉 / 滚动条 / 命中区）

代码层全子页通读结论（修复前状态，逐项有源码出处）：

### iOS

| 页 | 双列 | 页眉（横屏/Duo/iPad 入栏） | 滚动条 | 命中区 |
|---|---|---|---|---|
| 设置首页 | 已适配（settingsTwoColumn） | 已适配（ChromeView） | 页面级保留系统指示器 | 正常 |
| 备份 | **遗漏**（.standard 单列） | 已适配 | 页面级保留 | 正常 |
| 诊断 | **遗漏**（.terminal 单列） | 已适配 | 当天卡已隐藏 | 正常 |
| 日志视窗（今日/归档） | 不适用（终端全宽阅读面，cap 认行长） | **遗漏**（自持 HStack 页头，不认竖栏形态、无 NavSwipeBackProbe、无 SUBPAGE 决策行） | **遗漏**（黑底卡 ScrollView 未隐藏指示器） | **横屏偶发无响应**（见 §三定因） |
| MCP 桥 | **遗漏**（.standard 单列） | 已适配 | 最近调用卡已隐藏 | 正常 |
| 高级 | **遗漏**（单卡两行） | 已适配 | 页面级保留 | 正常 |
| 天气 | 已适配（cardColumns 双卡） | 已适配 | 页面级保留 | 正常 |
| 权限 | 已适配（settingsTwoColumn） | 已适配 | 页面级保留 | 正常 |
| 手势 / 语言 | 已适配（cardColumns） | 已适配 | 页面级保留 | 正常 |
| 回收 | 已适配（recycleColumns） | 已适配（多选态 leadingOverride 胶囊同入栏） | 页面级保留 | 正常 |
| 图片页 | 不适用（单图面） | 已适配（ChromeView column:nil，栏分支不依赖 column） | 无内滚动面 | 正常 |
| 救援 | **遗漏**（.standard 单列） | 不适用（根救援面，无返回钮、自持标题） | 页面级保留 | 正常 |
| 编辑器斜杠面板 | — | — | **遗漏**（面板内 ScrollView 未隐藏指示器，其余面板面均已隐藏） | 正常 |

页眉形态机制单点为 `SubpageLayout.headerAlign`（ChromeView
消费）：手机竖屏 inline（钮贴内容列缘）、手机横屏/Duo 折叠/
展开竖/展开横/iPad 竖/横均 rail（返回上、右槽下入右栏列，
钮心距右缘 48+安全区）。全子页页眉遗漏仅日志视窗页一处：
其自持页头在 rail 形态下返回钮仍贴左上内容列缘、钮心不对
齐中心线，且无右滑返回探针——与用户实报形态一致。

### Web

| 页 | 双列 | 页眉 | 滚动条 |
|---|---|---|---|
| 设置首页 | 已适配（容器查询 .set-groups） | 已适配（横屏栏规则） | — |
| 备份 | **遗漏**（单列平铺） | 已适配 | — |
| 诊断 | **遗漏**（单列平铺） | 已适配 | **遗漏**（.diag-body 未隐藏滚动条） |
| 日志视窗 | 不适用（终端全宽） | 已适配（panels.css 横屏栏规则含 diag-log-page，导出钮同入栏列） | **遗漏**（同 .diag-body） |
| 高级 | 不适用（Web 仅诊断一入口） | 已适配 | — |
| MCP 桥 | 不适用（Web 无此页） | — | — |
| 代码块 pre / 表格包裹 | — | — | **遗漏**（overflow-x auto 未隐藏滚动条） |

## 二、修复（按内容特性分栏，不硬套）

双列谓词沿线 AD/AH 口径：内容可用宽 ≥ 2×202 + 槽距 28
（`SubpageLayout.twoColumn` 单点，下限 202）。分栏按内容
特性：

- **备份页**（iOS+Web）：左主操作（状态 hero/超期横幅/导
  出导入/风险注）、右操作历史（独立记录列）；历史为空不
  立空右栏、回单列逐值不变。列形态 .standard→.wide。
- **诊断页**（iOS+Web）：左设置卡+当天终端卡+导出行、右
  历史归档+库状态；列形态保持 .terminal（日志行长受益于
  宽，双列后记录行仍完整）。
- **MCP 桥页**（iOS）：左控制面（开关/通知/指纹/配对/密
  钥流）、右最近调用监控面。.standard→.wide。
- **高级页**（iOS）：两运维入口彼此独立，双列各成一卡并
  排；单列合卡两行不变。.standard→.wide。
- **救援页**（iOS）：标题/边界卡全宽在上，左状态组、右动
  作组（主钮+动作卡）。钳 .standard→.wide（standard cap
  下双栏谓词恒假）。
- **日志视窗页**（iOS）：自持页头整替为 ChromeView 单点
  （column:.terminal，导出钮入右槽）——rail 形态返回上/
  导出下入右栏列、钮心认 48，inline 形态逐值不变；顺带
  获得 NavSwipeBackProbe 与 SUBPAGE 决策行。卡底距安全区
  改读 DuoChrome insets 单点（GeometryReader 自持退役）。
  双列不适用理由见排查账。
- **决策行分面**：SUBPAGE 行 twoCol 改认本页列形态谓词
  （旧口径恒记 settingsTwoColumn，terminal 列会误报），
  新增 col= 列形态与 page= 页标题分面，去重键含页（逐页
  决策可读）。
- **滚动条**：iOS 日志视窗卡 `.scrollIndicators(.hidden)`
  + 编辑器斜杠面板同口径（卡/面板内滚动面统一隐藏，页面
  级 ScrollView 保留系统指示器）；Web `.diag-body`、代码
  块 `pre`、表格包裹加 `scrollbar-width: none` +
  `::-webkit-scrollbar{display:none}`。
- **Web 双列**：备份/诊断页加分组容器（.backup-groups/
  .diag-groups），容器查询 ≥432 双列（与 iOS 同谓词同下
  限），窄档单列顺序不变；两页内容框升 wide 列 + cq。

静态锁改判（计数随机制变化逐项登记）：SPB-1（四页双列谓
词消费 + 视窗页 ChromeView + 指示器隐藏×2 + col= 分面）、
W18-8（内容框计数 9→11、桥页 .wide×2）、R19-14（救援钳
.wide）、PF61-1/3、SA78-1（调用 10→12）/SA78-2（geo 底
读 9→8）、DG56-3/DL59-2（底距认 duo.insets）、BC82（块尾
锚 .wide）、R31-3（pill 18→17）、BS186（粗体出口
120→119、DiagView 11→10）、IPAD39-5/8（46 基准 9→8）、
AX218-6（back_aria 点名改指 ChromeView 落位）、DC181（新
文件与四新面登记）、B16-1b（新文件全遍登记 260→261）。
SZ216：CompactTitle 自 MomentSettings.swift 迁入子页令牌
文件 MomentSubpageLayout.swift（纯搬移），CT30/GS109-1 改
指沿革。

## 三、返回钮偶发无响应定因

代码层定因（结构性，通读实证）：旧日志视窗页页头是全子
页唯一自持页头——ZStack 叠层（页头 HStack 压在终端卡
ScrollView 之上）、cap 居中自持几何（横屏 852 下钮帧
x≈82–128、y 7–53）、无 NavSwipeBackProbe、无 SUBPAGE 决
策行。其余全部子页页头走 ChromeView 骨架：rail 形态钮入
右栏列、位于内容框之外、不与滚动面叠层。稳态几何核算旧
页头无静态遮挡（卡 y≥81、标题胶囊居中不重叠、
NavSwipeBackGate 为 window 层 pan 且 shouldBeRequiredTo-
FailBy 恒真）——偶发无响应与叠层结构下的手势竞技相关
（滚动减速/旋转瞬态时叠层页头与滚动面同处一个 ZStack 竞
技场），该结构在其他子页不存在，与用户「仅此页横屏偶发、
竖屏正常」的实报分布一致（竖屏 inline 形态旧页头与骨架
几何等价）。

模拟器复现轮（dispatch 50440451165，旧代码）：景导航三
级预置连推未达日志页（backtap round=1 noframe、hits=0/5，
截图为未达页状态），未取得命中证据——不记复现成功、亦不
记产品通过。景已改动作驱动导航（逐级等自检面在位后经
openDiag/openToday 产品动作开页）并加 nav/noframe 诊断
行，修复后真点断言（横屏+竖屏五轮、认实测帧通道、route
回空判 tapped）在出包固定包消费方景执行。

根治：页头整替 ChromeView 骨架（§二）——钮入栏列、脱离
滚动面叠层、右滑探针与决策行随骨架单点，结构性差异整
除。真机终判随下版包：日志视窗页横屏多次点返回均响应。

## 四、验证（分层如实标注）

- **代码层**：全子页通读排查账（§一）；修复后逐页复核
  （双列谓词消费、页眉单点、指示器隐藏在位）。
- **静态门禁**：本机 verify_ios 合流后全量 1296 ✓，红仅
  ARTIFACT 类（本机无 iOS 产物，归出包门禁）与 SCALAR-1
  一项 /tmp 写满环境红（cp 写 main.swift No space，非代
  码红）；静态锁改判随变更同批（SPB-1/W18-8/R19-14/
  F30-38/PF61/SA78/DG56/DL59/BC82/R31/BS186/IPAD39/
  AX218/DC181/SR-5/DT46/MS218/B16-1b 等，计数与取段改
  指新结构；合流收尾 SIMTAP 普查改指
  MomentSimExistingBlock、DC181 认领新文件）。
  verify_rustweb ALL PASS（含 §39 双列分组/滚动条 frag
  与 §97 宽列类普查 4→6、§85 清单对账）。
- **Web 部署**：生产戳 `112719268b`（2026-12-19），
  verify_live 字节层 LIVE == ARCHIVE（index 剥 config
  逐字节、sw VERSION/md5、25 文件 md5、天气双 key 核
  值通过）。部署中定因并根治一例 SW 安装失败：sw CORE
  存储条目构建期 sed 追加在并发构建交错时重复，
  cache.addAll 对重复请求整批拒绝、SW 装不上（gaps
  探针「service worker registered」红实证）——CORE 条
  目改源 sw.js 单点声明、构建期不再追加，无旗标调试
  构建删三行；verify_rustweb 阶段二 CORE 重复 URL 锁
  在位。L1 探针 editor2/gaps 定向复绿；
  probe_idb_split 本机 WebKit EGL 不可用（浏览器启动
  失败），环境红非产品红。
- **本地探针**：probe_subpage_rail.mjs 新增备份/诊断双列
  与滚动条断言——横屏双列 406/406、scrollbarWidth=none、
  竖屏单列逐值不变，全绿；旧 styles 负对照三项如期红
  （双列/滚动条断言可判别）。既有 port-contact inline 一
  项本地红（emY−labY=4.5 > 阈 4），main styles 同值同红，
  为既存本地字体度量漂移、非本线回归，登记不改阈。
- **像素量测**：Web 同景图（修复前后，本地渲染夹具）见
  §五；iOS 各形态同景图与钮心像素账归出包固定包消费方景
  （subpage_audit_pages 矩阵步已登记：五页 × 七形态，钮心
  rail_center_scan + 双列 settings_twocol_scan + SUBPAGE
  决策行对账）。
- **景断言登记**：subpage-diaglog-backtap（横屏+竖屏五轮
  真点，锁命中行为）、subpage-backup/diag/bridge/advanced/
  diaglog 截图景入 sim_scenes.tsv 消费面登记，出包时随固
  定包跑消费方景。
- **真机终判**（随下版包）：①日志视窗页横屏返回钮真点
  （多次点按均响应、钮入右栏列）；②备份/诊断/桥/高级双
  列目视（横屏与 Duo 展开竖）；③日志黑底卡无滚动条贴缘；
  ④救援页宽屏双列目视。

## 五、同景图（Web 本地渲染，修复前后）

- 备份页横屏：修复前单列 / 修复后双列（左主操作、右历
  史）。
- 诊断页横屏：修复前单列 / 修复后双列（左设置+当天、右
  历史），终端卡无滚动条。
- 竖屏对照：修复后单列逐值不变。

图目录：`~/workspace/your_files/subpage-audit-20261219/`
（web-land-backup-before/after、web-land-diag-before/
after、web-port-backup-after、web-port-diag-after）。iOS 同景图：191 固定包（50477510097）矩阵产物只有 Duo 子页图，备份/诊断/MCP 三页 iPad 捕获景未取得，缺口登记（不拿旧图充数）；补景：子页景矩阵新增 iPad 三页捕获，随下版固定包回填。

## 六、附带观察（不扩围）

照片日志中桥夜间 heartbeat_timeout 反复重连（00:53 起约
每小时一轮 backoff）：桥心跳 20s Timer、lastPong 超 50s
判超时退避重连（MomentBridge.swift），App 后台挂起期间
Timer 停发、唤醒后判超时——**后台挂起预期行为，非产品缺
陷**，不另开修复。

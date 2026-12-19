# fix_rescue_safearea_census — 救援安全区全面排查 + 根治（Web 半）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 日期：2026-11-28
- 分支：`fix/rescue-safearea-census`，基线 main `9ab0f2b`
- 起因：用户实报「救援弹窗页面的安全区适配有问题」（未指明
  具体面），当日 19:17 用户正在 Web 端亲验笔记——本线按
  面板类优先、全集普查办理。
- 范围变更：原生半于 2026-11-28 用户裁定取消（见 §7），
  本线只办 Web 半；未部署、未推送（随 Web 下批合并）。

## 0. 口径

安全区各面自答（用户 2026-11-28 17:05 定案）：根层只给满
幅画布与运行时 inset 来源；每页/浮动层按自身口径消费
inset；一律运行时 env(safe-area-inset-*) / 视口单位动态
取值，禁写死任何单机数值。救援层在 index.html 外壳内联、
与应用解耦（应用死了也要能出条开面板），不能引用应用令
牌——其安全距只能在外壳样式内以 env() 直写消费。

## 1. 普查全表（Web 救援层）

| 面 | 设计口径 | 改前实现 | 偏差 | 证据级 |
|---|---|---|---|---|
| 救援面板 `#mn-rescue`（?rescue=1 直达 / 救援条点开） | 四边 env + 设计常量 | 顶/底 `calc(env + 20px)` ✓；左/右写死 20（`padding: 20px` 简写 + 只覆顶底） | 两侧不消费 env(left/right) | 源码 proven；视觉后果见 §5 实测 |
| 救援条 `#mn-rescue-bar`（12s 看门狗） | 底 env+16、两侧 max(16, env) | 底 `calc(env(safe-area-inset-bottom) + 16px)` ✓；左/右写死 `16px` | 两侧不消费 env(left/right) | 源码 proven；横屏钻挖孔实测 proven（§5） |
| 面板卡 `.mn-rescue-card` 内部（padding 22/20、动作钮区） | 与 inset 无关的内容设计距 | 同左 | 无——卡已由遮罩内距与视口缘隔开，卡内距随 inset 变反而破坏 §13 呈现收敛值，逐项论证保留 | proven（§13 (ii) 锁守值） |
| 面板卡高 `max-height: 100%` + `overflow-y: auto` | 卡高钳在遮罩内容盒内、内容内部滚动 | 同左 | 无——横屏实测卡高 353（= 内容盒 393−40）、scrollHeight 510 内部滚动、末钮可滚达（§5 注记） | 实测 proven |
| 救援层 JS（openPanel/showBar） | 几何全走样式表 | 零内联样式、只挂类名 | 无 | proven |
| viewport meta | env 非零前提 | `viewport-fit=cover` 在位 | 无 | proven |

## 2. 用户所见最可能面

判定：**Web 救援面板 / 救援条**（用户当日语境在 Web 端、
「弹窗页面」与面板形态合）。分级如实：

- 本线实测下唯一硬伤 = **横屏救援条**：改前条两端距视口
  缘 16px、挖孔 inset 59——条端（文案起端与关闭钮）钻入
  挖孔区 43px（§5 proven）。
- 面板两侧写死为口径偏差；卡本体因 max-width 520 居中、
  横屏卡缘恒远（实测 166）而不钻挖孔（§5 proven），后果
  为潜在面（卡宽口径变化时无保护）。
- 竖屏两面改前无可量测错位：顶/底 env 本就消费、左右
  inset 恒 0（§5 改前=改后逐值相同 proven）。用户所见的
  具体形态（横竖屏 / 条或面板 / 其浏览器语境的 env 实
  际取值）= **unknown**，登记 §6 真机格，不冒充已复现。

## 3. 救援层之外 Web 浮动面登记（只登记、不在本线改）

全仓浮层通例 = 「顶/底消费 env、两侧写死」；竖屏无感、
横屏挖孔侧为共同暴露面。逐面：

| 面 | 两侧形态 | 备注 |
|---|---|---|
| `#mn-swupd` 更新提示条（外壳） | 写死 16（底 env+16 ✓） | 与救援条同形同位——建议另线按同式 max 收口；其呈现值由 §13 (v) 锁、改式须连同评审 |
| 应用 toast（base.css:658） | 写死 16（底 env+16 ✓） | 同上 |
| `.storage-readonly-banner` 只读横幅（panels.css:341） | 写死 16（底 env+16 ✓） | 与救援条同槽位同形态，优先级同 swupd |
| `.storage-blocked` 存储阻断页（panels.css:329） | 写死 24（顶/底 env+24 ✓） | 全屏阻断面，横屏卡缘同理 |
| `.backup-modal-scrim` / `.backup-modal`（panels.css:232/238） | 写死 14（底 env+14、卡内底再叠 env） | **已定案**：原版公式移植（原生普查 E 类同判），不动 |
| `.sheet-wrap` / `.bg-sheet`（editor.css:1257/1262） | 写死 14（底 env+14、卡内底再叠 env） | **已定案**：同上 |
| `.eb-badge` / `.eb-panel`（base.css:687/692） | 右写死 16（底 env ✓） | 右侧单边暴露 |
| `.gesture-hint`（panels.css:11） | 写死 16（底 env+20 ✓） | — |
| `.diag-export-btn`（panels.css:314） | 右写死 16（顶 env+7 ✓） | — |
| `.splash` 启动页（index.html 内联） | 底 env ✓ | 100vh 旧口径另有定案，不在此面 |

## 4. 根治落点

`rust/apps/web/index.html`（外壳样式单点，救援功能零改动）：

1. `#mn-rescue`：删 `padding: 20px` 简写，四边逐边
   `calc(env(safe-area-inset-*) + 20px)`。
2. `#mn-rescue-bar`：`left/right: max(16px,
   env(safe-area-inset-left/right))`；底不变。
3. 救援层注释补安全区口径段（四边消费式 + 两侧写死沿
   革 + 层外同病只登记注记）。
4. JS 未动——导出诊断 / 修复启动 / 后端开关 / 关闭四
   动作行为零变化（§13 (i)–(vi) 全绿为佐证）。

## 5. 断言与实测

断言（verify_rustweb §13 新增 (vii)，扩既有救援节、不新
占节号——与在跑线 §24 编号零冲突）：

- 面板四边 `padding-*: calc(env(safe-area-inset-*) +
  20px)` 逐边在位 + `padding:20px` 简写零残留；
- 救援条底 env+16 + 两侧 max 式在位 + `left/right:
  16px` 写死零残留。
- 改后全量：**164 ✓ / 0 ✗，ALL PASS**（基线 163 ✓）。
- 负对照：条两侧回写死 16px → 恰红 (vii) 一条（诊断逐
  项点名 left / right / 残留三项）、余全绿；恢复后全绿。

tree 实测（Chromium 154，探针 `tests/probe_rescue_
safearea.mjs`，仓内未挂 run_all——与画廊探针同惯例）：

- 方法：CDP 注入运行时 inset。方法名经 tree Chromium
  `/json/protocol` 实查 = `Emulation.
  setSafeAreaInsetsOverride { insets }`（旧名
  setSafeAreaInsets 本 build 不存在、三形态全拒后查协
  议定名）；每跑以 env 探针元素四边 computed 与注入值
  对账，全跑 OK（注入 proven、非纸面）。
- 注入值：竖屏 393×852、top 59 / bottom 34 / 两侧 0；
  横屏 852×393、left 59 / right 59 / bottom 21
  （iPhone 15 Pro 级）。只服 index.html 单文件（救援
  层自包含；模块脚本 404 → 应用永不启动 → 看门狗条
  12s 必出）。

| 组 | 量测 | 改前 | 改后 |
|---|---|---|---|
| 竖屏 面板 pad t/r/b/l | computed | 79/20/54/20 | 79/20/54/20（同） |
| 竖屏 面板卡缘 l/顶/r/b 距 | rect | 20/161/20/136 | 同 |
| 竖屏 救援条 l/r/底距 | rect | 16/16/50 | 同（底 50 = 34+16 ✓） |
| 横屏 面板 pad t/r/b/l | computed | 20/**20**/41/20 | 20/**79**/41/**79** |
| 横屏 面板卡缘 l/顶/r/b 距 | rect | 166/20/166/41 | 同（居中钳宽、卡缘不变） |
| 横屏 救援条 l/r/底距 | rect | **16/16**/37 | **59/59**/37（底 37 = 21+16 ✓） |

注记：首轮探针曾报横屏「末钮距底 −115.6」疑似溢出——
诊断探针复核定案为非缺陷：卡高 353 被 max-height 正
常钳制（clientHeight 351 / scrollHeight 510），末钮
的 rect 位置是卡内滚动内容未滚时的布局位、滚动可达。

## 6. 留账

- 真机格（WebKit 终判）：部署后在 iPhone Safari / PWA
  语境开 ?rescue=1 面板与横屏救援条，目检 + 量测四边
  （Chromium 口径 ≠ WebKit 终判）；用户所见形态（横竖
  屏 / 条或面板）请用户回点后对格。
- 层外同病收口建议（§3）：swupd 条 / toast / 只读横
  幅 / storage-blocked 按同式另线办理，优先级 swupd
  与只读横幅（与救援条同形同位）居前。
- dist 本线未在 tree 全量构建（救援层自包含、单文件
  实测已覆盖本线改面）；组版合并时按惯例 tree 构建 +
  verify 全量复跑。

## 7. 原生面未立项（用户裁定不需要）

存在性事实仅登记：原生救援面为 `MomentRescue.swift`
（RescueView 安全模式页 + WatchdogBar 看门狗浮条）及根
ZStack 挂载点（MomentApp.swift 根分流）；其安全区归类
已在 0.9.68 普查（fix_safearea_census §3）登记为救援页
S 类 / 浮条 P 类、结论正常。本线曾试作 verify_ios
[79] SA79 三条锁（试作时全绿、基线红集不变），范围变
更令到后**整段丢弃**：MomentRescue.swift（含负对照试
改）与 verify_ios.sh 均 git 复原、原生文件零改动零提
交（git status 可证）。原生侧不立项、不落码、不展开。

## 8. 分级结论

- **proven**：救援层两侧写死的源码事实；横屏救援条钻
  挖孔 43px 的改前实测与改后 59 的修复实测；面板四边
  消费的改后实测（横屏 pad 两侧 20→79）；竖屏改前改
  后逐值相同（零回归）；env 注入逐跑对账；面板卡高
  钳制与内部滚动形态。
- **inferred**：无（原拟 inferred 的面板卡缘一项已被
  实测升 proven）。
- **unknown**：用户所见的具体形态与语境；WebKit 真机
  env 取值与合成——§6 真机格待验。

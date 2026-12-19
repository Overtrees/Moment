# iOS 搜索键盘升起后自动收起根治（2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-16
> 结论状态：现行

真机报障（用户 2026-12-16 08:53，1.3.7/185）：首页点搜索，弹出键盘后自动收起，再次点才正常。

## 原意图与消费方

- `activateSearch()`（MomentHomeListRows.swift）：置 `searchFocused=true` + `SearchFocusGate.arm` 有界验证，防系统吞 firstResponder 请求致死点（2026-12-11 偶发弹不出、2026-12-15 久置脱钩两轮根治）。
- `SearchFocusGate`（MomentHomeHeader.swift）：arm 后 0.5s verify——第一响应者实查或 didShow 见证判 ok；未升起判吞焦，辞焦→再置焦重试一次；升起后落下判 userDismiss 不抢键盘；两试皆吞 failed-reset 复原触发钮。
- `searchKeyboardHideSync`：键盘落下 0.4s 宽限后焦点仍 true 且键盘不在位，经 resignSearch 收敛复原触发钮（scrollDismiss/系统收键盘不回写 FocusState 的脱钩收口）。
- 消费方：inline 胶囊（竖屏/iPad 原地展开）、键盘胶囊（横屏/Duo）、字段重挂 onAppear arm、桥 blur/submit 走 resignSearch 单点。

## 定因证据链（代码行号级，基线 282f1831）

1. **第一响应者探针双重恒假**（旧 MomentHomeHeader.swift searchFieldHoldsFocus）：`capture(_:)` 定义在 `final class Probe: NSObject` 上，`sendAction(to:nil)` 沿响应链找实现者，Probe 不在响应链，动作永不送达；即使送达，`found = sender as? UIResponder` 读的是 sender（传入的 probe 本身），不是第一响应者。实查从未生效，verify 只剩 didShow 单源。
2. **verify 单发 0.5s 误杀冷升起**：didShow 在升起动画完成后才发；冷键盘（首升/久置后首升）超 0.5s 时 holds 恒假 + seen 假 → 误判吞焦走 retry，`setFocused(false)` 辞焦杀掉正在升起的键盘 = 用户所见「弹出后自动收起」。attempt2 在落下动画窗内再置焦可被吞；attempt1 的 didShow 若在落下期到达，seen 残留 + visible 假 → 误判 userDismiss，焦点残留、键盘不在。再点时键盘已热，didShow <0.5s，verdict=ok——与「再次点才正常」逐项吻合。
3. **hideSync 放大器**：retry 辞焦的 willHide 排 0.4s 后 resign，旧守卫 `retrying` 只盖辞焦与再置焦间 0.05s 间隙，attempt2 升起窗（约 arm+0.55~1.05s）无防，resign 可在 attempt2 升起中收敛关胶囊。
4. **景覆盖缺口（假绿来源）**：既有搜索景连发 activateSearch（MomentSimKbScenes 12 连发每 0.5s、MomentSimScenes 搜索展开景 10 连发），每发重 arm，自动收起被连发掩盖；无一景单次点按后断言键盘保持。

## 证伪清单

- bgpop `dismissKeyboardForSurface`/`SurfaceKbDismiss`：只挂编辑页 EditorModel 与编辑 UI 七面 onChange，首页搜索面无此路，误伤证伪。
- 桥 blur/submit：走 resignSearch 单点且只在桥动作触发，手指点按路径无桥参与，证伪。
- FocusState 回写/形态分流：展开态由焦点派生单源，旋转迁移重挂 arm 同路；自动收起发生在同形态静止点按，非迁移窗，证伪为主因（重挂 arm 受同一探针恒假影响，修复同覆盖）。
- willHide 陈旧事件：hideSync 确为放大器（见上 3），非首因——无 retry 辞焦则无 willHide 可排。

## 修复机制（整替，不加特调常数）

- 捕获方法挂 `UIResponder` 扩展 `momentCaptureFirstResponder`，self 即第一响应者，`FirstResponderCapture` 盒回读；字段持焦在升起动画前即成立，verify 认 holds 为主判据，didShow 降辅助见证。冷升起不再误判吞焦。
- `verifying` 在途账：arm 起至终局 verdict 止，hideSync 凭此识别内部辞焦窗，旧窄标记 `retrying` 退役零残留。
- attempt2 见证清账：retry 前 `keyboardSeen=false`，attempt2 独立判读，不再误判 userDismiss。
- Diag：verdict=ok 行带 holds/kb/seen 三值，决策链可判读哪路判 ok。

## 断言

- 新锁 F30-29（verify_ios.d/03-g025-g038.sh）：捕获挂 UIResponder 认 self、verifying 在途账、旧 Probe/retrying 零残留、保持景在位；负对照：探针退回 Probe 形/删 verifying 即红。初版 grep -q 计点致 PD73 PRES 88>85 超帽，已改 census 形态回 85/85。
- verify_ios 整档：1245 项 ✓ 含 F30-27/28/29；红 6 项全为产物缺失类（worktree 无 ipa/Assets.car/语言包/SG49-4 无样本），与本改无关，合流构建后复跑。

## 模拟器景

- 新景 `search-hold`（MomentSimKbScenes.openSearchHoldScene）：单次 activateSearch 真入口，升起保持两拍（+2.5s/+4.5s 断言 focused+kb 在位）、辞焦收起一拍、再点保持两拍（+8.0s/+10.0s），共 5 拍 PASS/FAIL 写 audit-md-search-hold.txt；workflow audit 判据 SEARCH-HOLD PASS 5/5。
- Actions run：见回报（严格 27.2，audit=search-hold）。

## 同族排查

天气 key（MomentSettingsWeather focusedField）、链接表单（linkFieldFocused）、标题字段、斜杠/原子面板：均直连 FocusState/ representable 置焦，无 verify 辞焦重试门、无同型探针（grep sendAction/探针引用仅搜索面），无同病机制。此为代码审计结论，范围=置焦验证门同型机制；各面真机手感终判归用户。

## 未验项

真机终判归用户：冷启动/久置后首点搜索键盘升起保持、输入、收起、再点；横屏/Duo 键盘胶囊形态同验。模拟器景绿 ≠ 真机通过。

## 过度适配审计（用户 2026-12-16 08:59 追加）

结论：是，键盘适配已层叠。逐层账（机制 / 引入原因 / 删掉后果 / 可否整删）：

| 层 | 引入原因 | 删掉后果 | 去留 |
|---|---|---|---|
| paintKeyboardWindow 私有类名遍历涂 clear + 120ms 节流 + settle 0.45s 强刷 + scheduleKbRepaint 去抖（MomentStatusBarRoot） | 采样涂色时代机器；采样已退役改透明，涂 clear 仍靠遍历私有类 | 容器/占位恢复系统默认底，圆角外可能再露白/直角（线 B 域，未实测） | 候选整删，须线 B 全关对照定 |
| 根 underlay 满幅页底内容层 | 远程键盘 backdrop 采样认内容层绘制，首页/天气内容区随键盘收缩致白角 | 搜索/天气白角复发（已对照实验定因） | 保留，属「背景满幅延展」基线本体 |
| KBDIAG 窗账 dump | 定位白层归属 | 无功能后果，丢诊断 | 定位收口后可整删 |
| SearchFocusGate verify/retry/failed | 系统吞置焦偶发弹不出（2026-12-11 真机） | 吞焦时死点、无自愈；正常路径无影响（全关对照景证） | 保留但瘦身：探针修真后 holds 主判，didShow 降辅助；retry 只在真吞焦触发 |
| keyboardVisible/Seen 双账 + 后台清账 | willHide 丢失陈旧恒真误判 ok | 通知账冒充成功 | 探针修真后可降为辅助账，删账须先证 holds 单账覆盖重挂/迁移 |
| searchKeyboardHideSync 0.4s 宽限收敛 | 系统收键盘不回写 FocusState 残留展开态 | 若 FocusState 自同步则无后果 | 全关对照景 syshide-sync 采样定去留 |
| dismissKeyboardForSurface 七面收口 | 无文本弹窗被键盘挤压 | 弹窗挤压复发 | 保留，单点非层叠 |
| kbPad 去抖（编辑页） | 键盘避让抖动 | 编辑页避让抖 | 线 B/编辑域审计 |

本次修复层数账：verifying 替换 retrying（净零新增层），探针整替恒假实现，未在旧层上叠守卫。收敛基线候选 = 背景满幅延展（underlay）+ 系统置焦单账（FocusState + 第一响应者实查）；paint 遍历/KBDIAG/hideSync 三层待对照实验定删。

判别实验：`search-hold-raw` 全关对照景——直写 searchFocused 不经 gate arm/verify/retry，升起保持两拍 + 系统辞焦后 0.2s 采样 FocusState 自同步与否（hideSync 宽限 0.4s 未到）+ 直写再置焦保持两拍。与 `search-hold`（门开）同基线对照：两景同过 = 门非正常路径必需、只作吞焦保险；syshide-sync focused=0 = hideSync 可整删，=1 = 该层有存在理由。结果见回报 run 号。

## 系统自适应背景基线与破坏层（用户 2026-12-16 09:02 裁定）

基线：iOS 键盘本体半透明玻璃，backdrop 采样其下应用内容自适应合成——应用只需背景满幅延展到键盘之下，圆角外自然透出页面，不需涂色/裁切/采样机器。

系统基线行为证据：
- 编辑页真机达标（2026-12-15 20:27 用户确认圆角达标）：编辑页背景满幅绘制延展至键盘下，系统采样合成正常——同 App 内达标面证明系统机制本身完好，坏的是未延展面。
- 对照实验（1.3.7 线，严格 27.2）：plain UIKit 蓝底满幅圆角外 = 页底色；首页搜索浅色圆角外纯白 vs 页底 (218,227,240)；underlay 变体圆角外 = 页底。差分只在键盘下有无内容层绘制。
- 官方口径：HIG 要求全屏背景延展至浮层之下；无键盘窗底色公开 API——系统设计即靠内容延展 + 半透明采样，不靠应用涂键盘窗。

破坏层清单（哪层破坏系统采样/半透明合成）：
1. SwiftUI 安全区收缩：首页/天气内容区随键盘升起收缩，键盘下无内容绘制，backdrop 采样落空回落外观白——首要破坏层。
2. T.bgUI 实色 underlay（1.3.7 止血）：补了内容层绘制使采样有物，但实色平涂替代页面渐变/玻璃实际渲染，圆角外与页面质感断层，属补丁层非系统行为。
3. paintKeyboardWindow 私有类名遍历涂 clear + 节流/settle/去抖重涂机器：采样涂色时代残留，透明化容器与系统半透明合成重复干预。
4. 自定义渐变/玻璃背景未满幅延展：背景面本身若只铺安全区，延展缺位同 1。

删层方向（执行归线 B，本线不叠层）：删 paint 遍历机器与实色 underlay，背景（渐变/玻璃实际渲染面）满幅延展至键盘下，回到系统半透明采样合成。逐面预期：编辑页维持达标（已满幅）；首页搜索/天气圆角外透出实际页面背景、与编辑页同机制；图文 sheet/alert 等呈现面同理靠其面延展。验证：删层后三面同景像素对照（圆角外 vs 相邻页面逐值）+ 真机终判，任一面回白即延展未到该面，补延展不补涂色。

模拟器实测补记：run 49688437714（audit=search-hold，修复后代码）hold1（activate 后 1.5s）focused=1 kb=0、hold2 focused=1 kb=1——冷键盘 didShow 迟于升起 >1.5s，远超旧 verify 0.5s 窗，旧机制在此必误判 retry 辞焦（定因时序实证）；修复后焦点未被收起、键盘随后在位。景 hold1 改判「焦点未自动收起」、kb 在位归 hold2。
run 49691665205：search-hold PASS 5/5；search-raw hold2 kb=0（冷升起 >3.5s，景时序已后移复跑）、syshide-sync focused=1——系统辞焦后 0.2s FocusState 未自同步，hideSync 层有存在理由，不删。
run 49694383688（audit=search-hold-raw，严格 27.2）success：SEARCH-RAW PASS 4/4（hold1 focused=1 kb=0、hold2 kb=1、syshide-sync focused=1、rehold1/2 kb=1）。全关对照结论：无 gate 正常路径同样升起保持，gate 只作吞焦保险；hideSync 有存在理由保留；paint/KBDIAG/underlay 去留归线 B 删层对照。

## 横屏/Duo 模拟器验证（用户 2026-12-16 09:59 裁定）

新景 `search-hold-form`（MomentSimKbScenes.openSearchHoldFormScene，sim-only）：竖栏搜索钮真点按（景按 DuoChrome 令牌单源+窗安全区发布钮中心坐标，workflow idb HID tap 两次，非 activateSearch 程序入口）→单次点按升起保持两拍（focused+kb 在位）→输入（query=x）→辞焦收起→再点保持；胶囊贴键盘间距（gapToKb，落定量测）与竖栏位置（钮顶距/中心）同拍断言。形态非 inline 才发靶，inline 超时 FAIL。断言 7 拍：form/rail/hold1/hold2/typed/closed/rehold。锁 F30-30（负对照：删景/退回程序入口/删几何断言即红），verify_ios F30-29/30 ✓、I5 CJK ✓。

设备表证据：Actions 严格 27.2（Xcode 27.2/SDK 27.2，sim-versions.txt 硬断言），simctl 设备表含 iPhone Duo（sim-targets：duo iPhone Duo 6258D2C3、iphone iPhone 18 Pro E9A4AE21），Duo 折叠/展开两态均可达，无替代覆盖。

实测（基线 a98902fc+80a13c29/de3f0a40/a5396d35）：

| 形态 | run | 结果 | 量测 |
|---|---|---|---|
| iPhone 横屏 874x402 phoneLandscapeRail | 49703120897 success | PASS 7/7 | 钮中心 (764,118) top=20 safeR=62；kbTop=178 kbH=224 gapToKb=1（hold2/rehold 同） |
| Duo 折叠 466x678 duoRail scale1.0 | 49700093932 success | PASS 7/7 | 钮中心 (418,286) top=188 safeR=84；kbTop=374 kbH=304 gapToKb=1 |
| Duo 展开 951x669 duoRail scale1.18 | 49700093932 success | PASS 7/7 | 钮中心 (903,301) top=188；kbTop=405 kbH=264 gapToKb=0 |

真点按证据：三形态 idb tap 窗坐标一次命中（tapped1/tapped2 标记），横屏未走旋转映射兜底。输入拍 query=x 焦点保持；收起拍 focused=0 kb=0；再点 rehold 焦点+键盘+间距复达标。

验证图（2026-12-16 03:02 CST 取得，分支 fix/search-kb-autodismiss，Duo 图基线 de3f0a40、横屏图基线 a5396d35）：`~/workspace/your_files/search-form-20261216/` 六张——每形态点前竖栏图（*-rail.png，竖栏钮列不贴顶判读）+落定保持图（*-hold.png，胶囊贴键盘、键盘圆角、输入 x 在位判读）。判读：三形态胶囊底与键盘顶贴合（量测 gap 0~1），键盘顶角圆角外透出页底无白块（模拟器层），竖栏钮列横屏顶距 20、Duo 系统簇下方 188，与令牌账一致。

过程红项（已根治、留账）：run 49698277671 ax-missing——SwiftUI 无障碍元素 KVC 走不到，靶坐标整替令牌单源计算（横屏计算中心 (764,118) 与截图图标像素中心逐值吻合）；run 49700090291 hinge orient 对 iPhone 静默失效（win 恒 402x874），横屏旋转改场景内 requestGeometryUpdate landscapeLeft（sim-only），Duo hinge open 正常。

未验：真机横屏/Duo 首点保持与手感、真机键盘圆角（线 B 域）归用户终判；模拟器 PASS ≠ 真机通过。

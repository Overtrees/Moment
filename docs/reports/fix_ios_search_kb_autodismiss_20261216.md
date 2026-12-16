# iOS 搜索键盘升起后自动收起根治（2026-12-16）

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

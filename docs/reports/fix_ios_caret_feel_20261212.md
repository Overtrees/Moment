# iOS 光标手感六项根治（2026-12-12）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-13
> 结论状态：现行

分支 `fix/ios-caret-feel`，基线 `fix/ios-atom-tap-edit` `fc5fc168`，不合 main。卡块冻结未碰。

## 定因与修复

1. **空段组字 caretRect 展开底探**：展开判据只认模型 `block.text`，组字期模型冻结为空、段长已被 shift 涨过，展开高 36+顶锚下移 7，底探出正常行盒底约 9.6pt 入下行。修复：判据改存储真值——`markedTextRange == nil` 且段区间长为 0，真空段展开不动。
2. **点按进空段不重建**：空段钳制是焦点的函数（`clampE`），重载签名不含焦点，点按后永不重建。修复：签名对空段落成员附焦点命中标记，进/出空段触发重建、钳制重演算。
3. **行末 affinity 零处理**：全仓零命中，软折行边界同 offset 两义无从区分。修复：`handleEditTap` 按触点视觉行设 `selectionAffinity`（片段首且触点在片段顶之上=backward，余 forward），Diag 记 aff。
4. **点按不刷 typingAttributes**：程序化选区不触发回调，旧靠原生竞态。修复：落点+落焦同拍刷——游程面协调器单点 `refreshTypingAttributes(reason:"tap")`，单块面同式派生。
5. **typing 字体双口径**：继承版基准 `baseFont`、基准版 `editFont`，MD 围栏内打字误判 code 标记出 14.08pt+底色。修复：继承版基准改 `RunStyle.editFont` 单源。
6. **followCaret 只向下**：唯一判据行底越胶囊线，上移出顶/钻页眉下永不跟随；负坐标被 `>0` 守卫丢弃留陈旧值；签名只含行底。修复：有符号 delta 双向（顶界=框顶+页眉占位 155+8，双栏框已在页眉下取 +8），`noteCaretRect` 只判有限高，签名拼入行顶，Diag 记 dir/rowTop/targetTop。

## 验证

- `verify_ios_static.sh`：体量锁修正后复跑（见提交账）。
- 模拟器景 `caret-feel`（严格 27.2，idb HID 真点进中段空段）：点按/组字/落字/回车四态记 caretY/caretH/caretBottom/fragBottom/bottomDelta/aff/marked，判据 bottomDelta≤2、回车顶与首字顶差=0。结果见合流 run 账。
- 未验：真机终判（光标下沉消失、点按跟随、换行手感）归用户。

## 横屏首行被标题胶囊盖住（追加）

定因：正文顶距写死 155，横屏宽≥700 chromeScale 1.18、页眉坞底约 16+(72+6+66)×1.18≈186，首行钻胶囊下约 31pt。修复：`DuoChrome.editorTopPad = max(155, chromeTopPad+144×chromeScale+8)` 单点，三形态 padding+浮层偏移+followCaret 顶界同消费；竖屏 159（+4）、Duo 折叠同竖屏、展开/横屏约 194。矩阵加横屏 editor-mix 截图量测首行顶距。静态锁 T17-12 改判 editorTopPad。

## 量测债登记

caret-feel 景 idb 真点进空段后 App 退出，四态数字未取得。二分已排除：签名焦点标记、点按刷 typing、followCaret 上行支（逐一禁用仍退）。剩余嫌疑：affinity 设置、caretRect 判据、noteCaretRect 负坐标、editorTopPad、typing 字体单源，或量测景自身（空段真点在基线是否同退未验）。按裁定隔离量测景不作合流门，产品修复先合流出包，真机终判与四态量测记债。

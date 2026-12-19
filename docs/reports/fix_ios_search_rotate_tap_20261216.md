# fix_search_rotate_tap — 搜索旋转后点按失效根治 + 展开同拍调优（2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-17
> 结论状态：现行

## 症状与真机断点

验证包 1.3.7/187 真机（日志 `2026-12-16_22-24.log`）：竖屏点搜索正常 → 横屏点搜索正常 →
回竖屏连点十余次无反应。日志断点：22:22:49 起每次 `APP search capsule tap form=inline`
+ `APP search focus arm kbVisible=1` 到达，**再无 capsule open 行**，verdict 反复 retry
reason=noKeyboard。open 行由 `.onChange(of: searchFocused)` false→true 迁移打——触发钮
恒在位（tap 行持续到达）且无 open ⇒ `searchFocused = true` 写入未落定。

## 根因（一句话）

搜索焦点用 Bool 单绑定跨两棵互斥分支字段（inline 字段 / 键盘胶囊字段），旋转切形态后
焦点引擎仍认已卸载的旧字段身份，新面写 true 被同步回写 false（arm→open 断裂）；
kbVisible=1 陈旧（旋转窗 willHide 丢失、形态切换无人清账）为伴随账面脱钩，非断点
主因（22:22:35 横屏 arm kbVisible=1 仍正常 open 实证）。

## 复现证据（27.2 模拟器，修复前 run 49830657650）

新景 `search-rotate`（真点按三段：竖点→提交收起→旋横→横点→提交收起→旋回竖→竖点）：
holdP1 PASS、holdL1 PASS、**hold3 FAIL tap-dead**；probeP2 每 0.1s 采样 focused 全程 0
（tap 于 t≈2.2 落入窗内、其后仍 0）⇒ 置焦写被同步拒绝/回写，与真机断点同型。
帧账基线（修复前）：framesP1 frames=135 maxMs=16 over25=0——模拟器展开无掉帧，
真机顿挫主因不在模拟器可复现的布局成本。

## 顿挫定因（代码层）

1. 胶囊宽动画写死 0.2s easeInOut、键盘升起约 0.25s 系统曲线——两段错拍；
2. 触发钮 `if !focused` 条件移除与宽动画同事务结构 diff——展开首帧顿挫，
   且是焦点写被移除面吞没的风险面；
3. 展开期逐帧玻璃重绘/List 安全区重排在模拟器帧账无超帧（maxMs=16），
   真机玻璃 backdrop 成本模拟器不复现——调优以同拍+去结构切换为主，
   手感终判归真机。

## 修复（机制级）

- 焦点身份枚举化：`SearchFieldID { inline, capsule }`，`@FocusState searchFocus`
  按 case 定向当前形态活字段；写入口收敛 `setSearchFocus` 单点（true 定向当前
  case、false 辞焦）；`searchFocused` Bool 派生保留既有消费口径（开合派生/
  桥回读/景断言）；新面字段 onAppear 按 case 认领焦点意图并 arm。
- 形态切换清键盘通知账：`SearchFocusGate.resetKeyboardAccount()`，
  DuoChrome 形态变化点调用——kbVisible/seen 跨形态陈旧源根除，
  键盘真在位由 didShow 重记、verify 另有第一响应者实查兜底。
- 触发钮恒在层级：透明度/命中切换替代条件移除（与竖栏钮同式），
  过渡只剩宽与透明度两条连续量。
- 展开动画与键盘同拍：`KeyboardAnimBox` 认 willShow/willHide
  animationDuration 驱动 inline 展开与键盘胶囊高动画（写死 0.2s 退役）。

行为等价：三形态终态宽（inline 140×scale / 胶囊 maxWidth 560 高 52×scale）、
聚焦、回车/清除/滚动收起语义不变；search-hold/search-hold-portrait/
search-hold-form 三景全过。

## 门禁（分层）

- 静态：verify_ios_static ALL PASS（F30-1/F30-2/F30-10 改判认枚举机制、
  新增 F30-34 锁 case 定向/认领/形态清账/同拍、F30-30..33 锁旋转景；
  旧 Bool 绑定/写死 0.2s 零残留负对照）。
- 模拟器景（CI run 49846895887 success，27.2）：SEARCH-ROTATE 9/9
  （含 framesGate over25=0 maxMs=16）、SEARCH-PORTRAIT 7/7、
  SEARCH-FORM 7/7、SEARCH-HOLD 5/5。
- 编译：CI sim 全量构建 success（改动 Swift 文件全量真编译）。
- 帧账（修复后）：framesP1 maxMs=16 over25=0；framesP2 宽序列
  0→21→77→127→140 落定（窗内含旋转落定帧 maxMs=228，非展开段）。
  帧门锁入景：framesGate（over25==0 && maxMs<=34）。
- 同景图：`~/workspace/your_files/search-rotate-20261216/`
  before-p2-dead.png（回竖点后无键盘）/ after-p2-expanded.png
  （回竖点后键盘升起）+ before/after scene 账。

## 真机终判点（188，用户）

1. 同序列三段：竖点弹键盘 → 横点弹键盘 → 回竖首点弹键盘（日志对账：
   回竖首点 `capsule open` 行 + verdict=ok，arm kbVisible 应为 0）；
2. 竖屏展开手感：胶囊变宽与键盘升起同拍、无两段顿挫；
3. 横屏胶囊升起手感同查。

## 分支

`fix/ios-search-rotate-tap`（基于 merge/1.3.7-187 0d37975a），
推远端未合 main、未出包，主线统一合流进 188。

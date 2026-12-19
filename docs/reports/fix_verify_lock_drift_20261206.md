# verify 锁漂移四项根治（fix_verify_lock_drift_20261206）

> 状态：证据层历史记录（修复账）· 适用端 iOS · 最近核对 2026-12-06
> 结论状态：历史证据

## 一、缘起

出包门 `smoke_ios.sh --full` 跑全量 verify 时报 5 项红。逐条读断言体与源码定因：**4 项是 0.9.123–0.125 期间源码/工具已变、断言锁值未同步**，1 项是本机缺仓外文件。前四项均为存量红（本次注释归位提交未触及任何 Swift 源），与 0.9.126 出包无关，但按 R52（读代码找问题、不等测试报错）同批根治。

## 二、逐项

| # | 断言 | 红相 | 定因 | 修法 |
|---|---|---|---|---|
| 1 | T17-12 正文顶 155 落点 | `? 155 : 0` 计数 3 ≠ 锁值 2 | 该字面在 `MomentEditorMenus.swift` 的说明注释里也出现一次，裸 `grep -c` 把注释算进偏移计数 | 计数前剥注释行（`grep -v '^[[:space:]]*//'`）；锁意图（代码层两处偏移）不变 |
| 2 | SG49-1 macho-entitle 工具面 | 恒红 | 工具重构后断言字面过时：`find_linkedit` 已改名 `_linkedit_fields`；`validate(path, info_path)` 已变为带类型注解的 `def validate(path`，embed 收尾调用是 `validate(bin_path, info_path)` | 断言按当前实现改锁，四个字面逐一对齐 |
| 3 | DT46-7 根宿主链喂点 | `MdBlockView` ScaledMetric 3 ≠ 2；MDVIEWS 总量 7 ≠ 6 | 0.9.123 件 1（渲染态待办勾选与真型 todo 同口径）给 `MdBlockView` 增 `f22`（title2 基准 22、封顶 30），锁未随 | `want_sm["MdBlockView"]` 2→3、`want_tot[10]` 6→7；逐名守恒口径不变 |
| 4 | SA78-3 ignoresSafeArea 点位 | 键盘免疫 3 ≠ 锁值 1 | 0.9.125 附件条退役、悬浮条恢复后，键盘免疫为三处：内容层（`MomentEditorView`，0.9.48 治 S3）、斜杠面板层（`MomentEditorMenus` 的 slashPanel，position 定位浮层）、悬浮条层（Menus mdBarLayer，底 padding 走 kbHeight） | 锁值 1→3；锁意图（每个键盘下的浮层各自免疫、不允许整页根 ZStack 忽略）不变 |

四处改判均在断言旁留沿革注（日期 + 定因 + 锁值变化），沿本仓"断言随变更同行条"的 R51 口径。

## 三、环境项（不修，登记）

`[46] ipa 内缺 weather-keys.json`：该文件按 WORKFLOW §2.5 属仓外注入（构建机 `/data/home/ios-native/weather-keys.json`），本机无此文件，故包内无 key、天气链按无 key 口径静默。构建机出包时此项为绿。**不以空值伪造 key 转绿**——空 key 会让 App 以为有凭据而发起必然失败的请求，比无 key 静默更差。

## 四、结果

修后全量 verify：**979 项 ✓ / 1 项 ✗**（仅上述环境项），无新增红、无断言被删。改动仅 4 个断言行（`verify_ios.d/02` / `04` / `06` 三文件），未动任何产品源码，产物不受影响。

# harness 异构迁移（2026-12-08，feat/harness，基线 main 84a9c96）

> 状态：证据层历史记录（落码账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：现行

未迁 41 支中迁 40 支、保留 1 支，净删 112 行（+230/−342，含 harness 形态扩展）。

## 机制
`tests/lib/harness.mjs` makeChecker(format) 收编存量 ok 形态变体，输出逐字一致：
fail（缺省）/ eq（= val）/ plain / dash（— detail）/ okfail（  ok/  FAIL）/
check（  ✓/  ✗）/ music（✗ FAIL 前缀）；pass/total/asserts 同步计数，
bump() 供 safearea 合并段手动 failures 计数。zipStore/crc32 副本 6 支一并删。
断言判据零改、收尾文案与退出码原样保留。卡块冻结零触碰。

## 保留登记
- tests/boot_probe.mjs：无 ok 断言面，JSON 诊断输出工具（watchdog+FATAL 退出），
  无可迁计数面，保留原样。

## 单跑验证（归档 d4d6ca21f7 自服务，逐支串行）
40 支中 26 支绿。未绿 13 支 + 跳过 1 支，均非迁移引入：
- 断言红（迁移前同红已抽验 menu_attach/img_reserve 原版同败）：delete_undo(1)、
  dualwatch(5)、export_fail_diag(3)、img_reserve(timeout)、lightbox_page(2)、
  menu_attach(1)、page_transitions(3)、root_dim(2)、splash_replica(2)、
  smoke-rustweb-tails(1，rc=0)
- 环境面：music_cover 外网封面超时、splash_swupdate 依赖主仓路径 git show、
  splash_anim_webkit 帧率比值（ratio=1.0217，WebKit 已可启动、非 exit127）
- 跳过：probe_safearea 须 stage-root before/after 夹具参数，本批无夹具未跑
  （语法检过，bump 计数与原 failures += 1 等价）

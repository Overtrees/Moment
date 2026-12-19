# 1.2.0 出包账（2026-12-14）

> 状态：证据层历史记录（release 报告）· 适用端 iOS · 最近核对 2026-12-14
> 结论状态：历史证据

用户定版 1.2.0（build 179）。七支统一合并入 main（光标对齐/回车、混排物化+扩大根治、登记项 I1-I5、权限 intro 删除、备份弹窗玻璃、两复现景）。

整档验证：Actions audit 12 景 run 49215732306 success 严格 27.2（caret-align 量测、enter-caret 两次 split PASS、mix-head-bold 24 例全 PASS 含标记 9 例转 PASS 与 headskel 物化全序、existing-mix、first-line-quote、slashseq、atom-tap-real 9/9、sel-pingpong settled、settings-permissions、settings-backup、audit-md-mix、atom-all）；首轮 run 49213469921 红 headskel 期望过期（物化升格骨架行），场景精确断言全序后重跑全绿。Web CI 49215733153 success；核心模拟器与静态全绿。Web 已部署戳 f92452334e，verify_live 29+6 复跑全绿。

出包：本机交叉编译 build-app2.sh EXIT 0，FFI CHECKSUM PARITY OK（100 项），BridgeScenario 87，包内 1.2.0/179，Moment-1.2.0.ipa 15,062,023 B，sha256 前 16 8b3a939412a379b7。Release v1.2.0 附包 digest 逐字一致。

# boot_ok 残留短路审计（2026-12-08）

> 状态：证据层历史记录（落码账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

背景：dualwatch 落定信号被 localStorage 跨启残留
`moment_boot_ok`/旧 Diag 行短路（已修 f80f9ee，锁本启
total 递增）。本批全仓 grep 同类落定信号逐支审计。

## 审计表

| 支 | 信号 | 跨启短路 | 处置 |
|---|---|---|---|
| boot_probe | boot_ok 任一存在判启动 | **是**：同页多启（swcheck/update-sim/warm）二三启 bootMs 假零 | 导航前快照，只认本启新值或开屏消失+#main 子节点 |
| probe_weather ③ | Diag 失败行 any | **是**：①无缓存启同名失败行残留假绿 | 改计数递增（② cache hit 同法统一） |
| probe_rescue A | boot_ok 任一存在 | 否（fresh profile），但口径脆弱 | 加本启新鲜度锁 t≥t0-1000 |
| probe_delete_undo ③ | holds 行 any（重载后） | 理论否（首启 holds 0），脆弱 | 改计数递增 |
| probe_state_resilience | boot_ok t≥bootStart-1000；waitDiag persisted | 否：新鲜度锁已在；每 boot 新 profile，种子 Diag 不含目标行 | 登记安全（WebKit 支 exit127 环境红） |
| probe_sw_update | diagHas SWUPD 行 | 否：fresh profile，行只由本轮暂存事件产生，pending ver 已核 | 登记安全（boot_ok 仅注释） |
| probe_click_dead / load_stock / pin_guide | Diag 分段 | 否：off 偏移/末个 APP start 切段 | 登记安全 |
| probe_bridge_kill / dualwrite_drift | slice(off) | 否 | 登记安全 |
| probe_char_kill_restore | diagSaveCount 递增 | 否：已是计数锁 | 登记安全 |
| probe_empty_states / recycle_bin / storage_mode | diagHas 各阶段异名行 | 否：同 profile 内目标行首现即本阶段产生，无同名先行 | 登记安全 |
| probe_splash_replica | SPLASH phase end any | 否：每 scheme 新 context 单启 | 登记安全 |
| probe_seed_placeholder | moment_pack_<code> 存在 | 否：设 lang 后首载才落包 | 登记安全 |
| smoke-rustweb-highlight | inline paint queued any | 否：单启 | 登记安全 |

## 验证（归档 d4d6ca21f7 服务）

- probe_rescue：ALL PASS 42✓
- boot_probe swcheck：boot2 2004ms / boot3 1883ms
  （真实落定，非残留假零；boot1 82.6s 为本机负载）
- probe_weather：③计数锁绿；② cache hit 红——原版
  同红（归档无天气 key），非本次引入
- probe_delete_undo：holds 计数锁绿；③行隐藏红——
  原版同红，非本次引入
- probe_state_resilience：WebKit exit127 环境红登记

卡块冻结零触碰。未合 main、未部署。

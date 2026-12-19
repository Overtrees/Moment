# Web 部署（2026-12-08）：重构全波次合流上线

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：历史证据

重构全部波次合入 `main` 并部署上线。生产戳
**`2a2c930a62`**（前戳 `524bf362d9` 合流首部署、
`b2f873ae86` C2+PDF），deployment `99b8d45d`，
部署树 HEAD `135b2fa`。

## 1. 合流账

- 波次 2 后续：L1 14 红修复+横幅形态（`dbe87c5`）、
  行为锁 W-a（`134f95a`）、C2 保存世代（`ef7fb89`）、
  PDF 全链路（`6a642fc`）、存量 4 红根治（`a5101ca`）、
  W-c 集成面、W1 编辑会话、I1 iOS 会话、Phase 2
  瘦身、Phase 3 文本下沉、W-b 数据面、Phase 4 消融、
  文档审计、deploy 6 红修复（`135b2fa`）。
- 复用率 11.2%（Phase 0 基线）→ 13.51%；FFI 33→56；
  cargo 462 通过；deploy 档 25→30 支，known-red 清零。

## 2. 验证账

- verify_live 整档：index 逐字节全等、sw 戳一致、
  文件 25 全等、双 key 核值一致，**L1 deploy 30/30
  PASS、零登记红，末行 LIVE == ARCHIVE 2a2c930a62**。
- CI `0668a56` success；`135b2fa` CI 待核。
- 横幅形态、iOS 出包与真机体感归用户/tree 终判，
  未记真机通过。

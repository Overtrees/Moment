# Web 多标签锁定误报（2026-12-11，线 O）

状态：证据 · 已修复待合入部署；真机 fir 浏览器终判未报。
> 结论状态：已被 docs/reports/fix_web_tab_lock_occupied2_20261211.md 取代

## 症状与核实

用户真机 fir 浏览器正常模式只开一个标签，打开显示
「已在另一标签页打开」，点重试依旧。用户记得可只读
机制——属实：B-5 续项只读打开（2026-12-03 裁定，
2026-12-09 数据面改持有标签 SQLite 真值快照），但
出口钮被 120s 长等待阈值挡住，阈值前只有重试钮。

现行机制三面不对账：
1. 占用判定只认 SAHPool install 的 handle 步，错误名
   不入判据——引擎不支持同步句柄等非锁冲突失败同判
   占用、无限等待。真锁冲突名：Chromium/Firefox
   NoModificationAllowedError、WebKit InvalidStateError
   （probe_storage_mode S4 实证）。
2. tab_lock claim 结果不与占用对账：本标签已持 Web
   Lock（无现行版本持有者）却 SAH 占用时，无探活、
   无假占用判读，Diag 只有 occupied 行。
3. 只读/导出出口 120s 后才呈现。

## 修复

- storage-worker `install_status(step, err_name)` 纯函
  数单源：occupied 只认 handle 步+锁冲突名双条件，
  其余判 unavailable 走既有重探+会话 IDB 降级横幅。
- 占用页只读打开/导出钮占用即呈现，120s 阈值机制
  整删（occupied_long_wait/gen/计时 effect 零残留）。
- wait_ready 矛盾探活：claim Held 且占用达 3 轮，
  3s 快照探活一次——有应答=旧版持有者真在位，自动
  进只读（横幅明示+接管看守）；无应答=假占用嫌疑
  （残留句柄/引擎拒绝）记 Diag，保留占用页即时出
  口，不以旧 IDB 镜像冒充真值、不写降级标记（防再
  迁移 replace 覆盖 SQLite 真值）。

## 验证

- 单测：install_status 双引擎锁名/非锁名负对照；
  occupied_contradiction_probe 判据边界负对照。
- probe_occupied_readonly 改判：只读钮占用即在场。
- verify_rustweb §61 锚改判即时出口、worker 分类锚
  改判 install_status。

未验：合入部署后真机 fir 单标签冷启/只读进入终判；
若 fir 为 handle 步锁冲突名且无持有者应答，Diag
contradiction probe 行可判读残留形态。

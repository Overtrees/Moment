# Web verify_live 两红根治（2026-12-12）

状态：证据 · 待合入；生产戳 84ba080d52 整档 33/35 两红单跑确定性复现后定因修复，未部署、真机终判未报。
> 结论状态：历史证据

## ① probe_storage_mode S1/S2（产品缺陷，SW 导航回退过宽）

复现：归档戳单跑 10 FAILURES（S1 无定案行/strike/横幅/marker、S2 recovered 缺失 marker 未清，S0/S3/S4 绿）。
定因 proven：冷启压 3s（1d447898）导航缓存优先对**任意路径**导航回退 index。S1 健康启动装好 SW 后，探针暂存页 `/__stage.html` 导航被 SW 供 index（URL 停在暂存路径、应用照常以 sqlite 加载 memos=5），OPFS 失败面注入脚本永不执行，session 降级定案自然缺席；S3 新鲜 profile 无 SW 受控故绿。S2 marker/横幅为 clearBlock 误删池目录后重载的次生定案，非粘滞面本身。与 fir 池恢复合并、冷启延初始化无关（Diag 决策链：plant 后 load source=sqlite、preinit hit、无 strike 行）。
修复：`sw.js` index 回退限定应用入口导航（scope 根 / index.html，query 不计）；非入口导航网络优先竞速、只认精确缓存命中。入口冷启缓存优先语义不变。verify_rustweb §106 静态锁（入口判定在位、任意路径回 index 旧形态零残留）。
验证：归档 dist 换补丁 sw.js 单跑 storage_mode **ALL PASS**（S1 定案 attempts=4、横幅、marker，S2 recovered+marker 清，S3/S4 同绿）。

## ② probe_bridge_kill K5（探针量法漂移，折叠分组首点展开）

复现：归档戳单跑 K3/K4 绿，K5 点 YQR 篇后 editor-body 30s 未现。
定因 proven：fir 种子整集落盘后「今天」组 >2 篇折叠，YQR 篇为组首卡（卡面含「展开 5 条」），首点只展开分组不开编辑器（实测 expanders 消失、editor 不现），二点才开且正文 YQRZ 在场——存储真值无恙，产品展开语义不变。另 reload 后样本首绘期定位不稳（target count=0、splash 在场）。
修复：探针 K5 先等开屏退场、有折叠展开条先点开、scrollIntoView 后再点目标篇（锁展开语义，不放宽超时）。
验证：单跑 bridge_kill **ALL PASS**（K5 回读 YQRZ）。

## 相关面回归

- probe_web_boot_budget 同 dist：①–⑤⑥数据/地板绿；⑥A/⑦B 4x 限速中位 7832/3719ms 红——与斜杠线探针并行、load≈3 的争用口径（dwell lag 6311ms），入口导航路径未改，待低负载复跑对账，不记达标。
- 整档 verify_live 与生产域验证归合流部署后统一跑。

# 归档主题：bridge（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 7 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **桥 M3c 落码报告（运维打通：运维命令 + 三景 + 救援两件）**（2026-12-02，原 feat_bridge_m3c.md）：日期：2026-11-29。分支 feat/bridge-m3c（worktree ~/workspace/Moment-m3c，基线本地 main d4447e7 = 0.9.72 合并树）。 只落码 + 本机构建期自检；不出包、不推送，成果随下一批出包 （tree 冒烟 + 中继重部署 + 装机桥验收）。
- **MCP 桥 M1 落码报告（连通 + 只读）**（2026-12-02，原 impl_bridge_m1.md）：日期：2026-11-27。依据：plan_app_mcp_bridge.md（M1 范围钉子优先于 方案全集）。状态：落码完成、未提交、未在 tree 构建（0.9.49 冒烟 占用 tree，构建由主线在本批落版时统一跑）。本机自检：新增 Swift 六 文件 swift-frontend -parse 全过；verify_ios.sh 本机跑 [16] 组七项全 绿、[9] 源侧全绿；全量 verify 仅剩两条「本机无构建产物」…
- **MCP 桥 M2 落码报告（语义读写 + 运维动作）**（2026-12-02，原 impl_bridge_m2.md）：新增 11 件，三方清单（App BridgeProto.toolNames / 中继 worker.js TOOLS / 连接器 ALLOWED_TOOLS）已逐名对账一致（脚本比对 app-only 与 relay-only 均为空集）。新 manifestHash = 05bff500af70116f970f42687eb9454a99dd74ee887edc83fb8708e58c4a7035（sha256("2025-06-1…
- **桥 M3a 落码报告：场景与指标四件工具（清单 31→35）**（2026-12-02，原 impl_bridge_m3a.md）：依据：plan_bridge_m3.md（§3 门归属、§4 场景引擎与 journal、§5 场景目录与红线）+ plan_selftest_coverage.md §5（矩阵裁定 metrics_create_settle 随 M3a 补出）。落码门：组版提交 HEAD 6ce6cd8 落定后开工；多批同树在途，动工前 git diff 全量快照、逐 hunk 避让，完工复验他人 hunk 完好（见 §6）。App 侧未提交、未 b…
- **桥 M3b 写景四景落码注册（impl）**（2026-12-02，原 impl_bridge_m3b_scenarios.md）：
- **Moment iOS「App 内 MCP 桥」完整方案**（2026-12-02，原 plan_app_mcp_bridge.md）：纪律：以上证据能定位启动步与动作序列，但不能替代 .ips 的符号化堆栈；方案不承诺桥能给出崩溃堆栈，定因等级按 §8 标注。；处置：本节只写 2026-11-27 调研时源码已存在的事实；凡「建议新增」均在后续章节明示，不把规划写成现状。
- **桥 M3（场景库）实施方案**（2026-12-02，原 plan_bridge_m3.md）：1. 执行位置裁定：场景库内置于 App（编译期场景注册表 + App 内引擎 + 本地 run 日志），scenarios_run 异步作业模型沿用原方案 §3.3。连接器侧 只保留 runbook 级编排（OPS 源头发布、safe_mode_drill 的安全模式外腿）， 中继侧不放任何场景逻辑。裁定理由见 §3——决定性一条：**写场景的夹具 必须在 App 内建（正文不出设备），连接器/中继编排绕不开被冻结的；处置：只读/控制…

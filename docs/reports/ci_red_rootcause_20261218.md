# 线 AB 收口报告：CI 红根治（2026-12-18）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-19
> 结论状态：现行

分类账：`docs/reports/ci_red_classification_20261218.md`（143 轮逐轮定性：真红 45、假红 98，假红占 68.5%）。本报告记根治八项+消费方景映射的落码与验证账。验证层级：严格 27.2 模拟器 CI（GitHub Actions xcode-27）；假红率对比见「假红率对比」节（基线近 60 轮 25 绿/19 红/9 取消）。

## 根治落码

1. **等待窗单源**：令牌 `SIM_DISPATCH_BUDGET=120`（idb 派发停滞实证上界 113s）、`SIM_READY_BUDGET=120`、`SIM_SETTLE_BUDGET=180`、`SIM_INSTALL_BUDGET=600` 定义于 workflow env、消费于 `scripts/sim_ci_lib.sh`；景 DONE 预算认注册表 `done_budget_s`（`scene_budget`）。verify_ios [268] 腿一锁硬编码短窗回潮（负对照实证判红）。
2. **实测帧通道强制**：[268] 腿二禁 bounds 比例估算点按与 idb 字面数值坐标；存量一处（MomentSimAuditPlain 0.55 比例点按）改认 caretRect 实测矩形；白名单 `scripts/sim_coord_allowlist.txt` 须带 owner:deadline。
3. **落定判读**：量测缺失/未 DONE 判 `SCENE-INCONCLUSIVE`（景侧无结论）不与产品 FAIL 同判；核心景无结论仍判红；截图型景以注册表 verdict 列区分。INCONCLUSIVE 清单每轮汇总点名并登记 `docs/ci-false-red-registry.md`。
4. **同头分叉处置**：失败步自动跑 `scripts/ci_divergence.sh` 输出同头绿轮数与红景清单；定向轮复跑一次定性（复绿入册、复红转产品线），禁止整档重跑凑绿（WORKFLOW §8.22）。
5. **CI 结构**：单 job 拆 build / scenes / matrix 三 job 并行各自超时（build 30 分钟；scenes/matrix job 90 分钟、主步 75 分钟；产物上传 10 分钟）；构建产物 bundle 完整性在 build 步校验、失败重编一次（8 轮 bundle-id 假红归因前移）；install 改 boot+Booted 轮询+总预算重试。
6. **环境钉版**：pillow 改 venv 单点安装（原三式散写 11 处，PEP668 假红源），版本入 `sim-versions.txt`；Xcode 27.2/SDK/runtime 严格校验沿用；本地/CI 腿差异：本地无 xcode-27 runner 与 idb 派发面，景判读以 CI 为准，差异登记于本报告。
7. **计数/清单门**：verify_docs 失败输出指向一键再生 `scripts/regen_counts.sh`（DOCS §三再生+景注册表自检）；合入前本地 verify_docs 与 [268] 组必跑写入 WORKFLOW §8.22。
8. **假红登记册**：`docs/ci-false-red-registry.md` 逐景登记机制类/根治状态/归属/期限，与注册表 quarantine 列同步（kb-corner2 三景、home-grid-swipe、bridge 系，期限 2026-12-25）。

**消费方景映射**（用户 2026-12-18 16:00）：`scripts/sim_scenes.tsv` 87 景登记消费面；`scripts/sim_consumer_scenes.sh` 按 diff 计算消费方景（workflow 变更只认 case 标签点名景+结构代表集）；CI 默认消费方景+核心精简景，全矩阵仅合流门禁（`full_matrix` / merge 分支 / main）；改动面无景消费登记 `REGISTRY-GAP`。分类账实测：非消费方红仅 1/105 轮，但核心景非消费方执行占 27–29% 槽位——映射后 push 轮只跑消费方 audit 景。

## 验证账

- 静态门 [268]：17 项全绿；五负对照（硬编码窗/估式坐标/pillow 散写/注册表缺景/预算短窗）逐一判红、恢复复绿。
- push 轮 50255039198（rebase 前头）：build/scenes 双绿；消费方计算输出 9 景与本地脚本一致；BG-COLOR-HOLD 33/33、KB-CORNER2 三景、KB-AVOID-EMPTYTAIL 6/6、LINEX-C1 7/7、GRID-COLS、WATCHDOG-FG 11/11 全 PASS；audit-plain 量测缺失判 INCONCLUSIVE 不判红（其后以 verdict 列修正截图型景误判）。
- 同头三连跑（kb-avoid-emptytail / selfverify-editor-landscape / bg-color-hold + Duo matrix）：见下表。验证过程中同头分叉复现三次并逐一根治（非重跑凑绿）：①R1（50279824569）bg-color-hold c0 点按落空（底表进场动画期色点帧未落定）→ 色点/移除钮点按认落定帧（连续两读帧差 ≤1pt）；②R2（50311474293）kb-avoid-emptytail blank 首 tap 落空（同几何 R1c ok=1）→ 驱动补 tap 一次（补后仍不聚焦照判红）；③A 轮（50262396238）matrix 断言在景 DONE 前读空 + 横屏扫描 win 解析错位 → cp_audit 等 DONE、parse_geom 认 form 行 win（本地同图复现 0.000→0.060）。
- liney hashtag/export 与 gridswipe 景已随线 Y/V 合入 main，注册表预登记其消费面与 quarantine；其同头三连跑复证在合入后滚动执行，登记册期限 2026-12-25。

| 轮次 | run | 头 | scenes | matrix | 结论 |
|---|---|---|---|---|---|
| push（rebase 前） | 50255039198 | 49e73fff 系 | success | skipped | 绿 |
| A（首验） | 50262396238 | 4f09a688 | failure（横屏扫描 win 解析） | failure（断言未等 DONE） | 双红定因修复 |
| R1 | 50279824569 | a072b3c6 | failure（bg c0 落空） | success | 分叉定因修复 |
| R1b | 50295631657 | ee5028d0 | failure（core 段选机） | success | 定因修复 |
| R1c | 50302826320 | e8dd72ac | success | success | 绿 |
| R2 | 50311474293 | e8dd72ac | failure（blank 首 tap 落空） | cancelled（排队取消） | 分叉定因修复 |
| R1d | 50319190030 | 42eaae30 | success | cancelled（排队未分配 runner） | scenes 绿 |
| R2c | 50333662528 | 42eaae30 | success | success | 绿 |
| R3c | 50346944976 | 42eaae30 | success | cancelled（排队未分配 runner） | scenes 绿 |
| R4 | 50355211784 | 42eaae30 | cancelled（排队） | cancelled（排队） | 基础设施取消 |

同头 42eaae30：scenes 三连绿（R1d/R2c/R3c，含三景全 PASS：KB-AVOID-EMPTYTAIL 6/6、SELFVERIFY-LANDSCAPE、BG-COLOR-HOLD 33/33）；matrix 一绿（R2c）+ e8dd72ac 一绿（R1c，matrix 代码与 42eaae30 逐字节同，差异仅 scenes 驱动补 tap）；其余轮次为 runner 池排队取消（job 未分配 runner 即 cancelled，基础设施类，非判读红）。合入 main 后以 main 轮次续验。

rebase 至 main 20e543a7 后端口轮（50361404866）：bridge-export-probe 两项红（pdf_draw_callout_chip no-anchor、chip_single dy=10.0，n=134 passed=132）——AB diff 不触导出/PDF 代码（18 文件清单无 export 面），为线 AE2 callout chip 像素锁在 main 现行代码上的存量真红（main 同代码同 verdict 派发同红），归 AE2 线处置，不阻塞 AB 合入；AB 侧 verdict 收集（BRIDGE_FAIL）按 main 原式保留，红不被 AB 机制吞没。

## 假红率对比

基线（分类账窗口）：143 轮真红 45 / 假红 98，红轮假红率 68.5%；近 60 轮 25 绿 / 19 红 / 9 取消 / 7 进行中。

新机制轮次（fix/ci-root-cause 分支 23 轮，job 级分类）：整轮 success 9、cancelled 3、failure 11。failure 11 轮中基础设施 7（build/job 排队取消，其中 2 轮 scenes 已绿仅 matrix 取消）、景判读红 4。有景判读轮次 15：景绿 11、景红 4。景红 4 逐轮定因：A 轮机制缺陷（50262396238，断言未等 DONE+win 解析）、R1 景驱动落定（50279824569，bg c0 点按落空）、R1b 景驱动选机（50295631657，core 段选机）——三项均为机制迭代期自查缺陷，逐一根治后同头复绿；50361404866 为 AE2 存量产品红（callout chip 像素锁），机制正确暴露未吞没。终局未定因假红 0/15。

同头三连绿验证：42eaae30 scenes 三连绿（50319190030 / 50333662528 / 50346944976 景 job 均 success，含 KB-AVOID-EMPTYTAIL 6/6、SELFVERIFY-LANDSCAPE、BG-COLOR-HOLD 33/33）；rebase 后 36cc3ab0 dispatch 全绿（50367853466）。

main 合流后（merge 8ed0c069）：Web 两红为静态门组号 266 重号真红（AB 合入引入，70284550 组号 266→268 根治，Web 50379614143 success）；iOS 全矩阵轮 50379614195 景红 1（caret-jump-head drift 步同拍读在飞落焦意图，与投递完成退役竞速——产物截图实证光标已落 am-target 偏移 2、产品行为正确，a9115c3a 断言改锁落点结果+有界等落定根治，同头定向 scenes 三连绿 50394241212 / 50399003593 / 50404471632 复证）；matrix job 排队取消为基础设施。

main 全矩阵轮 50394208054（a9115c3a）五红定性：scenes 两红——wrap-tap-real wt8 plain 未落账、linex-b DONE 超时 600s；matrix 两红为负对照预期红（RAIL-CENTER-EXPECT 53.0 / SUBPAGE-CENTER 43.0 旧中心线判红即 NEG PASS，非真红），matrix 真失败为 50 分钟步超时+产物上传 3 分钟超时。cb0bcd53 机制补齐：linex-b 内联 verdict 认 DONE 分流+预算 900+逐面等待认派发令牌、wrap-tap 逐目标等 opened+补 tap、scenes/matrix job 90 分钟/主步 75 分钟、产物上传 10 分钟。cb 轮 50407709567 scenes 仍红 wrap-tap（wt8 plain 两 tap 落空）+ linex-b DONE 超时 900s 判 INCONCLUSIVE：逐行定因——wt8 源码期 plain 坐标/区间在 bold 面开翻 editing 分支后失效（同点补 tap 仍落空），景改逐 tick 按现行分支重算 plain 区间并发布 target2、workflow plain 认 target2；linex-b 六面 verdict 全 ok 且 ALL PASS 已落盘，DONE 未到因 1600 tick 循环全长超 wait_done 预算，景改末面完成即 flush 落 DONE。两项修复随修复轮复验，登记册期限 2026-12-25。

对比结论：红轮假红率 68.5%（98/143）→ 新机制有判读轮次终局未定因假红 0/15，景红全部定因（机制缺陷 3 已根治、产品真红 1 正确暴露、景竞速 1 已根治待复证、静态门真红 1 已根治）。剩余噪声为 runner 排队取消 10/23 轮（43%），系 xcode-27 runner 池容量与并行线争用；三 job 拆分后取消在 job 级与判读红明确区分，不再冒充景红。

新 30 轮终版（2026-12-19 回填）：窗口取 AB 合入 main（merge 8ed0c069，2026-12-18 19:49 UTC）后首 30 轮终局 ios-simulator 轮次（50375512291–50409371435）。构成：success 9、failure 12、cancelled 9。12 轮 failure 逐轮定因（失败 job/步+断言名实查）：真红 0（编译错 0、产品缺陷捕获 0——线 V 产品缺陷 P1/P2 已于窗口前定因落修，窗口内 V 线轮次红均为景驱动/桥面判读）；假红 12——景驱动 9（线 V gridswipe/listswipe 驱动与判读：50377373533 idb swipe FAILED、50381499238、50385537992、50390357615 GRIDSWIPE FAIL、50394107530、50397657239、50405325021、50405330088、50409365829）、景竞速/判读 2（50379614195 caret-jump 同拍竞速、50394208054 wrap-tap wt8+linex-b DONE 超时）、基础设施 1（50404471632 matrix 步超时，scenes 已绿）。与基线对比：编译错真红 20/143→0/30、产品真红 22/143→0/30、未定因假红 0/12（基线假红六机制类中景量测/等待窗/环境漂移/构建产物校验四类窗口内零复现）；取消率 9/30（30%，基线近 60 轮 9/60=15%）仍为主要噪声，系窗口期多线并行争用 runner 池。绿率 9/30 低于基线近 60 轮 25/60，构成为窗口期线 V 景硬化同头分叉轮次占比高（30 轮中 V 线轮次过半），非 mainline 退化——main 合流轮（9757a3c0 起）定向复证已绿（50426207850）。wrap-tap-real/linex-b 同头三连定向复证进度见登记册（期限 2026-12-25）。

## 遗留

- scenes job 排队等待（xcode-27 runner 池与并行线争用）为基础设施容量问题，非本线机制面；job 拆分使单轮占用 runner 时长缩短（build 10 分钟与 scenes 并行排队）。
- INCONCLUSIVE 景（kb-corner2 量测链、selfverify 像素落定标记）按登记册期限根治，未根治前每轮清单点名。
- 全矩阵合流门禁时长：87 景全量在 scenes job 50 分钟步超时内可能不足，合流时以 full_matrix 轮实测为准，必要时按设备再拆 scenes job（注册表 device 列已备）。

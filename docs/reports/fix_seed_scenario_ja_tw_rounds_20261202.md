# 种子场景补日语/繁中两轮（fix_seed_scenario_ja_tw_rounds_20261202）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

主线桥跑实证缺口（2026-12-02）：原生桥场景 `seed_placeholder_roundtrip`（[203] 覆盖锁的可执行面）只跑 zh-CN/ko-KR/en-US 三轮，五语缺 ja-JP 与 zh-TW——种子六串的「新建写入值 == 当前语言包解析值」在这两语的原生侧仍只有人工抽验格。本线补齐两轮并把语言集与夹具容量一并入锁。

## 1. 落码（MomentBridgeUITest.swift，五处）

- **轮次补全 + 惯序**：`UITestScenarioSeedPlaceholder.steps()` 由三轮改五轮，顺序按五语惯序 = `LangStore.codes`（MomentLang.swift:20）逐字序：zh-CN → zh-TW → en-US → ja-JP → ko-KR。原三轮序（zh-CN/ko-KR/en-US）随之归位（ko-KR 移末位），轮内机制（切语言→斜杠新建 5 正串 + 2 负覆盖→镜像回读逐串断言）逐轮同体、未动。
- **夹具扩容**：`.seedBank` 夹具段数 24 → **38**。容量账：每轮消耗 7 段（`roundStep` 的 `cursor + 7 <= pids.count` 守卫），五轮共 35 段；38 = 35 + 余 3 段备荒，沿原设计余量（原 24 = 三轮 21 + 余 3）。
- **注释同步**：夹具 doc（24 段/三轮 → 38 段/五轮）、场景头注释与目录 grades 注的「逐语言（zh-CN/ko-KR/en-US）」均改五语表述。
- **census/清理核对（计数无关，proven）**：`paragraphIds` 由夹具块按 `type == "paragraph"` 过滤生成（UITestDriver begin 段），不锁段数；夹具生命周期走整篇快照恢复/删除，不按段计数；verify 内 seedBank 引用仅 [203] 一组（SP203-1 只查 `case seedBank` 在位）。扩容不触发任何 census/清理断言改判。

## 2. [203] 覆盖锁扩锁（verify_ios.sh）

- 组头改判：「原生桥场景三语真跑读回」→「五语真跑读回」，并补本批改判注（缺口来源/惯序出处/容量账/新锁号）。
- 新增 **SP203-6 语言集锁**：正则提取场景内 `roundStep("…")` 字面量序列，断言恰为五语惯序列表（集合+顺序+计数三合一），缺轮/多轮/乱序即红。
- 新增 **SP203-7 夹具容量锁**：提取 `.seedBank` 段 `(1...N)` 的 N，断言 N ≥ 35 且 N ≥ 轮数 × 7（随轮数联动，防再补轮时夹具先触 `seedBank exhausted`）。
- **负对照实证**（临时副本操作、真文件未动）：① 删 ja-JP 轮 → 红（rounds 序列不符）；② 容量改回 24 → 红（cap 24 < 35）；③ zh-TW/en-US 互换 → 红（序不符）。正对照：现行文件 SP203-1～SP203-6/7 整组抽出实跑全 ok。

## 3. 类型检账

- 改动 Swift 文件仅 MomentBridgeUITest.swift 一份，已推 tree（md5 b0c8cf38 对账一致），以 build-app2.sh 同款参数（swift-frontend -c、COMMON 全参、bindings + 其余 69 文件同列）逐个 primary 真编译：**SWIFTC_EXIT=0、目标文件产出（2,626,936 B）、零 error**。唯一 warning 为 13664 行既有 `keep` 未读变量（媒体景存量、与本批无关）。
- verify_ios.sh 为脚本改动，无类型检面；其 [203] 组已按上节整组实跑 + 负对照验过。

## 4. 提交归属注（如实记账）

本线编辑 verify_ios.sh 期间，并行种子集线以整文件暂存提交 4e3208db（2026-12-02），本线的 [203] 改动（组头改判 + SP203-6/7）随该笔一并入仓——内容与本线所落逐字一致、其组版自检（含 [203] 组实跑）全绿。本线自有提交只含 MomentBridgeUITest.swift、本报告与 DOCS 索引重生成，不重复提交 verify_ios.sh。

## 5. 销账条件

本线不单独出包。随下一批 ipa 出包、装机后桥跑 `seed_placeholder_roundtrip` **五轮全过**（五语逐串回读 == 包解析值、负覆盖两串不写种子串），ja-JP/zh-TW 两语的人工抽验格正式销账；在此之前定级为「落码+锁+类型检 proven、装机实跑 pending」。

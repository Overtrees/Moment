# 0.9.103 发布报告（build 130，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 main `ef863b75`（0.9.102 / build 129 之后）。三件组版，版本笔 `e7a872fd`：

| 线 | 内容 | 组 |
|---|---|---|
| 种子集改判 @ `4e3208db` | 去《第一篇备忘》、双端同集 6 篇；播种触发改判——空库播种 / 非空零播种（用户 2026-12-02 裁定，删光定删后重启重播、导入空备份播种为明示后果）；存量一次性补入支整支退役 | [214] SEED214 |
| 种子场景五语补轮 @ `da0186ce` | 原生桥场景 `seed_placeholder_roundtrip` 原三轮（zh-CN/ko-KR/en-US）补 ja-JP/zh-TW 至五语惯序（LangStore.codes 序），seedBank 夹具 24→38 段；主线桥跑实证缺口收口 | SP203-6/7 |
| persist 前变异根治 @ `a4afa0db` | 落盘态账本 `MomentPersistedLedger` 单点收口：五处直读面改读 `persistedView`/`persistedCoverPair`、persist 写失败确定性回滚、S11 oldPair 改读账本恢复 coverchg 取证；新景 `persist_snapshot_isolation` | [215] PS215 |

## 二、组版与冒烟账

- 首轮冒烟 verify 红 7 条，收口两笔（均属锁面/引用对账，非功能回归）：
  - `64dc54c3`：文档归档批移 `plan_selftest_coverage.md` 入 `docs/archive/selftest/` 后四处功能引用未跟——U4b-4 / IMG55-6 / TP70-5 / GA77-2 四红同根，自检矩阵路径回指归档址。
  - `1f7d788f`：persist 批三锁面对账——SH172-1 新铸派生计数 3→4（persist 景同经单点）/ SP179-5 coverPair 总量 3→5（静态提取 + 落盘态数据读、登记段仍恰 1）/ DC181-2 落盘态账本文件补入 library 覆盖认领。
- 第二轮全量冒烟（tree，smoke_ios.sh）：cargo test 与 FFI 重建、构建三步过，verify 出 1 条新红——CF202 `homepin_drive`。定因（proven）：persist 根治在 `syncRowRegistry` 入落盘态账本注释与 `persistedCoverPair` 先行调用后，驱动点 `updateHomeCoverPins(` 落于旧锁 900 字窗口外（实测偏移 967），机制本体未变（账本先行 + coverPair 兜底 + 驱动三件俱在）。按「锁机制非锁文本」改判该锁：窗口 900→1500、新增 `persistedCoverPair(` 先行断言（收口笔 `d1f2eebe`）。verify 整组复跑 **ALL PASS（组 [65]–[215]，1138 ✓ / 0 ✗）**；cargo 复跑实测 **323 passed / 0 failed**。四步全绿，SMOKE ALL GREEN 等价成立（verify 为独立整组复跑、构建产物未动）。
- 产物：Moment-0.9.103.ipa（0.9.103 / build 130），**14,153,760 B，md5 `d52cfb9047270766e1f5edf414961501`**，分片拉回、本地与远端 md5 逐值一致。

## 三、装机后待验清单

- 桥跑 `seed_placeholder_roundtrip` 五轮全过（ja-JP / zh-TW 两轮为本批新增，销种子六串日语抽验格）。
- 桥跑 `persist_snapshot_isolation` 场景判读（编辑窗内读面恒落盘态、落盘后收敛、coverchg 行在窗）。
- 空库播种真机首启：删光全部备忘（含定删）后重启应播种 6 篇新集（无《第一篇备忘》）；非空库冷启零播种、零回填。

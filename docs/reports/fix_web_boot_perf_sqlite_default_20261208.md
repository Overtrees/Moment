# Web 开屏慢根治 + 纯 SQLite 默认切换（2026-12-08）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-08）
> 结论状态：现行

用户真机报 Rust Web 打开非常慢、几乎卡在开屏阶段；同日
裁定现在就切纯 SQLite 默认（停 IDB 镜像写与冷启对账，
IDB 只留 OPFS 不可用降级与 `?backend=idb` 救援/回滚
入口，不删 `idb.rs`）。本报告记量测分档、根因、修复与
遗留。证据层：本机本地服生产 dist 复刻 + Chromium
CDP 节流（iPhone 视口/UA），非真机、非生产域直连
（本机 Chromium 经环境代理连生产域隧道失败，改 curl
下载生产 dist 本地服，gzip/ETag/缓存头/COOP-COEP
复刻）。pages.dev 国内链路 RTT 未实测，属基础设施层。

## 量测分档（改前，生产戳 7afd4704cd 本地复刻）

线上资产 wire（curl --compressed）：index 25,795B；
指纹胶水 14,525B immutable；主 wasm 1,466,922B
immutable（原始 4,492,138B）；storage-worker 三件
must-revalidate，pkg wasm wire 876,679B（原始
2,302,869B）。冷启总 wire 约 2.4MB（SW 预缓存同量）。

| 场景 | 开屏消失 | 主导段 |
|---|---|---|
| 冷启无节流 CPU1x | 3,299ms | 下载+双 wasm 编译 |
| 冷启 4G 档（9Mbps/60ms）CPU4x | 5,525–5,783ms | 下载 |
| 冷启 mid（1.6Mbps/150ms）CPU4x（屏蔽 SW 纯网络） | 17,266ms | 主 wasm 就绪 10,687ms，其后 DB 链约 6.3s |
| 冷启 slow（400kbps/400ms）CPU4x（屏蔽 SW） | 59,911ms | 下载段绝对主导 |
| 热启 CPU1x（wire 0B） | 2,032ms | 数据就绪早于 1.5s 品牌驻留门，被地板压住 |
| 热启 CPU4x | 3,103ms | Worker 起步约 1,815ms，DB 链约 0.9s |
| 300 篇稳态热启 CPU1x / CPU4x | 2,287 / 3,428ms | App 挂载后数据应用约 1.23s |

对账段（切换前，异步不挡开屏门、占进入后 CPU）：
300 篇冷启全对账 233–437ms + dualwatch 计数逐启递增；
切换后只剩 attachments-only（迁移启实测 125ms），备忘
全对账与计数停计。

## 根因（串行等待点）

1. **双 wasm 串行下载+编译**：主 wasm 1.47MB wire 在
   index 解析→胶水执行后才开始下；存储 Worker 三件
   （pkg wasm 0.88MB wire）等 App 挂载、persist 首用
   才 spawn。mid 档两段串行即十余秒。
2. **SW 网络优先无超时**：导航/.js/.wasm/.html 与非指纹
   名的 storage-worker 三件每启回源，慢链路下热启也被
   网络绑架；指纹资产已缓存优先（2026-11-28 根治），
   Worker 三件当时登记未做。
3. **稳态 IDB 全读**：dual 形态每启 `idb::load_state`
   全量组装读（只为迁移/纪元判读），300 篇量级与
   SQLite load_all 串行叠加。
4. **隔离读无条件 await**：无隔离篇时 `load_quarantine`
   仍挡 boot_ready（只为可见性计数行）。
5. **favicon 512**：冷启下载 203,632B 与 wasm 抢带宽。
6. **品牌驻留地板**：开屏动效 ≥1.5s + 260ms 淡出为
   2026-12-02 设计定案，热启数据就绪更早也被压住；
   本批不改、登记待用户裁定。
7. **无分段账**：SPLASH Diag 为 trace 档默认关，真机
   开屏慢无分段证据。本批加 Info 级 boot segments 行。

## 修复

- **并行化下载**：build.sh 在 dist index 注入指纹胶水
  modulepreload + 主 wasm preload（与 index 解析并行）；
  SQLite 构建另注入预热脚本，解析期 spawn 存储 Worker
  挂 `window.__mnStorageWorker`，persist 首座桥认领
  接管（报错/缺失回落全新 spawn，行为不变）；
  `?backend=idb` 不预热。favicon 改 icon-192。
- **SW**：storage-worker 三件并入缓存优先（同缓存代内
  恒定，换代随 SW 更新整包替换）；导航/枢轴网络优先
  加 1000ms 超时竞速回缓存（后台更新缓存，新版感知
  仍走 SW 更新检查+提示条）。
- **纯 SQLite 默认**：`resolve_backend` 默认与
  stored-auto 落 Sqlite（URL/stored 显式值不变）；
  OPFS 不可用/硬失败 dual 与 sqlite 同走会话 IDB 降级
  （旧 sqlite 阻断姿态退役为不可达防御面）；稳态跳
  IDB 全读（marker 小键先读，迁移/强制/纪元过期才全
  读，空库判定按需补读语义等价）；迁移后镜像收敛写
  仅 dual；`load_quarantine` 无隔离篇时延后异步。
- **分段账**：Info 级 Diag
  `boot load segments init_ms=.. status_ms=.. idb_ms=..|skip migrate_ms=.. load_all_ms=.. total_ms=..`。

## 探针/锁/文档改判

- 新探针 `tests/probe_sqlite_default.mjs`（deploy 档）：
  默认 mode=sqlite、保存镜像冻结、冷启 idb_ms=skip 无
  备忘对账、dualwatch 不计数、`?backend=idb` 读旧镜像、
  stored-auto 落 sqlite、OPFS 不可用会话降级不破。
- `probe_storage_mode`/`probe_bridge_kill` 断言改
  mode=sqlite；`probe_dualwrite_drift`/`probe_dualwatch`
  钉显式 dual（机制保留）并注血统。
- verify_rustweb §22 扩缓存优先/导航超时/preload/预热
  锁；§52 定案行计数改判一处；§59 计数面口径改判。
- CONTEXT/DEVELOPMENT/PLATFORM 现行口径整段替换；
  历史报告不改。

## 遗留

- 品牌驻留地板 1.5s 是否缩短，待用户裁定。
- IDB open/请求无超时未改（救援条 12s 兜底）。
- 占用只读打开读旧镜像：纯 SQLite 后镜像停更，只读
  打开呈现旧数据，处置（提示/禁用）待裁定。
- UNAVAILABLE 阻断呈现面保留不可达，退役另案。
- pages.dev 国内链路属基础设施层，未实测、不冒充
  代码修复；真机冷/热计时与 boot segments 回传判读
  归用户装机/开页终判。

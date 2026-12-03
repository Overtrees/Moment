# Web 搜索缓存改 LRU 根治（fix_web_search_cache_lru_20261203）

开发者维度审计 P-W1（audit_dev_dimensions_20261203.md §二）的根治笔：Web 搜索文本缓存 `SEARCH_CACHE` 以 `len > 512 → 全清` 淘汰，规模档下每键回退全库重建搜索文本（旧「300 篇 600ms/键」病灶的复活路径）。本线改为容量有界 LRU 逐条淘汰 + 断言 + tree 探针 A/B 实证（分支 `fix/web-search-cache-lru`，基底生产分支 `feat/web-splash-rust-page` @ 0099fccf）。

## 1. 定因对账（proven）

- 全清点：`rust/apps/web/src/list.rs` `search_text` 尾段——插入前 `if map.len() > 512 { map.clear() }`。缓存键 = `id|updatedAt毫秒|title`，命中走 HashMap get、未命中走全篇 doc 遍历拼文本（walk_node/walk_value）。
- 病灶机制：单次搜索按键要对全库逐篇 `matches_search`，>512 篇时一次遍历内的插入就触发全清，后半库全部重建；且清后驻留的只是遍历尾段 ~512 篇，下一键对前半库再次全量重建——稳态下每键约付 1.5–2 倍全库构建成本，长篇备忘（节点多、文本长）下构建单价更高、放大倍数不变。
- 孤儿键：编辑使 updatedAt 变化即产生新键，旧键永不再命中——旧实现靠全清顺带回收，LRU 下旧键访问戳最旧、自然先被逐出（单测三例之三实证）。
- 增量/惰性评估：文本构建本身已是按篇惰性（miss 才建）；真正的浪费在全清导致的重复构建，LRU 即根治点，不另设增量索引（与原生 D1 的索引面不是同一问题，不移植）。

## 2. 落码

`list.rs` 内新 `SearchCache`（不引新依赖）：

- **时间戳式 LRU**：每条带最近访问戳（单调计数），命中只更新戳——O(1)。选型教训：初版用 VecDeque 近用序，命中需线性扫描定位（O(容量）），逐键全库命中下每键百万级字符串比较、反成热路径税；探针 A/B 未判读前自查改判为时间戳式，单测语义不变全过。
- **逐条淘汰**：仅插入溢出时全表扫最小戳逐出一条（插入只发生在 miss 构建后，低频），`while len > CAP` 收敛。
- **容量 2048 条**：单条 = 一篇全文小写拼接（KB 级），2048 条约数 MB、浏览器可承受；>1000 档全库文本可全量驻留，另留约一倍余量给编辑旧键沉降。行为等价面：`search_text` 的键、构建逻辑、匹配语义一字未动，只换缓存容器与淘汰策略。

## 3. 断言账

- 单测 +3（`list::search_cache_tests`，本机与 tree 同绿；moment-web 全套 126 passed / 0 failed）：
  1. `overflow_evicts_only_oldest`——填满后插入一条：只逐最旧、其余全在位（旧实现此处全清即红）；
  2. `hit_refreshes_recency`——命中刷新后热键保留、淘汰落在未触碰的最旧条目；
  3. `stale_version_sinks_and_reinsert_updates`——同键重插只更新值；同 id 旧版键在压力下先逐出、新版保留。
- 探针 `tests/probe_search_cache.mjs`（新入仓）：1000 篇夹具三针（冷命中/暖复搜/暖未命中）。量法与 §七同口径（键入→列表落定、列表窗口化故命中数只判两针一致）；导入后 reload 落定（导入首渲停滞为已登记现象）；开屏卸载硬等（heavy 档实证开屏会拦截点击，不许吞超时带病量测）；空结果面 ≤1 占位项为新旧两版同测一致的量法口径。
- A/B 基线可信度：旧版 dist 在 tree 以 0099fccf 构建，wasm md5 = `cda6f24ab9`，与现行生产戳逐字一致——对照基线即生产本体。

## 4. tree 探针实证（同机同日、生产口径 dist、393×852 Chromium）

轻夹具（1000 篇、每篇 1–3 段）：

| 构建 | 冷命中 hit1 | 暖复搜 hit2 | 暖未命中 miss |
|---|---|---|---|
| 旧（生产本体） | 346ms | 338ms | 606ms |
| 新（LRU） | 429ms | **355ms** | **618ms** |

新版探针全断言 PASS（hit2 < hit1、hit2 ≤ 400、miss ≤ 700——§七基线 334/586 的 1.2 倍余量）；绝对值与旧版同量级、互有先后（共享 box 负载噪声内），**轻夹具下构建成本被渲染管线淹没，不作改善判读、只判不劣化**。

heavy 夹具（600 篇 × 30 段长文，构建成本主导；>512 触发病灶下限）：

| 构建 | 冷命中 hit1 | 暖复搜 hit2 | 暖未命中 miss |
|---|---|---|---|
| 旧（生产本体） | 2131ms | 1330ms | 3454ms |
| 新（LRU） | **1157ms** | **437ms** | **722ms** |

暖复搜 3.0×、未命中 4.8×、冷搜亦 1.8×（旧实现冷搜途中即全清、同遍后段按键重复构建）。病灶在构建成本主导档位实证成立且已根治。

## 5. 全量回归

2026-12-03 随 Web 合流批（deploy/web-merge-batch-20261203）在合流树合并跑一次（用户「验证合并跑」口径）：cargo test 全量绿、build.sh EXIT=0、verify_rustweb ALL PASS（含本线 § 对应锚）；浏览器段 run_all 全列中本线探针 probe_search_cache 在合流 dist 上 PASS。合流批全量判读与红名单 A/B 定性见 deploy_web_merge_batch_20261203.md（本批引入红 = 0）。

## 6. 部署与线上复验

2026-12-03 随合流批部署生产：生产分支 feat/web-splash-rust-page 快进至 81bf1475，归档戳 **8f9f50dc0b**（wasm md5 8f9f50dc0b84d1376b3fc12200516d53），deploy_api 直传 canopies-moment production，verify_live 双域（mynote-rustweb.pages.dev / canopies-moment.pages.dev）均 LIVE == ARCHIVE。线上复验：probe_search_cache 直打生产域 exit=0 全过（LRU 命中/淘汰行为与本地同口径）。

## 7. 数据四维

- 实时性：搜索结果收敛路径未动（逐键过滤同口径）；缓存命中集合变化不改变任一键的过滤结果（键含 updatedAt+title，内容变即键变、无陈旧命中面）。
- 准确性：呈现即真值——缓存值由当前 doc 构建、键绑定版本，编辑后旧文本不可达（新键未命中重建、旧键只占容量待逐）；单测三例锁淘汰语义。
- 完整性：淘汰只丢可重建的派生文本，不丢用户数据；容量有界、无整表清空的中间态（单线程 thread_local，无并发面）。
- 可靠性：失败回落 = miss 重建（与旧实现 miss 路径同一函数）；探针 A/B + 单测 + 全量回归三层证据，线上复验同口径探针直打生产。

## 8. 附带登记（非本线处置）

- tree 根文件系统告急（本线作业期 90.2%→98.5%）：主因不在本线（共享 cargo target 与多线并行构建累积），本线两工作区在 /data；已按线别自律只清自有产物，根盘清理留主线统筹。
- run_all 首跑 cargo test 段曾报 moment-core `native_fixture` E0432，单独复跑 4/4 全过——共享 target 跨工作区并发串扰的假象，非代码错误（本线全量回归在串行条件下复跑判读）。
- 8096 端口僵尸服务（cwd 已删除的他线 dist）挡 run_all 自带服务，本线回归前已终止并在此登记。

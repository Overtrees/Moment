# SQLite 双写观察期计数落码报告（二三批·线D）

> 状态：证据层历史记录 · 最近核对 2026-12-06（2026-12-06 主干合并批补标注）
> 结论状态：已被 docs/reports/fix_web_boot_perf_sqlite_default_20261208.md 取代

日期：2026-12-03。分支 `fix/sqlite-dualwrite-counter`（基底 `feat/web-splash-rust-page` @ 0099fccf）。
结论先行：观察期计数已落码为代码内结构化计数面——每次冷启对账完成即记一笔（localStorage 落盘 + Diag 现值行双面），计数与对账结果严格绑定（不等不计全等、失败不充数、跳过不计数），出口现值（还差几次全等 / 已计天数 / 链是否未断 / 是否 ready）可在 Diag 行与救援层快照两面直读。断言三层齐：Rust 单测 130 全过（新增 7，含负对照）、verify_rustweb 新增 §56 静态锁（负对照实红）、tree 探针多次冷启实跑 ALL PASS。

## 一、落码面

| 件 | 内容 |
|---|---|
| `rust/apps/web/src/dualwatch.rs`（新，独立模块） | 计数面本体。`WatchState{total, equal, drift, fail, since, last_at, last_result, epoch}` 落盘键 `moment_dualwatch_v1`；纯函数 `parse_state` / `record` / `exit_status` / `diag_line`；收口 `record_reconcile`（落盘 + Diag 一行，全程吞错） |
| `rust/apps/web/src/persist.rs` | `sqlite::reconcile()` 三结局各接恰一笔：零漂移完成 → Equal、漂移收敛 → Drift、失败 → Fail；`watch_epoch()` 助手向存储 Worker 取 `library_epoch` 存量值随笔记录。跳过五因（not-dual / readonly / unavailable / session-aligned / session-idb-only）不经收口、不计数——未发生对账不落笔 |
| `rust/apps/storage-worker/src/lib.rs` | `migration_status` 回报新增 `"epoch"` 字段（此前只回 `epoch_stale` 布尔，计数面无从记纪元原值；`LIBRARY_EPOCH = "1"` 本身不变） |
| `rust/tools/gen-index/src/shell_js.rs`（生成器源） | 救援层快照 `collectSnapshot` 解析计数键、`snapText` 输出 `DualWatch:` 行（total/equal/drift/fail/last/epoch + `exit remaining_equal=N days=D/14 chain_intact=B ready=B`）。`index.html` 为 `moment-gen-index` 生成产物，手改生成结果会被下次生成覆盖——改动落生成器源后重生成，`--check` 逐字节一致已验 |
| `rust/apps/web/diag_coverage.manifest` | 补登 dualwatch 决策行（§54 普查锁认领） |
| `scripts/verify_rustweb.sh` | 新增 §56 计数面锁（见 §三） |
| `rust/apps/web/tests/probe_dualwatch.mjs`（新） | 多次冷启实跑探针（见 §四） |

绑定规则（`record` 单点实现，出口判据的唯一口径）：

- Equal（对账完成且零漂移）：total+1、equal+1。
- Drift（对账完成但查时不等、已收敛）：total+1、drift+1，**equal 不动**。
- Fail（对账未完成）：只 fail+1，**total/equal 不动**。
- `since` 只在首次计数落下、后续不覆盖；`epoch=None`（本次不可达）保留上次已知值，不以未知覆盖已知。
- 出口 ready = 天数 ≥14 且 equal ≥30 且 drift==0 且 fail==0（链未断）。天数自 `since`（首次计数时刻）起算。

行为等价：计数面是纯观测——读写全在对账结论产生之后，localStorage 不可达 / 坏 JSON / 字段坏值一律回落默认态或静默，不向上抛错、不改变对账与启动任何行为。

## 二、基线回填（Diag 既有账实读结论）

- 观察期起算：2026-11-28 口径恢复部署（生产戳 ff075cf0a1，见 `fix_sqlite_caliber_restore.md` §六）起重新累计；2026-11-25～28 旧窗口计数不计入。出口判据：≥14 天且 ≥30 次冷启对账全等、漂移可解释、零降级行；日历下限 2026-12-12。
- 历史已对账次数：**unknown（不可实读）**。2026-11-28 以来的对账账只存在于用户设备本地 Diag 环（2000 行滚动、行内仅时分秒无日期），本线环境（本机 / tree）无该设备数据，不伪造回填数字。
- 计数器口径与基线的关系（交主线决策点）：计数器自其部署上线后首次计数起算（`since` = 首计时刻），天数与次数均不含上线前历史。即按计数器口径，ready 最早 = 上线首计日 +14 天且其后累计 30 次全等冷启——与 2026-12-12 日历下限孰晚孰准，上线部署时须定一口径：如需以 2026-11-28 为天数起点，可在部署时对 `since` 做一次性人工回填（计数器不自动回填：Diag 环无日期且会滚动，自动回填不可靠，宁缺勿造）。

## 三、断言账

- Rust 单测：`cargo test -p moment-web` **130 passed**（原 123 + dualwatch 新 7）。新测含绑定负对照：漂移后 equal 不增且 ready 被链断否决、失败不计 total/equal 且否决 ready、出口边界（29 次不 ready / 13 天不 ready / 30 次恰 14 天 ready）、since 钉住与 epoch 保已知、坏值回默认。
- storage-worker 独立 workspace：`cargo test` 4/4；`cargo check` wasm32 + sqlite-backend 退出 0。
- verify §56 静态锁：落盘键与出口常数（14/30）Rust/JS 两面同值、对账三结局各恰一笔接线、worker epoch 回报、救援层直读镜像、探针在册。负对照实证：删 Drift 接线后 §56 恰红、恢复后绿。
- verify §54：manifest 补登后 dualwatch.rs 获认领（首轮 tree 全量唯一红即此项，补登后消除）。
- tree 全量 `verify_rustweb.sh`：**ALL PASS**（含 §54、§56），终轮于 HEAD 10f01898 复跑确认。

## 四、tree 实跑账（探针）

环境：tree 工作区 `/opt/work/Moment-dw`，构建产物 dist（wasm 4,398,843 B）经专用端口 8121 服务（8109 为他线基线工作区占用，未借用），Chromium headless shell。

探针流程：boot1 UI 路径导入夹具（设置页备份导入，memos.json v2 一篇）→ boot2..4 逐次冷启 → 救援层 `?rescue=1` 快照面核对。终轮 **ALL PASS**，实测值：

- boot1（导入会话）：dw=null、无 dualwatch 计数行——导入的 save_all 不触发对账，不计数（与设计一致）。
- boot2/3/4：每启 total 与 equal 恰 +1（1→2→3），drift=0、fail=0、last=equal、epoch="1"、since 钉住首计时刻、last_at 逐启更新；每启 Diag 行与落盘 JSON 逐值一致（如 `dualwatch total=3 equal=3 drift=0 fail=0 last=equal epoch=1 exit remaining_equal=27 days=0/14 chain_intact=true ready=false`）。
- 救援快照：`DualWatch: total=3 equal=3 drift=0 fail=0` 与落盘逐值一致，`exit remaining_equal=27` 与 30−equal 相符。

探针迭代定因（三项均为探针 / 环境侧，产品代码零改）：

1. 首版探针假设空库种子会落盘——实读源码定性：无存量时应用只在内存呈现种子样本、不写盘（`main.rs` None 分支仅记 `no persisted state, seed sample`），故改导入夹具建立存量。
2. 8109 端口实为他线基线工作区 dist（无计数代码），改用自有 8121 端口服务本线 dist 后计数即现。
3. boot 间等待曾被 Diag 环跨启残行假命中（上一启 `reconcile ok` 行仍在环内），出现一启假跳过读数；改「导航前基线行数 + 等本启新增行」口径后，每启本启对账行可逐行辨认（`reconcile ok` 与计数行成对出现），异常消失。

## 五、数据四维交代

- 实时性：计数在对账完成点同步记笔（事件驱动），Diag 行与救援快照读的都是最近一笔落盘真值，无 TTL / 重进页面依赖。
- 准确性：计数递增与对账三结局单点绑定（`record` 唯一实现 + 负对照单测 + §56 接线锁）；epoch 取 Worker 存量回报原值、不可达时保留上次已知不覆写；救援层与 Rust 侧出口公式经常数锁同值。
- 完整性：跳过不计数、失败不充数、漂移不计全等——三种「不该计」各有断言；坏落盘值回默认从零重计，不串不造；历史次数不可读即如实 unknown，不回填伪造。
- 可靠性：计数面全路径吞错（存储不可达 / 序列化失败 / Diag 失败逐层静默），对双写主链与启动零影响；探针以四次真实冷启 + 落盘 / Diag / 快照三面互证收敛。

## 六、附带事项

- tree 磁盘两度告急，按既有授权口径清理可再生构建缓存并列账：根盘清各工作区 `rust/target`（含他线 seed-gate 3.1G、Moment-218 1.1G 等，源码与 git 历史未动）约 10.7G，根盘 99%→70%；`/data` 主克隆 target 5.7G 等约 6.0G。源码克隆、用户数据、钥匙串均未触碰。
- 部署：本线只落码与验证，Web 部署随下一批统一部署走；上线时请主线一并裁定 §二的 since 口径。

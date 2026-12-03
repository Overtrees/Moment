# B-3 修复报告：存储 Worker RPC 可靠性根治（fix_b3_rpc_reliability，2026-12-03）

## 一、病灶（验真报告 audit_external_review_verify_20261203 §B-3，成立）

Web 端 SQLite 存储桥（rust/apps/web/src/persist.rs `mod sqlite`）的 RPC 层无任何失败语义：

- `rpc()` 只等 `onmessage`，无超时——Worker 被浏览器回收/终止后在途请求永久挂起；
- 全文件无 `onerror`/`onmessageerror` 接线——Worker 出错主线程无感；
- `bridge()` 只判句柄 `is_some`、不判存活——死桥句柄被反复复用，新请求继续往死 Worker 里递；
- `reset_bridge()` 直接 `terminate()` 不查在途 pending，靠调用点注释约定（wait_ready 处）维持「调用时无在途」——约定无机制守恒，违约即静默丢请求。

后果形态：保存可在无任何错误提示下卡死整会话（Diag 无账、用户无感、刷新前不可恢复）。

## 二、根治形态（整段替换桥内脏，非叠补丁）

落点单文件 rust/apps/web/src/persist.rs（`mod sqlite` 桥段整体重构）+ Cargo.toml 补 web-sys `ErrorEvent` feature：

1. **分级超时**：`rpc_timeout_ms(cmd)`——init 30s（冷启含 WASM 实例化与 SAH 池开库）、读面（load_all / memo_hashes / migration_status）20s、写面与其余 60s（大库 save_sync 整库同步的正常上界之上）。超时回调摘除本条 pending → Diag 记行 `rpc timeout cmd={cmd} id={id} after {ms}ms` → reject 本条 → 整桥拆除（Worker 无应答即视为死桥，不留半死状态）。
2. **错误事件双接线**：spawn 时 `set_onerror`（记行含 `e.message()`）与 `set_onmessageerror` 均指向 `teardown_bridge`——任一错误事件即全量 reject 在途 pending 并拆桥，不留挂死队列。
3. **拆除单点 `teardown_bridge(reason)`**：置 `dead` → `reject_all_pending`（drain 全部条目、逐条清超时句柄、统一 reject）→ terminate → Diag 记行 `bridge teardown: {reason} pending_rejected={n} alive_ms={桥龄}`。幂等（已死再拆只清槽）。全文件裸 `worker.terminate()` 仅此一处（断言锁）。
4. **存活检查**：`bridge()` 见 `dead` 或句柄缺失时先拆净残句柄再全新 spawn；桥带就绪戳（`born_ms` / `last_reply_ms`，每次成功应答刷新）入拆除记账。
5. **re-init 门**：spawn 置 `needs_init`、init 应答 `status=ready` 单点清除；非 init 请求遇 `needs_init` 先补跑 `bridge_init()`，握手成功才放行、失败回确定性 Err——死桥重建后首条请求必先开库，杜绝「新桥未 init 即 load/save」的次生错误。补跑记行 `bridge re-init before {cmd} (post-teardown respawn)`。
6. **reset 机制守恒**：`reset_bridge()` 改经 teardown 单点；在途非空时先记 `reset_bridge with rpc in flight (contract violation)` Diag 行再全量 reject——旧注释约定退役，违约从「静默丢请求」变为「有账的确定性失败」。
7. **孤儿回收**：`post_message` 失败路径同步回收 pending 条目与超时句柄（旧码此处漏回收、条目永久驻留）。

等待就绪路径（wait_ready 的 unavailable 重探等生产形态）不在本笔改动面：移植生产分支时 cherry-pick 干净合入、该段逐字未动。

## 三、断言与实测账

### 静态锁（verify_rustweb）

- main 分支新增 **§57**（生产分支 §47–§57 已占用，移植时顺延 **§58**，判据同文）：分级超时三档数值、onerror/onmessageerror 双接线、teardown 单点（裸 terminate 计数 ==1）、存活检查、re-init 门、reset 守恒。
- 负对照：以旧 main persist.rs 喂 §57 恰红 5 项（超时三档/onerror/teardown 单点/存活检查/re-init 门），锁的是机制非文本。

### 行为夹具（tests/probe_bridge_kill.mjs，入 run_all 门禁列）

dual 形态真实 Chromium 实跑（tree，2026-12-03）：

- K1 正常路径：首启 dual 入桥 + 基线 save_sync 成功；reload 二启 `load source=sqlite memos=7` ✓
- K2 杀桥：`page.workers()` 定位 storage-worker、Worker 内 `self.close()`（主线程零事件，旧形态盲区）✓
- K3 有界失败：在途 save_sync 恰 60000ms 触发 `rpc timeout cmd=save_sync` + `bridge teardown` 记账（elapsed 61608ms）✓
- K4 新桥恢复：再键入 → `bridge re-init before save_sync` → save_sync 成功（upserted=1）✓
- 全程无 wasm trap（pageerror 无 unreachable、panic 键为空）✓ → **ALL PASS**

探针校准两轮（如实记账）：首轮 K1 红系探针前提错位——全新档两后端皆空时 load_state 提前返回 None 走种子路径、本不记 load 行；且共享机构建争用下冷启可达 ~2 分钟、原 30s 预算不足。判据移至二启 load、预算放宽 180s 后全绿；应用侧未因此改动一行。

### 回归面

- 本机 cargo check（wasm32，带/不带 sqlite-backend 双形态）：修复分支与生产移植分支均通过。
- tree 构建（build.sh 全量：主应用 + storage-worker）通过；verify_rustweb 全量 **ALL PASS**（含 §57）。
- run_all_tests：cargo test 段与 verify 段通过；浏览器段不作回归信号——tree 整机 load ~22–24（十余条并行线争用）+ 期间 /data 一度 100% 满，套件内静态服务进程中途死亡（probe_bridge_kill 在套件内报 :8096 ERR_CONNECTION_REFUSED），60 红 / 4 绿为环境总塌方。对照实证：同一 dist 经该 :8096 服务直接 boot 检查 14.4s 正常出首屏；本探针与生产 dist 探针均以独立实跑全绿为判（见上与 §五）。

## 四、数据四维交代

- **实时性**：桥死亡从「永不感知」变为「最迟一个超时档位内感知并拆桥重建」；错误事件为即时触发（onerror 同步拆除）。
- **准确性**：在途请求的结局只有三种确定形态——应答、超时 reject、拆除 reject，不存在「已发出但无人认领」的悬置态；pending 表与超时句柄在每条终结路径（应答/超时/拆除/post 失败）成对回收，计数守恒。
- **完整性**：拆除全量 drain 无遗漏（`reject_all_pending` 返回条数入 Diag 对账）；死桥重建后 re-init 门保证先开库后业务请求，不丢写、不错序。
- **可靠性**：失败确定性回落——rpc 调用方一律拿到 Err 而非挂起，上层既有失败路径（load 失败回落、save 失败记行）由此真正可达；全过程 Diag 有账（timeout / teardown / re-init / contract violation 四类记行），桥侧探针可复验（probe_bridge_kill）。

## 五、生产移植与部署

- 生产分支 feat/web-splash-rust-page：cherry-pick 修复笔干净合入（persist.rs 零冲突；Cargo.toml 冲突仅 features 行交错，合并保留双侧）；断言笔以 §58 落位。提交：d8f888fe（fix）+ 650059c3（test），分支尖 650059c3（已推送对账）。
- tree 以生产分支 650059c3 构建（dist 7.2M、wasm 4,405,022 B），verify_rustweb 全量 **ALL PASS**（含 §58）；杀桥探针对生产 dist 独立实跑 **ALL PASS**。
- dist 分片回传本机 md5 逐字一致（tgz md5 18afdb652e…），归档新戳 **16658f083d**（7,395,389 B，wasm md5 16658f083df70168de188e316a3c9b24）。
- staging 注入线上现行 index 的 __APP_CONFIG__ 块（127 B、计数恰 1、剥除后与归档 index 逐字节一致；staging 部署后已 shred）后 deploy_api 部署：deployment 7494f6f4.canopies-moment.pages.dev、env=production（29 文件、9 上传）。
- verify_live：部署子域 + 生产主域双 **LIVE == ARCHIVE**（sw 戳 + wasm md5 双一致），生产现行戳 de2ff882ec → **16658f083d**。
- 线上终验：从 tree 对 https://canopies-moment.pages.dev 实跑 probe_bridge_kill 全量 **ALL PASS**——dual 入桥、基线保存、二启 load source=sqlite、杀 Worker、恰 60000ms 超时记账、teardown、re-init 后保存成功、无 trap，线上形态与线下同构全绿。

## 六、残留与边界

- 超时档位为经验上界（写面 60s）：超大库（千篇级）save_sync 正常耗时若逼近档位，Diag timeout 行会先于真实故障出现——届时按记行判读，档位调整为一行常量。
- wait_ready 的桥外重探逻辑与本笔正交，未动；B 系列其余项（B-1/B-2/B-4/B-5/B-7/B-8）各线独立。

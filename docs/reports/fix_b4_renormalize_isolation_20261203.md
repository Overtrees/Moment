# B-4 根治：renormalize 逐篇隔离 + cmd_init 降级（fix_b4_renormalize_isolation）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：现行

- 日期：2026-12-03
- 分支：`fix/b4-renormalize-isolation`（基点 main `cf612eb9`）
- 提交：`b2c52f84`（根治本体）、`fb0c0262`（§42 段界锚修复）
- 验真依据：《上一轮六项问题·逐项读码复核》验真报告（audit_external_review_verify_20261203）B-4 节（确认成立；该报告入仓落点待主线，本笔不代为提交）

## 1. 病灶（验真结论复述）

`Store::renormalize_library` 走严格口径：`list_memos_ordered_for_export`
（整库 `Memo` 严格解析）→ 整包 `normalize_value` → `Vec<Memo>` 再严格
解析。任一篇坏行使整链 Err。storage-worker `cmd_init` 对该 Err 直接
`?` 上抛 → `WaitOutcome::Failed` → Web `hard_failure_state` 拦截页。
`normalize_version` 戳只在 renormalize 成功后才升，坏行使升戳永败——
**每一冷启必复现**，「一篇坏行整页打不开」且自锁。

## 2. 根治落码（4 文件，无消费方补丁、无兜底分支叠加）

### 2.1 `rust/crates/storage/src/lib.rs` — renormalize 改逐篇口径

整段重写，与加载路径同源同语义：

- 原始行按 `created_ms ASC` 以 `serde_json::Value` 读出（归一作用于
  模型解析**之前**的原文，旧形可救，与容忍列表同一读法）。
- JSON 文本不可解析的行整串作 `Value::String` 条目进隔离通道，与
  `list_memos_tolerant_impl` 的坏条目形态一致。
- 逐篇走 `moment_core::normalize_stock_value`（与 `cmd_migrate` /
  `list_memos_tolerant` 同一单点、同一 `quarantine_json` 键、同一文档
  形态 `{originals, updatedAt}`），坏篇原文进隔离、好篇归一后保留。
- `changes = stats.total_changes() + 不可解析行数`；契约顺序不变：
  **隔离原文先经 `merge_quarantine` 落盘保全，再 `sync_library` 写回
  收敛**，最后升戳（戳只在整轮成功后落——但整轮已无「单篇坏行」这
  个失败源）。
- 返回型 `Result<usize>` → `Result<RenormalizeOutcome>`，新
  `pub struct RenormalizeOutcome { changes, quarantined }`。
- 严格列表 `list_memos_ordered_for_export` 随旧路径删除：全仓 grep
  零消费方（其文档自述消费方 renormalize / 桥 export 已分别改走逐篇
  口径与容忍列表）。

**附带根治（负对照中坐实）**：旧路径写回走模型往返 + 构造
`Backup{avatars: Null}`，`sync_library` 以 `backup.avatars` 覆写
`avatars_json`——触发写回的 renormalize 会把已设头像清空。新路径
写回前从既有 `avatars_json` meta 读回填，头像保全；新断言
`renormalize_preserves_avatars` 锁此（见 §3 负对照）。

### 2.2 `rust/apps/storage-worker/src/lib.rs` — cmd_init 降级

- renormalize 不再 `?`：Ok 取 `(changes, quarantined)`；Err 记
  `(0, 0, Some(err))`，启动继续，本轮不升戳（下个冷启重试）。
  「打不开」从代码路径上消失，而非在拦截页前加分支。
- ready 回复新增 `renormalize_quarantined`，失败时加
  `renormalize_error`——结果必须可达 Web 侧 Diag，否则「降级」只是
  静默吞错。

### 2.3 `rust/apps/web/src/persist.rs` — Diag 记账（红线第 9 条）

`bridge_init` Ready 分支新增 `log_renormalize_outcome`（每会话一次，
仿 `log_pool_renamed` 形态）：

- 失败：`diag::log_warn("SQLITE", "renormalize failed, startup continues: {err}")`
- 隔离 >0：`diag::log("SQLITE", "renormalize quarantined={n} (originals in sqlite quarantine_json)")`

### 2.4 `rust/crates/storage/tests/phase2_sync.rs`

既有 `renormalize_upgrades_stale_version` 随返回型迁移
（`.changes` / `.quarantined` 断言补齐）。

### 2.5 §42 段界锚修复（`scripts/verify_rustweb.sh`，`fb0c0262`）

§42（F9 原子落盘锁）的分段提取以 `fn list_memos_ordered_for_export`
的**名字**作 export_backup 段界；该函数随本线退役后段界失效、判据
被空段误红。修法：段界改取下一个同级函数定义（结构边界），
**判据三断言一字不动**。全仓复查：引用该已删函数名的检查仅此一处。

## 3. 断言与负对照

新模块 `renormalize_isolation_tests`（storage lib.rs，conn 直插原始行）：

| 测试 | 断言 |
|---|---|
| `renormalize_quarantines_bad_rows_and_stamps` | 夹具 4 行（好篇 + 旧形可救篇 + 结构坏篇 + JSON 不可解析文本行），戳置 0：renormalize Ok、quarantined=2、changes>0、memo_count=2、容忍列表 2 篇 0 坏、隔离文档恰 2 条（对象条目 id==123、字符串条目含原文）、戳升至 NORMALIZE_VERSION；复跑 changes=0 / quarantined=0 且隔离文档逐字不变 |
| `renormalize_preserves_avatars` | 头像在位 + 旧类型名（music→musicCard）触发写回后，`get_avatar` 仍在位 |

**负对照（改前代码实证恰红）**：

- 坏行测试在旧码上 Err 于严格解析
  （`invalid type: integer …, expected a string`，即 B-4 病灶本体）。
- 头像测试在旧码上 renormalize 成功执行 sync 后 `get_avatar`
  返回 None——头像被写回清掉（附带坐实的既存缺陷，本笔一并根治）。

## 4. 数据四维交代

- **实时性**：renormalize 仍在 cmd_init 同步段完成，收敛时机不变；
  降级只影响「整轮失败」这一已无单篇来源的残余面，下个冷启重试。
- **准确性**：归一作用于模型解析前原文，口径与加载路径逐篇隔离
  完全同源（`normalize_stock_value` 单点）；戳只在整轮成功后升，
  失败保持旧戳——呈现的版本号即真值。
- **完整性**：坏篇原文先进隔离文档落盘、再写回收敛，原文不丢；
  隔离文档与加载路径共用同一文档、合并语义（merge_quarantine）；
  头像 meta 写回保全，不再被归一顺带清除。
- **可靠性**：整轮失败降级为 Diag + 继续启动，确定性回落（旧戳 +
  下冷启重试），无静默吞错（Diag 双行可审计）；隔离/失败两条决策
  均有 Diag 记行（红线第 9 条）。

## 5. 回归账（tree 全量）

环境注记：本轮 tree 处于多线挤压期（load 20–33、磁盘两度 100%），
`run_all_tests.sh` 外层进程在 build web 段后段被资源挤压杀死
（日志止于该段、无 BUILD FAILED；dist 产物完整自洽，sw VERSION
与 wasm md5 一致）。剩余步骤由本线在同一 worktree 接管串行执行，
口径与 run_all 等同（同 dist、同 BASE、同套件清单）：

- cargo test（core + storage）：core 全绿；storage lib 首轮 33 过
  1 红——红项 `avatar_tests::bomb_package_imports_via_staging` 失败
  原因为 **DiskFull**（该测展开 ≥1GiB 至 target 目录，失败时根卷
  0 字节可用）。清本线自身失败残留（test-storage-bomb 1.2G）与
  已打包完成的 release 构建产物后复跑该测 **ok**（115.5s）；本线
  2 新测试在 tree 首轮即 ok。storage lib 实为 34/34。
- 本机构建面：moment-storage 全量绿（lib 34/34 + 集成 3+7+4）；
  moment-web `cargo check --target wasm32-unknown-unknown` 通过。
  storage-worker 本机无 clang，其编译由 tree build web 段覆盖
  （dist/storage-worker/pkg 完整产出）。
- verify_rustweb：§42 锚修复后 **ALL PASS**。
- 浏览器冒烟 15 套：首轮 6 过（settings / list / editor2 / misc /
  wiki / gaps）/ 9 红，复跑失败集 9 套仍全红——**全部失败均为
  Playwright 超时**（waitForSelector 8–10s / click 30s /
  waitForFunction 15–30s），零值断言失败。定因探针（逐段计时、
  复刻 w2 全流程：种子列表→开篇→输入分块→斜杠待办→勾选→返回）
  实测：全流程零 pageerror 走完，套件卡住的「返回列表」一步实测
  耗时 **8.7s**，恰超套件 8s 标定；其余各步亦全面膨胀（开篇 6.0s、
  斜杠面板 8.9s）。判读：失败为 tree 拥挤（load 22–27、23 用户、
  磁盘两度 100%）下的标定超时，**非本笔回归**（proven：同一 dist
  上探针全流程通过 + 6 套冒烟同环境通过，含 init/种子/导航面）。
  按双机动态分配机制（tree 重活须 load <8 串行令牌），9 套超时套件
  的全绿终判需在 tree 低负载窗口复跑，本线如实登记、不以探针代
  终判。

## 6. 清理列账（tree，本线自有产物）

- 删除 `/opt/work/Moment-b4/rust/target/test-storage-bomb`（失败
  测试残留 1.2G）、`rust/target/release` 与
  `rust/target/wasm32-unknown-unknown`、`rust/apps/storage-worker/target`
  （dist 已打包、构建产物可再生）。未动任何其他线的目录。

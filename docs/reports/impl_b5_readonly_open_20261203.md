# B-5 续项：Web 占用态「只读打开」落码报告（2026-12-03）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/fix_occupied_sqlite_truth_20261209.md 取代

分支 `fix/b5-readonly-open`（基点 = 生产实跑血统 `fix/b5-b8-prod @ 4add0ddf`，戳 5b6acd4450）。用户 2026-12-03 16:30 裁定接线（B-5 批留账待裁项）。按同日新立「验证合并跑」口径：**本线只做落码 + 本线定向断言/探针，不跑 run_all 全量、不部署生产**，待合流批（与多选勾选框改位线 Web 面合并）一次全量后统一部署。**合流提示：合流树须同时纳入 `fix/b5-b8-prod` 与本分支——`feat/web-splash-rust-page` 远端尖与既有合流批分支基点均不含 B-5 prod 血统，漏纳将丢 B-5/B-8 全部成果。**

## 一、定案对账专节（与旧裁定「只读呈现会误导」的关系）

B-5 批定案（fix_b5_b8_20261203.md）曾判：占用态不做只读打开，理由是「误开只读副本做真编辑、写不进还要丢改动」——该顾虑的适用面须分清两态：

- **storage_unavailable 硬失败态**：库本身可能损坏/不可达，呈现的数据面来源不明（可能是残缺镜像），只读呈现确实会误导——本项**不动**该态，仍为阻断页 + 重试/导出，verify §59 的 `open_readonly` 零接线锚守的正是 storage 层只读开库 API，本项全程避开该标识符、锚未动。
- **occupied 独占等待态**：持有标签页健康独占、本页只是等不到写权；IDB 镜像是持有方历次保存收敛出的完整副本（与 B-5 已上线的镜像导出同源同字节，见 §四指纹互证）。此态的误导风险以两件套化解，即用户本次裁定的接线条件：① **明示**——进入即常驻专属横幅（五语键 `storage.readonly_open_banner`：「只读模式：本应用正在另一标签页中使用。本页显示最近保存的副本，可以查看、搜索和导出，修改不会保存。」），与可写态零混淆；② **门面零写**——写路径在 persist 数据门面单点短路拒绝（见 §二），不是 UI 隐藏，编辑入口可达但保存必被挡下并记 Diag。两条件齐备，旧顾虑不成立面仅限 occupied 态，特此分界登记。

## 二、实现（根因层/单点）

- **进入路径**：占用页长等待区（与导出钮同一 `occupied_long_wait` 120s 阈值块，主链等待/重试逻辑未动）加第二钮「只读打开」→ `persist::request_readonly_open()` 只置请求标记 + Diag `readonly_open requested while occupied`；sqlite 臂 `wait_ready` 的 Occupied 睡眠节拍（250ms）内消费标记 → 新结局 `WaitOutcome::ReadonlyOpen` → `readonly_open_state()`：**先置来源标记 READONLY_OPEN 再 set_readonly(true)**（保证 write_blocked 记行来源无竞态）、set_occupied(false) 卸载占用层、数据面走 `idb::load_mirror_state()`（只读组装：不触发拆条迁移、不写信封缓存）；Diag 记 `enter_readonly source=occupied memos={n} fnv={fnv}`（fnv = moment_core::fnv1a_64 对组装字节，与导出指纹同源）。镜像为空 → 记 `enter_readonly source=occupied mirror=empty` + 诚实空库数据面（`empty_library_json()`：seed_demo_backfilled=true，防播种冒充用户数据），不伪造、不回退阻断。
- **门面零写（机制面）**：persist 门面全部写入口统一过 `writes_blocked()` 闸——本批补齐此前漏闸的 save_backup_delta / save_backup_full / save_all / save_manifest 四面（put/delete_attachments 原有），连同 sqlite 臂纵深共 **9 处闸**（§60 以计数锁死）；删除/导入/设置落盘均经此门面（导入走 save_all、删除走 delta/full），无旁路。`write_blocked` 记行改判为必记来源：`write_blocked: readonly={} unavailable={} source={occupied-open|posture}`（§54 普查锚同步更新入册）。
- **所有权语义**：只读标签不触发迁移、不置脏——reconcile 见 READONLY 自行跳过（既有口径），不参加对账收敛；持有方仍独占写。持有方关闭后：`spawn_takeover_watcher()` 5s 节拍以 reset_bridge+bridge_init 探接管，Ready → Diag `readonly takeover available` + 状态推送 takeover_ready → 横幅内追加「以可写方式重新打开」钮 → 整页重载走正常可写加载（取现行接管机制可达的最简形态，不在只读会话内热切换数据面，避免双面状态机）。
- **呈现分流**：状态监听签名扩为 6 值（occ, ro, un, session_banner, readonly_source, takeover_ready）；只读横幅按来源分流文案——occupied 走专属键、dual 硬失败降级走既有 `storage.readonly_banner`（兼容模式），两态文案不串。五语各 +4 键（occupied_readonly_open / occupied_readonly_opening / readonly_open_banner / readonly_reload），五包齐平。

## 三、四维交代

- **实时性**：进入请求在等待节拍 250ms 内被消费；接管可用由 5s 看守事件驱动推送横幅钮，不靠用户刷新发现；只读期间持有方的后续保存不向本页推送（本页呈进入时刻的镜像副本，横幅文案已明示「最近保存的副本」——此为定案语义而非陈旧缺陷）。
- **准确性**：数据面与 B-5 镜像导出同源同字节（探针实证两路 fnv 逐值相等，见 §四）；write_blocked 记行带来源字段，occupied-open 与 posture 两源不混记；来源标记先行于 readonly 置位，记账无竞态窗口。
- **完整性**：零写以 IDB 指纹对账实证（meta+附件数+篇序内容指纹，进入前 == 两路写尝试后，逐值相等）；空镜像呈诚实空库不播种冒充；只读标签不置脏、不参与 reconcile，无串写/回填面。
- **可靠性**：9 闸单点写门 + sqlite 臂纵深闸双层；看守失败（Occupied/Failed/Unavailable）一律续守不误报接管；探针全程 pageerror 无 wasm trap；失败回落 = 镜像不可读时 load_mirror_state 返回 None → 空库数据面 + Diag 记行，不陷阻断死循环。

## 四、断言与探针账（本线定向，全绿）

- **cargo test -p moment-web（tree）**：129 passed / 0 failed（含新单测 `empty_library_json_is_settled_and_empty`）。
- **verify_rustweb ALL PASS**：新 §60 锁请求→消费→镜像进入三点、数据面必须 load_mirror_state 且落点段内禁 load_state、来源先行序、门面 9 闸计数、write_blocked 记名、看守三锚、空库数据面、main 呈现七锚、CSS 两类、五语四键；§54 普查随记行改名更新锚 + 只读三决策行入册（44 条双向对账过）；§59 未动且过。§8 wasm 预算按归因续加 16KiB → 4,565,273（tree 同机构建实测 4,553,251，较 B-5 终建 4,539,155 增 14,096，逐项归因本批代码）。
- **i18n 深检**：过（3 条 zh-TW 同值警告为多选线既存项、非本批键）。
- **探针 tests/probe_occupied_readonly.mjs（已注册 run_all）ALL PASS（21 项）**：R1 进入（阈值前钮缺席/阈值后 120.4s 在场、横幅专属文案、占用层卸载、呈现对账、Diag enter_readonly memos=3）；R2 零写负对照（编辑保存被拒 save err 新行 + write_blocked source=occupied-open、再导入无 IMPORT ok、IDB 指纹逐值相等、附件数不变）；R3 接管恢复（关持有页 → 看守探得 → 重开钮 → 重载后横幅/占用层皆缺席 → save_sync upserted 成功）。
- **邻位回归**：probe_occupied_mirror_export（b5 模式）ALL PASS——导出钮 120.4s 在场、下载 917B、指纹对账一致；其 EXPORT Diag fnv `0e7c241bd5508c58` 与本线 enter_readonly fnv **逐值相同**，两读面同源互证。
- **量法留账（探针侧两处改判，非应用缺陷）**：① 首跑手动漏传 BASE 参数、误打 tree 上别线 8096 服务器（有占用页无只读钮），改显式传 8931 后定分——run_all 自带服务传参、无此面；② R1 篇目量法：首页日期组折叠使 3 篇同日夹具呈 1 卡 +「展开 3 条」，直数 .list-item 恒 1——改判为呈现文本对账（首篇标题 + 组计数），与 Diag memos=3、R2 直读 IDB 指纹三方互证。

## 五、已知取舍（登记）

- 编辑入口可达、保存被门面挡（沿用既有 dual 只读姿态：常驻横幅即提示面，保存失败记 Diag save err）——二选一取与现行结构一致者，派单许可内。
- localStorage 侧 UI 偏好（语言/字号/天气缓存）与 idb::save_quarantine 加载期记账不属 persist 数据门面，与既有只读姿态同口径不设闸。
- 接管恢复走「提示重开（整页重载）」而非会话内热切换：现行接管路径即重载加载，热切换需双面状态机、风险大于收益，取派单许可的现行机制可达者。

## 六、提交账

`0b299f09` feat 落码 / `7c447def` test（§60+探针） / `95b335c1` §54 锚更新入册 / `5d5202fb` §8 预算续加 / `31262b44`、`c195b42b` 探针量法两改判 / 本报告。ls-remote 对账以推送回执为准。**待合流：全量 run_all 与生产部署归合流批；合流时注意 §一的血统提示。**

## 七、合流与部署回填（2026-12-03，Web 合流批二轮）

- 血统提示兑现：本批基点为一轮合流批后的生产尖 f018945f，`fix/b5-b8-prod` 已经一轮批核查为合流树祖先（合并笔 22b8ecb7），本批只取本线 4add0ddf 之上 7 笔增量，无 B-5/B-8 丢失。
- 合流冲突两处（`deploy/web-merge-batch2-20261203`）：① persist.rs——本线门面闸原挂 save_backup_delta，生产树已经 B-7 换代为 save_memo_delta，闸改挂继任入口（旧名不复活，保生产 §60 零残留判据）；② diag 清单 persist-dual 行按本线改判更新、一轮批 dualwatch 行保留。
- **§ 对账**：本线自带 §60 与生产 §60（B-7/B-1）撞号 → 改判 **§62**（判据不变、头注记沿革；节内 §59 引用同步为生产现行 §61）；闸计数合流改判 **9→10 入册**——B-7 新增 sqlite::save_memo_delta 纵深闸 +1、门面 delta 闸由 save_memo_delta 继任，写面覆盖口径不变。§61 的 open_readonly 零接线锚经核仍成立（守 storage 层 API，与本项镜像面不相干），未动。
- **§8 预算**：本线旧血统的 +16KiB 续加口径并入合流实测归因——合并 wasm 4,765,424 B，较一轮批实测 +14,163 B（与本线单线归因 +14,096 同量级互证），预算 4,753,689 → **4,770,073**。
- 全量：合流树 run_all 一次——cargo test 全绿、verify_rustweb ALL PASS（§55–§62）；本探针批量跑 4 红定因为测试随迁债（见下），随迁后单跑 ALL PASS（21 项口径不变）。
- **探针随迁（本批）**：① 前置导入确认改点「替换导入」副钮（P-05 双钮，primary 已是合并导入；原口径下导入未按替换完成、镜像 memos=9≠3 连带 R1 Diag 行红）；② R3 保存成功行 save_sync→save_memo（B-7 改名，persist.rs:2298 现行记行）。产品零改动。
- 部署：生产戳 **e54f17480d**，verify_live 主域 LIVE == ARCHIVE；线上复验 probe_occupied_readonly 直打生产域（结果见合流批二轮终局报告）。

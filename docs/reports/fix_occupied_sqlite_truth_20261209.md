# 占用改读 SQLite 真值（2026-12-09 用户裁定）


状态：证据 · 占用改读 SQLite 真值，第六合流随 1.0.0 合入；真机终判未报。
## 裁定与定因
> 结论状态：现行

纯 SQLite 默认（2026-12-08）后 IDB 镜像停更，IDB 只留
OPFS 不可用会话降级与 `?backend=idb` 救援。占用态两出口
（只读打开、导出数据副本）旧时经 `idb::load_mirror_state`
读停更的旧镜像：只读呈现、设置页统计与导出副本均为陈旧
数字/内容。遗留登记见
`fix_web_boot_perf_sqlite_default_20261208.md`「占用只读打
开读旧镜像……处置待裁定」；用户 2026-12-09 裁定占用改读
SQLite。

## 机制

SAHPool 同步句柄被持有标签独占，占用标签拿不到句柄；
OPFS 池文件为哈希名 + VFS 头布局，直读活文件另有撕裂读
风险，不作解析面。唯一写者即持有标签本身：

- 新模块 `rust/apps/web/src/occupied_snapshot.rs`：
  BroadcastChannel 传输 + JSON 协议（请求/应答带随机 id
  与池 id，三者全等才认应答；20s 超时与 Worker load_all
  RPC 同值）。协议纯函数单测含负对照（陈旧 id/异池/请求
  回声/异物消息一律不认）。
- 持有者供数（persist 单点判定）：SQLite 加载收口
  （load_all 成功或双空）置 `HOLDER_READY`；唯持有者应
  答，供数面 = `truth_snapshot`（Worker load_all 直读，
  无迁移/对账副作用）。异池请求不应答；持有者真值不可达
  显式拒绝。迁移回退 IDB/会话降级/只读落点不置持有者标
  记——其数据面非 SQLite 真值，供数即冒充。
- 只读打开：先请求快照（占用层保持呈现、钮忙碌态），得
  快照才置只读姿态进入；无应答/被拒递增失败序号（呈现
  复位忙碌 + 五语失败文案）并回占用等待，接管与重试两出
  口保留。绝不以旧镜像或空库冒充真值。
- 占用导出：`settings::export_occupied_snapshot` 改走同
  一快照单点；无应答为导出失败态（可重试），空库快照为
  专属空态（Ok(None)），两态不互冒充。附件字节仍在 IDB
  attachments 店、占用态可达，口径不变。
- 退役删除：`idb::load_mirror_state`、
  `settings::export_idb_mirror`、空镜像空库数据面
  `empty_library_json` 及镜像出口 CSS 类/信号名，grep
  零残留（verify §61/§62 改判锁）。OPFS 不可用降级与
  `?backend=idb` 救援路径未动。
- Diag 决策行：请求侧 `snapshot requested from holder
  (sqlite truth)` / `snapshot unavailable: holder did not
  respond` / `readonly_open aborted: no holder snapshot,
  staying occupied`；供数侧 `snapshot served memos=N
  fnv=…` / `snapshot refused: holder truth unavailable`；
  进入行 `enter_readonly source=occupied memos=N fnv=…
  via=holder-sqlite` 与供数行同 fnv 可对账。清单
  `diag_coverage.manifest` 同批登记。

## 数据四维

- 实时：应答时刻持有者 load_all 落盘真值（未保存编辑不
  在面内，横幅「最近保存的副本」口径不变）。
- 准确：真值单源为持有者 SQLite；池 id 双向核对防串库，
  应答 id 防陈旧串话。
- 完整：快照含回收中待删篇（与旧镜像导出同口径逐字），
  附件逐份探取计数以实取为准。
- 可靠：超时有界、失败回等待/失败态可重试、写门不变
  （门面 10 闸）、Diag 全决策记行。

## 验证

（实测数字见提交账：定向探针 probe_occupied_readonly /
probe_occupied_snapshot_export 毒镜像负对照、verify_rustweb
§61/§62 及相关组、cargo 单测。）

## 遗留

- 持有标签为旧版本（未装快照通道）或页被冻结/丢弃时，
  占用出口无应答：只读打开回占用等待、导出失败可重试；
  关闭持有标签走接管、刷新持有标签即恢复供数。此为诚实
  失败面，不回退陈旧镜像。
- 真机双标签终判未报（Chromium 探针口径不冒充真机）。

# Web 诊断决策覆盖：全量普查 + 补齐 + 普查锁（feat_web_diag_decision_coverage）

红线第 8 条的 Web 版，补原生诊断审计（audit_diag_decision_coverage）§六登记的 gap（Web 无 DD211 等价普查锁）。基线 feat/web-splash-rust-page 尖 b93fd60b；分支 feat/web-diag-decision-coverage；不合 main、不部署，部署由主线排序。

## 一、普查总表

三路只读普查（页面 / 数据 / 编辑器），逐项按两维分级：是否有决策层 Diag 记行（记决策与原因、非只记结果）、是否有检测路径（探针或 Diag 可检索场景）。

| 路 | 决策点 | proven | inferred | gap |
|---|---|---|---|---|
| 页面（首页/编辑/设置/图片/回收/诊断/开屏/救援） | 66 | — | — | — |
| 数据（persist/idb/backup/weather/share/imgsize/wiki/i18n 等） | 96 | — | — | — |
| 编辑器（dispatch/ops/hooks/cards/columns/export 等） | 68 | — | — | — |
| 合计 | 约 230 | 约 55 | 约 110 | 约 65 |

（三路明细分级以普查原表为准，上表合计为三路归并口径。）

gap 的结构分布（补齐的靶）：

- **守卫跳过无行**：种子三守卫只有命中行、导航早退、深链未命中、回收页定删/恢复早退、reconcile 五因跳过、writes_blocked 拒写、双写主写失败、migration_status RPC 失败被 Null 吞、两后端皆空——「该发生而没发生」在 Diag 里读不出断点，是最大一类。
- **竞态弃置静默**：离页代际弃置（TRANS）、BlobMedia 代际弃置、export 面板代际弃置两处、toast 计时弃置、封面派生代际弃置。
- **终局不可分**：首页封面派生三层（清单类型/字节/重试）零 Diag；开屏 timeline 三路同锚无 reason；天气缓存弃置四因不分；FocusAtMount 撤防四因不分（JS 桥内）。
- **桥内决策无回传**：editor.js 内聚焦重试耗尽、拖拽拾起仲裁否决、卡片加图门禁拦截路——Rust 侧收不到 op 即无痕。
- **实缺陷两处**（普查顺带抓出）：救援层 backend 开关条目永不折入 Diag、且其存在可致整表被静默清除；repair 失败全吞却无条件声称已清（假阳性回执）。
- **Diag 本体**：日志环超限丢行静默、init 存量坏值静默丢弃。

## 二、补齐账

统一手法：决策点原位记行、记因分项；高频路径以 log_once 按键去重或「变更才记」，稳态零新增行；不改任何行为时序与守卫条件。git diff 实测新增 diag/mnNote 调用点约 110 处，涉及 26 个源文件。

- **persist.rs**：拒写单点记 `write blocked: readonly={} unavailable={}`（按姿态组合 log_once）；reconcile 跳过记因 `reconcile skipped: {not-dual|readonly|unavailable|session-aligned|session-idb-only}`；序列化/RPC 失败 warn；migration_status RPC 失败 warn 并注明回落口径；两后端皆空记 `load decision: both backends empty`。
- **idb.rs**：改名两支（无 stores 跳过 / 已提交只删旧库）、has_library_data 开库失败、save_all 拒绝、顺序表外条目附后，各记一行。
- **weather.rs**：缓存弃置记 `cache discard reason={parse|version|lang|ttl|field}`；在飞跳过；和风 now/temp 缺失回落彩云；城市反查失败回落 IP 城市。
- **i18n.rs**：缺键回落 log_once；缓存包解析失败；apply 失败记行收口 apply_lang 单点（LanguageView 调用方原同锚行已去重，防双写）。
- **share.rs / backup.rs**：下载失败因收口五因（no window / no document / object url / anchor / blob）；分享构件失败；分享失败回落下载；导入取回为空记行。
- **imgsize.rs / blocks.rs**：尺寸缓存满清表、缓存坏值、解析失败抽样记行（每 20 次，与既有成功抽样同口径，新增 note_parse_failed 并接 ops/blocks 两消费点）；Blob 构 URL 失败、代际弃置；MD 链接/图片白名单拦截记行（safe_* 本体在 moment-core 无 Diag 依赖，记行落消费点）。
- **list.rs（首页封面）**：终局三因记行 `cover stop {fid}: …`（清单类型非图 / 无类型且字节缺失 / 重试 5 次耗尽）+ 代际弃置 + 「有候选无封面」行（该函数有宿主单测，记行加 wasm cfg 守卫，宿主口径不变）。
- **main.rs**：种子三守卫跳过记因（与命中行同位、调用点记行不入被测纯函数）；导航早退 log_once；离页代际弃置两路；深链未命中；同语言跳过。
- **recycle.rs / settings.rs**：定删/恢复跳过分因、附件回收两跳过支；toast 计时弃置；导出清单解析失败回落记行。
- **diag.rs（本体三处）**：日志环超限改记账（丢弃后尾补 WARN 行 `cap: dropped N oldest lines`，总量恒 ≤2000）；init 存量日志/归档坏值记账行；救援折入扩围——backend/watchdog/panel 三类条目新增折行，repair 行带条目 outcome/sw/caches 字段（旧条目无字段保持原文，probe_rescue 既有断言前缀不变）。此项同时修掉「backend 条目致整表静默清除」的实缺陷。
- **gen-index shell_js.rs（救援层本体）**：repairBoot 逐面记 swState/cacheState、条目带真实 outcome（ok/partial）——修掉无条件声称已清的假阳性；看门狗出条/关条/恢复各落一条 watchdog 条目；`?rescue=1` 落 panel 条目。index.html 已由生成器 --apply 再生（§51 生成溯源逐字节对账绿）。
- **splash.rs**：timeline 收敛路加 reason 分项 `{reduced|anim|mirror|noel}`（JS 回送带路标、Rust 解析记行）；§51 锁的旧字面同步改判为两条新字面（判据等强，见锁账）。
- **editor/dispatch.rs**：状态 op 变更记行（slash 开/关/链接表单、select/clearSelect、cardMenuHide 变更才记；focusBlock/blurBlock 按块 log_once）；新增 diagNote op 收口 JS 回传（`js note: …`）。
- **editor/js/editor.js**：新增 __mnNote 决策回传口（与 mnErr 同口径：本代桥内同 note 只报一次、绝不抛、清理时置 null）；四处落点——聚焦重试耗尽、MD 落点守卫撤防（reason={keydown|pointerdown|composition|focus-other|replace|cleanup}）、拖拽仲裁否决两因、卡片加图门禁拦截（常态点图面，只记行不改落点）。
- **editor/ops.rs**：撤销/重做空栈与分叉记行、快照解析失败 warn；媒体前置弃置链逐点记行（无请求 log_once、环境面缺失 warn）；换图/画廊目标块消失、槽位越界、无 items 形各 warn（字节已存而弃置从此可对账）。
- **editor/export.rs / editor.rs（columns）**：导出面板代际弃置两处记行；双栏分界三路记行落渲染单点 `columns boundary={} via={anchor|anchor-dead-canonical|canonical-unanchored|flow-canonical}`（log_once 按来源+分界去重；columns.rs 纯函数有宿主单测，不在函数内记行）。
- **editor/hooks**：focus_req/dom_set 消费成败（JS 回送 1/0，成功按块 log_once、失败 warn）；cards_fx 补拉扫描汇总行（spawned/跳过分因）与重试跳过两因；slash 行内/链接落点目标消失 warn。
- **warmup.rs / wiki.rs / errbadge.rs**：空闲等待失败与回落支（rIC vs 延时）分项；wiki 目标全跳过（源含 `[[` 而提取为零）与命中分离；徽章溢出丢弃带 kind/message 记行。

**只登记不落码（定性）**：imgzoom.rs 纯几何守卫群（宿主单测 10 例锁逻辑，无 Diag 检测路径为已知边界）；model.rs 纯函数群、render 呈现分流、title.rs 截断呈现（决策在 title_controller）、sheets save_sheet_text 逐键不记（高频输入有意设计）、timeutil/icons/splash_art/hooks mod 与 sheets_state（无决策点）——全部入清单以空锚 + 定性注登记。

## 三、锁账（§53）

- 清单：`rust/apps/web/diag_coverage.manifest`（独立文件，44 条；五段式：模块 | 源文件 | decision 锚 | 检测路径 | 定性注），形态参照原生 MomentDiagCoverage/DD211。
- 锁：`scripts/verify_rustweb.sh` 新增 **§53**，双向对账四则：(i) 每锚在所列源文件实存（{} 占位通配）；(ii) 检测路径真实——probe 须在 tests/ 实存且读 Diag 或含本条锚、diag:TAG 须在所列文件实存该 TAG 调用；(iii) 反向全覆盖——src 下每个 .rs/.js 必须被清单认领；(iv) 空锚行必有定性注。
- 检测路径：既有探针登记复用 10 只（storage_mode / idb_split / rescue / splash_replica / recycle_bin / lightbox / backup_fresh / weather / pages_settings / undo_granularity / card_menu / title_geom / bridge 系等）+ diag:TAG 检索场景 + 新增最小探针 `tests/probe_diag_decision_coverage.mjs`（深链未命中 / 开屏 reason / 同语言跳过三靶）。
- **负对照四项实测各恰红**（变异后 §53 单红对应条目、恢复即绿）：① 代码内锚改名（persist `reconcile skipped:` → 改名）；② 记行字面改名（`write blocked:`）；③ 整行删除记行（recycle reclaim 行 sed 删除）；④ 清单指向不存在探针（probe_does_not_exist.mjs）。
- §51 同步改判：timeline 旧字面 `"phase timeline t={}"` 退役，改锁两条新字面（reason=reduced 直记 + reason={via} 回送），沿革注已入脚本。

## 四、验证账

- `cargo check -p moment-web` 过（警告均为存量）；`cargo test -p moment-web` **120 全过**（含 cover_source 宿主单测——记行 wasm cfg 守卫有效）。
- `verify_rustweb.sh` 全量：**202 项 ✓、仅 §8 一红**（见未收口 1）。
- 探针（本机 headless）：probe_rescue **ALL PASS**（含新折入的 repair 回执断言）；新探针 B 靶（开屏 reason=anim）实测命中；基线差分——同环境基线 Diag 15 行 vs 本线 17 行，差异恰为本线新增行（IDB 改名行、warmup 回落支行、timeline reason 形态），其余逐行一致。
- 环境限定（差分定性，非本线回归）：本机 headless 下 load_state 不收敛（基线 b93fd60b 同环境同现象、Diag 止于 pool resolved），新探针 A/C 靶与 probe_storage_mode（WebKit 本机缺 libEGL 起不来，两构建同）无法在本机走完；probe_splash_replica 本机 14 红、基线同 14 红且集合逐项一致。按既有测试分工，load 门控探针的全量复跑归 tree/box，真机终判不在本线。

## 五、四维交代

- **实时性**：全部记行与决策同点同步落，无新增异步通道、轮询或 TTL；Diag 仍是事件驱动即时收敛。
- **准确性**：记行记决策因而非结果冒充——跳过必带因（五因/四因分项）、弃置必带代际号、救援 repair 回执改为逐面真实 outcome（修掉假阳性）；log_once 键含姿态/块 id/分界值，呈当前真值不呈旧。
- **完整性**：§53 双向对账保证「清单有的代码必有、代码有的文件必被认领」，无孤儿条目；Diag 环丢行从静默改显式记账行，总量恒 ≤2000 不外加。
- **可靠性**：记行不改变任何守卫条件与行为时序（全部原位追加）；JS 回传口绝不抛、失败静默（与 mnErr 同口径）；热路径防刷屏三制——log_once 按键去重（焦点/分界/导航）、变更才记（状态 op）、抽样记行（解析失败每 20 次，与既有成功抽样同口径）；稳态运行每会话每键至多一行，日志环不被决策行挤占。

## 六、未收口项

1. **§8 wasm 预算超限（待主线裁）**：同口径归因实测——基线 b93fd60b wasm 4,364,300 B（预算 4,385,049 B、余量 20,749 B）；本线 4,403,487 B，增量 +39,187 B（约 110 处决策记行的格式串与格式化代码），超预算 **18,438 B**。按派单口径如实报数、不擅自抬预算；verify 其余 202 项全绿。
2. **imgzoom 无 Diag 检测路径**：守卫群由宿主单测锁逻辑，清单已登记为已知边界；如需 Diag 化须在 ImagePage 宿主侧另立小线。
3. **load 门控探针待复跑**：新探针 A/C 靶、probe_storage_mode 等需在 tree/box 或真机环境复跑确认（本机环境限制见验证账）。
4. **diagNote 去重口径**：JS 侧 mnNoteSeen 为本代桥内一次性（与 mnErr 同口径），同 note 跨挂载会重报一次——属预期形态，登记备查。

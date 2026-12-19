# fix_music_card_hydrate — 音乐卡恒卡骨架全面排查 + 根治

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 现象：备忘 demo_music「最近在听的歌」全部 4 张 musicCard（dm3/dm5/dm7/dm9）在原生端恒显骨架、永不落定（非报错态）。
- 基线：main 418daec（0.9.75）；分支 fix/music-card-hydrate（worktree Moment-musiccard）。
- 证据分级：proven = 源码实读 / 活探实测 / 测试实跑；inferred = 两 proven 事实衔接推论；unknown = 本线未取证。

## 一、四问定因

### 1. 补拉路径存否（proven）

原生解析链与打开补拉段都存在，坏在补拉谓词：

- 解析链：`EditorModel.startResolveCard` → `fetchLinkMeta`（GET `https://mynote.overtrees.workers.dev/meta?url=…`，与 Web/原版同一 Worker 同一端点）→ title 非空写 meta + status=ready，否则 meta=null + status=error，写后 `scheduleSave()` 落盘。
- 打开补拉段：`EditorModel.init(item:library:)` 内有 hydrate 段，但旧谓词为「type ∈ {musicCard, link-card} 且 url 非空且 **status ∉ {ready, input, loading}**」——把 `loading` 整类当作「已在拉取中」排除。
- Web 谓词（rust/apps/web/src/editor/hooks/cards_fx.rs `use_card_hydrate`）：跳过仅限 `has_title && status != "loading"`；原版（归档 editor.js:959）：`(!n.meta || n.status === 'loading')`。两端一致：**loading 正是补拉对象**。
- 种子四卡恰为 meta=null + status=loading（MomentLibrary.swift `demoSeedMemos` 2766–2790 行，url 逐字在位），被原生谓词永久排除，而设备上没有任何进程真的在拉它们 → 永不达解析。

### 2. 端点与链接健康（proven，活探 2026-11-29）

共享 Worker `/meta` 对 4 条种子 URL 逐条活探，全 HTTP 200、title 与预期逐一相符：

| 卡 | 平台 | 结果 title / subtitle | 耗时 |
|---|---|---|---|
| dm3 | QQ 音乐短链 c6.y.qq.com | Arrows / She Her Her Hers | 15.6s |
| dm5 | Apple Music | 月亮代表谁的心 / 陶喆 | 1.2s |
| dm7 | 网易云短链 163cn.tv | Our Own Summer / 黑裙子 | 3.5s |
| dm9 | Spotify | My Jinji / 落日飛車 Sunset Rollercoaster | 1.5s |

结论：端点未死、短链未死、「app 没拉」是唯一病灶。附带定因一条：原生 `fetchLinkMeta` 超时为 10s，短于 dm3 实测 15.6s，原版 `fetchLinkMeta` 口径为 20s（归档 runtime.js AbortController）——即使谓词修好，dm3 在原生仍会被超时误判 error。本批一并对齐 20s。

### 3. 状态机与骨架永恒机制（proven）

- 面型派生单点 `CardFace.derive`（MomentBlockKind.swift）：musicCard + status=loading → `.skeleton`；status=error 且 url 非空 → `.errorCard`（图标 + URL + 重试钮，既有口径）；有 meta.title → `.readyCard`。
- `startResolveCard` 的迁移完备：成功 → ready；失败（传输错 / 非 2xx / meta 无 title）→ error + meta=null，均为终态且可达。error 不在旧排除集内，重开会再补拉、面内亦有重试钮——**失败态本身不是永恒陷阱**。
- 永恒骨架的唯一入口 = status 停在 loading 且无人拉。除种子外同型风险面已全查（proven）：四条写路都在发起拉取前先把 loading 落盘（紧随 scheduleSave）——输入提交（EditorModel submitMusicInput）、粘贴成卡（pasteCard）、设置页改 URL（MomentEditorView 保存支）、错误卡重试钮（MomentBlockViews）。拉取途中 app 被杀/被系统终止，盘上即留 loading 而无在途进程，旧谓词下与种子同型永死。
- 「在途」区分口径：真在途只存在于本会话内的 Task；init 补拉是开篇快照、每开篇只跑一趟，不存在与存量 loading 的混淆。故根治落在谓词单点：**打开时凡 loading 一律视为待拉**（与 Web 逐项等价），不在卡面打补丁。

### 4. 字段保全（proven 源码级；设备 updatedAt 衔接 inferred）

- 桥盲区证伪：桥 notes_get 只序列化 attrs、不出 url/meta/status 兄弟字段，是桥读口径，非设备丢字段。设备文档源头（原生种子 `demoSeedMemos`）四卡 url/meta/status 完好。
- 保全链逐环实读：`BlockState.node` 为原始节点字典 → `flushedNode()` 对原子块整典直回（仅文本/列表块重组 children）→ `Library.persist` 整 memo JSONSerialization → FFI `upsert_memo_json` 经 core `Node` 类型化模型（url/status/meta 均为模型一等字段，未知键不透传但三字段在模型内）→ `list_memos_json` 读回。归一通道（migrate normalize）仅在导入路径且对字符串型 url/status 不动。
- meta 的 null 与键缺失等价（模型 Option 承载、消费面 `as? [String: Any] ?? [:]` 同读），往返只许两形、不得变成他值——已由新增 FFI 测试逐字段锁（见三）。
- 打开 demo_music 时 updatedAt 被刷新之因：末块 dm9 为 musicCard（trailEnd 原子块），init 按 Web 同口径物化尾随空段并异步 scheduleSave——是真实文档变更（补一空段）而非无谓回写；该回写经 flushedNode 逐字保全卡字段。（设备侧 20:19:56 的 updatedAt 实测由主线桥读得，与此机制衔接为 inferred。）

## 二、双端分叉结论

**原生独坏（proven）**：Web 谓词正确、共享端点活探健康，Web 打开 demo_music 时四卡应逐卡落定；原生谓词独排 loading，故独坏。Web 生产实页本线未做浏览器实测（结论由代码谓词 + 端点活探双证支撑，等级 inferred-strong），Web 侧无需改动。

Diag 词形附注：旧打点为 `CARD resolve …` / `CARD music input resolve …`，无 MUSIC 词头，故真机全量搜 MUSIC 零命中——音乐路径在日志里不可见，本身违反模块打点红线，本批补齐。

## 三、根治落码清单（按层分笔）

1. **原生机制层**（MomentEditorModel.swift）：
   - init 补拉谓词改为 Web 等价式：跳过仅限「meta.title 非空且 status ≠ loading」；旧排除集 `["ready","input","loading"]` 零残留。
   - 补拉命中音乐卡时打 `MUSIC hydrate memo=<id> pending=<n> ids=…`。
   - `startResolveCard` 音乐卡全链打点：`MUSIC resolve start <id> platform=<p> from=<status>`、落定 `MUSIC resolve <id> platform=<p> <from>-><to> ms=<耗时> title=<t>`、竞态放弃 `MUSIC resolve <id> abort reason=url-changed`；新增 `musicPlatformTag`（netease/qq/apple/spotify/other，域名集与 musicHosts 同源）。既有 CARD 行不动（Web 对账口径）。
   - `fetchLinkMeta`：超时 10s → 20s 对齐原版；失败三因分立打点（transport error / http <code> / bad json），不再静默回 nil。
   - 失败落点沿用既有 errorCard 形态（图标 + URL + 重试钮），无新呈现口径；落定即经既有 scheduleSave 落盘缓存，ready 卡重开被谓词跳过、不重复拉。
2. **core 保全锁**（rust/crates/ffi/src/lib.rs 测试）：`music_card_fields_roundtrip_through_upsert_and_list`——含 loading+meta null 与 ready+完整 meta 两卡的备忘经写入→读回→整篇再覆写→再读回两次往返，url/status/meta 逐字段断言。
3. **verify 新组**（verify_ios.sh [116] MC116）：锁谓词等价式在位、旧排除集零残留、MUSIC 全链打点、超时 20s、失败三因、平台标四类；ALL PASS 清单添 [116]。

## 四、断言与负对照（实跑账）

- MC116 对改后文件 OK；对基线（418daec）同文件恰红（14 项缺失逐项列明）。三负对照各恰红：谓词回植旧排除式 → 红（predicate + residue 两项）；超时改回 10 → 红（timeout 两项）；摘 `MUSIC resolve start` 行 → 红（fragment 一项）。
- FFI 新测试实跑通过；`cargo test -p moment-ffi -p moment-core` 全过（62+10+3+22+12+10+4+4+4 等组零失败）。
- `swiftc -parse MomentEditorModel.swift` 通过。
- verify_ios.sh 双跑对基线：基线 852 ✓ / 1 ✗（ipa 陈旧，环境项）；改后在同产物在位条件下 854 ✓ / 0 ✗——差集仅 +MC116 一条与 ipa 新鲜度行（产物拷贝 mtime 所致），**除预期外零新红**。棘轮未动（PD73 只计 [73] 组前存量，新组在其后不入账；本组为派生普查形态、无弱断言增量）。

## 五、待真机复验项（未冒充已验）

本修复未入任何已装机包（现装机 0.9.75 仍为旧谓词），桥端无法验证修复本身。随下一组版装机后按序复验：

1. 桥 editor_open demo_music → Diag 应见 `MUSIC hydrate memo=demo_music pending=4` 与四条 `MUSIC resolve … ->ready`（dm3 的 ms 可能 >10000，20s 内落定即可）。
2. notes_get / 重开复核：四卡 status=ready、meta.title 与活探表逐一相符；落盘后再次打开应无 MUSIC hydrate 行（ready 已跳过、不重复拉）。
3. 杀进程复验同型项：任一卡拉取途中强杀 app，重开应被补拉落定（loading 视为待拉），不再永卡骨架。

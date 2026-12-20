# Moment（此刻）架构设计 — Rust 版结构与流向

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-16
> 定位：Rust 版结构与流向：运行单元、数据怎么流、模块边界在哪；不写工程规矩与 UI 口径。
> 事实源：系统结构与模块接缝以本文为准；更新触发：运行单元、数据流或模块边界变更时。

**本文目录**：

- [一、总体架构](#一总体架构)
- [二、代码结构](#二代码结构)
- [三、数据架构](#三数据架构)
- [四、编辑器架构](#四编辑器架构)
- [五、构建与部署链](#五构建与部署链)
- [六、扩展接缝](#六扩展接缝)



本文件只讲**结构与流向**：系统由哪些单元组成、数据怎么流动、模块边界在哪。
工程规矩见 [`DEVELOPMENT.md`](./DEVELOPMENT.md)，UI/UX 口径见
[`DESIGN.md`](./DESIGN.md)，踩坑记录见 [`DEVELOPMENT.md`](./DEVELOPMENT.md) 第六章教训沉淀，
项目一览见 [`CONTEXT.md`](./CONTEXT.md)。

**本文边界**：运行单元、模块地图与存储落点以 Web 实现为主体；
文档模型与迁移通道属共用 core（同治，两端同源）。原生侧结构
条目（文本层游程化、导出链、落盘态账本）记在第三、四节对应
小节；原生宿主结构与 FFI 接缝的流程面见
[`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第三章。

## 一、总体架构

### 形态：scheme-B（Rust Core + Dioxus DOM Web）

应用分两层：**纯逻辑层**（文档模型、迁移、备份、公式渲染、存储同步，
平台无关的 Rust 代码）与**宿主层**（Dioxus DOM Web 应用，跑在浏览器里，
经 wasm 执行）。编辑器的文本编辑面用浏览器原生 contenteditable 承载，
不走 canvas/GL 绘制——这是拼音组合输入与 WebKit 视口行为两条硬约束
共同决定的形态。

历史结论一句带过：Flutter 路线已于 2026-11-21 退场（代码保留未动），
Slint Web 因继承 canvas 层在 WebKit 下的裁剪问题被否决；
原生移动 UI 框架至今未定（见第六节接缝）。细节见
[`DEVELOPMENT.md`](./DEVELOPMENT.md) 第六章教训沉淀 与 `docs/reports/v0.9.md`。

### 运行单元全景

线上运行时由四个相互独立的单元组成，职责边界如下：

```
┌─ 页面主线程 ─────────────────────────────────────────────┐
│ Dioxus 应用 (rust/apps/web, wasm)                        │
│ 列表 / 编辑器 / 设置 / Diag 等全部页面与状态              │
│ persist 门面：存储消费的唯一入口                          │
└──┬───────────────┬──────────────────────┬────────────────┘
   │ postMessage   │ IndexedDB 直连        │ localStorage
   │ RPC           │ (idb.rs)              │ (偏好/Diag/语言包缓存)
   ▼               ▼                      ▼
┌─ 存储 Worker ─┐ ┌─ IDB: moment-web v2 ┐ ┌─ OPFS (SAHPool) ┐
│ Dedicated     │ │ kv / memos /        │ │ SQLite 库文件    │
│ Worker        │ │ attachments 三店    │ │ 池目录 .opfs-    │
│ 唯一持有      │ └─────────────────────┘ │ sahpool*         │
│ SAHPool+SQLite│                         └──────────────────┘
└───────────────┘
外壳层（不依赖 Dioxus 是否存活）：
  Service Worker (sw.js) —— 离线缓存与版本换代
  救援层 (index.html 内联脚本) —— 看门狗、救援面板、SW 更新条
```

- **页面主线程**：Dioxus 应用本体。负责全部 UI、编辑器宿主、
  数据加载编排与 persist 门面。主线程**不链接 SQLite**：
  `moment-web` 的依赖里没有 storage crate，SQLite 只经 RPC 触达。
- **存储 Worker**（`rust/apps/storage-worker`）：Dedicated Worker，
  是 SAHPool 同步访问句柄的唯一持有者（该 API 只存在于 Worker），
  因此 SQLite 本体必须住在这里。主线程与它之间只有一条
  postMessage RPC 通道：请求 `{id, cmd, payload}` → 响应
  `{id, ok, result|error}`，result 以 JSON 字符串过桥
  （哈希等大整数以字符串形态传递，避免 JS 数字精度丢失）。
  分发胶水在 `storage-worker/web/worker.js`（23 行），命令实现在
  其 `src/lib.rs`：init / migration_status / migrate / load_all /
  save_sync / import_library / save_manifest / memo_hashes /
  search / stats 等。
- **Service Worker**（`rust/apps/web/sw.js`）：离线缓存。
  版本戳 = 主 wasm 的 md5 前 10 位，构建时由 build.sh 戳入；
  核心资产清单 CORE 与戳同代换版（SQLite 构建时含三条
  存储 Worker 资产）。有新版只出底部提示条，用户点击才
  reload 接管，不强更。
- **救援层**（`rust/apps/web/index.html` 内联脚本）：与 Dioxus
  应用**解耦**——应用起不来时它仍能工作。每次加载写一份状态
  快照（localStorage `moment_rescue_log_v1`，只记元数据，
  应用启动后 drain 折入 Diag）；12 秒看门狗未见应用就绪信号
  则出救援条；`?rescue=1` 直达救援面板。面板可导出诊断、
  做「修复启动」（只注销 SW + 清 Cache Storage，**绝不动
  IDB / localStorage / OPFS 数据**），并含存储后端开关行
  （改 `moment_backend_v1` 后重载生效，见第三节）。

## 二、代码结构

### workspace 与依赖方向

```
rust/Cargo.toml (workspace: core, storage, apps/web)
  crates/core        moment-core        纯逻辑，零平台依赖
  crates/storage     moment-storage     依赖 core
  apps/web           moment-web         依赖 core（不依赖 storage）
  apps/storage-worker 独立 workspace    依赖 storage + core
```

- **core**（`rust/crates/core`）：只依赖 serde / serde_json /
  chrono / zip，原生与 wasm 双目标同码可编译。模块：
  `model`（文档模型）、`migrate`（迁移通道）、`backup` +
  `backup_zip`（备份包模型与 ZIP 读写）、`inline_editor` /
  `inline_html`（DOM 行内 HTML ⇄ 模型节点的转换桥）、
  `mathml`（纯 Rust TeX→MathML 公式渲染，无 KaTeX JS）。
  2026-12-07 Phase 3 文本下沉再入四模块：`preview`
  （列表摘要 Markdown 剥除 + 标签区间）、`fmt`（计数/
  字节紧缩格式）、`export_text`（导出文件名/去重/
  合并与 MD 转义）、`text_rules`（附件判图、斜杠
  高亮分段）——双端文本规则单源，Web 直调 core、
  iOS 经 `crates/ffi` UniFFI 导出面消费（现 94 项，Phase 4 回收四函数 +4、
  Phase 3b A4 wiki +2、A5 任务翻转 +1、A6 天气八+导出五 +13、ios_sync
  入店 +1、摘要回退 +1 至 74，导出整链 MD +1/斜杠 +2/HTML 块模板十三 +13 至 90，
  任务36 流式文件面 +2、未解析音乐骨架判定+模板 +2 至 94，checksum
  契约见 `docs/WORKFLOW.md` 4.4）。2026-12-08
  Phase 3b 再入 `wiki`（链接解析/剥除/键归一/反链与导航派生/源指纹）与
  `weather`（skycon 键表/英转中表/和风 lang/城市合成/彩云·和风·ipapi
  解析单源，网络/定位/key 留平台）；导出整链可达件（ZIP/行内包裹/引用
  前缀/MD 拼装尾规/卡链收紧）同批下沉；导出整链合流批 MD 整链下沉
  `export_md`、HTML 块臂等价模板下沉 `export_html`、ZIP 取 STORED 确定
  性口径统一 `build_zip`（分叉参数承接、卡臂冻结登记，账见
  `docs/reports/v0.9.md`）。
- **storage**（`rust/crates/storage`）：`Store` 封装 rusqlite
  连接与库操作——差量同步 `sync_library`、整库替换
  `replace_library`、归一重跑 `renormalize_library`（带
  `NORMALIZE_VERSION` 版本戳）、逐篇哈希 `memo_hashes`
  （FNV-1a 64）、FTS5 trigram 全文检索。SQLite 后端按目标
  分流：原生走 bundled C 构建，wasm 走 ffi-sqlite-wasm-rs。
- **storage-worker 独立 workspace 的理由**：sqlite-wasm-vfs 等
  wasm 专用依赖在原生 target 不可编译，进主 workspace 会
  污染 `cargo test --workspace` 的原生门禁，故自成一仓
  （其 Cargo.toml 注释在案）。
- **web**（`rust/apps/web`，包名 `moment-web`）：Dioxus 0.7。
  对 SQLite 的访问只经 RPC（见第一节），crate 依赖面只有
  core + dioxus + web-sys / wasm-bindgen 一族。

### web 模块地图（`rust/apps/web/src/`）

| 模块 | 职责 |
|---|---|
| `main.rs` | App 外壳：页面栈导航 `Nav`（go / go_back 单一过渡机制）、种子数据、根背景派生、启动编排（panic 钩与 Diag drain 在此装配） |
| `list.rs` | 列表页：分组 / 排序 / 置顶 / 封面派生 / 行组件 |
| `editor.rs` + `editor/` | 编辑器主体与子模块（见第四节） |
| `blocks.rs` | 块只读渲染（列表/阅读态与编辑器共用同一套块呈现） |
| `settings.rs` | 设置页与备份页、导入/导出处理 |
| `backup.rs` | 备份 provider 边界（见第六节） |
| `persist.rs` | 持久层门面：后端三态、双写、对账、降级（见第三节） |
| `idb.rs` | IndexedDB 直连层：v2 三店结构与分条读写 |
| `diag.rs` | 诊断日志（见第四节末） |
| `i18n.rs` | 语言包加载与 t()/tf() 查表 |
| `weather.rs` | 天气子系统（和风主用、彩云兜底，缓存 30 分钟） |
| `wiki.rs` | Wiki 平台适配（Diag 留痕/预热入口；纯逻辑单源在 core `wiki`） |
| `icons.rs` | 全仓 UI 图标的唯一出处 |
| `imgsize.rs` | 图片自然尺寸解析与几何预留 |
| `failtoast.rs` | 失败 toast 通道（单槽瞬时条、约 4 秒自动消失，失败经此呈现；Diag FAILTOAST 行留痕） |
| `warmup.rs` | 冷开预热（把编辑器首次执行的纯路径成本提前付掉） |

### 样式与语言包的装载形态

- **样式**：`styles/` 四文件 tokens → base → editor → panels，
  由 main.rs 以 `include_str!` 按此序拼接成一份全局样式表；
  拼接序即级联序，错位会静默改变优先级（verify 第 2 节锁）。
- **语言包**：五包在 `lang/`。zh-CN 内嵌进二进制作兜底；
  其余包选中时才从 `./lang/<code>.json` 拉取、缓存进
  localStorage 后立即应用，再后台刷新。缺失键回退 zh-CN，
  再回退键名本身。五包键集与占位符集合必须齐平
  （verify 第 1、7 节锁）。

## 三、数据架构

### 文档模型

`core::model`：备忘 `Memo { id, title, doc: Vec<Node>, pinned,
createdAt, updatedAt, layout: MemoLayout, … }`；节点 `Node`
的扩展字段收敛为类型化的 `Attrs` 结构（不再透传散装
JSON）。块形约定（attrs 各字段的落点、段落形态承载
代码/列表/Callout 等）见 [`DEVELOPMENT.md`](./DEVELOPMENT.md)
第二节，此处不重复。

### 存储门面与三态后端

`persist.rs` 是全应用唯一的存储消费面，模块头注即口径表。
后端形态 `Backend { Idb, Dual, Sqlite }`，启动时解析一次、
运行中不变（切换靠重启）：

```
解析序：URL ?backend= ＞ localStorage moment_backend_v1 ＞ 构建默认
  - 带 sqlite-backend feature 的构建（生产）：默认 Sqlite
    （2026-12-08 用户裁定提前切换纯 SQLite 默认）
  - 无 feature 的构建：恒 Idb（Worker 后端不存在）
```

各形态语义：

- **Idb**：纯 IDB 分条读写。
- **Sqlite**（现行默认）：SQLite 单写，停 IDB 镜像写与
  冷启备忘对账（附件孤儿回收仍异步跑）；IDB 只留 OPFS
  不可用时的会话级降级与 `?backend=idb` 救援入口
  （旧镜像冻结不再更新、回滚只能拿旧数据）。
- **Dual**（仅显式值可达）：SQLite 主写 + IDB 差量镜像，
  冷启对账收敛（见下）；观察期已结束、计数停计。

消费面 → 落点（sqlite 现行默认下）：

| 操作 | 主写 | 备注 |
|---|---|---|
| `load_state` | Worker `load_all`（迁移编排后） | — |
| `save_backup_delta` | Worker `save_sync` | 单写，不落 IDB 镜像 |
| `save_backup_full` | Worker `save_sync` | 单写，不落 IDB 镜像 |
| `save_all`（导入） | Worker `import_library` | 单事务全量替换 |
| `save_manifest` | Worker meta | 单写 |
| 附件 put/get | — | 恒走 IDB attachments 店（两形态同） |

### SAHPool / OPFS 落点与池解析

SQLite 库文件住在 OPFS 的 SAHPool 池目录下。池身份按
浏览器分区隔离：主线程先解析池指纹（localStorage
`moment_pool_v1`，缺失时先查 IDB 存量、有存量回退默认池、
无存量才铸新指纹，临界区以 Web Locks 串行化），经 init
载荷下传 Worker。默认池走**先探后用**：依次探现网池目录
`.opfs-sahpool-default` 与 crate 默认池 `.opfs-sahpool`，
先探到有库者即认领（零整库再迁移），Diag 记实际目录名。
非默认指纹池目录为 `.opfs-sahpool-<指纹>`。

install 失败按步位结构化分类（Worker 按 `OpfsSAHError`
变体回 step + DOMException name/message）：只有
createSyncAccessHandle 步（handle）是真锁冲突 → Occupied；
其余步位一律 Unavailable。分流形态：

- **Occupied**：出占用阻断页等待接管（对方释放后重建
  Worker 再 install 自动接管），零写入。
- **Unavailable + Dual**：进会话级 IDB 降级
  （`SESSION_IDB_ONLY` 会话内标记、不落盘）——本会话全量
  走 IDB 读写 + 常驻横幅明示；进入时在 IDB kv 落
  `session_fallback_ts` 时间戳，日后冷启 SQLite 恢复且
  标记新于库戳时，先 replace 式再迁移（IDB→SQLite）
  再直读，清标记。隐私会话（OPFS 被 WebKit 政策性禁用）
  是此路的典型触发场景。
- **Unavailable + Sqlite**：落会话级 IDB 降级续跑并
  常驻横幅明示（旧阻断姿态已退役为不可达防御面）；
  降级期写入经标记在 SQLite 恢复后冷启再迁移。

### 双写与冷启对账（dual 显式形态保留机制）

现行默认 sqlite 不走双写；以下为 dual 显式形态的保留
机制。dual 保存的顺序不变量：Worker `save_sync` 先提交，
成功后把同一组 upserted/deleted 的 id 集合交给 IDB
分条 delta 写落镜像。镜像失败**不**让编辑保存报错——
置 mirror-dirty 标记 + Diag warn 行，一致性由冷启对账
兜底。对账在列表首绘后异步执行：Worker `memo_hashes`
（逐篇 FNV-1a 64、十进制字符串回传）对 IDB 组装读逐篇
重序列化哈希，**以 SQLite 为准单向收敛** IDB，结果记
Diag reconcile 行。观察期已于 2026-12-08 由用户裁定
提前结束（出口判据未达成即切纯 SQLite 默认），见
[`CONTEXT.md`](./CONTEXT.md) 当前状态节。

### SQLite 接入演进与版本配对

三阶段（2026-11-25 落地）：阶段一构建 spike 实证路线 ①′
（rusqlite + ffi-sqlite-wasm-rs + SAHPool VFS + Dedicated
Worker）能构建、能跑、能落盘——Worker 内 FTS5 trigram 中文
检索命中、整页 reload 后数据逐字在、SAHPool 单连接独占为
活体实证（第一页存活时第二页 install 直接失败）；SQLite
增量体积实测 raw +1.61MB / gzip +0.64MB。阶段二 Worker 桥
切换与迁移演练：persist 门面消费面全量改道 Worker RPC
（init/migrate/load_all/save_sync/import_library/
save_manifest/search 等，JSON 过桥、大整数哈希以字符串传），
附件定案留 IDB 文件式（引用单向 id、缺附件有降级面、blob
URL 读路径在主线程）；迁移器以「归一 + 节点/篇数守恒校验 +
单事务换库 + 逐篇哈希对账」为纪律，302 篇夹具演练中断两极
（全提交/全未提交）不变量成立、重跑幂等。阶段三双写对账
观察期（设计定案：差量镜像、SQLite 为准单向收敛、硬失败
只读降级、运行时开关回滚不需部署）于 2026-11-25 上生产，
演练 38 项全过（漂移收敛、硬失败降级、导入杀页收敛）；
观察期出口判据（≥14 天且 ≥30 次冷启对账全等、零未解释
漂移、零硬失败）未达成即于 2026-12-08 裁定提前切纯
SQLite 默认，dual 降为显式保留形态（机制见上节）。现行
硬失败姿态以 SAHPool 节为准（会话级 IDB 降级续跑），
阶段三的阻断姿态已退役为不可达防御面。

版本配对锁（阶段一实测锁定，不得单独升 rusqlite）：rusqlite
0.40.x 钉 sqlite-wasm-rs 0.5.x、sqlite-wasm-vfs 0.2.x（0.3
配 0.6.x，混用引入第二份 SQLite）；三件套锁入 Cargo.lock，
storage 的 Cargo.toml 注释留档。构建链新增 clang 依赖
（sqlite-wasm-rs 的 build.rs 以 clang 编 SQLite
amalgamation），build.sh 有在位检查；SAHPool 免 COOP/COEP，
不得改用 opfs VFS（需 COOP/COEP 且波及跨源面）。Worker
三资产进 sw.js CORE 清单与主 wasm 同戳换代。

### 迁移通道

加载路径的不变量：**每次加载先归一后解析（R17）**，不设
「已迁移」标记闸门。`core::migrate` 两入口：

- `normalize_value`：整包归一（导入路径用，整包严格）。
- `normalize_stock_value`：存量专用——逐篇过归一 →
  节点守恒校验（归一前后节点数对账，gallery 影子
  children 的清除计入）→ 模型试解析；不过者以**归一前
  原文**逐字进隔离返回（`MigrationStats.quarantined`）。

隔离原文落 IDB kv 键 `quarantine_json`（不进 SQLite、
任何写回不触碰它），并随备份导出为 `quarantine.json`
供抢救。**写回顺序红线**：隔离先落盘成功，才写回收敛
后的主库；失败本轮不写回。导入路径维持整包严格：
校验通过后横跨 kv + memos + attachments 单事务全量
替换，任一失败整体回滚。已入 SQLite 的库另有 storage
侧 `renormalize_library` + `NORMALIZE_VERSION` 戳，
归一规则升级时按戳重跑。

### 落盘态账本与派生读面

派生呈现（封面、摘要、计数等）的读面只认**落盘态账本**：
persist 成功后才更新账本条目，派生一律从账本读，不直接
读编辑中的内存模型。根治的故障类是 **persist 前变异漏入
内存派生**——编辑器与库共享实例时，未落盘的变异会提前
污染列表派生（封面串篇、计数漂移），且与保存时序竞态。
账本使「呈现 = 已落盘真值」成为结构不变量：变异在
persist 前对派生不可见，persist 后经账本单点收敛，
不需要在每个消费方加守卫。原生侧同规（封面改读落盘态
账本条目），双端派生读面口径一致。

### IDB 结构与附件

IDB 库 `moment-web` v2，三店：

- `kv`：信封 `backup_meta`（去 memos 的元信息）、顺序
  `memos_order`、原文 `manifest_raw`、隔离键
  `quarantine_json`、降级标记 `session_fallback_ts`。
- `memos`：id → 单篇序列化 JSON（分条存储，编辑保存
  只写改动篇，这是写放大收敛的结构基础）。
- `attachments`：附件文件本体（Blob）。

附件在所有后端形态下都留文件式存储（IDB attachments
店），不入 SQLite BLOB。加载时按 `memos_order` 组装回
全量信封再上交归一/解析，单篇损坏以字符串元素嵌入、
由上层逐篇隔离（R18）接力处理，不在组装层静默吞篇。

## 四、编辑器架构

### Dioxus 与桥 JS 的分工边界

编辑器（`editor.rs` + `editor/` 子模块）的核心形态：
**每块一个 contenteditable、非受控**——初始 HTML 只写
一次，之后的键入完全归浏览器，Dioxus 重渲染不碰已挂载
块的内容。这一形态是拼音组合输入的生死门：组合期间桥
不拦截任何按键（回车确认候选词不会被误判为分块）。

- **桥 JS**（`editor/js/editor.js`，约 2900 行，经
  `bridge.rs` 以 `include_str!` 编译期装载）：负责
  contenteditable 的事件采集、光标数学、手势与长按
  拾起判定、斜杠面板锚点等 DOM 侧实时工作；全局监听
  登记在 `__mnBridgeCleanup` 登记册里。
- **Rust 侧**：`bridge.rs` 管桥的装载与卸载清理——卸载
  走同步清理（组件作用域消失后异步清理会被取消、永不
  落地）；结构操作的消息都自带块的当前 HTML，
  **模型永远以 DOM 为准对齐**；DOM ⇄ 模型的行内转换
  走 core 的 `inline_editor` / `inline_html`。
- 子模块分工：`model`（节点构造/定位/字段读写）、
  `ops`（块操作：历史/劈分/合并/粘贴/转换、附件落地）、
  `dispatch`（桥消息分发与持久化落盘）、`render`
  （块组件与斜杠面板）、`cards`（链接/音乐卡解析与
  音乐输入胶囊）、`columns`（双栏分界）、`title` +
  `title_controller`（标题呈现与编辑会话的唯一所有者）、
  `layers` / `sheets`（页头坞、菜单、底表等浮层）、
  `export`（导出全链）、`hooks/`（按域拆分的信号组与
  effect 接线：bridge_wire / cards_fx / columns / focus /
  overlay / scroll / sheets_state / slash）。

### Web 编辑器游程宿主化（批七 S1–S4）

文本段的 DOM 宿主以**游程（run）**为单元组织：连续文本
段由游程宿主承载行内节点序列，结构操作（拆段、合并、
套用）以游程为粒度重建宿主，而非逐块散装 contenteditable
各自为政。宿主整只替换时，待投递的焦点请求不随旧宿主
脱落——经站立守卫在新宿主挂载落定后重投（拆段后焦点
坠回 BODY 的故障类由此根治）；呈现派生与模型对齐仍走
「模型以 DOM 为准」的既有通道，游程化只换承载粒度、
不换数据骨架。

### 实例自有备忘模型

编辑器打开时经一次性交接（use_hook）把目标备忘与头像
定格进**实例自有信号**，渲染只读实例值，绝不回查全局
表——换篇即换实例（迭代子节点以备忘 id 为 key 重挂）。
`layout` 与 `updated_at` 的每个写点同笔镜像进实例信号
（`layout_sig` / `updated_sig`），保证呈现不回读旧值。
写回仍经归属守卫落全局总表 + persist（防串篇写坏存量）。
唯一在案例外：反向链接查的是「其它备忘谁引用本篇」，
本篇字段零读取，代码已注明。

### 双栏数据骨架

数据骨架是**一份有序文档 + 单一分界点**：双栏只是这份
序列的两种视图——独立模式下两栏是各自独立的容器
（独立滚动/混排/排序），流式模式按规范切分自动分栏；
落盘恒保一刀切的单序列顺序。呈现口径（宽屏流式不
跨栏等）见 [`DESIGN.md`](./DESIGN.md) 第四节。

### 原生文本层游程化

原生编辑器的连续文本块合一为**单个原生文本视图**承载
（游程化文本层）：连续文本段在同一文本存储内以游程
组织行内样式与段落属性，原子块（卡片类）仍为独立
视图、与文本层交错排布。呈现收敛单点为
`presentFromModel`——模型操作（split/merge/insert/
exit/toggle/span）与收敛门共用同一呈现入口，操作记行
后同拍落账呈现，呈现缺失即断点可读。旧**虚拟选区
（xsel）路线已退役**：跨段选择走原生文本视图自身的
选区机制，不再维护影子选区状态。双栏数据骨架与 Web
同源（一份有序文档 + 单一分界点），文本层游程化只换
原生承载形态。

### 导出链结构

导出 = 当前编辑页状态的一比一复刻，三格式同源派生：

- **比例基准单点**：导出 HTML 以单一基准宽为比例源，
  全部度量经 cqw 容器单位从该基准单点派生（字号档、
  间距、胶囊高等不各写各的），HTML 与 PDF 共用同一
  派生面，不为合并/分页牺牲单篇保真。
- **ExportMdTree 树派生**：MD 双态段落以 paragraph +
  源文本形态存储，导出不直读源文本拼装——先经解析树
  （ExportMdTree）派生节点全集，再分发 MD/HTML/PDF
  三生成器；引用/待办等 typed 段走 runs 化同一通道。
- **PDF 单次生成面**：`UIPrintPageRenderer` 绘入
  `CGPDFContext` 一次成形，单长页纸面与可打印区同为
  内容几何、与屏面对齐；文本层按构造可被抽取，
  生成后补录装置已整套退役，不存在二次加工面。

### 诊断日志的架构位置

Diag（`diag.rs`）是横切设施，不经状态传递：任何模块
直接调用其记录函数。结构：内存 2000 行环形缓冲
（Diag 容量双端同值，R44；判定：Web 与原生 Diag 环
容量同为 2000。验证：断言锁双端同值）+
localStorage 落盘（`moment_diag_v1`，1 秒节流合并写）；
按天冻结归档（`moment_diag_archives_v1`，上限 60 份）；
等级门槛只过滤呈现、原文不删，导出全量。两个特殊通道：
panic 钩在 abort 前同步直写专用键（崩溃现场内存环与
节流落盘都可能已不可用，下次启动 drain 成 PANIC 行）；
外壳层（救援层、SW 更新条）的事件先落各自的暂存键，
应用启动时 drain 折入 Diag。Diag 页与日志视窗页是
呈现端，形态口径见 [`DESIGN.md`](./DESIGN.md)。

## 五、构建与部署链

```
rust/apps/web/build.sh
  cargo release (fat LTO + 单 codegen-unit + strip)
  → wasm-bindgen --target web → dist/
  → 壳文件组装 (index.html / manifest / 图标 / lang 五包)
  → sw.js 以主 wasm md5 前 10 位戳 VERSION
  [MOMENT_SQLITE=1，build.sh 默认] 追加：sqlite-backend feature 构建
    + storage-worker 独立 workspace 构建（构建机需 clang）
    + Worker 三资产进 dist 并注入 sw CORE 清单
        │
        ▼
  staging 副本（仅此副本注入天气双 key，仓库与归档恒干净）
        │
        ▼
  scripts/deploy_api.py（Cloudflare Pages API）→ 归档 releases/<戳>
        │
        ▼
  verify_live <戳>：LIVE == ARCHIVE 才算部署完成
```

不变量：救援层是每次部署基线的一部分；SW 与资产同代
换版（戳即代）；天气 key 只进 staging、用后销毁、每次
部署重注入（纪律细节见 [`DEVELOPMENT.md`](./DEVELOPMENT.md)
第四节）。

静态门 `scripts/verify_rustweb.sh`（15 节，不起浏览器）
守的结构性不变量按主题分：语言包键集/占位符/僵尸键、
样式拼接序与标题构造门、dist 完整性与版本戳一致、
体积预算、已退役概念残留扫描、页面过渡/底表进场/
根色写入等呈现静态锁、救援层呈现锁、桥 JS 语法门
（node --check）、SQLite 资产与 install 分类锁。
浏览器侧回归矩阵见 [`TESTING.md`](./TESTING.md)。

## 六、扩展接缝

只记已存在的接缝现状，不记规划：

- **备份 provider 缝**（`backup.rs`）：`BackupProvider`
  trait 只搬运备份包字节（store/fetch），包的生成、
  校验、落库与 UI 仍归备份页。现行实现只有
  `FileProvider`（本地文件通道，`current()` 返回它）；
  `ProviderId::CloudKit` 只留枚举位与接入条件注释——
  无实现、无 UI 入口，等原生侧以自有开发者团队就绪后
  才接（设计在 `docs/reports/v0.9.md`）。设置页
  不单设 iCloud 行，ZIP 导出/导入已覆盖 iCloud Drive
  路径。
- **多人/同步**：已定案归原生 app 阶段，Web 端不做
  同步后端（见 [`DEVELOPMENT.md`](./DEVELOPMENT.md) 第五节）。
  Web 侧现存的跨设备通道只有 ZIP 导出/导入，导入后
  各设备各自演化、无跨设备冲突检测——这是现状边界，
  不是预留接口。
- **原生 UI 框架未定**：原生侧 UI 框架等待设备实测
  定案；可携带的是平台无关的两 crate——core 与
  storage 今天即在原生 target 上编译与测试
  （workspace default-members 就是这两者），宿主层
  （Dioxus Web）不预设可移植。

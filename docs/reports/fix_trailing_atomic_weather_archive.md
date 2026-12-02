# 文末原子集对账统一 + 历史归档天气 key 回溯清理

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 用户拍板「做」两件对账清理。基线 main `d4447e7`（0.9.72 合并树），分支 `fix/trailing-atomic-weather-archive`，成果随下一批。本线只落码 + 自检，不出包不推送。

---

## 一、文末原子集出入对账统一

### 1.1 对账全表

文末集语义：打开备忘时，若末块属此集则物化补一真实空段落并落盘（原生 `MomentApp.swift` 打开路径消费 `BlockKind.isTrailEndAtomic`；Web `materialize_trails` 消费 `TRAIL_END_ATOMIC`）。全宇宙 18 型逐成员对账：

| 类型 | Web `TRAIL_END_ATOMIC` | 原生 trailEnd（改前） | 原版证据 | 改判 |
|---|---|---|---|---|
| paragraph / heading / quote / codeBlock / bulleted-list / numbered-list | – | – | — | 不动 |
| **todo** | ✓ | – | init 字面表含 todo，且渲染带 `data-type="todo"` → 触发推入 | **原生入集** |
| callout | – | – | init 字面表含 callout，但渲染落 `<p>` 兜底无 data-type → 不触发 | 不动（两端皆不在） |
| image / gallery / musicCard | ✓ | ✓ | 字面表内且渲染带同名 data-type → 触发 | 不动 |
| link-card / attachment / imgTextCard / imageTextRow | ✓ | ✓ | Web 现行集成员（规格源，见 §1.4 观察） | 不动 |
| **video** | – | ✓ | init 字面表不含；渲染无 video case、落 `<p>` 兜底无 data-type → 不触发 | **原生出集** |
| **divider** | – | ✓ | 字面表含 divider，但渲染为裸 `<hr>`（仅 data-blockid、无 data-type）→ 不触发；原版活体实测在案（文末分割线备忘打开后 DOM 与落盘均无尾随段） | **原生出集** |
| embedCard | – | – | 字面表含 embedCard，但渲染落 `<p>` 兜底无 data-type → 不触发（其在 trailAfter 后继集内，系另一语义、刻意不同） | 不动 |

原版证据出处：仓库外只读归档 `~/workspace/.scratch/moment-original-archive-2026-11-25/`——init 字面表 `src/app/editor.js:428` `['musicCard','link-card','embedCard','attachment','image','gallery','divider','decorative_divider','callout','todo']`（检查末块 DOM 的 `dataset.type`）；渲染形态 `src/editor/editor.render.js`（todo `data-type="todo"`、divider 裸 `<hr data-blockid>`、embedCard/callout/video 落 default `<p>`）。

### 1.2 改判依据

以行为等价为准、Web 原版行为为规格源：差集三成员在原版侧均有源码级双证（字面表 ∩ 渲染 data-type），且原生侧无「有意增强在案」的裁定记录（`MomentBlockKind.swift` 表头旧注自记为「已知低危差异」、偿债批明示「改成员须另行立项裁定」——本线即该立项）。三成员逐个改判至与 Web 恒等。

### 1.3 行为后果

- **todo 入集**：打开文末为 todo 的存量备忘，原生现补一真实空段并随保存落盘，与 Web/原版一致；此前原生不补、仅靠落焦热区兜底可点。文末 todo 后的续写落点自此两端同形。
- **video 出集**：打开文末为 video 的备忘不再补段落盘，与 Web 一致。编辑中插入 video 的尾随段由插入路径 `trailingParagraph(after:)` 产生，该函数不经本集、行为不变。
- **divider 出集**：同上；斜杠转 divider 自带段落的插入路径不变。此前原生打开文末分割线的备忘会比 Web 多落一段空段，现消除。
- 本集仅有两消费点：打开时物化（上）与 E4 普查 `censusAtomic` 计数（诊断量，口径随集合对齐、非行为面）。回退删除/光标编辑等路径不经本集。

### 1.4 落点

- `rust/apps/ios/app/MomentBlockKind.swift`：分类表三行改判（todo `trailEnd: true`、video/divider `trailEnd: false`；三者的 trailAfterNext 不动——divider 仍在后继集，与 Web `trail_after` 的 matches! 名单一致），表头对账结论同步改写并登记本批沿革。
- Web `TRAIL_END_ATOMIC` 零改动（规格源）。

### 1.5 观察（留账 §三.2）

Web `model.rs` 注释称现行 8 成员为「渲染时带 data-type 的类型才真正触发」的有效集；本次对归档原版的静态复核显示其中四成员与该表述有出入（attachment/link-card 在 `renderDocToEditorHTML` 输出中无 data-type；imgTextCard/imageTextRow 有 data-type 但不在 init 字面表内）。本线按派单口径以现行 Web 集为规格源、出入范围以三成员为界，未动 Web 成员与注释；Web 集本身的来源口径若要复核，另行立项。

---

## 二、历史归档天气 key 回溯清理

### 2.1 普查方法（范围与口径）

- **工作树**：以两枚历史 key 的精确值（自历史 blob 提取、仅作 grep 模式、值不落任何输出/文档）对整树 grep（排除 `.git`/`node_modules`/`target`），命中只记路径。
- **git 历史**：对全部历史 `.html` 路径 + `src/app-config.js`/`src/services/weather.js` 做唯一 blob 级模式普查（彩云 URL 形、和风 `key=` 参数形、两 key 名的配置赋值形），并以 `git log -S/-G` 对 `caiyunapp`/`QWEATHER_API_KEY`/`cyKey` 三标识做全历史 pickaxe 复核；命中 blob 以 `--find-object` 与 `merge-base --is-ancestor` 定入/出提交与是否进入已推送主线。
- key 值在本报告与全程输出中只记种类与形态（长度/字符形），不记值。

### 2.2 普查清单

| # | 载体 | key 种类 | 工作树现状 | 历史面 | 处置 |
|---|---|---|---|---|---|
| 1 | `src/app-config.js`（已删出 HEAD） | 和风 QWeather（`QWEATHER_API_KEY`，32 位 hex） | HEAD 无此文件；现行全部 tracked 文件精确值零命中 | blob `e1cc8a3e8d`：`141562a`（2026-05-28）进入 → `65a85ec`（2026-11-15，v2.2.1「移除仓库内明文和风天气 key」）移除；`141562a` 为 `origin/main` 祖先 | 历史只查不改；待轮换（§2.3） |
| 2 | `Moments.html` 单体（已删出 HEAD） | 彩云 Caiyun（`cyKey` 变量，16 字符） | 同上 | `9a3b66b`（2026-05-21，add Caiyun fallback）进入 → 单体随 `8572eb6`（2026-11-25 原版整栈退役）删出 HEAD；`9a3b66b` 为 `origin/main` 祖先 | 历史只查不改；待轮换（§2.3） |
| 3 | `rust/apps/ios/app/build/` 内 `weather-keys.json` staging 副本 ×2 与 `Moment-stage2.ipa` | 和风 + 彩云（与历史两值逐值相同） | 未跟踪，被 `rust/apps/ios/app/.gitignore` 的 `build/` 规则忽略 | 不入 git | 非归档——系构建注入 staging 的当前产物（仓外源注入、构建时落入 .app），本线未动 |
| 4 | spike 快照 `rust/apps/ios/spike/build-web/` ×2 与 `rust/apps/web/dist/` 的 index.html | — | index.html 本体零天气串；伴随 wasm 仅含天气服务域名串（源码常量、非 key） | 未跟踪 | 无 key 可清，未动 |
| 5 | 仓库外只读归档 `~/workspace/.scratch/moment-original-archive-2026-11-25/` | — | 两 key 精确值零命中（其 app-config 为清理后版本、单体不在该归档内） | 仓外 | 未动 |

补充：现行生产口径未动——Web key 走 `window.__APP_CONFIG__` 部署注入（`rust/apps/web/src/weather.rs`，仓内不落值），原生走仓外 `~/ios-native/weather-keys.json` 构建注入 + 设置页自填覆盖；本线未触现行 dist 与注入流程。

### 2.3 历史暴露结论（proven）

- 仓 `Overtrees/Moment` 为**公开仓**（2026-11-29 经 GitHub 页实查：Visibility: Public，远端 HEAD `1bec417`）。
- 两枚 key 的载入提交均为已推送主线（`origin/main`）的祖先——即两 key 均可由任何人从公开 git 历史检出，**已构成暴露**；工作树侧的后续移除（和风 2026-11-15、彩云载体 2026-11-25）不改变历史可检出性。
- 两枚 key **仍是现行在用值**：与当前构建产物内 staged `weather-keys.json` 逐值相同（§2.2 #3），即现行 iOS 构建注入的正是已暴露的两值。
- **闭环条件：须在和风与彩云控制台轮换两枚 key、并同步更新仓外注入源（`~/ios-native/weather-keys.json` 与 Web 部署注入值），才算闭环。** 本线按派单只查不改历史、不擅自轮换——轮换列为留账待用户处置（§三.1）。轮换完成前，线上天气链继续以已暴露 key 运行（功能不受影响，风险面为第三方盗用配额）。

---

## 三、断言账

### 3.1 文末集（任务 1）

- **原生 verify_ios PD72-1 改判**：登记集 `wantTrailEnd` 换为统一 8 成员；逐点检查换向（video 不入、todo 入、divider 不入新增一条），组头注释登记沿革。宿主 swiftc 与 `MomentBlockKind.swift` 同编实跑：正对照 `KIND_SETS_PASS`；负对照（todo 翻回 `false` 副本）恰红 `FAIL trailEnd set` + `FAIL todo trailEnd` 两条、exit 1。worktree 全量 verify_ios：783 ✓ / 7 ✗——红集 = 产物缺失类 6（ipa/Assets.car/开屏向量 ×2/产物语言包/SG49-4 样本，新鲜 worktree 无 build 产物）+ B16-24 基线既有红 1（见 §3.3），本线零新增红；PD72-1..5 全 ✓。
- **Web verify_rustweb 新增 §35**：从两端源码单点解析成员集（`model.rs` 常量 / `MomentBlockKind.swift` 分类表行），与独立登记集三方互比恒等。worktree 全量实跑 §35 ✓（总 172 ✓ / 14 ✗，14 红皆 dist 缺失类、与既有新鲜 worktree 口径逐项一致）。负对照两组（/tmp 副本突变、worktree 不落痕）：原生 video 翻回 `true` → §35 恰红 2 条（集漂移 + 两端不恒等）；Web 删 `todo` → §35 恰红 2 条（集漂移 + 两端不恒等）；还原后复绿。

### 3.2 天气 key（任务 2）

本任务为普查/结论性工作，无代码面可锁；防回归面由现行口径既有锁覆盖（仓内 key 名仅以注入读取形态出现在 `weather.rs`，verify_rustweb §7 僵尸键/残留扫描与 verify_ios 天气注入组持续在位），本线未新增断言、未改任何现行文件。

### 3.3 基线对账附记

基线主仓（`d4447e7` 未改）同跑 verify_ios 为 791 ✓ / 3 ✗，红集含 **B16-24 工具清单对账漂移**（连接器 `ALLOWED_TOOLS` 与端内清单差 6 件 ops/rescue 工具）——本线 worktree 同红、与本线改动无关的既有漂移，登记留账（§三.4 之 3）。

---

## 四、留账

1. **两枚天气 key 轮换（待用户处置）**：和风 + 彩云控制台轮换 → 更新仓外注入源 `~/ios-native/weather-keys.json` 与 Web 部署注入值 → 以新值重构建/部署验证天气链。完成前 §2.3 暴露结论持续成立。
2. **Web 文末集来源口径观察**（§1.5）：Web 注释表述与归档静态复核有四成员出入；是否复核 Web 集本身，另行立项裁定。
3. **B16-24 既有漂移**（§3.3）：连接器与端内工具清单差 6 件，与本线无关，后续桥线批次顺带对账。

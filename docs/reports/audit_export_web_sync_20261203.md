# Web 导出跟随当前页面排查与同步根治（audit_export_web_sync_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

用户 2026-12-03 裁定：导出须一比一跟随编辑页当前页面。原生线排查（audit_export_fidelity_20261203）以 Web 导出为基准；本线按**同一张清单**反查 Web 导出自身是否有遗漏——结论：Web 快照复刻主体成立，但查出 **4 个真遗漏**，已全部落码根治 + 断言锁定（分支 fix/web-export-sync，基底生产分支 feat/web-splash-rust-page）。方法：通读 export.rs（1890 行）+ 编辑页渲染源，tree 实跑探针/冒烟双证，不只读码下结论。

## 1. 逐项判定（14 项 × 三格式）

| # | 项 | 判定 | 依据 |
|---|---|---|---|
| 1 | 头像（自定义/恐龙兜底） | ✅ 达标 | 快照克隆真实标题坞 + 无头像时恐龙 SVG 兜底（HTML/PDF）；MD 形态必然无 |
| 2 | 标题胶囊 | ✅ 达标 | chrome 快照含胶囊形态与截断口径 |
| 3 | 返回按钮 | ✅ 达标 | chrome 快照含静态字形（HTML/PDF） |
| 4 | 更多菜单钮 | ✅ 达标 | 钮的静态形在 chrome 快照；菜单面板为交互件、静态导出无属必然 |
| 5 | 自定义背景 | ✅ 达标 | effective_bg 底色落值（色）；Web 无备忘背景图呈现面、导出同无，属两端一致的无此面 |
| 6 | 内容布局（块序） | ✅ 达标 | 块序 = 数据序，快照与兜底同序 |
| 7 | 深/浅色跟随 | ✅ 达标 | 与编辑页同 matchMedia 源 + CSS 变量钉死，探针深色例 data-export-theme=dark 实证 |
| 8 | 卡片块逐类 | ✅ 达标 | 图文/画廊/音乐/链接/附件卡面快照复刻；兜底臂逐类在位（video 臂缺失见缺口三） |
| 9 | 代码块 | ✅ 达标 | 等宽字体 + 底色面快照保留，不降级段落 |
| 10 | 字重两档 | ✅ 达标 | 导出 CSS 只用 400/700，无中间字重 |
| 11 | 语言跟随 | ❌→✅ 已根治 | 缺口四 |
| 12 | 双栏跟随 | ❌→✅ 已根治 | 缺口二 |
| 13 | 字体大小跟随 | ❌→✅ 已根治 | 缺口一 |
| 14 | 斜杠菜单全项产物 | ✅ 达标（快照路径） | 斜杠 19 项产物经快照路径全覆盖；兜底路径 video 臂缺失归缺口三 |

## 2. 四缺口修复账（7dc50e45 + b81dfe22）

### 缺口一：字体大小不跟随
- 病灶：Web 字号是根字号 rem 缩放，导出 `<html>` 未钉根字号——非中档（14/19px）导出在查看端恒按默认 16px 渲染。
- 根治：快照采集当前根字号（rootFs）→ ExportAssets.root_font_size → doc_to_html 在 `<html style>` 钉 `font-size`。钉入位置经 b81dfe22 定序为变量段之后，保持 color-scheme + 变量段的既有序列化前缀（导出冒烟主题钉死口径按此锚）。

### 缺口二：双栏被拍平
- 病灶：快照 JS 主动把两物理栏子节点搬平为单列；兜底渲染亦无分栏。与「双栏跟随」定案相悖。
- 根治：快照去拍平（拍平片段删除、零残留）+ 采集 layout 实况（is-independent-scroll）+ 导出壳双栏网格 CSS（`.editor-body.export-cols` grid）；兜底渲染走 `column_boundary(doc, cols_anchor)` 单点分栏，与编辑页分界函数同源。

### 缺口三：video 块全链缺失（连带 musicCard 文件形音频行）
- 病灶：文件收集漏 video/musicCard；快照媒体转换只处理 img 的 blob（video 必死链）；HTML/MD 兜底无 video 臂——视频块在导出中直接消失。
- 根治：collect_export_files 收 `"video" | "musicCard"` 文件；快照媒体转换扩 `video, audio, source` 元素 blob→data:；兜底 block_html 新增 `"video" => export_video_html` 臂；MD 臂出 📎 文件名形态。

### 缺口四：语言不跟随（连带 i18n 守卫丢失）
- 病灶：`<html lang="zh-CN">` 写死；MD/HTML 兜底文案十余处中文写死（MD 为主路径，「说明：」前缀每篇图文卡必出）。连带挖出：生产分支 i18n `t()` 的 runtime 守卫曾被诊断批改写丢失，无头路径裸读 GlobalSignal 会 panic。
- 根治：lang 走 `i18n::current()`；新增 export.* 键 14 个 × 五语（zh-CN/zh-TW/en-US/ja-JP/ko-KR）齐备、兜底文案全量改走语言键（字面零残留由 §55 锁）；`t()`/`current()` 两处 `Runtime::try_current` 守卫恢复。

## 3. 断言与验证账

- **单测**：export 单测 +4（带负对照）；moment-web 全套 123 绿（前班账）。
- **机制锁**：verify_rustweb 新增 **§55 导出跟随当前页面锁**——四缺口机制逐项锁（根字号采集/钉死、拍平片段零残留、layout 采集、双栏网格 CSS、column_boundary 单点、video/musicCard 收集与兜底臂、媒体选择器、lang 字面零残留、14 键五语齐备、runtime 守卫 ≥2 处）；负对照实测恰红（还原任一机制即红）。
- **新探针 probe_export_sync**（大字号 19px + 英文 + 独立双栏 + video 夹具 × 浅/深两色，HTML+MD 断言）：tree 首轮全过；本班在 b81dfe22 重建后复跑 **ALL PASS**（lang=en-US、font-size:19px 钉死、export-cols-independent 双栏不串栏、video data: 内嵌无 blob: 残留、MD Caption: 英文前缀、深色 data-export-theme=dark）。
- **导出冒烟回归**（smoke-rustweb-export）：本班复跑恰 **4 红**，均为「导出返回后 body/root 类与样式未变」（pdf/markdown/html/pdf-blocked 四例）——已在未改的生产基底构建上对照复现，属既存环境项、非本批回归；本批引入的 2 红（主题钉死正则）已由 b81dfe22 定序修复并复绿。
- 过程留账：tree 8096 端口被旧线残留服务占用，首轮探针曾打在旧产物上全红——换 8107（本分支产物）后全绿；旧产物全红恰成修复前基线对照。

## 4. 数据四维

- **实时性**：导出在触发瞬间采集页面实况（根字号/主题/语言/layout/媒体 blob），无缓存旧值面。
- **准确性**：钉入值全部取自当前页面真值（computed 根字号、i18n::current()、effective_bg），不写死任何档位/语言/主题字面。
- **完整性**：video/musicCard 文件块不再丢弃、双栏不拍平、兜底文案不缺语——导出内容集合 = 编辑页内容集合。
- **可靠性**：兜底分栏与编辑页共用 column_boundary 单点（不漂移）；i18n 守卫恢复使无头/导出路径有确定性回落；§55 锁 + 探针双面防回归。

## 5. 部署账（2026-12-03，用户令部署）

- **合入**：fix/web-export-sync 快进合入生产分支 feat/web-splash-rust-page（d1cf2cb3 → **6c1017bb**），已推送、远端哈希逐字对账。
- **部署前验证**：tree 以 6c1017bb 重建生产口径 dist（wasm 4,390,050 B）；verify_rustweb.sh 全量 **ALL PASS**（§55 在内）；probe_export_sync 对本地新 dist 复跑 ALL PASS；smoke-rustweb-export 复跑恰 4 红、与基底既存项逐字一致（见 §3）。
- **归档**：dist 分片回传本机（md5 对账一致）→ 归档戳 **cda6f24ab9**（releases/cda6f24ab9，wasm md5 cda6f24ab9e4171225155042a096ffb6）。
- **Staging 注入**：自线上现行 index 提取 `__APP_CONFIG__` 注入块（127 B、QWEATHER_API_KEY 长 32 与登记吻合）逐字注入 staging index（标记位 MN-APP-CONFIG:INJECT），注入后计数恰 1、块逐字在位。
- **部署**：deploy_api → canopies-moment（production），deployment **a2663313**（https://a2663313.canopies-moment.pages.dev）。Pages API 复核：最新部署 env=production、latest stage deploy=**success**（直传部署不带 git commit 哈希，戳↔HEAD 绑定经「tree 以 6c1017bb 构建 → tar md5 → 归档戳」 provenance 链成立）。
- **核对**：verify_live 主域 canopies-moment.pages.dev + 部署子域双 **LIVE == ARCHIVE**（sw VERSION 与 wasm md5 均 cda6f24ab9…）；部署后线上 index 复核 `__APP_CONFIG__` 恰 1 处、注入块逐字在位。
- **线上实测抽验四项**：probe_export_sync 直打生产主域（tree Chromium 全新 profile）**ALL PASS（32 ✓ / 0 ✗）**——根字号钉 19px（浅/深）、双栏 export-cols-independent 不串栏、video data: 内嵌且无 blob: 残留、lang=en-US 跟随 + MD Caption: 英文前缀，四缺口线上端到端成立。

## 6. 四红根治账（2026-12-03，用户点名：既存红不许当基线放行）

§3、§5 把导出冒烟 4 红（pdf/markdown/html/pdf-blocked 四例「导出返回后 body/root 类与样式未变」）记为「既存环境项、非本批回归」——该定性**本节推翻作废**：红就是红，须定因根治，不得以基线对照放行。

### 6.1 定因（proven，tree 实证）

诊断探针复刻冒烟夹具与流程、加 MutationObserver 全程记录 body / #editor-root / html 的 class/style 变更轨迹（attributeOldValue），四例逐例实跑：

- **导出过程无污染**：四例在「菜单打开 → 导出点击 → 返回体检」的整个导出窗口内，body 与 #editor-root 的 class/style **零变更**。源码侧同证：EXPORT_ASSETS_JS 对正文与 chrome 全程 cloneNode 克隆操作，活页只读（checkbox 状态同步亦写在克隆上）。
- **真因 = 冒烟基线 S0 的捕获时机落在开屏交接拍之前**：编辑器在开屏 phase 0 已挂载于开屏之下（DOM 已在、整页 opacity 抑制，见 main.rs SplashPage 渲染注），而 importAndOpen 只等 `.editor-body [data-bid]` 出现 + 固定等待（合计 ~1.35–1.45s），短于开屏退出拍 ~1.52s。S0 因此抓到开屏单色（浅色 #1462C4）仍 claim 在 body 上的瞬态（bodyStyle=`background-color: rgb(20, 98, 196)`）；其后 ~80ms 开屏退出、根色交接为编辑页有效背景 #DAE3F0（轨迹与 Diag `SPLASH phase takeover` / `APP root bg -> #DAE3F0` 逐拍吻合，且发生在菜单打开之前），导出往返约 3s 后的 S1 已是交接值，对照必红。
- **竞态反证**：markdown 例在诊断轮次中 S0 恰落在交接之后（基线即 #DAE3F0），该例全程全等——同一断言同例时红时绿，只由 S0 落点决定，与导出行为无关。
- 差异面仅 body 内联 background-color 一项；bodyClass、#editor-root style 四例恒等。

### 6.2 根治（判据一字未动）

- 断言的字段集与严格相等口径**一字未改**，不存在冒烟侧改判据放行。修的是基线捕获的前置条件：`importAndOpen` 在返回前加**开屏落定门**——等 `#mn-splash` 节点卸载（splash_phase 2 的确定性 DOM 信号；根色交接已于 phase 1 退出拍完成）再交出页面，S0 只取落定真值。此与同文件 pdf-raf-starved 段「等 Diag 落定行再走」的先例同型。
- 同文件 raf-starved 复刻流程不加此门：其断言面（遮罩残留/命中/菜单开关）不含根色基线对账，且 rAF 饥饿下 waitForFunction 默认轮询不可用——差异理由已注在落码处。

### 6.3 断言账

- **转绿**：tree 对现行生产构建复跑 smoke-rustweb-export **78 ✓ / 0 ✗、ERRORS: none**，四例该断言全绿。
- **负对照（恰红）**：向四路共经的 `animate_export_close` 临时注入一处真实污染（对活页 body 内联样式 `setProperty('--mn-nc-pollute','1')`、不复原），重建后复跑——恰四例「返回后 body/root 类与样式未变」变红、其余 74 项全绿。证明修复后的断言对真污染仍有牙，绿不是放水。注入验毕即还原（git checkout），未入任何提交。
- **全量回归**（干净重建产物）：smoke-rustweb-export ERRORS: none；probe_export_sync ALL PASS；verify_rustweb.sh 全量 ALL PASS；cargo test -p moment-web **123 passed / 0 failed**。

### 6.4 部署账

- 本批**产品代码零变更**（只动 tests/smoke-rustweb-export.mjs 的基线前置条件）：tree 以生产分支代码干净重建，wasm md5 = `cda6f24ab9e4171225155042a096ffb6`，与现行生产戳 cda6f24ab9 **逐字一致**（构建确定性）——线上现行产物即 HEAD 产品代码，无新产物需上传。
- 修复笔 **d3f2d632** 已合入生产分支 feat/web-splash-rust-page 并推送，远端哈希逐字对账。
- **核对**：verify_live 主域 canopies-moment.pages.dev + 部署子域 a2663313 双 **LIVE == ARCHIVE**；线上 probe_export_sync 直打生产主域复跑 **ALL PASS（32 ✓）**。

### 6.5 数据四维

- **实时性**：基线改为等确定性落定信号（DOM 节点卸载），不靠固定延时赌时序。
- **准确性**：S0/S1 同为页面落定真值，开屏瞬态不再冒充基线；导出行为本身经轨迹证明零污染。
- **完整性**：四例覆盖与断言字段集不减一分，负对照覆盖四条导出路径全体。
- **可靠性**：落定门等不到即整例显性失败（10s 超时抛错），不静默取瞬态；断言对真污染的检出能力已由负对照实证锁定。

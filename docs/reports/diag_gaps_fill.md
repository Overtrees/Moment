# 诊断覆盖两缺口补齐（feat_diag_gaps_fill）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


## 一、立项

覆盖普查（feat_diag_coverage_census，docs/reports/diag_coverage_census.md）§四-6/§四-7 登记两处「呈现无判读位」缺口，当时因文件归属避让（首页线/editor 簇在办）只登记未补：

- **§四-6 天气呈现**：WEATHER 记行全链齐，但首页天气块的当前状态（loading/ok/failed 与数据新旧）无任何面键，桥侧只能读日志回溯、读不到现态。
- **§四-7 视频块呈现**：VIDEO 记行齐，但块呈现（封面/播放态）无判读位，块行 branch 键只代其半（branch 是 MD 行分支口径、与视频呈现无关）。

用户 2026-11-30 21:37 对登记清单四项批准「都做」，本线补此两项。基线 main 465d0c7e（0.9.90，已含普查清单与 [181] DC181 普查锁），分支 feat/diag-gaps-fill（worktree Moment-diag-gaps）。不推送、不出包，随 0.9.91 车。

## 二、天气呈现判读位

**接法**（按普查登记的补法：home.view 增键；派生收单点，不在面侧拼判据）：

- `WeatherService` 增呈现状态源（MomentWeather.swift）：
  - `lastFailReason`：最近一趟抓取的**终局**失败 reason —— `locate`（GPS+IP 皆败）/ `nokey`（和风 key 空、整链不发）/ `provider`（双提供方皆败）；中间失败（和风 now 失败后彩云兜底成功等）不入账。成功落值或缓存命中即清。
  - `nowTs`：现数据的取数时刻（抓取成功 = 落值时刻、缓存命中 = 缓存 ts）。
  - `presentState` 派生单点：有数据 `ok` / 无数据且有终局失败 `failed` / 无数据且抓取在飞 `loading` / 余 `empty`。
  - `presentStale` 派生：无数据回 nil；有数据按取数时刻与 30 分钟缓存窗（与 refreshIfNeeded 同值 1800s）比新旧。
- 呈现环记行 `WEATHER present`：终局落点（缓存命中 / 双提供方任一成功 / 三失败出口 / key 变更失效）调 `logPresent()`，签名（态 + 失败 reason）变才记一行——`WEATHER present state=ok`、`WEATHER present state=failed reason=provider` 等；失败带 reason、叶子化。与既有抓取链行（fetched / locate failed / provider=fail）成对：链行证过程、本行证呈现态迁移。
- home.view 增三键（MomentHome.swift，state 字典字面）：
  - `weather` = presentState（ok/loading/failed/empty）
  - `weatherStale` = 数据新旧（"true"/"false"；无数据呈空串，与 hitsCount 的 nil 呈空同口径）
  - `weatherFail` = lastFailReason（无失败呈空串）
  - 三键只报状态不报内容（温度/城市/状况文不入面）。

**判读法**（桥 uitest_list_surfaces / 面 state 回读）：

| weather | weatherStale | weatherFail | 判读 |
|---|---|---|---|
| ok | false | （空） | 有现数、窗内新鲜 |
| ok | true | （空） | 有数但已过 30 分钟窗（刷新未达/在飞）——呈现不空、数据旧 |
| loading | （空） | （空） | 首数未达、抓取在飞 |
| failed | （空） | locate/nokey/provider | 无数可呈 + 终局原因（定位/无 key/双源皆败） |
| empty | （空） | （空） | 未触发抓取（列表未可见/刚失效未起飞） |

Diag 侧以 `WEATHER present` 末行与面键对账：面键是现态、present 行是迁移史，两者签名应一致。

## 三、视频块呈现判读位

**接法**（与 MdDisplayRegistry 同构：注册表只由活承载登记/注销，读时派生、读态不改态）：

- `VideoPresentRegistry`（MomentVideoViews.swift）：块 id → 活承载 `VideoHolder`（弱持、多承载按 token 分槽）。`VideoBlockView` 在 onAppear 登记、onDisappear 注销（与 prepare 同钩）。
- 读时派生（活 holder 实态，非缓存快照）：`failed`（失败面）/ `nosource`（无源面）/ `poster`（player 未备、待播占位）/ `ready`（player 在位未播）/ `playing` / `buffering`（timeControlStatus 实时读）。同块多承载按进阶优先序收敛一值：failed > playing > buffering > ready > poster > nosource。
- 呈现环记行 `VIDEO present key=<源键>`：播放器建成的两备源点（URL 源同步点、附件源主线程落点）各一行，与 `VIDEO prepare` 族成对——prepare 证备源成败、present 证播放器真入面。
- editor.blockRow 增 `video` 键（MomentEditorView.swift state 字典字面），派生单点 `EditorModel.videoSurfaceState`（MomentEditorModel.swift，与 mdMathSurfaceState/mdDisplaySurfaceState 同置同口径）：非视频块与无活承载（未挂载）回 `-`。

**判读法**（桥读 editor.blockRow 面，instance = 块 id）：

| video | 判读 |
|---|---|
| poster | 承载在位、备源未成（在途/守卫挡）——久驻此态查 VIDEO prepare 行 |
| ready | 播放器已入面、未播放（常态待播） |
| playing / buffering | 播放中 / 待缓冲 |
| failed | 失败面在呈——原因查同键的 VIDEO prepare badurl/missing/write 或 VIDEO play failed 行 |
| nosource | 无源面在呈（块无 url/fileId） |
| - | 非视频块，或视频块当前无活承载（未滚入/已离场）——非故障 |

## 四、清单登记（MomentDiagCoverage.swift）

- home 模块 readout += `home.view#weather`、`home.view#weatherStale`、`home.view#weatherFail`
- editor 模块 readout += `editor.blockRow#video`
- weather 模块 anchors += `WEATHER present`
- video 模块 anchors += `VIDEO present`

与 [181] DC181 普查双向对账成对：**摘实存键 → DC181 红**（readout key missing / anchor missing）；**摘清单声明 → [182] DG182 红**（普查只验已声明项、摘声明本身由本组兜底）。

## 五、断言与验证账

新增 verify 组 **[182] DG182**（本线在 0.9.90 基线自编、组版如撞号顺延、锁值不动），五条：

- DG182-1 天气三键实存（home.view state 字面三键 + 服务派生单点 presentState/presentStale/lastFailReason 各恰一）
- DG182-2 WEATHER present 两字面 + 清单锚恰一
- DG182-3 视频键实存（blockRow state 字面 + videoSurfaceState 派生单点 + 注册表本体/登记/注销各恰一）
- DG182-4 VIDEO present 两备源点 + 清单锚恰一
- DG182-5 四判读键清单声明各恰一

实测：

- DC181 普查本体独立直跑：**DC181 OK**（新登记后全过）。
- DG182 五条判据 grep 计数逐项与期望逐值一致（1/1/1/1/1/1、2+1、1×5、2+1、1×4）。
- 负对照（临时副本变异，恰红）：
  - weather 键改名 → `DC181 home: readout key missing home.view#weather` 恰一行
  - blockRow video 键改名 → `DC181 editor: readout key missing editor.blockRow#video` 恰一行
  - WEATHER present 字面全改 → `DC181 weather: anchor missing 'WEATHER present'` 恰一行
  - VIDEO present 字面全改 → `DC181 video: anchor missing 'VIDEO present'` 恰一行
  - 摘清单声明 home.view#weatherFail → 普查仍 OK、DG182-5 计数 0 红（证成对兜底成立）
  - 锚声明改名 WEATHER presentX → DG182-2 红 + 普查 `anchor missing 'WEATHER presentX'` 红
- 类型检（吸取同晚两线 parse 级自检漏检教训）：六个改动文件逐一以自身为 primary 遍、按 build-app2.sh 原参数（同 SDK/同模块/全文件集）真编译，**零 error**（仅存量弃用警告、非本线代码）。
- 全量 verify 本地跑：见收官附记（fresh worktree 无构建产物，产物门类红为环境红、与基线同集；静态组含 [181][182] 全绿）。

## 六、行为等价声明

本线只增判读面与记行，不改任何呈现/抓取/备源行为：天气侧新增状态源为旁路记账（lastFailReason/nowTs 只写不读于业务路径，presentState/presentStale 只被面键消费）；视频侧注册表弱持 holder、读时派生，不持播放器、不改 prepare 时序。既有记行逐字未动，新行均为新增。

# 手势页头像条合并展示（原生面，2026-12-04）

> 状态：证据层记录——本文形成于落码时点；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。

裁定（2026-12-04）：首页头像的长按换图不另立手势条目，并入既有头像条（`gestures.avatar_desc`）合并展示——两处头像同机制（长按进编辑态 → 点按换图），一句话同时交代首页头像与笔记内标题头像，不拆两条重复述同一手势。本线为原生面，归 0.9.112 队列；Web 面同笔另分支（`feat/gesture-avatar-merge-web-20261204`）。DOCS 索引随合流批入册。

## 一、普查账（落码前）

**语言包单一真源**：`rust/apps/web/lang/*.json` 五包为双端同源——iOS 构建时原样拷入 `.app/lang/`（build-app2.sh 构建段注记在案），Web 直接消费。故 `gestures.avatar_desc` 五语值一改、双端文案同步，无第二真源。

**现行值（改前，五包同键 `gestures.avatar_desc`）**：

| 包 | 改前值（节录要点） |
|---|---|
| zh-CN | 编辑页长按标题头像约半秒进入编辑态，再点按头像即可更换头像或恢复默认 |
| zh-TW | 編輯頁長按標題頭像約半秒進入編輯態，再點按頭像即可更換頭像或恢復預設 |
| en-US | In the editor, long-press the title avatar … then tap the avatar to change it or restore the default |
| ja-JP | 編集ページでタイトルアバターを約0.5秒長押しして … 変更またはデフォルトに戻せます |
| ko-KR | 편집 페이지에서 제목 아바타를 약 0.5초 길게 눌러 … 변경하거나 기본 아바타로 되돌릴 수 있습니다 |

五语均只指编辑页标题头像，不含首页头像。

**消费点**：

- 原生：`MomentSettingsGestures.swift` GesturesView rows 第 4 条（共 7 条：swipe / multiselect / longpress / **avatar** / slash / columns / search），视图持 `LangStore` 观察（`@EnvironmentObject`），文案随语言切换即时刷新——既有口径，本线零改动。
- Web：手势页（`settings.rs` GesturesView）共 6 条，**无头像条**，全仓 Web 源码对 `gestures.avatar_*` 零消费；两键只随语言包单源存在、供原生消费。判读：按「不新增条目、手势页条目集合数量不变」的裁定，Web 不加行；文案改单源即双端同步（Web 包值同步更新）。Web 探针 `probe_gestures.mjs` ③「速览页 6 行」与此口径一致、不受影响。

## 二、落码

只改五包 `gestures.avatar_desc` 一键值（每包一行），`gestures.avatar_name`（长按换头像）仍准确、不动；消费面代码零改动。

| 包 | 新值 |
|---|---|
| zh-CN | 首页头像与编辑页标题头像，长按约半秒进入编辑态，再点按即可更换头像或恢复默认 |
| zh-TW | 首頁頭像與編輯頁標題頭像，長按約半秒進入編輯態，再點按即可更換頭像或恢復預設 |
| en-US | Long-press the home avatar or the editor's title avatar for about half a second to enter edit mode, then tap it to change the avatar or restore the default |
| ja-JP | ホームのアバターも編集ページのタイトルアバターも、約0.5秒長押しして編集状態に入り、タップすると変更またはデフォルトに戻せます |
| ko-KR | 홈 아바타와 편집 페이지의 제목 아바타 모두 약 0.5초 길게 눌러 편집 상태로 들어간 뒤, 탭하면 아바타를 변경하거나 기본값으로 되돌릴 수 있습니다 |

语义覆盖：两处适用（首页头像 + 编辑页标题头像）、两步齐（长按约半秒进编辑态 + 点按换图）、恢复默认语义保留、不再只指编辑页。

## 三、断言账（本线定向，全量归合流批）

- **五语 parity（AV139-6 同口径定向复刻）**：五包 JSON 可解析、`gestures.avatar_desc`/`avatar_name` 齐在、非空、值 ≠ 键名、五包键总数齐平（本树 569）。AV139-5（条目在位 + 序位 longpress < avatar < slash）所查的 GesturesView 文件未被本线触碰（见 diff 面），序位与条目集合（7 条）不变。
- **语义双覆盖脚本断言**：五语逐包校验两处指称词与两步动作词全在（zh 首页/编辑页/长按/点按、en home avatar/title avatar/Long-press/tap、ja ホーム/編集ページ/長押し/タップ、ko 홈 아바타/편집 페이지/길게 눌러/탭），全过。
- **diff 面**：恰五文件、各一行（5 insertions / 5 deletions），消费面（Swift/Rust）零改动——条目集合数量与两端条目序不变由此构造性成立。
- **旧值零残留**：改前 zh/en 值在两线 lang 源目录 grep 计数 0。
- **REGISTRY_CHECKLIST 逐项核**（清单在 govern 分支、112 合流后在册）：#6 五语语言包册——既有键改值、五语齐改 ✓；#9 手势页册——无新条目、无新键、无序位变更，不触发新登记 ✓；其余册（I5/MD64/AX218/DiagCoverage/种子/桥面）均不涉及（无新 Swift 字面量、无新呈现面、无种子变更）。

## 四、四维交代

- 实时性：文案走语言包单源 + GesturesView 既有 LangStore 观察，切换语言即时收敛，无新增缓存面。
- 准确性：新文案与两处头像的真实机制逐项对齐（同为长按进编辑态 → 点按换图，含恢复默认），不再只指编辑页。
- 完整性：五语全改、无一包遗漏；条目集合与序位零增减；旧文案零残留。
- 可靠性：纯文案值变更、无代码路径改动；parity 与语义断言已锁，合流批全量复跑兜底。

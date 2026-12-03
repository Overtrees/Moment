# 手势预览页「列表长按多选」指引核查与补齐（audit_gesture_preview_multiselect_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

用户 2026-12-03 问询：手势预览页有没有加入刚新增的「列表长按」指引（P-02 列表多选：长按列表任意一篇进入多选）。本线先双端核查、后按既有结构补齐。分支 `feat/gesture-preview-multiselect`（基点 origin/main c0627e06），随下一轮 Web 合流批与 0.9.108 组版生效，本线未部署、未出包。

## 一、核查结论（proven，基点 origin/main 逐文件读码）

**没有——双端手势页、双端种子指南四面均无此条。**

- 原生手势预览页（`MomentSettingsGestures.swift` GesturesView.rows）：6 条——左滑列表行 / 长按拖拽 / 长按换头像 / 斜杠命令 / 双栏编辑 / 快速搜索。无多选条。
- Web 手势预览页（`rust/apps/web/src/settings.rs` GesturesView.rows）：5 条——左滑 / 长按拖拽 / 斜杠 / 双栏 / 搜索。无多选条（另注：Web 页本就无「长按换头像」条，与原生 6 条构成既存双端差异，非本线面，仅登记）。
- 原生种子《使用指南》（`MomentLibrary.swift` seedMemos，g1–g16 共 16 块）：唯一「多选」字样在 g12 回收页段（点编辑按钮进入回收页多选），非列表长按；P-09 补的 g16 为图片/头像长按试行条。无列表长按多选条。
- Web 种子《使用指南》（`main.rs` sample_data_at，dg1–dg12）：无多选条（Web 指南与原生指南本为不同集，连 g16 对应的图片长按试行条也没有，同为既存差异、仅登记）。

## 二、补齐面

### 1. 五语新键（五包各 +2，536 键齐平）

`gestures.multiselect_name` / `gestures.multiselect_desc`，置于 gestures 组内 longpress 两键之后：

- zh-CN：长按多选 / 在备忘列表长按任意一篇进入多选，勾选多篇后可一起导出或删除
- zh-TW：長按多選 / 在備忘列表長按任一篇進入多選，勾選多篇後可一起匯出或刪除
- en-US：Long-press to multi-select / In the memo list, long-press any memo to enter multi-select, then check several memos to export or delete them together
- ja-JP：長押しで複数選択 / メモ一覧で任意のメモを長押しすると複数選択モードになり、複数にチェックを入れてまとめて書き出しや削除ができます
- ko-KR：길게 눌러 다중 선택 / 메모 목록에서 아무 메모나 길게 누르면 다중 선택 모드로 들어가, 여러 개를 선택해 한 번에 내보내거나 삭제할 수 있습니다

文案口径与 P-02 定案对齐：底部操作栏两项即导出 / 删除，描述只写这两项，不虚构其他批量操作。

### 2. 手势页条目（双端同序：左滑之后、长按拖拽之前——列表面手势相邻成组）

- 原生：GesturesView.rows 第二位插入，图标走图标集单源 `Icons.checklist`（既有符号，未新造）。
- Web：rows 数组 5→6，第二位插入，图标名 `todo`（图标集既有「方框+勾」path，未新造 path）；函数头注释「五个核心手势」同步改判为「核心手势」并留沿革注。
- 设置行副标题 `gestures.settings_sub`（左滑 · 长按 · 斜杠 · 双栏）不改：多选同属「长按」族，副标题已涵盖，不为一条新增改判五语副标题。

### 3. 种子指南试行条（双端各一份，与 g16 同型：todo 试行条、文案自含说明）

- 原生 guide 新增 **g17**（「首页与设置」节末，g15 之后）：「试一试：长按列表里任意一篇备忘进入多选，勾选几篇一起导出或删除」。guide 块数 16→17。
- Web guide 新增 **dg13**（「搜索与备份」节末，dg12 之后），文案同上；`seed_matches_legacy_json_shape` 金标 JSON 同步加 dg13（生成面与金标面同笔）。
- 不回填边界照旧：原生侧存量已编辑指南经 guideRefreshVerdict 判 skipped-edited、不回填；未编辑的旧形指南按既有刷新机制换新版（机制本身即如此，非本线新增回填）；Web 侧种子只在空库/首启播种，存量不回填。

## 三、断言与验证（本线定向，未跑全量）

- **新组 [220] GM220（verify_ios.sh）**：GM220-1 原生条目在位/序位/图标单源；GM220-2 五语两键 parity + zh-CN 逐字值；GM220-3 Web 条目在位/序位/数组 6 元；GM220-4 双端种子 g17/dg13 在位。本机实跑 GM220 OK；负对照三项逐项恰红（摘 ko-KR desc 键 → GM220-2 红；摘 Web 多选行 → GM220-3 红；g17 改名 → GM220-4 红），篡改均在 /tmp 副本上做、未触工作区。
- **GR163 改判随迁**：指南内容基线块数 16→17（注释/判据/通过文案三处同迁，判据强度不变）。本机以 GR163 表驱动 harness 实跑（swiftc 编译 PURE 段 + 新指南）：`GUIDE_REFRESH_PASS`；基线对照（旧 16 块指南喂改判后 harness）恰红一项「current 17 blocks」，证明改判锁的是真计数。途中抓到并修掉本人落码的 JSON 尾括号多一层（g17 尾 `]}]}` 多一组），修后 python json 解析 17 块逐 id 在位、harness 转绿——该缺陷若漏检会令种子 guide 整篇解析失败，属本线实证价值最高的拦截。
- **Web 探针随迁**：`tests/probe_gestures.mjs` 速览页行数 5→6、名称清单加「长按多选」、指南段加 dg13 试行条在位断言；node --check 语法过。探针实跑归合流批（需 dist + 浏览器面）。
- **i18n 深检**：`i18n_deep_check.py` 全过——536 键五包齐平、占位符一致、新两键双端均有引用（非僵尸）、漏译警告全为已登记豁免。
- **类型/语法**：改动 Swift 两文件 swiftc -parse 过；Web 两文件 rustfmt 解析过（仅既存风格 diff，非本线引入；其中 settings.rs:449 一处为本线新行长行，与全仓未格式化现状同形态）。本机内存未达 C 类开跑线（MemAvailable 约 0.9G < 1.2G），moment-web 的 cargo 单测（含种子金标）按双机动态分配口径归合流批在 tree 跑，本线未抢跑。
- **原生静态段全跑**（verify_ios_static.sh，本机）：852 ✓ / 1 ✗。唯一红 B16-24 为仓外血统差、非本线引入：该项按相对路径读 `~/workspace/custom-connectors` 的桥连接器清单（46 件，0.9.107 装机验时已部署）对 main 的 app 清单（44 件，量测两件未合入 main），drift 点名恰为 metrics 两件；对照实验——同一静态段在 /tmp 的 pristine origin/main 工作区跑为 ALL PASS（该路径下连接器腿不可达、判读面不同），且本线改动零触桥清单面。量测线合入 main 后此红自消，合流批注意。

## 四、四维交代

- 实时性：手势页条目与指南试行条均为静态内容源，落码即随下批构建生效，无缓存/派生面。
- 准确性：文案只述 P-02 已定案的两项操作（导出/删除）；五语值经 GM220-2 与深检双锁，zh 值逐字锁。
- 完整性：四面（双端手势页 + 双端指南）全补，无一面漏补；既存双端差异（Web 手势页无头像条、Web 指南无图片长按试行条）如实登记、未顺手改动。
- 可靠性：新断言组带三项负对照实证；种子 JSON 经解析器 + GR163 表驱动双验，括号缺陷在落码阶段即被拦截。

## 五、未竟面（归属明确）

- Web probe_gestures 实跑、moment-web cargo 单测（含 seed 金标）：已随三轮 Web 合流批（2026-12-03 晚）在 tree 跑完——probe_gestures 在合流树 run_all 与生产域各 ALL PASS 一次；Web 面已部署上线（生产戳 ac9654c792，终局报告 docs/reports/deploy_web_merge_batch3_20261203.md）。合流形态：自本线 main 血统提交摘取 Web 面单笔入 deploy/web-merge-batch3-20261203；原生面与 GM220 原生侧仍归 0.9.108。附带随迁：probe_shortcuts 内嵌的手势行数断言 5→6 已同步（合流批内修复并复跑 PASS）。
- 原生装机手势页走查（7 行呈现）：随 0.9.108 装机验。
- verify_ios.sh 在 release/0.9.107 分支已拆为 verify_ios.d/ 分段形态；本组基于 main 单体形态落码，合流至组版分支时 GM220 段需按拆分形态迁入对应分段（合流批注意项）。

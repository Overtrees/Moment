# 组版报告 0.9.80（build 107）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-30 组版（快跟版）。基线 = 远端 main `9edf99b`（0.9.79 尖），
worktree Moment-release-0980 / 分支 release/0.9.80。合流五线：撤销历史
第三轮根治、搜索胶囊字形同喂、头像长按门禁、天气状况 i18n、单删闪退
根治（机会合流，merge 封口前已落码、成立）。五线均基于 `9a0e252`
（0.9.78）落码，与 0.9.79 尖（设置急修 + target 17）合流。

**Web 不动**：生产戳保持 `e332c6c04f`，不部署。天气线的 Web 源码变更
（weather.rs + §40 锁）只入仓随本版推送，§8 wasm 余量账（0.9.78 后
余 907 B、本线净增少量代码）留 Web 组版构建时按既有预算处置流程走，
本版不预判、不放宽。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言 |
|---|---|---|---|
| 1 | refactor/undo-history-core | 撤销第三轮根治：病灶定于生产侧——焦点事件经会话锚记账污染历史栈（锚灌栈、恒清重做尾、断合并链）。落码 = 会话锚 + 历史屏障整组退役、`textViewDidBeginEditing` 零历史副作用、焦点不记账；核心状态机（MomentUndo.swift）逻辑零改动（仅注释沿革）；两馈入面新增 Diag `EDIT undo feed push depth=N src=op\|text` 判读行。行为变更账（用户 09:30 约束下逐项列明）：B1 落焦不再使撤销可用（幻影步入口退役）；B2 会话开始不再清重做尾（redo 只由真实编辑清）；B3 撤销深度只计真实返回点；B4 Diag 词表变更（barrier 行退役、feed push 行新增）；B5 场景机制断言改判两条（`session_anchor_canUndo`→`no_record_on_focus`、`barrier_skips_3`→`no_phantom_records`），意图级判据一字未动。选型：系统 UndoManager 单轨否决（多块文档历史碎裂 + 双轨回潮），论证见原报告 §三 | [137] UR137-1 载荷完整性表驱动（两编辑条目载荷/键互异 + 往返逐值回读）、UR137-2/3 契约普查；UR121-4 改判（屏障退役零残留）、UR121-7 改指、EDT-14 场景改判 |
| 2 | fix/search-capsule-glyph-size | 胶囊字形同喂：定因 = Web SVG 盒边数（18/20）被当字号喂 SF（触发面字形实高为文本 1.43 倍）；改判图标喂点恒等同面文本喂点——`searchIconIn ≡ f15`、`searchIconOut ≡ groupFontSize`（定义体恒等别名，Dynamic Type 全档比值恒定）；CA133 定盒随喂点同行（展开盒 18→15、触发 20→14），对齐成果不回退 | [138] CP138 关系锁（逐面提取文本喂点名断言恒等 + 旧字面零残留）；HB91-3 改锚恒等式、DT46-7 改判（派生普查 14→12），均留沿革 |
| 3 | feat/avatar-longpress-gate | 头像长按门禁（用户裁定 D-7）：标题坞头像换图纳入加图门禁——哨兵 `__avatar__` 借卡编辑态状态机同点承载（`isCardEditing` 单谓词、`enterAvatarEdit` 同写面），常态点按只记 `EDIT avatar tap gated` 不开换图面；长按 0.48（与 DragPressEngine 同值）进入、蓝环 EditStroke(36)、收尾抬手以进入时戳确定性吞掉；头像面零引导文案（现状锁）；默认恐龙头像未动。手势页补头像条（长按拖拽条后相邻成组，五语新键 gestures.avatar_*） | [139] AV139-1..6（分流单点/状态机同点/0.48 同值/零文案/条序位/五语 parity） |
| 4 | feat/weather-i18n | 天气状况 i18n（审计 G-5）：彩云 skycon 改映射 `weather.cond.*` 状况键（20 键 × 五语）、数据层存键不存文、呈现层单点按当前语言出文；和风链加 `lang` 取数参数 + 地理编码 locale 随应用语言；城市名专名表只对中文生效（不机翻）；缓存迁移（原生 v2 + 语言守卫、Web CACHE_VERSION 6→7）。原生随本版出；Web 只入仓不部署（见卷首） | [140] WI140-1..5（双端同表/五语齐备/中文零残留/取数接线/缓存 v2）；Web verify_rustweb §40 同锁；K22-11 改指 |
| 5 | fix/single-delete-crash | 单删闪退根治：真机定界——落盘已成、崩在首页行集呈现同步窗；结构因 = 行集口径双源（`shownRows` 注册对账派生与 List 渲染即席拼装两处独立维护）。重构为单源派生：新增 `MomentHomeRows.swift`（纯 Foundation：fold/cardRows/listRows 三函数 + 行身份命名空间化），List 改单一 `ForEach(listRows)` 平铺渲染、旧 `sublist()` 整组退役；派生规则与行视图本体逐项行为等价（SD141-4 表驱动 + 修饰多重集对账）。软删增提交点耐久行 `软删提交` + flushNow（死亡窗二分钉死）。新桥景 `home_row_delete_sync`（行注册 delete 动作驱动、四步） | [141] SD141-1..7；既有锁改判（HR69-5/7、CAP30、F30-14、DC120-2/4、全脚本构建遍数锁 58→59——app .swift 58→59 个），判据不放松、注沿革 |

各线定因、负对照与行为等价账全账见各自报告：refactor_undo_history_
core.md、fix_search_capsule_glyph_size.md、feat_avatar_longpress_
gate.md、feat_weather_i18n.md、fix_single_delete_crash.md。

## 二、合流对账（逐项实测）

- **合流方式**：五线依次 `git merge --no-ff` 入 release/0.9.80（序
  撤销 → 胶囊 → 头像 → 天气 → 单删）。冲突仅 verify_ios.sh 一文件、
  每线一轮：五线均在 AU132 后同位追加新组 + ALL PASS 汇总行——逐轮
  以「既有组全保留 + 补块尾 fi + 新组接入、汇总行取连续并集」解，
  终态组号 [65]–[141] 连续、无缺号；其余文件（MomentHome.swift、
  MomentEditorModel.swift、MomentBridgeUITest.swift、build-app2.sh、
  五语包等）全自动合入。
- **组号**：[137]/[138]/[139]/[140]/[141] 与各线预留号段逐一吻合，
  无冲突、组版无改判。
- **语义接缝逐项核**（自动合入面）：胶囊恒等定义在重构后 MomentHome
  中在位（`searchIconIn { f15 }`、`searchIconOut { groupFontSize }`）；
  天气 `displayText` 呈现点首页两处在位；HomeRows 三委托与单一
  `ForEach(listRows)` 在位、`sublist(` 零残留；撤销场景改判名
  （no_record_on_focus / no_phantom_records）与新景 home_row_delete_
  sync 注册在位；build-app2.sh 中 target 17.0 与 homerows 遍登记
  （59 遍 + homerows.o 链接行）共存。
- **五语包**：头像 +2 键与天气 +20 键合流后五包各 **500 键齐平**，
  两线新键逐包在位（AV139-6 / WI140-2 合流终态实测绿）。
- **计数锁/棘轮**：app .swift 58 → **59 个**（MomentHomeRows.swift
  新增，单删线）；棘轮 CNT=406 / PRES=1408 帽逐值未抬，FLOOR
  34 → 35 为单删线登记项（HR69-5 的 -ge 门槛一行，见其报告 §六）。

## 三、本机验证（合流终态，bump 前）

- swiftc -parse：全 59 文件过（本机 Swift 6.4.2）。
- verify_ios.sh 双跑：**885 ✓ / 6 ✗** 两跑一致、绿集恒等；6 红与
  基线（`9edf99b` 净树实跑 873 ✓ / 6 ✗）逐字同集（ipa/Assets.car/
  开屏 json×2/语言包/SG49-4 样本，皆产物缺失环境红，tree 构建后
  自清）；绿增量恰 12 行 = UR137×2 + CP138 + AV139 + WI140 +
  SD141×7，与五线新组逐项对应、零计划外增减。
- 类型面终验在 tree 冒烟构建段（见收口附注）。

## 四、装机后验收清单（§四格单）

1. **撤销/重做（本版主格）**：桥景 `undo_redo_roundtrip` **全 8 步**
   （现行委托链量法）复跑全过；**三指实滑对账**——真机编辑页键入
   一段后三指左滑/右滑，Diag 判读按 refactor_undo_history_core.md
   §九：键入见 `EDIT undo feed push … src=text`（每爆发段一条）、
   手势见 route 行后跟 `余栈` 且深度按真实编辑数递减、焦点切换
   （点块/辞焦再入）不产生任何 feed push / dedup 行、撤销后切块
   再回来 redo 仍可用且步进达标的态、`EDIT undo barrier` 行恒零
   出现。第一次三指滑肉眼可见撤销为用户终判。
2. **胶囊两格**：① 触发面「搜索」文本与放大镜视觉同大、中心齐平；
   展开面图标与输入文本视觉同大。② 大字号档（Dynamic Type 放大
   2–3 档）下两面比值不漂（恒等式应然，目检确认）。
3. **头像五项**（feat_avatar_longpress_gate.md §五）：① 常态点按
   标题头像不开选图器/选择框，Diag 见 `EDIT avatar tap gated`；
   ② 长按约半秒出蓝环（Diag 见 `EDIT card edit enter __avatar__
   (avatar)`），松手不直接开换图面、再点按才出；③ 点任意块行/
   完成收尾后蓝环消失；④ 手势预览页 6 条、头像条在长按拖拽条
   之后，五语切换文案齐；⑤ 桥景 `settings_surface_roundtrip`
   手势页 rows 读数应为 **6**——该景判据为 `rows > 0`、未锁 5，
   无须改指，复跑时按 6 对账（本条即头像线登记项的组版处置）。
4. **天气非中文实显一格**：切任一非中文语言后看首页天气行——
   状况文按该语言出文（彩云键解析/和风 lang 回文）、城市名形态
   本地化、切回中文不串文（缓存语言守卫）；自填 key 拒绝文案等
   既有面不回潮。
5. **设置 7 步结转**（0.9.79 §四主格随本版复跑）：桥景
   `settings_surface_roundtrip` 全 7 步全过 + 手指逐行真点七页
   各进各回、`SET route` 成对行对读；target-17 等价面抽查
   （权限页麦克风/日历/提醒、桥页 Live Activity 状态行、字体面）
   顺带一眼。
6. **单删格**（机会合流成立）：桥景 `home_row_delete_sync`
   **全四步**全过（基线快照 → 行删除呈现同步 → 撤销回基线 →
   再删直提收敛）+ `delete_burst_roundtrip` 回归全过（连删面不
   回潮）；**真机单删复走查**：首页行左滑删除一篇，Diag 应见
   `软删提交` 与 `APP home rows sync +0 -1` 连续落行、撤销窗
   正常、进程存活。
7. **历版结转项**（不在本版口径内冒充已验）：0.9.78 §四的权限页
   四景、图片 disk hit 判读、审计 §五复验 8 条继续结转。

## 收口附注

- **tree 冒烟**：bundle 通道同步（基点取 tree 实存尖 `3b94d2b`——
  0.9.79 冒烟尖，delta bundle md5 `f00b6b5acd625da6561027cf9d689d5f`
  对账一致；/data 余 6.4G、未触发清理），`smoke_ios.sh` 全量
  **ALL GREEN**（cargo test → FFI 重建 → ipa 构建 → verify 组
  [65]–[141] ALL PASS）。构建段一次过，无组版构建门修复笔（对照
  0.9.78 两笔、0.9.79 零笔）。
- **ipa 账**：`~/workspace/your_files/Moment-0.9.80.ipa`，12,617,655 B，
  md5 `fa108cb8c888a0fde809b59bc5e996d1`（与 tree 原文件逐值一致），
  无 PlugIns；包内实读 CFBundleShortVersionString 0.9.80 /
  CFBundleVersion 107 / MinimumOSVersion 17.0。
- **机会合流**：单删线（fix/single-delete-crash，`1251c05`）在 merge
  封口前落码，成立并已合入（§四第 6 格随版执行），无留待 0.9.81 项。
- **Web 腿**：不动，生产戳保持 `e332c6c04f`；天气线 Web 源码只入仓
  未部署，§8 余量账留 Web 组版处置。
- **推送尖**：见本笔提交后的 main 尖（ls-remote 核远端 == 本地尖为
  准）；CI 结果以 github-mail-watch 邮件为准、本报告不冒充已验。

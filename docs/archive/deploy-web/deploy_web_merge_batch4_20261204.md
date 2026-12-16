# Web 合流部署批四轮终局报告（2026-12-04）

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-06（2026-12-06 文档精简批自 deploy 分支/历史提交回收）

五线 Web 面合流一次全量、一次部署（中途经线上复验抓出一件真缺陷、当批修复后重部署）：展开计数格式化（Web 面）、多选与系统文本选择冲突、卡面对齐（Web 面）、标签恢复（Web 面）、直角高亮防回潮探针。生产戳 **8c4edbb84a**（前戳 ac9654c792；中间戳 9e3e6eead6 见 §5）。

## 1. 合流账

- 基点：生产分支 feat/web-splash-rust-page 尖 8ac1bc6a；合流分支 deploy/web-merge-batch4-20261204，终尖 854e7713。
- 五线逐笔合入：807b4e29 展开计数（§65）、9244c91e 选区冲突（§66；verify_rustweb.sh 两节同位追加交错冲突按两分支原文逐节拼接解）、28c57dd2 卡面对齐（§67；verify + run_all 双冲突按探针名单并集解）、506117d1 标签恢复（原 §67 → §68 重排随合流笔）、ec9c75a0 直角高亮防回潮（原 §67 → §69 重排随合流笔；无产品码）。
- 锁号对账：合流树 §65 展开计数 / §66 选区冲突 / §67 卡面对齐 / §68 标签恢复 / §69 直角高亮，互不冲突、断言一条未丢；两份线报告（restore_hashtag、fix_square_highlight_corners）节号已同步重排并注明沿革（34a25686）。
- 合流中修复一红：§54 诊断覆盖普查报 countfmt.rs 未被清单认领（展开计数线新增文件未入 diag_coverage.manifest）——按清单既有纯函数形态（timeutil 同例：空锚 + 定性注）补登一行（3aaf1a08），§54 复跑绿。
- 后续两笔：81248513（§8 预算续更，见 §2）、854e7713（hashtag Enter 分发面修复，见 §4）。

## 2. §8 预算账（归因续更）

- 合并构建实测 wasm 4,772,590 B，超旧顶 4,770,073 共 2,517 B。定标链逐点实测归因（同环境同口径逐合流笔构建）：基点 8ac1bc6a 重建 4,769,289 B（与三轮批报告值逐值一致、无环境漂移）→ 展开计数 countfmt 单点 +1,091 → 多选禁选 CSS +128 → 卡面对齐 CSS +128 → 标签恢复（斜杠表项/图标/applyInline 前缀分支）+1,954 → §69 与 §54 补登零增量；合计 +3,301 B，逐项可归因、非异常膨胀。
- 主预算按先例以 8 KiB 粒度续加 8,192（1×8 KiB）→ **4,778,265**（81248513，§8 注释同步落账）；DIST 实测 7,880,998 B ≤ 8,105,580 B（含 SQLITE 增量预算）未触顶不动。
- 修复笔重建后 wasm 同值 4,772,590 B（JS 串位于填充段、md5 变而尺寸不变），余量 5,675 B。

## 3. 全量账

- 首跑（81248513 树，tree 执行）：cargo test 工作区 **314 过 / 0 败**（bomb 大夹具在盘预清后一次过）；moment-web 单测 **142 过 / 0 败**（countfmt 五语边界表 + hashtag 搜索映射在内）；verify_rustweb **ALL PASS**（§54–§69 全节含 §8 续更后预算）；冒烟 15/15 出口 0；探针原始 tally 47 PASS / 30 红，逐件判读如下（**引入红 = 0**）：
  - A/B 证既存 23：以生产基线 dist（8ac1bc6a 构建、wasm 与生产逐值一致）同探针双跑，23 件基线同红——bridge_input、batch3、list_cards、slash_anchor、root_dim、lightbox_page、menu_attach、page_transitions、weather、launch_readability、splash_replica、empty_states、tap_targets、a11y、img_reserve、img_firstframe、sw_update、click_dead、diag_ui、music_cover、pin_guide、idb_split、icon_unify。与三轮批 A/B 既存 23 件同族（成员随各轮时序浮动），归各归属线后续处置，不属本批账。其中斜杠面板族（slash_anchor、list_cards）基线同红，标签/对齐两线引入回归的嫌疑经 A/B 排除。
  - 单跑翻绿 5：card_menu、undo_granularity、backup_fresh、delete_undo、undo_toast_safearea（全量时序伪影，A/B 单跑双面皆绿）。
  - 判读口径 2：itc_fill（pass=73 fail=0）、svg_blob——断言全过、无 ALL PASS 字样，同前批口径认领。
  - 本批目标探针在合流树全 PASS：probe_multiselect_selection、probe_card_face_align、probe_selected_highlight，及 longpress_feel、multiselect、ms_check_left、occupied_readonly、gestures、shortcuts。
- 环境项：首跑 run_all 因新建 worktree 缺 tests/node_modules，浏览器套件全数 ERR_MODULE_NOT_FOUND（环境缺件、非代码面）——自补软链（指主克隆 tests/node_modules）后重跑即上行全量；cargo/verify 两段首跑已绿、未受影响。
- 修复后重跑（854e7713 树）：修复为纯 JS 资产串 + verify 断言、零 Rust 增量，cargo 段据此豁免重跑（判读如实记此定界）；verify_rustweb **ALL PASS**（§68 新增 JS 表断言在位）；浏览器段全量重跑——冒烟 15/15 出口 0，内部 ✗ 集合与基线 A/B 逐行一致（visual 3 件 / tails 1 件皆基线同红；list 的「tag chips with #」在重跑中读到无 # 文本，单跑双面皆绿且 TAGS 双面同为 `#标签甲`，系负载下量测伪影）；探针红集合与首跑判读集一致，尾段 8 件（demo_backfill_import、bridge_kill、multiselect、ms_check_left、occupied_readonly、longpress_feel、multiselect_selection、music_capsule）系 A/B 遗留 serve 占位未死透、重跑 serve 绑失败后遗留 serve 中途消失致 connection refused，换新 serve 单跑 **全 PASS**。引入红终局仍为 0。

## 4. 线上复验抓出的真缺陷（当批根治）

- **hashtag Enter 分发面漏收编**：斜杠面板有双分发面——点击走 Rust 侧 hooks/slash.rs 的 INLINE_ACTS（已收编 hashtag），Enter 键走 editor.js 面板 keydown 分支、读 JS 侧 INLINE_ACTS 常量表（editor.js:1909），该表漏 hashtag。后果：Enter 应用标签行时落入 slashApply 块转换路径，令牌剥除后无 `#` 产出（点击路径正常）。标签线 §68 锁只锁了 Rust 侧表与 applyInline 分支，未覆盖 JS 表。
- 定因链（证据分级）：线上全链探针 v1 选区臂红（结果 `#段落二`、选区文本消失）→ 差分三臂实证「选区被 `/` 令牌消费」为全行内项同规（bold 同法同形态）、非 hashtag 病，v1 选区断言前提与产品斜杠流设计不符、作废 → 折叠光标点击臂正常（`普通段落二#`）→ Enter 臂独缺 `#`（proven）→ 读码坐实双分发面漏一（proven）。
- 修复（854e7713，已推送双分支）：JS 侧 INLINE_ACTS 补 hashtag 与 Rust 侧双面同集；§68 锁新增 JS 表收编断言防再漏。复验见 §6（全链探针 v2 按设计路径重测：导入 → 胶囊 → 点击臂 → Enter 臂 → 搜索双形态 + 负对照，生产域 ALL PASS）。

## 5. 部署账

- 生产分支快进两段：8ac1bc6a → 81248513 → 854e7713，deploy 分支同尖，ls-remote 对账一致。
- 归档：中间戳 **9e3e6eead6**（wasm md5 9e3e6eead6a940cfec2c29964a321a70）与终戳 **8c4edbb84a**（wasm md5 8c4edbb84a6666e3018d25458415115f）双归档在案（releases/，各 28 文件、7,880,998 B）。部署产物 = tree 全量验过的同一 dist（tgz 分片拉回本机、md5 逐值一致：中间 118372f10778efda84ce54dfdea83d2a、终局 7b7b748e8bf58165d262dd7a7b2df09b）。
- 部署：staging 注入线上 `__APP_CONFIG__` 块（127 B、同锚点 MN-APP-CONFIG:INJECT）后以仓内单源 deploy_api.py（md5 4e941258）直传 canopies-moment production——中间 deployment 64a9daf8.canopies-moment.pages.dev（28 文件、11 增量），终局 deployment be1f89fe.canopies-moment.pages.dev（5 增量）；staging 用后销毁。中间戳即 §4 缺陷的承载戳，已被终戳取代、线上停留约 40 分钟（该窗口内 Web 端斜杠标签仅点击可用、Enter 无效）。
- 对账：verify_live 主域 canopies-moment.pages.dev 两戳均 **LIVE == ARCHIVE**（sw VERSION 与 wasm md5 双逐值）；副域 mynote-rustweb.pages.dev 本轮自本机与 tree 两路均不可达（同前批抖动形态；同一 Pages 部署双域同服，深验以主域为准）。

## 6. 线上复验（终戳 8c4edbb84a，全数收官）

| 项 | 证据 | 结论 |
|---|---|---|
| 展开计数格式化 | 无浏览器探针面（该线设计即单测 + 源锁）：moment-web 单测 142 全过含五语边界表、§65 锁绿、合流树列表族探针全过 | ✓ 以单测/锁/戳对账认领 |
| 多选与系统文本选择冲突 | probe_multiselect_selection 直打生产域 ALL PASS（双引擎） | ✓ 卡面 prefixed 禁选三件套上线、编辑面负对照成立 |
| 卡面对齐 | probe_card_face_align 直打生产域 ALL PASS | ✓ 标题/胶囊口径向图片卡收敛上线 |
| 标签恢复 | 全链探针 v2 直打生产域 ALL PASS：夹具导入 → 卡面胶囊 `#旅行日记` 派生（对照篇负对照无胶囊）→ 斜杠 23 行 → 点击臂与 Enter 臂均于折叠光标处插入 `#` → 搜索裸值双命中 / `#` 值仅命中带标签篇（负对照成立） | ✓ 菜单/渲染/搜索全链闭合，Enter 分发面修复在线生效 |
| 直角高亮防回潮 | probe_selected_highlight 直打生产域 ALL PASS | ✓ 选中描边同心锁 + 探针上线（Web 无产品码） |

## 7. 环境与清理账

- tree 串行令牌：起跑时 0.9.110 冒烟在跑，等其 ALL GREEN 收口（01:56）后才开本批构建/全量；其后与 0.9.111 组版、体积治理两条并行线共存（重跑段 serve 占位事件见 §3）。
- 磁盘：起跑前 /data 余 2.3G → 清已收口线残渣至 4.2G（/data/tmp 12-03 探针残渣全清 + 已收口工作树 wmb2/b107/Moment-buildsplit/metrics-wt，逐项核无在跑进程引用；工具链面未动）；途中 Moment-b4 的 debug target（1.9G）在 cargo 证据落盘后清除、A/B 基线 worktree 两次用后即删；收官 /data 余约 3.9G。
- 本机：deploy_api.py 依赖 blake3 缺件，以临时 venv 补齐（未动系统 Python）。

## 8. 数据四维交代

- 实时性：部署字节即全量验过字节（tgz md5 链 tree → 本机逐值一致），verify_live 主域双值对账即时收敛；标签搜索映射的改值即时收敛已由 storage/web 单测锁定。
- 准确性：戳由 wasm md5 派生、归档与线上逐值同；§8 归因定标链的基点重建与上批报告值逐字节一致，环境漂移未混入归因；§ 编号 §65–§69 顺接无撞号、五语键集 parity 锁在位（562 键）。
- 完整性：五线 Web 面全量入批、无静默丢弃；探针红项 30 件全数有归属（既存/时序/口径），修复后重跑红集合与判读集一致；Enter 缺陷在当批内发现、当批根治、当批复验，未带出批外（中间戳停留窗口如实记于 §5）。
- 可靠性：全量合并跑一次为纲（修复笔以零 Rust 增量定界重跑 verify + 浏览器全段，定界据如实登记）；红项以基线 A/B 复刻消费方口径判读而非自比；产品判据未动，判据变化仅 §68 断言增强（锁 JS 分发面）与 §8 预算归因续更。

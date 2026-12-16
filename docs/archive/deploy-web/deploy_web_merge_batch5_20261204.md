# Web 合流部署批五轮终局报告（2026-12-04）

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-06（2026-12-06 文档精简批自 deploy 分支/历史提交回收）

两线 Web 面合流 + 体积治理叠入，一次全量、一次部署：卡面胶囊去 #（§70）、首页头像 Web 面（§71），及 wasm 体积治理四笔（CSS 空白折叠 / wasm-opt -Oz 后优化段 / §8 按治理后实测重定标）。生产戳 **acd6ab92cb**（前戳 8c4edbb84a）。

## 1. 合流账

- 基点对齐：批五合流分支 `deploy/web-merge-batch5-20261204` 原基点为批四旧尖 81248513；本轮先以 merge 笔 `45d5fe73` 合入批四终尖 `e03cb4f7`（生产戳 8c4edbb84a），批四终笔 854e7713（editor.js JS 侧 INLINE_ACTS 补 hashtag）随入、ort 策略零冲突。合后双面核对：editor.js:1909 JS 表与 slash.rs:8 Rust 表同集含 hashtag，Enter 臂回归在位（静态面；行为面见 §6 线上全链）。
- 治理叠入：`chore/wasm-size-govern-20261204` 四笔逐笔 cherry-pick（39505c16 CSS 折叠、7b4c267b wasm-opt 段、5829009e §8 重定标、8f50d50c 治理报告回填），与批五载荷零文件冲突、全干净入。合流终尖 **8f50d50c**，生产分支 `feat/web-splash-rust-page` 与合流分支双双快进/推送至同尖，ls-remote 对账一致。
- 锁号终局对账：§70 胶囊去 # / §71 首页头像，节序 §62–§71 连续无撞号；与原生侧交叉引用复核——去 # 原生锁 [227] TH227 报告引 §70 ②③ 为 Web 面断言、头像原生组 PA230 与 Web §71 同线双面，沿革注两齐。

## 2. §8 首实测（新预算口径）

- 合流树 tree 构建实测：主 wasm **4,185,907 B**（治理线在批五旧尖实测 4,185,903，合流增量仅 +4 B——批四终笔 JS 串位于数据段、与批四账「md5 变而尺寸近恒」同型）；新预算 **4,399,104 B**，**余量 213,197 B**——批五预核的 0.6–2.4 KB 临界告急经治理结构性解除，未动预算吸收增长。
- dist 总量 7,067,917 B（28 文件），DIST 预算 8,105,580 未触。verify_rustweb §8 在 tree 真 dist 上 ✓。

## 3. 全量账（tree，合流树 8f50d50c）

- **合流树 cargo 全测（prep 硬门禁）**：`cargo test -p moment-web` **146 过 / 0 败**（批四 142 + 去 #/头像新测）。
- run_all 一次：冒烟 **15/15** 出口标记齐；verify_rustweb **ALL PASS**（§54–§71 全节）；探针 31 红逐件判读如下（**引入红 = 0**）：
  - 与批四终局基线同集 30：A/B 既存 23（bridge_input、batch3、list_cards、slash_anchor、root_dim、lightbox_page、menu_attach、page_transitions、weather、launch_readability、splash_replica、empty_states、tap_targets、a11y、img_reserve、img_firstframe、sw_update、click_dead、diag_ui、music_cover、pin_guide、idb_split、icon_unify）+ 时序伪影 5（card_menu、undo_granularity、backup_fresh、delete_undo、undo_toast_safearea）+ 判读口径 2（itc_fill、svg_blob，断言全过、无 ALL PASS 字样，同前批口径认领）。
  - 出基线 1：probe_longpress_feel——治理线同型先例（满载合跑时长按迟滞），以同一合流 dist 新 serve 单跑 **ALL PASS**（单跑时负载 0.38），定性负载抖动、非本批引入。
  - 本批目标探针在合流树全 PASS：probe_card_face_align、probe_multiselect_selection、probe_avatar_button、probe_selected_highlight、probe_multiselect、probe_ms_check_left、probe_occupied_readonly。
- cargo 工作区段一红：`avatar_tests::bomb_package_imports_via_staging` 报 Sqlite DiskFull——run_all 期间 /data 余量被本线 target 压至约 1.2G、低于该测试 ≥1GiB 级 staging 展开面所需（治理线、0.9.111 线同型环境因，均在腾盘后单跑通过）。本线按清理规矩腾盘至 3.6G 后单跑 moment-storage 全组 **30 过 / 0 败**，测试与断言一字未动。

## 4. 部署账

- 部署产物 = tree 全量验过的同一 dist：tgz 分片拉回本机、md5 逐值一致（8779b1188a2bb7193a361c11cb6c4bc8，2,677,172 B）；归档 **acd6ab92cb** 在案（releases/，28 文件、7,067,917 B，wasm md5 acd6ab92cbcdc22700bcdc2b81aaada4）。
- staging 注入线上 `__APP_CONFIG__` 块（127 B、与批四账逐值同长、同锚点 MN-APP-CONFIG:INJECT）后以 deploy_api.py（md5 4e941258）直传 canopies-moment production：deployment **dc032651.canopies-moment.pages.dev**（28 文件、8 增量）；staging 用后销毁（留 /tmp 临时区）。
- 对账：verify_live 主域 canopies-moment.pages.dev **LIVE == ARCHIVE**（sw VERSION 与 wasm md5 双逐值）；副域 mynote-rustweb.pages.dev 本轮自本机与 tree 两路均不可达（同批四抖动形态；同一 Pages 部署双域同服，深验以主域为准）。

## 5. 线上复验（终戳 acd6ab92cb，直打生产域）

| 项 | 证据 | 结论 |
|---|---|---|
| 胶囊去 # 呈现 | probe_card_face_align 生产域 **ALL PASS**；hashtag 全链探针实读标签篇胶囊文本 = `旅行日记`（无 #）、对照篇无胶囊 | ✓ 去 # 形态上线 |
| hashtag Enter 臂回归 | 全链探针（本批新写 tests/probe_live_b5_hashtag.mjs，随本报告入仓）：夹具导入 → 斜杠 23 行 → 过滤首行 hashtag → **Enter 臂**于段落插入 `#` 且令牌消费（`#旅行日记 正文甲#`）→ **点击臂**同果（`正文乙#`）→ 搜索裸值/`#` 值双命中、 `#` 值不命中对照篇（负对照）——**ALL PASS** | ✓ 批四 854e7713 修复在合流树未回退、在线生效 |
| 首页头像全链 | 全链探针（本批新写 tests/probe_live_b5_avatar.mjs，随本报告入仓）：默认恐龙（svg、无 data 图）→ 置 google_avatar 呈账号级 → 长按 480ms 进编辑态（.editing + 挂起核对）→ 选图写入 profile_avatar 呈编辑级、重载保持且盖过账号级 → 再长按出菜单恢复默认、回落账号级 → 清账号回落恐龙——**ALL PASS** | ✓ 三级派生与长按编辑门禁在线闭合 |
| 多选选区冲突 | probe_multiselect_selection 生产域 **ALL PASS**（双引擎；编辑面负对照成立） | ✓ §66 口径在线保持 |

头像探针方法学留账（探针侧、非产品面）：首跑长按未进编辑态，定因为开屏驻留层（1500ms）截获指针——等开屏退场后同路径即过（产品侧 Diag `HOME avatar edit enter (web)` 实证、命中点 elementFromPoint 在 wrap 内）；选图段 Playwright 的 locator.click 会被 filechooser 拦截挂起，改以 setInputFiles 直设 files 触发同一 onchange 处理链（产品 click→chooser 路径属真机手验面，探针未冒充覆盖该段）。

## 6. 环境与清理账

- tree 串行令牌：起跑四查全过（无同类进程 / 负载 0.12 / /data 余 3.9G / 根卷余 2.8G）；binaryen-133 在 tree `~/tools` 在位、build.sh 定位序命中。
- 磁盘：构建+全测期间 /data 一度降至约 0.9G；按清理规矩逐项清已收口线（清前逐项核无在跑进程引用、工具链面未动）：Moment-b4 的 rust/target（409M，批四已收口）、Moment-108 的 rust/target（2.3G，0.9.111 已出包收口、克隆本体保留）、旧 release 克隆 Moment-release-0995/0998（各 96M，111 线同型先例）——回收约 2.9G 至余 3.6G；收官余约 1.9G（Moment-b5 target 在置，待下批复用或按规矩清）。
- 本机：deploy_api.py 依赖 blake3 以临时 venv 补齐（未动系统 Python）；bundle 同步未被安全检查拦停，全程直通。

## 7. 数据四维交代

- 实时性：部署字节即全量验过字节（tgz md5 链 tree → 本机逐值一致），verify_live 主域双值对账即时收敛；头像三级派生为 localStorage 事件驱动重读（代际信号），线上探针重载/改值即时收敛实证。
- 准确性：戳由 wasm md5 派生、归档与线上逐值同；§8 合流实测与治理线旧尖实测仅差 +4 B 且归因在案（JS 串数据段），环境漂移未混入；§70/§71 与原生 TH227/PA230 交叉引用复核一致。
- 完整性：批五两线 + 治理四笔全量入批、无静默丢弃（合流 merge/cherry-pick 全干净、verify 节序 §62–§71 连续）；探针红 31 件全数有归属（既存/时序/口径/负载），引入红 0；线上四项复验全链闭合含负对照。
- 可靠性：全量合并跑一次为纲；两处单跑复验（longpress 负载抖动、bomb DiskFull 环境因）均以同一合流产物/同一测试本体复跑定界，判据与产品代码未动；合流树 cargo 全测硬门禁（prep 未跑项）已在 tree 补跑全绿后才部署。

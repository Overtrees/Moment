# Moment Rust Web 回归测试矩阵

> **文档元信息**：状态【现行】· 适用端【Web + 原生桥景】· 最近核对 2026-12-16
> 定位：Rust Web 回归测试矩阵与守门清单：日常按改动点与联动消费方分流、全套与静态门入口；原生桥景测试面见第三节。
> 事实源：Web 回归覆盖面以本文为准；更新触发：冒烟/探针增删或判据变更时。

**本文目录**：

- [〇、运行口径](#〇运行口径)
- [一、回归矩阵](#一回归矩阵)
- [二、脚本索引（批 13 P-D6，2026-11-23 建）](#二脚本索引批-13-p-d62026-11-23-建)
- [三、探针与桥景纪律](#三探针与桥景纪律)

## 〇、运行口径

日常入口：`bash tests/run_scenarios.sh <名称…>`。默认粒度是「改动点
+ 联动消费方」：点切片名（如 `md-bistate`）、单套件名（如
`probe_md_bistate` / `probe_md_todo_toggle`），或 `--from-diff` 按改动文件自动选（`--base`
默认 `origin/main`；`--dry-run` 只打印不跑）。`--live` 打线上，
`--build` 先生产构建，`--list` 列切片与场景。套件与路径映射以脚本为
真源，对照见下方「场景分流」。不要因为改了某页一处就跑整个大场景。
推送或部署前，浏览器侧只复跑本批这些定向套件，不默认跑全套。

全套入口：`bash tests/run_all_tests.sh`（本地构建+起服务+全套冒烟+专用探针；
`bash tests/run_all_tests.sh --live` 对线上地址跑全套冒烟与探针）。
仅跨层大改（壳、SW、默认存储、编辑器架构）或明确要求时使用。
iOS 测试与出包质量门见 [`docs/WORKFLOW.md`](./docs/WORKFLOW.md) 第四章。
任一 ✗ 或脚本异常 → 总结为 SOME SUITES FAILED 并以非零码退出。

执行机位：日常场景定向可在本机跑；全套默认仍在验证机执行（口径以
`DEVELOPMENT.md` 三与 `docs/WORKFLOW.md` 2.2 为准）。本文矩阵各行内
带日期的历史登记中出现的「box」指当时在用的旧云机——该机已
退役（2026-12-02 裁定不再充值、统一由验证机接替），历史登记
不回改、按此对照读。

验证合并跑口径：全量验证不按线/批逐个跑，各线只做落码 +
本线定向切片/套件（`run_scenarios.sh`），全量门禁在合流后的统一树上
按本批动过的消费方复跑，三门（文档 / 静态 / `cargo test`）仍合并跑
一次（全文见 `DEVELOPMENT.md` 第三章）。探针起手纪律（就绪门、
禁固定睡眠）与桥景测试面见第三节。

分级现行账（2026-12-08）：deploy 档 35 支（W-b 数据面
五支升档：`probe_import_merge_gate`、
`probe_dualwrite_drift`、`probe_dualwatch`、
`probe_char_kill_restore`、`probe_kill_inflight`；
纯 SQLite 默认切换新增 `probe_sqlite_default`，
dual 专测两支钉显式 dual），
known-red 基线清零（`tests/l1_known_red.txt` 无登记红，
存量 4 红已根治，账见
`docs/reports/v0.9.md`）；FFI 契约
94 项（Phase 3b +16 至 72、ios_sync 入店 +1、摘要回退 +1 至 74；导出整链 MD +1/斜杠 +2/HTML 块模板 +13 至 90，任务36 流式文件面 +2、未解析音乐骨架判定+模板 +2 至 94），双端复用率 17.74%（导出整链合流后，口径见
`docs/reports/v0.9.md` §7）。
行为锁 W-a（2026-12-07）：CI 与 `run_all_tests.sh` 的
cargo 门为 `cargo test --workspace` 全量（ffi/web/
storage-worker 190 测入门，此前只跑 core+storage）；
`scripts/verify_gate_hygiene.py` 守密钥通用扫描与
退役残留段内扫（登记作用域、词边界，禁全域裸词）；
`tests/l1_manifest.json` 每探针带 `lock_contract`
（behavior/structure/diag，结构/日志探针不计入行为
覆盖账），`ios_scenes` 登记 iOS 66 行为景打标
（release-e2e 17/nightly 39/ondemand 10，真机桥跑；
I1 editor_session、ios_sync attach_store 景）。
账见 `docs/reports/v0.9.md`。
Phase 3 文本下沉（2026-12-07）：文本规则单源迁
core 四模块（preview/fmt/export_text/text_rules），
FFI 33→52 项；行为锁 = core 单测（每函数边界 +
分叉裁定例）+ ffi `text_sink_ffi_contract`（FFI
== core）+ checksum 契约表 52 项；双端副本零残留
由 verify_rustweb §26/§54/§65/§77 与 verify_ios
[6]/[81]/[222]/[240]/[259] 改判锁守。账见
`docs/reports/v0.9.md`。
行为锁 W-c（2026-12-07）：集成面三支入册——搜索
命中口径 `probe_search_hits`、附件失败面
`probe_attachment_failures`（均 L2/nightly/behavior），
桥 relay 行为单测 `bridge/relay/worker.test.mjs`
（scope 负测全集，CI 跑）；Swift 面 scope 负测待
iOS 场景补。账见
`docs/reports/v0.9.md`。
Phase 4 消融批（2026-12-07，合流 main ea94001）：
回收/base64/fnv 纯逻辑单源入 core（fmt 已由
Phase 3 A3 先行、本批重复实现合流销账），行为表
随迁 core 单测 + FFI 契约测双跑
（recycle_ffi_contract）；verify_rustweb §46、ios
[120] DC120-3/[218] RP218 改判锁 core 定义恰一 +
端侧门面委托 + 实现零残留（负对照：旧实现形复活
即红；§65/[222] CF222 以 Phase 3 锁面为准），宿
主抽段表驱动只余保留登记的 collectRefs/footprint
与 HomeRows 派生面（FFI 链接桩仅链接缝、不作行为
证据）。FFI 契约 52→56（回收四函数）。账见
`docs/reports/v0.9.md`。
Phase 3b A5 任务翻转下沉（2026-12-08）：MD 预览
任务勾选纯文本翻转单源入 core `md_toggle_task`
（复用 fence_start/list_marker/task_split 解析原
语），Web 直调、iOS 经 FFI `mdToggleTaskJson`，
双端行扫描副本删除；分叉取 core 口径（无空格
任务计入、有序续项逐项计、围栏缩进/info、$$ 独
占行、ASCII 数字、引用剥层上限）。行为锁 = core
单测 `md_toggle_task_*` 四测（裁定例 + 负对照）
+ ffi `md_toggle_task_ffi_contract` + checksum
契约表 94 项；接线与零残留由 verify_ios [253]
RD253-2 改判锁守。
CI 门禁合并去重（Phase2/W-d，2026-12-07）：同一判据
在 CI 只跑一处，本地单跑任一门仍全跑。① i18n 深检
（`scripts/i18n_deep_check.py`）：CI 由 verify_rustweb
§7 实跑，成功后 workflow 置 `MOMENT_I18N_DEEP_DONE=1`，
ios_static [9] 只登记结论跳过重复（[9] 其余子检含
7c 豁免棘轮照跑）；不带开关本地跑任一门深检全跑。
② 桥清单对账：CI 只跑 ios_static [16]（B16-15 集合
相等 + 47 件钉、B16-24 分发/scope/哈希/连接器超集），
`check_manifest_sync.py` 独立步已删（其离线判据为
[16] 真子集），脚本保留供 `--live` 人工跑；[16] 若
移出静态段须恢复独立步。两不变量由
`verify_gate_hygiene.py` 守（顺序/双跑回潮即红）。
③ Diag 普查三处不合并、登记如下：verify_rustweb §54
（Web `diag_coverage.manifest` × Web src 锚/检测路径/
全文件认领）、ios [181] DC181（iOS DiagCoverage 模块
× 文件/面/探针/锚/判读键双向对账）、ios [211] DD211
（iOS 决策锚 + MCP 路径逐 token 验真）。§54 与 iOS
两组语料不交（Web vs Swift）；[181]/[211] 共读
DiagCoverage 清单但判据维度不同（覆盖有无 vs 决策
可解释 + 桥侧可达），合并须改 verify_ios.d 且省时
可忽略，不合。

静态一致性检查（不起浏览器）：`bash scripts/verify_rustweb.sh`
——核对五语言包键集一致、样式四模块齐全且拼接顺序
（tokens→base→editor→panels）、dist 产物齐全、sw.js 版本戳
与 wasm md5 一致、i18n 占位符跨包一致与僵尸键零容忍
（第 7 节硬门禁；疑似漏译仅警告）、dist 体积预算门
（第 8 节，批 13 P-D4）、串行同帧防回归静态锁（第 9 节：
离页舞台 .editor-stage.leaving 不得含 position:fixed、
列表渲染分支须以 editor_slot.is_none() 为门）、备份确认
底表进场无位移静态锁（第 10 节：@keyframes sheetIn 不得
含 transform、.backup-modal 的 animation 须仍指向
sheetIn）、根色写入收口静态锁（第 11 节，2026-11-24
图片页化后改：editor.rs 的 apply_root_bg 只准两处既
有先行写入点形态——先行值 = effective_bg 直算同值
落盘，出现计数恰 2 且形态全合；src 全域零残留锁——
压暗栈/浮层在场派生输入/LBX 打点等已退役符号在任
一 .rs（含注释）再现即判红）；任一失败以非零码退出。

### 场景分流（日常入口，2026-12-06）

原则：只跑这次改动的功能（或修复、调优）以及跟它联动的消费方，
不要默认跑全套，也不要只改编辑页一处就跑整个 `editor`。一次可传
多个名称，脚本会去重。新功能先补或扩对应探针再跑它。`--from-diff`
是起点，知道更窄就显式点名；映射到宽内核或跨层文件时脚本会提示。
`smoke-rustweb-gaps` 只留在全套入口。

联动消费方（常见，路径细则以脚本 `PATH_RULES` 为准）：

- 改 `md.rs` / 双态呈现：除编辑双态外，带上列表摘要、导出、Wiki
  与标签派生（`--from-diff` 会自动带）。
- 改存储 / IDB：带上置顶指南、种子与编辑页重开持久。
- 改测试文件本身：只跑该套。
- 只改文档 / 本入口脚本：不跑浏览器，改跑 `verify_docs.sh`。
- 跨层（壳、SW、默认存储、编辑器架构）：不要只跑紧默认，考虑对应
  整面场景或全套 `run_all`。

切片（日常默认粒度，套件名单以 `bash tests/run_scenarios.sh --list` 为准）：

- 编辑：`md-bistate`、`slash`、`wiki`、`highlight`、`blocks`、
  `editor-input`、`twocol`
- 标题 / 拖拽：`title`、`drag`
- 列表：`list`、`card-menu`、`multiselect`、`swipe`
- 存储：`idb`、`pin`、`seed`（含 `cargo test -p moment-web seed_`）、
  `backup`
- 壳：`splash`、`sw`、`chrome`
- 媒体：`weather`、`music`、`image`、`attach`
- 设置：`i18n`、`settings-page`、`a11y`、`visual`；桥接：`bridge`
  （整面仅此两套，可直接当切片用）

下面八个场景是整面上限分组，只在该面大面积改过时用。

| 场景 | 消费面（改到这些就跑） | 套件（真源 `tests/run_scenarios.sh`） |
|---|---|---|
| `editor` | 编辑器、`md.rs`、斜杠与 MD 双态套用、正文高亮/块渲染、Wiki | `smoke-rustweb-w2` / `w3` / `highlight` / `blocks` / `editor2` / `wiki`；`probe_md_bistate`、`run_host`、`slash_anchor`、`inline_paint`、`tag_derive`、`canvas_focus`、`undo_granularity`、`shortcuts`、`twocol_flow_span` |
| `title-drag` | 标题坞、块拖拽与拾起 | `smoke-rustweb-tails`；`probe_title_geom`、`title_dock`、`drag_sort` / `pickup` / `handle`、`lift_surface` |
| `list-cards` | 列表、卡片菜单、多选、滑动删除/置顶 | `smoke-rustweb-list` / `tails`；`probe_list_cards`、`card_menu`、`card_face_align`、`selected_highlight`、`multiselect`、`ms_check_left`、`longpress_feel`、`gestures`、`swipe_mouse`、`occupied_readonly`、`b_group`、`batch3`、`delete_undo` |
| `persist` | `persist`、种子、IDB、置顶指南、导入导出/备份 | `smoke-rustweb`、`smoke-rustweb-export`；`probe_idb_split`、`pin_guide`、`storage_mode`、`demo_backfill_import`、`seed_placeholder`、`backup_fresh`、`recycle_bin`、`load_stock`、`state_resilience`；另跑 `cargo test -p moment-web seed_` |
| `shell` | 开屏、SW、救援层、页面转场、根色、安全区 | `smoke-rustweb-misc`；`probe_launch_readability`、`splash_replica`、`sw_update`、`rescue`、`page_transitions`、`root_dim`、`empty_states`、`bottom_slot_stack`、`undo_toast_safearea`、`banner_radius`、`editor_bg_seam` |
| `media` | 天气、音乐卡、图片页、附件 | `probe_weather`、`music_cover` / `music_capsule`、`img_reserve` / `img_firstframe`、`lightbox_page`、`attachment_open`、`menu_attach`、`itc_fill`、`svg_blob` |
| `bridge` | 原生桥输入管线 | `probe_bridge_input`、`probe_bridge_kill` |
| `settings` | 设置/备份页、语言包、诊断页、视觉壳与无障碍 | `smoke-rustweb-settings` / `i18n` / `visual`；`probe_diag_ui`、`a11y`、`tap_targets`、`click_dead`、`secondary_text_aa`、`avatar_button`、`icon_unify` |


### 套马与产品分诊（2026-12-06 沉淀，可复用）

线上 / `--live` 红项先定性再改码：

1. **同机本地复现**：用仓内夹具或同一构造步骤在本机复现；仅线上
   偶发先查就绪门与环境。
2. **对照产品口径**：打开 DESIGN / 既有 AL 规则（如 AL-5 焦点转移即提交
   （2026-12-07 改判）、双态回车分工）。产品行为符合定案 → 改断言（套马）；
   不符合 → 改产品并补探针。
3. **常见套马类**：
   - UI 类名漂移（设置语言行 `.set-row` → `.list-item`；诊断页
     旧「复制全部 / 刷新 / 清空」→ 现行日志卡 +「导出」）。
   - 双态下 Enter 会拆段：构造多行代码/列表应用 `Shift+Enter`
     软换行同进一段再提交，或按双态断言改期望。
   - 游程宿主下 `activeElement` 无 `data-bid`：跨块方向键断言
     改读选区 / 块 `bid`，勿读焦点节点属性。
4. **导出 MIME**：无类型 Blob 经 fetch 后可能报 `text/plain`；
   嗅探须覆盖空类型、`octet-stream` 与 `text/plain`，否则 HTML
   内嵌图会写成 `data:text/plain;base64`。
5. **改断言必注血统**：在探针旁注释写清「产品未变 / 何口径 /
   何提交」，避免下一轮再当回归。

## 一、回归矩阵

| 页面 / 模块 | 覆盖点 | 脚本 |
|---|---|---|
| 核心库（core/storage） | 备份 ZIP 双向互通、导入全量替换、FTS 搜索、HTML 桥、MathML 公式渲染；测试体系 T-1+T-3（2026-11-25 落地）：默认门禁 = 程序化原生夹具（core/tests/native_fixture.rs 全块类型往返 + 迁移通道不动点；storage/tests/native_pipeline.rs 全链 + 再导入替换语义）+ 仓库内脱敏样本迁移语料（core/tests/fixtures/sample_*.json，roundtrip.rs 迁移等价口径，来源与脱敏口径见 §三「迁移语料夹具」）；仓库外验收样本（moment-zip-acceptance/，MOMENT_ZIP_ACCEPTANCE_DIR 可覆盖）降为可选外检 T-2，缺失跳过不判红 | `cargo test`（全量） |
| 列表页 | 日期分组（置顶/今天/昨天/7天/30天/月/年）、卡面标签胶囊（呈现剥 #，扫描值仍带 #）、图片卡封面、子组折叠（展开 N 条=总数）、滑动置顶/删除 | smoke-rustweb-list |
| 列表页（数据闭环） | 播种、导入仓内构造夹具 `tests/fixtures/web-smoke.zip`（确认弹窗；`make_web_smoke_fixture.py` 生成；封面样例/检索样例）、详情图 naturalWidth=64、搜索「鹭江」收窄、刷新持久、导出 ZIP 4 条目；仓库外 `real_backup.zip` 仍为可选外检 T-2 | smoke-rustweb（W1） |
| 编辑器（基础） | 输入、回车分块、斜杠 22 命令面板、转待办、圆形勾选、返回/重开/刷新三段持久 | smoke-rustweb-w2 |
| 编辑器（进阶） | 加粗快捷键、富文本/多行粘贴、列表转换/空项退出、代码块回车不分块、删块+持久（§6 导入仓内 `web-smoke.zip` 封面样例，不再缺真包跳过） | smoke-rustweb-w3 |
| 编辑器（高亮实时） | 手打 ==重点== 闭合瞬间包 mark、斜杠高亮空选区占位键入、有选区包 mark、Diag 记录、刷新后 mark 持久且不露 == | smoke-rustweb-highlight |
| 全块渲染（格式层） | 全块备忘导入：h1/h2/h3 字号 28/23/20、todo 完成态、callout 三类标题、代码块 pre、列表 5 项合并渲染、图集图片、音乐/链接卡；md 源段落点开编辑、失焦回预览 | smoke-rustweb-blocks |
| 编辑器（菜单） | 面板宽 246/条目齐全/双栏行窄屏隐藏、撤销/重做、背景色底表设置/移除、导出面板 MD 下载、添加附件 | smoke-rustweb-editor2 |
| 设置/备份页 | 外观/数据/关于结构、文字大小三档（root rem 全应用缩放）+持久、备份 hero/确认弹窗、Drive 未连接如实报待定、诊断页深色日志 UI | smoke-rustweb-settings |
| 国际化 | 语言包按需下载恰好一次、全 UI 切换（含斜杠面板）、刷新持久、切回中文 | smoke-rustweb-i18n |
| 启动页 / 深色 / 灯箱 | 原始 HTML 无开屏脸（开屏 = Dioxus 页面）、挂载后出现并于就绪∧动效后移除、深色卡片令牌、灯箱开/关 | smoke-rustweb-misc |
| 视觉度量 | 头像 72×72、搜索触发 66、分组头 14px/700、行圆角 32、设置顶距 calc(safe+81)、fab 46×46、标题胶囊 66、标题字号 14、正文 16/28、附件块全幅/图片块左右缩进已退役(ml 0，2026-11-28)、斜杠面板 360/行 ≥48、待办勾选圈 22 圆形（夹具原生 todo + 斜杠 MD 预览）、背景底表悬浮 14；导入仓内 `web-smoke.zip` | smoke-rustweb-visual |
| 根治尾巴（卡片/背景/预览/标题） | 音乐卡状态机（loading 骨架封面+三行骨架线、或 hydrate 后 ready/error、不再渲染附件文件行）、编辑器背景延伸 html/body 且 body::before 渐变随滚动 0→150 淡入、列表预览剥 md 源码（文首 md 备份剥净 + allblocks 夹具与原版 join+strip 口径一致）、标题聚焦编辑/失焦截断 10 字+…/清空变无标题 | smoke-rustweb-tails |

| Wiki 链接与反向链接 | 别名/不存在目标成锚点、代码围栏与行内代码内不成链、点链跳转（编辑器重挂）、反向链接区块与回跳、点不存在链新建同名备忘 | smoke-rustweb-wiki |
| 差距清单修复批次 | 文案、md 结构预览、链接卡锚点、删空范围、空占位、深链、粘贴成卡/图片、斜杠拼音+最近、SW、双栏独立滚动 | smoke-rustweb-gaps |
| 标题胶囊几何（专用探针） | 组字按含组字串的实时全文定宽（非溢出整串在流内 sl=0、溢出固定 184 + scroll-padding 16）、latch 按实时长度判定、caret 边距规则同步只写 scrollLeft、foreign=0、编辑态留白对称 | probe_title_geom |
| 块拖拽排序（专用探针） | 桌面栏内/跨栏拖动落点与落位帧差、撤销重做、双栏锚保持、落盘重开；触屏文本块与原子块长按起拖 | probe_drag_sort |
| 长按拾起（专用探针） | 跟指误差、FLIP 让位链与过渡令牌、取消清零、桌面三态、边缘静止自动滚动、拾起定形（视觉面驱动：代表块 scale 按面边长、框半径 = 面半径 + 4、抓握点不漂移） | probe_drag_pickup |
| 拾起视觉面矩阵（专用探针） | 全块型逐类：拾起框↔视觉面四边间隙 = 4px（两两差 ≤1px）、框半径 = 面半径 + 4 同心（四角双轴 ≤1px）、偏心抓握面内比例不漂移、跟指（面中心）误差 ≤2px；占位文案状态感知（非编辑态长按菜单引导/编辑态「点击添加图片」：图文卡/图片块/画廊空态）；视频块因无头媒体控件吞按压临时摘 controls 量测（环境限制，几何同路） | probe_lift_surface |
| 无拖柄回归（专用探针） | 触屏聚焦不出手柄、占位符全文可读；桌面悬停手柄右缘不压字形 | probe_drag_handle |
| 桥输入管线（专用探针，批 1） | 组字结束重放（斜杠/智能前缀不依赖补发 input）、beforeinput 三指撤销/重做、全局撤销兜底与标题 input 不劫持、跨段选区粘贴按行落块、音乐胶囊粘贴分流+错位回收、原子块点击插段区分档（卡片右 15%/附件 28px）、方向键目标列保持、行内包裹空白外置、斜杠 URL token 与 30 字抑制 | probe_bridge_input |
| 撤销粒度（专用探针，批 4 B-4） | 打字爆发 A/B 与块内退格爆发 C 各成一个撤销步（Ctrl+Z 逐步回退、Ctrl+Y 逐步重做，持久副本与界面一致）；打字后 ≤300ms 标题坞字数刷新（不等 20s 同步）且 Diag 现 input sync applied 节流行（轮询等落盘）；inputSync 落模型后打字块 DOM 节点身份与光标偏移不变（非受控渲染坐实）；打字后立即离页靠关闭路径全量 sync 兜底、重开文本完整 | probe_undo_granularity |
| 头像形态（专用探针，批 6 E-8(b)） | 头像控件为 BUTTON 且 aria-label「更换笔记头像」；点击经 eval 唤起 #file-avatar 的 filechooser 被打开；经 chooser 选图后头像 img 出现（pick_avatar 全链）。Chromium 口径证点击链；Safari 瞬时激活终判在真机/WebKit，不过则回退 label + aria-label 等价收口 | probe_avatar_button |
| 无障碍余项（专用探针，批 12 P-U7） | 玻璃控件统一 :focus-visible 环（--glass-focus-ring 3px，分段钮/页头钮/菜单钮/备份钮/色点/导出/左滑/展开/待办/空状态/撤销）；全页无名交互元素清零（设置系四处返回钮补 editor.back_aria，含 PageHead） | probe_a11y |
| 点击域量测（专用探针，批 12 P-U5，回归资产） | 14 个页面/浮层状态全量枚举可点元素命中盒（原生交互元素 + 非嵌套 cursor:pointer，::after 外扩并集计），任一维 <40px 判红；例外逐项登记理由（展开钮由整行承接、标题输入由胶囊容器 125x66 承接）。基线：全应用仅 seg-btn 32px 高不达标，已 ::after 外扩至 44（视觉不变） | probe_tap_targets |
| 桌面快捷键（专用探针，批 12 P-U6） | 冲突表先行（编辑器键位内闭环整体避让、修饰键与输入聚焦由 JS 守卫排除）：/ 聚焦搜索、n 新建、j/k 行焦点移行、Esc 关搜索/子页返回；逐键 Diag 留痕；速览页页脚说明行 | probe_shortcuts |
| 手势可发现性（专用探针，批 12 P-U1） | 种子「使用指南」备忘（今天组首位，五节演示左滑/长按/斜杠/双栏/搜索备份，含可试手势待办行）；编辑器首次一次性提示（localStorage moment_hint_editor_v1，点知道落标记永不再显）；设置页手势速览页（5 行说明、文案五包） | probe_gestures |
| 三态空状态（专用探针，批 12 P-U2） | 空库（图标+标题+新建按钮，点击走 create_memo 同路开编辑器）/ 搜索零结果（标题含查询词 + 清除搜索）/ 加载失败（memos_json 解析失败：重试 + 诊断引导、列表与新建卡不渲染、种子不冒充数据）；呈现时 Diag 记「empty state shown: <kind>」（种类变化去重） | probe_empty_states |
| 删除撤销（专用探针，批 12 U3） | 左滑删除 = 软删（deletedAt 标记落盘）+ 8 秒撤销窗口：行消失 + 撤销 toast + Diag 软删行；点撤销恢复；窗口过期到期真删（重载仍不存在）；窗口内重载再水化（行仍隐藏、toast 恢复、可撤销）。消费面排除待删项：列表/搜索/深链/Wiki/备份导出与计数 | probe_delete_undo |
| 底部浮动条进场安全区（专用探针） | 撤销 toast（真实触摸删除流）+ 外壳两条（#mn-swupd/#mn-rescue-bar 合成挂载）在 inset 34/0 两档下，WAAPI 定格进场十帧逐帧量底边间隙：全帧 ≥ inset−0.5、可见帧（opacity≥0.3）≥ inset+8；env=34 档落定帧安全带内 toast 本体差分像素为零；落定间隙 == inset+16。守的回归：进场 translateY 行程（12px）不得再超出静止底距的恒定保证间隙 16px——24px 旧值必红（env=0 出屏 −6.4px） | probe_undo_toast_safearea |
| 底部槽位让位（专用探针） | 只读/会话横幅与手势提示条/toast/更新条/救援条同槽（inset 34）：横幅独处变量未设、间隙 == inset+16；任一占用者在场时外壳协调器写双 lift（提示条让 toast/更新条/救援条、横幅让全栈）、各条两两间隙 8px 零重叠、更新条外环带警告橙像素为零；占用者移除后变量清零回落。负对照：横幅 bottom 内联压回旧公式须重叠转红 + 环带橙像素复现。守的回归：五占用者同槽零协调不得复活——横幅边框从上层条背后露顶成黄框（2026-12-01）、手势提示条深底从横幅后露黑块（2026-12-08 真机实报） | probe_bottom_slot_stack |
| 编辑页滚动背景（专用探针，WebKit） | 单位本体（.detail 整页高须 100vh、禁 dvh）由 verify_rustweb §74 静态锁守（box CSSOM 不完整暴露样式表、运行时实读不成立）；探针锁行为面：短篇 .detail 撑满视口、#editor-root 盒覆盖文档全高、html/body 底色同值且 #editor-root 计算背景透明（背景单源，2026-12-05 fix_web_bg_root_single：#editor-root 自有整屏背景退役、整屏背景收敛根单点 paint；过滚接缝终判 H-A2 同值绘制界面——元素层底边恰在文档底、过滚入视口与画布填充成线，静态锁续入 §74 ④⑤⑥）；Diag ROOTSET 含 det=/doc= 量测字段；长篇滚动序列每站截图背景行无台阶、编辑器盒全程覆盖视口；合成存储横幅在场时三面静止锚（底边与 visualViewport 下缘间隙=env+16）且静止几何三面逐值等值（滚动段横幅行为归 probe_bottom_slot_stack 覆盖，box vv 模拟漂移不可比）。守的回归：编辑页整页高不得再由动态视口单位定尺——dvh 随 Safari 工具栏于手势中变化致整页高/文档高同拍变化、背景层手势中重绘成横向接缝（2026-12-04 真机实报，同横幅诸页无恙唯编辑页） | probe_editor_bg_seam |
| 存储模式判定（专用探针） | 健康冷启无横幅 + load source=sqlite（正对照）；OPFS 默认池目录名预置同名文件注入 install 非 handle 步失败 → 经全新 Worker 重探（strike 行）后定案 session 横幅（非无痕文案）+ 定案行 attempts=4 + marker 落 IDB kv + 数据面 IDB 列表渲染；撤除失败面冷启 recovered 再迁移、横幅消失、marker 清（粘滞负对照）；见 strike 行即撤除失败面 → 重探恢复、无横幅无定案行（瞬时吸收，旧一票定案形态必红）；同上下文第二页 occupied 阻断且绝不回退化、关第一页后自动接管。守的回归：Unavailable 首次失败一票定案不得复活——正常模式一次瞬时抖动即整会话降级（2026-12-01 真机实报） | probe_storage_mode |
| 外壳文案可读性（专用探针） | 外壳单文件伺服（应用永不挂载 = 慢加载长驻态）、浅/深两模式像素采样（DSF 3、元素内前景核/背景簇中值算 WCAG 对比度）：救援面板快照标题 ≥4.5、救援条/更新条正文与面板主文案 ≥4.5；救援条走 12s 看门狗自然出条、面板 ?rescue=1 直达、更新条生产同构挂载。守的回归：外壳次级灰字面量不得再跌回 AA 线下（2026-12-01 审计：旧灰压启动底 2.52:1）；静态侧 verify_rustweb §48（启动文案/spinner 两项 2026-12-01 随恐龙启动页退役消解、L1/L2/L5 断言同批退役） | probe_launch_readability |
| 开屏页化（专用探针） | 真 dist 伺服（每场景独立 origin）：渐变端点/logo 中心像素 vs 原生矢量 JSON 停点按根 CSS 渐变语义独立复算（±3/通道）、标语填充与对比度量测、呼吸峰值（宽比 1.035 窗 + 标语纵移 -23.004·s）、就绪门 + 动效结束点退出（动效结束 ∧ boot_ready、无独立驻留计时器；早/晚就绪两场以存储 Worker 资产伺服延迟控制 + SPLASH 相位 Diag 直接记行对账 show,data,timeline,exit,takeover,end）、减动效即时退出、?rescue=1 跳过开屏（phase skip + 救援面板压顶）、WASM 引导失败 12s 看门狗救援条压背板、安全区覆盖（CDP 注入 inset 47/34 下画布盒过扫几何 + 三时点四边边带像素守）、视口矩阵 9 档（几何占比 vs 规格推导：中心 ±1.5%、尺寸 ±2%、宽高比 1±0.02、截图留档 docs/reports/splash-replica-shots/）、根结构收敛 S12（开屏期 theme-color 缺席 + 根内联渐变在位 + body 透明；退出后 meta 创建 = 根值、渐变撤、300ms 复采样不散开；配色翻转重收敛；宽视口 resize fg 重收敛）。逐帧侧 probe_splash_frames：真 dist rAF 逐帧 F-F 收敛审计（convT ≈ Diag exitT ±2 帧、收敛前 theme 恒缺席/渐变恒在位、收敛后恒撤不散开、画布几何覆盖）。负对照：现行生产 dist（外壳形态）在两探针下必红。守的回归：开屏规格常量漂移、动效/就绪门语义退化、覆盖几何回恰覆、多端构图变形、theme 静态面回潮；静态侧 verify_rustweb §51（生成溯源 moment-gen-index --check） | probe_splash_replica / probe_splash_frames |
| 应用内次级文字 AA（专用探针） | 生产四样式表原文级联（tokens→base→editor→panels）+ 真实类名 harness、浅/深两模式像素采样：根底裸面（诊断注/脚注/空态/手势说明）、玻璃卡与白卡次级文字 ≥4.5；恒深底错误面板 .eb-panel 内 meta/stack ≥4.5（双模式）；opacity 稀释退役面（设置页脚/斜杠区块标题）实效 ≥4.5。负对照：:root 压回旧值 #68686d 须采样 <4.5 且降幅 ≥0.3、面板作用域压回须 <4.5、清除后复绿。守的回归：底色加深后次级文字不得再蚀回 AA 线下（2026-12-01 实证 #68686d 压现行根底仅 4.28:1）；静态侧 verify_rustweb §49。P 组（占位符色 AA，fix_web_placeholder_aa 续）：令牌正文形态占位面（图文卡占位/卡面空文案/行空文案/编辑行占位/画廊空态文案/编辑器空态引导）双模式 ≥4.5；真输入 ::placeholder（搜索/sheet 编辑器）采样 ≥4.5 且 computed 色 == 令牌值（作者规则收敛、非 UA 默认）；strong 字形（导出 chevron）≥3.0。负对照：:root 压回旧占位值须采样 <4.5 且降幅 ≥0.3、::placeholder computed 随令牌变、清除后复绿。守的回归：占位符色不得回退系统复刻浅灰（旧值压根底仅 1.30:1）、不得再被 opacity 稀释乘回线下、::placeholder 不得失去作者规则回落 UA 默认；静态侧 verify_rustweb §50 | probe_secondary_text_aa |
| 桌面鼠标左滑（专用探针） | 桌面无触摸口径全程 page.mouse 真实序列：左滑后动作层保持开启（tx=-168、删除/置顶钮 pointer-events=auto）；点置顶生效（.pin-dot + Diag）且动作后收起、再滑再点取消置顶；左滑删除出软删 toast、撤销恢复；普通点按打开备忘；开启态普通点按只收起不打开。守的回归：文本卡 onclick 判序——手势尾随 click 须先于开启态收起分支被 moved 消费（鼠标路径无触摸的 click 抑制，判序反了动作层刚开即收、桌面左滑删除/置顶不可用）；触摸口径由 probe_delete_undo 的 CDP 触摸串守 | probe_swipe_mouse |
| 备份新鲜度（专用探针，批 12 P-U8） | 无成功导出史时设置行副文案 =「尚未导出过备份」；2 天前导出 → 副文案含上次备份时间 +「2 天前」且无警示；10 天前导出 + 期间有编辑 → 副文案追加警示段、备份页出现超期横幅、Diag 有 freshness stale shown 行。判定核 freshness_state 有单测（7 天边界/无编辑不警示） | probe_backup_fresh |
| 新建卡天气行（专用探针，批 12 W-3） | 无缓存时新建卡无天气行；种新鲜缓存（v6/30 分钟内）重载后天气块出现（温度 °、城市经 toCn 英转中、带状况），Diag 有 WEATHER cache hit 行；过期缓存 + 无注入 key 时整链优雅失败（天气行不出现、列表正常、Diag 记 no api key / locate failed）。数据源 = 和风天气，key 走部署注入（window.__APP_CONFIG__），原版仓库 key 同为空 | probe_weather |
| 流式双栏（专用探针，A-2 回退后） | 流式×宽屏与双栏一致不跨栏（用户 2026-11-24 裁定）：恰两物理栏、无分段容器，原跨栏六类块全部在栏内（宽==栏内容宽）；栏宽=(体内容宽−gap)/2；DOM 序（左++右）==文档序；切分==手算 canonical（规范估高、左 8/右 7）且重开逐块全等；模式往返独立成员==锚、回流式切分复原、流式不落锚/不改锚（layout 读回互比）；栏内/跨栏两向拖拽落盘序与重渲染一致、layout 保持一刀切；右栏末块下方空白落焦右栏末可编辑块；窄屏退化无栏单栏同序同宽；G-2 四断言（无 mode→独立、无 layout 沿 localStorage 默认） | probe_twocol_flow_span |
| 宽屏种子两列/分隔线（专用探针，云端实测缺陷） | 桌面宽屏打开种子混搭篇 demo_mix：流式双栏右栏以表格 mx9 起头（尾随空段不压栏顶）、两栏首个可见块顶对齐 ≤2px、可见跨度差 ≤110px（1440/1024 双档）；独立滚动首开落锚同分界；分隔线上下距 ≥12px，窄屏单栏同口径负对照。定因：规范估高旧表把 MD 面全估短段致分界假平衡、.md-preview 首末 margin 清零吃 hr 0.85em | probe_wide_seed_layout |
| 批 3 解析与卡片（专用探针，批 3） | C-28 引用式链接/原始 HTML 白名单面/缩进代码、C-21 Callout 未知类型标题、C-23 失焦 guards、C-27 公式错误态包裹、D-17 图库几何与空态双格（空态首格文案 = 非编辑态引导「长按编辑添加」）、C-11/C-12 link-card div 化与点击委托、C-14 图文卡占位盒/几何/选中轮廓（占位 = camera SVG 图标 + 非编辑态引导文案「长按打开菜单，点『编辑』添加图片」，2026-11-25 图标集统一后口径：emoji 前缀退役、断言改 SVG 在场 + 文案无 emoji）、C-15 混排占位、C-10 附件图 alt、C-03 标题级别、C-04 quote 结构、C-05 todo aria、MD-C10 围栏跨块合并 | probe_batch3 |
| 卡片块交互（专用探针，卡片交互专项） | 常驻悬浮钮与悬停「•••」钮移除（全页 .blk-del/.blk-more 零残留断言；菜单入口只剩长按+右键）、长按拾起弹浮层菜单（贴卡/原地松手留存/拖动收起/菜单删除落盘）、编辑态门禁（非编辑态点文本区不开表、点图片区仍开灯箱；入态后点文本区开表、点图片区选图实换落盘；点卡外退出）、图库点格换单图保裸串形态、高卡拾起框↔格网间隙 = 4px、覆盖面菜单项构成（音乐有编辑/链接附件分隔线仅删除）、桌面右键全流程（开菜单/Esc 关/菜单编辑入态/点卡外退态/再开菜单删除落盘） | probe_card_menu |
| IDB 分条存储与导入原子性（专用探针，2026-11-25 合流补登记） | 分条形态（memos 店按篇 + kv 信封 backup_meta/memos_order）：编辑一篇保存写入量为单篇量级（Diag IDB save ok up/del/bytes、full=false）；存量旧全量键 memos_json 首启单事务拆条迁移（count 核对才删旧键、组装内容逐篇深相等、顺序保持、再启幂等）；save_all 三店单事务——导入中途杀页/注入失败后重启恒为导入前态或完整导入态、零混合态 | probe_idb_split |
| 图标集统一（专用探针，2026-11-25 合流补登记） | UI 图标单一出处 icons.rs（命名规范 + 全集清单）：各面图标为行内 SVG 且与清单函数同源、UI 渲染面 emoji 字面零残留（内容面除外）；受影响面（设置/备份 toast/失败 toast/斜杠面板/来源行/附件行/空状态）浅深两色呈现与图标盒尺寸对基线等价 | probe_icon_unify |
| 音乐输入胶囊接入（专用探针） | 音乐卡 input 态胶囊接入块级统一机制：胶囊在 .blk-wrap 内（data-wrapbid/data-wtype=musicCard）、文案新版（回车解析口径）；冷长按（光标不在胶囊内）拾起弹卡片菜单（编辑+删除）且 Diag 记 card menu open；长按拖动排序落盘（Diag drag pickup/drop）；光标在胶囊内长按不拾起不弹菜单（文本选择口径、与文本块一致）；菜单删除落盘 + Ctrl+Z 撤销回归且 status=input 保形；全选粘贴链接走 musicInput 解析链（胶囊卸载、URL 干净、终态 ready/error、Diag music input resolve、焦点落卡下方——下方非文本块时补空段并落其首）；ready 音乐卡菜单不被新分类误伤；换篇完整性（两篇互不串、落盘各只一份）。判据边界：-webkit-touch-callout 恢复规则为 WebKit 专有面、Chromium 量不到，以 styles 代码核查为准，iOS 呼出菜单行为留真机终判；box 出口网络不通时解析终态为 error 亦算链走通 | probe_music_capsule |
| 列表卡可达性与封面（专用探针，批 7） | D-21 三处卡片 role=group/tabIndex/aria-label 逐字与 Enter/Space 打开、展开按钮 Enter 不穿透打开；封面按 manifest type 判定（SVG/BMP 出图、PDF 恒空、字节迟到 400ms 经 5×300ms 重试补出）；W-4 超宽头部轴线（1440/1920/1280 头像与搜索缘对内容列缘差 ≤1px）；封面统一派生组（2026-11-24）：封面=文档序第一张自有图——纯 image 块出图（用户复现形）、混合序跳过非图附件取 gallery 首项、附件图片文件成卡、URL 形 image/gallery 封面、删首图顺位、拖拽换序跟随、无图纯文本卡，封面身份以图色像素判定；夹具日期相对生成（分组标签按 diff 分桶、同桶同类子列 >2 折叠只显首卡，固定日历日会随运行日漂移分桶） | probe_list_cards |
| 画布空白点按落焦（专用探针） | 空备忘点 body 盒内尾部空白多点位×两轮落首段且打字落字；有内容备忘点文末空白落文末块末尾（原子块结尾落物化尾随空段）；块间空隙不劫持到文末、点已有块仍落该块、body 盒外点按不落焦（原版同口径）；Diag 落 canvas focus 行；手势主路（pointerup 同步落焦）：CDP 触摸点按落焦且 Diag 恰 +1（合成 click 去重）、合成 PointerEvent 单独驱动落焦、CDP 触摸滚动 60px 不落焦；触摸落焦成功的手势另武装兼容回声抑制（canvasEcho）：紧随的 touchend 被取消、兼容 mousedown/mouseup/click 不生成，落下的焦点不被回声 mousedown 的默认动作 blur 掉（链尾全量 ⑤a 红项根治：trace 实证选区曾在兼容 mousedown 后 focusout 丢失） | probe_canvas_focus |
| 标题坞翻转定宽（专用探针） | 三档标题（短 6 字/14 字截断档/27 字）× 长正文上滚：坞翻 scrolled 后胶囊与头像同行（cy 差 ≤4px）、胶囊宽 ≤ 行态可用宽（坞宽 − 头像 − gap 8；gap 取翻转落定值——坞 transition:all 令翻转瞬间 computed gap 停在动画起点 6、曾致可用宽多算 2px、胶囊 191px 被换行，已由 avail_width 测量段摘 transition 读指定值根治）、Diag 记 ph=dockflip；回滚恢复大态（宽回滚前值 ±2、恢复堆叠）；空正文长标题不可滚、坞不翻、胶囊保持大态且 meta 可见；标题会话期程序滚动被 S7 抑制、失焦后无新滚动靠 blur 重播 ed_scroll 自行翻入行态且 scrollY 不被改动 | probe_title_dock |
| 斜杠锚定与键盘删块（专用探针） | 面板贴调用光标（下置间距 10、动态限高不溢出视口底、底部翻转带）、窗滚与独立双栏栏内滚动跟随重锚、链接表单在选区离开调用块时锚点保持；键盘删块不变量：选中卡 Backspace/Delete 不删、非空块块首退格邻卡至多选中、空段退格删空段+选中卡、音乐胶囊段首退格只移焦点不删、选区作用域为焦点游程（D-3/W 口径：Ctrl+A/拖选归浏览器原生、原子块隔开的段落互不跨越，K5a 跨卡拖选钳于本段、K5b 三游程 Ctrl+A 只清本段且删空段落盘为空文本不带占位换行）；K5c–K5f 守相邻段同游程全选删除/覆打并成一段、游程外首/尾原子（首图、尾图+尾随段、首尾图、尾视频）原位保留（2026-12-07 known-red 定因改判，旧全文选区期望为虚拟选区引擎时代口径，见 impl_web_editor_text_run_s4_20261205）；文本合并与 MD 源段合并基线不变 | probe_slash_anchor |
| 键盘避让与几何落定补推（专用探针） | 覆盖式键盘（假 vv 缩高、innerHeight 不变）真点按：点尾行/文末行键盘升起后光标行底距 vv 底 ≥12、续打与回车建行跟随、可见时不抢滚、键盘收起清 --mn-kb-h、面面板贴 vv 带内且 Esc 关闭、横屏同口径；几何落定（fix_web_geom_settle_reveal）：键盘在位时上方真 img 异步定高后 geom-settle 补推恢复 gap≥12 且 Diag 落 geom-settle 决策行，手动滚走（滚轮手势+上滚）后长高不强拉回（skip reason=user-scrolled 行）、续打恢复跟随；MN_NEG_GEOM=1 摘 geom-settle 触发调用复红（gap<0）作负对照；dist 模式真应用同序列 + 上方段长高补推。守的回归：vv 带判界单源、--mn-kb-h 底距、内容几何变化后补推触发面、手势手动守卫、滚动量向外取整恒达 12 边距 | probe_keyboard_caret_visibility |
| 斜杠非卡片 20 项全链（专用探针，任务19 2026-12-09） | core slash_spec group0 全项真按键两轮：空段打 / 选插入（插入态/种子选区/标签即时蓝/编辑框缩至文本宽、待办整宽）→单行输入→回车（列表续项+空项提交、围栏/公式续行+空行提交、余整块提交）→渲染样式→点击渲染进编辑（焦点/源码）→追加单行→提交渲染→再点进编辑→多行（续项/围栏续行/Shift+Enter 软换行，标题单行与分割线无编辑态 N/A）→完成渲染；待办圆框勾选 done 翻转与还原、行内选区无菜单栏负对照同锁。标题点击进编辑缺陷归任务18：探针记 KNOWN-DEFECT 不判红、修复后自动走满硬断言 | probe_slash_e2e |
| 斜杠 20 项+卡片多设备适配（专用探针，任务22 2026-12-09） | 真按键构造混排样本（长中文/长英文单词/长URL/多行）单篇+卡片夹具，同页 resize 扫 344 折叠/360/393 手机/768/884 折叠展开/820/1024 平板/1280/1440 PC/1920/2560 超大屏 flow 与独立双栏 768–2560 八档：页面横溢、逐元素越栏、块级 scrollWidth 溢出（pre/math/table 内滚只验本体入栏；行尾空格悬挂非裁字、改判非空白字形越界）、块间重叠、双栏等宽、待办几何（圆22/槽44/文起点62）、编辑框 fit-content（短标题收缩/待办整宽=渲染行宽/标题编辑渲染字号一致）、斜杠面板入视口与行无横溢、长行内公式渲染入栏（内滚设计面）。卡片只验呈现入栏（判定/编辑冻结）；满宽评估归任务21 不重复。实测 19 档 854 断言 ALL PASS（报告 docs/reports/v0.9.md） | probe_slash_multidevice |
| 种子占位文五语实跑（专用探针） | 六串走键（[199]/[200]）的 Web 可执行覆盖：五语逐语言经 moment_lang 偏好 + 包缓存落定后从列表点开夹具篇（桥按已应用语言注入 __mnSeedInline/__mnSeedLink，先断言注入值 == 包解析值），真跑斜杠命令读回落盘对账——bold 无选区落字面 **editor.inline_seed**（Web 段落规范落盘为 MD 字面、与 highlight 的 ==editor.inline_seed== 同构；原生侧为带 bold 标记的 run）、link 表单提交落 [editor.link_seed](url)、imgTextCard/imageTextRow 块型 + text == media.imgtext_seed/media.imgtext_row_seed；期望值自 rust/apps/web/lang 五包直读、不转抄；callout/list 两串 Web 写点由 ops.rs cargo 测（true_form_callout_sets_note_and_strips_source / true_form_list_splits_per_line）守、不在本探针面；原生侧覆盖见 verify_ios [203] 与桥场景 seed_placeholder_roundtrip | probe_seed_placeholder |
| 根色压暗跟随（专用探针） | 备份确认模态打开（2026-11-23 用户裁定 C：撤 0.28 压暗对齐原版透明遮罩，scrim 改 transparent、DimLayer 注册注销；旧口径为根色压成 #aeaeb2 / html rgb(174,174,178)、Diag dim push/pop 各 +1）：根色不改写（变量未设、html 仍 rgb(242,242,247)）、scrim 计算背景 rgba(0,0,0,0)、采样像素 rgb(242,242,247)、Diag 无 dim push/pop backup-modal；关闭后根色仍未设。编辑页图片页（2026-11-24 由浮层改独立页面）：点图进页后根色为根页面色（未设/rgb(242,242,247)）、与编辑 base 脱钩、返回后恢复编辑 base、全程无 dim push/pop（压暗栈已整删、恒缺席）；浮层时代口径（根色保持编辑 base 不压暗、0.88 遮罩）已退役。rider：图片卡左滑开启态点按无操作（保持 -168、不打开、Diag 记 noop）、右滑收起后点按打开正常。判据边界：无头只断言网页层量（CSS 变量与 html 计算背景），iOS 视口外 chrome 带区本身测不到、终判待真机。2026-11-23 灯箱截图定案补记：状态栏带因子律 = M2（带 = 根色 ×(1−α)；α0.28 → ×0.72 实测 rgb(125,124,129)、α0.88 → ×0.12 预测 ≈4 实测 ≈0，M1 固定 0.72 预测 ≈22 排除），浏览器侧处理、无应用杠杆，量级为灯箱态页面 30 vs 带 ≈0–4；底部带 = 根色精确（备份态实测），灯箱态底区被浏览器工具栏 chrome 占据、纯带色不可分离。浮层几何沿革（inset:0 收口等）已随页化退役；背景滚动锁（桥内三路拦截 + CSS 兜底）同批整删——图片页是普通页面、自身可滚，探针 ⑨ 段（滚动锁判据）随之删除；⑥ 段离页窗口断言（2026-11-23 白带根治终版口径，2026-11-24 改走图片页）：图片页返回后再离页回列表，离页层在场期间根色恒为编辑 base #FAFAFA（10ms 页内采样），提交帧后回落列表默认、全程无 dim push/pop；此「窗口恒编辑值」与曾被回退的同名断言成因不同——彼时状态已提交列表、靠派生加离页特例凑出（用户裁定补丁），现时是 Nav 提交点后移（窗口内当前页仍为编辑器）的直接结果，派生输入无离页特例，分界见 main.rs 派生注与本表过渡行登记；离页后 CENSUS 全 imgp=0（图片页无残留）。⑧⑨⑩ 三段（浮层安全区 padding 公式/滚动锁/LBX 派生快照与普查）已随浮层退役整段删除，LBX 打点退役改 IMGPAGE 进出打点；图片页专项判据由 probe_lightbox_page 守（标题==文件名、fit 适配渲染（2026-11-24 14:05 改判：大图 contain 缩小/小图不放大/区内居中/首屏完整可见不滚动）、返回保滚动位、根色与其它页同值且返回恢复编辑值），见下行；真机终判点改为图片页页头位置/标题与大图 fit 呈现。第七轮链尾部署登记（2026-11-24）：生产构建 **eb09ed0e08**（wasm 3694373 B、md5 eb09ed0e082aa18885d0d129fac4996c），含批 11 五笔（5695852/371cf43/c34d534/8531bf2/5404a6a）、封面统一派生两笔（3ad82d4/c1fac9b）、图片预留几何四笔（03e8ea5/62210b8/12c31c6/b9f6af4）、批 12 八笔（d128224/345935f/cf82ab1/19f073b/d49f2e9/29fbe7d/aa00813/09959fa）、桌面鼠标左滑两笔（d493fef/ceb43f5），及链尾续行两笔——封面 IMG 原生拖拽劫持鼠标左滑修复（c01bba7：.img-cover 两渲染点 CoverImg/Url 直出加 draggable=false，本探针 ③ 即其锁：链尾首跑 ③ 红、定因为封面派生后压点元素成真实 IMG、鼠标拖动触发原生 dragstart+pointercancel 劫持行左滑手势，修复后 ③ 原样转绿、属性单独即足未加 CSS）与探针治理（46990c3：smoke-rustweb-editor2/probe_card_menu/probe_lift_surface/probe_slash_anchor/probe_drag_sort 五支 setup 预置 localStorage mynote_hint_editor_v1=1，抵批 12 P-U1 首次手势提示条对全新 profile 底部目标的遮挡，判据一字未动）；本地门禁 cargo test --workspace 139 项 + verify_rustweb 全过；box 测试树（8096）同步 tar md5 两侧逐字一致、解压后 wasm md5 对账一致，全量冒烟 15/15 + 探针 30/30 全绿（BATCH_FAIL=0）；部署三件套完成，verify_live **LIVE == ARCHIVE**（首跑 sw.js 边缘缓存仍旧戳 91554d079d、直查生产域确认新戳后复跑通过）。本轮另按用户拍板注入和风天气 key：归档走干净 dist，部署 staging 副本的 index.html 在 head 内、应用模块脚本前注入 window.__APP_CONFIG__ 定义脚本（key 自 git 历史提交 1798f5e 的 src/app-config.js 在 shell 内提取、只在 shell 变量内流转、未落明文文件与仓库），故线上 index.html 与归档仅此一处脚本差异（verify_live 口径为 sw 戳 + wasm md5、不比 index.html，如实登记）；天气实活（box Chromium 地理 mock 上海坐标、显式走 box 本机代理）：生产页新建卡天气行真实渲染「10° 上海黄浦 晴」，和风 /v7/weather/now 与 /geo/v2/city/lookup 双接口均 200，Diag 落 WEATHER fetched 结果行。点击死亡故障定因链尾部署登记（2026-11-24 晚）：生产构建 **57f59539a3**（wasm 3774658 B、md5 57f59539a372df2af57185aabe5d44cf），应用代码基线 = 894437b + c9258a8（B 组 + SW 更新提示 + 救援层 + 去兼容第四/五步 + panic 取证钩 + probe_click_dead 转正；其后 37f52ed 仅探针文件、不影响构建产物）。故障定因：elem_3326/3330 静态映射止于 bindgen 泛型 trampoline（Closure<dyn FnMut(Externref) -> Result<(), JsValue>>，JsFuture 回调族，函数体为共享 externref shim、无符号可再分）；box WebKit 复现矩阵（新鲜深/浅、升级深/浅、旧构建真实落盘种子 JSON 的持久加载 + D3 迁移、深色）均未复现，桌面 JSC 与真机 iOS 27 JSC 版本差为剩余嫌疑面——改走取证路线：diag::install_panic_hook 于 main() 最先安装，panic 在 abort 前同步直写 localStorage 两处（专用键 mynote_panic_v1 于下次启动 drain 成 PANIC 行、Diag 键当场追加一行供救援导出即刻可见），下次真机启动即二选一定性（有 PANIC 行 = Rust panic 本体且出处为记录的 file:line:col；无记录而 ERR 仍现 = 已 drop 闭包的 bindgen 桩被迟发调用）。probe_click_dead 转正（WebKit + iPhone 视口/UA + 深色 + 同源种子页预置旧形态持久数据、断言 loaded persisted/MIGRATE/EDIT enter/无 trap 无 PANIC）box 实跑 ALL PASS；probe_slash_anchor K3 旧断言（退格后选中画廊）系 B-3 定案前的期望、B-3 后三连红而旧构建 eb09 全过，定性期望过期并改判（光标越原子块落更早文本块 + 不选中），改判后 ALL PASS；本地门禁 cargo test + verify_rustweb 全过；box 全量冒烟 15/15 + 探针 32/33——probe_sw_update 一支被 box 环境阻断（如实登记）：同场景调试下旧构建 eb09 亦现 ERR_EMPTY_RESPONSE 与页面目标关闭、box 静态服务当日多次被会话层回收，其所守 index.html 更新脚本与 sw.js 自通过轮次（133a780）后未变，待 box 环境恢复复跑补验。复跑补记（2026-11-24 晚）：box 已恢复在线（state running、负载低），以归档 57f59539a3 dist 逐文件 md5 对账同步 box 测试树后单跑 probe_sw_update 两次、并以同探针同法跑 7cc10b87d8 对照（归档包 md5 对账一致）一次：两构建均止于同一处——场景 A 前六项全过（首装无提示、首装查更新不误报、首装无暂存、换代后提示出现、zh-CN 文案、shown 事件暂存 ver=本代），点「点击更新」后重载观察 waitForFunction 30s 超时（probe_sw_update.mjs:134），其后断言无从执行。独立诊断（同 profile 第二页同源观察）：重载实际发生且新版应用已启动（Diag 落 WEATHER 行）、新开页在新 SW 下正常出列表（7 卡）、新代缓存 mynote-rustweb-<ver> 已接管、SW registration activated 无 waiting——产品侧终态可达；卡死的是被重载页在 box 无头 Chromium（headless shell 1255）下的渲染进程（evaluate 与截图 50s+ 无响应、无 crash 事件），同构建同探针在其功能落地轮（133a780）曾全过、真机侧该重载路径亦已实活（19:16 用户点更新后应用重启并落 SWUPD update clicked 行）。另更正：eb09ed0e08 不含本功能（其 index.html 无 mn-swupd 标记），此前「同场景旧构建 eb09 亦同症」的对照不成立、就此作废，本次 eb09 对照跑亦如期止于提示出现步（功能缺席、无判读价值）。定性维持 box/harness 环境阻断，待复跑状态不变。部署 staging 同第七轮口径注入和风 key（git 1798f5e shell 内提取、只在 shell 内流转），verify_live **LIVE == ARCHIVE**。加载失败故障根治链尾部署登记（2026-11-24 晚）：生产构建 **8ab136ea7c**（wasm 3774920 B、md5 8ab136ea7ce65fb6cbbe8eec55c451db），基线 = a5e42dc（加载修复 d533a40 + probe_load_stock 转正 2bd3322 + 救援面板底色改判三笔 87ab1fe/45d0517/a5e42dc + sw_update 复跑补记 044e63b，其下为 57f 全量）。故障根因（真机诊断 proven）：57f 首启 Diag 落 `persisted memos_json parse err: invalid type: integer 1795494731533, expected a string` → load-error 态，报错值 = demo_exhibit 的 createdAt（种子 now、文档序首个旧形整数）；成因链 = D3 一次性迁移的完成标记在归一函数内同步置位、归一写回是其后独立的异步 save_memos，真机 18:18 首启归一（millis_ts=6）后写回被同秒 wasm trap 打断（该会话有 MIGRATE 行、无 persisted state applied），标记已落、盘上存量仍含 6 个毫秒时间戳，单形化构建见标记跳过归一、直接严格解析未归一存量即整库判死。box 复现：旧构建真实落盘 memos_json 原文（fixtures/stock_oldform_persisted.json，6 篇、数字 id×1、毫秒时间戳×12）+ 预置标记，对 57f 构建实跑出同型 parse err 与 load-error 页面（报错值为夹具文档序首个旧形整数），机制同构。根治（d533a40）：run_stock_migration 去掉标记闸门与标记写入（STOCK_MIG_KEY 整删），每次加载都先经 core::migrate 通道归一（validate-then-swap 不变）后严格解析；归一幂等——已归一存量命中为零、不写回、不落 Diag，仅真有变更时记 MIGRATE 行并收敛写回；校验失败仍对原文严格解析，真损坏走既有失败态；覆盖整类旧形值（数字 id/毫秒时间戳，与标记状态、localStorage 可用性无关）。probe_load_stock 转正（判据见下行）box 实跑 ALL PASS（16 项）；探针治理两点如实记：初版 boot2 分段用 Diag 数组下标偏移、环形存储旋转致 boot1 的 MIGRATE 行切入本段误红，改按最后一个 APP start 切分；初版 tap 选择器命中列表新建行（Diag row new tap 为证、顺带实证当前构建新建备忘写规范字符串形），改按标题文本锁定夹具卡并核 EDIT open 身份。本地门禁 cargo test --workspace 151 项 + verify_rustweb 全过；box 全量冒烟 15/15 + 探针 33/34：probe_img_reserve 首跑因 8117 基线对照服务被 box 会话回收连接拒绝、补起双服务后单跑 ALL PASS（17 项，与第七轮同型环境面）；probe_sw_update 仍止于重载观察步（waitForFunction 30s 超时 @:134，与 57f/7cc 对照同型、定性维持 box/harness 环境阻断，本轮其新版戳 shown 事件暂存正常）。全量过程两起 box 环境事故如实记：runner 首跑误用本机布局 serve 路径致 8096 未起、全套件假红（自带服务的 probe_load_stock/probe_click_dead 不受影响通过），改树内 tools/serve_headers.py 后重跑；第二段 runner 进程被 box 会话层无声回收（31 绿零红时中断），拆段续跑补齐。部署 staging 同口径注入和风 key（git 1798f5e shell 内提取、只验长度与 md5 指纹 63f146dc、staging 用后销毁（R31）），verify_live **LIVE == ARCHIVE**；生产实活（box Chromium 经本机代理开生产域）：新版干净启动（种子路径、无 parse err）、window.__APP_CONFIG__ 在位、WEATHER 链已执行（box 无 GPS 且代理出口 IP 定位本次失败、落 locate failed，真机定位口径不变）。trap 判读仍悬置：本次真机导出无 PANIC 无 ERR（加载失败发生在 trap 点之前），新版上线后若再冻屏仍按 PANIC 行有无二选一定性。probe_sw_update 关单补记（2026-11-24 晚）：观察法变更——点击后不再在被重载页 waitForFunction 等重载完成（两构建同止步定性维持：被重载页渲染进程在 box 无头 Chromium 下无响应、产品终态在同 profile 第二页完全可达；eb09 对照作废维持），改同 context 第二页核验终态：新 SW activated 无 waiting 且 controller 在场、缓存含新代且不含旧代、应用在新 SW 下启动到列表、Diag SWUPD shown+clicked 两行（暂存 drain 在任一新启动发生、行落盘后与具体页面无关）、第二页不重弹；点击前段（首装无提示/首装查更新不误报/无暂存/换代后提示出现/文案/shown 暂存）原页原法一条未动，旧断言逐条映射见 probe_sw_update.mjs 内注释。以归档 8ab136ea7c dist 逐文件 md5 对账同步 box（21/21 一致）后正跑 ALL PASS（15 项，A2 缓存实测仅 mynote-rustweb-8ab136ea7c）；坏变体自检（临时副本 index.html 把点击暂存改 stage('clicked-off')、归档未碰）如期判红且仅红于 A2 clicked 行断言（FAILURES: 1、exit 1），新观察法非恒绿得证——「待 box 环境恢复复跑」条目关单。启动 trap 根治链尾部署登记（2026-11-24 晚）：生产构建 **bf7b0f9648**（wasm 3775130 B、md5 bf7b0f9648216aa0c38146704686af5e），基线 = 9164a53（trap 根治 0636793 + 提示条 toast 收敛三笔 c59b142/9b1bd48/73d440d + probe_click_dead 口径修正三笔 ab204b5/786ba26/9164a53）。定因（proven）：列表按 updatedAt 排序、分组标签按 createdAt 派生，build_groups 旧实现只并入末组（连续成组）——任一备忘被编辑过，两序分叉即让同一标签在序列中复现，产出两个同标签分组；列表以 g-{label} 为键控 key，兄弟键重复违反 Dioxus 键控 diff 的键唯一不变量。真机 PANIC `invalid key @ dioxus-core-0.7.10/src/diff/mod.rs:44:15` 语义 = get_mounted_dyn_node 对 mounts slab 空位槽索引（某 VNode 的 mount 已被移除、其动态子节点仍被 diff），diff 损坏后渲染楔死（row open 有 Diag、EDIT enter 永不出现）且 apply 任务死于写回前——D3 迁移每启重跑不收敛与点击死亡同根。box 复现：相对时间戳 + book/music 的 updatedAt 顶到当前（健康期编辑保存形态）构造出标签序列 今天/过去7天/过去30天/过去7天，debug-assertions 构建 WebKit 3/3 触发 trap（呈 bindgen 桩形态、panic 钩无记录，与真机 panic 本体为同一 diff 损坏的两种呈现）；面包屑插桩定位致命渲染的分组序列即此复现形；单变量对照（仅组内重排/仅组序变/仅文本变）均不触发。根治（0636793）：build_groups 改按标签查找归并——每标签至多一组、键唯一由构造保证，标签单调时输出与旧实现逐项一致；连带 diag drain_panic_log 剥存储行自带前缀、消除 PANIC 套 PANIC 嵌套回声。全仓 key 审计：余键控点均为身份键（memo.id/block.id/sid）或索引后缀键，无同型隐患。第二 PANIC 定性：约 21:31:19 的 `Must be called from inside a Dioxus runtime.` 与 elem_3341/3011 not-a-function 同秒同会话，属 SW 更新切换瞬间的混版形态（旧 wasm 与新 glue 函数表错位），与主 panic 独立、稳态不复现，不修。探针转正：probe_click_dead 夹具改真机触发形态并补断言（无 PANIC/ERR 行、「过去7天」分组头恰一个、五卡逐篇核标题、boot2 无 MIGRATE 收敛），对修复前构建阴性对照如期判红（trap/applied/EDIT/收敛四处）；probe_load_stock 补无 PANIC/ERR 与 panic 键为空断言；卡数口径三易（类名→.list-group 后代→.swipe-wrapper 均误计同壳的「新建笔记」行，终以文本排除 + 逐篇核标题定案）。本地门禁 cargo test --workspace 全过 + verify_rustweb 全过；box 全量冒烟 15/15 + 探针 37/37 逐套件 PASS（run_all 三跑均被 box 环境事故打断、拆段补齐如实记：工具链丢失重装 rustup + wasm-bindgen 0.2.130、测试树缺 workspace 骨架全量同步、8096/8117 服务多次被会话层回收后补起、runner 进程树被回收、storage pipeline 一测因 box $HOME/.tmp 缺失假红建目录后过、probe_img_reserve 基线须为 91554d079d 而非 8ab——8ab 已含预留机制对照不成立）。部署 staging 同口径注入和风 key（git 1798f5e shell 内提取、只验长度与 md5 指纹 63f146dc、线上单处核验一致），verify_live **LIVE == ARCHIVE**。真机终判待用户开应用：点按恢复 + Diag 无 PANIC/ERR + MIGRATE 不再每启重跑。三线合流链尾部署登记（2026-11-25）：生产构建 **95e831830d**（wasm 3868039 B、md5 95e831830d8322adb84f1af190314df2），基线 = 0884a0a，含批 14 结构整理（P-D5 四步拆分 editor.rs 模型/ops 组 + bridge.rs 内嵌 JS 抽 src/editor/js/editor.js、A-7 令牌单一出处、A-3 登记）、callout 改名（kind/variant→calloutType，通道侧 normalize_callout + ZIP 级锁）、§2.2 模型类型化余部（迁移通道 layout/字段类型归一计 fields_normalized/layout_normalized、core 模型 extra 透传退役、web 消费面类型口径；保留透传仅 avatars）、测试体系 T-1+T-3（原生夹具默认门禁 + 脱敏样本迁移语料，见核心库行）、手势提示条去阴影（2ae1984，真机定案：box-shadow 晕在浅色页底漫成渐变灰带、洗淡条周正文，与 toast 无阴影同口径，verify §13(vi) 静态锁）。链尾两小项：verify 新增第 14 节桥 JS 语法门（editor.js 经 include_str 装载、cargo 不拦语法，以 node --check 为门，node 不在 PATH 时跳过不判红，e99c431）；MIGRATE 摘要断言同步（0884a0a）——摘要新增计数字段（callout_move/callout_clear、fields_norm/layout_norm、mform/mdrop/mfield）后，probe_load_stock/probe_click_dead 改按键存在性/关键键值断言（parseSummary + MIGRATE_KEYS 全键在场、不锁全串与键序），实质判据不变（boot2 无 MIGRATE、num_id/millis 归一覆盖面、收敛写回）。本地门禁 cargo test --workspace 165 项全过 + verify_rustweb ALL PASS（含新 JS 门实跑通过）；box 全量冒烟 15/15 + 探针 35/35 逐套件 PASS（dist 分片上传 md5 对账一致、wasm 与本地构建逐字一致；过程环境面如实记：p1 段中途 8096/8117 静态服务被 box 会话回收、五探针 ERR_CONNECTION_REFUSED 假红，补起双服务后五支原样复跑全过；smoke-rustweb-gaps 本就不输出 ERRORS 行、21 项全 ✓ 退出 0，按 run_all 原判据为 PASS）。部署 staging 同口径注入和风 key（git 1798f5e shell 内提取、只验长度与 md5 指纹 63f146dc、线上单处核验一致、staging 用后销毁），verify_live **LIVE == ARCHIVE**。合流链尾部署登记（2026-11-25）：生产构建 **96893319cc**（wasm 4000093 B、md5 96893319cc96537f65edbe3281a964b2），基线 = 570c77d，含 Diag 页改版（5dc5c22 存储升级：等级维/按天归档/自动删除；227103c 页改版 + 日志视窗页；50a9b11 样式收编；7325721 五包文案；7f834fd 圆角对齐 --radius-28；daea903 自动删除开关命中区外扩）、TitleDock 括号根治（8d511c2，含根因注释）、批 14 三轮拆分合流（24f3aaa/ab70543/570c77d 自 split3-hooks cherry-pick：22 个 hook 按域拆 editor/hooks/，editor.rs 1856→946 行；合后树差核验与 split3 分支恰为 Diag 改版全量 + TitleDock 修复 hunk，TitleDock 调用点在 fab button 闭合之后为兄弟节点、根因注释在位）。本地门禁 cargo test --workspace 165 项全过 + verify_rustweb 14 节 ALL PASS（含 dist 体积门：dist 5471016 B ≤ 预算 5740044、wasm 4000093 B ≤ 4195575）+ warning 零新增（web 27 ≤ 基线 43、core 1 不变）；box 全量（独立树 mynote-merge1、8126 服务、8117 基线对照）冒烟 15/15 + 探针 36/36 逐套件 PASS——三轮拆分时环境红 7 支（blocks/tails/title_geom/bridge_input/canvas_focus/title_dock/avatar_button）本轮全绿、根因已除得证；过程环境面如实记：runner 首启进程组被 box 会话回收（blocks 跑至中途全 ✓ 被截断），改 setsid 脱离会话后整段重跑；自服务四探针（sw_update/rescue/click_dead/load_stock）首跑因同步漏树内 rust/apps/web/dist 路径判红（sw_update 为 ENOENT 明证、余三支同根），box 内补齐该路径（wasm/sw md5 对账一致）后四支原样复跑 ALL PASS，断言一字未动。部署 staging 同口径注入和风 key（git 1798f5e 提取、只验长度与 md5 指纹 63f146dc、线上 index 单处核验在位、staging 用后销毁、归档与仓库保持干净版），verify_live **LIVE == ARCHIVE**。外壳钮按下态 + 救援面板模糊部署登记（2026-11-25）：生产构建 **518f101dcf**（wasm 4000605 B、md5 518f101dcf9a8a1f726d97af878e8f75），基线 = 7e196c6（含 5e9b9db 外壳钮按下态/救援卡滤镜 + 7e196c6 音乐卡骨架脉冲），三项同轮上线：① 外壳钮按下态自带（真机报更新条「点击更新」按下呈方形）：确诊 box 两态量测（Chromium 口径）——应用已挂载态四钮 tap 均为 rgba(0,0,0,0) 但系借应用 base.css 全局 * 规则、外壳单态（拦截应用 JS/wasm）四钮回落 UA 默认 rgba(0,0,0,0.18) 且圆角 0px，救援面板三钮同为 0.18（圆角 14px）；根因 = 外壳钮无自带 tap-highlight/圆角/:active，iOS 侧方形绘制细节量不到、按代码事实 + 真机报告定级 inferred，外壳无自带口径为 proven。根治：两条四钮自带 tap 透明 + 圆角 999px（--radius-999 同值复刻）+ :active 底（动作钮 rgba(0,122,255,0.10) = --fill-accent-10、关闭钮 rgba(127,127,127,0.10) = --fill-hover-strong 同值复刻），面板钮补 tap 透明 + :active opacity 0.75，应用 .undo-toast-btn 以 var 形态同步同口径（§13(v) 对齐源自身同病同治）；② 救援面板卡补玻璃滤镜（用户指示）：卡与确认底表同口径带 backdrop-filter，--glass-overlay-filter 同值复刻六段（基础浅/深 none、玻璃浅 blur(28px) saturate(1.8)/深 saturate(1.35)、@supports-not 与 reduced-transparency 段 none），与底色级联一一对应；verify 第 13 节 (ii) 滤镜锁由「不得带滤镜」反转为逐段对齐、(v) 扩按下态锁，两锁各做负向自检（摘 tap/圆角、改 saturate 至 1.5）如期判红；③ 音乐卡骨架脉冲（7e196c6）：封面区 spinner 退役，封面块与三行骨架按真实布局整体呼吸脉冲（填充在 --border-color 与 --glass-content-border 间过渡），几何不变（封面 2.4/1、三行 75/50/35%）、reduced-motion 停用；box 专项 probe_skeleton_pulse ALL PASS（深/浅色 α 振荡实测、几何 2.400、reduced-motion 停用已验，该线回报）。本地门禁 cargo test --workspace 165 项全过 + verify_rustweb 14 节 ALL PASS；box 专项（独立树 mynote-tapfix、dist 分片 md5 对账全同）probe_sw_update ALL PASS（27 项，含新增场景 D 外壳单态四断言）、probe_rescue ALL PASS（复跑口径：首跑仅 A 状态快照 drain 前捕获一条竞态红——该断言须赶在应用 drain 前捕获纯快照、与本轮改动面无关，同树原样复跑 ALL PASS、新增 B 外壳单态八断言与 C/D 面板滤镜同值断言全绿）；强制重建对照：touch editor.css/blocks.rs 后全量重编 wasm md5 与待部署 dist 逐字一致（518f101dcf…），证 dist 与 HEAD 7e196c6 源码对应。部署 staging 同口径注入和风 key（git 1798f5e 提取、只验长度 32 与 md5 指纹 63f146dc、线上 index 单处核验在位、staging 用后销毁、归档与仓库保持干净版），verify_live **LIVE == ARCHIVE**。可见性注记：外壳钮按下态修复存在于新版 index.html，用户当前所见更新条由旧版 index.html 渲染——须点本次更新进入 518f101dcf 后、再下一次版本更新的提示条起，按下态方为新口径；救援面板模糊同理自本版起生效。SW 更新条端到端自测补记（2026-11-25，用户指定我方自测、不等真机）：probe_sw_update 新增场景 E（常驻）——模拟用户真实一跳：旧代 = 现行 dist 原戳 518f101dcf（与生产同源、dist 三件套 md5 对账一致，其 index.html 即已修口径），新代 = 同源码仅 sw.js VERSION 戳递增（518f101dcfe，造版手法同 A/B/C、不动业务码）；旧代页面首装无提示、递增戳换代后条出现，条本体/文字/动作钮 computed 与同页 toast 逐项同值（同 A/C 口径）；真实条上绝对值断言：动作钮与关闭钮 -webkit-tap-highlight-color 均为 rgba(0,0,0,0)、border-radius 均为 999px；动作钮真实鼠标按压保持时 :active 底 computed = rgba(0,122,255,0.1)、关闭钮 :active 规则在位 = rgba(127,127,127,0.1)（样式表扫描；关闭钮不实压以免关条断链）；松开走完点击更新全链，同 context 第二页核验终态：新 SW activated 无 waiting、缓存仅 mynote-rustweb-518f101dcfe（不含旧代）、Diag SWUPD shown/clicked 两行在场、新代下不重弹。box 独立树 mynote-swupd-e2e 正跑 ALL PASS（43 项 = 原 27 + E/E2 新增 16）；坏变体自检（临时副本 dist 的 index.html 把动作钮圆角 999px 改 8px）如期判红 5 处（含 E 两处半径断言），新断言非恒绿得证。本地门禁 cargo test --workspace 全过 + verify_rustweb 14 节 ALL PASS。定级：Chromium 口径内「computed 口径 + :active 规则/实压底 + 双版跳全链」为 proven；iOS Safari 触摸高亮的实际绘制形状 Chromium 证不了、属 inferred（依据 = computed 口径与 CSS 绘制规则），box 绿不作真机结论；run_all_tests 登记不变（仍同一支 probe_sw_update）。六线合流链尾部署登记（2026-11-25）：生产构建 **4c5449cdaf**（wasm 4092946 B、md5 4c5449cdaf5628aae3524ef8c6702e2d），基线 = b405a54，cherry-pick 合流 9 笔：Editor 实例自有（9b8b02e，渲染查表改打开时交接 + 实例信号、唯一保留例外 = 反向链接读全表）、IDB 分条三笔（6761af8/23ed49b/38c24de：mynote-web v2、memos 店按篇分条、save_backup_delta 全调用点 delta 化、save_all 三店单事务；单篇保存 807,893→20,570 B 约 39 倍）、图标集统一两笔（c120610/b12e1dd，覆盖 callout-icon-svg 同改法不另合：独立 callout 两渲染点 + MD 渲染共三点均 icons::callout_icon_markup 单一出处、五 emoji 字面 web 源码零残留）、音乐卡封面归一（464b3d2）、粘贴胶囊接入统一机制 + 五语文案（319f29c）、首页置顶换使用指南（06a740c，seed_pin_swap 存量一次性互换、原形逐值校验、用户已改不干预）。冲突处置：idb.rs 以分条版为底保留 ceab157 的 quarantine kv 读写（QUARANTINE_KEY/load/save_quarantine 在位、kv 店从不整店 clear 已核）、main.rs 写回改 save_backup_full 且隔离先落盘顺序红线保留、run_all_tests/TESTING 两处列表冲突取并集。雷点复核：TitleDock 仍为 fab button 兄弟节点、根因注释在位；editor/render.rs 双改（MusicInputPill wrap + callout_icon_markup）都在；lang 五包键齐平 verify §8 守。合流抓漏两处并同轮根治：① 图文卡占位漏补 camera SVG（icons 线只剥五包文案前缀、渲染点无图标，probe_batch3 C-14 合流全量抓出）——占位 div 补 span.itc-placeholder-icon（与 gallery 空态同构）+ 全局样式类（无内联样式）；② 分条条目跨写路字节漂移（probe_twocol_flow_span F5 抓出：拆条迁移经 Value 序列化键序与全量/增量 typed 直序列化不同）——idb.rs 新增 memo_entry_raw 经 Value 中转统一三写路字节，字节长度不变（idb_split ① bytes=20570 断言不受影响）。探针治理（断言一字不放宽）：19+ 读回型探针改组装读（open 去版本、backup_meta + memos_order + memos 店组装；setMemosJson 注入同步清分条形态）；probe_batch3 C-14/C-15 的 📷 断言按图标集统一已定案设计更新（SVG 在场 + 文案去 emoji，几何判据未动，C-14 由此暴露上述漏补并已修）；probe_idb_split/probe_icon_unify 补登记 run_all（探针 40→42）并做门禁 argv 适配（BASE 传入时取树内 dist/仓内基线；idb_split ② 同版降级分支 = 快照组装读 + 迁移行首段核、迁移恰一次/深相等/顺序/幂等断言不变，全量旧版口径以 dist-old=518f101dcf 另行实跑过；icon_unify 基线 = 生产 518f101dcf 原探针 base 模式量测 54 点入 fixtures/icon_unify_baseline.json）；probe_music_cover 改自带纯静态服务（见该行注记）。本地门禁 cargo test --workspace 186 项全过（基线 165 + seed_pin 7 + stock_isolation 6 + idb 4 + proxy_img 4）+ verify_rustweb 14 节 ALL PASS + warning 与基线逐值一致（web 27 + core 1、零新增）。box 全量（独立树 mynote-merge2、8171 服务、开跑前 curl 核 served wasm md5 = 本 dist；dist 分片上传逐片 + 整包 md5 对账一致）：冒烟 15/15 + 探针 42/42 全绿——终轮整跑 56/57（music_cover 在统一 COEP 服务下如期假红、改自带服务后同 dist 复跑 ALL PASS），其余红项均已定性并闭环（VersionError×9 组装读适配、EADDRINUSE×4 他线遗留服务清端口、rescue A 快照 drain 竞态原样复跑过、state_resilience 一次红为本轮 8173 端口被自占的碰撞、让出后过）；叠合验收 probe_state_resilience（分条×逐篇隔离（R18）组合）与 probe_idb_split 在合并构建双绿。部署 staging 同口径注入和风 key（git 1798f5e 提取、只验长度 32 与 md5 指纹 63f146dc、线上 index 单处核验在位、staging 用后销毁、归档与仓库保持干净版），verify_live **LIVE == ARCHIVE**。真机验收待用户：Diag 改版观感 + 本轮间距/居中修正、救援面板玻璃模糊、音乐卡封面方形归一、粘贴胶囊长按拖动/删除/编辑与新文案、首页置顶互换（存量不满足 seed_pin_swap 原形条件时不自动换、须手动置顶）、图标集各面呈现（toast/空态/手势页/错误徽章/callout）。GitHub 推送未做（等用户凭据文件，本地 main 已领先远端 c9efccd 多笔）。SQLite 阶段三双写对账观察期部署登记（2026-11-25）：生产构建 **144273dc91**（wasm 4170246 B、md5 144273dc911aec021fe8f133561378ad），基线 = sqlite-phase3（自 main 884af07 cherry-pick 阶段一/二 13 笔 + 对齐修正 03ea602 + 实现 a0eec4b）：persist 门面三态后端（idb/dual/sqlite，运行时开关 mynote_backend_v1 + ?backend= 覆盖、默认 dual）、dual 编辑保存 SQLite 主写 + IDB 差量镜像（save_sync 行带 mirror=ok/fail 段、镜像失败不阻塞主写待对账）、冷启逐篇哈希对账（SQLite 为准单向收敛、Diag reconcile ok/drift/fail 行）、硬失败分形态姿态（dual 只读降级 + 常驻横幅、sqlite 阻断提示，两态写路径全拒）、迁移编排对齐分条（组装读入参 + 主线程存量归一/隔离先落盘 + 分条全量收敛镜像、quarantine_json 键不触碰）、导入两段提交分别记行、救援面板后端开关行（只动开关、回滚不需部署）。设计 §5 六项对齐差异逐项销账见 `ARCHITECTURE.md` 三·SQLite 接入演进与版本配对。本地门禁 cargo test --workspace 192 项全过 + verify_rustweb 15 节 ALL PASS（默认与 sqlite 两口径各一次）+ warning 与基线逐值一致（web 27 + core 1）。box 演练（独立树 mynote-sqlite-p3、8191 服务、开跑前 curl 核 served wasm md5 = 本 dist）：probe_sqlite_phase3 ALL PASS（38 项：迁移→双写 mirror=ok→对账 ok 302 篇 142–202ms、漂移注入 drift put=1 del=1 收敛、Worker 桩硬失败只读降级 + 编辑被拒 + 撤桩恢复、开关 idb/auto 往返且回 dual 以 drift put=1 收敛 idb 期编辑、导入两段行齐、导入途中杀页 drift put=302 del=1 收敛）；欠账补跑 probe_state_resilience ALL PASS（231 项）、probe_load_stock ALL PASS、probe_idb_split ①② 全过（dual 下写放大同测得 bytes=20196/40.0×）③ 多杀页变体过后探针快速翻页与独占锁释放节拍碰撞判探针耦合（占用面按设计拦截、非应用缺陷）；冒烟 blocks 47 ✓ ERRORS none（阶段二遗留 S3 两项直读断言在双写下转绿、销账）、list/editor2 ERRORS none。测试站 mynote-sqlite-test 同步部署（VERSION 144273dc91 线上核对在位）。部署 staging 同口径注入和风 key（git 1798f5e 提取、只验长度 32 与 md5 指纹 63f146dc、线上 index 单处核验在位、staging 用后销毁、归档干净版），verify_live **LIVE == ARCHIVE**。观察期自本部署起算：退出判据 ≥14 天且 ≥30 次冷启对账全等（或漂移均可解释）、零未解释漂移、零硬失败降级；回滚 = 救援面板「以兼容模式启动（存储）」重启即回 IDB。GitHub 未推送（等用户凭据，sqlite-phase3 分支本地留存）。存储阻断页五项统一/根治部署登记（2026-11-25）：生产构建 **a7698fd18e**（wasm 4177582 B、md5 a7698fd18eb9a0c7528481f9a94b27f7），基线 = main 79910fb（ff95a46 呈现统一+接管根治、084db7d 池分区指纹、79910fb §8 预算续更）：① 根色同源——.storage-blocked 底色改 var(--mn-root-bg, var(--primary-bg))（与 base.css html/body 默认层逐字同式）、摘 backdrop-filter 玻璃，EmptyState 内容不动、安全区 env 口径保留；② 进场对齐 sheetIn 单一口径（250ms 弹簧、仅 opacity、无位移，与确认底表/救援层同口径），消失端即时移除（救援层关闭同为即时 removeChild，无淡出机制可对齐、不新造状态机）；③ 监听代轮询——persist 三标记（OCCUPIED/READONLY/UNAVAILABLE）全置位点收口 set_occupied/set_readonly/set_unavailable → notify_state → 已注册回调推信号，main.rs 500ms 轮询整段删除（sleep_ms(500) 零残留），只读横幅状态同步同入此回路（其玻璃呈现不动）；④ 接管根治（用户真机实证：关正常窗口后无痕页不自动接管、重试无反馈、整页刷新才进）——等待/重试路径先 reset_bridge（terminate 旧 Worker 全新 spawn+install）再试，同实例反复 install 在 WebKit 拿不到已释放句柄为机制归因（inferred）、锁已释放与无痕存储可用为 proven；occupied Diag 行扩 install kind 分类（原文含 sync access handle → lock、余 other、无原文 unknown）+ 失败原文前 160 字，重试按钮加 is-retrying 忙碌态（1.2s 回落、opacity 0.55、pointer-events none）+ :active 0.75（外壳钮同族口径），文案未按 kind 分流（WebKit 锁冲突原文未实证、只落打点）；⑤ 池分区指纹（用户真机实证无痕被正常窗口占用挡住本身为缺陷）——池命名对齐浏览器分区边界：主线程解析 localStorage mynote_pool_v1（Worker 无 localStorage 权、经 init 载荷下传），同分区同指纹同池（独占口径不变）、异分区异池目录（.opfs-sahpool-<fp>，OpfsSAHPoolCfg directory/vfs_name 参数化，默认池路径逐字不变）；键缺失先查 IDB 存量（has_library_data 单键探针）——有存量回退默认池并写回 "default"（观察期现网池不换池不孤儿）、无存量才铸随机指纹（crypto 随机、无设备/账号信息），Diag 记 pool resolved 行（指纹只记哈希前 4 位）；IDB 侧与救援后端开关不动。verify §15 新增静态锁九项（notify 入口/回调注册/轮询零残留/根色表达式/sheetIn/reset_bridge/install kind/指纹键/池目录后缀），§8 sqlite 增量预算 +16KiB（本批主 wasm 较 144273dc91 实测 +7,336 B 归因续更）。本地门禁 cargo test --workspace 192 项全过 + verify_rustweb 15 节 ALL PASS（默认/sqlite 两口径）+ warning 与基线逐值一致（触碰文件零新增，既有 6 条 main.rs warning 仅行号位移、与主树对照同集）。box 验证（独立树 mynote-blockedui、8231 自带服务、开跑前核 served wasm md5 = 本 dist a7698fd1…）：新探针 probe_blocked_ui（tools/sqlite_bench/）ALL PASS——S1 同 context 双页：阻断层 computed background 与 body 根色逐值相等 rgb(242, 242, 247)、backdrop-filter none、animation sheetIn/0.25s、occupied 行 install kind=lock（Chromium 原文实证）、点重试 is-retrying 在场 + 按钮 opacity 0.55 + 1.8s 后回落仍可再点、关第一页接管 close→gone 403–449ms（两跑）；S2 双 context（模拟两分区）：同开互不阻断、池目录互不相同（.opfs-sahpool-9f84…/.opfs-sahpool-187d…）、A 导入标记篇 B 不可见（数据集独立）；S3 存量升级：预置 default 指纹建库 → 删指纹键重开仍 pool resolved: default（两行实证）+ 数据完好、全新分区铸 fp。接管对照（同探针骨架打归档 144273dc91）：旧构建 close→gone 1790ms → 新构建 403–449ms（约 4.4 倍；旧 500ms 轮询下限仅为其组成之一、主导项为旧 2s 等待节拍量化）。回归：probe_sqlite_phase3 ALL PASS（36 项，T1–T5b 全段）；smoke list ERRORS none；smoke blocks 47 ✓ ERRORS none——其 readS3Doc 直读助手为分条改造遗漏的陈旧口径（v1 开库 + memos_json 旧键），旧构建 144273dc91 同点同错对照实证为探针侧缺陷、非本批回归，box 副本已按组装读修（open 去版本 + backup_meta/memos_order/memos 组装、断言未动），仓库外资产待主线同步。box WebKit 取证（如实记）：阻断层渲染在场、occupied 行落 kind=other（Playwright 桌面 WebKit 的 OPFS 在取目录句柄步失败、非锁冲突、分类器未误报），该环境 SAHPool 不可用、接管不可测——iOS 口径仍以真机为准（阶段三门禁已真机通过），WebKit 锁冲突错误原文待真机 Diag 回传后定签名。部署 staging 同口径注入和风 key（git 1798f5e 提取、只验长度 32 与 md5 指纹 63f146dc、staging 用后销毁、归档干净版），verify_live **LIVE == ARCHIVE**（首跑 sw.js 边缘缓存旧戳、75s 后复跑通过）。真机复验待用户：关正常窗口后无痕页应自动进入（item 4 终判）、无痕与正常窗口同开互不阻断（item 5 终判）。GitHub 未推送（等用户凭据，本地 main = 79910fb）。彩云兜底合流部署登记（2026-11-25）：生产构建 **3a0665fb96**（wasm 4183634 B、md5 3a0665fb963f09c3aec8d483c1967427），基线 = main 4d92e2c（weather-caiyun 分支 2ab3338 cherry-pick 合入、单文件 weather.rs、main 自 4fb17a9 对该文件零改动、干净合入）：和风链失败点（请求失败/code 非 200/now 缺失）统一落彩云 v2.6 JSONP 兜底（单体 Moments.html 06585de 规格行为等价移植：MYCALLBACK 剥离、status ok 校验、skycon 22 项映射逐值移植、realtime.temperature 以 JS Math.round 语义取整、成功同写 weather_cache），Diag 来源打点 fetched provider=qweather / provider=caiyun-fallback、双失败 provider=fail。本地门禁 cargo test --workspace 197 项全过（基线 192 + 彩云单测 5）+ verify_rustweb 15 节 ALL PASS（默认/sqlite 两口径各一次）+ warning 零新增（触碰文件 weather.rs 零 warning）。box 抽验（独立树 mynote-caiyun-deploy、8231 自带服务、开跑前核 served wasm md5 = 本 dist；过程环境面如实记：首用 8123 被他线遗留服务占用致 HTTP wasm md5 与磁盘不符、换 8231 后一致；首跑探针未给 localhost 设 proxy bypass 致本地文档经代理取回异常、key 长度读 0，加 bypass 后正常）：注入双 key 长度实测 qweather=32/caiyun=16、Diag `WEATHER fetched provider=qweather 4° Cook CountyChicago Cloudy`、天气 UI 同值渲染。部署 staging 注入**双 key**（同一个 window.__APP_CONFIG__ 脚本块并列两键、head 内应用模块脚本前：和风自 git 历史 1798f5e 的 src/app-config.js 在 shell 内提取、只验长度 32 与 md5 指纹 63f146dc；彩云自 blob 02f9413e599ee1ad5cd3d02bb6d1fddf0bfba7e9 的 cyKey 在 shell 内提取、只验长度 16 与 md5 指纹 c0716145；两值绝未打印、未进仓库/归档），线上 index 单处核验双 key 长度/指纹与注入值逐一一致，staging 与 box 含 key 副本部署后销毁、归档走干净 dist，verify_live **LIVE == ARCHIVE**（首跑通过、无旧戳）。注记：彩云免费额度此前实测已耗尽（HTTP 429 'API quota is exhausted'、key 有效），兜底真实出数待额度恢复后由真机 Diag provider=caiyun-fallback 行验证；和风主链不受影响。GitHub 未推送（等用户凭据，本地 main = 4d92e2c）。无痕被挡根治部署登记（2026-11-25）：生产构建 **ffdc0845e2**（wasm 4199581 B、md5 ffdc0845e25a7ac40f2f4c41e9719cb2），基线 = main 3b39419（storage-classify-fix 分支 7d8d208 落码 + 7bd6674 预算续更 + 探针两笔 3545258/3b39419，快进合入）。真机定案（用户 Diag 导出 proven）：Safari 无痕/易失会话 OPFS 被 WebKit 政策性禁用、install 死在第 ① 步 getDirectory（原文 sahpool install failed: An error occurred while getting the directory handle），旧代码把一切 install 失败一律回 occupied、主线程无限等待，遂单独开无痕也被挡、重试永无效；上一批池指纹的跨分区锁泄漏立论同步推翻（隐私与正常模式不共享 OPFS、机制上不成立，指纹机制无害保留）。根治四面：① Worker 结构化分类——cmd_init 按 OpfsSAHError 变体回步位（directory/handle/file/register/unsupported）并提取 DOMException name/message，handle 步才回 occupied、其余步回新 status unavailable，主线程子串匹配分类（install_error_kind）整删、Diag 改记 step/name/msg 结构化字段；② wait_ready 对 Unavailable 立即退出（分类每次 init 尝试重估、Occupied 等待中可转轨）、Occupied 重建节拍退避（250ms×8 后转 5s 一轮）；③ dual 会话 IDB 降级（SESSION_IDB_ONLY 仅会话级、不落盘）：门面全量走 IDB 臂读写 + 常驻横幅（隐私签名 ephemeral 支/一般 session 支、五语新键 storage.ephemeral_banner/storage.session_banner）+ IDB kv 降级标记 session_fallback_ts，冷启 SQLite 恢复且标记新于迁移戳时 replace 式再迁移再直读、完成清标记并记 session fallback recovered 行，reconcile 加降级守卫；sqlite 形态 Unavailable 直接 UNAVAILABLE 阻断；④ 默认池身份根治——Worker 对 pool=default 显式特判（不再当指纹拼 .opfs-sahpool-default 后缀），存量先探后用零再迁移优先：依次探 .opfs-sahpool-default（现网用户当前库）与 crate 默认 .opfs-sahpool（阶段三窗口期库），探法 = 候选池 install→读 has_library/migration_stamp→pause 释放，先探到的有库者即用它、两池皆空才以 crate 默认开新库，Diag 记 pool resolved: default dir=实际目录；池指纹铸造临界区（读 LS→探 IDB→铸指纹）经 navigator.locks 串行化、不支持时直行不回退。verify §15 续锁（classify_install_error 在位、occupied 只认 handle 步、resolve_default_pool 在位、SESSION_IDB_ONLY 在位、install_error_kind 零残留），§8 预算按实测归因续更（主 wasm 较 3a0665fb96 +15,947 B、Worker 增量 +48 KiB）。本地门禁 cargo test --workspace 197 项全过 + verify_rustweb 15 节 ALL PASS（默认/sqlite 双口径）+ warning 与基线逐值一致（sqlite 口径 web 27、默认 28、core 1）。box 验收（独立树 mynote-privfix、各探针开跑前核 served wasm md5 = 本 dist ffdc0845e2；主线树重建 wasm 与 box 已验构建逐字节一致）：**WebKit 易失上下文主验 probe_ephemeral_webkit ALL PASS（17 项）**——全新易失上下文全程不出现 .storage-blocked、列表可用、Diag session idb fallback 行 step=directory name=UnknownError 且 msg 原文与真机 Diag 逐字一致、ephemeral 横幅在场、IDB kv 降级标记在位、导入（save_all）与编辑（save delta）均走 IDB 臂且无 save_sync 行、重载后标记篇与编辑内容仍在且再次进入降级（fallback 行 ≥2）；probe_pool_identity ALL PASS（14 项）：场景 A 旧构建（3a0665fb96）预置现网池有库 → 新构建 Diag dir=.opfs-sahpool-default、标记篇逐篇在、本会话无 migrate 行；场景 B 两池皆空首开 dir=.opfs-sahpool（crate 默认开库）、重开探用命中同池、数据在、无 migrate 行；probe_fallback_recovery ALL PASS（13 项，桩 dist 把 Worker init 恒回结构化 unavailable 造降级）：S1 降级会话导入落 IDB + 标记在位，S2 撤桩同 profile 冷启 load source=sqlite memos=1 + session fallback recovered 行 + 标记已清，S3 再冷启 reconcile ok memos=1（迁移同会话不跑对账为 SESSION_ALIGNED 既有设计、探针期望已按此修正）；probe_blocked_ui ALL PASS（同 context 双页真占用仍出阻断页、occupied 行新格式 install step=handle、接管口径不变；其 S3 行同步显示新 dir= 行形），probe_sqlite_phase3 ALL PASS（T1–T5b），smoke list/blocks ERRORS none。探针侧修正如实记（断言实质未放宽）：导入可见性断言改先回列表页并等渲染落定、doImport 在模态确认前加 800ms 落定等待——首跑红因 = 导入后停在设置页即断言列表可见、及模态刚入 DOM 即点击赶在确认处理接线前致模态空关，dbg_imp 对照（同桩 dist 同流程加落定后 IMPORT ok + IDB save_all ok、elementFromPoint 命中确认钮、横幅 z 3900 低于模态 5000 不遮挡）实证为探针时序伪影、应用无缺陷；probe_sqlite_phase3 首跑因 pwtest 缺 fixture 目录崩溃、补齐仓库同名夹具后复跑全过。部署 staging 注入双 key（同彩云批口径：和风 git 1798f5e 提取只验长度 32 与指纹 63f146dc、彩云 blob 02f9413e 只验长度 16 与指纹 c0716145、staging 反提取复核一致、用后销毁、归档走干净 dist），box Chromium 开生产域实活核验 window.__APP_CONFIG__ 双 key 长度/指纹与注入值逐一一致，verify_live **LIVE == ARCHIVE**（首跑 sw.js 边缘缓存仍旧戳 3a0665fb96、wasm 已新版，约 45s 后复跑通过）。真机终判待用户：无痕单独打开应直接可用（ephemeral 横幅、本窗口内可新建/编辑/保存、关窗即清除为无痕语义）、正常模式冷启与同分区双标签接管照旧、SQLite 观察期 Diag 判读照旧（reconcile ok 连续、无 backend unavailable 行；偶发 session idb fallback 仅应出现在无痕/易失会话）。GitHub 未推送（等用户凭据，本地 main = 3b39419）。 | probe_root_dim |
| 存量加载归一（专用探针） | 真机实态夹具（旧构建真实落盘 memos_json 原文 fixtures/stock_oldform_persisted.json：6 篇、数字 id×1、毫秒时间戳×12，非手写镜像）+ 种子页预置 D3 完成标记 mynote_stock_mig_v1=1（模拟标记已置位、盘上仍有旧形值）：boot1 加载成功（loaded persisted memos=6 + persisted state applied）、无 parse err、无 load-error、页面无「备忘加载失败」、MIGRATE d3 在场且 num_id≥1/millis_ts≥12（摘要断言口径 2026-11-25 同步：按键存在性/关键键值、不锁全串与键序——全键集 MIGRATE_KEYS 含 callout_move/callout_clear、fields_norm/layout_norm、mform/mdrop/mfield，与 probe_click_dead 同口径）、盘上 memos_json 已收敛写回（id/createdAt/updatedAt 全字符串、篇数守恒）、按标题文本锁定 demo_exhibit 卡真实 tap 进编辑器且 EDIT open 身份核验；boot2（标记仍在）加载成功、无 parse err、且不再产生 MIGRATE 行（已收敛、幂等，分段按最后一个 APP start 切，避 Diag 环形旋转伪影）。守的回归：D3 标记与归一写回非原子（标记同步置位、写回异步可被打断）致存量搁浅旧形、第四步单形化后新构建见标记跳过归一直接严格解析、首个旧形整数整库判死（2026-11-24 生产故障，根治与部署见根色行链尾登记） | probe_load_stock |
| 诊断页改版：等级/归档/自动删除/视窗页（专用探针，2026-11-25 用户定案） | 退役：旧三钮（刷新/复制全部/清空）与操作区零在场。自动删除行：标签+开关（复用编辑器开关口径，默认关）单独一行、行下说明原文「开启后日志超过30天自动删除」且位于等级行之上；开启后种入的 31 天前归档被清、2 天前保留、偏好落盘、Diag 落 autodel purged 1。开关命中区以 ::after 上下外扩至 40px（P-U5 口径、视觉不变，probe_tap_targets diag 页 0 个 &lt;40px）；等级行：现值+点开四档（全部/信息/警告/错误），错误档当天卡只剩 ERR 行、警告档 warn+error 可见 info 隐藏（种入 info/W 标记 warn/ERR 三行夹具），偏好落盘。归档胶囊：种入 2 份归档渲染为胶囊、文本 = 冻结时刻 YYYY-MM-DD HH:mm。视窗页：点胶囊进入，页头返回钮+标题「<胶囊文本>.log」+导出钮三件套齐，正文终端卡 computed 绿字（rgb(124,252,154)）黑底（rgb(17,17,17)）含归档行；导出经 share 替身调 1 次、文件名=标题、Diag 落 export ok；点当天卡进当天视窗（标题为当日日期+HH:mm.log），返回落回 Diag 页。box 实跑 ALL PASS（35 项，含圆角对照 2 项） | probe_diag_ui |
| 状态污染恢复（专用探针，毒化电池，2026-11-25 立项定案） | 判据（文件头全注）：深色 + 已迁移态种子（原生形 3 篇跨三天）下，R 组 = 加载成功、三篇可见、真实 tap 可打开、无 error 级 Diag 行（line_level 同口径）/无 PANIC/无 trap、boot_ok 与救援快照本轮写出。场景：S0 基线；S1/S2 Diag 缓冲非 JSON/截断（init 解析失败整表丢弃重建）；S3 Diag 周边键垃圾（archives 非数组/day 垃圾/level 与 autodel 垃圾值，各读路径回落）；S4 外壳暂存三键垃圾（swupd/rescue/panic，drain 先删后解析、坏 panic 不折入）；S5 偏好键垃圾组（lang/pack/imgsize/backup_history/pending_input/slash_recent/字号/独立滚动/weather_cache/hint，逐个回落默认或整键作废）；S6 备忘旧形字段混入（数字 id/毫秒戳/title 数字/pinned 字符串/deletedAt 垃圾串——迁移通道归一兜底，MIGRATE 行 + 写回收敛）；S9 manifest_raw 垃圾串（消费面 ok() 容错）。S8 全损保全组（memos_json 非 JSON/根为数组）：按设计走失败态，断言失败态呈现 + IDB 原文逐字未动 + 无 trap + 存活证据照常。**当前状态：已转绿（2026-11-25 修复落地，box 实跑 231 ✓ / 0 ✗ ALL PASS，判据一字未放宽）**——S7 五变体曾整库判死（真缺陷：结构层坏行无逐篇隔离（R18）），根治 = 存量加载逐篇隔离（core::migrate::normalize_stock_value：逐篇归一 + 节点守恒 + 模型试解析，坏篇整篇隔离、原文保全至 IDB kv 隔离区 quarantine_json，合并去重不堆积；写回顺序红线 = 隔离先落盘才收敛主库；导入 D2 维持整包严格不走隔离；MIGRATE 摘要新增 quarantined 键，两支摘要探针 MIGRATE_KEYS 已同步）。抢救路径：Diag QUARANTINE 结果行（isolated/stored/holds 计数）+ 备份导出附带 quarantine.json 条目（导入侧忽略）。core 集成测试 tests/stock_isolation.rs 六项（五变体/旧形不隔离/导入严格/根损不动/合并/导出附带）守之。量测治理：首跑存活证据三项全场景假红，定因为探针 tap 后 page.goBack() 退出应用落不透明源（evaluate SecurityError 被 catch 吞成假值），改编辑页内直验 + checkAlive 现读新鲜 Diag 行后全清 | probe_state_resilience |
| 音乐卡封面垫白（专用探针，2026-11-25 用户真机截图立项） | 判据：与用户同款夹具（知了/陳默之 Apple Music、meta.cover = Worker /meta 实测返回的 mzstatic 1200x630wp-60.jpg），深/浅两色各断言——渲染 src 经 /img 解码后末段归一为 600x600bb、img natural 方形 600×600、img rect 与 .lkc-cover rect 一致（铺满）、封面区比例 2.4/1 不变；容器 computed background 仅记录（--border-color：深 rgba(255,255,255,0.1)/浅 rgba(0,0,0,0.05)，img 铺满时本不外露）。定案：白是图片内容（wp 变体把方形封面垫进 1200×630 近白画布、底色实测 (248,248,248)、封面本体只占中间约 36% 宽、自带圆角阴影；截图白带 (247,247,249) 与之吻合），非容器留白、与深色适配无关；原版同病（同一 Worker /meta 数据源 + 同 CSS + 原版 proxyImg 仅 QQ 归一）。根治 = proxy_img 增 mzstatic wp 末段归一（blocks.rs，逐位扫描、与 QQ 分支同层同风格），core 侧 web 单测 proxy_img_tests 四项守之。box 实跑 ALL PASS（独立树 mynote-musicfix、8151 纯 http.server 无 COEP 口径；canvas 像素项因 Worker /img 无 CORS 头污染跳过，改以探针截图左缘 8×8 clip 取回本地 PIL 实测均值 (209,191,100) = 封面本体叶片色、非近白代偿）。环境注记：首轮误用 8143 端口（已被他线服务占用、实服生产 518f101dcf）跑出 wp 原样 + COEP 拦图假象，先 curl 端口 wasm md5 对账才定案——探针跑前须核服务身份。2026-11-25 合流轮起探针自带纯静态服务（无 COOP/COEP，8183）服树内 dist，run_all 统一 COEP 服务下亦可直跑（argv base 不采用，口径注记在探针文件头） | probe_music_cover |
| 种子置顶改指使用指南（专用探针，2026-11-25 用户定案） | 种子层：demo_guide「使用指南」为种子置顶篇、原种子置顶 demo_home「装修踩坑清单」不置顶（seed_tests 金标锁）。存量层（pin-guide）：加载期 seed_pin_swap 一次性互换——仅当两篇都在册、非待删、标题+正文与种子原形逐值一致（时间戳不参与比对）、demo_home 仍置顶且 demo_guide 仍未置顶时，互换 pinned（时间戳不动）并入写回收敛、Diag 落 `seed pin retargeted` 行；无完成标记、互换后状态不再满足触发条件故天然幂等。用户已自行取消 home 置顶 / 任一篇被改标题或正文 / 指南缺失或待删 → 不干预（数据主权口径，此类设备须用户手动置顶指南）。单元测试 seed_pin_tests 七项守三态+原形校验（互换生效且除两处 pinned 全库逐值不变 / 用户已改置顶 / 指南缺失 / 指南改标题 / home 正文被编辑 / 指南待删 / 新种子形态 no-op）。box 探针三场景：A 新种子首启置顶组为使用指南且 home 在普通组；B 旧存量夹具（fixtures/stock_seed_oldpin_persisted.json，改版前种子构造器直出的落盘形态）启动互换生效、Diag 行在场、盘上除两处 pinned 外逐值不变（深比较口径：null 值键与键缺席等价——Node.meta Option<Value> 的既有往返省键，任一写回皆然、与互换无关，探针注释有实证记录）、boot2 幂等；C 用户已取消 home 置顶的夹具不干预（无互换行、pins 不变、无置顶组） | probe_pin_guide |
| 种子播种触发（专用探针，fix_demo_backfill_after_import 立项、2026-12-02 改判后口径） | 判据四例（落盘回读走 IDB 组装读）：A 导入非空零回填——全新 profile 经 UI 真导入不含演示篇的夹具（夹具包本身无 seedDemoBackfilled 键、最旧形态）→ 冷启篇集恰为夹具集、演示零回填、信封带收口戳（导入在 apply 处强制收口、随库落盘）；B 非空零播种——IDB 直写旧存量（信封无收口键、设备标记缺失，后端钉 moment_backend_v1=idb）冷启零补入、篇集恰为存量集、再冷启不变（幂等；旧一次性补入形态在此恰红）；C 标记脱钩——旧存量 + localStorage 旧标记在位 → 冷启仍零回填、设备标记退役（getItem 回 null）；D 空库播种——IDB 直写空存量（信封在位、记录为零）冷启种子 6 篇整集落入（guide + demo 5、无 welcome/《第一篇备忘》）、再冷启不变。守的回归：[208] 本案（种子收口证据曾存设备级 localStorage、导入换库后误判回填）由触发面本身守——播种只认库内记录数、非空绝不插入；收口证据随库同生共死的居所机制（core 字段/SQLite meta/IDB 信封、导入 swap 同事务收口）由 verify [208] DB208 + [214] SEED214 + storage/ffi cargo 测锁 | probe_demo_backfill_import |
| 图片页（专用探针） | 点图进页（image 块大图）：.img-page 在场、.lightbox 不在场、标题 == 清单文件名 big-photo.jpg、Diag IMGPAGE open 带 name 与 nat=3000x4000；fit 适配渲染（用户 2026-11-24 14:05 真机改判，覆盖同日原尺寸口径：整图 contain 进页头以下可用区、大图只缩小、小图不放大、区内居中、首屏完整可见、页面不滚动）——大竖图 3000x4000 渲染宽 == 可用区宽、高按 fit 期望（min(1, 区宽/图宽, 区高/图高) 等比）且整图在视口内、居中偏差 ≤2、scrollHeight/Width 不溢出；小图 200x150 == 自然尺寸不放大、返回后编辑页滚动位保留（±2）；gallery File 项入口（标题 gal-photo.png、大图 2400x1800 同 fit 口径）；大横图 4000x1000 与方形图 2000x2000（image 块 fileId）按宽适配同口径；根色：图片页与列表页同值（根页面色）、返回编辑页恢复编辑 base。扩围入口（2026-11-24）：image 块 url 形与 gallery Url 项进页（标题 i18n 兜底「图片」、渲染 == 自然尺寸 30x20 / 40x24，小图不放大）；attachment 文件行（image 标志 false、manifest type=image/png）进页（标题 att-photo.png、大图 1600x1200 同 fit 口径）；非图片附件行负断言（PDF 行走分享链：share 以该 PDF 的 File 调用、无新标签、不进页、Diag ATT 记 shared；与 probe_attachment_open 同口径）。夹具 PNG 以 zlib 手工构造指定自然尺寸 | probe_lightbox_page |
| 附件打开分享（专用探针） | 夹具 ZIP 导入种入 PDF 附件 / 图片附件 / musicCard 文件行三面，桩记录 navigator.share/canShare/window.open/下载锚点击：PDF 行 tap 后 share 被以 File{季度报告.pdf, application/pdf, 2015B}、title=文件名 调用一次（canShare 先行、window.open 零调用），Diag ATT 结果行记 `open att-pdf-1 季度报告.pdf application/pdf 2015B -> shared`；音乐文件行 share File{演示音频.mp3, audio/mpeg}；图片附件 tap 走图片页（.img-page 在场、标题 == 文件名）不走 share；canShare=false 桩下不调 share、下载锚以文件名降级。Diag 解析按 JSON 数组逐行过滤（批 10 节流、轮询等结果行）。Safari 手势激活口径以代码时序 + 规范判定（预取 File、onclick 内同步发起），真机终判 = 点 PDF 弹系统分享面板；⑦ 附件行点按后菜单→BgSheet 链回归锁（diagnose_bgsheet_after_att）：长备忘打字获焦+滚动到附件行+真 tap 点行（Diag ATT -> download）后开菜单须留存（不被 S8 失焦回顶编排滚动误关）、点更换背景色底表出现且 Diag 记 menu closed -> bg sheet | probe_attachment_open |
| 图片几何预留（专用探针） | D-22 续项（imgsize 共用机制：字节头解析 PNG/JPEG/GIF/WebP 自然尺寸 + URL 尺寸 localStorage 缓存 `mynote_imgsize_v1` 回填 + reserve_style 三型 Capped/Natural/Fill，六处呈现点共用）：① 20 张 1200x2000 附件高图长备忘开页 T+300ms 解码 8/20（基线生产 91554d079d 同夹具 20/20 对照）、分步滚动后 20/20；② 尾地标 top 首屏 vs 全载后差 0px（≤1）；③ 混合备忘 9 个呈现点（独立图高图/URL 独立图/gallery File/gallery Url/附件图/图文卡/图文行/MD 行内 data/MD 行内 http）载入后渲染宽高与基线逐项一致（±1）；④ 9 点 img computed 背景逐项一致 rgba(0,0,0,0.03)（--fill-subtle 令牌；基线为 rgba(0,0,0,0) 透明——占位与载入为同一 img 元素、背景/圆角无跳变），URL 图再访挂起响应时占位盒 289x72.3 == 载入态、背景/圆角同值；⑤ URL 首次载入后缓存含该 URL [1600,400]、首访无预留（挂起盒 0x0）属预期明示。夹具 http 图由探针自带服务回 CORP cross-origin（应用 COEP require-corp 口径下跨源图必需）。box 对构建 7787ae0b3b 实跑 **ALL PASS（17 项）**；回归 probe_batch3 / probe_lightbox_page（80 项）/ probe_attachment_open 同构建全过 | probe_img_reserve |
| 图文卡满宽与 SVG 附件解码（专用探针，2026-11-28） | 夹具一篇五图文卡（竖 900x1600/横 1600x900/方 1000x1000/小 200x150/SVG 800x600 附件字节）+ 图文行对照，经备份 ZIP 导入：四形态（窄屏 393/横屏 852/宽屏流式双栏/宽屏独立双栏）逐卡断言——卡宽 == .blk-wrap 栏宽（左右 gap 0）、图区宽 == 卡宽、img 宽 == 图区宽、图高 == min(图区宽×自然高宽比, 468)（±1.5）、图已解码（natural>0、complete）；冷启首帧未解码态同满宽。基线 9ab0f2b 实跑：位图四形态全满（原生「高钳反算缩宽」在 CSS 无对应物、宽度缺陷 Chromium 口径不复现），SVG 卡四形态图区高塌 0（定因 proven：BlobMedia 无类型 Blob URL 不被 <img> 嗅探为 SVG；决定性实验 probe_svg_blob：无类型 blob 不解码、typed image/svg+xml 立即解码 800x600）。根治后 ALL PASS（73 项）：SVG 四形态解码且图高逐值合派生（269.3/468 钳/451.1/443.3）；静态侧 verify_rustweb §24 守（卡 width:100% 显式单点 / 468 钳双处同值 / img 几何四件 / BlobMedia SVG typed 恰一处，判据以声明边界锚定防 max-width 子串假绿）；落盘回读由探针 B→C 同 profile 重开备忘几何逐值不变守 | probe_itc_fill / probe_svg_blob |
| 菜单添加附件唤起（专用探针） | 夹具首块为大图（几何上压在编辑器菜单面板下方）+ 附件图片行：附件行真实 tap 仍进图片页（标题 att-photo.png、扩围入口不回归）；开更多菜单后以真实 touchscreen tap 点「添加附件」label 中心——filechooser 必须触发（label 原生唤起链完整交付）、不进图片页、Diag 记 EDIT menu closed；随后选入文本文件、新附件行落块（menu_att.txt）。守的回归（确诊 diagnose_addatt_imgpage.md）：关菜单不得在 pointerdown 预关——.is-closing 的 pointer-events:none 会在手势中途摘掉面板命中、兼容 click 改道离开 label、唤起链断裂（真机改道落点为下方图片块 → 误入图片页）；程序化 click 绕过命中测试测不出本病，故本探针全程真实 tap。第六轮链尾部署登记（2026-11-24）：生产构建 **91554d079d**（wasm 3550143 B、md5 91554d079d0126d4609aa11bc1b60329），含 U4 次级文字色 #68686d（24870c5）、探针治理三笔（ba67c27/ed71277/21c7a03）、图片页 fit 口径（076e806/b570877）、添加附件 label 修复 + 本探针（149db2c/2761227）、BgSheet 编排滚动修复 + attachment_open ⑦（6d31ae8/62e99c4）、过渡一致性 D-1 + page_transitions ⑧⑨（59392ef/fcd29cf/2e91d10）；本地门禁 cargo test --workspace + verify_rustweb 全过；box 测试树（8096）同步后 28 个文件逐个 md5 对账一致（分片上传的 tar 包 md5 与本地同值），全量冒烟 15/15 + 探针 20/20 全绿（probe_lightbox_page 80 项、probe_page_transitions 72 断言、probe_attachment_open 18 项）；部署三件套完成，verify_live 复跑 **LIVE == ARCHIVE**（首跑 sw.js 边缘缓存仍旧戳 bc55e05687、直查生产域后复跑通过，wasm 首跑即一致） | probe_menu_attach |
| 页面退出过渡（专用探针） | 4x CPU 节流下设置→列表、编辑→列表两条退出路径：① 进场动画 currentTime 在新页首现后 3 个 rAF 帧内 >0（帧数口径，毫秒值仅打印参考；审计恢复集 (a) 后本判据只锁栈式交接路径（设置→列表），编辑→列表串行口径下 ct 起步只打印参考、不判红——挂载长任务冻结进场起步为用户知情接受的代价；栈式交接修复前实测起步 ≈7 帧 / 117/133ms）；② 地标限定 .page-current 内（进入页自身 .main-header/首条 .list-item）单帧步进 ≤10px（原版 4x 基线 6.9px，修复前 11.8/11px），并输出 max 步进 argmax 帧信息（帧时间/地标所属层/相邻帧间隔）；③ 定格后（首现 +900ms）步进 ≤1px、scrollTop 全程恒定；④ 编辑路径窗口互洽（2026-11-23 审计恢复集 (a) 串行同帧口径，audit_band_diff_45b5b46.md）：离页期间根色恒为编辑值（开时基线）、离页编辑器根（#editor-root）自有底恒为开时基线计算色（2026-12-05 背景单源化后基线为透明、出场衬底色由根色恒编辑值断言承载，见 fix_web_bg_root_single_20261205）；防回归判据组（串行同帧语义）三条——离页期间无列表层（.page-enter 不在场、.page-current 无子元素，未预挂载）、离页舞台 .editor-stage.leaving 计算 position 非 fixed（编辑器在流内以当前页身份出场）、提交帧列表出现与根色翻转同帧（±1）且提交后根色撤除不回现、终值变量已撤且 html 计算色 = 列表默认 rgb(242,242,247)；改组内任一判据须连同 Nav 时序一起评审，静态侧另有 verify_rustweb 第 9 节双锁。修法 = 编辑→列表恢复基线 45b5b46 串行同帧交换（窗口内文档只有编辑器一层、提交帧卸载+挂载+翻色同帧、列表可见性以 editor_slot 为门；设置→列表仍走 App 层栈式交接）；判据治理（2026-11-23，只读审查裁定、主线已接受）：原 ① ≤40ms 毫秒口径在链尾 box 全量误红（设置→列表 67ms、编辑→列表 50ms）——采样器在 rAF 回调读 ct，结构性地板为插入后 1–2 个帧间隔，box 帧间隔约 25–33ms（探针内硬编码 4x 节流、与本机校准同口径，实际间隔随宿主拉伸），67/50ms ≈ 2 帧，与修复前 ≈7 帧真冻结量级不同，且同轮定格后步进/scrollTop/根色三项全过、原缺陷无复现证据，故改帧数口径（≤3 帧）；原 ② 全局地标查询在交接期命中离页层里设置页快照的 .list-item（设置内容层出场 X 行程 16px、.page-content 左右 padding 20px vs 列表 .container 16px），卸载帧地标身份切换的预测步进 19.7px 与实测 19.6px 吻合、进入页当时已完全遮住下层属屏幕不可见，属探针跟踪对象换人而非画面跳变，故地标限定进入页自身并增 argmax 帧信息输出。区分力预期：修复前构建 eb54197da7 在新判据下应仍红（ct ≈7 帧 > 3、步进 11.8 > 10），主线复验时实测；步进量法再治理（2026-11-23 方案 1，用户裁定）：cf1420c69b 复验中设置→列表步进判红恰 20px，取证 proven 为同容器跨页换对象——步进循环计入了（首现前一帧，首现帧）对，前帧采样到的是设置页复用 .list-item 类名的设置行（left 20）、后帧是列表首项动画起始帧（left 40 = 自然 16 + 起始偏移 24），40−20 = 20；同元素逐帧步进平滑（max 3.9，与曲线理论最大单帧位移 3.97 吻合）、layout-shift 全程 0 条、动画挂载帧即在位，真机无可见跳变。故步进统计改自首现帧起算、并加元素身份戳校验（仅同一元素相邻帧计入），③ 定格步进口径同步，阈值（≤10px / ≤3 帧）不变；区分力复验（2026-11-23 box 实测，如实登记）：旧构建 eb54197da7 在新探针下亦全绿（ct 两路 @第2帧、步进两路 0）——其串行交换的挂载长任务冻结为宿主算力敏感缺陷，本机 4x 节流校准时 ≈7 帧 / 117/133ms（步进 11.8/11px 为旧探针全局地标口径），box 上不复现，故本探针区分力仅本机校准口径成立、box 口径不成立；新构建无冻结的结论另有取证逐帧 trace（动画挂载帧即在位、同元素步进平滑）支撑，不单独依赖本探针区分力；白带定案登记（2026-11-23，用户打回补丁式修法后按记录复审重定）：与 2026-11-22 页面色泄漏（第四批根治）异源——分界证据：彼时根色静止态即错（use_drop 内 spawn 清理永不执行、编辑色残留根上，probe_page_side_effects 前后对照定罪，列表/设置/备份页顶底带全染、Chromium 可复现）；此次设备 Diag 实读 + box 实测均证实返回序列全终点于 root bg -> (root default)、其后无任何晚到 #FAFAFA 写者（含历史会话），派生静止态取值正确、Chromium 不复现。产生异色的状态在呈现侧：#14 栈式交接的离页窗口内页面状态已切列表、根色已派生为列表色，而离页编辑器仍以 #editor-root 自有底色（effective_bg 内联、min-height 100dvh 的 .detail 承载）作全屏不透明底留在下层——页面底色出现根色之外的第二来源（违背背景层级模型：根页面是唯一背景色源、上层容器不自带另一套底色），WKWebView 带区锁存该自有底色（#FAFAFA）且交接后无重采；不对称解释：现有备忘（内容满幅、编辑器根全程覆盖视口）中招，新建空备忘（内容近空、编辑器根底色覆盖面与触发面不同）与未滚动路径不复现，与带区采样面一致（浏览器采样微观规则为 inferred，应用侧第二底色源的存在为 proven 读码）。根治（终版，结构性，用户「彻底根治」指令）：改 Nav 提交语义而非颜色管线——编辑器离页窗口内页面状态不提交（selected 保留至卸载计时到时、与实例卸载同一任务清除，Nav::arm_unload 提交），与原版串行语义同构（出场期间当前页即编辑器、列表只是预挂载进入层）；派生保持页面状态纯函数（selected/page/data/DimStack/scheme，输入与函数不变、无离页特例），窗口内继续给编辑底，与 #editor-root 恒自带的 effective_bg 同值同源——不透明离页层不再是异色第二来源，编辑器以自身底色出场、衬底不透列表色；提交帧状态翻转、实例卸载、根色翻值同属一次渲染提交，带区只在此帧翻一次且与编辑器消失同帧、过渡后零残差。选型弃因：候选「进页全覆盖点翻转根色」——编辑→列表进入层至末帧才全覆盖（24px 位移 + opacity 0.94），翻转点退化为卸载帧，且状态 t=0 已提交而根色故意滞后属状态/输出不一致（与被回退版同病），窗口内带区=编辑色而当前页已盖满大半，为白带构型镜像，弃；候选「编辑器离页改快照层」——组件页从不出带区问题非因快照、乃其页面底恒 var(--primary-bg) 与非编辑页派生同值，快照对编辑器仍自带 effective_bg ≠ 窗口根色（锁存复发或改透明回透色残差），且重挂与单实例桥/全局监听清理竞态冲突，弃。曾试两版均回退：① 撤色后移卸载点 + 派生对象改「在屏编辑器」（状态已提交列表却让派生输出编辑色——派生对状态撒谎，用户裁定为「过渡带追页面色」的补丁）；② closing 时 #editor-root 改 transparent（带区虽正，离页衬底透出列表色 #FAFAFA→#F2F2F7 差 8 色阶/280ms，交换式残差，用户不接受）；on_close 的发起任务先行撤色（第六批口径）在本版一并去除——窗口内当前页仍是编辑器，先行撤色与状态矛盾且派生不会以编辑值重申（selected 未变、effect 不重跑），留之则窗口根色被钉在列表色；wiki 编辑器→编辑器为瞬时换键重挂（无离页窗口、新篇派生接管）、留槽同 id 重开 closing 复位，均不经本路径。终判在真机（现有笔记滚动后返回，带区即时与列表同灰、无白带残留）。留槽实测对账补记（2026-11-23，构建 5816604baa 验收）：④ 的 edbg 断言在 box 红（17 个离页帧 #editor-root 采样全 null、独立 rAF 转储同结论），本机对同构建 dist 以 MutationObserver 抓现场定案——离页起始帧 #editor-root 是被 Editor 自身换成 div.empty「备忘不存在」，非 diff 丢节点、非桥摘除。成因 proven：④ 的 setup locator（.img-card-title-text 与 .list-item .item-title-text 并集取 first）命中排在列表最前的新建卡（其根即 .list-item、内含 .item-title-text「新建备忘」），打开的是本会话新建空备忘，返回走 go_back 空备忘删除路径：on_close 先行登记离页、data.set 删备忘在同一任务随后落地，Editor 渲染首查 data 无此备忘即提前 return 空模板——App 槽位留存与 Editor 渲染对 data 在场的依赖脱节（LeavingEditor 设计明文「实例靠槽位留存渲染、不依赖 data 查得」在 Editor 层未落实）。灯箱颜色链重构登记（2026-11-24，design_lightbox_rootcolor.md）：灯箱在场经 LightboxPresence 镜像为 App 根色派生的正式输入（与 page/selected/scheme 并列，Editor 实例生灭绑定、use_drop 清 false 兜底），派生与两处先行写入（换色/scheme）统一经 derive_root_target 取值，口径现为 O1（在场不改值、根色恒编辑 base；D1 待真机 §10 一次取证定案后在该 helper 唯一落点落值）；Diag 侧 LBX 行含派生输入快照（ROOT_INPUTS）与 .lightbox 自身计算背景、open 后 300/1000/3000ms 重采样、CENSUS 增 lbx= 计数——探针侧 lbx 快照断言已由笔 4 探针笔补于 probe_root_dim ⑩ 段（本笔只落结构与静态锁）；静态侧由 verify 第 11 节守写入收口。与 root_dim ⑥ 无矛盾：⑥ 夹具备忘含图文卡、走普通路径不删 data；本机对照复测（真现有备忘 demo_exhibit）亦证实普通路径窗口内 #editor-root 全程在场、slideOut 在播、提交帧才卸载、DimGuard pop 在卸载帧——同一机制、两条路径分野。修复（editor.rs）：Editor 备忘来源加挂载首查快照回退（渲染期仍以 data 现查为准、快照仅现查无果时启用；与 state_owner 同口径——实例状态只归属其加载 id、挂载时定格），空备忘路径离页窗口内 #editor-root 与内容留槽至提交帧，删除语义与提交语义均不变（Diag 仍见 close empty memo -> deleted、根色侧既有绿项不受影响）；判据未动。setup 误点新建卡单列主线裁定：建议 locator 排除新建卡、使 ④ 名副其实测现有备忘路径；修复后两条路径均应全过（空备忘路径窗口内 edbg 恒基线、提交帧舞台与根色同帧消失）；setup 双路径补记（2026-11-23 收尾验收）：探针保留原空备忘段（点新建卡、走 close-empty 删除路径，断言全不动），新增现有备忘段——locator 排除新建卡（.swipe-wrapper:not(:has(.new-card-title)) 的首个内容卡标题），同 ④ 口径外加两断言：离页 slideOut 在播（离页帧内 slideOutToRight 的 currentTime 推进 ≥20ms）与 Diag 无 close empty memo -> deleted 行；两段分别计数、互不替代，④ 至此双路径覆盖（空备忘删除路径 + 真现有备忘普通路径）；恢复集 (a) 落地补记（2026-11-23 晚）：终版提交点口径部署后真机两轮复测仍 FAIL（构建 1a119d7886 / 1af457fdd4，顶带逐像素实测仍 250），按用户裁定改与基线 45b5b46 逐项对比审计定案——重叠交接的「列表挂载与根色翻转解耦」为白带唯一结构差（CSS/动画定义/退出清理/body::before 与基线逐字一致或无丢失，均阴性），编辑→列表已恢复串行同帧交换（构建 fdc3d8b14d），三条结构判据归入防回归判据组（串行同帧语义）、静态锁入 verify_rustweb 第 9 节；用户真机确认过渡色残留已解决（2026-11-23 21:23）；过渡统一收敛补记（2026-11-24，diagnose_settings_topbar.md）：设置页往返后列表停在浏览器滚动钳制残值（真机截图剖面 ≈110pt、搜索条/标题区被视口顶截断）定案——组件页旧栈式快照交接（即刻提交 + fixed 离页层重挂快照）不管理滚动、提交无结果侧打点，与编辑页已验证机制不一致为根因；已收敛为全应用一套机制（前进 go 即刻挂载、自列表进入先存列表滚动并回顶；返回 go_back 本页本体以 closing 在流内出场、页面状态保持到出场播完，提交点同任务翻转 page + 双 rAF 恢复保存滚动 + TRANS committed/POST/CENSUS/LATE 普查），栈式快照交接整套退役（.page-leaving 渲染层/CSS/快照载荷零残留，CENSUS leaving= 保留为恒 0 哨兵），静态侧由 verify_rustweb 第 12 节守（on_back 全经 go_back、committed 打点在场，已做可变红自证）；探针新增 ⑤ 设置→列表串行同帧组（出场窗口内列表不挂载、设置本页 slideOut 在播且 ct 推进、全程无 .page-leaving 节点、提交帧列表紧随出场结束、Diag 两行 TRANS 齐 + 提交后 CENSUS leaving=0）、⑥ 滚动保存/恢复（列表 0 与深滚两位往返：深滚位滚至最大并以实测值为恢复目标——852 高视口下种子列表最大滚动仅 ~70、写死数值会被钳制；设置内 scrollY=0、返回落定恢复原值、顶部像素剖面 RLE 与进入前逐字一致）、⑦ 组件页链（设置→备份→设置→列表：前进即刻交换、返回逐跳 committed 齐、MutationObserver 监测 .page-leaving 恒 0）；① 判据适用面随收敛变更——全部返回路径均为串行同帧口径，设置段改 serial（ct 起步只打印参考不判红）；过渡一致性审计补记（2026-11-24，diagnose_transition_consistency.md）：逐方向清点十个可达导航方向，统一机制本体全方向一致，唯一偏差 D-1 为诊断/语言页动画落点在根层（整页连 PageHead 滑动）与设置/备份/图片的内容层落点不一致——已收敛为内容层同形，静态侧 verify 第 12 节加 (iv) 落点锁（内容层 slide-in/out 各 ≥5、根层落点形态零容忍，可变红自证已做）；探针新增 ⑧ 图片页进入/返回组（进入：内容层 slideIn 在播、页头返回钮横坐标恒定、编辑器槽位同提交 stage-hidden、IMGPAGE open；返回：slideOut 在播、窗口内编辑器不显形、TRANS image leaving/committed 齐、编辑器滚动恢复进页前实测 ±2）与 ⑨ 子页落点组（诊断/语言进场根层无 slideIn、出场内容层 page-slide-out 且根层无 slideOut，D-1 回归锁）；全量回归补记（同轮 box 独立目录 8111、同 dist 戳 91554d079d）：冒烟 15/15 + 探针 19/19 全绿——首跑 8 红逐项定性全为环境面（fixtures/ 未同步致 drag_sort/drag_pickup ENOENT、8111 静态服务被 box 会话层回收致 lightbox_page 起连接拒绝共 5 支、smoke-rustweb-gaps 源码本不打印 ERRORS 行致自制 runner 判据过严误报——按 run_all_tests 真门禁 exit 0 + 无 ✗ 复核为 PASS），复跑全过、无产品红 | probe_page_transitions |

未覆盖（需真机）：拼音组合输入（编辑器桥不拦截组合态，靠真机验）、
Google Drive 云备份（用户定为待定，UI 如实显示未连接）。

## 二、脚本索引（批 13 P-D6，2026-11-23 建）

根目录只留在册脚本：日常定向入口（run_scenarios.sh）、全套门禁面
（run_all_tests.sh 逐套运行）与被在册文档引用的专项/审计探针。一次性/已退役脚本原移入
`archive/probes/` 归档（批 13 口径，共 295 个），该归档已于
2026-11-25 瘦身轮整目录退役、仅存于 git 历史（瘦身前提交
可寻）。新增长期脚本须在本索引补一行；
临时量测脚本用完即删，不留根目录。

日常定向入口：Web 用 `bash tests/run_scenarios.sh <切片或套件…>`，
iOS 用 `bash tests/run_ios_scenarios.sh <切片…>`（均可 `--from-diff`；
`--list` 列切片，套件/桥景与路径映射以脚本为真源）。

全套门禁面（用途见上方矩阵各行，入口 `bash tests/run_all_tests.sh`）：
冒烟 15 套 smoke-rustweb、smoke-rustweb-w2、smoke-rustweb-w3、
smoke-rustweb-i18n、smoke-rustweb-settings、smoke-rustweb-list、
smoke-rustweb-editor2、smoke-rustweb-misc、smoke-rustweb-visual、
smoke-rustweb-highlight、smoke-rustweb-blocks、smoke-rustweb-tails、
smoke-rustweb-wiki、smoke-rustweb-gaps、smoke-rustweb-export；
专用探针 15 支 probe_title_geom、probe_drag_sort、
probe_drag_pickup、probe_drag_handle、probe_bridge_input、
probe_batch3、probe_card_menu、probe_list_cards、
probe_canvas_focus、probe_lift_surface、probe_title_dock、
probe_slash_anchor、probe_root_dim、probe_page_transitions、
probe_undo_granularity。

| 专项/审计探针（根目录保留） | 用途 |
|---|---|
| probe_md_bistate | MD 双态呈现面 + 套用面（web-md-bistate-view 与双态套用批合流绑定，丙线 MB 集经文件头 CONTRACT 表绑定）：两态 data-mdstate 标记恰位、点击/键盘回编辑（公式同规、列表组合并）、代码编辑态多行源码、下方一行落段首（AL-7）；待办预览翻勾、分割线/`mathBlock` 双态；MB 套用面——骨架弱化 span、编辑态内再套用（换骨架/脱骨架）、选中不弹菜单栏（2026-12-09 用户裁定删选区浮条、只保留 / 菜单）+ 原生选区/复制不破 + / 菜单不受影响、顶栏 MD 钮已撤负对照；尾巴4（2026-12-09）多行 heading 编辑态逐行放大与预览同字号/行高、公式与链接同段（含链接文本内式）双渲染；静态面由 verify_rustweb §83/§84 守 |
| probe_audit2 / 3 / 4 / 5 | 2026-11-22 审计抽查：生产站口径、多行粘贴存储保行、逐行打字成组形态、原版同口径对照 |
| probe_pages_settings | 设置/备份/诊断双边只读审计 |
| .scratch_slash_anchor / .scratch_slash_ancestor | 斜杠锚定量测（面板锚点与祖先链 containing block 判定） |
| wide_orig_tmp / wide_run_tmp | 大屏双边对照量测（原版只读 / Rust 侧审计） |
| scripts/verify_live.py | 部署判据（R30）：LIVE == ARCHIVE 字节全等 + 部署必跑档（tiers.deploy）随每次部署跑 |
| scripts/verify_docs.sh | 文档门 D1–D5（链接/引用/§三生成一致/release 一致/结构），§三由 scripts/gen_docs_index.py 生成、禁止手改 |
| scripts/cloud-ime-inject.js + probe_cloud_ime_inject | 云端拼音组词注入模拟（云端注入/本地真序列/真机三层不互冒，链形见 WORKFLOW 8.17） |
| probe_caret_anchor_normalize / probe_caret_cover_seq | 选区锚规范化与原子续打盖字真序列探针（锁行为不锁代码） |
| probe_attach_stream | 附件真流式探针（100MiB 入店峰值增量与存储满回滚） |

> 2026-11-25 瘦身轮退役登记：probe_audit_indcols、probe_exit_anim、
> probe_katex / probe_katex_eval、probe_md_orig / probe_md_rust、
> probe_orig_time、probe_pages_editor_orig / _rust / _rust2、
> probe_pages_global、probe_pages_list、probe_responsive /
> probe_responsive_orig、probe_responsive_twopane、probe_scroll 系列、
> probe_slash 系列、probe_title_fs、probe_title_ghost、
> probe_title_tapmap、probe_twocol_matrix / probe_twocol_mix、
> probe_wave1 等专项探针已删，仅存 git 历史（本登记即其索引）。

## 三、探针与桥景纪律

### harness 共享（2026-12-08）

新探针断言计数与 zip 夹具走 `tests/lib/harness.mjs`
单源（`makeChecker` 的 ok/L/fails/done + `zipStore/crc32`），
启动/起服/开屏等待同走该文件（`launchBrowser` 转出
`tests/lib/launch.mjs`，另 `mobilePage/persistentPage/
serveDist/serveArg/waitSplash/readDiag/waitDiag/baseArg/
distArg/reportErrors`）；不再逐支复制 ok/fails/zipStore
与启动样板。存量同形 69 支已迁移、deploy 档 30 支
启动样板已迁移（infra-harness v2），断言语义与输出形
逐字不变，异构形态存量保留原样分批迁移。iOS census 普查引擎单源
`rust/apps/ios/app/verify_ios_census.py`（常驻进程 +
文件/正则缓存，判据与原内嵌版逐字等价）。

### 探针就绪门（Web 探针起手纪律）

首交互**禁固定睡眠**：导航后开屏覆盖窗约 1.5 秒、退场
时刻逐次漂移，固定 700/900ms 定时起手会落入覆盖窗内，
交互被覆盖层吞掉、探针报假红。统一就绪门：等开屏退场
+ 编辑根/目标根落定（条件轮询，上限 15 秒）→ 交互 →
落焦/效果验证 → 未达重点一次。新探针起手即带门；存量
固定睡眠起手已逐支普查整替（补门/已设门/不需门逐支
列账），整替时判据不动、原版负对照同签名复红才算定因。
链形见 `docs/WORKFLOW.md` 8.9。

### 迁移语料夹具（来源与脱敏口径）

`rust/crates/core/tests/fixtures/` 的 sample_memos.json /
sample_flutter_memos.json / sample_manifest.json 为迁移通道
回归语料（T-3，见 `docs/reports/v0.9.md` §3.3），core 层双端
共用（Web 经 WASM、iOS 经 UniFFI 消费同一迁移通道，同一套
语料两端同验）。

- **来源**：由 2026-11-19 真机互通验收的两份真实备份（原版
  导出 real_backup.zip 与 Flutter 版导出 flutter_export.zip，
  现仅存仓库外 moment-zip-acceptance/）中的 memos.json /
  manifest.json 结构派生；两份样本差异仅在 exportedAt，
  脱敏后保留此差异。
- **脱敏口径**（结构保留、内容替换）：保留全部键与结构、块
  类型与顺序、id（备忘/块/附件）、时间戳、exportedAt、
  pinned、attachment 节点的顶层 fileId/status/image、
  manifest 条数与 type、文件名重复模式；替换备忘标题为构造
  标题、doc 内一切行内 text 为编号构造样本句（空串保持）、
  avatars 的 data URI 为 1x1 PNG 占位、manifest 文件名按
  首次出现序改为 sample-photo-NN.<原扩展名>（同名同映射）。
  结果单份 memos 由约 5.4MB 降至约 7.7KB，真实笔记内容与
  真实图片数据零残留（标题原文、IMG_ 文件名、JPEG base64
  特征串均不出现）。新增夹具沿用此口径。
- **用途**：`tests/roundtrip.rs` 以「旧夹具 → 迁移通道归一
  → 内容/结构等价于期望原生形」断言；`tests/migrate.rs`
  存量扫描以块类型普查引用。原真实夹具（real_*.json /
  flutter_*.json，含真实内容）已随 T-3 落地移出仓库。
  同目录 stock_oldform_persisted.json 等为浏览器探针夹具，
  与本语料无关。

### 存储测试站真机复核（六步）

独立测试站 https://moment-sqlite-test.pages.dev（与正式版
数据互不相通，站内为自动生成的示例笔记）；纯 SQLite 已默认
上线生产后，本清单作测试站回归复核用途，检查口径以测试站
现行构建为准、演练台期望值随构建变化时先对账再判读。按序
做完六步，任一步对不上先停、截图并注明步数：

1. **演练台自检**：Safari 开
   https://moment-sqlite-test.pages.dev/storage-worker/index.html
   点「全流程自检」；算过 = 输出含 init `"status":"ready"`、
   migrate `"memos":20`、`load_all memos=20 ok`、搜索命中行
   （形如 `search … hits=20`）、`SELFCHECK DONE`。
2. **刷新后数据还在**：刷新演练台点「复验落盘」；算过 =
   输出含 `recheck load_all memos=20 ok`。
3. **应用诊断日志**：开应用首页等列表出现，进设置→诊断日志；
   算过 = 列表正常且日志含 `SQLITE load source=sqlite`
   （迁移行若演练台已先完成迁移则应用侧不再出现，属正常）。
4. **双标签**：新开标签页再开应用首页；算过 = 第二标签出
   「已在另一标签页打开」提示进不了列表，关第一标签后第二
   标签几秒内自动进入列表、笔记都在。
5. **改一篇并保存**：打开任意笔记改几个字等自动保存，进
   诊断日志；算过 = 有以 `SQLITE save_sync` 开头的行
   （如 `SQLITE save_sync upserted=1`，数字为改动篇数）。
6. **彻底关掉再重开**：上滑划掉 Safari 后重开应用首页；
   算过 = 列表正常、第 5 步改动还在、无加载失败提示。

### 沙盒 iframe 阻断存储：降级/无痕环境通用复现指引（2026-12-08 沉淀）

**触发原理**：宿主页嵌
`<iframe sandbox="allow-scripts allow-forms" src="目标页">`，
**不给 `allow-same-origin`**——iframe 成不透明源，
OPFS/IndexedDB/localStorage 全被浏览器拒，应用被迫走
存储降级路径，与 Safari 无痕（OPFS 政策性拒绝）同签名。
无需真机无痕、无需改产品码、无需预置失败夹具。

**适用场景**：一切只在无痕/易失会话/存储不可用时出现
的面——降级横幅与文案支别、会话数据不持久语义、降级
下各页（列表/编辑/设置/导入导出）的可用性与布局、
恢复/再迁移路径、Diag 降级决策行。其他功能/页面/模块
排查只要涉及「存储被拒时怎么办」都可套用。

**步骤**：
1. 宿主页（任意静态页或 data 页）嵌上述 iframe，src 指
   生产域或本地 dist 服务，尺寸按目标视口（如 393×852）。
2. 等应用启动落定（开屏退场为就绪门，禁固定睡眠判读）。
3. 先核降级真触发：降级横幅在场或 Diag 降级决策行在场；
   未触发（正常启动无横幅）说明该引擎未按不透明源拒
   存储，换引擎再试，不得拿正常态当降级结论。
4. 逐页逐功能走查目标面，记录形态与 Diag 行。

**判读要点**：
- 单页无异常不算通过：降级常驻面（如横幅）与各页特有
  浮层同场才暴露叠加问题，须逐页复核。示例（2026-12-08
  横幅黑块）：列表页横幅单独出现无黑块，进编辑页后与
  深色手势提示条 `.gesture-hint` 同底部槽位、提示条漏入
  槽位协调被横幅盖住露黑边；判读须核五占用者（提示条/
  横幅/toast/更新条/救援条）两两零重叠、间隙 8px，
  自动化口径由 probe_bottom_slot_stack ⑥ 段守。
- 数据语义：降级会话内新建/编辑应可用，关窗即清除；
  恢复正常源后应走再迁移/对账，不得静默丢数据。
- 与真无痕差异面（Safari 专属错误原文、工具栏/safe-area
  形态）沙盒法证不了，终判仍归真机。

**局限**：引擎差异真实存在——本机 Playwright WebKit
沙盒 iframe 内应用未完成启动（开屏不退、12s 后救援条，
2026-12-08 实测），该引擎下此法不可用；云端 Chromium
同法成功触发降级横幅。启动失败即停判读、换引擎或改走
合成挂载探针（生产同构 DOM 注入，见 probe_bottom_slot_stack
/ probe_ephemeral_banner 口径），不得把启动失败记为
产品降级缺陷。

### 桥景清单与调用法（原生测试面）

日常入口：`bash tests/run_ios_scenarios.sh <切片…>`（`--from-diff`
按改动文件选，`--list` 列切片，`--dry-run` 只打印）。与 Web
一样只跑改动点与联动消费方，不要落码后跑 `smoke_ios.sh` 全套，
也不要日常在真机跑 `export_probe` 全项。

分层：

- **落码后（本机）**：相关 `cargo test`；不构建 ipa、不跑全量
  `verify_ios.sh`。
- **推送前**：文档门 + 本批定向 cargo；不是出包门。
- **真机（MCP 测试桥）**：App 须前台。UITest 景走 `uitest_run`
  dryRun 取 actionToken（60 秒有效）→ 带 token 实跑 →
  `uitest_get_result`；scenarios 景走 `scenarios_run` /
  `scenarios_get_result`，两类结果通道勿混。
  `snapshot_restore_drill` 须显式 `armRestore: true`。
  导出面改动才跑 `export_probe`，并按 html/md/pdf 收窄。
- **合流前 / 出包前**：合流 `verify_ios_merge_gate.sh`（口径不变）；
  出包 `smoke_ios.sh`（默认契约 + 本批相关，见 `docs/WORKFLOW.md` 4.1）。
- **装机后收口**：`export_probe` 全项（现行 127）+ 核心桥景
  `md_dual_state` / `md_dual_state_cycles` /
  `hashtag_pill_roundtrip` / `enter_split` /
  `editor_selection_crossline`，交付前先桥上打开编辑页
  （`docs/WORKFLOW.md` 8.6）。

`slash_menu_flow` 已由 `md_dual_state` /
`md_dual_state_cycles` 代替，日常不再点该旧名。诊断日志覆盖
（`diag_tail` / 普查锁）是定位取证与静态契约，不是冒烟入口；
跑桥景时可用 Diag 判读对错。调用细节与 `docs/WORKFLOW.md`
5.4 同源。

### 量法定罪新例

- **开屏退场窗**：三支探针首交互以固定睡眠落在开屏
  覆盖窗内而假红，对照实验同机同窗可复现、产品码零
  改动；根治为就绪门整替（上节）。结论：导航后首交互
  的等待必须是条件门，固定时长在退场漂移面前恒不可靠。
  报告：`docs/reports/v0.9.md`。
- **判词伪影**：场景期望写于旧口径、产品已按新口径
  改判时，红项是期望未同步的伪影而非产品缺陷——定罪
  前先核期望与现行口径的血统；景侧问题只改景并注
  血统，proven 为产品 bug 才动产品码。桥景与探针红
  一律先过此判读（链形见 `docs/WORKFLOW.md` 8.4）。

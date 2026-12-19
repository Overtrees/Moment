# tree 探针「环境漂移」族逐件根治报告（2026-12-06）

> 状态：证据层历史记录（修复账）· 适用端 Web · 最近核对 2026-12-06（2026-12-06 文档精简批自 deploy 分支/历史提交回收）
> 结论状态：现行

分支：`deploy/web-merge-batch7-20261205`。用户 2026-12-06 07:53 令：批七复跑翻红两件 + D-1 不许停在「定性漂移、登记待处置」，逐一根治。
对象：probe_card_menu（长按拾起 no panel）、probe_undo_granularity（爆发文本落空 ""）、probe_bridge_input D-1（点击空块后 activeElement=BODY、键入落空）。
结论先行：**三件同根、proven**——导航后 `#mn-splash` 全屏覆盖层退场前，三探针的首次交互被覆盖层吞掉；探针侧就绪门缺失为根，产品侧无缺陷（覆盖退场后全链实测正常）。三件已全部根治（探针侧落码、断言判据一字未动），连跑验证全绿（D-1 所属套件余红仅 B-12 既有独立立项、非本线对象）。

## 一、通读账（原设计意图 / 状态流向 / 全部消费方）

- **probe_bridge_input `clickBlockCenter`**：`openMemo`（goto `?open=` → waitForSelector `[data-bid]` → 固定 700ms）后量块中心点 → `page.mouse.click` → 固定 250ms。消费方仅 D-1 三个子场景（URL 抑制 / 超长查询 / 对照弹面板）。同文件 B-8 段在批七修复线已立就绪门（等 `#editor-root` 动画落定 + 点击 + 光标验证 + 重点），但该门只在 B-8 的 spanPaste 内，共享 helper 未覆盖——D-1 走的正是未设门的 helper。
- **probe_undo_granularity `clickBlockCenter`**：与上逐字同构的独立副本，消费方为 ① 爆发粒度（空段点击后爆发键入）与 ⑤ 换篇兜底（⑤ 其后另有 setCaret 程序化落焦自救，故 ① 是唯一暴露面）。
- **probe_card_menu 长按路**：`importAndOpen`（goto → waitForSelector → 固定 900ms）后，五个站点各自 `wrapRect` → CDP `Input.dispatchTouchEvent touchStart` → 固定 750ms 单点读 `.card-menu-panel`。产品按压机（editor.js）：root pointerdown → touch 武装 `setTimeout(480)` → pickup → 卡菜单；pointercancel / 移动 >10px 取消；Diag 有 `press arm touch` / `card menu open` 记行。时点精度断言归 probe_longpress_feel（页内 25ms 采样口径，与本探针的「有无」判据分工）。
- **产品覆盖层**：`#mn-splash`（styles/splash.css：`position:fixed; inset:0; z-index:5900`）为启动全屏覆盖，Diag `SPLASH phase` 时序（SCROLLTRACE 批埋点）实测：show → anim → data → timeline → exit → takeover → end，其中 pace 段含刻意 dwell（实测 dwell≈1499–1529ms、takeover t≈1511–1601ms、end t≈1772–1860ms，自导航起算）。覆盖在场期间一切真实点按/触摸的命中点均为 splash 的 SVG 艺术层，编辑器不可交互——此为产品既定启动形态（真机用户同理不可点穿启动屏），非缺陷。

## 二、代码层 + 环境层故障清单（逐件 proven）

定因实验 `diag_drift.mjs`（临时诊断件、已撤）：对批七部署 dist（戳 c4a4675910、tree 克隆 Moment-webrun-s2、8097 端口自起服务）做同码对照——原样时序 vs 就绪门变体，同机同窗。

| # | 故障 | 层 | 证据（proven） |
|---|---|---|---|
| F1 | 三探针首次交互时序落在 splash 覆盖窗内（DOM 在场 + 固定 700/900ms < takeover ≈1.5–1.9s），交互被覆盖层吞 | 探针（时序设计） | E1 点击复刻 ×5：点击前 `elementFromPoint(块中心)=svg`（splash 艺术层）、splash 在 DOM、点击后 activeElement=BODY、caretIn=false、面板=false，**5/5 确定性复现**。E3 长按复刻：pointerdown 靶 = splash SVG、按压机未武装（pressing=false）、panel=false |
| F2 | 覆盖窗长度随机器状态漂移（冷/热缓存、负载、盘面），固定等待与 takeover 边界（≈1.5–1.9s）贴身相撞——同码时绿时红、负载高时确定性红 | 环境（漂移源本体） | SPLASH phase Diag 逐行：takeover t 在 1511/1512/1514/1598/1601ms 间漂移、purewait 807–1238ms；批七 S5 趟（轻载）边界落在等待之后 → 绿，复跑趟（部署线自身构建残留 + /data 一度 949M）边界后移 → 确定性红。pristine dist 同签名复红（部署线已实证）与此机制自洽：漂移在覆盖窗、不在 dist |
| F3 | card_menu 按压结果以固定 750ms 单点读判读，无条件轮询；覆盖退场后亦无第二次机会 | 探针（量法） | E3 对照：同按压改「等覆盖退场后按下 + 条件轮询等面板」即 panelMid/panel 均 true、Diag `press arm touch → card menu open → pickup` 全链落行 |
| F4 | clickBlockCenter 点击后不验证落焦，键入落空与产品缺陷在读数上不可分（D-1 曾被误读为 processInput 抑制口径差） | 探针（量法） | E1b 就绪门变体 ×3：hit=DIV.blk-p、active=DIV.run-host、caretIn=true、对照面板=true，3/3；E2 爆发变体 3/3 落焦且文本入块（原样组 2/3 命中 splash、焦点 BODY） |

排除项：产品按压机 480ms 定时器健康（probe_longpress_feel 同期以 ±100ms 精度通过 + 本线 E3-gated Diag 全链）；Chromium 二进制 pinned 1255 未变；字体度量只涉 B-12（独立立项、本线未动）；dist 字节漂移已被 pristine 二分排除（部署线实证）。

同族残留观察（登记、不在本线对象内）：probe_bridge_input 内 B-13/B-10 的裸 `mouse.click`（卡区点按）同为无门点击，本轮实跑均过（其前有 setCaret 程序化落焦与较长前置时延），是否补门请主线裁。

## 三、根治落码（整替点 / 退役点）

判据与模型断言一字未动；改的只是交互前时序与结果读法（固定睡眠 → 条件轮询/事件验证）：

1. **probe_bridge_input.mjs `clickBlockCenter`**：整替为「就绪门（等 `#mn-splash` 退场 + `#editor-root` 动画落定，waitForFunction 条件轮询、上限 15s）→ 点击 → 落焦验证（选区锚在目标块内）→ 未落入重点一次」，与 B-8 既有就绪门口径统一。D-1 三场景同门受益。
2. **probe_undo_granularity.mjs `clickBlockCenter`**：同型整替（该文件独立副本，同步同口径）。
3. **probe_card_menu.mjs**：`importAndOpen` 尾固定 900ms 整替为同一就绪门；新立 `pressCardStart`（就绪门 → wrapRect → touchStart）与 `waitPanel`（面板条件轮询、上限 3s），五个长按站点（②/②b/③/④⑤/⑥）整替原「wrapRect + touchStart + 固定 750ms 单点读」；⑤ 另加 `.mn-lifted` 在场等待后读拾起框。桌面右键段不经触摸路、由 importAndOpen 就绪门覆盖，未动。

无产品码改动；无断言放宽；无新增固定睡眠（新增等待全为条件轮询与落焦验证）。

## 四、验证账（tree 实跑，连跑 + 负对照）

实跑时点与 tree 状态：2026-12-06 08:01–08:40 CST 区间（tree 本地 00:01–00:40 UTC）；开跑前及每轮巡查 `ps` 均无 smoke_ios/cargo 进程（主线 0.9.123 冒烟在本线窗口内未启动，串行令牌无争用）、load 0.3–0.9、/data 余 3.1G。dist = 批七部署构建 c4a4675910（Moment-webrun-s2 克隆），8097 端口自起 serve_headers 服务，验后已停服并撤诊断件。

- **同窗负对照（原版探针、同 dist 同服务）**：probe_card_menu 原样跑 → ②「长按拾起弹浮层菜单 no panel」FAIL（与复跑签名逐字同）；probe_undo_granularity 原样跑 → ① 前置「两爆发落定文本 abcdefXYZ ""」FAIL（同签名）。D-1 的负对照由定因实验 E1 承担（原样时序 5/5 键入落空、就绪门 3/3 对照面板出现）。
- **修复版连跑 5×**：probe_card_menu **5/5 ALL PASS**；probe_undo_granularity **5/5 ALL PASS**；probe_bridge_input **D-1 三子断言 5/5 全 ✓**（URL 不弹 / 超长关 / 对照弹），套件 RESULT 恒 1 FAIL——唯一红为 B-12（五跑同签名 traj/expectedOff=95/starts0=[0,44,88]，系 2026-11-26 已定性的字体度量探针口径、§六独立立项，不在本线三对象内，未动）。
- **失败模式注入自检**：定因实验的 orig 变体即失败模式的人工复刻（覆盖窗内交互 5/5 被吞、gated 变体同窗全过），构成「量法对失败模式敏感、根治对失败模式免疫」的双向证据；另 E3 在 4x CPU 节流下 gated 变体仍全过。

## 五、四维交代（数据面）

本线只动探针（测试资产），不触产品数据路径：实时性/准确性/完整性/可靠性四维的产品面无变更；探针面对应项——判读实时性由固定时点读改条件轮询（呈现即真值）、准确性由落焦/命中验证保证（不再把覆盖窗伪影读成产品行为）、完整性为三对象全数收口无一以登记代替、可靠性为 5 连跑 + 负对照 + 节流对照三重账。

## 六、遗留与交接

- B-12 维持独立立项（本线未动，签名未变）。
- B-13/B-10 裸点击同族观察已登记 §二，请主线裁是否补门。
- 建议（主线裁）：其余以「DOM 在场 + 固定等待」起手真实交互的探针（如 probe_drag_pickup 的首按压）可按同一就绪门逐支普查——本线未越界代改。

## 七、就绪门普查补全（2026-12-06 补全线，主线裁：同根一并根治）

承 §六交接：B-13/B-10 补门 + 全探针普查。判据与模型断言全程一字未动；补门形态与 §三统一（等 `#mn-splash` 退场 + `#editor-root` 动画落定、waitForFunction 条件轮询、上限 15s）。

### 7.1 普查方法

全仓 97 支 probe_*（tests/ 87 + tools/sqlite_bench/ 8 + rust/apps/web/tests/ 1 + rust/apps/ios/app/tests/mathcorpus/ 1；probe_dualwatch 在 tests/ 与 rust 侧各一份、均计在内）逐支核「首次真实交互前的等待形态」。判定口径（承 §二 proven 机制）：只有**命中测试型裸交互**（`mouse.click/down` 坐标点按、CDP `Input.dispatchTouchEvent`、`touchscreen.tap`）会被覆盖层吞；locator 点按（Playwright 可动性检查含命中目标等待、自等覆盖退场）、程序化 DOM 点击（`$eval`/`el.click()`、不经命中测试）、程序化落焦后的键盘输入均免疫。故暴露面 = 「某次整页导航（goto/reload）之后、首个命中型裸交互之前只有 DOM 在场等待 + 固定睡眠」。

### 7.2 普查全账（97 支逐支点名）

**补门 15 支**（起手固定睡眠整替为就绪门；card_edit_swap 为在既有功能等待前增设门）：

| 探针 | 原起手形态 | 补门落点 |
|---|---|---|
| probe_bridge_input（B-13/B-10 段） | openMemo 固定 700ms 后卡区裸 mouse.click ×4（§二登记件） | 首个裸点击前增设门（同页会话一次覆盖四击） |
| probe_batch3 | openMemo：goto ?open → DOM 等待 → 800ms → clickBlockPt 裸点击 | openMemo 内整替 |
| probe_b_group | openMemoOn：goto ?open → DOM 等待 → 700ms → mouseDragText 裸拖拽/键盘流 | openMemoOn 内整替 |
| probe_slash_anchor | openMemo：goto ?open → DOM 等待 → 800ms → openSlashAt 裸点击 | openMemo 内整替 |
| probe_gallery_add_bar | goto ?open → DOM 等待 → 900ms → CDP touchStart 长按 | 打开序列整替 |
| probe_music_capsule | goto ?open → DOM 等待 → 900ms → CDP 触摸 | 打开序列整替 |
| probe_card_edit_swap | goto ?open → DOM 等待 → 图片解码功能等待 + 600ms → enterEdit CDP 长按（解码快时仍可落窗内） | DOM 等待后、解码等待前增设门（解码等待与 600ms 不动） |
| probe_drag_pickup | openMemo（SPA 开篇）→ 1500ms → 首个 mouse.down 按压 | openMemo 内整替（主线点名件） |
| probe_drag_sort | 同上（另含第二 context 的 CDP touchStart） | openMemo 内整替 |
| probe_lift_surface | 同上（CDP touchStart 长按量测） | openMemo 内整替 |
| probe_delete_undo | goto → DOM 等待 → 1000ms → CDP 触摸左滑 | 起手整替 |
| probe_swipe_mouse | goto → DOM 等待 → 1200ms → 裸 mouse 左滑 | 起手整替 |
| probe_tap_targets | goto → DOM 等待 → 800ms → 量测 → CDP 触摸左滑 | 起手整替（量测移门后、口径不变） |
| probe_undo_toast_safearea | runRegime：goto → DOM 等待 → 1000ms → CDP 触摸左滑（两档 inset 各跑一遍） | runRegime 内整替 |
| probe_live_b5_avatar | longPress 内手写固定 1800ms「等开屏层退场」（注释自陈、与实测接管漂移上限约 1.9s 贴身相撞） | longPress 内整替为条件门 |

**已设门、点名跳过 9 支**：probe_card_menu、probe_undo_granularity、probe_longpress_feel、probe_ms_check_left、probe_multiselect、probe_multiselect_selection（以上为 waitForFunction 同口径门）；probe_occupied_mirror_export、probe_occupied_readonly、probe_search_cache（等价形：`waitForSelector('#mn-splash', {state:'detached'})`）。

**不需门 14 支（有裸交互、但首个裸交互不在起手窗内）**，逐支理由：probe_attachment_open（首交互为 locator tap，首个裸 tap 在多轮交互 + Diag 轮询之后）；probe_canvas_focus（导入流 + 程序化 SPA 开篇之后）；probe_click_dead、probe_load_stock、probe_state_resilience（三支同型：tap 前有 waitDiag 功能轮询、以 Diag 落行证明应用已完成接管）；probe_drag_handle（程序化点击 SPA 开篇、点按后断言为负向、被吞不改变判读）；probe_lightbox_page、probe_menu_attach（导入 + SPA 开篇之后）；probe_list_cards（多轮 locator 交互后、其编辑器入口亦为 locator 点按）；probe_page_transitions（唯一裸 tap 在长会话深处、余皆 locator，其固定睡眠为转场采样窗、属量测本体）；probe_root_dim（两轮导入/导出流之后）；probe_title_geom（locator 开篇 + 键盘流之后）；probe_twocol_flow_span（两次完整 openMemo 周期 + 多轮量测之后）；probe_sw_update（唯一裸点击点的是更新条按钮、其出现本身即应用已接管的功能信号；其 D 场景以开屏残留为量测对象、不得设门）。

**不需门 59 支（无命中型裸交互）**：其中 38 支交互全为 locator 点按 / 程序化点击 / 程序化落焦键盘（免疫类）——tests/：probe_a11y、probe_avatar_button、probe_backup_fresh、probe_block_compat、probe_bridge_kill、probe_demo_backfill_import、probe_diag_capsule、probe_diag_decision_coverage、probe_diag_ui、probe_editor_bg_seam、probe_empty_states、probe_export_sync、probe_gestures、probe_glass_blur、probe_icon_unify、probe_idb_split、probe_img_firstframe、probe_img_reserve、probe_inline_paint、probe_itc_fill、probe_live_b5_hashtag、probe_music_cover、probe_pages_settings、probe_recycle_bin、probe_rescue、probe_run_host、probe_scroll_perf、probe_shortcuts、probe_tag_derive、probe_title_dock；rust/apps/web/tests/probe_dualwatch；tools/sqlite_bench/：probe_attach_reconcile、probe_blocked_ui、probe_caliber_gate、probe_ephemeral_webkit、probe_fallback_recovery、probe_rename_migration、probe_sqlite_phase3。另 21 支纯量测/无交互（含以开屏本身为量测对象者）——probe_determinism、probe_banner_radius、probe_bottom_slot_stack、probe_card_face_align、probe_dualwatch（tests/）、probe_editor_toprow_safearea、probe_float_safearea、probe_launch_readability、probe_pin_guide、probe_rescue_safearea、probe_secondary_text_aa、probe_selected_highlight、probe_splash_anim_webkit、probe_splash_frames、probe_splash_pacing、probe_splash_replica、probe_splash_swupdate、probe_storage_mode、probe_svg_blob、probe_weather、probe_takeover。

### 7.3 验证账（tree 实跑，dist = c4a4675910、8097 自起服务）

机位纪律：开跑前及各轮巡查 `ps` 核无 smoke_ios/cargo；中途主线 0.9.123 冒烟进场，本线主动停跑让行、冒烟结束后（进程清零）续跑余批；冒烟自身结果归主线、本线未介入。

- **补门 15 支逐支连跑 3 次**：probe_bridge_input 3/3 仅 B-12 红（既有独立立项、签名与 §四逐字同，B-13/B-10/D-1 全绿）；probe_card_edit_swap、probe_delete_undo、probe_drag_pickup、probe_drag_sort、probe_lift_surface、probe_gallery_add_bar、probe_music_capsule、probe_live_b5_avatar、probe_swipe_mouse、probe_tap_targets、probe_undo_toast_safearea 均 **3/3 零红**。
- **三支带红、负对照定性（同 dist、同窗、原版探针复跑）**：
  - probe_batch3 补门版 3/3 恒 2 红（D-17 宽屏内缩、C-14 占位盒）；原版复跑 4 红（同二件 + C-11 点击新窗、C-14 选中态）——D-17/C-14 占位盒为本 dist 既有红、与补门无关；补门反而消去 C-11 与 C-14 选中态两件点击时序红（4→2）。
  - probe_b_group 补门版 3/3 恒 9 红（B-7 栏锚族）；原版复跑同 9 红、签名逐字同——既有红、补门无涉。
  - probe_slash_anchor 补门版 4 跑恒 6 红（K5a/K5b/K5d×2/K5e×2，跨卡/全选删除族）；原版复跑 9 红（同 K5 六件 + K4 退格焦点 + K7×2 点击进编辑态）、另一跑 7 红——K5 族为本 dist 既有红（原版在场、非补门引入），补门消去 K4/K7 点击时序红并使余红集稳定。K5 族根因不在本线对象（判据未动、未代改），登记请主线另行定级。
- **未改探针抽查 3 支复跑**（验普查判定无误伤）：probe_attachment_open、probe_canvas_focus、probe_lightbox_page 各 1 跑零红，与 7.2「不需门」判定一致。
- 落码：提交 732902cb（15 文件、+212/−13），已推送 deploy/web-merge-batch7-20261205 并 ls-remote 对账；验证后 tree 克隆（Moment-webrun-s2）对照件已撤、服务已停。

### 7.4 四维交代

同 §五：本线只动探针（测试资产），产品数据面四维无变更；探针面——补门后 15 支的起手判读由固定时点改条件轮询（呈现即真值）、落点命中由覆盖退场条件保证（不再把覆盖窗伪影读成产品行为）、普查 97 支全量列账无一以登记代替应补之门、可靠性为逐支 3 连跑 + 三支负对照 + 抽查 3 支的四重账。

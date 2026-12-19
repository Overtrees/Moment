> 状态：证据层历史记录（基线量测）· 适用端【双端】· 最近核对 2026-12-07
> 结论状态：历史证据

# 重构 Phase 0 基线量测（线 A，2026-12-07）

基线：worktree `~/workspace/Moment-overhaul`，分支
`feat/editor-state-overhaul` @ `d6e784f`；Web 生产戳
`a878793d7b`（构建树 HEAD `3002ead`，见 `CONTEXT.md` 当前状态节
与 `deploy_web_below_mid_20261207.md`）；iOS 现行 0.9.127
build 155。本线只读量测 + 本报告一文件，未改产品代码、未提交、
未跑 `gen_docs_index`（协调者串行收口；因此本报告入仓后
`verify_docs.sh` 的 §三生成一致性在收口前预期红，属流程账非基线红）。
量测期间同 worktree 有并行线在途改动（P0 两件修复：
`editor.js`/`model.rs`/`ops.rs` + 新探针一支），LOC 以开工时
HEAD `d6e784f` 树面为准，在途 diff 不计入；门禁时长受并行线
机器负载影响，只作量级基线、非独占机位读数。双端卡块机制
冻结，本线未触碰。

## 一、LOC 分面（HEAD `d6e784f`，行数 = 文件行数含空行/注释）

| 面 | 口径 | 文件数 | 行数 |
|---|---|---:|---:|
| 共核 core | `rust/crates/core/src/**/*.rs` | 13 | 11,580 |
| 共核 storage | `rust/crates/storage/src/**/*.rs` | 2 | 3,804 |
| 共核 ffi | `rust/crates/ffi/src/**/*.rs` | 1 | 1,099 |
| **共核 src 小计** | 上三面 | **16** | **16,483** |
| 共核 tests | `rust/crates/{core,storage}/tests/**/*.rs`（core 12 件 3,129 + storage 6 件 1,346；ffi 无） | 18 | 4,475 |
| Web src | `rust/apps/web/src/**` 全文件（Rust 44 件 38,236 + `editor/js/editor.js` 1 件 3,565） | 45 | 41,801 |
| iOS 产品 Swift | `rust/apps/ios/app/*.swift` 中非 `MomentBridge*` | 132 | 65,394 |
| Bridge Swift | `rust/apps/ios/app/MomentBridge*.swift`（界定口径：文件名以 `MomentBridge` 起头者全计，含 UITest/Scenarios/ExportProbe 等桥侧文件；全量进生产包、无 DEBUG 隔离） | 67 | 39,799 |
| iOS Swift 合计 | `rust/apps/ios/app/*.swift` | 199 | 105,193 |
| tests mjs | `tests/*.mjs`（其中 `probe_*.mjs` 94 件 24,768 行；`smoke-rustweb*.mjs` 15 件 + `boot_probe.mjs` 1 件共 3,323 行） | 110 | 28,091 |
| tests py | `tests/*.py` | 8 | 685 |
| tests sh | `tests/*.sh`（run_all/run_scenarios/run_ios_scenarios） | 3 | 1,133 |
| 门禁 verify_rustweb | `scripts/verify_rustweb.sh` | 1 | 5,925 |
| 门禁 verify_docs | `scripts/verify_docs.sh` | 1 | 531 |
| 门禁 verify_ios 入口 | `rust/apps/ios/app/verify_ios.sh` | 1 | 496 |
| 门禁 verify_ios 分片 | `rust/apps/ios/app/verify_ios.d/*.sh`（11 件，01–11） | 11 | 32,735 |
| 门禁 verify_ios 辅助入口 | `verify_ios_static.sh` 30 + `verify_ios_merge_gate.sh` 56 + `verify_ios_select.sh` 101 | 3 | 187 |

未计入上表、单列备查：Web `lang/*.json` 5 件 3,060 行、
`styles/*.css` 5 件 3,335 行、`rust/apps/web/tests` 1 件 174 行；
storage-worker src 1 件 1,088 行；`rust/apps/ios` 下 app 外
Swift 5 件 2,056 行（bindings `moment_ffi.swift`、`src/App.swift`、
app/tests 1 件、spike 2 件）；`bridge/` 4 件 1,876 行（含 1 件
`.pyc`）、`tools/` 12 件 2,265 行；文档证据层 reports 517 份 +
archive 147 份（`verify_docs.sh` 实跑口径）。

### 总计与复用率口径

- 双端产品面 = Web src 41,801 + iOS 产品 65,394 + Bridge
39,799 = **146,994 行**。
- 复用率（主口径）= 共核 src 16,483 / 双端产品面 146,994
= **11.2%**。
- 备选口径：共核 src /（双端产品面 + 共核 src）= 10.1%；
共核含 tests（20,958）/ 双端产品面 = 14.3%；剔 Bridge 后
共核 src /（Web + iOS 产品 107,195）= 15.4%。
- 与执行方案 §1.1 对账：方案「共核 20,958 行」= 本表 src
16,483 + tests 4,475，含测试口径；方案「iOS 105,314 /
Bridge 39,796」与本表 105,193 / 39,799 差 +121 / −3 行，
属量测时点/口径差，本表以 HEAD `d6e784f` 实测为准；
方案「探针 27 支未入闸」实测 26 支（见第四节）。
- 全量账（产品面 + 共核 src + tests 三面 29,909 + 门禁
39,874）= **233,260 行**；门禁面（39,874）已达 Web src
量级（95%），tests+门禁合计 69,783 行 ≈ 双端产品面的 47%。

## 二、产物

### Web dist（主检出只读量测）

`~/workspace/Moment/rust/apps/web/dist`（构建树 HEAD `3002ead`、
生产戳 `a878793d7b`，与 `deploy_web_below_mid_20261207.md`
构建账逐值一致）：

| 项 | 值 |
|---|---|
| 文件数 | 28 |
| 总字节 | 7,321,117 B |
| 主 wasm | `moment-web-59d5630acb_bg.wasm` 4,404,540 B |
| storage-worker wasm | `storage-worker/pkg/moment_storage_worker_bg.wasm` 2,275,798 B |
| sw VERSION | `a878793d7b`（`dist/sw.js` 第 3 行实读） |
| 胶水 JS | `moment-web.59d5630acb.js` 95,718 B |
| index.html | 74,835 B |

注：主检出当前 HEAD 已是 `d6e784f`（部署报告 + CONTEXT 戳记
提交），dist 本体为 `3002ead` 构建产物、未随文档提交重建，
上表为该 dist 实测。

### iOS ipa

- 现行版出包体积有记载：0.9.127 交付包 `Moment-0.9.127.ipa`
**15,349,114 B**（md5 `bb05064d4692a414259f96775050cb9c`），
出处 `docs/archive/release-legacy/release_0.9.127.md` §三。
- below-mid 批构建产物 `build/Moment-stage2.ipa`
**15,360,589 B**（sha256 `3f154290b59c5f33…`），出处
`docs/reports/fix_md_below_mid_parity_20261207.md` iOS 构建节；
该包为 0.9.127 之后 below-mid 改动的构建证据、非新版本号
出包，较 0.9.127 交付包 +11,475 B。
- 本机无 ipa 本体可实测，上两数为文档记载值、非本线实测。

## 三、门禁实跑（worktree，本机，2026-12-07 下午）

`PATH="$HOME/.cargo/bin:$PATH"` 前置。时长为墙钟，含并行线负载。

| 门 | 命令口径 | 结果 | 时长 |
|---|---|---|---:|
| verify_rustweb（裸 worktree） | `bash scripts/verify_rustweb.sh` | **FAIL，14 红**——全为 dist 缺失（worktree 无 dist：壳/sw/manifest/图标/胶水/wasm/lang×5 共 12 件 + 指纹胶水/wasm 件数 2 条）；余 247 绿 | 14.8 s |
| verify_rustweb（指主检出 dist） | `bash scripts/verify_rustweb.sh ~/workspace/Moment/rust/apps/web/dist`（脚本支持 dist 目录参数，源码面为 worktree HEAD） | **ALL PASS，262 绿 0 红**（§1–§84） | 24.0 s |
| verify_docs | `bash scripts/verify_docs.sh` | **ALL PASS，5 绿 0 红**（链接 154、反引号引用 2,009、reports 517 + archive 147、release 一致性、结构 664/664） | 6.3 s |
| verify_ios 静态段 | `bash rust/apps/ios/app/verify_ios_static.sh`（脚本头口径：无 iOS 工具链/无产物时只跑源码形态/普查/清单组，切片自 verify_ios.sh 逐字抽取；产物依赖组与 swiftc 实跑组不在此面） | **STATIC ALL PASS，0 红**；incl 清单列 224 组次、去重 222 组（[220]/[239] 各出现 2 次，组号撞号在案）；✓ 1,103 条 | 114.5 s |
| cargo test | `cargo test --workspace`（rust/ 下，冷 target） | **全绿：26 组、419 通过、0 失败、1 ignored** | 886.5 s |

verify_ios 静态段附带发现：输出含
`cat: MomentBridgeScenariosXDrag.swift: No such file or directory`
——`verify_ios.sh` 第 121 行 UITest/Scenarios 合读面 cat 清单
引用不存在文件（仓内实有 `MomentBridgeScenariosWriteDrag.swift`），
cat 失败非致命、静态段仍 PASS。属门禁引用漂移，登记待 I3 治理，
本线未改。

verify_ios 全量（含 `--ipa` 产物组）本线未跑：本机无 ipa 本体、
出包归 tree 机位；最近记载为 below-mid 批
`verify_ios.sh --ipa` 255 组 ALL PASS（同上报告）。

### cargo test

冷构建全量（含测试编译，workspace 成员 core/storage/ffi/web/
gen-index）：26 组 test result、**419 通过 / 0 失败 / 1 ignored**
（ignored 在 storage `save_chain_gate` 组），墙钟 **886.5 s**
（并行线同机 build/probe 负载下；load 峰值约 7）。组面构成：
core lib 87 + core 集成 12 组 102、ffi 10、gen-index 0、
storage lib 38 + storage 集成 6 组 25、web 167、doc-tests
3 组 0。长尾组：storage `backup_streaming` 2 项 197.8 s、
storage lib 38 项 148.7 s、core `backup_zip` 14 项 83.5 s，
三组占测试执行时长绝大部分，其余 23 组均 ≤0.6 s。

环境账：原定 `CARGO_TARGET_DIR=/tmp/moment-phase0-a-target`
首跑因 /tmp 为 512 MiB tmpfs、编译中途 ENOSPC 失败（471 MiB
占满，rc=101，非代码红）；改 `~/.tmp/moment-phase0-a-target`
重跑全绿，量测后已清理。后续本机 cargo 全量勿再指 /tmp。

## 四、探针普查

判定口径：**入闸 = 被 `tests/run_all_tests.sh` 专用探针循环
实际执行**（失败计 FAIL 并使全量非零退出）。`verify_rustweb.sh`
/ verify_ios 分片内对探针名的引用经查均为注释/文本锁提及、
不执行探针，不计入闸；`tests/run_scenarios.sh` 为场景切片
选择器（按名/切片选跑），不构成全量门；CI
（`.github/workflows/moment-rust-web.yml`）只跑 cargo test +
build + verify_rustweb + verify_docs + verify_ios_static，
探针不在 CI 内（workflow 头注同口径）。

- `tests/probe_*.mjs` 总数 **94 支**（24,768 行）。
- **已入闸 68 支**：probe_title_geom, probe_drag_sort,
probe_drag_pickup, probe_drag_handle, probe_bridge_input,
probe_batch3, probe_card_menu, probe_list_cards,
probe_canvas_focus, probe_lift_surface, probe_title_dock,
probe_slash_anchor, probe_root_dim, probe_lightbox_page,
probe_attachment_open, probe_menu_attach,
probe_page_transitions, probe_undo_granularity,
probe_avatar_button, probe_twocol_flow_span, probe_weather,
probe_backup_fresh, probe_delete_undo,
probe_undo_toast_safearea, probe_bottom_slot_stack,
probe_banner_radius, probe_launch_readability,
probe_splash_replica, probe_secondary_text_aa,
probe_storage_mode, probe_recycle_bin, probe_empty_states,
probe_gestures, probe_shortcuts, probe_tap_targets,
probe_a11y, probe_img_reserve, probe_img_firstframe,
probe_swipe_mouse, probe_sw_update, probe_rescue,
probe_b_group, probe_click_dead, probe_load_stock,
probe_diag_ui, probe_state_resilience, probe_music_cover,
probe_music_capsule, probe_pin_guide, probe_idb_split,
probe_icon_unify, probe_itc_fill, probe_svg_blob,
probe_seed_placeholder, probe_demo_backfill_import,
probe_bridge_kill, probe_multiselect, probe_ms_check_left,
probe_occupied_readonly, probe_longpress_feel,
probe_multiselect_selection, probe_card_face_align,
probe_selected_highlight, probe_editor_bg_seam,
probe_tag_derive, probe_inline_paint, probe_run_host,
probe_md_bistate。
- **未入闸 26 支**：probe_block_compat, probe_card_edit_swap,
probe_diag_capsule, probe_diag_decision_coverage,
probe_dualwatch, probe_editor_toprow_safearea,
probe_export_fail_diag, probe_export_sync,
probe_float_safearea, probe_gallery_add_bar, probe_gap_below,
probe_glass_blur, probe_inline_geometry, probe_live_b5_avatar,
probe_live_b5_hashtag, probe_md_todo_toggle,
probe_occupied_mirror_export, probe_pages_settings,
probe_recycle_autopurge, probe_rescue_safearea,
probe_scroll_perf, probe_search_cache,
probe_splash_anim_webkit, probe_splash_frames,
probe_splash_pacing, probe_splash_swupdate。
其中 probe_pages_settings 在 run_scenarios 切片表内（可按
切片选跑），余 25 支仅手动/报告引用。入闸率 68/94 = 72%。
- 入闸名单无悬空引用（68 支文件全在）；run_scenarios 提及
68 支探针名、无悬空。

### 登记旧红清单（逐项核对，状态以 CONTEXT 待办节 + 最近报告为准）

本线未实跑探针全量（全量归 run_all 机位/特征线），下表为
文档账核对、非本线复跑结论；四支涉事探针均在入闸名单内，
即登记红在全量门内恒红、全量 ALL GREEN 当前不可达。

| 登记项 | 状态 | 出处 |
|---|---|---|
| `probe_bridge_input` B-12（长-短-长连按 Up 目标列不变量，落首块 off=0、期望 expectedOff=95） | **维持红**，独立立项未消解；定性为跨段纵向移动口径面（crossBlockArrow 与宿主原生移动分工），与虚拟选区退役无涉 | `CONTEXT.md` 待办节；`impl_web_editor_text_run_s5_20261206.md` §三；`probe_drift_rootfix_20261206.md` §四/§六（连跑 5 次同签名、唯一红） |
| `probe_bridge_input` D-1（查询超 30 字后面板关闭） | **文档账不一致**：CONTEXT 待办节仍记「本轮亦红、维持登记」（S5 轮，2026-12-06）；其后 `probe_drift_rootfix_20261206.md` 记 D-1 三子断言（URL 不弹/超长关/对照弹）补就绪门后连跑 5/5 全绿、定性为探针时序（splash 覆盖层吞首次交互）非产品缺陷。按时间序 D-1 应已消解，但 CONTEXT 未回改——登记账待协调者对账，本线不擅自销账。注意另有同名 D-1（跨段复制段间单 `\n` 裁定、诊断/语言页动画落点），与本项无关 | `CONTEXT.md` 待办节；`impl_web_editor_text_run_s5_20261206.md`；`probe_drift_rootfix_20261206.md` §一/§四 |
| `probe_slash_anchor` 6 红（38 绿 6 红，红集 K5a、K5b×1、K5d×2、K5e×2，跨卡/全选删除族） | **维持红**，与既有登记逐项一致、非近版引入；K5 族根因未定级、待主线另行处置 | `release_0.9.127.md` §三；`fix_md_parity_p3_20261207.md` 验证表；`probe_drift_rootfix_20261206.md` §六（补门版 4 跑恒 6 红）；CONTEXT 记为「K5」 |
| `probe_batch3` 占位盒（C-14 图文卡占位盒；同跑另有 D-17 宽屏内缩） | **维持红**：补门版 3/3 恒 2 红（D-17 + C-14 占位盒），原版 4 红，补门消去 C-11/C-14 选中态两件时序红；余 2 红为既有红、与补门无关 | `CONTEXT.md` 待办节；`probe_drift_rootfix_20261206.md` §六 |
| `probe_b_group` B-7（栏锚族，9 红） | **维持红**：补门版与原版同 9 红、签名逐字同。注意与保存链 B-7（单篇增量保存，`fix_b7_b1_save_chain_20261203.md`，已根治）同名异项，勿混账 | `CONTEXT.md` 待办节；`probe_drift_rootfix_20261206.md` §六；`deploy_web_scrolltrace_20261205.md`（B-7 拖序断言） |

## 五、编辑页关键路径耗时

量法：主检出 dist（生产戳 `a878793d7b`）以仓内
`tools/serve_headers.py` 本地静态服务（COOP/COEP 头同生产），
headless Chromium 1255、viewport 393×852、每轮全新 browser
context（冷启、种子数据），连跑 5 轮取中位数；量测脚本为
本线临时脚本（未入仓），判据如下。机器同期有并行线负载
（load 1.8–5.0），绝对值只作同口径前后对比基线。

| 路径 | 判据 | 5 轮读数 (ms) | 中位数 |
|---|---|---|---:|
| 冷启→列表首现 | goto commit → `.list-item/.img-card` 首现 | 4583 / 3724 / 3736 / 3408 / 4102 | **3,736** |
| 冷启→splash 退场 | goto commit → `#mn-splash` 不在 DOM | 9182 / 7906 / 7728 / 5723 / 7403 | **7,728** |
| 开篇 | 点首个非新建卡 → 首个 `[data-bid]` 出现 | 1021 / 1110 / 994 / 574 / 806 | **994** |
| 输入 | 点首块后 `keyboard.type` 10 字 → 标记串入 DOM | 385 / 210 / 473 / 595 / 438（5/5 落字成功） | **438** |

口径注：输入项含 Playwright 逐键派发开销，非纯产品输入延迟；
splash 退场含开屏最短展示/退场动画与轮询粒度，不等于可交互
时刻（列表首现更接近）。既有量法对照：`probe_scroll_perf`
（未入闸）有导入/reload 落定、搜索、开篇（点图卡→首块）
同族判据，2026-12-03 tree 实跑开篇 49/74/65 ms、reload 落定
827–838 ms（该探针头注），与本表差一个量级——夹具（导入
13–1000 篇 vs 种子数据）、机位负载、判据细节均不同，两数
不可直接互比；Phase 2 性能对比须固定一支量法复测。

保存路径未测：无现成量法。缺的是「键入落定 → 落盘完成」
的可观测判据——建议量法：探针内键入标记后轮询 IDB/SQLite
读回（`probe_bridge_input` 已有 readDoc 直读 IDB 先例）至
标记出现计时，或读 Diag `save_memo` 记行时戳与键入时戳
作差；双写观察期须分记 SQLite 主写与 IDB 镜像两路完成点。
iOS 侧四项均未测（无设备，见第六节）。

## 六、未测项与原因

- 探针全量红绿账未实跑：94 支全量需构建 dist + 浏览器长跑，
与特征探针线文件面/机位重叠，本线以文档账核对登记红
（第四节）；全量实跑建议归 Phase 0 收口批在独占时段跑
`tests/run_all_tests.sh` 并逐支记账。
- verify_ios 全量（含 ipa 产物组、swiftc 实跑组）未跑：
本机无 ipa 本体，出包与产物门归 tree 机位（最近记载
255 组 ALL PASS，见第三节）。
- iOS 真机路径（冷启/开篇/输入/保存、below-mid 点按体感）
未测：本机无 iOS 设备，归用户装机终判。
- ipa 体积为文档记载值、非本线实测（本机无包体）。
- 门禁时长为并行线负载下墙钟，非独占读数；重构前后对比
须同口径复测（同机、同负载条件或注明）。

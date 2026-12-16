# Web SCROLLTRACE 埋点部署报告（2026-12-05，部署完成）

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-06（2026-12-06 文档精简批自 deploy 分支/历史提交回收）

部署对象：SCROLLTRACE 埋点批——APP SCROLLTRACE 采样行 + PROBE_JS thm/erb + verify §78 锁 + probe_editor_bg_seam ②b 段，零背景代码。终尖 **6440ff86**（pg= 修法 + §78 补锁），生产戳 **e821261e32**（前戳 db306b5cd9），deployment **d9a7aae2.canopies-moment.pages.dev**（production）。

沿革：首轮（d3b446f2）全量判读出一件本批引入红（②b 字段检查，见 §3）停在部署前；修法笔 6440ff86 落码后，用户于 2026-12-05 14:36 明示放行在 tree 上对该尖构建、测试与部署，本轮续跑全程收口。

## 1. 分支与构建账

- 三分支同尖 **6440ff86** 已推送、ls-remote 对账一致：`feat/web-scrolltrace-diag-20261205`、`deploy/web-scrolltrace-20261205`、`feat/web-splash-rust-page`（生产分支）。
- tree 克隆 /data/home/work/Moment-scrolltrace 增量构建（build.sh，MOMENT_SQLITE 默认旗标恒开）：dist ready，主 wasm **4,193,073 B**（d3b446f2 构建 4,193,056，+17 = pg= 前缀本体）；预算 4,399,104、余量 206,031 B。
- 新戳 **e821261e32**：主 wasm md5 e821261e32b2d2b8ab3d7f5d2a6c9356，sw.js VERSION 同值（构建内对账）。

## 2. 验证账（tree，6440ff86）

- `cargo test -p moment-web`：**150 过 / 0 败**。
- verify_rustweb：**ALL PASS**，§78 ✓（含本批补锁的 `pg=` 拼接形态正/负对照）。
- 工作区 `cargo test` 全量枚举（为主线判读另跑）：各测试二进制全过，唯 moment-storage lib **29 过 / 1 败**——`avatar_tests::bomb_package_imports_via_staging`，panic 原文 `Backup(Io(Os { code: 28, kind: StorageFull, message: "No space left on device" }))`。该测展开 6×192MiB 附件（≥1GiB 落盘），tree /data 长期 93–100% 满载，无其展开余量；与 119 冒烟、首轮 scrolltrace 同测同判，**磁盘环境因 proven、本批未触 storage**。
- run_all 一次（82 段）：详见 §3 判读。

## 3. run_all 判读（引入红 0；②b 实质 PASS）

首趟 run_all 的 cargo 段后段与 build web 段先后被磁盘打断（/data 一度 0 字节可用：本线 target/debug 涨至 1.7G + /data/tmp 历年探针残留 1.24G 叠加）；处置后续跑第二趟，判读分三层：

- **真实跑出的 FAIL 24 件**（smoke-rustweb-export、probe_bridge_input、probe_batch3、probe_card_menu、probe_list_cards、probe_slash_anchor、probe_root_dim、probe_lightbox_page、probe_menu_attach、probe_page_transitions、probe_undo_granularity、probe_weather、probe_backup_fresh、probe_delete_undo、probe_undo_toast_safearea、probe_launch_readability、probe_splash_replica、probe_empty_states、probe_shortcuts、probe_tap_targets、probe_a11y、probe_img_reserve、probe_img_firstframe、probe_sw_update、probe_rescue）——与批六基线红集同因族（探针存量/期望债/时序伪影/todoGeo 量测缺口）。
- **ENOSPC 假红 24 件**：probe_b_group 起至 probe_tag_derive 的整段探针在 /data 归零后以 `ENOSPC mkdtemp /data/tmp/...` 崩溃、根本未执行。逐件以同一 dist 单独复跑（服务在位、逐件清临时目录）定界：**PASS 13**（probe_load_stock、probe_state_resilience、probe_music_capsule、probe_demo_backfill_import、probe_bridge_kill、probe_multiselect、probe_ms_check_left、probe_occupied_readonly、probe_longpress_feel、probe_multiselect_selection、probe_card_face_align、probe_selected_highlight、probe_tag_derive）；**真实 FAIL 9**（probe_b_group 的 B-7 拖序断言、probe_click_dead 的 tap 时序、probe_diag_ui 的日期相对归档胶囊期望、probe_music_cover 的 TimeoutError、probe_pin_guide 的种子预置状态、probe_idb_split、probe_icon_unify、probe_itc_fill、probe_svg_blob）——签名均与本批改动（diag.rs 一行字符串拼接 + verify 锁）无机制关联，归基线同因族。
- **probe_editor_bg_seam**：复跑全检 ✓、结尾 **PROBE PASS**——其中 **②b「SCROLLTRACE 字段齐」✓，采样行实读 `APP SCROLLTRACE t=18339 pg=edit sy=300 vvh=765 vvot=87 ov=0 ih=765 det=3971 doc=3971`**，pg= 修法在线下 dist 即实证。run_all 具名 FAIL 仅因该探针判词为 "PROBE PASS" 而门禁 grep "ALL PASS"（判词伪影，批六已登记的探针债 ③、归批七清）。
- 合计具名 FAIL 与首轮同数（33 基线 + bg_seam 判词面），唯一实质变化 = ②b 由真红转全绿。**引入产品红 0，判可部署。**

首轮 ②b 真红存档（d3b446f2）：采样行页面签名为裸词 `edit`、缺 `pg=` 前缀，探针字段正则不合；双侧源码对读定因 = diag.rs SCROLLTRACE_JS 返回串是唯一偏离点（规格与 Rust 侧注释均要求 `pg=` 字段），§78 旧锁只锁发射点与字段名出现、未锁拼接形态，为锁面盲区——6440ff86 一并补锁。

## 4. 部署账

- 部署产物 = tree 全量验过的同一 dist：tgz 分片拉回本机、md5 双侧逐值一致（**ae3bb09ee7d73aba09c62e95860c4cda**，2,681,000 B）；归档 **e821261e32** 在案（本工作区 releases/，28 文件、7,075,155 B，wasm md5 与 sw VERSION 双值同上）。
- staging 注入线上 `__APP_CONFIG__` 块（**127 B**、与批四/批五/批六账逐值同长、同锚点 MN-APP-CONFIG:INJECT；注入后恰一处 __APP_CONFIG__、块紧贴锚点前与现行线上同形）后以仓内单源 deploy_api.py（md5 4e941258，自 main 提取、blake3 临时 venv）直传 canopies-moment production：deployment **d9a7aae2.canopies-moment.pages.dev**（28 文件、7,075,283 B；8 增量上传 / 20 已在位）；staging 用后销毁。
- 对账：verify_live 主域 canopies-moment.pages.dev **LIVE == ARCHIVE**（sw VERSION 'e821261e32' 与 wasm md5 e821261e32b2…双逐值）。

## 5. 线上复验（终戳 e821261e32，生产字节镜像）

生产 28 文件全量镜像回 tree（逐文件 md5 与 staging 对账：仅 index.html 两处因 Pages 对 /index.html 的 301 空体须改走根路径取回，取回后与 staging 逐值同），以该镜像为 distDir 跑 probe_editor_bg_seam：

| 项 | 证据 | 结论 |
|---|---|---|
| PROBE_JS thm/erb 在位 | Diag ROOTSET 行实读 `… sat=0px det=852 doc=852 thm=#DAE3F0 erb=852` | ✓ 在线生效 |
| SCROLLTRACE 采样 + pg= 字段 | 采样行 n=9 在位；`✓ SCROLLTRACE 字段齐 … pg=edit …` | ✓ 在线生效 |
| 探针全检 | 全项 ✓、PROBE PASS（短篇/长篇背景均匀、三面底色同值、背景层抵文档底） | ✓ |

动态接缝终判（H-A1/H-A2 分流）仍归用户真机：部署后用户在问题篇底部过滚 → 导出 Diag → pg=edit 段 ov=1 行与静止行逐字段对照（本批为埋点上线、非接缝修法）。

## 6. 环境与清理账

- tree /data 全程 93–100% 满载，为本线流程两度构成实阻（见 §3）。清理只动本线自产：本线克隆 target/test-storage-bomb 残留、本线 target/debug/incremental 与 host release、本线 run_all 当趟在 /data/tmp 新生探针目录、本线 target/debug 本体（1.7G，cargo 验证全段完成后于部署前清出——构建缓存可再生、dist 已定版）。未动 Moment-108、Moment-webrun-s2、主克隆、工具链面；/data/tmp 历年他线残留 1.24G 未清（非本线自产，仅登记：其与各线 target 叠加已使 /data 无 ≥1GiB 连续余量，storage 炸弹测与探针 mkdtemp 均受其累，建议主线统一处置）。
- 本机：deploy_api.py 自仓内 main 单源提取使用（md5 与批六账一致）；blake3 临时 venv；staging 与 tgz 临时件用后销毁。

## 7. 数据四维交代

- 实时性：部署字节即全量验过字节（tgz md5 链 tree → 本机逐值一致），verify_live 主域双值对账即时收敛；线上复验以生产镜像字节实跑探针即时实证。
- 准确性：戳由 wasm md5 派生、归档与线上逐值同；②b 判读以采样行原文（pg=edit）为据、非判词推断；ENOSPC 假红逐件以 .out 签名（mkdtemp ENOSPC）定界后才复跑，未把崩溃当产品红、亦未把复跑 PASS 冒充 run_all 原判。
- 完整性：埋点批全量入版（SCROLLTRACE 发射/字段/节流封顶 + thm/erb + §78 锁 + ②b 段）；部署 28 文件与归档逐值同；run_all 异常全数有归属（环境因 2 类：storage DiskFull、探针 ENOSPC 崩溃段；判词伪影 1 件；基线红 33 件同因族），引入产品红 0。
- 可靠性：引入红须 0 为纲——首轮因 ②b 真红停部署、修法 + 补锁后重走全程；第二趟磁盘打断后以逐件复跑 + 签名对账定界，未带病直传；生产分支指针与部署同尖（6440ff86）。

## 8. 留账

1. **/data 余量结构性不足**：历年探针 /data/tmp 残留 1.24G + 多克隆 target 并存，/data 无 ≥1GiB 余量——storage 炸弹测（展开 ≥1GiB）在此机位恒红、探针段恒有 ENOSPC 崩溃风险；建议统一清 /data/tmp 残留或扩容（本线未越界代清）。
2. **probe_editor_bg_seam 判词伪影**（PROBE PASS vs 门禁 grep ALL PASS）与 todoGeo 量测缺口、probe_shortcuts 期望债：三笔探针债沿批六登记归 Web 重构线/批七清，本批未顺带（②b 本体已绿）。
3. **接缝终判待用户真机一滚**：SCROLLTRACE 已上线，用户下次过滚导出 Diag 后即可按 pg=edit 段 ov=1 行定 H-A1/H-A2，修法另线。

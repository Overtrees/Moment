# 波次 2 线 B：探针/门禁分级 W3/I3 双端同规（2026-12-07）

> 状态：证据层历史记录（波次 2 线 B 报告）· 适用端 双端 · 最近核对 2026-12-07
> 结论状态：现行

基线 feat/editor-state-overhaul @ 2ae03bd（横幅优先笔 fbdde5d 已单笔
提交，probe_ephemeral_banner 注释精简随该笔入账）。依据退役审计
探针/门禁章节逐条执行。卡块机制冻结未触碰。未提交、未部署推送。

## 1. 分级清单（双端共用）

- 落点 `tests/l1_manifest.json`（118 行）：104 支逐支打标
  level（L1 41 / L2 17 / L3 46）+ tier（deploy 25 / nightly 65 /
  baseline 5 / ondemand 9）+ live 标记 + ios_slice 切片名。
  L3 为 46 而非审计 58：退役 8 + 合并 8 后总数 119→104，L1/L2
  与审计精确对齐。
- 消费方：`tests/run_all_tests.sh` 读清单执行（四档可分别调用：
  默认 nightly 全量 / `--deploy` / `--baseline` / `--ondemand` /
  `--live` / `--list <tier>` 供 verify_live 消费）；verify_rustweb
  §85 登记普查锁清单↔文件集合恒等、四档互斥覆盖、deploy 全 L1。
- 部署必跑 L1 子集 25 支（审计约 24 支 + probe_md_blur_commit，
  双态提交链 L1）：冒烟 w2/w3/blocks/highlight/editor2/gaps +
  md_bistate/md_blur_commit/char_p0/bridge_input/canvas_focus/
  run_host/slash_anchor/undo_granularity/drag_sort/card_menu/
  b_group/seed_placeholder + 数据面 idb_split/storage_mode/
  state_resilience/load_stock/bridge_kill/delete_undo/recycle_bin。

## 2. 入闸纠倒挂（未入闸 32 支逐支处置）

- 直接入闸 8：gap_below、md_todo_toggle、block_compat、
  export_sync、gallery_add_bar、recycle_autopurge（补 ALL PASS
  契约）、search_cache（补 ALL PASS 契约）、export_fail_diag。
- 条件入闸 5 → baseline 特征基线档：char 四支 +
  occupied_mirror_export（红清零/转基线后升 nightly）。
- 保留按需 9 → ondemand 档：boot_probe、diag_decision_coverage、
  inline_geometry、scroll_perf、splash_anim_webkit、
  splash_swupdate、safearea（合并后）、char_card_guard、dualwatch。
- 退役 8 支 1,204 行删净：svg_blob、diag_capsule、glass_blur、
  splash_pacing、card_edit_swap、pages_settings、live_b5_avatar、
  live_b5_hashtag。run_all/run_scenarios/verify 注释引用连带清零；
  §54 Diag 普查对退役名跳过检测路径、合并名重定向（清单本体
  diag_coverage.manifest 待 Diag 线改指，见 §7）。
- 合并 8 支（断言零删、整段包 async 函数顺序执行、退出码聚合）：
  drag_handle→drag_pickup、banner_radius→smoke-rustweb-visual、
  ms_check_left+selected_highlight→multiselect、
  splash_frames→splash_replica、safearea 三支→probe_safearea。
  §69③ 静态锁同步改指 seg_selected_highlight。

## 3. 门禁合并删减

- 撞号修复：[218]×4 保回收组、余重编 [259] 列表多选/[260] 搜索
  索引/[261] 跨栏拖拽；[220]×2 第二组→[262]；[239]×2 第二组→
  [263]。抽取器 TREE 集同步（259-261 含 swiftc 实跑仍归 TREE），
  组号唯一性元门入抽取器（撞号即抽取失败，负对照实证）。
- 死件删净：verify_ios 合读已删 XDrag 文件行、XSEL/XSELB 死变量、
  退役存根组 [50][51][183][246][247]、中段 ALL PASS 检查点 27 行
  （early-exit 掩盖后段红）、verify_rustweb §16 存根节。
- PD73 棘轮罩满：旧口径只数 [73] 前 41%（CNT 388/PRES 1405），
  新口径数全门仅排除 [73] 本段，帽按全门实测重设 CNT 905 /
  PRES 2392，纪律不变只许下调。负对照：加一条弱断言 PRES 2393
  超帽判红实证。
- i18n 深检 CI 单跑：MOMENT_I18N_DEEP_DONE=1 时 verify_rustweb §7
  与 verify_ios [9] 跳过重复执行；CI verify_rustweb 步成功后经
  GITHUB_ENV 传递，ios_static [9] 不再重跑。本地默认仍跑。
  实测深检约 7.1s（本机），CI 省一遍。
- 登记元断言收口：9 处 grep run_all 改指 l1_manifest.json +
  §85 一节集合恒等普查（覆盖反增：全 104 支）。
- 假 live 处置：自服务探针 21 支在清单标 live=false，run_all
  --live 显式 SKIP-LIVE 并汇总未打线上名单，不再假报 PASS。
- 共享 harness：tests/lib/launch.mjs（exe 单源 + CHROME_EXE/CHROME
  env + MOMENT_PROXY/MOMENT_CDP），97 处硬编码 exe 清零。
- 注释沿革压缩：门禁面删 5,382 行、探针面删 1,789 行（保每块
  前 4 行 + 判据/负对照/裁定/报告指针行，历史归报告）。

## 4. 线 A 界外连带（门禁面收口）

- HT224-2/TH227-3 改判指规格消费面：执行层经 SlashCmds.spec(act)
  派生 sourcePrefix/seedKey，旧字面量腿退役；verify_ios_select
  3/6/224/227 全绿实证。
- FFI 契约 35→33：verify_ios [3] 导出名清单删 renderMathml，
  [6] checksum 文案改 33 项（bindings 实测 33、renderMathml 零残留）。
- manifest 启动色入锁：verify_rustweb §86 锁 background/theme
  == splash.rs SPLASH_COLOR_LIGHT #1462C4；负对照旧色 #4DA6E8
  必红（值比对实证）。

## 5. 删减行数账（git diff 实测）

| 面 | 新增 | 删除 | 净 |
|---|---:|---:|---:|
| 门禁（verify_rustweb/docs、verify_ios+d、抽取器、CI） | 180 | 5,480 | −5,300 |
| 探针（tests/，含清单/harness/safearea 新文件 604 行） | 1,638 | 4,328 | −2,690 |
| 合计 | | | −7,990 |

审计目标门禁面 8,200–10,900 未达（门禁单项 −5,300）：差额为
计数钉→集合普查（=199 钉实为构建遍次计数、非文件基数，集合恒等
改判须先定遍次口径，未盲改）、PD73 弱断言行为化升级、L3 逐值锁
→令牌普查三项——均需逐条覆盖证据与产品面配合，排后续波次。
探针合并净省小（断言零删优先于行数），主要收益在档位运行时。

## 6. 验证结果

- verify_rustweb 全绿（10.9s，含 §85/§86）；MOMENT_I18N_DEEP_DONE=1
  跳过版全绿（3.8s）。基线 11.5s（并行负载下曾 17–32s，时长
  对比以同负载为准：注释删减不改执行面，i18n 单跑省约 7s/CI）。
- verify_docs：本线面绿；终跑 1 红为线 A 报告
  refactor_wave2_retirement_20261207.md 状态标注缺失（界外）。
- verify_ios_static：基线 44.3s 全绿；终跑红项归属线 A 产品面
  （renderMathml/种子走键/粗体/SZ216 体量/HT245 等在途改动），
  本线两红（SP203-2/DB208-7 登记指 run_all）已改指清单；
  HT224-2/TH227-3/FFI/manifest 三件定向 select 全绿。
  PD73 全门 CNT 905/PRES 2392 恰帽绿。
- 探针红绿（dist 复用，中途他线重建 dist 戳 62e7→38c2 且一度
  PAGEERROR，红项按归属注）：bistate 26/0、p0 12/0、
  transitions 27/0 与基线一致；blur_commit 首跑 32/0 超时
  （负载）、slash 首跑 26 绿后超时（基线 40/1），重跑期 dist
  在途损坏未得完整数——收口合流后须复跑定账。
  合并支：multiselect 75/0、smoke-visual 24/0、drag_handle 段
  ALL PASS（drag_pickup 本体 3 红为跟指/Diag 面、归产品在途）、
  splash_replica 9 红归 Diag 在途。
  新入闸：gap_below 6/0、md_todo_toggle 3/0、export_sync 32/0、
  gallery_add_bar 24/0、search_cache 5/0、ephemeral_banner 29/0；
  block_compat 4 红（callout/code 转换面，归斜杠规格产品在途）、
  export_fail_diag 7 红（Diag 记行面，归线 C 在途）、
  recycle_autopurge 本机缺 webkit 运行时（与既有 webkit 入闸支
  同规，tree 面跑）。

## 7. 界外连带清单（交协调者）

- TESTING.md：探针表/退役合并名单/--live 口径同步（25 支不在表、
  专用探针旧名单）。
- WORKFLOW/DEVELOPMENT/CONTEXT/DOCS：L1/L2/L3 分级与四档执行、
  组号重编 259-263 与存根组删除、FFI 33 项、manifest 启动色。
- rust/apps/web/diag_coverage.manifest：settings 检测路径
  probe_pages_settings 已退役，改指现行探针（§54 现跳过）。
- 线 A 报告状态标注补齐后 verify_docs 转绿。
- 合流后复跑：blur_commit/slash 完整红绿、deploy 档 25 支全量、
  verify_ios_static 全绿定账。

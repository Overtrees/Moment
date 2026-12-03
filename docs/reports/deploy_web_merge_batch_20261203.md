# Web 合流部署批终局（deploy_web_merge_batch_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

状态：已部署（2026-12-03，生产戳 8f9f50dc0b）。

八线合流（线B 搜索 LRU、线D 双写计数、B-2 附件覆盖、B-4 renormalize 隔离、B-7+B-1 保存链单篇化、线F 备份流式写、P-05 合并导入 Web 面、P-07 设置收纳 Web 面）+ B-5/B-8 生产血统并入，合并跑一次全量后部署。本批为用户 2026-12-03「全量验证合批跑一次」新口径的首个执行批。

## 1. 合流与血统

- 合流分支 `deploy/web-merge-batch-20261203`，基点生产分支 `feat/web-splash-rust-page` @ b755e536；8/8 分支合入后生产分支尖端笔（文档 3e3e26ea）亦并入。
- **B-5/B-8 血统核查（部署前专项，结论 proven）**：线上 B-5/B-8 走独立生产血统 `fix/b5-b8-prod` @ 4add0ddf（部署戳 5b6acd4450）。核查：`git merge-base --is-ancestor 4add0ddf HEAD` = 真（合并笔 22b8ecb7），远端尖与点名值逐字一致；占用页镜像导出、开屏 boot_ready 修复、B-8 去克隆全量在树。旁证：probe_occupied_mirror_export 在本批 run_all 中 PASS。主线孪生尖 21f4243c 非祖先——同修复的平行落码、未上线，以 prod 血统为准。
- 语义冲突改判三处（ba7275ba）：① P-05 apply_merge_import 落盘按 B-8 引用化签名直传 `&att_map`；② B-5 export_idb_mirror 改走 `attachment_ids()` + `get_attachment()` 逐份探取（线F 已退役 get_all_attachments），组包改走线F 流式写面 `build_export_zip`；③ verify 节号：B-5/B-8 自带 §59 与线D §59、B-7/B-1 §60 撞号，顺延 **§61**（头注记沿革、判据一字未动）。只读打开线在其血统上用的 §60 与本批 B-7/B-1 §60 撞号，按主线指示留下一批合流对账（只读线落码后须改判 §61 的 open_readonly 锚）。
- §8 wasm 预算合并终定 4,753,689（7a270841）：合并实测 4,751,261 B，较合流批单线实测 +34,427 B 与 B-5/B-8 单线归因 +34,577 B 同量级互证，8 KiB 粒度续加。

## 2. 前线 phase2 结果作废定因（proven）

前线 phase2b 的浏览器段结果整体作废：run_all 自带 serve_headers.py 绑 8096 失败（端口被他线 msleft 的旧生产 dist 服务占用），全部套件实际打在旧生产 dist（4e93b89eea）上。两套红冒烟（settings / i18n）由此全解释——旧生产无「高级」行、语言行是 `.list-item` 非 `.set-row`。处置：杀停 phase2b 进程组，改走空闲端口 8197 对合流 dist 重跑完整 run_all（cargo test + build + verify + 72 套件）。

## 3. 测试随迁（产品零改动）

结构变更后探针同步复审共四批，均以产品定案形态为准：

1. smoke-rustweb-i18n：语言行选择器 `.set-row` → `.list-item`（P-07 后形态，生产基点与合流树同形）。
2. smoke-rustweb-settings：iCloud 说明断言 `.backup-note` → `.backup-note:not(.warn)`（避 P-04 警示行首匹配）。
3. **P-05 导入双钮弹窗**：导入确认由单钮变「合并导入（主）/替换导入（副）」——46 文件 57 处导入确认步统一改点「替换导入」副钮，保旧替换语义基线；导出确认 primary 与 a11y 焦点环测点经逐处核对未动。
4. **B-7 保存面改名**：probe_bridge_kill 判据 cmd/成功行 save_sync → save_memo；probe_idb_split 增量行 `IDB save ok` → `IDB save_memo ok`。随迁后 bridge_kill 全绿、idb_split §① 全绿（见 §5）。

## 4. 全量判读（72 套件，引入红 = 0）

- 静态/构建面：cargo check 零 error、cargo test 全量绿、build.sh EXIT=0、verify_rustweb **ALL PASS**（§55–§61 全绿）。
- 浏览器面初判 37 PASS / 35 FAIL，逐套定性如下（合计 72）：
  - 单跑翻绿 9：card_menu、undo_toast_safearea、img_firstframe、itc_fill、svg_blob（批量跑时序伪影）+ storage_mode、recycle_bin、load_stock、state_resilience（tree 的 Playwright WebKit 被此前清理误删——已重装 WebKit 27.2 v2388 解决）。
  - 探针随迁后绿 1：probe_bridge_kill。
  - A/B 证既存 23：以迁移前原版测试文件打生产 dist（4e93b89eea）同红——a11y、backup_fresh、batch3、bridge_input、click_dead、delete_undo、diag_ui、empty_states、icon_unify、img_reserve、launch_readability、lightbox_page、list_cards、menu_attach、music_cover、page_transitions、pin_guide、root_dim、slash_anchor、splash_replica、tap_targets、undo_granularity、weather。形态与线2 报告 §五登记的非相交红同族（B-12 字体度量、W-4 宽屏几何、超时形态等），归各归属线后续处置，不属本批账。
  - sw_update：merged dist 42/43 项过；唯一红「D 应用未挂载」以原版探针打生产 dist 同红（既存）；批量跑时其自带端口 8137 与 msleft 服务相撞，单跑已以平移端口完成判读。
  - idb_split：§①（B-7 增量 persist）②③(big) 全过；§③ huge 档杀页后接管页在 WebKit 下占用层拦截后续点击（3/3 复现于用例间转换点）——Chromium 同场景聚焦复现接管即时完成（占用层不挂、3.3s 列表就绪），定性 inferred：WebKit 占用释放时延/探针用例间等待不足，完整性断言（杀页后无混合态）凡跑到皆过。登记残留，归存储线后续（见 §7）。

## 5. 部署账

- 生产分支快进：`feat/web-splash-rust-page` 3e3e26ea → **81bf1475**（ls-remote 对账一致）。
- 归档：戳 **8f9f50dc0b**（releases/8f9f50dc0b，7,856,256 B，wasm md5 8f9f50dc0b84d1376b3fc12200516d53）。部署产物 = tree 验证过的同一 dist（本机另构建一份因工具链口径不同 wasm 差 31 KB，未采用）。
- 部署：staging 注入线上 `__APP_CONFIG__` 块（127 B、同锚点 MN-APP-CONFIG:INJECT）后以仓内单源 scripts/deploy_api.py 直传 canopies-moment production（28 文件、16 增量上传）；staging 用后销毁。
- 对账：verify_live 双域（mynote-rustweb.pages.dev、canopies-moment.pages.dev）均 **LIVE == ARCHIVE**。

## 6. 线上复验（七项，全数收官）

| 项 | 证据 | 结论 |
|---|---|---|
| LRU | probe_search_cache 直打生产域 exit=0 | ✓ |
| dualwatch 计数 | 见下注 | ✓（机制 proven） |
| B-2 缺包拒导入 | probe_attach_reconcile 对部署字节 ALL PASS（12 项，含「校验段即拒、无确认弹窗」） | ✓ |
| B-4 坏行夹具 | probe_state_resilience 直打生产域 exit=0 | ✓ |
| B-7 单篇保存 | probe_idb_split §① 线上全过（save_memo ok bytes=20196 full=false、40.0× 量级差） | ✓ |
| P-05 合并导入口 | 聚焦探针直打生产域：双钮弹窗、合并 toast、Diag `IMPORT merge ok added=2 atts_added=17` | ✓ |
| 线F 流式备份导出 | smoke-rustweb-export 直打生产域 exit=0（设置页端到端导出） | ✓ |

dualwatch 注：probe_dualwatch 的无触碰多启模型在本机合流 dist 与生产旧构建（8096）上行为一致（无编辑的冷启恒走种子路、不落盘、计数不启）——探针模型与应用「首个变更才落盘」的既有口径不合，非本批引入。机制本体以编辑后流程在生产域实证：键入落盘后两次冷启 Diag `reconcile ok` + `dualwatch total=1 equal=1` → `total=2 equal=2`、epoch=1、落盘与 Diag 逐值一致。**观察期计数自本部署起算**（出口口径：部署日起 ≥14 天且 ≥30 次冷启对账全等）。

## 7. 残留与移交

- idb_split §③ huge 档 WebKit 占用时延（§4）：归存储线，建议以 WebKit 口径单独立项复现（接管等待预算/占用释放记行）。
- dualwatch 探针模型：建议线D 后续把探针首启改为「种子 + 一次编辑落盘」再计多启，与应用落盘口径对齐。
- 23 套 A/B 既存红：归各归属线（清单见 §4），与线2 报告 §五登记合并看。
- tree 环境两笔：Playwright WebKit 已重装（后续线勿再误删，清理面禁入浏览器缓存与工具链/SDK——本批期间 /data 两度告急，清理账：已收口线 target 共约 4.6 GB + 本批自身 target 3.9 GB，逐项核无在跑引用后清，/data 回到 4.2 GB 空闲）；probe_sw_update 自带端口 8137 与他线服务相撞属共享机常态，单跑平移端口即可。
- 本机另构建 dist（moment-web.8ca189e0bb）未采用、已弃；tree 上 wmb 工作区 dist 与归档字节一致，保留备查。

## 8. 数据四维（合流批总账）

- 实时性：B-7 单篇增量保存（键入即单篇落盘，bench 全量 sync 81.58ms → 单篇 delta 0.70ms）；对账/计数冷启事件驱动落账（§6 dualwatch 实证）。
- 准确性：verify §55–§61 静态锚 + 桥/探针运行时双面；部署产物与验证产物字节一致（归档 md5 对账、双域 LIVE == ARCHIVE）。
- 完整性：B-2 覆盖门拒缺包、B-4 坏行隔离不串、P-05 合并导入计划对账后落盘；合流零丢线（8/8 + B-5 血统全含）。
- 可靠性：B-3 桥杀恢复四步（bridge_kill 随迁后全绿）；B-5 占用镜像出口在树；全量红名单逐套定性、引入红为 0 才部署。

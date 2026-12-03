# Web 合流部署批二轮终局（deploy_web_merge_batch2_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

状态：已部署（2026-12-03，生产戳 e54f17480d）。

本批为用户 18:33 真机截图催办而开：生产多选仍是旧右上圈样式——勾选框左置改位（16:09 改判）只落码未上线。本批合流两条已收口线：多选勾选框左置改位 Web 面 + B-5 续项占用态只读打开，按「验证合并跑」口径在合流树上一次全量后部署。

## 1. 合流与对账

- 合流分支 `deploy/web-merge-batch2-20261203`，基点生产分支 `feat/web-splash-rust-page` 尖 f018945f（一轮合流批部署后状态，戳 8f9f50dc0b）。
- multiselect Web 面 5 笔：产品 cfcdccf3（勾选框回收页形态移卡左外、wrapper padding-left 32 让位、旧右上圈退役）+ d349c6ec（宽屏方卡 height:100%），probe_ms_check_left 三笔（9976b761/a060a1b3/b9a8d88c）。原生面未动（归 0.9.107 批）。
- readonly 增量 6 笔（基点血统 fix/b5-b8-prod 已在一轮批核查为合流树祖先，本批只取 4add0ddf 之上增量）：feat 0b299f09、探针入列 7c447def、§54 清单 95b335c1、探针量法 31262b44/c195b42b、报告 26cf8469。另补合勾选框改位报告笔 7789b83c（仅报告文件；其 DOCS.md 误带入已撤——生产分支无 DOCS.md，索引归 main 合流时重生）。
- 冲突三处：① run_all 探针列取并集（+probe_ms_check_left、+probe_occupied_readonly）；② persist.rs 门面闸改挂——readonly 的闸原挂 save_backup_delta，生产树已经 B-7 换代 save_memo_delta，闸改挂继任入口、旧名不复活（保生产 §60 零残留）；③ diag_coverage.manifest persist-dual 行按 readonly 改判更新（write_blocked 记名 + 只读三决策入册），一轮批 dualwatch 行保留。
- **§ 对账**：readonly 节 §60 → **§62**（与生产 §60 B-7/B-1 撞号；判据不变、头注记沿革；节内 §59 引用同步为生产现行 §61）；闸计数合流改判 **9→10 入册**（B-7 新增 sqlite::save_memo_delta 纵深闸 +1、门面 delta 闸由 save_memo_delta 继任，写面覆盖口径不变）。§61 的 open_readonly 零接线锚经核仍成立（守 storage 层只读开库 API，与只读打开的镜像面不相干），未动。MS 相关 verify 面：Web 侧无 MS 节（MS218 属原生 verify_ios，归 0.9.107 批），勾选框 Web 形态由 probe_ms_check_left 几何断言锁。
- **§8 wasm 预算**：合并构建实测 4,765,424 B，较一轮批实测 4,751,261 B 增 14,163 B，与只读打开线单线归因 +14,096 B 同量级互证（勾选框改位为 CSS/结构微调）；按 8 KiB 粒度续加 16,384 → **4,770,073**（ed063b63）。DIST 预算未触顶不动。

## 2. 首跑作废定因（环境，proven）

首轮 run_all 浏览器段整体作废：新建 wmb2 工作树无 node_modules（playwright-core 缺失，全部浏览器套件同签名失败）；静态段唯一红为 §8 预算（即 §1 的归因续更项）。修复（node_modules 接一轮批工作区同一份、预算续更落码）后重跑完整 run_all，首跑判读不入账。

## 3. 全量判读（74 套件，引入红 = 0）

- 静态/构建面：cargo test 全量绿、build.sh EXIT=0、verify_rustweb **ALL PASS**（§55–§62 全绿，含 §62 只读打开、§60 零残留、§61）。
- 冒烟 15/15 PASS；探针 44 PASS（批量）+ 2 本批新探针随迁后单跑 PASS（见下）。
- 批量 28 红逐项定性：
  - **A/B 既存 21**（一轮批以原版测试打生产 dist 同红名单内）：a11y、batch3、bridge_input、click_dead、diag_ui、empty_states、icon_unify、img_reserve、launch_readability、lightbox_page、list_cards、menu_attach、music_cover、page_transitions、pin_guide、root_dim、slash_anchor、splash_replica、tap_targets、undo_granularity、weather。归各归属线，与一轮批 §7 移交同账。
  - **sw_update 1**：一轮批既存（生产同红项），同判。
  - **判读口径既存 3**：img_firstframe（单跑 6 passed / 0 failed）、itc_fill（单跑 pass=73 / fail=0）、svg_blob（实验探针、无断言、输出为预期实验结果）——三者均不打印 run_all 要求的 "ALL PASS" 字样而被判红，断言/实验本体全过；与一轮批「单跑翻绿」组同判读，harness 口径不一致登记备查。
  - **idb_split 1**：§①②③(big) 全过；§③ huge 档杀页后接管页点击被 .storage-blocked 占用层拦截超时——与一轮批登记残留同签名（WebKit 占用释放时延），完整性断言凡跑到皆过，归存储线。
  - **本批两新探针 2**：批量红定因为探针自身的 P-05/B-7 随迁债（产品零改动，随迁后单跑全绿，见 §4）。

## 4. 测试随迁（产品零改动）

两新探针均写于 P-05 合并导入、B-7 保存链改名之前，合流树上按产品现行形态随迁（989cdb7b）：

1. probe_ms_check_left：导入确认原点 `.backup-btn.primary`——P-05 后 primary 已是「合并导入」，与探针「整库替换夹具」前提不符（等「已导入」toast 15s 超时实证）。改点「替换导入」副钮（与一轮批 57 处随迁同口径）。
2. probe_occupied_readonly：前置与 R2 写尝试的导入确认同上改点「替换导入」；R3 保存成功行期望 save_sync → **save_memo**（B-7 改名后现行记行 `save_memo upserted=`，persist.rs:2298）。原口径下前置导入未按替换完成（镜像 memos=9≠3）连带 R1 Diag 行与 R3 共 4 红。
3. 随迁后合流 dist 单跑：probe_ms_check_left **ALL PASS**、probe_occupied_readonly **ALL PASS**（21 项）。

## 5. 部署账

- 生产分支快进：`feat/web-splash-rust-page` f018945f → **989cdb7b**（其后报告笔再同步，见 §7；ls-remote 对账一致）。
- 归档：戳 **e54f17480d**（releases/e54f17480d，7,872,305 B，wasm md5 e54f17480d1b35bafc863acfcc78e4d6）。部署产物 = tree wmb2 验证过的同一 dist（分片拉回、tar md5 双侧一致）。
- 部署：staging 注入线上 `__APP_CONFIG__` 块（127 B、同锚点 MN-APP-CONFIG:INJECT，天气双 key 随块沿用）后以仓内单源 deploy_api.py（md5 4e941258）直传 canopies-moment production（29 文件、14 增量上传，deployment 88a2a63b.canopies-moment.pages.dev）；staging 用后销毁。
- 对账：verify_live 主域 canopies-moment.pages.dev **LIVE == ARCHIVE**（本机与 tree 两路径各验一次）；mynote-rustweb.pages.dev 经本机代理实测 sw.js VERSION = e54f17480d 与归档一致（该域自本机直连/tree DNS 路径抖动，wasm 深验以主域为准——同一 Pages 部署双域同服）。

## 6. 线上复验（两项，全数收官）

| 项 | 证据 | 结论 |
|---|---|---|
| 勾选框左置 | probe_ms_check_left 直打生产域（窄屏口径）ALL PASS | ✓ 用户截图的旧右上圈已下线 |
| 只读打开 | probe_occupied_readonly 直打生产域 ALL PASS（21 项：阈值后钮在场/横幅/零写指纹对账/接管恢复 save_memo 成功） | ✓ |

## 7. 残留与移交

- 报告笔与本终局报告入仓后，生产/合流双分支同步至合流分支尖（与一轮批同例）。
- tree 清理账：本批 wmb2 的 rust/target（约 1.3 GB）部署后清除（工作区与 dist 保留备查）；/data 一度 95.2%（0.9 GB 空闲）为多线 target 累积，run_all 期间尾段探针曾受磁盘压力影响——单跑复核均在 4.2 GB 空闲态完成。8096 端口的 msleft 残留服务（serve /tmp/ms_prod_x）仍在，未动，登记备查。
- run_all 判读口径既存不一致（§3 三探针不打印 ALL PASS）：建议测试基建线后续统一探针收尾口径，非本批账。
- 21 套 A/B 既存红 + idb_split §③huge 残留：沿一轮批 §7 移交清单，归各归属线。

## 8. 数据四维（合流批二轮总账）

- 实时性：只读打开走等待循环 250ms 节拍消费请求标记、接管看守事件驱动置位；勾选框改位为纯呈现层，无数据面变更。
- 准确性：门面写门单点判据（writes_blocked + source 记名），§62 计数锁对合并拓扑改判入册（10 闸逐面可数）；部署产物与验证产物字节一致（归档 md5 对账、主域 LIVE == ARCHIVE）。
- 完整性：合流零丢线（multiselect Web 面 5 笔 + readonly 增量 6 笔全含，原生面零触碰）；只读面零写经探针指纹逐值对账（IDB 指纹/附件数不变）。
- 可靠性：全量引入红为 0 才部署；两新探针随迁后单跑 + 线上双复验全绿；生产分支快进可回滚（一轮批归档 8f9f50dc0b 保留在 releases 库）。

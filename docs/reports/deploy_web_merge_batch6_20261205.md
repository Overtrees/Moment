# Web 合流部署批六轮终局报告（2026-12-05）

五线 Web 面合流，一次全量、一次部署：手势页头像条（§72）、导出打印面内缩收敛（§73）、编辑页背景接缝（§74）、标签派生全段拼接（§75）、导出待办行对齐（§76，原 §74 组批改判 §76）。生产戳 **db306b5cd9**（前戳 acd6ab92cb）。

## 1. 合流账

- 基点 = 批五尖 e5a8550d（生产戳 acd6ab92cb）；五线逐线合入，节序终局 §72–§76 连续无撞号。合流终尖 **2997addc**，合流分支 `deploy/web-merge-batch6-20261205` 与生产分支 `feat/web-splash-rust-page` 双双推送至同尖、ls-remote 对账一致（本机工作区与 tree 克隆 HEAD 均实读 2997addc）。
- 合流冲突三处，解账全数留痕于提交信息：export.rs（§73 打印行与 §76 待办 CSS 逐字全保留、注释节号改 §76）、verify_rustweb.sh（整段拼接重构为 §74→§72→§73→§76→§75 序）、tests/run_all_tests.sh（探针名单尾合并）。
- 合流解账修正二笔（均在 tree 首趟流水线暴露、本机改正后重推）：374a98ef——EXPORT_SHELL_CSS 为 `r#` 原始串、@media print 行不得提前闭合（前解误闭合致编译红）；2997addc——verify 尾部 `[ $? -ne 0 ]` 行合流重复致假红（前行 test 退出码被后行误判 FAIL），删重复行。两笔均为合流机械面、无产品代码变更。

## 2. §8 实测（预算口径不动）

- 合流树 tree 构建实测：主 wasm **4,188,421 B**（批五 4,185,907，本批增量 +2,514 B 为五线载荷本体）；预算 **4,399,104 B**，**余量 210,683 B**——未动预算吸收增长，editor.js 真 minifier 仍为下轮第一候选（触发条件余量 <50 KB 未达）。
- dist 总量 **7,070,503 B**（28 文件），DIST 预算 8,105,580 未触。verify_rustweb §8 在 tree 真 dist 上 ✓、sw VERSION 与 wasm md5 前 10 位一致（db306b5cd9）。

## 3. 全量账（tree，合流树 2997addc）

- **合流树 cargo 硬门**：`cargo test -p moment-web` **150 过 / 0 败**（批五 146 + 本批新测 4），两趟流水线同值。
- verify_rustweb：两笔解账修正后 **ALL PASS**，§72–§76 五节全 ✓（首趟的 FAILED 为尾部重复行假红、§ 节本体全绿，见 §1 修正二）。
- run_all 合并跑一次（合流后统一树）：合流门判读结论——**可部署、引入产品红 0**。首趟流水线的探针全红系环境因（新克隆缺 tests/node_modules、playwright-core 模块不可达），以符号链接指回主克隆同名目录后第二趟恢复正常判读面；该环境缺口与产品代码无关。
- 本批目标探针在合流树判读通过：probe_editor_bg_seam、probe_tag_derive（§76 待办几何量测在 verify §76 静态锁内；导出冒烟的 todoGeo 线上/本地同型量测缺口见 §5 留账①，不属产品红）。

## 4. 部署账

- 部署产物 = tree 全量验过的同一 dist：tgz 分片拉回本机、md5 双侧逐值一致（**890df83bc7205c22fc0bf4ff8bebb749**，2,678,846 B）；归档 **db306b5cd9** 在案（releases/，28 文件、7,070,503 B，wasm md5 db306b5cd981ec36823053b0d004928b）。
- staging 注入线上 `__APP_CONFIG__` 块（**127 B**、与批四/批五账逐值同长、同锚点 MN-APP-CONFIG:INJECT；注入后上下文与现行线上逐字节同形、本机复核过）后以仓内单源 deploy_api.py（md5 4e941258）直传 canopies-moment production：deployment **d5443a3f.canopies-moment.pages.dev**（28 文件、11 增量上传 / 17 已在位）；staging 用后销毁。
- 对账：verify_live 主域 canopies-moment.pages.dev **LIVE == ARCHIVE**（sw VERSION 与 wasm md5 双逐值）；副域 mynote-rustweb.pages.dev 本轮自本机不可达（HTTP 000，同批四/批五抖动形态；同一 Pages 部署双域同服，深验以主域为准）。

## 5. 线上复验（终戳 db306b5cd9，直打生产域）

| 项 | 证据 | 结论 |
|---|---|---|
| §72 手势页头像条 | probe_gestures 生产域 **ALL PASS**：头像行在位、序位（长按拖拽 < 长按换头像 < 斜杠命令）、行表 7 行、双处合并文案口径、Diag gestures enter 记行 | ✓ 在线生效 |
| §75 标签派生 | probe_tag_derive 生产域 **ALL PASS**：分段三变体（独立 run [旅行日记] / 中途截断 [爬山] 不呈错值 / 首 run 空串 [独行]）+ 单 run 对照 + 负对照无胶囊 | ✓ 在线生效 |
| §73 导出打印面 | 导出冒烟生产域：打印壳层边距归零（padding-top 0px）、打印文档无编辑器残留、页眉含标题与副行、正文图齐全、待办复选框齐全 = 2 全过；§73 横向 16px 本体由 verify §73 静态锁在门禁内守 | ✓ 在线生效 |
| §76 导出待办几何 | 导出冒烟 todoGeo 四项（槽 44×44 / 文字 +62 / 已办删除线 / 段落负对照）线上量测为 null——**同一探针在 tree 本地 dist 复跑同为 null**，非线上缺陷：量测选择器只认 fallback 标记 `.note-todo`，而实测捕获走实时快照路、正文待办行为编辑器 DOM `.todo-row` 类名，量法未跟上快照标记（见留账①）；§76 的 fallback 路几何由 verify §76 静态锁守、快照路待办样式即编辑面 `.todo-row` 规格本体（收敛目标自身） | △ 探针量测缺口、产品面无红 |
| §74 编辑页背景接缝 | 线上同 md5 的 wasm 字节实读：`.detail{min-height: 100vh}` 在位（单位本体在线成立）；动态接缝终判按探针自带口径归真机——部署后用户 Safari 同篇滚动目检 + Diag ROOTSET 行 det/doc 恒定对照 | △ 静态面在线成立、动态面待用户终判 |

## 6. 环境与清理账

- tree：批六克隆 /data/home/work/Moment-webbatch6 自主克隆 fork；tests/node_modules 以符号链接指回主克隆同名目录（首趟全红的环境因，见 §3）。流水线期间 /data 用量一度达 94–95%（余约 0.9–1.1G），未越重活开工线下限处置红线、构建与全量均完成；本批未做磁盘清理（无已收口线产物可清且余量未阻断流程），水位留待下批开工前按规矩处置。
- 本机：deploy_api.py 自仓内 main 单源提取使用（md5 与批五账一致）；blake3 以临时 venv 补齐（未动系统 Python）；staging 与 tgz 临时件用后销毁。

## 7. 数据四维交代

- 实时性：部署字节即全量验过字节（tgz md5 链 tree → 本机逐值一致），verify_live 主域双值对账即时收敛；§72/§75 线上探针直打生产域即时实证。
- 准确性：戳由 wasm md5 派生、归档与线上逐值同；§8 合流实测增量 +2,514 B 归因五线载荷本体、无环境漂移混入；§76 线上 null 经本地同 dist 复跑同型复现后才定性为量法缺口，未以线上单点观测冒判产品。
- 完整性：五线全量入批（§72–§76 节序连续、verify 全节在位）；部署 28 文件与归档逐值同；探针/冒烟异常全数有归属（环境因 1 类、量法缺口 1 项、真机终判 1 项），引入产品红 0。
- 可靠性：全量合并跑一次为纲；两笔合流解账修正均以 tree 真构建/真 verify 复跑定界后才推进部署，未带病直传；线上四项可跑复验全过、跑不到的动态面如实登记待终判（§5）。

## 8. 留账（三笔探针债，已转 Web 文本层重构线）

1. **导出冒烟 todoGeo 快照路量测缺口**：选择器只认 fallback `.note-todo` 标记，实时快照路的 `.todo-row` 行量不到（线上/本地同型 null）；重构线重写编辑面 DOM 时探针选择器须跟随快照标记、两路各给量测。
2. **probe_editor_bg_seam 无远程 URL 口径**：探针只吃本地 distDir 自 serve，线上动态面（滚动序列像素面 + ROOTSET 量测）无法对生产域执行；重构线探针重写时补 URL 模式。
3. **§74 动态接缝真机终判未闭**：box WebKit 无 Safari 动态工具栏、dvh↔vh 行为差不可演——终判 = 用户 Safari 同篇滚动目检 + Diag ROOTSET det/doc 恒定，归用户手验清单（与手势页合并文案目检等存量手验同列）。

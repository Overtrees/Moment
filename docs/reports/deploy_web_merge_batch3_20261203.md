# Web 合流部署批三轮终局报告（2026-12-03）

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-06（2026-12-06 文档精简批自 deploy 分支/历史提交回收）

三线 Web 面合流一次全量、一次部署：黄框圆角令牌归一、手势页多选条（Web 面）、长按手感调优（Web 面）。生产戳 **ac9654c792**（前戳 e54f17480d）。

## 1. 合流账

- 基点：生产分支 feat/web-splash-rust-page 尖 02cb8663；合流分支 deploy/web-merge-batch3-20261203。
- fix/ephemeral-banner-radius @ 5728a9f4：快进合入（1 笔）。
- feat/gesture-preview-multiselect 的 Web 面：自其 main 血统提交 9b89035f 摘取单笔入树——五语 lang 包两键（gestures.multiselect_name/desc，五包各 560 键齐平）、settings.rs 手势行、main.rs 种子 dg13、probe_gestures、审计报告；原生页（MomentSettingsGestures.swift）、GM220 原生组与种子 g17 **未入本批**，归 0.9.108。
- tune/longpress-feel-20261203（Web 面）：合并其 8 笔；两处冲突按并集解——verify_rustweb.sh 尾部 §63（横幅）/§64（长按）双节并存、tests/run_all_tests.sh 探针名单并集（probe_banner_radius、probe_longpress_feel 均在位）。原生面未入本批，归 0.9.108。

## 2. § 对账

- 编号：现行 §55–§62 后顺接 §63（横幅圆角）/§64（长按手感），无撞号；长按 §54 清单 +2 条随合并入树。
- §8 wasm 预算：顶值 4,770,073 未动即绿——合流 wasm 实测 4,769,289 B，**余量仅 784 B**。三线增量（种子 dg13、五语两键、列表充能）几乎吃尽余量；下一批任何 wasm 增量大概率触发 §8，须届时按实测归因续更或先做体积治理，本批不预改判据。
- 五语：五包各 560 键、parity 全等（verify_rustweb 五包门禁在位）。

## 3. 全量账（合流树一次 run_all，tree 执行）

- cargo test：moment-storage 一红——`bomb_package_imports_via_staging` 报 DiskFull。定因 proven 为环境项：该测在 target/test-storage-bomb 下展开 6×192MiB、峰值需约 2.3G，而本轮 target 所在根卷一度仅余 511M（本批工作树自带 target 1.8G 压卷）；腾盘至根卷余 2.9G 后单测复跑 **PASS（30.5s）**，其余套件全绿。非代码回归（该路径代码与基线同源）。
- verify_rustweb：**ALL PASS**（§55–§64 全节含 §8）。
- 冒烟 15/15 PASS。
- 探针原始 tally 30 过 29 红，逐件判读如下（引入红 = 0）：
  - 单跑翻绿 3：undo_granularity、backup_fresh、delete_undo（批量时序伪影）。
  - 测试随迁修复 1：probe_shortcuts 内嵌手势行数断言 5→6（手势页新增「长按多选」行为产品定案形态、判据口径不变），修复后复跑 PASS（合流分支 bedb1c9e）。
  - 判读口径 2：itc_fill（pass=73 fail=0）、svg_blob——断言全过、无 ALL PASS 字样，同二轮批口径认领。
  - A/B 证既存 23：以生产基线 dist（02cb8663 构建、sw 戳恰 e54f17480d 与生产逐值一致）同探针双跑，23 件基线同红——bridge_input、batch3、list_cards、slash_anchor、root_dim、lightbox_page、menu_attach、page_transitions、weather、launch_readability、splash_replica、empty_states、tap_targets、a11y、img_reserve、img_firstframe、sw_update、click_dead、diag_ui、music_cover、pin_guide、idb_split、icon_unify。与一轮批 A/B 既存 23 件同族（成员随各轮时序浮动），归各归属线后续处置，不属本批账。其中斜杠面板族（bridge_input D-1、slash_anchor S1）在基线同红，长按线 editor.js 改动引入回归的嫌疑经 A/B 排除。
- 本批三件目标探针在合流树内全 PASS：probe_banner_radius、probe_gestures、probe_longpress_feel。

## 4. 部署账

- 生产分支快进：feat/web-splash-rust-page 02cb8663 → **bedb1c9e**（含 shortcuts 随迁笔；ls-remote 对账一致）。
- 归档：戳 **ac9654c792**（releases/ac9654c792，7,877,421 B、28 文件，wasm md5 ac9654c79286e2b2d89f961dff4a892e）。部署产物 = tree 全量验过的同一 dist（分片拉回本机后 tgz md5 与 tree 逐值一致）。
- 部署：staging 注入线上 `__APP_CONFIG__` 块（127 B、同锚点 MN-APP-CONFIG:INJECT）后以仓内单源 deploy_api.py（md5 4e941258）直传 canopies-moment production（28 文件、11 增量上传，deployment c44bda1b.canopies-moment.pages.dev）；staging 用后销毁。
- 对账：verify_live 主域 canopies-moment.pages.dev **LIVE == ARCHIVE**（sw VERSION 与 wasm md5 双逐值）；副域 mynote-rustweb.pages.dev 本轮自本机与 tree 两路均不可达（同二轮批抖动形态；同一 Pages 部署双域同服，深验以主域为准）。

## 5. 线上复验（三项，全数收官）

| 项 | 证据 | 结论 |
|---|---|---|
| 黄框圆角 | probe_banner_radius 直打生产域 ALL PASS | ✓ 28px 裸值已下线、四支横幅同令牌 |
| 手势页多选条 | probe_gestures 直打生产域 ALL PASS | ✓ 第 2 行「长按多选」在位、种子 dg13 在位 |
| 长按手感 | probe_longpress_feel 直打生产域 ALL PASS | ✓ 充能呈现 + 列表震动渐进增强上线 |

## 6. 环境与清理账

- 起跑前清障：8096 端口被多选线遗留 serve_headers 占用（服务旧目录），已停并验空闲后才起跑（同二轮批 phase2 伪影同型）。
- 磁盘：本批工作树 target 落根卷致根卷一度 97%（/data 同期 87%）；判读期清本线自有残渣——基线 A/B 工作区（已收口、分支已推送）整删、bomb 三个失败 run 残目录（425M+622M+1.2M）删除；工具链面未动。收官时根卷余约 2.9G、/data 余约 2.8G。
- tree 侧 /tmp/batch3-dist.tgz（2.7M）已随拉取完成使命，留待常规清理。

## 7. 数据四维交代

- 实时性：部署字节即全量验过字节（tgz md5 链 tree→本机逐值一致），verify_live 主域双值对账即时收敛。
- 准确性：戳 ac9654c792 由 wasm md5 派生、归档与线上逐值同；§ 编号顺接无撞号、五语键集 parity 锁在位。
- 完整性：三线 Web 面全量入批；两条线的原生面按派单明确排除并登记归 0.9.108，无静默丢弃；红项 29 件全数有归属（翻绿/随迁/口径/A/B 既存），无未判读者。
- 可靠性：全量只跑一次（合并跑口径）、红项以基线 A/B 复刻消费方口径判读而非自比；产品判据未动，唯一测试改动为随产品定案的计数随迁。

# 0.9.104 发布报告（build 131，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 main `b24dd59a`（上帝文件第二轮拆分收官、SZ216 豁免清零）。本版无新功能面，组版目的 = 验证拆分集成树可真机构建出包：六道拆分全入后的首个完整组版（cargo → FFI → 构建链接 → verify 全组 → 打包）。版本笔 `1b1afef3`（三落点：设置页版本串 / build-app2.sh 短版本与构建号 131）。

| 件 | 内容 |
|---|---|
| 拆分第二轮总账 | 六道 A–F + EditorModel 末件全拆入 main；体量锁 [216] 改判上限 1000 行、30 件豁免逐道销账至清零（无豁免形态执行）；总账见 `docs/reports/refactor_godfile_round2_20261202.md` |
| 链接完整性根治 @ `fabf2660` | 首轮冒烟构建链接红定因：B/D/E 三道接线漏补主链接行、25 件 `.o` 只编不链（附件块/桥工具四面/桥 UITest 五件/桥场景三件/卡片块视图/编辑器视图两件/图片加载器/库种子与类型/媒体五件）。链接行按家族补齐 25 件；verify 新锁 SZ216-3 链接完整性（编译产出集与主链/appex 链对账，负对照对修复前脚本恰红 25 件） |
| verify 随迁改判六笔 | 拆分后锁面取材/锚点随分册迁移的对账批，判据全不变：`fdbebf34`（SK178 prefetch 段序随 Prefetch 分册改判双段各一 / SP179-2 字面随迁 ImageLoader / DC181-2 UITestProbes 锚随迁）、`d3dcb8f9`（BS186 白名单取材随迁 EditorHeader）、`2c55d8fb`（IL197-3 FONTOUT 钉名随迁 EditorHeader）、`b4bc6b04`（CF202 homepin_drive 与 scene_leg 段锚随放宽去 private 形 / SP203-1 注册与夹具锚改 UITESTALL / SP203-6/7 容量字面取材随迁 Fixture）、`3acfe751`（MS205 home_sources 同根同改）、`bded24b5`（MD207 两普查集随迁：thumb 摘除集改 Launch/LibraryDeletion/MediaGeneration 三新址逐文件恰 1、bgvisual 集改 Generation 单文件）、`67acef54`（尾组四锁：CV210 声明锚去 private 形 + tools 改 BTOOLSALL / FR212 md 改媒体族合读 / BFE213 iv 改读 MemoBackground / PS215 三入参改族面 + 两段锚随迁）。每笔改判均先在源码实值上模拟复现红/绿再落码 |

## 二、组版与冒烟账

- 冒烟首轮：cargo test 与 FFI 重建过，构建链接红（25 件只编不链，见上根治笔）；二轮构建过、verify 分层露红——DC181 普查失败中断后续组的特性使红项逐轮收敛（SK/SP/DC → BS/IL → CF/SP → MS → MD → CV/FR/BFE/PS），共七轮 verify 整组复跑收口，全部红项均为拆分后锁面取材/锚点未随迁，无一例功能回归。
- 正式收官全量冒烟（smoke_ios.sh）：四步全绿，`SMOKE ALL GREEN — 可出包`。verify 整组 **ALL PASS（组 [65]–[216]，1141 ✓ / 0 ✗）**；cargo 复跑实测 **323 passed / 0 failed**（22 套件）。
- 体量锁终值：SZ216-1 单文件上限 1000 行 + 豁免清单清零 ✓；SZ216-2 构建每遍 primary 恰一 ✓；SZ216-3 链接完整性 ✓。
- 产物：Moment-0.9.104.ipa（0.9.104 / build 131），**14,083,692 B，md5 `e487c053a44d75930f0fdfcd7cf08974`**，分片拉回、本地与远端 md5 逐值一致。

## 三、装机后待验清单

- 常规冒烟手验即可：冷启、首页列表/网格、进编辑器编辑保存、设置页版本号显示 0.9.104。
- 无新功能面，无专项场景待跑；拆分行为等价由 verify 1141 组机制锁 + cargo 323 测守。

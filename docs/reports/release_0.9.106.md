# 0.9.106 发布报告（build 133，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 main `52c99d29`（0.9.105 后合流三笔 + 中继/字体小修）。版本笔 0.9.106 / build 133 已落。本版内容面 = **导出 HTML 样式根治 + 导出探针断言补强**（用户 2026-12-03 实报导出 HTML 与编辑页观感分叉后立项）：

| 件 | 内容 |
|---|---|
| 导出 HTML 样式根治（`ccf2c3c8`，报告 `fix_export_html_style_20261203.md`） | 定因 proven：编辑页真形态 meta（时间·字数）在标题胶囊**内部**同一玻璃面，原生新链误照 Web 兜底页眉把 meta 排到胶囊下方——改 meta 入胶囊；行距对齐编辑页等效值（导出 1.75 → 等效 ≈2.09 的变量口径）、段距 .65em（治段落贴死「一整墙」）、列表规则补齐、粗体按 legibility 钉 400/700、打印面边距 + 卡片 break-inside。MD 双端同无 meta 属格式形态不动（探针加锁防误补）；PDF 同份 HTML 自动流入 |
| 探针否定面收口（`cd01871d`，线1） | export_probe 新增 bodyMarkup 把否定断言收口至正文标记段（此前整文档否定被内联样式表证伪、永假），html_columns 正句同收口；EX217-13 补 probe-neg-scope/noregress 两锁，负对照恰红 |
| PDF 内容断言（`f5ac81fa`，线C） | export_probe PDF 段 +5 内容级检查：页数、标题文本、正文六片段、背景色像素采样对账、图片对象 CGPDF 计数；无 PDF 时五项全红不掩盖。合流撞号改判：线C 锁为 EX217-17、组面连续 1..17、判据不变；装机探针期望总数 = **56** |
| 合流途中三红根治 | B16-15 中继 worker.js 的 export_probe 描述符重复登记两份——删重保一并按去重源重新部署中继（线上 list-tools 实查 44 件、export_probe 恰 1）；DT46-1/SF116 导出样式两处 `UIFont.systemFont` 直调归 FontFactory 单点（行为逐值等价、锁未改） |

## 二、组版与冒烟账

- 组版前同代码（`52c99d29`）已过：tree 真类型检改动 4 件逐件 primary 真编译 4/4 零 error；tree 全量 verify **1143 ✓ / 0 ✗ ALL PASS**（组 [65]–[217]、EX217 1..17 在内）。
- 正式全量冒烟（smoke_ios.sh）**第 11 次全绿**，`SMOKE ALL GREEN — 可出包`：cargo test --workspace 全过 → FFI 重建 ✓ → 构建 ✓ → verify ALL PASS（组 [65]–[217]）。
- 前 10 次未过**全为环境因、零代码因**，逐项定因 proven：① 多线并行把 tree /data 20G 盘打满（步 1 测试瞬时需 ≥1.2G；唯一「失败」测试的 panic 本身即 StorageFull）；② 两轮磁盘清理误删本线 target 目录与 SDK 符号链接指向的 `/opt/tc/sdks-local`（详见第三节）；③ 负载 30–44（4 核机）编译被饿死。处置：按用户批准清已收口线构建缓存腾出 ≈3.86G（清前逐项核无在跑进程引用，活跃线未碰），/data 空闲 0 → 3.9G 后重跑。
- 产物：Moment-0.9.106.ipa（0.9.106 / build 133，bundle id com.canopies.moment），**14,188,594 B，md5 `cf8d73610f5b4d38ba0dcb04cf9c65e0`**，分片拉回、本地与 tree md5 逐值一致。

## 三、SDK 链接事件（如实登记，影响后续全部组版）

- tree 的 `~/ios-native/iPhoneOS27.2.sdk` 为符号链接，原指向 `/opt/tc/sdks-local/iPhoneOS27.2.sdk`；该目录在磁盘清理中被当「重复 SDK 副本」误删。改指现存 `/opt/tc/sdks` 副本后步 2 链接暴露第二层：其 CoreFoundation.tbd 带 `arm64e.x1-ios` 目标令 ld64.lld 报 unknown architecture；改指 `/data/ios-sdks/repo` 副本（无 x1）后步 3 链接暴露第三层：5 个 traitOverrides 家族 Swift 符号 undefined。
- 定因 proven（最小链接实验双向对照）：该 6 符号（含 UIMutableTraits getter 变体）只存在于 UIKit.tbd 内嵌的 UIKitCore 文档中，ld64.lld 不经此路径解析；而本机 `~/ios-native` 的同名 SDK 中 UIKitCore.tbd 已于 2026-11-29 被单独修过（全 SDK 仅此一文件晚于导入日）——其 exports 恰多出这 6 个符号，即当年同坑的修法。
- 现行处置：tree 上以 repo 副本重建 `/data/home/ios-native/sdk-local`，只对 UIKitCore.tbd 按同一修法补入 6 符号（逐字对账本机已修版），符号链接已改指此副本；最小链接实验 + 全量冒烟双证通过。原始处理版 SDK 另有归档 `~/workspace/tree-sync/sdks-local.tgz` 在位，后续若需全量恢复以该归档为准。**教训：SDK 目录不是普通缓存，清理口径须把工具链面整体列入禁清清单。**

## 四、装机后待验清单

- 桥 `export_probe` 装机实跑：期望 **56/56**（含 PDF 内容五项与收口后否定面）。
- 同篇导出 HTML 观感复验（用户实报项闭合判据）：meta 在胶囊内、行距/段距与编辑页一致观感。
- PDF 打印媒体终判：打印面边距与卡片 break-inside 在真机打印预览下确认。
- P-06 VoiceOver 三面真机走查（首页卡 / 编辑器图面 / 回收站）——P-06 分支已落码待合入下一组版，本项随其装机版执行。
- 常规：冷启、首页、编辑保存、设置页版本号显示 0.9.106。

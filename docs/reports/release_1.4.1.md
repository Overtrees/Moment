# 1.4.1 合流账（2026-12-19，build 192）

> 状态：证据层历史记录（release 报告）· 适用端 iOS（Web 同树部署另账）· 最近核对 2026-12-19
> 结论状态：现行

合流树 main（出包头 739b7580 起，版本提交见下）。营销版本 1.4.1、build 192。
版本号口径：修复级迭代 1.4.0→1.4.1——191 真机实报三缺陷根治（MD 大文件、Web 上推/选区冲突、Web 回收页双列），无新功能形态；build 191→192 顺延。版本源单点 `rust/apps/ios/app/build-app2.d/10-tail.sh:130-131`。

## 合流内容

- 线 AO MD 大文件根治（合入 739b7580，提交 68e410fc）：191 真机实报单文件 MD 33MB 第三方打不开、「文件」乱码。定因分两面——折行单源被五路绕过出 MB 级单行（样本最大行 8,193,172 字符）致解析器侧失效；无 BOM 致编码探测漂移真乱码。根治：折行单源收口全路（wrap_data_payload 单点、URL 形走折行式、压平只压标签外换行、源图三形文档级折行）、文件头恒 UTF-8 BOM（导入剥 BOM 回读等价）、体积引导（core 估算单源+10MB 阈值谓词、FFI md_single_file_estimate_json checksum 107→108、双端面板超阈值切引导文案+Diag 决策行）。组合矩阵 32/32 全绿（至 123MB 单文件组，围栏外最大行 ≤196、回读不动点、载荷指纹等价）；资产包 URL 形 data 图未外部化同批根治。报告 `docs/reports/fix_md_export_large_20261219.md`（含优化方案节，只提案等裁定）。
- 线 AP Web 上推/选区冲突（合入 1ff08698+10648352，已部署 Web）：选区拖动期 reveal 滚动与拖选机制冲突（真机日志 delta=-1687 抢滚实证）。修复：拖动期抑制 reveal、松手落点复检补推、松手复检只认非折叠选区（块拖放不误触发）；探针锁拖动期零程序滚动+松手落点 gap≥12。报告 `docs/reports/fix_web_selection_reveal_conflict_20261219.md`。
- 线 AQ Web 回收页双列（合入 5f15c81d，已部署 Web）：回收页空态漏对齐双列谓词面，补齐同谓词双列；probe_idb_split 本机 WebKit 环境红登记 `tests/l1_known_red.txt`（双归档同红、非产品回归）。报告 `docs/reports/fix_web_recycle_2col_20261219.md`。
- 191 真机终判销账（2026-12-19 19:33 裁定）：日志对账达标项与景销账项已销（账见 191 清单对账记录）；Siri/Shortcuts/Foundation Models 无景证据保留真机项，Web 真键盘避让日志 kb=0 未覆盖，随本包清单补测。

## 包内核对账

- IPA：TBD（出包后回填文件名/字节/sha256）。
- 包内核对 ARTIFACT [265]：TBD（CFBundleShortVersionString=1.4.1、CFBundleVersion=192、CFBundleIdentifier=com.canopies.moment；FFI checksum 108 在包；AO 机制标记串在包+退役串零命中）。
- 本包不含：导出图片重压缩/WebP 转码（线 AO 优化方案待裁定）、caret 高随字号、斜杠令牌撤销粒度（待裁定）、WidgetKit 扩展、panic=abort（行为面待裁定）。

在包标记串（出包后核对）：
- `EXPORT md estimate`
- `src=md-bundle`
- `HOME grid swipe settled`
- `EDIT caret reveal verified`

零命中标记串：
- `installKbUnderlay`
- `KbUnderlay`

## 同景图账（B4，verify_docs D6 机器核对）

同景图账：AO 修复前/修复后配对量测（报告 §五：36.9MB 样本最大行 8,193,172→162、三渲染器 9/9 解码与源图 sha256 等价，修复前样本与修复后同一样本对照）；AQ 回收双列修复前/修复后同景图 `~/workspace/your_files/recycle-2col-20261219/`；AP 端到端修复后图随端到端线报告入账（修复前对照为 191 真机日志抢滚实证）。出包固定包同景图：TBD（CI 轮次回填）。**缺口登记**：AI 三页（备份/诊断/MCP）iPad 同景图 191 登记缺口——本轮固定包子页景矩阵 iPad 捕获待核，未取得则续登记不拿旧图充数。下载：GitHub Release v1.4.1；文叔叔链接待父代理上传回填。

## 假红登记状态

191 登记三项（期限 2026-12-26，`docs/ci-false-red-registry.md`）：pdf_todo 三项（探针行分组启发式，诊断行已补待本轮固定包判读）、ghostmulti（阶段 11 入口退多选已落码待复证）、matrix DUO-UNFOLDED-LAND（audit 跨形态清理待根治）。本轮固定包结果：TBD（仍红按登记放行并写明，新增假红须代码层定性后登记，产品真红才修）。

## 验证

- 本机整档：TBD（verify_ios 全量含 [265]、verify_rustweb、verify_docs、静态门，合批一次）。
- 消费方景固定包（严格 27，R52 口径）：TBD（CI 轮次与逐项结果回填）。
- Web 生产：线 AP/AQ 已部署（戳 72438a7ffc 起滚动，端到端复证账另记）；AO Web 面随合流部署复证。
- 证据层：模拟器/CI 不等于真机；真机终判未报项见下节清单。

## 真机终判清单（192 一趟，AO 三项+191 遗留+Web 三项合并，测完发一份日志）

AO 新项：
1. **MD 大文件（线 AO）**：原 33MB 笔记（多卡片块含图+原子混排）导出单文件 MD，「文件」App 打开中文正文不乱码（纯文本预览显原文标记为预期、非一比一渲染）；此前打不开的第三方 MD App 能打开显图。日志 `EXPORT md estimate bytes=… recommend=…`。
2. **面板引导与资产包（线 AO）**：同笔记导出面板 MD 行出大文件引导文案；改导资产包同 App 显图；单文件 MD 回导入图片全在位。
3. **小笔记不误报（线 AO）**：小笔记导出面板 MD 行无大文件引导文案。

191 遗留：
4. **iOS 27 面**：Siri 语音调用 App Intents、Shortcuts 真机运行三意图、Foundation Models 真机可用性。
5. **图标目视（线 AN）**：主屏图标深色/着色两档无波浪纹、无量化噪点；公式渲染目视（MathJax 定制包，含 mhchem/color）。

Web 三项（生产域端到端为准，用户项只留真触摸手感）：
6. **拖选不跳（线 AP）**：长按拖选跨行扩展时页面不跳滚、松手选区与拖动终点一致；拖动手柄扩展手感（真触摸项）。日志无拖动期 `why=selection` 抢滚行。
7. **回收空态双列（线 AQ）**：Web 回收页横屏空态双列目视与有内容态一致。
8. **真键盘避让（191 未覆盖）**：Web 真键盘落焦上推、收键盘后手动上滚无抢滚、点卡下方上推成立。日志 `kb>0` 段 `verified` 且 gap 收敛。

发回方式：一趟测完发一份日志；哪项不过直接开线根治，不过的不记通过。

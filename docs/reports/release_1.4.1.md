# 1.4.1 合流账（2026-12-19，build 192）

> 状态：证据层历史记录（release 报告）· 适用端 iOS（Web 同树部署另账）· 最近核对 2026-12-19
> 结论状态：现行

合流树 main（出包头 fa43d6ec，release 分支 1d065155 同步合流）。营销版本 1.4.1、build 192。
版本号口径：修复级迭代 1.4.0→1.4.1——191 真机实报三缺陷根治（MD 大文件、Web 上推/选区冲突、Web 回收页双列）+ 导出优化（用户 2026-12-19 21:17 裁定包等优化落地一起出）；build 191→192 顺延。版本源单点 `rust/apps/ios/app/build-app2.d/10-tail.sh:130-131`。

## 合流内容

- 线 AO MD 大文件根治（合入 739b7580，提交 68e410fc）：191 真机实报单文件 MD 33MB 第三方打不开、「文件」乱码。定因分两面——折行单源被五路绕过出 MB 级单行（样本最大行 8,193,172 字符）致解析器侧失效；无 BOM 致编码探测漂移真乱码。根治：折行单源收口全路（wrap_data_payload 单点、URL 形走折行式、压平只压标签外换行、源图三形文档级折行）、文件头恒 UTF-8 BOM（导入剥 BOM 回读等价）、体积引导（core 估算单源+10MB 阈值谓词、FFI md_single_file_estimate_json checksum 107→108、双端面板超阈值切引导文案+Diag 决策行）。组合矩阵 32/32 全绿（至 123MB 单文件组，围栏外最大行 ≤196、回读不动点、载荷指纹等价）；资产包 URL 形 data 图未外部化同批根治。报告 `docs/reports/fix_md_export_large_20261219.md`（含优化方案节，只提案等裁定）。
- 线 AP Web 上推/选区冲突（合入 1ff08698+10648352，已部署 Web）：选区拖动期 reveal 滚动与拖选机制冲突（真机日志 delta=-1687 抢滚实证）。修复：拖动期抑制 reveal、松手落点复检补推、松手复检只认非折叠选区（块拖放不误触发）；探针锁拖动期零程序滚动+松手落点 gap≥12。报告 `docs/reports/fix_web_selection_reveal_conflict_20261219.md`。
- 线 AQ Web 回收页双列（合入 5f15c81d，已部署 Web）：回收页空态漏对齐双列谓词面，补齐同谓词双列；probe_idb_split 本机 WebKit 环境红登记 `tests/l1_known_red.txt`（双归档同红、非产品回归；线 AP 复跑转绿后已删行，现无登记红）。报告 `docs/reports/fix_web_recycle_2col_20261219.md`。
- BOM 平台边界根治（d68004fe，线 AT 带入）：core 恒出 UTF-8 BOM，但 UniFFI Swift 提升走 `String(bytes:encoding:.utf8)` 吞首 BOM，iOS 落盘实际无 BOM——平台门面单点恢复（`MomentExportMarkdown.document`），CI md 三项复证全过。192 真机复测 33MB 笔记「文件」中文不乱码。
- 线 AT 更多/斜杠面板图标深色对比度（合入 8385ff0b，已部署 Web 戳 8a0e8b4e9d）：令牌层根治双端同值（panelIcon 深 #409CFF、panelIconPurple 深 #C77DFF、panelIconDanger 深 #FF453A、panelGlyphMuted alpha 0.72；禁用档 opacity 0.3→0.45），修复前最坏界 2.48–2.58:1、修复后 ≥3.04:1；探针负对照咬住、panel 四景设备尺度判读通过。报告 `docs/reports/fix_more_panel_icon_contrast_20261219.md`。
- 线 AS 导出优化（合入 17e08f37+0de43b73+dbdacc59）：双档重压缩（高保真 WebP/JPEG q95 不缩放、体积优先 q80+长边 2048、PNG 无损转码不涨体积；默认关、关时逐字节等价；PDF 恒原图保真，探针 img_opt_pdf_fidelity 锁）、MD/HTML 同享资产发出单点、合并入口子面板（iOS 系统 sheet、Web 复用面板类、禁内联）、超阈值默认资产包+Diag form 来源、双端选项持久化、五语定版文案。量测：照片样本高保真 WebP 51.1% PSNR 43.49dB、体积优先 WebP 9.6%；截图样本无损 11.5% 像素全等。定向复证 img_opt 五项全 PASS。报告 `docs/reports/impl_export_optimize_20261219.md`。
- 线 AU Web 多行直送输入数据丢失根治（合入 264e2568，已部署戳 ac7567c632）：多行 insertText/drop 不经 paste 事件、浏览器逐行克隆同 data-bid 多元素，bid 键同步只取首段致其余行静默丢失（生产签名 56 行缺 09–15）；输入边界收口（普通段走 pasteText 模型侧按行拆块、源码/代码块 Range 直插保换行）+重复 bid Diag 决策行；新探针 probe_line_gap 锁盘上行数完整性。报告 `docs/reports/audit_web_line_gap_20261220.md`。
- 线 AV drag_sort 探针假红根治（合入 829f6b27，产品代码零改动）：探针终点落入边缘自动滚动带、固定视口 Y 随滚动漂移槽位；驱动终段伺服锚定内容坐标后 ALL PASS，撤 l1_known_red 登记。报告 `docs/reports/fix_drag_sort_20261220.md`。
- 191 真机终判销账（2026-12-19 19:33 裁定）：日志对账达标项与景销账项已销（账见 191 清单对账记录）；Siri/Shortcuts/Foundation Models 无景证据保留真机项，Web 真键盘避让日志 kb=0 未覆盖，随本包清单补测。

## 包内核对账

- IPA：Moment-1.4.1-192.ipa 6,985,318 B，sha256 29a2ded78f876a18b988c2a83c52b3c529e6c07db5fb3c5d52cebefead2b67e2。较 191（6,474,745 B）+510,573 B（AS WebP 编码面与导出优化代码面；wasm 4,360,081 B）。
- 包内核对 ARTIFACT [265]：过（Info.plist 1.4.1/192/com.canopies.moment 与版本源一致；FFI parity 产物面复核过，checksum 108；登记标记串在包、退役串 installKbUnderlay/KbUnderlay 零命中）。附加核对：AS 面在包（WebP 串 66 处、ExportImageOptions 符号、EXPORT md estimate 3 处）；桥测试面不在生产包（MomentBridgeUITest/MOMENT_BRIDGE_TESTS 零命中，生产构建口径）。
- 本包不含：caret 高随字号、斜杠令牌撤销粒度（待裁定）、WidgetKit 扩展、panic=abort（行为面待裁定）。

在包标记串（出包后核对）：
- `EXPORT md estimate`
- `src=md-bundle`
- `HOME grid swipe settled`
- `EDIT caret reveal verified`

零命中标记串：
- `installKbUnderlay`
- `KbUnderlay`

## 同景图账（B4，verify_docs D6 机器核对）

同景图账：AO 修复前/修复后配对量测（报告 §五：36.9MB 样本最大行 8,193,172→162、三渲染器 9/9 解码与源图 sha256 等价，修复前样本与修复后同一样本对照）；AQ 回收双列修复前/修复后同景图 `~/workspace/your_files/recycle-2col-20261219/`；AP 端到端修复后图随端到端线报告入账（修复前对照为 191 真机日志抢滚实证）。出包固定包同景图：CI 50532782513 产物（Duo 展开横子页六景 settings/backup/diag/bridge/advanced/diaglog 双列+钮心量测，settings/backup/diag/bridge/advanced PASS、diaglog 过渡帧登记）；AS 子面板同景图 6 张 `~/workspace/your_files/export-optimize-20261219/`（iOS 子面板模拟器景随本轮矩阵回填，R58 缺口销账待固定包图核）。**缺口登记**：AI 三页（备份/诊断/MCP）iPad 同景图 191 登记缺口——本轮矩阵为 Duo 形态，iPad 捕获未取得，续登记不拿旧图充数。下载：GitHub Release v1.4.1；文叔叔链接待父代理上传回填。

## 假红登记状态

191 登记三项（期限 2026-12-26，`docs/ci-false-red-registry.md`）：pdf_todo 三项（探针行分组启发式，诊断行已补待本轮固定包判读）、ghostmulti（阶段 11 入口退多选已落码待复证）、matrix DUO-UNFOLDED-LAND（audit 跨形态清理待根治）。AS 复绿轮新增登记（期限 2026-12-26）：matrix bridge 过渡帧+diag 环误认、search-rotate 帧门/驱动坐标、matrix twocol TRUNC 量测假红——产品真红 0。本轮固定包（50532782513）结果：wrap-tap-real 再现（登记放行）；matrix folded 落定超时 INCONCLUSIVE ×5 与 diaglog 过渡帧（登记同族放行）；DUO-UNFOLDED-LAND grid-cols 本轮 PASS；pdf_todo/ghostmulti 不在本轮景集。产品真红 0。

## 验证

- 本机整档（2026-12-20 合批一次）：verify_docs 全绿；verify_rustweb ALL PASS（首轮红为本机 PATH 缺 cargo 环境问题，补 PATH 复跑全绿，非产品红）；verify_ios --ipa 全量 ALL PASS（含 [265] 包内核对、[268] CI 景门禁静态锁）。
- 消费方景固定包（严格 27，全矩阵）：CI 50532782513（release/1.4.1 bdae8ee5）——build success；scenes 红 1 项 wrap-tap-real（登记假红，同机制 target2 plain 两轮落空、geometry ok=2）；matrix 红：duo-folded 子页 align=column 落定超时 ×5 判 SCENE-INCONCLUSIVE（景落定门类）、unfolded-land diaglog 截图为 push 过渡帧（钮心距右 48.17 正确、内容未落定，登记同族）。DUO grid-cols 本轮 PASS；pdf_todo/ghostmulti 不在本轮景集。产品真红 0，余红全为登记假红（期限 2026-12-26，line-ab 根治景落定门认目标页与驱动坐标）。
- Web 生产：现行戳 ac7567c632（线 AU 部署复证，verify_live LIVE == ARCHIVE、deploy 档全过含 probe_line_gap；线 AV 复证 40 PASS 无基线）。生产域端到端五场景已过（落焦上推、拖选不跳、选区扩展、收键盘零抢滚、回收双列 1920 量测成立）。
- 证据层：模拟器/CI 不等于真机；真机终判未报项见下节清单。

## 真机终判清单（192 一趟，AO 三项+191 遗留+Web 三项合并，测完发一份日志）

AO 新项：
1. **MD 大文件（线 AO）**：原 33MB 笔记（多卡片块含图+原子混排）导出单文件 MD，「文件」App 打开中文正文不乱码（纯文本预览显原文标记为预期、非一比一渲染）；此前打不开的第三方 MD App 能打开显图。日志 `EXPORT md estimate bytes=… recommend=…`。
2. **面板引导与资产包（线 AO）**：同笔记导出面板 MD 行出大文件引导文案；改导资产包同 App 显图；单文件 MD 回导入图片全在位。
3. **小笔记不误报（线 AO）**：小笔记导出面板 MD 行无大文件引导文案。

AS/AT 新项：
9. **导出子面板（线 AS）**：更多菜单导出三行（Markdown/HTML/PDF）；点 Markdown 弹系统子面板（形态单文件/资产包、压缩关/高保真/体积优先、格式 JPEG/WebP），大文件默认资产包；HTML 子面板同组压缩选项；PDF 直出。
10. **压缩双档目视（线 AS）**：含照片笔记高保真导出与原图近一比一（放大细看无明显损失）；体积优先导出明显更小、放大细看有损为预期；截图类笔记压缩后文字边缘清晰。PDF 导出图片与原图一致。
11. **深色面板图标（线 AT）**：深色模式更多菜单与斜杠面板图标清晰可辨（导出/删除/链接等彩色图标不发暗）。

191 遗留：
4. **iOS 27 面**：Siri 语音调用 App Intents、Shortcuts 真机运行三意图、Foundation Models 真机可用性。
5. **图标目视（线 AN）**：主屏图标深色/着色两档无波浪纹、无量化噪点；公式渲染目视（MathJax 定制包，含 mhchem/color）。

Web 三项（生产域端到端为准，用户项只留真触摸手感）：
6. **拖选不跳（线 AP）**：长按拖选跨行扩展时页面不跳滚、松手选区与拖动终点一致；拖动手柄扩展手感（真触摸项）。日志无拖动期 `why=selection` 抢滚行。
7. **回收空态双列（线 AQ）**：Web 回收页横屏空态双列目视与有内容态一致。
8. **真键盘避让（191 未覆盖）**：Web 真键盘落焦上推、收键盘后手动上滚无抢滚、点卡下方上推成立。日志 `kb>0` 段 `verified` 且 gap 收敛。

发回方式：一趟测完发一份日志；哪项不过直接开线根治，不过的不记通过。

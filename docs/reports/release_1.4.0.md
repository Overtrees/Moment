# 1.4.0 合流账（2026-12-19，build 191）

> 状态：证据层历史记录（release 报告）· 适用端 iOS（Web 同树部署另账）· 最近核对 2026-12-19
> 结论状态：现行

合流树 main（出包头 c88e09c6 起，版本提交 00bd6686、doctor 锁改判 9340b09c）。营销版本 1.4.0、build 191。
版本号口径：跨版 1.3.9→1.4.0——线 AM 资产包为新导出形态（功能级新增：资产包导出+导入回读双端），叠加五线真机缺陷修复，按内容判断跨版；build 190→191 顺延。版本源单点 `rust/apps/ios/app/build-app2.d/10-tail.sh:130-131`。

## 合流内容

- 线 AI 子页全量适配（合入 57939476）：备份/诊断日志/MCP 桥页按内容特性补双列；全子页逐形态（手机横屏/Duo 折叠/展开竖/展开横/iPad）页眉入栏排查补齐（今日日志预览页横屏页眉）；日志预览滚动条隐藏（不压圆角）；横屏返回钮命中区根治。报告 `docs/reports/fix_subpage_full_audit_20261219.md`。
- 线 AJ 网格左滑圆钮+白框（合入 864584ca）：左滑双钮改圆钮竖排，钮径随卡宽动态（d=clamp(卡宽×0.29,50,66)、揭示=d+18、逐形态占宽 29–39%，参照竖屏原生约 40%），吸附/弹簧/橡皮筋手感不变；折叠组叠卡幽灵层移入卡面同变换，多选/左滑白层错位根治（像素账白层 25.2pt→0）。报告 `docs/reports/fix_grid_swipe_button_size_20261219.md`。
- 线 AL MD 导出预览空白+全矩阵（合入 e556de34+回归根治 6468daaf）：内嵌图改折行 `<img>`（单行 MB 级 data URI 致 iOS 文件纯文本预览病态空白，样本最大行 824,666→109）；全矩阵 39 项四丢失根治（下划线→`<u>`、高亮→`<mark>`、有序嵌套缩进认标记宽、待办紧凑并行），断言锁行长≤200+回读字节等价。报告 `docs/reports/fix_md_export_preview_blank_20261219.md`。
- 线 AK PDF 块卡片圆角（合入 26336fa9）：圆角变量族改 cqw 比例单源（绝对 px 在 765 打印视口相对缩水至约 51%），自绘回落半径×k 同修；量测图文卡半径占比 3.13%→6.09% 与编辑页逐值一致。报告 `docs/reports/fix_pdf_card_corners_20261219.md`。
- 线 AM MD 资产包导出形态（合入 ff04230f）：MD 导出新增资产包形态（.md 相对引用 assets/ + zip 打包，单文件内嵌并列可选），导入回读（zip/散文件三级匹配、穿越路径拒绝、只新增不替换整库），core 单源清单、双端打包；往返等价断言（导出→导入→再导出正文逐字+图片字节等价）。报告 `docs/reports/impl_md_asset_bundle_20261219.md`。
- 线 AN 图标去色带（20c74f7d）：图标量化撤销恢复原图（量化后噪点波浪纹更多，用户裁定恢复）；源图渐变区间约束回收平滑场+斜率门抖动去色带（dark Bayer/蓝斜面蓝噪声），car 732,904→1,062,296 B 观感优先，哈希锁+色带门入 [8]。报告 `docs/reports/fix_icon_banding_20261219.md`。
- 包体积压缩（合入 e5e48280）：zip -9（−11,138 B）+ MathJax 定制裁剪（−6,493 B deflate 面，逐包判别去死重、渲染对照持平）；Rust opt-level="s" 性能门撤项（热路径 +13–25% 超出噪声）、Swift -wmo 无收益撤项（+762 B）；图标量化经线 AN 撤销。报告 `docs/reports/impl_ipa_size_slim_20261219.md`。
- 190 收尾（合入 c4d80cfa/1c028d60/4c1250e6）：iOS CI 三处假红根治（matrix 方向认像素回读重试、子页截图前等落定决策行、existing-mix 景期望同步现行语义+正文保真断言）；置顶帧通道滚动锚定改目标驱动（复证 DONELISTSWIPE pass=3）；Web 探针四红根治（blocks/drag_sort/load_stock/state_resilience 均为探针落定竞速，产品无恙）。
- SW 幂等守卫（989309cf）：sw CORE 存储 Worker 追加幂等守卫+重复 URL 静态锁（并发构建交错致 addAll 整批拒绝、SW 装不上根治）。
- doctor 锁改判（9340b09c）：出包预检两锁改判现行真值（stub 真实现标记、ios-build skill 路径），WORKFLOW §2.6 同步。
- 文档：记忆/文档体系重构五批收口、旧五期回顾归档、README 截图重拍（Duo 展开横四列/编辑页 MD 融合/搜索 Duo 形态）。

## 包内核对账

- IPA：Moment-1.4.0-191.ipa 6,474,745 B，sha256 71c29ac2040dc9972e7865c3891be6714db824f353b2e4d976218f93f7d8fd56。
- 包内核对 ARTIFACT [265]：CFBundleShortVersionString=1.4.0、CFBundleVersion=191、CFBundleIdentifier=com.canopies.moment；包内分项（未压缩字节）：Moment 主二进制 9,899,713、Assets.car 1,062,296、mathjax 608,852、语言包 lang 175,818、开屏向量 JSON 35,570/35,569、AppIntents 元数据 10,667、Info.plist 3,364。
- 体积账：190 包 6,109,556 B → 191 包 6,474,745 B（+365,189）：主二进制 +251,104（AM 资产包/AI 子页/AJ 圆钮/AL 导出代码增长）、Assets.car +260,256（线 AN 去色带观感优先，量化撤销）、mathjax −6,573（裁剪）、lang +5,366（AM 五语键）；zip-9 已入封包。压缩两项合计 −17,631 B 被功能增长与去色带覆盖，如实记账。
- 本包不含：caret 高随字号、斜杠令牌撤销粒度（待裁定）、WidgetKit 扩展（签名 profile 不覆盖扩展 id）、panic=abort（行为面待裁定）。

在包标记串：
- `HOME grid swipe axis=`
- `HOME grid swipe settled`
- `EDIT caret reveal verified`
- `EDIT panel focus`
- `src=md-bundle`
- `src=md-import`

零命中标记串：
- `installKbUnderlay`
- `KbUnderlay`

## 同景图账（B4，verify_docs D6 机器核对）

同景图账：AJ 圆钮与白框 `~/workspace/your_files/gridbtn-20261219/`（修复前后像素对：圆度 0.38→1.00、白层 25.2pt→0）；AI 子页 `~/workspace/your_files/subpage-rail-20261218/` 与出包固定包子页景产物（修复后入栏双列，修复前对照为 190 真机四项实报账）；AK 圆角 `~/workspace/your_files/pdf-corners-20261219/`（pair-itc/callout/attach/table 并排+打印路径前后）；AN 图标 `~/workspace/your_files/icon-banding-20261219/`（原图/去色带/差分放大判读）；AM 资产包 `~/workspace/your_files/md-asset-bundle-20261219/`（GFM 渲染显图+矩阵样本 zip）；AL 全矩阵 `~/workspace/your_files/md-export-audit-20261219/`（三渲染器逐项判读图）。出包固定包同景图（轮次 50477510097）：kb-corner2 四景、launch-underlay-top 负对照、冷启像素与 z 序、主屏图标景随产物在账。**缺口登记**：AI 三页（备份/诊断/MCP）iPad 同景图未取得——本轮矩阵产物只有 Duo 子页图、无 iPad 子页捕获景，不拿旧图充数；补景登记：子页景矩阵新增 iPad 备份/诊断/MCP 三页捕获，随下版固定包回填。下载：GitHub Release v1.4.0；文叔叔 https://c.wss.ink/f/seb3p2nxfv2（约 2026-12-20 19:18 CST 过期）。

## 定因矩阵与断言改判（191 固定包）

剩余红一次定因（判别矩阵，2026-12-19）：

| 红项 | 定性 | 代码层证据 | 处置 |
|---|---|---|---|
| pdf_header_* 四项（l=0.000/r=1.000/d=0.301） | 产品真红（PDF 纸面几何）+ 断言锁实现 | 同码三轮读数 0.260→0.301 漂移；落定两拍稳定抢跑（图片解码未毕）致内容高低估、纸面倍增过放大；页眉带按页高分数定带、纸面漂移即读数全漂 | 产品：落定加文档就绪门（readyState/图片 complete/字体 loaded 与尺寸稳定同立）、纸面二分收敛最小单页高；断言：页眉带改锚头像行组（相对关系） |
| pdf_todo_geo / checked_glyph / unchecked_hollow | 产品真红（同上） | rows=none 与纸面几何漂移同轮共现；行检宽度相对、纸面漂移时行组并切 | 同上产品修 |
| pdf_visual_body missing 三项 | 产品真红（同上） | OCR 缩放 min(2,7200/长边) 随纸面高漂移；文本层同集锁通过证内容在位 | 同上产品修 |
| GRIDSWIPE pin verify 超时 | 景层假红（harness 起滑落间隙错卡） | reveal 图实证错卡展开、靶卡未动；起滑右偏 dist/2=130 > 卡半宽 112 落间隙、桥选邻卡；产品 reveal/pin 机制在错卡上正常（open d=65 ratio=37） | swipe 起滑右偏钳 60（默认与 reveal10 显式值同改） |
| btn-circle-scan（前轮） | 基础设施红 | 日志 ModuleNotFoundError: numpy（系统 python3 非 venv） | 扫描改认 venv python，复证 PASS |
| md_bundle_url_kept（前轮） | 产品真红 | core 块级 image 臂只认 fileId、URL 图丢图 | 统一图片链，复证 PASS |
| export-probe 尾部簇（前轮） | 景层假红（探针总界误杀） | 阶段日志证尾部未达、主 PDF 已制成却误报 bytes=0 | 分段看门狗，复证 199s 完成 |
| pdf_bgimg_made 4 页（前轮） | 产品真红（收敛缓存） | 同渲染器改纸面页数缓存不更新、旧守卫回落基线 | 每轮重建格式化器，复证 pages=1 |

断言改判清单（锁代码/硬编值 → 锁行为，共 5 处；判据来源逐项附设计意图出处，禁止拿当前输出反推阈值）：

1. bridge-export-probe 计数锁 `N=140` 精确值 → 下限 140 + 关键项在位 + 零失败。判据来源：关键项为各线登记的 L1 决策面（线 AM 资产包 md_bundle_url_kept、线 AK 页眉几何 pdf_header_btn_diam、线 AE 待办/视觉 pdf_todo_geo/pdf_visual_body、线 AL 高亮 md_highlight、callout chip pdf_draw_callout_chip、制成面 pdf_made/pdf_bgimg_made），登记面见探针 ck 注册（MomentBridgeExportProbe*.swift）与各线报告；下限防关键面静默删项、增项不红。
2. pdf_header 页眉带 0.20h/0.30h 页高分数 → 锚头像行组。判据来源：MomentExportStyles.swift 页眉 CSS——`.moment-export-control` 与 `.moment-export-dock` 同 top:1.7812cqw、头像为 dock 首子，钮与头像同行对齐为设计本身；带宽 ±0.6×头像组高覆盖钮高（钮宽 11.7048% < 头像径，CSS 令牌可核）。
3. gridswipe btnsize 揭示宽=钮径+18 等式 → trailingInset/leadGap 各 (0,20]。判据来源：MomentHomeGridSwipe.swift `GridSwipeMetrics.make`——trailingInset 为钮到卡缘内缩、leadGap 为卡内容到钮间隙，两令牌角色即留白须存在且有界；等式锁令牌精确和、区间锁令牌角色。
4. SELFVERIFY-AVATAR 计数 6 精确值 → 下限 6 + 零失败。判据来源：MomentSimSelfVerify.swift 登记检查集（头像面 6 项），下限防删项、增项不红。
5. SELFVERIFY-EXPORT-FAIL 计数 20 精确值 → 下限 20 + 零失败。判据来源：同上（导出失败面登记集 20 项）。

保留的行为锁（审计确认非硬编）：钮径/头像径比例区间（±0.012 编辑页比例）、todo 圆径/左缘比例容差、BTN-CIRCLE 圆度与径区间、单长页 pages=1（用户裁定产品形态）、pdf_text_body 缺失集锁（格式化器内在行为、线 Y 裁定）、gridswipe 全可见发布门（相对卡面关系）。

复证口径：一次修齐后只跑一轮（定向 + 消费方景合并，full_matrix + audit 同轮）；复证仍红项若代码层证据定性为景层假红，登记假红册放行出包，产品真红才修。

一轮复证结果（50477510097，head 602b3c4d）：build success；export-probe n=140 pass=137 failed=3（仅 pdf_todo 三项，页眉四项/视觉/背景图全绿）；gridswipe 推进至阶段 11（pin/delete/multi/overdrag 全过），ghostmulti 红；matrix DUO-UNFOLDED-LAND 红。三项均代码层定性景层/基础设施假红并登记 `docs/ci-false-red-registry.md`（191 三条，期限 2026-12-26），按登记放行出包：

- pdf_todo 三项：打印 CSS 无待办覆写、同 PDF 带框/页眉精确、HTML 几何与自绘同算法全过——产品几何由构造同屏面，失败层为探针行分组量测；探针已补分组诊断 Diag。
- ghostmulti：阶段 7 慢滑入多选泄漏致阶段 11 长按变切换选；阶段 11 入口退多选已落码。
- DUO-UNFOLDED-LAND：截图全黑 + audit 跨形态陈旧文件，量测通道失效（folded GRID-COLS/RAIL-CENTER 全过）。

## 验证

- 固定包三红定因根治（定向轮 50466045988，52f115e9）：①`md_bundle_url_kept` 真红——core 块级 image 臂只认 fileId，存量 URL 图片块在单文件与资产包两出口丢图出占位；整替为块/原子/图文行共用图片链（文件→URL 白名单→占位），core 双测锁块级 URL 图与危险 URL 占位负对照。②export-probe 尾部簇红（pdf_draw_geo_*/html_bgfill_*/pdf_made bytes=0）——串行制链扩至 140 项后旧 240s 总界误杀尾部阶段且误报主 PDF 字节；改分段看门狗（总界 480s/单阶段 300s 停滞界、阶段推进决策行带 src、超时保留已制成主 PDF 字节），计数锁 135→140，FailProbe 拆册（SZ216）入构建 265 遍。③home-grid-swipe btn-circle-scan——定向轮日志定因：扫描脚本以系统 python3 运行缺 numpy 崩溃（ModuleNotFoundError），非像素红；四处扫描改认 venv python，发布门全可见落位同轮实证（靶心 y=43→140、本地扫描 pin/del 65pt 圆度全过）。④定向轮新现 export-probe 五红（pdf_bgimg_made 4 页小纸面、todo 几何三项、页眉钮径）——PDF 纸面收敛同渲染器只改纸面时页数缓存不更新，旧守卫回落基线出多页；收敛每轮重建渲染器与格式化器按新纸面重排。
- 本机整档 verify_ios.sh：ALL PASS（2026-12-19 出包时点，含 [265] 包内核对三腿：Info.plist 1.4.0/191/com.canopies.moment、FFI parity、所称机制标记串在包+退役串零命中；首轮 [265] 红为报告误列桥探针串为在包标记，改认生产串后复绿）。
- verify_rustweb：ALL PASS（dist 现构建，wasm 3,795,436 B）；verify_docs：全绿。merge gate（工作树干净+静态+文档门）PASS。
- 消费方景固定包（严格 27，CI 50477510097）：build success；export-probe n=140 pass=137 failed=3（仅 pdf_todo 三项，页眉四项/视觉/背景图/bundle 全绿）；gridswipe 推进至阶段 11（pin/delete/multi/overdrag 全过），ghostmulti 红；matrix DUO-FOLDED/RAIL-CENTER/SUBPAGE-CENTER 三绿，DUO-UNFOLDED-LAND 红。三项红均代码层定性景层/基础设施假红，登记 `docs/ci-false-red-registry.md`（期限 2026-12-26）放行，产品真红 0（定因见上节）。
- iOS CI 整轮终态：50477510097 build success；景层三项假红登记放行，不记景全绿；产品真红 0。
- Web 生产：现行戳 054ecfac12 起随合流滚动（SW 守卫与 AM Web 面随新戳部署账另记）；gaps 一红（SW 注册断言）由合入协调线定因，不阻塞 iOS 出包、Web 绿口径待其终态。
- 证据层：模拟器/CI 不等于真机；真机终判未报项见下节清单。

## 真机终判清单（191 一趟，190 遗留+本包新项合并，测完发一份日志）

190 遗留（release_1.3.9 清单未报项，191 同测）：
1. **横屏三列+平滑**：横屏首页三列、搜索胶囊贴键盘、旋转列数平滑不闪单列。日志 `HOME grid cols=3`、`cap=856 f4=0`。
2. **上推复测（线 W）**：卡片-only 笔记文末点空白建行、点尾行、回车建行各一次；一轮切九宫格。日志 `EDIT caret reveal verified` 且 caretBottom≤kbTop−41，无 `exhausted`。
3. **看门狗后台唤醒（线 W）**：后台停留 10 分钟以上回前台，无救援浮条误响；SMOKE 首帧为前台累计毫秒。
4. **面板焦点（线 S）**：链接面板点取消后焦点回编辑；斜杠插图后点色取消不丢焦点。日志 `EDIT panel focus … src=panel`。
5. **iOS 27 面**：Siri 语音调用 App Intents、Shortcuts 真机运行三意图、Foundation Models 真机可用性。
6. **Web 抖动复测（线 AG，已上线）**：Web 收键盘后上滚无抖动；点击卡片下方上推仍成立；点 SW 更新提示后复测冷启。
7. **189 顺延项**：线 X 七项手感、深色+降低透明度键盘角区、搜索久置首点与旋转手感。

191 新项：
8. **左滑圆钮（线 AJ）**：横屏网格左滑圆钮竖排、占位约三成卡宽、吸附手感与 190 一致；文本折叠卡多选+左滑无白层错位；长按进多选。
9. **子页适配（线 AI）**：备份/诊断/MCP 桥页双列目视；今日日志预览横屏页眉入栏、滚动条不压圆角、横屏返回钮连点成功。
10. **MD 文件预览（线 AL）**：多图笔记导出 MD（单文件）在「文件」App 打开不空白、第三方 MD App 显图。
11. **PDF 圆角（线 AK）**：含标题胶囊+callout+行内原子+大图卡笔记导出 PDF，与编辑页并排目视四角半径一致；日志 route=print。
12. **资产包（线 AM）**：导出资产包分享到「文件」解压显图、GitHub 网页打开显图、导入后编辑页图片可见；多选三打包形各一。
13. **图标（线 AN）**：主屏图标目视（深色/着色两档无波浪纹、无量化噪点）；公式渲染目视（MathJax 定制包，含 mhchem/color）。
14. **导出三格式真机面（线 AE 顺延）**：含卡片+callout 笔记导出 MD/PDF/HTML 各一份，分享面板发出、callout 图标居中且单行图标在位。

发回方式：一趟测完发一份日志；哪项不过直接开线根治，不过的不记通过。

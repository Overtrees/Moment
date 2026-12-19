# 1.3.9 合流账（2026-12-19，build 190）

> 状态：证据层历史记录（release 报告）· 适用端 iOS（Web 同树部署另账）· 最近核对 2026-12-19
> 结论状态：历史证据

合流树 main（出包头 b8c4b58a，线 V 合入 34987510、线 AH 合入 59c31d1d）。营销版本 1.3.9、build 190。
版本号口径：正常迭代 1.3.8→1.3.9；build 189→190 顺延。版本源单点 `rust/apps/ios/app/build-app2.d/10-tail.sh:130-131`（CFBundleShortVersionString/CFBundleVersion），出包时改此两串并随包提交。

## 合流内容

- 线 S 景真点链改齐（merge 402f035e）：产品红 1 项面板焦点重试链根治（链接面板点取消后焦点回编辑、斜杠后点色取消不丢焦点），景驱动实测帧通道与等待窗锚 120s/360s。
- 线 U 首页网格列数新公式（db73813d）：判定源改窗宽（winSize），列数 <600 单列、600–949 三列、950–1599 四列、≥1600 五列双端同值；Web 铬面阈值 700→600；容器令牌单源。
- 线 W 189 真机日志三项（2ba95e07）：键盘避让上推双层根治（空段段帧补帧+verified 后落定复检）；看门狗前台感知（后台唤醒回前台不再误响救援浮条、SMOKE 首帧剔除挂起跨度）；编辑页纯色背景角像素锁面常驻。
- 线 Z Duo 展开竖页眉入侧边栏（5d84f75e）：几何签名认领 duoUnfoldedPortrait，展开竖走 duoRail，网格三列。
- 线 AA 950 台阶平滑（22e8c194）：三列容器封顶 856、通用四列阈值 1130、Duo 展开横与 iPad 横屏形态谓词强制四列；边界卡宽连续（949→950 260→260）。
- 线 AC Duo 竖栏钮心对齐系统状态环中心线（4ac16466）：中心线令牌 railCenterFromTrailing=48 单点，像素锁 Δ=0.50 PASS。
- 线 Y 桥测四项转模拟器验（272ed196）：cycles 段界收敛 PASS 106、hashtag PASS 36、S1 export_fail_probe 20/20、export_probe 129/129。
- 线 AE 导出三格式全面排查（8d14353f+修复链）：MD 导出改标准 MD 降级面（扩展语法零残留）；callout 图标居中 Δ=0px；单行 callout 图标补齐（PDF 自绘 drawCalloutChip+MomentExportPdfDrawMd）。
- 线 AD 横屏全页面对齐+子页双列（156c06ce）：子页 ChromeView 栏形态页头钮入右栏列（钮心 48.17 Δ≤1pt）；双列谓词改判内容可用宽 ≥2×290+槽距；Web 横屏编辑/子页页头入栏、回收胶囊转圆钮、容器查询双列。
- 线 AG Web 收键盘后上滚抖动（487da3e0+6a8e2860）：reveal 仲裁单点（只认光标意图触发）。Web 已随生产戳 2b825c39a5 上线；iOS 包不含本修复（Web 侧修复）。
- 线 V 横屏网格左滑删除/置顶+长按多选（合入 34987510）：网格卡自研左滑揭示删除/置顶双钮（74×2、吸附/橡皮筋/单开互斥/滚动收起）、长按 0.45s 进多选、contextMenu 长按呈现退役；UIKit pan 仲裁桥（横向捕获/纵向放行、失败关系认滚动视图 pan）；列表左滑帧竞态修复（行帧消失只清自己写下的帧）。验证：横屏网格左滑多轮绿、竖屏左滑删除 PASS；竖屏左滑置顶景复证随包补跑（见未验项）。
- 线 AH Duo 展开竖设置双列 B（合入 59c31d1d，用户 2026-12-19 裁定 B）：联系行双列上下叠（邮箱完整显示），双列下限 290→202；Web 容器阈值同值（432/424/420）+联系行上下叠；contact_stack_scan 像素锁。

## 包内核对账

- IPA：Moment-1.3.9-190.ipa 6,109,556 B，sha256 1cfba81e2727005d1728d5367c900a3cb401105205ef5cd808f57ffe7c0fdec9。
- 包内核对 ARTIFACT [265]：CFBundleShortVersionString=1.3.9、CFBundleVersion=190、CFBundleIdentifier=com.canopies.moment；包内分项（未压缩字节）：Moment 主二进制 9,648,609、Assets.car 802,040、mathjax 615,425、语言包 lang 170,452、开屏向量 JSON 35,570/35,569、AppIntents 元数据 10,667、Info.plist 3,364。
- 本包不含：caret 高随字号、斜杠令牌撤销粒度（待裁定）、WidgetKit 扩展（签名 profile 不覆盖扩展 id）。
- 同景图：出包固定包轮次产物（见验证节）。

在包标记串：
- `HOME grid swipe axis=`
- `HOME grid swipe open`
- `HOME grid swipe settled`
- `EDIT caret reveal verified`
- `SETTINGS contact`
- `HOME grid`

零命中标记串：
- `installKbUnderlay`
- `KbUnderlay`

## 同景图账（B4，verify_docs D6 机器核对）

同景图账：网格列数与平滑 `~/workspace/your_files/grid-layout-scenes-20261218/` 与 `~/workspace/your_files/grid-smooth-20261218/`（修复后多场景效果图；修复前对照为 189 横屏二列真机日志 HOME grid w=734 cols=2 账）；Duo 展开竖页眉入栏 `~/workspace/your_files/duo-unfolded-rail-20261218/`（修复后三图；修复前对照为 CI 量测轮 safeR=0 form=inline 账）；钮心对齐 `~/workspace/your_files/rail-center-20261218/`（修复前后同景图对）；子页入栏与双列 `~/workspace/your_files/subpage-rail-20261218/` 与 `~/workspace/your_files/subpage-rail-web-20261218/`（修复前后同景图对）；导出三格式 `~/workspace/your_files/export-audit-20261218/`（修复后 HTML/MD/PDF 渲染图；修复前对照为用户实报三缺陷账）；上推与看门狗 `~/workspace/your_files/linew-20261218/`（修复后同景图）；Web 抖动 `~/workspace/your_files/kb-dismiss-jitter-20261218/`（修复后光标行像素图）；Web Safari 余项 `~/workspace/your_files/web-safari-af-20261218/`（四图）。出包固定包同景图（轮次 50435773983 scenes 产物）：kb-corner2 search/weather 浅深四景 coverage=repr-surface PASS、host=clear；editor 景角区像素门 KB-CORNER2-EDITOR PASS（生产 Diag src=editor 决策行在位、角区逐值对账备忘底色、白带为空）；launch-underlay-top 负对照按预期红（foreign=0 无外来盖层、冷启首页内容像素在场、窗底红采样成立）。matrix job 该轮 runner lost communication（基础设施），matrix 面同景图未取得，整档同景确认并入下版出包固定包；左滑揭示对照以 #1222 轮 phase1 多选/phase2 删除 PASS 产物与置顶复证（见验证节）为准。

## 验证

- 本机整档 verify_ios.sh：ALL PASS（2026-12-19 出包时点，含 [265] 包内核对三腿：Info.plist 1.3.9/190/com.canopies.moment、FFI parity 产物面复核通过、所称机制标记串在包+退役串零命中）。
- Web CI（moment-rust-web）：50435605542 success（f494206b，含线 AH Web 改动）、50440257231 success（8b9b10ec）。Web 生产部署：AH 首戳 `19c3076065`（2026-12-19，verify_live 字节层全等、天气双 key 仓外核值通过，部署树 Web 代码与 main 8b9b10ec 同树）；同日随合流滚动至现行戳 `054ecfac12`（含线 AL 导出、线 AJ 网格圆钮、existing-mix Web 骨架升格根治），各戳字节层 LIVE == ARCHIVE 全等。L1 39 探针四红定因根治（blocks 旧 toast 误过、drag_sort 视口坐标冒充帧差+落点终帧滞后、load_stock/state_resilience 高负载超时）均探针侧落定竞速、产品无恙，单跑复绿；全量 39/39 终态随现行戳 verify_live 收口（editor2 待线 AM 导出面板探针同步）。
- iOS CI 终态（头 1e8a3a68，四轮全终态）：#1220 push 50435765869——build success；scenes failure（existing-mix FAIL，定因与根治见下）；matrix failure（hinge orient landscape-left 未达方向致 GRID-COLS IPHONE-LANDSCAPE FAIL，方向未达基础设施类）。#1221 固定包 50435773983——build/scenes success，matrix failure（runner lost communication，基础设施，日志不可取）。#1222 home-list-swipe 50435777397——scenes phase1 长按多选 PASS、phase2 左滑删除 PASS、phase3 左滑置顶 FAIL（等帧超时 missing target3）；matrix failure（模拟器退化：boot 248s、截图/terminate 超时、量测 DONE 超时，基础设施）。#1223 full_matrix 50435780874——scenes existing-mix 同签名复现（同头非分叉）；matrix failure（SUBPAGE-CENTER recycle rail-missing，截图读到导航过渡帧，景侧落定等待缺失类）。四轮红定因：产品真红 0（existing-mix 与置顶两面为景/帧通道面，根治线在跑）、景驱动/景竞速 3、基础设施 3。根治已落：matrix 方向认像素回读重试（orient_retry，确认轮 50454506717 matrix success）、子页截图前等 SUBPAGE 决策行 align 落定（同轮 matrix success；首版行数判新行被 diag 轮转击穿+全角括号变量崩溃，改认末行内容后同轮绿）、search-form 横屏靶位认 railTopPad/中心线单源（确认轮 50461743215 SEARCH-FORM 7/7，靶心 (826,286) 与产品钮心逐值吻合）；existing-mix 定因完结——景期望为线X项2（正文首新原子居宿主前）之前的过期二分残留，产品行为为现行定案语义（正文在引用原子 children 保真、非吞文本），景期望已同步并加正文逐字保真断言，Web 骨架升格同病同口径根治（单测 206 绿）；一次确认轮 50441851733 scenes success（existing-block/existing-mix/linex-a 全绿，2026-12-19 终态）。置顶帧通道定因完结——阶段3 靶行 sim-many-1 排在 16 张置顶卡后屏外约 1800pt、List 细胞未挂载无帧可写，旧景恒滚回顶部永不带靶入视口（非帧竞态）；滚动锚定改目标驱动根治，复证轮 50455050531 DONELISTSWIPE pass=3（多选/删除/置顶全 PASS，pin1=1）；该轮 scenes 红于 bridge-export-probe PDF callout chip 两项（线 AK/AE 面，与置顶无关，待其线定因）。整档终态确认并入下版出包固定包。
- 出包过程两处合入缺陷已根治并入本版：workflow 场景脚本 kb-corner2-editor-off 门禁块缺 fi（1e8a3a68 补齐，bash -n 全步复核）、设置页版本字面第二源改认包内 Info.plist 单源（普查 [1] 改锁单源机制）。
- 证据层：模拟器/CI 不等于真机；真机终判未报项见下节清单。

## 真机终判清单（下版包一趟，测完发一份日志）

1. **横屏三列+平滑**：横屏首页三列、搜索胶囊贴键盘、编辑页首行不被盖；旋转列数平滑不闪单列。日志 `HOME grid cols=3`、`cap=856 f4=0`、winW 读数。
2. **左滑+多选（线 V，合入才测）**：横屏左滑出删除/置顶并触发、长按进多选、滚动不误触、点他处收起；竖屏对照。日志 `HOME grid swipe axis=` 决策行。
3. **上推复测（线 W）**：卡片-only 笔记文末点空白建行、点尾行、回车建行各一次；一轮切九宫格。日志 `EDIT caret reveal verified` 且 caretBottom≤kbTop−41，无 `exhausted` 终局行。
4. **看门狗后台唤醒（线 W）**：后台停留 10 分钟以上回前台，无救援浮条误响；日志 SMOKE 首帧为前台累计毫秒（非百万级）。
5. **面板焦点（线 S）**：链接面板点取消后焦点回编辑；斜杠插图后点色取消不丢焦点。日志 `EDIT panel focus … src=panel`、重试拍 `retry=1`。
6. **导出三格式真机面（线 AE）**：含卡片+callout（块与单行）笔记导出 MD/PDF/HTML 各一份，分享面板发出、系统文件预览/第三方 App 打开 MD 渲染逐块可见、callout 图标居中且单行图标在位。
7. **子页入栏与双列（线 AD）**：手机横屏进设置/回收页，页头钮在右栏列、钮心与首页同线；设置首页横屏双列、竖屏单列；Web 横屏子页同看一遍。
8. **展开竖双列（线 AH，合入才测）**：Duo 展开竖设置双列、联系行上下叠、邮箱完整显示。Duo 按模拟器+代码层终判口径，此项以模拟器同景图为准、真机不测。
9. **iOS 27 面**：Siri 语音调用 App Intents、Shortcuts 真机运行三意图、Foundation Models 真机可用性。
10. **Web 抖动复测（线 AG，已上线）**：Web 收键盘后上滚无抖动；点击卡片下方上推仍成立。另点一次 SW 更新提示（19:16 挂起）后复测冷启。
11. **189 顺延项**：线 X 七项手感（斜杠浏览/物化/预览点按/跨段粘贴撤销/面板保存）、深色+降低透明度键盘角区、搜索久置首点与旋转手感。

发回方式：一趟测完发一份日志；哪项不过直接开线根治，不过的不记通过。

---


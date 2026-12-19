# 线 AF：Web Safari 余项生产域交叉验证报告（2026-12-18）

> 状态：证据层线报告
> 结论状态：现行

## 口径

用户 2026-12-18 21:22 裁定：Web Safari 余项助手能验的都验掉，只留真机独有项给用户；21:23 追加：双栏以云端测试为准（用户手机测不了），双栏栏内补推失焦触发纳入本线云端复验。用户真机独有项因此只剩两项：真键盘避让手感、fir 存量并回与计时。

生产域验证路线：`verify_live --stamp 0e92fa6698 --no-l1` 字节全等（LIVE == ARCHIVE 0e92fa6698，files ok=25 bad=0，双 key 核值 matches），探针打归档 dist 本地起服（生产同款 COOP/COEP 头）；本机 Chromium 直连生产域被代理隧道拦（ERR_TUNNEL_CONNECTION_FAILED），字节全等+归档探针为既有生产域等价路线（verify_live 单源口径）。

## 逐项判读

### 1. 线 O 斜杠插图回推 + 点图换图

- `probe_keyboard_caret_visibility` ALL PASS（dist-kb-shrink/dist-typing/dist-geom-grow over=-12，geom-grow scrollY 511→745）。
- AF 景 C 真斜杠链：斜杠插入图片占位后光标 bottom=488、vvBottom=500，Diag `caret visible verified why=focus caretBottom=488 vvBottom=500 gap=12`（gap≥12 成立）。
- 点图换图：常态点图按设计不开选图器（防误触），Diag 门禁行 `card gate: image tap in normal state, picker blocked` 在场证明点按落点成立；编辑态点图片区→系统选图实换落盘由 `probe_card_menu` ③ 覆盖，本轮 CARD MENU ALL PASS。
- 判读：销账。

### 2. 线 P 方向键跨预览 + 粘贴替换后段存活

- `probe_caret_landing` ALL PASS（双栏/同栏/块级三形方向键落点、续打落光标行、粘贴替换四形后段存活）。
- 判读：销账。

### 3. 线 Q EXIF 竖图卡高

- `probe_imgcard_exif` ALL PASS：图文卡/独立图/MD 图 EXIF 与无 EXIF 盒高一致（468/668/1073），预留比 == 显示比 900/1600，MD 往返后盒高稳定。
- 判读：销账。

### 4. G–N

- G 横屏竖栏：`probe_web_landscape_rail` 首跑 FAIL 1——安全区场景搜索触发钮 right=20 未叠加刘海侧 inset（头像 right=67），竖栏列错位 47px。定因：线 AA 收轴媒体（856–1279 与 ≥1280）`right: max(20px, (100vw−cap)/2)` 后置覆盖竖栏的 `20+var(--rail-safe-right)` 叠加。修复：两档收轴值后叠加 `var(--rail-safe-right, 0px)`（非竖栏形态逐值不变）；复验见部署节。
- H 头像裁切：`probe_web_avatar_align` ALL PASS（深/浅描边组逐值）。
- K 滚动抖动：`probe_web_scroll_fling` reversals=0、p95=50、滚动期 DOM 变异有界（mut=9）；另 main 新头 487da3e0 收键盘上滚抖动根治随本次构建带出，`probe_kb_dismiss_scroll_jitter` 复验见部署节。
- L 边缘发糊：`probe_web_edge_blur_style` 首跑 FAIL 4，判读为探针期望漂移——令牌 `--inset-glass` 单源为 2 inset（顶缘高光+内描边）+外投影，三件套在位（border 1px、shadow 非 none、blur 在位），探针误锁 inset≥3。探针期望对齐令牌（2 inset+外投影层）后复验见部署节。产品边缘定界无缺口。
- M 语言间距：`probe_web_language_card_gap` ALL PASS（五卡间距全 6px、令牌单源）。
- N 点空白建行：`probe_card_blank_kb` gap=12（caretBottom=488、vvBottom=500、scrollY=243 未抵上限已达标）。
- 判读：G 修复后销账，H/K/L/M/N 销账。

### 5. 待办删除线、CJK 斜体粗体、长篇 PDF 一页

- AF 景 A：已勾待办 `text-decoration-line: line-through` + muted 色 rgb(98,98,103)，未勾无删除线 rgb(26,26,26)；截图 af-todo.png 目视删除线+压淡成立。
- AF 景 B：中文粗体 weight=700、中文斜体 fontStyle=italic；截图 af-cjk.png。
- PDF：`probe_export_pdf_roundtrip` ALL PASS（公式/图片往返不丢）；`probe_pdf_preview_fit` ALL PASS（@page 612pt 长页口径一页）。
- 判读：销账。

### 6. 双栏栏内补推失焦触发（追加项）

- AF 景 D（1920 双栏）：右栏高图（900×1600）下光标行落焦 top=895；左栏空白点失焦（active=BODY）后视口收缩 1080→760，再落焦回 ad-caret：Diag `caret visible scroll why=vv-resize delta=149 scroller=column gapAfter=12` + `caret visible verified why=vv-resize caretBottom=716 vvBottom=760 gap=45`，光标行在视口带内。失焦触发拍成立（栏内补推认 column scroller，线 P 落点根治后失焦/落焦序列可确认）。
- 边界明示：云端为合成落焦（鼠标点按），与真触摸落焦的事件串差异不在本证据内；用户 21:23 裁定以云端结果销账。
- 判读：销账（云端层）。

## 真机层证据（用户 Web 日志 2026-12-18_21_27.log）

- iPhone Safari 21:25–21:27 会话：caret visible verified 多次成立（geom-settle/vv-resize/selection 三触发，gap=12 地板守住），无 fail/error/exhausted 行；kb=0 全程，真键盘避让未被本日志覆盖（留用户项不变）。
- RESCUE 行定性：`RESCUE watchdog shown at=2026-12-18T13:24:26Z`（21:24:26 CST，本会话启动前一分钟）+ `RESCUE snapshot … afterRepair=false`，同屏 `SWUPD prompt shown ver=acbd333a1d at=19:16:02`。判读：上一会话救援条触发记录于本会话启动时回放，非本会话异常——本会话启动健康（APP start 后 SQLITE load total_ms=153、memos=10）。上一会话 21:24 救援条触发与 SW 更新提示挂起（19:16 起未应用）同账：旧 SW 壳下一次加载未在救援窗内完成而触发；建议用户点 SW 更新提示后复测冷启，救援条不再现即闭环。

## 修复与门禁

- 产品修复 1 项：base.css 两档收轴媒体搜索钮/面板 right 叠加 `--rail-safe-right`（线 AA 回归根治）；锁：`probe_web_landscape_rail` ① 安全区断言（修复前红、修复后绿，负对照即修复前归档同探针 FAIL 1）。
- 探针修复 1 项：`probe_web_edge_blur_style` 三件套期望对齐令牌单源（2 inset+外投影）。
- 顺带门禁对齐：§114 锁改认 `ensureCaretVisible(why, intent)` 新签名（main 487da3e0 仲裁单点改名后锁漂移）；§85 登记 `probe_web_safari_af`（ondemand）与 `probe_kb_dismiss_scroll_jitter`（nightly，487da3e0 带入未登记）。
- `verify_rustweb` ALL PASS。

## 部署复验

- 合入 main `4bbf4b51` + 索引再生 `3189ea60`；CI moment-rust-web 50314490729 success（首轮 50313486626 红于文档索引计数 657≠658，已再生修复）。
- 构建：dist 6.4M、wasm 3,655,360 B；新戳 `1e81d3d476`（wasm md5 前 10 位），归档 `~/workspace/moment-releases/1e81d3d476`（无 key 干净版）；staging 注入天气双 key 后部署 production（deployment 7c8cbdec），staging 用后销毁。
- `verify_live --stamp 1e81d3d476`：双 key 核值 matches、index 剥 config 逐字节全等、files ok=25 bad=0、sw VERSION 一致；探针批（landscape_rail/edge_blur/safari_af/caret_visibility/caret_landing/imgcard_exif/card_menu/kb_dismiss_scroll_jitter）全 PASS，末行 `LIVE == ARCHIVE 1e81d3d476`。
- 途中一处判读修复：`probe_kb_dismiss_scroll_jitter` 成功行缺 `ALL PASS` 词致 verify_live 误判红（探针检查本身全过），成功行对齐判据后复绿（同线 O 先例）。
- 本地新 dist 探针批（部署前）：landscape_rail ALL PASS（修复前同探针 FAIL 1，负对照成立）、edge_blur ALL PASS、safari_af AF ALL PASS、caret_visibility ALL PASS（4 checks）、caret_landing ALL PASS、imgcard_exif ALL PASS、card_menu ALL PASS、avatar_align ALL PASS、language_card_gap 6/6、scroll_fling reversals=0、card_blank_kb gap=12、export_pdf_roundtrip ALL PASS、pdf_preview_fit ALL PASS、kb_dismiss_scroll_jitter ALL PASS。
- 截图：`~/workspace/your_files/web-safari-af-20261218/`（af-todo、af-cjk、af-slash-insert、af-dual-1920）。

## 覆盖边界

- 证据层：生产域字节全等 + 归档 dist 探针（Chromium/WebKit 本机引擎）+ 用户真机 Web 日志一节。真触摸事件串、真键盘避让手感、fir 存量并回计时不在本线，留用户两项。
- 线 AD 的 Web 改动（子页入栏等）未部署；AD 部署后受影响项（G 横屏竖栏、子页形态）须复验，本报告 G 项结论以当前生产戳为准，AD 合入部署后以其报告复验账为准。
- 测试笔记：本线探针用导入夹具篇（AF待办篇/AF中文样式篇/AF斜杠插图篇/AF双栏篇），未动生产域用户数据；生产域既有测试笔记「Safari三点测试 2026-12-17」保留未删。

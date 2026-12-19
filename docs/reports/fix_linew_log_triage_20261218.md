# 线 W 收口报告：189 真机日志三项根治（2026-12-18）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-18
> 结论状态：现行

证据源：真机日志 `2026-12-18_09-48.log`（836 行）。三项分别定因、修复、验证如下。验证层级：严格 27.2 模拟器景 + CI；真机终判未报（判据见末节）。

## 项一 文末空块落焦上推钳位

### 证据
- 主路径达标两例：08:23:49、09:48:07 verified caretBottom=482、kbTop=524、target=483（gap=42≥41）。
- 未达标一例：09:48:32 文末点空白落焦空块（canvas focus -> b-fb27603d empty，含图笔记 m-0e55fc71）reveal caretBottom=844 delta=361 clamped=1 clampShort=127 targetOffset=175；其后无 verified/再 reveal 行，用户四次点画布零 reveal 行，09:48:39 merge empty，日志两次 `EDIT run layout empty segs=1`。

### 定因
空段独占游程时 `computeSegmentFrames` 的 TK2 枚举不产行片段 → segmentFrames/segmentFirstLineCenters 全缺 → `followCaret` segReady 恒假 → reveal 永不执行、光标沉键盘后、重试路无 Diag 行（日志不可判读）。次因：瞬态钳位时复检账池 20 拍≈2s 可先于内容落定耗尽；verified/reveal 行 logOnce 键含 surface+key+钳位桶，同键二次收敛被吞。

### 修复
- `computeSegmentFrames` 枚举后补帧（`MomentEditorRunLayoutFill.fillMissingSegmentFrames`）：缺帧段按段首位置取布局片段，有行片段同主路公式归属本段；空文档（空段独占游程常态，TK2 无任何片段）按文本容器内距合成帧+中心；段首在文档末以末字位置取片段、空行在末片段之下合成（不取末行帧冒充）；段首字体读单点 `segmentFont`（CR258 守卫不变）。
- Diag 终局：推滚开链（followChainSeq），logOnce 键带链序号；verified 认链曾推滚；账池耗尽记 `EDIT caret reveal exhausted … reason=clamp|geometry clampShort= caretBottom= kbTop= target= chain=` 终局行，每链恰一行不被去重吞。
- 落定复检：verified 采样在推滚落点，布局增长（空游程高钳制解除）可在其后把光标再压下约 11pt 而无触发路重裁决（模拟器实证：verified caretBottom=504 后实测 515、gap=30）。链内补一拍落定复检（独立工作槽，中间收敛拍取消 followRetryWork 不连带取消），增长则新链再推、无增长静默收口。

### 验证
- 复现景 `kb-avoid-emptytail`（修复前 CI 50204963012）：empty-segframe FAIL、verified=0，门禁红（定因复现；续打后 typed-segframe PASS，零长独占性成立）。
- 修复后 CI 50227278876：KB-AVOID-EMPTYTAIL PASS 6/6（empty-visible caretBottom=504 kbTop=546 gap=41、offset=932，落定复检补推 11pt 实证）。
- 同景图：`~/workspace/your_files/linew-20261218/sim-iphone-kb-avoid-emptytail-blank-crop.png`（标题下空段光标停键盘顶上方）。

## 项二 看门狗挂起误报

### 证据
09:21:56 后台唤醒（LANG init+BRIDGE start，无 LAUNCH），09:35:01 pending，09:48:01 回前台同秒 fired+LAUNCH 121ms 完成，SMOKE 首帧 1565098ms（含约 26 分钟挂起）。

### 定因
后台启动 `Library.init` 布防，scenePhase 初值即后台、onChange 不触发挂起钩子；后台短醒时逾期 work 记 pending 并排 +2s 复查，宽限在挂起中流逝；回前台主队列排空时逾期复查先于 scenePhase.active 钩子与 didLoad 执行 → fired。`Clock` 用 systemUptime，SMOKE 首帧/数据跨挂起计时。

### 修复
- 复查裁决纯函数单点 `watchdogRecheckDecision`（didLoad/安全模式/代际失效→drop；foregroundSince=nil→reschedule(grace)；前台宽限未满→reschedule(剩余)；宽限满且未加载→fire）；`scheduleWatchdogRecheck` 执行体收口单点，deferred 记 `RESCUE watchdog recheck deferred fg= after= src=watchdog`。
- 前台账：`watchdogSceneSuspended/Resumed` 落 foregroundSince/suspendStartUptime/suspendedAccumMs，布防时后台启动落挂起起点；`foregroundMs()` 前台累计供 markFirstFrame 与 ready，SMOKE 首帧剔除挂起跨度。
- 前台真挂死 12+2s 仍响（裁决 fire 路不变）。

### 验证
- 景 `watchdog-fg`：裁决表 6 行+计时 2 行+真钩子时序 3 行（挂起 14s 不响、回前台 3s 不响、前台真挂死 12+2s 响）共 11 PASS。CI 50227278876：WATCHDOG-FG PASS 11/11。

## 项三 编辑页纯色背景键盘角采样（锁面不修）

用户 2026-12-18 09:51 真机确认无白角，本项降级锁面：不做采样链改动。
- 景 kb-corner2-editor 备忘底色 #e8d0d4（`item.raw["bgColor"]`）；`scripts/kb_pixel_scan.py` 期望色模式（左右缘 kbTop+8/+30 采样逐通道 ±14，输出 CORNER-COLOR PASS/FAIL）；workflow 门禁：Diag src=editor 在位+whitesegs 空×2+CORNER-COLOR PASS；负对照 kb-corner2-editor-off（剥适配+清备忘层底色）须 CORNER-COLOR FAIL。
- 像素账（CI 50227278876）：左右缘 kbTop+8/+30 四采样点逐值 (232,208,212)=#e8d0d4、whitesegs=[]×2、Diag src=editor 在位，KB-CORNER2-EDITOR PASS；负对照剥适配+清底色后四点 (0,0,0) CORNER-COLOR FAIL，锁判别有效。诊断豁免不加：像素绿系角区切口直显备忘层底色，coverage=chain-opaque:front:MemoBackgroundLayerView 是采样链的真实读数，改判 repr-surface 会夸大采样通达；视觉面由像素门禁常驻锁守。同景图：`~/workspace/your_files/linew-20261218/sim-iphone-kb-corner2-editor-crop.png`。

## 门禁账
- 静态 verify_ios_static：STATIC ALL PASS（SZ216 拆分四新文件入册，遍数 251→255，锁值同批改判注血统；CR258 段首字体读单点化 census want=1）。
- CI：修复轮 dispatch 50227278876 success（四景全绿）；push 50227278794 success。迭代轮次：50204963012 复现红、50207925177 补帧首版红（空文档无片段）、50213949607 景误焦标题红、50217885557 落定增长红、50223301976 复检被连带取消红，逐轮定因见提交链。

## 真机终判点（随下版包）
1. 文末点空白落焦空块：光标停键盘顶上方（日志 `EDIT caret reveal verified` 且 caretBottom≤kbTop−41；未收敛时 exhausted 终局行可判读）。
2. 后台唤醒（通知/桥唤醒）回前台：无救援浮条误报；SMOKE 首帧毫秒为前台累计（不再含挂起跨度）。
3. 编辑页纯色背景键盘升起：键盘圆角外侧透备忘底色、无白角（用户 09:51 已确认无白角，下版复核）。

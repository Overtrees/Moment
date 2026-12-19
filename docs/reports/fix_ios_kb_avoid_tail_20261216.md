# iOS 编辑页键盘避让尾行残余根治（线 E，2026-12-16）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-16
> 结论状态：现行

随 1.3.7 覆盖包出（营销版本 1.3.7 / build 187）。分支 `fix/ios-kb-avoid-tail`，基线 `edb66471`。

## 缺陷与证据

真机 1.3.6 两场景（照片+日志 `2026-12-16_15-10.log`）：

- 场景一：大图卡+尾行文本，点尾行有上推但光标行被键盘切掉约七成。照片像素量测（3x，852pt 尺度）：键盘顶缘 478pt，目标光标行底 437pt（=478−胶囊 32−间隙 1−边距 8），实测行底约 488pt，短缺约 51pt。
- 场景二：尾行下方空白点按新建一行后完全不上推，键盘全盖光标行。
- 日志缺陷窗口（15:08:05 尾行点按、15:08:11 尾部新建块）无任何避让决策行：旧决策行在 trace 档，真机导出不可判读（Diag 缺口）。

## 定因（代码层机制证明，候选逐一证实/排除）

现行避让单点 `followCaret`（`MomentEditorViewContent.swift`，四面共用）：触发双路——光标路 `caretScrollSig`、键盘路 `kbFollowSig`；光标矩形现取 `tv.caretRect(for:)`；目标 `kbTop − (胶囊高+1+8)`；执行按 delta 直调 UIScrollView contentOffset 并钳 `[−adjInset.top, contentSize+adjInset.bottom−bounds]`。

- reveal 目标口径：按光标行矩形底现算，行高与下边距无漏算——排除。
- 键盘高入账：`noteKbFrame` 认 WillShow/WillChangeFrame 帧终值，九宫格含候选条的 frame 即真值——排除。
- 胶囊占位：目标含胶囊 32+间隙 1+边距 8——排除。
- 稳态可滚空间：尾下空间 = 焦点热区 220+底距 40+kbPad（键盘高）≫ 所需，稳态钳制不绑定——排除。
- **场景一主因（证实）**：值变触发在布局落定前执行，钳制读的 `contentSize` 滞后 SwiftUI 状态一拍。键盘升起首跟时 kbPad 底距未落定（80ms 去抖），可滚域按旧内容高钳制；kbPad 落定触发的再跟同样赶在新 contentSize 入账前，钳位残差再无触发补推。短缺量随键盘高增长：九宫格（约 374）短缺约 50–80pt，与照片 51pt 对数；模拟器全键盘（301）短缺约 7pt，回车建行后尾下空间再减一行高、短缺放大。图卡异步定高同族（几何变化后无补推触发）。
- **场景二主因（证实，双因叠加）**：①几何就绪无触发——建行后各触发路都赶在光标几何就绪前（游程目标段帧未布局、caretRect 不可信，旧存储矩形回落或被守卫吞），几何就绪后无任何触发，reveal 永不重裁决；②手动守卫误分类——`updateScrollY` 把系统揭示滚动/布局调整引起的 offset 变化一律记为手动滚动，键盘路补推被误挡。

## 修法（机制替换，不打补丁）

1. **落定补推**：四面内容高度（`onGeometryChange`，高度含 kbPad 底距）变化后以键盘路重裁决 `settleFollowCaret`。内容几何落定（kbPad 落定、图卡定高、块增删）后若光标行被遮自动补推；跟随只改 offset 不改高，无自激环。手动守卫语义不回退（用户手势滚走后键盘路仍跳过，光标路新触发仍跟随）。
2. **几何就绪重试**：followCaret 增加就绪判据（tv 在窗、position 可达、矩形有效、游程段帧就绪）；未就绪不裁决（不用旧存储矩形推滚），50ms×20 拍单飞有界重试，就绪清账。建行后 reveal 必达。
3. **手动滚动手势分类**：`updateScrollY` 只认 `isDragging/isTracking/isDecelerating` 期的位置变化为手动滚动，系统揭示滚动不再误记。
4. **边距令牌单源**：原内联常数 1+8 迁入 `duoChrome.kbCapsuleGap=1`、`caretRevealMargin=8`（行为等价），mdBar 底距同步消费。
5. **Diag L1 决策行**（2026-12-07 分级：reveal 属 L1 编辑会话决策点，只记裁决单点一行、限频去重，不记流水）：info 级 `EDIT caret reveal key= surface= reason=kb|caret dir= caretBottom= kbTop= target= delta= targetOffset= clamped= clampShort=`；跳过行 `EDIT caret reveal skip… reason=userScrolled`。旧 trace 决策行退役零残留。

## 门禁

`verify_ios.d/11-g200-g217.sh` KBAVOID 锁扩至 1..14：KBAVOID-6 计数 4→5（落定补推新增一个 keyboard-reason 调用点，机制变更同批改判）；新增 8 落定补推、9 L1 决策行（且旧 trace 行零残留）、10 尾行景登记、11 边距令牌、12 就绪重试、13 手势分类、14 钳位复检。负对照：删落定补推/令牌后 KBAVOID-8/11 如期转红。

修法补记（首跑实测后）：落定补推触发与 UIScrollView contentSize 入账的先后不由本层保证，首跑 enter 面 offset 恰停旧 maxY=459、残差未收敛。故钳位发生时排 100ms 钳位残差复检（与就绪重试同账池 20 拍有界、手势滚动中放弃），reveal 收敛到目标或账池耗尽；就绪重试改为在途单飞防多触发烧账。修复后首跑 enter gap=40 收敛。

## 模拟器验证（iOS 27.2，Actions）

景 `kb-avoid-tail`：11 填充段+尾行末行，真点尾行→回车建行→续打→真点中间行→程序化滚走后打字（手动守卫）→尾部空白真点建行→斜杠面板开合；每面量 `gap=kbTop−rowBottom`，判据 gap≥39 且 rowTop≥120，并记钳制账（contentH/boundsH/adjB/offset/maxY/kbPad/kbHeight/kbTopUI）。

- 修复前（基线 `edb66471`+景，run 49749412184，设备 boundsH=874、键盘高 328、kbTop=546）：tap 面 FAIL gap=−28（rowBottom=574，目标 505；offset=431 恰为 kbPad 落定前旧 maxY，clampShort=70，41−70≈−28 对数闭合，场景一复现）；enter/typing/mid/guard/panel PASS（enter 时键盘已升起、kbPad 已落定，钳制读落定值，修复前后同绿属预期）；blank 面当时几何过弱（新行天然可见）PASS，未测到场景二，已加强几何重跑（见下）。
- 修复后首跑（run 49749417996）：tap gap=41 PASS（offset 501）、enter gap=40 PASS、typing 40、guard 145、blank 89、panel 83；mid 面点按未落（midtapped ok=0，景健壮性面，已加滚定发布+真点重试）；回归 `kb-avoid` tap 面点按未落（坐标发布后滚动恢复晚落位，景面，已修滚定发布+重试）。
- 加强重跑终局（提交 `c02d43b0`）：复刻 run 49754315483——tap FAIL gap=−28（同上）、**blank FAIL gap=9**（rowBottom=536、目标 505，offset=542、所需 573，残差 31≈短缺 32，场景二复现：建行后 reveal 按就绪前几何裁决、就绪后无触发）；修复 run 49754322856 **success**——kb-avoid-tail 7/7：tap gap=41、enter 40、typing 40、mid 153（midtapped ok=1）、guard 40、**blank gap=40（offset=573 恰达所需，场景二收敛）**、panel 40；回归 kb-avoid 4/4（tap/typing gap=41、noovershoot 双 PASS）。push 事件 run 49754300009 为同提交重复跑，排队约 15 分钟后被取消（job steps=0、无日志产物，未执行任何步），非景面非产品面。
- primary 编译：run 49754322856 arm64-sim 构建步成功（本 VM 无 swiftc，Actions sim 构建承担 primary 真编译账）。定向门禁：KBAVOID 锁本地独立跑 `KBAVOID OK`（1..14）；负对照抹除钳位复检后 KBAVOID-14 如期转红。
- 视觉证据处置：本分支基线含启动盖层缺陷，模拟器截屏内容区全为纯页底色、视觉证据不成立（几何量测数字由 tv 现取、不受盖层影响，仍成立）；盖层基线图已撤下不用。修复前证据以用户真机照片（2026-12-16 15:09 两张）为准。**合流后重拍清单（出包前必须交付）**：D+E 合入 main 后在修复基线重跑 kb-avoid-tail 景重拍同景图——场景一尾行点按、场景二尾部空白建行，修复后图须见光标行完整位于键盘顶缘之上并放大判读，图放 `~/workspace/your_files/kb-avoid-tail-20261216/`。

模拟器层级说明：模拟器为全键盘（高 328），真机九宫格约 374，短缺量级随键盘高增长；模拟器判据锁终局间距行为，真机九宫格量级由机制对数+真机终判确认。图卡以高填充段几何等价复刻，未单独复刻真图卡异步定高景（落定补推触发覆盖定高路径）。

## Web 同族审计（只读，未落改）

夹具模式（真桥 JS+真 CSS，fake visualViewport 覆盖式键盘，393×852）：

- A 点尾行+键盘升起（高 374）：gap=12 PASS。Web 在 rAF 内先写 `--mn-kb-h` 再 `getClientRects` 强制同步布局，钳制读落定值——iOS 的钳制陈旧机制在 Web 不成立。
- C 图卡异步定高（键盘在位时上方图块 +180）：光标被顶至 gap=−168 且无补推，续打（selectionchange）后恢复 gap=12。**同族残余成立**：几何落定无补推触发（触发面只有 focus/vv resize/selectionchange）；图卡图片无 aspect-ratio 预留（仅 link-card cover 有 2.4/1）。建议（不在本线落改）：内容 ResizeObserver→键盘在位时 `requestCaretVisible('geom-settle')`，或图卡预留宽高比。
- B 回车建行：夹具模式无 Rust 模型、回车不建块，证据受限；代码层回车/尾部建行经 Rust 改 DOM 后 selectionchange 在新 DOM 上触发、rAF 内强制布局读落定值，场景二的就绪缺口在 Web 不成立（定高残余除外）。

## 真机核查点（终判归用户）

三路各看 `EDIT caret reveal` info 行对账：点已有尾行、尾行下方空白点按建行、回车建行——终局 `caretBottom ≤ kbTop−41`（手机档）、`clamped=0`；若仍短缺，`clampShort` 给出钳位差额。

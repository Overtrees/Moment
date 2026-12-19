# iOS 原子面板按钮溢出根治（线H，2026-12-15）


> 状态：证据层历史记录（修复报告）· 适用端 iOS/Web · 最近核对 2026-12-15
> 结论状态：现行

用户真机报障（1.3.0/180）：Callout 原子编辑面板取消/保存按钮约一半溢出面板圆角底缘。照片深色、键盘未升起、锚行（callout 原子行）靠下。

## 定因（四断点同族）

1. **翻转阈值低于内容所需高**：slashLayer 翻转判据 `belowSpace < 160`，callout 面板内容自然高约 246、锚下可用约 210 时不翻，帧高封顶 maxH=210，内容超帧约 36，按钮行半溢底缘（照片量测：面板底约 832pt、按钮底约 843pt、屏高 852）。
2. **正文框弹性撑高抢高**：TextEditor `minHeight: 72` 无上限，照片实测框高约 112，与帧高封顶抢高把按钮顶出框。
3. **三面板共用高度账**：斜杠列表/链接表单/原子面板共用 `slashPanelH`，前一面板陈旧值定新面板帧高与锚定 h。
4. **玻璃分支无裁剪**：OverlayCard iOS 26 glassEffect 分支无 clipShape（回退分支有），超帧内容直接呈现于卡面外。

## 根治（机制单源）

- 高度账分离：`atomPanelH`/`linkPanelH`/`slashPanelH` 各自实测+构成估高（atomEstimateH 与布局同账：内距 24+标题 20+正文框 96+按钮 44+行距，chip 型 +42、link 型 +50）。
- 按钮行钉底：原子/链接面板滚动区只含标题/chip/URL/正文（链接：标题/输入/错误行），按钮行在滚动区外；限高时滚动区收缩、按钮恒在框内可点。所需高 = 滚动内容自然高 + 按钮账 78（44+10+24）回写，封顶不测帧高、空间恢复可长回。
- 正文框定高 96，长草稿框内自滚，面板高账确定。
- 翻转判据：原子/链接面板认内容所需高 hRaw（下方放不下且上方更宽裕即上翻）；斜杠列表保 160 阈值（可内滚、输入行可视优先，2026-12-08 裁定不变）。
- OverlayCard 玻璃分支补 clipShape（Capsule/圆角矩形），与回退分支同规。
- Diag：面板出现记 `EDIT atom panel layout type/maxH/contentH`；面板/按钮行帧量测通道（模型非 @Published 字段）供景断言。

## 覆盖

- 模拟器景 `atom-panel`：锚行压下半屏，callout（深色+长草稿复刻照片）/quote（浅色）/codeBlock/formula/mathBlock/heading/todo/link/bold/footnote 十型逐型开面板，断言按钮底 ≤ 面板底−10、面板不越屏底、按钮高 ≥40，workflow verdict 10/10，snap 截图判读。
- 静态锁 PANELBTN-1..7 入 verify_ios.d/11-g200-g217.sh（账分离/钉底/定高/翻转所需高/玻璃裁剪/景登记/共用账负对照）。
- Web 同族实测审计另线（结果见交付汇报）。

## 未验

Swift 编译/整档 verify_ios/模拟器实跑留合流 Actions 严格 27.2 audit（targets 含 atom-panel）；真机终判归用户（callout 下半屏开面板双钮在框内、键盘升起/收起、长草稿）。

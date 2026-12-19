# iOS 半透明充能长条去除（线E，2026-12-15）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-15
> 结论状态：现行

用户真机报障（1.3.0/180）：/插入引用原子块在行首后偶发灰色半透明胶囊长条包裹整行，续打文本溢出长条，约 1 秒后长条跳动包裹文本。裁定：长条去除。

## 定因

长条 = RunRow 按压充能带（任务34 拾起充能反馈），非编辑面层/原子面：
- 色值实证：照片底 (115,127,115) → 长条 (128,138,127)，白 alpha≈0.093，恰 T.pressBg 深档白 0.09（MomentTokens.swift:208）；编辑页 pressBg 唯一填充消费面为 MomentEditorRunRow 充能带。mdFaceBg 深档为 202024/0.84（暗面，与原子胶囊同族），排除编辑面层。
- 偶发：pressingId 孤儿。引擎 shouldReceive 只在认领时查武装（未编辑才认领），arm 延迟 150ms 内点按落焦进编辑态仍 arm；终局 pressEnd 回调若随层级重组丢失，pressingId 残留，充能带在编辑/打字期常驻。
- 约 1 秒跳动：充能带几何认 segmentFrames/segmentBoxes（协调器普通字段，非 Published），SwiftUI body 不随打字逐字重演算，待保存/发布拍才重算宽度——文本先溢出、长条后跳包。

## 处置

- 去除 RunRow 充能长条渲染 + chargeInsets 几何函数（-107 行）；拾起反馈归快照浮层+触感，BlockRow brightness 按压面、原子胶囊面、MD 编辑面层、选中描边均保留。pressBg 令牌保留（RowPressStyle 按钮按下态消费）。
- arm 双守卫防孤儿源：DragPressEngine.scheduleArm 时刻复检 row.enabled()（disarmed-at-arm 取消会话）；EditorModel.pressArm 编辑中段恒拒（Diag 记 skip）。
- 断言：EDITBAR-1..6 新增；MD41-8 改判长条零残留；RD253-53 pressingId 消费面改指 BlockRow。
- 模拟器景 edit-bar：五型胶囊（引用/提示/代码/公式/数学）行首插入→面板保存→置孤儿 pressingId→续打长无空格文本，断言段帧不越容器宽/已换行/段落无编辑面层，截图判读无长条；workflow audit PASS 5/5 门。

## Web 同族审计

Web 按压充能为 .mn-pressing filter brightness（editor.css:308，单元自身变暗、无几何长条面），clearPress 单点摘类（drag.js:730）；无 pressBg 长条形态，不去除。真机 Safari 终判归用户。

## 未验

Swift 编译/模拟器 edit-bar 实跑/真机终判留主线 Actions 严格 27.2 与用户。

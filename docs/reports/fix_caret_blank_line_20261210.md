# 空白行光标变短修复（2026-12-10）

状态：证据 · 已修复，分支 fix/caret-blank-line，未合 main；卡块冻结未触；真机终判未报。
> 结论状态：已被 docs/reports/fix_ios_caret_align_enter_20261214.md 取代

## 定因

用户真机实报：光标在空白行时蓝色竖条变短。空段落段落样式被
`RunStyle.paragraphStyle` 钳制行高至 `emptyParagraphLineHeight=10`
（标题留白根治，收间距），系统光标随行片段同钳成约 10pt 短竖条；
非空段原生光标确切量测 108px/3x=36.0pt（iPhone 18 Pro、iOS 27.2、正文 16pt、段行高倍数 1.75，super.caretRect 直通）；首修只取字体行高量得 60px=20.0pt、只取行盒量得 102px=34.0pt，均短于原生 36.0pt。
原注释明写「落焦空段光标随钳制行高」，即缺陷面。

## 修复

间距钳制与光标呈现解耦：`EditorTextView.caretRect` 仅在光标落
空段落段时，按 `ceil(Marks.baseFont(for:).lineHeight * Marks.rhythmMultiple(for:)) + 2` 展开居中（+2 为原生光标超出取整行盒的实测差）；
非空段恒原生直通，不恢复恒 20pt 固定高（用户 2026-12-08 裁定）。
段账经 `runCoordinator.runMap.locate` 单点判定，不自算偏移。

## 验证

- 静态锁 RD253-60（空段判定+字体行高派生+恒高负对照），
  RD253 组 SELECT PASS；RD253-37 caretRect 缺席锁改判注血统。
- verify_docs 全绿；全模块 swift-frontend typecheck（211 文件，
  MOMENT_BRIDGE_TESTS）exit 0、零 error。
- Actions 严格 27.2 模拟器量测（iPhone 18 Pro、3x，run
  48503342182 success，Xcode/SDK 27.2）：字体 16pt、
  lineHeight 19.0938、倍数 1.75；非空正文原生光标
  108px=36.0pt，空行修复后同为 108px=36.0pt，逐像素
  等高。原点不取整时跨格渲染 111px=37.0pt，已取整根治。
  截图 ~/workspace/your_files/caret-verify/。真机终判未报。

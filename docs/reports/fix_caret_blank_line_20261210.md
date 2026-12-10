# 空白行光标变短修复（2026-12-10）

状态：证据 · 已修复，分支 fix/caret-blank-line，未合 main；卡块冻结未触；真机终判未报。

## 定因

用户真机实报：光标在空白行时蓝色竖条变短。空段落段落样式被
`RunStyle.paragraphStyle` 钳制行高至 `emptyParagraphLineHeight=10`
（标题留白根治，收间距），系统光标随行片段同钳成约 10pt 短竖条；
非空段光标为行盒高（正文 16pt 字体行高约 20pt × 段行高倍数 1.75 ≈ 35pt，用户复核指认原生约 34pt；首修只取字体行高，模拟器量测 60px/3x=20pt，仍短于原生）。
原注释明写「落焦空段光标随钳制行高」，即缺陷面。

## 修复

间距钳制与光标呈现解耦：`EditorTextView.caretRect` 仅在光标落
空段落段时，按该段行盒高 `Marks.baseFont(for:).lineHeight * Marks.rhythmMultiple(for:)` 展开居中；
非空段恒原生直通，不恢复恒 20pt 固定高（用户 2026-12-08 裁定）。
段账经 `runCoordinator.runMap.locate` 单点判定，不自算偏移。

## 验证

- 静态锁 RD253-60（空段判定+字体行高派生+恒高负对照），
  RD253 组 SELECT PASS；RD253-37 caretRect 缺席锁改判注血统。
- verify_docs 全绿；全模块 swift-frontend typecheck（211 文件，
  MOMENT_BRIDGE_TESTS）exit 0、零 error。
- 分支已推远端触发 Actions 模拟器；截图量测未取得（通用截图
  无空白行落焦场景，量测归 simshots harness/真机），真机终判
  未报。

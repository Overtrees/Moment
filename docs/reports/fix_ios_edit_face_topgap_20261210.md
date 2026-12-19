# 编辑面顶距两态同账（2026-12-10）

状态：证据 · 已修复合流，真机终判未报。
> 结论状态：现行

定因：预览态有面块为独立行单元，面顶距上行字形实测 17.7pt（行间热区 6 + 热区底距 6 + 上行单元底内距 2，行盒底起算 14）；编辑态有面段并入游程，段间只有 gap 6，面顶距上行字形实测 8.3pt（任务口径 9–10pt），样式条贴上行。像素差 9.4（含边框取整），账差取 9。

修复：RunStyle.faceRowGapExtra = 9 单点，非首段有面段（公式/代码/引用/callout 四型同面）paragraphStyle spacingBefore 补差；首段行间账由容器热区承载不补。锁 MD41-9。

验证：verify_ios_select 264 组 MD41-1..9 PASS；Actions 严格 27.2 code-chain 四景截图量测（面顶距上行字形两态对照）见提交后 run。

终局量测（run 48535864963 success，Xcode/SDK 27.2，code-chain 两景像素量测）：预览面顶距上行字形底 17.7pt，编辑态 17.3pt，差 0.4pt（边框像素取整内）；修复前编辑态 8.3pt。截图 ~/workspace/your_files/face-topgap/。

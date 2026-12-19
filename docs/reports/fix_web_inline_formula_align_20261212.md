# Web 行内公式垂直对齐根治（2026-12-12）

状态：证据 · 分支 fix/web-inline-formula-align 待合流；卡块冻结未触；真机 Safari 终判未报。
> 结论状态：现行

## 实报与定因

用户真机图（生产域《阳台小花园手记》）：行内公式 pill「h = 12 cm」整体上抬，字形基线高于同行正文、pill 顶侵入上一行高亮区。

根因 proven：`.math-inline` 为 `display:inline-block` 且带 `overflow-x:auto`（长式内滚，任务22）。CSS 规范下 inline-block 的 overflow 非 visible 时，基线退化为底边距边——整面底边落在正文基线上，字形随之抬高。面规则 `.math-inline.mn-formula-face` 的 `vertical-align:baseline` 只认这个退化基线，救不回字形基线。引用/callout/短代码原子面无 overflow，基线正常，无同病（静态量测原子面底在基线下 9.6px）。

双引擎静态量测（16px/1.75 正文、面令牌 pad 6/8/1、字号 0.92em，strut 零高盒顶=正文基线）：

| 形态 | 面底−基线 | 字形顶差 | 段高 |
|---|---|---|---|
| 现行 inline-block+overflow | 0.0px（Chromium/WebKit 同） | 高 1–2px | 29px |
| overflow:visible | +2.0/+3.0px | 基准 | 28px |
| inline-flex+align-items:baseline | +2.0/+3.0px（与 visible 逐值一致） | 基准 | 28px |
| 分数式现行 | 0.0px | — | 34.2px（多撑 5.2px） |
| 分数式 inline-flex | +2.0/+3.0px | 基准 | 28px |

## 修复

基面单点整替机制：`.math-inline` 改 `display:inline-flex; align-items:baseline`——flex 容器基线认首个 flex 项（math 本体）基线，长式横滚保留（量测 scrollWidth 660 > clientWidth 338 不变）；面规则删 `display/vertical-align` 覆写，机制单源不双账。flex 项高只认 math 内容高（面高缩至 20px、光学内距账失效），面规则以令牌 `min-height: 行高×1em+上下内距+边框` 保面高 25.7px——保高向下生长、字形基线不动，墨迹顶距 6.5/底距 7.7px 恢复光学居中账（双引擎同值）。错误态 code.math-source 同为 flex 项同口径。iOS 行内公式面为属性串附件按基线排版，无此退化，口径本就一致。

## 断言

`tests/probe_substitute.mjs` 补行为断言：普通式/分数式面底落基线下 5–10px 且面高 24–28px（病签名≈0 为负对照）、长式横滚保留、页面不横溢、深色同口径；夹具新增 h=12cm/分数/长式三段。

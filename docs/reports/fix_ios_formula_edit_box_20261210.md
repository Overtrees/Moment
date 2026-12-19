# iOS 公式块类编辑框样式根治（2026-12-10）

状态：证据 · 已修复合入 main；真机终判未报。
> 结论状态：现行

用户实报：iOS 公式块类编辑框上下间距留白、随文本动态包裹、圆角等细节没处理好。

## 定因（模拟器逐型实证，基线 main 97d5bb87）

Revyl 模拟器逐型进编辑态量测：

- 公式：有面但逐片段绘制被片段帧裁切——顶角方、面高随光标行变、光标在内容行时闭合 `$$` 落在面外；面宽随文本（约 50pt）左缘阶梯。
- 代码/引用/callout（MD 源码段）：编辑态无面裸源码，与预览面/Web 编辑面（md-edit-code/quote/callout 同 MdFace 面）分叉。
- 真型引用/callout 有面，但面宽只随正文，正文短于 callout 标题时标题溢出面外；公式行高走正文 1.75，面内上下留白虚胖（Web 面内 1.6）。

## 机制整替

- 面分类/几何单源 `RunStyle.editFace`（MomentEditorRunMap）：真型引用/callout 与 MD 公式/代码围栏/引用/callout 四型同规格——padV（引用 `mdFaceQuotePadV` 10、余 `mdFacePadV` 12）、文起点（引用 17、余 `mdFacePadH` 14）、右内距 14、行高 1.6、填充/描边（callout 淡色面去描边）。MD 判定按源码前缀，与 Web `md_edit_cls` 呈现兜底同口径，空骨架打字中途面不跳变；回车分类判定不动。
- 整段一层绘制：布局面 `layoutFaceLayers`（MomentEditorRunLayout）以段帧 + 面规格派生面矩形，CALayer 置 tv.layer 最底层（字形之下），宽随文本最大右缘 + 右内距封顶容器、真型 callout 标题保宽、圆角 `mdFaceRadius` 恒四角、引用引号标为面子层。逐片段绘面（drawFace/faceRect/facePath）整段退役，片段只绘列表标记；拾起快照面层先行合成。
- 间距账同源：topPad/bottomPad/缩进/行高全经面规格，单块行（代码块）纵内距改引令牌；深浅外观入布局签名，切换重绘面色。Diag 首达记行 `EDIT run face kind= w= h=`。

## 验证

- 静态锁 MD41-1..4 新增、MD40-2 改判注血统（verify_ios.d/11）。
- Revyl 云构建 + 模拟器逐型编辑态复验（见收口回报截图/量测）。
- 真机终判归用户；Web 未改（同值基准）。

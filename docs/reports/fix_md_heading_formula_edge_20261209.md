# 尾巴4：多行 heading 编辑态不放大 + 公式与链接同段不渲染（2026-12-09）


状态：证据 · 多行 heading 放大+公式链接同段，第六合流随 1.0.0 合入；真机终判未报。
分支 `fix/md-heading-formula-edge`，基于 main `71f7e02c`。卡块零触碰。
> 结论状态：现行

## 定因

1. **多行 heading**：`md_classify` 只给整段 kind，多行混合段
   （`# 标题\n正文`）classify=Rich、预览解析树却有 Heading 块。
   Web 编辑涂装只按整段 kind 加 `md-edit-heading`，iOS
   `mdBodyPaints` 只在整段 kind=heading 时放大——标题行编辑态
   不放大、提交预览才放大，几何跳变。引用内标题、setext 同病。
2. **公式+链接同段**：分离同段（`$a+b$ [链接](…)` 双序）原
   解析正常；真缺陷是结构上下文盲——`split_math` 全文预切分
   先于行内结构，公式落在链接文本/粗体/HTML 链接内时把结构
   撕成字面（`[公式 $a+b$](…)` 链接散架、`**粗 $a+b$**`
   星号字面、`<a …>$a+b$</a>` 公式字面）。

## 根治（机制整替）

- core `MdBlock::Heading` 带源区间 `start/end/body_start/
  body_end`（全文字符偏移，ATX/setext/引用/callout/列表/
  脚注递归同坐标系），编辑涂装以解析树为真值逐行定位，
  不再靠整段 classify 猜标题行。
- Web `heading_spans` 递归收集 Heading 区间，
  `md_source_painted_html` 标题行整行包
  `.md-heading-line.md-heading-hN`（字号令牌与预览同源，
  H5/H6 对齐 iOS 13/11），骨架（`#` 前缀/闭合尾/setext
  下划线/引用前缀）零宽弱化；classify=None（纯 setext
  不进预览）不涂，防两态反向分叉。
- iOS `EditorModel.mdHeadingSpans` 经既有 FFI `mdParseJson`
  读 Heading 源区间（无新 FFI、checksum 不动），
  `mdBodyPaints` 按区间放大标题正文（26/21/18/17/13/11），
  quote 涂装扣除标题区防因子叠乘；骨架区间合并防双涂。
- 公式改行内解析结构优先 token：`mathml::scan_math_at`
  单点文法（`split_math` 共用），链接目标/alt/代码/裸链接
  先整体消费，链接文本/粗斜体/HTML 子段递归成式；不成式
  整对字面跳过、内文仍解析结构（价格句口径不变）；
  stash 类标签（s/del/mark/sup/sub）内公式保持字面。
  相邻 Text 段归一合并（两处旧断言锁碎段形已改判注血统）。

## 断言（锁行为 + 负对照）

- core `heading_src_ranges_contract`：多行 ATX、非首行+
  闭合 `#`、setext、引用内标题区间逐字；围栏/列表项/
  缩进代码/`#无空格` 负对照零 Heading。
- core `math_link_structural_boundary`：分离双序、链接
  文本内、粗体内、HTML 链接内成式；链接目标含 `$x$`、
  图片 alt、代码段、价格句、删除 stash 负对照字面。
- Web `heading_paint_tests::multiline_heading_line_painted`：
  多行 H1/非首行 H2/引用内/setext 涂装在位，围栏/列表项/
  纯 setext 负对照零涂装。
- 探针 `probe_md_bistate` 尾巴4 三断言：多行段预览 H1、
  公式链接同段双渲染（MathML×2+链接×2、$ 字面零残留）、
  编辑态标题行与预览同字号/行高（容差 0.6/1.5px）。

## 实测（分层，不互相冒充）

- core：`cargo test -p moment-core --lib` 188 passed。
- Web 单测：`heading_paint` 1 passed（bin test 编译含
  32 条存量 warning，非本批）。
- iOS Swift primary 真编译（build-app2 同款参数）：
  `MomentEditorInline.swift`、`MomentEditorModelMd.swift`
  各 1 遍零 error。行数 959 / 998，未超 1000。
- Revyl 模拟器（iPhone 18 Pro Max / iOS 27.0，云构建
  `remote-602bd492`，FFI 由 recipe 现编 aarch64-apple-ios-sim，
  非陈旧产物）：两项 PASS——多行段编辑态标题保持大字粗体、
  正文行常号（截图见 Revyl agent run 1281bf5a）；公式链接
  同段预览双式成式、链接蓝下划线、$ 零残留。保留意见：
  截图不能证明内部块结构（单步键入、无块间距为旁证）。
- Web 探针 `probe_md_bistate` 本机构建中（多线构建串行
  等待），结果以提交后汇报为准；真机终判未报。

## 遗留

- 非首行 heading 的块边距（预览 heading margin vs 混合段
  通用框）未量测：本批锁字号/行高/骨架，边距差待探针
  数字后定档，不得记全几何零跳变。
- 打字新生的标题行下次进入编辑态才重涂（既有登记边界）。
- 真机终判未报。

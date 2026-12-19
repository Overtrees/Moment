# Web 插入样式/原子块后光标跳上行行首根治（线 T，2026-12-14）

> 状态：证据层历史记录（修复报告）· 适用端 Web · 最近核对 2026-12-15
> 结论状态：现行

状态：已落码+探针实证，未合 main（收尾线吸收）；真机终判未报。

## 症状与日志证据

用户 21:32 真机报：Web 插入样式块/原子块后光标在上行/上两行跳到行首显示。
日志 `2026-12-14_21_40.log` 多次 `focus boundary bid=… off=8/11/4/0`
（inline atom insert / slash head atom insert / focus req 后）。

## 根因

逻辑落点（bid+偏移）与续打落点一直正确，错的是光标几何锚：
`rangePoint` 把面后落点停在 ce=false 原子 span 后的元素边界
`[parent, idx+1]`，该端点无几何锚（Chromium range rect 0,0 实测），
WebKit 把光标绘到上行/上两行行首。与骨架锚
`caretAnchorAfterSkel`（fix_heading_caret_jump）同族，当时只修骨架面。

## 扩大审计（全部插入路径 × 全部落点）

全部落点汇入单点：斜杠全型/工具栏（同 slash 分流）/面板保存
（atomEdit dom_set）/撤销恢复/粘贴智能前缀均经
`focus_req|dom_set → __mnFocusAtMount|__mnSetHtml → rangePoint`。
同族元素边界落点逐处统一文本锚：

| 落点 | 旧形态 | 修复 |
|---|---|---|
| 原子面后/面前（rangePoint 钳制、空文原子、末文本原子） | `[parent, idx±1]` | `caretAnchorAfterEl/BeforeEl` |
| 标记面尾（mark/code/strong/em/s/a） | `[parent, idx+1]` | `caretAnchorAfterEl(outer)` |
| BR 两侧 | `[parent, idx/idx+1]` | Before/AfterEl |
| 空段 | `[el, 0]` | 零宽文本锚 |
| 删整选原子原位（deleteSelectedAtom） | `[parent, idx]` | 认紧邻节点落锚 |
| 段首/段尾（setCaretEdge） | selectNodeContents 折叠边界 | rangePoint 文本锚 |
| 粘贴尾为 BR（mdInsertTextRange） | setStartAfter(br) | `caretAnchorAfterEl` |
| 链接空宿段兜底 | `[el, 0]` | 零宽文本锚 |

锚机制：紧邻文本节点首/尾即锚（涂装尾零宽锚在场正是它）；
紧邻为元素/无兄弟就地建零宽锚，绝不越过相邻面找文本。
零宽锚不入坐标真值（mdTextUpto/normalize 剥除口径同骨架锚）。

## 验证

- 复现（生产归档戳 1b883a6a6b）：中段有文/空段插入引用，
  caret bid 正确但 rect={0,0}，几何断言 FAIL。
- 修复后本地 dist（wasm 3,539,160 B）探针
  `tests/probe_insert_caret_multiline.mjs` 矩阵 ALL PASS：
  中段有文/空段 × quote/callout/codeBlock/formula/mathBlock/
  heading1/todo/bulletList（面板保存后）、行内六型
  bold/italic/highlight/hashtag/code/strikethrough、
  段首/段中 × quote/callout/bold/divider、撤销/重做恢复、
  多行粘贴；每例断言光标 rect 在目标段行内 + 续打标记落同段。
- 静态锁 verify_rustweb §111（锚单点+元素边界零残留+探针入册），
  探针入 l1_manifest nightly。整档 verify 靠合流。

## 未闭

- 真机 Safari 光标视觉终判未报（Chromium rect 几何实证层）。
- 工具栏入口与斜杠同分流单点，未单独真点击工具栏钮。

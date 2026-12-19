# fix_web_caret_cover_text（2026-12-14 线 V）

> 状态：证据层历史记录（修复报告）· 适用端 Web · 最近核对 2026-12-15
> 结论状态：已被 docs/reports/fix_web_head_atom_caret_cover_20261215.md 取代

用户 21:39 真机图：Web 空行行首 /插入引用块→面板保存→同行续打 h，
蓝色光标约两倍行高、压在 h 上。日志 21:32:39 slash head atom insert
quote、focus boundary off=4、dom set @4。

## 根因

面板保存后 Rust 以 caret=原子 plain 长（4）经 dom_set/__mnFocus 复位，
`rangePoint` 原子分支把落点钳到原子 span 后的**元素边界**
`[parent, idx+1]`。涂装 HTML 尾部已有 ZWSP 锚文本节点却未被用。
元素边界选区无几何锚（WebKit 实测 getClientRects=[]，与骨架
caretAnchorAfterSkel 同病），真机 Safari 按含原子 inline-block 面的
行盒绘光标——过高、压续打首字。生产归档（1b883a6a6b）真序列实证：
保存后 anchorType=1(DIV) off=1 nRects=0；桌面 WebKit 打 h 后自行
归一进文本节点（h=22），Safari 保留边界亲和绘高光标。

## 根治

`selection.js` 锚点单点扩围：`caretAnchorAfterEl/caretAnchorBeforeEl`
恒锚紧邻文本节点（ZWSP 尾锚/续打正文），紧邻元素或无兄弟建 ZWSP
锚（偏移/读回剥锚既有口径），不越相邻元素找文本。
`rangePoint` 原子两侧、标记面尾、空文原子、`<br>` 两侧、末文本原子
回退全部改锚，元素边界落点零残留。同病三处一并：删整选原子落点
（apply.js）、标记种子后落点（apply.js）、段首/段尾落焦面缘
（core.js setCaretEdge）。骨架锚 caretAnchorAfterSkel 改走同单点
（紧邻语义收紧：不再越元素找文本）。

## 审计表（同行原子续打全型，夹具量测）

quote/callout/code/formula/math/heading1/todo/bullet/number 九型：
元素边界矩形数 0（缺陷形态）；ZWSP 锚/h 前/h 后光标高恒 22
=普通文本，落字间不盖字。标记面（mark/code/strong 等）尾、
空文原子（divider/image/gallery）、`<br>` 两侧同机制同治。

## 验证

- `tests/probe_caret_cover_text.mjs` 真实样式表夹具逐型逐落点 PASS，
  截图 ~/workspace/your_files/web-caret-cover/caret-fixture.png。
- `tests/probe_caret_cover_seq.mjs` 真序列（/引用→面板 Enter→逐字 h）：
  修复前生产归档保存后 anchorType=1(DIV) nRects=0；修复后自建 dist
  保存后锚 ZWSP 文本节点 nRects=1 h=22 left=118（原子右缘 114+外距），
  h/hh 后 h=22 落字后，PASS。截图 seq-after-save/seq-after-h.png
  （~/workspace/your_files/web-caret-cover/）。面板打开拍选区仍元素
  边界（textarea 聚焦、光标不可见），保存拍已锚定。
- verify_rustweb §111 静态锁（锚单点+元素边界零残留+探针入册），
  两探针入 l1_manifest nightly。

## 未闭

真机 Safari 终判未报；整档 verify/verify_live 靠合流串行。
与线 T（光标跳上行行首，落点行错）同族不同病，本线只治几何锚。

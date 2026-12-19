# fix_web_head_atom_caret_cover（2026-12-15 线 C）

> 状态：证据层历史记录（修复报告）· 适用端 Web · 最近核对 2026-12-15
> 结论状态：现行

用户真机 Safari：Web 行首 /插入引用原子后输入文本期间光标
样式盖住文本；删空续打文后光标跳到该行末（右缘红圈图）。
生产戳 a0954564ce（含线 T/V/Y）仍复现。

## 与线 V/Y 探针路径的分叉点

线 V 真序列 = 面板 Enter 保存→逐字续打（程序落点
[ZWSP,0] 锚前），线 Y = 可见偏移落点恒锚前——两线只治
**程序落点**。真机路径多一步原生选区生成：保存后点按
原子后空白（或 Safari 自行归一）落 [ZWSP,1] **锚后**，
续打文落锚后、光标亲和贴原子面绘盖字；删空后再退格
删掉隐形 ZWSP 本体，锚坠 [段落 DIV,1] 元素边界无几何
锚，Safari 按行盒绘行末右缘。桌面 WebKit 真序列复刻
（生产归档 dist 本地服务，tap 路）：after-tap anchor
[ZWSP,1]、续打文本 "\u200babcd"、del-5 anchorType=1(DIV)
nRects=0 kids 只剩原子 span——与照片形态逐项对应。
Enter/button 保存直打路全程锚前干净（h=22 left 81→118
逐字推进、删空回 81），证明分叉在原生选区生成不在
程序落点。

## 根治

`selection.js` 选区锚规范化单点 `normalizeCaretAnchor`：
折叠选区三原生形态恒回文本锚——①元素边界
posFromNode+rangePoint 同坐标重落；②原子/骨架面内文本
锚 rangePoint 钳近侧面外；③光标恰在 ZWSP 锚后移锚前
（锚不可删、续打恒落锚前与程序落点同形）。非折叠
（整选原子）/源码态块/组字中不干预。钩子：beforeinput
捕获相（首字/删除落地前）、selectionchange（点按/原生
删除即时）、compositionstart（marked text 前 force）、
setCaretByPoint、restoreSel。Diag `caret anchor normalize
why/form/bid/from/rect` 记决策链。
同族整替：`caretAnchorBeforeEl` 新建锚 [t,1]→[t,0]
（登记项 caretAnchorBeforeEl 新建锚落锚后同病关闭）；
link 字面尾 setStartAfter 元素边界→锚文本内。
全仓 addRange 落点对账：程序落点全经 rangePoint/文本锚
单点（§111-113 锁），原生生成面由规范化单点收口，
元素边界折叠选区零存续。

## 验证

- `tests/probe_caret_anchor_normalize.mjs` 真实样式夹具
  五型（引用/提示/代码/公式/数学）×三形态+真打字/真
  删除：规范化后恒文本锚 anchorOff=0、h=22、left 贴
  原子右缘+3 不跳行末，续打落锚前 "abcd\u200b"、删空
  回 [ZWSP,0]，PASS。
- `tests/probe_caret_head_atom_delete.mjs` 真序列（空行
  /引用→面板改文 The→保存 enter/button/tap 三路→逐字
  打→逐字删→再打）：修复前生产归档 enter/button PASS、
  tap 路 FAIL（after-tap 锚后、del-5 元素边界）；修复
  后须新 dist 复跑（wasm 构建留主线合流整档，本线未拿
  旧 dist 绿冒充）。
- verify_rustweb §115 静态锁（单点+三钩+负对照锚后/
  边界残留零+探针入册）单跑 OK；桥六文件拼接
  node --check OK；邻接 probe_caret_cover_text PASS。

## 未闭

真机 Safari 终判归用户（打字盖字/删空跳行末两形态）；
新 dist 真序列三路复跑+整档 verify/verify_live 靠合流
串行；组字期间 marked text 光标形态本机无真 IME 未验
（compositionstart 钩已落、组字中不干预口径）。
斜杠令牌撤销粒度与本障无关未动。

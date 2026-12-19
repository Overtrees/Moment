# fix_web_verify_zwsp（2026-12-14）

> 状态：证据层历史记录（修复报告）· 适用端 Web · 最近核对 2026-12-15
> 结论状态：历史证据

verify_live 戳 3e24b7449e（字节全等）L1 36 支 31 PASS 5 红分诊根治。
上一戳 1b883a6a6b 36/36；本批新增 T/V 光标 ZWSP 锚
（dccf3dbb/100443c0，合流 31d5ffff+4ba5a764）。
基线 main 76fa3f79，分支 fix/web-verify-zwsp。

## 逐支定因

单跑五支对归档包复现（与 verify_live 同口径本地服归档），
另对 1b883a6a6b 归档复跑 undo_blocks 对照。

1. **smoke-rustweb-highlight（产品真缺陷）**
   WRAPPED=`<mark>包裹测试\u200b</mark>\u200b`：选区尾偏移
   经 rangePoint 重建时越过尾随锚（文本节点「包裹测试+锚」
   visLen=4、rem=4 旧口径返 `[n, length]` 含锚），
   surroundContents 把锚包进 mark，caretAnchorAfterEl 再补
   一锚。锚入标记面 = 续打可能吸入高亮的真缺陷。
2. **probe_web_undo_blocks ①（产品真缺陷，同根）**
   撤销原子后文本 `前/文后文`：新笔记空段落焦 rangePoint(0)
   落纯锚节点锚后（`[n,1]`），打字把锚留在段首，
   Home+→→ 被锚吃一次、插入点左移一字。对照 1b883a6a6b
   同探针全绿且撤销后为 `前文/后文`——「/」残留是既存
   撤销粒度（斜杠令牌打字与原子插入分步），非本批回归；
   旧 oracle 只锁「前文」包含、未锁斜杠缺席，本批不扩围
   改粒度，列未闭待裁定。
3. **probe_undo_granularity 3 FAIL（oracle 错位+同根）**
   blockText 读 DOM 原文：两爆发前置读到 `\u200babcdefXYZ`
   （段首锚，同 2 根因），撤销回空段读到纯锚。模型真值
   干净（持久副本断言绿）。oracle 剥锚对账；段首锚由
   产品修复消除。
4. **smoke-rustweb-w3（oracle 错位）**
   Enter 建空段后按 `innerText.trim()===''` 找空段：空段
   DOM 恒带 ZWSP 锚、trim 不去 U+200B，找不到抛错。
   剥锚判空（与 probe_md_blur_commit 既有口径同）。
5. **probe_hybrid_render（oracle 错位）**
   分隔线后 activeText=`\u200b`：尾随空段落焦带锚，
   activeElement 为宿主。改锁选区锚点段剥锚判空，
   行为口径更严（光标须真在空段）。

## 修复

- 产品（selection.js 单源）：新增 `visEndOfTextNode(n)`
  = 文本节点可见末尾原始下标（尾随锚之前）。rangePoint
  `rem===visLen` 出口与 lastText 兜底、caretAnchorBeforeEl
  紧邻文本出口、apply.js deleteSelectedAtom 前文本落点
  同走。可见偏移规范落点恒在锚前：空段落焦停锚前打字
  锚留段尾、方向键不吃锚、选区尾不越锚。
  未动：caretAnchorBeforeEl 新建锚 `[t,1]`（T/V 设计
  「打字落锚后、原子前」），同类观察列未闭。
- oracle：w3 空段判空、granularity blockText/caretOffsetIn、
  undo_blocks state/flat 剥锚；hybrid 改锁光标段。
  各处注血统。highlight oracle 不动（产品修复后
  `<mark>包裹测试</mark>` 恢复）。
- 门禁：verify_rustweb §113 锁 visEndOfTextNode 单源 +
  越锚落点零残留 + 五支探针入册。

## 验证

- 复现：五支对 3e24b7449e 归档单跑全红（与 verify_live
  同形）；undo_blocks 对 1b883a6a6b 归档全绿。
- 修复后 worktree 自建 dist（build.sh rc=0），五支单跑
  全绿：w3 rc=0、highlight WRAPPED=
  `<mark>包裹测试</mark>\u200b`、granularity ALL PASS、
  undo_blocks ALL PASS、hybrid caretBid=hy-slash-tail
  caretText=""。
- verify_rustweb 全绿（§113 在内；首跑 §51 因 PATH 缺
  cargo 假红，补 PATH 复跑 ALL PASS）。
- 邻接回归：probe_caret_cover_text / probe_caret_cover_seq /
  probe_slash_anchor / probe_md_blur_commit 全绿；
  probe_insert_caret_multiline 在 mid-text-code 打开超时，
  对修复前 3e24b7449e 归档同红，非本批回归（该支不在
  verify_live deploy 36 支内），列未闭。

## 未闭

- 斜杠令牌撤销粒度：撤销原子插入回「/」令牌态
  （1b883a6a6b 既存），是否并步待裁定。
- caretAnchorBeforeEl 新建锚落锚后：元素前新建锚场景
  打字锚留段首同类，待裁定是否统一锚前。
- probe_insert_caret_multiline mid-text-code 打开超时
  （修复前归档同红），待另线定因。
- 未合 main、未部署；合流后须重跑 verify_live 36 支。

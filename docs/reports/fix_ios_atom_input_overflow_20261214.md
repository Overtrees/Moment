# fix_ios_atom_input_overflow（线 R，2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户真机图：插入引用单行输入态，文本长过胶囊面宽溢出样式外、光标在面外。

## 根因

游程编辑面层（quote/callout/code/math，`RunCoordinator.layoutFaceLayers`）只随
`EditorTextView.layoutSubviews` 更新。单行打字时文本视图高度/宽度不变，
布局拍不达，面宽冻结在插入时量测值，文本继续生长溢出面外。
既有 harness 注释亦记此滞后（mathBlock 面宽停在骨架宽）。

## 修复

`RunCoordinator.textViewDidChange` 组字支与提交支同拍驱动 `handleLayout()`
（签名含文本哈希，只重算变化拍）：面随文本生长至行宽封顶后换行，
删除同理收缩，文本与光标恒在面内。面几何不变（段帧 maxX + 右内距
`T.mdFacePadH` 封顶容器宽，间距令牌一致）。

## 扩大排查审计表

| 输入态 | 面机制 | 结论 |
|---|---|---|
| MD 引用骨架 `> …` | 游程面层 | 同病，已根治 |
| MD 提示骨架 `> [!note] …` | 游程面层 | 同病，已根治 |
| MD 代码围栏骨架 | 游程面层 | 同病，已根治 |
| MD 公式骨架 `$$…` | 游程面层 | 同病，已根治 |
| 真型 quote/callout 块 | 游程面层（同一 editFace） | 同病，已根治 |
| 真型 codeBlock 单块行 | sizeThatFits 最长行宽 + @Published 重测 | 无同病（面随行盒、长行折行） |
| 原子/标记编辑面板 | TextEditor 固定宽折行 | 无同病 |
| 标题/待办/列表/标签/标记行内编辑 | 无面，容器内折行 | 无同病 |
| 音乐 pill / 图文 sheet | 卡块冻结 / sheet TextEditor 折行 | 不在面 |

## 验证

- 静态锁 ATOMOVERFLOW-1..5 入 verify_ios.d/11，断言本体单跑 OK，bash -n OK。
- 模拟器景 `atom-input-overflow` 登记（四面型骨架长打至折行，
  打字同拍量面宽/面高/光标，workflow 断言 4/4 PASS 零 FAIL）。
- 体量锁：RunCoordinator 995 / SimAuditMd 1000 / SimScenes 1000 行。

## 未闭

整档静态/typecheck 靠合流 CI（本机无 swiftc）；模拟器截图与真机终判未报。
Web 同步排查由父线另派（用户同问）。

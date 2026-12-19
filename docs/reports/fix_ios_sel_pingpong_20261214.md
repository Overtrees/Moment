# iOS 选区乒乓环卡死根治（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/ios-sel-pingpong`，基线 main `2324129d`，不合 main。卡块冻结未碰。

## 症状（用户真机 1.1.9，os 27.2.1，日志 2026-12-14_08-04.log）

正文区点击普通文本/新建空行卡死闪退。08:04:16 `EDIT md below b-bef4afae -> b-603ae668 new` 新空行落焦 deliver caret=14；08:04:17 点普通文本 caret=13 后，`EDIT sel-step enter sel=13 edit=b-603ae668 focus=nil` 与 `sel=14 edit=b-bef4afae focus=nil` 交替刷屏约 27 秒（全日志 sel-step 1718 行），08:04:48 重启「上次会话未正常收尾」——选区回调乒乓死循环卡死被系统终止。对照同日志 08:03 新建空行打字组字、split、md enter/leave 均正常。

## 定因（代码层 proven）

sel-step 只在 `MomentEditorRunCoordinator.swift` 选区回调一处，`edit=` 是回调入口旧值：单游程内光标在段界 13（前块 bef 末/分隔符位）与 14（新空段 603 首）间振荡，每拍把 editingBlockId 翻到另一块。环的四环：

1. 空段焦点标记入重载签名：`MomentEditorRunView.swift` signature() 对空段落附 `|f<focus/editing 命中>`——editing 翻转即 sigChanged，updateUIView 重载门调 presentFromModel 整游程重建。
2. 重建扰动段界选区：`MomentEditorRunLayout.swift` presentFromModel → reloadRun 整串 attributedText 赋值，段界光标被扰动 ±1 跨界（日志 08:04:16 claim 前 sel 14→13 即此扰动实证）；锚还原 restoreAnchorRun 写回捕获侧，再跨界一次。
3. 选区回调无条件派生会话：`textViewDidChangeSelection` 对每次回调以 RunMap.locate（`MomentEditorRunMap.swift` locate：分隔符位归前块末）改写 editingBlockId——程序化扰动被当焦点转移事实，editing 翻转回环首。
4. focus=nil 全程：didBeginEditing 已退役 focusBlockId 意图（RunCoordinator textViewDidBeginEditing），无单源归属破环；sel-step 旧形态每回调 crumb 同步刷盘，1718 行淹没 2000 行 Diag 环且刷盘加重卡死。

与 2026-12-13 selectionAffinity 闪退异同：同属选区回调面；异在那是单次写 affinity 同步崩溃（已整删），此为重建扰动与会话派生的自持反馈环卡死，affinity 无关。

## 根治（机制整替，非消费方补丁）

呈现期选区变化是程序化扰动、非焦点转移事实——与既有组字/pendingEdit 守卫同口径整替派生机制：

- RunCoordinator 新增 `presentingFromModel` 旗；presentFromModel（重建+锚还原+落点投递全程）与 makeUIView 首载 reloadRun 置位。
- 选区回调呈现期只记账（logOnce `EDIT sel presenting hold`）早退，不派生 editingBlockId、不发布 liveSel/caret（present 尾统一刷）。落点投递的会话迁移仍经 landEditingSession 显式单点，不受影响。
- sel-step 改 logOnce 按 (sel,edit,focus) 态去重：同态只记首行，断点可读、刷屏有界，不再每回调同步刷盘。

行为等价：点普通文本落光标、md below 新空行、焦点转移即提交语义不变（用户真点按不在呈现期，回调照常派生）。

## 断言与验证

- 静态锁 SELPP-1..4 入 verify_ios_static（verify_ios.d/11）：呈现旗在位、present/makeUIView 置位、守卫序在 editing 派生写点之前、sel-step 去重且 crumb 形态零残留。负对照：旧代码四项全红（实测）。
- verify_ios_static STATIC ALL PASS（含 SELPP-1..4、体量锁 1000 行内）。
- 未验（如实分档）：Swift 编译/模拟器真 tap 复现景未跑（本地内存低，待 Actions 严格 27.2）；真机终判未报。静态绿不等于模拟器/真机通过。合流前须补模拟器景：md below 新空行→点前块末普通文本，断言不卡死、editing 单次收敛、sel-step 不刷屏，并附修复前后同景截图。

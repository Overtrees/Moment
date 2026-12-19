# iOS 公式后光标偶尔没反应/不显示（2026-12-15）

> 状态：证据（2026-12-15）
> 结论状态：现行

真机日志 2026-12-15_16-43.log。focus=nil+组字 sel 递增为认领路常态（didBegin 退役意图），
unsynced hold/sync-fallback 为设计内对账，均非病灶。

根因：已持焦投递路 deliverFocusCaret 只清 pendingCaretOffset、从不退役 focusBlockId，
与认领路双 regime；didEndEditing 以 focus==editing 误判 MD 转移在途跳过转预览，
非 done 辞焦后无 first responder 无光标、公式面停源码态点按无入口（偶尔没反应/不显示）。
merge-back miss 为跨游程认领窗口，claim 两早退（非成员/无窗）静默无账。

修复：投递成功同拍 retireDeliveredFocus 退役意图（hold/normal 双支，Diag EDIT focus retire delivered），
editing 由 landEditingSession 承接；claim 早退补 why=non-member/no-window Diag。
锁 FORMULACARET-1..3；景 formula-caret（投递退役+非 done 辞焦转预览）workflow 门 2/2。
未验：真机终判。

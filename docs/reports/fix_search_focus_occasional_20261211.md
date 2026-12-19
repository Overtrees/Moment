# iOS 首页搜索偶发点击弹不出键盘（2026-12-11）

状态：证据 · 已修复待合入，分支 fix/ios-search-focus-occasional；
卡块冻结未触；真机终判未报。
> 结论状态：已被 docs/reports/fix_ios_search_kb_autodismiss_20261216.md 取代

用户真机 1.0.7 实报：首页搜索胶囊偶发点击弹不出键盘。

## 定因（代码层）

展开态与焦点单一真相（`@FocusState searchFocused` 派生开合），
`activateSearch()` 置焦是单发无验证：`searchFocused = true` 发出后
无任何回读。SwiftUI 焦点请求在转场/展开动画/字段重挂（旋转、
Duo 折展形态迁移新面字段）窗内可被系统吞掉，或 FocusState 与
实际第一响应者脱钩——一旦发生无纠正路径，点按即死；展开态由
焦点派生，状态残留 true 时连触发钮都不回来。触发钮命中、字段
常驻层级此前已由 fix_search_tap_dead 收口，非本次面。

## 修复机制

`SearchFocusGate`（MomentHomeHeader.swift）置焦验证门：

- `activateSearch` 记 `APP search capsule tap form=` 后置焦并 arm；
  字段重挂（HomeSearchFieldRow onAppear 且焦点意图在）同样 arm，
  形态迁移吞焦同路自愈。
- arm 后 0.5s 验键盘 willShow 见证：键盘在位 verdict=ok；从未
  升起判请求被吞，辞焦→跨 runloop 再置焦重试一次（同值再置
  可能被当无变化吞掉），再验 verdict=ok/failed 全记 Diag。
- 键盘升起后又落下 = 用户主动收起（滚动/回车），
  verdict=userDismiss 不重试，不与用户抢键盘。
- 辞焦路径（resignSearch/onSubmit/清除）cancel 作废在途验证；
  代际计数使连点后的旧验证自动失效。

断言：静态锁 F30-27（验证门/重试/主动收起不抢/cancel/重挂 arm，
负对照退回单发即红）。

## 未验

模拟器多次触发键盘升起率、真机偶发复现与 Diag verdict 链归
合入后验证与用户终判；偶发吞焦本身不可稳定复现，验证以
verdict 记账与重试自愈路径为准。

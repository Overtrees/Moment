# iOS 引用编辑态直打自动退出修复（2026-12-10）

状态：证据 · 已修复，分支 fix/ios-quote-edit-exit，未合 main；卡块冻结未触；真机终判未报。

用户真机：引用点击进入编辑态，在原有文本修改，输入数字/英文一位后自动退出编辑态；中文正常。

## 定因

MD 引用段点按进编辑态（`beginMdEdit` 光标落段末），其后恒有尾随空段。
直打字符不经组字：`shouldChangeTextIn` 放行并记 `pendingEdit` 在途账，
选区回调可先于 `textViewDidChange` 到达——此时游程段账（RunMap）尚未
平移，光标已越本段旧界落尾随段起点，`runMap.locate` 判归尾随段，
`textViewDidChangeSelection` 把 `editingBlockId` 迁走，MD 段派生转
preview，即自动退出。中文组字期有 marked 守卫（任务28），故中文不犯；
标题/引用组字自动退出与本缺陷同族、触发面互补（组字 vs 直打）。

## 修复

`MomentEditorRunCoordinator.textViewDidChangeSelection`：原生变更在途
（`pendingEdit != nil`，shouldChange 已放行、didChange 未消费）时与组字
期同口径——只刷光标量测、不迁移会话；didChange 同步段账清账后，下一拍
选区回调以新段账收敛归属。Diag 决策行 `EDIT sel pending-edit hold`
（logOnce）。静态锁 RD253-61。

## 验证分档

- 静态锁 RD253-61 入 verify_ios.d/11；改动 Swift 文件 primary 真编译。
- Actions 严格 Xcode/iOS 27 模拟器场景验证（引用进编辑态 insertText
  直打一位后仍 editing）见合流回报；真机终判归用户。
- 卡块冻结零触碰。

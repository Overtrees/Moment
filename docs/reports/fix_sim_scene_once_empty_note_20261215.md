# empty-note 模拟器景三跑卡 harness 根治（2026-12-15）

> 状态：证据（2026-12-15）
> 结论状态：历史证据

根因：景入口挂首页 onAppear，每次关编辑回首页都重触发
simScreenshotScene；empty-note 多例 runner 被新 runner 覆盖
（retained 替换、量测文件重写），首例后步骤交错/重置，
表现为 create seated 后卡住、pristine FAIL。等待放宽无效。

修复：SimScene.launched 单次启动账，同进程只启动一次，
Diag SIM scene launch once=1。锁 SIMONCE-1..2。
未验：严格 27.2 audit 复跑、真机终判（真机 discard 已过）。

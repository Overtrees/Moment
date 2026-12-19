# 部署账：第二合流批 2026-12-09

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-09
> 结论状态：历史证据

## 内容

串行合入 main（`550039de` 起），逐支删 worktree+分支
（§8.16）：

- `fix/ios-bold-italic` `588bb56a`：中文斜体矩阵倾斜
  + 粗体负描边加档，Revyl recipe 入仓。
- `fix/ios-h3-flash` `ea5e3eb1`：H3 完成闪白条根治
  （行身份恒锚块 id + 无动画同拍交接）。
- `fix/ios-todo-done` `7c9b5a04` + `fix/ios-todo-align`
  `a1f875bf`：待办完成态双面达位 + 双形态几何同构
  （TodoGeom 单点）。
- `fix/ios-three-finger-undo` `84914dee`：三指撤销/
  重做游程面绑定根治。
- `fix/guide-regular-bold` `d5821c57`：种子全集常规
  粗体 + 存量刷新、游程整串字体覆写根治。
- `fix/pdf-onepage-fidelity` `836e5580`：PDF 单长页
  与 HTML 同文档 1:1、超限块边界分割分页。
- `fix/backup-copy-trim` `0d1ed388`：备份提示文案
  五语精简。
- `fix/web-md-todo-align` `5b4a43ff`：Web MD 待办
  收敛真型 todo 同构件。
- `fix/md-rhythm-tune` `bc1795e0`（任务 17）：双端
  MD 节奏调优（段距 .5em/标题 1.1em）。
- `fix/ios-swipe-back` `b3d72b49`：系统原生右滑返回。

冲突与合流修复：RD253-40 三支撞号顺延（h3→42、
tododone→43、todoalign→44，注血统）；体量锁 216
两文件拆分（Inline 高亮、Md 交接）并补构建源清单；
交接拆分 private 跨文件根治、RD253-42 锁并读
Handoff 文件；RD251-4 锁随 TodoGeom 改判；§90
`.blk-p` 段距残留改 .5em；面饰收宽初值满宽根治
（segTextMaxX 初值取行并集右缘致恒满宽）。

## 验证

- verify_docs 全绿；verify_rustweb 整档 ALL PASS
  （含 §90）；verify_ios_select 125/163/216/234/
  250/251/253 全过；cargo test moment-web seed
  23 过。
- 构建：touch 改动源码防旧缓存，wasm 4,490,557 B，
  生产戳 **5520d3f954**（deployment c7bb9eca；
  首部署 0283e5475b/c9440ee0 后因任务 17 节奏
  改动重建重部署）。
- staging 天气双 key 注入核值通过（config 块
  127 B 替换占位符、双 key 逐值核对、不打印
  不入仓，staging 用后销毁）；归档无 key 干净版
  落 `~/workspace/moment-releases/5520d3f954`。
- verify_live deploy 档：字节核对 files ok=25
  bad=0、sw VERSION 一致、天气双 key 核值通过；
  探针整档 32/35，红支 smoke-rustweb-w3 /
  smoke-rustweb-highlight / probe_drag_sort。
  三支对新归档直服单跑：w3、highlight 复绿
  （整档负载时序红）；drag_sort 仍 1 红
  （拖 A 落位帧差 ≤2px，samples=33），且对
  上一生产戳 ed07640802 归档同红，定性存量
  探针时序债、非本批回归。**整档单跑 35/35
  未取得，如实登记**。
- Revyl 云构建 0.9.131-merge2/merge2b 成功
  （main 真编译）；模拟器 PDF 逐项对照通过
  （种子「最近在听的歌」导出 1 页、标题胶囊
  副行/头像/返回/更多/背景/音乐卡正常）；
  mdfit 面饰编辑态收宽模拟器判读未取得
  （instruction 构造失败），预览面引用/callout
  仍满宽（agent 实测），登记遗留。
- CI：本账推送后以新 run 为准核。

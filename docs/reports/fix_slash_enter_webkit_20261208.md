# 斜杠真机异常：列表回车爆栈根治 + 标题骨架口径核账（2026-12-08）

> 状态：证据层历史记录（修复）· 适用端 Web · 最近核对 2026-12-08
> 结论状态：现行

基线 main `6963e1c`，生产戳 `54bc77acf8`，分支
`feat/slash-fix`。卡块机制冻结零触碰。

## 一、列表回车暴增爆栈（真缺陷，已根治）

真机：无序列表段回车后「-」行暴增整屏、字数跳 336，
`Maximum call stack size exceeded at mdEnterKey`。

定因（WebKit 引擎对归档 `54bc77acf8` 复现，栈实证）：
续项走 `execCommand('insertText', '\n- ')`，WebKit 在
合成插入内同步派发 `beforeinput insertParagraph` 回到
`mdEnterKey`，每层再插一项，递归至爆栈。源码态多行
粘贴同面（execCommand insertText 含 \n 同步派发
insertParagraph 循环，归档版实测）。

修法（换机制，不打补丁）：

- `mdInsertTextRange` 单点：Range 直插 `<br>` 分行 +
  文本节点（尾随空格 nbsp 承载，与骨架同口径），手动
  派发 input 走既有 mdText 同步管线；续项与源码/代码
  块粘贴共用，不再经 execCommand 的 beforeinput 重入面。
- `mdEnterBusy` 重入守卫：合成插入期间嵌套回车吞掉并
  记 Diag 决策行（事件→判定→去向），任何残余重入面
  不再递归。
- 口径不变：列表非空续项、空项删行提交；todo/代码/
  公式续项续行；焦点转移提交。

行为锁：新探针 `probe_slash_enter_webkit`（WebKit 主跑、
Chromium 同断言，deploy 档 31→32）锁续项恰一项/再续/
空项提交转渲染/斜杠标题回车转渲染/多行粘贴逐行落/
全程零 pageerror。verify_rustweb 加机制锁（直插单点 +
守卫 + 禁续项 execCommand 换行 + 探针登记）。

## 二、斜杠选标题1停骨架（口径核账，非回归）

现行双态设计（甲线 §2.5 + 2026-12-07 AL-5 改判）：
斜杠选 MD 项落源码骨架编辑态（`# `），补字在源码态，
回车或焦点转移提交转渲染；todo/列表/代码/公式回车
续项续行、空项空行才提交。2026-12-07 三缺陷批修的是
回车链三断点（组字卡死/iOS 回车无路/落焦不在手势链）
使「打字后回车转渲染」在真机可达，并非选即渲染；
`probe_md_blur_commit` 与本探针②均锁此口径。WebKit
实测标题链：选标题1 → `# ` 骨架 → 补字 `# 题` →
回车转渲染，全程正常。若要改「选即渲染」属双态设计
变更（渲染态不可打字、与 iOS 双态分叉），须用户裁定，
不在本批擅改。

## 三、门禁

- 新探针 WebKit + Chromium 双跑 ALL PASS（10 断言）。
- 相关探针 probe_md_blur_commit / probe_md_bistate /
  probe_char_p0_fence_hr 全绿（树内构建 dist 自服务）。
- cargo workspace 512 passed；verify_rustweb ALL PASS
  216✓（wasm 预算按实测 4,489,219 B 重定 4,490,000 B
  注归因）；verify_docs 全绿。
- 未合 main、未部署、未推送；真机终判待合入部署后。

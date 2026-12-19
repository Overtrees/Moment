# 种子待办点击进不了 Md 编辑态修复（2026-12-10）

状态：证据 · 已修复，分支 fix/seed-todo-edit，未合 main；卡块冻结未触；真机终判未报。
> 结论状态：现行

## 定因

种子《装修踩坑清单》四条待办为真型 `todo` 块，
点击只打勾/取消、进不了 Md 编辑态。`/待办`
产物是 MD 源码段（`- [ ] ` / `- [x] `，
slash_spec kind=md），种子与 / 产物不同构，
违反种子同构立规。同类真型待办另在《使用
指南》《周末小旅行计划》。

## 修复

- 双端种子三篇待办全部改 /待办同构 MD 源码
  段（Web sample_data_at、iOS seedMemos /
  demoSeedMemos / mixSeedMemo），勾选态保留。
- 存量刷新：未被用户改动的种子篇（doc 与真型
  待办旧形逐值一致，含粗体/无粗体/指南 H2 旧
  形）原地换新 doc；改过/待删不碰。Web
  seed_todo_md_refresh 逐启幂等；iOS 指南刷新
  键升 v3、demo 刷新键升 v2、混搭新增
  mixTodoRefreshKey。
- 断言：Web seed_todo_md_refresh 单测（原形
  刷新/幂等/改过不换）、金标形状同步、混搭
  分类断言改判 MD List；新探针
  probe_seed_todo_edit 三篇逐篇点待办文字进
  Md 编辑态、打字、回车提交回预览，入
  l1_manifest nightly。

## 验证分档

- Web 本机 dist 探针 ALL PASS（10 断言）；
  cargo seed 测试 28 过。
- iOS 模拟器/真机、Web 线上端到端：待合流
  部署后按既定流程执行，未验不记通过。

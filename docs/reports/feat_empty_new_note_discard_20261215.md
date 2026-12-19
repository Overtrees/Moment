# 新建空笔记退出不保存（双端，2026-12-15）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

证据标注：用户裁定（2026-12-15 13:39）为需求真值；Web 探针/构建与 iOS 静态门为本线实测；模拟器景与真机终判未报，不记通过。适用端双端，待合流。

## 口径

- 只丢本次新建未编辑；存量空笔记打开退出不删。
- 判据单源：新建初始快照内容指纹 vs 退出时指纹，任一字段偏离即保存；编辑后删空/撤销回初始态指纹等值→不保存（登记口径）。
- 丢弃走定删，不进回收；Diag 记 discard/keep 决策行。

## Web（延迟落盘）

旧账：新建即 persist upsert，旧 go_back 闩锁判据打字删空仍保存、wiki 换篇不结算。
机制：创建只进内存登记创建指纹（`rust/apps/web/src/new_note.rs`，doc 规范化剥 id/空段，title/bg_color/avatar 全值；layout/pinned/bg_image/时间戳不入指纹理由见头注）；`persist.rs` 漏斗门等值未落盘跳过、曾落盘改道 delete；守望 hook 覆盖只改头像与撤销回等值；go_back/wiki 换篇结算；刷新/关页自然无条。
验证：cargo test 195/195；生产口径构建成功；`probe_new_note_discard` 真路径 18/18（直接退出无条+刷新无、只改标题/正文/头像/背景各保存、存量空篇不删、撤销回初始不保存、删空不保存、编辑页内刷新无条）；verify_rustweb 全档 ALL PASS（§119 新锁）；probe_avatar_button/probe_page_transitions 回归 PASS。
未验：wiki 换篇探针、只切双栏丢弃、真机 Safari。

## iOS（即时落盘+库内标记+启动清理）

旧账：`create()` 即时落盘为头像通道/桥/列表镜像共同前提，延迟落盘牵动面过大。
机制：仅 `createAndOpen` 武装（存量/关联/桥创建不武装）；指纹全字段（标题/doc 含标签/头像/背景色图/layout/置顶，id 剥除、合成标题归一）；返回钮与宿主 endSession 双收口幂等；硬删定删漏斗不进回收；库内 meta 标记与库同生共死，杀进程后启动清理同判据（等值硬删、不等保留、在席守卫 deferred、只读跳过、头像读失败宁留勿删）；Diag `EDIT empty-new arm/discard/keep/startup…` 全记。
验证：verify_ios_static STATIC ALL PASS（EMPTYNOTE-1..12）；`empty-note` 模拟器景 10 例已登记（tag/bgimg/undo 等）未实跑；本机无 swiftc 未编译级自检。
未验：Actions 严格 27 模拟器景、真机终判、标题草稿手势返回时序、导入 swap 换库标记。

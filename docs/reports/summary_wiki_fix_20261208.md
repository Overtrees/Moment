# 摘要回退 + wiki 候选口径收敛（2026-12-08）

> 状态：证据层历史记录（落码账）· 适用端双端 · 最近核对 2026-12-08
> 结论状态：现行

基线 `fe6a577`，分支 `feat/summary-fix`。承 Phase 3
§二.10 与 Phase 3b §七三项遗留。卡块冻结零触碰，
未部署、未推送、未合 `main`。

## 一、摘要回退双端分叉

旧分叉：Web 段落全空可回首标签，iOS 段落全空直
回 `list.no_more_text`、剥后为空才回首标签。统一
core 口径：新 `preview::summary_fallback(cut,
first_tag, empty_label)` 单源回退序（剥后非空直
出→首标签剥 `#`→注入空文案；段落全空以空 cut
同路），Web 直调、iOS 经新 FFI `summaryFallback`
消费，`summary(isImage:)` 删本地回退分支。FFI
72→73，bindgen 重生回拷（diff 纯增量 +
`strip_markdown_preview` 注释改动 checksum
11050→58999 同步），checksum 契约表 73 项，
门禁/文档计数面同步。契约测：core
`summary_fallback_order` + ffi
`text_sink_ffi_contract` 增 FFI==core 四例。

## 二、wiki 候选集待删口径

旧分叉：Web 导航排除待删、iOS 候选全集、双端反
链源含待删源。统一：导航与反链候选双端排除待删
篇（与列表/搜索同向）。Web `backlinks_cached` 增
`is_pending_deleted` 过滤（导航原已排除）；iOS
`memo(forWikiTarget:)`/`backlinks(forTitle:)`
候选先滤 `deletedAtMs == nil`。core wiki 头注改
判收敛口径，派生函数不变（过滤在消费方入参前）。

## 三、任务翻转近似面收窄

`md_toggle_task` 三面收窄，错向恒落 miss 不误翻：
脚注定义区（定义行+缩进续行，含引用内）整区跳过
不计——脚注体呈现归文末、源序序号错位面消除；
setext `===` 下划线置块边界，其后有序 N>1 成项
（与解析面同界）；列表语境内 ≥4 缩进子任务计入
（`parse_md_list` 缩进子列表同界），段落语境
≥4 缩进仍代码行不计。单测
`md_toggle_task_approx_narrowing` 锁三面正/负对照。

## 四、验证

- `cargo test --workspace`：493 过 / 0 败（含测试编译）。
- `verify_rustweb`：ALL PASS（生产构建 wasm
  4,476,375 B）。
- `verify_ios_static`：STATIC ALL PASS。
- `verify_docs`：全绿（DOCS 索引重生成）。
- Swift 本机仅 parse 级别（静态门），真编译待
  tree 出包。

合流账：merge main `c8cb016`（ios_sync FFI 73），
FFI 合计 74 项，文档/门禁计数冲突逐处改判 74，
checksum 契约测合流后复跑绿。

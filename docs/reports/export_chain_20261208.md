# 导出整链合流收口（2026-12-08）

> 状态：证据层历史记录 · 适用端双端 · 最近核对 2026-12-08
> 结论状态：历史证据

基线：worktree `~/workspace/Moment-exp`，分支
`feat/export-chain` @ `385b7a1`（MD 整链
`734e23c`/`91bf56c`/`1c0238b` + HTML 模板
`bcaf062` + 低风险 ZIP/斜杠 `385b7a1`）起步，
依次合流 main `c8cb016`、HTML 线
`feat/export-html-arms` @ `e16d177`、MD 线隔离
提交 `efeb8de`、main 基线更新 `9f00530`
（摘要/wiki 合入）。本批未部署、未推送、未合
main。卡块机制冻结全程不动（卡臂双端预渲染注
入/冻结登记，见 MD/HTML 分报告）。

分报告：MD 整链
`refactor_export_md_chain_20261208.md`（含 §6
合流法）、HTML 分臂
`refactor_export_html_arms_20261208.md`、低风险
消融账在 `385b7a1` 提交与本报告 §3。

## 1. 脏文件核定

起步脏文件 2（`MomentExportBlocks.swift`、
`editor/export.rs`，属 HTML 线在共享树上的在途
改动）。与 `e16d177` 逐字比对：非逐字同——基
线差（脏版叠在含 MD/ZIP 的 `385b7a1` 上，e16
叠在含 Phase 3b 的 main 上）；但 HTML 臂调用集
逐项全等（Web 12 类 `moment_core::export_*_html`
计数全等、iOS 13 个 `export*Html` 计数全等、金
值测 `export_arms_golden_after_core_sink` 两边
同在），Swift 唯一实质差是 e16 已取 main 的
`safeHttpOnlyUrl` 单源（脏版为旧本地收紧判定）。
核定无独有内容，补丁另存后丢弃脏改，臂面经
e16 合流进入。

## 2. 合流账（四步）

- ① main `c8cb016`（FFI 73、harness 共享）→
  `f5a8c6b`。冲突 7 文件：`MomentExportMarkdown
  .swift`/`editor/export.rs`/`export_md.rs` 按 MD
  报告 §6 取 efeb 门面版（`export_md` 改消费 A6
  已落件 `md_wrap_marks`/`md_quote_lines`/
  `join_md_document`/`safe_http_only_url`，本地
  同规副本删）；`export_text.rs` 取 main + 头注
  改判整链已下沉；`MomentMultiExportCore.swift`
  取 main `buildZip` 形（§3）；verify 两段与 ffi
  并集（76 项，§4）。
- ② HTML 线 `e16d177`（13 臂，FFI +13）→
  `35c5b8c`。`export.rs`/`MomentExportBlocks
  .swift` 自动合流（HTML 臂与 MD 门面同在、卡链
  取 `safeHttpOnlyUrl`）；冲突仅计数面与 ffi 并
  集/bindings，同步 89 项。
- ③ MD 隔离提交 `efeb8de` → `df6bf0f`。代码面
  已在①按 §6 落位，本步入 MD 报告；冲突仅计数
  回退（73 vs 现行 89，取现行）与 DOCS 索引并
  集。
- ④ main `9f00530`（摘要回退 `summary_fallback`
  +1，main FFI 74）→ `ebb3d09`。ffi 自动并集至
  90，计数面全同步 90。

## 3. 低风险线销账（385b7a1 ZIP/斜杠）

- ZIP 重复面销账：Phase 3b A6 已落
  `build_zip`（deflate 口径）与低风险线
  `multi_export_zip`（STORED 确定性口径）同为
  core `zip_store::build_zip` 的双 FFI 面。裁定：
  core 取本线确定性 STORED（UTF-8 名旗、1980
  钉死时间戳、金值字节 = 原 Swift 手写段实跑
  形，`zip_golden_bytes_match_retired_swift_
  writer` 锁），删 `multi_export_zip` 重复面，
  FFI/iOS 统一 main `buildZip` 形（抛错面、失败
  记 Diag）。Web 多选导出同走 STORED（体积代价
  裁定见 `zip_store` 模块头）。MS218-11 锁并集
  改判：buildZip 适配单点 + STORED 金值锁 +
  本地写出/CRC/`multiExportZip` 零残留 + 失败
  记行（census 形态，PD73 不增点）。
- 斜杠保留：`slash_rows_json`/
  `slash_recent_record_json` + core `slash_spec`
  双端消费（iOS collation 留端侧），合流无冲突
  面、原样保留。

## 4. FFI 并集与 checksum

并集核实：main 74（Phase 3b 72 + ios_sync 入店
+1 + 摘要回退 +1）+ 斜杠 2 + `export_markdown
_json` 1 + HTML 块模板 13 = **90 项**（含对象
方法 checksum；自由函数 62）。`multi_export_
zip` 已删不计。每步合并后 bindgen 重生
bindings（`~/ios-native/tools/bindgen` 对宿主
cdylib）并同步契约表，终局 bindings 与 ffi 表
90 项逐值双向一致。合流中补两处存量漏账：
`export_markdown_json` checksum（30654，HEAD
表漏项、efeb 有账）入表；`build_zip` 文档改判
STORED 口径后 checksum 63974 随重生。计数面
全同步：ARCHITECTURE / TESTING / WORKFLOW 4.4 /
verify_ios [6] / DB208-4 均 90 项注血统。

## 5. 锁面改判（合流全量门发现）

- EX217-5：gallery/callout/todo 模板字面锁迁
  core `export_html` + Swift FFI 委托 + 本地模板
  零残留；卡臂字段（lkc/attachment/img-text/
  music）冻结仍锁 Swift 面。
- EX217-6 level：HTML 层级钳锁迁 core
  `export_heading_html`（`level.clamp(1, 6)`）+
  `exportHeadingHtml(` 委托；MD 层级锁不变。
- EX257-6：divider 模板锁迁 core + 双臂
  `exportDividerHtml(` 委托 ≥2 + 本地模板类零
  残留（注释提及除外）；CSS 面不变。
- PD73：MS218-11 新增面改 census 形态，PRES
  89→85 = 帽，不上调上限。
- verify_rustweb §55：HTML 金值测占位期望改经
  语言键拼（锁模板形 + 键解析，不写死译文）。
- §8 wasm 预算按实测重定：主 wasm 4,482,128 B
  （超旧预算 2,865 B，归因 export_md/export_
  html/slash_spec/zip STORED 单源入链、本地副
  本删除部分抵扣），预算取实测 +3,000 =
  4,485,128 B。
- 合流吞测修复：ffi `text_sink_ffi_contract`
  的 `#[test]` 在合并中被 `export_markdown`
  测错位吞没，恢复后 ffi 19→20 测；Web
  export 测孤儿文档注释（去重/E-13 测已迁
  core）清理。

## 6. 门禁结果（合流树本机实测）

- `cargo test --workspace`：512 passed / 1
  ignored / 0 failed（含测试编译；core 272 /
  ffi 20 / storage 69 / web 151）。
- `verify_rustweb`：ALL PASS（216 ✓，dist 本
  树自建 MOMENT_SQLITE=1，wasm 4,482,128 B）。
- `verify_ios_static`：STATIC ALL PASS（1045
  ✓，PD73 CNT=19/PRES=85 双达帽）。
- `verify_docs`：全绿（DOCS §三重生成，见 §7）。
- 往返探针：core `inner_roundtrip_through_
  templates` / `roundtrip_export_reparses` /
  `zip_roundtrip_names_contents_order` / 金值
  `zip_golden_bytes_match_retired_swift_writer`
  全过；浏览器 `smoke-rustweb-export` 对本树
  dist 实跑 82 ✓ / ERRORS none（原版 8097 对
  照 SKIP，无原版服务面）。
- 未跑：iOS 整包构建/Swift 真编译（本机无
  swiftc，归 tree 出包面）、真机导出实物、CI。
  Swift 面本机证据 = ios_static 全绿 + bindings
  checksum 双向一致 + FFI 契约测；HTML/MD 线
  此前宿主真链路实跑记录在各自分报告。

## 7. 复用率复测与文档同步

口径同 Phase 0（行数）：共核 = core+storage+
ffi src；双端 = Web src + iOS 产品 Swift（非
MomentBridge*）+ Bridge Swift。复用率 = 共核 /
双端。

| 面 | main 9f00530 | 合流后 | 差 |
|---|---:|---:|---:|
| core src | 16,807 | 18,589 | +1,782 |
| storage src | 4,643 | 4,643 | 0 |
| ffi src | 2,350 | 2,856 | +506 |
| **共核小计** | **23,800** | **26,088** | **+2,288** |
| Web src | 41,172 | 41,023 | −149 |
| iOS 产品 Swift | 65,673 | 65,632 | −41 |
| Bridge Swift | 40,374 | 40,374 | 0 |
| **双端产品面** | **147,219** | **147,029** | **−190** |
| **复用率** | **16.17%** | **17.74%** | **+1.57pp** |

导出整链三线对 main 的净贡献 +1.57pp（Phase 4
后 13.51% → main 16.17% 为 Phase 3b/批一/摘要
等已合入批贡献，本批在其上再 +1.57pp）。

文档同步：ARCHITECTURE 导出整链单源与 FFI 90
项、TESTING FFI 90 项与复用率 17.74%、WORKFLOW
4.4 血统、DOCS §三重生成（含本报告与 MD/HTML
分报告入册）。CONTEXT 历史条目不回改。

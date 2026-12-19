# 列表换型 vs 拆表：按审计建议整表换型双端收口（2026-12-09）

> 状态：证据层历史记录——分支 `fix/list-convert-vs-split`（基 main `71f7e02c`）落码，未合 main；本文形成于其正文所述时点，只作证据回溯，不代表现行口径。
> 结论状态：现行
> 用户裁定 2026-12-09「按建议处理」。

## 审计建议原文（出处）

- `docs/reports/audit_editor_deep.md:37`（F-04）：「列表类型互换语义分叉（B-3）｜Web 斜杠对列表项互换 = 整表换型；原生拆表成单项新表，整表互换无任何入口｜proven」；同报告矩阵 `:169-171`：Web「整表互换：只改父表 type、清 start，项集/序/runs 全保留」，原生「拆表成单项新表、余项不变（F-04）」为缺陷格。
- `docs/reports/impl_conversion_e3.md:29-31`（F-04 落码口径）：「只改父表 node 的 type（bulleted-list ↔ numbered-list）+ 无条件摘 attrs.start……项集/序/runs 全保留、不升格不拆表；落点回触发项 token 起点」。
- 现行分叉（落码前实读）：iOS `executeSlash` 整表换型早路保留（`fix_editor_md_dual_state_20261205.md:27`「list-item × 列表命令整表换型早路保留」）；Web 双态批删 Item 互换早臂（`plan_web_md_bistate_core_20261205.md` 落码账「Item 臂删 bullet/number 类型互换早臂」），列表项 × 列表命令经 `op_md_apply`→`apply_source_to_loc` lift 拆表成单项 MD 源码段——与审计建议反向、与 iOS 分叉。本批按审计建议恢复 Web 整表换型，iOS 行为不变、只补 Diag 决策行。

## 落码

- Web `rust/apps/web/src/editor/ops.rs`：纯函数 `convert_list_whole(d, loc, act, inlines) -> Option<usize>`（仅 Loc::Item × bulletList/numberList 且父块为列表时生效：触发项回写令牌剥离后 inlines、父表改 type、`remove_start_field` 清 start、项集/序/id/其余项 runs 不动；其余零改动返 None）。`op_convert` 在 MD 双态分流之前接早路：清悬指 md_edit、落点 `(bid, tok_pos)`、Diag 决策行 `EDIT list convert whole {act} {bid} items={n}`、返 None（不进源码编辑态）。
- iOS `MomentEditorModelSlash.swift`：整表换型早路补同名 Diag 决策行 `EDIT list convert whole {act} {id} items={n}`（Web 同名同义）；`MomentDiagCoverage.swift` editor anchors 登记该锚。
- `editor/model.rs`：`Loc` 补 `Debug` derive（断言 `assert_eq!(find_loc…)` 需之，首跑 cargo 实测 E0277 后补）。
- 卡片块冻结：未触碰。

## 断言（锁行为、带负对照）

- Rust `list_convert_tests`（ops.rs）：① numbered(start=3) 中项转无序——一顶层块、项集/序/id 保留、start 清、触发项仍 Loc::Item list-item（回车续项/空项退出前提，非 MD 源码段）；② bulleted 转有序自 1、numbered(start=5) 同型重选清 start、项首空白（缩进）逐字保留；③ 负对照：顶层转列表、列表项转 quote、父块非列表三例返 None 且序列化逐字不变。
- Web 门禁 `scripts/verify_rustweb.sh` §83：早路调用位于 MD 双态分流之前（顺序锁）+ 决策 Diag + 断言 mod 在位。
- iOS 门禁 `verify_ios.d/03-g025-g038.sh` B25-E3-3：早路在 promoteListItem 之前 + Diag 决策行锚（注释锚改判注血统）。

## 四维

- 实时：转换当拍改父表 type 并落 doc 信号、persist 随调用方同拍；无缓存面。
- 准确：start 无条件清（同型重选亦清，双端同构），转回有序自 1、旧值不复活。
- 完整：项集/序/id/其余项 runs/触发项缩进全保留，不拆表不丢项。
- 可靠：非目标路径零改动（负对照锁）；Diag 决策行记 act/items 可读断点。

## 定向实测（2026-12-09 续跑收尾）

- `cargo test -p moment-web list_convert`：3 passed / 0 failed（整表换型、反向+同型清 start+缩进保真、负对照零改动）。
- `verify_rustweb.sh`：207 ✓、§83 绿；红仅 worktree 无 dist 产物（14 条 dist 缺失），非 dist 红 0 条——合流构建后合批复跑。
- `verify_ios_select.sh 25`：SELECT PASS，含 B25-E3-3 绿。
- 改动 Swift primary 真编译（build-app2.d 原样遍抽取、生产口径参数）：`MomentDiagCoverage.swift`、`MomentEditorModelSlash.swift` 均 exit 0 出 .o。
- `verify_docs.sh`：本报告标注与 DOCS §三生成一致性绿；两红为基线存量（`release_1.0.0.md` 缺失、拾起报告状态标注缺失，均在基 main `71f7e02c` 内、非本线引入）。

## 遗留

- 全量合批与 CI：合流时按纪律跑（本线只定向）。
- 真机终判：列表项斜杠互换整表形态、换型后回车续项/空项退出，装机抽验。

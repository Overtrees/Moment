# 文档归档批：已执行大计划件与三段式链按链打包入 docs/archive（2026-12-02）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、裁定与范围

用户 2026-12-02 裁定：`audit_docs_coverage_20261202.md` 第九节的归档候选整批执行——移入 `docs/archive/` 按链打包、链首留索引；移入同时把每条链挂到对应相关的现行文档，只在相关文档加指针，README 两版一律不加。

候选点名件：`plan_godfile_split`、`landing_plan`、`plan_selftest_coverage`、`plan_ui_selftest_driver`、`plan_app_mcp_bridge`、`plan_bridge_m3`，及 slash/batch 同链 plan+diagnose+fix 三段式组。本批逐链盘点链内单件（以计划件正文引用与命名执行序为据），共 38 份移位。

## 二、链组成与挂接（逐链账）

| 链（docs/archive/ 下） | 份数 | 链内文件 | 挂接现行文档 |
|---|---|---|---|
| godfile-split | 6 | plan_godfile_split、refactor_home_split、refactor_imageviews_split、refactor_colorhex_consolidate、refactor_icons_single_source、refactor_split_merge_0977 | `DEVELOPMENT.md` 一.12（拒绝上帝文件）加指针 |
| landing | 1 | landing_plan | `CONTEXT.md` 原链接改指归档路径并注已归档 |
| selftest | 7 | plan_ui_selftest_driver、impl_uitest_u0、impl_uitest_u1、plan_selftest_coverage、impl_selftest_u2u3u5、impl_uitest_u4a、impl_uitest_u4b | `docs/DOCS.md` 第二节「历史链归档」 |
| bridge | 7 | plan_app_mcp_bridge、impl_bridge_m1、impl_bridge_m2、plan_bridge_m3、impl_bridge_m3a、impl_bridge_m3b_scenarios、feat_bridge_m3c | `docs/WORKFLOW.md` 5.4 路径改指并加链指针 |
| slash | 6 | audit_markdown_slash、audit_slash_text、audit_slash_md_report、diagnose_batch2_slash、fix_slash_menu_new_items、audit_slash_anchor_progress | `docs/DOCS.md` 第二节「历史链归档」 |
| audit-batches | 11 | plan_batch_c_home、plan_batch_d_layers、plan_batch_f_diag、fix_audit_batch3_media、diagnose_batch4_undo、fix_audit_batch4_editor、fix_audit_batch6_home、scope_batch6_rest、plan_batch_j2_specs、impl_batch_j2、impl_batch_k | `docs/DOCS.md` 第二节「历史链归档」 |

每链链首新增 `INDEX.md`（链内清单按执行/阶段序 + 一句话沿革），归档状态标注齐（D5 口径）。

链属判据要点：godfile 链的 refactor 五件为总图正文点名的执行批（B15/B16/B17 与图标单源、合流总账）；selftest 链为覆盖矩阵正文点名的 U 系列执行件与驱动方案/地基；bridge 链为 M1→M2→M3 方案→M3a/M3b/M3c 的命名执行序；slash 链为斜杠主题的审计（3）→确诊（批 2）→根治/取证（2）；audit-batches 链为全面排查/修复批次的清单、确诊、落地与规格对账件。

## 三、盘点后未纳入（留 reports，记明理由）

- `fix_probe_batch3_route`、`triage_probe_batch3_c11_c12`：属探针批 probe_batch3（C-11/C-12 竞速），与全面审计批 3 同名异链，不纳入 audit-batches。
- `refactor_bold_single_source`：字重单源批，未被 godfile 总图点名，独立留置。
- 桥后续单点报告（impl_bridge_backup_restore、impl_bridge_reconnect、impl_bridge_live_keepalive、fix_bridge_* 等）：为桥接通后的独立修复/功能件，非 M1–M3 建设链，仍留 reports 证据层。
- 其余 plan_* 件（plan_native_i18n、plan_native_rescue、plan_cross_block_selection 等）：不在第九节候选清单内，本批不动。

## 四、移位与引用回写口径

- 移位一律 `git mv`，被移文件正文零改动（证据层原文不改写；其头 6 行既有「状态：证据」标注按 D5 口径在归档层同样合规，未动）；唯一例外是 refactor_home_split 内一处带路径的总图引用，按全仓引用回写口径只改路径令牌（见下条）。
- D1 真链接仅一处：`CONTEXT.md` → landing_plan，已改指归档路径。
- D2 根相对路径引用三处（WORKFLOW 的桥方案引用、impl_rescue_arm 的桥方案引用、refactor_home_split 的总图引用）：均已改指对应归档路径——只改路径令牌、不动正文。其余引用多为反引号裸名（按文件名全仓唯一，移位后仍命中），不逐字回写。
- DOCS §三按 B1 生成口径重跑 `scripts/gen_docs_index.py`：reports 450→413 份（−38 移出 +1 本报告）、archive 5→49 份（38 移入 + 6 链索引 + 5 审计分片）。生成脚本最小适配两处并记账：归档组注（ARCHIVE_INTRO）由「审计分片」单指改为按链打包通指；§三节头 archive 计数去掉「分片」限定词。
- DOCS 处置账中「建议归档候选（待主线裁）」条已改判为已执行并指本报告。

## 五、验收

`bash scripts/verify_docs.sh` 五项全绿（D1 链接完整性 / D2 反引号引用 / D3 §三生成一致 / D4 release 一致 / D5 文档结构）为本批出口判据，结果见提交说明。

# 归档主题：ci-gates（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 4 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **CI 定因：moment-rust-web 在 8c143c5 Run failed（2026-11-29）**（2026-12-02，原 ci_diag_8c143c5.md）：CI 红的根因不是体积门、不是代码/测试缺陷，而是 scripts/verify_rustweb.sh 第 20 节「Diag 当天环双端容量同值锁」的原生侧取源在上帝文件拆分 B4 后未改指：脚本仍从 MomentApp.swift 提取 DiagLog 当天环上限，而 DiagLog 已整段迁至 MomentDiag.swift，提取为空 → 两行假红 → job 失败。锁定的口径值（2000）两端都在、逐值未漂移。已按仓库改指惯例…
- **CI 红定因与根治（0.9.69 推送后）**（2026-12-02，原 fix_ci_red_0969.md）：proven：红 step 为 scripts/verify_rustweb.sh 第 8 节体积门，失败原文「wasm 体积 4247489 B 超预算 4220151 B」，超 27,338 B；同批其余 168 项全过，dist 总体积门两口径均过。 proven：同源码仅换编译器，主 wasm 由 4,214,431 B 涨至 4,247,489 B（+33,058 B / +0.78%）——纯 rustc 1.99.0 → 1…
- **CI moment-rust-web 持续红：诊断与根治（2026-11-27）**（2026-12-02，原 fix_ci_rustweb.md）：「持续红」不是单一故障，是两段性质完全不同的红，混在 失败邮件里看成了一片；处置：docs/WORKFLOW.md §3.2 新增「提交顺序（CI 不变量）」
- **CI 门禁盲区根治：僵尸键扫描动态引用误判（2026-11-27）**（2026-12-02，原 fix_ci_zombie_keys.md）：根因：第 7b 节只认 Lang.t("字面量") 一种引用形态，节首注释中断言的；处置：14 个误报僵尸键，全部为动态引用

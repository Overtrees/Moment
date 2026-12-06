# 0.9.122 发布报告

> 状态：证据层历史记录（发布账）· 适用端· 最近核对 2026-12-05

## 一、内容

五线合流（基线 release/0.9.121 @ 16f1d9fb）：MD 双态模型（feat/editor-md-dual-state-20261205 @ 370ee693）+ 121 残件六件根治（fix/run-present-residuals-20261205 @ 255757cf）+ 体量锁拆分（fix/sz216-split-20261205 @ 90f4faf7）+ 胶囊去 #（fix/pill-no-hash-20261205 @ 40372832）+ 公式源区间（fix/formula-src-range-20261205 @ d3cc9914）。版本 0.9.122 / build 149。组版门（用户 2026-12-05 18:41 定）：重构全齐再组——五线全收口、合并树门禁全绿才组版。

## 二、验证账

- 合流门 MERGE GATE PASS @ 2b156fa3（静态段 + 登记册 + 文档门全绿；四红处置见 fix_gate122_dispositions_20261205.md）。
- tree 冒烟四阶 SMOKE ALL GREEN ✗0 @ e78ff5ee（2026-12-05，用户放行后主线直执）。ipa 15,154,911 B，md5 e9d3b9ee3cd2485d775ae49410eabaaf（tree/本机双侧一致；拉回首趟 1M 分片遭响应截断致短读、改 500K 分片 + 逐片长度校验重拉对齐）。
- 组版途中两缺陷（均 tree 构建实证拦截、当批修复）：① 公式线 MomentMdViews 点按面 attributedText 可选值未解包（6 error 同源，64ad80c1）——公式线本机仅 parse 的未检面在此补齐，六文件随整构建全量真编译通过；② 构建清单 09-home-status 中 MdDualState 重复登记致 duplicate input（合流两线登记同落一处，e78ff5ee）——全清单逐遍扫描确认仅此一处。门禁缺口登记：静态门未覆盖「每遍输入唯一性」与「登记文件真编译」，候后续立锁。

## 三、装机判读（发布硬门，逐项消费）

- 桥景复跑：enter_split（回车拆段四锚）/ hashtag_pill_roundtrip（编辑字面→提交成形→去 # 成品）/ editor_selection_crossline（step 8 仲裁翻回）/ md_dual_state（新景 14 步 + 公式点按步首跑）。
- export_probe 112 项（红集应仅旧账四项 PDF 阶段二）。
- Diag 对账：EDIT run present split 记 `members resolve 1->2` + members=2；EDIT md enter 公式坐标行；pilldraw 计数与 121 同口径在位。
- 用户真手指：回车换行、点 #标签成胶囊（无 #、样式正）、拾起不盖字、待办对齐、MD 菜单选标题入编辑态改字回车成形。
- 全过后启 PDF 阶段二。

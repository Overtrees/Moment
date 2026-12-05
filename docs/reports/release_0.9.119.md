# 0.9.119 发布报告（2026-12-05，build 146）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

## 一、本版内容

两线合流（合流账 merge_09119_20261205.md）：

1. **文本层原生化重构**：连续文本块合一原生文本视图，原生选择跨行跨空行；xsel 虚拟选区/触摸交接整组退役；hashtag 胶囊改 InlineDerive 派生成形（直打/斜杠/组字三臂同源）。
2. **导出待办三面**：已办白勾复现（绘制次序构造根治）；PDF 页眉窄带与图形缩水以 cqw 单点收敛（返回钮左缘 0.133→0.041、圆径 0.0449→0.0560、圆相对返回钮 −0.041→+0.044 与 HTML 同值）；export_probe 106→112。

## 二、验证账

- 合流门：MERGE GATE PASS head=2ccb4386（解账修正见 merge_09119_20261205.md）。
- tree 冒烟四阶（Moment-108 克隆）：首轮 1 阶 cargo 一红——moment-storage `bomb_package_imports_via_staging`，定性为 /data 压至 1.1G 的磁盘环境因（清已收口批六克隆腾 1.8G 后单跑全过、两线均未触 storage），重跑后 1–3 阶全过；4 阶 verify 唯一红 IMG55-7（构建名单锁仍锚已退役 XSel、计数归零）——改锚 ExportProbePixel 并注血统（703b310b，仅 verify 脚本、ipa 不受影响），verify 全量单独重跑 **ALL PASS（✗ 计数 0，含 [248] RN248-1..7）**。综合判读 SMOKE ALL GREEN。
- ipa：build/Moment-stage2.ipa，15,050,558 B，md5 **0121da17f8fe65453cfb3c1314a44db1**（tree/本机双侧一致），交付于 workspace/your_files/Moment-0.9.119.ipa。ipa 构建自 74296583（其后 703b310b 仅动 verify 脚本）。

## 三、装机判读（8.6 增量包）

- export_probe 应 **112/112**（旧账四红 pdf_text_*/pdf_visual_*/pdf_long_tail 仍归阶段二不判——注：112 总项含新 6 项，判读时红集应仅此四项）；同篇《装修踩坑清单》重导：白勾可见、圆径与 HTML 同大、返回钮贴正文列左。
- 桥景：editor_selection_crossline 新面全步（跨行/跨空段/跨两空段/回拖/复制逐字段间单 `\n`）、hashtag_pill_roundtrip 全 8 步（步 3 派生成形、步 7 commit-form、步 8 负对照）。
- 用户真手指 5 点（重构线报告 §九）：跨空行选区复制粘贴对位、hashtag 三臂成形/溶解、拾起与选字分工、todo 勾选命中、列表嵌套呈现。
- 固定包其余场景随合流全量在 tree 冒烟内桥验段执行（以冒烟账为准）。

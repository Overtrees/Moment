# 三替身双端落地（2026-12-10）

状态：证据 · 已落地，分支 feat/runin-kv-formula-face，未合 main；卡块冻结未触；真机终判未报。
> 结论状态：现行

用户批准评估结论：标题/表格/块公式维持块级，以行内替身拿混搭效果。

## 机制

- 判定单源 `core::substitute`：`is_runin_lead`（段首短粗体+分隔+正文）、`is_kv_chip`（行内代码键值串 ≥2 对 `·` 分隔）。
- 标准语法触发、零新节点零迁移：`**结论** 正文`、`` `宽 466 · 高 678` ``、`$E=mc^2$`。导出恒标准语法，他家工具读作普通粗体/代码/公式，内容不丢。
- Web：`blocks::InlineSegs` 出 `mn-runin`/`mn-kv-chip`，`MathSpan` 出 `mn-formula-face`；CSS 走 MdFace 令牌。
- iOS：判定经 FFI（`isRuninLeadText`/`isKvChip`，FFI 96→98，绑定重生、checksum 契约过）入 `MdRender.runs` 打标，`Marks.attributed` 兑现 accent 领起/面底（padding/radius 属性串无对应面，登记近似，与行内代码同例）。
- 卡块冻结零触碰。

## 验证

- core 单测 `substitute::tests` 2 过（含负对照）。
- Web 探针 `tests/probe_substitute.mjs`（结果见提交说明）。
- iOS Actions 模拟器构建（结果见提交说明）；真机终判归用户。
- 数据四维：呈现层派生、无落盘改动；判定纯函数确定性；Diag 不新增（呈现类名/属性可查）。

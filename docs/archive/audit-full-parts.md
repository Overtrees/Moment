# 归档主题：audit-full-parts（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 12 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **Moment 原生 App 全面审计总册（2026-11-27，只读审计）**（2026-12-02，原 audit_full_2026-11-27.md）：组版顺序建议：0.9.62 = 批 1 + 批 2（+ 批 7 顺带）；0.9.63 = 批 3（取证已回时）+ 批 6；批 4、批 5 按既有 E5/E6、I4/I5 排期推进，不被本审计改序。；处置：组版顺序建议：0.9.62 = 批 1 + 批 2（+ 批 7 顺带）；0.9.63 = 批 3（取证已回时）+ 批 6；批 4、批 5 按既有 E5/E6、I4/I5 排期推进，不被本审计改序。
- **全面排查总报告 — audit_full_20261129**（2026-11-29，原 audit_full_20261129.md）：D-5（本线自纠撤销）：D 域初判「MdImageView 占位面 fillSubtle 为漏收、应改 contentBg」——落码后 SK89 锁证伪：SK89 普查口径明文将 MdImageView（MD 行内嵌图、非卡类块）的 fillSubtle 登记为「判外面不入锁的全文件唯一保留点」，fix_card_skeleton_face_color 报告的收口面只含卡类块。已回退该改动、AU130 相应项撤销；D-5 定性为登记保留…
- **全面审计 A 片：首页与列表（只读审计，2026-11-27）**（2026-12-02，原 audit_full_a_home.md）：
- **全面审计 B 片：编辑页（原生 iOS）**（2026-12-02，原 audit_full_b_editor.md）：原生无 mergeBlockForward 路径（见 2.1）；硬件键盘 Delete 在块末的行为（原生 UITextView 默认 = 块内删字、块末无动作）与 Web 对应口径未回源比对。取证法：回源 Web ops/keydown 的 deleteForward 支 + 真机硬件键盘实测两端同场景。
- **全面审计 · C 片：设置族与系统页（只读审计）**（2026-12-02，原 audit_full_c_settings.md）：
- **全面审计分报告 D 片：媒体与图片页（只读审计）**（2026-12-02，原 audit_full_d_media.md）：时点：2026-11-27；仓库 HEAD b682d02（与任务基线一致）。 范围：图片页全口径、gallery（删/排序/首项封面联动）、视频（插入/播放器宿主）、SVG 解码（MomentSvgRaster.swift）、附件行分流、可开范围边界、图片名来源链。代码面：rust/apps/ios/app/MomentApp.swift、MomentSvgRaster.swift、MomentEditorTransition.swi…
- **全面审计 E 片：平台与模块层（只读审计）**（2026-12-02，原 audit_full_e_platform.md）：仓库：~/workspace/Moment，HEAD b682d02（b682d02614a8f26dadc61b42566f18f91928a958）。 范围：① 桥 MCP 工具面 ② 救援与自救 ③ Diag 覆盖全图 ④ 存储与数据完整性 ⑤ 冷启与滚动性能面 ⑥ i18n 五语全量 ⑦ Dynamic Type 真跟随全量 ⑧ 深色模式全量。代码面 = rust/apps/ios/app/ 全部文件（状态栏采样面 Moment…
- **分片 A 审计：编辑页骨架与样式体系**（2026-12-02，原 part_A.md）：
- **分片 B 审计：正文编辑行为（输入 / 选区与光标 / 键盘 / 粘贴 / 占位符 / 自动聚焦 / 撤销 / 滚动 / 点按与长按）**（2026-12-02，原 part_B.md）：
- **分片 C 审计：块渲染与 Markdown**（2026-12-02，原 part_C.md）：覆盖声明：本分片完整通读原版 src/editor/editor.render.js（508 行）、src/editor/md-blocks.js（155 行）、src/editor/editor.md.js（412 行）、src/app/markdown-bridge.js（25 行）、src/utils/preview.js（72 行）全文；Rust 侧完整通读 rust/apps/web/src/blocks.rs（3622 行）…
- **分片 D 审计：卡片与斜杠面板与命令**（2026-12-02，原 part_D.md）：结论：有差异
- **分片 E 审计：菜单、对话框、toast、导出与编辑页入口**（2026-12-02，原 part_E.md）：结论：有差异

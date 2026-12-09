# 斜杠表格项补入（2026-12-09）

状态：落码完成，验证进行中（core 测绿；Web 探针/iOS 模拟器/云端浏览器交叉验证待回填）。

## 定因

双端 / 菜单确缺表格项：core 规格单源 `SLASH_SPECS` 25 项（基础 20 + 媒体 5）无 table，Web/iOS 面板均派生自该表，故双端同缺。表格渲染本身双端已有（core `MdKind::Table`、Web table CSS、iOS `MomentMdBlockViews` Table 支、种子混搭篇含表格），缺的只是插入入口与编辑续行口径。

## 落地

- core：规格表 + `table` 项（基础组末、mathBlock 后，26 项）；源码规格 shape `table`；骨架构造单点 `slash_table_source`——空正文双列种子表头（粗体种子兼过 looks_like_markdown 门控，纯表格无行内信号保持源码态）+ 分隔行 + 空数据行，首列种子选中；有正文首行表头、余行数据行、竖线转义；源已是表格重套幂等。
- 五语键：`slash.table/table_sub`、`editor.table_col1/col2`。
- Web：`MD_BISTATE_ACTS` 入集、`md_source_for` table 臂、种子选中 `md_seed_sel_len`、图标 `table`、回车路由 kind=table（数据行续行、空行/空单元格行提交）。
- iOS：`mdForgeActs` 入集、`forgeMd` table 臂（种子选中 pendingSelectionLength）、图标 tablecells、回车路由同规。
- 门禁/探针同步：core 表形测 26 项、verify_rustweb §68 登记集、iOS I4 计数 26、probe_slash_e2e 21 项含 table 全链规格。
- 卡块冻结未触。

## 表格样式双端对照

子线 fix/table-style-parity 独立逐值对照 MdFace 表格令牌（面底/描边/圆角/表头/单元格内距/分隔线/行高/外距/宽屏段），结论回填本节。

## 验证（分档）

- core `cargo test -p moment-core slash_spec` 绿（骨架/种子选中/转义断言含负对照）。
- Web：probe_slash_e2e ACTS=table 待回填；云端浏览器生产域点击待合流部署后（本线未部署，不冒充）。
- iOS：Revyl 模拟器待回填；真机终判归用户。

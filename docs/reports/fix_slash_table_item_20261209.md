# 斜杠表格项补入 + 表格样式双端同值（2026-12-09）

状态：证据 · 收口，分支 `fix/slash-table-item`（基线 main e3333e0c）已合 main（aa960541）；卡块冻结未触；真机终判未报。
> 结论状态：现行

## 定因

双端 / 菜单确缺表格项：core 规格单源 `SLASH_SPECS` 25 项（基础 20 + 媒体 5）无 table，Web/iOS 面板均派生自该表，故双端同缺。表格渲染本身双端已有（core `MdKind::Table`、Web table CSS、iOS `MomentMdBlockViews` Table 支、种子混搭篇含表格），缺的只是插入入口与编辑续行口径。Web 表格样式与 iOS 不一样亦实证：行高三口径 vs 等效 2.09、Web 裸 table 永不横滚、iOS 系统 Divider 深线、cell 盒模型差、宽屏选择器误伤嵌套表、列对齐不达文本、字阶缩放、导出壳多处缺值（详见 `table_style_parity_20261209.md`）。

## 落地

- core：规格表 + `table` 项（基础组末、mathBlock 后，26 项）；源码规格 shape `table`；骨架构造单点 `slash_table_source`——空正文双列种子表头（粗体种子兼过 looks_like_markdown 门控，纯表格无行内信号保持源码态）+ 分隔行 + 空数据行，首列种子选中；有正文首行表头、余行数据行、竖线转义；源已是表格重套幂等。
- 五语键：`slash.table/table_sub`、`editor.table_col1/col2`。
- Web：`MD_BISTATE_ACTS` 入集、`md_source_for` table 臂、种子选中 `md_seed_sel_len`、图标 `table`。
- iOS：`mdForgeActs` 入集、`forgeMd` table 臂（种子选中 pendingSelectionLength）、图标 tablecells。
- 回车行进双端同规（模拟器实证后整替初版续行）：表头/分隔行回车落首数据行首格（不劈行破表）；数据行回车在其下加新行、光标落首格（列数自表头竖线派生）；空行/空单元格行回车删该行后提交转渲染（同列表空项口径，不留空尾行）。
- 样式令牌单点双端同值：Web `--md-table-*` / iOS `T.mdTable*`——td14、表头13粗+fill-subtle、行高恒 1.75×字号、cell pad 9×12（宽屏 7×9）、cell min80/max288（border-box 含 pad）、表 min160、分隔线 1px borderSoft、外距 11.2、面 mdFaceBg+0.5 边+圆角18、面定框横滚、导出两壳同步。cell min80 为模拟器实证补项（Column 2 折行）。
- 门禁/探针同步：core 表形测 26 项、verify_rustweb §68 登记集 + §97 双端令牌锁 + §38 普查/wasm 预算续更、iOS I4 计数 26、probe_slash_e2e 21 项含 table 全链规格。

## 验证（分档）

- core `cargo test -p moment-core slash_spec` 绿；verify_rustweb 全门 ALL PASS（wasm 实测 4,595,251 B，预算续更 +3,000）。
- Web：本地 dist + WebKit 真按键 probe_slash_e2e ACTS=table 11 步全 PASS（插入骨架/种子选中打字/表头回车落数据行/数据行加行/空行删行提交渲染/面 167×86.3 圆角18/点进编辑追加/多行），零 pageerror。截图对照见 table-style-parity 浅/深/宽屏图。
- iOS：Revyl 云构建三轮 success（27.2 镜像）；模拟器全链实证——/table 面板出 Table 项、骨架种子选中、打字替种子、表头回车落数据行、输入、数据行回车加行、空行回车删行提交渲染（Item/Column 2 单行、Apple 行、无空尾行），截图 `~/workspace/your_files/slash-table/ios-03/04/07/08/09/11`。
- 云端浏览器生产域点击：本线未部署，未取得——合流部署后由主线对生产域复验（/ 选表格→种子打字→回车行进→空行提交渲染→点进编辑），不冒充已验。
- 真机终判归用户。遗留保留差：Web backdrop blur/:active/桌面滚动条平台差；PDF 自绘无 MD 表格支（既有缺口）。

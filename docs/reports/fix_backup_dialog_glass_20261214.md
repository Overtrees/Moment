# 备份确认弹窗玻璃适配 + 备份文案精准化（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

分支 `fix/backup-dialog-glass`，基线 main `57faf837`，不合 main。卡块冻结未碰。用户真机图（2026-12-14 10:15）：备份与恢复页「导出备份」确认弹窗为实心白面 + 实心蓝「确认导出」钮 + 白「取消」钮，要求适配 iOS 27 玻璃、蓝色调性在玻璃上兼顾；10:17 追加弹窗描述精准度核查；10:18 裁定去除备份页 iCloud Drive 说明段；10:19 裁定文本改动 Web 同步。

## 定性：确认底表误用内容档玻璃

现行玻璃机制（MomentTokens.swift）分三档：控件面 26+ 系统玻璃（glassControl/glassPill）、浮层档 overlayCard（26+ `glassEffect(.regular)` 系统玻璃，旧系统 Material + 罩层回退，菜单/导出/斜杠/底表专用）、内容面 glassCard（parity 合成面，透出约 16% 近实心，卡面与首页蓝色胶囊标签不上系统玻璃的既定裁定）。备份确认底表面走的是 glassCard 内容档——与「底表归浮层档」的机制口径不一致，是漏网；钮面实心 accent 0.86 / contentBg 更是整面盖玻璃。系统 alert/confirmationDialog（链接编辑、头像/附件选择、救援清缓存）已是系统面，不在此列。

## 方案：浮层玻璃面 + tinted glass 钮单点

- 面：备份确认底表、回收定删底表改 overlayCard(panel) 浮层玻璃（26+ 系统玻璃继承透明度滑杆与降低透明度自适应；旧系统 Material + glassOverlayTint 回退）。
- 钮：OverlayCard 扩 `tint` / `interactive` 参数（26+ `Glass.regular.tint(tint).interactive()`，pill 形 Capsule；旧系统 Material + 染层回退，tint 钮染层 opacity 0.78 保白字对比、中性钮 glassOverlayTint），新增 View 扩展 `dialogButtonGlass(tint:)` 单点。确认导出/导入钮 tint accent（蓝调玻璃 + 白字，主次层级保留）、定删钮 tint danger、取消/副钮中性玻璃；实心蓝/实心红/实心白钮底清零。
- 同类普查统一根治：斜杠链接表单提交/取消钮、原子编辑面板保存/取消钮同走 dialogButtonGlass 单点（面本已 overlayCard）；多选导出系统 sheet 删实心 `T.bg` 背景露系统 sheet 面。空态 CTA/救援主钮为页面内主行动钮非弹窗面，登记范围外未动。Web 弹窗形态不在玻璃适配列（Web 仅同步文本，见下）。

## 备份文案精准度对账（10:17 追加）

zip 实际内容（core backup.rs / backup_zip.rs、storage export_backup、Web settings.rs 导出同口径）：

- memos.json：全部**未删除**笔记（标题/置顶/正文节点含标签与行内标记/布局/背景色与背景图引用/时间戳）+ avatars 头像数据（设过才带）+ 种子收口标记 + 导出时刻。**回收页待删篇双端均排除**（storage retain deleted_at 为空、Web retain 非待删）。
- manifest.json + attachments/：附件清单与原始字节（含背景图）。
- quarantine.json：仅存量坏篇隔离原文存在时附带，导入侧忽略（抢救通道，非用户面内容）。
- 不含：设置（语言/主题/天气/权限等）、回收页内容。

原文「打包全部笔记、附件与头像为 zip，将通过系统分享面板保存或发送。」不精准处：「全部笔记」与回收页排除不符。改（五语同步）：「将笔记（不含回收页）、附件与头像打包为 zip，通过系统分享面板保存或发送。」Web 导出优先分享面板、不支持回落下载，描述以主路径为准、回落登记于此。

导入描述同查：原文「导入将覆盖当前全部数据，此操作不可撤销。」仅在无合并计划的替换单钮面呈现（有计划时呈合并摘要），语义成立但「全部数据」过宽（设置不被覆盖）。改：「导入将以备份替换当前全部笔记与附件，此操作不可撤销。」五语同步。

## iCloud 说明段去除（10:18 裁定，10:19 Web 同步）

备份页「导出时在分享面板选『存储到文件』可存入 iCloud Drive；导入时也可从中选择备份恢复。」双端同删（iOS MomentSettingsBackup 文本块、Web settings.rs backup-note div——Web 有同段同键，核查证据即两处消费点），`backup.icloud_note` 五语键退役、rust/ 内零残留，verify_rustweb 残留词表入键名锁退役。布局间距自收敛：最近操作节标题顶距双端恒 8（Web .backup-section-title margin-top 8、iOS BackupSectionTitle padding top 8），删段后橙色警告文与节标题间距不变。橙色警告文与最近操作面未动。

## 静态锁与门禁

- GL80-9 新增：两确认底表面 overlayCard(panel) 各 1、主钮 tint accent/danger 各 1、中性钮计数、glassCard/实心底字面在两底表段零残留、斜杠链接/原子面板 accent tint 钮恰 2、多选导出 sheet 无实心 T.bg。负对照：main 旧形态两底表 glassCard 在位、dialogButtonGlass 为 0，任一回潮即红。
- GL80-7 改判：系统支由字面 `.regular` 改 Glass.regular 变量组装（tint/interactive），判据随机制改锁组装点，注血统。
- R31-2 改判：overlayCard(panel) 计数 3→4（备份确认底表入账）；R31-8 改判：Capsule 字面 12→5（弹窗钮底/描边随单点退役）。
- verify_ios_static STATIC ALL PASS；i18n_deep_check 全过（621 键）。Diag GLASS 分支决策沿现行记行，未新增。

## 未验项

模拟器同景截图（备份/回收弹窗深浅双档、权限页外备份页无 iCloud 段布局）留统一合并整档严格 27.2；Swift 编译走 Actions；真机终判（玻璃观感、tint 钮白字可读性、降低透明度回退）归用户。Web 文本改动待合并后部署 + 生产域 e2e。

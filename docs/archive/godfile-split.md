# 归档主题：godfile-split（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 6 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **上帝文件拆分总图（plan_godfile_split）**（2026-12-02，原 plan_godfile_split.md）：在位、不证定义，已改指定义所在 $TOKENS）。根因：断言；处置：迁出段：WeatherService（基线 20398–20903，506 行，含节注释头），
- **Color(hex:) 收编报告（refactor_colorhex_consolidate，拆分附带收编 B17）**（2026-12-02，原 refactor_colorhex_consolidate.md）：分支 refactor/godfile-split-b17（worktree ~/workspace/Moment-godfile-b17），基线 main 418daec。 范围：MomentApp.swift 段 45 开屏族内的 private extension Color { init(hex:) } 与 MomentTokens.swift 的 T.rgbOf / T.colorOf 三处 hex 解析同源收编（B7 列账项…
- **上帝文件拆分 B15 落地记录（refactor_home_split）**（2026-12-02，原 refactor_home_split.md）：分支 refactor/godfile-split-b15，基线 main 418daec（0.9.75 收口）。 对象：段 30–36 首页冻结区整段迁出至新文件 MomentHome.swift， 纯搬移、零行为变更。总图与批序见 docs/archive/godfile-split/plan_godfile_split.md 四之十七。
- **图标集单源批落地记录（refactor/icons-single-source）**（2026-12-02，原 refactor_icons_single_source.md）：用户 2026-11-29 裁定：样式变量与图标集各独立成文件、做全局统一 环境，消费面全量引单源、不散落字面量。样式变量单源已由拆分 B7 立（MomentTokens.swift）；图标批经 B7 附带普查裁定排 B14 之后 独立成批（plan_godfile_split 批序补记 ⑤），本批在拆分链收官 基线 90d029e（构建登记 54 文件、verify 至 [112] GS112）上落码。
- **B16 段 8 图像视图族拆分落地报告（refactor_imageviews_split）**（2026-12-02，原 refactor_imageviews_split.md）：分支 refactor/godfile-split-b16，基线 main 418daec（0.9.75 收口）。 对象：rust/apps/ios/app/MomentApp.swift 段 8 图像视图族整段迁出至 新文件 MomentImageViews.swift。纯搬移、零行为变更。本批只落码 + 自验，不合流、不推送、不出包（待合流状态见末节）。
- **拆分三批合流总账（0.9.77：B15 首页 / B16 图像视图 / B17 Color 收编）**（2026-12-02，原 refactor_split_merge_0977.md）：2026-11-29 合流。基线 = 0.9.76 收口尖 96e1b47（main 本地 ref 滞后，基线以提交哈希为准）。三批分支（refactor/godfile-split-b15/b16/b17，原基线 418daec）依次 rebase --onto 新基线、逐批 ff 合入集成分支 release/0.9.77，每批后随一笔合流对账笔。本合流无任何功能行为变更：两批纯搬移（段文本以新基线为准逐值恒等）+ 一批解析单源收编…

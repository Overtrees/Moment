# 归档主题：gallery（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 5 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **原生画廊有图态添加路径同型排查（2026-11-28）**（2026-12-02，原 audit_native_gallery_add.md）：添加 machinery 本身完好、且是追加语义：EditorModel.applyGalleryAdd（MomentApp.swift:7060）向 attrs.items 逐项 append → scheduleSave 落盘；其唯一调用点是 CardEditSheets 的 MultiPhotoPicker 完成回调（:11329，多选、逐张 putAttachment 后调 add）。；处置：模型层零改动即可闭合：Gallery…
- **画廊加图后下方冒出空骨架卡——排查与根治（fix_gallery_skeleton_spawn）**（2026-12-02，原 fix_gallery_skeleton_spawn.md）：文档层既无产出路，用户所见「新空骨架卡」的唯一在码候选 = 0.9.68 原生画廊批新增的有图态添加瓦（addTile）的呈现形态；处置：退役删除：addTile（格网内 366 瓦）、displayCount（含添加瓦的角位计数派生），grep 零残留（仅沿革注释提及旧名）。
- **原生画廊批（fix_native_gallery_batch）**（2026-12-02，原 fix_native_gallery_batch.md）：2026-11-28。分支 fix/native-gallery-batch，基线 ac79ed7（0.9.67）。 工单四项：审计报告落盘、有图态添加缺口、卡内几何改判（用户裁定）、 图文卡图区接缝角（仅原生）。验证口径：本机落码 + verify_ios.sh 全量 自检；全量冒烟（tree 构建 + 桥景实跑）归 0.9.68 组版，本批未跑。
- **Web 画廊添加失效根治 + 同型普查 + 媒体几何统一**（2026-12-02，原 fix_web_gallery_add.md）：日期：2026-11-28 分支：fix/web-gallery-add（worktree ~/workspace/Moment-webgallery，基点 main ffcf5ee） 范围：Rust Web（Dioxus）编辑器。本批只落码不部署（部署与启动慢线由主线统一排序，避免戳互相覆盖）；生产戳未动（仍为 5ff8c91ac5）。 证据分级：proven = 真实触摸路径 + op 流/change 计数/Diag 实测；inf…
- **Web 画廊追加入口改操作条（fix_web_gallery_add_bar）**（2026-12-02，原 fix_web_gallery_add_bar.md）：proven：瓦退役零残留（grep + §23 锁 + 负对照）、操作条呈现门/形态/路由（源码锁 + tree 真 tap 全程）、块清单恒等与尾附序（IDB 落盘回读实测）、空态入口与消费链未动（同链同 op + §23 复位锁全绿）。 口径注记：回归为 tree Chromium 口径，真机 WebKit 终判归下批部署后主线复测面（与既往 Web 批同规）。 部署待主线合并：本分支与补丁债批五同为 Web 待合并面，合并时注意…

# 归档主题：diagnose（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 9 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **确诊：更多菜单「添加附件」点按误入图片页（2026-11-24）**（2026-12-02，原 diagnose_addatt_imgpage.md）：「添加附件」是编辑器菜单里一个 <label for="file-attach">（editor.rs:3510），靠 label 原生唤起链调起隐藏 file input。三段链相遇成病
- **附件打开失效确诊（2026-11-24）**（2026-12-02，原 diagnose_attachment_open.md）：1. 分享机制从未移植（主因）：Rust 版自首版纳入（091478a）起附件打开即 window.open 套路，非某次重构弄丢 handler；批 5/6 卡片线只动过删卡/菜单路径（0b0c1d9、12dfe0c），未碰打开链。 2. 激活过期：window.open 在两次 await 之后发起，transient activation 已失效，iPhone Safari 静默拦截且返回 null 被丢弃——真机「点击无效」的机…
- **确诊：附件行点按后，菜单「更换背景色」底表（BgSheet）挂载丢失**（2026-12-02，原 diagnose_bgsheet_after_att.md）：菜单「滚动即关」逻辑不区分滚动来源，而应用自身有一条会产生真实窗口 滚动的编排路径——桥 S8 失焦回顶；处置：bridge.rs（S8 focusout 回顶处）：window.scrollTo(0, 0) 前打标
- **确诊报告（第二轮）：普通 Safari 列表在、滚动活、点击全死、无痕正常**（2026-12-02，原 diagnose_click_dead_round2.md）：日期：2026-11-24 晚。对象：生产构建 eb09ed0e08（第七轮）。第一轮结论见链尾回报（四路复现皆绿）。；处置：状态快照（每次加载自动）：内联脚本采集并写入 localStorage 新键 mynote_rescue_log_v1（环形 20 条）：SW 注册表（scriptURL/状态）、Cache Storage 键名清单、indexedDB.databases() 清单、localStorage 键名 + 字节数清单…
- **确诊：首页图文卡封面空白（图片卡抓不到图）**（2026-12-02，原 diagnose_list_cover.md）：列表卡有两套互不一致的判定；处置：cover_source(memo, manifest)：按 doc 块序深度优先遍历，
- **诊断：音乐卡截图双栏右栏首块侵入标题胶囊带（2026-12-02）**（2026-12-02，原 diagnose_music_twocol_align_20261202.md）：不是布局 bug，是截图时页面处于已滚动状态。 原图拍摄时编辑器为流式双栏、整页已向下滚动约 120px：右栏首段随整页上移、滑入固定标题坞（胶囊）带下；左栏首块是标题、自带 1.25em 上边距，视觉上落后右栏约 29px，于是形成「右栏跑到胶囊底下、且与左栏不对齐」的观感。静止未滚动时两栏栏箱顶边、首块盒顶逐值同高，右栏首块不侵入胶囊带。；处置：代码：不修（无 bug；根因不在布局层，禁止在消费方打补丁）。
- **persist 前变异漏入内存派生——自动保存语义下核实账**（2026-12-02，原 diagnose_persist_premutation_leak_20261202.md）：1. 原定性修正：在自动保存语义下，「未存成时内存呈现与 DB 不一致」对用户界面主面（首页卡片/标题/搜索）不成立——退出同步冲刷 + updatedAt 键缓存 + 中间态三守卫（组字/只读入口/标题值拷贝）构成三重屏蔽；拖拽与进程中断两场景明确不存在。 2. 真实残余两项（均无数据损坏、均自收敛）： 写失败分歧（S1/S2）：写失败后变异驻留内存派生，至下次成功 persist 或重载才收敛；有 ErrBadge/notice 用…
- **确诊：设置页返回后列表顶栏实心栏遮挡（页面过渡机制不一致）**（2026-12-02，原 diagnose_settings_topbar.md）：编辑页过渡（昨晚根治集，参照机制）vs 组件页过渡（设置/备份/语言/诊断/图片页，现行 Nav::go + 栈式快照）；处置：笔 1（Nav 骨架）：arm_unload 非编辑路改为提交语义——到时任务内清 leaving、翻 page 到目标、打 TRANS {name} -> committed gen={g} + POST + CENSUS + LATE×3（与编辑路同口径，diag 补齐）；新增 begin_page_lea…
- **页面过渡一致性全面审计（2026-11-24 14:17 用户问询）**（2026-12-02，原 diagnose_transition_consistency.md）：问题：从图片页（灯箱页）到编辑页、以及其他各页面之间的过渡动画有没有统一。 方法：全量读码清点（main.rs Nav 状态机 + 各页组件渲染 + styles 动画规则）， 量测口径为 box Chromium（probe_page_transitions ①–⑨）；真机专属现象 （iOS 滚动钳制等）不在本审计结论面内。；处置：现象：Settings/Backup/Image 三页的进/出场动画只挂内容层

# 探针过期/自坏 7 支改锁行为（体检修复线5，2026-12-11）

> 状态：证据层修复记录 · 适用端 Web · 基线 main `4a3e1b01` · 分支 `fix/probe-expired-7`
> 结论状态：历史证据
> 来源：分面3 `audit/editor-web` 报告 §三登记 7 支（与产品缺陷 A1–A4 分开）。
> 方法：本地 dist `moment-web-8744da10ef`，Chromium headless-shell + WebKit（playwright-core，
> WebKit 须先 `source ~/workspace/tools/probe-env/ensure-env.sh`）。逐支先复现基线红、再改判、再复跑。
> 结论：**6 支全绿，1 支（inline_geometry）只剩 A3/A4 真异常 3 红锁行为**，未放宽产品判据。

## 逐支账

| 探针 | 基线红 | 定性与改判 | 复跑 |
|---|---|---|---|
| probe_inline_geometry（L3 ondemand） | 9 | 6 项任务39 样式融合有意改值（highlight radius6/pad3、code radius8/pad5.63/boxH19.38）旧精确契约过期：改锁行为不变量（同中心/内距对称>0/圆角>0/盒高∈[字号,28px 行高]），精确令牌归 probe_md_style_fusion 单源；余 3 项 A3 公式面 centerDelta −10.77/−11.09 + A4 相邻高亮 gap0 为真异常，保持红 | 3 红（A3/A4） |
| probe_inline_paint（L3 nightly） | 1+超时 | 标签胶囊化（pad7/底色/圆角999）任务39 有意改动，旧「无胶囊」断言改锁胶囊行为（内距对称/圆角/底色/字色）；重进超时定因：点卡中心落标签 chip 未进编辑页，改点标题文本+重试，重进断言不锁呈现面（预览/编辑）只锁高亮+标签再派生 | 全绿 14✓ |
| probe_click_dead（L1 nightly） | 3 | 卡 6 vs 5：种子回填追加 demo_mix「周末小旅行计划」（dualwrite 同口径），改锁标题集各恰一张；`EDIT page enter` 为 trace 档行（Diag 分级默认关），种子页显式开 `moment_diag_trace_v1`，并加编辑页已进入行为断言 | 全绿 22✓ |
| probe_drag_pickup（L1 nightly） | 3（复现 4，含跟指假红） | 拾起框半径旧期望 4 过期：无面文本走墨界预览形 PREVIEW_RADIUS=14，落定后量测改锁 14±1.5（实测 13.99）；drag pickup/drop/cancel 为 trace 档行，两上下文显式开 trace；跟指固定 170ms 采样落弹簧途中假红（13.67），改落定轮询锁最终跟指（实测 max 1.37） | 全绿 41✓ |
| probe_scroll_perf（L3 ondemand） | 崩 | 自坏：harness 重构漏导入 `crc32`，补导入。复跑 count=100：导入/滚动帧流/搜索针/开篇四断言过（帧 p95 等为记录值、非断言，不作性能达标结论） | 全绿 4✓ |
| probe_tap_targets（L3 nightly） | 超时 | 使用指南种子 MD 化全块 .md-hit 无常驻 .ed-line：关手势提示→点尾块进编辑→回车至空段→输 /，斜杠行类名 .slash-item→.slash-row（26 行）；块菜单 scrim 类名 .card-menu-scrim；返回后 h1 就绪门；正文行（.md-hit 28px）非控件，排除出 40px 点击域（旧 ed-line 同口径），铬件 137 元素全达标 | 全绿 14✓ |
| probe_editor_bg_seam（L3 nightly） | 超时 | tap 被 splash 覆盖拦截：加开屏就绪门+tap 有界重试；今日分组折叠、夹具篇在「展开 N 条」内，openMemo 先展开；ROOTSET/SCROLLTRACE 为 trace 档行，种子页开 trace；横幅锚旧「gap 恒16」过期：手势提示条占底槽 lift=72，改锁堆叠公式 gap=16+lift、跨面扣 lift 等值 | 全绿 24✓ |

## l1_manifest 对账

- 7 支 tier/level/live 与现行登记一致，无需改档：geometry/scroll_perf 保持 ondemand
  （geometry 仍锁 A3/A4 红、scroll_perf 为性能记录），其余 nightly；click_dead/editor_bg_seam
  自服务 live=false 不变。
- lock_contract：inline_geometry、tap_targets 由 structure 改 behavior（改判后锁行为不变量/
  控件点击域，不再锁旧形态数值）；其余 5 支已是 behavior。
- A3/A4 修复后 inline_geometry 应转绿，届时再议升 nightly；本线不预升。

## 未验

- 真机 Safari/系统键盘（本机 Chromium+WebKit 引擎口径，非真机终判）。
- 全量门禁未跑（各线合流后合批）；本线只跑 7 支定向探针。
- scroll_perf 帧率数值仅记录，未与原生对照判达标。

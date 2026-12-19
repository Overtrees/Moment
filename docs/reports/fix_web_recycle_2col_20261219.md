# Web 回收页双列适配（线 AQ）

> 状态：证据层线报告 · 适用端 Web · 最近核对 2026-12-19
> 结论状态：现行

## 一、实报

用户 2026-12-19 19:39 真机实报：Web 的回收页没适配双列。

## 二、定因（代码通读 + 实测）

双列机制本身在位且多形态实测成立：

- iOS 谓词单点 `SubpageTier.recycleColumns`（MomentSubpageLayout.swift:155）：内容可用宽 ≥2×202+20=424 双列。
- Web 同谓词面：`.page-content.cq` 容器 + `@container (min-width: 424px)`（panels.css），`.recycle-entries` 双列网格（槽距 20、列宽下限 202 同源）。
- 生产归档（戳 112719268b）WebKit/Chromium 双引擎真路径量测：横屏 852 条目网格 `396px 396px`、桌面 1280 `490px 490px`、旋转竖→横即时重判、竖屏 393 单列——非空态双列成立。

缺口在**空态**：Web 空分支（recycle.rs 空集走 `.backup-card > .recycle-empty`）不在任何双列网格内，概要卡与空态卡恒全宽堆叠；iOS 同病已由 SPB-2 根治（空态入双列网格，概要卡与空态卡并排，MomentRecycleBin.swift 空分支 LazyVGrid）。Web 漏对齐——空集大屏看不到双列适配，与用户所见一致。修复前量测：横屏两卡各宽 812 上下堆叠。

## 三、根治

- recycle.rs：空集时 `.recycle-body` 加 `empty` 类（多选态不入空类，空集本无编辑钮）。
- panels.css 424 容器段：`.recycle-body.empty` 双列网格（1fr 1fr、槽距 20、顶对齐，与 iOS LazyVGrid 同几何），卡下距归零由槽距承接；窄档无此段、两卡全宽堆叠逐值不变。
- Diag 决策行（L2 布局决策）：入页量测容器内容宽与条目网格实际 display，记 `RECYCLE layout twoCol=<0|1> usable=<px> display=<grid|block|none> empty=<0|1> src=recycle`，判据镜像 424 单源，真机日志可逐面读双列落定。

## 四、验证

- 探针 probe_subpage_rail 新增空态夹具断言（行为锁：宽档两卡并排同顶、列宽≥202；窄档堆叠）：横屏 plain/notch 双档 PASS（sumW=410 emptyW=410），竖屏 stacked PASS；负对照旧 CSS 横屏两档红（两卡 840 全宽堆叠）。
- 同景图（WebKit 本地渲染，`~/workspace/your_files/recycle-2col-20261219/`）：web-land-recycle-empty-before（两卡 812 堆叠）/ after（396+396 并排、槽距 20）/ web-port-recycle-empty-after（353 堆叠逐值不变）/ web-land-recycle-entries-after（非空网格不回归）。
- verify_rustweb §39 增锁：空态网格 CSS frag + rsx 空类 frag。
- verify_rustweb ALL PASS（首轮 §51 因 shell PATH 无 cargo 假红，补 PATH 重跑全绿）。
- 合入 `2c68c725`→main `5f15c81d` 已推送；部署戳 `72438a7ffc`（天气双 key 注入核对 matches），verify_live 字节全等、L1 37/39：`probe_recycle_bin` 单跑 ALL PASS（整档期导航抖动假红），`probe_idb_split` 前归档 112719268b 双跑同红（本机 WebKit 环境红，已登记 `tests/l1_known_red.txt`）。
- 并行线 AO/AP 随后部署戳 `137030090d`（含本修复，wasm 内 `recycle-body.empty` 在位）；verify_live(137030090d) 字节全等、双 key matches，L1 38/39：`probe_recycle_bin` PASS；`probe_idb_split` 转绿（基线 drift，该探针本机双向抖动，登记保留）；`probe_storage_mode` 整档红、单跑复跑 ALL PASS（多页接管时序抖动假红，与本修复面无关）。产品真红 0。

## 五、真机终判点

- Web 横屏打开回收页（空集）：概要卡与空态卡并排双列；有条目时条目双列网格不变。
- 日志判据：`RECYCLE layout twoCol=1 usable=812 display=grid empty=0`（有条目）/ `empty=1`（空集）。
- 竖屏回收页逐值不变（单列堆叠）。

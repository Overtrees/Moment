# 组版报告 0.9.90（build 117）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-30 组版。基线 = main `ed0a3d9c`（0.9.89 尖），worktree
Moment-release-0990 / 分支 release/0.9.90。仅原生合流两线：
行内公式上屏末环整机制替换、诊断覆盖普查锁。**Web 不在本
版**——生产戳保持 `31d34a597a`，无 Web 构建/部署动作。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言（组版后编号） |
|---|---|---|---|
| 1 | fix/math-display-link | 行内公式呈现末环根治（0.9.88 真机实报：斜杠「行内公式」插入 → 改内容 x66 → 回车 → 整行空白、回首页重进仍空白、点原位可回编辑态；用户 20:36 终令「加诊断留痕，同时做这块的渲染根治」、20:36 后明令「不许再修再打补丁」）：整链通读逐环对账以排除法定罪——插入/文本模型/core 切分/分支回路/命中/bounds/失效重绘/pending 呈现逐环 proven 无罪，断点 = **快照图内容**：旧产图 = 离屏 webview（−4000）+ didFinish 即快照 + ready 不验内容，空白捕获被同路 certify 成 ready、换入透明附件致整行空白、重进复用空白条目恒不恢复（主线一度主推的「翻转早 ready 54ms 竞态」被重进证据证伪作废）。根治 = 整机制替换两件：① 产图验证式收口（窗内底层 alpha 0 承载、绘制等待递增 → 快照 → inkPixels 墨迹验证、无墨重拍 3 次终败 reason=blank、ready 唯一写入点只收 ink>0 且记行带 ink=）；② 承载自持失效（Coordinator 直订 store $version 经单点 swap 交付、MdSegsView @ObservedObject 观察链整支退役删除零残留、表格单元格同得）。留痕永久化：MD build 构建行（段态/attach/bounds）、attach via 分面、MdDisplayRegistry + 行面 display 键（只由活承载 UITextView 同步 = 上屏实态唯一源）。场景升格：math_render_roundtrip 斜杠路第一优先、五路独立门禁（continueOnFailure、单路失败不掩后续路）、新增 reentry 重进格、disp 期望改产品原文（键含字面换行——主线桥跑第 2 步红裁定 = 断言侧错、产品键单源无分叉，本线改断言并登记）。前置半区（态迁移 vs 管线）随本线定罪关闭 | [180] MD180 六锁（负对照四项恰红）；场景结构锁 MD180-6 |
| 2 | feat/diag-coverage-census | 诊断覆盖收口（用户 2026-11-21 硬规矩「每功能模块、每页面接入诊断日志」+ 2026-11-26 原生与 Web 全面对齐令；2026-11-30 用户追问「没落地？」）：普查实测基线 514 记行点 / 23 注册面 / 9 探针，产出覆盖矩阵（模块 × 迁移/终态/判读/失败四列）；新文件 MomentDiagCoverage.swift 为声明真值源，与源码双向对账（文件认领恰一、注册面认领恰一、探针认领恰一、记行锚行首词界实存、判读键实存、无 warn/error 记行点模块 failNote 必填、豁免模块 exempt+cover 必填）——新模块/新页面/新文件不入清单即红，覆盖自此为构建门构造强制、不再靠记性分批补（变异负对照五项恰红）；本线顺手补回收页/权限页两面判读位。登记盲区：天气呈现、视频块呈现无判读位（后续批）、实况灵动岛/锁屏呈现（等用户个人 Developer 账号） | [181] DC181-1/2（构建接线 + 普查本体） |

各线全账见各自报告：fix_math_display_link.md（整链对账
表 + 机制替换构造 + 留痕清单与判读法）、
diag_coverage_census.md（覆盖矩阵 + 缺口归属总表 +
§七合流注意）。

**交付门（公式线，用户 20:36 终令）**：本版装机后主线先
连桥自跑斜杠实报路径判读（见 §三 ①），未绿不宣布公式
收官——不以静态绿/场景绿替代真机实报路径绿。

## 二、合流对账（逐项实测）

- **合流序**：`d1505972` 合流 1 = fix/math-display-link
  （尖 0f0af1be + 报告 711c5794，基线 5c0eca07；仅
  verify_ios.sh 尾段冲突——SK/SP 组与 MD 组同锚点尾
  插，解法 = SK/SP 在前、MD 组整段续后改号；Swift 四
  文件自动合并，.math/.mediaBig 夹具并存复核在位）；
  `511a7916` 合流 2 = feat/diag-coverage-census（尖
  81e45a61，基线 5c0eca07；verify_ios.sh 39 处冲突：
  38 处计数同改 + 尾段 DC 组尾插；build-app2.sh 自动
  合并**检出失真**——Coverage 提及 63≠65、新遍克隆缺
  0.9.89 两新文件、两遍缺 Coverage 条目，整文件弃合
  并结果、按 DC 变换口径自 main 版机械再生：每遍清单
  在 MomentDiag.swift 后增 Coverage 条目 ×64 + 克隆
  Diag 遍为 Coverage 遍（primary/diagcoverage.o）+
  链接清单增 diagcoverage.o，审计不变式全过（65 遍 ×
  每遍 65 文件、Coverage 提及恰 65、diagcoverage.o
  恰 2、纯增 128 行零删））；组版对账笔（见下）。
- **组号顺延**：两线同自编 [178]。按合流序定号：MD
  顺延 **[180] MD180**、DC 顺延 **[181] DC181**；组头
  普查 = [65]–[179] + 恰 {180, 181}、零删零改（[153]–
  [155] 为注释式组头、原样在位）；尾汇总行续至
  [181]。改判仅及组号、锁名前缀（MD178→MD180、
  DC178→DC181，含 python 输出前缀与场景序锁变量）与
  段头沿革注，判据串/锁值一字不动。
- **构建计数统一 65**：构建文件 64（0.9.89）+ Moment-
  DiagCoverage.swift = **65**。全仓再扫恒等：冲突 38
  处计数（63/64 两侧）同改 65、ok 串遍数文 29 处
  （`（64 遍` 形、首扫模式漏网）、SP179-6 与 DC181-1
  随扫、TS95 python 侧文件提及计数（`sh.count != 64`
  形、二扫抓出）——改判后全文件 `= 63 ]`/`= 64 ]`/
  `63 遍`/`64 遍`/`!= 64` 残留为零；历史叙事计数
  （62→64 沿革、37→38 合流账等）原样不动。
- **DC 清单增补**（组版对账笔、DC 报告 §七清单）：清
  单增 `editor.blockRow#display`（MD 线 display 键、
  editor 条目 readout）与 `IMG present`（SK 线记行、
  media 条目 anchors）两行；另 home 条目补认领
  MomentHomeHeader.swift / MomentHomePerf.swift 两
  文件（SP 线 0.9.89 新增、DC 基线未及——普查首跑
  `file claim x0` 恰红后补入，属集合对账改判、判据
  不变）。增补后 DC181-2 普查自洽全过。
- **场景普查对账**：UITest 实册 27 景（与 0.9.89 同
  数——MD 线只改 math_render_roundtrip 结构不增景：
  步序/门禁形态由 MD180-6 锁、B25-11 want 集逐名复
  核恒等）；桥注册表 18 景不变（B27-2 在位）。
- **判数对账（实测）**：本机预检（临时副本摘中段产
  物门、仓库文件未动）全量实跑 **1030 判 = 1024 ✓ +
  6 ✗**，6 红全为无构建产物类环境红（ipa/Assets.car/
  开屏 ×2/语言包/SG49-4，与 0.9.89 基线同集）；较
  0.9.89 本机 1022 判恰 +8 = MD180 组 6 + DC181 组
  2。五语 516 键未动。
- **tree 全量冒烟 / ipa / 推送**：见收口附注（待补记）。

## 三、装机判读格（0.9.90 首跑）

- **① 公式上屏（本版主判、置顶）**：主线装机后先连
  桥自跑 `math_render_roundtrip`——**斜杠路**逐项判
  读：`MATH inline ready` 行带 **ink>0**（空白捕获
  不再可能 certify）、预览行 attach **via=store**、
  行面 **display 键 attach:1**（图已入串上屏实态）、
  **reentry 重进格**同判（回首页重进仍在屏）；五路
  独立门禁全绿才算场景过。真机手测终判：斜杠「行
  内公式」插入 → 改内容 → 回车，公式即时在屏；回
  首页再进仍在屏；点原位可回编辑态。**以上未绿不
  宣布公式收官**（交付门，见 §一）。
- **② 图片驻留（0.9.89 §三 ① 结转）**：桥跑
  `image_bigset_pin_direct` 三相（温相 12/12、重进
  via∈{pin,cache}、逐出后 disk 全集回填）；真机开
  12+ 图篇读 `IMG pin`/`IMG present`：在席面 via 只
  许 pin/cache，无 disk/raw；目检零骨架帧。
- **③ 滚动帧账（0.9.89 §三 ② 结转）**：桥跑
  `home_scroll_perf` 三档（13/100/1000）取帧账 +
  六桶总账 + footprint；真手指滚动后回读 SCROLL-
  PERF 会话行与长帧构成，sbEval/sbSample 占比在此
  判读（显著才另立 cure 批、不显著销账 unknown）；
  三档数值回填 fix_home_scroll_perf.md §6。
- **④ 0.9.88 结转格（未跑者顺延标注、不冒充已
  验）**：桥首跑 `bg_apply_instant`（trig=change 在
  位、窗口内 trig=initial 零）；实况起止行 + 划掉
  收敛 `reason=system` 回读；BGBAND 三态/键盘两
  态、BGFILL fy 自洽、极端图 BGSEAM ok=1；GC 场
  景 12 步复跑；recycle_bin_roundtrip 结果补取
  （0.9.87 会话 runId `2523cf68-5867`）。（注：
  0.9.89 §三 ③ 中 math_render_roundtrip 对照判读
  项已由本版 ① 以新结构场景取代，不再单列。）
- **⑤ 后续待派/回填**：首页封面 P2 独立批（封面专
  用小桶解码——动清晰度口径，基于本版 main 派）；
  Web 对照两档（tests/probe_scroll_perf.mjs 于
  Simular Box 跑 100/1000 档回填）；DC 登记盲区后
  续批（天气呈现/视频块呈现判读位）。

## 四、bump 与产物

- bump：build-app2.sh 两字面 0.9.89→0.9.90 /
  116→117；设置页关于行 `Text("0.9.90")`（三面普查
  恒等由 verify 版本一致锁守）。
- ipa / tree 冒烟 / 推送账：见收口附注。

## 收口附注（2026-11-30）

- **tree 冒烟 ALL GREEN**：tree 克隆 worktree reset 至组版
  尖 `c0bfc36f` 实跑 smoke_ios.sh 全量：cargo test
  --workspace **312 passed / 0 failed**（22 suites，tree 复跑
  实测求和核实）；verify_ios **1034 ✓ / 0 ✗**，组 **[65]–[181]
  ALL PASS**——[180] MD180、[181] DC181 在全量类型检构建下
  全绿；判数与组版对账预期逐值一致（0.9.89 tree 1026 +
  MD/DC 增量 8 = 1034）。
- **首跑两事（如实账）**：① 首轮 cargo 步
  `bomb_package_imports_via_staging` 红——定因 = /data
  94% 满 ENOSPC（新 worktree target 落盘压顶所致、非代
  码问题）：按自决口径清理可再生内容列账（release-0989
  rust/target 2.0G + 其 app/build 132M + 主克隆
  rust/target 2.7G，共约 4.8G；未动源码克隆/git 历史/
  用户数据/钥匙串），单测复跑 ok 后整轮复跑全绿。② 构
  建步抓出 MD 线声明序错误一处（组版修复笔 `c0bfc36f`：
  MdTextGroupView 声明序与三调用点同形——该线本地仅
  parse 级自检未及、tree 全量类型检首跑定点，与 0.9.89
  骨架线类型误名同型教训），正序后复跑全绿。
- **ipa**：13,145,094 B，md5
  `3939517149170d99c104292ef8270d8a`，无 PlugIns；包内实读
  0.9.90 / build 117 / com.canopies.moment /
  MinimumOSVersion 17.0。已落
  `~/workspace/your_files/Moment-0.9.90.ipa`（分片拉取后与
  tree 原件 md5 双向一致）。
- **合流与推送**：合流笔 `dbbd121e` 入 main；本附注笔后随
  main 推送、ls-remote 核一致（推送实绩由组版线回报主线
  为准）。

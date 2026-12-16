# 组版报告 0.9.88（build 115）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-30 组版。基线 = main `6d87de28`（0.9.87 尖），worktree
Moment-release-0988 / 分支 release/0.9.88。仅原生合流三线：
换图即时生效根治、公式渲染链判读面 + 认领确定性 + 快照看门
狗、实况活动全链排查两修。**Web 不在本版**——生产戳保持
`31d34a597a`，无 Web 构建/部署动作。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言（组版后编号） |
|---|---|---|---|
| 1 | fix/bg-apply-instant | 换图即时生效第四轮根治（0.9.87 装机终判：高度/带区已解，换图仍须回首页重进才生效）：全链实证定界 proven——断点在承载订阅一环：`bgValueSink` 把 `$bgColor`/`$bgImageFileId` 经 map 丢弃发布值、sink 内同步回读模型，而 @Published 在 willSet 发射、回读恒得旧值，旧值与 apply 的 (色, fid) 成对幂等账相等被静默吞掉（无 BGAPPLY 行）；唯一能应用真值的是 viewWillAppear 出现支（setter 落定后读）——「慢一拍、重进即好」的全部来源。双证：FontHub `traitOverrideSink` 明文注释记同一语义且正确取闭包入参、全仓 sink 普查背景 sink 唯一独犯。主线真机旁证已验（18:55:21 `EDIT bg image change fid=att-7759163d` + IMG load ok 后无 BGAPPLY，该 fid 的 BGAPPLY 直到 19:03:16 才随重进加载簇出现，device-proven）。根治 = 传播收一条（sink 只置合并门→下一主轮转以模型现值经 `syncBackground(source:)` 单点直达层、触发面仅 initial/change）+ viewWillAppear 出现重同步整支退役 + apply 去记忆化（删 hasApplied 与成对早退）+ BGAPPLY 全账（trig + fid/色值 + via 派生来源）；真实路径防回归 = 桥场景 `bg_apply_instant`（第 17 景：在席编辑器经选图同入口 `setBgImage` 连换三态真图、不关编辑器、窗口内 trig=initial 零容忍） | [175] BA175-1..5；改判分账 BG173-2（触发面三→二）、BG173-3（账格式随迁）、BG164-5（计数锁升级具名文件集锁）、B27-2（景数 16→17）、SH172-1（fid 铸造抽共用单点 scenarioFidMint） |
| 2 | fix/math-render-chain | 公式渲染异常重构级根治（0.9.87 装机实报：点完成按钮后完全没有任何渲染效果；前轮 FC174 只修认领一环、归因 inferred 即发版）：主线连桥综合定界——认领全数 ok=1 但系统性 try=3、渲染段（失焦→预览分支→公式出图）Diag 零记行（blur 零命中）为盲区、数据面无损、$$ 块公式非聚焦时渲染正常。本线：渲染全链永久记行（`EDIT md enter/leave/branch`、`MD parse`、`MATH inline queued/ready/failed/timeout`、textgroup attach）+ peek 无副作用判读面（行面 branch/math 状态）+ 认领入窗门（未入窗不投递不计尝试、入窗钩因果交付；FC174 守恒、回车路 try=1 锁）+ 快照串行队列 6s 看门狗（回调丢失强制失败终态、不再恒 pending 零记行）+ 真实路径场景 `math_render_roundtrip`（五段对照夹具 + Done/回车/斜杠三路）。功能断点半区（态迁移 vs 管线）由装机首跑场景对照步定罪（设计如此、判读法见线报告 §五） | [176] MR176-1..6（组版顺延改判，见 §二）；B25-11 目录普查登记 math_render_roundtrip（二十六景） |
| 3 | fix/live-activity-chain-audit | 实况活动全链排查两修（用户 2026-11-30 令全链复核：调度/内容/样式/生命周期/ops 五环逐格对账）：查实两缺口根治——① 设计 §5.5 定值 `relevanceScore 50` 在 start/update/end 三处 ActivityContent 全漏写（内容整体替换口径下漏写即回落 0）→ 常量单点三处同值补齐；② 系统侧结束（用户划掉/系统回收）全仓无观察面、账面恒假（更新打空靶、划掉后实况不再现）→ `activityStateUpdates` 观察 + 收敛单点 `reconcileSystemEnded` + 调度纯核心 `externalEnded()` 清账（在飞计数保留、不杀唤醒语义）、Diag `reason=system`/`result=system` 记账。阻塞登记（不硬造）：四形态样式代码齐备但扩展不入包（BUNDLE_WIDGET_EXT=0）、真机仍无样式黑条，样式本体与推送更新同卡用户个人 Developer 账号；设计无 widgetURL（零命中、无链接面可坏）；ops 无实况步名（远程关停属新规格、不发明） | [177] LA177-1..3（组版顺延改判，见 §二） |

各线定因、负对照与行为等价账全账见各自报告：
fix_bg_apply_instant.md、fix_math_render_chain.md、
fix_live_activity_chain_audit.md。

**不含分账**：公式功能断点半区的最终定罪（装机首跑场景
对照步，见 §三 B——判读面与看门狗已使停滞可判读、不可
再现「零记行黑箱」）；实况样式本体（卡个人 Developer
账号）；定界符内侧回车自动闭合（增强项待用户裁，基线
行为双端一致登记不改）。

## 二、合流对账（逐项实测）

- **合流序**：`98e470e9` 合流 1 = fix/bg-apply-instant
  （零冲突）；`7d512daa` 合流 2 = fix/math-render-chain
  （仅 verify_ios.sh 尾区一处冲突——两线同编 [175] 新组
  段同锚点尾插，源码面零交集；MomentBridgeUITest.swift
  自动合并且经 B25-11 全量普查复核恒等）；`e5f94d3f`
  合流 3 = fix/live-activity-chain-audit（基线 0.9.86、
  verify_ios.sh 两处冲突——LA 组内嵌 swiftc 表驱动测
  试块与 BG173-5 同型块交错：两线共用同形 swiftc 定位
  段被 git 判为公共段，LA 组段被夹入 BG173 组中段；
  以分段拼接解：BG173 段（heredoc→定位段→编译判）
  整段归位、LA 组整段移至 MR176 之后定号 [177] 并补
  自有定位段，`bash -n` 通过、ok 计数与冲突并集逐值
  恒等、组头序 [173][174][175][176][177] 逐一在位）。
- **组号撞号顺延**：BA 与 MR 同编 [175]、LA 自编
  [173]（与 BG173 撞）。按合流序定号：BA 留 **[175]
  BA175**、MR 顺延 **[176] MR176**、LA 顺延 **[177]
  LA177**；终态组号连续，总汇总行已续至 [177]（中段
  [116] 与 [165] 后阶段门等历史汇总行原样不动）。改
  判仅及组号、锁名前缀与段头沿革注（MR 段头已注定号
  沿革、LA 段头原文已含顺延说明并补 0.9.88 定号）；
  **判据串/锁值一字不动**——组头普查与 main 逐行
  diff：恰增 [175][176][177] 三行、零删零改。
- **场景普查对账**：两线各动的普查锁合流后以实注册
  表为准复核恒等——B25-11 UITest 目录普查：合并后
  catalog 恰 26 景（含 math_render_roundtrip）、名集
  与期望恒等、构造器 enum 定义集 == 引用集、每景步
  ≥1 + 断言 ≥1（本机以同脚本逻辑全量复跑 IDENTICAL）；
  B27-2 桥场景注册表：17 景（含 bg_apply_instant）、
  `BridgeScenarioDescriptor(` 计数恰 17。两锁均已在
  本机 verify 实跑绿。
- **判数对账（实测、非约数）**：本机 harness（摘中段
  阶段汇总门一行、仓库文件未动）对组版尖全量实跑：
  执行 1013 判 = 1007 ✓ + 6 ✗，6 红与 0.9.87 基线逐
  项同集（ipa 不存在 / Assets.car / 开屏向量 ×2 / 语
  言包产物 / SG49-4，全为新 worktree 无产物环境红）。
  与基线同法实跑（999 判）对账：恰 +14 = BA175-1..5
  + MR176-1..6 + LA177-1..3，编号判零删（组头普查
  另证）。tree 冒烟（产物齐备）预期 **1017 ✓ / 0 ✗**
  （= 1003 基线 + 14 新判），以实跑为准。版本一致判
  本机实跑绿——「✓ 版本 0.9.88（脚本与设置页一致，
  build 115）」。
- **棘轮复核**：PD73 实测 CNT=405（帽 406）/ FLOOR=35
  （登记）/ PRES=1407（帽 1408），与 0.9.87 逐值相同，
  帽未动。
- **五语键**：三线零语言包改动，516 键随基线不变。
- **版本字面三面普查**：build-app2.sh 的
  CFBundleShortVersionString / CFBundleVersion 两字
  面 + 设置页关于行 `Text("0.9.88")`，三面同笔 bump
  0.9.87→0.9.88 / build 114→115；仓内其余 `0.9.87`
  字面均为注释/沿革记述（装机实报出处），不属版本
  字面、未动。
- **cargo 预期**：三线零 Rust 改动，cargo test 基线
  302 不变（tree 实跑为准）。

## 三、装机后验收清单

> 判读分工：桥读/桥景由主线装机后实跑，用户手感/目检
> 项由用户真机终判。A–C 段为本版三线格，D 段为 0.9.87
> 结转格（顺延标注、原文口径、不冒充已验），E 段为历
> 版结转。

### A. 换图即时生效格（BA175，线 1 报告 §四/§五）

1. **桥首跑场景 `bg_apply_instant`**（第 17 景）：在
   席编辑器经 `setBgImage` 同入口连换三态真图
   （fill/stretch/extend）+ 换色/清除，全程不关编辑
   器；判读面 `editor.background` 应用面与模型目标
   面同读恒等、Diag `BGAPPLY trig=change` 在位且
   fid 为新值、`BGFILL` 随行、**窗口内 trig=initial
   零容忍**（防重进自愈冒充）。
2. **判读分工**：只有 EDIT 换图行、无 BGAPPLY =
   链断在承载；有 BGAPPLY 无 BGFILL = 派生段断；
   trig=change + 新 fid = 链通（本版起 BGAPPLY 为
   全账格式 trig/fid/color/via，旧 `src=` 格式已退
   役、桥读勿按旧式样找行）。
3. **用户真机复验格**（与场景互证）：打开任一篇 →
   底表换图/换色/移除，不退出编辑页当场变。

### B. 公式渲染格（MR176，线 2 报告 §五）

1. **桥首跑场景 `math_render_roundtrip`**：取
   `uitest_get_result` 全账。**对照步先判半区**：
   非聚焦行行内公式的 math 状态——unrequested =
   预览从未请求（分支/解析面，查同窗 `MD parse`
   行有无 Math 段）；pending 且无 ready/failed =
   管线停滞（本版起应有 `MATH inline timeout` 行
   兜底、按其 reason 判）；failed = 按 reason 环
   修；branch≠preview = 分支判据面（查 `EDIT md
   branch` 行）。块级公式对照同景内比对。
2. **Done 路三行序**：`EDIT donecapsule done` ≤
   `EDIT md leave` ≤ `EDIT md branch … preview`
   三行齐序 + `MATH inline queued→ready`；缺
   leave = resign 未达 didEndEditing；leave 有而
   branch 缺 = 行重评断。
3. **回车路认领**：`EDIT focus claim … ok=1
   try=1`（入窗门兑现；try>1 = 未兑现或真失败，
   行内 ok 序列全账判读）。斜杠路看 textgroup
   attach 行（ready 有而 attach 缺 = 换串面断）。
4. **用户真机复验格**（与场景互证）：打开含行内
   公式的篇 → 点任一行内公式段进编辑 → 点完成
   → 公式应即呈渲染态；Diag 应见 donecapsule
   done → md leave → md branch preview →
   （首渲时）queued/ready/attach 全链。

### C. 实况全链格（LA177，线 3 报告 §六）

1. **划掉收敛（新）**：桥调用起实况条后在锁屏划
   掉它 → Diag 应出 `BRIDGE live end
   reason=system`（操作类另有 `OPS live end …
   result=system`）；紧接再发任一调用 → 条**重新
   出现**（新 `BRIDGE live start`、非 refresh 空
   转）——划掉后不再现即②修未达。
2. **起止行回读**：桥活动一轮（起条→步名 refresh
   →约 5s 静默窗 `BRIDGE live end
   reason=idle-timeout`、OPS live 起止成对）；
   relevanceScore 50 无 Diag 面（静态锁 LA177-3
   已锁三处同值写入，装机不另判）。
3. **样式面登记**：锁屏/灵动岛四形态样式仍卡个
   人 Developer 账号（扩展不入包），本版不判读、
   勿以无样式长黑条记本版回归。

### D. 0.9.87 结转格（顺延、未验）

0.9.87 §三 A/B 段背景格（BGBAND 三态 + 键盘两态
covered=yes、BGBAND/BGFILL 自洽、极端横图 BGSEAM
ok=1 三行齐 + 双外观/过滚）——其中「换图即时生效」
一项已由本版 A 段 supersede（判读口径以 A 段全账
为准），余项顺延结转；C 段公式认领格（回车 10 次
ok=1、高亮段同路、定界符负对照、数据面 notes_get
终判）——认领判读口径已被本版 B 段 try=1 新口径
覆盖，余项（负对照/数据面）顺延结转；D 段 GC 景
12 步复跑格顺延；0.9.86 会话 `recycle_bin_
roundtrip`（runId `2523cf68-5867`）结果补取顺延
（结果存设备端、待前台窗口取）。

### E. 历版结转（原文口径结转、不冒充已验）

0.9.87 §三 E 段全项顺延：公式格（SL166 + MG167）、
标题图标梯度格（SL166）、背景图八格（BG164；满幅
口径以 0.9.87 A 段判读）、面纱四格（BG170）、实况
调度七格（LA165）、回收多选与 QQ 格（RM160/
QC162）、设置景七步 SW161、回收全环 RB151、指南
刷新 GR163、重做光标 RC158、单删真机复走 DC159、
三指提示条 UB156、头像长按五格 AP157、图片空态
EO153、审计真机路径 F5/F6、权限页四景、图片 disk
hit 等。

## 四、文档门禁尾巴（独立一笔）

CI run 46403081452 唯一红步 = 文档门禁：
docs/archive/bg/feat_bg_image_option.md 引用主仓不存在
的 docs/archive/bg/eval_bg_image_option.md（评估报告原
件在 Moment-eval-bgimage worktree）。处置 = 评估报
告补入主仓 docs/reports/ 收口引用，**独立一笔提交**
（与本版功能提交分开、合流后落于 main），本节单列
记账。

## 收口附注

- **tree 冒烟 ALL GREEN**（2026-11-30，tree 克隆对组版
  尖 `62f273ba` 实跑 smoke_ios.sh 全量）：cargo test
  --workspace **312 passed / 0 failed**（tree 复跑实
  测；§二预期 302 的口径更正——三线确零 Rust 改动，
  但基线 main 已含 Web 回收页线合流笔 `5037213b` 带
  入的 Rust 测试增量，302→312 为基线差、非本版增
  量）；verify_ios **1017 ✓ / 0 ✗**，组 **[65]–[177]
  ALL PASS**——[175] BA175 五锁、[176] MR176 六锁
  （顺延改判）、[177] LA177 三锁（顺延改判）在类型
  级构建下全绿；判数与 §二对账预期（1003 基线 + 14
  新判）逐值一致。
- **ipa**：13,016,932 B，md5
  `1bdb56faf9dca459df543a64e115cbea`，无 PlugIns；包
  内实读 0.9.88 / build 115 / com.canopies.moment /
  MinimumOSVersion 17.0。已落
  `~/workspace/your_files/Moment-0.9.88.ipa`（拉取后
  与 tree 原件 md5 双向一致）。
- **合流与推送**：合流笔 `f6239e5f` 入 main；文档门
  禁尾巴独立一笔 `f225738c`（eval 评估报告补入，
  见 §四）；本附注笔后随 main 推送、ls-remote 核一
  致（推送实绩由组版线回报主线为准）。

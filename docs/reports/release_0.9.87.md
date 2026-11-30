# 组版报告 0.9.87（build 114）

2026-11-30 组版。基线 = main `62c444c7`（0.9.86 尖），worktree
Moment-release-0987 / 分支 release/0.9.87。仅原生合流三线：
背景子系统整面重构、背景填充第三态（极端短缺模糊延展带）、
行内公式回车焦点认领根治。**Web 不在本版**——Web 回收页同
步线独立收官待部署（其 §8 瘦身处置另行），本版不等待、不合
它；生产戳保持 `80fc0c1d6d`，无 Web 构建/部署动作。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言（组版后编号） |
|---|---|---|---|
| 1 | fix/bg-bottom-band-5 | 背景子系统整面重构（0.9.86 装机终判：底部带区第五度复现——深色下黑带、复量 26.3pt 与 0.9.85 逐值同 + 换图即时生效回归）：定界 proven = BGHOST 帧满幅 393x852 而内容不到边，两代架构共同面只剩「合成活在 UIHostingController 的 SwiftUI 根里、托管安全区传播压底」；一行案 `safeAreaRegions=[]` 已否决（只治帧协商、留已实证回归的传播面）。新架构 = UIKit 直挂层 `MemoBackgroundLayerView`（帧钉容器 bounds、子层 layoutSubviews 恒 = bounds）+ `BgFillPolicy` 填充判定（够高图 aspectFill 逐值不变／不够高图 scaleToFill 帧宽钉死只纵向拉伸、等比放大裁切无分支）+ `syncBackground` 命令式应用单点（三触发、幂等、BGAPPLY 记行）+ 运行时自量测 BGBAND（渲染层底部 30pt 采样 covered 判读）/BGFILL 记行；解码桶 backgroundMaxPixel 2800→4096 保拉伸清晰度、模糊半径按参考长边 2800 锚定防 BG170 观感漂移、bgCache 48→80MB；Form B 双托管、MemoBackgroundView、MemoBgVisualLayer、T.bgImageVeil 整组退役零残留 | [173] BG173-1..5；改判 BG164-3/4/7、BG168-1/2/3、BG169-1/2/3、BG170-3、BG171-1/2/3、SB-16（判据本体不变、量面随迁） |
| 2 | fix/bg-extreme-blur-band | 背景填充第三态（用户 2026-11-30 18:04 裁定 (c) 模糊延展带、18:06 质感硬要求）：BgFillPolicy 三态化——fy>2.5 入 extend（恰 2.5 仍 stretch）：本体等比居中不变形、未覆盖区由图缘条带拉伸 + 同源追加模糊延展填满、交界羽化渐变掩码交叉淡化、面纱照旧；自然度由 BGSEAM 渲染剖面阶跃判读（阈值 BgExtendPolicy.maxRowStep、质感四参数单点可调）；新增判读行 BGSEAM。非极端两态逐值不变 | [173] 组内扩判（BG173-3/4/5 量面随迁）+ 新增 BG173-6；未新开组 |
| 3 | fix/inline-math-enter-vanish | 行内公式回车后渲染消失根治（0.9.86 装机实报）：数据面 proven 零丢失（core 分裂重解析往返保全、新增 split_products_preserve_atomic_segs 单测）；根因 = BlockTextView 焦点认领消费支（拆/并/插行/转块/撤销共用）丢弃 becomeFirstResponder 返回值、无条件清 focusBlockId、无重试无记账——新块未入窗时认领静默丢失、源块滞留编辑态、该行永不回 MD 预览分支（0.9.48 已硬化初始落焦、同型第二发）；根治 = consumeFocusRequest 认领单点（成功才投递、失败不清请求、≤3 重试、didMoveToWindow 补认领、Diag `EDIT focus claim` 记账），旧裸认领整组退役。斜杠菜单 24 项 × 结构编辑矩阵普查全格销账；定界符内侧回车两半字面 = 基线行为（Web 同）登记不改 | [174] FC174-1..4（组版顺延改判，见 §二） |

各线定因、负对照与行为等价账全账见各自报告：
fix_bg_bottom_band_5.md、fix_bg_extreme_blur_band.md、
fix_inline_math_enter_vanish.md。

**不含分账**：Web 回收页同步（独立线、另行部署）；极端档
质感四参数的真机微调（线报告 §八-4 回路，装机目检后单点
调参、不动结构）；图片页宿主同型钳制观察项（历版登记，
本版不动）。

## 二、合流对账（逐项实测）

- **合流序**：`1d17a028` 合流 1 = fix/bg-bottom-band-5
  （零冲突；该线改动原以未提交形态留其 worktree，组版前
  已代为落笔 `a2a37346` 入分支，9 文件与线报告交付账逐
  项一致）；`a9dda05c` 合流 2 = fix/inline-math-enter-
  vanish（仅 verify_ios.sh 尾区一处冲突——两线同编
  [173] 新组段同锚点尾插，源码面零交集）；`01f03aa1`
  合流 3 = fix/bg-extreme-blur-band（基线 = 线 1 尖、叠
  合无分叉；verify_ios.sh 一处冲突——极端线在 BG173-5
  后续插 BG173-6、与合流 2 已入的 [174] 段同锚点，按并
  集解：BG173-6 归 [173] 组内、FC174 段整段随其后，两
  段 `fi` 收尾逐一补齐、`bash -n` 通过）。
- **组号撞号顺延**：线 1 与线 3 同编 [173]。按合流序
  BG 留 **[173] BG173**（线 2 在组内扩判至 BG173-6、不
  新开组）、FC 顺延 **[174] FC174**；终态组号 [65]–
  [174] 连续，总汇总行已续至 [174]（中段 [116] 历史汇
  总行原样不动）。改判仅及组号与锁名前缀 + 段头沿革注
  （已注入脚本 [174] 段首及标题行内）；**判据串/锁值一
  字不动**——实证：改判后 FC 段与原线段逐行 diff，除改
  判行（组号/锁名/沿革注）外差异为 0；BG173 段与两线
  原段逐行 identical（含线 2 扩判行）。
- **判数对账（实测、非约数）**：本机 harness（摘三处阶
  段汇总门、仓库文件未动）对组版尖全量实跑：执行 999
  判 = 993 ✓ + 6 ✗，6 红与 0.9.86 基线逐项同集（ipa 不
  存在 / Assets.car / 开屏向量 ×2 / 语言包产物 /
  SG49-4，全为新 worktree 无产物环境红）。与基线同法
  实跑（993 判）逐签 diff：编号判 716→726 恰 +10 =
  BG173-1..6 + FC174-1..4、编号判零删；非编号行 −4 全
  为产物展开行（基线 worktree 有旧 ipa、产物内容行展开
  为多行 ✓，新 worktree 无产物收并为单行 ✗）。tree 冒
  烟（产物齐备）预期 **1003 ✓ / 0 ✗**（= 993 基线 +
  10 新判），以实跑为准。另：版本一致判已在本机实跑
  绿——「✓ 版本 0.9.87（脚本与设置页一致，build
  114）」。
- **棘轮复核**：PD73 实测 CNT=405（帽 406）/ FLOOR=35
  （登记）/ PRES=1407（帽 1408），与 0.9.86 逐值相同，
  帽未动。
- **五语键**：三线零语言包改动，516 键随基线不变。
- **版本字面三面普查**：build-app2.sh 的
  CFBundleShortVersionString / CFBundleVersion 两字面 +
  设置页关于行 `Text("0.9.87")`，三面同笔 bump
  0.9.86→0.9.87 / build 113→114；仓内其余 `0.9.86` 字
  面均为注释沿革记述（装机实报出处），不属版本字面、
  未动。

## 三、装机后验收清单

> 判读分工：桥读/桥景由主线装机后实跑，用户手感/目检
> 项由用户真机终判。A–C 段为本版三线格，D 段为 0.9.86
> 结转的 GC 复跑格，E 段为历版结转（原文口径结转、不
> 冒充已验）。

### A. 背景整面重构格（BG173，线 1 报告 §十一）

1. **BGBAND 桥读判读**：设图篇编辑页三态（图/色/默认）
   + 键盘升/落两态，桥读 Diag `BGBAND bottom=…
   covered=yes` 恒成立；任一 covered=no 即带区未根
   治、按线 1 报告定界续查（本版起不靠截图当唯一终
   判）。
2. **换图即时生效**：底表选图/选色/移除，不退出编辑
   页当场变；桥读 Diag 应新出 `BGAPPLY fid=…` 行（图
   面 src=cache|async、色面 src=color、默认 src=
   default）。
3. **BGFILL 自洽**：桥读 `BGFILL fid=… mode=… fy=…`，
   fy 与该图宽高比自洽（够高 fill fy=1／不够高
   stretch fy = 帧高/幅宽渲染高）；过滚/回弹不露底、
   双栏同查。

### B. 极端短缺图格（BG173 扩判，线 2 报告 §八）

1. **极端横图一例**（4:3 或更扁）：主体不变形（圆/
   人脸不拉长）、延展带与图面衔接无硬缝、主色调/亮
   度交界连续；桥读 `BGFILL mode=extend fy=…
   extreme=1` + `BGSEAM maxstep=… ok=1` + `BGBAND
   covered=yes` 三行齐。
2. **深/浅两外观各一格**（面纱覆全幅后整体一体）。
3. **键盘升/落两态 + 过滚**：延展带恒在位、不露底。
4. 质感目检若觉延展过柔/羽化过宽过窄，只动
   BgExtendPolicy 单点四参数（stripFraction /
   extraBlurRatio / featherPt / maxRowStep），不动结
   构——回主线另线调参。

### C. 公式焦点认领格（FC174，线 3 报告 §五）

1. **公式段回车连做 10 次**：MD 段落内行内公式点预
   览 → 回车拆块连做 10 次，每轮渲染不消失、光标跟
   到新块；桥读 Diag 每轮应有 `EDIT focus claim …
   ok=1`（ok=0 后同轮收口 ok=1 亦合格；出现 try=3
   耗尽行即不合格、回查）。
2. **高亮段同路一轮**：`==文字==` 段回车拆块，渲染
   与落点同判。
3. **负对照一轮**：定界符内侧回车 → 两半字面（基线
   行为）→ 退格合并 → 公式渲染恢复，数据面完整。
4. **数据面终判**：桥读 notes_get 用户公式测试篇，
   公式文本完整在段内（预期如此，线 3 桥读时 app 在
   后台未办、装机后补）。

### D. GC 景 12 步桥复跑格（0.9.86 §三 B 结转）

桥景 `attachment_gc_roundtrip` 全跑（12 步、末步
`run_reclaim_accounting` 三分对账）：全步绿 + 新铸
fid 实证 + 越界恒 0；本 run 场景 fixture 已按 SH172
新铸口径，回收边界硬锁在位。

### E. 历版结转（原文口径结转、不冒充已验）

0.9.86 §三 A 段背景格口径已被本版 A/B 段 supersede
（BGHOST 帧行随 Form B 退役、不再回读）；0.9.86 §三
C 段继续结转：公式格（SL166 + MG167）、标题图标梯
度格（SL166）、背景图八格（BG164；满幅口径以本版
A 段判读）、面纱四格（BG170）、实况调度七格
（LA165）、回收多选与 QQ 格（RM160/QC162）、历版结
转余项（设置景七步 SW161、回收全环 RB151、指南刷
新 GR163、重做光标 RC158、单删真机复走 DC159、三
指提示条 UB156、头像长按五格 AP157、图片空态
EO153、审计真机路径 F5/F6、权限页四景、图片 disk
hit 等）。

## 收口附注

- **tree 冒烟 ALL GREEN**（2026-11-30，tree 克隆对 release
  尖 `4453c213` 实跑 smoke_ios.sh 全量）：cargo test
  --workspace **302 passed / 0 failed**（tree 复跑实测；
  冒烟脚本以 pipefail 为门；302 = 301 基线 + 公式线新单
  测 split_products_preserve_atomic_segs 1）；verify_ios
  **1003 ✓ / 0 ✗**，组 **[65]–[174] ALL PASS**——[173]
  BG173 六锁（线 2 扩判 + BG173-6）、[174] FC174 四锁
  （顺延改判）在类型级构建下全绿；判数与 §二对账预期
  （993 基线 + 10 新判）逐值一致。
- **ipa**：12,955,692 B，md5
  `69018c3f4a416a624c233153b62a23b2`，无 PlugIns；包内
  实读 0.9.87 / build 114 / com.canopies.moment /
  MinimumOSVersion 17.0。已落
  `~/workspace/your_files/Moment-0.9.87.ipa`（拉取后与
  tree 原文件 md5 逐值一致）。
- **推送**：组版期间 Web 回收页线先行入 main 并部署
  （`07d59f29`，生产戳另进 `31d34a597a`、其账见该线报
  告），故本版以合流笔 `5037213b` 入 main（非快进；两
  面零交集、core 交集仅 model.rs 注释改判），附本收口
  笔，PAT 通道推送、ls-remote 核远端尖与本地一致。本
  版自身无 Web 构建/部署动作。

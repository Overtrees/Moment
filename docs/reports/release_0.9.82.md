# 组版报告 0.9.82（build 109）

2026-11-30 组版。基线 = main `ed6c501`（0.9.81 尖），worktree
Moment-release-0982 / 分支 release/0.9.82。仅原生合流两线（均为
0.9.81 装机复报的根治线）：重做落点真实路径派生重构、单删闪退呈
现段重构。**Web 本版不动**——生产戳保持 `80fc0c1d6d`，无部署动作。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言（组版后编号） |
|---|---|---|---|
| 1 | fix/redo-caret-real-path | 重做落点真实路径根治（用户 2026-11-30 12:46 在 0.9.81 真机复报：三指重做后光标仍落第一个字右边 @1 而非文末；12:53 重构授权）：定因 proven——[155] 的存储 selAfter 在真实路径上不可靠：组字提交不经馈入面（中文点候选只触发 textViewDidChange、模型冻结口径下馈入不在场），存储面至多见过组字会话开头的单字符碎片（loc 0 + count 1 = @1）；harness 四形态复现，形态 C 全字段命中真机签名（depth/merged/dedup/落点）。重构 = **步进时刻以条目载荷前后态的单单元文本差分派生重做落点**（`undoDerivedSels` 纯函数 + `selDeriver` 注入面 + 模型三重守卫），取值次序改 派生→记录→抓取，[155] 记录面降第二顺位；undo 方向与 selBefore 转存、映射门不动。Diag 证据面补齐：文本馈入全结果行 `feed text`（push/dedup/burst 同格落 sel/after） | [158] RC158-1..4；UR155-3 沿革改判（改指派生→记录新次序） |
| 2 | fix/delete-crash-0981 | 单删闪退 0.9.81 复发根治（用户 2026-11-30 12:50 真机复报；[141] 同名症状在两态新模型下复发）：桥实证定界——删除数据面 6ms 内落盘+提交完成、数据零损，崩点严格在「提交后、rows sync 落行前」的呈现段。呈现段重构 R1–R4：R1 toast 呈现延拍分周期（待呈现调度 + 轮次守卫，呈现与行更新分周期）；R2 动画作用域收口（.animation 只挂 toast 子树、List 不再被捕获）；R3 呈现段三段耐久打点（P1 派生行 / P2 对账同点 flushNow / P3 呈现行，复发时盘上最后一行定段）；R4 `home_row_delete_sync` 景量法修法（步 3 红裁定 = 场景基线未容纳预置待删条目的量法缺陷——改定向恢复 + 待删全集对账，判据不动）。终止形态 trap/系统终止分型与复现状态如实见线报告（本机无 iOS 运行时、真实 List 复现不可得，终判在装机格） | [159] DC159-1..5（组版改判，见 §二）；DC120-2 改判（flushNow 落点 4→5、P3 入账） |

各线定因、负对照与行为等价账全账见各自报告：
fix_redo_caret_real_path.md、fix_delete_crash_0981.md。

## 二、合流对账（逐项实测）

- **合流方式**：两线依次 `git merge --no-ff` 入 release/0.9.82
  （序 重做落点 → 单删呈现段）。文本冲突 **零**：两线文件面基本
  不交叠（MomentUndo/MomentEditorModel vs MomentHome/Moment-
  Library/MomentBridgeUITest），verify_ios.sh 尾部组块追加位经
  ort 自动并集（DC 组落 [157] 之后、RC 组随后），两组内容逐行
  保全；组号撞号以改判笔解（下条）。
- **组号重排台账**：两线同自编 [158]（RC158 / DC158）。按合流
  序顺延：先合流的重做线保 **[158] RC158**；后合流的单删线改判
  **[159] DC159**（verify 组头沿革注、ALL PASS 汇总行、单删线
  报告 §五改判注三处同步）。终态组号 **[65]–[159] 连续无缺号**；
  锁值/判据一字不动。
- **DC120-2 改判叠加一致性**：其沿革链在合流树上完整——落点
  3→4（fix_single_delete_crash 增提交点）→ 守恒 4（feat_recycle_
  bin 落点迁入 restorePendingDeletion）→ 4→5（本批 DC159 线增
  toast 呈现执行点 P3），计数锁 = 5 与 DC159-4「DC120-2 第五落
  点同点」引用逐值对齐。
- **本机对账**：verify_ios.sh **940 ✓ / 6 ✗**——基线（0.9.81 合
  流树）931 ✓ + RC158×4 + DC159×5 恰合；6 红与基线逐字同集
  （ipa 不存在 / Assets.car / 开屏向量 ×2 / 语言包产物 / SG49-4，
  全为本机无产物环境红）。swiftc -parse 五文件全过（MomentUndo /
  MomentEditorModel / MomentHome / MomentLibrary / MomentBridge-
  UITest）。类型面终验在 tree 冒烟构建段（见收口附注）。

## 三、装机后验收清单（§四格单）

> 判读分工：桥景由主线装机后实跑，用户手感项由用户真机终判。
> 0.9.81 §四第 2 格的 UR155 Diag 判据（redo 行无 `@0(fallback)`）
> 由本单第 1 格的 RC158 判据接替（派生痕 + 落点文末为正读）；
> 0.9.81 §四第 5 格（单删回归）由本单第 4–6 格的 DC159 新口径
> 接替（含 R4 景新形态）。

1. **重做光标终判**（RC158）：用户三指实滑——空块内拼音打一行
   字 → 三指左滑撤销（整行消失）→ 三指右滑重做，文本重现后
   **光标落文末**。Diag 判读：同轮 redo 余栈行 focus 应为
   `@<行长>+0`、不得再现 `@1+0`；步进前应见 `EDIT undo core
   derive side=undo`（派生命中痕）；打字时段可见 `EDIT undo
   feed text … after=@…` 行（碎片形态时 after 为碎片值属预期，
   落点已不由其决定）。
2. **撤销桥景回归**（RC158）：`undo_redo_roundtrip` 九步全过
   （派生与记录在场景形态逐值等价，预期零变化）；步 7
   caret_restored 仍为记录面判据（undo 方向未动）。
3. **多单元边界**（RC158）：跨块选区替换后撤销/重做的落点行为
   与 0.9.81 一致（派生守卫外、旧口径），无新增异常即可。
4. **单删呈现段真机复走**（DC159）：左滑删除一篇，Diag 应见连
   续行——`row delete tap` → `软删落盘` → `软删提交` → `APP
   home rows derived` → `APP home rows sync +0 -1` → `APP home
   toast present`，进程存活、toast 正常呈现、点撤销恢复本篇。
5. **单删景预置真实待删篇**（DC159，本版新增格）：桥跑
   `home_row_delete_sync` 前，先手删一篇用户真实备忘留待删集
   内，再跑景——景四步全绿，且跑后用户篇仍在集内（R4 量法修法
   的真机判读：定向恢复 + 全集对账在真实账面成立）。
6. **连删与恢复时序**（DC159）：连删两篇，toast 只呈第二篇
   （待呈现取消/轮次守卫的真机面）；删后立即（toast 呈现前）
   从回收页恢复该篇，toast 永不出现。
7. **闪退复发判读**（DC159）：若再现同类闪退，按线报告 R3 判
   读表读盘上最后一行定段，连同本报告回主线。
8. **三指提示条七项**（0.9.81 §四-2 UB156 结转）：三指点按/滑
   出 UndoGestureBar 提示条七项逐项——呼出 / 闪现 / 剪切 / 复
   制 / 粘贴随选区态 / 撤销 / 重做步进。（主线已见闪现日志
   `gesture bar show src=flash-redo` 在位，全项终判仍归用户。）
9. **设置景复跑**（0.9.81 §四-1 BR152 结转）：桥景
   `settings_surface_roundtrip` 复跑——步 4 双断言绿（route=
   (root) 在席 + navStackDepth 收敛）+ 步 5–7 补跑全过。
10. **附件回收桥景**（0.9.81 §四-3 结转）：`attachment_gc_
    roundtrip` 实跑全过（共享附件保留、定删后字节/名册收敛、
    待删篇引用保留三断言）。
11. **回收页全环**（0.9.81 §四-4 结转）：桥景 `recycle_bin_
    roundtrip` 全过（**恢复非最近一篇**为核心断言）+ delete 系
    改判景回归（delete_burst_roundtrip / delete_restore_
    roundtrip / snapshot_pending_window_restore /
    snapshot_deleted_rows_restore 按新模型判据全跑）；真机
    面：设置页回收行计数徽标随增删收敛、回收页四动作（进页 /
    单项恢复 / 单项定删二次确认 / 清空二次确认）、软删 toast
    点撤销恢复本篇、放任过期后备忘仍在回收页（负对照）、大字
    号档回收页行不溢出目检一格。
12. **头像长按五格**（0.9.81 §四-6 AP157 结转）：常态点按
    gated 不开选图器 / 长按约半秒进卡编辑态（Diag 头像识别器
    全程打点对读）/ 编辑态点按才出换图面 / 收尾蓝环消失 /
    桥景全链在位。
13. **图片空态三面目检**（0.9.81 §四-7 EO153 结转）：常态空态
    文案「长按编辑添加」三面（image/gallery/imgTextCard）一
    致、卡编辑态文案动作属实、长按进编辑态后点按出选图器。
14. **审计真机路径**（0.9.81 §四-8 F5/F6 结转）：设置页备份导
    出/暂存校验/导入提交三点真机走一轮（点按不冻结、backupBusy
    禁用在位）；冷启 Diag 页对读（archives 后台解码落地行、首
    启不卡顿面）。
15. **历版结转项**（不在本版口径内冒充已验）：权限页四景、图
    片 disk hit 判读、审计 §五复验余项继续结转。

## 收口附注

- **tree 冒烟**：bundle 通道同步（基点取 tree 实存尖 `cb27669`
  ——0.9.81 冒烟尖，delta bundle md5 `43441ab3` 对账一致），
  `smoke_ios.sh` 全量终跑 **ALL GREEN**（cargo test → FFI 重建
  → ipa 构建 → verify **950 ✓ / 0 ✗**、组 [65]–[159] ALL
  PASS）。本版**构建门修复零笔**（两线落线时的类型面/覆盖面在
  tree 构建段一次通过，对照 0.9.81 两笔）。
- **本机对账呼应**：合流树本机 verify 940 ✓ / 6 ✗（6 红为产物
  环境红同集）；tree 950 ✓ 的 +10 差与 0.9.81 同形态（产物在
  位时多面计数展开），组号终态 [65]–[159] 两地一致。
- **ipa 账**：`~/workspace/your_files/Moment-0.9.82.ipa`，
  12,801,770 B，md5 `50a863926eb051c0d4bcb2b8b2dd9f85`（与
  tree 原文件逐值一致），无 PlugIns；包内实读
  CFBundleShortVersionString 0.9.82 / CFBundleVersion 109 /
  MinimumOSVersion 17.0 / id com.canopies.moment。
- **Web 腿**：本版未动——无构建、无部署，生产戳保持
  `80fc0c1d6d`。
- **第三线未并入（留待 0.9.83）**：`feat/recycle-multiselect`
  （回收页多选模式，新组 RM158、五语 512→513 键）在本版 tree
  冒烟已启动且 ipa 已出包后收官，按主线裁定不返工、未并入
  0.9.82；其 [158] 撞号改判与键数锁对账随 0.9.83 组版台账。
- **推送尖**：见本笔提交后的 main 尖（ls-remote 核远端 == 本地
  尖为准）。CI 结果以 github-mail-watch 邮件为准，未冒充已验。

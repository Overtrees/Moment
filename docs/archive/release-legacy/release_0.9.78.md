# 组版报告 0.9.78（build 105）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-29 组版。基线 = 0.9.77 收口尖 `bc62320`（远端 main 已核），worktree
Moment-release-0978 / 分支 release/0.9.78。本版合流六线：搜索胶囊对齐 + 字重
两档互换、编辑页图片面加载架构重构、撤销面三项收口、桥腿回根 step 4 根治、
权限页两项根治、全面排查 8 批 32 项（含 Web F 域与 storage 契约面）。六线均
基线 96e1b47 落码，合流时逐处人工对账（见二），无整文件取舍。

**Web 随行**：审计 F 域改动（图片页标题截断 / 导出兜底 CSS / 死令牌清零 /
内联样式迁移）+ E-3 storage-worker 容错随本版部署，MOMENT_SQLITE=1 口径不
变；新生产戳登记于收口附注。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言 |
|---|---|---|---|
| 1 | fix/search-capsule-align | 胶囊两面图标定高正方盒对齐（展开 searchIconIn / 触发 searchIconOut 同喂点，Web flex 口径）；FontFactory.effectiveWeight 改判两档互换——legibility 开时正常档直取粗体档，preferredFont 委托派生整组退役 | [133] CA133（改判，见二）、FW94-1/2 改指 |
| 2 | fix/editor-image-face-refactor | MediaThumbStore 派生图落盘层（Caches/MediaThumbs、512MB LRU、动图跳过、原子写）+ diskImage 二级解析回填 + prefetch 文档序有界并发（信号量 4）+ prime 同 id 失效 + 逐出计数打点 | [134] IT134（改判，见二）、EDT-62 扩相（磁盘热重入） |
| 3 | fix/undo-view-sync-step7 | 桥景 step 7 量法修正（typeViaDelegateChain 按键盘同序直调委托，判据原文不动）；UndoSwipeEngine 三指手势单主投递（滚动视图级识别器 + pan 触点钳 1 + editingInteractionConfiguration=.none）；核心步进同态跳步 step-skip | [125] UR125 |
| 4 | fix/settings-bridge-return-step4 | 设置栈目的地改 navigationDestination(item:) 单份表示（转发绑定、item 值构造）+ SET route 路由迁移打点 | [126] BR126 |
| 5 | fix/permissions-page-two-fixes | 动作标示去玻璃圆包裹（占位 36×36 恒定）；本地网络结论落盘种子 + 已定论标记 + 进页/回前台自动活检复检（未定论不自动索取） | [135] PP135（改判，见二）、PU60-3 改判 |
| 6 | fix/audit-full-20261129 | 全面排查 8 批 32 项：A 编辑器（光标 UTF-16 换算单点/斜杠单点/粘图父锚等）、B 首页（状态栏收敛续期/列表序与身份单点）、C 设置（选包失败收口/暂存全出口清理/导出时刻命名保留 3 份/诊断导出动作时刻取数/天气自填 key 拒绝记账）、D 媒体（卡面字重收口/视频无源面与失败重试/图文空态图标/附件命中形）、E 数据契约（删除链落盘口径/种子自愈/ops 已知键判据/put_attachment 保 mime 同事务/swap 清 quarantine/worker 容错）、F Web（见 Web 随行）、G 横切（Diag 后台串行写/救援页快照读/无障碍标签/行内代码字重） | [127]–[132] AU127–AU132、verify_rustweb §39、storage 新测试 2 件 |

各线定因与负对照全账见各自报告：fix_search_capsule_align.md、
fix_editor_image_face_refactor.md、fix_undo_view_sync_step7.md、
fix_settings_bridge_return_step4.md、fix_permissions_page.md、
audit_full_20261129.md。

## 二、合流对账（逐项实测）

- **合流方式**：六线依次 `git merge --no-ff` 入 release/0.9.78（序 胶囊 →
  图片 → 撤销 → 设置桥 → 权限页 → 审计），逐线提交后即跑 verify 对账；
  冲突逐处人工裁决，无整文件取舍。
- **组号三处改判**（0.9.77 尖已有 [122] GS122 / [123] GS123 / [124]
  CH124）：CA123 → **[133] CA133**、IT124 → **[134] IT134**、PP127 →
  **[135] PP135**；UR125 / BR126 / AU127–AU132 不动。锁值/判据一字不
  动，全脚本交叉引用同步改指（PP135 含 PU60 段交叉引用一处），各组头注
  沿革；改后全脚本组号唯一性机械扫过（唯一双现 [73] 为 PD73 棘轮自扫字
  面、基线既有，非组重复）。ALL PASS 终表纳 [65]–[135] 全列。
- **胶囊段对位**：胶囊线基于拆分前基线改 MomentApp.swift 内 searchCapsule
  段，该段已随 0.9.77 拆分迁 MomentHome.swift——合流时 MomentApp.swift
  取 0.9.77 侧（段已迁出），两处定盒逐字对位迁入 MomentHome.swift 对应
  段（展开面 :2445 区 / 触发面 :2499 区）；CA 组取段改读 MomentHome.swift
  （与 SF116-1 同形）；FW94-1 取胶囊新锁值（UIFont.Weight( 构造恒 0）+
  0.9.77 的 MomentHome 取源。
- **FontFactory 同面两线对账**：胶囊线改工厂本体（effectiveWeight 互换字
  面）；审计线只改消费面（D-1 卡面三处、G-7 行内代码改走工厂出口），无
  工厂本体改动，两线不互退；HB91/SF116 计数随审计改判（SF116 残留普查
  106→103）与 FW94 改指在终树并存绿。
- **DT46-7 want_tot 对账**：审计侧数组为拆分前 17 元序，合流以 0.9.77 的
  19 元序为底叠加其实增（idx4 VIDEO 1→2 = D-2/D-3、idx11 BVIEWS 23→25
  = D-6），终值 [0,0,0,0,2,1,0,0,0,0,7,25,0,0,0,27,0,0,1]，终态实测绿。
- **计数锁/棘轮**：app .swift **58 个**（六线均未增文件：MediaThumbStore
  入 MomentMediaDecode、UndoSwipeEngine 入 MomentDrag）；棘轮 CNT=406 /
  FLOOR=34 / PRES=1408 逐值同基线、未抬帽。
- **同文件交叉**：MomentSettings.swift = 设置桥线（item 目的地 + route 打
  点）与审计线（C-1 选包失败支、C-4 天气文案降级）不同段自动合入、逐段
  复核在位；MomentEditorText/MomentEditorView = 撤销线与审计线 A/G 项不
  同段合入；MomentBridgeUITest = 图片线 EDT-62 扩相与撤销线 step 7 量法
  不同景合入；verify_rustweb §39 与 storage 两新测试随审计线入。

## 三、本机验证（合流终态）

- swiftc -parse：全 58 文件过（本机 Swift 6.4.2）。
- verify_ios.sh：合流终态 **871 ✓ / 6 ✗**，6 红与 bc62320 基线逐字同集
  （ipa/Assets.car/开屏 json×2/语言包/SG49-4 样本，皆产物缺失环境红，
  tree 构建后自清）；逐线增量 859 → 860（CA133）→ 861（IT134）→ 863
  （UR125）→ 864（BR126）→ 865（PP135）→ 871（AU127–132），源码面零新红。
- cargo test（RUSTUP_TOOLCHAIN=1.99.0）：全套绿（含 storage 新测试
  put_attachment_preserves_existing_mime / swap_library_clears_quarantine）。
- verify_rustweb.sh：静态节 **184 ✓**（含 §39），余红皆 dist 缺失环境项，
  Web 腿构建后全量复跑（见收口附注）。

## 四、装机后验收清单（§四格单）

1. **胶囊两格**：① 触发面与展开面图标/文本视觉中心齐平；② 系统「粗体文
   本」开 → 搜索胶囊文本与图标同步明显变粗，关 → 文本复原（Diag 应见
   FONT legibility 行）；全 App 正常档面同步互换为预期内。
2. **图片 disk hit 判读**（fix_editor_image_face_refactor §七判读表）：冷
   启首开多图篇见 thumb write 逐 fid + prefetch done；同篇重开/杀进程重
   开见 `IMG disk hit fid=` 逐 fid、无整篇冷解码列；换图后旧 fid 派生不
   被误供；桥景 image_reentry_cache_direct（含 evict/diskReentry 新步）
   全 pass。
3. **三指实滑 + step-skip**：编辑页键入后三指左滑当场回退（Diag 见
   `EDIT gesture swipe armed` + `EDIT undo route system-gesture` + 余栈
   −1）、右滑重做同理；编辑后辞焦再入、第一次撤销即回退真实步（可见
   `EDIT undo core step-skip` 行）；桥景 undo_redo_roundtrip 全 8 步复跑。
   已知代价：三指捏合复制/粘贴、三指点按菜单随系统面关闭（长按选区菜单
   面仍在）。
4. **设置桥景复跑**：settings_surface_roundtrip 步 4 转绿 + 步 5–7 补跑
   全过；同窗路由迁移序 `SET route ->bridge` → `SET route ->(root)` 完
   整。若步 4 再红，按 fix_settings_bridge_return_step4 §五读 SET route
   行定点。
5. **权限页四景**：首次点按允许（probe source=tap → state=ready → 浏览
   可用）；退页重进已允许（source=auto 复检、恒落浏览可用不落未检测）；
   系统设置关闭后进页（policy_denied=1 → 已拒绝）；从未请求过进页（无
   probe 行、呈未检测）；动作标示去包裹目检（占位/行高无漂移）。
6. **审计 §五复验法**（audit_full_20261129 §五 8 条）：emoji/ZWJ 光标落
   点、斜杠回车应用、列表项粘图；撤销删除断网不复活；同日连导两份文件
   名 distinct 且 exports ≤3 份、导入后无 import-pending.zip 残留、选包
   取消 Diag 分流；无效自填 key 文案降级；视频无源面/失败点按重试；诊断
   页开页后新行入导出；长列表停滚后状态栏 ~1 拍收敛；Web 长文件名图片
   页标题 12 字截断、导出 HTML 无 36px 缩进。
7. **0.9.77 §四结转项**中未闭环者（safe_mode 受限集余项、EDT-66、home
   回环、像素格目检等）继续结转，不在本版口径内冒充已验。

## 收口附注

- **本机全验**：swiftc -parse 58/58；verify_ios 终树双跑 871 ✓ / 6 环境红
  （红集与 0.9.77 基线逐字相同、零新红，唯一绿行差异 = 版本行自身
  0.9.77/104 → 0.9.78/105）；cargo test --workspace 全绿（两件审计新
  测试 `put_attachment_preserves_existing_mime`、
  `swap_library_clears_quarantine` 在列）；verify_rustweb 构建后全量
  **ALL PASS（200 ✓ / 0 ✗）**。
- **构建门修复二笔**（冒烟构建段拦下、同 0.9.76 flushNow 先例形态）：
  ① `5eddbaf`——EDT-62 磁盘相 Diag 窗口过滤把 `DiagEntry.ts`（Double
  纪元秒）误包 `Date(timeIntervalSince1970:)`，改直比 `$0.ts >= mark`，
  语义逐值等价；② `9fb6bd9`——设置目的地 `navigationDestination
  (item:)` 为 iOS 17+ API、与构建 target 恒 iOS 16.0 冲突，改可用性
  双形 `SettingsDestinationModifier`（iOS 17+ 走 item 单份表示 = 桥线
  根治形态、现行设备全覆盖；iOS 16 回退旧派生形），目标页构造收单点
  `SettingsSubPage`（七页逐项同序同体、双形共用）；BR126-2 改判「旧形
  隔离单例」锁（全文件恰一处且在回退支内、构造点计数 = 2），本机
  verify 871 不变。**target 是否抬 iOS 17 属产品裁定**，留用户一词：
  抬后回退支与隔离锁可整组退役。
- **tree 冒烟**：bundle 通道同步（/data 余 6.5G、未触发清理），
  `smoke_ios.sh` 全量 **ALL GREEN**（cargo test → FFI → ipa 构建 →
  verify 组 [65]–[135] ALL PASS）。
- **ipa 账**：`~/workspace/your_files/Moment-0.9.78.ipa`，12,609,099 B，
  md5 `e82f26dae2eb1f8cb293dcfede23005d`（与 tree 原文件逐值一致），
  无 PlugIns。
- **Web 腿**：合流树本机重建 dist（RUSTUP_TOOLCHAIN=1.99.0、
  MOMENT_SQLITE=1）——主 wasm 4,260,204 B（§8 预算 4,261,111 内、
  余 907 B、预算未放宽），归档 `releases/e332c6c04f`（净版）；staging
  注入天气双 key 后 deploy_api 部署生产（deployment 子域
  `cbc20c11`），staging 已 shred 销毁；verify_live **LIVE == ARCHIVE**
  （sw 戳 + wasm md5 双同），线上 index `__APP_CONFIG__` ×1。生产戳
  `484a669af1` → **`e332c6c04f`**（AF `f3d35a6689` → `367f940d9e`），
  CONTEXT.md 戳记同步。
- **推送尖**：见本笔提交后的 main 尖（ls-remote 核远端 == 本地尖为
  准）；CI 结果以 github-mail-watch 邮件为准、本报告不冒充已验。

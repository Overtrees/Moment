# 组版报告 0.9.81（build 108）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


2026-11-30 组版。基线 = main `b7a238a`（0.9.80 尖），worktree
Moment-release-0981 / 分支 release/0.9.81。原生合流九线：性能/数据
审计十批、孤儿附件回收、回收页两态模型、桥返回步 4 裁定、图片空态
重叠根治、撤销步 7 裁定、三指提示条、头像长按根治、Web 减重（同班）。

**Web 同班部署**：chore/web-wasm-slim（dioxus 默认 features 关停
−105 KB + 图片页缩放查看合入）与 0.9.80 已入仓未部署的天气 Web 面
一并上线；构建钉 rustc 1.99.0；§8 终态余量 67,852 B（合流树实
测；减重线单树口径 74,921 B，差 7,069 B 为天气/audit 合流增量，
见收口附注。口径：Web 无独立版本号，版本以生产戳为凭）。

## 一、本版内容（逐线）

| # | 线 | 内容 | 断言（组版后编号） |
|---|---|---|---|
| 1 | fix/audit-perf-data-20261130 | 性能/数据审计 F1–F10 十批：F1 搜索 haystack 整表缓存 + 命中 Set 化；F2 跨午夜分组缓存键加日期分量；F3 SVG 光栅队列看门狗（单作业超时弃置重建）；F4 图片失败重试复位单点；F5 备份导出/暂存校验/导入提交三整包重活下沉串行队列（设置页点按主线程冻结根治）；F6 Diag 冷启 archives 后台解码 + 落地合并；F7 准确性小批（字数同源口径/lastEditTs 落盘后推进/verifyStore 待删拆分）；F8 纪元戳同事务（Rust）；F9 导出原子落盘（Rust）；F10 editorDirty 在席标 + 冲刷补 willTerminate/内存警告两源 + attachmentData 抛错留痕（Swift）与 FFI 锁毒化恢复单点 + 导入迁移回执入回传（Rust） | [142]–[149] PD142–149；Rust 批 verify_rustweb §41/§42/§43（组版顺延，见 §二） |
| 2 | fix/orphan-attachment-gc | 定删回收孤儿附件字节（用户 2026-11-30 裁定 C-4）：storage `remove_memo` 同事务回收——引用普查（fileId 键 + items 条目两路）后逐 id 删字节行 + 名册回写；FFI 统计串透出（checksum 随导出面变更重生 bindings）；Swift 侧 `removeMemoWithReclaim` 漏斗包装（缩略图随源清 + Diag 记账） | [150] OG150-1..6 |
| 3 | feat/recycle-bin | 回收页两态模型（用户 2026-11-30 裁定）：软删只进回收集持久保留、8 秒撤销窗整套退役（toast 纯反馈 + 快捷撤销、过期零副作用）、定删只出 `commitPendingDeletion` 单漏斗（回收页删除/清空、桥永删、场景清理同路，漏斗内衔孤儿回收）；`notes_restore_deleted` 改任意待删篇可恢复（`restore_unsupported` 退役、`undoExpiresAtMs` 不再返回）；设置页数据区新增回收页入口（备份之后）+ 计数徽标；新桥景 `recycle_bin_roundtrip`（恢复非最近一篇为核心断言）；delete 系四景按新模型改判 | [151] RB151-1..7 |
| 4 | fix/bridge-return-step4-adjudicate | 设置景步 4 归属裁定（甲为主 = 场景驱动量法缺陷）：关页 route=nil 直写非产品路径，场景改走桥面 dismiss 产品路径；产品码零改动 | [152] BR152（双判据：route=(root) 在席 + navStackDepth 收敛） |
| 5 | fix/image-empty-state-overlap | 图片空态重叠根治：空态组合收 `MediaEmptyState` 单点（五语新键 media.edit_add_hint「长按编辑添加」为常态分流文案、卡编辑态保持动作属实文案），偏离面在分流单点收口 | [153] EO153 |
| 6 | fix/undo-step7-adjudicate | 撤销步 7 裁定（场景前提显式化）+ 重做光标根治（用户真机报：重做后光标落开头）：病灶 = 条目记录传递面——重做恢复的选区记录在条目传递中丢失/回退至 0；落码使 selAfter/selBefore 随条目记录完整传递，重做后光标回文末 | [154] US154、[155] UR155 |
| 7 | fix/undo-system-ui-feedback | 三指提示条（用户真机报：三指未调起系统 UIUX 交互提示）：系统三指快捷条在自绘编辑面无呈现路径，落自持等价提示面 `UndoGestureBar`（三指点按呼出常驻条 + 三指滑步进后同条闪现；剪切/复制/粘贴随选区态呈现，五语 edit.cut/copy/paste 新键） | [156] UB156 |
| 8 | fix/avatar-longpress-dead | 头像长按没反应根治（用户真机报）：SwiftUI 长按载体真机未触发整组退役，收编 DragPressEngine 同源 UIKit 单识别器（新文件 MomentAvatarPress.swift）+ 全程 Diag 打点；门禁全链（常态点按 gated、长按进编辑态）走桥景验收 | [157] AP157 |
| 9 | chore/web-wasm-slim | Web 减重：dioxus 默认 features 关停（−105 KB wasm）+ 图片页缩放查看/GIF 播放合入（2026-11-26 裁定范围含 Web）；§8 预算 4,261,111 不动、单树终态余量 74,921 B（合流树实测 67,852 B，见卷首注） | verify_rustweb §8 + §44（组版顺延，见 §二） |

各线定因、负对照与行为等价账全账见各自报告：audit_perf_data_
20261130.md（十批分册）、fix_orphan_attachment_gc.md、feat_
recycle_bin.md、fix_bridge_return_step4_adjudicate.md、fix_image_
empty_state_overlap.md、fix_undo_step7_adjudicate.md、fix_undo_
system_ui_feedback.md、fix_avatar_longpress_dead.md、chore_web_
wasm_slim.md。

## 二、合流对账（逐项实测）

- **合流方式**：九线依次 `git merge --no-ff` 入 release/0.9.81（序
  审计 → 孤儿（叠审计尖）→ 回收页 → 桥返回 → 图片空态 → 撤销步 7
  → 三指提示条 → 头像长按 → Web 减重）。冲突面：verify_ios.sh
  每线一轮（组块追加位 + 汇总行，并集解）；verify_rustweb.sh 两轮
  （审计 F8–F10 节与减重 imgzoom 节号，顺延解，见下）；回收页线与
  孤儿/单删线的 MomentLibrary 删除段三方交叠为最重一轮，按回收报
  告「合并面」收口（下条）。
- **Library 删除段合并面**（逐项处置）：① reload 再水化取两态全
  量登记（pendingDeletions + 回收集），孤儿线在此处的回收调用点
  随窗模型消失收口、commitPendingDeletion 漏斗内回收包装保留；
  ② softRemove 尾段并集——armDeletion 退役、presentUndoToast
  在位、0.9.80 单删根治的「软删提交」耐久行 + flushNow 保留；
  ③ 孤儿线直删 `remove(_:)` 整段删除（全仓零调用方，其独占键
  errbadge.delete_failed 亦删）；`removeMemoWithReclaim` 全仓恰
  一调用点（漏斗内）；flushNow 落点 4 处（DC120-2 按「主线计数
  4 + 回收的 restore 落点改判」对账）；窗机制标识（armDeletion/
  undoWindowMs/rehydratePlan）全仓 0 残留。
- **组号重排台账**（各线自编号与已发/同批撞号，组版统一顺延、
  逐组头注沿革、锁值/判据一字不动）：PD142–149 与 OG150 保持；
  RB137→**[151] RB151**（撞已发 UR137）；BR143→**[152] BR152**
  （撞 PD143）；EO144→**[153] EO153**（撞 PD144）；US150→
  **[154] US154**、AP150→**[157] AP157**（[150] 三撞 OG/US/AP，
  OG 保持）；UR151→**[155] UR155**、UB151→**[156] UB156**
  （[151] 两撞）。终态组号 **[65]–[157] 连续无缺号**；六份线报告
  与自检矩阵 §4.18 已追注改判。
- **rustweb 节号台账**：§40 天气保持；审计 F8 §40→**§41**、F9
  §41→**§42**、F10 §42→**§43**；减重 imgzoom §40→**§44**。终态
  节序 §40 天气 / §41 F8 / §42 F9 / §43 F10 / §44 imgzoom，
  bash -n 过。
- **构建文件链**：app .swift 59 → **61 个**（MomentRecycleBin.swift
  回收线 + MomentAvatarPress.swift 头像线）；三遍次级清单陈旧在
  合流审计中定点补齐（recyclebin 遍补 HomeRows+AvatarPress、
  homerows 遍补 RecycleBin、avatarpress 遍补 RecycleBin；
  MomentLiveOpsWidget 为独立 widget 遍按设计排除），终态每文件
  在 build-app2.sh 中 61 遍登记、61/61 全遍完整。
- **计数锁改判**（合流对账笔）：各分支自带 58/59/60 三种构建遍数
  期望合流混杂，按实树 61 统一改判（条件 32 处 + ok 文案 27 处 +
  B16-23/SD141-5/RB151-6 同步）；语义改判四处注沿革——OG150-4
  定删路径随两态模型收敛 def+1、RB151-1 锁点改指漏斗包装形、
  SD141-6 锚点由 arm 改指 toast 呈现且段界改指
  restorePendingDeletion。
- **五语包**：500 → **512 键齐平**（+10 recycle 族 −1 僵尸键
  errbadge.delete_failed +3 edit.cut/copy/paste；[9] 五包集合恒等
  锁绿）。
- **桥景注册**：14 → **16 景**（+attachment_gc_roundtrip
  +recycle_bin_roundtrip，两景皆高危），高危 8 → **10**（B27-2
  景数改 16、B67-6 高危数改 10，沿革已注）。
- **连接器文档同步**（回收线合并面第 3 项，仓外）：custom.
  moment-bridge/CONNECTOR.md 第 44 行 restore 语义已改两态模型
  口径（软删进回收页持久保留、无 8 秒窗；restore 任意待删篇；
  restore_unsupported 退役；undoExpiresAtMs 不再返回），两景
  （delete_restore_roundtrip / snapshot_pending_window_restore）
  描述同步改判，recycle_bin_roundtrip 已增补入册。

## 三、本机验证（合流终态，bump 前）

- swiftc -parse：全 61 文件过（本机 Swift 6.4.2）。
- verify_ios.sh：**931 ✓ / 6 ✗**；6 红与基线（b7a238a 净树实跑
  885 ✓ / 6 ✗）逐字同集（ipa/Assets.car/开屏 json×2/产物语言包/
  SG49-4 样本，皆产物缺失环境红，tree 构建后自清）；绿增量 46 =
  九线新组与改判锁净增（逐组对账见 §二）。
- cargo test（本机 rustc 1.99.0）：moment-storage / moment-core /
  moment-ffi 全绿（含孤儿回收 storage/ffi 新测与 FFI 契约 checksum
  对账）。
- verify_rustweb.sh：随 Web 构建段执行（部署前全跑，结果见收口
  附注）。
- 类型面终验在 tree 冒烟构建段（见收口附注）。

## 四、装机后验收清单（§四格单）

1. **设置景复跑**（BR152 判读）：桥景 `settings_surface_
   roundtrip` 复跑——步 4 双断言绿（route=(root) 在席 +
   navStackDepth 收敛）+ 步 5–7 补跑全过。
2. **撤销三格**（UR155/UB156 判读）：桥景 `undo_redo_roundtrip`
   步 7 全绿 + Diag redo 行无 `@0(fallback)`；**三指实滑用户终
   判**——重做后光标落文末、三指点按/滑出 UndoGestureBar 提示条
   七项逐项（呼出/闪现/剪切/复制/粘贴随选区态/撤销/重做步进）。
3. **附件回收桥景**：`attachment_gc_roundtrip` 实跑全过（共享附
   件保留、定删后字节/名册收敛、待删篇引用保留三断言）。
4. **回收页全环**：桥景 `recycle_bin_roundtrip` 全过（**恢复非
   最近一篇**为核心断言）+ delete 系改判景回归（delete_burst_
   roundtrip / delete_restore_roundtrip / snapshot_pending_
   window_restore / snapshot_deleted_rows_restore 按新模型判据
   全跑）；真机面：设置页回收行计数徽标随增删收敛、回收页四动
   作（进页/单项恢复/单项定删二次确认/清空二次确认）、软删
   toast 点撤销恢复本篇、放任过期后备忘仍在回收页（负对照）、
   大字号档回收页行不溢出目检一格。
5. **单删回归**：桥景 `home_row_delete_sync` 全四步回归全过
   （0.9.80 主格不回潮）。
6. **头像长按五格**（AP157）：常态点按 gated 不开选图器 / 长按
   约半秒进卡编辑态（Diag 头像识别器全程打点对读）/ 编辑态点按
   才出换图面 / 收尾蓝环消失 / 桥景全链在位。
7. **图片空态三面目检**（EO153）：常态空态文案「长按编辑添加」
   三面（image/gallery/imgTextCard）一致、卡编辑态文案动作属
   实、长按进编辑态后点按出选图器。
8. **审计真机路径**（F5/F6）：设置页备份导出/暂存校验/导入提
   交三点真机走一轮（点按不冻结、backupBusy 禁用在位）；冷启
   Diag 页对读（archives 后台解码落地行、首启不卡顿面）。
9. **历版结转项**（不在本版口径内冒充已验）：权限页四景、图片
   disk hit 判读、审计 §五复验余项继续结转。

## 收口附注

- **tree 冒烟**：bundle 通道同步（基点取 tree 实存尖 `13e0475`
  ——0.9.80 冒烟尖，delta bundle md5 `99adeda0` 对账一致；其后
  两笔构建门修复各以增量 bundle 续推，/data 余量未触发清理），
  `smoke_ios.sh` 全量终跑 **ALL GREEN**（cargo test → FFI 重建
  → ipa 构建 → verify **941 ✓ / 0 ✗**、组 [65]–[157] ALL
  PASS）。
- **构建门修复两笔**（组版构建段实红定界，均行为等价、已注沿
  革）：① `a6d7dc5`——审计 F10 的两 `.onReceive` 误接 Scene 级
  链尾（onReceive 为 View 专属、Scene 无此成员），移回根 View
  链尾；② `cb27669`——回收页 RecycleBinView 确认面误用 @State
  （工具链宏插件缺失），改嵌套 ConfirmState + @StateObject 定
  案口径承载，并把 verify [2] 的 @State 禁区由七文件拼接面改
  全 app .swift 树扫描（新文件漏面根治）。两红均为各线落线时
  本机 verify 测不到的类型面/覆盖面缺口，tree 冒烟构建段兜住
  （对照 0.9.80 零笔、0.9.78 两笔）。
- **ipa 账**：`~/workspace/your_files/Moment-0.9.81.ipa`，
  12,787,647 B，md5 `8436dd2a9c8b79b46282ae84263ea5dc`（与
  tree 原文件逐值一致），无 PlugIns；包内实读
  CFBundleShortVersionString 0.9.81 / CFBundleVersion 108 /
  MinimumOSVersion 17.0 / id com.canopies.moment。
- **Web 腿**：合流树本机重建 dist（RUSTUP_TOOLCHAIN=1.99.0、
  MOMENT_SQLITE=1；本机 clang 缺失已 apt 补装 18.1.3、blake3
  已补）——主 wasm 4,193,259 B（§8 预算 4,261,111 内、余
  67,852 B、预算未放宽；减重线单树口径余 74,921 B，差
  7,069 B 为天气 + audit 合流增量），verify_rustweb **205 ✓ /
  0 ✗ ALL PASS**（§8/§40 天气/§41 F8/§42 F9/§43 F10/§44
  imgzoom 全绿）。归档 `releases/80fc0c1d6d`（净版）；staging
  注入天气双 key 后 deploy_api 部署生产（deployment 子域
  `c0273bba`），staging 已 shred 销毁；verify_live **LIVE ==
  ARCHIVE**（sw 戳 + wasm md5 双同），线上 index
  `__APP_CONFIG__` ×1。生产戳 `e332c6c04f` → **`80fc0c1d6d`**
  （AF `367f940d9e` → `95881df0c1`），CONTEXT.md 戳记同步
  （随 `cb27669` 入仓）。
- **连接器文档**：custom.moment-bridge/CONNECTOR.md 的 restore
  语义同步已落（见 §二），仓外文件、不随本仓推送。
- **推送尖**：见本笔提交后的 main 尖（ls-remote 核远端 == 本地
  尖为准）；CI 结果以 github-mail-watch 邮件为准、本报告不冒
  充已验。

# feat_recycle_multiselect —— 回收页多选模式落地报告

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 立项：用户 2026-11-30 规格明示（回收页改多选模式），主线复述经用户确认无误；其后主线追加补充规格（13:18）：底部恢复/彻底删除两钮与页头钮同为**悬浮 chrome**（浮于页面之上、同层同法、不占列表布局流），样式全走现有样式变量（含文本样式），**形状按文本自适应**（宽 = 标签文本 + 左右内距、高 = 文本 + 上下内距，即悬浮胶囊成形口径），不写死宽高、不散落字面量。本线开工时尚未落码，底栏形态从未成形，直接按补充规格实现，无改判返工。
- 分支：`feat/recycle-multiselect`（worktree `~/workspace/Moment-recycle-multiselect`），基线 main `ed6c501`（0.9.81）。不推送、不出包，随 0.9.82 之后组版合流。

## 一、规格逐条落点

1. **页头编辑钮**：回收页经 ChromeView 新右槽传入铅笔图标钮（`Icons.pencil` 图标单源），与返回钮同 HStack 镜像位——横距 16 / 顶距 7 由 ChromeView 页头单点承接，钮体与返回钮逐值同形（f17 bold 图标 + 46 槽 + `glassControl(Radius.pill)`，共用 `headerIcon` 构建器）。无障碍标签 `recycle.edit`。
2. **三态切换**：点编辑进多选——左槽换全选钮、右槽换确认钮（`Icons.checkmark`，无障碍 `recycle.confirm`）；点确认退出多选并清勾选，两槽复原。三态由 `headerState` **单点派生**（`.normal` / `.selecting(allSelected:)`，自模式 + 全选态派生），左槽/右槽/底部动作钮三消费面只读此派生，无散写条件。
3. **多选与全选翻面**：行整行点按勾选/取消（行首勾选圈：已选 `checkmark.circle.fill` 走 `T.accent`、未选 `circle` 走 `T.textSecondary`，皆图标单源）；全选钮点按把当前页（回收集全集，本页即全量列表）全勾、钮文案翻 `recycle.deselect_all`（取消全选）；取消全选清勾选、文案翻回 `recycle.select_all`。两键为文字钮，五语新立（见第三节）。
4. **清空回收页整面退役**：入口行、清空确认支、专属 Diag 行（`RECYCLE purge_all`）、专属语言键（`recycle.empty_all` / `empty_title` / `empty_msg`）全删，grep 零残留（RM160-3 锁全 app 源码 + 五语包）。连带退役的还有单篇确认两键（`recycle.purge_title` / `purge_msg`）——行内定删钮退役后单篇确认面无消费方，按尾巴清零口径同批摘除（僵尸键反向扫描同守）。
5. **页面级悬浮动作钮**：卡片内恢复/彻底删除钮撤除，普通模式卡片只展示（标题 / 删除时间 / 块数）。多选模式下 ZStack 底缘浮置动作钮对——**恢复左下 / 彻底删除右下**，横距 16 / 底距 7 与页头 HStack 横距/顶距镜像，与页头悬浮钮同层同法、**不占列表布局流**（内容侧仅多选态补 64 底让位防末行被钮体遮挡，普通态逐值不变）。成形走悬浮胶囊口径（`actionCapsule` 单点）：宽随标签文本 + 左右内距 18、高随文本 + 上下内距 12（与诊断页归档胶囊同口径），f14 bold、`glassControl(Radius.pill)`，**不写死宽高**（RM160-7 锁段内无 frame 宽高）；样式全走令牌（accent / danger / 次级色）与 FontFactory/.system bold 登记形。未勾选时两钮置灰（disabled + 文案转 `T.textSecondary`）。
6. **批量语义**：批量恢复逐条走 `Library.restorePendingDeletion(id:)` 共享核心（与首页 toast 撤销、桥恢复同体，RM160-4 锁页面调用点恰一）；批量定删逐条走 `commitPendingDeletion` 定删单漏斗（孤儿附件回收在漏斗内自动同享）；执行序按行集呈现序定序（`selectedInOrder`，不随 Set 迭代序漂移）。定删保留 C6 形态二次确认底表，标题/消息换批量键（`recycle.purge_batch_title` / `recycle.purge_batch_msg`，消息带已选篇数 {n}）。恢复/定删完成均退出多选（经 `exitSelecting` 单点：清勾选 + 退模式 + Diag 行）。
7. **空态**：回收集为空保持现行空态卡，编辑钮不显示（`headerTrailing` 以 entries 非空为守）；集空时 `headerState` 恒普通态。
8. **Diag**（硬规矩）：`RECYCLE select_begin n=` / `select_end` / `select_all n=` / `select_none` / `restore_batch n=` / `purge_batch n=` 六行新立，进页 `RECYCLE enter n=` 沿用；单篇三行（restore id= / purge id= / purge_all n=）随面退役。不记正文。
9. **桥景核对**：`recycle_bin_roundtrip` 全程走 Library/桥工具面（softRemove → 桥 restoreDeleted → commitPendingDeletion 漏斗），不触页面按钮面；设置 UITest 的 `openRecycle` 仅导航动作、签名未变。核心断言「恢复非最近一篇」（non_latest）与跨窗负对照（no_expiry_delete）未动，**无需改判**（RB151-7 在全量 verify 中绿）。

## 二、实现清单

- `MomentRecycleBin.swift`：页态承载 `ConfirmState` → `RecycleUIState`（selecting / selection / confirmPurgeBatch 三件同宿，ObservableObject + @StateObject 定案口径不变）；新增 `headerState` 派生、`pruneSelection`（行集变化后勾选集对账摘除失效 id）、`exitSelecting`、`selectedInOrder`、`headerLeading` / `headerTrailing` / `headerIcon`、`floatingActions` / `actionCapsule`；行改纯展示 + 多选勾选形态；确认面改批量专用；清空行删除。
- `MomentSettings.swift`（ChromeView）：新增可选双槽 `leadingOverride` / `trailing`（AnyView?，默认 nil）。左槽非 nil 时替换返回钮、右槽非 nil 时在 Spacer 后呈现；**其余设置族页面不传参、渲染逐值不变**（SA78-1 的 ChromeView 段 `padding(.top, 7)` 恰一、R31-3 的 glassControl 普查文件面均未触动——新钮 chrome 全部落在回收页文件内）。
- 五语包（`rust/apps/web/lang/*.json`）：删 5 键（empty_all / empty_title / empty_msg / purge_title / purge_msg）、加 6 键（edit / confirm / select_all / deselect_all / purge_batch_title / purge_batch_msg），512 → **513 键五包齐平**、{n} 占位符跨包一致、僵尸扫描零（新键皆有字面引用；深检「原生字面引用 331」两版同值的成因已查明：旧单篇消息的字典参数字面量 `"title"` 曾被扫描计为一枚伪键，本批随该调用退役消失，与 −5/+6 相抵，非引用丢失）。

## 三、verify 改判账

- **RB151-5 改判**（注沿革，锁族在位意图不变）：Diag 针由单篇行改指批量两行（restore_batch / purge_batch，进页行不变）；键族清单十键 → 十一键（退役五键摘除、多选六键新立）。
- **RB151-1 无需改判**：页面 `commitPendingDeletion` 计数仍为 2（文件头注一处 + 批量确认面调用一处）≥ 2 在位；`restorePendingDeletion(id:` 恰一（批量循环单调用点）。
- **SF116-2 无需改判**：新文件 `.font(.system(` 残留仍恰 6 处且全 bold 白名单形（勾选圈图标改走 FontFactory 出口、不入残留集），全树残留恒 109。
- **新组 [160] RM160**（本线自编 [158] RM158；0.9.83 组版按合流序顺延改判 [160] RM160——[158] RC158 / [159] DC159 已在位，锁值/判据不动）：
  - RM160-1 页头状态机单点（派生恰一 + 三消费面针）；
  - RM160-2 卡片按钮零残留（CardPressStyle / confirmPurgeId / 单篇 Diag 行计数 0 + 行形态针）；
  - RM160-3 清空面零残留（全 app 源码 + 五语包双面）；
  - RM160-4 批量路径（呈现序选集 + 恢复核心调用点恰一 + 定删漏斗/批量消息/计数 Diag）；
  - RM160-5 ChromeView 双槽定义 + 回收页接线/图标/键/空集守；
  - RM160-6 Diag 多选四行齐（批量两行与 RB151-5 同守）；
  - RM160-7 悬浮胶囊成形（内距成形 + glassControl pill + disabled，段内无写死宽高）。
- 末行 ALL PASS 清单补 [160]（组版改判后席位；中段的旧 [116] 清单行为历史遗留件，未动）。

## 四、验证结果

- swiftc -parse：MomentRecycleBin.swift / MomentSettings.swift 双文件过。
- verify_ios.sh 双跑对账（本线 run 与 pristine 基线 ed6c501 新 worktree run 逐行 diff）：基线 **931 ✓ / 6 ✗** → 本线 **932 ✓ / 6 ✗**。红集逐字同集（ipa 不存在 / Assets.car / 开屏双 json / 产物语言包 / SG49-4，皆本机无产物环境红）；绿集 diff 仅三处：+RM160 一条、僵尸扫描与占位符两条的键数文案 512 → 513（仍绿）。RB151 改判后整组绿、SF116-2 残留恒 109 未漂移。
- cargo +1.99.0 test --workspace：**293 passed / 0 failed**（本线零 Rust 改动，与基线同数）。
- 负对照四件实跑恰红、还原复绿（以 RM160 检查脚本单跑）：
  1. 左槽改直读 `ui.selecting` 绕过 headerState 派生 → 恰红 RM160-1。
  2. zh-CN 单包回植 `recycle.empty_all` 键 → 恰红 RM160-3。
  3. actionCapsule 回植 `.frame(width: 120, height: 44)` → 恰红 RM160-7。
  4. 行内回植旧式按钮（Button + CardPressStyle）→ 恰红 RM160-2 两针。
- 桥景 recycle_bin_roundtrip 未改（见一.9），其注册/分发/核心断言由 RB151-7 在全量 verify 中守绿。

## 五、装机目检格（随组版在真机执行）

- 页头三态切换：普通（返回 + 铅笔）→ 点编辑（全选 + 勾）→ 点勾退出复原，两槽位置/间距与返回钮对齐无跳动。
- 全选翻面：点全选 → 全行勾选圈亮、左钮变「取消全选」；点取消全选 → 勾选清零、钮变回「全选」；单条点选至全选时左钮自动翻面。
- 底部动作条：多选下左下「恢复」/右下「彻底删除」悬浮呈现，上下左右间距与页头钮对齐；未勾选时两钮置灰点不动；长列表滚至底，末行不被钮体遮挡。
- 批量恢复：勾选多篇点恢复 → 逐篇回库、退出多选，设置行回收计数与首页列表同步收敛（Diag restore_batch n= 对账）。
- 批量定删：勾选多篇点彻底删除 → C6 确认底表文案带已选篇数 → 确认后逐篇消失、附件回收（Diag purge_batch n= + 漏斗定删行成对），退出多选；清空入口在页面上已不存在。
- 空态：回收集清空后（经批量定删）页面回空态卡、编辑钮消失。
- 大字号档：全选/取消全选文字胶囊与底部胶囊钮不溢出、行内勾选圈与标题/meta 不挤压（目检一格）。

## 六、合并注记

- 与 0.9.82 组版（在跑）：本线改动面 = MomentRecycleBin.swift + ChromeView（MomentSettings.swift 页头段）+ 五语包 + verify（RB151-5 段 + 末尾新组 + ALL PASS 清单）。与在飞两线（重做光标 / 单删呈现段）文件面不交叠；组号 [158] 撞号风险与顺延口径见第三节。
- 行为等价面：两态模型、恢复/定删语义、定删漏斗、再水化、桥工具面全未动；普通模式下回收页除「行内钮消失、卡片纯展示」外逐值不变。

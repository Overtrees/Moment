# fix_gc_scene_step5_adjudicate — attachment_gc_roundtrip 步 5 裁定与注册表残留根治

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据


- 日期：2026-11-30。分支 `fix/gc-scene-step5`（worktree `~/workspace/Moment-gc-step5`），基线 main `5bda6c6`（0.9.83）。未推送、未出包，随下一组版。
- 本报告含：装机实证复核、读面对账、裁定账（证据分级）、根治落码、verify 沿革与负对照、装机复跑判读格。

## 一、装机实证（0.9.83 build 110，主线桥实跑）

- 场景 `attachment_gc_roundtrip`，scenarios runId `e6dc1909-d9f6`（2026-11-30 14:51）：步 1–4 全绿；**步 5 红**：标签「after A commit: own reclaimed, shared + C kept」，三断言中 `shared_attachment_kept` ✓、`c_attachment_kept` ✓、`own_attachment_reclaimed` ✗（expected「bytes + name gone」/ actual「present」）。
- 步 4（fix_gc_scene_step4 改判的显式定删步）四断言全过：`still_pending_before_commit` ✓、`attachment_not_yet_reclaimed` ✓、`truly_deleted_after_window` ✓、`reclaim_diag_line` ✓——Diag 实出行 `ATTACH reclaim memo=m-a5e9b028-42a n=1 bytes=4 ids=att-uitest-oa…`。
- 场景收尾 `postLibraryHash == preLibraryHash`：用户库零扰动。

## 二、读面对账（步 4 与步 5 不是同一面）

逐行读 `MomentBridgeScenarios.swift` 步 4（`gcExplicitCommitStep`）与步 5（assert 步）源码，两步 post-commit 判据读的面并不重合：

| 判据 | 读面 | 本次结果 |
|---|---|---|
| 步 4 `truly_deleted_after_window` | **篇面**：待删登记 `pendingDeletions[id] == nil` + 列表镜像 `fixtureItem == nil` | ✓（篇确已摘除） |
| 步 4 `reclaim_diag_line` | **日志面**：本步窗口内 `ATTACH reclaim` 行含 fid | ✓（回收确已发生并记账） |
| 步 5 `own_attachment_reclaimed` 字节半 | **字节面**：FFI `attachmentData(fidA)`（storage attachments 表） | 已真消（见下 proven 链） |
| 步 5 `own_attachment_reclaimed` 名册半 | **注册表面**：`Library.attachmentNames[fidA]`（端侧内存注册表缓存） | **残留 present → 红在此半** |

- 步 4 从未读附件名册的 commit 后状态——其「absent everywhere」是篇的到处不存在，不是附件的。故步 4 绿与步 5 红不矛盾：两步从未量过同一个 post-commit 面。步 4 与步 5 唯一同面同读法的部分是步 4 的**前置**负对照（commit 前读字节 + 名册，present 为真、绿属实）。
- fid 错指假设排除（proven，源码直读）：步表由 `attachmentGcSteps()` 一次构建，`fidA`/`fidShared`/`fidC` 是同一闭包的三个不同常量（`att-uitest-oa` / `att-uitest-ob` / `att-uitest-oc`），步 4 的 `expectReclaimedFid` 与步 5 的「own」是同一常量对象；ob/oc 各以自身 fid 的断言通过，Diag 回收行 ids 字段亦明列 `att-uitest-oa`。不存在步 5 把 own 错指到 shared 的路径。

## 三、裁定：产品缺陷（端侧注册表缓存残留），非场景量法缺陷

**缺陷面定界**：定删回收在 storage 事务内是完整的——`reclaim_orphans_tx` 对孤儿集逐 id 删字节行 + 摘磁盘清单条目、同事务回写（源码注释明规「两面同摘……不许只改一面」），且回串统计 `ids`/`bytes` 由实际执行的逐 id 删除累加得出（非预估）。装机 Diag 行 `n=1 bytes=4 ids=att-uitest-oa` 与夹具数据（`gc-a` = 4 字节）互证：fidA 的字节行与磁盘清单条目确已在定删事务内同摘——**字节面与磁盘名册面 proven 已消**，步 5 的 present 只可能出自名册半的端侧读面。

端侧读面即 `Library.attachmentNames`：清单的会话内存镜像（`@Published`），维护路径全集经 grep 普查只有三条——load/reload 时经 `refreshAttachmentNames()` 全量替换、`putAttachment` 成功后增补、（本修新增）定删回收同摘。**原维护集里没有任何摘除路径**：定删漏斗的端侧收口点 `removeMemoWithReclaim` 已按实回收集摘除派生缩略图（`MediaThumbStore.remove`），唯独漏了名册/类型两个注册表缓存；会话内亦无自愈（全量替换只发生在 reload 的 publishMirror），残留持续到下次重载。`attachmentTypes`（fid → MIME）同构同缺，一并定界。

**证据分级**：

- proven：步 4/5 读面如上表（源码直读）；storage 两面同摘 + 统计口径（源码直读）；装机回收行与夹具字节数互证；端侧缓存零摘除路径（全仓 grep 普查，突变点全集在案）；步 5 红的 present 出自名册半（排除法：字节面 proven 已消、fid 错指 proven 排除，合取判据只剩名册半可为假）。
- inferred：现行 UI 无可见误显——名册/类型全部消费方（附件行标题查名 `MomentBlockViews` 1064、编辑侧查名 `MomentEditorModel` 877、首页封面派生 `MomentHome` 六处、判图/MIME `MomentBlockViews` 956/1122、`MomentVideoViews` 220）都按**存续篇节点**的 fid 查表，而回收前提是该 fid 零存续引用；生产 fid 为 `att-` + UUID、复用概率可忽略。故影响是注册表作为产品真值面与磁盘真值在会话内不一致（场景步 5 正读此面），严重度低、但属真缺陷，且本景步 8（B 定删后 `shared_attachment_reclaimed` 同含名册半判据）会被同一缺陷续红。
- unknown：无（本裁定不依赖未验项；装机复跑见第六节判读格）。

**与步 4 裁定的关系**：fix_gc_scene_step4 的「量法缺陷」裁定不推翻、继续成立——那次红是步 4 驱动前提（窗模型）过期。本次步 5 判据（字节 + 名册双消）自孤儿回收线写定起从未改判，其量法本身正确且本次正好量出了产品残留面——是判据在工作，不是判据有病。场景文件本线**一字未动**，判据强度不降。

## 四、根治（MomentLibrary.swift，漏斗收口单点）

`removeMemoWithReclaim` 的回收成功支（`r.count > 0`、非 skipped）内，与缩略图同摘并列新增注册表同摘：按 FFI 回串的实回收集 `r.ids` 逐 fid `attachmentNames.removeValue(forKey:)` + `attachmentTypes.removeValue(forKey:)`，任一缓存真摘除才 `touchManifest()` 一次（与 `putAttachment` 增补后 bump 的既有纪律对称，归组/封面派生的 manifestVersion 消费面同步感知）。摘除键严格等于实回收集：skipped（扫描未成、回收未发生）零摘除、保留待下次定删，与 storage 的失败口径同向。函数头注释与 `attachmentNames` 属性注释同步改判入账（端侧账清单 + 名册维护路径三条）。

覆盖面：全库定删只出 `commitPendingDeletion` → 本收口点（OG150-4 锁 `lib.removeMemo(` 全文件恰一处），回收页删除/批量定删、桥永删、场景清理同出此口，一处落修全覆盖，不在任何消费方另补。导入/恢复换库路径走 reload 全量替换，本就自洽，不在缺陷面。

## 五、verify 沿革（OG150-7 新增 + T15-1 改判）

- **OG150-7 端侧注册表同摘**（入 OG150 组 Python 锁）：漏斗段内两 `removeValue(forKey: fid)` 须位于缩略图摘除之后、回收记账行之前（同支同集），且全 Library 各恰一处（单点）。注释入账本节裁定全文要旨。
- **T15-1 计数改判**：`touchManifest()` 写点因本修 +1（定删回收同摘的版本 bump），全集计数 4 → 5（定义 1 + 写点 4），ok/bad 文案与沿革注释同步改判——锁意图（manifest 突变点全集、漏 bump 即红）不变。
- **负对照实测**：临时摘除两 `removeValue` 段 → OG150 恰红 OG150-7 三条（branch 序 + 两计数），其余 OG150 条目不动；还原后 `OG150 OK` 复绿。T15-1 的咬合由首跑实证（改判前全量跑 manifest=5 应 4 恰红、改判后绿）。
- 本机 verify_ios.sh：**951 ✓ / 6 ✗**，6 红与 0.9.83 基线逐字同集（全为本机无产物环境红），**零新红**；`swiftc -parse MomentLibrary.swift` 过。本线零 Rust 改动、场景文件零改动。

## 六、装机复跑判读格（下一组版装机后主线复跑本景，为本裁定终判）

- **全绿判读（终判成立）**：步 5 三断言全绿（own 名册半转 gone 为关键），且步 8 `shared_attachment_reclaimed`（含名册半）全绿、末步恢复 C 后 oc 仍在，终态 ok——注册表同摘在真机落定，本裁定关闭。
- **分红判读**：步 5 仍红且 Diag 回收行 ids 含 fidA → 同摘在真机未生效（查漏斗收口是否被旁路、或回串 ids 解析面），按产品面续查、勿改景；步 5 绿而步 8 红 → 两步之间另有注册表写点（查 put/refresh 时序），单独定界；步 4 负对照任一红 → 自动提交/提前回收回潮，属产品面问题、升级处理（沿步 4 报告判读格）。
- 未验声明：本机无 iOS 运行时，场景实跑与真机注册表行为不在本线证据面——以上为判读格，不冒充已验。

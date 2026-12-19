# iOS 撤销/重做补齐块与原子（2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户报：撤销/重做（含三指）只对普通文本生效，对文本/MD/卡片块、原子块无效。

## 操作账（通读结论）

- 引擎：`UndoHistoryCore` 返回点栈（去重/上限 100/600ms 爆发合并），入口单漏斗
  `EditorModel.undo()/redo()`，菜单/Cmd+Z/三指 `UndoSwipeEngine`/标题 Cmd+Z 四路同达。
- 显式注册面：`pushHistory()` 共 50 余调用点——斜杠执行、原子面板提交、删块、
  拆/并块、拖拽重排、卡片图集、附件插入、标题提交、背景等均在变更前压栈；
  普通文本经 `noteTextWillChange` 爆发馈入。
- 未注册面（点名）：图文 sheet 保存直改 `block.node["text"]` 只 `scheduleSave`
  （MomentAttachmentBlocks.swift）；MD 提交物化 `commitMdEdit`/
  `commitMaterializeMixSegment`/`materializeMdTrails` 无压栈；卡片解析回填、
  打开期物化为异步/归一变更。逐操作补注册必再漏新面。
- 快照不全：`snapshot()` 只含 title/doc/layout，背景色/图不在内——
  `applyBgSheetColor/setBgImage` 虽压栈，步进同态跳步，背景撤销恒无效。
- 步进呈现：`applySnapshot` 后只靠签名门被动收敛，原子/MD/卡面无同步呈现直达。

## 根治：统一事务基线捕获

全部模型变更最终经 `scheduleSave/saveNow` 落盘漏斗。漏斗以最近已记账快照为
基线差分记账（`captureHistoryBaseline`，MomentEditorModelHistory.swift）：

- 显式 `pushHistory` 的 op：基线随事务推进至变更前快照，漏斗捕获同键去重，
  不双步、不与先行文本爆发合并。
- 未显式注册的结构变更（卡片 sheet 直改、物化、原子外路）：漏斗补记变更前
  基线为返回点，撤销/重做往返恢复模型快照，落盘走既有 scheduleSave。
- 纯单单元文本差分归文本爆发馈入所有，漏斗只认领推进基线，不重复记步；
  爆发窗内逐键不付全量快照成本。
- 良性差分不设步：尾随空段物化、卡片 status/meta 异步回填（防清重做尾）。
- `applySnapshot` 步进抑制捕获并重置基线，撤销不被当新变更记账、不清重做尾。
- 快照全集补 `bgColor/bgImage`，背景撤销/重做生效。
- undo/redo 步进后 `presentRun` 整游程同步重建，原子/MD/卡面与模型同拍。
- Diag：`EDIT undo capture via=… r=push|dedup depth=…`，认领面 trace 行。
- 卡片块机制冻结：只接撤销记账，未动卡块判定/编辑机制。

数据四维：实时（漏斗同步捕获、步进同步呈现）；准确（快照全集含背景，
规范键判等）；完整（全部落盘变更入账，良性面明示豁免）；可靠（去重/
同态跳步/抑制捕获防自记账，选区恢复既有口径不变）。

## 断言与验证

- E47-9 静态锁（verify_ios.d/04）：捕获单点+三漏斗调用+背景键+步进呈现，
  删任一即红（负对照形态）。
- 模拟器景 `undo-blocks`（MomentSimUndoBlocks.swift，workflow 已登记，
  DONE fails=0 为门）：附件插入、卡片删除、卡片 sheet 直改（无显式注册面）、
  原子面板编辑、背景色五组 undo/redo 往返对账。合流整档统一跑 Actions。
- `verify_ios_static.sh` **STATIC ALL PASS**（含 E47-9、B16 构建名单 220 遍锚改判、DC181 新文件认领）。
- Swift typecheck 本机无工具链，靠合流 CI/模拟器整档。

## 未闭项

- 模拟器景未单独 dispatch，合流整档跑；真机三指/菜单终判归用户。
- 拾起拖拽删除 iOS 无此面（拖拽为重排，commitDrag 已压栈）；菜单删块
  deleteBlock 已压栈，景内以卡片删除覆盖。
- 打开期物化/尾随段不设撤销步（归一语义，既有口径）。

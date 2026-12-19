# I1 iOS 编辑会话显式化（2026-12-07）

> 状态：证据层历史记录 · 适用端 iOS · 最近核对
> 2026-12-07。规格：重构方案 I1（斜杠会话类型 +
> 失效单点、beginMdEdit 认领失败收口、MD 分类宿
> 主稳定化、FrameStore/RunFormation 状态归一）；
> 结论状态：现行
> 卡块机制冻结零触碰。

## 原意图与消费方（通读结论）

- 斜杠态原为 EditorModel 上 12 个散字段（触发块/
  查询/选中/浏览/token 与选区快照/三锚），失效
  写点散在 7 文件各自置 nil，浏览位两处漏清靠
  下一轮 updateSlash 自清。消费面约 46 处读
  slashBlockId、32 处读 slashSel。
- MD 双态判据四式并存：BlockRow.mdBranch、
  RunRow.branchOf 同式两份，isMdEditing/
  isMdPreview 另两式，靠注释对齐。
- beginMdEdit 先置 editingBlockId 盖会话戳再发
  聚焦请求；认领耗尽（块面/游程面两消费点）只
  清 focusBlockId——editing 悬空、段落滞留源码
  态、键盘不起，会话无见证者。
- RunFormation.units 以 mdKind 断游程：编辑中段
  落跨界成 MD 即换宿主（游程→单块行重建），
  第一响应者随宿主销毁塌键盘。FrameStore 为
  首页行帧盒，与编辑会话无关，未动。

## 落码

- `SlashSession` 值类型收 12 字段，EditorModel
  以单个 `@Published slashSession` 承接发布，
  slash* 同名计算面使消费方读写逐字不变；关闭
  后末值保留与旧散字段等价。失效单点
  `invalidateSlashSession(reason:ifBlock:)` 同清
  浏览位并记 `SLASH close … via=` 决策行；全仓
  `slashBlockId = nil` 写点清零（grep 零残留）。
- `MdSessionState` + `mdSessionState(for:)` 单点
  派生 na/editing/preview/source，mdBranch/
  branchOf/isMdEditing/isMdPreview 四面共读，
  mdKind 求值末位短路序不变。
- `focusClaimExhausted(blockId:via:)` 收口单点：
  清聚焦请求与落点副产物；editing 属本块且无
  活视图持焦时同清并物化尾随段，记
  `EDIT focus claim exhausted … editingCleared=`
  决策行。两消费面耗尽支同调。
- 宿主稳定：正编辑/聚焦段落编辑中跨界成 MD 不
  断游程，会话收口后下一轮分型自然回预览宿主。
- 行为景 `editor_session`（L1/release-e2e/
  behavior）入 catalog 与 `ios_scenes`（64→65
  景）：斜杠开/失效清浏览、MD 预览→编辑派生、
  编辑中宿主稳定、认领耗尽清悬空 editing 回预
  览，五断言锁状态转移。
- 静态门 7 红逐门改判注血统（J20-4 锚发布单
  点、B25-U4a-4/B25-11/EB63-5 失效单点与新
  景、FR191-1/6 与 TF239-9 耗尽清账迁模型单
  点），锁机制不锁旧文本形态。

## 验证与遗留（tree）

- 本机：verify_ios_static、verify_docs 见提交账；
  无 iOS SDK，真类型检/出包归 tree。
- tree 遗留：build-app2 全量编译（计算面/
  SlashSession/MdSessionState 类型检）、桥景
  editor_session + md_dual_state(_cycles) 复跑、
  真机体感清单（斜杠开合、MD 点入/回车提交、
  编辑中打成标题键盘不塌）交用户终判。
- 数据四维：实时——会话值单源发布；准确——派
  生单点；完整——失效/耗尽两收口无悬空；可靠
  ——活视图持焦守卫防误清，Diag 决策行全覆盖。

# fix_ios_caret_anchor_audit（线 X，2026-12-14）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。
> 结论状态：现行

用户 22:15：扩大排查 iOS 光标样式异常/没锚点/漂移/回车跳上行或更上行，统一根治。
三路只读审计（斜杠/面板/回车、点按/撤销/粘贴/删除、几何/写入点）共 40+ 条，
本线根治同族机制面，登记未闭项不冒充全清。

## 根因（同族四机制）

1. **光标意图单槽无代次**：`pendingCaretOffset/pendingSelectionLength` 全局单槽，
   投递后 `DispatchQueue.main.async` 无条件清账，同轮新意图被旧异步块误清，
   下一落焦回落段首——回车/插入后跳上行行首的最明确机制（审计 D4）。
2. **多条路径只写 focus 不写意图**：空列表项退出（C6，回车跳上行候选）、
   图片/画廊/图文卡（A8）、musicCard 不清旧三元组（A9）、insertLines（C7）、
   exitEmptyBlock（C8）、方向键跨未注册单元恒段首（D2）、forge/公式点按
   不清选长（A6/A14）——旧意图/选长残留夺位或误选。
3. **forge 落点用源坐标套新骨架**：源列含旧前缀（`# abc` caret 在 a 后转引用
   落行尾）、已有围栏/callout 头行号多加一行（A3-A5）。
4. **几何/恢复锚缺口**：caretBaseline 不认 selectionAffinity（折行界 y 落下行
   斜跨盖字，C3）；投递选长可为负、站立投递无组字守卫；撤销派生不给行内
   原子计 1 格占位且原子成独立单元、嵌套列表项查不到回落文首（B3/B4）。

## 修复（机制单点，不打消费方补丁）

- 意图代次：两字段 didSet bump `caretIntentGen`，异步清账统一
  `clearCaretIntent(ifGen:)` 只清同代；四处异步清账全改，负对照锁
  无守卫异步清零零残留。
- 缺意图路径逐条显式写 pending/选长（上列 A6/A8/A9/A14/C6/C7/C8/D2）。
- forge 内容坐标：源行/列先剥旧骨架（围栏/callout 头占首行、前缀占列）
  再套新骨架行偏移。
- caretBaseline 认 affinity 上游归前行，与原生 x 同行。
- 投递面选长 `max(0,)` 钳制；站立投递（RunLayout/Text 持焦支）加组字守卫。
- 撤销：payloadTextUnits 行内原子计 U+FFFC 1 格、walk 只递归列表容器；
  textUnit 递归 nestedList。

## 验证

- 静态锁 CARETANCHOR-1..7 入 verify_ios.d/11，断言本体单跑 OK、bash -n OK。
- 模拟器景 `caret-anchor` 登记（forge-col/forge-fence/exit-list/intent-gen/
  caret-height 五项 PASS 断言入 workflow，h=26 定版量测）。
- 体量锁：Model 1000/Slash 998/SimAuditMd 1000/SimScenes 1000 行。

## 未闭（登记，不记已修）

- 浏览入口斜杠快照陈旧（A1/A2）、物化映射原子内塌陷（A12）、
  scalar/grapheme 混算（A13/A15）、面板保存不夺焦（B2）、
  MD 预览点按恒段尾（B7）、粘贴/撤销跨段选区截断（B1/B2）、
  caret 高 26 不随字号（C2，定版口径待用户裁定）、
  handleLayout 签名不认属性级变更（F2）。
- 整档静态/typecheck 靠合流 CI（本机无 swiftc）；模拟器截图、真机终判未报。

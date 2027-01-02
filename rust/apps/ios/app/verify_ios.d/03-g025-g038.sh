# verify_ios 分段 03：组 [25] 至 [38]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[25] 桥内 UI 自检驱动（方案 plan_ui_selftest_driver.md）"
# 本组随 U 批分期生长：U0 地基条目（B25-U0-*）先行；方案 §7.3 的
# B25-1..9（注册表/锚点/夹具卫生/禁区等）属 U1–U3，落码时按原编号补入本组，此处留位注明，
# 不预设空断言。
# 硬编清理 A 路：登记点认双会话路上下文集派生（push/replace 逐路在位）。
ha_seat=$(partA eq "$TRANS" 'EditorSeatRegistry.shared.seat(' 'private func proceedPush' 'private func proceedReplace' '@end:private func makeEditorController')
if census @f "$TRANS" 'final class EditorSeatRegistry' P 'func seat(editor:' P 'func unseat(token:' P \
   'EditorSeatRegistry.shared.seat(' "=$ha_seat" 'EditorSeatRegistry.shared.unseat(' P && [ "$ha_seat" -gt 1 ]; then
  ok "B25-U0-1 在席注册表在位（登记×2/令牌注销）"
else
  bad "B25-U0-1 在席注册表或会话点接线缺失"
fi
# B25-U0-2 导航通道：请求-应答两口（open/close）+ 接线口 + 宿主关闭点（pop 回根）；打开走pushEditor
# 正规路径（通道内无第二呈现栈的字面标志：popToRootViewController 只此关闭点）。
if census @f "$TRANS" 'final class BridgeNavigationChannel' P 'func wire(host:' P 'func requestOpen(' P \
   'func requestClose(' P 'func dismissSeatedEditor(' P 'popToRootViewController' P \
   'kind: "open", onOpenMemo: openLinked' P; then
  ok "B25-U0-2 桥导航通道在位（open/close/接线/宿主关闭点）"
else
  bad "B25-U0-2 桥导航通道缺环"
fi
# B25-U0-3 根视图接线：ListView 探针点把宿主/库交给通道（与 attach 同点位）。
if census @f "$HOMEALL" 'BridgeNavigationChannel.shared.wire(' P; then
  ok "B25-U0-3 根视图通道接线在位"
else
  bad "B25-U0-3 根视图未接线导航通道"
fi
# B25-U0-4 拒绝口径五码齐全（通道内部码 + 错误表既有码的字面都在 BridgeNavError 定义处）。
if census @f "$TRANS" 'return "nav_unavailable"' P 'return "read_only_mode"' P 'return "memo_not_found"' P \
   'return "memo_busy"' P 'return "nav_timeout"' P; then
  ok "B25-U0-4 导航拒绝口径五码齐全"
else
  bad "B25-U0-4 导航拒绝口径缺码"
fi
# B25-U0-5 memo_busy 接线（U1 扩）：在席判定消费点三处——块级两工具（删块/移块）+
# 软删（在席篇软删后编辑器落盘即复活，与块写同型，主线裁定在席即拒不分脏净）；判定枚举在位且分
# 硬编清理 A 路：认三消费工具上下文集派生（软删/删块/移块逐件在位）。
ha_seated=$(partA eq "$BTOOLSALL" 'BridgeEditorSeat.seatedConflict(' 'static func softDelete' 'static func deleteBlock' 'static func moveBlock' 'static func guardedNodes')
if census @f "$BTOOLSALL" 'BridgeEditorSeat.seatedConflict(' "=$ha_seated" 'enum BridgeEditorSeat' P \
   'static func isDiverged' P '"memo_busy"' P && [ "$ha_seated" -gt 1 ]; then
  ok "B25-U0-5 memo_busy 在席判定接线（删块/移块/软删/正文写四处，阶段三扩）"
else
  bad "B25-U0-5 在席判定缺失或消费点不齐"
fi
# B25-U0-6 Diag 打点：注册/注销各一行、导航请求/成功/拒绝各一行（与既有 BRIDGE 打点同风格，主线经
# diag_tail 判读）。
if census @f "$TRANS" 'BRIDGE seat register memo=' P 'BRIDGE seat unregister memo=' P 'BRIDGE nav wire' P \
   'BRIDGE nav request open memo=' P 'BRIDGE nav open ok memo=' P 'BRIDGE nav open rejected memo=' P \
   'BRIDGE nav request close' P 'BRIDGE nav close ok memo=' P 'BRIDGE nav close rejected code=' P; then
  ok "B25-U0-6 导航/在席 Diag 打点齐全"
else
  bad "B25-U0-6 导航/在席 Diag 打点缺项"
fi
# B25-U0-7 在席类工具入册计数（U1 改写）：U0 期的「未入册」边界已由 U1 正式入册取代——清单内
# editor_* 恰 6 件（M2 数据写 2 + 在席 4），多一件少一件都是漂移。
# 硬编清理 A 路：清单计数认分发 case 集派生（清单与分发恒等）。
ha_editor=$(cntA 'case "editor_' MomentBridgeTools.swift)
if census @f "$BPROTO" '"editor_' "=$ha_editor" && [ "$ha_editor" -gt 1 ]; then
  ok "B25-U0-7 在席工具已入册（清单 editor_* 恰 6 件）"
else
  bad "B25-U0-7 工具清单 editor_* 计数漂移"
fi
# ── U1 条目（方案 §7.3 的 B25-1..9）──
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEWALL")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEWALL")
ucode=$(grep -v '^[[:space:]]*//' "$UITESTALL")
# B25-1 文件与构建：驱动文件在位且进 build 三名单（每遍名单 + 专属 .o + 链接行）；push_small
# 名单在本机仓外、存在时同查（tree 上由构建本身兜底：名单漏名则文件不到、构建即红）。
PUSHSM=../../../../../tree-sync/push_small.py
pushok=1
if [ -f "$PUSHSM" ]; then
  for n in MomentBridgeUITest.swift TitleTextField.swift TitleTapCaret.swift; do
    grep -q "$n" "$PUSHSM" || pushok=0
  done
fi
if census @f "$SH" 'bridge_uitest.o' P 'title_field.o' P 'title_caret.o' P && [ -f "$UITEST" ] \
   && [ -f "$TFIELD" ] && [ -f "$TCARET" ] && [ "$pushok" = 1 ]; then
  ok "B25-1 驱动三文件在位 + 构建/推送名单齐全"
else
  bad "B25-1 驱动文件或构建名单缺失"
fi
# B25-2 能力门：uiTestScopeTools 四件集合 + ops门分支在分发器；uitest_run 在 twoStageTools。
uitestset=$(sed -n '/static let uiTestScopeTools/,/\]/p' "$BTOOLSALL" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort | tr '\n' ' ')
if census @f "$BTOOLSALL" 'Self.uiTestScopeTools.contains(name)' P \
   && [ "$uitestset" = "uitest_get_result uitest_list_surfaces uitest_measure uitest_run " ] \
   && census @e TWOSTAGE "$(sed -n '/static let twoStageTools/,/\]/p' "$BTOOLSALL")" '"uitest_run"' PF; then
  ok "B25-2 驱动能力门（ops 集合 + 门分支 + 两段提交）"
else
  bad "B25-2 驱动能力门缺失"
fi
# B25-3 受限集排除：safeLimitedTools 字面量与uitest 四名交集为空（逐名查）。
safeset2=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL")
safeok=1
for t in uitest_list_surfaces uitest_run uitest_get_result uitest_measure; do
  echo "$safeset2" | grep -q "\"$t\"" && safeok=0
done
if [ "$safeok" = 1 ]; then
  ok "B25-3 驱动工具不在安全模式受限集（安全模式一律 safe_mode_limited）"
else
  bad "B25-3 驱动工具混入受限集"
fi
# B25-4 单一来源：胶囊点按的记行字面在 HDR 段内只此一份（入口定义处）；手势体只剩入口调用；
# toggle/close 具名入口各一份且钮体调用。
if census @e HDR "$HDR" 'EDIT title focus via=capsule' =1 'func toggleEditorMenu()' =1 'func closeEditor()' \
   =1 'toggleEditorMenu()' P 'closeEditor()' P @e CAP "$CAP" 'activateTitleFromCapsule(' P 'onTapGesture' A; then
  ok "B25-4 具名入口单一来源（胶囊/菜单钮/关闭三处）"
else
  bad "B25-4 具名入口缺失或动作体仍内联"
fi
# B25-5 注册点齐全：UITestAnchor 定义在位；三个注册 id 字面在位（胶囊/菜单面/编辑器面）。沿革：拆分
# B13 后三注册面随编辑器视图族迁 MomentEditorView.swift，改指 $EVIEW。
if census @f "$UITESTALL" 'struct UITestAnchor' P @f "$EVIEWALL" '"editor.titleCapsule"' P \
   '"editor.menuPanel"' P '"editor.view"' P; then
  ok "B25-5 驱动注册点齐全（锚点 + 三面）"
else
  bad "B25-5 注册点缺失"
fi
# B25-6 夹具守卫：登记集校验 + fixture_guard 回码；清理链三件（softRemove + commitPending-Deletion
# + libraryHash 对账）与 hygiene_failed回码字面在位。
if census @e ucode "$ucode" 'fixture_guard' P 'softRemove' P 'commitPendingDeletion' P 'libraryHash' P \
   'hygiene_failed' P; then
  ok "B25-6 夹具双标记守卫 + 清理链 + 卫生回码在位"
else
  bad "B25-6 夹具守卫/清理链缺失"
fi
# B25-7 禁区零触碰：驱动代码行零 UITouch/UIEvent(/performSelector/exportZip(；对Library
# 的写调用只许白名单三符号（create/softRemove/commitPendingDeletion），
# persist只许夹具自篇（persist(fixture 形参锚）。
B257G3="$(awk '/static func revokeDeleteStep/,/^enum /' "$UITESTALL" | grep -v '^[[:space:]]*//')"
# 定名豁免扩围（0.9.98 组版改判）：media_content_convergence 景（[207]）
# 删块步同信任域（本景夹具在席编辑器、删块后封面派生跟随为其判读面），段内恰 1 处；总量 2→3、
# 段外任一新增仍红。
B257MEDIA="$(sed -n '/enum UITestScenarioMediaConvergence/,$p' "$UITESTALL" | grep -v '^[[:space:]]*//')"
if census @e UCODE "$ucode" 'UITouch' A 'UIEvent(' A 'performSelector' A 'exportZip(' A '\.(deletePermanent|restoreDeleted|deleteCommitted|moveBlock)\(' AE '\.create()' P \
   && [ "$(echo "$ucode" | grep -c '\.deleteBlock(')" = 3 ] \
   && [ "$(printf '%s' "$B257G3" | grep -c '\.deleteBlock(')" = 2 ] \
   && [ "$(printf '%s' "$B257MEDIA" | grep -c '\.deleteBlock(')" = 1 ] \
   ; then
  ok "B25-7 驱动禁区零触碰（无事件注入/私有 API，写面白名单；G3 段内 deleteBlock 定名豁免恰 2 + 媒体收敛景段内恰 1）"
else
  bad "B25-7 驱动触碰禁区"
fi
# B25-8 打点齐全：UITEST 模板行（run begin/step/assert fail/fixture/hygiene/run end/restore failed）
# 齐备。
diagok=1
for s in 'UITEST run begin' 'UITEST step' \
         'UITEST assert fail' 'UITEST fixture create' \
         'UITEST fixture cleanup' 'UITEST hygiene' \
         'UITEST restore failed' 'UITEST run end'; do
  grep -q "$s" "$UITESTALL" || diagok=0
done
if [ "$diagok" = 1 ]; then
  ok "B25-8 UITEST 打点模板齐全"
else
  bad "B25-8 UITEST 打点缺项"
fi
# B25-9 并发门与检查序：四码在位；受理序在run() 函数段内查——前置门（read_only_mode/ops_disabled）
# 必须在驱动受理调用（begin，并发门在其内）之前。
runseg=$(awk '/static func run\(/,/static func getResult/' "$UITESTALL")
rpos=$(echo "$runseg" | grep -n 'read_only_mode' | head -1 | cut -d: -f1)
bpos=$(echo "$runseg" | grep -n 'UITestDriver.shared.begin(' | head -1 | cut -d: -f1)
if census @e ucode "$ucode" 'device_busy' P 'driver_busy' P 'aborted_user_active' P 'restore_failed' P @e \
   runseg "$runseg" 'ops_disabled' P && [ -n "$rpos" ] && [ -n "$bpos" ] && [ "$rpos" -lt "$bpos" ]; then
  ok "B25-9 并发门四码 + 前置门先于并发门的检查序"
else
  bad "B25-9 并发门缺码或检查序不对"
fi
# B25-10 名集镜像（方案 §7.3 交叉引用）：B16-3的逐名枚举集与 BPROTO 清单名集差集为空——防[16] 与
# [25] 两组各说各话（四方口径的仓内半边；中继侧由 B16-15 盯）。
b163names=$(sed -n '/^for t in bridge_status/,/; do/p' "$VERIFYALL" \
  | grep -oE '[a-z_]+' | grep -v '^for$\|^in$\|^do$\|^t$' | sort -u)
protonames2=$(sed -n '/static let toolNames/,/\]/p' "$BPROTO" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort -u)
if [ "$b163names" = "$protonames2" ]; then
  ok "B25-10 B16-3 枚举名集与协议清单镜像一致"
else
  bad "B25-10 B16-3 枚举与协议清单漂移"
fi

# ── U4a 条目（B25-U4a-1..7，插 B25-10 后）──
# B25-U4a-1 场景目录查表：catalog 定义在位、begin() 走 Self.catalog 查表、七景名全注册（S1 + U4a
# 六景），无单景硬编码特判残留。
u4aok=1
for s in 'static let catalog' 'Self.catalog\[scenario\]' \
         'title_capsule_reedit' \
         'title_capsule_reedit_compact' \
         'title_caret_assert' 'title_commit_escape' \
         'done_capsule_cycle' 'md_dual_state' \
         'block_type_matrix'; do
  echo "$ucode" | grep -q "$s" || u4aok=0
done
if census @e ucode "$ucode" 'scenario == "title_capsule_reedit"' A && [ "$u4aok" = 1 ]; then
  ok "B25-U4a-1 场景目录查表 + 七景全注册（无单景特判）"
else
  bad "B25-U4a-1 场景目录或注册名缺失"
fi
# B25-U4a-2 ctx 跨步存储：store 字段在位且六景有消费点（blockIdByType/expectedCaret 等键经 store
# 传递，非场景专属 ctx 字段）。
if census @e ucode "$ucode" 'var store: \[String: Any\]' P 'store\["blockIdByType"\]' P \
   'store\["expectedCaret"\]' P; then
  ok "B25-U4a-2 ctx 跨步存储在位且有消费点"
else
  bad "B25-U4a-2 ctx 跨步存储缺失"
fi
# B25-U4a-3 步证据前缀：步记录 Diag 过滤含SLASH /SCROLL 两前缀（U4a 新增证据面）。
if census @e ucode "$ucode" '"SLASH "' P '"SCROLL "' P; then
  ok "B25-U4a-3 步证据前缀含 SLASH/SCROLL"
else
  bad "B25-U4a-3 步证据前缀缺失"
fi
# B25-U4a-4 复原链清三位：restore 内斜杠经 invalidateSlashSession 单点清、链接表单/音乐输入两位置 nil（夹具编辑器限定）。
if census @e ucode "$ucode" 'ed.invalidateSlashSession(' P 'ed.linkFormBlockId = nil' P 'ed.focusMusicId = nil' P; then
  ok "B25-U4a-4 复原链清斜杠/链接/音乐三位"
else
  bad "B25-U4a-4 复原链三位清理缺失"
fi
# B25-U4a-5 注册面扩展四处：doneCapsule/slashPanel 两新面 + scroll 滚动锚 +editor.view 的
# dockCompact 读数。沿革：拆分 B13 后五注册腿随编辑器视图族
if census @f "$EVIEWALL" '"editor.doneCapsule"' P '"editor.slashPanel"' P 'UITestScrollAnchor' P \
   '"dockCompact"' P '"editor.scroll"' P; then
  ok "B25-U4a-5 注册面扩展（完成胶囊/斜杠/滚动锚/坞态读）"
else
  bad "B25-U4a-5 注册面扩展缺处"
fi
# B25-U4a-6 待办勾选具名入口：EditorModel 定义 toggleTodoChecked、勾选钮与驱动同呼此入口（单一来源，
# 防两处内联漂移）。沿革：拆分 B13 后勾选钮调用点随 BlockRow
if census @f "$EMODELALL" 'func toggleTodoChecked' P @f "$EVIEWALL" 'editor.toggleTodoChecked(block)' P @e \
   ucode "$ucode" 'toggleTodoChecked(todo)' P; then
  ok "B25-U4a-6 toggleTodoChecked 具名入口三方同源"
else
  bad "B25-U4a-6 toggleTodoChecked 入口缺失或仍内联"
fi
# B25-U4a-7 EDT-09 现行口径：完成胶囊景断言以键盘通知行（EDIT kb visible=）
# 与三行序为准（fix_donecapsule_retract 后机制），驱动内无 safeArea 派生键盘的旧口径字面。
if census @e ucode "$ucode" 'EDIT kb visible=1' P 'EDIT kb visible=0' P 'triple_ordered' P 'safeAreaInsets' \
   A; then
  ok "B25-U4a-7 完成胶囊景以 kb 通知行 + 三行序断言"
else
  bad "B25-U4a-7 完成胶囊断言口径漂移"
fi

# ── E3 条目（转换语义单点化，impl_conversion_e3.md；
# 场景本体 EDT-16/17 归 U4a，本组只锁落码构造）──
# B25-E3-1 改判（2026-12-05，fix_editor_md_dual_state，设计 §6.1，R51）：
# 类型转换整面docs/reports/fix_editor_md_dual_state_20261205.md §六。
E3SEG_EXEC=$(awk '/func executeSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @f "$EMODELALL" 'func forgeMd' =1 'convertNodeType' =0 'clearTypeFields' =0 'convertSmartPrefix' \
   =0 @e E3SEG_EXEC "$E3SEG_EXEC" 'forgeMd(act, on:' =1; then
  ok "B25-E3-1 forge 单点在位 + 转换路零残留（双态改判）"
else
  bad "B25-E3-1 forge 单点缺失或转换路残留"
fi

# B25-E3-2 变体保留负查（M-04）：全文件不得再有 calloutType 赋值写点（旧斜杠恒写 note 已删；读取面
# calloutVariant 不在此列）。
if census @f "$SRC" '\["calloutType"\] =' =0; then
  ok "B25-E3-2 calloutType 零写点（重转变体保留）"
else
  bad "B25-E3-2 calloutType 出现写点（变体可能被抹）"
fi
# B25-E3-3 整表互换（F-04）：互换早路注释锚位于 promoteListItem 调用之前（顺序即语义：先判互换、
# 才升格），且早路内含 start 清除。
swappos=$(grep -n '整表换型（F-04' "$EMODELALL" | head -1 | cut -d: -f1)
prompos=$(grep -n 'promoteListItem(list: list, item: target)' "$EMODELALL" | head -1 | cut -d: -f1)
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 改判血统（2026-12-09 F-04 按审计建议双端收口）：Web 早路正名为 convert_list_whole、
# 注释锚随之更新；新增双端同名 Diag 决策行 EDIT list convert whole 锁。
if census @f "$EMODELALL" 'convert_list_whole 早路同构' P 'EDIT list convert whole' P && [ -n "$swappos" ] && [ -n "$prompos" ] \
   && [ "$swappos" -lt "$prompos" ]; then
  ok "B25-E3-3 列表互换整表换型早路在升格之前 + Diag 决策行"
else
  bad "B25-E3-3 整表互换早路缺失或顺序漂移"
fi
# B25-E3-4 start 传递（F-05）：exitListItem 尾表传递恰 2 处、mergeListItemBackward 首项摘除递增恰 3
# 处；三个 start 助手定义各 1。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁
# MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 硬编清理 A 路：认分支上下文集派生（尾表传递双支/首项递增三支逐支在位）。
ha_setstart=$(partA eq MomentEditorModelBlocks.swift 'setListStart(nl, listStart(of: list)' '尾表 start 按首项号传递' 'blocks.insert(p, at: li + 1)')
ha_shiftstart=$(partA eq MomentEditorModelCards.swift 'shiftListStart(list, by: 1)' 'nearestTextBlock(before: li)' '空首项被困格' 'else if li > 0, blocks[li - 1].isText' 'else if idx == 0 {')
if census @f "$EMODELALL" 'setListStart(nl, listStart(of: list)' "=$ha_setstart" 'shiftListStart(list, by: 1)' "=$ha_shiftstart" \
   'func listStart(of' =1 'func setListStart' =1 'func shiftListStart' =1 && [ "$ha_setstart" -gt 1 ] && [ "$ha_shiftstart" -gt 1 ]; then
  ok "B25-E3-4 start 传递两处 + 首项递增三处齐全"
else
  bad "B25-E3-4 start 传递/递增计数漂移"
fi
# B25-E3-5 改判（2026-12-05，fix_editor_md_dual_state，R51）：逐行拆项助手随转换路退役收敛——
# stripMdLineRuns/runsSplitByLine 定义各 1（forge 行集单点在位）；listLineRuns/留（负对照）。
# 原锁的尾随空段计数腿与列表case 腿随机制退役摘除，血统见设计 §6.1。（负对照）；runsSplitByLine 仍为
if census @f "$EMODELALL" 'func stripMdContent' =1 'stripMdLineRuns' =0 'mdTaskChecks' =0 \
   'func runsSplitByLine' =1 'listLineRuns' =0 'joinedLineRuns' =0 'ensureTrailingEmptyPara' =0; then
  ok "B25-E3-5 strip 全树走查单点在位 + 旧行集助手零残留（普查改判）"
else
  bad "B25-E3-5 行集助手漂移或退役残留"
fi
# B25-E3-6 改判（2026-12-05，fix_editor_md_dual_state，R51）：callout
# 尾随空段命题随转换路整面退役删除——convert("callout")写点零残留即本锁全义（forge callout 不补
if census @f "$EMODELALL" 'convert("callout")' =0; then
  ok "B25-E3-6 callout 转换写点零残留（双态改判）"
else
  bad "B25-E3-6 callout 转换写点残留"
fi

# B25-11 UITest 目录普查（偿还批四 C-4，audit_patch_debt §九.4）：catalog
# 二十九景名集与登记期望恒等（期望出处：plan_selftest_coverage 矩阵 §6 + U4a/U2/U3/U5 各批报告enum
# 定义集与 catalog 引用集双向恒等。
B2511OUT=$(python3 - "$UITESTALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
catseg = text.split("static let catalog", 1)[1] \
    .split("for def in defs", 1)[0]
pairs = {}
for chunk in catseg.split("UITestScenarioDef(")[1:]:
    mn = re.search(r'name: "(\w+)"', chunk)
    ms = re.search(r"steps:\s*(UITestScenario\w+)",
                   chunk)
    if mn and ms:
        pairs[mn.group(1)] = ms.group(1)
want = {
    "title_capsule_reedit",
    "title_capsule_reedit_compact",
    "title_caret_assert", "title_commit_escape",
    "title_center_geometry", "done_capsule_cycle",
    "md_dual_state", "md_dual_state_cycles",
    "editor_session", "attach_store",
    "enter_split",
    "block_type_matrix",
    "undo_redo_roundtrip", "image_block_seated_load",
    "gallery_items_follow", "gallery_add_append",
    "drag_pickup_statemachine",
    "drag_cross_column",
    "home_search_cycle", "home_surface_roundtrip",
    "home_card_tags",
    "home_list_actions", "home_row_delete_sync",
    "image_page_open",
    "image_bigset_pin_direct",
    "cover_bucket_direct",
    "image_area_tap_matrix",
    "card_edit_chrome_lifecycle",
    "avatar_longpress_gate",
    "settings_surface_roundtrip",
    "seed_placeholder_roundtrip",
    "media_content_convergence",
    "math_render_roundtrip",
    "bg_first_entry_flash",
    "hashtag_pill_roundtrip",
    "editor_body_tap_focus",
    "bg_sheet_remove_refresh",
}
bad = []
if set(pairs) != want:
    bad.append("catalog!=want: "
               + ",".join(sorted(set(pairs) ^ want)))
enums = {}
for m in re.finditer(r"enum (UITestScenario\w+) \{",
                     text):
    enums[m.group(1)] = m.start()
if set(enums) != set(pairs.values()):
    bad.append("enums!=referenced: "
               + ",".join(sorted(
                   set(enums) ^ set(pairs.values()))))
starts = sorted(enums.values())
for name, pos in enums.items():
    ends = [s for s in starts if s > pos]
    seg = text[pos:min(ends) if ends else len(text)]
    n_steps = seg.count("UITestStep(")
    n_assert = seg.count("assertions.append")
    if n_steps < 1 or n_assert < 1:
        bad.append(f"{name}: steps={n_steps} "
                   f"assertions={n_assert}")
print(f"B25-11 catalog census: {len(pairs)} "
      "scenarios checked")
for b in bad:
    print("B25-11 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B2511CODE=$?
echo "$B2511OUT" | sed 's/^/  /'
if [ "$B2511CODE" = 0 ]; then
  ok "B25-11 UITest 目录普查（二十九景名集恒等 + 每景构造器步 ≥1 + 断言追加 ≥1 + enum 定义集 == 引用集）"
else
  bad "B25-11 UITest 目录普查漂移（见上 B25-11 行）"
fi

echo "[26] 标题落点映射（B-4，定案 plan_title_tap_caret.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEWALL")
# T26-1 字段常驻 representable：TitleTextField定义在位（UIViewRepresentable + Coordinator三委托）；
# CAP 段 SwiftUI 原生 TextField 零残留（T24-1 同口径，此处盯定义侧）。
if census @f "$TFIELD" 'struct TitleTextField: UIViewRepresentable' P 'func makeCoordinator' P \
   'textFieldDidBeginEditing' P 'textFieldDidEndEditing' P; then
  ok "T26-1 标题字段 representable + Coordinator 委托在位"
else
  bad "T26-1 representable 结构缺失"
fi
# T26-2 焦点单一真相：状态位在 TitleFieldControl（@Published focused）；HDR 段 @FocusState 零残留、
# titleFocused 只剩只读别名定义一处。
if census @f "$TFIELD" 'final class TitleFieldControl' P '@Published var focused' P @e HDR "$HDR" \
   '@FocusState private' A 'private var titleFocused: Bool {' P; then
  ok "T26-2 焦点单一真相在 control（别名只读、@FocusState 退场）"
else
  bad "T26-2 焦点真相分裂或旧状态位残留"
fi
# T26-3 入口签名冻结 + 行序：activateTitleFrom-Capsule(atX:) 定义在位；入口内
# pendingCaret赋值行必须在 focused=true 行之前（先定格后置焦，方案 P5）。
ent=$(awk '/func activateTitleFromCapsule/,/^}/' "$EVIEWALL")
ppos=$(echo "$ent" | grep -n 'pendingCaret = ' | head -1 | cut -d: -f1)
fpos=$(echo "$ent" | grep -n 'titleControl.focused = true' | head -1 | cut -d: -f1)
if census @e HDR "$HDR" 'func activateTitleFromCapsule(' P @e ent "$ent" 'atX: CGFloat?' P && [ -n "$ppos" ] \
   && [ -n "$fpos" ] && [ "$ppos" -lt "$fpos" ]; then
  ok "T26-3 落点入口签名冻结 + 记号先于置焦的行序"
else
  bad "T26-3 入口签名漂移或行序反转"
fi
# T26-4 纯函数文件纪律：TitleTapCaret 只 import Foundation；两函数签名在位；
# 数值断言主文件在位（tree swiftc 独立编译真跑，见 impl 报告）。
if census @f "$TCARET" '^import' =1 'import Foundation' P 'static func caretScalarIndex(' P \
   'static func utf16Offset(' P && [ -f tests/title_tap_caret_main.swift ]; then
  ok "T26-4 落点纯函数 Foundation-only + 断言主文件在位"
else
  bad "T26-4 纯函数纪律破坏"
fi
# T26-5 落定后只施加：Coordinator 施加点在位（didBegin 后一拍 + 回读比对 + 不符记 error行）；
# updateUIView 编辑期禁反写锚（组字/编辑中不回写 field.text 的守卫行）。
if census @f "$TFIELD" 'title caret readback ' P 'mismatch want=' P 'title caret -> ' P 'markedTextRange' P; then
  ok "T26-5 落点施加 + 回读比对 + 组字守卫在位"
else
  bad "T26-5 落点施加链缺失"
fi
# T26-6 量测同源：titlePrefixWidths 在位且段内粗体量测口径多处同源（capsuleWidth 与本量测同为 14
# 粗体 + kern -0.2，P2 耦合钉子在函数注释）。改判注（feat_font_weight_system_
# 硬编清理 A 路：下限认粗体面集派生（返回钮/预览标题/胶囊高量测逐面在位）。
ha_bold=$(printf '%s' "$HDR" | partA ge - 'weight: .bold' 'Icons.chevronLeft' 'Text(scalarPrefix' 'private var capsuleHeight')
if census @e HDR "$HDR" 'weight: .bold' ">=$ha_bold" 'func titlePrefixWidths' P && [ "$ha_bold" -gt 1 ]; then
  ok "T26-6 前缀宽量测与呈现属性同源"
else
  bad "T26-6 量测口径漂移"
fi
# T26-7 驱动可调：胶囊注册动作 tap 指向同一入口（atX 透传），S1 经注册表调入口而非另开路径——CAP
# 段注册块内 activateTitleFromCapsule调用在位（与 T24-2 的手势调用合计 ≥2 处）。
# 硬编清理 A 路：下限认双消费者派生（手势/驱动注册逐者在位）。
ha_act=$(printf '%s' "$CAP" | partA ge - 'activateTitleFromCapsule(' 'SpatialTapGesture' '"tap": { x in')
if census @e CAP "$CAP" 'activateTitleFromCapsule(' ">=$ha_act" && [ "$ha_act" -gt 1 ]; then
  ok "T26-7 胶囊入口双消费者（手势 + 驱动注册）在位"
else
  bad "T26-7 驱动未共用胶囊入口"
fi
# T26-8 字段尺寸契约（0.9.56 竖排渲染异常根治，fix_title_vertical_render.md）：represen-table
# 必须自带 sizeThatFits——宽只认提议（proposal.width 在位）、高只认字段自身量提议不采）。
# 缺此契约时字段按缺省口径成为法」这一类缺席缺陷，故本条专锁契约本身。
TFIT=$(awk '/func sizeThatFits/{f=1} f{print} f&&/^    }$/{exit}' "$TFIELD")
if census @e TFIT "$TFIT" 'proposal.width' P 'sizeThatFits(CGSize(' P 'proposal.height' A && [ -n "$TFIT" ]; then
  ok "T26-8 字段尺寸契约在位（宽随提议、高为字段自身量测）"
else
  bad "T26-8 representable 尺寸契约缺失（纵向灵活回潮）"
fi
# T26-9 呈现对账锚（占位色）：旧 SwiftUI 字段占位走系统占位色；representable 的
# attrib-utedPlaceholder 须同色（UIColor.placeholder-Text 在位）——初版误填正文主色，空标题时
if census @f "$TFIELD" 'UIColor.placeholderText' P 'attributedPlaceholder' P; then
  ok "T26-9 占位色与旧字段同源（系统占位色）"
else
  bad "T26-9 占位色漏复刻（主色冒充占位色）"
fi

echo "[27] 桥场景库 M3a（方案 plan_bridge_m3.md，定案 impl_bridge_m3a.md）"
# B27-1 文件与构建：场景文件在位且进 build 三名单（每遍名单 + 专属 .o + 链接行）；push_small
# 名单在本机仓外、存在时同查（同 B25-1口径）。
scenpush=1
if [ -f "$PUSHSM" ]; then
  grep -q "MomentBridgeScenarios.swift" "$PUSHSM" || scenpush=0
fi
if census @f "$SH" 'bridge_scenarios.o' P && [ -f "$BSCENALL" ] && [ "$scenpush" = 1 ]; then
  ok "B27-1 场景文件在位、构建名单/primary 遍/链接行 + 传输名单齐全"
else
  bad "B27-1 场景文件缺失或构建/传输名单不全"
fi
# B27-2 注册表与清单：十八景 id 在注册表逐个在位（M3a 四 + M3b 四 + 快照线回归景二 +M3c 运维三 +
# 连删压测景一 + 附件回收景一 +回收页全环景一，计数与注册表条目数一致口径，方案 §7；基数改判沿革：
# 回归景 snapshot_pending_
regok=1
regcnt=0
for s in weather_settings_flow \
         ops_convergence language_roundtrip \
         delete_restore_roundtrip \
         delete_burst_roundtrip \
         attachment_gc_roundtrip \
         recycle_bin_roundtrip \
         drag_semantic_reorder \
         bg_apply_instant \
         snapshot_restore_drill \
         snapshot_pending_window_restore \
         snapshot_deleted_rows_restore \
         safe_mode_drill ops_command_drill \
         cache_clear_drill \
         weather_lang_roundtrip \
         persist_snapshot_isolation \
         multiselect_export \
         multiselect_delete \
         editor_selection_crossline; do
  grep -q "\"$s\"" "$BSCENALL" || regok=0
  regcnt=$((regcnt + 1))
done
if census @f "$BSCENALL" 'BridgeScenarioDescriptor(' "=$regcnt" && [ "$regok" = 1 ] && [ "$regcnt" -gt 1 ]; then
  ok "B27-2 场景注册表二十景齐全（线 BU2 移除 drag_trace_review/create_transition/home_scroll_perf 三景后 23→20；余景分面见注册表）"
else
  bad "B27-2 场景注册表缺景或条目数漂移"
fi
# B27-3 场景门：分发器声明制验足（注册表解析 +参数面校验 + scope_denied 点名缺层）
# 与场级两段条件（containsHighRisk 才入两段）在位；引擎互斥回 run_conflict。
if census @f "$BTOOLSALL" 'BridgeScenarioRegistry' P 'validateParams' P 'if let layer = missing.first' P \
   'scenarioDesc?.containsHighRisk' P @f "$BSCENALL" 'code: "run_conflict"' P; then
  ok "B27-3 场景声明制门（验足点名 + 参数面 + 场级两段条件 + run_conflict）"
else
  bad "B27-3 场景门机制缺失"
fi
# B27-4 正文红线（本组核心，方案 §5.3）：正文级四件名在 BSCEN 与 BPROTO
# 的代码行零出现（注释提及不算，同 B16-3 口径——评审落地前此断言不得删改，改判须连同桥方案 §12.1 结
# 阶段三改判（2026-12-26）：正文四件已入册
# BPROTO 合法在位，红线收窄为场景面零引用。
scencode=$(grep -v '^[[:space:]]*//' "$BSCENALL")
redok=1
for t in notes_create editor_insert_block \
         editor_update_block editor_set_block_type; do
  echo "$scencode" | grep -q "\"$t\"" && redok=0
done
if census @f "$BSCENALL" 'key: "(text|blocks|runs)"' AE 'notesGet' A && [ "$redok" = 1 ]; then
  ok "B27-4 正文红线（场景面四件零引用 + 参数表零正文键 + 证据零正文回读，阶段三改判）"
else
  bad "B27-4 正文红线被破（四件混入/参数表含正文键/证据回读正文）"
fi
# B27-5 journal 与卫生：journal 落点/状态枚举（含 awaiting_manual_reopen）/7 天过期/单会话景
# libraryHash 对账与 hygiene_failed 降格在位。
if census @f "$BSCENALL" 'bridge-scenarios' P 'runs.json' P 'awaiting_manual_reopen' P '86_400_000' P \
   'code = "hygiene_failed"' P 'libraryHash()' P; then
  ok "B27-5 journal 落盘/保留/过期 + 卫生对账降格在位"
else
  bad "B27-5 journal/卫生机制缺失"
fi
# B27-6 快照纪律：场景写步经 BridgeWriteSupport快照入口；BSCEN 内 exportZip( 零出现（同
# B16-12 口径，不污染备份新鲜度）。
if census @f "$BSCENALL" 'BridgeWriteSupport.shared' P 'ensureSnapshot' P 'exportZip(' A; then
  ok "B27-6 场景快照纪律（写前快照入口 + 零 exportZip）"
else
  bad "B27-6 快照纪律缺失或混入 exportZip"
fi
# B27-7 受限集排除：safeLimitedTools 与场景三名 + 量测名交集为空（安全模式下场景面全拒，方案 §5.4）
# 。
SL27=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL")
if census @e SL27 "$SL27" 'scenarios_|metrics_create_settle' AE; then
  ok "B27-7 安全模式受限集不收场景/量测四件"
else
  bad "B27-7 场景/量测工具混入受限集"
fi
# B27-8 续跑双钩子与打点：启动扫描（协调器start 尾 resumePendingRuns via=boot）+
# 模式翻转通知（try_normal 内 noteModeFlippedTo Normal）在位；SCENARIO 打点模板齐备；共用互
if census @f "$BRIDGEALL" 'resumePendingRuns(' P 'via: "boot")' P @f "$BOPSALL" 'noteModeFlippedToNormal' P \
   @f "$UITESTALL" 'tryClaimExternalRun' P @f "$BSCENALL" 'SCENARIO run begin' P 'SCENARIO step' P \
   'SCENARIO suspend' P 'SCENARIO resume' P 'SCENARIO hygiene' P 'SCENARIO run end' P; then
  ok "B27-8 续跑双钩子（boot/modeflip）+ SCENARIO 打点 + 共用互斥单锁"
else
  bad "B27-8 续跑钩子/打点/互斥缺失"
fi
# B27-9 描述符完整性：每条目含 requiredScopes与 grades 声明（结构扫描：条目构造点逐个含两字段名——
# 注册表 4 条目 + 结构定义/字典面/可用性计算合计 ≥7 处 requiredScopes、grades
# 硬编清理 A 路：字段下限认注册表条目数派生（每景须声明两字段）。
if census @f "$BSCENALL" 'requiredScopes' ">=$regcnt" 'grades' ">=$regcnt" && [ "$regcnt" -gt 1 ]; then
  ok "B27-9 描述符完整性（requiredScopes/grades 逐条目声明）"
else
  bad "B27-9 描述符字段声明不全"
fi
# B27-10 注册↔分发恒等（偿还批四 C-4，audit_patch_debt §九.4）：注册表描述符 id
# 集与步表分发（mainSteps）case 集双向恒等——描述符有而分发无的景会以空步表「跑通」（mainSteps
# 对数对此全绿，本条补派生恒等；跨重启景（phases描述符 phases 声明集恒等（多/漏一条皆红）。
B2710OUT=$(python3 - "$BSCENALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
allseg = text.split(
    "static let all: [BridgeScenarioDescriptor] = [",
    1)[1].split("static func descriptor", 1)[0]
desc = {}
for chunk in allseg.split(
        "BridgeScenarioDescriptor(")[1:]:
    mid = re.search(r'id: "(\w+)"', chunk)
    mph = re.search(r'phases: "(\w+)"', chunk)
    if mid:
        desc[mid.group(1)] = mph.group(1) if mph else ""
mainseg = text.split("static func mainSteps", 1)[1] \
    .split("static func resumeSteps", 1)[0]
main_cases = set(re.findall(r'case "(\w+)":', mainseg))
resumeseg = text.split("static func resumeSteps", 1)[1]
resume_cases = set(re.findall(
    r'case "(\w+)":',
    resumeseg.split("\n    }", 1)[0]))
want_resume = {k for k, v in desc.items()
               if v == "crossRestart"}
bad = []
if set(desc) != main_cases:
    bad.append("desc!=main: "
               + ",".join(sorted(
                   set(desc) ^ main_cases)))
if resume_cases != want_resume:
    bad.append("resume!=crossRestart: "
               + ",".join(sorted(
                   resume_cases ^ want_resume)))
print(f"B27-10 registry census: {len(desc)} desc / "
      f"{len(main_cases)} main / "
      f"{len(resume_cases)} resume")
for b in bad:
    print("B27-10 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B2710CODE=$?
echo "$B2710OUT" | sed 's/^/  /'
if [ "$B2710CODE" = 0 ]; then
  ok "B27-10 场景注册↔分发恒等（描述符集 == mainSteps 集 + resume 集 == crossRestart 声明集）"
else
  bad "B27-10 场景注册/分发漂移（见上 B27-10 行）"
fi
# B27-11 景体非空转普查（C-4 同批）：每个步表构造器（被 main/resume 分发引用的 *Steps 函数）
# 段内须真构造 ≥1 步且 ≥1 条断言——景名登记在册但步体空转/断言被摘空，B27-2/B67-1
# 的集与分发引用集双向恒等（定义了没人分发、或
B2711OUT=$(python3 - "$BSCENALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
defined = {}
for m in re.finditer(
        r"(?:private )?static func\s+(\w+Steps)\(\)",
        text):
    defined[m.group(1)] = m.start()
sw = text.split("static func mainSteps", 1)[1] \
    .split("static func dragTraceReviewSteps",
           1)[0]
referenced = set(re.findall(r"return (\w+Steps)\(\)",
                            sw))
bad = []
if set(defined) != referenced:
    bad.append("defined!=referenced: "
               + ",".join(sorted(
                   set(defined) ^ referenced)))
starts = sorted(defined.values())
for name, pos in defined.items():
    ends = [s for s in starts if s > pos]
    banner = text.find("\n// ──", pos)
    if banner > 0:
        ends.append(banner)
    seg = text[pos:min(ends) if ends else len(text)]
    n_steps = seg.count("BridgeScenarioStep(")
    n_assert = seg.count("UITestAssertion(")
    if n_steps < 1 or n_assert < 1:
        bad.append(f"{name}: steps={n_steps} "
                   f"assertions={n_assert}")
print(f"B27-11 builder census: {len(defined)} "
      "builders checked")
for b in bad:
    print("B27-11 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B2711CODE=$?
echo "$B2711OUT" | sed 's/^/  /'
if [ "$B2711CODE" = 0 ]; then
  ok "B27-11 景体非空转普查（十构造器逐个步 ≥1 + 断言 ≥1 + 定义集 == 分发引用集）"
else
  bad "B27-11 景体空转或构造器漂移（见上 B27-11 行）"
fi

echo "[28] 标题横排点按卡死根治（坞态会话锁存 + 翻转面包屑，定案 fix_title_compact_freeze.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEWALL")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEWALL")
# CW/DOCKDEF 取段沿革：拆分 B13 后 capsule-Width 与 dockCompact 随 EditorHeaderView迁
# MomentEditorView.swift，两取段改指$EVIEW（段内容不变）。
CW=$(awk '/^private var capsuleWidth/,/^\/\/\/ meta/' "$EVIEWALL")
DOCKDEF=$(awk '/private var dockCompact: Bool \{/{f=1} f{print} f&&/^    \}$/{exit}' "$EVIEWALL")
# F28-1 锁存单一来源：坞分支 = 会话中读锁存、非会话读实时；分支定义本身不直读 scrollY（实时读数只在
# liveDockCompact 一处）；旧活公式（阈值与焦点同行）零残留；锁存载体（Observable-
if census @e DOCKDEF "$DOCKDEF" 'titleFocused ? dockSession.latchedCompact : liveDockCompact' PF 'scrollY' A \
   @e HDR "$HDR" 'scroll.scrollY > 30 &&' =0F 'final class DockSession: ObservableObject' PF \
   '@StateObject private var dockSession' PF; then
  ok "F28-1 坞分支会话锁存单点派生（旧活公式零残留）"
else
  bad "F28-1 坞分支仍为活公式或锁存缺失"
fi
# F28-2 同步三点在位：onAppear 初值、滚动变化（非会话守卫下）、失焦归位——锁存的实时赋值恰三处，
# 会话开始那一刻锁存必等于当刻实时值。
# 硬编清理 A 路：同步点认三时点上下文集派生（出现/滚动/失焦逐点在位），
# 写者总数与同步点恒等（封闭性）。
ha_latched=$(printf '%s' "$HDR" | partA eq - 'dockSession.latchedCompact = liveDockCompact' '.onAppear { dockSession' '.onChange(of: scroll.dockCompact)' '.onChange(of: titleControl.focused)')
if census @e HDR "$HDR" '.onAppear { dockSession.latchedCompact = liveDockCompact }' PF 'if !titleFocused' \
   PF 'dockSession.latchedCompact = liveDockCompact' "=${ha_latched}F" && [ "$ha_latched" -gt 1 ]; then
  ok "F28-2 锁存同步三点在位（出现/滚动/失焦）"
else
  bad "F28-2 锁存同步点缺失或多出"
fi
# F28-3 写者封闭：锁存的全部写点恰为同步三处（经 dockSession.latchedCompact 之名赋值计数 = 3；
# 类内初值不经此名）；会话期内无其他写者（翻转只许发生在非会话期由此封闭保证）。
if census @e HDR "$HDR" 'dockSession.latchedCompact =' "=${ha_latched}F" && [ "$ha_latched" -gt 1 ]; then
  ok "F28-3 锁存写者封闭（同步三点，无会话期写者）"
else
  bad "F28-3 锁存出现未登记写者"
fi
# F28-4 面包屑在位：坞翻转逐次记行（带计数与来源、计数自增恰一处）、标题会话结束记行——
# 下次同类问题仅凭 diag_tail 即可分辨翻转风暴与单点冻住。
if census @e HDR "$HDR" 'EDIT dockflip compact=' PF 'dockSession.flipCount += 1' =1F @e CAP "$CAP" \
   'EDIT title session end' PF; then
  ok "F28-4 坞翻转/会话面包屑在位（计数 + 来源）"
else
  bad "F28-4 面包屑缺失"
fi
# F28-5 竖排路径与宽度口径零改动锚：两分支仍各以 compact true/false 调同一 titleCapsule、meta
# 行仍按 compact 显隐；capsuleWidth 只消费坞分支派生、不直读锁存/实时（宽与形同源）。
if census @e HDR "$HDR" 'titleCapsule(compact: true)' PF 'titleCapsule(compact: false)' PF @e CAP "$CAP" \
   'if !compact {' PF @e CW "$CW" 'liveDockCompact|latchedCompact|dockSession' AE; then
  ok "F28-5 两分支/ meta 显隐/宽度同源零改动"
else
  bad "F28-5 竖排路径或宽度口径被波及"
fi

echo "[29] 编辑页完成面（改判 fix_native_123_verdicts_20261205 件 1：完成 ✓ 自页眉竖向胶囊（2026-11-27 规格）迁键盘附件条、胶囊展开退役、••• 回归纯圆钮；本组改锁完成单点/桥面/Diag 链，展开形态锁退役注血统。0.9.125 再改判（用户 2026-12-06 装机裁定）：✓ 改回页眉竖向胶囊原位、附件条整套退役、MD 内容回悬浮条——F29-1 展开形态锁恢复、悬浮条段完成勾负对照）"
# SZ216 拆分沿革：doneExpanded/moreCapsule 迁 MomentEditorHeaderCapsule.swift，HDR29 合读两文件（段内容不变）。
HDR29=$(cat "$EHEADER" MomentEditorHeaderCapsule.swift | sed -n '/^struct EditorHeaderView/,$p')
# EXP29/FIN29 取段沿革：拆分 B13 后 done-Expanded 与 finishEditing 随 EditorHeader-View 迁
# MomentEditorView.swift，两取段改指 $EVIEW（段内容不变）。
EXP29=$(awk '/var doneExpanded/{f=1} f{print} f&&/^}$/{exit}' "$EVIEWALL")
FIN29=$(awk '/func finishEditingSession/{f=1} f{print} f&&/^    }$/{exit}' "$EVIEWALL")
ACC29=$(awk '/var mdBarLayer/{f=1} f{print}' "$EVIEWALL")
# ACC29BAR = 悬浮条呈现段（Menus mdBarLayer）：0.9.125 负对照只查呈现段——完成单点定义在Header
# 段（合读序在本段之前）、不入本段。沿革：123/124 期本段为 Accessory 文件的
ACC29BAR=$ACC29
# GLY29 取段沿革：拆分 B7 后 CheckmarkGlyph随令牌与玻璃族迁 MomentTokens.swift，
# 改指$TOKENS（段内容不变）。
GLY29=$(awk '/struct CheckmarkGlyph/{f=1} f{print} f&&/^}$/{exit}' "$TOKENS")
# F29-1 改判（123 件 1）：尾随位只挂 moreMenu-Button 一处（HDR 内出现 2 次 = 调用点 + 定义）、
# 纯圆钮 46×46、玻璃半径 pill 在 HDR 内恰 2 处（返回钮 + 本钮）；展开胶囊形态零残留（负对照：
# moreCapsule/92 高字面消失）；
# F29-1 再改判（0.9.125，用户 2026-12-06）：+ 胶囊容器）；悬浮条段完成勾负对照（呈现
# 改判（2026-12-09 Duo 竖栏 + 大屏铬面批）：moreCapsule 双形态挂载
# （竖栏 + 普通横排）+ 定义 = 3；胶囊帧 46 基准随 chromeScale 缩放。
# 硬编清理 A 路：认挂载/定义上下文集派生（竖栏挂载/横排挂载/定义逐处在位；
# pill 玻璃返回钮/胶囊钮逐钮在位）。
ha_more=$(printf '%s' "$HDR29" | partA eq - 'moreCapsule' 'private var railHeaderOverlay' 'private var headerOverlay' 'var moreCapsule: some View')
ha_pill29=$(printf '%s' "$HDR29" | partA eq - 'glassControl(radius: Radius.pill)' 'Icons.chevronLeft' 'var moreCapsule: some View')
if census @e HDR29 "$HDR29" 'var moreCapsule' PF 'moreCapsule' "=${ha_more}F" 'moreMenuButton' AF \
   'expanded ? 92 : 46' PF 'width: 46 * duo.chromeScale' PF 'glassControl(radius: Radius.pill)' "=${ha_pill29}F" @e ACC29BAR \
   "$ACC29BAR" 'finishEditingSession()' AF @e ACC29 "$ACC29" 'liveSelHasRange' PF 'openSlashBrowse()' PF && [ "$ha_more" -gt 1 ] && [ "$ha_pill29" -gt 1 ]; then
  ok "F29-1 页眉竖向胶囊完成（展开形态恢复）+ 悬浮条只承 MD 内容"
else
  bad "F29-1 完成面结构不符（胶囊/附件条/残留）"
fi
# F29-2 触发源 = 键盘通知事实源（0.9.56 真机回归根治，定案 fix_donecapsule_retract.md）：
# 声明恰一处、写点收敛 setKbVisible 一处、通知两名各一处、旧 safeBottom 边沿喂入零残留、展开sb > 0
# 在落下边沿永不回假，拓扑再单源也闩锁。本条改锁「源的种类」：键盘可见性只许平台通知
# F29-2 改判（2026-12-11 体检线3 A1）：通知面补
# WillChangeFrame（可见期帧高变化跟随），三通知
# 各一处同点喂入；hide 甄别与帧决策行归 MID4 锁。
if census @+ =0F 'ui.kbVisible = kbVis' @f "$SRC" @f "$EVIEWALL" @. \
   && census @f "$EVIEWALL" '@Published var kbVisible' =1F 'keyboardWillShowNotification' =1F 'keyboardWillChangeFrameNotification' =1F 'keyboardWillHideNotification' =1F 'kbVisible = visible' =1F @e EXP29 "$EXP29" 'ui.kbVisible' PF; then
  ok "F29-2 键盘触发事实源（通知单点喂入、旧几何派生零残留）"
else
  bad "F29-2 键盘触发源不符（须通知单点、禁几何派生）"
fi
# F29-3 改判（123 件 1）：旧形态锁「附件栏零出现」（胶囊时代的反面口径）——附件条现为完成正路：
# 锁安装单点（Accessory 文件内赋值恰一、Header/Menus 无第二安装面）+ 旧三字
# 2026-12-15 改判：kb-accessory 对照景 sim-only 用 inputAccessoryView（MomentSimKbScenes），生产文件零残留口径不变、sim 景文件除外
if census @f "$SRC" 'ToolbarItemGroup' =0F 'Button("完成")' =0F 'title: "完成"' =0F \
   && [ "$(grep -cF 'inputAccessoryView' $(ls *.swift | grep -v '^MomentSim') | awk -F: '{s+=$2} END {print s}')" = 0 ]; then
  ok "F29-3 附件条整套退役（inputAccessoryView 零残留）+ 旧完成钮零残留"
else
  bad "F29-3 附件残留或旧钮残留不符"
fi
# F29-4 勾形在位：CheckmarkGlyph 为纯 Path 折线（三点 = move + 两段 addLine）、
# 描边圆头在使用点（线宽 2.8），且无 Text 形态的完成字样被渲染（accessibilityLabel 不在此列）。
# 硬编清理 A 路：认三点折线上下文集派生（起点至中点/中点至终点逐段在位）。
ha_glyph=$(printf '%s' "$GLY29" | partA eq - 'addLine' 'h * 0.54' 'h * 0.70')
if census @e GLY29 "$GLY29" 'struct CheckmarkGlyph: Shape' PF 'var p = Path()' PF 'addLine' "=${ha_glyph}F" @e HDR29 \
   "$HDR29" 'lineWidth: 2.8 * duo.chromeScale,' PF @f "$SRC" 'Text("完成")' =0F && [ "$ha_glyph" -gt 1 ]; then
  ok "F29-4 打勾矢量形在位（纯 Path、无文字形）"
else
  bad "F29-4 勾形缺失或混入文字"
fi
# F29-5 抑制矩阵：展开派生格齐全（菜单/导出/底表/拖拽/拾起菜单任一在位即抑制）。改判（2026-12-04，
# fix_menu_unify_formU，R51）：形态 U 后菜单单层单字段，原「块菜单」
if census @e EXP29 "$EXP29" '!ui.showMenu' PF '!ui.showExport' PF '!ui.showBgSheet' PF \
   'editor.draggingId == nil' PF 'editor.cardMenuBlockId == nil' PF; then
  ok "F29-5 展开抑制矩阵五格齐全"
else
  bad "F29-5 抑制格缺失"
fi
# F29-6 改判（123 件 1）：胶囊动效锚（高度0.25/勾淡入 0.1）随展开机制退役摘除；余下判据不变——Diag
# 两行（done 在 Accessory 段、expand/collapse 在 Header 段，EVIEWALL 合计
# 硬编清理 A 路：认双行/双单点分解派生（done 行/展开行、辞焦面/完成面逐点在位）。
ha_done=$(( $(cntAF 'EDIT donecapsule done' "$EVIEWALL") + $(cntAF 'EDIT donecapsule \(ex' "$EVIEWALL") ))
ha_resign=$(partA eq "$EVIEWALL" '#selector(UIResponder.resignFirstResponder)' 'func dismissKeyboardForSurface' 'func finishEditingSession')
if census @f "$EVIEWALL" 'EDIT donecapsule' "=${ha_done}F" '#selector(UIResponder.resignFirstResponder)' "=${ha_resign}F" @e FIN29 \
   "$FIN29" 'sendAction(' PF 'exitCardEdit(via: "done")' PF 'commitTitle' AF && [ "$ha_done" -gt 1 ] && [ "$ha_resign" -gt 1 ]; then
  ok "F29-6 Diag 两行/辞焦双单点(done+surface,2026-12-15改判)/完成单点在位"
else
  bad "F29-6 完成动作链不符"
fi
# F29-7 事实链可判读 + 喂入生命周期 + 派生全输入基数：kbVisible 翻转 Diag 行恰一处（src=notify
# 带键盘高，桥侧可逐段判读）；通知观察token 三点（声明/三通知循环注册/deinit
# 遍历注销，2026-12-11 体检线3 A1 循环注册改判，旧四点=两注册展开形态退役）在
# 硬编清理 A 路：token 认三点分解派生（声明/注册追加/deinit 注销逐点在位）；
# 派生输入合取认无析取（输入集由 F29-5 逐格锁）。
ha_kbtok=$(( $(cntAF 'private var kbTokens' "$EVIEWALL") + $(cntAF 'kbTokens.append' "$EVIEWALL") + $(cntAF 'for t in kbTokens' "$EVIEWALL") ))
if census @f "$EVIEWALL" 'EDIT kb visible=' =1F 'kbTokens' "=${ha_kbtok}F" 'removeObserver' =1F @e EXP29 "$EXP29" '||' \
   =0F && [ "$ha_kbtok" -gt 1 ]; then
  ok "F29-7 kb 翻转行/观察注销/派生基数在位"
else
  bad "F29-7 事实链判读面或派生基数不符"
fi

echo "[30] 首页搜索胶囊同源派生 + 内容布局对齐（定案 fix_home_search_layout.md）"
# 段尾锚沿革：拆分 B11 后 CompactTitle 随设置族迁出，ListView 段尾锚改 @main（段内容不变；
# EMP30/PFSEG_HOME/F30-25 同改）。
LV=$(awk '/^struct ListView: View \{/,0' "$HOMEALL")
# CAP30 改指（fix_home_scroll_perf）：搜索胶囊随页眉抽 HomeFloatingHeader 迁$HHDR（订阅粒度根治），
# 段改读新文件至文件尾（胶囊为其末位成员）；锁值/判据
# 改判（2026-12-11 搜索形态分流）：inline 原地展开 searchCapsule +
# 字段行单点 HomeSearchFieldRow + 键盘胶囊（同文件其后）；段含三面。
CAP30=$(awk '/private var searchCapsule/,0' "$HHDR")
GH30=$(awk '/func groupHeader/{f=1} f{print} f&&/^    \}$/{exit}' "$HOMEALL")
# GRIDH30 提取终点改锚（fix_home_grid_land-scape）：组头已移出 LazyVGrid、
# gridCellColumns在首页网格退役，原终点锚失效；改以组内首个gridSublist 调用为界（组头块恒在其前）。
GRIDH30=$(awk '/Text\(group\.title\)/,/gridSublist\(group: group, kind: "img"/' "$HOMEALL")
AV30=$(awk '/^struct AvatarView/,/^extension Notification/' "$HOMEALL")
# CT30 改指沿革（线 AI SZ216 拆分）：CompactTitle 迁 MomentSubpageLayout.swift，取段改指该文件（段容不变）。
CT30=$(awk '/^struct CompactTitle/,/^}$/' MomentSubpageLayout.swift)
# F30-1 搜索胶囊单一真相 + 字段常驻：展开态由@FocusState 派生、旧 searchOpen
# 标志的代码残留（声明/读写）零——注释中的历史记述不计；字段恒在层级：分支条件不得是焦点本身（同事
if census @e LV "$LV" '@FocusState var searchFocus: SearchFieldID?' PF '@FocusState var searchFocused: Bool' AF @e CAP30 "$CAP30" 'if searchFocused {' AF 'if !(searchFocus.wrappedValue != nil)' AF \
   'TextField(' =1F '.focused(searchFocus, equals: fieldID)' PF @f "$HHDR" 'enum SearchFieldID' PF @f "$SRC" 'var searchOpen|nav\.searchOpen' =0E; then
  ok "F30-1 胶囊焦点单源派生 + 字段常驻（枚举case定向/触发恒在/旧标志零残留）"
else
  bad "F30-1 胶囊开合结构漂移（独立标志/焦点分支/字段非常驻）"
fi
# F30-2 辞焦收敛路径齐全：字段焦点绑定 + 回车onSubmit 辞焦（src=submit）+ 清除钮辞焦（src=clear）+
# 离开首页收敛点 resignSearch无参调用全集（点名集版，补丁债偿还批三改makeRowEntry pin/delete），
# 与登记集恒等对照见 repay_patch_debt_3.md）。在席边界普查扩读两文件、点名集恒等口径不变。
# 普查扩读三文件、点名集恒等口径不变。
F30CENSUS=$(python3 - "$HOMEALL" "$HHDR" MomentHomeMultiSelect.swift <<'PYEOF'
import sys
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
def is_code(i):
    return not lines[i].strip().startswith("//")
def find(pat, start=0):
    for i in range(start, len(lines)):
        if pat in lines[i]:
            return i
    return -1
def next_code(i):
    j = i + 1
    while j < len(lines) and (not lines[j].strip() or not is_code(j)):
        j += 1
    return lines[j] if j < len(lines) else ""
calls = [i for i, l in enumerate(lines)
         if "resignSearch()" in l and is_code(i)]
found = {}
def seg_calls(a, b):
    return [i for i in calls if a <= i < b]
def key_by_next(i, mapping):
    nxt = next_code(i)
    for pat, key in mapping:
        if pat in nxt:
            return key
    return None
a, b = find("struct ListView: View {"), find("func resignSearch")
for i in seg_calls(a, b):
    above = "\n".join(lines[max(a, i - 6):i])
    if "onResignSearch: { resignSearch() }" in lines[i]:
        found["header resign wiring"] = i
    elif '"tapAvatar": { _ in' in above:
        found["home.view tapAvatar"] = i
    else:
        found[f"UNNAMED@{i + 1}"] = i
a, b = find("func createAndOpen()"), find("func openMemo")
for i in seg_calls(a, b):
    found["createAndOpen"] = i
a = find("func openMemo")
b = find("private func ", a + 1)
for i in seg_calls(a, b):
    found["openMemo"] = i
# 页眉两点改读 $HHDR（fix_home_scroll_
# perf 页眉抽子视图）：辞焦经注入闭包
# onResignSearch 到达，调用字面随之改判；
# 本体仍为 ListView.resignSearch（接线点
# 入册），点名集恒等口径不变。
hlines = open(sys.argv[2], encoding="utf-8").read().splitlines()
hcalls = [i for i, l in enumerate(hlines)
          if "onResignSearch()" in l
          and not l.strip().startswith("//")]
# 改判（2026-12-09 Duo 竖栏批）：页眉双形态——竖栏 railBody 另有
# 头像（56 基准）/紧凑标题两辞焦点，普通形态头像 72 基准；辞焦
# 点名集 13→15，逐点点名口径不变（紧凑标题按文件序：竖栏在前）。
compact_seen = 0
for i in hcalls:
    fwd = "\n".join(hlines[max(0, i - 3):i + 6])
    if "HomeAvatarButton(size: railButtonSize" in fwd:
        found["rail avatar"] = i
    elif "HomeAvatarButton(size: 72 * duo.chromeScale" in fwd:
        found["header avatar"] = i
    elif "CompactTitle(text:" in fwd:
        compact_seen += 1
        found["rail compactTitle" if compact_seen == 1
              else "header compactTitle"] = i
    else:
        found[f"UNNAMED@H{i + 1}"] = i
a = find("private func makeRowEntry")
b = find("private func ", a + 1)
for i in seg_calls(a, b):
    above = "\n".join(lines[max(a, i - 6):i])
    if '"pin": { _ in' in above:
        found["makeRowEntry pin"] = i
    elif '"delete": { _ in' in above:
        found["makeRowEntry delete"] = i
    else:
        found[f"UNNAMED@{i + 1}"] = i
a, b = find("private func squareCard"), find("var newCardRow")  # 272批G改判：squareTextCard 随 HomeMemoCard 抽出至 memoRow 之后，squareCard 段尾认 newCardRow
for i in seg_calls(a, b):
    k = key_by_next(i, [("library.togglePin(memo)", "squareCard pin"),
                        ("library.softRemove(memo)", "squareCard delete"),
                        ("swipeLockToggle(memo)", "squareCard lock")])  # 锁定批三左滑锁定钮辞焦（2026-12-27 改判）
    found[k or f"UNNAMED@{i + 1}"] = i
a, b = find("func memoRow"), find("private func titleRow")
for i in seg_calls(a, b):
    if "onResignSearch: { resignSearch() }" in lines[i]:
        found["memoRow resign wiring"] = i
        continue
    k = key_by_next(i, [("library.softRemove(memo)", "memoRow delete"),
                        ("library.togglePin(memo)", "memoRow pin")])
    found[k or f"UNNAMED@{i + 1}"] = i
# MultiListRowTail 段（改判注见段头）：辞焦
# 字面为 onResignSearch()、后继动作行点名。
mlines = open(sys.argv[3], encoding="utf-8").read().splitlines()
def m_is_code(i):
    return not mlines[i].strip().startswith("//")
ma = next(i for i, l in enumerate(mlines)
          if "struct MultiListRowTail" in l)
mb = next(i for i in range(ma + 1, len(mlines))
          if mlines[i] == "}")
mcalls = [i for i in range(ma, mb)
          if "onResignSearch()" in mlines[i] and m_is_code(i)]
for i in mcalls:
    j = i + 1
    while j < mb and (not mlines[j].strip() or not m_is_code(j)):
        j += 1
    nxt = mlines[j] if j < mb else ""
    if "library.softRemove(memo)" in nxt:
        found["memoRow delete"] = i
    elif "library.togglePin(memo)" in nxt:
        found["memoRow pin"] = i
    elif "onLock()" in nxt:
        found["memoRow lock"] = i  # 锁定批三左滑锁定钮辞焦
    else:
        found[f"UNNAMED@M{i + 1}"] = i
REGISTERED = {
    "home.view tapAvatar", "createAndOpen", "openMemo",
    "header avatar", "header compactTitle",
    "rail avatar", "rail compactTitle",
    "header resign wiring",
    "makeRowEntry pin", "makeRowEntry delete",
    "squareCard pin", "squareCard delete",
    "squareCard lock", "memoRow lock",
    "memoRow delete", "memoRow pin",
    "memoRow resign wiring",
}
got = set(found)
if got != REGISTERED or len(calls) + len(hcalls) \
        + len(mcalls) != len(REGISTERED):
    print(f"F30-2 census: calls={len(calls)} "
          f"hcalls={len(hcalls)} "
          f"mcalls={len(mcalls)} "
          f"segmented={len(found)} "
          f"missing={sorted(REGISTERED - got)} "
          f"extra={sorted(got - REGISTERED)}")
    sys.exit(1)
sys.exit(0)
PYEOF
)
F30CODE=$?
[ -n "$F30CENSUS" ] && echo "$F30CENSUS" | sed 's/^/  /'
if census @e CAP30 "$CAP30" '.focused(searchFocus, equals: fieldID)' PF 'searchCloseSrc = "submit"' PF \
   'searchCloseSrc = "clear"' PF && [ "$F30CODE" = 0 ]; then
  ok "F30-2 回车/清除/辞焦路径点名集齐全（17 点恒等，含竖栏双形态两点+左滑锁定两点）"
else
  bad "F30-2 辞焦路径缺失"
fi
# F30-3 键盘同源：窄屏 List 与宽屏 ScrollView均交互式滚动收键盘（辞焦即胶囊回缩）；状态迁移 Diag
# 两行在位（展开一行、回缩带 src）。
# 硬编清理 A 路：认双形态文件集派生（窄屏 List/宽屏网格逐面在位）。
# 登记改判（2026-12-27）：MomentHomeGrid.swift 是网格卡面件、无滚动容器，
# 误登记入 eqf 集致 partA 恒归零假红；双形态滚动容器只在 Home（List）与
# HomeGridView（ScrollView）两件，登记集收回两件、总数恒等锁不变。
ha_scrollkb=$(partA eqf - '.scrollDismissesKeyboard(.interactively)' MomentHome.swift MomentHomeGridView.swift)
if census @e LV "$LV" '.scrollDismissesKeyboard(.interactively)' "=${ha_scrollkb}F" 'APP search capsule open' PF \
   'APP search capsule close src=' PF && [ "$ha_scrollkb" -gt 1 ]; then
  ok "F30-3 滚动收键盘双形态在位 + 迁移打点齐全"
else
  bad "F30-3 滚动收起或打点缺失"
fi
# F30-4 首卡顶距占位账：窄屏占位 132 + 行inset 3 = 首卡顶 135 = 头像底 79 + Web 间距 56；网格占位
# 135（无行 inset、同账）；页眉框 82 不动。
# 改判（2026-12-09 大屏铬面批）：页眉框高 max(82, 头像 72×chromeScale
# + 顶距令牌)，82 基准守恒、放大档框随头像长高防顶距被溢出吃掉。
if census @e LV "$LV" '.frame(height: 132)' PF 'duo.homeForm != .inline' PF '? 20 : 135' PF @f "$HHDR" 'max(82, 72 * duo.chromeScale' PF; then
  ok "F30-4 首卡顶距占位账（132/135、页眉框 max(82,72×scale+顶距)；页眉框改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-4 顶占位值漂移"
fi
# F30-5 分组头合成距：bottom 3（与首卡 top 3合成 Web 文字下 6）+ tracking 0.3 + upper-case；top 自
# AUD-A-08 改判形参化（旧字面top: 25 锁作废、沿革 fix_home_header_gap_
if census @e GH30 "$GH30" 'top: topInset, leading: 20' PF 'bottom: 3, trailing: 16' PF '.tracking(0.3)' PF \
   '.textCase(.uppercase)' PF 'top: 25' AF; then
  ok "F30-5 分组头合成距（top 动态形参 + bottom 3）+ 字距/大写在位"
else
  bad "F30-5 分组头度量漂移"
fi
# F30-6 网格组头：glass-label 色 + 左距 2 +负底距 −6（与网格 gap 14 合成距首卡 8）。
if census @e GRIDH30 "$GRIDH30" 'T.glassLabel' PF '.padding(.leading, 2)' PF '.padding(.bottom, -6)' PF; then
  ok "F30-6 网格组头色/左距/负底距在位"
else
  bad "F30-6 网格组头度量漂移"
fi
# F30-7 空状态度量双形态同值：纵距 56、说明lineSpacing 7 + maxWidth 280、动作钮横 22——窄屏 emptyRow
# 与网格 gridEmpty 各一份（LV 段内计数各 2，任一形态回退即红）。
# 硬编清理 A 路：四度量配对恒等（认纵距计数派生）+ 双形态面在位锚。
ha_empty=$(cntAVF '.padding(.vertical, 56)' "$LV")
if census @e LV "$LV" '.padding(.vertical, 56)' "=${ha_empty}F" '.lineSpacing(7)' "=${ha_empty}F" 'maxWidth: 280' "=${ha_empty}F" \
   '.padding(.horizontal, 22)' "=${ha_empty}F" 'var emptyRow' PF 'var gridEmpty' PF && [ "$ha_empty" -gt 1 ]; then
  ok "F30-7 空状态度量双形态同值（56/7/280/22）"
else
  bad "F30-7 空状态度量双形态分叉"
fi
# F30-8 标签 chip 体系：强调色令牌逐值在位；行卡 chip 高 18、方卡 chip 高 20/18；三处chip 均走
# glassLabelAccent。高承载改判（DT 韧性补批，impl_dt_home_resilience
# 硬编清理 A 路：认 chip 面集派生（标签 chip/+N chip/行卡 chip 逐面在位）。
ha_chip=$(printf '%s' "$LV" | partA eq - 'T.glassLabelAccent' 'Text(tag)' 'if tags.count > 2' 'HomeTitleRowMath.chipSpacing')
ha_chipmin=$(printf '%s' "$LV" | partA eq - '.frame(minHeight: small ? 18 : 20)' 'Text(tag)' 'if tags.count > 2')
if census @f "$TOKENS" 'dyn(0x005BBB, 0x72B7FF)' PF @e LV "$LV" 'T.glassLabelAccent' "=${ha_chip}F" \
   '.frame(minHeight: small ? 18 : 20)' "=${ha_chipmin}F" && [ "$ha_chip" -gt 1 ] && [ "$ha_chipmin" -gt 1 ]; then
  ok "F30-8 chip 令牌/三处色/最小高（18·20/18）在位"
else
  bad "F30-8 chip 体系漂移"
fi
# F30-9 材质档：紧凑胶囊 overlay 档；搜索触发钮+键盘胶囊走玻璃控件面
# glassControl pill（控件玻璃、与项目调性同面，2026-12-10 改判，旧 overlay 退役）。
# 头像恐龙构图原在本条的字面锁（size−8 底对齐）已改判——用户2026-11-28 参考图定案改比例常数构图，机
# 硬编清理 A 路：认搜索三面派生（inline 展开/触发钮/键盘胶囊逐面在位）。
ha_pill30=$(printf '%s' "$CAP30" | partA eq - '.glassControl(radius: Radius.pill)' 'private var searchCapsule' '触发钮恒在层级' 'struct HomeSearchKeyboardCapsule')
# 线N改判：标题胶囊认glassControl铬面档（浮层overlay档退役，2026-12-28真机）
if census @e CT30 "$CT30" '.glassControl(radius: Radius.panelS)' PF '.overlayCard' AF '.glassCard(radius: 20)' AF @e CAP30 \
   "$CAP30" '.glassControl(radius: Radius.pill)' "=${ha_pill30}F" '.overlayCard(radius: Radius.pill)' AF && [ "$ha_pill30" -gt 1 ]; then
  ok "F30-9 紧凑 overlay 档 + 搜索三面 glassControl pill（inline展开/触发/键盘胶囊）"
else
  bad "F30-9 材质档漂移"
fi
# F30-24 头像恐龙圆内构图（用户 2026-11-28参考图定案，fix_avatar_dino_position）：构图常数单点在位
# + 旧 size−8 字面零残留 +数值复算——描边外接框（viewBox 口径
if census @e AV30 "$AV30" 'DinoView(size: size * Self.dinoCanvasScale)' PF @f "$HOMEALL" '.clipShape(Circle())' PF 'DinoView(size: size - 8)' AF @f "$SRC" 'DinoView(size: size - 8)' AF \
   && python3 - "$HOMEALL" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding='utf-8').read()
def const(name):
    m = re.search(name + r': CGFloat = ([0-9.]+)', src)
    return float(m.group(1)) if m else None
cs = const('dinoCanvasScale')
ox = const('dinoOffsetX')
oy = const('dinoOffsetY')
if None in (cs, ox, oy):
    sys.exit(1)
k = cs / 512.0
w = 402 * k
left = ox + 79 * k
top = oy + 59 * k
bottom = top + 412 * k
ok = (abs(w - 0.698) <= 0.02 and abs(left - 0.191) <= 0.02
      and abs(top - 0.337) <= 0.02
      and 1.00 <= bottom <= 1.10)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "F30-24 恐龙圆内构图（宽 .698/左 .191/顶 .337/底越圆+圆裁切，±.02）"
else
  bad "F30-24 恐龙构图常数漂移或旧 size−8 残留"
fi
# F30-10 字段常驻机制（fix_search_tap_dead + 2026-12-10 键盘胶囊改判）：字段恒在
# HomeSearchKeyboardCapsule 层级、高由焦点派生（收起 0 / 展开 52×scale）而非分支插入；
# 贴键盘上方间距 1（bottom padding 焦点派生）、宽 maxWidth 560、挂点 safeAreaInset(.bottom)；
# 常驻层命中与焦点同源；置焦字面全仓恰一处（具名入口内，见 F30-11）——任何第二
if census @e CAP30 "$CAP30" 'struct HomeSearchKeyboardCapsule: View' PF 'if duo.searchUsesKeyboardCapsule' PF \
   '? duo.searchKbCapsuleH : 0' PF '.frame(maxWidth: 560)' PF \
   'kb.bottom = fact.overlap' PF 'geo.safeAreaInsets.bottom' PF \
   'UIScreen.main.bounds' =0F 'keyboardWillChangeFrameNotification' PF \
   '.allowsHitTesting((searchFocus.wrappedValue != nil))' PF @f "$HOMEALL" 'searchFocused = true' =1F \
   'safeAreaInset(edge: .bottom' =0F 'HomeSearchKeyboardCapsule(' PF; then
  ok "F30-10 字段常驻键盘胶囊（高派生/键盘帧贴键盘1/maxWidth560/overlay挂点/命中同源/置焦单点）"
else
  bad "F30-10 字段常驻机制漂移"
fi
# F30-11 点按具名入口：activateSearch 同一函数体内先记 tap 行再置焦（到达与置焦同点，桥侧三段定位：
# 无 tap=命中未达、有 tap 无 open=置焦未立）；触发层 Button 动作即此入口、按
ACT30=$(awk '/func activateSearch\(\) \{/{f=1} f{print} f&&/^    \}$/{exit}' "$HOMEALL")
if census @e ACT30 "$ACT30" 'APP search capsule tap' PF 'searchFocused = true' PF @e CAP30 "$CAP30" \
   'onActivateSearch()' PF '.buttonStyle(CardPressStyle())' PF \
   && python3 -c 'import sys; h=open(sys.argv[1]).read(); c=sys.argv[2]; ks=["APP search capsule tap","APP search capsule open"]; sys.exit(0 if all("log(.info" in h[max(0,h.index(k)-60):h.index(k)] for k in ks) and "log(.info" in c[max(0,c.index("verdict=ok")-60):c.index("verdict=ok")] else 1)' "$HOMEALL" "$CAP30"; then
  ok "F30-11 点按具名入口（tap 打点 + 置焦同闭包 + 真 Button 触发层；全链 info 常开防 trace 默认关吞决策行，fix_ios_home_search_focus_diag）"
else
  bad "F30-11 点按入口或打点缺失"
fi
# F30-12 字段层级结构锁（2026-12-11 分流改判）：TextField 恰一处居
# HomeSearchFieldRow 常驻体，inline 展开面与键盘胶囊两消费点共用；
# 键盘胶囊以形态（非焦点）为分支门，inline 时字段只在页眉一份——
# 防双字段同绑 FocusState 与常驻前提静默破。
TF30L=$(echo "$CAP30" | grep -nF 'TextField(' | head -1 | cut -d: -f1)
FR30L=$(echo "$CAP30" | grep -nF 'struct HomeSearchFieldRow' | head -1 | cut -d: -f1)
KB30L=$(echo "$CAP30" | grep -nF 'struct HomeSearchKeyboardCapsule' | head -1 | cut -d: -f1)
if [ -n "$TF30L" ] && [ -n "$FR30L" ] && [ -n "$KB30L" ] \
   && [ "$FR30L" -lt "$TF30L" ] && [ "$TF30L" -lt "$KB30L" ] \
   && [ "$(echo "$CAP30" | grep -cF 'HomeSearchFieldRow(')" = "2" ] \
   && [[ "$CAP30" == *"if duo.searchUsesKeyboardCapsule"* ]] \
   && [[ "$CAP30" != *"if searchFocused"* ]]; then
  ok "F30-12 字段居字段行单点（两面共用/形态门/无焦点分支插入）"
else
  bad "F30-12 字段层级漂移（疑双字段或落入焦点分支）"
fi
# F30-27 置焦验证门（fix_search_focus_occasional）：置焦单发无验证时系统吞请求即死点——
# arm 后 0.5s 验键盘 willShow 见证，未升起辞焦→再置焦重试一次，用户主动收起不重试，
# 辞焦路径 cancel 作废在途验证，字段重挂 onAppear 同路 arm。负对照：无验证门/无 cancel 即红。
if census @e CAP30 "$CAP30" 'final class SearchFocusGate' PF 'verdict=ok' PF \
   'verdict=retry' PF 'verdict=userDismiss' PF 'keyboardDidShowNotification' PF \
   'SearchFocusGate.shared.cancel()' PF 'SearchFocusGate.shared.arm' PF \
   @e ACT30 "$ACT30" 'SearchFocusGate.shared.arm' PF 'form=' PF; then
  ok "F30-27 置焦验证门（arm 验键盘/吞焦重试/主动收起不抢/辞焦 cancel/重挂 arm）"
else
  bad "F30-27 置焦验证门漂移（疑退回单发无验证）"
fi
# F30-28 久置脱钩收敛（审计 2026-12-15）：willHide 丢失致 keyboardVisible 陈旧恒真
# 误判 ok、FocusState 残留 true 触发钮不回来——didShow 见证+切后台清账+第一响应者
# 实查+failed 复原触发钮+键盘落下 kbhide 同步收敛，五件缺一即红（负对照：退回
# willShow 单源账或删 kbhide 路即红）。
if census @e CAP30 "$CAP30" 'didEnterBackgroundNotification' PF 'searchFieldHoldsFocus' PF \
   'verdict=failed-reset' PF 'keyboardSeen = false' PF \
   'searchKeyboardHideSync' PF 'keyboardWillHideNotification' PF \
   && census @f "$HOMEALL" 'resignSearch(src: "kbhide")' P; then
  ok "F30-28 久置脱钩收敛（didShow见证/后台清账/FR实查/failed复原/kbhide同步）"
else
  bad "F30-28 久置脱钩收敛漂移"
fi
# F30-29 搜索键盘自动收起根治（用户 2026-12-16 真机）：第一响应者探针旧形
# capture 挂 NSObject 子类+读 sender 双重恒假，verify 只剩 didShow 单源，冷升起
# 超 0.5s 误判吞焦、重试辞焦杀升起中键盘。锁：捕获挂 UIResponder 扩展认 self、
# verifying 在途账盖 attempt2 升起窗、旧窄标记零残留、保持景单次 activate。
# 负对照：探针退回 Probe 形/删 verifying/景连发 activate 即红。
if census @e CAP30 "$CAP30" 'momentCaptureFirstResponder' PF \
   'FirstResponderCapture.current = self' PF 'verifying = true' PF \
   '!SearchFocusGate.shared.verifying' PF \
   && census @f "$HHDR" 'class Probe' A 'retrying' A \
   @f MomentSimKbScenes.swift 'openSearchHoldScene' P; then
  ok "F30-29 自动收起根治（FR探针认self/verifying在途账/保持景）"
else
  bad "F30-29 自动收起根治漂移（探针恒假或在途账缺失）"
fi
# F30-30 横屏/Duo 搜索保持景（用户 2026-12-16 09:59 裁定横屏/Duo 也要
# 模拟器验证+验证图）：竖栏搜索钮真点按靶发布（无障碍帧中心，workflow
# idb HID tap，非 activateSearch 程序入口）、单次点按保持/输入/收起/再点
# 保持、胶囊贴键盘间距与竖栏位置量测、形态非 inline 才发靶。负对照：
# 删景/退回程序入口连发/删几何断言即红。
if census @f MomentSimKbScenes.swift 'openSearchHoldFormScene' P \
   'formtap' P 'gapToKb' P 'search-form rail' P \
   && census @f MomentSimScenes.swift 'search-hold-form' P; then
  ok "F30-30 横屏/Duo搜索保持景（真点按靶/保持输入再点/几何量测）"
else
  bad "F30-30 横屏/Duo搜索保持景漂移（景或真点按靶缺失）"
fi
# F30-31 竖屏搜索保持景（用户 2026-12-16 11:07「竖屏呢」补线）：inline
# 原地展开真点按（字段窗坐标靶，workflow idb HID tap，非 activateSearch
# 程序入口）、升起保持/展开宽 140 量测/输入/收起/再点保持、保持图边缘列
# 白带扫描记账。负对照：删景/退回程序入口/删宽量测或像素扫描即红。
if census @f MomentSimKbScenes.swift 'openSearchHoldPortraitScene' P \
   'porttap' P 'fieldW' P 'search-portrait form' P \
   && census @f MomentSimScenes.swift 'search-hold-portrait' P \
   && census @f ../../../../.github/workflows/ios-simulator.yml 'run_search_portrait' P 'kb_pixel_scan' P \
   && census @f ../../../../scripts/kb_pixel_scan.py 'whitesegs' P; then
  ok "F30-31 竖屏搜索保持景（真点按靶/保持宽140输入再点/白带扫描）"
else
  bad "F30-31 竖屏搜索保持景漂移（景或真点按靶/扫描缺失）"
fi
# F30-32 搜索保持景条件等待（2026-12-16 合流 audit run 49720666254
# 实证：冷键盘升起超固定拍 5.5s 误杀 search-raw hold2）：hold/raw
# 两景 kb 在位拍须 waitKb 有界轮询等升起，后续拍随链后移；负对照：
# 退回固定时刻 sample hold2 即红。
# 硬编清理 A 路：认双景上下文集派生（hold/raw 两景定义与等待拍逐拍在位）。
ha_waitdef=$(partA eq MomentSimKbScenes.swift 'func waitKb' 'func openSearchHoldScene()' 'func openSearchHoldRawScene()' '@end:func openSearchHoldFormScene()')
ha_waitcall=$(partA eq MomentSimKbScenes.swift 'waitKb(18)' 'sample("hold1", 2.5, expectOpen: false)' 'sample("closed", 1.0,' 'sample("hold1", 2.5) { self.searchFocused }' '系统吞焦恢复' 'syshide-sync' '@end:func openSearchHoldFormScene()')
if census @f MomentSimKbScenes.swift 'func waitKb' "=$ha_waitdef" 'waitKb(18)' "=$ha_waitcall" \
     'sample("hold2", 5.5)' A 'sample("hold2", 4.5' A && [ "$ha_waitdef" -gt 1 ] && [ "$ha_waitcall" -gt 1 ]; then
  ok "F30-32 搜索保持景条件等待（waitKb有界轮询/固定拍退役）"
else
  bad "F30-32 搜索保持景条件等待漂移（固定拍回潮或waitKb缺失）"
fi
# F30-33 搜索旋转往返景（用户 2026-12-16 22:24 真机新报：竖屏正常→
# 横屏正常→回竖屏点胶囊无反应）：真点按三段（竖/横/竖，workflow idb
# HID tap，非 activateSearch 程序入口）、每段提交收起、回竖屏段焦点
# 时间线探针（probeP2 判读置焦写被拒/后辞）、展开过渡帧账（framesP1/
# P2 逐帧 dt+宽+kbTop，只作诊断留痕）。帧时门 framesGate（over25/
# maxMs 硬编阈值锁 runner 帧抖动、非产品行为）已按保留评估退役
# （线 CC，WORKFLOW §4.6），行为判定只认 form/hold/closed 三族。
# 负对照：删景/退回程序入口/删探针或帧账/帧时门回潮即红。
# 景文件沿革：合流 1.3.7/188 SZ216 拆分，景自 MomentSimKbCornerScenes 迁 MomentSimSearchRotate，锁随迁、判据不变。
if census @f MomentSimSearchRotate.swift 'openSearchRotateScene' P \
   'rottap' P 'probeP2' P 'framesP2' P 'RotateFrameProbe' P \
   'framesDiag' P 'framesGate' A 'republishTarget' P \
   && census @f MomentSimScenes.swift 'search-rotate' P \
   && census @f ../../../../.github/workflows/ios-simulator.yml 'run_search_rotate' P; then
  ok "F30-33 搜索旋转往返景（真点按三段/焦点探针/帧账/hold2 新鲜坐标重发）"
else
  bad "F30-33 搜索旋转往返景漂移（景或探针/帧账缺失）"
fi
# CS1-景层根治锁（线 CS-①，2026-12-21）：五机制在位带负对照——
# ① backtap 导航经 openAdvanced 重发（init 预置独靠即红：重发式缺席）；
# ② gridswipe/listswipe 发布稳定容差式+漂移重发（逐值等值式清零）；
# ③ scroll-disc grid 相位落定门（帧+内容高稳定才发布）；
# ④ wrap-tap 完成驱动收口（固定 90 拍式清零）；
# ⑤ SUBPAGE 落定双截图像素门+TWOCOL 合成对照脚本在位。
if census @f MomentSimSubpageAudit.swift 'openDiag' P 'navSettings' P \
   && census @f MomentSimHomeGridSwipe.swift 'publishedFrame' P 'frameDrift' P \
   && census @f MomentSimHomeListSwipe.swift 'abs(f.midX - lf.midX) <= 1' P \
   && census @f MomentSimHomeGrid.swift 'aStable' P 'settleTick' P \
   && census @f MomentSimCaretJump.swift 'wrapExpectTotal' P '0..<90' A \
   && census @f ../../../../scripts/sim_ci_lib.sh 'shot_stable_scan' P \
   && census @f ../../../../scripts/shot_stable_scan.py 'SHOT-STABLE' P \
   && census @f ../../../../scripts/settings_twocol_scan_test.py 'TWOCOL-TEST' P; then
  ok "CS1 景层五机制（导航重发/发布容差+重发/相位落定门/完成驱动/像素落定门）"
else
  bad "CS1 景层机制锁缺件"
fi
# F30-34 旋转后点按根治+展开同拍（fix_search_rotate_tap）：置焦写经
# setSearchFocus 单点定向当前形态 case、新面字段 onAppear 认领 case、
# 形态切换清键盘通知账（resetKeyboardAccount）、展开动画时长认键盘
# 通知账（KeyboardAnimBox 同拍、写死 0.2s 零残留）。负对照：退回 Bool
# 单绑定/删认领/删清账/写死时长即红。
if census @f "$HHDR" 'func setSearchFocus' P 'resetKeyboardAccount' P \
   'KeyboardAnimBox' P 'kbAnim.animation' P 'keyboardAnimationDurationUserInfoKey' P \
   'fieldID: .inline' P 'fieldID: .capsule' P '.easeInOut(duration: 0.2)' A \
   && census @f MomentDuoRail.swift 'resetKeyboardAccount()' P; then
  ok "F30-34 旋转点按根治（case定向/认领/形态清账/动画同拍）"
else
  bad "F30-34 旋转点按机制漂移（定向/认领/清账/同拍缺失）"
fi
# F30-13 行 insets 单源锁（fix_home_card_spacing）：ListView 内每一行必须显式声明listRowInsets、
# 零默认依赖——未声明即静默继承系统默认 insets（纵向合计 32），间距vs 账面 40，0.9.56 用户实报）。旧
# [30] 断insets 声明计数恒等且基数 9。修饰器段，两面合计计数，恒等与基数 9
MSTAIL=$(awk '/^struct MultiListRowTail/,/^}$/' MomentHomeMultiSelect.swift)
# 硬编清理 A 路：行背景/声明配对恒等（认背景计数派生，行数=声明数）。
ha_row=$(( $(cntAVF '.listRowBackground(Color.clear)' "$LV") + $(cntAVF '.listRowBackground(Color.clear)' "$MSTAIL") ))
if census @+ "=${ha_row}F" '.listRowBackground(Color.clear)' @e LV "$LV" @e MSTAIL "$MSTAIL" @. @+ "=${ha_row}F" \
   '.listRowInsets(' @e LV "$LV" @e MSTAIL "$MSTAIL" @. && [ "$ha_row" -gt 1 ]; then
  ok "F30-13 全行显式 insets（行数 = 声明数 = 9，零默认依赖）"
else
  bad "F30-13 存在未声明 insets 的行（默认继承会放大间距）"
fi
# F30-14 合成间距关键值锚：图/文分隔行 = 帧高 6 + 显式零 insets（合成 3+6+3 = 12）。账面沿革：Web
# 原账 22 = .img-card margin 0（:last-child）+ .swipe-wrapper margin 6系用户 2026-11-27
# 真机观感裁定（fix_不许无声改数。空状态行显式零 insets（纵改按该属性取段，判据（高 6 + 零 insets）
SEP30=$(awk '/private var sublistDividerRow/,/^    }$/' "$HOMEALL")
EMP30=$(awk '/var emptyRow/,0' "$HOMEALL")
if census @e SEP30 "$SEP30" '.frame(height: 6)' PF '.listRowInsets(EdgeInsets())' PF @e EMP30 "$EMP30" \
   '.listRowInsets(EdgeInsets())' =1F; then
  ok "F30-14 图/文分隔 12 合成锚 + 空行零 insets"
else
  bad "F30-14 分隔行或空行 insets 漂移（合成间距失守）"
fi
# F30-25 最小行高归零锁（fix_home_spacer_minrow）：F30-14 的 12 合成账（3+6+3）在源码层成立、
# 真机却量得 58.47——List 的defaultMinListRowHeight（名义 44、随视图上即红。普查形态不入 [73]
# 棘轮存量（与 [74] BG74 同纪律）。负对照：摘除该fix_home_spacer_minrow.md）。
F30MR25OUT=$(python3 - "$HOMEALL" <<'PYEOF'
import glob, re, sys
src_path = sys.argv[1]
mod_re = re.compile(
    r"\.environment\(\\\.defaultMinListRowHeight,"
    r"\s*([^)]*)\)")
sites = []
for fn in sorted(glob.glob("*.swift")):
    text = open(fn, encoding="utf-8").read()
    for m in mod_re.finditer(text):
        sites.append((fn, m.group(1).strip()))
problems = []
if len(sites) != 1:
    problems.append(f"F30-25 sites={sites}")
elif sites[0][1] != "0":
    problems.append(
        f"F30-25 value={sites[0][1]!r} != 0")
src = open(src_path, encoding="utf-8").read()
# 段尾锚沿革：拆分 B11 后设置族迁出，
# ListView 段尾锚由 CompactTitle 改 @main。
lv = src[src.index("struct ListView: View {"):]
try:
    i_list = lv.index("List {")
    i_mod = lv.index(
        ".environment(\\.defaultMinListRowHeight, 0)")
    i_style = lv.index(".listStyle(.plain)")
    i_end = lv.index(
        ".scrollContentBackground(.hidden)", i_list)
    if not (i_list < i_mod < i_end
            and i_list < i_style < i_end):
        problems.append(
            "F30-25 modifier outside home List chain")
    line_list = lv[:i_list].count("\n") + 1
    line_mod = lv[:i_mod].count("\n") + 1
except ValueError:
    problems.append("F30-25 chain anchor missing")
    line_list = line_mod = -1
for p in problems:
    print(p)
print(f"F30-25 census: sites={sites} "
      f"lv_lines list={line_list} mod={line_mod}")
sys.exit(1 if problems else 0)
PYEOF
)
F30MR25CODE=$?
echo "$F30MR25OUT" | sed 's/^/  /'
if [ "$F30MR25CODE" = 0 ]; then
  ok "F30-25 最小行高归零（List 本体单点、值 0、全 app 恰一处）"
else
  bad "F30-25 最小行高归零缺失/漂移（见上 F30-25 行）"
fi
# F30-15 网格框序（审计 L-1；平滑公式改判：框宽改读 gridContainerCap
# 令牌单点）：gridHome 段内左内距/右内距必须先于 cap 框（封顶含内距、
# 框缘与页眉收轴同消费 cap 同轴）；框在内距前即内外反。2026-12-28
# 改判：左内距改认 LandscapeContentEdge 缘距式（回落 24），锚随机制。
GH30=$(awk '/var gridHome/,/private var gridColumns/' "$HOMEALL")
p30=$(echo "$GH30" | grep -n 'padding(.leading, LandscapeContentEdge' | head -1 | cut -d: -f1)
f30=$(echo "$GH30" | grep -n 'frame(maxWidth: duo.gridContainerCap)' | head -1 | cut -d: -f1)
if [ -n "$p30" ] && [ -n "$f30" ] && [ "$p30" -lt "$f30" ]; then
  ok "F30-15 网格框序内距先于框（cap 含内距）"
else
  bad "F30-15 网格框序反（内距在框外，≥1288 档偏 24/12）"
fi
# F30-16 在席边界辞焦（fix_home_regressions_0957，S1）：「搜索焦点不与编辑器会话共存」
# 的不变量锁在会话边界——EditorSeatRegistry的 seat/unseat 各恰一处发 onSeatChange、
if census @f "$TRANS" 'onSeatChange?(seated)' =1F 'publishSeatChange(true)' =1F 'publishSeatChange(false)' \
   =1F 'var onSeatChange' PF @e LV "$LV" 'EditorSeatRegistry.shared.onSeatChange = {' PF \
   'resignSearch(src: "seat")' =1F 'func resignSearch(src: String = "nav")' PF; then
  ok "F30-16 在席边界辞焦（钩子单点 + src=seat 同本体）"
else
  bad "F30-16 在席边界辞焦缺失（焦点可残存于编辑器之下）"
fi
# F30-17 距顶量测机制（fix_home_regressions_0957，S2/S3）：
# 旧基线捕获制零残留（基线字段/探针函数/命名坐标空间全删）；新制 = Home-ScrollProbe 直读
# contentOffset + adjusted-
HSP30=$(awk '/^struct HomeScrollProbe/,/^struct ListView/' "$HOMEALL")
# 硬编清理 A 路：认双写点分解派生（量测写/形态切换捕获写逐点在位；
# 2026-12-28 改判：切换归零退役、改 pendingRestore 捕获迁移，锚随机制）。
ha_navoff=$(( $(cntAVF 'nav.scroll.offset = d' "$LV") + $(cntAVF 'nav.scroll.pendingRestore =' "$LV") ))
if census @f "$SRC" 'nav\.firstRowMinY|var firstRowMinY' =0E 'probeAction' =0F 'momentList' =0F @e HSP30 \
   "$HSP30" 'adjustedContentInset' PF '\.contentOffset' PF 'APP home scrollprobe attach' PF @e LV "$LV" \
   'nav.scroll.offset = d' =1F 'nav.scroll.pendingRestore =' =1F 'nav.scroll.offset = 0' =0F @f "$HHDR" 'APP home compact' PF && [ "$ha_navoff" -gt 1 ]; then
  ok "F30-17 距顶直读量测（基线制零残留 + 写点 2 + Diag 两行；写点随独立对象改名、打点改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-17 距顶量测机制漂移（基线残留或探针/写点/打点缺失）"
fi
# SH-1 命中集写点全集（P3，定案 fix_search_hits_stale.md）：searchHits 赋值只许出自search 本体 4
# 条路径（空查询/lib 未开/成功/FFI 失败）与失效刷新 1 处；三同步锁 =
# 硬编清理 A 路：认写点上下文集派生（失效刷新/search 四路径逐路在位；
# query 三同步同路）。
ha_hits=$(partA eq "$LIBALL" 'searchHits = ' 'func refreshSearchHitsIfStale' 'if query.isEmpty {' 'guard let lib else {' 'do {' 'catch {')
ha_query=$(( ha_hits - $(cntAF 'searchHits = nil' "$LIBALL") - $(cntAF 'searchHits = newSet' "$LIBALL") ))
if census @f "$LIBALL" 'searchHits = ' "=${ha_hits}F" 'searchQuery = query' "=${ha_query}F" 'searchQuery = nil' =1F && [ "$ha_hits" -gt 1 ] && [ "$ha_query" -gt 1 ]; then
  ok "SH-1 命中集写点全集（search 4 + refresh 1、三同步 3+1）"
else
  bad "SH-1 命中集写点漂移（消费方补刷或三同步缺失）"
fi
# SH-2 失效触发单点：refreshSearchHitsIfStale全仓出现恰 2 行（定义 1 + touchMemos 内调用 1）——
# 触发收进版本漏斗本体，任何第二调用点（reload/persist 收口补刷）即红。
# 硬编清理 A 路：认触发/定义上下文集派生（touchMemos 调用/定义逐点在位）。
ha_refresh=$(partA eq "$LIBALL" 'refreshSearchHitsIfStale()' 'func touchMemos()' 'func refreshSearchHitsIfStale()')
if census @f "$LIBALL" 'refreshSearchHitsIfStale()' "=${ha_refresh}F" && [ "$ha_refresh" -gt 1 ]; then
  ok "SH-2 失效触发单点（touchMemos 内恰 1 调用）"
else
  bad "SH-2 失效触发点漂移（第二调用点或触发缺失）"
fi
# SH-3 搜索计算单点：computeSearchHits 出现恰 4 行（定义 1 + 调用 3：search /bridgeSearchIds /
# 失效刷新）——匹配逻辑全仓一份，旧桥内嵌复制体回潮即红。
# 硬编清理 A 路：认定义/调用上下文集派生（失效刷新/定义/search/桥逐点在位）。
# 改判（2026-12-27 锁定批三）：签名增
# includeSessionUnlocked 形参后定义/两调用多行
# 化，单行 query 字面只剩桥路——模式改认调用
# 名本体，四段逐段恰一口径不变。
ha_compute=$(partA eq "$LIBALL" 'computeSearchHits(' 'func refreshSearchHitsIfStale' 'func computeSearchHits' 'func search(_ q: String)' 'func bridgeSearchIds')
if census @f "$LIBALL" 'computeSearchHits(' "=${ha_compute}F" && [ "$ha_compute" -gt 1 ]; then
  ok "SH-3 搜索计算单点（定义 1 + 调用 3）"
else
  bad "SH-3 搜索计算分叉（定义/调用计数漂移）"
fi
# SH-4 刷新守卫三条件：命中集在位、查询串非空、命中集版本与现行 memosVersion 不等——三条同在 refresh
# 函数体内（取段核），缺一即失效语义破（未搜索误刷/陈旧不刷/塌态）。
RF30=$(awk '/func refreshSearchHitsIfStale\(\)/,/^    }/' "$LIBALL")
if census @e RF30 "$RF30" 'searchHits != nil' PF 'let query = searchQuery, !query.isEmpty' PF \
   'searchHitsVersion != memosVersion' PF; then
  ok "SH-4 刷新守卫三条件在位（hits/query/version）"
else
  bad "SH-4 刷新守卫缺失（失效语义破）"
fi
# F30-18 网格全跨结构锁（fix_home_grid_land-scape）：gridCellColumns 是 eager Grid 的API、LazyVGrid
# 静默忽略——首页网格段内该修饰必须零残留（死修饰回潮即红）；组标题必须位于组内 LazyVGrid
# **之前**（纵排组块
GHX30=$(awk '/var gridHome/,/private var gridColumns/' "$HOMEALL")
t30=$(echo "$GHX30" | grep -n 'Text(group.title)' | head -1 | cut -d: -f1)
g30=$(echo "$GHX30" | awk -v t="$t30" 'NR > t && /LazyVGrid\(/ { print NR; exit }')
s30=$(echo "$GHX30" | grep -n 'gridSublist(group: group,' | head -1 | cut -d: -f1)
if census @e GHX30 "$GHX30" '.gridCellColumns(' =0F && [ -n "$t30" ] && [ -n "$g30" ] && [ -n "$s30" ] \
   && [ "$t30" -lt "$g30" ] && [ "$g30" -lt "$s30" ]; then
  ok "F30-18 网格全跨结构（标题在网格外 + 死修饰零残留）"
else
  bad "F30-18 网格结构漂移（标题入网格或 gridCellColumns 回潮）"
fi
# F30-19 列数推导逐档锁（fix_home_grid_land-scape；2026-12-17 二列网格改判，
# 血统 feat/grid-2col；2026-12-18 判定源改读窗宽三档改判，血统
# fix/grid-landscape-3col；同日平滑公式改判，血统 fix/grid-smooth-950）：
# 列数公式单点 DuoChrome.gridCols（≥1600 五列；Duo 展开横/iPad 横屏形态
# 谓词 gridForcedFour 强制四列；通用 ≥1130 四列连续点、余三列；三列容器
# 封顶 gridContainerCap 856 卡宽上限 260），syncHomeSize 只消费派生；
# 宽屏谓词 = 宽≥600 或横屏且高 ≤560，与 base.css 网格媒体段同值；
# homeW 量测宽只供布局不作判定。负对照：950 旧阈值回潮、判定源回退
# 量测宽、公式散布消费方任一即红。
SHS30=$(awk '/func syncHomeSize/,/^    }/' "$HOMEALL")
if census @e SHS30 "$SHS30" 'DuoChrome.shared.winSize' PF 'DuoChrome.shared.gridCols' PF 'w.width >= 600' PF 'w.height <= 560' PF @f \
   MomentDuoRail.swift 'var gridCols' PF 'winSize.width >= 1600' PF 'winSize.width >= 1130' PF 'var gridForcedFour' PF 'var gridContainerCap' PF '856' PF @f \
   "$HOMEALL" 'count: nav.homeCols' =1F '950 ? 4' =0F @e LV "$LV" 'nav.homeCols = ' =1F; then
  ok "F30-19 列数推导单点（平滑公式 + 写点/消费点各 1）"
else
  bad "F30-19 列数推导分叉（公式漂移或第二写点/消费点）"
fi
# F30-19b 网格形态 Diag 锁（fix_duo_unfolded_grid3）：宽窄/列数真变记 HOME grid 行，
# Duo 展开 cols 判读面；列数逻辑本身由 F30-19 锁（三档公式、
# 手机横屏三列档 land= 分面在行、winW/geoW 双口径在行、无条数门槛）。
if census @e SHS30 "$SHS30" 'HOME grid wide=' PF 'cols=' PF 'land=' PF 'winW=' PF 'geoW=' PF 'cap=' PF 'f4=' PF; then
  ok "F30-19b 网格形态 Diag（wide/cols/w/h 判读行）"
else
  bad "F30-19b 网格 Diag 缺失（展开列数无判读面）"
fi
# F30-19c 竖栏几何令牌锁（2026-12-11 分流，2026-12-18 三形态
# 令牌单点改判）：homeCompact 谓词退役零残留；网格顶占位竖栏形
# 态 20/inline 135、右预留 railContentReserve 单点；页眉/编辑竖
# 栏几何只读 DuoChrome 令牌（railColumnWidth/railTopPad/
# railTrailingPad/railOffsetX），消费方零形态散算。负对照：
# homeCompact 复活、占位回 72、消费方回写 barTrailing 几何任一即红。
if census @f "$HOMEALL" 'homeCompact' =0F @f "$HHDR" 'homeCompact' =0F \
   @e LV "$LV" 'railContentReserve' PF '? 20 : 135' PF \
   @f "$HHDR" 'railColumnWidth' PF 'railTopPad' PF 'railTrailingPad' PF 'railOffsetX' PF 'barTrailing' =0F \
   @f MomentEditorHeader.swift 'railColumnWidth' PF 'railTopPad' PF 'railOffsetX' PF 'barTrailing' =0F; then
  ok "F30-19c 竖栏几何令牌单点（homeCompact 退役/占位20/右预留/三形态令牌）"
else
  bad "F30-19c 竖栏几何分叉或紧凑顶栏回潮"
fi
# F30-35 Duo 展开竖入栏锁（2026-12-18 用户裁定）：展开竖几何签名
# 认领单点 duoUnfoldedPortrait（竖屏宽 600–767、高 ≤1024、顶安
# 全区 ≥40、trailing <60），homeForm 消费认领入 duoRail；消费方
# 零 669/签名散布；DUO chrome Diag 带 duoP 分面。负对照：认领
# 谓词缺失、消费方散布宽带谓词、Diag 分面缺失任一即红。
if census @f MomentDuoRail.swift 'duoUnfoldedPortrait' PF 'winSize.width < 768' PF \
   'winSize.height <= 1024' PF 'insets.top >= 40' PF 'hasRail || duoUnfoldedPortrait' PF 'duoP=' PF \
   @f "$HHDR" 'duoUnfoldedPortrait' =0F '669' =0F \
   @f MomentEditorHeader.swift 'duoUnfoldedPortrait' =0F '669' =0F \
   @e LV "$LV" 'duoUnfoldedPortrait' =0F; then
  ok "F30-35 Duo 展开竖入栏（签名认领单点/消费方零散布/Diag duoP 分面）"
else
  bad "F30-35 Duo 展开竖判定漂移"
fi
# F30-36 竖栏中心线锁（2026-12-18 用户实报展开竖钮偏左）：
# 系统状态环心距右缘 48 为中心线单点令牌，三形态钮心同对
# 齐——系统竖栏 offset 认令牌、应用竖栏右距由中心线反推
# （中心线 − 列宽/2）、网格预留随右距反推（列宽+右距+14）；
# 旧双源静态量 landscapeRailTrailingPad/Reserve 退役零残
# 留；消费方（页眉/编辑竖栏）零中心线散布、只读 pad/offset
# 令牌；景坐标认令牌（sim 景零字面量中心）；CI 像素扫描
# rail_center_scan 锁环心-钮心 Δ≤1pt。负对照：右距回写死
# 常数、预留回认静态量、消费方散布中心线、扫描步缺失任一
# 即红。改判（线 CS-①，2026-12-21）：search-rotate 景 x 坐标
# 改认中心线令牌 railCenterFromTrailing（旧 railTrailingPad
# 推导双扣 safe.right 致 x 落空，50802782491 实证），census
# 随机制改认中心线令牌在位，旧静态量负对照不变。
if census @f MomentDuoRail.swift 'railCenterFromTrailing: CGFloat = 48' PF \
   '- railColumnWidth / 2' PF 'railColumnWidth + railTrailingPad + 14' PF \
   'barTrailing / 2 - Self.railCenterFromTrailing' PF 'railC=' PF \
   'landscapeRailTrailingPad' =0F 'landscapeRailReserve' =0F \
   @f "$HHDR" 'railCenterFromTrailing' =0F \
   @f MomentEditorHeader.swift 'railCenterFromTrailing' =0F \
   @f MomentSimKbScenes.swift 'railCenterFromTrailing' PF 'landscapeRailTrailingPad' =0F \
   @f MomentSimSearchRotate.swift 'railCenterFromTrailing' PF 'landscapeRailTrailingPad' =0F \
   @f MomentSimHomeGrid.swift 'landscapeRailReserve' =0F 'landscapeRailTrailingPad' =0F \
   @f ../../../../.github/workflows/ios-simulator.yml 'rail_center_scan' P; then
  ok "F30-36 竖栏中心线单点（环心48/右距预留反推/旧静态量退役/像素扫描在位）"
else
  bad "F30-36 竖栏中心线漂移或旧右距回潮"
fi
# F30-37 子页页头入栏锁（线 AD，用户 2026-12-18 横屏全页面统一）：
# 竖栏形态子页页头钮入右栏列（返回上/右槽下/钮距 railSpacing），
# 列几何同消费竖栏令牌、形态派生单点 SubpageLayout.headerAlign；
# inline 形态钮贴内容列缘逐值不变；消费方零中心线/形态散布；
# SUBPAGE 决策行带 align/railC 分面；CI 子页像素扫描在位。负
# 对照：子页自定横距、钮列回贴列缘、派生散布任一即红。
if census @f MomentSubpageLayout.swift 'headerAlign' PF 'homeForm == .inline' PF 'align=' PF 'railC=' PF 'src=\(src)' PF 'src: String = "subpage"' PF \
   @f MomentSettings.swift 'headerAlign == .rail' PF 'railColumnWidth' PF 'railTopPad' PF 'railTrailingPad' PF 'railOffsetX' PF 'railSpacing' PF 'railCenterFromTrailing' =0F 'homeForm' =0F \
   @f MomentRecycleBin.swift 'railCenterFromTrailing' =0F 'headerAlign' =0F \
   @f ../../../../.github/workflows/ios-simulator.yml 'subpage --expect' P 'SUBPAGE-CENTER NEG' P; then
  ok "F30-37 子页页头入栏（派生单点/栏列令牌同消费/像素扫描在位）"
else
  bad "F30-37 子页页头对齐漂移"
fi
# F30-38 双列内容宽谓词（线 AH 改判，用户裁定
# B）：双列判定单点认内容可用宽 ≥2×202+槽距
# （202=联系行上下叠后邮箱内在宽 159.7+卡垫
# 上限 41.6，旧 290 横排下限退役），设置/回
# 收/卡片三消费同谓词；联系行形态令牌
# settingsContactStacked 与双列同决策，决策
# 行带 stack= 与 SETTINGS contact 行；内容框
# 消费竖栏尾距补差；双列+上下叠扫描入 CI
# （展开竖双列上下叠+折叠/手机竖屏单列负对
# 照）。负对照口径：谓词改回档位判定
# （self==.large）、补差消费删去、或联系行改
# 回横排，本锁红。
if census @f MomentSubpageLayout.swift 'minColumnWidth: CGFloat = 202' PF 'func twoColumn(' PF 'twoColumn(.wide, gutter: Self.groupGutter)' PF 'twoColumn(.terminal, gutter: Self.groupGutter)' PF 'static let groupGutter' PF 'static let cardGutter' PF 'gutter: 28' =0F 'gutter: 20' =0F 'railTrailingExtra' PF 'twoCol=' PF 'stack=' PF 'usable=' PF ' col=' PF 'settingsContactStacked' PF \
   'backupTwoColumn' PF 'diagTwoColumn' PF 'bridgeTwoColumn' PF \
   @f MomentSettingsAdvanced.swift 'SETTINGS contact form=' PF 'settingsContactStacked' P \
   @f ../../../../.github/workflows/ios-simulator.yml 'settings_twocol_scan.py' P 'contact_stack_scan.py' P; then
  ok "F30-38 双列内容宽谓词单点（202 下限+联系行上下叠令牌+三消费同源+尾距补差+双列/上下叠扫描入 CI）"
else
  bad "F30-38 双列内容宽谓词缺（minColumnWidth/twoColumn/补差/扫描步缺一）"
fi
# F30-26 搜索形态分流锁（2026-12-11 用户真机终判）：形态判定单点
# DuoChrome.homeForm（Duo 竖栏 > 手机横屏高≤560 > inline），消费方
# 只读 homeForm/searchUsesKeyboardCapsule；inline 字段宽焦点派生
# 140 向左展开、键盘胶囊形态门；Diag 记 form/searchMode 决策。
# 负对照：消费方散布高≤560 谓词、键盘胶囊去形态门、inline 宽改
# 常量任一即红。
if census @f MomentDuoRail.swift 'enum HomeForm' PF 'case inline, phoneLandscapeRail, duoRail' PF \
   'winSize.height <= 560' =1F 'HOME form=' PF 'searchMode=' PF \
   @f "$HHDR" 'height <= 560' =0F 'duo.homeForm != .inline' PF \
   '? duo.searchFieldExpandedW : 0' PF 'if duo.searchUsesKeyboardCapsule' PF \
   @f "$HOMEALL" 'height <= 560' =1F; then
  ok "F30-26 形态分流单点（判定/双模式/Diag 决策/消费方零散布谓词）"
else
  bad "F30-26 形态分流漂移"
fi
# F30-20 紧凑进度纯函数单源（fix_home_header_vanish）：compactP 只许经 HomeHeaderMath
# 纯函数派生（硬不变量：距顶量 ≤0 恒 0、≥30 恒1，逐档期望表在其定义注释）；LV 内旧内联公
if census @e LV "$LV" 'HomeHeaderMath.compactP(' PF 'min(max(nav.scrollOffset / 30, 0), 1)' =0F @f \
   "$HOMEALL" 'static func compactP(forOffset' =1F; then
  ok "F30-20 compactP 纯函数单源（内联公式零残留）"
else
  bad "F30-20 compactP 派生分叉（纯函数缺失或内联公式回潮）"
fi
# F30-21 探针出口消毒机制（fix_home_header_vanish）：原始读数只许经 ScrollOffsetSani-tizer 单点发布—
# —命中门带常量 30、两读确认候选、未落定门（bounds 判定）、毛刺废弃
HSPX30=$(awk '/^struct HomeScrollProbe/,/^struct ListView/' "$HOMEALL")
if census @e HSPX30 "$HSPX30" 'ScrollOffsetSanitizer' PF 'hitGateBand: CGFloat = 30' PF \
   'private var candidate' PF 'sv.bounds.width > 0' PF 'APP home scrollprobe spike discarded' PF \
   'sanitizer.feed(' =1F 'onScroll?(' =1F; then
  ok "F30-21 探针出口消毒（带 30/候选/落定门/毛刺行/feed 单点）"
else
  bad "F30-21 出口消毒缺失或被绕（第二发布路）"
fi
# F30-22 静止带边沿 Diag（fix_home_header_vanish）：compactP 离/入 0 的边沿行在位（带 offset 源值）—
# —15–29 命中带的迁移判读面，缺失则「偶尔不见」再犯时无从分型。
if census @f "$HHDR" 'APP home compactband' PF 'onChange(of: compactP == 0)' PF; then
  ok "F30-22 静止带边沿 Diag 在位（compactband + offset 源值；改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-22 静止带边沿 Diag 缺失（命中带迁移无留痕）"
fi
# F30-23 探针目标选取硬化（fix_home_header_vanish）：findScroll 按面积最大选取（承载面恒全屏、
# 嵌套小滚动面不得夺目标），旧先序首胜实现零残留。
if census @e HSPX30 "$HSPX30" 'bestArea' PF 'if let hit = findScroll(sub)' AF; then
  ok "F30-23 探针目标面积最大选取（先序首胜零残留）"
else
  bad "F30-23 探针目标选取漂移（先序首胜回潮）"
fi

echo "[31] 圆角令牌单源收口（定案 impl_radius_consolidation.md / plan_dynamic_radius.md）"
# R31-1 令牌完备：新令牌四枚在表；三文件（主/桥设置/救援）内修饰器半径数字字面零残留——任何一处新写
# radius: <数字> 即红。沿革：拆分 B7 后令牌四枚定义随 Radius 迁
if census @f "$TOKENS" 'static let panel: CGFloat = 28' P 'static let panelHero: CGFloat = 30' P \
   'static let panelS: CGFloat = 20' P 'static let controlS: CGFloat = 14' P @a 4 "$SRC" "$RESCUE" "$BSET" \
   "$TOKENS" '(glassCard|glassControl|overlayCard|contentCard)\(radius: [0-9]' AE; then
  ok "R31-1 令牌四枚在表 + 四文件修饰器数字半径零残留"
else
  bad "R31-1 令牌缺失或修饰器数字半径回潮"
fi
# R31-2 手搓面对清零：28/30/999/20 的 Rounded-Rectangle 字面（含跨行形）全清；背景色底表改走
# overlayCard(panel)——panel 档 overlayCard 恰 4 处（首页吐司/备份吐司/背景底表/备份确认底表，
# fix_backup_dialog_glass 确认底表面内容档改浮层档 3→4 改判）。
# 硬编清理 A 路：认浮层面对集派生（背景底表/首页吐司/备份吐司/确认底表逐面在位）。
ha_overlay=$(( $(partA eqf - 'overlayCard(radius: Radius.panel)' MomentEditorViewPanels.swift MomentHomeListRows.swift) + $(partA eq MomentSettingsBackup.swift 'overlayCard(radius: Radius.panel)' 'if ui.confirmImport {') ))
if census @a 4 "$SRC" "$SETALL" "$EVIEWALL" "$HOMEALL" 'cornerRadius: (28|30|999|20)([^0-9]|$)' AE @+ "=${ha_overlay}F" \
   'overlayCard(radius: Radius.panel)' @f "$SRC" @f "$SETALL" @f "$EVIEWALL" @f "$HOMEALL" @. && [ "$ha_overlay" -gt 1 ]; then
  ok "R31-2 手搓 28 对清零 + 底表走 overlayCard(panel)"
else
  bad "R31-2 手搓圆角字面对回潮或底表未走修饰器"
fi
# R31-3 glassControl 只许令牌：pill 总锚 17（线 AI：日志视窗页自持返回钮 glassControl 随页头入 ChromeView 单点退役，18→17；2026-12-11 inline 展开面 glassControl pill +1，17→18；2026-12-10 搜索键盘胶囊 +1，16→17；2026-12-09 Duo 竖栏首页搜索钮 pill +1，15→16；此前收口 12 + 既有 2；fix_glass_blur_census+2：slash
# 最近丸与备份类型徽章两枚手写 tint填充收编入 glassControl 单点；feat_diag_
# SA78-2 合计式，不增棘轮存量）。再沿革：
# 硬编清理 A 路：认折叠钮面集派生（2026-12-22 网格不折叠改判：方卡展开/收起钮
# 退役，只余列表提示展开/提示收起逐钮在位）。
ha_ctrls=$(partA eq MomentHomeGrid.swift 'glassControl(radius: Radius.controlS)' 'if let hint = expandHint {' 'if let collapse = collapseHint {')
if census @f "$HOMEALL" 'glassControl(radius: Radius.controlS)' "=${ha_ctrls}F" && [ "$ha_ctrls" -gt 1 ] \
   && [ "$(( $(grep -cF 'glassControl(radius: Radius.pill' "$SRC") + $(grep -cF 'glassControl(radius: Radius.pill' "$BVIEWSALL") + $(grep -cF 'glassControl(radius: Radius.pill' "$DIAGVIEW") + $(grep -cF 'glassControl(radius: Radius.pill' "$SETALL") + $(grep -cF 'glassControl(radius: Radius.pill' "$EVIEWALL") + $(grep -cF 'glassControl(radius: Radius.pill' "$HOMEALL") + $(grep -cF 'glassControl(radius: Radius.pill' "$HHDR") + $(grep -cF 'glassControl(radius: Radius.pill' "$RBV") ))" = 18 ]; then
  ok "R31-3 glassControl 令牌计数锚（pill 18：272批回收瘦条开关 pill +1 / controlS 列表钮面集）"
else
  bad "R31-3 glassControl 令牌计数漂移"
fi
# R31-4 overlayCard 不重述默认值 cardS：overlayCard(radius: 22) 三文件零残留。
if census @a 3 "$SRC" "$RESCUE" "$BSET" 'overlayCard(radius: 22)' AF; then
  ok "R31-4 overlayCard 默认值重述清零"
else
  bad "R31-4 overlayCard(radius: 22) 回潮"
fi
# R31-5 CornerRect 入参合法集：逐角入参只许 Radius.* / 0 / 条件式（裸数字直入即红，承
# [23] 内角规矩）。沿革：2026-11-28 fix_imgtextcard_fill_corners 图文卡
# 硬编清理 A 路：认裁角面集派生（图文卡三面/链接卡双面/网格/画廊角逐面在位）。
# 改判血统（2026-12-30 cardLayout 汇合）：链接卡封面子面抽 coverView 单点，面锚由
# readyCard 改 coverView（封面条件顶角认 cardRadius 派生、骨架顶角认 cardL）；
# 面集与入参合法集不变，新增/重复落点仍破恒等红。
ha_corner=$(( $(partA eq MomentAttachmentBlocks.swift 'CornerRect(' 'else if block.fileId != nil' '} else {' 'private var textLabel') + $(partA eq MomentCardBlockView.swift 'CornerRect(' 'private func coverView' 'private var skeleton') + $(partA eqf - 'CornerRect(' MomentHomeGrid.swift MomentBlockViews.swift) ))
if census @f "$SRC" '(tl|tr|bl|br): [0-9]' AE @f "$BVIEWSALL" '(tl|tr|bl|br): [0-9]' AE @f "$HOMEALL" \
   '(tl|tr|bl|br): [0-9]' AE @+ "=$ha_corner" 'CornerRect(' @f "$SRC" @f "$BVIEWSALL" @f "$HOMEALL" @. && [ "$ha_corner" -gt 1 ]; then
  ok "R31-5 CornerRect 面集入参合法集（令牌/0/条件派生）"
else
  bad "R31-5 CornerRect 计数或入参漂移"
fi
# R31-6 反 SPI 守卫：displayCornerRadius 全源零出现（私有 API 永久排除）；utsname 恒为Diag
# 机型串一处（计数锚，防机型表偷渡）。（锚点沿革：拆分 B4 后该处随 DiagView 迁
if census @f './*.swift' 'displayCornerRadius' A @f "$DIAGVIEW" 'utsname()' =1; then
  ok "R31-6 反 SPI 守卫 + utsname 单点锚"
else
  bad "R31-6 SPI 偷渡或 utsname 增殖"
fi
# R31-7 容器同心新 API 零引入（引入须显式改本断言 = 显式评审，plan §1.3 裁定）。
if census @f './*.swift' 'ConcentricRectangle' A 'UICornerConfiguration' A; then
  ok "R31-7 ConcentricRectangle/UICornerConfiguration 零引入"
else
  bad "R31-7 未经评审引入容器同心新 API"
fi
# R31-8 隐式形状计数锚：Capsule()/Circle()与盘点值对账，增减须改锚即须过目。
# 改判（impl_dt_layout_resilience）：错误徽章钮底由 RoundedRectangle(18) 改
# Capsule（定尺寸增棘轮存量）。再改判（2026-12-08 FailToast 整替徽章）：徽章钮 Capsule 随浮点
# 退役（toast 为 overlayCard 全宽条、无 Capsule），Capsule 9→8；Circle 9 不变。
# 改判（2026-12-09 行内原子批）：原子子编辑面板 Capsule ×4（变体
# chip/取消钮底/取消描边/保存钮底），Capsule 8→12；Circle 9 不变。
# 改判（fix_backup_dialog_glass 2026-12-14）：弹窗钮底/描边 Capsule 字面随
# dialogButtonGlass 单点退役（原子面板/斜杠链接等 7 处），Capsule 12→5。
# 改判（线 AJ 2026-12-19）：网格左滑圆钮 Circle().fill 钮面+contentShape(Circle())
# ×2，Circle 10→12。
# 硬编清理 A 路：认形状面集派生（Capsule 各面逐面在位、Circle 各面逐面在位）。
# 改判血统（2026-12-30 cardLayout 汇合）：链接卡新增来源徽章 Capsule 底（badge 形态
# 黑底胶囊，样式预览同式），与既有重试钮 Capsule 底同文件双面；面集改认卡内双段
# （coverView 徽章段/retryButton 段各恰一）+ 其余四文件逐面，增殖仍破恒等红。
# 改判血统（2026-12-31 v2 几何单点）：来源胶囊 Capsule 底+描边随共用组件迁
# MomentCardLayout（族外文件，普查面增列该文件），派生认 Layout 全文件计数 +
# 正文重试钮 + 其余四文件逐面；旧段派生因徽章段双 Capsule 恒归零一并退役。
ha_capsule=$(( $(cntAF 'Capsule()' MomentCardLayout.swift) + $(cntAF 'Capsule()' MomentCardBlockView.swift) + $(partA eqf - 'Capsule()' MomentAttachmentBlocks.swift MomentEditorMenus.swift MomentHomeGrid.swift MomentHomeGridEmpty.swift) ))
# 改判血统（2026-12-31 v2）：胶囊圆点+来源行圆点随共用组件迁 MomentCardLayout，
# 派生认 Layout 全文件计数 + 正文 errCard 圆点，其余面集不变。
# 改判血统（2026-12-31 noteCardLayout 汇合）：置顶圆点按 pinPosition
# 四位（corner/leading/trailing×图文行卡）入 HomeGrid 六面、头像圆裁
# 三面、预览 pinDot 入 Layout；派生认 HomeGrid/Avatar 全文件计数
# （同 Layout 口径），增殖仍破恒等红。Circle 12→18。
ha_circle=$(( $(cntAF 'Circle()' MomentCardLayout.swift) + $(cntAF 'Circle()' MomentCardBlockView.swift) + $(partA eqf - 'Circle()' MomentSettingsBackup.swift) + $(cntAE '^[[:space:]]*Circle\(\)$' MomentEditorViewPanels.swift) + $(cntAF 'Circle().strokeBorder' MomentEditorViewPanels.swift) + $(cntAF 'Circle()' MomentHomeAvatar.swift) + $(cntAF 'Circle()' MomentHomeGrid.swift) + $(cntAF 'Circle().fill(color)' MomentHomeGridSwipe.swift) + $(cntAF 'contentShape(Circle())' MomentHomeGridSwipe.swift) ))
if census @+ "=$ha_capsule" 'Capsule()' @f "$SRC" @f "$BVIEWSALL" @f "$DIAG" @f "$EVIEWALL" @f "$HOMEALL" @f MomentCardLayout.swift @. @+ "=$ha_circle" \
   'Circle()' @f "$SRC" @f "$BVIEWSALL" @f "$SETALL" @f "$EVIEWALL" @f "$HOMEALL" @f MomentCardLayout.swift @. && [ "$ha_capsule" -gt 1 ] && [ "$ha_circle" -gt 1 ]; then
  ok "R31-8 Capsule/Circle 面集计数锚（来源徽章+重试钮双面、弹窗钮玻璃单点退役字面+网格左滑圆钮）"
else
  bad "R31-8 隐式形状计数漂移"
fi
# R31-9 微装饰字面集封闭（0.9.52 定案保留；任务39 引用左条退役 1.5×2→0；2026-12-09 原子子编辑面板文本框底/描边 cornerRadius:10 ×2，10 档 3→5；2026-12-14 线E 链接 URL 位同式底/描边 ×2，10 档 5→7）：4×1 / 6×4 / 10×7 / 14×1 / 18×0，
# 改判（2026-12-08 FailToast 整替徽章）：面板清除钮 contentShape RoundedRectangle(cornerRadius: 6)
# 随面板退役，cornerRadius: 6 计 5→4。
# 任一增减即红（防无声增殖）。改判（impl_dt_layout_resilience）：18 的唯一（照 SA78-2 合计式，
# 不增棘轮存量）。再沿
# 硬编清理 A 路：认微装饰面集派生（骨架三条/斜杠行、链接框与正文框底描边对/链接表单对/内容面逐面在位）。
ha_cr6=$(( $(partA eq MomentCardBlockView.swift 'cornerRadius: 6' 'GeometryReader { geo in' 'geo.size.width * 0.75' 'geo.size.width * 0.50' '@end:geo.size.width * 0.35') + $(partA eqf - 'cornerRadius: 6' MomentEditorMenus.swift) ))
ha_cr10=$(( $(partA ge MomentEditorViewPanels.swift 'cornerRadius: 10' 'if editor.atomEdit?.type == "link" {' 'TextEditor(text: Binding(') * 2 + $(partA ge MomentEditorMenus.swift 'cornerRadius: 10' 'private func linkFormPanel') * 2 + $(partA eqf - 'cornerRadius: 10' MomentEditorViewContent.swift) ))
if census @+ =0F 'cornerRadius: 1.5' @f "$SRC" @f "$MDVIEWSALL" @f "$EVIEWALL" @. @+ "=${ha_cr6}F" 'cornerRadius: 6' \
   @f "$SRC" @f "$BVIEWSALL" @f "$DIAG" @f "$EVIEWALL" @. @+ "=${ha_cr10}F" 'cornerRadius: 10' @f "$SRC" @f "$EVIEWALL" \
   @. @+ =0F 'cornerRadius: 18' @f "$SRC" @f "$EVIEWALL" @. \
   && census @f "$EVIEWALL" 'cornerRadius: 4)' =1F 'cornerRadius: 14' =1F && [ "$ha_cr6" -gt 1 ] && [ "$ha_cr10" -gt 1 ]; then
  ok "R31-9 微装饰字面集计数锚（1.5=0/4/6/10/14/18=0）"
else
  bad "R31-9 微装饰字面集漂移"
fi

echo "[32] 编辑器健壮性 E4（定案 impl_editor_robust_e4.md / 审计 F-17/F-18/F-19）"
# E4-1 切后台 flush：App 级 scenePhase 的 .background支内，经在席注册表 saveNow 冲刷 + 打点，且
# flush记账行须在哨兵 launchSuspend 之前（序锚：先冲刷后清哨兵，防回收窗口内序反转）。
SEG32=$(awk '/onChange\(of: scenePhase\)/{f=1} f{print} f&&/launchResume/{exit}' "$SRC")
if census @f "$SRC" 'EDIT flush src=background' P 'EditorSeatRegistry.shared' P \
   && [ "$(printf '%s' "$SEG32" | grep -n 'EDIT flush' | head -1 | cut -d: -f1)" -lt "$(printf '%s' "$SEG32" | grep -n 'launchSuspend' | head -1 | cut -d: -f1)" ]; then
  ok "E4-1 切后台 flush 在位（注册表 saveNow + 打点 + 序在 launchSuspend 前）"
else
  bad "E4-1 切后台 flush 缺失或序反转"
fi
# E4-2 空文档打开守卫 + 空段节点单点：工厂定义恰
# 一处、调用恰三处（打开守卫/原子尾随/删块兜底）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 硬编清理 A 路：认补段上下文集派生（打开守卫/原子尾随/删块兜底逐路在位）。
ha_emptypara=$(( $(partA eq MomentEditorModel.swift 'Self.emptyParagraphNode()' '空文档打开守卫' '原子块收尾时物化尾随空段') + $(partA eq MomentEditorModelBlocks.swift 'Self.emptyParagraphNode()' 'func deleteBlock') + $(partA eq MomentEditorModelMd.swift 'Self.emptyParagraphNode()' 'func focusNewParagraph') )) # 线N改判：空栏落焦路入派生
if census @f "$EMODELALL" 'EDIT empty doc seeded' P 'static func emptyParagraphNode' =1 \
   'Self.emptyParagraphNode()' "=$ha_emptypara" && [ "$ha_emptypara" -gt 1 ]; then
  ok "E4-2 空 doc 打开守卫 + emptyParagraphNode 单点（定义 1 / 调用认四路派生）"
else
  bad "E4-2 空 doc 守卫或空段单点漂移"
fi
# E4-3 未知块降级呈现：开发文案「后续轮支持」全仓零残留 + logOnce 打点键 + 普查 unknown 字段在位。
# 沿革：拆分 B13 后未知块降级面随 BlockRow迁 MomentEditorView.swift，两腿改指
if census @f './*.swift' '后续轮支持' A @f "$EVIEWALL" 'EDIT unknown block' P 'unknown-block:' P; then
  ok "E4-3 未知块降级呈现（开发文案零残留 + logOnce 打点）"
else
  bad "E4-3 未知块呈现回潮或打点缺失"
fi
# E4-4 长文档量测普查：init 末普查行 + init 计时基点在位（护栏专项的量测面，删即红）。改指沿革：
# 拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if census @f "$EMODELALL" 'EDIT open census' P 'let initT0 = CFAbsoluteTimeGetCurrent()' P 'listItems=' P; then
  ok "E4-4 打开普查量测点在位（census + init 计时）"
else
  bad "E4-4 普查量测点缺失"
fi

echo "[33] 媒体增强（Gallery 删/排序 + 视频插入，定案 impl_media_enhance.md / 审计 F-14/F-15）"
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWSALL")
# M33-1 删项：模型单点 applyGalleryRemove（摘引用+ 压栈 + 落盘 + Diag）在位，且 gallery
# 段内角标真接线（xmark 角标点按直调 remove）。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁
# MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。图标批沿革：角标符号改引单源
# Icons.xmarkCircleFill，值腿改钉 $ICONS 定义行，锁值不变。
if census @f "$EMODELALL" 'func applyGalleryRemove' P 'EDIT gallery remove' P @e GB "$GB" \
   'Icons.xmarkCircleFill' P 'applyGalleryRemove' P @f "$ICONS" \
   'static let xmarkCircleFill = "xmark.circle.fill"' P; then
  ok "M33-1 gallery 删项（模型单点 + 编辑态角标接线）"
else
  bad "M33-1 gallery 删项缺失或角标未接线"
fi
# M33-2 排序：实时换位单点 + drop 委托 + 拖起接线三件齐备（DragPressEngine 不掺瓦级，独立轻量路）。
# （取段沿革：拆分 B9 后 GB 与 GalleryTile-DropDelegate 随块视图余族迁 MomentBlock-
if census @f "$EMODELALL" 'func applyGalleryMove' P 'galleryDragTileIndex' P @f "$BVIEWSALL" \
   'struct GalleryTileDropDelegate' P @e GB "$GB" 'onDrag' P; then
  ok "M33-2 gallery 排序（applyGalleryMove + DropDelegate + onDrag）"
else
  bad "M33-2 gallery 排序链不完整"
fi
# M33-3 卡编辑态行拾起退场：dragAllowed 含卡编辑排除（瓦拖拽与块拾起同触点竞抢的源头收口）。沿革：
# 2026-11-28 fix_card_edit_chrome_lifecycle——排除判据收成状态机谓词 isCardEditing（与旧
if census @f "$EVIEWALL" 'func pickupAllowed' P '!block.isTextFamily' P '!isCardEditing(block.id)' P; then
  ok "M33-3 卡编辑态行不拾起（dragAllowed 排除在位）"
else
  bad "M33-3 卡编辑态仍武装拾起（瓦拖拽将与拾起竞抢）"
fi
# M33-4 视频成块：addVideoBlock 定义 1 + 调用 2（选片路 onPickVideo / 附件路 movie 分流），
# 且分流判据为 UTType .movie conformance。沿革：拆分 B13 后两调用点与分流判据随编数改判两文件合计恒
# 3、判据腿改指 $EVIEW
# 硬编清理 A 路：认定义/调用文件集派生（模型定义面/视频视图调用面逐面在位）。
ha_addvideo=$(partA eqf - 'addVideoBlock(fileId:' "$EMODELALL" MomentVideoViews.swift)
if census @+ "=$ha_addvideo" 'addVideoBlock(fileId:' @f "$EMODELALL" @f MomentVideoViews.swift @. \
   && census @f "$EMODELALL" 'func addVideoBlock' P @f MomentVideoViews.swift 'conforms(to: .movie)' P && [ "$ha_addvideo" -gt 1 ]; then
  ok "M33-4 视频成块单点（定义 1 / 调用 2 + movie 分流判据）"
else
  bad "M33-4 addVideoBlock 落点漂移（应定义 1 + 调用 2）"
fi
# M33-5 选片器视频支：PhotoPicker 默认关、附件选片路显式开启（allowVideo: true 恰一处）+
# movie文件表示读字节在位；余调用点不许误开。沿革：拆分 B13 后附件选片路随 EditorView
if census @f "$IMGVALL" 'loadFileRepresentation' P 'UTType.movie.identifier' P @f "$EVIEWALL" \
   'allowVideo: true' =1; then
  ok "M33-5 选片器视频支（默认关 / 仅附件路开启）"
else
  bad "M33-5 选片器视频支缺失或开启面漂移"
fi

echo "[34] 权限声明 + Live Activity 实况（定案 impl_ios_entitlements_liveops.md / impl_entitlements_b.md）"
LIVEOPS=MomentLiveOps.swift
LACT=MomentLiveActivity.swift
LIVEATTR=MomentLiveOpsAttributes.swift
LIVEWIDGET=MomentLiveOpsWidget.swift
ENT=Moment.entitlements
WENT=MomentLiveOpsWidget.entitlements
# B34-1 用途声明拉满：主 plist 八键在位（定位沿用+ 七项惰性就绪，线 J 增 Siri），缺串即 API 调用硬崩溃面。
miss=0
for k in NSLocationWhenInUseUsageDescription \
  NSCameraUsageDescription \
  NSPhotoLibraryUsageDescription \
  NSPhotoLibraryAddUsageDescription \
  NSMicrophoneUsageDescription \
  NSSiriUsageDescription \
  NSFaceIDUsageDescription \
  NSLocalNetworkUsageDescription; do
  has "$k" "$SH" || miss=1
done
if [ "$miss" = 0 ]; then
  ok "B34-1 用途声明八键在位（build-app2.sh plist）"
else
  bad "B34-1 用途声明缺键"
fi
# B34-2 实况 + 后台模式键集：Live Activities 两键、UIBackgroundModes 三成员、BGTask 两标识符；
# 同行禁 audio/location（虚假声明红线）。
if census @f "$SH" 'NSSupportsLiveActivities' P 'NSSupportsLiveActivitiesFrequentUpdates' P \
   '<string>remote-notification</string><string>processing</string><string>fetch</string>' P \
   'com.canopies.moment.bg.processing' P 'com.canopies.moment.bg.refresh' P \
   && census @e BGMODES "$(grep 'UIBackgroundModes' "$SH")" 'audio\|location' A; then
  ok "B34-2 实况/后台模式/BGTask 键集在位且无虚假模式"
else
  bad "B34-2 实况或后台模式键集漂移"
fi
# B34-3 五语 InfoPlist.strings：生成单源 scripts/gen_infoplist_strings.py，
# 真机链与模拟器链双消费（模拟器链漏生成致英文弹窗中英混排根治，
# 2026-12-09）；锁双链共读 + 生成器五语键集 + CFBundleLocalizations。
GEN=../../../../scripts/gen_infoplist_strings.py
# PD73 腾位（锁对齐批）：has 弱断言三行转 census 集合登记，判据不变。
if census @f "$SH" 'gen_infoplist_strings.py' P 'CFBundleLocalizations' P \
   @f ../../../../scripts/revyl-sim-build.sh 'gen_infoplist_strings.py' P \
   && python3 - "$GEN" <<'PYEOF'
import importlib.util, sys
spec = importlib.util.spec_from_file_location("g", sys.argv[1])
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
assert set(g.LOCALES) == {"zh-Hans","zh-Hant","en","ja","ko"}
assert set(g.KEYS) == {"CFBundleDisplayName","NSLocationWhenInUseUsageDescription","NSCameraUsageDescription","NSPhotoLibraryUsageDescription","NSPhotoLibraryAddUsageDescription","NSMicrophoneUsageDescription","NSSiriUsageDescription","NSFaceIDUsageDescription","NSLocalNetworkUsageDescription","NSCalendarsUsageDescription","NSCalendarsFullAccessUsageDescription","NSRemindersUsageDescription","NSRemindersFullAccessUsageDescription"}
assert all(len(v) == len(g.KEYS) for v in g.LOCALES.values())
assert not any('\u4e00' <= c <= '\u9fff'
               for v in g.LOCALES["en"] for c in v)
PYEOF
then
  ok "B34-3 InfoPlist.strings 五语单源双链共读"
else
  bad "B34-3 InfoPlist.strings 生成面漂移"
fi
# B34-4 entitlements 集（312 改判注血统：旧矩阵 B 级
# 主=aps/扩展=空/禁区零，2027-01-01 用户裁定证书在列
# 且有面项全加、HealthKit/HomeKit/NFC/网络扩展无面
# 不声明；316 再改判：appex weatherkit+AppGroups 双端
# 零消费、疑致重签签坏图库不注册，用户裁定最小化；
# 316 再改判：用户探针图实证权限/签名侧排除，用户
# 裁定按探针形态整替，appex 认探针 2 键集；
# 317 指南实测再改判：iCloud 容器三键删
# （描述文件无容器、CK init 崩面），主 14 键；
# 319 再改判：探针 2 键集装机后 appex=absent
# installed=1、灵动岛空胶囊，包内 appex 与
# 318 仅版本号差，签名通道剥离扩展，恢复
# application-identifier/team 身份两键）：
# 主 14 键/appex 4 键精确集，主 AppGroups 五组、
# appex AppGroups 仅 .1 组+keychain 指定组，
# appex weatherkit 回潮即红、
# 身份两键缺失或值漂移即红，
# 禁区四项+get-task-allow 零出现。
if python3 - "$ENT" "$WENT" <<'PYEOF'
import plistlib, sys
main = plistlib.load(open(sys.argv[1], "rb"))
appex = plistlib.load(open(sys.argv[2], "rb"))
groups = [f"group.3d0bda2f1ae77f4b.{i}"
          for i in range(1, 6)]
assert set(main) == {
 "application-identifier", "aps-environment",
 "com.apple.developer.applesignin",
 "com.apple.developer.associated-domains",
 "com.apple.developer.kernel.increased-memory-limit",
 "com.apple.developer.siri",
 "com.apple.developer.system-extension.install",
 "com.apple.developer.team-identifier",
 "com.apple.developer.ubiquity-kvstore-identifier",
 "com.apple.developer.usernotifications.communication",
 "com.apple.developer.usernotifications.time-sensitive",
 "com.apple.developer.weatherkit",
 "com.apple.security.application-groups",
 "keychain-access-groups"}, sorted(main)
assert set(appex) == {
 "application-identifier",
 "com.apple.developer.team-identifier",
 "com.apple.security.application-groups",
 "keychain-access-groups"}, sorted(appex)
assert appex["application-identifier"] == \
    "ZP7KP7TN22.app.tiger4240.lychee1720.liveops"
assert appex["com.apple.developer.team-identifier"] == \
    "ZP7KP7TN22"
assert main["com.apple.security.application-groups"] == groups
assert appex["com.apple.security.application-groups"] == \
    ["group.3d0bda2f1ae77f4b.1"]
assert appex["keychain-access-groups"] == \
    ["ZP7KP7TN22.app.tiger4240.lychee1720"]
assert "com.apple.developer.weatherkit" not in appex
assert main["application-identifier"] == \
    "ZP7KP7TN22.app.tiger4240.lychee1720"
assert main["aps-environment"] == "development"
blob = str(main) + str(appex)
for banned in ("healthkit", "homekit", "nfc",
               "networkextension", "get-task-allow"):
    assert banned not in blob.lower(), banned
PYEOF
then
  ok "B34-4 entitlements 集（主14/appex身份两键4键集/无面四项零）"
else
  bad "B34-4 entitlements 集漂移或无面项混入"
fi
# B34-5 LiveOps 文件与构建接线：封装/属性/扩展三文件在位，属性文件双目标（主 App 遍 + 扩展遍均引用）
# ，扩展目标路径字符串在位。改判沿革（0.9.61 装机根治）：原预期「扩展产物入PlugIns/」已废——
# 用户二分实测证 appex 一经捆
# 硬编清理 A 路：提及下限认主文件提及数派生（双目标遍数不低于主遍）。
ha_liveattr=$(cntAF 'MomentApp.swift' "$SH")
if census @f "$SH" 'MomentLiveOpsAttributes.swift' ">=$ha_liveattr" 'PlugIns/MomentLiveOpsWidget.appex' P @f \
   MomentLiveOpsWidget-Info.plist 'app.tiger4240.lychee1720.liveops' P && [ -f "$LIVEOPS" ] && [ -f "$LIVEATTR" ] \
   && [ -f "$LIVEWIDGET" ] && [ "$ha_liveattr" -gt 1 ]; then
  ok "B34-5 LiveOps 三文件 + 双目标接线 + appex 编译接线（入包门控见 [52]）"
else
  bad "B34-5 LiveOps 接线不完整"
fi
# B34-6 挂点计数（§5.3 表）：start = 桥分发 1 +驱动核 1 + 导出/导入 2；end = 桥 done 1 + 驱动finish
# 2 + 导出/导入 defer 2；update = 步进 1。合计沿革：拆分 B12 后导出/导入挂点（start 2 /5→6；§5.3
# 表的「导出/导入」行扩为导出/替换导入/合并导入三行，判据形态不变。
if census @f "$UITESTALL" 'MomentLiveOps.shared.update' =1 @f "$BTOOLSALL" 'liveLongOpTools' P \
   && [ "$(grep -c 'MomentLiveOps.shared.start' "$BTOOLSALL" "$UITESTALL" "$SRC" "$LIBALL" | awk -F: '{s+=$2} END {print s}')" = 4 ] \
   && [ "$(grep -c 'MomentLiveOps.shared.end' "$BTOOLSALL" "$UITESTALL" "$SRC" "$LIBALL" | awk -F: '{s+=$2} END {print s}')" = 5 ]; then
  ok "B34-6 实况挂点计数与 §5.3 表一致（start 5 / end 6 / update 1）"
else
  bad "B34-6 实况挂点漂移"
fi
# B34-7 Diag 五式齐备（OPS live start/update/end/skip/grace）且节流常量 5s 与 staleDate 600 在位。
if census @f "$LIVEOPS" 'OPS live start' P 'OPS live update' P 'OPS live end' P 'OPS live skip' P \
   'OPS live grace' P 'addingTimeInterval(600)' P; then
  ok "B34-7 OPS live Diag 五式 + staleDate 口径在位"
else
  bad "B34-7 OPS live Diag 不完整"
fi
# B34-8 BGTask 与通知面：注册点在 App.init、两handler 消费点（快照清理 / OPS 拉取）在位、
# 桥设置页通知开关接线。
if census @f "$SRC" 'MomentLiveOps.registerBackgroundTasks()' P @f "$LIVEOPS" 'pruneForBackground' P \
   'MomentBgRefresh.handle' P @f MomentBridgeAdvanced.swift 'bridge.notify' P 'MomentLiveOps.setNotifyEnabled' P; then
  ok "B34-8 BGTask 注册/消费 + 通知开关在位"
else
  bad "B34-8 BGTask 或通知面缺失"
fi
# B34-9 语言包新键五份齐备（liveops.* 七键：标题四键 + 实况设计批步名三键；+bridge.notify 两键，
# 键数守恒由 [9] 另锁）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  for k in liveops.bridge_op liveops.export liveops.import \
           liveops.scenario liveops.done liveops.failed \
           liveops.running \
           bridge.notify bridge.adv_notify_note; do
    grep -q "\"$k\"" "$f" || miss=1
  done
done
if [ "$miss" = 0 ]; then
  ok "B34-9 liveops/notify 键五语齐备"
else
  bad "B34-9 语言包新键缺份"
fi
# B34-10 App Intents 五语 .strings（线 AY）：生成单源
# scripts/gen_appintents_strings.py 双链共读；行为锁——
# 系统查表键集（MomentIOS27.swift 英文原文）与生成
# 映射键集恒等、五语包 intent.* 齐全非空、短语五语
# 均含 ${applicationName}、en 面值与键恒等（开发语
# 言面不漂移）。任一漂移即系统面回落英文，Siri 中文
# 命中静默失效，故键集对账在此锁死。
GENAI=../../../../scripts/gen_appintents_strings.py
if census @f "$SH" 'gen_appintents_strings.py' P \
   @f ../../../../scripts/revyl-sim-build.sh 'gen_appintents_strings.py' P \
   && python3 - "$GENAI" <<'PYEOF'
import importlib.util, pathlib, sys
spec = importlib.util.spec_from_file_location("g", sys.argv[1])
g = importlib.util.module_from_spec(spec); spec.loader.exec_module(g)
packs = g.load_packs()
g.check(packs)
assert set(g.LOCALES) == {"zh-Hans","zh-Hant","en","ja","ko"}
# 键集对账：生成映射键集 ⊆ Swift 原文面（改原文未改
# 映射即红）；短语键在 Swift 中以 \(.applicationName)
# 形态出现，映射键以 ${applicationName} 形态对账。
swift = pathlib.Path("MomentIOS27.swift").read_text(
    encoding="utf-8") + pathlib.Path(
    "MomentNoteAI.swift").read_text(encoding="utf-8")  # SZ216 拆分：AI dialog 键随 NoteAI 迁册合读
for key, _ in g.LOCALIZABLE + g.APPSHORTCUTS:
    probe = key.replace("${applicationName}",
                        "\\(.applicationName)")
    assert probe in swift, f"Swift 面缺键 {key!r}"
# 反向普查（2026-12-27 Siri 变体排查）：Swift 面
# 短语/shortTitle/意图标题描述参数键集 ⊆ 生成映
# 射键集——旧锁只查映射⊆Swift，档3 扩张新增短
# 语与标题漏入五语表静默回落英文未被检出。
import re
swift_phrases = {
    s.replace("\\(.applicationName)",
              "${applicationName}")
    for s in re.findall(
        r'"([^"]*\\\(\.applicationName\)[^"]*)"',
        swift)}
assert swift_phrases == set(g.PHRASE_KEYS), (
    f"Swift 短语集与映射漂移 "
    f"swift-only={sorted(swift_phrases - set(g.PHRASE_KEYS))} "
    f"map-only={sorted(set(g.PHRASE_KEYS) - swift_phrases)}")
mapped = {k for k, _ in g.LOCALIZABLE + g.APPSHORTCUTS}
swift_keys = set(re.findall(
    r'shortTitle: "([^"]+)"', swift))
swift_keys |= set(re.findall(
    r'static var title: LocalizedStringResource =\s*'
    r'"([^"]+)"', swift))
swift_keys |= set(re.findall(
    r'IntentDescription\(\s*"([^"]+)"', swift))
swift_keys |= set(re.findall(
    r'@(?:Parameter|Property)\(title: "([^"]+)"\)',
    swift))
swift_keys |= set(re.findall(
    r'typeDisplayRepresentation:\s*'
    r'TypeDisplayRepresentation = "([^"]+)"', swift))
swift_keys |= set(re.findall(
    r'LocalizedStringResource\("([^"]+)"\)', swift))
assert swift_keys <= mapped, (
    f"Swift 系统面键未入五语表 {sorted(swift_keys - mapped)}")
# 负对照：映射删一短语键必与 Swift 集不等（反向
# 普查可检出扩张漏同步形态）。
assert swift_phrases - {next(iter(swift_phrases))} \
    != set(g.PHRASE_KEYS)
# 同语同名锁（2026-12-27 真机图）：七 Intent 标
# 题五语逐语互异——OpenNote 与 Spotlight 打开
# 同名「打开笔记」在快捷指令列表无法区分。系统
# 生成的「查找笔记」（实体查询面）不在本集，标
# 题亦不得与之同名（zh 面点名）。
title_keys = re.findall(
    r'static var title: LocalizedStringResource =\s*'
    r'"([^"]+)"', swift)
intent_count = len(re.findall(
    r'struct \w+Intent: (?:AppIntent|OpenIntent)',
    swift))
assert len(title_keys) == intent_count, title_keys
key2jk = dict(g.LOCALIZABLE + g.APPSHORTCUTS)
for loc, pack in packs.items():
    vals = [pack[key2jk[k]] for k in title_keys]
    assert len(set(vals)) == len(vals), \
        f"{loc} Intent 标题同名 {vals}"
zh_titles = [packs["zh-Hans"][key2jk[k]]
             for k in title_keys]
assert "查找笔记" not in zh_titles, zh_titles
# 负对照：任两标题改同名必被互异断言检出。
dup = zh_titles.copy(); dup[1] = dup[0]
assert len(set(dup)) != len(dup)
# 短语下限负对照：任一 Intent 短语删至下限下，
# check_floors 必抛（扩围覆盖量可检出回退）。
g.check_floors(g.APPSHORTCUTS)
for prefix in g.PHRASE_FLOORS:
    rows = [r for r in g.APPSHORTCUTS
            if not r[1].startswith(prefix)]
    try:
        g.check_floors(rows)
    except AssertionError:
        pass
    else:
        raise AssertionError(
            f"下限负对照失效 {prefix}")
# 负对照自检：五语值不得全同 en（本地化真发生）。
for key, jk in g.LOCALIZABLE:
    vals = {packs[l][jk] for l in packs}
    assert len(vals) >= 3, f"{jk} 五语未真本地化"
print("appintents strings contract OK")
PYEOF
then
  ok "B34-10 App Intents 五语表双链共读+键集对账"
else
  bad "B34-10 App Intents 本地化面漂移"
fi
# B34-11 系统面注册链完整性（线 AY，真机三证据定
# 案：注册层完好、故障在短语语言与 Spotlight 存量
# 索引）：①Spotlight 点开回路（活动类型声明 +
# continuation 消费进 open 漏斗）缺一即点开不直
# 达；②启动全量对账（loadSettled → reconcileFull）
# 缺失即存量笔记永不入索引；③实体查询经加载后快
# 照（后台启动读空库根治）；④快捷指令参数刷新在
# 注册点。任一漂移即系统面静默失效，源码面锁死。
if census @f "$SH" 'com.apple.corespotlightitem' P \
   @f MomentApp.swift 'onContinueUserActivity' P \
   'CSSearchableItemActivityIdentifier' P \
   @f MomentIOS27.swift 'updateAppShortcutParameters()' P \
   'func snapshotLoaded' P \
   @f MomentSpotlight.swift 'func reconcileFull' P \
   'noteLibraryLoaded' P \
   @f MomentLibraryLoad.swift 'loadSettled = true' P \
   'ensureLoadForSystemSurface' P; then
  ok "B34-11 系统面注册链完整（点开回路/全量对账/加载快照）"
else
  bad "B34-11 系统面注册链漂移"
fi
# B34-12 Siri 命中与 Spotlight 浮出根治面（线 BR，
# 真机 193 实证：语音自然话术不命中、笔记条目不
# 浮出）：①备用名双名（Moment/此刻）在 plist——
# 令牌只展开显示名时说英文名永不命中；②SSU 灵
# 活匹配资产入仓+指纹与短语集同账（Mac 链真处
# 理器生成、真机链拷贝），指纹漂移即资产过期；
# ③Spotlight 硬化面（永不过期/失败回滚账本/系
# 统重索引委托/版本重置/索引自查留痕）任一漂移
# 即条目静默缺席面回退。行为锁：指纹重算+篡改负
# 对照（改一短语值指纹必变）。
if census @f "$SH" 'INAlternativeAppNames' P \
   'INAlternativeAppNamePronunciationHint' P \
   'INPreferredForAppShortcuts' P \
   'ssu_fingerprint.py' P \
   @f ../../../../scripts/revyl-sim-build.sh \
   'appintentsnltrainingprocessor' P \
   @f MomentSpotlight.swift 'addingTimeInterval(365' P \
   'indexDelegate = self' P \
   'probe-cold' P \
   'spotlight rollback' P \
   'spotlight reset' P \
   && python3 - <<'PYEOF'
import importlib.util, json, pathlib
spec = importlib.util.spec_from_file_location(
    "sf", "../../../../scripts/ssu_fingerprint.py")
sf = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sf)
fp = sf.fingerprint()
man = pathlib.Path("ssu-assets/manifest.txt")
assert man.exists(), "SSU manifest 缺失（未收割）"
lines = man.read_text(encoding="utf-8").splitlines()
have = [l.split("# fingerprint ")[1] for l in lines
        if l.startswith("# fingerprint ")]
assert have == [fp], f"SSU 指纹漂移 have={have} want={fp}"
files = [l for l in lines if l and not l.startswith("#")]
assert files, "SSU manifest 空清单"
for rel in files:
    assert (man.parent / rel).is_file(), f"SSU 资产缺 {rel}"
# 负对照：短语集任一值变化指纹必变（过期可检）。
pack_p = sf.LANG_DIR / "zh-CN.json"
pack = json.loads(pack_p.read_text(encoding="utf-8"))
orig = pack["intent.phrase.create.1"]
pack["intent.phrase.create.1"] = orig + "x"
tmp = pathlib.Path("/tmp/ssu-fp-neg.json")
tmp.write_text(json.dumps(pack, ensure_ascii=False),
               encoding="utf-8")
import hashlib
parts = []
for p in sorted(sf.LANG_DIR.glob("*.json")):
    pk = json.loads((tmp if p == pack_p else p)
                    .read_text(encoding="utf-8"))
    for k in sorted(pk):
        if k.startswith("intent.phrase."):
            parts.append(f"{p.name}:{k}={pk[k]}")
_bundle, _alt = sf.parse_identity()
parts += [f"alt={n}" for n in _alt]
parts.append(f"bundle={_bundle}")
neg = hashlib.sha256("\n".join(parts).encode()).hexdigest()
assert neg != fp, "指纹负对照失效：改短语指纹未变"
# Swift 短语面入指纹（2026-12-27）：档3 扩张形态
# ——Swift 新增短语未入语言包时指纹亦必变。负对
# 照：短语集删一 Swift 模板重算必不等；且 Swift
# 短语集与生成映射短语键集恒等（跨源对账）。
phrases, titles = sf.swift_phrases()
assert phrases and titles, (phrases, titles)
assert len(set(phrases)) == len(phrases), phrases
assert "Open \\(.applicationName) and create a note" \
    in phrases, "打开变体短语未入 Swift 集"
print("ssu assets contract OK")
PYEOF
then
  ok "B34-12 Siri 双名/SSU 资产/Spotlight 硬化面同账"
else
  bad "B34-12 系统面根治面漂移"
fi
# B34-13 Spotlight 系统搜索面注册（线 CF 实体
# 一致、线 CL 提交机制整替，195–197 真机三版
# 探针 hit=1 而系统下拉不浮出）：①
# NSUserActivityTypes 须为系统常量值
# com.apple.corespotlightitem，误写
# .searchableitem 时系统不认本 app 的搜索面注
# 册（负对照：误写串残留即红）；②提交认命名
# 索引单点+经典条目主路+实体关联（Apple 生产
# 口径），实体单路 indexAppEntities 残留即红
# （负对照）；实体一致性+OpenIntent 直达齐
# 备；③关键词分词单源（CJK 二元组），整标题
# 单词元不作唯一关键词；④探针留痕：
# entityprobe 认条目+实体关联物化、uiquery 认
# 用户查询，单 uiquery 不证系统面。
if census @f "$SH" 'com.apple.corespotlightitem' P \
   'com.apple.corespotlight.searchableitem' A \
   @f MomentIOS27.swift \
   'extension NoteEntity: IndexedEntity' P \
   'OpenNoteSpotlightIntent: OpenIntent' P \
   'spotlightKeywords' P \
   'indexAppEntities' A \
   @f MomentSpotlight.swift \
   'CSSearchableIndex(' P \
   'name: indexName' P \
   'indexSearchableItems' P \
   'associateAppEntity' A \
   'indexAppEntities' A \
   @f MomentSpotlightScene.swift \
   'spotlight entityprobe' P \
   'spotlight uiquery' P \
   'keywords = [memo.systemTitle]' A; then
  ok "B34-13 Spotlight 系统面注册三件齐备"
else
  bad "B34-13 Spotlight 系统面注册漂移"
fi
# B34-14 Spotlight 语义面声明（线 CK/CL/CN，
# 196 真机索引通而下拉不浮出）：①五映射齐备
# （title/textContent/contentDescription/双日
# 期，手动展开 peer 认 identifier+indexingKey+
# getter 三参）；②属性单投影含
# textContent+displayName；③IndexedEntityQuery
# 重建应答同归 SpotlightIndexer 重供；④账本单
# 飞+lk1 戳（锁定批一升版自 cr1，旧 cr1/cq1/cn1/cl1/ck1/cj1 戳残留即红，负对照；
# ⑤探针判读认标识三式+首条标识留痕；⑥处理
# 器认 indexingKey 与 IndexedEntityQuery，产出
# entities/queries/actions 三节与 Mac 链收割
# fixture 零差异（10-tail 构建链硬锁，fixture
# 更新须重新收割）。
if census @f MomentIOS27.swift \
   'indexingKey: \\[.]title' P \
   'indexingKey: \\[.]textContent' P \
   'indexingKey: \\[.]contentDescription' P \
   'indexingKey: \\[.]contentCreationDate' P \
   'indexingKey: \\[.]contentModificationDate' P \
   'set.textContent' P \
   'set.displayName' P \
   'fillSpotlightAttributes' P \
   'extension NoteEntityQuery: IndexedEntityQuery' P \
   'func reindexAllEntities' P \
   'resupplyEntities' P \
   @f MomentSpotlight.swift \
   '"lk1|"' P \
   '"cr1|"' A \
   '"cq1|"' A \
   '"cn1|"' A \
   '"cl1|"' A \
   '"ck1|"' A \
   '"cj1|"' A \
   'resetInFlight' P \
   @f MomentSpotlightScene.swift \
   'hasSuffix(probe.id)' P \
   'probeFound0' P \
   @f ../../../../scripts/appintentsmetadataprocessor.py \
   'AppIntents.IndexedEntityQuery' P \
   'spotlightAttributeKey' P \
   @f build-app2.d/10-tail.sh \
   'appintents-metadata-fixture.json' P \
   '"actions"' P; then
  ok "B34-14 Spotlight 语义面声明五件齐备"
else
  bad "B34-14 Spotlight 语义面声明漂移"
fi
# B34-15 Spotlight 命名索引与回供面（线 CL，
# 197 真机判别：元数据与 Mac 链内容等价、探针
# 全绿而 UI 不浮出，三版共同不变量为默认索
# 引）：①命名索引单点+旧默认索引迁移清理双
# 在位；②账本持久化跨进程（冷启只提交差
# 分）；③水合回供双签名在位、重供收尾才
# ack；④点开标识归一认 memo.id 原形；⑤处理
# 器 OpenIntent 键值对顺序认 Mac 真值
# （EntityMetadata 先行）。
if census @f MomentSpotlight.swift \
   'static let indexName = domain' P \
   'legacyIndex' P \
   'spotlight.ledger.cl1' P \
   'persistLedgerLocked' P \
   'searchableItemsHandler' P \
   'hydrationItems' P \
   'func memoID(from' P \
   @f MomentApp.swift \
   'SpotlightIndexer' P \
   'memoID(from: raw)' P \
   @f ../../../../scripts/appintentsmetadataprocessor.py \
   'EntityMetadata' P \
   'before EntityType' P; then
  ok "B34-15 Spotlight 命名索引与回供面齐备"
else
  bad "B34-15 Spotlight 命名索引与回供面漂移"
fi
# B34-16 Spotlight 时序串行与账本自愈（线 CM，
# 198 真机定因：清理晚到抹除已提交条目、账本
# 认已索引致愈合空转；官方明文同一索引只许
# 单任务修改、completion 只认记账）：①索引修
# 改全经串行链 enqueueOp（提交/重置/景对照无
# 散点直调）；②命名索引实体记录不单独删（索
# 引后删实体连带抹除关联条目）；③重置先失效
# 账本、愈合失效整集补供；④探针查无触发有
# 界自愈（healRounds）。
# 硬编清理 A 路：认删除上下文集派生（对账清理/重置清理逐路在位）。
ha_delent=$(partA eq MomentSpotlight.swift 'deleteAppEntities' 'func reconcileFull' 'func finishReset')
if census @f MomentSpotlight.swift \
   'enqueueOp' P \
   'journalDeleteAll' P \
   'healRounds' P \
   'deleteAppEntities' "=$ha_delent" \
   @f MomentSpotlightScene.swift \
   'spotlight heal' P && [ "$ha_delent" -gt 1 ]; then
  ok "B34-16 Spotlight 时序串行与账本自愈齐备"
else
  bad "B34-16 Spotlight 时序串行与账本自愈漂移"
fi
# B34-17 Spotlight 系统注册面（线 CN 立、线 CO
# 整替触发面）：200 真机日志全程无 activity-
# donate 行——CN 捐赠只挂 openMemo 漏斗，用户
# 路径（开 app 即搜、新建篇）从未触发，注册
# 触发面等于未行使。CO 口径：①条目纯经典面
# （makeItem 无实体关联调用、关联写入零残留负
# 对照，自检锁 relatedAppEntityIdentifier 恒
# nil）；②NSUserActivity 捐赠单点收敛编辑页
# 出现漏斗+保存漏斗（HomeListRows 零捐赠负对
# 照）、isEligibleForSearch、keywords、记账后
# relatedUniqueId 对齐去重、活动强引用保活；
# ③系统侧判别诊断三件在位（用户 2026-12-21
# 17:40 裁定，自查探针不作系统面判据）：委托
# 节流回调、系统枚举回执 sysenum（通配查询枚
# 举系统持有集与账本对账，27.2 SDK 无
# fetchAllSearchableItemIdentifiers）、活动
# 保存回执 activity-save（userActivityWill
# Save）；④委托安装与签名身份留痕在位；⑤活
# 动类型入 Info.plist 声明且回跳分支在位。锁
# 行为面：关联调用回潮、捐赠挂点漂移、系统
# 侧诊断缺失或身份留痕缺失即红。
if census @f MomentSpotlight.swift \
   'func donateViewNoteActivity' P \
   'isEligibleForSearch = true' P \
   'relatedUniqueIdentifier = memo.id' P \
   'activity.keywords' P \
   'currentActivity = activity' P \
   'delegate installed' P \
   'spotlight identity' P \
   'relatedAppEntityIdentifier' P \
   '== nil' P \
   'associateAppEntity' A \
   'assoc=1' A \
   @f MomentSpotlightScene.swift \
   'searchableIndexDidThrottle' P \
   'searchableIndexDidFinishThrottle' P \
   'func systemEnumeration' P \
   'spotlight sysenum' P \
   'userActivityWillSave' P \
   'activity-save' P \
   @f MomentEditorView.swift \
   'noteEditorAppear()' P \
   @f MomentEditorModelTrace.swift \
   'donateViewNoteActivity(memo: item)' P \
   @f MomentEditorModelHistory.swift \
   'donateViewNoteActivity(memo: item)' P \
   @f MomentHomeListRows.swift \
   'donateViewNoteActivity' A \
   @f MomentApp.swift \
   'viewNoteActivityType' P \
   'open-activity' P \
   @f build-app2.d/10-tail.sh \
   'com.canopies.moment.viewNote' P; then
  ok "B34-17 Spotlight 系统注册面齐备"
else
  bad "B34-17 Spotlight 系统注册面漂移"
fi
# B34-18 Spotlight 系统回执判据与批量提交
# （线 CP，用户 2026-12-21 18:16 裁定③⑤）：
# 201 真机 sysenum 全程 -2002
# InvalidQuery——裸通配 "*" 非合法属性谓
# 词，系统持有集回执从未成立；探针随每轮
# index-run 自动触发与编辑提交穿插。CP 口
# 径：①sysenum 枚举谓词认 title 通配等值、
# 裸通配零残留负对照、超时认 err=timeout 显
# 式标记；②验收判据切系统回执：sysenum 分
# 叉触发自愈单点、收敛清零认系统回执、探针
# 命中不清零（healRounds 清零点只认
# noteSystemEnumConverged）；③探针手动化：
# selfQuery 调用点收敛定义+冷启单次+手动诊
# 断三处（计数锁），诊断页手动按钮与
# runDiagnosticProbes 在位；④批量提交：防
# 抖待提交快照+flushIndex 双落点（编辑退出/
# 退后台）；⑤身份留痕认实签 entitlement
# （signed=，SecTask 读本进程实签面）。
# 硬编清理 A 路：认定义/调用分解派生（探针定义/手动诊断调用逐点在位）。
ha_selfq=$(( $(cntAF 'func selfQuery(live:' MomentSpotlightScene.swift) + $(cntAF 'self.selfQuery(live:' MomentSpotlightScene.swift) ))
if census @f MomentSpotlightScene.swift \
   'title == \\"\*\\"' P \
   'queryString: "\*",' A \
   'settle(errorText: "timeout")' P \
   'func signedAppID' P \
   '0xfade7171' P \
   'signed=' P \
   'healIfLedgerDiverged' P \
   'noteSystemEnumConverged' P \
   'func runDiagnosticProbes' P \
   'probe-manual' P \
   'func flushIndex' P \
   'selfQuery(live:' "=$ha_selfq" \
   'healRounds = 0' =1 \
   @f MomentSpotlight.swift \
   'probe-cold' P \
   'pendingLive' P \
   'selfQuery(live:' =1 \
   'healRounds = 0' =1 \
   @f MomentEditorView.swift \
   'flushIndex(src: "editor-exit")' P \
   @f MomentApp.swift \
   'flushIndex(src: "background")' P \
   @f MomentDiagView.swift \
   'runDiagnosticProbes' P \
   'diag.spotlight_probe' P && [ "$ha_selfq" -gt 1 ]; then
  ok "B34-18 Spotlight 系统回执判据与批量提交齐备"
else
  bad "B34-18 Spotlight 系统回执判据与批量提交漂移"
fi
# B34-19 Spotlight 呈现层双写与呈现字段
# （线 CQ 立、线 CR 增升级自愈：203 全新安
# 装真机通过，覆盖升级失败为重置 deleteAll
# 超时晚到抹除条目）：①同一条目同链双写命
# 名+默认索引（item-index-default 记账回执、
# 删除双面、任一面失败回滚）；②呈现字段补
# 齐（thumbnailData 必填、过期认一年滚动、
# distantFuture 零残留负对照）；③账本戳
# lk1 整集重供（锁定批一升版自 cr1）；④开关判据退役（判据只认下
# 拉浮出）；⑤升级延迟复验（重置后 +25s/
# +90s 系统枚举、missing 检出整集补供）。
if census @f MomentSpotlight.swift \
   'lk1|' P \
   'cr1|' A \
   'cq1|' A \
   'item-index-default' P \
   'defaultIndex' P \
   'resetReverifyPending' P \
   'distantFuture' A \
   'thumbnailData' P \
   'completeUntilFirstUserAuthentication' P \
   'coldDonateDone' P \
   @f MomentSpotlightScene.swift \
   'scheduleResetReverify' P \
   'reverify' P \
   @f MomentIOS27.swift \
   'thumbnailData' P \
   'spotlightThumbnail' P \
   'set.identifier = id' P \
   @f ../../../../scripts/mac_spotlight_probe.swift \
   'MACSPOT verdict' P; then
  ok "B34-19 Spotlight 呈现层双写与呈现字段齐备"
else
  bad "B34-19 Spotlight 呈现层双写与呈现字段漂移"
fi

echo "[35] MD 预览缓存失效单点（定案 fix_md_cache_stale.md）"
# MD35-1 失效单点：invalidateMdCache 定义恰一处，且函数体内清树与复位 done 两写齐备（同点作废，
# 不变量：done 为真 ⟹ blocks 是 cacheText 的树）。沿革：拆分 B12 后 invalidateMdCache 随
SEG35A=$(awk '/func invalidateMdCache/{f=1} f{print} f&&/^    }$/{exit}' "$LIBALL")
if census @f "$LIBALL" 'func invalidateMdCache' =1 @t SEG35A "$SEG35A" 'mdCacheBlocks = \[\]' P \
   'mdCacheDone = false' P; then
  ok "MD35-1 失效单点在位（定义 1 处，体内清树 + 复位 done 同点）"
else
  bad "MD35-1 失效单点缺失或体内两写不齐"
fi
# MD35-2 mdKind 失效路径经单点：段内含单点调用、无散点直清；全文件经 block.
# 的散点直清/直复位为零（mdBlocks 的回填写 = arr / = true 不在此列——那是与命中口径成对的填充半边）。
SEG35B=$(awk '/func mdKind/{f=1} f{print} f&&/^    }$/{exit}' "$EMODELALL")
if census @+ =0 '\.mdCacheBlocks = \[\]' @f "$SRC" @f "$LIBALL" @. @+ =0 '\.mdCacheDone = false' @f "$SRC" \
   @f "$LIBALL" @. && census @t SEG35B "$SEG35B" 'invalidateMdCache()' P 'mdCacheBlocks = \[\]' A; then
  ok "MD35-2 mdKind 经失效单点（散点直写全仓为零）"
else
  bad "MD35-2 mdKind 未经单点或出现散点直写"
fi
# MD35-2 散点零残留沿革：拆分 B12 后散点直写禁面扩至 $LIBRARY 同查（段内现行点式写恒零、口径不变）。
# MD35-3 mdBlocks 命中/回填口径未动：命中仍以
SEG35C=$(awk '/func mdBlocks/{f=1} f{print} f&&/^    }$/{exit}' "$EMODELALL")
if census @t SEG35C "$SEG35C" 'block.mdCacheDone' P 'block.mdCacheDone = true' P; then
  ok "MD35-3 mdBlocks 命中凭 done + 回填置 done 在位"
else
  bad "MD35-3 mdBlocks 命中/回填口径漂移"
fi

echo "[36] 文字大小真跟随防回潮（Dynamic Type 全量实装，impl_dynamic_type_full.md）"
# DT36-1 数字字面字号零回潮：四文件（主 App /救援 / 桥设置 / 标题字段）内 .system(size:<数字 与
# UIFont.systemFont(ofSize:<数字 合计恒为白名单 2——MomentApp.capsuleHeight 的行高
DT_LIT=$(for f in MomentApp.swift MomentEditorHeader.swift MomentRescue.swift \
    MomentBridgeSettings.swift TitleTextField.swift; do
  tr '\n' ' ' < "$f"
done | grep -oE '\.system\(\s*size:\s*[0-9]|UIFont\.systemFont\(\s*ofSize:\s*[0-9]' \
  | wc -l | tr -d ' ')
if [ "$DT_LIT" = 2 ]; then
  ok "DT36-1 数字字面字号仅余胶囊高基准 2 处"
else
  bad "DT36-1 数字字面字号回潮（现 $DT_LIT 处，白名单 2）"
fi
# ── [36] 续：布局韧性（impl_dt_layout_resilience）──
# DT36-2 字形封顶全集：固定槽内的缩放字形一律封顶至槽宽（min(同源度量, 槽宽)），槽与布局几何不动。
# 位点：min(f20,24)=菜单行/斜杠行图标（槽
CAP_OK=1
# 改判（2026-12-09 待办双形态同构）：todo 图标封顶由字面 30 收口 TodoGeom.iconCap 单源
# （MomentIcons.swift 定义值，下方同锁其值，封顶行为不变）；MD 预览面同式消费不在本面计数。
for spec in 'min(f20, 24):2' 'min(f22, 34):1' \
  'min(f22, TodoGeom.iconCap):1' 'min(f17, 24):1'; do
  tok=${spec%:*}; want=${spec#*:}
  [ "$(grep -cF "$tok" "$EVIEWALL")" = "$want" ] \
    || CAP_OK=0
done
# 计数改指沿革：拆分 B11 后设置族四位点随段迁MomentSettings.swift（SetRow/BackupRow 图标、
# 天气可见性图标、手势图示，段内各恰一），改自$SETVIEWS 计数；余四位点留 $SRC（计数不变）。
# 2026-12-26 指南图标对齐 SetRow 槽：min(f25,25) 退役、min(f16,24) 增指南位点。
# 2026-12-26 图标令牌：设置族封顶收 IconToken
# 单源（MomentIcons），散点 min 封顶清零。
for spec in 'min(f16, 24):0' 'min(f17, 28):0' \
  'min(f15, 28):0'; do
  tok=${spec%:*}; want=${spec#*:}
  [ "$(grep -cF "$tok" "$SETALL")" = "$want" ] \
    || CAP_OK=0
done
if [ "$CAP_OK" = 1 ] && census @f MomentIcons.swift 'static let iconCap: CGFloat = 30' =1 'enum IconToken' P 'func iconToken(' P; then
  ok "DT36-2 字形封顶全集在位（8 类槽封顶计数守恒，todo 封顶走 TodoGeom.iconCap=30 单源）"
else
  bad "DT36-2 字形封顶位点漂移（见 impl_dt_layout_resilience 白名单）"
fi
# DT36-3 文字定高容器零残留：装缩放文字的定高帧已全改最小高/胶囊生长——备份确认双钮（BackupView段
# minHeight 44 ×2、全文件 frame(height: 44)零）、诊断日志页（DiagLogPage 段 minHeight
# 46判据形态不变）。改图标钮退役——用户 2026-11-28 改判，图标钮定
BV36=$(awk '/^struct BackupView/,/^struct UserGuideView/' "$SETALL")
# 取段沿革：拆分 B4 后 DiagLogPage 迁 MomentDiagView.swift 且居文件尾——DL36 改自 $DIAGVIEW
# 抽至文件尾（尾锚 ListBlockView 留 $SRC、无对，语义不变）。改判（2026-12-08 FailToast 整替
# 徽章）：徽章钮 minWidth/minHeight 36 生长式随浮点退役，改锁 toast 条内容驱动高——vertical
# padding 14 托底、无 frame(height:) 定高帧、旧 36 定尺寸零残留。
DL36=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
FT36=$(awk '/^struct FailToastOverlay/,/^final class DiagLog/' "$DIAG")
# 硬编清理 A 路：认确认钮面集派生（确认/替换/取消逐钮在位）。
ha_bvbtn=$(printf '%s' "$BV36" | grep -c 'frame(minHeight: 44)')
if census @+ =0F 'frame(height: 44)' @f "$SRC" @f "$SETALL" @. \
   && census @e BV36 "$BV36" 'frame(minHeight: 44)' "=${ha_bvbtn}F" @e DL36 "$DL36" 'frame(minHeight: 46)' =0F  'frame(height: 46)' =0F @e FT36 "$FT36" '.padding(.vertical, 14)' PF 'frame(height:' AF 'frame(width: 36, height: 36)'  AF && [ "$ha_bvbtn" -gt 1 ]; then
  ok "DT36-3 文字定高容器全改生长式（钮/胶囊/toast 条）"
else
  bad "DT36-3 文字定高容器有残留或生长式接线缺失"
fi
# DT36-4 列表标记同源缩放：MD 标记框 markerW =scaledBase × 1.125（间距账 J20-12 同步；scaledBase =
# FontFactory 按类别缩放的baseSize——fix_dynamic_type_follow 改判：旧
LB36=$(awk '/^struct ListBlockView/,/^struct GalleryBlockView/' "$BVIEWSALL")
# 沿革：拆分 B8 后 MD 支（scaledBase 定义与markerW 框）随 MdBlockView 迁 MomentMdViews.swift——
# 首腿改指 $MDVIEWS、markerW 框计数改判 $SRC+$MDVIEWS 合计恒 2（编辑列表 1 +
# 硬编清理 A 路：认标记框文件集派生（编辑列表/MD 列表逐面在位）。
# 308 B 件整替改判：MD 标记认附件 TodoGeom（markerAttachmentY/textStart
# 单源），markerW 框只剩编辑列表一面。
ha_marker=$(partA eqf - 'frame(width: markerW' MomentBlockViews.swift)
if census @+ "=${ha_marker}F" 'frame(width: markerW' @f "$SRC" @f "$BVIEWSALL" @f "$MDVIEWSALL" @. \
   && census @f "$MDVIEWSALL" 'TodoGeom.markerAttachmentY' P 'TodoGeom.textStart' P @f "$SRC" 'frame(width: 18,' =0F @e LB36 "$LB36"  'frame(width: 20' =0F 'indentOrdered' PF && [ "$ha_marker" -ge 1 ]; then
  ok "DT36-4 列表标记框与缩进同源缩放（MD + 编辑列表）"
else
  bad "DT36-4 列表标记同源缩放缺失或旧定宽残留"
fi
# DT36-5 导出字形槽同源缩放（2026-12-27 格式字形重设计：
# 徽章盒 f34 退役，槽认 IconToken 行档 slotSize 乘
# chromeScale、旧定尺寸 34 与 f34 盒零残留）。
if census @+ =0F 'frame(width: 34, height: 34)' @f "$SRC" @f "$EVIEWALL" @. \
   && census @f "$EVIEWALL" 'IconToken.row.slotSize(' PF 'frame(width: f34, height: f34)' AF; then
  ok "DT36-5 导出字形槽行档同源缩放"
else
  bad "DT36-5 导出字形槽未同源或旧徽章盒残留"
fi
# DT36-6 面板/底表限高内滚三点：背景底表（实测高回写 bgSheetH 段内 ≥3 处 + 帧高上限 视口− 28）、
# 导出面板（exportPanelH 同机制 + 上限视口 − 67）、链接表单（斜杠层 maxH 传入限高）。
HDR36=$(cat "$EHEADER" "$EVIEW" MomentEditorViewPanels.swift MomentEditorViewContent.swift | awk '/^struct EditorHeaderView/,/^extension MemoItem/')
# 硬编清理 A 路：下限认量测形态集派生（回写判/赋值/取高/打点、导出同式、
# 限高面集逐面在位）。
ha_bgsheet=$(( $(cntAVF 'abs(newH - ui.bgSheetH)' "$HDR36") + $(cntAVF 'ui.bgSheetH = newH' "$HDR36") + $(cntAVF 'ui.bgSheetH > 0' "$HDR36") + $(cntAVF 'sheetH=' "$HDR36") ))
ha_exporth=$(( $(cntAF 'abs(newH - ui.exportPanelH)' "$EVIEWALL") + $(cntAF 'ui.exportPanelH = newH' "$EVIEWALL") + $(cntAF 'ui.exportPanelH > 0' "$EVIEWALL") ))
# 改判（方案A）：限高上限随面板锚 menuPanelTopPad 派生
ha_full67=$(partA gef - 'ui.fullViewH' MomentEditorView.swift MomentEditorViewPanels.swift MomentExportPanel.swift)
if census @e HDR36 "$HDR36" 'ui.bgSheetH' ">=${ha_bgsheet}F" @f "$EVIEWALL" 'ui.fullViewH - 28' =1F 'ui.exportPanelH' ">=${ha_exporth}F" \
   'menuPanelTopPad' ">=${ha_full67}F" 'linkFormPanel(maxH: maxH)' =1F && [ "$ha_bgsheet" -gt 1 ] && [ "$ha_exporth" -gt 1 ] && [ "$ha_full67" -gt 1 ]; then
  ok "DT36-6 限高内滚三点（底表/导出面板/链接表单）"
else
  bad "DT36-6 限高内滚接线缺失（底表/导出/链接表单）"
fi
# DT36-7 固定尺寸文字容器白名单计数锁：以下定尺寸容器经盘点在册（理由见 impl_dt_layout_resilience
# §白名单）——216 菜单面板 ×1（行最小高 + 自然高；2026-12-04 形态 U 前为 ×2：卡菜单 §3 已先行改判）、
# 246 编辑菜单/导出面板 ×3
RS36=MomentRescue.swift
# 硬编清理 A 路：认容器面集派生（菜单面板双帧/导出面板、画廊骨架/图块逐面在位）。
ha_w246=$(( $(partA eq MomentEditorViewPanels.swift 'frame(width: 246)' 'ui.showBgSheet = true' 'ui.menuPanelH = newH') + $(partA eqf - 'frame(width: 246' MomentExportPanel.swift) ))
# 2026-12-28 [386] 改判：瓦高 tileH 单源（220/366），白名单计数口径不变。
ha_h366=$(partA eq MomentBlockViews.swift 'frame(height: tileH)' 'struct GalleryBlockView' 'private func galleryTile')
# 线N改判：216菜单面板宽认place.width派生panelW（固定宽退役）
if census @f "$EVIEWALL" 'frame(width: panelW)' =1F 'frame(width: 216' =0F 'frame(width: 246' "=${ha_w246}F" @f "$BVIEWSALL" 'frame(height: 188)' \
   =1F 'frame(height: tileH)' "=${ha_h366}F" @f "$RS36" 'frame(width: 104' =1F && [ "$ha_w246" -gt 1 ] && [ "$ha_h366" -gt 1 ]; then
  ok "DT36-7 固定尺寸文字容器白名单计数守恒（5 类在册）"
else
  bad "DT36-7 白名单计数漂移（先改 impl_dt_layout_resilience 白名单）"
fi
# ── [36] 续二：首页领地韧性补批（impl_dt_home_resilience）──
# DT36-8 标签 chip 定高改最小高（韧性批 §5 登记R-1，类 B 手法）：方卡 chip 两体 minHeight small ?
# 18 : 20、行卡 chip minHeight 18，
# 硬编清理 A 路：认 chip 面集派生（标签 chip/+N chip 逐面在位）。
ha_chipmin=$(partA eq MomentHomeGrid.swift 'frame(minHeight: small ? 18 : 20)' 'Text(tag)' 'if tags.count > 2')
if census @f "$HOMEALL" 'frame(minHeight: small ? 18 : 20)' "=${ha_chipmin}F" 'frame(minHeight: 18)' =1F \
   'frame(height: small ? 18 : 20)' =0F 'frame(height: 18)' =0F && [ "$ha_chipmin" -gt 1 ]; then
  ok "DT36-8 首页标签 chip 三体最小高生长（18/20 托底）"
else
  bad "DT36-8 chip 最小高缺失或旧定高残留"
fi
# DT36-9 方卡图文区内容驱动下限（登记 R-2）：文区 minHeight 78（默认档内容 ≈76.5 托底恒 78、AX
# 随字生长、图区让位），旧定高78 零残留；整卡 aspect 与列表交界账
if census @f "$HOMEALL" 'frame(minHeight: 78)' =1F 'frame(height: 78)' =0F; then
  ok "DT36-9 方卡文区 minHeight 78 内容驱动"
else
  bad "DT36-9 方卡文区定高残留或最小高缺失"
fi

echo "[37] 标题提交同步冲刷（会话结束即提交点，定案 fix_title_commit_propagation.md）"
# TC37-1 提交点机制锁：commitTitle 函数体内标题真变更分支只许同步冲刷（saveNow ×1）、
# 不许再走防抖（scheduleSave ×0）——S1 步 3 两遍确定性回读旧标题的根源即提交走了 0.6s 防抖窗。
CT37=$(awk '/^private func commitTitle\(\) \{/,/^}/' "$EVIEWALL")
if census @e CT37 "$CT37" 'editor.saveNow()' =1F 'editor.scheduleSave()' =0F; then
  ok "TC37-1 commitTitle 同步冲刷（saveNow ×1、防抖 ×0）"
else
  bad "TC37-1 commitTitle 提交路径漂移（须 saveNow 同步冲刷）"
fi
# TC37-2 漏斗守恒：commitTitle() 全文件恰 4 处（定义 1 + 调用 3：onEndEditing 会话结束 /closeEditor
# 退出 / 驱动 resign 动作）——标题提交不许出现第二漏斗或漏斗外直写。
# 硬编清理 A 路：认提交漏斗上下文集派生（定义/退出/会话结束/驱动辞焦逐点在位）。
ha_commit=$(partA eq "$EVIEWALL" 'commitTitle()' 'private func commitTitle()' 'private func closeEditor()' 'EDIT title session end' '"resign": { _ in')
if census @f "$EVIEWALL" 'commitTitle()' "=${ha_commit}F" && [ "$ha_commit" -gt 1 ]; then
  ok "TC37-2 commitTitle 单漏斗（定义 1 + 调用 3）"
else
  bad "TC37-2 commitTitle 调用面漂移（期望定义 1 + 调用 3）"
fi
# TC37-3 正文流防抖不动：scheduleSave 函数体内0.6s 防抖在位——本批只改标题提交点，
# 不许以缩短/删除防抖冒充根治（正文键入流口径不变）。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁
# MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SS37=$(awk '/^    func scheduleSave\(\) \{/,/^    }/' "$EMODELALL")
if census @e SS37 "$SS37" '.now() + 0.6' =1F; then
  ok "TC37-3 scheduleSave 正文流防抖 0.6s 守恒"
else
  bad "TC37-3 scheduleSave 防抖口径漂移"
fi
# TC37-4 镜像不变量：Library.persist 内存储写（upsertMemoJson）恒先于内存镜像更新（memos[idx] = it）
# ——桥回读读镜像，镜像只许跟随写成功，不许在消费方或提交方提前刷新。
PS37=$(awk '/^    func persist\(_ item: MemoItem\) \{/,/^    }/' "$LIBALL")
U37=$(echo "$PS37" | grep -nF 'upsertMemoJson' | head -1 | cut -d: -f1)
M37=$(echo "$PS37" | grep -nF 'memos[idx] = it' | head -1 | cut -d: -f1)
if [ -n "$U37" ] && [ -n "$M37" ] && [ "$U37" -lt "$M37" ]; then
  ok "TC37-4 persist 镜像随写（upsert 先于 memos 更新）"
else
  bad "TC37-4 persist 镜像不变量漂移"
fi

echo "[38] 桥实况调度（原 impl_bridge_live_keepalive 连接态长驻口径退役，改判 fix_live_activity_scheduling：起落只归实际调用 + 静默窗 5s 收口 + 启动清扫）"
# B38-1 桥形态在属性同文件内扩：LiveOpKind 有bridge 枚举、opDetail
# 静态短记字段在位（双目标同编同文件、类型全名不变）。
if census @f "$LIVEATTR" 'case bridge = "bridge"' P 'var opDetail: String = ""' P; then
  ok "B38-1 桥会话形态（kind=bridge + opDetail 短记）"
else
  bad "B38-1 桥会话属性形态缺失"
fi
# B38-2 复用单栈：Activity.request 只许在封装start 一处单式（ActivityContent 形态）——桥实况不许另起
# request；调度段经 start 的kind: .bridge 起、判据本体是调度纯核心
if census @f "$LIVEOPS" 'Activity.request(' =1 'kind: .bridge' P @f "$LACT" 'struct BridgeLiveScheduler' P; then
  ok "B38-2 桥实况复用 LiveOps 单栈（request 单点 + 调度纯核心）"
else
  bad "B38-2 桥实况另起实况栈或调度核心缺失"
fi
# B38-3 起落单点（改判 fix_live_activity_scheduling）：旧连接态收敛
# syncBridgeLive的定义/调用形态（syncBridgeLive(）全仓零残留（沿革注释提名不计）；起落只在三处——协
SEG38A=$(awk '/func setState/,/^    }/' "$BRIDGEALL")
SEG38B=$(awk '/func dispatch/,/let ctx/' "$BTOOLSALL")
if census @e SEG38A "$SEG38A" 'bridgeSessionEnded()' =1 @e SEG38B "$SEG38B" 'bridgeWorkBegan' =1 \
   'bridgeWorkEnded(' =1 \
   && [ "$(grep -c 'syncBridgeLive(' "$BRIDGEALL" "$LIVEOPS" | awk -F: '{s+=$2} END {print s}')" = 0 ]; then
  ok "B38-3 桥实况起落单点（终局收口 + 分发入出钩子 + 旧收敛零残留）"
else
  bad "B38-3 桥实况起落点漂移"
fi
# B38-4 成对量测面：驻留行（dur/socket/live）起表点 + 桥实况起（带触发工作名）/止（带原因）/不可用
# Diag 三行在位——无量测不宣称改善的证据面。改判沿革：止行旧式 end state=
if census @f "$BRIDGEALL" 'BRIDGE bg return dur=' P 'backgroundAt = Date()' P @f "$LIVEOPS" \
   'BRIDGE live start tool=' P 'BRIDGE live end reason=' P 'BRIDGE live unavailable' P; then
  ok "B38-4 驻留成对量测 + 桥实况起止 Diag 在位"
else
  bad "B38-4 桥实况量测 Diag 缺失"
fi
# B38-5 边界守恒：宽限到期不打桥实况 waiting（expireGrace 段含 bridgeLiveId 跳过）；
# 连通路径（connectNow→handleSocketDown 段）零MomentLiveOps 引用——连接不启动不续命实况、
SEG38C=$(awk '/private func expireGrace/,/^    }/' "$LIVEOPS")
SEG38D=$(awk '/private func connectNow/,/private func handleSocketDown/' "$BRIDGEALL")
if census @e SEG38C "$SEG38C" 'bridgeLiveId' '>=1' @e SEG38D "$SEG38D" 'MomentLiveOps' =0; then
  ok "B38-5 宽限跳过桥实况 + 连通路径零实况依赖"
else
  bad "B38-5 桥实况边界守恒漂移"
fi
# B38-6 呈现与文案：Widget 锁屏面读 opDetail（空则不呈现）；会话标题键五语齐备（键数守恒由 [9] 另锁
# 429）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  grep -q '"liveops.bridge_session"' "$f" || miss=1
done
if has 'opDetail' "$LIVEWIDGET" && [ "$miss" = 0 ]; then
  ok "B38-6 指纹短记呈现 + 会话标题键五语齐备"
else
  bad "B38-6 桥实况呈现面或语言键缺失"
fi


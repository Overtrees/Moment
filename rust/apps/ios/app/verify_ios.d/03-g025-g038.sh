# verify_ios 分段 03：组 [25] 至 [38]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[25] 桥内 UI 自检驱动（方案 plan_ui_selftest_driver.md）"
# 本组随 U 批分期生长：U0 地基条目（B25-U0-*）
# 先行；方案 §7.3 的 B25-1..9（注册表/锚点/夹具
# 卫生/禁区等）属 U1–U3，落码时按原编号补入本
# 组，此处留位注明，不预设空断言。
# B25-U0-1 在席注册表：定义在转场宿主文件；登
# 记点在 push/替换两处会话点、注销点在会话收口
# （endSession），且注销带会话令牌（防旧会话误
# 清新在席）。
if has 'final class EditorSeatRegistry' "$TRANS" \
   && has 'func seat(editor:' "$TRANS" \
   && has 'func unseat(token:' "$TRANS" \
   && [ "$(grep -c 'EditorSeatRegistry.shared.seat(' "$TRANS")" = 2 ] \
   && has 'EditorSeatRegistry.shared.unseat(' "$TRANS"; then
  ok "B25-U0-1 在席注册表在位（登记×2/令牌注销）"
else
  bad "B25-U0-1 在席注册表或会话点接线缺失"
fi
# B25-U0-2 导航通道：请求-应答两口（open/close）
# + 接线口 + 宿主关闭点（pop 回根）；打开走
# pushEditor 正规路径（通道内无第二呈现栈的字
# 面标志：popToRootViewController 只此关闭点）。
if has 'final class BridgeNavigationChannel' "$TRANS" \
   && has 'func wire(host:' "$TRANS" \
   && has 'func requestOpen(' "$TRANS" \
   && has 'func requestClose(' "$TRANS" \
   && has 'func dismissSeatedEditor(' "$TRANS" \
   && has 'popToRootViewController' "$TRANS" \
   && has 'kind: "open", onOpenMemo: openLinked' "$TRANS"; then
  ok "B25-U0-2 桥导航通道在位（open/close/接线/宿主关闭点）"
else
  bad "B25-U0-2 桥导航通道缺环"
fi
# B25-U0-3 根视图接线：ListView 探针点把宿主/库
# 交给通道（与 attach 同点位）。
if has 'BridgeNavigationChannel.shared.wire(' "$HOMEALL"; then
  ok "B25-U0-3 根视图通道接线在位"
else
  bad "B25-U0-3 根视图未接线导航通道"
fi
# B25-U0-4 拒绝口径五码齐全（通道内部码 + 错误
# 表既有码的字面都在 BridgeNavError 定义处）。
if has 'return "nav_unavailable"' "$TRANS" \
   && has 'return "read_only_mode"' "$TRANS" \
   && has 'return "memo_not_found"' "$TRANS" \
   && has 'return "memo_busy"' "$TRANS" \
   && has 'return "nav_timeout"' "$TRANS"; then
  ok "B25-U0-4 导航拒绝口径五码齐全"
else
  bad "B25-U0-4 导航拒绝口径缺码"
fi
# B25-U0-5 memo_busy 接线（U1 扩）：在席判定消
# 费点三处——块级两工具（删块/移块）+ 软删（在
# 席篇软删后编辑器落盘即复活，与块写同型，主
# 线裁定在席即拒不分脏净）；判定枚举在位且分
# 叉比对走规范哈希。恢复/永删不设守卫（待删集
# 与在席恒不相交，论证见 BTOOLS 的守卫注释）。
if [ "$(grep -c 'BridgeEditorSeat.seatedConflict(' "$BTOOLSALL")" = 3 ] \
   && has 'enum BridgeEditorSeat' "$BTOOLSALL" \
   && has 'static func isDiverged' "$BTOOLSALL" \
   && has '"memo_busy"' "$BTOOLSALL"; then
  ok "B25-U0-5 memo_busy 在席判定接线（删块/移块/软删三处）"
else
  bad "B25-U0-5 在席判定缺失或消费点不齐"
fi
# B25-U0-6 Diag 打点：注册/注销各一行、导航请
# 求/成功/拒绝各一行（与既有 BRIDGE 打点同风格，
# 主线经 diag_tail 判读）。
if has 'BRIDGE seat register memo=' "$TRANS" \
   && has 'BRIDGE seat unregister memo=' "$TRANS" \
   && has 'BRIDGE nav wire' "$TRANS" \
   && has 'BRIDGE nav request open memo=' "$TRANS" \
   && has 'BRIDGE nav open ok memo=' "$TRANS" \
   && has 'BRIDGE nav open rejected memo=' "$TRANS" \
   && has 'BRIDGE nav request close' "$TRANS" \
   && has 'BRIDGE nav close ok memo=' "$TRANS" \
   && has 'BRIDGE nav close rejected code=' "$TRANS"; then
  ok "B25-U0-6 导航/在席 Diag 打点齐全"
else
  bad "B25-U0-6 导航/在席 Diag 打点缺项"
fi
# B25-U0-7 在席类工具入册计数（U1 改写）：U0 期
# 的「未入册」边界已由 U1 正式入册取代——清单
# 内 editor_* 恰 6 件（M2 数据写 2 + 在席 4），
# 多一件少一件都是漂移。
if [ "$(grep -c '"editor_' "$BPROTO")" = 6 ]; then
  ok "B25-U0-7 在席工具已入册（清单 editor_* 恰 6 件）"
else
  bad "B25-U0-7 工具清单 editor_* 计数漂移"
fi
# ── U1 条目（方案 §7.3 的 B25-1..9）──
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEWALL")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEWALL")
ucode=$(grep -v '^[[:space:]]*//' "$UITESTALL")
# B25-1 文件与构建：驱动文件在位且进 build 三
# 名单（每遍名单 + 专属 .o + 链接行）；push_
# small 名单在本机仓外、存在时同查（tree 上由
# 构建本身兜底：名单漏名则文件不到、构建即红）。
PUSHSM=../../../../../tree-sync/push_small.py
pushok=1
if [ -f "$PUSHSM" ]; then
  for n in MomentBridgeUITest.swift TitleTextField.swift TitleTapCaret.swift; do
    grep -q "$n" "$PUSHSM" || pushok=0
  done
fi
if [ -f "$UITEST" ] && [ -f "$TFIELD" ] && [ -f "$TCARET" ] \
   && [ "$(grep -c 'MomentBridgeUITest.swift' "$SH")" -ge 3 ] \
   && has 'bridge_uitest.o' "$SH" && has 'title_field.o' "$SH" \
   && has 'title_caret.o' "$SH" && [ "$pushok" = 1 ]; then
  ok "B25-1 驱动三文件在位 + 构建/推送名单齐全"
else
  bad "B25-1 驱动文件或构建名单缺失"
fi
# B25-2 能力门：uiTestScopeTools 四件集合 + ops
# 门分支在分发器；uitest_run 在 twoStageTools。
uitestset=$(sed -n '/static let uiTestScopeTools/,/\]/p' "$BTOOLSALL" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort | tr '\n' ' ')
if [ "$uitestset" = "uitest_get_result uitest_list_surfaces uitest_measure uitest_run " ] \
   && has 'Self.uiTestScopeTools.contains(name)' "$BTOOLSALL" \
   && sed -n '/static let twoStageTools/,/\]/p' "$BTOOLSALL" | grep -q '"uitest_run"'; then
  ok "B25-2 驱动能力门（ops 集合 + 门分支 + 两段提交）"
else
  bad "B25-2 驱动能力门缺失"
fi
# B25-3 受限集排除：safeLimitedTools 字面量与
# uitest 四名交集为空（逐名查）。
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
# B25-4 单一来源：胶囊点按的记行字面在 HDR 段
# 内只此一份（入口定义处）；手势体只剩入口调
# 用；toggle/close 具名入口各一份且钮体调用。
if [ "$(echo "$HDR" | grep -c 'EDIT title focus via=capsule')" = 1 ] \
   && echo "$CAP" | grep -q 'activateTitleFromCapsule(' \
   && ! echo "$CAP" | grep -q 'onTapGesture' \
   && [ "$(echo "$HDR" | grep -c 'func toggleEditorMenu()')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'func closeEditor()')" = 1 ] \
   && echo "$HDR" | grep -q 'toggleEditorMenu()' \
   && echo "$HDR" | grep -q 'closeEditor()'; then
  ok "B25-4 具名入口单一来源（胶囊/菜单钮/关闭三处）"
else
  bad "B25-4 具名入口缺失或动作体仍内联"
fi
# B25-5 注册点齐全：UITestAnchor 定义在位；三
# 个注册 id 字面在位（胶囊/菜单面/编辑器面）。
# 沿革：拆分 B13 后三注册面随编辑器视图族
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has 'struct UITestAnchor' "$UITESTALL" \
   && has '"editor.titleCapsule"' "$EVIEWALL" \
   && has '"editor.menuPanel"' "$EVIEWALL" \
   && has '"editor.view"' "$EVIEWALL"; then
  ok "B25-5 驱动注册点齐全（锚点 + 三面）"
else
  bad "B25-5 注册点缺失"
fi
# B25-6 夹具守卫：登记集校验 + fixture_guard 回
# 码；清理链三件（softRemove + commitPending-
# Deletion + libraryHash 对账）与 hygiene_failed
# 回码字面在位。
if echo "$ucode" | grep -q 'fixture_guard' \
   && echo "$ucode" | grep -q 'softRemove' \
   && echo "$ucode" | grep -q 'commitPendingDeletion' \
   && echo "$ucode" | grep -q 'libraryHash' \
   && echo "$ucode" | grep -q 'hygiene_failed'; then
  ok "B25-6 夹具双标记守卫 + 清理链 + 卫生回码在位"
else
  bad "B25-6 夹具守卫/清理链缺失"
fi
# B25-7 禁区零触碰：驱动代码行零 UITouch/
# UIEvent(/performSelector/exportZip(；对
# Library 的写调用只许白名单三符号（create/
# softRemove/commitPendingDeletion），persist
# 只许夹具自篇（persist(fixture 形参锚）。
# 定名豁免（fix_adjudicate_0993_cells 附带格
# G3）：.deleteBlock( 仅许 undo 景 G3 步段内
# 恰 2 处——被测面即 EditorModel.deleteBlock
# 的删除同点撤销、无第二驱动路径可达（桥工
# 具删块走库路径且与在席编辑互斥）；作用面
# 限本景夹具在席编辑器（与 undo 步直调
# ed.undo() 同信任域），段外任一新增即红。
B257G3="$(awk '/static func revokeDeleteStep/,/^enum /' "$UITESTALL" | grep -v '^[[:space:]]*//')"
# 定名豁免扩围（0.9.98 组版改判）：media_content_
# convergence 景（[207]）删块步同信任域（本景夹
# 具在席编辑器、删块后封面派生跟随为其判读面），
# 段内恰 1 处；总量 2→3、段外任一新增仍红。
B257MEDIA="$(sed -n '/enum UITestScenarioMediaConvergence/,$p' "$UITESTALL" | grep -v '^[[:space:]]*//')"
if ! echo "$ucode" | grep -q 'UITouch' \
   && ! echo "$ucode" | grep -q 'UIEvent(' \
   && ! echo "$ucode" | grep -q 'performSelector' \
   && ! echo "$ucode" | grep -q 'exportZip(' \
   && ! echo "$ucode" | grep -qE '\.(deletePermanent|restoreDeleted|deleteCommitted|moveBlock)\(' \
   && [ "$(echo "$ucode" | grep -c '\.deleteBlock(')" = 3 ] \
   && [ "$(printf '%s' "$B257G3" | grep -c '\.deleteBlock(')" = 2 ] \
   && [ "$(printf '%s' "$B257MEDIA" | grep -c '\.deleteBlock(')" = 1 ] \
   && echo "$ucode" | grep -q '\.create()'; then
  ok "B25-7 驱动禁区零触碰（无事件注入/私有 API，写面白名单；G3 段内 deleteBlock 定名豁免恰 2 + 媒体收敛景段内恰 1）"
else
  bad "B25-7 驱动触碰禁区"
fi
# B25-8 打点齐全：UITEST 模板行（run begin/
# step/assert fail/fixture/hygiene/run end/
# restore failed）齐备。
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
# B25-9 并发门与检查序：四码在位；受理序在
# run() 函数段内查——前置门（read_only_mode/
# ops_disabled）必须在驱动受理调用（begin，
# 并发门在其内）之前。
runseg=$(awk '/static func run\(/,/static func getResult/' "$UITESTALL")
rpos=$(echo "$runseg" | grep -n 'read_only_mode' | head -1 | cut -d: -f1)
bpos=$(echo "$runseg" | grep -n 'UITestDriver.shared.begin(' | head -1 | cut -d: -f1)
if echo "$ucode" | grep -q 'device_busy' \
   && echo "$ucode" | grep -q 'driver_busy' \
   && echo "$ucode" | grep -q 'aborted_user_active' \
   && echo "$ucode" | grep -q 'restore_failed' \
   && echo "$runseg" | grep -q 'ops_disabled' \
   && [ -n "$rpos" ] && [ -n "$bpos" ] && [ "$rpos" -lt "$bpos" ]; then
  ok "B25-9 并发门四码 + 前置门先于并发门的检查序"
else
  bad "B25-9 并发门缺码或检查序不对"
fi
# B25-10 名集镜像（方案 §7.3 交叉引用）：B16-3
# 的逐名枚举集与 BPROTO 清单名集差集为空——防
# [16] 与 [25] 两组各说各话（四方口径的仓内半
# 边；中继侧由 B16-15 盯）。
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
# B25-U4a-1 场景目录查表：catalog 定义在位、
# begin() 走 Self.catalog 查表、七景名全注册
# （S1 + U4a 六景），无单景硬编码特判残留。
u4aok=1
for s in 'static let catalog' 'Self.catalog\[scenario\]' \
         'title_capsule_reedit' \
         'title_capsule_reedit_compact' \
         'title_caret_assert' 'title_commit_escape' \
         'done_capsule_cycle' 'md_dual_state' \
         'block_type_matrix'; do
  echo "$ucode" | grep -q "$s" || u4aok=0
done
if [ "$u4aok" = 1 ] \
   && ! echo "$ucode" | grep -q 'scenario == "title_capsule_reedit"'; then
  ok "B25-U4a-1 场景目录查表 + 七景全注册（无单景特判）"
else
  bad "B25-U4a-1 场景目录或注册名缺失"
fi
# B25-U4a-2 ctx 跨步存储：store 字段在位且六
# 景有消费点（blockIdByType/expectedCaret 等
# 键经 store 传递，非场景专属 ctx 字段）。
if echo "$ucode" | grep -q 'var store: \[String: Any\]' \
   && echo "$ucode" | grep -q 'store\["blockIdByType"\]' \
   && echo "$ucode" | grep -q 'store\["expectedCaret"\]'; then
  ok "B25-U4a-2 ctx 跨步存储在位且有消费点"
else
  bad "B25-U4a-2 ctx 跨步存储缺失"
fi
# B25-U4a-3 步证据前缀：步记录 Diag 过滤含
# SLASH /SCROLL 两前缀（U4a 新增证据面）。
if echo "$ucode" | grep -q '"SLASH "' \
   && echo "$ucode" | grep -q '"SCROLL "'; then
  ok "B25-U4a-3 步证据前缀含 SLASH/SCROLL"
else
  bad "B25-U4a-3 步证据前缀缺失"
fi
# B25-U4a-4 复原链清三位：restore 内斜杠/链
# 接表单/音乐输入三位置 nil（夹具编辑器限定）。
if echo "$ucode" | grep -q 'ed.slashBlockId = nil' \
   && echo "$ucode" | grep -q 'ed.linkFormBlockId = nil' \
   && echo "$ucode" | grep -q 'ed.focusMusicId = nil'; then
  ok "B25-U4a-4 复原链清斜杠/链接/音乐三位"
else
  bad "B25-U4a-4 复原链三位清理缺失"
fi
# B25-U4a-5 注册面扩展四处：doneCapsule/
# slashPanel 两新面 + scroll 滚动锚 +
# editor.view 的 dockCompact 读数。
# 沿革：拆分 B13 后五注册腿随编辑器视图族
# 迁 MomentEditorView.swift，改指 $EVIEW。
if grep -q '"editor.doneCapsule"' "$EVIEWALL" \
   && grep -q '"editor.slashPanel"' "$EVIEWALL" \
   && grep -q 'UITestScrollAnchor' "$EVIEWALL" \
   && grep -q '"dockCompact"' "$EVIEWALL" \
   && grep -q '"editor.scroll"' "$EVIEWALL"; then
  ok "B25-U4a-5 注册面扩展（完成胶囊/斜杠/滚动锚/坞态读）"
else
  bad "B25-U4a-5 注册面扩展缺处"
fi
# B25-U4a-6 待办勾选具名入口：EditorModel 定
# 义 toggleTodoChecked、勾选钮与驱动同呼此入
# 口（单一来源，防两处内联漂移）。
# 沿革：拆分 B13 后勾选钮调用点随 BlockRow
# 迁 MomentEditorView.swift，该腿改指
# $EVIEW（定义腿留 $SRC EditorModel）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if grep -q 'func toggleTodoChecked' "$EMODELALL" \
   && grep -q 'editor.toggleTodoChecked(block)' "$EVIEWALL" \
   && echo "$ucode" | grep -q 'toggleTodoChecked(todo)'; then
  ok "B25-U4a-6 toggleTodoChecked 具名入口三方同源"
else
  bad "B25-U4a-6 toggleTodoChecked 入口缺失或仍内联"
fi
# B25-U4a-7 EDT-09 现行口径：完成胶囊景断言
# 以键盘通知行（EDIT kb visible=）与三行序为
# 准（fix_donecapsule_retract 后机制），驱动内
# 无 safeArea 派生键盘的旧口径字面。
if echo "$ucode" | grep -q 'EDIT kb visible=1' \
   && echo "$ucode" | grep -q 'EDIT kb visible=0' \
   && echo "$ucode" | grep -q 'triple_ordered' \
   && ! echo "$ucode" | grep -q 'safeAreaInsets'; then
  ok "B25-U4a-7 完成胶囊景以 kb 通知行 + 三行序断言"
else
  bad "B25-U4a-7 完成胶囊断言口径漂移"
fi

# ── E3 条目（转换语义单点化，impl_conversion_e3.md；
# 场景本体 EDT-16/17 归 U4a，本组只锁落码构造）──
# B25-E3-1 改判（2026-12-05，fix_editor_md_
# dual_state，设计 §6.1，R51）：类型转换整面
# 退役——convertNodeType/clearTypeFields/
# convertSmartPrefix 于模型全集零残留（负对
# 照）；MD 语法项改走 forge 单点：forgeMd 定
# 义恰 1、executeSlash 段内调用恰 1（斜杠三
# 入口共用同一执行体）。原锁（转换单点 + 两
# 路径逐点点名）随机制退役整组改判，血统见
# docs/reports/fix_editor_md_dual_state_
# 20261205.md §六。
E3SEG_EXEC=$(awk '/func executeSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if [ "$(grep -c 'func forgeMd' "$EMODELALL")" = 1 ] \
  && [ "$(echo "$E3SEG_EXEC" | grep -c 'forgeMd(act, on:')" = 1 ] \
  && [ "$(grep -c 'convertNodeType' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'clearTypeFields' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'convertSmartPrefix' "$EMODELALL")" = 0 ]; then
  ok "B25-E3-1 forge 单点在位 + 转换路零残留（双态改判）"
else
  bad "B25-E3-1 forge 单点缺失或转换路残留"
fi

# B25-E3-2 变体保留负查（M-04）：全文件不得再
# 有 calloutType 赋值写点（旧斜杠恒写 note 已删；
# 读取面 calloutVariant 不在此列）。
if [ "$(grep -c '\["calloutType"\] =' "$SRC")" = 0 ]; then
  ok "B25-E3-2 calloutType 零写点（重转变体保留）"
else
  bad "B25-E3-2 calloutType 出现写点（变体可能被抹）"
fi
# B25-E3-3 整表互换（F-04）：互换早路注释锚位
# 于 promoteListItem 调用之前（顺序即语义：先
# 判互换、才升格），且早路内含 start 清除。
swappos=$(grep -n '整表换型（F-04' "$EMODELALL" | head -1 | cut -d: -f1)
prompos=$(grep -n 'promoteListItem(list: list, item: target)' "$EMODELALL" | head -1 | cut -d: -f1)
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ -n "$swappos" ] && [ -n "$prompos" ] && [ "$swappos" -lt "$prompos" ] \
  && grep -q 'op_convert Item 臂' "$EMODELALL"; then
  ok "B25-E3-3 列表互换整表换型早路在升格之前"
else
  bad "B25-E3-3 整表互换早路缺失或顺序漂移"
fi
# B25-E3-4 start 传递（F-05）：exitListItem 尾
# 表传递恰 2 处、mergeListItemBackward 首项摘
# 除递增恰 3 处；三个 start 助手定义各 1。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'setListStart(nl, listStart(of: list)' "$EMODELALL")" = 2 ] \
  && [ "$(grep -c 'shiftListStart(list, by: 1)' "$EMODELALL")" = 3 ] \
  && [ "$(grep -c 'func listStart(of' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'func setListStart' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'func shiftListStart' "$EMODELALL")" = 1 ]; then
  ok "B25-E3-4 start 传递两处 + 首项递增三处齐全"
else
  bad "B25-E3-4 start 传递/递增计数漂移"
fi
# B25-E3-5 改判（2026-12-05，fix_editor_md_
# dual_state，R51）：逐行拆项助手随转换路退
# 役收敛——stripMdLineRuns/runsSplitByLine 定
# 义各 1（forge 行集单点在位）；listLineRuns/
# joinedLineRuns/ensureTrailingEmptyPara 随
# 其唯一消费方（convert 臂）整段退役、零残
# 留（负对照）。原锁的尾随空段计数腿与列表
# case 腿随机制退役摘除，血统见设计 §6.1。
# 再改判（2026-12-05，audit_md_menu_census_
# 20261205，R51）：stripMdLineRuns 随混合块
# 缺陷族整替退役（只认五种纯 kind + 只取首
# 块，围栏尾随/嵌套项/rich 块三路丢内容或
# 漏骨架）——新单点 stripMdContent（全树走
# 查）定义恰 1、旧名与 mdTaskChecks 零残留
# （负对照）；runsSplitByLine 仍为
# materializeMdTrails 消费、定义恰 1 不动。
if [ "$(grep -c 'func stripMdContent' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'stripMdLineRuns' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'mdTaskChecks' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'func runsSplitByLine' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'listLineRuns' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'joinedLineRuns' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'ensureTrailingEmptyPara' "$EMODELALL")" = 0 ]; then
  ok "B25-E3-5 strip 全树走查单点在位 + 旧行集助手零残留（普查改判）"
else
  bad "B25-E3-5 行集助手漂移或退役残留"
fi
# B25-E3-6 改判（2026-12-05，fix_editor_md_
# dual_state，R51）：callout 尾随空段命题随
# 转换路整面退役删除——convert("callout")
# 写点零残留即本锁全义（forge callout 不补
# 尾随段，续写走 below 落点，md_dual_state
# 景覆盖）；原顶层守卫接入锁随机制退役。
if [ "$(grep -c 'convert("callout")' "$EMODELALL")" = 0 ]; then
  ok "B25-E3-6 callout 转换写点零残留（双态改判）"
else
  bad "B25-E3-6 callout 转换写点残留"
fi

# B25-11 UITest 目录普查（偿还批四 C-4，audit_
# patch_debt §九.4）：catalog 二十九景名集与
# 登记期望恒等（期望出处：plan_selftest_
# coverage 矩阵 §6 + U4a/U2/U3/U5 各批报告
# + 0.9.66 两景定案报告 + EDT-63（fix_native_
# gallery_batch）+ EDT-62（fix_image_card_
# skeleton_flash）+ EDT-65（fix_image_area_
# tap_matrix）+ EDT-66 两景（fix_card_edit_
# chrome_lifecycle，0.9.71 组版改号）+
# fix_avatar_longpress_dead 增 avatar_
# longpress_gate 景 +
# fix_math_render_chain 增 math_render_
# roundtrip 景（EDT-21 呈现面）+
# fix_math_capture_device 增 math_capture_
# probe 景（EDT-21 捕获分判），写于
# fix_cover_bucket 增 cover_bucket_direct
# 景（EDT-68）+
# fix_bg_transition_flash 增 bg_transition_
# flash 景（过渡帧级判读），写于
# feat_seed_placeholder_coverage 增 seed_
# placeholder_roundtrip 景（种子占位文可
# 执行覆盖），写于
# fix_editor_hashtag_pill（HT236）增
# hashtag_pill_roundtrip 景（正文行内标
# 签胶囊真实输入路径）+
# fix_editor_tap_session（TF239 续）增
# editor_body_tap_focus 景（正文点按落
# 焦识别器同一入口全链）+
# fix_bg_sheet_remove_stale_r2 增 bg_
# sheet_remove_refresh 景（底表移除同
# 拍翻支判读），写于
# 本断言内、独立于被测代码）；
# 每景 steps 引用的构造器 enum 段内须真构造
# ≥1 步且 ≥1 条断言追加——B25-U4a-1/B68 组只
# 逐名查注册在位，景体空转（steps 返回 [] 或
# 断言被摘空）全绿，本条逐景点名普查；构造器
# enum 定义集与 catalog 引用集双向恒等。
# audit_md_menu_census_20261205 增 md_dual_
# state_cycles 景（EDT-20 逐项循环），want
# 集 41→42 同步改判（R51）。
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
    "enter_split",
    "block_type_matrix",
    "undo_redo_roundtrip", "image_block_seated_load",
    "gallery_items_follow", "gallery_add_append",
    "drag_pickup_statemachine",
    "drag_cross_column",
    "home_search_cycle", "home_surface_roundtrip",
    "home_card_tags",
    "home_card_tagonly",
    "home_list_actions", "home_row_delete_sync",
    "image_page_open",
    "image_page_open_cards",
    "image_reentry_cache_direct",
    "image_bigset_pin_direct",
    "cover_bucket_direct",
    "image_area_tap_matrix",
    "card_edit_chrome_lifecycle",
    "card_edit_chrome_gallery",
    "avatar_longpress_gate",
    "settings_surface_roundtrip",
    "seed_placeholder_roundtrip",
    "media_content_convergence",
    "math_render_roundtrip",
    "math_capture_probe",
    "bg_transition_flash",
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
# T26-1 字段常驻 representable：TitleTextField
# 定义在位（UIViewRepresentable + Coordinator
# 三委托）；CAP 段 SwiftUI 原生 TextField 零残
# 留（T24-1 同口径，此处盯定义侧）。
if has 'struct TitleTextField: UIViewRepresentable' "$TFIELD" \
   && has 'func makeCoordinator' "$TFIELD" \
   && has 'textFieldDidBeginEditing' "$TFIELD" \
   && has 'textFieldDidEndEditing' "$TFIELD"; then
  ok "T26-1 标题字段 representable + Coordinator 委托在位"
else
  bad "T26-1 representable 结构缺失"
fi
# T26-2 焦点单一真相：状态位在 TitleFieldControl
# （@Published focused）；HDR 段 @FocusState 零
# 残留、titleFocused 只剩只读别名定义一处。
if has 'final class TitleFieldControl' "$TFIELD" \
   && has '@Published var focused' "$TFIELD" \
   && ! echo "$HDR" | grep -q '@FocusState private' \
   && echo "$HDR" | grep -q 'private var titleFocused: Bool {'; then
  ok "T26-2 焦点单一真相在 control（别名只读、@FocusState 退场）"
else
  bad "T26-2 焦点真相分裂或旧状态位残留"
fi
# T26-3 入口签名冻结 + 行序：activateTitleFrom-
# Capsule(atX:) 定义在位；入口内 pendingCaret
# 赋值行必须在 focused=true 行之前（先定格后
# 置焦，方案 P5）。
# 取段沿革：拆分 B13 后入口本体随 Editor-
# HeaderView 迁 MomentEditorView.swift，
# ent 取段改指 $EVIEW（锁内容不变）。
ent=$(awk '/func activateTitleFromCapsule/,/^}/' "$EVIEWALL")
ppos=$(echo "$ent" | grep -n 'pendingCaret = ' | head -1 | cut -d: -f1)
fpos=$(echo "$ent" | grep -n 'titleControl.focused = true' | head -1 | cut -d: -f1)
if echo "$HDR" | grep -q 'func activateTitleFromCapsule(' \
   && echo "$ent" | grep -q 'atX: CGFloat?' \
   && [ -n "$ppos" ] && [ -n "$fpos" ] && [ "$ppos" -lt "$fpos" ]; then
  ok "T26-3 落点入口签名冻结 + 记号先于置焦的行序"
else
  bad "T26-3 入口签名漂移或行序反转"
fi
# T26-4 纯函数文件纪律：TitleTapCaret 只 import
# Foundation；两函数签名在位；数值断言主文件在
# 位（tree swiftc 独立编译真跑，见 impl 报告）。
if [ "$(grep -c '^import' "$TCARET")" = 1 ] \
   && has 'import Foundation' "$TCARET" \
   && has 'static func caretScalarIndex(' "$TCARET" \
   && has 'static func utf16Offset(' "$TCARET" \
   && [ -f tests/title_tap_caret_main.swift ]; then
  ok "T26-4 落点纯函数 Foundation-only + 断言主文件在位"
else
  bad "T26-4 纯函数纪律破坏"
fi
# T26-5 落定后只施加：Coordinator 施加点在位
# （didBegin 后一拍 + 回读比对 + 不符记 error
# 行）；updateUIView 编辑期禁反写锚（组字/编
# 辑中不回写 field.text 的守卫行）。
if has 'title caret readback ' "$TFIELD" \
   && has 'mismatch want=' "$TFIELD" \
   && has 'title caret -> ' "$TFIELD" \
   && has 'markedTextRange' "$TFIELD"; then
  ok "T26-5 落点施加 + 回读比对 + 组字守卫在位"
else
  bad "T26-5 落点施加链缺失"
fi
# T26-6 量测同源：titlePrefixWidths 在位且段内
# 粗体量测口径多处同源（capsuleWidth 与本量测
# 同为 14 粗体 + kern -0.2，P2 耦合钉子在函
# 数注释）。改判注（feat_font_weight_system_
# two_grade，2026-11-29）：原锁 14 semibold，
# 字重两档改判后标题归粗体、量测与呈现同源
# 关系不变，锁面随改判为 weight: .bold。
if [ "$(echo "$HDR" | grep -c 'weight: .bold')" -ge 2 ] \
   && echo "$HDR" | grep -q 'func titlePrefixWidths'; then
  ok "T26-6 前缀宽量测与呈现属性同源"
else
  bad "T26-6 量测口径漂移"
fi
# T26-7 驱动可调：胶囊注册动作 tap 指向同一入
# 口（atX 透传），S1 经注册表调入口而非另开路
# 径——CAP 段注册块内 activateTitleFromCapsule
# 调用在位（与 T24-2 的手势调用合计 ≥2 处）。
if [ "$(echo "$CAP" | grep -c 'activateTitleFromCapsule(')" -ge 2 ]; then
  ok "T26-7 胶囊入口双消费者（手势 + 驱动注册）在位"
else
  bad "T26-7 驱动未共用胶囊入口"
fi
# T26-8 字段尺寸契约（0.9.56 竖排渲染异常根
# 治，fix_title_vertical_render.md）：represen-
# table 必须自带 sizeThatFits——宽只认提议
# （proposal.width 在位）、高只认字段自身量
# 测（函数段内 proposal.height 零出现 = 纵向
# 提议不采）。缺此契约时字段按缺省口径成为
# 纵向灵活视图：胶囊 VStack 总高 66 内，竖
# 排灵活行吞掉全部余高、meta 行被顶到胶囊
# 底边（横排单行无第二行可挤、故独竖排异
# 常）。旧 [24]/[26] 条目只锁结构在位（字段
# 常驻/覆盖层/落点算式），锁不住「缺失的方
# 法」这一类缺席缺陷，故本条专锁契约本身。
TFIT=$(awk '/func sizeThatFits/{f=1} f{print} f&&/^    }$/{exit}' "$TFIELD")
if [ -n "$TFIT" ] \
   && echo "$TFIT" | grep -q 'proposal.width' \
   && echo "$TFIT" | grep -q 'sizeThatFits(CGSize(' \
   && ! echo "$TFIT" | grep -q 'proposal.height'; then
  ok "T26-8 字段尺寸契约在位（宽随提议、高为字段自身量测）"
else
  bad "T26-8 representable 尺寸契约缺失（纵向灵活回潮）"
fi
# T26-9 呈现对账锚（占位色）：旧 SwiftUI 字段
# 占位走系统占位色；representable 的 attrib-
# utedPlaceholder 须同色（UIColor.placeholder-
# Text 在位）——初版误填正文主色，空标题时
# 「无标题」呈正文强度（呈现参数漏复刻）。
if has 'UIColor.placeholderText' "$TFIELD" \
   && has 'attributedPlaceholder' "$TFIELD"; then
  ok "T26-9 占位色与旧字段同源（系统占位色）"
else
  bad "T26-9 占位色漏复刻（主色冒充占位色）"
fi

echo "[27] 桥场景库 M3a（方案 plan_bridge_m3.md，定案 impl_bridge_m3a.md）"
# B27-1 文件与构建：场景文件在位且进 build 三
# 名单（每遍名单 + 专属 .o + 链接行）；push_
# small 名单在本机仓外、存在时同查（同 B25-1
# 口径）。
scenpush=1
if [ -f "$PUSHSM" ]; then
  grep -q "MomentBridgeScenarios.swift" "$PUSHSM" || scenpush=0
fi
if [ -f "$BSCENALL" ] \
   && [ "$(grep -c 'MomentBridgeScenarios.swift' "$SH")" -ge 19 ] \
   && has 'bridge_scenarios.o' "$SH" \
   && [ "$scenpush" = 1 ]; then
  ok "B27-1 场景文件在位、构建名单/primary 遍/链接行 + 传输名单齐全"
else
  bad "B27-1 场景文件缺失或构建/传输名单不全"
fi
# B27-2 注册表与清单：十八景 id 在注册表逐个
# 在位（M3a 四 + M3b 四 + 快照线回归景二 +
# M3c 运维三 + 连删压测景一 + 附件回收景一 +
# 回收页全环景一，计数与注册表条目数一致口
# 径，方案 §7；基数改判沿革：回归景 snapshot_pending_
# window_restore 随 fix_snapshot_restore_
# domains 入册 8→9；snapshot_deleted_rows_
# restore 随 fix_snapshot_zip_domain 入册
# 9→10；M3c 三景随 feat_bridge_m3c 入册
# 10→13；连删压测景 delete_burst_roundtrip
# 随 fix_consecutive_delete_crash 入册
# 13→14；附件回收景 attachment_gc_
# roundtrip 随 fix_orphan_attachment_gc
# 入册 14→15；回收页全环景 recycle_bin_
# roundtrip 随 feat_recycle_bin 入册
# 15→16（0.9.81 合流并集）；bg_apply_
# instant 随 fix_bg_apply_instant 入册
# 16→17（0.9.88）；home_scroll_perf 随
# fix_home_scroll_perf 入册 17→18
# （0.9.89 合流并集）；weather_lang_
# roundtrip 随 [204] fix_native_weather_
# lang_coverage 入册 18→19（0.9.98 组版）；
# persist_snapshot_isolation 随 fix_
# persist_premutation_leak 入册 19→20；
# multiselect_export / multiselect_
# delete 随 impl_list_multiselect 入册
# 20→22；editor_selection_crossline 随
# fix_editor_crossline_selection 入册
# 22→23；场景三件 + 量测件在 BPROTO 清
# 单（逐名由 B16-3 守，本条查注册表侧）。
regok=1
for s in drag_trace_review weather_settings_flow \
         ops_convergence language_roundtrip \
         delete_restore_roundtrip \
         delete_burst_roundtrip \
         attachment_gc_roundtrip \
         recycle_bin_roundtrip \
         drag_semantic_reorder create_transition \
         bg_apply_instant \
         snapshot_restore_drill \
         snapshot_pending_window_restore \
         snapshot_deleted_rows_restore \
         safe_mode_drill ops_command_drill \
         cache_clear_drill home_scroll_perf \
         weather_lang_roundtrip \
         persist_snapshot_isolation \
         multiselect_export \
         multiselect_delete \
         editor_selection_crossline; do
  grep -q "\"$s\"" "$BSCENALL" || regok=0
done
if [ "$regok" = 1 ] \
   && [ "$(grep -c 'BridgeScenarioDescriptor(' "$BSCENALL")" = 23 ]; then
  ok "B27-2 场景注册表二十三景齐全（M3a 四 + M3b 四 + 回归景二 + M3c 三 + 连删压测一 + 附件回收一 + 回收全环一 + 背景即时一 + 性能量测一 + 天气语言一 + 落盘隔离一 + 多选导出一 + 多选删除一 + 跨行选择一；0.9.89 合流并集改判 17→18、0.9.98 随 [204] weather_lang_roundtrip 入册 18→19、随 fix_persist_premutation_leak 入册 19→20、本批随 impl_list_multiselect 入册 20→22、随 fix_editor_crossline_selection 入册 22→23）"
else
  bad "B27-2 场景注册表缺景或条目数漂移"
fi
# B27-3 场景门：分发器声明制验足（注册表解析 +
# 参数面校验 + scope_denied 点名缺层）与场级两
# 段条件（containsHighRisk 才入两段）在位；引
# 擎互斥回 run_conflict。
if has 'BridgeScenarioRegistry' "$BTOOLSALL" \
   && has 'validateParams' "$BTOOLSALL" \
   && has 'if let layer = missing.first' "$BTOOLSALL" \
   && has 'scenarioDesc?.containsHighRisk' "$BTOOLSALL" \
   && has 'code: "run_conflict"' "$BSCENALL"; then
  ok "B27-3 场景声明制门（验足点名 + 参数面 + 场级两段条件 + run_conflict）"
else
  bad "B27-3 场景门机制缺失"
fi
# B27-4 正文红线（本组核心，方案 §5.3）：正文
# 级四件名在 BSCEN 与 BPROTO 的代码行零出现
# （注释提及不算，同 B16-3 口径——评审落地前
# 此断言不得删改，改判须连同桥方案 §12.1 结
# 论一并修订并在落码报告注明）；场景参数声明
# 零 text/blocks/runs 键；证据组装零 notesGet
# 正文回读符号。
scencode=$(grep -v '^[[:space:]]*//' "$BSCENALL" "$BPROTO")
redok=1
for t in notes_create editor_insert_block \
         editor_update_block editor_set_block_type; do
  echo "$scencode" | grep -q "\"$t\"" && redok=0
done
if [ "$redok" = 1 ] \
   && ! grep -qE 'key: "(text|blocks|runs)"' "$BSCENALL" \
   && ! grep -q 'notesGet' "$BSCENALL"; then
  ok "B27-4 正文红线（四件零注册/零引用 + 参数表零正文键 + 证据零正文回读）"
else
  bad "B27-4 正文红线被破（四件混入/参数表含正文键/证据回读正文）"
fi
# B27-5 journal 与卫生：journal 落点/状态枚举
# （含 awaiting_manual_reopen）/7 天过期/单会
# 话景 libraryHash 对账与 hygiene_failed 降格
# 在位。
if has 'bridge-scenarios' "$BSCENALL" \
   && has 'runs.json' "$BSCENALL" \
   && has 'awaiting_manual_reopen' "$BSCENALL" \
   && has '86_400_000' "$BSCENALL" \
   && has 'code = "hygiene_failed"' "$BSCENALL" \
   && has 'libraryHash()' "$BSCENALL"; then
  ok "B27-5 journal 落盘/保留/过期 + 卫生对账降格在位"
else
  bad "B27-5 journal/卫生机制缺失"
fi
# B27-6 快照纪律：场景写步经 BridgeWriteSupport
# 快照入口；BSCEN 内 exportZip( 零出现（同
# B16-12 口径，不污染备份新鲜度）。
if has 'BridgeWriteSupport.shared' "$BSCENALL" \
   && has 'ensureSnapshot' "$BSCENALL" \
   && ! grep -q 'exportZip(' "$BSCENALL"; then
  ok "B27-6 场景快照纪律（写前快照入口 + 零 exportZip）"
else
  bad "B27-6 快照纪律缺失或混入 exportZip"
fi
# B27-7 受限集排除：safeLimitedTools 与场景三
# 名 + 量测名交集为空（安全模式下场景面全拒，
# 方案 §5.4）。
SL27=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL")
if ! echo "$SL27" | grep -qE 'scenarios_|metrics_create_settle'; then
  ok "B27-7 安全模式受限集不收场景/量测四件"
else
  bad "B27-7 场景/量测工具混入受限集"
fi
# B27-8 续跑双钩子与打点：启动扫描（协调器
# start 尾 resumePendingRuns via=boot）+ 模式
# 翻转通知（try_normal 内 noteModeFlippedTo
# Normal）在位；SCENARIO 打点模板齐备；共用互
# 斥单锁在驱动核（tryClaimExternalRun）。
if has 'resumePendingRuns(' "$BRIDGEALL" \
   && has 'via: "boot")' "$BRIDGEALL" \
   && has 'noteModeFlippedToNormal' "$BOPSALL" \
   && has 'tryClaimExternalRun' "$UITESTALL" \
   && has 'SCENARIO run begin' "$BSCENALL" \
   && has 'SCENARIO step' "$BSCENALL" \
   && has 'SCENARIO suspend' "$BSCENALL" \
   && has 'SCENARIO resume' "$BSCENALL" \
   && has 'SCENARIO hygiene' "$BSCENALL" \
   && has 'SCENARIO run end' "$BSCENALL"; then
  ok "B27-8 续跑双钩子（boot/modeflip）+ SCENARIO 打点 + 共用互斥单锁"
else
  bad "B27-8 续跑钩子/打点/互斥缺失"
fi
# B27-9 描述符完整性：每条目含 requiredScopes
# 与 grades 声明（结构扫描：条目构造点逐个含
# 两字段名——注册表 4 条目 + 结构定义/字典面/
# 可用性计算合计 ≥7 处 requiredScopes、grades
# ≥6 处）。
if [ "$(grep -c 'requiredScopes' "$BSCENALL")" -ge 7 ] \
   && [ "$(grep -c 'grades' "$BSCENALL")" -ge 6 ]; then
  ok "B27-9 描述符完整性（requiredScopes/grades 逐条目声明）"
else
  bad "B27-9 描述符字段声明不全"
fi
# B27-10 注册↔分发恒等（偿还批四 C-4，audit_
# patch_debt §九.4）：注册表描述符 id 集与步表
# 分发（mainSteps）case 集双向恒等——描述符有
# 而分发无的景会以空步表「跑通」（mainSteps 对
# 未知 id 返回 []），B27-2 的逐名在位 + 条目计
# 数对此全绿，本条补派生恒等；跨重启景（phases
# = crossRestart）的 resumeSteps case 集须恰与
# 描述符 phases 声明集恒等（多/漏一条皆红）。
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
# B27-11 景体非空转普查（C-4 同批）：每个步表
# 构造器（被 main/resume 分发引用的 *Steps 函
# 数）段内须真构造 ≥1 步且 ≥1 条断言——景名登
# 记在册但步体空转/断言被摘空，B27-2/B67-1 的
# 在位口径全绿，本条逐景点名普查；构造器定义
# 集与分发引用集双向恒等（定义了没人分发、或
# 分发了无定义皆红）。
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
# CW/DOCKDEF 取段沿革：拆分 B13 后 capsule-
# Width 与 dockCompact 随 EditorHeaderView
# 迁 MomentEditorView.swift，两取段改指
# $EVIEW（段内容不变）。
CW=$(awk '/^private var capsuleWidth/,/^\/\/\/ meta/' "$EVIEWALL")
DOCKDEF=$(awk '/private var dockCompact: Bool \{/{f=1} f{print} f&&/^    \}$/{exit}' "$EVIEWALL")
# F28-1 锁存单一来源：坞分支 = 会话中读锁存、非
# 会话读实时；分支定义本身不直读 scrollY（实时
# 读数只在 liveDockCompact 一处）；旧活公式（阈
# 值与焦点同行）零残留；锁存载体（Observable-
# Object + @StateObject，本工具链无 @State）位。
if echo "$DOCKDEF" | grep -qF 'titleFocused ? dockSession.latchedCompact : liveDockCompact' \
   && ! echo "$DOCKDEF" | grep -q 'scrollY' \
   && [ "$(echo "$HDR" | grep -cF 'scroll.scrollY > 30 &&')" = 0 ] \
   && echo "$HDR" | grep -qF 'final class DockSession: ObservableObject' \
   && echo "$HDR" | grep -qF '@StateObject private var dockSession'; then
  ok "F28-1 坞分支会话锁存单点派生（旧活公式零残留）"
else
  bad "F28-1 坞分支仍为活公式或锁存缺失"
fi
# F28-2 同步三点在位：onAppear 初值、滚动变化
# （非会话守卫下）、失焦归位——锁存的实时赋值
# 恰三处，会话开始那一刻锁存必等于当刻实时值。
if echo "$HDR" | grep -qF '.onAppear { dockSession.latchedCompact = liveDockCompact }' \
   && echo "$HDR" | grep -qF 'if !titleFocused' \
   && [ "$(echo "$HDR" | grep -cF 'dockSession.latchedCompact = liveDockCompact')" = 3 ]; then
  ok "F28-2 锁存同步三点在位（出现/滚动/失焦）"
else
  bad "F28-2 锁存同步点缺失或多出"
fi
# F28-3 写者封闭：锁存的全部写点恰为同步三处
# （经 dockSession.latchedCompact 之名赋值计
# 数 = 3；类内初值不经此名）；会话期内无其他
# 写者（翻转只许发生在非会话期由此封闭保证）。
if [ "$(echo "$HDR" | grep -cF 'dockSession.latchedCompact =')" = 3 ]; then
  ok "F28-3 锁存写者封闭（同步三点，无会话期写者）"
else
  bad "F28-3 锁存出现未登记写者"
fi
# F28-4 面包屑在位：坞翻转逐次记行（带计数与
# 来源、计数自增恰一处）、标题会话结束记行——
# 下次同类问题仅凭 diag_tail 即可分辨翻转风暴
# 与单点冻住。
if echo "$HDR" | grep -qF 'EDIT dockflip compact=' \
   && [ "$(echo "$HDR" | grep -cF 'dockSession.flipCount += 1')" = 1 ] \
   && echo "$CAP" | grep -qF 'EDIT title session end'; then
  ok "F28-4 坞翻转/会话面包屑在位（计数 + 来源）"
else
  bad "F28-4 面包屑缺失"
fi
# F28-5 竖排路径与宽度口径零改动锚：两分支仍
# 各以 compact true/false 调同一 titleCapsule、
# meta 行仍按 compact 显隐；capsuleWidth 只消费
# 坞分支派生、不直读锁存/实时（宽与形同源）。
if echo "$HDR" | grep -qF 'titleCapsule(compact: true)' \
   && echo "$HDR" | grep -qF 'titleCapsule(compact: false)' \
   && echo "$CAP" | grep -qF 'if !compact {' \
   && ! echo "$CW" | grep -qE 'liveDockCompact|latchedCompact|dockSession'; then
  ok "F28-5 两分支/ meta 显隐/宽度同源零改动"
else
  bad "F28-5 竖排路径或宽度口径被波及"
fi

echo "[29] 编辑页完成面（改判 fix_native_123_verdicts_20261205 件 1：完成 ✓ 自页眉竖向胶囊（2026-11-27 规格）迁键盘附件条、胶囊展开退役、••• 回归纯圆钮；本组改锁完成单点/桥面/Diag 链，展开形态锁退役注血统。0.9.125 再改判（用户 2026-12-06 装机裁定）：✓ 改回页眉竖向胶囊原位、附件条整套退役、MD 内容回悬浮条——F29-1 展开形态锁恢复、悬浮条段完成勾负对照）"
HDR29=$(sed -n '/^struct EditorHeaderView/,$p' "$EHEADER")
# EXP29/FIN29 取段沿革：拆分 B13 后 done-
# Expanded 与 finishEditing 随 EditorHeader-
# View 迁 MomentEditorView.swift，两取段改
# 指 $EVIEW（段内容不变）。
# 123 改判：finishEditing 本体迁 EditorModel.
# finishEditingSession（当时的附件条文件、
# EVIEWALL 尾接），FIN29 改指新段；
# 125 改判：附件条退役、单点迁回 Header 段
# （EVIEWALL 内），FIN29 取段不变；ACC29 =
# 悬浮条段（Menus mdBarLayer 起）。
EXP29=$(awk '/private var doneExpanded/{f=1} f{print} f&&/^}$/{exit}' "$EVIEWALL")
FIN29=$(awk '/func finishEditingSession/{f=1} f{print} f&&/^    }$/{exit}' "$EVIEWALL")
ACC29=$(awk '/var mdBarLayer/{f=1} f{print}' "$EVIEWALL")
# ACC29BAR = 悬浮条呈现段（Menus mdBarLayer）：
# 0.9.125 负对照只查呈现段——完成单点定义在
# Header 段（合读序在本段之前）、不入本段。
# 沿革：123/124 期本段为 Accessory 文件的
# MdAccessoryBar 段，125 附件条退役后改指。
ACC29BAR=$ACC29
# GLY29 取段沿革：拆分 B7 后 CheckmarkGlyph
# 随令牌与玻璃族迁 MomentTokens.swift，改指
# $TOKENS（段内容不变）。
GLY29=$(awk '/struct CheckmarkGlyph/{f=1} f{print} f&&/^}$/{exit}' "$TOKENS")
# F29-1 改判（123 件 1）：尾随位只挂 moreMenu-
# Button 一处（HDR 内出现 2 次 = 调用点 + 定
# 义）、纯圆钮 46×46、玻璃半径 pill 在 HDR 内
# 恰 2 处（返回钮 + 本钮）；展开胶囊形态零残
# 留（负对照：moreCapsule/92 高字面消失）；
# 附件条在位（ACC29 含完成勾 + 两内容态）。
# F29-1 再改判（0.9.125，用户 2026-12-06）：
# 上形整替回 122 形态——尾随位挂 moreCapsule
# （HDR 内 2 次 = 调用点 + 定义）、展开高
# 46↔92 字面恢复、玻璃 pill 恰 2 处（返回钮
# + 胶囊容器）；悬浮条段完成勾负对照（呈现
# 段 finish 调用零残留、内容两态在位）。
if echo "$HDR29" | grep -qF 'private var moreCapsule' \
   && [ "$(echo "$HDR29" | grep -cF 'moreCapsule')" = 2 ] \
   && ! echo "$HDR29" | grep -qF 'moreMenuButton' \
   && echo "$HDR29" | grep -qF 'expanded ? 92 : 46' \
   && echo "$HDR29" | grep -qF 'width: 46, height: 46' \
   && [ "$(echo "$HDR29" | grep -cF 'glassControl(radius: Radius.pill)')" = 2 ] \
   && ! echo "$ACC29BAR" | grep -qF 'finishEditingSession()' \
   && echo "$ACC29" | grep -qF 'liveSelHasRange' \
   && echo "$ACC29" | grep -qF 'openSlashBrowse()'; then
  ok "F29-1 页眉竖向胶囊完成（展开形态恢复）+ 悬浮条只承 MD 内容"
else
  bad "F29-1 完成面结构不符（胶囊/附件条/残留）"
fi
# F29-2 触发源 = 键盘通知事实源（0.9.56 真机回
# 归根治，定案 fix_donecapsule_retract.md）：声
# 明恰一处、写点收敛 setKbVisible 一处、通知两
# 名各一处、旧 safeBottom 边沿喂入零残留、展开
# 派生仍以 ui.kbVisible 为首项。旧断言为何没拦
# 住：它只锁接线拓扑（一声明一写一派生），从不
# 问被测量的值语义——旧源 safeAreaInsets.bottom
# 是含设备安全区的量，静息 = 指示条 34 ≠ 0，
# sb > 0 在落下边沿永不回假，拓扑再单源也闩锁。
# 本条改锁「源的种类」：键盘可见性只许平台通知
# 喂入，任何几何量派生回潮即红。
# 沿革：拆分 B13 后 EditorUI 键盘设施随编
# 辑器视图族迁 MomentEditorView.swift，四
# 计数腿改指 $EVIEW、旧喂入零残留腿改判两
# 文件合计恒 0（同行算术和式、锁内容不变）。
if [ "$(grep -cF '@Published var kbVisible' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -cF 'keyboardWillShowNotification' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -cF 'keyboardWillHideNotification' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -cF 'kbVisible = visible' "$EVIEWALL")" = 1 ] \
   && [ "$(( $(grep -cF 'ui.kbVisible = kbVis' "$SRC") + $(grep -cF 'ui.kbVisible = kbVis' "$EVIEWALL") ))" = 0 ] \
   && echo "$EXP29" | grep -qF 'ui.kbVisible'; then
  ok "F29-2 键盘触发事实源（通知单点喂入、旧几何派生零残留）"
else
  bad "F29-2 键盘触发源不符（须通知单点、禁几何派生）"
fi
# F29-3 改判（123 件 1）：旧形态锁「附件栏零
# 出现」（胶囊时代的反面口径）——附件条现为
# 完成正路：锁安装单点（Accessory 文件内赋值
# 恰一、Header/Menus 无第二安装面）+ 旧三字
# 面（SwiftUI 键盘工具栏/文字完成钮）仍零。
if [ "$(grep -cF 'tv.inputAccessoryView = AccessoryHostView' MomentEditorAccessory.swift)" = 1 ] \
   && [ "$(grep -cF 'inputAccessoryView' MomentEditorHeader.swift)" = 0 ] \
   && [ "$(grep -cF 'inputAccessoryView' MomentEditorMenus.swift)" = 0 ] \
   && [ "$(grep -cF 'ToolbarItemGroup' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'Button("完成")' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'title: "完成"' "$SRC")" = 0 ]; then
  ok "F29-3 附件条安装单点 + 旧完成钮零残留"
else
  bad "F29-3 附件安装面或旧钮残留不符"
fi
# F29-4 勾形在位：CheckmarkGlyph 为纯 Path 折
# 线（三点 = move + 两段 addLine）、描边圆头在
# 使用点（线宽 2.8），且无 Text 形态的完成字样
# 被渲染（accessibilityLabel 不在此列）。
# 改指（0.9.125）：勾使用点随 ✓ 回页眉胶囊自
# ACC29 迁回 HDR29，本腿改指（锁内容不变）。
if echo "$GLY29" | grep -qF 'struct CheckmarkGlyph: Shape' \
   && echo "$GLY29" | grep -qF 'var p = Path()' \
   && [ "$(echo "$GLY29" | grep -cF 'addLine')" = 2 ] \
   && echo "$HDR29" | grep -qF 'lineWidth: 2.8, lineCap: .round' \
   && [ "$(grep -cF 'Text("完成")' "$SRC")" = 0 ]; then
  ok "F29-4 打勾矢量形在位（纯 Path、无文字形）"
else
  bad "F29-4 勾形缺失或混入文字"
fi
# F29-5 抑制矩阵：展开派生格齐全（菜单/导出/
# 底表/拖拽/拾起菜单任一在位即抑制）。
# 改判（2026-12-04，fix_menu_unify_formU，
# R51）：形态 U 后菜单单层单字段，原「块菜单」
# 抑制格随字段退役删除、矩阵六格改判五格（本
# 锁 PRES 净减 1 点，PD73 基线随之）。
if echo "$EXP29" | grep -qF '!ui.showMenu' \
   && echo "$EXP29" | grep -qF '!ui.showExport' \
   && echo "$EXP29" | grep -qF '!ui.showBgSheet' \
   && echo "$EXP29" | grep -qF 'editor.draggingId == nil' \
   && echo "$EXP29" | grep -qF 'editor.cardMenuBlockId == nil'; then
  ok "F29-5 展开抑制矩阵五格齐全"
else
  bad "F29-5 抑制格缺失"
fi
# F29-6 改判（123 件 1）：胶囊动效锚（高度
# 0.25/勾淡入 0.1）随展开机制退役摘除；余下
# 判据不变——Diag 两行（done 在 Accessory 段、
# expand/collapse 在 Header 段，EVIEWALL 合计
# 恰 2）；完成动作 = 全视图族唯一的 sendAction
# 辞焦（finishEditingSession 内），且不另做提交。
if [ "$(grep -cF 'EDIT donecapsule' "$EVIEWALL")" = 2 ] \
   && echo "$FIN29" | grep -qF 'sendAction(' \
   && echo "$FIN29" | grep -qF 'exitCardEdit(via: "done")' \
   && [ "$(grep -cF '#selector(UIResponder.resignFirstResponder)' "$EVIEWALL")" = 1 ] \
   && ! echo "$FIN29" | grep -qF 'commitTitle'; then
  ok "F29-6 Diag 两行/辞焦单路/完成单点在位"
else
  bad "F29-6 完成动作链不符"
fi
# F29-7 事实链可判读 + 喂入生命周期 + 派生全输
# 入基数：kbVisible 翻转 Diag 行恰一处（src=
# notify 带键盘高，桥侧可逐段判读）；通知观察
# token 四点（声明/两注册/ deinit 遍历注销）在
# 位、removeObserver 全文件恰一处（EditorUI
# deinit，防观察泄漏与第二注销点）；doneExpan
# ded 输入基数 = 首项 kbVisible + 五抑制格
# （合取 && 计数 4；五格字面由 F29-5 逐个锁，
# 本条锁基数——增删任一输入即红）。
# 沿革：拆分 B13 后三计数腿随 EditorUI 迁
# MomentEditorView.swift 改指 $EVIEW。
# 改判（2026-12-04，fix_menu_unify_formU，
# R51）：抑制格随形态 U 由六改五（菜单单字
# 段），&& 基数 5 改判 4（与 F29-5 同批）。
if [ "$(grep -cF 'EDIT kb visible=' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -cF 'kbTokens' "$EVIEWALL")" = 4 ] \
   && [ "$(grep -cF 'removeObserver' "$EVIEWALL")" = 1 ] \
   && [ "$(echo "$EXP29" | grep -cF '&&')" = 4 ]; then
  ok "F29-7 kb 翻转行/观察注销/派生基数在位"
else
  bad "F29-7 事实链判读面或派生基数不符"
fi

echo "[30] 首页搜索胶囊同源派生 + 内容布局对齐（定案 fix_home_search_layout.md）"
# 段尾锚沿革：拆分 B11 后 CompactTitle 随设
# 置族迁出，ListView 段尾锚改 @main（段内
# 容不变；EMP30/PFSEG_HOME/F30-25 同改）。
LV=$(awk '/^struct ListView: View \{/,0' "$HOMEALL")
# CAP30 改指（fix_home_scroll_perf）：搜索
# 胶囊随页眉抽 HomeFloatingHeader 迁
# $HHDR（订阅粒度根治），段改读新文件至
# 文件尾（胶囊为其末位成员）；锁值/判据
# 不变，字面随 FocusState.Binding 拼写改
# 判者见 F30-10/11/12 各注。
CAP30=$(awk '/private var searchCapsule/,0' "$HHDR")
GH30=$(awk '/func groupHeader/{f=1} f{print} f&&/^    \}$/{exit}' "$HOMEALL")
# GRIDH30 提取终点改锚（fix_home_grid_land-
# scape）：组头已移出 LazyVGrid、gridCellColumns
# 在首页网格退役，原终点锚失效；改以组内首个
# gridSublist 调用为界（组头块恒在其前）。
GRIDH30=$(awk '/Text\(group\.title\)/,/gridSublist\(group: group, kind: "img"/' "$HOMEALL")
AV30=$(awk '/^struct AvatarView/,/^extension Notification/' "$HOMEALL")
CT30=$(awk '/^struct CompactTitle/,/^struct ChromeView/' "$SETALL")
# F30-1 搜索胶囊单一真相 + 字段常驻：展开态由
# @FocusState 派生、旧 searchOpen 标志的代码残
# 留（声明/读写）零——注释中的历史记述不计；
# 字段恒在层级：分支条件不得是焦点本身（同事
# 务置焦 + 条件插入字段，焦点请求因目标缺席被
# 吞、FocusState 回滚、点按净效果为零——
# 0.9.56 真机实报，fix_search_tap_dead 改写本
# 条：原锁的「分支条件即焦点」正是病灶）。锁：
# CAP30 内焦点分支字面零出现、TextField 恰一处。
if echo "$LV" | grep -qF '@FocusState var searchFocused: Bool' \
   && ! echo "$CAP30" | grep -qF 'if searchFocused {' \
   && [ "$(echo "$CAP30" | grep -cF 'TextField(')" = 1 ] \
   && [ "$(grep -cE 'var searchOpen|nav\.searchOpen' "$SRC")" = 0 ]; then
  ok "F30-1 胶囊焦点单源派生 + 字段常驻（旧标志零残留）"
else
  bad "F30-1 胶囊开合结构漂移（独立标志/焦点分支/字段非常驻）"
fi
# F30-2 辞焦收敛路径齐全：字段焦点绑定 + 回车
# onSubmit 辞焦（src=submit）+ 清除钮辞焦
# （src=clear）+ 离开首页收敛点 resignSearch
# 无参调用全集（点名集版，补丁债偿还批三改
# 判，audit_patch_debt C-8）：旧式以 LV 段内
# 无参调用计数锁基数（沿革 4→8→13→11，每次
# 机制收口后改判）——「路径齐全」是集合命题
# 被表达成计数命题。改点名集普查：全文件
# resignSearch() 按段归名（离开首页收敛 4
# = 新建漏斗/打开漏斗/页眉头像/页眉紧凑标
# 题；动作辞焦 4 = 左滑 delete/pin + 网格菜
# 单 pin/delete；注册面同体 3 = tapAvatar +
# makeRowEntry pin/delete），与登记集恒等
# 且总数守恒——段内缺一、段外添一皆红（负
# 对照见 repay_patch_debt_3.md）。在席边界
# seat 带参调用由 F30-16 单独锁、不入本集。
# 改判（fix_home_scroll_perf）：页眉两点
# 随页眉抽子视图迁 $HHDR、辞焦经注入闭包
# onResignSearch 到达（调用字面改判），
# 接线点（ListView body 的闭包实参）新增
# 入册为第 12 点「header resign wiring」；
# 普查扩读两文件、点名集恒等口径不变。
# 改判（impl_list_multiselect）：memoRow
# 左滑两动作随行尾抽修饰器迁 MomentHome-
# MultiSelect.swift 的 MultiListRowTail，
# 辞焦同经注入闭包 onResignSearch 到达、
# memoRow 段内只剩接线点——接线点入册为
# 第 13 点「memoRow resign wiring」，两
# 动作改自修饰器段以 onResignSearch() +
# 后继动作点名入册（delete/pin 名不变）；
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
# 在上文 body 段以 header resign wiring
# 入册），点名集恒等口径不变。
hlines = open(sys.argv[2], encoding="utf-8").read().splitlines()
hcalls = [i for i, l in enumerate(hlines)
          if "onResignSearch()" in l
          and not l.strip().startswith("//")]
for i in hcalls:
    # 改判（impl_home_avatar_20261204）：头像点
    # 载体由裸 Button+AvatarView 改 HomeAvatar
    # Button（钮头行在调用行之前），窗改前 3 后
    # 6 行、字面随形改判，点名口径不变。
    fwd = "\n".join(hlines[max(0, i - 3):i + 6])
    if "HomeAvatarButton(size: 72)" in fwd:
        found["header avatar"] = i
    elif "CompactTitle(text:" in fwd:
        found["header compactTitle"] = i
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
a, b = find("private func squareCard"), find("private func squareTextCard")
for i in seg_calls(a, b):
    k = key_by_next(i, [("library.togglePin(memo)", "squareCard pin"),
                        ("library.softRemove(memo)", "squareCard delete")])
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
    else:
        found[f"UNNAMED@M{i + 1}"] = i
REGISTERED = {
    "home.view tapAvatar", "createAndOpen", "openMemo",
    "header avatar", "header compactTitle",
    "header resign wiring",
    "makeRowEntry pin", "makeRowEntry delete",
    "squareCard pin", "squareCard delete",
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
if echo "$CAP30" | grep -qF '.focused(searchFocused)' \
   && echo "$CAP30" | grep -qF 'searchCloseSrc = "submit"' \
   && echo "$CAP30" | grep -qF 'searchCloseSrc = "clear"' \
   && [ "$F30CODE" = 0 ]; then
  ok "F30-2 回车/清除/辞焦路径点名集齐全（13 点恒等）"
else
  bad "F30-2 辞焦路径缺失"
fi
# F30-3 键盘同源：窄屏 List 与宽屏 ScrollView
# 均交互式滚动收键盘（辞焦即胶囊回缩）；状态
# 迁移 Diag 两行在位（展开一行、回缩带 src）。
if [ "$(echo "$LV" | grep -cF '.scrollDismissesKeyboard(.interactively)')" = 2 ] \
   && echo "$LV" | grep -qF 'APP search capsule open' \
   && echo "$LV" | grep -qF 'APP search capsule close src='; then
  ok "F30-3 滚动收键盘双形态在位 + 迁移打点齐全"
else
  bad "F30-3 滚动收起或打点缺失"
fi
# F30-4 首卡顶距占位账：窄屏占位 132 + 行
# inset 3 = 首卡顶 135 = 头像底 79 + Web 间
# 距 56；网格占位 135（无行 inset、同账）；
# 页眉框 82 不动。
if echo "$LV" | grep -qF '.frame(height: 132)' \
   && echo "$LV" | grep -qF '.frame(height: 135)' \
   && grep -qF '.frame(height: 82)' "$HHDR"; then
  ok "F30-4 首卡顶距占位账（132/135、页眉 82；页眉框改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-4 顶占位值漂移"
fi
# F30-5 分组头合成距：bottom 3（与首卡 top 3
# 合成 Web 文字下 6）+ tracking 0.3 + upper-
# case；top 自 AUD-A-08 改判形参化（旧字面
# top: 25 锁作废、沿革 fix_home_header_gap_
# adaptive）：top 恒经 HomeHeaderMath.first-
# GroupTopInset 按紧邻行 bottom 反推（卡邻
# 居态算得 25、原 28/6 账不变），量测面见
# [57] HG57-2（锁量测值不锁本字面）。
if echo "$GH30" | grep -qF 'top: topInset, leading: 20' \
   && echo "$GH30" | grep -qF 'bottom: 3, trailing: 16' \
   && echo "$GH30" | grep -qF '.tracking(0.3)' \
   && echo "$GH30" | grep -qF '.textCase(.uppercase)' \
   && ! echo "$GH30" | grep -qF 'top: 25'; then
  ok "F30-5 分组头合成距（top 动态形参 + bottom 3）+ 字距/大写在位"
else
  bad "F30-5 分组头度量漂移"
fi
# F30-6 网格组头：glass-label 色 + 左距 2 +
# 负底距 −6（与网格 gap 14 合成距首卡 8）。
if echo "$GRIDH30" | grep -qF 'T.glassLabel' \
   && echo "$GRIDH30" | grep -qF '.padding(.leading, 2)' \
   && echo "$GRIDH30" | grep -qF '.padding(.bottom, -6)'; then
  ok "F30-6 网格组头色/左距/负底距在位"
else
  bad "F30-6 网格组头度量漂移"
fi
# F30-7 空状态度量双形态同值：纵距 56、说明
# lineSpacing 7 + maxWidth 280、动作钮横 22
# ——窄屏 emptyRow 与网格 gridEmpty 各一份
# （LV 段内计数各 2，任一形态回退即红）。
if [ "$(echo "$LV" | grep -cF '.padding(.vertical, 56)')" = 2 ] \
   && [ "$(echo "$LV" | grep -cF '.lineSpacing(7)')" = 2 ] \
   && [ "$(echo "$LV" | grep -cF 'maxWidth: 280')" = 2 ] \
   && [ "$(echo "$LV" | grep -cF '.padding(.horizontal, 22)')" = 2 ]; then
  ok "F30-7 空状态度量双形态同值（56/7/280/22）"
else
  bad "F30-7 空状态度量双形态分叉"
fi
# F30-8 标签 chip 体系：强调色令牌逐值在位；
# 行卡 chip 高 18、方卡 chip 高 20/18；三处
# chip 均走 glassLabelAccent。高承载改判
# （DT 韧性补批，impl_dt_home_resilience
# R-1）：Web 的 18/20 是行高本体，定高在
# AX 档纵向裁字——改 minHeight 承载（默认
# 档托底恒 18/20 逐值不变、AX 随字生长），
# 本锚字面随之改 minHeight 形，机制锁转
# DT36-8。
# （令牌值腿沿革：拆分 B7 后 glassLabelAccent
# 定义随令牌族迁 MomentTokens.swift，该腿
# 改指 $TOKENS。）
if grep -qF 'dyn(0x005BBB, 0x72B7FF)' "$TOKENS" \
   && [ "$(echo "$LV" | grep -cF 'T.glassLabelAccent')" = 3 ] \
   && [ "$(echo "$LV" | grep -cF '.frame(minHeight: small ? 18 : 20)')" = 2 ]; then
  ok "F30-8 chip 令牌/三处色/最小高（18·20/18）在位"
else
  bad "F30-8 chip 体系漂移"
fi
# F30-9 材质档：紧凑胶囊 overlay 档、搜索面
# 板 overlay 档（pill）。头像恐龙构图原在本
# 条的字面锁（size−8 底对齐）已改判——用户
# 2026-11-28 参考图定案改比例常数构图，机
# 制锁转 F30-24（数值复算、容差 ±0.02）。
if echo "$CT30" | grep -qF '.overlayCard(radius: Radius.panelS)' \
   && ! echo "$CT30" | grep -qF '.glassCard(radius: 20)' \
   && echo "$CAP30" | grep -qF '.overlayCard(radius: Radius.pill)'; then
  ok "F30-9 紧凑/搜索 overlay 档"
else
  bad "F30-9 材质档漂移"
fi
# F30-24 头像恐龙圆内构图（用户 2026-11-28
# 参考图定案，fix_avatar_dino_position）：
# 构图常数单点在位 + 旧 size−8 字面零残留 +
# 数值复算——描边外接框（viewBox 口径
# x 79…481 / y 59…471）占圆径 D 比例：宽
# 0.698 / 左距 0.191 / 顶距 0.337（各
# ±0.02）、底边越圆底（1.00–1.10，下巴/颈
# 部由圆裁切贴下缘）。圆框本体不在本锁面。
if echo "$AV30" | grep -qF 'DinoView(size: size * Self.dinoCanvasScale)' \
   && ! grep -qF 'DinoView(size: size - 8)' "$SRC" "$HOMEALL" \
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
  ok "F30-24 恐龙圆内构图（宽 .698/左 .191/顶 .337/底越圆裁切，±.02）"
else
  bad "F30-24 恐龙构图常数漂移或旧 size−8 残留"
fi
# F30-10 字段常驻机制（fix_search_tap_dead）：
# 字段宽由焦点派生（收起 0 / 展开 140）而非分
# 支插入；常驻层命中与焦点同源；置焦字面全仓
# 恰一处（具名入口内，见 F30-11）——任何第二
# 处直接置焦都会绕开 tap 打点与常驻前提。
if echo "$CAP30" | grep -qF '.frame(width: searchFocused.wrappedValue ? 140 : 0' \
   && echo "$CAP30" | grep -qF '.allowsHitTesting(searchFocused.wrappedValue)' \
   && [ "$(grep -cF 'searchFocused = true' "$HOMEALL")" = 1 ]; then
  ok "F30-10 字段常驻（宽派生/命中同源/置焦单点；字面随 Binding 拼写改判，fix_home_scroll_perf）"
else
  bad "F30-10 字段常驻机制漂移"
fi
# F30-11 点按具名入口：activateSearch 同一函数
# 体内先记 tap 行再置焦（到达与置焦同点，桥侧
# 三段定位：无 tap=命中未达、有 tap 无 open=
# 置焦未立）；触发层 Button 动作即此入口、按
# 压样式在位。
ACT30=$(awk '/func activateSearch\(\) \{/{f=1} f{print} f&&/^    \}$/{exit}' "$HOMEALL")
if echo "$ACT30" | grep -qF 'APP search capsule tap' \
   && echo "$ACT30" | grep -qF 'searchFocused = true' \
   && echo "$CAP30" | grep -qF 'onActivateSearch()' \
   && echo "$CAP30" | grep -qF '.buttonStyle(CardPressStyle())'; then
  ok "F30-11 点按具名入口（tap 打点 + 置焦同闭包 + 真 Button 触发层；触发层经注入闭包到达同一入口，fix_home_scroll_perf）"
else
  bad "F30-11 点按入口或打点缺失"
fi
# F30-12 字段层级结构锁：TextField 必须位于触
# 发层分支（if !searchFocused）之前的常驻层
# 内——F30-1 的字面锁之外的顺序锁，防字段日
# 后被挪进任一焦点键控分支而常驻前提静默破。
TF30L=$(echo "$CAP30" | grep -nF 'TextField(' | head -1 | cut -d: -f1)
TR30L=$(echo "$CAP30" | grep -nF 'if !searchFocused.wrappedValue {' | head -1 | cut -d: -f1)
if [ -n "$TF30L" ] && [ -n "$TR30L" ] && [ "$TF30L" -lt "$TR30L" ]; then
  ok "F30-12 字段居常驻层（触发分支之前）"
else
  bad "F30-12 字段层级漂移（疑落入焦点分支）"
fi
# F30-13 行 insets 单源锁（fix_home_card_
# spacing）：ListView 内每一行必须显式声明
# listRowInsets、零默认依赖——未声明即静默
# 继承系统默认 insets（纵向合计 32），间距
# 账面值与实测分叉（C-A3 分隔行实测合成 72
# vs 账面 40，0.9.56 用户实报）。旧 [30] 断
# 言逐行锁各自的 insets 字面，却从没数过
# 「行数与 insets 声明数是否相等」——漏声明
# 的行在字面锁下不可见。本条以计数相等守单
# 源：行构造（listRowBackground 计数）与
# insets 声明计数恒等且基数 9。
# 改判（impl_list_multiselect）：列表行
# 尾段（行背景 + insets + 左滑/点按）自
# memoRow 抽入 MultiListRowTail 修饰器
# （MomentHomeMultiSelect.swift），一行
# 的声明随之迁出 $LV 段——普查面扩入该
# 修饰器段，两面合计计数，恒等与基数 9
# 不变。
MSTAIL=$(awk '/^struct MultiListRowTail/,/^}$/' MomentHomeMultiSelect.swift)
if [ "$(( $(echo "$LV" | grep -cF '.listRowBackground(Color.clear)') + $(echo "$MSTAIL" | grep -cF '.listRowBackground(Color.clear)') ))" = 9 ] \
   && [ "$(( $(echo "$LV" | grep -cF '.listRowInsets(') + $(echo "$MSTAIL" | grep -cF '.listRowInsets(') ))" = 9 ]; then
  ok "F30-13 全行显式 insets（行数 = 声明数 = 9，零默认依赖）"
else
  bad "F30-13 存在未声明 insets 的行（默认继承会放大间距）"
fi
# F30-14 合成间距关键值锚：图/文分隔行 = 帧
# 高 6 + 显式零 insets（合成 3+6+3 = 12）。
# 账面沿革：Web 原账 22 = .img-card margin
# 0（:last-child）+ .swipe-wrapper margin 6
# + .gap-16 高 16（base.css:118/191-192/
# 205；再旧锚 40 系误记组间 margin、已于
# fix_home_regressions_0957 改判）；现值 12
# 系用户 2026-11-27 真机观感裁定（fix_
# home_grid_landscape），覆盖 Web parity
# 的 22、分隔行高按新账反推 12−3−3 = 6，
# 不许无声改数。空状态行显式零 insets（纵
# 56 账面值不被默认继承放大）。取段锚改判
# （fix_single_delete_crash）：分隔行自 List
# 内联块抽为 sublistDividerRow 构造件，SEP30
# 改按该属性取段，判据（高 6 + 零 insets）
# 不变。
SEP30=$(awk '/private var sublistDividerRow/,/^    }$/' "$HOMEALL")
EMP30=$(awk '/var emptyRow/,0' "$HOMEALL")
if echo "$SEP30" | grep -qF '.frame(height: 6)' \
   && echo "$SEP30" | grep -qF '.listRowInsets(EdgeInsets())' \
   && [ "$(echo "$EMP30" | grep -cF '.listRowInsets(EdgeInsets())')" = 1 ]; then
  ok "F30-14 图/文分隔 12 合成锚 + 空行零 insets"
else
  bad "F30-14 分隔行或空行 insets 漂移（合成间距失守）"
fi
# F30-25 最小行高归零锁（fix_home_spacer_
# minrow）：F30-14 的 12 合成账（3+6+3）在
# 源码层成立、真机却量得 58.47——List 的
# defaultMinListRowHeight（名义 44、随
# Dynamic Type 缩放、真机 ≈52.4）把矮行
# 槽整槽钳至 ≈52.3–52.47（间隔行 6→
# 52.47、组头行 45.5→52.3、底部留白行
# 17→52.47），F30-13 的「全行显式 insets」
# 只锁了行内声明、锁不到 List 本体的环境
# 默认。本条以 python 机制普查锁三件：①
# 全 app Swift 中 .environment(\.default-
# MinListRowHeight, …) 写点恰一处；② 其值
# 恒 0；③ 写点位于 ListView 段内首页 List
# 本体的修饰链区间（List { 之后、.list-
# Style(.plain) 与 .scrollContentBack-
# ground(.hidden) 之间）——挂到行上/别的
# 视图上即红。普查形态不入 [73] 棘轮存量
# （与 [74] BG74 同纪律）。负对照：摘除该
# 修饰行本条恰红、余组不变（实证见
# fix_home_spacer_minrow.md）。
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
# F30-15 网格框序（审计 L-1）：gridHome 段内左
# 右内距 24 必须先于 1240 框（1240 含内距、内
# 容宽 1192、框缘与页眉收轴同轴）；框在内距前
# 即内外反、≥1288 档卡宽与同轴同偏。
GH30=$(awk '/var gridHome/,/private var gridColumns/' "$HOMEALL")
p30=$(echo "$GH30" | grep -n 'padding(.horizontal, 24)' | head -1 | cut -d: -f1)
f30=$(echo "$GH30" | grep -n 'frame(maxWidth: 1240)' | head -1 | cut -d: -f1)
if [ -n "$p30" ] && [ -n "$f30" ] && [ "$p30" -lt "$f30" ]; then
  ok "F30-15 网格框序内距先于框（1240 含内距）"
else
  bad "F30-15 网格框序反（内距在框外，≥1288 档偏 24/12）"
fi
# F30-16 在席边界辞焦（fix_home_regressions_
# 0957，S1）：「搜索焦点不与编辑器会话共存」
# 的不变量锁在会话边界——EditorSeatRegistry
# 的 seat/unseat 各恰一处发 onSeatChange、
# ListView 在探针接线点登记钩子并以 src=seat
# 走同一 resignSearch 本体。任一环缺失，桥直
# 调 push 的呈现路径即绕开全部手指辞焦点、焦
# 点残存编辑器之下、返回时自弹键盘。
# 改判（补丁债偿还批一 A-4）：seat/unseat 的
# 对外通知收口至 publishSeatChange 发布单点
# （钩子发出全仓恰一处、seat/unseat 各调用
# 发布一次），本条改锁发布形态——不变量
# （会话边界恰发一次钩子）不变、发出点单
# 点化。
if [ "$(grep -cF 'onSeatChange?(seated)' "$TRANS")" = 1 ] \
   && [ "$(grep -cF 'publishSeatChange(true)' "$TRANS")" = 1 ] \
   && [ "$(grep -cF 'publishSeatChange(false)' "$TRANS")" = 1 ] \
   && grep -qF 'var onSeatChange' "$TRANS" \
   && echo "$LV" | grep -qF 'EditorSeatRegistry.shared.onSeatChange = {' \
   && [ "$(echo "$LV" | grep -cF 'resignSearch(src: "seat")')" = 1 ] \
   && echo "$LV" | grep -qF 'func resignSearch(src: String = "nav")'; then
  ok "F30-16 在席边界辞焦（钩子单点 + src=seat 同本体）"
else
  bad "F30-16 在席边界辞焦缺失（焦点可残存于编辑器之下）"
fi
# F30-17 距顶量测机制（fix_home_regressions_
# 0957，S2/S3）：旧基线捕获制零残留（基线字段/
# 探针函数/命名坐标空间全删）；新制 = Home-
# ScrollProbe 直读 contentOffset + adjusted-
# ContentInset（KVO 双观察），scrollOffset 写
# 点恰 2（探针接线 + 形态切换归零）；紧凑迁移
# 与探针挂载 Diag 两行在位（真机判读面）。
# 改判注（fix_home_header_vanish）：0.9.58 装
# 机复报头像/胶囊仍偶尔不见——直读无误、病在
# 出口零消毒（首帧/重挂假偏移单帧直达呈现）。
# 本条的量测本体与写点计数不变，出口消毒与
# 边沿 Diag 由 F30-20..23 分锁，「直读即充分」
# 的旧结论作废。
HSP30=$(awk '/^struct HomeScrollProbe/,/^struct ListView/' "$HOMEALL")
if [ "$(grep -cE 'nav\.firstRowMinY|var firstRowMinY' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'probeAction' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'momentList' "$SRC")" = 0 ] \
   && echo "$HSP30" | grep -qF 'adjustedContentInset' \
   && echo "$HSP30" | grep -qF '\.contentOffset' \
   && echo "$HSP30" | grep -qF 'APP home scrollprobe attach' \
   && [ "$(echo "$LV" | grep -cF 'nav.scroll.offset = ')" = 2 ] \
   && grep -qF 'APP home compact' "$HHDR"; then
  ok "F30-17 距顶直读量测（基线制零残留 + 写点 2 + Diag 两行；写点随独立对象改名、打点改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-17 距顶量测机制漂移（基线残留或探针/写点/打点缺失）"
fi
# SH-1 命中集写点全集（P3，定案 fix_search_
# hits_stale.md）：searchHits 赋值只许出自
# search 本体 4 条路径（空查询/lib 未开/成功/
# FFI 失败）与失效刷新 1 处；三同步锁 =
# searchQuery = query 恰 3（非空置 hits 三路）
# + = nil 恰 1（空查询同清）。任何新增写点
# （消费方补刷）或同步缺失即红。
# 沿革：拆分 B12 后 SH-1..4 四条的机制面
# （search/refresh/computeSearchHits 本体）
# 随 Library 迁 MomentLibrary.swift，四条
# 计数与 SH-4 取段改指 $LIBRARY（基数与口
# 径不变）。
if [ "$(grep -cF 'searchHits = ' "$LIBALL")" = 5 ] \
   && [ "$(grep -cF 'searchQuery = query' "$LIBALL")" = 3 ] \
   && [ "$(grep -cF 'searchQuery = nil' "$LIBALL")" = 1 ]; then
  ok "SH-1 命中集写点全集（search 4 + refresh 1、三同步 3+1）"
else
  bad "SH-1 命中集写点漂移（消费方补刷或三同步缺失）"
fi
# SH-2 失效触发单点：refreshSearchHitsIfStale
# 全仓出现恰 2 行（定义 1 + touchMemos 内调
# 用 1）——触发收进版本漏斗本体，任何第二调
# 用点（reload/persist 收口补刷）即红。
if [ "$(grep -cF 'refreshSearchHitsIfStale()' "$LIBALL")" = 2 ]; then
  ok "SH-2 失效触发单点（touchMemos 内恰 1 调用）"
else
  bad "SH-2 失效触发点漂移（第二调用点或触发缺失）"
fi
# SH-3 搜索计算单点：computeSearchHits 出现
# 恰 4 行（定义 1 + 调用 3：search /
# bridgeSearchIds / 失效刷新）——匹配逻辑全
# 仓一份，旧桥内嵌复制体回潮即红。
if [ "$(grep -cF 'computeSearchHits(query:' "$LIBALL")" = 4 ]; then
  ok "SH-3 搜索计算单点（定义 1 + 调用 3）"
else
  bad "SH-3 搜索计算分叉（定义/调用计数漂移）"
fi
# SH-4 刷新守卫三条件：命中集在位、查询串非
# 空、命中集版本与现行 memosVersion 不等——
# 三条同在 refresh 函数体内（取段核），缺一
# 即失效语义破（未搜索误刷/陈旧不刷/塌态）。
RF30=$(awk '/func refreshSearchHitsIfStale\(\)/,/^    }/' "$LIBALL")
if echo "$RF30" | grep -qF 'searchHits != nil' \
   && echo "$RF30" | grep -qF 'let query = searchQuery, !query.isEmpty' \
   && echo "$RF30" | grep -qF 'searchHitsVersion != memosVersion'; then
  ok "SH-4 刷新守卫三条件在位（hits/query/version）"
else
  bad "SH-4 刷新守卫缺失（失效语义破）"
fi
# F30-18 网格全跨结构锁（fix_home_grid_land-
# scape）：gridCellColumns 是 eager Grid 的
# API、LazyVGrid 静默忽略——首页网格段内该
# 修饰必须零残留（死修饰回潮即红）；组标题
# 必须位于组内 LazyVGrid **之前**（纵排组块
# 结构：标题在网格外、卡片在网格内连续流
# 排），顺序锚 = 标题行 < 网格行 < img 子列
# 调用行。任一回退（标题再入网格/修饰回潮）
# 即真机重现「标题占一列、卡不满 3 列」。
GHX30=$(awk '/var gridHome/,/private var gridColumns/' "$HOMEALL")
t30=$(echo "$GHX30" | grep -n 'Text(group.title)' | head -1 | cut -d: -f1)
g30=$(echo "$GHX30" | awk -v t="$t30" 'NR > t && /LazyVGrid\(/ { print NR; exit }')
s30=$(echo "$GHX30" | grep -n 'gridSublist(group: group,' | head -1 | cut -d: -f1)
if [ "$(echo "$GHX30" | grep -cF '.gridCellColumns(')" = 0 ] \
   && [ -n "$t30" ] && [ -n "$g30" ] && [ -n "$s30" ] \
   && [ "$t30" -lt "$g30" ] && [ "$g30" -lt "$s30" ]; then
  ok "F30-18 网格全跨结构（标题在网格外 + 死修饰零残留）"
else
  bad "F30-18 网格结构漂移（标题入网格或 gridCellColumns 回潮）"
fi
# F30-19 列数推导逐档锁（fix_home_grid_land-
# scape）：列数与宽屏谓词只许出自 syncHome-
# Size 一处（≥1280 四列、余三列；宽屏 = 宽
# ≥768 或横屏且高 ≤560，与 base.css:371/
# 613 逐项同构）；gridColumns 是列数唯一消
# 费点（count: nav.homeCols 恰 1）、homeCols
# 写点恰 1（syncHomeSize 本体，声明默认值
# 不计）。第二推导点或第二写点即红。
SHS30=$(awk '/func syncHomeSize/,/^    }/' "$HOMEALL")
if echo "$SHS30" | grep -qF 's.width >= 1280 ? 4 : 3' \
   && echo "$SHS30" | grep -qF 's.width >= 768' \
   && echo "$SHS30" | grep -qF 's.height <= 560' \
   && [ "$(grep -cF 'count: nav.homeCols' "$HOMEALL")" = 1 ] \
   && [ "$(echo "$LV" | grep -cF 'nav.homeCols = ')" = 1 ]; then
  ok "F30-19 列数推导单点（逐档公式 + 写点/消费点各 1）"
else
  bad "F30-19 列数推导分叉（公式漂移或第二写点/消费点）"
fi
# F30-20 紧凑进度纯函数单源（fix_home_header_
# vanish）：compactP 只许经 HomeHeaderMath 纯
# 函数派生（硬不变量：距顶量 ≤0 恒 0、≥30 恒
# 1，逐档期望表在其定义注释）；LV 内旧内联公
# 式零残留、定义恰 1。呈现层私自再算（消费方
# 补丁式派生）即红。
if echo "$LV" | grep -qF 'HomeHeaderMath.compactP(' \
   && [ "$(grep -cF 'static func compactP(forOffset' "$HOMEALL")" = 1 ] \
   && [ "$(echo "$LV" | grep -cF 'min(max(nav.scrollOffset / 30, 0), 1)')" = 0 ]; then
  ok "F30-20 compactP 纯函数单源（内联公式零残留）"
else
  bad "F30-20 compactP 派生分叉（纯函数缺失或内联公式回潮）"
fi
# F30-21 探针出口消毒机制（fix_home_header_
# vanish）：原始读数只许经 ScrollOffsetSani-
# tizer 单点发布——命中门带常量 30、两读确认
# 候选、未落定门（bounds 判定）、毛刺废弃
# Diag 行、feed 调用恰 1（KVO/首读/复读共用
# 同一入口）。消毒被绕（探针内直写 onScroll
# 第二路）或任一环缺失即红。门带沿革：旧值
# 15 ⇔ compactP ≥0.5 关门，AUD-A-04 页眉命
# 中阈值对齐 p<1 后关门点 = 满格点、本带联
# 动改判 30（fix_audit_batch6_home）。
HSPX30=$(awk '/^struct HomeScrollProbe/,/^struct ListView/' "$HOMEALL")
if echo "$HSPX30" | grep -qF 'ScrollOffsetSanitizer' \
   && echo "$HSPX30" | grep -qF 'hitGateBand: CGFloat = 30' \
   && echo "$HSPX30" | grep -qF 'private var candidate' \
   && echo "$HSPX30" | grep -qF 'sv.bounds.width > 0' \
   && echo "$HSPX30" | grep -qF 'APP home scrollprobe spike discarded' \
   && [ "$(echo "$HSPX30" | grep -cF 'sanitizer.feed(')" = 1 ] \
   && [ "$(echo "$HSPX30" | grep -cF 'onScroll?(')" = 1 ]; then
  ok "F30-21 探针出口消毒（带 30/候选/落定门/毛刺行/feed 单点）"
else
  bad "F30-21 出口消毒缺失或被绕（第二发布路）"
fi
# F30-22 静止带边沿 Diag（fix_home_header_
# vanish）：compactP 离/入 0 的边沿行在位
# （带 offset 源值）——15–29 命中带的迁移判读
# 面，缺失则「偶尔不见」再犯时无从分型。
if grep -qF 'APP home compactband' "$HHDR" \
   && grep -qF 'onChange(of: compactP == 0)' "$HHDR"; then
  ok "F30-22 静止带边沿 Diag 在位（compactband + offset 源值；改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-22 静止带边沿 Diag 缺失（命中带迁移无留痕）"
fi
# F30-23 探针目标选取硬化（fix_home_header_
# vanish）：findScroll 按面积最大选取（承载
# 面恒全屏、嵌套小滚动面不得夺目标），旧先
# 序首胜实现零残留。
if echo "$HSPX30" | grep -qF 'bestArea' \
   && ! echo "$HSPX30" | grep -qF 'if let hit = findScroll(sub)'; then
  ok "F30-23 探针目标面积最大选取（先序首胜零残留）"
else
  bad "F30-23 探针目标选取漂移（先序首胜回潮）"
fi

echo "[31] 圆角令牌单源收口（定案 impl_radius_consolidation.md / plan_dynamic_radius.md）"
# R31-1 令牌完备：新令牌四枚在表；三文件（主/
# 桥设置/救援）内修饰器半径数字字面零残留——
# 任何一处新写 radius: <数字> 即红。
# 沿革：拆分 B7 后令牌四枚定义随 Radius 迁
# MomentTokens.swift，定义四腿改指 $TOKENS、
# 零残留扫描面同扩 $TOKENS（四文件）。
if has 'static let panel: CGFloat = 28' "$TOKENS" \
   && has 'static let panelHero: CGFloat = 30' "$TOKENS" \
   && has 'static let panelS: CGFloat = 20' "$TOKENS" \
   && has 'static let controlS: CGFloat = 14' "$TOKENS" \
   && ! grep -qE '(glassCard|glassControl|overlayCard|contentCard)\(radius: [0-9]' "$SRC" "$RESCUE" "$BSET" "$TOKENS"; then
  ok "R31-1 令牌四枚在表 + 四文件修饰器数字半径零残留"
else
  bad "R31-1 令牌缺失或修饰器数字半径回潮"
fi
# R31-2 手搓面对清零：28/30/999/20 的 Rounded-
# Rectangle 字面（含跨行形）全清；背景色底表改
# 走 overlayCard(panel)——SRC 内 panel 档
# overlayCard 恰 3 处（首页吐司/备份吐司/底表）。
# 沿革：拆分 B11 后备份吐司随 BackupView 迁
# MomentSettings.swift，panel 计数改判两文件
# 合计恒 3、字面清零腿同扩两文件（同式）。
# 再沿革：拆分 B13 后底表消费随 EditorView
# 迁 MomentEditorView.swift，计数改判三文
# 件合计恒 3、清零腿同扩 $EVIEW（同式）。
if ! grep -qE 'cornerRadius: (28|30|999|20)([^0-9]|$)' "$SRC" "$SETALL" "$EVIEWALL" "$HOMEALL" \
   && [ "$(( $(grep -cF 'overlayCard(radius: Radius.panel)' "$SRC") + $(grep -cF 'overlayCard(radius: Radius.panel)' "$SETALL") + $(grep -cF 'overlayCard(radius: Radius.panel)' "$EVIEWALL") + $(grep -cF 'overlayCard(radius: Radius.panel)' "$HOMEALL") ))" = 3 ]; then
  ok "R31-2 手搓 28 对清零 + 底表走 overlayCard(panel)"
else
  bad "R31-2 手搓圆角字面对回潮或底表未走修饰器"
fi
# R31-3 glassControl 只许令牌：pill 总锚 15
# （收口 12 + 既有 2；fix_glass_blur_census
# +2：slash 最近丸与备份类型徽章两枚手写 tint
# 填充收编入 glassControl 单点；feat_diag_
# archive_date_cards −1：历史归档胶囊退役、其
# pill 消费随之消灭，16→15）、controlS
# 恰 4（AUD-A-06 批 6：图文方卡内联自绘收起
# 钮并入 squareFoldPill 单点、内联一份消灭，
# 5→4）。沿革：拆分 B4 后 pill 两消费（诊断
# 页归档胶囊与计数钮）随 DiagView 迁
# $DIAGVIEW，计数改判两文件合计恒 15（照
# SA78-2 合计式，不增棘轮存量）。再沿革：
# 拆分 B9 后 pill 两消费（MusicPillView 本
# 体 + CardBlockView 胶囊）随块视图余族迁
# $BVIEWS，计数改判三文件合计恒 15（同式）。
# 再沿革：拆分 B11 后 pill 两消费（Chrome-
# View 返回钮 + 备份类型徽章）随设置段迁
# $SETVIEWS，计数改判四文件合计恒 15（同式）。
# 再沿革：拆分 B13 后 pill 四消费（胶囊钮族）
# 随编辑器视图族迁 MomentEditorView.swift，
# 计数改判五文件合计恒 15（同式）。
# 再沿革：fix_home_scroll_perf 后 pill 一
# 消费（搜索触发层）随页眉迁 $HHDR，计数
# 改判六文件合计恒 15（同式）。
if [ "$(( $(grep -cF 'glassControl(radius: Radius.pill)' "$SRC") + $(grep -cF 'glassControl(radius: Radius.pill)' "$BVIEWSALL") + $(grep -cF 'glassControl(radius: Radius.pill)' "$DIAGVIEW") + $(grep -cF 'glassControl(radius: Radius.pill)' "$SETALL") + $(grep -cF 'glassControl(radius: Radius.pill)' "$EVIEWALL") + $(grep -cF 'glassControl(radius: Radius.pill)' "$HOMEALL") + $(grep -cF 'glassControl(radius: Radius.pill)' "$HHDR") ))" = 15 ] \
   && [ "$(grep -cF 'glassControl(radius: Radius.controlS)' "$HOMEALL")" = 4 ]; then
  ok "R31-3 glassControl 令牌计数锚（pill 15 / controlS 4）"
else
  bad "R31-3 glassControl 令牌计数漂移"
fi
# R31-4 overlayCard 不重述默认值 cardS：
# overlayCard(radius: 22) 三文件零残留。
if ! grep -qF 'overlayCard(radius: 22)' "$SRC" "$RESCUE" "$BSET"; then
  ok "R31-4 overlayCard 默认值重述清零"
else
  bad "R31-4 overlayCard(radius: 22) 回潮"
fi
# R31-5 CornerRect 入参合法集：调用恰 8 处、
# 逐角入参只许 Radius.* / 0 / 条件式（裸数字
# 直入即红，承 [23] 内角规矩）。沿革：2026-
# 11-28 fix_imgtextcard_fill_corners 图文卡
# 三态收口图区容器单点、调用 10→8（卡图区
# 3→1、余 7 处不变）。沿革二：同日 fix_
# image_area_tap_matrix 图文行四态收口图半
# 容器单点、调用 8→7（行图半 3→2、余 5 处
# 不变）。沿革三：拆分 B9 后 7 处中 6 处随
# 块视图余族迁 MomentBlockViews.swift，计
# 数改判 $SRC+$BVIEWS 合计恒 7（同行算术
# 和式）、裸数字入参零残留腿同扩 $BVIEWS
# （锁内容不变）。
if [ "$(( $(grep -c 'CornerRect(' "$SRC") + $(grep -c 'CornerRect(' "$BVIEWSALL") + $(grep -c 'CornerRect(' "$HOMEALL") ))" = 7 ] \
   && ! grep -qE '(tl|tr|bl|br): [0-9]' "$SRC" "$BVIEWSALL" "$HOMEALL"; then
  ok "R31-5 CornerRect 7 处入参合法集（令牌/0）"
else
  bad "R31-5 CornerRect 计数或入参漂移"
fi
# R31-6 反 SPI 守卫：displayCornerRadius 全源
# 零出现（私有 API 永久排除）；utsname 恒为
# Diag 机型串一处（计数锚，防机型表偷渡）。
# （锚点沿革：拆分 B4 后该处随 DiagView 迁
# $DIAGVIEW，计数改指新文件。）
if ! grep -q 'displayCornerRadius' ./*.swift \
   && [ "$(grep -c 'utsname()' "$DIAGVIEW")" = 1 ]; then
  ok "R31-6 反 SPI 守卫 + utsname 单点锚"
else
  bad "R31-6 SPI 偷渡或 utsname 增殖"
fi
# R31-7 容器同心新 API 零引入（引入须显式改
# 本断言 = 显式评审，plan §1.3 裁定）。
if ! grep -q 'ConcentricRectangle' ./*.swift \
   && ! grep -q 'UICornerConfiguration' ./*.swift; then
  ok "R31-7 ConcentricRectangle/UICornerConfiguration 零引入"
else
  bad "R31-7 未经评审引入容器同心新 API"
fi
# R31-8 隐式形状计数锚：Capsule()/Circle()
# 与盘点值 9/8 对账，增减须改锚即须过目。
# 改判（impl_dt_layout_resilience）：错误徽章钮
# 底由 RoundedRectangle(18) 改 Capsule（定尺寸
# 圆改最小尺寸胶囊、随计数文案生长），Capsule
# 12 → 13。再改判（fix_glass_blur_census）：
# slash 最近丸与备份类型徽章的手写 Capsule 玻
# 璃填充各 2 处收编入 glassControl 单点，
# Capsule 13 → 9。沿革：拆分 B4 后错误徽章
# 的 Capsule 随 ErrBadge 迁 $DIAG，计数改
# 判两文件合计恒 9（照 SA78-2 合计式，不
# 增棘轮存量）。再沿革：拆分 B9 后 Capsule
# 2 处与 Circle 2 处随块视图余族迁
# $BVIEWS，两计数改判含 $BVIEWS 合计恒
# 9/8（同式）。再沿革：拆分 B11 后 Circle
# 1 处（ChromeView 页头钮底）随设置段迁
# $SETVIEWS，Circle 计数改判三文件合计恒
# 8（同式）；Capsule 段内为 0、原合计不变。
# 再沿革：拆分 B13 后 Capsule 2 处与 Circle
# 2 处随编辑器视图族迁 MomentEditorView
# .swift，两计数改判含 $EVIEW 合计恒 9/8
# （同式）。再改判（impl_home_avatar
# _20261204）：个人头像面贴图圆裁新增
# Circle 1 处（$HOMEALL 内 ProfileAvatar
# Face），Circle 改判 8 → 9、Capsule 不变。
if [ "$(( $(grep -c 'Capsule()' "$SRC") + $(grep -c 'Capsule()' "$BVIEWSALL") + $(grep -c 'Capsule()' "$DIAG") + $(grep -c 'Capsule()' "$EVIEWALL") + $(grep -c 'Capsule()' "$HOMEALL") ))" = 9 ] \
   && [ "$(( $(grep -c 'Circle()' "$SRC") + $(grep -c 'Circle()' "$BVIEWSALL") + $(grep -c 'Circle()' "$SETALL") + $(grep -c 'Circle()' "$EVIEWALL") + $(grep -c 'Circle()' "$HOMEALL") ))" = 9 ]; then
  ok "R31-8 Capsule 9 / Circle 9 计数锚"
else
  bad "R31-8 隐式形状计数漂移"
fi
# R31-9 微装饰字面集封闭（0.9.52 定案保留）：
# 1.5×2 / 4×1 / 6×5 / 10×3 / 14×1 / 18×0，
# 任一增减即红（防无声增殖）。
# 改判（impl_dt_layout_resilience）：18 的唯一
# 用点（错误徽章钮底 RoundedRectangle）已改
# Capsule 退场，18×1 → 18×0。沿革：拆分 B4
# 后 6 的一用点（错误徽章描边）随 ErrBadge
# 迁 $DIAG，该值计数改判两文件合计恒 5
# （照 SA78-2 合计式，不增棘轮存量）。再沿
# 革：拆分 B8 后 1.5 的一用点（MD 引用左条）
# 随 MdBlockView 迁 $MDVIEWS，该值计数改判
# $SRC+$MDVIEWS 合计恒 2（同式）。再沿革：
# 拆分 B9 后 6 的三用点随块视图余族迁
# $BVIEWS，该值计数改判含 $BVIEWS 合计恒
# 5（同式；余值在 $BVIEWS 皆 0、原式不动）。
# 再沿革：拆分 B13 后 4/14 两用点与 10 的
# 三用点、6 的三用点随编辑器视图族迁
# MomentEditorView.swift——4/14 改指
# $EVIEW、6/10/18 改判含 $EVIEW 合计恒
# 5/3/0（同式）；1.5 的一用点（编辑引用
# 左条）亦随 BlockRow 同迁，改判 $SRC+
# $MDVIEWS+$EVIEW 合计恒 2（同式）。
if [ "$(( $(grep -cF 'cornerRadius: 1.5' "$SRC") + $(grep -cF 'cornerRadius: 1.5' "$MDVIEWSALL") + $(grep -cF 'cornerRadius: 1.5' "$EVIEWALL") ))" = 2 ] \
   && [ "$(grep -cF 'cornerRadius: 4)' "$EVIEWALL")" = 1 ] \
   && [ "$(( $(grep -cF 'cornerRadius: 6' "$SRC") + $(grep -cF 'cornerRadius: 6' "$BVIEWSALL") + $(grep -cF 'cornerRadius: 6' "$DIAG") + $(grep -cF 'cornerRadius: 6' "$EVIEWALL") ))" = 5 ] \
   && [ "$(( $(grep -cF 'cornerRadius: 10' "$SRC") + $(grep -cF 'cornerRadius: 10' "$EVIEWALL") ))" = 3 ] \
   && [ "$(grep -cF 'cornerRadius: 14' "$EVIEWALL")" = 1 ] \
   && [ "$(( $(grep -cF 'cornerRadius: 18' "$SRC") + $(grep -cF 'cornerRadius: 18' "$EVIEWALL") ))" = 0 ]; then
  ok "R31-9 微装饰字面集计数锚（1.5/4/6/10/14/18=0）"
else
  bad "R31-9 微装饰字面集漂移"
fi

echo "[32] 编辑器健壮性 E4（定案 impl_editor_robust_e4.md / 审计 F-17/F-18/F-19）"
# E4-1 切后台 flush：App 级 scenePhase 的 .background
# 支内，经在席注册表 saveNow 冲刷 + 打点，且 flush
# 记账行须在哨兵 launchSuspend 之前（序锚：先冲刷
# 后清哨兵，防回收窗口内序反转）。
SEG32=$(awk '/onChange\(of: scenePhase\)/{f=1} f{print} f&&/launchResume/{exit}' "$SRC")
if has 'EDIT flush src=background' "$SRC" \
   && has 'EditorSeatRegistry.shared' "$SRC" \
   && [ "$(printf '%s' "$SEG32" | grep -n 'EDIT flush' | head -1 | cut -d: -f1)" -lt "$(printf '%s' "$SEG32" | grep -n 'launchSuspend' | head -1 | cut -d: -f1)" ]; then
  ok "E4-1 切后台 flush 在位（注册表 saveNow + 打点 + 序在 launchSuspend 前）"
else
  bad "E4-1 切后台 flush 缺失或序反转"
fi
# E4-2 空文档打开守卫 + 空段节点单点：工厂定义恰
# 一处、调用恰三处（打开守卫/原子尾随/删块兜底）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'EDIT empty doc seeded' "$EMODELALL" \
   && [ "$(grep -c 'static func emptyParagraphNode' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'Self.emptyParagraphNode()' "$EMODELALL")" = 3 ]; then
  ok "E4-2 空 doc 打开守卫 + emptyParagraphNode 单点（定义 1 / 调用 3）"
else
  bad "E4-2 空 doc 守卫或空段单点漂移"
fi
# E4-3 未知块降级呈现：开发文案「后续轮支持」全仓
# 零残留 + logOnce 打点键 + 普查 unknown 字段在位。
# 沿革：拆分 B13 后未知块降级面随 BlockRow
# 迁 MomentEditorView.swift，两腿改指
# $EVIEW（锁内容不变）。
if ! grep -q '后续轮支持' ./*.swift \
   && has 'EDIT unknown block' "$EVIEWALL" \
   && has 'unknown-block:' "$EVIEWALL"; then
  ok "E4-3 未知块降级呈现（开发文案零残留 + logOnce 打点）"
else
  bad "E4-3 未知块呈现回潮或打点缺失"
fi
# E4-4 长文档量测普查：init 末普查行 + init 计时
# 基点在位（护栏专项的量测面，删即红）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'EDIT open census' "$EMODELALL" \
   && has 'let initT0 = CFAbsoluteTimeGetCurrent()' "$EMODELALL" \
   && has 'listItems=' "$EMODELALL"; then
  ok "E4-4 打开普查量测点在位（census + init 计时）"
else
  bad "E4-4 普查量测点缺失"
fi

echo "[33] 媒体增强（Gallery 删/排序 + 视频插入，定案 impl_media_enhance.md / 审计 F-14/F-15）"
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWSALL")
# M33-1 删项：模型单点 applyGalleryRemove（摘引用
# + 压栈 + 落盘 + Diag）在位，且 gallery 段内角标
# 真接线（xmark 角标点按直调 remove）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 图标批沿革：角标符号改引单源 Icons.xmarkCircleFill，值腿改钉 $ICONS 定义行，锁值不变。
if has 'func applyGalleryRemove' "$EMODELALL" \
   && has 'EDIT gallery remove' "$EMODELALL" \
   && echo "$GB" | grep -q 'Icons.xmarkCircleFill' && has 'static let xmarkCircleFill = "xmark.circle.fill"' "$ICONS" \
   && echo "$GB" | grep -q 'applyGalleryRemove'; then
  ok "M33-1 gallery 删项（模型单点 + 编辑态角标接线）"
else
  bad "M33-1 gallery 删项缺失或角标未接线"
fi
# M33-2 排序：实时换位单点 + drop 委托 + 拖起接线
# 三件齐备（DragPressEngine 不掺瓦级，独立轻量路）。
# （取段沿革：拆分 B9 后 GB 与 GalleryTile-
# DropDelegate 随块视图余族迁 MomentBlock-
# Views.swift，GB 与委托定义腿改指 $BVIEWS，
# 锁内容不变。）
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func applyGalleryMove' "$EMODELALL" \
   && has 'struct GalleryTileDropDelegate' "$BVIEWSALL" \
   && has 'galleryDragTileIndex' "$EMODELALL" \
   && echo "$GB" | grep -q 'onDrag'; then
  ok "M33-2 gallery 排序（applyGalleryMove + DropDelegate + onDrag）"
else
  bad "M33-2 gallery 排序链不完整"
fi
# M33-3 卡编辑态行拾起退场：dragAllowed 含卡编辑
# 排除（瓦拖拽与块拾起同触点竞抢的源头收口）。
# 沿革：2026-11-28 fix_card_edit_chrome_lifecycle
# ——排除判据收成状态机谓词 isCardEditing（与旧
# cardEditBlockId != id 逐值同义），锁随之迁移。
# 沿革：拆分 B13 后 dragAllowed 随 BlockRow
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has '!editor.isCardEditing(block.id)' "$EVIEWALL"; then
  ok "M33-3 卡编辑态行不拾起（dragAllowed 排除在位）"
else
  bad "M33-3 卡编辑态仍武装拾起（瓦拖拽将与拾起竞抢）"
fi
# M33-4 视频成块：addVideoBlock 定义 1 + 调用 2
# （选片路 onPickVideo / 附件路 movie 分流），且
# 分流判据为 UTType .movie conformance。
# 沿革：拆分 B13 后两调用点与分流判据随编
# 辑器视图族迁 MomentEditorView.swift，计
# 数改判两文件合计恒 3、判据腿改指 $EVIEW
# （定义腿留 $SRC EditorModel）。
# 改指沿革：拆分 B14 后合计式中原 $SRC 项随 EditorModel 迁 MomentEditorModel.swift 改判 $EMODEL 项（合计值不变）。
if has 'func addVideoBlock' "$EMODELALL" \
   && [ "$(( $(grep -c 'addVideoBlock(fileId:' "$EMODELALL") + $(grep -c 'addVideoBlock(fileId:' "$EVIEWALL") ))" = 3 ] \
   && has 'conforms(to: .movie)' "$EVIEWALL"; then
  ok "M33-4 视频成块单点（定义 1 / 调用 2 + movie 分流判据）"
else
  bad "M33-4 addVideoBlock 落点漂移（应定义 1 + 调用 2）"
fi
# M33-5 选片器视频支：PhotoPicker 默认关、附件选
# 片路显式开启（allowVideo: true 恰一处）+ movie
# 文件表示读字节在位；余调用点不许误开。
# 沿革：拆分 B13 后附件选片路随 EditorView
# 迁 MomentEditorView.swift，allowVideo 计
# 数改指 $EVIEW（恰一处不变）；UTType 与
# loadFileRepresentation 两腿在 $SRC 不动。
# B16 沿革：两腿随选图器族迁 $IMGV 改指
# （PhotoPicker 本体所在；锁内容不变）。
if has 'loadFileRepresentation' "$IMGVALL" \
   && has 'UTType.movie.identifier' "$IMGVALL" \
   && [ "$(grep -c 'allowVideo: true' "$EVIEWALL")" = 1 ]; then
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
# B34-1 用途声明拉满：主 plist 七键在位（定位沿用
# + 六项惰性就绪），缺串即 API 调用硬崩溃面。
miss=0
for k in NSLocationWhenInUseUsageDescription \
  NSCameraUsageDescription \
  NSPhotoLibraryUsageDescription \
  NSPhotoLibraryAddUsageDescription \
  NSMicrophoneUsageDescription \
  NSFaceIDUsageDescription \
  NSLocalNetworkUsageDescription; do
  has "$k" "$SH" || miss=1
done
if [ "$miss" = 0 ]; then
  ok "B34-1 用途声明七键在位（build-app2.sh plist）"
else
  bad "B34-1 用途声明缺键"
fi
# B34-2 实况 + 后台模式键集：Live Activities 两键、
# UIBackgroundModes 三成员、BGTask 两标识符；同行
# 禁 audio/location（虚假声明红线）。
if has 'NSSupportsLiveActivities' "$SH" \
   && has 'NSSupportsLiveActivitiesFrequentUpdates' "$SH" \
   && has '<string>remote-notification</string><string>processing</string><string>fetch</string>' "$SH" \
   && has 'com.canopies.moment.bg.processing' "$SH" \
   && has 'com.canopies.moment.bg.refresh' "$SH" \
   && ! grep 'UIBackgroundModes' "$SH" | grep -q 'audio\|location'; then
  ok "B34-2 实况/后台模式/BGTask 键集在位且无虚假模式"
else
  bad "B34-2 实况或后台模式键集漂移"
fi
# B34-3 五语 InfoPlist.strings：生成调用恰 5 份、
# 每份含显示名 + 七键（脚本以同一函数生成、键集
# 结构一致，此处锁调用数与函数内键数）。
if [ "$(grep -c '^write_infoplist_strings ' "$SH")" = 5 ] \
   && [ "$(grep -c 'printf ' "$SH")" -ge 8 ]; then
  ok "B34-3 InfoPlist.strings 五份生成（显示名+七键）"
else
  bad "B34-3 InfoPlist.strings 生成面漂移"
fi
# B34-4 entitlements 集 == 矩阵 B 级集：主 App 仅
# aps-environment=development；扩展为空集；禁区项
# （icloud-*/get-task-allow/application-groups）
# 在声明面零出现。
if has '<key>aps-environment</key><string>development</string>' "$ENT" \
   && [ "$(grep -c '<key>' "$ENT")" = 1 ] \
   && [ "$(grep -c '<key>' "$WENT")" = 0 ] \
   && ! grep -qi 'icloud\|get-task-allow\|application-groups' "$ENT" "$WENT" "$SH"; then
  ok "B34-4 entitlements 集与矩阵一致（主=aps / 扩展=空 / 禁区零）"
else
  bad "B34-4 entitlements 集漂移或禁区项混入"
fi
# B34-5 LiveOps 文件与构建接线：封装/属性/扩展三
# 文件在位，属性文件双目标（主 App 遍 + 扩展遍均
# 引用），扩展目标路径字符串在位。改判沿革
# （0.9.61 装机根治）：原预期「扩展产物入
# PlugIns/」已废——用户二分实测证 appex 一经捆
# 绑即整包拒装，交付包不再含 appex（编译保持、
# 入包由 BUNDLE_WIDGET_EXT 门控且现关，见 [52]
# INS52 组）；本条只锁编译接线与目标路径在位，
# 不再锁入包事实。
if [ -f "$LIVEOPS" ] && [ -f "$LIVEATTR" ] \
   && [ -f "$LIVEWIDGET" ] \
   && [ "$(grep -c 'MomentLiveOps.swift' "$SH")" -ge 18 ] \
   && [ "$(grep -c 'MomentLiveOpsAttributes.swift' "$SH")" -ge 20 ] \
   && has 'PlugIns/MomentLiveOpsWidget.appex' "$SH" \
   && has 'com.canopies.moment.liveops' MomentLiveOpsWidget-Info.plist; then
  ok "B34-5 LiveOps 三文件 + 双目标接线 + appex 编译接线（入包门控见 [52]）"
else
  bad "B34-5 LiveOps 接线不完整"
fi
# B34-6 挂点计数（§5.3 表）：start = 桥分发 1 +
# 驱动核 1 + 导出/导入 2；end = 桥 done 1 + 驱动
# finish 2 + 导出/导入 defer 2；update = 步进 1。
# 合计沿革：拆分 B12 后导出/导入挂点（start 2 /
# end 2）随 Library 迁 MomentLibrary.swift，
# 两计数改判四文件合计（同式求和、基数不变）。
# 改判（0.9.107 合流，P-05 合并导入）：合并导入
# 新增实况挂点一处（commitStagedMerge 的 start +
# defer end，与替换导入同式），start 4→5、end
# 5→6；§5.3 表的「导出/导入」行扩为导出/替换
# 导入/合并导入三行，判据形态不变。
if [ "$(grep -c 'MomentLiveOps.shared.start' "$BTOOLSALL" "$UITESTALL" "$SRC" "$LIBALL" | awk -F: '{s+=$2} END {print s}')" = 5 ] \
   && [ "$(grep -c 'MomentLiveOps.shared.end' "$BTOOLSALL" "$UITESTALL" "$SRC" "$LIBALL" | awk -F: '{s+=$2} END {print s}')" = 6 ] \
   && [ "$(grep -c 'MomentLiveOps.shared.update' "$UITESTALL")" = 1 ] \
   && has 'liveLongOpTools' "$BTOOLSALL"; then
  ok "B34-6 实况挂点计数与 §5.3 表一致（start 5 / end 6 / update 1）"
else
  bad "B34-6 实况挂点漂移"
fi
# B34-7 Diag 五式齐备（OPS live start/update/end/
# skip/grace）且节流常量 5s 与 staleDate 600 在位。
if has 'OPS live start' "$LIVEOPS" \
   && has 'OPS live update' "$LIVEOPS" \
   && has 'OPS live end' "$LIVEOPS" \
   && has 'OPS live skip' "$LIVEOPS" \
   && has 'OPS live grace' "$LIVEOPS" \
   && has 'addingTimeInterval(600)' "$LIVEOPS"; then
  ok "B34-7 OPS live Diag 五式 + staleDate 口径在位"
else
  bad "B34-7 OPS live Diag 不完整"
fi
# B34-8 BGTask 与通知面：注册点在 App.init、两
# handler 消费点（快照清理 / OPS 拉取）在位、桥
# 设置页通知开关接线。
if has 'MomentLiveOps.registerBackgroundTasks()' "$SRC" \
   && has 'pruneForBackground' "$LIVEOPS" \
   && has 'OpsDirectives.refreshInBackground' "$LIVEOPS" \
   && has 'bridge.notify' "$BSET" \
   && has 'MomentLiveOps.setNotifyEnabled' "$BSET"; then
  ok "B34-8 BGTask 注册/消费 + 通知开关在位"
else
  bad "B34-8 BGTask 或通知面缺失"
fi
# B34-9 语言包新键五份齐备（liveops.* 七键：
# 标题四键 + 实况设计批步名三键；+
# bridge.notify 两键，键数守恒由 [9] 另锁）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  for k in liveops.bridge_op liveops.export liveops.import \
           liveops.scenario liveops.done liveops.failed \
           liveops.running \
           bridge.notify bridge.notify_note; do
    grep -q "\"$k\"" "$f" || miss=1
  done
done
if [ "$miss" = 0 ]; then
  ok "B34-9 liveops/notify 键五语齐备"
else
  bad "B34-9 语言包新键缺份"
fi

echo "[35] MD 预览缓存失效单点（定案 fix_md_cache_stale.md）"
# MD35-1 失效单点：invalidateMdCache 定义恰一处，
# 且函数体内清树与复位 done 两写齐备（同点作废，
# 不变量：done 为真 ⟹ blocks 是 cacheText 的树）。
# 沿革：拆分 B12 后 invalidateMdCache 随
# BlockState 迁 MomentLibrary.swift，取段与
# 计数改指 $LIBRARY（锁内容不变）；mdKind/
# mdBlocks 本体（EditorModel）在 $SRC 不动。
SEG35A=$(awk '/func invalidateMdCache/{f=1} f{print} f&&/^    }$/{exit}' "$LIBALL")
if [ "$(grep -c 'func invalidateMdCache' "$LIBALL")" = 1 ] \
   && printf '%s' "$SEG35A" | grep -q 'mdCacheBlocks = \[\]' \
   && printf '%s' "$SEG35A" | grep -q 'mdCacheDone = false'; then
  ok "MD35-1 失效单点在位（定义 1 处，体内清树 + 复位 done 同点）"
else
  bad "MD35-1 失效单点缺失或体内两写不齐"
fi
# MD35-2 mdKind 失效路径经单点：段内含单点调用、
# 无散点直清；全文件经 block. 的散点直清/直复位
# 为零（mdBlocks 的回填写 = arr / = true 不在
# 此列——那是与命中口径成对的填充半边）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SEG35B=$(awk '/func mdKind/{f=1} f{print} f&&/^    }$/{exit}' "$EMODELALL")
if printf '%s' "$SEG35B" | grep -q 'invalidateMdCache()' \
   && ! printf '%s' "$SEG35B" | grep -q 'mdCacheBlocks = \[\]' \
   && [ "$(( $(grep -c '\.mdCacheBlocks = \[\]' "$SRC") + $(grep -c '\.mdCacheBlocks = \[\]' "$LIBALL") ))" = 0 ] \
   && [ "$(( $(grep -c '\.mdCacheDone = false' "$SRC") + $(grep -c '\.mdCacheDone = false' "$LIBALL") ))" = 0 ]; then
  ok "MD35-2 mdKind 经失效单点（散点直写全仓为零）"
else
  bad "MD35-2 mdKind 未经单点或出现散点直写"
fi
# MD35-2 散点零残留沿革：拆分 B12 后散点直
# 写禁面扩至 $LIBRARY 同查（段内现行点式写
# 恒零、口径不变）。
# MD35-3 mdBlocks 命中/回填口径未动：命中仍以
# done 为凭、解析回填仍置 done（不变量消费半边）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SEG35C=$(awk '/func mdBlocks/{f=1} f{print} f&&/^    }$/{exit}' "$EMODELALL")
if printf '%s' "$SEG35C" | grep -q 'block.mdCacheDone' \
   && printf '%s' "$SEG35C" | grep -q 'block.mdCacheDone = true'; then
  ok "MD35-3 mdBlocks 命中凭 done + 回填置 done 在位"
else
  bad "MD35-3 mdBlocks 命中/回填口径漂移"
fi

echo "[36] 文字大小真跟随防回潮（Dynamic Type 全量实装，impl_dynamic_type_full.md）"
# DT36-1 数字字面字号零回潮：四文件（主 App /
# 救援 / 桥设置 / 标题字段）内 .system(size:<数
# 字 与 UIFont.systemFont(ofSize:<数字 合计恒
# 为白名单 2——MomentApp.capsuleHeight 的行高
# delta 基准字体（未缩放 14 粗体 / 10 各
# 一：缩放基准本身不可缩放，否则 delta 恒
# 零）。跨行写法以 tr 合行后计数；新增字面字
# 号须先改走语义样式 / ScaledMetric / dynFont
# 并在此登记白名单理由。
# 改判注（fix_dynamic_type_follow，2026-11-27）：
# 「改走语义样式」一路已被 0.9.58 真机推翻——
# 语义样式面改系统字号纹丝不动；现行口径见
# [46]：SwiftUI 面一律喂点（编辑链 @Scaled
# Metric、根宿主链 FontHub 派生，fix_home_
# font_hub_follow 改判，见 DT46-7）、UIKit
# 面经 FontFactory + FontHub epoch 重刷。
# 本条只锁数字字面防回潮，机制锁在 [46]。
# 普查面沿革：拆分 B13 后 capsuleHeight 基
# 准字体随 EditorHeaderView 迁 MomentEditor-
# View.swift，普查文件集扩 $EVIEW 对应文件
# （白名单 2 处口径不变）。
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
# DT36-2 字形封顶全集：固定槽内的缩放字形一律封
# 顶至槽宽（min(同源度量, 槽宽)），槽与布局几何
# 不动。位点：min(f20,24)=菜单行/斜杠行图标（槽
# 24）、min(f22,34)=完成胶囊椭圆（槽 46、玻璃裁
# 切）、min(f22,30)=待办勾选（命中槽 44）、
# min(f16,24)=SetRow 图标、min(f17,28)=BackupRow
# 图标、min(f17,24)=双栏行图标、min(f15,28)=天气
# 可见性图标、min(f25,25)=手势图示。计数漂移 =
# 封顶位点增减，须同步报告白名单。
CAP_OK=1
for spec in 'min(f20, 24):2' 'min(f22, 34):1' \
  'min(f22, 30):1' 'min(f17, 24):1'; do
  tok=${spec%:*}; want=${spec#*:}
  [ "$(grep -cF "$tok" "$EVIEWALL")" = "$want" ] \
    || CAP_OK=0
done
# 计数改指沿革：拆分 B11 后设置族四位点随段迁
# MomentSettings.swift（SetRow/BackupRow 图标、
# 天气可见性图标、手势图示，段内各恰一），改自
# $SETVIEWS 计数；余四位点留 $SRC（计数不变）。
# 其后拆分 B13 后余四位点（菜单行/斜杠行图
# 标、完成胶囊、待办勾选、双栏行图标）随编
# 辑器视图族迁 MomentEditorView.swift，整
# 组改自 $EVIEW 计数（计数不变）。
for spec in 'min(f16, 24):1' 'min(f17, 28):1' \
  'min(f15, 28):1' 'min(f25, 25):1'; do
  tok=${spec%:*}; want=${spec#*:}
  [ "$(grep -cF "$tok" "$SETALL")" = "$want" ] \
    || CAP_OK=0
done
if [ "$CAP_OK" = 1 ]; then
  ok "DT36-2 字形封顶全集在位（8 类槽封顶计数守恒）"
else
  bad "DT36-2 字形封顶位点漂移（见 impl_dt_layout_resilience 白名单）"
fi
# DT36-3 文字定高容器零残留：装缩放文字的定高帧
# 已全改最小高/胶囊生长——备份确认双钮（BackupView
# 段 minHeight 44 ×2、全文件 frame(height: 44)
# 零）、诊断日志页（DiagLogPage 段 minHeight 46
# 改判（0.9.107 合流，P-05 合并导入）：合并导入
# 预览底表新增取消钮同式 minHeight 44，BackupView
# 段计数 2→3（仍为生长式 minHeight、非定高残留，
# 判据形态不变）。
# 归零：原导出文字胶囊的生长式 minHeight 随胶囊
# 改图标钮退役——用户 2026-11-28 改判，图标钮定
# 尺寸 46 不装文字、形态由 [59] DL59 锁）、错误
# 徽章钮（minWidth/minHeight 36 胶囊、旧定尺寸零）。
BV36=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETALL")
# 取段沿革：拆分 B4 后 DiagLogPage 迁 MomentDiagView
# .swift 且居文件尾——DL36 改自 $DIAGVIEW 抽至文件尾
# （尾锚 ListBlockView 留 $SRC、无对，语义不变）；
# EB36 随 ErrBadgeOverlay 改指 $DIAG。
DL36=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
EB36=$(awk '/^struct ErrBadgeOverlay/,/^final class DiagLog/' "$DIAG")
if [ "$(( $(grep -cF 'frame(height: 44)' "$SRC") + $(grep -cF 'frame(height: 44)' "$SETALL") ))" = 0 ] \
   && [ "$(echo "$BV36" | grep -cF 'frame(minHeight: 44)')" = 3 ] \
   && [ "$(echo "$DL36" | grep -cF 'frame(minHeight: 46)')" = 0 ] \
   && [ "$(echo "$DL36" | grep -cF 'frame(height: 46)')" = 0 ] \
   && echo "$EB36" | grep -qF 'minWidth: 36, minHeight: 36' \
   && ! echo "$EB36" | grep -qF 'frame(width: 36, height: 36)'; then
  ok "DT36-3 文字定高容器全改生长式（钮/胶囊/徽章）"
else
  bad "DT36-3 文字定高容器有残留或生长式接线缺失"
fi
# DT36-4 列表标记同源缩放：MD 标记框 markerW =
# scaledBase × 1.125（间距账 J20-12 同步；
# scaledBase = FontFactory 按类别缩放的
# baseSize——fix_dynamic_type_follow 改判：旧
# 锚 baseSize 未含类别缩放、与已缩放的正文
# dynFont 脱档，现 em 账基字与正文同档）、编辑列
# 表标记框/嵌套缩进走 ScaledMetric（markerW /
# indentOrdered 在位、旧定宽 18/20 零残留）。
LB36=$(awk '/^struct ListBlockView/,/^struct GalleryBlockView/' "$BVIEWSALL")
# 沿革：拆分 B8 后 MD 支（scaledBase 定义与
# markerW 框）随 MdBlockView 迁 MomentMdViews
# .swift——首腿改指 $MDVIEWS、markerW 框计数
# 改判 $SRC+$MDVIEWS 合计恒 2（编辑列表 1 +
# MD 1，同行算术和式；锁内容不变）。
# 沿革（拆分 B9）：ListBlockView 随块视图余
# 族迁 MomentBlockViews.swift 且居新文件首
# 段——LB36 改自 $BVIEWS 取段、尾锚改新文件
# 内 GalleryBlockView（段内容不变）；markerW
# 框计数改判 $SRC+$BVIEWS+$MDVIEWS 合计恒 2
# （编辑列表 1 随迁 $BVIEWS + MD 1，同行算
# 术和式；锁内容不变）。
if [ "$(grep -cF 'scaledBase * 1.125' "$MDVIEWSALL")" = 1 ] \
   && [ "$(( $(grep -cF 'frame(width: markerW' "$SRC") + $(grep -cF 'frame(width: markerW' "$BVIEWSALL") + $(grep -cF 'frame(width: markerW' "$MDVIEWSALL") ))" = 2 ] \
   && [ "$(grep -cF 'frame(width: 18,' "$SRC")" = 0 ] \
   && [ "$(echo "$LB36" | grep -cF 'frame(width: 20')" = 0 ] \
   && echo "$LB36" | grep -qF 'indentOrdered'; then
  ok "DT36-4 列表标记框与缩进同源缩放（MD + 编辑列表）"
else
  bad "DT36-4 列表标记同源缩放缺失或旧定宽残留"
fi
# DT36-5 导出徽章盒同源缩放：盒随徽章字（caption2
# 同源 f34）缩放、旧定尺寸 34 零残留。
# 沿革：拆分 B13 后导出徽章随 EditorHeader-
# View 迁 MomentEditorView.swift，正腿改指
# $EVIEW、零残留腿改判两文件合计恒 0。
if [ "$(grep -cF 'frame(width: f34, height: f34)' "$EVIEWALL")" = 1 ] \
   && [ "$(( $(grep -cF 'frame(width: 34, height: 34)' "$SRC") + $(grep -cF 'frame(width: 34, height: 34)' "$EVIEWALL") ))" = 0 ]; then
  ok "DT36-5 导出徽章盒 f34 同源缩放"
else
  bad "DT36-5 导出徽章盒未同源或旧定尺寸残留"
fi
# DT36-6 面板/底表限高内滚三点：背景底表（实测
# 高回写 bgSheetH 段内 ≥3 处 + 帧高上限 视口
# − 28）、导出面板（exportPanelH 同机制 + 上限
# 视口 − 67）、链接表单（斜杠层 maxH 传入限高）。
# （取段沿革：拆分 B9 后 GalleryBlockView 随
# 块视图余族迁出 $SRC，HDR36 尾锚改 Editor-
# HeaderView 后下一段界 extension MemoItem
# ——段内容不变：bgSheetH 计数模式在两尾锚
# 间隔内恒零、普查在案。）
# 计数腿沿革：拆分 B13 后四计数腿（viewH-28
# /exportPanelH/viewH-67/linkFormPanel）随
# EditorView 迁 MomentEditorView.swift 改
# 指 $EVIEW（计数口径不变）。
HDR36=$(cat "$EHEADER" "$EVIEW" MomentEditorViewPanels.swift MomentEditorViewContent.swift | awk '/^struct EditorHeaderView/,/^extension MemoItem/')
if [ "$(echo "$HDR36" | grep -cF 'ui.bgSheetH')" -ge 3 ] \
   && [ "$(grep -cF 'ui.viewH - 28' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -cF 'ui.exportPanelH' "$EVIEWALL")" -ge 3 ] \
   && [ "$(grep -cF 'ui.viewH - 67' "$EVIEWALL")" -ge 2 ] \
   && [ "$(grep -cF 'linkFormPanel(maxH: maxH)' "$EVIEWALL")" = 1 ]; then
  ok "DT36-6 限高内滚三点（底表/导出面板/链接表单）"
else
  bad "DT36-6 限高内滚接线缺失（底表/导出/链接表单）"
fi
# DT36-7 固定尺寸文字容器白名单计数锁：以下定尺
# 寸容器经盘点在册（理由见 impl_dt_layout_
# resilience §白名单）——216 菜单面板 ×1（行最小
# 高 + 自然高；2026-12-04 形态 U 前为 ×2：卡菜
# 单层 + 文本族菜单层各一帧，统一后归一、白名
# 单 §3 已先行改判）、246 编辑菜单/导出面板 ×3
# （换行 + 内滚）、188 图文行 ×1（设计截断、全
# 文经编辑可达）、366 图库瓦 ×2（空态占位瓦
# 源行 ×1 + 图瓦源行 ×1；有图态添加瓦曾 +1、
# 2026-11-28 fix_gallery_skeleton_spawn 随瓦
# 形入口退役回 2、白名单同步见该报告）、救援
# 状态行键列 104 ×1（MomentRescue、键值换
# 行）。计数漂移须先改报告白名单再改此锁。
# （沿革：拆分 B9 后 188 图文行与 366 图库瓦
# 两类随块视图余族迁 MomentBlockViews
# .swift，两腿改指 $BVIEWS、计数不变。）
# （沿革：拆分 B13 后 216 菜单面板与 246 编
# 辑菜单/导出面板随编辑器视图族迁 Moment-
# EditorView.swift，两腿改指 $EVIEW。）
RS36=MomentRescue.swift
if [ "$(grep -cF 'frame(width: 216' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -cF 'frame(width: 246' "$EVIEWALL")" = 3 ] \
   && [ "$(grep -cF 'frame(height: 188)' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -cF 'frame(height: 366)' "$BVIEWSALL")" = 2 ] \
   && [ "$(grep -cF 'frame(width: 104' "$RS36")" = 1 ]; then
  ok "DT36-7 固定尺寸文字容器白名单计数守恒（5 类在册）"
else
  bad "DT36-7 白名单计数漂移（先改 impl_dt_layout_resilience 白名单）"
fi
# ── [36] 续二：首页领地韧性补批（impl_dt_home_resilience）──
# DT36-8 标签 chip 定高改最小高（韧性批 §5 登记
# R-1，类 B 手法）：方卡 chip 两体 minHeight
# small ? 18 : 20、行卡 chip minHeight 18，
# 旧定高字面全文件零残留。Web 的 18/20 是行
# 高本体——默认档 minHeight 托底逐值不变，
# AX 档随字生长不被 glassControl 裁字。
if [ "$(grep -cF 'frame(minHeight: small ? 18 : 20)' "$HOMEALL")" = 2 ] \
   && [ "$(grep -cF 'frame(minHeight: 18)' "$HOMEALL")" = 1 ] \
   && [ "$(grep -cF 'frame(height: small ? 18 : 20)' "$HOMEALL")" = 0 ] \
   && [ "$(grep -cF 'frame(height: 18)' "$HOMEALL")" = 0 ]; then
  ok "DT36-8 首页标签 chip 三体最小高生长（18/20 托底）"
else
  bad "DT36-8 chip 最小高缺失或旧定高残留"
fi
# DT36-9 方卡图文区内容驱动下限（登记 R-2）：
# 文区 minHeight 78（默认档内容 ≈76.5 托底
# 恒 78、AX 随字生长、图区让位），旧定高
# 78 零残留；整卡 aspect 与列表交界账
# （22/16）不经此帧。
if [ "$(grep -cF 'frame(minHeight: 78)' "$HOMEALL")" = 1 ] \
   && [ "$(grep -cF 'frame(height: 78)' "$HOMEALL")" = 0 ]; then
  ok "DT36-9 方卡文区 minHeight 78 内容驱动"
else
  bad "DT36-9 方卡文区定高残留或最小高缺失"
fi

echo "[37] 标题提交同步冲刷（会话结束即提交点，定案 fix_title_commit_propagation.md）"
# TC37-1 提交点机制锁：commitTitle 函数体内标题
# 真变更分支只许同步冲刷（saveNow ×1）、不许再
# 走防抖（scheduleSave ×0）——S1 步 3 两遍确定
# 性回读旧标题的根源即提交走了 0.6s 防抖窗。
# 取段沿革：拆分 B13 后 commitTitle 随
# EditorHeaderView 迁 MomentEditorView
# .swift，CT37 取段改指 $EVIEW。
CT37=$(awk '/^private func commitTitle\(\) \{/,/^}/' "$EVIEWALL")
if [ "$(echo "$CT37" | grep -cF 'editor.saveNow()')" = 1 ] \
   && [ "$(echo "$CT37" | grep -cF 'editor.scheduleSave()')" = 0 ]; then
  ok "TC37-1 commitTitle 同步冲刷（saveNow ×1、防抖 ×0）"
else
  bad "TC37-1 commitTitle 提交路径漂移（须 saveNow 同步冲刷）"
fi
# TC37-2 漏斗守恒：commitTitle() 全文件恰 4 处
# （定义 1 + 调用 3：onEndEditing 会话结束 /
# closeEditor 退出 / 驱动 resign 动作）——标题
# 提交不许出现第二漏斗或漏斗外直写。
# 沿革：拆分 B13 后漏斗四处随 EditorHeader-
# View 迁 MomentEditorView.swift，计数改指
# $EVIEW（恰 4 不变）。
if [ "$(grep -cF 'commitTitle()' "$EVIEWALL")" = 4 ]; then
  ok "TC37-2 commitTitle 单漏斗（定义 1 + 调用 3）"
else
  bad "TC37-2 commitTitle 调用面漂移（期望定义 1 + 调用 3）"
fi
# TC37-3 正文流防抖不动：scheduleSave 函数体内
# 0.6s 防抖在位——本批只改标题提交点，不许以
# 缩短/删除防抖冒充根治（正文键入流口径不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SS37=$(awk '/^    func scheduleSave\(\) \{/,/^    }/' "$EMODELALL")
if [ "$(echo "$SS37" | grep -cF '.now() + 0.6')" = 1 ]; then
  ok "TC37-3 scheduleSave 正文流防抖 0.6s 守恒"
else
  bad "TC37-3 scheduleSave 防抖口径漂移"
fi
# TC37-4 镜像不变量：Library.persist 内存储写
# （upsertMemoJson）恒先于内存镜像更新
# （memos[idx] = it）——桥回读读镜像，镜像只许
# 跟随写成功，不许在消费方或提交方提前刷新。
# 取段沿革：拆分 B12 后 persist 随 Library
# 迁 MomentLibrary.swift，PS37 改指
# $LIBRARY（段锚不变）。
PS37=$(awk '/^    func persist\(_ item: MemoItem\) \{/,/^    }/' "$LIBALL")
U37=$(echo "$PS37" | grep -nF 'upsertMemoJson' | head -1 | cut -d: -f1)
M37=$(echo "$PS37" | grep -nF 'memos[idx] = it' | head -1 | cut -d: -f1)
if [ -n "$U37" ] && [ -n "$M37" ] && [ "$U37" -lt "$M37" ]; then
  ok "TC37-4 persist 镜像随写（upsert 先于 memos 更新）"
else
  bad "TC37-4 persist 镜像不变量漂移"
fi

echo "[38] 桥实况调度（原 impl_bridge_live_keepalive 连接态长驻口径退役，改判 fix_live_activity_scheduling：起落只归实际调用 + 静默窗 5s 收口 + 启动清扫）"
# B38-1 桥形态在属性同文件内扩：LiveOpKind 有
# bridge 枚举、opDetail 静态短记字段在位（双
# 目标同编同文件、类型全名不变）。
if has 'case bridge = "bridge"' "$LIVEATTR" \
   && has 'var opDetail: String = ""' "$LIVEATTR"; then
  ok "B38-1 桥会话形态（kind=bridge + opDetail 短记）"
else
  bad "B38-1 桥会话属性形态缺失"
fi
# B38-2 复用单栈：Activity.request 只许在封装
# start 一处单式（ActivityContent 形态）——
# 桥实况不许另起 request；调度段经 start 的
# kind: .bridge 起、判据本体是调度纯核心
# BridgeLiveScheduler（独立文件）。沿革：原
# 16.2 content / 16.1 旧式两式计数 2，2026-
# 11-30 target 抬 17 退役旧式后改判 1（单点判
# 据不变、更严）；同日 fix_live_activity_
# scheduling 改判第三腿：bridgeLiveSync 同步
# 段退役、改锁调度纯核心在位（PRES 等量）。
if [ "$(grep -c 'Activity.request' "$LIVEOPS")" = 1 ] \
   && has 'kind: .bridge' "$LIVEOPS" \
   && has 'struct BridgeLiveScheduler' "$LACT"; then
  ok "B38-2 桥实况复用 LiveOps 单栈（request 单点 + 调度纯核心）"
else
  bad "B38-2 桥实况另起实况栈或调度核心缺失"
fi
# B38-3 起落单点（改判 fix_live_activity_
# scheduling）：旧连接态收敛 syncBridgeLive
# 的定义/调用形态（syncBridgeLive(）全仓零残
# 留（沿革注释提名不计）；起落只在三处——协
# 调器 setState 段含会话终局收口恰 1、分发器
# dispatch 段含工作 began/ended 各恰 1（入
# 口/done 出口）。
SEG38A=$(awk '/func setState/,/^    }/' "$BRIDGEALL")
SEG38B=$(awk '/func dispatch/,/let ctx/' "$BTOOLSALL")
if [ "$(grep -c 'syncBridgeLive(' "$BRIDGEALL" "$LIVEOPS" | awk -F: '{s+=$2} END {print s}')" = 0 ] \
   && [ "$(echo "$SEG38A" | grep -c 'bridgeSessionEnded()')" = 1 ] \
   && [ "$(echo "$SEG38B" | grep -c 'bridgeWorkBegan')" = 1 ] \
   && [ "$(echo "$SEG38B" | grep -c 'bridgeWorkEnded()')" = 1 ]; then
  ok "B38-3 桥实况起落单点（终局收口 + 分发入出钩子 + 旧收敛零残留）"
else
  bad "B38-3 桥实况起落点漂移"
fi
# B38-4 成对量测面：驻留行（dur/socket/live）
# 起表点 + 桥实况起（带触发工作名）/止（带原
# 因）/不可用 Diag 三行在位——无量测不宣称改
# 善的证据面。改判沿革：止行旧式 end state=
# （连接态词）随调度改判为 end reason=（idle-
# timeout/session-end/sweep），PRES 等量。
if has 'BRIDGE bg return dur=' "$BRIDGEALL" \
   && has 'backgroundAt = Date()' "$BRIDGEALL" \
   && has 'BRIDGE live start tool=' "$LIVEOPS" \
   && has 'BRIDGE live end reason=' "$LIVEOPS" \
   && has 'BRIDGE live unavailable' "$LIVEOPS"; then
  ok "B38-4 驻留成对量测 + 桥实况起止 Diag 在位"
else
  bad "B38-4 桥实况量测 Diag 缺失"
fi
# B38-5 边界守恒：宽限到期不打桥实况 waiting
# （expireGrace 段含 bridgeLiveId 跳过）；连通
# 路径（connectNow→handleSocketDown 段）零
# MomentLiveOps 引用——连接不启动不续命实况、
# 实况起落不改变连通语义。
SEG38C=$(awk '/private func expireGrace/,/^    }/' "$LIVEOPS")
SEG38D=$(awk '/private func connectNow/,/private func handleSocketDown/' "$BRIDGEALL")
if [ "$(echo "$SEG38C" | grep -c 'bridgeLiveId')" -ge 1 ] \
   && [ "$(echo "$SEG38D" | grep -c 'MomentLiveOps')" = 0 ]; then
  ok "B38-5 宽限跳过桥实况 + 连通路径零实况依赖"
else
  bad "B38-5 桥实况边界守恒漂移"
fi
# B38-6 呈现与文案：Widget 锁屏面读 opDetail
# （空则不呈现）；会话标题键五语齐备（键数守
# 恒由 [9] 另锁 429）。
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


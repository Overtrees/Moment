# verify_ios 分段 02：组 [16] 至 [24]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[16] MCP 桥 M1+M2（连通 + 语义读写/运维动作，方案 plan_app_mcp_bridge.md，M2 定案 impl_bridge_m2.md）"
# B16-1 桥六文件 + 中继在位，构建名单/链接行齐全（build-app2.sh 桥六遍 .o 全在链接行）。
bridgefiles=1
for f in "$BPROTO" "$BTRANS" "$BRIDGEALL" "$BTOOLSALL" \
         "$BOPSALL" "$BSET" "$RELAY"; do
  [ -f "$f" ] || bridgefiles=0
done
if census @f "$RELAY" 'class BridgeRoom' P @f "$SH" 'bridge_protocol.o' P 'bridge_transport.o' P \
   'bridge_tools.o' P 'bridge_ops.o' P 'bridge_settings.o' P '"$OUT/bridge.o"' P && [ "$bridgefiles" = 1 ]; then
  ok "B16-1 桥六文件 + 中继在位、构建六遍与链接行齐全"
else
  bad "B16-1 桥文件/中继缺失或构建名单不全"
fi
# B16-1b 构建名单集合恒等普查（Phase2/W-d 子线 B，2026-12-07）：
# 原散布各组的构建接线计数钉（文件提及/.o/primary 三类）合并为本普查——
# 构建脚本提及的 Swift 文件集 == 盘上*.swift 集、primary-file 集 == 同集、每文件提及数恒等锚值
# 235（2026-12-17 合流 1.3.8 SZ216 拆 MomentHomeGridEmpty+线M MomentSimHomeGrid 入册各增一遍，233→235；此前 233（2026-12-17 自验批 MomentSimSelfVerify 入册增一遍，232→233；此前 232（2026-12-17 合流 1.3.7/188 SZ216 拆 MomentSimKbCornerDump+MomentSimSearchRotate 入册各增一遍，230→232；此前 230（2026-12-16 合流 1.3.7/187 SZ216 拆四文件 CaretFollow/MdBar/SimKbAvoid/SimSlashSeq 入册各增一遍，226→230；此前 221（2026-12-15 线 G MomentSimCaretJump 入册增一遍，220→221；此前 216（2026-12-12 四支合流 MomentSimNext 入册增一遍，215→216；此前 215（2026-12-11 大合流 sim harness 两新文件 MomentSimAuditMd/MomentSimAuditPlain 入册各增一遍，213→215；此前 212（2026-12-09 SZ216 拆 MomentEditorHeaderCapsule 入册增一遍，211→212；此前 211（2026-12-09 子页大屏批 MomentSubpageLayout 入册增一遍 + DuoRail 补登
# primary/全遍输入/链接增一遍，209→211；此前 209（2026-12-09 合流三新文件 NavSwipeBack/Handoff/InlineHighlight 入册各增一遍，201→204；
# 第五合流 MomentDragLift primary 补登 + SZ216 拆 MomentEditorRunPaste/MomentMdWidthCappedLayout
# 入册各增一遍，204→207；第六合流任务39 MomentMdFace 入册增一遍，207→208；第六合流任务37 MomentIOS27 入册增一遍，208→209；例外登记：LiveOpsWidget 仅小组件遍 2、LiveOpsAttributes 兼两面 211、MomentIOS27 兼 const-values 抽取遍 210）、每.o 提及恰 2（产出 +
# 链接，例外 stub.o 3）。锚值随遍数增减时只改此处一数。
if python3 - "$SH" <<'PYEOF'
import collections, glob, pathlib, re, sys
sh = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
disk = {pathlib.Path(p).name for p in glob.glob("*.swift")}
refs = collections.Counter(re.findall(
    r'"\$HERE/([A-Za-z0-9_]+\.swift)"', sh))
prim = set(re.findall(
    r'primary-file "\$HERE/([A-Za-z0-9_]+\.swift)"', sh))
objs = collections.Counter(re.findall(
    r'"\$OUT/([A-Za-z0-9_]+\.o)"', sh))
exc = {"MomentLiveOpsWidget.swift": 2,
       "MomentLiveOpsAttributes.swift": 329, # 2026-12-30 301回退删A单宿主四文件四遍331→327、锚值同降一档（B/UIDrive/PanelFocus入册账并入）; # 2026-12-29 波0去玻璃SZ216拆MomentMdFaceTokens入册增一遍兼两面+1； 2026-12-29 单宿主三文件入册增三遍兼两面+3； 2026-12-29 MomentScrollArm入册增一遍兼两面+1； 2026-12-28 线N SZ216八文件拆分增八遍兼两面+8； 2026-12-28 线N三新文件入册增三遍兼两面+3； 2026-12-28 compose-real新文件入册增一遍兼两面+1；2026-12-28 骨架三期Skeleton新文件入册增一遍兼两面+1；2026-12-28 configLayout新文件入册增一遍兼两面+2且HEAD实测锚漂移校正310→312；2026-12-28 SZ216拆MomentGlass增一遍兼两面+2锚值305→307；276三期HostOps遍入册增一遍+net/ai/trigger/command六遍锚值298→304，Attributes兼两面+2=306；276 net两新文件入册增两遍296→298，Attributes兼两面+2=300；275合批校正：295遍入册锚值未同步（289→295）+二期配置契约新文件入册增一遍→296，Attributes兼两面+2=298；锁定批新文件入册增一遍 290→291； # 状态优先四面批三新文件入册增三遍 287→290； # 阶段五两新文件入册增两遍 283→285；阶段四三新文件入册增三遍 280→283；阶段三三新文件入册增三遍 277→280； # 261 MomentEditorScrollRestore入册增一遍 276→277； SZ216拆MomentEditorUI入册增一遍 275→276；线CM SZ216拆MomentSpotlightScene入册增一遍 273→274；线CJ SZ216拆MomentSpotlight入册增一遍 272→273；  # 线BU2 移除 Perf 两文件减两遍 274→272；线BM SZ216拆MomentSimCaretAnchor入册增一遍 273→274；fix_release191 SZ216拆MomentBridgeExportProbeHeader入册增一遍 268→269；fix_release191 SZ216拆MomentExportSharePreview入册增一遍 267→268；fix_release191 SZ216拆MomentBridgeExportFailProbe入册增一遍 266→267；fix_listswipe_phase3_frame SZ216拆MomentSimHomeListSwipe 入册增一遍 260→261
       "MomentIOS27.swift": 328, # 2026-12-29 波0去玻璃SZ216拆MomentMdFaceTokens入册增一遍兼const遍+1； 2026-12-29 单宿主三文件入册增三遍兼const遍+3； 2026-12-29 MomentScrollArm入册增一遍兼const遍+1； 2026-12-28 线N SZ216八文件拆分增八遍兼const遍+8； 2026-12-28 线N三新文件入册增三遍兼const遍+3； 2026-12-28 compose-real新文件入册增一遍兼const遍+1；2026-12-28 骨架三期Skeleton新文件入册增一遍兼const遍+1；2026-12-28 configLayout新文件入册增一遍兼const遍+1且HEAD实测锚漂移校正309→311；2026-12-28 SZ216拆MomentGlass增一遍锚值305、IOS27兼const遍+1=306；锚值304、IOS27兼const遍+1=305；276 net增两遍锚值298、IOS27兼const遍+1=299；275合批校正同上：锚值296、IOS27兼const遍+1=297；锁定批新文件入册增一遍 289→290； # 状态优先四面批增三遍 286→289； # 阶段五增两遍 282→284；阶段四增三遍 279→282；
       "MomentBridgePluginSettings.swift": 327,
       "MomentBridgeUIDriveTools.swift": 314} # 2026-12-30 ui_drive四件入册较晚、仅314遍输入集含本文件（301回退实测） # 2026-12-29 波0去玻璃SZ216拆MomentMdFaceTokens入册增一遍与锚值同328； 2026-12-29 单宿主三文件入册增三遍与锚值同327； 2026-12-29 MomentScrollArm入册增一遍与锚值同324； 2026-12-28 线N SZ216八文件拆分增八遍与锚值同323； 2026-12-28 线N三新文件入册增三遍与锚值同315； 2026-12-28 compose-real新文件入册增一遍与锚值同312；2026-12-28 骨架三期Skeleton新文件入册增一遍与锚值同311；2026-12-28 configLayout新文件入册增一遍与锚值同310（HEAD实测锚308漂移一并校正）；2026-12-28 SZ216拆MomentGlass增一遍与锚值同305；与锚值同304；276 net增两遍与锚值同298；275合批校正同上与锚值同296；锁定批增一遍与锚值同 289 # 状态优先四面批增三遍 285→288 # 阶段五两新遍输入集含本文件、提及数与锚值同 283
bad = []
if set(refs) != disk:
    bad.append(f"refs-disk={sorted(set(refs) ^ disk)}")
if prim != disk:
    bad.append(f"primary-disk={sorted(prim ^ disk)}")
for name in sorted(disk):
    want = exc.get(name, 327) # 2026-12-30 301回退锚值328→327; # 2026-12-29 波0去玻璃SZ216拆MomentMdFaceTokens入册增一遍327→328； 2026-12-29 单宿主三文件入册增三遍324→327； 2026-12-29 MomentScrollArm入册增一遍323→324； 2026-12-28 线N SZ216八文件拆分增八遍315→323； 2026-12-28 线N Attachments/Compose/SelectAll入册增三遍312→315； 2026-12-28 compose-real新文件入册增一遍311→312；2026-12-28 骨架三期Skeleton新文件入册增一遍310→311；2026-12-28 configLayout骨架新文件入册增一遍309→310（HEAD实测锚308已漂移一并校正）；2026-12-28 PluginTools/StoreFilter primary 两遍入册306→308 # 2026-12-28 天气根治拆配置表单新文件入册增一遍305→306（天气页删与三期文件净零） # 2026-12-28 SZ216拆MomentGlass增一遍304→305；276三期新文件六遍+HostOps遍入册锚值298→304；276 net两新文件入册增两遍296→298；275合批校正：98b0584a构建名单入册295遍锚值未同步289→295+二期配置MomentBridgePluginConfig入册增一遍295→296；锁定批新文件入册增一遍 288→289； # 状态优先四面批三新文件入册增三遍 285→288； # 持续处理新文件入册增一遍 284→285； # 2.0.0 UIDrive拆分入册增一遍 283→284；  # 阶段五 MomentBridgeEvents/PluginIndex 入册增两遍 281→283；阶段四 MomentBridgePlugin/PluginHost/PluginSettings 入册增三遍 278→281；阶段三 MomentBridgeCrypto/BodyTools/Batch 入册增三遍 275→278； 261 MomentEditorScrollRestore入册增一遍 274→275； SZ216拆MomentEditorUI入册增一遍 273→274；线CM SZ216拆MomentSpotlightScene入册增一遍 271→272；线CJ SZ216拆MomentSpotlight入册增一遍 270→271；  # 线BU2 移除 Perf 两文件减两遍 272→270；线BM SZ216拆MomentSimCaretAnchor入册增一遍 271→272；fix_release191 SZ216拆MomentBridgeExportProbeHeader入册增一遍 266→267；fix_release191 SZ216拆MomentExportSharePreview入册增一遍 265→266；fix_release191 SZ216拆MomentBridgeExportFailProbe入册增一遍 264→265；fix_listswipe_phase3_frame SZ216拆MomentSimHomeListSwipe 入册 258→259；线AD SZ216拆MomentSimSettle 入册 257→258；线W入册 MomentSimKbEmptyTail+MomentSimWatchdog+MomentLibraryWatchdog+MomentEditorRunLayoutFill 251→255；SZ216拆MomentSimBgColorHold入册 250→251；SZ216拆MomentSimKbSlashInsert入册 249→250
    if refs[name] != want:
        bad.append(f"{name} refs={refs[name]} want {want}")
for name, n in sorted(objs.items()):
    want = 3 if name == "stub.o" else 2
    if n != want:
        bad.append(f"{name} refs={n} want {want}")
for b in bad:
    print("  B16-1b FAIL", b)
sys.exit(1 if bad else 0)
PYEOF
then
  ok "B16-1b 构建名单集合恒等（提及集/primary 集 == 盘上 Swift 集、提及数恒等、.o 恰 2）"
else
  bad "B16-1b 构建名单集合漂移（见上 B16-1b 行）"
fi
# B16-2 默认关 + 凭据落点：开关读 UserDefaults bridgeEnabled（缺省 false）；配对凭据类键只许出现在
# Keychain 段，UserDefaults 调用零混入。
if census @f "$BRIDGEALL" 'forKey: "bridgeEnabled"' P 'setEnabled' P @f "$BSET" 'bridge.setEnabled' P \
   && ! grep -E 'UserDefaults[^)]*(pairingId|scopes|clientKey)'  "$BRIDGEALL" "$BPROTO" "$BTRANS" "$BTOOLSALL"  "$BOPSALL" "$BSET" >/dev/null 2>&1; then
  ok "B16-2 默认关在位、凭据零 UserDefaults"
else
  bad "B16-2 默认关/凭据落点不对"
fi
# B16-3 工具集边界（M3a 改写，U3 批增补，快照恢复批再增补，M3c 批再增补，导出重写批增补
# export_probe，量测口径统一批增补metrics_open_settle/metrics_input_latency，审，方案 §12.1/附录
# B.3）在桥文件与中继的
toolsok=1
for t in bridge_status app_state diag_tail \
         diag_search export_probe export_fail_probe notes_list notes_search notes_get \
         ops_get_effective ops_get_sources ops_refresh \
         ops_validate ops_command_preview \
         ops_command_issue ops_command_revoke \
         ops_command_status rescue_status \
         rescue_try_normal_start rescue_arm_safe_mode \
         rescue_clear_caches rescue_open_readonly \
         settings_get \
         settings_set_language settings_set_toggle \
         settings_clear_weather_key notes_soft_delete \
         notes_restore_deleted notes_delete_permanent \
         editor_delete_block editor_move_block \
         editor_open editor_get_state \
         editor_focus_block editor_save_now \
         uitest_list_surfaces uitest_run \
         uitest_get_result uitest_measure \
         scenarios_list scenarios_run \
         scenarios_get_result metrics_create_settle \
         metrics_drag_trace metrics_open_settle \
         metrics_input_latency backup_restore_snapshot \
         notes_create editor_insert_block \
         editor_update_block editor_set_block_type \
         notes_batch export_note events_subscribe \
         events_unsubscribe events_poll \
         diag_stream_snapshot queue_list \
         queue_result plugins_list plugin_config_get \
         plugins_run plugins_manage notes_update_meta \
         backup_snapshots_list ui_drive_tap \
         ui_drive_scroll ui_drive_input \
         ui_drive_compose; do # 301 ui_drive四件补枚举与toolNames69件镜像
  grep -q "\"$t\"" "$BPROTO" || toolsok=0
done
# 阶段三改判（2026-12-26 裁定 A）：正文四件+批量
# 已入册，旧「零注册」判据退役，改判强制加密帧
# 在位（e2e_required/e2e_decrypt_failed 双码）。
bcode=$(grep -v '^[[:space:]]*//' "$BPROTO" "$BTRANS" \
        "$BRIDGEALL" "$BTOOLSALL" "$BOPSALL" "$BSET" "$RELAY")
forbidok=1
case "$bcode" in *e2e_required*) ;; *) forbidok=0 ;; esac
case "$bcode" in *e2e_decrypt_failed*) ;; *) forbidok=0 ;; esac
if [ "$toolsok" = 1 ] && [ "$forbidok" = 1 ]; then
  ok "B16-3 工具清单逐名齐全、正文写强制加密帧在位（阶段三改判）"
else
  bad "B16-3 工具清单漂移或加密帧门缺失"
fi
# B16-4 BRIDGE 打点清单（方案 §9.5）：start/state/pairing_started/paired/tool/tools_rejected/ops_ref
# resh/revoked/error 齐全。
if census @f "$BRIDGEALL" 'BRIDGE start enabled=' P 'BRIDGE state ' P 'BRIDGE pairing_started fp=' P \
   'BRIDGE paired scopes=' P 'BRIDGE tool ' P 'BRIDGE tools_rejected reason=ops_disabled' P \
   'BRIDGE error code=' P 'BRIDGE revoked via=' P @f "$BOPSALL" 'BRIDGE ops_refresh source=' P; then
  ok "B16-4 BRIDGE 打点清单齐全"
else
  bad "B16-4 BRIDGE 打点缺项"
fi
# B16-5 OPS guard：桥步名登记 + 协调器启动消费isDisabled(OpsStep.bridge)；安全模式受限分发在位。
if census @f "$OPS" 'static let bridge = "MCP桥"' P @f "$BRIDGEALL" 'isDisabled(OpsStep.bridge)' P @f \
   "$BTOOLSALL" 'safe_mode_limited' P; then
  ok "B16-5 桥步 OPS guard + 安全模式受限分发在位"
else
  bad "B16-5 桥步 guard/受限分发缺失"
fi
# B16-6 OPS 三层回读源：bootApplied 快照（判定入口落点）+ 三层键 + effectiveFrom=next_launch。沿革：
# 拆分 B12 后 bootAppliedOps 快照随Library 迁 MomentLibrary.swift，两腿改指
if census @f "$LIBALL" 'bootAppliedOps' P 'bootAppliedOps = OpsDirectives.cached()' P @f "$BOPSALL" \
   '"bootApplied"' P '"currentCache"' P '"lastFetch"' P '"next_launch"' P @f "$OPS" 'fetchWithOutcome' P; then
  ok "B16-6 OPS 三层回读 + bootApplied 快照 + refresh 逐源结果在位"
else
  bad "B16-6 三层回读/bootApplied/逐源结果缺失"
fi
# B16-7 设置接线：桥行 + 桥页构造在位。
# P-07 改判（2026-12-03）：桥行自根数据组收进高级页——根侧接线改 Sub.advanced+ 高级行 + AdvancedView
# 构造点，桥行零增量、判据逐项不变）。
B167OUT=$(python3 - "$SETALL" "$BSET" <<'PYEOF'
import sys
sv = open(sys.argv[1], encoding="utf-8").read()
bset = open(sys.argv[2], encoding="utf-8").read()
adv = open("MomentSettingsAdvanced.swift",
           encoding="utf-8").read()
problems = []
for lit, src, where in (
        ("case .bridge", sv, "SETALL"),
        ('"settings.bridge"', sv, "SETALL"),
        ("BridgeSettingsView(", sv, "SETALL"), # 线N改判：构造带onOpenPermissions互链参
        ("struct BridgeSettingsView", bset, "BSET")):
    if lit not in src:
        problems.append(f"{where} missing {lit}")
if problems:
    print("B16-7 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("B16-7 OK")
PYEOF
)
if [ "$B167OUT" = "B16-7 OK" ]; then
  ok "B16-7 根桥行 + 桥页接线在位（2026-12-26 入口去重改判）"
else
  bad "B16-7 设置接线缺失：$B167OUT"
fi
# B16-8 配对身份稳定 + 待配对会话落盘（根治，定案 fix_bridge_pairing_state.md）：pending会话存
# Keychain（pendingPairingId 落点）；开始配对先查已 paired 守卫与 pending 复用，未过期不得新铸 pid。
if census @f "$BRIDGEALL" 'var pendingPairingId' P 'kcSet("pendingPairingId"' P 'persistPending(session)' P \
   'connectNow(reason: "begin_guard")' P 'begin_resume' P 'func dropPending' P 'clearPendingPairing' P; then
  ok "B16-8 待配对会话落盘 + 身份不轮换守卫在位"
else
  bad "B16-8 会话落盘/身份守卫缺失"
fi
# B16-9 状态校准时点 + 先问中继再谈过期（根治同案）：revalidatePairing
# 单点在位且调用点≥4（启动/开关/回前台/开始配对/设置页）；设置页 onAppear 接线；queryPairingStatus
# 内pair/status 查询行必须在本地过期日志行之前（本地时钟不得抢先判死）。
seg=$(sed -n '/private func queryPairingStatus/,/private func finishPairing/p' "$BRIDGEALL")
qpos=$(echo "$seg" | grep -n 'pair/status' | head -1 | cut -d: -f1)
epos=$(echo "$seg" | grep -n 'BRIDGE pairing_expired' | head -1 | cut -d: -f1)
# 硬编清理 A 路：下限认四校准时点上下文集派生（启动/开关/回前台/开始配对逐点在位）。
ha_b169=$(partA ge "$BRIDGEALL" 'revalidatePairing()' 'setState("pairing", reason: "start")' 'func setEnabled' 'connectNow(reason: "foreground")' 'reason: "begin_recheck")')
if census @f "$BRIDGEALL" 'func revalidatePairing' P 'revalidatePairing()' ">=$ha_b169" 'identity.pairingId = p.id' \
   P 'connectNow(reason: "paired")' P @f "$BSET" 'bridge.revalidatePairing()' P && [ -n "$qpos" ] \
   && [ -n "$epos" ] && [ "$qpos" -lt "$epos" ] && [ "$ha_b169" -gt 1 ]; then
  ok "B16-9 校准时点齐全 + 先问中继 + 落盘连接同点"
else
  bad "B16-9 校准时点/查询次序/同点落盘缺失"
fi
# B16-10 能力门（M2）：分发器 write/ops 两集合 +scope_denied 前置拦截双分支；中继同表门 +写面超时
# 30s。
# 硬编清理 A 路：下限认四能力门上下文集派生（write/ops/uitest/场景逐门在位）。
ha_b1610=$(python3 -c "import sys;print(open(sys.argv[1]).read().count('code: \"scope_denied\"'))" "$BTOOLSALL")
if census @f "$BTOOLSALL" 'static let writeScopeTools' P 'static let opsScopeTools' P 'code: "scope_denied"' \
   ">=$ha_b1610" @f "$RELAY" 'WRITE_SCOPE_TOOLS' P 'WRITE_TIMEOUT_MS = 30000' P && [ "$ha_b1610" -gt 1 ]; then
  ok "B16-10 能力门双层（write/ops 集合 + scope_denied + 中继同表/写超时）"
else
  bad "B16-10 能力门缺失或中继门不同步"
fi
# B16-11 两段提交（M2，方案 §7.3）：twoStageTools+ actionToken 签发 + confirmation_required；永删段
# confirmMemoId 逐字校验。
if census @f "$BTOOLSALL" 'static let twoStageTools' P '"actionToken": token' P \
   'code: "confirmation_required"' P 'args["confirmMemoId"] as? String == id' PF; then
  ok "B16-11 两段提交（令牌绑定 + confirmation_required + 永删 id 逐字校验）"
else
  bad "B16-11 两段提交机制缺失"
fi
# B16-12 快照先行（M2，方案 §9.3）：只读 FFI 句柄直调 exportBackup 落 bridge-snapshots；桥六文件
# exportZip( 零出现（不污染备份新鲜度）。
if census @f "$BTOOLSALL" 'openReadonly' P 'exportBackup' P 'bridge-snapshots' P 'exportZip(' A @f "$BPROTO" \
   'exportZip(' A @f "$BTRANS" 'exportZip(' A @f "$BRIDGEALL" 'exportZip(' A @f "$BOPSALL" 'exportZip(' A @f \
   "$BSET" 'exportZip(' A; then
  ok "B16-12 写前快照只读直调 + 桥内零 exportZip"
else
  bad "B16-12 快照链缺失或桥内混入 exportZip"
fi
# B16-13 幂等与守卫（M2）：paramsHash 同口径、幂等冲突/修订冲突错误码、guardedMemo docHash守卫在位。
if census @f "$BTOOLSALL" 'static func paramsHash' P 'code: "idempotency_conflict"' P \
   'code: "revision_conflict"' P 'func guardedMemo' P; then
  ok "B16-13 幂等回放/冲突 + docHash 守卫在位"
else
  bad "B16-13 幂等/守卫机制缺失"
fi
# B16-14 安全模式受限集（M2，方案 §9.6 八件逐名；M3c 改判九件：rescue_open_readonly 入集——
# 出安全模式方向的救援动作、与 try_normal 同族，其语境只在安全模式、不入集集外，见
# feat_bridge_m3c.md）；try_normal
safeset=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort | tr '\n' ' ')
if census @f "$BOPSALL" 'code: "not_in_safe_mode"' P 'RESCUE action normal-retry via=bridge' P \
   'recordRescueAction("normal-retry")' P \
   && [ "$safeset" = "app_state bridge_status diag_search diag_tail ops_get_effective ops_refresh rescue_open_readonly rescue_status rescue_try_normal_start " ]; then
  ok "B16-14 受限集九件（§9.6 八件 + M3c 只读打开）+ try_normal 桥路径留痕"
else
  bad "B16-14 受限集漂移或 try_normal 路径缺失"
fi
# B16-15 清单三方一致（仓内两侧）：BPROTO toolNames 与中继 TOOLS 名集合恒等
# （连接器 ALLOWED_TOOLS 已由快照恢复批同步 backup_restore_snapshot、M3c 批
protonames=$(sed -n '/static let toolNames/,/\]/p' "$BPROTO" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort)
relaynames=$(awk '/^const TOOLS = \[/{f=1} f{print} f&&/^\];/{exit}' "$RELAY" \
  | grep -o 'name: "[a-z_]*"' | sed 's/name: "//; s/"$//' | sort)
if [ -n "$protonames" ] && [ "$protonames" = "$relaynames" ]; then
  ok "B16-15 App/中继工具清单集合恒等（diff 空）"
else
  bad "B16-15 App/中继工具清单不一致"
fi
# B16-16 设置写白名单（M2，线N改判G2扩三键）：toggleRegistry 只含 diagAutodel/recycleAutopurge/diagTrace；天气 key
# 只有清（removeObject自填覆盖）无写——桥六文件 weatherKey_ 仅此一处落点。
tgset=$(sed -n '/static let toggleRegistry/,/\]/p' "$BTOOLSALL" \
  | grep -o '"[a-zA-Z_]*"' | tr -d '"')
wkline=$(grep -h 'clearCustomKey' "$BPROTO" "$BTRANS" \
  "$BRIDGEALL" "$BTOOLSALL" "$BOPSALL" "$BSET")
if census @e wkline "$wkline" 'clearCustomKey(provider)' P && [ "$tgset" = "diagAutodel
recycleAutopurge
diagTrace" ] \
   && [ "$(echo "$wkline" | wc -l | tr -d ' ')" = 1 ]; then
  ok "B16-16 开关白名单三键 + 天气 key 只清不写"
else
  bad "B16-16 设置写白名单漂移或出现经桥写天气 key 路径"
fi
# B16-17 布防入册机制（M2 §7.3 接线批）：rescue_arm_safe_mode 同在 ops 能力集、两段集、
# 数据写管线集（幂等辖面）；处理器在BOPS（标记写 + Diag 登记行 + next_launch 口
OPSEG=$(sed -n '/static let opsScopeTools/,/\]/p' "$BTOOLSALL")
TSSEG=$(sed -n '/static let twoStageTools/,/\]/p' "$BTOOLSALL")
DWSEG=$(sed -n '/static let dataWriteTools/,/\])/p' "$BTOOLSALL")
SLSEG=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL")
if census @e OPSEG "$OPSEG" '"rescue_arm_safe_mode"' P @e TSSEG "$TSSEG" '"rescue_arm_safe_mode"' P @e DWSEG \
   "$DWSEG" '"rescue_arm_safe_mode"' P @e SLSEG "$SLSEG" '"rescue_arm_safe_mode"' A @f "$BOPSALL" \
   'func rescueArmSafeMode' P 'RESCUE arm set id=' P '"next_launch"' P 'code: "arm_write_failed"' P @f \
   "$RELAY" '"rescue_arm_safe_mode"' P 'OPS_SCOPE_TOOLS = new Set(\[.*rescue_arm_safe_mode' P; then
  ok "B16-17 布防入册（ops/两段/幂等三集 + 处理器 + 中继同表 + 受限集不收）"
else
  bad "B16-17 布防入册机制缺失或集合漂移"
fi
# B16-18 桥稳定性·App 侧（fix_bridge_stability）：传输层代次作用域（迟到回调验代次、
# 旧代不碰新连接状态）+ 前台 5s 探活 + 路径看门狗 + 用户可见触发重置退避 +
# 连接生命周期打点（connect /
if census @f "$BTRANS" 'private var generation' P 'guard gen == self.generation' P 'reason: "send_error"' P \
   'func sendPing' A @f "$BRIDGEALL" 'func probeLiveness' P 'probe_timeout' P 'NWPathMonitor' P \
   'connectNow(reason: "path")' P 'if reason != "backoff" { backoffAttempt = 0 }' P 'BRIDGE connect reason=' \
   P 'BRIDGE session down reason=' P; then
  ok "B16-18 桥稳定性 App 侧（代次传输 + 前台探活 + 路径看门狗 + 退避重置 + 生命周期打点）"
else
  bad "B16-18 桥稳定性 App 侧机制缺失"
fi
# B16-19 桥稳定性·中继侧（fix_bridge_stability）：选连按 epoch/新鲜度 + 逐 socket lastSeenAt
# 僵尸判定 + pending 按连接打标隔离 + webSocketError处理器 + 等设备短窗 + alarm 僵尸回收；no-device
if census @f "$RELAY" 'STALE_SOCKET_MS' P 'WAIT_DEVICE_MS' P 'att.lastSeenAt' P 'entry.ws === ws' P \
   'failPendingFor' P 'webSocketError' P 'setAlarm' P '"no live device connection", true' P; then
  ok "B16-19 桥稳定性中继侧（选连/僵尸判定/pending 隔离/等设备窗/alarm 回收）"
else
  bad "B16-19 桥稳定性中继侧机制缺失"
fi
# B16-20 桥续连根治（fix_bridge_reconnect_flow）：R1 会话恢复令牌（App：Keychain 同级落盘 +resume
# 首帧 + challenge 持留/补答 + resume ok/fallback 打点 + 吊销清令牌；中继：只存
PROBESEG=$(sed -n '/private func probeLiveness/,/^    }$/p' "$BRIDGEALL")
PINGSEG=$(sed -n '/control === "ping"/,/^      }$/p' "$RELAY")
PRESSEG=$(sed -n '/presence \/ incident_hint/,/return;/p' "$RELAY")
if census @f "$BRIDGEALL" 'kcGet("resumeToken")' P 'func clearResumeToken' P '"moment.control": "resume"' P \
   'resumeInFlight' P 'heldChallengeNonce' P 'func answerChallenge' P 'BRIDGE resume ok' P \
   'BRIDGE resume fallback' P 'relayScopes = granted' P 'func updateScopes' P 'func finishProbeIfSatisfied' P @e PROBESEG \
   "$PROBESEG" 'linkState == "connected"' P '.now() + 2' PF @f "$RELAY" 'RESUME_TTL_MS' P 'resumeTokenHash' \
   P 'hashEqualHex' P 'async completeAuth' P 'control === "resume"' P 'resume_rejected' P @e PINGSEG \
   "$PINGSEG" 'this.record()\|saveRecord' A @e PRESSEG "$PRESSEG" 'this.record()\|saveRecord' A; then
  ok "B16-20 桥续连根治（R1 令牌轮换/回退/吊销 + R2 ping/presence 零存储 + A2 探活三修正 + A3 scopes 条件写）"
else
  bad "B16-20 桥续连根治机制缺失"
fi
# B16-23 快照恢复入册机制（M3 backup_restore_snapshot，定案 impl_bridge_backup_restore.md）：
# 锁机制面不锁文案——ops/两段/数据写管线三集在位 + 受限集不收（§9.6）；处理器在 BRESTORE
if census @e OPSEG "$OPSEG" '"backup_restore_snapshot"' P @e TSSEG "$TSSEG" '"backup_restore_snapshot"' P @e \
   DWSEG "$DWSEG" '"backup_restore_snapshot"' P @e SLSEG "$SLSEG" '"backup_restore_snapshot"' A @f \
   "$BRESTORE" 'func restoreSnapshot' P 'takeSnapshot(' P 'backup_restore_snapshot:pre' P \
   'code: "snapshot_not_found"' P 'code: "snapshot_failed"' P 'EditorSeatRegistry.shared' P @f "$BTOOLSALL" \
   'func snapshotRecord' P @f "$LIBALL" 'func bridgeRestoreFromSnapshot' P @f "$RELAY" \
   '"backup_restore_snapshot"' P 'OPS_SCOPE_TOOLS = new Set(\[.*backup_restore_snapshot' P; then
  ok "B16-23 快照恢复入册（ops/两段/管线三集 + 恢复前强制快照 + 双码 + 在席守卫 + 内部同路 + 中继同表 + 构建接线）"
else
  bad "B16-23 快照恢复入册机制缺失或集合漂移"
fi
# B16-23 两沿革：计数锁随构建登记增 library遍改判 51→52（拆分 B12）、增 editorview遍改判
# 52→53（拆分 B13）、增 editormodel遍改判 53→54（拆分 B14）、增 icons release_0.9.123.md §二）。
BQR=MomentBridgeQR.swift
PAIRSEG=$(sed -n '/func pairingURL/,/^    }$/p' "$BRIDGEALL")
# 方案 A 单卡聚焦改判：待配对呈现抽 pairPending/
# pairIdentity/pairGrant 三函数，取段随迁。
PENSEG=$(sed -n '/func pairPending/,/var pairDivider/p' MomentBridgeExtUX.swift)
# 硬编清理 A 路：总数认具名查询项集派生（pid/fp 两项逐项在位、无第三项）。
ha_qr=$(cntAV 'URLQueryItem(name:' "$PAIRSEG")
if census @f MomentBridgeExtUX.swift 'pairingURL()' =1 'makePairingQRImage(url.absoluteString)' P @f "$SH" 'bridge_qr.o' P \
   @e PAIRSEG "$PAIRSEG" 'URLQueryItem(name: "pid"' P 'URLQueryItem(name: "fp"' P 'URLQueryItem' "=$ha_qr" \
   && [ -f "$BQR" ] && [ "$ha_qr" -gt 1 ]; then
  ok "B16-QR-1 二维码载荷单源（pairingURL 恰 pid+fp、设置页引用恰一处、构建名单齐）"
else
  bad "B16-QR-1 二维码载荷单源锁缺失"
fi
if census @f "$BQR" 'clientKey\|resumeToken\|privateKey\|keyTag' A @e PAIRSEG "$PAIRSEG" \
   'clientKey\|resumeToken' A && [ -f "$BQR" ]; then
  ok "B16-QR-2 凭据零入码（生成文件 + 构造点函数体）"
else
  bad "B16-QR-2 二维码链出现凭据词"
fi
if census @f MomentBridgeExtUX.swift 'makePairingQRImage' =1 @e PENSEG "$PENSEG" 'makePairingQRImage' P; then
  ok "B16-QR-3 二维码视图恰一处且在待配对分支内"
else
  bad "B16-QR-3 二维码视图位置/计数不对"
fi
if census @e PENSEG "$PENSEG" 'bridge.pair_expires' P 'pending.expiresAtMs' P; then
  ok "B16-QR-4 待配对有效期行在位（pair_expires + expiresAtMs）"
else
  bad "B16-QR-4 待配对有效期行缺失"
fi
# B16-PAIRAPP-1..4 配对 App 内确认（fix_bridge_pairing_inapp）：外跳清零（设置页 openURL 与
# pair_open 引用零残留）、协调器 confirm 单点在位（confirmPairing 直
if census @f MomentBridgeExtUX.swift 'openURL' A 'bridge.pair_open' A 'bridge.pair_confirm' P @f "$BRIDGEALL" \
   'func confirmPairing' P '"/pair/confirm"' P 'BRIDGE pairing_confirmed' P; then
  ok "B16-PAIRAPP-1 App 内确认单点在位 + 外跳清零"
else
  bad "B16-PAIRAPP-1 App 内确认/外跳清零缺失"
fi
if [ "$(grep 'DiagLog' "$BRIDGEALL" | grep -c 'clientKey\|oneTimeClientKey')" = 0 ] \
   && [ "$(grep -c 'oneTimeClientKey' "$BRIDGEALL")" -ge 3 ] \
   && ! grep -q 'kcSet("clientKey"\|kcSet("oneTimeClientKey"' "$BRIDGEALL"; then
  ok "B16-PAIRAPP-2 密钥卫生（Diag 零密钥词、无落盘写点）"
else
  bad "B16-PAIRAPP-2 密钥卫生锁缺失"
fi
# 硬编清理 A 路：认双通道上下文集派生（JSON 确认/表单确认逐道在位）。
ha_pair=$(partA eq "$RELAY" 'room/pair-confirm' 'App 内确认通道' 'const form = await request.formData()' '@end:"/pair/revoke"')
if census @f "$RELAY" 'room/pair-confirm' "=$ha_pair" 'RELAY_VERSION = "1.1.0"' P && [ "$ha_pair" -gt 1 ]; then
  ok "B16-PAIRAPP-3 中继 JSON confirm 通道在位（双通道同入 DO 单点）"
else
  bad "B16-PAIRAPP-3 中继 JSON 通道缺失"
fi
if has 'bridge.pair_cap_view_note' MomentBridgeExtUX.swift \
   && has 'bridge.pair_cap_edit_note' MomentBridgeExtUX.swift \
   && has 'bridge.pair_cap_maintain_note' MomentBridgeExtUX.swift \
   && has 'bridge.key_title' "$BSET" \
   && has 'func dismissClientKey' "$BRIDGEALL"; then
  ok "B16-PAIRAPP-4 勾选面与密钥卡呈现齐（scopes 三行 + 密钥卡 + 关闭单点）"
else
  bad "B16-PAIRAPP-4 呈现面缺失"
fi
# B16-21 OPS 生效口径双轨收敛（S13，fix_ops_effective_scope）：effectiveScope 构造单点（MomentOps
# 定义恰 1 处）+ 两回报面各引用1 次、同名键各 1 处 + 四轴键与六步值齐全。
# 硬编清理 A 路：两回报认配对恒等（构造调用数与字段名数同数）。
ha_eff=$(cntAF 'OpsDirectives.effectiveScopeDict()' "$BOPSALL")
if census @f "$OPS" 'static func effectiveScopeDict' =1 '"launchDecision": "next_launch"' P \
   '"stepGuards": "immediate"' P '"dispatcherTightening": "immediate"' P \
   '"bridgeStartGate": "next_bridge_start"' P 'OpsStep.attachTypes: "immediate"' P \
   'OpsStep.diagFreezePersist: "immediate"' P 'OpsStep.weatherRefresh: "immediate"' P \
   'OpsStep.mathPreheat: "immediate"' P 'OpsStep.bridge: "mixed"' P 'OpsStep.watchdog: "next_launch"' P @f \
   "$BOPSALL" 'OpsDirectives.effectiveScopeDict()' "=$ha_eff" '"effectiveScope"' "=$ha_eff" && [ "$ha_eff" -gt 1 ]; then
  ok "B16-21 OPS effectiveScope 构造单点 + 两回报同名同形 + 轴键/六步齐全"
else
  bad "B16-21 effectiveScope 构造/引用/字段缺失"
fi
# B16-22 单轨漂移文本零残留（退役即删除口径）：旧单轨表述两串在 app
# 源码归零（布防回报的effectiveFrom=next_launch 属实、豁免不动）。
if census @f './*.swift' '本次不生效' A '生效点恒为下次启动' A; then
  ok "B16-22 OPS 单轨漂移文本零残留"
else
  bad "B16-22 漂移文本残留（本次不生效/生效点恒为下次启动）"
fi
# B16-24 清单四方对账（偿还批四 C-3，audit_patch_debt §九.4）：B16-3 只验清单名在 BPROTO在位、
# B16-15 只对 App↔中继两方——本条立全链集合恒等（任一方单向多出/漏失即红并点名）：据面见
# repay_patch_debt_4.md）；② 分发真达：
# ③ 门集两侧恒等：write/ops/uitest 三 scope 集
B1624OUT=$(python3 - "$BPROTO" "$BTOOLSALL" "$RELAY" <<'PYEOF'
import hashlib, os, re, sys
proto = open(sys.argv[1], encoding="utf-8").read()
tools = open(sys.argv[2], encoding="utf-8").read()
relay = open(sys.argv[3], encoding="utf-8").read()
bad = []

def quoted(seg):
    return set(re.findall(r'"([a-z_]+)"', seg))

seg = proto.split("static let toolNames", 1)[1]
app = quoted(seg.split("= [", 1)[1].split("]", 1)[0])
pv = re.search(r'protocolVersion = "([^"]+)"',
               proto).group(1)
rseg = relay.split("const TOOLS = [", 1)[1]
rtools = set(re.findall(r'name: "([a-z_]+)"',
                        rseg.split("\n];", 1)[0]))
if app != rtools:
    bad.append("app!=relay: "
               + ",".join(sorted(app ^ rtools)))
relay_own = quoted(relay.split(
    "const RELAY_TOOLS = new Set([", 1)[1]
    .split("])", 1)[0])
sw = tools.split("switch name {", 1)[1]
# 多名 case 解析（2026-12-30 红子线C 血统）：
# ui_drive 四件以跨行多名 case 分发
# （MomentBridgeTools.swift:942 case
# "ui_drive_tap", "ui_drive_scroll", …:），
# 旧正则 case "x": 只认单名冒号致四件假缺、
# dispatch∪relayOwn!=manifest 假红；分发
# 真达已复核（ui 层门 uiDriveScopeTools
# 前置 scope_denied + 多名 case 直达
# BridgeUIDriveTools.handle），属普查解析
# 漂移非注册缺口。改认 case 子句内全部引号
# 名（单/多名同式），集合恒等判据不变：
# 摘任一工具名仍缺一照红（负对照）。
cases = set()
for clause in re.findall(
        r'case\s+("[a-z_]+"'
        r'(?:\s*,\s*"[a-z_]+")*)\s*:',
        sw.split("\n        default:", 1)[0]):
    cases |= quoted(clause)
if cases | relay_own != app:
    bad.append("dispatch∪relayOwn!=manifest: "
               + ",".join(sorted(
                   (cases | relay_own) ^ app)))
if cases & relay_own:
    bad.append("dispatch∩relayOwn nonempty")

def app_set(name):
    start = re.search(
        r"static let " + name + r": Set<String>",
        tools).start()
    ends = [i for i in (
        tools.find("\n    ]", start),
        tools.find("\n        ])", start)) if i > 0]
    seg = tools[start:min(ends)]
    out = quoted(seg)
    ref = re.search(r"(\w+)\.union", seg)
    if ref:
        out |= app_set(ref.group(1))
    return out

def relay_set(name):
    m = re.search(
        r"const " + name
        + r" = new Set\(\[(.*?)\]\);", relay, re.S)
    return quoted(m.group(1))

for a_name, r_name in [
        ("writeScopeTools", "WRITE_SCOPE_TOOLS"),
        ("opsScopeTools", "OPS_SCOPE_TOOLS"),
        ("uiTestScopeTools", "UITEST_SCOPE_TOOLS")]:
    if app_set(a_name) != relay_set(r_name):
        bad.append(f"scope drift {a_name}")
# 非工具集登记（2026-12-27 改判）：附件句柄 purposes（net/share/ai/read）
# 与开关注册表 toggleRegistry 同住桥工具合读面、非工具门集，旧普查把
# 全合读面 Set<String> 一律当门集致 purposes 假红；登记集外新 Set 仍
# 默认按门集判（新增非工具集须在此登记、不得静默放行）。
NON_TOOL_SETS = {"purposes", "toggleRegistry"}
for name in re.findall(
        r"static let (\w+): Set<String>", tools):
    if name in NON_TOOL_SETS:
        continue
    if not app_set(name) <= app:
        bad.append(f"gate set {name} carries "
                   "non-manifest names")
if not app_set("twoStageTools") <= (
        app_set("opsScopeTools")
        | app_set("uiTestScopeTools")):
    bad.append("twoStage not scope-gated")
digest = hashlib.sha256(
    (pv + "|" + ",".join(sorted(app))).encode()
).hexdigest()
# 69 件清单哈希（2026-12-30 直达 ui_drive
# 四件入册同式复算，待装机桥自办实读复核）。
want_hash=("e66b65912aaae32389de1d0abcd3ec07"
"092c745bfd37b1aaa6e32a7dd457da33")
if digest != want_hash:
    bad.append("manifest hash != runtime-observed")
conn_path = ("../../../../../custom-connectors/"
             "custom.moment-bridge/bin/client.py")
legs = "app/relay/dispatch/scope/hash"
if os.path.exists(conn_path):
    ctext = open(conn_path, encoding="utf-8").read()
    cseg = ctext.split("ALLOWED_TOOLS", 1)[1]
    allowed = quoted(cseg.split("\n}", 1)[0])
    if allowed != app:
        bad.append("connector!=app: "
                   + ",".join(sorted(allowed ^ app)))
    rseg2 = ctext.split("READ_RETRY_TOOLS", 1)[1]
    retry = quoted(rseg2.split("\n}", 1)[0])
    if not retry <= allowed:
        bad.append("READ_RETRY not subset of ALLOWED")
    legs += "/connector"
else:
    legs += "/connector(absent, skipped)"
print(f"B16-24 manifest census: {len(app)} tools, "
      f"legs={legs}")
for b in bad:
    print("B16-24 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B1624CODE=$?
echo "$B1624OUT" | sed 's/^/  /'
if [ "$B1624CODE" = 0 ]; then
  ok "B16-24 工具清单四方对账（端内==中继==连接器 + 分发∪中继自执行==清单 + scope 两侧恒等 + 门集子集 + 清单哈希外部锚）"
else
  bad "B16-24 工具清单对账漂移（见上 B16-24 行）"
fi

echo "[17] 编辑器呈现重构（0.9.50，定案 fix_transition_refactor.md）"
# TRANS 取材改判（尾批 F 道）：转场族拆三件后 $TRANS 改指族合
# 读面 $TRANSALL（核心/SeatNav/TransitionHost），全组共用。
TRANS=$TRANSALL
# T17-1 宿主文件 + 构建集成：文件在位、build 脚本含其编译遍（transition.o）与链接项。
if census @f "$SH" 'MomentEditorTransition.swift' P 'transition.o' P && [ -f "$TRANS" ]; then
  ok "T17-1 转场宿主文件 + 构建集成（编译遍/链接）在位"
else
  bad "T17-1 宿主文件或 build 集成缺失"
fi
# T17-2 UIKit 单一转场：宿主以 pushViewController呈现，转场落点经 transitionCoordinator completion。
if census @f "$TRANS" 'pushViewController' P 'transitionCoordinator' P; then
  ok "T17-2 UIKit push + 转场协调器 completion 在位"
else
  bad "T17-2 宿主未以 UIKit push/协调器落点呈现"
fi
# T17-3 首帧前置：push 前 loadViewIfNeeded + 强制布局一趟（首帧构建落在转场窗外）。
if census @f "$TRANS" 'loadViewIfNeeded' P 'layoutIfNeeded' P; then
  ok "T17-3 首帧前置构建（loadView+layout）在位"
else
  bad "T17-3 首帧前置缺失（构建回落转场窗内）"
fi
# T17-4 认领门三点齐：EditorModel 开门点、块视图认领条件含门、宿主在 completion 后开门。
# 改判（补丁债偿还批一 A-1）：认领条件由updateUIView 内联闭包收口至 attemptInitial-
CLAIMSEG=$(awk '/private func attemptInitialClaim/,/^    }/' "$ETEXTALL")
if census @f "$EMODELALL" 'func openFocusGate' P @t CLAIMSEG "$CLAIMSEG" \
   'ed.wantsInitialFocus, ed.focusGateOpen' P @f "$TRANS" 'openFocusGate()' P; then
  ok "T17-4 认领门三点齐（开门/门控认领/宿主调用）"
else
  bad "T17-4 认领门缺环（认领可能重回转场窗内）"
fi
# T17-5 旧呈现路径零残留：代码行无 nav.dest 的.editor 写入、无 Dest 的 .editor 目的地。
if census @e CODE "$CODE" 'nav\.dest = \.editor' A 'case \.editor' A; then
  ok "T17-5 旧 destination 编辑器路径零残留"
else
  bad "T17-5 旧路径残留（nav.dest=.editor / case .editor）"
fi
# T17-6 新建入口收敛：落焦意图置位全文件恰一处（createAndOpen），旧四处散写已收敛。
n_flag=$( { grep -v '^[[:space:]]*//' "$SRC"; grep -v '^[[:space:]]*//' "$HOMEALL"; } | grep -c 'wantsInitialFocus = true')
if census @f "$HOMEALL" 'func createAndOpen' P && [ "$n_flag" = 1 ]; then
  ok "T17-6 新建四入口收敛 createAndOpen（置位恰 1）"
else
  bad "T17-6 置位计数=$n_flag（应 1）或收敛函数缺失"
fi
# T17-7 TRANSITION 打点：宿主一行四时点在位。
if census @f "$TRANS" 'TRANSITION id=' P 'kind=' P 'claim=' P; then
  ok "T17-7 TRANSITION 打点（build/anim/claim/kb）在位"
else
  bad "T17-7 TRANSITION 打点缺失（下轮无从验单段动画）"
fi
# T17-8 settle claim 段规范化：ok/inwindow 形态（claimSeg）在位、旧 ms 形态零残留。改指沿革：拆分
# B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if census @f "$EMODELALL" 'let claimSeg' P @e CODE "$CODE" 'claim=\(traceMs(traceDest, traceClaim))ms' AF; then
  ok "T17-8 settle claim 段 ok/inwindow 形态（旧 ms 零残留）"
else
  bad "T17-8 settle claim 段未规范化或旧形态残留"
fi
# T17-9 图片页呈现移交宿主：ImagePageView 只在宿主文件构造（MomentApp 内旧构造点零残留），返回出口
# onClose/onBack 接线在位。沿革：拆分 B13 后 onClose/onBack 接线随
if census @f "$TRANS" 'ImagePageView(' P @e CODE "$CODE" 'ImagePageView(' A @f "$EVIEWALL" 'var onClose' P \
   'onBack: onClose' P; then
  ok "T17-9 图片页经宿主呈现 + 返回出口接线在位"
else
  bad "T17-9 图片页呈现未移交或返回出口缺失"
fi
# T17-10 列表侧共演抑制：新建回合包在disablesAnimations 事务里（行插入不与转场共演）。
if census @f "$HOMEALL" 'tx.disablesAnimations = true' P 'withTransaction(tx)' P; then
  ok "T17-10 新建回合禁动画事务（行插入不共演）在位"
else
  bad "T17-10 列表共演抑制缺失"
fi
# T17-11 双栏 independent 等宽对称（2026-12-28 横屏根治改判，血统：旧左16/右gap+15
# 单侧堆叠致右栏净宽少约27、线偏中线）：两栏内距各 half、等宽帧，面板栏界单点同步。
WC=$(awk '/var wideColumns: some View/,/var twoPaneRow: some View/' "$EVIEWALL")
if census @e WC "$WC" '.padding(.trailing, half)' PF '.padding(.leading, half)' PF \
   '.padding(.leading, gap + 15)' AF \
   @f "$EVIEWALL" 'alignLeading: true' P 'editorContentTrailingPad' P 'editorPanelColumnBounds' P; then
  ok "T17-11 independent 等宽对称内距 + 菜单原点账同步"
else
  bad "T17-11 independent 栏内距或面板栏界漂移"
fi
# T17-12 正文顶距在滚动内容内（2026-12-28 改判：independent 顶距移栏内、视口满高，
# 浮层不再加顶距偏移）：单列/左栏/右栏/flow 四落点、占位账认令牌派生（线N改判），旧187/168 零残留。
if census @+ =0 'padding(.top, 168)' @f "$SRC" @f "$EVIEWALL" @. @+ =0 '? 168 : 0' @f "$SRC" @f "$EVIEWALL" \
   @. \
   && census @f "$EVIEWALL" '- editorTopPadNow' P 'editorBottomPad(dual: false)' P \
   'editorBottomPad(dual: true)' P '? duoChrome.editorTopPad : 0' AF 'duoChrome.editorTopPad' P; then
  ok "T17-12 正文顶距栏内四落点 + 占位账同步"
else
  bad "T17-12 正文顶距落点不齐或旧账残留"
fi

echo "[19] 自救机制 R2+R3（规格 plan_native_rescue.md S4/S5/S7/S8 + Diag guard 真隔离）"
STORAGE_RS=../../../crates/storage/src/lib.rs
BIND_SWIFT=../bindings/moment_ffi.swift
# R19-1 FFI 只读链全套：storage 只读打开（READ_ONLY flag）+ ffi 构造子 + bindings 工厂方法 +
# 契约表新行（计数由 [6] 双向比对兜底）。
if census @f "$STORAGE_RS" 'pub fn open_readonly' P 'SQLITE_OPEN_READ_ONLY' P @f "$FFI_RS" \
   'pub fn open_readonly' P 'checksum_constructor_momentlibrary_open_readonly' P @f "$BIND_SWIFT" \
   'openReadonly' P; then
  ok "R19-1 只读打开 FFI 全链（storage/ffi/bindings/契约表）"
else
  bad "R19-1 只读打开 FFI 链缺件（bindgen 全套是否走完）"
fi
# R19-2 openMode 四态 + 只读进入路径在位。沿革：拆分 B12 后 OpenMode 与只读进入路径随 Library 迁
# MomentLibrary.swift，五腿改指 $LIBRARY（锁内容不变）。
if census @f "$LIBALL" 'enum OpenMode' P 'case none, readWrite, readOnly, readOnlyCopy' P 'var isReadOnly' P \
   'func enterReadOnly()' P 'MomentLibrary.openReadonly(' P; then
  ok "R19-2 openMode 四态 + enterReadOnly 直开路径在位"
else
  bad "R19-2 openMode/只读进入路径缺失"
fi
# R19-3 门面拒写五 kind 齐备 + READONLY 行模板。偿还批四 C-1 改判：五条在位改调用点 kind 集恒等——
# 全文件 writeBlocked("…") 调用实参集恰为五 kind（某写入口漏 guard 时其 kind 集
R193OUT=$(python3 - "$LIBALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
kinds = set(re.findall(
    r'writeBlocked\("(\w+)"\)', text))
want = {"persist", "seed", "delete", "attach",
        "import"}
bad = []
if kinds != want:
    bad.append(f"kinds={sorted(kinds)}")
print("R19-3 writeBlocked census: kinds="
      + ",".join(sorted(kinds)))
for b in bad:
    print("R19-3 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R193CODE=$?
echo "$R193OUT" | sed 's/^/  /'
if census @f "$LIBALL" 'READONLY write-blocked kind=' P && [ "$R193CODE" = 0 ]; then
  ok "R19-3 只读门面拒写五 kind（调用点 kind 集恒等 + READONLY 行模板）"
else
  bad "R19-3 拒写 kind 不全（写入口漏 guard）"
fi
# R19-4 只读 reload 不真删（feat_recycle_bin改判）：旧锁锁「只读态待删过期仅隐藏」记行在位——
# 两态模型下 reload 全程无真删分支（过期真删整段退役、只读与正常态同路），判据改判为更强的机制面：
# reload 段内
R194OUT=$(python3 - "$LIBALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
i = src.find("func reload(lib:")
j = src.find("func retryLoad()", i)
seg = src[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("reload segment missing")
else:
    if "removeMemo" in seg:
        problems.append("reload must not delete")
    if "待删再水化 id=" not in seg:
        problems.append("rehydrate register missing")
if "只读态待删过期仅隐藏" in src:
    problems.append("legacy readonly-expiry line residue")
if problems:
    print("R19-4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("R19-4 OK")
PYEOF
)
if [ "$R194OUT" = "R19-4 OK" ]; then
  ok "R19-4 只读 reload 不真删（reload 段 removeMemo 零 + 再水化全量登记）"
else
  bad "R19-4 只读 reload 仍可能真删：$R194OUT"
fi
# R19-5 副本回退：tmp 救援目录 + mode=copy 落点。沿革：拆分 B12 后四腿随 Library
# 迁MomentLibrary.swift，改指 $LIBRARY。
if census @f "$LIBALL" 'moment-rescue-ro' P 'finishEnterReadOnly(mode: "copy")' P \
   'RESCUE readonly open ok mode=' P 'RESCUE readonly open fail err=' P; then
  ok "R19-5 只读副本回退（tmp 目录 + mode 记行）在位"
else
  bad "R19-5 副本回退缺失或记行不全"
fi
# R19-6 看门狗：阈值单一定义 + fired 行 + OPS 步名登记与消费 + 浮条定义/根挂载。沿革：拆分 B12
# 后阈值/fired 行/步名消费/enterRescueFromWatchdog 随 Library 迁
if census @f "$LIBALL" 'static let watchdogSeconds' =1 'RESCUE watchdog fired step=' P 'OpsStep.watchdog' P \
   'func enterRescueFromWatchdog()' P @f "$OPS" 'static let watchdog = ' P @f "$RESCUE" 'struct WatchdogBar' \
   P @f "$SRC" 'WatchdogBar(library' P; then
  ok "R19-6 看门狗 12s（单一阈值/OPS 可禁/浮条挂根）在位"
else
  bad "R19-6 看门狗缺件（阈值/fired 行/步名/浮条）"
fi
# R19-7 快照环：环文件/环长/折行/BOOT snap/导出附段。（导出附段沿革：拆分 B4 后调用点随 DiagView迁
# $DIAGVIEW，该 has 改指新文件。）
if census @f "$LAUNCH" 'rescue-log.json' P 'ringLimit = 20' P 'struct RescueSnapshot' P @f "$LIBALL" \
   'RESCUE log actions=' P 'BOOT snap db=' P @f "$DIAGVIEW" 'RescueLogStore.exportText()' P; then
  ok "R19-7 状态快照环（环 20/折行/补写/导出附入）在位"
else
  bad "R19-7 快照环缺件"
fi
# R19-7 两腿沿革：拆分 B12 后 RESCUE log /BOOT snap 两行随 Library 迁 MomentLibrary.swift，改指
# $LIBRARY（锁内容不变）。
# R19-8 快照字段黑名单：快照结构内绝无备忘内容字段（只记元数据是 S5 总红线）。
SNAPSEG=$(awk '/^struct RescueSnapshot/,/^enum RescueLogStore/' "$LAUNCH")
if census @e SNAPSEG "$SNAPSEG" 'var (title|content|fileName)\b' AE; then
  ok "R19-8 快照字段黑名单干净（无 title/content/fileName）"
else
  bad "R19-8 快照结构混入备忘内容字段（违反 S5 红线）"
fi
# R19-9 Diag guard 真隔离：记行只写 today 的出口在位；结构 flush 内 guard
# 判定行序在清脏行之前（被跳过时脏标保留、记行不得顺带写出结构）。（取段沿革：拆分 B4 改指 $DIAG，
# 见 [12] 注。）
DIAGSEG=$(awk '/^final class DiagLog/,/^struct FlowLayout/' "$DIAG")
FLUSHSEG=$(echo "$DIAGSEG" | awk '/func flushStructuralPersist/{f=1} f{print} f&&/^    \}$/{exit}')
p_guard=$(echo "$FLUSHSEG" | grep -n 'isDisabled' | head -1 | cut -d: -f1)
p_clear=$(echo "$FLUSHSEG" | grep -n 'structuralDirty = false' | head -1 | cut -d: -f1)
if census @e DIAGSEG "$DIAGSEG" 'func persistToday()' P 'self?.persistToday()' P && [ -n "$p_guard" ] \
   && [ -n "$p_clear" ] && [ "$p_guard" -lt "$p_clear" ]; then
  ok "R19-9 Diag 分文件落盘 + guard 先判后清脏（真隔离）"
else
  bad "R19-9 Diag guard 隔离形态不对（persistToday/行序）"
fi
# R19-10 缓存清理边界：动作行带字节数；清理器段只许 caches/tmp/URLCache，零 Application Support。
CLEANSEG=$(awk '/^enum RescueCacheCleaner/,/^struct WatchdogBar/' "$RESCUE")
if census @f "$RESCUE" 'RESCUE action cache-clear bytes=' P @e CLEANSEG "$CLEANSEG" 'cachesDirectory' P \
   'temporaryDirectory' P 'removeAllCachedResponses' P 'applicationSupportDirectory' A; then
  ok "R19-10 缓存清理清单封闭（缓存三处，零 Support 域）"
else
  bad "R19-10 缓存清理越界或缺件"
fi
# R19-11 只读呈现与退出：横幅（两形态共用内容）+新建卡只读隐藏 + 回页/复位两件套。沿革：拆分 B12 后
# exitReadOnlyToRescue/prepareNormalStart 随 Library 迁
if { has 'rescue.readonly_banner' "$HOMEALL" || has 'rescue.readonly_banner' "$LIBALL"; } \
   && has 'func exitReadOnlyToRescue()' "$LIBALL" \
   && has 'func prepareNormalStart()' "$LIBALL" \
   && has '!library.loadFailed && !library.isReadOnly' "$HOMEALL" \
   && has 'library.prepareNormalStart()' "$RESCUE"; then
  ok "R19-11 只读横幅 + 退出唯一路径（回页/复位）在位"
else
  bad "R19-11 只读呈现/退出路径缺件"
fi
# R19-12 救援页动作 3/5 接线：只读打开与清缓存均经本页动作函数落到 Library/清理器。
if census @f "$RESCUE" 'func openReadonly()' P 'library.enterReadOnly()' P 'func clearCaches()' P \
   'RescueCacheCleaner.clear()' P; then
  ok "R19-12 救援页只读/清缓存动作接线在位"
else
  bad "R19-12 救援页动作 3/5 接线缺失"
fi
# R19-14 救援页/看门狗浮条宽屏收窄（E-2，用户裁定；编号顺延避与救援批 R19-13 同号）：救援页内容框
# 720 居中、浮条 600，各恰一处（与设置族 SettingsContainer 同口径）。线 AI 改判：救援页
# 双栏（状态/动作分栏）入面，列形态 standard→wide（standard cap 下双栏谓词恒假），钳认 wide。
# 272批A改判：救援框认 subpageContentFrame(.wide, topPad:false) 令牌框（退役写死内距20与钳分叉），谓词认容器宽+groupGutter令牌。
if census @f "$RESCUE" 'subpageContentFrame(.wide,' =1F 'gutter: SubpageTier.groupGutter' PF 'usableContentWidth(.wide)' PF 'padding(.horizontal, 20)' =0F 'SubpageLayout.tier.sheetCap' =1F '.frame(maxWidth: 720)' =0F '.frame(maxWidth: 600)' =0F; then
  ok "R19-14 救援页入子页令牌钳 + 看门狗浮条 sheetCap（手抄字面零残留）"
else
  bad "R19-14 救援页宽屏收窄缺失或重复"
fi
# R19-13 看门狗 arm 前移（救援完整性批，P2-2）：Library.init 段内有 armWatchdog()
# 调用（独立于任何视图出现）；全文件 armWatchdog() 恰三处（定义 + init 恒 arm + load 续期）。
R1913OUT=$(python3 - "$LIBALL" <<'PYEOF'
import re, sys
lines = open(sys.argv[1], encoding="utf-8").read() \
    .split("\n")
hits = [i for i, ln in enumerate(lines)
        if "armWatchdog()" in ln
        and not ln.strip().startswith("//")]

def seg_of(start_pat):
    start = next(i for i, ln in enumerate(lines)
                 if re.search(start_pat, ln))
    end = next(i for i in range(start + 1, len(lines))
               if re.match(r"    (private )?func ", lines[i]))
    return start, end

init_s, init_e = seg_of(r"^    init\(\) \{")
load_s, load_e = seg_of(r"^    func load\(\) \{")
res_s, res_e = seg_of(
    r"^    func watchdogSceneResumed\(\) \{")
roles = {"def": 0, "init": 0, "load": 0,
         "resume": 0, "other": 0}
for i in hits:
    ln = lines[i]
    if "func armWatchdog()" in ln:
        roles["def"] += 1
    elif init_s < i < init_e:
        roles["init"] += 1
    elif load_s < i < load_e:
        roles["load"] += 1
    elif res_s < i < res_e:
        roles["resume"] += 1
    else:
        roles["other"] += 1
bad = []
if roles != {"def": 1, "init": 1, "load": 1,
             "resume": 1, "other": 0}:
    bad.append(f"roles={roles}")
print(f"R19-13 arm census: {roles}")
for b in bad:
    print("R19-13 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1913CODE=$?
echo "$R1913OUT" | sed 's/^/  /'
if [ "$R1913CODE" = 0 ]; then
  ok "R19-13 看门狗 arm 前移 init（点名普查：定义/init/load/resume 四段各一）"
else
  bad "R19-13 看门狗 arm 点位异常（见上 R19-13 行）"
fi
# R19-14 清缓存跳过只读副本（救援完整性批，P2-4）：副本目录名单点常量（Library 静态定义、
# readOnlyCopyDir 引用）+ 清理器 measure/clear 经excluding 跳过该目录（防删正打开的副本三件套）。
if census @f "$LIBALL" 'static let readOnlyCopyDirName' P 'Self.readOnlyCopyDirName' P @e CLEANSEG \
   "$CLEANSEG" 'readOnlyCopyDirName' P 'excluding: roCopyName' P; then
  ok "R19-14 清缓存跳过只读副本目录（P2-4 相撞消除）"
else
  bad "R19-14 清缓存仍可能删只读副本"
fi
# R19-15 只读编辑入口守卫（救援完整性批，P2-5用户裁定）：Library.readonlyEntryBlocked（记行模板 +
# 横幅同源文案）+ 两条 UI 漏斗各一处守卫（openMemo="open" / createAndOpen="create"），
if census @f "$LIBALL" 'func readonlyEntryBlocked(_ kind: String)' P 'READONLY entry-blocked kind=' P; then
  ok "R19-15a 只读入口守卫定义 + READONLY 记行模板在位"
else
  bad "R19-15a 只读入口守卫定义/记行缺失"
fi
# R19-15a 沿革：拆分 B12 后守卫定义随Library 迁 MomentLibrary.swift，两腿改指$LIBRARY；R19-15b
# 消费普查的调用点在$SRC（ListView/EditorView 漏斗、段内实测——旧式两条在位 + 总数恰 2 改集恒等：
# 漏斗新
R1915OUT=$(python3 - "$HOMEALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
kinds = set(re.findall(
    r'readonlyEntryBlocked\("(\w+)"\)', text))
bad = []
if kinds != {"open", "create"}:
    bad.append(f"kinds={sorted(kinds)}")
print("R19-15 guard census: kinds="
      + ",".join(sorted(kinds)))
for b in bad:
    print("R19-15 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1915CODE=$?
echo "$R1915OUT" | sed 's/^/  /'
if [ "$R1915CODE" = 0 ]; then
  ok "R19-15b 只读入口守卫消费普查（kind 集恰 {open, create} 两漏斗）"
else
  bad "R19-15b 只读入口守卫消费漂移（见上 R19-15 行）"
fi

echo "[18] 设置页天气分组重构（方案 plan_weather_settings.md + 差距账 S1–S7/I1–I7）"
# W18-1 独立天气页退役（2026-12-28）：WeatherView/Sub.weather
# 路由零残留，天气配置归天气插件详情（[373] 锁迁移与认领）。
if census @f "$SETALL" 'struct WeatherView' A 'case \\.weather' A 'WeatherView()' A; then
  ok "W18-1 独立天气页/路由退役零残留"
else
  bad "W18-1 天气独立页/路由回潮"
fi
# W18-2 旧形态零残留（只查代码行）：内嵌表单类、自绘行、整组保存钮与 placeholder 混合信号全退役；
# 主页状态合成机器（weatherMeta/weatherSourceWord与 weather_status 模板键引用）随副标题定案同退役。
if census @e CODE "$CODE" 'WeatherKeyUI' A 'weatherKeyRow' A 'weatherUI' A 'weatherMeta' A \
   'weatherSourceWord' A '"settings.weather_save"' A '"settings.weather_active"' A \
   '"settings.weather_status"' A; then
  ok "W18-2 旧表单形态零残留（WeatherKeyUI/保存钮/旧键与状态合成机器）"
else
  bad "W18-2 旧天气表单残留（WeatherKeyUI/weatherKeyRow/旧键/状态合成）"
fi
# W18-3 来源派生单一真源 + bundle 进程级缓存：keySource/pluginKey/bundleKeys 三件齐，key() 走派生。
# （拆分第一步改指：WeatherService 已迁 MomentWeather.swift，本组取段来源随迁为 $WEATHER，
# 锁内容不变。）
if census @f "$WEATHER" 'enum KeySource' P 'static func keySource' P 'static func pluginKey' P \
   'private static let bundleKeys' P; then
  ok "W18-3 keySource 派生 + bundleKeys 单次缓存 在位"
else
  bad "W18-3 keySource/缓存缺失（状态判据可能分叉或重复读盘）"
fi
# W18-4 key 编辑面改判（2026-12-28）：独立页即时提交退役，
# key 在天气插件配置表单 secret 字段编辑（掩码/已设置/清除）。
if census @f MomentBridgePluginConfigForm.swift 'SecureField' P 'plugin_config_set' P \
   'plugin_config_clear' P 'moment.safety.config' P; then
  ok "W18-4 插件配置 secret 编辑面在位"
else
  bad "W18-4 插件配置 secret 编辑面缺件"
fi
# W18-5 关于组头组距重推：前置卡为导航行卡时关于组头 topPad 应为 32（.backup-card 口径；前置卡沿革：
# 天气卡 → fix_settings_reorg 后手势卡，同型同值）。
SV2=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETALL")
# 2026-12-27 改判：无组头，其他卡卡距
# top 12 与四卡统一。
# 线N改判：其他卡与四卡共用rootCard单点top12（声明表迭代）
if census @e SV2 "$SV2" 'glassCard(radius: Radius.panel)' P 'padding(.top, 12)' P '"settings.other"' AF @f MomentTextSize.swift 'key: "other", page: .root' P; then
  ok "W18-5 其他卡卡距 top12/无组头（重构改判）"
else
  bad "W18-5 其他卡卡距缺失"
fi
# W18-6 退役键五包零键 + 新键在位（键集合一致由[9] 守恒，这里只查天气批的增删落点）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        pack = json.load(f)
    if "settings.weather_save" in pack: sys.exit(1)
    if "settings.weather_active" in pack: sys.exit(1)
    if "settings.weather_status" in pack: sys.exit(1)
    if "settings.weather_sub" in pack: sys.exit(1)
    # 2026-12-28 独立天气页删：旧页键全退役，
    # 只留拒绝文案（插件表单消费）。
    for k in ("settings.weather",
              "settings.weather_builtin",
              "settings.weather_custom",
              "settings.weather_paste",
              "settings.weather_clear",
              "settings.weather_show",
              "settings.weather_hide"):
        if k in pack: sys.exit(1)
    if "settings.weather_custom_rejected" not in pack:
        sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "W18-6 退役键五包零键、新键在位"
else
  bad "W18-6 天气键增删未落齐（退役键残留或新键缺失）"
fi
# W18-7 副标题键退役锚（分组差项批）：weather_sub 五包零键，
# 防设置天气行回潮（扩展插件段副标题认 bridge.weather_installed_note）。
if python3 - "$LANGDIR" <<'PYEOF7'
import json, sys
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        pack = json.load(f)
    if "settings.weather_sub" in pack: sys.exit(1)
sys.exit(0)
PYEOF7
then
  ok "W18-7 weather_sub 退役五包零键"
else
  bad "W18-7 weather_sub 残留"
fi
# W18-8 设置族宽屏收窄容器单源（E-1，用户裁定）：settingsContentFrame 定义恰一处；主文件内计数 8 =
# 定义 1 + 七面调用，桥设置文件调用 1；全仓 .padding(.top, 126) 共 2 = 容0.9.63 AUD-C-02（用户
# 2026-11-28 裁定）诊面」旧口径作废）。同日续批（用户实报，定案fix_diaglog_header_spacing.md）
# 日志视窗页改判（用户 2026-11-28 裁定，定案 fix_frame_top_inset_81.md）：单点定义顶 126→81——
# 以用户设置页上滑 ≈45pt 截图位置为标
# SA78-2 合计式，不增棘轮存量）。
# 硬编清理 A 路：总数认变体分解派生（wide/terminal 调用 + 定义单点），
# 桥设置页认双分支上下文集派生（双栏/单列逐支在位）。
ha_w18=$(( $(cntAF 'settingsContentFrame(.wide)' "$SETALL" "$DIAGVIEW" "$TOKENS") + $(cntAF 'settingsContentFrame(.terminal)' "$SETALL" "$DIAGVIEW" "$TOKENS") + $(cntAF 'func settingsContentFrame(' "$TOKENS") ))
# 272批A/H改判：双栏谓词认实际容器 wide、子页壳 BridgeSubPage 第三面入账（三段各一）。
# 2026-12-28 改判：双单分支框合并为切换组件外单点（两段各一：整页框+子页壳框）。
ha_bset=$(partA eq "$BSET" 'settingsContentFrame(.wide)' 'if masterDetail, let route' '} else if extTier == .a {' '} else {' 'private struct BridgeSubPage')
if census @+ "=$ha_w18" 'settingsContentFrame(' @f "$SETALL" @f "$DIAGVIEW" @f "$TOKENS" @. \
   && census @f "$TOKENS" 'func settingsContentFrame' =1 'SubpageContentFrame(column: column)' =1 @f "$BSET"  'settingsContentFrame(.wide)' "=$ha_bset" 'settingsContentFrame()' =0 'padding(.top, 126)' =0 @f "$IPAGE" 'padding(.top, 126)' =1 && [ "$ha_bset" -gt 1 ]; then
  ok "W18-8 设置族收敛子页令牌内容框（档位限宽单源，诊断/视窗页已入面）"
else
  bad "W18-8 设置页容器收敛不齐（手抄 padding 回潮或页缺）"
fi
# SPB-1 子页大屏令牌单点（fix_subpages_bigscreen_ios；2026-12-13 全页顶栏审计改判：
# chromeScale 本地派生整删、直读 DuoChrome 单源，旧 case 返回值锁随机制退役）：
# 档位阈值/列形态 cap 单点、Diag 决策行在位；消费面零手抄限宽字面（负对照）。
# 线 AI 改判（用户 2026-12-19 实报）：三页双列谓词入锁（backup/diag/bridge；advanced 2026-12-26 桥入口去重后单行退役）
# 各页消费）、DiagView terminal 内容框 2→3（双分支 2+视窗页 1）、日志视窗页走
# ChromeView 单点+卡内滚动指示器隐藏×2（当天卡/视窗卡）、决策行 col= 分面在位；
# 负对照=任一页退回单列自持或视窗页自持页头回潮，本锁红。
# 硬编清理 A 路：DiagView 两计数认上下文集派生（terminal 双分支+视窗页、
# 滚动指示器当天卡+视窗卡逐面在位）。
# 2026-12-28 改判：双单分支框合并为切换组件外单点（整页框+日志视窗框两段各一）。
ha_spb1t=$(partA eq MomentDiagView.swift 'settingsContentFrame(.terminal)' 'SubpageColumnSwitch(' 'struct DiagLogPage')
ha_spb1s=1
if census @f MomentSubpageLayout.swift 'winWidth >= 1000' P 'winWidth >= 600' P \
   'DuoChrome.shared.chromeScale' P 'case .regular: return 1.18' =0 \
   'SUBPAGE tier=' P 'settingsTwoColumn' P 'recycleColumns' P \
   'minColumnWidth: CGFloat = 202' P 'settingsContactStacked' P \
   'backupTwoColumn' P 'diagTwoColumn' P 'bridgeTwoColumn' P \
   ' col=' P \
   && census @f MomentSettings.swift 'column?.cap(tier)' P 'settingsTwoColumn' P \
   @f MomentRecycleBin.swift 'recycleColumns > 1' P \
   @f MomentDiagView.swift 'settingsContentFrame(.terminal)' "=$ha_spb1t" \
   'ChromeView(title: fileName' P 'ExtensionTier' P 'diagTwoColumn' =0 \
   '.scrollIndicators(.hidden' "=$ha_spb1s" \
   @f MomentSettingsBackup.swift 'backupTwoColumn' P \
   @f MomentBridgeSettings.swift 'containerW: pageContainerW' P 'bridgeTwoColumn' =0 \
   && ! grep -F '.frame(maxWidth: 720)' MomentSettings.swift MomentRecycleBin.swift MomentDiagView.swift MomentRescue.swift >/dev/null \
   && ! grep -F '.frame(maxWidth: 600)' MomentRecycleBin.swift MomentSettingsBackup.swift MomentRescue.swift >/dev/null && [ "$ha_spb1t" -gt 1 ] && [ "$ha_spb1s" -ge 1 ]; then
  ok "SPB-1 子页大屏令牌单点（档位/缩放/列 cap/Diag + 手抄限宽零残留）"
else
  bad "SPB-1 子页大屏令牌漂移"
fi
# SPB-2 回收首页式网格 + 语言双列（2026-12-26
# 用户 22:32 改版整替管理卡入双列）：回收瘦条全宽
# 置顶（slimBar 在分组前、计数认 Fmt.count 日志
# 单源）、分组今天/本周/更早（日差阈值 0/7 与
# core recycle_group 对账）、卡面认 HomeMemoCard
# 单源、列数认 recycleColumns→gridCols 首页公式
# （600/1130/1600 在 DuoRail 单点、本页零手抄阈
# 值）、空态同形态；旧 summaryCard/recycleRow 零
# 残留。语言页认 cardColumns 同源谓词入网格。负
# 对照=管理卡回网格、计数自造格式、列数手抄阈值
# 或卡面另造一套，本锁红。改判（2026-12-27 B族
# 清账）：TextSize 行图标认下限相对判据（字号/背景
# 两行），不锁精确计数（[272] 硬编棘轮）。
if census @f MomentRecycleBin.swift 'private var recycleGridColumns' =1 \
   'columns: recycleGridColumns' =1 'LazyVGrid(' =1 \
   '.recycleColumns > 1' =1 \
   'private var slimBar' =1 'Fmt.count(entries.count)' =1 \
   'HomeMemoCard(' =1 'recycle.deleted_at' =1 \
   'recycle.group_week' =1 'recycle.group_earlier' =1 \
   'if diff <= 0' =1 'if diff <= 7' =1 \
   'summaryCard' =0 'recycleRow' =0 'recycle.meta' =0 \
   'entries.isEmpty' P 'isEmpty &&' =0 \
   'text: Lang.t("recycle.empty")' =1 \
   @f MomentSubpageLayout.swift 'duo.gridCols' =1 \
   'gridContainerCap' P \
   @f MomentSettingsLanguage.swift '.cardColumns > 1' =1 \
   'LazyVGrid(' =1 'followCard' P 'langCard(key)' P \
   @f MomentTextSize.swift 'Icons.textformatSize' =1 \
   '.iconToken(.row' '>1'; then
  ok "SPB-2 回收首页式网格+瘦条置顶+分组（谓词/卡面/计数单源）+语言双列"
else
  bad "SPB-2 回收改版/语言双列漂移"
fi
# SPB-3 备份页双列常驻（线 CT，用户 2026-12-21 裁定历史为空也双列）：
# 双列谓词只认 backupTwoColumn 单源（历史非空附加条件零残留）、右栏
# 空态卡与记录卡单点、空态键五语在册、空历史景入 matrix 双列扫描；
# 负对照=谓词回加历史条件、空态卡删去、景退役，本锁红。
if census @f MomentSettingsBackup.swift 'historyEmptyCard' P 'historyColumn' P \
   'historyRecordsCard' P 'backup.history_empty' P '&& !ops.isEmpty' =0 \
   @f ../../web/lang/zh-CN.json 'backup.history_empty' P \
   @f ../../web/lang/en-US.json 'backup.history_empty' P \
   @f MomentSimSubpageAudit.swift 'subpage-backup-empty' P \
   @f ../../../../.github/workflows/ios-simulator.yml 'backup backup-empty diag' P; then
  ok "SPB-3 备份双列常驻（谓词单源+右栏空态卡+五语键+空历史景入 matrix）"
else
  bad "SPB-3 备份双列常驻漂移"
fi
# SPB-4 子页转场单源（2026-12-26 用户裁定：指南
# 子页缺过渡、全仓遗漏统一补齐）：同页切换与展
# 开收起只认 SubpageTransition（指南目录↔分组
# 方向转场、宽屏右栏、插件分段、展开类）；负对
# 照=指南 selectedGroup 裸写回潮或任一消费面
# 自造曲线，本锁红。push/sheet 认系统原生不在此。
if census @f MomentSubpageLayout.swift 'enum SubpageTransition' =1 \
   'static var forward' =1 'static var backward' =1 \
   @f MomentUserGuide.swift 'SubpageTransition.forward' =1 \
   'SubpageTransition.backward' =1 'goingBack' P \
   @f MomentBridgeSettings.swift 'SubpageTransition.fade' =1 \
   @f MomentTextSize.swift 'SubpageTransition.perform' =1 \
   && [ "$(grep -c 'SubpageTransition.perform' MomentUserGuide.swift)" -ge 3 ]; then
  ok "SPB-4 子页转场单源（指南方向转场+右栏/分段/展开统一）"
else
  bad "SPB-4 子页转场单源漂移"
fi
# SPB-5 子页容器谓词扫描接线（272批A线 subpage_container_scan 此前未入 verify 孤儿锁，合入批接线）：
# 容器谓词/槽距令牌/扩展族容器形态/入口图标/chips，负对照自带内存变异（整窗谓词/槽距字面回潮即红）。
if python3 ../../../../scripts/subpage_container_scan.py --self-test >/dev/null 2>&1; then
  ok "SPB-5 子页容器谓词单源（实际容器宽/槽距令牌/决策行 src+cardCol）"
else
  bad "SPB-5 子页容器谓词漂移（见 subpage_container_scan）"
fi
# W18-9 天气 key 变更失效收敛（W-T1，设计impl_weather_tail §3.5 编号 W18-8..10，因
# W18-8 已被宽屏批占用整体顺延一位）：编辑器commit/clear 两处均调 invalidateAfterKey-
# 硬编清理 A 路：认 commit/clear 双上下文集派生（两写点逐点在位）。
# 2026-12-28 改判：独立页编辑器退役，配置保存/清除/对账
# 经 notifyWeatherIfNeeded 通知失效单点，表单不直删缓存。
if census @f MomentBridgePluginConfig.swift 'notifyWeatherIfNeeded' P \
   'invalidateAfterPluginConfigChange()' P @f MomentBridgePluginConfigForm.swift \
   'weatherCacheV1' =0; then
  ok "W18-9 配置变更经通知失效单点（表单零直删缓存）"
else
  bad "W18-9 配置变更失效通知缺失"
fi
# W18-10 失效单点本体四件（设计 W18-9 顺延）：世代自增 / 清呈现 now=nil / 删缓存 / 主动重拉
# refreshIfNeeded + Diag 失效行在位。（拆分第一步改指：取段来源随 WeatherService
INV=$(awk '/private func invalidate\(src/,/^    }/' "$WEATHER")
if census @e INV "$INV" 'keyGeneration += 1' P 'now = nil' P 'weatherCacheV1' P 'refreshIfNeeded()' P \
   'WEATHER invalidate src=' P; then
  ok "W18-10 invalidateAfterKeyChange 四件 + Diag 行在位"
else
  bad "W18-10 失效单点缺件（世代/清呈现/删缓存/重拉/打点）"
fi
# W18-11 世代守卫落点（设计 W18-10 顺延）：fetch 入口捕获世代恰一处；gen 校验恰 4 =fetch 置 now
# 两点 + 双源落盘 writeCache 两点（均主线程串行校验）；在飞期间刷新请求
# 硬编清理 A 路：认双源双落点上下文集派生（和风/彩云呈现+落盘逐点在位）。
ha_w1811=$(partA eq "$WEATHER" 'gen == self.keyGeneration' 'let w = await fetchQWeather' 'if let w = await fetchCaiyun' 'private func fetchQWeather' 'private func fetchCaiyun')
if census @f "$WEATHER" 'let gen = keyGeneration' =1 'gen == self.keyGeneration' "=$ha_w1811" 'refreshPending = true' \
   P 'self.refreshPending = false' P && [ "$ha_w1811" -gt 1 ]; then
  ok "W18-11 世代守卫四落点 + 在飞刷新接续 在位"
else
  bad "W18-11 世代守卫落点漂移（旧 key 结果可回写/接续缺失）"
fi

echo "[20] 修复批 J2（浮层 31 + MD 9，定案 plan_batch_j2_specs.md / impl_batch_j2.md）"
# J20-1 共享 menuItem 度量（F03/F04/F05/F16）：高亮圆角 17、图标 20、标题 tracking -0.1、
# 图标色参数。沿革：拆分 B13 后 menuItem 随 EditorHeader-View 迁 MomentEditorView.swift，三腿改指
# 背景行图标色改判（2026-12-27 语义色表单源）：panelIconPurple 直认退役、
# 背景行认创作粉别名 T.iconCreate，旧令牌回潮即红（负对照腿）。
if census @f "$EVIEWALL" 'RowPressStyle(radius: 17)' P 'iconColor: Color? = nil' P 'iconColor: T.iconCreate' P 'iconColor: T.panelIconPurple' A; then
  ok "J20-1 menuItem 共享度量（radius 17/图标色参/背景行创作语义令牌，线 AT 改判）"
else
  bad "J20-1 menuItem 共享度量缺失"
fi
# J20-2 新令牌四件（F08/F13/F29/M04）。（沿革：拆分 B7 后四令牌定义随段 29 迁MomentTokens.swift，
# 全腿改指 $TOKENS。）
if census @f "$TOKENS" 'static var purple: Color { dyn(0xAF52DE, 0xAF52DE) }' P \
   'static var dangerLight: Color { dyn(0xFF6B6B, 0xFF6B6B) }' P \
   'static var cardBg: Color { dyn(0xFFFFFF, 0x1C1C1E) }' P 'placeholderStrong: Color' PE; then
  ok "J20-2 新令牌 purple/placeholderStrong/dangerLight/cardBg 在位"
else
  bad "J20-2 新令牌缺失"
fi
# J20-3 标题胶囊字距（F01）：呈现 tracking + 量测kern 同步。沿革：拆分 B13 后两腿随
# EditorHeaderView迁 MomentEditorView.swift，改指 $EVIEW。
# 硬编清理 A 路：下限认标题胶囊呈现面派生（导出徽章
# 2026-12-27 格式字形去框退役，不再承 tracking 面）。
ha_j203=$(partA gef - 'tracking(-0.2)' MomentEditorHeader.swift)
if census @f "$EVIEWALL" '.kern: -0.2' P 'tracking(-0.2)' ">=$ha_j203" && [ "$ha_j203" -ge 1 ]; then
  ok "J20-3 标题胶囊 tracking/kern -0.2 双落点"
else
  bad "J20-3 标题字距缺失（呈现或量测）"
fi
# J20-4 斜杠宽/锚（F17/F18）：公式函数、锚点状态、SLASH 打点在位。I1 改判：锚收 slashSession 会话值，锁发布单点。沿革：拆分 B13 后斜杠公式函数随
# EditorView迁 MomentEditorView.swift 改指 $EVIEW；
if census @f "$EVIEWALL" 'func slashPanelWidth' P 'func panelPlacement' P @f "$EMODELALL" \
   '@Published var slashSession' P 'SLASH open id=' P; then
  ok "J20-4 斜杠宽公式 + 光标锚 + 打点在位"
else
  bad "J20-4 斜杠宽/锚设施缺失"
fi
# J20-5 斜杠行形态（F22/F23/F24）：组头 tracking+uppercase、shortcut opacity、最近丸 glassLabel。
# 沿革：拆分 B13 后斜杠行随 EditorView 迁MomentEditorView.swift，四腿改指 $EVIEW。
if census @f "$EVIEWALL" 'tracking(0.385)' P '.textCase(.uppercase)' P '.opacity(0.78)' P 'T.glassLabel' P; then
  ok "J20-5 斜杠组头/快捷键丸/最近丸形态在位"
else
  bad "J20-5 斜杠行形态缺失"
fi
# J20-6 MD 行内标记（M01/M03）：wiki 标记、虚线、链接色、删除线底。沿革：拆分 B5
# 后虚线（patternDash）与删除线底（T.fillHoverUI）随 Marks.attributed 迁 MomentMarks.swift，
if census @f "$MDVIEWSALL" '"wiki": true' P @f "$MARKS" 'patternDash' P 'T.fillHoverUI' P @f "$ETEXTALL" \
   'T.linkBlueUI' P; then
  ok "J20-6 MD 链接色/虚线 + 删除线底在位"
else
  bad "J20-6 MD 行内标记缺失"
fi
# J20-7 Callout 图标令牌（M06）：新值在位、旧系统色值在 calloutAccent 段内零残留。（取段沿革：拆分
# B7 后 calloutAccent 随令牌族迁 MomentTokens.swift，改指 $TOKENS。）
CA=$(awk '/static func calloutAccent/,/^    }/' "$TOKENS")
if census @e CA "$CA" '0x8436AA' P '0x75E29A' P '0x8250DF' A; then
  ok "J20-7 calloutAccent 五变体 Web 令牌值"
else
  bad "J20-7 calloutAccent 仍非令牌值"
fi
# J20-8 标题前距补满（M07；2026-12-10 收紧改判 11/8/6/5/3）：沿革：拆分 B8 后 headingExtraTop 随 Md 族迁
# MomentMdViews.swift，两腿改指 $MDVIEWS；节奏调优改判（2026-12-09，bc1795e0：标题 margin-top
# 1.25→1.1→.65em、段距 .65→.5em、预览 spacing 6 之上按级补差，旧值退役）。
if census @f "$MDVIEWSALL" 'level <= 1 ? 11 : level == 2 ? 8' P \
   ': level == 3 ? 6 : level == 4 ? 5 : 3' P; then
  ok "J20-8 headingExtraTop 补满值在位"
else
  bad "J20-8 标题前距未补满"
fi
# J20-9 表格（M04；任务39 整表玻璃面 mdFaceBg）：横滚容器、td 14、cell maxW 288。取段沿革：拆分 B8 后
# Table 分支随 MdBlockView迁 MomentMdViews.swift，取段改指 $MDVIEWS。改判（2026-12-10 CI 红修复）：
# 表格 parity 批几何全出 T.mdTable* 令牌（td 14=T.mdTableFontSize、288=T.mdTableCellMaxWidth，值锁
# MD39/verify_rustweb §97），旧字面 size: 14)/maxWidth: 288 退役，改锁令牌消费面（MdTableCellView）。
TB=$(awk '/case "Table":/,/case "Footnotes":/' "$MDVIEWSALL")
if census @e TB "$TB" 'ScrollView(.horizontal' P 'T.mdFaceBg' P 'MdTableCellView(' P \
   @f "$MDVIEWSALL" ': T.mdTableFontSize' P 'maxWidth: T.mdTableCellMaxWidth' P; then
  ok "J20-9 表格横滚/外框/td 令牌/288 上限令牌在位"
else
  bad "J20-9 表格形态缺失"
fi
# J20-10/16/17 脚注双向锚点与代码块横滚（M02 视觉+ P1 双端对齐 2026-12-07）：
# 三条同族断言合一个精确普查（分段取 + 逐项含取），零弱形态计点（PD73 纪律：新增 has/grep -q
# 需等量腾位；此处
if python3 - "$MDVIEWSALL" <<'PYEOF'
import sys

src = open(sys.argv[1], encoding="utf-8").read()
miss = []


def seg(start, end):
    i = src.find(start)
    if i < 0:
        return ""
    j = src.find(end, i)
    return src[i:j if j > 0 else len(src)]


mb = seg("struct MdBlockView", "struct MdCalloutView")
fn = mb[mb.find('case "Footnotes":'):] if 'case "Footnotes":' in mb else ""
for token in ['item["ref_ids"]', 'Text("\u21a9")', "buttonStyle(.plain)",
              "scrollToRef", "setDefHost",
              "WindowFrameProbe"]:
    if token not in fn:
        miss.append("footback:" + token)

for token in ["final class MdAnchorRegistry", "enum HostScroll",
              "func scrollToDef", "func scrollToRef"]:
    if token not in src:
        miss.append("anchor:" + token)

fr = seg('case "FootRef":', 'case "Math":')
for token in ["_link", '"mnfn:"', '"footRef"', '"footDef"']:
    if token not in fr:
        miss.append("footref:" + token)
if 'url.scheme == "mnfn"' not in src:
    miss.append("guard:mnfn")

i = mb.find('case "Code":')
j = mb.find('case "Math":', i)
code = mb[i:j] if i >= 0 and j > i else ""
if code.count("ScrollView(.horizontal") != 1:
    miss.append("code:horizontal-scroll x%d"
                % code.count("ScrollView(.horizontal"))
if "fixedSize(horizontal: true" not in code:
    miss.append("code:fixedSize")
if "T.mdFaceCodeBg" not in code:
    miss.append("code:bg-token")

if miss:
    print("  J20-10/16/17 miss: " + ", ".join(miss))
    sys.exit(1)
PYEOF
then
  ok "J20-10/16/17 脚注双向锚点与代码块横滚在位"
else
  bad "J20-10/16/17 P1 双端对齐全套缺失（见上明细）"
fi
# J20-11 改判（2026-12-08 FailToast 整替徽章面板 F28/F29/F31）：面板/浮点退役，锁底部条形态——
# 全宽条（左右 16 + 底 16、overlayCard Radius.panel 档）、ERROR dangerLight / WARN warning 图标色、
# allowsHitTesting(false) 纯反馈不拦截命中；旧面板宽 320 / 限高 360 零残留。（取段 $DIAG 不变。）
FT20=$(awk '/^struct FailToastOverlay/,/^final class DiagLog/' "$DIAG")
if census @e FT20 "$FT20" 'T.dangerLight' P 'T.warning' P 'overlayCard(radius: Radius.panel)' PF \
   'allowsHitTesting(false)' PF '.padding(.bottom, 16)' PF 'frame(width: 320)' AF 'frame(maxHeight: 360)' AF; then
  ok "J20-11 FailToast 底部条形态（底16/panel档/双色图标/不拦截命中，旧面板零残留）"
else
  bad "J20-11 FailToast 底部条形态缺失或旧面板回潮"
fi
# J20-12 列表文起点（M09）：em 公式在位、旧统一spacing 8 的非任务支已改判。
# 改判（impl_dt_layout_resilience）：标记框宽由定值 18 改同源量 markerW = 1.125em（baseSize
# 16(baseSize, .body)——DT 报告 §2 定案：旧基字未缩放表）脱档；DT36-4 已同源改锚（报告 §5），Metrics
# 恒等回基值、scaledBase ≡ baseSize，
if census @f "$MDVIEWSALL" '(ordered ? 1.4 : 1.2)' P '* scaledBase - markerW' P \
   'let scaledBase = FontFactory.scaledSize(' P; then
  ok "J20-12 列表文起点 em 公式在位"
else
  bad "J20-12 列表文起点未改"
fi
# J20-13 斜杠面板上翻 maxH 下限 120（审计 L-3，横屏矮高保底）：slashLayer 段下限字面在位、旧48
# 下限零残留。B-03 改判（fix_audit_batch4_editor.md）：定顶锚由整块顶 top 改光标行顶
SL=$(awk '/var slashLayer/,/func atomEstimateH/' "$EMENUS")
if census @e SL "$SL" 'max(aboveSpace, 120)' PF 'max(belowSpace, 120)' PF \
   'max(top - 10 - 12, 48)' AF; then
  ok "J20-13 斜杠上翻 maxH 下限 120 在位"
else
  bad "J20-13 斜杠 maxH 下限漂移（横屏靠顶锚点会被压至约 78）"
fi
# J20-14 背景色底表矮高列数（审计 L-6）：viewH< 500 时 8 列 1 行，常态 4 列。沿革：拆分 B13
# 后背景色底表随 EditorView迁 MomentEditorView.swift，改指 $EVIEW。
if census @f "$EVIEWALL" 'bgColumns(fullViewH:' P; then
  ok "J20-14 背景色底表矮高 8 列变体在位"
else
  bad "J20-14 背景色底表矮高变体缺失"
fi
# J20-15 MD 宽屏顶层分支（审计 L-8）：topLevel标记定义 + 预览直子单点接线、wideTop 派生在位、表格
# minWidth 条件。取段沿革：拆分 B8 后 MdBlockView/MdPreviewView。改判（2026-12-10 CI 红修复）：
# 表格 parity 批 Grid 化后表头/表行共用 MdTableCellView 一处 wide min 令牌 + 整表 frame minWidth
# wideTop 一处，旧 minWidth: wideTop×2 退役，改锁两机制点各一。
MB=$(awk '/^struct MdBlockView/,/^struct MdCalloutView/' "$MDVIEWSALL")
# 硬编清理 A 路：认表头/表行双上下文集派生（两行型逐行在位）。
ha_j2015=$(printf '%s' "$MB" | partA eq - 'wide: wideTop' 'isHead: true' 'isHead: false')
if census @e MB "$MB" 'var topLevel = false' PF 'topLevel && Marks.spreadWidth > 0' PF 'minWidth: wideTop' \
   =1 'wide: wideTop' "=$ha_j2015" 'T.mdTableCellMinWidthWide' P @f "$MDVIEWSALL" 'topLevel: true' =1 && [ "$ha_j2015" -gt 1 ]; then
  ok "J20-15 MD 宽屏顶层分支（标记/派生/表格 wide min 令牌）"
else
  bad "J20-15 MD 宽屏分支缺件（pre/引用/表格宽屏口径未落）"
fi

echo "[21] 卡片圆角派生机制（0.9.52 根治，定案 fix_card_radius.md）"
# R21-1 派生机制本体：Radius 令牌表（与 Web tokens.css --radius-* 同源）+
# concentric/lift派生函数在位。沿革：拆分 B7 后令牌表本体随段 29 迁
if census @f "$TOKENS" 'enum Radius' P 'static let cardS: CGFloat = 22' P 'static let cardL: CGFloat = 32' P \
   'static let grid: CGFloat = 26' P 'static let pill: CGFloat = 999' P \
   'static func concentric(outer: CGFloat,' P 'max(outer - inset, 0)' P 'static func lift(face: CGFloat)' P; then
  ok "R21-1 Radius 令牌表 + concentric/lift 派生在位"
else
  bad "R21-1 Radius 派生机制缺失"
fi
# R21-2 拾起框走派生：LiftFrame 半径 = Radius.lift（面 + liftInset 同心外扩），旧写死 +4/-4 零残留。
# 沿革：拆分 B7 后 LiftFrame 本体随令牌族迁MomentTokens.swift，正腿改指 $TOKENS、不增 [73]
# 棘轮存量）。
if census @f "$TOKENS" 'Radius.lift(face: faceRadius)' P 'top: -ins.top' P 'radiusOverride' P 'faceRadius + 4' A \
   @f "$SRC" 'faceRadius + 4' A; then
  ok "R21-2 LiftFrame 半径/外扩走 Radius 派生"
else
  bad "R21-2 LiftFrame 仍写死外扩量"
fi
# R21-3 拾起面与真实面同源：liftFaceRadius 段内无写死 return 数值（旧漂移 32/22 零残留）、
# 图文/混排走 cardS、音乐/链接/附件走面型派生（改判：偿还批二 A-2 起状态派生收口 CardFace 单点，
LF=$(awk '/var liftFaceRadius/,/var rowDragOffset/' "$EVIEWALL")
if census @e LF "$LF" 'Radius.cardS' P 'cardLiftRadius' P 'cardFace.radiusToken' P \
   'return (10|12|22|32|999)\b' AE; then
  ok "R21-3 liftFaceRadius 全走 Radius/面型派生、无写死值"
else
  bad "R21-3 liftFaceRadius 仍有写死半径或派生缺失"
fi
# R21-4 状态派生单点（改判，偿还批二 A-2）：旧两拾起面复制判别 helper 整删零残留；判别本体收口
# MomentBlockKind 的 CardFace.derive，呈现与拾起共消费 block.cardFace（行为逐格
if census @+ =0 'musicLiftFace' @f "$SRC" @f "$EVIEWALL" @. @+ =0 'attachmentLiftFace' @f "$SRC" @f \
   "$EVIEWALL" @. && census @f "$KIND" 'static func derive' P @f "$EVIEWALL" 'block.cardFace' P; then
  ok "R21-4 面型派生单点（旧复制判别零残留 + derive 在位 + 共消费）"
else
  bad "R21-4 面型派生单点缺失或旧判别残留"
fi
# R21-5 卡面单源：图文/混排两面走 cardS、链接/音乐四面走 cardL、链接丸走 pill；全文件
# contentCard写死半径（22/32/999）零残留。IT 段尾锚沿革（拆分 B7）：令牌与玻璃族迁出后
IT=$(sed -n '/^struct ImgTextBlockView/,$p' "$BVIEWSALL")
# 段尾锚沿革（拆分 B3）：视频族迁出后CardBlockView 后即 ShareState，本组与K22/S23-4/PD72-5/GA77-4
# 的 CardBlockView取段尾锚同步改 ShareState（段内容不变）。
CB=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
# 硬编清理 A 路：下限认面集派生（图文双形态/链接音乐四面逐面在位）。
ha_r215s=$(printf '%s' "$IT" | partA ge - 'contentCard(radius: Radius.cardS)' 'if block.type == "imgTextCard"' '} else {')
ha_r215l=$(printf '%s' "$CB" | partA ge - 'contentCard(radius: Radius.cardL)' 'private var readyCard' 'private var errCard' 'private var skeleton' 'private var errorCard')
if census @e IT "$IT" 'contentCard(radius: Radius.cardS)' ">=$ha_r215s" @e CB "$CB" \
   'contentCard(radius: Radius.cardL)' ">=$ha_r215l" 'contentCard(radius: Radius.pill)' P @f "$SRC" \
   'contentCard\(radius: (22|32|999)\)' AE @f "$BVIEWSALL" 'contentCard\(radius: (22|32|999)\)' AE && [ "$ha_r215s" -gt 1 ] && [ "$ha_r215l" -gt 1 ]; then
  ok "R21-5 图文/链接/音乐卡面全走 Radius 令牌"
else
  bad "R21-5 卡面仍有写死半径"
fi
# R21-6 图片裁切与所在面同源：gallery/图片/视频/附件图/MD 图裁切半径全走令牌，各段写死
# 22/32/10零残留。
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWSALL")
# IB 尾锚沿革：拆分 B13 后 EditorHeaderView随编辑器视图族迁 $EVIEW，IB（ImageBlock-View 段，留
# $SRC）尾锚改判其后继声明extension MemoItem；IB 内三腿命中皆在
IB=$(awk '/^struct ImageBlockView/,/^func pickerFileName/' "$IMGVALL")
# VB 取段沿革：拆分 B3 后 VideoBlockView迁 MomentVideoViews.swift，改指 $VIDEO（段居新文件尾、
# 尾锚无对、抽至文件尾）。
VB=$(awk '/^struct VideoBlockView/,/^struct AttachmentRow/' "$VIDEO")
if census @e GB "$GB" 'LiftFrame(faceRadius: Radius.cardS)' P 'cornerRadius: 22' A @e IB "$IB" \
   'LiftFrame(faceRadius: Radius.cardS)' P @e VB "$VB" 'cornerRadius: 22' A @f "$BVIEWSALL" \
   'cornerRadius: Radius.cardL))' P @f "$MDVIEWSALL" 'cornerRadius: Radius.mdImage' P; then
  ok "R21-6 图裁切半径与面同源（gallery/图片/视频/附件/MD）"
else
  bad "R21-6 图裁切仍有独立写死半径"
fi
# R21-6 取段沿革：拆分 B8 后 MdImageView 随Md 族迁 MomentMdViews.swift，mdImage 半径腿改指
# $MDVIEWS（锁内容不变）。沿革（拆分 B9）：GB 随 GalleryBlockView 迁
# R21-7 修饰器默认值单源：三修饰器 struct 默认与
# 硬编清理 A 路：下限认修饰器集派生（Glass/Content 两 struct + 两入口逐件在位）。
ha_r217=$(partA ge "$TOKENS" 'radius: CGFloat = Radius.cardL' 'struct GlassCard' 'struct ContentCard' 'func contentCard' 'func glassCard')
if census @f "$TOKENS" 'radius: CGFloat = Radius.cardL' ">=$ha_r217" \
   'func overlayCard(radius: CGFloat = Radius.cardS)' P 'radius: CGFloat = (22|32)\)' AE \
   'radius: CGFloat = (22|32)$' AE @f "$SRC" 'radius: CGFloat = (22|32)\)' AE 'radius: CGFloat = (22|32)$' \
   AE && [ "$ha_r217" -gt 1 ]; then
  ok "R21-7 修饰器默认值全走 Radius 单源"
else
  bad "R21-7 修饰器默认值仍有写死"
fi
# R21-8 首页方卡单源：26 写死零残留、Radius.grid覆盖主卡/图卡裁切（2026-12-22
# 网格不折叠改判：幽灵层退役，锚集去幽灵形）。
# 硬编清理 A 路：下限认形态集派生（主卡/图区裁切/图卡裁切/左滑面逐形在位）。
ha_r218=$(partA ge "$HOMEALL" 'Radius.grid' 'glassCard(radius: Radius.grid' 'clipShape(CornerRect(tl: Radius.grid' 'RoundedRectangle(cornerRadius: Radius.grid' 'radius: Radius.grid')
if census @f "$SRC" '(corner)?[Rr]adius: 26\)' AE @f "$HOMEALL" '(corner)?[Rr]adius: 26\)' AE 'Radius.grid' \
   ">=$ha_r218" && [ "$ha_r218" -gt 1 ]; then
  ok "R21-8 首页方卡半径全走 Radius.grid"
else
  bad "R21-8 首页方卡仍有写死 26"
fi
# R21-9 行面与编辑描边单源：BlockRow 背景/描边统一 T.mdFaceRadius（任务39）、卡编辑描边走 cardS/cardL；
# 附件文件行半径走 Radius.attachmentFile 条件派生（宽屏 cardS=22 / 常态 cardL=32，Web editor.css
# fix_attachment_radius_wide.md）：派生本体唯一（改判注，偿还批二 A-2：拾起面单图判据已收口
AR=$(awk '/^struct AttachmentRow/,/^struct AttachmentBlockView/' "$BVIEWSALL")
if census @f "$EVIEWALL" 'cornerRadius: T.mdFaceRadius' P '? Radius.cardS : Radius.cardL' P \
   'contentCard(radius: wide' A @f "$TOKENS" 'static func attachmentFile(wide: Bool)' P \
   'wide ? cardS : cardL' =1 @e AR "$AR" 'contentCard(radius: Radius.attachmentFile(wide: wide))' P \
   'contentCard(radius: Radius.cardL)' A @e LF "$LF" 'Radius.attachmentFile(' P 'wide: editor.columnsActive' \
   P 'cardFace.radiusToken' P @f "$SRC" 'contentCard(radius: wide' A; then
  ok "R21-9 行面/描边/附件行半径走 Radius 条件派生（宽屏 22/常态 32、两面同源）"
else
  bad "R21-9 行面半径仍有写死或附件派生缺失"
fi

echo "[22] 修复批 K（音乐卡与图片线 F1–F11，定案 impl_batch_k.md）"
CBK=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
# K22-1 F1 销账（J1 已修、本批复核）：附件判图单
# 一口径 attIsImage（清单 MIME 优先 + 扩展集含
# svg/avif），旧本地扩展名表 imageExts 零残留。
# Phase 3 A7 改判 core 单源，合流并 census 机制。
if census @f "$HOMEALL" 'attIsImage(' PF 'mimeType:' P 'static func attIsImage' A \
   'attNameIsImage' A @f "$SRC" 'imageExts' A; then
  ok "K22-1 F1 附件判图 attIsImage core 单源（MIME 优先/svg/avif，Phase 3 A7）"
else
  bad "K22-1 F1 附件判图口径回潮"
fi
# K22-2 F3 裁定保留：缩放上限 ×4 + 保底 1.0 原式在位（保底使超大图 1:1 像素级查看恒可达）。
# 取段沿革：拆分 B16 后该式随 Zoomable-ImageView 迁 $IMGV，本腿改指（锁内容不变）。
if census @f "$IMGVALL" 'sv.maximumZoomScale = max(base * 4, 1)' PF; then
  ok "K22-2 F3 缩放上限 max(base*4, 1) 裁定式在位"
else
  bad "K22-2 F3 缩放上限式漂移"
fi
# K22-3 F2：IMGPAGE nat= 记自然像素（size×scale），旧点数式零残留。沿革：拆分 B3
# 后本段迁MomentImagePage.swift——像素式改指$IPAGE，旧式零残留扩至两文件同查。
if census @f "$IPAGE" 'nat=\(Int(img.size.width * img.scale))' PF 'nat=\(Int(img.size.width))x' AF @f "$SRC" \
   'nat=\(Int(img.size.width))x' AF; then
  ok "K22-3 F2 IMGPAGE nat= 像素口径（size×scale）"
else
  bad "K22-3 F2 IMGPAGE nat= 仍记点数"
fi
# K22-4 F4：附件分享单一实现——缺失记 ATT missing 不弹面、结局经 completionWithItems-Handler 记 ATT
# 行；旧两处 try? 吞错实现零残留。（取段沿革：拆分 B9 后 shareAttachmentFile
if census @f "$BVIEWSALL" 'func shareAttachmentFile(library: Library,' P 'ATT open \(fid) -> missing' PF \
   'var shareCompletion' P 'private func share(fid:' A 'private func shareAttachment(fid:' A @f "$SRC" \
   'completionWithItemsHandler' P 'private func share(fid:' A 'private func shareAttachment(fid:' A; then
  ok "K22-4 F4 附件分享单一实现 + ATT 结局打点"
else
  bad "K22-4 F4 附件分享仍有旧实现或打点缺失"
fi
# K22-5 F7：musicCard input 分支 + 空态胶囊在位，CardBlockView 内 EmptyView 兜底零残留；
# 两胶囊半径走 Radius.pill。（改判，偿还批二 A-2：分支判别收口 CardFace.derive，本组改锁面型derive
# 内 input 判据；段内 EmptyView 现为附
if census @e CBK "$CBK" 'case .inputPill' P 'case .emptyPill' P 'inputPill' P 'emptyPill' P @f "$KIND" \
   'i.status == "input"' P @f "$BVIEWSALL" 'media.music_paste_hint' P 'media.music_click_hint' P; then
  ok "K22-5 F7 音乐 input/空态胶囊呈现（面型派生驱动、不再整块隐形）"
else
  bad "K22-5 F7 音乐 input/空态仍无呈现"
fi
# K22-6 F8：error 卡 URL 可点开（openCard 闸）+重试钮接语言键，硬编码「重试」零残留。（沿革：拆分
# B9 后 K22-5 的 click_hint 腿、本组 retry 腿、K22-7 的 preview_unavailable
# 硬编清理 A 路：下限认卡面集派生（ready/err/error/url 四面逐面在位）。
ha_k226=$(printf '%s' "$CBK" | partA ge - 'onTapGesture { openCard() }' 'private var readyCard' 'private var errCard' 'private var errorCard' 'private var urlPill')
if census @e CBK "$CBK" 'onTapGesture { openCard() }' ">=$ha_k226" 'Text("重试")' A @f "$BVIEWSALL" 'media.retry' P && [ "$ha_k226" -gt 1 ]; then
  ok "K22-6 F8 error 卡 URL 可点 + 重试钮语言键"
else
  bad "K22-6 F8 error 卡 URL 仍不可点或重试硬编码"
fi
# K22-7 F9：兜底胶囊 URL 常显 + error 注记走语言键，旧「预览不可用」替换式字面量零残留。
if census @f "$BVIEWSALL" 'media.preview_unavailable' P '"预览不可用"' A @f "$SRC" '"预览不可用"' A; then
  ok "K22-7 F9 兜底胶囊 URL 常显 + 注记语言键"
else
  bad "K22-7 F9 兜底胶囊仍以注记替换 URL"
fi
# K22-8 F10：哔哩哔哩副标题抑制全式（来源 ||video 且 URL 含 bilibili/b23.tv）。
if census @e CBK "$CBK" 'private var isBilibili' P 'if !isMusic, isBilibili' P \
   'cardURL.contains("bilibili")' P 'cardURL.contains("b23.tv")' P; then
  ok "K22-8 F10 B 站副标题抑制 URL 分支在位"
else
  bad "K22-8 F10 B 站副标题抑制仍缺 URL 分支"
fi
# K22-9 改判（2026-12-08 FailToast 整替徽章 F5）：条目列表/完整时间/面板堆栈块退役——单条最新
# （@Published item 单值、新投递覆盖、entries/panelOpen 零残留）、detail 去向改 Diag FAILTOAST 行
# （kind/msg/detail= 全记、行数上限 WARN 4 / ERROR 8 沿原口径）、约 4s 自动消失（新投递 cancel
# 旧计时 + asyncAfter .now()+4 + seq 复核防误清新条）。（取段 $DIAG 不变；loc 零残留仍由
# [235] DG235-4 负对照守。）
FTK=$(awk '/^final class FailToast/,/^struct FailToastOverlay/' "$DIAG")
FTO=$(awk '/^struct FailToastOverlay/,/^final class DiagLog/' "$DIAG")
if census @e FTK "$FTK" '@Published var item: Item?' PF 'entries' A 'panelOpen' A \
   'kind == "WARN" ? 4 : 8' P 'FAILTOAST show' PF 'detail=' PF 'dismissWork?.cancel()' PF \
   'deadline: .now() + 4' PF 'self.item?.seq == mySeq' PF @e FTO "$FTO" 'if let item = toast.item' PF; then
  ok "K22-9 FailToast 单条最新 + detail 入 FAILTOAST Diag（cap 4/8）+ 4s 自动消失"
else
  bad "K22-9 FailToast 单条/detail/自动消失机制未补齐"
fi
# K22-10 改判（2026-12-08 FailToast 整替徽章 F6）：面板标题/清除钮与 errbadge.* 键退役删除；
# toast 文案由投递点 Lang.t("failtoast.*") 供给、呈现层只渲染 item.message 零硬编码。
if census @e FTO "$FTO" 'Text(item.message)' PF 'errbadge.' AF @f "$LIBALL" 'Lang.t("failtoast.' PF; then
  ok "K22-10 FailToast 文案走 failtoast 语言键（呈现层零硬编码、errbadge 键退役）"
else
  bad "K22-10 FailToast 文案回潮硬编码或 errbadge 键残留"
fi
# K22-11 F11：IP 兜底城名过英转中表——表本体 A6
# 下沉 core weather::city_to_cn（60 条，抽核首尾
# 与港台条目），原生经 FFI weatherCityToCn 在
# fetch 生产点单点应用、本地表零残留。
# 硬编清理 A 路：中文值计数认表臂集派生（每臂须同带中文值，不锁条目数）。
ha_k2211=$(sed -n '/pub fn city_to_cn/,/^}/p' ../../../crates/core/src/weather.rs | grep -c '=> "')
if census @f "$WEATHER" '? weatherCityToCn(name: raw) : raw' P 'func cityToCn' A \
   @f ../../../crates/core/src/weather.rs '"Beijing" => "北京"' P \
   '"Hong Kong" => "香港"' P '"Tainan" => "台南"' P \
   '=> "[^a-z"]' "=$ha_k2211" && [ "$ha_k2211" -gt 1 ]; then
  ok "K22-11 F11 IP 城名英转中 core 单源表 + 生产点单点应用"
else
  bad "K22-11 F11 IP 城名未转中文"
fi
# K22-12 图片页可用区公式对齐 Web（审计 L-4）：availH = 全高 − 126 − 40 − safeBottom，
# 呈现顶/底让位同值（判定与呈现同源）；旧 −66 与顶让 66 零残留于本页段。沿革：拆分 B3 后
IPG=$(awk '/struct ImagePageView/,/^struct ItemImageView/' "$IPAGE")
if census @e IPG "$IPG" 'geo.size.height - 126' PF '.padding(.top, 126)' PF '40 + geo.safeAreaInsets.bottom' \
   PF 'height - 66' AF '.padding(.top, 66)' AF; then
  ok "K22-12 图片页可用区公式（顶 126 / 底 40+safe）对齐 Web"
else
  bad "K22-12 图片页可用区公式漂移"
fi
# K22-13 图片页旋转复位（审计 L-5）：视口尺寸变化时倍率钳回 base + 偏移归零（lastViewport记账、
# resized 分支、contentOffset 复位三件）。取段沿革：拆分 B16 后三件随 Zoomable-
if census @f "$IMGVALL" 'var lastViewport: CGSize' P 'let resized = lastViewport != viewport' P \
   'sv.contentOffset = CGPoint(' P; then
  ok "K22-13 图片页视口变化复位（倍率/偏移）在位"
else
  bad "K22-13 图片页旋转复位缺件"
fi

echo "[23] 留白根治 + 复合卡内角规矩 + 浮层内容定高（0.9.54，定案 fix_lift_spacing.md）"
BR=$(awk '/private var rowMain/,/var liftFaceRadius/' "$EVIEWALL")
# S23-1 行盒间距机制：HStack spacing 恒 0（尾随幻影间距退役）、旧三元 spacing 零残留；
# 语义间隙就地（todo 文侧 leading 10）。取段沿革：拆分 B13 后 BlockRow 随编辑器
if census @e BR "$BR" 'spacing: 0) {' P 'block.type == "todo" ? 10 : 0' P @f "$SRC" \
   'spacing: block.type == "todo" ? 10 : 8' A; then
  ok "S23-1 BlockRow 间距恒 0、间隙就地（内容槽 = 行盒全宽）"
else
  bad "S23-1 行盒幻影间距回潮或间隙未就地"
fi
# S23-2 面与行盒同源：行内横向 padding 恒零（图/gallery 的 36 对称内缩已于
# 2026-11-28卡内几何改判退役——面 = 行盒全宽、与余卡同源；改判前本锁为「只剩内缩两处」）；行级
LF=$(awk '/var liftFaceRadius/,/var rowDragOffset/' "$EVIEWALL")
# 硬编清理 A 路：下限认 image/gallery 双支派生（两支逐支在位）。
ha_s232=$(printf '%s' "$LF" | partA ge - 'return nil' 'case "image":' 'case "gallery": return nil')
if census @e BR "$BR" 'padding(.horizontal,' =0 @e LF "$LF" 'return nil' ">=$ha_s232" && [ "$ha_s232" -gt 1 ]; then
  ok "S23-2 卡面 = 行盒同源（行内横向内缩零残留）、图片面框子视图内派生"
else
  bad "S23-2 行内横向内缩回潮或图片行级出框回潮"
fi
# S23-3 引用文内缩单源：行 leading 17（引号标带 3 +padding 14）、引号标挂面左上 overlay
# （任务39 去左条，quoteBar 零残留）。
if census @e BR "$BR" 'T.mdFaceQuoteTextX' P '.overlay(alignment: .topLeading)' P 'MdQuoteMark()' P 'T.quoteBar' =0; then
  ok "S23-3 引用引号标面缘化（任务39 去左条）、文内缩令牌 21/14 与 MD 同口径"
else
  bad "S23-3 引用行内条回潮或文内缩漂移"
fi
# S23-4 内角规矩机制：CornerRect 按位取角形状在位；图文卡子面、链接/音乐封面 + 骨架、gallery
# 瓦按位、首页图卡图区全走按位取角。沿革：2026-11-28 fix_native_gallery_batch——
IT=$(sed -n '/^struct ImgTextBlockView/,$p' "$BVIEWSALL")
CB=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWSALL")
# 硬编清理 A 路：下限认子面集派生（图文占位/行图裁切/图区裁切、链接封面/骨架封面逐面在位）。
ha_s234i=$(printf '%s' "$IT" | partA ge - 'CornerRect(' 'else if block.fileId != nil' '.frame(width: width, height: height)' 'private var imageArea')
ha_s234c=$(printf '%s' "$CB" | partA ge - 'CornerRect(' 'private var readyCard' 'private var skeleton')
if census @f "$TOKENS" 'struct CornerRect: Shape' P @e IT "$IT" 'CornerRect(' ">=$ha_s234i" @e CB "$CB" \
   'CornerRect(' ">=$ha_s234c" @e GB "$GB" '.clipShape(tileCorners(ix, items.count))' P 'tileCorners(ix, 2)' P @f \
   "$HOMEALL" 'clipShape(CornerRect(tl: Radius.grid,' P && [ "$ha_s234i" -gt 1 ] && [ "$ha_s234c" -gt 1 ]; then
  ok "S23-4 复合卡子面按位取角全点位（外圆内直）"
else
  bad "S23-4 子面按位取角缺失或回退全角裁切"
fi
# S23-5 gallery 间距单一令牌：gridGap 恒派生MediaGeom.gap（2026-11-28 卡内几何改判：两态同缝 4、
# 两端同规，旧内容 4 / 空态 6 两态派生退役），写死字面零残留。
if census @e GB "$GB" 'gridGap: CGFloat { MediaGeom.gap }' P 'spacing: gridGap' P 'isEmpty ? 6 : 4' A \
   'GridItem(.flexible(), spacing: 4)' A; then
  ok "S23-5 gallery 间距单一令牌派生（MediaGeom.gap、两态同缝）"
else
  bad "S23-5 gallery 间距令牌派生漂移或写死回潮"
fi
# S23-6 混排文贴顶：文半 frame 整高 + topLeading（与 textLabel 自身 topLeading 合计 ≥2 处）。
# 硬编清理 A 路：下限认双面派生（混排文半/textLabel 逐面在位）。
ha_s236=$(printf '%s' "$IT" | partA ge - 'alignment: .topLeading' 'if block.type == "imgTextCard"' 'private var textLabel')
if census @e IT "$IT" 'maxHeight: .infinity,' P 'alignment: .topLeading' ">=$ha_s236" && [ "$ha_s236" -gt 1 ]; then
  ok "S23-6 混排文本盒整高贴顶（Web .itr-text 口径）"
else
  bad "S23-6 混排文垂直居中回潮"
fi
# S23-7 图片空占位面：实色卡面 cardL（contentCard）+ padding 24 + 面内LiftFrame（Web
# .atomic-placeholder）。改判沿革：初版锁 glassCard 玻璃面——Web与同篇诸卡色差（用户 2026-11-29
# 实报），
IB=$(awk '/^struct ImageBlockView/,/^func pickerFileName/' "$IMGVALL")
if census @e IB "$IB" '.contentCard(radius: Radius.cardL)' P 'LiftFrame(faceRadius: Radius.cardL)' P \
   '.padding(24)' P; then
  ok "S23-7 图片空占位成面（实色卡面）、框随面派生"
else
  bad "S23-7 图片空占位无面、玻璃面回潮或行级借位回潮"
fi
# S23-8 ••• 菜单内容定高：menuPanelH 实测回写在位、面板帧高 = min(内容, cap)、旧撑满式maxHeight
# 帧零残留。沿革：拆分 B13 后 menuPanel/shareExported
MP=$(awk '/var menuPanel: some View/,/func shareExported/' "$EVIEWALL")
if census @f "$EVIEWALL" '@Published var menuPanelH: CGFloat = 0' P \
   'frame(maxHeight: max(200, ui.viewH - 67))' A @e MP "$MP" 'ui.menuPanelH > 0' P '.frame(height: min(' P \
   @f "$SRC" 'frame(maxHeight: max(200, ui.viewH - 67))' A; then
  ok "S23-8 ••• 菜单面板内容定高（实测回写）"
else
  bad "S23-8 菜单面板撑满回潮或回写缺失"
fi

echo "[24] 标题胶囊二次编辑根治（字段常驻 + 坞态冻结，定案 fix_title_capsule_reedit.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEWALL")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEWALL")
# T24-1 字段常驻（B-4 路径 B 改写）：字段 =TitleTextField representable（UIView 实例承载身份，
# 常驻比 SwiftUI 字段更硬）；截断态仍以 opacity 0 在层级、覆盖层呈现；SwiftUI 原
if census @e CAP "$CAP" 'ZStack {' P 'TitleTextField(' P '.opacity(truncated ? 0 : 1)' PF \
   '(^|[^a-zA-Z])TextField\(' AE 'if titleFocused ||' A; then
  ok "T24-1 标题字段常驻层级（representable 单一身份、旧字段零残留）"
else
  bad "T24-1 标题字段仍被条件替换出层级或 representable 缺失"
fi
# T24-2 覆盖层置焦路径（B-4 改写）：截断覆盖层在位、整行命中面、点按经
# SpatialTapGesture取位调具名入口 activateTitleFromCapsule（入口定义在 HDR 段内、记行 + 置焦一份）。
if census @e CAP "$CAP" 'if truncated {' P 'contentShape(Rectangle())' P 'SpatialTapGesture()' P \
   'activateTitleFromCapsule(' P @e HDR "$HDR" 'EDIT title focus via=capsule' P; then
  ok "T24-2 截断覆盖层点按置焦（具名入口 + 取位手势 + Diag 入口行）"
else
  bad "T24-2 截断覆盖层置焦路径缺失"
fi
# T24-3 坞态单点派生：dockCompact 定义一处、headerOverlay/capsuleWidth/动画值共用；阈值
# 字面仅剩定义处一处（防口径漂移与会话期坞翻转重建字段）。
# 改判（2026-12-25 滚动优化 A）：阈值派生迁 EditorScrollState 布尔边沿（scrollY 非发布、
# dockCompact 仅翻转发布），页眉只认 scroll.dockCompact——判据强度不变、字面据实改判。
# 硬编清理 A 路：下限认消费面集派生（定义/观察/分支/胶囊宽逐面在位）。
ha_t243=$(printf '%s' "$HDR" | partA ge - 'dockCompact' 'private var dockCompact' 'onChange(of: dockCompact)' 'if dockCompact {' 'let compact = dockCompact')
if census @e HDR "$HDR" 'scroll.dockCompact' P 'scroll.scrollY > 30' =0 'dockCompact' ">=$ha_t243" 'let compact = dockCompact' P @f MomentEditorModel.swift 'scrollY > 30' =1 && [ "$ha_t243" -gt 1 ]; then
  ok "T24-3 坞态 dockCompact 单点派生（编辑期冻结、双处共用）"
else
  bad "T24-3 坞态派生漂移或会话期仍可翻转"
fi
# T24-4 会话打点：聚焦落定记 session begin 行（主线经桥读 Diag 判读二次进入是否真落焦）。
if census @e CAP "$CAP" 'EDIT title session begin' P; then
  ok "T24-4 标题会话 Diag 打点在位"
else
  bad "T24-4 标题会话无 Diag 打点"
fi
# T24-5 既有行为锚（防回退，B-4 联动）：提交trim + 空回退（I4 换键后走 editor.untitled键、
# 字面锁同步改判）、Esc 快照源 titleBase两点不移；Enter 收口锚移到字段 Coordinator
if census @e HDR "$HDR" 'trimmed.isEmpty ? Lang.t("editor.untitled") : trimmed' P @e CAP "$CAP" \
   'ui.titleBase = editor.title' P @f "$TFIELD" 'func textFieldShouldReturn' P 'control.focused = false' P; then
  ok "T24-5 标题提交/快照既有口径 + Enter 收口在 Coordinator 在位"
else
  bad "T24-5 标题既有行为回退"
fi
# T24-6 两分支同构锚：titleCapsule 全段只一处定义、两分支各调一次（compact true/false）；
# 字段宿主与宽公式只有一份，禁分支内另起胶囊构造——竖排渲染异常的根治落在 represent-able
# 尺寸契约（T26-8）、两分支同构是其前提（fix_title_vertical_render.md）。
if census @e HDR "$HDR" 'private func titleCapsule' =1 'titleCapsule(compact: true)' =1 \
   'titleCapsule(compact: false)' =1; then
  ok "T24-6 两分支共用同一胶囊构造点（定义一处、调用两处）"
else
  bad "T24-6 胶囊构造点分裂（分支内另起构造）"
fi
# T24-7 口径对齐锁（AUD-B-02，用户 2026-11-28裁定）：标题胶囊以 Web title.rs / title_controller.rs
# 现行码为准绳——非编辑态超限截断（前 N +「…」）为正口径，旧 MEMORY
# W5 改判：限额随大屏档 duo.titleLimit（10/14/18，MomentDuoRail 单源）放大，
# 截断分流（非编辑态才截、量测与呈现同限额）语义不变，锚改认单源令牌。
# 硬编清理 A 路：下限认三消费面派生（激活量测/预览呈现/胶囊宽量测逐面在位）。
ha_t247=$(printf '%s' "$HDR" | partA ge - 'scalarPrefix(' 'let disp = scalarPrefix' 'Text(scalarPrefix' 'private var capsuleWidth')
if census @e HDR "$HDR" 'unicodeScalars.count > duo.titleLimit && !titleFocused' P \
   'scalarPrefix(ui.titleDraft, duo.titleLimit)' P 'scalarPrefix(' ">=$ha_t247" \
   'TitleCapsuleLayout.capsuleWidth(' P 'max(titleW, metaW) + 4' A @f "$TCARET" 'max(titleW, metaW) + 41' P && [ "$ha_t247" -gt 1 ]; then
  ok "T24-7 标题口径对齐 Web（非编辑态 duo.titleLimit 截断 + 定宽 +41 含边框）"
else
  bad "T24-7 标题口径漂移（截断分流/呈现构造/定宽边框项任一缺失）"
fi
# T24-8 预览态居中机制锁（fix_title_capsule_center）：预览（shown）
# 态两呈现者的字形居中指令必须显式在位——字段 textAlignment =.center（TFIELD 定义侧）、截断覆盖层
# multi-
if census @f "$TFIELD" 'f.textAlignment = .center' P @e CAP "$CAP" 'multilineTextAlignment(.center)' P; then
  ok "T24-8 预览态居中指令双形态在位（字段 .center + 覆盖层 multiline .center）"
else
  bad "T24-8 预览态居中指令缺失（覆盖层字形居中回潮）"
fi
# T24-9 定宽公式 + 帧链模型表驱动：TitleTap-Caret.swift（含 TitleCapsuleLayout）
# 与内嵌断言体一起以宿主 swiftc 编译运行。两部分都不自证（fix_title_center_short_text
T24D=$(mktemp -d)
cat > "$T24D/main.swift" <<'TITLEEOF'
// 标题胶囊量测（verify [24] T24-9）：定宽
// 公式 + 帧链模型案例矩阵。期望宽按 Web
// sync_width 公式手算（独立于被测算式）；
// 帧链模型以帧构型为入参双向受验（定宽帧
// 构型归 0、设备坏构型复现实测偏差），非
// 旧 centerDeviation 的恒 0 自证式。
import Foundation

var failures = 0
func runCase(_ name: String, titleW: Double,
             metaW: Double, avail: Double,
             expectW: Double) {
    let w = TitleCapsuleLayout.capsuleWidth(
        titleW: titleW, metaW: metaW,
        avail: avail)
    if abs(w - expectW) > 0.001 {
        failures += 1
        print("FAIL \(name) width got \(w) want \(expectW)")
    }
    // 帧链：行宽由胶囊宽独立导出（内距两侧
    // 对称）；定宽帧构型（原点 = 左内距、
    // 帧宽 = 行宽）下偏差归 0。构型是本式
    // 的输入、不是结论——app 实际构型由
    // T24-10/12 结构锁 + 设备探针守。
    let fw = TitleCapsuleLayout
        .fieldFrameWidth(capsuleWidth: w)
    if abs(fw - (expectW - 40)) > 0.001 {
        failures += 1
        print("FAIL \(name) fieldFrameW got \(fw) want \(expectW - 40)")
    }
    let d = TitleCapsuleLayout
        .inkCenterDeviation(
            capsuleWidth: w,
            fieldFrameX: TitleCapsuleLayout
                .hPad,
            fieldFrameWidth: fw)
    if d > 0.5 {
        failures += 1
        print("FAIL \(name) fixed-frame deviation \(d)")
    }
}

// 坏构型对照（模型双向受验）：帧宽 = 内容
// 进距宽、原点 = 行左缘——0.9.63/0.9.65
// 两次设备实测的字段构型。模型须复现其
// 实测偏差（期望取截图像素量测值；模型按
// 进距宽算得 14.0/13.5，与墨迹量测差
// 1.3/1.2 = 墨迹宽 < 进距宽的口径差，
// 容差 1.6）。
func runBroken(_ name: String,
               capsuleW: Double,
               contentW: Double,
               expectDev: Double) {
    let d = TitleCapsuleLayout
        .inkCenterDeviation(
            capsuleWidth: capsuleW,
            fieldFrameX: TitleCapsuleLayout
                .hPad,
            fieldFrameWidth: contentW)
    if abs(d - expectDev) > 1.6 {
        failures += 1
        print("FAIL \(name) broken-frame deviation got \(d) want ≈\(expectDev)")
    }
}

// 全文态短标题：宽由标题定（70 > meta 40）。
runCase("full-title", titleW: 70, metaW: 40,
        avail: 300, expectW: 111)
// meta 更宽：宽由 meta 定（180），短标题居
// 中于宽胶囊——偏心在此形态最显。
runCase("meta-wider", titleW: 42, metaW: 180,
        avail: 400, expectW: 221)
// 本案数值格（0.9.63 真机）：标题「使用
// 指南」4 字（量测宽 55、非截断、字段形态
// 呈现）× meta「09:56 · 共 147 字」全串
// （宽 82）——宽由 meta 定（123）、行宽
// 83。本格锁：定宽公式在本案数值下同值 +
// 定宽帧构型偏差归 0；同案坏构型（字段帧
// = 内容宽坐行左缘）的实测偏差 15.3 由
// 下方 runBroken 对照复现。
runCase("device-short-title-wide-meta",
        titleW: 55, metaW: 82,
        avail: 300, expectW: 123)
// 无标题占位格（0.9.65 真机）：空标题新建
// 篇——量测串 =「无标题」（进距宽 42），
// meta「13:14 · 共 0 字」宽 68 定胶囊宽
// 109（像素量测互证，见三修报告）。本格
// 锁空标题分流取占位串量宽 + 定宽公式 +
// 定宽帧构型归 0；占位呈现者的段落样式由
// T24-11 锁、同案坏构型实测偏差 14.7 由
// runBroken 对照复现。
runCase("untitled-placeholder",
        titleW: 42, metaW: 68,
        avail: 300, expectW: 109)
// 截断态：titleW = 显示串宽 154（10 字 +
// 省略号），meta 100。
runCase("truncated", titleW: 154, metaW: 100,
        avail: 500, expectW: 195)
// 截断 × meta 更宽：宽由 meta 定（200），显
// 示串 154 居中于 241 宽胶囊——旧覆盖层按
// leading 排布时偏差 (201−154)/2 = 23.5、
// 为偏心最显形态，居中后归 0。
runCase("truncated-meta-wider", titleW: 154,
        metaW: 200, avail: 500, expectW: 241)
// 钳上限：avail 266（坞宽 390 − 124），公式
// 宽 641 钳至 266；行宽 226、定宽帧构型
// 中心仍合。
runCase("clamped-max", titleW: 600, metaW: 100,
        avail: 266, expectW: 266)
// 钳下限：紧凑态 meta 不计（0），公式宽 51
// 抬至下限 66。
runCase("clamped-min", titleW: 10, metaW: 0,
        avail: 300, expectW: 66)
// avail 低于下限：maxW 以 66 兜底。
runCase("avail-floor", titleW: 200, metaW: 50,
        avail: 50, expectW: 66)
// 坏构型对照：两次设备实测构型（内容宽帧
// 坐行左缘）须被同一模型复现。
runBroken("device-0.9.63-short-title",
          capsuleW: 123, contentW: 55,
          expectDev: 15.3)
runBroken("device-0.9.65-placeholder",
          capsuleW: 109, contentW: 42,
          expectDev: 14.7)

if failures == 0 {
    print("TITLE_CENTER_PASS")
} else {
    print("TITLE_CENTER_FAIL \(failures)")
    exit(1)
}
TITLEEOF
SWIFTC24=""
for c24 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c24" ] && [ -x "$c24" ]; then
    SWIFTC24="$c24"; break
  fi
done
if [ -n "$SWIFTC24" ] \
   && "$SWIFTC24" -O -o "$T24D/center_test" \
        "$TCARET" "$T24D/main.swift" 2>"$T24D/err.log" \
   && [ "$("$T24D/center_test" 2>/dev/null)" = "TITLE_CENTER_PASS" ]; then
  ok "T24-9 标题量测表驱动全过（定宽公式 + 帧链模型双向受验）"
else
  bad "T24-9 标题量测失败（swiftc=$SWIFTC24，详见编译/运行输出）"
  sed 's/^/    T24-9: /' "$T24D/err.log" | head -5
  "$T24D/center_test" 2>/dev/null | sed 's/^/    T24-9: /' | head -5
fi
rm -rf "$T24D"
# T24-10 字段定宽帧机制锁（fix_title_center_short_text 改判；前身为 fix_title_capsule_center2
# 的弹性帧锁）：字段行内居中两度栽在「按意图断言」——初版sizeThatFits 契约（0.9.63 真机证伪：字止）
# 内必须有 .frame(width:恒以定值向子视图提议），且同段不得再
FIELDSEG=$(echo "$CAP" | awk '/TitleTextField\(/,/if truncated \{/')
if census @e FIELDSEG "$FIELDSEG" 'TitleTextField(' P '.frame(width: capsuleWidth - 40)' PF \
   '.frame(maxWidth: .infinity)' AF; then
  ok "T24-10 字段定宽帧在位（帧宽由胶囊定宽值派生、与协商脱钩）"
else
  bad "T24-10 字段定宽帧缺失或弹性帧回潮（短标题居中回潮）"
fi
# T24-11 占位居中机制锁（fix_title_center_short）：空标题时呈现者是字段占位串（attributedPlaceholder
# ），其绘制对齐只认属性串自带的段落样式——字段 text-必须有段落样式 .center 且经 .para-
APPLYSEG=$(awk '/static func applyFont/,/^    }/' "$TFIELD")
if census @e APPLYSEG "$APPLYSEG" 'attributedPlaceholder' P 'alignment = .center' P '.paragraphStyle' P; then
  ok "T24-11 占位串居中段落样式在位（空标题占位呈现者自带居中指令）"
else
  bad "T24-11 占位串缺居中段落样式（空标题占位左偏回潮）"
fi
# T24-12 行宽同源 + 设备探针链锁（fix_title_center_short_text）：① 行宽同源——字段定宽帧与落点映射的
# rowW 必须同出「胶囊宽 − 40」一式：MomentApp.swift
ACTSEG=$(awk '/private func activateTitleFromCapsule/,/^}/' "$EVIEWALL")
# 硬编清理 A 路：总数认双落点分解派生（rowW 映射/定宽帧逐点在位）。
ha_t2412=$(( $(cntAF 'rowW: Double(capsuleWidth - 40)' "$EVIEWALL") + $(cntAF '.frame(width: capsuleWidth - 40)' "$EVIEWALL") ))
if census @f "$EVIEWALL" 'capsuleWidth - 40' "=$ha_t2412" 'rowW: Double(capsuleWidth - 40)' =1 '.frame(width: capsuleWidth - 40)' =1 '"titleGeometry"' P @e ACTSEG "$ACTSEG" 'capsuleWidth - 40' \
   P @f "$TFIELD" 'weak var fieldView' P 'func titleGeometryString' P @f "$UITESTALL" '"title_geometry"' P \
   'title_center_geometry' P && [ "$ha_t2412" -gt 1 ]; then
  ok "T24-12 行宽同源（定宽帧与落点 rowW 同式）+ 标题几何探针链在位"
else
  bad "T24-12 行宽同源破裂或标题几何探针链缺环"
fi
# T24-13 文本体居中机制锁（fix_title_glyph_center，五修）：帧环已正后字形环未合——0.9.66
# 桥自办设备实证：展示态短标题帧偏差 0.05、textRect 偏差 0.05 皆正，字不许各备一份漂移）；② 普查——
# 全仓（构造单点外不得另起属性构造）、零出现（不得新增属性串赋值路径绕开
# 硬编清理 A 路：认双呈现者上下文集派生（文本本体/占位串逐者在位）。
ha_t2413=$(printf '%s' "$APPLYSEG" | partA eq - '.paragraphStyle: centerPara' 'f.defaultTextAttributes' 'f.attributedPlaceholder')
if census @e APPLYSEG "$APPLYSEG" 'defaultTextAttributes' P '.paragraphStyle: centerPara' "=$ha_t2413" \
   'alignment = .center' =1 @f "$TFIELD" 'attributedText' A \
   && [ "$(grep -h 'defaultTextAttributes =' ./*.swift | wc -l | tr -d ' ')" = 1 ] && [ "$ha_t2413" -gt 1 ]; then
  ok "T24-13 文本体居中段落样式在位（与占位同点同式、属性构造单点普查合）"
else
  bad "T24-13 文本体缺居中段落样式或属性构造单点破裂（真实短标题左偏回潮）"
fi
# T24-14 空文本插入点口径锁（fix_title_caret_start 改判，原 fix_title_caret_center 的居中锁）：沿革—
# —0.9.67 桥自办占位格以胶囊中心量光标得偏差 23.2 判覆盖强制居中；用户 2026-11-28 18:28 实拍裁定：
# 光标插在占位字中间属怪异，系统零、不入 [73] 棘轮存量，同 [74] 组纪归）；判据（块起始缘参照、≤1.0）
# 不变，
T24COUT=$(python3 - <<'PYEOF'
import glob, sys
total = 0
clamp = 0
ttf = ""
uit = ""
for path in sorted(glob.glob("./*.swift")):
    src = open(path, encoding="utf-8").read()
    total += src.count("override func caretRect")
    if path.endswith("MomentEditorTextView.swift"):
        clamp = src.count("override func caretRect")
    if path.endswith("TitleTextField.swift"):
        ttf = src
    if "MomentBridgeUITest" in path:
        # 拆分沿革：标题探针随场景族分置 10 件，
        # 改 UITest 族合读（口径不变）。
        uit += src
problems = []
# 改判（2026-12-23 220 光标高根治）：位置/亲和全认系统，
# 唯一覆盖 = EditorTextView super 矩形内底锚钳高一处；
# census 恒 1/1，多一处即自研回潮。
if total != 1 or clamp != 1:
    problems.append(
        "caretRect override census %d clamp %d != 1/1"
        % (total, clamp))
if ";p=" not in ttf or \
        "attributedPlaceholder" not in ttf:
    problems.append(
        "placeholder block edges (p=) missing")
if 'payload["placeholderL"]' not in uit:
    problems.append("probe placeholderL missing")
if "placeholder_caret_at_block_start" \
        not in uit or \
        'num("placeholderL")' not in uit:
    problems.append(
        "block-start metric missing/drifted")
if "caret_centered" in uit:
    problems.append(
        "retired caret_centered still present")
if "ph.size()" in ttf:
    problems.append(
        "size()-sum block derivation residue")
if "usedRect(for:" not in ttf:
    problems.append(
        "TextKit usedRect derivation missing")
if ";pf=" not in ttf or ";ph=" not in ttf:
    problems.append(
        "font-basis readback segments missing")
if 'payload["fieldFontSize"]' not in uit \
        or 'payload["placeholderFontSize"]' \
        not in uit:
    problems.append(
        "font-basis payload keys missing")
if problems:
    print("T24-14 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("T24-14 OK")
PYEOF
)
if [ "$T24COUT" = "T24-14 OK" ]; then
  ok "T24-14 空文本插入点口径改判在位（caretRect 覆盖零处全认系统、占位格以块起始缘为参照、旧居中量法退役、p= 派生经 TextKit 字段字体基）"
else
  bad "T24-14 空文本插入点口径破裂（覆盖回潮或占位格量法漂移回胶囊中心）：$T24COUT"
fi


# verify_ios 分段 02：组 [16] 至 [24]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[16] MCP 桥 M1+M2（连通 + 语义读写/运维动作，方案 plan_app_mcp_bridge.md，M2 定案 impl_bridge_m2.md）"
# B16-1 桥六文件 + 中继在位，构建名单/链接行齐全
# （build-app2.sh 桥六遍 .o 全在链接行）。
bridgefiles=1
for f in "$BPROTO" "$BTRANS" "$BRIDGEALL" "$BTOOLSALL" \
         "$BOPSALL" "$BSET" "$RELAY"; do
  [ -f "$f" ] || bridgefiles=0
done
if [ "$bridgefiles" = 1 ] \
   && has 'class BridgeRoom' "$RELAY" \
   && has 'bridge_protocol.o' "$SH" \
   && has 'bridge_transport.o' "$SH" \
   && has 'bridge_tools.o' "$SH" \
   && has 'bridge_ops.o' "$SH" \
   && has 'bridge_settings.o' "$SH" \
   && has '"$OUT/bridge.o"' "$SH"; then
  ok "B16-1 桥六文件 + 中继在位、构建六遍与链接行齐全"
else
  bad "B16-1 桥文件/中继缺失或构建名单不全"
fi
# B16-2 默认关 + 凭据落点：开关读 UserDefaults
# bridgeEnabled（缺省 false）；配对凭据类键只许
# 出现在 Keychain 段，UserDefaults 调用零混入。
if has 'forKey: "bridgeEnabled"' "$BRIDGEALL" \
   && has 'setEnabled' "$BRIDGEALL" \
   && has 'bridge.setEnabled' "$BSET" \
   && ! grep -E 'UserDefaults[^)]*(pairingId|scopes|clientKey)' \
        "$BRIDGEALL" "$BPROTO" "$BTRANS" "$BTOOLSALL" \
        "$BOPSALL" "$BSET" >/dev/null 2>&1; then
  ok "B16-2 默认关在位、凭据零 UserDefaults"
else
  bad "B16-2 默认关/凭据落点不对"
fi
# B16-3 工具集边界（M3a 改写，U3 批增补，
# 快照恢复批再增补，M3c 批再增补，导出重写
# 批增补 export_probe，量测口径统一批增补
# metrics_open_settle/metrics_input_latency，
# diag-gap S1 增补 export_fail_probe）：
# 协议清单 47 件逐名在 BPROTO（M2 的 22 +
# 在席 4 + uitest 4 + rescue_arm_safe_mode 1
# + M3a 场景 3 + 量测 1 + metrics_drag_trace
# 1 + backup_restore_snapshot 1 + M3c 运维
# 命令 4 + M3c 救援 2 + 量测口径 2）；正文级 4 名（待端到端加密专项评
# 审，方案 §12.1/附录 B.3）在桥文件与中继的
# 代码行零注册（注释提及不算，与 [2] 的代码
# 行口径一致）。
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
         metrics_input_latency backup_restore_snapshot; do
  grep -q "\"$t\"" "$BPROTO" || toolsok=0
done
bcode=$(grep -v '^[[:space:]]*//' "$BPROTO" "$BTRANS" \
        "$BRIDGEALL" "$BTOOLSALL" "$BOPSALL" "$BSET" "$RELAY")
forbidok=1
for t in notes_create editor_insert_block \
         editor_update_block editor_set_block_type; do
  echo "$bcode" | grep -q "\"$t\"" && forbidok=0
done
if [ "$toolsok" = 1 ] && [ "$forbidok" = 1 ]; then
  ok "B16-3 工具清单 47 件齐全、正文级未评审工具零注册"
else
  bad "B16-3 工具清单漂移或未开放工具混入注册"
fi
# B16-4 BRIDGE 打点清单（方案 §9.5）：start/state/
# pairing_started/paired/tool/tools_rejected/
# ops_refresh/revoked/error 齐全。
if has 'BRIDGE start enabled=' "$BRIDGEALL" \
   && has 'BRIDGE state ' "$BRIDGEALL" \
   && has 'BRIDGE pairing_started fp=' "$BRIDGEALL" \
   && has 'BRIDGE paired scopes=' "$BRIDGEALL" \
   && has 'BRIDGE tool ' "$BRIDGEALL" \
   && has 'BRIDGE tools_rejected reason=ops_disabled' "$BRIDGEALL" \
   && has 'BRIDGE error code=' "$BRIDGEALL" \
   && has 'BRIDGE revoked via=' "$BRIDGEALL" \
   && has 'BRIDGE ops_refresh source=' "$BOPSALL"; then
  ok "B16-4 BRIDGE 打点清单齐全"
else
  bad "B16-4 BRIDGE 打点缺项"
fi
# B16-5 OPS guard：桥步名登记 + 协调器启动消费
# isDisabled(OpsStep.bridge)；安全模式受限分发在位。
if has 'static let bridge = "MCP桥"' "$OPS" \
   && has 'isDisabled(OpsStep.bridge)' "$BRIDGEALL" \
   && has 'safe_mode_limited' "$BTOOLSALL"; then
  ok "B16-5 桥步 OPS guard + 安全模式受限分发在位"
else
  bad "B16-5 桥步 guard/受限分发缺失"
fi
# B16-6 OPS 三层回读源：bootApplied 快照（判定入
# 口落点）+ 三层键 + effectiveFrom=next_launch。
# 沿革：拆分 B12 后 bootAppliedOps 快照随
# Library 迁 MomentLibrary.swift，两腿改指
# $LIBRARY（锁内容不变）。
if has 'bootAppliedOps' "$LIBALL" \
   && has 'bootAppliedOps = OpsDirectives.cached()' "$LIBALL" \
   && has '"bootApplied"' "$BOPSALL" \
   && has '"currentCache"' "$BOPSALL" \
   && has '"lastFetch"' "$BOPSALL" \
   && has '"next_launch"' "$BOPSALL" \
   && has 'fetchWithOutcome' "$OPS"; then
  ok "B16-6 OPS 三层回读 + bootApplied 快照 + refresh 逐源结果在位"
else
  bad "B16-6 三层回读/bootApplied/逐源结果缺失"
fi
# B16-7 设置接线：桥行 + 桥页构造在位。
# P-07 改判（2026-12-03）：桥行自根数据
# 组收进高级页——根侧接线改 Sub.advanced
# + 高级行 + AdvancedView 构造点，桥行
# 本体与桥页构造改自高级页文件直读（判
# 据「桥行与桥页接线在位」不变、落点随
# 迁）。形态升级（PD73 纪律）：原 has 链
# 六点在位判定改 python 普查单点（弱形态
# 零增量、判据逐项不变）。
B167OUT=$(python3 - "$SETALL" "$BSET" <<'PYEOF'
import sys
sv = open(sys.argv[1], encoding="utf-8").read()
bset = open(sys.argv[2], encoding="utf-8").read()
adv = open("MomentSettingsAdvanced.swift",
           encoding="utf-8").read()
problems = []
for lit, src, where in (
        ("case .advanced", sv, "SETALL"),
        ('"settings.advanced"', sv, "SETALL"),
        ("AdvancedView(library:", sv, "SETALL"),
        ('"settings.bridge"', adv, "ADV"),
        ("BridgeSettingsView()", adv, "ADV"),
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
  ok "B16-7 高级页桥行 + 桥页接线在位（P-07 收纳改判）"
else
  bad "B16-7 设置接线缺失：$B167OUT"
fi
# B16-8 配对身份稳定 + 待配对会话落盘（根治，
# 定案 fix_bridge_pairing_state.md）：pending
# 会话存 Keychain（pendingPairingId 落点）；开始
# 配对先查已 paired 守卫与 pending 复用，未过期
# 不得新铸 pid。
if has 'var pendingPairingId' "$BRIDGEALL" \
   && has 'kcSet("pendingPairingId"' "$BRIDGEALL" \
   && has 'persistPending(session)' "$BRIDGEALL" \
   && has 'connectNow(reason: "begin_guard")' "$BRIDGEALL" \
   && has 'begin_resume' "$BRIDGEALL" \
   && has 'func dropPending' "$BRIDGEALL" \
   && has 'clearPendingPairing' "$BRIDGEALL"; then
  ok "B16-8 待配对会话落盘 + 身份不轮换守卫在位"
else
  bad "B16-8 会话落盘/身份守卫缺失"
fi
# B16-9 状态校准时点 + 先问中继再谈过期（根治
# 同案）：revalidatePairing 单点在位且调用点
# ≥4（启动/开关/回前台/开始配对/设置页）；设置
# 页 onAppear 接线；queryPairingStatus 内
# pair/status 查询行必须在本地过期日志行之前
# （本地时钟不得抢先判死）。
seg=$(sed -n '/private func queryPairingStatus/,/private func finishPairing/p' "$BRIDGEALL")
qpos=$(echo "$seg" | grep -n 'pair/status' | head -1 | cut -d: -f1)
epos=$(echo "$seg" | grep -n 'BRIDGE pairing_expired' | head -1 | cut -d: -f1)
if has 'func revalidatePairing' "$BRIDGEALL" \
   && has 'bridge.revalidatePairing()' "$BSET" \
   && [ "$(grep -c 'revalidatePairing()' "$BRIDGEALL")" -ge 4 ] \
   && [ -n "$qpos" ] && [ -n "$epos" ] \
   && [ "$qpos" -lt "$epos" ] \
   && has 'identity.pairingId = p.id' "$BRIDGEALL" \
   && has 'connectNow(reason: "paired")' "$BRIDGEALL"; then
  ok "B16-9 校准时点齐全 + 先问中继 + 落盘连接同点"
else
  bad "B16-9 校准时点/查询次序/同点落盘缺失"
fi
# B16-10 能力门（M2）：分发器 write/ops 两集合 +
# scope_denied 前置拦截双分支；中继同表门 +
# 写面超时 30s。
if has 'static let writeScopeTools' "$BTOOLSALL" \
   && has 'static let opsScopeTools' "$BTOOLSALL" \
   && [ "$(grep -c 'code: "scope_denied"' "$BTOOLSALL")" -ge 2 ] \
   && has 'WRITE_SCOPE_TOOLS' "$RELAY" \
   && has 'WRITE_TIMEOUT_MS = 30000' "$RELAY"; then
  ok "B16-10 能力门双层（write/ops 集合 + scope_denied + 中继同表/写超时）"
else
  bad "B16-10 能力门缺失或中继门不同步"
fi
# B16-11 两段提交（M2，方案 §7.3）：twoStageTools
# + actionToken 签发 + confirmation_required；
# 永删段 confirmMemoId 逐字校验。
if has 'static let twoStageTools' "$BTOOLSALL" \
   && has '"actionToken": token' "$BTOOLSALL" \
   && has 'code: "confirmation_required"' "$BTOOLSALL" \
   && grep -qF 'args["confirmMemoId"] as? String == id' "$BTOOLSALL"; then
  ok "B16-11 两段提交（令牌绑定 + confirmation_required + 永删 id 逐字校验）"
else
  bad "B16-11 两段提交机制缺失"
fi
# B16-12 快照先行（M2，方案 §9.3）：只读 FFI 句
# 柄直调 exportBackup 落 bridge-snapshots；桥六
# 文件 exportZip( 零出现（不污染备份新鲜度）。
if has 'openReadonly' "$BTOOLSALL" \
   && has 'exportBackup' "$BTOOLSALL" \
   && has 'bridge-snapshots' "$BTOOLSALL" \
   && ! grep -q 'exportZip(' "$BPROTO" "$BTRANS" \
        "$BRIDGEALL" "$BTOOLSALL" "$BOPSALL" "$BSET"; then
  ok "B16-12 写前快照只读直调 + 桥内零 exportZip"
else
  bad "B16-12 快照链缺失或桥内混入 exportZip"
fi
# B16-13 幂等与守卫（M2）：paramsHash 同口径、
# 幂等冲突/修订冲突错误码、guardedMemo docHash
# 守卫在位。
if has 'static func paramsHash' "$BTOOLSALL" \
   && has 'code: "idempotency_conflict"' "$BTOOLSALL" \
   && has 'code: "revision_conflict"' "$BTOOLSALL" \
   && has 'func guardedMemo' "$BTOOLSALL"; then
  ok "B16-13 幂等回放/冲突 + docHash 守卫在位"
else
  bad "B16-13 幂等/守卫机制缺失"
fi
# B16-14 安全模式受限集（M2，方案 §9.6 八件逐
# 名；M3c 改判九件：rescue_open_readonly 入
# 集——出安全模式方向的救援动作、与 try_
# normal 同族，其语境只在安全模式、不入集
# 永不可达；运维命令签发/撤销与清缓存仍在
# 集外，见 feat_bridge_m3c.md）；try_normal
# 桥路径：非安全模式拒绝 + via=bridge 标记
# + 救援动作留痕同点。
safeset=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort | tr '\n' ' ')
if [ "$safeset" = "app_state bridge_status diag_search diag_tail ops_get_effective ops_refresh rescue_open_readonly rescue_status rescue_try_normal_start " ] \
   && has 'code: "not_in_safe_mode"' "$BOPSALL" \
   && has 'RESCUE action normal-retry via=bridge' "$BOPSALL" \
   && has 'recordRescueAction("normal-retry")' "$BOPSALL"; then
  ok "B16-14 受限集九件（§9.6 八件 + M3c 只读打开）+ try_normal 桥路径留痕"
else
  bad "B16-14 受限集漂移或 try_normal 路径缺失"
fi
# B16-15 清单三方一致（仓内两侧）：BPROTO
# toolNames 与中继 TOOLS 名集合 diff 为空且同
# 为 47 件（连接器 ALLOWED_TOOLS 已由快照恢
# 复批同步 backup_restore_snapshot、M3c 批
# 同步运维命令四件与救援两件，导出重写批同
# 步 export_probe，量测口径统一批同步
# metrics_open_settle/metrics_input_latency，
# diag-gap S1 同步 export_fail_probe，
# 仓外不查）。
# manifestHash 注记：5dc82322…（sha256(
# "2025-06-18|" + 47 名排序连接)，运行时两
# 边计算对账）。
protonames=$(sed -n '/static let toolNames/,/\]/p' "$BPROTO" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort)
relaynames=$(awk '/^const TOOLS = \[/{f=1} f{print} f&&/^\];/{exit}' "$RELAY" \
  | grep -o 'name: "[a-z_]*"' | sed 's/name: "//; s/"$//' | sort)
if [ "$protonames" = "$relaynames" ] \
   && [ "$(echo "$protonames" | wc -l | tr -d ' ')" = 47 ]; then
  ok "B16-15 App/中继工具清单一致（47 件，diff 空）"
else
  bad "B16-15 App/中继工具清单不一致"
fi
# B16-16 设置写白名单（M2）：toggleRegistry 只
# 含 diagAutodel；天气 key 只有清（removeObject
# 自填覆盖）无写——桥六文件 weatherKey_ 仅此一
# 处落点。
tgset=$(sed -n '/static let toggleRegistry/,/\]/p' "$BTOOLSALL" \
  | grep -o '"[a-zA-Z_]*"' | tr -d '"')
wkline=$(grep -h 'weatherKey_' "$BPROTO" "$BTRANS" \
  "$BRIDGEALL" "$BTOOLSALL" "$BOPSALL" "$BSET")
if [ "$tgset" = "diagAutodel" ] \
   && [ "$(echo "$wkline" | wc -l | tr -d ' ')" = 1 ] \
   && echo "$wkline" | grep -q 'forKey: "weatherKey_"'; then
  ok "B16-16 开关白名单仅 diagAutodel + 天气 key 只清不写"
else
  bad "B16-16 设置写白名单漂移或出现经桥写天气 key 路径"
fi
# B16-17 布防入册机制（M2 §7.3 接线批）：
# rescue_arm_safe_mode 同在 ops 能力集、两段
# 集、数据写管线集（幂等辖面）；处理器在
# BOPS（标记写 + Diag 登记行 + next_launch 口
# 径 + arm_write_failed 码）；中继 OPS 集同
# 名在位；受限集不收由 B16-14 的八件精确集
# 合断言守恒（本条只作显式负查）。
OPSEG=$(sed -n '/static let opsScopeTools/,/\]/p' "$BTOOLSALL")
TSSEG=$(sed -n '/static let twoStageTools/,/\]/p' "$BTOOLSALL")
DWSEG=$(sed -n '/static let dataWriteTools/,/\])/p' "$BTOOLSALL")
SLSEG=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLSALL")
if echo "$OPSEG" | grep -q '"rescue_arm_safe_mode"' \
   && echo "$TSSEG" | grep -q '"rescue_arm_safe_mode"' \
   && echo "$DWSEG" | grep -q '"rescue_arm_safe_mode"' \
   && ! echo "$SLSEG" | grep -q '"rescue_arm_safe_mode"' \
   && has 'func rescueArmSafeMode' "$BOPSALL" \
   && has 'RESCUE arm set id=' "$BOPSALL" \
   && has '"next_launch"' "$BOPSALL" \
   && has 'code: "arm_write_failed"' "$BOPSALL" \
   && has '"rescue_arm_safe_mode"' "$RELAY" \
   && grep -q 'OPS_SCOPE_TOOLS = new Set(\[.*rescue_arm_safe_mode' "$RELAY"; then
  ok "B16-17 布防入册（ops/两段/幂等三集 + 处理器 + 中继同表 + 受限集不收）"
else
  bad "B16-17 布防入册机制缺失或集合漂移"
fi
# B16-18 桥稳定性·App 侧（fix_bridge_stability）：
# 传输层代次作用域（迟到回调验代次、旧代不碰新
# 连接状态）+ 前台 5s 探活 + 路径看门狗 + 用户可
# 见触发重置退避 + 连接生命周期打点（connect /
# session down 带 reason 与时长）；sendPing 旧死
# 方法零残留。
if has 'private var generation' "$BTRANS" \
   && has 'guard gen == self.generation' "$BTRANS" \
   && has 'reason: "send_error"' "$BTRANS" \
   && ! has 'func sendPing' "$BTRANS" \
   && has 'func probeLiveness' "$BRIDGEALL" \
   && has 'probe_timeout' "$BRIDGEALL" \
   && has 'NWPathMonitor' "$BRIDGEALL" \
   && has 'connectNow(reason: "path")' "$BRIDGEALL" \
   && has 'if reason != "backoff" { backoffAttempt = 0 }' "$BRIDGEALL" \
   && has 'BRIDGE connect reason=' "$BRIDGEALL" \
   && has 'BRIDGE session down reason=' "$BRIDGEALL"; then
  ok "B16-18 桥稳定性 App 侧（代次传输 + 前台探活 + 路径看门狗 + 退避重置 + 生命周期打点）"
else
  bad "B16-18 桥稳定性 App 侧机制缺失"
fi
# B16-19 桥稳定性·中继侧（fix_bridge_stability）：
# 选连按 epoch/新鲜度 + 逐 socket lastSeenAt 僵
# 尸判定 + pending 按连接打标隔离 + webSocketError
# 处理器 + 等设备短窗 + alarm 僵尸回收；no-device
# 回码带 retryable。
if has 'STALE_SOCKET_MS' "$RELAY" \
   && has 'WAIT_DEVICE_MS' "$RELAY" \
   && has 'att.lastSeenAt' "$RELAY" \
   && has 'entry.ws === ws' "$RELAY" \
   && has 'failPendingFor' "$RELAY" \
   && has 'webSocketError' "$RELAY" \
   && has 'setAlarm' "$RELAY" \
   && has '"no live device connection", true' "$RELAY"; then
  ok "B16-19 桥稳定性中继侧（选连/僵尸判定/pending 隔离/等设备窗/alarm 回收）"
else
  bad "B16-19 桥稳定性中继侧机制缺失"
fi
# B16-20 桥续连根治（fix_bridge_reconnect_flow）：
# R1 会话恢复令牌（App：Keychain 同级落盘 +
# resume 首帧 + challenge 持留/补答 + resume
# ok/fallback 打点 + 吊销清令牌；中继：只存
# sha256 + 常时比对 + completeAuth 轮换下发 +
# resume_rejected 回退）+ R2 ping/presence 段存
# 储调用零残留 + A2 探活三修正（connected 门 /
# pong 即结案 / 判定窗 2s）+ A3 scopes 变化才写。
PROBESEG=$(sed -n '/private func probeLiveness/,/^    }$/p' "$BRIDGEALL")
PINGSEG=$(sed -n '/control === "ping"/,/^      }$/p' "$RELAY")
PRESSEG=$(sed -n '/presence \/ incident_hint/,/return;/p' "$RELAY")
if has 'kcGet("resumeToken")' "$BRIDGEALL" \
   && has 'func clearResumeToken' "$BRIDGEALL" \
   && has '"moment.control": "resume"' "$BRIDGEALL" \
   && has 'resumeInFlight' "$BRIDGEALL" \
   && has 'heldChallengeNonce' "$BRIDGEALL" \
   && has 'func answerChallenge' "$BRIDGEALL" \
   && has 'BRIDGE resume ok' "$BRIDGEALL" \
   && has 'BRIDGE resume fallback' "$BRIDGEALL" \
   && has 'if granted != identity.scopes' "$BRIDGEALL" \
   && has 'func finishProbeIfSatisfied' "$BRIDGEALL" \
   && echo "$PROBESEG" | grep -q 'linkState == "connected"' \
   && echo "$PROBESEG" | grep -qF '.now() + 2' \
   && has 'RESUME_TTL_MS' "$RELAY" \
   && has 'resumeTokenHash' "$RELAY" \
   && has 'hashEqualHex' "$RELAY" \
   && has 'async completeAuth' "$RELAY" \
   && has 'control === "resume"' "$RELAY" \
   && has 'resume_rejected' "$RELAY" \
   && ! echo "$PINGSEG" | grep -q 'this.record()\|saveRecord' \
   && ! echo "$PRESSEG" | grep -q 'this.record()\|saveRecord'; then
  ok "B16-20 桥续连根治（R1 令牌轮换/回退/吊销 + R2 ping/presence 零存储 + A2 探活三修正 + A3 scopes 条件写）"
else
  bad "B16-20 桥续连根治机制缺失"
fi
# B16-23 快照恢复入册机制（M3 backup_restore_
# snapshot，定案 impl_bridge_backup_restore.md）：
# 锁机制面不锁文案——ops/两段/数据写管线三集
# 在位 + 受限集不收（§9.6）；处理器在 BRESTORE
# 且恢复前强制再快照走 takeSnapshot 直取（非会
# 话复用）+ snapshot_not_found/snapshot_failed
# 双码 + 在席守卫；换库走 Library 内部同路
# bridgeRestoreFromSnapshot；中继 OPS 集同名；
# 构建接线（Restore 提及 31 = 全遍次级 + 自有
# primary 遍、bridge_restore.o ×2）。
if echo "$OPSEG" | grep -q '"backup_restore_snapshot"' \
   && echo "$TSSEG" | grep -q '"backup_restore_snapshot"' \
   && echo "$DWSEG" | grep -q '"backup_restore_snapshot"' \
   && ! echo "$SLSEG" | grep -q '"backup_restore_snapshot"' \
   && has 'func restoreSnapshot' "$BRESTORE" \
   && has 'takeSnapshot(' "$BRESTORE" \
   && has 'backup_restore_snapshot:pre' "$BRESTORE" \
   && has 'code: "snapshot_not_found"' "$BRESTORE" \
   && has 'code: "snapshot_failed"' "$BRESTORE" \
   && has 'EditorSeatRegistry.shared' "$BRESTORE" \
   && has 'func snapshotRecord' "$BTOOLSALL" \
   && has 'func bridgeRestoreFromSnapshot' "$LIBALL" \
   && has '"backup_restore_snapshot"' "$RELAY" \
   && grep -q 'OPS_SCOPE_TOOLS = new Set(\[.*backup_restore_snapshot' "$RELAY" \
   && [ "$(grep -c 'MomentBridgeRestore.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'bridge_restore.o' "$SH")" = 2 ]; then
  ok "B16-23 快照恢复入册（ops/两段/管线三集 + 恢复前强制快照 + 双码 + 在席守卫 + 内部同路 + 中继同表 + 构建接线）"
else
  bad "B16-23 快照恢复入册机制缺失或集合漂移"
fi
# B16-23 两沿革：计数锁随构建登记增 library
# 遍改判 51→52（拆分 B12）、增 editorview
# 遍改判 52→53（拆分 B13）、增 editormodel
# 遍改判 53→54（拆分 B14）、增 icons
# 遍改判 54→55（图标批）、增 imgviews
# 遍改判 55→56（拆分 B16）、其后随各批文件
# 登记逐增，0.9.81 合流实树 61 遍对账改判
# （homerows/recyclebin/avatarpress 三批合
# 流后）；桥实况调度批增 liveactivity 遍改
# 判 61→62；内部同路 has 腿
# 随 bridgeRestoreFromSnapshot 迁
# MomentLibrary.swift 改指 $LIBRARY；
# 0.9.123 合流计数改判 198→199（两线各增
# 一 primary 遍、合流树实测据实，账见
# release_0.9.123.md §二）。
# B16-QR-1..4 配对二维码（impl_pairing_qr）：载荷
# 只消费 pairingURL() 单一构造点（构造点
# queryItems 恒 pid+fp 两项、设置页引用恰一处
# = 二维码、构建名单含 bridge_qr.o；沿革：原
# 引用两处含「打开配对页」链接钮，该钮已随配
# 对 App 内确认批退役——确认改走协调器
# confirmPairing 直达中继 JSON 通道，外跳清
# 零由 B16-PAIRAPP-1 锁）；
# 二维码生成文件与构造点函数体内凭据词零出现
# （私钥存取/客户端密钥/会话恢复令牌）；二维码
# 视图恰一处且位于待配对分支内（已配对分支随
# 分支结构零出现）；有效期行与 expiresAtMs 数
# 据源同在待配对分支。
BQR=MomentBridgeQR.swift
PAIRSEG=$(sed -n '/func pairingURL/,/^    }$/p' "$BRIDGEALL")
PENSEG=$(sed -n '/if let pending = bridge.pendingPairing/,/} else if bridge.isPaired {/p' "$BSET")
if [ -f "$BQR" ] \
   && [ "$(grep -c 'pairingURL()' "$BSET")" = 1 ] \
   && has 'makePairingQRImage(url.absoluteString)' "$BSET" \
   && has 'bridge_qr.o' "$SH" \
   && echo "$PAIRSEG" | grep -q 'URLQueryItem(name: "pid"' \
   && echo "$PAIRSEG" | grep -q 'URLQueryItem(name: "fp"' \
   && [ "$(echo "$PAIRSEG" | grep -c 'URLQueryItem')" = 2 ]; then
  ok "B16-QR-1 二维码载荷单源（pairingURL 恰 pid+fp、设置页引用恰一处、构建名单齐）"
else
  bad "B16-QR-1 二维码载荷单源锁缺失"
fi
if [ -f "$BQR" ] \
   && ! grep -q 'clientKey\|resumeToken\|privateKey\|keyTag' "$BQR" \
   && ! echo "$PAIRSEG" | grep -q 'clientKey\|resumeToken'; then
  ok "B16-QR-2 凭据零入码（生成文件 + 构造点函数体）"
else
  bad "B16-QR-2 二维码链出现凭据词"
fi
if [ "$(grep -c 'makePairingQRImage' "$BSET")" = 1 ] \
   && echo "$PENSEG" | grep -q 'makePairingQRImage'; then
  ok "B16-QR-3 二维码视图恰一处且在待配对分支内"
else
  bad "B16-QR-3 二维码视图位置/计数不对"
fi
if echo "$PENSEG" | grep -q 'bridge.pair_expires' \
   && echo "$PENSEG" | grep -q 'pending.expiresAtMs'; then
  ok "B16-QR-4 待配对有效期行在位（pair_expires + expiresAtMs）"
else
  bad "B16-QR-4 待配对有效期行缺失"
fi
# B16-PAIRAPP-1..4 配对 App 内确认
# （fix_bridge_pairing_inapp）：外跳清零（设
# 置页 openURL 与 pair_open 引用零残留）、协
# 调器 confirm 单点在位（confirmPairing 直
# 调 /pair/confirm + pairing_confirmed 打
# 点）、密钥卫生（Diag 行零密钥词、密钥无落
# 盘写点）、中继 JSON 通道在位
# （room/pair-confirm 转发恰两处 = 网页表单
# + App JSON 同入 DO 单点、版本 1.1.0）、勾
# 选面与密钥卡呈现齐。
if ! grep -q 'openURL' "$BSET" \
   && ! grep -q 'bridge.pair_open' "$BSET" \
   && has 'func confirmPairing' "$BRIDGEALL" \
   && has '"/pair/confirm"' "$BRIDGEALL" \
   && has 'BRIDGE pairing_confirmed' "$BRIDGEALL" \
   && has 'bridge.pair_confirm' "$BSET"; then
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
if [ "$(grep -c 'room/pair-confirm' "$RELAY")" = 2 ] \
   && has 'RELAY_VERSION = "1.1.0"' "$RELAY"; then
  ok "B16-PAIRAPP-3 中继 JSON confirm 通道在位（双通道同入 DO 单点）"
else
  bad "B16-PAIRAPP-3 中继 JSON 通道缺失"
fi
if has 'bridge.pair_scope_read_note' "$BSET" \
   && has 'bridge.pair_scope_write_note' "$BSET" \
   && has 'bridge.pair_scope_ops_note' "$BSET" \
   && has 'bridge.key_title' "$BSET" \
   && has 'func dismissClientKey' "$BRIDGEALL"; then
  ok "B16-PAIRAPP-4 勾选面与密钥卡呈现齐（scopes 三行 + 密钥卡 + 关闭单点）"
else
  bad "B16-PAIRAPP-4 呈现面缺失"
fi
# B16-21 OPS 生效口径双轨收敛（S13，
# fix_ops_effective_scope）：effectiveScope 构造
# 单点（MomentOps 定义恰 1 处）+ 两回报面各引用
# 1 次、同名键各 1 处 + 四轴键与六步值齐全。
if [ "$(grep -c 'static func effectiveScopeDict' "$OPS")" = "1" ] \
   && [ "$(grep -c 'OpsDirectives.effectiveScopeDict()' "$BOPSALL")" = "2" ] \
   && [ "$(grep -c '"effectiveScope"' "$BOPSALL")" = "2" ] \
   && has '"launchDecision": "next_launch"' "$OPS" \
   && has '"stepGuards": "immediate"' "$OPS" \
   && has '"dispatcherTightening": "immediate"' "$OPS" \
   && has '"bridgeStartGate": "next_bridge_start"' "$OPS" \
   && has 'OpsStep.attachTypes: "immediate"' "$OPS" \
   && has 'OpsStep.diagFreezePersist: "immediate"' "$OPS" \
   && has 'OpsStep.weatherRefresh: "immediate"' "$OPS" \
   && has 'OpsStep.mathPreheat: "immediate"' "$OPS" \
   && has 'OpsStep.bridge: "mixed"' "$OPS" \
   && has 'OpsStep.watchdog: "next_launch"' "$OPS"; then
  ok "B16-21 OPS effectiveScope 构造单点 + 两回报同名同形 + 轴键/六步齐全"
else
  bad "B16-21 effectiveScope 构造/引用/字段缺失"
fi
# B16-22 单轨漂移文本零残留（退役即删除口径）：
# 旧单轨表述两串在 app 源码归零（布防回报的
# effectiveFrom=next_launch 属实、豁免不动）。
if ! grep -q '本次不生效' ./*.swift \
   && ! grep -q '生效点恒为下次启动' ./*.swift; then
  ok "B16-22 OPS 单轨漂移文本零残留"
else
  bad "B16-22 漂移文本残留（本次不生效/生效点恒为下次启动）"
fi
# B16-24 清单四方对账（偿还批四 C-3，audit_
# patch_debt §九.4）：B16-3 只验清单名在 BPROTO
# 在位、B16-15 只对 App↔中继两方——本条立全链
# 集合恒等（任一方单向多出/漏失即红并点名）：
# ① 端内 toolNames == 中继 TOOLS == 连接器
# ALLOWED_TOOLS（连接器在仓外，路径可达时实读
# 对账；不可达（tree 克隆）时该腿注记跳过，证
# 据面见 repay_patch_debt_4.md）；② 分发真达：
# BTOOLS 分发 switch 的 case 集 ∪ 中继自声明
# RELAY_TOOLS 集 == toolNames（每件被宣告工具
# 或在 App 分发、或由中继自执行，无第三种）；
# ③ 门集两侧恒等：write/ops/uitest 三 scope 集
# App == 中继同名集；④ 门集子集普查：BTOOLS
# 全部 *Tools 门集（字面集 + union 派生集）名
# 皆 ⊆ toolNames（门表笔误名永不命中即红）；
# ⑤ 两段集 ⊆ ops∪uitest 门（两段件必先过能力
# 门的登记不变量）；⑥ 清单哈希外部锚：以
# BPROTO 同式（protocolVersion + "|" + 排序名
# 逗号连接）复算 sha256，须与装机桥自办实读
# 的运行时清单哈希全串相等（部署面实证值，
# 非被测代码自产）。锚值沿革：37 件锚
# 1c2fe22e… 为 0.9.66 装机实读值；M3c 清单
# 扩 43 件后锚改 f03d9c45…——新值以同一规
# 范式复算（旧 37 名以同式复算恰回旧锚、方
# 法自证），待下版装机桥自办实读复核（与快
# 照批入册时改法一致）。导出重写批增
# export_probe 扩 44 件，锚再改 310daa68…
# （同式复算，待下版装机实读复核，同上）。
# 量测口径统一批增 metrics_open_settle/
# metrics_input_latency 扩 46 件，锚再改
# 5dc82322…（同式复算，待下版装机实读复
# 核，同上）。diag-gap S1 增 export_fail_
# probe 扩 47 件，锚再改 da581170…（同式
# 复算，待下版装机实读复核，同上）。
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
cases = set(re.findall(r'case "([a-z_]+)":',
                       sw.split("\n        default:", 1)[0]))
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
for name in re.findall(
        r"static let (\w+): Set<String>", tools):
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
want_hash = ("da581170a7781025657558379aa5d66347976e0"
             "69ea8ec5d1311b13c979f4b8b")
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
# T17-1 宿主文件 + 构建集成：文件在位、build 脚本
# 含其编译遍（transition.o）与链接项。
if [ -f "$TRANS" ] && has 'MomentEditorTransition.swift' "$SH" \
   && has 'transition.o' "$SH"; then
  ok "T17-1 转场宿主文件 + 构建集成（编译遍/链接）在位"
else
  bad "T17-1 宿主文件或 build 集成缺失"
fi
# T17-2 UIKit 单一转场：宿主以 pushViewController
# 呈现，转场落点经 transitionCoordinator completion。
if has 'pushViewController' "$TRANS" \
   && has 'transitionCoordinator' "$TRANS"; then
  ok "T17-2 UIKit push + 转场协调器 completion 在位"
else
  bad "T17-2 宿主未以 UIKit push/协调器落点呈现"
fi
# T17-3 首帧前置：push 前 loadViewIfNeeded + 强制
# 布局一趟（首帧构建落在转场窗外）。
if has 'loadViewIfNeeded' "$TRANS" \
   && has 'layoutIfNeeded' "$TRANS"; then
  ok "T17-3 首帧前置构建（loadView+layout）在位"
else
  bad "T17-3 首帧前置缺失（构建回落转场窗内）"
fi
# T17-4 认领门三点齐：EditorModel 开门点、块视图
# 认领条件含门、宿主在 completion 后开门。
# 改判（补丁债偿还批一 A-1）：认领条件由
# updateUIView 内联闭包收口至 attemptInitial-
# Claim 尝试单点（guard 形态），本条改锁单点
# 段内双旗同在——机制（认领必过门）不变、载
# 体单点化。沿革：拆分 B10 后 attemptInitial-
# Claim 随编辑器文本族迁 MomentEditorText
# .swift，取段改指 $ETEXT（锁内容不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
CLAIMSEG=$(awk '/private func attemptInitialClaim/,/^    }/' "$ETEXTALL")
if has 'func openFocusGate' "$EMODELALL" \
   && printf '%s' "$CLAIMSEG" | grep -q 'ed.wantsInitialFocus, ed.focusGateOpen' \
   && has 'openFocusGate()' "$TRANS"; then
  ok "T17-4 认领门三点齐（开门/门控认领/宿主调用）"
else
  bad "T17-4 认领门缺环（认领可能重回转场窗内）"
fi
# T17-5 旧呈现路径零残留：代码行无 nav.dest 的
# .editor 写入、无 Dest 的 .editor 目的地。
if ! echo "$CODE" | grep -q 'nav\.dest = \.editor' \
   && ! echo "$CODE" | grep -q 'case \.editor'; then
  ok "T17-5 旧 destination 编辑器路径零残留"
else
  bad "T17-5 旧路径残留（nav.dest=.editor / case .editor）"
fi
# T17-6 新建入口收敛：落焦意图置位全文件恰一处
# （createAndOpen），旧四处散写已收敛。
n_flag=$( { grep -v '^[[:space:]]*//' "$SRC"; grep -v '^[[:space:]]*//' "$HOMEALL"; } | grep -c 'wantsInitialFocus = true')
if [ "$n_flag" = 1 ] && has 'func createAndOpen' "$HOMEALL"; then
  ok "T17-6 新建四入口收敛 createAndOpen（置位恰 1）"
else
  bad "T17-6 置位计数=$n_flag（应 1）或收敛函数缺失"
fi
# T17-7 TRANSITION 打点：宿主一行四时点在位。
if has 'TRANSITION id=' "$TRANS" \
   && has 'kind=' "$TRANS" && has 'claim=' "$TRANS"; then
  ok "T17-7 TRANSITION 打点（build/anim/claim/kb）在位"
else
  bad "T17-7 TRANSITION 打点缺失（下轮无从验单段动画）"
fi
# T17-8 settle claim 段规范化：ok/inwindow 形态
# （claimSeg）在位、旧 ms 形态零残留。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'let claimSeg' "$EMODELALL" \
   && ! echo "$CODE" | grep -qF 'claim=\(traceMs(traceDest, traceClaim))ms'; then
  ok "T17-8 settle claim 段 ok/inwindow 形态（旧 ms 零残留）"
else
  bad "T17-8 settle claim 段未规范化或旧形态残留"
fi
# T17-9 图片页呈现移交宿主：ImagePageView 只在宿
# 主文件构造（MomentApp 内旧构造点零残留），返回
# 出口 onClose/onBack 接线在位。
# 沿革：拆分 B13 后 onClose/onBack 接线随
# EditorView 迁 MomentEditorView.swift，两
# 腿改指 $EVIEW（锁内容不变）。
if has 'ImagePageView(' "$TRANS" \
   && ! echo "$CODE" | grep -q 'ImagePageView(' \
   && has 'var onClose' "$EVIEWALL" && has 'onBack: onClose' "$EVIEWALL"; then
  ok "T17-9 图片页经宿主呈现 + 返回出口接线在位"
else
  bad "T17-9 图片页呈现未移交或返回出口缺失"
fi
# T17-10 列表侧共演抑制：新建回合包在
# disablesAnimations 事务里（行插入不与转场共演）。
if has 'tx.disablesAnimations = true' "$HOMEALL" \
   && has 'withTransaction(tx)' "$HOMEALL"; then
  ok "T17-10 新建回合禁动画事务（行插入不共演）在位"
else
  bad "T17-10 列表共演抑制缺失"
fi
# T17-11 双栏 independent 栏内距（审计 L-2）：左
# 栏 trailing 16 + 线贴左栏右缘 + 右栏 leading
# gap+15（净距 gap+32 = Web）；panelLeftX 右栏
# 原点账同步（栏宽扣线 1、其后 1 + gap + 15）。
# 取段沿革：拆分 B13 后 wideColumns 随
# EditorView 迁 MomentEditorView.swift，WC
# 取段与原点账两腿改指 $EVIEW（锁内容不变）。
# 分道E二次拆分再沿革：wideColumns/twoPaneRow
# 随 Content 分册放宽去 private，段锚改无
# private 形态（判据不变）。
WC=$(awk '/var wideColumns: some View/,/var twoPaneRow: some View/' "$EVIEWALL")
if echo "$WC" | grep -qF '.padding(.trailing, 16)' \
   && echo "$WC" | grep -qF '.padding(.leading, gap + 15)' \
   && ! echo "$WC" | grep -qF '.padding(.leading, half)' \
   && has 'contentW - 32 - 1' "$EVIEWALL" \
   && has 'colW + 1 + gap + 15' "$EVIEWALL"; then
  ok "T17-11 independent 栏内距 16/gap+15 + 菜单原点账同步"
else
  bad "T17-11 independent 栏内距或 panelLeftX 原点账漂移"
fi
# T17-12 正文顶 padding 对齐 Web 155（审计
# L-7）：三形态 padding 各一、浮层 indepen-
# dent 偏移各一、占位账 195/187/179 各一，旧
# 168 在编辑几何面零残留。
# 沿革：拆分 B13 后 155 六腿随 EditorView 迁
# MomentEditorView.swift 改指 $EVIEW；168
# 零残留两腿改判两文件合计恒 0（同行算术和
# 式、锁内容不变）。
# 改判（2026-12-04，fix_menu_unify_formU，
# R51）：浮层偏移原三层（斜杠层/卡菜单层/文
# 本族菜单层）——文本族菜单层随形态 U 退役，
# 偏移计数 3 改判 2（斜杠层 + 统一菜单层）。
# 加固（2026-12-06，R52 读代码找问题）：`? 155 : 0`
# 在 MomentEditorMenus.swift 的说明注释里也出现一次，
# 裸 grep 把它算进偏移计数（3 vs 锁值 2，恒红）；
# 计数前先剥注释行，锁意图（代码层两处偏移）不变。
if [ "$(grep -c 'padding(.top, 155)' "$EVIEWALL")" = 3 ] \
   && [ "$(grep -v '^[[:space:]]*//' "$EVIEWALL" | grep -c '? 155 : 0')" = 2 ] \
   && [ "$(( $(grep -c 'padding(.top, 168)' "$SRC") + $(grep -c 'padding(.top, 168)' "$EVIEWALL") ))" = 0 ] \
   && [ "$(( $(grep -c '? 168 : 0' "$SRC") + $(grep -c '? 168 : 0' "$EVIEWALL") ))" = 0 ] \
   && has 'ui.viewH - 195' "$EVIEWALL" \
   && has 'ui.viewH - 187' "$EVIEWALL" \
   && has 'ui.viewH - 179' "$EVIEWALL"; then
  ok "T17-12 正文顶 155 三形态 + 浮层偏移 + 占位账全同步"
else
  bad "T17-12 正文顶 155 落点不齐或 168 残留"
fi

echo "[19] 自救机制 R2+R3（规格 plan_native_rescue.md S4/S5/S7/S8 + Diag guard 真隔离）"
STORAGE_RS=../../../crates/storage/src/lib.rs
BIND_SWIFT=../bindings/moment_ffi.swift
# R19-1 FFI 只读链全套：storage 只读打开（READ_ONLY
# flag）+ ffi 构造子 + bindings 工厂方法 + 契约表
# 新行（计数由 [6] 双向比对兜底）。
if has 'pub fn open_readonly' "$STORAGE_RS" \
   && has 'SQLITE_OPEN_READ_ONLY' "$STORAGE_RS" \
   && has 'pub fn open_readonly' "$FFI_RS" \
   && has 'openReadonly' "$BIND_SWIFT" \
   && has 'checksum_constructor_momentlibrary_open_readonly' "$FFI_RS"; then
  ok "R19-1 只读打开 FFI 全链（storage/ffi/bindings/契约表）"
else
  bad "R19-1 只读打开 FFI 链缺件（bindgen 全套是否走完）"
fi
# R19-2 openMode 四态 + 只读进入路径在位。
# 沿革：拆分 B12 后 OpenMode 与只读进入路径
# 随 Library 迁 MomentLibrary.swift，五腿
# 改指 $LIBRARY（锁内容不变）。
if has 'enum OpenMode' "$LIBALL" \
   && has 'case none, readWrite, readOnly, readOnlyCopy' "$LIBALL" \
   && has 'var isReadOnly' "$LIBALL" \
   && has 'func enterReadOnly()' "$LIBALL" \
   && has 'MomentLibrary.openReadonly(' "$LIBALL"; then
  ok "R19-2 openMode 四态 + enterReadOnly 直开路径在位"
else
  bad "R19-2 openMode/只读进入路径缺失"
fi
# R19-3 门面拒写五 kind 齐备 + READONLY 行模板。
# 偿还批四 C-1 改判：五条在位改调用点 kind 集
# 恒等——全文件 writeBlocked("…") 调用实参集
# 恰为五 kind（某写入口漏 guard 时其 kind 集
# 缺员、新增未登记 kind 混入皆点名即红）。
# 沿革：拆分 B12 后拒写门面随 Library 迁
# MomentLibrary.swift，普查入参与行模板腿
# 改指 $LIBRARY（kind 集口径不变）。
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
if [ "$R193CODE" = 0 ] \
   && has 'READONLY write-blocked kind=' "$LIBALL"; then
  ok "R19-3 只读门面拒写五 kind（调用点 kind 集恒等 + READONLY 行模板）"
else
  bad "R19-3 拒写 kind 不全（写入口漏 guard）"
fi
# R19-4 只读 reload 不真删（feat_recycle_bin
# 改判）：旧锁锁「只读态待删过期仅隐藏」记行
# 在位——两态模型下 reload 全程无真删分支
# （过期真删整段退役、只读与正常态同路），
# 判据改判为更强的机制面：reload 段内
# removeMemo 零 + 旧记行零残留 + 再水化登
# 记行在位。回植 reload 内真删恰红。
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
# R19-5 副本回退：tmp 救援目录 + mode=copy 落点。
# 沿革：拆分 B12 后四腿随 Library 迁
# MomentLibrary.swift，改指 $LIBRARY。
if has 'moment-rescue-ro' "$LIBALL" \
   && has 'finishEnterReadOnly(mode: "copy")' "$LIBALL" \
   && has 'RESCUE readonly open ok mode=' "$LIBALL" \
   && has 'RESCUE readonly open fail err=' "$LIBALL"; then
  ok "R19-5 只读副本回退（tmp 目录 + mode 记行）在位"
else
  bad "R19-5 副本回退缺失或记行不全"
fi
# R19-6 看门狗：阈值单一定义 + fired 行 + OPS 步名
# 登记与消费 + 浮条定义/根挂载。
# 沿革：拆分 B12 后阈值/fired 行/步名消费/
# enterRescueFromWatchdog 随 Library 迁
# MomentLibrary.swift，四腿改指 $LIBRARY；
# 浮条根挂载腿（WatchdogBar(library）在
# $SRC 不动。
if [ "$(grep -c 'static let watchdogSeconds' "$LIBALL")" = 1 ] \
   && has 'RESCUE watchdog fired step=' "$LIBALL" \
   && has 'OpsStep.watchdog' "$LIBALL" \
   && has 'static let watchdog = ' "$OPS" \
   && has 'struct WatchdogBar' "$RESCUE" \
   && has 'WatchdogBar(library' "$SRC" \
   && has 'func enterRescueFromWatchdog()' "$LIBALL"; then
  ok "R19-6 看门狗 12s（单一阈值/OPS 可禁/浮条挂根）在位"
else
  bad "R19-6 看门狗缺件（阈值/fired 行/步名/浮条）"
fi
# R19-7 快照环：环文件/环长/折行/BOOT snap/导出附段。
# （导出附段沿革：拆分 B4 后调用点随 DiagView
# 迁 $DIAGVIEW，该 has 改指新文件。）
if has 'rescue-log.json' "$LAUNCH" \
   && has 'ringLimit = 20' "$LAUNCH" \
   && has 'struct RescueSnapshot' "$LAUNCH" \
   && has 'RESCUE log actions=' "$LIBALL" \
   && has 'BOOT snap db=' "$LIBALL" \
   && has 'RescueLogStore.exportText()' "$DIAGVIEW"; then
  ok "R19-7 状态快照环（环 20/折行/补写/导出附入）在位"
else
  bad "R19-7 快照环缺件"
fi
# R19-7 两腿沿革：拆分 B12 后 RESCUE log /
# BOOT snap 两行随 Library 迁 MomentLibrary
# .swift，改指 $LIBRARY（锁内容不变）。
# R19-8 快照字段黑名单：快照结构内绝无备忘内容
# 字段（只记元数据是 S5 总红线）。
SNAPSEG=$(awk '/^struct RescueSnapshot/,/^enum RescueLogStore/' "$LAUNCH")
if ! echo "$SNAPSEG" | grep -qE 'var (title|content|fileName)\b'; then
  ok "R19-8 快照字段黑名单干净（无 title/content/fileName）"
else
  bad "R19-8 快照结构混入备忘内容字段（违反 S5 红线）"
fi
# R19-9 Diag guard 真隔离：记行只写 today 的出口
# 在位；结构 flush 内 guard 判定行序在清脏行之前
# （被跳过时脏标保留、记行不得顺带写出结构）。
# （取段沿革：拆分 B4 改指 $DIAG，见 [12] 注。）
DIAGSEG=$(awk '/^final class DiagLog/,/^struct FlowLayout/' "$DIAG")
FLUSHSEG=$(echo "$DIAGSEG" | awk '/func flushStructuralPersist/{f=1} f{print} f&&/^    \}$/{exit}')
p_guard=$(echo "$FLUSHSEG" | grep -n 'isDisabled' | head -1 | cut -d: -f1)
p_clear=$(echo "$FLUSHSEG" | grep -n 'structuralDirty = false' | head -1 | cut -d: -f1)
if echo "$DIAGSEG" | grep -q 'func persistToday()' \
   && echo "$DIAGSEG" | grep -q 'self?.persistToday()' \
   && [ -n "$p_guard" ] && [ -n "$p_clear" ] \
   && [ "$p_guard" -lt "$p_clear" ]; then
  ok "R19-9 Diag 分文件落盘 + guard 先判后清脏（真隔离）"
else
  bad "R19-9 Diag guard 隔离形态不对（persistToday/行序）"
fi
# R19-10 缓存清理边界：动作行带字节数；清理器段
# 只许 caches/tmp/URLCache，零 Application Support。
CLEANSEG=$(awk '/^enum RescueCacheCleaner/,/^struct WatchdogBar/' "$RESCUE")
if has 'RESCUE action cache-clear bytes=' "$RESCUE" \
   && echo "$CLEANSEG" | grep -q 'cachesDirectory' \
   && echo "$CLEANSEG" | grep -q 'temporaryDirectory' \
   && echo "$CLEANSEG" | grep -q 'removeAllCachedResponses' \
   && ! echo "$CLEANSEG" | grep -q 'applicationSupportDirectory'; then
  ok "R19-10 缓存清理清单封闭（缓存三处，零 Support 域）"
else
  bad "R19-10 缓存清理越界或缺件"
fi
# R19-11 只读呈现与退出：横幅（两形态共用内容）+
# 新建卡只读隐藏 + 回页/复位两件套。
# 沿革：拆分 B12 后 exitReadOnlyToRescue/
# prepareNormalStart 随 Library 迁
# MomentLibrary.swift，两腿改指 $LIBRARY；
# 横幅键消费跨两文件（Library 同源文案函数
# + ListView 渲染点），该腿改两文件同查
# （OR 在位、与原 has 等价）；新建卡隐藏腿
# 与救援页调用腿不动。
if { has 'rescue.readonly_banner' "$HOMEALL" || has 'rescue.readonly_banner' "$LIBALL"; } \
   && has 'func exitReadOnlyToRescue()' "$LIBALL" \
   && has 'func prepareNormalStart()' "$LIBALL" \
   && has '!library.loadFailed && !library.isReadOnly' "$HOMEALL" \
   && has 'library.prepareNormalStart()' "$RESCUE"; then
  ok "R19-11 只读横幅 + 退出唯一路径（回页/复位）在位"
else
  bad "R19-11 只读呈现/退出路径缺件"
fi
# R19-12 救援页动作 3/5 接线：只读打开与清缓存
# 均经本页动作函数落到 Library/清理器。
if has 'func openReadonly()' "$RESCUE" \
   && has 'library.enterReadOnly()' "$RESCUE" \
   && has 'func clearCaches()' "$RESCUE" \
   && has 'RescueCacheCleaner.clear()' "$RESCUE"; then
  ok "R19-12 救援页只读/清缓存动作接线在位"
else
  bad "R19-12 救援页动作 3/5 接线缺失"
fi
# R19-14 救援页/看门狗浮条宽屏收窄（E-2，用户
# 裁定；编号顺延避与救援批 R19-13 同号）：救援
# 页内容框 720 居中、浮条 600，各恰一处（与设
# 置族 SettingsContainer 同口径）。
if [ "$(grep -cF '.frame(maxWidth: 720)' "$RESCUE")" = 1 ] \
   && [ "$(grep -cF '.frame(maxWidth: 600)' "$RESCUE")" = 1 ]; then
  ok "R19-14 救援页 720 + 看门狗浮条 600 收窄在位"
else
  bad "R19-14 救援页宽屏收窄缺失或重复"
fi
# R19-13 看门狗 arm 前移（救援完整性批，P2-2）：
# Library.init 段内有 armWatchdog() 调用（独立于
# 任何视图出现）；全文件 armWatchdog() 恰三处
# （定义 + init 恒 arm + load 续期）。
# 偿还批四 C-1 改判：恰三处计数改点名普查——
# 出现点逐个按所在段归名 {定义， init 段，
# load 段} 各恰一（段界由函数定义行派生）。
# 沿革：拆分 B12 后 armWatchdog 三点随
# Library 迁 MomentLibrary.swift，普查入参
# 改指 $LIBRARY（归名口径不变）。
# 沿革二（fix_image_first_entry_flash）：看门
# 狗改前台计时——回前台重布防是第四个合法
# arm 点（watchdogSceneResumed 段），归名集
# 扩为 {定义， init, load, resume} 各恰一；
# 机制本体（两段式 + 前台计时）由 [117]
# LW117 锁，本组只管 arm 点位普查。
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
# R19-14 清缓存跳过只读副本（救援完整性批，
# P2-4）：副本目录名单点常量（Library 静态定义、
# readOnlyCopyDir 引用）+ 清理器 measure/clear 经
# excluding 跳过该目录（防删正打开的副本三件套）。
# 沿革：拆分 B12 后常量定义与引用随 Library
# 迁 MomentLibrary.swift，两腿改指 $LIBRARY
# （清理器两腿在 $RESCUE 不动）。
if has 'static let readOnlyCopyDirName' "$LIBALL" \
   && has 'Self.readOnlyCopyDirName' "$LIBALL" \
   && echo "$CLEANSEG" | grep -q 'readOnlyCopyDirName' \
   && echo "$CLEANSEG" | grep -q 'excluding: roCopyName'; then
  ok "R19-14 清缓存跳过只读副本目录（P2-4 相撞消除）"
else
  bad "R19-14 清缓存仍可能删只读副本"
fi
# R19-15 只读编辑入口守卫（救援完整性批，P2-5
# 用户裁定）：Library.readonlyEntryBlocked（记行
# 模板 + 横幅同源文案）+ 两条 UI 漏斗各一处守卫
# （openMemo="open" / createAndOpen="create"），
# 守卫点恰两处（防漏堵一路或散写多路）。
if has 'func readonlyEntryBlocked(_ kind: String)' "$LIBALL" \
   && has 'READONLY entry-blocked kind=' "$LIBALL"; then
  ok "R19-15a 只读入口守卫定义 + READONLY 记行模板在位"
else
  bad "R19-15a 只读入口守卫定义/记行缺失"
fi
# R19-15a 沿革：拆分 B12 后守卫定义随
# Library 迁 MomentLibrary.swift，两腿改指
# $LIBRARY；R19-15b 消费普查的调用点在
# $SRC（ListView/EditorView 漏斗、段内实测
# 零调用）不动。
# R19-15b 守卫消费点名普查（偿还批四 C-1 改
# 判）：调用点 kind 实参集恰为 {open, create}
# ——旧式两条在位 + 总数恰 2 改集恒等：漏斗新
# 增一路（第三个 kind）或任一路脱守卫皆点名
# 即红。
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
WV=$(awk '/^struct WeatherView/,/^struct LanguageView/' "$SETALL")
# W18-1 二级页与路由接线：WeatherView 在位、Sub
# .weather case、destination 构造、主页行副标题
# 直引固定说明键 settings.weather_sub。
if has 'struct WeatherView' "$SETALL" \
   && has 'case .weather' "$SETALL" \
   && has 'WeatherView()' "$SETALL" \
   && has '"settings.weather_sub"' "$SETALL"; then
  ok "W18-1 WeatherView 二级页 + Sub 路由 + 主页副标题键在位"
else
  bad "W18-1 天气二级页/路由/主页行缺失"
fi
# W18-2 旧形态零残留（只查代码行）：内嵌表单类、
# 自绘行、整组保存钮与 placeholder 混合信号全退役；
# 主页状态合成机器（weatherMeta/weatherSourceWord
# 与 weather_status 模板键引用）随副标题定案同退役。
if ! echo "$CODE" | grep -q 'WeatherKeyUI' \
   && ! echo "$CODE" | grep -q 'weatherKeyRow' \
   && ! echo "$CODE" | grep -q 'weatherUI' \
   && ! echo "$CODE" | grep -q 'weatherMeta' \
   && ! echo "$CODE" | grep -q 'weatherSourceWord' \
   && ! echo "$CODE" | grep -q '"settings.weather_save"' \
   && ! echo "$CODE" | grep -q '"settings.weather_active"' \
   && ! echo "$CODE" | grep -q '"settings.weather_status"'; then
  ok "W18-2 旧表单形态零残留（WeatherKeyUI/保存钮/旧键与状态合成机器）"
else
  bad "W18-2 旧天气表单残留（WeatherKeyUI/weatherKeyRow/旧键/状态合成）"
fi
# W18-3 来源派生单一真源 + bundle 进程级缓存：
# keySource/customKey/bundleKeys 三件齐，key() 走派生。
# （拆分第一步改指：WeatherService 已迁 MomentWeather
# .swift，本组取段来源随迁为 $WEATHER，锁内容不变。）
if has 'enum KeySource' "$WEATHER" \
   && has 'static func keySource' "$WEATHER" \
   && has 'static func customKey' "$WEATHER" \
   && has 'private static let bundleKeys' "$WEATHER"; then
  ok "W18-3 keySource 派生 + bundleKeys 单次缓存 在位"
else
  bad "W18-3 keySource/缓存缺失（状态判据可能分叉或重复读盘）"
fi
# W18-4 逐字段即时提交面（WeatherView 段内）：进入
# 打点、来源口径 saved 打点、粘贴/清除/显隐/聚焦提交。
# （显隐腿沿革：图标批后显隐符号改引单源 Icons
# .eyeSlash，值腿改钉 $ICONS 定义行，锁值不变。）
if echo "$WV" | grep -q 'SET weather enter' \
   && echo "$WV" | grep -q 'SET weather key saved' \
   && echo "$WV" | grep -q 'UIPasteboard.general' \
   && echo "$WV" | grep -q 'func clear' \
   && echo "$WV" | grep -q 'Icons.eyeSlash' && has 'static let eyeSlash = "eye.slash"' "$ICONS" \
   && echo "$WV" | grep -q 'FocusState'; then
  ok "W18-4 即时提交/粘贴/清除/显隐/进入打点 在位"
else
  bad "W18-4 WeatherView 交互面缺件（提交/粘贴/清除/显隐）"
fi
# W18-5 关于组头组距重推：前置卡为导航行卡时
# 关于组头 topPad 应为 32（.backup-card 口径；
# 前置卡沿革：天气卡 → fix_settings_reorg 后
# 手势卡，同型同值）。
SV2=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETALL")
if echo "$SV2" | grep -A1 '"settings.about"' | grep -q 'topPad: 32'; then
  ok "W18-5 关于组头 topPad 32（天气导航卡口径）"
else
  bad "W18-5 关于组头 topPad 未按导航卡重推"
fi
# W18-6 退役键五包零键 + 新键在位（键集合一致由
# [9] 守恒，这里只查天气批的增删落点）。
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
    for k in ("settings.weather_sub",
              "settings.weather_builtin",
              "settings.weather_custom",
              "settings.weather_paste",
              "settings.weather_clear",
              "settings.weather_show",
              "settings.weather_hide"):
        if k not in pack: sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "W18-6 退役键五包零键、新键在位"
else
  bad "W18-6 天气键增删未落齐（退役键残留或新键缺失）"
fi
# W18-7 副标题文案锚：五包 weather_sub 值在位、
# zh-CN 即定案文案、全包无模板占位符（固定说明
# 而非状态模板，防旧模板回潮）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        pack = json.load(f)
    v = pack.get("settings.weather_sub", "")
    if not v or "{" in v or "}" in v: sys.exit(1)
    if c == "zh-CN" and v != "天气数据源令牌配置":
        sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "W18-7 副标题五语文案锚（zh-CN 定案值 + 无占位符）"
else
  bad "W18-7 副标题文案漂移（值非定案或残留模板占位）"
fi
# W18-8 设置族宽屏收窄容器单源（E-1，用户裁
# 定）：settingsContentFrame 定义恰一处；主文
# 件内计数 8 = 定义 1 + 七面调用，桥设置文件
# 调用 1；全仓 .padding(.top, 126) 共 2 = 容
# 器定义 1 + 图片页 L-4 呈现顶让 1。沿革：
# 0.9.63 AUD-C-02（用户 2026-11-28 裁定）诊
# 断页入收敛面——计数 6→7、top 126 由 4→3
# （原 Diag 页 2 = 诊断页手抄 1 + 视窗页 1，
# 诊断页手抄已改调容器；「Diag 不在本批收敛
# 面」旧口径作废）。同日续批（用户实报，定案
# fix_diaglog_header_spacing.md）日志视窗页
# 终端卡整框接入——计数 7→8、top 126 由
# 3→2（视窗页手抄顶距入单点，底距安全区项
# 独立保留，[56] DG56-3 改判锁）。同日顶距
# 改判（用户 2026-11-28 裁定，定案 fix_
# frame_top_inset_81.md）：单点定义顶 126→
# 81——以用户设置页上滑 ≈45pt 截图位置为标
# 准（126 − 45 = 81，截图三处偏移量测复核）；
# 主文件 top 126 计数 2→1（余 1 = 图片页
# L-4 自持顶让，自分叉登记同报告）、top 81
# 恰 1（定义本体，新顶距值钉死）。沿革：
# 拆分 B3 后图片页段迁 MomentImagePage
# .swift，top 126 余 1 腿改指 $IPAGE 计数
# （全仓合计恒 1 由 PF61-2 glob 普查同锁）。
# 沿革：拆分 B4 后诊断/视窗两面随 DiagView/
# DiagLogPage 迁 MomentDiagView.swift，调用
# 计数改判 $SRC+$DIAGVIEW 合计恒 8（照
# SA78-2 合计式，不增棘轮存量）。
# 沿革：拆分 B7 后内容框定义随令牌族迁
# MomentTokens.swift——定义腿与顶 81 腿
# 改指 $TOKENS、调用计数改判三文件合计
# 恒 8（定义 1 随迁、调用面不变）。
# 沿革：拆分 B11 后设置族五面调用随段迁
# MomentSettings.swift，调用计数改判
# $SETVIEWS+$DIAGVIEW+$TOKENS 合计恒 8
# （段内 5 + 诊断面 2 + 令牌面 1，总量不变）。
if [ "$(grep -c 'func settingsContentFrame' "$TOKENS")" = 1 ] \
   && [ "$(( $(grep -c 'settingsContentFrame()' "$SETALL") + $(grep -c 'settingsContentFrame()' "$DIAGVIEW") + $(grep -c 'settingsContentFrame()' "$TOKENS") ))" = 8 ] \
   && [ "$(grep -c 'settingsContentFrame()' "$BSET")" = 1 ] \
   && [ "$(grep -c 'padding(.top, 126)' "$IPAGE")" = 1 ] \
   && [ "$(grep -c 'padding(.top, 81)' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'padding(.top, 126)' "$BSET")" = 0 ]; then
  ok "W18-8 设置族收敛 SettingsContainer（720 居中单源，诊断/视窗页已入面）"
else
  bad "W18-8 设置页容器收敛不齐（手抄 padding 回潮或页缺）"
fi
# W18-9 天气 key 变更失效收敛（W-T1，设计
# impl_weather_tail §3.5 编号 W18-8..10，因
# W18-8 已被宽屏批占用整体顺延一位）：编辑器
# commit/clear 两处均调 invalidateAfterKey-
# Change（WeatherView 段内计数 = 2），且段内
# weatherCacheV1 字面零残留（缓存删除权收归
# WeatherService，防编辑器侧再直删分叉）。
if [ "$(echo "$WV" | grep -c 'invalidateAfterKeyChange()')" = 2 ] \
   && [ "$(echo "$WV" | grep -c 'weatherCacheV1')" = 0 ]; then
  ok "W18-9 key 变更经服务失效单点（编辑器两处调用 + 段内缓存键零残留）"
else
  bad "W18-9 编辑器仍直删缓存或失效调用缺失"
fi
# W18-10 失效单点本体四件（设计 W18-9 顺延）：
# 世代自增 / 清呈现 now=nil / 删缓存 / 主动
# 重拉 refreshIfNeeded + Diag 失效行在位。
# （拆分第一步改指：取段来源随 WeatherService
# 迁出改为 $WEATHER，锁内容不变。）
INV=$(awk '/func invalidateAfterKeyChange/,/^    }/' "$WEATHER")
if echo "$INV" | grep -q 'keyGeneration += 1' \
   && echo "$INV" | grep -q 'now = nil' \
   && echo "$INV" | grep -q 'weatherCacheV1' \
   && echo "$INV" | grep -q 'refreshIfNeeded()' \
   && echo "$INV" | grep -q 'WEATHER invalidate src=keychange'; then
  ok "W18-10 invalidateAfterKeyChange 四件 + Diag 行在位"
else
  bad "W18-10 失效单点缺件（世代/清呈现/删缓存/重拉/打点）"
fi
# W18-11 世代守卫落点（设计 W18-10 顺延）：
# fetch 入口捕获世代恰一处；gen 校验恰 4 =
# fetch 置 now 两点 + 双源落盘 writeCache 两
# 点（均主线程串行校验）；在飞期间刷新请求
# 的接续（refreshPending 置位 + 收口后续跑）
# 在位，防失效刷新被 inFlight 守卫吞掉。
if [ "$(grep -c 'let gen = keyGeneration' "$WEATHER")" = 1 ] \
   && [ "$(grep -c 'gen == self.keyGeneration' "$WEATHER")" = 4 ] \
   && has 'refreshPending = true' "$WEATHER" \
   && has 'self.refreshPending = false' "$WEATHER"; then
  ok "W18-11 世代守卫四落点 + 在飞刷新接续 在位"
else
  bad "W18-11 世代守卫落点漂移（旧 key 结果可回写/接续缺失）"
fi

echo "[20] 修复批 J2（浮层 31 + MD 9，定案 plan_batch_j2_specs.md / impl_batch_j2.md）"
# J20-1 共享 menuItem 度量（F03/F04/F05/F16）：高亮
# 圆角 17、图标 20、标题 tracking -0.1、图标色参数。
# 沿革：拆分 B13 后 menuItem 随 EditorHeader-
# View 迁 MomentEditorView.swift，三腿改指
# $EVIEW（锁内容不变）。
if has 'RowPressStyle(radius: 17)' "$EVIEWALL" \
   && has 'iconColor: Color? = nil' "$EVIEWALL" \
   && has 'iconColor: T.purple' "$EVIEWALL"; then
  ok "J20-1 menuItem 共享度量（radius 17/图标色参/背景行紫）"
else
  bad "J20-1 menuItem 共享度量缺失"
fi
# J20-2 新令牌四件（F08/F13/F29/M04）。
# （沿革：拆分 B7 后四令牌定义随段 29 迁
# MomentTokens.swift，全腿改指 $TOKENS。）
if has 'static var purple: Color { dyn(0xAF52DE, 0xAF52DE) }' "$TOKENS" \
   && has 'static var dangerLight: Color { dyn(0xFF6B6B, 0xFF6B6B) }' "$TOKENS" \
   && has 'static var cardBg: Color { dyn(0xFFFFFF, 0x1C1C1E) }' "$TOKENS" \
   && hasE 'placeholderStrong: Color' "$TOKENS"; then
  ok "J20-2 新令牌 purple/placeholderStrong/dangerLight/cardBg 在位"
else
  bad "J20-2 新令牌缺失"
fi
# J20-3 标题胶囊字距（F01）：呈现 tracking + 量测
# kern 同步。
# 沿革：拆分 B13 后两腿随 EditorHeaderView
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has '.kern: -0.2' "$EVIEWALL" \
   && [ "$(grep -c 'tracking(-0.2)' "$EVIEWALL")" -ge 2 ]; then
  ok "J20-3 标题胶囊 tracking/kern -0.2 双落点"
else
  bad "J20-3 标题字距缺失（呈现或量测）"
fi
# J20-4 斜杠宽/锚（F17/F18）：公式函数、锚点状态、
# SLASH 打点在位。
# 沿革：拆分 B13 后斜杠公式函数随 EditorView
# 迁 MomentEditorView.swift 改指 $EVIEW；
# slashAnchorX 与 SLASH 打点在 EditorModel
# （$SRC）不动。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func slashPanelWidth' "$EVIEWALL" \
   && has 'func slashPanelLeft' "$EVIEWALL" \
   && has '@Published var slashAnchorX' "$EMODELALL" \
   && has 'SLASH open id=' "$EMODELALL"; then
  ok "J20-4 斜杠宽公式 + 光标锚 + 打点在位"
else
  bad "J20-4 斜杠宽/锚设施缺失"
fi
# J20-5 斜杠行形态（F22/F23/F24）：组头 tracking+
# uppercase、shortcut opacity、最近丸 glassLabel。
# 沿革：拆分 B13 后斜杠行随 EditorView 迁
# MomentEditorView.swift，四腿改指 $EVIEW。
if has 'tracking(0.385)' "$EVIEWALL" \
   && has '.textCase(.uppercase)' "$EVIEWALL" \
   && has '.opacity(0.78)' "$EVIEWALL" \
   && has 'T.glassLabel' "$EVIEWALL"; then
  ok "J20-5 斜杠组头/快捷键丸/最近丸形态在位"
else
  bad "J20-5 斜杠行形态缺失"
fi
# J20-6 MD 行内标记（M01/M03）：wiki 标记、虚线、
# 链接色、删除线底。沿革：拆分 B5 后虚线
# （patternDash）与删除线底（T.fillHoverUI）
# 随 Marks.attributed 迁 MomentMarks.swift，
# 两腿改指 $MARKS（锁内容不变）。
# 首腿沿革：拆分 B8 后 wiki run 键随 MdRender
# 迁 MomentMdViews.swift，改指 $MDVIEWS。
# 链接色腿沿革：拆分 B10 后 T.linkBlueUI 两用点
# 随编辑器文本族迁 MomentEditorText.swift，改指
# $ETEXT（锁内容不变）。
if has '"wiki": true' "$MDVIEWSALL" \
   && has 'patternDash' "$MARKS" \
   && has 'T.linkBlueUI' "$ETEXTALL" \
   && has 'T.fillHoverUI' "$MARKS"; then
  ok "J20-6 MD 链接色/虚线 + 删除线底在位"
else
  bad "J20-6 MD 行内标记缺失"
fi
# J20-7 Callout 图标令牌（M06）：新值在位、旧系统
# 色值在 calloutAccent 段内零残留。
# （取段沿革：拆分 B7 后 calloutAccent 随令牌
# 族迁 MomentTokens.swift，改指 $TOKENS。）
CA=$(awk '/static func calloutAccent/,/^    }/' "$TOKENS")
if echo "$CA" | grep -q '0x8436AA' \
   && echo "$CA" | grep -q '0x75E29A' \
   && ! echo "$CA" | grep -q '0x8250DF'; then
  ok "J20-7 calloutAccent 五变体 Web 令牌值"
else
  bad "J20-7 calloutAccent 仍非令牌值"
fi
# J20-8 标题前距补满（M07）：25/18.75/15/11.25。
# 沿革：拆分 B8 后 headingExtraTop 随 Md 族
# 迁 MomentMdViews.swift，两腿改指 $MDVIEWS
# （锁内容不变）。
if has 'level <= 1 ? 25 : level == 2 ? 18.75' "$MDVIEWSALL" \
   && has ': level == 3 ? 15 : level == 4 ? 11.25 : 7' "$MDVIEWSALL"; then
  ok "J20-8 headingExtraTop 补满值在位"
else
  bad "J20-8 标题前距未补满"
fi
# J20-9 表格（M04 + td 字号更正）：横滚容器、
# cardBg 底、td 14、cell maxW 288。
# 取段沿革：拆分 B8 后 Table 分支随 MdBlockView
# 迁 MomentMdViews.swift，取段改指 $MDVIEWS
# （锁内容不变）。
TB=$(awk '/case "Table":/,/case "Footnotes":/' "$MDVIEWSALL")
if echo "$TB" | grep -q 'ScrollView(.horizontal' \
   && echo "$TB" | grep -q 'T.cardBg' \
   && echo "$TB" | grep -q 'size: 14)' \
   && echo "$TB" | grep -q 'maxWidth: 288'; then
  ok "J20-9 表格横滚/外框/td 14/288 上限在位"
else
  bad "J20-9 表格形态缺失"
fi
# J20-10/16/17 脚注双向锚点与代码块横滚（M02 视觉
# + P1 双端对齐 2026-12-07）：三条同族断言合一个
# 精确普查（分段取 + 逐项含取），零弱形态计点
# （PD73 纪律：新增 has/grep -q 需等量腾位；此处
# 走 python 机制检查，与 BG74/PD73 本体同形态）。
#  - 回链：ref_ids 消费、↩ 32 盒改真按钮（旧注释
#    「跳转动作存疑」已兑现）、定义侧几何登记、
#    引用侧承载入锚点表；
#  - 引用：FootRef 段带 _link + mnfn: + ref/def 双
#    键，预览对 mnfn 拦截转锚点滚动（Web
#    <a href="#fn-x"> 语义的 iOS 等价）；
#  - 代码块：Code 段恰一处水平 ScrollView +
#    fixedSize 关折行（Web pre overflow-x:auto /
#    white-space:pre），背景令牌仍在（表格另有
#    其一、不在本段）。
# 沿革：拆分 B8 后两腿随 Md 族迁 MomentMdViews
# .swift，合读面改指 $MDVIEWS。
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
              "scrollToRef", "setDefFrame", "onGeometryChange"]:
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
if "T.codeBg" not in code:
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
# J20-11 徽章面板（F28/F29/F31）：宽 320 固定、
# 标题 dangerLight、条目图标 14；旧 min(320 收缩
# 与 maxHeight 280 写死零残留。
# （取段沿革：拆分 B4 改指 $DIAG。）
EB=$(awk '/^struct ErrBadgeOverlay/,/^final class DiagLog/' "$DIAG")
if echo "$EB" | grep -q 'frame(width: 320)' \
   && echo "$EB" | grep -q 'T.dangerLight' \
   && echo "$EB" | grep -q 'frame(maxHeight: 360)' \
   && ! echo "$EB" | grep -q 'maxHeight: 280'; then
  ok "J20-11 徽章面板宽/限高/标题色在位"
else
  bad "J20-11 徽章面板形态缺失"
fi
# J20-12 列表文起点（M09）：em 公式在位、旧统一
# spacing 8 的非任务支已改判。
# 改判（impl_dt_layout_resilience）：标记框宽由定
# 值 18 改同源量 markerW = 1.125em（baseSize 16
# 时 ≡ 18、文起点 em 账不变），字面 '- 18' 随之
# 改 '- markerW'；本条锁的不变量（文起点 = em ×
# baseSize）不变。
# 再改判（fix_dynamic_type_follow，2026-11-27，
# fix_j20_anchor_reconcile 对账）：em 账基字改工
# 厂缩放值 scaledBase = FontFactory.scaledSize
# (baseSize, .body)——DT 报告 §2 定案：旧基字未
# 含类别缩放、与已缩放的正文 dynFont（同 .body
# 缩放表）脱档；DT36-4 已同源改锚（报告 §5），
# 本条第二子句 '* baseSize - markerW' 系其漏网
# 同源锚，现改 '* scaledBase - markerW' 并加锁
# 定义点。新账：markerW = 1.125 × scaledBase、
# 非任务支间距 = em × scaledBase − markerW
# （em 1.2/1.4 > 1.125、max(0,·) 恒不钳）→ 文起
# 点 = em × scaledBase；默认档（Large）UIFont-
# Metrics 恒等回基值、scaledBase ≡ baseSize，
# 文起点与旧账逐值等价（基字 16：markerW 18、
# 间距 ul 1.2 / ol 4.4 不变），任务支 spacing 8
# 不动。本条不变量改锁为：文起点 = em × 与正文
# 同档的缩放基字。
# 沿革：拆分 B8 后列表支随 MdBlockView 迁
# MomentMdViews.swift，三腿改指 $MDVIEWS
# （锁内容不变）。
if has '(ordered ? 1.4 : 1.2)' "$MDVIEWSALL" \
   && has '* scaledBase - markerW' "$MDVIEWSALL" \
   && has 'let scaledBase = FontFactory.scaledSize(' "$MDVIEWSALL"; then
  ok "J20-12 列表文起点 em 公式在位"
else
  bad "J20-12 列表文起点未改"
fi
# J20-13 斜杠面板上翻 maxH 下限 120（审计 L-3，
# 横屏矮高保底）：slashLayer 段下限字面在位、旧
# 48 下限零残留。B-03 改判（fix_audit_batch4_
# editor.md）：定顶锚由整块顶 top 改光标行顶
# anchorTop（未锚定时逐字回退 top、行为等价），
# 下限式随锚改 anchorTop 口径；120 保底与旧
# 48 零残留不变量不变。
SL=$(awk '/var slashLayer/,/private func slashPanelWidth/' "$EMENUS")
if echo "$SL" | grep -qF 'max(anchorTop - 10 - 12, 120)' \
   && echo "$SL" | grep -qF '? editor.slashAnchorTopY : top' \
   && ! echo "$SL" | grep -qF 'max(top - 10 - 12, 48)'; then
  ok "J20-13 斜杠上翻 maxH 下限 120 在位"
else
  bad "J20-13 斜杠 maxH 下限漂移（横屏靠顶锚点会被压至约 78）"
fi
# J20-14 背景色底表矮高列数（审计 L-6）：viewH
# < 500 时 8 列 1 行，常态 4 列。
# 沿革：拆分 B13 后背景色底表随 EditorView
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has 'ui.viewH < 500 ? 8 : 4' "$EVIEWALL"; then
  ok "J20-14 背景色底表矮高 8 列变体在位"
else
  bad "J20-14 背景色底表矮高变体缺失"
fi
# J20-15 MD 宽屏顶层分支（审计 L-8）：topLevel
# 标记定义 + 预览直子单点接线、wideTop 派生在
# 位、表格 minWidth 条件两处（表头/表行）。
# 取段沿革：拆分 B8 后 MdBlockView/MdPreviewView
# 随 Md 族迁 MomentMdViews.swift，取段与
# topLevel 计数腿改指 $MDVIEWS（锁内容不变）。
MB=$(awk '/^struct MdBlockView/,/^struct MdCalloutView/' "$MDVIEWSALL")
if echo "$MB" | grep -qF 'var topLevel = false' \
   && echo "$MB" | grep -qF 'topLevel && Marks.spreadWidth > 0' \
   && [ "$(echo "$MB" | grep -c 'minWidth: wideTop')" = 2 ] \
   && [ "$(grep -c 'topLevel: true' "$MDVIEWSALL")" = 1 ]; then
  ok "J20-15 MD 宽屏顶层分支（标记/派生/表格 minWidth×2）"
else
  bad "J20-15 MD 宽屏分支缺件（pre/引用/表格宽屏口径未落）"
fi

echo "[21] 卡片圆角派生机制（0.9.52 根治，定案 fix_card_radius.md）"
# R21-1 派生机制本体：Radius 令牌表（与 Web
# tokens.css --radius-* 同源）+ concentric/lift
# 派生函数在位。
# 沿革：拆分 B7 后令牌表本体随段 29 迁
# MomentTokens.swift，全腿改指 $TOKENS
# （锁内容不变）。
if has 'enum Radius' "$TOKENS" \
   && has 'static let cardS: CGFloat = 22' "$TOKENS" \
   && has 'static let cardL: CGFloat = 32' "$TOKENS" \
   && has 'static let grid: CGFloat = 26' "$TOKENS" \
   && has 'static let pill: CGFloat = 999' "$TOKENS" \
   && has 'static func concentric(outer: CGFloat,' "$TOKENS" \
   && has 'max(outer - inset, 0)' "$TOKENS" \
   && has 'static func lift(face: CGFloat)' "$TOKENS"; then
  ok "R21-1 Radius 令牌表 + concentric/lift 派生在位"
else
  bad "R21-1 Radius 派生机制缺失"
fi
# R21-2 拾起框走派生：LiftFrame 半径 = Radius.lift
# （面 + liftInset 同心外扩），旧写死 +4/-4 零残留。
# 沿革：拆分 B7 后 LiftFrame 本体随令牌族迁
# MomentTokens.swift，正腿改指 $TOKENS、
# 零残留腿扩为两文件单 grep（锁内容不变、
# 不增 [73] 棘轮存量）。
if has 'Radius.lift(face: faceRadius)' "$TOKENS" \
   && has '.padding(-Radius.liftInset)' "$TOKENS" \
   && ! grep -q -- 'faceRadius + 4' "$SRC" "$TOKENS"; then
  ok "R21-2 LiftFrame 半径/外扩走 Radius 派生"
else
  bad "R21-2 LiftFrame 仍写死外扩量"
fi
# R21-3 拾起面与真实面同源：liftFaceRadius 段内无
# 写死 return 数值（旧漂移 32/22 零残留）、图文/
# 混排走 cardS、音乐/链接/附件走面型派生（改判：
# 偿还批二 A-2 起状态派生收口 CardFace 单点，
# 本段经 cardLiftRadius 绑面型半径令牌；旧两
# helper 在位锁由 R21-4 改判接替）。
LF=$(awk '/var liftFaceRadius/,/var rowDragOffset/' "$EVIEWALL")
if echo "$LF" | grep -q 'Radius.cardS' \
   && echo "$LF" | grep -q 'cardLiftRadius' \
   && echo "$LF" | grep -q 'cardFace.radiusToken' \
   && ! echo "$LF" | grep -qE 'return (10|12|22|32|999)\b'; then
  ok "R21-3 liftFaceRadius 全走 Radius/面型派生、无写死值"
else
  bad "R21-3 liftFaceRadius 仍有写死半径或派生缺失"
fi
# R21-4 状态派生单点（改判，偿还批二 A-2）：旧
# 两拾起面复制判别 helper 整删零残留；判别本
# 体收口 MomentBlockKind 的 CardFace.derive，
# 呈现与拾起共消费 block.cardFace（行为逐格
# 由 [72] PD72-4 表驱动锁）。
# 沿革：拆分 B13 后共消费点随 BlockRow 迁
# MomentEditorView.swift 改指 $EVIEW；旧判
# 别零残留两腿改判两文件合计恒 0（同行算术
# 和式、锁内容不变）。
if [ "$(( $(grep -c 'musicLiftFace' "$SRC") + $(grep -c 'musicLiftFace' "$EVIEWALL") ))" = 0 ] \
   && [ "$(( $(grep -c 'attachmentLiftFace' "$SRC") + $(grep -c 'attachmentLiftFace' "$EVIEWALL") ))" = 0 ] \
   && has 'static func derive' "$KIND" \
   && has 'block.cardFace' "$EVIEWALL"; then
  ok "R21-4 面型派生单点（旧复制判别零残留 + derive 在位 + 共消费）"
else
  bad "R21-4 面型派生单点缺失或旧判别残留"
fi
# R21-5 卡面单源：图文/混排两面走 cardS、链接/音
# 乐四面走 cardL、链接丸走 pill；全文件 contentCard
# 写死半径（22/32/999）零残留。
# IT 段尾锚沿革（拆分 B7）：令牌与玻璃族迁出后
# ImgTextBlockView 后即首页派生段，尾锚由
# GlassCard 改 extension MemoItem（段内容不变：
# 本组与 [23] 的段内计数模式在迁出段内恒零、
# 普查在案；[23] 的 IT 定义同锚同步）。
# 沿革（拆分 B9）：ImgTextBlockView 随块视图
# 余族迁 MomentBlockViews.swift 且居文件尾，
# IT 改自 $BVIEWS 抽至文件尾（段内容不变；
# [23] 的 IT 同步同式）。
IT=$(sed -n '/^struct ImgTextBlockView/,$p' "$BVIEWSALL")
# 段尾锚沿革（拆分 B3）：视频族迁出后
# CardBlockView 后即 ShareState，本组与
# K22/S23-4/PD72-5/GA77-4 的 CardBlockView
# 取段尾锚同步改 ShareState（段内容不变）。
# 沿革（拆分 B9）：CardBlockView 与 ShareState
# 同随块视图余族迁 MomentBlockViews.swift，
# CB 改指 $BVIEWS（两锚同文件、段内容不变）；
# 本组写死半径零残留腿同扩 $BVIEWS（锁内容
# 不变）。
CB=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
if [ "$(echo "$IT" | grep -c 'contentCard(radius: Radius.cardS)')" -ge 2 ] \
   && [ "$(echo "$CB" | grep -c 'contentCard(radius: Radius.cardL)')" -ge 4 ] \
   && echo "$CB" | grep -q 'contentCard(radius: Radius.pill)' \
   && ! grep -qE 'contentCard\(radius: (22|32|999)\)' "$SRC" "$BVIEWSALL"; then
  ok "R21-5 图文/链接/音乐卡面全走 Radius 令牌"
else
  bad "R21-5 卡面仍有写死半径"
fi
# R21-6 图片裁切与所在面同源：gallery/图片/视频/
# 附件图/MD 图裁切半径全走令牌，各段写死 22/32/10
# 零残留。
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWSALL")
# IB 尾锚沿革：拆分 B13 后 EditorHeaderView
# 随编辑器视图族迁 $EVIEW，IB（ImageBlock-
# View 段，留 $SRC）尾锚改判其后继声明
# extension MemoItem；IB 内三腿命中皆在
# ImageBlockView 本体（行 465–494 口径），
# 锁内容不变。
# B14 补注：其后 EditorModel 段随拆分 B14
# 迁 $EMODEL，IB 区间不再跨编辑器模型层，
# 三腿命中仍皆在 ImageBlockView 本体、锁
# 内容与期望不变（本定义与 S23-7 定义同）。
# B16 补注：ImageBlockView 随段 8 迁
# $IMGV，IB 改自 $IMGV 取段、尾锚改判其
# 后继 pickerFileName（段本体口径不变）。
IB=$(awk '/^struct ImageBlockView/,/^func pickerFileName/' "$IMGVALL")
# VB 取段沿革：拆分 B3 后 VideoBlockView
# 迁 MomentVideoViews.swift，改指 $VIDEO
# （段居新文件尾、尾锚无对、抽至文件尾）。
VB=$(awk '/^struct VideoBlockView/,/^struct AttachmentRow/' "$VIDEO")
if echo "$GB" | grep -q 'LiftFrame(faceRadius: Radius.cardS)' \
   && ! echo "$GB" | grep -q 'cornerRadius: 22' \
   && echo "$IB" | grep -q 'LiftFrame(faceRadius: Radius.cardS)' \
   && ! echo "$VB" | grep -q 'cornerRadius: 22' \
   && has 'cornerRadius: Radius.cardL))' "$BVIEWSALL" \
   && has 'cornerRadius: Radius.mdImage' "$MDVIEWSALL"; then
  ok "R21-6 图裁切半径与面同源（gallery/图片/视频/附件/MD）"
else
  bad "R21-6 图裁切仍有独立写死半径"
fi
# R21-6 取段沿革：拆分 B8 后 MdImageView 随
# Md 族迁 MomentMdViews.swift，mdImage 半径
# 腿改指 $MDVIEWS（锁内容不变）。
# 沿革（拆分 B9）：GB 随 GalleryBlockView 迁
# $BVIEWS、附件图 cardL 半径腿（Attachment-
# BlockView 内）改指 $BVIEWS（锁内容不变）。
# R21-7 修饰器默认值单源：三修饰器 struct 默认与
# View 扩展默认全走 Radius（无 = 22/32 写死默认）。
# 沿革：拆分 B7 后三修饰器与 View 扩展本体随
# 令牌族迁 MomentTokens.swift，正腿改指
# $TOKENS、写死默认零残留腿同扩两文件
# （锁内容不变）。
if [ "$(grep -c 'radius: CGFloat = Radius.cardL' "$TOKENS")" -ge 3 ] \
   && has 'func overlayCard(radius: CGFloat = Radius.cardS)' "$TOKENS" \
   && ! grep -qE 'radius: CGFloat = (22|32)\)' "$SRC" "$TOKENS" \
   && ! grep -qE 'radius: CGFloat = (22|32)$' "$SRC" "$TOKENS"; then
  ok "R21-7 修饰器默认值全走 Radius 单源"
else
  bad "R21-7 修饰器默认值仍有写死"
fi
# R21-8 首页方卡单源：26 写死零残留、Radius.grid
# 覆盖主卡/幽灵层/图卡裁切。
if ! grep -qE '(corner)?[Rr]adius: 26\)' "$SRC" "$HOMEALL" \
   && [ "$(grep -c 'Radius.grid' "$HOMEALL")" -ge 6 ]; then
  ok "R21-8 首页方卡半径全走 Radius.grid"
else
  bad "R21-8 首页方卡仍有写死 26"
fi
# R21-9 行面与编辑描边单源：BlockRow 背景/描边
# quote/block 三元走令牌、卡编辑描边走 cardS/cardL；
# 附件文件行半径走 Radius.attachmentFile 条件派生
# （宽屏 cardS=22 / 常态 cardL=32，Web editor.css
# :726 级联实证；S1「恒 32」裁断已被实证推翻，见
# fix_attachment_radius_wide.md）：派生本体唯一
# （wide ? cardS : cardL 全文件仅一处）、行面与拾
# 起面同派生同源、附件图片面恒 cardL 不经派生。
# （改判注，偿还批二 A-2：拾起面单图判据已收口
# CardFace 面型，本组该条改锁 cardFace.radius
# Token 经段内绑至 attachmentFile 派生。）
# （定义腿沿革：拆分 B7 后 attachmentFile 派生
# 本体随 Radius 迁 MomentTokens.swift，定义
# 腿与派生本体唯一计数改指 $TOKENS。）
# （取段沿革：拆分 B9 后 AttachmentRow 随块
# 视图余族迁 MomentBlockViews.swift，AR 改指
# $BVIEWS，两锚同文件、段内容不变。）
# （行面三元腿沿革：拆分 B13 后 BlockRow 随
# 编辑器视图族迁 MomentEditorView.swift，
# quote/block 与 cardS/cardL 两 has 腿改指
# $EVIEW、contentCard 写死负腿同扩两文件，
# 锁内容不变。）
AR=$(awk '/^struct AttachmentRow/,/^struct AttachmentBlockView/' "$BVIEWSALL")
if has '? Radius.quote : Radius.block' "$EVIEWALL" \
   && has '? Radius.cardS : Radius.cardL' "$EVIEWALL" \
   && has 'static func attachmentFile(wide: Bool)' "$TOKENS" \
   && [ "$(grep -c 'wide ? cardS : cardL' "$TOKENS")" -eq 1 ] \
   && echo "$AR" | grep -q 'contentCard(radius: Radius.attachmentFile(wide: wide))' \
   && ! echo "$AR" | grep -q 'contentCard(radius: Radius.cardL)' \
   && echo "$LF" | grep -q 'Radius.attachmentFile(' \
   && echo "$LF" | grep -q 'wide: editor.columnsActive' \
   && echo "$LF" | grep -q 'cardFace.radiusToken' \
   && ! grep -q 'contentCard(radius: wide' "$SRC" "$EVIEWALL"; then
  ok "R21-9 行面/描边/附件行半径走 Radius 条件派生（宽屏 22/常态 32、两面同源）"
else
  bad "R21-9 行面半径仍有写死或附件派生缺失"
fi

echo "[22] 修复批 K（音乐卡与图片线 F1–F11，定案 impl_batch_k.md）"
CBK=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
# K22-1 F1 销账（J1 已修、本批复核）：附件判图单
# 一口径 attIsImage（清单 MIME 优先 + 扩展集含
# svg/avif），旧本地扩展名表 imageExts 零残留。
if has 'static func attIsImage(name: String,' "$HOMEALL" \
   && has '"bmp", "svg", "avif", "heic", "heif"' "$HOMEALL" \
   && has 'MemoItem.attIsImage(' "$HOMEALL" \
   && ! grep -q 'imageExts' "$SRC"; then
  ok "K22-1 F1 附件判图 attIsImage 单一口径（MIME 优先/svg/avif）"
else
  bad "K22-1 F1 附件判图口径回潮"
fi
# K22-2 F3 裁定保留：缩放上限 ×4 + 保底 1.0 原式
# 在位（保底使超大图 1:1 像素级查看恒可达）。
# 取段沿革：拆分 B16 后该式随 Zoomable-
# ImageView 迁 $IMGV，本腿改指（锁内容不变）。
if grep -qF 'sv.maximumZoomScale = max(base * 4, 1)' "$IMGVALL"; then
  ok "K22-2 F3 缩放上限 max(base*4, 1) 裁定式在位"
else
  bad "K22-2 F3 缩放上限式漂移"
fi
# K22-3 F2：IMGPAGE nat= 记自然像素（size×scale），
# 旧点数式零残留。沿革：拆分 B3 后本段迁
# MomentImagePage.swift——像素式改指
# $IPAGE，旧式零残留扩至两文件同查。
if grep -qF 'nat=\(Int(img.size.width * img.scale))' "$IPAGE" \
   && ! grep -qF 'nat=\(Int(img.size.width))x' "$SRC" "$IPAGE"; then
  ok "K22-3 F2 IMGPAGE nat= 像素口径（size×scale）"
else
  bad "K22-3 F2 IMGPAGE nat= 仍记点数"
fi
# K22-4 F4：附件分享单一实现——缺失记 ATT
# missing 不弹面、结局经 completionWithItems-
# Handler 记 ATT 行；旧两处 try? 吞错实现零残留。
# （取段沿革：拆分 B9 后 shareAttachmentFile
# 与 ShareState 随块视图余族迁 MomentBlock-
# Views.swift——实现/ATT 行/shareCompletion
# 三腿改指 $BVIEWS、旧实现零残留腿同扩
# $BVIEWS；completionWithItemsHandler 本体在
# ShareSheet（留 $SRC）不动。锁内容不变。）
if has 'func shareAttachmentFile(library: Library,' "$BVIEWSALL" \
   && grep -qF 'ATT open \(fid) -> missing' "$BVIEWSALL" \
   && has 'completionWithItemsHandler' "$SRC" \
   && has 'var shareCompletion' "$BVIEWSALL" \
   && ! grep -q 'private func share(fid:' "$SRC" "$BVIEWSALL" \
   && ! grep -q 'private func shareAttachment(fid:' "$SRC" "$BVIEWSALL"; then
  ok "K22-4 F4 附件分享单一实现 + ATT 结局打点"
else
  bad "K22-4 F4 附件分享仍有旧实现或打点缺失"
fi
# K22-5 F7：musicCard input 分支 + 空态胶囊在位，
# CardBlockView 内 EmptyView 兜底零残留；两胶囊
# 半径走 Radius.pill。（改判，偿还批二 A-2：
# 分支判别收口 CardFace.derive，本组改锁面型
# switch 的 input/empty 两支 + 子视图在位 +
# derive 内 input 判据；段内 EmptyView 现为附
# 件专属面型的不可达兜底、非整块隐形路径，
# 「无呈现」风险由面型派生与 PD72-4 锁。）
# （沿革：拆分 B9 后 CBK 随 CardBlockView 迁
# $BVIEWS、music_paste_hint 消费腿（Music-
# PillView/CardBlockView 内）改指 $BVIEWS，
# 锁内容不变。）
if echo "$CBK" | grep -q 'case .inputPill' \
   && echo "$CBK" | grep -q 'case .emptyPill' \
   && echo "$CBK" | grep -q 'inputPill' \
   && echo "$CBK" | grep -q 'emptyPill' \
   && has 'i.status == "input"' "$KIND" \
   && has 'media.music_paste_hint' "$BVIEWSALL" \
   && has 'media.music_click_hint' "$BVIEWSALL"; then
  ok "K22-5 F7 音乐 input/空态胶囊呈现（面型派生驱动、不再整块隐形）"
else
  bad "K22-5 F7 音乐 input/空态仍无呈现"
fi
# K22-6 F8：error 卡 URL 可点开（openCard 闸）+
# 重试钮接语言键，硬编码「重试」零残留。
# （沿革：拆分 B9 后 K22-5 的 click_hint 腿、
# 本组 retry 腿、K22-7 的 preview_unavailable
# 腿随 CardBlockView/MusicPillView 迁
# MomentBlockViews.swift 改指 $BVIEWS；
# K22-7 旧字面量零残留腿同扩 $BVIEWS。锁
# 内容不变。）
if [ "$(echo "$CBK" | grep -c 'onTapGesture { openCard() }')" -ge 4 ] \
   && has 'media.retry' "$BVIEWSALL" \
   && ! echo "$CBK" | grep -q 'Text("重试")'; then
  ok "K22-6 F8 error 卡 URL 可点 + 重试钮语言键"
else
  bad "K22-6 F8 error 卡 URL 仍不可点或重试硬编码"
fi
# K22-7 F9：兜底胶囊 URL 常显 + error 注记走语
# 言键，旧「预览不可用」替换式字面量零残留。
if has 'media.preview_unavailable' "$BVIEWSALL" \
   && ! grep -q '"预览不可用"' "$SRC" "$BVIEWSALL"; then
  ok "K22-7 F9 兜底胶囊 URL 常显 + 注记语言键"
else
  bad "K22-7 F9 兜底胶囊仍以注记替换 URL"
fi
# K22-8 F10：哔哩哔哩副标题抑制全式（来源 ||
# video 且 URL 含 bilibili/b23.tv）。
if echo "$CBK" | grep -q 'private var isBilibili' \
   && echo "$CBK" | grep -q 'if !isMusic, isBilibili' \
   && echo "$CBK" | grep -q 'cardURL.contains("bilibili")' \
   && echo "$CBK" | grep -q 'cardURL.contains("b23.tv")'; then
  ok "K22-8 F10 B 站副标题抑制 URL 分支在位"
else
  bad "K22-8 F10 B 站副标题抑制仍缺 URL 分支"
fi
# K22-9 F5：ErrBadge 条目带 detail、时间改
# 完整 locale 串（类段内旧 HH:mm:ss 格式串零残
# 留）、detail 行数上限与面板堆栈块在位。
# （取段沿革：拆分 B4 两段改指 $DIAG。）
# （改判，audit_diag_web_remnants_20261204：
# 原 loc 判据退场——Web loc 字段在原生恒空、
# 面板条件永假，属 Web 形态死字段，已删除；
# loc 零残留改由 [235] DG235-4 负对照守。）
EBK=$(awk '/^final class ErrBadge/,/^struct ErrBadgeOverlay/' "$DIAG")
EBO=$(awk '/^struct ErrBadgeOverlay/,/^final class DiagLog/' "$DIAG")
if echo "$EBK" | grep -q 'var detail: String' \
   && echo "$EBK" | grep -q 'f.dateStyle = .medium' \
   && ! echo "$EBK" | grep -q 'dateFormat = "HH:mm:ss"' \
   && echo "$EBK" | grep -q 'kind == "WARN" ? 4 : 8' \
   && echo "$EBO" | grep -q 'e.detail.isEmpty' \
   && echo "$EBO" | grep -q 'e.message.prefix(120)'; then
  ok "K22-9 F5 徽章条目 detail + 完整时间 + 堆栈块"
else
  bad "K22-9 F5 徽章条目信息量未补齐"
fi
# K22-10 F6 销账（I3 已修、本批复核）：面板标题
# 与清除钮走 errbadge 语言键。
if echo "$EBO" | grep -q 'errbadge.title_error' \
   && echo "$EBO" | grep -q 'errbadge.clear'; then
  ok "K22-10 F6 徽章面板文案语言键（销账复核）"
else
  bad "K22-10 F6 徽章面板文案回潮硬编码"
fi
# K22-11 F11：IP 兜底城名过英转中表——cityToCn
# 在位、fetch 生产点单点应用、表 60 条（抽核首
# 尾与港台条目）。
# （拆分第一步改指：取段来源随 WeatherService
# 迁出改为 $WEATHER，锁内容不变。）
# （G-5 改指，feat_weather_i18n：生产点由无条
# 件转表改中文门后转表——中文语言下 F11 机制
# 不变，非中文保留 ipapi 原名是定案口径；门本
# 身另由 WI140-4 锁。）
if has 'static func cityToCn(_ name: String)' "$WEATHER" \
   && has '? Self.cityToCn(raw) : raw' "$WEATHER" \
   && has 'case "Beijing": return "北京"' "$WEATHER" \
   && has 'case "Hong Kong": return "香港"' "$WEATHER" \
   && has 'case "Tainan": return "台南"' "$WEATHER" \
   && [ "$(grep -c 'case ".*": return "' "$WEATHER")" -ge 60 ]; then
  ok "K22-11 F11 IP 城名英转中表 + 生产点单点应用"
else
  bad "K22-11 F11 IP 城名未转中文"
fi
# K22-12 图片页可用区公式对齐 Web（审计 L-4）：
# availH = 全高 − 126 − 40 − safeBottom，呈现
# 顶/底让位同值（判定与呈现同源）；旧 −66 与顶
# 让 66 零残留于本页段。沿革：拆分 B3 后
# 取段改指 $IPAGE（段居新文件尾、尾锚无
# 对、抽至文件尾即全段，锁内容不变）。
IPG=$(awk '/struct ImagePageView/,/^struct ItemImageView/' "$IPAGE")
if echo "$IPG" | grep -qF 'geo.size.height - 126' \
   && echo "$IPG" | grep -qF '.padding(.top, 126)' \
   && echo "$IPG" | grep -qF '40 + geo.safeAreaInsets.bottom' \
   && ! echo "$IPG" | grep -qF 'height - 66' \
   && ! echo "$IPG" | grep -qF '.padding(.top, 66)'; then
  ok "K22-12 图片页可用区公式（顶 126 / 底 40+safe）对齐 Web"
else
  bad "K22-12 图片页可用区公式漂移"
fi
# K22-13 图片页旋转复位（审计 L-5）：视口尺寸
# 变化时倍率钳回 base + 偏移归零（lastViewport
# 记账、resized 分支、contentOffset 复位三件）。
# 取段沿革：拆分 B16 后三件随 Zoomable-
# ImageView 迁 $IMGV，本组改指（锁内容不变）。
if has 'var lastViewport: CGSize' "$IMGVALL" \
   && has 'let resized = lastViewport != viewport' "$IMGVALL" \
   && has 'sv.contentOffset = CGPoint(' "$IMGVALL"; then
  ok "K22-13 图片页视口变化复位（倍率/偏移）在位"
else
  bad "K22-13 图片页旋转复位缺件"
fi

echo "[23] 留白根治 + 复合卡内角规矩 + 浮层内容定高（0.9.54，定案 fix_lift_spacing.md）"
BR=$(awk '/private var rowMain/,/var liftFaceRadius/' "$EVIEWALL")
# S23-1 行盒间距机制：HStack spacing 恒 0（尾随
# 幻影间距退役）、旧三元 spacing 零残留；语义间
# 隙就地（todo 文侧 leading 10）。
# 取段沿革：拆分 B13 后 BlockRow 随编辑器
# 视图族迁 MomentEditorView.swift，BR/LF
# 取段改指 $EVIEW（[21] R21-3/R21-9 的 LF
# 同步同式；锁内容不变）。
if echo "$BR" | grep -q 'spacing: 0) {' \
   && ! grep -q 'spacing: block.type == "todo" ? 10 : 8' "$SRC" \
   && echo "$BR" | grep -q 'block.type == "todo" ? 10 : 0'; then
  ok "S23-1 BlockRow 间距恒 0、间隙就地（内容槽 = 行盒全宽）"
else
  bad "S23-1 行盒幻影间距回潮或间隙未就地"
fi
# S23-2 面与行盒同源：行内横向 padding 恒零
# （图/gallery 的 36 对称内缩已于 2026-11-28
# 卡内几何改判退役——面 = 行盒全宽、与余卡同
# 源；改判前本锁为「只剩内缩两处」）；行级
# liftFaceRadius 的 image 分支恒 nil（面在子
# 视图、框随面）。
LF=$(awk '/var liftFaceRadius/,/var rowDragOffset/' "$EVIEWALL")
if [ "$(echo "$BR" | grep -c 'padding(.horizontal,')" = 0 ] \
   && [ "$(echo "$LF" | grep -c 'return nil')" -ge 2 ]; then
  ok "S23-2 卡面 = 行盒同源（行内横向内缩零残留）、图片面框子视图内派生"
else
  bad "S23-2 行内横向内缩回潮或图片行级出框回潮"
fi
# S23-3 引用文内缩单源：行 leading 17（条 3 +
# padding 14）、条挂面缘 overlay（段内 quoteBar
# 只剩 overlay 一处、行内占位条零残留）。
if echo "$BR" | grep -q 'block.type == "quote" ? 17' \
   && echo "$BR" | grep -q '.overlay(alignment: .leading)' \
   && [ "$(echo "$BR" | grep -c 'T.quoteBar')" = 1 ]; then
  ok "S23-3 引用条面缘化、文内缩 17/14 与 MD 同口径"
else
  bad "S23-3 引用行内条回潮或文内缩漂移"
fi
# S23-4 内角规矩机制：CornerRect 按位取角形状
# 在位；图文卡子面、链接/音乐封面 + 骨架、
# gallery 瓦按位、首页图卡图区全走按位取角。
# 沿革：2026-11-28 fix_native_gallery_batch——
# gallery 图瓦角位改走 displayCount（含编辑态
# 添加瓦的计数派生，逐项角位锁见 [77] GA77-4）；
# 同日 fix_gallery_skeleton_spawn——添加瓦退
# 役、角位计数回恒 items.count（逐项锁 GA77-1）。
# 沿革二：2026-11-28 fix_imgtextcard_fill_
# corners——图文卡（上下布局）三态子面收口图
# 区容器单点，段内 CornerRect 总数 6→4（卡图
# 区 3→1、混排 3 不变），下限同步改 4；逐点
# 位与容器结构锁见 GA77-4 改判与 [79] IT79。
# 沿革三：2026-11-28 fix_image_area_tap_
# matrix——图文行（左右布局）四态子面同式
# 收口图半容器单点，段内总数 4→3（行图半
# 3→2、卡图区 1 不变），下限同步改 3；逐
# 点位见 GA77-4 沿革二。
# 沿革四：拆分 B7 后 CornerRect 定义随令牌族
# 迁 MomentTokens.swift，该腿改指 $TOKENS；
# IT 尾锚同步改 extension MemoItem（同 [21]
# R21-5 沿革）。
# 沿革五：拆分 B9 后 IT/CB/GB 三段随块视图
# 余族迁 MomentBlockViews.swift——IT 改自
# $BVIEWS 抽至文件尾、CB/GB 改指 $BVIEWS
# （段内容不变，同 [21] 沿革）。
IT=$(sed -n '/^struct ImgTextBlockView/,$p' "$BVIEWSALL")
CB=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWSALL")
if has 'struct CornerRect: Shape' "$TOKENS" \
   && [ "$(echo "$IT" | grep -c 'CornerRect(')" -ge 3 ] \
   && [ "$(echo "$CB" | grep -c 'CornerRect(')" -ge 2 ] \
   && echo "$GB" | grep -q '.clipShape(tileCorners(ix, items.count))' \
   && echo "$GB" | grep -q 'tileCorners(ix, 2)' \
   && has 'clipShape(CornerRect(tl: Radius.grid,' "$HOMEALL"; then
  ok "S23-4 复合卡子面按位取角全点位（外圆内直）"
else
  bad "S23-4 子面按位取角缺失或回退全角裁切"
fi
# S23-5 gallery 间距单一令牌：gridGap 恒派生
# MediaGeom.gap（2026-11-28 卡内几何改判：两
# 态同缝 4、两端同规，旧内容 4 / 空态 6 两态
# 派生退役），写死字面零残留。
if echo "$GB" | grep -q 'gridGap: CGFloat { MediaGeom.gap }' \
   && echo "$GB" | grep -q 'spacing: gridGap' \
   && ! echo "$GB" | grep -q 'isEmpty ? 6 : 4' \
   && ! echo "$GB" | grep -q 'GridItem(.flexible(), spacing: 4)'; then
  ok "S23-5 gallery 间距单一令牌派生（MediaGeom.gap、两态同缝）"
else
  bad "S23-5 gallery 间距令牌派生漂移或写死回潮"
fi
# S23-6 混排文贴顶：文半 frame 整高 + topLeading
# （与 textLabel 自身 topLeading 合计 ≥2 处）。
if echo "$IT" | grep -q 'maxHeight: .infinity,' \
   && [ "$(echo "$IT" | grep -c 'alignment: .topLeading')" -ge 2 ]; then
  ok "S23-6 混排文本盒整高贴顶（Web .itr-text 口径）"
else
  bad "S23-6 混排文垂直居中回潮"
fi
# S23-7 图片空占位面：实色卡面 cardL
# （contentCard）+ padding 24 + 面内
# LiftFrame（Web .atomic-placeholder）。
# 改判沿革：初版锁 glassCard 玻璃面——Web
# --glass-content-bg 实值为实色、本面独透
# 与同篇诸卡色差（用户 2026-11-29 实报），
# fix_image_card_face_delta 改判实色；本
# 段提取跨数个视图、玻璃零残留锁由 [89]
# SK89-7 以花括号配平段单独承担。
# B16 补注：ImageBlockView 随段 8 迁
# $IMGV，IB 改自 $IMGV 取段、尾锚改判其
# 后继 pickerFileName（段本体口径不变）。
IB=$(awk '/^struct ImageBlockView/,/^func pickerFileName/' "$IMGVALL")
if echo "$IB" | grep -q '.contentCard(radius: Radius.cardL)' \
   && echo "$IB" | grep -q 'LiftFrame(faceRadius: Radius.cardL)' \
   && echo "$IB" | grep -q '.padding(24)'; then
  ok "S23-7 图片空占位成面（实色卡面）、框随面派生"
else
  bad "S23-7 图片空占位无面、玻璃面回潮或行级借位回潮"
fi
# S23-8 ••• 菜单内容定高：menuPanelH 实测回写
# 在位、面板帧高 = min(内容, cap)、旧撑满式
# maxHeight 帧零残留。
# 沿革：拆分 B13 后 menuPanel/shareExported
# 随 EditorHeaderView 迁 MomentEditorView
# .swift，MP 取段与 menuPanelH 腿改指
# $EVIEW、撑满负腿同扩两文件（锁内容不变）。
# 分道E二次拆分再沿革：两锚随 Panels 分册
# 放宽去 private，段锚改无 private 形态。
MP=$(awk '/var menuPanel: some View/,/func shareExported/' "$EVIEWALL")
if has '@Published var menuPanelH: CGFloat = 0' "$EVIEWALL" \
   && echo "$MP" | grep -q 'ui.menuPanelH > 0' \
   && echo "$MP" | grep -q '.frame(height: min(' \
   && ! grep -q 'frame(maxHeight: max(200, ui.viewH - 67))' "$SRC" "$EVIEWALL"; then
  ok "S23-8 ••• 菜单面板内容定高（实测回写）"
else
  bad "S23-8 菜单面板撑满回潮或回写缺失"
fi

echo "[24] 标题胶囊二次编辑根治（字段常驻 + 坞态冻结，定案 fix_title_capsule_reedit.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEWALL")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEWALL")
# T24-1 字段常驻（B-4 路径 B 改写）：字段 =
# TitleTextField representable（UIView 实例承
# 载身份，常驻比 SwiftUI 字段更硬）；截断态仍
# 以 opacity 0 在层级、覆盖层呈现；SwiftUI 原
# 生 TextField 与旧条件替换式零残留。
if echo "$CAP" | grep -q 'ZStack {' \
   && echo "$CAP" | grep -q 'TitleTextField(' \
   && echo "$CAP" | grep -qF '.opacity(truncated ? 0 : 1)' \
   && ! echo "$CAP" | grep -qE '(^|[^a-zA-Z])TextField\(' \
   && ! echo "$CAP" | grep -q 'if titleFocused ||'; then
  ok "T24-1 标题字段常驻层级（representable 单一身份、旧字段零残留）"
else
  bad "T24-1 标题字段仍被条件替换出层级或 representable 缺失"
fi
# T24-2 覆盖层置焦路径（B-4 改写）：截断覆盖层
# 在位、整行命中面、点按经 SpatialTapGesture
# 取位调具名入口 activateTitleFromCapsule
# （入口定义在 HDR 段内、记行 + 置焦一份）。
if echo "$CAP" | grep -q 'if truncated {' \
   && echo "$CAP" | grep -q 'contentShape(Rectangle())' \
   && echo "$CAP" | grep -q 'SpatialTapGesture()' \
   && echo "$CAP" | grep -q 'activateTitleFromCapsule(' \
   && echo "$HDR" | grep -q 'EDIT title focus via=capsule'; then
  ok "T24-2 截断覆盖层点按置焦（具名入口 + 取位手势 + Diag 入口行）"
else
  bad "T24-2 截断覆盖层置焦路径缺失"
fi
# T24-3 坞态单点派生：dockCompact 定义一处、
# headerOverlay/capsuleWidth/动画值共用；段内
# scrollY > 30 字面仅剩定义处一处（防口径漂移
# 与会话期坞翻转重建字段）。
if [ "$(echo "$HDR" | grep -c 'scroll.scrollY > 30')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'dockCompact')" -ge 4 ] \
   && echo "$HDR" | grep -q 'let compact = dockCompact'; then
  ok "T24-3 坞态 dockCompact 单点派生（编辑期冻结、双处共用）"
else
  bad "T24-3 坞态派生漂移或会话期仍可翻转"
fi
# T24-4 会话打点：聚焦落定记 session begin 行
# （主线经桥读 Diag 判读二次进入是否真落焦）。
if echo "$CAP" | grep -q 'EDIT title session begin'; then
  ok "T24-4 标题会话 Diag 打点在位"
else
  bad "T24-4 标题会话无 Diag 打点"
fi
# T24-5 既有行为锚（防回退，B-4 联动）：提交
# trim + 空回退（I4 换键后走 editor.untitled
# 键、字面锁同步改判）、Esc 快照源 titleBase
# 两点不移；Enter 收口锚移到字段 Coordinator
# 的 shouldReturn（置 focused=false 辞焦 →
# didEnd 结束支路提交，与旧 onSubmit 等价）。
if echo "$HDR" | grep -q 'trimmed.isEmpty ? Lang.t("editor.untitled") : trimmed' \
   && echo "$CAP" | grep -q 'ui.titleBase = editor.title' \
   && grep -q 'func textFieldShouldReturn' "$TFIELD" \
   && grep -q 'control.focused = false' "$TFIELD"; then
  ok "T24-5 标题提交/快照既有口径 + Enter 收口在 Coordinator 在位"
else
  bad "T24-5 标题既有行为回退"
fi
# T24-6 两分支同构锚：titleCapsule 全段只一处
# 定义、两分支各调一次（compact true/false）；
# 字段宿主与宽公式只有一份，禁分支内另起胶
# 囊构造——竖排渲染异常的根治落在 represent-
# able 尺寸契约（T26-8）、两分支同构是其前提
# （fix_title_vertical_render.md）。
if [ "$(echo "$HDR" | grep -c 'private func titleCapsule')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'titleCapsule(compact: true)')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'titleCapsule(compact: false)')" = 1 ]; then
  ok "T24-6 两分支共用同一胶囊构造点（定义一处、调用两处）"
else
  bad "T24-6 胶囊构造点分裂（分支内另起构造）"
fi
# T24-7 口径对齐锁（AUD-B-02，用户 2026-11-28
# 裁定）：标题胶囊以 Web title.rs / title_
# controller.rs 现行码为准绳——非编辑态超 10
# 标量截断（前 10 +「…」）为正口径，旧 MEMORY
# 「恒显全文」口径作废（该口径在断言层本无锁
# 定，本条为新口径的防回潮锁，非改判旧锁）。
# 锁三点：① 量测串 shown 的状态分流（未聚焦
# 且 >10 标量走截断串）在位；② 截断呈现串构
# 造点（落点入口 disp / 覆盖层 / shown）合计
# ≥3；③ 定宽公式边框项 +41 在位、旧 +40 零残
# 留（Web sync_width = 内容 + 内距 40 + 边
# 框 1，border-box）。
# ③ 沿革（居中批 fix_title_capsule_center）：
# 定宽算式单点化至纯核心 TitleCapsuleLayout
# （TitleTapCaret.swift），③ 改盯纯核心公式
# 字面 + 视图委托调用、HDR 内旧式字面零残
# 留；+41 口径与数值不变。
if echo "$HDR" | grep -q 'unicodeScalars.count > 10 && !titleFocused' \
   && [ "$(echo "$HDR" | grep -c 'scalarPrefix(')" -ge 3 ] \
   && grep -q 'max(titleW, metaW) + 41' "$TCARET" \
   && echo "$HDR" | grep -q 'TitleCapsuleLayout.capsuleWidth(' \
   && ! echo "$HDR" | grep -q 'max(titleW, metaW) + 4'; then
  ok "T24-7 标题口径对齐 Web（非编辑态 10 标量截断 + 定宽 +41 含边框）"
else
  bad "T24-7 标题口径漂移（截断分流/呈现构造/定宽边框项任一缺失）"
fi
# T24-8 预览态居中机制锁（fix_title_capsule_
# center）：预览（shown）态两呈现者的字形居
# 中指令必须显式在位——字段 textAlignment =
# .center（TFIELD 定义侧）、截断覆盖层 multi-
# lineTextAlignment(.center)（CAP 段）。覆盖
# 层此前无自身居中指令：其 Text 帧占满行宽
# 后，字形在帧内按缺省 .leading 排布、贴左
# 内距（预览态偏心层位）；仅有 frame 满宽 +
# 居中对齐视图挡不住字形排布。落点算式的居
# 中前提（[26] startX 居中式）与本条同源。
if grep -q 'f.textAlignment = .center' "$TFIELD" \
   && echo "$CAP" | grep -q 'multilineTextAlignment(.center)'; then
  ok "T24-8 预览态居中指令双形态在位（字段 .center + 覆盖层 multiline .center）"
else
  bad "T24-8 预览态居中指令缺失（覆盖层字形居中回潮）"
fi
# T24-9 定宽公式 + 帧链模型表驱动：TitleTap-
# Caret.swift（含 TitleCapsuleLayout）与内
# 嵌断言体一起以宿主 swiftc 编译运行。两部
# 分都不自证（fix_title_center_short_text
# 改判）：① 定宽公式案例的期望宽按 Web
# sync_width 手算、独立于被测算式；② 帧链
# 模型 inkCenterDeviation 以字段帧构型为
# 入参——定宽帧构型（原点 = 内距、帧宽 =
# 行宽）偏差归 0，坏构型（内容宽帧坐行左
# 缘）须复现 0.9.63/0.9.65 两次设备实测偏
# 差（15.3/14.7，容差 1.6 含墨迹/进距口径
# 差）：同一模型双向受验，不再是旧
# centerDeviation 把居中原点写死进算式、
# 偏差按定义恒 0 的自证式（已废除）。构型
# 本身（app 实际建成哪种帧）不在本表职权
# 内：由 T24-10（定宽帧构造）+ T24-12
# （行宽同源 + 探针链）结构锁守、由设备
# 探针 title_geometry 实测终判。
# 落点算式由 [26] 守。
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
# T24-10 字段定宽帧机制锁（fix_title_
# center_short_text 改判；前身为 fix_title_
# capsule_center2 的弹性帧锁）：字段行内
# 居中两度栽在「按意图断言」——初版
# sizeThatFits 契约（0.9.63 真机证伪：字
# 段有效帧为内容宽且坐行左缘、偏差 =
# (行宽 − 标题宽)/2）、二修弹性帧
# .frame(maxWidth: .infinity)（提议经父
# 级透传、决定性量测仍落内容宽一档，
# 0.9.65 真机复报真实短标题仍不居中、证
# 伪）。现行构造：字段帧宽由胶囊自身定
# 宽值派生钉死——字段修饰链（CAP 段
# TitleTextField( 起、至 if truncated
# 止）内必须有 .frame(width:
# capsuleWidth - 40)（定宽帧不经协商、
# 恒以定值向子视图提议），且同段不得再
# 有弹性帧（防新旧叠加回潮）。覆盖层自
# 身的满宽帧在 if truncated 之后、不在
# 本段，不构成代偿。本锁守构造、实效由
# 设备探针 title_geometry 终判（T24-12
# 锁其链）。
FIELDSEG=$(echo "$CAP" | awk '/TitleTextField\(/,/if truncated \{/')
if echo "$FIELDSEG" | grep -q 'TitleTextField(' \
   && echo "$FIELDSEG" | grep -qF '.frame(width: capsuleWidth - 40)' \
   && ! echo "$FIELDSEG" | grep -qF '.frame(maxWidth: .infinity)'; then
  ok "T24-10 字段定宽帧在位（帧宽由胶囊定宽值派生、与协商脱钩）"
else
  bad "T24-10 字段定宽帧缺失或弹性帧回潮（短标题居中回潮）"
fi
# T24-11 占位居中机制锁（fix_title_center_
# short）：空标题时呈现者是字段占位串
# （attributedPlaceholder），其绘制对齐
# 只认属性串自带的段落样式——字段 text-
# Alignment（T24-8）只管文本本体、T24-9
# 模型以量测串为呈现文本、T24-10 锁帧
# 宽，三者均不及占位：0.9.65 真机空标题
# 截图标题墨迹贴行左缘（偏差 −14.7pt）
# 逃过全部既有断言。结构锁：占位串构造
# 单点（TitleTextField.applyFont，全仓
# 唯一 attributedPlaceholder 赋値处）内
# 必须有段落样式 .center 且经 .para-
# graphStyle 入串。
APPLYSEG=$(awk '/static func applyFont/,/^    }/' "$TFIELD")
if echo "$APPLYSEG" | grep -q 'attributedPlaceholder' \
   && echo "$APPLYSEG" | grep -q 'alignment = .center' \
   && echo "$APPLYSEG" | grep -q '.paragraphStyle'; then
  ok "T24-11 占位串居中段落样式在位（空标题占位呈现者自带居中指令）"
else
  bad "T24-11 占位串缺居中段落样式（空标题占位左偏回潮）"
fi
# T24-12 行宽同源 + 设备探针链锁（fix_
# title_center_short_text）：① 行宽同源
# ——字段定宽帧与落点映射的 rowW 必须同
# 出「胶囊宽 − 40」一式：MomentApp.swift
# 内该字面恰两处（定宽帧 + activate-
# TitleFromCapsule 的 rowW），任一处改道
# （改内距、改帧宽来源）即不再同源、本
# 锁红。② 探针链——设备侧量测通道全链
# 在位：控制面字段弱引用 + 几何读数法
# （TitleTextField）、胶囊注册面 title-
# Geometry 状态键（MomentApp）、探针与
# 场景登记（MomentBridgeUITest）。本锁守
# 「下版装机后主线能以数字验收」的通道
# 本身；偏差数值由景 title_center_
# geometry 装机首跑给出。
# 沿革：拆分 B13 后 activateTitleFrom-
# Capsule 与 titleGeometry 状态键随
# EditorHeaderView 迁 MomentEditorView
# .swift，ACTSEG 取段/同源计数/状态键腿
# 改指 $EVIEW（恰两处口径不变）。
ACTSEG=$(awk '/private func activateTitleFromCapsule/,/^}/' "$EVIEWALL")
if [ "$(grep -c 'capsuleWidth - 40' "$EVIEWALL")" = 2 ] \
   && echo "$ACTSEG" | grep -q 'capsuleWidth - 40' \
   && has 'weak var fieldView' "$TFIELD" \
   && has 'func titleGeometryString' "$TFIELD" \
   && has '"titleGeometry"' "$EVIEWALL" \
   && has '"title_geometry"' "$UITESTALL" \
   && has 'title_center_geometry' "$UITESTALL"; then
  ok "T24-12 行宽同源（定宽帧与落点 rowW 同式）+ 标题几何探针链在位"
else
  bad "T24-12 行宽同源破裂或标题几何探针链缺环"
fi
# T24-13 文本体居中机制锁（fix_title_glyph_
# center，五修）：帧环已正后字形环未合——
# 0.9.66 桥自办设备实证：展示态短标题帧
# 偏差 0.05、textRect 偏差 0.05 皆正，字
# 形偏差 15.0/16.2、字形左缘与 textRect
# 左缘逐值重合。定案与占位案（三修）同
# 型：文本本体经 plain 赋值（make/update
# 两处、字段文件内 attributedText 零出
# 现）后按 defaultTextAttributes 物化为
# 属性串，其段落对齐只认串自带段落样
# 式，而构造单点 applyFont 此前只给占位
# 钉了段落样式、文本本体同缺——text-
# Alignment（T24-8）不及属性串层。结构
# 锁：① applyFont 段内居中段落样式恰一
# 份构造（alignment = .center 恰 1）且
# 经 .paragraphStyle: centerPara 恰两处
# 入串（defaultTextAttributes + attri-
# butedPlaceholder，两呈现者同点同式、
# 不许各备一份漂移）；② 普查——全仓
# defaultTextAttributes 赋值恰 1 处
# （构造单点外不得另起属性构造）、
# TitleTextField.swift 内 attributedText
# 零出现（不得新增属性串赋值路径绕开
# 构造单点）。实效由景 title_center_
# geometry 四格装机续跑终判。
if echo "$APPLYSEG" | grep -q 'defaultTextAttributes' \
   && [ "$(echo "$APPLYSEG" | grep -c '.paragraphStyle: centerPara')" = 2 ] \
   && [ "$(echo "$APPLYSEG" | grep -c 'alignment = .center')" = 1 ] \
   && [ "$(grep -h 'defaultTextAttributes =' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && ! grep -q 'attributedText' "$TFIELD"; then
  ok "T24-13 文本体居中段落样式在位（与占位同点同式、属性构造单点普查合）"
else
  bad "T24-13 文本体缺居中段落样式或属性构造单点破裂（真实短标题左偏回潮）"
fi
# T24-14 空文本插入点口径锁（fix_title_
# caret_start 改判，原 fix_title_caret_
# center 的居中锁）：沿革——0.9.67 桥自办
# 占位格以胶囊中心量光标得偏差 23.2 判
# 红，0.9.68 据此落 TitleField.caretRect
# 覆盖强制居中；用户 2026-11-28 18:28 实
# 拍裁定：光标插在占位字中间属怪异，系统
# 原行为（落占位行起始缘 = 占位块起始
# 缘、开头位）即正解——错在指标（拿胶囊
# 中心量光标），不在行为。本锁随指标一
# 并改判（python 派生普查，弱形态计点为
# 零、不入 [73] 棘轮存量，同 [74] 组纪
# 律）：① 全 app Swift 中 caretRect 覆盖
# 恒零（撤销零残留、系统 caretRect 全直
# 通，覆盖回潮即红）；② 占位格新量法在
# 位——几何串发 p= 占位块两缘段（占位属
# 性串派生）、探针透 placeholderL、场景
# 断言 placeholder_caret_at_block_start
# 以 num("placeholderL") 为参照；③ 旧量
# 法断言名 caret_centered 退役零残留；
# ④ 派生基线修正（2026-11-29 fix_bridge_
# verify_followups）：p= 改经 TextKit
# usedRect 以字段现行字体布局派生——旧
# ph.size() advance 和与 caret 治理字体
# 不同基、类别差一档恒偏 2.7pt（0.9.71
# 装机两跑同值定性为量法漂移、非光标回
# 归）；判据（块起始缘参照、≤1.0）不变，
# 本款锁派生形态：usedRect 在位且
# ph.size() 零残留、pf/ph 字体基对照段
# 在位。
T24COUT=$(python3 - <<'PYEOF'
import glob, sys
total = 0
ttf = ""
uit = ""
for path in sorted(glob.glob("./*.swift")):
    src = open(path, encoding="utf-8").read()
    total += src.count("override func caretRect")
    if path.endswith("TitleTextField.swift"):
        ttf = src
    if "MomentBridgeUITest" in path:
        # 拆分沿革：标题探针随场景族分置 10 件，
        # 改 UITest 族合读（口径不变）。
        uit += src
problems = []
if total != 0:
    problems.append(
        "caretRect override census %d != 0"
        % total)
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
  ok "T24-14 空文本插入点口径改判在位（caretRect 覆盖零残留、占位格以块起始缘为参照、旧居中量法退役、p= 派生经 TextKit 字段字体基）"
else
  bad "T24-14 空文本插入点口径破裂（覆盖回潮或占位格量法漂移回胶囊中心）：$T24COUT"
fi


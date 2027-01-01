# verify_ios 分段 77：组 [342]（宿主 API
# 一期 iOS 路①-⑨，2026-12-27 用户批准）。
# 负对照：data 配额漂移/卸载不删、capabilities
# 缺键或虚报中继四件、超时不持久停用、幂等
# 不绑工具/来源或回放不落盘无上限、索引漏
# 字段对账/换钥未确认可装/降级可装、events
# 跨 owner 可退/diag 未授 ops 可读、安全面
# 漏标或未登记、confirm/log 无限次、返回值
# 超限静默截断、吊销双路径不一致，任一即红。
echo "[342] 宿主API一期iOS（负对照：data/capabilities虚报/超时不停用/幂等串键/索引漏对账/跨owner退订/安全面漏标/吊销双路不一致即红）"
ord342=$(python3 - <<'PYEOF'
import glob, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
plugin = code("MomentBridgePlugin.swift") + code("MomentBridgePluginData.swift")  # SZ216 拆分合读
# 取材面随拆分迁移：confirm/net/share/config/
# data 原生侧在 HostOps（守单文件 1000 行拆出），
# capabilities 在 Index；host 合读三件，漏读
# 任一即 confirm 限次等行为假红（275 前置根治）。
host = code("MomentBridgePluginHost.swift") \
    + code("MomentBridgePluginHostOps.swift") \
    + code("MomentBridgePluginIndex.swift")
crypto = code("MomentBridgeCrypto.swift")
tools = code("MomentBridgeTools.swift")
events = code("MomentBridgeEvents.swift")
index = code("MomentBridgePluginIndex.swift")
write = code("MomentBridgeWriteSupport.swift")
extux = code("MomentBridgeExtUX.swift") + code("MomentBridgePluginDetail.swift") # 线N合读随详情拆分
pset = code("MomentBridgePluginSettings.swift") + code("MomentBridgePluginSettingsActions.swift")
settings = code("MomentBridgeSettings.swift")
uidrive = code("MomentBridgeUIDrive.swift")
pairing = code("MomentBridgePairing.swift")
coord = code("MomentBridge.swift")
# 协议常数数值判读（2026-12-27 CC342 根治）：
# 只锁数值语义不锁拼写，十进制/乘式/下划线
# 分隔同认；解析失败返回 None 显式红。
# 负对照：改数值必红、改拼写不红（自检）。
def const_int(src, name):
    m = re.search(r"\b" + name +
        r"\s*(?::\s*[\w<>\[\]]+)?\s*=\s*"
        r"([0-9][0-9_ \t\*\+]*)", src)
    if not m:
        return None
    expr = m.group(1).replace("_", "").strip()
    if not re.fullmatch(r"[0-9]+(\s*[\*\+]\s*[0-9]+)*",
                        expr):
        return None
    return eval(expr)
_dec = const_int("x = 262144", "x")
assert _dec == const_int("x = 256 * 1024", "x")
assert _dec != const_int("x = 262145", "x")
assert const_int("y = 1", "x") is None
def consts_ok(pairs):
    # pairs: (源码, 常数名, 协议常数登记值)
    return all(const_int(s, n) == v
               for s, n, v in pairs)
# 安全面标记双向对账：注册表 id 集 ==
# 源码 moment.safety.* 标记集（注册表本体
# 与前缀定义除外）。
reg_seg = uidrive.split("markedIds")[1] \
    .split("]")[0]
reg = set(re.findall(
    r'"(moment\.safety\.[a-z-]+)"', reg_seg))
marked = set()
for p in glob.glob("MomentBridge*.swift"):
    if p == "MomentBridgePluginHost.swift":
        continue
    src = code(p).replace(reg_seg, "")
    marked |= set(re.findall(
        r'"(moment\.safety\.[a-z-]+)"', src))
checks = {
  # ① data 同语义同配额+卸载随删+计配额
  "data_store": all(k in plugin for k in (
      "enum BridgePluginDataStore",
      "plugin_data_quota_exceeded",
      "BridgePluginDataStore.clear(pluginId: id)"))
      and consts_ok((
          (plugin, "quotaBytes", 256 * 1024),
          (plugin, "maxKeys", 256),
          (plugin, "valueBytes", 64 * 1024)))
      and "__momentData" in host
      and host.count(
          'forKeyedSubscript: "__momentData"') == 1
      and "data: Object.freeze" in host,
  # ② capabilities 全形+缺面 false+不虚报
  "capabilities": all(k in host for k in (
      '"hostVersion"', '"features"', '"limits"',
      '"queue": false',
      # net 改判认分段（276 翻开，面锁 [370]）：
      # features.net = netCap.featuresNet
      # （分段开关单源），不再恒 false。
      '"net": netCap.featuresNet',
      # share 改判认开关（275 合批）：features.share
      # = BridgePluginShare.enabled ∩ share 声明，
      # 不再恒 false；开关默认关仍不虚报。
      '"share": BridgePluginShare.enabled',
      # 血统改判（配置实现段随 276）：
      # features.config 渲染/存储齐备翻
      # true，面锁 [369]，不再恒 false。
      '"config": true',
      # ai 改判认声明∩独立授权（276 启用段，
      # 面锁 [371]）：features.ai =
      # aiCap.featuresAi，不再恒 false。
      '"ai": aiCap.featuresAi',
      '"poll": false',
      '"enqueue": false'))
      # 负对照：net/ai 恒 true 虚报或恒 false
      # 关回任一即红，只认 capability 单源值。
      and '"net": false' not in host
      and '"net": true' not in host
      and '"ai": false' not in host
      and '"ai": true' not in host
      and "relayExecutedTools" in crypto
      and "relay-executed tool" in crypto
      and "relayExecutedTools.contains(name)"
          in tools,
  # ③ 超时持久停用+横幅知悉+手动再启用
  "timeout_disable": all(k in host for k in (
      "timeout_auto_disabled",
      "setEnabled(pkg.id, false)"))
      and "plugin_timeout_dismiss" in pset
      and "plugin_timeout_disable" not in pset,
  # ④ 幂等绑来源+工具+参数哈希、落盘上限过期
  "idempotency": all(k in write for k in (
      "replayBoundKey",
      'source + "\\n" + tool',
      "idempotency.json",
      "replayTTLms"))
      and consts_ok(((write, "replayCap", 200),))
      and "tool: name, source: source" in tools,
  # ⑤ 索引全字段+换钥指纹确认+降级拒
  "index_key_downgrade": all(k in index for k in (
      "m.name == entry.name",
      "m.apiVersion",
      "m.author == entry.author",
      "m.tools.sorted()",
      "m.uiDrive.sorted()",
      "m.network.sorted()",
      "m.share.sorted()"))
      and all(k in plugin for k in (
          "plugin_downgrade_rejected",
          "confirmKeyChange: Bool = false",
          "keyFingerprint"))
      and "previousFingerprint" in extux
      and "confirmKeyChange: true" in pset,
  # ⑥ owner 核+diag 核 ops
  "events_owner_diag_ops":
      "unsubscribe_refused" in events
      and "existing.owner != owner" in events
      and '"owner": $0.owner' in events
      and "diagOpsTools" in tools
      and "diagOpsTools" in crypto
      and "requires ops scope" in events,
  # ⑦ 安全面注册表双向一致+系统面判定
  "safety_registry": reg == marked
      and len(reg) >= 8
      and "UIActivityViewController" in uidrive
      and "UIAlertController" in uidrive
      and "moment.safety.plugin-install-confirm"
          in extux,
  # ⑧ confirm/log 限次+返回值超限报错
  "confirm_log_result": all(k in host for k in (
      "confirm_rate_limited",
      "log_rate_limited",
      "plugin_result_too_large"))
      and consts_ok((
          (host, "maxConfirmsPerRun", 10),
          (host, "maxLogsPerRun", 100)))
      and "detail.prefix(1024)" not in host,
  # ⑨ 吊销单点双路径
  "revoke_single_point":
      pairing.count("func revokeLocalCleanup()")
          == 1
      and "deleteDeviceKey()" in pairing
      and "BridgeE2E.deleteKey()" in pairing
      and "revokeLocalCleanup()" in coord
      and ".deleteDeviceKey()" not in coord,
}
bad = [k for k, v in checks.items() if not v]
print("CC342 FAIL " + ",".join(bad) if bad
      else "CC342 OK")
PYEOF
)
if [ "$ord342" = "CC342 OK" ]; then
  ok "CC342 宿主API一期iOS九项在位（data/capabilities/超时停用/幂等落盘/索引换钥降级/owner与diag-ops/安全面注册表/confirm-log-result/吊销单点）"
else
  bad "CC342 宿主API一期漂移：$ord342"
fi

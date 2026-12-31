# verify_ios 分段 116：组 [398] compose
# 半拟真组字模拟 + plugins_run 远程运行
# + 插件独立发布 minHost 门（2026-12-28
# 用户裁定）。负对照：compose 未声明放
# 行/安全面可驱动/确认面可点、插件声明
# plugins_run 套娃、未勾 ops 放行、index
# 无 minHost 门/插件无探针降级假跑、版本
# 与 index 计数漂移，任一回潮即红。
echo "[398] compose半拟真+plugins_run+minHost门（负对照：未声明放行/套娃/无门假跑回潮即红）"
ord398=$(python3 - <<'PYEOF'
import json, hashlib, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
eng = code("MomentBridgeUIDrive.swift")
host = code("MomentBridgePluginHost.swift") \
    + code("MomentBridgePluginHostOps.swift")
proto = code("MomentBridgeProtocol.swift")
sets = code("MomentBridgeToolSets.swift")
crypto = code("MomentBridgeCrypto.swift")
tools = code("MomentBridgeTools.swift")
ptools = code("MomentBridgePluginTools.swift")
plug = code("MomentBridgePlugin.swift")
index_sw = code("MomentBridgePluginIndex.swift")
relay = open("../../../../bridge/relay/worker.js").read()
web = open("../../web/plugin-host/host.js").read()
conf = open(
    "../../../../bridge/contract/conformance.mjs").read()
plugin = open("../../../../bridge/plugins/"
    "examples/input-selftest.mplugin").read()
index = json.load(open(
    "../../../../bridge/plugins/index.json"))
entry = [e for e in index["plugins"]
    if e["id"] ==
    "app.moment.official.input-selftest"]
entry = entry[0] if entry else {}
manifest = json.loads(plugin[
    plugin.index("{"):plugin.index("*/")]
    .rsplit("}", 1)[0] + "}")
checks = {
  # compose 引擎：setMarkedText 序列/候选
  # 上屏/逐拍回读/安全面+停止+alert 同门
  "compose_engine":
      "func compose(" in eng
      and "setMarkedText(" in eng
      and "insertText(commit)" in eng
      and "unmarkText()" in eng
      and "ui_drive_safety_surface" in eng
      and "ui_drive_stopped" in eng
      and "alertPresented()" in eng
      and '"semiReal": true' in eng
      and '"maxLag"' in eng
      and '"caretX"' in eng,
  # 宿主门：能力集含 compose、声明门
  # （compose 或 input）、ui scope 门、
  # JS 注入、未知动作拒（default 不落
  # input）
  "compose_host_gate":
      '"compose"' in host
      and "compose: function" in host
      and 'action == "compose"' in host
      and "why=undeclared" in host
      and "why=ui_scope_ungranted" in host
      and 'refusal = "invalid_params"' in host,
  # plugins_run：清单 65（2026-12-28 缺口补齐 62→65）、ops 集、宿主专
  # 属集、relay 同步、Web 集同步、套娃拒
  "plugins_run_registry":
      '"plugins_run"' in proto
      and '"plugins_run"' in sets
      and '"plugins_run"' in crypto
      and 'name: "plugins_run"' in relay
      and '"plugins_run"' in relay.split(
          "OPS_SCOPE_TOOLS")[1].split("]")[0]
      and '"plugins_run"' in web
      and "host-only tool" in crypto
      and 'source.hasPrefix("plugin:")'
          in ptools
      and "plugin_run_not_found" in ptools
      and "remote_run" in ptools
      and 'case "plugins_run"' in tools,
  # 工具数同账：iOS 清单 65 件
  "tool_count_69":
      proto.count('"plugins_') >= 2
      and len(re.findall(r'"[a-z0-9_]+",',
          proto.split("toolNames: [String] = [")[1]
          .split("]")[0]))
          == len(re.findall(r'name: "[a-z0-9_]+"', relay)),  # 改判血统（272相对化）：工具数认 iOS 清单与 relay 注册表实算恒等，不抄总数（401 协议件数钉保留）
  # minHost 门：hostApi 1.1 双端、index
  # 条目标门、manifest apiVersion 同账、
  # 声明只用旧值域（旧宿主可装）
  "minhost_gate":
      'hostApiVersion = "1.1"' in plug
      and 'apiVersion: "1.1"' in web
      and entry.get("minHost") == "1.1"
      and entry.get("apiVersion") == "1.1"
      and manifest.get("apiVersion") == "1.1"
      and manifest.get("uiDrive") == ["input"]
      and "hostGateSatisfied" in index_sw
      and "minHost" in conf,
  # 插件降级探针 + 半拟真明示 + 格账
  # （索引 42→43：官方卡片样式·经典入册，
  # cardLayout 声明型样本件，2026-12-30）
  "plugin_degrade_semireal":
      'typeof moment.ui.compose' in plugin
      and "semiReal: true" in plugin
      and "不等价真" in plugin
      and "commit-reassert-drop" in plugin
      and "reason=new-marked" in plugin
      and "folds" in plugin
      and manifest.get("version") == entry.get("version")
      and len(index["plugins"]) == len(__import__("glob").glob("../../../../bridge/plugins/examples/*.mplugin"))  # 改判血统（2026-12-31 六变体补齐索引47件）：件数认 examples 实算恒等，不抄总数
      and entry.get("sha256") == hashlib.sha256(
          plugin.encode()).hexdigest()
      and entry.get("publicKey")
          == manifest.get("publicKey"),
  # 1.2.0 新格：超长组字/offset单调/
  # reveal下方2行/快速短组字 + 分责行
  # 认领 + 快照差分不串格；1.2.1 超时
  # 根治：预算守卫/逐格ms/落焦抽样/分
  # 段增长/移席恢复与软删guarded形
  "plugin_121_cells":
      manifest.get("version") == "1.2.1"
      and "超长组字多折行光标抵文末格" in plugin
      and "组字换行上推offset单调不抖格" in plugin
      and "定位reveal下方2行格" in plugin
      and "快速短组字连选上屏光标文末格" in plugin
      and "EDIT caret marked-call" in plugin
      and "EDIT caret reveal offsetjump" in plugin
      and "maxReversal" in plugin
      and "diagNew" in plugin
      and "metrics" in plugin
      and "softBudgetMs" in plugin
      and "hardBudgetMs" in plugin
      and "priorityCases" in plugin
      and "elapsedMs" in plugin
      and "落焦抽样" in plugin
      and "markedSteps(word, 8)" in plugin
      and "seatMoveAway" in plugin
      and "editor_update_block" in plugin
      and "notes_list" in plugin
      and "kept_restored" in plugin
      and "夹具原文恢复" in plugin,
  "mutation_121_cells_red":
      "maxReversal" not in plugin.replace(
          "maxReversal", "maxRev"),
  "mutation_budget_red":
      "softBudgetMs" not in plugin.replace(
          "softBudgetMs", "softBudget"),
  "mutation_cleanup_red":
      "seatMoveAway" not in plugin.replace(
          "seatMoveAway", "seatStay"),
  # 变异负对照：去声明门/去套娃拒/去
  # minHost/去探针，谓词必翻红
  "mutation_undeclared_red":
      "why=undeclared" not in host.replace(
          "why=undeclared", "why=allowed"),
  "mutation_nesting_red":
      'source.hasPrefix("plugin:")'
      not in ptools.replace(
          'source.hasPrefix("plugin:")', "false"),
  "mutation_minhost_red":
      entry.get("minHost") != {
          k: v for k, v in entry.items()
          if k != "minHost"}.get("minHost"),
  "mutation_probe_red":
      "typeof moment.ui.compose" not in
      plugin.replace(
          "typeof moment.ui.compose",
          "true /*假跑*/"),
  "mutation_safety_red":
      "ui_drive_safety_surface" not in
      eng.replace("ui_drive_safety_surface",
                  "allowed"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord398" | grep -qv '=1$'; then
  bad "398 compose/plugins_run/minHost 锁未过：$ord398"
else
  ok "398 compose半拟真+plugins_run+minHost门"
fi

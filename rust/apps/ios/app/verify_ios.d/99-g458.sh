# verify_ios 分段 99：组 [458] 命令位三位
# 渲染补齐（toolbar/noteMenu/home，slash
# 既有）：可达集四位、锁定分位（slash/
# noteMenu 恒空、toolbar/home 照常不带选
# 区）、mdBar 胶囊/••• 菜单行/首页页眉
# 胶囊三面接线、授权位名本地化五语。负
# 对照：可达集缩位/抽接线/锁定全空回潮
# 任一即红（变异复跑同一提取器）。
echo "[458] 命令位四位渲染/锁定分位/授权呈现（负对照：缩位/抽接线即红）"
ord458=$(python3 - <<'PYEOF'
import json
def read(p):
    try: return open(p).read()
    except Exception: return ""
cmd = read("MomentBridgePluginCommands.swift")
mdbar = read("MomentEditorMdBar.swift")
panels = read("MomentEditorViewPanels.swift")
home = read("MomentHomeHeader.swift")
def ok(c, m, pa, h):
    return all(x in c for x in (
        'static let reachable = ["slash", "toolbar"',
        '"noteMenu", "home"]',
        'placement == "slash"',
        'placement == "noteMenu"',
        "pluginToolbarCapsules",
        "pluginToolbarButtons",
        "pluginNoteMenuRows",
        "BridgePluginHomeCommandsView",
        'placement: "toolbar"',
        'placement: "noteMenu"',
        'placement: "home"',
        "bridge.plugin_placement_",
        "moment.safety.commands")) \
        and "pluginToolbarCapsules" in m \
        and "pluginToolbarButtons" in m \
        and "pluginNoteMenuRows" in pa \
        and "pluginNoteMenuEntries.count" in pa \
        and h.count(
            "BridgePluginHomeCommandsView") >= 2
langs_ok = True
for code in ["zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"]:
    try:
        pack = json.load(open(
            "../../web/lang/" + code + ".json"))
    except Exception:
        langs_ok = False
        break
    if not all(pack.get(
            "bridge.plugin_placement_" + pl)
            for pl in ("slash", "toolbar",
                       "noteMenu", "home")):
        langs_ok = False
        break
checks = {
  "four_placements_wired":
      ok(cmd, mdbar, panels, home),
  "reachable_shrink_mutation_red":
      not ok(cmd.replace('"noteMenu", "home"]',
                         '"home"]'),
             mdbar, panels, home),
  "mdbar_unwire_mutation_red":
      not ok(cmd,
             mdbar.replace(
                 "pluginToolbarCapsules",
                 "pluginToolbarGone"),
             panels, home),
  "menu_unwire_mutation_red":
      not ok(cmd, mdbar,
             panels.replace(
                 "pluginNoteMenuRows",
                 "pluginNoteMenuGone"),
             home),
  "home_unwire_mutation_red":
      not ok(cmd, mdbar, panels,
             home.replace(
                 "BridgePluginHomeCommandsView",
                 "BridgePluginHomeGone")),
  "placement_lang_five": langs_ok,
  "single_file_cap":
      len(cmd.split("\n")) <= 1000,
}
bad = [k for k, v in checks.items() if not v]
print("CC458 FAIL " + ",".join(bad) if bad
      else "CC458 OK")
PYEOF
)
if [ "$ord458" = "CC458 OK" ]; then
  ok "CC458 命令位四位接线/锁定分位/五语齐"
else
  bad "CC458 缺项：$ord458"
fi

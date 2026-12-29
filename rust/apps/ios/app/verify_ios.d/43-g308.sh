# verify_ios 分段 43：组 [308]（扩展入口去重+指南分组打磨锁）。
echo "[308] 扩展单入口/指南三组字阶图标对齐（负对照：高级页桥行回潮、指南平铺无组头、图标非 accent 槽回潮即红）"
ord308=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
adv = strip("MomentSettingsAdvanced.swift")
st = strip("MomentSettings.swift")
g = strip("MomentUserGuide.swift")
b = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgeAdvanced.swift")
checks = {
  # 2026-12-26 改判：天气/权限迁入后高级页
  # 双列恢复（advancedTwoColumn 在位属
  # [323]），本锁只守桥行不回潮。
  "single_entry": st.count('"settings.bridge"') == 1
      and "bridgeRow" not in adv
      and "nav.open(.bridge)" not in adv,
  "guide_groups": all(
      f'"guide.g{i}_title"' in g for i in range(1, 4))
      and "SectionHeader(" in g,
  # 287 改判：总览注退役，权限认四格
  # granted 派生+未配对 scopes_none 常驻。
  "overview_dynamic": "permissionGrid" in b
      and '"bridge.scopes_none"' in b
      and "PermGrantCheck(granted: granted)" in b
      and "overview_note" not in b,
  # 指南图标认 iconToken 行槽+tone 本色，
  # 旧 min(f16,24) 手抄尺寸退役。
  "guide_tokens": "T.accentFg" in g
      and ".iconToken(.row, color: entry.tone.color)" in g
      and "min(f16, 24)" not in g
      and "f25" not in g,
}
import json, re
proto = open("MomentBridgeProtocol.swift").read()
names = re.findall(r'^\s+"([a-z_]+)",$', proto, re.M)
for code in ("zh-CN","zh-TW","en-US","ja-JP","ko-KR"):
    pack = json.load(open(
        f"../../web/lang/{code}.json"))
    if any(f"tool.{n}" not in pack for n in names):
        checks[f"tool_labels_{code}"] = False
print(",".join(k for k, v in checks.items() if not v))
PYEOF
) || ord308="python-error"
[ -z "$ord308" ] && ok "CC308 入口去重/指南分组在位" \
  || bad "CC308 缺项：$ord308"

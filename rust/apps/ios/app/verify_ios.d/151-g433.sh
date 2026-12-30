# verify_ios 分段 151：组 [433] 直达
# ui_drive 四工具（用户 2026-12-30 裁定
# A）：清单 69 件三方同集、ui 层门、
# 横幅会话、安全面引擎、插件不可声明。
# 行为模型：门判定全格（ui 未授恒拒、
# 授后安全面恒拒、停止恒拒）。
# 负对照：任一接线腿抽除模型判红。
echo "[433] 直达ui_drive四工具同门（负对照：ui门/横幅/安全面/宿主专属缺失即红）"
ord433=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
proto = code("MomentBridgeProtocol.swift")
sets = code("MomentBridgeToolSets.swift")
tools = code("MomentBridgeTools.swift")
direct = code("MomentBridgeUIDriveTools.swift")
engine = code("MomentBridgeUIDrive.swift")
crypto = code("MomentBridgeCrypto.swift")
relay = open("../../../../bridge/relay/worker.js").read()
TOOLS4 = ["ui_drive_tap", "ui_drive_scroll",
          "ui_drive_input", "ui_drive_compose"]
def decide(ui, safety, stopped):
    if not ui:
        return "scope_denied"
    if stopped:
        return "ui_drive_stopped"
    if safety:
        return "ui_drive_safety_surface"
    return "ok"
cells = [
    (decide(False, False, False), "scope_denied"),
    (decide(False, True, True), "scope_denied"),
    (decide(True, False, True), "ui_drive_stopped"),
    (decide(True, True, False),
     "ui_drive_safety_surface"),
    (decide(True, False, False), "ok"),
]
def legs(proto_s, sets_s, tools_s, direct_s,
         engine_s, crypto_s, relay_s):
    return [
        all(f'"{t}"' in proto_s for t in TOOLS4),
        "static let uiDriveScopeTools" in sets_s
        and all(f'"{t}"' in sets_s for t in TOOLS4),
        "!Self.uiDriveScopeTools.contains(name)"
            in tools_s
        and 'coordinator.scopes.contains("ui")'
            in tools_s
        and "BridgeUIDriveTools.handle(" in tools_s,
        "engine.beginSession(" in direct_s
        and "engine.endSession(id: sessionId)"
            in direct_s
        and "engine.tap(" in direct_s
        and "engine.scroll(" in direct_s
        and "engine.input(" in direct_s
        and "engine.compose(" in direct_s,
        "isSafetySurface" in engine_s
        and "alertPresented()" in engine_s
        and "ui_drive_stopped" in engine_s,
        all(f'"{t}"' in crypto_s.split(
            "hostOnlyTools")[1].split("]")[0]
            for t in TOOLS4),
        all(f'name: "{t}"' in relay_s
            for t in TOOLS4)
        and "UI_SCOPE_TOOLS" in relay_s
        and 'return "ui"' in relay_s,
    ]
srcs = (proto, sets, tools, direct, engine,
        crypto, relay)
full = legs(*srcs)
mutants = []
for i, old in enumerate([
        "ui_drive_tap", "uiDriveScopeTools",
        'coordinator.scopes.contains("ui")',
        "engine.beginSession(", "isSafetySurface",
        "ui_drive_compose", "UI_SCOPE_TOOLS"]):
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
checks = [
    all(a == b for a, b in cells),
    all(full),
    all(not all(legs(*m)) for m in mutants),
    len(open("MomentBridgeUIDriveTools.swift")
        .read().split("\n")) <= 1001,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC433 FAIL " + ",".join(map(str, bad))
      if bad else "CC433 OK")
PYEOF
)
echo "$ord433"
case "$ord433" in *"CC433 OK"*) ;; *) fail=1 ;; esac

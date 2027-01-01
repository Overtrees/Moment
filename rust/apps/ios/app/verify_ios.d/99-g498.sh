# verify_ios 分段 99：组 [498]（岛面开发
# 者面三件）。2027-01-01 用户裁定并行：
# 插件 liveOps 声明段（严校验+live 签名
# 段）、样式 progress/textSize/finish 扩
# 维、live_style_check 三面自检+决策行
# style 读回。负对照：任一面脱钩即红。
echo "[498] 岛面开发者面（负对照：脱钩即红）"
ord498=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
plugin = code("MomentBridgePlugin.swift")
host = code("MomentBridgePluginHost.swift")
attr = code("MomentLiveOpsAttributes.swift")
theme = code("MomentThemeLayout.swift")
widget = code("MomentLiveOpsWidget.swift")
ops = code("MomentLiveOps.swift")
chan = code("MomentLiveStyle.swift")
proto = code("MomentBridgeProtocol.swift")
tools = code("MomentBridgeTools.swift")
crypto = code("MomentBridgeCrypto.swift")

def decl_ok(p, h):
    return all(k in p for k in [
        "struct BridgePluginLiveOpsDecl",
        "plugin liveOps declaration invalid",
        '\\nlive:']) and "liveDecl" in h \
        and "min(calls, liveTotal)" in h

def style_ok(a, t, w):
    return all(k in a for k in [
        "progresses", "textSizes", "finishes",
        '"classic"']) \
        and all(k in t for k in [
            '"progress"', '"textSize"',
            '"finish"']) \
        and "LiveOpProgressLine" in w \
        and "LiveOpProgressMark" in w \
        and "textScale(spec)" in w \
        and 'spec.finish == "pulse"' in w

def check_ok(o, c, pr, to, cr):
    return o.count("style=\\(Self.currentStyle)") == 3 \
        and "func liveStyleAudit" in o \
        and "static func selfCheck" in c \
        and "verdict" in c \
        and '"live_style_check"' in pr \
        and '"live_style_check"' in to \
        and '"live_style_check"' in cr

checks = {
  "decl": decl_ok(plugin, host),
  "style": style_ok(attr, theme, widget),
  "check": check_ok(ops, chan, proto, tools,
                    crypto),
}
mutants = [
  decl_ok(plugin.replace(
      "BridgePluginLiveOpsDecl", "gone"),
      host),
  style_ok(attr.replace('"classic"', '"ring"'),
           theme, widget),
  check_ok(ops, chan.replace("selfCheck",
                             "gone"),
           proto, tools, crypto),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord498" ] && ok "CC498 岛面开发者面在位" \
  || bad "CC498 缺项：$ord498"

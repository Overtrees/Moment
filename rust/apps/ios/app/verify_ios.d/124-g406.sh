# verify_ios 分段 124：组 [406] 扩展子页
# 双列+左滑三钮前景统一（284：后台任务/
# 插件页右栏恒单列、权限空组塌栏、置顶
# 图标黑与锁定删除白不一致）。机制：扩展
# 左窄右宽分栏、子页认容器宽内部分组双
# 列、空态常驻、三钮前景同认 onAccent。
# 负对照：任一面回潮旧形态须红。
echo "[406] 扩展子页双列+三钮前景（负对照：回潮即红）"
ord406=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(t):
    bad = []
    bs = t.get("MomentBridgeSettings.swift", "")
    if "leftWidth: controlContainerW" not in bs:
        bad.append("bridge-not-left-narrow")
    if "BridgeStatusView(containerW: subContainerW)" not in bs:
        bad.append("status-no-container")
    adv = t.get("MomentBridgeAdvanced.swift", "")
    if "SubpageColumnSwitch(twoColumn: dualColumn)" not in adv:
        bad.append("status-not-dual")
    ps = t.get("MomentBridgePluginSettings.swift", "")
    if "containerW: containerW" not in ps:
        bad.append("plugin-dual-innerw")
    pv = t.get("MomentPermissionsView.swift", "")
    if "perm.request_none" not in pv:
        bad.append("perm-empty-not-resident")
    if "&& !requestItems.isEmpty" in pv:
        bad.append("perm-empty-collapses")
    sw = t.get("MomentHomeGridSwipe.swift", "")
    if "T.onWarning" in sw:
        bad.append("pin-fg-black")
    return bad
texts = {p: code(p) for p in glob.glob("*.swift")}
problems = audit(texts)
muts = [
    ("MomentBridgeSettings.swift",
     "leftWidth: controlContainerW", "leftWidth: nil"),
    ("MomentBridgeAdvanced.swift",
     "SubpageColumnSwitch(twoColumn: dualColumn)",
     "SubpageColumnSwitch(twoColumn: false)"),
    ("MomentPermissionsView.swift",
     "perm.request_none", "perm.in_use_none"),
    ("MomentHomeGridSwipe.swift",
     "color: T.iconWarn,", "color: T.iconWarn, fg: T.onWarning,"),
]
for f, a, b in muts:
    mut = dict(texts)
    mut[f] = mut[f].replace(a, b, 1)
    if not audit(mut):
        problems.append("mutant-not-red:" + f)
print("406 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord406" = "406 OK" ]; then
  ok "406 扩展子页双列+三钮前景在位（负对照变异红）"
else
  bad "406 双列锁未过：$ord406"
fi

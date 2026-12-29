# verify_ios 分段 124：组 [406] 扩展子页
# 列形态恢复 283+左滑三钮前景统一
# （285 用户裁定：撤 284 容器谓词+左
# 1/3 右 2/3，后台任务/插件恢复等宽
# 分栏列形态；三钮前景同认 onAccent
# 保留）。负对照：284 形态回潮须红。
echo "[406] 扩展子页283列形态+三钮前景（负对照：284形态回潮即红）"
ord406=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(t):
    bad = []
    bs = t.get("MomentBridgeSettings.swift", "")
    if "splitColumnWidth" not in bs:
        bad.append("bridge-not-equal-split")
    if "leftWidth: controlContainerW" in bs:
        bad.append("bridge-left-narrow-284")
    # 287 分档改判：后台/插件认实际容器
    # W/H ExtensionTier，284 等宽分栏保留。
    if "statusGroup(embedded:" not in bs:
        bad.append("status-container-not-tier")
    adv = t.get("MomentBridgeAdvanced.swift", "")
    if "ExtensionTier(containerW: containerW" not in adv:
        bad.append("status-dual-not-tier")
    ps = t.get("MomentBridgePluginSettings.swift", "")
    if "ExtensionTier(containerW: containerW" not in ps \
            or "featureTwoColumn" not in ps:
        bad.append("plugin-dual-not-tier")
    pv = t.get("MomentPermissionsView.swift", "")
    if "&& !requestItems.isEmpty" not in pv:
        bad.append("perm-not-283")
    if "perm.request_none" in pv:
        bad.append("perm-empty-resident-284")
    sw = t.get("MomentHomeGridSwipe.swift", "")
    if "T.onWarning" in sw:
        bad.append("pin-fg-black")
    return bad
texts = {p: code(p) for p in glob.glob("*.swift")}
problems = audit(texts)
muts = [
    ("MomentBridgeSettings.swift",
     "splitColumnWidth", "leftWidth: controlContainerW"),
    ("MomentBridgePluginSettings.swift",
     "featureTwoColumn", "true"),
    ("MomentPermissionsView.swift",
     "&& !requestItems.isEmpty", ""),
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
  ok "406 扩展子页283列形态+三钮前景在位（负对照变异红）"
else
  bad "406 列形态锁未过：$ord406"
fi

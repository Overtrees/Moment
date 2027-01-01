# verify_ios 分段 99：组 [510] appex 入口
# 符号根治+指南全项打通（2027-01-01
# Lychee 判别 v10 真机实测）：手工链接
# -Wl,-e,_NSExtensionMain 且构建期认
# LC_MAIN 入口地址与符号值全等（不认旗
# 文本）、显示名 Moment 可搜、主
# entitlements 无 iCloud 容器键（CK init
# 崩面）、App Group 快照单源（appex 禁
# 读 ubiquity KV、主 App KV 只同步样式
# 串）、DynamicIsland 四槽位+compact/
# minimal 齐、锁屏底色淡染非不透明黑、
# 主 Info.plist NSSupportsLiveActivities、
# App Intents 元数据生成入包。负对照：
# 任一回潮即红。
echo "[510] appex入口符号+指南全项（负对照：回潮即红）"
ord510=$(python3 - <<'PYEOF'
import plistlib
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//")
        and not ln.lstrip().startswith("#"))
widget = code("MomentLiveOpsWidget.swift")
style = code("MomentLiveStyle.swift")
attrs = code("MomentLiveOpsAttributes.swift")
tail = code("build-app2.d/10-tail.sh")
info = plistlib.load(open(
    "MomentLiveOpsWidget-Info.plist", "rb"))
main_ent = plistlib.load(open(
    "Moment.entitlements", "rb"))

def entry_ok(t):
    seg = t[t.find("BUNDLE_WIDGET_EXT=1"):]
    return "-Wl,-e,_NSExtensionMain" in seg \
        and "LC_MAIN" in seg \
        and "_NSExtensionMain symbol absent" in seg \
        and "entry_addr == want" in seg

def info_ok(d):
    return d.get("CFBundleDisplayName") == "Moment" \
        and d.get("CFBundlePackageType") == "XPC!" \
        and d.get("CFBundleIdentifier") == \
            "app.tiger4240.lychee1720.liveops" \
        and d.get("NSExtension", {}).get(
            "NSExtensionPointIdentifier") == \
            "com.apple.widgetkit-extension" \
        and "NSExtensionPrincipalClass" not in str(d)

def ent_ok(d):
    return "com.apple.developer.icloud-container-identifiers" not in d \
        and "com.apple.developer.icloud-container-environment" not in d \
        and "com.apple.developer.ubiquity-kvstore-identifier" in d \
        and "group.3d0bda2f1ae77f4b.1" in d.get(
            "com.apple.security.application-groups", [])

def snapshot_ok(w, s, a):
    return "WidgetSnapshotStore" in a \
        and "group.3d0bda2f1ae77f4b.1" in a \
        and "NSUbiquitousKeyValueStore" not in w \
        and "writeWidgetSnapshot" in s \
        and "NSUbiquitousKeyValueStore" in s \
        and "LiveStyleKVSync" in s

def island_ok(w):
    return all(x in w for x in [
        "DynamicIslandExpandedRegion(.leading)",
        "DynamicIslandExpandedRegion(.center)",
        "DynamicIslandExpandedRegion(.trailing)",
        "DynamicIslandExpandedRegion(.bottom)",
        "compactLeading:", "compactTrailing:",
        "minimal:"]) \
        and "activityBackgroundTint(.black)" not in w

def host_ok(t):
    return "NSSupportsLiveActivities" in t \
        and "appintentsmetadataprocessor.py" in t \
        and "Metadata.appintents" in t

checks = {
  "entry": entry_ok(tail),
  "info": info_ok(info),
  "ent": ent_ok(main_ent),
  "snapshot": snapshot_ok(widget, style, attrs),
  "island": island_ok(widget),
  "host": host_ok(tail),
}
mutants = [
  entry_ok(tail.replace(
      "-Wl,-e,_NSExtensionMain", "", 1)),
  info_ok({**info, "CFBundleDisplayName": "MomentLiveOps"}),
  ent_ok({**main_ent,
      "com.apple.developer.icloud-container-identifiers": ["x"]}),
  snapshot_ok(widget + "\nNSUbiquitousKeyValueStore.default",
              style, attrs),
  island_ok(widget.replace(
      "DynamicIslandExpandedRegion(.bottom)",
      "DynamicIslandExpandedRegion(.center)", 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord510" ] && ok "CC510 appex入口符号+指南全项在位" \
  || bad "CC510 缺项：$ord510"

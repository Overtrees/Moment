# verify_ios 分段 99：组 [506] 316 判别包
# appex 对齐探针 LycheeProbeExt 已证形态
# （2027-01-01 用户探针图实证权限/签名侧
# 排除、裁定按探针形态整替）：Bundle 顺序
# Home 在前、families 小/中/大三档
# （2027-01-02 骨架裁定改判，316 判别期
# 只 small/medium 退役）、
# Provider 认 App Group 快照（入口符号根治
# 后恢复，2027-01-01 指南）、Info.plist 极简 10 键、
# entitlements 身份两键+AppGroups/keychain
# 4 键集（319 appex 被签名剥离后恢复，
# B34-4 同锁）、
# 链接无 -fapplication-extension 且显式
# ActivityKit/CloudKit；appex 优化档与符号
# 面已撤判别变量（2027-01-01 体积清理：
# 根因定为入口符号，与 -Onone/不 strip 无
# 关，恢复 -Osize 同主 App + strip-all）。
# 负对照：任一差异回潮（Live 在前/
# accessory 族/large 缺档/Provider 零依赖或读钥匙串/
# 四要件键/-Onone/不 strip/链接旗）即红。
echo "[506] appex探针形态整替（负对照：差异回潮即红）"
ord506=$(python3 - <<'PYEOF'
import plistlib
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//")
        and not ln.lstrip().startswith("#"))
widget = code("MomentLiveOpsWidget.swift")
home = code("MomentHomeWidgets.swift")
tail = code("build-app2.d/10-tail.sh")
info = plistlib.load(open(
    "MomentLiveOpsWidget-Info.plist", "rb"))
ent = plistlib.load(open(
    "MomentLiveOpsWidget.entitlements", "rb"))

def order_ok(w):
    b = w[w.find("MomentLiveOpsWidgetBundle"):]
    kinds = ["MomentRecentWidget()",
        "MomentPinnedWidget()",
        "MomentTodoWidget()",
        "MomentWeatherWidget()"]
    pos = [b.find(k) for k in kinds]
    return all(x >= 0 for x in pos) \
        and pos == sorted(pos) \
        and pos[-1] < b.find("MomentLiveOpsWidget()")

def families_ok(w):
    seg = w[w.find(".supportedFamilies"):]
    seg = seg[:seg.find("])") + 2]
    # 2027-01-02 优化改判：锁屏 accessory
    # 三档声明（呈现代码在位、用户敲定），
    # 316 判别期无 accessory 口径退役。
    return ".systemSmall" in seg \
        and ".systemMedium" in seg \
        and ".systemLarge" in seg \
        and ".accessoryCircular" in seg \
        and ".accessoryRectangular" in seg \
        and ".accessoryInline" in seg

def provider_ok(w):
    seg = w[w.find("struct MomentHomeProvider"):]
    seg = seg[:seg.find("\n}\n")]
    return "homeEntry(kind)" in seg \
        and "FromKeychain" not in w \
        and "WidgetSnapshotStore.read" in w \
        and "NSUbiquitousKeyValueStore" not in w

def info_ok(d):
    return len(d) == 10 and all(k not in d for k in [
        "MinimumOSVersion",
        "CFBundleSupportedPlatforms",
        "UIDeviceFamily", "LSRequiresIPhoneOS"])

def ent_ok(d):
    # 319 改判注血统：探针 2 键集在 319
    # 装机后 appex=absent（签名通道剥离，
    # 包内与 318 仅版本号差），恢复
    # application-identifier/team 身份两键
    # 与主 App 同形态，4 键精确集。
    return set(d) == {
        "application-identifier",
        "com.apple.developer.team-identifier",
        "com.apple.security.application-groups",
        "keychain-access-groups"} \
        and d["application-identifier"] == \
            "ZP7KP7TN22.app.tiger4240.lychee1720.liveops" \
        and d["com.apple.developer.team-identifier"] \
            == "ZP7KP7TN22" \
        and d["com.apple.security.application-groups"] \
            == ["group.3d0bda2f1ae77f4b.1"] \
        and d["keychain-access-groups"] == [
            "ZP7KP7TN22.app.tiger4240.lychee1720"]

def build_ok(t):
    seg = t[t.find("BUNDLE_WIDGET_EXT=1"):]
    return 'WCOMMON="$COMMON"' in seg \
        and "-Onone" not in seg \
        and "-fapplication-extension" not in seg \
        and "-framework ActivityKit" in seg \
        and "-framework CloudKit" in seg \
        and seg.count("--strip-all") == 1 \
        and 'appex_plist["MinimumOSVersion"]' not in seg

checks = {
  "order": order_ok(widget),
  "families": families_ok(home),
  "provider": provider_ok(home),
  "info": info_ok(info),
  "ent": ent_ok(ent),
  "build": build_ok(tail),
}
mutants = [
  families_ok(home.replace(
      ".accessoryInline])", "])", 1)),
  provider_ok(home.replace(
      "homeEntry(kind)", "MomentHomeEntry(date: Date())")),
  build_ok(tail.replace(
      "-framework CloudKit",
      "-framework CloudKit -fapplication-extension", 1)),
  build_ok(tail.replace(
      'WCOMMON="$COMMON"',
      'WCOMMON="${COMMON/-Osize/-Onone}"', 1)),
  build_ok(tail.replace("--strip-all", "--strip-none", 1)),
  info_ok({**info, "MinimumOSVersion": "17.0"}),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord506" ] && ok "CC506 appex探针形态整替在位" \
  || bad "CC506 缺项：$ord506"

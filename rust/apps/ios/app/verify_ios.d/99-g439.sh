# verify_ios 分段 99：组 [439] 权限卡 D 方案
# （2026-12-30 用户敲定：2×2 格只留圆勾表
# 状态、无状态词、斜杠徽章删、除外改名下
# 小字、调整钮并底行右端、格内图标调小）。
# 负对照：徽章/状态词/顶行调整钮回潮即红；
# 旧形态合成串自检必红。插件详情面徽章
# 不在本格。
echo "[439] 权限卡D方案（负对照：徽章/状态词回潮即红）"
ord439=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
src = code("MomentBridgeSettings.swift")
icons = code("MomentIcons.swift")
badge = icons[icons.index("struct PermGrantCheck"):
              icons.index("struct PermExclusionBadge")]
web = open("../../web/plugin-host/panel.js").read()
cap = web[web.index("const capCheck"):
          web.index("const capExclusion")]
# 只认 permissionGrid..permCell 段
seg = src[src.index("var permissionGrid"):
          src.index("var pluginSection")]
def judge(seg):
    return {
      "no_badge": "PermExclusionBadge" not in seg,
      "check_only": "PermGrantCheck" in seg,
      "no_status_word": "bridge.scope_on" not in seg
          and "bridge.scope_off" not in seg,
      # 2027-01-01 去描述改判：除外说明只在
      # 调整 sheet，四格无描述文案键。
      "no_exclusion_text":
          "bridge.exclusion_locked" not in seg
          and "bridge.exclusion_confirm" not in seg,
      "adjust_bottom": seg.index("CrossLinkLine")
          < seg.index("bridge.permission_adjust"),
      # 2027-01-01 改判：图标/标题/圆勾统一
      # 18 同水平线、格间 10、格高 48。
      "icon_small": "size: 18" in seg
          and "size: 22" not in seg
          and "size: f18" in seg
          and "alignment: .center" in seg,
      "tight_gap": "minHeight: 48" in seg
          and "minHeight: 56" not in seg
          and "spacing: 10) {" in seg,
      # B 实心小徽章：18 实心绿+白勾，
      # 未授灰空心；双端同几何，旧 20/24 回潮红
      "badge_solid": "frame(width: 18, height: 18)"
          in badge and "T.success" in badge
          and "T.onAccent" in badge
          and "capsuleTintOpacity" not in badge
          and "width: 20" not in badge
          and "width: 24" not in badge,
      "badge_hollow": "strokeBorder" in badge
          and "T.textSecondary" in badge,
      "badge_web": 'width="18" height="18"' in cap
          and 'r="12"' in cap
          and "var(--color-white)" in cap
          and "color-mix" not in cap
          and 'width="20"' not in cap
          and 'width="24"' not in cap,
    }
now = judge(seg)
old = judge(seg + " PermExclusionBadge size: 22 minHeight: 56"
    " bridge.exclusion_locked bridge.exclusion_confirm"
    " bridge.scope_on bridge.scope_off")
# 旧徽章形态（24 淡绿底绿勾）合成串必红
old_badge = ("frame(width: 20, height: 20) "
    "T.success.opacity(T.capsuleTintOpacity)")
old_cap = 'width="20" height="20" color-mix(in srgb'
neg_badge = not (
    "frame(width: 18, height: 18)" in old_badge
    and "capsuleTintOpacity" not in old_badge)
neg_cap = not ('width="18" height="18"' in old_cap
    and "color-mix" not in old_cap)
bad = [k for k, v in now.items() if not v]
neg = (old["no_badge"] or old["icon_small"]
    or old["no_status_word"] or old["tight_gap"]
    or old["no_exclusion_text"]
    or not neg_badge or not neg_cap)
print("BAD" if bad or neg else "OK", bad)
PYEOF
)
echo "  $ord439"
case "$ord439" in OK*) ;; *) FAIL=1;; esac

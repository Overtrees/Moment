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
# 只认 permissionGrid..permCell 段
seg = src[src.index("var permissionGrid"):
          src.index("var pluginSection")]
def judge(seg):
    return {
      "no_badge": "PermExclusionBadge" not in seg,
      "check_only": "PermGrantCheck" in seg,
      "no_status_word": "bridge.scope_on" not in seg
          and "bridge.scope_off" not in seg,
      "exclusion_text":
          "bridge.exclusion_locked" in seg
          and "bridge.exclusion_confirm" in seg,
      "adjust_bottom": seg.index("CrossLinkLine")
          < seg.index("bridge.permission_adjust"),
      "icon_small": "size: 28" in seg
          and "size: 34" not in seg,
      "tight_gap": "minHeight: 56" in seg
          and "minHeight: 64" not in seg,
    }
now = judge(seg)
old = judge(seg + " PermExclusionBadge size: 34 minHeight: 64"
    " bridge.scope_on bridge.scope_off")
bad = [k for k, v in now.items() if not v]
neg = (old["no_badge"] or old["icon_small"]
    or old["no_status_word"] or old["tight_gap"])
print("BAD" if bad or neg else "OK", bad)
PYEOF
)
echo "  $ord439"
case "$ord439" in OK*) ;; *) FAIL=1;; esac

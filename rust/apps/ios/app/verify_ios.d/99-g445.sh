# verify_ios 分段 99：组 [445] 来源角标
# 胶囊可读性（2026-12-31 真机判读）：宽随
# 来源文本自适应不撑满、前景恒白、深玻璃
# 底 0.55+描边，亮/暗封面对比恒定。负
# 对照：旧形态（Spacer 撑满/次级色/0.45
# 底）合成串必红。
echo "[445] 来源角标胶囊自适应可读（负对照：撑满/次级色/浅底即红）"
ord445=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
card = read("MomentCardBlockView.swift")
settings = read("MomentCardStyleSettings.swift")
css = read("../../web/styles/editor.css")
core = read("../../../crates/core/src/card_layout.rs")

def badge_block(src):
    i = src.find("private var sourceBadge")
    j = src.find("private var sourceRow", i)
    return src[i:j] if 0 <= i < j else ""

def judge(card, settings, css, core):
    b = badge_block(card)
    return {
      "ios_badge_adaptive": bool(b)
          and "Spacer" not in b
          and "fixedSize(horizontal: true" in b
          and "sourceBadge" in card.split(
              "private var sourceBadge")[0],
      "ios_badge_readable": ".white" in b
          and "opacity(0.55)" in b
          and "textSecondary" not in b
          and "opacity(0.45)" not in card
          and "opacity(0.45)" not in settings,
      "web_badge_adaptive_readable":
          "width: fit-content" in css
          and "background: rgba(0,0,0,.55)" in css
          and "rgba(0,0,0,.45)" not in css,
      "export_badge_adaptive_readable":
          "width:fit-content" in core
          and "background:rgba(0,0,0,.55)" in core
          and "rgba(0,0,0,.45)" not in core,
    }

checks = judge(card, settings, css, core)
# 负对照：旧形态合成串（Spacer+次级色+0.45）
old_card = card.replace(
    "fixedSize(horizontal: true, vertical: false)",
    "Spacer(minLength: 0)").replace(
    "opacity(0.55)", "opacity(0.45)")
old_css = css.replace(
    "width: fit-content; ", "").replace(
    "rgba(0,0,0,.55)", "rgba(0,0,0,.45)")
neg = judge(old_card, settings, old_css, core)
checks["neg_old_form_red"] = not all(neg.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord445" != "OK" ]; then
  echo "  FAIL [445] $ord445"; fail=1
fi

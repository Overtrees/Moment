# verify_ios 分段 99：组 [445] 来源角标
# 胶囊可读性（2026-12-31 真机判读）：宽随
# 来源文本自适应不撑满、前景恒白、深玻璃
# 底 0.55+描边，亮/暗封面对比恒定。负
# 对照：旧形态（Spacer 撑满/次级色/0.45
# 底）合成串必红。内距令牌三面同值：
# 定高24=内容行14+上下各5、左右各10、
# 图标定宽14居中、间距4；旧内距必红。
echo "[445] 来源角标胶囊自适应可读+内距协调（负对照：撑满/次级色/浅底/旧内距即红）"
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
      "ios_badge_inset": "HStack(spacing: 4)" in b
          and "frame(width: 14, height: 14)" in b
          and "frame(height: 14)" in b
          and "padding(.horizontal, 10)" in b
          and "padding(.vertical, 5)" in b
          and "padding(.horizontal, 10)" in settings
          and "padding(.vertical, 5)" in settings,
      "web_badge_inset":
          "height: 24px" in css
          and "gap: 4px; padding: 5px 10px" in css
          and "line-height: 14px" in css
          and "padding: 4px 8px" not in css.split(
              "lkc-source-badge .lkc-source {")[1]
              .split("}")[0],
      "export_badge_inset":
          "height:24px" in core
          and "gap:4px" in core
          and "padding:5px 10px" in core
          and "line-height:14px" in core,
    }

checks = judge(card, settings, css, core)
# 负对照：旧形态合成串（Spacer+次级色+0.45）
old_card = card.replace(
    "fixedSize(horizontal: true, vertical: false)",
    "Spacer(minLength: 0)").replace(
    "opacity(0.55)", "opacity(0.45)")
old_card = old_card.replace(
    "padding(.horizontal, 10)",
    "padding(.horizontal, 8)").replace(
    "padding(.vertical, 5)",
    "padding(.vertical, 4)")
old_css = css.replace(
    "width: fit-content; ", "").replace(
    "rgba(0,0,0,.55)", "rgba(0,0,0,.45)").replace(
    "padding: 5px 10px", "padding: 4px 8px")
neg = judge(old_card, settings, old_css, core)
checks["neg_old_form_red"] = not all(neg.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord445" != "OK" ]; then
  echo "  FAIL [445] $ord445"; fail=1
fi

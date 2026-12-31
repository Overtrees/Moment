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
webjs = read("../../web/plugin-host/card-style.js")

def badge_block(src):
    i = src.find("private func sourceBadge")
    j = src.find("private var sourceRow", i)
    return src[i:j] if 0 <= i < j else ""

def judge(card, settings, css, core, webjs):
    b = badge_block(card)
    return {
      "ios_badge_adaptive": bool(b)
          and "Spacer" not in b
          and "truncationMode(.tail)" in b
          and "maxWidth: maxWidth" in b
          and "sourceBadge(" in card.split(
              "private func sourceBadge")[0],
      # 小封面紧凑档：纯文本（图标/圆点
      # 只在非紧凑出现）、左右7/上下4、
      # 预览宽上限避让圆徽章、顶距4。
      "ios_small_compact": "if !compact" in b
          and "compact ? 7 : 10" in b
          and "compact ? 4 : 5" in b
          and "if !small" in settings
          and "small ? 7 : 10" in settings
          and "geo.size.width - 8" in settings
          and "disc - 30" in settings
          and "padding(small ? 4 : 8)" in settings
          and "truncationMode(.tail)" in settings,
      "web_small_compact":
          "white-space:nowrap" in webjs
          and "calc(100% - 8px)" in webjs
          and "rgba(0,0,0,.45)" not in webjs
          and "lkc-layout-row.lkc-source-badge"
              " .lkc-source { top: calc" in css
          and "max-width: 80px; height: 22px;"
              " padding: 4px 7px" in css,
      "export_small_compact":
          "lkc-layout-row.lkc-source-badge"
              " .lkc-source{top:22px;left:22px;"
              "max-width:80px;height:22px;"
              "padding:4px 7px}" in core,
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
          and "compact ? 7 : 10" in b
          and "compact ? 4 : 5" in b
          and "small ? 7 : 10" in settings
          and "small ? 4 : 5" in settings,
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

checks = judge(card, settings, css, core, webjs)
# 负对照：旧形态合成串（小封面全形无紧凑
# 档+0.45 底+旧内距）必红。
old_card = card.replace(
    "if !compact", "if true").replace(
    "opacity(0.55)", "opacity(0.45)")
old_card = old_card.replace(
    "compact ? 7 : 10", "8").replace(
    "compact ? 4 : 5", "4")
old_settings = settings.replace(
    "if !small", "if true").replace(
    "padding(small ? 4 : 8)",
    "padding(small ? 6 : 8)")
old_css = css.replace(
    "width: fit-content; ", "").replace(
    "rgba(0,0,0,.55)", "rgba(0,0,0,.45)").replace(
    "padding: 5px 10px", "padding: 4px 8px")
old_js = webjs.replace(
    "white-space:nowrap", "").replace(
    "rgba(0,0,0,.55)", "rgba(0,0,0,.45)")
neg = judge(old_card, old_settings, old_css,
            core, old_js)
checks["neg_old_form_red"] = not all(neg.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord445" != "OK" ]; then
  echo "  FAIL [445] $ord445"; fail=1
fi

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
layout = read("MomentCardLayout.swift")
core = read("MomentCardStyleCore.swift")
css = read("../../web/styles/editor.css")
core_rs = read("../../../crates/core/src/card_layout.rs")
webjs = read("../../web/plugin-host/card-style.js")

# 改判血统（2026-12-31 v2 几何单点）：
# 胶囊实现随共用组件迁 MomentCardLayout，
# 形态/内距/避让认 Core 几何派生，正文与
# 预览两面同认 CardCoverOverlayView，
# 不再各持一份 sourceBadge/预览自绘。
def badge_block(src):
    i = src.find("struct CardSourceBadgeView")
    j = src.find("struct CardCoverOverlayView", i)
    return src[i:j] if 0 <= i < j else ""

def judge(card, settings, css, core_rs, webjs,
          layout, core):
    b = badge_block(layout)
    return {
      "ios_badge_adaptive": bool(b)
          and "Spacer" not in b
          and "truncationMode(.tail)" in b
          and "badgeMaxWidth(" in b
          and "CardCoverOverlayView(" in card
          and "CardCoverOverlayView(" in settings,
      # 小封面紧凑档：封顶 compact 隐图标
      # 圆点、左右7/上下4、宽上限避让圆
      # 徽章（几何 badgeLeadingInset 右移）。
      "ios_small_compact":
          "func badgeStyle(coverWidth" in core
          and 'return "compact"' in core
          and "func badgeShowsIcon" in core
          and "badgeShowsIcon(" in b
          and "func badgeLeadingInset" in core
          and "func badgeMaxWidth" in core
          and "truncationMode(.tail)" in b,
      "web_small_compact":
          "white-space:nowrap" in webjs
          and "calc(100% - 8px)" in webjs
          and "rgba(0,0,0,.45)" not in webjs
          and "lkc-layout-row.lkc-source-badge"
              " .lkc-source { top: calc" in css
          and "max-width: 80px; height: 22px;"
              " padding: 4px 7px" in css,
      # 改判血统（2026-12-31 导出变体三面同账）：
      # row 胶囊落位认 density padH+8（经典
      # compact 18），旧固定 22 退役。
      # 改判血统（2026-12-31 经典 PDF 几何
      # 比例制，锁476）：导出胶囊几何 cqw
      # （值/393），393 逐值同旧 px。
      "export_small_compact":
          "lkc-layout-row.lkc-source-badge"
              " .lkc-source{top:calc(var(--cl-padh)"
              " + 2.0356cqw);left:calc(var(--cl-padh)"
              " + 2.0356cqw);max-width:20.3562cqw;"
              "height:5.5980cqw;"
              "padding:1.0178cqw 1.7812cqw}" in core_rs,
      "ios_badge_readable": ".white" in b
          and "opacity(0.55)" in b
          and "textSecondary" not in b
          and "opacity(0.45)" not in card
          and "opacity(0.45)" not in settings
          and "opacity(0.45)" not in layout,
      "web_badge_adaptive_readable":
          "width: fit-content" in css
          and "background: rgba(0,0,0,.55)" in css
          and "rgba(0,0,0,.45)" not in css,
      "export_badge_adaptive_readable":
          "width:fit-content" in core_rs
          and "background:rgba(0,0,0,.55)" in core_rs
          and "rgba(0,0,0,.45)" not in core_rs,
      "ios_badge_inset": "HStack(spacing: 4)" in b
          and "frame(width: 14, height: 14)" in b
          and "frame(height: 14)" in b
          and 'style == "compact" ? 7 : 10' in core
          and 'style == "compact" ? 22 : 24' in core
          and 'style == "compact" ? 4 : 5' in b,
      "web_badge_inset":
          "height: 24px" in css
          and "gap: 4px; padding: 5px 10px" in css
          and "line-height: 14px" in css
          and "padding: 4px 8px" not in css.split(
              "lkc-source-badge .lkc-source {")[1]
              .split("}")[0],
      "export_badge_inset":
          "height:6.1069cqw" in core_rs
          and "gap:1.0178cqw" in core_rs
          and "padding:1.2723cqw 2.5445cqw" in core_rs
          and "line-height:3.5623cqw" in core_rs,
    }

checks = judge(card, settings, css, core_rs, webjs, layout, core)
# 负对照：旧形态合成串（小封面全形无紧凑
# 档+0.45 底+旧内距）必红。
old_layout = layout.replace(
    "badgeShowsIcon(", "gone(").replace(
    "opacity(0.55)", "opacity(0.45)")
old_core = core.replace(
    'style == "compact" ? 7 : 10', "8").replace(
    "func badgeLeadingInset", "func gone")
old_css = css.replace(
    "width: fit-content; ", "").replace(
    "rgba(0,0,0,.55)", "rgba(0,0,0,.45)").replace(
    "padding: 5px 10px", "padding: 4px 8px")
old_js = webjs.replace(
    "white-space:nowrap", "").replace(
    "rgba(0,0,0,.55)", "rgba(0,0,0,.45)")
neg = judge(card, settings, old_css,
            core_rs, old_js, old_layout, old_core)
checks["neg_old_form_red"] = not all(neg.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord445" != "OK" ]; then
  echo "  FAIL [445] $ord445"; fail=1
fi

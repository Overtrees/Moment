# verify_ios 分段 99：组 [459] 卡片样式
# 主钮禁用态可读性（2026-12-31 真机图：
# 「设为当前样式」浅蓝底白字看不清）。
# 定因：整钮 opacity 0.45 把蓝底白字一起
# 洗淡，浅色对比约 1.63:1、深色约
# 2.09:1；Web 内联 .45 与全局 disabled
# .45 叠乘更甚。根治：禁用态认令牌色对
# （fillAccent18 底 + glassLabelAccent 字，
# Web --fill-accent-18/--glass-label-accent
# 同值），不整钮透明。负对照：任一端回
# opacity 洗淡/抽禁用色对必红；对比度
# 认令牌单源实算（卡面浅白/深 #202024），
# 不抄期望色值。
echo "[459] 卡片样式主钮禁用态可读（负对照：opacity洗淡/抽色对即红）"
ord459=$(python3 - <<'PYEOF'
import re

def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
view = code("MomentCardStyleSettings.swift")
tokens = code("MomentTokens.swift")
panel = code("../../web/plugin-host/panel.js")
css = open("../../web/styles/tokens.css").read()

def lum(rgb):
    def f(c):
        c /= 255
        return c / 12.92 if c <= 0.03928 \
            else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = [f(x) for x in rgb]
    return .2126 * r + .7152 * g + .0722 * b

def contrast(a, b):
    l1, l2 = lum(a), lum(b)
    return (max(l1, l2) + .05) / (min(l1, l2) + .05)

def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i+2], 16) for i in (0, 2, 4))

def mix(fg, alpha, bg):
    return tuple(fg[i] * alpha + bg[i] * (1 - alpha)
                 for i in range(3))

def judge(view, panel):
    # 主钮段：iOS 认 set-current 标识前段，
    # Web 认 data-card-style-set 段
    ios_seg = view.split(
        "moment.card-style.set-current")[0][-900:]
    web_seg = panel.split(
        "data-card-style-set")[1][:700] \
        if "data-card-style-set" in panel else ""
    return {
      "ios_disabled_pair":
          "T.glassLabelAccent" in ios_seg
          and "T.fillAccent18" in ios_seg
          and "primaryDisabled" in ios_seg,
      "ios_no_fade": ".opacity(primaryDisabled" not in view
          and "0.45" not in ios_seg,
      "web_disabled_pair":
          "--fill-accent-18" in web_seg
          and "--glass-label-accent" in web_seg
          and "primaryDisabled" in web_seg,
      # 内联 opacity:1 压全局 disabled .45，
      # 防叠乘洗淡
      "web_no_fade": '".45"' not in web_seg
          and "opacity:1" in web_seg,
    }

checks = judge(view, panel)
# 对比度实算：令牌单源解析
m = re.search(r"glassLabelAccent: Color \{\s*"
              r"dyn\(0x([0-9A-Fa-f]+), 0x([0-9A-Fa-f]+)\)",
              tokens)
a = re.search(r"fillAccent18: Color \{\s*"
              r"dynA\(0x([0-9A-Fa-f]+), ([\d.]+),",
              tokens)
web_fg = re.findall(r"--glass-label-accent: (#[0-9a-f]+);",
                    css)
web_bg = re.search(r"--fill-accent-18: rgba\("
                   r"(\d+), (\d+), (\d+), ([\d.]+)\)", css)
if m and a and len(web_fg) >= 2 and web_bg:
    alpha = float(a.group(2))
    accent = hexrgb(a.group(1))
    light_bg = mix(accent, alpha, (255, 255, 255))
    dark_bg = mix(accent, alpha, hexrgb("202024"))
    checks["contrast_light_aa"] = contrast(
        hexrgb(m.group(1)), light_bg) >= 4.5
    checks["contrast_dark_aa"] = contrast(
        hexrgb(m.group(2)), dark_bg) >= 4.5
    # Web 令牌与 iOS 同值对账
    checks["web_tokens_same"] = (
        web_fg[0].lower() == "#" + m.group(1).lower()
        and web_fg[1].lower() == "#" + m.group(2).lower()
        and abs(float(web_bg.group(4)) - alpha) < 1e-9)
else:
    checks["contrast_light_aa"] = False
    checks["contrast_dark_aa"] = False
    checks["web_tokens_same"] = False
mutants = [
    (view.replace("T.glassLabelAccent", "T.onAccent"),
     panel),
    (view.replace("T.fillAccent18", "T.switchOn"),
     panel),
    (view + "\n.opacity(primaryDisabled ? 0.45 : 1)",
     panel),
    (view, panel.replace("--glass-label-accent",
                         "--color-white")),
    (view, panel.replace("opacity:1",
                         'opacity:${primaryDisabled ? ".45" : "1"}')),
]
checks["neg_mutants_red"] = all(
    not all(judge(v, p).values()) for v, p in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord459" ] && ok "CC459 禁用态色对双端接线+对比AA" \
  || bad "CC459 缺项：$ord459"

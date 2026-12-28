# verify_ios 分段 118：组 [400] 首页左滑
# 三钮缩小去文字图标居中+置顶图标实心族
# （线 I，2026-12-28 横屏真机图裁定）。
# 锁行为：钮径令牌双端单源同公式、钳顶
# 低于旧 66 且下限保触摸目标、三钮竖排
# 总高不溢方卡、图标占比升档居中、可见
# 文字节点零残留而五语键转 a11y 保留、
# 置顶/锁定/删除同实心族。负对照：旧钳
# /旧图标比/文字节点/描边图标任一回潮
# 即红（变异自检在锁内实跑）。
echo "[400] 左滑三钮缩小去文字图标居中+实心族（负对照：旧钳66/文字节点/描边pin回潮即红）"
ord400=$(python3 - <<'PYEOF'
import glob, json, re

def code(p):
    return "\n".join(
        ln for ln in open(p, encoding="utf-8").read().split("\n")
        if not ln.lstrip().startswith("//"))

grid = code("MomentHomeGridSwipe.swift")
multi = code("MomentHomeMultiSelect.swift")
icons = code("MomentIcons.swift")
web_list = open("../../web/src/list.rs", encoding="utf-8").read()
web_css = open("../../web/styles/base.css", encoding="utf-8").read()
web_icons = open("../../web/src/icons.rs", encoding="utf-8").read()

def seg(s, a, b):
    i = s.find(a); j = s.find(b, i + 1) if i >= 0 else -1
    return s[i:j] if 0 <= i < j else ""

def audit(g, m, ic, wl, css, wi):
    """返回问题清单；空=过。变异负对照复用本函数。"""
    bad = []
    # 钮径令牌单源：iOS 公式解析，Web CSS/Rust 量测逐值同账
    mi = re.search(r"min\((\d+), max\((\d+), cardW \* (0\.\d+)\)\)", g)
    if not mi:
        return ["ios-formula-missing"]
    hi, lo, pct = int(mi.group(1)), int(mi.group(2)), float(mi.group(3))
    if lo < 44:
        bad.append("touch-target")
    if hi >= 66:
        bad.append("not-shrunk")
    css_m = re.search(
        r"--swipe-d: clamp\((\d+)px, (\d+)cqw, (\d+)px\)", css)
    if not css_m or (int(css_m.group(1)), int(css_m.group(3))) != (lo, hi) \
            or abs(int(css_m.group(2)) / 100 - pct) > 1e-9:
        bad.append("web-css-token-drift")
    if f"Math.min({hi},Math.max({lo},r.width*{pct:g}))" not in wl:
        bad.append("web-measure-drift")
    # 几何行为：各形态卡宽样本下三钮竖排总高不溢方卡、
    # 揭示宽占卡宽比低于旧口径上限、图标占比升档
    ir = re.search(r"iconSize: CGFloat \{ diameter \* (0\.\d+) \}", g)
    if not ir or float(ir.group(1)) <= 0.30:
        bad.append("icon-ratio")
    for card_w in (176, 200, 228, 260):
        d = min(hi, max(lo, card_w * pct))
        gap = max(8, d * 0.16)
        if 3 * d + 2 * gap > card_w:
            bad.append(f"stack-overflow-{card_w}")
        if (d + 18) / card_w > 0.40:
            bad.append(f"reveal-ratio-{card_w}")
    # iOS 网格钮面：只显图标居中、无可见文字节点、a11y 标签在位
    btn = seg(g, "private func swipeButton", "\n}\n")
    if not btn or "Text(" in btn or "labelSize" in g:
        bad.append("grid-text-node")
    if ".accessibilityLabel(title)" not in btn \
            or ".frame(width: d, height: d)" not in btn:
        bad.append("grid-center-a11y")
    # 实心族：三钮六态全实心，描边名不入左滑面
    for name in ("pinFill", "pinSlashFill", "lockFill",
                 "lockOpenFill", "trashFill"):
        if f"Icons.{name}" not in g:
            bad.append(f"grid-icon-{name}")
    for name in ("pin", "pinSlash", "lock", "lockOpen", "trash"):
        if re.search(rf"Icons\.{name}(?![A-Za-z])", g):
            bad.append(f"grid-outline-{name}")
    for lit in ('"pin.fill"', '"pin.slash.fill"',
                '"lock.open.fill"', '"trash.fill"'):
        if lit not in ic:
            bad.append(f"icon-src-{lit}")
    # iOS 竖屏列表系统面：iconOnly 三钮+实心族，标题转 a11y
    swipe = seg(m, ".swipeActions(edge: .trailing",
                ".background(FrameReporter(")
    if swipe.count(".labelStyle(.iconOnly)") \
            != len(("delete", "pin", "lock")):
        bad.append("list-icononly")
    for name in ("Icons.trashFill", "Icons.pinFill",
                 "Icons.pinSlashFill", "Icons.lockFill",
                 "Icons.lockOpenFill"):
        if name not in swipe:
            bad.append(f"list-icon-{name}")
    # Web 面：钮内无 span 文字、aria-label 五键在位、
    # 列表圆钮与揭示宽同账、pin-off 状态形在位
    acts = seg(wl, 'div { class: "swipe-actions"',
               "if is_image_card {")
    if "span {" in acts:
        bad.append("web-text-node")
    for key in ("action.pin", "action.unpin", "action.delete",
                "lock.bar_lock", "lock.bar_remove"):
        if f'"aria-label"' not in acts or key not in acts:
            bad.append(f"web-aria-{key}")
    if '"pin-off"' not in acts or '"pin-off" =>' not in wi:
        bad.append("web-pin-off")
    if "width: 180px" not in css or "dioxus.send(180)" not in wl:
        bad.append("web-list-reveal")
    if "(reveal_w / 2).min(55)" not in wl:
        bad.append("web-snap")
    return bad

problems = audit(grid, multi, icons, web_list, web_css, web_icons)
# 五语键转 a11y 保留：五语包键齐全（不退役）
for f in glob.glob("../../web/lang/*.json"):
    pack = json.load(open(f, encoding="utf-8"))
    for key in ("action.pin", "action.unpin", "action.delete",
                "lock.bar_lock", "lock.bar_remove"):
        if key not in pack:
            problems.append(f"lang-{f}-{key}")
# 负对照变异：旧钳/文字节点/描边 pin/去 aria 任一回潮须红
mutants = {
    "old-clamp": audit(
        grid.replace("min(52, max(44, cardW * 0.23))",
                     "min(66, max(50, cardW * 0.29))"),
        multi, icons, web_list, web_css, web_icons),
    "text-node": audit(
        grid.replace(".accessibilityHidden(true)",
                     ".accessibilityHidden(true)\n                Text(title)"),
        multi, icons, web_list, web_css, web_icons),
    "outline-pin": audit(
        grid.replace("Icons.pinFill", "Icons.pin"),
        multi, icons, web_list, web_css, web_icons),
    "web-span": audit(
        grid, multi, icons,
        web_list.replace('div { class: "swipe-actions",',
                         'div { class: "swipe-actions",\n                span { "x" }'),
        web_css, web_icons),
    "list-text": audit(
        grid, multi.replace(".labelStyle(.iconOnly)", "", 1),
        icons, web_list, web_css, web_icons),
}
for name, res in mutants.items():
    if not res:
        problems.append(f"mutant-not-red-{name}")
print("400 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord400" = "400 OK" ]; then
  ok "400 左滑三钮缩小去文字图标居中+实心族+a11y保留（负对照变异全红）"
else
  bad "400 左滑三钮锁未过：$ord400"
fi

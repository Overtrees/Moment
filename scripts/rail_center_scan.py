#!/usr/bin/env python3
"""Duo 竖栏中心线像素量测（用户 2026-12-18 实报展开竖钮偏左）。

对落定截图量测两件事，认像素不认令牌自证：
1. 系统状态环心（深色墨迹连通域圆拟合）与竖栏钮圆心
   （右栏带背景差列剖面最长连续段）的横向偏差，须 ≤1pt。
2. 展开竖首页卡面右缘与钮圆左界净空（网格右预留随中心
   线反推后卡面不钻栏下），须 ≥8pt。

用法：rail_center_scan.py <png> <form> [--expect-from-right PT]
form：unfolded-portrait（669pt）/ folded（466pt）/
unfolded-land（951pt）。
--expect-from-right：改判钮心距右缘须等于给定值 ±1pt
（负对照：旧几何 53 在修复后截图上须 FAIL）。
期望几何不硬编产品令牌：railTop/railSpacing/
railCenterFromTrailing/cap/chromeScale/页头钮径横距
启动时解析产品源码（scan_tokens），解析失败显式
FAIL。unfolded-portrait 顶距无产品令牌（chromeTopPad
+ 安全区 inset 合成、inset 不在令牌面）：顶距降
MEASURE 留痕，钮心/环心相对判据与钮距仍判；
phone-land 顶距与钮心同锚 --parity-home 首页图
实测（不预设 hasRail 分支序）。
输出 RAIL-CENTER / RAIL-CLEARANCE 行，FAIL 时退出码 1。
"""
import sys

import numpy as np
from PIL import Image

import scan_tokens as tok

PT_W = {
    "iphone-portrait": 402.0,
    "unfolded-portrait": 669.0,
    "folded": 466.0,
    "unfolded-land": 951.0,
    "phone-land": 874.0,
    "ipad-portrait": 1032.0,
    "ipad-land": 1376.0,
}
# 环心搜索区（pt，距右缘宽 × 顶高）：展开竖环在顶栏右端；
# 系统竖栏环在栏上部（时钟下方）。
RING_ZONE = {
    "unfolded-portrait": (190.0, 130.0),
    "folded": (140.0, 200.0),
    "unfolded-land": (140.0, 200.0),
}


def components(mask):
    """4-连通域标注（迭代洪泛，域数小）。返回 [(ys, xs), ...]。"""
    h, w = mask.shape
    seen = np.zeros_like(mask, dtype=bool)
    out = []
    for sy in range(h):
        for sx in range(w):
            if not mask[sy, sx] or seen[sy, sx]:
                continue
            stack = [(sy, sx)]
            seen[sy, sx] = True
            ys, xs = [], []
            while stack:
                y, x = stack.pop()
                ys.append(y)
                xs.append(x)
                for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w \
                            and mask[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        stack.append((ny, nx))
            out.append((np.array(ys), np.array(xs)))
    return out


def ring_center(im, form, scale):
    """状态环心：深色墨迹连通域中取环弧域（宽 28–58pt、
    高 22–62pt、域内最宽者），逐行左右缘点圆拟合。"""
    gray = np.asarray(im.convert("L"))
    zw, zh = RING_ZONE[form]
    x0 = int(gray.shape[1] - zw * scale)
    y1 = int(zh * scale)
    sub = gray[:y1, x0:]
    comps = components(sub < 120)
    best = None
    for ys, xs in comps:
        wpt = (xs.max() - xs.min() + 1) / scale
        hpt = (ys.max() - ys.min() + 1) / scale
        if 28 <= wpt <= 58 and 22 <= hpt <= 62:
            if best is None or wpt > best[0]:
                best = (wpt, ys, xs)
    if best is None:
        return None
    _, ys, xs = best
    xs = xs + x0
    pts = []
    for y in range(ys.min(), ys.max() + 1):
        row = xs[ys == y]
        if len(row) >= 2:
            pts.append((row.min(), y))
            pts.append((row.max(), y))
    pts = np.array(pts, float)
    a = np.c_[2 * pts[:, 0], 2 * pts[:, 1], np.ones(len(pts))]
    b = pts[:, 0] ** 2 + pts[:, 1] ** 2
    sol, *_ = np.linalg.lstsq(a, b, rcond=None)
    return sol[0]  # cx px


def page_bg(im, scale):
    """页面背景色：右栏带众数色（栏带以页面底为主）。"""
    rgb = np.asarray(im.convert("RGB")).astype(int)
    w = rgb.shape[1]
    strip = rgb[:, int(w - 115 * scale):]
    flat = strip.reshape(-1, 3)
    colors, counts = np.unique(flat, axis=0, return_counts=True)
    return colors[counts.argmax()]


def strip_diff(im, scale):
    """右栏带背景差掩码（玻璃圆填充差弱，阈值取 8）。"""
    rgb = np.asarray(im.convert("RGB")).astype(int)
    w = rgb.shape[1]
    x0 = int(w - 115 * scale)
    diff = np.abs(rgb[:, x0:] - page_bg(im, scale)).max(axis=2) > 8
    return diff, x0


def row_runs(row, gap=10):
    """行内差像素连续段（间隙 >gap px 断开）。"""
    xs = np.where(row)[0]
    if len(xs) == 0:
        return []
    runs = []
    s = xs[0]
    prev = xs[0]
    for c in xs[1:]:
        if c - prev > gap:
            runs.append((s, prev))
            s = c
        prev = c
    runs.append((s, prev))
    return runs


def button_circles(im, scale):
    """钮圆：行带（行内差像素横向跨度 ≥35pt）分组，
    带高 35–85pt 者取带中段行内宽 40–80pt 的差段
    （圆赤道段；卡面窄段不入），段界中位为圆横界。
    玻璃圆填充与背景差弱，列剖面法在圆缘失效，
    赤道行缘差最强故认行段。"""
    diff, x0 = strip_diff(im, scale)
    rows = []
    for y in range(diff.shape[0]):
        xs = np.where(diff[y])[0]
        if len(xs) and (xs.max() - xs.min() + 1) / scale >= 35:
            rows.append(y)
    bands = []
    for y in rows:
        if bands and y - bands[-1][-1] <= 6 * scale:
            bands[-1].append(y)
        else:
            bands.append([y])
    circles = []
    for band in bands:
        hpt = (band[-1] - band[0] + 1) / scale
        if not (35 <= hpt <= 85):
            continue
        mid = band[len(band) // 3: 2 * len(band) // 3 + 1]
        los, his = [], []
        for y in mid:
            cand = [(lo, hi) for lo, hi in row_runs(diff[y])
                    if 40 <= (hi - lo + 1) / scale <= 80]
            if cand:
                lo, hi = max(cand, key=lambda r: r[1] - r[0])
                los.append(lo)
                his.append(hi)
        if len(los) >= 5:
            circles.append((int(np.median(los)) + x0,
                            int(np.median(his)) + x0))
    return circles


def card_right_edge(im, scale):
    """卡面右缘：卡带行内差像素列剖面最右列
    （搜索窗距右缘 80–170pt）。"""
    rgb = np.asarray(im.convert("RGB")).astype(int)
    h, w = rgb.shape[:2]
    x0 = int(w - 170 * scale)
    x1 = int(w - 80 * scale)
    # 卡带避开竖栏钮行（搜索钮底约 244pt），防钮像素冒充卡缘
    y0 = int(280 * scale)
    y1 = int(min(600 * scale, h))
    zone = rgb[y0:y1, x0:x1]
    diff = np.abs(zone - page_bg(im, scale)).max(axis=2) > 8
    cols = np.where(diff.mean(axis=0) > 0.2)[0]
    if len(cols) == 0:
        return None
    return cols.max() + x0


def zone_circles(im, scale, x_lo_pt, x_hi_pt, y_hi_pt):
    """区内钮圆：背景差行带分组（带高 35–85pt），
    带中段行内宽 40–80pt 差段段界中位为圆横界。
    返回 [(cx_pt, top_pt, bot_pt), ...]（cx 为屏
    坐标 pt）。区背景色取区众数。"""
    rgb = np.asarray(im.convert("RGB")).astype(int)
    h, w = rgb.shape[:2]
    x0 = int(x_lo_pt * scale)
    x1 = int(min(x_hi_pt * scale, w))
    y1 = int(min(y_hi_pt * scale, h))
    zone = rgb[:y1, x0:x1]
    # 背景色认区缘 115pt 带众数（页底为主；整区众
    # 数会被内容卡面污染，折叠首页实证）。
    edge = zone[:, :int(115 * scale)] \
        if x_lo_pt == 0 else zone[:, -int(115 * scale):]
    flat = edge.reshape(-1, 3)
    colors, counts = np.unique(flat, axis=0, return_counts=True)
    bg = colors[counts.argmax()]
    diff = np.abs(zone - bg).max(axis=2) > 8
    # 逐行宽 20–80pt 差段按横向重叠聚类成圆（同行
    # 标题胶囊宽段被宽度门滤除，不与钮段并带）。
    # 段宽下限 20：46pt 子页钮弦宽 ≥40 的行带仅
    # 约 23pt 高，40 下限会把整圆聚类高度压到
    # 35 门下漏检（线 AD 折叠设置景实证）；圆判
    # 定改认聚类最大段宽 ≥40 + 带高 35–85。
    clusters = []
    for y in range(diff.shape[0]):
        segs = [(lo, hi) for lo, hi in row_runs(diff[y])
                if 20 <= (hi - lo + 1) / scale <= 80]
        for lo, hi in segs:
            hit = None
            for c in clusters:
                if y - c["last_y"] > 6 * scale:
                    continue
                ov = min(hi, c["hi"]) - max(lo, c["lo"]) + 1
                if ov >= 0.5 * (hi - lo + 1):
                    hit = c
                    break
            if hit is None:
                clusters.append({"lo": lo, "hi": hi,
                                 "first_y": y, "last_y": y,
                                 "centers": [],
                                 "maxw": 0.0})
                hit = clusters[-1]
            hit["lo"] = min(hit["lo"], lo)
            hit["hi"] = max(hit["hi"], hi)
            hit["last_y"] = y
            hit["maxw"] = max(hit["maxw"],
                              (hi - lo + 1) / scale)
            hit["centers"].append((lo + hi) / 2)
    out = []
    for c in clusters:
        hpt = (c["last_y"] - c["first_y"] + 1) / scale
        if 35 <= hpt <= 85 and c["maxw"] >= 40 \
                and len(c["centers"]) >= 5:
            cx = float(np.median(c["centers"]))
            out.append(((cx + x0) / scale,
                        c["first_y"] / scale,
                        c["last_y"] / scale))
    out.sort(key=lambda t: t[1])
    return out


# 子页页头钮心期望（pt，距对应屏缘）：竖栏形态认
# 解析的 railCenterFromTrailing（Duo 三形态安全区
# 左缘与屏左缘同界；手机横屏认与首页竖栏钮心同列，
# 由 --parity-home 首页截图实测锚定）；iPad inline
# 形态认内容列缘口径（列 inset + 解析横距 + 解析
# 钮半宽×解析 chromeScale），列 cap 解析
# SubpageColumn cap 表（--column 选列形态，默认
# wide=设置族）。
SUBPAGE_RAIL_FORMS = {"folded", "unfolded-portrait",
                      "unfolded-land", "phone-land"}


def subpage_scan(path, form, expect, parity_home,
                 expect_center=None, expect_count=None,
                 column="wide"):
    try:
        rail = tok.duo_rail_tokens()
        if expect_center is None:
            expect_center = rail["railCenterFromTrailing"]
        print(tok.tokens_line(
            railTop=rail["railTop"],
            railSpacing=rail["railSpacing"],
            railCenter=rail["railCenterFromTrailing"],
            expectCenter=expect_center))
    except tok.TokenParseError as e:
        print(f"SUBPAGE-CENTER form={form} FAIL token-parse {e}")
        return 1
    im = Image.open(path).convert("RGB")
    w, _ = im.size
    scale = w / PT_W[form]
    width_pt = PT_W[form]
    # 左钮：左区 340pt 内、带顶 <120pt 的最上圆
    # （竖栏形态页头钮已入右栏，左量测仅作审计）。
    lefts = [c for c in zone_circles(im, scale, 0, 340, 200)
             if c[1] < 120]
    left_cx = lefts[0][0] if lefts else None
    # 右栏钮：右区 340pt 内、带顶 <340pt、钮心距
    # 右缘 25–260pt 的圆（自上而下：返回、右槽）。
    rights = [c for c in zone_circles(
        im, scale, width_pt - 340, width_pt, 380)
        if c[1] < 340
        and 25 <= width_pt - c[0] <= 260]
    ring_pt = None
    if form in ("folded", "unfolded-portrait",
                "unfolded-land"):
        rcx = ring_center(im, form, scale)
        ring_pt = rcx / scale if rcx is not None else None
    left_from = round(left_cx, 2) if left_cx else None
    rights_from = [round(width_pt - c[0], 2)
                   for c in rights]
    rights_top = [round(c[1], 1) for c in rights]
    ring_from = (round(width_pt - ring_pt, 2)
                 if ring_pt else None)
    print(f"SUBPAGE-CENTER form={form} "
          f"leftFromLeft={left_from} "
          f"rightsFromRight={rights_from} "
          f"rightsTop={rights_top} "
          f"ringFromRight={ring_from}")
    if not expect:
        print(f"SUBPAGE-CENTER form={form} MEASURE")
        return 0
    ok = True
    if form in SUBPAGE_RAIL_FORMS:
        if not rights:
            print(f"SUBPAGE-CENTER form={form} FAIL "
                  "rail-missing")
            return 1
        if expect_count is not None:
            ok = ok and len(rights) == expect_count
        if len(rights) >= 2:
            gap = rights[1][1] - rights[0][2]
            ok = ok and abs(
                gap - rail["railSpacing"]) <= 4.0
        if form in ("folded", "unfolded-land"):
            # 系统竖栏：顶距认解析 railTop 令牌。
            ok = ok and abs(rights[0][1]
                            - rail["railTop"]) <= 4.0
        elif form == "unfolded-portrait":
            # 应用竖栏顶距 = chromeTopPad + 安全区
            # inset 合成，inset 不在令牌面、无产品
            # 令牌可解析：顶距降 MEASURE 留痕（钮心/
            # 环心相对判据与钮距仍判，见下）。
            try:
                pad = tok.chrome_top_pad(width_pt)
            except tok.TokenParseError as e:
                print(f"SUBPAGE-CENTER form={form} FAIL "
                      f"token-parse {e}")
                return 1
            print(f"SUBPAGE-CENTER form={form} "
                  f"topMeasure={rights_top[0]} "
                  f"chromeTopPad={pad} topVerdict=MEASURE "
                  "(safe-area inset not tokenized)")
        if form == "phone-land":
            # 手机横屏：栏钮心与顶距同锚首页竖栏
            # 实测（parity 首页截图；不预设 hasRail
            # 分支序，首页落哪档子页须同档）。
            if parity_home is None:
                print("SUBPAGE-CENTER phone-land FAIL "
                      "parity-missing")
                return 1
            him = Image.open(parity_home).convert("RGB")
            hs = him.size[0] / PT_W[form]
            hc = [c for c in zone_circles(
                him, hs, width_pt - 340, width_pt, 380)
                if c[1] < 340
                and 25 <= width_pt - c[0] <= 260]
            if not hc:
                print("SUBPAGE-CENTER phone-land FAIL "
                      "home-measure-missing")
                return 1
            home_from = width_pt - hc[0][0]
            home_top = hc[0][1]
            ok = ok and all(
                abs(r - home_from) <= 1.0
                for r in rights_from)
            ok = ok and abs(rights[0][1]
                            - home_top) <= 4.0
            print(f"SUBPAGE-CENTER phone-land "
                  f"homeFromRight={home_from:.2f} "
                  f"homeTop={home_top:.1f} "
                  f"{'PASS' if ok else 'FAIL'}")
        else:
            ok = ok and all(
                abs(r - expect_center) <= 1.0
                for r in rights_from)
            if ring_pt is not None and expect_center == \
                    rail["railCenterFromTrailing"]:
                ok = ok and all(
                    abs(c[0] - ring_pt) <= 1.0
                    for c in rights)
            print(f"SUBPAGE-CENTER form={form} "
                  f"expect={expect_center} "
                  f"{'PASS' if ok else 'FAIL'}")
    else:
        # iPad inline：列缘口径期望，cap/档位/缩放/
        # 钮径/横距全解析产品源码。
        if left_cx is None:
            print(f"SUBPAGE-CENTER form={form} FAIL "
                  "left-missing")
            return 1
        try:
            tier = tok.subpage_tier(width_pt)
            cap = tok.subpage_cap(column, tier)
            scale_tok = tok.chrome_scale(width_pt)
            diam, hpad = tok.header_button()
        except tok.TokenParseError as e:
            print(f"SUBPAGE-CENTER form={form} FAIL "
                  f"token-parse {e}")
            return 1
        print(tok.tokens_line(
            tier=tier, column=column, cap=cap,
            chromeScale=scale_tok, buttonDiam=diam,
            headerPad=hpad))
        inset = max(0.0, (width_pt - cap) / 2)
        exp = inset + hpad + diam / 2 * scale_tok
        ok = abs(left_from - exp) <= 1.5
        if rights:
            ok = ok and abs(rights_from[0] - exp) <= 1.5
        print(f"SUBPAGE-CENTER form={form} "
              f"expectCol={exp:.2f} "
              f"{'PASS' if ok else 'FAIL'}")
    return 0 if ok else 1


def auto_form(path):
    """按图宽整数倍率反推形态（PT_W 各宽互异，倍率
    2/3 唯一命中才认；无命中/多命中返回 None 显式
    FAIL，不猜形态）。落定门（sim_ci_lib）只有决策行
    win= 与截图、无 form 入参，内容锚扫描认此反推。"""
    w = Image.open(path).size[0]
    hits = [f for f, pt in PT_W.items()
            if any(abs(w / s - pt) <= 2 for s in (2, 3))]
    return hits[0] if len(hits) == 1 else None


def main() -> int:
    path, form = sys.argv[1], sys.argv[2]
    if form == "auto":
        form = auto_form(path)
        if form is None:
            print("SUBPAGE-CENTER form=auto FAIL form-unresolved")
            return 1
        print(f"SUBPAGE-CENTER form-auto={form}")
        # phone-land 顶距/钮心认首页 parity 实测，落定门
        # 无首页图：内容锚在此形态降 MEASURE 留痕（落定
        # 认像素稳定+窗尺寸，workflow 门禁仍带 parity
        # 真判），不冒充已判。
        if form == "phone-land" and "--parity-home" not in sys.argv:
            print("SUBPAGE-CENTER form=phone-land MEASURE "
                  "parity-anchor-unavailable")
            return 0
        # iphone-portrait 子页 inline 页头无钮心门禁面
        # （workflow form=none 只扫 TWOCOL）：内容锚降
        # MEASURE，落定认像素稳定+窗尺寸。
        if form == "iphone-portrait":
            print("SUBPAGE-CENTER form=iphone-portrait MEASURE "
                  "no-center-gate-surface")
            return 0
    if "--subpage" in sys.argv:
        parity = None
        if "--parity-home" in sys.argv:
            parity = sys.argv[
                sys.argv.index("--parity-home") + 1]
        ec = None
        if "--expect-center" in sys.argv:
            ec = float(sys.argv[
                sys.argv.index("--expect-center") + 1])
        cnt = None
        if "--expect-count" in sys.argv:
            cnt = int(sys.argv[
                sys.argv.index("--expect-count") + 1])
        column = "wide"
        if "--column" in sys.argv:
            column = sys.argv[
                sys.argv.index("--column") + 1]
        return subpage_scan(
            path, form, "--expect" in sys.argv, parity,
            ec, cnt, column)
    expect = None
    if "--expect-from-right" in sys.argv:
        expect = float(
            sys.argv[sys.argv.index("--expect-from-right") + 1])
    im = Image.open(path).convert("RGB")
    w, _ = im.size
    scale = w / PT_W[form]
    rcx = ring_center(im, form, scale)
    circles = button_circles(im, scale)
    if rcx is None or not circles:
        print(f"RAIL-CENTER form={form} ring={rcx} "
              f"buttons={len(circles)} FAIL measure-missing")
        return 1
    ring_pt = rcx / scale
    btn_pts = [((lo + hi) / 2) / scale for lo, hi in circles]
    if expect is not None:
        ok = all(abs((PT_W[form] - b) - expect) <= 1.0
                 for b in btn_pts)
        print(f"RAIL-CENTER-EXPECT form={form} "
              f"expectFromRight={expect} "
              f"buttonsFromRight="
              f"{[round(PT_W[form] - b, 2) for b in btn_pts]} "
              f"{'PASS' if ok else 'FAIL'}")
        return 0 if ok else 1
    deltas = [abs(b - ring_pt) for b in btn_pts]
    ok = max(deltas) <= 1.0
    print(f"RAIL-CENTER form={form} ringCxPt={ring_pt:.2f} "
          f"ringFromRight={PT_W[form] - ring_pt:.2f} "
          f"buttonsCxPt={[round(b, 2) for b in btn_pts]} "
          f"maxDeltaPt={max(deltas):.2f} "
          f"{'PASS' if ok else 'FAIL'}")
    if form == "unfolded-portrait" \
            and "home-grid" in path.rsplit("/", 1)[-1]:
        card = card_right_edge(im, scale)
        circle_left = min(lo for lo, _ in circles) / scale
        if card is None:
            print(f"RAIL-CLEARANCE form={form} FAIL card-missing")
            return 1
        clear = circle_left - card / scale
        cok = clear >= 8.0
        print(f"RAIL-CLEARANCE form={form} "
              f"cardRightPt={card / scale:.2f} "
              f"circleLeftPt={circle_left:.2f} "
              f"clearancePt={clear:.2f} "
              f"{'PASS' if cok else 'FAIL'}")
        ok = ok and cok
    else:
        print(f"RAIL-CLEARANCE form={form} SKIP")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())

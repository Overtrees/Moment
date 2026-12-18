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
输出 RAIL-CENTER / RAIL-CLEARANCE 行，FAIL 时退出码 1。
"""
import sys

import numpy as np
from PIL import Image

PT_W = {
    "unfolded-portrait": 669.0,
    "folded": 466.0,
    "unfolded-land": 951.0,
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


def main() -> int:
    path, form = sys.argv[1], sys.argv[2]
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

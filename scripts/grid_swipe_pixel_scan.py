#!/usr/bin/env python3
"""网格左滑圆钮与卡面对齐像素量测（线 AJ）。

认像素不认令牌自证，两模式：
circles <png> <winW> <winH>：揭示态截图中橙
（置顶）/红（删除）连通域须为圆钮——包围盒
宽高比 0.8–1.25、钮径 46–70pt、两钮心横向
差 ≤6pt（竖排同列）、纵向心距 ≥40pt。旧
74×卡高矩形钮包围盒高≈卡高、比值远离 1，
恒 FAIL（负对照）。
facealign <png> <winW> <winH> <cx> <cy> <cardW>：
多选态截图中靶卡（中心 cx,cy、卡宽 cardW，
pt）卡面左缘（cx-cardW/2+解析多选让位带宽，
网格/列表两消费面同值校验）左侧白层错位
条宽须 ≤5pt——网格不折叠无叠卡层（2026-
12-22 裁定），卡面左侧无白条；叠卡层错位
时白条约 26pt 恒 FAIL（负对照）。扫描行取
卡顶 +18pt（避勾选圆与标题墨迹）；白 =
R,G,B 均 >235 且极差 <14（contentBg 白层，
页底蓝灰极差大不入）。
截图方向：像素宽高比与窗口宽高比不一致时
旋转 90° 对齐；facealign 模式再以蓝色勾选
圆位置定旋转方向（勾选圆须在卡心左侧）。
输出 BTN-CIRCLE / FACE-ALIGN 行，FAIL 退 1。
"""
import sys

import numpy as np
from PIL import Image

import scan_tokens as tok


def components(mask):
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
                for dy, dx in ((1, 0), (-1, 0),
                               (0, 1), (0, -1)):
                    ny, nx = y + dy, x + dx
                    if 0 <= ny < h and 0 <= nx < w \
                            and mask[ny, nx] \
                            and not seen[ny, nx]:
                        seen[ny, nx] = True
                        stack.append((ny, nx))
            out.append((np.array(ys), np.array(xs)))
    return out


def largest(mask):
    best = None
    for ys, xs in components(mask):
        n = len(xs)
        if best is None or n > best[0]:
            best = (n, ys, xs)
    return best


def orient(im, win_w, win_h, blue_left_of=None):
    """像素宽高比与窗口不一致时旋转对齐。

    blue_left_of: (cx_pt,) 给定时以蓝色勾选圆
    心须在该 x 左侧定旋转方向（facealign 模式）。
    """
    w, h = im.size
    if abs(w / h - win_w / win_h) <= \
            abs(h / w - win_w / win_h):
        return im
    cands = [im.transpose(Image.ROTATE_90),
             im.transpose(Image.ROTATE_270)]
    if blue_left_of is None:
        return cands[0]
    scale = cands[0].size[0] / win_w
    for c in cands:
        a = np.asarray(c.convert("RGB")).astype(int)
        blue = (a[:, :, 2] > 150) & \
            (a[:, :, 2] - a[:, :, 0] > 60) & \
            (a[:, :, 1] < 170)
        b = largest(blue)
        if b is not None and \
                b[2].mean() / scale < blue_left_of:
            return c
    return cands[0]


def scan_circles(path, win_w, win_h):
    im = orient(Image.open(path), win_w, win_h)
    a = np.asarray(im.convert("RGB")).astype(int)
    scale = im.size[0] / win_w
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    orange = (r > 200) & (g > 110) & (g < 200) \
        & (b < 110)
    red = (r > 170) & (g < 120) & (b < 130) \
        & (r - g > 80)
    res = {}
    for name, mask in (("pin", orange),
                       ("del", red)):
        c = largest(mask)
        # 连通域面积认 pt²（旧 <200px 随倍率漂移）：
        # 钮径 46–70pt 圆面积 >>20pt² 噪声地板。
        area_pt2 = c[0] / (scale * scale) if c else 0
        if c is None or area_pt2 < 20:
            print(f"BTN-CIRCLE FAIL {name} missing "
                  f"areaPt2={area_pt2:.1f}")
            return 1
        _, ys, xs = c
        wpt = (xs.max() - xs.min() + 1) / scale
        hpt = (ys.max() - ys.min() + 1) / scale
        res[name] = (wpt, hpt, xs.mean() / scale,
                     ys.mean() / scale)
    ok = True
    for name, (wpt, hpt, cx, cy) in res.items():
        ratio = wpt / hpt if hpt else 0
        good = 0.8 <= ratio <= 1.25 \
            and 46 <= wpt <= 70
        ok = ok and good
        print(f"BTN-CIRCLE {name} w={wpt:.1f} "
              f"h={hpt:.1f} ratio={ratio:.2f} "
              f"cx={cx:.1f} cy={cy:.1f} "
              f"{'ok' if good else 'BAD'}")
    dx = abs(res["pin"][2] - res["del"][2])
    dy = abs(res["pin"][3] - res["del"][3])
    col = dx <= 6 and dy >= 40
    ok = ok and col
    print(f"BTN-CIRCLE stack dx={dx:.1f} "
          f"dy={dy:.1f} {'ok' if col else 'BAD'}")
    print("BTN-CIRCLE PASS" if ok
          else "BTN-CIRCLE FAIL")
    return 0 if ok else 1


def scan_facealign(path, win_w, win_h, cx, cy,
               card_w):
    im = orient(Image.open(path), win_w, win_h,
                blue_left_of=cx)
    a = np.asarray(im.convert("RGB")).astype(int)
    scale = im.size[0] / win_w
    try:
        inset = tok.multiselect_inset()
    except tok.TokenParseError as e:
        print(f"FACE-ALIGN FAIL token-parse {e}")
        return 1
    print(tok.tokens_line(multiselectInset=inset))
    left = cx - card_w / 2
    face_left = left + inset
    # 起扫点在卡面左缘外 2pt（避卡面边框线
    # 与标题墨迹）：叠卡层错位时该点落在白
    # 层内、向左白 run 约 26pt；无叠卡层时
    # 该点为页底、run≈0。多行取中位抗墨迹。
    runs = []
    for dy in (14, 18, 22, 26):
        y = int((cy - card_w / 2 + dy) * scale)
        y = max(0, min(a.shape[0] - 1, y))
        row = a[y]
        white = (row.min(axis=1) > 232) & \
            (row.max(axis=1)
             - row.min(axis=1) < 16)
        x = int((face_left - 2) * scale)
        run = 0
        while x >= int(left * scale) and white[x]:
            run += 1
            x -= 1
        runs.append(run / scale)
    runs.sort()
    run_pt = runs[len(runs) // 2]
    ok = run_pt <= 5
    print(f"FACE-ALIGN whiteRun={run_pt:.1f}pt "
          f"runs={[round(r, 1) for r in runs]} "
          f"faceLeft={face_left:.0f} "
          f"{'PASS' if ok else 'FAIL'}")
    return 0 if ok else 1


def scan_facealign_swipe(path, win_w, win_h, cx,
                     cy, card_w, reveal_w):
    """左滑揭示态卡面对齐：卡面右缘外 2pt 起
    向右白 run（至格右缘）须 ≤5pt。无叠卡层
    时该点为页底/钮区非白；叠卡层不随卡移
    时白层露出约揭示宽。扫描行取卡顶 +18pt
    （圆钮竖排居中、该行在钮上缘之上）。"""
    im = orient(Image.open(path), win_w, win_h)
    a = np.asarray(im.convert("RGB")).astype(int)
    scale = im.size[0] / win_w
    right = cx + card_w / 2
    face_right = right - reveal_w
    runs = []
    for dy in (14, 18, 22, 26):
        y = int((cy - card_w / 2 + dy) * scale)
        y = max(0, min(a.shape[0] - 1, y))
        row = a[y]
        white = (row.min(axis=1) > 232) & \
            (row.max(axis=1)
             - row.min(axis=1) < 16)
        x = int((face_right + 2) * scale)
        run = 0
        while x < int(right * scale) and white[x]:
            run += 1
            x += 1
        runs.append(run / scale)
    runs.sort()
    run_pt = runs[len(runs) // 2]
    ok = run_pt <= 5
    print(f"FACE-SWIPE whiteRun={run_pt:.1f}pt "
          f"runs={[round(r, 1) for r in runs]} "
          f"faceRight={face_right:.0f} "
          f"{'PASS' if ok else 'FAIL'}")
    return 0 if ok else 1


def main():
    mode = sys.argv[1]
    if mode == "circles":
        return scan_circles(sys.argv[2],
                            float(sys.argv[3]),
                            float(sys.argv[4]))
    if mode == "facealign":
        return scan_facealign(sys.argv[2],
                          float(sys.argv[3]),
                          float(sys.argv[4]),
                          float(sys.argv[5]),
                          float(sys.argv[6]),
                          float(sys.argv[7]))
    if mode == "facealign-swipe":
        return scan_facealign_swipe(sys.argv[2],
                                float(sys.argv[3]),
                                float(sys.argv[4]),
                                float(sys.argv[5]),
                                float(sys.argv[6]),
                                float(sys.argv[7]),
                                float(sys.argv[8]))
    print("unknown mode")
    return 2


if __name__ == "__main__":
    sys.exit(main())

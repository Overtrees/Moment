#!/usr/bin/env python3
"""iPad 图标回落判读：生产 accord car（iphone-only）注入后主屏图标
与 actool car（pad 档）对照扫描。

锁的 L1 决策：生产 car 在 iPad 27.2 主屏的回落渲染是否成立
（图标在位、非占位、边缘锐度与 pad 档同级）。

判据（双图同法量测）：
- 图标定位：蓝底像素簇 (B>180, B-R>80, B-G>40) 占比
  （蓝采样点/总采样点 ≥0.01%，不认绝对计数）最大
  连通域近似（行扫描聚合），bbox 宽高均在
  [50,100]pt（倍率认图宽/窗宽推断，iPad 图标
  68pt；--scale 可显式给定，合成图自测用）。
- 中心色：同轮互差为主判据（prod/actool 中位蓝
  各通道差 <=6）；与母版 (35,133,244) 的绝对差
  降登记打印（玻璃合成轮间漂移使绝对阈误红基线，
  不判红）。
- 锐度：bbox 内梯度 p99 均值；prod/actool >= 0.75。
- 占位判红：无蓝簇或 bbox 尺寸越界或互差越界 -> FAIL。
负对照（--selftest）：模糊合成图锐度比须 <0.75、灰占位图须定位失败。
"""
import sys

try:
    from PIL import Image
except ImportError:
    print("ICON-FALLBACK FAIL pillow-missing")
    sys.exit(1)

import scan_tokens as tok

# 母版色仅登记对照（绝对差不判红，见头注）
MASTER = (35, 133, 244)
# 蓝簇占比下限（采样点口径，尺寸/倍率无关）
MIN_BLUE_FRAC = 0.0001


def load(path):
    return Image.open(path).convert("RGB")


def locate(img, scale):
    w, h = img.size
    px = img.load()
    pts = []
    step = 2
    sampled = 0
    for y in range(0, h, step):
        for x in range(0, w, step):
            sampled += 1
            r, g, b = px[x, y]
            if b > 180 and b - r > 80 and b - g > 40:
                pts.append((x, y))
    if not sampled or len(pts) / sampled < MIN_BLUE_FRAC:
        return None
    # 最密窗定位图标簇（主屏多蓝图标，质心法会被
    # 拖偏）；格边认 35pt 换算，不写死 px。
    cell = max(8, int(35 * scale))
    grid = {}
    for x, y in pts:
        grid.setdefault((x // cell, y // cell), []).append((x, y))
    best = None
    for (gx, gy), members in grid.items():
        win = []
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                win += grid.get((gx + dx, gy + dy), [])
        if best is None or len(win) > len(best):
            best = win
    if not best or len(best) / sampled < MIN_BLUE_FRAC:
        return None
    xs = [p[0] for p in best]
    ys = [p[1] for p in best]
    return (min(xs), min(ys), max(xs), max(ys))


def measure(img, scale):
    box = locate(img, scale)
    if box is None:
        return None
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    px = img.load()
    # 中心色认蓝簇像素中位数（bbox 中心可能落白曲线，不认单点）
    blues = []
    for y in range(y0, y1 + 1, 2):
        for x in range(x0, x1 + 1, 2):
            r, g, b = px[x, y]
            if b > 180 and b - r > 80 and b - g > 40:
                blues.append((r, g, b))
    if not blues:
        return None
    blues.sort(key=lambda p: p[2])
    center = blues[len(blues) // 2]
    # 锐度认梯度 p99（模糊摊开边缘抬均值、压峰值，峰值才判糊）
    grads = []
    for y in range(y0 + 4, y1 - 4):
        for x in range(x0 + 4, x1 - 4):
            r, g, b = px[x, y]
            r2, g2, b2 = px[x + 1, y]
            grads.append(abs(r - r2) + abs(g - g2) + abs(b - b2))
    grads.sort()
    top = grads[-50:] if len(grads) >= 50 else grads
    sharp = sum(top) / max(len(top), 1)
    return {"box": box, "w": w, "h": h, "center": center, "sharp": sharp}


def verdict(prod_path, actool_path, scale=None):
    prod_img = load(prod_path)
    if scale is None:
        try:
            scale, win_pt = tok.infer_scale(prod_img.size[0])
        except tok.TokenParseError as e:
            print(f"ICON-FALLBACK FAIL scale-infer {e}")
            return 1
        print(tok.tokens_line(scale=round(scale, 3),
                              winPt=win_pt))
    prod = measure(prod_img, scale)
    act = measure(load(actool_path), scale)
    if prod is None:
        print("ICON-FALLBACK FAIL prod-icon-not-located (placeholder/missing)")
        return 1
    if act is None:
        print("ICON-FALLBACK FAIL actool-icon-not-located (baseline broken)")
        return 1
    ok = True
    for tag, m in (("prod", prod), ("actool", act)):
        w_pt, h_pt = m["w"] / scale, m["h"] / scale
        if not (50 <= w_pt <= 100 and 50 <= h_pt <= 100):
            print(f"ICON-FALLBACK FAIL {tag} "
                  f"bboxPt={w_pt:.1f}x{h_pt:.1f} out-of-band")
            ok = False
        # 母版绝对差降登记（不判红，互差为主判据）
        d = max(abs(m["center"][i] - MASTER[i]) for i in range(3))
        print(f"ICON-FALLBACK register {tag} center={m['center']} "
              f"masterDelta={d} bboxPt={w_pt:.1f}x{h_pt:.1f}")
    # 同轮互差：回落渲染须与 pad 档同轮渲染逐值接近
    # （玻璃合成轮间漂移 ±13 实证，绝对阈单独判会误红基线）
    mutual = max(abs(prod["center"][i] - act["center"][i]) for i in range(3))
    if mutual > 6:
        print(f"ICON-FALLBACK FAIL mutual-center prod={prod['center']} actool={act['center']} delta={mutual}")
        ok = False
    ratio = prod["sharp"] / max(act["sharp"], 0.001)
    if ratio < 0.75:
        print(f"ICON-FALLBACK FAIL sharpness ratio={ratio:.3f} prod={prod['sharp']:.2f} actool={act['sharp']:.2f}")
        ok = False
    if ok:
        print(f"ICON-FALLBACK PASS prod_box={prod['w']}x{prod['h']} center={prod['center']} "
              f"sharp_ratio={ratio:.3f} prod_sharp={prod['sharp']:.2f} actool_sharp={act['sharp']:.2f}")
        return 0
    return 1


def selftest():
    from PIL import ImageFilter
    base = Image.new("RGB", (400, 400), (240, 240, 240))
    px = base.load()
    for y in range(120, 256):
        for x in range(120, 256):
            px[x, y] = (35, 133, 244)
    for y in range(150, 226):  # 白曲线竖条制造边缘
        for x in range(180, 196):
            px[x, y] = (255, 255, 255)
    base.save("/tmp/icon-selftest-sharp.png")
    base.filter(ImageFilter.GaussianBlur(6)).save("/tmp/icon-selftest-blur.png")
    gray = Image.new("RGB", (400, 400), (200, 200, 200))
    gray.save("/tmp/icon-selftest-gray.png")
    # 合成图图标 136px 按 @2x 构造（68pt），显式给倍率
    rc1 = verdict("/tmp/icon-selftest-blur.png", "/tmp/icon-selftest-sharp.png", scale=2)
    rc2 = verdict("/tmp/icon-selftest-gray.png", "/tmp/icon-selftest-sharp.png", scale=2)
    rc3 = verdict("/tmp/icon-selftest-sharp.png", "/tmp/icon-selftest-sharp.png", scale=2)
    if rc1 == 1 and rc2 == 1 and rc3 == 0:
        print("ICON-FALLBACK SELFTEST PASS blur-red gray-red sharp-green")
        return 0
    print(f"ICON-FALLBACK SELFTEST FAIL blur={rc1} gray={rc2} sharp={rc3}")
    return 1


if __name__ == "__main__":
    args = sys.argv[1:]
    scale_arg = None
    if "--scale" in args:
        i = args.index("--scale")
        scale_arg = float(args[i + 1])
        del args[i:i + 2]
    if len(args) == 1 and args[0] == "--selftest":
        sys.exit(selftest())
    if len(args) == 2:
        sys.exit(verdict(args[0], args[1], scale=scale_arg))
    print("usage: ipad_icon_scan.py <prod.png> <actool.png> "
          "[--scale N] | --selftest")
    sys.exit(2)

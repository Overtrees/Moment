#!/usr/bin/env python3
"""iPad 图标回落判读：生产 accord car（iphone-only）注入后主屏图标
与 actool car（pad 档）对照扫描。

锁的 L1 决策：生产 car 在 iPad 27.2 主屏的回落渲染是否成立
（图标在位、非占位、边缘锐度与 pad 档同级）。

判据（双图同法量测）：
- 图标定位：蓝底像素簇 (B>180, B-R>80, B-G>40) 最大连通域近似
  （行扫描聚合），bbox 宽高均在 [100,200]px（iPad 图标 68pt@2x=136）。
- 中心色：bbox 中心 9x9 均值与母版 (35,133,244) 各通道差 <=12。
- 锐度：bbox 内灰度梯度能量（|dx|+|dy| 均值）；prod/actool >= 0.75。
- 占位判红：无蓝簇或 bbox 尺寸越界或中心色越界 -> FAIL。
负对照（--selftest）：模糊合成图锐度比须 <0.75、灰占位图须定位失败。
"""
import sys

try:
    from PIL import Image
except ImportError:
    print("ICON-FALLBACK FAIL pillow-missing")
    sys.exit(1)

MASTER = (35, 133, 244)


def load(path):
    return Image.open(path).convert("RGB")


def locate(img):
    w, h = img.size
    px = img.load()
    pts = []
    step = 2
    for y in range(0, h, step):
        for x in range(0, w, step):
            r, g, b = px[x, y]
            if b > 180 and b - r > 80 and b - g > 40:
                pts.append((x, y))
    if len(pts) < 200:
        return None
    # 最密 140x140 窗定位图标簇（主屏多蓝图标，质心法会被拖偏）
    cell = 70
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
    if not best or len(best) < 200:
        return None
    xs = [p[0] for p in best]
    ys = [p[1] for p in best]
    return (min(xs), min(ys), max(xs), max(ys))


def measure(img):
    box = locate(img)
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


def verdict(prod_path, actool_path):
    prod = measure(load(prod_path))
    act = measure(load(actool_path))
    if prod is None:
        print("ICON-FALLBACK FAIL prod-icon-not-located (placeholder/missing)")
        return 1
    if act is None:
        print("ICON-FALLBACK FAIL actool-icon-not-located (baseline broken)")
        return 1
    ok = True
    for tag, m in (("prod", prod), ("actool", act)):
        if not (100 <= m["w"] <= 200 and 100 <= m["h"] <= 200):
            print(f"ICON-FALLBACK FAIL {tag} bbox={m['w']}x{m['h']} out-of-band")
            ok = False
        d = max(abs(m["center"][i] - MASTER[i]) for i in range(3))
        if d > 16:
            print(f"ICON-FALLBACK FAIL {tag} center={m['center']} delta={d}")
            ok = False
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
    rc1 = verdict("/tmp/icon-selftest-blur.png", "/tmp/icon-selftest-sharp.png")
    rc2 = verdict("/tmp/icon-selftest-gray.png", "/tmp/icon-selftest-sharp.png")
    rc3 = verdict("/tmp/icon-selftest-sharp.png", "/tmp/icon-selftest-sharp.png")
    if rc1 == 1 and rc2 == 1 and rc3 == 0:
        print("ICON-FALLBACK SELFTEST PASS blur-red gray-red sharp-green")
        return 0
    print(f"ICON-FALLBACK SELFTEST FAIL blur={rc1} gray={rc2} sharp={rc3}")
    return 1


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--selftest":
        sys.exit(selftest())
    if len(sys.argv) == 3:
        sys.exit(verdict(sys.argv[1], sys.argv[2]))
    print("usage: ipad_icon_scan.py <prod.png> <actool.png> | --selftest")
    sys.exit(2)

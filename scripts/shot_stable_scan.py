#!/usr/bin/env python3
"""截图落定稳定性量测（线 CS-①，SUBPAGE-CENTER 175.3 根治）。

用法：shot_stable_scan.py <pngA> <pngB>
两图间隔约 1.5s 拍摄。判据：页头带（55–300pt，避状态栏
时钟区）内通道差 >12 的像素占比 <0.05% 即视觉落定。
决策行稳定只证明 onAppear 已记行（push 动画起点），
慢 runner 上动画可拉长至行稳定窗外（diag 钮顶 175.3
vs 落定 189.7 两试同值）；本量测认像素实证落定，
不认时间常数。尺寸不一致直接判未落定（旋转瞬态）。
"""
import sys

from PIL import Image

PT_W = (402, 466, 669, 874, 951, 1032, 1376)


def scale_of(w):
    return min((2, 3), key=lambda s: min(abs(w / s - pt) for pt in PT_W))


def main():
    a = Image.open(sys.argv[1]).convert("RGB")
    b = Image.open(sys.argv[2]).convert("RGB")
    if a.size != b.size:
        print(f"SHOT-STABLE FAIL size {a.size} != {b.size}")
        return 1
    w, h = a.size
    s = scale_of(w)
    y0, y1 = int(55 * s), min(h, int(300 * s))
    pa, pb = a.load(), b.load()
    changed = 0
    total = 0
    for y in range(y0, y1, 2):
        for x in range(0, w, 2):
            total += 1
            ca, cb = pa[x, y], pb[x, y]
            if max(abs(ca[0] - cb[0]), abs(ca[1] - cb[1]),
                   abs(ca[2] - cb[2])) > 12:
                changed += 1
    frac = changed / max(total, 1)
    if frac < 0.0005:
        print(f"SHOT-STABLE PASS changed={changed}/{total} frac={frac:.5f}")
        return 0
    print(f"SHOT-STABLE FAIL changed={changed}/{total} frac={frac:.5f}")
    return 1


if __name__ == "__main__":
    sys.exit(main())

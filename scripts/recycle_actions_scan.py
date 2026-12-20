#!/usr/bin/env python3
# 回收页底栏确认面互斥扫描（线 BS）：select 态底
# 栏胶囊在位、confirm 态底栏隐藏。量测带 = 屏底
# 上方胶囊露出带（confirm 底表底缘之下、home 指
# 示条之外）：带内边缘像素（横向邻差 > 阈值）计
# 数——胶囊边框/文字产生大量边缘，纯页底近零。
# 判据：select 带边缘数 > 200（底栏在位）且
# confirm 带边缘数 < 40（底栏已隐藏）；任一不合
# 即红。负对照：以 select 图冒充 confirm 输入应
# 红（workflow 自测段锁）。
import sys
from PIL import Image


def band_edges(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    px = im.load()
    y0, y1 = h - 150, h - 45
    zones = [(30, int(w * 0.35)), (int(w * 0.65), w - 30)]
    edges = 0
    for x0, x1 in zones:
        for y in range(y0, y1):
            for x in range(x0, x1 - 1):
                a = px[x, y]
                b = px[x + 1, y]
                if (abs(a[0] - b[0]) + abs(a[1] - b[1])
                        + abs(a[2] - b[2])) > 54:
                    edges += 1
    return edges


def main():
    sel, con = sys.argv[1], sys.argv[2]
    se = band_edges(sel)
    ce = band_edges(con)
    print(f"recycle-actions select_edges={se} "
          f"confirm_edges={ce}")
    if se > 200 and ce < 40:
        print("RECYCLE-ACTIONS PASS")
        return 0
    print("RECYCLE-ACTIONS FAIL")
    return 1


if __name__ == "__main__":
    sys.exit(main())

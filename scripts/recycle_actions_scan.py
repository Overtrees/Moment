#!/usr/bin/env python3
# 回收页底栏确认面互斥扫描（线 BS）：select 态底
# 栏胶囊在位、confirm 态底栏隐藏。量测带 = 屏底
# 上方胶囊露出带（confirm 底表底缘之下、home 指
# 示条之外）：带内边缘像素（横向邻差 > 阈值）计
# 数——胶囊边框/文字产生大量边缘，纯页底近零。
# 带位认 pt 换算（倍率由图宽/窗宽推断或 --win-w
# 给定，不写死 px 带位）；判据认归一化边缘密度
# （边缘数/(带面积 pt²×倍率)，倍率/尺寸无关）：
# select 密度 > 0.006（底栏在位）且 confirm 密度
# < 0.0014（底栏已隐藏）且 select/confirm 密度
# 比 > 4；任一不合即红。旧 px 带位+计数门
# （>200/<40）随倍率漂移退役。负对照：以 select
# 图冒充 confirm 输入应红（workflow 自测段锁）。
import sys
from PIL import Image

import scan_tokens as tok


def band_density(path, win_w=None):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    scale, win_pt = tok.infer_scale(w, win_w)
    px = im.load()
    # 带位 pt：底缘上 15–50pt、左右区各占宽 35%
    # 内缩 10pt（旧 px 带位 @3x 等价换算）。
    y0 = int(h - 50 * scale)
    y1 = int(h - 15 * scale)
    zones = [(int(10 * scale), int(w * 0.35)),
             (int(w * 0.65), int(w - 10 * scale))]
    edges = 0
    sampled = 0
    for x0, x1 in zones:
        for y in range(y0, y1):
            for x in range(x0, x1 - 1):
                sampled += 1
                a = px[x, y]
                b = px[x + 1, y]
                if (abs(a[0] - b[0]) + abs(a[1] - b[1])
                        + abs(a[2] - b[2])) > 54:
                    edges += 1
    area_pt2 = sampled / (scale * scale)
    density = edges / (area_pt2 * scale) if area_pt2 else 0
    return edges, density, scale, win_pt


def main():
    args = sys.argv[1:]
    win_w = None
    if "--win-w" in args:
        i = args.index("--win-w")
        win_w = float(args[i + 1])
        del args[i:i + 2]
    sel, con = args[0], args[1]
    try:
        se, sd, ss, sw = band_density(sel, win_w)
        ce, cd, cs, cw = band_density(con, win_w)
    except tok.TokenParseError as e:
        print(f"RECYCLE-ACTIONS FAIL token-parse {e}")
        return 1
    ratio = sd / cd if cd > 0 else float("inf")
    print(f"recycle-actions select_edges={se} "
          f"confirm_edges={ce} "
          f"select_density={sd:.5f} "
          f"confirm_density={cd:.5f} "
          f"density_ratio={ratio:.2f} "
          f"scale={ss:.2f}/{cs:.2f} winPt={sw:.0f}")
    if sd > 0.006 and cd < 0.0014 and ratio > 4:
        print("RECYCLE-ACTIONS PASS")
        return 0
    print("RECYCLE-ACTIONS FAIL")
    return 1


if __name__ == "__main__":
    sys.exit(main())

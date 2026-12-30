#!/usr/bin/env python3
# 回收页底栏确认面互斥扫描（线 BS）：select 态底
# 栏胶囊在位、confirm 态底栏隐藏。判据认底栏
# 语义色字像素（恢复蓝/永久删除红，产品令牌
# 色）：量测带 = 屏底上 15–90pt 全宽（胶囊字
# 落 40–90pt；confirm 红钮在带上方不入账）。
# 旧边缘密度判据退役：confirm 底表下列表卡片
# 文字侵入露出带时边缘密度反超 select（CI
# 763faded 实证 select 0.00686 / confirm
# 0.01131，截图底栏确已隐藏），边缘认的是
# 「带内有字」非「底栏在位」。语义色像素按
# 倍率² 归一：select 红蓝各 >50、confirm 红蓝
# 各 <10（@3x 实测 select 红 5260 蓝 2293、
# confirm 双 0）。负对照：以 select 图冒充
# confirm 输入应红（workflow 自测段锁）。
import sys
from PIL import Image

import scan_tokens as tok


def band_colors(path, win_w=None):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    scale, win_pt = tok.infer_scale(w, win_w)
    px = im.load()
    y0 = int(h - 90 * scale)
    y1 = int(h - 15 * scale)
    red = blue = 0
    for y in range(y0, y1):
        for x in range(w):
            r, g, b = px[x, y]
            if r > 150 and r - g > 60 and r - b > 60:
                red += 1
            elif b > 120 and b - r > 50 and b - g > 20:
                blue += 1
    norm = scale * scale
    return red / norm, blue / norm, scale, win_pt


def main():
    args = sys.argv[1:]
    win_w = None
    if "--win-w" in args:
        i = args.index("--win-w")
        win_w = float(args[i + 1])
        del args[i:i + 2]
    sel, con = args[0], args[1]
    try:
        sr, sb, ss, sw = band_colors(sel, win_w)
        cr, cb, cs, _ = band_colors(con, win_w)
    except tok.TokenParseError as e:
        print(f"RECYCLE-ACTIONS FAIL token-parse {e}")
        return 1
    print(f"recycle-actions select_red={sr:.0f} "
          f"select_blue={sb:.0f} "
          f"confirm_red={cr:.0f} "
          f"confirm_blue={cb:.0f} "
          f"scale={ss:.2f}/{cs:.2f} winPt={sw:.0f}")
    if sr > 50 and sb > 50 and cr < 10 and cb < 10:
        print("RECYCLE-ACTIONS PASS")
        return 0
    print("RECYCLE-ACTIONS FAIL")
    return 1


if __name__ == "__main__":
    sys.exit(main())

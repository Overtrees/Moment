#!/usr/bin/env python3
"""冷启内容像素断言（fix_ios_launch_underlay_spin）。

判读截图是否纯页底色空白（underlay 盖内容形态）：
中央区域内非页底色像素占比须 > 阈值。页底色启动
时解析 MomentTokens.swift T.bg 明暗双色（不硬编
副本：深色纯黑、浅色随令牌漂移），容差 ±12，
解析失败显式 FAIL。
纯底色图（真机卡死照片同形）必须转红（负对照）。

用法: launch_content_scan.py <png> [min_frac]
退出码 0=PASS（内容在场），1=FAIL（纯底色/无内容）。
"""
import sys

from PIL import Image

import scan_tokens as tok


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: launch_content_scan.py <png> [min_frac]")
        return 2
    path = sys.argv[1]
    min_frac = float(sys.argv[2]) if len(sys.argv) > 2 else 0.02
    try:
        # 页底认 rootBackground 四档全集明暗：
        # 主题档任选其一均为纯底色形态。
        page_bgs = [c for pair in
                    tok.root_background_pairs()
                    for c in pair]
    except tok.TokenParseError as e:
        print(f"LAUNCH-CONTENT FAIL token-parse {e}")
        return 1
    print(tok.tokens_line(bgLight=page_bgs[-2],
                          bgDark=page_bgs[-1]))
    img = Image.open(path).convert("RGB")
    w, h = img.size
    # 中央区域：避开状态栏与底部手势条，认内容面
    x0, x1 = int(w * 0.08), int(w * 0.92)
    y0, y1 = int(h * 0.12), int(h * 0.88)
    crop = img.crop((x0, y0, x1, y1))
    px = crop.load()
    cw, ch = crop.size
    total = 0
    non_bg = 0
    step = 3
    for y in range(0, ch, step):
        for x in range(0, cw, step):
            r, g, b = px[x, y]
            total += 1
            if all(
                abs(r - br) > 12 or abs(g - bg) > 12 or abs(b - bb) > 12
                for br, bg, bb in page_bgs
            ):
                non_bg += 1
    frac = non_bg / total if total else 0.0
    print(
        f"launch-content scan {path} size={w}x{h} "
        f"nonbg={non_bg}/{total} frac={frac:.4f} min={min_frac}"
    )
    if frac >= min_frac:
        print("LAUNCH-CONTENT PASS")
        return 0
    print("LAUNCH-CONTENT FAIL pure-page-bg")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""设置联系行上下叠量测（线 AH）：双列截图左列
关于卡内联系行须上下叠且邮箱完整。

用法：contact_stack_scan.py <png> [--email-w PT]
判据（锁行为不锁代码）：
 1. 存在双卡面跨剖面（双列在位，跨宽 ≥ 解析
    SubpageTier.minColumnWidth 产品双列门）；
 2. 左列左对齐文本带最后三带 = 版本/联系标签/
    邮箱，邮箱带与标签带纵向分离（上下叠）；
 3. 邮箱带左缘与标签带左缘对齐 Δ≤3pt；
 4. 邮箱完整：--email-w 传决策行 SETTINGS
    contact emailW 实测内在宽时墨宽须与之
    相符（容差 max(6pt, 8%)，墨宽略小于内在
    宽）；未传时降相对判据登记（墨宽 < 列宽
    −40，横排合并/截断带 ≈ 列内宽必越界，
    截断终判认决策行 trunc=0）且右缘距卡
    右缘 ≥8pt。
负对照：单列截图（跨数 1）或横排截断形
（标签与邮箱同带）须红。
"""
import sys
from PIL import Image

import scan_tokens as tok


def load(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    scale = min((2, 3), key=lambda s: min(
        abs(w / s - pt)
        for pt in (402, 466, 669, 874, 951, 1032, 1376)))
    return im, w, h, scale


def lum(px):
    return 0.299 * px[0] + 0.587 * px[1] + 0.114 * px[2]


def main():
    args = sys.argv[1:]
    email_w = None
    if "--email-w" in args:
        i = args.index("--email-w")
        email_w = float(args[i + 1])
        del args[i:i + 2]
    path = args[0]
    try:
        min_col = tok.min_column_width()
    except tok.TokenParseError as e:
        print(f"CONTACT-STACK FAIL token-parse {e}")
        return 1
    print(tok.tokens_line(minColumnWidth=min_col,
                          emailW=email_w))
    im, W, H, S = load(path)
    px = im.load()
    corners = [lum(px[4, 4]), lum(px[W - 5, 4]),
               lum(px[4, H - 5]), lum(px[W - 5, H - 5])]
    bg = sorted(corners)[1]
    # 双列跨定位（同 settings_twocol_scan 口径）
    two = None
    for ypt in range(90, int(H / S) - 40, 8):
        y = int(ypt * S)
        spans, run = [], None
        for x in range(0, W, 2):
            card = lum(px[x, y]) > bg + 10
            if card and run is None:
                run = x
            if not card and run is not None:
                if (x - run) / S >= 80:
                    spans.append((run / S, x / S))
                run = None
        if run is not None and (W - run) / S >= 80:
            spans.append((run / S, W / S))
        if len(spans) >= 2 and min(
                b - a for a, b in spans) >= min_col:
            two = spans
            break
    if not two:
        print("CONTACT-STACK FAIL no-two-col")
        return 1
    lx0, lx1 = two[0]
    # 左列文本带：逐行墨迹（暗于底 40）左缘/右缘
    rows = []
    for yy in range(int(90 * S), int((H / S - 30) * S)):
        left = right = None
        for x in range(int((lx0 + 4) * S),
                       int((lx1 - 4) * S)):
            if lum(px[x, yy]) < bg - 40:
                if left is None:
                    left = x / S
                right = x / S
        rows.append((yy / S, left, right))
    bands = []
    cur = None
    for ypt, left, right in rows:
        if left is not None:
            if cur is None:
                cur = [ypt, ypt, left, right]
            else:
                cur[1] = ypt
                cur[2] = min(cur[2], left)
                cur[3] = max(cur[3], right)
        elif cur is not None and ypt - cur[1] > 4:
            bands.append(cur)
            cur = None
    if cur is not None:
        bands.append(cur)
    # 左对齐带：左缘贴卡内左垫（居中页脚等排除）
    left_bands = [b for b in bands
                  if b[2] <= lx0 + 30 and b[1] - b[0] >= 6]
    if len(left_bands) < 3:
        print(f"CONTACT-STACK FAIL bands={len(left_bands)}")
        return 1
    ver, lab, mail = left_bands[-3], left_bands[-2], \
        left_bands[-1]
    mail_w = mail[3] - mail[2]
    margin_r = lx1 - mail[3]
    align = abs(mail[2] - lab[2])
    sep = mail[0] - lab[1]
    if email_w is not None:
        mail_ok = abs(mail_w - email_w) <= max(
            6.0, 0.08 * email_w)
        mail_mode = "decision-row"
    else:
        mail_ok = mail_w < (lx1 - lx0) - 40
        mail_mode = "relative-register"
    ok = sep > 2 and align <= 3 and mail_ok \
        and margin_r >= 8
    print(f"CONTACT-STACK {'PASS' if ok else 'FAIL'} "
          f"colW={lx1 - lx0:.1f} sep={sep:.1f} "
          f"align={align:.1f} mailW={mail_w:.1f} "
          f"mailMode={mail_mode} "
          f"marginR={margin_r:.1f} "
          f"verTop={ver[0]:.0f} labTop={lab[0]:.0f} "
          f"mailTop={mail[0]:.0f}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())

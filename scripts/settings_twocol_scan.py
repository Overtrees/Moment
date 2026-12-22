#!/usr/bin/env python3
"""设置首页双列量测（线 AD）：截图水平剖面找卡面列跨。

用法：settings_twocol_scan.py <png> <expect 1|2>
双列判据：存在剖面含 2 段卡面跨、各 ≥ 解析
SubpageTier.minColumnWidth（产品双列门，不硬编
严于产品的跨宽）；
单列判据：所有剖面至多 1 段卡面跨。
截断量测：双列时右列卡内文字墨迹右缘距卡右缘 ≥8pt
（值文本右内距约 19pt，贴边即截断嫌疑）。
"""
import sys
from PIL import Image

import scan_tokens as tok


def load(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    # pt 宽按已知设备宽匹配整数倍率（iPad @2x
    # 2064px=1032pt，旧 w>=1200→@3x 误判使 iPad 量测
    # 全缩 2/3）；无匹配显式失败（线 B：旧最近邻猜倍
    # 率，错面截图静默缩放量测假绿/假红），认
    # scan_tokens 单源推断。
    scale, _ = tok.infer_scale(w)
    return im, w, h, scale


def lum(px):
    return 0.299 * px[0] + 0.587 * px[1] + 0.114 * px[2]


def main():
    path, expect = sys.argv[1], int(sys.argv[2])
    try:
        min_col = tok.min_column_width()
    except tok.TokenParseError as e:
        print(f"TWOCOL FAIL token-parse {e}")
        return 1
    print(tok.tokens_line(minColumnWidth=min_col))
    try:
        im, W, H, S = load(path)
    except tok.TokenParseError as e:
        print(f"TWOCOL FAIL scale-unresolved {e}")
        return 1
    px = im.load()
    corners = [lum(px[4, 4]), lum(px[W - 5, 4]), lum(px[4, H - 5]), lum(px[W - 5, H - 5])]
    bg = sorted(corners)[1]
    two = None
    profiles = 0
    for ypt in range(90, int(H / S) - 40, 8):
        y = int(ypt * S)
        spans = []
        run = None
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
        if spans:
            profiles += 1
        if len(spans) >= 2:
            widths = [b - a for a, b in spans]
            if min(widths) >= min_col:
                two = (ypt, spans)
                break
    if expect == 2:
        if not two:
            print(f"TWOCOL FAIL expect=2 no-two-span profiles={profiles}")
            return 1
        ypt, spans = two
        widths = [round(b - a, 1) for a, b in spans]
        # 截断量测：右列卡跨内逐行墨迹右缘。卡右缘逐行
        # 实测（首剖面常落在卡顶圆角区、跨右缘被圆角收
        # 窄，拿它当全卡右缘会把中段墨迹误判贴边——
        # 2026-12-19 duo-unfolded-land backup 实证：
        # 首剖面 y=138 圆角区 rx1 偏小，inkMarginMin
        # 7.7 假红，卡面本身无截断）。
        rx0, rx1 = spans[-1]
        worst = 999.0
        for yy in range(int(90 * S), int((H / S - 40) * S), 3):
            # 本行卡右缘：卡跨内最右卡面像素（文字墨迹
            # 是卡面内的暗像素、逐像素连续判会误断——
            # 以最右卡面像素为准，卡外背景恒非卡面）。
            # 搜索上限认卡跨右缘 rx1+2（圆角容差）：
            # 旧上限 rx0+420 越入右竖栏钮区，返回钮
            # 右缘被误认卡右缘、钮缘墨迹 margin 3.3
            # 假红 TRUNC（#1365 unfolded-land diag）；
            # +6 时渐变背景可顶满上限虚增 margin，
            # +2 锁卡跨实测缘。
            row_r = None
            for x in range(int((rx1 + 2) * S), int(rx0 * S), -2):
                if lum(px[x, yy]) > bg + 10:
                    row_r = x / S
                    break
            if row_r is None or row_r - rx0 < 200:
                continue
            ink_right = None
            # 内区扫描：卡缘描边 3pt 不计墨（描边本身贴边非截断）
            for x in range(int(rx0 * S), int((row_r - 3) * S)):
                if lum(px[x, yy]) < bg - 40:
                    ink_right = x / S
            if ink_right is not None:
                worst = min(worst, row_r - ink_right)
        # 无墨行可量（空卡/未渲染）worst 停哨兵 999：
        # 量测无结论显式 FAIL，不报 margin 999 假绿（线 B）。
        if worst >= 999:
            print("TWOCOL FAIL expect=2 ink-missing "
                  "(no ink rows measured)")
            return 1
        print(f"TWOCOL PASS cols=2 widths={widths} y={ypt} inkMarginMin={worst:.1f}")
        if worst < 8:
            print(f"TWOCOL TRUNC-FAIL inkMarginMin={worst:.1f} <8")
            return 1
        return 0
    else:
        if two:
            print(f"TWOCOL FAIL expect=1 two-span={two}")
            return 1
        # 零剖面（空图/未渲染/错面）无卡面证据：量测无
        # 结论显式 FAIL，不报 cols=1 假绿（线 B）。
        if profiles == 0:
            print("TWOCOL FAIL expect=1 profiles=0 "
                  "measure-missing")
            return 1
        print(f"TWOCOL PASS cols=1 profiles={profiles}")
        return 0


if __name__ == "__main__":
    sys.exit(main())

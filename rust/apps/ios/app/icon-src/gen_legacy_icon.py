#!/usr/bin/env python3
"""生成 legacy 扁平图标母版（中值去噪 + 去色带）入 AppIcon.appiconset。

合并形态（2026-12-15 用户裁定「合并+iphone-only」，账见
docs/reports/fix_ios_assets_car_slim_20261215.md）：iOS 26+
消费 .icon 图层栈实时玻璃渲染；旧系统消费同名 appiconset
的扁平图。扁平母版取自 accord 预渲染 fallback（三外观
1024），其带渲染器 ±1/通道独立噪声、熵极高；MedianFilter(3)
恰去该噪声，视觉无损（门：SSIM180≥0.99962、maxdiff≤7，
180=60pt@3x 实际最大显示档）。

去色带（2026-12-19 线 AN，用户裁定撤销 256 色量化、优化原
图波浪纹）：背景渐变 8-bit 台阶（dark 24 级/带高约 43px）
在中值去噪后成可见色带；中值后以 icon_deband.deband 回收
平滑场+蓝噪声抖动量化打散台阶（输出与中值母版逐像素差
≤1），门：dark 台阶段高 ≤16 且 flat3 ≤0.45、any flat3
≤0.40（负对照：去色带前 dark step=44/flat3=0.77、any
flat3=0.59 均红）。图层
源同法处理（deband_layers.py），iOS 26 实时面与 legacy 面
同治。账见 docs/reports/fix_icon_banding_20261219.md。

可复现路径：以现行 accord（patched 与否皆可——fallback 开
时同名 appiconset 被跳过）按旧形态编译基线 car → extract
Part220/Idiom1 三外观 → 中值去噪 → 过门 → 写回
Assets.xcassets/AppIcon.appiconset/{any,dark,tintable}.png。
图标源（moment.icon）变更后重跑本脚本再出包。

用法：python3 gen_legacy_icon.py [--check]
  --check 只验已提交母版对基线预渲染的 SSIM/maxdiff 门，
  不写文件（verify/CI 定向用）。
依赖：Pillow、~/ios-native/bin/accord。
"""
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from icon_deband import banding_metrics, deband

HERE = os.path.dirname(os.path.abspath(__file__))
ACCORD = os.path.expanduser("~/ios-native/bin/accord")
APPICONSET = os.path.join(HERE, "Assets.xcassets", "AppIcon.appiconset")
SSIM180_MIN = 0.99962
MAXDIFF_MAX = 7
# 色带门（负对照：去色带前 dark step=44/flat3=0.77、量化版
# step=87/flat3=0.83、any flat3=0.59 均红；tintable 底色平坦
# 无渐变，不设色带门）。
BAND_GATES = {
    "any": {"flat3": 0.40},
    "dark": {"max_step_band": 16, "flat3": 0.45},
    "tintable": {},
}
# 抖动法按面选（体积/观感实测账见线 AN 报告）：垂直渐变面
# Bayer 周期图案压缩友好；斜向蓝渐变面蓝噪声 4x4 颗粒。
DEBAND_METHOD = {
    "any": {"method": "blue", "block": 4},
    "dark": {"method": "bayer"},
    "tintable": {"method": "bayer"},
}
# extract 产物名含外观与 idiom 标记；any 无 Appearance 段。
MARKS = {
    "any": ("UIAppearanceAny", "Idiom1"),
    "dark": ("Appearance1.", "Idiom1"),
    "tintable": ("Appearance10.", "Idiom1"),
}


def ssim180(a, b):
    """180 档全局 SSIM（逐通道均值）；a/b 为 RGB PIL 图。"""
    pa = list(a.resize((180, 180), Image.LANCZOS).getdata())
    pb = list(b.resize((180, 180), Image.LANCZOS).getdata())
    n = len(pa)
    total = 0.0
    for c in range(3):
        xa = [p[c] for p in pa]
        xb = [p[c] for p in pb]
        ma, mb = sum(xa) / n, sum(xb) / n
        va = sum((x - ma) ** 2 for x in xa) / n
        vb = sum((x - mb) ** 2 for x in xb) / n
        cov = sum((xa[i] - ma) * (xb[i] - mb) for i in range(n)) / n
        c1, c2 = (0.01 * 255) ** 2, (0.03 * 255) ** 2
        total += ((2 * ma * mb + c1) * (2 * cov + c2)) / (
            (ma * ma + mb * mb + c1) * (va + vb + c2)
        )
    return total / 3


def baseline_prerenders(work):
    """旧形态编译（fallback 开）→ 三外观预渲染原图。"""
    shutil.copytree(os.path.join(HERE, "moment.icon"),
                    os.path.join(work, "AppIcon.icon"))
    shutil.copytree(os.path.join(HERE, "Assets.xcassets"),
                    os.path.join(work, "Assets.xcassets"))
    subprocess.run(
        [ACCORD, "--compile", os.path.join(work, "out"),
         "--platform", "iphoneos", "--minimum-deployment-target", "17.0",
         "--app-icon", "AppIcon", "--target-device", "iphone",
         "--output-partial-info-plist",
         os.path.join(work, "out", "partial.plist"),
         "--output-format", "human-readable-text",
         os.path.join(work, "AppIcon.icon"),
         os.path.join(work, "Assets.xcassets")],
        check=True, capture_output=True, text=True)
    ext = os.path.join(work, "extracted")
    subprocess.run([ACCORD, "extract",
                    os.path.join(work, "out", "Assets.car"), ext],
                   check=True, capture_output=True, text=True)
    found = {}
    for name, marks in MARKS.items():
        hits = [f for f in os.listdir(ext)
                if all(m in f for m in marks)]
        if len(hits) != 1:
            sys.exit(f"FATAL: {name} 预渲染 extract 命中 {len(hits)} 份"
                     f"（{hits}），基线形态漂移，拒绝生成")
        found[name] = Image.open(os.path.join(ext, hits[0])).convert("RGB")
    return found


def main():
    check_only = "--check" in sys.argv[1:]
    if not os.access(ACCORD, os.X_OK):
        sys.exit(f"FATAL: accord 缺失 {ACCORD}"
                 "（构建法见 rust/apps/ios/tools/accord/）")
    work = tempfile.mkdtemp(prefix="legacy-icon-",
                             dir=os.path.expanduser("~/.tmp")
                             if os.path.isdir(os.path.expanduser("~/.tmp"))
                             else None)
    try:
        base = baseline_prerenders(work)
        ok = True
        for name in ("any", "dark", "tintable"):
            src = base[name]
            if src.size != (1024, 1024):
                sys.exit(f"FATAL: {name} 预渲染尺寸 {src.size}≠1024")
            if check_only:
                cand = Image.open(os.path.join(
                    APPICONSET, f"{name}.png")).convert("RGB")
            else:
                med = src.filter(ImageFilter.MedianFilter(3))
                cand = Image.fromarray(
                    deband(np.asarray(med), ref=np.asarray(src),
                           ref_maxdiff=MAXDIFF_MAX,
                           **DEBAND_METHOD[name]), "RGB")
            s = ssim180(src, cand)
            maxd = max(abs(x - y) for p, q in
                       zip(src.getdata(), cand.getdata())
                       for x, y in zip(p, q))
            bm = banding_metrics(np.asarray(cand))
            band_ok = all(bm[k] <= v for k, v in BAND_GATES[name].items())
            gate = s >= SSIM180_MIN and maxd <= MAXDIFF_MAX and band_ok
            ok = ok and gate
            print(f"{name}: SSIM180={s:.6f} (≥{SSIM180_MIN}) "
                  f"maxdiff={maxd} (≤{MAXDIFF_MAX}) "
                  f"band={bm} gates={BAND_GATES[name]} "
                  f"{'PASS' if gate else 'FAIL'}")
            if not check_only and gate:
                cand.save(os.path.join(APPICONSET, f"{name}.png"),
                          optimize=True)
                print(f"  wrote {name}.png "
                      f"{os.path.getsize(os.path.join(APPICONSET, name + '.png'))} B")
        if not ok:
            sys.exit("FATAL: 母版未过 SSIM180/maxdiff/色带门，"
                     "未写盘（--check 为已提交母版漂移）")
        print("legacy icon masters OK" + (" (check)" if check_only else ""))
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    main()

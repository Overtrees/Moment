#!/usr/bin/env python3
"""生成 legacy 扁平图标母版（中值去噪 + 256 色量化）入 AppIcon.appiconset。

合并形态（2026-12-15 用户裁定「合并+iphone-only」，账见
docs/reports/fix_ios_assets_car_slim_20261215.md）：iOS 26+
消费 .icon 图层栈实时玻璃渲染；旧系统消费同名 appiconset
的扁平图。扁平母版取自 accord 预渲染 fallback（三外观
1024），其带渲染器 ±1/通道独立噪声、熵极高；MedianFilter(3)
恰去该噪声，视觉无损（门：SSIM180≥0.99962、maxdiff≤7，
180=60pt@3x 实际最大显示档）。

量化（2026-12-19 包体积线）：中值去噪后 dark/tintable
再 256 色量化（dark=MAXCOVERAGE、tintable=
MEDIANCUT，均 FS 抖动），同门对基线复验；
any 蓝渐变四种量化器（MEDIANCUT/MAXCOVERAGE/
FASTOCTREE/LIBIMAGEQUANT）均不过门（SSIM180 最高
0.999256<0.99962 或 maxdiff>7），不量化、保持中值
母版。账见 docs/reports/impl_ipa_size_slim_20261219.md。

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

from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
ACCORD = os.path.expanduser("~/ios-native/bin/accord")
APPICONSET = os.path.join(HERE, "Assets.xcassets", "AppIcon.appiconset")
SSIM180_MIN = 0.99962
MAXDIFF_MAX = 7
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
                cand = src.filter(ImageFilter.MedianFilter(3))
                if name in ("dark", "tintable"):
                    pal = cand.quantize(
                        colors=256,
                        method=(Image.MAXCOVERAGE
                                if name == "dark"
                                else Image.MEDIANCUT),
                        dither=Image.FLOYDSTEINBERG)
                    cand = pal.convert("RGB")
                    cand.info["palette_image"] = pal
            s = ssim180(src, cand)
            maxd = max(abs(x - y) for p, q in
                       zip(src.getdata(), cand.getdata())
                       for x, y in zip(p, q))
            gate = s >= SSIM180_MIN and maxd <= MAXDIFF_MAX
            ok = ok and gate
            print(f"{name}: SSIM180={s:.6f} (≥{SSIM180_MIN}) "
                  f"maxdiff={maxd} (≤{MAXDIFF_MAX}) "
                  f"{'PASS' if gate else 'FAIL'}")
            if not check_only and gate:
                out_img = cand.info.get("palette_image", cand)
                out_img.save(os.path.join(APPICONSET, f"{name}.png"),
                             optimize=True)
                print(f"  wrote {name}.png "
                      f"{os.path.getsize(os.path.join(APPICONSET, name + '.png'))} B")
        if not ok:
            sys.exit("FATAL: 中值去噪母版未过 SSIM180/maxdiff 门，"
                     "未写盘（--check 为已提交母版漂移）")
        print("legacy icon masters OK" + (" (check)" if check_only else ""))
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    main()

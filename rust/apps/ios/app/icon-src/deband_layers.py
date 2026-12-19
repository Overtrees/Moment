#!/usr/bin/env python3
"""moment.icon 背景图层去色带：background-{dark,light}.png 原位处理。

图层源变更后重跑本脚本，再跑 gen_legacy_icon.py 重生 legacy
母版。--check 只报色带量测不写盘。方法与门见 icon_deband.py。
"""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from icon_deband import banding_metrics, deband

HERE = os.path.dirname(os.path.abspath(__file__))
# 抖动法按面选（与 gen_legacy_icon.DEBAND_METHOD 同口径）。
LAYERS = {
    "background-dark.png": {"method": "bayer"},
    "background-light.png": {"method": "blue", "block": 4},
}


def main():
    check_only = "--check" in sys.argv[1:]
    for name, kw in LAYERS.items():
        path = os.path.join(HERE, "moment.icon", "Assets", name)
        im = Image.open(path).convert("RGBA")
        rgb = np.asarray(im.convert("RGB"))
        before = banding_metrics(rgb, y1=1024)
        print(f"{name}: before {before}")
        if check_only:
            continue
        out = deband(rgb, **kw)
        after = banding_metrics(out, y1=1024)
        maxd = int(np.abs(out.astype(int) - rgb.astype(int)).max())
        print(f"  after {after} maxdiff={maxd}")
        res = Image.fromarray(out, "RGB").convert("RGBA")
        res.putalpha(im.getchannel("A"))
        res.save(path, optimize=True)
        print(f"  wrote {name} {os.path.getsize(path)} B")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""子页落定门合成对照（线 B，folded 175.3 三候选盲点）。

stub xcrun 模拟 Duo 截图面：默认面截图失败（无 LCD
primary 名）、display=1 为折叠面、display=3 为展开面
（尺寸异于决策行 win=）。逐例锁行为：
A 过渡帧钮顶 175.3 冻结（双拍同图像素稳定）——内容锚
  须拒（未落定），旧稳定性单独口径会放行（负对照）。
B 过渡帧后落定帧钮顶 188——须落定，且选面认 display=1。
C 全面截图失败——须未落定（旧口径回落行稳定放行，
  负对照：本例旧机制必假绿）。
D 只有异面（display=3 尺寸）可拍——win 对账须拒。
合成图几何按 rail_center_scan 口径构造（466pt @2x，
钮圆径 46、钮心距右缘 48 认产品令牌解析值）。
"""
import os
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import scan_tokens as tok  # noqa: E402

S = 2
W_PT, H_PT = 466, 1000
BG = (240, 240, 240)
BTN = (200, 200, 205)
INK = (40, 40, 40)


def frame(btn_top):
    rail = tok.duo_rail_tokens()
    im = Image.new("RGB", (W_PT * S, H_PT * S), BG)
    d = ImageDraw.Draw(im)
    cx = W_PT - rail["railCenterFromTrailing"]
    r = 23
    d.ellipse([(cx - r) * S, btn_top * S,
               (cx + r) * S, (btn_top + 2 * r) * S], fill=BTN)
    d.rectangle([(cx - 8) * S, (btn_top + 18) * S,
                 (cx + 8) * S, (btn_top + 28) * S], fill=INK)
    # 内容卡面（页头带外，避免稳定判读只认钮）
    d.rectangle([20 * S, 320 * S, 360 * S, 700 * S],
                fill=(225, 225, 228))
    return im


def wrong_face():
    return Image.new("RGB", (951 * S, 669 * S), BG)


STUB = """#!/usr/bin/env bash
# xcrun stub: simctl get_app_container / io screenshot
if [ "$2" = "get_app_container" ]; then echo "$STUB_CONTAINER"; exit 0; fi
# io <udid> screenshot [--display=N] <file>
shift 3
disp=""
for a in "$@"; do case "$a" in --display=*) disp="${a#--display=}";; esac; done
file="${@: -1}"
n=$(cat "$STUB_COUNT" 2>/dev/null || echo 0); n=$((n+1)); echo "$n" > "$STUB_COUNT"
case "$STUB_MODE:$disp" in
  *:default|"*:") [ "$STUB_MODE" = "allfail" ] && exit 1; exit 1;;
esac
if [ "$STUB_MODE" = "allfail" ]; then exit 1; fi
if [ "$disp" = "3" ]; then cp "$STUB_WRONG" "$file"; exit 0; fi
if [ "$disp" = "1" ]; then
  if [ "$STUB_MODE" = "wrongonly" ]; then exit 1; fi
  # settle 模式：第 3 拍起落定帧（前两拍过渡冻结）
  if [ "$STUB_MODE" = "settle" ] && [ "$n" -ge 3 ]; then cp "$STUB_SETTLED" "$file";
  else cp "$STUB_TRANS" "$file"; fi
  exit 0
fi
exit 1
"""


def run_case(mode, budget=14):
    td = tempfile.mkdtemp()
    cont = os.path.join(td, "container")
    diag = os.path.join(cont, "Library/Application Support/diag")
    os.makedirs(diag)
    with open(os.path.join(diag, "today.json"), "w") as f:
        f.write('{"msg":"SUBPAGE tier=compact win=466x1000 '
                'cap=720 scale=1.0 align=rail railC=48 '
                'twoCol=0 stack=0 usable=334 col=wide '
                'page=Settings src=subpage"}\n')
    paths = {}
    for name, im in [("trans", frame(175.3)),
                     ("settled", frame(188)),
                     ("wrong", wrong_face())]:
        p = os.path.join(td, name + ".png")
        im.save(p)
        paths[name] = p
    stub = os.path.join(td, "xcrun")
    with open(stub, "w") as f:
        f.write(STUB)
    os.chmod(stub, 0o755)
    env = dict(os.environ)
    env.update({
        "PATH": td + ":" + env["PATH"],
        "STUB_CONTAINER": cont,
        "STUB_COUNT": os.path.join(td, "count"),
        "STUB_MODE": mode,
        "STUB_TRANS": paths["trans"],
        "STUB_SETTLED": paths["settled"],
        "STUB_WRONG": paths["wrong"],
        "SIM_SETTLE_BUDGET": str(budget),
        "PYBIN": sys.executable,
    })
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    script = (
        "source scripts/sim_ci_lib.sh; "
        "wait_subpage_align UDID rail '' Settings")
    r = subprocess.run(["bash", "-c", script], cwd=root, env=env,
                       capture_output=True, text=True, timeout=120)
    return r.returncode, (r.stdout + r.stderr).strip()


def main():
    cases = [
        # (mode, 期望 rc, 说明, 输出须含)
        ("frozen", 1, "A frozen-transition anchor-rejects",
         "visual not settled"),
        ("settle", 0, "B transition-then-settled display1",
         "face=display1"),
        ("allfail", 1, "C all-shots-fail no-fallback",
         "no face matches"),
        ("wrongonly", 1, "D wrong-face-only win-rejects",
         "no face matches"),
    ]
    fails = 0
    for mode, want_rc, label, needle in cases:
        rc, out = run_case(mode)
        ok = rc == want_rc and needle in out
        print(f"{label}: {'PASS' if ok else 'FAIL'} rc={rc}")
        if not ok:
            print(out[-1500:])
        fails += 0 if ok else 1
    print(f"SUBPAGE-SETTLE-TEST {'FAIL' if fails else 'PASS'} "
          f"{len(cases) - fails}/{len(cases)}")
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())

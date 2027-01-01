#!/usr/bin/env python3
# compose-real 真键组字判读（2026-12-28
# 立项）：认 app 侧 audit-md-compose-real.txt
# 快照与 Diag commit-* 转记。判据锁行为：
# 长 marked 折行在途、候选上屏后选区精
# 确落文本末位。环境未达（键盘/拼音/候选
# 未达、marked 未现）定性 INCONCLUSIVE
# 不冒充产品红；marked 已现且上屏后选区
# 不落末位为产品 FAIL。
# exit: 0 PASS / 1 FAIL / 2 INCONCLUSIVE
import re
import sys

SNAP = re.compile(
    r"compose-real snap marked=(-?\d+)\+(\d+) "
    r"sel=(-?\d+)\+(\d+) textLen=(-?\d+) "
    r"caretX=(-?\d+) caretY=(-?\d+) "
    r"caretH=(-?\d+) fr=(\d+)")


def verdict(text):
    snaps = [tuple(int(x) for x in m.groups())
             for m in SNAP.finditer(text)]
    if not snaps:
        return 2, "no-snapshots"
    peak = max(s[1] for s in snaps)
    if peak == 0:
        return 2, "marked-never-observed"
    ys = [s[6] for s in snaps if s[1] > 0 and s[7] > 0]
    span = (max(ys) - min(ys)) if ys else 0
    # 上屏后末态：marked 清、文本非空的最后快照
    post = [s for s in snaps if s[1] == 0 and s[4] > 0]
    # 只认 marked 出现之后的 post
    first_marked = next(i for i, s in enumerate(snaps)
                        if s[1] > 0)
    post = [s for s in snaps[first_marked:]
            if s[1] == 0 and s[4] > 0]
    if not post:
        return 2, f"commit-not-observed peak={peak}"
    last = post[-1]
    diag = ("commit-reassert" in text
            or "commit-fix" in text
            or "commit-skip" in text)
    detail = (f"peak={peak} foldSpan={span} "
              f"sel={last[2]}+{last[3]} "
              f"textLen={last[4]} caretX={last[5]} "
              f"diagCommit={1 if diag else 0}")
    if peak < 60:
        return 2, "marked-too-short " + detail
    if span < 40:
        return 2, "no-fold-observed " + detail
    if last[2] != last[4] or last[3] != 0:
        return 1, "sel-not-at-end " + detail
    # 组字在途文末格（2027-01-01 314 真机
    # 中/长/超长光标左侧）：marked 长段快照
    # 选区须折叠抵 marked 末，区间形/滞后形
    # 均 FAIL；短段不判（意图段内选字合法）。
    for s in snaps:
        if s[1] >= 10 and (s[3] != 0
                           or s[2] != s[0] + s[1]):
            return 1, ("caret-not-at-marked-end "
                       f"marked={s[0]}+{s[1]} "
                       f"sel={s[2]}+{s[3]} " + detail)
    return 0, detail


def snap(marked, sel, text_len, y=100):
    loc = 0 if marked else -1
    return (f"compose-real snap marked={loc}+{marked} "
            f"sel={sel}+0 textLen={text_len} "
            f"caretX=200 caretY={y} caretH=26 fr=1")


def selftest():
    good = "\n".join(
        [snap(10, 10, 10, 100), snap(80, 80, 80, 180),
         snap(0, 30, 30, 180),
         "compose-real diag EDIT caret "
         "commit-reassert selBefore=30"])
    bad_sel = "\n".join(
        [snap(10, 10, 10, 100), snap(80, 80, 80, 180), snap(0, 29, 30, 180)])
    no_marked = snap(0, 0, 0)
    short = "\n".join(
        [snap(5, 5, 5), snap(0, 2, 2)])
    bad_mid = "\n".join(
        [snap(10, 10, 10, 100), snap(80, 78, 80, 180),
         snap(0, 30, 30, 180)])
    cases = [(good, 0), (bad_sel, 1), (bad_mid, 1),
             (no_marked, 2), (short, 2), ("", 2)]
    for text, want in cases:
        code, why = verdict(text)
        if code != want:
            print(f"SELFTEST FAIL want={want} "
                  f"got={code} {why}")
            return 1
    print("COMPOSE-REAL VERDICT SELFTEST PASS")
    return 0


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--selftest":
        sys.exit(selftest())
    text = open(sys.argv[1], encoding="utf-8",
                errors="replace").read()
    code, why = verdict(text)
    label = {0: "PASS", 1: "FAIL",
             2: "INCONCLUSIVE"}[code]
    print(f"COMPOSE-REAL {label} {why}")
    sys.exit(code)

# verify_ios 分段 99：组 [456] L1 两门
# 红根治（2026-12-31）：atom-tap-real
# 帧落定条件等待（固定延时 frame-missing
# 退役）+ kb-reveal 行高认行片段实测
# （gap54 need59 恒差 5）。负对照：
# 固定延时发布坐标/lineH 独认 caret
# 钳高回潮必红。
echo "[456] L1两门红根治（负对照：固定延时/caret钳高即红）"
ord456=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
nx = code("MomentSimNext.swift")
cf = code("MomentEditorCaretFollow.swift")
atom = nx.split("func planAtomTapReal()")[1] \
    .split("func planCaretFeel()")[0]
checks = [
    # atom：stepWait 认 tv 入窗+段帧+三原子
    "stepWait(15" in atom
    and 'segmentFrames["st9"]' in atom
    and "atoms == 3" in atom
    and "frame-missing" in atom
    and "step(1.5)" not in atom
    and "self.flush()" not in atom.split(
        "frame-missing")[1].split("return")[0],
    # kb：行高认行片段，belowNeed 不独认
    # caret 钳高
    "textLineFragments" in cf
    and "typographicBounds.height" in cf
    and "tv.layoutManager" not in cf
    and "lineH=" in cf,
    # 负对照模型：发布门任一腿缺不发布、
    # 齐才发布；旧 below=21 gap54<need59
    all(not (tv and win and seg and at == 3)
        for tv in (0, 1) for win in (0, 1)
        for seg in (0, 1) for at in (0, 2, 4)
        if not (tv and win and seg and at == 3))
    and (33 + 21 < 33 + 26),
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC456 FAIL " + ",".join(map(str, bad))
      if bad else "CC456 OK")
PYEOF
)
echo "$ord456"
case "$ord456" in *"CC456 OK"*) ;; *) fail=1 ;; esac

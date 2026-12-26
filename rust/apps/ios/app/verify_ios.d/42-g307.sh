# verify_ios 分段 42（合入撞号顺延）：组 [307]（menudel 锚定落账/wrap 新鲜坐标锁）。
echo "[307] menudel选区锚认段起点+子串身份+落账回读/wrap逐序fresh坐标命中验证去重（负对照：环境光标base回潮/waitUntil静默放行/target2逐tick刷行回潮即红）"
ord307=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
cp = strip("MomentSimCalloutParity.swift")
cj = strip("MomentSimCaretJump.swift")
wf = open("../../../../.github/workflows/ios-simulator.yml").read()
checks = {
  # menudel 锚认段表起点+子串身份，环境光标 base 不回潮
  "menudel_anchor": "func selectMenuDel" in cp
      and 'forBlockId: "sa-x-m1")?.range.location' in cp
      and "let base = tv.selectedRange.location" not in cp,
  # 超时显式回 false 记 FAIL，不静默放行
  "wait_settled": "func waitSettled" in cp
      and "menudel-word-delete\", false, \"anchor" in cp
      and "menudel-para-delete\", false, \"anchor" in cp,
  # wrap 逐序 fresh 发布+命中身份验证+去重，target2 刷行退役
  "wrap_fresh": "wraptap fresh" in cj
      and "closestPosition" in cj
      and "freshPublished" in cj
      and "wraptap target2" not in cj,
  # workflow 认 fresh seq 坐标 tap/补 tap
  "workflow_fresh": 'wraptap fresh seq=$WANT' in wf
      and "wraptap target2" not in wf,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord307" ] && ok "CC307 menudel锚定/wrap新鲜坐标在位" \
  || bad "CC307 缺项：$ord307"

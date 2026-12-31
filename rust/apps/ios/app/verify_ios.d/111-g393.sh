# verify_ios 分段 111：组 [393] compose-real
# 真键组字景立项（2026-12-28 用户裁定）：
# XCUITest 拼音逐键真点按走系统 IME，
# app 景只 setup+快照零注入，随
# caret-anchor 定向同跑 L1。负对照：
# 注入回潮（setMarkedText/insertText 入
# compose 面）/选景脱钩/verdict 自测
# 失效任一即红。
echo "[393] compose-real 真键组字接线（负对照：程序化注入回潮/选景脱钩即红）"
ord393=$(python3 - <<'PYEOF'
def rd(p):
    return open(p, encoding="utf-8").read()
sim = "\n".join(ln for ln in rd("MomentSimComposeReal.swift").split("\n") if not ln.lstrip().startswith("//"))
scenes = rd("MomentSimScenes.swift")
audit = rd("MomentSimAuditMd.swift")
uitest = rd("../uitests/MomentUITests/ComposeRealTests.swift")
proj = rd("../uitests/MomentUITests.xcodeproj/project.pbxproj")
wf = rd("../../../../.github/workflows/ios-simulator.yml")
ci = rd("../../../../scripts/compose_real_ci.sh")
checks = {
  "scene_dispatch": '"compose-real"' in scenes
      and "planComposeReal()" in audit
      and 'case "compose-real": return "compose-real"' in audit,
  "app_zero_injection": "setMarkedText" not in sim
      and "insertText" not in sim
      and "selectedRange =" not in sim,
  # 改判血统（2026-12-31 整替）：commit 决策行整删，快照认 marked-call/compose-geo。
  "snapshot_diag": "compose-real snap" in sim
      and "marked-call" in sim
      and "compose-geo" in sim
      and "audit-md-compose-real.txt" in sim,
  "uitest_real_keys": "app.keys[String(ch)]" in uitest
      and "key.tap()" in uitest
      and "insertText" not in uitest
      and "typeText" not in uitest,
  "uitest_no_target_app": "bundle.ui-testing" in proj
      and "TEST_TARGET_NAME" not in proj
      and "com.canopies.moment.uitests" in proj,
  "ci_selection_coupled": '",caret-anchor,"' in wf
      and "COMPOSE_REAL" in wf
      and "compose_real_ci.sh" in wf,
  "ci_verdict_gated": "compose_real_verdict.py --selftest" in ci
      and "INCONCLUSIVE" in ci
      and "xcodebuild test" in ci,
  "mutation_red": "setMarkedText" in (
      sim + "setMarkedText")
      and '",caret-anchor,"' not in wf.replace(
          '",caret-anchor,"', '",other,"'),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord393" | grep -qv '=1$'; then
  bad "393 compose-real 接线锁未过：$ord393"
else
  ok "393 compose-real 真键组字接线+零注入+选景耦合"
fi

# verify_ios 分段 99：组 [486]（汇合改判，原[485]与caret撞号；滚动残差
# 分责诊断臂锁，2027-01-01 309：308 三
# 篇 finger p95=20.8、band167_25 resid
# 约 96% 无账）。负对照：臂默认开/玻璃面
# 漏接/状态栏评估漏早退/臂态不入会话行/
# 合成 census 逐帧跑/桥白名单漏键即红。
echo "[486] 残差分责诊断臂G玻璃整关+S状态栏整关+H120Hz提示+合成census（负对照：默认开/漏接/臂态不入账即红）"
ord486=$(python3 - <<'PYEOF'
arm = open("MomentScrollArm.swift").read()
glass = open("MomentGlass.swift").read()
sb = open("MomentStatusBarEngine.swift").read()
perf = open("MomentHomePerf.swift").read()
bridge = open("MomentBridgeSettingsTools.swift").read()

# 判别矩阵行为模型：Δ 判读三分支
def verdict(p95_off, resid_off, resid_on):
    if p95_off <= 16.7 or resid_off <= resid_on * 0.5:
        return "glass-source"
    if resid_off >= resid_on * 0.8:
        return "glass-falsified"
    return "inconclusive"

cases = {
  "matrix_glass_source":
      verdict(16.7, 240, 250) == "glass-source"
      and verdict(20.8, 100, 250) == "glass-source",
  "matrix_falsified":
      verdict(20.8, 230, 250) == "glass-falsified",
  "matrix_inconclusive":
      verdict(20.8, 170, 250) == "inconclusive",
}
checks = {
  **cases,
  "arms_default_off":
      'glassOffKey = "moment.diagGlassOff"' in arm
      and 'sbOffKey = "moment.diagSbOff"' in arm
      and "bool(forKey: glassOffKey)" in arm
      and "bool(forKey: sbOffKey)" in arm,
  "glass_all_faces_gated":
      glass.count("ScrollDiagArms.glassOff") >= 7
      and "ultraThinMaterial" in glass,
  "sb_early_return":
      "if ScrollDiagArms.sbOff" in sb
      and '"sbSkip"' in sb,
  "arm_snapshot_in_session":
      "armSnapshot = ScrollDiagArms.snapshotFields()"
          in perf
      and perf.count("armSnapshot +") == 2
      and "armGlass=" in arm and "armSb=" in arm,
  "census_finish_only":
      perf.count("CompositeCensus.fields()") == 2
      and "compLayers=" in arm
      and "compTranslucent=" in arm
      and "compFilter=" in arm,
  "bridge_registry":
      bridge.count('"moment.diagGlassOff"') >= 2
      and bridge.count('"moment.diagSbOff"') >= 2
      and bridge.count('"moment.diag120Hz"') >= 2,
  "hz120_arm":
      'hz120Key = "moment.diag120Hz"' in arm
      and "armHz=" in arm
      and "preferredFrameRateRange" in perf
      and "minimum: 80, maximum: 120, preferred: 120"
          in perf,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord486" ] && ok "CC486 残差分责诊断臂在位" \
  || bad "CC486 缺项：$ord486"

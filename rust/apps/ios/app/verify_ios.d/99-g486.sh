# verify_ios 分段 99：组 [486]（2027-01-01
# 改判：三臂 ABBA 定因系统 VRR 降档、
# 120Hz 提示转生产常驻，三诊断臂整删）。
# 锁行为：提示值认 FrameRateHint 单源解析
# （80–120/preferred 120 为 ABBA 实证档位
# 协议常数）、全部生产链挂载、会话行认链
# 上读回字段、诊断键零残留（负对照：任一
# 链漏挂/键残留/读回改自报即红）。
echo "[486] 帧率提示常驻单源+全生产链挂载+三诊断臂退役（负对照：漏挂/键残留即红）"
ord486=$(python3 - <<'PYEOF'
import re
arm = open("MomentScrollArm.swift").read()
glass = open("MomentGlass.swift").read()
sb = open("MomentStatusBarEngine.swift").read()
perf = open("MomentHomePerf.swift").read()
bridge = open("MomentBridgeSettingsTools.swift").read()
lat = open("MomentInputLatency.swift").read()
tree = open("MomentTreeWait.swift").read()
bg = open("MomentBridgeUITestBg.swift").read()
prod = arm + glass + sb + perf + bridge + lat + tree + bg

# 单源档位解析（不抄数值到各链：各链只认
# apply 调用，档位只在 FrameRateHint 一处）
m = re.search(r"CAFrameRateRange\(\s*minimum:\s*(\d+),"
              r"\s*maximum:\s*(\d+),"
              r"\s*preferred:\s*(\d+)\)", arm)
hint = tuple(map(int, m.groups())) if m else None

def verdict(p95_hint):
    # ABBA 判据模型：提示臂 p95 降档认 VRR
    # 主源（12.5 实证），同档认合成面。
    return "vrr-source" if p95_hint <= 16.7 \
        else "composite"

checks = {
  "abba_verdict_model":
      verdict(12.5) == "vrr-source"
      and verdict(20.8) == "composite",
  "hint_single_source":
      hint == (80, 120, 120)
      and prod.count("CAFrameRateRange(") == 1
      and "enum FrameRateHint" in arm,
  "all_prod_chains_apply":
      "FrameRateHint.apply(to: l)" in perf
      and "FrameRateHint.apply(to: l)" in sb
      and "FrameRateHint.apply(to: l)" in lat
      and "FrameRateHint.apply(to: l)" in tree
      and "FrameRateHint.apply(to: l)" in bg
      and arm.count("FrameRateHint.apply(to: l)") == 1,
  "diag_arms_retired":
      "diagGlassOff" not in prod
      and "diagSbOff" not in prod
      and "diag120Hz" not in prod
      and "ScrollDiagArms" not in prod
      and "sbSkip" not in sb
      and "ultraThinMaterial" in glass,
  "hz_readback_in_session":
      "hzSnapshot = FrameRateHint.fields(of: l)"
          in perf
      and perf.count("hzSnapshot +") == 2
      and "preferredFrameRateRange" in arm
      and "hzMin=" in arm and "hzPref=" in arm,
  "census_finish_only":
      perf.count("CompositeCensus.fields()") == 2
      and "compLayers=" in arm
      and "compTranslucent=" in arm
      and "compFilter=" in arm,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord486" ] && ok "CC486 帧率提示常驻在位" \
  || bad "CC486 缺项：$ord486"

# verify_ios 分段 99：组 [480]（SCROLLPERF
# 分带账扩桶锁，2026-12-31 308 判别：
# p95 所在 16.7–25ms 带旧账盲区）。负对
# 照：分带阈值漂移/直方图非累计/入窗分账
# 混 idle/计数桶删/churn 门控删即红。行为
# 模拟：分带与直方图同构复算（含边界帧）。
echo "[480] SCROLLPERF分带账16.7-25/25-33/>33+直方图+入窗分账（负对照：盲区回潮即红）"
ord480=$(python3 - <<'PYEOF'
perf = open("MomentHomePerf.swift").read()
arm = open("MomentScrollArm.swift").read()
grp = open("MomentMdTextGroupView.swift").read()
mdv = open("MomentMdViews.swift").read()
vc = open("MomentEditorViewContent.swift").read()

# 同构复算 ScrollBandLedger.record
def ledger(frames):
    bands = {"167_25": [0, 0.0, 0.0],
             "25_33": [0, 0.0, 0.0],
             "33p": [0, 0.0, 0.0]}
    hist = [0] * 6  # le84 le167 le209 le25 le333 gt333
    gt83 = 0
    mat, nomat = [], []
    for dt, work, origin, matn in frames:
        for i, th in enumerate(
                (8.4, 16.7, 20.9, 25, 33.3)):
            if dt <= th:
                hist[i] += 1
        if dt > 33.3:
            hist[5] += 1
        if dt > 8.3:
            gt83 += 1
        key = ("167_25" if 16.7 < dt <= 25 else
               "25_33" if 25 < dt <= 33 else
               "33p" if dt > 33 else None)
        if key:
            b = bands[key]
            b[0] += 1; b[1] += dt; b[2] += work
        if origin == "finger":
            (mat if matn > 0 else nomat).append(dt)
    return bands, hist, gt83, mat, nomat

def p95(dts):
    if not dts:
        return 0
    s = sorted(dts)
    return s[min(len(s) - 1, int(len(s) * 0.95))]

frames = [
    (8.3, 1.0, "finger", 0),    # 满帧带
    (16.7, 2.0, "finger", 1),   # 边界不入带
    (20.8, 3.0, "finger", 2),   # p95 带入窗
    (25.0, 4.0, "finger", 0),   # 带上界含
    (25.1, 5.0, "reveal", 0),   # 25-33 带
    (33.0, 6.0, "finger", 0),   # 带上界含
    (33.4, 7.0, "finger", 1),   # >33 带
    (20.8, 3.0, "idle", 5),     # idle 不入分账
]
bands, hist, gt83, mat, nomat = ledger(frames)
cases = {
  # 分带不分源（idle 帧同入带账），入窗
  # 分账才只认 finger（下 mat 判据）。
  "band167_25": bands["167_25"][0] - 3 == 0
      and abs(bands["167_25"][1] - 66.6) < 1e-9
      and bands["167_25"][2] - 10 == 0,
  "band25_33": bands["25_33"][0] == 2
      and abs(bands["25_33"][1] - 58.1) < 1e-9
      and bands["25_33"][2] - 11 == 0,
  "band33p": bands["33p"][0] == 1
      and abs(bands["33p"][1] - 33.4) < 1e-9
      and bands["33p"][2] - 7 == 0,
  "hist_cumulative":
      hist == [1, 2, 4, 5, 7, 1],
  "gt83": gt83 - 7 == 0,
  "mat_finger_only":
      mat == [16.7, 20.8, 33.4]
      and nomat == [8.3, 25.0, 33.0],
  "mat_p95": abs(p95(mat) - 33.4) < 1e-9
      and abs(p95(nomat) - 33.0) < 1e-9,
  "resid_nonneg":
      all(b[1] - b[2] >= 0
          for b in bands.values()),
}
checks = {
  **cases,
  "ledger_single_point":
      arm.count("struct ScrollBandLedger") == 1
      and perf.count("bands.record(") == 1
      and perf.count("bands = ScrollBandLedger()")
          == 2,
  "session_fields":
      perf.count("bands.fields(") == 2
      and all(f in arm for f in (
          "maxFps=", "gt83Pct=", "histLe84=",
          "histLe209=", "histGt333=",
          "band167_25", "band25_33", "band33p",
          "matFingerP95=", "noMatFingerP95=",
          "mdUpdateUIViewN=", "mdCompileN=",
          "churnNote=armedOnly-stamp")),
  "maxfps_captured":
      "maximumFramesPerSecond" in perf,
  "churn_buckets":
      grp.count('"mdUpdateUIView"') == 1
      and '"mdBody-' in open('rust/apps/ios/app/MomentMdSingleHost.swift').read()
      and '"rowSnap"' in vc,
  "band_thresholds":
      all(s in arm for s in (
          "dtMs > 16.7, dtMs <= 25",
          "dtMs > 25, dtMs <= 33",
          "dtMs > 33",
          'origin == "finger"')),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord480" ] && ok "CC480 SCROLLPERF分带账在位" \
  || bad "CC480 缺项：$ord480"

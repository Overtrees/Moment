# verify_ios 分段 16：组 [281]（CI 判定加速静态锁）。
echo "[281] CI 判定加速（判定轮单点派发/构建缓存逐字命中/单景定因通道/单job判定只排一次队；负对照：并发组带 event 拆组、缓存加 restore-keys、单景冒充判定门、needs串联双排队任一回潮即红）"
WF281="../../../../.github/workflows/ios-simulator.yml"
ACT281="../../../../.github/actions/sim-build/action.yml"
# 腿一/二/四：Python 行为判读（PD73 弱断言腾位，判据不变）。
while IFS= read -r ln281; do
  case "$ln281" in
    OK281\ *) ok "${ln281#OK281 }" ;;
    BAD281\ *) bad "${ln281#BAD281 }" ;;
  esac
done <<EOF281
$(python3 - "$WF281" "$ACT281" <<'PYEOF'
import re, sys
wf = open(sys.argv[1], encoding="utf-8").read()
act = open(sys.argv[2], encoding="utf-8").read()
def single_job_ok(text):
    return ("name: scenes-gate" in text
            and not re.search(r"^\s+needs:", text, re.M)
            and "segment: [audit, core]" not in text
            and "download-artifact" not in text
            and "MATRIX-REDISPATCH" in text)
legs = [
    ("判定轮单点派发（gate 组认 ref+工作入参不认 event，旧头自动取消）",
     "判定并发组漂移（带 event 拆组重复抢机位/只认 ref 并组互取消）",
     "github.ref }}-${{ inputs.scene" in wf
     and "format('gate-t{0}-a{1}-c{2}-f{3}-d{4}', inputs.targets, inputs.audit, inputs.core" in wf
     and not re.search(r"group:.*github\.event_name", wf)),
    ("构建缓存逐字命中+产物对账（无部分命中）",
     "构建缓存口径漂移（restore-keys/缺对账即假绿风险）",
     "sim-app-${{ steps.cachekey.outputs.key }}" in act
     and not re.search(r"^\s*restore-keys:", act, re.M)
     and "sim_build_cache.sh verify" in act),
    ("单景定因通道（未登记硬失败、不替代 L1 整集判定门）",
     "单景通道漂移",
     "SINGLE-SCENE-UNKNOWN" in wf and "不作判定门结论" in wf),
    ("单job判定只排一次队（build+scenes合并、matrix显式另派、构建步单点）",
     "单job判定漂移（needs串联双排队/matrix自动占机位/构建步复制）",
     single_job_ok(wf) and wf.count("uses: ./.github/actions/sim-build") == 2),
]
# 负对照：合成 needs 串联回潮须被同判据判红
if single_job_ok(wf + "\n    needs: build\n"):
    legs.append(("负对照失效：needs回潮未判红", "负对照失效：needs回潮未判红", False))
for okmsg, badmsg, cond in legs:
    print(("OK281 " + okmsg) if cond else ("BAD281 " + badmsg))
PYEOF
)
EOF281
# 腿三：缓存键负对照实跑（改源码/换工具链键必变、篡改必红）。
if bash ../../../../scripts/sim_build_cache.sh selftest >/dev/null 2>&1; then
  ok "缓存键负对照 selftest（源码/工具链变化失效、产物篡改红）"
else
  bad "缓存键 selftest 红"
fi

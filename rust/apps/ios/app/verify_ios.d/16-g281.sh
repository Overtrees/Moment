# verify_ios 分段 16：组 [281]（CI 判定加速静态锁）。
echo "[281] CI 判定加速（判定轮单点派发/构建缓存逐字命中/单景定因通道；负对照：并发组回按 inputs 拆分、缓存加 restore-keys 部分命中、单景冒充判定门任一回潮即红）"
WF281="../../../../.github/workflows/ios-simulator.yml"
# 腿一：判定并发组只认 ref（gate），单景/probe 自成组。
if grep -q "github.ref }}-\${{ inputs.scene" "$WF281" \
   && grep -q "'gate'" "$WF281" \
   && ! grep -q 'inputs.targets }}-${{ inputs.audit' "$WF281"; then
  ok "判定轮单点派发（gate 组认 ref，旧头自动取消）"
else
  bad "判定并发组漂移（回按 inputs 拆分即同头重复轮回潮）"
fi
# 腿二：构建缓存逐字命中（无 restore-keys）+ 键/对账单点脚本。
if grep -q 'sim-app-${{ steps.cachekey.outputs.key }}' "$WF281" \
   && ! grep -qE '^[[:space:]]*restore-keys:' "$WF281" \
   && grep -q 'sim_build_cache.sh verify' "$WF281"; then
  ok "构建缓存逐字命中+产物对账（无部分命中）"
else
  bad "构建缓存口径漂移（restore-keys/缺对账即假绿风险）"
fi
# 腿三：缓存键负对照实跑（改源码/换工具链键必变、篡改必红）。
if bash ../../../../scripts/sim_build_cache.sh selftest >/dev/null 2>&1; then
  ok "缓存键负对照 selftest（源码/工具链变化失效、产物篡改红）"
else
  bad "缓存键 selftest 红"
fi
# 腿四：单景通道在位且明示不替代判定门。
if grep -q 'SINGLE-SCENE-UNKNOWN' "$WF281" \
   && grep -q '不作判定门结论' "$WF281"; then
  ok "单景定因通道（未登记硬失败、不替代 L1 整集判定门）"
else
  bad "单景通道漂移"
fi

#!/bin/bash
# 判定派发前编译预检（2026-12-28 接入）：以模拟器构建
# 同款双 -D（MOMENT_SIM_SCREENSHOTS + MOMENT_BRIDGE_TESTS）
# 对 app 全集（除 widget appex 专属三件
# LiveOpsWidget/HomeWidgets/HomeWidgetsBody，
# 与生产主 App 链接集同口径；appex 四源类型检
# 认 10-tail 编译遍/收口实跑，不在此冒充）+ bindings 跑整模块
# -typecheck，排队前拦 sim-only/桥测试代码编译红——此类红
# 生产直编不编入、判定轮付完机位排队才在构建步暴露
# （252 头先例）。绿不作判定证据、不替代 L1 门（口径见
# docs/GATES.md 4.6）；红即不派判定轮，先修后重跑本预检。
#
# 参数单源：双 -D 与 appex 排除件自 revyl-sim-build.sh
# 主编译行抽取并断言恰为期望对，漂移即红、不静默跟随；
# 工具链路径与 build-app2.sh 同构（$HOME/ios-native）。
# 差异如实：device 目标代 sim 目标（构建机无 sim SDK，
# 全仓无 targetEnvironment(simulator) 条件代码，类型错误
# 面等价；sim 独有 API 可用性不在覆盖内）；只 typecheck
# 不链接（链接/actool/SSU 收割不在覆盖内）。
#
# 用法（构建机串行令牌内执行，约 2–3.5 分钟全量）：
#   bash scripts/sim_typecheck_preflight.sh
#   bash scripts/sim_typecheck_preflight.sh --self-test
# --self-test：隔离副本注入 sim/桥两型门控错误须双红定位，
# 外加文件集抽空、双 -D 缺一两格守卫负对照；随本脚本变更
# 必跑、周核销并跑，不进每轮热路径。
#
# 每次运行追加一行决策行到日志（默认
# $HOME/ios-native/sim-typecheck-preflight.log，保留最近
# 500 行轮转）：时间/头哈希/文件数/error 数/墙钟/结论。
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="${PREFLIGHT_APP_DIR:-$ROOT/rust/apps/ios/app}"
BINDINGS="${PREFLIGHT_BINDINGS:-$ROOT/rust/apps/ios/bindings/moment_ffi.swift}"
REVYL="${PREFLIGHT_REVYL:-$ROOT/scripts/revyl-sim-build.sh}"
TC="${PREFLIGHT_TC:-$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04}"
SDK="${PREFLIGHT_SDK:-$HOME/ios-native/iPhoneOS27.2.sdk}"
RD="${PREFLIGHT_RD:-$HOME/ios-native/swift-resource}"
MODS="${PREFLIGHT_MODS:-$HOME/ios-native/mods}"
LOG="${MOMENT_PREFLIGHT_LOG:-$HOME/ios-native/sim-typecheck-preflight.log}"
HEAD_SHA="$(git -C "$ROOT" rev-parse --short=8 HEAD 2>/dev/null || echo unknown)"

decision() { # verdict files errors wall
  local line
  line="PREFLIGHT src=sim-typecheck ts=$(date -u +%Y-%m-%dT%H:%M:%SZ) head=$HEAD_SHA files=$2 errors=$3 wall=$4s verdict=$1"
  echo "$line"
  if mkdir -p "$(dirname "$LOG")" 2>/dev/null; then
    echo "$line" >> "$LOG" 2>/dev/null || true
    # 轮转：只留最近 500 行，不堆积
    if [ "$(wc -l < "$LOG" 2>/dev/null || echo 0)" -gt 500 ]; then
      tail -500 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
    fi
  fi
}

# ---- 守卫：双 -D 与排除件自 revyl 单源抽取 + 期望断言 ----
guard_flags() {
  [ -f "$REVYL" ] || { echo "FATAL: revyl-sim-build.sh 缺失: $REVYL" >&2; return 1; }
  local main_line flags skip
  main_line="$(grep -E 'num-threads.*-D MOMENT_' "$REVYL" | head -1)"
  flags="$(echo "$main_line" | grep -oE '\-D MOMENT_[A-Z_]+' | sort -u | tr '\n' ' ')"
  if [ "$flags" != "-D MOMENT_BRIDGE_TESTS -D MOMENT_SIM_SCREENSHOTS " ]; then
    echo "FATAL: 双 -D 漂移（revyl 主编译行抽得: ${flags:-空}），预检拒绝空跑假绿" >&2
    return 1
  fi
  skip="$(grep -oE 'Moment[A-Za-z]+\.swift\) echo "skip appex-only' "$REVYL" \
    | sed 's/).*//' | sort -u | tr '\n' ' ')"
  if [ "$skip" != "MomentHomeWidgets.swift MomentHomeWidgetsBody.swift MomentLiveOpsWidget.swift " ]; then
    echo "FATAL: appex 排除件漂移（抽得: ${skip:-空}）" >&2
    return 1
  fi
  SKIP_FILES="$skip"
}

collect_sources() {
  SOURCES=()
  local f
  for f in "$APP_DIR"/*.swift; do
    [ -e "$f" ] || continue
    case " $SKIP_FILES " in
      *" $(basename "$f") "*) continue ;;
    esac
    SOURCES+=("$f")
  done
  # 文件数下限防抽空假绿（现行约 310 件；下限只防空跑/
  # 错目录，不锁精确计数）
  if [ "${#SOURCES[@]}" -lt 200 ]; then
    echo "FATAL: 文件集仅 ${#SOURCES[@]} 件（<200），疑抽空/错目录，拒绝判绿" >&2
    return 1
  fi
  [ -f "$BINDINGS" ] || { echo "FATAL: bindings 缺失: $BINDINGS" >&2; return 1; }
  # 门控面在位断言：sim/桥两面文件须真实存在于集内
  local sim_n bridge_n
  sim_n="$(grep -l 'MOMENT_SIM_SCREENSHOTS' "${SOURCES[@]}" | wc -l)"
  bridge_n="$(grep -l 'MOMENT_BRIDGE_TESTS' "${SOURCES[@]}" | wc -l)"
  if [ "$sim_n" -lt 10 ] || [ "$bridge_n" -lt 10 ]; then
    echo "FATAL: 门控面文件过少 sim=$sim_n bridge=$bridge_n，拒绝判绿" >&2
    return 1
  fi
}

run_typecheck() { # app_dir bindings -> rc; 输出落 $TC_OUT
  local app_dir="$1" bindings="$2"
  local save_app="$APP_DIR" save_bind="$BINDINGS"
  APP_DIR="$app_dir"; BINDINGS="$bindings"
  collect_sources || { APP_DIR="$save_app"; BINDINGS="$save_bind"; decision RED 0 0 0; return 2; }
  local files=$(( ${#SOURCES[@]} + 1 ))
  local t0=$SECONDS rc
  "$TC/usr/bin/swiftc" -typecheck \
    -target arm64-apple-ios17.0 -sdk "$SDK" -resource-dir "$RD" \
    -module-cache-path "$HOME/ios-native/swift-cache" \
    -module-name MomentMain -swift-version 5 -parse-as-library \
    -Osize -num-threads 4 \
    -D MOMENT_SIM_SCREENSHOTS -D MOMENT_BRIDGE_TESTS \
    -I"$MODS" -I"$(dirname "$bindings")" \
    -Xcc -I"$SDK/usr/include" \
    -Xcc -fmodule-map-file="$SDK/usr/include/dispatch.modulemap" \
    -Xcc -fmodule-map-file="$(dirname "$bindings")/moment_ffiFFI.modulemap" \
    "${SOURCES[@]}" "$bindings" > "$TC_OUT" 2>&1
  rc=$?
  local wall=$((SECONDS - t0))
  local errors
  errors="$(grep -cE ': error:' "$TC_OUT" || true)"
  APP_DIR="$save_app"; BINDINGS="$save_bind"
  if [ "$rc" -ne 0 ] || [ "$errors" -gt 0 ]; then
    grep -E ': error:' "$TC_OUT" | head -20 >&2
    decision RED "$files" "$errors" "$wall"
    return 1
  fi
  decision GREEN "$files" 0 "$wall"
  return 0
}

self_test() {
  local tmp rc_all=0
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' RETURN
  LOG="$tmp/self-test.log"; export MOMENT_PREFLIGHT_LOG="$LOG"
  echo "== self-test 1/4 文件集抽空须红 =="
  mkdir -p "$tmp/empty"
  if PREFLIGHT_APP_DIR="$tmp/empty" bash "$0" >/dev/null 2>&1; then
    echo "SELF-TEST FAIL: 空文件集未红" >&2; rc_all=1
  else echo "ok: 空文件集红"; fi
  echo "== self-test 2/4 双 -D 缺一须红 =="
  sed 's/ -D MOMENT_BRIDGE_TESTS//' "$REVYL" > "$tmp/revyl-missing.sh"
  if PREFLIGHT_REVYL="$tmp/revyl-missing.sh" bash "$0" >/dev/null 2>&1; then
    echo "SELF-TEST FAIL: 缺一 -D 未红" >&2; rc_all=1
  else echo "ok: 缺一 -D 红"; fi
  # 隔离副本注入：app 全集 + bindings 拷入 tmp，源树零触碰
  mkdir -p "$tmp/app" "$tmp/bindings"
  cp "$APP_DIR"/*.swift "$tmp/app/"
  cp "$BINDINGS" "$(dirname "$BINDINGS")/moment_ffiFFI.modulemap" "$tmp/bindings/"
  echo "== self-test 3/4 sim 面注入须红定位 =="
  cat >> "$tmp/app/MomentSimCaretAnchor.swift" <<'EOF'
#if MOMENT_SIM_SCREENSHOTS
private let _preflightSelfTestSim: Int = "preflight-self-test"
#endif
EOF
  TC_OUT="$tmp/sim.out"
  if run_typecheck "$tmp/app" "$tmp/bindings/moment_ffi.swift" >/dev/null 2>&1; then
    echo "SELF-TEST FAIL: sim 注入未红" >&2; rc_all=1
  elif grep -q 'MomentSimCaretAnchor.swift.*: error:' "$TC_OUT"; then
    echo "ok: sim 注入红且定位 MomentSimCaretAnchor.swift"
  else
    echo "SELF-TEST FAIL: sim 注入红但未定位" >&2; rc_all=1
  fi
  cp "$APP_DIR/MomentSimCaretAnchor.swift" "$tmp/app/"
  echo "== self-test 4/4 桥面注入须红定位 =="
  cat >> "$tmp/app/MomentBridgeUITest.swift" <<'EOF'
#if MOMENT_BRIDGE_TESTS
private let _preflightSelfTestBridge: Int = "preflight-self-test"
#endif
EOF
  TC_OUT="$tmp/bridge.out"
  if run_typecheck "$tmp/app" "$tmp/bindings/moment_ffi.swift" >/dev/null 2>&1; then
    echo "SELF-TEST FAIL: 桥注入未红" >&2; rc_all=1
  elif grep -q 'MomentBridgeUITest.swift.*: error:' "$TC_OUT"; then
    echo "ok: 桥注入红且定位 MomentBridgeUITest.swift"
  else
    echo "SELF-TEST FAIL: 桥注入红但未定位" >&2; rc_all=1
  fi
  [ "$rc_all" -eq 0 ] && echo "SELF-TEST ALL PASS" || echo "SELF-TEST FAIL" >&2
  return "$rc_all"
}

guard_flags || { decision RED 0 0 0; exit 1; }
for p in "$TC/usr/bin/swiftc" "$SDK" "$RD" "$MODS"; do
  [ -e "$p" ] || { echo "FATAL: 工具链缺失: $p" >&2; decision RED 0 0 0; exit 1; }
done

if [ "${1:-}" = "--self-test" ]; then
  self_test
  exit $?
fi

TC_OUT="$(mktemp)"
trap 'rm -f "$TC_OUT"' EXIT
run_typecheck "$APP_DIR" "$BINDINGS"

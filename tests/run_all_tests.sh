#!/usr/bin/env bash
# Moment Rust 全量回归（波次2 W3 分级，2026-12-07）：探针名单单一真源
# tests/l1_manifest.json（L1/L2/L3 打标 + 四档），本脚本只做编排。
# 用法：
#   bash tests/run_all_tests.sh              # nightly 全量（默认）：cargo+build+verify+deploy+nightly 档
#   bash tests/run_all_tests.sh --deploy     # 部署必跑 L1 子集（约25支）：cargo+build+verify+deploy 档
#   bash tests/run_all_tests.sh --baseline   # 特征基线档（char四支+occupied_snapshot_export，条件入闸，只报红绿计数）
#   bash tests/run_all_tests.sh --ondemand   # L3 按需档（视觉/开屏/流水，触及时点跑）
#   bash tests/run_all_tests.sh --live [--deploy|--nightly]  # 打线上；live=false 自服务探针 SKIP-LIVE 明示
#   bash tests/run_all_tests.sh --list <tier>                # 打印档内名单（verify_live 消费）
# 环境：MOMENT_BASE=<url> 指定已有服务（跳过自启 serve）；MOMENT_SKIP_BUILD=1 复用现 dist。
set -u
cd "$(dirname "$0")/.."
export PATH="$HOME/.cargo/bin:$PATH"
FAIL=0
step() { echo; echo "######## $1"; }

TIER=nightly
LIVE=0
LIST_TIER=deploy
for a in "$@"; do
  case "$a" in
    --deploy) TIER=deploy ;;
    --nightly) TIER=nightly ;;
    --baseline) TIER=baseline ;;
    --ondemand) TIER=ondemand ;;
    --live) LIVE=1 ;;
    --list) TIER=list ;;
    deploy|nightly|baseline|ondemand) LIST_TIER="$a" ;;
    *) echo "unknown arg: $a" >&2; exit 2 ;;
  esac
done

# 名单读清单（deploy 档序即执行序；nightly = deploy+nightly 全量入闸面）
names_for() {
  python3 - "$1" <<'PY'
import json, sys
m = json.load(open('tests/l1_manifest.json', encoding='utf-8'))
tier = sys.argv[1]
if tier == 'nightly':
    names = m['tiers']['deploy'] + m['tiers']['nightly']
else:
    names = m['tiers'][tier]
meta = {p['name']: p for p in m['probes']}
for n in names:
    print(n, meta[n]['contract'], 1 if meta[n]['live'] else 0, meta[n]['level'])
PY
}

if [ "$TIER" = list ]; then
  names_for "$LIST_TIER" | cut -d' ' -f1
  exit 0
fi

if [ "$LIVE" = 1 ]; then
  BASE="${MOMENT_BASE:-https://canopies-moment.pages.dev/}"
elif [ -n "${MOMENT_BASE:-}" ]; then
  BASE="$MOMENT_BASE"
else
  if [ "$TIER" = nightly ] || [ "$TIER" = deploy ]; then
    step "cargo test (workspace 全量，W-a 起含 ffi/web/worker)"
    (cd rust && TMPDIR=$HOME/.tmp cargo test --workspace 2>&1 | tail -3) || FAIL=1
    step "gate hygiene（密钥扫描 + 退役残留段内扫）"
    python3 scripts/verify_gate_hygiene.py || FAIL=1
    if [ "${MOMENT_SKIP_BUILD:-}" != 1 ]; then
      step "build web"
      MOMENT_SQLITE=1 bash rust/apps/web/build.sh >/dev/null 2>&1 || { echo "BUILD FAILED"; exit 1; }
    fi
    step "verify rustweb（静态一致性 + 五包键集/残留文案/占位符/僵尸键门禁）"
    bash scripts/verify_rustweb.sh || FAIL=1
  fi
  python3 tools/serve_headers.py rust/apps/web/dist 8096 >/tmp/moment-serve.log 2>&1 &
  SERVE_PID=$!
  trap 'kill $SERVE_PID 2>/dev/null' EXIT
  sleep 1
  BASE="http://localhost:8096/"
fi

SKIPPED_LIVE=""
NONL1_RED=""
while read -r t contract live level; do
  if [ "$LIVE" = 1 ] && [ "$live" = 0 ]; then
    echo "SKIP-LIVE $t（自服务探针，测本地 dist，不计线上绿）"
    SKIPPED_LIVE="$SKIPPED_LIVE $t"
    continue
  fi
  step "$t"
  probe_ok=1
  if node "tests/$t.mjs" "$BASE" > "/tmp/$t.out" 2>&1; then
    if [ "$contract" = smoke ]; then
      grep -E "^✗" "/tmp/$t.out" && probe_ok=0
      grep -qE "ERRORS: none" "/tmp/$t.out" || { echo "($t 未输出 ERRORS: none)"; probe_ok=0; }
    else
      grep -q "ALL PASS" "/tmp/$t.out" || { echo "($t 未输出 ALL PASS)"; probe_ok=0; }
    fi
    tail -2 "/tmp/$t.out"
  else
    tail -5 "/tmp/$t.out"
    probe_ok=0
  fi
  # 判定门新规（线 BW）：只认 L1 全绿；L2/L3 红登记不判红。
  if [ "$probe_ok" = 1 ]; then
    echo "PASS $t"
  elif [ "$level" = "L1" ]; then
    echo "FAIL $t (L1)"
    FAIL=1
  else
    echo "NONL1-RED $t level=$level（登记不判红）"
    NONL1_RED="$NONL1_RED $t"
  fi
done <<EOF
$(names_for "$TIER")
EOF

echo
[ -n "$SKIPPED_LIVE" ] && echo "SKIP-LIVE 名单（未打线上）：$SKIPPED_LIVE"
[ -n "$NONL1_RED" ] && echo "NONL1-RED 登记清单（不判红，归假红登记册跟踪）：$NONL1_RED"
if [ $FAIL -eq 0 ]; then echo "ALL GREEN ($TIER, L1 口径)"; else echo "L1 SUITES FAILED ($TIER)"; exit 1; fi

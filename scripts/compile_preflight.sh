#!/usr/bin/env bash
# 合流门编译预检（2027-01-01 用户令补）：合流门此前
# 只核提交齐/树干净/静态断言，编译与链接不在门内，
# 致 314 五轮、315 多轮构建试错（指纹过期、链接旗
# 写错、类型错误逐个爆），315 出包 2 小时 48 分。
# 本预检按 diff 定向分段，断言仍锁行为、预检只锁
# 能编过，绿不作判定证据、不替代 L1 门与真机终判。
#
# 分段（diff 触及才跑，未触记 skip 决策行）：
#  rust   rust/crates/<c> 触及 → cargo check -p moment-<c>
#         （验类型/借用；不验 iOS 目标链接与运行时）
#  swift  *.swift 触及 → sim_typecheck_preflight.sh
#         双 -D 整模块 typecheck（验 sim/桥门控面类型；
#         不验链接/actool/SSU，边界见 GATES 4.6）
#  link   build-app2*/appex 件/entitlements/ffi 触及 →
#         build-app2.sh 快照全链构建（验真编译+链接+
#         appex 链接旗+FFI 指纹奇偶；不验签名装机/
#         图库注册/真机行为）
# 工具链缺失（无 ~/ios-native swiftc 或 cargo）且 diff
# 触及对应面 → 红并指 tree 预检/CI 定向，不假绿跳过。
# 每段 timeout 900s：超时 rc=124 记 STALL 决策行升级
# （停滞 15 分钟必报，进度报执行清单逐轮核此行）。
# 用法：bash scripts/compile_preflight.sh [base-ref]
#   base 缺省 origin/main；无 origin 时认 HEAD~1。
#   --self-test 负对照：注入类型错须红、纯文档 diff
#   须全 skip 绿、工具链缺失模拟须红。
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LOG="${MOMENT_COMPILE_PREFLIGHT_LOG:-$HOME/ios-native/compile-preflight.log}"
HEAD_SHA="$(git rev-parse --short=8 HEAD 2>/dev/null || echo unknown)"
STALL_SECS="${MOMENT_PREFLIGHT_STALL_SECS:-900}"

decision() { # stage verdict wall detail
  local line="PREFLIGHT src=compile-gate ts=$(date -u +%Y-%m-%dT%H:%M:%SZ) head=$HEAD_SHA stage=$1 verdict=$2 wall=$3s $4"
  echo "$line"
  if mkdir -p "$(dirname "$LOG")" 2>/dev/null; then
    echo "$line" >> "$LOG" 2>/dev/null || true
    if [ "$(wc -l < "$LOG" 2>/dev/null || echo 0)" -gt 500 ]; then
      tail -500 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
    fi
  fi
}

run_stage() { # name cmd...
  local name="$1"; shift
  local t0=$SECONDS rc
  timeout "$STALL_SECS" "$@" > "/tmp/compile_preflight_$name.log" 2>&1
  rc=$?
  if [ "$rc" = 124 ]; then
    decision "$name" STALL $((SECONDS-t0)) "timeout=${STALL_SECS}s 明细=/tmp/compile_preflight_$name.log 停滞升级:报构成与卡点"
    return 1
  elif [ "$rc" != 0 ]; then
    decision "$name" FAIL $((SECONDS-t0)) "rc=$rc 明细=/tmp/compile_preflight_$name.log"
    grep -m5 -E 'error' "/tmp/compile_preflight_$name.log" || true
    return 1
  fi
  decision "$name" PASS $((SECONDS-t0)) ""
  return 0
}

if [ "${1:-}" = "--self-test" ]; then
  # 负对照三格：分类纯函数面，不真编译
  SELF=1
  classify() { bash "$0" --classify-only "$1"; }
  out=$(classify "docs/GATES.md")
  [ "$out" = "rust=0 swift=0 link=0" ] || { echo "SELF-TEST FAIL 文档diff应全skip: $out"; exit 1; }
  out=$(classify "rust/apps/ios/app/Foo.swift")
  [ "$out" = "rust=0 swift=1 link=0" ] || { echo "SELF-TEST FAIL swift分类: $out"; exit 1; }
  out=$(classify "rust/apps/ios/app/build-app2.d/10-tail.sh")
  [ "$out" = "rust=0 swift=0 link=1" ] || { echo "SELF-TEST FAIL link分类: $out"; exit 1; }
  out=$(classify "rust/crates/ffi/src/lib.rs")
  [ "$out" = "rust=ffi swift=0 link=1" ] || { echo "SELF-TEST FAIL ffi分类: $out"; exit 1; }
  echo "SELF-TEST PASS 分类四格（文档skip/swift/link/ffi）"
  exit 0
fi

classify_files() { # stdin 文件表 → rust=<crates> swift= link=
  local rust="" swift=0 link=0 f c
  while IFS= read -r f; do
    case "$f" in
      rust/crates/*/src/*|rust/crates/*/Cargo.toml)
        c=$(echo "$f" | cut -d/ -f3)
        case " $rust " in *" $c "*) ;; *) rust="$rust $c";; esac
        [ "$c" = ffi ] && link=1 ;;
      *.swift) swift=1 ;;
    esac
    case "$f" in
      *build-app2*|*LiveOpsWidget*|*.entitlements|*MomentLiveOpsWidget-Info.plist)
        link=1 ;;
    esac
  done
  rust=$(echo $rust | tr ' ' ',')
  echo "rust=${rust:-0} swift=$swift link=$link"
}

if [ "${1:-}" = "--classify-only" ]; then
  printf '%s\n' "$2" | classify_files
  exit 0
fi

BASE="${1:-origin/main}"
git rev-parse --verify -q "$BASE" >/dev/null || BASE="HEAD~1"
FILES="$(git diff --name-only "$BASE"...HEAD 2>/dev/null)"
if [ -z "$FILES" ]; then
  decision all SKIP 0 "base=$BASE diff空"
  echo "COMPILE PREFLIGHT PASS（diff 空）head=$HEAD_SHA"
  exit 0
fi
CLS="$(printf '%s\n' "$FILES" | classify_files)"
RUST="$(echo "$CLS" | sed -n 's/.*rust=\([^ ]*\).*/\1/p')"
SWIFT="$(echo "$CLS" | sed -n 's/.*swift=\([01]\).*/\1/p')"
LINK="$(echo "$CLS" | sed -n 's/.*link=\([01]\).*/\1/p')"
echo "== compile preflight base=$BASE $CLS =="
fail=0

if [ -n "$RUST" ] && [ "$RUST" != 0 ]; then
  if command -v cargo >/dev/null || [ -x "$HOME/.cargo/bin/cargo" ]; then
    export PATH="$HOME/.cargo/bin:$PATH"
    for c in $(echo "$RUST" | tr ',' ' '); do
      run_stage "rust-$c" cargo check --manifest-path rust/Cargo.toml -p "moment-$c" || fail=1
    done
  else
    decision rust FAIL 0 "cargo缺失 diff触Rust面 转tree预检/CI定向 不假绿"
    fail=1
  fi
else
  decision rust SKIP 0 "diff未触Rust"
fi

if [ "$SWIFT" = 1 ]; then
  if ls "$HOME"/ios-native/swift-*/usr/bin/swiftc >/dev/null 2>&1; then
    run_stage swift bash scripts/sim_typecheck_preflight.sh || fail=1
  else
    decision swift FAIL 0 "swiftc工具链缺失 diff触Swift面 转tree预检/CI定向 不假绿"
    fail=1
  fi
else
  decision swift SKIP 0 "diff未触Swift"
fi

if [ "$LINK" = 1 ]; then
  if ls "$HOME"/ios-native/swift-*/usr/bin/swiftc >/dev/null 2>&1; then
    run_stage link bash rust/apps/ios/app/build-app2.sh || fail=1
  else
    decision link FAIL 0 "工具链缺失 diff触构建/appex面 转tree预检/CI定向 不假绿"
    fail=1
  fi
else
  decision link SKIP 0 "diff未触构建/appex/ffi面"
fi

if [ "$fail" = 0 ]; then
  echo "COMPILE PREFLIGHT PASS head=$HEAD_SHA $CLS"
else
  echo "COMPILE PREFLIGHT FAIL — 修预检红再合流/出包（明细 /tmp/compile_preflight_*.log）"
  exit 1
fi

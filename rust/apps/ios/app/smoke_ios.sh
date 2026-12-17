#!/usr/bin/env bash
# 出包门（用户 2026-11-26 立规；2026-12-06 默认改为契约 + 本批相关）。
# 四阶骨架仍在：① cargo → ② 重建 iOS FFI → ③ 构建 ipa →
# ④ verify 断言。默认不再每次全仓 cargo / 全量 verify：
#   - 契约：始终编 ipa；第 4 阶始终跑 ARTIFACT [5][8][49][233][265]
#   - 按改动点 + 联动消费方：cargo / FFI / TREE 组
#   - --full，或改到棵切面（壳 / 绑定 / 编辑器架构 / 门禁脚本 /
#     bindings）时，回退旧四阶全量
# 用法：
#   bash smoke_ios.sh                  # 默认 --from-diff
#   bash smoke_ios.sh --full
#   bash smoke_ios.sh --dry-run
#   bash smoke_ios.sh --from-diff --base origin/main
#   bash smoke_ios.sh md-bistate title # 点切片
# 合流硬门 verify_ios_merge_gate.sh 与文档门不动（仍全量静态 + docs）。
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../../.." && pwd)
RUST="$HERE/../../.."
export PATH="$HOME/.cargo/bin:$HOME/tools/wasi-sdk/bin:/usr/lib/llvm-18/bin:$PATH"
export TMPDIR="${TMPDIR:-$HOME/.tmp}"
mkdir -p "$TMPDIR"

usage() {
  cat <<'USAGE'
用法：bash smoke_ios.sh [--from-diff] [--base <rev>] [--full] [--dry-run] [切片…]

出包门默认「契约 + 本批相关断言」，不是每次四阶全仓全绿。

  （无参）      等同 --from-diff
  --from-diff  按相对 --base 的改动选切片 / cargo / FFI / TREE（默认）
  --base <rev> 与 run_ios_scenarios.sh 同（默认 origin/main，否则 HEAD）
  --full       旧四阶全量：cargo test --workspace + 重建 FFI + ipa + verify_ios.sh 全量
  --dry-run    只打印计划，不编不测
  切片…       显式点切片（与 tests/run_ios_scenarios.sh 同名）

始终：第 3 阶编 ipa；第 4 阶 ARTIFACT [5][8][49][233][265]。
按改动：cargo 只测 moment-core / storage / ffi；FFI 重建仅核心有改；
        TREE 组按切片映射。棵切或 --full 才全量。
USAGE
}

# ARTIFACT：与 verify_ios_static_extract.py 清单一致
ARTIFACT_GROUPS=(5 8 49 233 265)

# TREE 组 → 切片（空格）。组题盘点自 verify 合读面，切片名对齐
# tests/run_ios_scenarios.sh 的 SLICES_DEF，避免两套口径打架。
TREE_SLICE_MAP='
24|title
47|editor-input
50|editor-input
51|editor-input
54|persist export backup
55|image
57|list
64|image
72|blocks list
120|swipe recycle
125|editor-input
137|editor-input
141|swipe list
145|image
158|editor-input
162|image list
163|seed
165|bridge
170|bg
173|bg
177|bridge ops
189|blocks
206|attach recycle
218|recycle multiselect list drag
222|list
226|title list
230|list
'

# 棵切面：改到这些路径则回退 --full
is_trunk_path() {
  case "$1" in
    rust/apps/ios/app/smoke_ios.sh|\
    rust/apps/ios/app/verify_ios.sh|\
    rust/apps/ios/app/verify_ios_static.sh|\
    rust/apps/ios/app/verify_ios_static_extract.py|\
    rust/apps/ios/app/verify_ios_select.sh|\
    rust/apps/ios/app/verify_ios_merge_gate.sh|\
    rust/apps/ios/app/MomentApp.swift|\
    rust/apps/ios/app/MomentEditorView.swift|\
    rust/apps/ios/app/MomentEditorModel.swift)
      return 0 ;;
    rust/apps/ios/app/verify_ios.d/*)
      return 0 ;;
    rust/apps/ios/bindings/*)
      return 0 ;;
  esac
  return 1
}

FULL=0
DRY=0
FROM_DIFF=0
BASE_REV=""
NAMES=()
EXPLICIT_ARGS=0
while [ $# -gt 0 ]; do
  case "$1" in
    --full) FULL=1; EXPLICIT_ARGS=1 ;;
    --dry-run) DRY=1; EXPLICIT_ARGS=1 ;;
    --from-diff) FROM_DIFF=1; EXPLICIT_ARGS=1 ;;
    --base)
      EXPLICIT_ARGS=1
      shift
      if [ $# -eq 0 ]; then
        echo "--base 需要一个 git 修订" >&2
        exit 2
      fi
      BASE_REV="$1"
      ;;
    -h|--help) usage; exit 0 ;;
    --) shift; NAMES+=("$@"); EXPLICIT_ARGS=1; break ;;
    -*)
      echo "未知选项：$1" >&2
      usage >&2
      exit 2
      ;;
    *) NAMES+=("$1"); EXPLICIT_ARGS=1 ;;
  esac
  shift
done

# 无参 → 默认 --from-diff
if [ "$EXPLICIT_ARGS" -eq 0 ]; then
  FROM_DIFF=1
fi

collect_changed() {
  local base="$1"
  {
    git -C "$ROOT" diff --name-only "$base"
    git -C "$ROOT" diff --name-only --cached "$base"
    git -C "$ROOT" ls-files --others --exclude-standard
  } | sed '/^$/d' | sort -u
}

CHANGED_FILES=()
TRUNK_HIT=""
NEED_CORE=0
NEED_STORAGE=0
NEED_FFI=0

if [ "$FULL" -eq 0 ] && [ "$FROM_DIFF" -eq 1 ]; then
  if [ -z "$BASE_REV" ]; then
    if git -C "$ROOT" rev-parse --verify --quiet origin/main >/dev/null; then
      BASE_REV=origin/main
    else
      BASE_REV=HEAD
    fi
  fi
  mapfile -t CHANGED_FILES < <(collect_changed "$BASE_REV")
  for f in "${CHANGED_FILES[@]+"${CHANGED_FILES[@]}"}"; do
    [ -z "$f" ] && continue
    if is_trunk_path "$f"; then
      TRUNK_HIT="$f"
      FULL=1
      break
    fi
    case "$f" in
      rust/crates/core/*|rust/crates/core) NEED_CORE=1 ;;
      rust/crates/storage/*|rust/crates/storage) NEED_STORAGE=1 ;;
      rust/crates/ffi/*|rust/crates/ffi) NEED_FFI=1; NEED_CORE=1 ;;
    esac
  done
fi

SLICES_SEL=()
add_slice() {
  local s="$1" u
  [ -z "$s" ] && return
  for u in "${SLICES_SEL[@]+"${SLICES_SEL[@]}"}"; do
    [ "$u" = "$s" ] && return
  done
  SLICES_SEL+=("$s")
}

for s in "${NAMES[@]+"${NAMES[@]}"}"; do
  add_slice "$s"
done

# --from-diff：复用 run_ios_scenarios 的路径→切片口径
if [ "$FULL" -eq 0 ] && [ "$FROM_DIFF" -eq 1 ]; then
  SCEN_OUT=$(bash "$ROOT/tests/run_ios_scenarios.sh" --dry-run --from-diff --base "$BASE_REV" 2>&1 || true)
  if printf '%s\n' "$SCEN_OUT" | grep -q '^切片：'; then
    while read -r s; do
      [ -n "$s" ] && add_slice "$s"
    done < <(printf '%s\n' "$SCEN_OUT" | sed -n 's/^切片：//p' | tr ' ' '\n')
  fi
fi

TREE_GROUPS=()
add_tree_group() {
  local g="$1" u
  for u in "${TREE_GROUPS[@]+"${TREE_GROUPS[@]}"}"; do
    [ "$u" = "$g" ] && return
  done
  TREE_GROUPS+=("$g")
}

if [ "$FULL" -eq 0 ]; then
  for s in "${SLICES_SEL[@]+"${SLICES_SEL[@]}"}"; do
    while IFS='|' read -r g slices; do
      [ -z "$g" ] && continue
      case "$g" in \#*) continue ;; esac
      for ts in $slices; do
        if [ "$ts" = "$s" ]; then
          add_tree_group "$g"
        fi
      done
    done <<MAPEOF
$(printf '%s\n' "$TREE_SLICE_MAP")
MAPEOF
  done
fi

DO_CARGO_WORKSPACE=0
DO_FFI_REBUILD=0
CARGO_PACKAGES=()

if [ "$FULL" -eq 1 ]; then
  DO_CARGO_WORKSPACE=1
  DO_FFI_REBUILD=1
else
  [ "$NEED_CORE" -eq 1 ] && CARGO_PACKAGES+=("moment-core")
  [ "$NEED_STORAGE" -eq 1 ] && CARGO_PACKAGES+=("moment-storage")
  [ "$NEED_FFI" -eq 1 ] && CARGO_PACKAGES+=("moment-ffi")
  if [ "$NEED_CORE" -eq 1 ] || [ "$NEED_STORAGE" -eq 1 ] || [ "$NEED_FFI" -eq 1 ]; then
    DO_FFI_REBUILD=1
  fi
fi

SELECT_GROUPS=("${ARTIFACT_GROUPS[@]}")
for g in "${TREE_GROUPS[@]+"${TREE_GROUPS[@]}"}"; do
  SELECT_GROUPS+=("$g")
done
SELECT_GROUPS_STR=$(printf '%s\n' "${SELECT_GROUPS[@]}" | sort -n | uniq | tr '\n' ' ')
SELECT_GROUPS_STR=${SELECT_GROUPS_STR%% }

echo "======== 出包门计划 ========"
if [ "$FULL" -eq 1 ]; then
  if [ -n "$TRUNK_HIT" ]; then
    echo "模式：全量四阶（棵切命中：$TRUNK_HIT）"
  else
    echo "模式：全量四阶（--full）"
  fi
else
  echo "模式：契约 + 本批相关"
  if [ "$FROM_DIFF" -eq 1 ]; then
    echo "diff 基线：$BASE_REV"
  fi
  if [ ${#SLICES_SEL[@]} -gt 0 ]; then
    echo "切片：${SLICES_SEL[*]}"
  else
    echo "切片：（无 —— 仍跑 ARTIFACT + 编 ipa）"
  fi
  if [ ${#TREE_GROUPS[@]} -gt 0 ]; then
    echo "TREE 组：${TREE_GROUPS[*]}"
  else
    echo "TREE 组：（无）"
  fi
  echo "verify 组：$SELECT_GROUPS_STR"
fi

cargo_plan="跳过（未改 core/storage/ffi）"
if [ "$DO_CARGO_WORKSPACE" -eq 1 ]; then
  cargo_plan="cargo test --workspace"
elif [ ${#CARGO_PACKAGES[@]} -gt 0 ]; then
  cargo_plan="cargo test -p ${CARGO_PACKAGES[*]}"
fi
echo "第 1 阶 cargo：$cargo_plan"
if [ "$DO_FFI_REBUILD" -eq 1 ]; then
  echo "第 2 阶 FFI 重建：是"
else
  echo "第 2 阶 FFI 重建：跳过（纯 Swift/资源等）"
fi
echo "第 3 阶 编 ipa：始终"
if [ "$FULL" -eq 1 ]; then
  echo "第 4 阶 verify：verify_ios.sh 全量"
else
  echo "第 4 阶 verify：verify_ios_select.sh $SELECT_GROUPS_STR"
fi
echo

if [ "$DRY" -eq 1 ]; then
  echo "DRY RUN — 未执行 cargo / FFI / 编包 / verify"
  exit 0
fi

if [ "$DO_CARGO_WORKSPACE" -eq 1 ]; then
  echo "== [smoke 1/4] cargo test --workspace =="
  (cd "$RUST" && cargo test --workspace 2>&1 | tail -5)
elif [ ${#CARGO_PACKAGES[@]} -gt 0 ]; then
  echo "== [smoke 1/4] cargo test（本批包）=="
  for p in "${CARGO_PACKAGES[@]}"; do
    echo "---- -p $p ----"
    (cd "$RUST" && cargo test -p "$p" 2>&1 | tail -5)
  done
else
  echo "== [smoke 1/4] cargo test：跳过 =="
fi

if [ "$DO_FFI_REBUILD" -eq 1 ]; then
  echo "== [smoke 2/4] 重建 iOS FFI 静态库 =="
  export CC_aarch64_apple_ios="clang -target arm64-apple-ios17.0 -isysroot $HOME/ios-native/iPhoneOS27.2.sdk"
  export AR_aarch64_apple_ios=$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/llvm-ar
  export CARGO_TARGET_AARCH64_APPLE_IOS_LINKER="$HOME/ios-native/bin/ld64.lld"
  (cd "$RUST" && cargo build -p moment-ffi --lib \
    --target aarch64-apple-ios --profile ios 2>&1 | tail -2)
else
  echo "== [smoke 2/4] 重建 iOS FFI：跳过 =="
fi

echo "== [smoke 3/4] 构建 ipa（桥测试面开，生产包走 build-app2 默认）=="
MOMENT_BRIDGE_TESTS=1 bash "$HERE/build-app2.sh" 2>&1 | tee "$HERE/last-build.log" | tail -3

if [ "$FULL" -eq 1 ]; then
  echo "== [smoke 4/4] verify_ios.sh（全量）=="
  bash "$HERE/verify_ios.sh"
else
  echo "== [smoke 4/4] verify_ios_select.sh（ARTIFACT + 本批 TREE）=="
  # shellcheck disable=SC2086
  bash "$HERE/verify_ios_select.sh" $SELECT_GROUPS_STR
fi

echo "SMOKE ALL GREEN — 可出包"

#!/usr/bin/env bash
# 定向选景单点（线 CD，用户 2026-12-20 21:11 纠正口径）：
# 判定只定向跑改动消费方的景；L1 为前提——改动触及 L1
# 核心面（映射命中 core/L1 景 surfaces）才跑对应核心景，
# 不跑全清单；matrix 仅触及形态/布局面（matrix-* surfaces
# 命中）才跑，默认不跑。全量 L1 轮仅在映射缺失（diff 不
# 可判 / 改动文件无景 surfaces 覆盖 / 判定基础设施变更）
# 或核心面全触及时跑。
# 用法：sim_consumer_scenes.sh <base> <head>
# stdout：MODE/AUDIT/CORE/MATRIX 四行 key=value。
#   AUDIT  非 core 非 matrix 的消费方景 csv（判定按等级
#          分流：L1 判红、非 L1 登记，认 sim_ci_lib 门）。
#   CORE   命中的核心景 csv（含 recycle 截图景当
#          recycle-select/confirm 任一命中）。
#   MATRIX 1=跑形态矩阵 job，0=不跑。
# stderr：REGISTRY-GAP 行与 SELECTION 判定账。
set -u
BASE=${1:?base}; HEAD=${2:?head}
REG=${SIM_REGISTRY:-scripts/sim_scenes.tsv}

emit() { # mode audit core matrix
  echo "SELECTION mode=$1 audit=${2:-none} core=${3:-none} matrix=$4 base=$BASE head=$HEAD" >&2
  printf 'MODE=%s\nAUDIT=%s\nCORE=%s\nMATRIX=%s\n' "$1" "$2" "$3" "$4"
}

# 注册表全集账：core 集、L1 集（回退轮用）
CORE_ALL=""; L1_ALL=""; CORE_TOTAL=0
while IFS=$'\t' read -r scene device core budget surfaces quarantine verdict level; do
  case "$scene" in ''|'#'*) continue;; esac
  if [ "$core" = "1" ]; then CORE_ALL="${CORE_ALL:+$CORE_ALL,}$scene"; CORE_TOTAL=$((CORE_TOTAL+1)); fi
  case "$scene" in matrix-*) continue;; esac
  if [ "$level" = "L1" ] && [ "$core" != "1" ]; then L1_ALL="${L1_ALL:+$L1_ALL,}$scene"; fi
done < "$REG"

fallback() { # reason
  echo "REGISTRY-GAP fallback-full-l1 reason=$1 base=$BASE head=$HEAD" >&2
  emit fallback-full-l1 "$L1_ALL" "$CORE_ALL,recycle" 1
  exit 0
}

CHANGED=$(git diff --name-only "$BASE" "$HEAD" 2>/dev/null || true)
[ -n "$CHANGED" ] || fallback diff-empty-or-unreadable

# 判定基础设施变更：选景/判定机制本身改动时定向选择不可
# 信（映射与驱动同批变），回退全量 L1 轮。注册表变更不
# 回退：diff 点名的景行即定向选景（新景/改行景本轮必跑）。
INFRA=0
while IFS= read -r f; do
  case "$f" in
    scripts/sim_ci_lib.sh|scripts/sim_consumer_scenes.sh)
      INFRA=1; echo "SELECTION infra-touch file=$f" >&2;;
    .github/workflows/ios-simulator.yml)
      if git diff "$BASE" "$HEAD" -- .github/workflows/ios-simulator.yml 2>/dev/null | grep -E '^[+-]' | grep -qE 'FULL_MATRIX|l1_gate|matrix_gate|inconclusive_gate|sim_consumer_scenes|RUN_CORE|CORE_LIST|scene_fail_record|steps\.gate'; then
        INFRA=1; echo "SELECTION infra-touch file=$f gate-structure" >&2
      fi;;
  esac
done <<EOF
$CHANGED
EOF
[ "$INFRA" = "1" ] && fallback infra-touch
TSV_NAMED=""
case "
$CHANGED
" in *"scripts/sim_scenes.tsv"*)
  TSV_NAMED=$(git diff "$BASE" "$HEAD" -- scripts/sim_scenes.tsv 2>/dev/null | grep -E '^[+-][a-z0-9]' | sed -E 's/^[+-]//; s/\t.*//' | sort -u)
  echo "SELECTION registry-named scenes=$(printf '%s' "$TSV_NAMED" | tr '\n' ' ')" >&2;;
esac
# workflow 景 case 行变更：点名景定向选景（判定结构行
# 变更已在上方回退全量）。
case "
$CHANGED
" in *".github/workflows/ios-simulator.yml"*)
  WF_NAMED=$(git diff "$BASE" "$HEAD" -- .github/workflows/ios-simulator.yml 2>/dev/null | grep -oE '^[+-][[:space:]]+[a-z0-9][a-z0-9*|-]*\)' | tr -d '+- )' | tr '|' '\n' | sort -u)
  TSV_NAMED=$(printf '%s\n%s\n' "$TSV_NAMED" "$WF_NAMED" | sort -u)
  echo "SELECTION workflow-named scenes=$(printf '%s' "$WF_NAMED" | tr '\n' ' ')" >&2;;
esac
# 景派发面变更：diff 点名的景名即定向选景（新景注册/派发
# 改动只跑被点名景，不回退全量）。
case "
$CHANGED
" in *"rust/apps/ios/app/MomentSim"*)
  SIM_FILES=$(printf '%s\n' "$CHANGED" | grep -E '^rust/apps/ios/app/MomentSim.*\.swift$' || true)
  DISPATCH_NAMED=$(git diff "$BASE" "$HEAD" -- $SIM_FILES 2>/dev/null | grep -E '^[+-]' | grep -oE '"[a-z0-9][a-z0-9-]*"' | tr -d '"' | sort -u)
  TSV_NAMED=$(printf '%s\n%s\n' "$TSV_NAMED" "$DISPATCH_NAMED" | sort -u)
  echo "SELECTION dispatch-named scenes=$(printf '%s' "$DISPATCH_NAMED" | tr '\n' ' ')" >&2;;
esac

# 消费方命中：diff 文件命中景 surfaces 任一子串。
AUDIT=""; CORE=""; MATRIX=0; CORE_HITS=0
while IFS=$'\t' read -r scene device core budget surfaces quarantine verdict level; do
  case "$scene" in ''|'#'*) continue;; esac
  hit=0
  oldIFS=$IFS; IFS=';'
  for tok in $surfaces; do
    case "
$CHANGED
" in *"$tok"*) hit=1; break;; esac
  done
  IFS=$oldIFS
  if [ "$hit" = "0" ]; then
    case "
$TSV_NAMED
" in *"
$scene
"*) hit=1;; esac
  fi
  [ "$hit" = "1" ] || continue
  case "$scene" in
    matrix-*) MATRIX=1;;
    *)
      if [ "$core" = "1" ]; then CORE="${CORE:+$CORE,}$scene"; CORE_HITS=$((CORE_HITS+1));
      else AUDIT="${AUDIT:+$AUDIT,}$scene"; fi;;
  esac
done < "$REG"

# 映射缺失：产品文件未被任一景 surfaces 覆盖 → 定向选择
# 对该面无据，回退全量 L1 轮并登记补映射。
GAP=0
while IFS= read -r f; do
  case "$f" in rust/apps/ios/app/MomentSim*.swift) continue;; esac
  case "$f" in rust/apps/ios/app/*.swift|rust/crates/*|scripts/*_scan.py|scripts/sim_*.py)
    covered=0
    while IFS=$'\t' read -r scene device core budget surfaces quarantine verdict level; do
      case "$scene" in ''|'#'*) continue;; esac
      oldIFS=$IFS; IFS=';'
      for tok in $surfaces; do case "$f" in *"$tok"*) covered=1; break;; esac; done
      IFS=$oldIFS
      [ "$covered" = "1" ] && break
    done < "$REG"
    if [ "$covered" = "0" ]; then GAP=1; echo "REGISTRY-GAP file=$f no-scene-surface" >&2; fi
    ;;
  esac
done <<EOF
$CHANGED
EOF
[ "$GAP" = "1" ] && fallback registry-gap

# 核心面全触及：核心景全命中即全量 L1 轮（定向已无区分）。
[ "$CORE_HITS" -ge "$CORE_TOTAL" ] && [ "$CORE_TOTAL" -gt 0 ] && fallback core-all-touched

# 空选景防线（2026-12-22 根治）：directed 选景 AUDIT 与
# CORE 双空时，scenes 步将零景空跑绿（CS-② targets 路
# 实证：workflow-only diff 只命中 matrix 面，AUDIT/CORE
# 双空、步 0 秒 success）。空选景即映射无据，按映射
# 缺失回退全量 L1 轮，禁止空跑绿冒充判定证据。
if [ -z "$AUDIT" ] && [ -z "$CORE" ]; then
  fallback empty-selection
fi

# recycle 截图景随 recycle 核心景同跑（核心段上下文截图）。
case ",$CORE," in *",recycle-select,"*|*",recycle-confirm,"*) CORE="$CORE,recycle";; esac

emit directed "$AUDIT" "$CORE" "$MATRIX"

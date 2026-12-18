#!/usr/bin/env bash
# diff → 消费方景映射（线 AB，用户 2026-12-18 16:00「只跑消费方景」）。
# 用法：sim_consumer_scenes.sh <base> <head>
# 输出 stdout：消费方 audit 景 csv（不含 core 景，core 恒跑）。
# stderr：REGISTRY-GAP 行（改动面无景消费，登记补映射）与判定账。
# 判定：diff 命中景 surfaces 任一子串，或 diff 触 workflow 本身
# （驱动面变更全景消费）→ 消费方。映射全缺失（diff 为空或全
# 无命中）→ 回退空 audit（只跑 core）并登记 REGISTRY-GAP。
set -u
BASE=${1:?base}; HEAD=${2:?head}
REG=${SIM_REGISTRY:-scripts/sim_scenes.tsv}
CHANGED=$(git diff --name-only "$BASE" "$HEAD" 2>/dev/null || true)
if [ -z "$CHANGED" ]; then
  echo "REGISTRY-GAP diff-empty base=$BASE head=$HEAD fallback=core-only" >&2
  exit 0
fi
WF_TOUCH=0
case "
$CHANGED
" in *".github/workflows/ios-simulator.yml"*) WF_TOUCH=1;; esac
# workflow 变更的消费方 = diff 行点名的景 + 结构代表景集
# （驱动结构改动以代表景验通路，全矩阵仍归合流门禁）。
WF_SCENES=""
if [ "$WF_TOUCH" = "1" ]; then
  WF_DIFF=$(git diff "$BASE" "$HEAD" -- .github/workflows/ios-simulator.yml 2>/dev/null || true)
  WF_SCENES="kb-corner2-weather,kb-corner2-search-dark,kb-corner2-weather-dark,bg-color-hold,kb-avoid-emptytail,linex-c1,home-grid-cols,watchdog-fg"
  # 只认 diff 中 case 标签行点名的景（非任意提及）
  WF_CASES=$(printf '%s' "$WF_DIFF" | grep -oE '^[+-][[:space:]]+[a-z0-9][a-z0-9*|-]*\)' | tr -d '+- )' | tr '|' '\n' | sort -u)
  while IFS=$'\t' read -r scene device core budget surfaces quarantine; do
    case "$scene" in ''|'#'*) continue;; esac
    case "
$WF_CASES
" in *"
$scene
"*) WF_SCENES="$WF_SCENES,$scene";; esac
  done < "$REG"
fi
OUT=""
while IFS=$'\t' read -r scene device core budget surfaces quarantine; do
  case "$scene" in ''|'#'*) continue;; esac
  [ "$core" = "1" ] && continue
  case "$scene" in matrix-*) continue;; esac
  hit=0
  case ",$WF_SCENES," in *",$scene,"*) hit=1;; esac
  if [ "$hit" = "0" ]; then
    oldIFS=$IFS; IFS=';'
    for tok in $surfaces; do
      case "
$CHANGED
" in *"$tok"*) hit=1; break;; esac
    done
    IFS=$oldIFS
  fi
  if [ "$hit" = "1" ]; then OUT="${OUT:+$OUT,}$scene"; fi
done < "$REG"
# 改动面登记：iOS 产品文件未被任一景 surfaces 覆盖 → REGISTRY-GAP
while IFS= read -r f; do
  case "$f" in rust/apps/ios/app/*.swift|scripts/*.py|scripts/*.sh)
    covered=0
    while IFS=$'\t' read -r scene device core budget surfaces quarantine; do
      case "$scene" in ''|'#'*) continue;; esac
      oldIFS=$IFS; IFS=';'
      for tok in $surfaces; do case "$f" in *"$tok"*) covered=1; break;; esac; done
      IFS=$oldIFS
      [ "$covered" = "1" ] && break
    done < "$REG"
    [ "$covered" = "0" ] && echo "REGISTRY-GAP file=$f no-scene-surface" >&2
    ;;
  esac
done <<EOF
$CHANGED
EOF
echo "CONSUMER-SCENES base=$BASE head=$HEAD wf_touch=$WF_TOUCH scenes=${OUT:-none}" >&2
printf '%s' "$OUT"

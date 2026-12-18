#!/usr/bin/env bash
# 同头分叉处置（线 AB）：同 headSha 一绿一红自动归假红候选，
# 红景定向轮带 trace 复跑一次定性（复绿=假红入册、复红=
# 真红转产品线），禁止整档重跑凑绿。
# 用法：ci_divergence.sh <run_id> [--rerun]
#   无 --rerun：只查同头结论与红景清单，输出定性建议。
#   --rerun：对红景派发一次定向轮（audit=<红景 csv>）。
set -u
RUN=${1:?run_id}
REPO=${GH_REPO:-Overtrees/Moment}
SHA=$(gh api "repos/$REPO/actions/runs/$RUN" --jq '.head_sha')
BR=$(gh api "repos/$REPO/actions/runs/$RUN" --jq '.head_branch')
echo "run=$RUN branch=$BR sha=${SHA:0:8}"
gh api "repos/$REPO/actions/runs?head_sha=$SHA&per_page=50" \
  --jq '.workflow_runs[] | select(.name=="ios-simulator") | "\(.id) \(.conclusion // .status) \(.created_at)"'
GREEN=$(gh api "repos/$REPO/actions/runs?head_sha=$SHA&per_page=50" \
  --jq '[.workflow_runs[] | select(.name=="ios-simulator" and .conclusion=="success")] | length')
# 红景清单：失败日志中的景 FAIL verdict 与 INCONCLUSIVE
REDSCENES=$(gh run view "$RUN" --repo "$REPO" --log-failed 2>/dev/null \
  | grep -aoE '(SCENE-INCONCLUSIVE scene=[a-z0-9-]+|[A-Z][A-Z0-9_-]+ FAIL)' \
  | sed -E 's/SCENE-INCONCLUSIVE scene=//; s/ FAIL//' | sort -u | tr '\n' ',' | sed 's/,$//')
echo "same-head green runs=$GREEN red-scenes=${REDSCENES:-unknown}"
if [ "$GREEN" -gt 0 ]; then
  echo "DIVERGENT-FALSE-CANDIDATE 同头有绿轮：红景定向轮复跑一次定性，复绿入假红登记册，复红转产品线"
else
  echo "NO-GREEN-SIBLING 同头无绿轮：按真红候选处理，定向轮复跑一次仍红即转产品线"
fi
if [ "${2:-}" = "--rerun" ]; then
  if [ -z "$REDSCENES" ]; then echo "红景清单为空，不派发（先人工读日志）"; exit 1; fi
  echo "派发定向轮 audit=$REDSCENES branch=$BR"
  gh workflow run ios-simulator.yml --repo "$REPO" --ref "$BR" -f audit="$REDSCENES"
fi

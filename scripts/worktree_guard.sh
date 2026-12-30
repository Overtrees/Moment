#!/usr/bin/env bash
# 多树同检 main 污染暂存守卫（2026-12-27 三次复发后根治）。
# 病灶：多棵 worktree 同挂 main 或索引停旧快照，main 被另一树推进后，
# 旧树暂存 diff 恰成今日合入的整体反向回退（coldstart 113 /
# websafe 127 / websafe 209 三例），误提交即整批回滚。
# 三模式同一判据单源：
#   check      盘点全部 worktree：>1 棵挂 main、任一树暂存呈回退形态
#              （暂存树与某祖先树逐字相同，或暂存删除 >40 文件）即红。
#              进度报执行清单每轮跑此模式。
#   pre-commit 提交时拦截：main 只许指定落码树提交（指定树记在共享
#              .git/moment-main-tree，缺省认首棵挂 main 的树并登记）；
#              暂存回退形态一律拒。MOMENT_ALLOW_MASS_DELETE=1 为
#              合法大批清理的显式放行口（须在提交信息说明）。
#   ci         CI 硬门：本笔（及推送区间每笔）树与更早祖先树逐字
#              相同、或删除 >40 文件且净删 >3000 行而提交信息无
#              [mass-delete-ok] 标记，即红。agent 运行时注入
#              core.hooksPath=/dev/null 使本地 hook 对 agent 不触发，
#              CI 步是不可绕的后盾，hook 只拦普通 shell。
# 有意 revert 豁免（2026-12-30 301 回退链假红根治）：回退到祖先
# 形态本身不是污染，污染是无意。豁免须三证齐：提交信息明示
# revert <哈希>（含 git 默认 This reverts commit <哈希>）、该哈希
# 解析为本笔之前已在历史中的提交、本笔树逐字等于被 revert 提交
# 的父树且本笔 diff 逐字等于该提交的反向 diff（patch-id 对账，
# 多删/少删文件冒称 revert 过不了）。只写 revert 词、哈希不存在/
# 非祖先、或树/diff 与所称不符一律不豁免，仍红。pre-commit
# 同判据认 git revert 写入的 MERGE_MSG；check 无提交信息不豁免。
set -u
MODE="${1:-check}"
MAX_DEL_FILES=40
MAX_NET_DEL=3000

common_dir() { git rev-parse --git-common-dir 2>/dev/null; }

# 有意 revert 三证：$1 提交信息 $2 本笔/暂存树 $3 祖先判定基线
# （ci 传 $c^、pre-commit 传 HEAD）。任一候选哈希全证成立即豁免。
verified_revert() {
  local msg="$1" tree="$2" base="$3" cand target parent_tree actual expect
  actual=$(git diff --binary "$base" "$tree" 2>/dev/null \
    | git patch-id --stable 2>/dev/null | cut -d' ' -f1)
  [ -n "$actual" ] || return 1
  for cand in $(printf '%s' "$msg" | grep -i 'revert' \
      | grep -oiE '\b[0-9a-f]{7,40}\b'); do
    target=$(git rev-parse --verify --quiet "$cand^{commit}" 2>/dev/null) || continue
    git merge-base --is-ancestor "$target" "$base" 2>/dev/null || continue
    parent_tree=$(git rev-parse --verify --quiet "$target^^{tree}" 2>/dev/null) || continue
    [ "$tree" = "$parent_tree" ] || continue
    expect=$(git diff --binary "$target" "$target^" 2>/dev/null \
      | git patch-id --stable 2>/dev/null | cut -d' ' -f1)
    [ "$actual" = "$expect" ] && return 0
  done
  return 1
}

# 暂存是否呈回退形态：输出原因或空
staged_revert_reason() {
  local del staged_tree anc
  git diff --cached --quiet && return
  del=$(git diff --cached --diff-filter=D --name-only | wc -l | tr -d ' ')
  if [ "$del" -gt "$MAX_DEL_FILES" ]; then
    echo "暂存删除 $del 文件（>$MAX_DEL_FILES）"
    return
  fi
  staged_tree=$(git write-tree 2>/dev/null) || return
  # 暂存树与 HEAD 之前任一祖先树相同 = 旧快照反向暂存
  anc=$(git log --format='%T %h' -n 300 HEAD 2>/dev/null | awk -v t="$staged_tree" '$1==t{print $2; exit}')
  if [ -n "$anc" ] && [ "$anc" != "$(git rev-parse --short HEAD)" ]; then
    # 暂存与 HEAD 无差异时 write-tree==HEAD 树，不算回退
    if ! git diff --cached --quiet; then
      echo "暂存树与祖先 $anc 逐字相同（旧快照反向暂存）"
    fi
  fi
}

case "$MODE" in
pre-commit)
  branch=$(git rev-parse --abbrev-ref HEAD)
  if [ "$branch" = "main" ]; then
    cd_common=$(common_dir); marker="$cd_common/moment-main-tree"
    here=$(git rev-parse --show-toplevel)
    if [ -f "$marker" ]; then
      designated=$(cat "$marker")
      if [ "$here" != "$designated" ]; then
        echo "worktree_guard: main 只许指定落码树 $designated 提交，本树 $here 拒绝。换树先改 $marker 并确认旧树已解绑 main。" >&2
        exit 1
      fi
    else
      printf '%s\n' "$here" > "$marker"
    fi
  fi
  if [ "${MOMENT_ALLOW_MASS_DELETE:-}" != "1" ]; then
    reason=$(staged_revert_reason)
    # git revert 进行中：MERGE_MSG 明示 revert 且暂存树==被
    # revert 提交父树，三证齐放行（判据与 ci 同源）。
    if [ -n "$reason" ]; then
      git_dir=$(git rev-parse --git-dir 2>/dev/null)
      if [ -f "$git_dir/MERGE_MSG" ] \
          && verified_revert "$(cat "$git_dir/MERGE_MSG")" \
               "$(git write-tree 2>/dev/null)" HEAD; then
        reason=""
      fi
    fi
    if [ -n "$reason" ]; then
      echo "worktree_guard: $reason，疑似污染暂存，拒绝提交。合法大批清理设 MOMENT_ALLOW_MASS_DELETE=1 并在提交信息说明。" >&2
      exit 1
    fi
  fi
  ;;
check)
  fail=0
  main_trees=""
  while IFS= read -r line; do
    case "$line" in
      worktree\ *) wt=${line#worktree } ;;
      branch\ refs/heads/main) main_trees="$main_trees $wt" ;;
    esac
  done <<EOF
$(git worktree list --porcelain)
EOF
  n=$(printf '%s' "$main_trees" | wc -w | tr -d ' ')
  if [ "$n" -gt 1 ]; then
    echo "worktree_guard: $n 棵树同挂 main:$main_trees" >&2; fail=1
  fi
  while IFS= read -r line; do
    case "$line" in worktree\ *) wt=${line#worktree } ;; *) continue ;; esac
    [ -d "$wt" ] || continue
    reason=$(cd "$wt" && staged_revert_reason)
    if [ -n "$reason" ]; then
      echo "worktree_guard: $wt $reason" >&2; fail=1
    fi
  done <<EOF
$(git worktree list --porcelain)
EOF
  [ "$fail" = 0 ] && echo "worktree_guard: OK（挂 main 树 $n 棵，无回退形态暂存）"
  exit "$fail"
  ;;
ci)
  fail=0
  range="${2:-HEAD}"
  case "$range" in
    *..*) commits=$(git rev-list "$range" 2>/dev/null) ;;
    *) commits=$(git rev-list -1 "$range" 2>/dev/null) ;;
  esac
  for c in $commits; do
    tree=$(git rev-parse "$c^{tree}")
    # 与任一更早祖先（跳过父提交本身的正常 revert 判定靠标记）树相同
    anc=$(git log --format='%T %h' -n 300 "$c^" 2>/dev/null | awk -v t="$tree" '$1==t{print $2; exit}')
    msg=$(git log -1 --format='%s%n%b' "$c")
    del=$(git diff-tree --no-commit-id --diff-filter=D --name-only -r "$c" | wc -l | tr -d ' ')
    net=$(git diff-tree --no-commit-id --numstat -r "$c" | awk '{a+=$1; d+=$2} END{print d-a}')
    case "$msg" in *"[mass-delete-ok]"*) continue ;; esac
    # 有意 revert 三证齐豁免（树等祖先与大批删除两判据同免：
    # 真 revert 大提交必然大批删除，父树逐字相等即意图实证）。
    if verified_revert "$msg" "$tree" "$c^"; then continue; fi
    if [ -n "$anc" ]; then
      echo "worktree_guard ci: $c 树与祖先 $anc 逐字相同，疑似污染暂存误提交" >&2; fail=1
    elif [ "$del" -gt "$MAX_DEL_FILES" ] && [ "${net:-0}" -gt "$MAX_NET_DEL" ]; then
      echo "worktree_guard ci: $c 删除 $del 文件净删 $net 行，无 [mass-delete-ok] 标记" >&2; fail=1
    fi
  done
  [ "$fail" = 0 ] && echo "worktree_guard ci: OK"
  exit "$fail"
  ;;
*) echo "usage: worktree_guard.sh check|pre-commit|ci [range]" >&2; exit 2 ;;
esac

#!/usr/bin/env bash
# worktree_guard 行为锁（2026-12-30 revert 豁免根治同批）：
# 临时仓实跑判据——有意 revert 链绿；非 revert 反向暂存、
# 冒称 revert（哈希不存在/父树不符）、大批删除无标记必红。
set -u
GUARD="$(cd "$(dirname "$0")" && pwd)/worktree_guard.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
fail=0
expect() { # $1 期望码 $2 名 $3.. 命令
  local want="$1" name="$2"; shift 2
  "$@" >/dev/null 2>&1; local got=$?
  if [ "$got" = "$want" ]; then echo "PASS $name"
  else echo "FAIL $name want=$want got=$got" >&2; fail=1; fi
}
cd "$TMP" || exit 1
git init -q -b main
git config user.email t@t; git config user.name t
echo a > a.txt; git add .; git commit -qm base
echo b > b.txt; git add .; git commit -qm add-b
echo c > c.txt; git add .; git commit -qm add-c
tip=$(git rev-parse HEAD); prev=$(git rev-parse HEAD^)

# 1 有意 revert 链：逐笔 revert 顶两笔，树逐字等祖先仍绿
git revert --no-edit HEAD
git revert --no-edit HEAD~2 2>/dev/null || git revert --no-edit "$prev"
expect 0 "ci intentional revert chain" bash "$GUARD" ci "HEAD~2..HEAD"

# 2 污染形态：树回祖先（删 b/c 回 base 树）、信息不明示
# revert，必红（209 防线）
git reset -q --hard "$tip"
git rm -q b.txt c.txt; git commit -qm "sync files"
expect 1 "ci non-revert ancestor tree" bash "$GUARD" ci HEAD

# 3 冒称 revert：哈希不存在必红
git reset -q --hard "$tip"
git rm -q b.txt c.txt; git commit -qm "revert deadbeef"
expect 1 "ci forged revert unknown hash" bash "$GUARD" ci HEAD

# 4 冒称 revert：哈希真但父树与本树不符必红（称 revert
# prev，其父树含 b 不含 c；本树为 base 树）
git reset -q --hard "$tip"
git rm -q b.txt c.txt
git commit -qm "revert $(git rev-parse --short "$prev")"
expect 1 "ci forged revert parent-tree mismatch" bash "$GUARD" ci HEAD

# 5 git 默认 revert 信息（This reverts commit 全哈希）绿
git reset -q --hard "$tip"
git revert --no-edit HEAD
expect 0 "ci git-default revert message" bash "$GUARD" ci HEAD

# 6 大批删除无标记必红、带标记绿（既有判据不回退）
git reset -q --hard "$tip"
for i in $(seq 1 45); do seq 1 100 > "f$i.txt"; done
git add .; git commit -qm "add many"
git rm -q f*.txt; git commit -qm "cleanup"
expect 1 "ci mass delete unmarked" bash "$GUARD" ci HEAD
git reset -q --soft HEAD^; git commit -qm "cleanup [mass-delete-ok]"
expect 0 "ci mass delete marked" bash "$GUARD" ci HEAD

# 7 pre-commit：旧快照反向暂存必红；MERGE_MSG 三证齐放行
git reset -q --hard "$tip"
git read-tree HEAD~2; git checkout-index -f -a 2>/dev/null
git rm -q --cached b.txt c.txt 2>/dev/null; rm -f b.txt c.txt
expect 1 "pre-commit staged ancestor snapshot" bash "$GUARD" pre-commit
printf 'revert %s\n' "$(git rev-parse --short HEAD)" > .git/MERGE_MSG
git read-tree HEAD^; git checkout-index -f -a 2>/dev/null; rm -f c.txt
git rm -q --cached c.txt 2>/dev/null
expect 0 "pre-commit git-revert in progress" bash "$GUARD" pre-commit
rm -f .git/MERGE_MSG
expect 1 "pre-commit same staging without MERGE_MSG" bash "$GUARD" pre-commit

# 8 check 模式无提交信息不豁免（进度报面 209 防线）
expect 1 "check staged revert shape" bash "$GUARD" check

[ "$fail" = 0 ] && echo "worktree_guard_test: OK"
exit "$fail"

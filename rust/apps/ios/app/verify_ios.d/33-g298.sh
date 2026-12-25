# verify_ios 分段 33：组 [298]（263 判定四红根治锁）。
echo "[298] 263判定四红：hashtag commit-form消费单点/景条件等待/atommix joined/imgtext焦点（负对照：先清wasComposing/睡后断言/目标块flat/种子面FR回潮即红）"
ord298=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
runcoord = strip("MomentEditorRunCoordinator.swift")
span = strip("MomentEditorRunSpan.swift")
undo = strip("MomentSimUndoBlocks.swift")
parity = strip("MomentSimCalloutParity.swift")
slash = strip("MomentSimSlashSeq.swift")
caret = strip("MomentSimCaretEnter.swift")
checks = {
  # didChange 不先清 wasComposing，flush 单点消费
  "commit_form_single_consumer":
      "wasComposing = false; fixComposeCommitCaret" not in runcoord
      and "let commitTransition = wasComposing" in span,
  "scene_wait_until": "func waitUntil" in undo
      and undo.count("waitUntil") >= 3
      and parity.count("waitUntil") >= 5,
  "atommix_joined": "let b = target(), flat = auditJoined()" in slash,
  "imgtext_any_fr": "let anyFR = inputs.contains" in caret,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord298" ] && ok "CC298 263判定四红根治在位" \
  || bad "CC298 263判定四红根治缺项：$ord298"

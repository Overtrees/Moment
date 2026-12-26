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
  # done 标签锁：双尾随闭包第二闭包无标签非法
  # （266 构建步三轮红根因），调用点全认 done:；
  # parity 面 menudel 四度复发根治改判（[303]）：
  # waitUntil 静默放行退役，认 waitSettled 显式超时
  # + selectMenuDel 锚定，pending 判据收敛锚内一处
  "scene_wait_until": "done: @escaping" in undo
      and undo.count("} done: {") >= 2
      and parity.count("waitSettled({") >= 6
      and "func selectMenuDel" in parity
      and "} {" not in undo and "} {" not in parity,
  "atommix_joined": "let b = target(), flat = auditJoined()" in slash,
  "imgtext_any_fr": "let anyFR = inputs.contains" in caret,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord298" ] && ok "CC298 263判定四红根治在位" \
  || bad "CC298 263判定四红根治缺项：$ord298"

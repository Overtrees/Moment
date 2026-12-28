# verify_ios 分段 20：组 [285]（菜单删除折叠闪退锁）。
echo "[285] 菜单删除可用性单点+折叠键盘同链（负对照：折叠放行 delete/回 super.delete/入口无决策行任一即红）"
ord285=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = strip("MomentEditorTextView.swift")
md = strip("MomentMdTextGroupView.swift")
checks = {
  "gate_collapsed": "selectedRange.length > 0 || navEditor?.focusSelectAllActive == true" in tv,
  "no_super_delete": "super.delete(sender)" not in tv and "super.delete(sender)" not in md,
  "entry_log": "EDIT menu action=delete" in tv and "src=editor-menu" in tv,
  "collapsed_keyboard_chain": 'deleteSelectionViaFunnel(src: "delete")' in tv
      and "deleteBackward()" in tv,
  "carrier_gate": "#selector(delete(_:))" in md and "focusSelectAllActive" in md,
  "word_para_scene": "menudel-word-delete" in strip("MomentSimCalloutParity.swift") and "menudel-para-delete" in strip("MomentSimCalloutParity.swift"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord285" ] && ok "CC285 菜单删除可用性+折叠同链在位" \
  || bad "CC285 菜单删除缺项：$ord285"

# verify_ios 分段 17：组 [282]（长按菜单认系统锁，2026-12-25 用户裁定删自研）。
echo "[282] 长按/菜单全系统（无自有长按识别器、无 UIMenuController、死裁决整删零残留；负对照：任一自研菜单面回潮即红）"
ord282=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = strip("MomentEditorTextView.swift")
tx = strip("MomentEditorText.swift")
checks = {
  "no_menu_controller": "UIMenuController" not in tv + tx,
  "no_own_longpress": "installCaretLongPress" not in tx
      and "caretPressRecognizer" not in tv,
  "no_caret_menu_veto": "verdict=caret-menu" not in tv,
  # 改判（259）：段级否决死裁决整删，长按观测拍记 system-select。
  "segment_veto_kept": "shouldAllowSelectionPress" not in tv
      and "verdict=system-select" in tv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord282" ] && ok "LP282 长按菜单认系统、自研面零残留" \
  || bad "LP282 自研菜单回潮：$ord282"

# verify_ios 分段 29：组 [295]（影子光标根治锁，259）。
# 定因：自研写者与被 require 延迟解封的系统
# UITextInteraction 双写同一选区（16-49 日志
# sel-textrange-write 恒系统后写回词块末、影子=
# 系统 accessory 瞬时帧、单击后长按 sel-write
# 零行）。根治整替系统单写者，观测识别器纯观测。
echo "[295] 影子光标根治：系统单写者+纯观测识别器+死裁决零残留+census 判别（负对照：自研选区写/require 门控/yield 失败/死裁决任一回潮即红）"
ord295=$(python3 - <<'PYEOF'
import glob
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tv = strip("MomentEditorTextView.swift")
et = strip("MomentEditorText.swift")
allswift = "\n".join(strip(p) for p in glob.glob("*.swift"))
runcoord = strip("MomentEditorRunCoordinator.swift")
coord = strip("MomentEditorTextCoordinator.swift")
drag = strip("MomentEditorBlockRowDrag.swift")
checks = {
  # 单写者：观测拍零选区写、同时识别放行
  "observer_simultaneous":
      "shouldRecognizeSimultaneouslyWith" in tv
      and "cancelsTouchesInView = false" in tv
      and "handleEditTap" not in tv
      and "writer=system" in tv,
  "no_gate_no_yield":
      "require(toFail:" not in tv
      and "yieldWork" not in et
      and "state = .failed" not in et
      and "downAt = t.timestamp" in et
      and "downTapCount = t.tapCount" in et,
  # 死裁决整删零残留（全仓代码行）
  "dead_veto_gone":
      "shouldAllowSelectionPress" not in allswift
      and "isEditingTextBlock" not in allswift
      and "neutralizeSystemSingleTap" not in allswift
      and "tapGuard" not in allswift,
  # 卡块拾起仲裁不受影响：pickupAllowed 注册面独立
  "pickup_intact":
      "func pickupAllowed" in drag
      and "!block.isTextFamily" in drag
      and "guard pickupAllowed(block) else { return }" in drag,
  # 原子/连击/选区菜单观测不回归
  "atom_multi_selmenu":
      "handleAtomTap(g, caretOff: caretOff)" in tv
      and "gesture=multi-tap" in tv
      and "verdict=sel-menu" in tv
      and "verdict=atom-observe" in tv,
  # typing 刷新：观测拍兜底+选区回调两协调器同点
  "typing_refresh":
      "refreshTypingAfterTap()" in tv
      and "refreshTypingAttributes(" in runcoord
      and "Marks" in coord
      and "typingAttributes(" in coord,
  # 判别诊断：accessory 数+第一响应者+gated，info/src
  "census_diag":
      "func tapCensus" in tv
      and "CursorAccessory" in tv
      and "isFirstResponder" in tv
      and "accessory=" in tv and "sysTaps=" in tv
      and "frCls=" in tv
      and "verdict=sel-write" in tv,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord295" ] && ok "CC295 影子光标根治在位" \
  || bad "CC295 影子光标根治缺项：$ord295"

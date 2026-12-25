# verify_ios 分段 34：组 [299]（266 双栏滚动恢复锁）。
echo "[299] 双栏滚动恢复：逐面锚(flow/col0/col1)/跨形态映射/旧单锚兼容/右栏坐标系/iPad+Duo展开matrix驱动（负对照：guard wide整段跳过/单锚格式/右栏无坐标系/任一形态段驱动缺失即红）"
ord299=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
sr = strip("MomentEditorScrollRestore.swift")
vc = strip("MomentEditorViewContent.swift")
wf = open("../../../../.github/workflows/ios-simulator.yml").read()
checks = {
  # capture/restore 不再 wide 整段跳过
  "no_wide_skip": "guard !ui.wide" not in sr
      and "ScrollRestoreStore.surfaces(" in sr,
  "surfaces": '["col0", "col1"]' in sr
      and '["flow"]' in sr and '["single"]' in sr,
  "restore_mapping": "static func restoreSurface(" in sr
      and "blockIndex < boundary" in sr,
  # 旧单锚三段格式兼容读 + 新四段逐面格式
  "legacy_anchor": ("p.count ==" + " 3") in sr
      and ("p.count ==" + " 4") in sr
      and 'joined(separator: ";")' in sr,
  # 右栏 editorScroll 坐标系（col1 探针后同挂）
  "col1_coords": vc.count(
      '.coordinateSpace(name: "editorScroll")') >= 3,
  # iPad + Duo 展开横屏两形态段均驱动景并认两腿 PASS
  "matrix_drives": wf.count(
      "SCROLL-RESTORE-WIDE IPAD PASS") >= 1
      and wf.count(
          "SCROLL-RESTORE-WIDE DUO-UNFOLDED-LAND PASS") >= 1
      and wf.count("PASS wide-flow-restore") >= 2
      and wf.count("PASS wide-ind-restore") >= 2,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord299" ] && ok "CC299 双栏滚动恢复在位" \
  || bad "CC299 双栏滚动恢复缺项：$ord299"

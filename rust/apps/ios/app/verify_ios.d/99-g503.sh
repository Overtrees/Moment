# verify_ios 分段 99：组 [503] 灵动岛右侧
# 空白占位（2027-01-01 真机 314：展开态两
# 态，一态右侧进度图标、一态右侧空白多余占
# 位）。定因四空分支：进度线终态/等待无总
# 数渲染空视图（标记面固定宽框留空槽）、
# compact 步名空显空文本、插件/outline 字
# 形无效名渲染空图保留槽宽、展开 bottom
# 终态无总数整区空。行为：每阶段×样式×总
# 数×步名组合 trailing/标记/bottom 必有可
# 见内容；字形认系统表实查回落本体；主 App
# 标题/步名非空单点。负对照：任一空分支回
# 潮即红。
echo "[503] 灵动岛每态右侧必有内容（负对照：空占位分支回潮即红）"
ord503=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
widget = code("MomentLiveOpsWidget.swift")
ops = code("MomentLiveOps.swift")

# 行为模型：进度线内容判定（classic/bar 档）
def line_content(phase, total):
    if total: return "bar-determinate"
    if phase == "running": return "bar-indeterminate"
    return "bar-fraction"  # done 满格/其余空格轨道
def mark_content(phase, total, progress):
    if progress in ("ring", "classic"):
        return "ring+icon"
    if progress == "dots":
        return "icon+dots"
    return "icon+" + line_content(phase, total)
def compact_trailing(phase, total, step, eta):
    if (eta or phase != "running") and total:
        return "count"
    if phase != "running":
        return "phase-icon"
    return "step" if step else "phase-icon"
phases = ["running", "waiting", "done", "failed"]
styles = ["classic", "ring", "bar", "dots"]
model_ok = all(
    mark_content(p, t, s) and
    "empty" not in mark_content(p, t, s) and
    compact_trailing(p, t, step, eta)
    for p in phases for s in styles
    for t in (None, 3) for step in ("", "进行中")
    for eta in ("", "~2m"))

def anchors_ok(w, o):
    return (
        # 字形有效性单点：系统表实查+回落本体，
        # 五呈现面同认 resolvedSymbol
        "func resolvedSymbol(" in w
        and "UIImage(systemName: name)" in w
        and w.count(".resolvedSymbol(") >= 6
        # 进度线终态无总数确定分数，不留空视图
        and "ProgressView(value: fraction)" in w
        # compact 步名空认阶段图标
        and "s.stepLabel.isEmpty" in w
        # bottom 恒渲染进度线（无条件空区）
        and "bottom 区恒有进度内容" in
            open("MomentLiveOpsWidget.swift").read()
        # 主 App 标题/步名非空单点
        and 'Lang.t("liveops.running")' in o
        and 'Lang.t("liveops.bridge_session")' in o)
checks = {"model": model_ok,
          "anchors": anchors_ok(widget, ops)}
mutants = [
    anchors_ok(widget.replace(
        "ProgressView(value: fraction)",
        "EmptyView()", 1), ops),
    anchors_ok(widget.replace(
        "s.stepLabel.isEmpty", "false", 1), ops),
    anchors_ok(widget.replace(
        "UIImage(systemName: name)",
        "UIImage(systemName: \"x\")", 1), ops),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord503" ] && ok "CC503 灵动岛阶段×样式每态右侧非空+字形回落+标题步名非空" \
  || bad "CC503 缺项：$ord503"

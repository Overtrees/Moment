# verify_ios 分段 108：组 [388] 根探针原子快照
# （2026-12-28 用户真机：点插件详情后扩展页
# 概率变单列、横屏偶发单列）。定因：旧路双
# onChange 各 report 闭包捕获的 geo 快照，旋转/
# sheet 时 size 与 insets 分拍、末写陈旧竖屏
# 尺寸盖回 winSize 无再纠正。根治认
# onGeometryChange size+insets 原子快照。
# 负对照：回潮任一 onChange(of: geo 路、或摘
# 原子快照即红（变异样本同判）。
echo "[388] 根探针原子快照（负对照：双onChange回潮即红）"
ord388=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def judge(src):
    return {
      "atomic_snapshot":
          "onGeometryChange(" in src
          and "for: Snapshot.self" in src
          and "insets: proxy.safeAreaInsets" in src,
      "no_stale_onchange":
          "onChange(of: geo" not in src,
      "first_frame":
          "onAppear" in src
          and "insets: geo.safeAreaInsets" in src,
    }
src = code("MomentDuoRail.swift")
checks = judge(src)
mutant = src.replace(
    "onGeometryChange(", "onChange(of: geo.size) { _ in report(geo) } // (")
checks["mutant_red"] = not all(
    judge(mutant).values())
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord388" | grep -qv '=1$'; then
  bad "388 根探针原子快照锁未过：$ord388"
else
  ok "388 探针原子快照无陈旧混合写"
fi

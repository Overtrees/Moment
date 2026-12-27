# verify_ios 分段 88：组 [358] 诊断页资料库
# 卡精简（2026-12-27 用户：简洁明了）：状态
# 一句（篇数·附件数同行）、三动作保留、危险
# 救援行紧凑化后果只在确认面。负对照：两行
# DiagLine 堆叠回潮/SetRow 救援行回潮/确认
# 面摘除即红。Web 无资料库卡面（双端同值
# 以无卡为准，键保留供 iOS）。
echo "[358] 资料库卡精简（负对照：两行堆叠/SetRow救援/确认摘除即红）"
ord358=$(python3 - <<'PYEOF'
diag = "\n".join(
    ln for ln in open("MomentDiagView.swift").read().split("\n")
    if not ln.lstrip().startswith("//"))
store = diag.split("private var storeGroup")[1].split(
    "var body: some View")[0]
checks = {
  "status_one_line": "diag.store_memos" in store
      and "diag.store_attachments" in store
      and "DiagLine" not in store,
  "actions_kept": all(k in store for k in (
      "diag.clear_cache", "diag.verify_store",
      "diag.spotlight_probe")),
  "rescue_compact": "diag.enter_rescue" in store
      and "SetRow" not in store
      and "diag.rescue_consequence" not in store,
  "confirm_kept": "confirmationDialog" in diag
      and "diag.rescue_consequence" in diag
      and "enterRescueManually" in diag,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord358" ] && ok "CC358 资料库卡精简在位" \
  || bad "CC358 缺项：$ord358"

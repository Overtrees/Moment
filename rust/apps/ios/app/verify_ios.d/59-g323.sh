# verify_ios 分段 59：组 [323]（配对页方案 A
# 单卡聚焦锁）。负对照：状态胶囊/指纹标签/
# 四层无框图标/界面操控警示底/确认全宽主按
# 钮/QR 次级入口/宽屏双列/同卡状态变形任一
# 退役、旧长引导 pair_hint 回潮、能力短注
# 回长文即红。
echo "[323] 配对页方案 A 单卡聚焦（负对照：胶囊/图标/警示底/主按钮/QR 次级/双列退役或旧长文回潮即红）"
ord323=$(python3 - <<'PYEOF'
import json, glob
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
b = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgeAdvanced.swift")
icons = open("MomentIcons.swift").read() + open("MomentPermIcons.swift").read()  # SZ216拆分合读
langs = {p.split("/")[-1][:-5]: json.load(open(p))
         for p in glob.glob("../../web/lang/*.json")}
# 272 批 H 线：已配对/未配对胶囊随合并页退役
# （状态只认 hero 合成句），只留待配对两态。
new_keys = ("pair_status_pending", "pair_status_expired",
            "pair_fingerprint_hint", "pair_grant_title",
            "pair_required", "pair_qr_show",
            "pair_qr_or_scan", "pair_qr_same_session")
checks = {
  "status_capsules": all(
      f'"bridge.pair_status_{s}"' in b
      for s in ("pending", "expired"))
      and "pair_status_paired" not in b
      and "pair_status_unpaired" not in b
      and "pairCapsule(" in b
      and "bridge.pair_expires" in b
      and "shortTimeText(" in b,
  "fingerprint_label": '"bridge.fingerprint"' in b
      and '"bridge.pair_fingerprint_hint"' in b
      and "Text(pending.fingerprint)" in b,
  # 融合改判：四层正式符号整组 PermGlyph
  "scope_icons_unframed": all(
      f"glyph: .{i}" in b for i in (
          "eye", "pencil", "wrench", "cursor"))
      and "enum PermGlyph" in icons
      and "case shield, eye, pencil, wrench, cursor" in icons
      and '"bridge.pair_required"' in b
      and '"bridge.pair_grant_title"' in b,
  "uidrive_warning_row": "warning: true" in b
      and "T.warning.opacity(0.12)" in b,
  "primary_full_width": "pairPrimary(" in b
      and ".frame(maxWidth: .infinity)" in b
      and "bridge.pair_confirm" in b
      and "bridge.pair_restart" in b
      and "bridge.pair_start" in b
      and "busy: bridge.pairConfirming" in b,
  "qr_secondary": '"bridge.pair_qr_show"' in b
      and "ui.showQR.toggle()" in b
      and "wide || ui.showQR" in b
      and '"bridge.pair_qr_or_scan"' in b,
  # 272 批改判：双列认实际容器宽阈值（令牌
  # 派生），整窗谓词 bridgeTwoColumn 退役。
  "wide_two_column": "containerW >= 32 + 176" in b
      and "SubpageTier.minColumnWidth" in b
      and "pairIdentity(pending, expired, wide)" in b
      and "pairGrant(pending, expired, wide)" in b,
  "safety_and_semantics": all(
      s in b for s in (
          "moment.safety.pairing-scopes",
          "moment.safety.pairing-confirm",
          "moment.safety.revoke",
          "bridge.confirmPairing(scopes: sel)",
          "disabled: bridge.opsDisabled")),
  "old_long_copy_retired": "bridge.pair_hint" not in b
      and all("bridge.pair_hint" not in d
              for d in langs.values())
      and all(len(d["bridge.pair_cap_uidrive_note"]) <= 40
              for d in langs.values()),
  "five_lang_keys": all(
      f"bridge.{k}" in d
      for d in langs.values() for k in new_keys),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord323" ] && ok "CC323 配对页方案 A 在位" \
  || bad "CC323 缺项：$ord323"

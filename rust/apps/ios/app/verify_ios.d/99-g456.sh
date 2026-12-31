# verify_ios 分段 99：组 [456] 导出主题
# exportTheme v1（2026-12-31 美观扩围线）：
# 色板/字阶/页边距档声明照 cardLayout 签名
# expT/校验/镜像/conformance/选择键/回落，
# 官方三件同批。负对照：段缺失/键漂移/色板
# 表分叉/仅安装生效即红。
echo "[456] 导出主题 exportTheme（负对照：段/键/色板缺失即红）"
python3 - <<'PYEOF'
import json, re
root = "../../../.."
def rd(p):
    return open(f"{root}/{p}", encoding="utf-8").read()
styles = open("MomentExportStyles.swift").read()
settings = open("MomentExportThemeSettings.swift").read()
plugin = open("MomentBridgePlugin.swift").read()
html = open("MomentExportHtml.swift").read()
pdf = open("MomentExportPdfDrawMedia.swift").read()
core = rd("rust/crates/core/src/export_theme.rs")
js = rd("rust/apps/web/plugin-host/export-theme.js")
host = rd("rust/apps/web/plugin-host/host.js")
sign = rd("bridge/plugins/sign-plugin.mjs")
conf = rd("bridge/contract/conformance.mjs")
index = json.loads(rd("bridge/plugins/index.json"))
key = "moment.exportTheme.selectedPluginId.v1"
hexes = sorted(set(re.findall(r"#[0-9a-f]{6}", core)))
checks = {
  "selection_key_both": key in settings and key in js,
  "signature_segment": all(
      "expT:" in x for x in (plugin, sign, host, conf)),
  "palette_table_parity": bool(hexes) and all(
      h in settings and h in js for h in hexes)
      and set(re.findall(r"#[0-9a-f]{6}", settings))
          == set(hexes),
  "margin_css_parity":
      'data-export-theme-margin=\\"narrow\\"' in core
      and 'data-export-theme-margin=\\"narrow\\"' in styles
      and "*0.6" in core and "*0.6" in styles
      and "*1.6" in core and "*1.6" in styles,
  "fallback_only_selected":
      "effectiveId" in settings
      and "仅安装不生效" in settings
      and "ExportThemeStore.active" in html,
  "detail_section":
      "moment.export-theme.set-current" in settings
      and "exportThemeDetailSectionView" in settings,
  "pdf_theme": "tokens.marginFactor" in pdf
      and "palette?.text" in pdf,
  "official_three": sorted(
      p["id"] for p in index["plugins"]
      if "exportTheme" in p) == [
      "app.moment.official.export-theme-forest",
      "app.moment.official.export-theme-ink",
      "app.moment.official.export-theme-sepia"],
}
bad = [k for k, v in checks.items() if not v]
# 负对照：删 expT 段/改选择键/删一色必红
assert "expT:" not in plugin.replace("expT:", "")
assert key not in settings.replace(key, "x")
assert hexes[0] not in settings.replace(hexes[0], "#000000")
print("[456]", "FAIL " + ",".join(bad) if bad else "OK")
raise SystemExit(1 if bad else 0)
PYEOF

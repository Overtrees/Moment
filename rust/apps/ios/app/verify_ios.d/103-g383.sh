# verify_ios 分段 103：组 [383] 插件配置骨架
# configLayout iOS 解释器（2026-12-28 定版契
# 约）：宽容降级不拒包、secret 谓词忽略恒显、
# cfgL 签名绑定原始全量、定位钮认 action 行、
# 删 lat/lon 硬编占位。双签名（同日天气 278
# 根治）：signature 认无 cfgL 旧载荷、
# signatureV2 认全载荷，有 layout 必验 V2、
# 无 layout 带 V2 拒。负对照：删 secret 谓词
# 守卫/cfgL 段序错位/硬编坐标例回潮/双签门
# 拆除任一即红（行为面 conformance 双签向量）。
echo "[383] 插件配置骨架解释器/降级/cfgL绑定/双签名（负对照：删secret守卫/段序错位/硬编占位回潮/双签门拆除即红）"
ord383=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lay = code("MomentBridgePluginConfigLayout.swift")
plg = code("MomentBridgePlugin.swift")
frm = code("MomentBridgePluginConfigForm.swift")
def secret_guard(src):
    return "field.type != .secret" in src
def cfgl_order(src):
    i = src.find('"\\ncfg:"')
    j = src.find('"\\ncfgL:"')
    k = src.find('"\\natt:1"')
    return 0 <= i < j < k
def no_hardcoded_example(src):
    return "23.1291" not in src \
        and "113.2644" not in src
def dual_sign_gate(src):
    return 'str("signatureV2")' in src \
        and "includeLayout: false" in src \
        and "hasLayout == !m.signatureV2.isEmpty" \
            in src \
        and "signingPayload(package)" in src
def collapsed_strip(src):
    return "strippedForHash(raw)" in src \
        and 'removeValue(forKey: "collapsed")' \
            in src \
        and "jsonBool(collapsed) != true" in src
import copy, hashlib, json
def canon(v):
    return json.dumps(v, sort_keys=True,
                      separators=(",", ":"),
                      ensure_ascii=False)
def stripped(v):
    v = copy.deepcopy(v)
    for s in v.get("sections", []):
        if isinstance(s, dict) \
                and s.get("collapsed") is not True:
            s.pop("collapsed", None)
    return v
def layout_hash(v):
    return hashlib.sha256(
        canon(stripped(v)).encode()).hexdigest()
base = {"version": 1, "sections": [
    {"id": "a", "rows": []}]}
with_false = {"version": 1, "sections": [
    {"id": "a", "collapsed": False, "rows": []}]}
with_true = {"version": 1, "sections": [
    {"id": "a", "collapsed": True, "rows": []}]}
row_collapsed = {"version": 1, "sections": [
    {"id": "a", "rows": [
        {"row": "divider", "collapsed": False}]}]}
checks = {
  "version_gate": "versionNumber == 1" in lay
      and "rawSections.isEmpty" in lay,
  "caps": "maxSections = 8" in lay
      and "maxRows = 40" in lay
      and "prefix(maxSections)" in lay,
  "action_whitelist":
      '"useCurrentLocation",' in lay
      and "pickNote" not in lay
      and "pickDate" not in lay,
  "secret_predicate_ignored": secret_guard(lay),
  "secret_guard_mutation_red": not secret_guard(
      lay.replace("field.type != .secret",
                  "field.type != .text")),
  "duplicate_first_wins":
      "!placed.contains(key)" in lay,
  "unplaced_appended":
      "unplaced" in lay
      and "sections[sections.count - 1].rows +="
          in lay,
  "segmented_cap":
      "field.options.count <= 3" in lay,
  "slider_range_gate":
      "case (.number, .slider):" in lay
      and "hi > lo" in lay,
  "secret_box_constant":
      "case .secret: return .secretBox" in lay,
  "canonical_json":
      "lexicographicallyPrecedes" in lay
      and "canonicalNumber" in lay
      and "escapeJSONString" in lay,
  "cfgl_binds_raw":
      "layoutHash" in lay
      and "configLayoutHash" in plg
      and 'dict["configLayout"]' in plg,
  "cfgl_order": cfgl_order(plg),
  "cfgl_order_mutation_red": not cfgl_order(
      plg.replace('"\\ncfgL:"', '"\\ncfgX:"')),
  "collapsed_false_stripped":
      collapsed_strip(lay),
  "collapsed_strip_mutation_red":
      not collapsed_strip(lay.replace(
          "strippedForHash(raw)", "raw")),
  "collapsed_false_same_hash":
      layout_hash(with_false) == layout_hash(base),
  "collapsed_true_diff_hash":
      layout_hash(with_true) != layout_hash(base),
  "row_collapsed_not_stripped":
      canon(stripped(row_collapsed))
          != canon(stripped(base)),
  "form_layout_branch":
      "if let layout = manifest.configLayout"
          in frm
      and "layoutView(layout)" in frm,
  "action_capsule":
      "locationButton(capsule: true)" in frm
      and "locationButton(capsule: false)" in frm,
  "auto_locate_gate":
      "layout.hasUseCurrentLocation" in frm
      and "shouldAutoLocate" in frm,
  "pair_segmented_note_divider":
      "case .pair(let first, let second):" in frm
      and ".pickerStyle(.segmented)" in frm
      and "case .note(let text, let textI18n):"
          in frm
      and "case .divider:" in frm
      and "expandedSections" in frm,
  "no_hardcoded_example":
      no_hardcoded_example(frm)
      and "field.placeholder" in frm,
  "hardcoded_mutation_red":
      not no_hardcoded_example(
          frm + ' "23.1291"'),
  "key_rejected_kept":
      "customKeyRejected" in frm,
  "dual_sign_gate": dual_sign_gate(plg),
  "dual_sign_gate_mutation_red":
      not dual_sign_gate(plg.replace(
          "hasLayout == !m.signatureV2.isEmpty",
          "true")),
  "dual_legacy_mutation_red":
      not dual_sign_gate(plg.replace(
          "includeLayout: false",
          "includeLayout: true")),
}
bad = [k for k, v in checks.items() if not v]
print("CC383 FAIL " + ",".join(bad) if bad
      else "CC383 OK")
PYEOF
)
if [ "$ord383" = "CC383 OK" ]; then
  ok "CC383 配置骨架解释器/降级/cfgL/定位action行齐"
else
  bad "CC383 缺项：$ord383"
fi

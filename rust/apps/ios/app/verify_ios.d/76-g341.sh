# verify_ios 分段 76：组 [341]（导出探针数据
# 层官方插件升级，2026-12-27 用户裁定）。负
# 对照：export_note 退回仅 MD/HTML、metaOnly
# 或 audit 标记缺失、pdf/card 二进制出桥、
# 失败静默成功、插件抽样/失败自检回退、索引
# 版本/哈希/五语与插件文件不一致、Web 对
# pdf/card 冒充可用、插件声明测试工具，任一
# 即红。
echo "[341] 导出核对插件化（负对照：四格式/metaOnly/audit/失败回码/索引对账漂移即红）"
ord341=$(python3 - <<'PYEOF'
import hashlib, json, pathlib, re
root = pathlib.Path("../../../..")
def read(p): return (root / p).read_text()
def code(p):
    return "\n".join(
        ln for ln in read(p).split("\n")
        if not ln.lstrip().startswith("//"))
read_tools = code(
    "rust/apps/ios/app/MomentBridgeReadTools.swift")
web = read("rust/apps/web/plugin-host/host.js")
plugin = read(
    "bridge/plugins/examples/export-audit.mplugin")
manifest = json.loads(re.search(
    r"\{.*\}", plugin.split("*/")[0], re.S).group(0))
index = json.loads(read("bridge/plugins/index.json"))
entry = [e for e in index["plugins"]
         if e["id"] == manifest["id"]][0]
checks = {
  "host_formats": all(k in read_tools for k in (
      '"md", "html", "pdf", "card"',
      "metaOnly", '"audit"',
      "PdfMaker()", "ShareCardImageComposer.compose",
      '"export_failed"', '"note_not_found"',
      "invalidParams", '"export_too_large"')),
  "host_audit_marks": all(k in read_tools for k in (
      '"nonEmpty"', '"noDeadRef"', '"hasBom"',
      '"hasChrome"', '"pages"', '"hasTitle"',
      '"width"', '"height"')),
  "no_binary_out": "pngData()" in read_tools
      and "base64EncodedString" not in read_tools,
  "plugin_samples": all(k in plugin for k in (
      'format: "md", sample: 50',
      'format: "html", sample: 10',
      'format: "pdf", sample: 3',
      'format: "card", sample: 3',
      "metaOnly: true", "failPath",
      "note_not_found", "invalid_params",
      "tool_unavailable_on_web")),
  "plugin_no_test_tools":
      not ({"export_probe", "export_fail_probe",
            "uitest_run", "scenarios_run"}
           & set(manifest["tools"])),
  "index_match":
      entry["version"] == manifest["version"] == "1.4.0"
      and entry["publicKey"] == manifest["publicKey"]
      and entry["sha256"] == hashlib.sha256(
          (root / "bridge/plugins/examples/"
           "export-audit.mplugin").read_bytes()
      ).hexdigest()
      and set(entry.get("nameI18n", {})) ==
          {"zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"}
      and set(entry.get("descriptionI18n", {})) ==
          {"zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"},
  "web_honest": all(k in web for k in (
      '"pdf", "card"', "metaOnly", "audit",
      "tool_unavailable_on_web")),
}
bad = [k for k, v in checks.items() if not v]
print("CC341 FAIL " + ",".join(bad) if bad
      else "CC341 OK")
PYEOF
)
if [ "$ord341" = "CC341 OK" ]; then
  ok "CC341 导出核对插件化（四格式 metaOnly audit/失败回码/抽样自检/索引五语对账/Web 诚实不可用）"
else
  bad "CC341 导出核对插件化漂移：$ord341"
fi

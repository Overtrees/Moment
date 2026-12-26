# verify_ios 分段 62：组 [327]（插件后缀
# .mplugin 全链锁）。
# 负对照：存量/索引回旧后缀、后缀判定散落
# 硬编、导入/索引绕过单点门、旧后缀兼容
# 被删、文件头/签名载荷标识被误改即红。
echo "[327] 插件后缀 .mplugin（负对照：旧后缀回潮/判定散落/兼容被删/标识误改即红）"
ord327=$(python3 - <<'PYEOF'
import glob, hashlib, json, os
root = "../../../.."
examples = glob.glob(root + "/bridge/plugins/examples/*")
index = json.load(open(root + "/bridge/plugins/index.json"))
plugin = open("MomentBridgePlugin.swift").read()
settings = open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read()
index_swift = open("MomentBridgePluginIndex.swift").read()
sign = open(root + "/bridge/plugins/sign-plugin.mjs").read()
conf = open(root + "/bridge/contract/conformance.mjs").read()
sha_ok = True
for e in index["plugins"]:
    name = e["url"].rsplit("/", 1)[-1]
    path = root + "/bridge/plugins/examples/" + name
    if not os.path.exists(path):
        sha_ok = False
        break
    data = open(path, "rb").read()
    if hashlib.sha256(data).hexdigest() != e["sha256"]:
        sha_ok = False
        break
checks = {
 "examples_all_mplugin":
   len(examples) == len(index["plugins"])
   and all(p.endswith(".mplugin") for p in examples),
 "index_urls_mplugin_sha":
   all(e["url"].endswith(".mplugin")
       for e in index["plugins"]) and sha_ok,
 "suffix_single_source":
   'static let fileExtension = "mplugin"' in plugin
   and "static func isPluginFileName" in plugin
   and "static func storedFileName" in plugin,
 "legacy_compat_one_version":
   'legacyFileSuffix' in plugin
   and '".moment-plugin.js"' in plugin
   and "legacyFileURL" in plugin,
 "import_gate_single_point":
   "isPluginFileName(url.lastPathComponent)"
     in settings
   and "plugin_bad_suffix" in settings
   and ".fileExtension" in settings,
 "index_gate_single_point":
   "isPluginFileName(" in index_swift,
 "store_no_hardcoded_suffix":
   plugin.count('".moment-plugin.js"') == 1
   and 'id + ".mplugin"' not in plugin,
 "format_identifiers_kept":
   '"/* moment-plugin"' in plugin
   and '"moment-plugin-v1"' in plugin,
 "author_tool_suffix":
   "<plugin.mplugin>" in sign
   and 'endsWith(".mplugin")' in sign,
 "conformance_suffix_check":
   'url 后缀 .mplugin' in conf,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord327" ] && ok "CC327 插件后缀 .mplugin 全链在位" \

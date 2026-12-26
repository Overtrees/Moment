# verify_ios 分段 56：组 [320]（插件商店改名锁）。
# 负对照：用户面旧名「插件索引/Plugin index」等回潮、
# 五语商店名缺失、内部 index 标识被改即红。
echo "[320] 插件商店改名（负对照：旧名回潮/五语缺失/内部标识被改即红）"
ord320=$(python3 - <<'PYEOF'
import json,glob
langs={p.split("/")[-1][:-5]:json.load(open(p)) for p in glob.glob("../../web/lang/*.json")}
store={"zh-CN":"插件商店","zh-TW":"外掛商店","en-US":"Plugin store","ja-JP":"プラグインストア","ko-KR":"플러그인 스토어"}
old=["插件索引","外掛索引","Plugin index","プラグイン索引","플러그인 색인"]
checks={
 "five_lang_store": all(langs[l].get("bridge.plugin_index_title")==v for l,v in store.items()),
 "no_old_name_userface": all(not any(o in str(v) for o in old) for d in langs.values() for v in d.values()),
 "guide_store": "插件商店" in langs["zh-CN"].get("guide.s6c_body","") and "27" in langs["zh-CN"].get("guide.s6c_body",""),
 "internal_index_kept": "plugin_index_title" in open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read(),
}
print(",".join(k for k,v in checks.items() if not v))
PYEOF
)
[ -z "$ord320" ] && ok "CC320 插件商店改名在位" \
  || bad "CC320 缺项：$ord320"

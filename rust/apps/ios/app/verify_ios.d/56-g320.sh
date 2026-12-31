# verify_ios 分段 56：组 [320]（插件商店改名锁）。
# 负对照：用户面旧名「插件索引/Plugin index」等回潮、
# 五语商店名缺失、内部 index 标识被改即红。
echo "[320] 插件商店改名（负对照：旧名回潮/五语缺失/内部标识被改即红）"
ord320=$(python3 - <<'PYEOF'
import json,glob
langs={p.split("/")[-1][:-5]:json.load(open(p)) for p in glob.glob("../../web/lang/*.json")}
# 2026-12-28 改判：锤子菜单纯标签（商店），计数键与插件商店标题键退役
store={"zh-CN":"商店","zh-TW":"商店","en-US":"Store","ja-JP":"ストア","ko-KR":"스토어"}
old=["插件索引","外掛索引","Plugin index","プラグイン索引","플러그인 색인"]
checks={
 "five_lang_store": all(langs[l].get("bridge.plugin_tab_store")==v and "bridge.plugin_tab_store_count" not in langs[l] for l,v in store.items()) and all("bridge.plugin_index_title" not in d for d in langs.values()),
 "no_old_name_userface": all(not any(o in str(v) for o in old) for d in langs.values() for v in d.values()),
 # 改判（2026-12-27 独立卡组定案）：指南认商店卡组/已安装卡组（产品面同词），旧「商店分组」为判据旧词、非指南漂移。
 # 改判血统（2026-12-31 六变体补齐索引47件+指南审计455）：件数认 index.json 实算派生，不抄字面。
 "guide_store": "锤子菜单" in langs["zh-CN"].get("guide.s6c_body","") and "商店/已安装/开发者" in langs["zh-CN"].get("guide.s6c_body","") and str(len(__import__("json").load(open("../../../../bridge/plugins/index.json"))["plugins"])) in langs["zh-CN"].get("guide.s6c_body",""),
 "internal_index_kept": "bridge.plugin_tab_store" in open("MomentBridgePluginSettings.swift").read(),
}
print(",".join(k for k,v in checks.items() if not v))
PYEOF
)
[ -z "$ord320" ] && ok "CC320 插件商店改名在位" \
  || bad "CC320 缺项：$ord320"

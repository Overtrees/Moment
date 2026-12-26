# verify_ios 分段 58：组 [322]（插件特性图标锁）。
# 负对照：十二件缺 icon/同图复用/分类色值域外/
# 商店已安装实况任一面未消费 icon/圆角框底
# 回潮/签名载荷不绑 icon 即红（2026-12-26
# 用户裁定无框， framed 断言改判 unframed）。
echo "[322] 插件特性图标（负对照：缺声明/复用/三面未同源/有框回潮即红）"
ord322=$(python3 - <<'PYEOF' || echo lock322_python_failed
import json
idx=json.load(open("../../../../bridge/plugins/index.json"))["plugins"]
syms=[p.get("icon",{}).get("symbol","") for p in idx]
tints=[p.get("icon",{}).get("tint","") for p in idx]
setv=open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read()
wid=open("MomentLiveOpsWidget.swift").read()
plug=open("MomentBridgePlugin.swift").read()
checks={
 "twelve_icons": len(idx)>0 and all(syms),
 "unique_symbols": len(set(syms))==len(syms),
 "tint_domain": set(tints)<={"ops","diag","create","connector"},
 "store_installed_badge": setv.count("pluginBadge(symbol:")>1,
 "unframed_store": "cornerRadius: 11" not in setv and ".foregroundStyle(color)" in setv,
 "unframed_liveops": "size * 0.3" not in wid and "RoundedRectangle" not in wid,
 "liveops_icon": "opIcon" in wid and "pluginTint" in wid,
 "payload_binds_icon": "icon=" in plug and "iconSymbol" in plug,
 "fallback_puzzle": "pluginDefault" in setv,
}
print(",".join(k for k,v in checks.items() if not v))
PYEOF
)
[ -z "$ord322" ] && ok "CC322 插件特性图标三面同源在位" \

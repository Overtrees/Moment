# verify_ios 分段 60：组 [324]（公众号草稿
# 连接器 + network 声明锁）。负对照：插件
# 缺席索引/network 域漂移/签名载荷不绑 net
# 行/安装不明示/五语缺键/冒充直推即红。
echo "[324] 公众号草稿插件与 network 声明（负对照：缺席/域漂移/不绑签名/不明示即红）"
ord324=$(python3 - <<'PYEOF' || echo lock324_python_failed
import json, glob
idx=json.load(open("../../../../bridge/plugins/index.json"))["plugins"]
oa=[p for p in idx if p["id"]=="app.moment.official.wechat-oa-draft"]
plug=open("MomentBridgePlugin.swift").read()
setv=open("MomentBridgePluginSettings.swift").read() + open("MomentBridgeExtUX.swift").read() + open("MomentBridgePluginDetail.swift").read()
src=open("../../../../bridge/plugins/examples/wechat-oa-draft.mplugin").read()
langs=glob.glob("../../web/lang/*.json")
checks={
 "in_index": len(oa)>0,
 "network_domain": bool(oa) and oa[0].get("network")==["api.weixin.qq.com"],
 "icon_connector": bool(oa) and oa[0].get("icon")=={"symbol":"newspaper","tint":"connector"},
 "payload_binds_net": "net:" in plug and "manifest.network" in plug,
 "install_discloses": "bridge.plugin_network_declared" in setv,
 "five_langs": len(langs)>2 and all("bridge.plugin_network_declared" in open(f).read() for f in langs),
 "honest_boundary": "host_net_and_credentials_pending" in src and "不直推" in src,
 "confirm_gate": "moment.confirm" in src,
}
print(",".join(k for k,v in checks.items() if not v))
PYEOF
)
[ -z "$ord324" ] && ok "CC324 公众号草稿插件与 network 声明在位" \
  || bad "CC324 缺项：$ord324"

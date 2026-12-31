# verify_ios 分段 99：组 [478] 灵动岛动态
# 描述+诊断不挂岛（2026-12-31 真机照片
# 「桥连接/已完成」定因）：标题认当前工
# 作用户话（tool.<name> 语言包单点）、副
# 题状态+计数、诊断回读/测试面不挂岛、
# 内部话语言值退役。负对照：标题回恒会
# 话名/诊断挂岛/内部话回潮即红。汇合锁
# 号顺延以汇合账为准。
echo "[478] 灵动岛动态描述（负对照：恒标题/诊断挂岛/内部话即红）"
ord478=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
live = code("MomentLiveOps.swift")
cont = code("MomentContinuedProcessing.swift")
tools = code("MomentBridgeTools.swift")
zh = json.load(open("../../web/lang/zh-CN.json"))
def judge(live, cont, tools, zh):
    return {
        "tool_title_single":
            "static func toolTitle(" in live
            and '"tool.\\(label)"' in live,
        "title_dynamic":
            "let title = Self.toolTitle(label)"
            in live
            and "bridgeLiveTitle" in live,
        "ended_keeps_title":
            "title: bridgeLiveTitle.isEmpty" in live,
        "subtitle_state_count":
            'Lang.t("liveops.running")' in cont
            and "writer?(title, subtitle)" in cont,
        "diag_no_island":
            "!Self.diagOpsTools.contains(name)"
            in tools
            and "!Self.bridgeTestTools.contains(name)"
            in tools
            and "if presentIsland {" in tools,
        "no_internal_copy":
            zh.get("liveops.bridge_session")
            == "后台任务"
            and zh.get("liveops.bridge_standby")
            == "等待任务",
    }
checks = judge(live, cont, tools, zh)
neg = judge(live.replace(
    "let title = Self.toolTitle(label)",
    'let title = Lang.t("liveops.bridge_session")'),
    cont, tools, zh)
checks["neg_const_title_red"] = not all(neg.values())
neg2 = judge(live, cont, tools.replace(
    "!Self.diagOpsTools.contains(name)", "true"),
    zh)
checks["neg_diag_island_red"] = not all(neg2.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord478" != "OK" ]; then
  echo "  FAIL [478] $ord478"; fail=1
else
  echo "  ok [478] 灵动岛动态描述+双负对照"
fi

# verify_ios 分段 128：组 [410] 插件回读
# 宿主整替（execute 单点序列化：字符串原文/
# undefined·null 空串/其余 JS JSON.stringify，
# 循环·BigInt 回 plugin_result_unserializable
# 带 Diag src，256KiB 上限照旧；runPayload
# 认任意顶层 JSON parseAny allowFragments）。
# 负对照：value.toString() 回潮即红。
echo "[410] 插件回读序列化整替（负对照：toString回潮即红）"
ord410=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
def audit(host, proto, tools):
    bad = []
    ex = host.split("func execute()")[1].split(
        "private func injectMoment")[0]
    # value.toString() 只许字符串原文分支一处，
    # 且须在 isString 守卫之后（无条件回潮红）。
    if ex.count("value.toString()") != 1 \
            or ex.find("value.isString") < 0 \
            or ex.find("value.isString") \
                > ex.find("value.toString()"):
        bad.append("value-toString-revival")
    for need in ("value.isString",
                 "value.isUndefined",
                 "value.isNull",
                 '"JSON"',
                 '"stringify"',
                 "plugin_result_unserializable",
                 "result_unserializable",
                 "src=plugin:",
                 "plugin_result_too_large",
                 "maxResultBytes"):
        if need not in ex:
            bad.append("execute-missing:" + need)
    if "static func parseAny" not in proto \
            or ".allowFragments" not in proto:
        bad.append("parseAny-missing")
    rp = tools.split("func runPayload")[1].split(
        "static func pluginsRun")[0]
    if "parseAny(r.detail)" not in rp:
        bad.append("runPayload-not-parseAny")
    if "parseObject(r.detail)" in rp:
        bad.append("runPayload-object-only")
    return bad
host = code("MomentBridgePluginHost.swift")
proto = code("MomentBridgeProtocol.swift")
tools = code("MomentBridgePluginTools.swift")
problems = audit(host, proto, tools)
muts = [
    (host.replace("json.toString()",
                  "value.toString()", 1),
     proto, tools),
    (host.replace("plugin_result_unserializable",
                  "plugin_script_error"),
     proto, tools),
    (host, proto.replace(".allowFragments", ""),
     tools),
    (host, proto,
     tools.replace("parseAny(r.detail)",
                   "parseObject(r.detail)")),
]
for i, (h, p, t) in enumerate(muts):
    if not audit(h, p, t):
        problems.append(f"mutant-not-red:{i}")
print("410 " + ("OK" if not problems
                else "FAIL " + ";".join(problems)))
PYEOF
)
if [ "$ord410" = "410 OK" ]; then
  ok "410 回读单点序列化/parseAny全顶层（负对照变异红）"
else
  bad "410 插件回读锁未过：$ord410"
fi

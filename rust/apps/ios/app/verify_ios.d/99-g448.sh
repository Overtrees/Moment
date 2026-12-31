# verify_ios 分段 99：组 [448] 插件索引全量
# 验签（2026-12-31 卡片样式·经典未通过
# 验证根治）：索引每件 sha256/publicKey/
# version 与包 manifest 对账且签名工具
# verify 全绿——声明段（cardL 等）进签名
# 载荷后旧签包不得混入索引。负对照：
# 篡改正文副本 verify 必红。
echo "[448] 插件索引全量验签对账（负对照：篡改副本必红）"
ord448=$(python3 - <<'PYEOF'
import json, hashlib, subprocess, tempfile, os
base = "../../../../bridge/plugins"
idx = json.load(open(base + "/index.json"))
bad = []
for e in idx["plugins"]:
    fn = base + "/examples/" + e["url"].rsplit("/", 1)[-1]
    raw = open(fn, "rb").read()
    src = raw.decode()
    man = json.loads(src[src.index("{"):src.index("*/")]
                     .rsplit("}", 1)[0] + "}")
    if hashlib.sha256(raw).hexdigest() != e["sha256"]:
        bad.append(e["id"] + ":sha")
    if man.get("publicKey") != e.get("publicKey"):
        bad.append(e["id"] + ":pubkey")
    if man.get("version") != e.get("version"):
        bad.append(e["id"] + ":version")
    r = subprocess.run(["node", base + "/sign-plugin.mjs",
                        "verify", fn],
                       capture_output=True, text=True)
    if r.returncode != 0:
        bad.append(e["id"] + ":sig")
# 负对照：篡改正文一字，verify 必红。
src = open(base + "/examples/card-style-classic.mplugin").read()
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, "tampered.mplugin")
    open(p, "w").write(src + "\n// tamper")
    r = subprocess.run(["node", base + "/sign-plugin.mjs",
                        "verify", p],
                       capture_output=True, text=True)
    neg = r.returncode != 0
print("OK" if not bad and neg and len(idx["plugins"]) >= 44
      else "BAD " + ",".join(bad) + f" neg={neg}")
PYEOF
)
if [ "$ord448" != "OK" ]; then
  echo "  FAIL [448] $ord448"; fail=1
else
  echo "  ok [448] 索引全量验签对账+篡改负对照"
fi

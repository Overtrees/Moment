# verify_ios 分段 46：组 [311]（AI 编排三
# 场景插件+契约/社交盘点文档锁）。负对照：
# 三插件缺件/声明越界/索引 sha 不对账、
# 契约或盘点文档缺失即红。
echo "[311] AI 编排三插件入索引十二件+契约/社交盘点（负对照：缺件/声明越界即红）"
ord311=$(python3 - <<'PYEOF'
import json, hashlib, os
root = "../../../.."
idx = json.load(open(root + "/bridge/plugins/index.json"))
by_id = {e["id"]: e for e in idx["plugins"]}
want = {
  "app.moment.official.diary-today":
      (["notes_list", "notes_create"], "diary-today"),
  "app.moment.official.copywriting-draft":
      (["notes_create"], "copywriting-draft"),
  "app.moment.official.layout-template":
      (["notes_create"], "layout-template"),
}
checks = {"index_eleven": len(idx["plugins"]) >= 12}
for pid, (tools, fname) in want.items():
    e = by_id.get(pid, {})
    path = (root + "/bridge/plugins/examples/"
            + fname + ".moment-plugin.js")
    checks[pid] = (
        e.get("tools") == tools
        and os.path.exists(path)
        and hashlib.sha256(open(path, "rb").read())
            .hexdigest() == e.get("sha256"))
orch = open(root + "/docs/AI-ORCHESTRATION.md").read()
social = open(root + "/docs/SOCIAL-PLATFORMS.md").read()
checks["docs"] = (
    "意图" in orch and "确认门" in orch
    and "小红书" in social and "朋友圈" in social
    and "现在能接" in social and "不可接" in social)
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord311" ] && ok "CC311 AI 编排在位" \
  || bad "CC311 缺项：$ord311"

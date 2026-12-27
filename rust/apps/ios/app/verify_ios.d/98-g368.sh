# verify_ios 分段 98：组 [368] 权限页
# 三条修正（2026-12-27 19:43 用户真机图）：
# AI 授权描述保留、摘要卡含正在被使用项、
# 标签改权限请求且已授权项在请求卡自动
# 隐藏。负对照：描述误删/已授权回请求组/
# 旧标签回潮/五语键缺，任一即红。
echo "[368] 权限页正在被使用+权限请求（负对照：描述误删/已授权回请求组/旧标签回潮即红）"
ord368=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
permv = code("MomentPermissionsView.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
summary = permv[permv.index("private var summaryCard"):]
checks = {
  # 描述保留在摘要卡内、正在被使用行整行
  # 移入同卡。
  "summary_in_use":
      '"perm.split_line"' in summary
      and '"perm.in_use_title"' in summary
      and "inUseKinds" in summary
      and "row(inUseKinds[idx])" in summary,
  # 请求组认 requestKinds（grant 减已授权
  # 单点 isInUse），不再直呈 grantKinds 全集。
  "request_hides_granted":
      "private var requestKinds" in permv
      and "filter { !isInUse($0) }" in permv
      and '"perm.group_request"' in permv
      and "PermKind.grantKinds, 16" not in permv
      and "group_grant" not in permv,
  # 五语键齐、旧键退役、中文标签为权限请求。
  "lang_five":
      all(all(p.get(k) for k in (
          "perm.group_request",
          "perm.split_line",
          "perm.in_use_title",
          "perm.in_use_none"))
          and "perm.group_grant" not in p
          for p in packs.values())
      and packs["zh-CN"]["perm.group_request"]
          == "权限请求",
}
bad = [k for k, v in checks.items() if not v]
print("CC368 FAIL " + ",".join(bad) if bad
      else "CC368 OK")
PYEOF
)
if [ "$ord368" = "CC368 OK" ]; then
  ok "CC368 权限页描述保留+正在被使用+权限请求隐藏已授权"
else
  bad "CC368 缺项：$ord368"
fi

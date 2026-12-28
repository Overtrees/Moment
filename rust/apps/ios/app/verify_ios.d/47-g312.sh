# verify_ios 分段 47：组 [312]（官方运维插件
# 续批锁）。负对照：运维插件声明写/ops/测试
# 专用工具、索引缺件/sha 漂移、报告冒充
# （超限/截断不单列）即红。
echo "[312] 官方运维插件三件/索引七件只读最小声明（负对照：声明越界、冒充通过即红）"
ord312=$(python3 - <<'PYEOF'
import json, hashlib
root = "../../../.."
idx = json.load(open(root + "/bridge/plugins/index.json"))
by_id = {e["id"]: e for e in idx["plugins"]}
ops = {
  "app.moment.official.health-check":
      ["bridge_status", "app_state",
       "rescue_status", "notes_list"],
  "app.moment.official.data-audit":
      ["notes_list", "notes_get"],
  "app.moment.official.backup-audit":
      ["notes_list", "export_note", "app_state"],
}
write_ops = {
  "notes_soft_delete", "notes_delete_permanent",
  "notes_create", "notes_batch",
  "editor_insert_block", "editor_update_block",
  "editor_delete_block", "backup_restore_snapshot",
  "ops_refresh", "rescue_clear_caches",
  "uitest_run", "scenarios_run", "export_probe",
}
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
crypto = strip("MomentBridgeCrypto.swift")
psettings = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgePluginDetail.swift")
bsettings = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgePluginDetail.swift") + strip("MomentBridgeAdvanced.swift")
def src(name):
    return open(root + "/bridge/plugins/examples/"
                + name + ".mplugin").read()
checks = {
  "index_seven": len(idx["plugins"]) >= 7 and all(
      by_id.get(k, {}).get("tools") == v
      for k, v in ops.items()),
  "index_sha": all(
      hashlib.sha256(open(
          root + "/bridge/plugins/examples/"
          + k.rsplit(".", 1)[1]
          + ".mplugin", "rb").read()
      ).hexdigest() == by_id[k]["sha256"]
      for k in ops),
  # 只读最小声明：源码不调用写/ops/测试工具
  "readonly_calls": all(
      ('moment.call("' + t + '"') not in src(
          k.rsplit(".", 1)[1])
      for k in ops for t in write_ops),
  # 健康检查异常点名不冒充健康
  "health_warnings":
      "warnings" in src("health-check")
      and "memo_count_mismatch" in src("health-check"),
  # 数据审计截断如实、孤儿嫌疑单列
  "audit_honest":
      "truncated" in src("data-audit")
      and "orphanAttachmentSuspects"
          in src("data-audit"),
  # 备份核对超限单列、恢复点对账
  "backup_honest":
      "exportOversize" in src("backup-audit")
      and "recycleRestorePoints"
          in src("backup-audit")
      and "restoreReady" in src("backup-audit"),
  # 权限跟随配对（13:23 裁定）：声明 write/ops
  # 不在安装时因未授拒绝，有效集交集钳制；
  # 测试专用仍拒
  "scope_follow_pairing":
      "exceeds" not in crypto
      and "requiredScopes" in crypto
      and "intersection(callable)" in crypto
      and "test-only tool cannot" in crypto,
  # 安装确认明示所需/已授/未授，配对页注上限
  "scope_relation_ui":
      "bridge.plugin_scope_granted" in psettings
      and "bridge.plugin_scope_not_granted" in psettings
      and "bridge.pair_plugin_note" in bsettings
      and "grantWrite" in bsettings
      and "grantOps" in bsettings,
  "lang_scope_keys": all(
      all(k in json.load(open(
          "../../web/lang/%s.json" % c))
          for k in ("bridge.plugin_scope_granted",
                    "bridge.plugin_scope_not_granted",
                    "bridge.pair_plugin_note"))
      for c in ("zh-CN", "zh-TW", "en-US",
                "ja-JP", "ko-KR")),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord312" ] && ok "CC312 官方运维插件三件在位" \
  || bad "CC312 缺项：$ord312"

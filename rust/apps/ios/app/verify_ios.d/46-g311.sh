# verify_ios 分段 46：组 [311]（官方插件首批
# + moment.confirm 两段确认锁）。负对照：删除
# 插件无 confirm 预览、confirm 默认接受、等待
# 期不顺延 deadline、索引条目缺件/声明含测试
# 专用工具即红。
echo "[311] 官方插件首批/confirm两段确认/索引四件（负对照：静默删、默认接受、声明越界即红）"
ord311=$(python3 - <<'PYEOF'
import json, hashlib, os
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
host = strip("MomentBridgePluginHost.swift") + strip("MomentBridgePluginHostOps.swift")  # HostOps拆分合读（confirm实现迁Ops）
root = "../../../.."
idx = json.load(open(root + "/bridge/plugins/index.json"))
by_id = {e["id"]: e for e in idx["plugins"]}
official = {
  "app.moment.official.export-audit":
      ["notes_list", "export_note"],
  "app.moment.official.tag-audit": ["notes_list"],
  "app.moment.official.empty-cleanup":
      ["notes_list", "notes_soft_delete"],
}
def plugin_src(name):
    return open(root + "/bridge/plugins/examples/"
                + name + ".mplugin").read()
checks = {
  # 索引四件齐（示例 + 官方三件），声明最小集
  "index_four": len(idx["plugins"]) >= 4 and all(
      by_id.get(k, {}).get("tools") == v
      for k, v in official.items()),
  # sha256 与本地文件对账（防索引张冠李戴）
  "index_sha": all(
      hashlib.sha256(open(
          root + "/bridge/plugins/examples/"
          + k.rsplit(".", 1)[1]
          + ".mplugin", "rb").read()
      ).hexdigest() == by_id[k]["sha256"]
      for k in official),
  # 删除插件两段确认：confirm 在 soft_delete 前，
  # 取消分支零删除
  "cleanup_confirm_first":
      plugin_src("empty-cleanup").index("moment.confirm")
      < plugin_src("empty-cleanup").index(
          'moment.call("notes_soft_delete"')
      and "declined" in plugin_src("empty-cleanup"),
  # 只读插件不声明写工具
  "readonly_minimal":
      "notes_soft_delete" not in plugin_src("export-audit")
      and "moment.call(\"notes_list\""
          in plugin_src("tag-audit"),
  # 宿主 confirm：默认拒绝（accepted 初值 false、
  # 无呈现面回 false）、等待顺延 deadline、
  # 标题带插件名、Diag 记行
  "host_confirm":
      "__momentConfirm" in host
      and "confirm: function" in host
      and "var accepted = false" in host
      and "extendDeadline(" in host
      and "confirm_shown" in host
      and "confirm_result" in host
      and "manifest.name" in host,
  # watchdog 认动态 deadline 重排（confirm 等待
  # 不误判超时）
  "watchdog_dynamic":
      "session.currentDeadline" in host
      and "currentDeadline" in host,
  # 五语确认键齐
  "lang_confirm": all(
      "bridge.plugin_confirm_execute" in json.load(open(
          "../../web/lang/%s.json" % c))
      for c in ("zh-CN", "zh-TW", "en-US",
                "ja-JP", "ko-KR")),
  # 盘点文档在位
  "official_doc": os.path.exists(
      root + "/bridge/plugins/OFFICIAL.md"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord311" ] && ok "CC311 官方插件首批/confirm在位" \
  || bad "CC311 缺项：$ord311"

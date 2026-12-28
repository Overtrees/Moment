# verify_ios 分段 84：组 [354] 设置四卡
# （2026-12-27 重构改判，血统：原设置分组
# 差项通用三子组/扩展组头/其他诊断关于，
# 用户 12 条整替）：无分组标题/副标题只留
# 状态文本，界面视觉+语言同卡、扩展卡含
# 应用权限、数据三行、指南/版本号/联系；
# 编辑/通知/诊断入口退役（双栏灵动岛归界
# 面视觉页、通知状态归应用权限页、诊断归
# 扩展后台任务）。负对照：组头/副标题/诊
# 断行/关于旧名任一回潮即红。
echo "[354] 设置四卡（负对照：组头/副标题/诊断行/关于旧名回潮即红）"
ord354=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = code("MomentSettings.swift")
adv = code("MomentSettingsAdvanced.swift")
tsize = code("MomentTextSize.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
# 2026-12-28 settingsRows 改判：卡内行序
# 认声明表段，状态呈现认 rootRow 单点。
vis = tsize[tsize.find('key: "visual"'):
            tsize.find('key: "extensions"')]
ext = tsize[tsize.find('key: "extensions"'):
            tsize.find('key: "data"')]
checks = {
  # 界面视觉+语言同卡序位，状态文本行尾。
  "visual_card":
      0 <= vis.find("settings.visual")
      < vis.find("settings.language")
      and vis.count("status: .") == 2
      and "metaKey" not in vis,
  # 根页无分组标题标签（SectionHeader 只
  # 供二级子页，根段零消费）。
  "no_group_headers":
      "SectionHeader(" not in root
      and "generalSection" not in root
      and "permissionsSection" not in root,
  # 已归扩展不在设置重复：天气/诊断行与
  # 搜索条目零残留。
  "no_weather_diag_dup":
      '"settings.weather"' not in root
      and 'id: "weather"' not in root
      and 'id: "diag"' not in root
      and 'id: "permissions"' not in root
      and '"settings.diag"' not in root,
  # 扩展卡：扩展项下应用权限，状态摘要。
  "extensions_card":
      0 <= ext.find("settings.bridge")
      < ext.find("perm.app_title")
      and "status: .permSummary" in ext
      and "metaKey" not in ext,
  # 数据三行状态文本 + 回收站名落定。
  "data_rows":
      "settingsRecycleMeta" in root
      and "recycleAutopurgeEnabled" in adv
      and "settings.storage_usage" in tsize
      and "settingsStorageMeta" in root
      and packs["zh-CN"]["recycle.title"]
          == "回收站",
  # 其他卡指南/版本号/联系，关于退役。
  "other_version":
      "SettingsVersionRow()" in root
      and "SettingsContactRow()" in root
      and "SettingsAboutRow" not in root + adv
      and "settings.version" in adv,
  # 界面视觉 276 布局：背景色三选、文字
  # 大小独立卡；编辑卡组退役、灵动岛默认
  # 保留（2026-12-28）。
  "visual_page":
      "menu.twopane" not in tsize
      and "SettingsLiveToggleRow" not in tsize
      and "settings.background" in tsize
      and "TextSizeRow()" in tsize
      and "liveActivityEnabled" in code(
          "MomentLiveOps.swift"),
  # 五语新键齐平、退役键清零。
  "lang_five":
      all(all(p.get(k) for k in (
          "settings.visual",
          "settings.background",
          "settings.version",
          "settings.storage_usage"))
          for p in packs.values())
      and all("diag.entry_sub" not in p
              and "perm.app_sub" not in p
              for p in packs.values()),
}
bad = [k for k, v in checks.items() if not v]
print("NL354 FAIL " + ",".join(bad) if bad
      else "NL354 OK")
PYEOF
)
if [ "$ord354" = "NL354 OK" ]; then
  ok "NL354 设置四卡（视觉语言同卡/扩展含应用权限/数据三行/版本号/无组头副标题）"
else
  bad "NL354 设置四卡漂移：$ord354"
fi

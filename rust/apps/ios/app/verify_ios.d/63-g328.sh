# verify_ios 分段 63：组 [328]（天气/权限
# 入口移高级页+双列适配锁，用户 2026-12-26
# 裁定）。负对照：主页两行回潮、高级页缺
# 行/目的地、双列谓词非单源或 compact 非
# 单列、五语键缺失即红。
echo "[328] 天气权限入高级页/宽屏双列compact单列（负对照：主页回潮、高级缺行、谓词散落即红）"
ord328=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = strip("MomentSettings.swift")
adv = strip("MomentSettingsAdvanced.swift")
layout = strip("MomentSubpageLayout.swift")
rows = ('SetRow(title: Lang.t("perm.title")',
        'SetRow(title: Lang.t("settings.weather")')
checks = {
  # 主页两行零残留、高级页各恰一
  "moved": all(r not in root
               and adv.count(r) == 1
               for r in rows),
  # 高级页目的地与自检动作同体，根路由
  # （景直达）保留不变
  "routes": all(s in adv for s in (
      "case diag, weather, permissions",
      "WeatherView()", "PermissionsView()",
      '"openWeather"', '"openPermissions"'))
      and "case .weather: route = .weather" not in root
      and '"openWeather"' in root
      and '"openPermissions"' in root,
  # 双列谓词单源：layout 定义认 wide/28，
  # 高级页只消费令牌、compact 单卡三行
  "two_column":
      "var advancedTwoColumn" in layout
      and "twoColumn(.wide, gutter: Self.groupGutter)" in layout  # 272批A槽距令牌
      and adv.count("advancedTwoColumn") == 1
      and "leftColumn" in adv
      and "rightColumn" in adv,
  # 行序诊断<权限<天气（定义序）
  "order": (adv.find('Lang.t("settings.diag")')
      < adv.find('Lang.t("perm.title")')
      < adv.find('Lang.t("settings.weather")')),
}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    pack = json.load(open(
        "../../web/lang/%s.json" % code))
    if any(k not in pack for k in (
            "perm.title", "perm.summary_ok",
            "settings.weather",
            "settings.weather_sub",
            "settings.advanced")):
        checks["lang_" + code] = False
print(",".join(k for k, v in checks.items()
               if not v))
PYEOF
)
[ -z "$ord328" ] && ok "CC328 天气权限高级页归属/双列单源在位" \
  || bad "CC328 缺项：$ord328"

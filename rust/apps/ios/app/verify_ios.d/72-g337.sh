# verify_ios 分段 72：组 [337]（合入顺延）（子页双列
# S+M B 线，272 批）。负对照：指南目录回
# 全宽单列/胶囊回横排、搜索结果或空态出
# 网格、栏顶 topPad 回写死、窄列纵排退役、
# SetRow 图标回可选或新消费方漏配、权限
# 图标回恒 accent、豁免标记或 DESIGN 登记
# 缺失、改动 Swift 破 1000 行，任一即红。
# SetRow 漏配棘轮：扩展入口卡 4 行归 A 线
# 补齐（合入 A 先 B 后），本锁认其余消费方
# 零漏配且该文件漏配数只减不增（≤4），
# A 补齐后自动归零通过、无需改锁。
echo "[337] 子页双列S+M B线（负对照：目录/搜索出网格、栏顶写死、纵排退役、图标漏配、豁免未登记即红）"
ord337=$(python3 - <<'PYEOF'
import glob, re
def read(p):
    return open(p).read()
def code(p):
    return "\n".join(
        ln for ln in read(p).split("\n")
        if not ln.lstrip().startswith("//"))
guide = code("MomentUserGuide.swift")
settings = code("MomentSettings.swift")
shared = code("MomentSettingsAdvanced.swift")
backup = code("MomentSettingsBackup.swift")
weather = code("MomentSettingsWeather.swift")
perm = code("MomentPermissionsView.swift")
diag = code("MomentDiagView.swift")
lang = code("MomentSettingsLanguage.swift")
recycle = code("MomentRecycleBin.swift")
layout = read("MomentSubpageLayout.swift")
design = read("../../../../DESIGN.md")
checks = {
  "guide_grid": "private func cardGrid" in guide
      and "private func emptyInGrid" in guide
      and guide.count("cardGrid {") >= 4
      and "capsules(entry)" in guide
      and "spacing: 11" not in guide,
  "settings_search_grid":
      "private var searchEmpty" in settings
      and settings.count("LazyVGrid(columns: [") == 2
      and ".settingsTwoColumn ? 4 : 32" in settings,
  "setrow_icon_required":
      "struct SetRow: View" in shared
      and "var icon: String\n" in shared.split(
          "struct SetRow: View")[1].split(
          "struct ToggleRow")[0],
  "backup_top_stack":
      ".backupTwoColumn\n                                    ? 4 : 24"
          in backup
      and "opTexts(op, wrap: true)" in backup
      and "opBadge(op)" in backup
      and "warningRow(alertText)" in backup
      and "backup.status_never" in backup
      and "backup.alert_never" in backup
      and "backup.busy" in backup
      and "ProgressView()" in backup
      and "Icons.docRichtext" in backup
      and "historyEmptyCard" in backup
      and 'Lang.t(\n                                "backup.history_empty")'
          not in backup,
  "weather_icon_exempt":
      "Icons.cloudSun" in weather
      and "全宽豁免（272 批登记）"
          in read("MomentSettingsWeather.swift"),
  "perm_color_top_stack":
      'IconCategory.color("create")' in perm
      and 'IconCategory.color("ops")' in perm
      and 'IconCategory.color("diag")' in perm
      and 'IconCategory.color("connector")' in perm
      # 改判（351 权限两面）：摘要卡在上，
      # 双/单列栏顶统一 16，不再 16/24 分档。
      and 'PermKind.activeKinds, 16)' in perm
      and ".settingsTwoColumn ? 16 : 24" not in perm
      and "statusWord(kind, status)" in perm
      and "spacing: 11" not in perm
      and "color: T.accent" not in perm,
  # 改判（2026-12-27 日志分类四条）：等级
  # segmented 退役，分类五档 inline 纵列
  # 全形态同式（长译名不截断）。
  "diag_stack":
      "categoryPicker" in diag
      and ".pickerStyle(.inline)" in diag
      and ".segmented" not in diag
      and "levelPicker" not in diag
      and "storeActionsLayout" in diag
      and "VStackLayout(" in diag
      and "HStackLayout(spacing: 10)" in diag,
  "lang_icon_recycle_gap":
      "Icons.globe" in lang
      # 回收改版整替管理卡：瘦条置顶、纵距认
      # VStack spacing 14（旧 summaryCard 下距
      # 20 随管理卡退役，负对照零残留）。
      and "private var slimBar" in recycle
      and "spacing: 14) {\n                        slimBar"
          in recycle
      and "summaryCard" not in recycle,
  "comments_aligned":
      "语言/天气/指南" in layout
      and "语言/手势" not in layout
      and "天气表单顺序单列" not in layout
      and "权限页三组" in layout,
  "exemptions_registered":
      all("全宽豁免" in read(f) for f in [
          "MomentUserGuide.swift",
          "MomentSettings.swift",
          "MomentSettingsWeather.swift",
          "MomentPermissionsView.swift"])
      and "全宽豁免登记" in design,
  "line_cap": all(
      len(read(f).split("\n")) - 1 <= 1000
      for f in [
          "MomentUserGuide.swift",
          "MomentSettings.swift",
          "MomentSettingsBackup.swift",
          "MomentSettingsWeather.swift",
          "MomentPermissionsView.swift",
          "MomentDiagView.swift",
          "MomentSettingsLanguage.swift",
          "MomentRecycleBin.swift",
          "MomentSubpageLayout.swift"]),
}
# SetRow 全消费方漏配普查（括号配平取实参）。
missing = {}
for path in sorted(glob.glob("Moment*.swift")):
    src = code(path)
    for m in re.finditer(r"SetRow\(", src):
        i, depth = m.end(), 1
        while i < len(src) and depth:
            if src[i] == "(":
                depth += 1
            elif src[i] == ")":
                depth -= 1
            i += 1
        if "icon:" not in src[m.end():i - 1]:
            missing[path] = missing.get(path, 0) + 1
checks["setrow_no_missing"] = (
    set(missing) <= {"MomentBridgeSettings.swift"}
    and missing.get("MomentBridgeSettings.swift", 0) <= 4)
import json
split = {}
for code in ["zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"]:
    pack = json.load(open(
        "../../web/lang/" + code + ".json"))
    split[code] = pack.get("perm.split_line", "")
checks["perm_split_copy"] = (
    all(split.values())
    and all("›" not in v for v in split.values())
    and "系统权限在此" not in split["zh-CN"]
    and "Moment 扩展" in split["zh-CN"]
    and "splitLineText" in perm
    and "text.foregroundColor = T.textSecondary"
        in perm
    and "text[range].foregroundColor = T.accent"
        in perm)
risk = {}
for code in ["zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"]:
    pack = json.load(open(
        "../../web/lang/" + code + ".json"))
    risk[code] = pack.get(
        "backup.data_risk_note_app", "")
checks["backup_risk_copy_order"] = (
    all(risk.values())
    and risk["zh-CN"].startswith("笔记仅存本机")
    and backup.find("statusTitle")
        < backup.find("warningRow(alertText)")
        < backup.find("backup.export_title"))
bad = [k for k, v in checks.items() if not v]
print("CC337 FAIL " + ",".join(bad)
      + " missing=" + repr(missing)
      if bad else "CC337 OK")
PYEOF
)
if [ "$ord337" = "CC337 OK" ]; then
  ok "CC337 子页双列S+M B线（指南/搜索入格、栏顶收敛、窄列纵排、图标必填与分类色、豁免登记）"
else
  bad "CC337 子页双列S+M B线漂移：$ord337"
fi

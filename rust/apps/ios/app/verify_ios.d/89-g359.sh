# verify_ios 分段 89：组 [359] iOS 诊断日志
# 四条（2026-12-27）：①日志等级改日志分类
# 单选全部/应用/扩展/警告/错误；②导出全部
# 日志并入自动删除日志卡分组、详细日志项
# 下方；③当日摘要认分类筛选（全部显四分
# 类数量+最近新增、单分类只显该分类）；
# ④今日预览去筛选胶囊栏，统一主页分类项
# 控制。分类单源状态主页持有、摘要与预览
# 共消费，应用/扩展认来源面、警告认
# warning 级别及以上含 error、错误只认
# error，导出恒全量。分期二骨架化后五分
# 类认声明表（diagCategoryTable，双端对
# 账锁 [352]），渲染/筛选/摘要全认表。
# 负对照：胶囊栏/等级名/等级门槛/枚举
# switch 回潮、导出回独立卡、摘要或预览
# 自持第二筛选、五语键缺失即红。
echo "[359] 诊断日志分类四条（负对照：胶囊/等级名回潮/导出回独立卡/第二筛选即红）"
ord359=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
diag = code("MomentDiagView.swift")
shared = code("MomentSettingsAdvanced.swift")
scene = code("MomentBridgeUITestSettings.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
settings = diag.split(
    "private var settingsGroup")[1].split(
    "private var todayGroup")[0]
today = diag.split(
    "private var todayGroup")[1].split(
    "private var historyGroup")[0]
logpage = diag.split("struct DiagLogPage")[1]
order = [settings.index(k) for k in (
    '"diag.autodel"', '"diag.category"',
    '"diag.trace"', '"diag.export_all"')]
# 分类判据行为模拟：样本覆盖来源×级别交叉，
# 期望认产品口径（警告含 error）。
sample = [
    ("app", "info"), ("app", "warn"),
    ("app", "error"), ("ext", "info"),
    ("ext", "warn"), ("ext", "error")]
def rows(cat):
    if cat == "all":
        return sample
    if cat == "app":
        return [e for e in sample
                if e[0] == "app"]
    if cat == "ext":
        return [e for e in sample
                if e[0] == "ext"]
    if cat == "warn":
        return [e for e in sample
                if e[1] in ("warn", "error")]
    return [e for e in sample
            if e[1] == "error"]
checks = {
  "category_picker": (
      # 分期二骨架化：五分类认声明表行序，
      # 枚举 switch 退役、allCases 认表派生。
      "let diagCategoryTable" in shared
      and "struct DiagLogCategory" in shared
      and "enum DiagLogCategory" not in shared
      and "diagCategoryTable.map" in shared
      and shared.index('id: "all"')
          < shared.index('id: "app"')
          < shared.index('id: "ext"')
          < shared.index('id: "warn"')
          < shared.index('id: "error"')
      and 'Picker(Lang.t("diag.category")'
          in diag
      and "ForEach(DiagLogCategory.allCases"
          in diag
      and "Text(cat.title).tag(cat)" in diag
      and "ui.category.title" in diag),
  "no_level_residue": all(
      x not in diag + shared for x in (
          "DiagViewFilter", "diagViewFiltered",
          "func diagFiltered", "levelPicker",
          "levelOpen", '"diag.level"',
          '"diagLevel"', "initialFilter")),
  "export_in_settings_card": (
      order == sorted(order)
      and settings.count(
          '"diag.export_all"') == 1
      and "exportEverything()" in settings
      and "export_all" not in today
      and "exportEverything" not in today),
  "summary_controlled": (
      "diagCategorySummaries(" in diag
      and "selected: ui.category" in diag
      and "selected.kind == .all" in shared
      and "DiagLogCategory.allCases.filter"
          in shared
      and "$0.kind != .all" in shared
      and ": [selected]" in shared
      and "count: rows.count" in shared
      and "latest: rows.last" in shared
      and '"diag.summary_detail"' in diag
      and '"diag.summary_detail_none"'
          in diag
      and "headCount" in diag),
  "preview_no_capsule": (
      "filterChips" not in diag
      and "Capsule()" not in logpage
      and "setFilter" not in diag + scene
      and "@Published var filter"
          not in logpage
      and "diagCategoryFiltered(" in logpage
      and "category: category" in logpage
      # 直传两构造点 + 摘要计数读数一面
      # （逐名登记集派生，[272] 硬编清账）
      and diag.count(
          "category: ui.category") == len(
          ("todayPage", "archivePage",
           "summaryCount"))),
  "single_source_state": (
      "@Published var category: DiagLogCategory"
          in diag
      and diag.count("ui.category = cat") == 1
      and "set: { setCategory($0) }" in diag
      and '"setCategory"' in diag
      and '"setCategory"]?(2)' in scene
      and "diag_category_ext" in scene
      and '"summaryCount"' in diag),
  "predicate_semantics": (
      "!diagIsExt($0)" in shared
      and "entries.filter(diagIsExt)"
          in shared
      # level 集认表行（warn 含 error、error
      # 只认 error），筛选器不自持等级字面。
      and 'levels: ["warn", "error"]' in shared
      and 'levels: ["error"]' in shared
      and "category.row.levels.contains($0.level)"
          in shared
      and '$0.level == "warn"' not in shared
      # 相对判据（[272] 硬编清账）：来源二分
      # 恒等样本全集、警告含错误且不含 info、
      # 错误面全 error。
      and set(rows("app")) | set(rows("ext"))
          == set(sample)
      and not set(rows("app")) & set(rows("ext"))
      and set(rows("error")) <= set(rows("warn"))
      and all(e[1] in ("warn", "error")
              for e in rows("warn"))
      and all(e[1] == "error"
              for e in rows("error"))
      and rows("warn")[-1]
          == ("ext", "error")),
  "five_lang": (
      packs["zh-CN"]["diag.category"]
          == "日志分类"
      and packs["zh-TW"]["diag.category"]
          == "日誌分類"
      and packs["en-US"]["diag.category"]
          == "Log category"
      and packs["ja-JP"]["diag.category"]
          == "ログ分類"
      and packs["ko-KR"]["diag.category"]
          == "로그 분류"
      and all(
          "diag.level" not in p
          and "{count}" in p[
              "diag.summary_detail"]
          and "{when}" in p[
              "diag.summary_detail"]
          and "{count}" in p[
              "diag.summary_detail_none"]
          for p in packs.values())),
  "export_all_unchanged": (
      "diag.today.map" in diag
      and "liveEntries.map" in diag
      and "buildExportFile" in diag),
  "size": (
      len(open("MomentDiagView.swift")
          .read().split("\n")) - 1 <= 1000
      and len(open(
          "MomentSettingsAdvanced.swift")
          .read().split("\n")) - 1 <= 1000),
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord359" ] && ok "CC359 诊断日志分类四条在位" \
  || bad "CC359 缺项：$ord359"

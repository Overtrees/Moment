# verify_ios 分段 109：组 [391] 设置子页行
# 骨架 settingsRows（2026-12-28 分期四，
# 用户确认界面视觉页纳入、设置页及全部子
# 页）：双端声明表同键同序、渲染认表迭代、
# 未知行跳过留痕 src=skeleton、平台差异
# 行标明不假行。负对照：任一端表行增删/
# 改序、消费方退回硬编码行序、未知行静默
# 吞掉即红。
echo "[391] 设置行骨架双端同表（负对照：表漂移/硬编码回潮/未知行静默即红）"
ord391=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ios = code("MomentTextSize.swift")
web = open("../../web/src/settings.rs").read()
seg = ios[ios.index("enum SettingsSkeleton"):]
ios_keys = re.findall(r'\.init\(key: "([A-Za-z]+)",\s*kind:', seg)
wseg = web[web.index("SETTINGS_ROWS"):web.index("settings_rows(page")]
web_keys = re.findall(
    r'srow\("[A-Za-z]+","[a-z]+","[a-z]+","([A-Za-z]+)"'
    r'|key: "([A-Za-z]+)", kind: "action"', wseg)
web_keys = [a or b for a, b in web_keys]
root = code("MomentSettings.swift")
lang = code("MomentSettingsLanguage.swift")
backup = code("MomentSettingsBackup.swift")
recycle = code("MomentRecycleBin.swift")
main = open("../../web/src/main.rs").read()
wrecycle = open("../../web/src/recycle.rs").read()
checks = {
  "tables_same_keys_order":
      ios_keys == web_keys and len(ios_keys) >= 20,
  "ios_root_iterates":
      "SettingsSkeleton.sections(page: .root)" in root
      and "visualSection" not in root,
  "ios_visual_iterates":
      "sections(page: .visual)" in ios,
  "ios_language_iterates":
      'section("languageList")' in lang,
  "ios_backup_iterates":
      'section("backupActions")' in backup,
  "ios_recycle_iterates":
      'section("recycleMain")' in recycle,
  "web_root_iterates":
      'settings_sections("root")' in web
      and 'settings_rows("root", section)' in web,
  "web_visual_iterates":
      'settings_sections("visual")' in web,
  "web_backup_iterates":
      'settings_rows("backup", "backupActions")' in web,
  "web_language_iterates":
      'settings_rows("language", "languageList")' in main,
  "web_recycle_iterates":
      'settings_rows("recycle", "recycleMain")' in wrecycle,
  "unknown_logged_both":
      "src=skeleton" in ios
      and "src=skeleton" in web
      and "noteUnknownRow" in root,
  "platform_rows_marked":
      "platform: .ios" in ios
      and '"ios")' in web and '"web")' in web,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
if ios_keys != web_keys:
    print("ios_keys=" + ",".join(ios_keys))
    print("web_keys=" + ",".join(web_keys))
PYEOF
)
if printf '%s\n' "$ord391" | grep -qv '=1$'; then
  bad "391 设置行骨架锁未过：$ord391"
else
  ok "391 settingsRows 双端同表同序+全子页认表迭代"
fi

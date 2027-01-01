# verify_ios 分段 96：组 [366] 全页图标
# 语义色（2026-12-27 用户裁定：所有页
# 图标按功能/模块/语义适配，首页含）。
# 色表单源 T.icon* 与 Web --icon-* 同名
# 同值；accent 只表查看/选中/主动作。
# 负对照：子页直认 cat*/默认 accent 漏配/
# 锁定异色/同卡撞色回潮即红。
echo "[366] 全页图标语义色（负对照：cat直认/默认漏配/锁定异色回潮即红）"
ord366=$(python3 - <<'PYEOF'
import glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tok = code("MomentTokens.swift")
checks = {
  "semantic_table": all(
      f"static var icon{k}" in tok for k in (
          "Create", "Data", "Diag", "Connect",
          "Plugin", "Weather", "Safe", "Warn",
          "Danger")),
  # 消费面不直认 cat*（令牌定义除外）。
  "no_cat_direct": not any(
      "T.cat" in code(p) for p in glob.glob("*.swift")
      if "MomentTokens" not in p),
  # 菜单/斜杠/救援按功能分色非全蓝。
  "menu_slash_rescue":
      "slashIconColor" in code("MomentEditorMenus.swift")
      and code("MomentEditorViewPanels.swift").count(
          "iconColor: T.icon") >= 6
      and code("MomentRescue.swift").count(
          "iconColor: T.icon") >= 5,
  # 锁定统一安全绿；未知插件 tint 灰回落。
  "lock_safe_unknown_gray":
      "T.iconSafe" in code("MomentNoteLock.swift")
      and "default: return T.textSecondary"
          in (code("MomentIcons.swift") + code("MomentPermIcons.swift")),
  # glyph 行认调用方色（死参数收口）。
  "glyph_override":
      "colorOverride" in (code("MomentIcons.swift") + code("MomentPermIcons.swift"))
      and "colorOverride: iconColor"
          in code("MomentSettingsAdvanced.swift"),
  # 同卡去撞锚点：扩展插件紫/后台靛/诊断青
  # （天气行 2026-12-28 根治删除、插件单一
  # 入口，天气黄锚随之退役）；设置存储黄。
  "no_same_card_collision":
      all(k in code("MomentBridgeSettings.swift")
          for k in ("T.iconPlugin",
                    "T.iconData", "T.iconDiag"))
      and "T.iconWarn" in code("MomentTextSize.swift"), # 线N改判：存储黄认声明表tone映射
}
bad = [k for k, v in checks.items() if not v]
print("CC366 FAIL " + ",".join(bad) if bad
      else "CC366 OK")
PYEOF
)
if [ "$ord366" = "CC366 OK" ]; then
  ok "CC366 全页图标语义色单源+去撞在位"
else
  bad "CC366 缺项：$ord366"
fi

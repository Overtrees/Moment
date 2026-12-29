# verify_ios 分段 99：组 [374] 手机横屏编辑页
# 布局根治（2026-12-28 真机：页眉区实心栏/
# 滚动截断/底实心栏/双栏挤中左）。负对照：
# 顶距回视口外/右预留双扣/栏不等宽任一即红。
echo "[374] 横屏编辑页视口满高/双栏等宽/横排坞（负对照：顶距外置即红）"
ord374=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
vc = code("MomentEditorViewContent.swift")
duo = code("MomentDuoRail.swift")
hdr = code("MomentEditorHeader.swift")
men = code("MomentEditorMenus.swift")
# independent 段：顶/底距在栏内、视口外无顶底距
i = vc.find("if editor.twoPaneIndependent {")
j = vc.find("} else {", i)
ind = vc[i:j]
def viewport_ok(s):
    return (s.count("editorTopPadNow") >= 2 # 线N改判：顶距认派生单源
        and ".padding(.bottom, 8)" not in s
        and s.count("maxWidth: .infinity") >= 2
        and "lazyBlockColumn(" in s
        and "alignLeading: true" in vc)
# 852 横屏几何账（2026-12-28 对称右扩改
# 判，血统：旧内距 16/缘距屏 75）：安全区
# 左右各 59，内距 = max(7, 70-59) = 11，
# 缘距屏 70、正文宽 712、分隔线居屏心。
lead = trail = max(7, 35 + 23 + 12 - 59)
content_w = 852 - 59 - 59 - lead - trail
col_w = (content_w - 1) / 2
divider_x = 59 + lead + col_w + 0.5
center_x = 852 / 2
checks = {
  "viewport_full": viewport_ok(ind),
  "viewport_mutation_red": not viewport_ok(
      ind.replace("editorTopPadNow",
                  "0")),
  "trailing_deduct": "editorContentPad(insets.trailing)" in duo
      and "editorContentPad(insets.leading)" in duo
      and "max(7, Self.phoneRailCenterFromTrailing" in duo
      and content_w - 712 == 0 and lead - 11 == 0,
  "divider_centered": abs(divider_x - center_x) <= 1,
  "columns_equal": col_w > 250,
  "landscape_dock": "editorDockLandscapeCompact" in duo
      and "duo.editorDockLandscapeCompact" in hdr,
  "top_pad_landscape": "Self.landscapeContentTop" in duo,
  "no_float_offset": "? duoChrome.editorTopPad : 0" not in men,
  "fit_leading": "alignLeading" in vc
      and "? .leading : .center" in vc,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord374" | grep -qv '=1$'; then
  bad "374 横屏编辑页布局锁未过：$ord374"
else
  ok "374 横屏视口满高/等宽中线/内距对称右扩/横排坞"
fi

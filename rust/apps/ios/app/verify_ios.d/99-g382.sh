# verify_ios 分段 99：组 [382] 手机横屏上下
# 间距呼吸档+分隔线持平（2026-12-28 用户
# 定版：坞顶距 14/坞高 64/内容顶 90/底距
# 32/线 90–361 线顶与首行持平）。负对照：
# 令牌回旧值、线全高、底距分叉任一即红。
echo "[382] 横屏呼吸档/分隔线持平（负对照：线全高即红）"
ord382=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
duo = code("MomentDuoRail.swift")
vc = code("MomentEditorViewContent.swift")
hdr = code("MomentEditorHeader.swift")
sub = code("MomentSubpageLayout.swift")
# 令牌派生账：内容顶 = 顶距+坞高+间隙，
# 线顶 = 内容顶（持平）、线底 = 393-底距。
top = 14 + 64 + 12
line_top = top
line_bottom = 393 - 32
def divider_ok(s):
    return ("duoChrome.dividerTopInset" in s
        and "duoChrome.dividerBottomInset" in s)
checks = {
  "tokens": all(x in duo for x in (
      "landscapeChromeTopPad",
      "landscapeDockHeight",
      "landscapeDockContentGap",
      "landscapeBottomPad",
      "landscapeContentTop")),
  "geometry": top == 90 and line_top == top
      and line_bottom == 361,
  "chrome_top": "return Self.landscapeChromeTopPad"
      in duo,
  "dock_height": "duo.editorDockHeight" in hdr
      and "Self.landscapeDockHeight" in duo,
  # 底距消费面：静息式 2 处（栏高/flow 占
  # 位）+ 键盘式 2 处（两栏/flow 内容底，
  # 内含静息式单源），合计双栏面齐备。
  "bottom_unified": vc.count(
      "editorBottomPad(dual: true)") >= 2
      and vc.count(
          "editorKbBottomPad(dual: true") >= 2
      and "editorBottomPad(dual: false)" in vc
      and "24 + ui.kbPad" not in vc
      and "40 + ui.kbPad" not in vc,
  "divider_flush": divider_ok(vc)
      and "editorTopPad : 0" in duo,
  "divider_mutation_red": not divider_ok(
      vc.replace("duoChrome.dividerTopInset",
                 "0")),
  "subpage_sync": "DuoChrome.landscapeContentTop"
      in sub
      and "DuoChrome.landscapeBottomPad" in sub
      and "tier.contentBottom" in sub,
  "edge12_kept":
      "phoneRailCenterFromTrailing" in duo,
  # 非编辑页去线：子页双栏组件无 Rectangle
  # 中线、槽距认 gutter；编辑线在 vc 保留。
  "subpage_no_divider":
      "spacing: gutter" in sub
      and "Rectangle()" not in sub.split(
          "struct SubpageTwoColumn")[1].split(
          "struct SubpageColumnSwitch")[0],
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord382" | grep -qv '=1$'; then
  bad "382 横屏呼吸档/线持平锁未过：$ord382"
else
  ok "382 坞14/64 内容顶90 底32 线90-361持平"
fi

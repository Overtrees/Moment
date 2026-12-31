# verify_ios 分段 99：组 [447] 插件详情
# 运行/卸载不悬浮随页面滚动（2026-12-31
# 用户裁定）：iOS actionBar 入滚动面、已装
# 无 safeAreaInset 底栏（商店/待装底栏保
# 留）；Web actionBar 右栏流内无 sticky/
# fixed。居中/7-3 布局保留。负对照：旧
# 悬浮形态（actionBar 入 bar+底栏无门控/
# Web sticky）必红。
echo "[447] 插件详情运行/卸载随滚动不悬浮（负对照：旧悬浮底栏即红）"
ord447=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
detail = read("MomentBridgePluginDetail.swift")
panel = read("../../web/plugin-host/panel.js")

def judge(detail, panel):
    keys = detail.split("func detailActionKeys")[1] \
        .split("func detailActions")[0] \
        if "func detailActionKeys" in detail else ""
    bar = detail.split('case "actionBar":')[1] \
        .split("default:")[0] \
        if 'case "actionBar":' in detail else ""
    web_bar = panel.split("const actionBar =")[1] \
        .split("// 高级收一卡")[0] \
        if "const actionBar =" in panel else ""
    return {
      "ios_actionbar_in_scroll_not_bar":
          '"actionBar"' not in keys
          and '"primary", "confirm"' in keys
          and "part: .scroll" in detail,
      "ios_no_floating_bar_installed":
          "detailMode(target) != .installed" in detail
          and ".safeAreaInset(edge: .bottom)" in detail,
      "ios_center_7_3_kept":
          "? .leading : .center" in bar
          and "* 0.7" in bar and "* 0.3" in bar,
      "web_actionbar_in_flow":
          '{ key: "actionBar", column: "right" }'
              in panel
          and "position:" not in web_bar
          and "sticky" not in web_bar
          and "fixed" not in web_bar
          and "overflow:auto" in panel,
      "web_center_7_3_kept":
          "justify-content:center" in web_bar
          and "calc((100% - 16px) * 0.3)" in web_bar
          and "flex:7" in web_bar,
    }

checks = judge(detail, panel)
# 负对照：旧悬浮形态合成串必红
old_detail = detail.replace(
    '["primary", "confirm"]',
    '["actionBar", "primary", "confirm"]').replace(
    "detailMode(target) != .installed",
    "true")
old_panel = panel.replace(
    "const actionBar = installedId\n"
    "        ? `<div style=\"display:flex;",
    "const actionBar = installedId\n"
    "        ? `<div style=\"position:sticky;"
    "bottom:0;display:flex;")
neg = judge(old_detail, old_panel)
checks["neg_old_floating_red"] = not all(neg.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord447" != "OK" ]; then
  echo "  FAIL [447] $ord447"; fail=1
fi

# verify_ios 分段 99：组 [446] 插件详情
# 动作栏（2026-12-31 真机判读）：安装即
# 生效无运行钮时删多余文本、卸载同宽
# 居中；手动运行件运行 7/卸载 3 不变。
# 双端同构，死键五语退役。负对照：旧
# 形态（生效绿字+卸载右置）必红。
echo "[446] 插件详情动作栏无冗余文本+卸载居中（负对照：旧绿字右置即红）"
ord446=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
detail = read("MomentBridgePluginDetail.swift")
panel = read("../../web/plugin-host/panel.js")
langs = [read("../../web/lang/" + c + ".json")
         for c in ("zh-CN", "zh-TW", "en-US",
                   "ja-JP", "ko-KR")]

def judge(detail, panel, langs):
    bar = detail.split('case "actionBar":')[1] \
        .split("default:")[0] \
        if 'case "actionBar":' in detail else ""
    return {
      "ios_no_redundant_text":
          "plugin_auto_effective" not in detail
          and "T.success" not in bar,
      "ios_uninstall_centered_auto":
          "? .leading : .center" in bar
          and "* 0.7" in bar and "* 0.3" in bar
          and "needsManualRun" in bar,
      "web_no_redundant_text":
          "autoEffective" not in panel,
      "web_uninstall_centered_auto":
          "justify-content:center" in panel
          and "calc((100% - 16px) * 0.3)" in panel
          and "flex:7" in panel,
      "dead_key_retired_5lang":
          all("plugin_auto_effective" not in x
              for x in langs),
    }

checks = judge(detail, panel, langs)
# 负对照：旧形态合成串必红
old_detail = detail.replace(
    "? .leading : .center",
    "? .leading : .trailing").replace(
    'case "actionBar":',
    'case "actionBar": // plugin_auto_effective')
old_panel = panel.replace(
    "justify-content:center",
    "justify-content:flex-end").replace(
    "calc((100% - 16px) * 0.3)", "3")
neg = judge(old_detail, old_panel, langs)
checks["neg_old_form_red"] = not all(neg.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord446" != "OK" ]; then
  echo "  FAIL [446] $ord446"; fail=1
fi

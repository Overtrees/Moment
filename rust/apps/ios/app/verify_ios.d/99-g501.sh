# verify_ios 分段 99：组 [501]（314 真机红
# 两件锁）。插件安装过渡叠影：sheet 认
# isPresented 不认 item 身份（index→pending
# 原地换面不退场重呈）、ChromeView 页眉渐
# 隐遮罩单点、详情底栏渐隐底衬。小组件图
# 库不见：主包 CFBundleIdentifier 烘焙签名
# 身份 app.tiger4240.lychee1720，appex id
# 以其为前缀（系统注册要件），不靠签名时
# 手改对齐。负对照：任一回潮即红。
echo "[501] 安装过渡/小组件注册（负对照：item身份/无遮罩/包名错位回潮即红）"
ord501=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
set_ = code("MomentBridgePluginSettings.swift")
det = code("MomentBridgePluginDetail.swift")
chr_ = code("MomentSettings.swift")
tail = open("build-app2.d/10-tail.sh").read()
appex = open("MomentLiveOpsWidget-Info.plist").read()
checks = {
  "sheet_not_item": ".sheet(item: $ui.detail" not in set_
      and "get: { ui.detail != nil }" in set_,
  "chrome_mask": "LinearGradient" in chr_
      and "chromeTopPad + 64" in chr_,
  "bar_backdrop": ".barFadeBackdrop()" in det and "func barFadeBackdrop" in chr_,
  "main_id_baked": "<key>CFBundleIdentifier</key><string>app.tiger4240.lychee1720</string>" in tail,
  "appex_prefixed": "app.tiger4240.lychee1720.liveops" in appex,
  "widget_registered": all(k in code("MomentLiveOpsWidget.swift") for k in [
      "MomentRecentWidget()", "MomentPinnedWidget()",
      "MomentTodoWidget()", "MomentWeatherWidget()"])
      and "com.apple.widgetkit-extension" in appex,
  # 314 图库不见续（前缀对齐真机证伪后）：
  # appex Info.plist 认 Xcode 模板要件键全集
  # （图库枚举过滤面）、appex 链接认
  # -application-extension、注册判别决策
  # 行在位（一行分清签名剥离/改写/未注册）。
  "appex_plist_keys": all(k in appex for k in [
      "MinimumOSVersion",
      "CFBundleSupportedPlatforms",
      "UIDeviceFamily",
      "LSRequiresIPhoneOS"]),
  "appex_ext_link": "-application-extension" in tail,
  "register_probe": "widget register probe"
      in code("MomentLiveStyle.swift")
      and "getCurrentConfigurations"
      in code("MomentLiveStyle.swift"),
}
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "BAD:" + ",".join(bad))
PYEOF
)
if [ "$ord501" != "OK" ]; then
  echo "FAIL [501] $ord501"; fail=1
fi

# verify_ios 分段 99：组 [488]（312 文末
# 组字几何根治锁）。310 真机文末超长组
# 字光标行悬空：退化矩形双重 convert
# （tv 坐标底再 convert from:nil）致
# rect 虚高、target 顶格。行为模型：
# 文末矩形直用 tv 坐标、target 全域钳
# contentH（targetY≤contentH）、决策行
# 三值 targetY/contentH/gapKB 带 src。
# 不波及锚：seg 分支/点击留白令牌/手动
# 守卫形态不变。负对照：双转回潮/钳删/
# gapKB 删任一即红。
echo "[488] 文末组字直用tv坐标+target钳contentH（负对照：双转回潮/钳删即红）"
ord488=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().splitlines()
        if not ln.strip().startswith("//"))
fol = code("MomentEditorCaretFollow.swift")
weather = code("MomentWeather.swift")
cfg = code("MomentBridgePluginConfig.swift")
form = code("MomentBridgePluginConfigForm.swift")
tail = fol.split(
    "tv.textStorage.length - 1")[1] \
    .split("} else if")[0]
seg = fol.split("segWin.maxY - 26")[0] \
    .rsplit("} else if", 1)[-1]

def clamp(ty, th, content_h):
    cy = min(ty, content_h)
    ch = min(th, max(0, content_h - cy))
    return cy, ch

cases = {
  # 虚高 rect（旧双转形态量级）钳回内容界
  "inflated_clamped":
      clamp(26000, 52, 16297) == (16297, 0),
  "normal_untouched":
      clamp(16000, 52, 16297) == (16000, 52),
  "bottom_partial":
      clamp(16280, 52, 16297) == (16280, 17),
  "targetY_never_over_contentH":
      all(clamp(ty, 52, 16297)[0] <= 16297
          for ty in (0, 8000, 16297, 99999)),
}
checks = {
  **cases,
  # ①文末分支零 convert、直用 tv 坐标
  "tail_no_convert":
      "convert" not in tail
      and "tv.bounds.maxY" in tail
      and "textContainerInset" in tail,
  # ②target 钳 + 决策行三值带 src
  "target_clamp_present":
      "targetClamp" in fol
      and "min(target.minY," in fol
      and "sv.contentSize.height - cy" in fol,
  "decision_three_values":
      "targetY=" in fol
      and "contentH=" in fol
      and "gapKB=" in fol
      and "caretWin.maxY - ui.kbTopWinY" in fol
      and "src=editor-caret" in fol,
  # 不波及锚：seg 分支/留白令牌/手动守卫
  "seg_branch_untouched":
      "segFrame" in seg
      and "tv.convert(" in seg,
  "below_lines_token":
      "composing || !large ? 1 : 2" in fol,
  # 312 WeatherKit 优先于和风/彩云兜底+
  # 生效源实时显示（插件页配置）
  "weatherkit_first":
      weather.index("fetchWeatherKit(")
      < weather.index("fetchQWeather(")
      < weather.index("fetchCaiyun(")
      and "WeatherKit" in cfg
      and "provider=weatherkit" in cfg,
  "active_provider_display":
      "activeProvider" in weather
      and "activeProviderLabel" in form
      and "weather_provider_active" in form,
  # 天气详情双红：页眉渐隐遮罩骨架单源+
  # 开关令牌固有宽+WeatherKit 失败分责
  # 真值表（auth/network/other）+兜底缓存
  # 不挡官方重试+已有坐标不误报定位失败
  # 504 改判：页眉认线性渐隐设计（用户
  # 2027-01-01 17:14 裁定页面透出不要实
  # 心），详情原形 LinearGradient 在位
  "detail_chrome_scrim":
      "LinearGradient" in open(
          "MomentBridgePluginDetail.swift").read()
      and "allowsHitTesting(false)" in open(
          "MomentBridgePluginDetail.swift").read()
      and "chromeFadeScrim" not in open(
          "MomentBridgePluginDetail.swift").read(),
  "switch_token_fixed":
      open("MomentBridgePluginDetail.swift").read()
          .count("momentSwitch()") >= 2
      and open("MomentBridgePluginNet.swift").read()
          .count("momentSwitch()") == 2
      and "fixedSize(horizontal: true" in open(
          "MomentBridgePluginDetail.swift").read(),
  "weatherkit_fail_truth":
      "weatherKitFailKind" in weather
      and "weatherdaemon" in weather
      and "NSURLErrorDomain" in weather
      and "weatherkit_unavailable_" in weather
      and "kind=" in cfg
      and "domain=" in cfg,
  "fallback_cache_retries_official":
      'provider == "weatherkit"' in weather
      and "lastOfficialRetry" in weather,
  "locate_notice_not_misreport":
      "hasCoords" in form
      and "overwrite || !hasCoords" in form,
  # 312 首行跳位：顶 margin 退声明账+
  # 带顶内账预言（布局零推挤）
  "top_margin_no_layout_push":
      "var revealMarginTop: CGFloat { 0 }" in fol
      and "revealBandTopInset" in fol
      and "base + revealBandTopInset" in fol,
  "manual_guard_untouched":
      "kbVisibleAtUserScrollByKey" in fol
      and "reason=userScrolled" in fol,
}
mutants = [
  "convert" not in (tail + "tv.convert(x, from: nil)"),
  "targetClamp" in fol.replace("targetClamp", ""),
  "gapKB=" in fol.replace("gapKB=", ""),
  clamp(26000, 52, 16297)[0] > 16297,
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord488" ] && ok "CC488 文末组字几何+target钳在位" \
  || bad "CC488 缺项：$ord488"

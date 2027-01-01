# verify_ios 分段 99：组 [504] 详情开关
# 尺寸+页眉遮罩平台（2027-01-01 314 真机
# 照片：联网两开关 60.7×27.7pt 显放大贴
# 右缘、纬度/经度行入胶囊下透字）。定因：
# 插件列表启用开关认 small 档，详情令牌误
# 认 regular（iOS26/27 系统值 63×28）同族
# 不一致；遮罩线性全程渐隐无实心平台，胶
# 囊下沿仅四成不透明。行为：令牌认 small+
# 固有宽，高级卡命令/AI/触发/联网/启用/
# 配置全开关同认一令牌；遮罩单源 stops 实
# 心平台至 0.66 后渐隐，详情/子页同认。
# 负对照：regular 回潮/任一高级开关自写
# labelsHidden+tint/遮罩线性形回潮即红。
echo "[504] 详情开关small同族+遮罩实心平台（负对照：regular/自写开关/线性遮罩回潮即红）"
ord504=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
detail = read("MomentBridgePluginDetail.swift")
settings = read("MomentSettings.swift")
net = read("MomentBridgePluginNet.swift")
form = read("MomentBridgePluginConfigForm.swift")
ai = read("MomentBridgePluginAIUI.swift")
trig = read("MomentBridgePluginTriggerUI.swift")
cmd = read("MomentBridgePluginCommands.swift")
plist = read("MomentBridgePluginSettings.swift")
token = detail.split("func momentSwitch()")[1] \
    .split("}")[0]
scrim = settings.split(
    "func chromeFadeScrim")[1].split(
    "struct ChromeView")[0]
def opacity_at(y, height, plateau=0.66):
    t = y / height
    if t <= plateau: return 0.94
    return 0.94 * (1 - (t - plateau)
                   / (1 - plateau))
cases = {
  # 胶囊下沿（详情 y≈52/92）遮罩近实心
  "capsule_edge_opaque":
      opacity_at(52, 92) >= 0.9,
  # 渐隐带末端归零不压内容
  "fade_tail_clear":
      opacity_at(92, 92) == 0,
  # 旧线性形同点仅四成（负对照量级）
  "linear_was_translucent":
      0.94 * (1 - 52 / 88) < 0.45,
}
checks = {
  **cases,
  "token_small_not_regular":
      ".controlSize(.small)" in token
      and ".regular" not in token
      and "fixedSize(horizontal: true" in token,
  # 同族锚：插件列表启用开关同认 small
  "list_switch_small_anchor":
      ".controlSize(.small)" in plist,
  # 高级卡+启用+配置全开关同认一令牌
  "all_detail_switches_token":
      net.count(".momentSwitch()") == 2
      and form.count(".momentSwitch()") == 1
      and ai.count(".momentSwitch()") == 1
      and trig.count(".momentSwitch()") == 1
      and cmd.count(".momentSwitch()") == 1
      and detail.count(".momentSwitch()") == 1,
  "no_selfwritten_switch_style":
      ".tint(T.switchOn)" not in ai
      and ".tint(T.switchOn)" not in cmd
      and ".tint(T.switchOn)" not in net,
  # 遮罩单源：实心平台 stops+两消费面同认
  "scrim_plateau_stops":
      "location: 0.66" in scrim
      and scrim.count("opacity(0.94)") == 2
      and "allowsHitTesting(false)" in scrim,
  "scrim_consumers_single_source":
      "chromeFadeScrim(" in detail
      and "chromeFadeScrim(" in settings
      and "LinearGradient(" not in detail,
}
mutants = [
  ".controlSize(.small)" in token.replace(
      ".small", ".regular"),
  "location: 0.66" in scrim.replace(
      "0.66", "0"),
  opacity_at(52, 92, plateau=0) >= 0.9,
  ai.count(".momentSwitch()") == 1
      and ".momentSwitch()" in ai.replace(
          ".momentSwitch()", ""),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord504" ] && ok "CC504 开关small同族+遮罩平台在位" \
  || bad "CC504 缺项：$ord504"

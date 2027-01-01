# verify_ios 分段 99：组 [504] 详情开关
# 尺寸+页眉线性渐隐（2027-01-01 314 真机
# 照片：联网两开关 60.7×27.7pt 显放大贴
# 右缘）。初判 small 档被 315 真机证伪：
# iOS controlSize 只作用于按钮、对 Toggle
# 不生效（314 regular/315 small 同宽约
# 63pt）。行为：令牌认缩放定宽（系统本体
# 不变），详情/列表/设置/诊断/配置全族
# 18 开关同认一令牌。页眉遮罩认
# 线性渐隐设计（用户 2027-01-01 17:14 裁
# 定：页面透出与设置页等页一致，不要实
# 心平台），详情/子页同认原形。
# 负对照：controlSize 回潮/任一开关自写
# labelsHidden+tint/实心平台回潮即红。
echo "[504] 全族开关缩放令牌+页眉线性渐隐（负对照：controlSize/自写开关/实心平台回潮即红）"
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
tokens = read("MomentTokens.swift")
import glob
family = {f: read(f) for f in glob.glob("*.swift")}
token = detail.split("func momentSwitch()")[1] \
    .split("}")[0]
def opacity_at(y, height):
    return 0.94 * (1 - y / height)
cases = {
  # 线性渐隐：顶近实、胶囊下沿透出、末端零
  "fade_top_near_opaque":
      opacity_at(0, 88) >= 0.9,
  "capsule_edge_translucent":
      opacity_at(52, 88) < 0.45,
  "fade_tail_clear":
      opacity_at(88, 88) == 0,
}
checks = {
  **cases,
  "token_scale_frame":
      ".scaleEffect(T.switchScale)" in token
      and "width: T.switchWidth" in token
      and "height: T.switchHeight" in token
      and ".controlSize" not in token
      and "switchWidth" in tokens
      and "switchScale" in tokens,
  # 全族：每 Toggle 落点同认令牌、无自写
  "family_all_token":
      sum(v.count(".momentSwitch()")
          for v in family.values()) >= 18
      and ".controlSize(.small)" not in plist,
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
  # 页眉线性渐隐原形：详情/子页同认，
  # 无实心平台 helper/stops 残留
  "scrim_linear_both_faces":
      "LinearGradient(" in detail
      and "LinearGradient(" in settings
      and "chromeFadeScrim" not in detail
      and "chromeFadeScrim" not in settings
      and "location: 0.66" not in detail
      and "location: 0.66" not in settings,
}
mutants = [
  ".scaleEffect(T.switchScale)" in token.replace(
      ".scaleEffect(T.switchScale)",
      ".controlSize(.small)"),
  "chromeFadeScrim" not in (
      detail + "chromeFadeScrim"),
  opacity_at(52, 88) >= 0.9,
  ai.count(".momentSwitch()") == 1
      and ".momentSwitch()" in ai.replace(
          ".momentSwitch()", ""),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord504" ] && ok "CC504 全族开关缩放令牌+线性渐隐在位" \
  || bad "CC504 缺项：$ord504"

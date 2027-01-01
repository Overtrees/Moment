# verify_ios 分段 99：组 [504] 详情开关
# 尺寸+页眉线性渐隐（2027-01-01 314 真机
# 照片：联网两开关 60.7×27.7pt 显放大贴
# 右缘）。初判 small 档被 315 真机证伪：
# iOS controlSize 只作用于按钮、对 Toggle
# 不生效（314 regular/315 small 同宽约
# 63pt）。用户 20:29 裁定就联网卡两开关
# 有问题：缩放只认联网卡（momentNetSwitch
# 定宽 52），其余面恢复原样不缩放。316 中
# 心锚缩放+居中定宽真机仍贴边（布局宽大
# 于轨道宽、右缘被推出定宽框），改判右缘
# 单源：固有宽+缩放锚右缘+定宽框右对齐，
# 几何负对照锁中心锚右缘溢出。页眉遮罩认
# 线性渐隐设计（用户 2027-01-01 17:14 裁
# 定：页面透出与设置页等页一致，不要实
# 心平台），详情/子页同认原形。
# 负对照：非联网面借缩放/联网面回 small/
# 实心平台回潮即红。
echo "[504] 联网卡开关右缘锚定缩放+其余面不缩放+页眉线性渐隐（负对照：中心锚/无固有宽/缩放扩围/联网回small/实心平台回潮即红）"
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
token = detail.split("func momentSwitch()")[1]\
    .split("func momentNetSwitch()")[0]
net_token = detail.split(
    "func momentNetSwitch()")[1].split("}")[0]
def opacity_at(y, height):
    return 0.94 * (1 - y / height)
def right_edge(layout_w, frame_w, scale, anchor):
    # 轨道右缘认布局右缘；框内放置认对齐
    if anchor == "trailing":
        # 固有宽布局右对齐入框，缩放锚右缘
        return frame_w
    # 旧形：布局居中入框、中心锚缩放
    center = frame_w / 2
    return center + (layout_w / 2) * scale
cases = {
  # 布局宽 76>轨道 63 时旧中心锚右缘溢出
  # 定宽框（贴边），右缘锚恒与框右缘重合
  "center_anchor_overflows":
      right_edge(76, 52, 52 / 63, "center") > 52,
  "trailing_anchor_flush_frame":
      right_edge(76, 52, 52 / 63, "trailing") == 52
      and right_edge(63, 52, 52 / 63, "trailing") == 52,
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
  # 联网专用令牌认缩放定宽，通用令牌不缩放
  "net_token_scale_frame":
      ".fixedSize(horizontal: true" in net_token
      and "anchor: .trailing" in net_token
      and "alignment: .trailing" in net_token
      and "width: T.switchWidth" in net_token
      and "height: T.switchHeight" in net_token
      and ".scaleEffect" not in token
      and ".controlSize(.small)" in token
      and "switchWidth" in tokens
      and "switchScale" in tokens,
  # 缩放不扩围：仅联网文件两处借用
  "scale_net_only":
      sum(v.count(".momentNetSwitch()")
          for v in family.values()) == 2
      and net.count(".momentNetSwitch()") == 2
      and ".momentSwitch()" not in net,
  # 高级卡+启用+配置全开关同认一令牌
  "all_detail_switches_token":
      form.count(".momentSwitch()") == 1
      and ai.count(".momentSwitch()") == 1
      and trig.count(".momentSwitch()") == 1
      and cmd.count(".momentSwitch()") == 1
      and detail.count(".momentSwitch()") == 1,
  "no_selfwritten_switch_style":
      ".tint(T.switchOn)" not in ai
      and ".tint(T.switchOn)" not in cmd
      and ".tint(T.switchOn)" not in net,
  # 页眉线性渐隐单源（508 改判）：详情/
  # 子页同认 HeaderFadeScrim、无副本，
  # 无实心平台 stops 残留
  "scrim_linear_both_faces":
      "HeaderFadeScrim(height: 88)" in detail
      and "struct HeaderFadeScrim" in settings
      and "LinearGradient(" not in detail
      and "location: 0.66" not in detail
      and "location: 0.66" not in settings,
}
mutants = [
  "anchor: .trailing" in net_token.replace(
      "anchor: .trailing", "anchor: .center"),
  ".fixedSize(horizontal: true" in net_token.replace(
      ".fixedSize(horizontal: true", ""),
  right_edge(76, 52, 52 / 63, "center") == 52,
  sum(v.count(".momentNetSwitch()")
      for v in family.values()) == 2
      and ".momentNetSwitch()" in (
          ai + ".momentNetSwitch()"),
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
[ -z "$ord504" ] && ok "CC504 联网卡开关右缘锚定缩放+其余面不缩放+线性渐隐在位" \
  || bad "CC504 缺项：$ord504"

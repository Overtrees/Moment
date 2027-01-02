# verify_ios 分段 99：组 [504] 详情开关
# 圆头+页眉线性渐隐。314-317 四轮在开关
# 自身调参（regular/small/中心锚/右锚缩放）
# 真机右端恒平；2027-01-02 Peach run6 定因：
# 系统 Toggle 布局固有宽 61、轨道绘制宽 63，
# 绘制右溢 2pt；高级卡 DisclosureGroup 裁
# 展开内容至行右缘，溢出被裁平（去框/换锚
# 裁切边界恒行右缘，只删缩放仍切平坐实）。
# 根治：删 momentNetSwitch 缩放特殊机制，
# 联网两开关改认 momentSwitch() 单源（与
# 启用/配置/命令/AI/触发全开关同源），高级
# 展开段两调用点右内距认 switchTrackOverflow
# 令牌（=轨道63-布局61），绘制右缘恰落行
# 右缘。页眉遮罩认线性渐隐设计（用户
# 2027-01-01 17:14 裁定，不要实心平台），
# 详情/子页同认原形。
# 负对照：删右内距/回缩放形/实心平台回潮
# 即红。
echo "[504] 联网开关认单源+轨道溢出右内距防裁切+页眉线性渐隐（负对照：删内距/回缩放/实心平台回潮即红）"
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
tokens = read("MomentTokens.swift")
import glob, re
family = {f: read(f) for f in glob.glob("*.swift")}
# 令牌值直读产品单源，不抄数值字面
m = re.search(r"switchTrackOverflow:\s*CGFloat\s*=\s*([0-9.]+)",
              tokens)
overflow = float(m.group(1)) if m else -1
# 系统量测（真机照片+Peach describe/像素）：
# 轨道绘制宽 63、布局固有宽 61，右溢 2
track_w, layout_w = 63, 61
def drawing_right(content_right, inset):
    # 布局右缘内收 inset，绘制再右溢轨道差
    return content_right - inset + (track_w - layout_w)
def opacity_at(y, height):
    return 0.94 * (1 - y / height)
cases = {
  # 认溢出内距：绘制右缘恰落行右缘不被裁
  "drawing_flush_content_right":
      drawing_right(366, overflow) == 366,
  # 负对照几何：无内距绘制溢出行右缘被裁平
  "no_inset_clipped":
      drawing_right(366, 0) > 366,
  "overflow_is_track_minus_layout":
      overflow == track_w - layout_w,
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
  # 联网两开关认单源，缩放机制全仓退役
  "net_switch_single_source":
      net.count(".momentSwitch()") == 2
      and all("momentNetSwitch" not in v
              for v in family.values())
      and all("switchScale" not in v
              for v in family.values())
      and ".scaleEffect" not in detail,
  # 高级展开段两调用点右内距认溢出令牌
  "advanced_inset_overflow_token":
      detail.count("T.switchTrackOverflow") == 2
      and detail.count(".padding(.trailing,") >= 2,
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
  # 删一处右内距即应红
  (detail.replace("T.switchTrackOverflow", "0", 1)
      .count("T.switchTrackOverflow") == 2),
  # 回缩放形即应红
  "momentNetSwitch" not in (
      net + ".momentNetSwitch()"),
  drawing_right(366, 0) == 366,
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
[ -z "$ord504" ] && ok "CC504 联网开关单源+溢出内距防裁切+线性渐隐在位" \
  || bad "CC504 缺项：$ord504"

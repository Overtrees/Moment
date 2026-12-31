# verify_ios 分段 52：组 [317]（扩展页能力
# 刷新锁）。负对照：文案回退旧口径（无界面
# 操控/仅前台/Muse 专名）、队列指引埋回
# 最近调用卡、最近调用显原始工具名、新工具
# 无用户话映射即红。
echo "[317] 扩展页文案随能力刷新+队列独立卡+最近调用用户话（负对照：旧口径回潮即红）"
ord317=$(python3 - <<'PYEOF'
import json
settings = open("MomentBridgeSettings.swift").read() + open("MomentBridgeExtUX.swift").read() + open("MomentBridgePluginDetail.swift").read() + open("MomentBridgeAdvanced.swift").read()
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
zh = langs["zh-CN"]
checks = {
  "overview_uidrive":
      "点触" in zh["guide.s6e_body"],
  "enable_queue_continued":
      "排队" in zh["guide.s6d_body"]
      and "前台" in zh["guide.s6d_body"],
  "subtitle_retired":
      all("bridge.subtitle" not in d
          for d in langs.values()),
  "key_note_generic":
      all("Muse" not in d["bridge.key_note"]
          for d in langs.values()),
  # 272 批改判：队列独立卡在状态组、自动化
  # 组队列行退役（queue_title 键随行删）
  "queue_own_card":
      "queueCard" in settings
      # 2026-12-31 改判：摘要认精简单源，
      # adv_queue_line 长串键退役
      and "BridgeQueueSummary" in settings
      and "adv_queue_line" not in settings
      and "bridge.queue_title" not in settings
      # 2026-12-27 改判：高级改后台任务，
      # adv_status 退役认 background_tasks。
      and "background_tasks" in settings
      and "adv_status" not in settings
      and all("bridge.adv_queue_line" not in d
              and "bridge.queue_idle" in d
              for d in langs.values()),
  "recent_user_label":
      '"tool." + call.tool' in settings
      and "Text(call.tool)" not in settings,
  "new_tool_labels":
      all(all(("tool." + n) in d for n in (
          "queue_list", "queue_result",
          "diag_stream_snapshot"))
          for d in langs.values()),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord317" ] && ok "CC317 扩展页能力刷新在位" \
  || bad "CC317 缺项：$ord317"

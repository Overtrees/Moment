# verify_ios 分段 99：组 [469]（后台任务
# 队列按调用状态序显示锁）。负对照：任一
# 摘要/明细漏 expired/dead、条目回插入逆序、
# 状态序偏离 pending→done→failed→expired
# →dead 即红。
echo "[469] 队列状态序单源+五状态不漏账（负对照：漏账/逆序回潮即红）"
ord469=$(python3 - <<'PYEOF'
import json, re
order = ["pending", "done", "failed",
         "expired", "dead"]
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
def placeholders(s):
    return re.findall(r"\{(\w+)\}", s)
panel = open("../../web/plugin-host/panel.js").read()
relay = open("../../web/plugin-host/relay-client.js").read()
bridge = open("MomentBridge.swift").read()
settings = open("MomentBridgeSettings.swift").read()
advanced = open("MomentBridgeAdvanced.swift").read()
extux = open("MomentBridgeExtUX.swift").read()
checks = {
  # 2026-12-31 改判：摘要精简只显非零待办
  # 态，长串键退役；五状态全账认明细行序
  # （extux row 序）+ 新摘要键五语齐
  "summary_order": all(
      "bridge.queue_status" not in d
      and "bridge.adv_queue_line" not in d
      and placeholders(d["bridge.queue_summary"])
          == ["parts"]
      and all("bridge.queue_part_" + k in d
              for k in ("pending", "failed",
                        "expired", "dead"))
      and "bridge.queue_dead" in d
      for d in langs.values())
      and [extux.index('row("bridge.queue_'
             + k + '"') for k in order]
          == sorted(extux.index(
              'row("bridge.queue_' + k + '"')
              for k in order),
  "ios_dead_parsed": 'n("dead")' in bridge
      and "dead: Int" in bridge,
  "ios_totals_include_dead":
      "q.expired + q.dead" in settings
      and "q.expired + q.dead" in extux
      and "dead: q.dead" in advanced,
  "ios_detail_dead_row":
      'row("bridge.queue_dead", q.dead' in extux,
  "web_dead_counted": "dead: 0" in panel
      and "dead: obj.dead | 0" in relay
      and panel.count("+ counts.dead") >= 2,
  "web_entries_status_sorted":
      "statusRank" in panel
      and "sortedLocal.map" in panel
      and "local.slice().reverse()" not in panel,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord469" ] && ok "CC469 队列状态序在位" \
  || bad "CC469 缺项：$ord469"

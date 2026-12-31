# verify_ios 分段 99：组 [475]（队列摘要
# 精简+后台行动态单选锁，2026-12-31 用户
# 图示太杂+质问恒显队列）。负对照：摘要回
# 五状态长串/零值占行/已完成进摘要、动态
# 回帧时刻竞时、双端口径分叉即红。行为
# 模拟：摘要函数四格真值表（待执行优先/
# 失败单显/空闲/为空）以同构逻辑复算。
echo "[475] 队列摘要精简+动态单选双端同口径（负对照：长串/竞时回潮即红）"
ord475=$(python3 - <<'PYEOF'
import json
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
panel = open("../../web/plugin-host/panel.js").read()
settings = open("MomentBridgeSettings.swift").read()
advanced = open("MomentBridgeAdvanced.swift").read()
extux = open("MomentBridgeExtUX.swift").read()

def summary(c, d):
    parts = [d["bridge.queue_part_" + k]
             .replace("{n}", str(c[k]))
             for k in ("pending", "failed",
                       "expired", "dead")
             if c[k] > 0]
    if parts:
        return d["bridge.queue_summary"].replace(
            "{parts}", " · ".join(parts))
    return d["bridge.queue_idle" if c["done"] > 0
             else "bridge.queue_empty"]

zh = langs["zh-CN"]
base = dict(pending=0, done=0, failed=0,
            expired=0, dead=0)
cases = {
  # 图示格：0待执行/79完成/4失败/0/0
  "screenshot": summary(
      {**base, "done": 79, "failed": 4}, zh)
      == "队列 4 失败",
  "pending_first": summary(
      {**base, "pending": 3, "done": 9}, zh)
      == "队列 3 待执行",
  "idle": summary({**base, "done": 5}, zh)
      == "队列空闲",
  "empty": summary(base, zh) == "队列为空",
  "no_done_no_zero": all(
      "已完成" not in summary(
          {**base, "pending": 1, "done": 7}, d)
      and " 0 " not in summary(
          {**base, "failed": 2, "done": 7}, d)
      for d in langs.values()),
}
checks = {
  **cases,
  "ios_single_source":
      extux.count("enum BridgeQueueSummary") == 1
      and "BridgeQueueSummary.text(" in settings
      and "BridgeQueueSummary.text(" in advanced
      and "adv_queue_line" not in settings + advanced
      and '"bridge.queue_status"' not in settings,
  "web_single_source":
      panel.count("function queueSummaryText") == 1
      and panel.count("queueSummaryText(counts)")
          == panel.count("function queueSummaryText") + 2
      and "advSummaryQueue" not in panel,
  "dynamic_pending_rule":
      "if pending > 0 { return queue }" in settings
      and "firstCallSummary?.text ?? queue" in settings
      and "counts.pending > 0" in panel
      and "queue.ts >= call.ts" not in panel
      and "q.atMs >= c.atMs" not in settings,
  "detail_full_ledger":
      all('row("bridge.queue_' + k + '"' in extux
          for k in ("pending", "done", "failed",
                    "expired", "dead"))
      and all('countRow("bridge.queue_' + k + '"'
              in panel
              for k in ("pending", "done", "failed",
                        "expired", "dead")),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord475" ] && ok "CC475 队列摘要精简+动态单选在位" \
  || bad "CC475 缺项：$ord475"

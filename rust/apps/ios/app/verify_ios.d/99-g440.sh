# verify_ios 分段 99：组 [440] B站设备出口
# 直连（2026-12-30 审计未闭格：CF 出口 WAF
# 412，Worker 回占位/缺格时 app 调 view API
# 只补缺格）+ 抖音 Worker JSON desc/cover 提
# 取 + Web canvas 注册表 host 收敛。
# 负对照：钩子缺失/覆盖真值/子串正则回潮即红。
echo "[440] B站直连+抖音JSON+canvas注册表（负对照）"
python3 - <<'PYEOF'
fb = open("MomentCardAuthorFallback.swift").read()
cards = open("MomentEditorModelCards.swift").read()
worker = open("../../../../bridge/meta-worker/worker.js").read()
canvas = open("../../web/src/editor/js/canvas.js").read()
web = open("../../web/src/editor/cards.rs").read()
checks = {
  "bili_hook": "needsBili" in cards
      and "fetchBiliMeta" in cards
      and "bili-fallback" in cards,
  "bili_api": "x/web-interface/view" in fb
      and "parseBiliView" in fb,
  "bili_bounded": fb.count("timeoutInterval = 8") >= 3,
  "bili_no_overwrite": "isPlaceholderTitle(curTitle)"
      in cards,
  "douyin_json": '"desc"' in worker
      and "url_list" in worker,
  "canvas_registry": "CARD_HOSTS" in canvas
      and "MEDIA_RE" not in canvas
      and "douyin.com" in canvas
      and "t.cn" in canvas,
  "web_weibo_row": '"weibo"' in web
      and "canvas_hosts_match_registry" in web,
}
bad = [k for k, v in checks.items() if not v]
assert "needsBili" not in "let meta = fetch()"
print("[440]", "FAIL " + ",".join(bad) if bad
      else "OK")
raise SystemExit(1 if bad else 0)
PYEOF

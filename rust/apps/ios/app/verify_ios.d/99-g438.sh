# verify_ios 分段 99：组 [438] 小红书作者
# 设备出口补抓（2026-12-30 根治：Worker 出口
# 登录墙拿不到昵称，app 直抓笔记页补副题）。
# 负对照：补抓钩子缺失/认评论者 nickname/
# 副题回落平台名即红。
echo "[438] 作者补抓（负对照：钩子缺失即红）"
python3 - <<'PYEOF'
fb = open("MomentCardAuthorFallback.swift").read()
cards = open("MomentEditorModelCards.swift").read()
view = open("MomentCardBlockView.swift").read()
layout = open("MomentCardLayout.swift").read()
core = open("MomentCardStyleCore.swift").read()
web = open("../../web/src/blocks.rs").read()
checks = {
  "hook": "CardAuthorFallback.needsAuthor" in cards
      and "fetchXHSAuthor" in cards,
  "note_path": 'inner["noteData"]' in fb
      and '"nickName"' in fb,
  "no_commenter": "commentData" not in fb,
  "bounded": "timeoutInterval = 8" in fb,
  "no_platform_fallback": "小红书" not in fb.split(
      "xhsHosts")[1].split("]")[0].replace(
      "xiaohongshu.com", ""),
  # 副题空行塌陷：双端条件渲染不留空行、
  # 卡高自适应（存量卡同治，显示面判空）。
  # 改判血统（2026-12-31 v2 几何单点）：
  # iOS 判空随文区迁共用组件+几何
  # subtitleVisible，正文只供副题文本。
  "ios_collapse": "CardTextBlockView(" in view
      and "subtitleVisible" in layout
      and "func subtitleVisible" in core,
  "web_collapse": web.count(
      "if !subtitle.is_empty()") >= 2,
}
bad = [k for k, v in checks.items() if not v]
# 旧形态合成串自检：无钩子必红
assert "needsAuthor" not in "let meta = fetch()"
print("[438]", "FAIL " + ",".join(bad) if bad
      else "OK")
raise SystemExit(1 if bad else 0)
PYEOF

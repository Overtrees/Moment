# verify_ios 分段 53：组 [319]（指南扩展节随
# 能力刷新+视觉升级锁）。负对照：扩展节缺
# 四层/插件/队列/界面操控、旧「默认只读」
# 口径回潮、徽章/编号/重点句退役即红。
echo "[319] 指南扩展节四层/二十八件/队列/操控/子页+徽章编号高亮（负对照：旧只读口径回潮即红）"
ord319=$(python3 - <<'PYEOF'
import json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
g = strip("MomentUserGuide.swift")
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
keys = ["guide.s6_body"] + [
    "guide.s6%s_%s" % (s, k)
    for s in "bcde" for k in ("title", "body")]
stale = ("默认只读", "預設只讀",
         "read-only by default",
         "既定は読み取り専用", "기본 읽기 전용")
zh = langs["zh-CN"]
checks = {
  "rows_wired": all(
      ('"guide.s6%s_title"' % s) in g
      and ('"guide.s6%s_body"' % s) in g
      for s in "bcde"),
  "five_lang_keys": all(
      k in d and d[k].strip()
      for d in langs.values() for k in keys),
  "no_stale_readonly": all(
      not any(w in d.get(k, "") for w in stale)
      for d in langs.values() for k in keys),
  "capabilities_zh": all(w in "".join(
      zh[k] for k in keys) for w in (
      "四层", "二十八件", "离线队列", "快捷指令",
      "界面操控", "诊断联动", "持续", "子页",
      "端到端加密")),
  "visual_badge_index_highlight":
      "RoundedRectangle(cornerRadius: 10)" in g
      and "T.accent.opacity(0.10)" in g
      and 'String(format: "%02d", index)' in g
      and "highlightedBody" in g
      and g.count("index: idx + 1") >= 2,
  "subpage_directory":
      "selectedGroup" in g
      and "directoryRow" in g
      and "groupRows" in g
      and all(("guide.g%d_sub" % i) in g
              and all(("guide.g%d_sub" % i) in d
                      for d in langs.values())
              for i in (1, 2, 3)),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord319" ] && ok "CC319 指南扩展节刷新在位" \
  || bad "CC319 缺项：$ord319"

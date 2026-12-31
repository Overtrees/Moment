# verify_ios 分段 99：组 [449] 组字光标
# 末位双入口（2026-12-31 横屏双栏真机
# lag=1/2 逐拍、marked-call 零行：系统
# 走 setAttributedMarkedText、校正只挂
# setMarkedText 永不触发，竖屏同机制）。
# 四面 attributed 入口同校正+选区增长拍
# lag 校正（未增长/区间选区不抢）。负
# 对照：删 attributed 入口/增长判据必红。
echo "[449] 组字末位双入口+增长拍校正（负对照：单入口/无增长判据即红）"
ord449=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
tv = read("MomentEditorTextView.swift")
comp = read("MomentEditorCompose.swift")
title = read("TitleTextField.swift")
coord = read("MomentEditorTextCoordinator.swift")
run = read("MomentEditorRunCoordinator.swift")

def judge(tv, comp, title, coord):
    return {
      "attr_entry_all_surfaces":
          tv.count("override func setAttributedMarkedText") == 1
          and comp.count("override func setAttributedMarkedText") == 2
          and title.count("override func setAttributedMarkedText") == 1,
      "attr_entry_fix": "via=attr" in tv
          and tv.count("fixMarkedCaretEnd(") >= 2,
      "growth_predicate": "static func growthLagTarget" in comp
          and "markedLen > prevMarkedLen" in comp
          and "selLen == 0" in comp.split(
              "growthLagTarget")[1].split("}")[0],
      "growth_consumer": "growthLagTarget(" in tv
          and "via=sel-growth" in tv
          and "prevGeoMarkedLen" in tv,
      "both_faces_selection": "noteComposeGeo()" in coord
          and "noteComposeGeo()" in run,
    }

checks = judge(tv, comp, title, coord)
# 负对照一：旧单入口形态（删 attributed）。
old_tv = tv.replace(
    "override func setAttributedMarkedText",
    "func setAttributedMarkedTextUnused")
neg1 = judge(old_tv, comp, title, coord)
checks["neg_single_entry_red"] = not all(neg1.values())
# 负对照二：增长判据退化为恒校正（删增长门）。
old_comp = comp.replace(
    "markedLen > prevMarkedLen", "markedLen > 0")
neg2 = judge(tv, old_comp, title, coord)
checks["neg_no_growth_gate_red"] = not all(neg2.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord449" != "OK" ]; then
  echo "  FAIL [449] $ord449"; fail=1
else
  echo "  ok [449] 双入口+增长拍校正+双负对照"
fi

# verify_ios 分段 99：组 [449] 组字光标
# 末位双入口（2026-12-31 横屏双栏真机
# lag=1/2 逐拍、marked-call 零行：系统
# 走 setAttributedMarkedText、校正只挂
# setMarkedText 永不触发，竖屏同机制）。
# 四面 attributed 入口同校正+选区增长拍
# lag 校正（未增长/区间选区不抢）。负
# 对照：删 attributed 入口/增长判据必红。
echo "[449] 组字双入口钳制净化+零回写（负对照：单入口/写者回潮即红；改判血统 2026-12-31 整替）"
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
    # 改判血统（2026-12-31 整替）：双入口校正/
    # 增长拍校正整删，改守正文双入口钳制净化+
    # 标题/字段零写者+双面诊断拍。
    return {
      "attr_entry_editor":
          tv.count("override func setAttributedMarkedText") == 1
          and tv.count("override func setMarkedText") == 1
          and "via=attr" in tv,
      "clamp_both_entries":
          tv.count("stripMarkedClampStyle(") >= 4,
      "zero_writers":
          "fixMarkedCaretEnd" not in tv + comp + title
          and "growthLagTarget" not in tv + comp,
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
# 负对照二：校正写者回潮。
neg2 = judge(tv + "\nfunc fixMarkedCaretEnd() {}",
             comp, title, coord)
checks["neg_writer_back_red"] = not all(neg2.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord449" != "OK" ]; then
  echo "  FAIL [449] $ord449"; fail=1
else
  echo "  ok [449] 双入口净化+零回写+双负对照"
fi

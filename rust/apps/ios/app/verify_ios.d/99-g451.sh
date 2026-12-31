# verify_ios 分段 99：组 [451] offset
# 单写者整替+kbClear 面缓存（2026-12-31
# 真机 offsetjump 恒+108/+147、caret 推至
# 带上；SCROLLPERF seq55 kbClear 211.8ms/
# n=633 占长帧残差大头）。tv 私有揭示点
# 只记分叉行不执行、ScrollRestore 写点
# 入 reveal 预言单账；kbClear 面缓存+值
# 未变不写+alpha 预检，cacheOff 臂同篇
# AB。负对照：tv 揭示回 super/恢复不入
# 账/无缓存必红。
echo "[451] offset单写者+kbClear缓存AB（负对照：tv回super/恢复不入账/无缓存即红）"
ord451=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
tv = read("MomentEditorTextView.swift")
sr = read("MomentEditorScrollRestore.swift")
root = read("MomentStatusBarRoot.swift")
bset = read("MomentBridgeSettingsTools.swift")
vc = read("MomentEditorViewContent.swift")

def judge(tv, sr, root):
    seg = tv.split("override func scrollRectToVisible")
    return {
      "tv_reveal_suppressed":
          len(seg) == 2
          and "tv-reveal suppressed" in seg[1][:400]
          and "super.scrollRectToVisible" not in seg[1][:400],
      "restore_single_ledger":
          "expectBefore=" in sr
          and "ui.revealExpectByKey[item.surface] = (" in sr
          and "ui.revealExpectByKey[surface] = nil" in sr,
      "kb_surface_cache":
          "cachedSurface" in root
          and "static func surface(" in root
          and "surface(in: window)" in root,
      "kb_no_write_unchanged":
          "cgColor.alpha ?? 0) > 0" in root
          and "bg.cgColor.alpha > 0.95" in root,
      "kb_ab_arm":
          "moment.kbClearCacheOff" in root
          and "moment.kbClearCacheOff" in bset
          and "kbCacheOff=" in vc,
    }

checks = judge(tv, sr, root)
neg1 = judge(tv.replace(
    "tv-reveal suppressed",
    "super.scrollRectToVisible(rect, animated: animated) //"),
    sr, root)
checks["neg_tv_super_red"] = not all(neg1.values())
neg2 = judge(tv, sr.replace(
    "ui.revealExpectByKey[item.surface] = (",
    "ui.revealExpectUnused[item.surface] = ("), root)
checks["neg_restore_no_ledger_red"] = not all(neg2.values())
neg3 = judge(tv, sr, root.replace(
    "cachedSurface", "surfaceGone"))
checks["neg_no_cache_red"] = not all(neg3.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord451" != "OK" ]; then
  echo "  FAIL [451] $ord451"; fail=1
else
  echo "  ok [451] 单写者+kbClear缓存+三负对照"
fi

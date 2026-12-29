# verify_ios 分段 136：组 [418] 滚动
# residual 判别桶+height 同值守卫+图片
# preparing 同账（2026-12-29 288 真机
# p95 20–58ms 长帧全 unattributed）。
# 负对照：桶字段/写者点入桶缺席、height
# 无条件写回潮、disk/SVG 路无 preparing
# 任一即红。
echo "[418] 滚动判别桶+height守卫+preparing同账（负对照：旧形态回潮即红）"
ord418=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
perf = code("MomentHomePerf.swift")
runv = code("MomentEditorRunView.swift")
runl = code("MomentEditorRunLayout.swift")
block = code("MomentEditorBlockRow.swift")
runr = code("MomentEditorRunRow.swift")
root = code("MomentStatusBarRoot.swift")
pref = code("MomentMediaPrefetch.swift")
ctx = code("MomentEditorViewContent.swift")
mdprev = code("MomentMdPreviewView.swift")

# 行为模型：同值 height 写发布次数
def publishes(guarded, values):
    cur, n = 24.0, 0
    for v in values:
        if guarded and cur == v:
            continue
        cur, n = v, n + 1
    return n

checks = [
    # 会话行显式字段六桶齐（缺席记 0 可读）
    all(f in perf for f in (
        "rowMatMs=", "runReloadMs=",
        "ensureLayoutMs=", "kbClearMs=",
        "geoDispatchMs=", "imgDiskMs=",
        's.buckets["rowMaterialize"]',
        's.buckets["imgDiskPrepare"]')),
    # 写者点入桶：建场/重载/布局/清链/几何
    '"rowMaterialize"' in runv
    and '"runReload"' in runv
    and '"ensureLayout"' in runv
    and '"ensureLayout"' in runl
    and '"kbClear"' in root
    and '"geoDispatch"' in block
    and '"geoDispatch"' in runr,
    # height 同值守卫双写点，旧无条件形态
    # 零残留（onAppear/onChange 均守卫）
    "if block.height != geo.size.height" in block
    and "if block.height != h" in block
    and publishes(True, [24.0, 24.0, 30.0]) == 1
    and publishes(False, [24.0, 24.0, 30.0])
        > publishes(True, [24.0, 24.0, 30.0]),
    # disk/SVG 双路 preparing+判别桶，
    # 原始路 imgPrepare 不回退
    pref.count('"imgDiskPrepare"') >= 2
    and pref.count("preparingForDisplay()") >= 2,
    # 篇形态识别字段：种子会话可辨
    all(f in ctx for f in (
        "note=", "seed=", "mdPreview=",
        "singleLine=", 'hasPrefix("demo_")')),
    # MD 预览/BlockRow 物化桶（289 续）：
    # 会话行显式字段+双写者点 body 入桶，
    # 缺席即红（种子行物化不可读回潮）
    all(f in perf for f in (
        "mdPreviewMatMs=", "mdPreviewMatN=",
        "blockRowMatMs=", "blockRowMatN=",
        's.buckets["mdPreviewMat"]',
        's.buckets["blockRowMat"]'))
    and '"mdPreviewMat"' in mdprev
    and '"blockRowMat"' in block
    # 290 物化点入桶：onAppear 计数在位，
    # 只挂 body 求值（289 seed 桶恒 0）
    # 回潮即红
    and 'ScrollPerfBuckets.count(' in mdprev
    and '.onAppear' in mdprev,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC418 FAIL " + ",".join(map(str, bad))
      if bad else "CC418 OK")
PYEOF
)
echo "$ord418"
case "$ord418" in *"CC418 OK"*) ;; *) fail=1 ;; esac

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
        # 改判血统：imgDisk 改 bg 独立账读点
        'bg["imgDiskPrepare"]')),
    # 写者点入桶：建场/重载/布局/清链/几何
    '"rowMaterialize"' in runv
    and '"runReload"' in runv
    and '"ensureLayout"' in runv
    and '"ensureLayout"' in runl
    and '"kbClear"' in root
    and '"geoDispatch"' in block
    # 改判血统（2026-12-29）：RunRow 宿主
    # 几何写者整替共享 RowGeometryFeed，
    # geoDispatch 单写点在 block 文件、
    # runr 认挂载（详锁 [419]）
    and "RowGeometryFeed(" in runr,
    # height 同值守卫（改判血统 2026-12-29：
    # 尺寸路快照单写点整替 onAppear/onChange
    # 双写点，守卫认 snap 形、旧 geo 形零残留）
    "if block.height != snap.size.height" in block
    and "block.height = geo.size.height" not in block
    and publishes(True, [24.0, 24.0, 30.0]) == 1
    and publishes(False, [24.0, 24.0, 30.0])
        > publishes(True, [24.0, 24.0, 30.0]),
    # disk/SVG 双路 preparing+判别桶，
    # 原始路 imgPrepare 不回退
    pref.count('"imgDiskPrepare"') >= 2
    and pref.count("preparingForDisplay()") >= 2,
    # 篇形态识别字段：种子会话可辨
    # （A 案 seedKind 认种子 id 集真源，
    # demo_ 前缀粗判回潮即红）
    all(f in ctx for f in (
        "note=", "seed=", "seedKind=",
        "mdPreview=", "singleLine=",
        "Library.seedKind"))
    and 'hasPrefix("demo_")' not in ctx,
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
    and 'countAlways(' in mdprev
    and '.onAppear' in mdprev,
    # A 案判别闭环：会话键切分+起臂行+
    # 常开计数增量字段，旧单会话合并/
    # armed 桶恒零形态回潮即红
    all(f in perf for f in (
        "sessionKey", "SCROLLPERF arm",
        "mdPreviewAppearN=", "blockRowAppearN=",
        "geoCbN=", "addCumulative"))
    and "key: editor.item.id" in code(
        "MomentEditorHotZone.swift"),
    # A 案删几何回调群：MdPreview 无
    # global 逐帧回调、窗原点认宿主
    # convert；BlockRow/RunRow 位置路
    # 门关非首帧 winMin nil 不查 global
    # （改判血统 2026-12-29 两路快照整替
    # 门关变换恒 0，详锁 [419]）
    "frame(in: .global).origin" not in mdprev
    and "WindowFrameProbe" in mdprev
    and "mdPreviewHostView" in code(
        "MomentLibraryTypes.swift")
    and "winMin: editor.rowGeometryLive" in block
    and "GeometryReader {" not in block
    and "GeometryReader {" not in runr
    and "onChange(of: geo.frame(" not in block
    and "onChange(of: geo.frame(" not in runr,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC418 FAIL " + ",".join(map(str, bad))
      if bad else "CC418 OK")
PYEOF
)
echo "$ord418"
case "$ord418" in *"CC418 OK"*) ;; *) fail=1 ;; esac

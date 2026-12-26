# verify_ios 分段 08：组 [134] 至 [141]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[134] IT134 派生图磁盘层 + 预取有界并发（fix_editor_image_face_refactor；组号沿革：原 [124] IT124 与 0.9.77 的 [124] CH124 撞号，0.9.78 合流改判 [134] IT134，锁值/判据一字不动）"
# IT134 机制锁：内存解码缓存成本上限装不下整篇真实图集（0.9.76 真机定因：16 图 × 约12.6MB > 96MB
# 上限），跨开篇留存押磁盘派生层——锁其机制面：落盘层形制（Caches/行 /
# 摘信号量恰红（负对照实跑留报告）。
IT134OUT=$(python3 - <<'PYEOF'
import sys
# 取材改判（上帝文件第二轮·媒体道）：MediaThumbStore/
# ImageLoader/prefetch 等段随拆分迁出核心文件，取材面
# 改族合读（与 MDECALL 同序拼接），段锚与判据不变。
mdec = "".join(open(f, encoding="utf-8").read() for f in (
    "MomentMediaDecode.swift", "MomentMediaPin.swift",
    "MomentMediaBg.swift", "MomentMediaGeneration.swift",
    "MomentMediaPrefetch.swift", "MomentMediaAvatar.swift",
    "MomentImageLoader.swift", "MomentMediaThumbStore.swift"))
# 取材改判（线 BU2）：reentry 景移除后 disk 相断言分置 bigset（Cover 册）与
# media_content_convergence（Media 册），取材扩两册、判据不变。
uit = "".join(open(f, encoding="utf-8").read() for f in (
    "MomentBridgeUITestCover.swift",
    "MomentBridgeUITestMedia.swift"))

def seg(s, a, b):
    i = s.find(a)
    j = s.find(b, i + 1) if i >= 0 else -1
    return s[i:j] if i >= 0 and j > i else ""

# 段锚改判（第二轮媒体道）：thumb 段尾锚原指
# ImageLoader 类声明（旧单文件相邻段），拆分后
# ThumbStore 为合读面尾册，段改直读至面尾（段
# 内容恰为 store 本体、判据不变）；disk 段尾锚
thumb = mdec[mdec.find("enum MediaThumbStore"):]
disk = seg(mdec, "static func diskImage(",
           "/// 预取完成计数")
prime = seg(mdec, "static func prime(fileId:",
            "static func prefetch(fileIds:")
pf = seg(mdec, "static func prefetch(fileIds:",
         "/// 解码产物回存")
ldr = seg(mdec, "final class ImageLoader",
          "\n}\n")

problems = []
if not ("MediaThumbs" in thumb
        and ".cachesDirectory" in thumb
        and "512 * 1024 * 1024" in thumb
        and "IMG thumb write" in thumb
        and "IMG thumb trim" in thumb
        and "static func remove(fid:" in thumb
        and "image.images == nil" in thumb
        and ".atomic" in thumb):
    problems.append("IT134-1 thumb store shape")
if mdec.count("MediaThumbStore.write(") != 2:
    problems.append("IT134-2 write hooks != 2")
if not ("MediaThumbStore.read(" in disk
        and "cache.setObject" in disk
        and "IMG disk hit" in disk):
    problems.append("IT134-3 diskImage resolve")
di = ldr.find("MediaDecode.diskImage(")
ad = ldr.find("library.attachmentData(fid)")
if not (di >= 0 and ad > di):
    problems.append("IT134-4 loader disk-first")
if not ("DispatchSemaphore(value: 4)" in pf
        and "IMG prefetch done" in pf
        and "diskImage(" in pf
        and "cachedImage(" in pf
        and "attachmentData(fid)" in pf
        and "isSvgData(data)" in pf):
    problems.append("IT134-5 prefetch parallel")
# IT134-6 改判（feat_media_scheduling_4dim，
# 判据不降留账）：同 id 重写失效自 prime 体内
# 收敛 MediaDecode.invalidate 单点——判据改
# 指 prime 经 invalidate + invalidate 段内派
inv207 = seg(mdec, "static func invalidate(fid:",
             "static func invalidateAllMedia")
if not ("invalidate(fid: fileId)" in prime
        and "MediaThumbStore.remove(fid: fid)"
        in inv207
        and mdec.count("MediaThumbStore.remove(")
        == 1):
    problems.append("IT134-6 prime invalidation")
if not ("willEvictObject" in mdec
        and "IMG cache evict total=" in mdec
        and "evictAllDecoded" in mdec):
    problems.append("IT134-7 evict observability")
# 线 BU2：reentry 景移除后 disk 相由 bigset 景承接（evict + disk_hit_ 断言在 Cover 册）。
if not ("evictAllDecoded" in uit
        and "MediaThumbStore.exists" in uit
        and "IMG disk hit fid=" in uit
        and "disk_hit_" in uit):
    problems.append("IT134-8 scenario disk phase")
if problems:
    print("IT134 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("IT134 OK")
PYEOF
)
if [ "$IT134OUT" = "IT134 OK" ]; then
  ok "IT134-1..8 派生图磁盘层（形制/写钩恰2/diskImage 回填/loader 磁盘先行/prefetch 有界并发+磁盘级/prime 失效/逐出计数/场景扩相）"
else
  bad "IT134 派生层机制漂移：$IT134OUT"
fi

echo "[121] 撤销/重做应用链根治（fix_undo_redo_apply：协调器保鲜 / 持焦重载 / 历史屏障 / 手势转发 / 去重选区刷新；组号沿革：[116] 已由在飞批次 SF116/MC116 占用，本组自 [117] 起编；UR121-4/7 于 refactor_undo_history_core 改判：屏障退役零残留 + 焦点不记账，见各注）"
# renumber-note: was [117] UR117, renumbered to [121] UR121 at 0.9.76 assembly (group-number
# collision closeout; [117] kept by LW117; lock values and criteria unchanged).UR121
# 机制普查（点名/段位式，非计数）：三症根治的七个机制面逐项在位且段位关系正确——
# 任一回植旧形态（协调器不保鲜/重载后置/无版账）皆点名红。负对照见 fix_undo_redo_apply.md。
UR121OUT=$(python3 - "$ETEXTALL" "$EMODELALL" "$UNDO" "$UITESTALL" <<'PYEOF'
import sys
etext = open(sys.argv[1], encoding="utf-8").read()
emodel = open(sys.argv[2], encoding="utf-8").read()
undo = open(sys.argv[3], encoding="utf-8").read()
uitest = open(sys.argv[4], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
# UR121-1 协调器 parent 每轮保鲜（updateUIView
# 段内在位且先于认领）。
uv = seg(etext, "func updateUIView(_ tv: UITextView",
         "func makeCoordinator()")
if uv.count("context.coordinator.parent = self") != 1:
    problems.append("UR121-1 parent refresh missing")
elif uv.find("context.coordinator.parent = self") \
        > uv.find("attemptInitialClaim(tv)"):
    problems.append("UR121-1 parent refresh not first")
# UR121-2 内容重载前置于焦点消费支（重载调用
# 先于 !initialClaim 支）。
if not uv or uv.find("reloadContent(tv)") < 0 \
        or uv.find("reloadContent(tv)") \
        > uv.find("if !initialClaim"):
    problems.append("UR121-2 reload not ahead of focus branches")
# UR121-3 applySnapshot 版本承接（+1、递归
# itemStates/nestedList、接线在位）。
ap = seg(emodel, "private func applySnapshot",
         "private func textUnit(")
cv = seg(emodel, "private static func carryVersions",
         "private func applySnapshot")
if "carryVersions(into: fresh, from: blocks)" not in ap:
    problems.append("UR121-3 carryVersions not wired")
if "b.nodeVersion = v + 1" not in cv \
        or "collect(b.itemStates)" not in cv \
        or "b.nestedList" not in cv:
    problems.append("UR121-3 carryVersions body drift")
# UR121-4 改判（refactor_undo_history_core）：
# 历史屏障 + 会话锚整组退役——本项由「屏障
# 四腿在位」改判为「退役零残留 + 焦点不记
# 账」：会话专用面声明/调用、屏障键声明/赋
# didBeginEditing 段内不得出现任何历史记录
# [137]。旧四腿判据的使命（撤销后焦点回落
if "func pushHistorySessionStart" in emodel \
        or "pushHistorySessionStart()" in emodel \
        or "pushHistorySessionStart()" in etext:
    problems.append("UR121-4 session-start face residue")
if "var historyBarrierKey" in emodel \
        or "historyBarrierKey =" in emodel:
    problems.append("UR121-4 barrier key residue")
if "EDIT undo barrier" in emodel:
    problems.append("UR121-4 barrier diag residue")
dbe = seg(etext, "func textViewDidBeginEditing",
          "func textViewDidEndEditing")
for tok in ("pushHistory(", "recordOpBoundary(",
            "noteTextWillChange("):
    if tok in dbe:
        problems.append(
            "UR121-4 didBeginEditing records history: "
            + tok)
if "?.pushHistory()" in etext:
    problems.append("UR121-4 direct pushHistory residue in ETEXT")
# UR121-5 手势转发面（转发类/覆写/注册空转/
# 视图返回转发实例 + 滑动识别器全仓零残留）。
# 段尾锚沿革：原锚「// ── 自适应高度 UITextView」
# 随 EditorTextView 拆分（fix_editor_body_tap_
mgr = seg(etext, "final class EngineUndoManager",
          "struct BlockTextView")
if "final class EngineUndoManager: UndoManager" not in etext:
    problems.append("UR121-5 manager class missing")
if mgr.count("engine?.undo()") != 1 \
        or mgr.count("engine?.redo()") != 1:
    problems.append("UR121-5 manager does not forward to funnel")
if "override func registerUndo(" not in mgr:
    problems.append("UR121-5 registerUndo not inert")
if "return engineUndo" not in etext:
    problems.append("UR121-5 undoManager does not return forwarder")
for token in ("installUndoSwipes", "undoSwipeFired",
              "numberOfTouchesRequired"):
    if token in etext or token in emodel:
        problems.append("UR121-5 swipe residue: " + token)
# UR121-6 核心去重 sel 刷新（文本馈入段内）。
nf = seg(undo, "mutating func noteTextWillChange",
         "mutating func performUndo")
if "undoStack[undoStack.count - 1].sel = sel" not in nf \
        or "selrefresh side=undo" not in nf:
    problems.append("UR121-6 dedup sel refresh missing")
# UR121-7 场景新账（幻影/重做存活/视图同步
# 断言名在位、旧幻影账零残留；幻影断言名
# 沿革：dedup_lines_3 → barrier_skips_3 →
# no_phantom_records，refactor_undo_history_
scn = seg(uitest, "enum UITestScenarioUndoRedo",
          "enum UITestScenario")
for name in ("no_phantom_records",
             "redo_tail_survives_sessions",
             "redo_reaches_replaced",
             "view_reverts_while_focused",
             "caret_restored",
             "post_undo_type_survives_split",
             "viewSyncStep()"):
    if name not in scn:
        problems.append("UR121-7 scenario assertion missing: "
                        + name)
if "dedup_lines_3" in scn:
    problems.append("UR121-7 legacy phantom accounting residue")
if problems:
    print("UR121 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("UR121 OK")
PYEOF
)
if [ "$UR121OUT" = "UR121 OK" ]; then
  ok "UR121-1..7 协调器保鲜 + 重载前置 + 版本承接 + 屏障退役（焦点不记账） + 手势转发（识别器零残留） + 去重选区刷新 + 场景新账"
else
  bad "UR121 撤销应用链机制漂移：$UR121OUT"
fi
echo "[133] 搜索胶囊图标定高正方盒对齐（fix_search_capsule_align：SF 符号裸排的盒是字体排版盒、不等名义边长且字形在盒内按基线偏置，与文本行盒按 HStack 盒中心对齐后字形错位、呈现高度不一，用户 2026-11-29 真机实报；组号沿革：原 [123] CA123 与 0.9.77 的 [123] GS123 撞号，0.9.78 合流改判 [133] CA133，锁值/判据一字不动；取段随 searchCapsule 迁 MomentHome.swift 改读同文件，与 SF116-1 同形）"
# CA133 口径：锁机制不锁像素——两面搜索图标必须带定高正方盒、且盒边与该面图标字号同喂点（展开
# searchIconIn / 触发 searchIconOut，与 Web SVG 盒边 = 其 size 参数同源同值），与负对照：摘任一面
# .frame 定盒 → 对应支恰红。
CA133OUT=$(python3 - <<'PYEOF'
import re, sys
problems = []
# 改指（fix_home_scroll_perf）：胶囊随页眉
# 迁 MomentHomeHeader.swift 且为其末位成
# 员，段尾改文件尾；锁值/判据不变。
app = open("MomentHomeHeader.swift", encoding="utf-8").read()
i = app.find("private var searchCapsule")
j = len(app)
seg = app[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("searchCapsule segment missing")
else:
    flat = re.sub(r'\s+', ' ', seg)
    parts = flat.split("Image(systemName: "
                       "Icons.magnifyingglass)")
    if len(parts) - 1 != flat.count(".frame(width: searchIconIn,")             + flat.count(".frame(width: searchIconOut,"):
        problems.append(
            f"capsule magnifier count {len(parts) - 1} != 2")
    else:
        # CA133-1 展开面（键盘胶囊，段内第二面）：字号喂点与定盒边同点。
        if "size: searchIconIn," not in parts[2]:
            problems.append("expanded icon feed missing")
        if parts[2].count(".frame(width: searchIconIn,"
                          " height: searchIconIn)") != 1:
            problems.append(
                "expanded icon fixed box != 1 in its block")
        # CA133-2 触发面（段内第一面）：字号喂点与定盒边同点。
        if "size: searchIconOut," not in parts[1]:
            problems.append("trigger icon feed missing")
        if parts[1].count(".frame(width: searchIconOut,"
                           " height: searchIconOut)") != 1:
            problems.append(
                "trigger icon fixed box != 1 in its block")
    # CA133-3 定盒全文件各恰一（防分叉副本）。
    aflat = re.sub(r'\s+', ' ', app)
    if aflat.count(".frame(width: searchIconIn,"
                   " height: searchIconIn)") != 1:
        problems.append("searchIconIn fixed box census != 1")
    if aflat.count(".frame(width: searchIconOut,"
                   " height: searchIconOut)") != 1:
        problems.append("searchIconOut fixed box census != 1")
if problems:
    print("CA133 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CA133 OK")
PYEOF
)
if [ "$CA133OUT" = "CA133 OK" ]; then
  ok "CA133-1 展开面图标定盒边与字号同喂点 searchIconIn；CA133-2 触发面同 searchIconOut；CA133-3 两定盒全文件各恰一"
else
  bad "CA133 搜索胶囊图标定盒对齐漂移：$CA133OUT"
fi

echo "[123] 上帝文件拆分 B16（refactor_godfile_split：段 8 图像视图族整段迁 MomentImageViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md；合流改判：原 [116] GS116 与 SF116/GS122(B15) 撞号，0.9.77 合流改判 [123] GS123，锁值/判据一字不动）"
# GS123-1 迁出单点 + 原文件零残留：段内七锚符号（ZoomableImageView/FaceOwnerBox/ItemImageView/ImageB
# lockView/pickerFileName/PhotoPicker/MultiPhotoPicker）在 $SRC 恒
if census @f "$SRC" 'struct ZoomableImageView' =0 'final class FaceOwnerBox' =0 'struct ItemImageView' =0 \
   'struct ImageBlockView' =0 'func pickerFileName' =0 'struct PhotoPicker' =0 'struct MultiPhotoPicker' =0 \
   @f "$IMGVALL" 'struct ZoomableImageView' =1 'final class FaceOwnerBox' =1 'struct ItemImageView' =1 \
   'struct ImageBlockView' =1 'func pickerFileName' =1 'struct PhotoPicker' =1 'struct MultiPhotoPicker' =1; then
  ok "GS123-1 图像视图族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS123-1 拆分落位漂移（SRC ItemImageView 定义=$(grep -c 'struct ItemImageView' "$SRC") IMGV=$(grep -c 'struct ItemImageView' "$IMGVALL")）"
fi
# GS123-2 构建接线：新文件全遍登记（57 遍次级输入 + 自有 primary 遍 = 59）+ imgviews.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/imgviews.o"' P; then
  ok "GS123-2 图像视图文件构建接线（69 遍 + imgviews.o ×2 + primary 在位）"
else
  bad "GS123-2 构建接线漂移（IMGV=$(grep -c 'MomentImageViews.swift' "$SH") o=$(grep -c '"$OUT/imgviews.o"' "$SH")）"
fi

echo "[124] Color hex 解析单源（拆分附带收编 B17：MomentApp 段 45 private Color(hex:) 收编 MomentTokens 的 T.rgbOf 解析核，行为逐值等价；报告 docs/archive/godfile-split/refactor_colorhex_consolidate.md；合流改判：原 [116] CH116 与 SF116/GS122/GS123 撞号，0.9.77 合流改判 [124] CH124，锁值/判据一字不动）"
# CH124-1 定义单源 + 原文件零残留：init(hex:全仓（./*.swift）恒恰 1、在 $TOKENS 恒恰 1、在 $SRC 恒
# 0；private extension Color 全仓恒 0（回植旧 private 扩展恰红：定义面与私
if census @f "$TOKENS" 'init(hex:' =1 @f "$SRC" 'init(hex:' =0 \
   @f MomentSplash.swift 'Color(hex: resource.tagline.fill)' =1 'Color(hex: stop.color)' =1 \
   'Color(hex: "#F2F2F7")' =1 \
   && [ "$(cntF 'Color(hex:' MomentSplash.swift)" -eq $(( $(cntF 'Color(hex: resource.tagline.fill)' MomentSplash.swift) + $(cntF 'Color(hex: stop.color)' MomentSplash.swift) + $(cntF 'Color(hex: "#F2F2F7")' MomentSplash.swift) + $(cntF '.init(color: Color(hex: "#' MomentSplash.swift) )) ] \
   && [ "$(grep -h 'init(hex:' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && [ "$(grep -h 'private extension Color' ./*.swift | wc -l | tr -d ' ')" = 0 ]; then
  ok "CH124-1 Color(hex:) 定义单源（全仓恰 1 @ MomentTokens、MomentApp 定义零残留、private 扩展零残留、消费 9 点在位）"
else
  bad "CH124-1 Color(hex:) 单源漂移（全仓定义=$(grep -h 'init(hex:' ./*.swift | wc -l | tr -d ' ') TOKENS=$(grep -c 'init(hex:' "$TOKENS") SRC定义=$(grep -c 'init(hex:' "$SRC") 消费=$(grep -c 'Color(hex:' MomentSplash.swift)）"
fi
# CH124-2 等价语义锁（机制而非文本巧合）：单源体内规范形支走 T.rgbOf 解析核、旧支保留UInt64 低 24
# 位掩码 + 失败回退 0xFFFFFF白（改坏回退值恰红）；回白与 T.colorOf 的
CH124SEG=$(awk '/^extension Color \{/,/^extension UIColor/' "$TOKENS")
if census @e CH124SEG "$CH124SEG" 'T\.rgbOf(hex)' P 'UInt64(raw, radix: 16) ?? 0xFFFFFF' P 'opacity: 1' P @f \
   "$TOKENS" 'guard let rgb = rgbOf(hex) else { return .clear }' P; then
  ok "CH124-2 单源双支等价（规范形走 T.rgbOf 核 + 旧支 UInt64 掩码回白 0xFFFFFF、colorOf 回清分工不变）"
else
  bad "CH124-2 Color(hex:) 等价语义漂移（rgbOf 支/回白支/回清分工任一缺失）"
fi

echo "[125] 撤销步进同态跳步 + 三指手势单主 + 场景委托链量法（fix_undo_view_sync_step7：核心消费侧跳幻影 / UndoSwipeEngine 滚动视图级投递 + 系统编辑手势面退场 / viewSyncStep 弃 insertText；组号沿革：[122]–[124] 已由在飞批次预留，本组自 [125] 起编）"
# UR125 机制普查 + 核心表驱动：一次撤销/重做调用必须恰落一个可见步（同态条目在核心步进单点整段跳过、
# 不在消费方打补丁）；三指手势的识别与投递在滚动视图级单主（文路不许回潮）；
# 场景视图同步步的量法必须走键盘等价物，零残留）。负对照见fix_undo_view_sync_step7.md。
UR125OUT=$(python3 - "$UNDO" "$DRAG" "$ETEXTALL" "$EVIEWALL" "$EMODELALL" "$UITESTALL" MomentEditorRunLayout.swift <<'PYEOF'
import sys
undo = open(sys.argv[1], encoding="utf-8").read()
# UndoSwipeEngine 迁 MomentDragLift.swift（体量锁），合读
drag = open(sys.argv[2], encoding="utf-8").read() + open("MomentDragLift.swift", encoding="utf-8").read()
etext = open(sys.argv[3], encoding="utf-8").read()
eview = open(sys.argv[4], encoding="utf-8").read()
emodel = open(sys.argv[5], encoding="utf-8").read()
uitest = open(sys.argv[6], encoding="utf-8").read()
runlayout = open(sys.argv[7], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
# UR125-1 撤销侧同态跳步（核心步进段内：键
# 等判据 + 整段丢弃 + step-skip 留痕）。
pu = seg(undo, "mutating func performUndo",
         "mutating func performRedo")
if "top.key == currentKey" not in pu \
        or "undoStack.removeLast()" not in pu \
        or "step-skip side=undo" not in pu:
    problems.append("UR125-1 undo phantom skip missing")
# UR125-2 重做侧镜像跳步。
pr = seg(undo, "mutating func performRedo",
         "\n}\n")
if "top.key == currentKey" not in pr \
        or "redoStack.removeLast()" not in pr \
        or "step-skip side=redo" not in pr:
    problems.append("UR125-2 redo phantom skip missing")
# UR125-4 三指手势引擎（滚动视图级单主：双
# 向三指识别器 + 路线行 + armed 行 + pan 触
# 点钳 + 锚点绑定与行构建点传参）。
eng = seg(drag, "final class UndoSwipeEngine",
          "/// 行级注册锚点")
if "final class UndoSwipeEngine" not in drag:
    problems.append("UR125-4 swipe engine missing")
if eng.count("numberOfTouchesRequired = 3") != 2 \
        or ".left" not in eng or ".right" not in eng:
    problems.append("UR125-4 swipe recognizers drift")
if "EDIT undo route system-gesture" not in eng \
        or "EDIT redo route system-gesture" not in eng \
        or "EDIT gesture swipe armed" not in eng:
    problems.append("UR125-4 swipe route/arm lines missing")
if "maximumNumberOfTouches = 1" not in eng:
    problems.append("UR125-4 pan touch cap missing")
if "UndoSwipeEngine.engine(for: sv)" not in drag \
        or ".bind(editor: anchor.editor)" not in drag:
    problems.append("UR125-4 swipe bind not wired in anchor")
if "var editor: EditorModel?" not in drag:
    problems.append("UR125-4 anchor editor field missing")
# W5 改判：调用点增 onPressArm/onPressEnd 两回调后 editor: editor 超出旧
# 400 字窗口，改认整调用段（DragPressAnchor( 至首个 ))）且调用点恰一。
_cs = eview.find("DragPressAnchor(")
_ce = eview.find("))", _cs)
if eview.count("DragPressAnchor(") != 1 \
        or "editor: editor" not in eview[_cs:_ce]:
    problems.append("UR125-4 call site does not pass editor")
# UR125-5 系统编辑手势面退场（文本视图 .none
# 单处 + 转发面保留：摇一摇/菜单面不误伤）。
if etext.count(
        "override var editingInteractionConfiguration") != 1 \
        or ".none }" not in seg(
            etext,
            "override var editingInteractionConfiguration",
            "override func paste"):
    problems.append("UR125-5 editing gestures not retired")
if "final class EngineUndoManager" not in etext:
    problems.append("UR125-5 forwarding manager removed")
# UR125-6 场景量法（委托链驱动在位且视图同
# 步步三处调用、insertText 调用零残留）。
scn = seg(uitest, "enum UITestScenarioUndoRedo",
          "enum UITestScenario")
if "static func typeViaDelegateChain" not in scn:
    problems.append("UR125-6 chain driver missing")
vs = seg(scn, "static func viewSyncStep()",
         "static func clampStep()")
if vs.count("typeViaDelegateChain(") < 3:
    problems.append("UR125-6 viewSyncStep not on chain driver")
if ".insertText(" in scn:
    problems.append("UR125-6 insertText residue in undo scenario")
# UR125-7 漏斗单点不移（跳步只在核心：模型
# undo/redo 仍各直调核心步进一次、无消费方
# 预剥栈）。
mu = seg(emodel, "func undo() {", "func redo() {")
mr = seg(emodel, "func redo() {", "/// 正文字数")
if mu.count("history.performUndo(") != 1 \
        or mr.count("history.performRedo(") != 1:
    problems.append("UR125-7 funnel call drift")
if "undoStack.removeLast" in emodel \
        or "redoStack.removeLast" in emodel:
    problems.append("UR125-7 consumer-side stack peel residue")
# UR125-8 游程面三指绑定（fix_ios_three_
# finger_undo 2026-12-09）：文本块入游程后
# 不经 DragPressAnchor，registerDragRows 须
# 同点绑定 UndoSwipeEngine + UndoGesture-
# Bar，且未武装时签名命中重试（首帧早于入
# 窗不静默缺席）——任一缺失即纯文本篇三指
# 失效回潮。
reg = seg(runlayout, "func registerDragRows",
          "/// 拾起四回调")
if "UndoSwipeEngine.engine(for: sv)" not in reg \
        or "UndoGestureBar.bar(for: sv)" not in reg \
        or reg.count(".bind(editor: ed)") != 2 \
        or "gestureEnginesArmed = true" not in reg:
    problems.append("UR125-8 run-surface undo bind missing")
hl = seg(runlayout, "func handleLayout()",
         "laidOutSig = sig")
if "if !gestureEnginesArmed" not in hl \
        or "registerDragRows(tv)" not in hl:
    problems.append("UR125-8 armed retry missing")
if problems:
    print("UR125 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("UR125 OK")
PYEOF
)
if [ "$UR125OUT" = "UR125 OK" ]; then
  ok "UR125-1/2/4/5/6/7/8 同态跳步（核心双侧） + 手势引擎接线（锚点+游程双面绑定/未武装重试） + 系统面退场 + 场景委托链量法 + 漏斗单点"
else
  bad "UR125 撤销步进/手势机制漂移：$UR125OUT"
fi
# UR125-3 核心同态跳步表驱动：MomentUndo.swift 与内嵌断言体一起以宿主 swiftc 编译运行——
# 单幻影跳过落真实步（当前态只压redo 一次）、全幻影抽干返 nil 且 redo 不
U125D=$(mktemp -d)
cat > "$U125D/main.swift" <<'U125EOF'
// 同态跳步表驱动（verify [125] UR125-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 单幻影：真实步 A 之上压同态锚 S，当前 = S
// → 一次撤销跳过锚、恰落 A；当前态只压
// redo 一次（redo 深 1、顶 = S）。
var ev1: [String] = []
var g1 = UndoHistoryCore<String>()
g1.eventSink = { ev1.append($0) }
_ = g1.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = g1.recordOpBoundary(payload: "S", key: "S",
                        sel: nil)
let t1 = g1.performUndo(currentPayload: "S",
                        currentKey: "S",
                        currentSel: nil)
check(t1?.payload == "A", "g1 skip lands real step")
check(g1.undoDepth == 0 && g1.redoDepth == 1,
      "g1 depths after skip-step")
check(ev1.contains { $0.contains("step-skip side=undo n=1") },
      "g1 skip event logged")
let r1 = g1.performRedo(currentPayload: "A",
                        currentKey: "A",
                        currentSel: nil)
check(r1?.payload == "S", "g1 redo returns to S")

// 全幻影：栈内只有同态锚 → 抽干返 nil、
// redo 不动（不伪造重做尾）、canUndo 归假。
var g2 = UndoHistoryCore<String>()
_ = g2.recordOpBoundary(payload: "S", key: "S",
                        sel: nil)
let t2 = g2.performUndo(currentPayload: "S",
                        currentKey: "S",
                        currentSel: nil)
check(t2 == nil && g2.undoDepth == 0
      && !g2.canRedo && !g2.canUndo,
      "g2 all-phantom drains, redo untouched")

// 无幻影：栈顶异态 → 零跳步、照常一步、
// 无 step-skip 事件。
var ev3: [String] = []
var g3 = UndoHistoryCore<String>()
g3.eventSink = { ev3.append($0) }
_ = g3.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
let t3 = g3.performUndo(currentPayload: "B",
                        currentKey: "B",
                        currentSel: nil)
check(t3?.payload == "A", "g3 plain step")
check(!ev3.contains { $0.contains("step-skip") },
      "g3 no skip event")

// 混合链不受扰：连续 undo×2 → redo×1 的
// 常规往返（每步栈顶皆异态）深度与落点与
// 旧语义逐值一致、零跳步事件。
var ev4: [String] = []
var g4 = UndoHistoryCore<String>()
g4.eventSink = { ev4.append($0) }
_ = g4.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = g4.recordOpBoundary(payload: "B", key: "B",
                        sel: nil)
_ = g4.performUndo(currentPayload: "C",
                   currentKey: "C", currentSel: nil)
_ = g4.performUndo(currentPayload: "B",
                   currentKey: "B", currentSel: nil)
let r4 = g4.performRedo(currentPayload: "A",
                        currentKey: "A",
                        currentSel: nil)
check(r4?.payload == "B" && g4.redoDepth == 1
      && g4.undoDepth == 1, "g4 mixed chain sane")
check(!ev4.contains { $0.contains("step-skip") },
      "g4 no skip event")

// g5：redo 同态直构——recordOpBoundary
// 压 A；performUndo（当前 B）→ redo [B]；
// 外部把文档改回 B 态后（键 = B）再调
// performRedo（当前 B）：栈顶 B 同态应跳
// 过、其下无条目 → nil、redo 抽干、undo
// 不动（深 0）。
var ev5: [String] = []
var g5 = UndoHistoryCore<String>()
g5.eventSink = { ev5.append($0) }
_ = g5.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = g5.performUndo(currentPayload: "B",
                   currentKey: "B", currentSel: nil)
let t5 = g5.performRedo(currentPayload: "B",
                        currentKey: "B",
                        currentSel: nil)
check(t5 == nil && g5.redoDepth == 0
      && g5.undoDepth == 0,
      "g5 redo phantom skipped to empty")
check(ev5.contains { $0.contains("step-skip side=redo n=1") },
      "g5 redo skip event logged")

// 净零爆发：锚 K0 → 键入（首键去重）→ 窗
// 内续键 → 文档被删回 K0（当前键 = K0）：
// 撤销不得弹出同态锚呈无事发生——跳过后
// 栈空返 nil、canUndo 归假。
var g6 = UndoHistoryCore<String>()
_ = g6.recordOpBoundary(payload: "K0", key: "K0",
                        sel: nil)
_ = g6.noteTextWillChange(entry: { ("K0", "K0") },
                          sel: nil, now: 100.0)
_ = g6.noteTextWillChange(entry: { ("K0x", "K0x") },
                          sel: nil, now: 100.2)
let t6 = g6.performUndo(currentPayload: "K0",
                        currentKey: "K0",
                        currentSel: nil)
check(t6 == nil && !g6.canUndo,
      "g6 net-zero burst leaves no phantom")

if failures == 0 {
    print("UNDO_SKIP_PASS")
} else {
    print("UNDO_SKIP_FAIL \(failures)")
    exit(1)
}
U125EOF
SWIFTC125=""
for c125 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c125" ] && [ -x "$c125" ]; then
    SWIFTC125="$c125"; break
  fi
done
if [ -n "$SWIFTC125" ] \
   && "$SWIFTC125" -O -o "$U125D/skip_test" \
        "$UNDO" "$U125D/main.swift" 2>"$U125D/err.log" \
   && [ "$("$U125D/skip_test" 2>/dev/null)" = "UNDO_SKIP_PASS" ]; then
  ok "UR125-3 核心同态跳步表驱动全过（单幻影落真步/全幻影抽干/无幻影零跳/重做镜像/净零爆发）"
else
  bad "UR125-3 核心同态跳步表驱动失败（swiftc=$SWIFTC125）"
  sed 's/^/    UR125-3: /' "$U125D/err.log" | head -5
  "$U125D/skip_test" 2>/dev/null | sed 's/^/    UR125-3: /' | head -5
fi
rm -rf "$U125D"

echo "[126] 设置栈呈现形态 item 化（fix_settings_bridge_return_step4，0.9.76 装机步 4 再红定因批；组号沿革：[122]–[125] 已预留他线，本组自 [126] 起编）"
# BR126 口径：0.9.76 复跑步 4 三元组route=surface_absent bridgeSurface=present dest=surface_absent——
# 按 [115]已校准口径 + Diag 旁证（桥页双次下）、目的地八页普查恒等、路由打点两点，桥面动作调用零）。
# 负对照口径：fix_settings_bridge_return_step4.md。内），
# 判据强度不变（双形共用构造点fix_settings_tap_dead.md）；用户已裁数 2 → 1（直挂单点）；
# 判据强度不变裁定再改判（fix_bridge_return_step4_(root) 行——恰触发原报告
# §五决策树调用只许在桥步（恰一）。判据强度不前、witness 判据一字未动。
# 判据强fix_settings_step4_witness.md。View（普查==根枚举 case 集的判据不计数 1 → 2
# 且仍全数在桥步内；判据强20261203.md。
BR126OUT=$(python3 - "$SETALL" "$UITESTALL" <<'PYEOF'
import sys
sv = open(sys.argv[1], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
problems = []
# 目的地段（fix_settings_tap_dead 改判
# 后形态）：body 链段 = struct Settings-
# View 至 SettingsSubPage 结构体（直挂
# 调用在此段内）；构造段 = SettingsSub-
vi = sv.find("struct SettingsView")
si = sv.find("struct SettingsSubPage")
body = ""
subp = ""
if vi < 0:
    problems.append(
        "BR126-1 direct-form structure missing")
else:
    body = sv[vi:si if si > vi else len(sv)]
    # 阶段二 SettingsSubPage 迁 Advanced 文件，构造段读该文件
    adv = open("MomentSettingsAdvanced.swift").read()
    ai = adv.find("struct SettingsSubPage")
    subp = adv[ai:] if ai >= 0 else ""
    if ".navigationDestination(item: Binding(" \
            not in body:
        problems.append(
            "BR126-1 destination not directly "
            "attached in SettingsView body")
    if "get: { nav.route }" not in body \
            or "set: { nav.route = $0 }" not in body:
        problems.append(
            "BR126-1 forwarding binding missing")
    if "SettingsDestinationModifier" in sv:
        problems.append(
            "BR126-1 modifier indirection residue")
# 旧派生绑定形态零残留（再改判口径）：全
# 文件计数 = 0；switch 现读 route 全文件
# 零（同前）。
if sv.count("get: { nav.route != nil }") != 0:
    problems.append(
        "BR126-2 legacy derived binding residue")
if "switch nav.route" in sv:
    problems.append(
        "BR126-2 destination reads route live")
if subp:
    if "switch sub" not in subp:
        problems.append(
            "BR126-3 destination switch over item "
            "missing")
    for page in ("BackupView(library:",
                 "RecycleBinView(library:",
                 "UserGuideView(",
                 "LanguageView()",
                 "AdvancedView(library:",
                 "WeatherView()",
                 "PermissionsView()"):
        if page not in subp:
            problems.append(
                "BR126-3 destination page missing: "
                + page)
    if sv.count("SettingsSubPage(sub:") != 1:
        problems.append(
            "BR126-3 construction point must be "
            "the single direct call")
# 路由迁移打点（fix_settings_step4_
# witness 改判）：产线在 SettingsNav.
# route 的 didSet（模型层单点、写时落
# 行）；根面 onChange 产线零残留。
navi = sv.find("final class SettingsNav")
navseg = ""
if navi >= 0:
    navend = sv.find("\n    }", navi)
    navseg = sv[navi:navend] \
        if navend > navi else ""
if "didSet" not in navseg \
        or "oldValue" not in navseg \
        or '"SET route ->"' not in navseg \
        or '"(root)"' not in navseg:
    problems.append(
        "BR126-4 route diag producer "
        "missing at SettingsNav setter")
if '.onChange(of: nav.route?.id' in sv:
    problems.append(
        "BR126-4 legacy onChange route "
        "producer residue")
# Sub Hashable 显式声明（item 型约束面）。
if "enum Sub: Identifiable, Hashable" not in sv:
    problems.append("BR126-5 Sub Hashable missing")
# 场景侧：桥步驱动（P-07 改判后形态）：
# 开页两跳 = 根面 openAdvanced 直写 +
# 高级面 openBridge 直写（与各级行点按
# 同体）；回根两级 = 桥面 dismiss 回高
# 留、设置段 dismiss 调用只许桥步内两
i = uit.find("enum UITestScenarioSettings")
seg = ""
if i < 0:
    problems.append("BR126-6 settings segment missing")
else:
    j = uit.find("\nenum UITestScenario", i + 10)
    seg = uit[i:j] if j > 0 else uit[i:]
    x = seg.find("static func bridgeStep()")
    y = seg.find("static func ensureSettingsRoot", x)
    bs = seg[x:y] if x >= 0 and y > x else ""
    if not bs:
        problems.append("BR126-6 bridgeStep missing")
    else:
        if 'actions["openAdvanced"]' not in bs \
                or 'actions["openBridge"]' not in bs \
                or 'actions["dismiss"]' not in bs:
            problems.append(
                "BR126-6 drive points missing "
                "(openAdvanced + openBridge "
                "+ two-level dismiss)")
        if '"closeRoute"]' in bs:
            problems.append(
                "BR126-6 model-write return "
                "drive residue in bridgeStep")
        _drive = ['actions["openAdvanced"]', 'actions["openBridge"]',
                  'actions["dismiss"]']
        if bs.count("actions[") != sum(bs.count(x) for x in _drive) \
                or any(x not in bs for x in _drive):
            problems.append(
                "BR126-6 bridgeStep drive count %d drift"
                % bs.count("actions["))
    if 'actions["close"]' in seg:
        problems.append(
            "BR126-6 fabricated close drive residue")
    if seg.count('actions["dismiss"]') != 2 \
            or bs.count('actions["dismiss"]') != 2:
        problems.append(
            "BR126-6 dismiss drive not confined "
            "to bridgeStep (seg %d, step %d)"
            % (seg.count('actions["dismiss"]'),
               bs.count('actions["dismiss"]')))
if problems:
    print("BR126 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BR126 OK")
PYEOF
)
if [ "$BR126OUT" = "BR126 OK" ]; then
  ok "BR126-1..6 目的地 body 直挂 item 形态+转发绑定（双形 modifier 零残留） / 旧派生绑定零残留 / 七页普查恒等（直挂单一构造点） / SET route 迁移打点（产线模型层 setter 单点、-4 产线改判见块头注） / Sub Hashable / 桥步驱动两跳开页+两级 dismiss 回根（产品路径；-6 P-07 改判见块头注）"
else
  bad "BR126 设置栈呈现形态漂移：$BR126OUT"
fi

echo "[135] 权限页两项根治（fix_permissions_page：动作标示去圆形包裹 + 本地网络结论留存/进页活检复检；组号沿革：原 [127] PP127 与审计线 [127] AU127 撞号，0.9.78 合流改判 [135] PP135，锁值/判据一字不动）"
# PP135-1 去包裹形态：actionMark 段内玻璃零残留、36 占位盒与字形/描边/无障碍标签恒定（只摘底形）；
# 全文件 pill 玻璃零残留与
# PU60-3 改判同向、此处锁段内机制。定论立标记、自动复检未能定论的保留判据
PP135OUT=$(python3 - "$PERMF" MomentPermissionsView.swift <<'PYEOF'
import sys
perm = open(sys.argv[1], encoding="utf-8").read() + open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
# PP135-1
am = seg(perm, "private func actionMark",
         "private func openAppSettings")
if not am:
    problems.append("PP135-1 actionMark missing")
else:
    if "glassControl" in am:
        problems.append("PP135-1 wrap residue in actionMark")
    if ".frame(width: 36, height: 36)" in am \
            or "PermGuideGlyph()" in am \
            or "chevronGlyph()" not in am \
            or "accessibilityLabel(label)" not in am:
        problems.append("PP135-1 box/glyph/label drift")
if "glassControl(radius: Radius.pill)" in perm:
    problems.append("PP135-1 pill wrap residue in PERMF")
# PP135-2
ini = seg(perm, "override init()",
          "// ── 状态真读")
if "Self.lanAskedKey" not in ini \
        or "Self.lanSeed(token)" not in ini \
        or "statuses[.localNetwork] = seed" not in ini:
    problems.append("PP135-2 init seed missing")
sd = seg(perm, "private static func lanSeed",
         "// ── 状态真读")
for tok, st in (('"lan_ok"', ".lanOK"),
                ('"denied"', ".denied"),
                ('"inconclusive"', ".inconclusive")):
    if ("case " + tok + ": return " + st) not in sd:
        problems.append("PP135-2 seed map missing " + tok)
# PP135-3
ra = seg(perm, "func refreshAll()",
         "private func refreshOne")
if "forKey: Self.lanAskedKey" not in ra \
        or "probeLocalNetwork(userInitiated: false)" not in ra:
    problems.append("PP135-3 refreshAll recheck gate missing")
if perm.count("probeLocalNetwork(userInitiated: false)") != 1 \
        or perm.count("probeLocalNetwork(userInitiated: true)") != 1 \
        or perm.count("func probeLocalNetwork(") != 1:
    problems.append("PP135-3 probe call sites drift")
# PP135-4
pb = seg(perm, "private func probeLocalNetwork(",
         "private func finishLan")
if "if lanProbing { return }" not in pb \
        or "lanProbing = true" not in pb \
        or "if userInitiated {" not in pb \
        or "apply(.localNetwork, .probing, log: false)" not in pb:
    problems.append("PP135-4 probe state machine drift")
fl = seg(perm, "private func finishLan",
         "static func isPolicyDenied")
if "guard lanProbing else { return }" not in fl \
        or "forKey: Self.lanLastKey" not in fl \
        or "forKey: Self.lanAskedKey" not in fl \
        or "status == .lanOK || status == .denied" not in fl \
        or "!lanProbeUser" not in fl:
    problems.append("PP135-4 finishLan persist/guard drift")
# PP135-5
for lit in ("SET perm lan probe source=",
            "SET perm lan browser state=ready",
            "state=waiting policy_denied=",
            "state=failed policy_denied=",
            "SET perm lan recheck inconclusive"):
    if lit not in perm:
        problems.append("PP135-5 diag literal missing: " + lit)
if problems:
    print("PP135 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("PP135 OK")
PYEOF
)
if [ "$PP135OUT" = "PP135 OK" ]; then
  ok "PP135-1..5 去包裹形态 + 首帧种子 + 复检门 + 探针状态机/落盘 + Diag 三段"
else
  bad "PP135 权限页两项机制漂移：$PP135OUT"
fi

echo
echo "[127] 全面排查批 α（audit_full_20261129：删除链落盘口径 E-1/E-2 + 种子自愈 E-6/E-7 + 列表序与身份 B-9/B-10；组号沿革：[122]–[126] 为在飞五线预留，本线自 [127] 起编）"
# AU127-1 E-1：恢复摘标落盘以 guard 前置于摘
#  登记（落盘失败整支中止），裸调用零。
#  feat_recycle_bin 改判：原 undoDeletion 段
#  随其降为薄包装迁至核心恢复单点
#  restorePendingDeletion，判据（guard 前置/
#  判据（派生走 derivedId、随机 UUID 零残
AU127OUT=$(python3 - "$LIBALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

undo = seg(src, "func restorePendingDeletion(id: String)")
if "guard persistDeletionMark(it, atMs: nil)" not in undo:
    problems.append("AU127-1 restore persist guard missing")
if undo.count("persistDeletionMark(it, atMs: nil)") != 1:
    problems.append("AU127-1 restore persist call != 1")
gi = undo.find("guard persistDeletionMark")
ni = undo.find("pendingDeletions[id] = nil")
if not (0 <= gi < ni):
    problems.append("AU127-1 persist not before unregister")

commit = seg(src, "func commitPendingDeletion(id: String,")
if commit.count("pendingDeletions[id] = nil") != 1:
    problems.append("AU127-2 unregister count != 1")
ri = commit.find("try removeMemoWithReclaim(id: id, via: lib)")
ui = commit.find("pendingDeletions[id] = nil")
if not (0 <= ri < ui):
    problems.append("AU127-2 unregister not after removeMemo")
if commit.count("armDeletion(") != 0:
    problems.append("AU127-2 armDeletion residue (%d)"
                    % commit.count("armDeletion("))

if "parseStrict(json) ?? ([], 0)" not in src:
    problems.append("AU127-3 parse delegation missing")
for fn in ["static func backfillDemoSeeds",
           "static func backfillAllSeeds"]:
    if fn in src:
        problems.append("AU127-3 %s residue" % fn)

if src.count('"moment_seed_incomplete_v1"') != 1:
    problems.append("AU127-4 incomplete key != 1")
# 触碰计数改判史：0.9.98 组版 [208] 迁库内 meta
# 后读/写/清三触碰恒 3；0.9.101 gate 决策记行加
# 一只读触碰 → 读 2/写 1/清 1（总 4）。
# 触碰计数再改判（2026-12-02）：修复支退役，
# 2）；判据仍按角色分项钉死、非放宽（任一旧触
if src.count("Self.seedIncompleteKey, lib: lib") != 2:
    problems.append("AU127-4 incomplete key uses != 2")
import re as _re127
_roles127 = _re127.findall(
    r"(seedMarker|setSeedMarker|clearSeedMarker)"
    r"\(\s*Self\.seedIncompleteKey", src)
if not (_roles127.count("seedMarker") == 1
        and _roles127.count("setSeedMarker") == 1
        and _roles127.count("clearSeedMarker") == 0):
    problems.append("AU127-4 incomplete key roles drift: "
                    + ",".join(_roles127))
if src.count("static func backfillAllSeeds") != 0:
    problems.append("AU127-4 backfillAllSeeds def residue")
if src.count("Self.backfillAllSeeds(") != 0:
    problems.append("AU127-4 backfillAllSeeds call residue")
if src.count("SEED first fill failed:") < 1:
    problems.append("AU127-4 first fill tolerance diag missing")

if src.count("static func memoOrder") != 1:
    problems.append("AU127-5 memoOrder def != 1")
_memo_forms = ["memos.sort(by: Self.memoOrder)",
               "items.sort(by: Self.memoOrder)"]
if src.count("sort(by: Self.memoOrder)") != sum(src.count(x) for x in _memo_forms) \
        or any(x not in src for x in _memo_forms):
    problems.append("AU127-5 memoOrder uses drift")
if src.count("return $0.updatedAt > $1.updatedAt") != 0:
    problems.append("AU127-5 legacy string comparator residue")

ps = seg(src, "static func makeItem")
if "Self.derivedId(for: m)" not in ps:
    problems.append("AU127-6 derivedId not used in makeItem")
if "UUID().uuidString" in ps:
    problems.append("AU127-6 random UUID residue in makeItem")

if problems:
    print("AU127 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU127 OK")
PYEOF
)
if [ "$AU127OUT" = "AU127 OK" ]; then
  ok "AU127-1..6 恢复落盘前置 + 定删成功才摘登记/失败保留登记（arm 退役） + backfill 退役零残留 + 首灌容错与欠账旗记账（读 1/写 1/清 0） + 列表序单点 + 确定性 id"
else
  bad "AU127 全面排查批 α 机制漂移：$AU127OUT"
fi

echo
echo "[128] 全面排查批 β（audit_full_20261129：斜杠会话陈旧与软件回车分叉 A-2 + 列表项粘图穿透 A-3）"
# AU128-1 A-2a：refreshSlash 定义恰一，didChange
#  与 didChangeSelection 两段均调用；选区段带
#  slashBlockId 在位守卫。
# AU128-2 A-2b：shouldChange 段内斜杠回车守卫
AU128OUT=$(python3 - "$ETEXTALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if src.count("func refreshSlash(_ tv: UITextView") != 1:
    problems.append("AU128-1 refreshSlash def != 1")
dc = seg(src, "func textViewDidChange(_ tv: UITextView)")
if "refreshSlash(tv)" not in dc:
    problems.append("AU128-1 didChange not routed")
ds = seg(src, "func textViewDidChangeSelection")
if "refreshSlash(tv, selectionOnly: true)" not in ds:
    problems.append("AU128-1 didChangeSelection not routed")
if "ed.slashBlockId != nil" not in ds:
    problems.append("AU128-1 selection slash guard missing")

sc = seg(src, "shouldChangeTextIn range: NSRange")
gi = sc.find("ed.slashApplySelected()")
si = sc.find("ed.splitBlock(parent.block")
if gi < 0:
    problems.append("AU128-2 slash enter guard missing")
elif not (gi < si):
    problems.append("AU128-2 slash enter guard not before split")

hp = seg(src, "func handlePasteImage")
if "parent.listParent ?? parent.block" not in hp:
    problems.append("AU128-3 list anchor missing")
if "guard parent.listParent == nil" in hp:
    problems.append("AU128-3 legacy reject guard residue")

if problems:
    print("AU128 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU128 OK")
PYEOF
)
if [ "$AU128OUT" = "AU128 OK" ]; then
  ok "AU128-1..3 斜杠量测单点双路刷新 + 软件回车执行命令守卫 + 列表粘图父锚恒消费"
else
  bad "AU128 全面排查批 β 机制漂移：$AU128OUT"
fi

echo
echo "[129] 全面排查批 γ（audit_full_20261129：光标偏移单位 A-1 + 跨块兜底落点旗 A-4 + 起始号单点 A-5 + 物化打点 A-6 + 行内代码字重 G-7）"
# AU129-1 A-1：EditorModel.utf16Offset 定义恰
#  一；ETEXT 消费调用恰 5（三落点面：聚焦消费
#  2 + 持焦落点 2 + 初始认领 1）；旧直用形
#  min(off, tv.text.count) 零残留。
AU129OUT=$(python3 - "$EMODELALL" "$ETEXTALL" "$BVIEWSALL" "$MARKS" <<'PYEOF'
import sys
emodel = open(sys.argv[1], encoding="utf-8").read()
etext = open(sys.argv[2], encoding="utf-8").read()
bviews = open(sys.argv[3], encoding="utf-8").read()
marks = open(sys.argv[4], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# 改判（线 X 项3 折算单点，2026-12-17）：纯
# 折算点 ScalarGrapheme.utf16Offset 入 EMODELALL
# 合读面，定义恒 2（EditorModel API 委托单点 +
# 纯函数单点）；单源判据不降——EditorModel 侧
# 必须委托 ScalarGrapheme、无第二套折算实现。
if emodel.count("static func utf16Offset") != 2:
    problems.append("AU129-1 utf16Offset def != 2")
if "ScalarGrapheme.utf16Offset(" not in emodel:
    problems.append("AU129-1 utf16Offset not delegating")
_u16_forms = ["let caretNow = EditorModel.utf16Offset(",
              "let selEnd = EditorModel.utf16Offset(",
              "let caret = EditorModel.utf16Offset("]
if etext.count("EditorModel.utf16Offset(") != sum(etext.count(x) for x in _u16_forms) \
        or any(x not in etext for x in _u16_forms):
    problems.append("AU129-1 utf16Offset uses drift (%d)"
                    % etext.count("EditorModel.utf16Offset("))
if "min(off, tv.text.count)" in etext:
    problems.append("AU129-1 legacy direct caret residue")

cb = seg(emodel, "func crossBlockArrow")
# 改判（线 P，2026-12-17）：兜底支落点旗由恒 false
# 改按方向置（↑ 段尾、↓ 段首）——恒 false 使 ↑
# 入 md 预览段落源码段首错行；锁的机制 = 兜底支
# 显式置旗不吃残留（A-4），判据随形态改判。
if "focusCaretEnd = up" not in cb:
    problems.append("AU129-2 crossBlockArrow flag missing")
# 改判（文本层原生化重构 S1，2026-12-05，R51）：
# navFocus 随游程边缘键共用落焦单点由 private
# 放宽 internal，取段锚随放宽形态改判（锁的
# 机制 = 兜底支置旗，判据不变）。
nf = seg(emodel, "func navFocus")
if "focusCaretEnd = offset == nil" not in nf:
    problems.append("AU129-2 navFocus flag missing")

if emodel.count("func listStart(of list: BlockState)") != 1:
    problems.append("AU129-3 listStart def != 1")
if "private func listStart" in emodel:
    problems.append("AU129-3 listStart still private")
mk = seg(bviews, "private func marker")
if "editor.listStart(of: block)" not in mk:
    problems.append("AU129-3 marker not routed")
if emodel.count('attrs["start"] as? Int') != 0:
    problems.append("AU129-3 tail raw read residue")

if emodel.count("EDIT md trails materialized") != 1:
    problems.append("AU129-4 materialize diag != 1")

if "FontFactory.derivedMono(" not in marks:
    problems.append("AU129-5 derivedMono not used")
if ".monospacedSystemFont(" in marks:
    problems.append("AU129-5 direct mono construction residue")

if problems:
    print("AU129 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU129 OK")
PYEOF
)
if [ "$AU129OUT" = "AU129 OK" ]; then
  ok "AU129-1..5 光标字符→UTF-16 换算单点 + 跨块兜底落点旗 + 起始号三读收一 + 物化打点 + 行内代码走工厂"
else
  bad "AU129 全面排查批 γ 机制漂移：$AU129OUT"
fi

echo
echo "[130] 全面排查批 δ（audit_full_20261129：卡面字重收口 D-1 + 视频无源/失败面 D-2/D-3 + 图文空态图标 D-6 + 附件图命中形 D-9；原 D-5 经 SK89 判外口径核证为登记保留点、撤销，见报告）"
# AU130-1 D-1：MomentBlockViews 内 .system(size:
#  直填零残留（卡标题/err 标题/重试钮已走工厂）。
# AU130-2 D-2：VideoHolder.noSource 在位、
#  prepare 无源支置真、body 有 noSource 支且
AU130OUT=$(python3 - "$BVIEWSALL" "$VIDEO" <<'PYEOF'
import sys, re
bviews = open(sys.argv[1], encoding="utf-8").read()
video = open(sys.argv[2], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if ".system(size:" in bviews:
    problems.append("AU130-1 system(size:) residue in BlockViews")
if "@Published var noSource" not in video:
    problems.append("AU130-2 noSource state missing")
if "holder.noSource = true" not in video:
    problems.append("AU130-2 noSource not set in prepare")
if "holder.noSource" not in seg(video, "var body: some View"):
    problems.append("AU130-2 noSource branch missing")
if 'Lang.t("media.video_no_src")' not in video:
    problems.append("AU130-2 no-source copy missing")
if 'Lang.t("media.retry")' not in video:
    problems.append("AU130-3 retry copy missing")
if video.count("holder.preparedKey = nil") != 1:
    problems.append("AU130-3 retry key reset != 1")
itv = seg(bviews, "struct ImgTextBlockView")
if itv.count("Icons.camera") != 2:
    problems.append("AU130-4 camera icons != 2 (%d)"
                    % itv.count("Icons.camera"))
flat = re.sub(r"\s+", "", bviews)
if ".imageFaceHit(RoundedRectangle(cornerRadius:Radius.cardL))" not in flat:
    problems.append("AU130-5 attachment hit shape not rounded")

if problems:
    print("AU130 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU130 OK")
PYEOF
)
if [ "$AU130OUT" = "AU130 OK" ]; then
  ok "AU130-1..5 卡面字重走工厂 + 视频无源文案面/失败点按重试 + 图文空态 camera 双面 + 附件图命中随裁形"
else
  bad "AU130 全面排查批 δ 机制漂移：$AU130OUT"
fi

echo
echo "[131] 全面排查批 ε（audit_full_20261129：选包失败收口 C-1 + 暂存清理 C-2 + 导出命名/回收 C-3 + 诊断导出取现值 C-5 + ops 有效包判据 E-12 + 状态栏收敛续期 B-2 + Diag 落盘后台化/救援页去观察 G-13 + 无障碍标签 G-9）"
# AU131-1 C-1：fileImporter 段含 .failure 收口
#  （CancellationError 分流 + IMPORT pick
#  failed 行）。
# AU131-2 C-2：discardStagedImport 在位、commit
# AU131-5 E-12：sanitize 段含已知键判据。
AU131OUT=$(python3 - "$SETALL" "$LIBALL" "$DIAGVIEW" "$OPS" MomentStatusBarEngine.swift "$DIAG" "$RESCUE" "$EVIEWALL" <<'PYEOF'
import sys
settings = open(sys.argv[1], encoding="utf-8").read()
library = open(sys.argv[2], encoding="utf-8").read()
diagview = open(sys.argv[3], encoding="utf-8").read()
ops = open(sys.argv[4], encoding="utf-8").read()
sbeng = open(sys.argv[5], encoding="utf-8").read()
diag = open(sys.argv[6], encoding="utf-8").read()
rescue = open(sys.argv[7], encoding="utf-8").read()
eview = open(sys.argv[8], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# fileImporter 段含 Binding 闭包、seg 花括号
# 配平会截断，改定长窗口检索结果闭包。
_at = settings.find("DocumentPicker(types: [.zip]")
imp = settings[_at:_at + 2600] if _at >= 0 else ""
if "ATTACH picker cancel" not in settings and "DocumentPicker" not in imp:
    problems.append("AU131-1 cancel split missing")
if "stageImportAsync" not in imp:
    problems.append("AU131-1 pick failure log missing")
if "func discardStagedImport" not in library:
    problems.append("AU131-2 discard missing")
if "defer { discardStagedImport() }" not in seg(
        library, "func commitStagedImport"):
    problems.append("AU131-2 commit defer missing")
if settings.count("library.discardStagedImport()") != 2:
    problems.append("AU131-2 cancel call sites != 2")
ez = seg(library, "func exportZip")
if "HHmmss" not in ez:
    problems.append("AU131-3 timestamp name missing")
if "EXPORT prune" not in ez or "dropLast(3)" not in ez:
    problems.append("AU131-3 prune missing")
if "var isTodayPage" not in diagview:
    problems.append("AU131-4 isTodayPage missing")
if "liveEntries" not in seg(diagview, "private func exportAll"):
    problems.append("AU131-4 export not live")
if 'obj["disableSteps"] != nil' not in seg(
        ops, "static func sanitize"):
    problems.append("AU131-5 known-key gate missing")
arm = seg(sbeng, "private func armSettle")
if "if settleArmed" not in arm:
    problems.append("AU131-6 renew branch missing")
if arm.count("settleStable = 0") != 1:
    problems.append("AU131-6 stable resets != 1 (%d)"
                    % arm.count("settleStable = 0"))
if "persistQueue.async" not in seg(diag, "private func persistToday"):
    problems.append("AU131-7 async persist missing")
if "drainPersistQueue()" not in seg(diag, "private func persist"):
    problems.append("AU131-7 persist drain missing")
if "@StateObject private var diag" in rescue:
    problems.append("AU131-8 rescue still observes DiagLog")
if "DiagLog.shared.today.count" not in rescue:
    problems.append("AU131-8 snapshot read missing")
if 'Lang.t("common.back_aria")' not in settings:
    problems.append("AU131-9 chrome back label missing")
if 'Lang.t("editor.back_aria")' not in eview:
    problems.append("AU131-9 editor back label missing")
if 'Lang.t("editor.menu_aria")' not in eview:
    problems.append("AU131-9 menu label missing")

if problems:
    print("AU131 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU131 OK")
PYEOF
)
if [ "$AU131OUT" = "AU131 OK" ]; then
  ok "AU131-1..9 选包失败收口 + 暂存全出口清理 + 导出时刻命名/保留 3 份 + 诊断导出动作时刻取数 + ops 已知键判据 + armSettle 续期不清计数 + Diag 后台串行写/救援页快照读 + 图标钮无障碍标签"
else
  bad "AU131 全面排查批 ε 机制漂移：$AU131OUT"
fi

echo
echo "[132] 全面排查批 ε2（audit_full_20261129 C-4：天气自填 key 状态诚实——服务端拒绝记账 + 设置页文案降级）"
# AU132-1：customKeyRejected 账本 + noteKeyOutcome
#  记账点在位。
# AU132-2：和风 401/403 判读、彩云 status 非 ok
#  判读（A6 下沉后判读本体在 core 解析、原生按
#  kind=rejected 记账；空白归一后比对）。
AU132OUT=$(python3 - "$WEATHER" "$SETALL" ../../../crates/core/src/weather.rs <<'PYEOF'
import sys, re
weather = open(sys.argv[1], encoding="utf-8").read()
settings = open(sys.argv[2], encoding="utf-8").read()
core_weather = open(sys.argv[3], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if "var customKeyRejected" not in weather:
    problems.append("AU132-1 rejected ledger missing")
if "func noteKeyOutcome" not in weather:
    problems.append("AU132-1 noteKeyOutcome missing")
flat = re.sub(r"\s+", "", weather)
core_flat = re.sub(r"\s+", "", core_weather)
if 'code==Some("401")||code==Some("403")' not in core_flat:
    problems.append("AU132-2 core qweather auth codes missing")
if 'kind=="rejected"' not in flat:
    problems.append("AU132-2 rejected kind wiring missing")
if 'noteKeyOutcome("qweather",keyUsed:key,rejected:true)' \
        not in flat:
    problems.append("AU132-2 qweather rejection note missing")
if 'noteKeyOutcome("caiyun",keyUsed:key,rejected:true)' \
        not in flat:
    problems.append("AU132-2 caiyun rejection note missing")
if "customKeyRejected = []" not in seg(
        weather, "func invalidateAfterKeyChange"):
    problems.append("AU132-3 invalidate clear missing")
if "@ObservedObject private var weatherService" \
        not in settings:
    problems.append("AU132-4 weather observation missing")
if "weatherService.customKeyRejected.contains(name)" \
        not in settings:
    problems.append("AU132-4 downgrade check missing")
if 'Lang.t("settings.weather_custom_rejected")' \
        not in settings:
    problems.append("AU132-4 rejected copy missing")

if problems:
    print("AU132 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU132 OK")
PYEOF
)
if [ "$AU132OUT" = "AU132 OK" ]; then
  ok "AU132-1..4 自填 key 拒绝记账（和风 401/403、彩云 status）+ 成功/变更清账 + 设置页观察降级文案"
else
  bad "AU132 全面排查 C-4 机制漂移：$AU132OUT"
fi

echo "[136] 设置目的地注册直挂锁（fix_settings_tap_dead：0.9.78 装机实报设置页几乎所有行点按无呈现急修；组号沿革：[133]–[135] 为 0.9.78 合流改判占用，本组自 [136] 起编）"
# ST136 口径：0.9.78 的设置目的地注册经 SettingsDestinationModifier 间接层（ViewModifier 体内 +
# 可用性条件分支二选一）后装机全灭——route 写入全落示与七页恒等、本组锁注册位置与间接层Modifier
# 顺从结构体内不得出现 naviga-负对照口径：回植 modifier 包裹恰红文见报告 fix_settings_tap_dead.md。
ST136OUT=$(python3 - "$SETALL" <<'PYEOF'
import glob, os, re, sys
sv_path = sys.argv[1]
sv = open(sv_path, encoding="utf-8").read()
problems = []
def modifier_spans(text):
    out = []
    for m in re.finditer(
            r"struct\s+\w+\s*:[^{]*ViewModifier",
            text):
        i = text.find("{", m.end())
        if i < 0:
            continue
        depth = 0
        for j in range(i, len(text)):
            c = text[j]
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    out.append(text[i:j + 1])
                    break
    return out
for path in glob.glob(os.path.join(
        os.path.dirname(sv_path), "*.swift")):
    t = open(path, encoding="utf-8").read()
    for sp in modifier_spans(t):
        if "navigationDestination" in sp:
            problems.append(
                "ST136-1 destination inside "
                "ViewModifier: "
                + os.path.basename(path))
vi = sv.find("struct SettingsView")
si = sv.find("struct SettingsSubPage")
if vi < 0:
    problems.append("ST136-2 settings segment missing")
else:
    # 阶段二合读面含高级页目的地，段尾认 BackupView 起点
    ei = sv.find("struct BackupView", vi)
    seg = sv[vi:ei if ei > vi else len(sv)]
    if seg.count("navigationDestination(") != 1 \
            or "navigationDestination(item:" \
            not in seg:
        problems.append(
            "ST136-2 destination call not single "
            "item form in body chain")
    if "#available" in seg:
        problems.append(
            "ST136-2 availability branch in "
            "settings body chain")
if sv.count(
        "navigationDestination(item: Binding(") != 2:  # 根+高级页各一（阶段二合读面）
    problems.append(
        "ST136-3 destination registration not "
        "singleton")
if problems:
    print("ST136 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("ST136 OK")
PYEOF
)
if [ "$ST136OUT" = "ST136 OK" ]; then
  ok "ST136-1..3 目的地注册间接层全仓禁入（ViewModifier 体内零） / 设置 body 链直挂恰一且 item 形、无可用性分支 / 设置文件注册单点"
else
  bad "ST136 设置目的地注册机制漂移：$ST136OUT"
fi
echo "[137] 撤销载荷完整性 + 焦点不记账（refactor_undo_history_core：三轮实证病灶在生产侧——焦点事件经会话锚/屏障污染历史栈；核心状态机经 E47-3/UR125 证明无病、本轮不动；本组锁三轮来缺失的载荷完整性 + 模型快照/规范键契约 + 场景改判账）"
# UR137-1 载荷完整性表驱动：以模型同规约（[String: Any] 文档字典载荷 + JSON sortedKeys 规范键，与
# EditorModel 的snapshot/snapshotKey 同式，契约本体由步。负对照：键函数回植常数（空键缺陷）→
U137D=$(mktemp -d)
cat > "$U137D/main.swift" <<'U137EOF'
// 撤销载荷完整性表驱动（verify [137] UR137-1）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 模型同规约：文档字典 + JSON sortedKeys 键
func doc(_ text: String) -> [String: Any] {
    ["title": "t",
     "doc": [["id": "b1", "type": "paragraph",
              "children": [["text": text]]]],
     "layout": "single"]
}
func key(_ d: [String: Any]) -> String {
    let data = try! JSONSerialization.data(
        withJSONObject: d, options: [.sortedKeys])
    return String(data: data, encoding: .utf8)!
}
func text(_ d: [String: Any]) -> String {
    let blocks = d["doc"] as? [[String: Any]] ?? []
    let kids = blocks.first?["children"]
        as? [[String: Any]] ?? []
    return kids.first?["text"] as? String ?? "<none>"
}

var h = UndoHistoryCore<[String: Any]>()
let d0 = doc("基线")
let d1 = doc("基线甲")
let d2 = doc("基线甲乙")
check(key(d0) != key(d1) && key(d1) != key(d2)
      && key(d0) != key(d2),
      "keys pairwise distinct")
check(text(d0) != text(d1) && text(d1) != text(d2),
      "payloads pairwise distinct")
var r = h.noteTextWillChange(
    entry: { (d0, key(d0)) }, sel: nil, now: 100.0)
check(r == .pushed && h.undoDepth == 1,
      "edit1 entry pushed")
r = h.noteTextWillChange(
    entry: { (d1, key(d1)) }, sel: nil, now: 100.3)
check(r == .withinBurst && h.undoDepth == 1,
      "burst merges")
r = h.noteTextWillChange(
    entry: { (d1, key(d1)) }, sel: nil, now: 101.5)
check(r == .pushed && h.undoDepth == 2,
      "edit2 entry pushed")
r = h.noteTextWillChange(
    entry: { (d1, key(d1)) }, sel: nil, now: 103.0)
check(r == .deduped && h.undoDepth == 2,
      "same-state feed deduped")
var t = h.performUndo(currentPayload: d2,
                      currentKey: key(d2),
                      currentSel: nil)
check(t != nil && text(t!.payload) == "基线甲",
      "undo1 returns edit1 state")
t = h.performUndo(currentPayload: d1,
                  currentKey: key(d1),
                  currentSel: nil)
check(t != nil && text(t!.payload) == "基线",
      "undo2 returns base state")
check(h.undoDepth == 0 && h.redoDepth == 2,
      "stacks after undos")
t = h.performRedo(currentPayload: d0,
                  currentKey: key(d0),
                  currentSel: nil)
check(t != nil && text(t!.payload) == "基线甲",
      "redo returns edit1 state")
t = h.performRedo(currentPayload: d1,
                  currentKey: key(d1),
                  currentSel: nil)
check(t != nil && text(t!.payload) == "基线甲乙",
      "redo returns edit2 state")

if failures == 0 {
    print("UNDO_PAYLOAD_PASS")
} else {
    print("UNDO_PAYLOAD_FAIL \(failures)")
    exit(1)
}
U137EOF
SWIFTC137=""
for c137 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c137" ] && [ -x "$c137" ]; then
    SWIFTC137="$c137"; break
  fi
done
if [ -n "$SWIFTC137" ] \
   && "$SWIFTC137" -O -o "$U137D/undo_payload_test" \
        "$UNDO" "$U137D/main.swift" 2>"$U137D/err.log" \
   && [ "$("$U137D/undo_payload_test" 2>/dev/null)" = "UNDO_PAYLOAD_PASS" ]; then
  ok "UR137-1 载荷完整性表驱动全过（两编辑条目载荷/键互异 + 往返逐值回读 + 同态去重）"
else
  bad "UR137-1 载荷完整性表驱动失败（swiftc=$SWIFTC137，详见编译/运行输出）"
  sed 's/^/    UR137-1: /' "$U137D/err.log" | head -5
  "$U137D/undo_payload_test" 2>/dev/null | sed 's/^/    UR137-1: /' | head -5
fi
rm -rf "$U137D"
# UR137-2/3 契约普查：模型快照/规范键与表驱动同式（snapshot 经 flushedNode 派生 doc、snapshotKey =
# JSONSerialization sortedKeys、馈入惰性工厂同式）；馈入落栈打点两面在位
UR137OUT=$(python3 - "$EMODELALL" "$UITESTALL" <<'PYEOF'
import sys
emodel = open(sys.argv[1], encoding="utf-8").read()
uitest = open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
snap = seg(emodel, "func snapshot()",
           "func snapshotKey")
if "flushedNode()" not in snap:
    problems.append("UR137-2 snapshot doc not flushed")
skey = seg(emodel, "func snapshotKey",
           "private func restoreSelection")
if "JSONSerialization" not in skey \
        or "sortedKeys" not in skey:
    problems.append("UR137-2 snapshotKey drift")
if "return (s, snapshotKey(s))" not in emodel:
    problems.append("UR137-2 feed entry factory drift")
if emodel.count('"EDIT undo feed push depth="') != 2:
    problems.append("UR137-2 feed push diag faces != 2")
scn = seg(uitest, "enum UITestScenarioUndoRedo",
          "enum UITestScenario")
for name in ("no_record_on_focus",
             "no_phantom_records"):
    if name not in scn:
        problems.append("UR137-3 scenario assertion missing: "
                        + name)
for name in ("session_anchor_canUndo",
             "barrier_skips_3"):
    if name in scn:
        problems.append("UR137-3 legacy assertion residue: "
                        + name)
if problems:
    print("UR137 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("UR137 OK")
PYEOF
)
if [ "$UR137OUT" = "UR137 OK" ]; then
  ok "UR137-2/3 快照/规范键契约 + 馈入落栈打点 + 场景改判账（旧断言名零残留）"
else
  bad "UR137 契约漂移：$UR137OUT"
fi
echo "[138] 搜索胶囊图标与同面文本同喂一值（fix_search_capsule_glyph_size：0.9.78 装机后用户实报触发面文本仍比图标小；定因 = feat_home_b_tuning 把 Web SVG 的盒边 18/20 当字号喂 SF——SVG 字形主体（圆直径 = 盒 × 16/24）触发 13.3 / 展开 12.0、与汉字字形高同量级（CJK 字形高/字号实测 ≈ 0.92：触发 14 → 12.9 / 展开 15 → 13.8），SF 同字号字形高 ≈ 汉字字形高（SetRow 图标与标题同 f16 同喂为既有同值先例），旧值使触发面字形实高约为文本的 1.43 倍；改判两面图标喂点恒等同面文本喂点，推导全文见 MomentHome 喂点注与 docs/reports/fix_search_capsule_glyph_size.md；组号沿革：[136][137] 已预留他线，本组自 [138] 起编）"
# CP138 口径：锁关系不锁数值——逐面从胶囊本体提取该面文本的工厂出口喂点名，
# 断言图标喂点定义体恰为该名（文本喂点改指时图标必须同行、否则红）；旧 18/20与 HB91-3
# 改锚恒等式互补：HB91 钉定义负对照：图标改回 scaledSize(20) / 改喂
CP138OUT=$(python3 - <<'PYEOF'
import re, sys
problems = []
# 改指（fix_home_scroll_perf）：胶囊随页眉
# 迁 MomentHomeHeader.swift 且为其末位成
# 员，段尾改文件尾；锁值/判据不变。
app = open("MomentHomeHeader.swift", encoding="utf-8").read()
i = app.find("private var searchCapsule")
j = len(app)
seg = app[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("searchCapsule segment missing")
else:
    flat = re.sub(r'\s+', ' ', seg)
    parts = flat.split("Image(systemName: "
                       "Icons.magnifyingglass)")
    if len(parts) - 1 != flat.count(".frame(width: searchIconIn,")             + flat.count(".frame(width: searchIconOut,"):
        problems.append(
            f"capsule magnifier count {len(parts) - 1} != 2")
    else:
        def text_feed(part):
            m = re.search(
                r"FontFactory\.font\(size: "
                r"([A-Za-z0-9_]+), weight: "
                r"\.regular\)", part)
            return m.group(1) if m else None
        def icon_def(name):
            m = re.search(
                r"private var " + name +
                r": CGFloat \{\s*([A-Za-z0-9_]+)\s*\}",
                app)
            return m.group(1) if m else None
        # CP138-1 展开面（键盘胶囊，第二面）：图标喂点 ≡ 字段文本喂点。
        tin = text_feed(parts[2])
        if tin is None:
            problems.append("expanded text feed not found")
        elif icon_def("searchIconIn") != tin:
            problems.append(
                "searchIconIn not identical to expanded text feed %s" % tin)
        # CP138-2 触发面（第一面）：图标喂点 ≡ 触发文本喂点。
        tout = text_feed(parts[1])
        if tout is None:
            problems.append("trigger text feed not found")
        elif tout != "searchIconOut":
            # 改判（2026-12-13）：触发文本直读 searchIconOut 喂点（已含 chromeScale）。
            problems.append(
                "trigger text feed != searchIconOut %s" % tout)
    # CP138-3 旧盒边字面恒零残留。
    if app.count("FontFactory.scaledSize(18, style: .subheadline)") != 0:
        problems.append("capsule icon 18 literal != 0")
    if app.count("FontFactory.scaledSize(20, style: .body)") != 0:
        problems.append("capsule icon 20 literal != 0")
    # CP138-4 两喂点定义各恰一。
    if app.count("private var searchIconIn") != 1:
        problems.append("searchIconIn definition count != 1")
    if app.count("private var searchIconOut") != 1:
        problems.append("searchIconOut definition count != 1")
if problems:
    print("CP138 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CP138 OK")
PYEOF
)
if [ "$CP138OUT" = "CP138 OK" ]; then
  ok "CP138-1 展开面图标喂点≡字段文本喂点；CP138-2 触发面图标喂点≡触发文本喂点；CP138-3 旧 18/20 字面零残留；CP138-4 两喂点定义各恰一"
else
  bad "CP138 搜索胶囊图文同喂关系漂移：$CP138OUT"
fi

echo
echo "[139] 头像长按门禁 + 手势页引导补齐（feat_avatar_longpress_gate，用户 2026-11-30 裁定审计登记项 D-7：标题坞头像换图纳入加图门禁——常态点按不开选图器、长按进编辑态才可换；头像面零引导文案；手势页补头像长按条）"
# AV139-1 门禁分流单点：avatarButton 段内
#  isCardEditing(avatarEditId) 守卫前置于两
#  换图面赋值、gated Diag 在位；换图面赋值
#  全文件计数恒定（选择面 1 = 头像钮、选图
#  行）非可见文案、不属引导文案——判据剔除
#  仍恰红（负对照不变）。
#  头像条在位（图标走 Icons 单源）、序位在
AV139OUT=$(python3 - "$EVIEWALL" "$EMODELALL" "$SETALL" "$ICONS" "$DRAG" "$DRAGLIFT" <<'PYEOF'
import sys, os, json
eview = open(sys.argv[1], encoding="utf-8").read()
emodel = open(sys.argv[2], encoding="utf-8").read()
settings = open(sys.argv[3], encoding="utf-8").read()
icons = open(sys.argv[4], encoding="utf-8").read()
drag = open(sys.argv[5], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
ab = seg(eview, "private var avatarButton",
         "private func titleCapsule")
if not ab:
    problems.append("AV139-1 avatarButton missing")
else:
    gi = ab.find("guard editor.isCardEditing(")
    ai = ab.find("ui.showAvatarChoice = true")
    if gi < 0 or "EditorModel.avatarEditId" not in ab \
            or ai < 0 or gi > ai:
        problems.append("AV139-1 gate guard missing/misordered")
    if "EDIT avatar tap gated" not in ab:
        problems.append("AV139-1 gated diag missing")
    if "editor.avatarTapIsEnterTail()" not in ab \
            or "EDIT avatar tap enter-tail" not in ab:
        problems.append("AV139-2 enter-tail branch missing")
    if "AvatarPressAnchor" not in ab \
            or "avatarLongPressFired()" not in ab \
            or "editor.enterAvatarEdit()" not in ab:
        problems.append("AV139-3 press anchor entry missing")
    if ".onLongPressGesture" in ab:
        problems.append("AV139-3 retired gesture residue")
    # 改判（2026-12-09 大屏批）：头像 72×chromeScale，蓝环半径 36 同乘令牌。
    if "EditStroke(faceRadius: 36 * duo.chromeScale)" not in ab:
        problems.append("AV139-3 edit stroke missing")
    _ice_forms = ["if editor.isCardEditing(",
                  "enabled: !editor.isCardEditing(",
                  "guard editor.isCardEditing("]
    if ab.count("editor.isCardEditing(") != sum(ab.count(x) for x in _ice_forms) \
            + len([ln for ln in ab.splitlines()
                   if ln.strip() == "editor.isCardEditing("]) \
            or any(x not in ab for x in _ice_forms):
        problems.append("AV139-3 predicate reads drift")
    ab_vis = "\n".join(
        ln for ln in ab.splitlines()
        if ".accessibilityLabel(" not in ln
        and ".accessibilityHint(" not in ln)
    if "Lang.t(" in ab_vis or "edit_add_hint" in ab:
        problems.append("AV139-4 hint copy on avatar face")
if eview.count("ui.showAvatarChoice = true") != 1 \
        or eview.count("ui.showAvatarPicker = true") != 2:
    problems.append("AV139-1 picker surface count drift")
if 'static let avatarEditId = "__avatar__"' not in emodel:
    problems.append("AV139-2 sentinel missing")
ea = seg(emodel, "func enterAvatarEdit()",
         "func avatarTapIsEnterTail()")
if "cardEditBlockId = Self.avatarEditId" not in ea \
        or "avatarEditEnteredAt = Date()" not in ea:
    problems.append("AV139-2 enterAvatarEdit drift")
if emodel.count("func isCardEditing(") != 1:
    problems.append("AV139-2 predicate not single")
ex = seg(emodel, "func exitCardEdit(via: String)",
         "// 图库选图")
if "id == Self.avatarEditId" not in ex \
        or "avatarEditEnteredAt = nil" not in ex:
    problems.append("AV139-2 exit clear missing")
# 改判（第五合流，任务34）：拾起时长源迁 DragLift.pressDuration 令牌单点
# （MomentDragLift.swift），锁令牌值 + 引擎消费腿，0.48 同值判据不变。
lift = open(sys.argv[6], encoding="utf-8").read()
if "pressDuration: TimeInterval = 0.48" not in lift \
        or "DragLift.pressDuration" not in drag:
    problems.append("AV139-3 drag duration source drift")
gv = settings
ia = gv.find('"gestures.avatar_name"')
il = gv.find('"gestures.longpress_name"')
is_ = gv.find('"gestures.slash_name"')
if ia < 0 or '"gestures.avatar_desc"' not in gv \
        or "Icons.personCropCircle" not in gv:
    problems.append("AV139-5 gestures avatar row missing")
elif not (il >= 0 and is_ >= 0 and il < ia < is_):
    problems.append("AV139-5 row order drift")
if 'static let personCropCircle = "person.crop.circle"' \
        not in icons:
    problems.append("AV139-5 icon source missing")
langdir = os.path.join(os.getcwd(), "..", "..",
                       "web", "lang")
counts = []
for name in ("zh-CN", "zh-TW", "en-US", "ja-JP",
             "ko-KR"):
    try:
        pack = json.load(open(os.path.join(
            langdir, name + ".json"), encoding="utf-8"))
    except Exception:
        problems.append("AV139-6 lang unreadable " + name)
        continue
    counts.append(len(pack))
    for k in ("gestures.avatar_name",
              "gestures.avatar_desc"):
        if not pack.get(k):
            problems.append("AV139-6 key missing "
                            + name + " " + k)
if len(set(counts)) > 1:
    problems.append("AV139-6 key count mismatch")
if problems:
    print("AV139 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AV139 OK")
PYEOF
)
if [ "$AV139OUT" = "AV139 OK" ]; then
  ok "AV139-1..6 头像门禁分流单点 + 状态机同点/收尾时戳 + 长按 0.48 同值/蓝环 + 头像面零文案 + 手势页头像条序位 + 五语 parity"
else
  bad "AV139 头像门禁机制漂移：$AV139OUT"
fi
echo "[140] 天气状况/城市名进语言包（feat_weather_i18n，审计 G-5 落地；组号沿革：[136]–[139] 为在飞线预留，本组自 [140] 起编）"
# WI140-1：skycon→状况键映射表单源（A6 下沉：
#  core weather::caiyun_condition_key 与规范表
#  全等 22 码 → 20 键，双端本地表零残留、解析
#  接线在位）。
# WI140-2：五语包 weather.cond.* 20 键齐备、无
WI140OUT=$(python3 - "$WEATHER" "$HOMEALL" ../../web/src/weather.rs "$LANGDIR" ../../../crates/core/src/weather.rs <<'PYEOF'
import sys, re, json
weather = open(sys.argv[1], encoding="utf-8").read()
home = open(sys.argv[2], encoding="utf-8").read()
rust = open(sys.argv[3], encoding="utf-8").read()
langdir = sys.argv[4]
core_weather = open(sys.argv[5], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

CANON = {
    "CLEAR_DAY": "weather.cond.clear",
    "CLEAR_NIGHT": "weather.cond.clear",
    "PARTLY_CLOUDY_DAY": "weather.cond.partly_cloudy",
    "PARTLY_CLOUDY_NIGHT": "weather.cond.partly_cloudy",
    "CLOUDY": "weather.cond.cloudy",
    "LIGHT_RAIN": "weather.cond.light_rain",
    "MODERATE_RAIN": "weather.cond.moderate_rain",
    "HEAVY_RAIN": "weather.cond.heavy_rain",
    "STORM_RAIN": "weather.cond.storm_rain",
    "THUNDER_SHOWER": "weather.cond.thunder_shower",
    "SLEET": "weather.cond.sleet",
    "LIGHT_SNOW": "weather.cond.light_snow",
    "MODERATE_SNOW": "weather.cond.moderate_snow",
    "HEAVY_SNOW": "weather.cond.heavy_snow",
    "STORM_SNOW": "weather.cond.storm_snow",
    "HAIL": "weather.cond.hail",
    "LIGHT_HAZE": "weather.cond.light_haze",
    "MODERATE_HAZE": "weather.cond.moderate_haze",
    "HEAVY_HAZE": "weather.cond.heavy_haze",
    "FOG": "weather.cond.fog",
    "DUST": "weather.cond.dust",
    "WIND": "weather.cond.wind",
}
rs = {}
for line in seg(core_weather, "pub fn caiyun_condition_key").splitlines():
    m = re.search(r'^(.+?)\s*=>\s*"(weather\.cond\.[a-z_]+)",?$',
                  line.strip())
    if m:
        for code in re.findall(r'"([A-Z_]+)"', m.group(1)):
            rs[code] = m.group(2)
if rs != CANON:
    problems.append("WI140-1 core caiyun_condition_key table mismatch")
# A6 下沉负对照：双端本地纯表/解析定义零残留，
# 接线单点在位（回潮任一本地副本即红）。
for tok in ["func condKey", "func cityToCn",
            "func composeCity"]:
    if tok in weather:
        problems.append(
            "WI140-1 swift local weather copy residue: " + tok)
for tok in ["weatherParseCaiyun", "weatherCityToCn",
            "weatherParseQweatherNow",
            "weatherParseQweatherGeo",
            "weatherParseIpapi",
            "weatherQweatherLang"]:
    if tok not in weather:
        problems.append(
            "WI140-1 swift core weather wiring missing: " + tok)
for tok in ["fn caiyun_condition_key", "fn to_cn",
            "fn qweather_lang", "fn compose_city",
            "fn parse_caiyun"]:
    if tok in rust:
        problems.append(
            "WI140-1 web local weather copy residue: " + tok)
for tok in ["moment_core::weather::parse_caiyun",
            "moment_core::weather::parse_qweather_now",
            "moment_core::weather::parse_qweather_geo",
            "moment_core::weather::parse_ipapi",
            "moment_core::weather::city_to_cn",
            "moment_core::weather::qweather_lang"]:
    if tok not in rust:
        problems.append(
            "WI140-1 web core weather wiring missing: " + tok)

ZH = {
    "weather.cond.clear": "晴",
    "weather.cond.partly_cloudy": "多云",
    "weather.cond.cloudy": "阴",
    "weather.cond.light_rain": "小雨",
    "weather.cond.moderate_rain": "中雨",
    "weather.cond.heavy_rain": "大雨",
    "weather.cond.storm_rain": "暴雨",
    "weather.cond.thunder_shower": "雷阵雨",
    "weather.cond.sleet": "雨夹雪",
    "weather.cond.light_snow": "小雪",
    "weather.cond.moderate_snow": "中雪",
    "weather.cond.heavy_snow": "大雪",
    "weather.cond.storm_snow": "暴雪",
    "weather.cond.hail": "冰雹",
    "weather.cond.light_haze": "薄雾",
    "weather.cond.moderate_haze": "中度雾",
    "weather.cond.heavy_haze": "浓雾",
    "weather.cond.fog": "雾",
    "weather.cond.dust": "沙尘",
    "weather.cond.wind": "大风",
}
ZHT = {
    "weather.cond.clear": "晴",
    "weather.cond.partly_cloudy": "多雲",
    "weather.cond.cloudy": "陰",
    "weather.cond.light_rain": "小雨",
    "weather.cond.moderate_rain": "中雨",
    "weather.cond.heavy_rain": "大雨",
    "weather.cond.storm_rain": "暴雨",
    "weather.cond.thunder_shower": "雷陣雨",
    "weather.cond.sleet": "雨夾雪",
    "weather.cond.light_snow": "小雪",
    "weather.cond.moderate_snow": "中雪",
    "weather.cond.heavy_snow": "大雪",
    "weather.cond.storm_snow": "暴雪",
    "weather.cond.hail": "冰雹",
    "weather.cond.light_haze": "薄霧",
    "weather.cond.moderate_haze": "中度霧",
    "weather.cond.heavy_haze": "濃霧",
    "weather.cond.fog": "霧",
    "weather.cond.dust": "沙塵",
    "weather.cond.wind": "大風",
}
KEYS = sorted(set(CANON.values()))
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    with open(f"{langdir}/{c}.json", encoding="utf-8") as f:
        pack = json.load(f)
    for k in KEYS:
        v = pack.get(k)
        if not v or "{" in v or "}" in v:
            problems.append(f"WI140-2 {c} {k} missing/placeholder")
    anchor = ZH if c == "zh-CN" else ZHT if c == "zh-TW" else {}
    for k, want in anchor.items():
        if pack.get(k) != want:
            problems.append(f"WI140-2 {c} {k} value drift")

if "caiyunCondition" in weather:
    problems.append("WI140-3 caiyunCondition residue")
# 旧状况词不得再以字符串字面量出现于天气文件
# （城名表已迁 core、不含状况词；插值串使泛字
# 面量配对扫描不可靠，故按词面精确查；全量
# CJK 字面量归类另由 I5 门守恒）。
for w in ZH.values():
    if f'"{w}"' in weather:
        problems.append(
            "WI140-3 legacy condition literal: " + w)
        break

flat = re.sub(r"\s+", "", weather)
if weather.count("&lang=\\(Self.qweatherLang())") != 2:
    problems.append("WI140-4 qweather lang param != 2 sites")
if "identifier:LangStore.shared.code" not in flat:
    problems.append("WI140-4 geocoder locale not from LangStore")
if 'identifier: "zh_CN"' in weather:
    problems.append("WI140-4 zh_CN locale residue")
if "weatherParseQweatherGeo(" not in flat:
    problems.append("WI140-4 geo parse/compose wiring missing")
if '.hasPrefix("zh")' not in flat:
    problems.append("WI140-4 cityToCn zh gate missing")

wc = re.sub(r"\s+", "", seg(weather, "func writeCache"))
rc = re.sub(r"\s+", "", seg(weather, "func readCache"))
if '"v":2' not in wc or '"lang":LangStore.shared.code' not in wc:
    problems.append("WI140-5 writeCache v2/lang missing")
if '(obj["v"]as?Int)==2' not in rc:
    problems.append("WI140-5 readCache v guard missing")
if 'condKey:obj["condKey"]as?String' not in rc:
    problems.append("WI140-5 readCache condKey missing")
if "var displayText" not in weather:
    problems.append("WI140-5 displayText missing")
if home.count("w.displayText") != 2 or "[w.city, w.text]" in home:
    problems.append("WI140-5 home render not on displayText")

if problems:
    print("WI140 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("WI140 OK")
PYEOF
)
if [ "$WI140OUT" = "WI140 OK" ]; then
  ok "WI140-1..5 skycon→状况键 core 单源表 + 双端本地副本零残留/解析接线 + 五语键齐备/zh 值锚 + 状况中文零残留 + 和风 lang/地理编码取数接线 + 缓存 v2 语言守卫 + 首页 displayText 呈现"
else
  bad "WI140 天气本地化机制漂移：$WI140OUT"
fi
echo "[141] 单删闪退根治（fix_single_delete_crash：行集派生单源 + List 单点平铺渲染 + 提交点耐久行 + 行删除呈现同步景）"
# SD141-1 派生核心在位与纯度：纯 Foundation（无 UI 框架导入），三函数 + 行阵类型齐。
if census @f "$HROWSF" 'enum HomeRows' P 'static func fold(' P 'static func cardRows(' P \
   'static func listRows(' P 'enum HomeListRow' P 'import SwiftUI\|import UIKit' A && [ -f "$HROWSF" ]; then
  ok "SD141-1 行集派生核心在位（纯 Foundation、fold/cardRows/listRows 三函数 + HomeListRow）"
else
  bad "SD141-1 派生核心缺件或纯度漂移"
fi
# SD141-2 List 单点平铺渲染：单一 ForEach(listRows)；旧 sublist 构造退役零残留；
# 网格子列全显 ForEach(memos)（2026-12-22 网格不折叠改判，ForEach(shown) 退役）。
if census @f "$HOMEALL" 'ForEach(listRows)' P 'func listRowView(' P 'private func sublist(' A \
   'ForEach(shown)' A 'ForEach(memos)' =1; then
  ok "SD141-2 List 单一 ForEach(listRows) 平铺渲染（sublist 退役、网格子列全显）"
else
  bad "SD141-2 List 渲染形态漂移（sublist=$(grep -c 'private func sublist(' "$HOMEALL") foreachShown=$(grep -c 'ForEach(shown)' "$HOMEALL"))"
fi
# SD141-3 同源消费：shownRows 经 cardRows（folding 认形态）、listRows 经 listRows、
# foldedSublists 委托 fold——行集/注册/网格三方同源一份派生。
if census @f "$HOMEALL" 'HomeRows.cardRows(' P 'HomeRows.listRows(' P 'HomeRows.fold(' P \
   'folding: !nav.homeWide' P; then
  ok "SD141-3 行集同源消费（cardRows folding 分流/listRows/fold 委托在位）"
else
  bad "SD141-3 行集派生同源漂移"
fi
# SD141-4 派生形态学表驱动（宿主 swiftc 实跑）：折叠规则/折叠首卡删除升位/组消失/间隔行规则/结构行序
# /展开提示/行阵与卡集同段/身份唯一——删除形态学在派生层钉死。
SD141D=$(mktemp -d)
cat > "$SD141D/main.swift" <<'SDEOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func ids(_ rows: [HomeListRow]) -> [String] { rows.map { $0.id } }
// fold 规则：≤2 不折、3 未展开折（显 1）、
// 3 展开全显、0 恒空。
let gFoldCount = 3
check(HomeRows.fold(total: 2, expanded: false).shown == 2
      && !HomeRows.fold(total: 2, expanded: false).folded, "fold2")
check(HomeRows.fold(total: 3, expanded: false).shown == 1
      && HomeRows.fold(total: 3, expanded: false).folded, "fold3")
let foldTotal = gFoldCount
check(HomeRows.fold(total: foldTotal, expanded: true).shown == foldTotal
      && !HomeRows.fold(total: 3, expanded: true).folded, "fold3x")
check(HomeRows.fold(total: 0, expanded: false).shown == 0, "fold0")
// 折叠文子列 [a,b,c]：只显首卡 a + 展开提示(3)。
let gFold = [HomeGroupShape(id: "today", imageIds: [], textIds: ["a", "b", "c"])]
let cards1 = HomeRows.cardRows(groups: gFold, expandedKeys: [], folding: true)
check(cards1.count == 1 && cards1[0].memoId == "a", "folded_shows_first")
if case .card(_, _, _, .expand(let n)) = cards1[0] {
    check(n == gFold[0].textIds.count, "expand_count")
} else { check(false, "expand_count") }
// 删首卡升位：余 [b,c]（≤2 不折）全显、无提示。
let gPromo = [HomeGroupShape(id: "today", imageIds: [], textIds: ["b", "c"])]
let cards2 = HomeRows.cardRows(groups: gPromo, expandedKeys: [], folding: true)
check(cards2.map { $0.memoId } == ["b", "c"], "promotion_set")
check(cards2.allSatisfy {
    if case .card(_, _, _, .none) = $0 { return true }
    return false
}, "promotion_no_hint")
// 展开态 [a,b,c]：全显、末卡收起提示、首卡无提示。
let cards3 = HomeRows.cardRows(groups: gFold, expandedKeys: ["today-txt"], folding: true)
check(cards3.map { $0.memoId } == ["a", "b", "c"], "expanded_set")
if case .card(_, _, _, .collapse) = cards3[2] {} else {
    check(false, "collapse_on_last")
}
if case .card(_, _, _, .none) = cards3[0] {} else {
    check(false, "first_no_hint")
}
// 组消失：单篇组删后行阵无组头/卡行（空态
// 旗开时只余结构行）。
let flagsEmpty = HomeListFlags(isReadOnly: false, hasNotice: false,
    showNewCard: true, hasVisible: false, showEmpty: true)
check(ids(HomeRows.listRows(groups: [], expandedKeys: [], flags: flagsEmpty))
      == ["row:top", "row:new", "row:empty"], "group_gone")
// 间隔行规则：图/文皆非空才在；纯文组无间隔。
let gMix = [HomeGroupShape(id: "g1", imageIds: ["i1"], textIds: ["t1"])]
let flagsFull = HomeListFlags(isReadOnly: true, hasNotice: true,
    showNewCard: true, hasVisible: true, showEmpty: false)
check(ids(HomeRows.listRows(groups: gMix, expandedKeys: [], flags: flagsFull))
      == ["row:top", "row:banner", "row:notice", "row:new",
          "row:gh:g1", "row:card:i1", "row:div:g1", "row:card:t1",
          "row:bottom"], "structure_order")
let gTxt = [HomeGroupShape(id: "g1", imageIds: [], textIds: ["t1"])]
check(!ids(HomeRows.listRows(groups: gTxt, expandedKeys: [], flags: flagsFull))
      .contains("row:div:g1"), "no_divider_textonly")
// 行阵卡段 == cardRows（同源）：多组混合集。
let gMulti = [
    HomeGroupShape(id: "pinned", imageIds: ["p1"], textIds: []),
    HomeGroupShape(id: "today", imageIds: ["i1", "i2"], textIds: ["a", "b", "c"]),
    HomeGroupShape(id: "week", imageIds: [], textIds: ["w1"]),
]
let listAll = HomeRows.listRows(groups: gMulti, expandedKeys: [], flags: flagsFull)
let cardSeg = listAll.filter { $0.memoId != nil }
check(cardSeg == HomeRows.cardRows(groups: gMulti, expandedKeys: [], folding: true),
      "list_card_segment_equals_cardrows")
// 网格不折叠（2026-12-22 裁定）：folding=false 时未展开子列全显、无提示，
// expandedKeys 在场与否同集（负对照：同输入 folding=true 只显首卡，见 cards1）。
let gridCards = HomeRows.cardRows(groups: gFold, expandedKeys: [], folding: false)
check(gridCards.map { $0.memoId } == ["a", "b", "c"], "grid_nofold_all_shown")
check(gridCards.allSatisfy {
    if case .card(_, _, _, .none) = $0 { return true }
    return false
}, "grid_nofold_no_hint")
check(HomeRows.cardRows(groups: gMulti, expandedKeys: [], folding: false)
      .map { $0.memoId } == ["p1", "i1", "i2", "a", "b", "c", "w1"],
      "grid_nofold_multi_all_shown")
check(HomeRows.cardRows(groups: gFold, expandedKeys: ["today-txt"], folding: false)
      == gridCards, "grid_nofold_expanded_keys_irrelevant")
// 身份唯一：全阵 id 无重复。
check(Set(ids(listAll)).count == ids(listAll).count, "ids_unique")
if failures == 0 { print("HOME_ROWS_PASS") }
else { print("HOME_ROWS_FAIL \(failures)") }
SDEOF
SWIFTC141=""
for c141 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c141" ] && [ -x "$c141" ]; then
    SWIFTC141="$c141"; break
  fi
done
if [ -n "$SWIFTC141" ] \
   && "$SWIFTC141" -O -o "$SD141D/hr_test" \
        "$HROWSF" "$SD141D/main.swift" 2>"$SD141D/err.log" \
   && [ "$("$SD141D/hr_test" 2>/dev/null)" = "HOME_ROWS_PASS" ]; then
  ok "SD141-4 派生形态学表驱动全过（列表折叠/网格全显/升位/组消失/间隔/行序/同源/唯一）"
else
  bad "SD141-4 派生形态学表驱动失败（swiftc=$SWIFTC141）"
  sed 's/^/    SD141-4: /' "$SD141D/err.log" | head -5
  "$SD141D/hr_test" 2>/dev/null | sed 's/^/    SD141-4: /' | head -5
fi
rm -rf "$SD141D"
# SD141-5 构建接线：新文件 69 遍 + homerows.o 两处 + primary 在位。
# SD141-5 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# SD141-6 提交点耐久行：softRemove 段内「软删提交」行在全部模型变更落定之后、同段 flushNow 恰
# 2（变更前意图/落盘 +提交点）。改判（0.9.81 合流）：原锚点presentUndoToast（toast 呈现），
# 判据意函数：用户路径两落点（核心落盘 + 提交presentUndoToast 的先后判据不变。flushNow 3→5；
# 提交行先后判据不变。
SD141SEG=$(awk '/func softRemove/,/func restorePendingDeletion/' MomentLibraryDeletion.swift)
SD141FUNCS=(softRemove stagePendingDeletion softRemoveBatch restoreUndoToastGroup removeSilently)
if census @e SD141SEG "$SD141SEG" '软删提交 id=' P \
   && [ "$(cntT 'flushNow()' "$SD141SEG")" -eq "${#SD141FUNCS[@]}" ] \
   && [ "$(echo "$SD141SEG" | grep -n 'presentUndoToast(id: item.id)' | cut -d: -f1)" -lt "$(echo "$SD141SEG" | grep -n '软删提交 id=' | cut -d: -f1)" ]; then
  ok "SD141-6 软删提交点耐久行（变更落定后记行 + 段内 flushNow ×5（用户两落点 + 批量提交点 + 整组恢复落点 + 静默通道落点）、死亡窗二分）"
else
  bad "SD141-6 提交点耐久行漂移"
fi
# SD141-7 行删除呈现同步景在位：目录 def +景体 + 核心断言名（注册对账/计数对账）。
if census @f "$UITESTALL" 'name: "home_row_delete_sync"' P 'enum UITestScenarioHomeRowDelete' P \
   '"registry_reconciled"' P '"counts_reconciled"' P; then
  ok "SD141-7 单删呈现同步景在位（home_row_delete_sync + 注册/计数对账断言）"
else
  bad "SD141-7 呈现同步景缺件"
fi

# ── [154] undo 步 7 前提裁定（fix_undo_step7_
# adjudicate）：0.9.80 装机步 7 两红定界为场景前提缺陷——「文末键入」的落点不在
# requestFocus完成判据内（其契约只覆盖 editingBlockId）、场[154] US154，锁值/判据一字不动。
US154SEG=$(awk '/static func viewSyncStep/,/static func clampStep/' "$UITESTALL")
US154RF=$(awk '/static func requestFocus/,/static func resignFocus/' "$UITESTALL")
# US154-1 前提断言在位：步 7 段内含键入前选区回读断言名。
if census @e US154SEG "$US154SEG" '"caret_at_end_before_type"' P; then
  ok "US154-1 步 7 前提断言在位（caret_at_end_before_type）"
else
  bad "US154-1 步 7 前提断言缺失"
fi
# US154-2 落点次序：显式落文末（selectedRange直置）→ 前提断言 → 委托链键入，段内行序恒定。
US154P=$(echo "$US154SEG" | grep -n 'tv.selectedRange = NSRange(' | head -1 | cut -d: -f1)
US154A=$(echo "$US154SEG" | grep -n '"caret_at_end_before_type"' | head -1 | cut -d: -f1)
US154T=$(echo "$US154SEG" | grep -n 'typeViaDelegateChain(tv, "庚")' | head -1 | cut -d: -f1)
if [ -n "$US154P" ] && [ -n "$US154A" ] && [ -n "$US154T" ] \
   && [ "$US154P" -lt "$US154A" ] && [ "$US154A" -lt "$US154T" ]; then
  ok "US154-2 步 7 落点次序（显式落文末 → 回读断言 → 键入）"
else
  bad "US154-2 步 7 落点次序漂移（place=$US154P assert=$US154A type=$US154T）"
fi
# US154-3 原判据一字不放宽：期望式两条与 wantCaret单点声明恒在（real_path 期望 = baseText+庚、
# caret_restored 期望 = wantCaret+0）。
if census @e US154SEG "$US154SEG" 'let typedText = baseText + "庚"' P 'liveAfterType?.text == typedText' P \
   'now?.selectedRange.location' P '== wantCaret' P 'let wantCaret' =1; then
  ok "US154-3 步 7 原判据不放宽（期望式两条 + wantCaret 单点）"
else
  bad "US154-3 步 7 原判据漂移"
fi
# US154-4 共享 helper 契约不动：requestFocus 完成判据仍只认 editingBlockId、段内无
# selectedRange（前提不塞共享面、不扰选区/幻影两步）。
if census @e US154RF "$US154RF" 'ed.editingBlockId == blockId' P 'selectedRange' A; then
  ok "US154-4 requestFocus 契约不动（判据只认 editingBlockId、无落点面）"
else
  bad "US154-4 requestFocus 契约漂移"
fi

# ── [155] 重做选区记录传递（fix_undo_step7_
# adjudicate 应用侧根治）：旧形态重做条目 sel只靠撤销时刻实时抓取、无抓取即 nil 走兜底@0（真机：
# 重做后光标落开头）。根治 = 条目
UR155D=$(mktemp -d)
cat > "$UR155D/main.swift" <<'UREOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func sel(_ loc: Int, _ len: Int = 0) -> UndoSel {
    UndoSel(blockId: "A", location: loc, length: len)
}
// 单键：无实时选区往返，落点全由记录决定。
var h = UndoHistoryCore<String>()
_ = h.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
let u1 = h.performUndo(currentPayload: "S1",
                       currentKey: "S1",
                       currentSel: nil)
check(u1?.sel == sel(6), "undo_target_pre_sel")
let r1 = h.performRedo(currentPayload: "S0",
                       currentKey: "S0",
                       currentSel: nil)
check(r1?.payload == "S1", "redo_target_payload")
check(r1?.sel == sel(7), "redo_sel_from_record")
// 爆发：selAfter 随末键刷新，重做落爆发末位。
var hb = UndoHistoryCore<String>()
let f1 = hb.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
check(f1 == .pushed, "burst_first_pushed")
let f2 = hb.noteTextWillChange(
    entry: { ("Sx", "Sx") },
    sel: sel(7), selAfter: sel(8), now: 0.3)
check(f2 == .withinBurst, "burst_second_merged")
_ = hb.performUndo(currentPayload: "S2",
                   currentKey: "S2", currentSel: nil)
let rb = hb.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(rb?.sel == sel(8), "burst_redo_sel_last_key")
// 往返对称：再撤销回编辑前、再重做回编辑后。
var h3 = UndoHistoryCore<String>()
_ = h3.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
_ = h3.performUndo(currentPayload: "S1",
                   currentKey: "S1", currentSel: nil)
_ = h3.performRedo(currentPayload: "S0",
                   currentKey: "S0", currentSel: nil)
let u3 = h3.performUndo(currentPayload: "S1",
                        currentKey: "S1",
                        currentSel: nil)
check(u3?.sel == sel(6), "roundtrip_undo_sel")
let r3 = h3.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r3?.sel == sel(7), "roundtrip_redo_sel")
// 负对照：无记录 + 无抓取 → sel 恒 nil（降级
// 只在真不可映射时发生，核心不伪造落点）。
var h4 = UndoHistoryCore<String>()
_ = h4.recordOpBoundary(payload: "S0", key: "S0",
                        sel: sel(2))
_ = h4.performUndo(currentPayload: "S1",
                   currentKey: "S1", currentSel: nil)
let r4 = h4.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r4?.sel == nil, "unrecorded_redo_sel_nil")
// 无记录时实时抓取兜底仍在（旧行为不回退）。
var h5 = UndoHistoryCore<String>()
_ = h5.recordOpBoundary(payload: "S0", key: "S0",
                        sel: sel(2))
_ = h5.performUndo(currentPayload: "S1",
                   currentKey: "S1",
                   currentSel: sel(5))
let r5 = h5.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r5?.sel == sel(5), "live_capture_fallback")
// 去重刷新：sel/selAfter 同步刷新栈顶守卫。
var h6 = UndoHistoryCore<String>()
_ = h6.recordOpBoundary(payload: "S0", key: "S0",
                        sel: sel(0))
let f6 = h6.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
check(f6 == .deduped, "dedup_feed")
let u6 = h6.performUndo(currentPayload: "S1",
                        currentKey: "S1",
                        currentSel: nil)
check(u6?.sel == sel(6), "dedup_sel_refreshed")
let r6 = h6.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r6?.sel == sel(7), "dedup_selafter_refreshed")
if failures == 0 { print("REDO_SEL_PASS") }
else { print("REDO_SEL_FAIL \(failures)") }
UREOF
SWIFTC151=""
for c151 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c151" ] && [ -x "$c151" ]; then
    SWIFTC151="$c151"; break
  fi
done
if [ -n "$SWIFTC151" ] \
   && "$SWIFTC151" -O -o "$UR155D/rs_test" \
        "$UNDO" "$UR155D/main.swift" 2>"$UR155D/err.log" \
   && [ "$("$UR155D/rs_test" 2>/dev/null)" = "REDO_SEL_PASS" ]; then
  ok "UR155-1 重做选区记录传递表驱动全过（单键/爆发末位/往返对称/负对照 nil/抓取兜底/去重刷新）"
else
  bad "UR155-1 记录传递表驱动失败（swiftc=$SWIFTC151）"
  sed 's/^/    UR155-1: /' "$UR155D/err.log" | head -5
  "$UR155D/rs_test" 2>/dev/null | sed 's/^/    UR155-1: /' | head -5
fi
rm -rf "$UR155D"
# UR155-2 模型接线：文本馈入恒传 selAfter（替换起点 + 插入字符数，字符口径）。
UR155SEG=$(awk '/func noteTextWillChange\(blockId/,/func syncHistoryFlags/' "$EMODELALL")
if census @e UR155SEG "$UR155SEG" 'selAfter: UndoSel(' P 'location: loc + replacement.count' P; then
  ok "UR155-2 文本馈入 selAfter 接线（loc + replacement.count）"
else
  bad "UR155-2 文本馈入 selAfter 接线漂移"
fi
# UR155-3 核心传递点：performUndo 取 selAfter/转存 selBefore、performRedo 镜像。
# 沿革改判（fix_redo_caret_real_path，2026-11-30）：performUndo 的 sel 取值次序重构为判据不变。
UR155PU=$(awk '/mutating func performUndo/,/mutating func performRedo/' "$UNDO")
UR155PR=$(awk '/mutating func performRedo/,/^}/' "$UNDO")
if census @e UR155PU "$UR155PU" 'sel: derivedAfter' P '?? target.selAfter' P 'selBefore: target.sel' P @e \
   UR155PR "$UR155PR" 'sel: target.selBefore' P 'selAfter: target.sel' P; then
  ok "UR155-3 步进选区记录传递点（undo 派生→selAfter+转存 selBefore、redo 镜像）"
else
  bad "UR155-3 步进选区记录传递点漂移"
fi
# UR155-4 恢复面兜底形态不变：restoreSelection仍以「sel 在位且单元可映射」为映射门、余者才走
# @0(fallback)（降级面不扩不缩）。
UR155RS=$(awk '/private func restoreSelection/,/func undo\(\)/' "$EMODELALL")
if census @e UR155RS "$UR155RS" 'if let sel, let unit = textUnit(id: sel.blockId)' P '@0(fallback)' P; then
  ok "UR155-4 选区恢复映射门不变（可映射才落点、余者兜底）"
else
  bad "UR155-4 选区恢复映射门漂移"
fi

echo

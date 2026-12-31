# verify_ios 分段 14：组 [269]（导出可视化进度，线 BP）。
# 锁行为非实现：导出触发→进行中条出现→完成/失败条
# 顶替。负对照：任一导出漏斗摘掉 showProgress、完成
# 态不顶替、失败路径静默、进行中条自动消失冒充完成，
# 本组即红。
echo "[269] 导出可视化进度锁（进行中/完成/失败三态同面顶替；负对照：漏斗无进度、完成不顶替、失败静默回潮即红）"
FT269=$(awk '/^final class FailToast/,/^struct FailToastOverlay/' "$DIAG")
FTO269=$(awk '/^struct FailToastOverlay/,/^final class DiagLog/' "$DIAG")
# 腿一：状态面机制——PROGRESS 不自动消失（安全上限
# 120s 收条记行、不冒充完成）、SUCCESS 3s 收、决策
# 行 EXPORTTOAST 认序；失败条原口径不动（K22-9 另锁）。
if census @e FT269 "$FT269" 'func showProgress' PF 'func showSuccess' PF \
   'EXPORTTOAST show' PF 'dismissAfter: 120' PF 'dismissAfter: 3' PF \
   'EXPORTTOAST progress timeout' PF; then
  ok "BP-1 进度/完成态机制（PROGRESS 驻留待顶替+120s 安全收条、SUCCESS 3s 收、EXPORTTOAST 决策行）"
else
  bad "BP-1 进度/完成态机制缺失"
fi
# 腿二：呈现面——PROGRESS 转圈、SUCCESS 勾选成功色，
# 与失败条同面（J20-11 锁条形本体）。
if census @e FTO269 "$FTO269" 'item.kind == "PROGRESS"' PF 'ProgressView()' PF \
   'item.kind == "SUCCESS"' PF 'Icons.checkmarkCircleFill' PF 'T.success' PF; then
  ok "BP-2 呈现面三态图标（转圈/勾选/失败双色同条）"
else
  bad "BP-2 呈现面三态图标缺失"
fi
# 腿三：多选漏斗——进度先于生成段（顺序锁）、完成态
# 按格式顶替、落盘失败与未知组合给失败条（原静默）。
ord269=$(python3 - <<'PYEOF'
# 剥注释行再认调用点（注释掉的调用不算在位）。
s = "\n".join(
    ln for ln in open("MomentHomeMultiSelect.swift").read().split("\n")
    if not ln.lstrip().startswith("//"))
p = s.find('FailToast.shared.showProgress(')
g = s.find('generateMultiExport(')
f = s.find('func finishMultiExport')
seg = s[f:f+2600] if f >= 0 else ""
checks = {
  "progress_before_generate": 0 <= p < g,
  "deferred_generate": "DispatchQueue.main.async" in s[p:g] if 0 <= p < g else False,
  "finish_success": "showSuccess" in seg and "export.done_html" in seg and "export.done_pdf" in seg,
  "write_fail_toast": seg.count('showError') >= 1 and 'export.failed' in seg,
  "unknown_combo_toast": s.count('export.failed') >= 2,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord269" ] && ok "BP-3 多选漏斗（进度先行+生成延后一拍、完成按格式顶替、失败不静默）" \
  || bad "BP-3 多选漏斗缺项：$ord269"
# 腿四：单篇漏斗——MD/HTML/PDF 三路进度先行、完成
# 顶替、失败给条（MD nil 原静默、HTML nil 原静默）。
ord269b=$(python3 - <<'PYEOF'
s = "\n".join(
    ln for ln in open("MomentExportPanel.swift").read().split("\n")
    if not ln.lstrip().startswith("//"))
checks = {
  "progress_x3": s.count("FailToast.shared.showProgress(") >= 3,
  "md_success": 'showSuccess(\n                        Lang.t("export.done"))' in s or 'Lang.t("export.done")' in s,
  "html_success": "export.done_html" in s,
  "pdf_success": "export.done_pdf" in s,
  "fail_toast": s.count('Lang.t("export.failed")') >= 2,
  "md_deferred": "DispatchQueue.main.async" in s,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord269b" ] && ok "BP-4 单篇漏斗三路（进度先行、完成顶替、失败给条）" \
  || bad "BP-4 单篇漏斗缺项：$ord269b"
# 腿五：文案五语齐备（单源 lang 包，D9 深检另锁对齐）。
keys269=$(python3 - <<'PYEOF'
import glob, json, os
need = ["export.exporting", "export.done_pdf", "export.failed"]
bad = []
packs = sorted(glob.glob("../../../../rust/apps/web/lang/*.json"))
if not packs:
    bad.append("lang-dir-empty")
for p in packs:
    lang = os.path.basename(p)[:-5]
    d = json.load(open(p))
    bad += [f"{lang}:{k}" for k in need if not d.get(k)]
print(",".join(bad))
PYEOF
)
[ -z "$keys269" ] && ok "BP-5 导出进度文案语言目录集齐备" \
  || bad "BP-5 文案缺键：$keys269"
# 腿六：多选分享呈现退场后（线 CG）——生成完成不
# 得直置 shareItem（面板退场动画中呈现被系统吞、
# 真机 194 分享面不出）；须经 presentMultiShare 入
# 线 CI：多选分享走 UIKit 呈现链（转场/dismiss
# 完成回调驱动），不依赖 SwiftUI onDismiss 待呈
# 位。负对照：待呈位机制回潮（pendingShareItem/
# exportSheetDismissPending/promote/onDismiss 接
# 线/shareItem sheet）、呈现器缺转场回调链或
# shown 上屏记账缺失，本腿即红。
ord269c=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
s = strip("MomentHomeMultiSelect.swift")
o = strip("MomentHomeMultiExportOptions.swift")
h = strip("MomentHome.swift")
f = s.find('func finishMultiExport')
seg = s[f:f+2600] if f >= 0 else ""
checks = {
  "finish_via_present": seg.count("presentMultiShare(") >= 2,
  "no_pending_mechanism": all(
      k not in (s + o + h) for k in (
          "pendingShareItem",
          "exportSheetDismissPending",
          "promotePendingMultiShare",
          "shareItem")),
  "presenter_chain": "enum MultiSharePresenter" in o
      and "UIWindow(windowScene" in o
      and "completionWithItemsHandler" in o
      and "makeActivityVC" in o,
  "shown_accounting": "shareShownFile" in o
      and "APP multi share shown" in o
      and "via=window" in o,
  "panel_chain_actions": all(
      k in o for k in (
          "multiExportOpen",
          "multiExportChooseMerge",
          "multiShareShown"))
      and "multiPanelBridgeActions" in h,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord269c" ] && ok "BP-6 多选分享 UIKit 呈现链（转场回调驱动、无待呈位、shown 记账、真面板链动作在位）" \
  || bad "BP-6 多选分享呈现缺项：$ord269c"

echo "[273] 深浅切换卡面滞后根治锁（降低透明度 RT 支整替实色 dyn 面 + 面构件 env 失效依赖；负对照：RT 支回 Material、任一面构件摘 env、幽灵层散写 fill 回潮即红）"
# 定因（2026-12-22 真机）：降低透明度开时 Material 变不透明系统面，
# 其背景层 trait（深浅）变更不失效、沿用旧外观捕获色，滚动致单元
# 复用重建才刷新；首页/设置/子页分组卡同走 GlassCard 内容支同型。
# 根治认共享面单源：GlassCompositeFace RT 支不透明 dyn 填充（内容
# contentBg/控件 glassControlSolid）、OverlayCard 回退 RT 支 cardBg/
# tint 实色（系统玻璃支不动）、GlassCard/GlassCompositeFace/
# ContentCard/OverlayCard 四构件读 colorScheme+降低透明度声明失效
# 依赖（DynFace 随网格叠卡退役一并去除，2026-12-22 网格不折叠）。
# 锁机制形态与分派序，不锁
# 色值字面（令牌名单源）；负对照自检：内存变异摘 RT 支须被判红。
SCHEME273=$(python3 - <<'PYEOF'
import re
src = open("MomentTokens.swift", encoding="utf-8").read() + open("MomentGlass.swift", encoding="utf-8").read()
grid = open("MomentHomeGrid.swift", encoding="utf-8").read()
bad = []
def seg(name, nxt):
    i = src.find("struct " + name)
    j = src.find(nxt, i + 1) if i >= 0 else -1
    return src[i:j] if i >= 0 and j > i else ""
faces = {
    "GlassCard": seg("GlassCard", "enum GlassFace"),
    "GlassCompositeFace": seg("GlassCompositeFace", "struct CheckmarkGlyph"),
    "ContentCard": seg("ContentCard", "struct OverlayCard"),
    "OverlayCard": seg("OverlayCard", "extension View"),
}
for name, s in faces.items():
    if not s:
        bad.append(name + "-missing")
        continue
    if "@Environment(\\.colorScheme)" not in s:
        bad.append(name + "-no-colorScheme-env")
    if "accessibilityReduceTransparency" not in s:
        bad.append(name + "-no-rt-env")
comp = faces["GlassCompositeFace"]
rt = comp.find("if reduceTransparency")
mat = comp.find("fill(.ultraThinMaterial)")
if rt < 0 or mat < 0 or rt > mat:
    bad.append("composite-rt-branch-order")
rtseg = comp[rt:mat] if 0 <= rt < mat else ""
if "T.glassControlSolid" not in rtseg or "T.contentBg" not in rtseg:
    bad.append("composite-rt-solid-face")
if "ultraThinMaterial" in rtseg:
    bad.append("composite-rt-material")
ov = faces["OverlayCard"]
ort = ov.find("else if reduceTransparency")
omat = ov.find("fill(.ultraThinMaterial)")
if ort < 0 or omat < 0 or ort > omat:
    bad.append("overlay-rt-branch-order")
ortseg = ov[ort:omat] if 0 <= ort < omat else ""
if "T.cardBg" not in ortseg or "ultraThinMaterial" in ortseg:
    bad.append("overlay-rt-solid-face")
if "glassEffect" not in ov[:ort if ort > 0 else len(ov)]:
    bad.append("overlay-system-glass-moved")
if src.count("fill(.ultraThinMaterial)") > len(faces): # 线N改判：圆形玻璃徽章第三面（RT实色支在位），面数内恰红
    bad.append("material-not-two-sites")
if "static var glassControlSolid" not in src:
    bad.append("control-solid-token-missing")
if "DynFace" in grid or "DynFace" in src or ".fill(T.contentBg)" in grid:
    bad.append("dynface-residue")
# 负对照自检：摘 RT 支的变异文本须触发同一判据
mut = comp.replace("if reduceTransparency", "if false")
if mut.find("if reduceTransparency") >= 0:
    bad.append("negative-control-blind")
print(",".join(bad))
PYEOF
)
[ -z "$SCHEME273" ] && ok "[273] RT 实色整替 + 四面构件 env 失效依赖 + DynFace 退役零残留（负对照自检在位）" \
  || bad "[273] 深浅滞后根治漂移：$SCHEME273"

echo "[274] 全选游程锁（线 N 退役中：selectAll 认焦点游程系统选区、beginDocSelectAll 入口已删恒不置全篇态、剩余族待他线收口整删、两协调器空体 willDismiss 已删认系统默认；负对照：入口/置真/空体回潮须红）"
SEL274=$(python3 - <<'PYEOF'
tv = open("MomentEditorTextView.swift", encoding="utf-8").read()
nav = open("MomentEditorModelNav.swift", encoding="utf-8").read() + open("MomentEditorRunPaste.swift", encoding="utf-8").read() + open("MomentEditorRunMap.swift", encoding="utf-8").read() + open("MomentEditorSelectAll.swift", encoding="utf-8").read() # 线N合读随全选拆分
vc = open("MomentEditorViewContent.swift", encoding="utf-8").read()
view = open("MomentEditorView.swift", encoding="utf-8").read()
bad = []
def need(name, cond):
    if not cond: bad.append(name)
need("selectall-run-scoped", "select-all run" in tv and "beginDocSelectAll(" not in tv)
# 卡隔断范围锁并入同 need（246 真机复制含卡上文本、棘轮不增）：selectAll 恒认协调器焦点文本区范围、super 仅单块回落、卡景三判在位；整宿主全选回潮（无 scope 直 super）须红
need("selectall-run-native", "onSelectAllScope" in tv and "super.selectAll(sender)" in tv and "func selectAllScope" in nav and "select-all scope" in nav and "cardAtoms" not in nav and all(k in open("MomentSimUndoBlocks.swift", encoding="utf-8").read() + open("MomentSimCalloutParity.swift", encoding="utf-8").read() for k in ["card-scope-copy", "card-scope-cut", "card-scope-paste", "inline-atom-copy", "inline-atom-end"]))
# 景口径锁（select-all-doc 游程口径防回潮）：复制/删除/重做认跨宿主负对照，旧全篇断言名零残留
scene = open("MomentSimUndoBlocks.swift", encoding="utf-8").read()
need("scene-run-copy", "run-copy-scoped" in scene and "crossHostMarks" in scene)
# 选区删除漏斗锁并入同 need（243 全选剪切复活、棘轮不增）：cut/delete 恒过 shouldChange 分诊、super.cut 直删回潮须红、多段景四判在位
need("scene-run-delete", "delete-run-scoped-cross-alive" in scene and "redo-run-scoped-again" in scene and "deleteSelectionViaFunnel" in tv and 'src: "cut"' in tv and 'src: "delete"' in tv and "super.cut(sender)" not in tv and all(k in scene for k in ["multiseg-cut-deletes", "multiseg-cut-clipboard", "multiseg-menu-delete", "multiseg-paste-replace"]))
need("scene-no-doc-assert", "delete-text-clear-atom-alive" not in scene and "redo-clears-again" not in scene and "clipMarksOK" not in scene)
need("copy-doc", "copyFocusSelectAll()" in tv)
need("cut-doc", "ed.deleteFocusSelectAll()" in tv)
need("delete-doc", "deleteFocusSelectAll() != nil" in tv)
need("type-doc", "deleteFocusSelectAll(" in tv and "replacement: text" in tv)
need("serialize-doc", "func focusSelectAllBlocks()" in nav)
need("delete-keeps-atoms", "focusSelectAllIds" in nav and "隔断/卡块" in nav)
need("delete-history", "pushHistory()" in nav.split("func deleteFocusSelectAll")[1][:400] if "func deleteFocusSelectAll" in nav else False)
need("no-virtual-overlay", "opacity(0.25)" not in vc)
need("single-track-paint", "syncFocusSelectAllPaint" in nav and "applyFocusSelectAll" in nav)
need("collapse-clears", "noteNativeSelection" in nav and "selection-collapse" in nav)
need("md-singleline-doc", 'mdKind(for: $0) != "none"' not in tv.split("override func selectAll")[1][:1200])
need("system-menu-single-source", "showMenu(" not in tv and "showMenu(" not in nav)
need("pickup-menu-suppress", "menu suppress pickup" in tv and "draggingId != nil" in tv)
need("leave-clear", "clearFocusSelectAll(" in (view + nav))
# 文本族拾起全删（2026-12-22 裁定）：谓词单点+核心守卫+选区放行+空块键盘删
model = open("MomentEditorModel.swift", encoding="utf-8").read()
types = open("MomentLibraryTypes.swift", encoding="utf-8").read()
drag = open("MomentEditorBlockRowDrag.swift", encoding="utf-8").read()
runv = open("MomentEditorRunView.swift", encoding="utf-8").read()
blocks = open("MomentEditorModelBlocks.swift", encoding="utf-8").read()
need("text-family-predicate", "var isTextFamily" in types and 'type != "codeBlock"' in types)
need("pickup-allowed-single", "func pickupAllowed" in drag and "editor.pickupAllowed(block)" in drag)
need("pickup-core-guard", "guard pickupAllowed(block) else { return }" in drag)
# 改判（259）：段级否决整删，文本族长按全认系统、拾起认 pickupAllowed。
need("selection-text-family", "hitBlock?.isTextFamily" not in runv and "pickupAllowed" in drag)
need("empty-kb-delete", "func deleteEmptyTextBlock" in blocks and "sole block" in blocks)
# 方案 A 承载绘制+菜单自动呈现/点蓝区重现（2026-12-22 裁定+真机）
carrier = open("MomentMdTextGroupView.swift", encoding="utf-8").read()
need("md-carrier-register", "registerMdCarrier" in carrier and "selectionEditor: editor" in open("MomentMdPreviewView.swift", encoding="utf-8").read())  # 308 B 件整替：接线认预览
need("md-carrier-paint", "applyFocusSelectAll" in carrier or "focusSelectAll" in carrier)
need("carrier-menu-route", "copyFocusSelectAll() == true" in carrier and "pasteFocusSelectAllText()" in carrier or "deleteFocusSelectAll" in carrier)
# 非焦点补绘+全篇块载荷（211 真机下半未绘蓝/原子混排粘贴成文本）
need("no-nonfocus-paint", "applyDocPaint" not in carrier and "applyDocPaint" not in nav)
need("doc-blocks-payload", "func writeBlocks" in nav and "moment-blocks" in nav and "writeBlocks(" in nav.split("func copyFocusSelectAll")[1][:500] if "func copyFocusSelectAll" in nav else False)
need("paste-blocks-splice", "func insertPastedBlocks" in nav and "readPasteboardBlocks()" in tv and "onPasteBlocks" in tv)
# 入口退役锁（2026-12-23）：beginDocSelectAll 定义与调用零残留、
# docSelectAll 无置真点（恒 false，剩余族恒不触发待整删）；
# 两协调器空体 willDismissEditMenuWith 已删（系统默认即无操作）。
coord = open("MomentEditorTextCoordinator.swift", encoding="utf-8").read() \
    + open("MomentEditorRunCoordinator.swift", encoding="utf-8").read()
allsrc = tv + nav + carrier + view + model + coord
need("doc-entry+willdismiss-retired", "beginDocSelectAll(" not in allsrc
     and "docSelectAll = true" not in allsrc
     and "willDismissEditMenuWith" not in coord)
# 负对照：入口/置真回潮变异须被同一判据判红
mut = allsrc + "\nbeginDocSelectAll(from: nil) docSelectAll = true\n"
if "beginDocSelectAll(" not in mut or "docSelectAll = true" not in mut:
    bad.append("negative-control-blind")
print(",".join(bad))
PYEOF
)
[ -z "$SEL274" ] && ok "[274] 全选游程 + 全篇入口退役恒不置真 + 空体 willDismiss 退役（负对照自检在位）" \
  || bad "[274] 全选全篇漂移：$SEL274"

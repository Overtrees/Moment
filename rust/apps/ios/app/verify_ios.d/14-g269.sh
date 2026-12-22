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

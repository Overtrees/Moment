# verify_ios 分段 04：组 [39] 至 [50]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[39] iPad 大屏贴合新 8 项（定案 impl_ipad_fit8.md）"
# IPAD39-1 底表 600 同口径三点：备份确认底表与bgSheet 在主文件各一处 maxWidth 600、
# WatchdogBar在救援文件一处——三者同为宽屏收窄居中口径，任一漂移即破 iPad 贴合账。
# 改判（2026-12-09 子页大屏批）：备份确认/WatchdogBar 改读 sheetCap 令牌
# （compact 600 同值、大屏放宽），bgSheet 属编辑页并行线仍 600 字面。
if census @+ =1 'frame(maxWidth: 600)' @f "$SRC" @f "$SETALL" @f "$EVIEWALL" @. \
   && census @f "$SETALL" 'SubpageLayout.tier.sheetCap' =1 \
   && census @f "$RESCUE" 'SubpageLayout.tier.sheetCap' =1; then
  ok "IPAD39-1 底表限宽同口径（sheetCap 令牌 + bgSheet 600）"
else
  bad "IPAD39-1 底表限宽口径漂移"
fi
# IPAD39-2 斜杠面板宽公式守恒：内容量测钳[220, 360] 且 viewW−24 为上限（283 整替：旧式入 max 致恒360溢栏裁切、
# 定义单点）。沿革：拆分 B13 后斜杠公式随 EditorView 迁
if census @f "$EVIEWALL" 'min(360, viewW - 24,' P 'func slashPanelWidth' =1; then
  ok "IPAD39-2 斜杠面板宽钳 [220,360] 公式单点守恒"
else
  bad "IPAD39-2 斜杠面板宽公式漂移或定义多点"
fi
# IPAD39-3 编辑正文 1440 居中守恒：单列与双栏flow 两形态各一处 maxWidth 1440（frame 默认横居中），
# 缺一即某种形态在大屏全宽拉伸。沿革：拆分 B13 后两形态随 EditorView 迁
# 硬编清理 A 路：认双形态上下文集派生（单列/flow 逐形态在位）。
ha_w1440=$(partA eq MomentEditorViewContent.swift 'maxWidth: 1440' 'surface: "col1"' '} else {')
if census @f "$EVIEWALL" 'maxWidth: 1440' "=$ha_w1440" && [ "$ha_w1440" -gt 1 ]; then
  ok "IPAD39-3 编辑正文 maxWidth 1440 双形态在位"
else
  bad "IPAD39-3 编辑正文 1440 上限漂移（须恰 2 处）"
fi
# IPAD39-4 浮层菜单锚块 + 栏钳制：panelPlacement 放置单点（宽钳栏界、左钳栏内，线E F2 改判）；
# 上下翻转式（越底改上方、顶钳 12）在菜单层内一处。沿革：拆分 B13 后菜单层随 EditorView 迁
if census @f "$EVIEWALL" 'static func panelPlacement' P 'editorPanelColumnBounds' P '> geo.size.height - 12' =1; then
  ok "IPAD39-4 菜单锚块定位 + 栏钳制/翻转单层守恒"
else
  bad "IPAD39-4 菜单锚定或栏钳制漂移"
fi
# IPAD39-5 DiagLogPage 设计形态：日志卡全宽全高帧（段内 ≥1）+ 页眉 46 命中方（段内恰1 = 导出图标钮；
# 返回钮归 ChromeView 单点，线 AI 页头入骨架后段内不再自持）——宽屏批刻意排除的全宽形态，
# 不许被收窄居中批误伤。
SEG39=$(sed -n '/^struct DiagLogPage/,/^    private func exportAll/p' "$DIAGVIEW")
# 硬编清理 A 路：下限认缩放面集派生（字号双喂点/导出钮逐面在位）。
ha_chrome=$(printf '%s' "$SEG39" | grep -c 'iconToken(.chrome,')
if census @e SEG39 "$SEG39" 'maxWidth: .infinity, maxHeight: .infinity' '>=1' 'width: 46' =0 'iconToken(.chrome,' P 'iconToken(.chrome,' "=$ha_chrome" && [ "$ha_chrome" -gt 0 ]; then
  ok "IPAD39-5 DiagLogPage 全宽日志卡 + 页眉钮成对随档缩放守恒"
else
  bad "IPAD39-5 DiagLogPage 形态漂移（全宽卡或页眉钮）"
fi
# IPAD39-6 备份 toast 全宽条 Web 口径：Web.backup-toast 引用恰 2 处（首页撤销条 C-A1 +备份页 toast
# S4）——同组件两实例、全宽条形态的出处锚，任一改回居中胶囊即丢锚。
# 硬编清理 A 路：认双实例文件集派生（首页撤销条/备份页 toast 逐面在位）。
ha_toast=$(partA eqf - 'Web .backup-toast' MomentHomeListRows.swift MomentSettingsAdvanced.swift)
if census @+ "=$ha_toast" 'Web .backup-toast' @f "$HOMEALL" @f "$SETALL" @. && [ "$ha_toast" -gt 1 ]; then
  ok "IPAD39-6 全宽 toast 条 Web 口径双实例守恒"
else
  bad "IPAD39-6 toast 全宽条口径漂移（Web 引用须恰 2）"
fi
# IPAD39-7 系统呈现面：选图走 PHPicker 两个representable、文件走 fileImporter、
# 分享走UIActivityViewController——iPad 上均为系统居中卡形态，App 侧不自绘弹窗几何（禁区 Photos-
# 硬编清理 A 路：下限/计数认呈现面集派生（备份 zip/编辑 item、单选/多选 representable 逐面在位）。
ha_docpick=$(partA gef - 'DocumentPicker(types:' MomentSettingsBackup.swift MomentEditorView.swift)
ha_phpick=$(partA eq MomentImageViews.swift 'PHPickerViewController(configuration' 'struct PhotoPicker' 'struct MultiPhotoPicker')
if census @+ ">=$ha_docpick" 'DocumentPicker(types:' @f "$SRC" @f "$SETALL" @f "$EVIEWALL" @. \
   && census @f "$IMGVALL" 'PHPickerViewController(configuration' "=$ha_phpick" @f "$SRC" 'UIActivityViewController('  '>=1' && [ "$ha_docpick" -gt 1 ] && [ "$ha_phpick" -gt 1 ]; then
  ok "IPAD39-7 系统 sheet/PHPicker 呈现面守恒（系统居中卡）"
else
  bad "IPAD39-7 系统呈现面漂移（PHPicker/fileImporter/分享）"
fi
# IPAD39-8 命中尺寸不随屏放大：页眉/页头钮的46×46 命中方全文件恰 8 处——命中贴合手指不贴屏幕，iPad
# 同值；计数漂移须先改 impl_ipad_fit8.md 第 8 项账再改本锁。沿革：原 7 spacing.md）。沿革：拆分 B4
# 后其中 2 处
# SA78-2 合计式，不增棘轮存量）。再沿革：
# 改判（2026-12-09 用户大屏铬面裁定）：子页页头钮随 chromeScale 放大，
# 46 基准八处守恒、缩放只经令牌（编辑页钮归并行线同令牌）。
# 改判（2026-12-09 子页/Duo 大屏批实测 9 处逐处点名：DiagLog 返回/
# 导出 2 + 子页页头返回 1 + 导出面板返回/占位 2 + 编辑页眉返回/
# 完成胶囊三段 4；46 基准守恒、缩放只经 chromeScale 令牌）。
# 硬编清理 A 路：认命中钮面集派生（诊断/子页页头/导出双钮/编辑返回/胶囊三段逐钮在位）。
ha_w46=$(grep -h -c 'width: 46' MomentDiagView.swift MomentSettings.swift MomentEditorHeader.swift MomentExportPanel.swift MomentEditorHeaderCapsule.swift | awk '{s+=$1} END {print s}')
if census @+ "=$ha_w46" 'width: 46' @f "$SRC" @f "$DIAGVIEW" @f "$SETALL" @f "$EVIEWALL" @. && [ "$ha_w46" -gt 1 ]; then
  ok "IPAD39-8 命中 46 基准八处守恒（随档缩放经令牌）"
else
  bad "IPAD39-8 命中 46 基准计数漂移（须恰 8）"
fi

echo "[40] 备份小批（BK-1 契约拆分 / BK-2 死字段清理 / BK-3 toast 后移，定案 impl_backup_tail.md）"
# BK40-1 成败/计数契约拆分结构锁：ImportOutcome单定义；commitStagedImport 体内 ok:false 记录恰
# 2（AUD-C-01 lib 守卫 + importBackup 的catch；0.9.62 沿革——原「只许 catch 一处」随= true）恒先于
# reload——计数与重载不许再进MomentLibrary.swift，CSI40 取段与契约计
CSI40=$(awk '/^    func commitStagedImport\(\) -> ImportOutcome \{/,/^    \}$/' "$LIBALL")
OKT40=$(echo "$CSI40" | grep -nF 'importOk = true' | head -1 | cut -d: -f1)
RLD40=$(echo "$CSI40" | grep -nF 'try reload(lib: lib)' | head -1 | cut -d: -f1)
# 硬编清理 A 路：认失败支上下文集派生（库未开/catch 记账、只读/库未开/catch 出口逐支在位）。
ha_impfail=$(printf '%s' "$CSI40" | partA eq - 'recordOp(kind: "import", ok: false' 'guard let lib else' 'catch {')
ha_impout=$(printf '%s' "$CSI40" | partA eq - 'return .failure' 'if writeBlocked("import")' 'guard let lib else' 'catch {')
if census @f "$LIBALL" 'enum ImportOutcome' =1 @e CSI40 "$CSI40" 'recordOp(kind: "import", ok: false' "=${ha_impfail}F" \
   'return .failure' "=${ha_impout}F" 'return .success(stats: stats)' =1F 'IMPORT stats unparsed' =1F && [ -n "$OKT40" ] \
   && [ -n "$RLD40" ] && [ "$OKT40" -lt "$RLD40" ] && [ "$ha_impfail" -gt 1 ] && [ "$ha_impout" -gt 1 ]; then
  ok "BK40-1 ImportOutcome 契约拆分（成败单点、计数/重载出成败域）"
else
  bad "BK40-1 ImportOutcome 契约漂移（成败与计数重新耦合）"
fi
# BK40-2 stageImport 只回校验成败 + stagedStats死字段零残留：stage 体内 validateBackup 在位、
# parseStats 零命中（计数不再作判据）；字段名全文件零命中（BK-2 清理验收，退役即零残留）。
STG40=$(awk '/^    func stageImport\(from picked: URL\) -> Bool \{/,/^    \}$/' "$LIBALL")
if census @+ =0 'stagedStats' @f "$SRC" @f "$SETALL" @f "$LIBALL" @. \
   && census @e STG40 "$STG40" 'validateBackup' =1F 'parseStats' =0F; then
  ok "BK40-2 stageImport 回 Bool + stagedStats 零残留"
else
  bad "BK40-2 stageImport 契约或 stagedStats 残留漂移"
fi
# BK40-3 导出 toast 锚点后移：BackupView 段内ShareSheet 的 onComplete 恰 1 处；
# status.shared在段内恰 2 处（opMessage 记录口径 + onComplete toast），
# 确认底表段内零命中（生成成功不再即时
BV40=$(awk '/^struct BackupView/,/^struct UserGuideView/' "$SETALL")
SHT40=$(awk '/private var backupConfirmSheet/,/^    private func showToast/' "$SETALL")
# 硬编清理 A 路：认双面上下文集派生（分享 toast/记录口径逐面在位）。
ha_shared=$(printf '%s' "$BV40" | partA eq - '"status.shared"' 'ShareSheet(url: url, onComplete:' 'private func opMessage')
if census @e BV40 "$BV40" 'ShareSheet(url: url, onComplete:' =1F '"status.shared"' "=${ha_shared}F" @e SHT40 "$SHT40" \
   '"status.shared"' =0F && [ "$ha_shared" -gt 1 ]; then
  ok "BK40-3 toast 锚分享完成（onComplete 单点、底表零即时 toast）"
else
  bad "BK40-3 toast 锚点漂移（回生成点或 onComplete 缺失）"
fi
# BK40-4 计数未知成功路 + 重载失败提示接线：确认底表段内 ImportOutcome 分支与无计数成功文案（复用
# backup.hist_restored）在位；commit体内重载失败 Diag + notice 键在位。的底表段 SHT40 保持不动），
# 判据不变。
RRI40=$(awk '/private func runReplaceImport/,/^    private func runMergeImport/' "$SETALL")
if census @e RRI40 "$RRI40" 'case .success(let stats)' =1F 'Lang.t("backup.hist_restored")' =1F @e CSI40 \
   "$CSI40" 'notice.import_reload_failed' =1F '导入后重载失败' =1F; then
  ok "BK40-4 计数未知走无计数成功文案 + 重载失败 Diag/notice 接线"
else
  bad "BK40-4 计数未知分支或重载失败提示缺失"
fi
# BK40-5 lib == nil 如实失败锁（AUD-C-01）：stageImport/commitStagedImport 两函数体内可选链（lib?.）
# 零命中 + guard let lib 各恰 1——库未打开时禁假成功（校验假过 / 导
if census @e STG40 "$STG40" 'lib?\.' =0 'guard let lib else' =1F @e CSI40 "$CSI40" 'lib?\.' =0 \
   'guard let lib else' =1F; then
  ok "BK40-5 导入两面 lib 守卫（可选链零命中 + 显式守卫各 1）"
else
  bad "BK40-5 导入 lib 守卫漂移（可选链回潮或守卫缺失）"
fi

echo "[41] 桥呈现三项（定案 fix_bridge_presentation_trio.md；断言名 BRP40 沿设计，组号顺延——[40] 已被备份小批占用）"
# BRP40-1 回执写点单点：revokeOutcome 赋值恒 6（disconnectAndRevoke 收口段 4：pending /confirmed /
# unconfirmed ×2；清除点 2：beginPairing / finishPairing 置 nil）；吊销
# 硬编清理 A 路：认状态形态集派生（清除/待确认/已确认/未确认逐形态在位）。
ha_revoke=$(( $(cntAF 'revokeOutcome = nil' "$BRIDGEALL") + $(cntAF 'revokeOutcome = .pending' "$BRIDGEALL") + $(cntAF 'revokeOutcome = .confirmed' "$BRIDGEALL") + $(cntAF 'revokeOutcome = .unconfirmed' "$BRIDGEALL") ))
if census @f "$BRIDGEALL" 'revokeOutcome =' "=$ha_revoke" '_, _, _ in' =0 && [ "$ha_revoke" -gt 1 ]; then
  ok "BRP40-1 吊销回执写点单点（赋值 6）+ 空闭包零残留"
else
  bad "BRP40-1 吊销回执写点漂移或空闭包回潮"
fi
# BRP40-2 Diag 三分行齐（confirmed / unconfirmed/ skipped）+ 旧行 BRIDGE revoked via=app 在位（[16]
# B16-4 锁不破）。
if census @f "$BRIDGEALL" 'BRIDGE revoke relay=confirmed' P 'BRIDGE revoke relay=unconfirmed' P \
   'BRIDGE revoke relay=skipped' P 'BRIDGE revoked via=app' P; then
  ok "BRP40-2 吊销回执 Diag 三分行 + 旧行守恒"
else
  bad "BRP40-2 吊销回执 Diag 分行缺失"
fi
# BRP40-3 空集如实呈现：设置页已配对分支含bridge.scopes_none 渲染点；旧三元兜底式（空集断言成只读）
# 零残留。
# 线N改判：空集不冒充只读认状态摘要不拼scope_read+未授格显锁（permCell），scopes_none呈现退役
if census @f MomentBridgeExtUX.swift 'bridge.state_connected' P 'scopes.isEmpty ? Lang.t("bridge.scope_read")' =0F 'bridge.scope_read' =0F @f MomentBridgeSettings.swift 'permCell(.eye' P; then
  ok "BRP40-3 scopes 空集如实呈现 + 旧兜底零残留"
else
  bad "BRP40-3 scopes 空集呈现漂移或旧兜底回潮"
fi
# BRP40-4 规范集与派生单点：scopeUniverse 定义恰 1、ungrantedScopes 派生在位；源头虚构兜底??
# ["read"] 全文件零残留（fail-closed 改判）。
if census @f "$BRIDGEALL" 'static let scopeUniverse' =1 'var ungrantedScopes' P '?? ["read"]' =0F; then
  ok "BRP40-4 scopeUniverse 单点 + 未授派生 + 兜底改判守恒"
else
  bad "BRP40-4 scope 规范集/派生漂移或虚构兜底回潮"
fi
# BRP40-5 reason 留存单点：lastStateReason 赋值恒 1（setState 内；声明行口径不计入本式）。
if census @f "$BRIDGEALL" 'lastStateReason = ' =1; then
  ok "BRP40-5 lastStateReason 留存单点（setState）"
else
  bad "BRP40-5 lastStateReason 写点漂移（须恰 1）"
fi
# BRP40-6 reason 映射四路：network 两 token /timeout 两 token / unknown 兜底键 / 仅{backoff,
# connecting} 带因的门，两 token 对与三键须齐在 stateReasonKey 派生处。
if census @f "$BRIDGEALL" '"receive_error", "send_error"' P '"heartbeat_timeout", "probe_timeout"' P \
   '"bridge.reason_network"' P '"bridge.reason_timeout"' P '"bridge.reason_unknown"' P \
   'linkState == "backoff"' P 'linkState == "connecting"' P; then
  ok "BRP40-6 reason 映射四路 + 状态门守恒"
else
  bad "BRP40-6 reason 映射漂移（token 对/兜底键/状态门）"
fi
# BRP40-7 五语 8 新键逐包齐 + 五包键数互等（绝对总数由 [9] 单点另锁，避免并行批次各写一个数打架；
# 本批对账见 fix_bridge_presentation_trio.md 落码节）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  for k in bridge.revoke_pending bridge.revoke_confirmed \
           bridge.revoke_unconfirmed bridge.scopes_none \
           bridge.scopes_none bridge.reason_network \
           bridge.reason_timeout bridge.reason_unknown; do
    grep -q "\"$k\"" "$f" || miss=1
  done
done
if [ "$miss" = 0 ] && python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
counts = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        counts.append(len(json.load(f)))
sys.exit(0 if len(set(counts)) == 1 else 1)
PYEOF
then
  ok "BRP40-7 五语 8 新键逐包齐 + 五包键数互等"
else
  bad "BRP40-7 桥呈现新键缺失或五包键数不齐"
fi

echo "[42] SVG 解码分流（P2-7 根治，定案 fix_svg_image_page.md）"
# SVG42-1 嗅探汇合点单点：isSvgData 定义在光栅文件恰 1 处；ImageLoader.publish 段内嗅探调用 /
# 光栅化调用 / 管线汇合调用各恰 1——fileId/URL 两路只许经 publish 汇合分流，不
PUB42=$(awk '/private func publish\(data: Data\?/,/^    }/' "$MDECALL")
if census @f "$SVGR" 'func isSvgData' =1 @e PUB42 "$PUB42" 'isSvgData(data)' =1F \
   'SvgRasterizer.shared.rasterize' =1F 'MediaDecode.image(' =1F @f "$MDECALL" 'MediaDecode.image(' =1F @f \
   "$SRC" 'decodeImage(' =0F && [ -f "$SVGR" ]; then
  ok "SVG42-1 内容嗅探单汇合点（两路共用 publish 分流）"
else
  bad "SVG42-1 嗅探分流点漂移（须单汇合点、两路共用）"
fi
# SVG42-2 光栅化器沙箱语义锁：SVG-as-image 口径两件——禁脚本（allowsContentJavaScript =false）与
# baseURL: nil（外部资源无基可解）字面在位，任一漂移即破沙箱等价性。
if census @f "$SVGR" 'allowsContentJavaScript = false' P 'baseURL: nil' P; then
  ok "SVG42-2 光栅化沙箱语义（禁脚本 + baseURL nil）"
else
  bad "SVG42-2 光栅化沙箱语义漂移"
fi
# SVG42-3 判图守恒锁：名扩展集仍含 svg（Phase 3
# A7 改判：扩展集单源迁 core text_rules，原生经
# FFI attIsImage 消费，合流并 census 机制）；入口计数
# 改判（fix_image_tap_regression 沿革）：五入
# 口原直赋 editor.imageTarget 已收口路由单点，
# 求和恒等（合计仍 5 = 主文件 1 + 新文件
if census @f ../../../crates/core/src/text_rules.rs '"bmp"' P '"svg" | "avif" | "heic" | "heif"' PF \
   @f "$HOMEALL" 'attIsImage(' PF \
   && [ "$(( $(grep -c 'editor\.presentImagePage(' "$EMODELALL") + $(grep -c 'editor\.presentImagePage(' "$BVIEWSALL") + $(grep -c 'presentImagePage(' "$FACE") ))" = 5 ]; then
  ok "SVG42-3 判图守恒（扩展集含 svg、路由单点入口跨文件合计恰 5）"
else
  bad "SVG42-3 判图口径或图片页入口计数漂移"
fi
# SVG42-4 构建名单锁：MomentSvgRaster.swift 在build-app2.sh 内 ≥21 处（20 遍次级输入 + 自身 primary
# 遍），且 svg_raster.o 进链接行。
if census @f "$SH" 'svg_raster.o' P; then
  ok "SVG42-4 光栅文件在构建名单（多遍 + primary + 链接）"
else
  bad "SVG42-4 光栅文件构建名单缺失"
fi
# SVG42-5 呈现守恒锁：ZoomableImageView fit 基准 min(fitScale, 1)（小图不放大口径）字面未动——本批靠
# scale 回填使 image.size = 自然尺寸、呈现公式零改动；缩放上限式与可用区公此处不重复立项（定案 §5
# 口径）。
if census @f "$IMGVALL" 'let base = min(fitScale, 1)' P; then
  ok "SVG42-5 fit 基准守恒（min(fitScale, 1)，呈现零改动）"
else
  bad "SVG42-5 fit 基准式漂移（呈现口径被动）"
fi

echo "[43] 编辑回路 E1（组字守卫/智能前缀/原子退格/斜杠守卫集/粘贴守卫/标题 Esc，定案 impl_editor_loop_e1.md / 审计 F-01/F-02/F-08/M-01/M-02/m-01）"
# E43-1 组字守卫位置锁（F-01）：didChange 段内marked 守卫必须在 runs 写模型之前（守卫在后
# =中间态已入模型，等于没守）。沿革：拆分 B10后 textViewDidChange 随 BlockTextView 迁
E43SEG_DIDCHANGE=$(awk '/func textViewDidChange/ {f=1} f {print} f && /^        }$/ {exit}' "$ETEXTALL")
E43_ORDER=$(echo "$E43SEG_DIDCHANGE" | awk '/guard tv.markedTextRange == nil else \{ return \}/{g=NR} /parent.block.runs/{r=NR} END{print (g>0 && r>0 && g<r) ? 1 : 0}')
if [ "$E43_ORDER" = 1 ]; then
  ok "E43-1 组字守卫在 runs 入模型之前（F-01）"
else
  bad "E43-1 组字守卫缺失或位置漂移"
fi
# E43-2 改判（2026-12-05，fix_editor_md_dual_state，设计 §5.8 裁决① + §6.1，R51）：
# 智能前缀类型转换整面退役（打 # 不再转块型、文本留段内由 mdKind 分类入双态）——留（负对照，原计数
# 11 腿随机制退役摘除）。
if census @+ =0 'applySmartPrefixIfNeeded' @f "$EMODELALL" @f "$ETEXTALL" @. \
   && census @f "$EMODELALL" 'smartPrefixMatch' =0 'SmartPrefixHit' =0; then
  ok "E43-2 智能前缀转换零残留（双态改判退役锁）"
else
  bad "E43-2 智能前缀退役残留"
fi

# E43-3 删除边界（226 用户裁定改判，旧 F-08 选中卡形态退役）：顶层与列表首项两支
# card-boundary 决策行在位、退格选中卡旧形态零残留。
if census @f "$EMODELALL" '@Published var selectedBlockId' =1 'selectedBlockId = prev.id' =0 \
   'backspace before atomic' =0 'card-boundary' PF; then
  ok "E43-3 卡邻退格边界两支停段首 + Diag（226）"
else
  bad "E43-3 删除边界支缺失或漂移"
fi
# E43-4 斜杠守卫集（M-01）：updateSlash 段内heading/quote 排除各恰 1。
E43SEG_SLASH=$(awk '/func updateSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e E43SEG_SLASH "$E43SEG_SLASH" 'block.type != "heading"' =1 'block.type != "quote"' =1; then
  ok "E43-4 斜杠守卫集含 heading/quote 排除（M-01）"
else
  bad "E43-4 斜杠守卫集漂移"
fi
# E43-5 粘贴块型守卫（M-02）：成卡判定段内留字面早退恰 1。改判（2026-12-08
# mdios 单点化）：codeBlock 直判整替为 pasteStaysLiteral 单点（代码块+MD 编辑态
# 同守，行为超集），锁随机制改判锁单点消费 + 单点定义含 codeBlock 支。
# 改判（线X C2 项6）：成卡判定抽 pasteCardTarget 单点（单块分流与跨段分流共
# 用），守卫随判定迁入单点（return nil），handlePaste 只委托单点恰 1。
E43SEG_PASTE=$(awk '/func pasteCardTarget/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
E43SEG_HP=$(awk '/func handlePaste\(block/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e E43SEG_PASTE "$E43SEG_PASTE" 'if pasteStaysLiteral(block) { return nil }' =1 \
   && census @e E43SEG_HP "$E43SEG_HP" 'pasteCardTarget(' =1 \
   && census @f "$EMODELALL" '|| isMdEditing(block)' =1; then
  ok "E43-5 粘贴 codeBlock 守卫在位（M-02）"
else
  bad "E43-5 粘贴块型守卫缺失"
fi
# E43-6 标题 Esc 组字守卫（m-01）：TTF 组字态声明 1 + 维护写点 2、handleEscape 标题支检查 1。
# 取段沿革：拆分 B13 后 handleEscape 随EditorHeaderView 迁 MomentEditorView
E43SEG_ESC=$(awk '/private func handleEscape/ {f=1} f {print} f && /^}$/ {exit}' MomentEditorHeader.swift)
# 线N改判：组字态维护认noteComposeState单点双写点派生（键入/选区变更）。
ha_composing=$(partA eq TitleTextField.swift 'control.composing = f.noteComposeState(' 'func editingChanged' 'func textFieldDidChangeSelection')
if census @f "$TFIELD" 'var composing = false' =1 'control.composing = f.noteComposeState(' "=$ha_composing" @e \
   E43SEG_ESC "$E43SEG_ESC" 'titleControl.composing' =1 && [ "$ha_composing" -gt 1 ]; then
  ok "E43-6 标题 Esc 组字守卫（m-01）"
else
  bad "E43-6 标题 Esc 组字守卫漂移"
fi

echo "[44] 权限中心（impl_permission_center.md：声明矩阵运行时收口——状态真读/请求正道/本地网络探针/实况深链）"
PERMF=MomentPermissions.swift
# PC44-1 构建接线锁：MomentPermissions.swift 在build-app2.sh 内 ≥22 处（21 遍次级输入 + 自身primary
# 遍），permissions.o 两处（primary 输出+ 链接行）。
# PC44-1 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# PC44-2 状态真读锁：各框架状态读面在新文件内各恰 1（通知走 getNotificationSettings 异步读面；
# 麦克风 recordPermission 读面 1——沿革：原新旧两代读面合计 2，2026-11-30 target 抬
# 硬编清理 A 路：认权限项上下文集派生（日历/提醒逐项在位）。
ha_ek=$(partA eq "$PERMF" 'EKEventStore.authorizationStatus' 'private func refreshOne' 'case .reminders:')
if census @f "$PERMF" 'getNotificationSettings' =1 'authorizationStatus(for: .video' =1 \
   'authorizationStatus(for: .readWrite' =1 'authorizationStatus(for: .addOnly' =1 'recordPermission' =1 \
   'canEvaluatePolicy' =1 'EKEventStore.authorizationStatus' "=$ha_ek" 'areActivitiesEnabled' =1 \
   'locManager.authorizationStatus' =1 && [ "$ha_ek" -gt 1 ]; then
  ok "PC44-2 权限页各项状态真读 API 在位（逐项恰一读面）"
else
  bad "PC44-2 状态真读 API 缺失或重复"
fi
# PC44-3 请求正道锁：请求 API 与权限项一一对应、各恰 1（相册两路 requestAuthorization(for:) 合计恰
# 2；麦克风请求 API 1——沿革：原新旧两代各 1 合计 2，2026-11-30 target
# 硬编清理 A 路：认请求面集派生（相册读/加、浏览器声明/构造、通知状态/请求逐面在位）。
ha_phreq=$(partA eq "$PERMF" 'PHPhotoLibrary.requestAuthorization' 'func request(_ kind: PermKind)' 'case .photoAdd:')
ha_nwb=$(( $(cntAF 'private var lanBrowser: NWBrowser?' "$PERMF") + $(cntAF 'let browser = NWBrowser(' "$PERMF") ))
ha_unuser=$(partA eq "$PERMF" 'UNUserNotificationCenter.current()' 'private func refreshOne' 'func request(_ kind: PermKind)')
if census @f "$PERMF" 'requestWhenInUseAuthorization' =1 'requestAccess(for: .video' =1 \
   'PHPhotoLibrary.requestAuthorization' "=$ha_phreq" 'requestRecordPermission' =1 'evaluatePolicy' =1 \
   'requestFullAccessToEvents' =1 'requestFullAccessToReminders' =1 'NWBrowser' "=$ha_nwb" \
   'UNUserNotificationCenter.current()' "=$ha_unuser" && [ "$ha_phreq" -gt 1 ] && [ "$ha_nwb" -gt 1 ] && [ "$ha_unuser" -gt 1 ]; then
  ok "PC44-3 请求钮与框架请求 API 一一对应（各恰一）"
else
  bad "PC44-3 请求 API 对应关系漂移"
fi
# PC44-4 深链限定锁：openSettingsURLString 全App 仅权限文件 1 处（仅实况 (c) 类可用深链；
# 其余项一律页内请求/状态呈现）。
if census @f MomentPermissionsView.swift 'openSettingsURLString' =1 @f MomentBridgeAdvanced.swift 'openSettingsURLString' =0 @f "$SRC" 'openSettingsURLString' =0 @f "$LIVEOPS" \
   'openSettingsURLString' =0; then
  ok "PC44-4 系统设置深链仅限实况一类（全 App 恰一处）"
else
  bad "PC44-4 深链越界（非 (c) 类不得用深链代替请求）"
fi
# PC44-5 Diag 单点锁：请求结果行同式三处→两处（2026-12-15 PERMREFRESH 改判：通用收口记账并入 apply 单点，余 apply/定位委托两处），进页行恰 1；
# 字号喂点计数 5→4（2026-12-14 页首 intro 存废审计删除，intro 字号喂点随删，余行标题/行注/状态/图标四处）；
# 字号无裸字面（DT 口径：fix_dynamic_type_follow 改判——原「.system(size:
# 硬编清理 A 路：认打点形态集派生（定位字面/通用 token 逐形态在位）。
ha_permreq=$(( $(cntAF 'SET perm request kind=location' "$PERMF") + $(cntAF 'SET perm request kind=\(kind.token)' "$PERMF") ))
if census @f "$PERMF" 'SET perm request kind=' "=$ha_permreq" @f MomentPermissionsView.swift 'SET permissions enter' =1 '\.system\(size: [0-9]' =0E \
   && [ "$(( $(grep -c '\.system(size: f' MomentPermissionsView.swift) + $(grep -c 'FontFactory\.font(size: f' MomentPermissionsView.swift) + $(grep -c 'FontFactory\.font(size: min(f' MomentPermissionsView.swift) ))" = 3 ] && [ "$ha_permreq" -gt 1 ]; then
  ok "PC44-5 权限 Diag 单点（请求结果行 + 进页行）"
else
  bad "PC44-5 权限 Diag 打点漂移"
fi
# PC44-6 设置接线锁：权限子页接线齐备。2026-12-26 改判：入口行移高级页，
# 接线认上下文集（根 Sub/景直达保留、高级 Sub/行/目的地在位、主页行零残留），
# 不锁字面计数。
if python3 - <<'PYEOF'
import pathlib, sys
root = pathlib.Path("MomentSettings.swift").read_text(encoding="utf-8")
adv = pathlib.Path("MomentSettingsAdvanced.swift").read_text(encoding="utf-8")
# 线N改判：入口行认声明表appPermissions行route=.permissions，目的地认SettingsSubPage
decl = pathlib.Path("MomentTextSize.swift").read_text(encoding="utf-8")
ok = ('case .permissions: return "permissions"' in root
      and '"openPermissions"' in root
      and 'key: "appPermissions"' in decl
      and 'route: .permissions' in decl
      and 'case .permissions:' in adv
      and 'PermissionsView(' in adv)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "PC44-6 权限页设置族接线（根路由保留/高级页入口目的地）"
else
  bad "PC44-6 权限页接线缺失"
fi
# PC44-7 声明增补锁：日历/提醒四键 + Bonjour服务在 plist 构造段在位；build 内
# NSCalen-dars/NSReminders 字面各 4 行（plist 2 + 函数 printf 2…函数按 locale 共用、与调用参数无
# 改判（2026-12-09 i18n 单源批）：五语 InfoPlist.strings 生成迁
# scripts/gen_infoplist_strings.py 单源（双链共读，B34-3 锁），
# 构建内日历/提醒字面各余 plist 两键、生成器内各两键，合计仍四。
# 硬编清理 A 路：四处配对恒等（认构建面日历键计数派生）。
ha_nskey=$(cntAF 'NSCalendars' "$SH")
if census @f "$SH" 'NSCalendars' "=$ha_nskey" 'NSReminders' "=$ha_nskey" 'NSBonjourServices' P '_moment._tcp' =1 @f "$PERMF" \
   '_moment._tcp' =1 '\-65570' =1 @f ../../../../scripts/gen_infoplist_strings.py \
   'NSCalendars' "=$ha_nskey" 'NSReminders' "=$ha_nskey" && [ "$ha_nskey" -gt 1 ]; then
  ok "PC44-7 日历/提醒声明 + Bonjour 服务 + 探针常量在位"
else
  bad "PC44-7 声明增补或探针常量漂移"
fi
# PC44-8 文案键锁：perm.* 53 键五包齐全（48→47，2026-12-14 perm.intro 退役清零；47→49，线 J Siri 行 item/note 两键；49→52，扩展融合 faceid 三键+Web 独占 perm.web_note，引用面扩读 Web settings.rs 逐键对账，2026-12-27 改判；52→53，互链 perm.reverse_line 引用面扩读桥设置页，分期二表骨架改判：kind token 认声明表行 id、Web 行键认 permissions.rs 表），且新文件内 Lang.t 引用的每个键五包都在（[9]
# 的引用键检查只扫 MomentApp.swift，此处补扫新文件；动态拼键 perm.item_/note_/status_ 以
if python3 - "$LANGDIR" "$PERMF" MomentSettings.swift MomentSettingsAdvanced.swift MomentPermissionsView.swift MomentBridgeAdvanced.swift MomentBridgeSettings.swift ../../web/src/settings.rs ../../web/src/permissions.rs <<'PYEOF'
import json, re, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs.append(json.load(f))
perm = [k for k in packs[0] if k.startswith("perm.")]
src_all = open(sys.argv[2], encoding="utf-8").read()
kind_src, status_src = src_all.split("enum PermStatus", 1)
kind_tokens = re.findall(r'PermItem\(kind: \.\w+,\s+id: "([^"]+)"', kind_src)
status_tokens = re.findall(r'case \.\w+: return "([^"]+)"', status_src)
static_keys = set(re.findall(r'"(perm\.[a-z_]+)"', src_all))
# 2026-12-26 入口移高级页：perm.* 引用面含高级页文件。
for extra in sys.argv[3:]:
    # Web rsx 内键为转义引号形，认 \\?" 前缀。
    static_keys |= set(re.findall(r'\\?"(perm\.[a-z_]+)\\?"', open(extra, encoding="utf-8").read()))
static_keys = {k for k in static_keys if not k.endswith('_')}
expected = static_keys | {f"perm.item_{t}" for t in kind_tokens} | {f"perm.note_{t}" for t in kind_tokens}
if set(perm) != expected or 'perm.intro' in packs[0]:
    sys.exit(1)
if any(set(p) != set(packs[0]) for p in packs):
    sys.exit(1)
src = open(sys.argv[2], encoding="utf-8").read()
used = set(re.findall(r'Lang\.t\(\s*"([^"]+)"', src))
sys.exit(0 if all(k in packs[0] for k in used) else 1)
PYEOF
then
  ok "PC44-8 perm.* 53 键五包齐 + 新文件引用键齐全（含 Web 独占 web_note/互链 reverse_line）"
else
  bad "PC44-8 perm.* 键缺失或引用键无包"
fi
# PC44-9 Siri 授权守卫锁（线 J）：INPreferences 只在 SiriAuth 单点（MomentSpotlightScene，
# 请求/状态读各恰 1），调用前实签 entitlement 守卫（com.apple.developer.siri 读面在位）、
# 决策行 src=settings-perm；负对照：Moment.entitlements 不预加 Siri 键（profile 未证覆盖
# 前预加即装机回归面，B34-4 同锁）、权限文件不直触 INPreferences（冷启/进页不自动索取，
# 只点按经 SiriAuth.request）；NSSiriUsageDescription 声明在 plist 构造段（B34-1/3 同锁）。
if census @f MomentSpotlightScene.swift 'requestSiriAuthorization' =1 'siriAuthorizationStatus' =1 \
   'com.apple.developer.siri' P 'siri-auth' P 'src=settings-perm' P \
   @f "$PERMF" 'INPreferences' =0 'SiriAuth.request' =1 'SiriAuth.status()' =1 \
   @f Moment.entitlements 'com.apple.developer.siri' =0 \
   @f "$SH" 'NSSiriUsageDescription' P; then
  ok "PC44-9 Siri 授权守卫单点（实签 entitlement 门 + 点按触发 + 声明在位）"
else
  bad "PC44-9 Siri 授权守卫漂移"
fi

echo "[45] 深色模式颜色单源（fix_dark_mode_full.md：正文显式前景/令牌归令/裸色字面普查）"
# DM45-1 裸色字面普查（机制锁）：MomentApp 代码行内(UIColor|Color)(red: 构造恒 6 行，逐个点名——T
# 工厂 2（memoBg 浅支/rgbOf 的 Color 支 + colorOf）与 T 令牌定义 2（fillHighlightUI/fillAccent18UI）
# 2 行）随迁并在开屏文件单源化为 UIColor 动态对合计式，不增棘轮存量）；子锚 35/31 在
SPLASHCODE=$(grep -v '^[[:space:]]*//' "$SPLASH")
SPLASHARTCODE=$(grep -v '^[[:space:]]*//' MomentSplash.swift)
# 硬编清理 A 路：裸色配对恒等（认动态对计数派生）+ 深浅双支在位锚。
ha_splash=$(cntAVF 'UIColor(red:' "$SPLASHCODE")
if census @e SPLASHARTCODE "$SPLASHARTCODE" '35.0 / 255' =1 '31.0 / 255' =1 @e SPLASHCODE "$SPLASHCODE" \
   'Color(red:' "=${ha_splash}F" 'UIColor(red:' "=${ha_splash}F" '35.0 / 255' =1 '31.0 / 255' "=${ha_splash}F" '? UIColor(red: 31.0 / 255' PF ': UIColor(red: 35.0 / 255' PF \
   && [ "$(( $(echo "$CODE" | grep -c 'Color(red:') + $(grep -v '^[[:space:]]*//' "$TOKENS" | grep -c 'Color(red:') + $(echo "$SPLASHARTCODE" | grep -c 'Color(red:') ))" = 5 ] \
   && [ "$(( $(echo "$CODE" | grep -c 'UIColor(red:') + $(grep -v '^[[:space:]]*//' "$TOKENS" | grep -c 'UIColor(red:') ))" = 2 ] && [ "$ha_splash" -gt 1 ]; then
  ok "DM45-1 裸色字面普查 = 主文件白名单 6（工厂 2 / 令牌定义 2 / 开屏艺术 2）+ 开屏文件单源对 2"
else
  bad "DM45-1 裸色字面普查漂移（新增字面须先归令或登记白名单）"
fi
# DM45-2 .white 前景归零 + onAccent 归令在位：填充强调面（accent/danger/warning 胶囊）标签色恒走
# T.onAccent；Color.white 全仓只许配对二维码白底板 1 处合计式、不增棘轮存量。
# 改判（2026-12-08 FailToast 整替徽章）：徽章钮标签 T.onAccent 随浮点退役（toast 文字走
# T.textMain），合计面 onAccent 5→4（+ Rescue 1 用点 = 5 用点）。
# 改判（2026-12-09 行内原子批）：原子面板变体选中 chip + 保存钮
# onAccent ×2，合计面 4→6（+ Rescue 1 = 7 用点）。
# 线V 左滑钮标签 onAccent +1，6→7
# 线 BT 导出子面板主钮改 dialogButtonGlass accent tint 族，标签 onAccent +1，7→8
# 硬编清理 A 路：认强调标签面集派生（各面逐面在位、菜单双面逐面在位）。
# 改判（2026-12-26 插件图标无框）：实况徽章去圆角框底、白字形退役，
# 字形分类/阶段色直显，扩展 .white 例外 1→0 全仓归零。
ha_onaccent=$(( $(partA eqf - 'T.onAccent' MomentSettingsBackup.swift MomentEditorViewPanels.swift MomentExportPanel.swift MomentHomeGrid.swift MomentHomeGridEmpty.swift MomentHomeGridSwipe.swift MomentSettingsAdvanced.swift) + $(partA eq MomentEditorMenus.swift 'T.onAccent' 'slash.link_insert' 'private func submitLinkForm') ))
if census @+ "=$ha_onaccent" 'T\.onAccent' @f "$SRC" @f "$DIAG" @f "$SETALL" @f "$EVIEWALL" @f "$HOMEALL" @. \
   && census @f MomentLiveOpsWidget.swift 'foregroundStyle(\.white)' =0 @f "$RESCUE" 'T\.onAccent' =1 @f MomentBridgeExtUX.swift 'Color\.white' =1 \
   && [ "$(grep -h 'foregroundStyle(\.white)' $(ls ./*.swift | grep -v 'MomentLiveOpsWidget.swift') | wc -l | tr -d ' ')" = 0 ] && [ "$ha_onaccent" -gt 1 ]; then
  ok "DM45-2 .white 前景全仓归零、onAccent 9 用点、二维码白底板单点"
else
  bad "DM45-2 .white 前景回潮或 onAccent/白底板计数漂移"
fi
# DM45-3 正文显式前景（核心机制）：Marks.attributed与 MdRender.attributed 各带 baseColor
# 形参（同签名恒 2 处）、普通 run 恒带 .foregroundColor:baseColor；BlockTextView.baseColorUI
# 单点定义且不增棘轮存量）。改判（2026-12-08 轮3标记继承）：键入属性前景喂点由
# reloadContent 字典字面改 Marks.typingAttributes 派生单点（baseColor 入参同喂、
# Marks 内 .foregroundColor: baseColor 在位），ETEXTALL 锚随机制改指派生消费点。
# 硬编清理 A 路：认双构建器文件集派生（编辑 Marks/MD 渲染逐面在位）。
# 287 W13 改判：Marks 缓存包装拆 attributed/attributedUncached 双默认色形参，
# eqf 恰一改 gef 逐文件至少一 + SRC 零残留（登记文件集不变）。
ha_basecolor=$(partA gef - 'baseColor: UIColor = T.textMainUI' MomentMarks.swift MomentMdViews.swift)
if census @f "$SRC" 'baseColor: UIColor = T.textMainUI' =0 @f "$MARKS" 'baseColor: UIColor = T.textMainUI' P @f "$MDVIEWSALL" 'baseColor: UIColor = T.textMainUI' P \
   && census @f "$MARKS" '.foregroundColor: baseColor' P @f "$ETEXTALL" 'Marks.typingAttributes' P 'static func baseColorUI' P 'baseColor: baseColor'  P @f "$MDVIEWSALL" 'baseColor: T.textMainUI' P && [ "$ha_basecolor" -gt 1 ]; then
  ok "DM45-3 编辑/MD 两构建器显式基准色 + baseColorUI 单点"
else
  bad "DM45-3 正文显式前景机制缺失（深色下正文将恒黑）"
fi
# DM45-4 textColor 死通道退役：reloadContent 不再以 .label 作正文色（该通道不达 attributedText渲染）
# ；textColor 与 typingAttributes 恒由baseColor 同喂。沿革：拆分 B10 后喂点随
if census @f "$SRC" 'tv\.textColor = \.label' =0 @f "$ETEXTALL" 'tv.textColor = baseColor' P; then
  ok "DM45-4 .label 死通道退役、textColor 由 baseColor 同喂"
else
  bad "DM45-4 .label 通道回潮或 textColor 喂点缺失"
fi
# DM45-5 令牌值锁：checkBorder 深值对 Web tokens.css:227（#B5B5BB）；新令牌五件定义在位；
# 消费点归令（doneTextUI / linkBlueUI 双用点 /termText+termBg 各 2 用点）。（term 两腿沿
# 硬编清理 A 路：终端色配对恒等（认文字色计数派生）。
ha_term=$(cntA 'T\.termText' "$DIAGVIEW")
if census @+ =1 'value: T.doneTextUI' @f "$ETEXTALL" @f MomentEditorInline.swift @. \
   && census @f "$TOKENS" 'dyn(0x73737A, 0xB5B5BB)' P 'static var doneTextUI' P 'static var codeBgUI' P  'static var onAccent' P @f "$DIAGVIEW" 'T\.termText' "=$ha_term" 'T\.termBg' "=$ha_term" \
   && [ "$(( $(echo "$CODE" | grep -c 'T\.linkBlueUI') + $(grep -v '^[[:space:]]*//' "$MARKS" | grep -c 'T\.linkBlueUI') + $(grep -v '^[[:space:]]*//' "$ETEXTALL" | grep -c 'T\.linkBlueUI') ))" = 2 ] && [ "$ha_term" -ge 1 ]; then
  ok "DM45-5 checkBorder 深值归正 + 新令牌定义/消费计数齐"
else
  bad "DM45-5 令牌值或归令消费计数漂移"
fi
# DM45-6 斜杠菜单逐项同面：24 命令恒经 slashRow单点渲染（SlashCmds.all 定义在位、rows 引用在位）；
# slashRow 段内前景/底恒令牌（accent/textMain/glassSubtitle/fillHover 四锚齐）且无
# W5 改判：斜杠面板为浮动玻璃面，副标题随线 K 切 glassSubtitle 单源（浅同
# textSecondary/深提亮），锚改认新令牌、旧令牌回潮即红（GLASSSUB 同账）。
# 语义色改判（2026-12-27）：斜杠行图标色自统一 panelIcon 改 slashIconColor
# 按命令语义派生（创作粉/插件紫/连接橙/诊断青/安全绿五别名），段锚前扩含
# 派生函数、五别名逐名在位 + 行内认派生调用，旧统一色回潮即红（负对照腿）。
SLASHROW=$(awk '/private func slashIconColor/,/private func linkFormPanel/' "$EVIEWALL")
if census @f "$EMODELALL" 'static let all' P @e SLASHROW "$SLASHROW" 'slashIconColor(cmd.act)' PF \
   'T\.iconCreate' P 'T\.iconPlugin' P 'T\.iconConnect' P 'T\.iconDiag' P 'T\.iconSafe' P \
   'T\.panelIcon' A 'T\.textMain' P \
   'T\.glassSubtitle' P 'T\.textSecondary' A 'T\.fillHover' P 'Color(red:' A @f "$EVIEWALL" '.overlayCard()' P; then
  ok "DM45-6 斜杠 24 项单点 slashRow 语义色派生全令牌 + 面板 overlayCard"
else
  bad "DM45-6 斜杠行令牌锚缺失或裸字面回潮"
fi
# DM45-7 待办勾选令牌双面同源：编辑面与 MD 预览面的未选标记恒同走 T.checkBorder（用点恒 2）。沿革：
# 拆分 B8 后 MD 预览面用点随 MdBlockView迁 MomentMdViews.swift，计数改判
# 硬编清理 A 路：认双面文件集派生（MD 预览/编辑行逐面在位）。
ha_checkborder=$(partA eqf - 'T.checkBorder' MomentMdBlockViews.swift MomentEditorBlockRow.swift)
if census @+ "=$ha_checkborder" 'T\.checkBorder' @f "$SRC" @f "$MDVIEWSALL" @f "$EVIEWALL" @. && [ "$ha_checkborder" -gt 1 ]; then
  ok "DM45-7 checkBorder 双面同源（编辑 + MD 预览）"
else
  bad "DM45-7 checkBorder 用点漂移"
fi

echo "[46] 文字大小真跟随机制锁（fix_dynamic_type_follow：单源工厂 / 类别 epoch / 语义面收口；[36] 只锁形态、本组锁机制）"
FF46=MomentFontFactory.swift
# DT46-1 字体构造单源：UIFont.systemFont /monospacedSystemFont 构造点全集（去注释行）= 5——工厂
# 3（baseFont 双路 + derivedMono）+ MomentApp 白名单 2（capsuleHeight 未缩放
SF46=0; UM46=0
for f in *.swift; do
  SF46=$((SF46 + $(grep -v '^[[:space:]]*//' "$f" \
    | grep -c 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(')))
  UM46=$((UM46 + $(grep -v '^[[:space:]]*//' "$f" \
    | grep -c 'UIFontMetrics(')))
done
SF46F=$(grep -v '^[[:space:]]*//' "$FF46" \
  | grep -c 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(')
SF46A=$(grep -v '^[[:space:]]*//' "$EVIEWALL" \
  | grep -c 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(')
if [ "$SF46" = 5 ] && [ "$SF46F" = 3 ] \
   && [ "$SF46A" = 2 ] && [ "$UM46" = 2 ]; then
  ok "DT46-1 UIFont 构造单源（全集 5 = 工厂 3 + 白名单 2；UIFontMetrics 仅工厂）"
else
  bad "DT46-1 字体构造点漂移（全集 $SF46 / 工厂 $SF46F / 主 App $SF46A / Metrics $UM46）"
fi
# DT46-2 representable 文本面 adjustsFont 全置真：BlockTextView + MdTextGroupView（主App 2）+
# TitleTextField（1），逐个点名计数。沿革：拆分 B8 后 MdTextGroupView 随 Md 族
# 硬编清理 A 路：认文本面文件集派生（MD 组/编辑文本逐面在位）。
ha_adjusts=$(partA eqf - 'adjustsFontForContentSizeCategory = true' MomentMdTextGroupView.swift MomentEditorText.swift)
if census @+ "=$ha_adjusts" 'adjustsFontForContentSizeCategory = true' @f "$SRC" @f "$MDVIEWSALL" @f "$ETEXTALL" @. \
   && census @f "$TFIELD" 'adjustsFontForContentSizeCategory = true' =1 && [ "$ha_adjusts" -gt 1 ]; then
  ok "DT46-2 三个 representable 文本面 adjustsFont 全置真"
else
  bad "DT46-2 adjustsFont 置真点缺失（编辑器/MD/标题字段）"
fi
# DT46-3 类别 epoch 机制在位：FontHub 监听didChangeNotification 并递增 epoch；编辑器协调器以
# fontEpoch 为失效键、持焦延迟经pendingFontRefresh 在失焦时 reloadContent。
if census @f "$FF46" 'UIContentSizeCategory.didChangeNotification' P 'epoch += 1' P @f "$ETEXTALL" \
   'var fontEpoch = -1' P 'pendingFontRefresh = true' P 'parent.reloadContent(tv)' P 'func reloadContent' P; then
  ok "DT46-3 FontHub epoch 发布 + 编辑器 epoch 失效键 + 失焦补刷在位"
else
  bad "DT46-3 类别变更传播机制缺失"
fi
# DT46-4 语义字体零残留：四文件（主 App / 桥设置 / 救援 / 权限）代码行内 .font(.样式
# 与.font(.system(.样式 两式恒 0——语义样式通道已被真机推翻，全量改走喂点。改判注（fix_
SEM46=0
for f in "$SRC" "$BSET" "$RESCUE" "$PERMF"; do
  SEM46=$((SEM46 + $(grep -v '^[[:space:]]*//' "$f" \
    | grep -cE '\.font\([[:space:]]*\.(caption2|caption|footnote|subheadline|callout|body|headline|title3|title2|title|largeTitle)\b|\.font\([[:space:]]*\.system\([[:space:]]*\.(caption2|caption|footnote|subheadline|callout|body|headline|title3|title2|title|largeTitle)\b')))
done
if [ "$SEM46" = 0 ]; then
  ok "DT46-4 四文件语义字体零残留（全走喂点：ScaledMetric / hub 派生）"
else
  bad "DT46-4 语义字体残留 $SEM46 处（须改走喂点）"
fi
# DT46-5 字形封顶总计数锁（补 DT36-2 分项锁）：min(f<度量>, <槽宽>) 形态全集恒 9，
# 新封顶位点不得静默新增——须先在报告给数（哪一档起封顶）并同步 DT36-2 分项。
# 改判（2026-12-09）：todo 封顶槽宽改走 TodoGeom.iconCap 单源（DT36-2 同锁其值），
# 普查形扩收符号槽宽、全集仍恒 9（数值形 8 + 符号形 1），判据不降。
if census @+ O5 'min(f[0-9]*, \([0-9]*\|TodoGeom\.iconCap\))' @f "$SRC" @f "$SETALL" @f "$EVIEWALL" @.; then
  ok "DT46-5 字形封顶位点全集 5（设置族入 IconToken）（与 DT36-2 分项守恒）"
else
  bad "DT46-5 封顶位点总数漂移（现 $(( $(grep -o 'min(f[0-9]*, \([0-9]*\|TodoGeom\.iconCap\))' "$SRC" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, \([0-9]*\|TodoGeom\.iconCap\))' "$SETALL" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, \([0-9]*\|TodoGeom\.iconCap\))' "$EVIEWALL" | wc -l | tr -d ' ') )) 处）"
fi
# DT46-6 SwiftUI 侧重演算触发三点 + 工厂接线（集合对账版，补丁债偿还批三改判，audit_patch_debt C-6）
# ：旧式以 build-app2.sh 中 MomentFontFactory.swift 出现repay_patch_debt_3.md）。改集合对账：
# primary 集恒等期望集 E（本目录 *.swift具名登记），小组件两遍恒等
# {Widget,红（负对照三组见偿还报告）。Marks.
# DT46-6 改指沿革（线 AI SZ216 拆分）：CompactTitle 迁 MomentSubpageLayout.swift，普查面增读该文件（名集不变）。
DT46OUT=$(python3 - "$SRC" "$SH" . "$DIAG" "$DIAGVIEW" "$MDVIEWSALL" "$SETALL" "$EVIEWALL" "$HOMEALL" "$HHDR" MomentSubpageLayout.swift <<'PYEOF'
import os, re, sys
src_path, sh_path, appdir = sys.argv[1], sys.argv[2], sys.argv[3]
fail = []
cur = None
obs = {}
# 扫描面沿革：拆分 B4 后 ErrBadgeOverlay 迁
# $DIAG（2026-12-08 FailToast 整替后为
# FailToastOverlay，观察点名集同位改名）、
# DiagView/DiagLogPage 迁 $DIAGVIEW，
# 观察点普查扩读两新文件（名集/恰一不变）。
# 其后拆分 B8 后 MdBlockView 随 Md 族迁
for path in [src_path] + sys.argv[4:12]:
    for ln in open(path, encoding="utf-8").read().splitlines():
        m = re.match(r'(?:private\s+)?struct\s+(\w+)', ln)
        if m:
            cur = m.group(1)
        if ln.strip().startswith("//"):
            continue
        if "@ObservedObject private var fontHub = FontHub.shared" in ln:
            obs[cur] = obs.get(cur, 0) + 1
# 123 增补（fix_native_123_verdicts_20261205
# 件 1）：附件条 MdAccessoryBar 自 EVIEWALL
# 尾接文件入普查面、其 FontHub 观察随迁位新
# 设，名集增一（恰一不变）。
want_obs = {"EditorView": 1, "EditorHeaderView": 1,
            "MdBlockView": 1, "ListView": 1,
            "HomeFloatingHeader": 1,
            "FailToastOverlay": 1, "DiagView": 1,
            "DiagLogPage": 1, "CompactTitle": 1,
            "ChromeView": 1, "SectionHeader": 1,
            "SetRow": 1, "ToggleRow": 1,
            "SettingsEmptyCard": 1,
            "SettingsSearchField": 1,
            "SettingsToastModifier": 1,
            "SettingsView": 1,
            "BackupView": 1, "UserGuideView": 1,
            "LanguageView": 1,
            "SettingsContactRow": 1,
            "SettingsVersionRow": 1,
            "HomeMemoCard": 1}  # 272批G：卡面抽 HomeMemoCard 单源（回收复用）自持 FontHub 观察；设置五组重组联系/版本行自持观察（2026-12-27 改判：「关于」行改版本号项、SettingsAboutRow 更名 SettingsVersionRow、观察恰一不变）
if obs != want_obs:
    fail.append(f"observers {obs} != {want_obs}")
WIDGET_ONLY = {"MomentLiveOpsWidget.swift"}
W = {"MomentLiveOpsWidget.swift", "MomentLiveOpsAttributes.swift"}
dir_swift = {f for f in os.listdir(appdir) if f.endswith(".swift")}
E = (dir_swift - WIDGET_ONLY) | {"moment_ffi.swift"}
sh = open(sh_path, encoding="utf-8").read()
parts = sh.split("swift-frontend -frontend -c")
main_prims = []
widget_prims = []
for b in parts[1:]:
    # 第六合流改判：遍命令以 -o 收口，尾段脚本
    # 提及（const-values 桩等）不入遍文件集；
    # AppIntents const-values 抽取遍（IOS27+桩）
    # 单独分类对账，不冒充 widget 遍。
    b = b.split('-o "$OUT/')[0]
    files = set(re.findall(r"([A-Za-z0-9_]+\.swift)", b))
    pm = re.search(r'-primary-file "[^"]*/([A-Za-z0-9_]+\.swift)"', b)
    prim = pm.group(1) if pm else None
    if len(files) > 10:
        main_prims.append(prim)
        if files != E:
            fail.append(
                f"pass primary={prim} input set diff "
                f"missing={sorted(E - files)} extra={sorted(files - E)}")
    elif files == {"MomentIOS27.swift", "stubs.swift"}:
        if prim != "MomentIOS27.swift":
            fail.append(f"const pass primary={prim}")
    else:
        widget_prims.append(prim)
        if files != W:
            fail.append(
                f"widget pass primary={prim} input set "
                f"{sorted(files)} != {sorted(W)}")
if sorted(main_prims) != sorted(E):
    fail.append(
        f"main primaries diff missing="
        f"{sorted(E - set(main_prims))} extra="
        f"{sorted(set(main_prims) - E)} dup="
        f"{sorted(p for p in set(main_prims) if main_prims.count(p) > 1)}")
if sorted(widget_prims) != sorted(W):
    fail.append(f"widget primaries {sorted(widget_prims)} != {sorted(W)}")
for f in fail[:4]:
    print("DT46-6:", f)
if len(fail) > 4:
    print(f"DT46-6: …共 {len(fail)} 处漂移")
sys.exit(1 if fail else 0)
PYEOF
)
DT46CODE=$?
[ -n "$DT46OUT" ] && echo "$DT46OUT" | sed 's/^/  /'
if census @f "$MARKS" 'FontFactory.uiFont(' P && [ "$DT46CODE" = 0 ]; then
  ok "DT46-6 FontHub 观察点名集 + 构建接线集合对账 + dynFont 委托在位"
else
  bad "DT46-6 观察点/构建接线集合漂移或 dynFont 委托缺失"
fi
# DT46-7 根宿主链 hub 派生喂点锁（fix_home_font_hub_follow）：根 ZStack 宿主（StatusBar
# HostingController）整树——ListView + 设置族导航目标全集（SettingsView/SetRow
# 等族（diag_home_system_follow §4 根治：绕开计数逐名守恒、不得被顺手改动。计数口径位、注释行不计）
# 。负对照：摘任一面观察行改判（refactor_math_jsc_svg §3.6）：块级
DT467OUT=$(python3 - "$SRC" "$BSET" "$RESCUE" MomentPermissionsView.swift "$VIDEO" "$IPAGE" "$DIAG" "$DIAGVIEW" "$MDECALL" "$TOKENS" "$MDVIEWSALL" "$BVIEWSALL" "$ETEXTALL" "$SETALL" "$LIBALL" "$EVIEWALL" "$EMODELALL" "$HOMEALL" "$IMGVALL" "$MMVIEWS" MomentSubpageLayout.swift <<'PYEOF'
import re, sys
# 改判（2026-12-08 FailToast 整替徽章）：根宿主面 ErrBadgeOverlay hub 派生喂点 6（f9–f14 面板
# 字号集）随面板退役，FailToastOverlay 喂点 2（f14 文字 / f19 图标），观察恰一不变。
want = {
    "ListView": 12, "FailToastOverlay": 2,
    "DiagView": 7, "DiagLogPage": 2,
    "CompactTitle": 1, "ChromeView": 1,
    "SectionHeader": 1, "SetRow": 2,
    "ToggleRow": 2, "SettingsEmptyCard": 2,
    "SettingsSearchField": 1,
    "SettingsToastModifier": 1,
    "SettingsView": 5, "BackupView": 6,
    "UserGuideView": 2,
    "LanguageView": 2, "BridgeSettingsView": 5,
    "PermissionsView": 2, "RescueView": 5,
    "WatchdogBar": 2,
}
want_sm = {
    "EditorView": 14, "EditorHeaderView": 8,
    "BgSheetView": 4,
    # 123 改判（2026-12-06 复核）：渲染态待办勾选与真型
    # todo 同口径（123 异形归并）给 MdBlockView 增 f22
    # （title2 基准 22、封顶 30），判外面 2 → 3；want_tot
    # 的 MDVIEWS 总量随 6 → 7。逐名守恒口径不变。
    "MdBlockView": 3, "BlockRow": 4,
    "CardBlockView": 6, "GalleryBlockView": 5,
    "ListBlockView": 4, "MdCalloutView": 2,
    "ImgTextBlockView": 5, "AttachmentRow": 3,
    "ImageBlockView": 1, "VideoBlockView": 2,
    "MusicPillView": 1, "MdPreviewView": 1,
    "MdMathView": 1, "AttachmentBlockView": 1,
    "ImagePageView": 1,
    # 改判（2026-12-30 G 线 accessory 化血统）：
    # EditorAccessoryRootView 为 inputAccessoryView
    # 独立 UIHostingController 宿主、不在根 ZStack
    # hub 链，门面 EditorView 不在视图层级其
    # ScaledMetric 不更新，故根视图自带 f10/f11/
    # f12/f13/f14/f20/f28 七喂点经 metrics 数组
    # 喂入门面 backing（下方集合恒等锁全数入账、
    # 序位对账，摘任一喂点/漏喂即红）；判外面
    # 逐名守恒增一员，EVIEWALL 总量 30→37。
    "EditorAccessoryRootView": 7,
    # 123 增补（fix_native_123_verdicts_
    # 20261205 件 1）：附件条 MdAccessoryBar
    # 迁位自带 f13/f15 两喂点（与旧宿主
    # EditorView 同式），逐名守恒增一员。
}
# want_tot/want_sm 沿革（audit_full_20261129
# 批 δ）：ImgTextBlockView +2（D-6 空态图标
# f30/f15）、VideoBlockView +1（D-2/D-3 文案
# f13）——判外面计数随新喂点改判，守恒口径不变。
# 为同面文本喂点的恒等别名（展开 f15 /
want_tot = [0, 0, 0, 0, 2, 1, 0, 0, 0, 0, 6, 25, 0, 0, 0, 37, 0, 0, 1, 1, 0]  # 末位 = MomentSubpageLayout.swift（线 AI SZ216 拆分增读，ScaledMetric 零）；EVIEWALL 位含 accessory 根七喂点（上注血统）
der, obs, sm = {}, {}, {}
fail = []
texts = []
for idx, p in enumerate(sys.argv[1:22]):
    cur = None
    tot = 0
    text = open(p, encoding="utf-8").read()
    texts.append(text)
    for ln in text.splitlines():
        m = re.match(
            r"(?:private\s+)?(struct|final class|class"
            r"|enum|extension|func)\s+(\w+)", ln)
        if m:
            cur = m.group(2) if m.group(1) in (
                "struct", "final class", "class") else None
        if ln.strip().startswith("//"):
            continue
        if "@ScaledMetric(relativeTo" in ln:
            tot += 1
            if cur:
                sm[cur] = sm.get(cur, 0) + 1
        if "FontFactory.scaledSize(" in ln:
            if cur:
                der[cur] = der.get(cur, 0) + 1
        if "@ObservedObject private var fontHub" in ln:
            if cur:
                obs[cur] = obs.get(cur, 0) + 1
    if tot != want_tot[idx]:
        fail.append(
            f"{p} ScaledMetric total {tot} != {want_tot[idx]}")
for name, n in want.items():
    if der.get(name, 0) != n:
        fail.append(f"{name} derived {der.get(name, 0)} != {n}")
    if obs.get(name, 0) != 1:
        fail.append(f"{name} fontHub obs {obs.get(name, 0)} != 1")
    if sm.get(name, 0) != 0:
        fail.append(f"{name} ScaledMetric residue {sm.get(name, 0)}")
for name, n in want_sm.items():
    if sm.get(name, 0) != n:
        fail.append(
            f"{name} ScaledMetric {sm.get(name, 0)} != {n} (判外面守恒)")
# accessory 喂点行为锁（G 线血统）：根视图
# ScaledMetric 声明集 = metrics 喂入集 = 门面
# init backing 赋值集且序位恒等，门面 count
# 门认喂入集长——漏喂/多声明/错序任一即红，
# 不只数总量。负对照：喂入集摘末位必与声明
# 集异（模型自证判别力）。
eview = texts[15]
acc_at = eview.find("struct EditorAccessoryRootView")
acc_seg = eview[acc_at:] if acc_at >= 0 else ""
acc_decl = re.findall(
    r"@ScaledMetric\(relativeTo: \.\w+\)\s+"
    r"private var (\w+)", acc_seg)
feed_m = re.search(r"metrics: \[([^\]]+)\]", acc_seg)
acc_feed = [s.strip() for s in
            feed_m.group(1).split(",")] if feed_m else []
init_at = eview.find("init(accessoryEditor")
init_seg = eview[init_at:init_at + 1200] \
    if init_at >= 0 else ""
acc_init = re.findall(
    r"_(\w+) = ScaledMetric\(wrappedValue: "
    r"m\[(\d+)\]", init_seg)
if acc_feed != acc_decl or not acc_decl:
    fail.append(
        f"accessory metrics feed {acc_feed} "
        f"!= declared {acc_decl}")
if [n for n, _ in acc_init] != acc_feed or \
        [int(i) for _, i in acc_init] != \
        list(range(len(acc_feed))):
    fail.append(
        f"accessory facade backing {acc_init} "
        f"!= feed order {acc_feed}")
if f"m.count == {len(acc_feed)}" not in init_seg:
    fail.append("accessory facade count gate "
                "!= feed length")
if acc_feed[:-1] == acc_decl:
    fail.append("accessory feed negative control "
                "lost discrimination")
for f in fail[:5]:
    print("DT46-7:", f)
if len(fail) > 5:
    print(f"DT46-7: …共 {len(fail)} 处漂移")
sys.exit(1 if fail else 0)
PYEOF
)
DT467CODE=$?
[ -n "$DT467OUT" ] && echo "$DT467OUT" | sed 's/^/  /'
if [ "$DT467CODE" = 0 ]; then
  ok "DT46-7 根宿主链喂点全数 hub 派生 + 每面观察恰一 + ScaledMetric 零残留（判外面计数守恒）"
else
  bad "DT46-7 根宿主链 hub 派生喂点漂移"
fi
# DT46-8 scaledSize 样式名合法集锁（0.9.74 组版本机冒烟实证补）：FontFactory.scaledSize 的style
# 参数类型是 UIFont.TextStyle，其成员集只有 caption1/caption2、title1/title2/title3
DT468OUT=$(python3 - <<'PYEOF'
import glob, re, sys
pat = re.compile(r'scaledSize\([^)]*style: \.(?:caption|title)\)')
fail = []
for f in sorted(glob.glob("*.swift")):
    for i, ln in enumerate(
            open(f, encoding="utf-8").read().splitlines(), 1):
        if ln.strip().startswith("//"):
            continue
        if pat.search(ln):
            fail.append(f"{f}:{i}")
for f in fail:
    print("DT46-8:", f)
if fail:
    print(f"DT46-8: …共 {len(fail)} 处非法样式名")
sys.exit(1 if fail else 0)
PYEOF
)
DT468CODE=$?
[ -n "$DT468OUT" ] && echo "$DT468OUT" | sed 's/^/  /'
if [ "$DT468CODE" = 0 ]; then
  ok "DT46-8 scaledSize 样式名合法集（.caption/.title 禁用，映射 caption1/title1）"
else
  bad "DT46-8 scaledSize 非法样式名（UIFont.TextStyle 无 .caption/.title）"
fi
# DT46-9 legibility 发布量类型锁（同批冒烟实证补）：FontHub.legibility
# 的值类型是UILegibilityWeight（.bold/.regular 所属、iOS 8 起可用）；UITraitLegibilityWeight 是
DT469OUT=$(python3 - <<'PYEOF'
import sys
ff = open("MomentFontFactory.swift", encoding="utf-8").read()
fail = []
if "UITraitLegibilityWeight" in ff:
    fail.append("UITraitLegibilityWeight 出现")
lines = ff.splitlines()
leg_ok = any(
    "var legibility:" in lines[i]
    and "UILegibilityWeight" in lines[i + 1]
    for i in range(len(lines) - 1))
if not leg_ok:
    fail.append("legibility 标注非 UILegibilityWeight")
for f in fail:
    print("DT46-9:", f)
sys.exit(1 if fail else 0)
PYEOF
)
DT469CODE=$?
[ -n "$DT469OUT" ] && echo "$DT469OUT" | sed 's/^/  /'
if [ "$DT469CODE" = 0 ]; then
  ok "DT46-9 legibility 发布量类型恒 UILegibilityWeight（trait 定义类型禁用）"
else
  bad "DT46-9 legibility 类型漂移（须 UILegibilityWeight，禁 UITraitLegibilityWeight）"
fi

echo "[47] 撤销体系机制锁（E2 impl_editor_undo_e2：漏斗单点 / 爆发合并·去重·钳制 / 选区恢复 / 快捷面单轨）"
# E47-1 漏斗单点普查（F-12；点名集版，补丁债偿还批三改判，audit_patch_debt C-11）：undo()/redo()
# 定义各一（EditorModel 漏斗本体）；入口全集逐点点名——成员调用按最••• 菜单行} × {undo, redo}
# 六点恒等；裸点名红（负对照见 repay_patch_debt_3.md）。
E47OUT=$(python3 - "$SRC" "$ETEXTALL" "$EVIEWALL" "$EMODELALL" <<'PYEOF'
import re, sys
from collections import Counter
SRC = open(sys.argv[1], encoding="utf-8").read().splitlines() \
    + open(sys.argv[2], encoding="utf-8").read().splitlines() \
    + open(sys.argv[3], encoding="utf-8").read().splitlines() \
    + open(sys.argv[4], encoding="utf-8").read().splitlines()
fails = []
defs = Counter(); members = Counter(); bare = []
hk_a = next((i for i, l in enumerate(SRC) if "func handleKey" in l), -1)
hk_b = len(SRC)
for i in range(hk_a + 1, len(SRC)):
    if re.match(r"    func ", SRC[i]):
        hk_b = i
        break
ANCH = [("override func undo()", "gesture"),
        ("override func redo()", "gesture"),
        ("onUndoKey: { isRedo in", "title"),
        ('Lang.t("menu.undo")', "menu"),
        ('Lang.t("menu.redo")', "menu")]
for i, l in enumerate(SRC):
    if l.strip().startswith("//"):
        continue
    m = re.match(r"\s*func (undo|redo)\(\)", l)
    if m:
        defs[m.group(1)] += 1
    for kind in ("undo", "redo"):
        if f".{kind}()" in l:
            who = None
            for j in range(i, -1, -1):
                hit = [n for p, n in ANCH if p in SRC[j]]
                if hit:
                    who = hit[0]
                    break
            members[f"{who}.{kind}"] += 1
    m = re.match(r"\s*(undo|redo)\(\)\s*$", l)
    if m:
        bare.append((m.group(1), hk_a <= i < hk_b))
if defs != Counter({"undo": 1, "redo": 1}):
    fails.append(f"defs {dict(defs)}")
want = Counter({"gesture.undo": 1, "gesture.redo": 1,
                "title.undo": 1, "title.redo": 1,
                "menu.undo": 1, "menu.redo": 1})
if members != want:
    fails.append(f"members {dict(members)}")
# W5 改判：handleKey 内 Cmd+Y 与 Cmd+Shift+Z 已合并单 redo 支（条件
# keyboardY || shift），裸序列 redo/undo 两点即全集；条件两锚同锁防合并支退化。
hk_seg = "\n".join(SRC[hk_a:hk_b])
if [k for k, _ in bare] != ["redo", "undo"] \
        or not all(s for _, s in bare) \
        or ".keyboardY" not in hk_seg \
        or ".contains(.shift)" not in hk_seg:
    fails.append(f"bare {bare}")
for f in fails:
    print("E47-1:", f)
sys.exit(1 if fails else 0)
PYEOF
)
E47CODE=$?
[ -n "$E47OUT" ] && echo "$E47OUT" | sed 's/^/  /'
if [ "$E47CODE" = 0 ]; then
  ok "E47-1 撤销漏斗单点：定义点名 + 六入口点名集 + 裸调用序列守恒"
else
  bad "E47-1 漏斗入口全集漂移（见上 E47-1 行）"
fi
# E47-2 核心在位 + 旧栈零残留（F-10）：模型只持一台 UndoHistoryCore；旧两裸数组与上限 50 字面清零；
# 合并窗 0.6 与上限 100 常量在核心文件单点声明。
if census @f "$EMODELALL" 'UndoHistoryCore<' =1 @f "$SRC" 'private var undoStack' =0 'undoStack.count > 50' \
   =0 @f "$UNDO" 'undoBurstWindow: Double = 0.6' P 'undoStackCap = 100' P && [ -f "$UNDO" ]; then
  ok "E47-2 UndoHistoryCore 单点持有 + 旧栈/上限 50 零残留 + 常量 0.6/100 在位"
else
  bad "E47-2 撤销核心在位/旧栈残留/常量缺失"
fi
# E47-3 核心行为表驱动：MomentUndo.swift 与内嵌断言体一起以宿主 swiftc 编译运行——
# 爆发合并（一段键入一撤回整段）、幻影去重、101 步钳制（栈 100 + 最旧出栈）、选区往（断言体与
# impl_editor_undo_e2.md 规则表同.md）。
E47D=$(mktemp -d)
cat > "$E47D/main.swift" <<'UNDOEOF'
// E2 撤销核心行为表驱动（verify [47] E47-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 爆发合并 + 撤销链
var h = UndoHistoryCore<String>()
var r = h.recordOpBoundary(payload: "S0", key: "S0",
                           sel: UndoSel(blockId: "b1",
                                        location: 0,
                                        length: 0))
check(r == .pushed && h.undoDepth == 1, "anchor pushed")
r = h.noteTextWillChange(entry: { ("S0", "S0") },
                         sel: nil, now: 100.0)
check(r == .deduped && h.undoDepth == 1, "burst start dedup")
r = h.noteTextWillChange(entry: { ("S1", "S1") },
                         sel: nil, now: 100.3)
check(r == .withinBurst && h.undoDepth == 1, "burst merge 1")
r = h.noteTextWillChange(entry: { ("S2", "S2") },
                         sel: nil, now: 100.5)
check(r == .withinBurst && h.mergedCount == 2,
      "burst merge 2")
r = h.noteTextWillChange(entry: { ("S3", "S3") },
                         sel: nil, now: 101.2)
check(r == .pushed && h.undoDepth == 2, "burst next step")
var t = h.performUndo(currentPayload: "S4",
                      currentKey: "S4", currentSel: nil)
check(t?.payload == "S3" && h.canRedo, "undo to S3")
t = h.performUndo(currentPayload: "S3",
                  currentKey: "S3", currentSel: nil)
check(t?.payload == "S0", "undo to S0 one-shot")
t = h.performUndo(currentPayload: "S0",
                  currentKey: "S0", currentSel: nil)
check(t == nil, "undo empty nil")

// 去重幻影：两次同态边界记录只入一
var h2 = UndoHistoryCore<String>()
_ = h2.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
let r2 = h2.recordOpBoundary(payload: "A", key: "A",
                              sel: nil)
check(r2 == .deduped && h2.undoDepth == 1
      && h2.dedupedCount == 1, "phantom dedup")

// 上限钳制：101 个相异返回点 → 栈 100、最旧出栈
var h3 = UndoHistoryCore<String>()
for i in 0...100 {
    _ = h3.recordOpBoundary(payload: "k\(i)",
                            key: "k\(i)", sel: nil)
}
check(h3.undoDepth == undoStackCap && h3.clampedCount == 1,
      "clamp depth")
let top3 = h3.performUndo(currentPayload: "now",
                          currentKey: "now",
                          currentSel: nil)
check(top3?.payload == "k100", "clamp top newest")
var last: UndoEntry<String>?
while let e = h3.performUndo(
    currentPayload: "x",
    currentKey: "x\(h3.undoDepth)",
    currentSel: nil) {
    last = e
}
check(last?.payload == "k1", "clamp oldest evicted k0")

// 选区往返：条目附选区经撤销保全、重做带回
var h4 = UndoHistoryCore<String>()
let sel = UndoSel(blockId: "b1", location: 3,
                  length: 2)
_ = h4.recordOpBoundary(payload: "P0", key: "P0",
                        sel: sel)
let u4 = h4.performUndo(currentPayload: "P1",
                        currentKey: "P1",
                        currentSel: UndoSel(
                            blockId: "b1", location: sel.location + sel.length,
                            length: 0))
check(u4?.sel == sel, "undo restores sel")
let r4 = h4.performRedo(currentPayload: "P0",
                        currentKey: "P0",
                        currentSel: u4?.sel)
check(r4?.payload == "P1"
      && r4?.sel?.location == sel.location + sel.length, "redo returns sel")

// 新编辑清重做尾
var h5 = UndoHistoryCore<String>()
_ = h5.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = h5.performUndo(currentPayload: "B",
                   currentKey: "B", currentSel: nil)
check(h5.canRedo, "redo armed")
_ = h5.noteTextWillChange(entry: { ("A", "A") },
                          sel: nil, now: 10.0)
check(!h5.canRedo, "new edit clears redo")

// 断链：结构记录后文本馈入不得命中合并窗
var h6 = UndoHistoryCore<String>()
_ = h6.noteTextWillChange(entry: { ("A", "A") },
                          sel: nil, now: 50.0)
_ = h6.recordOpBoundary(payload: "B", key: "B",
                        sel: nil)
let r6 = h6.noteTextWillChange(entry: { ("C", "C") },
                               sel: nil,
                               now: 50.2)
check(r6 == .pushed && h6.mergedCount == 0,
      "op boundary breaks chain")

// 选区替换断链（EDT-14 步 5 复刻，fix_undo_
// step5_selection.md）：锚→爆发→撤→重做→再
// 撤→续键起链，窗内非空替换恒起新返回点、
// 续键并入替换步、一撤恰回替换前态且条目
// 选区 = 被替换范围（旧行为：替换被爆发链
// 吞并、一撤多退一层、选区落爆发锚点）。
var h7 = UndoHistoryCore<String>()
let selA = UndoSel(blockId: "b", location: 5,
                   length: 0)
let selR = UndoSel(blockId: "b", location: 1,
                   length: 2)
_ = h7.recordOpBoundary(payload: "B", key: "B",
                        sel: selA)
_ = h7.noteTextWillChange(entry: { ("B", "B") },
                          sel: selA, now: 200.0)
_ = h7.noteTextWillChange(entry: { ("Bx", "Bx") },
                          sel: nil, now: 200.2)
var t7 = h7.performUndo(currentPayload: "B1",
                        currentKey: "B1",
                        currentSel: nil)
check(t7?.payload == "B", "h7 undo burst")
t7 = h7.performRedo(currentPayload: "B",
                    currentKey: "B",
                    currentSel: selA)
check(t7?.payload == "B1", "h7 redo burst")
t7 = h7.performUndo(currentPayload: "B1",
                    currentKey: "B1",
                    currentSel: nil)
check(t7?.payload == "B", "h7 undo again")
let rj = h7.noteTextWillChange(
    entry: { ("B", "B") }, sel: selA, now: 201.0)
check(rj == .pushed && !h7.canRedo
      && h7.undoDepth == 1,
      "h7 append restarts chain, clears redo")
let rr = h7.noteTextWillChange(
    entry: { ("B2", "B2") }, sel: selR,
    now: 201.3, breaksBurst: true)
check(rr == .pushed && h7.undoDepth == 2,
      "h7 replace breaks burst in window")
let ra = h7.noteTextWillChange(
    entry: { ("B3", "B3") }, sel: nil, now: 201.5)
check(ra == .withinBurst && h7.undoDepth == 2,
      "h7 next key merges into replace step")
t7 = h7.performUndo(currentPayload: "B3",
                    currentKey: "B3",
                    currentSel: nil)
check(t7?.payload == "B2" && t7?.sel == selR,
      "h7 one undo = pre-replace + replaced sel")

// 对照：零长插入（breaksBurst=false）窗内仍
// 合并，纯插入口径不因替换断链而变。
var h8 = UndoHistoryCore<String>()
_ = h8.noteTextWillChange(entry: { ("B", "B") },
                          sel: selA, now: 300.0)
let r8 = h8.noteTextWillChange(
    entry: { ("B2", "B2") }, sel: nil, now: 300.3)
check(r8 == .withinBurst && h8.undoDepth == 1,
      "h8 plain insert still merges")

// 去重 sel 刷新（fix_undo_redo_apply）：会话
// 锚以待定 sel 入栈（落点未落位、如 @0+0），
// 爆发首键馈入同 key 去重——栈顶条目 sel 须
// 被馈入的真值 sel 刷新（撤销恢复落点据
// 此）；载荷/深度不变；nil sel 不覆有。
var h9 = UndoHistoryCore<String>()
let selStale = UndoSel(blockId: "b1", location: 0,
                       length: 0)
let selTrue = UndoSel(blockId: "b1", location: 7,
                      length: 0)
_ = h9.recordOpBoundary(payload: "A", key: "A",
                        sel: selStale)
let r9 = h9.noteTextWillChange(
    entry: { ("A", "A") }, sel: selTrue, now: 400.0)
check(r9 == .deduped && h9.undoDepth == 1,
      "h9 burst start dedup")
let t9 = h9.performUndo(currentPayload: "A1",
                        currentKey: "A1",
                        currentSel: nil)
check(t9?.payload == "A" && t9?.sel == selTrue,
      "h9 dedup refreshes anchor sel")
var h10 = UndoHistoryCore<String>()
_ = h10.recordOpBoundary(payload: "A", key: "A",
                         sel: selTrue)
_ = h10.noteTextWillChange(
    entry: { ("A", "A") }, sel: nil, now: 500.0)
let t10 = h10.performUndo(currentPayload: "A1",
                          currentKey: "A1",
                          currentSel: nil)
check(t10?.sel == selTrue,
      "h10 nil sel does not erase")

// 跨段选区往返（线X C2 项6）：单段便利构造
// end==start 向后兼容；跨段 sel 经撤销保全、
// 重做落接合光标、再撤销经 selBefore 转存
// 仍回跨段 sel（往返对称）；派生面在位时重
// 做落点认派生接合位、不认实时抓取缺席。
let selSingle = UndoSel(blockId: "b1", location: 2,
                        length: 3)
check(!selSingle.isCrossSegment
      && selSingle.endBlockId == "b1"
      && selSingle.endLocation == selSingle.location + selSingle.length,
      "h11 single-seg end==start compat")
let selSpan = UndoSel(blockId: "b1", location: 2,
                      endBlockId: "b3", endLocation: 1)
check(selSpan.isCrossSegment && selSpan.length == 0,
      "h11 span sel shape")
var h11 = UndoHistoryCore<String>()
_ = h11.recordOpBoundary(payload: "S0", key: "S0",
                         sel: selSpan)
let junction = UndoSel(blockId: "b1", location: 4,
                       length: 0)
let u11 = h11.performUndo(currentPayload: "S1",
                          currentKey: "S1",
                          currentSel: junction)
check(u11?.payload == "S0" && u11?.sel == selSpan,
      "h11 undo restores span sel")
let r11 = h11.performRedo(currentPayload: "S0",
                          currentKey: "S0",
                          currentSel: selSpan)
check(r11?.payload == "S1" && r11?.sel == junction,
      "h11 redo lands junction")
let u11b = h11.performUndo(currentPayload: "S1",
                           currentKey: "S1",
                           currentSel: junction)
check(u11b?.sel == selSpan,
      "h11 second undo span sel via selBefore")
var h12 = UndoHistoryCore<String>()
h12.selDeriver = { _, _ in junction }
_ = h12.recordOpBoundary(payload: "S0", key: "S0",
                         sel: selSpan)
_ = h12.performUndo(currentPayload: "S1",
                    currentKey: "S1", currentSel: nil)
let r12 = h12.performRedo(currentPayload: "S0",
                          currentKey: "S0",
                          currentSel: nil)
check(r12?.sel == junction,
      "h12 derived junction without live sel")
let d12 = undoDerivedSels(blockId: "b1",
                          before: "ABselH",
                          after: "ABPAYH")
check(d12?.before == UndoSel(blockId: "b1",
                             location: 2, length: 3)
      && d12?.after == UndoSel(blockId: "b1",
                               location: 5,
                               length: 0),
      "h12 single-unit derive unchanged")

if failures == 0 {
    print("UNDO_CORE_PASS")
} else {
    print("UNDO_CORE_FAIL \(failures)")
    exit(1)
}
UNDOEOF
SWIFTC47=""
for c47 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c47" ] && [ -x "$c47" ]; then
    SWIFTC47="$c47"; break
  fi
done
if [ -n "$SWIFTC47" ] \
   && "$SWIFTC47" -O -o "$E47D/undo_test" \
        "$UNDO" "$E47D/main.swift" 2>"$E47D/err.log" \
   && [ "$("$E47D/undo_test" 2>/dev/null)" = "UNDO_CORE_PASS" ]; then
  ok "E47-3 核心行为表驱动全过（合并/去重/钳制/选区往返/断链/替换断链/去重选区刷新）"
else
  bad "E47-3 核心行为表驱动失败（swiftc=$SWIFTC47，详见编译/运行输出）"
  sed 's/^/    E47-3: /' "$E47D/err.log" | head -5
  "$E47D/undo_test" 2>/dev/null | sed 's/^/    E47-3: /' | head -5
fi
rm -rf "$E47D"
# E47-4 选区恢复接线（F-11）：restoreSelection单点 + 待投递选区长度字段与消费面在位
# +文本单元查找（顶层块/列表项）与兜底落点。沿革：拆分 B10 后消费两支随 BlockTextView
if census @f "$EMODELALL" 'func restoreSelection' =1 'var pendingSelectionLength' =1 'private func textUnit' \
   P 'private func firstTextUnit' P @f "$ETEXTALL" 'ed.pendingSelectionLength = 0' =1; then  # 存量锁漂移改判（基线 f8eee36d 实测 1，smoke 全量定因）
  ok "E47-4 选区恢复单点 + 选区长度投递/消费两支 + 单元查找/兜底在位"
else
  bad "E47-4 选区恢复接线缺失"
fi
# E47-5 快捷面单轨接线（F-12）：正文与标题两视图 undoManager 覆写各一；三指手势经转发面投递；Cmd+Z
# 拦截在正文 handleKey 与标题 TitleField 两处；标题回调 onUndoKey 定
if census @f "$ETEXTALL" 'override var undoManager' =1 'final class EngineUndoManager' =1 @f "$TFIELD" \
   'override var undoManager' =1 '.keyboardZ' P 'var onUndoKey' P @f "$EMODELALL" '.keyboardZ' P @f \
   "$EVIEWALL" 'onUndoKey:' P; then
  ok "E47-5 单轨接线：undoManager 正文转发/标题钉 nil + 三指经转发面 + Cmd+Z 两面 + 标题回调"
else
  bad "E47-5 快捷面单轨接线缺失"
fi
# E47-6 检查点接线（F-10 馈入面）：feedUndo-Checkpoint 定义 1 + 调用 4（代码块换行/Shift+Enter
# 软换行/末尾兜底/MD 续行——普通文本放行点全集）；模型与核心的 noteTextWillChange改判沿革（0.9.123
# 合流）：F10 回车分工（dbcf84b8）新增 MD 续行放行点——续行回 true 后放行原生插入前同式馈入检查点，
# 放行点全集 3→4 调用、总数 4→5 据实改判（锁判据「放行点全集 + 馈入单点」不变）。
# 硬编清理 A 路：认检查点上下文集派生（定义/代码块换行/软换行/MD 续行/末尾兜底逐点在位）。
ha_feedundo=$(partA eq MomentEditorTextCoordinator.swift 'feedUndoCheckpoint(' 'private func feedUndoCheckpoint(' 'if parent.block.type == "codeBlock" {' 'if text == "\n",' 'if ed.mdEnterPerform' 'if text.isEmpty && range.location == 0' '@end:func handlePasteImage')
if census @f "$ETEXTALL" 'feedUndoCheckpoint(' "=$ha_feedundo" @f "$EMODELALL" 'func noteTextWillChange' =1 @f "$UNDO" \
   'func noteTextWillChange' =1 && [ "$ha_feedundo" -gt 1 ]; then
  ok "E47-6 撤销检查点：放行点全集 4 调用 + 馈入单点（模型/核心各一）"
else
  bad "E47-6 检查点接线漂移（feedUndoCheckpoint=$(grep -c 'feedUndoCheckpoint(' "$ETEXTALL")）"
fi
# E47-7 Diag 结果量：去重/钳制事件行 + undo/redo 行携合并/去重累计计数（两行）。
# 0.9.62沿革（AUD-E-05①）：dedup/clamp 事件行原由EditorModel 代记（「EDIT undo dedup skip」/
# 硬编清理 A 路：认 undo/redo 双行上下文集派生。
ha_merged=$(partA eq "$EMODELALL" 'merged=\(history.mergedCount)' 'func undo()' 'func redo()')
if census @f "$EMODELALL" 'EDIT undo core ' =1 'merged=\\(history.mergedCount)' "=$ha_merged" && [ "$ha_merged" -gt 1 ]; then
  ok "E47-7 Diag 结果量在位（引擎事件承接行 + undo/redo 累计计数）"
else
  bad "E47-7 Diag 结果量缺失"
fi
# E47-9 统一事务捕获（fix_ios_undo_blocks）：落盘漏斗 scheduleSave/saveNow 基线差分记账
# + 快照全集含背景 + 步进呈现直达。负对照：删 capture 调用/背景键/presentRun 任一即红。
if census @f "$EMODELALL" 'func captureHistoryBaseline' =1 \
   'captureHistoryBaseline(via: "scheduleSave")' =1 \
   'captureHistoryBaseline(via: "saveNow")' =1 \
   'captureHistoryBaseline(via: "undo")' =1 \
   '"bgColor": bgColor' P '"bgImage": bgImageFileId' P \
   'reason: "undo")' P 'reason: "redo")' P \
   'EDIT undo capture via=' P; then
  ok "E47-9 统一事务捕获 + 快照背景全集 + 步进呈现直达在位"
else
  bad "E47-9 统一事务捕获接线缺失"
fi
# E47-8 构建接线（仿 PC44-1）：MomentUndo.swift在 build-app2.sh 全遍登记（24 处 = 各遍输入 +
# primary 遍）且 undo.o 恰 2 处（自有primary 遍产出 + 主链接行）。F-09
# 一期新增（impl_cross_block_selection_p1.md /fix_statusbar_sampling.md /fix_image_card_load.md
# /fix_statusbar_dynamic.md 沿革，同 DT46-6 all.md 沿革）；其后快照恢复批增 bridge_
# E47-8 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# E47-9 选区替换断链接线（EDT-14 步 5 根治，fix_undo_step5_selection.md）：核心 noteText-WillChange
# 携 breaksBurst 形参（注释/声明/合并窗守卫共 3 处），模型馈入面按被替换范
# 硬编清理 A 路：认三形态分解派生（注释/形参/守卫逐形态在位）。
ha_breaks=$(( $(cntAF '/// breaksBurst' "$UNDO") + $(cntAF 'breaksBurst: Bool = false' "$UNDO") + $(cntAF 'if !breaksBurst' "$UNDO") ))
if census @f "$UNDO" 'breaksBurst' "=$ha_breaks" @f "$EMODELALL" 'breaksBurst: range.length > 0' =1 && [ "$ha_breaks" -gt 1 ]; then
  ok "E47-9 替换断链接线：核心形参/守卫 + 模型按非空范围传参"
else
  bad "E47-9 替换断链接线漂移（UNDO breaksBurst=$(grep -c 'breaksBurst' "$UNDO") SRC传参=$(grep -c 'breaksBurst: range.length > 0' "$EMODELALL")）"
fi

echo "[48] U4b 撤销回路场景（EDT-14 undo_redo_roundtrip，定案 impl_uitest_u4b.md / 矩阵 EDT-14）"
# U4b-1 场景注册全集：目录含 undo_redo_roundtrip且八景名全在位（S1 + U4a 六景 + 本景），
# 场景本体枚举在位。
u4bok=1
for s in 'undo_redo_roundtrip' 'UITestScenarioUndoRedo' \
         'title_capsule_reedit' 'title_capsule_reedit_compact' \
         'title_caret_assert' 'title_commit_escape' \
         'done_capsule_cycle' 'md_dual_state' \
         'block_type_matrix'; do
  echo "$ucode" | grep -q "$s" || u4bok=0
done
if [ "$u4bok" = 1 ]; then
  ok "U4b-1 场景注册全集（八景，undo_redo_roundtrip 在位）"
else
  bad "U4b-1 场景注册缺名"
fi
# U4b-2 被测面接线：场景经漏斗与检查点喂入（undo()/redo() 直调漏斗、noteTextWillChange检查点、
# toggleTodoChecked 压栈源），不另造第二历史。
if census @e ucode "$ucode" 'ed.undo()' P 'ed.redo()' P 'noteTextWillChange(' P 'toggleTodoChecked(todo)' P; then
  ok "U4b-2 场景被测面 = E2 漏斗 + 检查点（无第二历史）"
else
  bad "U4b-2 场景未接漏斗/检查点"
fi
# U4b-3 断言锚：六面判据字面在位（合并计数/focus 回读串/幻影行/钳制深/余栈步行/单消费计数）。
# 改指沿革（fix_undo_redo_apply）：幻影面判后场景不再数 dedup 行（判据 = barrier 跳
u4bok=1
for s in 'burst_merged_4' 'focus_restored_sel' \
         'EDIT undo barrier' 'depth=100' \
         'EDIT undo 余栈' 'single_undo_one_line'; do
  echo "$ucode" | grep -q "$s" || u4bok=0
done
if [ "$u4bok" = 1 ]; then
  ok "U4b-3 六面断言锚在位（合并/选区/幻影/钳制/步行/单消费）"
else
  bad "U4b-3 断言锚缺失"
fi
# U4b-4 矩阵对应：EDT-14 行已回写 undo_redo_roundtrip 已覆盖（矩阵维护纪律：场景增删先改矩阵）。
# 沿革：矩阵 2026-12-02 随文档归档批移入 docs/archive/selftest/，
# 2026-12-20 线 BD 主题合并删矩阵全集、登记行恢复入 selftest.md 登记节（线 BH）。
MATRIX=../../../../docs/archive/selftest.md
if grep 'EDT-14' "$MATRIX" | grep -q 'undo_redo_roundtrip' \
   && grep 'EDT-14' "$MATRIX" | grep -q '已覆盖'; then
  ok "U4b-4 矩阵 EDT-14 行与场景对应（已覆盖回写）"
else
  bad "U4b-4 矩阵 EDT-14 行未回写"
fi

echo "[49] 签名面 AMFI 门（fix_install_signing_0958：0.9.58 起 macho-entitle 嵌坏签名面——LC 页哈希失效 + 签名区溢出 __LINKEDIT——而旧 verify 只回读 slot-5 自写值全程绿灯；本组锁根治三件）"
ENTOOL="$HOME/workspace/ios-tools/macho_entitle.py"
# tree 侧无 workspace 检出：回退部署态工具（同一脚本、
# 组版前已同步新版并对账哈希，见 release_0.9.60）。
[ -f "$ENTOOL" ] || ENTOOL="$HOME/ios-native/bin/macho-entitle"
# SG49-1 工具面：validate 全量校验存在、embed 收尾自调 validate、__LINKEDIT 同步逻辑在位。
# 沿革（2026-12-06，R52）：工具实现重构后函数名与签名已变——旧断言 find_linkedit / validate(path,
# info_path)
# W5 改判：工具双版并存（本机 workspace 版 embed 自调 validate(path, info_path)
# + find_linkedit；tree 部署版 validate(bin_path, info_path) + _linkedit_fields），
# 锚改认语义三件：validate 定义、embed 段内自调 validate(*, info_path)、
# __LINKEDIT 定位 helper 定义 + 签名区内含判据，任一版缺件即红。
if [ -f "$ENTOOL" ] && python3 - "$ENTOOL" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
emb = src[src.find("def embed("):]
emb = emb[:emb.find("\ndef ", 1)] if "\ndef " in emb[1:] else emb
ok = ("def validate(path" in src
      and re.search(r"validate\(\w+, info_path\)", emb)
      and re.search(r"def (find_linkedit|_linkedit_fields)\(", src)
      and "not inside __LINKEDIT" in src)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SG49-1 macho-entitle validate 在位且 embed 自调（AMFI 口径非自读）"
else
  bad "SG49-1 macho-entitle validate/embed 自调缺失"
fi
# SG49-2 构建双门：主程序与 appex 在 entitle 后各有一道显式 validate 硬门（set -e 中断构建）。
# 改判沿革（0.9.61 装机根治）：计数口径不变（脚本内调用点恰两处），但 appex 一道自本版起位于
# 硬编清理 A 路：认双门分解派生（主程序/appex 逐门在位）。
ha_validate=$(( $(cntAF '"$ENTITLE" validate "$APP/Moment"' "$SH") + $(cntAF '"$ENTITLE" validate "$APPEX/MomentLiveOpsWidget"' "$SH") ))
if census @f "$SH" '"$ENTITLE" validate' "=$ha_validate" && [ "$ha_validate" -gt 1 ]; then
  ok "SG49-2 build-app2.sh validate 硬门恰两处（主程序恒行 + appex 门控内）"
else
  bad "SG49-2 validate 硬门数漂移（应为 2）"
fi
# SG49-3 appex 版本单源同步：拷入后以主程序Info.plist 回写两键的步骤在位（静态 plist
# 版本冻结脱钩的根治）。改判沿革（0.9.61）：该步骤随 appex 拷入块一并受 BUNDLE_WIDGET_EXT 门控，
if census @f "$SH" 'appex_plist' P 'plistlib' P; then
  ok "SG49-3 appex 版本同步步骤在位（主程序 Info.plist 单源；随捆绑开关门控）"
else
  bad "SG49-3 appex 版本同步步骤缺失"
fi
# SG49-4 validate 行为对照（新增，补丁债偿还批三，audit_patch_debt C-13）：SG49-1/2/3皆在位锁——
# 校验逻辑被掏空成自读自写、文本仍可全绿（0.9.58 事故的断言面）。本条以本物缺失判红（fail-closed，
# 与 [5] 产物面口径一致）。负对照（空心 validate 替身必红）见 repay_patch_debt_3.md。
if [ -f "$APPB/Moment" ] && [ -f "$ENTOOL" ]; then
  SG49TMP=$(mktemp -d)
  cp "$APPB/Moment" "$SG49TMP/good.bin"
  cp "$APPB/Moment" "$SG49TMP/badA.bin"
  cp "$APPB/Moment" "$SG49TMP/badB.bin"
  python3 - "$SG49TMP" <<'PYEOF'
import struct, sys
d = sys.argv[1]
b = bytearray(open(f"{d}/badA.bin", "rb").read())
b[100] ^= 0xFF
open(f"{d}/badA.bin", "wb").write(b)
b = bytearray(open(f"{d}/badB.bin", "rb").read())
ncmds = struct.unpack_from("<I", b, 16)[0]
off = 32
for _ in range(ncmds):
    cmd, size = struct.unpack_from("<II", b, off)
    if cmd == 0x1d:
        ds = struct.unpack_from("<I", b, off + 12)[0]
        struct.pack_into("<I", b, off + 12, ds + 0x10000)
    off += size
open(f"{d}/badB.bin", "wb").write(b)
PYEOF
  python3 "$ENTOOL" validate "$SG49TMP/good.bin" >/dev/null 2>&1
  SG49G=$?
  python3 "$ENTOOL" validate "$SG49TMP/badA.bin" >/dev/null 2>&1
  SG49A=$?
  python3 "$ENTOOL" validate "$SG49TMP/badB.bin" >/dev/null 2>&1
  SG49B=$?
  rm -rf "$SG49TMP"
  if [ "$SG49G" = 0 ] && [ "$SG49A" != 0 ] && [ "$SG49B" != 0 ]; then
    ok "SG49-4 validate 行为对照（好样本过/页哈希坏样本拒/签名区溢出拒）"
  else
    bad "SG49-4 validate 行为对照失败（good=$SG49G badA=$SG49A badB=$SG49B）"
  fi
else
  bad "SG49-4 产物二进制或签名工具缺失（行为对照无样本）"
fi
# SG49-5 构建前置硬停（2026-12-03 审计 E-B3 根治）：macho-entitle 缺失时 build-app2.sh
# 须在入口硬停（FATAL + exit 1），旧「echo 后继续产出无entitlements 包」的回退口径不得在位。
# 锁的是机制
if census @f "$SH" 'FATAL: macho-entitle NOT found' P 'bundle without entitlements' A 'no entitle tool' A; then
  ok "SG49-5 macho-entitle 缺失构建前置硬停在位（旧 echo 继续口径退场）"
else
  bad "SG49-5 macho-entitle 前置硬停缺失或旧回退口径残留"
fi

# （退役存根：无断言。）

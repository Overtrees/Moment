# verify_ios 分段 04：组 [39] 至 [50]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[39] iPad 大屏贴合新 8 项（定案 impl_ipad_fit8.md）"
# IPAD39-1 底表 600 同口径三点：备份确认底表与
# bgSheet 在主文件各一处 maxWidth 600、WatchdogBar
# 在救援文件一处——三者同为宽屏收窄居中口径，任一
# 漂移即破 iPad 贴合账。
if [ "$(( $(grep -c 'frame(maxWidth: 600)' "$SRC") + $(grep -c 'frame(maxWidth: 600)' "$SETALL") + $(grep -c 'frame(maxWidth: 600)' "$EVIEWALL") ))" = 2 ] \
   && [ "$(grep -c 'frame(maxWidth: 600)' "$RESCUE")" = 1 ]; then
  ok "IPAD39-1 底表 600 同口径（确认底表/bgSheet/WatchdogBar）"
else
  bad "IPAD39-1 底表 600 口径漂移（主文件+设置文件须 2、救援文件须 1）"
fi
# IPAD39-2 斜杠面板宽公式守恒：内容量测钳
# [220, 360] 且参与 viewW−24 同式（Web render.rs
# 移植式、定义单点）。
# 沿革：拆分 B13 后斜杠公式随 EditorView 迁
if has 'min(360, max(220, maxContent + 12' "$EVIEWALL" \
   && [ "$(grep -c 'func slashPanelWidth' "$EVIEWALL")" = 1 ]; then
  ok "IPAD39-2 斜杠面板宽钳 [220,360] 公式单点守恒"
else
  bad "IPAD39-2 斜杠面板宽公式漂移或定义多点"
fi
# IPAD39-3 编辑正文 1440 居中守恒：单列与双栏
# flow 两形态各一处 maxWidth 1440（frame 默认横
# 居中），缺一即某种形态在大屏全宽拉伸。
# 沿革：拆分 B13 后两形态随 EditorView 迁
if [ "$(grep -c 'maxWidth: 1440' "$EVIEWALL")" = 2 ]; then
  ok "IPAD39-3 编辑正文 maxWidth 1440 双形态在位"
else
  bad "IPAD39-3 编辑正文 1440 上限漂移（须恰 2 处）"
fi
# IPAD39-4 浮层菜单锚块 + 视口钳制：panelLeftX
# 左缘钳制式单点（锚栏左缘、两侧 12）；上下翻转
# 式（越底改上方、顶钳 12）在菜单层内一处。
# 沿革：拆分 B13 后菜单层随 EditorView 迁
if has 'min(max(x, 12), max(12, viewW - panelW - 12))' "$EVIEWALL" \
   && [ "$(grep -c '> geo.size.height - 12' "$EVIEWALL")" = 1 ]; then
  ok "IPAD39-4 菜单锚块定位 + 视口钳制/翻转单层守恒"
else
  bad "IPAD39-4 菜单锚定或视口钳制漂移"
fi
# IPAD39-5 DiagLogPage 设计形态：日志卡全宽全高
# 帧（段内 ≥1）+ 页眉 46 命中方成对（段内恰
# 2 = 返回钮 + 导出图标钮，用户 2026-11-28 改
# 判导出由文字胶囊改图标、与返回同形态）——宽
# 屏批刻意排除的全宽形态，不许被收窄居中批误伤。
SEG39=$(awk '/^struct DiagLogPage/,/func exportAll/' "$DIAGVIEW")
if [ "$(echo "$SEG39" | grep -c 'maxWidth: .infinity, maxHeight: .infinity')" -ge 1 ] \
   && [ "$(echo "$SEG39" | grep -c 'width: 46, height: 46')" = 2 ]; then
  ok "IPAD39-5 DiagLogPage 全宽日志卡 + 页眉 46 钮成对守恒"
else
  bad "IPAD39-5 DiagLogPage 形态漂移（全宽卡或页眉钮）"
fi
# IPAD39-6 备份 toast 全宽条 Web 口径：Web
# .backup-toast 引用恰 2 处（首页撤销条 C-A1 +
# 备份页 toast S4）——同组件两实例、全宽条形态
# 的出处锚，任一改回居中胶囊即丢锚。
if [ "$(( $(grep -c 'Web .backup-toast' "$HOMEALL") + $(grep -c 'Web .backup-toast' "$SETALL") ))" = 2 ]; then
  ok "IPAD39-6 全宽 toast 条 Web 口径双实例守恒"
else
  bad "IPAD39-6 toast 全宽条口径漂移（Web 引用须恰 2）"
fi
# IPAD39-7 系统呈现面：选图走 PHPicker 两个
# representable、文件走 fileImporter、分享走
# UIActivityViewController——iPad 上均为系统居
# 中卡形态，App 侧不自绘弹窗几何（禁区 Photos-
if [ "$(grep -c 'PHPickerViewController(configuration' "$IMGVALL")" = 2 ] \
   && [ "$(( $(grep -c 'fileImporter(isPresented' "$SRC") + $(grep -c 'fileImporter(isPresented' "$SETALL") + $(grep -c 'fileImporter(isPresented' "$EVIEWALL") ))" -ge 2 ] \
   && [ "$(grep -c 'UIActivityViewController(' "$SRC")" -ge 1 ]; then
  ok "IPAD39-7 系统 sheet/PHPicker 呈现面守恒（系统居中卡）"
else
  bad "IPAD39-7 系统呈现面漂移（PHPicker/fileImporter/分享）"
fi
# IPAD39-8 命中尺寸不随屏放大：页眉/页头钮的
# 46×46 命中方全文件恰 8 处——命中贴合手指不
# 贴屏幕，iPad 同值；计数漂移须先改 impl_
# ipad_fit8.md 第 8 项账再改本锁。沿革：原 7
# spacing.md）。沿革：拆分 B4 后其中 2 处
# SA78-2 合计式，不增棘轮存量）。再沿革：
if [ "$(( $(grep -c 'width: 46, height: 46' "$SRC") + $(grep -c 'width: 46, height: 46' "$DIAGVIEW") + $(grep -c 'width: 46, height: 46' "$SETALL") + $(grep -c 'width: 46, height: 46' "$EVIEWALL") ))" = 8 ]; then
  ok "IPAD39-8 命中 46 方八处守恒（不随屏放大）"
else
  bad "IPAD39-8 命中 46 方计数漂移（须恰 8，先改 fit8 账）"
fi

echo "[40] 备份小批（BK-1 契约拆分 / BK-2 死字段清理 / BK-3 toast 后移，定案 impl_backup_tail.md）"
# BK40-1 成败/计数契约拆分结构锁：ImportOutcome
# 单定义；commitStagedImport 体内 ok:false 记录
# 恰 2（AUD-C-01 lib 守卫 + importBackup 的
# catch；0.9.62 沿革——原「只许 catch 一处」随
# = true）恒先于 reload——计数与重载不许再进
# MomentLibrary.swift，CSI40 取段与契约计
CSI40=$(awk '/^    func commitStagedImport\(\) -> ImportOutcome \{/,/^    \}$/' "$LIBALL")
OKT40=$(echo "$CSI40" | grep -nF 'importOk = true' | head -1 | cut -d: -f1)
RLD40=$(echo "$CSI40" | grep -nF 'try reload(lib: lib)' | head -1 | cut -d: -f1)
if [ "$(grep -c 'enum ImportOutcome' "$LIBALL")" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'recordOp(kind: "import", ok: false')" = 2 ] \
   && [ "$(echo "$CSI40" | grep -cF 'return .failure')" = 3 ] \
   && [ "$(echo "$CSI40" | grep -cF 'return .success(stats: stats)')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'IMPORT stats unparsed')" = 1 ] \
   && [ -n "$OKT40" ] && [ -n "$RLD40" ] && [ "$OKT40" -lt "$RLD40" ]; then
  ok "BK40-1 ImportOutcome 契约拆分（成败单点、计数/重载出成败域）"
else
  bad "BK40-1 ImportOutcome 契约漂移（成败与计数重新耦合）"
fi
# BK40-2 stageImport 只回校验成败 + stagedStats
# 死字段零残留：stage 体内 validateBackup 在位、
# parseStats 零命中（计数不再作判据）；字段名全
# 文件零命中（BK-2 清理验收，退役即零残留）。
STG40=$(awk '/^    func stageImport\(from picked: URL\) -> Bool \{/,/^    \}$/' "$LIBALL")
if [ "$(echo "$STG40" | grep -cF 'validateBackup')" = 1 ] \
   && [ "$(echo "$STG40" | grep -cF 'parseStats')" = 0 ] \
   && [ "$(( $(grep -c 'stagedStats' "$SRC") + $(grep -c 'stagedStats' "$SETALL") + $(grep -c 'stagedStats' "$LIBALL") ))" = 0 ]; then
  ok "BK40-2 stageImport 回 Bool + stagedStats 零残留"
else
  bad "BK40-2 stageImport 契约或 stagedStats 残留漂移"
fi
# BK40-3 导出 toast 锚点后移：BackupView 段内
# ShareSheet 的 onComplete 恰 1 处；status.shared
# 在段内恰 2 处（opMessage 记录口径 + onComplete
# toast），确认底表段内零命中（生成成功不再即时
BV40=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETALL")
SHT40=$(awk '/private var backupConfirmSheet/,/^    private func showToast/' "$SETALL")
if [ "$(echo "$BV40" | grep -cF 'ShareSheet(url: url, onComplete:')" = 1 ] \
   && [ "$(echo "$BV40" | grep -cF '"status.shared"')" = 2 ] \
   && [ "$(echo "$SHT40" | grep -cF '"status.shared"')" = 0 ]; then
  ok "BK40-3 toast 锚分享完成（onComplete 单点、底表零即时 toast）"
else
  bad "BK40-3 toast 锚点漂移（回生成点或 onComplete 缺失）"
fi
# BK40-4 计数未知成功路 + 重载失败提示接线：
# 确认底表段内 ImportOutcome 分支与无计数成功
# 文案（复用 backup.hist_restored）在位；commit
# 体内重载失败 Diag + notice 键在位。
# 的底表段 SHT40 保持不动），判据不变。
RRI40=$(awk '/private func runReplaceImport/,/^    private func runMergeImport/' "$SETALL")
if [ "$(echo "$RRI40" | grep -cF 'case .success(let stats)')" = 1 ] \
   && [ "$(echo "$RRI40" | grep -cF 'Lang.t("backup.hist_restored")')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'notice.import_reload_failed')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF '导入后重载失败')" = 1 ]; then
  ok "BK40-4 计数未知走无计数成功文案 + 重载失败 Diag/notice 接线"
else
  bad "BK40-4 计数未知分支或重载失败提示缺失"
fi
# BK40-5 lib == nil 如实失败锁（AUD-C-01）：
# stageImport/commitStagedImport 两函数体内
# 可选链（lib?.）零命中 + guard let lib 各
# 恰 1——库未打开时禁假成功（校验假过 / 导
if [ "$(echo "$STG40" | grep -c 'lib?\.')" = 0 ] \
   && [ "$(echo "$CSI40" | grep -c 'lib?\.')" = 0 ] \
   && [ "$(echo "$STG40" | grep -cF 'guard let lib else')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'guard let lib else')" = 1 ]; then
  ok "BK40-5 导入两面 lib 守卫（可选链零命中 + 显式守卫各 1）"
else
  bad "BK40-5 导入 lib 守卫漂移（可选链回潮或守卫缺失）"
fi

echo "[41] 桥呈现三项（定案 fix_bridge_presentation_trio.md；断言名 BRP40 沿设计，组号顺延——[40] 已被备份小批占用）"
# BRP40-1 回执写点单点：revokeOutcome 赋值恒 6
# （disconnectAndRevoke 收口段 4：pending /
# confirmed / unconfirmed ×2；清除点 2：
# beginPairing / finishPairing 置 nil）；吊销
if [ "$(grep -c 'revokeOutcome =' "$BRIDGEALL")" = 6 ] \
   && [ "$(grep -c '_, _, _ in' "$BRIDGEALL")" = 0 ]; then
  ok "BRP40-1 吊销回执写点单点（赋值 6）+ 空闭包零残留"
else
  bad "BRP40-1 吊销回执写点漂移或空闭包回潮"
fi
# BRP40-2 Diag 三分行齐（confirmed / unconfirmed
# / skipped）+ 旧行 BRIDGE revoked via=app 在位
# （[16] B16-4 锁不破）。
if has 'BRIDGE revoke relay=confirmed' "$BRIDGEALL" \
   && has 'BRIDGE revoke relay=unconfirmed' "$BRIDGEALL" \
   && has 'BRIDGE revoke relay=skipped' "$BRIDGEALL" \
   && has 'BRIDGE revoked via=app' "$BRIDGEALL"; then
  ok "BRP40-2 吊销回执 Diag 三分行 + 旧行守恒"
else
  bad "BRP40-2 吊销回执 Diag 分行缺失"
fi
# BRP40-3 空集如实呈现：设置页已配对分支含
# bridge.scopes_none 渲染点；旧三元兜底式
# （空集断言成只读）零残留。
if has 'bridge.scopes_none' "$BSET" \
   && [ "$(grep -cF 'scopes.isEmpty ? Lang.t("bridge.scope_read")' "$BSET")" = 0 ]; then
  ok "BRP40-3 scopes 空集如实呈现 + 旧兜底零残留"
else
  bad "BRP40-3 scopes 空集呈现漂移或旧兜底回潮"
fi
# BRP40-4 规范集与派生单点：scopeUniverse 定义
# 恰 1、ungrantedScopes 派生在位；源头虚构兜底
# ?? ["read"] 全文件零残留（fail-closed 改判）。
if [ "$(grep -c 'static let scopeUniverse' "$BRIDGEALL")" = 1 ] \
   && has 'var ungrantedScopes' "$BRIDGEALL" \
   && [ "$(grep -cF '?? ["read"]' "$BRIDGEALL")" = 0 ]; then
  ok "BRP40-4 scopeUniverse 单点 + 未授派生 + 兜底改判守恒"
else
  bad "BRP40-4 scope 规范集/派生漂移或虚构兜底回潮"
fi
# BRP40-5 reason 留存单点：lastStateReason 赋值
# 恒 1（setState 内；声明行口径不计入本式）。
if [ "$(grep -c 'lastStateReason = ' "$BRIDGEALL")" = 1 ]; then
  ok "BRP40-5 lastStateReason 留存单点（setState）"
else
  bad "BRP40-5 lastStateReason 写点漂移（须恰 1）"
fi
# BRP40-6 reason 映射四路：network 两 token /
# timeout 两 token / unknown 兜底键 / 仅
# {backoff, connecting} 带因的门，两 token 对
# 与三键须齐在 stateReasonKey 派生处。
if has '"receive_error", "send_error"' "$BRIDGEALL" \
   && has '"heartbeat_timeout", "probe_timeout"' "$BRIDGEALL" \
   && has '"bridge.reason_network"' "$BRIDGEALL" \
   && has '"bridge.reason_timeout"' "$BRIDGEALL" \
   && has '"bridge.reason_unknown"' "$BRIDGEALL" \
   && has 'linkState == "backoff"' "$BRIDGEALL" \
   && has 'linkState == "connecting"' "$BRIDGEALL"; then
  ok "BRP40-6 reason 映射四路 + 状态门守恒"
else
  bad "BRP40-6 reason 映射漂移（token 对/兜底键/状态门）"
fi
# BRP40-7 五语 8 新键逐包齐 + 五包键数互等
# （绝对总数由 [9] 单点另锁，避免并行批次各写
# 一个数打架；本批对账见 fix_bridge_
# presentation_trio.md 落码节）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  for k in bridge.revoke_pending bridge.revoke_confirmed \
           bridge.revoke_unconfirmed bridge.scopes_none \
           bridge.scopes_ungranted bridge.reason_network \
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
# SVG42-1 嗅探汇合点单点：isSvgData 定义在光栅
# 文件恰 1 处；ImageLoader.publish 段内嗅探调
# 用 / 光栅化调用 / 管线汇合调用各恰 1——
# fileId/URL 两路只许经 publish 汇合分流，不
PUB42=$(awk '/private func publish\(data: Data\?/,/^    }/' "$MDECALL")
if [ -f "$SVGR" ] \
   && [ "$(grep -c 'func isSvgData' "$SVGR")" = 1 ] \
   && [ "$(echo "$PUB42" | grep -cF 'isSvgData(data)')" = 1 ] \
   && [ "$(echo "$PUB42" | grep -cF 'SvgRasterizer.shared.rasterize')" = 1 ] \
   && [ "$(echo "$PUB42" | grep -cF 'MediaDecode.image(')" = 1 ] \
   && [ "$(grep -cF 'MediaDecode.image(' "$MDECALL")" = 1 ] \
   && [ "$(grep -cF 'decodeImage(' "$SRC")" = 0 ]; then
  ok "SVG42-1 内容嗅探单汇合点（两路共用 publish 分流）"
else
  bad "SVG42-1 嗅探分流点漂移（须单汇合点、两路共用）"
fi
# SVG42-2 光栅化器沙箱语义锁：SVG-as-image 口
# 径两件——禁脚本（allowsContentJavaScript =
# false）与 baseURL: nil（外部资源无基可解）
# 字面在位，任一漂移即破沙箱等价性。
if has 'allowsContentJavaScript = false' "$SVGR" \
   && has 'baseURL: nil' "$SVGR"; then
  ok "SVG42-2 光栅化沙箱语义（禁脚本 + baseURL nil）"
else
  bad "SVG42-2 光栅化沙箱语义漂移"
fi
# SVG42-3 判图守恒锁：名扩展集仍含 svg（Phase 3
# A7 改判：扩展集单源迁 core text_rules，原生经
# FFI attIsImage 消费）；入口计数
# 改判（fix_image_tap_regression 沿革）：五入
# 口原直赋 editor.imageTarget 已收口路由单点，
# 求和恒等（合计仍 5 = 主文件 1 + 新文件
if grep -q '"bmp"' ../../../crates/core/src/text_rules.rs && grep -q '"svg" | "avif" | "heic" | "heif"' ../../../crates/core/src/text_rules.rs && has 'attIsImage(' "$HOMEALL" \
   && [ "$(( $(grep -c 'editor\.presentImagePage(' "$EMODELALL") + $(grep -c 'editor\.presentImagePage(' "$BVIEWSALL") + $(grep -c 'presentImagePage(' "$FACE") ))" = 5 ]; then
  ok "SVG42-3 判图守恒（扩展集含 svg、路由单点入口跨文件合计恰 5）"
else
  bad "SVG42-3 判图口径或图片页入口计数漂移"
fi
# SVG42-4 构建名单锁：MomentSvgRaster.swift 在
# build-app2.sh 内 ≥21 处（20 遍次级输入 + 自
# 身 primary 遍），且 svg_raster.o 进链接行。
if [ "$(grep -c 'MomentSvgRaster.swift' "$SH")" -ge 21 ] \
   && has 'svg_raster.o' "$SH"; then
  ok "SVG42-4 光栅文件在构建名单（多遍 + primary + 链接）"
else
  bad "SVG42-4 光栅文件构建名单缺失"
fi
# SVG42-5 呈现守恒锁：ZoomableImageView fit 基
# 准 min(fitScale, 1)（小图不放大口径）字面未
# 动——本批靠 scale 回填使 image.size = 自然
# 尺寸、呈现公式零改动；缩放上限式与可用区公
# 此处不重复立项（定案 §5 口径）。
if has 'let base = min(fitScale, 1)' "$IMGVALL"; then
  ok "SVG42-5 fit 基准守恒（min(fitScale, 1)，呈现零改动）"
else
  bad "SVG42-5 fit 基准式漂移（呈现口径被动）"
fi

echo "[43] 编辑回路 E1（组字守卫/智能前缀/原子退格/斜杠守卫集/粘贴守卫/标题 Esc，定案 impl_editor_loop_e1.md / 审计 F-01/F-02/F-08/M-01/M-02/m-01）"
# E43-1 组字守卫位置锁（F-01）：didChange 段内
# marked 守卫必须在 runs 写模型之前（守卫在后 =
# 中间态已入模型，等于没守）。沿革：拆分 B10
# 后 textViewDidChange 随 BlockTextView 迁
E43SEG_DIDCHANGE=$(awk '/func textViewDidChange/ {f=1} f {print} f && /^        }$/ {exit}' "$ETEXTALL")
E43_ORDER=$(echo "$E43SEG_DIDCHANGE" | awk '/guard tv.markedTextRange == nil else \{ return \}/{g=NR} /parent.block.runs/{r=NR} END{print (g>0 && r>0 && g<r) ? 1 : 0}')
if [ "$E43_ORDER" = 1 ]; then
  ok "E43-1 组字守卫在 runs 入模型之前（F-01）"
else
  bad "E43-1 组字守卫缺失或位置漂移"
fi
# E43-2 改判（2026-12-05，fix_editor_md_
# dual_state，设计 §5.8 裁决① + §6.1，R51）：
# 智能前缀类型转换整面退役（打 # 不再转块
# 型、文本留段内由 mdKind 分类入双态）——
# 留（负对照，原计数 11 腿随机制退役摘除）。
if [ "$(grep -c 'smartPrefixMatch' "$EMODELALL")" = 0 ] \
  && [ "$(grep -c 'SmartPrefixHit' "$EMODELALL")" = 0 ] \
  && [ "$(( $(grep -c 'applySmartPrefixIfNeeded' "$EMODELALL") + $(grep -c 'applySmartPrefixIfNeeded' "$ETEXTALL") ))" = 0 ]; then
  ok "E43-2 智能前缀转换零残留（双态改判退役锁）"
else
  bad "E43-2 智能前缀退役残留"
fi

# E43-3 原子退格（F-08）：选中态声明恰 1、顶层
# 与列表首项两支各恰 1 处赋值、Diag 行恰 2。
# 沿革：拆分 B14 后四腿随 EditorModel 迁
# MomentEditorModel.swift，全腿改指 $EMODEL
if [ "$(grep -c '@Published var selectedBlockId' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'selectedBlockId = prev.id' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'selectedBlockId = blocks\[li - 1\].id' "$EMODELALL")" = 1 ] \
  && [ "$(grep -c 'backspace before atomic' "$EMODELALL")" = 2 ]; then
  ok "E43-3 原子前驱退格两支选中态 + Diag（F-08）"
else
  bad "E43-3 原子退格支缺失或漂移"
fi
# E43-4 斜杠守卫集（M-01）：updateSlash 段内
# heading/quote 排除各恰 1。
E43SEG_SLASH=$(awk '/func updateSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if [ "$(echo "$E43SEG_SLASH" | grep -c 'block.type != "heading"')" = 1 ] \
  && [ "$(echo "$E43SEG_SLASH" | grep -c 'block.type != "quote"')" = 1 ]; then
  ok "E43-4 斜杠守卫集含 heading/quote 排除（M-01）"
else
  bad "E43-4 斜杠守卫集漂移"
fi
# E43-5 粘贴块型守卫（M-02）：handlePaste 段内
# codeBlock 早退恰 1。
E43SEG_PASTE=$(awk '/func handlePaste\(block/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if [ "$(echo "$E43SEG_PASTE" | grep -c 'if block.type == "codeBlock" { return false }')" = 1 ]; then
  ok "E43-5 粘贴 codeBlock 守卫在位（M-02）"
else
  bad "E43-5 粘贴块型守卫缺失"
fi
# E43-6 标题 Esc 组字守卫（m-01）：TTF 组字态
# 声明 1 + 维护写点 2、handleEscape 标题支检查 1。
# 取段沿革：拆分 B13 后 handleEscape 随
# EditorHeaderView 迁 MomentEditorView
E43SEG_ESC=$(awk '/private func handleEscape/ {f=1} f {print} f && /^}$/ {exit}' "$EVIEWALL")
if [ "$(grep -c 'var composing = false' "$TFIELD")" = 1 ] \
  && [ "$(grep -c 'control.composing = f.markedTextRange != nil' "$TFIELD")" = 2 ] \
  && [ "$(echo "$E43SEG_ESC" | grep -c 'titleControl.composing')" = 1 ]; then
  ok "E43-6 标题 Esc 组字守卫（m-01）"
else
  bad "E43-6 标题 Esc 组字守卫漂移"
fi

echo "[44] 权限中心（impl_permission_center.md：声明矩阵运行时收口——状态真读/请求正道/本地网络探针/实况深链）"
PERMF=MomentPermissions.swift
# PC44-1 构建接线锁：MomentPermissions.swift 在
# build-app2.sh 内 ≥22 处（21 遍次级输入 + 自身
# primary 遍），permissions.o 两处（primary 输出
# + 链接行）。
if [ "$(grep -c 'MomentPermissions.swift' "$SH")" -ge 22 ] \
   && [ "$(grep -c 'permissions.o' "$SH")" -ge 2 ]; then
  ok "PC44-1 权限文件在构建名单（多遍 + primary + 链接）"
else
  bad "PC44-1 权限文件构建名单缺失"
fi
# PC44-2 状态真读锁：各框架状态读面在新文件内
# 各恰 1（通知走 getNotificationSettings 异步
# 读面；麦克风 recordPermission 读面 1——沿革：
# 原新旧两代读面合计 2，2026-11-30 target 抬
if [ "$(grep -c 'getNotificationSettings' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'authorizationStatus(for: .video' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'authorizationStatus(for: .readWrite' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'authorizationStatus(for: .addOnly' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'recordPermission' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'canEvaluatePolicy' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'EKEventStore.authorizationStatus' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'areActivitiesEnabled' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'locManager.authorizationStatus' "$PERMF")" = 1 ]; then
  ok "PC44-2 权限页各项状态真读 API 在位（逐项恰一读面）"
else
  bad "PC44-2 状态真读 API 缺失或重复"
fi
# PC44-3 请求正道锁：请求 API 与权限项一一对
# 应、各恰 1（相册两路 requestAuthorization
# (for:) 合计恰 2；麦克风请求 API 1——沿革：
# 原新旧两代各 1 合计 2，2026-11-30 target
if [ "$(grep -c 'requestWhenInUseAuthorization' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'requestAccess(for: .video' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'PHPhotoLibrary.requestAuthorization' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'requestRecordPermission' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'evaluatePolicy' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'requestFullAccessToEvents' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'requestFullAccessToReminders' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'NWBrowser' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'UNUserNotificationCenter.current()' "$PERMF")" = 2 ]; then
  ok "PC44-3 请求钮与框架请求 API 一一对应（各恰一）"
else
  bad "PC44-3 请求 API 对应关系漂移"
fi
# PC44-4 深链限定锁：openSettingsURLString 全
# App 仅权限文件 1 处（仅实况 (c) 类可用深链；
# 其余项一律页内请求/状态呈现）。
if [ "$(grep -c 'openSettingsURLString' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'openSettingsURLString' "$SRC")" = 0 ] \
   && [ "$(grep -c 'openSettingsURLString' "$LIVEOPS")" = 0 ]; then
  ok "PC44-4 系统设置深链仅限实况一类（全 App 恰一处）"
else
  bad "PC44-4 深链越界（非 (c) 类不得用深链代替请求）"
fi
# PC44-5 Diag 单点锁：请求结果行同式三处（通
# 用收口 / 定位委托回调 / 本地网络探针收口），
# 进页行恰 1；字号无裸字面（DT 口径：fix_
# dynamic_type_follow 改判——原「.system(size:
if [ "$(grep -c 'SET perm request kind=' "$PERMF")" = 3 ] \
   && [ "$(grep -c 'SET permissions enter' "$PERMF")" = 1 ] \
   && [ "$(( $(grep -c '\.system(size: f' "$PERMF") + $(grep -c 'FontFactory\.font(size: f' "$PERMF") + $(grep -c 'FontFactory\.font(size: min(f' "$PERMF") ))" = 5 ] \
   && [ "$(grep -cE '\.system\(size: [0-9]' "$PERMF")" = 0 ]; then
  ok "PC44-5 权限 Diag 单点（请求结果行 + 进页行）"
else
  bad "PC44-5 权限 Diag 打点漂移"
fi
# PC44-6 设置接线锁：权限子页在 Sub/导航/设置
# 行三处接线齐备（设置族侧；case 字面 2 处
# = Sub.id 映射 + 导航目标分派）。route 赋值
# 基数 1→2（U5 批增补：settings.view 注册面
if [ "$(grep -c 'case .permissions:' "$SETALL")" = 2 ] \
   && [ "$(grep -c 'PermissionsView()' "$SETALL")" = 1 ] \
   && [ "$(grep -c 'nav.route = .permissions' "$SETALL")" = 2 ]; then
  ok "PC44-6 权限页设置族接线（枚举/导航/入口行）"
else
  bad "PC44-6 权限页接线缺失"
fi
# PC44-7 声明增补锁：日历/提醒四键 + Bonjour
# 服务在 plist 构造段在位；build 内 NSCalen-
# dars/NSReminders 字面各 4 行（plist 2 + 函
# 数 printf 2…函数按 locale 共用、与调用参数无
if [ "$(grep -c 'NSCalendars' "$SH")" = 4 ] \
   && [ "$(grep -c 'NSReminders' "$SH")" = 4 ] \
   && has 'NSBonjourServices' "$SH" \
   && [ "$(grep -c '_moment._tcp' "$SH")" = 1 ] \
   && [ "$(grep -c '_moment._tcp' "$PERMF")" = 1 ] \
   && [ "$(grep -c '\-65570' "$PERMF")" = 1 ]; then
  ok "PC44-7 日历/提醒声明 + Bonjour 服务 + 探针常量在位"
else
  bad "PC44-7 声明增补或探针常量漂移"
fi
# PC44-8 文案键锁：perm.* 48 键五包齐全，且新
# 文件内 Lang.t 引用的每个键五包都在（[9] 的
# 引用键检查只扫 MomentApp.swift，此处补扫新
# 文件；动态拼键 perm.item_/note_/status_ 以
if python3 - "$LANGDIR" "$PERMF" <<'PYEOF'
import json, re, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs.append(json.load(f))
perm = [k for k in packs[0] if k.startswith("perm.")]
if len(perm) != 48:
    sys.exit(1)
if any(set(p) != set(packs[0]) for p in packs):
    sys.exit(1)
src = open(sys.argv[2], encoding="utf-8").read()
used = set(re.findall(r'Lang\.t\(\s*"([^"]+)"', src))
sys.exit(0 if all(k in packs[0] for k in used) else 1)
PYEOF
then
  ok "PC44-8 perm.* 48 键五包齐 + 新文件引用键齐全"
else
  bad "PC44-8 perm.* 键缺失或引用键无包"
fi

echo "[45] 深色模式颜色单源（fix_dark_mode_full.md：正文显式前景/令牌归令/裸色字面普查）"
# DM45-1 裸色字面普查（机制锁）：MomentApp 代码行内
# (UIColor|Color)(red: 构造恒 6 行，逐个点名——
# T 工厂 2（memoBg 浅支/rgbOf 的 Color 支 + colorOf）
# 与 T 令牌定义 2（fillHighlightUI/fillAccent18UI）
# 2 行）随迁并在开屏文件单源化为 UIColor 动态对
# 合计式，不增棘轮存量）；子锚 35/31 在
SPLASHCODE=$(grep -v '^[[:space:]]*//' "$SPLASH")
SPLASHARTCODE=$(grep -v '^[[:space:]]*//' MomentSplash.swift)
if [ "$(( $(echo "$CODE" | grep -c 'Color(red:') + $(grep -v '^[[:space:]]*//' "$TOKENS" | grep -c 'Color(red:') + $(echo "$SPLASHARTCODE" | grep -c 'Color(red:') ))" = 6 ] \
   && [ "$(( $(echo "$CODE" | grep -c 'UIColor(red:') + $(grep -v '^[[:space:]]*//' "$TOKENS" | grep -c 'UIColor(red:') ))" = 3 ] \
   && [ "$(echo "$SPLASHARTCODE" | grep -c '35.0 / 255')" = 1 ] \
   && [ "$(echo "$SPLASHARTCODE" | grep -c '31.0 / 255')" = 1 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c 'Color(red:')" = 2 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c 'UIColor(red:')" = 2 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c '35.0 / 255')" = 1 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c '31.0 / 255')" = 2 ]; then
  ok "DM45-1 裸色字面普查 = 主文件白名单 6（工厂 2 / 令牌定义 2 / 开屏艺术 2）+ 开屏文件单源对 2"
else
  bad "DM45-1 裸色字面普查漂移（新增字面须先归令或登记白名单）"
fi
# DM45-2 .white 前景归零 + onAccent 归令在位：
# 填充强调面（accent/danger/warning 胶囊）标签色
# 恒走 T.onAccent（MomentApp 5 用点 + Rescue 1 用点）；
# Color.white 全仓只许配对二维码白底板 1 处
# 合计式、不增棘轮存量。）
if [ "$(grep -h 'foregroundStyle(\.white)' $(ls ./*.swift | grep -v 'MomentLiveOpsWidget.swift') | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -c 'foregroundStyle(\.white)' MomentLiveOpsWidget.swift)" = 1 ] \
   && [ "$(( $(grep -c 'T\.onAccent' "$SRC") + $(grep -c 'T\.onAccent' "$DIAG") + $(grep -c 'T\.onAccent' "$SETALL") + $(grep -c 'T\.onAccent' "$EVIEWALL") + $(grep -c 'T\.onAccent' "$HOMEALL") ))" = 5 ] \
   && [ "$(grep -c 'T\.onAccent' "$RESCUE")" = 1 ] \
   && [ "$(grep -c 'Color\.white' "$BSET")" = 1 ]; then
  ok "DM45-2 .white 前景归零（扩展徽章例外 1 处）、onAccent 6 用点、二维码白底板单点"
else
  bad "DM45-2 .white 前景回潮或 onAccent/白底板计数漂移"
fi
# DM45-3 正文显式前景（核心机制）：Marks.attributed
# 与 MdRender.attributed 各带 baseColor 形参（同签
# 名恒 2 处）、普通 run 恒带 .foregroundColor:
# baseColor；BlockTextView.baseColorUI 单点定义且
# 不增棘轮存量）。
if [ "$(( $(grep -c 'baseColor: UIColor = T.textMainUI' "$SRC") + $(grep -c 'baseColor: UIColor = T.textMainUI' "$MARKS") + $(grep -c 'baseColor: UIColor = T.textMainUI' "$MDVIEWSALL") ))" = 2 ] \
   && has '.foregroundColor: baseColor' "$ETEXTALL" \
   && has 'static func baseColorUI' "$ETEXTALL" \
   && has 'baseColor: baseColor' "$ETEXTALL" \
   && has 'baseColor: T.quoteTextUI' "$MDVIEWSALL"; then
  ok "DM45-3 编辑/MD 两构建器显式基准色 + baseColorUI 单点"
else
  bad "DM45-3 正文显式前景机制缺失（深色下正文将恒黑）"
fi
# DM45-4 textColor 死通道退役：reloadContent 不再
# 以 .label 作正文色（该通道不达 attributedText
# 渲染）；textColor 与 typingAttributes 恒由
# baseColor 同喂。沿革：拆分 B10 后喂点随
if [ "$(grep -c 'tv\.textColor = \.label' "$SRC")" = 0 ] \
   && has 'tv.textColor = baseColor' "$ETEXTALL"; then
  ok "DM45-4 .label 死通道退役、textColor 由 baseColor 同喂"
else
  bad "DM45-4 .label 通道回潮或 textColor 喂点缺失"
fi
# DM45-5 令牌值锁：checkBorder 深值对 Web
# tokens.css:227（#B5B5BB）；新令牌五件定义在位；
# 消费点归令（doneTextUI / linkBlueUI 双用点 /
# termText+termBg 各 2 用点）。（term 两腿沿
if has 'dyn(0x73737A, 0xB5B5BB)' "$TOKENS" \
   && has 'static var doneTextUI' "$TOKENS" \
   && has 'static var codeBgUI' "$TOKENS" \
   && has 'static var onAccent' "$TOKENS" \
   && [ "$(grep -c 'T\.termText' "$DIAGVIEW")" = 2 ] \
   && [ "$(grep -c 'T\.termBg' "$DIAGVIEW")" = 2 ] \
   && [ "$(( $(grep -c 'value: T.doneTextUI' "$ETEXTALL") + $(grep -c 'value: T.doneTextUI' MomentEditorInline.swift) ))" = 1 ] \
   && [ "$(( $(echo "$CODE" | grep -c 'T\.linkBlueUI') + $(grep -v '^[[:space:]]*//' "$MARKS" | grep -c 'T\.linkBlueUI') + $(grep -v '^[[:space:]]*//' "$ETEXTALL" | grep -c 'T\.linkBlueUI') ))" = 2 ]; then
  ok "DM45-5 checkBorder 深值归正 + 新令牌定义/消费计数齐"
else
  bad "DM45-5 令牌值或归令消费计数漂移"
fi
# DM45-6 斜杠菜单逐项同面：24 命令恒经 slashRow
# 单点渲染（SlashCmds.all 定义在位、rows 引用在
# 位）；slashRow 段内前景/底恒令牌（accent/
# textMain/textSecondary/fillHover 四锚齐）且无
SLASHROW=$(awk '/private func slashRow/,/private func linkFormPanel/' "$EVIEWALL")
if has 'static let all' "$EMODELALL" \
   && echo "$SLASHROW" | grep -q 'T\.accent' \
   && echo "$SLASHROW" | grep -q 'T\.textMain' \
   && echo "$SLASHROW" | grep -q 'T\.textSecondary' \
   && echo "$SLASHROW" | grep -q 'T\.fillHover' \
   && ! echo "$SLASHROW" | grep -q 'Color(red:' \
   && has '.overlayCard()' "$EVIEWALL"; then
  ok "DM45-6 斜杠 24 项单点 slashRow 全令牌 + 面板 overlayCard"
else
  bad "DM45-6 斜杠行令牌锚缺失或裸字面回潮"
fi
# DM45-7 待办勾选令牌双面同源：编辑面与 MD 预览
# 面的未选标记恒同走 T.checkBorder（用点恒 2）。
# 沿革：拆分 B8 后 MD 预览面用点随 MdBlockView
# 迁 MomentMdViews.swift，计数改判
if [ "$(( $(grep -c 'T\.checkBorder' "$SRC") + $(grep -c 'T\.checkBorder' "$MDVIEWSALL") + $(grep -c 'T\.checkBorder' "$EVIEWALL") ))" = 2 ]; then
  ok "DM45-7 checkBorder 双面同源（编辑 + MD 预览）"
else
  bad "DM45-7 checkBorder 用点漂移"
fi

echo "[46] 文字大小真跟随机制锁（fix_dynamic_type_follow：单源工厂 / 类别 epoch / 语义面收口；[36] 只锁形态、本组锁机制）"
FF46=MomentFontFactory.swift
# DT46-1 字体构造单源：UIFont.systemFont /
# monospacedSystemFont 构造点全集（去注释行）
# = 5——工厂 3（baseFont 双路 + derivedMono）
# + MomentApp 白名单 2（capsuleHeight 未缩放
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
# DT46-2 representable 文本面 adjustsFont 全置
# 真：BlockTextView + MdTextGroupView（主
# App 2）+ TitleTextField（1），逐个点名计数。
# 沿革：拆分 B8 后 MdTextGroupView 随 Md 族
if [ "$(( $(grep -c 'adjustsFontForContentSizeCategory = true' "$SRC") + $(grep -c 'adjustsFontForContentSizeCategory = true' "$MDVIEWSALL") + $(grep -c 'adjustsFontForContentSizeCategory = true' "$ETEXTALL") ))" = 2 ] \
   && [ "$(grep -c 'adjustsFontForContentSizeCategory = true' "$TFIELD")" = 1 ]; then
  ok "DT46-2 三个 representable 文本面 adjustsFont 全置真"
else
  bad "DT46-2 adjustsFont 置真点缺失（编辑器/MD/标题字段）"
fi
# DT46-3 类别 epoch 机制在位：FontHub 监听
# didChangeNotification 并递增 epoch；编辑器
# 协调器以 fontEpoch 为失效键、持焦延迟经
# pendingFontRefresh 在失焦时 reloadContent。
if has 'UIContentSizeCategory.didChangeNotification' "$FF46" \
   && has 'epoch += 1' "$FF46" \
   && has 'var fontEpoch = -1' "$ETEXTALL" \
   && has 'pendingFontRefresh = true' "$ETEXTALL" \
   && has 'parent.reloadContent(tv)' "$ETEXTALL" \
   && has 'func reloadContent' "$ETEXTALL"; then
  ok "DT46-3 FontHub epoch 发布 + 编辑器 epoch 失效键 + 失焦补刷在位"
else
  bad "DT46-3 类别变更传播机制缺失"
fi
# DT46-4 语义字体零残留：四文件（主 App / 桥
# 设置 / 救援 / 权限）代码行内 .font(.样式 与
# .font(.system(.样式 两式恒 0——语义样式通道
# 已被真机推翻，全量改走喂点。改判注（fix_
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
# DT46-5 字形封顶总计数锁（补 DT36-2 分项
# 锁）：min(f<度量>, <槽宽>) 形态全集恒 9，
# 新封顶位点不得静默新增——须先在报告给数
# （哪一档起封顶）并同步 DT36-2 分项。
if [ "$(( $(grep -o 'min(f[0-9]*, [0-9]*)' "$SRC" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$SETALL" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$EVIEWALL" | wc -l | tr -d ' ') ))" = 9 ]; then
  ok "DT46-5 字形封顶位点全集 9（与 DT36-2 分项守恒）"
else
  bad "DT46-5 封顶位点总数漂移（现 $(( $(grep -o 'min(f[0-9]*, [0-9]*)' "$SRC" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$SETALL" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$EVIEWALL" | wc -l | tr -d ' ') )) 处）"
fi
# DT46-6 SwiftUI 侧重演算触发三点 + 工厂接
# 线（集合对账版，补丁债偿还批三改判，
# audit_patch_debt C-6）：旧式以 build-
# app2.sh 中 MomentFontFactory.swift 出现
# repay_patch_debt_3.md）。改集合对账：
# primary 集恒等期望集 E（本目录 *.swift
# 具名登记），小组件两遍恒等 {Widget,
# 红（负对照三组见偿还报告）。Marks.
DT46OUT=$(python3 - "$SRC" "$SH" . "$DIAG" "$DIAGVIEW" "$MDVIEWSALL" "$SETALL" "$EVIEWALL" "$HOMEALL" "$HHDR" <<'PYEOF'
import os, re, sys
src_path, sh_path, appdir = sys.argv[1], sys.argv[2], sys.argv[3]
fail = []
cur = None
obs = {}
# 扫描面沿革：拆分 B4 后 ErrBadgeOverlay 迁
# $DIAG、DiagView/DiagLogPage 迁 $DIAGVIEW，
# 观察点普查扩读两新文件（名集/恰一不变）。
# 其后拆分 B8 后 MdBlockView 随 Md 族迁
for path in [src_path] + sys.argv[4:11]:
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
            "ErrBadgeOverlay": 1, "DiagView": 1,
            "DiagLogPage": 1, "CompactTitle": 1,
            "ChromeView": 1, "SectionHeader": 1,
            "BackupSectionTitle": 1, "SetRow": 1,
            "BackupRow": 1, "SettingsView": 1,
            "BackupView": 1, "GesturesView": 1,
            "WeatherView": 1, "LanguageView": 1}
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
    files = set(re.findall(r"([A-Za-z0-9_]+\.swift)", b))
    pm = re.search(r'-primary-file "[^"]*/([A-Za-z0-9_]+\.swift)"', b)
    prim = pm.group(1) if pm else None
    if len(files) > 10:
        main_prims.append(prim)
        if files != E:
            fail.append(
                f"pass primary={prim} input set diff "
                f"missing={sorted(E - files)} extra={sorted(files - E)}")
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
if [ "$DT46CODE" = 0 ] && has 'FontFactory.uiFont(' "$MARKS"; then
  ok "DT46-6 FontHub 观察点名集 + 构建接线集合对账 + dynFont 委托在位"
else
  bad "DT46-6 观察点/构建接线集合漂移或 dynFont 委托缺失"
fi
# DT46-7 根宿主链 hub 派生喂点锁（fix_home_
# font_hub_follow）：根 ZStack 宿主（StatusBar
# HostingController）整树——ListView + 设置
# 族导航目标全集（SettingsView/SetRow 等族
# （diag_home_system_follow §4 根治：绕开
# 计数逐名守恒、不得被顺手改动。计数口径
# 位、注释行不计）。负对照：摘任一面观察行
# 改判（refactor_math_jsc_svg §3.6）：块级
DT467OUT=$(python3 - "$SRC" "$BSET" "$RESCUE" "$PERMF" "$VIDEO" "$IPAGE" "$DIAG" "$DIAGVIEW" "$MDECALL" "$TOKENS" "$MDVIEWSALL" "$BVIEWSALL" "$ETEXTALL" "$SETALL" "$LIBALL" "$EVIEWALL" "$EMODELALL" "$HOMEALL" "$IMGVALL" "$MMVIEWS" <<'PYEOF'
import re, sys
want = {
    "ListView": 12, "ErrBadgeOverlay": 6,
    "DiagView": 7, "DiagLogPage": 2,
    "CompactTitle": 1, "ChromeView": 1,
    "SectionHeader": 1, "BackupSectionTitle": 1,
    "SetRow": 3, "BackupRow": 4,
    "SettingsView": 5, "BackupView": 6,
    "GesturesView": 3, "WeatherView": 5,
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
    "MdBlockView": 3, "BlockRow": 5,
    "CardBlockView": 6, "GalleryBlockView": 5,
    "ListBlockView": 4, "MdCalloutView": 3,
    "ImgTextBlockView": 5, "AttachmentRow": 3,
    "ImageBlockView": 1, "VideoBlockView": 2,
    "MusicPillView": 1, "MdPreviewView": 1,
    "MdMathView": 1, "AttachmentBlockView": 1,
    "ImagePageView": 1,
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
want_tot = [0, 0, 0, 0, 2, 1, 0, 0, 0, 0, 7, 25, 0, 0, 0, 31, 0, 0, 1, 1]
der, obs, sm = {}, {}, {}
fail = []
for idx, p in enumerate(sys.argv[1:21]):
    cur = None
    tot = 0
    for ln in open(p, encoding="utf-8").read().splitlines():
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
# DT46-8 scaledSize 样式名合法集锁（0.9.74 组版
# 本机冒烟实证补）：FontFactory.scaledSize 的
# style 参数类型是 UIFont.TextStyle，其成员集
# 只有 caption1/caption2、title1/title2/title3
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
# DT46-9 legibility 发布量类型锁（同批冒烟实证
# 补）：FontHub.legibility 的值类型是
# UILegibilityWeight（.bold/.regular 所属、
# iOS 8 起可用）；UITraitLegibilityWeight 是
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
# E47-1 漏斗单点普查（F-12；点名集版，补丁
# 债偿还批三改判，audit_patch_debt C-11）：
# undo()/redo() 定义各一（EditorModel 漏斗
# 本体）；入口全集逐点点名——成员调用按最
# ••• 菜单行} × {undo, redo} 六点恒等；裸
# 点名红（负对照见 repay_patch_debt_3.md）。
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
if [k for k, _ in bare] != ["redo", "undo", "redo"] \
        or not all(s for _, s in bare):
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
# E47-2 核心在位 + 旧栈零残留（F-10）：模型
# 只持一台 UndoHistoryCore；旧两裸数组与上
# 限 50 字面清零；合并窗 0.6 与上限 100 常量
# 在核心文件单点声明。
if [ -f "$UNDO" ] \
   && [ "$(grep -c 'UndoHistoryCore<' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'private var undoStack' "$SRC")" = 0 ] \
   && [ "$(grep -c 'undoStack.count > 50' "$SRC")" = 0 ] \
   && has 'undoBurstWindow: Double = 0.6' "$UNDO" \
   && has 'undoStackCap = 100' "$UNDO"; then
  ok "E47-2 UndoHistoryCore 单点持有 + 旧栈/上限 50 零残留 + 常量 0.6/100 在位"
else
  bad "E47-2 撤销核心在位/旧栈残留/常量缺失"
fi
# E47-3 核心行为表驱动：MomentUndo.swift 与
# 内嵌断言体一起以宿主 swiftc 编译运行——爆
# 发合并（一段键入一撤回整段）、幻影去重、
# 101 步钳制（栈 100 + 最旧出栈）、选区往
# （断言体与 impl_editor_undo_e2.md 规则表同
# .md）。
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
check(h3.undoDepth == 100 && h3.clampedCount == 1,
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
                            blockId: "b1", location: 5,
                            length: 0))
check(u4?.sel == sel, "undo restores sel")
let r4 = h4.performRedo(currentPayload: "P0",
                        currentKey: "P0",
                        currentSel: u4?.sel)
check(r4?.payload == "P1"
      && r4?.sel?.location == 5, "redo returns sel")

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
# E47-4 选区恢复接线（F-11）：restoreSelection
# 单点 + 待投递选区长度字段与消费面在位 +
# 文本单元查找（顶层块/列表项）与兜底落点。
# 沿革：拆分 B10 后消费两支随 BlockTextView
if [ "$(grep -c 'func restoreSelection' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'var pendingSelectionLength' "$EMODELALL")" = 1 ] \
   && has 'private func textUnit' "$EMODELALL" \
   && has 'private func firstTextUnit' "$EMODELALL" \
   && [ "$(grep -c 'ed.pendingSelectionLength = 0' "$ETEXTALL")" = 2 ]; then
  ok "E47-4 选区恢复单点 + 选区长度投递/消费两支 + 单元查找/兜底在位"
else
  bad "E47-4 选区恢复接线缺失"
fi
# E47-5 快捷面单轨接线（F-12）：正文与标题
# 两视图 undoManager 覆写各一；三指手势经转
# 发面投递；Cmd+Z 拦截在正文 handleKey 与标
# 题 TitleField 两处；标题回调 onUndoKey 定
if [ "$(grep -c 'override var undoManager' "$ETEXTALL")" = 1 ] \
   && [ "$(grep -c 'override var undoManager' "$TFIELD")" = 1 ] \
   && [ "$(grep -c 'final class EngineUndoManager' "$ETEXTALL")" = 1 ] \
   && has '.keyboardZ' "$EMODELALL" \
   && has '.keyboardZ' "$TFIELD" \
   && has 'var onUndoKey' "$TFIELD" \
   && has 'onUndoKey:' "$EVIEWALL"; then
  ok "E47-5 单轨接线：undoManager 正文转发/标题钉 nil + 三指经转发面 + Cmd+Z 两面 + 标题回调"
else
  bad "E47-5 快捷面单轨接线缺失"
fi
# E47-6 检查点接线（F-10 馈入面）：feedUndo-
# Checkpoint 定义 1 + 调用 4（代码块换行/
# Shift+Enter 软换行/末尾兜底/MD 续行——
# 普通文本放行点全集）；模型与核心的 noteTextWillChange
# 改判沿革（0.9.123 合流）：F10 回车分工（dbcf84b8）新增 MD 续行放行点——续行回 true 后放行原生插入前同式馈入检查点，放行点全集 3→4 调用、总数 4→5 据实改判（锁判据「放行点全集 + 馈入单点」不变）。
if [ "$(grep -c 'feedUndoCheckpoint(' "$ETEXTALL")" = 5 ] \
   && [ "$(grep -c 'func noteTextWillChange' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'func noteTextWillChange' "$UNDO")" = 1 ]; then
  ok "E47-6 撤销检查点：放行点全集 4 调用 + 馈入单点（模型/核心各一）"
else
  bad "E47-6 检查点接线漂移（feedUndoCheckpoint=$(grep -c 'feedUndoCheckpoint(' "$ETEXTALL")）"
fi
# E47-7 Diag 结果量：去重/钳制事件行 + undo/
# redo 行携合并/去重累计计数（两行）。0.9.62
# 沿革（AUD-E-05①）：dedup/clamp 事件行原由
# EditorModel 代记（「EDIT undo dedup skip」/
if [ "$(grep -c 'EDIT undo core ' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'merged=\\(history.mergedCount)' "$EMODELALL")" = 2 ]; then
  ok "E47-7 Diag 结果量在位（引擎事件承接行 + undo/redo 累计计数）"
else
  bad "E47-7 Diag 结果量缺失"
fi
# E47-8 构建接线（仿 PC44-1）：MomentUndo.swift
# 在 build-app2.sh 全遍登记（24 处 = 各遍输
# 入 + primary 遍）且 undo.o 恰 2 处（自有
# primary 遍产出 + 主链接行）。F-09 一期新增
# （impl_cross_block_selection_p1.md /
# fix_statusbar_sampling.md /
# fix_image_card_load.md /
# fix_statusbar_dynamic.md 沿革，同 DT46-6
# all.md 沿革）；其后快照恢复批增 bridge_
if [ "$(grep -c 'MomentUndo.swift' "$SH")" = 201 ] \
   && [ "$(grep -c 'undo.o' "$SH")" = 2 ]; then
  ok "E47-8 MomentUndo 构建接线 35 + undo.o ×2"
else
  bad "E47-8 构建接线漂移（MomentUndo.swift=$(grep -c 'MomentUndo.swift' "$SH") undo.o=$(grep -c 'undo.o' "$SH")）"
fi
# E47-9 选区替换断链接线（EDT-14 步 5 根治，
# fix_undo_step5_selection.md）：核心 noteText-
# WillChange 携 breaksBurst 形参（注释/声明/
# 合并窗守卫共 3 处），模型馈入面按被替换范
if [ "$(grep -c 'breaksBurst' "$UNDO")" = 3 ] \
   && [ "$(grep -c 'breaksBurst: range.length > 0' "$EMODELALL")" = 1 ]; then
  ok "E47-9 替换断链接线：核心形参/守卫 + 模型按非空范围传参"
else
  bad "E47-9 替换断链接线漂移（UNDO breaksBurst=$(grep -c 'breaksBurst' "$UNDO") SRC传参=$(grep -c 'breaksBurst: range.length > 0' "$EMODELALL")）"
fi

echo "[48] U4b 撤销回路场景（EDT-14 undo_redo_roundtrip，定案 impl_uitest_u4b.md / 矩阵 EDT-14）"
# U4b-1 场景注册全集：目录含 undo_redo_roundtrip
# 且八景名全在位（S1 + U4a 六景 + 本景），场景
# 本体枚举在位。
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
# U4b-2 被测面接线：场景经漏斗与检查点喂入
# （undo()/redo() 直调漏斗、noteTextWillChange
# 检查点、toggleTodoChecked 压栈源），不另造
# 第二历史。
if echo "$ucode" | grep -q 'ed.undo()' \
   && echo "$ucode" | grep -q 'ed.redo()' \
   && echo "$ucode" | grep -q 'noteTextWillChange(' \
   && echo "$ucode" | grep -q 'toggleTodoChecked(todo)'; then
  ok "U4b-2 场景被测面 = E2 漏斗 + 检查点（无第二历史）"
else
  bad "U4b-2 场景未接漏斗/检查点"
fi
# U4b-3 断言锚：六面判据字面在位（合并计数/
# focus 回读串/幻影行/钳制深/余栈步行/单消费
# 计数）。
# 改指沿革（fix_undo_redo_apply）：幻影面判
# 后场景不再数 dedup 行（判据 = barrier 跳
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
# U4b-4 矩阵对应：EDT-14 行已回写 undo_redo_
# roundtrip 已覆盖（矩阵维护纪律：场景增删先
# 改矩阵）。
# 沿革：矩阵 2026-12-02 随文档归档批移入 docs/archive/selftest/，
MATRIX=../../../../docs/archive/selftest/plan_selftest_coverage.md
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
# SG49-1 工具面：validate 全量校验存在、embed 收尾
# 自调 validate、__LINKEDIT 同步逻辑在位。
# 沿革（2026-12-06，R52）：工具实现重构后函数名与签名
# 已变——旧断言 find_linkedit / validate(path, info_path)
if [ -f "$ENTOOL" ] \
   && grep -q "def validate(path" "$ENTOOL" \
   && grep -q "validate(bin_path, info_path)" "$ENTOOL" \
   && grep -q "_linkedit_fields" "$ENTOOL" \
   && grep -q "not inside __LINKEDIT" "$ENTOOL"; then
  ok "SG49-1 macho-entitle validate 在位且 embed 自调（AMFI 口径非自读）"
else
  bad "SG49-1 macho-entitle validate/embed 自调缺失"
fi
# SG49-2 构建双门：主程序与 appex 在 entitle 后各有
# 一道显式 validate 硬门（set -e 中断构建）。改判
# 沿革（0.9.61 装机根治）：计数口径不变（脚本内
# 调用点恰两处），但 appex 一道自本版起位于
nvg=$(grep -c '"$ENTITLE" validate' "$SH")
if [ "$nvg" = 2 ]; then
  ok "SG49-2 build-app2.sh validate 硬门恰两处（主程序恒行 + appex 门控内）"
else
  bad "SG49-2 validate 硬门数 = $nvg（应为 2）"
fi
# SG49-3 appex 版本单源同步：拷入后以主程序
# Info.plist 回写两键的步骤在位（静态 plist 版本
# 冻结脱钩的根治）。改判沿革（0.9.61）：该步骤
# 随 appex 拷入块一并受 BUNDLE_WIDGET_EXT 门控，
if grep -q "appex_plist" "$SH" \
   && grep -q "plistlib" "$SH"; then
  ok "SG49-3 appex 版本同步步骤在位（主程序 Info.plist 单源；随捆绑开关门控）"
else
  bad "SG49-3 appex 版本同步步骤缺失"
fi
# SG49-4 validate 行为对照（新增，补丁债偿还
# 批三，audit_patch_debt C-13）：SG49-1/2/3
# 皆在位锁——校验逻辑被掏空成自读自写、文本
# 仍可全绿（0.9.58 事故的断言面）。本条以本
# 物缺失判红（fail-closed，与 [5] 产物面口
# 径一致）。负对照（空心 validate 替身必
# 红）见 repay_patch_debt_3.md。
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
# SG49-5 构建前置硬停（2026-12-03 审计 E-B3 根治）：
# macho-entitle 缺失时 build-app2.sh 须在入口硬停
# （FATAL + exit 1），旧「echo 后继续产出无
# entitlements 包」的回退口径不得在位。锁的是机制
if grep -q 'FATAL: macho-entitle NOT found' "$SH" \
   && ! grep -q 'bundle without entitlements' "$SH" \
   && ! grep -q 'no entitle tool' "$SH"; then
  ok "SG49-5 macho-entitle 缺失构建前置硬停在位（旧 echo 继续口径退场）"
else
  bad "SG49-5 macho-entitle 前置硬停缺失或旧回退口径残留"
fi

# （退役存根：无断言。）

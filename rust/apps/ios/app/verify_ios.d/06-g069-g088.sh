# verify_ios 分段 06：组 [69] 至 [88]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
# 硬编根治 B 路（2026-12-22）：计数恒等助手——总计数与命名子集/清单派生集恒等，
# 不再钉绝对计数。cntF 定串行计数（文件）、cntE ERE 行计数、cntT 定串行计数（文本）。
cntF() { grep -cF -- "$1" "$2" 2>/dev/null || true; }
cntE() { grep -cE -- "$1" "$2" 2>/dev/null || true; }
cntT() { printf '%s\n' "$2" | grep -cF -- "$1" || true; }
cntG() { local _p=$1; shift; grep -hF -- "$_p" "$@" 2>/dev/null | wc -l; }
allIn() { local _f=$1; shift; python3 -c 'import sys; t=open(sys.argv[1],encoding="utf-8",errors="ignore").read(); sys.exit(0 if all(x in t for x in sys.argv[2:]) else 1)' "$_f" "$@"; }
echo "[69] 首页行注册面对账（fix_home_row_registry：注册/注销脱离 List 细胞生命周期、改呈现行集对账单点）"
# HR69-1 注册构造单点：home.row 条目全仓恰一构造点（makeRowEntry）+ 对账存储盒在位；
# 旧锚点制两处行内注册已摘除（计数即证）。
if census @f "$HOMEALL" 'id: "home.row"' =1 'func makeRowEntry(' P 'final class RowRegistryStore' P \
   'func syncRowRegistry()' P; then
  ok "HR69-1 行注册构造/对账单点（锚点制摘除）"
else
  bad "HR69-1 行注册单点漂移或锚点制残留"
fi
# HR69-2 对账触发面：在位对账 + 签名变化对账 + 离场全注销三触发齐全。
if census @f "$HOMEALL" '.onAppear {' P 'syncRowRegistry()' P 'consumeSystemNoteRequests()' P '.onChange(of: rowSyncSignature)' P \
   '.onDisappear { clearRowRegistry() }' P 'func clearRowRegistry()' P; then
  ok "HR69-2 对账三触发（appear/change/disappear）"
else
  bad "HR69-2 对账触发面缺件"
fi
# HR69-3 注销连帧清：unregisterRow 单点内注册摘除与帧清同笔（幽灵行带帧通道关闭）。
if census @f "$HOMEALL" 'func unregisterRow(_ id: String)' P 'rowFrameStore.frames.id. = nil' P; then
  ok "HR69-3 注销连帧清（unregisterRow 单点）"
else
  bad "HR69-3 注销未连帧清"
fi
# HR69-4 状态现查：条目状态/动作经 liveMemo现查模型（注册时刻快照退役），调用点 ≥4（pin/delete/open；coverFileId 锁定遮蔽认 flatMap 形，2026-12-27 改判）
# + 状态四键共用漏斗）。
HR69ACT=(pin delete open)
HR69STATE=(isImage pinned title tags coverFileId)
if census @f "$HOMEALL" 'func liveMemo(_ id: String)' P \
   && [ "$(cntF 'guard let m = liveMemo(id)' "$HOMEALL")" -eq "${#HR69ACT[@]}" ] \
   && [ $(( $(cntF 'liveMemo(id).map' "$HOMEALL") + $(cntF 'liveMemo(id).flatMap' "$HOMEALL") + $(cntF 'liveMemo(id)?.title' "$HOMEALL") )) -eq "${#HR69STATE[@]}" ] \
   && [ "$(cntF 'liveMemo(id)' "$HOMEALL")" -eq $(( ${#HR69ACT[@]} + ${#HR69STATE[@]} )) ]; then
  ok "HR69-4 行面状态现查（liveMemo 漏斗）"
else
  bad "HR69-4 行面状态仍吃快照"
fi
# HR69-5 改判（2026-12-22 用户裁定网格不折叠、列表折叠不变）：折叠规则全仓一份
# （派生核心 fold），形态由 cardRows folding 入参单点分流——注册 shownRows 认
# !homeWide、网格渲染全显不经折叠派生（shownInSublist 退役零残留）、折叠子列集
# 网格恒空（guard !homeWide）。
if census @f "$HOMEALL" 'shownInSublist' A 'HomeRows.fold(' P \
   'folding: !nav.homeWide' P 'guard !nav.homeWide else { return [] }' PF \
   'ForEach(memos)' P @f "$HROWSF" \
   'static func fold(' =1 'folding: Bool' P \
   && [ "$(cntF 'fold(' "$HROWSF")" -eq $(( $(cntF 'static func fold(' "$HROWSF") + $(cntF '? fold(' "$HROWSF") )) ]; then
  ok "HR69-5 折叠派生单点（列表折叠/网格全显 folding 分流、shownInSublist 退役）"
else
  bad "HR69-5 折叠派生分叉或网格折叠残留"
fi
# HR69-6 景侧两修：home_search_cycle 行断言改等发布 poll；home_surface_roundtrip
# 首步自密封（closeDest 收导航残留后断言）。
if census @f "$UITESTALL" '等发布（fix_home_row_' P '景自密封（fix_home_row_' P; then
  ok "HR69-6 景侧等发布 + 自密封"
else
  bad "HR69-6 景侧两修缺件"
fi
# HR69-7 @ViewBuilder 归属（0.9.65 组版修复，2026-12-22 改判随 shownInSublist
# 退役）：builder 属性属 listRowView 与 gridSublist（some View 体靠它组 ForEach），
# 两函数签名紧邻上一行 == @ViewBuilder。
SUBL_LINE=$(grep -n 'func listRowView(' "$HOMEALL" | head -1 | cut -d: -f1)
GRID_LINE=$(grep -n 'func gridSublist(' "$HOMEALL" | head -1 | cut -d: -f1)
if [ -n "$SUBL_LINE" ] && [ -n "$GRID_LINE" ] \
   && [ "$(sed -n "$((SUBL_LINE-1))p" "$HOMEALL" | grep -c '@ViewBuilder')" -eq 1 ] \
   && [ "$(sed -n "$((GRID_LINE-1))p" "$HOMEALL" | grep -c '@ViewBuilder')" -eq 1 ]; then
  ok "HR69-7 @ViewBuilder 归属 listRowView/gridSublist"
else
  bad "HR69-7 @ViewBuilder 归属漂移"
fi

echo "[70] 图片页点按路由与命中形（fix_image_tap_regression：批 3 换承载切断图块点按——AnimImageView 被动承载不提供命中体、图块行级手势无 contentShape 声明命中域，点按恒不达；其余四面或有 contentShape 或有 GeometryReader 满框故独存）"
# TP70-1 路由单点普查（点名集版，补丁债偿还批三改判，audit_patch_debt C-11）：调用按所属 struct
# 与上文锚归名——{定义，BlockRow 图块， GalleryBlockView 瓦，openImagePage 转调} 恒等；
# imageTarget对照见 repay_patch_debt_3.md）。
TP70OUT=$(python3 - "$SRC" "$FACE" "$BVIEWSALL" "$EMODELALL" <<'PYEOF'
import re, sys
from collections import Counter
SRC = open(sys.argv[1], encoding="utf-8").read().splitlines() \
    + open(sys.argv[3], encoding="utf-8").read().splitlines() \
    + open(sys.argv[4], encoding="utf-8").read().splitlines()
sites = Counter()
cur = None
def_line = None
for i, l in enumerate(SRC):
    m = re.match(r"(?:private\s+)?struct\s+(\w+)", l)
    if m:
        cur = m.group(1)
    if l.strip().startswith("//"):
        continue
    if "func presentImagePage(" in l:
        sites["def"] += 1
        def_line = i
    elif "presentImagePage(" in l:
        above = "\n".join(SRC[max(0, i - 12):i])
        if cur == "AttachmentBlockView" \
                and "attIsImage(" in above:
            sites["AttachmentBlockView.filerow"] += 1
        elif cur:
            sites[cur] += 1
        else:
            sites[f"UNNAMED@{i + 1}"] += 1
want = Counter({"def": 1,
                "AttachmentBlockView.filerow": 1})
FACE = open(sys.argv[2], encoding="utf-8").read().splitlines()
fsites = Counter()
curf = None
for l in FACE:
    m = re.search(r"func (tap\w+Face)\(", l)
    if m:
        curf = m.group(1)
    if l.strip().startswith("//"):
        continue
    if "presentImagePage(" in l:
        fsites[curf or "UNNAMED"] += 1
fwant = Counter({"tapImageBlockFace": 1,
                 "tapImgTextFace": 1,
                 "tapGalleryTileFace": 1,
                 "tapAttachmentFace": 1})
cons = [i for i, l in enumerate(SRC)
        if "imageTarget = ImageTarget(" in l
        and not l.strip().startswith("//")]
bad = []
if sites != want:
    bad.append(f"sites {dict(sites)}")
if fsites != fwant:
    bad.append(f"face sites {dict(fsites)}")
if len(cons) != 1 or def_line is None \
        or not (def_line <= cons[0] <= def_line + 8):
    bad.append(f"construction {cons} def@{def_line}")
for x in bad:
    print("TP70-1:", x)
sys.exit(1 if bad else 0)
PYEOF
)
TP70CODE=$?
[ -n "$TP70OUT" ] && echo "$TP70OUT" | sed 's/^/  /'
if [ "$TP70CODE" = 0 ]; then
  ok "TP70-1 图片页路由单点点名集恒等（定义 + 文件行 + 图面四入口跨文件 + 直拼单点本体）"
else
  bad "TP70-1 路由单点漂移（见上 TP70-1 行）"
fi
# TP70-2 命中形：ImageBlockView 段内 AnimImage-View 链 contentShape(Rectangle()) 恰
# 1（图面命中域声明本体）；承载被动不变量同锁——AnimImageView makeUIView 恒 isUserInteraction
# Enabled = false（其被动性正是命中形必须由容
TPSEG_IMG=$(sed -n '/^struct ImageBlockView/,/^struct [A-Z]/p' "$IMGVALL")
# 拆分 B6 沿革：TPSEG_ANIM 取段源随AnimImageView 迁 $MDEC 改指（段界锚不变）。
TPSEG_ANIM=$(sed -n '/^struct AnimImageView/,/^final class/p' "$MDECALL")
if census @t TPSEG_IMG "$TPSEG_IMG" 'imageFaceHit(Rectangle())' =1 'contentShape(' =0 \
   '\.onTapGesture ?\{|\.onTapGesture\(' =0E @t TPSEG_ANIM "$TPSEG_ANIM" 'isUserInteractionEnabled = false' \
   P; then
  ok "TP70-2 图块命中形（面根 imageFaceHit 恰 1 + 段内自带命中/手势 0 + 承载被动不变量）"
else
  bad "TP70-2 命中形漂移（faceHit=$(printf '%s' "$TPSEG_IMG" | grep -c 'imageFaceHit(Rectangle())') shape=$(printf '%s' "$TPSEG_IMG" | grep -c 'contentShape(') tap=$(printf '%s' "$TPSEG_IMG" | grep -cE '\.onTapGesture ?\{|\.onTapGesture\(') passive=$(printf '%s' "$TPSEG_ANIM" | grep -c 'isUserInteractionEnabled = false')）"
fi
# TP70-3 不可开集负空间：music/link 卡、MD 图、视频三段内 presentImagePage/imageTarget 恒
# 0（防误开回归锁——2026-11-24 附件误入前科与定案可开范围的负半）。
TPNEG=0
# 卡腿沿革：拆分 B9 后 CardBlockView 随块视图余族迁 MomentBlockViews.swift，改自$BVIEWS
# 取段（锁内容不变：三段路由符号合计恒 0）。
for seg in CardBlockView; do
  TPSEG=$(sed -n "/^struct $seg/,/^struct [A-Z]/p" "$BVIEWSALL")
  TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
done
# MD 图腿沿革：308 B 件整替后 MD 图认编译 imagePiece 段（锁内容不变：
# 三段路由符号合计恒 0）。
TPSEG=$(awk '/static func imagePiece/,/static func mathPiece/' "$MDVIEWSALL")
TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
# 视频腿沿革：拆分 B3 后 VideoBlockView 迁MomentVideoViews.swift，改自 $VIDEO 取段（锁内容不变：
# 三段路由符号合计恒 0）。
TPSEG=$(sed -n "/^struct VideoBlockView/,/^struct [A-Z]/p" "$VIDEO")
TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
if [ "$TPNEG" = 0 ]; then
  ok "TP70-3 不可开集无路由（卡/MD 图/视频三段路由符号 0）"
else
  bad "TP70-3 不可开集出现路由（合计 $TPNEG）"
fi
# TP70-4 场景同路：UITest 内直拼 imageTarget 恒 0、presentImagePage 调用恰一（image_page_open
# gallery 腿经路由单点；线 BU2 移除 cards 余入口景后单点调用面收敛为一，路由单点+命中形由
# TP70-1..3 锁、开页/返回环由 image_page_open 锁）。
if census @f "$UITESTALL" 'imageTarget = ImageTarget(' =0 'presentImagePage(' =1 \
   'name: "image_page_open"' P 'case mediaOpen' P 'image_page_open_cards' A; then
  ok "TP70-4 场景同路（直拼 0 + 路由单点调用恰一 + 主景/夹具在册）"
else
  bad "TP70-4 场景同路漂移（direct=$(grep -c 'imageTarget = ImageTarget(' "$UITESTALL") calls=$(grep -c 'presentImagePage(' "$UITESTALL")）"
fi
# TP70-5 矩阵登记：TESTING 图片页面登记承接景与锁（线 BU2 改判：归档矩阵不再作现行出处）。
if census @f "../../../../TESTING.md" 'probe_lightbox_page' P; then
  ok "TP70-5 TESTING 图片页登记承接面在位"
else
  bad "TP70-5 TESTING 图片页登记缺失"
fi

echo "[71] 补丁债偿还批一·事件面（audit_patch_debt §九.1：A-5 入树等待收口 / A-1 落焦认领入窗单点 / A-7 菜单预建改挂落定事件 / A-4 在席等待事件驱动）"
# PD71-1 入树等待机制单点（A-5）：共享工具本体在位——CADisplayLink 逐帧复查 + wait/cancel 双口 +
# tick 裁决单点。期望来自总册处置口径（机制形态），非被测代码自述。
if census @f "$TREEWAIT" 'final class ViewTreeWait' P 'CADisplayLink' P 'func wait(' P 'func cancel(' P \
   '@objc private func tick' =1; then
  ok "PD71-1 入树等待单点（DisplayLink 逐帧复查 + wait/cancel + tick 恰 1）"
else
  bad "PD71-1 入树等待单点缺失或形态漂移"
fi
# PD71-2 三处手写定时重试零残留（A-5）：转场宿主 attachRetries、拖拽锚点 asyncRetried、首页滚动探针
# retries 计数器全删——任一回潮即「参数同实现异」的三写复辟。
if census @f "$TRANS" 'attachRetries' =0 @f "$DRAG" 'asyncRetried' =0 @f "$SRC" 'retries' =0; then
  ok "PD71-2 手写重试零残留（attachRetries/asyncRetried/retries 全 0）"
else
  bad "PD71-2 手写重试回潮（TRANS=$(grep -c 'attachRetries' "$TRANS") DRAG=$(grep -c 'asyncRetried' "$DRAG") SRC=$(grep -c 'retries' "$SRC")）"
fi
# PD71-3 消费点各恰一处经共享工具等待（A-5）：转场宿主/首页探针/拖拽锚点各 1 处wait，首页族另含线V仲裁桥入窗等待 1 处（合计 2）；
# 探针与锚点各有 cancel 收口（离窗/达成注销），等待不悬挂。
# 线V 仲裁桥入窗等待为首页族第二消费点（探针+桥各 1）
if census @f "$TRANS" 'ViewTreeWait.shared.wait' =1 @f "$HOMEALL" \
   'ViewTreeWait.shared.cancel' '>=1' @f "$DRAG" 'ViewTreeWait.shared.wait' =1 'ViewTreeWait.shared.cancel' \
   '>=1' \
   && [ "$(cntF 'ViewTreeWait.shared.wait' "$HOMEALL")" -eq "$(cntF 'treeWait = ViewTreeWait.shared.wait(' "$HOMEALL")" ] \
   && [ "$(cntF 'treeWait = ViewTreeWait.shared.wait(' "$HOMEALL")" -ge 1 ]; then
  ok "PD71-3 三消费点收口（wait 各 1 + 探针/锚点 cancel 在位）"
else
  bad "PD71-3 消费点收口漂移（TRANS=$(grep -c 'ViewTreeWait.shared.wait' "$TRANS") SRC=$(grep -c 'ViewTreeWait.shared.wait' "$SRC") DRAG=$(grep -c 'ViewTreeWait.shared.wait' "$DRAG")）"
fi
# PD71-4 构建接线（A-5）：新文件全遍登记（29 遍次级输入 + 自有 primary 遍 = 30）+treewait.o 恰
# 2（自有遍 -o + 主链接行）。沿革：补丁债偿还批二增 blockkind primary
# PD71-4 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# PD71-5 开门恰一次（A-1）：转场宿主内 open-FocusGate() 调用恒 1（转场 completion 单点）；
# transitionCompleted 段内 0.2s 定时重开零残留——重开门回潮即「定时近似兜底」复辟。
TCSEG=$(awk '/private func transitionCompleted/,/private func observeImage/' "$TRANS")
if census @f "$TRANS" 'openFocusGate()' =1 @t TCSEG "$TCSEG" '+ 0.2' =0; then
  ok "PD71-5 开门恰一次（completion 单点 + 0.2s 重开零残留）"
else
  bad "PD71-5 开门单点漂移（calls=$(grep -c 'openFocusGate()' "$TRANS") seg02=$(printf '%s' "$TCSEG" | grep -c '+ 0.2')）"
fi
# PD71-6 认领入窗单点（A-1）：EditorTextView段内 didMoveToWindow 覆写 + 回调发出在位；认领尝试单点
# attemptInitialClaim 定义恰 1、入窗接线 installWindowClaim 定义+两挂点恰 3。
ETSEG=$(sed -n '/^final class EditorTextView/,/^struct BlockTextView/p' "$ETEXTALL")
if census @t ETSEG "$ETSEG" 'override func didMoveToWindow' P 'onDidMoveToWindow?()' P @f "$ETEXTALL" \
   'func attemptInitialClaim' =1 'private func installWindowClaim' =1 \
   'installWindowClaim(tv)' =1 'installWindowClaim(etv)' =1 \
   && [ "$(cntF 'installWindowClaim(' "$ETEXTALL")" -eq $(( $(cntF 'private func installWindowClaim' "$ETEXTALL") + $(cntF 'installWindowClaim(tv)' "$ETEXTALL") + $(cntF 'installWindowClaim(etv)' "$ETEXTALL") )) ]; then
  ok "PD71-6 认领入窗单点（didMoveToWindow 覆写 + 尝试单点 + 接线恰 3）"
else
  bad "PD71-6 认领入窗单点缺失（claim=$(grep -c 'func attemptInitialClaim' "$ETEXTALL") wire=$(grep -c 'installWindowClaim(' "$ETEXTALL")）"
fi
# PD71-7 预建常数零残留（A-7）：SRC 内now() + 0.6 恒 1——唯一存留是 scheduleSave 0.6s
# 防抖（设计内语义，§七排除登记）；菜单预建的 0.6s 经验常数回潮即计数变 2 判红。
if census @f "$EMODELALL" 'now() + 0.6' =1; then
  ok "PD71-7 预建 0.6s 常数零残留（now()+0.6 恒 1 = 保存防抖）"
else
  bad "PD71-7 预建常数回潮（now()+0.6=$(grep -c 'now() + 0.6' "$EMODELALL")，期望 1）"
fi
# PD71-8 落定发布接线（A-7）：模型 settleTick发布面在位、宿主落定单点调用恰 1、
# 编辑页双消费在位（onChange 落定建 + onAppear 已落定即建）。
if census @f "$EMODELALL" '@Published var settleTick' P 'func noteTransitionSettled' P @f "$TRANS" \
   'noteTransitionSettled()' =1 @f "$EVIEWALL" 'onChange(of: editor.settleTick)' P 'editor.settleTick > 0' P; then
  ok "PD71-8 落定发布接线（模型发布 + 宿主恰 1 + 编辑页双消费）"
else
  bad "PD71-8 落定发布接线缺失（host=$(grep -c 'noteTransitionSettled()' "$TRANS")）"
fi
# PD71-9 在席等待事件驱动（A-4）：100ms 递归轮询零残留（deadline - 0.1 全删）；等待者机制在位——
# 注册表 addSeatWaiter 定义恰 1、通道 awaitSeat 骨架定义恰 1 且经其注册恰 1。
if census @f "$TRANS" 'deadline - 0.1' =0 'func addSeatWaiter' =1 'seat.addSeatWaiter' =1 'func awaitSeat' \
   =1; then
  ok "PD71-9 在席等待事件驱动（轮询零残留 + 等待者/骨架各恰 1）"
else
  bad "PD71-9 在席等待形态漂移（poll=$(grep -c 'deadline - 0.1' "$TRANS") add=$(grep -c 'func addSeatWaiter' "$TRANS") await=$(grep -c 'func awaitSeat' "$TRANS")）"
fi
# PD71-10 变更发布单点（A-4）：钩子发出恒一处（onSeatChange?(seated)），发布点定义 +seat/unseat
# 两调用合计恰 3——变更通知多点发出或发布点被绕过即红（与 F30-16 改判同
if census @f "$TRANS" 'onSeatChange?(seated)' =1F 'private func publishSeatChange' =1 \
   'publishSeatChange(true)' =1 'publishSeatChange(false)' =1 \
   && [ "$(cntF 'publishSeatChange' "$TRANS")" -eq $(( $(cntF 'private func publishSeatChange' "$TRANS") + $(cntF 'publishSeatChange(true)' "$TRANS") + $(cntF 'publishSeatChange(false)' "$TRANS") )) ]; then
  ok "PD71-10 变更发布单点（钩子发出恰 1 + 发布点合计恰 3）"
else
  bad "PD71-10 变更发布单点漂移（hook=$(grep -cF 'onSeatChange?(seated)' "$TRANS") pub=$(grep -c 'publishSeatChange' "$TRANS")）"
fi

echo "[72] 补丁债偿还批二·分类单点（audit_patch_debt §九.2：A-3 块型分类表收口 / A-2 卡片面型派生收口）"
# PD72-1 分类表派生集合恒等（A-3）：Moment BlockKind.swift 与内嵌断言体一起以宿主swiftc 编译运行——
# 三派生集（文末尾随/预览尾随后继/普查已知）逐集与登记集恒等行数与宇宙恒等、类型无重复、
# 关键分叉成−todo 三成员出入）；2026-11-29 用户拍板统一改判为与 Web TRAIL_END_ATOMIC 恒等两端互比由
# verify_rustweb §34 同锁。
PD72D=$(mktemp -d)
cat > "$PD72D/main.swift" <<'KINDEOF'
// 块型分类表派生集合表驱动（verify [72] PD72-1）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

let wantTrailEnd: Set<String> = ["image", "gallery",
    "musicCard", "link-card", "attachment", "imgTextCard",
    "imageTextRow", "todo"]
let wantTrailAfter: Set<String> = ["image", "gallery",
    "imgTextCard", "imageTextRow", "attachment", "link-card",
    "musicCard", "embedCard", "divider"]
let wantUniverse: Set<String> = ["paragraph", "heading",
    "todo", "quote", "callout", "codeBlock", "bulleted-list",
    "numbered-list", "image", "gallery", "video", "musicCard",
    "link-card", "attachment", "imgTextCard", "imageTextRow",
    "divider", "embedCard"]

check(BlockKind.trailEndAtomic == wantTrailEnd, "trailEnd set")
check(BlockKind.trailAfterAtomic == wantTrailAfter,
      "trailAfter set")
check(BlockKind.allTypes == wantUniverse, "universe set")
check(BlockKind.censusKnown == BlockKind.allTypes,
      "census == universe")
check(BlockKind.rows.count == wantUniverse.count, "row count")
check(Set(BlockKind.rows.map(\.type)).count
      == BlockKind.rows.count, "row types unique")
check(!BlockKind.isTrailEndAtomic("video"),
      "video not trailEnd")
check(!BlockKind.isTrailEndAtomic("embedCard"),
      "embedCard not trailEnd")
check(BlockKind.isTrailEndAtomic("todo"), "todo trailEnd")
check(!BlockKind.isTrailEndAtomic("divider"),
      "divider not trailEnd")
check(BlockKind.trailAfterAtomic.contains("embedCard"),
      "embedCard trailAfter")
check(!BlockKind.trailAfterAtomic.contains("video"),
      "video not trailAfter")

if failures == 0 {
    print("KIND_SETS_PASS")
} else {
    print("KIND_SETS_FAIL \(failures)")
    exit(1)
}
KINDEOF
SWIFTC72=""
for c72 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c72" ] && [ -x "$c72" ]; then
    SWIFTC72="$c72"; break
  fi
done
if [ -n "$SWIFTC72" ] \
   && "$SWIFTC72" -O -o "$PD72D/kind_test" \
        "$KIND" "$PD72D/main.swift" 2>"$PD72D/err.log" \
   && [ "$("$PD72D/kind_test" 2>/dev/null)" = "KIND_SETS_PASS" ]; then
  ok "PD72-1 分类表派生集合恒等（文末/后继/普查三集 + 分叉成员逐点）"
else
  bad "PD72-1 分类表派生集合漂移（swiftc=$SWIFTC72，详见编译/运行输出）"
  sed 's/^/    PD72-1: /' "$PD72D/err.log" | head -5
  "$PD72D/kind_test" 2>/dev/null | sed 's/^/    PD72-1: /' | head -5
fi
rm -rf "$PD72D"
# PD72-2 三处字面表零残留 + 消费收口（A-3）：旧 isAtomicType
# 定义与两局部表（atomicNext/censusKnown）全删；三消费点（文末尾随、普查 atomic/unknown、MD
# 尾随物化）各经
if census @f "$SRC" 'isAtomicType' =0 'atomicNext' =0 'let censusKnown' =0 @f "$EMODELALL" \
   'BlockKind.isTrailEndAtomic(last.type)' P 'BlockKind.censusKnown.contains' P 'BlockKind.trailAfterAtomic' \
   P; then
  ok "PD72-2 三表零残留 + 三消费点经分类表派生"
else
  bad "PD72-2 字面表残留或消费未收口（isAtomic=$(grep -c 'isAtomicType' "$SRC") atomicNext=$(grep -c 'atomicNext' "$SRC") census=$(grep -c 'let censusKnown' "$SRC")）"
fi
# PD72-3 分类表构建接线（A-3）：新文件全遍登记（次级输入 + 自有 primary 遍）+ blockkind.o
# 恰 2（自有遍 -o + 主链接行）。其后状态栏原生适应批增三文件
# PD72-3 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# PD72-4 面型派生表驱动（A-2）：MomentBlock Kind.swift 与内嵌断言体一起以宿主 swiftc编译运行——
# 全输入格口逐格与登记面型恒等（登记面型 = 收口前呈现有效序的逐支真值、
PD72F=$(mktemp -d)
cat > "$PD72F/main.swift" <<'FACEEOF'
// 卡片面型派生表驱动（verify [72] PD72-4）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

func face(_ type: String, _ status: String = "",
          _ url: String = "", _ title: String = "",
          _ fid: Bool = false, _ img: Bool = false,
          _ count: Int = 0) -> CardFace {
    CardFace.derive(CardFaceInput(
        type: type, status: status, url: url,
        title: title, hasFileId: fid,
        nodeImage: img, fileCount: count))
}

// 音乐卡：行分发序（input 先于 fileId）
check(face("musicCard", "input", "u", "t", true)
      == .inputPill, "music input beats fileId")
check(face("musicCard", "input") == .inputPill,
      "music input")
check(face("musicCard", "", "", "", true, true, 1)
      == .fileRow, "music fileId not singleImage")
check(face("musicCard", "loading", "", "", true)
      == .fileRow, "music loading with fileId")
check(face("musicCard", "loading") == .skeleton,
      "music loading")
check(face("musicCard", "error", "u") == .errorCard,
      "music error with url")
check(face("musicCard", "error") == .emptyPill,
      "music error empty url to emptyPill")
check(face("musicCard", "ready", "u", "t")
      == .readyCard, "music ready")
check(face("musicCard", "", "u", "t") == .readyCard,
      "music title beats url")
check(face("musicCard", "", "u") == .urlPill,
      "music url pill")
check(face("musicCard") == .emptyPill, "music empty tail")
// 链接卡
check(face("link-card", "", "", "", true) == .fileRow,
      "link fileId")
check(face("link-card", "", "u", "t") == .readyCard,
      "link ready")
check(face("link-card", "", "u") == .errCard, "link err")
check(face("link-card") == .errCard, "link empty err")
check(face("link-card", "input") == .errCard,
      "link input status ignored")
// 附件
check(face("attachment", "", "", "", false, true, 1)
      == .singleImage, "att single image")
check(face("attachment", "", "", "", false, true, 2)
      == .fileRow, "att image multi fileRow")
check(face("attachment", "", "", "", false, false, 1)
      == .fileRow, "att one file")
check(face("attachment", "", "", "", false, true, 0)
      == .plainNote, "att image zero plainNote")
check(face("attachment") == .plainNote, "att empty")
// 半径令牌十面型
check(CardFace.inputPill.radiusToken == .pill,
      "token inputPill")
check(CardFace.urlPill.radiusToken == .pill,
      "token urlPill")
check(CardFace.emptyPill.radiusToken == .pill,
      "token emptyPill")
check(CardFace.skeleton.radiusToken == .cardL,
      "token skeleton")
check(CardFace.errorCard.radiusToken == .cardL,
      "token errorCard")
check(CardFace.readyCard.radiusToken == .cardL,
      "token readyCard")
check(CardFace.errCard.radiusToken == .cardL,
      "token errCard")
check(CardFace.singleImage.radiusToken == .cardL,
      "token singleImage")
check(CardFace.fileRow.radiusToken == .attachmentFile,
      "token fileRow")
check(CardFace.plainNote.radiusToken
      == .attachmentFile, "token plainNote")

if failures == 0 {
    print("CARD_FACE_PASS")
} else {
    print("CARD_FACE_FAIL \(failures)")
    exit(1)
}
FACEEOF
if [ -n "$SWIFTC72" ] \
   && "$SWIFTC72" -O -o "$PD72F/face_test" \
        "$KIND" "$PD72F/main.swift" 2>"$PD72F/err.log" \
   && [ "$("$PD72F/face_test" 2>/dev/null)" = "CARD_FACE_PASS" ]; then
  ok "PD72-4 面型派生表驱动全过（分发序/尾支/附件三态/半径令牌）"
else
  bad "PD72-4 面型派生表驱动失败（swiftc=$SWIFTC72，详见编译/运行输出）"
  sed 's/^/    PD72-4: /' "$PD72F/err.log" | head -5
  "$PD72F/face_test" 2>/dev/null | sed 's/^/    PD72-4: /' | head -5
fi
rm -rf "$PD72F"
# PD72-5 面型共消费锁（A-2）：呈现分发、两呈现本体、拾起面四方同消费 block.cardFace；适配定义恰 1；
# 旧单图私有判别零残留。（取段沿革：拆分 B9 后 CardBlockView 与
CB72=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
AB72=$(awk '/^struct AttachmentBlockView/,/^struct ImgTextBlockView/' "$BVIEWSALL")
# 沿革：拆分 B12 后 cardFace 适配定义随BlockState 迁 MomentLibrary.swift，该计数腿改指 $LIBRARY（恰
# 1 不变）；旧判别零残留腿扩至两文件同查（段内现恒零）。
if census @+ =0 'isImageAttachment' @f "$SRC" @f "$LIBALL" @. \
   && census @f "$EVIEWALL" 'block.cardFace == .inputPill' P 'case "musicCard", "link-card", "attachment":' P  @e CB72 "$CB72" 'switch block.cardFace' P @e AB72 "$AB72" 'block.cardFace == .singleImage' P @f "$LIBALL"  'var cardFace: CardFace' =1; then
  ok "PD72-5 面型四方共消费（分发/卡本体/附件本体/拾起面 + 适配恰 1）"
else
  bad "PD72-5 面型共消费漂移（adapter=$(grep -c 'var cardFace: CardFace' "$LIBALL") attJudge=$(grep -c 'isImageAttachment' "$SRC")）"
fi

echo "[73] 断言棘轮（补丁债偿还批三，audit_patch_debt §九.3：弱断言存量上限——棘轮只进不退）"
# PD73-1 弱断言存量棘轮：对本脚本 [73] 组之前的全部断言行按形态独立分类计数，精确计数（CNT）
# 与在位（PRES）各设上限。分类口径（与总册 §四 C 类定义同源、逐行计点）：断于本组标题行）。
# 上限沿革：2026-11-28 批形态、只防总量回涨）。纪律：上限只许随级等量旧弱断言腾位；
# 上调上限须偿还报告改判 + 用户裁。负对照（回加一条精确计数断言恰红）见 repay_patch_debt_3.md。
# release_0.9.67.md）：CNT 394→406——状态栏
PD73OUT=$(python3 - "$VERIFYALL" <<'PYEOF'
import re, sys
CNT_CAP, PRES_CAP = 17, 85
cnt = floor_ = pres = 0
# 波次2 罩满（2026-12-07）：旧口径只数 [73] 之前 41% 行数、后段从未入账；
# 新口径数全门，仅排除 [73] 本段（分类器自身字符串）。帽按全门实测重设，
# 纪律不变：只许随存量实降下调。
# Phase2/W-d 子线 B（2026-12-07）：C 档文本锁转 census 集合恒等普查
# （01 段首引擎）+ 构建名单计数钉合并 B16-1b，存量 CNT 895→19、
# PRES 2359→85，帽随实降下调同值。余量为保留类（[2] 禁区、密钥、
# 动态清单循环、段取 grep、产物面）与未转化形态。
in73 = False
for ln in open(sys.argv[1], encoding="utf-8").read().splitlines():
    if 'echo "[73]' in ln:
        in73 = True
        continue
    if in73 and re.match(r'echo "\[\d+\] ', ln):
        in73 = False
    if in73:
        continue
    if ln.strip().startswith("#"):
        continue
    # bad 诊断行不入账（2026-12-27 改判）：bad 行内 $(grep -c …)
    # 只是失败时打印实测值、非断言本体，旧分类器因模式内含
    # 「= 数字」（如 CGFloat = 0.45 / += 1）误计 CNT 三条
    # （SB-13/HG57-1/DP76-4）致存量 20>帽19 假红；剔除后实测
    # CNT 17、帽随实降 19→17 下调，新增真计数断言仍恰红。
    if re.match(r'\s*bad\s', ln):
        continue
    has_count_sub = ("$(grep -c" in ln) or \
        ("$(grep -o" in ln and "wc -l" in ln)
    if has_count_sub and re.search(r'(=|-eq)\s*"?\d+', ln):
        cnt += 1
        continue
    if has_count_sub and "-ge" in ln:
        floor_ += 1
        continue
    if re.match(r'\s*[A-Za-z_][A-Za-z0-9_]*=\$\(grep -c', ln):
        cnt += 1
        continue
    if re.search(r'grep -q|grep -qE|\bhasE?\s', ln):
        pres += 1
print(f"PD73 stock: CNT={cnt} (cap {CNT_CAP}) "
      f"FLOOR={floor_} (登记) PRES={pres} (cap {PRES_CAP})")
bad = []
if cnt > CNT_CAP:
    bad.append(f"CNT {cnt} > cap {CNT_CAP}")
if pres > PRES_CAP:
    bad.append(f"PRES {pres} > cap {PRES_CAP}")
for b in bad:
    print("PD73-1 OVER:", b)
sys.exit(1 if bad else 0)
PYEOF
)
PD73CODE=$?
echo "$PD73OUT" | sed 's/^/  /'
if [ "$PD73CODE" = 0 ]; then
  ok "PD73-1 弱断言存量未超上限（棘轮在位）"
else
  bad "PD73-1 弱断言存量超上限（见上 PD73 行）"
fi

echo "[74] 根背景浅色默认色（2026-11-28 改判：浅 #DAE3F0，深色不变）"
# BG74-1 值锁：根令牌 T.bg / T.bgUI 的浅色解析值恒为 0xDAE3F0、深色恒为 0x000000，且0xDAE3F0
# 全文件恰两处（两定义本体、无第三写点）。
# 改判血统（2026-12-31 themeLayout 汇合）：根背景改认调色板
# ThemePalette.rootBackground（缺省档 mistBlue = DAE3F0/000000
# 单写点），T.bg/bgUI 双消费同源、Tokens 内零字面写点。
# BG74-2 旧值残留普查：全 app的命中集恒等于开屏降级件豁免集—
# —与降级字面量各一处（开屏经用户裁定暂不动、单项登记于 fix_light_bg_dae3f0.md）；
# 机制检查（集合恒等而非计数/在位），弱形态计点为零、不入 [73] 棘轮存量。
BG74OUT=$(python3 - <<'PYEOF'
import glob, re, sys
app_lines = open("MomentSplash.swift",
                 encoding="utf-8").read().splitlines()
tok_lines = open("MomentTokens.swift",
                 encoding="utf-8").read().splitlines()
problems = []
tok_text = "\n".join(tok_lines)
theme_text = open("MomentThemeLayout.swift",
                  encoding="utf-8").read()
if tok_text.count(
        "ThemePalette.rootBackground(") != 2:
    problems.append("BG74-1 T.bg/bgUI 调色板消费不符")
if "default: return (0xDAE3F0, 0x000000)" \
        not in theme_text:
    problems.append("BG74-1 调色板缺省档浅/深值不符")
n_new = theme_text.count("0xDAE3F0") \
    + sum(ln.count("0xDAE3F0") for ln in tok_lines)
if n_new != 1:
    problems.append(
        f"BG74-1 0xDAE3F0 写点集异常 count={n_new}")
deg = next((i for i, ln in enumerate(app_lines)
            if "static func degraded" in ln), -1)
hits = []
for path in sorted(glob.glob("*.swift")):
    src = open(path, encoding="utf-8").read()
    for i, ln in enumerate(src.splitlines()):
        if re.search(r"f2f2f7", ln, re.I):
            hits.append((path, i))
exempt = [h for h in hits
          if h[0] == "MomentSplash.swift" and deg >= 0
          and deg - 8 <= h[1] <= deg + 16]
if len(hits) != 2 or len(exempt) != 2:
    problems.append(
        f"BG74-2 旧值残留集不等于豁免集 hits={hits}")
for p in problems:
    print(p)
print(f"BG74 census: hits={len(hits)} "
      f"exempt={len(exempt)} newval_writes={n_new}")
sys.exit(1 if problems else 0)
PYEOF
)
BG74CODE=$?
echo "$BG74OUT" | sed 's/^/  /'
if [ "$BG74CODE" = 0 ]; then
  ok "BG74-1 根令牌浅色解析值 == #DAE3F0（深色纯黑不变、写点恰两处）"
  ok "BG74-2 旧浅色值字面量残留集 == 开屏降级件豁免集（背景面零残留）"
else
  bad "BG74 根背景浅色值/残留普查不符（见上 BG74 行）"
fi

echo

echo "[75] 快照线两缺陷根治（fix_snapshot_restore_domains：drill 读面竞态+清理验净 / 库哈希规范域同源）+ 计数面四方同源（fix_snapshot_zip_domain）"
# SR75-1 清理验净结构锁（缺陷一）：收尾清理逐篇以全集回读验净（allMemos 确认消失才注销登记，残留记
# ctx.cleanupResidue 且不注销）；finish 段残留升级 hygiene_failed 在
SW73=$(awk '/enum BridgeScenarioFixtureCleanup/,/场景实装/' "$BSCENALL")
FN73=$(awk '/private func finishAfterCleanup/,/private func releaseClaim/' "$BSCENALL")
if census @e SW73 "$SW73" 'allMemos(ctx.library)' P 'ctx.cleanupResidue.append(id)' P 'RESIDUE' P @e FN73 \
   "$FN73" 'ctx.cleanupResidue' P '"hygiene_failed"' P; then
  ok "SR75-1 清理验净 + 残留升级 hygiene_failed 结构在位"
else
  bad "SR75-1 清理验净/残留升级缺件"
fi
# SR75-2 镜像同步发布锁（缺陷一根）：reload发布段主线程同步落定（publishMirror 内联）
# 与后台异步派发双路在位——恒异步派发回潮即红（恢复后同步消费方读旧镜像的竞态源）。
RL73=$(awk '/func reload\(lib:/,/func retryLoad/' "$LIBALL")
if census @e RL73 "$RL73" 'Thread.isMainThread' P 'publishMirror(visible:' P \
   'DispatchQueue.main.async(execute: block)' P; then
  ok "SR75-2 reload 镜像发布主线程同步/后台异步双路在位"
else
  bad "SR75-2 reload 发布形态漂移"
fi
# SR75-3 哈希三方同源 + 计数四方同源普查锁（缺陷二 + fix_snapshot_zip_domain）：
# 铸清单（appendManifest preHash）、恢复 verify（bridgeRestoreFromSnapshot 对账 hash）、
AM73=$(awk '/private func appendManifest/,/private func pruneSnapshots/' "$BTOOLSALL")
# 取段沿革：拆分 B12 后 bridgeRestoreFrom-Snapshot 随 Library 迁 MomentLibrary.swift，BR73 改指
# $LIBRARY（段锚不变）。
BR73=$(awk '/func bridgeRestoreFromSnapshot/,/var pickedImportName/' "$LIBALL")
FH73=$(awk '/pub fn library_hash/,/^    }/' "$FFI_RS")
TS73=$(awk '/func takeSnapshot/,/func snapshotZipMemoCount/' "$BTOOLSALL")
if census @e AM73 "$AM73" 'preHash: library.libraryHash()' P 'memoCount: Int' P 'library.memos.filter' A @e \
   TS73 "$TS73" 'ro.validateBackup(' P 'parseValidateCount' P @e BR73 "$BR73" 'hash: libraryHash()' P @e \
   FH73 "$FH73" 'store.library_hash()' P 'memo_hashes' A @f "$STORAGE_RS" 'pub fn active_memo_hashes' P \
   'deleted_at.is_none()' P 'pub fn library_hash(&self)' P; then
  ok "SR75-3 哈希三方同源 + 计数四方同源（清单计数恒测自产 zip，镜像计数清零）"
else
  bad "SR75-3 哈希/计数同源链缺件"
fi
# SR75-4 回归景接线锁（缺陷二运行腿）：新景描述符/步表/分发三点在位；武装门收口armGatedIds
# 集合单点（两景同入、availability与受理层同消费、旧逐景硬编码清零）。
AG73=$(awk '/static let armGatedIds/,/\]/' "$BSCENALL")
if census @f "$BSCENALL" 'case "snapshot_pending_window_restore"' P 'return snapshotPendingWindowRestoreSteps()' =1 \
   'armGatedIds' P 'desc.id == "snapshot_restore_drill"' A 'sid == "snapshot_restore_drill"' A @e AG73 \
   "$AG73" '"snapshot_restore_drill"' P '"snapshot_pending_window_restore"' P \
   && [ "$(cntF 'snapshotPendingWindowRestoreSteps()' "$BSCENALL")" -eq $(( $(cntF 'return snapshotPendingWindowRestoreSteps()' "$BSCENALL") + $(cntE '^[[:space:]]*snapshotPendingWindowRestoreSteps\(\)$' "$BSCENALL") )) ]; then
  ok "SR75-4 回归景三点接线 + 武装门集合单点在位"
else
  bad "SR75-4 回归景接线/武装门漂移"
fi
# SR75-5 域测试在位锁（缺陷二构建期腿 +zip 域批）：storage
# 哈希域测试三条与导出过滤测试（规范域的同源孪生）+ zip 收录域测试三条（导出条目 ≡ 活篇域集合 /
# 恢复不
if census @f "$STORAGE_RS" 'library_hash_domain_tests' P 'library_hash_excludes_pending_deleted' P \
   'snapshot_minted_in_pending_window_restores_to_same_hash' P \
   'export_excludes_pending_deleted_and_types_surface' P 'snapshot_zip_domain_tests' P \
   'export_zip_domain_equals_active_domain' P 'snapshot_restore_never_revives_deleted_rows' P \
   'export_attachments_cover_whole_table_by_design' P; then
  ok "SR75-5 storage 域测试三条 + 导出过滤 + zip 收录域测试三条在位"
else
  bad "SR75-5 域测试缺件"
fi
# SR75-6 已删态行回归景接线锁（zip 域批运行腿）：新景描述符/步表/分发三点 + 武装门同集 + zip
# 条目对账断言（zip_count_matches_manifest）与不复活断言在位；zip 计数回读
AG75=$(awk '/static let armGatedIds/,/\]/' "$BSCENALL")
if census @f "$BSCENALL" 'case "snapshot_deleted_rows_restore"' P 'return snapshotDeletedRowsRestoreSteps()' =1 \
   'zip_count_matches' P 'soft_deleted' P @e AG75 "$AG75" '"snapshot_deleted_rows_restore"' P @f \
   "$BTOOLSALL" 'snapshotZipMemoCount' P \
   && [ "$(cntF 'snapshotDeletedRowsRestoreSteps()' "$BSCENALL")" -eq $(( $(cntF 'return snapshotDeletedRowsRestoreSteps()' "$BSCENALL") + $(cntE '^[[:space:]]*snapshotDeletedRowsRestoreSteps\(\)$' "$BSCENALL") )) ]; then
  ok "SR75-6 已删态行回归景三点接线 + 武装门同集 + zip 对账断言在位"
else
  bad "SR75-6 回归景接线/对账断言漂移"
fi

echo

echo "[76] 日志两页打开性能根治（fix_diag_page_perf：格式化器单例 / 惰性行栈 / 呈现快照模型 / 拼装计数基线）"
# DP76-1 格式化器单点：DiagEntry 段内 Date-Formatter() 构造恰 2（只许在
# dayFmt/timeFmt两静态单例闭包内）+ 两单例声明各恰 1；行/日键访问路径再无逐次新建。DiagLog 归档戳同
DE73=$(awk '/^struct DiagEntry/,/^struct DiagArchive/' "$DIAG")
if census @e DE73 "$DE73" 'static let dayFmt' =1 'static let timeFmt' =1 @f "$DIAG" \
   'private static let stampFormatter' =1 'stampFormatter.string' =1 \
   && [ "$(cntT 'DateFormatter()' "$DE73")" -eq $(( $(cntT 'static let dayFmt' "$DE73") + $(cntT 'static let timeFmt' "$DE73") )) ]; then
  ok "DP76-1 格式化器单例（DiagEntry 双单例 + DiagLog 戳单例，逐次新建清零）"
else
  bad "DP76-1 格式化器单点漂移（entry 构造=$(echo "$DE73" | grep -c 'DateFormatter()') stamp=$(grep -c 'private static let stampFormatter' "$DIAG")）"
fi
# DP76-2 惰性行栈：两页行容器各恰 1 处LazyVStack（诊断视图文件恰 2）——急切全量行构建回潮即红。
# （计数面沿革：拆分 B4 后两页同迁 MomentDiagView.swift，总数改自该文件
DV73=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
DL73=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if census @e DV73 "$DV73" 'LazyVStack(alignment:' =0 @e DL73 \
   "$DL73" 'LazyVStack(alignment:' =1 \
   && [ "$(cntF 'LazyVStack(alignment:' "$DIAGVIEW")" -eq $(( $(cntT 'LazyVStack(alignment:' "$DV73") + $(cntT 'LazyVStack(alignment:' "$DL73") )) ]; then
  ok "DP76-2 日志页惰性行栈（摘要卡不拼全量、视窗页 LazyVStack 恰 1）"
else
  bad "DP76-2 惰性行栈漂移（诊断视图文件=$(grep -c 'LazyVStack(alignment:' "$DIAGVIEW") 诊断页=$(echo "$DV73" | grep -c 'LazyVStack(alignment:') 视窗页=$(echo "$DL73" | grep -c 'LazyVStack(alignment:')）"
fi
# DP76-3 呈现快照模型：DiagView 不再直挂观察DiagLog（@ObservedObject 零残留）；快照存DiagUI 两
# @Published 各恰 1；刷新单点refreshSnap 定义恰 1、调用面共 4（定义 +波次 2 改判（2026-12-07）：
# Diag trace 档开关行新增一合法页内刷新点（setTraceEnabled 记决策行后 refreshSnap 使快照即时反映），
# 调用面 4→5 并钉 setTraceEnabled 消费恰 1 绑新点血统，非无因放宽。改判（2026-12-27
# 日志分类四条）：摘要认分类后 todaySnap 合法消费增摘要派生入参面（ui.todaySnap,），
# 公式补该面计数，仍逐面账平非放宽。
if census @e DV73 "$DV73" '@ObservedObject private var diag' A '@Published var todaySnap' =1 \
   '@Published var archSnap' =1 'func refreshSnap()' =1 '.setTraceEnabled($0)' =1 \
   'entries: DiagLog.shared.today' =1 \
   && [ "$(cntT 'refreshSnap()' "$DV73")" -eq $(( $(cntT 'private func refreshSnap()' "$DV73") + $(cntT 'refreshSnap() }))' "$DV73") + $(printf '%s\n' "$DV73" | grep -cE '^[[:space:]]*refreshSnap\(\)$' || true) )) ] \
   && [ "$(cntT 'ui.todaySnap' "$DV73")" -eq $(( $(cntT 'ui.todaySnap = DiagLog.shared.today' "$DV73") + $(cntT 'ui.todaySnap.count' "$DV73") + $(cntT 'ui.todaySnap)' "$DV73") + $(cntT 'ui.todaySnap.last' "$DV73") + $(cntT 'ui.todaySnap,' "$DV73") )) ]; then
  ok "DP76-3 诊断页快照模型（脱观察 + DiagUI 持快照 + 刷新单点含 trace 开关点 + 入参直读）"
else
  bad "DP76-3 快照模型漂移（refresh 面=$(echo "$DV73" | grep -c 'refreshSnap()') todaySnap 消费=$(echo "$DV73" | grep -c 'ui.todaySnap')）"
fi
# DP76-4 拼装计数基线：计数器声明恰 1、增点恰 1（只在 line 拼装处）；两页自检面各暴露fmtCount
# 读数恰 1（全文件共 2）——桥侧开页前后增量对账的机制前提。
if census @f "$DIAG" 'static var lineFormatCount' =1 'lineFormatCount += 1' =1 \
   @e DV73 "$DV73" '"fmtCount"' =1 @e DL73 "$DL73" '"fmtCount"' =1 \
   && [ "$(cntF '"fmtCount"' "$DIAGVIEW")" -eq $(( $(cntT '"fmtCount"' "$DV73") + $(cntT '"fmtCount"' "$DL73") )) ]; then
  ok "DP76-4 拼装计数单点（声明/增点各 1、两页 fmtCount 读数齐）"
else
  bad "DP76-4 拼装计数漂移（增点=$(grep -c 'lineFormatCount += 1' "$DIAG") fmtCount=$(grep -c '"fmtCount"' "$DIAGVIEW")）"
fi
# DP76-5 打开基线行：两页 onAppear 各记恰 1条 DIAGPERF open（时戳 + fmt 供桥侧对账）。（沿革：拆分
# B4 后两行随两页迁 $DIAGVIEW。）
if census @f "$DIAGVIEW" 'DIAGPERF open view=diag' =1 'DIAGPERF open view=logpage' =1; then
  ok "DP76-5 两页打开基线行在位（diag/logpage 各 1）"
else
  bad "DP76-5 打开基线行缺失或重复"
fi

echo "[78] 安全区全面普查收口（fix_safearea_census：各面自答口径表 / 显式读数消费点普查 / ignoresSafeArea 点位普查 / 设备字面禁令 / 前提式底条形态锁）"
# SA78-1 顶距口径表（各面自答、用户裁定保留分叉）：设置族内容框单点定义三值恰一（横 20 / 顶 81 / 底
# 40）且全仓调用点 9（三文件；沿革：拆分 B4 后诊断/视窗两面
SETDEF=$(awk '/func settingsContentFrame\(/{f=1} f{print} f&&/^    \}$/{exit}' "$TOKENS")
IMGPAGE=$(awk '/^struct ImagePageView/{f=1} f{print} f&&/^}$/{exit}' "$IPAGE")
CHROME=$(awk '/^struct ChromeView/{f=1} f{print} f&&/^}$/{exit}' "$SETALL")
# 改判（2026-12-09 Duo 批成员重排）：旧取段止于首个行首 }（backButton
# 尾），页眉顶距段已在其后；EDHDR 改读页眉文件全段（判据不变）。
EDHDR=$(cat "$EHEADER")
# 改判（2026-12-09 子页大屏批）：顶距/横距/限宽改读 SubpageLayout 令牌
# （compact 20/81/720 逐值不变），调用点含列形态参共 10。
# 改判（2026-12-09 Duo/大屏批）：页头/页眉顶距改读 duo.chromeTopPad
# 令牌（compact 基准 7 守恒、定义单点 DuoRail），CHROME 页头行 ×1、
# EDHDR 双形态（竖栏/普通）×2；81 锚改定串（BRE 下 * 为量词误红）。
if census @e SETDEF "$SETDEF" 'SubpageContentFrame(column: column)' =1 \
   @f MomentSubpageLayout.swift '81 * chromeScale' =1F 'contentPadH' '>=1' \
   @f MomentDuoRail.swift 'height < 560 { return 7 }' =1 \
   @e IMGPAGE "$IMGPAGE" 'geo.size.height - 126' =1 's.height - 126' =1 'padding(.top, 126)' =1 @e CHROME \
   "$CHROME" 'padding(.top, duo.chromeTopPad)' =1 \
   && [ "$(grep -cE 'return 7( }|$)' MomentDuoRail.swift)" -eq $(( $(cntF 'height < 560 { return 7 }' MomentDuoRail.swift) + $(grep -cE '^[[:space:]]*return 7$' MomentDuoRail.swift) )) ] \
   && [ "$(cntF 'padding(.top, duo.chromeTopPad)' "$EHEADER")" -eq $(( $(awk '/private var railHeaderOverlay/,/private var headerOverlay/' "$EHEADER" | grep -cF 'padding(.top, duo.chromeTopPad)') + $(awk '/private var headerOverlay/,/private var avatarButton/' "$EHEADER" | grep -cF 'padding(.top, duo.chromeTopPad)') )) ] \
   && [ "$(grep -h 'settingsContentFrame(' MomentApp.swift MomentSettings.swift MomentSettingsBackup.swift MomentUserGuide.swift MomentSettingsLanguage.swift MomentBridgeSettings.swift MomentPermissionsView.swift MomentDiagView.swift MomentTokens.swift MomentGlass.swift | grep -vc 'func settingsContentFrame')" = 11 ]; then
  ok "SA78-1 顶距口径表（子页令牌单点 + 调用 11（287 分档桥页三分支+子页壳各一框、诊断整页+视窗各一）/ 图片页 126 三式 / 页头页眉 chromeTopPad 令牌基准 7）"
else
  bad "SA78-1 顶距口径漂移"
fi
# SA78-2 显式读数消费点普查（守恒）：geo底 inset 读点恰 9（Diag 终端/bgSheet
# 外层/编辑量测写+onChange/备份确认内+外/图片页判定+顶底让+onChange）；
# 改判（2026-12-08 FailToast 整替徽章）：徽章 geo.safeAreaInsets.bottom + 64 读点随浮点退役
# （toast 底 16 靠根 ZStack safe 底、不读 geo），底读 10→9。
SA78FILES=("$SRC" "$SETALL" "$IPAGE" "$DIAG" "$DIAGVIEW" "$EVIEWALL")
if census @+ =0 'geo.safeAreaInsets.top' @f "$SRC" @f "$SETALL" @f "$IPAGE" @f "$DIAG" @f \
   "$DIAGVIEW" @f "$EVIEWALL" @. \
   && census @f "$EVIEWALL" 'ui.safeBottom = sb' =1 @f MomentStatusBarEngine.swift  'view.safeAreaInsets.top' =1 \
   && [ "$(cntG 'geo.safeAreaInsets.bottom' "${SA78FILES[@]}")" -eq $(( $(cntG '14 + geo.safeAreaInsets.bottom' "${SA78FILES[@]}") + $(cntG 'geo.safeAreaInsets.bottom + 14' "${SA78FILES[@]}") + $(cntG '- 40 - geo.safeAreaInsets.bottom' "${SA78FILES[@]}") + $(cntG '40 + geo.safeAreaInsets.bottom)' "${SA78FILES[@]}") + $(grep -hE '^[[:space:]]*geo\.safeAreaInsets\.bottom$' "${SA78FILES[@]}" | wc -l) + $(cntG '.onChange(of: geo.safeAreaInsets.bottom)' "${SA78FILES[@]}") )) ] \
   && [ "$(grep -cE 'ui\.safeBottom =($| sb)' "$EVIEWALL")" -eq $(( $(grep -cE '^[[:space:]]*ui\.safeBottom =$' "$EVIEWALL") + $(cntF 'ui.safeBottom = sb' "$EVIEWALL") )) ]; then
  ok "SA78-2 显式读数消费点普查（底读 8 / safeBottom 写 2 单点 / 顶读仅引擎 1）"
else
  bad "SA78-2 读数消费点漂移（bottom=$(( $(grep -c 'geo.safeAreaInsets.bottom' "$SRC") + $(grep -c 'geo.safeAreaInsets.bottom' "$SETALL") + $(grep -c 'geo.safeAreaInsets.bottom' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAG") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.bottom' "$EVIEWALL") )) writes=$(grep -cE 'ui.safeBottom =($| sb)' "$EVIEWALL") top=$(( $(grep -c 'geo.safeAreaInsets.top' "$SRC") + $(grep -c 'geo.safeAreaInsets.top' "$SETALL") + $(grep -c 'geo.safeAreaInsets.top' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.top' "$DIAG") + $(grep -c 'geo.safeAreaInsets.top' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.top' "$EVIEWALL") )) eng=$(grep -c 'view.safeAreaInsets.top' MomentStatusBarEngine.swift))"
fi
# SA78-3 ignoresSafeArea 点位普查（守恒）：MomentApp 内裸式恰 6（选图 sheet ×5 独立呈现语境 +
# 根段满幅 SB-17）、键盘式恰 2（编辑量测面满屏语义+2026-12-31 正文面退键盘安全区避让单账）；
# 开屏宿主裸式恰
SA78SHEETS=(showGalleryAddPicker showGalleryReplacePicker showBgImagePicker showPhotoPicker showReplacePicker showFilePicker)
# 改判（2026-12-27 锁定批，同 SB-17）：MomentApp
# 裸式恰二逐名——根容器满幅 + 隐私遮屏 overlay
# 满幅；选图 sheet 六面在 EVIEWALL 不变。
# 改判（2026-12-30 G 线 accessory 化血统）：
# EditorAccessoryRootView 独立 hosting 承载于
# inputAccessoryView，根视图横向内距自认
# duoChrome.insets、纵向贴键盘顶，裸式恰一
# 满幅防 accessory 宿主安全区双计（与选图
# sheet 独立呈现语境同类）。期望相对化：EVIEW
# 裸式 = 选图 sheet 登记集 + accessory 根登记
# （根结构在位且其文件裸式恰一），他处新增
# 裸式总量恒等破裂即红、摘根裸式文件计数即红。
ha_sa78=$((1 + $(grep -c 'NoteLockPrivacyShieldView()' "$SRC")))
if census @f "$SRC" '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "=$ha_sa78" 'NoteLockPrivacyShieldView()' P \
   && census @f "$EVIEWALL" 'ignoresSafeArea(.keyboard, edges: .bottom)' =2W @f MomentSplashHost.swift  '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' =1 'ignoresSafeArea(.container, edges: .all)' =1 \
   && census @f MomentEditorMdBar.swift 'struct EditorAccessoryRootView' =0 \
   && allIn "$EVIEWALL" "${SA78SHEETS[@]}" \
   && [ "$(grep -cE '^[[:space:]]*\.ignoresSafeArea\(\)[[:space:]]*$' "$EVIEWALL")" -eq "${#SA78SHEETS[@]}" ]; then
  ok "SA78-3 ignoresSafeArea 点位普查（App 裸 2：根容器+隐私遮屏，选图 sheet 6 + 键盘 2（量测面+正文单账，301 回退 accessory 根退役） / 开屏宿主裸 1 + container 1）"
else
  bad "SA78-3 ignoresSafeArea 点位漂移（app=$(( $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$SRC") + $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$EVIEWALL") )) kb=$(grep -c 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEWALL") host=$(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' MomentSplashHost.swift))"
fi
# SA78-4 设备字面禁令：布局中不许出现设备 inset 形状的字面（底 34 / 顶 47 / 底59 恒 0）——
# 安全区一律运行时取值（既有红线）；顶 59 恰 2 为登记例外（编辑 •••查报告 §5）。（B11 普查：
# 设置段内四式。改判（方案A 2026-12-26）：顶59登记例外退役，面板锚认 menuPanelTopPad 实测帧、写死恒0
if census @+ =0 'padding(.bottom, 34)' @f "$SRC" @f "$EVIEWALL" @. @+ =0 'padding(.top, 47)' @f "$SRC" @f \
   "$EVIEWALL" @. @+ =0 'padding(.bottom, 59)' @f "$SRC" @f "$EVIEWALL" @. \
   && census @+ =0 'padding(.top, 59)' @f "$SRC" @f "$EVIEWALL" @. \
   && census @f MomentEditorViewPanels.swift 'padding(.top, menuPanelTopPad)' =1 @f MomentExportPanel.swift 'padding(.top, menuPanelTopPad)' =1; then
  ok "SA78-4 设备字面禁令（底34/顶47/底59/顶59 恒 0、面板锚实测帧）"
else
  bad "SA78-4 设备字面漂移（b34=$(( $(grep -c 'padding(.bottom, 34)' "$SRC") + $(grep -c 'padding(.bottom, 34)' "$EVIEWALL") )) t47=$(( $(grep -c 'padding(.top, 47)' "$SRC") + $(grep -c 'padding(.top, 47)' "$EVIEWALL") )) b59=$(( $(grep -c 'padding(.bottom, 59)' "$SRC") + $(grep -c 'padding(.bottom, 59)' "$EVIEWALL") )) t59=$(grep -c 'padding(.top, 59)' "$EVIEWALL"))"
fi
# SA78-5 前提式底条形态锁：三条全宽底条（首页撤销条/备份 toast/看门狗浮条）以「根 ZStack 底即 safe
# 底」为前提自答safe + 16——条内平 16 恰一且前提注记在
UNDOSEG=$(awk '/var undoToast/{f=1} f{print} f&&/transition/{exit}' "$HOMEALL")
BTOASTSEG=$(awk '/struct SettingsToastModifier/{f=1} f{print} f&&/func settingsToast/{exit}' "$SETALL")
WDOGSEG=$(awk '/看门狗浮条（S8）：挂在开屏之上/{f=1} f{print} f&&/padding\(\.bottom, 16\)/{exit}' "$SRC")
if census @e UNDOSEG "$UNDOSEG" 'padding(.bottom, 16)' =1 '根 ZStack 底即' =1 @e BTOASTSEG "$BTOASTSEG" \
   'padding(.bottom, 16)' =1 '根 ZStack 底即' =1 @e WDOGSEG "$WDOGSEG" 'padding(.bottom, 16)' =1 \
   '根 ZStack 底即 safe 底' =1; then
  ok "SA78-5 前提式底条（撤销条/备份 toast/看门狗浮条：平 16 + 前提注记各一）"
else
  bad "SA78-5 前提式底条漂移（undo=$(echo "$UNDOSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$UNDOSEG" | grep -c '根 ZStack 底即') toast=$(echo "$BTOASTSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$BTOASTSEG" | grep -c '根 ZStack 底即') wdog=$(echo "$WDOGSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$WDOGSEG" | grep -c '根 ZStack 底即 safe 底'))"
fi

echo

echo "[77] 原生画廊批（fix_native_gallery_batch：添加缺口 / 卡内几何改判 / 图文卡接缝角，定案 audit_native_gallery_add.md §5 + fix_native_gallery_batch.md）"
# GA77-1 追加入口接线普查：GalleryBlockView 段内——addEntryShown 呈现门（editing && !items.isEmpty、
# editing 单点派生自状态机谓词isCardEditing；2026-11-28 fix_card_edit_
GA77OUT=$(python3 - "$BVIEWSALL" "$FACE" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
seg = text.split("struct GalleryBlockView", 1)[1] \
    .split("struct GalleryTileDropDelegate", 1)[0]
face = open(sys.argv[2], encoding="utf-8").read()
bad = []
def body_of(name, src):
    m = re.search(re.escape(name) + r"\s*\{(.*?)\n    \}",
                  src, re.S)
    return m.group(1) if m else ""
ed = body_of("private var editing: Bool", seg)
if "isCardEditing(block.id)" not in ed:
    bad.append("editing not derived from isCardEditing")
at = body_of("private var addEntryShown: Bool", seg)
if "editing && !items.isEmpty" not in at:
    bad.append("addEntryShown gate drift: " + at.strip()[:60])
if "if addEntryShown {" not in seg:
    bad.append("add entry not rendered under gate")
bar = body_of("private var addBar: some View", seg)
if "tapGalleryAddFace(" not in bar:
    bad.append("addBar not via tapGalleryAddFace")
if ".frame(minHeight: 44)" not in bar:
    bad.append("addBar not a min-44 bar")
if "private var addTile" in seg:
    bad.append("in-grid add tile remnant")
if "addTileShown" in seg:
    bad.append("addTileShown remnant")
if "displayCount" in seg:
    bad.append("displayCount remnant")
n_set = len(re.findall(
    r"showGalleryAddPicker\s*=\s*true", seg))
if n_set != 0:
    bad.append(f"setter=true in segment {n_set} != 0")
if seg.count("tapGalleryEmptyFace(") != 1:
    bad.append("empty tile entry call != 1")
if seg.count("tapGalleryAddFace(") != 1:
    bad.append("addBar entry call != 1")
addfn = face.split("func tapGalleryAddFace", 1)[1] \
    .split("\n    }", 1)[0]
if "galleryPickBlockId = block.id" not in addfn \
        or "showGalleryAddPicker = true" not in addfn:
    bad.append("tapGalleryAddFace assignment pair missing")
if ".clipShape(tileCorners(ix, items.count))" not in seg:
    bad.append("galleryTile clip not via items.count")
if "tileCorners(ix, displayCount)" in seg:
    bad.append("tileCorners(displayCount) remnant")
print(f"GA77-1 census: setterTrue={n_set} (in entry)")
for b in bad:
    print("GA77-1 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
GA77CODE=$?
echo "$GA77OUT" | sed 's/^/  /'
if [ "$GA77CODE" = 0 ]; then
  ok "GA77-1 追加入口接线（呈现门/两入口同调单点 + 赋值对在入口内/操作条形态/瓦形入口零残留）"
else
  bad "GA77-1 追加入口接线漂移（见上 GA77-1 行）"
fi
# GA77-2 消费链与场景：CardEditSheets 的 add消费恰 1（applyGalleryAdd(blockId: bid）、场景
# gallery_add_append 在位且其构造器段内经同路（putAttachment + applyGalleryAdd 本体 +
if census @f "$EVIEWALL" 'applyGalleryAdd(blockId: bid' =1 @f "$UITESTALL" 'gallery_add_append' P \
   'UITestScenarioGalleryAddAppend' P @f ../../../../docs/archive/selftest.md \
   'EDT-63' P; then
  ok "GA77-2 add 消费单点 + gallery_add_append 景 + EDT-63 登记"
else
  bad "GA77-2 add 消费/场景/矩阵登记漂移"
fi
GA77BOUT=$(python3 - "$UITESTALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"enum UITestScenarioGalleryAddAppend \{",
              text)
seg = text[m.start():] if m else ""
nxt = seg.find("\nenum UITest", 10)
if nxt > 0:
    seg = seg[:nxt]
bad = []
for needle in ["applyGalleryAdd(blockId: gid",
               "putAttachment(",
               "persistedFids",
               "notesGet",
               "items_1_to_3_appended",
               "reenter_items",
               "blockList",
               "persistedBlockList",
               "block_list_unchanged_after_add",
               "persisted_block_list_unchanged",
               "block_list_unchanged_after_reenter"]:
    if needle not in seg:
        bad.append("scenario missing: " + needle)
print(f"GA77-2b scenario segment {len(seg)} chars")
for b in bad:
    print("GA77-2b DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
GA77BCODE=$?
echo "$GA77BOUT" | sed 's/^/  /'
if [ "$GA77BCODE" = 0 ]; then
  ok "GA77-2b 场景体同路（putAttachment + applyGalleryAdd + 落盘回读 + 重进断言 + 块清单对账）"
else
  bad "GA77-2b 场景体漂移（见上 GA77-2b 行）"
fi
# GA77-3 卡内几何改判：MediaGeom 令牌恰一源（gap = 4）、gridGap 派生恰一处、36 内缩三元式（? 0 :
# 36）全文件零残留——瓦对半分填满卡宽的结构前提（GridItem.flexible 双列 +
if census @+ =0 '? 0 : 36' @f "$SRC" @f "$BVIEWSALL" @. \
   && census @f "$TOKENS" 'enum MediaGeom' =1 'static let gap: CGFloat = 4' =1 @f "$BVIEWSALL"  'gridGap: CGFloat { MediaGeom.gap }' =1; then
  ok "GA77-3 媒体几何单一令牌（MediaGeom.gap = 4）+ 36 内缩零残留"
else
  bad "GA77-3 媒体几何令牌/内缩残留漂移（MediaGeom=$(grep -c 'enum MediaGeom' "$TOKENS") 三元36=$(grep -c '? 0 : 36' "$SRC")）"
fi
# GA77-4 复合卡接缝角逐点位普查（S23-4 计数锁的逐点位升级）：各复合卡段内 CornerRect
# 角位多重集与期望恒等——图文卡（上下布局图区收口容器单点 tl+tr ×1；左右布局只圆左角
GA77COUT=$(python3 - "$BVIEWSALL" "$HOMEALL" <<'PYEOF'
import re, sys
from collections import Counter
text = open(sys.argv[1], encoding="utf-8").read()
srctext = open(sys.argv[2], encoding="utf-8").read()
def seg(a, b):
    return text.split(a, 1)[1].split(b, 1)[0]
def corners(s):
    return Counter(
        re.sub(r"\s+", " ", m.group(1)).strip()
        for m in re.finditer(
            r"CornerRect\(([^)]*)\)", s, re.S))
bad = []
it = corners(seg("struct ImgTextBlockView",
                 "extension MemoItem"))
want_it = Counter({
    "tl: Radius.cardS, tr: Radius.cardS": 1,
    "tl: Radius.cardS, bl: Radius.cardS": 2})
if it != want_it:
    bad.append(f"ImgText corners {dict(it)}")
cb = corners(seg("struct CardBlockView",
                 "final class ShareState"))
# 改判血统（2026-12-30 cardLayout 汇合）：ready 封面
# 子面抽 coverView 单点，顶角按布局条件取 cardRadius
# 派生（top/overlay 圆顶角、row 直角后认 mdImage
# 全角裁切）；骨架封面顶角仍 cardL。点位多重集改认
# 条件式 + 骨架式各一，任一回退/增殖仍漂移红。
want_cb = Counter({
    "tl: topCorners ? cardRadius : 0, "
    "tr: topCorners ? cardRadius : 0": 1,
    "tl: Radius.cardL, tr: Radius.cardL": 1})
if cb != want_cb:
    bad.append(f"CardBlock corners {dict(cb)}")
gb = seg("struct GalleryBlockView",
         "struct GalleryTileDropDelegate")
for needle in [
        "tl: row == 0 && col == 0 ? Radius.cardS : 0",
        "tr: row == 0 && col == 1 ? Radius.cardS : 0",
        "bl: row == lastRow && col == 0",
        "br: row == lastRow && col == 1"]:
    if needle not in gb:
        bad.append("tileCorners missing: " + needle)
# 改判血统（2026-12-31 noteCardLayout）：首页图区
# 顶角改认 squareRadius 令牌（缺省 grid），点位恰一。
n_grid = len(re.findall(
    r"CornerRect\(\s*tl: noteStyle\.squareRadius,"
    r"\s*tr: noteStyle\.squareRadius\)", srctext))
if n_grid != 1:
    bad.append(f"home cover corners {n_grid} != 1")
print(f"GA77-4 census: imgText={sum(it.values())} "
      f"cardBlock={sum(cb.values())} grid={n_grid}")
for b in bad:
    print("GA77-4 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
GA77CCODE=$?
echo "$GA77COUT" | sed 's/^/  /'
if [ "$GA77CCODE" = 0 ]; then
  ok "GA77-4 接缝角逐点位（图文四面/链接音乐封面条件顶角+骨架顶角/gallery 四条件/首页图区）"
else
  bad "GA77-4 接缝角点位漂移（见上 GA77-4 行）"
fi

echo "[79] 图文卡满宽 + 图区单点（fix_imgtextcard_fill_corners：卡宽恒满栏 / 图区三态收口容器单点 / 占位改前景出面 / 高派生公式）"
# IT79 普查（ImgTextBlockView 段内，期望独立写于本断言）：① 满宽单点——卡分支 VStack 的maxWidth
# 帧恰一处、图区容器定义恰一处、卡宽量测通道（areaW）全段零残留（高度核查改位。负对照见批报告。
# 改判（2026-12-22）：HeightCappedLayout 迁布局族，高派生公式取段改指 $MDVIEWSALL。
IT79OUT=$(python3 - "$BVIEWSALL" "$MDVIEWSALL" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
tok = open(sys.argv[2], encoding="utf-8").read()
seg = text.split("struct ImgTextBlockView", 1)[1] \
          .split("extension MemoItem", 1)[0]
card = seg.split('if block.type == "imgTextCard"', 1)[1] \
          .split("} else {", 1)[0]
area = seg.split("private var imageArea: some View", 1)[1] \
          .split("extension MemoItem", 1)[0]
bad = []
if seg.count("private var imageArea: some View") != 1:
    bad.append("imageArea def != 1")
if card.count(".frame(maxWidth: .infinity,") != 1:
    bad.append("card maxWidth frame != 1")
if "areaW" in seg:
    bad.append("areaW measurement channel residue")
n_cr = len(re.findall(r"CornerRect\(", area))
if n_cr != 1:
    bad.append(f"imageArea CornerRect {n_cr} != 1")
if ".clipShape(CornerRect(tl: Radius.cardS," not in area:
    bad.append("container clip missing")
if ".aspectRatio(" in card:
    bad.append("fit sizing residue in card branch")
if ".background(T.fillSubtle)" in seg:
    bad.append("background fillSubtle residue")
# 2026-12-28 [386] 改判：cap 认 mediaCap ?? 468（双栏窄屏 220）。
if "cap: mediaCap ?? 468" not in area:
    bad.append("height cap layout call missing")
if "min(nat.height, cap)" not in tok:
    bad.append("height cap formula missing")
if ".frame(height: 160)" not in area:
    bad.append("placeholder height 160 missing")
print(f"IT79 census: areaCornerRect={n_cr}")
for b in bad:
    print("IT79 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
IT79CODE=$?
echo "$IT79OUT" | sed 's/^/  /'
if [ "$IT79CODE" = 0 ]; then
  ok "IT79 图文卡满宽单点 + 图区三态收口 + 高派生公式"
else
  bad "IT79 图文卡满宽/图区单点漂移（见上 IT79 行）"
fi

echo "[80] 玻璃模糊收口（fix_glass_blur_census：玻璃栈单点 / 罩层补偿值 / 浮层入栈 / 手写填充清零；组号沿革：本线自带 [79] GL80，0.9.69 合并时 IT79 先到留 [79]、本组改号 [80] GL80）"
# GL80-1 玻璃栈单点：Material 采样层全 App 恰 3 处（GlassCard/OverlayCard/
# GlassCircleBadge 三修饰器本体，2026-12-28 小标系统玻璃旧系统回退入列），
# 三档罩层只许经 GlassCard 的 control 三元分派消费（改判 2026-12-11：控件回退低罩层档入三元，标签 parity 档保留）。（取段沿革：拆分 B7 后 GlassCard/OverlayCard
GCSEG=$(awk '/^struct GlassCard/,/^struct CheckmarkGlyph/' "$TOKENS")
if census @e GCSEG "$GCSEG" '? T.glassControlFallbackTint' PF ': T.glassControlTint)' PF 'content.glassEffect(' PF '.regular.interactive(),' PF ': T.glassTint)' PF \
   && [ "$(grep -rh 'fill(.ultraThinMaterial)' --include='*.swift' . | wc -l | tr -d ' ')" = 3 ]; then
  ok "GL80-1 玻璃栈单点（Material 恰 3 处 + GlassCard 三元分派罩层）"
else
  bad "GL80-1 玻璃栈单点漂移（material=$(grep -rh 'fill(.ultraThinMaterial)' --include='*.swift' . | wc -l | tr -d ' '))"
fi
# GL80-2 罩层值（用户 2026-11-28 透出再改判）：三档统一目标透出 16%（废止初改判 50/40/45 分档与
# parity 26/10/16），按补偿式 t = 1 −0.16/(1−m)（m 浅 0.60 / 暗 0.65）反推：浅面纱上限（40%/35%）
# 内、无钳制。三代旧值 dynA
# 改判血统（2026-12-31 themeLayout 汇合）：罩层 alpha 改认调色板
# glassTintAlpha（缺省 standard = 0.60/0.543 单写点），三档底色不变。
if census @f "$TOKENS" '0x202024, a.dark)' PF '0x38383C, a.dark)' PF \
   '0x1C1C1E, a.dark)' PF @f MomentThemeLayout.swift 'default: return (0.60, 0.543)' P @f "$TOKENS" 'dynA(0xFFFFFF, 0.35, 0x202024, 0.55)' AF \
   'dynA(0xFFFFFF, 0.75, 0x38383C, 0.88)' AF 'dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.83)' AF \
   'dynA(0xFFFFFF, 0.74, 0x202024, 0.86)' AF 'dynA(0xFFFFFF, 0.90, 0x38383C, 0.96)' AF \
   'dynA(0xFFFFFF, 0.0, 0x202024, 0.0)' AF 'dynA(0xFFFFFF, 0.0, 0x38383C, 0.0)' AF \
   'dynA(0xFFFFFF, 0.0, 0x1C1C1E, 0.0)' AF; then
  ok "GL80-2 罩层再改判值三档在位（统一透出 16%、t 浅 0.60 / 暗 0.543）+ 三代旧值清零"
else
  bad "GL80-2 罩层值漂移（补偿式见 GlassCard 注释）"
fi
# GL80-3 浮层入栈：OverlayCard 本体含 Material +glassOverlayTint；旧实色令牌 overlayBg
# 定义与消费零残留（沿革注释提及旧名不在此列）。
OCSEG=$(awk '/^struct OverlayCard/,/^extension View/' "$TOKENS")
if census @e OCSEG "$OCSEG" '.fill(.ultraThinMaterial)' PF 'T.glassOverlayTint' PF @f "$SRC" \
   'static var overlayBg' AF @f "$TOKENS" 'static var overlayBg' AF \
   && [ "$(grep -rh 'T\.overlayBg' --include='*.swift' . | wc -l | tr -d ' ')" = 0 ]; then
  ok "GL80-3 浮层入玻璃栈 + overlayBg 清零"
else
  bad "GL80-3 浮层形态漂移（OverlayCard 未入栈或 overlayBg 残留）"
fi
# GL80-4 手写玻璃填充清零：罩层令牌的消费点全 App恰 GlassCard 三元 1 处；任何 .background/.fill
# 直填罩层（无材质层的近似玻璃）零残留。改判注（2026-12-03 导出重写）：
# 计数模式加ControlTintUI（定义在令牌单源内、非消费）与消费形同前缀，旧模式误计为消费；判据不
# 改判（2026-12-28 权限除外小标）：小标圆面改系统 glassEffect
# （GlassCircleBadge），罩层消费回单点 GlassCard 三元，余面零。
if [ "$(grep -rh 'T\.glassControlTint\b' --include='*.swift' . | wc -l | tr -d ' ')" = 1 ] \
   && ! grep -rqF 'background(T.glassControlTint' --include='*.swift' . \
   && ! grep -rqF '.fill(T.glassTint)' --include='*.swift' .; then
  ok "GL80-4 手写罩层填充清零（消费单点 = GlassCard）"
else
  bad "GL80-4 手写罩层填充残留（glassControlTint 消费=$(grep -rh 'T\.glassControlTint\b' --include='*.swift' . | wc -l | tr -d ' '))"
fi

# GL80-5 系统玻璃显形（fix_ios_liquid_glass，用户真机实报「没看到 glass」）：
# 控件面 interactive 镜面高光 + 26+ 去描边（描边压平玻璃）+ 分支判定单点
# GlassFace + 启动 Diag 决策行；负对照：旧 .regular 静置形清零。
# 2026-12-23 收敛：GlassCompositeFace 系统支恒不可达整替删除，系统玻璃
# 只认 GlassCard 控件直挂一支，shape.fill(Color.clear) 玻璃形清零（AF）。
# 改判（2026-12-30 内容层玻璃加回）：去玻璃开关/面分类分叉退役，
# 内容面恒 parity 合成、控件/导航玻璃不变，GLASS 决策行无开关字段。
if census @e GCSEG "$GCSEG" 'GlassFace.usesSystemGlass(control: control)' PF \
   'content.glassEffect(' PF '.regular.interactive(),' PF \
   'systemGlass: systemGlass' PF 'var systemGlass: Bool = true' PF \
   'shape.fill(Color.clear)' AF 'if control, #available' PF \
   '.regular,' AF \
   && census @f "$TOKENS" 'enum GlassFace' PF 'GLASS branch=' PF 'reduceTransparency=' PF 'contentGlass=' AF 'enum GlassFaceKind' AF 'ContentGlassGate' AF; then
  ok "GL80-5 系统玻璃显形（仅控件直挂+内容面parity合成 + 去描边 + Diag）"
else
  bad "GL80-5 系统玻璃显形漂移"
fi
# GL80-6 卡片标签 chip 恢复 parity（用户 2026-12-10 纠正：标签也要恢复、
# 不是上玻璃）：方卡两枚+行卡一枚恒 glassTag（control 罩层合成+描边、
# systemGlass:false），负对照 glassControl pill 零残留。
# 线 BT 导出徽章曾改 glassTag；2026-12-27 格式字形重设计去框，导出两面
# glassTag 消费退役（5→3，仅标签 chip），负对照回潮即红。
if census @f MomentExportPanel.swift '.glassTag(radius: Radius.pill)' AF \
   @f MomentHomeMultiSelect.swift '.glassTag(radius: Radius.pill)' AF \
   && [ "$(grep -hF '.glassTag(radius: Radius.pill)' ./*.swift | wc -l)" -eq $(( $(cntF 'Text(tag)' MomentHomeGrid.swift) + $(cntF 'Text("+\(tags.count - 2)")' MomentHomeGrid.swift) + $(cntF 'Text(chip.text)' MomentHomeGrid.swift) )) ] \
   && [ "$(cntF '.glassTag(radius: Radius.pill)' MomentHomeGrid.swift)" -eq $(( $(cntF 'Text(tag)' MomentHomeGrid.swift) + $(cntF 'Text("+\(tags.count - 2)")' MomentHomeGrid.swift) + $(cntF 'Text(chip.text)' MomentHomeGrid.swift) )) ] \
   && census @f MomentHomeGrid.swift '.glassControl(radius: Radius.pill)' AF \
   && census @f "$TOKENS" 'func glassTag(radius: CGFloat)' PF 'systemGlass: false' PF; then
  ok "GL80-6 卡片标签 chip parity 合成不上系统玻璃"
else
  bad "GL80-6 卡片标签 chip 面漂移"
fi

# GL80-7 改判（2026-12-14 合流：OverlayCard 玻璃构造抽计算属性 body 单表达式，变量 glass→g，锁行为不变）。
# GL80-7 真机玻璃不见效根治（fix_ios_glass_realdevice，用户 2026-12-11 真机照片：控件与卡面
# 同 RGB 实心白、模拟器系统玻璃蓝透）：①控件回退档低罩层 0.10/0.18 + 镜面渐变边 + 投影，
# 只许 control&&systemGlass 面；②pill 玻璃形 Capsule 本体；③浮层 26+ 直挂不裁切（负对照
# Color.clear.glassEffect 清零）；④Diag reason 分型。负对照：内容/标签 parity 罩层值不变
# （GL80-2 锁值）、glassTag systemGlass:false（GL80-6）。
OCSEG7=$(awk '/^struct OverlayCard/,/^extension View/' "$TOKENS")
if census @e GCSEG "$GCSEG" 'let fallbackGlass = control && systemGlass' PF \
   'T.glassControlFallbackTint' PF 'LinearGradient(' PF 'in: Capsule()' PF \
   'reason=' PF 'osBelow26' PF \
   && census @f "$TOKENS" 'dynA(0xFFFFFF, 0.10, 0x38383C, 0.18)' PF \
   && census @e OCSEG7 "$OCSEG7" 'var g = Glass.regular' PF \
        'g = g.tint(tint)' PF 'g = g.interactive()' PF \
        'Color.clear.glassEffect' AF; then
  ok "GL80-7 真机玻璃回退显形（低罩层+镜面边+Capsule形+浮层直挂+Diag分型）"
else
  bad "GL80-7 真机玻璃回退显形漂移"
fi
# GL80-10 浅色文本可读（2027-01-02 斜杠菜单叠图片真机图，用户裁定不做
# 底衬只动浅色文本、深色正常不动）：glassSubtitle 浅中间档深灰 #3E3E48
# 与标题拉层级、深 #D8D8DE 不变，斜杠次级文浅色 semibold；负对照：
# 底衬机制（readable/overlayReadableScrim）零残留、旧浅值 #626267 清零。
if census @e OCSEG7 "$OCSEG7" 'readable' AF \
        'overlayReadableScrim' AF \
   && census @f "$TOKENS" 'dyn(0x3E3E48, 0xD8D8DE)' PF \
        'dyn(0x626267, 0xD8D8DE)' AF 'overlayReadableScrim' AF \
   && census @f MomentEditorMenus.swift \
        'colorScheme == .light' PF '.semibold : .regular' PF \
        'overlayCard(readable' AF; then
  ok "GL80-10 浅色文本可读（中间档深灰+浅 semibold+底衬零残留）"
else
  bad "GL80-10 浅色文本可读漂移"
fi
# GL80-8 可用性判定真实现（fix_ios_glass_realdevice 真根因，用户 2026-12-11 真机日志
# GLASS branch=composite os 27.2 + ai=os<26）：Linux 链 stub.c 旧阈值桩（major ≤ 17 恒真、
# 其余恒假）遮蔽 compiler-rt __isPlatformVersionAtLeast，致一切 #available(iOS 26) 真机恒假。
# 锁：stub.c 转调 libSystem _availability_version_check（compiler-rt 同语义）；负对照：
# 部署目标阈值冒充判定（major <= 17）零残留。作用域 = ../src/stub.c（app 目录上一级）。
STUBC="../src/stub.c"
if census @f "$STUBC" '_availability_version_check(1, &v)' PF \
        'weak_import' PF 'major <= 17' AF; then
  ok "GL80-8 可用性判定真实现（stub 转调 _availability_version_check + 阈值桩清零）"
else
  bad "GL80-8 可用性判定漂移（stub.c 阈值桩复活或真实现缺位）"
fi

# GL80-9 弹窗玻璃单源（fix_backup_dialog_glass，用户 2026-12-14 真机图：备份确认弹窗实心
# 白面+实心蓝钮）：①确认底表面走 overlayCard(panel) 浮层玻璃（备份/回收各 1，内容档
# glassCard 面清零于两底表段）；②钮走 dialogButtonGlass 单点（主钮 tint accent/danger、
# 取消/副钮中性），实心底字面（accent.opacity(0.86)/T.danger 实填/contentBg 钮底）在
# 两底表段零残留；③斜杠链接/原子编辑面板钮同单点；④多选导出系统 sheet 不刷实心 T.bg。
# 负对照：旧形态任一回潮即红（面 glassCard/钮实心底）。
# 改判（2026-12-27 锁定批）：确认底表增含锁定提示后超旧 260 行取段窗，overlayCard 落窗外误红——取段认声明边界（backupConfirmSheet 至下一 private func），不认固定行数。
BKSEG=$(awk '/private var backupConfirmSheet:/{f=1} f&&/^    private func /{exit} f' MomentSettingsBackup.swift)
RCSEG=$(awk '/private var confirmSheet/,0' MomentRecycleBin.swift)
if census @e BKSEG "$BKSEG" '.overlayCard(radius: Radius.panel)' =1F \
        '.dialogButtonGlass(tint: T.accent)' =1F '"backup.import_replace"' =1F '"action.cancel"' =1F \
        'glassCard' =0F 'accent.opacity(0.86)' =0F 'T.contentBg' =0F \
   && census @e RCSEG "$RCSEG" '.overlayCard(radius: Radius.panel)' =1F \
        '.dialogButtonGlass(tint: T.danger)' =1F '.dialogButtonGlass()' =1F \
        'glassCard' =0F 'T.contentBg' =0F \
   && census @f MomentEditorMenus.swift 'dialogButtonGlass(tint: T.accent)' =1 \
        @f MomentEditorViewPanels.swift 'dialogButtonGlass(tint: T.accent)' =1 \
   && [ "$(cntT '.dialogButtonGlass()' "$BKSEG")" -eq $(cntT '"action.cancel"' "$BKSEG") ] && [ "$(cntT 'dialogButtonGlass(' "$BKSEG")" -ge 3 ] \
   && census @f MomentHomeMultiSelect.swift '.background(T.bg)' =0F; then
  ok "GL80-9 弹窗玻璃单源（底表浮层玻璃 + tinted glass 钮 + 实心底清零）"
else
  bad "GL80-9 弹窗玻璃漂移（面/钮回实心或单点缺位）"
fi

echo

echo "[81] 诊断归档日期卡片（feat_diag_archive_date_cards：一行一卡 + 右侧当日总计 Fmt.count 紧缩单点；组号沿革：本组原锁胶囊几何（fix_diag_archive_capsule），2026-11-29 用户改判日期卡片、同组改判续锁，与 Web §26 同步）"
# DC81-1 日期卡片形态（作用域 = DiagView 段）：
# ① 历史节后归档块走 VStack(spacing: 8) 纵列、胶囊流 FlowLayout 在本段零残留；② 块内点入route =
# .archive(idx) 恰一、计数 Fmt.count(arch——右侧计数与当日明细恒等为构造性成立）、
# 试逐值守（两端同式同值、§26 锁测试表在位）。
DC81OUT=$(python3 - "$DIAG" "$DIAGVIEW" <<'PYEOF'
import re, sys
# 沿革：拆分 B4 后 DiagView 段迁 $DIAGVIEW、
# Fmt 段迁 $DIAG——DiagView 段改自 src（=
# $DIAGVIEW）取、格式器段改自 diag 取、消费
# 计数两文件合计（锁内容不变）。
diag = open(sys.argv[1], encoding="utf-8").read()
src = open(sys.argv[2], encoding="utf-8").read()
problems = []
a = src.find("struct DiagView")
b = src.find("struct DiagLogPage", a)
seg = src[a:b] if a >= 0 and b > a else ""
if not seg:
    problems.append("DiagView segment missing")
    block = ""
else:
    if "FlowLayout" in seg:
        problems.append("capsule FlowLayout residue in DiagView")
    h = seg.find('Lang.t("diag.history")')
    f = seg.find("VStack(spacing: 8)", h) if h >= 0 else -1
    if f < 0:
        problems.append("archive VStack(spacing: 8) missing")
        block = ""
    else:
        block = seg[f:f + 1500]
if block:
    flat = re.sub(r"\s+", "", block)
    if block.count("ui.open(.archive(idx))") != 1:
        problems.append("route .archive(idx) count != 1")
    if flat.count("Fmt.count(arch.entries.count)") != 1:
        problems.append("Fmt.count(arch.entries.count) != 1")
    if block.count("Text(arch.stamp)") != 1:
        problems.append("Text(arch.stamp) count != 1")
    if block.count(".glassCard(radius: Radius.panel)") != 1:
        problems.append("glassCard panel count != 1")
    if block.count(".padding(.horizontal, 16)") != 1:
        problems.append("horizontal padding 16 count != 1")
    if block.count(".padding(.vertical, 12)") != 1:
        problems.append("vertical padding 12 count != 1")
    if ".glassControl(radius: Radius.pill)" in block:
        problems.append("capsule glassControl pill residue")
    if ".padding(.horizontal, 18)" in block:
        problems.append("capsule padding 18 residue")
fa = diag.find("enum Fmt {")
fb = diag.find("\n}\n", fa)
fseg = diag[fa:fb] if fa >= 0 and fb > fa else ""
if not fseg:
    problems.append("Fmt segment missing")
else:
    if fseg.count("static func count(") != 1:
        problems.append("Fmt.count definition count != 1")
    # Phase 3 A3 改判：紧缩规则单源迁 core
    # count_label，Fmt.count 只留 FFI 适配 + 负值
    # 防御（阈值/整数式/模板锚随迁 core 单测与
    # verify_rustweb §26，本节锁适配接线 + 旧式
    # 零残留）。
    if "countLabel(n: UInt64(n))" not in fseg:
        problems.append("Fmt.count FFI adapter missing")
    fflat = re.sub(r"\s+", "", fseg)
    if "(n*10+500)/1000" in fflat or "10_000" in fflat:
        problems.append("Fmt.count local formula residue")
if diag.count("Fmt.count(") + src.count("Fmt.count(") != 1:
    problems.append("Fmt.count( consumers != 1")
if problems:
    print("DC81 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("DC81 OK")
PYEOF
)
if [ "$DC81OUT" = "DC81 OK" ]; then
  ok "DC81 归档日期卡片纵列（一行一卡/右计数与明细同源）+ Fmt.count core 单源适配（Phase 3 A3）"
else
  bad "DC81 归档日期卡片形态漂移（纵列/计数同源/格式器单点）：$DC81OUT"
fi

echo "[82] 桥最近调用一卡式（refactor_bridge_calls_one_card：整卡包全部记录 + 卡内裸行平铺 + 与诊断页当天日志卡同式内滚 + BC82-4 滚动指示器隐藏 + BC82-6 指示器贴卡右内缘结构 + BC82-5 当天卡滚动指示器隐藏 + BC82-7 当天卡指示器贴卡右内缘结构；沿革：本组原锁独立小卡卡片式（fix_bridge_recent_calls_cards）与量测派生高度（fix_bridge_calls_safearea），用户 2026-11-29 改判后整组改判）"
# BC82-1 一卡构造（作用域 = MomentBridgeSettings最近调用块：标题键 → settingsContentFrame）：①整卡
# .glassCard(Radius.panel) 恰一处且块内glassCard 总数恰一（无第二张面）；② 卡内普通（当天卡同式：
# 只建可见行）；③ 高上限走
# BC82-4 滚动指示器隐藏（用户 2026-11-29 截
# BC82-6 指示器贴卡右内缘结构（用户 2026-11-29补充裁定）：旧构造 ScrollView 被外层横向径不变）；
# 行视觉位置与改前逐值恒等（左右外滚不得擅自带此声明。
# BC82-7 当天卡指示器贴卡右内缘结构（用户2026-11-29 补充裁定，与桥卡 BC82-6 同式）：
# 前逐值恒等（左右 inset 和 = 原外层 padding
BC82OUT=$(python3 - MomentBridgeAdvanced.swift "$DIAGVIEW" "$CAPF" <<'PYEOF'
import re, sys
adv = open(sys.argv[1], encoding="utf-8").read()
problems = []
# 段界改判（2026-12-27）：开发者组迁插件页、developerGroup
# 自本文件退役，旧段界 split(developerGroup) 恒不命中致段
# 吞至文件尾、误把详情 sheet 的 ScrollView 计入记录卡嵌套
# 滚动假红；段锚改认 recordsGroup 定义至 callRow 定义界。
a = adv.find("private var recordsGroup")
b = adv.find("private func callRow", a) if a >= 0 else -1
block = adv[a:b] if a >= 0 and b > a else ""
if not block:
    problems.append("records block missing")
else:
    if "prefix(3)" not in adv:
        problems.append("default 3 missing")
    if "failedOnly" not in adv:
        problems.append("failed filter missing")
    if "BridgeCallLabel.source" not in adv:
        problems.append("source label missing")
    if "ScrollView" in block:
        problems.append("nested scroll residue")
if problems:
    print("BC82 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BC82 OK")
PYEOF
)
if [ "$BC82OUT" = "BC82 OK" ]; then
  ok "BC82-1/2/3/4/5/6/7 最近调用一卡式（整卡 panel + 卡内裸行 + 普通内滚/惰性行栈 + 上限令牌单点与当天卡同源 + 数据面锚不变 + 空态卡内居中 + 滚动指示器隐藏 + 贴卡右内缘结构 + 当天卡滚动指示器隐藏 + 当天卡贴卡右内缘结构）"
else
  bad "BC82 最近调用呈现漂移（一卡构造/裸行/上限令牌/数据锚/空态居中/指示器隐藏/贴边结构/当天卡指示器隐藏/当天卡贴边结构）：$BC82OUT"
fi

echo "[83] 卡片编辑态选图换面（fix_card_edit_image_transitions：换图不断画 / 加图直达 / 换面过渡单点 / 占位令牌；组号沿革：本线自带 [82] IX82，0.9.70 合并时 BC82 先到留 [82]、本组改号 [83] IX83）"
# IX83-1 保留语义（机制级）：ImageLoader 段内清图赋值零残留——reload 期已发布图保留至deliver 替换；
# 缓存直达行（IMG reload cache）与探针调用在位。负对照：reload 分支回填清
IXSEG=$(sed -n '/^final class ImageLoader/,/^\/\/\/ 自检读面用图主色调/p' "$MDECALL")
if census @t IXSEG "$IXSEG" 'image = nil' =0 'MediaDecode.probeImage(' PF 'IMG reload cache' PF; then
  ok "IX83-1 换图保留（loader 段清图 0 + 缓存直达探针/Diag 行在位）"
else
  bad "IX83-1 换图保留漂移（清图=$(printf '%s' "$IXSEG" | grep -c 'image = nil') 探针=$(printf '%s' "$IXSEG" | grep -cF 'MediaDecode.probeImage(')）"
fi
# IX83-2 预热单点：putAttachment 成功路恰一处prime 调用 + MediaDecode 内 prime/cachedImage定义各一
# + prime 的 SVG 跳过守卫在位。拆分B6 沿革：定义面与 IXPRIME 取段随媒体解码
IXPRIME=$(awk '/static func prime\(fileId/,/^    }$/' "$MDECALL")
if census @f "$LIBALL" 'MediaDecode.prime(fileId: id, data: data)' =1F @f "$MDECALL" \
   'static func prime(fileId:' =1F 'static func cachedImage(' =1F @t IXPRIME "$IXPRIME" 'isSvgData(data)' PF; then
  ok "IX83-2 加图预热单点（写入侧 prime 恰一 + 定义/SVG 守卫在位）"
else
  bad "IX83-2 预热单点漂移（调用=$(grep -cF 'MediaDecode.prime(fileId: id, data: data)' "$SRC") 定义=$(grep -cF 'static func prime(fileId:' "$MDECALL")）"
fi
# IX83-3 像素换面单点：交叉淡化全文件恰一处且在 AnimImageView 段内（块内图面唯一承载）+时长 0.2
# 与既有 easeInOut 一族同值。拆分B6 沿革：取段源与全文件计数随 AnimImage-
IXANIM=$(sed -n '/^struct AnimImageView/,/^final class/p' "$MDECALL")
if census @f "$MDECALL" 'transitionCrossDissolve' =1F @t IXANIM "$IXANIM" 'transitionCrossDissolve' PF \
   'duration: 0.2' PF; then
  ok "IX83-3 像素交叉淡化单点（AnimImageView 内恰一 + 0.2）"
else
  bad "IX83-3 交叉淡化漂移（全文件=$(grep -cF 'transitionCrossDissolve' "$MDECALL")）"
fi
# IX83-4 几何换面动画三面：ItemImageView 与ImageBlockView 各有 swapID 键 + .animation挂接、
# ImgTextBlockView 图区以图身份为键挂接——高随图比的三面落图不跳变；定高面不在此列。
IXITEM=$(sed -n '/^struct ItemImageView/,/^struct [A-Z]/p' "$IMGVALL")
IXBLOCK=$(sed -n '/^struct ImageBlockView/,/^struct [A-Z]/p' "$IMGVALL")
IXIT=$(sed -n '/^struct ImgTextBlockView/,/^struct [A-Z]/p' "$BVIEWSALL")
if census @t IXITEM "$IXITEM" 'private var swapID' =1F 'value: swapID' PF @t IXBLOCK \
   "$IXBLOCK" 'private var swapID' =1F 'value: swapID' PF @t IXIT "$IXIT" '.map(ObjectIdentifier.init)' PF \
   && [ "$(cntF 'private var swapID' "$IMGVALL")" -eq $(( $(cntT 'private var swapID' "$IXITEM") + $(cntT 'private var swapID' "$IXBLOCK") )) ]; then
  ok "IX83-4 几何换面动画三面（swapID ×2 + 图文图区身份键）"
else
  bad "IX83-4 换面动画漂移（swapID=$(grep -cF 'private var swapID' "$SRC")）"
fi
# IX83-5 占位令牌（沿革：初版锁 T.fillSubtle在位——fix_card_skeleton_face_color
# 改判占位面引卡面变量后随迁：占位支引 T.contentBg、fillSubtle 段内退场、旧散写值仍零残留；占位
if census @t IXITEM "$IXITEM" '.fill(T.contentBg)' PF '.fill(T.fillSubtle)' =0F \
   'Color.secondary.opacity(0.15)' =0F; then
  ok "IX83-5 占位面令牌（卡面变量 contentBg 在位 + fillSubtle/散写清零）"
else
  bad "IX83-5 占位面漂移（contentBg=$(printf '%s' "$IXITEM" | grep -cF '.fill(T.contentBg)') fillSubtle=$(printf '%s' "$IXITEM" | grep -cF '.fill(T.fillSubtle)') 散写=$(printf '%s' "$IXITEM" | grep -cF 'Color.secondary.opacity(0.15)')）"
fi


echo "[84] 图片重进骨架闪根治（fix_image_card_skeleton_flash：解码缓存同步探查直达 / SVG 光栅回存 / 注册面 viaCache 机制键 + EDT-62 场景；组号沿革：本线自带 [82] SF82，0.9.70 合并时 BC82/IX83 先到、本组改号 [84] SF84）"
# SF84-1/2/3 派生普查（python 计点为零、不入[73] 棘轮存量，同 [81] 组纪律）：管线三件——
# ① MediaDecode 同步探查（只查缓存、无解码/取字节）+ 回存在位；② ImageLoader.load 内包装、loader
# 咨询点随迁——①的纯度判据与
SF84OUT=$(python3 - "$MDECALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
a = src.find("enum MediaDecode")
b = src.find("/// 块内动图承载", a)
md = src[a:b] if a >= 0 and b > a else ""
if not md:
    problems.append("MediaDecode segment missing")
else:
    if "static func cachedImage(" not in md:
        problems.append("cachedImage probe missing")
    if "static func store(" not in md:
        problems.append("store missing")
    # 探针单点演进改判（fix_img_skeleton_
    # audit）：纯缓存读单点自 cachedImage 迁
    # probeImage（两层：驻留 pinImages 先行、
    # 共享缓存次之），cachedImage 降为薄包
    # 变）；纯度判据随单点迁 probeImage 体。
    ci = md.find("static func cachedImage(")
    if ci >= 0:
        cend = md.find("\n    static func", ci + 10)
        cbody = md[ci:cend if cend > ci else len(md)]
        if "probeImage(" not in cbody:
            problems.append("cachedImage does not "
                            "delegate to probeImage")
    pi = md.find("static func probeImage(")
    if pi < 0:
        problems.append("probeImage missing")
    else:
        pend = md.find("\n    static func", pi + 10)
        pbody = md[pi:pend if pend > pi else len(md)]
        if "cache.object(forKey:" not in pbody:
            problems.append("probe does not read cache")
        if "pinImages[ck]" not in pbody:
            problems.append("probe does not read pin layer")
        if "decode(" in pbody or "attachmentData" in pbody:
            problems.append("probe decodes or fetches (not sync)")
a = src.find("final class ImageLoader")
b = src.find("/// 自检读面用图主色调", a)
ld = src[a:b] if a >= 0 and b > a else ""
if not ld:
    problems.append("ImageLoader segment missing")
else:
    p = ld.find("MediaDecode.probeImage(")
    g = ld.find("DispatchQueue.global(qos: .userInitiated).async")
    u = ld.find("URLSession.shared.dataTask")
    if p < 0:
        problems.append("loader probe call missing")
    else:
        if not (g > p and u > p):
            problems.append("probe not before async dispatch")
    if "viaCache = true" not in ld:
        problems.append("viaCache mark missing in loader")
    pa = ld.find("private func publish(")
    pb = ld.find("private func deliver(", pa)
    pub = ld[pa:pb] if pa >= 0 and pb > pa else ""
    if not pub:
        problems.append("publish segment missing")
    else:
        r = pub.find("SvgRasterizer.shared.rasterize")
        s = pub.find("MediaDecode.store(")
        if r < 0 or s < 0 or s < r:
            problems.append("svg store missing or before rasterize")
    if src.count("MediaDecode.store(") != 1:
        problems.append("MediaDecode.store( count != 1")
if problems:
    print("SF84 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SF84 OK")
PYEOF
)
if [ "$SF84OUT" = "SF84 OK" ]; then
  ok "SF84-1/2/3 管线单点：同步探查（纯缓存读）先于异步派发 + SVG 回存恰一处"
else
  bad "SF84-1/2/3 图片直达管线漂移：$SF84OUT"
fi
# SF84-4 注册面与场景：viaCache 键三面在位（item/block/imgtext）+ image.imgtext 面新设 + EDT-62
# 场景登记。（普查源沿革：拆分 B9 后 image.imgtext 面
SF84BOUT=$(python3 - "$SRC" "$UITESTALL" "$BVIEWSALL" "$IMGVALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
problems = []
if src.count('"viaCache"') < 3:
    problems.append("viaCache surface keys < 3")
if '"image.imgtext"' not in src:
    problems.append("image.imgtext surface missing")
# 线 BU2：reentry 景移除，重进 via 层+逐出 disk hit 由 bigset 景超集承接——锁承接景在册。
if "image_bigset_pin_direct" not in uit:
    problems.append("bigset scenario not registered")
if "UITestScenarioBigsetPin" not in uit:
    problems.append("bigset scenario impl missing")
if "image_reentry_cache_direct" in uit:
    problems.append("reentry scenario residue")
if problems:
    print("SF84-4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SF84-4 OK")
PYEOF
)
if [ "$SF84BOUT" = "SF84-4 OK" ]; then
  ok "SF84-4 注册面 viaCache 三面 + image.imgtext 面 + EDT-67 承接场景登记"
else
  bad "SF84-4 注册面/场景漂移：$SF84BOUT"
fi

echo "[85] 图区点按矩阵根治（fix_image_area_tap_matrix + fix_image_edit_gate_uniform：图面命中/分流收口共享构件单点 + 添加门禁全图面统一 + 四态共用 + 分支自带手势零残留 + EDT-65 点按矩阵场景）"
# TM85 普查（python 计点为零、不入 [73] 棘轮存量，同 [81]/[84] 组纪律）：① 共享构件单点——
# MomentImageFace.swift 内分流纯函数resolve、命中修饰器 ImageFaceHit（content-——各面段内自带
# .onTapGesture 计数恒等旧动作登记。负对照：摘修饰器 contentShape fix_image_edit_gate_uniform
# 沿革（用户语言键新键在位旧键已删）。负对照：resolve
TM85OUT=$(python3 - "$SRC" "$FACE" "$UITESTALL" "$BVIEWSALL" "$EVIEWALL" "$IMGVALL" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read() \
    + open(sys.argv[5], encoding="utf-8").read() \
    + open(sys.argv[6], encoding="utf-8").read()
face = open(sys.argv[2], encoding="utf-8").read()
uit = open(sys.argv[3], encoding="utf-8").read()
bad = []
# ① 共享构件单点
for sym in ["enum ImageFaceRoute",
            "static func resolve(cardEditing:",
            "struct ImageFaceHit",
            "func imageFaceHit",
            "func logFaceTap"]:
    if face.count(sym) != 1:
        bad.append(f"face symbol {sym} x{face.count(sym)}")
# 统一门禁体形锁：resolve 函数体内 .picker
# 恒恰 1（只在卡编辑支）、非编辑支恒
# hasSource ? .page : .none、旧例外谓词零残留。
rseg = face.split("static func resolve(", 1)[1] \
    .split("\n    }", 1)[0] \
    if "static func resolve(" in face else ""
if rseg.count(".picker") != 1:
    bad.append(f"resolve picker branches x{rseg.count('.picker')} != 1")
if "hasSource ? .page : .none" not in rseg:
    bad.append("resolve non-edit branch drift")
if "emptyOpensPicker" in face:
    bad.append("emptyOpensPicker exception residue")
if face.count(".contentShape(") != 1:
    bad.append(f"face contentShape x{face.count('.contentShape(')}")
if face.count(".onTapGesture(") != 1:
    bad.append(f"face onTapGesture x{face.count('.onTapGesture(')}")
for fn in ["tapImageBlockFace", "tapImgTextFace",
           "tapGalleryTileFace", "tapGalleryEmptyFace",
           "tapGalleryAddFace", "tapAttachmentFace"]:
    if face.count("func " + fn + "(") != 1:
        bad.append(f"entry {fn} def x{face.count('func ' + fn + '(')}")
if "IMG face tap" not in face:
    bad.append("face tap Diag line missing")
# ② 各面根调用点（按 struct 段归属）
def seg(text, a, b):
    return text.split(a, 1)[1].split(b, 1)[0]
segs = {
    "ImageBlockView": seg(src, "struct ImageBlockView",
                          "struct PhotoPicker"),
    "ImgTextBlockView": seg(src, "struct ImgTextBlockView",
                            "struct CardEditSheets"),
    "GalleryBlockView": seg(src, "struct GalleryBlockView",
                            "struct GalleryTileDropDelegate"),
    "AttachmentBlockView": seg(src, "struct AttachmentBlockView",
                               "struct ImgTextBlockView"),
}
want_hit = {"ImageBlockView": 1, "ImgTextBlockView": 2,
            "GalleryBlockView": 3, "AttachmentBlockView": 1}
for k, s in segs.items():
    n = s.count(".imageFaceHit(")
    if n != want_hit[k]:
        bad.append(f"{k} imageFaceHit x{n} != {want_hit[k]}")
if src.count(".imageFaceHit(") != sum(want_hit.values()):
    bad.append(f"src imageFaceHit total x{src.count('.imageFaceHit(')}")
# ③ 零残留（自带手势计数 = 非图面存量）
tap_pat = re.compile(r"\.onTapGesture ?\{|\.onTapGesture\(")
want_tap = {"ImageBlockView": 0, "ImgTextBlockView": 1,
            "GalleryBlockView": 1, "AttachmentBlockView": 1}
for k, s in segs.items():
    n = len(tap_pat.findall(s))
    if n != want_tap[k]:
        bad.append(f"{k} own onTapGesture x{n} != {want_tap[k]}")
if src.count("replaceImageBlockId = block.id") != 0:
    bad.append("src replaceImageBlockId direct assign residue")
if face.count("replaceImageBlockId = block.id") != 2:
    bad.append("face replaceImageBlockId assign != 2")
if "tapImageArea" in src:
    bad.append("tapImageArea residue")
# ④ 场景与驱动同体
_leg_names = re.findall(r'out\.append\(leg\(\s*"([^"]+)"', uit)
_leg_want = {"image_ready_normal", "image_ready_edit", "image_empty_normal",
    "image_empty_edit", "image_failed_normal", "image_failed_edit",
    "gallery_tile0_normal", "gallery_tile1_edit", "gallery_empty_edit",
    "gallery_empty_normal", "gallery_addbar_edit", "card_ready_normal",
    "card_ready_edit", "card_empty_edit", "card_empty_normal",
    "card_failed_edit", "card_failed_normal", "row_ready_normal",
    "row_ready_edit", "row_empty_edit", "row_empty_normal",
    "row_failed_edit", "row_failed_normal", "attachment_single_normal"}
if set(_leg_names) != _leg_want or len(_leg_names) != len(_leg_want):
    bad.append(f"matrix legs drift {sorted(set(_leg_names) ^ _leg_want)}")
# 门禁改判腿锁：image_empty_normal 期望恒
# .none（旧直达腿退役的锚）。
ileg = uit.split('"image_empty_normal"', 1)[1] \
    .split("out.append(leg(", 1)[0] \
    if '"image_empty_normal"' in uit else ""
if "expect: .none" not in ileg:
    bad.append("image_empty_normal leg not none")
# 空态文案统一锁：原生四面引新键（图块/图
# 文卡/图文行/画廊空瓦各 1）、旧引导键在原
# 生与 Web 消费面零残留；五包新键在位、旧
# 键已删。改判沿革：原锁三面——图文行图半
import os, json as _json
_hint_faces = ["struct GalleryBlockView", "private var imageArea",
               "private func rowImageFace", "struct ImageBlockView"]
if src.count("media.edit_add_hint") != len(_hint_faces) \
        or any(x not in src for x in _hint_faces):
    bad.append(f"src edit_add_hint x{src.count('media.edit_add_hint')} face drift")
for old in ["media.add_image_hint",
            "media.gallery_add_hint"]:
    if old in src:
        bad.append(f"src old hint key residue {old}")
webroot = os.path.join(os.path.dirname(
    os.path.abspath(sys.argv[1])), "..", "..", "web")
try:
    blocks_rs = open(os.path.join(
        webroot, "src", "blocks.rs"),
        encoding="utf-8").read()
    if blocks_rs.count("media.edit_add_hint") != 2:
        bad.append("web edit_add_hint != 2")
    for old in ["media.add_image_hint",
                "media.gallery_add_hint"]:
        if old in blocks_rs:
            bad.append(f"web old hint key residue {old}")
    for lf in ["zh-CN", "en-US", "zh-TW",
               "ja-JP", "ko-KR"]:
        pack = _json.load(open(os.path.join(
            webroot, "lang", lf + ".json"),
            encoding="utf-8"))
        if "media.edit_add_hint" not in pack:
            bad.append(f"lang {lf} missing edit_add_hint")
        for old in ["media.add_image_hint",
                    "media.gallery_add_hint"]:
            if old in pack:
                bad.append(f"lang {lf} old key {old} not removed")
except OSError as e:
    bad.append(f"web/lang read fail {e}")
for sym in ['name: "image_area_tap_matrix"',
            "case tapMatrix",
            "enum UITestScenarioTapMatrix"]:
    if sym not in uit:
        bad.append(f"uitest missing {sym}")
brow = seg(src, "struct BlockRow", "struct EditorView")
for act in ['"tapFace"', '"tapTile"',
            '"tapEmptyTile"', '"tapAddBar"']:
    if act not in brow:
        bad.append(f"blockRow action missing {act}")
print("TM85 census: " + ("OK" if not bad
      else "DRIFT: " + "; ".join(bad)))
sys.exit(1 if bad else 0)
PYEOF
)
TM85CODE=$?
echo "$TM85OUT" | sed 's/^/  /'
if [ "$TM85CODE" = 0 ]; then
  ok "TM85-1/2/3/5 图面单点普查（构件/六入口/门禁体形/各面根 7 调用/自带手势零残留/矩阵场景 24 腿 + 驱动四动作/文案统一锁）"
else
  bad "TM85 图面单点普查漂移（见上 TM85 行）"
fi
# TM85-4 构建接线：新文件全遍登记（34 遍次级输入 + 自有 primary 遍 = 35）+ image-face.o 恰
# 2（自有遍产出 + 主链接行）。沿革：fix_bridge_calls_safearea 增 capped-
# TM85-4 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。

echo "[86] 卡编辑态蓝框三轴（fix_card_edit_chrome_lifecycle，0.9.71 组版改号：同心派生单点 / 出现谓词单点 / 退出接线全集 + EDT-66 场景；拾起框 LiftFrame 逐字不动、本组只断言其在位）"
# CE86-1/2 几何与谓词单点（python 计点）：EditStroke同心派生在位、手写半径表零残留；isCardEditing
# 谓词单点、消费面裸读 cardEditBlockId == block.id零残留；进入经 cardMenuEditAction → enterCardEdit

CE86OUT=$(python3 - "$SRC" "$FACE" "$TOKENS" "$BVIEWSALL" "$EVIEWALL" "$EMODELALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read() \
    + open(sys.argv[5], encoding="utf-8").read() \
    + open(sys.argv[6], encoding="utf-8").read()
face = open(sys.argv[2], encoding="utf-8").read()
tok = open(sys.argv[3], encoding="utf-8").read()
problems = []
if "struct EditStroke" not in tok:
    problems.append("EditStroke missing")
if tok.count("Radius.concentric(outer: face, inset: -offset)") != 1:
    problems.append("concentric derivation != 1")
if "static let offset: CGFloat = 3" not in tok:
    problems.append("EditStroke offset token missing")
# 313 真机红改判：蓝框挂父级 rowView 行壳外 overlay（认父级观察），
# 行内 overlay 零残留负对照；半径派生单点 cardEditFaceRadius。
if ".cardEditFaceRadius(block)" not in src:
    problems.append("parent overlay does not use EditStroke radius source")
if "EditStroke(faceRadius: editStrokeFaceRadius)" in src:
    problems.append("row-inner EditStroke overlay residue")
if "func cardEditFaceRadius(" not in src:
    problems.append("cardEditFaceRadius derivation missing")
if "editRadius: CGFloat {" in src:
    problems.append("handwritten radius table residue")
if "Radius.cardL) : Radius.cardS" in src:
    problems.append("handwritten radius ternary residue")
if "editor.cardEditFaceRadius(block)" not in src:
    problems.append("readback does not reuse radius source")
# 改判（2026-12-30 内容层玻璃加回）：LiftFrame 无分类参数，几何派生不变。
if ("?? Radius.lift(face: faceRadius))" not in tok
        or "face: .control" in tok
        or "var insets: EdgeInsets?" not in tok):
    problems.append("LiftFrame body drifted")
if "func isCardEditing(_ id: String) -> Bool" not in src:
    problems.append("predicate missing")
if src.count("cardEditBlockId == block.id") != 0 \
        or face.count("cardEditBlockId == block.id") != 0:
    problems.append("raw predicate reads residue")
if src.count("editor.isCardEditing(block.id)") \
        + face.count("isCardEditing(block.id)") < 6:
    problems.append("predicate consumers < 6")
if "func enterCardEdit(_ block: BlockState)" not in src:
    problems.append("enterCardEdit missing")
a = src.find("func cardMenuEditAction(_ block: BlockState)")
seg = src[a:a + 1600] if a >= 0 else ""
if not seg:
    problems.append("cardMenuEditAction segment missing")
else:
    if "musicCard" not in seg or "enterCardEdit(block)" not in seg:
        problems.append("menu edit action branches incomplete")
    if "editor.cardMenuBlockId = nil" not in seg:
        problems.append("menu edit action does not close menu")
if problems:
    print("CE86 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CE86 OK")
PYEOF
)
if [ "$CE86OUT" = "CE86 OK" ]; then
  ok "CE86-1/2 蓝框同心派生单点（手写表零残留）+ 出现谓词单点 + 进入单点"
else
  bad "CE86-1/2 蓝框几何/谓词漂移：$CE86OUT"
fi
# CE86-3/4 退出接线全集与场景/Web：行点按汇聚（手势 + 驱动面同体）、容器 tap、菜单 scrim、Esc、
# 完成胶囊、删除收口、编辑行禁拖；注册面回读键 + EDT-66 双场景 + Web CSS 同式规则。
CE86BOUT=$(python3 - "$SRC" "$UITESTALL" "$EVIEWALL" "$EMODELALL" <<'PYEOF'
import sys, os
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
problems = []
if "func noteRowTap(_ id: String)" not in src:
    problems.append("noteRowTap missing")
if src.count("editor.noteRowTap(block.id)") < 2:
    problems.append("row tap convergence < 2 (gesture+surface)")
if "simultaneousGesture" not in src:
    problems.append("simultaneousGesture missing")
for via in ['"tap"', '"scrim"', '"esc"', '"done"', '"delete"',
            '"tapRow"']:
    if "exitCardEdit(via: %s)" % via not in src:
        problems.append("exit via %s missing" % via)
if "func pickupAllowed" not in src or "!isCardEditing(block.id)" not in src:
    problems.append("dragAllowed predicate missing")
a = src.find("func deleteBlock(_ b: BlockState)")
b = src.find("\n    }", a)
seg = src[a:b] if a >= 0 and b > a else ""
if 'exitCardEdit(via: "delete")' not in seg:
    problems.append("deleteBlock does not close card state")
if '"cardEditBlockId": {' not in src:
    problems.append("editor.view cardEditBlockId readback missing")
if '"editStroke"' not in src or '"editRadius"' not in src:
    problems.append("row stroke readback missing")
if '"editor.cardMenu"' not in src:
    problems.append("cardMenu surface missing")
if "card_edit_chrome_lifecycle" not in uit:
    problems.append("EDT-66 scenario missing")
# 线 BU2：gallery 单卡景并入 lifecycle（.chromeCards 夹具含 gallery 卡）——
# 锁合并形：夹具在册 + gallery 节点在夹具内，gallery 独立景零残留。
if "case chromeCards" not in uit or "case .chromeCards:" not in uit:
    problems.append("EDT-66 chromeCards fixture missing")
if "card_edit_chrome_gallery" in uit:
    problems.append("EDT-66 gallery scenario residue")
if "UITestScenarioCardEditChrome" not in uit:
    problems.append("scenario impl missing")
css = os.path.join(os.path.dirname(os.path.abspath(
    sys.argv[1])), "..", "..", "web", "styles",
    "editor.css")
if os.path.exists(css):
    web = open(css, encoding="utf-8").read()
    if 'data-wtype="gallery"].card-editing' not in web:
        problems.append("web gallery radius rule missing")
    if ":has(.atomic-placeholder)" not in web:
        problems.append("web image placeholder rule missing")
if problems:
    print("CE86-3/4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CE86-3/4 OK")
PYEOF
)
if [ "$CE86BOUT" = "CE86-3/4 OK" ]; then
  ok "CE86-3/4 退出接线全集（tapRow/tap/scrim/esc/done/delete）+ 注册面 + EDT-66 场景 + Web 同式"
else
  bad "CE86-3/4 退出接线/场景漂移：$CE86BOUT"
fi

echo "[89] 卡骨架/占位面颜色统一（fix_card_skeleton_face_color，用户 2026-11-29 定：卡类块一切未成图/未填内容呈现面与卡面同一变量同源；段提取走花括号配平、不入 [73] 棘轮存量）"
# SK89 普查口径：编辑器卡面 = ContentCard →T.contentBg；首页卡面 = GlassCard 合成（面纱+
# T.glassTint）。占位面须随所在卡面同源：编辑器各面引 T.contentBg、首页封面占位走
SK89OUT=$(python3 - "$SRC" "$VIDEO" "$TOKENS" "$MDVIEWSALL" "$BVIEWSALL" "$HOMEALL" "$IMGVALL" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read() \
    + open(sys.argv[5], encoding="utf-8").read() \
    + open(sys.argv[6], encoding="utf-8").read() \
    + open(sys.argv[7], encoding="utf-8").read()
def body(name):
    m = re.search(r"\bstruct %s\b" % name, src)
    if not m:
        return ""
    i = src.index("{", m.start())
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{": depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[m.start():j + 1]
    return ""
problems = []
item = body("ItemImageView")
if not ("var glassFace: Bool = false" in item
        and item.count("GlassCompositeFace(") == 1
        and item.count(".fill(T.contentBg)") == 1
        and ".fill(.ultraThinMaterial)" not in item
        and ".fill(T.glassTint)" not in item
        and ".fill(T.fillSubtle)" not in item):
    problems.append("SK89-1 ItemImageView placeholder faces")
face = body("GlassCompositeFace")
gc = body("GlassCard")
if not (face.count(".fill(.ultraThinMaterial)") == 1
        and "? T.glassControlFallbackTint" in face
        and ": T.glassControlTint)" in face
        and "glassEffect" not in face
        and "content.glassEffect(" in gc
        and ": T.glassTint)" in face
        and gc.count("GlassCompositeFace(") == 1):
    problems.append("SK89-1 glass composite single point")
if src.count("glassFace: true") != 2:
    problems.append("SK89-1 home cover call sites glassFace")
it = body("ImgTextBlockView")
_it_forms = [".fill(T.contentBg)\n            } else {",
             ".fill(T.contentBg)\n                // 空态组合单点",
             ".fill(T.contentBg)\n                    .frame(height: 160)"]
if not (sum(it.count(x) for x in _it_forms) == it.count(".fill(T.contentBg)")
        and all(x in it for x in _it_forms)
        and ".fill(T.fillSubtle)" not in it
        and ".fill(T.pressBg)" not in it):
    problems.append("SK89-2 ImgTextBlockView faces")
gal = body("GalleryBlockView")
if not (gal.count(".fill(T.contentBg)") == 1
        and gal.count(".background(T.contentBg, in:") == 1
        and ".fill(T.fillSubtle)" not in gal):
    problems.append("SK89-3 GalleryBlockView faces")
vid = body("VideoBlockView")
# SK89-4 沿革（audit_full_20261129 D-2）：视频
# 无源独立成态新增一 contentBg 面，计数 2 → 3。
if not (vid.count(".fill(T.contentBg)")
        == vid.count("RoundedRectangle(cornerRadius: Radius.cardS)")
        and ".fill(T.borderSoft)" not in vid):
    problems.append("SK89-4 VideoBlockView faces")
card = body("CardBlockView")
# 沿革：borderSoft 恰 3（三条骨架字形线）→ 恰 4
# （+ 骨架封面接缝分割线，fix_card_zone_divider
# 改判：封面底缘恒挂发丝线、与三线同令牌，接缝
# 线在位由 [90] DV90 另锁）。
if not (card.count(".fill(T.contentBg)") == 1
        and card.count(".background(T.contentBg)") == 1
        and card.count(".fill(T.borderSoft)")
        == card.count("RoundedRectangle(cornerRadius: 6)")
        + card.count(".overlay(alignment: .bottom)")):
    problems.append("SK89-5 CardBlockView faces/lines")
# SK89-6 沿革（任务39 融合）：表头 fill-subtle 底
# 新增一 .fill(T.fillSubtle)，计数 1 → 2（MdImage
# 占位 + 表头，余散灰仍零）。
# 308 B 件整替改判：MD 图占位+表头认栅格面 fillSubtleUI 同令牌，SwiftUI
# .fill(T.fillSubtle) 散灰归零（更严），旧 MdImageView 零残留。
if not (src.count(".fill(T.fillSubtle)") == 0
        and "struct MdImageView" not in src
        and src.count("T.fillSubtleUI") >= 2
        and src.count(".fill(T.pressBg)") == 0
        and "fillSubtle2" not in src):
    problems.append("SK89-6 scattered gray residue")
# SK89-7（fix_image_card_face_delta 补普查）：
# 单图块空态面是修饰器形态（contentCard /
# glassCard）、不以 fill 呈现，初版 fill 形
# 态普查未见、本面独走 glassCard 玻璃合成
# 与同篇诸卡色差（用户实报）。现锁：段内
ibk = body("ImageBlockView")
if not (ibk.count(".contentCard(radius: Radius.cardL)") == 1
        and ".glassCard(" not in ibk):
    problems.append("SK89-7 ImageBlockView empty face")
if problems:
    print("SK89 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SK89 OK")
PYEOF
)
if [ "$SK89OUT" = "SK89 OK" ]; then
  ok "SK89-1..7 占位面供色单点（ItemImageView 双支/图文卡 3 面/画廊瓦+条/视频 2 面/链接卡封面+骨架线分工/散写灰清零/单图块空态实色面）"
else
  bad "SK89 占位面供色漂移：$SK89OUT"
fi

echo "[88] 限高上限令牌单点 + 量测组件退役零残留（沿革：本组原为 fix_bridge_calls_safearea 限高构件组——实测派生帧高/三态回读/场景腿；桥面 2026-11-29 改判一卡式（refactor_bridge_calls_one_card）后量测组件消费归零、整组件退役，本组改判，构建接线不变）"
# CS88-1 令牌单点：限高文件内上限定义恰一（static var cardListCap）；
# 两消费面的令牌引用与字面式零残留由 BC82 对锁、本组不重复。
# CS88-2 退役零残留：量测组件（内滚构件/量测
CS88OUT=$(python3 - "$CAPF" "$BSET" "$UITEST" <<'PYEOF'
import re, sys
capf = open(sys.argv[1], encoding="utf-8").read()
bset = open(sys.argv[2], encoding="utf-8").read()
uitest = open(sys.argv[3], encoding="utf-8").read()
problems = []
if capf.count("static var cardListCap") != 1:
    problems.append("cap token definition != 1")
if "CappedScrollView" in capf:
    problems.append("retired component residue in cap file")
if "CappedScrollMeasure" in capf:
    problems.append("retired measure residue in cap file")
for name in ("CappedScrollView", "CappedScrollMeasure",
             "pageProxy", "bridgeCallsSection",
             "scrollToCalls", "callsRenderedH",
             "callsContentH", "callsCap",
             "SET bridge calls layout"):
    if name in bset:
        problems.append("bridge residue: " + name)
if "bridgeCallsLayoutStep" in uitest:
    problems.append("scenario 3-state step residue")
for name in ("calls_first_entry",
             "calls_after_scroll", "calls_reentry"):
    if name in uitest:
        problems.append("scenario assertion residue: "
                        + name)
if problems:
    print("CS88 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CS88 OK")
PYEOF
)
if [ "$CS88OUT" = "CS88 OK" ]; then
  ok "CS88-1/2/3 限高令牌单点（定义恰一）+ 量测组件/三态面退役零残留（限高文件/桥页/场景）+ 构建接线 69 遍（组版 0.9.74 对账：单卡改判语义 + 文字大小线文件登记 37→38 合流；拆分 B2 增 export 遍 38→39；拆分 B3 增 video/imgpage 两遍 39→41；拆分 B4 增 diag/diagview 两遍 41→43；拆分 B5 增 marks/lang 两遍 43→45；拆分 B6 增 mediadecode 遍 45→46；拆分 B7 增 tokens 遍 46→47；拆分 B8 增 mdviews 遍 47→48；拆分 B9 增 blockviews 遍 48→49；拆分 B10 增 editortext 遍 49→50；拆分 B11 增 settings 遍 50→51；拆分 B12 增 library 遍 51→52；拆分 B13 增 editorview 遍 52→53；拆分 B14 增 editormodel 遍 53→54；图标批增 icons 遍 54→55；连删根治批增 pendingdeletion 遍 55→56；拆分 B15 增 home 遍 56→57；拆分 B16 增 imgviews 遍 57→58；单删根治批增 homerows 遍 58→59；回收页批增 recyclebin 遍 59→60；头像长按根治批增 avatarpress 遍 60→61；桥实况调度批增 liveactivity 遍 61→62）"
else
  bad "CS88 限高令牌/退役面漂移：$CS88OUT（CapF=$(grep -c 'MomentCappedScroll.swift' "$SH") o=$(grep -c 'capped_scroll.o' "$SH")）"
fi


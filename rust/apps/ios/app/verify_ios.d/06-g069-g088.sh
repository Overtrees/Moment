# verify_ios 分段 06：组 [69] 至 [88]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[69] 首页行注册面对账（fix_home_row_registry：注册/注销脱离 List 细胞生命周期、改呈现行集对账单点）"
# HR69-1 注册构造单点：home.row 条目全仓恰
# 一构造点（makeRowEntry）+ 对账存储盒在位；
# 旧锚点制两处行内注册已摘除（计数即证）。
if [ "$(grep -c 'id: "home.row"' "$HOMEALL")" -eq 1 ] \
   && has 'func makeRowEntry(' "$HOMEALL" \
   && has 'final class RowRegistryStore' "$HOMEALL" \
   && has 'func syncRowRegistry()' "$HOMEALL"; then
  ok "HR69-1 行注册构造/对账单点（锚点制摘除）"
else
  bad "HR69-1 行注册单点漂移或锚点制残留"
fi
# HR69-2 对账触发面：在位对账 + 签名变化对
# 账 + 离场全注销三触发齐全。
if has '.onAppear { syncRowRegistry() }' "$HOMEALL" \
   && has '.onChange(of: rowSyncSignature)' "$HOMEALL" \
   && has '.onDisappear { clearRowRegistry() }' "$HOMEALL" \
   && has 'func clearRowRegistry()' "$HOMEALL"; then
  ok "HR69-2 对账三触发（appear/change/disappear）"
else
  bad "HR69-2 对账触发面缺件"
fi
# HR69-3 注销连帧清：unregisterRow 单点内注
# 册摘除与帧清同笔（幽灵行带帧通道关闭）。
if has 'func unregisterRow(_ id: String)' "$HOMEALL" \
   && has 'rowFrameStore.frames.id. = nil' "$HOMEALL"; then
  ok "HR69-3 注销连帧清（unregisterRow 单点）"
else
  bad "HR69-3 注销未连帧清"
fi
# HR69-4 状态现查：条目状态/动作经 liveMemo
# 现查模型（注册时刻快照退役），调用点 ≥4
# （pin/delete/open + 状态四键共用漏斗）。
if has 'func liveMemo(_ id: String)' "$HOMEALL" \
   && [ "$(grep -c 'liveMemo(id)' "$HOMEALL")" -ge 4 ]; then
  ok "HR69-4 行面状态现查（liveMemo 漏斗）"
else
  bad "HR69-4 行面状态仍吃快照"
fi
# HR69-5 折叠派生同源：shownInSublist 定义 1
# + 消费 4（List 子列/网格子列/shownRows 两
# 子列）——渲染与注册的折叠集恒同源。
# 改判（fix_single_delete_crash）：折叠规则
# 本体收口派生核心 HomeRows.fold——shownIn-
# Sublist 只余定义 + 网格子列消费（=2）且体
# 内委托 fold；行集派生（cardRows/listRows）
# 在 MomentHomeRows.swift 内同消费 fold。
# 判据不弱化：规则全仓一份、三方同源由委托
# 形态 + 派生文件内消费双锁。
if has 'func shownInSublist(' "$HOMEALL" && has 'HomeRows.fold(' "$HOMEALL" && has 'static func fold(' "$HROWSF" \
   && [ "$(grep -c 'shownInSublist(' "$HOMEALL")" -eq 2 ] \
   && [ "$(grep -c 'fold(' "$HROWSF")" -ge 2 ]; then
  ok "HR69-5 折叠派生单点（规则在派生核心 fold、网格与行集同消费）"
else
  bad "HR69-5 折叠派生分叉"
fi
# HR69-6 景侧两修：home_search_cycle 行断言
# 改等发布 poll；home_surface_roundtrip 首
# 步自密封（closeDest 收导航残留后断言）。
if has '等发布（fix_home_row_' "$UITESTALL" \
   && has '景自密封（fix_home_row_' "$UITESTALL"; then
  ok "HR69-6 景侧等发布 + 自密封"
else
  bad "HR69-6 景侧两修缺件"
fi
# HR69-7 @ViewBuilder 归属（0.9.65 组版修复）：
# builder 属性属 sublist（some View 多语句体靠
# 它组 ForEach）——批 5 插入 shownInSublist 时
# 属性留置挂到新函数头上，sublist 丢 builder
# 致 tree 首轮构建 opaque 推断失败（本机文本断
# 言无感、首次编译门抓出）。锁：sublist 签名紧
# 邻上一行 == @ViewBuilder，且 shownInSublist
# 签名上方 3 行内无 @ViewBuilder。
# 改判（fix_single_delete_crash）：sublist
# 随 List 行阵单点化退役，some View 多语句
# 构建者改 listRowView——锁改指 listRowView
# 签名紧邻上一行 == @ViewBuilder，余判据
# （shownInSublist 上方无 builder）不变。
SUBL_LINE=$(grep -n 'func listRowView(' "$HOMEALL" | head -1 | cut -d: -f1)
SHOWN_LINE=$(grep -n 'func shownInSublist(' "$HOMEALL" | head -1 | cut -d: -f1)
if [ -n "$SUBL_LINE" ] && [ -n "$SHOWN_LINE" ] \
   && [ "$(sed -n "$((SUBL_LINE-1))p" "$HOMEALL" | grep -c '@ViewBuilder')" -eq 1 ] \
   && [ "$(sed -n "$((SHOWN_LINE-3)),$((SHOWN_LINE-1))p" "$HOMEALL" | grep -c '@ViewBuilder')" -eq 0 ]; then
  ok "HR69-7 @ViewBuilder 归属 listRowView（纯数据函数不挂）"
else
  bad "HR69-7 @ViewBuilder 归属漂移"
fi

echo "[70] 图片页点按路由与命中形（fix_image_tap_regression：批 3 换承载切断图块点按——AnimImageView 被动承载不提供命中体、图块行级手势无 contentShape 声明命中域，点按恒不达；其余四面或有 contentShape 或有 GeometryReader 满框故独存）"
# TP70-1 路由单点普查（点名集版，补丁债偿
# 还批三改判，audit_patch_debt C-11）：调用
# 按所属 struct 与上文锚归名——{定义，
# BlockRow 图块， GalleryBlockView 瓦，
# AttachmentBlockView 整幅（singleImage
# 面）, AttachmentBlockView 文件行
# （attIsImage 分发）, ImgTextBlockView
# openImagePage 转调} 恒等；imageTarget
# 直拼单点且位于定义体内。旧式三计数（定
# 义 1/调用 6/直拼 1）同数异点不可辨，改
# 判后任一入口摘除/新增/绕行皆点名红（负
# 对照见 repay_patch_debt_3.md）。
# 沿革（fix_image_area_tap_matrix 改判）：
# 四面入口收口 MomentImageFace.swift 的
# EditorModel 扩展（tapImageBlockFace /
# tapImgTextFace / tapGalleryTileFace /
# tapAttachmentFace 各一调），主文件只剩定
# 义与文件行分发——普查改跨文件点名集恒
# 等：主文件 {def, AttachmentBlockView.
# filerow} + 新文件四入口各 1；直拼单点检
# 查不变。任一入口摘除/新增/绕行皆点名红
# 的意图不变。
# 沿革（拆分 B9）：文件行分发随 Attachment-
# BlockView 迁 MomentBlockViews.swift，普
# 查行集改 $SRC 行 + $BVIEWS 行拼接（$SRC
# 在前、定义与直拼单点的行序口径不变），
# 点名集期望不变。
# 沿革（拆分 B14）：presentImagePage 定义
# 与 ImageTarget 构造点随 EditorModel 迁
# MomentEditorModel.swift，普查行集扩
# +$EMODEL 拼接（点名集期望不变；段内无
# presentImagePage 调用点、归属口径不变）。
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
# TP70-2 命中形：ImageBlockView 段内 AnimImage-
# View 链 contentShape(Rectangle()) 恰 1（图面
# 命中域声明本体）；承载被动不变量同锁——
# AnimImageView makeUIView 恒 isUserInteraction
# Enabled = false（其被动性正是命中形必须由容
# 器面声明的机制前提，翻转它会改拾起仲裁面）。
# 沿革（fix_image_area_tap_matrix 改判）：命
# 中形声明随点按一并收口面根 imageFaceHit
# 单点（四态共用、声明位于居中帧之前——成
# 图态命中域 = 图幅的旧声明位语义由修饰器
# 链序保持）；段内旧 contentShape 与行级
# onTapGesture 双处接线退役。本条改锁：段
# 内 imageFaceHit(Rectangle()) 恰 1、
# contentShape( 与 .onTapGesture 恒 0、承
# 载被动不变量不变；全图面口径由 [85]
# TM85 普查。
# TPSEG_IMG 取段沿革：拆分 B16 后 Image-
# BlockView 随段 8 迁 $IMGV，改指（锚不变）。
TPSEG_IMG=$(sed -n '/^struct ImageBlockView/,/^struct [A-Z]/p' "$IMGVALL")
# 拆分 B6 沿革：TPSEG_ANIM 取段源随
# AnimImageView 迁 $MDEC 改指（段界锚不变）。
TPSEG_ANIM=$(sed -n '/^struct AnimImageView/,/^final class/p' "$MDECALL")
if [ "$(printf '%s' "$TPSEG_IMG" | grep -c 'imageFaceHit(Rectangle())')" = 1 ] \
   && [ "$(printf '%s' "$TPSEG_IMG" | grep -c 'contentShape(')" = 0 ] \
   && [ "$(printf '%s' "$TPSEG_IMG" | grep -cE '\.onTapGesture ?\{|\.onTapGesture\(')" = 0 ] \
   && printf '%s' "$TPSEG_ANIM" | grep -q 'isUserInteractionEnabled = false'; then
  ok "TP70-2 图块命中形（面根 imageFaceHit 恰 1 + 段内自带命中/手势 0 + 承载被动不变量）"
else
  bad "TP70-2 命中形漂移（faceHit=$(printf '%s' "$TPSEG_IMG" | grep -c 'imageFaceHit(Rectangle())') shape=$(printf '%s' "$TPSEG_IMG" | grep -c 'contentShape(') tap=$(printf '%s' "$TPSEG_IMG" | grep -cE '\.onTapGesture ?\{|\.onTapGesture\(') passive=$(printf '%s' "$TPSEG_ANIM" | grep -c 'isUserInteractionEnabled = false')）"
fi
# TP70-3 不可开集负空间：music/link 卡、MD 图、
# 视频三段内 presentImagePage/imageTarget 恒 0
# （防误开回归锁——2026-11-24 附件误入前科与
# 定案可开范围的负半）。
TPNEG=0
# 卡腿沿革：拆分 B9 后 CardBlockView 随块视
# 图余族迁 MomentBlockViews.swift，改自
# $BVIEWS 取段（锁内容不变：三段路由符号合
# 计恒 0）。
for seg in CardBlockView; do
  TPSEG=$(sed -n "/^struct $seg/,/^struct [A-Z]/p" "$BVIEWSALL")
  TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
done
# MD 图腿沿革：拆分 B8 后 MdImageView 随 Md
# 族迁 MomentMdViews.swift，改自 $MDVIEWS
# 取段（锁内容不变：三段路由符号合计恒 0）。
TPSEG=$(sed -n "/^struct MdImageView/,/^struct [A-Z]/p" "$MDVIEWSALL")
TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
# 视频腿沿革：拆分 B3 后 VideoBlockView 迁
# MomentVideoViews.swift，改自 $VIDEO 取段
# （锁内容不变：三段路由符号合计恒 0）。
TPSEG=$(sed -n "/^struct VideoBlockView/,/^struct [A-Z]/p" "$VIDEO")
TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
if [ "$TPNEG" = 0 ]; then
  ok "TP70-3 不可开集无路由（卡/MD 图/视频三段路由符号 0）"
else
  bad "TP70-3 不可开集出现路由（合计 $TPNEG）"
fi
# TP70-4 场景同路：UITest 内直拼 imageTarget
# 恒 0、presentImagePage 调用 ≥2（gallery 腿 +
# cards 景 openLeg）；新景与新夹具在册。
if [ "$(grep -c 'imageTarget = ImageTarget(' "$UITESTALL")" = 0 ] \
   && [ "$(grep -c 'presentImagePage(' "$UITESTALL")" -ge 2 ] \
   && has 'name: "image_page_open_cards"' "$UITESTALL" \
   && has 'case mediaOpen' "$UITESTALL" \
   && has 'enum UITestScenarioImageCards' "$UITESTALL"; then
  ok "TP70-4 场景同路（直拼 0 + 单点调用 + cards 景/夹具在册）"
else
  bad "TP70-4 场景同路漂移（direct=$(grep -c 'imageTarget = ImageTarget(' "$UITESTALL") calls=$(grep -c 'presentImagePage(' "$UITESTALL")）"
fi
# TP70-5 矩阵登记：IMG-01 行含新景名（入口覆
# 盖表与运行腿口径以矩阵为单一出处）。
if has 'image_page_open_cards' "$MATRIX"; then
  ok "TP70-5 矩阵 IMG-01 已登记 cards 景"
else
  bad "TP70-5 矩阵 IMG-01 未登记 cards 景"
fi

echo "[71] 补丁债偿还批一·事件面（audit_patch_debt §九.1：A-5 入树等待收口 / A-1 落焦认领入窗单点 / A-7 菜单预建改挂落定事件 / A-4 在席等待事件驱动）"
# PD71-1 入树等待机制单点（A-5）：共享工具本
# 体在位——CADisplayLink 逐帧复查 + wait/
# cancel 双口 + tick 裁决单点。期望来自总册
# 处置口径（机制形态），非被测代码自述。
if has 'final class ViewTreeWait' "$TREEWAIT" \
   && has 'CADisplayLink' "$TREEWAIT" \
   && has 'func wait(' "$TREEWAIT" \
   && has 'func cancel(' "$TREEWAIT" \
   && [ "$(grep -c '@objc private func tick' "$TREEWAIT")" = 1 ]; then
  ok "PD71-1 入树等待单点（DisplayLink 逐帧复查 + wait/cancel + tick 恰 1）"
else
  bad "PD71-1 入树等待单点缺失或形态漂移"
fi
# PD71-2 三处手写定时重试零残留（A-5）：转场
# 宿主 attachRetries、拖拽锚点 asyncRetried、
# 首页滚动探针 retries 计数器全删——任一回潮
# 即「参数同实现异」的三写复辟。
if [ "$(grep -c 'attachRetries' "$TRANS")" = 0 ] \
   && [ "$(grep -c 'asyncRetried' "$DRAG")" = 0 ] \
   && [ "$(grep -c 'retries' "$SRC")" = 0 ]; then
  ok "PD71-2 手写重试零残留（attachRetries/asyncRetried/retries 全 0）"
else
  bad "PD71-2 手写重试回潮（TRANS=$(grep -c 'attachRetries' "$TRANS") DRAG=$(grep -c 'asyncRetried' "$DRAG") SRC=$(grep -c 'retries' "$SRC")）"
fi
# PD71-3 三消费点各恰一处经共享工具等待
# （A-5）：转场宿主/首页探针/拖拽锚点各 1 处
# wait；探针与锚点各有 cancel 收口（离窗/达
# 成注销），等待不悬挂。
if [ "$(grep -c 'ViewTreeWait.shared.wait' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.wait' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.wait' "$DRAG")" = 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.cancel' "$HOMEALL")" -ge 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.cancel' "$DRAG")" -ge 1 ]; then
  ok "PD71-3 三消费点收口（wait 各 1 + 探针/锚点 cancel 在位）"
else
  bad "PD71-3 消费点收口漂移（TRANS=$(grep -c 'ViewTreeWait.shared.wait' "$TRANS") SRC=$(grep -c 'ViewTreeWait.shared.wait' "$SRC") DRAG=$(grep -c 'ViewTreeWait.shared.wait' "$DRAG")）"
fi
# PD71-4 构建接线（A-5）：新文件全遍登记
# （29 遍次级输入 + 自有 primary 遍 = 30）+
# treewait.o 恰 2（自有遍 -o + 主链接行）。
# 沿革：补丁债偿还批二增 blockkind primary
# 遍后全文件遍数各 +1、本条基数随之 31
# （repay_patch_debt_2）；其后状态栏原生适应批增三文件 primary 遍，
# 0.9.67 合并实测至 34（release_0.9.67 沿革）；其后 fix_image_area_
# tap_matrix 增 imageface primary 遍至 35（本批沿革）。
if [ "$(grep -c 'MomentTreeWait.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'treewait.o' "$SH")" = 2 ]; then
  ok "PD71-4 入树等待构建接线（69 遍 + treewait.o ×2）"
else
  bad "PD71-4 构建接线漂移（TreeWait=$(grep -c 'MomentTreeWait.swift' "$SH") o=$(grep -c 'treewait.o' "$SH")）"
fi
# PD71-5 开门恰一次（A-1）：转场宿主内 open-
# FocusGate() 调用恒 1（转场 completion 单点）；
# transitionCompleted 段内 0.2s 定时重开零残
# 留——重开门回潮即「定时近似兜底」复辟。
TCSEG=$(awk '/private func transitionCompleted/,/private func observeImage/' "$TRANS")
if [ "$(grep -c 'openFocusGate()' "$TRANS")" = 1 ] \
   && [ "$(printf '%s' "$TCSEG" | grep -c '+ 0.2')" = 0 ]; then
  ok "PD71-5 开门恰一次（completion 单点 + 0.2s 重开零残留）"
else
  bad "PD71-5 开门单点漂移（calls=$(grep -c 'openFocusGate()' "$TRANS") seg02=$(printf '%s' "$TCSEG" | grep -c '+ 0.2')）"
fi
# PD71-6 认领入窗单点（A-1）：EditorTextView
# 段内 didMoveToWindow 覆写 + 回调发出在位；
# 认领尝试单点 attemptInitialClaim 定义恰 1、
# 入窗接线 installWindowClaim 定义+两挂点恰 3。
# 沿革：拆分 B10 后整段随编辑器文本族迁
# MomentEditorText.swift，取段与两计数改指
# $ETEXT（锁内容不变）。
ETSEG=$(sed -n '/^final class EditorTextView/,/^struct BlockTextView/p' "$ETEXTALL")
if printf '%s' "$ETSEG" | grep -q 'override func didMoveToWindow' \
   && printf '%s' "$ETSEG" | grep -q 'onDidMoveToWindow?()' \
   && [ "$(grep -c 'func attemptInitialClaim' "$ETEXTALL")" = 1 ] \
   && [ "$(grep -c 'installWindowClaim(' "$ETEXTALL")" = 3 ]; then
  ok "PD71-6 认领入窗单点（didMoveToWindow 覆写 + 尝试单点 + 接线恰 3）"
else
  bad "PD71-6 认领入窗单点缺失（claim=$(grep -c 'func attemptInitialClaim' "$ETEXTALL") wire=$(grep -c 'installWindowClaim(' "$ETEXTALL")）"
fi
# PD71-7 预建常数零残留（A-7）：SRC 内
# now() + 0.6 恒 1——唯一存留是 scheduleSave
# 0.6s 防抖（设计内语义，§七排除登记）；菜
# 单预建的 0.6s 经验常数回潮即计数变 2 判红。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'now() + 0.6' "$EMODELALL")" = 1 ]; then
  ok "PD71-7 预建 0.6s 常数零残留（now()+0.6 恒 1 = 保存防抖）"
else
  bad "PD71-7 预建常数回潮（now()+0.6=$(grep -c 'now() + 0.6' "$EMODELALL")，期望 1）"
fi
# PD71-8 落定发布接线（A-7）：模型 settleTick
# 发布面在位、宿主落定单点调用恰 1、编辑页
# 双消费在位（onChange 落定建 + onAppear 已
# 落定即建）。
# 沿革：拆分 B13 后双消费随 EditorView 迁
# MomentEditorView.swift，两腿改指 $EVIEW。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has '@Published var settleTick' "$EMODELALL" \
   && has 'func noteTransitionSettled' "$EMODELALL" \
   && [ "$(grep -c 'noteTransitionSettled()' "$TRANS")" = 1 ] \
   && has 'onChange(of: editor.settleTick)' "$EVIEWALL" \
   && has 'editor.settleTick > 0' "$EVIEWALL"; then
  ok "PD71-8 落定发布接线（模型发布 + 宿主恰 1 + 编辑页双消费）"
else
  bad "PD71-8 落定发布接线缺失（host=$(grep -c 'noteTransitionSettled()' "$TRANS")）"
fi
# PD71-9 在席等待事件驱动（A-4）：100ms 递归
# 轮询零残留（deadline - 0.1 全删）；等待者
# 机制在位——注册表 addSeatWaiter 定义恰 1、
# 通道 awaitSeat 骨架定义恰 1 且经其注册恰 1。
if [ "$(grep -c 'deadline - 0.1' "$TRANS")" = 0 ] \
   && [ "$(grep -c 'func addSeatWaiter' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'seat.addSeatWaiter' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'func awaitSeat' "$TRANS")" = 1 ]; then
  ok "PD71-9 在席等待事件驱动（轮询零残留 + 等待者/骨架各恰 1）"
else
  bad "PD71-9 在席等待形态漂移（poll=$(grep -c 'deadline - 0.1' "$TRANS") add=$(grep -c 'func addSeatWaiter' "$TRANS") await=$(grep -c 'func awaitSeat' "$TRANS")）"
fi
# PD71-10 变更发布单点（A-4）：钩子发出恒一
# 处（onSeatChange?(seated)），发布点定义 +
# seat/unseat 两调用合计恰 3——变更通知多点
# 发出或发布点被绕过即红（与 F30-16 改判同
# 锁双面）。
if [ "$(grep -cF 'onSeatChange?(seated)' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'publishSeatChange' "$TRANS")" = 3 ]; then
  ok "PD71-10 变更发布单点（钩子发出恰 1 + 发布点合计恰 3）"
else
  bad "PD71-10 变更发布单点漂移（hook=$(grep -cF 'onSeatChange?(seated)' "$TRANS") pub=$(grep -c 'publishSeatChange' "$TRANS")）"
fi

echo "[72] 补丁债偿还批二·分类单点（audit_patch_debt §九.2：A-3 块型分类表收口 / A-2 卡片面型派生收口）"
# PD72-1 分类表派生集合恒等（A-3）：Moment
# BlockKind.swift 与内嵌断言体一起以宿主
# swiftc 编译运行——三派生集（文末尾随/预
# 览尾随后继/普查已知）逐集与登记集恒等
# （登记集独立于被测代码写在本断言内）、
# 行数与宇宙恒等、类型无重复、关键分叉成
# 员（todo 只入文末集、embedCard 与 divider
# 只入后继集、video 两集皆不入）逐点验。
# 表内任一成员漂移即红（期望来自被测代码
# 之外）。沿革：文末集登记集原为收口前字
# 面表有效成员（与 Web 有 +video +divider
# −todo 三成员出入）；2026-11-29 用户拍板
# 统一改判为与 Web TRAIL_END_ATOMIC 恒等
# （fix_trailing_atomic_weather_archive），
# 两端互比由 verify_rustweb §34 同锁。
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
# PD72-2 三处字面表零残留 + 消费收口（A-3）：
# 旧 isAtomicType 定义与两局部表（atomicNext
# /censusKnown）全删；三消费点（文末尾随、
# 普查 atomic/unknown、MD 尾随物化）各经
# BlockKind 派生集。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'isAtomicType' "$SRC")" = 0 ] \
   && [ "$(grep -c 'atomicNext' "$SRC")" = 0 ] \
   && [ "$(grep -c 'let censusKnown' "$SRC")" = 0 ] \
   && has 'BlockKind.isTrailEndAtomic(last.type)' "$EMODELALL" \
   && has 'BlockKind.censusKnown.contains' "$EMODELALL" \
   && has 'BlockKind.trailAfterAtomic' "$EMODELALL"; then
  ok "PD72-2 三表零残留 + 三消费点经分类表派生"
else
  bad "PD72-2 字面表残留或消费未收口（isAtomic=$(grep -c 'isAtomicType' "$SRC") atomicNext=$(grep -c 'atomicNext' "$SRC") census=$(grep -c 'let censusKnown' "$SRC")）"
fi
# PD72-3 分类表构建接线（A-3）：新文件全遍
# 登记（30 遍次级输入 + 自有 primary 遍 =
# 31）+ blockkind.o 恰 2（自有遍 -o + 主链
# 接行）。其后状态栏原生适应批增三文件
# primary 遍，0.9.67 合并实测至 34（release_
# 0.9.67 沿革）；其后 fix_image_area_tap_
# matrix 增 imageface primary 遍至 35（本批
# 沿革）。
if [ "$(grep -c 'MomentBlockKind.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'blockkind.o' "$SH")" = 2 ]; then
  ok "PD72-3 分类表构建接线（69 遍 + blockkind.o ×2）"
else
  bad "PD72-3 构建接线漂移（Kind=$(grep -c 'MomentBlockKind.swift' "$SH") o=$(grep -c 'blockkind.o' "$SH")）"
fi
# PD72-4 面型派生表驱动（A-2）：MomentBlock
# Kind.swift 与内嵌断言体一起以宿主 swiftc
# 编译运行——全输入格口逐格与登记面型恒等
# （登记面型 = 收口前呈现有效序的逐支真值、
# 独立于被测代码写在本断言内）：行分发序
# （input 先于 fileId）、音乐尾支落空态胶囊
# （旧拾起派生误判无面、偿还批二坐实并对
# 齐）、链接卡 input 字面不入胶囊、附件单
# 图/多文件/零文件三态、十面型半径令牌。
# 派生序任一漂移即红。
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
# PD72-5 面型共消费锁（A-2）：呈现分发、两呈
# 现本体、拾起面四方同消费 block.cardFace；
# 适配定义恰 1；旧单图私有判别零残留。
# （取段沿革：拆分 B9 后 CardBlockView 与
# AttachmentBlockView 随块视图余族迁
# MomentBlockViews.swift，CB72/AB72 改指
# $BVIEWS，两锚同文件、段内容不变。）
CB72=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWSALL")
AB72=$(awk '/^struct AttachmentBlockView/,/^struct ImgTextBlockView/' "$BVIEWSALL")
# 沿革：拆分 B12 后 cardFace 适配定义随
# BlockState 迁 MomentLibrary.swift，该计
# 数腿改指 $LIBRARY（恰 1 不变）；旧判别零
# 残留腿扩至两文件同查（段内现恒零）。
# 再沿革：拆分 B13 后呈现分发两腿随
# BlockRow 迁 MomentEditorView.swift，改指
# $EVIEW（锁内容不变）。
if has 'block.cardFace == .inputPill' "$EVIEWALL" \
   && echo "$CB72" | grep -q 'switch block.cardFace' \
   && echo "$AB72" | grep -q 'block.cardFace == .singleImage' \
   && has 'case "musicCard", "link-card", "attachment":' "$EVIEWALL" \
   && [ "$(grep -c 'var cardFace: CardFace' "$LIBALL")" = 1 ] \
   && [ "$(( $(grep -c 'isImageAttachment' "$SRC") + $(grep -c 'isImageAttachment' "$LIBALL") ))" = 0 ]; then
  ok "PD72-5 面型四方共消费（分发/卡本体/附件本体/拾起面 + 适配恰 1）"
else
  bad "PD72-5 面型共消费漂移（adapter=$(grep -c 'var cardFace: CardFace' "$LIBALL") attJudge=$(grep -c 'isImageAttachment' "$SRC")）"
fi

echo "[73] 断言棘轮（补丁债偿还批三，audit_patch_debt §九.3：弱断言存量上限——棘轮只进不退）"
# PD73-1 弱断言存量棘轮：对本脚本 [73] 组之
# 前的全部断言行按形态独立分类计数，精确计
# 数（CNT）与在位（PRES）各设上限。分类口
# 径（与总册 §四 C 类定义同源、逐行计点）：
#   CNT   行内含 $(grep -c… 或 $(grep -o…
#         |wc -l) 命令替换且同行与数字字面
#         量相等比较（= N / ="N" / -eq N）；
#         或计数捕获入变量的 VAR=$(grep -c
#         …) 行（比较在别行、计 1 点）。
#   FLOOR 同上但比较为 -ge（门槛语义非精确
#         基数），只登记不设帽。
#   PRES  行内含 grep -q / grep -qE / has /
#         hasE 的在位判定行。
# 判定顺序 CNT > FLOOR > 变量捕获 > PRES，
# 首命中定类（一行至多计一类）。
# 整行注释不计；[73] 组本体不计（分类器截
# 断于本组标题行）。上限沿革：2026-11-28 批
# 三落锁 CNT 400 / PRES 1401（批三改前同口
# 径实测 422 / 1401；本批 C-6/C-7/C-8/C-11
# 升级净降 CNT 22、PRES 不变——在位是合法
# 形态、只防总量回涨）。纪律：上限只许随
# 「存量实降」下调；新增弱断言即红，须先升
# 级等量旧弱断言腾位；上调上限须偿还报告改
# 判 + 用户裁。负对照（回加一条精确计数断
# 言恰红）见 repay_patch_debt_3.md。
# 沿革二：2026-11-28 偿还批四（C-1 续/续二）
# 将 [13]/[19] 六处计数/在位升级为点名/派生普
# 查（R13-2 / R13-4 / R13-13 / R19-3 / R19-13
# / R19-15），同口径实测存量 CNT 400→394、
# PRES 1401→1388，帽同步下调至 394 / 1388；
# 本批其余新断言（R13-16..19 / B16-24 /
# B27-10..11 / B25-11）全为派生普查形态、零
# 弱形态增量（逐行分类实测）。
# 沿革三：2026-11-28 0.9.67 合并账（并行线
# 带入增量、逐行分类同口径实测，归因见
# release_0.9.67.md）：CNT 394→406——状态栏
# 线 [53] SB-11..16 机制普查净 +12（新增计
# 数形态 16、SB-1/2 改判摘除 4），各组计数
# 锁改值（31/33→34）为同行改字净 0；PRES
# 1388→1408——状态栏线 [53] +18、标题线
# [24] T24-13 +2。帽随合并实测设至
# 406 / 1408，FLOOR 34 不变。
PD73OUT=$(python3 - "$VERIFYALL" <<'PYEOF'
import re, sys
CNT_CAP, PRES_CAP = 406, 1408
cnt = floor_ = pres = 0
for ln in open(sys.argv[1], encoding="utf-8").read().splitlines():
    if 'echo "[73]' in ln:
        break
    if ln.strip().startswith("#"):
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
# BG74-1 值锁：根令牌 T.bg / T.bgUI 的浅色解
# 析值恒为 0xDAE3F0、深色恒为 0x000000，且
# 0xDAE3F0 全文件恰两处（两定义本体、无第
# 三写点）。BG74-2 旧值残留普查：全 app
# Swift 源码中旧浅色值字面量（不分大小写）
# 的命中集恒等于开屏降级件豁免集——
# NativeSplashArtwork.degraded 的文档注释
# 与降级字面量各一处（开屏经用户裁定暂不
# 动、单项登记于 fix_light_bg_dae3f0.md）；
# 豁免区外新增任何一处即红。本组为 python
# 机制检查（集合恒等而非计数/在位），弱形
# 态计点为零、不入 [73] 棘轮存量。
# 沿革（拆分 B7）：T.bg/T.bgUI 定义随令牌族
# 迁 MomentTokens.swift——BG74-1 三读面
# （bg 定义/bgUI 块/0xDAE3F0 写点计数）
# 改读令牌文件；BG74-2 豁免窗（开屏降级
# 件仍在 MomentApp.swift）不变。
BG74OUT=$(python3 - <<'PYEOF'
import glob, re, sys
app_lines = open("MomentSplash.swift",
                 encoding="utf-8").read().splitlines()
tok_lines = open("MomentTokens.swift",
                 encoding="utf-8").read().splitlines()
problems = []
bg_def = [ln for ln in tok_lines
          if "static var bg: Color" in ln]
if len(bg_def) != 1 or \
        "dyn(0xDAE3F0, 0x000000)" not in bg_def[0]:
    problems.append("BG74-1 T.bg 定义浅/深值不符")
ui_at = [i for i, ln in enumerate(tok_lines)
         if "static var bgUI" in ln]
ui_block = "\n".join(
    tok_lines[ui_at[0]:ui_at[0] + 8]) if ui_at else ""
if "0x000000 : 0xDAE3F0" not in ui_block:
    problems.append("BG74-1 T.bgUI 定义浅/深值不符")
n_new = sum(ln.count("0xDAE3F0") for ln in tok_lines)
if n_new != 2:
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
# SR75-1 清理验净结构锁（缺陷一）：收尾清理
# 逐篇以全集回读验净（allMemos 确认消失才注
# 销登记，残留记 ctx.cleanupResidue 且不注
# 销）；finish 段残留升级 hygiene_failed 在
# 位。旧形态（无条件注销 + 恒记成功行）回潮
# 即红。
SW73=$(awk '/enum BridgeScenarioFixtureCleanup/,/场景实装/' "$BSCENALL")
FN73=$(awk '/private func finishAfterCleanup/,/private func releaseClaim/' "$BSCENALL")
if echo "$SW73" | grep -q 'allMemos(ctx.library)' \
   && echo "$SW73" | grep -q 'ctx.cleanupResidue.append(id)' \
   && echo "$SW73" | grep -q 'RESIDUE' \
   && echo "$FN73" | grep -q 'ctx.cleanupResidue' \
   && echo "$FN73" | grep -q '"hygiene_failed"'; then
  ok "SR75-1 清理验净 + 残留升级 hygiene_failed 结构在位"
else
  bad "SR75-1 清理验净/残留升级缺件"
fi
# SR75-2 镜像同步发布锁（缺陷一根）：reload
# 发布段主线程同步落定（publishMirror 内联）
# 与后台异步派发双路在位——恒异步派发回潮即
# 红（恢复后同步消费方读旧镜像的竞态源）。
# 取段沿革：拆分 B12 后 reload 随 Library
# 迁 MomentLibrary.swift，RL73 改指
# $LIBRARY（段锚不变；与 R13-6 的 RL13 同段
# 两锁、各读各文件变量）。
# 锁面迁移（fix_scroll_arch_debt D3）：发布
# 段自 reload 局部闭包提炼为 publishMirror
# (visible:marked:) 方法单点（reload 与分阶
# reloadStaged 共用），双路派发随之迁为方法
# 内的 block 同步/异步两路——锁意图（双路在
# 位、恒异步即红）一字不变，grep 字面随单
# 点形态改判（旧字面在本线落码后实测恰红、
# 迁移后绿，锁咬合已证）。
RL73=$(awk '/func reload\(lib:/,/func retryLoad/' "$LIBALL")
if echo "$RL73" | grep -q 'Thread.isMainThread' \
   && echo "$RL73" | grep -q 'publishMirror(visible:' \
   && echo "$RL73" | grep -q 'DispatchQueue.main.async(execute: block)'; then
  ok "SR75-2 reload 镜像发布主线程同步/后台异步双路在位"
else
  bad "SR75-2 reload 发布形态漂移"
fi
# SR75-3 哈希三方同源 + 计数四方同源普查锁
# （缺陷二 + fix_snapshot_zip_domain）：铸清
# 单（appendManifest preHash）、恢复 verify
# （bridgeRestoreFromSnapshot 对账 hash）、
# FFI library_hash 三方同走规范域单点——
# storage Store::library_hash/active_memo_
# hashes（deleted_at 过滤）定义在位，FFI 本
# 体直调规范域且不再自拼全行 memo_hashes。
# 计数面（zip_domain 批补的第四方）：清单
# memoCount 恒由 takeSnapshot 回读自产 zip
# 的 validate 统计测得（parseValidateCount
# 解析 memos=），appendManifest 只收外部测
# 得值——镜像过滤计数（library.memos.filter）
# 回潮即红（0.9.67 桥自办 drill 步 5 红的直
# 接成因：镜像计数 7 vs zip 实测 8）。
AM73=$(awk '/private func appendManifest/,/private func pruneSnapshots/' "$BTOOLSALL")
# 取段沿革：拆分 B12 后 bridgeRestoreFrom-
# Snapshot 随 Library 迁 MomentLibrary
# .swift，BR73 改指 $LIBRARY（段锚不变）。
BR73=$(awk '/func bridgeRestoreFromSnapshot/,/var pickedImportName/' "$LIBALL")
FH73=$(awk '/pub fn library_hash/,/^    }/' "$FFI_RS")
TS73=$(awk '/func takeSnapshot/,/func snapshotZipMemoCount/' "$BTOOLSALL")
if echo "$AM73" | grep -q 'preHash: library.libraryHash()' \
   && echo "$AM73" | grep -q 'memoCount: Int' \
   && ! echo "$AM73" | grep -q 'library.memos.filter' \
   && echo "$TS73" | grep -q 'ro.validateBackup(' \
   && echo "$TS73" | grep -q 'parseValidateCount' \
   && echo "$BR73" | grep -q 'hash: libraryHash()' \
   && echo "$FH73" | grep -q 'store.library_hash()' \
   && ! echo "$FH73" | grep -q 'memo_hashes' \
   && has 'pub fn active_memo_hashes' "$STORAGE_RS" \
   && has 'deleted_at.is_none()' "$STORAGE_RS" \
   && has 'pub fn library_hash(&self)' "$STORAGE_RS"; then
  ok "SR75-3 哈希三方同源 + 计数四方同源（清单计数恒测自产 zip，镜像计数清零）"
else
  bad "SR75-3 哈希/计数同源链缺件"
fi
# SR75-4 回归景接线锁（缺陷二运行腿）：新景
# 描述符/步表/分发三点在位；武装门收口
# armGatedIds 集合单点（两景同入、availability
# 与受理层同消费、旧逐景硬编码清零）。
AG73=$(awk '/static let armGatedIds/,/\]/' "$BSCENALL")
if has 'case "snapshot_pending_window_restore"' "$BSCENALL" \
   && [ "$(grep -c 'snapshotPendingWindowRestoreSteps' "$BSCENALL")" -ge 2 ] \
   && echo "$AG73" | grep -q '"snapshot_restore_drill"' \
   && echo "$AG73" | grep -q '"snapshot_pending_window_restore"' \
   && has 'armGatedIds' "$BSCENALL" \
   && ! grep -q 'desc.id == "snapshot_restore_drill"' "$BSCENALL" \
   && ! grep -q 'sid == "snapshot_restore_drill"' "$BSCENALL"; then
  ok "SR75-4 回归景三点接线 + 武装门集合单点在位"
else
  bad "SR75-4 回归景接线/武装门漂移"
fi
# SR75-5 域测试在位锁（缺陷二构建期腿 +
# zip 域批）：storage 哈希域测试三条与导出
# 过滤测试（规范域的同源孪生）+ zip 收录域
# 测试三条（导出条目 ≡ 活篇域集合 / 恢复不
# 复活 / 附件全表普查锁）齐全——删测试或改
# 域定义即红。
if has 'library_hash_domain_tests' "$STORAGE_RS" \
   && has 'library_hash_excludes_pending_deleted' "$STORAGE_RS" \
   && has 'snapshot_minted_in_pending_window_restores_to_same_hash' "$STORAGE_RS" \
   && has 'export_excludes_pending_deleted_and_types_surface' "$STORAGE_RS" \
   && has 'snapshot_zip_domain_tests' "$STORAGE_RS" \
   && has 'export_zip_domain_equals_active_domain' "$STORAGE_RS" \
   && has 'snapshot_restore_never_revives_deleted_rows' "$STORAGE_RS" \
   && has 'export_attachments_cover_whole_table_by_design' "$STORAGE_RS"; then
  ok "SR75-5 storage 域测试三条 + 导出过滤 + zip 收录域测试三条在位"
else
  bad "SR75-5 域测试缺件"
fi
# SR75-6 已删态行回归景接线锁（zip 域批运行
# 腿）：新景描述符/步表/分发三点 + 武装门同
# 集 + zip 条目对账断言（zip_count_matches_
# manifest）与不复活断言在位；zip 计数回读
# 辅助（snapshotZipMemoCount）在工具层。
AG75=$(awk '/static let armGatedIds/,/\]/' "$BSCENALL")
if has 'case "snapshot_deleted_rows_restore"' "$BSCENALL" \
   && [ "$(grep -c 'snapshotDeletedRowsRestoreSteps' "$BSCENALL")" -ge 2 ] \
   && echo "$AG75" | grep -q '"snapshot_deleted_rows_restore"' \
   && has 'zip_count_matches' "$BSCENALL" \
   && has 'soft_deleted' "$BSCENALL" \
   && has 'snapshotZipMemoCount' "$BTOOLSALL"; then
  ok "SR75-6 已删态行回归景三点接线 + 武装门同集 + zip 对账断言在位"
else
  bad "SR75-6 回归景接线/对账断言漂移"
fi

echo

echo "[76] 日志两页打开性能根治（fix_diag_page_perf：格式化器单例 / 惰性行栈 / 呈现快照模型 / 拼装计数基线）"
# DP76-1 格式化器单点：DiagEntry 段内 Date-
# Formatter() 构造恰 2（只许在 dayFmt/timeFmt
# 两静态单例闭包内）+ 两单例声明各恰 1；行/
# 日键访问路径再无逐次新建。DiagLog 归档戳同
# 型收口：stampFormatter 单例恰 1 且 diagStamp
# 经它消费恰 1。
DE73=$(awk '/^struct DiagEntry/,/^struct DiagArchive/' "$DIAG")
if [ "$(echo "$DE73" | grep -c 'DateFormatter()')" = 2 ] \
   && [ "$(echo "$DE73" | grep -c 'static let dayFmt')" = 1 ] \
   && [ "$(echo "$DE73" | grep -c 'static let timeFmt')" = 1 ] \
   && [ "$(grep -c 'private static let stampFormatter' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'stampFormatter.string' "$DIAG")" = 1 ]; then
  ok "DP76-1 格式化器单例（DiagEntry 双单例 + DiagLog 戳单例，逐次新建清零）"
else
  bad "DP76-1 格式化器单点漂移（entry 构造=$(echo "$DE73" | grep -c 'DateFormatter()') stamp=$(grep -c 'private static let stampFormatter' "$DIAG")）"
fi
# DP76-2 惰性行栈：两页行容器各恰 1 处
# LazyVStack（诊断视图文件恰 2）——急切全量
# 行构建回潮即红。（计数面沿革：拆分 B4 后两
# 页同迁 MomentDiagView.swift，总数改自该文件
# 计；本组余取段亦随迁改指 $DIAG/$DIAGVIEW。）
DV73=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
DL73=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if [ "$(grep -c 'LazyVStack(alignment:' "$DIAGVIEW")" = 2 ] \
   && [ "$(echo "$DV73" | grep -c 'LazyVStack(alignment:')" = 1 ] \
   && [ "$(echo "$DL73" | grep -c 'LazyVStack(alignment:')" = 1 ]; then
  ok "DP76-2 两页行容器惰性化（LazyVStack 各 1、诊断视图文件恰 2）"
else
  bad "DP76-2 惰性行栈漂移（诊断视图文件=$(grep -c 'LazyVStack(alignment:' "$DIAGVIEW") 诊断页=$(echo "$DV73" | grep -c 'LazyVStack(alignment:') 视窗页=$(echo "$DL73" | grep -c 'LazyVStack(alignment:')）"
fi
# DP76-3 呈现快照模型：DiagView 不再直挂观察
# DiagLog（@ObservedObject 零残留）；快照存
# DiagUI 两 @Published 各恰 1；刷新单点
# refreshSnap 定义恰 1、调用面共 4（定义 +
# onAppear + 页内开关 + 自检动作）；卡面消费
# ui.todaySnap 共 3（过滤/基线行/刷新赋值）；
# 视窗页入参在导航时刻直读单例（新鲜度守恒）。
if ! echo "$DV73" | grep -q '@ObservedObject private var diag' \
   && [ "$(echo "$DV73" | grep -c '@Published var todaySnap')" = 1 ] \
   && [ "$(echo "$DV73" | grep -c '@Published var archSnap')" = 1 ] \
   && [ "$(echo "$DV73" | grep -c 'func refreshSnap()')" = 1 ] \
   && [ "$(echo "$DV73" | grep -c 'refreshSnap()')" = 4 ] \
   && [ "$(echo "$DV73" | grep -c 'ui.todaySnap')" = 3 ] \
   && [ "$(echo "$DV73" | grep -c 'entries: DiagLog.shared.today')" = 1 ]; then
  ok "DP76-3 诊断页快照模型（脱观察 + DiagUI 持快照 + 刷新单点 + 入参直读）"
else
  bad "DP76-3 快照模型漂移（refresh 面=$(echo "$DV73" | grep -c 'refreshSnap()') todaySnap 消费=$(echo "$DV73" | grep -c 'ui.todaySnap')）"
fi
# DP76-4 拼装计数基线：计数器声明恰 1、增点
# 恰 1（只在 line 拼装处）；两页自检面各暴露
# fmtCount 读数恰 1（全文件共 2）——桥侧开页
# 前后增量对账的机制前提。
# （计数面沿革：拆分 B4 后声明/增点随 DiagLog
# 迁 $DIAG、两页 fmtCount 读数随两页迁
# $DIAGVIEW，计数口径不变。）
if [ "$(grep -c 'static var lineFormatCount' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'lineFormatCount += 1' "$DIAG")" = 1 ] \
   && [ "$(grep -c '"fmtCount"' "$DIAGVIEW")" = 2 ]; then
  ok "DP76-4 拼装计数单点（声明/增点各 1、两页 fmtCount 读数齐）"
else
  bad "DP76-4 拼装计数漂移（增点=$(grep -c 'lineFormatCount += 1' "$DIAG") fmtCount=$(grep -c '"fmtCount"' "$DIAGVIEW")）"
fi
# DP76-5 打开基线行：两页 onAppear 各记恰 1
# 条 DIAGPERF open（时戳 + fmt 供桥侧对账）。
# （沿革：拆分 B4 后两行随两页迁 $DIAGVIEW。）
if [ "$(grep -c 'DIAGPERF open view=diag' "$DIAGVIEW")" = 1 ] \
   && [ "$(grep -c 'DIAGPERF open view=logpage' "$DIAGVIEW")" = 1 ]; then
  ok "DP76-5 两页打开基线行在位（diag/logpage 各 1）"
else
  bad "DP76-5 打开基线行缺失或重复"
fi

echo "[78] 安全区全面普查收口（fix_safearea_census：各面自答口径表 / 显式读数消费点普查 / ignoresSafeArea 点位普查 / 设备字面禁令 / 前提式底条形态锁）"
# SA78-1 顶距口径表（各面自答、用户裁定保
# 留分叉）：设置族内容框单点定义三值恰一
# （横 20 / 顶 81 / 底 40）且全仓调用点 9
# （三文件；沿革：拆分 B4 后诊断/视窗两面
# 的 2 调用随段迁 MomentDiagView.swift，
# 普查文件表扩至四文件、总量恒 9）；图片
# 页自持 126 三式恰一（判
# 定高两式 + 顶让一式，L-4 分叉）；共壳页
# 头与编辑页眉的 +7 各恰一（安全区相对自
# 答）。任一漂移即某面口径被改或新面绕过
# 单点，回普查表对账。
# （沿革：拆分 B7 后定义随令牌族迁 Moment
# Tokens.swift——SETDEF 改指 $TOKENS、调
# 用普查文件表扩至五文件、总量恒 9。）
# （沿革：拆分 B11 后设置族 5 调用随段迁
# MomentSettings.swift，普查文件表扩至六
# 文件、总量恒 9。）
SETDEF=$(awk '/func settingsContentFrame\(\)/{f=1} f{print} f&&/^    \}$/{exit}' "$TOKENS")
IMGPAGE=$(awk '/^struct ImagePageView/{f=1} f{print} f&&/^}$/{exit}' "$IPAGE")
CHROME=$(awk '/^struct ChromeView/{f=1} f{print} f&&/^}$/{exit}' "$SETALL")
EDHDR=$(awk '/^struct EditorHeaderView/{f=1} f{print} f&&/^}$/{exit}' "$EVIEWALL")
if [ "$(echo "$SETDEF" | grep -c 'padding(.top, 81)')" = 1 ] \
   && [ "$(echo "$SETDEF" | grep -c 'padding(.bottom, 40)')" = 1 ] \
   && [ "$(echo "$SETDEF" | grep -c 'padding(.horizontal, 20)')" = 1 ] \
   && [ "$(grep -h 'settingsContentFrame()' MomentApp.swift MomentSettings.swift MomentSettingsBackup.swift MomentSettingsWeather.swift MomentSettingsGestures.swift MomentSettingsLanguage.swift MomentBridgeSettings.swift MomentPermissions.swift MomentDiagView.swift MomentTokens.swift | grep -vc 'func settingsContentFrame')" = 9 ] \
   && [ "$(echo "$IMGPAGE" | grep -c 'geo.size.height - 126')" = 1 ] \
   && [ "$(echo "$IMGPAGE" | grep -c 's.height - 126')" = 1 ] \
   && [ "$(echo "$IMGPAGE" | grep -c 'padding(.top, 126)')" = 1 ] \
   && [ "$(echo "$CHROME" | grep -c 'padding(.top, 7)')" = 1 ] \
   && [ "$(echo "$EDHDR" | grep -c 'padding(.top, 7)')" = 1 ]; then
  ok "SA78-1 顶距口径表（设置框 81/40/20 单点 + 调用 9 / 图片页 126 三式 / 页头页眉 +7 各一）"
else
  bad "SA78-1 顶距口径漂移（set81=$(echo "$SETDEF" | grep -c 'padding(.top, 81)') calls=$(grep -h 'settingsContentFrame()' MomentApp.swift MomentSettings.swift MomentSettingsBackup.swift MomentSettingsWeather.swift MomentSettingsGestures.swift MomentSettingsLanguage.swift MomentBridgeSettings.swift MomentPermissions.swift MomentDiagView.swift MomentTokens.swift | grep -vc 'func settingsContentFrame') img126=$(echo "$IMGPAGE" | grep -c 'padding(.top, 126)') chrome7=$(echo "$CHROME" | grep -c 'padding(.top, 7)') edhdr7=$(echo "$EDHDR" | grep -c 'padding(.top, 7)'))"
fi
# SA78-2 显式读数消费点普查（守恒）：geo
# 底 inset 读点恰 10（ErrBadge/Diag 终端/
# bgSheet 外层/编辑量测写+onChange/备份确
# 认内+外/图片页判定+顶底让+onChange）；
# ui.safeBottom 写点恰 2（编辑量测单点两
# 写：onAppear 直写 + onChange 写；计数用
# 精确写式、排除同名 == 比较行）；Moment
# App 内顶 inset 读点为 0（顶读数唯一在引
# 擎、以容器视图运行时 inset 为源）。沿革：
# 拆分 B3 后图片页 3 读点随段迁 MomentImage
# Page.swift，底读改判 $SRC+$IPAGE 合计
# 恒 10（守恒总量不变）；顶读同口径合计
# 恒 0（段内基线恒 0、合计不改值）。沿革：
# 拆分 B4 后 ErrBadge 1 读点随段迁 $DIAG、
# Diag 终端 1 读点随段迁 $DIAGVIEW，底读
# 改判四文件合计恒 10；顶读同口径合计恒
# 0（两新文件段内基线恒 0）。沿革：拆分
# B11 后备份确认内+外 2 读点随段迁
# $SETVIEWS，底读改判五文件合计恒 10；
# 顶读同口径合计恒 0（段内基线恒 0）。
# 再沿革：拆分 B13 后 bgSheet 外层 1 读点
# 与编辑量测 2 读点、safeBottom 两写点随
# EditorView 迁 MomentEditorView.swift，
# 底读改判六文件合计恒 10、写点计数改指
# $EVIEW；顶读同口径合计恒 0（段内恒 0）。
if [ "$(( $(grep -c 'geo.safeAreaInsets.bottom' "$SRC") + $(grep -c 'geo.safeAreaInsets.bottom' "$SETALL") + $(grep -c 'geo.safeAreaInsets.bottom' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAG") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.bottom' "$EVIEWALL") ))" = 10 ] \
   && [ "$(grep -cE 'ui.safeBottom =($| sb)' "$EVIEWALL")" = 2 ] \
   && [ "$(( $(grep -c 'geo.safeAreaInsets.top' "$SRC") + $(grep -c 'geo.safeAreaInsets.top' "$SETALL") + $(grep -c 'geo.safeAreaInsets.top' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.top' "$DIAG") + $(grep -c 'geo.safeAreaInsets.top' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.top' "$EVIEWALL") ))" = 0 ] \
   && [ "$(grep -c 'view.safeAreaInsets.top' MomentStatusBarEngine.swift)" = 1 ]; then
  ok "SA78-2 显式读数消费点普查（底读 10 / safeBottom 写 2 单点 / 顶读仅引擎 1）"
else
  bad "SA78-2 读数消费点漂移（bottom=$(( $(grep -c 'geo.safeAreaInsets.bottom' "$SRC") + $(grep -c 'geo.safeAreaInsets.bottom' "$SETALL") + $(grep -c 'geo.safeAreaInsets.bottom' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAG") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.bottom' "$EVIEWALL") )) writes=$(grep -cE 'ui.safeBottom =($| sb)' "$EVIEWALL") top=$(( $(grep -c 'geo.safeAreaInsets.top' "$SRC") + $(grep -c 'geo.safeAreaInsets.top' "$SETALL") + $(grep -c 'geo.safeAreaInsets.top' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.top' "$DIAG") + $(grep -c 'geo.safeAreaInsets.top' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.top' "$EVIEWALL") )) eng=$(grep -c 'view.safeAreaInsets.top' MomentStatusBarEngine.swift))"
fi
# SA78-3 ignoresSafeArea 点位普查（守恒）：
# MomentApp 内裸式恰 6（选图 sheet ×5 独立
# 呈现语境 + 根段满幅 SB-17）、键盘式恰 1
# （编辑内容层键盘免疫）；开屏宿主裸式恰
# 1（垫层）+ container 式恰 1（画布）。新
# 增任何忽略点（尤其给某页根 ZStack 整体
# 忽略——会击穿 SA78-5 前提式底条）须先
# 登记普查表再改此锁。（B11 普查：设置段
# 内两式基线为 0、本锁「MomentApp 内」口
# 径不变，判外不随迁。）
# 沿革：拆分 B13 后选图 sheet ×4 裸式与键
# 盘式随 EditorView 迁 MomentEditorView
# .swift——裸式改判两文件合计恒 5、键盘式
# 计数改指 $EVIEW（「App 内」总量口径不变）。
# feat_bg_image_option（2026-11-30）：背景
# 图选图器为第 5 个选图 sheet 呈现（与头像
# 面同封装同点位形态）——裸式登记 5 → 6。
# 改判（2026-12-06，R52 复核）：0.9.125 附件条退役、
# 悬浮条恢复后，键盘免疫在三处各一——内容层
# （MomentEditorView，0.9.48 治 S3）、斜杠面板层
# （MomentEditorMenus slashPanel，position 定位浮层）、
# 悬浮条层（Menus mdBarLayer，底 padding 走 kbHeight）。
# 锁值 1 → 3，锁意图（每个键盘下的浮层各自免疫、
# 不允许整页根 ZStack 忽略）不变。
if [ "$(( $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$SRC") + $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$EVIEWALL") ))" = 6 ] \
   && [ "$(grep -c 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEWALL")" = 3 ] \
   && [ "$(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' MomentSplashHost.swift)" = 1 ] \
   && [ "$(grep -c 'ignoresSafeArea(.container, edges: .all)' MomentSplashHost.swift)" = 1 ]; then
  ok "SA78-3 ignoresSafeArea 点位普查（App 裸 6 + 键盘 1 / 开屏宿主裸 1 + container 1）"
else
  bad "SA78-3 ignoresSafeArea 点位漂移（app=$(( $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$SRC") + $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$EVIEWALL") )) kb=$(grep -c 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEWALL") host=$(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' MomentSplashHost.swift))"
fi
# SA78-4 设备字面禁令：布局中不许出现设
# 备 inset 形状的字面（底 34 / 顶 47 / 底
# 59 恒 0）——安全区一律运行时取值（既有
# 红线）；顶 59 恰 2 为登记例外（编辑 •••
# /导出面板的页眉几何和 7+46+6、安全区相
# 对空间内的设计常量、非设备读数，见普
# 查报告 §5）。（B11 普查：设置段内四式
# 基线为 0、顶 59 段内亦 0，本锁口径不
# 变，判外不随迁。）
# 沿革：拆分 B13 后顶 59 两例外随 Editor-
# HeaderView 迁 MomentEditorView.swift，
# 该计数改指 $EVIEW、三零腿改判两文件合计
# 恒 0（同行算术和式）。
if [ "$(( $(grep -c 'padding(.bottom, 34)' "$SRC") + $(grep -c 'padding(.bottom, 34)' "$EVIEWALL") ))" = 0 ] \
   && [ "$(( $(grep -c 'padding(.top, 47)' "$SRC") + $(grep -c 'padding(.top, 47)' "$EVIEWALL") ))" = 0 ] \
   && [ "$(( $(grep -c 'padding(.bottom, 59)' "$SRC") + $(grep -c 'padding(.bottom, 59)' "$EVIEWALL") ))" = 0 ] \
   && [ "$(grep -c 'padding(.top, 59)' "$EVIEWALL")" = 2 ]; then
  ok "SA78-4 设备字面禁令（底34/顶47/底59 恒 0、顶59 登记例外 2）"
else
  bad "SA78-4 设备字面漂移（b34=$(( $(grep -c 'padding(.bottom, 34)' "$SRC") + $(grep -c 'padding(.bottom, 34)' "$EVIEWALL") )) t47=$(( $(grep -c 'padding(.top, 47)' "$SRC") + $(grep -c 'padding(.top, 47)' "$EVIEWALL") )) b59=$(( $(grep -c 'padding(.bottom, 59)' "$SRC") + $(grep -c 'padding(.bottom, 59)' "$EVIEWALL") )) t59=$(grep -c 'padding(.top, 59)' "$EVIEWALL"))"
fi
# SA78-5 前提式底条形态锁：三条全宽底条
# （首页撤销条/备份 toast/看门狗浮条）以
# 「根 ZStack 底即 safe 底」为前提自答
# safe + 16——条内平 16 恰一且前提注记在
# 位；前提的另一半（承载 ZStack 不整体忽
# 略安全区）由 SA78-3 点位普查守恒。
UNDOSEG=$(awk '/var undoToast/{f=1} f{print} f&&/transition/{exit}' "$HOMEALL")
BTOASTSEG=$(awk '/if let toast = ui.toast/{f=1} f{print} f&&/if ui.confirmExport/{exit}' "$SETALL")
WDOGSEG=$(awk '/看门狗浮条（S8）：挂在开屏之上/{f=1} f{print} f&&/padding\(\.bottom, 16\)/{exit}' "$SRC")
if [ "$(echo "$UNDOSEG" | grep -c 'padding(.bottom, 16)')" = 1 ] \
   && [ "$(echo "$UNDOSEG" | grep -c '根 ZStack 底即')" = 1 ] \
   && [ "$(echo "$BTOASTSEG" | grep -c 'padding(.bottom, 16)')" = 1 ] \
   && [ "$(echo "$BTOASTSEG" | grep -c '根 ZStack 底即')" = 1 ] \
   && [ "$(echo "$WDOGSEG" | grep -c 'padding(.bottom, 16)')" = 1 ] \
   && [ "$(echo "$WDOGSEG" | grep -c '根 ZStack 底即 safe 底')" = 1 ]; then
  ok "SA78-5 前提式底条（撤销条/备份 toast/看门狗浮条：平 16 + 前提注记各一）"
else
  bad "SA78-5 前提式底条漂移（undo=$(echo "$UNDOSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$UNDOSEG" | grep -c '根 ZStack 底即') toast=$(echo "$BTOASTSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$BTOASTSEG" | grep -c '根 ZStack 底即') wdog=$(echo "$WDOGSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$WDOGSEG" | grep -c '根 ZStack 底即 safe 底'))"
fi

echo

echo "[77] 原生画廊批（fix_native_gallery_batch：添加缺口 / 卡内几何改判 / 图文卡接缝角，定案 audit_native_gallery_add.md §5 + fix_native_gallery_batch.md）"
# GA77-1 追加入口接线普查：GalleryBlockView 段
# 内——addEntryShown 呈现门（editing && !items.
# isEmpty、editing 单点派生自状态机谓词
# isCardEditing；2026-11-28 fix_card_edit_
# chrome_lifecycle 迁移、旧裸读 cardEditBlockId
# == block.id 与谓词逐值同义）、
# body 内 if addEntryShown 挂 addBar（格网下方
# 整宽操作条、最小高 44）、addBar 点按与空态瓦同一
# 对赋值（setter=true 全段恰 2 处：空态瓦 +
# addBar）、图瓦角位恒走 items.count；格网内图
# 瓦形入口（addTile/addTileShown/displayCount）
# 零残留——瓦形入口在偶数张时独占格网新行、
# 366 高占位形与空态骨架瓦同形、呈现为图卡下
# 方另起一张空卡（fix_gallery_skeleton_spawn
# 退役，沿革：本锁初版锁添加瓦形态、同日改判）。
# 沿革（fix_image_area_tap_matrix 改判）：
# 同一对赋值收口 MomentImageFace 的
# tapGalleryAddFace 单一入口——空态瓦与
# addBar 改经各自入口调用（tapGallery-
# EmptyFace / tapGalleryAddFace 各恰 1
# 处、段内 setter=true 归 0），赋值对本
# 体在新文件入口内恰 1 组；「两入口同路」
# 的意图由入口单点构造性成立、强于计数。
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
# GA77-2 消费链与场景：CardEditSheets 的 add
# 消费恰 1（applyGalleryAdd(blockId: bid）、场
# 景 gallery_add_append 在位且其构造器段内经
# 同路（putAttachment + applyGalleryAdd 本体 +
# notesGet 落盘回读）、矩阵 EDT-63 已登记。
# 沿革：拆分 B13 后 CardEditSheets 随编辑
# 器视图族迁 MomentEditorView.swift，消费
# 计数改指 $EVIEW（恰 1 不变）。
if [ "$(grep -c 'applyGalleryAdd(blockId: bid' "$EVIEWALL")" = 1 ] \
   && has 'gallery_add_append' "$UITESTALL" \
   && has 'UITestScenarioGalleryAddAppend' "$UITESTALL" \
   && has 'EDT-63' ../../../../docs/archive/selftest/plan_selftest_coverage.md; then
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
# GA77-3 卡内几何改判：MediaGeom 令牌恰一源
# （gap = 4）、gridGap 派生恰一处、36 内缩三
# 元式（? 0 : 36）全文件零残留——瓦对半分填
# 满卡宽的结构前提（GridItem.flexible 双列 +
# 行内零内缩由 S23-2 守恒）。
# （定义两腿沿革：拆分 B7 后 MediaGeom 随令牌
# 族迁 MomentTokens.swift，两腿改指 $TOKENS。）
# （消费腿沿革：拆分 B9 后 gridGap 消费点随
# GalleryBlockView 迁 MomentBlockViews
# .swift 改指 $BVIEWS；36 内缩零残留腿同扩
# $BVIEWS 合计恒 0，锁内容不变。）
if [ "$(grep -c 'enum MediaGeom' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'static let gap: CGFloat = 4' "$TOKENS")" = 1 ] \
   && [ "$(( $(grep -c '? 0 : 36' "$SRC") + $(grep -c '? 0 : 36' "$BVIEWSALL") ))" = 0 ] \
   && [ "$(grep -c 'gridGap: CGFloat { MediaGeom.gap }' "$BVIEWSALL")" = 1 ]; then
  ok "GA77-3 媒体几何单一令牌（MediaGeom.gap = 4）+ 36 内缩零残留"
else
  bad "GA77-3 媒体几何令牌/内缩残留漂移（MediaGeom=$(grep -c 'enum MediaGeom' "$TOKENS") 三元36=$(grep -c '? 0 : 36' "$SRC")）"
fi
# GA77-4 复合卡接缝角逐点位普查（S23-4 计数锁
# 的逐点位升级）：各复合卡段内 CornerRect 角位
# 多重集与期望恒等——图文卡（上下布局图区收
# 口容器单点 tl+tr ×1；左右布局只圆左角
# tl+bl ×3）、链接/音乐卡封面 + 骨架
# （tl+tr cardL ×2）、gallery tileCorners 四角
# 条件式全在位、首页图卡图区（tl+tr grid ×1）。
# 任一子面角位漂移（含接缝角误加圆角）即红；
# 期望写于本断言内、独立于被测代码（实测基线
# 2026-11-28 fix_native_gallery_batch 普查）。
# 沿革：2026-11-28 fix_imgtextcard_fill_
# corners 改判——图文卡三态（成图/加载/空态）
# 子面各写一份角值的形态退役、三态收口图区
# 容器单点，tl+tr 期望 ×3→×1；逐点位保护由
# 本普查与 [79] IT79 容器结构锁双持、不降。
# 沿革二：2026-11-28 fix_image_area_tap_
# matrix 改判——图文行四态（成图/加载/失败/
# 空）子面各写一份角值的形态同式退役、四
# 态收口图半容器单点（容器 clip tl+bl ×1 +
# 加载/失败占位 fill tl+bl ×1），tl+bl 期
# 望 ×3→×2；角位语义不变（贴左只圆左角、
# 交界直角），逐点位保护由本普查与 [85]
# TM85 行容器结构锁双持、不降。
# 沿革（拆分 B3）：视频族迁出后 CardBlock
# View 段尾锚由 InlinePlayerView 改
# ShareState（段内容与角位期望不变）。
# 沿革（拆分 B7）：令牌族迁出后 ImgText-
# BlockView 段尾锚由 enum MediaGeom 改
# extension MemoItem（段内容与角位期望
# 不变：迁出段内 CornerRect 调用恒零、
# 普查在案）。
# 沿革（拆分 B9）：三段随块视图余族迁
# MomentBlockViews.swift——段源改读
# $BVIEWS（ImgText 段尾锚 extension
# MemoItem 不在新文件、seg 抽至新文件尾，
# 段内容与角位期望不变）；首页封面 grid
# 角计数面留在 $SRC（ListView 段）另读。
# GA77-1 段源同批改读 $BVIEWS（锁内容不变）。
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
want_cb = Counter({
    "tl: Radius.cardL, tr: Radius.cardL": 2})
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
n_grid = len(re.findall(
    r"CornerRect\(\s*tl: Radius\.grid,"
    r"\s*tr: Radius\.grid\)", srctext))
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
  ok "GA77-4 接缝角逐点位（图文四面/链接音乐两面/gallery 四条件/首页图区）"
else
  bad "GA77-4 接缝角点位漂移（见上 GA77-4 行）"
fi

echo "[79] 图文卡满宽 + 图区单点（fix_imgtextcard_fill_corners：卡宽恒满栏 / 图区三态收口容器单点 / 占位改前景出面 / 高派生公式）"
# IT79 普查（ImgTextBlockView 段内，期望独立
# 写于本断言）：① 满宽单点——卡分支 VStack 的
# maxWidth 帧恰一处、图区容器定义恰一处、卡
# 宽量测通道（areaW）全段零残留（高度核查改
# 判：Layout 同步派生取代量测回写 + 首帧兜
# 底，见批报告沿革段）；② 接缝单点——图区容
# 器段内 CornerRect 恰 1 且为容器 clipShape、
# 卡分支旧 fit 量法（aspectRatio）零残留、占
# 位 .background 出面全段零残留；③ 高派生——
# HeightCappedLayout(cap: 468) 调用与
# min(nat.height, cap) 钳式、占位高 160 在
# 位。负对照见批报告。
# 沿革（拆分 B7）：令牌族迁出后段尾锚由
# enum MediaGeom 改 extension MemoItem、
# 图区尾锚由 struct HeightCappedLayout 同
# 改；高钳式本体（min(nat.height, cap)）
# 随 HeightCappedLayout 迁 MomentTokens
# .swift，该锁改读 $TOKENS。
# 沿革（拆分 B9）：ImgTextBlockView 随块视
# 图余族迁 MomentBlockViews.swift 且居文件
# 尾——段源改读 $BVIEWS（尾锚 extension
# MemoItem 不在新文件、seg/area 抽至新文件
# 尾，段内容与期望不变）。
IT79OUT=$(python3 - "$BVIEWSALL" "$TOKENS" <<'PYEOF'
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
if "HeightCappedLayout(cap: 468)" not in area:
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
# GL80-1 玻璃栈单点：Material 采样层全 App 恰 2 处
# （GlassCard 与 OverlayCard 两修饰器本体），三档
# 罩层只许经 GlassCard 的 control 三元分派消费。
# （取段沿革：拆分 B7 后 GlassCard/OverlayCard
# 与三档罩层令牌随令牌族迁 MomentTokens
# .swift——GCSEG/OCSEG 取段改指 $TOKENS、
# GL80-2 全腿改指 $TOKENS、GL80-3 定义零
# 残留腿同扩 $TOKENS；锁内容不变。）
GCSEG=$(awk '/^struct GlassCard/,/^struct CheckmarkGlyph/' "$TOKENS")
if [ "$(grep -rh 'fill(.ultraThinMaterial)' --include='*.swift' . | wc -l | tr -d ' ')" = 2 ] \
   && echo "$GCSEG" | grep -qF 'control ? T.glassControlTint' \
   && echo "$GCSEG" | grep -qF ': T.glassTint)'; then
  ok "GL80-1 玻璃栈单点（Material 恰 2 处 + GlassCard 三元分派罩层）"
else
  bad "GL80-1 玻璃栈单点漂移（material=$(grep -rh 'fill(.ultraThinMaterial)' --include='*.swift' . | wc -l | tr -d ' '))"
fi
# GL80-2 罩层值（用户 2026-11-28 透出再改判）：
# 三档统一目标透出 16%（废止初改判 50/40/45 分
# 档与 parity 26/10/16），按补偿式 t = 1 −
# 0.16/(1−m)（m 浅 0.60 / 暗 0.65）反推：浅
# 0.60、暗 ≈0.543，三档同值；合成透出 16% 在
# 面纱上限（40%/35%）内、无钳制。三代旧值 dynA
# 全串零残留：parity 补偿代（0.35/0.55、0.75/
# 0.88、0.60/0.83）、照抄代（0.74/0.86、0.90/
# 0.96）、初改判钳 0 代（0.0/0.0 三档）回潮任
# 一即红（照抄代回潮 = 合成 ≥0.92 读作实色）。
if grep -qF 'dynA(0xFFFFFF, 0.60, 0x202024, 0.543)' "$TOKENS" \
   && grep -qF 'dynA(0xFFFFFF, 0.60, 0x38383C, 0.543)' "$TOKENS" \
   && grep -qF 'dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.543)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.35, 0x202024, 0.55)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.75, 0x38383C, 0.88)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.83)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.74, 0x202024, 0.86)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.90, 0x38383C, 0.96)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.0, 0x202024, 0.0)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.0, 0x38383C, 0.0)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.0, 0x1C1C1E, 0.0)' "$TOKENS"; then
  ok "GL80-2 罩层再改判值三档在位（统一透出 16%、t 浅 0.60 / 暗 0.543）+ 三代旧值清零"
else
  bad "GL80-2 罩层值漂移（补偿式见 GlassCard 注释）"
fi
# GL80-3 浮层入栈：OverlayCard 本体含 Material +
# glassOverlayTint；旧实色令牌 overlayBg 定义与
# 消费零残留（沿革注释提及旧名不在此列）。
OCSEG=$(awk '/^struct OverlayCard/,/^extension View/' "$TOKENS")
if echo "$OCSEG" | grep -qF '.fill(.ultraThinMaterial)' \
   && echo "$OCSEG" | grep -qF 'T.glassOverlayTint' \
   && [ "$(grep -rh 'T\.overlayBg' --include='*.swift' . | wc -l | tr -d ' ')" = 0 ] \
   && ! grep -qF 'static var overlayBg' "$SRC" \
   && ! grep -qF 'static var overlayBg' "$TOKENS"; then
  ok "GL80-3 浮层入玻璃栈 + overlayBg 清零"
else
  bad "GL80-3 浮层形态漂移（OverlayCard 未入栈或 overlayBg 残留）"
fi
# GL80-4 手写玻璃填充清零：罩层令牌的消费点全 App
# 恰 GlassCard 三元 1 处；任何 .background/.fill 直
# 填罩层（无材质层的近似玻璃）零残留。
# 改判注（2026-12-03 导出重写）：计数模式加
# \b 词界——导出令牌的 UIColor 变体 glass-
# ControlTintUI（定义在令牌单源内、非消费）
# 与消费形同前缀，旧模式误计为消费；判据不
# 变（Color 本体消费恰一），模式精化防同名
# 前缀误伤。
if [ "$(grep -rh 'T\.glassControlTint\b' --include='*.swift' . | wc -l | tr -d ' ')" = 1 ] \
   && ! grep -rqF 'background(T.glassControlTint' --include='*.swift' . \
   && ! grep -rqF '.fill(T.glassTint)' --include='*.swift' .; then
  ok "GL80-4 手写罩层填充清零（消费单点 = GlassCard）"
else
  bad "GL80-4 手写罩层填充残留（glassControlTint 消费=$(grep -rh 'T\.glassControlTint\b' --include='*.swift' . | wc -l | tr -d ' '))"
fi

echo

echo "[81] 诊断归档日期卡片（feat_diag_archive_date_cards：一行一卡 + 右侧当日总计 Fmt.count 紧缩单点；组号沿革：本组原锁胶囊几何（fix_diag_archive_capsule），2026-11-29 用户改判日期卡片、同组改判续锁，与 Web §26 同步）"
# DC81-1 日期卡片形态（作用域 = DiagView 段）：
# ① 历史节后归档块走 VStack(spacing: 8) 纵列、
# 胶囊流 FlowLayout 在本段零残留；② 块内点入
# route = .archive(idx) 恰一、计数 Fmt.count(
# arch.entries.count) 恰一（与 route 同 idx 同
# arch——右侧计数与当日明细恒等为构造性成立）、
# 日期 Text(arch.stamp) 恰一；③ 卡面 glassCard
# (Radius.panelS) 恰一、内距 16/12 各恰一、胶囊
# 面 glassControl(Radius.pill) 与横距 18 在块内
# 零残留。
# DC81-2 格式器单点：Fmt 段内 static func count
# 恰一，式含阈值 10_000、整数式 (n * 10 + 500)
# / 1000、模板 "\(t / 10).\(t % 10)k"（空白归一
# 后判）；Fmt.count( 消费恰一（归档卡；拆分
# B4 后 Fmt 与 DiagView 分居两文件，改判两文
# 件合计恰一）。
# 边界值行为由 Web 同式 count_label 的 Rust 测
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
    if block.count("ui.route = .archive(idx)") != 1:
        problems.append("route .archive(idx) count != 1")
    if flat.count("Fmt.count(arch.entries.count)") != 1:
        problems.append("Fmt.count(arch.entries.count) != 1")
    if block.count("Text(arch.stamp)") != 1:
        problems.append("Text(arch.stamp) count != 1")
    if block.count(".glassCard(radius: Radius.panelS)") != 1:
        problems.append("glassCard panelS count != 1")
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
    fflat = re.sub(r"\s+", "", fseg)
    if "n<10_000" not in fflat:
        problems.append("Fmt.count threshold 10_000 missing")
    if "(n*10+500)/1000" not in fflat:
        problems.append("Fmt.count integer formula missing")
    if '"\\(t/10).\\(t%10)k"' not in fflat:
        problems.append("Fmt.count template missing")
if diag.count("Fmt.count(") + src.count("Fmt.count(") != 1:
    problems.append("Fmt.count( consumers != 1")
if problems:
    print("DC81 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("DC81 OK")
PYEOF
)
if [ "$DC81OUT" = "DC81 OK" ]; then
  ok "DC81 归档日期卡片纵列（一行一卡/右计数与明细同源）+ Fmt.count 紧缩单点（阈值/整数式/模板）"
else
  bad "DC81 归档日期卡片形态漂移（纵列/计数同源/格式器单点）：$DC81OUT"
fi

echo "[82] 桥最近调用一卡式（refactor_bridge_calls_one_card：整卡包全部记录 + 卡内裸行平铺 + 与诊断页当天日志卡同式内滚 + BC82-4 滚动指示器隐藏 + BC82-6 指示器贴卡右内缘结构 + BC82-5 当天卡滚动指示器隐藏 + BC82-7 当天卡指示器贴卡右内缘结构；沿革：本组原锁独立小卡卡片式（fix_bridge_recent_calls_cards）与量测派生高度（fix_bridge_calls_safearea），用户 2026-11-29 改判后整组改判）"
# BC82-1 一卡构造（作用域 = MomentBridgeSettings
# 最近调用块：标题键 → settingsContentFrame）：①
# 整卡 .glassCard(Radius.panel) 恰一处且块内
# glassCard 总数恰一（无第二张面）；② 卡内普通
# 内滚 ScrollView 恰一处 + LazyVStack 恰一处
# （当天卡同式：只建可见行）；③ 高上限走
# .frame(maxHeight:) + 限高令牌引用恰一处，字
# 面式（空白归一 UIScreen.main.bounds.height
# *0.52）块内零残留、块内无写死固定高。
# BC82-2 裸行与数据锚：① 行胶囊面 glassCard
# (Radius.panelS) 块内零残留（行无自有面、平
# 铺卡内）；② 数据面锚不变（ForEach(bridge.
# recentCalls) / 空态 bridge.no_calls 各一）。
# BC82-3 空态居中（fix_bridge_nocalls_center 口
# 径不变、随新结构入卡）：no_calls 文案锚后窗
# 口内满宽帧 + 文本居中构造在位；改回左排恰红。
# BC82-4 滚动指示器隐藏（用户 2026-11-29 截
# 图指认，fix_bridge_calls_hide_scrollbar）：
# 块内内滚带 .scrollIndicators(.hidden, axes:
# .vertical) 恰一（空白归一全串锁）；摘除或改
# 轴恰红。只锁本卡，页级外滚与诊断当天卡不在
# 本组作用域。
# BC82-6 指示器贴卡右内缘结构（用户 2026-11-29
# 补充裁定）：旧构造 ScrollView 被外层横向
# padding 16 内缩，指示器悬在内容上方、离卡右
# 缘尚有 padding 距离——改为 ScrollView 横向
# 贴满卡内宽、横向留白内移由内容栈承担：以
# .scrollIndicators 为界分块两段查——界前（内
# 容栈）.padding(.horizontal, 16) 恰一、界后
# （ScrollView 外链）.padding(.horizontal 零
# 残留且 .padding(.vertical, 14) 恰一（纵向口
# 径不变）；行视觉位置与改前逐值恒等（左右
# inset 和 = 原外层横向 padding）。还原任一
# 腿恰红。
# 同源对锁：DiagView 当天卡段字面式零残留 +
# 令牌引用恰一处、令牌定义在限高文件恰一处。
# BC82-5 诊断当天卡滚动指示器隐藏（同症同
# 修：桥页最近调用卡隐藏滚动条的同式构造普
# 查发现，当天卡同为普通内滚 + 同一限高令
# 牌）：DiagView 段内 .scrollIndicators(
# .hidden, axes: .vertical) 空白归一全串恰
# 一；摘除或改轴恰红。同段全串恰一即锁页级
# 外滚不得擅自带此声明。
# BC82-7 当天卡指示器贴卡右内缘结构（用户
# 2026-11-29 补充裁定，与桥卡 BC82-6 同式）：
# 旧构造 ScrollView 被外层 .padding(12) 全向
# 内缩，指示器悬压内容——改横向贴满卡内宽、
# 横向留白内移由内容栈承担：以当天卡
# LazyVStack → .scrollIndicators 为头窗查
# .padding(.horizontal, 12) 恰一；以
# .scrollIndicators 后 600 字为尾窗查横向/
# 全向 padding 零残留 + .padding(.vertical,
# 12) 恰一（纵向口径不变）；行视觉位置与改
# 前逐值恒等（左右 inset 和 = 原外层 padding
# 横向分量 12）。还原任一腿恰红。
# （对锁取段沿革：拆分 B4 后 DiagView 迁
# MomentDiagView.swift，第二入参改指 $DIAGVIEW，
# BC82-5/7 当天卡段同自该文件取段、锁内容不变。）
BC82OUT=$(python3 - "$BSET" "$DIAGVIEW" "$CAPF" <<'PYEOF'
import re, sys
bset = open(sys.argv[1], encoding="utf-8").read()
src = open(sys.argv[2], encoding="utf-8").read()
capf = open(sys.argv[3], encoding="utf-8").read()
problems = []
a = bset.find('Lang.t("bridge.recent_calls")')
b = bset.find(".settingsContentFrame()", a)
block = bset[a:b] if a >= 0 and b > a else ""
if not block:
    problems.append("recent-calls block missing")
else:
    if block.count("ScrollView {") != 1:
        problems.append("inner ScrollView != 1")
    if block.count("LazyVStack") != 1:
        problems.append("LazyVStack != 1")
    if block.count("CappedScrollMetrics.cardListCap") != 1:
        problems.append("cap token reference != 1")
    if ".frame(maxHeight:" not in block:
        problems.append("maxHeight cap frame missing")
    flat = re.sub(r"\s+", "", block)
    if flat.count(".scrollIndicators(.hidden,axes:.vertical)") != 1:
        problems.append("scroll indicators hidden(vertical) != 1")
    si = block.find(".scrollIndicators(")
    headf = re.sub(r"\s+", "", block[:si]) if si >= 0 else ""
    tailf = re.sub(r"\s+", "", block[si:]) if si >= 0 else ""
    if headf.count(".padding(.horizontal,16)") != 1:
        problems.append("content-stack horizontal inset inside ScrollView != 1")
    if ".padding(.horizontal" in tailf:
        problems.append("outer horizontal padding residue on ScrollView chain")
    if tailf.count(".padding(.vertical,14)") != 1:
        problems.append("outer vertical padding 14 != 1")
    if flat.count("UIScreen.main.bounds.height*0.52") != 0:
        problems.append("height formula residue in block")
    if ".frame(height:" in block:
        problems.append("fixed height frame in block")
    da = src.find("struct DiagView")
    db = src.find("struct DiagLogPage", da)
    dseg = src[da:db] if da >= 0 and db > da else ""
    dflat = re.sub(r"\s+", "", dseg)
    if dflat.count("UIScreen.main.bounds.height*0.52") != 0:
        problems.append("Diag log card formula residue")
    if dseg.count("CappedScrollMetrics.cardListCap") != 1:
        problems.append("Diag cap token count != 1")
    if dflat.count(".scrollIndicators(.hidden,axes:.vertical)") != 1:
        problems.append("Diag today-card scroll indicators hidden(vertical) != 1")
    dsi = dseg.find(".scrollIndicators(")
    dlz = dseg.find("LazyVStack")
    dheadf = re.sub(r"\s+", "", dseg[dlz:dsi]) \
        if dlz >= 0 and dsi > dlz else ""
    dtailf = re.sub(r"\s+", "", dseg[dsi:dsi + 600]) \
        if dsi >= 0 else ""
    if dheadf.count(".padding(.horizontal,12)") != 1:
        problems.append("Diag today-card content-stack horizontal inset != 1")
    if ".padding(.horizontal" in dtailf \
            or ".padding(12)" in dtailf:
        problems.append("Diag today-card outer horizontal/all padding residue")
    if dtailf.count(".padding(.vertical,12)") != 1:
        problems.append("Diag today-card outer vertical padding 12 != 1")
    cflat = re.sub(r"\s+", "", capf)
    if cflat.count("UIScreen.main.bounds.height*0.52") != 1:
        problems.append("cap formula definition count != 1")
    if block.count(".glassCard(radius: Radius.panel)") != 1:
        problems.append("single-card glassCard(panel) != 1")
    if block.count(".glassCard(") != 1:
        problems.append("glassCard total in block != 1")
    if block.count(".glassCard(radius: Radius.panelS)") != 0:
        problems.append("capsule row face residue")
    if block.count("ForEach(bridge.recentCalls)") != 1:
        problems.append("ForEach(bridge.recentCalls) count != 1")
    if block.count('Lang.t("bridge.no_calls")') != 1:
        problems.append("empty-state no_calls count != 1")
    ni = block.find('Lang.t("bridge.no_calls")')
    nwin = re.sub(r"\s+", "", block[ni:ni + 350]) \
        if ni >= 0 else ""
    if "multilineTextAlignment(.center)" not in nwin \
            or ".frame(maxWidth:.infinity)" not in nwin:
        problems.append("empty-state no_calls not centered")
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
# IX83-1 保留语义（机制级）：ImageLoader 段内
# 清图赋值零残留——reload 期已发布图保留至
# deliver 替换；缓存直达行（IMG reload cache）
# 与探针调用在位。负对照：reload 分支回填清
# 图行即红本条。拆分 B6 沿革：取段源随
# ImageLoader 迁 $MDEC 改指（段界锚不变）。
# 探针演进改判（fix_img_skeleton_audit）：
# 直达探针字面随单点迁 probeImage（两层探
# 针，见 [84] 改判注），在位不变量不变。
IXSEG=$(sed -n '/^final class ImageLoader/,/^\/\/\/ 自检读面用图主色调/p' "$MDECALL")
if [ "$(printf '%s' "$IXSEG" | grep -c 'image = nil')" = 0 ] \
   && printf '%s' "$IXSEG" | grep -qF 'MediaDecode.probeImage(' \
   && printf '%s' "$IXSEG" | grep -qF 'IMG reload cache'; then
  ok "IX83-1 换图保留（loader 段清图 0 + 缓存直达探针/Diag 行在位）"
else
  bad "IX83-1 换图保留漂移（清图=$(printf '%s' "$IXSEG" | grep -c 'image = nil') 探针=$(printf '%s' "$IXSEG" | grep -cF 'MediaDecode.probeImage(')）"
fi
# IX83-2 预热单点：putAttachment 成功路恰一处
# prime 调用 + MediaDecode 内 prime/cachedImage
# 定义各一 + prime 的 SVG 跳过守卫在位。拆分
# B6 沿革：定义面与 IXPRIME 取段随媒体解码
# 族迁 $MDEC 改指；写入侧 prime 调用点仍在
# $SRC（Library 段）不动。
# 拆分 B12 沿革：写入侧 prime 调用点随
# Library 段迁 MomentLibrary.swift，该计数
# 腿改指 $LIBRARY（恰 1 不变）。
IXPRIME=$(awk '/static func prime\(fileId/,/^    }$/' "$MDECALL")
if [ "$(grep -cF 'MediaDecode.prime(fileId: id, data: data)' "$LIBALL")" = 1 ] \
   && [ "$(grep -cF 'static func prime(fileId:' "$MDECALL")" = 1 ] \
   && [ "$(grep -cF 'static func cachedImage(' "$MDECALL")" = 1 ] \
   && printf '%s' "$IXPRIME" | grep -qF 'isSvgData(data)'; then
  ok "IX83-2 加图预热单点（写入侧 prime 恰一 + 定义/SVG 守卫在位）"
else
  bad "IX83-2 预热单点漂移（调用=$(grep -cF 'MediaDecode.prime(fileId: id, data: data)' "$SRC") 定义=$(grep -cF 'static func prime(fileId:' "$MDECALL")）"
fi
# IX83-3 像素换面单点：交叉淡化全文件恰一处且
# 在 AnimImageView 段内（块内图面唯一承载）+
# 时长 0.2 与既有 easeInOut 一族同值。拆分
# B6 沿革：取段源与全文件计数随 AnimImage-
# View 迁 $MDEC 改指（恰 1 不变）。
IXANIM=$(sed -n '/^struct AnimImageView/,/^final class/p' "$MDECALL")
if [ "$(grep -cF 'transitionCrossDissolve' "$MDECALL")" = 1 ] \
   && printf '%s' "$IXANIM" | grep -qF 'transitionCrossDissolve' \
   && printf '%s' "$IXANIM" | grep -qF 'duration: 0.2'; then
  ok "IX83-3 像素交叉淡化单点（AnimImageView 内恰一 + 0.2）"
else
  bad "IX83-3 交叉淡化漂移（全文件=$(grep -cF 'transitionCrossDissolve' "$MDECALL")）"
fi
# IX83-4 几何换面动画三面：ItemImageView 与
# ImageBlockView 各有 swapID 键 + .animation
# 挂接、ImgTextBlockView 图区以图身份为键挂接
# ——高随图比的三面落图不跳变；定高面不在此列。
# （取段沿革：拆分 B9 后 ImgTextBlockView 随
# 块视图余族迁 MomentBlockViews.swift 且居
# 文件尾，IXIT 改自 $BVIEWS 取段至文件尾，
# 锁内容不变。）
# IX 取段沿革：拆分 B16 后 ItemImageView/
# ImageBlockView 随段 8 迁 $IMGV，两取段
# 改指（段界锚不变）。
IXITEM=$(sed -n '/^struct ItemImageView/,/^struct [A-Z]/p' "$IMGVALL")
IXBLOCK=$(sed -n '/^struct ImageBlockView/,/^struct [A-Z]/p' "$IMGVALL")
IXIT=$(sed -n '/^struct ImgTextBlockView/,/^struct [A-Z]/p' "$BVIEWSALL")
if [ "$(grep -cF 'private var swapID' "$IMGVALL")" = 2 ] \
   && printf '%s' "$IXITEM" | grep -qF 'value: swapID' \
   && printf '%s' "$IXBLOCK" | grep -qF 'value: swapID' \
   && printf '%s' "$IXIT" | grep -qF '.map(ObjectIdentifier.init)'; then
  ok "IX83-4 几何换面动画三面（swapID ×2 + 图文图区身份键）"
else
  bad "IX83-4 换面动画漂移（swapID=$(grep -cF 'private var swapID' "$SRC")）"
fi
# IX83-5 占位令牌（沿革：初版锁 T.fillSubtle
# 在位——fix_card_skeleton_face_color 改判占
# 位面引卡面变量后随迁：占位支引 T.contentBg、
# fillSubtle 段内退场、旧散写值仍零残留；占位
# 面全域单点锁见 [89] SK89）。
if printf '%s' "$IXITEM" | grep -qF '.fill(T.contentBg)' \
   && [ "$(printf '%s' "$IXITEM" | grep -cF '.fill(T.fillSubtle)')" = 0 ] \
   && [ "$(printf '%s' "$IXITEM" | grep -cF 'Color.secondary.opacity(0.15)')" = 0 ]; then
  ok "IX83-5 占位面令牌（卡面变量 contentBg 在位 + fillSubtle/散写清零）"
else
  bad "IX83-5 占位面漂移（contentBg=$(printf '%s' "$IXITEM" | grep -cF '.fill(T.contentBg)') fillSubtle=$(printf '%s' "$IXITEM" | grep -cF '.fill(T.fillSubtle)') 散写=$(printf '%s' "$IXITEM" | grep -cF 'Color.secondary.opacity(0.15)')）"
fi


echo "[84] 图片重进骨架闪根治（fix_image_card_skeleton_flash：解码缓存同步探查直达 / SVG 光栅回存 / 注册面 viaCache 机制键 + EDT-62 场景；组号沿革：本线自带 [82] SF82，0.9.70 合并时 BC82/IX83 先到、本组改号 [84] SF84）"
# SF84-1/2/3 派生普查（python 计点为零、不入
# [73] 棘轮存量，同 [81] 组纪律）：管线三件——
# ① MediaDecode 同步探查（只查缓存、无解码/
# 取字节）+ 回存在位；② ImageLoader.load 内
# 探查点先于两条异步派发（全局队列取字节 /
# URLSession）；③ publish 的 SVG 支回存恰一
# 处且在光栅调用之后。拆分 B6 沿革：管线
# 三件随媒体解码族迁 $MDEC，python 入参改
# 指（段锚与计数口径不变）。探针演进改判
# （fix_img_skeleton_audit）：同步探查单点
# 自 cachedImage 迁 probeImage（两层纯读：
# 会话驻留 + 共享缓存），cachedImage 降薄
# 包装、loader 咨询点随迁——①的纯度判据与
# ②的探查调用字面随单点迁移，机制不变量
# （同步纯读先于异步派发）逐字不变。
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
    # 装（prefetch/场景的既有咨询面逐字不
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
# SF84-4 注册面与场景：viaCache 键三面在位
# （item/block/imgtext）+ image.imgtext 面新
# 设 + EDT-62 场景登记。
# （普查源沿革：拆分 B9 后 image.imgtext 面
# 随 ImgTextBlockView 迁 MomentBlockViews
# .swift，普查源扩为 $SRC+$BVIEWS 拼接，
# 计数期望不变。）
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
if "image_reentry_cache_direct" not in uit:
    problems.append("scenario not registered")
if "UITestScenarioImageReentry" not in uit:
    problems.append("scenario impl missing")
if problems:
    print("SF84-4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SF84-4 OK")
PYEOF
)
if [ "$SF84BOUT" = "SF84-4 OK" ]; then
  ok "SF84-4 注册面 viaCache 三面 + image.imgtext 面 + EDT-62 场景登记"
else
  bad "SF84-4 注册面/场景漂移：$SF84BOUT"
fi

echo "[85] 图区点按矩阵根治（fix_image_area_tap_matrix + fix_image_edit_gate_uniform：图面命中/分流收口共享构件单点 + 添加门禁全图面统一 + 四态共用 + 分支自带手势零残留 + EDT-65 点按矩阵场景）"
# TM85 普查（python 计点为零、不入 [73] 棘轮
# 存量，同 [81]/[84] 组纪律）：① 共享构件单
# 点——MomentImageFace.swift 内分流纯函数
# resolve、命中修饰器 ImageFaceHit（content-
# Shape 与 onTapGesture 全文件各恰 1、只在
# 修饰器体内）、六面入口各恰 1 定义、点按留
# 痕单点；② 各面根调用点——主文件 .image-
# FaceHit( 恰 7 且按 struct 归属 {ImageBlock-
# View 1, ImgTextBlockView 2, GalleryBlock-
# View 3, AttachmentBlockView 1}；③ 零残留
# ——各面段内自带 .onTapGesture 计数恒等旧
# 非图面手势存量 {ImageBlockView 0, ImgText-
# BlockView 1（textLabel）, GalleryBlockView
# 1（删项角标）, AttachmentBlockView 1（文
# 件行）}、replaceImageBlockId 直赋在主文件
# 恒 0（收口新文件入口恰 2）、旧图文行本地
# 分流 tapImageArea 恒 0；④ 场景与驱动同
# 体——EDT-65 场景 24 腿 + blockRow 四图面
# 动作登记。负对照：摘修饰器 contentShape
# → TM85-1 红；任一面恢复自带 onTapGesture
# → TM85-3 红（见批报告）。
# fix_image_edit_gate_uniform 沿革（用户
# 2026-11-29 改判）：添加/更新图片统一门禁
# ——resolve 二谓词体形锁（.picker 恒只在卡
# 编辑支、非编辑支恒 hasSource ? .page :
# .none、旧例外谓词 emptyOpensPicker 零残
# 留）；场景 image_empty_normal 改判 .none
# （图块常态空态直达选图器的旧例外腿退役、
# 其余 23 腿逐值不变）；空态文案统一锁（原
# 生三面非编辑态只引新键 media.edit_add_
# hint、旧引导键 add_image_hint/gallery_
# add_hint 在原生与 Web 消费面零残留、五包
# 语言键新键在位旧键已删）。负对照：resolve
# 非编辑支改回任一 picker 路径 → 体形锁红；
# 任一面文案改回旧键 → 文案锁红（见批报告）。
# 段界锚沿革（拆分 B7）：令牌族迁出后 ImgText-
# BlockView 段尾锚由 struct HeightCappedLayout
# 改 extension MemoItem（段内计数期望不变：
# 迁出段内 imageFaceHit/onTapGesture 恒零）。
# 沿革（拆分 B9）：块视图余族迁 MomentBlock-
# Views.swift——普查源扩为 $SRC+$BVIEWS 拼
# 接（四面段归属与全文件计数期望不变；
# ImgText 段尾锚 extension MemoItem 在拼接
# 序中位于段前、seg 抽至拼接尾 = 段本体）。
# 沿革（拆分 B13）：编辑器视图族迁 Moment-
# EditorView.swift——普查源再扩 $SRC+
# $BVIEWS+$EVIEW 拼接；ImgText 段尾锚随之
# 改判 $EVIEW 首声明 struct CardEditSheets
# （段本体口径不变：锚前仅新文件头注释与
# import 行、计数模式恒零）。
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
if src.count(".imageFaceHit(") != 7:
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
if uit.count("out.append(leg(") != 24:
    bad.append(f"matrix legs x{uit.count('out.append(leg(')} != 24")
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
# 旧形态只有图标、无文案，本锁与构成普查同
# 盲；fix_image_empty_state_overlap 补齐行
# 形态文案后改判四面，计数机制不变。
import os, json as _json
if src.count("media.edit_add_hint") != 4:
    bad.append(f"src edit_add_hint x{src.count('media.edit_add_hint')} != 4")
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
# TM85-4 构建接线：新文件全遍登记（34 遍次
# 级输入 + 自有 primary 遍 = 35）+ image-
# face.o 恰 2（自有遍产出 + 主链接行）。沿
# 革：fix_bridge_calls_safearea 增 capped-
# scroll primary 遍后全文件计数 35 → 36；
# refactor_godfile_split 第一步增 weather
# primary 遍后 36 → 37（各计数锁同批改判）。
if [ "$(grep -c 'MomentImageFace.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'imageface.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentImageFace.swift"' "$SH"; then
  ok "TM85-4 图面文件构建接线（69 遍 + imageface.o ×2 + primary 在位）"
else
  bad "TM85-4 构建接线漂移（Face=$(grep -c 'MomentImageFace.swift' "$SH") o=$(grep -c 'imageface.o' "$SH")）"
fi

echo "[86] 卡编辑态蓝框三轴（fix_card_edit_chrome_lifecycle，0.9.71 组版改号：同心派生单点 / 出现谓词单点 / 退出接线全集 + EDT-66 场景；拾起框 LiftFrame 逐字不动、本组只断言其在位）"
# CE86-1/2 几何与谓词单点（python 计点）：EditStroke
# 同心派生在位、手写半径表零残留；isCardEditing 谓
# 词单点、消费面裸读 cardEditBlockId == block.id
# 零残留；进入经 cardMenuEditAction → enterCardEdit
# 单点（含 musicCard 即时分支）。0.9.71 组版改判：
# 谓词普查面扩为双文件（主文件 + MomentImageFace）
# ——点按矩阵线把三处旧手势消费点收口 Face 入口、
# Face 五处读面（四 resolve + logFaceTap）组版时
# 同步改走谓词，裸读零残留与消费计数按双文件合
# 计判（GA77/TM85 双文件普查同式），锁面只宽不窄。
# 沿革（拆分 B7）：EditStroke/LiftFrame 本体随
# 令牌族迁 MomentTokens.swift——四读面（定
# 义/同心派生式/offset 令牌/LiftFrame 体）
# 改读 $TOKENS，谓词与消费面仍在 $SRC/$FACE
# 不变。
# 沿革（拆分 B9）：块视图余族迁 MomentBlock-
# Views.swift——谓词消费面普查源扩为
# $SRC+$BVIEWS 拼接（消费计数与零残留期望
# 不变，锁面只宽不窄）。
# 沿革（拆分 B13）：编辑器视图族迁 Moment-
# EditorView.swift——CE86 普查源再扩
# $SRC+$BVIEWS+$EVIEW 拼接、CE86B 普查源
# 扩 $SRC+$EVIEW 拼接（BlockRow 描边/谓
# 词消费/cardMenuEditAction 与退出接线全
# 集随段同迁；计数与零残留期望不变）。
# 沿革（拆分 B14）：编辑器模型层迁 Moment-
# EditorModel.swift——CE86 普查源再扩
# +$EMODEL 拼接、CE86B 普查源扩 +$EMODEL
# 拼接（谓词本体 isCardEditing/enterCardEdit
# 与 noteRowTap/退出接线随 EditorModel 同
# 迁；计数与零残留期望不变）。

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
if "EditStroke(faceRadius: editStrokeFaceRadius)" not in src:
    problems.append("overlay does not use EditStroke")
if "editRadius: CGFloat {" in src:
    problems.append("handwritten radius table residue")
if "Radius.cardL) : Radius.cardS" in src:
    problems.append("handwritten radius ternary residue")
if "if let r = liftFaceRadius { return r }" not in src:
    problems.append("face radius does not reuse lift table")
if "glassCard(radius: Radius.lift(face: faceRadius))" not in tok:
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
# CE86-3/4 退出接线全集与场景/Web：行点按汇聚
# （手势 + 驱动面同体）、容器 tap、菜单 scrim、
# Esc、完成胶囊、删除收口、编辑行禁拖；注册面
# 回读键 + EDT-66 双场景 + Web CSS 同式规则。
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
if "!editor.isCardEditing(block.id)" not in src:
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
if "card_edit_chrome_gallery" not in uit:
    problems.append("EDT-66 gallery scenario missing")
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
# SK89 普查口径：编辑器卡面 = ContentCard →
# T.contentBg；首页卡面 = GlassCard 合成（面纱
# + T.glassTint）。占位面须随所在卡面同源：
# 编辑器各面引 T.contentBg、首页封面占位走
# ItemImageView.glassFace 同合成支。判外面不
# 入锁：MdImageView（MD 行内嵌图、非卡类块）
# 的 fillSubtle 为全文件唯一保留点、骨架文字
# 线条（字形占位）保留 T.borderSoft。补普查
# （fix_image_card_face_delta）：单图块空态
# 面为修饰器形态、不以 fill 呈现，初版未入
# 普查而独走玻璃合成——SK89-7 补入并锁实色。
# 沿革（拆分 B3）：VideoBlockView 迁
# MomentVideoViews.swift 后，普查源扩为
# $SRC+$VIDEO 拼接（类型定义全仓唯一、
# body 提取与全文本计数口径不变）。
# 沿革（拆分 B7）：GlassCard/GlassComposite
# Face 本体随令牌族迁 MomentTokens.swift，
# 普查源再扩 $TOKENS（三文件拼接；段内
# 负面字面贡献恒零、计数口径不变）。
# 沿革（拆分 B8）：MdImageView 随 Md 族迁
# MomentMdViews.swift，普查源再扩 $MDVIEWS
# （四文件拼接；body 提取与全文本计数口径
# 不变，fillSubtle 单点随段同迁）。
# 沿革（拆分 B9）：块视图余族迁 MomentBlock-
# Views.swift，普查源再扩 $BVIEWS（五文件拼
# 接；body 提取与全文本计数口径不变）。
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
        and "control ? T.glassControlTint" in face
        and ": T.glassTint)" in face
        and gc.count("GlassCompositeFace(") == 1):
    problems.append("SK89-1 glass composite single point")
if src.count("glassFace: true") != 2:
    problems.append("SK89-1 home cover call sites glassFace")
it = body("ImgTextBlockView")
if not (it.count(".fill(T.contentBg)") == 3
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
if not (vid.count(".fill(T.contentBg)") == 3
        and ".fill(T.borderSoft)" not in vid):
    problems.append("SK89-4 VideoBlockView faces")
card = body("CardBlockView")
# 沿革：borderSoft 恰 3（三条骨架字形线）→ 恰 4
# （+ 骨架封面接缝分割线，fix_card_zone_divider
# 改判：封面底缘恒挂发丝线、与三线同令牌，接缝
# 线在位由 [90] DV90 另锁）。
if not (card.count(".fill(T.contentBg)") == 1
        and card.count(".background(T.contentBg)") == 1
        and card.count(".fill(T.borderSoft)") == 4):
    problems.append("SK89-5 CardBlockView faces/lines")
md = body("MdImageView")
if not (src.count(".fill(T.fillSubtle)") == 1
        and md.count(".fill(T.fillSubtle)") == 1
        and src.count(".fill(T.pressBg)") == 0
        and "fillSubtle2" not in src):
    problems.append("SK89-6 scattered gray residue")
# SK89-7（fix_image_card_face_delta 补普查）：
# 单图块空态面是修饰器形态（contentCard /
# glassCard）、不以 fill 呈现，初版 fill 形
# 态普查未见、本面独走 glassCard 玻璃合成
# 与同篇诸卡色差（用户实报）。现锁：段内
# contentCard(cardL) 恰一、glassCard 零残
# 留——编辑器块面玻璃合成仅许 LiftFrame /
# 首页 / 设置族等判外面，本段不在其列。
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
# CS88-1 令牌单点：限高文件内上限定义恰一
# （static var cardListCap）；两消费面的令牌
# 引用与字面式零残留由 BC82 对锁、本组不重复。
# CS88-2 退役零残留：量测组件（内滚构件/量测
# 回写面）在限高文件与桥页均零残留；桥页三态
# 面（页滚动代理/调用段锚/滚至调用区动作/三
# 态回读键/布局留痕行）零残留；场景三态步与
# 三断言名在自检文件零残留。
# CS88-3 构建接线（不变）：限高文件 37 遍
# （次级输入 + 自有 primary 遍）+ capped_
# scroll.o 恰 2 + primary 在位（文件计数沿
# 革见 TM85-4 注；拆分第一步后基数 37）。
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
if [ "$CS88OUT" = "CS88 OK" ] \
   && [ "$(grep -c 'MomentCappedScroll.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'capped_scroll.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentCappedScroll.swift"' "$SH"; then
  ok "CS88-1/2/3 限高令牌单点（定义恰一）+ 量测组件/三态面退役零残留（限高文件/桥页/场景）+ 构建接线 69 遍（组版 0.9.74 对账：单卡改判语义 + 文字大小线文件登记 37→38 合流；拆分 B2 增 export 遍 38→39；拆分 B3 增 video/imgpage 两遍 39→41；拆分 B4 增 diag/diagview 两遍 41→43；拆分 B5 增 marks/lang 两遍 43→45；拆分 B6 增 mediadecode 遍 45→46；拆分 B7 增 tokens 遍 46→47；拆分 B8 增 mdviews 遍 47→48；拆分 B9 增 blockviews 遍 48→49；拆分 B10 增 editortext 遍 49→50；拆分 B11 增 settings 遍 50→51；拆分 B12 增 library 遍 51→52；拆分 B13 增 editorview 遍 52→53；拆分 B14 增 editormodel 遍 53→54；图标批增 icons 遍 54→55；连删根治批增 pendingdeletion 遍 55→56；拆分 B15 增 home 遍 56→57；拆分 B16 增 imgviews 遍 57→58；单删根治批增 homerows 遍 58→59；回收页批增 recyclebin 遍 59→60；头像长按根治批增 avatarpress 遍 60→61；桥实况调度批增 liveactivity 遍 61→62）"
else
  bad "CS88 限高令牌/退役面漂移：$CS88OUT（CapF=$(grep -c 'MomentCappedScroll.swift' "$SH") o=$(grep -c 'capped_scroll.o' "$SH")）"
fi


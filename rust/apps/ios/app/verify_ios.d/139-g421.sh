# verify_ios 分段 139：组 [421] 游程末段
# 面底入界（2026-12-29，294 真机 callout
# 底角平角/正文贴底）：面底内距只经末段
# paragraphSpacing 承载，末段段后距不入
# TextKit 内容高，面层底越界 padV−inset
# .bottom 被 RunRow .clipped() 切平。
# 根治认 RunTextView.sizeThatFits 回高补
# 末段 bottomPad（冻结/缓存写侧同账）。
# 负对照：旧形态（回高不补）末段面
# overflow>0 必异、居中面恒入界（判别认
# 位置不认型别）；删 .clipped() 或缩面层
# 冒充根治即红。
echo "[421] 游程末段面底入界（负对照：旧形态末段面越界即红）"
ord421=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
runview = code("MomentEditorRunView.swift")
decor = code("MomentEditorRunDecor.swift")
runrow = code("MomentEditorRunRow.swift")
runmap = code("MomentEditorRunMap.swift")
scene = code("MomentSimAuditPlain.swift")
detail = code("MomentBridgePluginDetail.swift")

# ── 行为模型：面底越界量 ──
# 面底 = 段帧底 + padV；tv 高 = 内容高 +
# inset.bottom（+ add量）。末段面段后距不
# 入内容高，居中面段后距是段间空间计入。
def overflow(pad_v, inset_b, is_tail, add):
    content_to_seg_bottom = 0 if is_tail else pad_v
    tv_h = content_to_seg_bottom + inset_b \
        + (pad_v if add else 0)
    return pad_v - tv_h
# 令牌量级只作模型输入（callout padV 与
# inset.bottom 关系认 padV>inset），断言
# 认符号与恒等不认数值。
model_ok = (
    overflow(12, 2, True, True) == -2
    and overflow(10, 2, True, True) == -2
    and overflow(0, 2, True, True) == -2
    and overflow(12, 2, False, True) == -14)
# 负对照：旧形态末段面越界、居中入界。
model_neg = (
    overflow(12, 2, True, False) > 0
    and overflow(10, 2, True, False) > 0
    and overflow(12, 2, False, False) <= -1)

# 补量须在冻结/缓存写侧之前（同账），且
# 只认末段 bottomPad 单源。
iAdd = runview.find("RunStyle.bottomPad")
iFrozen = runview.find("compose.frozenH = h")
iCache = runview.find("sizeCacheH = h")
addOrder_ok = 0 < iAdd < iFrozen and iAdd < iCache

checks = [
    # 回高补末段 bottomPad 单源
    "memberBlocks.last.map(" in runview
    and "RunStyle.bottomPad" in runview
    and addOrder_ok,
    # 段后距承载面底内距的单源不变
    "ps.paragraphSpacing = bottomPad(b)"
        in runmap
    and "static func bottomPad" in runmap,
    # 裁切安全网保留（删裁切冒充根治红）
    ".clipped()" in runrow,
    # 面底越界决策行带 src（写者点分责）
    "overflow=" in decor
    and "src=editor-run" in decor
    and "rect.maxY" in decor,
    # 景三格：callout/quote 末段 + callout
    # 居中对照，断言面底入界认 bottomPad
    # 令牌派生不硬编高
    '"callout-tail"' in scene
    and '"quote-tail"' in scene
    and '"callout-mid"' in scene
    and "overflow <= -1" in scene
    and "RunStyle.bottomPad(b)" in scene,
    # 插件详情底栏同族：safeAreaInset 悬浮
    # 认系统滚动边缘，实底背景回潮即红
    # （权限卡底硬裁平角+实心栏）
    ".safeAreaInset(edge: .bottom)" in detail
    and "T.bg.opacity(0.92)" not in detail,
    model_ok and model_neg,
]
bad = [i for i, c in enumerate(checks) if not c]
print("CC421 FAIL " + ",".join(map(str, bad))
      if bad else "CC421 OK")
PYEOF
)
echo "$ord421"
case "$ord421" in *"CC421 OK"*) ;; *) fail=1 ;; esac

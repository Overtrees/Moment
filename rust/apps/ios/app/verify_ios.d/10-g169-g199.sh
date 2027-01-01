# verify_ios 分段 10：组 [169] 至 [199]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[169] 换图不立即生效根治（fix_bg_image_not_applied：0.9.84 真机实报——底表选图落值后编辑页背景不原地刷新、须返回首页重进才显图；定界 = 写点/模型发布 proven（persist 含值、重进可见），断点在合成面派生段两节本面独有形态——.background 宿主内自持 @ObservedObject 的合成视图不随发布重演算 + 图层可见性经 BgFadeState/onChange 中介翻转；根治 = 传播单点收口：挂载点在 EditorView body 遍内直读模型现值作值输入（与 0.9.84 前内联色面同传播形态）、两图层可见性改 loader 在位直派生（与 ItemImageView 已验形态同构），中介整组退役；与 [168] 分账、报告 feat_bg_blur_adaptive_veil 专节；组号沿革：本组在线内自编 [167] BG167，0.9.85 组版按合流序顺延改判 [169] BG169（[166] SL166/[167] MG167/[168] BG168 已在位），锁值/判据一字不动；fix_bg_bottom_band_5 再改判：Form B 的订阅换根呈递在 0.9.86 装机复现不达（换图又须重进），呈递改宿主命令式同步单点 syncBackground（初值/订阅/出现三路同点、apply 幂等），判据量面随迁、判据本体（落值当场生效的传播单点 + 合成面零自持订阅 + 可见性直派生）不变）"
# BG169-1 挂载值输入锁：背景两值由呈递点直读模型现值（bgColor/bgFid/library 三参在位）+构造恰一。
# 负对照：任一值改回视图内自读（删呈递）即红。改判沿革（fix_bg_bottom_edge订阅重建同出此点），EVIEW
# 侧构造归零——判据
if census @f "$TRANS" 'color: editor.bgColor' P 'fid: editor.bgImageFileId' P 'library: editor.library' P \
   'bgView.apply(' =1 @f "$EVIEWALL" 'MemoBackgroundLayerView(' =0; then
  ok "BG169-1 值应用单点（背景两值宿主命令式同步 + apply 恰一）"
else
  bad "BG169-1 挂载呈递面漂移"
fi
# BG169-2 合成面值输入形态：MemoBackgroundView段内值输入声明在位 + 底色读值输入 +
# 段内零@ObservedObject（负对照：合成面回自持订阅即红——缺陷形态本体）。
# 再改判沿革（fix_bg_bottom_band_5）：合成面改 UIKit 层——判据Object，判据本体（合成面零自持订阅）
# 不变。
BGSEG2=$(sed -n '/final class MemoBackgroundLayerView/,/^struct MemoBgImageLayer/p' "$IMGVALL")
if census @e BGSEG2 "$BGSEG2" 'func apply(color:' P 'EditorModel' A '@ObservedObject' A; then
  ok "BG169-2 合成面值输入形态（apply 命令式签名 + 零自持订阅）"
else
  bad "BG169-2 合成面形态漂移"
fi
# BG169-3 可见性直派生 + 中介退役（负对照）：背景图层族（MemoBgImageLayer 起至文末）
# 内两层在位直派生 opacity 在位 + BgFadeState实例化/fade.shown/onChange(of: loader 三形
BGLAYERS=$(sed -n '/struct MemoBgImageLayer/,$p' "$IMGVALL")
BGFAMILY=$(sed -n '/编辑页背景合成族/,$p' "$IMGVALL")
if census @e BGLAYERS "$BGLAYERS" '.opacity(loader.image == nil ? 0 : 1)' PF 'onChange(of: loader' A @e \
   BGSEG2 "$BGSEG2" 'self.imageView.image = v.image' PF @e BGFAMILY "$BGFAMILY" 'BgFadeState()' A \
   'fade.shown' A; then
  ok "BG169-3 可见性直派生（预览层在位派生 + 视觉层命令式设图 + 中介整组退役）"
else
  bad "BG169-3 可见性形态漂移"
fi
echo "[170] 背景模糊 + 自适应面纱（feat_bg_blur_adaptive_veil，用户 2026-11-30 拍板：固定白色面纱 0.35 效果差退役——背景图在合成单点加高斯模糊（作用于 2800 桶解码图、派生按 fid+半径入缓存一次成形、合成零重算）+ 对模糊图采样整体亮度（复用状态栏采样面的下采样口径）经纯函数映射派生面纱 alpha（分外观两账、单调有界表驱动）；面纱色仍走根背景令牌；无图面逐值不变；组号沿革：本组在线内自编 [168] BG168，0.9.85 组版按合流序顺延改判 [170] BG170，锁值/判据一字不动）"
# BG170-1 映射纯函数表驱动：IMGCORE 与内嵌断言体宿主 swiftc 编译真跑——锚点精确命中（两外观）
# /段中点插值/单调（浅非增、深非减）/有界/域外钳制/半径锁 40/复合亮度带（浅账 L'擎 0.45
# 翻转阈值分账）。负对照：摘自适应派
BG170D=$(mktemp -d)
cat > "$BG170D/main.swift" <<'BGEOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) {
    if !c { failures += 1; print("FAIL \(n)") }
}
func approx(_ a: Double, _ b: Double) -> Bool {
    abs(a - b) < 1e-9
}
for (i, k) in BgVeilPolicy.knots.enumerated() {
    check(approx(BgVeilPolicy.veilAlpha(
        luminance: k, dark: false),
        BgVeilPolicy.lightAlphas[i]),
        "light anchor \(i)")
    check(approx(BgVeilPolicy.veilAlpha(
        luminance: k, dark: true),
        BgVeilPolicy.darkAlphas[i]),
        "dark anchor \(i)")
}
check(approx(BgVeilPolicy.veilAlpha(
    luminance: 0.05, dark: false), 0.615),
    "light mid 0.05")
check(approx(BgVeilPolicy.veilAlpha(
    luminance: 0.45, dark: true), 0.385),
    "dark mid 0.45")
var prevL = Double.greatestFiniteMagnitude
var prevD = -Double.greatestFiniteMagnitude
for s in 0...100 {
    let l = Double(s) / 100
    let aL = BgVeilPolicy.veilAlpha(
        luminance: l, dark: false)
    let aD = BgVeilPolicy.veilAlpha(
        luminance: l, dark: true)
    check(aL <= prevL + 1e-12,
          "light monotone \(l)")
    check(aD >= prevD - 1e-12,
          "dark monotone \(l)")
    check(aL >= 0.15 && aL <= 0.65,
          "light bounded \(l)")
    check(aD >= 0.12 && aD <= 0.62,
          "dark bounded \(l)")
    let cl = aL * 0.76 + (1 - aL) * l
    let cd = (1 - aD) * l
    check(cl >= 0.45 && cl <= 1.0,
          "light composite band \(l)")
    check(cd >= 0 && cd <= 0.45,
          "dark composite band \(l)")
    prevL = aL; prevD = aD
}
check(approx(BgVeilPolicy.veilAlpha(
    luminance: -0.5, dark: false), 0.65),
    "clamp low light")
check(approx(BgVeilPolicy.veilAlpha(
    luminance: 1.5, dark: true), 0.62),
    "clamp high dark")
check(BgVeilPolicy.blurRadius == 40,
      "radius 40")
if failures == 0 {
    print("BGVEIL_PASS")
} else {
    print("BGVEIL_FAIL \(failures)")
    exit(1)
}
BGEOF
SWIFTC168=""
for c168 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c168" ] && [ -x "$c168" ]; then
    SWIFTC168="$c168"; break
  fi
done
if [ -n "$SWIFTC168" ] \
   && "$SWIFTC168" -O -o "$BG170D/veil_test" \
        "$IMGCORE" "$BG170D/main.swift" 2>"$BG170D/err.log" \
   && [ "$("$BG170D/veil_test" 2>/dev/null)" = "BGVEIL_PASS" ]; then
  ok "BG170-1 面纱映射表驱动全过（锚点/插值/单调/有界/钳制/半径/复合带）"
else
  bad "BG170-1 面纱映射表驱动失败（swiftc=$SWIFTC168，详见编译/运行输出）"
  sed 's/^/    BG170-1: /' "$BG170D/err.log" | head -5
  "$BG170D/veil_test" 2>/dev/null | sed 's/^/    BG170-1: /' | head -5
fi
rm -rf "$BG170D"
# BG170-2 派生单点锁：模糊只在 MDEC（CIGaussian Blur 全树恰一文件）；
# 采样面单点（imageLuminance定义全树恰一、在采样文件、消费在 MDEC）；派生缓存键含半径段（|bg|r）；
# 同 id 失效接线
if census @f "$MDECALL" 'CIGaussianBlur' P 'imageLuminance' P '|bg|r' P 'static func removeBgVisual(' =1 \
   'removeBgVisual(for: key)' =1 '"BGVEIL ' =1 @f \
   MomentStatusBarPixel.swift 'static func imageLuminance' P \
   && [ "$(cntF 'removeBgVisual' "$MDECALL")" -eq $(( $(cntF 'static func removeBgVisual(' "$MDECALL") + $(cntF 'removeBgVisual(for: key)' "$MDECALL") )) ] \
   && [ "$(grep -l 'CIGaussianBlur' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && [ "$(grep -l 'static func imageLuminance' ./*.swift | wc -l | tr -d ' ')" = 1 ]; then
  ok "BG170-2 派生单点（模糊/采样/缓存键/失效/Diag 各单点）"
else
  bad "BG170-2 派生单点漂移"
fi
# BG170-3 负对照（固定面纱退役 + 无图面零变化）：0.35 面纱字面全树零残留；合成段内底色层恒在首级 +
# 视觉层只在 if let fid 分支内（无图时合成与旧逐值一致）；面纱消费恰一
# BG164-4 新形），判据本体不变。
if census @e BGSEG "$BGSEG" 'backgroundColor = T.memoBgUI(color)' P 'guard let fid' P @f "$IMGVALL" \
   'withAlphaComponent' =1 && [ "$(grep -l 'bg.opacity(0.35)' ./*.swift | wc -l | tr -d ' ')" = 0 ]; then
  ok "BG170-3 负对照（固定面纱零残留 + 无图面零变化 + 面纱消费恰一）"
else
  bad "BG170-3 负对照漂移"
fi
# BG170-4 半径单点：纯核心 blurRadius = 40 在位 + MDEC CGFloat 面同源派生。
if census @f "$IMGCORE" 'blurRadius: Double = 40' P @f "$MDECALL" 'CGFloat(BgVeilPolicy.blurRadius)' P; then
  ok "BG170-4 模糊半径单点（纯核心 40 + 解码面同源）"
else
  bad "BG170-4 半径单点漂移"
fi
echo "[171] 背景承载重构（fix_bg_bottom_edge：0.9.85 装机实报底部白带约 26pt 独存——像素量测照片止于 825.7pt、带内纯白 255 方差 0；桥 Diag 实读编辑根高 viewH=759 恒为安全区矩形；定界 = 合成面在钳制树内逐缘扩张底缘只达约 8pt 而顶缘 59pt 全达，同型三度发作（0.9.67 根容器 / BG168 出血 / 本次底缘）后按结构根治：背景下沉 EditorHostingController 宿主层专层——纯 UIKit 容器内嵌背景托管 + 本体托管、帧恒 = 承载 bounds、根级 ignoresSafeArea 满幅；内容树透明叠上、前景几何逐值不变；fix_bg_bottom_band_5 再改判：Form B 装机量测证托管根内合成仍被安全区传播钳底（照片仍止于 825.7pt、BGHOST 帧满幅而带区独存），背景专层改 UIKit 视图直挂（双托管退役为单托管 + UIKit 层）、帧 = 承载 bounds 与前景口径不变，本组判据量面随迁）"
# BG171-1 宿主专层结构锁：承载为纯 UIKit 容器+ 两托管内嵌（背景在下/本体在上）+ 背景层禁命中。
# 负对照：承载退回 UIHostingController单托管形态（摘任一内嵌行）即红。改判沿革视图直挂——判据改读
# view.addSubview isUserInteractionEnabled = false），判据本
if census @f "$TRANS" 'final class EditorHostingController: UIViewController' P 'view.addSubview(bgView)' P \
   'addChild(editorHost)' P 'view.addSubview(editorHost.view)' P @e BGSEG "$BGSEG" \
   'isUserInteractionEnabled = false' P; then
  ok "BG171-1 宿主专层结构（容器 + 背景层直挂/本托管内嵌 + 背景禁命中）"
else
  bad "BG171-1 宿主专层结构漂移"
fi
# BG171-2 满幅构造 + 透出钉子 + 帧打点：专层帧 = bounds（布局同步在位）、本体托管背景显式
# clear（未画区域透出专层）、BGHOST 帧行在位。负对照：摘帧同步或 clear 行即红。改判
if census @f "$TRANS" 'bgView.frame = view.bounds' P 'editorHost.view.backgroundColor = .clear' P \
   '"BGHOST frame=' P; then
  ok "BG171-2 专层满幅构造（帧 = bounds/clear 透出/BGHOST 打点）"
else
  bad "BG171-2 专层构造漂移"
fi
# BG171-3 旧挂载退役锁（负对照）：内容树MemoBackgroundView 零构造、.background
# 旧挂载形态全应用零残留、构造只在宿主单点。负对照：EVIEW 恢复旧挂载即红（与 BG171-1 的专层
if census @f "$TRANS" 'MemoBackgroundLayerView(' =1 \
   && [ "$(grep -l 'MemoBackgroundView' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -l '.background(MemoBackgroundLayerView' ./*.swift | wc -l | tr -d ' ')" = 0 ]; then
  ok "BG171-3 旧挂载退役（SwiftUI 背景形态零残留/新层宿主构造单点）"
else
  bad "BG171-3 旧挂载残留或构造散布"
fi

echo "[172] 场景附件卫生（fix_scenario_fixture_hygiene：2026-11-30 桥验实证——GC 景定删经全库扫描式孤儿回收连带清掉用户换掉的两张背景图孤儿副本约 14MB、回收作用域从不入场景断言静默发生；根治 = GC 三 fid 本 run 新铸（固定 fid 退役）+ 种子步引用自检 + 定删步边界硬锁 + 末步全 run 对账，收尾清理全族三分入账（越界记 error、连带点名申报））"
# 组号沿革：本线自编 [171] SH171 与 [171] BG171 撞号，0.9.86 组版按合流序 BG 留 [171]、本组顺延 [172] SH172；锁名随组号改判，判据串/锁值一字不动。
# SH172-1 新铸单点：全文件 "att-uitest 字面恰一（铸造帮手 scenarioFidMint 定义内）、
# 三景经帮手派生（let mint = scenarioFidMint() 恰步内字面迁入帮手），量面随迁、判据本体2→3，
# 判据本体不变。0.9.103 组版改判：派生计数 3→4，判据本体不变。
SH172SCEN=(bgApplyInstantSteps persistSnapshotIsolationSteps)
if census @f "$BSCENALL" '"att-uitest' =1 'func scenarioFidMint()' P \
   'mint + "-oa"' P 'mint + "-ob"' P 'mint + "-oc"' P '"att-uitest-oa"' =0 '"att-uitest-ob"' =0 \
   '"att-uitest-oc"' =0 \
   && allIn "$BSCENALL" "${SH172SCEN[@]}" 'fixture_refs_run_minted' \
   && [ "$(cntF 'let mint = scenarioFidMint()' "$BSCENALL")" -eq $(( ${#SH172SCEN[@]} + 1 )) ]; then
  ok "SH172-1 场景 fid 本 run 新铸单点（铸造帮手恰一 + 三景共用 + 固定 fid 零残留；线 BU2 移除 perf 景后 4→3）"
else
  bad "SH172-1 新铸单点漂移"
fi
# SH172-2 共享口径单点 + 种子自检：卫生口径enum 恰一、普查/回收解析各恰一、
# 种子引用自检断言与新铸集落账在位。
if census @f "$BSCENALL" 'enum ScenarioAttachmentHygiene' =1 'static func census' =1 \
   'static func reclaimedIds' =1 'name: "fixture_refs_run_minted"' P '"gcMinted"' P; then
  ok "SH172-2 卫生口径单点 + 种子引用自检在位"
else
  bad "SH172-2 口径单点/自检漂移"
fi
# SH172-3 边界硬锁 + 对账入账面：步内边界断言、run 级对账断言、GC 连带记行、引擎起点普查、
# 收尾三分入账各在位。
if census @f "$BSCENALL" 'name: "reclaim_within_hygiene_bounds"' P 'name: "run_reclaim_accounting"' P \
   'SCENARIO gc collateral' P 'SCENARIO hygiene census' P 'SCENARIO cleanup collateral' P \
   'SCENARIO cleanup OUT-OF-BOUND' P; then
  ok "SH172-3 边界硬锁 + 全 run/收尾对账入账面齐全"
else
  bad "SH172-3 边界/对账面缺失"
fi
# SH172-4 用例语义不变：GC 景既有断言面（独有回收/共享保留/共享回收/待删保留/恢复完整 +
# 种子/定删前置对照）逐名在位。
if census @f "$BSCENALL" 'own_attachment' P 'shared_attachment' P 'shared_attachment_reclaimed' P \
   'pending_reference_retained' P 'c_attachment' P 'attachments_seeded' P 'still_pending_before_commit' P \
   'reclaim_diag_line' P; then
  ok "SH172-4 GC 用例语义断言面不变"
else
  bad "SH172-4 GC 语义断言面漂移"
fi
echo "[173] 背景整面重构收官（fix_bg_bottom_band_5，用户 2026-11-30 17:36 总口径 + 17:45 填充规格：底部带区四代形态两度装机复现后整面重构——背景合成离开 SwiftUI 托管根、下沉 UIKit 层 MemoBackgroundLayerView（帧/铺满构造钉死、值应用命令式单点、合成后 BGBAND 自量测判读）；填充改 BgFillPolicy 两态（够高图等比填充逐值不变、不够高图只纵向拉伸、等比放大裁切不作回退、极端短缺 BGFILL extreme 记行报裁）；解码桶 4096 + 模糊半径按参考长边锚定（BG164-7/BG170 判据改判分账）；四代不入新架构者整组退役零残留（[164]/[168]/[169]/[171] 改判分账）；fix_bg_extreme_blur_band 扩判（用户 2026-11-30 18:04 (c) 案裁定 + 18:06 质感硬要求）：极端档（fy>2.5）改模糊延展带——本体等比居中不变形、缺口由图缘条带拉伸+追加模糊延展、交界羽化渐变掩码交叉淡化、自然度由 BGSEAM 渲染剖面阶跃判读（阈值 BgExtendPolicy.maxRowStep）；BG173-3/4/5 量面随迁、新增 BG173-6 延展结构锁）"
# BG173-1 UIKit 层结构 + SwiftUI 背景形态零残留（负对照）：层类在位（UIView 子类）
# +旧结构体/视觉层/托管根泛型三形全树零残留——任一旧形态回潮即红。
if census @f "$IMGVALL" 'final class MemoBackgroundLayerView: UIView' P \
   && [ "$(grep -l 'struct MemoBackgroundView' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -l 'MemoBgVisualLayer' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -l 'UIHostingController<MemoBackgroundView>' ./*.swift | wc -l | tr -d ' ')" = 0 ]; then
  ok "BG173-1 UIKit 背景层结构（层类在位 + SwiftUI 背景形态零残留）"
else
  bad "BG173-1 背景层结构漂移"
fi
# BG173-2 值应用单点 + 触发面：TRANS 内bgView.apply( 恰一（只在 syncBackground体内）+
# syncBackground(editor, source: 调用恰二（viewDidLoad 初值/变更合并跳）。改判三→二、
# 判据本体（值应用单点）不变。
if census @f "$TRANS" 'bgView.apply(' =1 'syncBackground(editor, source: "change")' =1 \
   'syncBackground(editor, source: "initial")' =1 \
   && [ "$(cntF 'syncBackground(editor, source:' "$TRANS")" -eq $(( $(cntF 'syncBackground(editor, source: "change")' "$TRANS") + $(cntF 'syncBackground(editor, source: "initial")' "$TRANS") )) ]; then
  ok "BG173-2 值应用单点（apply 恰一 + 同步两触发：初值/变更合并跳）"
else
  bad "BG173-2 值应用单点漂移"
fi
# BG173-3 运行时判读面：四判读行字面在位（BGAPPLY 在 IMGV、BGFILL 在 IMGV、BGBAND在 TRANS、BGSEAM
# 在 TRANS——fix_bg_extreme_blur_band 扩）+ 底部条带采样面单
if census @f "$IMGVALL" '"BGAPPLY trig=' P '"BGFILL fid=' P @f "$TRANS" '"BGBAND bottom=' P \
   '"BGSEAM maxstep=' P 'StatusBarPixel.bottomStrip(' P @f MomentStatusBarPixel.swift \
   'static func bottomStrip' P; then
  ok "BG173-3 运行时判读面（BGAPPLY/BGFILL/BGBAND/BGSEAM + 底部采样面单点）"
else
  bad "BG173-3 判读面缺失"
fi
# BG173-4 强制铺满构造：背景段内子层帧钉点两行（imageView/veilView 帧 = bounds）+宿主帧钉点 +
# 填充判定消费（BgFillPolicy.resolve 在 IMGV）+ 模式→内容模式映射元整行串随三态化退役、判据本体——
# 映射摘
if census @e BGSEG "$BGSEG" 'imageView.frame = bounds' P 'veilView.frame = bounds' P 'BgFillPolicy.resolve(' \
   P 'case .fill:' P 'case .stretch:' P 'case .extend:' P 'imageView.contentMode = .scaleAspectFill' P \
   'imageView.contentMode = .scaleToFill' P 'BgExtendGeometry.resolve(' P @f "$TRANS" \
   'bgView.frame = view.bounds' P; then
  ok "BG173-4 强制铺满构造（帧钉点齐 + 填充三态消费在位）"
else
  bad "BG173-4 铺满构造漂移"
fi
# BG173-5 填充判定表驱动：IMGCORE 与内嵌断言体宿主 swiftc 编译真跑——够高图 fill/1（负对照：
# 拉伸不误伤）/竖图 stretch 因子精确/横图改判 extend + 极端标记（fix_bg_
BG173D=$(mktemp -d)
cat > "$BG173D/main.swift" <<'BGEOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) {
    if !c { failures += 1; print("FAIL \(n)") }
}
func approx(_ a: Double, _ b: Double) -> Bool {
    abs(a - b) < 1e-9
}
let frame = CGSize(width: 393, height: 852)
let tall = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 3000),
    frameSize: frame)
check(tall.mode == .fill
    && approx(tall.verticalFactor, 1)
    && !tall.isExtreme, "tall fill")
let port = BgFillPolicy.resolve(
    imageSize: CGSize(width: 3000, height: 4000),
    frameSize: frame)
check(port.mode == .stretch
    && approx(port.verticalFactor, 852.0 / 524.0)
    && !port.isExtreme, "portrait stretch")
let land = BgFillPolicy.resolve(
    imageSize: CGSize(width: 4000, height: 3000),
    frameSize: frame)
check(land.mode == .extend
    && approx(land.verticalFactor, 852.0 / 294.75)
    && land.isExtreme, "landscape extend")
let exact = BgFillPolicy.resolve(
    imageSize: CGSize(width: 393, height: 852),
    frameSize: frame)
check(exact.mode == .fill
    && approx(exact.verticalFactor, 1),
    "exact fill")
let deg = BgFillPolicy.resolve(
    imageSize: CGSize(width: 0, height: 0),
    frameSize: frame)
check(deg.mode == .fill
    && approx(deg.verticalFactor, 1),
    "degenerate")
let f2 = CGSize(width: 400, height: 1000)
let atThr = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 1000),
    frameSize: f2)
check(atThr.mode == .stretch
    && approx(atThr.verticalFactor, 2.5)
    && !atThr.isExtreme, "fy==2.5 stretch")
let below = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 1001),
    frameSize: f2)
check(below.mode == .stretch
    && !below.isExtreme, "fy<2.5 stretch")
let above = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 999),
    frameSize: f2)
check(above.mode == .extend
    && above.isExtreme, "fy>2.5 extend")
let geo = BgExtendGeometry.resolve(
    imageSize: CGSize(width: 4000, height: 3000),
    frameSize: frame, feather: 36)
check(approx(Double(geo.bodyRect.width
        / geo.bodyRect.height), 4000.0 / 3000.0)
    && approx(Double(geo.bodyRect.minY),
        (852.0 - 294.75) / 2)
    && approx(Double(geo.topBandRect.minY), 0)
    && approx(Double(geo.bottomBandRect.maxY), 852)
    && approx(Double(geo.topBandRect.maxY
        - geo.bodyRect.minY), 36)
    && approx(Double(geo.bodyRect.maxY
        - geo.bottomBandRect.minY), 36),
    "extend geometry")
check(BgExtendPolicy.compositeStepBound(
        seamDelta: 0.5)
        <= BgExtendPolicy.maxRowStep
    && approx(BgExtendPolicy.compositeStepBound(
        seamDelta: 0.5), 0.5 / 36.0),
    "seam step bound")
print(failures == 0 ? "BGFILL_PASS" : "BGFILL_FAIL")
BGEOF
SWIFTC173=""
for c173 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c173" ] && [ -x "$c173" ]; then
    SWIFTC173="$c173"; break
  fi
done
if [ -n "$SWIFTC173" ] \
   && "$SWIFTC173" -O -o "$BG173D/fill_test" \
        "$IMGCORE" "$BG173D/main.swift" 2>"$BG173D/err.log" \
   && [ "$("$BG173D/fill_test" 2>/dev/null)" = "BGFILL_PASS" ]; then
  ok "BG173-5 填充判定表驱动全过（fill/stretch/extend/阈值两侧/几何/剖面上界/边界/退化）"
else
  bad "BG173-5 填充判定表驱动失败（swiftc=$SWIFTC173，详见编译/运行输出）"
  sed 's/^/    BG173-5: /' "$BG173D/err.log" | head -5
  "$BG173D/fill_test" 2>/dev/null | sed 's/^/    BG173-5: /' | head -5
fi
rm -rf "$BG173D"
# BG173-6 延展带结构（fix_bg_extreme_blur_band）：策略单点（BgExtendPolicy 在 IMG-CORE、四参数同点）
# + 层内两延展视图与渐变掩码对齐在位（BGSEG）+ 条带派生单点一环即红（负对照：摘 alignExtendMasks
if census @f "$IMGCORE" 'enum BgExtendPolicy' P @e BGSEG "$BGSEG" 'extendTopView' P 'CAGradientLayer()' P \
   'alignExtendMasks(geometry:' P @f "$MDECALL" 'static func extendStrips' P @f MomentStatusBarPixel.swift \
   'static func verticalProfile' P @f "$TRANS" 'StatusBarPixel.verticalProfile(' P; then
  ok "BG173-6 延展带结构（策略单点 + 条带派生 + 羽化掩码 + 剖面采样面）"
else
  bad "BG173-6 延展带结构漂移"
fi
# 组号改判（0.9.87 合流顺延）：FC 原 [173] → [174]——BG 线先合留 [173]，本组后合顺延；判据/锁值逐字不动，沿革另见 release_0.9.87.md 组号改判台账。

echo "[174] 聚焦请求认领硬化（fix_inline_math_enter_vanish：0.9.86 装机实报行内公式回车后渲染消失——定界 proven：core 分裂重解析往返保全（md.rs split_products_preserve_atomic_segs）与 splitBlock 数据面逐值保全，丢失环在焦点认领：拆块后新块视图首轮更新未入窗时 becomeFirstResponder 失败，而旧消费支丢弃返回值、无条件清 focusBlockId、源块滞留编辑态永不回 MD 预览分支；根治 = 认领收进 consumeFocusRequest 单点，成功才投递光标并清请求、失败记账 + 有界重试 + 入窗补认领，与 claimInitialFocus 的 0.9.48 硬化同口径；组号沿革：本线原编 [173] FC173、与先合的背景线 [173] BG173 撞号，0.9.87 合流按序顺延为 [174] FC174，判据与锁值本体逐字不动）"
# FC174-1 认领单点：定义恰一、调用四点（更新消费支/递归重试/入窗钩经
# attemptPending-FocusClaim/定义行）、入窗补认领定义+钩调用。（fix_editor_tap_session
# 中途形态曾改判 5
if census @f "$ETEXTALL" 'private func consumeFocusRequest' =1 'private func attemptPendingFocusClaim' =1 \
   'self.consumeFocusRequest(' =1 'self.attemptPendingFocusClaim(etv)' =1 'func consumeFocusRequest' \
   P    && [ "$(cntF 'consumeFocusRequest(' "$ETEXTALL")" -eq $(( $(cntF 'private func consumeFocusRequest' "$ETEXTALL") + $(cntF 'self.consumeFocusRequest(' "$ETEXTALL") + $(grep -cE '^[[:space:]]*consumeFocusRequest\(' "$ETEXTALL") )) ]    && [ "$(cntF 'attemptPendingFocusClaim(' "$ETEXTALL")" -eq $(( $(cntF 'private func attemptPendingFocusClaim' "$ETEXTALL") + $(cntF 'self.attemptPendingFocusClaim(etv)' "$ETEXTALL") )) ]; then
  ok "FC174-1 聚焦认领单点在位（定义+消费/重试/入窗三调用面）"
else
  bad "FC174-1 认领单点漂移"
fi
# FC174-2 成功校验 + 记账 + 负对照：返回值必入账（let ok =）、Diag 认领行恰一；
# 旧形态的裸丢弃调用（行首 tv.becomeFirstResponder()）零残留——回加即红。
if census @f "$ETEXTALL" 'let ok = tv.becomeFirstResponder()' P 'EDIT focus claim' =1 \
   '^[[:space:]]*tv\.becomeFirstResponder\(\)' =0E; then
  ok "FC174-2 认领成功校验 + Diag 记账在位（裸丢弃调用零残留）"
else
  bad "FC174-2 成功校验/记账漂移（裸丢弃调用回潮即红）"
fi
# FC174-3 有界重试 + 耗尽清账：attempt 计数账（coordinator focusClaimFor/Attempts）、≥3 耗尽支、
# 成功/耗尽双路清账在位。
if census @f "$ETEXTALL" 'if attempt >= 3' P 'coordinator.focusClaimFor = nil' P \
   'coordinator.focusClaimAttempts = 0' P; then
  ok "FC174-3 有界重试（≤3）+ 耗尽清账在位"
else
  bad "FC174-3 重试/清账漂移"
fi
# FC174-4 落点投递等价：认领成功后的光标投递仍走 utf16Offset 单点 +
# pendingCaret-Offset/focusCaretEnd 既有分支（行为等价锁）。
# 线N改判：投递字段消费迁模型族（focusCaretEnd/pendingSelectionLength认EMODELALL）
if census @f "$ETEXTALL" 'EditorModel.utf16Offset' P @f "$EMODELALL" 'focusCaretEnd' P 'pendingSelectionLength' P; then
  ok "FC174-4 落点/选长投递口径不变"
else
  bad "FC174-4 落点投递漂移"
fi
echo "[175] 换图即时生效根治（fix_bg_apply_instant：0.9.84 出生即坏、0.9.85/0.9.86/0.9.87 三轮新造传播机制皆装机不达——本线全链实证定界：断点在承载订阅一环，bgValueSink 丢弃发布值、在 sink 内同步回读模型，而 @Published 在 willSet 发射、回读恒得变更前旧值（本仓 FontHub traitOverrideSink 同语义注释在案、背景 sink 独犯），syncBackground 以旧值调 apply、被其 (色, fid) 成对幂等账判「已应用」静默吞掉、无 BGAPPLY 行，只剩 viewWillAppear 出现支在 setter 落定后读到真值——与装机症状（每次慢一拍、重进即好）逐项吻合；前三轮的静态锁只查接线在位、不查流经值的时序，故全绿放行。根治 = 传播链收为一条：sink 只置合并门、同步跳下一主轮转以模型现值经 syncBackground 单点直达层（触发面二：initial/change，BG173-2 改判分账）；出现支整支退役（掩盖路）；apply 去记忆化——成对值账退役、分流只认工作同一性 boundFid、每次全量重申静态面；BGAPPLY 扩全账（trig + fid/色值 + via 派生来源）；真实路径防回归 = 桥场景 bg_apply_instant（在席编辑器经选图落值入口连换三图三态、全程不关编辑器、判读面 + 账面双断、窗口内 trig=initial 零容忍）+ 判读面 editor.background）"
# BA175-1 变更链时序结构（本线断点本体锁）：armBgChangeSync 段内合并门 + 主轮转跳在位；sink
# 本体（段首至 DispatchQueue.main.async行）零 syncBackground 直调——回改 sink 内同步即红（负对照：
# 本地实证）。
BACHG=$(awk '/func armBgChangeSync/{f=1} f{print} /DispatchQueue.main.async/{if(f) exit}' "$TRANS")
BAHOP=$(sed -n '/private func armBgChangeSync/,/override func viewDidLoad/p' "$TRANS")
if census @e BAHOP "$BAHOP" 'bgSyncPending' P 'bgChainAlive' P 'DispatchQueue.main.async' P @e BACHG \
   "$BACHG" 'syncBackground(editor' A; then
  ok "BA175-1 变更链时序（合并门 + 下一主轮转读现值；sink 内零直调同步）"
else
  bad "BA175-1 变更链时序漂移（sink 内直读同步回潮即红）"
fi
# BA175-2 出现支退役（负对照）：编辑承载viewWillAppear 段（首个出现钩至首个消失钩）零
# syncBackground + beginSurface 本职保留——重加出现重同步即红（掩盖路不许回潮）。
BAVWA=$(awk '/override func viewWillAppear/{f=1} f{print} /override func viewDidDisappear/{if(f) exit}' "$TRANS")
if census @e BAVWA "$BAVWA" 'syncBackground' A 'beginSurface' P; then
  ok "BA175-2 出现支退役（viewWillAppear 零背景重同步 + 状态栏面登记保留）"
else
  bad "BA175-2 出现重同步回潮或状态栏面登记漂移"
fi
# BA175-3 apply 去记忆化：层段内 hasApplied零残留（负对照）+ boundFid 工作同一性 +source 入参 + via
# 词表（cache/settled/inflight 派生来源）+ 旧账格式全树零残留。
if census @e BGSEG2 "$BGSEG2" 'hasApplied' A 'private var boundFid' P 'source: String' P 'via=cache' P \
   '"settled"' P '"inflight"' P @f "$IMGVALL" '"BGAPPLY fid=' A; then
  ok "BA175-3 apply 去记忆化（成对值账退役 + boundFid 分流 + BGAPPLY 全账格式）"
else
  bad "BA175-3 apply 记忆账回潮或全账格式漂移"
fi
# BA175-4 真实路径场景 + 判读面接线：场景步表在 BSCEN（落值入口 = 选图回调同点 setBg Image +
# 选色提交 applyBgSheetColor + 判读面轮询 + trig=initial 零容忍断言）、判读面
if census @f "$BSCENALL" 'func bgApplyInstantSteps' P 'ed.setBgImage(fid)' P 'ed.applyBgSheetColor(' P \
   'no_reentry_heal' P @f "$TRANS" '"editor.background"' P 'bgSurfaceOwner' P \
   'UITestRegistry.shared.unregister' P; then
  ok "BA175-4 真实路径场景 bg_apply_instant + editor.background 判读面接线"
else
  bad "BA175-4 场景/判读面接线缺失"
fi
# BA175-5 链与层同寿：收口点落存活标志（待行合并跳让行）+ 订阅摘除在位。
if census @f "$TRANS" 'bgChainAlive = false' P 'bgValueSink = nil' P; then
  ok "BA175-5 变更链收口（存活标志落 + 订阅摘除）"
else
  bad "BA175-5 变更链收口漂移"
fi

echo "[176] 公式渲染链判读面 + 认领确定性 + 快照看门狗（fix_math_render_chain：0.9.87 装机实报点完成（Done）后行内公式完全没有任何渲染效果，而编辑→预览→出图全链零 Diag 记行、零场景覆盖，前三轮在此段盲修；定界 proven：core 分类/解析已被测试锁死（gate(\$x\$)==Rich、dump==P[M(x,false)]）、认领账全数 ok=1 但恒 try=3（前两拍烧在未入窗视图上）、失败形态与「entry 从未被请求 / 在飞回调丢失恒 pending」两形态在旧记行面下不可分；根治 = 全链永久记行（md enter/leave/branch + MD parse + MATH inline queued/ready/failed/timeout + textgroup attach）+ peek 无副作用判读面（行面 branch/math 状态）+ 认领入窗门（未入窗不投递不计尝试、入窗钩因果交付）+ 快照看门狗（6s 强制失败收口、停滞可判读）+ 真实路径场景 math_render_roundtrip（对照五态 + Done/回车/斜杠三路）；组号沿革：本线基线 6d87de28 现行末组 [174]、顺编 [175]，与同车 bg-apply 线 [175] BA175 撞号——0.9.88 组版定号顺延 [176]（MR176），判据锁值不动）"
# MR176-1 全链记行齐备：迁移三面（enter/leave/branch）+ 解析面 + 成像两行 + 换串行。
# 改判沿革（refactor_math_jsc_svg §3.6）：queued/ready 记行随 store 迁出，目标文件
if census @f "$EMODELALL" 'EDIT md enter' P 'MD parse' P @f "$ETEXTALL" 'EDIT md leave' P @f "$EVIEWALL" \
   'EDIT md branch' P @f "$MSTORE" 'MATH inline queued' P 'MATH inline ready' P @f "$MDVIEWSALL" \
   'MD textgroup attach' P; then
  ok "MR176-1 渲染链记行齐备（迁移/解析/成像/换串）"
else
  bad "MR176-1 渲染链记行缺件"
fi
# MR176-2 认领入窗门（机制锁 + 序锁）：两认领单点内 window 守卫须在 becomeFirst-Responder
# 之前（未入窗不投递构造锁）；守卫后移/摘除即红（负对照：删 guard 行 →
SEGC175=$(awk '/private func consumeFocusRequest/{f=1} f{print} f&&/^    }$/{exit}' "$ETEXTALL")
SEGI175=$(awk '/private func claimInitialFocus/{f=1} f{print} f&&/^    }$/{exit}' "$ETEXTALL")
G175=$(printf '%s' "$SEGC175" | grep -n 'guard tv.window != nil' | head -1 | cut -d: -f1)
B175=$(printf '%s' "$SEGC175" | grep -n 'becomeFirstResponder' | head -1 | cut -d: -f1)
if census @t SEGI175 "$SEGI175" 'guard tv.window != nil' P && [ -n "$G175" ] && [ -n "$B175" ] \
   && [ "$G175" -lt "$B175" ]; then
  ok "MR176-2 认领入窗门在位（两单点守卫先于投递）"
else
  bad "MR176-2 入窗门漂移（consume guard=$G175 deliver=$B175）"
fi
# MR176-3 作业看门狗 + reason 集改判（refactor_math_jsc_svg §3.6/E4）：看门狗机制随 store
# 迁出保留（jobWatchdog +timeout 记行 + 强制收口）；reason 集由旧
if census @f "$MSTORE" 'jobWatchdog' P 'MATH inline timeout' P 'reason: "timeout"' P '"mjx"' P '"raster"' P \
   '"blank"' P '"jscinit"' P; then
  ok "MR176-3 作业看门狗 + 失败 reason 五面在位"
else
  bad "MR176-3 看门狗/reason 漂移"
fi
# MR176-4 peek 判读面 + 行面键：peek 定义（随 store 迁出改指 $MSTORE，refactor_math_jsc_svg §3.6）、
# mdMathSurfaceState（含 unrequested 态）、行面 branch/math
if census @f "$MSTORE" 'func peek(' P @f "$EMODELALL" 'func mdMathSurfaceState' P 'unrequested' P @f \
   "$EVIEWALL" '"branch": { mdBranch }' P '"beginMdEdit": { _ in' P; then
  ok "MR176-4 peek 判读面 + 行面 branch/math/beginMdEdit 在位"
else
  bad "MR176-4 判读面漂移"
fi
# MR176-5 分支单源：mdBranch 定义恰一、rowMain 消费 mdBranch == "preview"、
# 旧行内联四条件零残留（focusBlockId != 形态在EVIEW 恒 0）；判据再分叉即红。
if census @f "$EVIEWALL" 'private var mdBranch' =1 'mdBranch == "preview"' P \
   'editor.focusBlockId != block.id' =0; then
  ok "MR176-5 MD 分支单源（定义恰一 + 旧内联判据零残留）"
else
  bad "MR176-5 分支单源漂移"
fi
# MR176-6 真实路径场景在册：目录注册 +.math 夹具 + 场景本体 + 三路步名。
if census @f "$UITESTALL" 'name: "math_render_roundtrip"' P 'fixture: .math' P 'case math' P \
   'enum UITestScenarioMathRender' P 'claim_first_try' P; then
  ok "MR176-6 math_render_roundtrip 场景 + .math 夹具在册"
else
  bad "MR176-6 场景/夹具缺件"
fi
echo "[177] 实况活动全链排查收口（fix_live_activity_chain_audit：用户 2026-11-30 全链复核——调度/内容/生命周期三环逐环对账设计真值（impl_ios_entitlements_liveops §五 + LA165 调度改判）；查实两缺口本批根治：① 设计 §5.5 relevanceScore 50 三处 ActivityContent 全漏写（内容整体替换口径下漏写即回落 0）→ 常量单点 + start/update/end 同值写入；② 系统侧结束（用户划掉/系统回收）全仓无观察面、账面恒假（更新打空靶、驻留 live= 误报、桥活动被划掉后只 refresh 空靶不再现）→ activityStateUpdates 观察 + reconcileSystemEnded 收敛单点 + 调度纯核心 externalEnded 清账；组号沿革：本线自编 [173] LA177，0.9.87 组版三线（BG/FC/极端延展）已先行占用 [173] 起组号，本组随其后组版按合流序顺延、锁值/判据一字不动；0.9.88 组版定号 [177] LA177）"
# LA177-1 系统侧结束调度行为表驱动：Moment LiveActivity.swift 与内嵌断言体以宿主 swiftc编译运行——
# externalEnded 在位清账（返 true、在飞保留、收尾照常、无幻影 end/不落窗）、常、窗内被收走清窗；
# 负对照：从未在位时end 的状态回声不重复记账）。变异负对照报告 §五）。
LA177D=$(mktemp -d)
cat > "$LA177D/main.swift" <<'LAEOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let t0 = Date(timeIntervalSince1970: 2_000_000)

var idle = BridgeLiveScheduler()
check(idle.externalEnded() == false,
      "external end when inactive is false")
check(!idle.active && idle.inFlight == 0
      && idle.lastWorkEndAt == nil,
      "inactive state untouched")

var s = BridgeLiveScheduler()
check(s.workBegan(label: "scenarios_run")
      == .start(trigger: "scenarios_run"),
      "work starts")
check(s.workBegan(label: "scenario:gc")
      == .refresh(label: "scenario:gc"),
      "overlap refreshes")
check(s.externalEnded() == true,
      "external end reports was-active")
check(!s.active && s.inFlight == 2,
      "active cleared, in-flight preserved")
check(s.workEnded(now: t0) == .none,
      "ended still bookkeeps")
check(s.workEnded(now: t0) == .none
      && s.lastWorkEndAt == nil,
      "no window after external end")
check(s.tick(now: t0.addingTimeInterval(3600))
      == .none, "no phantom end from tick")

check(s.workBegan(label: "app_state")
      == .start(trigger: "app_state"),
      "next work re-starts after external end")
_ = s.workEnded(now: t0)
check(s.tick(now: t0.addingTimeInterval(5.0))
      == .end(reason: .idleTimeout),
      "idle end still works after re-start")

var w = BridgeLiveScheduler()
_ = w.workBegan(label: "diag_tail")
_ = w.workEnded(now: t0)
check(w.externalEnded() == true,
      "external end inside window")
check(w.tick(now: t0.addingTimeInterval(60))
      == .none, "window cleared, tick none")
check(w.sessionEnded() == .none,
      "session end after external is none")

if failures == 0 {
    print("LIVE_EXT_PASS")
} else {
    print("LIVE_EXT_FAIL \(failures)")
    exit(1)
}
LAEOF
SWIFTC173=""
for c173 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c173" ] && [ -x "$c173" ]; then
    SWIFTC173="$c173"; break
  fi
done
if [ -n "$SWIFTC173" ] \
   && "$SWIFTC173" -O -o "$LA177D/ext_test" \
        "$LACT" "$LA177D/main.swift" 2>"$LA177D/err.log" \
   && [ "$("$LA177D/ext_test" 2>/dev/null)" = "LIVE_EXT_PASS" ]; then
  ok "LA177-1 系统侧结束调度表驱动全过（清账/在飞保留/无幻影 end/再 start/负对照）"
else
  bad "LA177-1 系统侧结束调度表驱动失败（swiftc=$SWIFTC173，详见编译/运行输出）"
  sed 's/^/    LA177-1: /' "$LA177D/err.log" | head -5
  "$LA177D/ext_test" 2>/dev/null | sed 's/^/    LA177-1: /' | head -5
fi
rm -rf "$LA177D"
# LA177-2 系统侧结束接线锁：状态观察恰一处（activityStateUpdates）、收敛单点定义一
# +调用二（观察回调 + 主线程兜底转发）、纯核心 externalEnded 定义一 + 壳层调用二（系统侧收敛+开关关消退，2026-12-31 [461] 改判）、
if census @f "$LIVEOPS" 'activityStateUpdates' =1 'private func reconcileSystemEnded' =1 \
   'self?.reconcileSystemEnded(' P \
   'bridgeScheduler.externalEnded()' =2 'BRIDGE live end reason=system' P @f "$LACT" 'func externalEnded' =1 \
   && [ "$(cntF 'reconcileSystemEnded' "$LIVEOPS")" -eq $(( $(cntF 'private func reconcileSystemEnded' "$LIVEOPS") + $(cntF 'self?.reconcileSystemEnded(' "$LIVEOPS") )) ]; then
  ok "LA177-2 系统侧结束观察 + 收敛单点 + 调度清账接线"
else
  bad "LA177-2 系统侧结束接线漂移（activityStateUpdates=$(grep -c 'activityStateUpdates' "$LIVEOPS") reconcile=$(grep -c 'reconcileSystemEnded' "$LIVEOPS"))"
fi
# LA177-3 relevanceScore 分档锁（设计 §5.5，2026-12-30 全面排查改判 kind 分档）：派生单点恰一、三处 ActivityContent
# 同值写入恰三（start/update/end——漏一处即在内容整体替换下回落 0，本线变异负对照实测摘一处恰红，
# 见报告 §五）。
if census @f "$LIVEOPS" 'static func relevanceScore(' P \
   'case .export, .restore: return 60' P 'case .bridge: return 40' P \
   && [ "$(cntF 'Self.relevanceScore(' "$LIVEOPS")" -gt 2 ] \
   && [ "$(cntF 'context.isStale ? 0.55 : 1' MomentLiveOpsWidget.swift)" -gt 1 ]; then
  ok "LA177-3 relevanceScore kind分档单点 + 三处同源写入 + 陈旧态降透明双面"
else
  bad "LA177-3 relevanceScore 写入漂移（常量=$(grep -c 'static let relevanceScore' "$LIVEOPS") 写入=$(grep -c 'Self.relevanceScore' "$LIVEOPS"))"
fi
echo "[178] 会话驻留层（fix_img_skeleton_audit：0.9.87 真机复报图片块进笔记闪骨架——全链定罪 proven：共享解码缓存 96MB 装不下图篇整集（12–16 fid × 2048 桶 ≤12.6MB ≈ 150–200MB）、NSCache 逐出无保证（真机 4.5 分钟逐出 160 次、两篇交替互冲），行首帧同步直达只认内存命中（0.9.69 决策点）→ 整集级闪占位；Web 等价面 MEDIA_URL_CACHE 进程级无上限、已解析恒同步直达。根治 = MediaDecode 会话驻留层：在席篇 fid 集经 EditorModel init/deinit 登记/注销、三解析汇合点回填强持（成本封顶 pinCostLimit 256MB 按真机图篇分布定容）、探针先驻留后共享缓存、面加载对未收口兴趣键挂等共用预热解析（via=pin）、IMG present 逐面判读行（via/ms/sync）永久在位；组号沿革：本线基于 0.9.87 基线（组至 [174]）编 [175]，与 0.9.88 已发的 BA175/MR176/LA177 撞号，0.9.89 组版定号顺延 [178]（SK178），判据锁值不动）"
# SK178 机制锁（全为结构/接线判据、负对照见报告 §五：摘 begin 调用/摘探针驻留查/摘deinit 任一 →
# 本组恰红）：1 驻留层五件定义各恰一 + 成本令牌恰一；
SK178OUT=$(python3 - "$MDECALL" "$EMODELALL" "$IMGVALL" "$BVIEWSALL" "$UITESTALL" "$IMGCORE" <<'PYEOF'
import sys
md = open(sys.argv[1]).read()
em = open(sys.argv[2]).read()
iv = open(sys.argv[3]).read()
bv = open(sys.argv[4]).read()
ut = open(sys.argv[5]).read()
il = open(sys.argv[6]).read()
bad = []
def chk(name, cond, detail=""):
    print(("SK178 OK " if cond else "SK178 FAIL ")
          + name + (" " + detail if detail else ""))
    if not cond:
        bad.append(name)
for fn in ["pinSessionBegin", "pinSessionEnd",
           "pinPending", "pinWait", "pinSettle"]:
    chk("def_" + fn,
        md.count("static func " + fn) == 1,
        "count=%d" % md.count("static func " + fn))
chk("pinCostLimit",
    il.count("pinCostLimit") == 1
    and "256 * 1024 * 1024" in il)
chk("notePinned_funnels",
    md.count("notePinned(")
    == md.count("static func notePinned(")
    + md.count("notePinned(cacheKey: ck, image: img,")
    + md.count("notePinned(cacheKey: k, image: img,")
    + md.count("notePinned(cacheKey: ck, image: prepared,"),
    "count=%d" % md.count("notePinned("))
chk("probe_def", md.count(
    "static func probeImage(") == 1)
ci = md.find("static func cachedImage(")
chk("cachedImage_via_probe",
    ci >= 0 and "probeImage(" in md[ci:ci + 400])
pi = md.find("static func probeImage(")
chk("probe_checks_pin",
    pi >= 0 and "pinImages[ck]" in md[pi:pi + 700])
ev = md.find("static func evictAllDecoded()")
chk("evict_clears_pin",
    ev >= 0 and "pinImages.removeAll"
    in md[ev:ev + 700])
# prime_pin_remove 改判（feat_media_
# scheduling_4dim，判据不降留账）：prime 的
# 同 id 驻留摘除收敛 MediaDecode.invalidate
# 单点——判据改指 prime 经 invalidate +
pr = md.find("static func prime(")
iv207 = md.find("static func invalidate(fid:")
chk("prime_pin_remove",
    pr >= 0 and "invalidate(fid: fileId)"
    in md[pr:pr + 900]
    and iv207 >= 0 and "pinRemove(cacheKey:"
    in md[iv207:iv207 + 3000])
chk("memory_warning",
    md.count("didReceiveMemoryWarning"
             "Notification") == 1)
i0 = em.find("init(item: MemoItem, "
             "library: Library) {")
i1 = em.find("/// 空段落节点", i0)
init_seg = em[i0:i1] if i0 >= 0 and i1 > i0 else ""
chk("init_begin_once",
    init_seg.count("pinSessionBegin(") == 1)
chk("init_begin_before_prefetch",
    0 <= init_seg.find("pinSessionBegin(")
    < init_seg.find(
        "MediaDecode.prefetch(fileIds: pfIds"))
d0 = em.find("deinit {")
chk("deinit_end_once",
    d0 >= 0 and em[d0:d0 + 300].count(
        "pinSessionEnd(") == 1)
chk("loader_pin_wait",
    md.count("pinPending(") == 2
    and md.count("pinWait(") == 2,
    "pending=%d wait=%d" % (md.count("pinPending("),
                            md.count("pinWait(")))
# 收口字面改判（feat_media_scheduling
# [205]）：pinSettle 随驻留键泛化改源键
# 形，两 prefetch（fid 形/源键形）各一
# 收口——判据由「fid 形字面恰一」改「源
# 下旧 [pf, ev) 段反转为空——判据改两
def pf_seg(start):
    if start < 0:
        return ""
    nxt = md.find("\n    static func ", start + 10)
    return md[start:nxt if nxt > start else len(md)]
pf1 = md.find("static func prefetch(fileIds:")
pf2 = md.find("static func prefetch(sources:")
chk("prefetch_settle",
    pf1 >= 0 and pf2 >= 0
    and pf_seg(pf1).count("pinSettle(sources:") == 1
    and pf_seg(pf2).count("pinSettle(sources:") == 1)
chk("present_lines",
    md.count('"IMG present ') == 2,
    "count=%d" % md.count('"IMG present '))
chk("loader_fields",
    md.count("private(set) var resolvedVia") == 1
    and md.count("private(set) var syncDirect")
    == 1)
chk("face_via_keys",
    iv.count('"via":') >= 2
    and bv.count('"via":') >= 1,
    "iv=%d bv=%d" % (iv.count('"via":'),
                     bv.count('"via":')))
chk("scene_catalog",
    ut.count('"image_bigset_pin_direct"') == 1
    and ut.count(".mediaBig") >= 3,
    "mediabig=%d" % ut.count(".mediaBig"))
sys.exit(1 if bad else 0)
PYEOF
)
SK178CODE=$?
echo "$SK178OUT" | sed 's/^/  /'
if [ "$SK178CODE" = 0 ]; then
  ok "SK178 会话驻留层机制锁全过（驻留五件/回填汇合/探针两层/失效同步/会话接线/挂等/判读面/场景夹具）"
else
  bad "SK178 会话驻留层机制锁漂移（见上 SK178 行）"
fi
echo "[179] 首页滚动性能线（fix_home_scroll_perf，用户 2026-11-30 19:47 全面排查令 + 19:50 纠偏 + 19:51 规模扩围 + 19:54 原生≥Web 立标：量测先行——帧量测器 + 帧内工作分桶（顿帧当窗归因，采样只作线索不作结论）；结构根治三件——距顶量拆独立对象 + 页眉抽子视图（订阅粒度收敛、ListView body 退出滚动关键路径）、liveMemo 索引化（每行 O(N) 线性扫→O(1)）、卡面派生有界缓存（封面探针/摘要/标签/时间戳按内容键命中）；状态栏面只装量测不改行为（翻转判定与时机逐字不动、效果锁定只许等价更优）；规模量测景 home_scroll_perf（13/100/1000 三档 + 定距驱动 + flip 序列 A/B 账）；构建基数随两新文件 62→64 全册改判（计数锁 30 处 + 遍数文 37 处，DT46-6 集合对账派生自动跟随、FontHub 名集增 HomeFloatingHeader）；组号沿革：本线在 0.9.87 基线编 [175]，与 0.9.88 已发的 BA175/MR176/LA177 撞号，0.9.89 组版定号顺延 [179]（SP179），判据与锁值逐字不动）"
# SP179-1 帧量测器在位：类（NSObject，CADisplay-Link target 前提）+ 会话/长帧两行式。
# 改判血统（2026-12-29 红线三）：beginForcedSession/endForcedSession/snapshot
# 核实全仓零调用方（场景取数面从未接线）整删，锁改认其零残留、回潮即红。
if census @f "$HPERF" 'final class ScrollFrameMeter: NSObject' P '"SCROLLPERF session src=' P \
   '"SCROLLPERF frame ms=' P 'func beginForcedSession' =0 'func endForcedSession' =0; then
  ok "SP179-1 帧量测器在位（会话汇总 + 长帧构成，强制会话孤儿已删）"
else
  bad "SP179-1 帧量测器漂移"
fi
# SP179-2 分桶接线全点：五桶各归其位（引擎判定 sbEval / 带采样 sbSample / 图片送达imgMain /
# 距顶发布 publish / 行派生 rows 恰二（listRows + rowSyncSignature 包装）/ 卡
if census @f MomentStatusBarEngine.swift '"sbEval"' P @f MomentStatusBarPixel.swift '"sbSample"' P @f \
   "$MDECALL" '"imgMain"' P @f "$HOMEALL" 'measure("publish")' P \
   'var listRows:' P 'var rowSyncSignature:' P @f "$HPERF" \
   'measure("card")' P \
   && [ "$(cntF 'measure("rows")' "$HOMEALL")" -eq $(( $(cntF 'var listRows:' "$HOMEALL") + $(cntF 'var rowSyncSignature:' "$HOMEALL") )) ]; then
  ok "SP179-2 分桶接线全点（sbEval/sbSample/imgMain/publish/rows×2/card）"
else
  bad "SP179-2 分桶接线缺位"
fi
# SP179-3 订阅粒度拆分 + 负对照：NavState 旧@Published scrollOffset 零残留、独立对象在位、
# 页眉子视图只观察该对象、两 compact 打点钩随迁（HHDR 恰二、HOMEF 零残留——回加
if census @f "$HOMEALL" '@Published var scrollOffset' =0 'let scroll = HomeScrollOffset()' P \
   'HomeFloatingHeader(' P 'APP home compact' =0 @f "$HHDR" 'final class HomeScrollOffset: ObservableObject' \
   P '@ObservedObject var scroll: HomeScrollOffset' P '"APP home compact \(c ? 1 : 0) "' =1F \
   '"APP home compactband "' =1 \
   && [ "$(cntF 'APP home compact' "$HHDR")" -eq $(( $(cntF '"APP home compact \(c ? 1 : 0) "' "$HHDR") + $(cntF '"APP home compactband "' "$HHDR") )) ]; then
  ok "SP179-3 距顶量独立对象 + 页眉子视图 + 打点钩随迁（旧发布零残留）"
else
  bad "SP179-3 订阅粒度拆分漂移"
fi
# SP179-4 行回查索引 + 负对照：liveMemo 走memosVersion 懒重建字典、旧线性扫形态零残留（回加即红）。
if census @f "$HOMEALL" 'final class MemoIndexStore: ObservableObject' P 'memoIndexStore.byId\[id\]' P \
   'library.memos.first { $0.id == id }' =0; then
  ok "SP179-4 liveMemo 索引化（O(1) 查 + 线性扫零残留）"
else
  bad "SP179-4 行回查索引漂移"
fi
# SP179-5 卡派生有界缓存：缓存类 + 键构成（manifestVersion 入键）+ 容量帽 600；调用面 ≥7 行；
# 卡面直接 coverPair 调用零残留（HOMEF 内 coverPair( 恰二 = 定义 + 自检锚
SP179REG="$(awk '/func syncRowRegistry\(\)/,/^    }$/' "$HOMEALL")"
if census @f "$HPERF" 'final class HomeCardDerivations' P 'library.manifestVersion' P \
   'private let cap = 600' P @f "$HOMEALL" '.ago(for:' P \
   'HomeCardDerivations.shared.summary(' P 'HomeCardDerivations.shared.tags(' P \
   'HomeCardDerivations.shared.tagsJoined(' P 'let pair = HomeCardDerivations.shared' P \
   'let cardTags = HomeCardDerivations.shared' P \
   @t SP179REG "$SP179REG" 'coverPair(' =1 \
   && [ "$(cntF 'coverPair(' "$HOMEALL")" -eq $(( $(cntF 'func coverPair(names:' "$HOMEALL") + $(cntF 'static func coverPair(' "$HOMEALL") + $(cntF 'Self.coverPair(nodes:' "$HOMEALL") + $(cntF '$0.coverPair(' "$HOMEALL") + $(cntF 'row.memo.coverPair(' "$HOMEALL") )) ]; then
  ok "SP179-5 卡派生有界缓存（键含清单版本 + 帽 600 + 卡面直调零残留；驻留登记段快照读恰 1）"
else
  bad "SP179-5 卡派生缓存漂移"
fi
# SP179-6 两新文件构建接线（SD141-5 同式）：各 69 遍 + 自有 .o ×2 + primary 在位。
# SP179-6 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# SP179-7 规模量测景退役锁（线 BU2 移除 home_scroll_perf 性能量测景：滚动行为由 sim
# scroll 景 + 本组机制锁承接）：注册表与步表零残留、Perf 文件退役（构建名单恒等归 [16]）。
if census @f "$BSCENALL" '"home_scroll_perf"' A 'homeScrollPerfSteps' A; then
  ok "SP179-7 性能量测景退役零残留（注册/步表）"
else
  bad "SP179-7 性能量测景残留"
fi
# SP179-8 状态栏行为等价锁：判定面逐字不动的静态前提——flip 记行本体在位、armSettle调用恰三（基线值）
# 、采样节流常量在位；本线在引擎/采样两文件只许增量测行（sbEval/
if census @f MomentStatusBarEngine.swift '"STATUSBAR flip surface=' P \
   'func invalidate() { armSettle() }' =1 'private func armSettle()' =1 \
   @f MomentStatusBarPixel.swift '"sbSample"' P \
   && [ "$(cntF 'armSettle()' MomentStatusBarEngine.swift)" -eq $(( $(cntF 'func invalidate() { armSettle() }' MomentStatusBarEngine.swift) + $(cntF 'private func armSettle()' MomentStatusBarEngine.swift) + $(grep -cE '^[[:space:]]*armSettle\(\)$' MomentStatusBarEngine.swift) )) ]; then
  ok "SP179-8 状态栏判定面未动（flip 行 + armSettle 恰三 + 仅增量测）"
else
  bad "SP179-8 状态栏判定面漂移"
fi
echo "[180] 行内公式呈现末环根治（fix_math_display_link：0.9.88 真机实报斜杠插入行内公式回车后整行空白、回首页重进仍空白，状态链 leave/parse/queued/ready/branch 全绿——定罪（排除法）：重进冷挂载首帧即同步消费 ready 构建附件串、不经失效传播仍空白 ⇒ 失效链无罪、bounds 有实测值无罪，断点 = 快照图本身无墨：旧产图机制 didFinish 即快照、ready 不验内容，离屏（-4000）未绘制的空白捕获与真图同路 certify 成 ready；根治 = 整机制替换两件：① 产图验证式收口（在窗内底层 alpha 0 承载 + 绘制等待递增重拍 + ink 墨迹验证、ready 只经验证点写入、空白终败 reason=blank 落红码）② 呈现失效下沉承载（Coordinator 直订 store 终态经单点 swap 交付、MdSegsView @ObservedObject 观察链退役删除、表格单元格同得）；留痕 = MD build 构建行 + attach via 分面 + ready ink 入账 + 行面 display 键（活承载实态注册表）；场景升格 = 斜杠路第一优先 + 各路独立门禁 + 重进格 + disp 期望按产品原文（含字面换行、断言侧裁定）；组号沿革：本线自编 [178]，0.9.89 组版在他线已占 [178]/[179]、0.9.90 组版定号顺延 [180]、锁值/判据一字不动）"
# MD180-1 承载直达交付（机制锁）：Coordina-tor 直订 store $version + via=store 换串 +swap
# 单点（attributedText 赋值点恰二 =makeUIView 首设 + swap，updateUIView 无自
if census @f "$MDVIEWSALL" 'func attach(to tv' P '\$version' P 'via: "store"' P 'static func swap' =1 \
   'func makeUIView(' P 'static func swap(_ tv: UITextView,' P \
   && [ "$(cntF 'tv.attributedText = attr' "$MDVIEWSALL")" -eq $(( $(cntF 'func makeUIView(' "$MDVIEWSALL") - $(cntF 'struct WindowFrameProbe' "$MDVIEWSALL") + $(cntF 'static func swap(_ tv: UITextView,' "$MDVIEWSALL") )) ]; then
# 改判血统（2026-12-29 A 案）：WindowFrameProbe
# 宿主探针 makeUIView 非文本承载首设，公式
# 扣除探针数，承载赋值点恰二口径不变。
  ok "MD180-1 承载直达交付（Coordinator 直订 + swap 单点）"
else
  bad "MD180-1 直达交付漂移（swap=$(grep -c 'static func swap' "$MDVIEWSALL") assign=$(grep -c 'tv.attributedText = attr' "$MDVIEWSALL"))"
fi
# MD180-2 旧观察链退役（零残留锁）：MdSegs-View 的 mathStore 观察全文件零残留——观察链回潮（重加
# @ObservedObject）即红。
if census @f "$MDVIEWSALL" 'mathStore' =0; then
  ok "MD180-2 MdSegsView 观察链退役零残留"
else
  bad "MD180-2 观察链残留（mathStore=$(grep -c 'mathStore' "$MDVIEWSALL"))"
fi
# MD180-3 验证式收口（ink 门）改判（refactor_math_jsc_svg §3.6/E3）：ink门随 store 迁出保留于
# $MSTORE——inkPixels+ blank 记行/reason + ready 行 ink 入账；
if census @f "$MSTORE" 'static func inkPixels' P 'if ink > 0' P 'MATH inline blank' P 'reason = "blank"' P \
   'ink=\\(ink)' P @f "$MDVIEWSALL" 'x: -4000' =0; then
  ok "MD180-3 验证式收口（ink 门 + 栅格验墨）"
else
  bad "MD180-3 ink 门漂移（x:-4000=$(grep -c 'x: -4000' "$MDVIEWSALL"))"
fi
# MD180-4 呈现判读面：注册表 + 模型读面 +行面 display 键 + 承载同步点 ≥3（make/update/直达换串）。
if census @f "$MDVIEWSALL" 'final class MdDisplayRegistry' P \
   'context.coordinator.attach(to: tv, parent: self)' =1 \
   'MdAnchorRegistry.shared.rebind(' P 'via: "store") {' =1 \
   @f "$EMODELALL" 'func mdDisplaySurfaceState' P @f "$EVIEWALL" '"display": {' P \
   && [ "$(cntF 'MdDisplayRegistry.shared.sync' "$MDVIEWSALL")" -eq $(( $(cntF 'context.coordinator.attach(to: tv, parent: self)' "$MDVIEWSALL") + $(cntF 'MdAnchorRegistry.shared.rebind(' "$MDVIEWSALL") + $(cntF 'via: "store") {' "$MDVIEWSALL") )) ]; then
  ok "MD180-4 display 判读面（注册表 + 行面键 + 同步点）"
else
  bad "MD180-4 判读面漂移（sync=$(grep -c 'MdDisplayRegistry.shared.sync' "$MDVIEWSALL"))"
fi
# MD180-5 呈现构建留痕：MD build 构建行 +步记录 diag 过滤含 MATH/MD 前缀（新留痕桥读可达）。
if census @f "$MDVIEWSALL" 'MD build' P 'logBuildIfMath' P @f "$UITESTALL" '"MATH "' P '"MD "' P; then
  ok "MD180-5 MD build 构建行 + 步记录 MATH/MD 可达"
else
  bad "MD180-5 构建留痕缺件"
fi
# MD180-6 场景独立门禁（序锁 + 结构锁）：continueOnFailure 机制在位、斜杠步先于对照步、重进格在册、
# disp 期望按产品原文（含字面换行）、display 断言名在册。
SL180=$(grep -n 'gated(slashStep())' "$UITESTALL" | head -1 | cut -d: -f1)
CT180=$(grep -n 'gated(controlStep())' "$UITESTALL" | head -1 | cut -d: -f1)
if census @f "$UITESTALL" 'continueOnFailure' P 'static func reentryStep' P '"\n\\frac{a}{b}\n=ready"' PF \
   'x_display_attach' P 'reentry_display' P && [ -n "$SL180" ] && [ -n "$CT180" ] \
   && [ "$SL180" -lt "$CT180" ]; then
  ok "MD180-6 场景独立门禁（斜杠第一 + 重进格 + disp 原文期望）"
else
  bad "MD180-6 场景结构漂移（slash=$SL180 control=$CT180）"
fi
echo "[181] 诊断覆盖普查锁（feat_diag_coverage_census：用户 2026-11-21 硬规矩「每个功能模块、每个页面都要接入诊断日志」+ 2026-11-26 原生与 Web 全面对齐令——此前覆盖靠记性分批补，公式上屏环无判读面致同症三轮返工（2026-11-30 用户追问「没落地？」）；本组把覆盖改判为构造强制：声明真值源 = MomentDiagCoverage.swift 的 DiagCoverage.entries（模块 × 文件/注册面/探针/记行锚/判读键/失败面），普查以源码为另一真值源双向对账——文件认领恰一、注册面认领恰一、探针认领恰一、记行锚行首词界实存、判读键实存于面 state 字典、无 warn/error 记行点的模块 failNote 必填、豁免模块 exempt+cover 必填；新模块/新页面/新文件不入清单即红。覆盖矩阵与判读法全文见 docs/reports/diag_coverage_census.md；组号沿革：本线自编 [178]，0.9.90 组版定号顺延 [181]（[178]/[179] 已由 0.9.89 占用、[180] 同车 MD 线），锁值/判据一字不动）"
DCOV=MomentDiagCoverage.swift
# DC181-1 构建接线：新文件 69 遍（各遍清单恰一，与全仓文件同遍数；DC120-4 先例）。
# DC181-1 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# DC181-2 全量普查本体（python）：清单解析 ×源码普查（文件/面/探针认领 + 记行锚 + 判读键 +
# 失败面规则）。变异负对照（本线实测，见报告 §五）：摘除任一条目 → 文件认领恰红记行前缀 →
# 锚恰红一（行首词界判据防 enterX
DC181OUT=$(python3 - "$DCOV" all <<'PYEOF'
import glob, os, re, sys
import string as _string
from collections import Counter

MODE = sys.argv[2] if len(sys.argv) > 2 else "all"
problems = []

def read_string(text, i):
    if text.startswith('"""', i):
        j = text.find('"""', i + 3)
        if j < 0: j = len(text)
        return text[i + 3:j], min(j + 3, len(text))
    j = i + 1; buf = []
    while j < len(text):
        c = text[j]
        if c == "\\":
            if j + 1 < len(text) and text[j + 1] == "(":
                depth = 1; j += 2
                while j < len(text) and depth > 0:
                    if text[j] == '"':
                        _, j = read_string(text, j); continue
                    if text[j] == "(": depth += 1
                    elif text[j] == ")": depth -= 1
                    j += 1
                buf.append("\x00"); continue
            buf.append(text[j + 1] if j + 1 < len(text) else "")
            j += 2; continue
        if c == '"':
            return "".join(buf), j + 1
        buf.append(c); j += 1
    return "".join(buf), j

def literals(text):
    out = []; i = 0; n = len(text); line = 1
    while i < n:
        c = text[i]
        if c == "\n": line += 1; i += 1; continue
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i); i = n if j < 0 else j; continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            j = text.find("*/", i + 2)
            if j < 0: break
            line += text[i:j + 2].count("\n"); i = j + 2; continue
        if c == '"':
            lit, ni = read_string(text, i)
            out.append((lit, i, ni, line))
            line += text[i:ni].count("\n"); i = ni; continue
        i += 1
    return out

def paired(text, open_idx, oc, cc):
    depth = 0; i = open_idx
    while i < len(text):
        c = text[i]
        if c == '"':
            _, i = read_string(text, i); continue
        if c == oc: depth += 1
        elif c == cc:
            depth -= 1
            if depth == 0: return i
        i += 1
    return len(text)

def call_spans(text, pat):
    return [(m.start(), paired(text, m.end() - 1, "(", ")"))
            for m in re.finditer(pat, text)]

# ── 清单解析 ──
cov = open(sys.argv[1], encoding="utf-8").read()
entries = []
for m in re.finditer(r"DiagCoverageEntry\(", cov):
    en = paired(cov, m.end() - 1, "(", ")")
    seg = cov[m.start():en + 1]
    e = {}
    def field_str(name):
        mm = re.search(name + r":\s*", seg)
        if not mm: return ""
        q = seg.find('"', mm.end())
        if q < 0: return ""
        val, _ = read_string(seg, q)
        return val
    def field_arr(name):
        mm = re.search(name + r":\s*\[", seg)
        if not mm: return []
        br = seg.find("[", mm.start())
        en2 = paired(seg, br, "[", "]")
        return [v for v, _, _, _ in literals(seg[br:en2 + 1])]
    e["module"] = field_str("module")
    e["files"] = field_arr("files")
    e["surfaces"] = field_arr("surfaces")
    e["probes"] = field_arr("probes")
    e["anchors"] = field_arr("anchors")
    e["readout"] = field_arr("readout")
    e["failNote"] = field_str("failNote")
    e["exempt"] = field_str("exempt")
    e["cover"] = field_str("cover")
    entries.append(e)
if not entries:
    problems.append("manifest empty/unparseable")

texts = {}
for p in sorted(glob.glob("*.swift")):
    texts[os.path.basename(p)] = open(p, encoding="utf-8").read()

# ── 面普查：注册面 id + state 键 ──
def dict_keys(text, br):
    en = paired(text, br, "[", "]")
    seg = text[br:en + 1]
    keys = []
    depth = 0; i = 0
    while i < len(seg):
        c = seg[i]
        if c == '"':
            val, ni = read_string(seg, i)
            if depth == 1:
                j = ni
                while j < len(seg) and seg[j] in " \t\n": j += 1
                if j < len(seg) and seg[j] == ":":
                    keys.append(val)
            i = ni; continue
        if c == "[": depth += 1
        elif c == "]": depth -= 1
        i += 1
    return keys

surf_keys = {}
for fname, text in texts.items():
    for m in re.finditer(r"UITestSurfaceEntry\(", text):
        en = paired(text, m.end() - 1, "(", ")")
        seg = text[m.start():en + 1]
        idm = re.search(r'id:\s*"', seg)
        if not idm:
            problems.append(
                f"surface without literal id @{fname}")
            continue
        sid, _ = read_string(seg, seg.find('"', idm.start()))
        keys = set()
        sm = re.search(r"state:\s*", seg)
        # 线N改判：权限面判读键认PermItem声明表id派生
        if "PermItem.table.map" in seg:
            perm = texts.get("MomentPermissions.swift", "")
            keys |= set(re.findall(r'PermItem\(kind: \.\w+, id: "([^"]+)"', perm))
            keys |= set(re.findall(r'id: "([a-z_]+)",\n\s+titleKey: "perm\.', perm))
        if sm:
            rest = seg[sm.end():]
            if rest.startswith("["):
                br = seg.find("[", sm.start())
                keys |= set(dict_keys(seg, br))
            else:
                im = re.match(r"(\w+)", rest)
                if im:
                    ident = im.group(1)
                    dm = re.search(
                        r"(?:var|let) " + ident + r"\b[^=\n]*=\s*\[",
                        text)
                    if dm:
                        br = dm.end() - 1
                        keys |= set(dict_keys(text, br))
                    for wm in re.finditer(
                            re.escape(ident)
                            + r'\["([^"]+)"\]\s*=', text):
                        keys.add(wm.group(1))
        surf_keys.setdefault(sid, set()).update(keys)

# ── 探针普查 ──
# 取材改判（上帝文件第二轮拆分 D 道）：UITestProbes
# 迁 MomentBridgeUITestProbes.swift，普查取材随迁
# （判据不变：ids 字面全集与清单双向恰一）。
probe_ids = []
bt = texts.get("MomentBridgeUITestProbes.swift", "")
pm = re.search(r"enum UITestProbes\b", bt)
if pm:
    im = re.search(r"static let ids\s*=\s*\[", bt[pm.start():])
    if im:
        br = bt.find("[", pm.start() + im.start())
        en = paired(bt, br, "[", "]")
        probe_ids = [v for v, _, _, _ in
                     literals(bt[br:en + 1])]
if not probe_ids:
    problems.append("UITestProbes.ids unparseable")

if MODE in ("all", "census"):
    # 文件认领恰一
    allfiles = sorted(texts.keys())
    claimed = [f for e in entries for f in e["files"]]
    cc = Counter(claimed)
    for f in allfiles:
        if cc.get(f, 0) != 1:
            problems.append(
                f"file claim {f} x{cc.get(f, 0)}")
    for f in claimed:
        if f not in texts:
            problems.append(f"phantom file {f}")
    # 面认领恰一（双向）
    msurf = [s for e in entries for s in e["surfaces"]]
    sc = Counter(msurf)
    for s in sorted(set(list(surf_keys) + msurf)):
        if sc.get(s, 0) != 1 or s not in surf_keys:
            problems.append(
                f"surface claim {s} manifest x{sc.get(s, 0)}"
                f" code {'yes' if s in surf_keys else 'no'}")
    # 探针认领恰一（双向）
    mprobe = [p for e in entries for p in e["probes"]]
    pc = Counter(mprobe)
    for p in sorted(set(probe_ids + mprobe)):
        if pc.get(p, 0) != 1 or p not in probe_ids:
            problems.append(
                f"probe claim {p} manifest x{pc.get(p, 0)}"
                f" code {'yes' if p in probe_ids else 'no'}")
    # 模块名唯一
    mc = Counter(e["module"] for e in entries)
    for mod, n in mc.items():
        if n != 1:
            problems.append(f"module dup {mod} x{n}")

if MODE in ("all", "depth"):
    for e in entries:
        mod = e["module"]
        if e["exempt"]:
            if not e["cover"]:
                problems.append(f"{mod}: exempt w/o cover")
            continue
        lits = []
        sites = 0; warnerr = 0
        for f in e["files"]:
            text = texts.get(f, "")
            for a, b in call_spans(
                    text,
                    r"DiagLog\.shared\.(?:log|logOnce|logErrorOnce)\("):
                span = text[a:b + 1]
                sites += 1
                if re.search(r"\.(?:error|warn)\b", span):
                    warnerr += 1
                lits.extend(
                    v for v, _, _, _ in literals(span))
        if sites == 0:
            problems.append(f"{mod}: zero diag sites")
        def anchor_hit(a):
            # 锚 = 记行字面量的行首词组：须有字面量
            # 以锚开首且锚尾成词界（锚尾非 ASCII 字
            # 母、或其后非 ASCII 字母、或字面量恰止
            # 于锚）——防 RECYCLE enterX 式前缀漂移
            # 以子串蒙混（变异负对照实证）。
            for L in lits:
                if not L.startswith(a):
                    continue
                if len(L) == len(a):
                    return True
                if not (a[-1].isascii() and a[-1].isalpha()):
                    return True
                if L[len(a)] not in _string.ascii_letters:
                    return True
            return False
        for a in e["anchors"]:
            if not anchor_hit(a):
                problems.append(f"{mod}: anchor missing {a!r}")
        if not e["anchors"]:
            problems.append(f"{mod}: no anchors declared")
        if warnerr == 0 and not e["failNote"]:
            problems.append(
                f"{mod}: no warn/error site and no failNote")
        for r in e["readout"]:
            if "#" not in r:
                problems.append(f"{mod}: bad readout {r!r}")
                continue
            sid, key = r.split("#", 1)
            if sid not in e["surfaces"]:
                problems.append(
                    f"{mod}: readout surface undeclared {sid}")
            elif key not in surf_keys.get(sid, set()):
                problems.append(
                    f"{mod}: readout key missing {r}")

if problems:
    for p in problems:
        print("DC181 " + p)
    sys.exit(1)
print("DC181 OK")
PYEOF
)
if [ "$DC181OUT" = "DC181 OK" ]; then
  ok "DC181-2 诊断覆盖普查全过（24 模块 × 文件/面/探针/锚/判读键/失败面双向对账）"
else
  bad "DC181-2 诊断覆盖普查漂移：$DC181OUT"
fi
# （退役存根：无断言。）
echo "[218] 回收站自动清理 + 容量感知（impl_recycle_autopurge_20261203，产品项 P-11：待删超 30 天启动自动定删——计划经纯核、执行只走现行定删漏斗 commitPendingDeletion、不新开删除路径；开关默认开可关；回收页容量 = 篇数 + 待删独占附件字节，尺寸经 storage attachment_sizes / FFI attachment_sizes_json 单点；与桥快照保留策略不同面不冲突；Web 同规（recycle.rs autopurge 段 + 启动挂点 + persist attachment_size）；锁机制面 + 纯核表驱动行为面，负对照：阈值改值/漏斗旁路/挂点缺失/五语键缺失任一即红）"
RP218OUT=$(python3 - <<'PYEOF'
import json, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
core = rd("MomentPendingDeletion.swift")
dele = rd("MomentLibraryDeletion.swift")
load = rd("MomentLibraryLoad.swift")
binv = rd("MomentRecycleBin.swift")
cover = rd("MomentDiagCoverage.swift")
ffi = rd("../../../crates/ffi/src/lib.rs")
storage = rd("../../../crates/storage/src/lib.rs")
bindings = rd("../bindings/moment_ffi.swift")
web_recycle = rd("../../web/src/recycle.rs")
core_recycle = rd("../../../crates/core/src/recycle.rs")
web_main = rd("../../web/src/main.rs")
web_persist = rd("../../web/src/persist.rs")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RP218-1 纯核三件 + 阈值字面（2026-12-03 合流批
# 改判：源码规范形为跨行写 `Int64 =\n 30 * …`，
# 判据按实测形态对齐、值不变）
need("RP218-1 threshold", "autopurgeThresholdMs: Int64 =\n        30 * 86_400_000" in core)
for tok in ["autopurgePlan", "footprint", "refs(ofRaw", "collectRefs"]:
    need("RP218-1 core:" + tok, tok in core)
# RP218-2 执行面：只走漏斗（removeMemoWithReclaim
# 在删除文件内只许两处——本体定义 + 漏斗
# commitPendingDeletion 内唯一调用；2026-12-03
# 合流批改判：原判据 ==1 与分支自身源码形态不符、
need("RP218-2 funnel-call", "commitPendingDeletion(id: id, armedAtMs: at)" in dele)
need("RP218-2 no-bypass", dele.count("removeMemoWithReclaim") == 2)
need("RP218-2 diag-check+skip", '"RECYCLE autopurge check' in dele and '"RECYCLE autopurge skip readonly' in dele) # 线N合并腾位[280]棘轮
need("RP218-2 key", 'autopurgeDefaultsKey =\n        "recycleAutopurge"' in core
     and "autopurgeDefaultsKey" in dele)
need("RP218-2 footprint-fn", "recycleFootprint()" in dele
     and "attachmentSizesJson" in dele
     and "memoContentSizesJson" in dele)
# RP218-3 启动挂点（全量发布收尾、OrphanSweep 同点其后）
need("RP218-3 hook", "runRecycleAutopurge()" in load
     and load.find("OrphanSweep.runAtLaunch") < load.find("self.runRecycleAutopurge()"))
# RP218-4 回收页 UI：容量行 + 开关 + 记行 + UITest 面
need("RP218-4 capacity", 'Lang.tf("recycle.capacity"' in binv)
need("RP218-4 toggle", '@AppStorage("recycleAutopurge")' in binv
     and '"RECYCLE autopurge_toggle' in binv)
need("RP218-4 uitest", '"bytes"' in binv and '"autopurge"' in binv)
need("RP218-4 coverage", "RECYCLE autopurge check" in cover
     and "settings.recycle#bytes" in cover)
# RP218-5 尺寸单点三段（storage / FFI / bindings；
# fix_recycle_footprint_content 扩内容载荷面同
# 三段：memo_content_sizes / _json / SizesJson）
need("RP218-5 storage", "pub fn attachment_sizes" in storage)
need("RP218-5 ffi", "pub fn attachment_sizes_json" in ffi)
need("RP218-5 bindings", "attachmentSizesJson" in bindings)
need("RP218-5 storage-content", "pub fn memo_content_sizes" in storage)
need("RP218-5 ffi-content", "pub fn memo_content_sizes_json" in ffi)
need("RP218-5 bindings-content", "memoContentSizesJson" in bindings)
# RP218-6 五语键齐（recycle.capacity/autopurge/
# autopurge_note × 5 包）
keys = ["recycle.capacity", "recycle.autopurge",
        "recycle.autopurge_note"]
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.load(open("../../web/lang/%s.json" % code,
                          encoding="utf-8"))
    miss = [k for k in keys if k not in pack]
    need("RP218-6 lang:" + code, not miss)
# RP218-7 Web 同规：Phase 4 消融批改判（2026-12-07）——
# 阈值/计划/占用纯核下沉 core recycle 单源，Web 只再
# 出口、Swift 只 FFI 门面；负对照：Web/Swift 任一侧
# 复活实现体（fn autopurge_plan 定义 / marks.sorted /
# marks.max）即红。执行/挂点/尺寸面判据不变。
need("RP218-7 core-threshold",
     "AUTOPURGE_THRESHOLD_MS: i64 = 30 * 86_400_000" in core_recycle)
need("RP218-7 core-plan", "pub fn autopurge_plan" in core_recycle
     and "pub fn recycle_footprint" in core_recycle)
need("RP218-7 web-reexport",
     "pub(crate) use moment_core::recycle::{" in web_recycle
     and "fn autopurge_plan(" not in web_recycle
     and "fn recycle_footprint(" not in web_recycle)
need("RP218-7 swift-ffi-facade",
     "recycleAutopurgePlan(" in core
     and "recycleCommitVerdict(" in core
     and "recycleLatestId(" in core
     and "recycleRegistrationOrder(" in core
     and "marks.sorted" not in core
     and "marks.max" not in core)
need("RP218-7 web-exec", "pub fn autopurge_at_launch" in web_recycle
     and "autopurge check enabled=" in web_recycle)
need("RP218-7 web-hook", "recycle::autopurge_at_launch" in web_main)
need("RP218-7 web-size", "pub async fn attachment_size" in web_persist)
if problems:
    print("RP218 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RP218 OK")
PYEOF
)
if [ "$RP218OUT" = "RP218 OK" ]; then
  ok "RP218-1..7 结构锁（纯核阈值/漏斗单点无旁路/启动挂点/回收页容量+开关/Diag 覆盖/尺寸三段/五语键/Web 同规）"
else
  bad "RP218 结构漂移：$RP218OUT"
fi
# RP218-8 纯核表驱动（宿主 swiftc 编译MomentPendingDeletion.swift + 内嵌断言体真跑）：引用普查 / 占用独占口径 /
RP218D=$(mktemp -d)
cat > "$RP218D/main.swift" <<'RPEOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) { if !c { failures += 1; print("FAIL \(n)") } }
// Phase 4 消融批改判：autopurgePlan 本体入 core、
// Swift 为 FFI 门面，宿主抽段编译面只余保留登记的
// collectRefs/footprint；到期边界/开关/计划序行为表
// 迁 core recycle 单测 + FFI recycle_ffi_contract。
// 下四桩仅为宿主链接缝（门面符号在位即可编译），
// 本表不调用、不冒充行为证据。
func recycleCommitVerdict(registeredAt: Int64?,
    armedAt: Int64) -> String { "absent" }
func recycleLatestId(ids: [String],
    ats: [Int64]) -> String? { nil }
func recycleRegistrationOrder(ids: [String],
    ats: [Int64]) -> String { "[]" }
func recycleAutopurgePlan(enabled: Bool, ids: [String],
    ats: [Int64], nowMs: Int64) -> [String] { [] }
let raw: [String: Any] = ["doc": [["attrs": ["fileId": "f1"]],
    ["attrs": ["items": [["fileId": "f2"], "f3"]]],
    ["bg": ["fileId": ""]]]]
check(PendingDeletionCore.refs(ofRaw: raw) == ["f1", "f2", "f3"], "refs census")
let fpSizes: [String: Int64] = ["f1": 100, "f2": 50]
let fp = PendingDeletionCore.footprint(
    pendingRefs: ["f1", "f2", "f3"], liveRefs: ["f2"],
    sizes: fpSizes)
check(fp.fids == ["f1", "f3"] && fp.bytes == (fpSizes["f1"] ?? 0), "footprint exclusive + missing size 0")
let fpContent: [String: Int64] = ["m1": 30, "m2": 0, "live9": 999]
let fp2 = PendingDeletionCore.footprint(
    pendingRefs: ["f1", "f2", "f3"], liveRefs: ["f2"],
    sizes: fpSizes,
    pendingIds: ["m1", "m2", "m3"],
    contentSizes: fpContent)
check(fp2.textBytes == fpContent["m1"]
      && fp2.bytes == (fpSizes["f1"] ?? 0) + (fpContent["m1"] ?? 0),
      "footprint content: pending only, empty 0, live excluded")
let fp3 = PendingDeletionCore.footprint(
    pendingRefs: [], liveRefs: [], sizes: [:],
    pendingIds: ["e"], contentSizes: ["e": 0])
check(fp3.bytes == 0 && fp3.textBytes == 0, "footprint empty memo exactly zero")
if failures == 0 { print("RP_CORE_PASS") } else { print("RP_CORE_FAIL \(failures)"); exit(1) }
RPEOF
SWIFTC218=""
for c218 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c218" ] && [ -x "$c218" ]; then
    SWIFTC218="$c218"; break
  fi
done
if [ -n "$SWIFTC218" ] \
   && "$SWIFTC218" -O -o "$RP218D/core_test" \
        "MomentPendingDeletion.swift" "$RP218D/main.swift" 2>"$RP218D/err.log" \
   && [ "$("$RP218D/core_test" 2>/dev/null)" = "RP_CORE_PASS" ]; then
  ok "RP218-8 纯核表驱动全过（普查/占用口径/内容载荷面；autopurge 边界表迁 core/FFI cargo）"
else
  bad "RP218-8 纯核表驱动失败（swiftc=$SWIFTC218）"
  sed 's/^/    RP218-8: /' "$RP218D/err.log" | head -5
  "$RP218D/core_test" 2>/dev/null | sed 's/^/    RP218-8: /' | head -5
fi
rm -rf "$RP218D"

echo
echo "[182] 场景量法定罪修正（fix_scenario_adjudicate，0.9.89 装机桥跑两红：① image_bigset_pin_direct 重进取色逐值相等误判管线舍入（实测偏差 ≤2/通道、夹具无损 PNG 纯色）→ 取色身份改逐通道 ±8 容差带（色板最小通道距 ≥127、绝不串色）；② home_scroll_perf frames_flowed 的 >50 为档位盲常量（驱动 16ms 步进、13 档行程 275.7pt 双向 ≈40 步、满帧仅 39）→ 改帧率口径（帧数/驱动时长 ≥50fps + 帧数下限、短行程退化豁免）；③ footprintAfterSeed 紧贴快照+种子峰值窗、phys_footprint 峰后不即释 → 增落定复读 footprintAfterSettleMB 为驻留判读面。产品代码零改动；组号合流定号 [182]（本线自编 [180] 顺延）、锁值不动）"
# SA182-1 取色容差助手在位：三通道 ±8 比较 +hex 解析（解析失败恒不命中）。
if census @f "$UITESTALL" 'static func toneMatches' P 'abs(a.0 - e.0) <= 8' =1 \
   'abs(a.1 - e.1) <= 8' =1 'abs(a.2 - e.2) <= 8' =1 'private static func toneRGB' P \
   && [ "$(cntF '<= 8' "$UITESTALL")" -eq $(( $(cntF 'abs(a.0 - e.0) <= 8' "$UITESTALL") + $(cntF 'abs(a.1 - e.1) <= 8' "$UITESTALL") + $(cntF 'abs(a.2 - e.2) <= 8' "$UITESTALL") + $(cntF 'abs(x - y) <= 8' "$UITESTALL") )) ]; then
  ok "SA182-1 取色容差带在位（toneMatches 三通道 ±8 + toneRGB）"
else
  bad "SA182-1 取色容差带漂移"
fi
# SA182-2 大图集重进取色走容差口径 + 负对照：BigsetPin 枚举段内 toneMatches 在位、
# 旧逐值相等形态（tone == bigTones 直比）零残留。
if [ "$(awk '/enum UITestScenarioBigsetPin/,/enum UITestScenarioTapMatrix/' "$UITESTALL" | grep -c 'toneMatches')" -ge 1 ] \
   && [ "$(awk '/enum UITestScenarioBigsetPin/,/enum UITestScenarioTapMatrix/' "$UITESTALL" | grep -c 'bigTones\[toneIdx\]' )" -ge 1 ]; then
  ok "SA182-2 重进取色容差口径（BigsetPin 段 toneMatches 在位）"
else
  bad "SA182-2 重进取色口径漂移"
fi
# SA182-3/4 帧率/footprint 量测面退役锁（线 BU2 移除 home_scroll_perf：帧率判据与 footprint
# 双读随景退役，旧帧数常量零残留负对照保留）。
if census @f "$BSCENALL" 'driveFps' A '"frames_flowed"' A 'snap.frames > 50' =0 \
   'footprintAfterSeedMB' A 'footprintAfterSettleMB' A; then
  ok "SA182-3/4 量测面退役零残留（driveFps/footprint 双读随景退役 + 旧帧数常量零残留）"
else
  bad "SA182-3/4 量测面残留漂移"
fi
echo
echo "[184] 诊断覆盖两缺口补齐（feat_diag_gaps_fill：覆盖普查 §四-6/§四-7 登记项，用户 2026-11-30 21:37 批准「都做」——① 天气呈现：WEATHER 记行全链齐但首页天气块当前状态（loading/ok/failed 与数据新旧）无面键 → home.view 增 weather/weatherStale/weatherFail 三键（派生单点 WeatherService.presentState/presentStale/lastFailReason，只报状态不报内容）+ WEATHER present 迁移记行（终局落点签名去重、失败带 reason）；② 视频块呈现：VIDEO 记行齐但块呈现（封面/播放态）无判读位、blockRow branch 只代其半 → editor.blockRow 增 video 键（VideoPresentRegistry 只由活承载 VideoBlockView 登记/注销、读时从活 holder 派生 poster/ready/playing/buffering/failed/nosource，EditorModel.videoSurfaceState 单点）+ VIDEO present 呈现记行（URL/附件两备源点）；两面同步登记 DiagCoverage 清单（home/editor readout + weather/video anchors），与 [181] DC181 普查双向对账成对——摘实存键 DC181 红、摘清单声明本组红；组号合流定号 [184]（本线自编 [182] 按合流序顺延）、锁值/判据一字不动）"
# DG184-1 天气面三键实存（home.view state 字面+ WeatherService 派生单点）。
if census @f "$HOMEALL" '"weather": { weather.presentState }' =1 '"weatherStale": {' =1 '"weatherFail": {' \
   =1 @f "$WEATHER" 'var presentState: String' =1 'var presentStale: Bool?' =1 \
   'private(set) var lastFailReason' =1; then
  ok "DG184-1 天气呈现三键在位（home.view#weather/#weatherStale/#weatherFail + 服务派生单点）"
else
  bad "DG184-1 天气呈现判读位漂移（weather=$(grep -c '"weather":' "$HOMEALL") stale=$(grep -c '"weatherStale":' "$HOMEALL") fail=$(grep -c '"weatherFail":' "$HOMEALL") svc=$(grep -c 'var presentState' "$WEATHER"))"
fi
# DG184-2 天气呈现记行（WEATHER present 两字面+ 清单锚登记恰一）。
if census @f "$WEATHER" '"WEATHER present state=failed "' =1 '"WEATHER present state="' =1 \
   @f "$DCOV" '"WEATHER present"' =1 \
   && [ "$(cntF 'WEATHER present state=' "$WEATHER")" -eq $(( $(cntF '"WEATHER present state=failed "' "$WEATHER") + $(cntF '"WEATHER present state="' "$WEATHER") )) ]; then
  ok "DG184-2 WEATHER present 迁移记行（failed 带 reason/余态两字面 + 清单锚）"
else
  bad "DG184-2 WEATHER present 记行漂移（lit=$(grep -c 'WEATHER present state=' "$WEATHER") cov=$(grep -c '"WEATHER present"' "$DCOV"))"
fi
# DG184-3 视频面键实存（blockRow state 字面 +EditorModel 派生单点 + 注册表登记/注销）。
if census @f "$EVIEWALL" '"video": {' =1 @f "$EMODELALL" 'func videoSurfaceState' =1 @f "$VIDEO" \
   'final class VideoPresentRegistry' =1 'VideoPresentRegistry.shared.register' =1 \
   'VideoPresentRegistry.shared.remove' =1; then
  ok "DG184-3 视频呈现键在位（editor.blockRow#video + 注册表登记/注销 + 派生单点）"
else
  bad "DG184-3 视频呈现判读位漂移（key=$(grep -c '"video": {' "$EVIEWALL") derive=$(grep -c 'func videoSurfaceState' "$EMODELALL") reg=$(grep -c 'final class VideoPresentRegistry' "$VIDEO"))"
fi
# DG184-4 视频呈现记行（VIDEO present 两备源点+ 清单锚登记恰一）。
if census @f "$VIDEO" 'let item = AVPlayerItem(url: u)' =1 'if let fid = block.fileId {' P \
   @f "$DCOV" '"VIDEO present"' =1 \
   && [ "$(cntF 'VIDEO present key=' "$VIDEO")" -eq "$(cntF 'watchItem(item, key: key)' "$VIDEO")" ]; then
  ok "DG184-4 VIDEO present 呈现记行（URL/附件两点 + 清单锚）"
else
  bad "DG184-4 VIDEO present 记行漂移（lit=$(grep -c 'VIDEO present key=' "$VIDEO") cov=$(grep -c '"VIDEO present"' "$DCOV"))"
fi
# DG184-5 清单登记（四判读键声明各恰一——与
# DC181-2 的「声明 ⇒ 实存」反向成对：摘声明本组红、摘实存键 DC181 红）。
if census @f "$DCOV" '"home.view#weather"' =1 '"home.view#weatherStale"' =1 '"home.view#weatherFail"' =1 \
   '"editor.blockRow#video"' =1; then
  ok "DG184-5 两面判读键清单登记齐备（home 三键 + blockRow video 键各恰一）"
else
  bad "DG184-5 判读键清单登记漂移（w=$(grep -c '"home.view#weather"' "$DCOV") ws=$(grep -c '"home.view#weatherStale"' "$DCOV") wf=$(grep -c '"home.view#weatherFail"' "$DCOV") v=$(grep -c '"editor.blockRow#video"' "$DCOV"))"
fi
echo
# ── [185] 改判（2026-12-05，fix_editor_md_
# dual_state，设计 §5.9① + §6.1，R51）：定界符自动闭合整面退役——含公式段回车续行空行提交（2026-12-08 改判）、
# 提交不补闭合（$ 对保护靠派制退役整组改判，血统见设计报告 §六。
echo "[185] DA185 定界符自动闭合退役锁（双态改判）"
if [ ! -f MomentDelimClose.swift ] \
   && [ "$(grep -c 'DelimAutoclose' "$EMODELALL")" = 0 ] \
   && [ "$(grep -c 'DelimClose' "$EMODELALL")" = 0 ] \
   && [ "$(grep -c 'EDIT delim autoclose' "$EMODELALL")" = 0 ] \
   && [ "$(grep -c 'autocloseStep' "$UITESTALL")" = 0 ] \
   && [ "$(grep -c 'delim_close.o' "$SH")" = 0 ] \
   ; then ok "DA185-R 自动闭合整面退役：文件缺席 + 源码/场景/构建零残留"; else bad "DA185-R 自动闭合退役残留"; fi
echo

echo "[186] 显式粗体形态单源收口锁（refactor_bold_single_source，用户 2026-11-30 21:37 批准：(b) 类约 88 处显式粗体散落形态全量收口——普查实测 A 类 SwiftUI .system(size:weight:.bold) 直造 94（app 内 93 + 扩展 1）+ B 类 .weight(.bold) 5（app 内 1 + 扩展 4）+ D 类 descriptor UIFont.Weight.bold 字面 1；收口 = app 内 A 类逐处改走 FontFactory.font(size:weight:)（参数逐字不变、effectiveWeight 对 .bold 恒等、呈现逐值等价）、B 类桥指纹行经工厂 mono 形参、D 类构造逐字迁入工厂新单点 boldVariant(of:)；白名单两处明示——MomentLiveOpsWidget.swift 扩展独立模块（与 Attributes 两文件单独成模块、链不到 app 进程工厂，其 5 处形态为扩展面自有）、MomentEditorView.capsuleHeight 未缩放基准常量（DT36-1 同族：缩放基准本身不可缩放、且只读 lineHeight）；E 类 Marks traitBold 为属性串变体/回读判定机制（基字体经工厂、非字重字面）不在字面收口面、登记在册；组号合流定号 [186]（本线自编 [182] 按合流序顺延）、锁值/判据一字不动）"
# BS186-1 旁路粗体形态普查：a=.system( 跨度含 .bold（SwiftUI 系统字粗体直造）/
# b=.weight(.bold) 出现数 / d=UIFont.Weight.bold 字面，三形态在单点
# （MomentFontFactory.swift）外恒零，唯白名单扩展文件（独立模块链不到工厂）；
# 改判血统 6dd7632d 灵动岛三态适配：a 1→2（徽章字形 + 新增进度环中心字形）、
# b 增展开 center 标题与紧凑步名两面。白名单不抄总数：a 逐锚段（徽章/环）
# 恰一且段外零，b 逐面段禁闭（center 标题面/compactTrailing 三分支面/
# 主屏小组件双面，面数认各面标记派生），d 恒零（descriptor 字面只许工厂）。
# UIFont.systemFont 直造在单点外只许合并导入 +2），基线 108→116，旁路零残留判据波次 2
# 改判（2026-12-07）：Diag trace 档开关行新增一合法工厂粗体出口（DiagView f16 bold 行题，与同卡
# autodel 行同式），116→117 并钉DiagView 粗体出口恰 11 绑血统（spans 口径含 .semibold 子串，trace
# 行前为 10）。
BS186OUT=$(python3 - <<'PYEOF'
import glob, re, sys
problems = []
texts = {}
for path in sorted(glob.glob("*.swift")):
    texts[path] = open(path, encoding="utf-8").read()

def spans_with(t, head, needle):
    n = 0
    for m in re.finditer(re.escape(head), t):
        j = m.end(); depth = 1; k = j
        while k < len(t) and depth:
            if t[k] == "(": depth += 1
            elif t[k] == ")": depth -= 1
            k += 1
        if needle in t[m.start():k]:
            n += 1
    return n

WIDGET = "MomentLiveOpsWidget.swift"
for name, t in texts.items():
    if name == "MomentFontFactory.swift":
        continue
    a = spans_with(t, ".system(", ".bold")
    b = t.count(".weight(.bold)")
    d = t.count("UIFont.Weight.bold")
    if name == WIDGET:
        # 白名单面登记（改判 6dd7632d）：a 出口 = 图标锚双段（徽章/环）各一
        # 字形粗体；b 出口 = center 标题面 + compactTrailing 三分支面
        # （计数/阶段图标/步名）+ 主屏小组件双面（品牌图标/新建入口）。
        # 判据认面标记派生 + 段禁闭：登记段外任一 a/b 即漂移，不抄总数。
        def _seg(start, end=None):
            i = t.find(start)
            if i < 0:
                return ""
            j = t.find(end, i + len(start)) if end else -1
            return t[i:j] if j >= 0 else t[i:]
        _badge = _seg("private struct LiveOpBadge", "\n}\n")
        _ring = _seg("private struct LiveOpRing", "\n}\n")
        _center = _seg("DynamicIslandExpandedRegion(.center)",
                       "DynamicIslandExpandedRegion(.trailing)")
        _ctrail = _seg("} compactTrailing: {", "} minimal: {")
        _home = _seg("struct MomentHomeWidgetView",
                     "struct MomentHomeWidget:")
        _a_faces = [spans_with(s, ".system(", ".bold")
                    for s in (_badge, _ring)]
        _b_faces = [
            (_center.count(".weight(.bold)"),
             _center.count("Text(a.opTitle)")),
            (_ctrail.count(".weight(.bold)"),
             sum(x in _ctrail for x in (
                 "if let total = s.total, total > 0 {",
                 "else if s.phase != .running",
                 "Text(s.stepLabel)"))),
            (_home.count(".weight(.bold)")
             + _home.count("fontWeight(spec)"),
             sum(x in _home for x in (
                 'Image(systemName: "note.text")',
                 "square.and.pencil"))),
        ]
        if (not _badge or not _ring or not _center
                or not _ctrail or not _home
                or _a_faces != [0, 0] or a != sum(_a_faces)
                or any(got != want or want == 0
                       for got, want in _b_faces)
                or b != sum(got for got, _ in _b_faces)
                or d != 0):
            problems.append(
                "widget whitelist drift %s a=%d b=%d d=%d"
                " a_faces=%s b_faces=%s"
                % (name, a, b, d, _a_faces, _b_faces))
    elif a or b or d:
        problems.append(
            "bold bypass residue %s a=%d b=%d d=%d"
            % (name, a, b, d))
# UIFont 直造白名单段：capsuleHeight 基准段
# （取材改判：capsuleHeight 随编辑器页眉拆分
# 迁 MomentEditorHeader.swift，段内计数钉 2
# 与全仓直造总钉 2 不变）。
ev = texts.get("MomentEditorHeader.swift", "")
ci = ev.find("private var capsuleHeight")
cseg = ev[ci:ci + 1300] if ci >= 0 else ""
direct = 0
for name, t in texts.items():
    if name == "MomentFontFactory.swift":
        continue
    direct += t.count("UIFont.systemFont(")
    direct += t.count("UIFont.monospacedSystemFont(")
if ci < 0 or cseg.count("UIFont.systemFont(") != 2 \
        or direct != 2:
    problems.append(
        "UIFont direct whitelist drift (seg=%d total=%d)"
        % (cseg.count("UIFont.systemFont("), direct))
ff = texts.get("MomentFontFactory.swift", "")
if ff.count("static func boldVariant(of font: UIFont)") != 1:
    problems.append("boldVariant definition != 1")
if "UIFont.Weight.bold" not in ff:
    problems.append("boldVariant weight literal missing in factory")
mk = texts.get("MomentMarks.swift", "")
# 2026-12-08 改判：高亮渲染不加粗，Marks 内
# boldVariant 消费归零（工厂定义单点不变）。
if mk.count(".boldVariant(of:") != 0:
    problems.append("Marks boldVariant consumption != 0")
if "mono: Bool = false" not in ff or "mono: mono" not in ff:
    problems.append("factory font mono exit missing")
bs = texts.get("MomentBridgeExtUX.swift", "")
fi = bs.find("Text(pending.fingerprint)")
fseg = bs[fi:fi + 220] if fi >= 0 else ""
if fi < 0 or "FontFactory.font(size: f20" not in fseg \
        or "mono: true" not in fseg:
    problems.append("fingerprint mono factory outlet missing")
# 宿主一期换钥确认标题粗体出口+1，ExtUX 17→18（2026-12-27 改判）
# 改判（2026-12-27 B族清账）：Advanced 9→8/BridgeSettings 12→11（合并页退役粗体行）、
# Language 1→2（HEAD 既存语言名+徽章两出口补钉）、TextSize 2→4（背景/双栏行标题新增）、
# NoteLock 4→6（FW94 两档 semibold 改 bold 入工厂出口）；旁路零判据不变。
_outlet_want = {
    "MomentAttachmentBlocks.swift": 1, "MomentBridgeSettings.swift": 10, "MomentBridgeExtUX.swift": 7, "MomentBridgeScopeEditor.swift": 3, "MomentBridgeAdvanced.swift": 8,
    "MomentBridgePluginSettings.swift": 10,
    "MomentBridgePluginStoreFilter.swift": 3,  # 筛选卡拆分迁移（总数不变）
    "MomentBridgePluginAIUI.swift": 1, "MomentBridgePluginCommands.swift": 4,  # 改判血统（2026-12-31 命令位汇合）：命令段标题粗体出口 +1，旁路零判据不变
    "MomentBlockLayout.swift": 4, "MomentIconPack.swift": 3, "MomentThemeLayoutDetail.swift": 3,  # 改判血统（2026-12-31 美观扩围汇合）：blockLayout/iconPack/themeLayout 详情段题/设为当前/恢复默认/预览题粗体出口入册，旁路零判据不变
    "MomentBridgePluginConfigForm.swift": 7, "MomentBridgePluginTriggerUI.swift": 2,
    "MomentCardBlockView.swift": 2,  # 改判血统（2026-12-31 v2 几何单点）：标题粗体出口随文区组件迁 MomentCardLayout 共用单点，旁路零判据不变
    "MomentCardLayout.swift": 7,  # 改判血统（2026-12-31 disc退役+noteCardLayout 汇合）：圆徽章出口删除、笔记卡预览/详情粗体出口入册，余文区标题+来源胶囊+预览面七出口（正文/预览同认一份）
    "MomentDiagView.swift": 12,  # 诊断分类/导出行粗体+2（2026-12-27 改判；此前条目被行尾注释吞没致 KeyError，逗号/换行修复）
    "MomentCardStyleSettings.swift": 4,  # 改判血统（2026-12-31 v2 几何单点）：预览标题/圆徽章粗体出口随共用组件迁 MomentCardLayout，余段题/设为当前/恢复默认/变体行题四出口；旁路零判据不变
    "MomentExportThemeSettings.swift": 4,  # exportTheme 详情段题/设为当前/恢复默认/预览题四粗体出口（2026-12-31 入册）；旁路零判据不变
    "MomentCardStyleSettings.swift": 4,  # 改判血统（2026-12-31 v2 几何单点）：预览标题粗体出口随共用组件迁 MomentCardLayout，余段题/设为当前/恢复默认/变体行题四出口；旁路零判据不变
    "MomentEditorBlockRow.swift": 1, "MomentEditorHeader.swift": 2,
    "MomentEditorHeaderCapsule.swift": 1, "MomentEditorMenus.swift": 8,
    "MomentEditorViewContent.swift": 2, "MomentEditorViewPanels.swift": 11,
    "MomentExportPanel.swift": 7,  # 2026-12-27格式字形去框退徽章粗体字-2
    "MomentHomeGrid.swift": 8, "MomentHomeGridView.swift": 3,  # SZ216 拆分粗体出口随迁 3
    "MomentHomeGridEmpty.swift": 2, "MomentHomeGridSwipe.swift": 1,
    "MomentHomeHeader.swift": 3, "MomentHomeListRows.swift": 3,
    "MomentHomeMultiSelect.swift": 5, "MomentHomeMultiExportOptions.swift": 1, "MomentMdFace.swift": 2, "MomentNoteLock.swift": 5, "MomentNoteLockFace.swift": 1,  # 笔记锁定遮蔽面粗体出口+3（2026-12-27 合入对账补钉，HEAD 既存漂移）；FW94 semibold 两处改 bold +2
    "MomentPermissionsView.swift": 2,  # 272批chevron小圆单源删 f12 bold 裸字形出口 −1
    "MomentRecycleBin.swift": 9,  # 272批G回收瘦条计数+1
    "MomentRescue.swift": 6,
    "MomentSettings.swift": 1, "MomentSettingsBackup.swift": 9,  # 设置五组重组行迁 Advanced/备份锁定提示（2026-12-27 改判）
    "MomentUserGuide.swift": 2, "MomentSettingsLanguage.swift": 2, "MomentSettingsAdvanced.swift": 7,
"MomentSubpageLayout.swift": 1, "MomentBridgePluginNet.swift": 2,  # 2026-12-28 net 授权段标题/条目 host 粗体出口+2
    "MomentTextSize.swift": 3,
    "MomentBridgeUIDrive.swift": 2, "MomentBridgePluginDetail.swift": 9}  # 线N登记：详情拆分粗体出口随迁PluginDetail/ConfigForm，ExtUX 16→7、TextSize 4→3、Advanced 6→7、PluginSettings 11→10，旁路零判据不变
_outlet_got = {}
for name, t in texts.items():
    if name in ("MomentFontFactory.swift", WIDGET):
        continue
    _n = spans_with(t, "FontFactory.font(", ".bold")
    if _n:
        _outlet_got[name] = _n
outlets = sum(_outlet_got.values())
# 改判（2026-12-08 FailToast 整替徽章）：徽章 4 粗体出口（浮点 ! f12 / 计数 f10 / 面板标题
# f13 / 条目消息 f12）随面板退役，toast 图标/文字均 regular，工厂粗体出口 117→113。
# 改判（2026-12-09 第六合流尾巴批）：原子子编辑面板粗体出口 ×4（标题/
# 变体 chip/取消/保存）+ Duo 竖栏首页搜索钮 ×1，113→118；原子化三期 chip 行粗体出口 ×1，118→119（2026-12-12 合流改判），旁路零判据不变。
# 改判（线 V）：网格左滑钮图标粗体出口 ×1，119→120。
# 改判（线 AI）：日志视窗页自持返回钮粗体出口随页头入 ChromeView 单点退役（DiagView 11→10），120→119。
# 改判（线 BA）：导出子面板层级粗体出口 ×4（组标题/格式小标/分段选中/导出钮）+ 斜杠错误行 ×2（图标/文案），119→125。
# 改判（线 CP）：诊断页库状态组新增 Spotlight 手动自检按钮一合法工厂粗体出口（与同组校验库钮同式），125→126，DiagView 10→11。
if _outlet_got != _outlet_want:
    problems.append("factory bold outlets drift %s" % _outlet_got)
dv_outlets = spans_with(texts.get("MomentDiagView.swift", ""),
                        "FontFactory.font(", ".bold")
if dv_outlets != _outlet_want["MomentDiagView.swift"]:
    problems.append("DiagView bold outlets drift (%d)" % dv_outlets)
if problems:
    print("BS186 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BS186 OK")
PYEOF
)
if [ "$BS186OUT" = "BS186 OK" ]; then
  ok "BS186-1/2 粗体单源普查（旁路三形态单点外零、白名单扩展与基准段钉）+ 单点出口（boldVariant 定义/消费恰一、mono 出口、工厂粗体出口普查钉含 DiagView 出口）"
else
  bad "BS186 粗体单源漂移：$BS186OUT"
fi
echo
echo "[188] 首页封面专用桶/池（fix_cover_bucket：封面 2048 桶 + 独立 96MB 池隔离编辑洪流 / 探针按池身份判读 cover 层 / 失效面同点收口 / EDT-68 场景；组号合流定号 [188]（本线自带 [180] 按合流序顺延）、锁值不动）"
# CV188-1..7（python 普查）：① 封面桶值2048（IMGCORE 纯值面）+ 封面池 96MB 与共享池 96MB 双定容在位
# + 池路由单点laneCache；② 影子接入恰 4（image(for:)/路由判据改判（fix_adjudicate_0993_cells「桶值
# == 封面桶值」判据恒真、两池实为一桶值分池判据全仓零残留、探针单池读 +activeLane 贯穿），
# 判据强度不降（回潮任一形：桶值判据复活/影子摘除/lane 缺省吞
CV188OUT=$(python3 - "$MDECALL" "$IMGCORE" "$IMGVALL" "$HOMEALL" "$UITESTALL" <<'PYEOF'
import sys
mdec = open(sys.argv[1], encoding="utf-8").read()
core = open(sys.argv[2], encoding="utf-8").read()
imgv = open(sys.argv[3], encoding="utf-8").read()
home = open(sys.argv[4], encoding="utf-8").read()
uit = open(sys.argv[5], encoding="utf-8").read()
problems = []
if "static let coverMaxPixel: Double = 2048" \
        not in core:
    problems.append("cover bucket value")
ci = mdec.find("static let coverCache")
cseg = mdec[ci:ci + 700] if ci >= 0 else ""
if "96 * 1024 * 1024" not in cseg:
    problems.append("cover pool cap")
if "totalCostLimit = 96 * 1024 * 1024" \
        not in mdec:
    problems.append("shared pool cap drift")
li = mdec.find("static func laneCache(")
lend = mdec.find("\n    }", li + 10)
lbody = mdec[li:lend] if li >= 0 else ""
if "lane: Lane" not in lbody \
   or "lane == .cover" not in lbody \
   or "coverCache" not in lbody:
    problems.append("lane routing single point")
if "maxPixel == coverMaxPixel" in mdec:
    problems.append("bucket-value routing "
                    "remnant")
_lane_forms = ["池路由影子（laneCache 单点）：池身份",
               "池路由影子（laneCache 单点）：回存入",
               "池路由影子（laneCache 单点）：派生图",
               "static func probeImage("]
if mdec.count("let cache = laneCache(lane: lane)") \
        != sum(mdec.count(x) for x in _lane_forms) \
        or any(x not in mdec for x in _lane_forms):
    problems.append("lane shadow sites drift")
if "enum Lane" not in mdec \
   or "case standard, cover" not in mdec:
    problems.append("lane enum missing")
if "activeLane" not in mdec:
    problems.append("loader lane threading")
pi = mdec.find("static func probeImage(")
pend = mdec.find("\n    static func", pi + 10)
pbody = mdec[pi:pend] if pi >= 0 else ""
if "laneCache(lane: lane)" not in pbody \
   or "cache.object(forKey: ck)" not in pbody \
   or "lane == .cover ? .cover : .cache" \
        not in pbody \
   or "coverCache.object" in pbody:
    problems.append("probe lane by pool identity")
qi = mdec.find("static func prime(")
qend = mdec.find("\n    static func", qi + 10)
qbody = mdec[qi:qend] if qi >= 0 else ""
# prime cover 改判（feat_media_scheduling_
# 4dim，判据不降留账）：封面池失效自 prime
# 体内收敛 MediaDecode.invalidate 单点——
# 判据改指 prime 经 invalidate + invalidate
ivq = mdec.find("static func invalidate(fid:")
ivend = mdec.find("\n    static func", ivq + 10)
ivbody = mdec[ivq:ivend] if ivq >= 0 else ""
if "invalidate(fid: fileId)" not in qbody \
   or "coverCache.removeObject" not in ivbody:
    problems.append("prime cover invalidation")
ei = mdec.find("static func evictAllDecoded(")
eend = mdec.find("\n    static func", ei + 10)
ebody = mdec[ei:eend] if ei >= 0 else ""
if "coverCache.removeAllObjects()" not in ebody:
    problems.append("evict cover pool")
if 'case .cover: resolvedVia = "cover"' \
        not in mdec:
    problems.append("loader via cover")
if "var coverFace: Bool = false" not in imgv:
    problems.append("coverFace decl")
fi = imgv.find("private var faceMaxPixel")
fseg = imgv[fi:fi + 300] if fi >= 0 else ""
if "MediaDecode.coverMaxPixel" not in fseg \
   or "MediaDecode.blockMaxPixel" not in fseg:
    problems.append("face bucket derivation")
fj = imgv.find("private var faceLane")
fseg2 = imgv[fj:fj + 200] if fj >= 0 else ""
if "coverFace ? .cover : .standard" \
   not in fseg2:
    problems.append("face lane derivation")
if imgv.count("lane: faceLane") != imgv.count("loader.load(fileId: fileId,"):
    problems.append("face lane load sites drift")
if home.count("coverFace: true") != 2:
    problems.append("home cover sites != 2")
if uit.count('"cover_bucket_direct"') != 1 \
   or "enum UITestScenarioCoverBucket" \
        not in uit \
   or uit.count("coverProbe() == .cover") < 2:
    problems.append("scenario registration")
if problems:
    print("CV188 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CV188 OK")
PYEOF
)
if [ "$CV188OUT" = "CV188 OK" ]; then
  ok "CV188-1..7 封面桶/池机制（2048 桶 + 96MB 独立池 + 显式 lane 路由影子 4 + 探针单池身份判读 + 失效面对齐 + via=cover + 呈现接线 2 + EDT-68 在册）"
else
  bad "CV188 封面桶/池漂移：$CV188OUT"
fi
echo
echo "[189] 公式成像链整替锁（refactor_math_jsc_svg §3.6：WKWebView 快照链整类退役 → JavaScriptCore + MathJax-SVG + 原生栅格；生产配置硬约束 = mathjax-full 3.2.2 / TeX 定制包表（2026-12-19 包体积线逐包判别、语料复跑不劣化，MJ189-5b 锁）/ SVG fontCache=local / liteAdaptor；本组锁新链机制面——JSC 接线与版本、确定性与度量、五文件退役零残留、裸 & 归一化表驱动、资产对账、store 收口单点、块级同换与判读改判，并续锁自 [183] 迁入的斜杠身份选中与时间账两锁（原 MC183-5/6））"
# MJ189-1 JSC 接线与版本：引擎面 JSContext+ 资产全局名/函数名 + 版本常量；store 以引擎 convert +
# 栅格 rasterize 为作业体；资产自 Bundle mathjax 子目录读入。
if census @f "$MENGINE" 'JSContext' P '__momentMathVersion' P 'momentMathConvert' P \
   'expectedVersion = "3.2.2"' P 'subdirectory: "mathjax"' P @f "$MSTORE" 'MathJaxEngine' P 'MathSvgRaster' \
   P; then
  ok "MJ189-1 JSC 接线（引擎/版本断言/store 作业体）"
else
  bad "MJ189-1 JSC 接线漂移"
fi
# MJ189-2 确定性 + SVG 度量：node 无头跑生产 bundle 探针（同 tex 交错双转字节恒等 +度量恒等且为正）
# ；node 缺失即红（不静默跳过——本机/tree 皆有 node）。
NODE189="$(command -v node 2>/dev/null)"
if [ -n "$NODE189" ] \
   && [ "$("$NODE189" tests/mathcorpus/probe_determinism.mjs assets/mathjax/mathjax-svg.js 2>/dev/null)" = "DETERMINISM PASS" ]; then
  ok "MJ189-2 JSC 确定性 + SVG 度量真值（双转恒等）"
else
  bad "MJ189-2 确定性探针失败（node=$NODE189）"
fi
# MJ189-3 退役零残留（逐文件限定 §3.3）：MDVIEWS +
# 新四文件内旧链符号（网页视图/快照/绘制捕获/入树承载/量测 JS/捕获探针/旧 FFI
# 排版入口/双口径分歧行）恒零。
MJ189Z=1
for f189 in "$MDVIEWSALL" "$MENGINE" "$MRASTER" "$MSTORE" "$MMVIEWS"; do
  if [ "$(grep -E -c 'WKWebView|takeSnapshot|drawHierarchy|hostInViewTree|measureJS|MathCaptureProbe|renderMathml|inkdiverge' "$f189")" != 0 ]; then
    MJ189Z=0
  fi
done
if [ "$MJ189Z" = 1 ]; then
  ok "MJ189-3 旧链符号五文件零残留"
else
  bad "MJ189-3 旧链符号残留"
fi
# MJ189-4 裸 & 归一化表驱动：自 $MENGINE awk 提取生产 MathTexNormalize（顶层enum、列 0 收尾）+
# 表驱动 main 以宿主swiftc 编译真跑——7 类用例（环境外裸 &/（负对照见报告）。
MJ189D="$(mktemp -d)"
awk '/^enum MathTexNormalize \{/{f=1} f{print} f&&/^\}/{exit}' "$MENGINE" > "$MJ189D/norm.swift"
cat > "$MJ189D/main.swift" <<'NORMEOF'
import Foundation
var bad = 0
func chk(_ input: String, _ want: String) {
    let got = MathTexNormalize.normalize(input)
    if got != want {
        bad += 1
        print("NORM FAIL \(input) -> \(got) want \(want)")
    }
    if MathTexNormalize.normalize(got) != got {
        bad += 1
        print("NORM IDEMPOTENT FAIL \(input)")
    }
}
chk("a & b", "a \\& b")
chk("&", "\\&")
chk("a \\& b", "a \\& b")
chk("\\text{a & b}", "\\text{a & b}")
chk("\\begin{matrix} a & b \\end{matrix}",
    "\\begin{matrix} a & b \\end{matrix}")
chk("\\begin{align} a &= b \\end{align}",
    "\\begin{align} a &= b \\end{align}")
chk("\\begin{foo} a & b \\end{foo}",
    "\\begin{foo} a \\& b \\end{foo}")
chk("\\begin{matrix} a & \\text{x & y} \\end{matrix}",
    "\\begin{matrix} a & \\text{x & y} \\end{matrix}")
chk("x^2 + y^2", "x^2 + y^2")
print(bad == 0 ? "NORM_TABLE_PASS" : "NORM_TABLE_FAIL")
NORMEOF
SWIFTC189=""
for c189 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c189" ] && [ -x "$c189" ]; then
    SWIFTC189="$c189"; break
  fi
done
if census @f "$MJ189D/norm.swift" 'static func normalize' P && [ -n "$SWIFTC189" ] \
   && "$SWIFTC189" -O -o "$MJ189D/norm_test" "$MJ189D/norm.swift" "$MJ189D/main.swift" 2>"$MJ189D/err.log" \
   && [ "$("$MJ189D/norm_test" 2>/dev/null)" = "NORM_TABLE_PASS" ]; then
  ok "MJ189-4 裸 & 归一化表驱动全过（7 类 + 幂等）"
else
  bad "MJ189-4 归一化表驱动失败（swiftc=$SWIFTC189）"
  sed 's/^/    MJ189-4: /' "$MJ189D/err.log" | head -5
  "$MJ189D/norm_test" 2>/dev/null | sed 's/^/    MJ189-4: /' | head -5
fi
rm -rf "$MJ189D"
# MJ189-5 资产对账：VERSION 首行版本 + 次行 sha256 与产物实算恒等 + 构建拷贝块在位（build-app2.sh
# 拷 mathjax-svg.js 与VERSION 入 .app/mathjax）。
MJ189V1="$(sed -n '1p' assets/mathjax/VERSION)"
MJ189V2="$(sed -n '2p' assets/mathjax/VERSION)"
MJ189SHA="$(sha256sum assets/mathjax/mathjax-svg.js | cut -d' ' -f1)"
MJ189RT="$(python3 -c '
import zlib, hashlib
src = open("assets/mathjax/mathjax-svg.js", "rb").read()
c = zlib.compressobj(9, zlib.DEFLATED, -15)
packed = c.compress(src) + c.flush()
back = zlib.decompress(packed, -15)
print(hashlib.sha256(back).hexdigest(), len(packed))
')"
if census @f "$SH" 'mathjax asset injected' P 'mathjax-svg.js.deflate' P 'cp "$MJXSRC/VERSION" "$APP/mathjax/"' P \
   @f "$MENGINE" 'decompressed(using: .zlib)' P 'withExtension: "deflate"' P \
   && [ "$MJ189V1" = "3.2.2" ] && [ "$MJ189V2" = "$MJ189SHA" ] \
   && [ "${MJ189RT%% *}" = "$MJ189SHA" ]; then
  ok "MJ189-5 MathJax 资产对账（3.2.2 + sha256 + deflate 入包往返恒等）"
else
  bad "MJ189-5 资产对账漂移（v1=$MJ189V1 sha=$MJ189SHA）"
fi
# MJ189-5b 定制包表锁（包体积线 2026-12-19）：打包脚本显式 Packages 表在位、
# AllPackages 导入零残留、未激活死重 physics/setoptions/colorv2 与无面
# configmacros 不入包；action 保留（去除改失败面、非一比一，判别账见
# impl_ipa_size_slim_20261219.md）。包表漂移即红。
MJ189B="../tools/build_mathjax_bundle.mjs"
if census @f "$MJ189B" 'const Packages = \[' P 'tex/AllPackages.js' =0 \
   'PhysicsConfiguration' =0 'SetOptionsConfiguration' =0 \
   'ColorV2Configuration' =0 'ConfigMacrosConfiguration' =0 \
   'ActionConfiguration' P 'MhchemConfiguration' P; then
  ok "MJ189-5b MathJax 定制包表（显式表 + 死重零残留 + action/mhchem 在位）"
else
  bad "MJ189-5b 定制包表漂移"
fi
# MJ189-6 store 收口单点：entries 赋值恰一处（finishCurrent 内）、ready 行 via=jsc、缓存键含
# display 维度；收口分叉即红。
if census @f "$MSTORE" 'entries\[key\] =' =1 'func finishCurrent' P 'via=jsc' P 'display ? 1 : 0' P; then
  ok "MJ189-6 store 收口单点（entries 恰一写 + via=jsc + display 分键）"
else
  bad "MJ189-6 store 收口漂移"
fi
# MJ189-7 斜杠按身份选中（自 MC183-5 迁入续锁，判据不动）：身份步进函数定义形 +斜杠步调用形各一 +
# moveSel 入口在位。
if census @f "$UITESTALL" 'static func selectSlashIdentity' P 'selectSlashIdentity(ctx)' P \
   'panel.actions\["moveSel"\]' P; then
  ok "MJ189-7 斜杠按身份选中（moveSel 步进 + selAct 直读命中）"
else
  bad "MJ189-7 斜杠身份选中漂移（def=$(grep -c 'static func selectSlashIdentity' "$UITESTALL") call=$(grep -c 'selectSlashIdentity(ctx)' "$UITESTALL"))"
fi
# MJ189-8 时间账与拆步（自 MC183-6 迁入续锁 + 等待口径改判 E17）：推导常数mathSettleMs =
# 3000（成像链口径）+branchSettleMs + 对照二步在位。
if census @f "$UITESTALL" 'static let mathSettleMs = 3000' P 'static let branchSettleMs' P \
   'static func controlRestStep' P 'gated(controlRestStep())' P; then
  ok "MJ189-8 时间账收口（mathSettleMs=3000 + 对照拆二步）"
else
  bad "MJ189-8 时间账/拆步漂移"
fi
# MJ189-9 块级同换 + 判读改判 + 普查锚：块级呈现以 display 入 store、行面块级支以 peek(display)
# 读态、UITEST 旧 =display期望零残留；普查清单 md 锚含 MATH jsc
if census @f "$MMVIEWS" 'display: true' P @f "$EMODELALL" 'display: true' P @f "$UITESTALL" '=display"' =0 \
   @f MomentDiagCoverage.swift 'MATH jsc init' P 'MATH probe' =0 'inkdiverge' =0; then
  ok "MJ189-9 块级同换 + 判读改判 + 普查锚改判"
else
  bad "MJ189-9 块级/判读/普查锚漂移"
fi
echo "[193] 背景过渡闪白根治（fix_bg_transition_flash：extend 条带备妥改同步单点——旧异步派生在缓存路击穿「延展未就位整幅不呈现」契约（本体先亮、上下缺口露底色、窗口恰落开篇过渡首帧附近，真机实报 10–20ms 苍白闪）；备妥点即落定点、本体与两带同帧在位，取材/模糊/羽化/填充判据逐值不变；组号 [193]（[190]–[192] 为 0.9.93 同车三线占用、本线预占免合流改判））"
# BGF193-1 同步备妥单点：prepareExtend 段内同步 extendStrips + mountExtend、异步分发零在位；
# extendRequestedGen 全文件零残留。
if census @f "$IMGVALL" 'extendRequestedGen' =0 \
   && awk '/private func prepareExtend/,/private func mountExtend/' "$IMGVALL" | grep -q 'MediaDecode.extendStrips' \
   && awk '/private func prepareExtend/,/private func mountExtend/' "$IMGVALL" | grep -q 'mountExtend(' \
   && ! awk '/private func prepareExtend/,/private func mountExtend/' "$IMGVALL" | grep -q 'DispatchQueue'; then
  ok "BGF193-1 条带同步备妥单点（落定点同帧装入 + 异步代次零残留）"
else
  bad "BGF193-1 条带备妥时序漂移（async 回潮或单点丢失）"
fi
# BGF193-2 探针读面：背景层亮度/形态/就绪三读 + 宿主注册面两键 + 在位承载弱引用。
if census @f "$IMGVALL" 'func probeLuminance' P 'var probeFillMode' P 'var probeExtendReady' P @f "$TRANS" \
   '"fillMode"' P '"extendReady"' P 'static weak var active' P; then
  ok "BGF193-2 背景层探针读面（probeLuminance/形态/就绪 + 注册面两键）"
else
  bad "BGF193-2 探针读面漂移"
fi
# BGF193-3 帧采样器与场景：采样器本体 + 校准自证（摘盖一 tick + pale 捕获判据）+ extend 热轮
# 并入 bg_first_entry_flash（线 BU2：bg_transition_flash 独立景零残留负对照）+ BGFLASH 普查锚。
if census @f "$UITESTALL" 'final class BgFlashSampler' P 'cover.removeFromSuperlayer()' P \
   'sampler.paleTicks >= 1' P 'roundsStep(' P 'mode: "extend", rounds: 4' P \
   '\"bg_first_entry_flash\"' =1 @f MomentDiagCoverage.swift '"BGFLASH"' P \
   @f MomentBridgeUITestDriver.swift 'name: "bg_transition_flash"' A; then
  ok "BGF193-3 帧采样器 + 校准负对照 + extend 轮合并登记 + BGFLASH 锚"
else
  bad "BGF193-3 采样器/场景/普查锚漂移"
fi
echo
echo "[190] RA190 roundtrip 窗口锚法与格表裁定（fix_roundtrip_adjudicate_0992，0.9.92 装机判读步 2/4/7 三红裁定：步 2/4 = 计数窗口锚步起始 + settle 逐键墙钟保险丝的量法问题（真机事件全在、迟至步窗外约 20s 落定，步内采样点落在事件之前）；步 7 nt_code = 场景格 caret 与 wants 差一位的格表自相矛盾（产品按规格基线切分无误）。本组锁：动作锚原语与 runner 清锚、两路标锚点、doneOrder 读动作窗、斜杠路 branch 落定级 + 已转段三键合并落定、nt_code caret 对齐值（RA190-5 于 0.9.122 合流门改判：格随自动闭合退役清零、改锁 md_dual_state 未闭合负对照承接）。组号合流定号待组版（本线自编 [190]））"
# RA190-1 动作锚原语：锚字段/标锚/动作窗三件在位 + runner 每步清锚恰一处。
if census @f "$UITESTALL" 'var actionStart: Date?' P 'func markAction()' P 'func actionEntries()' P \
   'ctx.actionStart = nil' =1; then
  ok "RA190-1 动作锚原语（actionStart/markAction/actionEntries + runner 清锚）"
else
  bad "RA190-1 动作锚原语漂移"
fi
# RA190-2 标锚点恰三：斜杠/Done 两路在done 按下前各标一次 + 底表移除刷新景在移除前标一次（窗口内
# derive 落序判读，fix_bg_sheet_remove_stale_r2 增），多标
RA190FILES=(MomentBridgeUITestBgSheet.swift MomentBridgeUITestMath.swift MomentBridgeUITestMathSteps.swift)
if allIn "$UITESTALL" 'ctx.markAction()' \
   && [ "$(cntF 'ctx.markAction()' "$UITESTALL")" -eq "${#RA190FILES[@]}" ] \
   && [ "$(cntG 'ctx.markAction()' "${RA190FILES[@]}")" -eq "${#RA190FILES[@]}" ]; then
  ok "RA190-2 标锚点恰三（slash/done 两路 done 前标锚 + 底表移除景标锚）"
else
  bad "RA190-2 标锚点漂移（n=$(grep -c 'ctx.markAction()' "$UITESTALL")）"
fi
# RA190-3 doneOrder 读动作窗而非步窗：函数体跨度内 actionEntries 在位、windowEntries 零出现。
if awk '/static func doneOrder/,/static func gated/' "$UITESTALL" | grep -q 'ctx.actionEntries()' \
   && ! awk '/static func doneOrder/,/static func gated/' "$UITESTALL" | grep -q 'ctx.windowEntries()'; then
  ok "RA190-3 doneOrder 计数窗锚动作时刻（actionEntries）"
else
  bad "RA190-3 doneOrder 窗口锚漂移（回步窗即红）"
fi
# RA190-4 settle 链形态：斜杠路 branch 落定断言在位 + 已转段三键合并落定（定义/调用各一 + 合并预算
# poll 形）。
if census @f "$UITESTALL" 'slash_branch_state' P 'static func runSlashPlainChecks' =1 \
   'poll(timeoutMs: branchSettleMs' P \
   && [ "$(cntF 'runSlashPlainChecks(' "$UITESTALL")" -eq $(( $(cntF 'static func runSlashPlainChecks' "$UITESTALL") + $(grep -cE '^[[:space:]]*runSlashPlainChecks\(' "$UITESTALL") )) ]; then
  ok "RA190-4 settle 链（branch 落定级 + 三键合并落定单预算）"
else
  bad "RA190-4 settle 链漂移"
fi
# RA190-5 改判（2026-12-05，0.9.122 合流门处置，R51）：nt_code
# 格所测的自动闭合机制已随双态整面退役（370ee693：DelimClose 整删、七格 + 夹具七段同批清零），
# 原字面锁的景的未闭合公式负对照（no_delim_line）承接——负对照在位 + 场景注册在位，承接断链即红。
# 血统：RA190 步 7 裁定（caret 5 格表
if census @f "$UITESTALL" 'no_delim_line' P '"md_dual_state"' P; then
  ok "RA190-5 改判：nt_code 格随自动闭合退役清零、未闭合负对照由 md_dual_state 承接"
else
  bad "RA190-5 承接断链（md_dual_state 未闭合负对照/注册缺失）"
fi
echo
echo "[191] 编辑器聚焦竞态根治（fix_focus_request_revoke：0.9.92 装机判读 fix_roundtrip_adjudicate_0992 §1.3 伴生定罪——斜杠 apply 置下的聚焦请求投递/清账皆异步，done 落在未清账窗口内时残留 focusBlockId 在辞焦后更新轮被重新投递、把已 leave 块拉回编辑（donecapsule expand 键盘重现、branch 恒 editing、须第二次 done）；根治 = 请求生命周期单点 EditorModel.revokePendingFocusRequest（收口即撤销：done 无条件形 + DidEndEditing/deleteBlock 目标限定形——目标限定防误杀拆/并/撤销迁移的新请求），消费面投递/清账形态逐字不动；组号 [191]（[190] 为同车裁定线 RA 组、合流时组版对账））"
# FR191-1 撤销单点本体：EMODEL 内定义恰一处，函数体含三元组清账（
# focusBlockId/pendingCaretOffset/pendingSelection-Length）+ 撤销记行；清账点在 EMODEL 内
FR191BODY="$(awk '/func revokePendingFocusRequest/{f=1} f{print} f&&/^    }$/{exit}' "$EMODELALL")"
# 改判血统（2026-12-15 合流分诊）：清账点实 4（revoke 单点 +
# fallback none + focusClaimExhausted + musicCard 焦点迁移，
# 皆合法异面），旧计数自基线 f8eee36d 即红；改锁命名面恒等防新增漂移。
if census @f "$EMODELALL" 'func revokePendingFocusRequest' =1 \
   'focusBlockId = nil; pendingCaretOffset = nil' =1 @e FR191BODY \
   "$FR191BODY" 'focusBlockId = nil' P 'pendingCaretOffset = nil' P 'pendingSelectionLength = 0' P \
   'if let target, focusBlockId != target' P 'EDIT focus revoke' P \
   && [ "$(cntF 'focusBlockId = nil' "$EMODELALL")" -eq $(( $(grep -cE '^[[:space:]]*focusBlockId = nil$' "$EMODELALL") + $(cntF 'focusBlockId = nil; pendingCaretOffset = nil' "$EMODELALL") )) ]; then
  ok "FR191-1 撤销单点（定义恰一 + 三元组清账 + 目标限定守卫 + 记行 + 清账点恰四）"
else
  bad "FR191-1 撤销单点漂移"
fi
# FR191-2 done 收口：完成单点内先撤销后辞焦（revoke 行序在 sendAction 之前、无条件形via=done）。
# 改判（fix_native_123_verdicts_20261205 件 1，R51）：finishEditing 本体迁
FR191DONE="$(awk '/func finishEditingSession/{f=1} f{print} f&&/^    }$/{exit}' "$EVIEWALL")"
FR191R="$(echo "$FR191DONE" | grep -n 'revokePendingFocusRequest(via: "done")' | cut -d: -f1)"
FR191S="$(echo "$FR191DONE" | grep -n 'sendAction' | cut -d: -f1)"
if [ -n "$FR191R" ] && [ -n "$FR191S" ] \
   && [ "$FR191R" -lt "$FR191S" ]; then
  ok "FR191-2 done 收口（finishEditingSession 先撤销后辞焦）"
else
  bad "FR191-2 done 收口漂移（revoke=$FR191R send=$FR191S）"
fi
# FR191-3 失焦收口：textViewDidEndEditing内目标限定撤销（target = 本块 id）。
FR191END="$(awk '/func textViewDidEndEditing/{f=1} f{print} f&&/^        }$/{exit}' "$ETEXTALL")"
if census @e FR191END "$FR191END" 'revokePendingFocusRequest(' P 'target: parent.block.id' P; then
  ok "FR191-3 失焦收口（DidEndEditing 目标限定撤销）"
else
  bad "FR191-3 失焦收口漂移"
fi
# FR191-4 删除收口：deleteBlock 内目标限定撤销（target = 被删块 id）。
FR191DEL="$(awk '/func deleteBlock/{f=1} f{print} f&&/^    }$/{exit}' "$EMODELALL")"
if census @e FR191DEL "$FR191DEL" 'revokePendingFocusRequest(' P 'target: b.id' P; then
  ok "FR191-4 删除收口（deleteBlock 目标限定撤销）"
else
  bad "FR191-4 删除收口漂移"
fi
# FR191-5 记行登记：撤销记行锚入覆盖普查清单 editor 模块（DC181 双向对账覆盖）。
if census @f MomentDiagCoverage.swift '"EDIT focus revoke"' P @f "$EMODELALL" '"EDIT focus revoke' P; then
  ok "FR191-5 撤销记行 + 普查登记"
else
  bad "FR191-5 记行/登记缺失"
fi
# FR191-6 消费面形态守恒（防消费方补丁回潮）：ETEXT 内 focusBlockId 清账恰一处（didBeginEditing 意图退役），认领耗尽经模型 focusClaimExhausted 单点（I1 改判）、EVIEW 内零清账；投递单点
if census @f "$ETEXTALL" 'focusBlockId = nil' =1 'ed.focusClaimExhausted(' P 'private func consumeFocusRequest' P \
   'private func attemptPendingFocusClaim' P @f "$EVIEWALL" 'focusBlockId = nil' =0; then
  ok "FR191-6 消费面形态守恒（ETEXT 清账恰一 + 耗尽经 focusClaimExhausted 单点 + 投递单点在位）"
else
  bad "FR191-6 消费面漂移（ETEXT nil=$(grep -c 'focusBlockId = nil' "$ETEXTALL") EVIEW nil=$(grep -c 'focusBlockId = nil' "$EVIEWALL")）"
fi
echo
echo "[192] 结转格首跑红裁定锁（fix_carryover_adjudicate，0.9.92 装机首跑两红定级后修场景侧、产品码零改动：① home_scroll_perf 步 3 rows_sync_settled——对账行为「呈现行集变化时才发」的事件行、本步不产生变化，旧步窗等待靠步 2 同步播种阻塞主线程后的对账积压溢入（0.9.89 settle 103ms 即积压），SD 增量组装后积压排空不再可靠、且 count=0 空转必红（run 37ce7d94 实证步 1/2 ms=0、无快照行、步内零对账行）；改锚播种动作起点（步 2 记 seedWindowStart、步 3 自锚回读 DiagLog.today、firstFrameSettleMs 锚同步前移）+ count=0 明示豁免（不空等、量测不记）。② cover_bucket_direct 步 1——判读面为视图级实现面、旧形无任何步建立「夹具卡在视口内」前提（首跑实证：行集含夹具而面零注册、b0 零加载行、探针 miss）；prime/return 改经前提密封（编辑器/dest 先收）+ cover_row_present 行集分开判读 + revealCoverFace 揭示扫掠，判读强度不变。组号合流改判 [192]（本线自编 [191]；[190]=RA190、[191]=FR191 已定号），锁值/判据以本组为准）"
# CA192-1/2 播种锚/豁免口径退役锁（线 BU2 移除 home_scroll_perf：播种锚与 count=0 豁免随景
# 退役，零残留；cover 格二 CA192-3 不动）。
if census @f "$BSCENALL" 'seedWindowStart' A 'settleExempt' A 'homeScrollPerfSteps' A; then
  ok "CA192-1/2 播种锚/豁免口径退役零残留"
else
  bad "CA192-1/2 退役残留漂移"
fi
COVER192="$(awk '/^enum UITestScenarioCoverBucket/,/^enum UITestScenarioTapMatrix/' "$UITESTALL")"
# CA192-3 行集分开判读 + 揭示扫掠定义与两调用点（prime/return 各一）。
if census @t COVER192 "$COVER192" 'cover_row_present' P 'revealCoverFace(ctx) { ok in' P \
   'static func revealCoverFace' P \
   && [ "$(cntT 'revealCoverFace(ctx)' "$COVER192")" -eq "$(cntT 'revealCoverFace(ctx) { ok in' "$COVER192")" ] \
   && [ "$(cntT 'revealCoverFace(ctx)' "$COVER192")" -ge 1 ]; then
  ok "CA192-3 封面行集判读 + 揭示扫掠（prime/return 两调用）"
else
  bad "CA192-3 封面前提密封漂移（reveal=$(printf '%s' "$COVER192" | grep -c 'revealCoverFace(ctx)'))"
fi
# CA192-4 prime 旧裸等退役：封面段内15000ms 轮询只剩洪流相一处。
if census @t COVER192 "$COVER192" 'timeoutMs: 15000' =1; then
  ok "CA192-4 prime 旧裸等退役（15000 仅洪流相）"
else
  bad "CA192-4 裸等残留（n=$(printf '%s' "$COVER192" | grep -c 'timeoutMs: 15000'))"
fi
echo
echo "[194] 0.9.93 装机三格未决裁定锁（fix_adjudicate_0993_cells：格一 roundtrip 步 2 = 公式仓暖缓存前提未立（store 记行每键每进程恰一次、暖态下链事件永不发生，产品无罪）→ slashStep 步首清仓密封，前提由场景自建、断言逐字不变；格二 cover 步 3 = 产品路由错误（laneCache 按桶值分池、双桶同值 2048 判据恒真、两池实为一池 96MB、驻留收编直读错池落空，CV188 锁随机制改判为显式 lane，见 [188] 注）；格三 scroll 步 8 = 参考集口径错位（镜像派生集冒充 storage 真值）→ 真值改 storage 直读 + 差集逐 id 留账 + 镜像分叉降量测；附带格 G3 = undo 景末步补删目标块撤销判读（目标限定负对照同格）。组号 [194]（[193] 为并行线 fix_bg_transition_flash 预占，组版合流时其段落先行、本组随后））"
# AJ194-1 格一清仓钩子 + 步首密封位（钩子摘条目 + 排队两面、调用在 beginMdEdit之前——
# 密封晚于入编辑即与既有渲染相遇、前提不成立）。
AJ194STORE="$(awk '/func evictAllForTex/,/^    }/' "$MSTORE")"
AJ194SLASH="$(awk '/static func slashStep/,/static func reentryStep/' "$UITESTALL")"
AJ194EVICTPOS="$(printf '%s' "$AJ194SLASH" | grep -n 'evictAllForTex("x")' | head -1 | cut -d: -f1)"
AJ194EDITPOS="$(printf '%s' "$AJ194SLASH" | grep -n 'beginMdEdit' | head -1 | cut -d: -f1)"
if census @t AJ194STORE "$AJ194STORE" 'entries = entries.filter' P 'queue.removeAll' P \
   && [ -n "$AJ194EVICTPOS" ] && [ -n "$AJ194EDITPOS" ] && [ "$AJ194EVICTPOS" -lt "$AJ194EDITPOS" ]; then
  ok "AJ194-1 格一清仓密封（store 按 tex 摘条目+排队、slashStep 步首 beginMdEdit 前调用）"
else
  bad "AJ194-1 格一清仓密封漂移（evict=$AJ194EVICTPOS edit=$AJ194EDITPOS）"
fi
# AJ194-2 格二收编池口径 + 封面景探针lane（收编经 laneCache(.standard) 单点、coverProbe 显式 .cover—
# —任一回落直读/缺省，收编与判读即失真）。
if census @f "$MDECALL" 'laneCache(lane: .standard)' =1 \
   && printf '%s' "$(awk '/static func coverProbe/,/^    }/' "$UITESTALL")" | grep -q 'lane: .cover'; then
  ok "AJ194-2 格二收编/探针 lane 口径（收编读 standard 池、封面探针显式 .cover）"
else
  bad "AJ194-2 格二 lane 口径漂移（adopt=$(grep -c 'laneCache(lane: .standard)' "$MDECALL"))"
fi
# AJ194-3 格三真值源（线 BU2 改判：perf 景步 8 退役后，Library 真值面定义恰一为锚，
# 差集/分叉量测随景退役零残留）。
if census @f "$LIBALL" 'func storageParsedItems()' =1 @f "$BSCENALL" 'stagedFirstDiffIds' A 'mirrorDivergenceCount' A; then
  ok "AJ194-3 格三真值面单点（storageParsedItems 恰一 + 量测步零残留）"
else
  bad "AJ194-3 格三真值源漂移"
fi
# AJ194-4 G3 步在册 + 格内四断言（正格撤销判读 + 目标限定负对照 + 记行格）。
AJ194UNDO="$(awk '/^enum UITestScenarioUndoRedo/,/^enum UITestScenarioImageSeated/' "$UITESTALL")"
if census @t AJ194UNDO "$AJ194UNDO" 'static func revokeDeleteStep()' =1 'revokeDeleteStep(),' =1 \
   'g3_other_delete_keeps_request' P \
   'g3_focus_cleared' P 'g3_revoke_logged' P 'via=delete' P \
   && [ "$(cntT 'revokeDeleteStep()' "$AJ194UNDO")" -eq $(( $(cntT 'static func revokeDeleteStep()' "$AJ194UNDO") + $(cntT 'revokeDeleteStep(),' "$AJ194UNDO") )) ]; then
  ok "AJ194-4 G3 删目标块撤销格（undo 景末步：置下→删他块负对照→删目标块撤销+记行）"
else
  bad "AJ194-4 G3 格漂移（revokeDeleteStep refs=$(printf '%s' "$AJ194UNDO" | grep -c 'revokeDeleteStep()'))"
fi
echo
echo "[195] 0.9.94 装机三格未决裁定锁（fix_adjudicate_0994_cells：格一 bg 闪白校准属采样器/应用帧率配置面（DisplayLink 未申请帧率范围 + Info.plist 未声明高刷支持，iPhone 钳 60Hz；用户确认低电量未开、环境压帧排除）→ 采样器显式申请 120Hz + plist 声明键 + 校准分检出/前提两面（premise_unmet 与 pale 检出分开）；格二 cover 步 3 读数 pin 为 pin ∧ cover 并存、探针 pin 先行遮蔽池态（量法）→ 封面探针改池直读 probePoolImage、pin 并存另报，via 语义不动；格三 scroll 步 7 属场景前提（种子 i%25 置顶、夹具首篇开局 pinned，旧形假设未置顶 + 绝对计数归因）→ 基线锚归因 + 期望由掀后实测状态派生 + 复用不变量 built ≤ 2，产品增量机制真机逐值证成、无罪。组号 [195]（[193]/[194] 已占））"
# AJ195-1 格一帧率申请 + 高刷声明 + 校准两面分判（申请在采样器单点 start()、声明键在构建脚本 plist
# 恰一、校准断言名分立 + premise_unmet 标注在位、旧揉
AJ195SAMPLER="$(awk '/final class BgFlashSampler/,/enum BgFlashRounds/' "$UITESTALL")"
# 改判血统（2027-01-01 帧率提示常驻）：申请迁
# FrameRateHint 单源，采样器认 apply(to:)，
# 80-120 构造点在 MomentScrollArm 恰一。
if census @t AJ195SAMPLER "$AJ195SAMPLER" 'FrameRateHint.apply(to:' P @f \
   MomentScrollArm.swift 'CAFrameRateRange(' =1 'minimum: 80, maximum: 120' P 'preferredFrameRateRange' P @f \
   "$SH" 'CADisableMinimumFrameDurationOnPhone' =1 @f "$UITESTALL" 'sampler_detects_gap' P \
   'sampler_rate_premise' P 'premise_unmet' P 'sampler_calibration' A; then
  ok "AJ195-1 格一帧率配置（采样器申请 120Hz + plist 高刷声明 + 校准检出/前提分判）"
else
  bad "AJ195-1 格一帧率配置漂移（range=$(printf '%s' "$AJ195SAMPLER" | grep -c 'preferredFrameRateRange') key=$(grep -c 'CADisableMinimumFrameDurationOnPhone' "$SH"))"
fi
# AJ195-2 格二池直读探针（定义恰一、体内无 pin 咨询——池驻留判读不得再被会话驻留层遮蔽；
# 封面探针经它读 + pin 并存另报在位）。
AJ195POOL="$(awk '/static func probePoolImage/,/^    }/' "$MDECALL")"
if census @f "$MDECALL" 'static func probePoolImage(' =1 @t AJ195POOL "$AJ195POOL" 'laneCache(lane: lane)' P \
   'pinImages' A @f "$UITESTALL" 'static func coverPinEngaged()' =1 'let pin = coverPinEngaged()' =1 \
   && [ "$(grep -cE 'coverPinEngaged\(\)' "$UITESTALL")" -eq $(( $(cntF 'static func coverPinEngaged()' "$UITESTALL") + $(cntF 'let pin = coverPinEngaged()' "$UITESTALL") )) ] \
   && printf '%s' "$(awk '/static func coverProbe/,/^    }/' "$UITESTALL")" | grep -q 'probePoolImage(' \
   && printf '%s' "$(awk '/static func coverProbe/,/^    }/' "$UITESTALL")" | grep -q 'lane: .cover'; then
  ok "AJ195-2 格二池直读（probePoolImage 无 pin 咨询 + coverProbe 池读 + pin 并存另报）"
else
  bad "AJ195-2 格二池直读漂移（pool=$(grep -c 'static func probePoolImage(' "$MDECALL") pinRefs=$(grep -c 'coverPinEngaged' "$UITESTALL"))"
fi
# AJ195-3 格三步 7 退役锁（线 BU2 移除 perf 景：D2 增量机制由 SD187-3 静态锁 + HOME groups
# assemble Diag 锚承接，基线锚量测步零残留）。
if census @f "$BSCENALL" 'assembleCount() > base1' A 'fixtureInRest' A \
   @f MomentDiagCoverage.swift 'HOME groups assemble' P; then
  ok "AJ195-3 D2 机制锚在位（Diag 锚 + 量测步零残留）"
else
  bad "AJ195-3 D2 机制锚漂移"
fi
echo
echo "[196] 0.9.95 装机两格未决裁定锁（fix_adjudicate_0995_cells：格一 cover 步 5 via=disk 属量法前提证伪（注册条目消失≠新一轮 load——加载器跨视图注销/重实现存活、步 5 所读 via 为步 1 首载陈值；run b9ddc88c Diag 时间线对读：注销 …478643/重注册 …478668 后至 run 终零 load 行、run 后新鲜面首载 via=cover sync=1）→ via 分支键改 Diag load 账（会话收口锚 = 末个 IMG pin end 配平、锚后首个 IMG present 定回程 load），coverFaceGone 记账退役零残留；格二 scroll 步 9 editor_settled 超时属判据构造不可达（CREATE settle 只为刚新建的那篇发：Library.createTrace 单槽、EditorModel.init 按 id 认领即清；种子 create() 连铸后槽内只剩末篇痕、本步开 count/2 篇在 count ≥ 3 永等不到，非开篇慢）→ 落定判据改普通开篇证据对（TRANSITION kind=open 行 + 在席登记），openMs 以证据行 ts 量、口径不变。两格产品皆无罪、断言强度不降）"
# AJ196-1 格一 via 改判（分支键 = Diag load 账：pin end 收口锚 + 锚后 IMG present 定回程 load；
# 旧记账退役零残留）。
AJ196RET="$(awk '/static func returnStep/,/enum UITestScenarioTapMatrix/' "$UITESTALL")"
if census @t AJ196RET "$AJ196RET" 'sessionEndAnchor' P 'IMG pin end' P 'returnLoadVia' P 'IMG present fid=' \
   P 'via=cover (return load)' P 'no return load (image ' P @f "$UITESTALL" 'coverFaceGone' =0; then
  ok "AJ196-1 格一 via 改判（pin end 锚 + 锚后首个 IMG present 定回程 load、coverFaceGone 零残留）"
else
  bad "AJ196-1 格一 via 改判漂移（anchor=$(printf '%s' "$AJ196RET" | grep -c 'sessionEndAnchor') gone=$(grep -c 'coverFaceGone' "$UITESTALL"))"
fi
# AJ196-2 格二步 9 退役锁（线 BU2 移除 perf 景：落定判据面由 TRANSITION 产品记行 + 在席登记
# 静态锚承接，场景步零残留）。
if census @f "$BSCENALL" 'open fixture memo' A @f MomentEditorTransitionHost.swift 'TRANSITION id=' P; then
  ok "AJ196-2 落定证据产品锚在位（TRANSITION 记行 + 场景步零残留）"
else
  bad "AJ196-2 落定证据锚漂移"
fi
echo
echo "[197] 语言即时刷新机制锁（fix_i18n_live_refresh：0.9.95 真机实报——语言切走切回后设置页文字大小展开块整块冻结旧语言；定因 = 该子树 body 内经 Lang.t 现读文案却未持 LangStore 观察，父级（SettingsView）重演算时其入参零变更、子树被 SwiftUI 跳过。根治 = 全 App 规矩收口：凡 body 内消费 Lang.t/Lang.tf 的 View/ViewModifier 必持 LangStore 观察（@EnvironmentObject/@ObservedObject），普查 14 处缺失全量补齐（TextSize 三件/块视图六件/EditorHeader/CardEditSheets/BridgeSettings/ChromeView/WatchdogBar/开屏图标）；非 View 消费（SlashCmd/Weather.Now 计算属性、TitleTextField representable 经 updateUIView 刷占位）为裁定豁免、不入本锁。字体跟随审计同批：UIFont 构造单点 FontFactory 不变，锁外白名单仅 capsuleHeight 量测基准 2 处；.system(size:) 无显式 weight 形态经环境 legibility 跟随、不算绕开，带 weight 形态锁外出零。组号 [197]（[196] 已由 0.9.96 线占））"
# IL197-1 消费面观察全覆盖（结构扫描：View/ViewModifier 结构体内含 Lang.t/tf调用 ⟹ 同体内必有
# LangStore 观察声明）。
if python3 - . <<'PYEOF'
import re, sys
from pathlib import Path
root = Path(sys.argv[1])
def structs(text):
    out = []
    for m in re.finditer(
            r'(struct)\s+(\w+)[^{]*\{', text):
        start = m.start(); i = m.end() - 1
        depth = 0; j = i
        while j < len(text):
            if text[j] == '{': depth += 1
            elif text[j] == '}':
                depth -= 1
                if depth == 0: break
            j += 1
        out.append((m.group(2), text[start:j + 1],
                    text[m.start():m.end()]))
    return out
bad = []
for f in sorted(root.glob("*.swift")):
    text = f.read_text(encoding="utf-8")
    for name, body, header in structs(text):
        conf = header[header.find(':'):] \
            if ':' in header else ''
        if not re.search(r'(?<![A-Za-z])View(?![A-Za-z])'
                         r'|(?<![A-Za-z])ViewModifier'
                         r'(?![A-Za-z])', conf):
            continue
        if 'Lang.t(' not in body \
                and 'Lang.tf(' not in body:
            continue
        if not re.search(
                r'@(EnvironmentObject|ObservedObject)'
                r'[^\n]*LangStore', body):
            bad.append(f"{f.name}:{name}")
if bad:
    print("  unobserved Lang consumers:",
          ", ".join(bad))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "IL197-1 Lang 消费面观察全覆盖（View/ViewModifier 内 Lang.t 必持 LangStore 观察）"
else
  bad "IL197-1 有 Lang 消费面缺 LangStore 观察（见上清单）"
fi
# IL197-2 渲染探针 + 面 + 场景步在位。
IL197SLOTS=(textsize.title textsize.value textsize.min textsize.max textsize.follow textsize.more)
if census @f "$TSIZE" '"settings.textsize"' P '"toggleExpand"' P \
   '"fontLegibility"' P @f "$LANGF" 'enum RenderedLangProbe' P @f "$SETALL" '"firstRowRendered"' P @f \
   "$HOMEALL" '"firstGroupTitleRendered"' P \
   @f "$UITESTALL" 'static func languageLiveRefreshStep()' =1 'languageLiveRefreshStep(),' =1 \
   && allIn "$TSIZE" "${IL197SLOTS[@]}" \
   && [ "$(cntF 'RenderedLangProbe.record' "$TSIZE")" -ge "${#IL197SLOTS[@]}" ] \
   && [ "$(cntF 'languageLiveRefreshStep' "$UITESTALL")" -eq $(( $(cntF 'static func languageLiveRefreshStep()' "$UITESTALL") + $(cntF 'languageLiveRefreshStep(),' "$UITESTALL") )) ]; then
  ok "IL197-2 渲染探针/面/场景步在位（textsize 七槽 + gestures/home 回读 + FontHub 三读 + 两跳步）"
else
  bad "IL197-2 探针或场景步缺失（probe=$(grep -c 'RenderedLangProbe.record' "$TSIZE") step=$(grep -c 'languageLiveRefreshStep' "$UITESTALL"))"
fi
# IL197-3 字体构造单点守恒（工厂外 UIFont直造仅 capsuleHeight 量测基准白名单 2 处；
# .system(size:weight:) 显式字重形态外出零）。白名单文件改判：capsuleHeight 随页眉拆分迁计数 2 与
# SYSW 0 判据不变。
FONTOUT=$(for f in ./*.swift; do
  [ "$f" = "./MomentFontFactory.swift" ] \
    && continue
  grep -q 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(' "$f" \
    && echo "$f"
done)
FONTN=$(for f in ./*.swift; do
  [ "$f" = "./MomentFontFactory.swift" ] \
    && continue
  grep -h 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(' "$f"
done | sed 's/^ *//' | grep -v '^//' \
  | grep -c .)
SYSW=$(for f in ./*.swift; do
  [ "$f" = "./MomentFontFactory.swift" ] \
    && continue
  grep -h '\.system(size:[^)]*weight:' "$f"
done | sed 's/^ *//' | grep -v '^//' \
  | grep -c .)
if [ "$FONTOUT" = "./MomentEditorHeader.swift" ] \
   && [ "$FONTN" = 2 ] && [ "$SYSW" = 0 ]; then
  ok "IL197-3 字体构造单点守恒（工厂外直造 = 白名单量测基准 2 处、显式字重 .system 外出零）"
else
  bad "IL197-3 字体单点漂移（out=$FONTOUT n=$FONTN sysw=$SYSW）"
fi

echo "[198] 键值覆盖补全锁（fix_i18n_live_refresh 键值普查：既有 [9] 五语键集合恒等 + 深检 7a 占位符齐平 + 7b 僵尸键（含 D1–D7 动态认领）已锁存量，本组补三处实测缺口——① 值完整性（五包逐值非空、值≠键名本身的未译残留）此前无门；② Swift 引用 ⊆ 包的 [9] 扫描只读两文件，本组扩全域 *.swift；③ Web 引用 ⊆ 包（含 rsx 转义引号形态）此前无门。死键口径以深检 7b 为准（本线窄口径初查 25 键经抽验均为 Web rsx 转义引用，伪影销账）。组号 [198]）"
if python3 - "$LANGDIR" . ../../web/src <<'PYEOF'
import json, re, sys
from pathlib import Path
langdir, appdir, websrc = sys.argv[1:4]
codes = ["zh-CN", "zh-TW", "en-US",
         "ja-JP", "ko-KR"]
packs = {}
for c in codes:
    with open(f"{langdir}/{c}.json",
              encoding="utf-8") as f:
        packs[c] = json.load(f)
keys = set(packs["zh-CN"])
problems = []
for c in codes:
    for k, v in packs[c].items():
        if not isinstance(v, str) or not v.strip():
            problems.append(f"empty:{c}:{k}")
        elif v == k:
            problems.append(f"residue:{c}:{k}")
keyshape = re.compile(
    r'^[a-z][a-z0-9_]*(\.[a-z0-9_]+)+$')
swift_refs = set()
for f in Path(appdir).glob("*.swift"):
    src = f.read_text(encoding="utf-8")
    # 闭合括号紧随字面量才算整键引用；
    # 前缀拼接族（"bridge.scope_" + …）不入。
    for m in re.finditer(
            r'Lang\.tf?\(\s*"([a-z0-9_.]+)"\s*\)',
            src):
        swift_refs.add(m.group(1))
for k in sorted(swift_refs - keys):
    problems.append(f"swift-missing:{k}")
web_refs = set()
pats = [r'i18n::tf?\(\s*"([^"]+)"',
        r'i18n::tf?\(\\"([^\\"]+)\\"']
for f in Path(websrc).rglob("*.rs"):
    src = f.read_text(encoding="utf-8",
                       errors="replace")
    for p in pats:
        for m in re.finditer(p, src):
            if keyshape.match(m.group(1)):
                web_refs.add(m.group(1))
for k in sorted(web_refs - keys):
    problems.append(f"web-missing:{k}")
if problems:
    print("  coverage problems:",
          ", ".join(problems[:20]))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "IL198-1 值完整性 + 双端引用 ⊆ 包（五包逐值非空/无键名残留、Swift 全域与 Web 引用无缺键）"
else
  bad "IL198-1 键值覆盖有缺（见上清单）"
fi
echo
echo "[199] 图文卡种子占位文走键锁（fix_seed_placeholder_i18n，用户 2026-12-01 裁定双端同改走键：图文卡/图文行斜杠建卡的种子占位文旧为双端硬编码字面量落数据——原生 MomentEditorModel 与 Web ops.rs 各一份、恒中文；改判写入时经语言包键 media.imgtext_seed / media.imgtext_row_seed 按当前语言解析（与标题回退 editor.untitled 落盘同式）、落盘仍为纯文本、双端文档形态不变，存量文档已落盘字面量是用户内容不在本锁面。组号 [199]（[197]/[198] 为先行合流的 fix_i18n_live_refresh 占用））"
# SP199-1 字面量零残留（两端落码文件）+
# SP199-2 双端写入点经键解析在位。波次 2 改判（2026-12-07）：种子键本体迁 core源码规格表
# seed_key（imgTextCard/imageTextRow两行），双端写入点改读规格消费面（原生SlashCmds.spec(act)?
# .seedKey、Web slash_source_spec(act).seed_key），键字面量在双端落码面零残留；
# 字面量零残留语义不变。
WEBOPS=../../web/src/editor/ops.rs
# 判据升级 python 精确计数普查（PD73 腾位）。
SP199OUT=$(python3 - "$EMODELALL" "$WEBOPS" MomentEditorModelSlash.swift <<'PYEOF'
import pathlib, sys
em = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
ops = pathlib.Path(sys.argv[2]).read_text(encoding="utf-8")
spec = pathlib.Path(
    "../../../crates/core/src/slash_spec.rs"
).read_text(encoding="utf-8")
# 287 改判：EMODELALL 前段同名 case（高度估算）撞锚，段面改认斜杠执行册直读。
slash = pathlib.Path(sys.argv[3]).read_text(encoding="utf-8")
ios = slash[slash.index('case "imgTextCard", "imageTextRow":'):]
ios = ios[:ios.index('case "musicCard":')]
web = ops[ops.index('"imgTextCard" =>'):]
web = web[:web.index('"musicCard" =>')]
want = [
    (em, "点击输入文字", 0), (em, "点击输入说明文字", 0),
    (ops, "点击输入文字", 0), (ops, "点击输入说明文字", 0),
    (em, "media.imgtext", 0), (ops, "media.imgtext", 0),
    (spec, 'act: "imgTextCard", kind: "card", source_shape: "card_node", source_prefix: "", source_suffix: "", seed_key: "media.imgtext_seed"', 1),
    (spec, 'act: "imageTextRow", kind: "card", source_shape: "card_node", source_prefix: "", source_suffix: "", seed_key: "media.imgtext_row_seed"', 1),
    (ios, "Lang.t(", 1),
    (ios, "SlashCmds.spec(act)?.seedKey", 1),
    (web, "slash_source_spec(act)", 2),
    (web, "s.seed_key", 2),
]
bad = [p for tx, p, n in want if tx.count(p) != n]
print("SP199 FAIL " + ";".join(bad) if bad else "SP199 OK")
PYEOF
)
if [ "$SP199OUT" = "SP199 OK" ]; then
  ok "SP199-1/2 种子占位文字面量双端零残留 + 写入点经 core 规格 seed_key（media.imgtext_seed/media.imgtext_row_seed）解析"
else
  bad "SP199-1/2 种子占位文走键漂移（$SP199OUT）"
fi
# SP199-3 两新键五包齐备（键集等集的整体口径由 [9]/深检/[198] 守，本锁只钉本批两键：五包皆有、
# 值非空、zh-CN 逐字守恒）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
langdir = sys.argv[1]
want = {"media.imgtext_seed": "点击输入文字",
        "media.imgtext_row_seed": "点击输入说明文字"}
ok = True
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    with open(f"{langdir}/{c}.json", encoding="utf-8") as f:
        pack = json.load(f)
    for k, zh in want.items():
        v = pack.get(k)
        if not isinstance(v, str) or not v.strip():
            ok = False
        elif c == "zh-CN" and v != zh:
            ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SP199-3 media.imgtext_seed/media.imgtext_row_seed 五包齐备（非空、zh-CN 逐字守恒）"
else
  bad "SP199-3 种子占位文新键五包不齐"
fi


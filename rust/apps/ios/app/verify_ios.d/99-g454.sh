# verify_ios 分段 99：组 [454] cardLayout v2
# iOS 面（2026-12-31；派单 g453 已被保存
# 提示线占用，改号 g454 避撞）：v2 七令牌
# （badgeStyle/badgePosition/disc/coverSize/
# titleLines 数字/subtitlePosition/spacing）
# version 认 1|2、v1 声明逐字兼容（v1 携
# v2 词忽略）、未知令牌逐字段降级、未知
# version 整表默认；正文/预览几何与胶囊/
# 圆徽章/文区单点（CardLayoutGeometry +
# 共用组件，两面不再各绘一份）；宿主不变
# 量（小封面封顶 compact 隐图标、胶囊避让
# 圆徽章、圆徽章让位胶囊、overlay 底胶囊
# 强制顶部、单行截断宽上限）。disc 缺省
# off 与 docs/向量/Web/core 同表（汇合
# 裁定翻转）：正文只认 v2 disc:on、预览
# v1 恒显保逐像素。负对照：删 v2 词/回旧双实现/
# 抽共用引用合成变异必红。
echo "[454] cardLayout v2令牌+几何单点（负对照：删词/双实现回潮即红）"
ord454=$(python3 - <<'PYEOF'
def read(p):
    try: return open(p).read()
    except Exception: return ""
def code(p):
    return "\n".join(
        ln for ln in read(p).split("\n")
        if not ln.lstrip().startswith("//"))
core = code("MomentCardStyleCore.swift")
layout = code("MomentCardLayout.swift")
card = code("MomentCardBlockView.swift")
settings = code("MomentCardStyleSettings.swift")
tokens = read("MomentTokens.swift")
V2 = ["badgeStyle", "badgePosition", "disc",
      "coverSize", "titleLines",
      "subtitlePosition", "spacing"]
VALS = ["full", "compact", "textOnly", "hidden",
        "coverTopLeading", "coverBottomLeading",
        "tail", "on", "off", "s", "m", "l",
        "belowTitle", "aboveTitle", "regular",
        "roomy"]
def radius_val(name):
    import re
    m = re.search(r"static let " + name
                  + r": CGFloat = ([0-9.]+)", tokens)
    return m.group(1) if m else None
def judge(core, layout, card, settings):
    return {
      # v2 七词与值域在归一单点、版本门 1|2
      "v2_tokens": all(w in core for w in V2)
          and all('"' + v + '"' in core
                  for v in VALS)
          and "declarationVersion" in core
          and "version == 2" in core
          and "static func normalize" in core,
      # 正文解释器认归一单点、无自持 pick 表
      "resolver_single": "CardStyleDeclaration"
              ".normalize" in layout
          and "declarationVersion" in layout
          and "static let layouts" not in layout,
      # 几何单点：两面同认、面内无几何表
      "geometry_single":
          "struct CardLayoutGeometry" in core
          and "CardLayoutGeometry(tokens"
              in card
          and "CardLayoutGeometry(variant"
              in settings
          and "switch tokens.density" not in card
          and "switch variant.density"
              not in settings
          and "switch variant.radius"
              not in settings,
      # 共用组件单点：定义恰一处、两面同认
      "components_single":
          layout.count("struct CardSourceBadgeView")
              == 1
          and layout.count(
              "struct CardCoverOverlayView") == 1
          and layout.count("struct CardTextBlockView")
              == 1
          and "CardCoverOverlayView(" in card
          and "CardCoverOverlayView(" in settings
          and "CardTextBlockView(" in card
          and "CardTextBlockView(" in settings,
      # 旧双实现退役：两面无胶囊/圆徽章自绘
      "no_duplicate_impl":
          "Capsule().strokeBorder" not in card
          and "Capsule().strokeBorder"
              not in settings
          and "glassCircleBadge()" not in card
          and "glassCircleBadge()" not in settings
          and "func sourceBadge" not in card
          and "private var sourceRow" not in card
          and "cover(small:" not in settings,
      # 圆角几何值与 Radius 令牌对账
      "radius_tokens": radius_val("mdImage") == "10"
          and radius_val("cardS") == "22"
          and radius_val("cardL") == "32"
          and "case \"s\": return 10" in core
          and "case \"m\": return 22" in core,
      # 单文件行数上限 1000
      "file_lines": all(
          len(read(p).split("\n")) <= 1000
          for p in ["MomentCardStyleCore.swift",
                    "MomentCardLayout.swift",
                    "MomentCardBlockView.swift",
                    "MomentCardStyleSettings.swift"]),
    }
checks = judge(core, layout, card, settings)
mutants = []
# 删 v2 词必红
for w in V2:
    mutants.append((core.replace(w, "gone"),
                    layout, card, settings))
# 回旧双实现（预览自绘胶囊/正文自绘圆徽章）必红
mutants.append((core, layout, card,
    settings + "\nCapsule().strokeBorder("
    ".white, lineWidth: 1)"))
mutants.append((core, layout,
    card + "\n.glassCircleBadge()", settings))
# 抽共用引用必红
mutants.append((core, layout,
    card.replace("CardTextBlockView(", "Text("),
    settings))
mutants.append((core, layout, card,
    settings.replace("CardCoverOverlayView(",
                     "EmptyView(")))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord454" ] && ok "CC454 v2令牌/几何组件单点/双实现退役" \
  || bad "CC454 缺项：$ord454"
# 行为锁：Swift 核心宿主编译运行全格
CC454D=$(mktemp -d)
cat > "$CC454D/main.swift" <<'CC454EOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) {
    if !c { failures += 1; print("FAIL \(n)") }
}
func decl(_ s: String) -> CardStyleDeclaration? {
    let data = s.data(using: .utf8)!
    let obj = try! JSONSerialization
        .jsonObject(with: data)
    return CardStyleDeclaration.parse(raw: obj)
}
func variant(_ s: String) -> CardStyleVariant {
    decl(s)!.resolve(cardType: "musicCard",
                     host: "y.qq.com")
}
// 缺省全表（disc 缺省 off 同 docs/向量/Web）
let d0 = CardStyleVariant.fallback
check(d0.badgeStyle == "full"
      && d0.badgePosition == "coverTopLeading"
      && d0.disc == "off" && d0.coverSize == "m"
      && d0.titleLines == 2
      && d0.subtitlePosition == "belowTitle"
      && d0.spacing == "regular"
      && d0.version == 1, "v2 defaults")
// v1 逐字兼容：v1 携 v2 词恒忽略
let v1 = variant(#"{"version":1,"variants":[{"layout":"row","source":"badge","badgeStyle":"compact","badgePosition":"tail","disc":"on","coverSize":"l","titleLines":1,"subtitlePosition":"hidden","spacing":"roomy"}]}"#)
check(v1.layout == "row" && v1.source == "badge"
      && v1.badgeStyle == "full"
      && v1.badgePosition == "coverTopLeading"
      && v1.disc == "off" && v1.coverSize == "m"
      && v1.titleLines == 2
      && v1.subtitlePosition == "belowTitle"
      && v1.spacing == "regular"
      && v1.version == 1, "v1 ignores v2 words")
// v2 七词全认
let v2 = variant(#"{"version":2,"variants":[{"layout":"row","source":"badge","badgeStyle":"compact","badgePosition":"coverBottomLeading","disc":"on","coverSize":"l","titleLines":3,"subtitlePosition":"aboveTitle","spacing":"roomy"}]}"#)
check(v2.badgeStyle == "compact"
      && v2.badgePosition == "coverBottomLeading"
      && v2.disc == "on" && v2.coverSize == "l"
      && v2.titleLines == 3
      && v2.subtitlePosition == "aboveTitle"
      && v2.spacing == "roomy"
      && v2.version == 2, "v2 tokens")
// 未知令牌逐字段降级、已知字段保留
let vu = variant(#"{"version":2,"variants":[{"layout":"row","source":"badge","badgeStyle":"huge","badgePosition":"coverCenter","disc":"spin","coverSize":"xl","titleLines":9,"subtitlePosition":"sideways","spacing":"wide"}]}"#)
check(vu.layout == "row" && vu.source == "badge"
      && vu.badgeStyle == "full"
      && vu.badgePosition == "coverTopLeading"
      && vu.disc == "off" && vu.coverSize == "m"
      && vu.titleLines == 2
      && vu.subtitlePosition == "belowTitle"
      && vu.spacing == "regular",
      "unknown degrades field")
// titleLines 只认数字整数 1/2/3
for (raw, want) in [("1", 1), ("3", 3),
                    ("\"1\"", 2), ("true", 2),
                    ("2.5", 2), ("0", 2),
                    ("4", 2)] {
    let v = variant(
        "{\"version\":2,\"variants\":["
        + "{\"titleLines\":\(raw)}]}")
    check(v.titleLines == want,
          "titleLines \(raw)")
}
// 未知 version 整表默认
check(decl(#"{"version":3,"variants":[{"layout":"row"}]}"#)
      == nil, "version3 nil")
check(decl(#"{"version":"2","variants":[{"layout":"row"}]}"#)
      == nil, "version string nil")
check(CardStyleDeclaration.declarationVersion(
    raw: nil) == nil, "version absent nil")
// apply 未知卡型限定恒不命中（不滤成全卡型）
let va = variant(#"{"version":2,"variants":[{"apply":{"cardTypes":["bogus"]},"layout":"row"}]}"#)
check(va == .fallback, "unknown cardtype no match")
// 几何现值：regular/regular 认 v1 正文量
let g0 = CardLayoutGeometry(d0, face: .body)
check(g0.padH == 14 && g0.padB == 12
      && g0.gapTitleSubtitle == 3
      && g0.gapSubtitleSource == 4
      && g0.gapTitleSource == 7
      && g0.rowGap == 12
      && g0.coverTextGap(hasCover: true,
                          subtitleVisible: true)
          == 6
      && g0.coverTextGap(hasCover: true,
                         subtitleVisible: false)
          == 10
      && g0.radius == 32
      && g0.rowCoverWidth == 96,
      "geometry current values")
// spacing 与 density 分工：互不串扰
var vs = d0; vs.spacing = "roomy"
let gs = CardLayoutGeometry(vs, face: .body)
check(gs.padH == 14 && gs.gapTitleSource == 9
      && gs.rowGap == 16, "spacing gaps only")
var vd = d0; vd.density = "compact"
let gd = CardLayoutGeometry(vd, face: .body)
check(gd.padH == 10 && gd.padB == 8
      && gd.gapTitleSource == 7,
      "density pads only")
// coverSize 档位与比例缩放
for (face, size, want) in [
    (CardLayoutFace.body, "s", 64.0),
    (.body, "m", 96.0), (.body, "l", 128.0),
    (.preview, "s", 48.0),
    (.preview, "m", 64.0),
    (.preview, "l", 80.0)] {
    var v = d0; v.coverSize = size
    check(CardLayoutGeometry(v, face: face)
          .rowCoverWidth == CGFloat(want),
          "row width \(face) \(size)")
}
var vc = d0; vc.coverSize = "l"
check(abs(CardLayoutGeometry(vc, face: .body)
          .coverRatioEffective - 2.4 * 0.8)
      < 0.001, "cover l ratio")
vc.coverSize = "s"
check(abs(CardLayoutGeometry(vc, face: .body)
          .coverRatioEffective - 2.4 * 1.25)
      < 0.001, "cover s ratio")
// 来源落位矩阵
func placement(_ source: String,
               _ style: String,
               _ pos: String,
               hasCover: Bool = true)
    -> CardSourcePlacement {
    var v = d0
    v.source = source; v.badgeStyle = style
    v.badgePosition = pos
    return CardLayoutGeometry(v, face: .body)
        .sourcePlacement(hasCover: hasCover)
}
check(placement("tail", "full",
                "coverTopLeading") == .tailRow,
      "tail row default pos")
check(placement("tail", "hidden", "tail")
      == .tailRow, "badge hidden keeps tail row")
check(placement("hidden", "full",
                "coverTopLeading") == .hidden,
      "source hidden")
check(placement("badge", "hidden",
                "coverTopLeading") == .hidden,
      "badge style hidden")
check(placement("badge", "full", "tail")
      == .tailCapsule, "badge tail capsule")
check(placement("badge", "compact",
                "coverBottomLeading")
      == .coverCapsule, "badge cover capsule")
check(placement("badge", "full",
                "coverTopLeading",
                hasCover: false) == .hidden,
      "cover capsule no cover hidden")
check(placement("badge", "full", "tail",
                hasCover: false) == .tailCapsule,
      "tail capsule no cover shows")
// overlay 底胶囊强制顶部
var vo = d0
vo.layout = "overlay"; vo.source = "badge"
vo.badgePosition = "coverBottomLeading"
check(!CardLayoutGeometry(vo, face: .body)
      .badgeBottom, "overlay badge forced top")
// 小封面封顶 compact 隐图标、大封面全形
let gb = CardLayoutGeometry(d0, face: .body)
check(gb.badgeStyle(coverWidth: 96) == "compact"
      && gb.badgeStyle(coverWidth: 340) == "full"
      && gb.badgeStyle(coverWidth: nil) == "full"
      && !gb.badgeShowsIcon(coverWidth: 96)
      && gb.badgeShowsIcon(coverWidth: 340),
      "small cover cap")
var vt = d0; vt.badgeStyle = "textOnly"
check(!CardLayoutGeometry(vt, face: .body)
      .badgeShowsIcon(coverWidth: 340),
      "textOnly no icon")
check(gb.badgeHeight(style: "compact") == 22
      && gb.badgeHeight(style: "full") == 24
      && gb.badgePadH(style: "compact") == 7
      && gb.badgePadH(style: "full") == 10,
      "badge metrics")
// 圆徽章门：预览 v1 恒显（disc 缺省 off
// 不关）、正文 v1 隐、v2 缺省隐、
// v2 disc:on 双面显、disc off 双面隐
var vr = d0; vr.layout = "row"
vr.source = "badge"
check(CardLayoutGeometry(vr, face: .preview)
      .discVisible(coverWidth: 64,
                   coverHeight: 64,
                   hasCover: true),
      "preview disc v1")
check(!CardLayoutGeometry(vr, face: .body)
      .discVisible(coverWidth: 96,
                   coverHeight: 96,
                   hasCover: true),
      "body disc v1 hidden")
vr.version = 2
check(!CardLayoutGeometry(vr, face: .body)
      .discVisible(coverWidth: 96,
                   coverHeight: 96,
                   hasCover: true),
      "body disc v2 default off")
check(!CardLayoutGeometry(vr, face: .preview)
      .discVisible(coverWidth: 64,
                   coverHeight: 64,
                   hasCover: true),
      "preview disc v2 default off")
vr.disc = "on"
check(CardLayoutGeometry(vr, face: .body)
      .discVisible(coverWidth: 96,
                   coverHeight: 96,
                   hasCover: true),
      "body disc v2 on")
check(CardLayoutGeometry(vr, face: .preview)
      .discVisible(coverWidth: 64,
                   coverHeight: 64,
                   hasCover: true),
      "preview disc v2 on")
vr.disc = "off"
check(!CardLayoutGeometry(vr, face: .preview)
      .discVisible(coverWidth: 64,
                   coverHeight: 64,
                   hasCover: true),
      "disc off")
// 圆徽章让位胶囊：矮封面/小封面纵向
// 分离不够恒隐
var vy = d0; vy.layout = "row"
vy.source = "badge"; vy.version = 2
vy.disc = "on"
check(!CardLayoutGeometry(vy, face: .body)
      .discVisible(coverWidth: 96,
                   coverHeight: 40,
                   hasCover: true),
      "disc yields short cover")
check(!CardLayoutGeometry(vy, face: .preview)
      .discVisible(coverWidth: 48,
                   coverHeight: 48,
                   hasCover: true),
      "disc yields small cover")
// 同角避让：大封面胶囊左距右移圆徽章、
// 宽上限不溢出
var vg = d0; vg.source = "badge"; vg.version = 2
vg.disc = "on"
let gg = CardLayoutGeometry(vg, face: .body)
let lead = gg.badgeLeadingInset(
    coverWidth: 340, coverHeight: 142)
check(lead > 60
      && gg.badgeMaxWidth(coverWidth: 340,
                          coverHeight: 142)
          == 340 - lead - 8,
      "badge avoids disc")
vg.disc = "off"
check(CardLayoutGeometry(vg, face: .body)
      .badgeLeadingInset(coverWidth: 340,
                         coverHeight: 142) == 8,
      "badge inset no disc")
// 副题可见认 subtitlePosition hidden
var vh = d0; vh.subtitlePosition = "hidden"
check(!CardLayoutGeometry(vh, face: .body)
      .subtitleVisible("作者")
      && g0.subtitleVisible("作者")
      && !g0.subtitleVisible(""),
      "subtitle visible")
print(failures == 0 ? "CC454_PASS"
      : "CC454_FAIL \(failures)")
if failures > 0 { exit(1) }
CC454EOF
SWIFTC454=""
for c454 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c454" ] && [ -x "$c454" ]; then
    SWIFTC454="$c454"; break
  fi
done
if [ -n "$SWIFTC454" ] \
   && "$SWIFTC454" -O -o "$CC454D/test" \
        MomentCardStyleCore.swift \
        "$CC454D/main.swift" 2>"$CC454D/err.log" \
   && [ "$("$CC454D/test" 2>/dev/null)" \
        = "CC454_PASS" ]; then
  ok "CC454 Swift 核心行为全格（v2降级/几何/避让）"
else
  bad "CC454 Swift 核心行为漂移（swiftc=$SWIFTC454）"
  sed 's/^/    CC454: /' "$CC454D/err.log" | head -5
  "$CC454D/test" 2>/dev/null | sed 's/^/    CC454: /' | head -8
fi
rm -rf "$CC454D"

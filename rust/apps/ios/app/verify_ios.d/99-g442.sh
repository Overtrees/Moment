# verify_ios 分段 99：组 [442] 卡片样式选择
# （cardLayout v1 二期）：选择由样式插件代替
# ——扩展面无卡片样式行/子页（负对照：入口
# 复活必红），宿主注入段入样式插件详情
# （仅声明在位显、真实样本预览、设为当前
# 单选写键、恢复默认清键、停用不可选+回落
# 提示、当前生效状态词）；预览样本认插件
# cardLayout.preview 声明（无声明回宿主默认
# 样本）、配置页认 configLayout、官方样式件
# 三声明齐且索引镜像（改声明只发插件新版、
# 宿主零改动即生效）；选择键双端同字面单源、
# 停用/卸载纯派生回落默认、坏声明不入列、
# 未知令牌逐字段降级、五语键齐。行为
# 锁：Swift 核心宿主编译运行 + Web
# card-style.js node 运行同格（含写键/清键）。
# 负对照：键漂移/入口复活/写键抽除必红。
echo "[442] 卡片样式详情段选择（负对照：键漂移/入口复活/写键抽除即红）"
ord442=$(python3 - <<'PYEOF'
import json, glob, hashlib
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
core = code("MomentCardStyleCore.swift")
view = code("MomentCardStyleSettings.swift")
layout = code("MomentCardLayout.swift")
bset = code("MomentBridgeSettings.swift")
detail = code("MomentBridgePluginDetail.swift")
web = code("../../web/plugin-host/card-style.js")
panel = code("../../web/plugin-host/panel.js")
phase3 = code("../../../../bridge/plugins/"
    "phase3-host.mjs")
official = open("../../../../bridge/plugins/"
    "examples/card-style-classic.mplugin").read()
index_text = open("../../../../bridge/plugins/"
    "index.json").read()
loader = code("../../web/src/plugin_host.rs")
buildsh = open("../../web/build.sh").read()
langs = {p.split("/")[-1]: json.load(open(p))
         for p in glob.glob("../../web/lang/*.json")}
KEY = "moment.cardStyle.selectedPluginId.v1"
LANGKEYS = ["bridge.card_style_title",
    "bridge.card_style_default",
    "bridge.card_style_default_skeleton",
    "bridge.card_style_disabled",
    "bridge.card_style_fallback",
    "bridge.card_style_set_current",
    "bridge.card_style_current",
    "bridge.card_style_not_current",
    "bridge.card_style_restore_default",
    "bridge.card_style_enable_to_select",
    "bridge.card_style_current_is"]
def judge(core, view, bset, detail, web, panel,
          phase3, official, index_text, layout):
    try:
        man = json.loads(official[
            official.index("{"):official.index("*/")]
            .rsplit("}", 1)[0] + "}")
        entry = [e for e in json.loads(index_text)
            ["plugins"] if e["id"] == man["id"]][0]
        declared = (
            man["cardLayout"]["preview"]["samples"]
            and man["configLayout"]["sections"]
            and entry.get("cardLayout")
                == man["cardLayout"]
            and entry.get("configLayout")
                == man["configLayout"]
            and entry.get("sha256") == hashlib
                .sha256(official.encode()).hexdigest()
            and '"cardLayout",' in phase3)
    except Exception:
        declared = False
    return {
      # 选择键双端同字面恰一处定义
      "key_single": core.count(KEY) == 1
          and web.count(KEY) == 1
          and "CardStyleSelection.key" in view
          and "SELECTION_KEY" in web,
      # iOS 入口不存在：扩展面无行/子页路由
      "ios_no_entry": "cardStyle" not in bset
          and "CardStyleSettingsView" not in view
          and "openSub(.cardStyle)" not in bset,
      # iOS 详情段：注入+声明门+预览+写键/
      # 清键+停用不可选+回落提示+状态词
      "ios_detail": "cardStyleDetailSectionView("
              in detail
          and "CardStyleDetailSection(" in view
          and "struct CardStyleDetailSection"
              in view
          and "extract(" in view
          and "declaration.samples" in view
          and "CardStyleSample.all" not in view
          and "CardStylePreviewCard(" in view
          and "styleStore.select(targetId)" in view
          and "styleStore.select(nil)" in view
          and ".disabled(primaryDisabled)"
              in view
          and "isFallenBack" in view
          and "card_style_fallback" in view
          and "card_style_current\"" in view,
      # Web 入口不存在：主页无行/无子页视图
      "web_no_entry": "cardstyle" not in panel
          and "renderCardStyle" not in panel
          and 'homeRow("cardstyle"' not in panel,
      # Web 详情段：注入+声明门+预览+写键/
      # 清键+停用不可选+回落提示+状态词，
      # 装载名单在位
      "web_detail": "cardStyleDetailHtml(m, installedId)"
              in panel
          and "parseDeclaration(m.cardLayout)"
              in panel
          and "decl.samples" in panel
          and "CS.SAMPLES" not in panel
          and "previewHtml" in panel
          and "data-card-style-set" in panel
          and "data-card-style-restore" in panel
          and "CS.saveSelected(id)" in panel
          and "CS.saveSelected(null)" in panel
          and "isCurrent || !enabled" in panel
          and "isFallenBack" in panel
          and "card_style_fallback" in panel
          and "card_style_current\"" in panel
          and "plugin-card-style.js" in loader
          and "plugin-host/card-style.js" in buildsh,
      # 官方样式件三声明齐+索引镜像+sha 对账
      "plugin_declared": declared,
      # 内容特性双列：样本自适应网格双端同判
      # （最小列宽 202/槽距 12 令牌单源，段内
      # 宽 <416 样本单列不硬上、≥416 双列；
      # 选择区恒全宽）。抽网格/改常数必红。
      "preview_grid": ".adaptive(" in view
          and "SubpageTier" in view
          and ".minColumnWidth" in view
          and ".innerGutter" in view
          and "auto-fit" in panel
          and "minmax(min(202px,100%),1fr)"
              in panel
          and "gap:12px" in panel,
      # 横屏主从对比：左列表（含默认骨架行）
      # 右预览目标，点列表不写键（列表面无
      # select/saveSelected 写者）、设为当前
      # 才写、停用不可选、几何令牌双端同值
      # （432/892/190/300），窄档列表隐藏。
      "compare": "CardStyleCompareList(" in view
          and "struct CardStyleCompareList" in view
          and "card_style_default_skeleton" in view
          and "onSelect" in view
          and "select(" not in view.split(
              "struct CardStyleCompareList")[1]
              .split("struct CardStylePreviewCard")[0]
          and "CardStyleCompare" in core
          and "minContainerWidth: CGFloat = 432"
              in core
          and "wideContainerWidth: CGFloat = 892"
              in core
          and "narrowListWidth: CGFloat = 190"
              in core
          and "wideListWidth: CGFloat = 300" in core
          and "leftWidthForContainer" in detail
          and "cardStyleListHtml" in panel
          and "data-card-style-preview" in panel
          and "saveSelected" not in panel.split(
              "function cardStyleListHtml")[1]
              .split("function detailHtml")[0]
          and "mn-compare" in panel
          and "grid-template-columns:190px 1fr"
              in panel
          and "grid-template-columns:300px 1fr"
              in panel
          and "compareListWidth" in web
          and "minContainerWidth: 432" in web
          and "wideContainerWidth: 892" in web
          and "narrowListWidth: 190" in web
          and "wideListWidth: 300" in web,
      # 风景照封面+裸图标：预览认宿主风景照
      # （双端同图资产在位、构建拷入），不用
      # 简单纯色；页面图标无正方形包裹
      # （详情头部无圆角底框、列表裸图标
      # 语义配色）。
      "cover_photo_icon":
          "card-cover-music" in view
          and "card-cover-link" in view
          and "coverImages" in view
          and "COVER_PHOTO" in web
          and "card-cover-music.jpg" in web
          and "card-cover-link.jpg" in web
          and "mn-card-cover" in web
          and "mn-card-cover" in panel
          and "card-cover-music.jpg" in buildsh
          and "card-cover-link.jpg" in buildsh
          and "capsuleTintOpacity" not in detail
              .split("func detailHeader")[1]
              .split("func detailKV")[0]
          and "IconCategory" in view
          and "catDot" in panel,
      # 封面类型玻璃圆徽章：大封面左上
      # inset10/直径 clamp(36,宽16%,56)/图标
      # 50%，row 小封面左下 inset5/28，来源
      # 胶囊左上避让圆徽章（改判血统
      # 2026-12-31 v2：圆徽章随共用叠层迁
      # MomentCardLayout、几何认 Core
      # discDiameter/discVisible，预览不再
      # 右上对角自绘）；裸白图标居中无底衬
      # 退役（负对照：复活必红）。iOS 认
      # 系统玻璃圆面 glassCircleBadge+图标
      # T.textMain 随深浅，Web 认
      # glass-control 令牌类。
      "cover_disc":
          "glassCircleBadge()" in layout
          and "CardCoverOverlayView(" in view
          and "coverWidth * 0.16" in core
          and "min(28" in core
          and "func discVisible" in core
          and "d / 2" in layout
          and "T.textMain" in layout.split(
              "glassCircleBadge()")[0].rsplit(
              "discIcon)", 1)[-1]
          and "white.opacity(0.9)" not in view
          and "white.opacity(0.9)" not in layout
          and "mn-card-cover-disc" in web
          and "mn-card-cover-disc" in panel
          and "clamp(36px,16%,56px)" in web
          and "left:10px;top:10px" in web
          and "left:5px;bottom:5px;width:28px"
              in web
          and 'width="50%"' in web
          and "♪" not in web
          and "text-shadow" not in web
          and all(t in panel.split(
              ".mn-card-cover-disc{")[1]
              .split("}")[0]
              for t in ["--glass-control-bg",
                  "--glass-control-filter",
                  "--glass-control-border",
                  "--glass-control-fg",
                  "border-radius:50%"]),
      # 选择不写笔记数据：详情段无笔记写面
      "no_note_write": "saveNote" not in view
          and "persist" not in view.lower()
          and "localStorage" not in panel.split(
              "function cardStyleDetailHtml")[1]
              .split("function detailHtml")[0],
      # 五语键齐非空、退役键清零
      "lang5": set(langs) == {"zh-CN.json",
          "zh-TW.json", "en-US.json",
          "ja-JP.json", "ko-KR.json"} and all(
          all(d.get(k) for k in LANGKEYS)
          and "bridge.card_style_empty" not in d
          and "bridge.card_style_preview" not in d
          for d in langs.values()),
      # 构建名单：两文件入每遍输入集
      "build_list": all(
          open(p).read().count(
              "MomentCardStyleCore.swift")
          >= open(p).read().count(
              "swift-frontend -frontend")
          for p in glob.glob(
              "build-app2.d/0[1-9]-*.sh")),
    }
srcs = (core, view, bset, detail, web, panel,
        phase3, official, index_text, layout)
checks = judge(*srcs)
mutants = []
# 抽除类变异：键漂移/写键清键抽除/回落抽除
for i, old in [
        (0, KEY), (4, KEY),
        (1, "styleStore.select(nil)"),
        (1, "isFallenBack"),
        (3, "cardStyleDetailSectionView("),
        (5, "CS.saveSelected(null)"),
        (5, "data-card-style-set"),
        (1, "declaration.samples"),
        (5, "decl.samples"),
        (6, '"cardLayout",'),
        (1, ".adaptive("),
        (1, ".minColumnWidth"),
        (5, "auto-fit"),
        (5, "minmax(min(202px,100%),1fr)"),
        (1, "CardStyleCompareList("),
        (1, "struct CardStyleCompareList"),
        (5, "data-card-style-preview"),
        (5, "grid-template-columns:190px 1fr"),
        (0, "narrowListWidth: CGFloat = 190"),
        (4, "narrowListWidth: 190"),
        (1, "card-cover-music"),
        (4, "card-cover-link.jpg"),
        (9, "glassCircleBadge()"),
        (0, "coverWidth * 0.16"),
        (1, "CardCoverOverlayView("),
        (4, "clamp(36px,16%,56px)"),
        (4, "left:5px;bottom:5px;width:28px"),
        (5, ".mn-card-cover-disc{"),
        (7, '"preview"')]:
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
# 复活类变异：入口行/子页回扩展面、裸白
# 图标无底衬回封面必红
for i, add in [
        (2, " openSub(.cardStyle)"),
        (1, " Color.white.opacity(0.9)"),
        (4, " ♪"),
        (5, ' homeRow("cardstyle"')]:
    m = list(srcs)
    m[i] = m[i] + add
    mutants.append(tuple(m))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord442" ] && ok "CC442 详情段选择/入口不存在/键单源/五语在位" \
  || bad "CC442 缺项：$ord442"
# 行为锁：Swift 核心宿主编译运行全格
CC442D=$(mktemp -d)
cat > "$CC442D/main.swift" <<'CC442EOF'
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
// 缺席/坏版本/空变体/超限回 nil（默认骨架）
check(CardStyleDeclaration.parse(raw: nil) == nil,
      "absent nil")
check(decl(#"{"version":99,"variants":[{"layout":"row"}]}"#)
      == nil, "bad version nil")
check(decl(#"{"version":1,"variants":[]}"#) == nil,
      "empty variants nil")
let many = (0..<17).map { _ in #"{"layout":"row"}"# }
    .joined(separator: ",")
check(decl("{\"version\":1,\"variants\":[\(many)]}")
      == nil, "over limit nil")
// 未知令牌逐字段降级、已知字段保留
let d1 = decl(#"{"version":1,"variants":[{"layout":"diagonal","coverRatio":"3:2","source":"badge","tone":"dark"}]}"#)!
let v1 = d1.resolve(cardType: "link-card",
                    host: "example.com")
check(v1.layout == "top" && v1.coverRatio == "2.4"
      && v1.source == "badge" && v1.tone == "dark",
      "unknown token degrades field")
// apply 卡型/域名族后缀匹配、无命中回默认
let d2 = decl(#"{"version":1,"variants":[{"apply":{"cardTypes":["musicCard"],"hosts":["y.qq.com"]},"layout":"row"}]}"#)!
check(d2.resolve(cardType: "musicCard",
                 host: "c6.y.qq.com").layout == "row",
      "host suffix match")
check(d2.resolve(cardType: "musicCard",
                 host: "y.qq.com.evil.com")
      == .fallback, "host suffix negative")
check(d2.resolve(cardType: "link-card",
                 host: "y.qq.com") == .fallback,
      "cardtype miss default")
// 包原文提取
let src = "/* moment-plugin\n{\"id\":\"x\",\"cardLayout\":{\"version\":1,\"variants\":[{\"layout\":\"compact\"}]}}\n*/ body"
check(CardStyleDeclaration
      .extract(fromPackageSource: src)?
      .variants.first?.layout == "compact",
      "extract from package")
check(CardStyleDeclaration
      .extract(fromPackageSource: "/* moment-plugin\n{\"id\":\"x\"}\n*/ b")
      == nil, "no declaration nil")
// preview 声明：插件样本优先、无声明/坏版本
// 回默认、坏样本逐条丢弃、未知 cover 降级；
// 改声明（新版 manifest）宿主不改码即生效
let d3 = decl(#"{"version":1,"variants":[{"layout":"row"}],"preview":{"version":1,"samples":[{"cardType":"musicCard","host":"y.qq.com","title":"晴天","subtitle":"周杰伦","source":"QQ音乐","cover":"solid"},{"cardType":"bogus","title":"x"},{"cardType":"link-card","title":"路线","cover":"sparkle"}]}}"#)!
check(d3.samples.count == 2
      && d3.samples[0].title == "晴天"
      && d3.samples[0].cover == "solid"
      && d3.samples[1].cover == "photo",
      "preview declared samples")
check(d1.samples == CardStyleSample.all,
      "no preview default samples")
let d4 = decl(#"{"version":1,"variants":[{}],"preview":{"version":99,"samples":[{"cardType":"musicCard","title":"x"}]}}"#)!
check(d4.samples == CardStyleSample.all,
      "bad preview version default")
let d5 = decl(#"{"version":1,"variants":[{"layout":"overlay","tone":"dark"}],"preview":{"version":1,"samples":[{"cardType":"link-card","host":"xiaohongshu.com","title":"新样本","source":"小红书","cover":"none"}]}}"#)!
check(d5.samples[0].title == "新样本"
      && d5.samples[0].cover == "none"
      && d5.resolve(cardType: "link-card",
          host: "xiaohongshu.com").layout
          == "overlay",
      "plugin update declaration effective")
// 选择回落：空/停用/卸载回 nil，启用恢复
let on = CardStyleOption(id: "a", name: "A",
    enabled: true, declaration: d1)
let off = CardStyleOption(id: "a", name: "A",
    enabled: false, declaration: d1)
check(CardStyleSelection.effectiveId(
    selected: nil, options: [on]) == nil, "none default")
check(CardStyleSelection.effectiveId(
    selected: "a", options: [on]) == "a", "selected on")
check(CardStyleSelection.effectiveId(
    selected: "a", options: [off]) == nil,
    "disabled falls back")
check(CardStyleSelection.effectiveId(
    selected: "a", options: []) == nil,
    "uninstalled falls back")
check(CardStyleSelection.isFallenBack(
    selected: "a", options: [off]), "fallback noted")
check(!CardStyleSelection.isFallenBack(
    selected: nil, options: []), "no select no note")
check(CardStyleSelection.key
      == "moment.cardStyle.selectedPluginId.v1",
      "key literal")
// 横屏主从对比几何：窄档单列、手机横
// 190、宽档 300（阈值 432/892）
check(CardStyleCompare.listWidth(
    containerW: 390) == nil, "compare narrow nil")
check(CardStyleCompare.listWidth(
    containerW: 712)
    == CardStyleCompare.narrowListWidth,
    "compare phone narrow token")
check(CardStyleCompare.listWidth(
    containerW: 980)
    == CardStyleCompare.wideListWidth,
    "compare wide token")
check(CardStyleCompare.listWidth(
    containerW: 432)
    == CardStyleCompare.narrowListWidth,
    "compare edge narrow token")
check(CardStyleCompare.listWidth(
    containerW: 892)
    == CardStyleCompare.wideListWidth,
    "compare edge wide token")
// 预览目标派生（点列表不写键、目标独立）
check(CardStylePreviewTarget.own
      .pluginId(ownerId: "a") == "a", "target own")
check(CardStylePreviewTarget.plugin("b")
      .pluginId(ownerId: "a") == "b", "target plugin")
check(CardStylePreviewTarget.defaultSkeleton
      .pluginId(ownerId: "a") == nil
      && CardStylePreviewTarget.defaultSkeleton
          .isDefault, "target default")
// 风景照封面缺省 photo、未知 cover 降级
check(CardStyleSample.all.allSatisfy {
    $0.cover == "photo" }, "default cover photo")
let d6 = decl(#"{"version":1,"variants":[{}],"preview":{"version":1,"samples":[{"cardType":"musicCard","title":"x","cover":"sparkle"}]}}"#)!
check(d6.samples[0].cover == "photo",
      "unknown cover photo fallback")
print(failures == 0 ? "CC442_PASS"
      : "CC442_FAIL \(failures)")
if failures > 0 { exit(1) }
CC442EOF
SWIFTC442=""
for c442 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c442" ] && [ -x "$c442" ]; then
    SWIFTC442="$c442"; break
  fi
done
if [ -n "$SWIFTC442" ] \
   && "$SWIFTC442" -O -o "$CC442D/test" \
        MomentCardStyleCore.swift \
        "$CC442D/main.swift" 2>"$CC442D/err.log" \
   && [ "$("$CC442D/test" 2>/dev/null)" \
        = "CC442_PASS" ]; then
  ok "CC442 Swift 核心行为全格（降级/匹配/回落）"
else
  bad "CC442 Swift 核心行为漂移（swiftc=$SWIFTC442）"
  sed 's/^/    CC442: /' "$CC442D/err.log" | head -5
  "$CC442D/test" 2>/dev/null | sed 's/^/    CC442: /' | head -5
fi
# 行为锁：Web card-style.js 同格（node）
if command -v node >/dev/null 2>&1 \
   && node -e '
const CS = require("../../web/plugin-host/card-style.js");
let f = 0; const ck = (c, n) => { if (!c) { f++; console.log("FAIL " + n); } };
ck(CS.parseDeclaration(null) === null, "absent");
ck(CS.parseDeclaration({version:99,variants:[{layout:"row"}]}) === null, "version");
ck(CS.parseDeclaration({version:1,variants:[]}) === null, "empty");
const d1 = CS.parseDeclaration({version:1,variants:[{layout:"diagonal",source:"badge",tone:"dark"}]});
const v1 = CS.resolveVariant(d1, "link-card", "example.com");
ck(v1.layout === "top" && v1.source === "badge" && v1.tone === "dark", "degrade");
const d2 = CS.parseDeclaration({version:1,variants:[{apply:{cardTypes:["musicCard"],hosts:["y.qq.com"]},layout:"row"}]});
ck(CS.resolveVariant(d2, "musicCard", "c6.y.qq.com").layout === "row", "suffix");
ck(CS.resolveVariant(d2, "musicCard", "y.qq.com.evil.com").layout === "top", "suffix-neg");
ck(CS.resolveVariant(d2, "link-card", "y.qq.com").layout === "top", "cardtype-miss");
const opts = CS.optionsFromInstalled({
  a: { manifest: { id: "a", name: "A", cardLayout: {version:1,variants:[{layout:"row"}]} }, enabled: true },
  b: { manifest: { id: "b", name: "B" }, enabled: true },
  c: { manifest: { id: "c", name: "C", cardLayout: {version:99,variants:[{}]} }, enabled: true },
});
ck(opts.length === 1 && opts[0].id === "a", "options filter");
ck(CS.effectiveId("a", opts) === "a", "selected");
ck(CS.effectiveId("a", [{...opts[0], enabled:false}]) === null, "disabled fallback");
ck(CS.effectiveId("a", []) === null, "uninstalled fallback");
ck(CS.isFallenBack("a", []) && !CS.isFallenBack(null, []), "fallback note");
ck(CS.SELECTION_KEY === "moment.cardStyle.selectedPluginId.v1", "key");
const store = { v: {}, getItem(k) { return this.v[k] ?? null; },
  setItem(k, x) { this.v[k] = x; },
  removeItem(k) { delete this.v[k]; } };
CS.saveSelected("a", store);
ck(store.v[CS.SELECTION_KEY] === "a"
  && CS.loadSelected(store) === "a", "set writes key");
CS.saveSelected(null, store);
ck(!(CS.SELECTION_KEY in store.v)
  && CS.loadSelected(store) === null,
  "restore default clears key");
const esc = (s) => String(s);
const html = CS.previewHtml(CS.SAMPLES[0],
  CS.resolveVariant(d2, "musicCard", "y.qq.com"), esc);
ck(html.includes("Chicago") && html.includes("QQ音乐"), "preview sample");
ck(html.includes("card-cover-music.jpg")
  && html.includes("mn-card-cover"),
  "preview landscape photo");
// 玻璃圆徽章几何：row 小封面左下 28 与
// 来源角标右上 inset4 错开，top 大封面
// 左上 clamp 直径与角标 inset8 对角
const htmlRow = CS.previewHtml(CS.SAMPLES[0],
  {...CS.FALLBACK, layout:"row", source:"badge"}, esc);
ck(htmlRow.includes("mn-card-cover-disc")
  && htmlRow.includes("left:5px;bottom:5px;width:28px")
  && htmlRow.includes("top:4px")
  && htmlRow.includes("right:4px")
  && !htmlRow.includes("♪"),
  "row cover glass disc");
const htmlTop = CS.previewHtml(CS.SAMPLES[1],
  {...CS.FALLBACK, source:"badge"}, esc);
ck(htmlTop.includes("clamp(36px,16%,56px)")
  && htmlTop.includes("left:10px;top:10px")
  && htmlTop.includes("top:8px")
  && htmlTop.includes("right:8px")
  && htmlTop.includes("width=\"50%\""),
  "top cover glass disc");
ck(CS.SAMPLES.every((s) => s.cover === "photo"),
  "default cover photo");
const coreSrc = require("fs").readFileSync(
  "MomentCardStyleCore.swift", "utf8");
const tok = (n) => Number(coreSrc.match(
  new RegExp(n + ": CGFloat = ([0-9]+)"))[1]);
const narrowTok = tok("narrowListWidth");
const wideTok = tok("wideListWidth");
ck(narrowTok > 0 && wideTok > narrowTok
  && CS.compareListWidth(390) === 0
  && CS.compareListWidth(712) === narrowTok
  && CS.compareListWidth(980) === wideTok
  && CS.compareListWidth(432) === narrowTok
  && CS.compareListWidth(892) === wideTok,
  "compare geometry tokens cross-end");
const d3 = CS.parseDeclaration({version:1,
  variants:[{layout:"row"}],
  preview:{version:1,samples:[
    {cardType:"musicCard",host:"y.qq.com",
     title:"晴天",subtitle:"周杰伦",
     source:"QQ音乐",cover:"solid"},
    {cardType:"bogus",title:"x"},
    {cardType:"link-card",title:"路线",
     cover:"sparkle"}]}});
ck(d3.samples.length === 2
  && d3.samples[0].title === "晴天"
  && d3.samples[0].cover === "solid"
  && d3.samples[1].cover === "photo",
  "preview declared samples");
ck(d1.samples === CS.SAMPLES,
  "no preview default samples");
ck(CS.parseDeclaration({version:1,variants:[{}],
  preview:{version:99,samples:[
    {cardType:"musicCard",title:"x"}]}})
  .samples === CS.SAMPLES,
  "bad preview version default");
// 插件改声明即生效：仅换 manifest 声明（新版
// 插件），同一宿主解释器呈现新变体/新样本
const d5 = CS.parseDeclaration({version:1,
  variants:[{layout:"overlay",tone:"dark"}],
  preview:{version:1,samples:[
    {cardType:"link-card",host:"xiaohongshu.com",
     title:"新样本",source:"小红书",
     cover:"none"}]}});
const html5 = CS.previewHtml(d5.samples[0],
  CS.resolveVariant(d5, "link-card",
    "xiaohongshu.com"), esc);
ck(html5.includes("新样本")
  && !html5.includes("aspect-ratio"),
  "plugin update declaration effective");
// 官方样式件：三声明经同一解释器可读
const fs = require("fs");
const src = fs.readFileSync(
  "../../../../bridge/plugins/examples/"
  + "card-style-classic.mplugin", "utf8");
const man = JSON.parse(src.slice(
  src.indexOf("{"), src.indexOf("*/"))
  .replace(/}\s*$/, "}"));
const declOff = CS.parseDeclaration(man.cardLayout);
ck(declOff && declOff.samples[0].title === "晴天"
  && man.configLayout.sections.length === 1,
  "official style plugin declarations");
process.exit(f ? 1 : 0);
' 2>"$CC442D/node.log"; then
  ok "CC442 Web 核心行为全格（降级/匹配/回落/预览）"
else
  bad "CC442 Web 核心行为漂移"
  sed 's/^/    CC442: /' "$CC442D/node.log" | head -5
fi
rm -rf "$CC442D"

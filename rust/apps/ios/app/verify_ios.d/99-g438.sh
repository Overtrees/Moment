# verify_ios 分段 99：组 [438] 卡片样式选择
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
echo "[438] 卡片样式详情段选择（负对照：键漂移/入口复活/写键抽除即红）"
ord438=$(python3 - <<'PYEOF'
import json, glob, hashlib
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
core = code("MomentCardStyleCore.swift")
view = code("MomentCardStyleSettings.swift")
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
    "bridge.card_style_disabled",
    "bridge.card_style_fallback",
    "bridge.card_style_set_current",
    "bridge.card_style_current",
    "bridge.card_style_not_current",
    "bridge.card_style_restore_default",
    "bridge.card_style_enable_to_select",
    "bridge.card_style_current_is"]
def judge(core, view, bset, detail, web, panel,
          phase3, official, index_text):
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
      "ios_detail": "CardStyleDetailSection("
              in detail
          and "struct CardStyleDetailSection"
              in view
          and "extract(" in view
          and "declaration.samples" in view
          and "CardStyleSample.all" not in view
          and "CardStylePreviewCard(" in view
          and "styleStore.select(pluginId)" in view
          and "styleStore.select(nil)" in view
          and ".disabled(isCurrent || !enabled)"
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
      # 选择不写笔记数据：详情段无笔记写面
      "no_note_write": "saveNote" not in view
          and "persist" not in view.lower()
          and "localStorage" not in panel.split(
              "function cardStyleDetailHtml")[1]
              .split("function detailHtml")[0],
      # 五语键齐非空、退役键清零
      "lang5": len(langs) == 5 and all(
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
        phase3, official, index_text)
checks = judge(*srcs)
mutants = []
# 抽除类变异：键漂移/写键清键抽除/回落抽除
for i, old in [
        (0, KEY), (4, KEY),
        (1, "styleStore.select(nil)"),
        (1, "isFallenBack"),
        (3, "CardStyleDetailSection("),
        (5, "CS.saveSelected(null)"),
        (5, "data-card-style-set"),
        (1, "declaration.samples"),
        (5, "decl.samples"),
        (6, '"cardLayout",'),
        (1, ".adaptive("),
        (1, ".minColumnWidth"),
        (5, "auto-fit"),
        (5, "minmax(min(202px,100%),1fr)"),
        (7, '"preview"')]:
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
# 复活类变异：入口行/子页回扩展面必红
for i, add in [
        (2, " openSub(.cardStyle)"),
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
[ -z "$ord438" ] && ok "CC438 详情段选择/入口不存在/键单源/五语在位" \
  || bad "CC438 缺项：$ord438"
# 行为锁：Swift 核心宿主编译运行全格
CC438D=$(mktemp -d)
cat > "$CC438D/main.swift" <<'CC438EOF'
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
      && d3.samples[1].cover == "gradient",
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
print(failures == 0 ? "CC438_PASS"
      : "CC438_FAIL \(failures)")
if failures > 0 { exit(1) }
CC438EOF
SWIFTC438=""
for c438 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c438" ] && [ -x "$c438" ]; then
    SWIFTC438="$c438"; break
  fi
done
if [ -n "$SWIFTC438" ] \
   && "$SWIFTC438" -O -o "$CC438D/test" \
        MomentCardStyleCore.swift \
        "$CC438D/main.swift" 2>"$CC438D/err.log" \
   && [ "$("$CC438D/test" 2>/dev/null)" \
        = "CC438_PASS" ]; then
  ok "CC438 Swift 核心行为全格（降级/匹配/回落）"
else
  bad "CC438 Swift 核心行为漂移（swiftc=$SWIFTC438）"
  sed 's/^/    CC438: /' "$CC438D/err.log" | head -5
  "$CC438D/test" 2>/dev/null | sed 's/^/    CC438: /' | head -5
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
  && d3.samples[1].cover === "gradient",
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
' 2>"$CC438D/node.log"; then
  ok "CC438 Web 核心行为全格（降级/匹配/回落/预览）"
else
  bad "CC438 Web 核心行为漂移"
  sed 's/^/    CC438: /' "$CC438D/node.log" | head -5
fi
rm -rf "$CC438D"

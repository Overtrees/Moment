# verify_ios 分段 99：组 [438] 卡片样式选择
# 设置面（cardLayout v1 二期）：选择键双端同
# 字面单源、停用/卸载纯派生回落默认、坏声明
# 不入列、未知令牌逐字段降级、扩展面行+子页
# 双端接线、五语键齐。行为锁：Swift 核心宿主
# 编译运行 + Web card-style.js node 运行同格。
# 负对照：键字面漂移/回落腿抽除/接线抽除必红。
echo "[438] 卡片样式选择面（负对照：键漂移/回落抽除/接线抽除即红）"
ord438=$(python3 - <<'PYEOF'
import json, glob
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
core = code("MomentCardStyleCore.swift")
view = code("MomentCardStyleSettings.swift")
bset = code("MomentBridgeSettings.swift")
web = code("../../web/plugin-host/card-style.js")
panel = code("../../web/plugin-host/panel.js")
loader = code("../../web/src/plugin_host.rs")
buildsh = open("../../web/build.sh").read()
langs = {p.split("/")[-1]: json.load(open(p))
         for p in glob.glob("../../web/lang/*.json")}
KEY = "moment.cardStyle.selectedPluginId.v1"
LANGKEYS = ["bridge.card_style_title",
    "bridge.card_style_default",
    "bridge.card_style_preview",
    "bridge.card_style_disabled",
    "bridge.card_style_fallback",
    "bridge.card_style_empty"]
def judge(core, view, bset, web, panel):
    return {
      # 选择键双端同字面恰一处定义
      "key_single": core.count(KEY) == 1
          and web.count(KEY) == 1
          and "CardStyleSelection.key" in view
          and "SELECTION_KEY" in web,
      # iOS 接线：扩展行+子页路由+状态派生
      "ios_wiring": "case cardStyle" in bset
          and "openSub(.cardStyle)" in bset
          and "CardStyleSettingsView(" in bset
          and "cardStyleStatus" in bset
          and "effectiveId" in view
          and "isFallenBack" in view,
      # Web 接线：主页行+视图+装载名单
      "web_wiring": 'homeRow("cardstyle"' in panel
          and "renderCardStyle" in panel
          and "MomentCardStyle" in panel
          and "plugin-card-style.js" in loader
          and "plugin-host/card-style.js" in buildsh,
      # 选择不写笔记数据：设置面无笔记写面引用
      "no_note_write": "saveNote" not in view
          and "persist" not in view.lower()
          and "localStorage" not in panel.split(
              "function renderCardStyle")[1]
              .split("function renderPlugins")[0],
      # 五语键齐且非空
      "lang5": len(langs) == 5 and all(
          all(d.get(k) for k in LANGKEYS)
          for d in langs.values()),
      # 构建名单：两新文件入每遍输入集
      "build_list": all(
          open(p).read().count(
              "MomentCardStyleCore.swift")
          >= open(p).read().count(
              "swift-frontend -frontend")
          for p in glob.glob(
              "build-app2.d/0[1-9]-*.sh")),
    }
srcs = (core, view, bset, web, panel)
checks = judge(*srcs)
mutants = []
for i, old in [
        (0, KEY), (3, KEY),
        (2, "openSub(.cardStyle)"),
        (4, 'homeRow("cardstyle"'),
        (1, "isFallenBack")]:
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord438" ] && ok "CC438 样式选择接线/键单源/五语在位" \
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
const esc = (s) => String(s);
const html = CS.previewHtml(CS.SAMPLES[0],
  CS.resolveVariant(d2, "musicCard", "y.qq.com"), esc);
ck(html.includes("Chicago") && html.includes("QQ音乐"), "preview sample");
process.exit(f ? 1 : 0);
' 2>"$CC438D/node.log"; then
  ok "CC438 Web 核心行为全格（降级/匹配/回落/预览）"
else
  bad "CC438 Web 核心行为漂移"
  sed 's/^/    CC438: /' "$CC438D/node.log" | head -5
fi
rm -rf "$CC438D"

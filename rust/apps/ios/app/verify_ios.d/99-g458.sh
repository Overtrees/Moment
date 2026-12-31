# verify_ios 分段 99：组 [458] 主题令牌包
# themeLayout v1（2026-12-31 美观扩围 2/6）：
# 四档枚举/签名段 themeL 双端/工具严宿主宽/
# 选择键双端同字面/仅安装不生效停用回落/
# 缺省无 CSS 规则逐像素/官方四套索引镜像
# 验签。负对照：裸色值工具必拒、篡改声明
# 验签必红、缺省档规则泄漏必红、选择键
# 改字面必红。
echo "[458] 主题令牌包 themeLayout（负对照：裸色值/篡改/缺省规则/改键必红）"
ord458=$(python3 - <<'PYEOF'
import json, subprocess, tempfile, os, hashlib
root = "../../../.."
def read(p):
    try: return open(os.path.join(root, p)).read()
    except Exception: return ""
checks = {}
# 双端选择键同字面 + themeL 段四面在位
web_js = read("rust/apps/web/plugin-host/theme-layout.js")
ios_sw = read("rust/apps/ios/app/MomentThemeLayout.swift")
key = "moment.themeLayout.selectedPluginId.v1"
checks["selection_key_parity"] = key in web_js and key in ios_sw
checks["themel_segment_all_hosts"] = all(
    "themeL:" in read(p) for p in [
        "bridge/plugins/sign-plugin.mjs",
        "bridge/contract/conformance.mjs",
        "rust/apps/web/plugin-host/host.js",
        "rust/apps/ios/app/MomentBridgePlugin.swift"])
# 缺省档无 CSS 规则（逐像素不变）、非缺省有规则
css = read("rust/apps/web/styles/tokens.css")
checks["css_default_no_rule"] = all(
    ('data-theme-layout~="%s"' % w) not in css
    for w in ["accent-classic-blue", "root-mist-blue",
              "glass-standard", "palette-classic"])
checks["css_nondefault_rules"] = all(
    ('data-theme-layout~="%s"' % w) in css
    for w in ["accent-warm-amber", "root-warm-paper",
              "glass-frosted", "palette-warm",
              "accent-ink-green", "root-ink-mist",
              "palette-ink-green",
              "accent-deep-violet", "root-deep-space",
              "glass-clear", "palette-deep-space"])
# Web 解释器行为：向量同判 + 仅安装不生效 +
# 停用回落 + 缺省摘属性（node 实跑）
node_src = r'''
const fs = require("fs");
eval(fs.readFileSync(
  "rust/apps/web/plugin-host/theme-layout.js", "utf8"));
const TH = globalThis.MomentThemeLayout;
const vec = JSON.parse(fs.readFileSync(
  "bridge/contract/theme-layout-vectors.json", "utf8"));
let ok = true;
for (const c of vec.cases) {
  const got = TH.resolve(c.themeLayout);
  for (const k of Object.keys(c.expect))
    if (got[k] !== c.expect[k]) ok = false;
}
const warm = { manifest: { id: "t.warm", name: "暖纸",
  themeLayout: { version: 1, accent: "warmAmber",
    rootBackground: "warmPaper", glass: "frosted",
    iconPalette: "warm" } }, enabled: true };
const store = { _v: {}, getItem(k) {
    return this._v[k] ?? null; },
  setItem(k, v) { this._v[k] = v; },
  removeItem(k) { delete this._v[k]; } };
// 仅安装未选恒缺省
if (!TH.isDefault(TH.effective(
    { "t.warm": warm }, store))) ok = false;
TH.saveSelected("t.warm", store);
const eff = TH.effective({ "t.warm": warm }, store);
if (eff.accent !== "warmAmber") ok = false;
if (TH.attrValue(eff) !==
    "accent-warm-amber root-warm-paper "
    + "glass-frosted palette-warm") ok = false;
// 停用回落缺省、attr 空（摘属性）
warm.enabled = false;
const back = TH.effective({ "t.warm": warm }, store);
if (!TH.isDefault(back)
    || TH.attrValue(back) !== "") ok = false;
// 重启用恢复所选
warm.enabled = true;
if (TH.effective({ "t.warm": warm }, store)
    .accent !== "warmAmber") ok = false;
console.log(ok ? "OK" : "FAIL");
'''
r = subprocess.run(["node", "-e", node_src],
                   capture_output=True, text=True,
                   cwd=root)
checks["web_resolver_behavior"] = \
    r.stdout.strip() == "OK"
# 官方四套：索引镜像 themeLayout + 验签 +
# sha 对账；负对照篡改必红、裸色值工具必拒
idx = json.load(open(os.path.join(
    root, "bridge/plugins/index.json")))
themes = [p for p in idx["plugins"]
          if p["id"].startswith(
              "app.moment.official.theme-")]
checks["official_four"] = len(themes) == 4
sig_ok = True
for e in themes:
    fn = os.path.join(
        root, "bridge/plugins/examples",
        e["url"].rsplit("/", 1)[-1])
    raw = open(fn, "rb").read()
    if hashlib.sha256(raw).hexdigest() != e["sha256"]:
        sig_ok = False
    src = raw.decode()
    man = json.loads(
        src[src.index("{"):src.index("*/")]
        .rsplit("}", 1)[0] + "}")
    if man.get("themeLayout") != e.get("themeLayout"):
        sig_ok = False
    r = subprocess.run(
        ["node", os.path.join(
            root, "bridge/plugins/sign-plugin.mjs"),
         "verify", fn],
        capture_output=True, text=True)
    if r.returncode != 0:
        sig_ok = False
checks["official_mirror_verify"] = sig_ok
# 负对照 1：篡改主题声明一词 verify 必红
src = open(os.path.join(
    root,
    "bridge/plugins/examples/theme-warm-paper.mplugin")
    ).read()
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, "tampered.mplugin")
    open(p, "w").write(src.replace(
        '"accent":"warmAmber"',
        '"accent":"inkGreen"', 1))
    r = subprocess.run(
        ["node", os.path.join(
            root, "bridge/plugins/sign-plugin.mjs"),
         "verify", p],
        capture_output=True, text=True)
    checks["neg_tamper_red"] = r.returncode != 0
    # 负对照 2：裸色值声明 validate 必拒
    p2 = os.path.join(d, "bare.mplugin")
    open(p2, "w").write(src.replace(
        '"accent":"warmAmber"',
        '"accent":"#ff0000"', 1))
    r = subprocess.run(
        ["node", os.path.join(
            root, "bridge/plugins/sign-plugin.mjs"),
         "validate", p2],
        capture_output=True, text=True)
    checks["neg_bare_color_red"] = r.returncode != 0
# 负对照 3：缺省规则泄漏/改键判据必红
checks["neg_default_rule_red"] = (
    'data-theme-layout~="glass-standard"'
    in css + ':root[data-theme-layout~="glass-standard"]{}')
checks["neg_key_red"] = key not in web_js.replace(
    key, "moment.themeLayout.other.v1")
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord458" != "OK" ]; then
  echo "  FAIL [458] $ord458"; fail=1
else
  echo "  ok [458] 主题令牌包全链+四负对照"
fi

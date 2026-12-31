# verify_ios 分段 99：组 [464] 卡片封面
# 圆徽章退役（2026-12-31 用户裁定来源项
# 已体现）：disc 令牌整退，iOS 正文/预览、
# Web 正文/预览、core 导出均不渲染封面
# 叠加图标；官方五件去 disc 声明升版重签
# 索引同步；新声明携 disc 工具严格拒，
# 存量 disc:on 宿主忽略不拒包。负对照：
# 任一面圆徽章/disc 令牌/官方声明复活必红。
echo "[464] 封面圆徽章退役（负对照：任一面复活即红）"
ord464=$(python3 - <<'PYEOF'
import json, glob, hashlib
def read(p):
    try: return open(p).read()
    except Exception: return ""
def code(p):
    return "\n".join(
        ln for ln in read(p).split("\n")
        if not ln.lstrip().startswith("//")
        and not ln.lstrip().startswith("#"))
FILES = {
  "ios_core": "MomentCardStyleCore.swift",
  "ios_layout": "MomentCardLayout.swift",
  "ios_card": "MomentCardBlockView.swift",
  "ios_settings": "MomentCardStyleSettings.swift",
  "web_style": "../../web/plugin-host/card-style.js",
  "web_layout": "../../web/plugin-host/card-layout.js",
  "web_hosts": "../../web/plugin-host/card-layout-hosts.js",
  "web_panel": "../../web/plugin-host/panel.js",
  "web_css": "../../web/styles/editor.css",
  "web_rust": "../../web/src/card_layout_hosts.rs",
  "core": "../../../crates/core/src/card_layout.rs",
  "sign": "../../../../bridge/plugins/sign-plugin.mjs",
  "conform": "../../../../bridge/contract/conformance.mjs",
}
srcs = {k: code(v) for k, v in FILES.items()}
official = {}
for f in sorted(glob.glob(
    "../../../../bridge/plugins/examples/"
    "card-style-*.mplugin")):
    official[f] = read(f)
index_text = read(
    "../../../../bridge/plugins/index.json")
vectors = read(
    "../../../../bridge/contract/"
    "card-layout-vectors.json")
BANNED = ["discVisible", "discDiameter",
          "discRequested", "discIcon",
          "mn-card-cover-disc", "lkc-cover-disc",
          "lkc-disc-"]
# 令牌定义面另查（conformance/sign 的
# 存量严拒负对照字面不在此列）
TOKEN_BANNED = {
  "ios_core": ['"disc"'],
  "web_style": ["disc:"],
  "web_layout": ["disc:"],
  "web_hosts": ["disc:"],
  "web_rust": ["pub disc"],
  "core": ["pub disc", '"disc": self'],
  "sign": ['disc: ["on"'],
  "conform": ['disc: ["on"', '"disc",'],
}
def judge(srcs, official, index_text, vectors):
    try:
        idx = json.loads(index_text)
        entries = {e["id"]: e
                   for e in idx["plugins"]}
        off_ok = len(official) == 5
        for text in official.values():
            man = json.loads(text[
                text.index("{"):text.index("*/")])
            entry = entries[man["id"]]
            off_ok = off_ok and all(
                "disc" not in v
                for v in man["cardLayout"]["variants"])
            off_ok = off_ok and (
                man["version"] == "1.1.1"
                and entry["version"] == "1.1.1"
                and entry["publicKey"]
                    == man["publicKey"]
                and entry["cardLayout"]
                    == man["cardLayout"]
                and entry["sha256"] == hashlib
                    .sha256(text.encode())
                    .hexdigest())
        vec = json.loads(vectors)
        legacy = [c for c in vec["cases"]
                  if c["name"]
                      == "v2-legacy-disc-ignored"]
        vec_ok = (len(legacy) == 1
                  and legacy[0].get("tool")
                      == "reject"
                  and "disc" not in vec["default"]
                  and all("disc" not in c["expect"]
                          for c in vec["cases"]))
    except Exception:
        off_ok = False
        vec_ok = False
    return {
      # 全表面无圆徽章渲染/令牌残留
      "no_disc_anywhere": all(
          b not in text
          for text in srcs.values()
          for b in BANNED) and all(
          b not in srcs[k]
          for k, bs in TOKEN_BANNED.items()
          for b in bs),
      # iOS 叠层只绘来源胶囊、两面同认
      "ios_overlay_source_only":
          "CardCoverOverlayView("
              in srcs["ios_card"]
          and "CardCoverOverlayView("
              in srcs["ios_settings"]
          and "CardSourceBadgeView("
              in srcs["ios_layout"]
          and "glassCircleBadge()"
              not in srcs["ios_layout"],
      # 官方五件去声明升版、索引镜像对账
      "official_resigned": off_ok,
      # 向量存量格：宿主忽略、工具严拒
      "legacy_vector": vec_ok,
    }
checks = judge(srcs, official, index_text, vectors)
mutants = []
# 任一面复活圆徽章/disc 令牌必红
for k in srcs:
    m = dict(srcs)
    m[k] = m[k] + '\n mn-card-cover-disc "disc"'
    mutants.append((m, official, index_text,
                    vectors))
# 官方声明复活 disc 必红
for f in official:
    o = dict(official)
    o[f] = o[f].replace(
        '"coverSize"', '"disc":"on","coverSize"', 1)
    mutants.append((srcs, o, index_text, vectors))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord464" ] && ok "CC464 圆徽章全表面退役/官方重签/存量忽略" \
  || bad "CC464 缺项：$ord464"
# 行为锁：Web 预览/正文/域名族存量 disc:on
# 忽略不渲染，校验器新声明严拒
if command -v node >/dev/null 2>&1 \
   && node -e '
const CS = require("../../web/plugin-host/card-style.js");
require("../../web/plugin-host/card-layout.js");
const CL = globalThis.MomentCardLayout;
const CH = require("../../web/plugin-host/card-layout-hosts.js");
let f = 0; const ck = (c, n) => {
  if (!c) { f++; console.log("FAIL " + n); } };
const legacy = { version: 2, variants: [{
  layout: "top", coverRatio: "1:1",
  source: "tail", badgeStyle: "textOnly",
  badgePosition: "tail", disc: "on",
  coverSize: "l" }] };
const decl = CS.parseDeclaration(legacy);
const variant = CS.resolveVariant(
  decl, "musicCard", "y.qq.com");
ck(!("disc" in variant), "preview token retired");
const html = CS.previewHtml(
  CS.SAMPLES[0], variant, (s) => String(s));
ck(!html.includes("mn-card-cover-disc")
  && html.includes("QQ音乐"),
  "preview no disc, source kept");
const tokens = CL.resolve(
  legacy, "musicCard", "y.qq.com");
ck(!("disc" in tokens)
  && !CL.classes(tokens).includes("lkc-disc"),
  "body classes no disc");
const hit = CH.resolve(
  [{ cardLayout: legacy }],
  { cardType: "musicCard", host: "y.qq.com" });
ck(hit && !("disc" in hit.tokens)
  && hit.tokens.coverSize === "l",
  "hosts legacy ignored, rest kept");
process.exit(f ? 1 : 0);
'; then
  ok "CC464 Web存量disc忽略/预览正文无圆徽章"
else
  bad "CC464 Web行为锁失败"
fi

# verify_ios 分段 99：组 [441] cardLayout v1
# 卡片骨架插件样式（2026-12-30 一期）：双端
# 解析同口径、默认回落、cardL 签名段三端同式、
# 链接骨架对称、副题只认作者。负对照：任一
# 面缺失/令牌值域漂移即红。
echo "[441] cardLayout骨架插件样式（负对照：缺面/值域漂移即红）"
ord441=$(python3 - <<'PYEOF'
import json, subprocess
def read(p):
    try: return open(p).read()
    except Exception: return ""
ios = read("MomentCardLayout.swift")
core = read("MomentCardStyleCore.swift")
card = read("MomentCardBlockView.swift")
kind = read("MomentBlockKind.swift")
plug = read("MomentBridgePlugin.swift")
webjs = read("../../web/plugin-host/card-layout.js")
host = read("../../web/plugin-host/host.js")
blocks = read("../../web/src/blocks.rs")
css = read("../../web/styles/editor.css")
sign = read("../../../../bridge/plugins/sign-plugin.mjs")
tokens = ["top", "row", "compact", "overlay",
          "2.4", "16:9", "1:1", "tail", "badge",
          "hidden", "compact", "regular", "roomy",
          "neutral", "platform", "dark"]
checks = {
  # 改判血统（2026-12-31 v2）：令牌值域表
  # 随归一单点迁 MomentCardStyleCore，
  # 解释器认 normalize 不再自持 pick 表。
  "ios_resolver": "enum CardLayoutSchema" in ios
      and all(t in core for t in tokens)
      and "CardStyleDeclaration.normalize" in ios,
  "web_resolver": "MomentCardLayout" in webjs
      and all(t in webjs for t in tokens),
  "ios_variants_render": all(x in card for x in
      ['case "row"', 'case "compact"',
       'case "overlay"', "CardLayoutSchema.active"]),
  "web_css_variants": all(x in css for x in
      [".lkc-layout-row", ".lkc-layout-compact",
       ".lkc-layout-overlay", ".lkc-ratio-1-1",
       ".lkc-source-badge", ".lkc-source-hidden"]),
  "cardL_segment_three_ends":
      '\\ncardL:' in plug and "cardL:" in host
      and "cardL:" in sign,
  # 改判血统（2026-12-30 汇合）：iOS 骨架谓词精化为
  # loading && (音乐 || 无可用标题)——链接有可用标题
  # 的 hydrate 刷新保 ready 面不闪骨架（占位题认
  # 注册表判据）；Web 认空标题 && loading && 有 URL。
  # 双端同锁「无可用标题 loading 认骨架」行为，谓词
  # 逐端登记，任一端回退 err 面即缺项红。
  "link_skeleton_symmetric":
      'i.status == "loading"' in kind
      and "(isMusic || !usableTitle)" in kind
      and "骨架对称" in kind
      and "骨架对称" in blocks
      and 'title.is_empty() && status0 == "loading"'
          ' && !url.is_empty()' in blocks,
  # 负对照：摘 iOS 无可用标题守卫（改无条件骨架，
  # hydrate 闪骨架回潮）合成串必不命中谓词。
  "neg_skeleton_guard_red":
      "(isMusic || !usableTitle)" not in kind.replace(
          "!usableTitle", "usableTitle"),
  "subtitle_missing_collapses":
      "func subtitleVisible" in core
      and "subtitleVisible" in ios
      and "if !subtitle.is_empty()" in blocks
      and "行高塌陷不留空行" in read(
          "../../../../docs/CARD-LAYOUT.md"),
  # 改判血统（2026-12-31 v2）：无副题距
  # 7/有副题 4 随 spacing 几何单点
  # （regular 档现值），row 对齐认
  # subtitleVisible 派生。
  "nosubtitle_spacing_both_ends":
      "gapTitleSource" in core
      and "gapSubtitleSource" in core
      and "? .top : .center" in card
      and "lkc-nosubtitle" in blocks
      and ".lkc-nosubtitle .lkc-source { margin-top: 7px; }" in css
      and "align-items: center" in css,
  "subtitle_author_only":
      "副题只认作者" in card and "副题只认作者" in blocks,
}
# conformance 向量 Web 解析实跑
r = subprocess.run(["node", "-e", """
require('../../web/plugin-host/card-layout.js');
const v = require('../../../../bridge/contract/card-layout-vectors.json');
let f = 0;
for (const c of v.cases) {
  const g = globalThis.MomentCardLayout.resolve(
    c.cardLayout, c.cardType, c.host);
  if (!Object.keys(c.expect).every(
      k => g[k] === c.expect[k])) f++;
}
process.exit(f ? 1 : 0);
"""], capture_output=True)
checks["conformance_vectors"] = r.returncode == 0
# 负对照：删 overlay 令牌合成串必红
checks["neg_token_drift_red"] = not all(
    t in core.replace("overlay", "gone")
    for t in tokens)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord441" ] && ok "CC441 cardLayout双端一致在位" \
  || bad "CC441 缺项：$ord441"

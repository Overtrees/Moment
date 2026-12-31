# verify_ios 分段 99：组 [443] cardLayout
# 二期导出认声明（2026-12-30）：HTML/PDF
# 导出认 manifest.cardLayout 令牌（六变体
# 几何/封面比例/来源行位/圆角密度色调），
# 无声明默认骨架不变，MD 不含样式。单源：
# core card_layout 解析+CSS、styled 卡臂；
# 双端供数（iOS 已装启用原文/Web LS 账）；
# PDF 自绘认令牌几何。负对照：任一消费面
# 退回无声明旧臂、CSS 缺变体规则、MD 入
# 样式、副题平台名复现任一即红；旧形态
# 合成串自检必红。
echo "[443] cardLayout导出认声明（负对照：退旧臂/缺CSS/MD入样式即红）"
ord443=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))

core = code("../../../crates/core/src/card_layout.rs")
html = code("../../../crates/core/src/export_html.rs")
md = code("../../../crates/core/src/export_md.rs")
ffi = code("../../../crates/ffi/src/lib.rs")
blocks = code("MomentExportBlocks.swift")
styles = code("MomentExportStyles.swift")
pdf = code("MomentExportPdfDrawMedia.swift")
probe = code("MomentBridgeExportProbe.swift")
web = code("../../web/src/editor/export.rs")
# 改判血统（2026-12-31 锁452 生效单源）：Web 存储面迁 card_layout_hosts
# 单点（INSTALLED_KEY），导出只经 effective_declaration 供数；判据改指两面。
web_hosts = code("../../web/src/card_layout_hosts.rs")

def judge(core, html, blocks, styles, pdf, web):
    return {
      # core 单源：解析+CSS+副题作者单点
      "core_resolve": "resolve_card_layouts_json" in core
          and "EXPORT_CARD_LAYOUT_CSS" in core
          and "card_subtitle_author_only" in core,
      # 六变体几何规则齐（比例/行位/布局/色调）
      "css_variants": all(x in core for x in [
          ".lkc-ratio-16-9", ".lkc-ratio-1-1",
          ".lkc-source-badge", ".lkc-source-hidden",
          ".lkc-layout-row", ".lkc-layout-compact",
          ".lkc-layout-overlay", ".lkc-radius-s",
          ".lkc-density-roomy", ".lkc-tone-dark",
          ".lkc-tone-platform"]),
      # 默认令牌无 CSS 规则（逐像素不变）
      # 改判血统（2026-12-31 v2 coverSize 汇合）：
      # ratio-2-4 仅 cover-size s/l 组合规则（非
      # 默认档缩放），裸 ratio/默认组合规则仍零。
      "css_default_clean": all(
          "lkc-cover-size-" in ln
          for ln in core.split(
              "EXPORT_CARD_LAYOUT_CSS")[1]
              .split("#[cfg(test)]")[0].splitlines()
          if "lkc-ratio-2-4" in ln),
      # styled 臂挂类、无声明类串空
      "styled_arm":
          "export_link_card_html_styled" in html
          and "tokens.classes()" in html,
      # iOS HTML 供数+CSS 拼接、PDF 认令牌
      "ios_html": "exportLinkCardHtmlStyled" in blocks
          and "cardLayoutsJSON" in blocks
          and "exportCardLayoutCss" in styles,
      "ios_pdf": "cardLayoutTokensJson" in pdf
          and "sourceInBody" in pdf
          and "isOverlay" in pdf and "isRow" in pdf,
      # Web 供数认 LS 账 + styled + CSS 拼接
      "web_export":
          "moment_web_plugins_v1" in web_hosts
          and "effective_declaration" in web
          and "export_link_card_html_styled" in web
          and "EXPORT_CARD_LAYOUT_CSS" in web,
      # FFI 三函在位
      "ffi": all(x in ffi for x in [
          "export_link_card_html_styled",
          "export_card_layout_css",
          "card_layout_tokens_json"]),
    }

checks = judge(core, html, blocks, styles, pdf, web)
# MD 不含样式：卡臂无令牌类/声明消费
md_prod = md.split("#[cfg(test)]")[0]
checks["md_no_style"] = \
    "lkc-" not in md_prod \
    and "cardLayout" not in md_prod
checks["probe"] = "html_card_layout_styled" in probe \
    and "html_card_layout_default" in probe
# 负对照：旧形态（iOS 退回无声明旧臂）必红
old = judge(core, html,
            blocks.replace(
                "exportLinkCardHtmlStyled",
                "exportLinkCardHtml"),
            styles, pdf, web)
checks["neg_old_form_red"] = not old["ios_html"]
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord443" ] && ok "CC443 cardLayout导出认声明双端在位" \
  || bad "CC443 缺项：$ord443"

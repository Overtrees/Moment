# verify_ios 分段 106：组 [386] 手机窄屏横屏
# 双栏媒体卡限高 220（2026-12-28 用户定版：
# 只限显示高、原比例居中裁切不降分辨率、仅
# 该形态，单列/Duo/iPad/Web 大屏不动）。
# 负对照：注入谓词放宽（去 homeForm/columns-
# Active 任一）、消费面回现行高、fill 改 fit
# 缩图、Web 规则出栏作用域任一即红。
echo "[386] 双栏窄屏媒体限高（负对照：谓词放宽即红）"
ord386=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
tok = code("MomentTokens.swift")
content = code("MomentEditorViewContent.swift")
duo = code("MomentDuoRail.swift")
loader = code("MomentImageLoader.swift")
img = code("MomentImageViews.swift")
gal = code("MomentBlockViews.swift")
itc = code("MomentAttachmentBlocks.swift")
css = open("../../web/styles/editor.css").read()
tokens = open("../../web/styles/tokens.css").read()
checks = {
  "token_cap": "dualNarrowCap: CGFloat = 220" in tok
      and "dualNarrowMediaCap" in tok,
  "inject_phone_dual_only":
      "homeForm == .phoneLandscapeRail" in duo
      and "&& columnsActive" in duo
      and "? MediaGeom.dualNarrowCap : nil" in duo
      and content.count("dualNarrowMediaCap") == 2,
  "fill_crop_no_upscale":
      "fillCapHeight" in loader
      and "let w = min(nat.width," in loader
      and "w * nat.height / nat.width" in loader,
  "image_block_consumer":
      "fillCapHeight: mediaCap" in img
      and ".scaleAspectFill" in img
      and "fitMaxHeight: 668" in img,
  "gallery_consumer":
      "private var tileH: CGFloat { mediaCap ?? 366 }" in gal
      and gal.count(".frame(height: tileH)") == 2,
  "imgtext_consumer":
      "cap: mediaCap ?? 468" in itc,
  "decode_untouched":
      "maxPixel: MediaDecode.blockMaxPixel" in img,
  "web_token_and_scope":
      "--media-dual-narrow-cap: 220px" in tokens
      and ".editor-column .atomic[data-type=\"image\"] > img" in css
      and ".editor-column .gallery-grid img" in css
      and "max-height: var(--media-dual-narrow-cap)" in css
      and "(min-width: 844px) and (max-width: 1100px)" in css,
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord386" | grep -qv '=1$'; then
  bad "386 双栏窄屏媒体限高锁未过：$ord386"
else
  ok "386 限高220仅手机横屏双栏 原比例裁切不降分辨率"
fi

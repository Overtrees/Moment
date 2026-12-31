# verify_ios 分段 99：组 [463] blockLayout v1
# 编辑器块样式（2026-12-31 美观扩围 6/6）：
# 五令牌逐块型 apply/未知降级、blockL 签名段、
# 选择键独立仅安装不生效、令牌缓存热路径零
# 解析、五型编辑面消费、构建清单入册、官方
# 两件索引镜像。负对照：抽签名段/改选择键/
# 抽缓存/删消费面合成变异必红。
echo "[463] blockLayout块样式（负对照：抽段/改键/抽缓存/删消费即红）"
ord463=$(python3 - <<'PYEOF'
import glob, json
def read(p):
    try: return open(p).read()
    except Exception: return ""
def code(p):
    return "\n".join(
        ln for ln in read(p).split("\n")
        if not ln.lstrip().startswith("//"))
blk = code("MomentBlockLayout.swift")
plugin = code("MomentBridgePlugin.swift")
detail = code("MomentBridgePluginDetail.swift")
faces = "".join(code(f) for f in [
    "MomentMdSingleHost.swift",  # 308 B 件整替
    "MomentEditorBlockRow.swift",
    "MomentEditorRunLayout.swift",
    "MomentEditorRunMap.swift",
    "MomentEditorRunDecor.swift",
    "MomentMdFace.swift",
    "MomentSingleHostFace.swift",
    "MomentLibraryTypes.swift",
    "MomentEditorBlockRowDrag.swift"])
tokens = code("MomentMdFaceTokens.swift")
icons = code("MomentIcons.swift")
build = "".join(read(f) for f in
    sorted(glob.glob("build-app2.d/*.sh")))
web_js = read("../../web/plugin-host/block-layout.js")
index = read("../../../../bridge/plugins/index.json")
WORDS = ["calloutTone", "todoMarker", "quoteEdge",
         "codeSurface", "tableDensity"]
VALS = ["soft", "vivid", "neutral", "circle",
        "square", "diamond", "mark", "bar",
        "none", "subtle", "contrast", "tinted",
        "compact", "regular", "roomy"]
def judge(blk, plugin, faces, build):
    return {
      # 五词值域与逐型解析/降级单点
      "tokens_domains":
          all(w in blk for w in WORDS)
          and all('"%s"' % v in blk for v in VALS)
          and "static func resolveSet" in blk
          and "declarationValid" in blk,
      # blockL 签名段紧随 cardL、原文哈希
      "signature_segment":
          '"\\nblockL:"' in plugin
          and "blockLayoutHash" in plugin
          and plugin.index("cardL:")
              < plugin.index("blockL:"),
      # 选择键双端同字面、仅安装不生效派生
      "selection_key":
          "moment.blockStyle.selectedPluginId.v1"
              in blk
          and "moment.blockStyle.selectedPluginId.v1"
              in web_js
          and "effectiveInstalled" in blk
          and "hit.enabled" in blk,
      # 热路径零解析：缓存集+已装集订阅刷新，
      # 消费面只读 tokens 不解析 manifest
      "hot_cache":
          "BlockStyleStore" in blk
          and "$installed" in blk
          and "tokens" in blk
          and "blockLayoutRaw" not in faces
          and faces.count("BlockStyleStore.shared")
              >= 10,
      # 五型消费面在位
      "consumers":
          "calloutTone" in faces
          and "todoMarker" in faces
          and "quoteEdge" in faces
          and "codeSurface" in faces
          and "tableDensity" in faces
          and "mdFaceCalloutBg" in tokens
          and "tone:" in tokens
          and "surface:" in tokens
          and "density:" in tokens
          and "static func symbol" in icons,
      # 详情段注入
      "detail_section":
          "BlockStyleDetailSection" in blk
          and "blockStyleDetailSectionView"
              in detail,
      # 构建清单：入全部编译清单+primary+链接
      "build_lists":
          build.count("MomentBlockLayout.swift")
              >= 300
          and '-primary-file "$HERE/'
              'MomentBlockLayout.swift"' in build
          and '"$OUT/block_layout.o"' in build,
      # 官方两件索引镜像 blockLayout
      "official_index":
          "app.moment.official.block-style-vivid"
              in index
          and "app.moment.official.block-style-calm"
              in index
          and index.count('"blockLayout"') >= 2,
    }
checks = judge(blk, plugin, faces, build)
neg1 = judge(blk, plugin.replace("blockL:", "gone:"),
             faces, build)
checks["neg_signature_red"] = not all(neg1.values())
neg2 = judge(blk.replace(
                 "moment.blockStyle.selectedPluginId.v1",
                 "moment.blockStyle.other"),
             plugin, faces, build)
checks["neg_key_red"] = not all(neg2.values())
neg3 = judge(blk, plugin,
             faces.replace("BlockStyleStore.shared",
                           "Gone.shared"),
             build)
checks["neg_consumer_red"] = not all(neg3.values())
neg4 = judge(blk, plugin, faces,
             build.replace("MomentBlockLayout.swift",
                           "Gone.swift"))
checks["neg_build_red"] = not all(neg4.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord463" != "OK" ]; then
  echo "  FAIL [463] $ord463"; fail=1
else
  echo "  ok [463] blockLayout签名/选择/缓存/五型消费+四负对照"
fi

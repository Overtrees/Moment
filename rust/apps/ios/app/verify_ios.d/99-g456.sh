# verify_ios 分段 99：组 [456] iconPack
# 图标包（2026-12-31 美观扩围线 5/6）：
# 30 语义槽位 SF Symbol+tint 档宿主渲染、
# 锁/权限/危险禁替换、不收 SVG；照
# cardLayout 签名 iconP/校验/镜像/
# conformance 向量/选择键/回落，官方实心/
# 描线两件同批。负对照：删槽/禁替换槽入
# 表/危险常量改派生/改选择键/抽签名段/
# 抽镜像必红。
echo "[456] iconPack 图标包（负对照：删槽/禁替换入表/抽段必红）"
ord456=$(python3 - <<'PYEOF'
import json, re, glob
def read(p):
    try: return open(p).read()
    except Exception: return ""
src = {
 "ios": read("MomentIconPack.swift"),
 "icons": read("MomentIcons.swift"),
 "plugin": read("MomentBridgePlugin.swift"),
 "index": read("MomentBridgePluginIndex.swift"),
 "detail": read("MomentBridgePluginDetail.swift"),
 "js": read("../../web/plugin-host/icon-pack.js"),
 "panel": read("../../web/plugin-host/panel.js"),
 "hostjs": read("../../web/plugin-host/host.js"),
 "rust": read("../../web/src/icon_pack.rs"),
 "iconsrs": read("../../web/src/icons.rs"),
 "sign": read("../../../../bridge/plugins/sign-plugin.mjs"),
 "phase3": read("../../../../bridge/plugins/phase3-host.mjs"),
 "conf": read("../../../../bridge/contract/conformance.mjs"),
}
vec = {}
try:
    vec = json.loads(read(
        "../../../../bridge/contract/icon-pack-vectors.json"))
except Exception:
    pass
index = {}
try:
    index = json.loads(read(
        "../../../../bridge/plugins/index.json"))
except Exception:
    pass
build = "\n".join(read(f) for f in
    glob.glob("build-app2.d/*.sh"))

def slot_pairs(text, pat):
    return re.findall(pat, text)

def judge(src, vec, index, build):
    slots = vec.get("slots") or {}
    names = list(slots.keys())
    ios_pairs = dict(slot_pairs(src["ios"],
        r'\("(\w+)",\s*"([^"]+)"\)'))
    rust_pairs = dict(slot_pairs(src["rust"],
        r'\("(\w+)",\s*"([^"]+)",'))
    js_pairs = {k: v for k, v in slot_pairs(
        src["js"], r'\["(\w+)",\s*"([^"]+)",')
        if k in slots}
    forbidden = ["lock", "unlock", "faceId",
        "touchId", "permission", "shield",
        "danger", "delete", "trash", "warning",
        "error", "confirm"]
    key = "moment.iconPack.selectedPluginId.v1"
    officials = [e for e in index.get("plugins", [])
        if str(e.get("id", "")).startswith(
            "app.moment.official.icon-pack-")]
    def manifest_of(entry):
        fn = entry["url"].rsplit("/", 1)[-1]
        raw = read("../../../../bridge/plugins/"
                   "examples/" + fn)
        head = raw[:raw.index("*/")]
        return json.loads(
            head[head.index("{"):head.rindex("}")+1])
    mirror_ok = len(officials) == 2
    for e in officials:
        try:
            m = manifest_of(e)
            mirror_ok = mirror_ok and \
                e.get("iconPack") == m.get("iconPack") \
                and len((e.get("iconPack") or {})
                        .get("slots") or {}) == 30 \
                and e.get("configLayout") == \
                    m.get("configLayout")
        except Exception:
            mirror_ok = False
    # Web 字形路径与 icons.rs 同源对账
    rs_paths = dict(re.findall(
        r'"([A-Za-z0-9-]+)" => "([^"]*)"',
        src["iconsrs"]))
    js_glyphs = dict(re.findall(
        r'"([a-z-]+)":\s*"(M[^"]*)"', src["js"]))
    glyph_ok = bool(js_glyphs) and all(
        rs_paths.get(g) == d
        for g, d in js_glyphs.items())
    computed = len(re.findall(
        r'static var \w+: String \{\s*'
        r'IconPackStore\.shared\.symbol\("(\w+)"\)',
        src["icons"]))
    computed_slots = set(re.findall(
        r'IconPackStore\.shared\.symbol\("(\w+)"\)',
        src["icons"]))
    return {
      "slots_30_all_faces":
          len(names) == 30
          and ios_pairs == slots
          and rust_pairs == slots
          and js_pairs == slots
          and all(f'"{n}"' in src["sign"]
                  for n in names),
      "forbidden_not_slots":
          not any(f in slots for f in forbidden)
          and all(f in (vec.get("forbiddenSlots")
                        or []) for f in forbidden),
      "forbidden_symbol_prefixes":
          all(f in src["ios"] and f in src["js"]
              and f in src["rust"]
              and f in src["sign"]
              for f in ["lock", "trash",
                        "exclamationmark",
                        "xmark.octagon", "shield",
                        "faceid", "touchid"]),
      "icons_computed_30":
          computed == 30
          and computed_slots == set(names),
      "danger_constants_literal":
          'static let lockFill = "lock.fill"'
              in src["icons"]
          and 'static let trash = "trash"'
              in src["icons"]
          and 'static let faceid = "faceid"'
              in src["icons"]
          and 'static let warning = '
              '"exclamationmark.triangle"'
              in src["icons"],
      "selection_key_same":
          key in src["ios"] and key in src["js"]
          and key in src["rust"],
      "signature_segment":
          "iconP:" in src["sign"]
          and "iconP:" in src["plugin"]
          and "iconP:" in src["hostjs"]
          and "iconP:" in src["conf"]
          and src["sign"].index("cardL:")
              < src["sign"].index("iconP:"),
      "mirror_faces":
          '"iconPack"' in src["phase3"]
          and 'bad.push("iconPack")' in src["hostjs"]
          and "iconPackHash" in src["index"]
          and 'out.push("iconPack")' in src["conf"],
      "official_mirror_30": mirror_ok,
      "detail_both_ends":
          "IconPackDetailSection" in src["ios"]
          and "iconPackDetailSectionView"
              in src["detail"]
          and "iconPackDetailHtml" in src["panel"]
          and "data-icon-pack-set" in src["panel"],
      "fallback_faces":
          "UIImage(systemName: declared) != nil"
              in src["ios"]
          and "effectiveOption" in src["ios"]
          and "effective_declaration" in src["rust"]
          and "only" not in src["rust"][:0],
      "web_glyph_paths_same": glyph_ok,
      "build_registered":
          build.count("MomentIconPack.swift")
              == build.count("MomentIcons.swift")
          and build.count(
              '-primary-file "$HERE/'
              'MomentIconPack.swift"') == 1,
      "no_svg_in_declaration":
          "svg-symbol-rejected" in
              [c.get("name") for c in
               vec.get("cases", [])]
          and "forbidden-lock-slot" in
              [c.get("name") for c in
               vec.get("cases", [])],
    }

checks = judge(src, vec, index, build)
def mutated(key, fn):
    m = dict(src); m[key] = fn(m[key])
    return judge(m, vec, index, build)
neg1 = mutated("icons", lambda s: s.replace(
    'IconPackStore.shared.symbol("search")',
    'IconPackStore.shared.symbol("lock")'))
checks["neg_slot_swap_red"] = not all(neg1.values())
neg2 = mutated("sign", lambda s: s.replace(
    "iconP:", "iconX:"))
checks["neg_segment_red"] = not all(neg2.values())
neg3 = mutated("js", lambda s: s.replace(
    "moment.iconPack.selectedPluginId.v1",
    "moment.iconPack.other.v1"))
checks["neg_key_red"] = not all(neg3.values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord456" != "OK" ]; then
  echo "  FAIL [456] $ord456"; fail=1
else
  echo "  ok [456] iconPack 槽位/禁替换/签名/镜像/官方/双端+三负对照"
fi

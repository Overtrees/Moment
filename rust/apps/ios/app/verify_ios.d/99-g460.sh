# verify_ios 分段 99：组 [460] 首页笔记卡
# 样式 noteCardLayout v1（2026-12-31 美观
# 插件扩围线 3/6）：照 cardLayout 纯数据
# 声明 radius/density/coverRatio/meta/
# titleLines/pinPosition；noteL 签名段四面
# 同序、工具严校验宿主宽降级（向量同判
# 认 conformance）、索引镜像、选择键双端
# 同字面宿主存、仅所选启用件生效回落
# 不变、滚动零解析（iOS 缓存值/Web 容器
# 类根单点）、官方三件同批。负对照：改
# 选择键/抽 noteL 段/改官方令牌必红。
echo "[460] noteCardLayout 首页笔记卡样式（负对照：改键/抽段/改令牌即红）"
ord460=$(python3 - <<'PYEOF'
import json
def read(p):
    try: return open(p).read()
    except Exception: return ""
src = {
 "swift_core": read("MomentCardLayout.swift"),
 "swift_grid": read("MomentHomeGrid.swift"),
 "swift_plugin": read("MomentBridgePlugin.swift"),
 "swift_detail": read("MomentCardStyleSettings.swift"),
 "rust": read("../../web/src/note_card_layout.rs"),
 "web_main": read("../../web/src/main.rs"),
 "web_css": read("../../web/styles/base.css"),
 "web_js": read("../../web/plugin-host/note-card-style.js"),
 "web_host": read("../../web/plugin-host/host.js"),
 "web_panel": read("../../web/plugin-host/panel.js"),
 "sign": read("../../../../bridge/plugins/sign-plugin.mjs"),
 "phase3": read("../../../../bridge/plugins/phase3-host.mjs"),
 "index": read("../../../../bridge/plugins/index.json"),
 "vectors": read("../../../../bridge/contract/note-card-layout-vectors.json"),
 "doc": read("../../../../docs/NOTE-CARD-LAYOUT.md"),
}
langs = {}
for c in ["zh-CN","zh-TW","en-US","ja-JP","ko-KR"]:
    try:
        langs[c] = json.loads(
            read("../../web/lang/%s.json" % c))
    except Exception:
        langs[c] = {}
KEY = "moment.noteCardStyle.selectedPluginId.v1"
OFFICIAL = {
 "app.moment.official.note-card-style-compact":
   ("m","compact","2.4","hidden",1,"hidden"),
 "app.moment.official.note-card-style-roomy":
   ("l","roomy","16:9","show",2,"trailing"),
 "app.moment.official.note-card-style-square":
   ("s","regular","1:1","show",3,"corner"),
}
def seg_order(s):
    return (0 <= s.find("cardL") < s.find("noteL")
            < s.find("att", s.find("noteL")))
def judge(src, langs):
    try:
        idx = json.loads(src["index"])
        plugins = idx.get("plugins", [])
    except Exception:
        plugins = []
    by_id = {e.get("id"): e for e in plugins}
    # 改判血统（2026-12-31 美观扩围六线汇合）：
    # 官方索引 50→61 件，计数认 61。
    official_ok = len(plugins) == 61 and all(
        (lambda d, want: d is not None and (
            d.get("radius"), d.get("density"),
            d.get("coverRatio"), d.get("meta"),
            d.get("titleLines"),
            d.get("pinPosition")) == want)(
            (by_id.get(i) or {}).get("noteCardLayout"),
            want)
        for i, want in OFFICIAL.items())
    try:
        vec = json.loads(src["vectors"])
        vec_ok = (vec.get("version") == 1
            and len(vec.get("cases", [])) == 11
            and vec.get("default", {}).get(
                "pinPosition") == "leading"
            and vec.get("default", {}).get(
                "titleLines") == 0)
    except Exception:
        vec_ok = False
    return {
      "selection_key_both_ends":
          KEY in src["swift_core"]
          and KEY in src["rust"]
          and KEY in src["web_js"],
      "signature_segment_order":
          seg_order(src["sign"])
          and seg_order(src["web_host"])
          and seg_order(src["swift_plugin"]),
      "strict_and_mirror":
          "validateNoteCardLayout" in src["sign"]
          and "validateNoteCardLayout" in src["phase3"]
          and "noteCardLayout" in src["phase3"],
      "vectors_11_default":
          vec_ok,
      "official_three_index_61":
          official_ok,
      "ios_cached_value_only":
          "NoteCardStyleStore.shared" in src["swift_grid"]
          and "noteStyleStore.style" in src["swift_grid"]
          and "noteCardLayoutRaw" not in src["swift_grid"]
          and "NoteCardStyleSelection"
              not in src["swift_grid"],
      "web_container_class_root":
          "classes_from_storage()" in src["web_main"]
          and "ncl-radius-" in src["rust"]
          and ".ncl-radius-s" in src["web_css"]
          and ".ncl-pin-corner" in src["web_css"],
      "detail_injection_both":
          "NoteCardStyleDetailSection"
              in src["swift_detail"]
          and "noteCardStyleDetailHtml"
              in src["web_panel"],
      "fallback_doc":
          "仅安装不生效" in src["doc"]
          and "滚动零解析" in src["doc"]
          and KEY in src["doc"],
      "five_lang_title_key":
          len({len(v) for v in langs.values()}) == 1
          and all(
              (d.get("bridge.note_card_style_title")
               or "").strip()
              for d in langs.values()),
    }
checks = judge(src, langs)
neg1 = dict(src)
neg1["swift_core"] = src["swift_core"].replace(
    KEY, "moment.noteCardStyle.gone")
checks["neg_key_red"] = not all(
    judge(neg1, langs).values())
neg2 = dict(src)
neg2["sign"] = src["sign"].replace("noteL", "goneL")
checks["neg_segment_red"] = not all(
    judge(neg2, langs).values())
neg3 = dict(src)
neg3["index"] = src["index"].replace(
    '"pinPosition": "corner"',
    '"pinPosition": "leading"', 1)
checks["neg_official_token_red"] = not all(
    judge(neg3, langs).values())
bad = [k for k, v in checks.items() if not v]
print("OK" if not bad else "FAIL:" + ",".join(bad))
PYEOF
)
if [ "$ord460" != "OK" ]; then
  echo "  FAIL [460] $ord460"; fail=1
else
  echo "  ok [460] noteCardLayout 声明/签名/镜像/回落/零解析/官方三件+三负对照"
fi

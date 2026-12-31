# verify_ios 分段 99：组 [473] 插件页真分页
# +懒加载（2026-12-31 用户真机报插件页进入
# 卡定因根治）：后端静态分页面（meta+页长16
# +分类页，gen-index-pages 派生）与 index.json
# 逐字重构一致、陈旧页零残留；iOS/Web 双端
# 进页只拉 meta+第1页、近底懒加载下一页、
# 计数/更新认 slim、按 id 认 slim.page 拉页
# 定位、全量进页路整退役。
# 负对照：页长改10/分页条目漂移/全量路回潮/
# 哨兵删除任一合成变异必红。
echo "[473] 插件页真分页+懒加载双端同机制（负对照：页长漂移/条目漂移/全量回潮/哨兵删即红）"
ord473=$(python3 - <<'PYEOF'
import json, pathlib
def read(p):
    try: return pathlib.Path(p).read_text()
    except Exception: return ""
def judge(root, ios_page, ios_settings, web_host, web_panel):
    plug = pathlib.Path(root) / "bridge/plugins"
    try:
        index = json.loads((plug / "index.json").read_text())
        meta = json.loads((plug / "index-meta.json").read_text())
    except Exception:
        return {"backend": False}
    plugins = index["plugins"]
    page_size = meta.get("pageSize")
    def load(name):
        try: return json.loads((plug / name).read_text())
        except Exception: return None
    def recon(cat):
        pages = meta.get("pages", {}).get(cat, 0)
        out = []
        for n in range(1, pages + 1):
            name = (f"index-p{n}.json" if cat == "all"
                    else f"index-cat-{cat}-p{n}.json")
            doc = load(name)
            if not doc or doc.get("page") != n \
               or doc.get("pageSize") != page_size \
               or len(doc.get("plugins", [])) > page_size:
                return None
            out += doc["plugins"]
        return out
    cats = ["ops", "diag", "create", "connector"]
    backend = (
        page_size == 16
        and meta.get("total") == len(plugins)
        and meta.get("counts", {}).get("all") == len(plugins)
        and all(meta.get("counts", {}).get(c)
                == sum(1 for p in plugins
                       if p.get("icon", {}).get("tint") == c)
                for c in cats)
        and recon("all") == plugins
        and all(recon(c) == [p for p in plugins
                             if p.get("icon", {}).get("tint") == c]
                for c in cats)
        and len(meta.get("slim", [])) == len(plugins)
        and all(s["id"] == p["id"]
                and s["version"] == p["version"]
                and s["page"] == i // page_size + 1
                for i, (s, p) in enumerate(
                    zip(meta["slim"], plugins))))
    stale = [p.name for p in plug.glob("index-*.json")
             if p.name not in
             {"index.json", "index-meta.json"}
             and not any(p.name == f"index-p{n}.json"
                         for n in range(1, meta.get("pages", {}).get("all", 0) + 1))
             and not any(p.name == f"index-cat-{c}-p{n}.json"
                         for c in cats
                         for n in range(1, meta.get("pages", {}).get(c, 0) + 1))]
    return {
      "backend": backend and not stale,
      "ios_page_fetch": "fetchMeta" in ios_page
          and "fetchPage" in ios_page
          and "index-meta.json" in ios_page
          and "loadNextPage" in ios_page
          and "slimEntry" in ios_page,
      "ios_lazy_ui": "LazyVStack" in ios_settings
          and "loadNextPage" in ios_settings,
      "ios_no_full": "indexEntries" not in ios_page + ios_settings
          and "BridgePluginIndex.fetch(" not in ios_page + ios_settings,
      "web_page_fetch": "fetchMeta" in web_host
          and "fetchPage" in web_host
          and "index-meta.json" in web_host
          and "fetchEntryById" in web_host,
      "web_lazy_ui": "IntersectionObserver" in web_panel
          and "store-sentinel" in web_panel,
      "web_no_full": "fetchIndex" not in web_host + web_panel
          and "storeEntries" not in web_panel,
    }
root = "../../../.."
ios_page = read("MomentBridgePluginIndexPage.swift")
ios_settings = read("MomentBridgePluginSettings.swift") \
    + read("MomentBridgePluginStoreFilter.swift")
web_host = read("../../web/plugin-host/host.js")
web_panel = read("../../web/plugin-host/panel.js")
base = judge(root, ios_page, ios_settings, web_host, web_panel)
bad = [k for k, v in base.items() if not v]
mutants = [
    judge(root, ios_page.replace("index-meta.json", "index.json"),
          ios_settings, web_host, web_panel),
    judge(root, ios_page, ios_settings.replace("LazyVStack", "VStack"),
          web_host, web_panel),
    judge(root, ios_page, ios_settings,
          web_host.replace("fetchMeta", "fetchIndex"), web_panel),
    judge(root, ios_page, ios_settings, web_host,
          web_panel.replace("IntersectionObserver", "MutationObserver")),
]
neg_ok = all(not all(m.values()) for m in mutants)
print("OK" if not bad and neg_ok
      else "FAIL " + ",".join(bad)
      + (" neg" if not neg_ok else ""))
PYEOF
)
if [ "$ord473" = "OK" ]; then echo "  ✓ [473] 插件页真分页+懒加载双端同机制+负对照"; else echo "  ✗ [473] $ord473"; fail=1; fi

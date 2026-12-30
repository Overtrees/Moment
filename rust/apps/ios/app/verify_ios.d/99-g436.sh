# verify_ios 分段 99：组 [436] 卡片副题口径
# （2026-12-30 用户裁定：副题只认作者/歌手
# 昵称，拿不到为空，永不回落平台名与来源
# 行重复）。Worker 单点清洗+各解析器回落
# 改空、iOS 入库与显示双清、Web 同。负对照：
# 任一解析器 subtitle 回落平台名字面、任一
# 面缺清洗即红；旧形态合成串自检必红。
echo "[436] 卡片副题只认作者（负对照：平台名回落即红）"
ord436=$(python3 - <<'PYEOF'
import re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
worker = code("../../../../bridge/meta-worker/worker.js")
ios_in = code("MomentEditorModelCards.swift")
ios_view = code("MomentCardBlockView.swift")
web = code("../../web/src/blocks.rs")
web_in = code("../../web/src/editor/cards.rs")

PLAT = "小红书|rednote|QQ音乐|抖音|哔哩哔哩|微信公众号|微博|Spotify|Apple Music|网易云音乐"
def judge(worker, ios_in, ios_view, web, web_in):
    return {
      # Worker：单点清洗在位且主路由+微博面认之
      "worker_clean_single":
          (worker.count("function cleanSubtitle") == 1
           and worker.count("cleanSubtitle(") >= 3)
          or (worker.count("function finalize") == 1
              and "isRedundantSubtitle" in worker),
      # Worker：无解析器 subtitle 回落平台名字面
      # （清洗集定义行本身不算回落）
      "worker_no_platform_fallback":
          not re.search(
              r'subtitle:\s*[^,\n]*"(' + PLAT + r')"',
              worker)
          and not re.search(
              r'subtitle\s*=\s*"(' + PLAT + r')"',
              worker),
      # iOS：入库清+显示清（存量卡）
      "ios_both_clean":
          "platformSubs" in ios_in
          and "platformSubs" in ios_view,
      # Web：清洗单点+双显示面+入库面认之
      "web_both_clean":
          web.count("fn clean_card_subtitle") == 1
          and web.count("clean_card_subtitle(") >= 3
          and "clean_card_subtitle" in web_in,
    }

checks = judge(worker, ios_in, ios_view, web, web_in)
checks["inputs_nonempty"] = all(
    len(x) > 1000 for x in
    (worker, ios_in, ios_view, web, web_in))
# 负对照：旧形态（小红书回落平台名）合成必红
old = judge(
    worker.replace('subtitle: (nick && nick[1]) || ""',
                   'subtitle: (nick && nick[1]) || "小红书"'),
    ios_in, ios_view, web, web_in)
checks["neg_old_form_red"] = \
    not old["worker_no_platform_fallback"]
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord436" ] && ok "CC436 卡片副题只认作者三面在位" \
  || bad "CC436 缺项：$ord436"

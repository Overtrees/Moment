# verify_ios 分段 99：组 [435] 链接卡 error
# 面重试入口（2026-12-30 不对称根治：音乐
# error 卡有重试钮、链接 err 卡无，占位判
# error 后永挂）。双端同认同一重试写者：
# iOS retryButton 单点双面共用、Web 链接
# err 分支认 CardRetry。负对照：任一面缺钮、
# 钮未认 error 闸、写者双份、Web 钮冒泡
# 开链任一即红；旧形态合成串自检必红。
echo "[435] 链接卡error重试入口（负对照：缺钮/无闸/双写者即红）"
ord435=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
card = code("MomentCardBlockView.swift")
web = code("../../web/src/blocks.rs")
css = open("../../web/styles/editor.css").read()

def seg(s, a, b):
    i, j = s.find(a), s.find(b)
    return s[i:j] if 0 <= i < j else ""

err = seg(card, "private var errCard",
          "private var skeleton")
errc = seg(card, "private var errorCard",
           "private var inputPill")
link = seg(web, '"link-card" =>',
           '"imgTextCard" =>')

def judge(err, errc, card, link):
    return {
      # iOS：钮定义恰一、双面共用、写者恰一
      "ios_single_button":
          card.count("private var retryButton") == 1
          and "retryButton" in err
          and "retryButton" in errc
          and card.count("editor.startResolveCard(block)")
              == 1
          and card.count('Lang.t("media.retry")') == 1,
      # iOS：err 面钮认 error+有 url 闸
      # （loading 在飞不重复触发）
      "ios_err_gated":
          'status == "error", !cardURL.isEmpty' in err,
      # Web：链接 err 分支认 CardRetry 同写者
      # + error 闸 + 钮不冒泡开链
      "web_link_retry":
          "CardRetry" in link
          and 'status == "error"' in link
          and "link-card-retry" in link
          and "stop_propagation" in link,
    }

checks = judge(err, errc, card, link)
checks["web_css"] = ".link-card-retry" in css
# 负对照：旧形态（err 面无钮）合成串必红
old = judge(err.replace("retryButton", ""),
            errc, card, link)
checks["neg_old_form_red"] = \
    not old["ios_single_button"]
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord435" ] && ok "CC435 链接卡error重试入口双端在位" \
  || bad "CC435 缺项：$ord435"

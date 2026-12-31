# verify_ios 分段 99：组 [444] QQ音乐卡链接
# 提取与种子长链（fix_qq_card_url_extract，
# 2026-12-31 真机302定因）：①种子 dm3 由已
# 过期 QQ 分享短链换标准长链 songDetail/MID
# （双端种子+FFI夹具，旧死链仅存量修复判据
# 各一处残留）；②存量定向修复（iOS marker
# 一次性/Web 状态自止，只认 dm3 恰旧死链）；
# ③编辑链接保存双端走 extract 单点、提取不
# 到不写坏 url；④解析入口归一自愈（无 host/
# @署名污染先提取回写，提取不到 error 不打
# Worker）；⑤提取单点 @ 分享署名终止（双端
# 同判据，行为样本由 Web 单测
# extract_share_suffix_terminates_at_at 锁）。
# 负对照：种子死短链形态/编辑写者绕过
# extract/解析入口无归一/提取无 @ 终止任一
# 合成旧形态必红。
echo "[444] QQ卡链接提取与种子长链（负对照：死短链/绕过extract/无归一即红）"
ord444=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))

NEW = "https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns"
OLD = "https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO"
seed = code("MomentLibrarySeed.swift")
load = code("MomentLibraryLoad.swift")
row = code("MomentEditorBlockRow.swift")
cards = code("MomentEditorModelCards.swift")
pill = code("MomentBlockViews.swift")
webmain = code("../../web/src/main.rs")
webcards = code("../../web/src/editor/cards.rs")
weblayers = code("../../web/src/editor/layers.rs")
ffi = code("../../../crates/ffi/src/lib.rs")

def seg(text, start, end=None):
    i = text.find(start)
    if i < 0:
        return ""
    j = text.find(end, i) if end else -1
    return text[i:j] if j > i else text[i:]

def judge(seed, load, row, cards, pill,
          webmain, webcards, weblayers, ffi):
    demo = seg(seed, "static func demoSeedMemos",
               "static let guideRefreshKey")
    sample = seg(webmain, "fn sample_data_at",
                 "mod seed_tests")
    extract_ios = seg(cards, "static func extractCardURL",
                      "static func musicPlatformTag")
    resolve_ios = seg(cards, "func startResolveCard",
                      "func submitMusicInput")
    extract_web = seg(webcards,
                      "fn extract_card_url_scan",
                      "pub(super) fn extract_card_url")
    resolve_web = seg(webcards,
                      "pub(super) fn spawn_resolve_card",
                      "fn extract_card_url_scan")
    return {
      # A 种子长链：双端种子段含长链不含死链；
      # 死链仅修复判据残留（iOS 恰1/Web 判据+单测夹具）
      "seed_ios_long": NEW in demo and OLD not in demo
          and seed.count(OLD) == 1,
      "seed_web_long": NEW in sample and OLD not in sample
          and webmain.count(OLD) == 2,
      "ffi_long": NEW in ffi and OLD not in ffi,
      # B 存量定向修复双端在位+接入
      "repair_ios": "dm3QQRepairKey" in seed
          and "func repairDemoMusicDm3" in seed
          and load.count("dm3QQRepairKey") >= 2,
      "repair_web": "fn seed_dm3_qq_repair" in webmain
          and "seed_dm3_qq_repair(&mut parsed)" in webmain,
      # C 编辑链接写者走 extract 单点（双端）
      "edit_ios_extract":
          "extractCardURL(ui.musicURLDraft)" in row,
      "edit_web_extract":
          "extract_card_url(&raw)" in weblayers,
      # 斜杠 input 胶囊粘贴即检提取提交
      "pill_paste_extract":
          "extractCardURL(" in pill
          and "submitMusicInput(" in pill,
      # D 解析入口归一（双端决策行+hostless判据）
      "resolve_ios_normalize":
          "CARD url normalize" in resolve_ios
          and "hostless" in resolve_ios
          and "extractCardURL(rawURL)" in resolve_ios,
      "resolve_web_normalize":
          "url normalize" in resolve_web
          and "hostless" in resolve_web
          and "extract_card_url(&url)" in resolve_web,
      # 提取单点 @ 署名终止（双端 authority 判据）
      "extract_ios_at": "authorityEnd" in extract_ios
          and "hasCJK" in extract_ios,
      "extract_web_at": "authority_end" in extract_web
          and "4e00" in extract_web,
    }

checks = judge(seed, load, row, cards, pill,
               webmain, webcards, weblayers, ffi)
# 负对照一：种子退回死短链形态必红
old_seed = judge(seed.replace(NEW, OLD), load, row,
                 cards, pill, webmain, webcards,
                 weblayers, ffi)
checks["neg_dead_seed_red"] = not old_seed["seed_ios_long"]
# 负对照二：编辑写者绕过 extract（draft 原样写）必红
bypass = judge(seed, load,
               row.replace(
                   "extractCardURL(ui.musicURLDraft)",
                   "ui.musicURLDraft"),
               cards, pill, webmain, webcards,
               weblayers, ffi)
checks["neg_edit_bypass_red"] = \
    not bypass["edit_ios_extract"]
# 负对照三：解析入口无归一（删决策行段）必红
nonorm = judge(seed, load, row,
               cards.replace("CARD url normalize",
                             "CARD resolve"),
               pill, webmain, webcards,
               weblayers, ffi)
checks["neg_no_normalize_red"] = \
    not nonorm["resolve_ios_normalize"]
# 负对照四：提取无 @ 终止（删 authority 判据）必红
noat = judge(seed, load, row,
             cards.replace("authorityEnd", "scanEnd"),
             pill, webmain, webcards,
             weblayers, ffi)
checks["neg_no_at_terminate_red"] = \
    not noat["extract_ios_at"]
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord444" ] && ok "CC444 QQ卡链接提取与种子长链双端在位" \
  || bad "CC444 缺项：$ord444"

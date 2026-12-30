# verify_ios 分段 99：组 [437] 卡平台定型注册
# 表单源（2026-12-30 用户定调多平台持续拓
# 展：平台 id/hosts/卡型一行登记、新增只加
# 一条）。审计缺格一次根治：占位清单漏微博
# 正文/微信公众号文章/微信文章 (需验证)/微
# 博/Apple Music/B站视频 BV 前缀假 ready；
# 内嵌分享仅音乐+b23+小红书成卡（抖音/微信
# /微博/bilibili 长链不成卡）；域名子串误判
# 且 c6.y.qq.com/spotify.app.link 落
# link-card；link loading 无骨架与 err 同
# 面；副题=来源重复；hydrate 失败清既有
# meta。行为锁：BlockKind 宿主 swiftc 编译
# 运行全格（卡型/成卡/子串负例/占位/副题去
# 重/resolve 决策/meta 开放合并/面型）。
# 负对照：任一接线腿抽除判红、旧子串表形
# 态合成串必红。
echo "[437] 卡平台注册表单源（负对照：子串判定/占位漏项/清meta即红）"
ord437=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
kind = code("MomentBlockKind.swift")
cards = code("MomentEditorModelCards.swift")
model = code("MomentEditorModel.swift")
view = code("MomentCardBlockView.swift")

def judge(kind, cards, model, view):
    return {
      # 注册表单源恰一、旧子串表零残留
      "registry_single":
          kind.count("enum CardPlatform") == 1
          and "static let rows" in kind
          and "musicHosts" not in cards
          and "musicHosts" not in model
          and "mediaHosts" not in cards
          and "failTitles" not in cards,
      # host 后缀判定在位、无 URL 子串定型
      "host_suffix":
          'h.hasSuffix("." + $0)' in kind
          and "url.contains($0)" not in cards
          and 'cardURL.contains("bilibili")'
              not in view
          and 'url.contains("qq.com")' not in cards,
      # 消费方全认注册表派生
      "consumers":
          "CardPlatform.cardType(forURL: url)"
              in cards
          and "CardPlatform.isShareCardURL(url)"
              in cards
          and "CardPlatform.musicTag(forURL: url)"
              in cards
          and "CardPlatform.resolveOutcome("
              in cards
          and "CardPlatform.mergedMeta(" in cards
          and "CardPlatform.isUsableTitle(metaTitle)"
              in model
          and "CardPlatform.displaySubtitle("
              in view
          and "CardPlatform.platformSubtitles"
              in view
          and "CardPlatform.platformSubtitles"
              in cards,
      # hydrate 失败不清既有 meta：解析链内清
      # meta 只在 errorClear 支（音乐输入新链
      # 清 meta 不在本段）
      "no_clear_existing":
          cards.split("func startResolveCard")[1]
              .split("func submitMusicInput")[0]
              .count('n["meta"] = NSNull()') == 1
          and "case .errorClear:" in cards
          and "case .keepExisting:" in cards
          and "case .errorKeepExisting:" in cards,
      # link loading 骨架面型派生在位
      "link_skeleton":
          'i.status == "loading"' in kind
          and "(isMusic || !usableTitle)" in kind
          and "CardPlatform.isUsableTitle(i.title)"
              in kind,
    }

srcs = (kind, cards, model, view)
checks = judge(*srcs)
# 负对照：逐腿抽除接线必红
mutants = []
for i, old in [
        (0, "enum CardPlatform"),
        (0, 'h.hasSuffix("." + $0)'),
        (1, "CardPlatform.isShareCardURL(url)"),
        (1, "case .errorClear:"),
        (0, "(isMusic || !usableTitle)")]:
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
# 负对照：旧子串表形态合成串必红
old = judge(kind,
            cards + "\nlet mediaHosts = Self.musicHosts\n"
            + "mediaHosts.contains { url.contains($0) }",
            model + "\nstatic let musicHosts = []",
            view)
checks["neg_old_form_red"] = \
    not old["registry_single"] \
    and not old["host_suffix"]
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord437" ] && ok "CC437 注册表接线单源在位" \
  || bad "CC437 缺项：$ord437"
# 行为锁：注册表+面型纯函数宿主编译运行全格
CC437D=$(mktemp -d)
cat > "$CC437D/main.swift" <<'CC437EOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) {
    if !c { failures += 1; print("FAIL \(n)") }
}
for u in ["https://music.163.com/song?id=1",
          "https://163cn.tv/abc",
          "https://c6.y.qq.com/base/fcgi-bin/u?__=x",
          "https://qqmusic.qq.com/x",
          "https://music.apple.com/cn/song/x/1",
          "https://open.spotify.com/track/x",
          "https://spotify.app.link/abc"] {
    check(CardPlatform.cardType(forURL: u)
          == "musicCard", "music \(u)")
    check(CardPlatform.isShareCardURL(u),
          "share \(u)")
}
for u in ["https://www.bilibili.com/video/BV1xx",
          "https://b23.tv/abc",
          "https://www.xiaohongshu.com/explore/x",
          "https://xhslink.com/a",
          "https://v.douyin.com/abc/",
          "https://www.iesdouyin.com/share/video/1",
          "https://mp.weixin.qq.com/s/abc",
          "https://weibo.com/123/abc",
          "https://m.weibo.cn/status/123",
          "https://t.cn/abc"] {
    check(CardPlatform.cardType(forURL: u)
          == "link-card", "link \(u)")
    check(CardPlatform.isShareCardURL(u),
          "share \(u)")
}
// 子串误判负对照：伪装域/路径含域名恒不成卡
for u in ["https://music.163.com.evil.com/song",
          "https://evilmusic.163.com/song",
          "https://evil.com/music.163.com",
          "https://www.qq.com/x",
          "https://spotify.app.link.evil.com/x",
          "https://bilibili.com.evil.com/video/BV1"] {
    check(!CardPlatform.isShareCardURL(u),
          "evil \(u)")
}
check(CardPlatform.musicTag(
    forURL: "https://c6.y.qq.com/x") == "qq",
    "tag qq c6")
check(CardPlatform.musicTag(
    forURL: "https://www.qq.com/x") == "other",
    "tag qq.com other")
for t in ["QQ音乐分享", "微博正文", "微信公众号文章",
          "微信文章 (需验证)", "微博", "Apple Music",
          "小红书", "未命名页面", "抖音视频",
          "Bilibili视频", "微信公众号",
          "B站视频 BV1abc",
          "rednote (小红书) 笔记"] {
    check(CardPlatform.isPlaceholderTitle(t),
          "placeholder \(t)")
}
for t in ["真歌名", "B站视频剪辑教程", "微博营销观察"] {
    check(!CardPlatform.isPlaceholderTitle(t),
          "real \(t)")
}
check(CardPlatform.displaySubtitle(
    subtitle: "Apple Music",
    source: "Apple Music") == "", "sub dedupe")
check(CardPlatform.displaySubtitle(
    subtitle: "某作者", source: "微博") == "某作者",
    "sub author kept")
check(CardPlatform.resolveOutcome(
    newTitle: "微博正文", existingTitle: "旧题",
    hasExistingMeta: true) == .keepExisting,
    "hydrate fail keeps existing")
check(CardPlatform.resolveOutcome(
    newTitle: nil, existingTitle: "",
    hasExistingMeta: true) == .errorKeepExisting,
    "error keeps meta")
check(CardPlatform.resolveOutcome(
    newTitle: nil, existingTitle: nil,
    hasExistingMeta: false) == .errorClear,
    "error clears only when none")
let merged = CardPlatform.mergedMeta(
    existing: ["cover": "c1", "subtitle": "作者"],
    new: ["title": "新", "cover": "",
          "newField": "v"])
check(merged["cover"] as? String == "c1"
      && merged["newField"] as? String == "v",
      "meta open merge")
func face(_ type: String, _ status: String,
          _ title: String = "") -> CardFace {
    CardFace.derive(CardFaceInput(
        type: type, status: status, url: "u",
        title: title, hasFileId: false,
        nodeImage: false, fileCount: 0))
}
check(face("link-card", "loading") == .skeleton,
      "link loading skeleton")
check(face("link-card", "loading", "微博正文")
      == .skeleton, "link loading placeholder")
check(face("link-card", "loading", "真题")
      == .readyCard, "link refresh keeps ready")
check(face("link-card", "error") == .errCard,
      "link error errCard")
check(face("link-card", "ready", "微博")
      == .errCard, "link placeholder not ready")
check(face("musicCard", "ready", "Apple Music")
      == .errorCard, "music placeholder error")
print(failures == 0 ? "CC437_PASS"
      : "CC437_FAIL \(failures)")
if failures > 0 { exit(1) }
CC437EOF
SWIFTC437=""
for c437 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
  "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c437" ] && [ -x "$c437" ]; then
    SWIFTC437="$c437"; break
  fi
done
if [ -n "$SWIFTC437" ] \
   && "$SWIFTC437" -O -o "$CC437D/test" \
        "${KIND:-MomentBlockKind.swift}" \
        "$CC437D/main.swift" 2>"$CC437D/err.log" \
   && [ "$("$CC437D/test" 2>/dev/null)" \
        = "CC437_PASS" ]; then
  ok "CC437 注册表行为全格（卡型/成卡/占位/骨架/保meta）"
else
  bad "CC437 注册表行为漂移（swiftc=$SWIFTC437）"
  sed 's/^/    CC437: /' "$CC437D/err.log" | head -5
  "$CC437D/test" 2>/dev/null | sed 's/^/    CC437: /' | head -5
fi
rm -rf "$CC437D"

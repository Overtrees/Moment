# verify_ios 分段 15：组 [275]（音乐卡封面留白根治）。
echo "[275] 音乐卡封面留白根治（fix_music_cover_strip：封面盒宽锚定 .fill+maxWidth 满卡宽、旧 .fit 有限高提案下按高收缩致右侧白条退役；Apple mzstatic wp 垫图归一收 CardCoverURL.normalizeMzstatic 纯核心对齐 Web proxy_img、旧内联 bb 正则漏 wp 退役；负对照：封面回 .fit、wp 形不归一、bf/异主机误改任一即红）"
# MC275-2 单点锁：纯核心独占归一、getter 恰一接入、旧内联 bb 正则零残留。
if census @f "$IMGCORE" 'static func normalizeMzstatic' =1 \
   @f "$BVIEWSALL" 'CardCoverURL.normalizeMzstatic(u)' =1 \
   '"600x600bb."' A; then
  ok "MC275-2 mzstatic 归一单点（纯核心 + getter 恰一接入 + 内联正则退役）"
else
  bad "MC275-2 mzstatic 归一单点漂移"
fi
# MC275-3 封面宽锚定锁：ready + 骨架两封面面恒 .fill 满宽、.fit 零残留
# （锁构造行为面：盒宽恒 = 卡宽，不锁像素数值）。
MC275_FILL=$(awk 'index($0,".aspectRatio(2.4, contentMode: .fill)"){n++} END{print n+0}' MomentCardBlockView.swift)
MC275_ALL=$(awk 'index($0,".aspectRatio(2.4,"){n++} END{print n+0}' MomentCardBlockView.swift)
if [ "$MC275_FILL" -gt 0 ] && [ "$MC275_FILL" = "$MC275_ALL" ] \
   && census @f MomentCardBlockView.swift \
   '.aspectRatio(2.4, contentMode: .fit)' A; then
  ok "MC275-3 封面盒宽锚定（ready/骨架双面 .fill、.fit 零残留）"
else
  bad "MC275-3 封面盒宽锚定漂移"
fi

echo "[276] 音乐卡封面 mzstatic 归一行为表驱动（宿主实跑段，静态段分类 TREE：纯核心抽段编译运行，wp/bb 改写与 bf/异主机透传负对照）"
# MC275-1 行为表驱动：纯核心与内嵌断言体宿主 swiftc 编译运行
# （wp 实测形/bb 升尺寸/幂等/查询串 + bf/异主机/无尺寸段负对照，
# 语料与 Web blocks.rs proxy_img_tests 同源）。
MC275D=$(mktemp -d)
cat > "$MC275D/main.swift" <<'MCEOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let cases: [(String, String)] = [
    ("https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/f6/d9/14/f6d914d4-d164-9eff-fc73-b537bfd24764/cover.jpg/1200x630wp-60.jpg",
     "https://is1-ssl.mzstatic.com/image/thumb/Music211/v4/f6/d9/14/f6d914d4-d164-9eff-fc73-b537bfd24764/cover.jpg/600x600bb.jpg"),
    ("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/1200x630wp.png",
     "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/600x600bb.png"),
    ("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/1200x630wp-60.jpg?x=1",
     "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/600x600bb.jpg?x=1"),
    ("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/100x100bb.jpg",
     "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/600x600bb.jpg"),
    ("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/600x600bb.jpg",
     "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/600x600bb.jpg"),
    ("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/1200x630bf-60.jpg",
     "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg/1200x630bf-60.jpg"),
    ("https://example.com/img/1200x630wp-60.jpg",
     "https://example.com/img/1200x630wp-60.jpg"),
    ("https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg",
     "https://is1-ssl.mzstatic.com/image/thumb/Music/v4/aa/cover.jpg"),
    ("", ""),
]
for (idx, c) in cases.enumerated() {
    check(CardCoverURL.normalizeMzstatic(c.0) == c.1,
          "case \(idx)")
}
if failures == 0 {
    print("MZ_COVER_PASS")
} else {
    print("MZ_COVER_FAIL \(failures)")
    exit(1)
}
MCEOF
SWIFTC275=""
for c275 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c275" ] && [ -x "$c275" ]; then
    SWIFTC275="$c275"; break
  fi
done
if [ -n "$SWIFTC275" ] \
   && "$SWIFTC275" -O -o "$MC275D/mz_test" \
        "$IMGCORE" "$MC275D/main.swift" 2>"$MC275D/err.log" \
   && [ "$("$MC275D/mz_test" 2>/dev/null)" = "MZ_COVER_PASS" ]; then
  ok "MC275-1 mzstatic wp/bb 归一行为表驱动全过（改写五形 + 透传四形、与 Web proxy_img 同果）"
else
  bad "MC275-1 mzstatic 归一行为表驱动失败（swiftc=$SWIFTC275）"
  sed 's/^/    MC275-1: /' "$MC275D/err.log" | head -5
  "$MC275D/mz_test" 2>/dev/null | sed 's/^/    MC275-1: /' | head -5
fi
rm -rf "$MC275D"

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

echo "[277] 日志分享窗口呈现锁（诊断两页直呈 MultiSharePresenter、无 SwiftUI sheet 包活动 VC；负对照：shareURL/sheet 回潮即红）"
# 定因（2026-12-22 真机）：.sheet 包 UIActivityViewController
# 完成退场容器滞留，退后台快照残留白面；窗口呈现完成
# 回调即隐窗（dismissPresented），快照无分享面。
ord277=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
d = strip("MomentDiagView.swift")
o = strip("MomentHomeMultiExportOptions.swift")
checks = {
  "diag_direct_present": d.count(
      "MultiSharePresenter.present(") == 2
      and 'src: "diag-view"' in d
      and 'src: "diag-logpage"' in d,
  "no_sheet_share": "shareURL" not in d
      and "ShareSheet(url:" not in d,
  "presenter_hides_window":
      "win.isHidden = true" in o
      and "completionWithItemsHandler" in o,
  # 212 真机白条仍在：完成回调晚于退后台快照，
  # 失活隐窗/回前台恢复为快照守卫单点。
  "snapshot_guard":
      "willResignActiveNotification" in o
      and "didBecomeActiveNotification" in o
      and "window?.isHidden = true" in o
      and "src=snapshot-guard" in o,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord277" ] && ok "SH277 日志分享窗口呈现（直呈两处、无 sheet 容器、完成隐窗）" \
  || bad "SH277 日志分享呈现缺项：$ord277"

echo "[278] 连击守卫+点按跟手锁（连击认系统 tapCount 第二击起不折叠、落位前零同步刷盘、原子面按落点收敛、时延真值入决策行；负对照：守卫删除/恢复自研时距常数/恢复 crumb 同步刷盘/恢复全量面扫描任一即红）"
ord278=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
t = strip("MomentEditorTextViewTap.swift") + strip("MomentEditorTextView.swift")  # SZ216拆分合读（点按段原序在前）
checks = {
  "streak_guard": "lastTouchTapCount >= 2" in t
      and "lastTouchTapCount = t.tapCount" in t
      and "tapStreak" not in t
      and "gesture=multi-tap" in t,
  "no_explicit_menu": "presentCaretEditMenu" not in t
      and "showMenu" not in t,
  # 20:37 真机：互斥仲裁吞系统连击、单点折叠
  # 吞点蓝区菜单——同时识别+延迟折叠+蓝区守卫。
  "simultaneous": "shouldRecognizeSimultaneouslyWith" in t,
  # 改判（259 系统单写者）：自研落点写整删，观测拍零选区写。
  "immediate_place": "handleEditTap" not in t
      and "writer=system" in t
      and "pendingTap" not in t
      and "delaysTouchesEnded = false" in t,
  "sel_menu_guard": "verdict=sel-menu" in t
      and "selectionRects(for: tr)" in t,
  # 247 真机：native-hold 系统落点列向不跟随
  # （同行多 x 同 caret）——同拍新鲜点位显式
  # 落点单源，延迟待办/陈旧点位零残留。
  "tap_place_guard": "verdict=tap-place" in t
      and "caretBefore=" in t
      and "preTapRange" not in t,
  # 250 真机通过后跟手打磨：落位前零同步刷
  # 盘（tap-step crumb 退役）、原子面账按落
  # 点±1 收敛、时延真值；菜单消隐认系统不叠层。
  "no_sync_crumb": "crumb(" not in t
      and "tap-step" not in t,
  "atom_scope": "scopedBlocks" in t
      and "handleAtomTap(g, caretOff: caretOff)" in t,
  "no_menu_layer": "hideMenu()" not in t,
  "latency_diag": "msDown=" in t
      and "msHandler=" in t,
  # 组字期点按全让系统：marked 守卫在原子面/
  # 落点计算之前（光标单点真值，负对照：守卫
  # 后移或删即红）。
  "composing_guard": t.find("verdict=composing")
      < t.find("handleAtomTap(g, caretOff:"),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord278" ] && ok "DT278 连击守卫在位、点按路无显式菜单呈现（光标位长按菜单见282）" \
  || bad "DT278 连击守卫缺项：$ord278"

echo "[279] next-caret 真触摸锁（旧合成 selector 零残留+idb 分支+tap-place 判据；负对照：恢复 perform 合成驱动或删 workflow 分支即红）"
ord279=$(python3 - <<'PYEOF'
def rd(p):
    return open(p).read()
sim = rd("MomentSimNext.swift")
wf = rd("../../../../.github/workflows/ios-simulator.yml")
reg = rd("../../../../scripts/sim_scenes.tsv")
checks = {
  # 45a33019 单识别器整替后 handleEditTap: selector
  # 不存在，合成 perform 恒零驱动（假覆盖根因）。
  "no_synthetic_selector": 'Selector(("handleEditTap:"))' not in sim,
  "scene_publishes_target": "nextcaret target" in sim
      and "nextcaret ALL PASS" in sim,
  "workflow_idb_branch": "next-caret)" in wf
      and "NEXT-CARET PASS" in wf
      and "*next-caret*" in wf,
  "tap_place_gate": "verdict=tap-place" in wf,
  "registry_l1": any(
      ln.startswith("next-caret\t")
      and ln.rstrip().endswith("\tL1")
      and "MomentEditorTextView" in ln
      for ln in reg.split("\n")),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord279" ] && ok "NC279 next-caret 真 tap 链在位、合成 selector 零残留" \
  || bad "NC279 next-caret 真 tap 链缺项：$ord279"

# verify_ios 分段 87：组 [357] 笔记锁定批三
# 一致性（2026-12-27）：多选栏锁定/移除入口
# （一次验证 N 篇）+左滑锁定钮双端、菜单初
# 高项数派生、首次锁定说明弹一次（标题可
# 见/离开重锁/非加密）、iOS 会话解锁正文搜
# 索内存 haystack 并集（桥路不放宽）+搜索空
# 态副文、VO hint/Web aria 锁定态、门返回
# 「返回」、Face ID 图标认 biometryType、
# Diag 搜索词只记长度、灵动岛 stepLabel 阶
# 段名映射、通知 body 只报成败、桥拒读
# removes the lock+toast 明示 N 篇未被读取、
# 权限副文锁定笔记除外。负对照：任一入口摘
# 除/初高回写死/原词入 Diag/内部标签直显/
# detail 入通知/旧拒读文案回潮即红。
echo "[357] 锁定批三一致性（负对照：入口摘除/写死初高/原词入日志/旧文案回潮即红）"
ord357=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift")
multi = code("MomentHomeMultiSelect.swift")
grid = code("MomentHomeGrid.swift")
swipe = code("MomentHomeGridSwipe.swift")
panels = code("MomentEditorViewPanels.swift")
links = code("MomentLibraryLinks.swift")
live = code("MomentLiveOps.swift") + code("MomentLiveOpsLabels.swift")  # SZ216拆分合读
ios27 = code("MomentIOS27.swift")
bridge = code("MomentBridgeReadTools.swift")
app = code("MomentApp.swift")
web_list = open("../../web/src/list.rs").read()
web_main = open("../../web/src/main.rs").read()
web_lock = open("../../web/src/note_lock.rs").read()
host = open("../../web/plugin-host/host.js").read()
css = open("../../web/styles/base.css").read()
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
keys = ("lock.bar_lock", "lock.bar_remove",
        "lock.done_locked_n",
        "lock.done_removed_n",
        "lock.first_title", "lock.first_body",
        # hint_unlocked 随已解锁 label 整替退役。
        "lock.hint_open",
        "lock.aria_masked",
        "lock.aria_unlocked",
        "lock.bridge_refused_n")
checks = {
  "multi_entry_ios": "multiLockToggle" in multi
      and "multiLockPlan" in lock
      and "lock.bar_lock" in multi,
  "multi_entry_web": "multi_lock_plan" in web_main
      and "lock_auth" in web_main
      and "lock.bar_lock" in web_main,
  "swipe_ios": "swipeLockToggle" in lock
      and "onLock" in multi and "onLock" in grid
      and "onLock" in swipe,
  "swipe_web": "act-lock" in web_list
      and "on_lock" in web_list
      and ".act-lock" in css
      and "width: 180px" in css, # 线N改判：三钮圆钮带宽现行
  "menu_height_derived": "menuItemCount" in panels
      and "menuInitialH" in panels
      and "372" not in panels
      and "322" not in panels,
  # 改判（过渡批二）：首次说明改锁定前确认
  # （confirm/resolve 续行），旧事后弹回潮红。
  "first_notice": "confirmFirstLockIfNeeded" in lock
      and "resolveFirstConfirm" in lock
      and "noteFirstLockIfNeeded" not in lock
      and "firstConfirmPending" in app
      and "lock.first_body" in app
      and all("未加密" in packs[c]["lock.first_body"]
              or "not encrypted" in packs[c]["lock.first_body"]
              or "暗号化されません" in packs[c]["lock.first_body"]
              or "암호화되지" in packs[c]["lock.first_body"]
              for c in packs),
  "search_union_ios": "includeSessionUnlocked" in links
      and "unlockedHaystackMatches" in links
      and "includeSessionUnlocked: true" in links,
  "search_empty_sub": all(
      packs[c]["empty.search_sub"] != ""
      for c in packs)
      and "锁定笔记仅按标题搜索" in packs["zh-CN"]["empty.search_sub"],
  # 改判（过渡优化批三）：已解锁态由 hint
  # 迁入 label（认 Web aria_unlocked 同键），
  # hint 只留遮蔽预告；hint_unlocked 回潮
  # 即红（负对照）。
  "vo_hint": "lock.hint_open" in grid
      and "lock.aria_unlocked" in grid
      and "lock.hint_unlocked" not in grid
      and "accessibilityHint" in grid
      and "accessibilityLabel" in grid,
  "web_aria": "lock.aria_masked" in web_list
      and "lock.aria_unlocked" in web_list,
  "gate_back_biometry": "common.back_aria" in lock
      and "export.back_aria" not in lock
      and "biometryType" in lock
      and "authIcon" in lock
      and "Icons.faceid" not in lock.split(
          "NoteLockGateView")[1].split(
          "NoteLockPrivacyShieldView")[0],
  "diag_qlen": "qlen=" in links
      and "search '{q}'" not in web_list
      and "search:qlen=" in web_list
      and "'\\(query)'" not in links,
  "live_stage": "stageLabel" in live
      and live.count("Self.stageLabel(") >= 3
      and "stepLabel: step" not in live
      and "stepLabel: frame.step" not in live,
  "notify_body": "content.body = Lang.t(ok" in ios27
      and "body: text" not in ios27,
  "bridge_refused": "removes the lock" in bridge
      and "removes the lock" in host
      and "unlocks it in the app" not in bridge
      and "unlocks it in the app" not in host
      and "lock.bridge_refused_n" in bridge
      and "moment:lock-refused" in host
      and "lock.bridge_refused_n" in web_lock,
  "perm_sub": "锁定笔记除外" in packs["zh-CN"]["bridge.pair_cap_view_note"]
      and "锁定笔记除外" in packs["zh-CN"]["bridge.pair_cap_edit_note"],
  "five_lang_keys": all(
      all(packs[c].get(k) for k in keys)
      for c in packs),
  "size": len(open("MomentNoteLock.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord357" ] && ok "CC357 锁定批三一致性在位" \
  || bad "CC357 缺项：$ord357"

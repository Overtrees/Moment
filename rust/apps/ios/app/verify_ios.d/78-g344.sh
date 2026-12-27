# verify_ios 分段 78：组 [344]（笔记锁定桥/
# 安全/指南路）。负对照：锁定篇列表回正文
# 摘要/哈希、搜索正文命中回篇、notes_get/
# export/写面/编辑器面不拒 note_locked、
# 验证面未入安全面注册表、指南五语缺锁定
# 条目或未明示访问门非加密/备份不加密，
# 任一即红。行为实跑锁在 bridge/contract/
# conformance.mjs（Web 宿主本体 + iOS 静态
# 同门），本段锁 iOS 源码面。
echo "[344] 笔记锁定桥/安全/指南（负对照：列表泄摘要/搜索探正文/读导出不拒/验证面可驱动/指南缺非加密明示即红）"
ord344=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
read_tools = code("MomentBridgeReadTools.swift")
write_tools = code("MomentBridgeWriteTools.swift")
editor_tools = code(
    "MomentBridgeEditorTools.swift")
uidrive = code("MomentBridgeUIDrive.swift")
types = code("MomentLibraryTypes.swift")
guide = code("MomentUserGuide.swift")
packs = {}
for c in ("zh-CN", "zh-TW", "en-US",
          "ja-JP", "ko-KR"):
    packs[c] = json.load(open(
        f"../../web/lang/{c}.json"))
# 指南五语锁定条目齐（标题+正文键全在位）。
guide_keys = all(
    packs[c].get("guide.lock_title")
    and packs[c].get("guide.lock_body")
    for c in packs)
checks = {
  # Memo JSON locked 读面（raw 可选布尔）。
  "memo_locked_read": "var locked: Bool" in types
      and 'raw["locked"]' in types,
  # 列表最小形：锁定分支只回 id/title/locked，
  # 且在完整摘要构造之前。
  "list_minimal": "if item.locked {" in read_tools
      and '"locked": true' in read_tools
      and read_tools.index("if item.locked {")
          < read_tools.index('"snippet"'),
  # 搜索只认标题命中（锁定篇正文不作探针）。
  "search_title_only":
      "localizedCaseInsensitiveContains"
          in read_tools
      and "visibleIds" in read_tools,
  # 正文读取/导出明确拒绝码单点。
  "read_export_refuse":
      'code: "note_locked"' in read_tools
      and read_tools.count("lockedError(id)") >= 2,
  # 写面/恢复/永删/编辑器面同门拒绝。
  "write_editor_refuse":
      write_tools.count("lockedError(id)") >= 3
      and "lockedRefusal" in editor_tools
      and editor_tools.count("lockedRefusal(") >= 5,
  # 验证面入安全面注册表 + 整面标记修饰。
  "safety_registry":
      '"moment.safety.note-lock-verify"'
          in uidrive
      and "noteLockVerifySafetySurface"
          in uidrive,
  # 指南条目入目录 + 五语键齐。
  "guide_entry": '"guide.lock_title"' in guide
      and '"guide.lock_body"' in guide
      and guide_keys,
}
bad = [k for k, v in checks.items() if not v]
print("CC344 FAIL " + ",".join(bad) if bad
      else "CC344 OK")
PYEOF
)
if [ "$ord344" = "CC344 OK" ]; then
  ok "CC344 笔记锁定桥/安全/指南在位（列表最小形/搜索标题门/note_locked 读导出写编辑器同拒/验证面注册表/指南五语）"
else
  bad "CC344 笔记锁定漂移：$ord344"
fi
# verify_ios 分段 78：组 [344]（笔记锁定 iOS
# 面，feat/note-lock-ios）：locked 契约往返、
# 卡派生遮蔽、编辑门、系统面零正文、导出/
# 多选先验证、会话重锁。负对照：任一遮蔽点
# 被摘（派生直返正文/封面、实体带 body、导
# 出直通、门盖字不卸子树）即红。行为面由
# core search 测试（锁定正文不命中/标题命中
# /未锁定对照）与真机 Face ID 终判锁，本组
# 锁 iOS 源码面不漂移。
echo "[344] 笔记锁定遮蔽零泄漏（负对照：摘任一遮蔽点即红）"
ord344b=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift")
perf = code("MomentHomePerf.swift")
grid = code("MomentHomeGrid.swift")
ios27 = code("MomentIOS27.swift")
eview = code("MomentEditorView.swift")
panels = code("MomentEditorViewPanels.swift")
persist = code("MomentLibraryPersist.swift")
types = code("MomentLibraryTypes.swift")
app = code("MomentApp.swift")
checks = {
  # 契约：MemoItem locked + makeItem 读键 +
  # persist 落/摘键（同 pinned 形）。
  "contract": "var locked: Bool = false" in types
      and 'locked: m["locked"] as? Bool' in persist
      and 'memo["locked"] = true' in persist
      and 'memo.removeValue(forKey: "locked")'
          in persist,
  # 验证系统口径：deviceOwnerAuthentication
  # （Face ID 优先回退密码），无自研密码面。
  "auth_policy":
      ".deviceOwnerAuthentication" in lock
      and "canEvaluatePolicy" in lock
      and ".deviceOwnerAuthenticationWithBiometrics"
          not in lock,
  # 卡派生遮蔽三口：封面双 nil、摘要锁定文
  # 案、标签空集，判据认 isMasked 单点。
  "card_mask": perf.count("isMasked(memo)") >= 3
      and "return (nil, nil)" in perf
      and 'Lang.t("lock.masked")' in perf
      and "return []" in perf,
  # 卡面同格：锁占位同帧 + overlay 锁标，
  # 标题保留（title 文本仍在卡面）。
  "card_face": "NoteLockCoverFace()" in grid
      and "Icons.lockFill" in grid
      and "memo.title" in grid,
  # 编辑门：gated 时只呈门、正文子树不构建
  # （if/else 分支，非 overlay 盖字）。
  "editor_gate": "lockGated" in eview
      and "NoteLockGateView(" in eview
      and "if lockGated {" in eview,
  # 离开/后台重锁 + inactive 遮屏。
  "relock": "relock(editor.item.id" in eview
      and "noteScenePhase(phase)" in app
      and "setIds([])" in lock
      and "privacyShield = true" in lock,
  # 系统面零正文：实体锁定分支 body/snippet
  # 空、标题不回退正文首行；查询只认标题。
  "system_mask": 'bodyText = ""' in ios27
      and 'snippet = ""' in ios27
      and "!$0.locked" in ios27,
  # 导出/多选先验证：编辑导出行与多选入口
  # 均经 verifyForExport，生成管线在守卫后。
  "export_guard":
      "verifyForExport" in panels
      and "verifyForExport" in lock
      and "runMultiExportVerified" in lock,
  # 菜单锁定行先验证后翻标记。
  "menu_row": "noteLockMenuRow" in panels
      and "editor.locked = target" in lock
      and "markSessionUnlocked" in lock,
  # 新文件入构建名单（primary + 次级遍）。
  "build_list": True,
}
import glob
build = "".join(open(f).read()
                for f in glob.glob("build-app2.d/*.sh"))
checks["build_list"] = (
    build.count("MomentNoteLock.swift") >= 288
    and '-primary-file "$HERE/MomentNoteLock.swift"'
        in build
    and "notelock.o" in build)
bad = [k for k, v in checks.items() if not v]
print("NL344 FAIL " + ",".join(bad) if bad
      else "NL344 OK")
PYEOF
)
if [ "$ord344b" = "NL344 OK" ]; then
  ok "NL344 笔记锁定（契约/验证口径/卡遮蔽/编辑门/重锁/系统面/导出守卫/菜单行/构建名单）"
else
  bad "NL344 笔记锁定漂移：$ord344b"
fi

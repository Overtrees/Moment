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
ord344=$(python3 - <<'PYEOF'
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
if [ "$ord344" = "NL344 OK" ]; then
  ok "NL344 笔记锁定（契约/验证口径/卡遮蔽/编辑门/重锁/系统面/导出守卫/菜单行/构建名单）"
else
  bad "NL344 笔记锁定漂移：$ord344"
fi

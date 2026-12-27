# verify_ios 分段 85：组 [355] 笔记锁定批一
# iOS 阻断（2026-12-27）：Siri 摘要锁定拒绝
# （会话解锁不放行）、Spotlight 戳 lk1 升版
# +locked 位+标题哈希整集重供、整库备份含锁
# 定先验证+未加密文案带 N、根遮屏不透明专
# 用面（inactive 零动画/VO 树隐藏/回前台
# 160ms 淡出）、定删含锁定先验证+文案带 N、
# 软删恢复免验证、30 天自动清理跳过锁定计
# 数提示。负对照：任一守卫摘除/顺序倒置/
# 戳回 cr1/遮屏回编辑页半透明层即红。
echo "[355] 锁定批一阻断（负对照：守卫摘除/戳回退/遮屏回潮即红）"
ord355=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
ios27 = code("MomentIOS27.swift")
spot = code("MomentSpotlight.swift")
lock = code("MomentNoteLock.swift")
app = code("MomentApp.swift")
eview = code("MomentEditorView.swift")
backup = code("MomentSettingsBackup.swift")
binv = code("MomentRecycleBin.swift")
dele = code("MomentLibraryDeletion.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ("zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR")}
siri = ios27[ios27.find("struct SummarizeNoteIntent"):]
siri = siri[:siri.find("struct CreateNoteIntent")
            if "struct CreateNoteIntent" in siri
            else len(siri)]
restore = dele[dele.find(
    "func restorePendingDeletion"):]
restore = restore[:restore.find(
    "func undoDeletion")]
autopurge = dele[dele.find(
    "func runRecycleAutopurge"):]
autopurge = autopurge[:autopurge.find(
    "func recycleFootprint")]
checks = {
  # Siri：locked 拒绝在摘要管线前、无会话放行。
  "siri_refuse": "if memo.locked {" in siri
      and "That note is locked" in siri
      and siri.find("if memo.locked {")
          < siri.find("summarizeOutcome")
      and "isUnlocked" not in siri
      and "src=siri-summarize" in siri,
  # Spotlight：戳 lk1 升版+locked 位+标题哈希，
  # 旧 cr1 戳退役（整集重供清残留）。
  "spot_stamp": '"lk1|"' in spot
      and '"cr1|"' not in spot
      and 'memo.locked ? "1" : "0"' in spot
      and "Self.titleHash(memo.title)" in spot
      and "static func titleHash" in spot,
  # 整库备份：计数+未加密文案带 N、验证在生
  # 成前（src=backup-export）。
  "backup_guard":
      "lock.backup_locked_msg" in backup
      and "lockedBackupCount" in backup
      and backup.find("verifyForLockedAction")
          < backup.find("exportZipAsync")
      # 批三确认面重排后 src: 与值跨行，
      # 认值字面+验证序位，不锁排版。
      and '"backup-export"' in backup,
  # 根遮屏：不透明专用面挂根全屏+VO 树隐藏，
  # inactive 零动画、回前台淡出（过渡批一
  # 改判 120ms 单时钟常量，血统 360）；编辑
  # 页半透明斜纹层退役。
  "shield_root":
      "NoteLockPrivacyShieldView()" in app
      and "accessibilityHidden(" in app
      and "shieldMounted" in app
      and "hasLockedNotes" in app
      and "struct NoteLockPrivacyShieldView"
          in lock
      and "T.bg" in lock
      and "disablesAnimations = true" in lock
      and "shieldFadeDuration = 0.12" in lock
      and "NoteLockCoverFace()" not in eview,
  # 定删：文案带 N、验证在漏斗前；恢复免验
  # 证（恢复段零验证调用）。
  "purge_guard":
      "lock.purge_locked_msg" in binv
      and "selectedLockedCount" in binv
      and binv.find("verifyForLockedAction")
          < binv.find("commitPendingDeletion")
      and 'src: "recycle-purge"' in binv
      and "authenticate" not in restore
      and "verifyForLockedAction" not in restore,
  # 自动清理：到期锁定跳过+计数决策行，回收
  # 页计数提示同源。
  "autopurge_skip":
      "entry.item.locked" in autopurge
      and "lockedSkipped += 1" in autopurge
      and "locked_skip=" in autopurge
      and autopurge.find("lockedSkipped += 1")
          < autopurge.find("commitPendingDeletion")
      and "dueLockedCount" in binv
      and "lock.autopurge_locked_note" in binv,
  # 五语键齐 + 中文文案口径（带 N/未加密）。
  "five_lang": all(
      all(packs[c].get(k) for k in (
          "lock.backup_locked_msg",
          "lock.purge_locked_msg",
          "lock.autopurge_locked_note"))
      for c in packs)
      and packs["zh-CN"]["lock.backup_locked_msg"]
          == "含 {n} 篇锁定笔记，备份未加密。",
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord355" ] && ok "CC355 锁定批一阻断在位" \
  || bad "CC355 缺项：$ord355"

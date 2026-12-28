# verify_ios 分段 86：组 [356] 笔记锁定批二
# iOS 动线+动画（2026-12-27）：文案分义（门
# 验证解锁/离开切后台重锁、菜单移除锁定/移
# 除后正文直接显示、立即锁定免验证回门）、切
# 后台重锁复位自动验证回前台自动一次、成功
# toast+触感、失败分型（页眉开锁标 2026-12-27 用户裁定去除）
# （取消静默/失败红字/场景提示含 N/验证中禁
# 用转圈/无密码常驻+去设置）、多选导出预告
# 含 N+失败保留阶段+票据 60s 后台失效+30s
# 会话解锁免二次、动画门 180/正文 240 上移
# 8/立即锁定 160/减动效淡入淡出/easeOut。
# 负对照：旧泛化文案回潮/自动标记不复位/阶
# 段先关后验/票据不失效/动画值漂移即红。
echo "[356] 锁定批二动线动画（负对照：分义回潮/阶段先关/票据不失效即红）"
ord356=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
lock = code("MomentNoteLock.swift") + code("MomentNoteLockFace.swift")
duo = code("MomentDuoRail.swift")
eview = code("MomentEditorView.swift")
header = code("MomentEditorHeader.swift")
panels = code("MomentEditorViewPanels.swift")
multi = code("MomentHomeMultiSelect.swift")
opts = code("MomentHomeMultiExportOptions.swift")
packs = {c: json.load(open(
    "../../web/lang/" + c + ".json"))
    for c in ["zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR"]}
keys = ("lock.gate_unlock", "lock.gate_sub",
        "lock.menu_lock_now",
        "lock.menu_lock_now_sub",
        "lock.reason_lock", "lock.reason_unlock",
        "lock.reason_remove", "lock.reason_export",
        "lock.failed", "lock.verifying",
        "lock.done_unlocked",
        "lock.open_settings",
        "lock.export_notice")
choose_pkg = multi[multi.index(
    "func chooseMultiPackage"):]
choose_pkg = choose_pkg[:choose_pkg.index("\n    }")]
checks = {
  # 文案分义：门/菜单认新键，旧泛化键零消费。
  "copy_split": all(x in lock for x in (
      '"lock.gate_unlock"', '"lock.gate_sub"',
      '"lock.menu_remove"',
      '"lock.menu_remove_sub"',
      '"lock.menu_lock_now"'))
      and '"lock.action_unlock"' not in lock
      and '"lock.sub_unlock"' not in lock
      and packs["zh-CN"]["lock.gate_unlock"]
          == "验证解锁"
      and "切到后台" in
          packs["zh-CN"]["lock.gate_sub"]
      and packs["zh-CN"]["lock.menu_remove_sub"]
          == "移除后正文直接显示",
  # 场景提示：锁定/解锁/移除/导出含 N 分文。
  "reason_scenes": all(x in lock for x in (
      '"lock.reason_lock"',
      '"lock.reason_unlock"',
      '"lock.reason_remove"',
      'Lang.tf("lock.reason_export"'))
      and "{n}" in
          packs["zh-CN"]["lock.reason_export"],
  # 失败分型：取消码静默、失败红字、无密码
  # 常驻+去设置、验证中禁用转圈。
  "failure_types": all(x in lock for x in (
      "LAError.userCancel",
      "LAError.systemCancel",
      "case .cancelled, .busy",
      "T.iconDanger",  # 改判（2026-12-27 B族清账）：危险色认语义别名 iconDanger（iconSafeDanger 无定义致 sim 构建红根治）
      '"lock.open_settings"',
      "openSettingsURLString",
      "ProgressView()",
      ".disabled(lockSession.authInFlight"))
      and "lockGateFailed = true" in eview,
  # 切后台复位自动验证：后台置标记、回前台
  # 消费复位；立即锁定置标记抑制自动。
  # 改判（遮屏收窄 364）：待自动验证认
  # shieldWorthy 会话非空门，不再无条件置位。
  "auto_reverify": all(x in lock for x in (
      "pendingBackgroundAutoVerify = Self.shieldWorthy(",
      "func consumeBackgroundAutoVerify"))
      and "consumeBackgroundAutoVerify()" in eview
      and "ui.lockAutoTried = false" in eview
      and "ui.lockAutoTried = true" in lock,
  # 成功 toast+触感；页眉开锁标已删（用户
  # 2026-12-27 真机图裁定去除，卡面锁标不
  # 动），回潮即红（负对照）。
  # 改判（过渡批二）：解锁取消 toast（触感
  # +揭示表意）；批三 done_unlocked 只许
  # announcement 播报，toast 回潮仍红。
  "success_feedback":
      'announce(Lang.t("lock.done_unlocked"))' in lock
      and all(x in lock for x in (
      '"lock.done_locked"',
      '"lock.done_removed"',
      "UINotificationFeedbackGenerator"))
      and "NoteLockBadge" not in header
      and "size: 13" in lock,
  # 多选导出：预告含 N、失败保留阶段（选打
  # 包不先关阶段）、验证中禁用转圈。
  "multi_export": all(x in multi for x in (
      '"lock.export_notice"',
      "multiLockedCount",
      ".disabled(multiSelect.lockVerifying)"))
      and "sheetStage = .none" not in choose_pkg
      and "retained stage=" in lock
      and "ProgressView()" in opts,
  # 票据 60s/会话 30s 免二次、后台失效。
  "ticket": all(x in lock for x in (
      "addingTimeInterval(60)",
      "timeIntervalSince($0) <= 30",
      "ticket invalidate",
      "exportTicketExpiry = nil",
      "exportTicketIds.remove(id)")),
  # 动画改判（过渡批二）：揭示门/正文同
  # 220+offset6、立即锁定交叉 160、easeOut；
  # 批三减动效三元降 120 纯淡认值。
  "animation": all(x in eview for x in (
      "? 0.12 : 0.22", "? 0.12 : 0.16",
      ".offset(y: 6)", ".offset(y: -6)",
      "reduceMotion"))
      and ".offset(y: 8)" not in eview
      and "duration: 0.24" not in eview
      and eview.count(".easeOut") >= 3,
  # 进入不闪（2026-12-27 真机反馈）：门插入
  # identity 不叠 push 淡入、验证在飞 inactive
  # 不升遮屏、遮屏无第二图标、authIcon 缓存
  # 恒定、验证钮图标槽固定文案恒定。任一回
  # 潮即红（负对照）。
  # 改判（过渡批二）：入页 identity 不变、
  # 唯立即锁定交叉支认淡入。
  "entry_no_flash": "insertion: ui.lockGateCrossfade" in eview
      and ": .identity" in eview
      and "if !authInFlight { raiseShield() }"
          in lock
      and "cachedAuthIcon" in lock
      and ".frame(width: 20, height: 20)" in lock
      and lock.count("Icons.lockFill") >= 1
      and "NoteLockPrivacyShieldView" in lock,
  # 五语新键齐 + 菜单项数含立即锁定行。
  "five_lang": all(
      all(packs[c].get(k) for k in keys)
      for c in packs),
  "menu_count": "editor.locked ? 1 : 0" in panels,
  # 横屏适配（2026-12-28 真机图）：非 inline
  # 返回入右竖栏认 DuoChrome 令牌、内容玻璃
  # 卡限宽、验证钮浅蓝 switchOn；饱和 accent
  # 回潮/左上孤悬回潮即红。Web 同账。
  "landscape_gate": all(x in lock for x in (
      "duo.homeForm != .inline",
      ".glassCard()",
      "dialogButtonGlass(tint: T.switchOn)",
      "DuoChrome.landscapeBottomPad"))
      and all(x in duo for x in ("duo.railColumnWidth", "duo.railTopPad", "duo.railOffsetX"))
      and "dialogButtonGlass(tint: T.accent)"
          not in lock
      and ".lock-primary { background: var(--color-switch-on)"
          in open("../../web/styles/base.css").read(),
  # 遮蔽面表意（2026-12-28 真机图后台卡
  # 空白）：shield 切片须含锁图标+通用文
  # 案键且不带标题；纯底色回潮即红。
  "shield_face": all(x in lock[lock.index(
      "struct NoteLockPrivacyShieldView"):
      lock.index("struct NoteLockCoverFace")]
      for x in ("Icons.lockFill",
                '"lock.shield_note"', "T.bg"))
      and "Text(title" not in lock[lock.index(
      "struct NoteLockPrivacyShieldView"):
      lock.index("struct NoteLockCoverFace")],
  "size": len(open("MomentNoteLock.swift")
              .read().split("\n")) <= 1001,
}
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord356" ] && ok "CC356 锁定批二动线动画在位" \
  || bad "CC356 缺项：$ord356"

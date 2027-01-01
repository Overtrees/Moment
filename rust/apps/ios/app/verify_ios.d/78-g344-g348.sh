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
persist = code("MomentLibraryPersist.swift")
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
  # 改判：locked 读键在 Persist makeItem
  # （m["locked"]），类型面只承字段。
  "memo_locked_read": "var locked: Bool" in types
      and 'locked: m["locked"] as? Bool' in persist,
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
# verify_ios 分段 78：组 [347]（原 [344] 与
# 笔记锁定桥组 [344] 撞号、后到顺延 [347]，
# 2026-12-27 静态门抽取 duplicate 根治，断言
# 内容不变；笔记锁定 iOS
# 面，feat/note-lock-ios）：locked 契约往返、
# 卡派生遮蔽、编辑门、系统面零正文、导出/
# 多选先验证、会话重锁。负对照：任一遮蔽点
# 被摘（派生直返正文/封面、实体带 body、导
# 出直通、门盖字不卸子树）即红。行为面由
# core search 测试（锁定正文不命中/标题命中
# /未锁定对照）与真机 Face ID 终判锁，本组
# 锁 iOS 源码面不漂移。
echo "[347] 笔记锁定遮蔽零泄漏（负对照：摘任一遮蔽点即红）"
ord347=$(python3 - <<'PYEOF'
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
thost = code("MomentEditorTransitionHost.swift")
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
  # 卡面同格：锁占位同帧 + 标题前内联锁标
  # （方案 A 2026-12-27 取代 overlay 锁标，
  # 断言随变更改判注血统），标题保留。
  "card_face": "NoteLockCoverFace()" in grid
      and "NoteLockBadge(masked: masked)" in grid
      and "memo.title" in grid,
  # 编辑门：gated 时只呈门、正文子树不构建
  # （if/else 分支，非 overlay 盖字）。
  "editor_gate": "lockGated" in eview
      and "NoteLockGateView(" in eview
      and "if lockGated {" in eview,
  # 离开/后台重锁 + inactive 遮屏。
  # 改判（2026-12-27 B族清账）：离开重锁挂 TransitionHost.endSession
  # 真正离开点（批一，图片页压栈不重锁），判据认该单点+src 标记。
  # 改判（2026-12-27）：assumeIsolated 包裹
  # 后实参缩进漂移，判据去缩进字面、认
  # relock 单点+实参+src 序位。
  "relock": 0 <= thost.find(
          "NoteLockSession.shared.relock(")
      < thost.find("session.editor.item.id")
      < thost.find('src: "editor-leave"')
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
print("NL347 FAIL " + ",".join(bad) if bad
      else "NL347 OK")
PYEOF
)
if [ "$ord347" = "NL347 OK" ]; then
  ok "NL347 笔记锁定（契约/验证口径/卡遮蔽/编辑门/重锁/系统面/导出守卫/菜单行/构建名单）"
else
  bad "NL347 笔记锁定漂移：$ord347"
fi
# 原同号 [344] 三段并存已唯一化（2026-12-27
# 静态门抽取 duplicate 根治）：桥/安全/指南保
# [344]、iOS 遮蔽顺延 [347]、下扩展融合顺延
# [348]，断言内容不变。
# verify_ios 分段 78：组 [348]（原 [344] 撞号
# 顺延；扩展融合
# iOS，2026-12-27 用户裁定）。负对照：设置
# 高级页/旧路由回潮、五组乱序、双栏开关入
# 设置、应用权限与 AI 四层混面、2×2 格退
# 行、正式符号散用 SF、诊断双入口/双引擎/
# 筛选缺档、通知授权回扩展面、推送不标来
# 源、灵动岛授权偏好混面、五语缺键即红。
echo "[348] 扩展融合分面（负对照：高级页回潮/权限混面/诊断双入口/通知混面即红）"
ord348=$(python3 - <<'PYEOF'
import glob, json, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = code("MomentSettings.swift")
shared = code("MomentSettingsAdvanced.swift")
bridge = code("MomentBridgeSettings.swift")
extux = code("MomentBridgeExtUX.swift")
status = code("MomentBridgeAdvanced.swift")
diag = code("MomentDiagView.swift")
icons = code("MomentIcons.swift") + code("MomentPermIcons.swift")  # SZ216拆分合读
live = code("MomentLiveOps.swift") + code("MomentLiveOpsNotify.swift")  # 改判血统（2026-12-31 汇合拆分）：NotifySource/sourcedTitle 迁 LiveOpsNotify 分册，读面随迁
permv = code("MomentPermissionsView.swift")
guide = code("MomentUserGuide.swift")
duo = code("MomentDuoRail.swift")
edmodel = code("MomentEditorModelDragExport.swift")
edpanels = code("MomentEditorViewPanels.swift")
edcontent = code("MomentEditorViewContent.swift")
allswift = "\n".join(code(p) for p in
                     glob.glob("Moment*.swift"))
packs = {c: json.load(open(
    "../../web/lang/%s.json" % c))
    for c in ("zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR")}
# 2026-12-27 重构改判：分组/副标题键退
# 役，视觉/背景/版本/后台任务键入清单。
new_keys = ("settings.visual",
    "settings.background", "settings.version",
    "bridge.background_tasks",
    "perm.app_title", "diag.filter_app",
    "diag.filter_ext", "diag.today_summary",
    # 改判（2026-12-27 日志分类四条）：
    # today_breakdown 退役，分类与摘要明细
    # 键入五语清单。
    "diag.category", "diag.summary_detail",
    "diag.summary_detail_none",
    "guide.weather_title", "guide.weather_body",
    "guide.go_weather", "notify.source_ext",
    "notify.source_app")
checks = {
  # 四卡序（2026-12-27 重构改判，原五组
  # 序退役）+ 根页无天气/双栏开关。
  "five_groups": (
      [root.find(x) for x in (
          "visualSection", "extensionsSection",
          "dataSection", "otherSection")]
      == sorted(root.find(x) for x in (
          "visualSection", "extensionsSection",
          "dataSection", "otherSection"))
      and "generalSection" not in root
      and "permissionsSection" not in root
      and '"settings.weather"' not in root
      and "toggleTwoPane" not in root
      and "twoPaneRow" not in root),
  # 旧高级页路由零残留（扩展运行状态除外）
  "no_settings_advanced": all(
      x not in allswift for x in (
          "struct AdvancedView",
          '"settings.advanced"',
          '"openAdvanced"',
          "advancedTwoColumn",
          "subpage-advanced")),
  # 诊断单产品入口（2026-12-27 改判）：
  # 只在扩展后台任务卡记录与诊断行，设置
  # 根仅自检锚一处 nav.open(.diag)；DiagView
  # 构造恰二（自检路由 + 扩展 .ext）。
  "diag_entry_single": (
      root.count("nav.open(.diag)") == 1
      and allswift.count("DiagView(library:") == 2
      and "DiagView(library:" in shared
      and "initialCategory: .ext" in bridge
      and "bridge.records_diag_title" in bridge
      and "settings.diag" not in status
      and "DiagView(" not in status),
  # 权限分面：应用面在设置、AI 四层在扩展
  # 单卡分组（D 方案调整钮并底行、格无独立
  # glassCard），配对显调整钮。
  "perm_split":
      "glyph: .shield" in code("MomentTextSize.swift")
      and "permissionGrid" in bridge
      and "LazyVGrid" in bridge
      and all(f"permCell(.{g}" in bridge
              for g in ("eye", "pencil",
                        "wrench", "cursor"))
      and bridge[bridge.index(
              "private var permissionGrid"):
              bridge.index(
              "private var pluginSection")
              ].count("glassCard") == 1
      # D 方案改判（54fe893f）：调整钮并底行，
      # 在网格下方（原网格上方调整行退役）。
      and bridge.index("LazyVGrid")
          < bridge.index("permission_adjust")
      and bridge[bridge.index(
              "private var leftGroup"):
              bridge.index(
              "private var pageContainerW")
              ].index("if bridge.isPaired")
          < bridge[bridge.index(
              "private var leftGroup"):
              bridge.index(
              "private var pageContainerW")
              ].index("permissionGrid")
      and "permCell" not in permv
      and "BridgeScopeEditorView" in bridge,
  # 正式符号整组单源、SF 盾/扳手/光标退役
  "perm_glyphs":
      "enum PermGlyph" in icons
      and "case shield, eye, pencil, wrench, cursor" in icons
      and "lineWidth: 2 * k" in icons
      and all(x not in allswift for x in (
          "Icons.shield",
          "Icons.wrenchAndScrewdriver",
          "Icons.cursorarrowClick2"))
      and all(f"glyph: .{g}" in extux
              for g in ("eye", "pencil",
                        "wrench", "cursor")),
  # 后台任务定名（原运行状态/高级改判）
  # + 通知偏好在扩展、授权不在
  "status_and_notify":
      '"bridge.background_tasks"' in bridge
      and '"bridge.adv_status"' not in bridge
      and '"bridge.advanced_title"' not in bridge
      and '"bridge.group_advanced"' not in bridge
      and "setNotifyEnabled" in status
      and "adv_auth" not in status
      and "notificationAuthStatus" not in status
      and "notifications" in code("MomentPermissions.swift"),
  # 灵动岛：授权在应用权限页、偏好在运行状态
  "live_split":
      "liveActivities" in code(
          "MomentPermissions.swift")
      and "setLiveActivityEnabled" in status
      and "setLiveActivityEnabled" not in permv,
  # 诊断分类（2026-12-27 四条改判，原胶囊
  # 分视图退役）：摘要卡 + 主页五档分类 +
  # 预览无胶囊 + src 来源面
  "diag_split_view":
      "diag.today_summary" in diag
      and "diagCategorySummaries" in diag
      and "categoryPicker" in diag
      and "filterChips" not in diag
      and "case all, app, ext, levels"
          in shared
      and "func diagSrc" in shared
      and "func diagIsExt" in shared
      and "src=" in diag,
  # 推送来源标单源、两消费面同认扩展类
  "notify_source":
      "enum NotifySource" in live
      and "sourcedTitle" in live
      and code("MomentContinuedProcessing.swift")
          .count("sourcedTitle(.ext") == 1
      and code("MomentIOS27.swift")
          .count("sourcedTitle(.ext") == 1,
  # 天气指南指路 + 动作直达
  "guide_weather":
      '"weather"' in guide
      and "guide.weather_body" in guide
      and "onOpenBridge" in guide
      and "onOpenWeather" not in guide
      and "onOpenWeather" not in shared,
  # 双栏三形态：手机横屏显/竖屏隐、Duo/iPad
  # 显；手机默认关、Duo/iPad 默认开；存量
  # mode 优先不回改；设置面无第二开关。
  "two_pane_forms": (
      "enum TwoPaneForm" in duo
      and "form == .duoPad" in duo
      and "width >= 844" in duo
      and "duoFolded" in duo
      and "duoUnfolded" in duo
      and "form == .duoFolded" in duo
      and "width >= 600" in duo
      and "twoPaneVisibleNow" in edpanels
      and "twoPaneRow" in edpanels
      and "twoPaneRow" not in root
      and 'mode == "independent"' in edmodel
      and "if rawLayout != nil { return true }"
          in edmodel
      and "twoPaneDefaultOn(form)" in edmodel
      and "editorIndependentScroll." in edmodel
      and "twoPaneVisibleNow(size)" in edcontent
      and "editor.twoPaneIndependent"
          in edcontent),
  # 五语新键齐 + 退役副标题键清零
  "five_lang": all(
      all(k in p for k in new_keys)
      and "diag.entry_sub" not in p
      and "perm.app_sub" not in p
      for p in packs.values()),
}
print(",".join(k for k, v in checks.items()
               if not v))
PYEOF
)
[ -z "$ord348" ] && ok "CC348 扩展融合分面在位" \
  || bad "CC348 缺项：$ord348"

# 组 [352] 诊断分视图差项（2026-12-27；
# 同日日志分类四条改判；分期二分类表骨
# 架化）：入口面 initialCategory 种子主页
# 分类单源（设置其他组 .app / 扩展记录段
# .ext / 默认 .all），预览认直传值无自持
# 筛选；分类声明表双端同表同序（id/
# titleKey/判据类型/level 集逐行对账，
# 渲染/筛选/摘要全认表、枚举 switch 退
# 役），扩展面判据表邻单源双端同值（行
# 首族优先、末位 src=、ops 精确值），同
# 一引擎只滤呈现导出恒全量。
# 负对照：分类表/判据表双端漂移、表行增
# 删改序、渲染自持键表、ops-rescue 误入
# 扩展、正文内嵌 src= 抢判、入口面未种子
# 单源/预览未直传两构造点、导出被筛选、
# 五语面名同文即红。
echo "[352] 诊断分视图差项（负对照：分类表漂移/判据漂移/入口面未种子单源/导出被筛选即红）"
ord352=$(python3 - <<'PYEOF'
import json, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
diag = code("MomentDiagView.swift")
shared = code("MomentSettingsAdvanced.swift")
web = open("../../web/src/diag.rs").read()
webmain = open("../../web/src/main.rs").read()
packs = {c: json.load(open(
    "../../web/lang/%s.json" % c))
    for c in ("zh-CN", "zh-TW", "en-US",
              "ja-JP", "ko-KR")}
def table(src, name):
    m = re.search(name + r".*?=\s*\[(.*?)\]",
                  src, re.S)
    return set(re.findall(r'"([^"]+)"',
                          m.group(1))) if m else set()
tags = table(shared, "diagExtTags")
prefs = table(shared, "diagExtSrcPrefixes")
exact = table(shared, "diagExtSrcExact")
def is_ext(text):
    if any(text == t or text.startswith(t + " ")
           for t in tags):
        return True
    m = None
    for mm in re.finditer(r" src=([A-Za-z0-9_-]+)",
                          text):
        m = mm
    if not m:
        return False
    src = m.group(1)
    return (any(src.startswith(p) for p in prefs)
            or src in exact)
cases = {
  "EDIT md apply src=editor": False,
  "PLUGIN apply ok src=plugin": True,
  "QUEUE retry src=queue": True,
  "BACKUP export ok": False,
  "BRIDGE connect src=diag-view": True,
  "OPS suite done src=ops": True,
  "INTENT fetch src=intent": True,
  "RELAY poll src=relay": True,
  "RESCUE cache-clear src=ops-rescue": False,
  "EDIT note src=bridge quoted src=editor": False,
  "BRIDGEOPS tick": True,
  "LIVE end src=liveops": True,
}
# 分类声明表逐行解析（双端同格式字段序：
# id/titleKey/判据类型/level 集），期望认
# 现行五分类逐字不变。
def ios_rows(src):
    out = []
    for m in re.finditer(
            r'\.init\(id: "([^"]+)",\s*'
            r'titleKey: "([^"]+)",\s*'
            r'kind: \.(\w+),\s*'
            r'levels: \[([^\]]*)\]\)', src):
        out.append((m.group(1), m.group(2),
                    m.group(3),
                    tuple(re.findall(
                        r'"([^"]+)"', m.group(4)))))
    return out
def web_rows(src):
    out = []
    for m in re.finditer(
            r'CategoryRow \{\s*id: "([^"]+)",\s*'
            r'title_key: "([^"]+)",\s*'
            r'kind: CategoryKind::(\w+),\s*'
            r'levels: &\[([^\]]*)\]', src):
        out.append((m.group(1), m.group(2),
                    m.group(3).lower(),
                    tuple(x.lower() for x in
                          re.findall(
                              r'Level::(\w+)',
                              m.group(4)))))
    return out
want_rows = [
  ("all", "diag.level_all", "all", ()),
  ("app", "diag.filter_app", "app", ()),
  ("ext", "diag.filter_ext", "ext", ()),
  ("warn", "diag.level_warn", "levels",
   ("warn", "error")),
  ("error", "diag.level_error", "levels",
   ("error",)),
]
checks = {
  "category_table_parity": (
      ios_rows(shared) == want_rows
      and web_rows(web) == want_rows),
  "render_reads_table": (
      "diagCategoryTable.map" in shared
      and "Lang.t(row.titleKey)" in shared
      and "switch category.kind" in shared
      and "category.row.levels.contains"
          in shared
      and "enum DiagLogCategory" not in shared
      and "pub enum CategoryFilter" not in web
      and "f.title_key()" in webmain
      and "CategoryFilter::all()" in webmain
      and all(k not in webmain for k in (
          "diag.level_all", "diag.filter_app",
          "diag.filter_ext", "diag.level_warn",
          "diag.level_error"))),
  "tables_parity": bool(tags) and bool(prefs)
      and bool(exact)
      and tags == table(web, "EXT_TAGS")
      and prefs == table(web, "EXT_SRC_PREFIXES")
      and exact == table(web, "EXT_SRC_EXACT"),
  "classify_cases": all(
      is_ext(t) == want for t, want in cases.items()),
  "entry_facet": (
      "var initialCategory: DiagLogCategory"
          in diag
      # 直传两构造点 + 摘要计数读数一面
      # （逐名登记集派生，[272] 硬编清账）
      and diag.count(
          "category: ui.category") == len(
          ("todayPage", "archivePage",
           "summaryCount"))
      and "DiagUI(category: initialCategory)"
          in diag
      and "initialCategory.rawValue" in diag
      and '"DIAG category -> "' in diag
      and "filterChips" not in diag),
  "single_engine_export_all": (
      "DiagLog(" not in diag
      # 预览行集 + 摘要计数读数两消费面
      and diag.count(
          "diagCategoryFiltered(") == 2
      and "diag.today.map" in diag
      and "liveEntries.map" in diag),
  "five_lang_faces": all(
      all(k in p for k in (
          "diag.filter_app", "diag.filter_ext",
          "diag.category"))
      and "diag.entry_sub" not in p
      and p["diag.filter_app"]
          != p["diag.filter_ext"]
      for p in packs.values()),
  "diagview_size": len(open(
      "MomentDiagView.swift").read()
      .split("\n")) <= 1001,
}
print(",".join(k for k, v in checks.items()
               if not v))
PYEOF
)
[ -z "$ord352" ] && ok "CC352 诊断分视图差项在位" \
  || bad "CC352 缺项：$ord352"

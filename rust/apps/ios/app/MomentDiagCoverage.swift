// ── 诊断覆盖清单（feat_diag_coverage_census）──
// 用户 2026-11-21 硬规矩「每个功能模块、每个页
// 面都要接入诊断日志」+ 2026-11-26 原生与 Web
// 全面对齐令的构造收口：覆盖不再靠记性分批补，
// 本表是全 App 模块 × 诊断面的声明真值源——
// verify [178] DC178 以本表与源码双向普查：
//  · 每个 *.swift 文件恰被一个模块认领；
//  · 每个注册面（UITestSurfaceEntry 的 id）恰
//    被一个模块认领、每个量测探针（UITest-
//    Probes.ids）恰被一个模块认领；
//  · 每条 anchors 必须在该模块文件的 Diag 调用
//    字面量内实存（记行点不是声明出来的）；
//  · 每条 readout（面#键）必须是该面 state 字典
//    的实存键（判读位不是声明出来的）；
//  · 非豁免模块必须有 .warn/.error 记行点，否
//    则 failNote 必须写明失败证据的实际留痕处；
//  · 豁免模块（纯核/纯数据/薄层）必须写 exempt
//    理由与 cover（行为由哪个面观察）。
// 新模块/新页面/新文件不入本表 = verify 红、
// 过不了构建门。判读法全文见 docs/reports/
// diag_coverage_census.md。
// 本文件只承载声明数据：不被任何运行时代码消
// 费（运行时消费面是 DiagLog 与注册表本体），
// 存在意义是让「全覆盖」成为可静态普查的契约。

import Foundation

/// 覆盖条目：一个功能模块的诊断面声明。
/// readout 元素形态固定为「面 id#state 键」。
/// decision / decisionNote / mcp 为决策层覆盖
/// 三字段（audit_diag_decision_coverage，用户
/// 2026-12-01 红线第 8 条）：decision = 本模块
/// 「跳过/弃置/不收敛」决策记行的锚（须实存于
/// 本模块文件的 Diag 字面量，与 anchors 同判
/// 法）；decision 为空时 decisionNote 必填（写
/// 明决策证据的实际判读归属）；mcp = 桥侧检测
/// 路径声明，分号分隔的 token：diag:<Diag 键
/// 前缀> / scenario:<场景 id> / tool:<桥工具
/// 名> / surface:<注册面 id>，verify [211]
/// DD211 逐 token 对真实注册表验在位。
struct DiagCoverageEntry {
    let module: String
    let files: [String]
    let surfaces: [String]
    let probes: [String]
    let anchors: [String]
    let readout: [String]
    let failNote: String
    let exempt: String
    let cover: String
    let decision: [String]
    let decisionNote: String
    let mcp: String

    init(module: String, files: [String],
         surfaces: [String], probes: [String],
         anchors: [String], readout: [String],
         failNote: String, exempt: String,
         cover: String,
         decision: [String] = [],
         decisionNote: String = "",
         mcp: String = "") {
        self.module = module
        self.files = files
        self.surfaces = surfaces
        self.probes = probes
        self.anchors = anchors
        self.readout = readout
        self.failNote = failNote
        self.exempt = exempt
        self.cover = cover
        self.decision = decision
        self.decisionNote = decisionNote
        self.mcp = mcp
    }
}

enum DiagCoverage {
    static let entries: [DiagCoverageEntry] = [
        DiagCoverageEntry(
            module: "app",
            files: ["MomentApp.swift"],
            surfaces: [], probes: [],
            anchors: ["EDIT flush", "SPLASH artwork"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["SPLASH artwork"],
            mcp: "diag:SPLASH; tool:app_state"),
        DiagCoverageEntry(
            module: "home",
            files: ["MomentHome.swift",
                    "MomentHomeRows.swift",
                    "MomentHomeHeader.swift",
                    "MomentHomePerf.swift"],
            surfaces: ["home.view", "home.row"],
            probes: ["home_geometry"],
            anchors: ["APP home rows derived",
                      "APP search capsule",
                      "HOME groups assemble",
                      "CREATE listpass",
                      "APP home rowsync",
                      "APP home rowcover",
                      "HOME derive frozen",
                      "OPS skip step="],
            readout: ["home.view#dest",
                      "home.view#query",
                      "home.view#visibleCount",
                      "home.view#weather",
                      "home.view#weatherStale",
                      "home.view#weatherFail",
                      "home.row#form",
                      "home.row#coverFileId",
                      "home.row#pinned"],
            failNote: "本模块记行全为 info：搜索/保存等失败证据在 library 模块的失败行（搜索失败/保存失败族），首页本体无独立失败通道",
            exempt: "", cover: "",
            decision: ["HOME derive frozen",
                       "OPS skip step=",
                       "APP home rowsync",
                       "APP home rowcover"],
            mcp: "diag:HOME derive; diag:APP home rows;"
                + " diag:APP home rowcover;"
                + " scenario:home_scroll_perf;"
                + " scenario:media_content_convergence;"
                + " surface:home.view"),
        DiagCoverageEntry(
            module: "editor",
            files: ["MomentEditorView.swift",
                    "MomentEditorBlockRow.swift",
                    "MomentEditorHeader.swift",
                    "MomentEditorMenus.swift",
                    "MomentEditorModel.swift",
                    "MomentEditorModelMd.swift",
                    "MomentEditorModelHistory.swift",
                    "MomentEditorModelBlocks.swift",
                    "MomentEditorModelNav.swift",
                    "MomentEditorModelSlash.swift",
                    "MomentEditorModelCards.swift",
                    "MomentEditorModelDragExport.swift",
                    "MomentEditorText.swift",
                    "MomentBlockViews.swift",
                    "MomentDrag.swift",
                    "MomentImageFace.swift",
                    "MomentAvatarPress.swift",
                    "TitleTextField.swift",
                    "TitleTapCaret.swift",
                    "MomentUndo.swift",
                    "MomentDelimClose.swift"],
            surfaces: ["editor.view",
                       "editor.blockRow",
                       "editor.menuPanel",
                       "editor.slashPanel",
                       "editor.cardMenu",
                       "editor.doneCapsule",
                       "editor.avatar",
                       "editor.titleCapsule",
                       "editor.scroll",
                       "image.imgtext"],
            probes: ["menu_panel", "slash_panel",
                     "card_alignment", "lift_gaps",
                     "radius_derivation",
                     "title_geometry"],
            anchors: ["EDIT open census",
                      "EDIT md enter",
                      "EDIT md branch",
                      "MD parse",
                      "EDIT slash",
                      "EDIT undo",
                      "EDIT focus claim",
                      "EDIT focus revoke",
                      "EDIT delim autoclose",
                      "DRAG press",
                      "SCROLL open",
                      "EDIT title session"],
            readout: ["editor.view#focusBlockId",
                      "editor.view#memoId",
                      "editor.blockRow#type",
                      "editor.blockRow#branch",
                      "editor.blockRow#math",
                      "editor.blockRow#display",
                      "editor.blockRow#video",
                      "editor.titleCapsule#focused",
                      "editor.doneCapsule#kbVisible",
                      "editor.avatar#editing",
                      "image.imgtext#hasImage",
                      "image.imgtext#failed"],
            failNote: "", exempt: "", cover: "",
            decision: ["EDIT focus revoke"],
            mcp: "diag:EDIT; tool:editor_get_state;"
                + " surface:editor.view"),
        DiagCoverageEntry(
            module: "background",
            files: ["MomentEditorTransition.swift"],
            surfaces: ["editor.background"],
            probes: [],
            anchors: ["BGHOST", "BGBAND", "BGSEAM",
                      "TRANSITION id=",
                      "BRIDGE seat register",
                      "BGPREP"],
            readout: ["editor.background#appliedFid",
                      "editor.background#targetFid",
                      "editor.background#hasVisual"],
            failNote: "", exempt: "", cover: "",
            decision: ["BRIDGE nav open rejected",
                       "BRIDGE nav close rejected",
                       "BGPREP timeout"],
            decisionNote: "背景就绪门（fix_bg_first_entry_flash）：图背景篇呈现前备妥派生的等待/回落决策逐次记 BGPREP（cache 零等待/async 实等/failed 照常呈现/timeout 确定性回落），冷首入窗口的分段时长由 media 模块 BGTIME 账判读；桥检测 = scenario:bg_first_entry_flash + diag:BGPREP",
            mcp: "diag:BGAPPLY; diag:BGPREP;"
                + " scenario:bg_apply_instant;"
                + " scenario:bg_first_entry_flash;"
                + " surface:editor.background"),
        DiagCoverageEntry(
            module: "md",
            files: ["MomentMdViews.swift",
                    "MomentMarks.swift",
                    "MomentMathStore.swift",
                    "MomentMathEngine.swift",
                    "MomentMathSvgRaster.swift",
                    "MomentMathViews.swift"],
            surfaces: [], probes: [],
            anchors: ["MATH inline queued",
                      "MATH inline ready",
                      "MATH inline failed",
                      "MATH jsc init",
                      "MD textgroup attach"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["MATH inline failed"],
            mcp: "diag:MATH; surface:editor.blockRow"),
        DiagCoverageEntry(
            module: "media",
            files: ["MomentMediaDecode.swift",
                    "MomentImageLoad.swift",
                    "MomentSvgRaster.swift",
                    "MomentImageViews.swift"],
            surfaces: ["image.item", "image.block"],
            probes: [],
            anchors: ["IMG load ok",
                      "IMG disk hit",
                      "IMG cache evict",
                      "IMG cover evict",
                      "IMG prefetch",
                      "IMG present",
                      "IMG homepin set",
                      "UITEST face image.item register",
                      "UITEST face image.item unregister",
                      "IMG avatar evict",
                      "IMG bg evict",
                      "IMG bgext evict",
                      "IMG thumb reconcile",
                      "IMG invalidate",
                      "BGAPPLY stale drop",
                      "BGAPPLY", "BGFILL", "BGTIME",
                      "SVG"],
            readout: ["image.item#hasImage",
                      "image.item#failed",
                      "image.item#viaCache",
                      "image.block#hasImage",
                      "image.block#failed"],
            failNote: "", exempt: "", cover: "",
            decision: ["IMG invalidate",
                       "BGAPPLY stale drop",
                       "UITEST face image.item register"],
            decisionNote: "封面链决策点已由 fix/cover-register-forensics 线交付并补登（0.9.101 定案）：源变更（library MEMO persist coverchg / 编辑路 EDIT card replace image）→ 呈报（home APP home rowsync）→ 行派生（home APP home rowcover）→ 登记/注销（本模块 face register/unregister），非事件由相邻两点记行有无直接读出；桥检测 = scenario:media_content_convergence + diag 逐点检索",
            mcp: "diag:IMG; diag:BGAPPLY;"
                + " scenario:media_content_convergence"),
        DiagCoverageEntry(
            module: "imagepage",
            files: ["MomentImagePage.swift"],
            surfaces: ["image.view"],
            probes: [],
            anchors: ["IMGPAGE open", "IMGPAGE close"],
            readout: ["image.view#hasImage",
                      "image.view#failed",
                      "image.view#natW",
                      "image.view#fitW"],
            failNote: "", exempt: "", cover: "",
            decision: [],
            decisionNote: "本页无自有跳过/守卫分支：呈现失败经 image.view#failed 判读键 + media 模块 IMG 失败行判读",
            mcp: "diag:IMGPAGE; surface:image.view"),
        DiagCoverageEntry(
            module: "library",
            files: ["MomentLibrary.swift",
                    "MomentPersistedLedger.swift",
                    "MomentPendingDeletion.swift",
                    "MomentBlockKind.swift",
                    "MomentLaunch.swift"],
            surfaces: [], probes: [],
            anchors: ["LAUNCH load begin",
                      "LAUNCH open ok",
                      "LAUNCH staged first",
                      "LAUNCH staged rest",
                      "LAUNCH staged rest skipped",
                      "SMOKE 冷启完成",
                      "软删提交",
                      "备忘已删除（定删）",
                      "ATTACH reclaim",
                      "ATTACH sweep",
                      "ATTACH sweep skipped",
                      "ATTACH sweep notrun",
                      "SEED gate",
                      "OPS skip step=",
                      "UITEST fixture sweep",
                      "MEMO persist coverchg",
                      "MEMO persist rollback",
                      "导出备份",
                      "导入备份",
                      "保存失败"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["LAUNCH staged rest skipped",
                       "ATTACH sweep skipped",
                       "ATTACH sweep notrun",
                       "SEED gate",
                       "定删跳过",
                       "READONLY write-blocked",
                       "MEMO persist coverchg",
                       "MEMO persist rollback",
                       "OPS skip step="],
            mcp: "diag:LAUNCH; diag:SEED; diag:ATTACH;"
                + " diag:MEMO;"
                + " tool:app_state; tool:notes_list;"
                + " scenario:attachment_gc_roundtrip;"
                + " scenario:persist_snapshot_isolation"),
        DiagCoverageEntry(
            module: "settings",
            files: ["MomentSettings.swift",
                    "MomentTextSize.swift",
                    "MomentLang.swift",
                    "MomentFontFactory.swift"],
            surfaces: ["settings.view",
                       "settings.backup",
                       "settings.gestures",
                       "settings.textsize",
                       "settings.weather"],
            probes: [],
            anchors: ["SET settings enter",
                      "SET route",
                      "BACKUP backup enter",
                      "SET textsize",
                      "LANG applied",
                      "FONT override",
                      "IMPORT pick"],
            readout: ["settings.view#route",
                      "settings.view#lang",
                      "settings.backup#memoCount",
                      "settings.backup#lastExportTs",
                      "settings.gestures#rows",
                      "settings.textsize#expanded",
                      "settings.textsize#fontLegibility",
                      "settings.textsize#fontCategory",
                      "settings.textsize#fontOverride",
                      "settings.textsize#title",
                      "settings.textsize#value",
                      "settings.textsize#systemNote",
                      "settings.textsize#appNote",
                      "settings.textsize#follow",
                      "settings.textsize#more",
                      "settings.textsize#min",
                      "settings.textsize#max",
                      "settings.weather#hasCustom"],
            failNote: "", exempt: "", cover: "",
            decision: ["LANG applied",
                       "FONT override"],
            mcp: "diag:LANG; diag:FONT;"
                + " tool:settings_get;"
                + " surface:settings.view"),
        DiagCoverageEntry(
            module: "permissions",
            files: ["MomentPermissions.swift"],
            surfaces: ["settings.permissions"],
            probes: [],
            anchors: ["SET permissions enter",
                      "SET perm request",
                      "SET perm lan probe"],
            readout: ["settings.permissions#notifications",
                      "settings.permissions#location",
                      "settings.permissions#local_network",
                      "settings.permissions#live_activities"],
            failNote: "状态即失败证据：denied/restricted 以状态值入 SET perm 请求结果行与本面逐项键，授权面无独立失败通道",
            exempt: "", cover: "",
            decision: ["SET perm request"],
            mcp: "diag:SET perm;"
                + " surface:settings.permissions"),
        DiagCoverageEntry(
            module: "diag",
            files: ["MomentDiag.swift",
                    "MomentDiagView.swift",
                    "MomentDiagCoverage.swift"],
            surfaces: ["settings.diag",
                       "settings.diaglog"],
            probes: [],
            anchors: ["DIAG autodel", "DIAGPERF",
                      "ERRBADGE", "DIAG export"],
            readout: ["settings.diag#todayCount",
                      "settings.diag#archiveCount",
                      "settings.diaglog#total",
                      "settings.diaglog#lines"],
            failNote: "", exempt: "", cover: "",
            decision: ["DIAG autodel"],
            decisionNote: "Diag 冻结写盘的 ops 跳步行在 MomentDiag.swift 内以无前缀 logOnce 调用书写、普查字面量不可见，其登记归 home/library 两模块的同名行",
            mcp: "diag:DIAG; tool:diag_search;"
                + " surface:settings.diag"),
        DiagCoverageEntry(
            module: "recycle",
            files: ["MomentRecycleBin.swift"],
            surfaces: ["settings.recycle"],
            probes: [],
            anchors: ["RECYCLE enter",
                      "RECYCLE select_begin",
                      "RECYCLE restore_batch",
                      "RECYCLE purge_batch"],
            readout: ["settings.recycle#count",
                      "settings.recycle#selecting",
                      "settings.recycle#selected"],
            failNote: "定删/恢复的失败证据在 library 漏斗行（定删跳过/删除失败族），本页动作行只记发起与批量数",
            exempt: "", cover: "",
            decision: [],
            decisionNote: "本页无自有守卫分支：批量定删/恢复的跳过与失败经 library 模块决策行判读（定删跳过/删除失败/ATTACH reclaim skipped）",
            mcp: "diag:RECYCLE;"
                + " scenario:recycle_bin_roundtrip;"
                + " surface:settings.recycle"),
        DiagCoverageEntry(
            module: "bridge",
            files: ["MomentBridge.swift",
                    "MomentBridgeProtocol.swift",
                    "MomentBridgeTransport.swift",
                    "MomentBridgeTools.swift",
                    "MomentBridgeOps.swift",
                    "MomentBridgeRestore.swift",
                    "MomentBridgeScenarios.swift",
                    "MomentBridgeScenariosRead.swift",
                    "MomentBridgeScenariosOps.swift",
                    "MomentBridgeScenariosWrite.swift",
                    "MomentBridgeScenariosSnapshot.swift",
                    "MomentBridgeScenariosPerf.swift",
                    "MomentBridgeScenariosTools.swift",
                    "MomentBridgeUITest.swift",
                    "MomentBridgeUITestEditor.swift",
                    "MomentBridgeUITestMath.swift",
                    "MomentBridgeUITestBlocks.swift",
                    "MomentBridgeUITestImage.swift",
                    "MomentBridgeUITestHome.swift",
                    "MomentBridgeUITestCover.swift",
                    "MomentBridgeUITestSettings.swift",
                    "MomentBridgeUITestChrome.swift",
                    "MomentBridgeUITestMedia.swift",
                    "MomentBridgeSettings.swift",
                    "MomentBridgeQR.swift"],
            surfaces: ["settings.bridge"],
            probes: [],
            anchors: ["BRIDGE state",
                      "BRIDGE session down",
                      "BRIDGE error code=",
                      "BRIDGE tool",
                      "BRIDGE restore",
                      "BRIDGE snapshot orphan",
                      "SCENARIO run begin",
                      "UITEST run begin",
                      "SET bridge enter",
                      "BGFLASH",
                      "BRIDGEOPS"],
            readout: ["settings.bridge#linkState",
                      "settings.bridge#paired",
                      "settings.bridge#scopes",
                      "settings.bridge#callsCount"],
            failNote: "", exempt: "", cover: "",
            decision: ["BRIDGE tools_rejected",
                       "BRIDGE session down"],
            mcp: "diag:BRIDGE; tool:bridge_status;"
                + " tool:diag_search"),
        DiagCoverageEntry(
            module: "liveops",
            files: ["MomentLiveOps.swift",
                    "MomentLiveActivity.swift",
                    "MomentLiveOpsAttributes.swift",
                    "MomentLiveOpsWidget.swift"],
            surfaces: [], probes: [],
            anchors: ["OPS live start",
                      "OPS live end",
                      "OPS live skip",
                      "BRIDGE live end reason=system",
                      "OPS bg refresh run"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["OPS live skip",
                       "BRIDGE live unavailable"],
            mcp: "diag:OPS live; tool:bridge_status"),
        DiagCoverageEntry(
            module: "weather",
            files: ["MomentWeather.swift"],
            surfaces: [], probes: [],
            anchors: ["WEATHER fetched",
                      "WEATHER provider=fail",
                      "WEATHER locate failed",
                      "WEATHER present",
                      "WEATHER discard",
                      "WEATHER cache discard",
                      "WEATHER citysrc geoapi miss",
                      "WEATHER no api key"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["WEATHER discard",
                       "WEATHER cache discard",
                       "WEATHER citysrc geoapi miss",
                       "WEATHER no api key"],
            mcp: "diag:WEATHER;"
                + " scenario:weather_lang_roundtrip;"
                + " surface:settings.weather"),
        DiagCoverageEntry(
            module: "opsrescue",
            files: ["MomentOps.swift",
                    "MomentRescue.swift"],
            surfaces: [], probes: [],
            anchors: ["OPS directives fetched",
                      "OPS directives fetch failed",
                      "RESCUE action",
                      "RESCUE exit"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["OPS directives fetch failed"],
            decisionNote: "disableSteps 的跳步决策行在各消费模块（OPS skip step= 已分别登记于 diag/home/library 三模块），forceSafeMode 的进入经 library 模块 RESCUE enter 行判读",
            mcp: "diag:OPS; tool:ops_get_effective;"
                + " tool:rescue_status;"
                + " scenario:ops_convergence"),
        DiagCoverageEntry(
            module: "splash",
            files: ["MomentSplashHost.swift"],
            surfaces: [], probes: [],
            anchors: ["SPLASH phase"],
            readout: [],
            failNote: "开屏本体只记阶段行；启动失败证据在 library 模块的 LAUNCH/SMOKE 行与救援面",
            exempt: "", cover: "",
            decision: ["SPLASH phase"],
            decisionNote: "退出门双条件（数据就绪/时间线完成）各有独立 phase 行：门不开时缺哪条 phase 行即断点，无需另设跳过行",
            mcp: "diag:SPLASH; tool:app_state"),
        DiagCoverageEntry(
            module: "statusbar",
            files: ["MomentStatusBarEngine.swift",
                    "MomentStatusBarRoot.swift",
                    "MomentStatusBarPixel.swift"],
            surfaces: [],
            probes: ["statusbar_appearance",
                     "statusbar_band"],
            anchors: ["STATUSBAR",
                      "STATUSBAR settle stop"],
            readout: [],
            failNote: "采样失败以 STATUSBAR fallback/defer 行（info 级）留痕，无独立失败通道",
            exempt: "", cover: "",
            decision: ["STATUSBAR settle stop",
                       "STATUSBAR fallback",
                       "STATUSBAR defer"],
            mcp: "diag:STATUSBAR; tool:uitest_measure"),
        DiagCoverageEntry(
            module: "export",
            files: ["MomentExport.swift"],
            surfaces: [], probes: [],
            anchors: ["PDF make"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["PDF make create failed",
                       "PDF make nav failed"],
            decisionNote: "桥侧无 PDF 动作/状态读路径，检测只经 diag_search（MCP 维登记缺口，见 audit_diag_decision_coverage 报告）",
            mcp: "diag:PDF make"),
        DiagCoverageEntry(
            module: "video",
            files: ["MomentVideoViews.swift"],
            surfaces: [], probes: [],
            anchors: ["VIDEO prepare",
                      "VIDEO present",
                      "VIDEO play failed"],
            readout: [],
            failNote: "", exempt: "", cover: "",
            decision: ["VIDEO play failed"],
            mcp: "diag:VIDEO; surface:editor.blockRow"),
        DiagCoverageEntry(
            module: "xsel",
            files: ["MomentXSel.swift",
                    "MomentXSelBridge.swift"],
            surfaces: [], probes: [],
            anchors: ["EDIT xsel",
                      "EDIT replace range"],
            readout: [],
            failNote: "端点失效以 EDIT xsel stale cleared 行（info 级）留痕，无独立失败通道",
            exempt: "", cover: "",
            decision: ["EDIT xsel"],
            decisionNote: "桥侧无场景/状态读专路，检测只经 diag_search（MCP 维登记缺口，见 audit_diag_decision_coverage 报告）",
            mcp: "diag:EDIT xsel"),
        DiagCoverageEntry(
            module: "designdata",
            files: ["MomentIcons.swift",
                    "MomentTokens.swift"],
            surfaces: [], probes: [],
            anchors: [],
            readout: [],
            failNote: "",
            exempt: "纯数据单源表（图标集/样式令牌，用户 2026-11-29 裁定独立成文件），无运行时行为可记行；变更由 [105]/[113] 静态锁守",
            cover: "消费面为全 App 各模块，其行为记行归各消费模块"),
        DiagCoverageEntry(
            module: "uiutil",
            files: ["MomentCappedScroll.swift",
                    "MomentTreeWait.swift"],
            surfaces: [], probes: [],
            anchors: [],
            readout: [],
            failNote: "",
            exempt: "纯布局/等待工具，无自有状态迁移与失败面；量测回写与等待结果由消费面呈现",
            cover: "桥设置页通话卡与诊断卡（bridge/diag 两模块的面与行）"),
    ]
}

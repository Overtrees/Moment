#!/usr/bin/env bash
# 原生 iOS 冒烟断言（防回归）：构建产物与源码红线的
# 静态契约检查。本机无 iOS 模拟器，启动级冒烟靠真机
# Diag 的 SMOKE 行 + 启动守卫（LAUNCH 行）留证；本脚
# 本管住「构建绿但形态/契约已坏」这一类：版本串漂移、
# 工具链禁区回潮（Section/@State/PhotosPicker）、FFI
# 契约缺失、ipa 陈旧/缺件、天气 key 未注入。
# 用法：bash verify_ios.sh [--ipa 路径]；全过打印 ALL PASS。
set -u
cd "$(dirname "$0")"
SRC=MomentApp.swift
# 0.9.45 自救批拆分文件（[13] 取段来源）：启动哨兵 /
# 热更新指令 / 安全模式页已独立成文件。
LAUNCH=MomentLaunch.swift
OPS=MomentOps.swift
RESCUE=MomentRescue.swift
# 0.9.47 拖拽第二轮根治拆分文件：按压引擎/注册锚点。
DRAG=MomentDrag.swift
# MCP 桥六文件（M1，[16] 取段来源）：协议/传输/
# 协调器/分发/运维回读/设置页。
BPROTO=MomentBridgeProtocol.swift
BTRANS=MomentBridgeTransport.swift
BRIDGE=MomentBridge.swift
BTOOLS=MomentBridgeTools.swift
BOPS=MomentBridgeOps.swift
BSET=MomentBridgeSettings.swift
BRESTORE=MomentBridgeRestore.swift
# U1 批新文件（[25]/[26] 取段来源）：UI 自检驱动 /
# 标题字段 representable / 落点映射纯函数。
UITEST=MomentBridgeUITest.swift
TFIELD=TitleTextField.swift
TCARET=TitleTapCaret.swift
# M3a 批新文件（[27] 取段来源）：桥场景库/引擎/
# journal/量测解析。
BSCEN=MomentBridgeScenarios.swift
# 上帝文件第二轮拆分新文件（[216] 取段来源）：桥
# UITest 按作用拆为 10 件，场景族分置各文件；
# SP203 种子场景枚举在 Media 件。
UITESTMED=MomentBridgeUITestMedia.swift
# UITest 族合读面：场景体/目录普查类断言的取材
# 面（10 件按拆分图拼接、内容逐字保全、归属随
# 内容迁移；单文件取段类断言仍指具体文件）。
# 桥核心道第二轮再拆：核心后接 Fixture/Driver/
# DriverRun、Image 后接 Gallery/Probes（旧单
# 文件声明序），件数 10→15。
# 尾批 F 道再拆：Editor 后 Title、Math 后
# Slash/MathSteps、Blocks 后 UndoTail、Home 后
# HomeActions、Cover 后 CoverBucket、Settings
# 后 Routes/TapMatrix、Chrome 后 Bg（各核心旧
# 单文件声明序），件数 15→23。
# P-08 增补（impl_cross_column_drag_20261203）：
# Home 后接 DragCross（跨栏拖拽景分册），件
# 数 23→24。
# HT236 增补（fix_editor_hashtag_pill_
# 20261204）：Editor 后接 Hashtag（正文标
# 签胶囊景分册），件数 24→25。
# BGS240 增补（fix_bg_sheet_remove_stale_
# r2）：Bg 后接 BgSheet（底表移除刷新景
# 分册），件数 25→26。
# 121 增补（fix_run_decor_carrier_20261205）：
# Slash 后接 EnterSplit（回车拆段景分册），
# 件数 26→27。
# 双态增补（fix_editor_md_dual_state_20261205）：
# EnterSplit 后接 MdDualState（MD 双态景分
# 册），件数 27→28。
# 普查增补（audit_md_menu_census_20261205）：
# MdDualState 后接 MdDualStateCycles（逐项
# 循环景分册），件数 28→29。
UITESTALL=$(mktemp /tmp/moment_uitest_family.XXXXXX)
cat MomentBridgeUITest.swift \
  MomentBridgeUITestFixture.swift \
  MomentBridgeUITestDriver.swift \
  MomentBridgeUITestDriverRun.swift \
  MomentBridgeUITestEditor.swift \
  MomentBridgeUITestHashtag.swift \
  MomentBridgeUITestTapFocus.swift \
  MomentBridgeUITestTitle.swift \
  MomentBridgeUITestMath.swift \
  MomentBridgeUITestSlash.swift \
  MomentBridgeUITestEnterSplit.swift \
  MomentBridgeUITestMdDualState.swift \
  MomentBridgeUITestMdDualStateCycles.swift \
  MomentBridgeUITestMathSteps.swift \
  MomentBridgeUITestBlocks.swift \
  MomentBridgeUITestUndoTail.swift \
  MomentBridgeUITestImage.swift \
  MomentBridgeUITestGallery.swift \
  MomentBridgeUITestProbes.swift \
  MomentBridgeUITestHome.swift \
  MomentBridgeUITestDragCross.swift \
  MomentBridgeUITestHomeActions.swift \
  MomentBridgeUITestCover.swift \
  MomentBridgeUITestCoverBucket.swift \
  MomentBridgeUITestSettings.swift \
  MomentBridgeUITestSettingsRoutes.swift \
  MomentBridgeUITestTapMatrix.swift \
  MomentBridgeUITestChrome.swift \
  MomentBridgeUITestBg.swift \
  MomentBridgeUITestBgSheet.swift \
  MomentBridgeUITestMedia.swift > "$UITESTALL"
# 桥 Scenarios 族合读面（拆分图序：核心/读/运维/
# 写/快照/性能/工具；场景体类断言取材面，同上）。
# 写族第二轮再拆（设置+写景道）：Write 核心后接
# Delete/Recycle/Drag 三分册（旧单文件声明序）。
# 桥核心道第二轮再拆：Scenarios 核心后接
# Engine/Cleanup 两分册（旧单文件声明序）。
# 尾批 F 道再拆：Read 后 Lang、Snapshot 后
# Restore、Perf 后 PerfSeed（旧单文件声明序）。
BSCENALL=$(mktemp /tmp/moment_bscen_family.XXXXXX)
cat MomentBridgeScenarios.swift \
  MomentBridgeScenariosEngine.swift \
  MomentBridgeScenariosCleanup.swift \
  MomentBridgeScenariosRead.swift \
  MomentBridgeScenariosLang.swift \
  MomentBridgeScenariosOps.swift \
  MomentBridgeScenariosWrite.swift \
  MomentBridgeScenariosWriteDelete.swift \
  MomentBridgeScenariosWriteRecycle.swift \
  MomentBridgeScenariosWriteDrag.swift \
  MomentBridgeScenariosWriteSelect.swift \
  MomentBridgeScenariosXDrag.swift \
  MomentBridgeScenariosSnapshot.swift \
  MomentBridgeScenariosRestore.swift \
  MomentBridgeScenariosPerf.swift \
  MomentBridgeScenariosPerfSeed.swift \
  MomentBridgeScenariosTools.swift > "$BSCENALL"
# EditorModel 族合读面（拆分图序：斜杠命令表/
# 核心/计时/Md/历史/块/导航/斜杠/检测/卡片/拖拽
# 导出；计时与检测两册为 [216] 体量锁拆分
# fix_sz216_split_20261205 增册；斜杠
# 命令表在旧核心文件内本居核心状态之前，豁免清零
# 拆分后以独立分册居首、复现旧序；模型面断言取材）。
EMODELALL=$(mktemp /tmp/moment_emodel_family.XXXXXX)
cat MomentEditorModelSlashCmds.swift \
  MomentEditorModel.swift \
  MomentEditorModelTrace.swift \
  MomentEditorModelMd.swift \
  MomentEditorModelHistory.swift \
  MomentEditorModelBlocks.swift \
  MomentEditorModelNav.swift \
  MomentEditorModelSlash.swift \
  MomentEditorModelSlashDetect.swift \
  MomentEditorModelCards.swift \
  MomentEditorModelDragExport.swift > "$EMODELALL"
# EditorView 族合读面（拼接序 = 旧单文件声明序：
# 块行族/主视图/页眉/浮层 extension——跨段取段锚
# 〈BlockRow→EditorView、ImgText 段尾 CardEdit-
# Sheets〉按旧序成立；视图面断言取材面，同上）。
# 分道E二次拆分：主视图后接 Panels/Content 两
# extension 分册（旧单文件声明序）。
EVIEWALL=$(mktemp /tmp/moment_eview_family.XXXXXX)
cat MomentEditorBlockRow.swift \
  MomentEditorBlockRowDrag.swift \
  MomentEditorView.swift \
  MomentEditorViewPanels.swift \
  MomentEditorViewContent.swift \
  MomentEditorHeader.swift \
  MomentEditorMenus.swift > "$EVIEWALL"

# 沿革：123 增补曾尾接 MomentEditorAccessory
# （键盘附件条）；0.9.125 附件条退役、该文件删
# 除（finishEditingSession 迁回 Header、悬浮
# 条恢复 Menus mdBarLayer），合读面复归旧序。
# 库族合读面（第二轮拆分：六件 extension 分片，拼接序 = 旧单文件声明序
# 核心/Load/Deletion/Persist/Backup/Links；原以 "$LIBRARY" 直读核心的断言面统一改读本面）。
# 分道E二次拆分：核心再拆 Types/Seed——拼接序按旧单文件序改判
# Types（旧 12–408）/核心（旧 410–1284）/Seed（旧 1285–1642）
# 在前、五件 extension 分片随后（相对序不变），件数 6→8。
# 访问级放宽改判（库道收口）：reload/launchDone/armWatchdog/cancelWatchdog/
# reloadStaged/memosVersion 随 extension 分册由 private 放宽 internal，
# 各组段锚与字面已随放宽形态改判（R13-6/R13-14/T15-1/R19-4/SR75-2/
# LW117/SD187-4），判据意图不变；SD141-6 段源随 softRemove 迁
# MomentLibraryDeletion.swift 改指；RB151-2 普查根改以 $RBV 派生
# （$LIBALL 为 /tmp 合读面、其 dirname 非 App 目录）；I5 的 timing
# 赋值/此刻备份_ 两豁免随迁 Load/Backup 两件。构建接线另修复：五件
# 克隆遍 primary 曾误指 MomentPersistedLedger（两行式），已改回各
# 自文件同行式 primary 并摘本遍尾行自家件（DT46-6 集合对账复绿）。
LIBALL=$(mktemp /tmp/moment_library_family.XXXXXX)
cat MomentLibraryTypes.swift MomentLibrary.swift MomentLibrarySeed.swift MomentLibraryLoad.swift MomentLibraryDeletion.swift MomentLibraryPersist.swift MomentLibraryBackup.swift MomentLibraryLinks.swift > "$LIBALL"
# 块视图族合读面（第二轮拆分·分道E二次拆分：三件，拼接序 = 旧
# 单文件声明序 余部/CardBlockView/分享附件族；原以 BVIEWS 直读
# 单文件的断言面统一改读本面）。
BVIEWSALL=$(mktemp /tmp/moment_blockviews_family.XXXXXX)
cat MomentBlockViews.swift MomentCardBlockView.swift MomentAttachmentBlocks.swift > "$BVIEWSALL"
# 首页族合读面（第二轮拆分：六件，拼接序 = 旧单文件声明序
# 派生/头像/滚动/ListView 主体/ListView 行扩展/ListView 网格扩展；
# 原以 "$HOMEALL" 直读单文件的断言面统一改读本面）。
HOMEALL=$(mktemp /tmp/moment_home_family.XXXXXX)
cat MomentHomeDerive.swift MomentHomeAvatar.swift MomentHomeScroll.swift MomentHome.swift MomentHomeListRows.swift MomentHomeGrid.swift > "$HOMEALL"
# 设置族合读面（第二轮拆分·设置+写景道：五件，拼接序 = 旧单文件
# 声明序 核心/备份/天气/手势/语言；原以 SETVIEWS 直读单文件的
# 断言面统一改读本面——段锚跨册按旧序成立、计数守恒；
# SETVIEWS 变量保留指核心文件，仅存定义与沿革注释）。
SETALL=$(mktemp /tmp/moment_settings_family.XXXXXX)
cat MomentSettings.swift MomentSettingsBackup.swift MomentSettingsWeather.swift MomentSettingsGestures.swift MomentSettingsLanguage.swift > "$SETALL"
# 媒体解码族合读面（第二轮拆分·媒体+桥工具道：八件；原以 MDEC
# 直读单文件的断言面统一改读本面）。拼接序 = 各册旧单文件起始
# 跨度序（核心/驻留/背景派生/失效世代/预热/头像/加载承载/派生
# 盘）；两处跨册段锚随拆分改指册内边界（IT134 disk 段尾锚改指
# Prefetch 册内下一类型注记、thumb 段改尾册直读至面尾），判据
# 不变、逐处留账于各检查注记。
MDECALL=$(mktemp /tmp/moment_mediadecode_family.XXXXXX)
cat MomentMediaDecode.swift MomentMediaPin.swift MomentMediaBg.swift MomentMediaGeneration.swift MomentMediaPrefetch.swift MomentMediaAvatar.swift MomentImageLoader.swift MomentMediaThumbStore.swift > "$MDECALL"
# 桥工具族合读面（同道：六件，拼接序 = 旧单文件声明序 分发器/
# 只读/写底座/在席编辑/写工具/设置工具；原以 BTOOLS 直读单文件
# 的断言面统一改读本面）。
BTOOLSALL=$(mktemp /tmp/moment_bridgetools_family.XXXXXX)
cat MomentBridgeTools.swift MomentBridgeReadTools.swift MomentBridgeWriteSupport.swift MomentBridgeEditorTools.swift MomentBridgeWriteTools.swift MomentBridgeSettingsTools.swift > "$BTOOLSALL"
# 尾批 F 道族合读面（六族，各核心 + 分册、旧单文件声明序；原以
# 单文件变量直读的断言面统一改读各合读面，段锚跨册按旧序成立、
# 计数守恒）：桥本体/桥运维/编辑器文本/MD 视图/图片视图。
BRIDGEALL=$(mktemp /tmp/moment_bridge_family.XXXXXX)
cat MomentBridge.swift MomentBridgePairing.swift > "$BRIDGEALL"
BOPSALL=$(mktemp /tmp/moment_bridgeops_family.XXXXXX)
cat MomentBridgeOps.swift MomentBridgeOpsCommand.swift > "$BOPSALL"
ETEXTALL=$(mktemp /tmp/moment_editortext_family.XXXXXX)
cat MomentEditorTextView.swift MomentEditorText.swift MomentEditorTextCoordinator.swift > "$ETEXTALL"
MDVIEWSALL=$(mktemp /tmp/moment_mdviews_family.XXXXXX)
cat MomentMdViews.swift MomentMdBlockViews.swift > "$MDVIEWSALL"
IMGVALL=$(mktemp /tmp/moment_imageviews_family.XXXXXX)
cat MomentImageViews.swift MomentMemoBackground.swift > "$IMGVALL"
# 转场族合读面（尾批 F 道：三件 核心/SeatNav/TransitionHost，
# 旧单文件声明序；$TRANS 局部变量改指本面）。
TRANSALL=$(mktemp /tmp/moment_transition_family.XXXXXX)
cat MomentEditorTransition.swift MomentEditorSeatNav.swift MomentEditorTransitionHost.swift > "$TRANSALL"
# SVG 光栅化批新文件（[42] 取段来源）：解码漏斗
# SVG 内容嗅探 + 离屏 WKWebView 光栅化。
SVGR=MomentSvgRaster.swift
# E2 撤销体系新文件（[47] 取段来源）：撤销历史
# 纯状态机（合并/去重/钳制/选区附带）。
UNDO=MomentUndo.swift
# F-09 一期跨块选区新文件（[50] 取段来源）：纯
# 核心（端点排序/守卫钳制/行内劈分/结果列）+
# 桥接层 EditorModel 扩展（状态机/replaceRange）。
XSEL=MomentXSel.swift
XSELB=MomentXSelBridge.swift
# 开屏单承载序列文件（[53] SB-8/SB-9/SB-10 取
# 段来源）：二轮随状态栏批立为呈现式承载，采样
# 去除后只剩呈现与方向锁；fix_splash_flash_
# sequence 重构为单承载序列（状态机/画布/启
# 动层/铬面探针/方向门全在此文件）。
SPLASH=MomentSplashHost.swift
# fix_image_card_load 批新文件（[55] 取段来源）：
# 图片加载身份键控纯核心（源键/裁定/闸门）。
IMGCORE=MomentImageLoad.swift
# fix_image_area_tap_matrix 批新文件（[85] 取
# 段来源）：图区命中修饰器 + 分流纯函数 + 各
# 面点按入口（EditorModel 扩展）。
FACE=MomentImageFace.swift
# fix_bridge_calls_safearea 批新文件（[88]
# 取段来源）：限高算式令牌 + 实测内容高派生
# 帧高的内滚构件 + 量测回写面。
CAPF=MomentCappedScroll.swift
# 上帝文件拆分第一步新文件（[93] 取段来源；本线自带号 [90]，0.9.73 组版顺号 GS93）：
# 天气服务 WeatherService 自 MomentApp.swift
# 整段迁出（纯搬移、行为等价）。
WEATHER=MomentWeather.swift
# 上帝文件拆分 B2 新文件（[96] 取段来源）：
# 导出族 PdfMaker + ExportGen 自 MomentApp
# .swift 整段迁出（纯搬移、行为等价）。
# 改判（2026-12-03 导出整链重写）：Moment-
# Export.swift 整文件退役删除，新链十文件；
# 本变量改指 PdfMaker 现址 MomentExportPdf
# .swift（AU54-4 取段随迁、锁内容不变），新
# 链落位与接线由 GS96 改判段与 [217] EX217 守。
EXPORT=MomentExportPdf.swift
EXCTX=MomentExportContext.swift
EXFILES=MomentExportFiles.swift
EXSTYLES=MomentExportStyles.swift
EXCHROME=MomentExportChrome.swift
EXINLINES=MomentExportInlines.swift
EXBLOCKS=MomentExportBlocks.swift
EXHTML=MomentExportHtml.swift
EXMD=MomentExportMarkdown.swift
EXPROBE=MomentBridgeExportProbe.swift
# 上帝文件拆分 B3 新文件（[98] 取段来源）：
# 视频族 VideoHolder + InlinePlayerView +
# VideoBlockView 自 MomentApp.swift 整段迁
# 出（纯搬移、行为等价；段居新文件尾）。
VIDEO=MomentVideoViews.swift
# 上帝文件拆分 B3 新文件（[99] 取段来源）：
# ImagePageView 自 MomentApp.swift 整段迁
# 出（纯搬移、行为等价；段居新文件尾）。
# 变量名 IPAGE：SA78-1 取段变量 IMGPAGE
# 已在册，同名会覆盖文件变量（实证教训）。
IPAGE=MomentImagePage.swift
# 上帝文件拆分 B4 新文件（[100]/[101] 取
# 段来源）：诊断管线（Fmt + Diag 数据/日
# 志 + FlowLayout）与诊断页（DiagView +
# DiagLogPage）自 MomentApp.swift 整段迁
# 出（纯搬移、行为等价）。变量名 DIAG/
# DIAGVIEW 已查与既有取段变量（DIAGSEG/
# DIAGBODY/LOGSEG/DL59SEG）互不覆盖。
DIAG=MomentDiag.swift
DIAGVIEW=MomentDiagView.swift
# 上帝文件拆分 B5（[102]/[103] 取段来
# 源）：行内标记（Marks）与语言族（LangStore
# + Lang）自 MomentApp.swift 整段迁出（纯
# 搬移、行为等价）。变量名 MARKS/LANGF 已
# 查与既有取段变量（LANGSEG/EVLANG 等）互
# 不覆盖；语言文件不用 LANG 名（避 shell
# 环境变量同名）。
MARKS=MomentMarks.swift
LANGF=MomentLang.swift
# 上帝文件拆分 B6（[104] 取段来源）：媒体
# 解码族（MediaDecode + AnimImageView +
# ImageLoader + imgToneHex）自 MomentApp
# .swift 整段迁出（纯搬移、行为等价）。变
# 量名 MDEC 已查与全部文件变量/取段变量
# 互不覆盖。
MDEC=MomentMediaDecode.swift
# 上帝文件拆分 B7（[105] 取段来源）：令牌
# 与玻璃族（HeightCappedLayout/MediaGeom/
# T/UIColor 扩展/Radius/View 扩展/Glass
# 族/形状/按压样式）自 MomentApp.swift
# 整段迁出（纯搬移、行为等价）。Moment-
# Tokens.swift 定位 = 全局样式变量单源
# （用户 2026-11-29 裁定：样式变量独立
# 成文件做全局统一环境、消费面全量引此
# 单源）。变量名 TOKENS 已查与全部文件
# 变量/取段变量互不覆盖。
TOKENS=MomentTokens.swift
# 上帝文件拆分 B8（[106] 取段来源）：Md 族
# （MdRender + MdImageView + MdTextGroup-
# View + MdSegsView + MdBlockView + Md-
# CalloutView + MathImageStore + MdMathView
# + MdPreviewView）自 MomentApp.swift 整
# 段迁出（纯搬移、行为等价）。变量名
# MDVIEWS 已查与全部文件变量/取段变量
# 互不覆盖。
MDVIEWS=MomentMdViews.swift
# 公式成像拆分四文件（refactor_math_jsc_svg
# §3.3）：引擎（JSC + 归一化）/ 栅格 / store /
# 块级呈现，自 MDVIEWS 拆出（[189] 取段来源）。
MENGINE=MomentMathEngine.swift
MRASTER=MomentMathSvgRaster.swift
MSTORE=MomentMathStore.swift
MMVIEWS=MomentMathViews.swift
# 上帝文件拆分 B9（[107] 取段来源）：块视图
# 余族（ListBlockView + GalleryBlockView/
# GalleryTileDropDelegate + MusicPillView
# + CardBlockView + ShareState/share-
# AttachmentFile/AttachmentRow/Attachment-
# BlockView + ImgTextBlockView）自
# MomentApp.swift 整段迁出（纯搬移、行为
# 等价）。变量名 BVIEWS 已查与全部文件
# 变量/取段变量互不覆盖。
BVIEWS=MomentBlockViews.swift
# 上帝文件拆分 B10（[108] 取段来源）：编辑
# 器文本族（EditorTextView + BlockTextView）
# 自 MomentApp.swift 整段迁出（纯搬移、行
# 为等价）。变量名 ETEXT 已查与全部文件变
# 量/取段变量（ETSEG 等）互不覆盖。
ETEXT=MomentEditorText.swift
# 上帝文件拆分 B11（[109] 取段来源）：设置族
# （段 37–42：设置原子 + SettingsView /
# BackupView / GesturesView / WeatherView /
# LanguageView）自 MomentApp.swift 整段迁出
# （纯搬移、行为等价）。变量名 SETVIEWS 已
# 查与全部文件变量/取段变量互不覆盖。
SETVIEWS=MomentSettings.swift
# 上帝文件拆分 B12（[110] 取段来源）：数据层
# （段 2+3+4：BlockState + MemoItem/BootMode
# + Library）自 MomentApp.swift 整段迁出
# （纯搬移、行为等价）。变量名 LIBRARY 已查
# 与全部文件变量/取段变量互不覆盖。
LIBRARY=MomentLibrary.swift
# 上帝文件拆分 B13（[111] 取段来源）：编辑
# 器视图族（段 18+19+20+21：CardEditSheets
# + BlockRow + EditorView + EditorHeader-
# View）自 MomentApp.swift 整段迁出（纯搬
# 移、行为等价）。变量名 EVIEW 已查与全部
# 文件变量/取段变量（EVSTART 等）互不覆盖。
EVIEW=MomentEditorView.swift
# 上帝文件第二轮拆分（[216]）：EditorView 族分册
# 单文件取段变量（块行族/页眉/浮层 extension）。
EBLOCKROW=MomentEditorBlockRow.swift
EHEADER=MomentEditorHeader.swift
EMENUS=MomentEditorMenus.swift
# 上帝文件拆分 B14（[112] 取段来源）：编辑
# 器模型层（段 15+16：SlashCmd + SlashCmds
# + ImageTarget + EditorScrollState +
# EditorModel）自 MomentApp.swift 整段迁出
# （纯搬移、行为等价）。变量名 EMODEL 已查
# 与全部文件变量/取段变量互不覆盖。
EMODEL=MomentEditorModel.swift
# 图标批新文件（[113] 取段来源）：图标集全
# 局单源（SF Symbol 名唯一定义点，用户
# 2026-11-29 裁定图标集独立成文件做全局统
# 一环境）。变量名 ICONS 已查与全部文件变
# 量/取段变量互不覆盖。
ICONS=MomentIcons.swift
# 连删根治批新文件（[120] 取段来源）：待删集
# 决策核心（PendingDeletionCore 纯状态机，
# fix_consecutive_delete_crash）。变量名
# PDCORE 已查与全部文件变量互不覆盖。
PDCORE=MomentPendingDeletion.swift
# 回收页批新文件（[137] 取段来源）：回收页
# （RecycleBinView 设置二级页，feat_recycle_
# bin）。变量名 RBV 已查与全部文件变量互不
# 覆盖。
RBV=MomentRecycleBin.swift
# 上帝文件拆分 B15（[116] 取段来源，合流改判
# [122] GS122）：首页族（段 30–36：MemoItem
# 首页派生扩展 + DinoView + AvatarHolder/
# AvatarView + Notification.Name 扩展 +
# HomeScrollProbe/HomeHeaderMath/
# ScrollOffsetSanitizer + ListView）自
# MomentApp.swift 整段迁出（纯搬移、行为
# 等价）。变量名 HOMEF 已查与全部文件变量/
# 取段变量互不覆盖（避 shell 环境变量 HOME）。
HOMEF=MomentHome.swift
# 首页滚动性能线新文件（[175] 取段来源）：
# 量测/派生缓存件与浮动页眉件（fix_home_
# scroll_perf）。变量名 HPERF/HHDR 已查与
# 全部文件变量互不覆盖。
HPERF=MomentHomePerf.swift
HHDR=MomentHomeHeader.swift
# 单删根治新文件（[141] 取段来源）：首页行
# 集派生核心（纯 Foundation：HomeRows.fold/
# cardRows/listRows + HomeListRow 行阵）。
HROWSF=MomentHomeRows.swift
# 头像长按根治新文件（[150] 取段来源）：头像
# 长按 UIKit 单识别器 + 注册锚点。
APRESS=MomentAvatarPress.swift
# 上帝文件拆分 B16（[123] 取段来源）：图像
# 视图族（段 8：ZoomableImageView + Face-
# OwnerBox/ItemImageView + ImageBlockView +
# 选图器族 pickerFileName/PhotoPicker/
# MultiPhotoPicker）自 MomentApp.swift 整
# 段迁出（纯搬移、行为等价）。变量名 IMGV
# 已查与全部文件变量/取段变量互不覆盖。
IMGV=MomentImageViews.swift
# feat_text_size 新文件（[95] 取段来源）：文
# 字大小行 + 行内展开 + 固定度量滑杆控件。
TSIZE=MomentTextSize.swift
# 补丁债偿还批一新文件（[71] 取段来源）：入树
# 等待共享工具（逐帧复查单点）。
TREEWAIT=MomentTreeWait.swift
# 补丁债偿还批二新文件（[72] 取段来源）：块型
# 分类表（BlockKind）+ 卡片面型派生（CardFace）。
KIND=MomentBlockKind.swift
RELAY=../../../../bridge/relay/worker.js
SH=build-app2.sh
# 构建脚本拆分（refactor_build_scripts_20261203）：build-app2.sh
# 瘦身为编排入口、编译遍与尾段分置 build-app2.d/ 分段；构建面
# 取材统一走合读面 BUILDALL（编排入口 + 全分段按源序拼接、内
# 容逐字保全，与 Swift 族合读面同式），$SH 改指合读面。
BUILDALL=$(mktemp /tmp/moment_build_family.XXXXXX)
for bf in build-app2.sh build-app2.d/*.sh; do
  [ -f "$bf" ] && cat "$bf"
done > "$BUILDALL"
SH=$BUILDALL
# 本脚本自身体量拆分（同批）：verify_ios.sh 瘦身为编排入口、
# 组段分置 verify_ios.d/ 分段；自读面（[73] PD73 棘轮普查）
# 统一走合读面 VERIFYALL（编排入口 + 全分段按源序拼接）。
VERIFYALL=$(mktemp /tmp/moment_verify_family.XXXXXX)
for vf in verify_ios.sh verify_ios.d/*.sh; do
  [ -f "$vf" ] && cat "$vf"
done > "$VERIFYALL"
IPA=build/Moment-stage2.ipa
[ "${1:-}" = "--ipa" ] && IPA="$2"
fail=0
ok()   { echo "  ✓ $1"; }
bad()  { echo "  ✗ $1"; fail=1; }
has()  { grep -q -- "$1" "$2"; }
hasE() { grep -qE -- "$1" "$2"; }


# ── 组段分段（verify_ios.d/，按组拆分、按序
# source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）──
. "verify_ios.d/01-g001-g015.sh"
. "verify_ios.d/02-g016-g024.sh"
. "verify_ios.d/03-g025-g038.sh"
. "verify_ios.d/04-g039-g050.sh"
. "verify_ios.d/05-g051-g068.sh"
. "verify_ios.d/06-g069-g088.sh"
. "verify_ios.d/07-g087-g120.sh"
. "verify_ios.d/08-g134-g141.sh"
. "verify_ios.d/09-g142-g168.sh"
. "verify_ios.d/10-g169-g199.sh"
. "verify_ios.d/11-g200-g217.sh"

# ── 统一收口（2026-12-07 补）：此前仅 01/09 段内有
# 边界断点（红即 exit 1），11 段等后续段的 bad 只置
# fail、无人转退出码——11 段红会被 exit 0 掩盖（本轮
# 实证：产物两项红早退，把 [208]/[216]/[237] 的既有
# 漂移压到阴影里；转绿后跑到底才暴露）。此处按全量
# fail 收口，退出码与输出一致。
if [ "$fail" = 0 ]; then
  echo "ALL PASS"
else
  echo "FAIL"
  exit 1
fi

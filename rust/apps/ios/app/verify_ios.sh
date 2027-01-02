#!/usr/bin/env bash
# 原生 iOS 冒烟断言（防回归）：构建产物与源码红线的
# 静态契约检查。本机无 iOS 模拟器，启动级冒烟靠真机
# Diag 的 SMOKE 行 + 启动守卫（LAUNCH 行）留证；本脚
# 本管住「构建绿但形态/契约已坏」这一类：版本串漂移、
# 契约缺失、ipa 陈旧/缺件、天气 key 未注入。
# 用法：bash verify_ios.sh [--ipa 路径]；全过打印 ALL PASS。
set -u
cd "$(dirname "$0")"
# family 合读 scratch（下方 19 处 mktemp）退出即删：
# 只建不删曾积 1079 件 336M 撑满 /tmp 512M，连带
# WebKit 探针 profile 写盘失败假红（2026-12-28 定因）。
cleanup_family_scratch() {
  local v
  for v in UITESTALL BSCENALL EMODELALL EVIEWALL LIBALL BVIEWSALL \
           HOMEALL SETALL MDECALL BTOOLSALL BRIDGEALL BOPSALL \
           ETEXTALL MDVIEWSALL IMGVALL TRANSALL TOKENS BUILDALL VERIFYALL; do
    [ -n "${!v:-}" ] && rm -f "${!v}"
  done
}
trap cleanup_family_scratch EXIT
trap 'cleanup_family_scratch; exit 130' INT
trap 'cleanup_family_scratch; exit 143' TERM
SRC=MomentApp.swift
# 0.9.45 自救批拆分文件（[13] 取段来源）：启动哨兵 /
# 热更新指令 / 安全模式页已独立成文件。
LAUNCH=MomentLaunch.swift
OPS=MomentOps.swift
RESCUE=MomentRescue.swift
# 0.9.47 拖拽第二轮根治拆分文件：按压引擎/注册锚点。
DRAG=MomentDrag.swift
# 任务34 拾起令牌单点拆分文件（缩放/运动/触感，
# 自 MomentDrag.swift 迁出）：相关锁改指本面。
DRAGLIFT=MomentDragLift.swift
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
  MomentBridgeScenariosSnapshot.swift \
  MomentBridgeScenariosRestore.swift \
  MomentBridgeScenariosTools.swift > "$BSCENALL"
# EditorModel 族合读面（2026-12-09 合流拆分
# Handoff 册随 Md 后入面，materialize 记行归
# 本面普查；拆分图序：斜杠命令表/
# 核心/计时/Md/历史/块/导航/斜杠/检测/卡片/拖拽
# 导出；计时与检测两册为 [216] 体量锁拆分
# fix_sz216_split_20261205 增册；斜杠
EMODELALL=$(mktemp /tmp/moment_emodel_family.XXXXXX)
cat MomentEditorModelSlashCmds.swift \
  MomentEditorScrollState.swift \
  MomentEditorModel.swift \
  MomentEditorModelTrace.swift \
  MomentEditorModelMd.swift \
  MomentEditorModelMdEnter.swift \
  MomentScalarGrapheme.swift \
  MomentEditorMdPreviewMap.swift \
  MomentEditorModelMdHandoff.swift \
  MomentEditorModelHistory.swift \
  MomentEditorModelHistorySlash.swift \
  MomentEditorBg.swift \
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
EVIEWALL=$(mktemp /tmp/moment_eview_family.XXXXXX)
cat MomentEditorBlockRow.swift \
  MomentEditorBlockRowDrag.swift \
  MomentEditorView.swift \
  MomentEditorUI.swift \
  MomentEditorViewPanels.swift \
  MomentEditorFindBar.swift \
  MomentExportPanel.swift \
  MomentEditorViewContent.swift \
  MomentEditorHotZone.swift \
  MomentEditorCaretFollow.swift \
  MomentEditorHeader.swift \
  MomentEditorHeaderActions.swift \
  MomentEditorHeaderCapsule.swift \
  MomentEditorMenus.swift \
  MomentEditorSlashEstimate.swift \
  MomentEditorMdBar.swift > "$EVIEWALL"

# 沿革：123 增补曾尾接 MomentEditorAccessory
# （键盘附件条）；0.9.125 附件条退役、该文件删
# 除（finishEditingSession 迁回 Header、悬浮
# 条恢复 Menus mdBarLayer），合读面复归旧序。
# LW117/SD187-4），判据意图不变；SD141-6 段源随 softRemove 迁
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
cat MomentHomeDerive.swift MomentHomeAvatar.swift MomentHomeScroll.swift MomentHome.swift MomentHomeGroup.swift MomentHomeListRows.swift MomentHomeGridView.swift MomentHomeGrid.swift MomentHomeGridEmpty.swift MomentHomeGridSwipe.swift > "$HOMEALL"
# 设置族合读面（第二轮拆分·设置+写景道：五件，拼接序 = 旧单文件
# 声明序 核心/备份/天气/手势/语言；原以 SETVIEWS 直读单文件的
# 断言面统一改读本面——段锚跨册按旧序成立、计数守恒；
# SETVIEWS 变量保留指核心文件，仅存定义与沿革注释）。
SETALL=$(mktemp /tmp/moment_settings_family.XXXXXX)
cat MomentSettings.swift MomentSettingsBackup.swift MomentUserGuide.swift MomentSettingsLanguage.swift MomentSettingsAdvanced.swift > "$SETALL"  # 阶段二 SettingsSubPage 迁高级页文件，合读面末尾纳入保段锚序
# 媒体解码族合读面（第二轮拆分·媒体+桥工具道：八件；原以 MDEC
# 直读单文件的断言面统一改读本面）。拼接序 = 各册旧单文件起始
# 跨度序（核心/驻留/背景派生/失效世代/预热/头像/加载承载/派生
# 盘）；两处跨册段锚随拆分改指册内边界（IT134 disk 段尾锚改指
# Prefetch 册内下一类型注记、thumb 段改尾册直读至面尾），判据
MDECALL=$(mktemp /tmp/moment_mediadecode_family.XXXXXX)
cat MomentMediaDecode.swift MomentMediaPin.swift MomentMediaBg.swift MomentMediaGeneration.swift MomentMediaPrefetch.swift MomentMediaAvatar.swift MomentImageLoader.swift MomentMediaThumbStore.swift > "$MDECALL"
# 桥工具族合读面（同道：六件，拼接序 = 旧单文件声明序 分发器/
# 只读/写底座/在席编辑/写工具/设置工具；原以 BTOOLS 直读单文件
# 的断言面统一改读本面）。
BTOOLSALL=$(mktemp /tmp/moment_bridgetools_family.XXXXXX)
cat MomentBridgeToolSets.swift MomentBridgeTools.swift MomentBridgeReadTools.swift MomentBridgeWriteSupport.swift MomentBridgeEditorTools.swift MomentBridgeWriteTools.swift MomentBridgeSettingsTools.swift MomentBridgeCrypto.swift MomentBridgeBodyTools.swift MomentBridgeBatch.swift > "$BTOOLSALL"
# 尾批 F 道族合读面（六族，各核心 + 分册、旧单文件声明序；原以
# 单文件变量直读的断言面统一改读各合读面，段锚跨册按旧序成立、
# 计数守恒）：桥本体/桥运维/编辑器文本/MD 视图/图片视图。
BRIDGEALL=$(mktemp /tmp/moment_bridge_family.XXXXXX)
cat MomentBridgeIdentity.swift MomentBridge.swift MomentBridgePairing.swift > "$BRIDGEALL"  # SZ216 拆分合读（Identity 旧序在协调器前）
BOPSALL=$(mktemp /tmp/moment_bridgeops_family.XXXXXX)
cat MomentBridgeOps.swift MomentBridgeOpsCommand.swift > "$BOPSALL"
ETEXTALL=$(mktemp /tmp/moment_editortext_family.XXXXXX)
cat MomentEditorTextView.swift MomentEditorTextViewTap.swift MomentEditorText.swift MomentEditorTextCoordinator.swift > "$ETEXTALL"
MDVIEWSALL=$(mktemp /tmp/moment_mdviews_family.XXXXXX)
cat MomentMdViews.swift MomentMdTextGroupView.swift MomentMdSingleHost.swift MomentMdSingleHostPieces.swift MomentMdPreviewView.swift MomentSingleHostFace.swift > "$MDVIEWSALL"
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
# 开屏单承载序列文件（[53] SB-8/SB-9/SB-10 取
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
IPAGE=MomentImagePage.swift
# 上帝文件拆分 B4 新文件（[100]/[101] 取
# 段来源）：诊断管线（Fmt + Diag 数据/日
# 志 + FlowLayout）与诊断页（DiagView +
# DiagLogPage）自 MomentApp.swift 整段迁
DIAG=MomentDiag.swift
DIAGVIEW=MomentDiagView.swift
# 上帝文件拆分 B5（[102]/[103] 取段来
# 源）：行内标记（Marks）与语言族（LangStore
# + Lang）自 MomentApp.swift 整段迁出（纯
# 搬移、行为等价）。变量名 MARKS/LANGF 已
MARKS=MomentMarks.swift
LANGF=MomentLang.swift
# 上帝文件拆分 B6（[104] 取段来源）：媒体
# 解码族（MediaDecode + AnimImageView +
# ImageLoader + imgToneHex）自 MomentApp
# .swift 整段迁出（纯搬移、行为等价）。变
MDEC=MomentMediaDecode.swift
# 上帝文件拆分 B7（[105] 取段来源）：令牌
# 与玻璃族（HeightCappedLayout/MediaGeom/
# T/UIColor 扩展/Radius/View 扩展/Glass
# 族/形状/按压样式）自 MomentApp.swift
# Tokens.swift 定位 = 全局样式变量单源
# （用户 2026-11-29 裁定：样式变量独立
# 单源）。变量名 TOKENS 已查与全部文件
# 2026-12-28 玻璃族拆 MomentGlass.swift 守 SZ216：TOKENS 改令牌+玻璃
# 合读面（旧单文件声明序），GLASS 指玻璃分册本体供落位锁。
GLASS=MomentGlass.swift
TOKENS=$(mktemp /tmp/moment_tokens_family.XXXXXX)
cat MomentTokens.swift MomentGlass.swift > "$TOKENS"
# 上帝文件拆分 B8（[106] 取段来源）：Md 族
# （MdRender + MdImageView + MdTextGroup-
# View + MdSegsView + MdBlockView + Md-
# CalloutView + MathImageStore + MdMathView
MDVIEWS=MomentMdViews.swift
# 公式成像拆分四文件（refactor_math_jsc_svg
# §3.3）：引擎（JSC + 归一化）/ 栅格 / store /
# 块级呈现，自 MDVIEWS 拆出（[189] 取段来源）。
MENGINE=MomentMathEngine.swift
MRASTER=MomentMathSvgRaster.swift
MSTORE=MomentMathStore.swift
MMVIEWS=MomentMdSingleHost.swift  # 308 B 件整替：公式面认编译文件
# 上帝文件拆分 B9（[107] 取段来源）：块视图
# 余族（ListBlockView + GalleryBlockView/
# GalleryTileDropDelegate + MusicPillView
# + CardBlockView + ShareState/share-
BVIEWS=MomentBlockViews.swift
# 上帝文件拆分 B10（[108] 取段来源）：编辑
# 器文本族（EditorTextView + BlockTextView）
# 自 MomentApp.swift 整段迁出（纯搬移、行
# 为等价）。变量名 ETEXT 已查与全部文件变
ETEXT=MomentEditorText.swift
# 上帝文件拆分 B11（[109] 取段来源）：设置族
# （段 37–42：设置原子 + SettingsView /
# BackupView / GesturesView / WeatherView /
# LanguageView）自 MomentApp.swift 整段迁出
SETVIEWS=MomentSettings.swift
# 上帝文件拆分 B12（[110] 取段来源）：数据层
# （段 2+3+4：BlockState + MemoItem/BootMode
# + Library）自 MomentApp.swift 整段迁出
# （纯搬移、行为等价）。变量名 LIBRARY 已查
LIBRARY=MomentLibrary.swift
# 上帝文件拆分 B13（[111] 取段来源）：编辑
# 器视图族（段 18+19+20+21：CardEditSheets
# + BlockRow + EditorView + EditorHeader-
# View）自 MomentApp.swift 整段迁出（纯搬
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
EMODEL=MomentEditorModel.swift
# 图标批新文件（[113] 取段来源）：图标集全
# 局单源（SF Symbol 名唯一定义点，用户
# 2026-11-29 裁定图标集独立成文件做全局统
# 一环境）。变量名 ICONS 已查与全部文件变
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
# 分段清单认目录派生（硬编根治 B 路）：目录集即
# source 集。2026-12-28 根治三位数段漏载：旧 glob
# [0-9][0-9]-*.sh 只认两位前缀，101–113 段（锁
# 373–395）全量版从未 source（静态版读全集不受
# 影响）。改认任意位数字前缀、按前缀数值序 source
# （词典序会把 101 排到 11 前）；集合恒等显式对账
# source 数==目录 .sh 总数，漏载/非数字前缀段即红，
# 不锁段数绝对值。编号允许同号多段（99 段族）与
# 跳号，只锁数值序不回退。
seg_list=$(for seg_f in verify_ios.d/[0-9]*-*.sh; do
  [ -f "$seg_f" ] || continue
  seg_n=${seg_f##*/}; seg_n=${seg_n%%-*}
  printf '%s\t%s\n' "$((10#$seg_n))" "$seg_f"
done | sort -t "$(printf '\t')" -k1,1n -k2,2 | cut -f2-)
seg_count=0
seg_prev=0
for seg_file in $seg_list; do
  seg_num=${seg_file##*/}
  seg_num=${seg_num%%-*}
  seg_num=$((10#$seg_num))
  if [ "$seg_num" -lt "$seg_prev" ]; then
    bad "verify_ios 分段数值序回退：$seg_file"
  fi
  seg_prev=$seg_num
  seg_count=$((seg_count + 1))
  . "$seg_file"
done
seg_total=$(printf '%s\n' verify_ios.d/*.sh | wc -l | tr -d ' ')
[ "$seg_count" -gt 0 ] || bad "verify_ios 分段目录为空"
[ "$seg_count" = "$seg_total" ] || bad "verify_ios 分段漏载：source $seg_count / 目录 $seg_total"

# ── 统一收口（2026-12-07 补）：此前仅 01/09 段内有
# 边界断点（红即 exit 1），11 段等后续段的 bad 只置
# fail、无人转退出码——11 段红会被 exit 0 掩盖（本轮
# 实证：产物两项红早退，把 [208]/[216]/[237] 的既有
if [ "$fail" = 0 ]; then
  echo "ALL PASS"
else
  echo "FAIL"
  exit 1
fi

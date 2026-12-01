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
EXPORT=MomentExport.swift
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
IPA=build/Moment-stage2.ipa
[ "${1:-}" = "--ipa" ] && IPA="$2"
fail=0
ok()   { echo "  ✓ $1"; }
bad()  { echo "  ✗ $1"; fail=1; }
has()  { grep -q -- "$1" "$2"; }
hasE() { grep -qE -- "$1" "$2"; }

echo "[1] 版本串三处一致"
v_sh=$(grep -o 'CFBundleShortVersionString</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
# 取值锚定 settings.version 标签之后首个数字 Text
# （AUD-C-06 改锚：旧法取全文件首个数字 Text、仅因
# 现行文件恰一处而偶合正确，属锁文本不锁机制）。
v_sw=$(awk '/settings\.version/{f=1} f' "$SETVIEWS" | grep -o 'Text("[0-9][0-9.]*")' | head -1 | sed 's/Text("//; s/")//')
b_sh=$(grep -o 'CFBundleVersion</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
if [ -n "$v_sh" ] && [ "$v_sh" = "$v_sw" ]; then
  ok "版本 $v_sh（脚本与设置页一致，build $b_sh）"
else
  bad "版本不一致：脚本=$v_sh 设置页=$v_sw"
fi

echo "[2] 工具链禁区零回潮（本工具链 + iOS 27.2.1 定案）"
# 只查代码行：整行注释里提及禁区词（交代口径）不算回潮。
# 派生面沿革：拆分 B11 后设置族迁 MomentSettings
# .swift，原对 $SRC 全文的去注释口径扩为 $SRC +
# $SETVIEWS 两文件拼接——段只是换了文件、内容恒
# 等，[2] 禁区与 W18-2 的计数口径不变。
# 拆分 B12 沿革：数据层段迁 MomentLibrary.swift
# 后同式扩为三文件拼接（段内禁区消费模式实测
# 含量恒零——frame366/wantsInitialFocus/Color
# (red:/linkBlueUI 等逐项为 0——扩面零计数影
# 响，禁区牙口不变）。
# 拆分 B13 沿革：编辑器视图族段迁 Moment-
# EditorView.swift 后同式扩为四文件拼接——
# 段只是换了文件、内容恒等，[2] 禁区与
# W18-2 的计数口径不变。
# 拆分 B14 沿革：编辑器模型层段迁 Moment-
# EditorModel.swift 后同式扩为五文件拼接
# （段内禁区消费模式实测含量恒零——Section/
# @State/PhotosPicker/VideoPlayer/frame366/
# Color(red:/linkBlueUI/launchMark( 等逐项
# 为 0——扩面零计数影响，禁区牙口不变）。
CODE=$( { grep -v '^[[:space:]]*//' "$SRC"; \
  grep -v '^[[:space:]]*//' "$SETVIEWS"; \
  grep -v '^[[:space:]]*//' "$LIBRARY"; \
  grep -v '^[[:space:]]*//' "$EVIEW"; \
  grep -v '^[[:space:]]*//' "$EMODEL"; \
  grep -v '^[[:space:]]*//' "$HOMEF"; \
  grep -v '^[[:space:]]*//' "$IMGV"; } )
if echo "$CODE" | grep -qE 'Section[[:space:]]*\(' \
   || echo "$CODE" | grep -qE '^[[:space:]]*Section[[:space:]]*\{'; then
  bad "出现 Section builder（构建即 trap 的定案禁区）"
else
  ok "无 Section builder"
fi
# @State 禁区改判（0.9.81 组版）：旧口径只扫
# $CODE 七文件拼接面——feat_recycle_bin 的新
# 文件 MomentRecycleBin.swift 不在面内、误用
# @State 漏过本机 verify，tree 冒烟构建段实
# 红（StateMacro 插件缺失 + 下游 self 不可变
# 连环红）。@State 模式全仓无合法非注释用例
# （定案口径 ObservableObject + @StateObject），
# 本条改全 app .swift 树扫描（注释行同 $CODE
# 口径先剥）；其余禁区（Section/PhotosPicker
# 等）的 $CODE 校准面不动（linkBlueUI 等合法
# 令牌在面外文件有用例、全扩面会误红）。
CODEALL=$( { for f in ./*.swift; do \
  grep -v '^[[:space:]]*//' "$f"; done; } )
if echo "$CODEALL" | grep -qE '@State[[:space:]]' \
   || echo "$CODEALL" | grep -qE '@State$'; then
  bad "出现 @State（宏插件缺失，须 ObservableObject）"
else
  ok "无 @State"
fi
if echo "$CODE" | grep -q 'PhotosPicker'; then
  bad "出现 PhotosPicker（本工具链不可见，须 PHPicker）"
else
  ok "无 PhotosPicker"
fi
if echo "$CODE" | grep -q 'VideoPlayer'; then
  bad "出现 SwiftUI VideoPlayer（不可见，须 AVPlayerViewController）"
else
  ok "无 SwiftUI VideoPlayer"
fi
# SDK 单点锁（2026-11-29 合并定案）：构建脚本只许引用
# iPhoneOS27.2.sdk（$HOME/ios-native 口径），27.1 与
# .ios-sdk 布局零残留；部署目标由 -target 钉住、
# 与 sysroot 版本无关，改指行为等价（钉值沿革：
# ios16.0 → ios17.0，2026-11-30 target 抬 17 裁定，
# 见下方部署目标锁）。
if grep -nE '27\.1|\.ios-sdk' smoke_ios.sh build-app2.sh \
     ../build-app.sh ../build-ipa.sh ../spike/build-spike.sh >/dev/null 2>&1; then
  bad "构建脚本仍引用 iPhoneOS27.1/.ios-sdk（SDK 单点 27.2 定案）"
else
  ok "构建脚本 SDK 单点 27.2（无 27.1/.ios-sdk 残留）"
fi
# 部署目标锁（2026-11-30 用户裁定 target 抬 17）：
# 构建面（与 SDK 单点锁同脚本集）ios16 钉值零残留
# （-target / MinimumOSVersion / accord 部署目标 /
# pack-ipa --min-os 四形态），且主构建与冒烟的
# -target 恒 ios17.0 在位。回潮任一 16 钉值即红。
# 形态走派生普查（python 直读五脚本），不增
# PD73 弱断言存量（PRES 帽 1408 不动）。
DTGT=$(python3 - <<'PYEOF'
import re
scripts = ["smoke_ios.sh", "build-app2.sh",
           "../build-app.sh", "../build-ipa.sh",
           "../spike/build-spike.sh"]
texts = {}
for p in scripts:
    try:
        texts[p] = open(p, encoding="utf-8").read()
    except OSError:
        texts[p] = ""
pin16 = re.compile(
    r"ios16|MinimumOSVersion</key><string>16"
    r"|minimum-deployment-target 16|min-os 16")
bad = [p for p, t in texts.items()
       if pin16.search(t)]
if bad:
    print("DTGT FAIL: 16 pins in " + ",".join(bad))
elif "arm64-apple-ios17.0" \
        not in texts["build-app2.sh"] \
        or "arm64-apple-ios17.0" \
        not in texts["smoke_ios.sh"]:
    print("DTGT FAIL: ios17.0 target missing")
else:
    print("DTGT OK")
PYEOF
)
if [ "$DTGT" = "DTGT OK" ]; then
  ok "构建脚本部署目标 17.0（16 钉值零残留）"
else
  bad "构建脚本部署目标非 17.0 或仍有 16 钉值残留（target 17 定案）：$DTGT"
fi

echo "[3] FFI 契约（Swift 调用面在 bindings 中齐备）"
BIND=../bindings/moment_ffi.swift
if [ -f "$BIND" ]; then
  for fn in listMemosJson upsertMemoJson removeMemo searchIdsJson \
            exportBackup importBackup validateBackup libraryHash \
            attachmentData attachmentIdsJson putAttachment attachmentNamesJson \
            avatarData setAvatar mdClassify mdIsBlockPreview mdParseJson renderMathml; do
    if has "$fn" "$BIND"; then ok "ffi $fn"; else bad "ffi 缺 $fn"; fi
  done
else
  bad "bindings 文件不存在：$BIND"
fi

echo "[4] 数据契约守卫（批 A/B 定案形态在位）"
# 沿革：拆分 B12 后包装形解析随 Library 迁
# MomentLibrary.swift，本腿改指 $LIBRARY
# （锁内容不变）。
if has 'quarantined' "$LIBRARY"; then ok "list 包装形解析在位"; else bad "Swift 侧未见包装形解析（quarantined）"; fi
if has 'list_memos_tolerant' ../../../crates/storage/src/lib.rs; then ok "storage 逐篇容错在位"; else bad "storage 缺 list_memos_tolerant"; fi
if has '"quarantined"' ../../../crates/ffi/src/lib.rs; then ok "ffi 包装形输出在位"; else bad "ffi 未输出包装形"; fi
# 沿革：拆分 B5 后 launchInProgress 哨兵表
# 随 LangStore.hasExistingState 迁
# MomentLang.swift，本腿改指 $LANGF（锁内
# 容不变：哨兵键在位）。
if has 'launchInProgress' "$LANGF"; then ok "启动守卫在位"; else bad "启动守卫缺失"; fi
# 沿革：拆分 B12 后冷启 SMOKE 行随 Library
# 迁 MomentLibrary.swift，本腿改指 $LIBRARY。
if has 'SMOKE' "$LIBRARY"; then ok "冷启 SMOKE 行在位"; else bad "冷启 SMOKE 行缺失（真机冒烟证据链断）"; fi
# 沿革：拆分 B12 后清单查名接线随 Library 迁
# MomentLibrary.swift，本腿改指 $LIBRARY。
if has 'attachmentNamesJson' "$LIBRARY"; then ok "清单查名接线在位（图片页标题真值源）"; else bad "Swift 侧未接 attachmentNamesJson（图片页标题将回退「图片」）"; fi
if grep -q 'let panelH: CGFloat = 320' "$SRC" "$EVIEW"; then bad "斜杠面板 320 写死估高回潮（#52 实测高定位被回退）"; else ok "斜杠面板无写死估高（实测高定位在位）"; fi
# 沿革：拆分 B13 后 slashEstimateH/slashPanelH
# 随 EditorView 迁 MomentEditorView.swift，
# 两腿改指 $EVIEW（锁内容不变）；320 写死负
# 腿同行折入两文件同查。
if has 'slashEstimateH' "$EVIEW" && has 'slashPanelH' "$EVIEW"; then ok "斜杠实测高状态 + 首帧估高在位"; else bad "斜杠实测高机制缺失（#52）"; fi
# 截断锚定 ImagePageView 段内的真实截断式（AUD-D-02
# 改锚：旧法全文件 grep 'prefix(12)' 恒命中 UUID 等
# 九处无关用例、断言恒真）。段界至 @main（开
# 屏状态机迁出主文件后改锚，fix_splash_flash_
# sequence）。沿革：上帝文件拆分 B3 后
# ImagePageView 迁 MomentImagePage.swift，
# 取段改指 $IPAGE（段居新文件尾、@main
# 锚无对、抽至文件尾即全段）。
IMGPG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if echo "$IMGPG" | grep -qF 'String(n.prefix(12))' && echo "$IMGPG" | grep -qF '+ "…"'; then ok "图片页标题 12 字截断在位"; else bad "图片页标题截断缺失（用户定 12 字 + …）"; fi
# G7 沿革：拆分 B4 后 logOnce/logErrorOnce 随
# DiagLog 迁 MomentDiag.swift，取源改指 $DIAG。
if has 'func logOnce' "$DIAG" && has 'func logErrorOnce' "$DIAG"; then ok "Diag 去重原语在位（G7）"; else bad "Diag logOnce/logErrorOnce 缺失（G7）"; fi
# G8 沿革：拆分 B4 后 ErrBadgeOverlay 定义迁
# MomentDiag.swift、应用根实例化仍在 $SRC——
# 定义改指 $DIAG、实例化留 $SRC（锁内容不变）。
if has 'struct ErrBadgeOverlay' "$DIAG" && has 'ErrBadgeOverlay()' "$SRC"; then ok "错误徽章已上提应用根（G8）"; else bad "错误徽章未上提（G8）"; fi
# errBadgeLayer 负腿沿革：拆分 B13 后
# EditorView 随编辑器视图族迁 $EVIEW，零残
# 留腿同行折入两文件同查（锁内容不变）。
if grep -q 'errBadgeLayer' "$SRC" "$EVIEW"; then bad "EditorView 旧徽章层回潮（与根层双份呈现）"; else ok "EditorView 无旧徽章层（单份呈现）"; fi

echo "[5] ipa 产物"
if [ -f "$IPA" ]; then
  sz=$(stat -c%s "$IPA")
  if [ "$sz" -gt 3000000 ]; then ok "ipa 大小 $sz"; else bad "ipa 过小 $sz"; fi
  if [ "$IPA" -nt "$SRC" ]; then ok "ipa 新于源码"; else bad "ipa 陈旧（早于 MomentApp.swift，先重新构建）"; fi
  if unzip -l "$IPA" | grep -q 'Payload/Moment.app/weather-keys.json'; then
    ok "天气 key 已注入 bundle"
  else
    bad "ipa 内缺 weather-keys.json（天气将无默认 key）"
  fi
  if unzip -l "$IPA" | grep -q 'Payload/Moment.app/Moment'; then
    ok "可执行在位"
  else
    bad "ipa 内缺可执行"
  fi
else
  bad "ipa 不存在：$IPA"
fi

echo "[6] UniFFI checksum 契约（bindings 期望 == ffi 断言表）"
FFI_RS=../../../crates/ffi/src/lib.rs
b_vals=$(grep -o '!= [0-9]*)' ../bindings/moment_ffi.swift | grep -o '[0-9]*' | sort -n)
t_vals=$(grep -o 'checksum_[a-z0-9_]*(), [0-9]*)' "$FFI_RS" | awk -F', ' '{print $NF}' | tr -d ')' | sort -n)
if [ -n "$b_vals" ] && [ "$b_vals" = "$t_vals" ]; then
  ok "23 项 checksum 双向一致（改导出面未重生 bindings 会在此红）"
else
  bad "checksum 不一致：bindings 与 ffi 契约测试表对不上"
fi

echo "[7] 几何前提断言（数字依赖的结构前提，改一漏一即红）"
# 标题胶囊横排不溢出的前提组：坞上限 W−124/W−204 只在
# 页眉两段 Spacer 紧贴（minLength 0）时成立——0.9.35 长
# 标题溢出定因即此账漏算。两处 Spacer 与公式必须同在。
# 取段沿革：拆分 B13 后 EditorHeaderView 随
# 编辑器视图族迁 MomentEditorView.swift（段
# 居新文件尾、其后无同级 struct），取段改指
# $EVIEW、hend 无后继时以文件尾兜底（锁内容
# 不变：Spacer 计数与胶囊公式口径恒等）。
hstart=$(grep -n '^struct EditorHeaderView' "$EVIEW" | cut -d: -f1)
hend=$(awk -v s="$hstart" 'NR > s && /^struct [A-Z]/ { print NR; exit }' "$EVIEW")
[ -z "$hend" ] && hend=$(wc -l < "$EVIEW")
HDR=$(sed -n "${hstart},${hend}p" "$EVIEW" | grep -v '^[[:space:]]*//')
# 计数域收窄到标题行段（struct 起 → 胶囊上限公式行）：
# J1 反链行（同 struct 段内）自带一枚尾随 Spacer，
# 与页眉前提无关；整段计数会误红（探针随结构复审，
# 2026-11-27 tree 冒烟实证）。
hend2=$(awk -v s="$hstart" 'NR > s && /headerW - 124/ { print NR; exit }' "$EVIEW")
HDR2=$(sed -n "${hstart},${hend2}p" "$EVIEW" | grep -v '^[[:space:]]*//')
n_sp0=$(echo "$HDR2" | grep -c 'Spacer(minLength: 0)')
if [ "$n_sp0" = 2 ] && echo "$HDR" | grep -q 'headerW - 124'; then
  ok "页眉 Spacer 紧贴 ×2 + 胶囊上限坞口径（横排不溢出前提组）"
else
  bad "页眉紧贴 Spacer=$n_sp0（应 2）或胶囊上限公式不在——横排溢出前提已坏"
fi
# 段距整组前提：栏 spacing 与拖拽让位 gap 必须同值
# （0.9.33 段距重算的结构账：改栏距必同步改 gap）。
# 沿革：拆分 B10 后 inset 腿随 EditorTextView
# 迁 MomentEditorText.swift，改指 $ETEXT（锁
# 内容不变）。
# 沿革：拆分 B13 后栏 spacing 与让位 gap 两腿
# 随 EditorView 迁 MomentEditorView.swift，
# 改指 $EVIEW（锁内容不变；EditorModel 内同
# 名字面非本前提组成员）。
if has 'let gap: CGFloat = 6' "$EVIEW" \
   && has 'VStack(alignment: .leading, spacing: 6)' "$EVIEW" \
   && has 'top: 2, left: 0, bottom: 2' "$ETEXT"; then
  ok "段距合成前提组（栏 spacing 6 == 拖拽 gap 6、文本 inset 2）"
else
  bad "段距前提组缺项：栏 spacing / 拖拽 gap / UITextView inset 三者须同改"
fi
# gallery 瓦高前提：图瓦与空瓦同高 366（0.9.33 #33/#34）；
# 2026-11-28 fix_native_gallery_batch 曾增补有图态添加瓦
# 同高入册（3 处），同日 fix_gallery_skeleton_spawn 随
# 瓦形追加入口退役回 2 处（图瓦 + 空瓦源行）。
# 沿革（拆分 B9）：两源行随 GalleryBlockView 迁
# MomentBlockViews.swift，计数改判 $CODE 派生面 +
# $BVIEWS 合计恒 2（两源行皆代码行、原样计数等
# 价；锁内容不变）。
n_g366=$(( $(echo "$CODE" | grep -c 'frame(height: 366)') + $(grep -c 'frame(height: 366)' "$BVIEWS") ))
if [ "$n_g366" = 2 ]; then
  ok "gallery 图瓦/空瓦同高 366"
else
  bad "gallery 366 高出现 $n_g366 处（应 2：图瓦 + 空瓦）"
fi
# 图片页判定前提：小/大图判定用可用高，与呈现
# 同高（0.9.35 排查修复的同源口径）；让位数值
# 随 L-4 对齐 Web（顶 126 + 底 40 + safe）后本
# 条同步改判——同源性不变、只换数值。
# 沿革：拆分 B3 后本式随 ImagePageView 迁
# MomentImagePage.swift，改指 $IPAGE。
if has 'geo.size.height - 126' "$IPAGE"; then
  ok "图片页判定用可用高（全屏 − 126 − 40 − safe）"
else
  bad "图片页判定高口径不在（边界图会走错分支被裁）"
fi
# 拖拽仲裁回潮哨（2026-11-26 真机「拖不了」定因）：
# 按压引擎段内禁止再出现 require(toFail ——该关系
# 使长按等 pan 判失败、拾起永不触发；拾起锁滚动
# isScrollEnabled = false 必须在位。取段来源随
# 0.9.47 拆分改指 MomentDrag.swift（DragPressEngine
# 全文，注释行除外）；机制前提的完整锁在 [14]。
INST=$(grep -v '^[[:space:]]*//' "$DRAG")
if echo "$INST" | grep -q "require(toFail"; then
  bad "拖拽仲裁回潮：引擎内出现 require(toFail（拾起永不触发）"
else
  ok "拖拽仲裁无 require(toFail 回潮"
fi
if echo "$INST" | grep -q "isScrollEnabled = false"; then
  ok "拾起锁滚动在位"
else
  bad "拾起锁滚动缺失（跟指时内容会被 pan 带走）"
fi
# 拾起呈现前提组（Web 规格：LIFT_INSET 4 等距框 +
# liftScaleFor 双轴公式）：LiftFrame 的外扩与缩放
# 公式 (dim - 8) 必须同在。外扩量 0.9.52 起走
# Radius.liftInset 派生（原字面 padding(-4)），前
# 提不变、断言随单源口径同步（fix_card_radius.md）。
# 沿革：拆分 B7 后 LiftFrame 本体随令牌与玻璃
# 族迁 MomentTokens.swift，前两腿改指 $TOKENS
# （锁内容不变；缩放公式腿仍在 $SRC）。
# 沿革：拆分 B13 后缩放公式腿随 EditorView
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has 'struct LiftFrame' "$TOKENS" && has 'padding(-Radius.liftInset)' "$TOKENS" \
   && has '(dim - 8) / dim' "$EVIEW"; then
  ok "拾起框 + 双轴缩放公式前提组在位"
else
  bad "拾起框/双轴缩放前提缺失（LiftFrame、padding(-Radius.liftInset)、(dim - 8) / dim 须同在）"
fi

echo "[8] 资源断言（图标/开屏：Assets.car 路线）"
AST="assets"
ISRC="icon-src"
if [ -f "$ISRC/moment.icon/icon.json" ] \
   && [ -f "$ISRC/Assets.xcassets/LaunchBackground.colorset/Contents.json" ]; then
  ok "car 真源在位（moment.icon + LaunchBackground colorset）"
else
  bad "car 真源缺失（icon-src/moment.icon 或 colorset）"
fi
if [ -f "$AST/native-splash/MomentSplash-light-vector.json" ] \
   && [ -f "$AST/native-splash/MomentSplash-dark-vector.json" ]; then
  ok "开屏矢量资源（深/浅）在位"
else
  bad "开屏矢量资源缺失（native-splash 两份 json）"
fi
APPB="build/Moment.app"
for f in Assets.car MomentSplash-light-vector.json \
         MomentSplash-dark-vector.json; do
  if [ -f "$APPB/$f" ]; then
    ok "产物含 $f"
  else
    bad "产物缺 $f（先重新构建）"
  fi
done
# 散落 AppIcon*.png 入包 = 系统按普通 PNG 图标处理、
# 不读 car（技能 package.md），必须零残留。
if ls "$APPB"/AppIcon*.png >/dev/null 2>&1; then
  bad "产物含散落 AppIcon*.png（会遮蔽 Assets.car）"
else
  ok "产物无散落 AppIcon*.png（car 不被遮蔽）"
fi
# car 内容：accord 在位时 inspect 核对三外观 +
# LaunchBackground 的 Color（colorset）rendition。
ACCORD_BIN="$HOME/ios-native/bin/accord"
if [ -x "$ACCORD_BIN" ] && [ -f "$APPB/Assets.car" ]; then
  INSPECT="$("$ACCORD_BIN" inspect "$APPB/Assets.car" 2>/dev/null)"
  if echo "$INSPECT" | grep -q 'Color.*"LaunchBackground"' \
     && echo "$INSPECT" | grep -q "UIAppearanceDark" \
     && echo "$INSPECT" | grep -q "ISAppearanceTintable"; then
    ok "car 内容：LaunchBackground colorset + 图标深色/着色外观齐"
  else
    bad "car 内容不全（colorset 或图标外观缺失）"
  fi
fi
# 状态栏声明口径（fix_statusbar_sampling 改判）：
# UIStatusBarStyle 保留 LightContent 只作开屏帧，
# 字色决定权已翻 UIViewControllerBasedStatusBar
# Appearance=true 交承载链采样决定（[53]）；旧
# [8] 只锁 LightContent 字符串存在、与「声明恒
# 白」旧口径绑定，本批起改锁两键形态、<false/>
# 回潮即红。
if grep -q "CFBundleIconName" "build-app2.sh" \
   && grep -q "UIColorName" "build-app2.sh" \
   && grep -q "UIStatusBarStyleLightContent" "build-app2.sh" \
   && grep -q "UIViewControllerBasedStatusBarAppearance</key><true/>" "build-app2.sh" \
   && ! grep -q "UIViewControllerBasedStatusBarAppearance</key><false/>" "build-app2.sh" \
   && grep -q "accord" "build-app2.sh"; then
  ok "Info.plist 图标/开屏/状态栏声明在构建脚本内（开屏帧 LightContent + VC 化已翻 true）"
else
  bad "构建脚本缺 CFBundleIconName/UIColorName/状态栏/accord 任一项（或 VC 化未翻、<false/> 回潮）"
fi
# 开屏解码面锁（AUD-E-01 升级，原 [8] 只验资
# 源在位）：构建期以 python3 实解码两份矢量
# JSON，字段集与 NativeSplashVectorResource
# 的 Decodable 结构逐项对齐——background 与
# logo.gradient 的 start/end 长度 ≥2、stops
# ≥1、logo.basePath 与 tagline.d 非空；资源
# 形态坏在构建期即红，不留到设备端才暴露。
E01D=$(mktemp -d)
cat > "$E01D/splash_check.py" <<'PYEOF'
import json, sys
ok = True
for theme in ("light", "dark"):
    try:
        d = json.load(open(
            "assets/native-splash/"
            f"MomentSplash-{theme}-vector.json"))
        for g in (d["background"],
                  d["logo"]["gradient"]):
            ok = ok and len(g["start"]) >= 2
            ok = ok and len(g["end"]) >= 2
            ok = ok and len(g["stops"]) >= 1
        ok = ok and len(d["logo"]["basePath"]) > 0
        ok = ok and len(d["tagline"]["d"]) > 0
    except Exception:
        ok = False
sys.exit(0 if ok else 1)
PYEOF
if python3 "$E01D/splash_check.py"; then
  ok "开屏矢量解码面（两主题字段集与 Decodable 结构对齐）"
else
  bad "开屏矢量解码面漂移（字段长度/非空不满足 Decodable 契约）"
fi
# 开屏降级面源码锁（AUD-E-01）：load 体内陷
# 阱退出（fatalError）零命中、降级 Diag 行在
# 位；渐变下标守卫（start/end 计数 + stops
# 空回退）与单色 init 在位——解码失败走降级
# 呈现、永不 trap。
SPL8=$(awk '/private static func load\(theme: String\)/,/private static func degraded/' "$SRC")
if [ "$(echo "$SPL8" | grep -c 'fatalError')" = 0 ] \
   && has 'SPLASH artwork decode failed theme=' "$SRC" \
   && has 'resource.start.count >= 2' "$SRC" \
   && has 'resource.end.count >= 2' "$SRC" \
   && has 'resource.stops.isEmpty' "$SRC" \
   && has 'init(solid color: Color)' "$SRC"; then
  ok "开屏降级面（load 零陷阱 + Diag 行 + 渐变守卫/单色 init）"
else
  bad "开屏降级面漂移（陷阱回潮或守卫/降级件缺失）"
fi

echo "[9] 语言包完整性（原生 i18n I1–I3，立项 plan_native_i18n.md）"
LANGDIR=../../web/lang
# 五语键集合一致：真源自身的常驻门，任一包缺键即红
# （补键纪律：新键五语齐全才许引用）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
sets = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        sets.append(set(json.load(f)))
sys.exit(0 if all(s == sets[0] for s in sets) else 1)
PYEOF
then
  ok "五语键集合一致（Web 真源）"
else
  bad "五语键集合不一致（补键须五语齐全）"
fi
# 键数绝对数锁已退役（补丁债偿还批三改判，
# audit_patch_debt C-7）：旧式锁死 464 并以逐
# 批人肉流水账注释维护期望（307 起累加至
# 464，沿革全文见 git 历史）——键集恒等才是
# 机制，绝对数账错一位即误红、或为过门改数。
# 完整性改由集合口径四道守恒：上条五语键集
# 合恒等（新增键五语齐全的集合差）、下条
# Swift 引用键五语齐全（引用 ⊆ 包）、i18n
# 深检 7b 僵尸键反向扫描（包 ⊆ 引用 ∪ 动态
# 认领）、7c 豁免登记棘轮（实算集 == 登记
# 集）。负对照三组见 repay_patch_debt_3.md。
# 产物含五包且与 Web 源 md5 一致（单一真源对账；
# APPB 沿 [8] 的 build/Moment.app）。
langok=1
for c in zh-CN zh-TW en-US ja-JP ko-KR; do
  if [ ! -f "$APPB/lang/$c.json" ]; then langok=0; break; fi
  m1=$(md5sum "$LANGDIR/$c.json" | cut -d' ' -f1)
  m2=$(md5sum "$APPB/lang/$c.json" | cut -d' ' -f1)
  if [ "$m1" != "$m2" ]; then langok=0; break; fi
done
if [ "$langok" = 1 ]; then
  ok "产物五包在位且与 Web 源 md5 一致"
else
  bad "产物语言包缺失或与 Web 源不一致（先重新构建）"
fi
# Swift 引用键五语齐全：提取 Lang.t / Lang.tf 键名
# （含跨行调用），逐个断言五包都在。
# 沿革：拆分 B14 后 EditorModel 段（含
# errbadge.pdf_failed/imgpage.untitled/
# slash.recent 三个段独占 Lang 键）迁
# MomentEditorModel.swift，本 python 增收
# $EMODEL 为第四入参拼接（键集口径不变）。
if python3 - "$LANGDIR" "$SRC" "$EMODEL" <<'PYEOF'
import json, re, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs.append(json.load(f))
src = open(sys.argv[2], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read()
keys = set(re.findall(
    r'Lang\.tf?\(\s*"([a-z0-9_.]+)"', src))
missing = [k for k in sorted(keys)
           if any(k not in p for p in packs)]
if missing:
    print("  missing keys:", ", ".join(missing))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "Swift 引用键五语齐全"
else
  bad "Swift 引用键有缺（见上 missing keys 行）"
fi
# 语言页接通：点选/跟随系统 apply 与 LANG 打点在位、
# 旧硬编码行数组零残留、设置行 meta 不再写死。
# 段尾锚沿革：拆分 B3 后 ImagePageView 迁出
# MomentImagePage.swift，语言页后即 @main，
# 段尾锚改 @main（段内容不变）。
# 打点腿沿革：拆分 B5 后 LANG 三打点随
# LangStore 迁 MomentLang.swift，三腿改指
# $LANGF（锁内容不变：打点本体在位）。
# 取段沿革：拆分 B11 后 LanguageView 随设置
# 族迁 MomentSettings.swift，LV 改指
# $SETVIEWS；新文件内无 @main，awk 抽至文件
# 尾即本段（段内容不变）。
LV=$(awk '/^struct LanguageView/,/^@main/' "$SETVIEWS")
if echo "$LV" | grep -q 'applyFollowSystem' \
   && echo "$LV" | grep -q 'langStore.apply(code)' \
   && has 'LANG applied' "$LANGF" \
   && has 'LANG follow-system' "$LANGF" \
   && has 'LANG init' "$LANGF"; then
  ok "语言页已接通 LangStore（点选切换 + LANG 打点）"
else
  bad "语言页未接通（apply/applyFollowSystem/LANG 打点缺）"
fi
if echo "$LV" | grep -q '使用中", true'; then
  bad "语言页旧硬编码行数组残留"
else
  ok "语言页无旧硬编码行数组"
fi
# 负腿沿革：拆分 B11 后设置行随段迁出，负腿
# 扩查 $SRC + $SETVIEWS 两文件（只查 $SRC 会
# 在段内回潮时假绿）。
if grep -q 'meta: "简体中文"' "$SRC" "$SETVIEWS"; then
  bad "设置页语言行 meta 仍写死「简体中文」"
else
  ok "设置页语言行 meta 已随 store 解析"
fi
if grep -q 'web/lang' "$SH" \
   && grep -q 'lang packs injected' "$SH"; then
  ok "构建脚本含语言包拷入段（Web 源 → .app/lang）"
else
  bad "构建脚本缺语言包拷入段"
fi
# I3：Fmt 日期词去硬编码 + 首页范围 CJK 残留白名单。
# 白名单逐条列清（仅此一条，不得为过断言增补）：
#   W1 "场景·首页"（ListView 1 处）：启动守卫的场景
#      哨兵标识，写入 UserDefaults 与既有值跨版本对
#      读、inspectPreviousLaunch 以 hasPrefix("场景")
#      判定，属 Diag/状态载荷——立项 §3「Diag 不本地
#      化」，不换键。
# 其余范围（Fmt / ErrBadgeOverlay / MemoItem 扩展 /
# ListView 其余）出现 CJK 单行字符串字面量即红；
# Library 只对 notice 赋值与 addError/addWarn 调用点
# 设门，并对已退役的 UI 原文（徽章消息 10 条 +
# notice 5 条 + lastExportError「库未打开」）做零残
# 留断言——Library 其余 CJK 字面量是 Diag 日志行、
# 启动步骤标识、timing 读数（仅 Diag 页库状态呈现）、
# 种子示例内容与导出文件名（数据面），按立项口径
# 不本地化、不在本断言范围。
# 沿革：拆分 B4 后 Fmt/ErrBadge 两段随诊断族迁
# MomentDiag.swift，本 python 增收 $DIAG 为第
# 二入参、两段改自 dlines 取段（锁内容不变）。
# 沿革：拆分 B12 后 Library 段随数据层迁
# MomentLibrary.swift，本 python 增收
# $LIBRARY 为第三入参、Library 块改自
# liblines 取段（锁内容不变；MemoItem 扩展
# 与 ListView 两段仍在 $SRC 不动）。
if python3 - "$SRC" "$DIAG" "$LIBRARY" "$HOMEF" <<'PYEOF'
import re, sys
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
dlines = open(sys.argv[2], encoding="utf-8").read().splitlines()
liblines = open(sys.argv[3], encoding="utf-8").read().splitlines()
hlines = open(sys.argv[4], encoding="utf-8").read().splitlines()
cjk = re.compile(r'[一-鿿]')
strlit = re.compile(r'"((?:[^"\\]|\\.)*)"')

def block(start_pat, end_pat, ls=None):
    if ls is None:
        ls = lines
    a = next(i for i, l in enumerate(ls)
             if re.search(start_pat, l))
    b = next(i for i, l in enumerate(ls)
             if i > a and re.search(end_pat, l))
    return a, b

def lits(a, b, ls=None):
    if ls is None:
        ls = lines
    out = []
    for i in range(a, b):
        for m in strlit.finditer(ls[i]):
            if cjk.search(m.group(1)):
                out.append((i + 1, m.group(1)))
    return out

bad = []
a, b = block(r'^enum Fmt', r'^// ── 诊断日志管线',
             dlines)
bad += [("Fmt", ln, s) for ln, s in lits(a, b, dlines)]
fmt_src = "\n".join(dlines[a:b])
for probe in ['"group.today"', '"group.yesterday"',
              '"time.am"', '"backup.never"',
              'LangStore.shared.code']:
    if probe not in fmt_src:
        bad.append(("Fmt-missing", 0, probe))
a, b = block(r'^struct ErrBadgeOverlay',
             r'^final class DiagLog', dlines)
bad += [("ErrBadge", ln, s) for ln, s in lits(a, b, dlines)]
if 'langStore: LangStore' not in "\n".join(dlines[a:b]):
    bad.append(("ErrBadge", 0, "no langStore"))
a, b = block(r'^extension MemoItem', r'^// ── 恐龙线稿',
             hlines)
bad += [("MemoItem", ln, s) for ln, s in lits(a, b, hlines)]
# 段尾锚沿革：拆分 B11 后「子页骨架」节随设
# 置族迁出，ListView 段尾锚改 @main。
a = next(i for i, l in enumerate(hlines)
         if re.search(r'^struct ListView', l))
b = len(hlines)
for ln, s in lits(a, b, hlines):
    if s != "场景·首页":
        bad.append(("ListView", ln, s))
if 'langStore: LangStore' not in "\n".join(hlines[a:b]):
    bad.append(("ListView", 0, "no langStore"))
a = next(i for i, l in enumerate(liblines)
         if re.search(r'^final class Library', l))
b = next(i for i, l in enumerate(liblines)
         if i > a and l == "}")
for i in range(a, b):
    if re.search(r'(addError|addWarn)\(\s*"', liblines[i]) \
            or re.search(r'notice\s*=\s*"', liblines[i]):
        if cjk.search(liblines[i]):
            bad.append(("Library", i + 1,
                        liblines[i].strip()))
RETIRED = {"打开数据库失败", "导出备份失败",
           "导入备份失败", "附件保存失败",
           "附件保存失败：数据库未打开", "搜索失败",
           "删除失败", "保存失败：内容序列化出错",
           "保存失败：数据库未打开",
           "保存失败：写入数据库出错", "库未打开"}
PHRASES = ["应用连续", "篇备忘数据损坏",
           "这篇备忘暂时无法写入", "编辑只保留"]
for ln, s in lits(a, b, liblines):
    if s in RETIRED or any(p in s for p in PHRASES):
        bad.append(("Library-retired", ln, s))
if bad:
    for tag, ln, s in bad:
        print(f"  residual {tag} @{ln}: {s}")
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "Fmt 日期词已换键 + 首页范围 CJK 残留合白名单（仅 W1 场景哨兵）"
else
  bad "Fmt/首页范围有 CJK 残留或键引用缺失（见上 residual 行）"
fi
# i18n 收尾批（T-1..T-4）：图片页回退/失败文案
# 换键、ImagePageView 观察接线、followSystem 的
# locale 变更重解析锚。
# T-1 基数改判（fix_image_tap_regression 沿革）：
# 回退字面原三处（图块/gallery/图文三入口各拼
# ?? Lang.t 兜底）已随图片页路由收口单点归一为
# 单点本体恰 1 处——不变量（回退恒走键、硬编码
# 兜底零残留）不变，计数随机制收口改判 3→1。
# 沿革：拆分 B14 后路由单点本体随 Editor-
# Model 迁 MomentEditorModel.swift，正腿改
# 指 $EMODEL；负腿（硬编码兜底零残留）扩
# 查 $SRC + $EMODEL 两文件（只查 $SRC 会在
# 段内回潮时假绿）。
if [ "$(grep -c 'Lang\.t("imgpage\.untitled")' "$EMODEL")" = 1 ] \
   && ! grep -q '?? "图片"' "$SRC" "$EMODEL"; then
  ok "T-1 图片页回退文案单点引 imgpage.untitled（?? \"图片\" 零残留）"
else
  bad "T-1 图片页回退文案未全换键（imgpage.untitled 引用须恰 1 处（路由单点）、?? \"图片\" 须归零）"
fi
# T-2 沿革：拆分 B3 后 ImagePageView 迁
# MomentImagePage.swift——引键腿改指
# $IPAGE，硬编码零残留腿扩至两文件同查
# （锁内容不变：失败文案恒走语言键）。
if grep -q 'Text("图片加载失败")' "$SRC" || grep -q 'Text("图片加载失败")' "$IPAGE"; then
  bad "T-2 图片加载失败文案仍硬编码"
elif grep -q 'Lang\.t("imgpage\.load_failed")' "$IPAGE"; then
  ok "T-2 图片加载失败已引 imgpage.load_failed（硬编码零残留）"
else
  bad "T-2 imgpage.load_failed 引用缺失"
fi
IPVSEG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if echo "$IPVSEG" | grep -q '@EnvironmentObject private var langStore: LangStore'; then
  ok "T-3 ImagePageView 已声明 langStore 观察（切语言即时刷新）"
else
  bad "T-3 ImagePageView 缺 langStore 观察声明"
fi
# 沿革：拆分 B5 后 LangStore + Lang 迁
# MomentLang.swift，LANGSEG 取段改指
# $LANGF（段内容不变）。
LANGSEG=$(awk '/^final class LangStore/,/^enum Lang/' "$LANGF")
if echo "$LANGSEG" | grep -q 'currentLocaleDidChangeNotification' \
   && echo "$LANGSEG" | grep -q 'self.followSystem'; then
  ok "T-4 LangStore 已监听 locale 变更（仅 followSystem 重解析）"
else
  bad "T-4 LangStore locale 变更监听缺失"
fi
# i18n 深检（2026-11-27 移植批，与 Web
# verify_rustweb.sh 第 7 节共源）：占位符跨包齐平
# （7a）+ 僵尸键反向扫描（7b）两道硬门禁 + 疑似
# 漏译警告（7c，不判红）。实现单源在
# scripts/i18n_deep_check.py，两脚本共读、禁止在
# 本文件再嵌副本——bridge.pair_expired 曾从原生
# 无此门滑过、被 Web CI 抓到，本组补齐后原生组版
# 即可自查。共源输出逐行透传（文案与 Web 侧同
# 式），再按结论行登记 ok/bad；脚本异常（无结论
# 行）按 fail-closed 判红。
DEEPOUT=$(python3 ../../../../scripts/i18n_deep_check.py \
  "$PWD/../../web" "$PWD/../../../.." 2>&1)
DEEPCODE=$?
echo "$DEEPOUT" | sed 's/^/  /'
if echo "$DEEPOUT" | grep -q '^✓ 占位符跨包一致'; then
  ok "占位符跨包一致（i18n 深检 7a，与 Web 共源）"
elif echo "$DEEPOUT" | grep -q '^✗ 占位符不一致'; then
  bad "占位符跨包不一致（见上 ✗ 行，i18n 深检 7a）"
else
  bad "i18n 深检 7a 未得出结论（脚本异常，退出码 $DEEPCODE）"
fi
if echo "$DEEPOUT" | grep -q '^✓ 僵尸键扫描'; then
  ok "僵尸键扫描零僵尸（i18n 深检 7b，与 Web 共源）"
elif echo "$DEEPOUT" | grep -q '^✗ 僵尸键：'; then
  bad "存在僵尸键（见上 ✗ 行，删键或补引用；i18n 深检 7b）"
else
  bad "i18n 深检 7b 未得出结论（脚本异常，退出码 $DEEPCODE）"
fi
# I5：7c 豁免登记棘轮——与 zh-CN 同值且含汉字的键
# 须逐键定性登记于 scripts/i18n_7c_exemptions.txt
# （繁简同形 / 日汉同形词两类，真漏译为零，定性表
# 见 impl_i18n_i4i5.md）；实算集与登记集恒等，新增
# 同值未登记或登记失效（译文已改而登记未销）皆红。
if python3 - "$LANGDIR" ../../../../scripts/i18n_7c_exemptions.txt <<'PYEOF'
import json, re, sys
codes = ["zh-TW", "ja-JP", "en-US", "ko-KR"]
packs = {}
for c in ["zh-CN"] + codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs[c] = json.load(f)
base = packs["zh-CN"]
HAN = re.compile(r"[一-鿿]")
computed = set()
for c in codes:
    for k in base:
        if packs[c].get(k) == base[k] \
                and HAN.search(base[k] or ""):
            computed.add(f"{c}:{k}")
registered = set()
for line in open(sys.argv[2], encoding="utf-8"):
    line = line.strip()
    if line and not line.startswith("#"):
        registered.add(line)
if computed != registered:
    print("  7c 未登记同值:",
          ", ".join(sorted(computed - registered)))
    print("  7c 登记失效:",
          ", ".join(sorted(registered - computed)))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "7c 同值含汉字键全部登记豁免（棘轮：实算集 == 登记集）"
else
  bad "7c 豁免登记与实算不一致（见上两行，定性后登记或改译）"
fi
# I4：斜杠表换键锁——24 项 titleLangKey/subLangKey
# 存键 + 计算属性解析面在位（与 Web 存键同构）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SLSEG=$(awk '/^enum SlashCmds/,/^    \]$/' "$EMODEL")
if [ "$(echo "$SLSEG" | grep -c 'titleLangKey: "slash\.')" = 24 ] \
   && [ "$(echo "$SLSEG" | grep -c 'subLangKey: "slash\.')" = 24 ] \
   && has 'var title: String { Lang.t(titleLangKey) }' "$EMODEL" \
   && has 'var sub: String { Lang.t(subLangKey) }' "$EMODEL"; then
  ok "I4 斜杠表 24 项已存键（titleLangKey/subLangKey + Lang.t 解析面）"
else
  bad "I4 斜杠表换键不全（24 组键字段与解析面须齐备）"
fi
# AUD-C-04：EditorView 头部须有 LangStore 观察声明
# （编辑器整树含斜杠面板随语言重演算）。
# 取段沿革：拆分 B13 后 EditorView 迁
# $EVIEW，行号取段改指新文件（相对差口径不变）。
EVSTART=$(grep -n '^struct EditorView' "$EVIEW" | cut -d: -f1)
EVLANG=$(awk -v s="$EVSTART" 'NR>=s && /@EnvironmentObject private var langStore: LangStore/{print NR; exit}' "$EVIEW")
if [ -n "$EVLANG" ] && [ $((EVLANG - EVSTART)) -lt 60 ]; then
  ok "AUD-C-04 EditorView 已声明 langStore 观察（头部 60 行内）"
else
  bad "AUD-C-04 EditorView 缺 langStore 观察声明"
fi
# I4/I5 扫尾零残留：本批换键的旧硬编码原文逐条归零
# （任一回潮即红）。
sweep=0
for pat in 'Text("未找到匹配命令")' '.alert("编辑链接"' \
  '.confirmationDialog("头像"' '.confirmationDialog("添加附件"' \
  'title: "删除块"' 'Text("PDF 将生成文件，可通过分享存储或打印。")' \
  'addError("PDF 导出失败")' 'Text("附件（无文件）")' \
  '.navigationTitle("图文文本")' '.accessibilityLabel("完成")' \
  '"\(editor.item.ago) · 共'; do
  if grep -qF "$pat" "$SRC"; then
    echo "  sweep residual: $pat"
    sweep=1
  fi
done
if grep -qF 'string: "无标题"' TitleTextField.swift; then
  echo "  sweep residual: TitleTextField string: \"无标题\""
  sweep=1
fi
if [ "$sweep" = 0 ]; then
  ok "I4/I5 扫尾旧硬编码原文零残留（12 锚）"
else
  bad "I4/I5 扫尾有旧原文残留（见上 sweep residual 行）"
fi
# I5：CJK 全量门转正（AUD-C-05）——全 App *.swift 的
# CJK 字符串字面量逐个归类：未归类即红。归类规则
# （与立项 §3 口径一致，逐类登记、不得为过断言增补）：
#  文件级豁免：桥自检夹具/场景（证据面）、启动步名、
#    运维步名（标识面）四文件；
#  DiagLog.shared.log/logOnce 调用括号域内 = Diag
#    载荷；failNote: 实参同（ImageLoader 失败注记）；
#  函数体豁免（数据面/证据面）：wikiKey 哨兵比较、
#    Diag 导出组装（envHeaderText/buildExportFile）、
#    天气对照表（cityToCn；caiyunCondition 已随
#    G-5 退役为 condKey 码→键映射、无中文值字面
#    量，函数豁免销账，见 [140]）、导出物
#    生成（mdBlock/htmlBlock）、内容模板（applyInline
#    Slash/applyLink 体内且值属模板集、图文卡占位值）；
#  行/值豁免：SlashCmds kw 过滤字段、timing 读数赋值
#    （含续行）、语言本名三值、平台名匹配（哔哩哔哩）、
#    导出文件名（此刻备份_ 前缀）、救援锚步读数、
#    seedMemos 种子声明域（多行串整块、示例内容）、
#    legacyGuideSeedJson 旧版指南参照常量段（feat_
#    guide_refresh 沿革：与 seedMemos 同数据面）、
#    demoSeedMemos 函数体（种子示例生成、同数据面）。
#  （原 W2「此刻启动图标」开屏图标 a11y 白名单已于
#  0.9.64 组版换键 app.splash_icon_aria 后销账。）
if python3 - . <<'PYEOF'
import re, sys, pathlib
CJK = re.compile(r'[一-鿿]')
app = pathlib.Path(sys.argv[1])

def read_string(text, i):
    if text.startswith('"""', i):
        j = text.find('"""', i + 3)
        if j < 0: j = len(text)
        return text[i + 3:j], min(j + 3, len(text))
    j = i + 1; buf = []
    while j < len(text):
        c = text[j]
        if c == "\\":
            if j + 1 < len(text) and text[j + 1] == "(":
                depth = 1; j += 2
                while j < len(text) and depth > 0:
                    if text[j] == '"':
                        _, j = read_string(text, j); continue
                    if text[j] == "(": depth += 1
                    elif text[j] == ")": depth -= 1
                    j += 1
                buf.append("\x00"); continue
            buf.append(text[j + 1] if j + 1 < len(text) else "")
            j += 2; continue
        if c == '"':
            return "".join(buf), j + 1
        buf.append(c); j += 1
    return "".join(buf), j

def literals(text):
    out = []; i = 0; n = len(text); line = 1
    while i < n:
        c = text[i]
        if c == "\n": line += 1; i += 1; continue
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i); i = n if j < 0 else j; continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            j = text.find("*/", i + 2)
            if j < 0: break
            line += text[i:j + 2].count("\n"); i = j + 2; continue
        if c == '"':
            lit, ni = read_string(text, i)
            out.append((lit, i, ni, line))
            line += text[i:ni].count("\n"); i = ni; continue
        i += 1
    return out

def decl_array_span(text, name):
    m = re.search(r"\bstatic let " + re.escape(name)
                  + r"\b", text)
    if not m: return None
    eq = text.find("=", m.end())
    if eq < 0: return None
    br = text.find("[", eq)
    if br < 0: return None
    return (m.start(), paired(text, br, "[", "]"))

def decl_string_span(text, name):
    m = re.search(r"\bstatic let " + re.escape(name)
                  + r"\b", text)
    if not m: return None
    eq = text.find("=", m.end())
    if eq < 0: return None
    q = text.find('"', eq)
    if q < 0: return None
    _, en = read_string(text, q)
    return (m.start(), en)

def paired(text, open_idx, oc, cc):
    depth = 0; i = open_idx
    while i < len(text):
        c = text[i]
        if c == '"':
            _, i = read_string(text, i); continue
        if c == oc: depth += 1
        elif c == cc:
            depth -= 1
            if depth == 0: return i
        i += 1
    return len(text)

def call_spans(text, pat):
    return [(m.start(), paired(text, m.end() - 1, "(", ")"))
            for m in re.finditer(pat, text)]

def func_span(text, name):
    m = re.search(r"\bfunc\s+" + re.escape(name) + r"\s*\(", text)
    if not m: return None
    brace = text.find("{", m.end())
    if brace < 0: return None
    return (m.start(), paired(text, brace, "{", "}"))

FILE_EXEMPT = {"MomentBridgeUITest.swift",
               "MomentBridgeScenarios.swift",
               "MomentLaunch.swift", "MomentOps.swift"}
FUNC_SPANS = {"wikiKey", "envHeaderText", "buildExportFile",
              "cityToCn",
              "mdBlock", "htmlBlock",
              "applyInlineSlash", "applyLink",
              "demoSeedMemos"}
TEMPLATE_VALUES = {"==文字==", "$文字$", "文字"}
PH_TEMPLATES = {"点击输入文字", "点击输入说明文字"}
AUTONYMS = {"繁體中文", "日本語", "简体中文"}
PLATFORM_NAMES = {"哔哩哔哩"}

unclassified = []
for p in sorted(app.glob("*.swift")):
    text = p.read_text(encoding="utf-8")
    if p.name in FILE_EXEMPT:
        continue
    diag_spans = call_spans(
        text, r"DiagLog\.shared\.log(?:Once)?\(")
    fspans = []
    # 拆分第一步沿革：FUNC_SPANS 归类原仅对
    # MomentApp.swift 计算——cityToCn/caiyun-
    # Condition 随 WeatherService 迁出后，其字
    # 面量在新文件失去归类。改判为全文件计算
    # FUNC_SPANS 函数段（归类口径不变：命名函
    # 数段内字面量恒归类）；seedMemos 段仍仅
    # MomentApp.swift。
    # 拆分 B12 沿革：seedMemos 声明随数据层
    # 段迁 MomentLibrary.swift，段归类同迁
    # （口径不变：声明数组段内字面量恒归类）。
    # G-5 沿革（feat_weather_i18n）：caiyun-
    # Condition 退役——状况改存 weather.cond.*
    # 键（condKey 函数体只有 ASCII 键字面量），
    # 其 FUNC_SPANS 豁免随之销账；cityToCn 地
    # 名专名表豁免保留。
    for fn in FUNC_SPANS:
        s = func_span(text, fn)
        if s: fspans.append((fn, s))
    if p.name in ("MomentApp.swift",
                  "MomentLibrary.swift"):
        sd = decl_array_span(text, "seedMemos")
        if sd: fspans.append(("seedMemos", sd))
        # feat_guide_refresh 沿革：旧版指南种子
        # 参照常量 legacyGuideSeedJson 随刷新判
        # 据新立于 MomentLibrary.swift——与
        # seedMemos 同为种子数据字面量（判据参
        # 照系、非 UI 文案），其声明字面量段同
        # 面归类（口径不变：段内恒归类、段外不
        # 豁免）。
        lg = decl_string_span(
            text, "legacyGuideSeedJson")
        if lg: fspans.append(
            ("legacyGuideSeedJson", lg))
    # feat_diag_coverage_census 沿革：诊断覆盖
    # 清单（MomentDiagCoverage.swift）的
    # DiagCoverage.entries 声明段是数据声明面
    # （记行锚字面量含 CJK 前缀族，如软删/定
    # 删行），与 seedMemos 同口径归类：声明数
    # 组段内字面量恒归类、段外不豁免。
    if p.name == "MomentDiagCoverage.swift":
        dcov = decl_array_span(text, "entries")
        if dcov: fspans.append(
            ("diagCoverageEntries", dcov))
    lines = text.splitlines()
    for val, st, en, ln in literals(text):
        if not CJK.search(val): continue
        if any(a <= st < b for a, b in diag_spans): continue
        hit = next((fn for fn, (a, b) in fspans
                    if a <= st < b), None)
        if hit:
            if hit in ("applyInlineSlash", "applyLink") \
                    and val not in TEMPLATE_VALUES \
                    and not val.startswith("[链接文字]("):
                unclassified.append(
                    (p.name, ln, val[:50]))
            continue
        if p.name == "MomentApp.swift":
            if val in AUTONYMS: continue
            if val in PH_TEMPLATES: continue
            if val in PLATFORM_NAMES: continue
            if "此刻备份_" in val: continue
            line = lines[ln - 1]
            window = "\n".join(lines[max(0, ln - 4):ln])
            if re.search(r'\btiming\s*=', window) \
                    or 'var timing' in window: continue
            if 'failNote:' in line: continue
            if 'kw: "' in line: continue
        # 拆分 B5 沿革：AUTONYMS 三值随语言
        # 族（Lang.AUTONYMS）迁 MomentLang.swift，
        # 归类豁免随数据同迁（口径不变：同集
        # 合、同三值；余豁免仍仅原文件）。
        if p.name == "MomentLang.swift" \
                and val in AUTONYMS: continue
        # 拆分 B6 沿革：ImageLoader 的 failNote
        # 实参字面量（图片加载失败 fid=/url=）
        # 随媒体解码族迁 MomentMediaDecode
        # .swift，failNote 行豁免随迁（口径不
        # 变：同行 failNote: 标记；余豁免仍仅
        # 原文件）。
        if p.name == "MomentMediaDecode.swift" \
                and 'failNote:' in lines[ln - 1]: continue
        # 拆分 B9 沿革：平台名「哔哩哔哩」随
        # CardBlockView 迁 MomentBlockViews
        # .swift，PLATFORM_NAMES 豁免随迁
        # （口径不变：同集合、同一值；余豁
        # 免仍仅原文件）。
        if p.name == "MomentBlockViews.swift" \
                and val in PLATFORM_NAMES: continue
        # 拆分 B12 沿革：文件名限定豁免中
        # timing 赋值（Library 备份元数据读
        # 数）与「此刻备份_」导出文件名前缀
        # 随数据层段迁 MomentLibrary.swift，
        # 两豁免随迁（口径不变：同窗口判据、
        # 同前缀；AUTONYMS/占位模板/平台名/
        # failNote/kw 五面段内实测零命中、不
        # 迁，仍仅原文件）。
        if p.name == "MomentLibrary.swift":
            if "此刻备份_" in val: continue
            _lines = text.splitlines()
            _window = "\n".join(
                _lines[max(0, ln - 4):ln])
            if re.search(r'\btiming\s*=', _window) \
                    or 'var timing' in _window: continue
        # 拆分 B14 沿革：SlashCmds 的 kw 过滤
        # 全集（24 条命令关键词行）与图文卡占
        # 位模板两值（PH_TEMPLATES）随编辑器
        # 模型层段迁 MomentEditorModel.swift，
        # 两豁免随迁（口径不变：同行 kw: 标
        # 记、同模板值集；AUTONYMS/平台名/
        # timing/failNote/此刻备份_ 五面段内
        # 实测零命中、不迁，仍仅原文件）。
        if p.name == "MomentEditorModel.swift":
            if val in PH_TEMPLATES: continue
            if 'kw: "' in lines[ln - 1]: continue
        if p.name == "MomentRescue.swift" \
                and "锚步" in val: continue
        unclassified.append((p.name, ln, val[:50]))
if unclassified:
    for fn, ln, s in unclassified:
        print(f"  unclassified CJK @{fn}:{ln}: {s}")
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "I5 全量 CJK 门：全 App 字面量逐个归类（未归类零）"
else
  bad "I5 全量 CJK 门有未归类字面量（见上 unclassified 行）"
fi

echo "[10] 审计二轮 G+H 与追加项（0.9.43）"
# G 分组序（fix_settings_reorg 改判，用户
# 2026-11-28 定案）：外观→数据→手势→关于；天气
# 不再是分区——天气行在数据组内（数据组头之后、
# 手势组头之前）。旧账「外观→数据→天气→关于」
# （分组方案 A）随天气独立栏退役作废。
ln_app=$(grep -n '"settings.appearance"' "$SETVIEWS" | head -1 | cut -d: -f1)
ln_dat=$(grep -n '"settings.data"' "$SETVIEWS" | head -1 | cut -d: -f1)
ln_wea=$(grep -n '"settings.weather"' "$SETVIEWS" | head -1 | cut -d: -f1)
ln_ges=$(grep -n '"settings.tips"' "$SETVIEWS" | head -1 | cut -d: -f1)
ln_abo=$(grep -n '"settings.about"' "$SETVIEWS" | head -1 | cut -d: -f1)
if [ -n "$ln_app" ] && [ -n "$ln_dat" ] && [ -n "$ln_wea" ] \
   && [ -n "$ln_ges" ] && [ -n "$ln_abo" ] \
   && [ "$ln_app" -lt "$ln_dat" ] \
   && [ "$ln_dat" -lt "$ln_wea" ] \
   && [ "$ln_wea" -lt "$ln_ges" ] \
   && [ "$ln_ges" -lt "$ln_abo" ]; then
  ok "G 设置组序 外观<数据<天气行（数据内）<手势<关于"
else
  bad "G 设置组序不对：外观=$ln_app 数据=$ln_dat 天气=$ln_wea 手势=$ln_ges 关于=$ln_abo"
fi
SV=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETVIEWS")
# S1 组距分档：数据组头 40 / 手势组头 32 / 关于
# 组头 32（推导同旧账：数据 = 外观卡 .list-group
# 口径 24+12+4 = 40；手势/关于 = 前置导航行卡
# .backup-card 口径 16+12+4 = 32。前置卡沿革：
# 关于组头原对天气卡（0.9.51 重推 40→32）、
# fix_settings_reorg 后对同型手势卡，值不变。）
if echo "$SV" | grep -A1 '"settings.data"' | grep -q 'topPad: 40' \
   && echo "$SV" | grep -A1 '"settings.tips"' | grep -q 'topPad: 32' \
   && echo "$SV" | grep -A1 '"settings.about"' | grep -q 'topPad: 32'; then
  ok "S1 组头 topPad 分档 40/32/32（数据/手势/关于）"
else
  bad "S1 组头 topPad 分档缺失"
fi
# SR 设置分区重组归属锁（fix_settings_reorg）：
# SR-1 组头键序恰为 外观/数据/使用技巧/关于 四个
# （手势栏组头键 = settings.tips，用户 2026-11-28
# 改判拆键；行键再拆为 settings.gesture_quick_view
# （「手势速览」），页标题键 gestures.title 值改判
# 「手势预览」（同日续定，SR-4 锁值）。天气组头零残
# 留即在此等式内——天气复活独立
# 栏则序列不等、恰红）；SR-2 行归属序：语言行
# 在外观段（外观组头<语言行<数据组头）、天气行
# 在数据段（数据组头<天气行<手势组头）、手势行
# 在手势段（手势组头<手势行<关于组头），且三行
# 在 SettingsView 内各恰一；SR-3 自检 sections
# 串 = appearance,data,gestures,about（提供方与
# UITest 断言方同串、旧串零残留）。
sr_hdrs=$(echo "$SV" | grep -A1 'SectionHeader(' \
  | grep -o 'Lang\.t("[^"]*")' \
  | sed -e 's/Lang\.t("//' -e 's/")$//' | tr '\n' ' ')
if [ "$sr_hdrs" = "settings.appearance settings.data settings.tips settings.about " ]; then
  ok "SR-1 设置组头键序恰 外观/数据/使用技巧/关于（天气组头零残留）"
else
  bad "SR-1 设置组头键序漂移：[$sr_hdrs]"
fi
sv_ln() { echo "$SV" | grep -n "$1" | head -1 | cut -d: -f1; }
sv_cnt() { echo "$SV" | grep -c "$1"; }
p_app=$(sv_ln '"settings.appearance"')
p_lang=$(sv_ln 'SetRow(title: Lang.t("settings.language")')
p_dat=$(sv_ln '"settings.data"')
p_wea=$(sv_ln 'SetRow(title: Lang.t("settings.weather")')
p_ges=$(sv_ln '"settings.tips"')
p_grow=$(sv_ln 'SetRow(title: Lang.t("settings.gesture_quick_view")')
p_abo=$(sv_ln '"settings.about"')
if [ -n "$p_app" ] && [ -n "$p_lang" ] && [ -n "$p_dat" ] \
   && [ -n "$p_wea" ] && [ -n "$p_ges" ] && [ -n "$p_grow" ] \
   && [ -n "$p_abo" ] \
   && [ "$p_app" -lt "$p_lang" ] && [ "$p_lang" -lt "$p_dat" ] \
   && [ "$p_dat" -lt "$p_wea" ] && [ "$p_wea" -lt "$p_ges" ] \
   && [ "$p_ges" -lt "$p_grow" ] && [ "$p_grow" -lt "$p_abo" ] \
   && [ "$(sv_cnt 'SetRow(title: Lang.t("settings.language")')" = 1 ] \
   && [ "$(sv_cnt 'SetRow(title: Lang.t("settings.weather")')" = 1 ] \
   && [ "$(sv_cnt 'SetRow(title: Lang.t("settings.gesture_quick_view")')" = 1 ]; then
  ok "SR-2 行归属：语言∈外观 / 天气∈数据末位 / 手势速览行∈使用技巧栏（各恰一）"
else
  bad "SR-2 行归属漂移：外观=$p_app 语言=$p_lang 数据=$p_dat 天气=$p_wea 手势头=$p_ges 手势行=$p_grow 关于=$p_abo"
fi
if python3 - "$SETVIEWS" "$UITEST" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
new = "appearance,data,gestures,about"
old = "appearance,data,weather,about"
ok = (src.count(new) == 1 and uit.count(new) == 0
      and src.count(old) == 0 and uit.count(old) == 0
      and uit.count('"gestures,about"') == 1)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SR-3 自检 sections 串改判 gestures（旧串双文件零残留）"
else
  bad "SR-3 自检 sections 串未改判或旧串残留"
fi
# SR-4 手势三级命名值锁（用户 2026-11-28 续定）：
# 行键 settings.gesture_quick_view 五语 = 手势速览组、
# 页标题键 gestures.title 五语 = 手势预览组，两组逐
# 值锁（速览/预览不可混同；任一回旧值/旧名恰红）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, pathlib, sys
exp = {
    "settings.gesture_quick_view": {
        "zh-CN": "手势速览", "zh-TW": "手勢速覽",
        "en-US": "Gesture Quick View",
        "ja-JP": "ジェスチャー早見",
        "ko-KR": "제스처 빠른 보기"},
    "gestures.title": {
        "zh-CN": "手势预览", "zh-TW": "手勢預覽",
        "en-US": "Gesture Preview",
        "ja-JP": "ジェスチャープレビュー",
        "ko-KR": "제스처 미리보기"},
}
d = pathlib.Path(sys.argv[1])
ok = True
for key, per in exp.items():
    for code, want in per.items():
        pack = json.loads((d / f"{code}.json").read_text(encoding="utf-8"))
        if pack.get(key) != want:
            ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SR-4 手势命名值锁：行=手势速览组 / 页题=手势预览组（五语逐值）"
else
  bad "SR-4 手势命名值漂移（行速览/页题预览五语值不符）"
fi
# S8 组头 uppercase 接线（SectionHeader 块内）。
SHDR=$(awk '/^struct SectionHeader/,/^struct BackupSectionTitle/' "$SETVIEWS")
if echo "$SHDR" | grep -q 'textCase(.uppercase)'; then
  ok "S8 组头 uppercase 在位"
else
  bad "S8 组头缺 textCase(.uppercase)"
fi
# S3/S6 备份专用组件在位。
if has 'struct BackupSectionTitle' "$SETVIEWS" \
   && has 'struct BackupRow' "$SETVIEWS"; then
  ok "S3/S6 BackupSectionTitle/BackupRow 在位"
else
  bad "S3/S6 备份专用组件缺失"
fi
# S4/S5：备份 toast 全宽条（overlayCard panel、旧
# 999 胶囊零残留）、hero radius panelHero、成功色令牌。
BV=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETVIEWS")
if echo "$BV" | grep -q 'overlayCard(radius: Radius.panel)' \
   && ! echo "$BV" | grep -q 'glassCard(radius: 999)' \
   && echo "$BV" | grep -q 'glassCard(radius: Radius.panelHero)'; then
  ok "S4/S5 备份 toast 全宽条 + hero radius 30"
else
  bad "S4/S5 备份 toast/hero 形态不对"
fi
# （沿革：拆分 B7 后 T.success 定义随令牌族
# 迁 MomentTokens.swift，该腿改指 $TOKENS。）
if has 'dyn(0x34C759, 0x34C759)' "$TOKENS"; then
  ok "S4 成功色令牌 T.success = #34C759"
else
  bad "S4 成功色令牌 T.success 缺失"
fi
# S2/S7 诊断：当天日志组头 topPad 32、日志视窗
# 页终端卡底距 40+safe。（取段沿革：拆分 B4
# 改指 $DIAGVIEW。）
DV=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if echo "$DV" | grep -q 'topPad: 32'; then
  ok "S2 诊断当天日志组头 topPad 32"
else
  bad "S2 诊断当天日志组头 topPad 不对"
fi
# S7 沿革（拆分 B3 普查发现）：本式在基线
# 全仓恒唯一命中、且命中点恒在 ImagePage
# 段内（日志页本体式由 DL59/LOGSEG 段锁
# 另行锁定）——拆分后改指 $IPAGE 保其
# 事实内容，锚名与命中面不符一事留账待
# 原线修正，本批不改判。
if has '40 + geo.safeAreaInsets.bottom' "$IPAGE"; then
  ok "S7 日志页终端卡底距 40+safe 在位"
else
  bad "S7 日志页终端卡底距口径缺失"
fi
# M8：设置族分隔线 borderSoft 化——旧
# glassBorder.opacity(0.5) 全文件零残留。
# B11：设置段迁出后零残留腿扩查 $SRC +
# $SETVIEWS 两文件（只查 $SRC 会假绿）。
if grep -q 'glassBorder.opacity(0.5)' "$SRC" "$SETVIEWS"; then
  bad "M8 旧分隔线色 glassBorder.opacity(0.5) 残留"
else
  ok "M8 分隔线已全换 T.borderSoft"
fi
# H1 分组日期边界 ≤7/≤30。
if has 'if days <= 7 { return "week" }' "$HOMEF" \
   && has 'if days <= 30 { return "month" }' "$HOMEF"; then
  ok "H1 分组边界 ≤7/≤30"
else
  bad "H1 分组边界口径缺失"
fi
# H2 折叠态整卡点按优先走展开提示。
if has 'if let hint = expandHint' "$HOMEF"; then
  ok "H2 折叠卡整卡点按展开在位"
else
  bad "H2 折叠卡整卡点按语义缺失"
fi
# H3 网格/窄屏空状态三态：搜索态键两处在位
# （gridEmpty 与 emptyRow 各一）。
n_st=$(grep -c 'empty.search_title' "$HOMEF")
n_cs=$(grep -c 'empty.clear_search' "$HOMEF")
if [ "$n_st" -ge 2 ] && [ "$n_cs" -ge 2 ]; then
  ok "H3 搜索零结果态两处在位（网格+窄屏）"
else
  bad "H3 搜索零结果态不全：title=$n_st clear=$n_cs"
fi
# H5 置顶刷新 updatedAt 的机制在位：togglePin 经
# persist 落盘，persist 无条件刷新 updatedAt。
# 沿革：拆分 B12 后 togglePin 与 persist 随
# Library 迁 MomentLibrary.swift，取段与在位
# 腿改指 $LIBRARY（锁内容不变）。
TP=$(awk '/func togglePin/,/^    }$/' "$LIBRARY")
if echo "$TP" | grep -q 'persist(it)' \
   && has 'it.updatedAt = Clock.isoNow()' "$LIBRARY"; then
  ok "H5 置顶经 persist 刷新 updatedAt"
else
  bad "H5 置顶刷新 updatedAt 机制缺失"
fi
# 追加·小差 6：分组遇见序（byBucket 扫描成序、
# 旧固定序辅助量零残留）。
if has 'if byBucket\[b\] == nil { names.append(b) }' "$HOMEF" \
   && ! grep -q 'bucketNewest' "$SRC"; then
  ok "小差6 分组遇见序在位、旧序辅助量零残留"
else
  bad "小差6 分组序实现不对"
fi
# 追加·小差 9：方卡药丸（旧 squareFoldRow 零
# 残留、squareFoldPill 在位）。
if ! grep -q 'squareFoldRow' "$SRC" \
   && has 'squareFoldPill' "$HOMEF"; then
  ok "小差9 方卡展开药丸在位、旧实现零残留"
else
  bad "小差9 方卡药丸形态不对"
fi
# 追加·微差 11/12：标题上限 flex 推导式在位。
if has 'mainW \* 0.6' "$HOMEF"; then
  ok "微差11/12 标题上限 flex 推导在位"
else
  bad "微差11/12 标题上限推导缺失"
fi
# 追加·小差 7：摘要 strip_markdown 全规则链在位。
if has 'static func stripFootnoteDef' "$HOMEF" \
   && has 'static func stripMarkdown' "$HOMEF" \
   && has 'static func stripTagTokens' "$HOMEF"; then
  ok "小差7 摘要 strip 规则链在位"
else
  bad "小差7 摘要 strip 规则链缺失"
fi
# 追加·小差 10：附件清单判图在位。
if has 'static func attNameIsImage' "$HOMEF" \
   && has 'manifestNames' "$HOMEF"; then
  ok "小差10 附件清单判图在位"
else
  bad "小差10 附件清单判图缺失"
fi
# 追加·微差 16：多篇待删集（单槽旧字段零残留、
# 标记读面在位）。
# 沿革：拆分 B12 后待删集随 Library 迁
# MomentLibrary.swift，两在位腿改指 $LIBRARY、
# 单槽零残留腿扩至两文件同查（锁内容不变）。
if has 'pendingDeletions' "$LIBRARY" \
   && has 'var deletedAtMs' "$LIBRARY" \
   && ! grep -q 'private var deletionWork:' "$SRC" && ! grep -q 'private var deletionWork:' "$LIBRARY"; then
  ok "微差16 多篇待删集在位、单槽零残留"
else
  bad "微差16 待删实现不对"
fi

echo "[11] 修复批 J1（0.9.44）：跨块导航/整页落焦/MD 公式/斜杠四缺/高亮/反链/判图 MIME/底表"
# J1-1 跨块导航机制链在位（按键钩 → handleKey →
# crossBlockArrow → textUnits 扁平链 + 弱注册表 +
# TextKit 2 行量测）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func handleKey' "$EMODEL" \
   && has 'func crossBlockArrow' "$EMODEL" \
   && has 'func textUnits' "$EMODEL" \
   && has 'func registerTV' "$EMODEL" \
   && has 'enumerateTextLayoutFragments' "$EMODEL" \
   && has 'EDIT caret cross-block' "$EMODEL"; then
  ok "J1-1 跨块导航机制链在位"
else
  bad "J1-1 跨块导航机制缺件"
fi
# J1-2 热区整页化：固定 220 高旧形零残留、弹性热
# 区 + 三形态 minHeight 占位账在位（账值随 L-7
# 正文顶 168→155 同步改判：208/192/200 →
# 195/179/187）。
# 沿革：拆分 B13 后热区五腿随 EditorView 迁
# MomentEditorView.swift，改指 $EVIEW；220
# 写死负腿同行折入两文件同查（锁内容不变）。
if ! grep -q 'frame(height: 220)' "$SRC" "$EVIEW" \
   && has 'minHeight: 220, maxHeight: .infinity' "$EVIEW" \
   && has 'ui.viewH - 195' "$EVIEW" \
   && has 'ui.viewH - 179' "$EVIEW" \
   && has 'ui.viewH - 187' "$EVIEW" \
   && has 'EDIT canvas focus ->' "$EVIEW"; then
  ok "J1-2 整页落焦（弹性热区 + 三形态占位账）"
else
  bad "J1-2 热区整页化口径不对"
fi
# J1-3 公式：块级可横滚 + 失败色令牌；行内
# MathImageStore 成像链 + mathTex run 键。
# 沿革：拆分 B8 后 Md 族迁 MomentMdViews
# .swift，本组七腿全数在段内、改指 $MDVIEWS
# （锁内容不变）。改判沿革（refactor_math_
# jsc_svg §3.6）：成像链整替后 store 迁
# $MSTORE、块级呈现迁 $MMVIEWS——横滚腿改
# 锁 SwiftUI 横滚容器（ScrollView(.horizon-
# tal + 指示器关）、失败色随块级面迁
# $MMVIEWS；旧 HTML 三腿（mnwrap/max-
# content/font-size:16px）随网页承载退役。
if has 'class MathImageStore' "$MSTORE" \
   && has 'ScrollView(.horizontal' "$MMVIEWS" \
   && has 'showsIndicators: false' "$MMVIEWS" \
   && has 'T.mathFail' "$MMVIEWS" \
   && has '"mathTex"' "$MDVIEWS"; then
  ok "J1-3 公式块级横滚 + 行内成像链在位"
else
  bad "J1-3 公式实现缺件"
fi
# J1-4 斜杠四缺：rows 单源（旧 filtered 零残留）、
# slashSel + moveSel、命中高亮令牌 fillAccent18、
# ty 字段进 haystack。
# （令牌腿沿革：拆分 B7 后 fillAccent18 定义
# 随令牌族迁 MomentTokens.swift，该腿改指
# $TOKENS——原 $SRC 仅余消费点、同名在位
# 不证定义，不留弱化。）
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'static func rows' "$EMODEL" \
   && ! grep -q 'static func filtered' "$SRC" \
   && has 'func slashMoveSel' "$EMODEL" \
   && has 'slashSel' "$EMODEL" \
   && has 'fillAccent18' "$TOKENS" \
   && has 'c.ty' "$EMODEL"; then
  ok "J1-4 斜杠 rows 单源 + 键盘选中 + 命中高亮"
else
  bad "J1-4 斜杠四缺实现不对"
fi
# J1-5 高亮 ==：MdRender push highlight 键 +
# Marks fillHighlightUI 渲染 + 令牌值对 Web。
# 沿革：拆分 B5 后 Marks 迁
# MomentMarks.swift，渲染腿改指 $MARKS。
# 令牌值腿沿革：拆分 B7 后 fillHighlight
# 定义随令牌族迁 MomentTokens.swift，该
# 腿改指 $TOKENS（锁内容不变）。
# 首腿沿革：拆分 B8 后 highlight run 键随
# MdRender 迁 MomentMdViews.swift，改指
# $MDVIEWS（锁内容不变）。
if has '"highlight": true' "$MDVIEWS" \
   && has 'fillHighlightUI' "$MARKS" \
   && has 'dynA(0xFFCC00, 0.25, 0xFFCC00, 0.25)' "$TOKENS"; then
  ok "J1-5 == 高亮渲染（fill-highlight 底 + 600）"
else
  bad "J1-5 高亮渲染缺件"
fi
# J1-6 MD 预览图片专用视图（自然比例 + radius 10，
# 不走填充裁切的 ItemImageView）。沿革：原锁
# scaledToFit() 字面；审计批 3（AUD-D-01）MD
# 图承载换 AnimImageView 的 fit 模式（自然比
# 例语义由其 sizeThatFits 复刻），断言改段内
# 锚——专用视图 + fit 承载在段内、填充裁切不入段。
# 取段沿革：拆分 B8 后 MdImageView 随 Md 族
# 迁 MomentMdViews.swift，取段与两 has 改指
# $MDVIEWS（锁内容不变）。
MDJ1=$(sed -n '/^struct MdImageView/,/^struct [A-Z]/p' "$MDVIEWS")
if has 'struct MdImageView' "$MDVIEWS" \
   && has 'MdImageView(urlString: src' "$MDVIEWS" \
   && [ "$(printf '%s' "$MDJ1" | grep -c 'AnimImageView(image:')" = 1 ] \
   && [ "$(printf '%s' "$MDJ1" | grep -c 'scaleAspectFit')" = 1 ] \
   && [ "$(printf '%s' "$MDJ1" | grep -c 'scaleAspectFill')" = 0 ]; then
  ok "J1-6 MD 预览图 MdImageView 在位（AnimImageView fit 承载）"
else
  bad "J1-6 MD 预览图未换专用视图"
fi
# J1-7 反链管线：四段在位、旧 200 字上限零残留；
# 形态半边（↗ 前缀 + 顶分隔扁平行）。
# 沿革：拆分 B12 后管线三段随 Library 迁
# MomentLibrary.swift 改指 $LIBRARY、旧上限
# 零残留腿扩至两文件同查；形态腿（编辑器呈
# 现）仍在 $SRC（锁内容不变）。
# 沿革：拆分 B13 后形态腿（↗ 前缀行）随
# EditorHeaderView 迁 MomentEditorView
# .swift，改指 $EVIEW（锁内容不变）。
if has 'stripBacktickSpans' "$LIBRARY" \
   && has 'stripEscapedWiki' "$LIBRARY" \
   && has 'scanWikiTargets' "$LIBRARY" \
   && ! grep -q 'inner.count > 200' "$SRC" && ! grep -q 'inner.count > 200' "$LIBRARY" \
   && has 'Text("↗")' "$EVIEW"; then
  ok "J1-7 wiki 管线整段重写 + 反链扁平形态"
else
  bad "J1-7 反链管线/形态不对"
fi
# J1-8 判图 MIME 优先：FFI attachmentTypesJson 接
# 线 + attIsImage 双表 + 旧 imageExts 表零残留。
# 沿革：拆分 B12 后 FFI 接线与类型表刷新随
# Library 迁 MomentLibrary.swift 改指
# $LIBRARY、旧表零残留腿扩至两文件同查；
# attIsImage 本体（MemoItem 扩展）在 $SRC
# 不动（锁内容不变）。
if has 'attachmentTypesJson' "$LIBRARY" \
   && has 'func attIsImage' "$HOMEF" \
   && has 'refreshAttachmentTypes' "$LIBRARY" \
   && ! grep -q 'imageExts' "$SRC" && ! grep -q 'imageExts' "$LIBRARY"; then
  ok "J1-8 判图 MIME 优先（双表 + FFI 接线）"
else
  bad "J1-8 判图 MIME 实现不对"
fi
# J1-9 底表 padding 账：BackupView 段内卡底距
# 14+safe（Web panels.css 静态账）。
BV2=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETVIEWS")
if echo "$BV2" | grep -q '14 + geo.safeAreaInsets.bottom'; then
  ok "J1-9 底表卡底距 14+safe 在位"
else
  bad "J1-9 底表 padding 账缺失"
fi
# J1-10 行内公式承载：MdTextGroupView 在位（只读
# UITextView、inset/padding 清零、shouldInteractWith
# 恒 false 转发），MdSegsView/MdBlockView 段内旧
# 形态 Text(AttributedString(MdRender 直喂零残留
# （SwiftUI Text 无附件渲染路径，deepdive 定性）。
# 取段沿革：拆分 B8 后 Md 族迁 MomentMdViews
# .swift，SEG1/SEG2 取段与四 has 改指
# $MDVIEWS（锁内容不变）。
SEG1=$(awk '/^struct MdSegsView/,/^struct MdBlockView/' "$MDVIEWS")
SEG2=$(awk '/^struct MdBlockView/,/^struct MdCalloutView/' "$MDVIEWS")
if has 'struct MdTextGroupView' "$MDVIEWS" \
   && has 'shouldInteractWith' "$MDVIEWS" \
   && has 'textContainerInset = .zero' "$MDVIEWS" \
   && has 'lineFragmentPadding = 0' "$MDVIEWS" \
   && echo "$SEG1" | grep -q 'MdTextGroupView(' \
   && echo "$SEG2" | grep -q 'MdTextGroupView(' \
   && ! echo "$SEG1" | grep -q 'Text(AttributedString' \
   && ! echo "$SEG2" | grep -q 'Text(AttributedString'; then
  ok "J1-10 行内公式承载换 UITextView（旧 Text 直喂零残留）"
else
  bad "J1-10 行内公式承载未换/旧形态残留"
fi
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 0.9.46 斜杠公式命令（原生增强，原版无此二项）：
# 定义两项（ty 对渲染面口径）+ mathInline 入行内
# 分发集 + mathBlock 产出 $$ 围栏三行、光标偏移 3。
if has 'act: "mathBlock", oid: "mathBlock", ty: "math_block"' "$EMODEL" \
   && has 'act: "mathInline", oid: "mathInline", ty: "inline_math"' "$EMODEL" \
   && has '"highlight", "link", "mathInline"' "$EMODEL" \
   && grep -qF '"$$\n\n$$"' "$EMODEL" \
   && has 'pendingCaretOffset = 3' "$EMODEL"; then
  ok "0.9.46 斜杠公式块/行内公式（定义 + 分发 + 围栏三行产出）"
else
  bad "0.9.46 斜杠公式命令缺件"
fi

echo "[12] 初始化环防回归（0.9.44 热修）：DiagLog 零依赖"
# 0.9.43 点开闪退定因：LangStore.init 记 Diag →
# loadIfNeeded 经 Fmt.fullStamp 回读 LangStore.shared
# → dispatch_once 递归锁 SIGTRAP。红线：DiagLog 类
# 体内（注释行除外）不得出现 Fmt./LangStore/Lang.t(
# 引用；归档戳走 Self.diagStamp。
# 沿革：拆分 B4 后 DiagLog 与 FlowLayout 同迁
# MomentDiag.swift——取段改指 $DIAG、段界锚
# FlowLayout 随迁同文件（锁内容不变）；diagStamp
# 随 DiagLog 同迁、所在改指 $DIAG。
DIAGBODY=$(awk '/^final class DiagLog/,/^struct FlowLayout/' "$DIAG" | grep -v '^[[:space:]]*//')
if ! echo "$DIAGBODY" | grep -q 'Fmt\.' \
   && ! echo "$DIAGBODY" | grep -q 'LangStore' \
   && ! echo "$DIAGBODY" | grep -q 'Lang\.t(' \
   && has 'static func diagStamp' "$DIAG"; then
  ok "J12-1 DiagLog 零依赖（无 Fmt/LangStore/Lang.t 引用，diagStamp 在位）"
else
  bad "J12-1 DiagLog 出现回读单例引用（初始化环风险）"
fi
# J12-2 当天环容量双端同值（2026-11-28 用户裁定
# 300→2000，定案 diag_reachback_attribution.md）：
# 原生 appendEntry 裁剪点与 Web diag.rs CAP 是同一
# 机制事实的两端，任一端漂移即红（与 verify_
# rustweb §20 同锁对侧）。
J12WEBCAP=$(grep -oE 'const CAP: usize = [0-9]+' ../../web/src/diag.rs | grep -oE '[0-9]+$')
if echo "$DIAGBODY" | grep -q 'today.count > 2000' \
   && echo "$DIAGBODY" | grep -q 'today.count - 2000' \
   && [ "$J12WEBCAP" = "2000" ]; then
  ok "J12-2 Diag 当天环双端同值 2000（原生裁剪点 + Web CAP）"
else
  bad "J12-2 Diag 当天环容量双端漂移（原生须 >2000/-2000、Web CAP 须 2000，现 Web=$J12WEBCAP）"
fi

echo "[13] 自救机制 R1 + 热更新通道（0.9.45，规格 plan_native_rescue.md S1/S2/S3/S6/S9 + S13）"
# R13-1 哨兵文件 + 步名集中（S11#1）：LaunchStep
# 枚举含全步名；代码行无散写步名字面量（launchMark
# /loadStepMark/markScene 调用一律传常量）。
LS=$(awk '/^enum LaunchStep/,/^struct LaunchSentinel/' "$LAUNCH")
CODE=$(grep -v '^[[:space:]]*//' "$SRC")
if has 'launch-sentinel.json' "$LAUNCH" \
   && has 'enum LaunchStep' "$LAUNCH" \
   && echo "$LS" | grep -q '"开库·FFI"' \
   && echo "$LS" | grep -q '"读数据·列表"' \
   && echo "$LS" | grep -q '"读数据·解析"' \
   && echo "$LS" | grep -q '"再水化·待删"' \
   && echo "$LS" | grep -q '"附件名表"' \
   && echo "$LS" | grep -q '"附件类型"' \
   && echo "$LS" | grep -q '"首帧"' \
   && ! echo "$CODE" | grep -q 'launchMark("' \
   && ! echo "$CODE" | grep -q 'loadStepMark("' \
   && ! echo "$CODE" | grep -q 'markScene("'; then
  ok "R13-1 哨兵文件直写 + LaunchStep 步名集中（无散写字面量）"
else
  bad "R13-1 哨兵/步名集中缺失或有散写步名字面量"
fi
# R13-2 判定前移（S11#2）：judgePreviousLaunch 全
# 文件恰两处（定义 + Library.init 调用），ListView
# 段无判定调用（防旧点位回潮双记）。
# 偿还批四 C-1 改判：恰两处计数改点名普查——出
# 现点逐个归名 {定义， init 调用}，init 调用须
# 落在最近一处 init() { 之后 40 行内（init 段
# 归属），且 ListView 段零出现（旧口径保留）。
# 段尾锚沿革：拆分 B11 后「子页骨架」节随
# 设置族迁出 MomentApp.swift，ListView 段尾
# 锚改 @main（段内容不变）。
LV13=$(awk '/^struct ListView/,0' "$HOMEF")
# 沿革：拆分 B12 后 judgePreviousLaunch 定义
# 与 init 调用随 Library 迁 MomentLibrary
# .swift，本普查入参改指 $LIBRARY（点名集与
# 归名口径不变；ListView 段零出现腿仍查
# $SRC 的 LV13 段）。
R132OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import re, sys
lines = open(sys.argv[1], encoding="utf-8").read() \
    .split("\n")
hits = [(i, ln) for i, ln in enumerate(lines)
        if "judgePreviousLaunch" in ln
        and not ln.strip().startswith("//")]
defs = [i for i, ln in hits
        if "func judgePreviousLaunch" in ln]
calls = [i for i, ln in hits
         if "func judgePreviousLaunch" not in ln]
bad = []
if len(defs) != 1 or len(calls) != 1:
    bad.append(f"defs={len(defs)} calls={len(calls)}")
else:
    c = calls[0]
    init_above = any(
        re.match(r"\s*init\(\) \{", lines[j])
        for j in range(max(0, c - 40), c))
    if not init_above:
        bad.append("call not in init segment")
print(f"R13-2 judge points: defs={len(defs)} "
      f"calls={len(calls)}")
for b in bad:
    print("R13-2 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R132CODE=$?
echo "$R132OUT" | sed 's/^/  /'
if [ "$R132CODE" = 0 ] \
   && ! echo "$LV13" | grep -q 'judgePreviousLaunch'; then
  ok "R13-2 判定前移 Library.init（点名普查：定义 + init 调用各一、ListView 段零出现）"
else
  bad "R13-2 判定点位异常（定义/init 调用归名失败或 ListView 段有判定）"
fi
# R13-3 bootMode 分流（S11#3）：根段 RescueView 在
# ListView 之前且以 bootIsSafe 互斥分流。
ROOT13=$(awk '/^struct MomentApp/,/^import SwiftUI/' "$SRC")
p_rescue=$(echo "$ROOT13" | grep -n 'RescueView(library' | head -1 | cut -d: -f1)
p_list=$(echo "$ROOT13" | grep -n 'ListView(library' | head -1 | cut -d: -f1)
if echo "$ROOT13" | grep -q 'bootIsSafe' \
   && [ -n "$p_rescue" ] && [ -n "$p_list" ] \
   && [ "$p_rescue" -lt "$p_list" ]; then
  ok "R13-3 根 ZStack 按 bootMode 分流（.safe 不构建 ListView）"
else
  bad "R13-3 根分流缺失或次序异常"
fi
# R13-4 安全模式动作符号（S11#4，R1 范围）：导出
# 走 DiagView 共用链、尝试正常启动/导出/ZIP 三动
# 作函数在位、只读打开留 R2 附着点标记。
RV=$(sed -n '/^\/\/ ── 安全模式页/,$p' "$RESCUE")
# 偿还批四 C-1 改判：三动作「func 在位」改消费
# 普查——每动作定义恰一且在 RescueView 段内有
# 真消费点（调用 name() 或 Button(action: name)
# 函数引用式），定义了没人接的动作即点名红。
R134OUT=$(python3 - "$RESCUE" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
seg = text.split("// ── 安全模式页", 1)[1]
bad = []
for name in ("tryNormal", "exportDiag",
             "exportZipAction"):
    defs = len(re.findall(
        r"func " + name + r"\(", seg))
    uses = len(re.findall(
        re.escape(name) + r"\(\)", seg)) - defs \
        + len(re.findall(
            r"action: " + name + r"\)", seg))
    if defs != 1 or uses < 1:
        bad.append(f"{name}: defs={defs} uses={uses}")
print("R13-4 action census: tryNormal/exportDiag/"
      "exportZipAction def+use checked")
for b in bad:
    print("R13-4 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R134CODE=$?
echo "$R134OUT" | sed 's/^/  /'
if [ "$R134CODE" = 0 ] \
   && echo "$RV" | grep -q 'buildExportFile' \
   && echo "$RV" | grep -q 'R2 附着点'; then
  ok "R13-4 RescueView 动作齐备（导出同链 + 三动作定义/消费普查 + R2 附着点）"
else
  bad "R13-4 RescueView 动作符号缺失或未接线"
fi
# R13-5 红线扫描（S11#5）：RescueView 段内零可写
# FFI/库打开调用（只许 FileManager 元数据 + Diag
# 导出链 + 置灰守卫后的 exportZip 只读消费）。
if ! echo "$RV" | grep -q 'upsertMemoJson' \
   && ! echo "$RV" | grep -q 'removeMemo' \
   && ! echo "$RV" | grep -q 'putAttachment' \
   && ! echo "$RV" | grep -q 'MomentLibrary.open'; then
  ok "R13-5 RescueView 零可写 FFI 调用（红线）"
else
  bad "R13-5 RescueView 段内出现可写 FFI 调用"
fi
# R13-6 延后清单（S11#10）：reload 段不再直调
# refreshAttachmentTypes（走 defer 延后入口）；
# Diag loadIfNeeded 结构写盘走延后 flush（无同
# 步 persist() 直写行）。（DIAGLD 取段沿革：
# 拆分 B4 改指 $DIAG。RL13 取段沿革：拆分
# B12 后 reload 随 Library 迁 MomentLibrary
# .swift，改指 $LIBRARY，段锚不变。）
RL13=$(awk '/private func reload\(lib/,/^    func retryLoad/' "$LIBRARY")
DIAGLD=$(awk '/func loadIfNeeded/,/^    }[[:space:]]*$/' "$DIAG")
if echo "$RL13" | grep -q 'deferRefreshAttachmentTypes()' \
   && ! echo "$RL13" | grep -q 'self\.refreshAttachmentTypes()' \
   && echo "$DIAGLD" | grep -q 'scheduleStructuralFlush()' \
   && ! echo "$DIAGLD" | grep -qE '^[[:space:]]*persist\(\)$'; then
  ok "R13-6 延后清单落地（类型表 defer + Diag 结构写盘延后）"
else
  bad "R13-6 延后清单未落地（reload 直调或 Diag 同步直写）"
fi
# R13-7 热更新通道（S13）：端点双源常量（Worker
# 主源 + GitHub Pages 备源）、白名单解析、guard
# 点 ≥3（附件类型/Diag 冻结/天气）、RescueView
# 含 fetch 入口、判定消费 forceSafeMode（M1 起
# 经 bootAppliedOps 快照消费——判定入口对
# cached() 的同份快照，B16-6 锁快照落点）。
OPSSEG=$(sed -n '/^final class OpsDirectives/,$p' "$OPS")
if has 'https://moment-ops.overtrees.workers.dev/ops.json' "$OPS" \
   && has 'https://overtrees.github.io/moment-ops/ops.json' "$OPS" \
   && echo "$OPSSEG" | grep -q '"disableSteps"' \
   && echo "$OPSSEG" | grep -q '"forceSafeMode"' \
   && echo "$OPSSEG" | grep -q 'func sanitize' \
   && echo "$OPSSEG" | grep -q 'OPS directives fetched src=' \
   && [ "$(( $(grep -c 'OPS skip step=' "$SRC") + $(grep -c 'OPS skip step=' "$LIBRARY") + $(grep -c 'OPS skip step=' "$HOMEF") ))" -ge 3 ] \
   && echo "$RV" | grep -q 'OpsDirectives.shared.fetch' \
   && has 'bootAppliedOps.forceSafeMode' "$LIBRARY"; then
  ok "R13-7 热更新指令通道（双源/白名单/guard ≥3/fetch 入口/判定消费）"
else
  bad "R13-7 热更新通道缺件（端点/白名单/guard/入口）"
fi
# R13-7 guard 计数沿革：拆分 B12 后 guard 点
# 2 处（附件类型/Diag 冻结）随 Library 迁
# MomentLibrary.swift、1 处（天气）仍在
# $SRC——计数改判两文件合计 ≥3（同行算术和
# 式、基数不变）；判定消费腿改指 $LIBRARY。
# R13-8 文件拆分（0.9.45 拆分批，拒绝上帝文件）：
# 三新文件在位且各自含定义；MomentApp.swift 内无
# 定义残留（只许引用）。
if [ -f "$LAUNCH" ] && [ -f "$OPS" ] && [ -f "$RESCUE" ] \
   && has 'enum LaunchStep' "$LAUNCH" \
   && has 'enum LaunchSentinelStore' "$LAUNCH" \
   && has 'final class OpsDirectives' "$OPS" \
   && has 'struct RescueView' "$RESCUE" \
   && ! has 'enum LaunchStep' "$SRC" \
   && ! has 'enum LaunchSentinelStore' "$SRC" \
   && ! has 'final class OpsDirectives' "$SRC" \
   && ! has 'struct RescueView' "$SRC"; then
  ok "R13-8 自救批三文件独立成文件（主文件零定义残留）"
else
  bad "R13-8 拆分不完整（新文件缺失或主文件仍有定义残留）"
fi
# R13-9 桥布防第三路消费（M2 §7.3 接线批）：标记
# 存储在 BOPS（diag 域双文件：活动标记 + 审计）；
# judgePreviousLaunch 段内 take() 消费 + 定源
# source: "bridge" + consumed/cleared 两行 Diag；
# 标记文件名字面只许在存储定义处出现（消费方不
# 散写路径）。
# 取段沿革：拆分 B12 后 judgePreviousLaunch
# 随 Library 迁 MomentLibrary.swift，JUDGE13
# 改指 $LIBRARY（段锚不变）；标记文件名零散
# 写腿的 $SRC 口径不变（段内实测零命中）。
JUDGE13=$(sed -n '/private func judgePreviousLaunch/,/^    }$/p' "$LIBRARY")
if has 'bridge-safe-mode-arm.json' "$BOPS" \
   && has 'bridge-safe-mode-arm-audit.json' "$BOPS" \
   && has 'enum BridgeSafeModeArmStore' "$BOPS" \
   && echo "$JUDGE13" | grep -q 'BridgeSafeModeArmStore.take()' \
   && echo "$JUDGE13" | grep -q 'source: "bridge"' \
   && echo "$JUDGE13" | grep -q 'RESCUE arm consumed id=' \
   && echo "$JUDGE13" | grep -q 'RESCUE arm cleared id=' \
   && [ "$(grep -c 'bridge-safe-mode-arm' "$SRC")" = 0 ]; then
  ok "R13-9 桥布防第三路（判定点消费恰一次 + 转审计 + 双行 Diag）"
else
  bad "R13-9 桥布防消费点缺失或标记路径散写"
fi
# R13-10 哨兵写串行化（救援完整性批，审计 §5.2
# c/d）：LaunchSentinelStore.update（锁内读改写）
# 在位；主文件零 LaunchSentinelStore.save 直调
# （全部改写点收敛经 update，纯读 load 不在此
# 列）；LaunchStep 含「场景·救援」步 + RescueView
# 在场推进该步（安全模式内强杀不再虚增 streak）。
if has 'static func update(' "$LAUNCH" \
   && has 'updateLock' "$LAUNCH" \
   && [ "$(grep -c 'LaunchSentinelStore.save(' "$SRC")" = 0 ] \
   && echo "$LS" | grep -q '"场景·救援"' \
   && has 'markScene(LaunchStep.sceneRescue)' "$RESCUE"; then
  ok "R13-10 哨兵串行 update + 救援场景步（streak 虚增收口）"
else
  bad "R13-10 哨兵仍有无锁直写或救援场景步缺失"
fi
# R13-11 手动救援入口（救援完整性批，P2-3）：
# Library.enterRescueManually（source="manual" +
# RESCUE enter src=manual 行）+ DiagView 入口行直
# 引 diag.enter_rescue + BootMode source 注记含
# watchdog/manual 两值（注记与代码不再漂移）。
# （入口行沿革：拆分 B4 后随 DiagView 迁
# $DIAGVIEW，该 has 改指新文件。）
# 沿革：拆分 B12 后 BootMode 与 enterRescue-
# Manually 随数据层迁 MomentLibrary.swift，
# BOOTSEG 取段与三 has 改指 $LIBRARY（锁内
# 容不变）。
BOOTSEG=$(awk '/^enum BootMode/,/^}/' "$LIBRARY")
if has 'func enterRescueManually()' "$LIBRARY" \
   && has 'source: "manual"' "$LIBRARY" \
   && has 'src=manual' "$LIBRARY" \
   && has 'Lang.t("diag.enter_rescue")' "$DIAGVIEW" \
   && echo "$BOOTSEG" | grep -q '"watchdog"' \
   && echo "$BOOTSEG" | grep -q '"manual"'; then
  ok "R13-11 手动救援入口（Diag 页 → src=manual + 注记补齐）"
else
  bad "R13-11 手动救援入口缺失或 BootMode 注记未补"
fi
# R13-12 SMOKE 失败行（救援完整性批，审计 §5.1
# a）：冷启失败路与成功行同前缀 SMOKE 行在位（发
# 版清单按 SMOKE 检索不漏失败冷启）。
# 沿革：拆分 B12 后两行随 Library 迁
# MomentLibrary.swift，改指 $LIBRARY。
if has 'SMOKE 冷启失败 v=' "$LIBRARY" \
   && has 'SMOKE 冷启完成 v=' "$LIBRARY"; then
  ok "R13-12 SMOKE 成功/失败双行（失败冷启可检索）"
else
  bad "R13-12 SMOKE 失败行缺失"
fi
# R13-13 哨兵/快照 schema 扩展（LCH-02 根治批，
# 设计 fix_launch_verdict_lch02.md §3.1）：哨兵
# streakStep/suspendedStep + 快照 streakStep 三
# 字段在位；两 struct 各一份自定义 init(from:)
# 且 decodeIfPresent( 恰 21 处（哨兵 7 字段 +
# 快照 14 字段全兜底——承重项：旧版文件缺键不
# 得解码失败回退/整环丢失；增删字段须同步改此
# 计数）；快照导出行附 streakStep=。
# 偿还批四 C-1 改判：三计数（streakStep 声明 2 /
# init 2 / decodeIfPresent 21）改字段级派生对
# 账——两 struct 的声明字段集逐个与其 extension
# 自定义 init 的 forKey 解码集恒等（增删字段时
# 期望随声明派生、缺兜底的字段被点名），每
# struct 自定义 init 恰一份；streakStep 须同在
# 两 struct、suspendedStep 须在哨兵（改判前的
# 字段在位语义全保留）；导出行附 streakStep=
# 的在位查保留。
R1313OUT=$(python3 - "$LAUNCH" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
bad = []
fieldsets = {}
for name in ("LaunchSentinel", "RescueSnapshot"):
    seg = text.split(f"struct {name}: Codable {{", 1)[1] \
        .split("\n}", 1)[0]
    fields = set(re.findall(r"\n    var (\w+):", seg))
    fieldsets[name] = fields
    ext = text.split(f"extension {name} {{", 1)[1] \
        .split("\n}", 1)[0]
    keys = set(re.findall(r"forKey: \.(\w+)", ext))
    if keys != fields:
        bad.append(f"{name} fields!=decodeKeys: "
                   + ",".join(sorted(fields ^ keys)))
    if ext.count("init(from decoder") != 1:
        bad.append(f"{name} custom init count off")
if "streakStep" not in fieldsets["LaunchSentinel"] \
        or "streakStep" not in fieldsets[
            "RescueSnapshot"]:
    bad.append("streakStep not in both structs")
if "suspendedStep" not in fieldsets["LaunchSentinel"]:
    bad.append("suspendedStep missing in sentinel")
print("R13-13 schema census: sentinel "
      f"{len(fieldsets['LaunchSentinel'])} fields / "
      "snapshot "
      f"{len(fieldsets['RescueSnapshot'])} fields, "
      "decodeIfPresent per field")
for b in bad:
    print("R13-13 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1313CODE=$?
echo "$R1313OUT" | sed 's/^/  /'
if [ "$R1313CODE" = 0 ] \
   && grep -qF 'streakStep=\(s.streakStep' "$LAUNCH"; then
  ok "R13-13 哨兵/快照 schema（字段集 == 解码键集逐 struct 派生对账 + 锚步/墓碑字段 + 导出附锚步）"
else
  bad "R13-13 哨兵 schema 扩展缺失或解码兜底不在位"
fi
# R13-14 streak 同一步锚定（LCH-02 根治批 §3.2）：
# judge 段含锚步比对 + 换锚/递增后锚步落盘 +
# 呈现字段同点赋值 + F2 注记（不可分）在行；
# launchDone 清零面含 streak 与 streakStep；
# 救援页 streak 行附锚步呈现。
# 取段沿革：拆分 B12 后 launchDone 随 Library
# 迁 MomentLibrary.swift，LD13 改指 $LIBRARY
# （段锚不变；JUDGE13 已随 R13-9 改指）。
LD13=$(awk '/private func launchDone/,/^    }$/' "$LIBRARY")
if echo "$JUDGE13" | grep -q 'prevStep == s.streakStep' \
   && echo "$JUDGE13" | grep -q '\$0\.streakStep = prevStep' \
   && echo "$JUDGE13" | grep -q 'prevLaunchStreakStep = prevStep' \
   && echo "$JUDGE13" | grep -q '不可分，平台事实' \
   && echo "$LD13" | grep -q '\$0\.streak = 0' \
   && echo "$LD13" | grep -q '\$0\.streakStep = ""' \
   && has '锚步' "$RESCUE"; then
  ok "R13-14 streak 同一步锚定（换锚重计 + launchDone 清锚 + 锚步呈现）"
else
  bad "R13-14 streak 锚定缺失（比对/落盘/清锚/呈现任一不在位）"
fi
# R13-15 suspend/resume 保存恢复对 + 墓碑消费
# （LCH-02 根治批 §3.3）：launchSuspend 先记墓
# 碑再清标、launchResume 读墓碑恢复步名；judge
# 墓碑 warn 行在位且其后 6 行内清墓碑、无
# bootMode 赋值（只留痕不计数，静态核查）。
# 取段沿革：拆分 B12 后 launchSuspend/
# launchResume 随 Library 迁 MomentLibrary
# .swift，两取段改指 $LIBRARY（段锚不变）。
SUSP13=$(awk '/static func launchSuspend/,/^    }$/' "$LIBRARY")
RESU13=$(awk '/static func launchResume/,/^    }$/' "$LIBRARY")
TOMB13=$(echo "$JUDGE13" | grep -A6 '上次加载未完成即退后台')
if echo "$SUSP13" | grep -q 's\.suspendedStep = s\.step' \
   && echo "$RESU13" | grep -q 's\.suspendedStep' \
   && echo "$TOMB13" | grep -q '\$0\.suspendedStep = ""' \
   && ! echo "$TOMB13" | grep -q 'bootMode'; then
  ok "R13-15 suspend/resume 保存恢复对 + 墓碑只留痕不计数"
else
  bad "R13-15 墓碑机制缺失（保存/恢复/消费留痕任一不在位）"
fi
# ── 偿还批四 C-1 机制化（audit_patch_debt §九.4）──
# R13-16 OpsStep 注册两面恒等：OpsStep 声明集与
# effectiveScopeDict 的 steps 键集由代码两侧各自
# 派生后恒等，且同为登记六步——任一面新增/漏登
# 一步即红（B16-21 只逐名查六步在位，第七步静默
# 漏登不红，本条补双向派生恒等）。
R1316OUT=$(python3 - "$OPS" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
seg = text.split("enum OpsStep {", 1)[1].split("\n}", 1)[0]
declared = set(re.findall(r"static let (\w+) =", seg))
fn = text.split("static func effectiveScopeDict", 1)[1]
steps_seg = fn.split('"steps": [', 1)[1].split("]", 1)[0]
scoped = set(re.findall(r"OpsStep\.(\w+):", steps_seg))
want = {"attachTypes", "diagFreezePersist",
        "weatherRefresh", "mathPreheat", "bridge",
        "watchdog"}
bad = []
if declared != want:
    bad.append(f"declared={sorted(declared)}")
if scoped != want:
    bad.append(f"effectiveScope={sorted(scoped)}")
print("R13-16 OpsStep sets: declared="
      + ",".join(sorted(declared))
      + " effectiveScope=" + ",".join(sorted(scoped)))
for b in bad:
    print("R13-16 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1316CODE=$?
echo "$R1316OUT" | sed 's/^/  /'
if [ "$R1316CODE" = 0 ]; then
  ok "R13-16 OpsStep 注册两面恒等（声明集 == effectiveScope 键集 == 登记六步）"
else
  bad "R13-16 OpsStep 注册两面漂移（见上 R13-16 行）"
fi
# R13-17 guard 消费点名普查 + skip 行配对：全部
# isDisabled 消费按步归名，消费集须恰为登记六步
# 减去具名例外 mathPreheat（文件内自述「现无预
# 热调用点、步名先行登记」——例外双向锁：真出
# 现消费点亦红、须回本条改判登记）；MomentApp
# 内四处会话/启动 guard 的「OPS skip step=」证
# 据行须逐个与同窗 isDisabled 调用及其步名配对
# （guard 在位但证据行脱钩、或证据行无 guard，
# 皆红）。R13-7 的 skip 计数 ≥3 自本条起为派生
# 冗余（点名集为真源）。
# 沿革：拆分 B12 后 attachTypes/watchdog 两
# skip 行随 Library 迁 MomentLibrary.swift，
# 配对扫描增收 $LIBRARY 为第三入参拼接（点
# 名集与配对口径不变）。
R1317OUT=$(python3 - "$SRC" "$DIAG" "$LIBRARY" "$HOMEF" <<'PYEOF'
import glob, re, sys
pat = re.compile(
    r"isDisabled\(\s*(?:OpsStep|LaunchStep)\.(\w+)")
consumed = set()
for path in glob.glob("*.swift"):
    consumed |= set(pat.findall(
        open(path, encoding="utf-8").read()))
want = {"attachTypes", "diagFreezePersist",
        "weatherRefresh", "bridge", "watchdog"}
bad = []
if consumed != want:
    bad.append(f"consumed={sorted(consumed)}")
src = open(sys.argv[1], encoding="utf-8").read()
# 沿革：拆分 B4 后 diagFreezePersist 的 skip
# 行随 DiagLog 迁 $DIAG，配对扫描扩读两文件
# （消费点名集本走 glob 全文件、不受影响）。
src += open(sys.argv[2], encoding="utf-8").read()
# 沿革：拆分 B12 后 attachTypes/watchdog 的
# skip 行随 Library 迁 $LIBRARY，配对扫描再
# 扩读第三文件（口径不变）。
src += open(sys.argv[3], encoding="utf-8").read()
# 沿革：拆分 B15 后 weatherRefresh 的 skip
# 行随 ListView 迁 $HOMEF，配对扫描再扩读
# 第四文件（口径不变）。
src += open(sys.argv[4], encoding="utf-8").read()
lines = src.split("\n")
emitted = set()
tok = re.compile(r"(?:OpsStep|LaunchStep)\.(\w+)")
for i, ln in enumerate(lines):
    if "OPS skip step=" in ln:
        lo = max(0, i - 10)
        back = "\n".join(lines[lo:i + 1])
        if "isDisabled(" not in back:
            bad.append(f"skip line {i + 1} unpaired")
            continue
        found = tok.findall("\n".join(lines[i:i + 4]))
        if found:
            emitted.add(found[0])
        else:
            bad.append(f"skip line {i + 1} no step token")
want_skip = {"watchdog", "attachTypes",
             "diagFreezePersist", "weatherRefresh"}
if emitted != want_skip:
    bad.append(f"emitted={sorted(emitted)}")
print("R13-17 guard census: consumed="
      + ",".join(sorted(consumed))
      + " skip-paired=" + ",".join(sorted(emitted)))
for b in bad:
    print("R13-17 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1317CODE=$?
echo "$R1317OUT" | sed 's/^/  /'
if [ "$R1317CODE" = 0 ]; then
  ok "R13-17 guard 消费点名普查（五步真消费 + mathPreheat 例外双向锁 + skip 行逐个配对）"
else
  bad "R13-17 guard 消费普查漂移（见上 R13-17 行）"
fi
# R13-18 judge 决策表：judgePreviousLaunch 段内
# 决策点有序恒等——判定快照先行、加载步分流、
# 同步锚比对、阈值序（≥3 出 notice / ≥2 进安
# 全模式，规格 plan_native_rescue.md S2 定案）、
# ops 源、桥布防源、RESCUE enter 收口，十一个
# 锚点须严格同序在位；ops 路须以 bootMode ==
# .normal 为前置门、streak 路 ≥2 锚后须紧跟
# .safe(streak: newStreak 赋值；墓碑支（退后台
# 留痕）段内不得出现 .safe 赋值（只留痕不计数
# 的决策面）。任一决策源被摘除/换序即红——在
# 位锁逐个查字符串时，整支判定被摘空仍可全绿，
# 本条锁决策链本身。
# 沿革：拆分 B12 后 judgePreviousLaunch 随
# Library 迁 MomentLibrary.swift，入参改指
# $LIBRARY（锚集与顺序口径不变）。
R1318OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
seg = src.split("private func judgePreviousLaunch()",
                1)[1].split("\n    func load()", 1)[0]
anchors = [
    "bootAppliedOps = OpsDirectives.cached()",
    "LaunchStep.isLoadStep(prevStep)",
    "prevStep == s.streakStep",
    "newStreak >= 3",
    "newStreak >= 2",
    'source: "streak"',
    "bootAppliedOps.forceSafeMode",
    'source: "ops"',
    "BridgeSafeModeArmStore.take()",
    'source: "bridge"',
    "RESCUE enter",
]
pos = []
missing = []
for a in anchors:
    i = seg.find(a)
    if i < 0:
        missing.append(a)
    pos.append(i)
bad = []
if missing:
    bad.append("missing=" + "|".join(missing))
elif any(pos[i] >= pos[i + 1]
         for i in range(len(pos) - 1)):
    bad.append("anchor order broken")
if ".safe(streak: newStreak" not in seg[
        pos[4]:pos[5] + 30]:
    bad.append("streak>=2 not bound to safe assign")
pre_ops = seg[max(0, pos[6] - 200):pos[6]]
if "bootMode == .normal" not in pre_ops:
    bad.append("ops path lacks normal-mode gate")
tomb = seg.split("else if !s.suspendedStep.isEmpty",
                 1)[1].split("if bootMode == .normal",
                             1)[0]
if re.search(r"bootMode\s*=\s*\.safe", tomb):
    bad.append("tombstone branch assigns safe mode")
if '$0.suspendedStep = ""' not in tomb:
    bad.append("tombstone not cleared in branch")
print("R13-18 judge anchors: "
      + ("11/11 ordered" if not bad else "BROKEN"))
for b in bad:
    print("R13-18 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1318CODE=$?
echo "$R1318OUT" | sed 's/^/  /'
if [ "$R1318CODE" = 0 ]; then
  ok "R13-18 judge 决策表（十一锚同序 + 阈值绑定 + ops 前置门 + 墓碑支零 safe 赋值）"
else
  bad "R13-18 judge 决策链漂移（见上 R13-18 行）"
fi
# R13-19 LaunchStep 标记普查：声明步集与三标记
# 入口（launchMark/loadStepMark/markScene）的
# 实际标记步集双向恒等——声明了永不推进的步
# （判定面虚设）或标记未声明步（散写回潮）皆
# 红。R13-1 只查步名在枚举内 + 无散写字面量，
# 本条补消费面恒等。
R1319OUT=$(python3 - "$LAUNCH" <<'PYEOF'
import glob, re, sys
text = open(sys.argv[1], encoding="utf-8").read()
seg = text.split("enum LaunchStep {", 1)[1] \
    .split("\n}", 1)[0]
declared = set(re.findall(r"static let (\w+) =", seg))
pat = re.compile(
    r"(?:launchMark|loadStepMark|markScene)"
    r"\(\s*(?:self\.)?LaunchStep\.(\w+)")
marked = set()
for path in glob.glob("*.swift"):
    marked |= set(pat.findall(
        open(path, encoding="utf-8").read()))
bad = []
if declared != marked:
    bad.append(f"declared={sorted(declared)} "
               f"marked={sorted(marked)}")
print(f"R13-19 LaunchStep census: {len(declared)} "
      "declared / " + f"{len(marked)} marked")
for b in bad:
    print("R13-19 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1319CODE=$?
echo "$R1319OUT" | sed 's/^/  /'
if [ "$R1319CODE" = 0 ]; then
  ok "R13-19 LaunchStep 标记普查（声明集 == 三入口标记集，双向恒等）"
else
  bad "R13-19 LaunchStep 标记普查漂移（见上 R13-19 行）"
fi

echo "[14] 拖拽按压引擎（0.9.47 第二轮根治 + 0.9.49 第三轮增补，定案 fix_drag_pickup_round2.md / audit_drag_pickup_round3.md）"
# J14-1 单识别器：全工程（主文件 + 引擎文件）代码
# 行中 UILongPressGestureRecognizer( 恰一处——每行
# 一枚识别器的旧结构整段已删，不得以任何形式回潮。
n_lp=$(cat "$SRC" "$DRAG" | grep -v '^[[:space:]]*//' \
       | grep -c 'UILongPressGestureRecognizer(')
if [ "$n_lp" = 1 ] && has 'final class DragPressEngine' "$DRAG" \
   && has 'static func engine(for' "$DRAG" \
   && has 'struct DragPressAnchor' "$DRAG"; then
  ok "J14-1 按压引擎单识别器（引擎/锚点在独立文件）"
else
  bad "J14-1 长按识别器计数=$n_lp（应 1）或引擎符号缺失"
fi
# J14-2 旧路零残留：DragPickupInstaller 定义与调
# 用在代码行中零命中（只许注释提及沿革）。
if ! cat "$SRC" "$DRAG" | grep -v '^[[:space:]]*//' \
     | grep -q 'DragPickupInstaller'; then
  ok "J14-2 旧 DragPickupInstaller 零残留（代码行）"
else
  bad "J14-2 旧 DragPickupInstaller 仍有代码残留"
fi
# J14-3 行级长按竞争清零：BlockRow 段内无
# .contextMenu（UIContextMenuInteraction 与拾起同
# 抢长按）；CardMenuGesture 已整段退役（0.9.49：
# 卡片改走引擎拾起、菜单骑拾起），全工程代码行
# 零残留（只许注释提及沿革）。
# 取段沿革：拆分 B13 后 BlockRow 随编辑器
# 视图族迁 $EVIEW，BROW 改指新文件（J14-3/
# J14-10 锁内容不变）。
BROW=$(awk '/^struct BlockRow/,/^struct EditorView/' "$EVIEW")
if ! echo "$BROW" | grep -v '^[[:space:]]*//' \
     | grep -q '\.contextMenu' \
   && ! cat "$SRC" "$DRAG" | grep -v '^[[:space:]]*//' \
     | grep -q 'CardMenuGesture'; then
  ok "J14-3 BlockRow 无 .contextMenu 竞争、CardMenuGesture 零残留"
else
  bad "J14-3 BlockRow 仍有 .contextMenu 或 CardMenuGesture 残留"
fi
# J14-4 仲裁姿态（0.9.49 全放开）：与全部识别器并
# 行（引擎降为纯计时+位移判定，Web 按压计时器同
# 构）+ 命中过滤 + disarmed 留痕三件齐备。
if has 'shouldRecognizeSimultaneouslyWith' "$DRAG" \
   && has 'return gr === recognizer' "$DRAG" \
   && has 'shouldReceive touch' "$DRAG" \
   && has 'DRAG press disarmed' "$DRAG"; then
  ok "J14-4 并行全放开 + 命中过滤 + disarmed 留痕在位"
else
  bad "J14-4 引擎仲裁接法缺件（并行/过滤/留痕）"
fi
# J14-5 全链打点：attached/target（引擎侧）与
# pickup/menu show（行侧）、drop/cancel（引擎侧）
# 五点齐备——真机一次导出可定位死点。
# 打点腿沿革：拆分 B13 后行侧两打点（pickup/
# menu show）随 BlockRow 迁 $EVIEW，改指新
# 文件（锁内容不变）。
if has 'DRAG engine attached' "$DRAG" \
   && has 'DRAG press target' "$DRAG" \
   && has 'DRAG drop id=' "$DRAG" \
   && has 'DRAG cancel id=' "$DRAG" \
   && has 'DRAG pickup id=' "$EVIEW" \
   && has 'DRAG menu show id=' "$EVIEW"; then
  ok "J14-5 拖拽全链打点五点齐备"
else
  bad "J14-5 拖拽打点缺失（下轮真机将无从定位）"
fi
# J14-6 菜单改由拾起呈现：blockMenuBlockId 状态 +
# 呈现层 + 拾起置位三点齐备（旧 contextMenu 项集的
# 行为等价承接面）。
# 取点沿革：拆分 B13 后呈现层/置位/面板三点
# 随 BlockRow/EditorView 迁 $EVIEW，改指新
# 文件；状态点（EditorModel）留 $SRC。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has '@Published var blockMenuBlockId' "$EMODEL" \
   && has 'private var blockMenuLayer' "$EVIEW" \
   && has 'editor.blockMenuBlockId = block.id' "$EVIEW" \
   && has 'func blockMenuPanel' "$EVIEW"; then
  ok "J14-6 类型转换菜单由拾起呈现（状态/呈现/置位齐备）"
else
  bad "J14-6 拾起菜单承接面缺失"
fi
# J14-7 构建接入：MomentDrag.swift 在构建脚本的
# primary 轮与链接行中在位（漏接 = 符号缺失构建红，
# 此断言锁其存在性口径）。
if grep -q 'MomentDrag.swift' "$SH" \
   && grep -q 'primary-file "$HERE/MomentDrag.swift"' "$SH" \
   && grep -q '"$OUT/drag.o"' "$SH"; then
  ok "J14-7 MomentDrag.swift 构建接入（primary + drag.o 链接）"
else
  bad "J14-7 构建脚本未接入 MomentDrag.swift"
fi
# J14-8 参数未动（0.9.49 红线）：拾起时长与按压期
# 位移容忍与 Web 逐项等值，不许以放宽参数掩盖真
# 因（audit_drag_pickup_round3 五.2）。
if has 'minimumPressDuration = 0.48' "$DRAG" \
   && has 'allowableMovement = 10' "$DRAG"; then
  ok "J14-8 拾起参数 0.48s/10pt 未动（Web 等值）"
else
  bad "J14-8 拾起参数被改动（0.48/10 为规格值）"
fi
# J14-9 全状态打点补全（0.9.49 补 0.9.47 留痕洞）：
# handle 入口状态行（state/ms/disp）+ began orphan
# + 无行命中留痕三件齐备——未拾起即失败也必须可
# 指认死法。
if has 'DRAG press state=' "$DRAG" \
   && has 'DRAG began orphan' "$DRAG" \
   && has 'DRAG press norow' "$DRAG" \
   && has 'DRAG press reject button' "$DRAG"; then
  ok "J14-9 全状态打点补全（state 行/orphan/拒绝路径）"
else
  bad "J14-9 状态打点缺件（下轮真机将重回盲区）"
fi
# J14-10 卡片武装（0.9.49，用户纠正口径）：BlockRow
# 的 dragAllowed 不再按卡型 disarm；拾起置位卡菜单
# （cardMenuBlockId）与选区收敛在行侧在位。
if ! echo "$BROW" | grep -v '^[[:space:]]*//' \
     | grep -q 'if isCardType { return false }' \
   && echo "$BROW" | grep -q 'editor.cardMenuBlockId = block.id' \
   && echo "$BROW" | grep -q 'convergeSelectionOnPickup'; then
  ok "J14-10 卡片块武装 + 卡菜单骑拾起 + 拾起收敛选区"
else
  bad "J14-10 卡片武装缺件（dragAllowed/卡菜单置位/收敛）"
fi
# J14-11 文本拖放关闭（0.9.49）：BlockTextView 关
# dragInteraction（lift 不再与拾起争）+ EditorModel
# 收敛函数在位。沿革：拆分 B10 后关闭腿随
# BlockTextView 迁 MomentEditorText.swift，改指
# $ETEXT（锁内容不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'tv.textDragInteraction?.isEnabled = false' "$ETEXT" \
   && has 'func convergeSelectionOnPickup' "$EMODEL"; then
  ok "J14-11 文本拖放 lift 关闭 + 收敛函数在位"
else
  bad "J14-11 文本拖放处置缺件（dragInteraction/收敛）"
fi
# J14-12 拾起行底恒常态（0.9.50 根治，定案
# fix_drag_pickup_visual.md）：rowBackground 函数
# 体内零 draggingId、零 glassTint——拖动态行盒换
# 底是「卡片拾起多出白色背景块」的根因（image/
# gallery 面在行盒内内缩 36pt、行盒底外凸成板；
# 文本块行盒即面亦凭空多一层白板），拾起反馈只
# 许由 LiftFrame + 缩放承担，此写法不得回潮。
ROWBG=$(echo "$BROW" | awk '/private var rowBackground/,/^    }/')
if [ -n "$ROWBG" ] \
   && ! echo "$ROWBG" | grep -q 'draggingId' \
   && ! echo "$ROWBG" | grep -q 'glassTint'; then
  ok "J14-12 拾起行底恒常态（rowBackground 无拖动态换底）"
else
  bad "J14-12 rowBackground 仍有拖动态换底（拾起白板将回潮）"
fi

echo "[15] 新建过渡第二轮根治（0.9.48，定案 fix_new_note_transition_round2.md）"
# T15-1 归组版本缓存（治 S1 趟基数）：缓存包装 +
# assembleGroups 在位；版本 bump 写点全集计数锁定
# （touchMemos = 定义 1 + 写点 6（R2/R3 批新增
# prepareNormalStart 清列表复位一处，见
# impl_rescue_r2r3.md；feat_recycle_bin 随孤儿
# 直删 remove() 尾巴清零删除其写点一处 7→6）、
# touchManifest = 定义 1 + 写点 4（原 3 +
# step5 改判 +1，见下沿革）——漏一处 bump
# 即归组过期）。
# 沿革：拆分 B12 后 bump 写点全集与 memosVersion
# 随 Library 迁 MomentLibrary.swift，两计数与
# 版本腿改指 $LIBRARY（基数不变）；assemble-
# Groups/groupsCache 消费面在 $SRC 不动。
# 改判（fix_gc_scene_step5_adjudicate）：
# touchManifest 写点 +1（定删回收注册表同摘
# 的版本 bump，写点 3→4、总数 4→5）——新突
# 变点带 bump 同步入集，锁意图（漏 bump 即
# 红）不变。
n_tm=$(grep -c 'touchMemos()' "$LIBRARY")
n_tf=$(grep -c 'touchManifest()' "$LIBRARY")
if has 'private func assembleGroups' "$HOMEF" \
   && has 'groupsCache.key == key' "$HOMEF" \
   && has 'private(set) var memosVersion' "$LIBRARY" \
   && [ "$n_tm" = 7 ] && [ "$n_tf" = 5 ]; then
  ok "T15-1 归组按版本缓存（bump 写点全集 memos 6 + manifest 4）"
else
  bad "T15-1 归组缓存缺失或 bump 计数漂移（memos=$n_tm 应 7、manifest=$n_tf 应 5）"
fi
# T15-2 parseISO 共享 formatter（治 S1 单价）：Clock
# 段内 formatter 构造恰两处（两形态预建），且经锁。
CLK=$(awk '/^enum Clock/,/^}/' "$SRC")
n_fmt=$(echo "$CLK" | grep -c 'ISO8601DateFormatter()')
if [ "$n_fmt" = 2 ] && has 'isoFull' "$SRC" \
   && has 'isoLock' "$SRC"; then
  ok "T15-2 parseISO 共享 formatter（构造恰 2、锁串行）"
else
  bad "T15-2 formatter 构造=$n_fmt（应 2）或共享实例/锁缺失"
fi
# T15-3 头像离开首帧同步路径（治 S1 触发源）：
# loadAvatar 段内为后台队列读 + 在途去重 + CREATE
# avatar 打点，段内不得再有主线程同步回写形态。
# 取段沿革：拆分 B12 后 loadAvatar 随 Library
# 迁 MomentLibrary.swift，AVT 改指 $LIBRARY。
AVT=$(awk '/func loadAvatar/,/^    }/' "$LIBRARY")
if echo "$AVT" | grep -q 'DispatchQueue.global' \
   && echo "$AVT" | grep -q 'avatarLoadsInFlight' \
   && echo "$AVT" | grep -q 'CREATE avatar'; then
  ok "T15-3 loadAvatar 异步化（后台读/在途去重/回写主线程）"
else
  bad "T15-3 loadAvatar 仍同步或去重/打点缺失"
fi
# T15-4 首帧发布收敛（治 S2）：menuPanel 惰性门 +
# headerW 独立量测通道；EditorUI 的 headerW 发布
# 通道零残留（代码行无 ui.headerW）。
# 沿革：拆分 B13 后 EditorUI/HeaderMeasure
# 随编辑器视图族迁 MomentEditorView.swift，
# 三腿改指 $EVIEW（锁内容不变）。
if has '@Published var menuBuilt' "$EVIEW" \
   && has 'if ui.menuBuilt {' "$EVIEW" \
   && has 'final class HeaderMeasure' "$EVIEW" \
   && ! echo "$CODE" | grep -q 'ui\.headerW'; then
  ok "T15-4 menuPanel 惰性 + headerW 自消费通道（旧发布通道零残留）"
else
  bad "T15-4 惰性门/量测通道缺失或 ui.headerW 残留"
fi
# T15-5 认领成功校验（治 S4）：claimInitialFocus +
# recordCreateClaim + 有界计数在位；旧「尝试前清
# 旗」形态零残留。沿革：拆分 B10 后 claimInitial-
# Focus 随 BlockTextView 迁 MomentEditorText
# .swift，首腿改指 $ETEXT（锁内容不变；create-
# ClaimAttempts 的 has 腿由模型侧在位恒立）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func claimInitialFocus' "$ETEXT" \
   && has 'func recordCreateClaim' "$EMODEL" \
   && has 'createClaimAttempts' "$EMODEL" \
   && ! echo "$CODE" | grep -q 'if initialClaim { editor?.wantsInitialFocus = false }'; then
  ok "T15-5 落焦认领校验 + 有界重试（旧静默清旗零残留）"
else
  bad "T15-5 认领校验缺失或旧清旗形态残留"
fi
# T15-6 CREATE 分段打点七点齐全：dest/listpass/
# avatar/claim/kb/settle 六行 + bodypass 计数入口。
# 沿革：拆分 B12 后 CREATE avatar 打点随
# Library（loadAvatar）迁 MomentLibrary
# .swift，该腿改指 $LIBRARY；余六腿在 $SRC。
# 沿革：拆分 B14 后 dest/claim/kb/settle/
# bodypass 五腿随 EditorModel 迁 Moment-
# EditorModel.swift，改指 $EMODEL（dest 在
# $SRC 仅余注释提及、日志本体在新文件）；
# listpass 腿留 $SRC 不动。
if has 'CREATE dest' "$EMODEL" && has 'CREATE listpass' "$HOMEF" \
   && has 'CREATE avatar' "$LIBRARY" && has 'CREATE claim' "$EMODEL" \
   && has 'CREATE kb' "$EMODEL" && has 'CREATE settle' "$EMODEL" \
   && has 'traceBodyPasses' "$EMODEL"; then
  ok "T15-6 CREATE 打点七点齐全（dest/listpass/avatar/claim/kb/settle/bodypass）"
else
  bad "T15-6 CREATE 打点缺项（下轮真机将无从定案）"
fi
# T15-7 focus 段口径修复：未记基点输出 na（取代旧
# 巨值/-1），settle 总账函数在位。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has '"na"' "$EMODEL" && has 'func logCreateSettle' "$EMODEL" \
   && has 'func traceMs' "$EMODEL"; then
  ok "T15-7 分段未记基点输出 na + settle 总账在位"
else
  bad "T15-7 traceMs/settle 缺失（focus 段巨值缺陷未修）"
fi
# T15-8 键盘编排（治 S3）：内容层键盘安全区免疫 +
# 落定底距通道在位，单列底距账含 kbPad。
# 沿革：拆分 B13 后三腿随 EditorView 迁
# MomentEditorView.swift，改指 $EVIEW（锁
# 内容不变）。
if has 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEW" \
   && has 'func settleKbPad' "$EVIEW" \
   && has '40 + ui.kbPad' "$EVIEW"; then
  ok "T15-8 编辑区键盘免疫 + kbPad 落定一次应用"
else
  bad "T15-8 键盘免疫/落定底距缺失"
fi

echo "[16] MCP 桥 M1+M2（连通 + 语义读写/运维动作，方案 plan_app_mcp_bridge.md，M2 定案 impl_bridge_m2.md）"
# B16-1 桥六文件 + 中继在位，构建名单/链接行齐全
# （build-app2.sh 桥六遍 .o 全在链接行）。
bridgefiles=1
for f in "$BPROTO" "$BTRANS" "$BRIDGE" "$BTOOLS" \
         "$BOPS" "$BSET" "$RELAY"; do
  [ -f "$f" ] || bridgefiles=0
done
if [ "$bridgefiles" = 1 ] \
   && has 'class BridgeRoom' "$RELAY" \
   && has 'bridge_protocol.o' "$SH" \
   && has 'bridge_transport.o' "$SH" \
   && has 'bridge_tools.o' "$SH" \
   && has 'bridge_ops.o' "$SH" \
   && has 'bridge_settings.o' "$SH" \
   && has '"$OUT/bridge.o"' "$SH"; then
  ok "B16-1 桥六文件 + 中继在位、构建六遍与链接行齐全"
else
  bad "B16-1 桥文件/中继缺失或构建名单不全"
fi
# B16-2 默认关 + 凭据落点：开关读 UserDefaults
# bridgeEnabled（缺省 false）；配对凭据类键只许
# 出现在 Keychain 段，UserDefaults 调用零混入。
if has 'forKey: "bridgeEnabled"' "$BRIDGE" \
   && has 'setEnabled' "$BRIDGE" \
   && has 'bridge.setEnabled' "$BSET" \
   && ! grep -E 'UserDefaults[^)]*(pairingId|scopes|clientKey)' \
        "$BRIDGE" "$BPROTO" "$BTRANS" "$BTOOLS" \
        "$BOPS" "$BSET" >/dev/null 2>&1; then
  ok "B16-2 默认关在位、凭据零 UserDefaults"
else
  bad "B16-2 默认关/凭据落点不对"
fi
# B16-3 工具集边界（M3a 改写，U3 批增补，
# 快照恢复批再增补，M3c 批再增补）：
# 协议清单 43 件逐名在 BPROTO（M2 的 22 +
# 在席 4 + uitest 4 + rescue_arm_safe_mode 1
# + M3a 场景 3 + 量测 1 + metrics_drag_trace
# 1 + backup_restore_snapshot 1 + M3c 运维
# 命令 4 + M3c 救援 2）；正文级 4 名（待端到端加密专项评
# 审，方案 §12.1/附录 B.3）在桥文件与中继的
# 代码行零注册（注释提及不算，与 [2] 的代码
# 行口径一致）。
toolsok=1
for t in bridge_status app_state diag_tail \
         diag_search notes_list notes_search notes_get \
         ops_get_effective ops_get_sources ops_refresh \
         ops_validate ops_command_preview \
         ops_command_issue ops_command_revoke \
         ops_command_status rescue_status \
         rescue_try_normal_start rescue_arm_safe_mode \
         rescue_clear_caches rescue_open_readonly \
         settings_get \
         settings_set_language settings_set_toggle \
         settings_clear_weather_key notes_soft_delete \
         notes_restore_deleted notes_delete_permanent \
         editor_delete_block editor_move_block \
         editor_open editor_get_state \
         editor_focus_block editor_save_now \
         uitest_list_surfaces uitest_run \
         uitest_get_result uitest_measure \
         scenarios_list scenarios_run \
         scenarios_get_result metrics_create_settle \
         metrics_drag_trace backup_restore_snapshot; do
  grep -q "\"$t\"" "$BPROTO" || toolsok=0
done
bcode=$(grep -v '^[[:space:]]*//' "$BPROTO" "$BTRANS" \
        "$BRIDGE" "$BTOOLS" "$BOPS" "$BSET" "$RELAY")
forbidok=1
for t in notes_create editor_insert_block \
         editor_update_block editor_set_block_type; do
  echo "$bcode" | grep -q "\"$t\"" && forbidok=0
done
if [ "$toolsok" = 1 ] && [ "$forbidok" = 1 ]; then
  ok "B16-3 工具清单 43 件齐全、正文级未评审工具零注册"
else
  bad "B16-3 工具清单漂移或未开放工具混入注册"
fi
# B16-4 BRIDGE 打点清单（方案 §9.5）：start/state/
# pairing_started/paired/tool/tools_rejected/
# ops_refresh/revoked/error 齐全。
if has 'BRIDGE start enabled=' "$BRIDGE" \
   && has 'BRIDGE state ' "$BRIDGE" \
   && has 'BRIDGE pairing_started fp=' "$BRIDGE" \
   && has 'BRIDGE paired scopes=' "$BRIDGE" \
   && has 'BRIDGE tool ' "$BRIDGE" \
   && has 'BRIDGE tools_rejected reason=ops_disabled' "$BRIDGE" \
   && has 'BRIDGE error code=' "$BRIDGE" \
   && has 'BRIDGE revoked via=' "$BRIDGE" \
   && has 'BRIDGE ops_refresh source=' "$BOPS"; then
  ok "B16-4 BRIDGE 打点清单齐全"
else
  bad "B16-4 BRIDGE 打点缺项"
fi
# B16-5 OPS guard：桥步名登记 + 协调器启动消费
# isDisabled(OpsStep.bridge)；安全模式受限分发在位。
if has 'static let bridge = "MCP桥"' "$OPS" \
   && has 'isDisabled(OpsStep.bridge)' "$BRIDGE" \
   && has 'safe_mode_limited' "$BTOOLS"; then
  ok "B16-5 桥步 OPS guard + 安全模式受限分发在位"
else
  bad "B16-5 桥步 guard/受限分发缺失"
fi
# B16-6 OPS 三层回读源：bootApplied 快照（判定入
# 口落点）+ 三层键 + effectiveFrom=next_launch。
# 沿革：拆分 B12 后 bootAppliedOps 快照随
# Library 迁 MomentLibrary.swift，两腿改指
# $LIBRARY（锁内容不变）。
if has 'bootAppliedOps' "$LIBRARY" \
   && has 'bootAppliedOps = OpsDirectives.cached()' "$LIBRARY" \
   && has '"bootApplied"' "$BOPS" \
   && has '"currentCache"' "$BOPS" \
   && has '"lastFetch"' "$BOPS" \
   && has '"next_launch"' "$BOPS" \
   && has 'fetchWithOutcome' "$OPS"; then
  ok "B16-6 OPS 三层回读 + bootApplied 快照 + refresh 逐源结果在位"
else
  bad "B16-6 三层回读/bootApplied/逐源结果缺失"
fi
# B16-7 设置接线：Sub.bridge + 桥行 + 二级页。
if has 'case .bridge' "$SETVIEWS" \
   && has '"settings.bridge"' "$SETVIEWS" \
   && has 'BridgeSettingsView()' "$SETVIEWS" \
   && has 'struct BridgeSettingsView' "$BSET"; then
  ok "B16-7 设置页桥行 + 二级页接线在位"
else
  bad "B16-7 设置接线缺失"
fi
# B16-8 配对身份稳定 + 待配对会话落盘（根治，
# 定案 fix_bridge_pairing_state.md）：pending
# 会话存 Keychain（pendingPairingId 落点）；开始
# 配对先查已 paired 守卫与 pending 复用，未过期
# 不得新铸 pid。
if has 'var pendingPairingId' "$BRIDGE" \
   && has 'kcSet("pendingPairingId"' "$BRIDGE" \
   && has 'persistPending(session)' "$BRIDGE" \
   && has 'connectNow(reason: "begin_guard")' "$BRIDGE" \
   && has 'begin_resume' "$BRIDGE" \
   && has 'func dropPending' "$BRIDGE" \
   && has 'clearPendingPairing' "$BRIDGE"; then
  ok "B16-8 待配对会话落盘 + 身份不轮换守卫在位"
else
  bad "B16-8 会话落盘/身份守卫缺失"
fi
# B16-9 状态校准时点 + 先问中继再谈过期（根治
# 同案）：revalidatePairing 单点在位且调用点
# ≥4（启动/开关/回前台/开始配对/设置页）；设置
# 页 onAppear 接线；queryPairingStatus 内
# pair/status 查询行必须在本地过期日志行之前
# （本地时钟不得抢先判死）。
seg=$(sed -n '/private func queryPairingStatus/,/private func finishPairing/p' "$BRIDGE")
qpos=$(echo "$seg" | grep -n 'pair/status' | head -1 | cut -d: -f1)
epos=$(echo "$seg" | grep -n 'BRIDGE pairing_expired' | head -1 | cut -d: -f1)
if has 'func revalidatePairing' "$BRIDGE" \
   && has 'bridge.revalidatePairing()' "$BSET" \
   && [ "$(grep -c 'revalidatePairing()' "$BRIDGE")" -ge 4 ] \
   && [ -n "$qpos" ] && [ -n "$epos" ] \
   && [ "$qpos" -lt "$epos" ] \
   && has 'identity.pairingId = p.id' "$BRIDGE" \
   && has 'connectNow(reason: "paired")' "$BRIDGE"; then
  ok "B16-9 校准时点齐全 + 先问中继 + 落盘连接同点"
else
  bad "B16-9 校准时点/查询次序/同点落盘缺失"
fi
# B16-10 能力门（M2）：分发器 write/ops 两集合 +
# scope_denied 前置拦截双分支；中继同表门 +
# 写面超时 30s。
if has 'static let writeScopeTools' "$BTOOLS" \
   && has 'static let opsScopeTools' "$BTOOLS" \
   && [ "$(grep -c 'code: "scope_denied"' "$BTOOLS")" -ge 2 ] \
   && has 'WRITE_SCOPE_TOOLS' "$RELAY" \
   && has 'WRITE_TIMEOUT_MS = 30000' "$RELAY"; then
  ok "B16-10 能力门双层（write/ops 集合 + scope_denied + 中继同表/写超时）"
else
  bad "B16-10 能力门缺失或中继门不同步"
fi
# B16-11 两段提交（M2，方案 §7.3）：twoStageTools
# + actionToken 签发 + confirmation_required；
# 永删段 confirmMemoId 逐字校验。
if has 'static let twoStageTools' "$BTOOLS" \
   && has '"actionToken": token' "$BTOOLS" \
   && has 'code: "confirmation_required"' "$BTOOLS" \
   && grep -qF 'args["confirmMemoId"] as? String == id' "$BTOOLS"; then
  ok "B16-11 两段提交（令牌绑定 + confirmation_required + 永删 id 逐字校验）"
else
  bad "B16-11 两段提交机制缺失"
fi
# B16-12 快照先行（M2，方案 §9.3）：只读 FFI 句
# 柄直调 exportBackup 落 bridge-snapshots；桥六
# 文件 exportZip( 零出现（不污染备份新鲜度）。
if has 'openReadonly' "$BTOOLS" \
   && has 'exportBackup' "$BTOOLS" \
   && has 'bridge-snapshots' "$BTOOLS" \
   && ! grep -q 'exportZip(' "$BPROTO" "$BTRANS" \
        "$BRIDGE" "$BTOOLS" "$BOPS" "$BSET"; then
  ok "B16-12 写前快照只读直调 + 桥内零 exportZip"
else
  bad "B16-12 快照链缺失或桥内混入 exportZip"
fi
# B16-13 幂等与守卫（M2）：paramsHash 同口径、
# 幂等冲突/修订冲突错误码、guardedMemo docHash
# 守卫在位。
if has 'static func paramsHash' "$BTOOLS" \
   && has 'code: "idempotency_conflict"' "$BTOOLS" \
   && has 'code: "revision_conflict"' "$BTOOLS" \
   && has 'func guardedMemo' "$BTOOLS"; then
  ok "B16-13 幂等回放/冲突 + docHash 守卫在位"
else
  bad "B16-13 幂等/守卫机制缺失"
fi
# B16-14 安全模式受限集（M2，方案 §9.6 八件逐
# 名；M3c 改判九件：rescue_open_readonly 入
# 集——出安全模式方向的救援动作、与 try_
# normal 同族，其语境只在安全模式、不入集
# 永不可达；运维命令签发/撤销与清缓存仍在
# 集外，见 feat_bridge_m3c.md）；try_normal
# 桥路径：非安全模式拒绝 + via=bridge 标记
# + 救援动作留痕同点。
safeset=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLS" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort | tr '\n' ' ')
if [ "$safeset" = "app_state bridge_status diag_search diag_tail ops_get_effective ops_refresh rescue_open_readonly rescue_status rescue_try_normal_start " ] \
   && has 'code: "not_in_safe_mode"' "$BOPS" \
   && has 'RESCUE action normal-retry via=bridge' "$BOPS" \
   && has 'recordRescueAction("normal-retry")' "$BOPS"; then
  ok "B16-14 受限集九件（§9.6 八件 + M3c 只读打开）+ try_normal 桥路径留痕"
else
  bad "B16-14 受限集漂移或 try_normal 路径缺失"
fi
# B16-15 清单三方一致（仓内两侧）：BPROTO
# toolNames 与中继 TOOLS 名集合 diff 为空且同
# 为 43 件（连接器 ALLOWED_TOOLS 已由快照恢
# 复批同步 backup_restore_snapshot、M3c 批
# 同步运维命令四件与救援两件，仓外不查）。
# manifestHash 注记：f03d9c45…（sha256(
# "2025-06-18|" + 43 名排序连接)，运行时两
# 边计算对账）。
protonames=$(sed -n '/static let toolNames/,/\]/p' "$BPROTO" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort)
relaynames=$(awk '/^const TOOLS = \[/{f=1} f{print} f&&/^\];/{exit}' "$RELAY" \
  | grep -o 'name: "[a-z_]*"' | sed 's/name: "//; s/"$//' | sort)
if [ "$protonames" = "$relaynames" ] \
   && [ "$(echo "$protonames" | wc -l | tr -d ' ')" = 43 ]; then
  ok "B16-15 App/中继工具清单一致（43 件，diff 空）"
else
  bad "B16-15 App/中继工具清单不一致"
fi
# B16-16 设置写白名单（M2）：toggleRegistry 只
# 含 diagAutodel；天气 key 只有清（removeObject
# 自填覆盖）无写——桥六文件 weatherKey_ 仅此一
# 处落点。
tgset=$(sed -n '/static let toggleRegistry/,/\]/p' "$BTOOLS" \
  | grep -o '"[a-zA-Z_]*"' | tr -d '"')
wkline=$(grep -h 'weatherKey_' "$BPROTO" "$BTRANS" \
  "$BRIDGE" "$BTOOLS" "$BOPS" "$BSET")
if [ "$tgset" = "diagAutodel" ] \
   && [ "$(echo "$wkline" | wc -l | tr -d ' ')" = 1 ] \
   && echo "$wkline" | grep -q 'forKey: "weatherKey_"'; then
  ok "B16-16 开关白名单仅 diagAutodel + 天气 key 只清不写"
else
  bad "B16-16 设置写白名单漂移或出现经桥写天气 key 路径"
fi
# B16-17 布防入册机制（M2 §7.3 接线批）：
# rescue_arm_safe_mode 同在 ops 能力集、两段
# 集、数据写管线集（幂等辖面）；处理器在
# BOPS（标记写 + Diag 登记行 + next_launch 口
# 径 + arm_write_failed 码）；中继 OPS 集同
# 名在位；受限集不收由 B16-14 的八件精确集
# 合断言守恒（本条只作显式负查）。
OPSEG=$(sed -n '/static let opsScopeTools/,/\]/p' "$BTOOLS")
TSSEG=$(sed -n '/static let twoStageTools/,/\]/p' "$BTOOLS")
DWSEG=$(sed -n '/static let dataWriteTools/,/\])/p' "$BTOOLS")
SLSEG=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLS")
if echo "$OPSEG" | grep -q '"rescue_arm_safe_mode"' \
   && echo "$TSSEG" | grep -q '"rescue_arm_safe_mode"' \
   && echo "$DWSEG" | grep -q '"rescue_arm_safe_mode"' \
   && ! echo "$SLSEG" | grep -q '"rescue_arm_safe_mode"' \
   && has 'func rescueArmSafeMode' "$BOPS" \
   && has 'RESCUE arm set id=' "$BOPS" \
   && has '"next_launch"' "$BOPS" \
   && has 'code: "arm_write_failed"' "$BOPS" \
   && has '"rescue_arm_safe_mode"' "$RELAY" \
   && grep -q 'OPS_SCOPE_TOOLS = new Set(\[.*rescue_arm_safe_mode' "$RELAY"; then
  ok "B16-17 布防入册（ops/两段/幂等三集 + 处理器 + 中继同表 + 受限集不收）"
else
  bad "B16-17 布防入册机制缺失或集合漂移"
fi
# B16-18 桥稳定性·App 侧（fix_bridge_stability）：
# 传输层代次作用域（迟到回调验代次、旧代不碰新
# 连接状态）+ 前台 5s 探活 + 路径看门狗 + 用户可
# 见触发重置退避 + 连接生命周期打点（connect /
# session down 带 reason 与时长）；sendPing 旧死
# 方法零残留。
if has 'private var generation' "$BTRANS" \
   && has 'guard gen == self.generation' "$BTRANS" \
   && has 'reason: "send_error"' "$BTRANS" \
   && ! has 'func sendPing' "$BTRANS" \
   && has 'func probeLiveness' "$BRIDGE" \
   && has 'probe_timeout' "$BRIDGE" \
   && has 'NWPathMonitor' "$BRIDGE" \
   && has 'connectNow(reason: "path")' "$BRIDGE" \
   && has 'if reason != "backoff" { backoffAttempt = 0 }' "$BRIDGE" \
   && has 'BRIDGE connect reason=' "$BRIDGE" \
   && has 'BRIDGE session down reason=' "$BRIDGE"; then
  ok "B16-18 桥稳定性 App 侧（代次传输 + 前台探活 + 路径看门狗 + 退避重置 + 生命周期打点）"
else
  bad "B16-18 桥稳定性 App 侧机制缺失"
fi
# B16-19 桥稳定性·中继侧（fix_bridge_stability）：
# 选连按 epoch/新鲜度 + 逐 socket lastSeenAt 僵
# 尸判定 + pending 按连接打标隔离 + webSocketError
# 处理器 + 等设备短窗 + alarm 僵尸回收；no-device
# 回码带 retryable。
if has 'STALE_SOCKET_MS' "$RELAY" \
   && has 'WAIT_DEVICE_MS' "$RELAY" \
   && has 'att.lastSeenAt' "$RELAY" \
   && has 'entry.ws === ws' "$RELAY" \
   && has 'failPendingFor' "$RELAY" \
   && has 'webSocketError' "$RELAY" \
   && has 'setAlarm' "$RELAY" \
   && has '"no live device connection", true' "$RELAY"; then
  ok "B16-19 桥稳定性中继侧（选连/僵尸判定/pending 隔离/等设备窗/alarm 回收）"
else
  bad "B16-19 桥稳定性中继侧机制缺失"
fi
# B16-20 桥续连根治（fix_bridge_reconnect_flow）：
# R1 会话恢复令牌（App：Keychain 同级落盘 +
# resume 首帧 + challenge 持留/补答 + resume
# ok/fallback 打点 + 吊销清令牌；中继：只存
# sha256 + 常时比对 + completeAuth 轮换下发 +
# resume_rejected 回退）+ R2 ping/presence 段存
# 储调用零残留 + A2 探活三修正（connected 门 /
# pong 即结案 / 判定窗 2s）+ A3 scopes 变化才写。
PROBESEG=$(sed -n '/private func probeLiveness/,/^    }$/p' "$BRIDGE")
PINGSEG=$(sed -n '/control === "ping"/,/^      }$/p' "$RELAY")
PRESSEG=$(sed -n '/presence \/ incident_hint/,/return;/p' "$RELAY")
if has 'kcGet("resumeToken")' "$BRIDGE" \
   && has 'func clearResumeToken' "$BRIDGE" \
   && has '"moment.control": "resume"' "$BRIDGE" \
   && has 'resumeInFlight' "$BRIDGE" \
   && has 'heldChallengeNonce' "$BRIDGE" \
   && has 'func answerChallenge' "$BRIDGE" \
   && has 'BRIDGE resume ok' "$BRIDGE" \
   && has 'BRIDGE resume fallback' "$BRIDGE" \
   && has 'if granted != identity.scopes' "$BRIDGE" \
   && has 'func finishProbeIfSatisfied' "$BRIDGE" \
   && echo "$PROBESEG" | grep -q 'linkState == "connected"' \
   && echo "$PROBESEG" | grep -qF '.now() + 2' \
   && has 'RESUME_TTL_MS' "$RELAY" \
   && has 'resumeTokenHash' "$RELAY" \
   && has 'hashEqualHex' "$RELAY" \
   && has 'async completeAuth' "$RELAY" \
   && has 'control === "resume"' "$RELAY" \
   && has 'resume_rejected' "$RELAY" \
   && ! echo "$PINGSEG" | grep -q 'this.record()\|saveRecord' \
   && ! echo "$PRESSEG" | grep -q 'this.record()\|saveRecord'; then
  ok "B16-20 桥续连根治（R1 令牌轮换/回退/吊销 + R2 ping/presence 零存储 + A2 探活三修正 + A3 scopes 条件写）"
else
  bad "B16-20 桥续连根治机制缺失"
fi
# B16-23 快照恢复入册机制（M3 backup_restore_
# snapshot，定案 impl_bridge_backup_restore.md）：
# 锁机制面不锁文案——ops/两段/数据写管线三集
# 在位 + 受限集不收（§9.6）；处理器在 BRESTORE
# 且恢复前强制再快照走 takeSnapshot 直取（非会
# 话复用）+ snapshot_not_found/snapshot_failed
# 双码 + 在席守卫；换库走 Library 内部同路
# bridgeRestoreFromSnapshot；中继 OPS 集同名；
# 构建接线（Restore 提及 31 = 全遍次级 + 自有
# primary 遍、bridge_restore.o ×2）。
if echo "$OPSEG" | grep -q '"backup_restore_snapshot"' \
   && echo "$TSSEG" | grep -q '"backup_restore_snapshot"' \
   && echo "$DWSEG" | grep -q '"backup_restore_snapshot"' \
   && ! echo "$SLSEG" | grep -q '"backup_restore_snapshot"' \
   && has 'func restoreSnapshot' "$BRESTORE" \
   && has 'takeSnapshot(' "$BRESTORE" \
   && has 'backup_restore_snapshot:pre' "$BRESTORE" \
   && has 'code: "snapshot_not_found"' "$BRESTORE" \
   && has 'code: "snapshot_failed"' "$BRESTORE" \
   && has 'EditorSeatRegistry.shared' "$BRESTORE" \
   && has 'func snapshotRecord' "$BTOOLS" \
   && has 'func bridgeRestoreFromSnapshot' "$LIBRARY" \
   && has '"backup_restore_snapshot"' "$RELAY" \
   && grep -q 'OPS_SCOPE_TOOLS = new Set(\[.*backup_restore_snapshot' "$RELAY" \
   && [ "$(grep -c 'MomentBridgeRestore.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'bridge_restore.o' "$SH")" = 2 ]; then
  ok "B16-23 快照恢复入册（ops/两段/管线三集 + 恢复前强制快照 + 双码 + 在席守卫 + 内部同路 + 中继同表 + 构建接线）"
else
  bad "B16-23 快照恢复入册机制缺失或集合漂移"
fi
# B16-23 两沿革：计数锁随构建登记增 library
# 遍改判 51→52（拆分 B12）、增 editorview
# 遍改判 52→53（拆分 B13）、增 editormodel
# 遍改判 53→54（拆分 B14）、增 icons
# 遍改判 54→55（图标批）、增 imgviews
# 遍改判 55→56（拆分 B16）、其后随各批文件
# 登记逐增，0.9.81 合流实树 61 遍对账改判
# （homerows/recyclebin/avatarpress 三批合
# 流后）；桥实况调度批增 liveactivity 遍改
# 判 61→62；内部同路 has 腿
# 随 bridgeRestoreFromSnapshot 迁
# MomentLibrary.swift 改指 $LIBRARY。
# B16-QR-1..4 配对二维码（impl_pairing_qr）：载荷
# 只消费 pairingURL() 单一构造点（构造点
# queryItems 恒 pid+fp 两项、设置页引用恰一处
# = 二维码、构建名单含 bridge_qr.o；沿革：原
# 引用两处含「打开配对页」链接钮，该钮已随配
# 对 App 内确认批退役——确认改走协调器
# confirmPairing 直达中继 JSON 通道，外跳清
# 零由 B16-PAIRAPP-1 锁）；
# 二维码生成文件与构造点函数体内凭据词零出现
# （私钥存取/客户端密钥/会话恢复令牌）；二维码
# 视图恰一处且位于待配对分支内（已配对分支随
# 分支结构零出现）；有效期行与 expiresAtMs 数
# 据源同在待配对分支。
BQR=MomentBridgeQR.swift
PAIRSEG=$(sed -n '/func pairingURL/,/^    }$/p' "$BRIDGE")
PENSEG=$(sed -n '/if let pending = bridge.pendingPairing/,/} else if bridge.isPaired {/p' "$BSET")
if [ -f "$BQR" ] \
   && [ "$(grep -c 'pairingURL()' "$BSET")" = 1 ] \
   && has 'makePairingQRImage(url.absoluteString)' "$BSET" \
   && has 'bridge_qr.o' "$SH" \
   && echo "$PAIRSEG" | grep -q 'URLQueryItem(name: "pid"' \
   && echo "$PAIRSEG" | grep -q 'URLQueryItem(name: "fp"' \
   && [ "$(echo "$PAIRSEG" | grep -c 'URLQueryItem')" = 2 ]; then
  ok "B16-QR-1 二维码载荷单源（pairingURL 恰 pid+fp、设置页引用恰一处、构建名单齐）"
else
  bad "B16-QR-1 二维码载荷单源锁缺失"
fi
if [ -f "$BQR" ] \
   && ! grep -q 'clientKey\|resumeToken\|privateKey\|keyTag' "$BQR" \
   && ! echo "$PAIRSEG" | grep -q 'clientKey\|resumeToken'; then
  ok "B16-QR-2 凭据零入码（生成文件 + 构造点函数体）"
else
  bad "B16-QR-2 二维码链出现凭据词"
fi
if [ "$(grep -c 'makePairingQRImage' "$BSET")" = 1 ] \
   && echo "$PENSEG" | grep -q 'makePairingQRImage'; then
  ok "B16-QR-3 二维码视图恰一处且在待配对分支内"
else
  bad "B16-QR-3 二维码视图位置/计数不对"
fi
if echo "$PENSEG" | grep -q 'bridge.pair_expires' \
   && echo "$PENSEG" | grep -q 'pending.expiresAtMs'; then
  ok "B16-QR-4 待配对有效期行在位（pair_expires + expiresAtMs）"
else
  bad "B16-QR-4 待配对有效期行缺失"
fi
# B16-PAIRAPP-1..4 配对 App 内确认
# （fix_bridge_pairing_inapp）：外跳清零（设
# 置页 openURL 与 pair_open 引用零残留）、协
# 调器 confirm 单点在位（confirmPairing 直
# 调 /pair/confirm + pairing_confirmed 打
# 点）、密钥卫生（Diag 行零密钥词、密钥无落
# 盘写点）、中继 JSON 通道在位
# （room/pair-confirm 转发恰两处 = 网页表单
# + App JSON 同入 DO 单点、版本 1.1.0）、勾
# 选面与密钥卡呈现齐。
if ! grep -q 'openURL' "$BSET" \
   && ! grep -q 'bridge.pair_open' "$BSET" \
   && has 'func confirmPairing' "$BRIDGE" \
   && has '"/pair/confirm"' "$BRIDGE" \
   && has 'BRIDGE pairing_confirmed' "$BRIDGE" \
   && has 'bridge.pair_confirm' "$BSET"; then
  ok "B16-PAIRAPP-1 App 内确认单点在位 + 外跳清零"
else
  bad "B16-PAIRAPP-1 App 内确认/外跳清零缺失"
fi
if [ "$(grep 'DiagLog' "$BRIDGE" | grep -c 'clientKey\|oneTimeClientKey')" = 0 ] \
   && [ "$(grep -c 'oneTimeClientKey' "$BRIDGE")" -ge 3 ] \
   && ! grep -q 'kcSet("clientKey"\|kcSet("oneTimeClientKey"' "$BRIDGE"; then
  ok "B16-PAIRAPP-2 密钥卫生（Diag 零密钥词、无落盘写点）"
else
  bad "B16-PAIRAPP-2 密钥卫生锁缺失"
fi
if [ "$(grep -c 'room/pair-confirm' "$RELAY")" = 2 ] \
   && has 'RELAY_VERSION = "1.1.0"' "$RELAY"; then
  ok "B16-PAIRAPP-3 中继 JSON confirm 通道在位（双通道同入 DO 单点）"
else
  bad "B16-PAIRAPP-3 中继 JSON 通道缺失"
fi
if has 'bridge.pair_scope_read_note' "$BSET" \
   && has 'bridge.pair_scope_write_note' "$BSET" \
   && has 'bridge.pair_scope_ops_note' "$BSET" \
   && has 'bridge.key_title' "$BSET" \
   && has 'func dismissClientKey' "$BRIDGE"; then
  ok "B16-PAIRAPP-4 勾选面与密钥卡呈现齐（scopes 三行 + 密钥卡 + 关闭单点）"
else
  bad "B16-PAIRAPP-4 呈现面缺失"
fi
# B16-21 OPS 生效口径双轨收敛（S13，
# fix_ops_effective_scope）：effectiveScope 构造
# 单点（MomentOps 定义恰 1 处）+ 两回报面各引用
# 1 次、同名键各 1 处 + 四轴键与六步值齐全。
if [ "$(grep -c 'static func effectiveScopeDict' "$OPS")" = "1" ] \
   && [ "$(grep -c 'OpsDirectives.effectiveScopeDict()' "$BOPS")" = "2" ] \
   && [ "$(grep -c '"effectiveScope"' "$BOPS")" = "2" ] \
   && has '"launchDecision": "next_launch"' "$OPS" \
   && has '"stepGuards": "immediate"' "$OPS" \
   && has '"dispatcherTightening": "immediate"' "$OPS" \
   && has '"bridgeStartGate": "next_bridge_start"' "$OPS" \
   && has 'OpsStep.attachTypes: "immediate"' "$OPS" \
   && has 'OpsStep.diagFreezePersist: "immediate"' "$OPS" \
   && has 'OpsStep.weatherRefresh: "immediate"' "$OPS" \
   && has 'OpsStep.mathPreheat: "immediate"' "$OPS" \
   && has 'OpsStep.bridge: "mixed"' "$OPS" \
   && has 'OpsStep.watchdog: "next_launch"' "$OPS"; then
  ok "B16-21 OPS effectiveScope 构造单点 + 两回报同名同形 + 轴键/六步齐全"
else
  bad "B16-21 effectiveScope 构造/引用/字段缺失"
fi
# B16-22 单轨漂移文本零残留（退役即删除口径）：
# 旧单轨表述两串在 app 源码归零（布防回报的
# effectiveFrom=next_launch 属实、豁免不动）。
if ! grep -q '本次不生效' ./*.swift \
   && ! grep -q '生效点恒为下次启动' ./*.swift; then
  ok "B16-22 OPS 单轨漂移文本零残留"
else
  bad "B16-22 漂移文本残留（本次不生效/生效点恒为下次启动）"
fi
# B16-24 清单四方对账（偿还批四 C-3，audit_
# patch_debt §九.4）：B16-3 只验 43 名在 BPROTO
# 在位、B16-15 只对 App↔中继两方——本条立全链
# 集合恒等（任一方单向多出/漏失即红并点名）：
# ① 端内 toolNames == 中继 TOOLS == 连接器
# ALLOWED_TOOLS（连接器在仓外，路径可达时实读
# 对账；不可达（tree 克隆）时该腿注记跳过，证
# 据面见 repay_patch_debt_4.md）；② 分发真达：
# BTOOLS 分发 switch 的 case 集 ∪ 中继自声明
# RELAY_TOOLS 集 == toolNames（每件被宣告工具
# 或在 App 分发、或由中继自执行，无第三种）；
# ③ 门集两侧恒等：write/ops/uitest 三 scope 集
# App == 中继同名集；④ 门集子集普查：BTOOLS
# 全部 *Tools 门集（字面集 + union 派生集）名
# 皆 ⊆ toolNames（门表笔误名永不命中即红）；
# ⑤ 两段集 ⊆ ops∪uitest 门（两段件必先过能力
# 门的登记不变量）；⑥ 清单哈希外部锚：以
# BPROTO 同式（protocolVersion + "|" + 排序名
# 逗号连接）复算 sha256，须与装机桥自办实读
# 的运行时清单哈希全串相等（部署面实证值，
# 非被测代码自产）。锚值沿革：37 件锚
# 1c2fe22e… 为 0.9.66 装机实读值；M3c 清单
# 扩 43 件后锚改 f03d9c45…——新值以同一规
# 范式复算（旧 37 名以同式复算恰回旧锚、方
# 法自证），待下版装机桥自办实读复核（与快
# 照批入册时改法一致）。
B1624OUT=$(python3 - "$BPROTO" "$BTOOLS" "$RELAY" <<'PYEOF'
import hashlib, os, re, sys
proto = open(sys.argv[1], encoding="utf-8").read()
tools = open(sys.argv[2], encoding="utf-8").read()
relay = open(sys.argv[3], encoding="utf-8").read()
bad = []

def quoted(seg):
    return set(re.findall(r'"([a-z_]+)"', seg))

seg = proto.split("static let toolNames", 1)[1]
app = quoted(seg.split("= [", 1)[1].split("]", 1)[0])
pv = re.search(r'protocolVersion = "([^"]+)"',
               proto).group(1)
rseg = relay.split("const TOOLS = [", 1)[1]
rtools = set(re.findall(r'name: "([a-z_]+)"',
                        rseg.split("\n];", 1)[0]))
if app != rtools:
    bad.append("app!=relay: "
               + ",".join(sorted(app ^ rtools)))
relay_own = quoted(relay.split(
    "const RELAY_TOOLS = new Set([", 1)[1]
    .split("])", 1)[0])
sw = tools.split("switch name {", 1)[1]
cases = set(re.findall(r'case "([a-z_]+)":',
                       sw.split("\n        default:", 1)[0]))
if cases | relay_own != app:
    bad.append("dispatch∪relayOwn!=manifest: "
               + ",".join(sorted(
                   (cases | relay_own) ^ app)))
if cases & relay_own:
    bad.append("dispatch∩relayOwn nonempty")

def app_set(name):
    start = re.search(
        r"static let " + name + r": Set<String>",
        tools).start()
    ends = [i for i in (
        tools.find("\n    ]", start),
        tools.find("\n        ])", start)) if i > 0]
    seg = tools[start:min(ends)]
    out = quoted(seg)
    ref = re.search(r"(\w+)\.union", seg)
    if ref:
        out |= app_set(ref.group(1))
    return out

def relay_set(name):
    m = re.search(
        r"const " + name
        + r" = new Set\(\[(.*?)\]\);", relay, re.S)
    return quoted(m.group(1))

for a_name, r_name in [
        ("writeScopeTools", "WRITE_SCOPE_TOOLS"),
        ("opsScopeTools", "OPS_SCOPE_TOOLS"),
        ("uiTestScopeTools", "UITEST_SCOPE_TOOLS")]:
    if app_set(a_name) != relay_set(r_name):
        bad.append(f"scope drift {a_name}")
for name in re.findall(
        r"static let (\w+): Set<String>", tools):
    if not app_set(name) <= app:
        bad.append(f"gate set {name} carries "
                   "non-manifest names")
if not app_set("twoStageTools") <= (
        app_set("opsScopeTools")
        | app_set("uiTestScopeTools")):
    bad.append("twoStage not scope-gated")
digest = hashlib.sha256(
    (pv + "|" + ",".join(sorted(app))).encode()
).hexdigest()
want_hash = ("f03d9c45b2cd92b61f349aa303bc757e"
             "082ae6f31c7bcbd9503812bafe5eed84")
if digest != want_hash:
    bad.append("manifest hash != runtime-observed")
conn_path = ("../../../../../custom-connectors/"
             "custom.moment-bridge/bin/client.py")
legs = "app/relay/dispatch/scope/hash"
if os.path.exists(conn_path):
    ctext = open(conn_path, encoding="utf-8").read()
    cseg = ctext.split("ALLOWED_TOOLS", 1)[1]
    allowed = quoted(cseg.split("\n}", 1)[0])
    if allowed != app:
        bad.append("connector!=app: "
                   + ",".join(sorted(allowed ^ app)))
    rseg2 = ctext.split("READ_RETRY_TOOLS", 1)[1]
    retry = quoted(rseg2.split("\n}", 1)[0])
    if not retry <= allowed:
        bad.append("READ_RETRY not subset of ALLOWED")
    legs += "/connector"
else:
    legs += "/connector(absent, skipped)"
print(f"B16-24 manifest census: {len(app)} tools, "
      f"legs={legs}")
for b in bad:
    print("B16-24 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B1624CODE=$?
echo "$B1624OUT" | sed 's/^/  /'
if [ "$B1624CODE" = 0 ]; then
  ok "B16-24 工具清单四方对账（端内==中继==连接器 + 分发∪中继自执行==清单 + scope 两侧恒等 + 门集子集 + 清单哈希外部锚）"
else
  bad "B16-24 工具清单对账漂移（见上 B16-24 行）"
fi

echo "[17] 编辑器呈现重构（0.9.50，定案 fix_transition_refactor.md）"
TRANS=MomentEditorTransition.swift
# T17-1 宿主文件 + 构建集成：文件在位、build 脚本
# 含其编译遍（transition.o）与链接项。
if [ -f "$TRANS" ] && has 'MomentEditorTransition.swift' "$SH" \
   && has 'transition.o' "$SH"; then
  ok "T17-1 转场宿主文件 + 构建集成（编译遍/链接）在位"
else
  bad "T17-1 宿主文件或 build 集成缺失"
fi
# T17-2 UIKit 单一转场：宿主以 pushViewController
# 呈现，转场落点经 transitionCoordinator completion。
if has 'pushViewController' "$TRANS" \
   && has 'transitionCoordinator' "$TRANS"; then
  ok "T17-2 UIKit push + 转场协调器 completion 在位"
else
  bad "T17-2 宿主未以 UIKit push/协调器落点呈现"
fi
# T17-3 首帧前置：push 前 loadViewIfNeeded + 强制
# 布局一趟（首帧构建落在转场窗外）。
if has 'loadViewIfNeeded' "$TRANS" \
   && has 'layoutIfNeeded' "$TRANS"; then
  ok "T17-3 首帧前置构建（loadView+layout）在位"
else
  bad "T17-3 首帧前置缺失（构建回落转场窗内）"
fi
# T17-4 认领门三点齐：EditorModel 开门点、块视图
# 认领条件含门、宿主在 completion 后开门。
# 改判（补丁债偿还批一 A-1）：认领条件由
# updateUIView 内联闭包收口至 attemptInitial-
# Claim 尝试单点（guard 形态），本条改锁单点
# 段内双旗同在——机制（认领必过门）不变、载
# 体单点化。沿革：拆分 B10 后 attemptInitial-
# Claim 随编辑器文本族迁 MomentEditorText
# .swift，取段改指 $ETEXT（锁内容不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
CLAIMSEG=$(awk '/private func attemptInitialClaim/,/^    }/' "$ETEXT")
if has 'func openFocusGate' "$EMODEL" \
   && printf '%s' "$CLAIMSEG" | grep -q 'ed.wantsInitialFocus, ed.focusGateOpen' \
   && has 'openFocusGate()' "$TRANS"; then
  ok "T17-4 认领门三点齐（开门/门控认领/宿主调用）"
else
  bad "T17-4 认领门缺环（认领可能重回转场窗内）"
fi
# T17-5 旧呈现路径零残留：代码行无 nav.dest 的
# .editor 写入、无 Dest 的 .editor 目的地。
if ! echo "$CODE" | grep -q 'nav\.dest = \.editor' \
   && ! echo "$CODE" | grep -q 'case \.editor'; then
  ok "T17-5 旧 destination 编辑器路径零残留"
else
  bad "T17-5 旧路径残留（nav.dest=.editor / case .editor）"
fi
# T17-6 新建入口收敛：落焦意图置位全文件恰一处
# （createAndOpen），旧四处散写已收敛。
n_flag=$( { grep -v '^[[:space:]]*//' "$SRC"; grep -v '^[[:space:]]*//' "$HOMEF"; } | grep -c 'wantsInitialFocus = true')
if [ "$n_flag" = 1 ] && has 'func createAndOpen' "$HOMEF"; then
  ok "T17-6 新建四入口收敛 createAndOpen（置位恰 1）"
else
  bad "T17-6 置位计数=$n_flag（应 1）或收敛函数缺失"
fi
# T17-7 TRANSITION 打点：宿主一行四时点在位。
if has 'TRANSITION id=' "$TRANS" \
   && has 'kind=' "$TRANS" && has 'claim=' "$TRANS"; then
  ok "T17-7 TRANSITION 打点（build/anim/claim/kb）在位"
else
  bad "T17-7 TRANSITION 打点缺失（下轮无从验单段动画）"
fi
# T17-8 settle claim 段规范化：ok/inwindow 形态
# （claimSeg）在位、旧 ms 形态零残留。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'let claimSeg' "$EMODEL" \
   && ! echo "$CODE" | grep -qF 'claim=\(traceMs(traceDest, traceClaim))ms'; then
  ok "T17-8 settle claim 段 ok/inwindow 形态（旧 ms 零残留）"
else
  bad "T17-8 settle claim 段未规范化或旧形态残留"
fi
# T17-9 图片页呈现移交宿主：ImagePageView 只在宿
# 主文件构造（MomentApp 内旧构造点零残留），返回
# 出口 onClose/onBack 接线在位。
# 沿革：拆分 B13 后 onClose/onBack 接线随
# EditorView 迁 MomentEditorView.swift，两
# 腿改指 $EVIEW（锁内容不变）。
if has 'ImagePageView(' "$TRANS" \
   && ! echo "$CODE" | grep -q 'ImagePageView(' \
   && has 'var onClose' "$EVIEW" && has 'onBack: onClose' "$EVIEW"; then
  ok "T17-9 图片页经宿主呈现 + 返回出口接线在位"
else
  bad "T17-9 图片页呈现未移交或返回出口缺失"
fi
# T17-10 列表侧共演抑制：新建回合包在
# disablesAnimations 事务里（行插入不与转场共演）。
if has 'tx.disablesAnimations = true' "$HOMEF" \
   && has 'withTransaction(tx)' "$HOMEF"; then
  ok "T17-10 新建回合禁动画事务（行插入不共演）在位"
else
  bad "T17-10 列表共演抑制缺失"
fi
# T17-11 双栏 independent 栏内距（审计 L-2）：左
# 栏 trailing 16 + 线贴左栏右缘 + 右栏 leading
# gap+15（净距 gap+32 = Web）；panelLeftX 右栏
# 原点账同步（栏宽扣线 1、其后 1 + gap + 15）。
# 取段沿革：拆分 B13 后 wideColumns 随
# EditorView 迁 MomentEditorView.swift，WC
# 取段与原点账两腿改指 $EVIEW（锁内容不变）。
WC=$(awk '/private var wideColumns/,/private var twoPaneRow/' "$EVIEW")
if echo "$WC" | grep -qF '.padding(.trailing, 16)' \
   && echo "$WC" | grep -qF '.padding(.leading, gap + 15)' \
   && ! echo "$WC" | grep -qF '.padding(.leading, half)' \
   && has 'contentW - 32 - 1' "$EVIEW" \
   && has 'colW + 1 + gap + 15' "$EVIEW"; then
  ok "T17-11 independent 栏内距 16/gap+15 + 菜单原点账同步"
else
  bad "T17-11 independent 栏内距或 panelLeftX 原点账漂移"
fi
# T17-12 正文顶 padding 对齐 Web 155（审计
# L-7）：三形态 padding 各一、三层浮层 indepen-
# dent 偏移各一、占位账 195/187/179 各一，旧
# 168 在编辑几何面零残留。
# 沿革：拆分 B13 后 155 六腿随 EditorView 迁
# MomentEditorView.swift 改指 $EVIEW；168
# 零残留两腿改判两文件合计恒 0（同行算术和
# 式、锁内容不变）。
if [ "$(grep -c 'padding(.top, 155)' "$EVIEW")" = 3 ] \
   && [ "$(grep -c '? 155 : 0' "$EVIEW")" = 3 ] \
   && [ "$(( $(grep -c 'padding(.top, 168)' "$SRC") + $(grep -c 'padding(.top, 168)' "$EVIEW") ))" = 0 ] \
   && [ "$(( $(grep -c '? 168 : 0' "$SRC") + $(grep -c '? 168 : 0' "$EVIEW") ))" = 0 ] \
   && has 'ui.viewH - 195' "$EVIEW" \
   && has 'ui.viewH - 187' "$EVIEW" \
   && has 'ui.viewH - 179' "$EVIEW"; then
  ok "T17-12 正文顶 155 三形态 + 浮层偏移 + 占位账全同步"
else
  bad "T17-12 正文顶 155 落点不齐或 168 残留"
fi

echo "[19] 自救机制 R2+R3（规格 plan_native_rescue.md S4/S5/S7/S8 + Diag guard 真隔离）"
STORAGE_RS=../../../crates/storage/src/lib.rs
BIND_SWIFT=../bindings/moment_ffi.swift
# R19-1 FFI 只读链全套：storage 只读打开（READ_ONLY
# flag）+ ffi 构造子 + bindings 工厂方法 + 契约表
# 新行（计数由 [6] 双向比对兜底）。
if has 'pub fn open_readonly' "$STORAGE_RS" \
   && has 'SQLITE_OPEN_READ_ONLY' "$STORAGE_RS" \
   && has 'pub fn open_readonly' "$FFI_RS" \
   && has 'openReadonly' "$BIND_SWIFT" \
   && has 'checksum_constructor_momentlibrary_open_readonly' "$FFI_RS"; then
  ok "R19-1 只读打开 FFI 全链（storage/ffi/bindings/契约表）"
else
  bad "R19-1 只读打开 FFI 链缺件（bindgen 全套是否走完）"
fi
# R19-2 openMode 四态 + 只读进入路径在位。
# 沿革：拆分 B12 后 OpenMode 与只读进入路径
# 随 Library 迁 MomentLibrary.swift，五腿
# 改指 $LIBRARY（锁内容不变）。
if has 'enum OpenMode' "$LIBRARY" \
   && has 'case none, readWrite, readOnly, readOnlyCopy' "$LIBRARY" \
   && has 'var isReadOnly' "$LIBRARY" \
   && has 'func enterReadOnly()' "$LIBRARY" \
   && has 'MomentLibrary.openReadonly(' "$LIBRARY"; then
  ok "R19-2 openMode 四态 + enterReadOnly 直开路径在位"
else
  bad "R19-2 openMode/只读进入路径缺失"
fi
# R19-3 门面拒写五 kind 齐备 + READONLY 行模板。
# 偿还批四 C-1 改判：五条在位改调用点 kind 集
# 恒等——全文件 writeBlocked("…") 调用实参集
# 恰为五 kind（某写入口漏 guard 时其 kind 集
# 缺员、新增未登记 kind 混入皆点名即红）。
# 沿革：拆分 B12 后拒写门面随 Library 迁
# MomentLibrary.swift，普查入参与行模板腿
# 改指 $LIBRARY（kind 集口径不变）。
R193OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
kinds = set(re.findall(
    r'writeBlocked\("(\w+)"\)', text))
want = {"persist", "seed", "delete", "attach",
        "import"}
bad = []
if kinds != want:
    bad.append(f"kinds={sorted(kinds)}")
print("R19-3 writeBlocked census: kinds="
      + ",".join(sorted(kinds)))
for b in bad:
    print("R19-3 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R193CODE=$?
echo "$R193OUT" | sed 's/^/  /'
if [ "$R193CODE" = 0 ] \
   && has 'READONLY write-blocked kind=' "$LIBRARY"; then
  ok "R19-3 只读门面拒写五 kind（调用点 kind 集恒等 + READONLY 行模板）"
else
  bad "R19-3 拒写 kind 不全（写入口漏 guard）"
fi
# R19-4 只读 reload 不真删（feat_recycle_bin
# 改判）：旧锁锁「只读态待删过期仅隐藏」记行
# 在位——两态模型下 reload 全程无真删分支
# （过期真删整段退役、只读与正常态同路），
# 判据改判为更强的机制面：reload 段内
# removeMemo 零 + 旧记行零残留 + 再水化登
# 记行在位。回植 reload 内真删恰红。
R194OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
i = src.find("private func reload(lib:")
j = src.find("func retryLoad()", i)
seg = src[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("reload segment missing")
else:
    if "removeMemo" in seg:
        problems.append("reload must not delete")
    if "待删再水化 id=" not in seg:
        problems.append("rehydrate register missing")
if "只读态待删过期仅隐藏" in src:
    problems.append("legacy readonly-expiry line residue")
if problems:
    print("R19-4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("R19-4 OK")
PYEOF
)
if [ "$R194OUT" = "R19-4 OK" ]; then
  ok "R19-4 只读 reload 不真删（reload 段 removeMemo 零 + 再水化全量登记）"
else
  bad "R19-4 只读 reload 仍可能真删：$R194OUT"
fi
# R19-5 副本回退：tmp 救援目录 + mode=copy 落点。
# 沿革：拆分 B12 后四腿随 Library 迁
# MomentLibrary.swift，改指 $LIBRARY。
if has 'moment-rescue-ro' "$LIBRARY" \
   && has 'finishEnterReadOnly(mode: "copy")' "$LIBRARY" \
   && has 'RESCUE readonly open ok mode=' "$LIBRARY" \
   && has 'RESCUE readonly open fail err=' "$LIBRARY"; then
  ok "R19-5 只读副本回退（tmp 目录 + mode 记行）在位"
else
  bad "R19-5 副本回退缺失或记行不全"
fi
# R19-6 看门狗：阈值单一定义 + fired 行 + OPS 步名
# 登记与消费 + 浮条定义/根挂载。
# 沿革：拆分 B12 后阈值/fired 行/步名消费/
# enterRescueFromWatchdog 随 Library 迁
# MomentLibrary.swift，四腿改指 $LIBRARY；
# 浮条根挂载腿（WatchdogBar(library）在
# $SRC 不动。
if [ "$(grep -c 'static let watchdogSeconds' "$LIBRARY")" = 1 ] \
   && has 'RESCUE watchdog fired step=' "$LIBRARY" \
   && has 'OpsStep.watchdog' "$LIBRARY" \
   && has 'static let watchdog = ' "$OPS" \
   && has 'struct WatchdogBar' "$RESCUE" \
   && has 'WatchdogBar(library' "$SRC" \
   && has 'func enterRescueFromWatchdog()' "$LIBRARY"; then
  ok "R19-6 看门狗 12s（单一阈值/OPS 可禁/浮条挂根）在位"
else
  bad "R19-6 看门狗缺件（阈值/fired 行/步名/浮条）"
fi
# R19-7 快照环：环文件/环长/折行/BOOT snap/导出附段。
# （导出附段沿革：拆分 B4 后调用点随 DiagView
# 迁 $DIAGVIEW，该 has 改指新文件。）
if has 'rescue-log.json' "$LAUNCH" \
   && has 'ringLimit = 20' "$LAUNCH" \
   && has 'struct RescueSnapshot' "$LAUNCH" \
   && has 'RESCUE log actions=' "$LIBRARY" \
   && has 'BOOT snap db=' "$LIBRARY" \
   && has 'RescueLogStore.exportText()' "$DIAGVIEW"; then
  ok "R19-7 状态快照环（环 20/折行/补写/导出附入）在位"
else
  bad "R19-7 快照环缺件"
fi
# R19-7 两腿沿革：拆分 B12 后 RESCUE log /
# BOOT snap 两行随 Library 迁 MomentLibrary
# .swift，改指 $LIBRARY（锁内容不变）。
# R19-8 快照字段黑名单：快照结构内绝无备忘内容
# 字段（只记元数据是 S5 总红线）。
SNAPSEG=$(awk '/^struct RescueSnapshot/,/^enum RescueLogStore/' "$LAUNCH")
if ! echo "$SNAPSEG" | grep -qE 'var (title|content|fileName)\b'; then
  ok "R19-8 快照字段黑名单干净（无 title/content/fileName）"
else
  bad "R19-8 快照结构混入备忘内容字段（违反 S5 红线）"
fi
# R19-9 Diag guard 真隔离：记行只写 today 的出口
# 在位；结构 flush 内 guard 判定行序在清脏行之前
# （被跳过时脏标保留、记行不得顺带写出结构）。
# （取段沿革：拆分 B4 改指 $DIAG，见 [12] 注。）
DIAGSEG=$(awk '/^final class DiagLog/,/^struct FlowLayout/' "$DIAG")
FLUSHSEG=$(echo "$DIAGSEG" | awk '/func flushStructuralPersist/{f=1} f{print} f&&/^    \}$/{exit}')
p_guard=$(echo "$FLUSHSEG" | grep -n 'isDisabled' | head -1 | cut -d: -f1)
p_clear=$(echo "$FLUSHSEG" | grep -n 'structuralDirty = false' | head -1 | cut -d: -f1)
if echo "$DIAGSEG" | grep -q 'func persistToday()' \
   && echo "$DIAGSEG" | grep -q 'self?.persistToday()' \
   && [ -n "$p_guard" ] && [ -n "$p_clear" ] \
   && [ "$p_guard" -lt "$p_clear" ]; then
  ok "R19-9 Diag 分文件落盘 + guard 先判后清脏（真隔离）"
else
  bad "R19-9 Diag guard 隔离形态不对（persistToday/行序）"
fi
# R19-10 缓存清理边界：动作行带字节数；清理器段
# 只许 caches/tmp/URLCache，零 Application Support。
CLEANSEG=$(awk '/^enum RescueCacheCleaner/,/^struct WatchdogBar/' "$RESCUE")
if has 'RESCUE action cache-clear bytes=' "$RESCUE" \
   && echo "$CLEANSEG" | grep -q 'cachesDirectory' \
   && echo "$CLEANSEG" | grep -q 'temporaryDirectory' \
   && echo "$CLEANSEG" | grep -q 'removeAllCachedResponses' \
   && ! echo "$CLEANSEG" | grep -q 'applicationSupportDirectory'; then
  ok "R19-10 缓存清理清单封闭（缓存三处，零 Support 域）"
else
  bad "R19-10 缓存清理越界或缺件"
fi
# R19-11 只读呈现与退出：横幅（两形态共用内容）+
# 新建卡只读隐藏 + 回页/复位两件套。
# 沿革：拆分 B12 后 exitReadOnlyToRescue/
# prepareNormalStart 随 Library 迁
# MomentLibrary.swift，两腿改指 $LIBRARY；
# 横幅键消费跨两文件（Library 同源文案函数
# + ListView 渲染点），该腿改两文件同查
# （OR 在位、与原 has 等价）；新建卡隐藏腿
# 与救援页调用腿不动。
if { has 'rescue.readonly_banner' "$HOMEF" || has 'rescue.readonly_banner' "$LIBRARY"; } \
   && has 'func exitReadOnlyToRescue()' "$LIBRARY" \
   && has 'func prepareNormalStart()' "$LIBRARY" \
   && has '!library.loadFailed && !library.isReadOnly' "$HOMEF" \
   && has 'library.prepareNormalStart()' "$RESCUE"; then
  ok "R19-11 只读横幅 + 退出唯一路径（回页/复位）在位"
else
  bad "R19-11 只读呈现/退出路径缺件"
fi
# R19-12 救援页动作 3/5 接线：只读打开与清缓存
# 均经本页动作函数落到 Library/清理器。
if has 'func openReadonly()' "$RESCUE" \
   && has 'library.enterReadOnly()' "$RESCUE" \
   && has 'func clearCaches()' "$RESCUE" \
   && has 'RescueCacheCleaner.clear()' "$RESCUE"; then
  ok "R19-12 救援页只读/清缓存动作接线在位"
else
  bad "R19-12 救援页动作 3/5 接线缺失"
fi
# R19-14 救援页/看门狗浮条宽屏收窄（E-2，用户
# 裁定；编号顺延避与救援批 R19-13 同号）：救援
# 页内容框 720 居中、浮条 600，各恰一处（与设
# 置族 SettingsContainer 同口径）。
if [ "$(grep -cF '.frame(maxWidth: 720)' "$RESCUE")" = 1 ] \
   && [ "$(grep -cF '.frame(maxWidth: 600)' "$RESCUE")" = 1 ]; then
  ok "R19-14 救援页 720 + 看门狗浮条 600 收窄在位"
else
  bad "R19-14 救援页宽屏收窄缺失或重复"
fi
# R19-13 看门狗 arm 前移（救援完整性批，P2-2）：
# Library.init 段内有 armWatchdog() 调用（独立于
# 任何视图出现）；全文件 armWatchdog() 恰三处
# （定义 + init 恒 arm + load 续期）。
# 偿还批四 C-1 改判：恰三处计数改点名普查——
# 出现点逐个按所在段归名 {定义， init 段，
# load 段} 各恰一（段界由函数定义行派生）。
# 沿革：拆分 B12 后 armWatchdog 三点随
# Library 迁 MomentLibrary.swift，普查入参
# 改指 $LIBRARY（归名口径不变）。
# 沿革二（fix_image_first_entry_flash）：看门
# 狗改前台计时——回前台重布防是第四个合法
# arm 点（watchdogSceneResumed 段），归名集
# 扩为 {定义， init, load, resume} 各恰一；
# 机制本体（两段式 + 前台计时）由 [117]
# LW117 锁，本组只管 arm 点位普查。
R1913OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import re, sys
lines = open(sys.argv[1], encoding="utf-8").read() \
    .split("\n")
hits = [i for i, ln in enumerate(lines)
        if "armWatchdog()" in ln
        and not ln.strip().startswith("//")]

def seg_of(start_pat):
    start = next(i for i, ln in enumerate(lines)
                 if re.search(start_pat, ln))
    end = next(i for i in range(start + 1, len(lines))
               if re.match(r"    (private )?func ", lines[i]))
    return start, end

init_s, init_e = seg_of(r"^    init\(\) \{")
load_s, load_e = seg_of(r"^    func load\(\) \{")
res_s, res_e = seg_of(
    r"^    func watchdogSceneResumed\(\) \{")
roles = {"def": 0, "init": 0, "load": 0,
         "resume": 0, "other": 0}
for i in hits:
    ln = lines[i]
    if "func armWatchdog()" in ln:
        roles["def"] += 1
    elif init_s < i < init_e:
        roles["init"] += 1
    elif load_s < i < load_e:
        roles["load"] += 1
    elif res_s < i < res_e:
        roles["resume"] += 1
    else:
        roles["other"] += 1
bad = []
if roles != {"def": 1, "init": 1, "load": 1,
             "resume": 1, "other": 0}:
    bad.append(f"roles={roles}")
print(f"R19-13 arm census: {roles}")
for b in bad:
    print("R19-13 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1913CODE=$?
echo "$R1913OUT" | sed 's/^/  /'
if [ "$R1913CODE" = 0 ]; then
  ok "R19-13 看门狗 arm 前移 init（点名普查：定义/init/load/resume 四段各一）"
else
  bad "R19-13 看门狗 arm 点位异常（见上 R19-13 行）"
fi
# R19-14 清缓存跳过只读副本（救援完整性批，
# P2-4）：副本目录名单点常量（Library 静态定义、
# readOnlyCopyDir 引用）+ 清理器 measure/clear 经
# excluding 跳过该目录（防删正打开的副本三件套）。
# 沿革：拆分 B12 后常量定义与引用随 Library
# 迁 MomentLibrary.swift，两腿改指 $LIBRARY
# （清理器两腿在 $RESCUE 不动）。
if has 'static let readOnlyCopyDirName' "$LIBRARY" \
   && has 'Self.readOnlyCopyDirName' "$LIBRARY" \
   && echo "$CLEANSEG" | grep -q 'readOnlyCopyDirName' \
   && echo "$CLEANSEG" | grep -q 'excluding: roCopyName'; then
  ok "R19-14 清缓存跳过只读副本目录（P2-4 相撞消除）"
else
  bad "R19-14 清缓存仍可能删只读副本"
fi
# R19-15 只读编辑入口守卫（救援完整性批，P2-5
# 用户裁定）：Library.readonlyEntryBlocked（记行
# 模板 + 横幅同源文案）+ 两条 UI 漏斗各一处守卫
# （openMemo="open" / createAndOpen="create"），
# 守卫点恰两处（防漏堵一路或散写多路）。
if has 'func readonlyEntryBlocked(_ kind: String)' "$LIBRARY" \
   && has 'READONLY entry-blocked kind=' "$LIBRARY"; then
  ok "R19-15a 只读入口守卫定义 + READONLY 记行模板在位"
else
  bad "R19-15a 只读入口守卫定义/记行缺失"
fi
# R19-15a 沿革：拆分 B12 后守卫定义随
# Library 迁 MomentLibrary.swift，两腿改指
# $LIBRARY；R19-15b 消费普查的调用点在
# $SRC（ListView/EditorView 漏斗、段内实测
# 零调用）不动。
# R19-15b 守卫消费点名普查（偿还批四 C-1 改
# 判）：调用点 kind 实参集恰为 {open, create}
# ——旧式两条在位 + 总数恰 2 改集恒等：漏斗新
# 增一路（第三个 kind）或任一路脱守卫皆点名
# 即红。
R1915OUT=$(python3 - "$HOMEF" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
kinds = set(re.findall(
    r'readonlyEntryBlocked\("(\w+)"\)', text))
bad = []
if kinds != {"open", "create"}:
    bad.append(f"kinds={sorted(kinds)}")
print("R19-15 guard census: kinds="
      + ",".join(sorted(kinds)))
for b in bad:
    print("R19-15 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
R1915CODE=$?
echo "$R1915OUT" | sed 's/^/  /'
if [ "$R1915CODE" = 0 ]; then
  ok "R19-15b 只读入口守卫消费普查（kind 集恰 {open, create} 两漏斗）"
else
  bad "R19-15b 只读入口守卫消费漂移（见上 R19-15 行）"
fi

echo "[18] 设置页天气分组重构（方案 plan_weather_settings.md + 差距账 S1–S7/I1–I7）"
WV=$(awk '/^struct WeatherView/,/^struct LanguageView/' "$SETVIEWS")
# W18-1 二级页与路由接线：WeatherView 在位、Sub
# .weather case、destination 构造、主页行副标题
# 直引固定说明键 settings.weather_sub。
if has 'struct WeatherView' "$SETVIEWS" \
   && has 'case .weather' "$SETVIEWS" \
   && has 'WeatherView()' "$SETVIEWS" \
   && has '"settings.weather_sub"' "$SETVIEWS"; then
  ok "W18-1 WeatherView 二级页 + Sub 路由 + 主页副标题键在位"
else
  bad "W18-1 天气二级页/路由/主页行缺失"
fi
# W18-2 旧形态零残留（只查代码行）：内嵌表单类、
# 自绘行、整组保存钮与 placeholder 混合信号全退役；
# 主页状态合成机器（weatherMeta/weatherSourceWord
# 与 weather_status 模板键引用）随副标题定案同退役。
if ! echo "$CODE" | grep -q 'WeatherKeyUI' \
   && ! echo "$CODE" | grep -q 'weatherKeyRow' \
   && ! echo "$CODE" | grep -q 'weatherUI' \
   && ! echo "$CODE" | grep -q 'weatherMeta' \
   && ! echo "$CODE" | grep -q 'weatherSourceWord' \
   && ! echo "$CODE" | grep -q '"settings.weather_save"' \
   && ! echo "$CODE" | grep -q '"settings.weather_active"' \
   && ! echo "$CODE" | grep -q '"settings.weather_status"'; then
  ok "W18-2 旧表单形态零残留（WeatherKeyUI/保存钮/旧键与状态合成机器）"
else
  bad "W18-2 旧天气表单残留（WeatherKeyUI/weatherKeyRow/旧键/状态合成）"
fi
# W18-3 来源派生单一真源 + bundle 进程级缓存：
# keySource/customKey/bundleKeys 三件齐，key() 走派生。
# （拆分第一步改指：WeatherService 已迁 MomentWeather
# .swift，本组取段来源随迁为 $WEATHER，锁内容不变。）
if has 'enum KeySource' "$WEATHER" \
   && has 'static func keySource' "$WEATHER" \
   && has 'static func customKey' "$WEATHER" \
   && has 'private static let bundleKeys' "$WEATHER"; then
  ok "W18-3 keySource 派生 + bundleKeys 单次缓存 在位"
else
  bad "W18-3 keySource/缓存缺失（状态判据可能分叉或重复读盘）"
fi
# W18-4 逐字段即时提交面（WeatherView 段内）：进入
# 打点、来源口径 saved 打点、粘贴/清除/显隐/聚焦提交。
# （显隐腿沿革：图标批后显隐符号改引单源 Icons
# .eyeSlash，值腿改钉 $ICONS 定义行，锁值不变。）
if echo "$WV" | grep -q 'SET weather enter' \
   && echo "$WV" | grep -q 'SET weather key saved' \
   && echo "$WV" | grep -q 'UIPasteboard.general' \
   && echo "$WV" | grep -q 'func clear' \
   && echo "$WV" | grep -q 'Icons.eyeSlash' && has 'static let eyeSlash = "eye.slash"' "$ICONS" \
   && echo "$WV" | grep -q 'FocusState'; then
  ok "W18-4 即时提交/粘贴/清除/显隐/进入打点 在位"
else
  bad "W18-4 WeatherView 交互面缺件（提交/粘贴/清除/显隐）"
fi
# W18-5 关于组头组距重推：前置卡为导航行卡时
# 关于组头 topPad 应为 32（.backup-card 口径；
# 前置卡沿革：天气卡 → fix_settings_reorg 后
# 手势卡，同型同值）。
SV2=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETVIEWS")
if echo "$SV2" | grep -A1 '"settings.about"' | grep -q 'topPad: 32'; then
  ok "W18-5 关于组头 topPad 32（天气导航卡口径）"
else
  bad "W18-5 关于组头 topPad 未按导航卡重推"
fi
# W18-6 退役键五包零键 + 新键在位（键集合一致由
# [9] 守恒，这里只查天气批的增删落点）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        pack = json.load(f)
    if "settings.weather_save" in pack: sys.exit(1)
    if "settings.weather_active" in pack: sys.exit(1)
    if "settings.weather_status" in pack: sys.exit(1)
    for k in ("settings.weather_sub",
              "settings.weather_builtin",
              "settings.weather_custom",
              "settings.weather_paste",
              "settings.weather_clear",
              "settings.weather_show",
              "settings.weather_hide"):
        if k not in pack: sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "W18-6 退役键五包零键、新键在位"
else
  bad "W18-6 天气键增删未落齐（退役键残留或新键缺失）"
fi
# W18-7 副标题文案锚：五包 weather_sub 值在位、
# zh-CN 即定案文案、全包无模板占位符（固定说明
# 而非状态模板，防旧模板回潮）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        pack = json.load(f)
    v = pack.get("settings.weather_sub", "")
    if not v or "{" in v or "}" in v: sys.exit(1)
    if c == "zh-CN" and v != "天气数据源令牌配置":
        sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "W18-7 副标题五语文案锚（zh-CN 定案值 + 无占位符）"
else
  bad "W18-7 副标题文案漂移（值非定案或残留模板占位）"
fi
# W18-8 设置族宽屏收窄容器单源（E-1，用户裁
# 定）：settingsContentFrame 定义恰一处；主文
# 件内计数 8 = 定义 1 + 七面调用，桥设置文件
# 调用 1；全仓 .padding(.top, 126) 共 2 = 容
# 器定义 1 + 图片页 L-4 呈现顶让 1。沿革：
# 0.9.63 AUD-C-02（用户 2026-11-28 裁定）诊
# 断页入收敛面——计数 6→7、top 126 由 4→3
# （原 Diag 页 2 = 诊断页手抄 1 + 视窗页 1，
# 诊断页手抄已改调容器；「Diag 不在本批收敛
# 面」旧口径作废）。同日续批（用户实报，定案
# fix_diaglog_header_spacing.md）日志视窗页
# 终端卡整框接入——计数 7→8、top 126 由
# 3→2（视窗页手抄顶距入单点，底距安全区项
# 独立保留，[56] DG56-3 改判锁）。同日顶距
# 改判（用户 2026-11-28 裁定，定案 fix_
# frame_top_inset_81.md）：单点定义顶 126→
# 81——以用户设置页上滑 ≈45pt 截图位置为标
# 准（126 − 45 = 81，截图三处偏移量测复核）；
# 主文件 top 126 计数 2→1（余 1 = 图片页
# L-4 自持顶让，自分叉登记同报告）、top 81
# 恰 1（定义本体，新顶距值钉死）。沿革：
# 拆分 B3 后图片页段迁 MomentImagePage
# .swift，top 126 余 1 腿改指 $IPAGE 计数
# （全仓合计恒 1 由 PF61-2 glob 普查同锁）。
# 沿革：拆分 B4 后诊断/视窗两面随 DiagView/
# DiagLogPage 迁 MomentDiagView.swift，调用
# 计数改判 $SRC+$DIAGVIEW 合计恒 8（照
# SA78-2 合计式，不增棘轮存量）。
# 沿革：拆分 B7 后内容框定义随令牌族迁
# MomentTokens.swift——定义腿与顶 81 腿
# 改指 $TOKENS、调用计数改判三文件合计
# 恒 8（定义 1 随迁、调用面不变）。
# 沿革：拆分 B11 后设置族五面调用随段迁
# MomentSettings.swift，调用计数改判
# $SETVIEWS+$DIAGVIEW+$TOKENS 合计恒 8
# （段内 5 + 诊断面 2 + 令牌面 1，总量不变）。
if [ "$(grep -c 'func settingsContentFrame' "$TOKENS")" = 1 ] \
   && [ "$(( $(grep -c 'settingsContentFrame()' "$SETVIEWS") + $(grep -c 'settingsContentFrame()' "$DIAGVIEW") + $(grep -c 'settingsContentFrame()' "$TOKENS") ))" = 8 ] \
   && [ "$(grep -c 'settingsContentFrame()' "$BSET")" = 1 ] \
   && [ "$(grep -c 'padding(.top, 126)' "$IPAGE")" = 1 ] \
   && [ "$(grep -c 'padding(.top, 81)' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'padding(.top, 126)' "$BSET")" = 0 ]; then
  ok "W18-8 设置族收敛 SettingsContainer（720 居中单源，诊断/视窗页已入面）"
else
  bad "W18-8 设置页容器收敛不齐（手抄 padding 回潮或页缺）"
fi
# W18-9 天气 key 变更失效收敛（W-T1，设计
# impl_weather_tail §3.5 编号 W18-8..10，因
# W18-8 已被宽屏批占用整体顺延一位）：编辑器
# commit/clear 两处均调 invalidateAfterKey-
# Change（WeatherView 段内计数 = 2），且段内
# weatherCacheV1 字面零残留（缓存删除权收归
# WeatherService，防编辑器侧再直删分叉）。
if [ "$(echo "$WV" | grep -c 'invalidateAfterKeyChange()')" = 2 ] \
   && [ "$(echo "$WV" | grep -c 'weatherCacheV1')" = 0 ]; then
  ok "W18-9 key 变更经服务失效单点（编辑器两处调用 + 段内缓存键零残留）"
else
  bad "W18-9 编辑器仍直删缓存或失效调用缺失"
fi
# W18-10 失效单点本体四件（设计 W18-9 顺延）：
# 世代自增 / 清呈现 now=nil / 删缓存 / 主动
# 重拉 refreshIfNeeded + Diag 失效行在位。
# （拆分第一步改指：取段来源随 WeatherService
# 迁出改为 $WEATHER，锁内容不变。）
INV=$(awk '/func invalidateAfterKeyChange/,/^    }/' "$WEATHER")
if echo "$INV" | grep -q 'keyGeneration += 1' \
   && echo "$INV" | grep -q 'now = nil' \
   && echo "$INV" | grep -q 'weatherCacheV1' \
   && echo "$INV" | grep -q 'refreshIfNeeded()' \
   && echo "$INV" | grep -q 'WEATHER invalidate src=keychange'; then
  ok "W18-10 invalidateAfterKeyChange 四件 + Diag 行在位"
else
  bad "W18-10 失效单点缺件（世代/清呈现/删缓存/重拉/打点）"
fi
# W18-11 世代守卫落点（设计 W18-10 顺延）：
# fetch 入口捕获世代恰一处；gen 校验恰 4 =
# fetch 置 now 两点 + 双源落盘 writeCache 两
# 点（均主线程串行校验）；在飞期间刷新请求
# 的接续（refreshPending 置位 + 收口后续跑）
# 在位，防失效刷新被 inFlight 守卫吞掉。
if [ "$(grep -c 'let gen = keyGeneration' "$WEATHER")" = 1 ] \
   && [ "$(grep -c 'gen == self.keyGeneration' "$WEATHER")" = 4 ] \
   && has 'refreshPending = true' "$WEATHER" \
   && has 'self.refreshPending = false' "$WEATHER"; then
  ok "W18-11 世代守卫四落点 + 在飞刷新接续 在位"
else
  bad "W18-11 世代守卫落点漂移（旧 key 结果可回写/接续缺失）"
fi

echo "[20] 修复批 J2（浮层 31 + MD 9，定案 plan_batch_j2_specs.md / impl_batch_j2.md）"
# J20-1 共享 menuItem 度量（F03/F04/F05/F16）：高亮
# 圆角 17、图标 20、标题 tracking -0.1、图标色参数。
# 沿革：拆分 B13 后 menuItem 随 EditorHeader-
# View 迁 MomentEditorView.swift，三腿改指
# $EVIEW（锁内容不变）。
if has 'RowPressStyle(radius: 17)' "$EVIEW" \
   && has 'iconColor: Color? = nil' "$EVIEW" \
   && has 'iconColor: T.purple' "$EVIEW"; then
  ok "J20-1 menuItem 共享度量（radius 17/图标色参/背景行紫）"
else
  bad "J20-1 menuItem 共享度量缺失"
fi
# J20-2 新令牌四件（F08/F13/F29/M04）。
# （沿革：拆分 B7 后四令牌定义随段 29 迁
# MomentTokens.swift，全腿改指 $TOKENS。）
if has 'static var purple: Color { dyn(0xAF52DE, 0xAF52DE) }' "$TOKENS" \
   && has 'static var dangerLight: Color { dyn(0xFF6B6B, 0xFF6B6B) }' "$TOKENS" \
   && has 'static var cardBg: Color { dyn(0xFFFFFF, 0x1C1C1E) }' "$TOKENS" \
   && hasE 'placeholderStrong: Color' "$TOKENS"; then
  ok "J20-2 新令牌 purple/placeholderStrong/dangerLight/cardBg 在位"
else
  bad "J20-2 新令牌缺失"
fi
# J20-3 标题胶囊字距（F01）：呈现 tracking + 量测
# kern 同步。
# 沿革：拆分 B13 后两腿随 EditorHeaderView
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has '.kern: -0.2' "$EVIEW" \
   && [ "$(grep -c 'tracking(-0.2)' "$EVIEW")" -ge 2 ]; then
  ok "J20-3 标题胶囊 tracking/kern -0.2 双落点"
else
  bad "J20-3 标题字距缺失（呈现或量测）"
fi
# J20-4 斜杠宽/锚（F17/F18）：公式函数、锚点状态、
# SLASH 打点在位。
# 沿革：拆分 B13 后斜杠公式函数随 EditorView
# 迁 MomentEditorView.swift 改指 $EVIEW；
# slashAnchorX 与 SLASH 打点在 EditorModel
# （$SRC）不动。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func slashPanelWidth' "$EVIEW" \
   && has 'func slashPanelLeft' "$EVIEW" \
   && has '@Published var slashAnchorX' "$EMODEL" \
   && has 'SLASH open id=' "$EMODEL"; then
  ok "J20-4 斜杠宽公式 + 光标锚 + 打点在位"
else
  bad "J20-4 斜杠宽/锚设施缺失"
fi
# J20-5 斜杠行形态（F22/F23/F24）：组头 tracking+
# uppercase、shortcut opacity、最近丸 glassLabel。
# 沿革：拆分 B13 后斜杠行随 EditorView 迁
# MomentEditorView.swift，四腿改指 $EVIEW。
if has 'tracking(0.385)' "$EVIEW" \
   && has '.textCase(.uppercase)' "$EVIEW" \
   && has '.opacity(0.78)' "$EVIEW" \
   && has 'T.glassLabel' "$EVIEW"; then
  ok "J20-5 斜杠组头/快捷键丸/最近丸形态在位"
else
  bad "J20-5 斜杠行形态缺失"
fi
# J20-6 MD 行内标记（M01/M03）：wiki 标记、虚线、
# 链接色、删除线底。沿革：拆分 B5 后虚线
# （patternDash）与删除线底（T.fillHoverUI）
# 随 Marks.attributed 迁 MomentMarks.swift，
# 两腿改指 $MARKS（锁内容不变）。
# 首腿沿革：拆分 B8 后 wiki run 键随 MdRender
# 迁 MomentMdViews.swift，改指 $MDVIEWS。
# 链接色腿沿革：拆分 B10 后 T.linkBlueUI 两用点
# 随编辑器文本族迁 MomentEditorText.swift，改指
# $ETEXT（锁内容不变）。
if has '"wiki": true' "$MDVIEWS" \
   && has 'patternDash' "$MARKS" \
   && has 'T.linkBlueUI' "$ETEXT" \
   && has 'T.fillHoverUI' "$MARKS"; then
  ok "J20-6 MD 链接色/虚线 + 删除线底在位"
else
  bad "J20-6 MD 行内标记缺失"
fi
# J20-7 Callout 图标令牌（M06）：新值在位、旧系统
# 色值在 calloutAccent 段内零残留。
# （取段沿革：拆分 B7 后 calloutAccent 随令牌
# 族迁 MomentTokens.swift，改指 $TOKENS。）
CA=$(awk '/static func calloutAccent/,/^    }/' "$TOKENS")
if echo "$CA" | grep -q '0x8436AA' \
   && echo "$CA" | grep -q '0x75E29A' \
   && ! echo "$CA" | grep -q '0x8250DF'; then
  ok "J20-7 calloutAccent 五变体 Web 令牌值"
else
  bad "J20-7 calloutAccent 仍非令牌值"
fi
# J20-8 标题前距补满（M07）：25/18.75/15/11.25。
# 沿革：拆分 B8 后 headingExtraTop 随 Md 族
# 迁 MomentMdViews.swift，两腿改指 $MDVIEWS
# （锁内容不变）。
if has 'level <= 1 ? 25 : level == 2 ? 18.75' "$MDVIEWS" \
   && has ': level == 3 ? 15 : level == 4 ? 11.25 : 7' "$MDVIEWS"; then
  ok "J20-8 headingExtraTop 补满值在位"
else
  bad "J20-8 标题前距未补满"
fi
# J20-9 表格（M04 + td 字号更正）：横滚容器、
# cardBg 底、td 14、cell maxW 288。
# 取段沿革：拆分 B8 后 Table 分支随 MdBlockView
# 迁 MomentMdViews.swift，取段改指 $MDVIEWS
# （锁内容不变）。
TB=$(awk '/case "Table":/,/case "Footnotes":/' "$MDVIEWS")
if echo "$TB" | grep -q 'ScrollView(.horizontal' \
   && echo "$TB" | grep -q 'T.cardBg' \
   && echo "$TB" | grep -q 'size: 14)' \
   && echo "$TB" | grep -q 'maxWidth: 288'; then
  ok "J20-9 表格横滚/外框/td 14/288 上限在位"
else
  bad "J20-9 表格形态缺失"
fi
# J20-10 脚注回链（M02 视觉）：ref_ids 消费 + ↩
# 32 盒在位（跳转动作子项存疑、不在此断言）。
# 沿革：拆分 B8 后两腿随 Md 族迁 MomentMdViews
# .swift，改指 $MDVIEWS（锁内容不变）。
if has 'item\["ref_ids"\]' "$MDVIEWS" \
   && has 'Text("↩")' "$MDVIEWS"; then
  ok "J20-10 脚注回链视觉形态在位"
else
  bad "J20-10 脚注回链缺失"
fi
# J20-11 徽章面板（F28/F29/F31）：宽 320 固定、
# 标题 dangerLight、条目图标 14；旧 min(320 收缩
# 与 maxHeight 280 写死零残留。
# （取段沿革：拆分 B4 改指 $DIAG。）
EB=$(awk '/^struct ErrBadgeOverlay/,/^final class DiagLog/' "$DIAG")
if echo "$EB" | grep -q 'frame(width: 320)' \
   && echo "$EB" | grep -q 'T.dangerLight' \
   && echo "$EB" | grep -q 'frame(maxHeight: 360)' \
   && ! echo "$EB" | grep -q 'maxHeight: 280'; then
  ok "J20-11 徽章面板宽/限高/标题色在位"
else
  bad "J20-11 徽章面板形态缺失"
fi
# J20-12 列表文起点（M09）：em 公式在位、旧统一
# spacing 8 的非任务支已改判。
# 改判（impl_dt_layout_resilience）：标记框宽由定
# 值 18 改同源量 markerW = 1.125em（baseSize 16
# 时 ≡ 18、文起点 em 账不变），字面 '- 18' 随之
# 改 '- markerW'；本条锁的不变量（文起点 = em ×
# baseSize）不变。
# 再改判（fix_dynamic_type_follow，2026-11-27，
# fix_j20_anchor_reconcile 对账）：em 账基字改工
# 厂缩放值 scaledBase = FontFactory.scaledSize
# (baseSize, .body)——DT 报告 §2 定案：旧基字未
# 含类别缩放、与已缩放的正文 dynFont（同 .body
# 缩放表）脱档；DT36-4 已同源改锚（报告 §5），
# 本条第二子句 '* baseSize - markerW' 系其漏网
# 同源锚，现改 '* scaledBase - markerW' 并加锁
# 定义点。新账：markerW = 1.125 × scaledBase、
# 非任务支间距 = em × scaledBase − markerW
# （em 1.2/1.4 > 1.125、max(0,·) 恒不钳）→ 文起
# 点 = em × scaledBase；默认档（Large）UIFont-
# Metrics 恒等回基值、scaledBase ≡ baseSize，
# 文起点与旧账逐值等价（基字 16：markerW 18、
# 间距 ul 1.2 / ol 4.4 不变），任务支 spacing 8
# 不动。本条不变量改锁为：文起点 = em × 与正文
# 同档的缩放基字。
# 沿革：拆分 B8 后列表支随 MdBlockView 迁
# MomentMdViews.swift，三腿改指 $MDVIEWS
# （锁内容不变）。
if has '(ordered ? 1.4 : 1.2)' "$MDVIEWS" \
   && has '* scaledBase - markerW' "$MDVIEWS" \
   && has 'let scaledBase = FontFactory.scaledSize(' "$MDVIEWS"; then
  ok "J20-12 列表文起点 em 公式在位"
else
  bad "J20-12 列表文起点未改"
fi
# J20-13 斜杠面板上翻 maxH 下限 120（审计 L-3，
# 横屏矮高保底）：slashLayer 段下限字面在位、旧
# 48 下限零残留。B-03 改判（fix_audit_batch4_
# editor.md）：定顶锚由整块顶 top 改光标行顶
# anchorTop（未锚定时逐字回退 top、行为等价），
# 下限式随锚改 anchorTop 口径；120 保底与旧
# 48 零残留不变量不变。
SL=$(awk '/private var slashLayer/,/private func slashPanelWidth/' "$EVIEW")
if echo "$SL" | grep -qF 'max(anchorTop - 10 - 12, 120)' \
   && echo "$SL" | grep -qF '? editor.slashAnchorTopY : top' \
   && ! echo "$SL" | grep -qF 'max(top - 10 - 12, 48)'; then
  ok "J20-13 斜杠上翻 maxH 下限 120 在位"
else
  bad "J20-13 斜杠 maxH 下限漂移（横屏靠顶锚点会被压至约 78）"
fi
# J20-14 背景色底表矮高列数（审计 L-6）：viewH
# < 500 时 8 列 1 行，常态 4 列。
# 沿革：拆分 B13 后背景色底表随 EditorView
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has 'ui.viewH < 500 ? 8 : 4' "$EVIEW"; then
  ok "J20-14 背景色底表矮高 8 列变体在位"
else
  bad "J20-14 背景色底表矮高变体缺失"
fi
# J20-15 MD 宽屏顶层分支（审计 L-8）：topLevel
# 标记定义 + 预览直子单点接线、wideTop 派生在
# 位、表格 minWidth 条件两处（表头/表行）。
# 取段沿革：拆分 B8 后 MdBlockView/MdPreviewView
# 随 Md 族迁 MomentMdViews.swift，取段与
# topLevel 计数腿改指 $MDVIEWS（锁内容不变）。
MB=$(awk '/^struct MdBlockView/,/^struct MdCalloutView/' "$MDVIEWS")
if echo "$MB" | grep -qF 'var topLevel = false' \
   && echo "$MB" | grep -qF 'topLevel && Marks.spreadWidth > 0' \
   && [ "$(echo "$MB" | grep -c 'minWidth: wideTop')" = 2 ] \
   && [ "$(grep -c 'topLevel: true' "$MDVIEWS")" = 1 ]; then
  ok "J20-15 MD 宽屏顶层分支（标记/派生/表格 minWidth×2）"
else
  bad "J20-15 MD 宽屏分支缺件（pre/引用/表格宽屏口径未落）"
fi

echo "[21] 卡片圆角派生机制（0.9.52 根治，定案 fix_card_radius.md）"
# R21-1 派生机制本体：Radius 令牌表（与 Web
# tokens.css --radius-* 同源）+ concentric/lift
# 派生函数在位。
# 沿革：拆分 B7 后令牌表本体随段 29 迁
# MomentTokens.swift，全腿改指 $TOKENS
# （锁内容不变）。
if has 'enum Radius' "$TOKENS" \
   && has 'static let cardS: CGFloat = 22' "$TOKENS" \
   && has 'static let cardL: CGFloat = 32' "$TOKENS" \
   && has 'static let grid: CGFloat = 26' "$TOKENS" \
   && has 'static let pill: CGFloat = 999' "$TOKENS" \
   && has 'static func concentric(outer: CGFloat,' "$TOKENS" \
   && has 'max(outer - inset, 0)' "$TOKENS" \
   && has 'static func lift(face: CGFloat)' "$TOKENS"; then
  ok "R21-1 Radius 令牌表 + concentric/lift 派生在位"
else
  bad "R21-1 Radius 派生机制缺失"
fi
# R21-2 拾起框走派生：LiftFrame 半径 = Radius.lift
# （面 + liftInset 同心外扩），旧写死 +4/-4 零残留。
# 沿革：拆分 B7 后 LiftFrame 本体随令牌族迁
# MomentTokens.swift，正腿改指 $TOKENS、
# 零残留腿扩为两文件单 grep（锁内容不变、
# 不增 [73] 棘轮存量）。
if has 'Radius.lift(face: faceRadius)' "$TOKENS" \
   && has '.padding(-Radius.liftInset)' "$TOKENS" \
   && ! grep -q -- 'faceRadius + 4' "$SRC" "$TOKENS"; then
  ok "R21-2 LiftFrame 半径/外扩走 Radius 派生"
else
  bad "R21-2 LiftFrame 仍写死外扩量"
fi
# R21-3 拾起面与真实面同源：liftFaceRadius 段内无
# 写死 return 数值（旧漂移 32/22 零残留）、图文/
# 混排走 cardS、音乐/链接/附件走面型派生（改判：
# 偿还批二 A-2 起状态派生收口 CardFace 单点，
# 本段经 cardLiftRadius 绑面型半径令牌；旧两
# helper 在位锁由 R21-4 改判接替）。
LF=$(awk '/private var liftFaceRadius/,/private var rowDragOffset/' "$EVIEW")
if echo "$LF" | grep -q 'Radius.cardS' \
   && echo "$LF" | grep -q 'cardLiftRadius' \
   && echo "$LF" | grep -q 'cardFace.radiusToken' \
   && ! echo "$LF" | grep -qE 'return (10|12|22|32|999)\b'; then
  ok "R21-3 liftFaceRadius 全走 Radius/面型派生、无写死值"
else
  bad "R21-3 liftFaceRadius 仍有写死半径或派生缺失"
fi
# R21-4 状态派生单点（改判，偿还批二 A-2）：旧
# 两拾起面复制判别 helper 整删零残留；判别本
# 体收口 MomentBlockKind 的 CardFace.derive，
# 呈现与拾起共消费 block.cardFace（行为逐格
# 由 [72] PD72-4 表驱动锁）。
# 沿革：拆分 B13 后共消费点随 BlockRow 迁
# MomentEditorView.swift 改指 $EVIEW；旧判
# 别零残留两腿改判两文件合计恒 0（同行算术
# 和式、锁内容不变）。
if [ "$(( $(grep -c 'musicLiftFace' "$SRC") + $(grep -c 'musicLiftFace' "$EVIEW") ))" = 0 ] \
   && [ "$(( $(grep -c 'attachmentLiftFace' "$SRC") + $(grep -c 'attachmentLiftFace' "$EVIEW") ))" = 0 ] \
   && has 'static func derive' "$KIND" \
   && has 'block.cardFace' "$EVIEW"; then
  ok "R21-4 面型派生单点（旧复制判别零残留 + derive 在位 + 共消费）"
else
  bad "R21-4 面型派生单点缺失或旧判别残留"
fi
# R21-5 卡面单源：图文/混排两面走 cardS、链接/音
# 乐四面走 cardL、链接丸走 pill；全文件 contentCard
# 写死半径（22/32/999）零残留。
# IT 段尾锚沿革（拆分 B7）：令牌与玻璃族迁出后
# ImgTextBlockView 后即首页派生段，尾锚由
# GlassCard 改 extension MemoItem（段内容不变：
# 本组与 [23] 的段内计数模式在迁出段内恒零、
# 普查在案；[23] 的 IT 定义同锚同步）。
# 沿革（拆分 B9）：ImgTextBlockView 随块视图
# 余族迁 MomentBlockViews.swift 且居文件尾，
# IT 改自 $BVIEWS 抽至文件尾（段内容不变；
# [23] 的 IT 同步同式）。
IT=$(sed -n '/^struct ImgTextBlockView/,$p' "$BVIEWS")
# 段尾锚沿革（拆分 B3）：视频族迁出后
# CardBlockView 后即 ShareState，本组与
# K22/S23-4/PD72-5/GA77-4 的 CardBlockView
# 取段尾锚同步改 ShareState（段内容不变）。
# 沿革（拆分 B9）：CardBlockView 与 ShareState
# 同随块视图余族迁 MomentBlockViews.swift，
# CB 改指 $BVIEWS（两锚同文件、段内容不变）；
# 本组写死半径零残留腿同扩 $BVIEWS（锁内容
# 不变）。
CB=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWS")
if [ "$(echo "$IT" | grep -c 'contentCard(radius: Radius.cardS)')" -ge 2 ] \
   && [ "$(echo "$CB" | grep -c 'contentCard(radius: Radius.cardL)')" -ge 4 ] \
   && echo "$CB" | grep -q 'contentCard(radius: Radius.pill)' \
   && ! grep -qE 'contentCard\(radius: (22|32|999)\)' "$SRC" "$BVIEWS"; then
  ok "R21-5 图文/链接/音乐卡面全走 Radius 令牌"
else
  bad "R21-5 卡面仍有写死半径"
fi
# R21-6 图片裁切与所在面同源：gallery/图片/视频/
# 附件图/MD 图裁切半径全走令牌，各段写死 22/32/10
# 零残留。
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWS")
# IB 尾锚沿革：拆分 B13 后 EditorHeaderView
# 随编辑器视图族迁 $EVIEW，IB（ImageBlock-
# View 段，留 $SRC）尾锚改判其后继声明
# extension MemoItem；IB 内三腿命中皆在
# ImageBlockView 本体（行 465–494 口径），
# 锁内容不变。
# B14 补注：其后 EditorModel 段随拆分 B14
# 迁 $EMODEL，IB 区间不再跨编辑器模型层，
# 三腿命中仍皆在 ImageBlockView 本体、锁
# 内容与期望不变（本定义与 S23-7 定义同）。
# B16 补注：ImageBlockView 随段 8 迁
# $IMGV，IB 改自 $IMGV 取段、尾锚改判其
# 后继 pickerFileName（段本体口径不变）。
IB=$(awk '/^struct ImageBlockView/,/^func pickerFileName/' "$IMGV")
# VB 取段沿革：拆分 B3 后 VideoBlockView
# 迁 MomentVideoViews.swift，改指 $VIDEO
# （段居新文件尾、尾锚无对、抽至文件尾）。
VB=$(awk '/^struct VideoBlockView/,/^struct AttachmentRow/' "$VIDEO")
if echo "$GB" | grep -q 'LiftFrame(faceRadius: Radius.cardS)' \
   && ! echo "$GB" | grep -q 'cornerRadius: 22' \
   && echo "$IB" | grep -q 'LiftFrame(faceRadius: Radius.cardS)' \
   && ! echo "$VB" | grep -q 'cornerRadius: 22' \
   && has 'cornerRadius: Radius.cardL))' "$BVIEWS" \
   && has 'cornerRadius: Radius.mdImage' "$MDVIEWS"; then
  ok "R21-6 图裁切半径与面同源（gallery/图片/视频/附件/MD）"
else
  bad "R21-6 图裁切仍有独立写死半径"
fi
# R21-6 取段沿革：拆分 B8 后 MdImageView 随
# Md 族迁 MomentMdViews.swift，mdImage 半径
# 腿改指 $MDVIEWS（锁内容不变）。
# 沿革（拆分 B9）：GB 随 GalleryBlockView 迁
# $BVIEWS、附件图 cardL 半径腿（Attachment-
# BlockView 内）改指 $BVIEWS（锁内容不变）。
# R21-7 修饰器默认值单源：三修饰器 struct 默认与
# View 扩展默认全走 Radius（无 = 22/32 写死默认）。
# 沿革：拆分 B7 后三修饰器与 View 扩展本体随
# 令牌族迁 MomentTokens.swift，正腿改指
# $TOKENS、写死默认零残留腿同扩两文件
# （锁内容不变）。
if [ "$(grep -c 'radius: CGFloat = Radius.cardL' "$TOKENS")" -ge 3 ] \
   && has 'func overlayCard(radius: CGFloat = Radius.cardS)' "$TOKENS" \
   && ! grep -qE 'radius: CGFloat = (22|32)\)' "$SRC" "$TOKENS" \
   && ! grep -qE 'radius: CGFloat = (22|32)$' "$SRC" "$TOKENS"; then
  ok "R21-7 修饰器默认值全走 Radius 单源"
else
  bad "R21-7 修饰器默认值仍有写死"
fi
# R21-8 首页方卡单源：26 写死零残留、Radius.grid
# 覆盖主卡/幽灵层/图卡裁切。
if ! grep -qE '(corner)?[Rr]adius: 26\)' "$SRC" "$HOMEF" \
   && [ "$(grep -c 'Radius.grid' "$HOMEF")" -ge 6 ]; then
  ok "R21-8 首页方卡半径全走 Radius.grid"
else
  bad "R21-8 首页方卡仍有写死 26"
fi
# R21-9 行面与编辑描边单源：BlockRow 背景/描边
# quote/block 三元走令牌、卡编辑描边走 cardS/cardL；
# 附件文件行半径走 Radius.attachmentFile 条件派生
# （宽屏 cardS=22 / 常态 cardL=32，Web editor.css
# :726 级联实证；S1「恒 32」裁断已被实证推翻，见
# fix_attachment_radius_wide.md）：派生本体唯一
# （wide ? cardS : cardL 全文件仅一处）、行面与拾
# 起面同派生同源、附件图片面恒 cardL 不经派生。
# （改判注，偿还批二 A-2：拾起面单图判据已收口
# CardFace 面型，本组该条改锁 cardFace.radius
# Token 经段内绑至 attachmentFile 派生。）
# （定义腿沿革：拆分 B7 后 attachmentFile 派生
# 本体随 Radius 迁 MomentTokens.swift，定义
# 腿与派生本体唯一计数改指 $TOKENS。）
# （取段沿革：拆分 B9 后 AttachmentRow 随块
# 视图余族迁 MomentBlockViews.swift，AR 改指
# $BVIEWS，两锚同文件、段内容不变。）
# （行面三元腿沿革：拆分 B13 后 BlockRow 随
# 编辑器视图族迁 MomentEditorView.swift，
# quote/block 与 cardS/cardL 两 has 腿改指
# $EVIEW、contentCard 写死负腿同扩两文件，
# 锁内容不变。）
AR=$(awk '/^struct AttachmentRow/,/^struct AttachmentBlockView/' "$BVIEWS")
if has '? Radius.quote : Radius.block' "$EVIEW" \
   && has '? Radius.cardS : Radius.cardL' "$EVIEW" \
   && has 'static func attachmentFile(wide: Bool)' "$TOKENS" \
   && [ "$(grep -c 'wide ? cardS : cardL' "$TOKENS")" -eq 1 ] \
   && echo "$AR" | grep -q 'contentCard(radius: Radius.attachmentFile(wide: wide))' \
   && ! echo "$AR" | grep -q 'contentCard(radius: Radius.cardL)' \
   && echo "$LF" | grep -q 'Radius.attachmentFile(' \
   && echo "$LF" | grep -q 'wide: editor.columnsActive' \
   && echo "$LF" | grep -q 'cardFace.radiusToken' \
   && ! grep -q 'contentCard(radius: wide' "$SRC" "$EVIEW"; then
  ok "R21-9 行面/描边/附件行半径走 Radius 条件派生（宽屏 22/常态 32、两面同源）"
else
  bad "R21-9 行面半径仍有写死或附件派生缺失"
fi

echo "[22] 修复批 K（音乐卡与图片线 F1–F11，定案 impl_batch_k.md）"
CBK=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWS")
# K22-1 F1 销账（J1 已修、本批复核）：附件判图单
# 一口径 attIsImage（清单 MIME 优先 + 扩展集含
# svg/avif），旧本地扩展名表 imageExts 零残留。
if has 'static func attIsImage(name: String,' "$HOMEF" \
   && has '"bmp", "svg", "avif", "heic", "heif"' "$HOMEF" \
   && has 'MemoItem.attIsImage(' "$HOMEF" \
   && ! grep -q 'imageExts' "$SRC"; then
  ok "K22-1 F1 附件判图 attIsImage 单一口径（MIME 优先/svg/avif）"
else
  bad "K22-1 F1 附件判图口径回潮"
fi
# K22-2 F3 裁定保留：缩放上限 ×4 + 保底 1.0 原式
# 在位（保底使超大图 1:1 像素级查看恒可达）。
# 取段沿革：拆分 B16 后该式随 Zoomable-
# ImageView 迁 $IMGV，本腿改指（锁内容不变）。
if grep -qF 'sv.maximumZoomScale = max(base * 4, 1)' "$IMGV"; then
  ok "K22-2 F3 缩放上限 max(base*4, 1) 裁定式在位"
else
  bad "K22-2 F3 缩放上限式漂移"
fi
# K22-3 F2：IMGPAGE nat= 记自然像素（size×scale），
# 旧点数式零残留。沿革：拆分 B3 后本段迁
# MomentImagePage.swift——像素式改指
# $IPAGE，旧式零残留扩至两文件同查。
if grep -qF 'nat=\(Int(img.size.width * img.scale))' "$IPAGE" \
   && ! grep -qF 'nat=\(Int(img.size.width))x' "$SRC" "$IPAGE"; then
  ok "K22-3 F2 IMGPAGE nat= 像素口径（size×scale）"
else
  bad "K22-3 F2 IMGPAGE nat= 仍记点数"
fi
# K22-4 F4：附件分享单一实现——缺失记 ATT
# missing 不弹面、结局经 completionWithItems-
# Handler 记 ATT 行；旧两处 try? 吞错实现零残留。
# （取段沿革：拆分 B9 后 shareAttachmentFile
# 与 ShareState 随块视图余族迁 MomentBlock-
# Views.swift——实现/ATT 行/shareCompletion
# 三腿改指 $BVIEWS、旧实现零残留腿同扩
# $BVIEWS；completionWithItemsHandler 本体在
# ShareSheet（留 $SRC）不动。锁内容不变。）
if has 'func shareAttachmentFile(library: Library,' "$BVIEWS" \
   && grep -qF 'ATT open \(fid) -> missing' "$BVIEWS" \
   && has 'completionWithItemsHandler' "$SRC" \
   && has 'var shareCompletion' "$BVIEWS" \
   && ! grep -q 'private func share(fid:' "$SRC" "$BVIEWS" \
   && ! grep -q 'private func shareAttachment(fid:' "$SRC" "$BVIEWS"; then
  ok "K22-4 F4 附件分享单一实现 + ATT 结局打点"
else
  bad "K22-4 F4 附件分享仍有旧实现或打点缺失"
fi
# K22-5 F7：musicCard input 分支 + 空态胶囊在位，
# CardBlockView 内 EmptyView 兜底零残留；两胶囊
# 半径走 Radius.pill。（改判，偿还批二 A-2：
# 分支判别收口 CardFace.derive，本组改锁面型
# switch 的 input/empty 两支 + 子视图在位 +
# derive 内 input 判据；段内 EmptyView 现为附
# 件专属面型的不可达兜底、非整块隐形路径，
# 「无呈现」风险由面型派生与 PD72-4 锁。）
# （沿革：拆分 B9 后 CBK 随 CardBlockView 迁
# $BVIEWS、music_paste_hint 消费腿（Music-
# PillView/CardBlockView 内）改指 $BVIEWS，
# 锁内容不变。）
if echo "$CBK" | grep -q 'case .inputPill' \
   && echo "$CBK" | grep -q 'case .emptyPill' \
   && echo "$CBK" | grep -q 'inputPill' \
   && echo "$CBK" | grep -q 'emptyPill' \
   && has 'i.status == "input"' "$KIND" \
   && has 'media.music_paste_hint' "$BVIEWS" \
   && has 'media.music_click_hint' "$BVIEWS"; then
  ok "K22-5 F7 音乐 input/空态胶囊呈现（面型派生驱动、不再整块隐形）"
else
  bad "K22-5 F7 音乐 input/空态仍无呈现"
fi
# K22-6 F8：error 卡 URL 可点开（openCard 闸）+
# 重试钮接语言键，硬编码「重试」零残留。
# （沿革：拆分 B9 后 K22-5 的 click_hint 腿、
# 本组 retry 腿、K22-7 的 preview_unavailable
# 腿随 CardBlockView/MusicPillView 迁
# MomentBlockViews.swift 改指 $BVIEWS；
# K22-7 旧字面量零残留腿同扩 $BVIEWS。锁
# 内容不变。）
if [ "$(echo "$CBK" | grep -c 'onTapGesture { openCard() }')" -ge 4 ] \
   && has 'media.retry' "$BVIEWS" \
   && ! echo "$CBK" | grep -q 'Text("重试")'; then
  ok "K22-6 F8 error 卡 URL 可点 + 重试钮语言键"
else
  bad "K22-6 F8 error 卡 URL 仍不可点或重试硬编码"
fi
# K22-7 F9：兜底胶囊 URL 常显 + error 注记走语
# 言键，旧「预览不可用」替换式字面量零残留。
if has 'media.preview_unavailable' "$BVIEWS" \
   && ! grep -q '"预览不可用"' "$SRC" "$BVIEWS"; then
  ok "K22-7 F9 兜底胶囊 URL 常显 + 注记语言键"
else
  bad "K22-7 F9 兜底胶囊仍以注记替换 URL"
fi
# K22-8 F10：哔哩哔哩副标题抑制全式（来源 ||
# video 且 URL 含 bilibili/b23.tv）。
if echo "$CBK" | grep -q 'private var isBilibili' \
   && echo "$CBK" | grep -q 'if !isMusic, isBilibili' \
   && echo "$CBK" | grep -q 'cardURL.contains("bilibili")' \
   && echo "$CBK" | grep -q 'cardURL.contains("b23.tv")'; then
  ok "K22-8 F10 B 站副标题抑制 URL 分支在位"
else
  bad "K22-8 F10 B 站副标题抑制仍缺 URL 分支"
fi
# K22-9 F5：ErrBadge 条目带 loc/detail、时间改
# 完整 locale 串（类段内旧 HH:mm:ss 格式串零残
# 留）、detail 行数上限与面板堆栈块在位。
# （取段沿革：拆分 B4 两段改指 $DIAG。）
EBK=$(awk '/^final class ErrBadge/,/^struct ErrBadgeOverlay/' "$DIAG")
EBO=$(awk '/^struct ErrBadgeOverlay/,/^final class DiagLog/' "$DIAG")
if echo "$EBK" | grep -q 'var loc: String' \
   && echo "$EBK" | grep -q 'var detail: String' \
   && echo "$EBK" | grep -q 'f.dateStyle = .medium' \
   && ! echo "$EBK" | grep -q 'dateFormat = "HH:mm:ss"' \
   && echo "$EBK" | grep -q 'kind == "WARN" ? 4 : 8' \
   && echo "$EBO" | grep -q 'e.detail.isEmpty' \
   && echo "$EBO" | grep -q 'e.message.prefix(120)'; then
  ok "K22-9 F5 徽章条目 loc/detail + 完整时间 + 堆栈块"
else
  bad "K22-9 F5 徽章条目信息量未补齐"
fi
# K22-10 F6 销账（I3 已修、本批复核）：面板标题
# 与清除钮走 errbadge 语言键。
if echo "$EBO" | grep -q 'errbadge.title_error' \
   && echo "$EBO" | grep -q 'errbadge.clear'; then
  ok "K22-10 F6 徽章面板文案语言键（销账复核）"
else
  bad "K22-10 F6 徽章面板文案回潮硬编码"
fi
# K22-11 F11：IP 兜底城名过英转中表——cityToCn
# 在位、fetch 生产点单点应用、表 60 条（抽核首
# 尾与港台条目）。
# （拆分第一步改指：取段来源随 WeatherService
# 迁出改为 $WEATHER，锁内容不变。）
# （G-5 改指，feat_weather_i18n：生产点由无条
# 件转表改中文门后转表——中文语言下 F11 机制
# 不变，非中文保留 ipapi 原名是定案口径；门本
# 身另由 WI140-4 锁。）
if has 'static func cityToCn(_ name: String)' "$WEATHER" \
   && has '? Self.cityToCn(raw) : raw' "$WEATHER" \
   && has 'case "Beijing": return "北京"' "$WEATHER" \
   && has 'case "Hong Kong": return "香港"' "$WEATHER" \
   && has 'case "Tainan": return "台南"' "$WEATHER" \
   && [ "$(grep -c 'case ".*": return "' "$WEATHER")" -ge 60 ]; then
  ok "K22-11 F11 IP 城名英转中表 + 生产点单点应用"
else
  bad "K22-11 F11 IP 城名未转中文"
fi
# K22-12 图片页可用区公式对齐 Web（审计 L-4）：
# availH = 全高 − 126 − 40 − safeBottom，呈现
# 顶/底让位同值（判定与呈现同源）；旧 −66 与顶
# 让 66 零残留于本页段。沿革：拆分 B3 后
# 取段改指 $IPAGE（段居新文件尾、尾锚无
# 对、抽至文件尾即全段，锁内容不变）。
IPG=$(awk '/struct ImagePageView/,/^struct ItemImageView/' "$IPAGE")
if echo "$IPG" | grep -qF 'geo.size.height - 126' \
   && echo "$IPG" | grep -qF '.padding(.top, 126)' \
   && echo "$IPG" | grep -qF '40 + geo.safeAreaInsets.bottom' \
   && ! echo "$IPG" | grep -qF 'height - 66' \
   && ! echo "$IPG" | grep -qF '.padding(.top, 66)'; then
  ok "K22-12 图片页可用区公式（顶 126 / 底 40+safe）对齐 Web"
else
  bad "K22-12 图片页可用区公式漂移"
fi
# K22-13 图片页旋转复位（审计 L-5）：视口尺寸
# 变化时倍率钳回 base + 偏移归零（lastViewport
# 记账、resized 分支、contentOffset 复位三件）。
# 取段沿革：拆分 B16 后三件随 Zoomable-
# ImageView 迁 $IMGV，本组改指（锁内容不变）。
if has 'var lastViewport: CGSize' "$IMGV" \
   && has 'let resized = lastViewport != viewport' "$IMGV" \
   && has 'sv.contentOffset = CGPoint(' "$IMGV"; then
  ok "K22-13 图片页视口变化复位（倍率/偏移）在位"
else
  bad "K22-13 图片页旋转复位缺件"
fi

echo "[23] 留白根治 + 复合卡内角规矩 + 浮层内容定高（0.9.54，定案 fix_lift_spacing.md）"
BR=$(awk '/private var rowMain/,/private var liftFaceRadius/' "$EVIEW")
# S23-1 行盒间距机制：HStack spacing 恒 0（尾随
# 幻影间距退役）、旧三元 spacing 零残留；语义间
# 隙就地（todo 文侧 leading 10）。
# 取段沿革：拆分 B13 后 BlockRow 随编辑器
# 视图族迁 MomentEditorView.swift，BR/LF
# 取段改指 $EVIEW（[21] R21-3/R21-9 的 LF
# 同步同式；锁内容不变）。
if echo "$BR" | grep -q 'spacing: 0) {' \
   && ! grep -q 'spacing: block.type == "todo" ? 10 : 8' "$SRC" \
   && echo "$BR" | grep -q 'block.type == "todo" ? 10 : 0'; then
  ok "S23-1 BlockRow 间距恒 0、间隙就地（内容槽 = 行盒全宽）"
else
  bad "S23-1 行盒幻影间距回潮或间隙未就地"
fi
# S23-2 面与行盒同源：行内横向 padding 恒零
# （图/gallery 的 36 对称内缩已于 2026-11-28
# 卡内几何改判退役——面 = 行盒全宽、与余卡同
# 源；改判前本锁为「只剩内缩两处」）；行级
# liftFaceRadius 的 image 分支恒 nil（面在子
# 视图、框随面）。
LF=$(awk '/private var liftFaceRadius/,/private var rowDragOffset/' "$EVIEW")
if [ "$(echo "$BR" | grep -c 'padding(.horizontal,')" = 0 ] \
   && [ "$(echo "$LF" | grep -c 'return nil')" -ge 2 ]; then
  ok "S23-2 卡面 = 行盒同源（行内横向内缩零残留）、图片面框子视图内派生"
else
  bad "S23-2 行内横向内缩回潮或图片行级出框回潮"
fi
# S23-3 引用文内缩单源：行 leading 17（条 3 +
# padding 14）、条挂面缘 overlay（段内 quoteBar
# 只剩 overlay 一处、行内占位条零残留）。
if echo "$BR" | grep -q 'block.type == "quote" ? 17' \
   && echo "$BR" | grep -q '.overlay(alignment: .leading)' \
   && [ "$(echo "$BR" | grep -c 'T.quoteBar')" = 1 ]; then
  ok "S23-3 引用条面缘化、文内缩 17/14 与 MD 同口径"
else
  bad "S23-3 引用行内条回潮或文内缩漂移"
fi
# S23-4 内角规矩机制：CornerRect 按位取角形状
# 在位；图文卡子面、链接/音乐封面 + 骨架、
# gallery 瓦按位、首页图卡图区全走按位取角。
# 沿革：2026-11-28 fix_native_gallery_batch——
# gallery 图瓦角位改走 displayCount（含编辑态
# 添加瓦的计数派生，逐项角位锁见 [77] GA77-4）；
# 同日 fix_gallery_skeleton_spawn——添加瓦退
# 役、角位计数回恒 items.count（逐项锁 GA77-1）。
# 沿革二：2026-11-28 fix_imgtextcard_fill_
# corners——图文卡（上下布局）三态子面收口图
# 区容器单点，段内 CornerRect 总数 6→4（卡图
# 区 3→1、混排 3 不变），下限同步改 4；逐点
# 位与容器结构锁见 GA77-4 改判与 [79] IT79。
# 沿革三：2026-11-28 fix_image_area_tap_
# matrix——图文行（左右布局）四态子面同式
# 收口图半容器单点，段内总数 4→3（行图半
# 3→2、卡图区 1 不变），下限同步改 3；逐
# 点位见 GA77-4 沿革二。
# 沿革四：拆分 B7 后 CornerRect 定义随令牌族
# 迁 MomentTokens.swift，该腿改指 $TOKENS；
# IT 尾锚同步改 extension MemoItem（同 [21]
# R21-5 沿革）。
# 沿革五：拆分 B9 后 IT/CB/GB 三段随块视图
# 余族迁 MomentBlockViews.swift——IT 改自
# $BVIEWS 抽至文件尾、CB/GB 改指 $BVIEWS
# （段内容不变，同 [21] 沿革）。
IT=$(sed -n '/^struct ImgTextBlockView/,$p' "$BVIEWS")
CB=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWS")
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWS")
if has 'struct CornerRect: Shape' "$TOKENS" \
   && [ "$(echo "$IT" | grep -c 'CornerRect(')" -ge 3 ] \
   && [ "$(echo "$CB" | grep -c 'CornerRect(')" -ge 2 ] \
   && echo "$GB" | grep -q '.clipShape(tileCorners(ix, items.count))' \
   && echo "$GB" | grep -q 'tileCorners(ix, 2)' \
   && has 'clipShape(CornerRect(tl: Radius.grid,' "$HOMEF"; then
  ok "S23-4 复合卡子面按位取角全点位（外圆内直）"
else
  bad "S23-4 子面按位取角缺失或回退全角裁切"
fi
# S23-5 gallery 间距单一令牌：gridGap 恒派生
# MediaGeom.gap（2026-11-28 卡内几何改判：两
# 态同缝 4、两端同规，旧内容 4 / 空态 6 两态
# 派生退役），写死字面零残留。
if echo "$GB" | grep -q 'gridGap: CGFloat { MediaGeom.gap }' \
   && echo "$GB" | grep -q 'spacing: gridGap' \
   && ! echo "$GB" | grep -q 'isEmpty ? 6 : 4' \
   && ! echo "$GB" | grep -q 'GridItem(.flexible(), spacing: 4)'; then
  ok "S23-5 gallery 间距单一令牌派生（MediaGeom.gap、两态同缝）"
else
  bad "S23-5 gallery 间距令牌派生漂移或写死回潮"
fi
# S23-6 混排文贴顶：文半 frame 整高 + topLeading
# （与 textLabel 自身 topLeading 合计 ≥2 处）。
if echo "$IT" | grep -q 'maxHeight: .infinity,' \
   && [ "$(echo "$IT" | grep -c 'alignment: .topLeading')" -ge 2 ]; then
  ok "S23-6 混排文本盒整高贴顶（Web .itr-text 口径）"
else
  bad "S23-6 混排文垂直居中回潮"
fi
# S23-7 图片空占位面：实色卡面 cardL
# （contentCard）+ padding 24 + 面内
# LiftFrame（Web .atomic-placeholder）。
# 改判沿革：初版锁 glassCard 玻璃面——Web
# --glass-content-bg 实值为实色、本面独透
# 与同篇诸卡色差（用户 2026-11-29 实报），
# fix_image_card_face_delta 改判实色；本
# 段提取跨数个视图、玻璃零残留锁由 [89]
# SK89-7 以花括号配平段单独承担。
# B16 补注：ImageBlockView 随段 8 迁
# $IMGV，IB 改自 $IMGV 取段、尾锚改判其
# 后继 pickerFileName（段本体口径不变）。
IB=$(awk '/^struct ImageBlockView/,/^func pickerFileName/' "$IMGV")
if echo "$IB" | grep -q '.contentCard(radius: Radius.cardL)' \
   && echo "$IB" | grep -q 'LiftFrame(faceRadius: Radius.cardL)' \
   && echo "$IB" | grep -q '.padding(24)'; then
  ok "S23-7 图片空占位成面（实色卡面）、框随面派生"
else
  bad "S23-7 图片空占位无面、玻璃面回潮或行级借位回潮"
fi
# S23-8 ••• 菜单内容定高：menuPanelH 实测回写
# 在位、面板帧高 = min(内容, cap)、旧撑满式
# maxHeight 帧零残留。
# 沿革：拆分 B13 后 menuPanel/shareExported
# 随 EditorHeaderView 迁 MomentEditorView
# .swift，MP 取段与 menuPanelH 腿改指
# $EVIEW、撑满负腿同扩两文件（锁内容不变）。
MP=$(awk '/private var menuPanel/,/private func shareExported/' "$EVIEW")
if has '@Published var menuPanelH: CGFloat = 0' "$EVIEW" \
   && echo "$MP" | grep -q 'ui.menuPanelH > 0' \
   && echo "$MP" | grep -q '.frame(height: min(' \
   && ! grep -q 'frame(maxHeight: max(200, ui.viewH - 67))' "$SRC" "$EVIEW"; then
  ok "S23-8 ••• 菜单面板内容定高（实测回写）"
else
  bad "S23-8 菜单面板撑满回潮或回写缺失"
fi

echo "[24] 标题胶囊二次编辑根治（字段常驻 + 坞态冻结，定案 fix_title_capsule_reedit.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEW")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEW")
# T24-1 字段常驻（B-4 路径 B 改写）：字段 =
# TitleTextField representable（UIView 实例承
# 载身份，常驻比 SwiftUI 字段更硬）；截断态仍
# 以 opacity 0 在层级、覆盖层呈现；SwiftUI 原
# 生 TextField 与旧条件替换式零残留。
if echo "$CAP" | grep -q 'ZStack {' \
   && echo "$CAP" | grep -q 'TitleTextField(' \
   && echo "$CAP" | grep -qF '.opacity(truncated ? 0 : 1)' \
   && ! echo "$CAP" | grep -qE '(^|[^a-zA-Z])TextField\(' \
   && ! echo "$CAP" | grep -q 'if titleFocused ||'; then
  ok "T24-1 标题字段常驻层级（representable 单一身份、旧字段零残留）"
else
  bad "T24-1 标题字段仍被条件替换出层级或 representable 缺失"
fi
# T24-2 覆盖层置焦路径（B-4 改写）：截断覆盖层
# 在位、整行命中面、点按经 SpatialTapGesture
# 取位调具名入口 activateTitleFromCapsule
# （入口定义在 HDR 段内、记行 + 置焦一份）。
if echo "$CAP" | grep -q 'if truncated {' \
   && echo "$CAP" | grep -q 'contentShape(Rectangle())' \
   && echo "$CAP" | grep -q 'SpatialTapGesture()' \
   && echo "$CAP" | grep -q 'activateTitleFromCapsule(' \
   && echo "$HDR" | grep -q 'EDIT title focus via=capsule'; then
  ok "T24-2 截断覆盖层点按置焦（具名入口 + 取位手势 + Diag 入口行）"
else
  bad "T24-2 截断覆盖层置焦路径缺失"
fi
# T24-3 坞态单点派生：dockCompact 定义一处、
# headerOverlay/capsuleWidth/动画值共用；段内
# scrollY > 30 字面仅剩定义处一处（防口径漂移
# 与会话期坞翻转重建字段）。
if [ "$(echo "$HDR" | grep -c 'scroll.scrollY > 30')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'dockCompact')" -ge 4 ] \
   && echo "$HDR" | grep -q 'let compact = dockCompact'; then
  ok "T24-3 坞态 dockCompact 单点派生（编辑期冻结、双处共用）"
else
  bad "T24-3 坞态派生漂移或会话期仍可翻转"
fi
# T24-4 会话打点：聚焦落定记 session begin 行
# （主线经桥读 Diag 判读二次进入是否真落焦）。
if echo "$CAP" | grep -q 'EDIT title session begin'; then
  ok "T24-4 标题会话 Diag 打点在位"
else
  bad "T24-4 标题会话无 Diag 打点"
fi
# T24-5 既有行为锚（防回退，B-4 联动）：提交
# trim + 空回退（I4 换键后走 editor.untitled
# 键、字面锁同步改判）、Esc 快照源 titleBase
# 两点不移；Enter 收口锚移到字段 Coordinator
# 的 shouldReturn（置 focused=false 辞焦 →
# didEnd 结束支路提交，与旧 onSubmit 等价）。
if echo "$HDR" | grep -q 'trimmed.isEmpty ? Lang.t("editor.untitled") : trimmed' \
   && echo "$CAP" | grep -q 'ui.titleBase = editor.title' \
   && grep -q 'func textFieldShouldReturn' "$TFIELD" \
   && grep -q 'control.focused = false' "$TFIELD"; then
  ok "T24-5 标题提交/快照既有口径 + Enter 收口在 Coordinator 在位"
else
  bad "T24-5 标题既有行为回退"
fi
# T24-6 两分支同构锚：titleCapsule 全段只一处
# 定义、两分支各调一次（compact true/false）；
# 字段宿主与宽公式只有一份，禁分支内另起胶
# 囊构造——竖排渲染异常的根治落在 represent-
# able 尺寸契约（T26-8）、两分支同构是其前提
# （fix_title_vertical_render.md）。
if [ "$(echo "$HDR" | grep -c 'private func titleCapsule')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'titleCapsule(compact: true)')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'titleCapsule(compact: false)')" = 1 ]; then
  ok "T24-6 两分支共用同一胶囊构造点（定义一处、调用两处）"
else
  bad "T24-6 胶囊构造点分裂（分支内另起构造）"
fi
# T24-7 口径对齐锁（AUD-B-02，用户 2026-11-28
# 裁定）：标题胶囊以 Web title.rs / title_
# controller.rs 现行码为准绳——非编辑态超 10
# 标量截断（前 10 +「…」）为正口径，旧 MEMORY
# 「恒显全文」口径作废（该口径在断言层本无锁
# 定，本条为新口径的防回潮锁，非改判旧锁）。
# 锁三点：① 量测串 shown 的状态分流（未聚焦
# 且 >10 标量走截断串）在位；② 截断呈现串构
# 造点（落点入口 disp / 覆盖层 / shown）合计
# ≥3；③ 定宽公式边框项 +41 在位、旧 +40 零残
# 留（Web sync_width = 内容 + 内距 40 + 边
# 框 1，border-box）。
# ③ 沿革（居中批 fix_title_capsule_center）：
# 定宽算式单点化至纯核心 TitleCapsuleLayout
# （TitleTapCaret.swift），③ 改盯纯核心公式
# 字面 + 视图委托调用、HDR 内旧式字面零残
# 留；+41 口径与数值不变。
if echo "$HDR" | grep -q 'unicodeScalars.count > 10 && !titleFocused' \
   && [ "$(echo "$HDR" | grep -c 'scalarPrefix(')" -ge 3 ] \
   && grep -q 'max(titleW, metaW) + 41' "$TCARET" \
   && echo "$HDR" | grep -q 'TitleCapsuleLayout.capsuleWidth(' \
   && ! echo "$HDR" | grep -q 'max(titleW, metaW) + 4'; then
  ok "T24-7 标题口径对齐 Web（非编辑态 10 标量截断 + 定宽 +41 含边框）"
else
  bad "T24-7 标题口径漂移（截断分流/呈现构造/定宽边框项任一缺失）"
fi
# T24-8 预览态居中机制锁（fix_title_capsule_
# center）：预览（shown）态两呈现者的字形居
# 中指令必须显式在位——字段 textAlignment =
# .center（TFIELD 定义侧）、截断覆盖层 multi-
# lineTextAlignment(.center)（CAP 段）。覆盖
# 层此前无自身居中指令：其 Text 帧占满行宽
# 后，字形在帧内按缺省 .leading 排布、贴左
# 内距（预览态偏心层位）；仅有 frame 满宽 +
# 居中对齐视图挡不住字形排布。落点算式的居
# 中前提（[26] startX 居中式）与本条同源。
if grep -q 'f.textAlignment = .center' "$TFIELD" \
   && echo "$CAP" | grep -q 'multilineTextAlignment(.center)'; then
  ok "T24-8 预览态居中指令双形态在位（字段 .center + 覆盖层 multiline .center）"
else
  bad "T24-8 预览态居中指令缺失（覆盖层字形居中回潮）"
fi
# T24-9 定宽公式 + 帧链模型表驱动：TitleTap-
# Caret.swift（含 TitleCapsuleLayout）与内
# 嵌断言体一起以宿主 swiftc 编译运行。两部
# 分都不自证（fix_title_center_short_text
# 改判）：① 定宽公式案例的期望宽按 Web
# sync_width 手算、独立于被测算式；② 帧链
# 模型 inkCenterDeviation 以字段帧构型为
# 入参——定宽帧构型（原点 = 内距、帧宽 =
# 行宽）偏差归 0，坏构型（内容宽帧坐行左
# 缘）须复现 0.9.63/0.9.65 两次设备实测偏
# 差（15.3/14.7，容差 1.6 含墨迹/进距口径
# 差）：同一模型双向受验，不再是旧
# centerDeviation 把居中原点写死进算式、
# 偏差按定义恒 0 的自证式（已废除）。构型
# 本身（app 实际建成哪种帧）不在本表职权
# 内：由 T24-10（定宽帧构造）+ T24-12
# （行宽同源 + 探针链）结构锁守、由设备
# 探针 title_geometry 实测终判。
# 落点算式由 [26] 守。
T24D=$(mktemp -d)
cat > "$T24D/main.swift" <<'TITLEEOF'
// 标题胶囊量测（verify [24] T24-9）：定宽
// 公式 + 帧链模型案例矩阵。期望宽按 Web
// sync_width 公式手算（独立于被测算式）；
// 帧链模型以帧构型为入参双向受验（定宽帧
// 构型归 0、设备坏构型复现实测偏差），非
// 旧 centerDeviation 的恒 0 自证式。
import Foundation

var failures = 0
func runCase(_ name: String, titleW: Double,
             metaW: Double, avail: Double,
             expectW: Double) {
    let w = TitleCapsuleLayout.capsuleWidth(
        titleW: titleW, metaW: metaW,
        avail: avail)
    if abs(w - expectW) > 0.001 {
        failures += 1
        print("FAIL \(name) width got \(w) want \(expectW)")
    }
    // 帧链：行宽由胶囊宽独立导出（内距两侧
    // 对称）；定宽帧构型（原点 = 左内距、
    // 帧宽 = 行宽）下偏差归 0。构型是本式
    // 的输入、不是结论——app 实际构型由
    // T24-10/12 结构锁 + 设备探针守。
    let fw = TitleCapsuleLayout
        .fieldFrameWidth(capsuleWidth: w)
    if abs(fw - (expectW - 40)) > 0.001 {
        failures += 1
        print("FAIL \(name) fieldFrameW got \(fw) want \(expectW - 40)")
    }
    let d = TitleCapsuleLayout
        .inkCenterDeviation(
            capsuleWidth: w,
            fieldFrameX: TitleCapsuleLayout
                .hPad,
            fieldFrameWidth: fw)
    if d > 0.5 {
        failures += 1
        print("FAIL \(name) fixed-frame deviation \(d)")
    }
}

// 坏构型对照（模型双向受验）：帧宽 = 内容
// 进距宽、原点 = 行左缘——0.9.63/0.9.65
// 两次设备实测的字段构型。模型须复现其
// 实测偏差（期望取截图像素量测值；模型按
// 进距宽算得 14.0/13.5，与墨迹量测差
// 1.3/1.2 = 墨迹宽 < 进距宽的口径差，
// 容差 1.6）。
func runBroken(_ name: String,
               capsuleW: Double,
               contentW: Double,
               expectDev: Double) {
    let d = TitleCapsuleLayout
        .inkCenterDeviation(
            capsuleWidth: capsuleW,
            fieldFrameX: TitleCapsuleLayout
                .hPad,
            fieldFrameWidth: contentW)
    if abs(d - expectDev) > 1.6 {
        failures += 1
        print("FAIL \(name) broken-frame deviation got \(d) want ≈\(expectDev)")
    }
}

// 全文态短标题：宽由标题定（70 > meta 40）。
runCase("full-title", titleW: 70, metaW: 40,
        avail: 300, expectW: 111)
// meta 更宽：宽由 meta 定（180），短标题居
// 中于宽胶囊——偏心在此形态最显。
runCase("meta-wider", titleW: 42, metaW: 180,
        avail: 400, expectW: 221)
// 本案数值格（0.9.63 真机）：标题「使用
// 指南」4 字（量测宽 55、非截断、字段形态
// 呈现）× meta「09:56 · 共 147 字」全串
// （宽 82）——宽由 meta 定（123）、行宽
// 83。本格锁：定宽公式在本案数值下同值 +
// 定宽帧构型偏差归 0；同案坏构型（字段帧
// = 内容宽坐行左缘）的实测偏差 15.3 由
// 下方 runBroken 对照复现。
runCase("device-short-title-wide-meta",
        titleW: 55, metaW: 82,
        avail: 300, expectW: 123)
// 无标题占位格（0.9.65 真机）：空标题新建
// 篇——量测串 =「无标题」（进距宽 42），
// meta「13:14 · 共 0 字」宽 68 定胶囊宽
// 109（像素量测互证，见三修报告）。本格
// 锁空标题分流取占位串量宽 + 定宽公式 +
// 定宽帧构型归 0；占位呈现者的段落样式由
// T24-11 锁、同案坏构型实测偏差 14.7 由
// runBroken 对照复现。
runCase("untitled-placeholder",
        titleW: 42, metaW: 68,
        avail: 300, expectW: 109)
// 截断态：titleW = 显示串宽 154（10 字 +
// 省略号），meta 100。
runCase("truncated", titleW: 154, metaW: 100,
        avail: 500, expectW: 195)
// 截断 × meta 更宽：宽由 meta 定（200），显
// 示串 154 居中于 241 宽胶囊——旧覆盖层按
// leading 排布时偏差 (201−154)/2 = 23.5、
// 为偏心最显形态，居中后归 0。
runCase("truncated-meta-wider", titleW: 154,
        metaW: 200, avail: 500, expectW: 241)
// 钳上限：avail 266（坞宽 390 − 124），公式
// 宽 641 钳至 266；行宽 226、定宽帧构型
// 中心仍合。
runCase("clamped-max", titleW: 600, metaW: 100,
        avail: 266, expectW: 266)
// 钳下限：紧凑态 meta 不计（0），公式宽 51
// 抬至下限 66。
runCase("clamped-min", titleW: 10, metaW: 0,
        avail: 300, expectW: 66)
// avail 低于下限：maxW 以 66 兜底。
runCase("avail-floor", titleW: 200, metaW: 50,
        avail: 50, expectW: 66)
// 坏构型对照：两次设备实测构型（内容宽帧
// 坐行左缘）须被同一模型复现。
runBroken("device-0.9.63-short-title",
          capsuleW: 123, contentW: 55,
          expectDev: 15.3)
runBroken("device-0.9.65-placeholder",
          capsuleW: 109, contentW: 42,
          expectDev: 14.7)

if failures == 0 {
    print("TITLE_CENTER_PASS")
} else {
    print("TITLE_CENTER_FAIL \(failures)")
    exit(1)
}
TITLEEOF
SWIFTC24=""
for c24 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c24" ] && [ -x "$c24" ]; then
    SWIFTC24="$c24"; break
  fi
done
if [ -n "$SWIFTC24" ] \
   && "$SWIFTC24" -O -o "$T24D/center_test" \
        "$TCARET" "$T24D/main.swift" 2>"$T24D/err.log" \
   && [ "$("$T24D/center_test" 2>/dev/null)" = "TITLE_CENTER_PASS" ]; then
  ok "T24-9 标题量测表驱动全过（定宽公式 + 帧链模型双向受验）"
else
  bad "T24-9 标题量测失败（swiftc=$SWIFTC24，详见编译/运行输出）"
  sed 's/^/    T24-9: /' "$T24D/err.log" | head -5
  "$T24D/center_test" 2>/dev/null | sed 's/^/    T24-9: /' | head -5
fi
rm -rf "$T24D"
# T24-10 字段定宽帧机制锁（fix_title_
# center_short_text 改判；前身为 fix_title_
# capsule_center2 的弹性帧锁）：字段行内
# 居中两度栽在「按意图断言」——初版
# sizeThatFits 契约（0.9.63 真机证伪：字
# 段有效帧为内容宽且坐行左缘、偏差 =
# (行宽 − 标题宽)/2）、二修弹性帧
# .frame(maxWidth: .infinity)（提议经父
# 级透传、决定性量测仍落内容宽一档，
# 0.9.65 真机复报真实短标题仍不居中、证
# 伪）。现行构造：字段帧宽由胶囊自身定
# 宽值派生钉死——字段修饰链（CAP 段
# TitleTextField( 起、至 if truncated
# 止）内必须有 .frame(width:
# capsuleWidth - 40)（定宽帧不经协商、
# 恒以定值向子视图提议），且同段不得再
# 有弹性帧（防新旧叠加回潮）。覆盖层自
# 身的满宽帧在 if truncated 之后、不在
# 本段，不构成代偿。本锁守构造、实效由
# 设备探针 title_geometry 终判（T24-12
# 锁其链）。
FIELDSEG=$(echo "$CAP" | awk '/TitleTextField\(/,/if truncated \{/')
if echo "$FIELDSEG" | grep -q 'TitleTextField(' \
   && echo "$FIELDSEG" | grep -qF '.frame(width: capsuleWidth - 40)' \
   && ! echo "$FIELDSEG" | grep -qF '.frame(maxWidth: .infinity)'; then
  ok "T24-10 字段定宽帧在位（帧宽由胶囊定宽值派生、与协商脱钩）"
else
  bad "T24-10 字段定宽帧缺失或弹性帧回潮（短标题居中回潮）"
fi
# T24-11 占位居中机制锁（fix_title_center_
# short）：空标题时呈现者是字段占位串
# （attributedPlaceholder），其绘制对齐
# 只认属性串自带的段落样式——字段 text-
# Alignment（T24-8）只管文本本体、T24-9
# 模型以量测串为呈现文本、T24-10 锁帧
# 宽，三者均不及占位：0.9.65 真机空标题
# 截图标题墨迹贴行左缘（偏差 −14.7pt）
# 逃过全部既有断言。结构锁：占位串构造
# 单点（TitleTextField.applyFont，全仓
# 唯一 attributedPlaceholder 赋値处）内
# 必须有段落样式 .center 且经 .para-
# graphStyle 入串。
APPLYSEG=$(awk '/static func applyFont/,/^    }/' "$TFIELD")
if echo "$APPLYSEG" | grep -q 'attributedPlaceholder' \
   && echo "$APPLYSEG" | grep -q 'alignment = .center' \
   && echo "$APPLYSEG" | grep -q '.paragraphStyle'; then
  ok "T24-11 占位串居中段落样式在位（空标题占位呈现者自带居中指令）"
else
  bad "T24-11 占位串缺居中段落样式（空标题占位左偏回潮）"
fi
# T24-12 行宽同源 + 设备探针链锁（fix_
# title_center_short_text）：① 行宽同源
# ——字段定宽帧与落点映射的 rowW 必须同
# 出「胶囊宽 − 40」一式：MomentApp.swift
# 内该字面恰两处（定宽帧 + activate-
# TitleFromCapsule 的 rowW），任一处改道
# （改内距、改帧宽来源）即不再同源、本
# 锁红。② 探针链——设备侧量测通道全链
# 在位：控制面字段弱引用 + 几何读数法
# （TitleTextField）、胶囊注册面 title-
# Geometry 状态键（MomentApp）、探针与
# 场景登记（MomentBridgeUITest）。本锁守
# 「下版装机后主线能以数字验收」的通道
# 本身；偏差数值由景 title_center_
# geometry 装机首跑给出。
# 沿革：拆分 B13 后 activateTitleFrom-
# Capsule 与 titleGeometry 状态键随
# EditorHeaderView 迁 MomentEditorView
# .swift，ACTSEG 取段/同源计数/状态键腿
# 改指 $EVIEW（恰两处口径不变）。
ACTSEG=$(awk '/private func activateTitleFromCapsule/,/^}/' "$EVIEW")
if [ "$(grep -c 'capsuleWidth - 40' "$EVIEW")" = 2 ] \
   && echo "$ACTSEG" | grep -q 'capsuleWidth - 40' \
   && has 'weak var fieldView' "$TFIELD" \
   && has 'func titleGeometryString' "$TFIELD" \
   && has '"titleGeometry"' "$EVIEW" \
   && has '"title_geometry"' "$UITEST" \
   && has 'title_center_geometry' "$UITEST"; then
  ok "T24-12 行宽同源（定宽帧与落点 rowW 同式）+ 标题几何探针链在位"
else
  bad "T24-12 行宽同源破裂或标题几何探针链缺环"
fi
# T24-13 文本体居中机制锁（fix_title_glyph_
# center，五修）：帧环已正后字形环未合——
# 0.9.66 桥自办设备实证：展示态短标题帧
# 偏差 0.05、textRect 偏差 0.05 皆正，字
# 形偏差 15.0/16.2、字形左缘与 textRect
# 左缘逐值重合。定案与占位案（三修）同
# 型：文本本体经 plain 赋值（make/update
# 两处、字段文件内 attributedText 零出
# 现）后按 defaultTextAttributes 物化为
# 属性串，其段落对齐只认串自带段落样
# 式，而构造单点 applyFont 此前只给占位
# 钉了段落样式、文本本体同缺——text-
# Alignment（T24-8）不及属性串层。结构
# 锁：① applyFont 段内居中段落样式恰一
# 份构造（alignment = .center 恰 1）且
# 经 .paragraphStyle: centerPara 恰两处
# 入串（defaultTextAttributes + attri-
# butedPlaceholder，两呈现者同点同式、
# 不许各备一份漂移）；② 普查——全仓
# defaultTextAttributes 赋值恰 1 处
# （构造单点外不得另起属性构造）、
# TitleTextField.swift 内 attributedText
# 零出现（不得新增属性串赋值路径绕开
# 构造单点）。实效由景 title_center_
# geometry 四格装机续跑终判。
if echo "$APPLYSEG" | grep -q 'defaultTextAttributes' \
   && [ "$(echo "$APPLYSEG" | grep -c '.paragraphStyle: centerPara')" = 2 ] \
   && [ "$(echo "$APPLYSEG" | grep -c 'alignment = .center')" = 1 ] \
   && [ "$(grep -h 'defaultTextAttributes =' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && ! grep -q 'attributedText' "$TFIELD"; then
  ok "T24-13 文本体居中段落样式在位（与占位同点同式、属性构造单点普查合）"
else
  bad "T24-13 文本体缺居中段落样式或属性构造单点破裂（真实短标题左偏回潮）"
fi
# T24-14 空文本插入点口径锁（fix_title_
# caret_start 改判，原 fix_title_caret_
# center 的居中锁）：沿革——0.9.67 桥自办
# 占位格以胶囊中心量光标得偏差 23.2 判
# 红，0.9.68 据此落 TitleField.caretRect
# 覆盖强制居中；用户 2026-11-28 18:28 实
# 拍裁定：光标插在占位字中间属怪异，系统
# 原行为（落占位行起始缘 = 占位块起始
# 缘、开头位）即正解——错在指标（拿胶囊
# 中心量光标），不在行为。本锁随指标一
# 并改判（python 派生普查，弱形态计点为
# 零、不入 [73] 棘轮存量，同 [74] 组纪
# 律）：① 全 app Swift 中 caretRect 覆盖
# 恒零（撤销零残留、系统 caretRect 全直
# 通，覆盖回潮即红）；② 占位格新量法在
# 位——几何串发 p= 占位块两缘段（占位属
# 性串派生）、探针透 placeholderL、场景
# 断言 placeholder_caret_at_block_start
# 以 num("placeholderL") 为参照；③ 旧量
# 法断言名 caret_centered 退役零残留；
# ④ 派生基线修正（2026-11-29 fix_bridge_
# verify_followups）：p= 改经 TextKit
# usedRect 以字段现行字体布局派生——旧
# ph.size() advance 和与 caret 治理字体
# 不同基、类别差一档恒偏 2.7pt（0.9.71
# 装机两跑同值定性为量法漂移、非光标回
# 归）；判据（块起始缘参照、≤1.0）不变，
# 本款锁派生形态：usedRect 在位且
# ph.size() 零残留、pf/ph 字体基对照段
# 在位。
T24COUT=$(python3 - <<'PYEOF'
import glob, sys
total = 0
ttf = ""
uit = ""
for path in sorted(glob.glob("./*.swift")):
    src = open(path, encoding="utf-8").read()
    total += src.count("override func caretRect")
    if path.endswith("TitleTextField.swift"):
        ttf = src
    if path.endswith("MomentBridgeUITest.swift"):
        uit = src
problems = []
if total != 0:
    problems.append(
        "caretRect override census %d != 0"
        % total)
if ";p=" not in ttf or \
        "attributedPlaceholder" not in ttf:
    problems.append(
        "placeholder block edges (p=) missing")
if 'payload["placeholderL"]' not in uit:
    problems.append("probe placeholderL missing")
if "placeholder_caret_at_block_start" \
        not in uit or \
        'num("placeholderL")' not in uit:
    problems.append(
        "block-start metric missing/drifted")
if "caret_centered" in uit:
    problems.append(
        "retired caret_centered still present")
if "ph.size()" in ttf:
    problems.append(
        "size()-sum block derivation residue")
if "usedRect(for:" not in ttf:
    problems.append(
        "TextKit usedRect derivation missing")
if ";pf=" not in ttf or ";ph=" not in ttf:
    problems.append(
        "font-basis readback segments missing")
if 'payload["fieldFontSize"]' not in uit \
        or 'payload["placeholderFontSize"]' \
        not in uit:
    problems.append(
        "font-basis payload keys missing")
if problems:
    print("T24-14 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("T24-14 OK")
PYEOF
)
if [ "$T24COUT" = "T24-14 OK" ]; then
  ok "T24-14 空文本插入点口径改判在位（caretRect 覆盖零残留、占位格以块起始缘为参照、旧居中量法退役、p= 派生经 TextKit 字段字体基）"
else
  bad "T24-14 空文本插入点口径破裂（覆盖回潮或占位格量法漂移回胶囊中心）：$T24COUT"
fi

echo "[25] 桥内 UI 自检驱动（方案 plan_ui_selftest_driver.md）"
# 本组随 U 批分期生长：U0 地基条目（B25-U0-*）
# 先行；方案 §7.3 的 B25-1..9（注册表/锚点/夹具
# 卫生/禁区等）属 U1–U3，落码时按原编号补入本
# 组，此处留位注明，不预设空断言。
# B25-U0-1 在席注册表：定义在转场宿主文件；登
# 记点在 push/替换两处会话点、注销点在会话收口
# （endSession），且注销带会话令牌（防旧会话误
# 清新在席）。
if has 'final class EditorSeatRegistry' "$TRANS" \
   && has 'func seat(editor:' "$TRANS" \
   && has 'func unseat(token:' "$TRANS" \
   && [ "$(grep -c 'EditorSeatRegistry.shared.seat(' "$TRANS")" = 2 ] \
   && has 'EditorSeatRegistry.shared.unseat(' "$TRANS"; then
  ok "B25-U0-1 在席注册表在位（登记×2/令牌注销）"
else
  bad "B25-U0-1 在席注册表或会话点接线缺失"
fi
# B25-U0-2 导航通道：请求-应答两口（open/close）
# + 接线口 + 宿主关闭点（pop 回根）；打开走
# pushEditor 正规路径（通道内无第二呈现栈的字
# 面标志：popToRootViewController 只此关闭点）。
if has 'final class BridgeNavigationChannel' "$TRANS" \
   && has 'func wire(host:' "$TRANS" \
   && has 'func requestOpen(' "$TRANS" \
   && has 'func requestClose(' "$TRANS" \
   && has 'func dismissSeatedEditor(' "$TRANS" \
   && has 'popToRootViewController' "$TRANS" \
   && has 'kind: "open", onOpenMemo: openLinked' "$TRANS"; then
  ok "B25-U0-2 桥导航通道在位（open/close/接线/宿主关闭点）"
else
  bad "B25-U0-2 桥导航通道缺环"
fi
# B25-U0-3 根视图接线：ListView 探针点把宿主/库
# 交给通道（与 attach 同点位）。
if has 'BridgeNavigationChannel.shared.wire(' "$HOMEF"; then
  ok "B25-U0-3 根视图通道接线在位"
else
  bad "B25-U0-3 根视图未接线导航通道"
fi
# B25-U0-4 拒绝口径五码齐全（通道内部码 + 错误
# 表既有码的字面都在 BridgeNavError 定义处）。
if has 'return "nav_unavailable"' "$TRANS" \
   && has 'return "read_only_mode"' "$TRANS" \
   && has 'return "memo_not_found"' "$TRANS" \
   && has 'return "memo_busy"' "$TRANS" \
   && has 'return "nav_timeout"' "$TRANS"; then
  ok "B25-U0-4 导航拒绝口径五码齐全"
else
  bad "B25-U0-4 导航拒绝口径缺码"
fi
# B25-U0-5 memo_busy 接线（U1 扩）：在席判定消
# 费点三处——块级两工具（删块/移块）+ 软删（在
# 席篇软删后编辑器落盘即复活，与块写同型，主
# 线裁定在席即拒不分脏净）；判定枚举在位且分
# 叉比对走规范哈希。恢复/永删不设守卫（待删集
# 与在席恒不相交，论证见 BTOOLS 的守卫注释）。
if [ "$(grep -c 'BridgeEditorSeat.seatedConflict(' "$BTOOLS")" = 3 ] \
   && has 'enum BridgeEditorSeat' "$BTOOLS" \
   && has 'static func isDiverged' "$BTOOLS" \
   && has '"memo_busy"' "$BTOOLS"; then
  ok "B25-U0-5 memo_busy 在席判定接线（删块/移块/软删三处）"
else
  bad "B25-U0-5 在席判定缺失或消费点不齐"
fi
# B25-U0-6 Diag 打点：注册/注销各一行、导航请
# 求/成功/拒绝各一行（与既有 BRIDGE 打点同风格，
# 主线经 diag_tail 判读）。
if has 'BRIDGE seat register memo=' "$TRANS" \
   && has 'BRIDGE seat unregister memo=' "$TRANS" \
   && has 'BRIDGE nav wire' "$TRANS" \
   && has 'BRIDGE nav request open memo=' "$TRANS" \
   && has 'BRIDGE nav open ok memo=' "$TRANS" \
   && has 'BRIDGE nav open rejected memo=' "$TRANS" \
   && has 'BRIDGE nav request close' "$TRANS" \
   && has 'BRIDGE nav close ok memo=' "$TRANS" \
   && has 'BRIDGE nav close rejected code=' "$TRANS"; then
  ok "B25-U0-6 导航/在席 Diag 打点齐全"
else
  bad "B25-U0-6 导航/在席 Diag 打点缺项"
fi
# B25-U0-7 在席类工具入册计数（U1 改写）：U0 期
# 的「未入册」边界已由 U1 正式入册取代——清单
# 内 editor_* 恰 6 件（M2 数据写 2 + 在席 4），
# 多一件少一件都是漂移。
if [ "$(grep -c '"editor_' "$BPROTO")" = 6 ]; then
  ok "B25-U0-7 在席工具已入册（清单 editor_* 恰 6 件）"
else
  bad "B25-U0-7 工具清单 editor_* 计数漂移"
fi
# ── U1 条目（方案 §7.3 的 B25-1..9）──
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEW")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEW")
ucode=$(grep -v '^[[:space:]]*//' "$UITEST")
# B25-1 文件与构建：驱动文件在位且进 build 三
# 名单（每遍名单 + 专属 .o + 链接行）；push_
# small 名单在本机仓外、存在时同查（tree 上由
# 构建本身兜底：名单漏名则文件不到、构建即红）。
PUSHSM=../../../../../tree-sync/push_small.py
pushok=1
if [ -f "$PUSHSM" ]; then
  for n in MomentBridgeUITest.swift TitleTextField.swift TitleTapCaret.swift; do
    grep -q "$n" "$PUSHSM" || pushok=0
  done
fi
if [ -f "$UITEST" ] && [ -f "$TFIELD" ] && [ -f "$TCARET" ] \
   && [ "$(grep -c 'MomentBridgeUITest.swift' "$SH")" -ge 3 ] \
   && has 'bridge_uitest.o' "$SH" && has 'title_field.o' "$SH" \
   && has 'title_caret.o' "$SH" && [ "$pushok" = 1 ]; then
  ok "B25-1 驱动三文件在位 + 构建/推送名单齐全"
else
  bad "B25-1 驱动文件或构建名单缺失"
fi
# B25-2 能力门：uiTestScopeTools 四件集合 + ops
# 门分支在分发器；uitest_run 在 twoStageTools。
uitestset=$(sed -n '/static let uiTestScopeTools/,/\]/p' "$BTOOLS" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort | tr '\n' ' ')
if [ "$uitestset" = "uitest_get_result uitest_list_surfaces uitest_measure uitest_run " ] \
   && has 'Self.uiTestScopeTools.contains(name)' "$BTOOLS" \
   && sed -n '/static let twoStageTools/,/\]/p' "$BTOOLS" | grep -q '"uitest_run"'; then
  ok "B25-2 驱动能力门（ops 集合 + 门分支 + 两段提交）"
else
  bad "B25-2 驱动能力门缺失"
fi
# B25-3 受限集排除：safeLimitedTools 字面量与
# uitest 四名交集为空（逐名查）。
safeset2=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLS")
safeok=1
for t in uitest_list_surfaces uitest_run uitest_get_result uitest_measure; do
  echo "$safeset2" | grep -q "\"$t\"" && safeok=0
done
if [ "$safeok" = 1 ]; then
  ok "B25-3 驱动工具不在安全模式受限集（安全模式一律 safe_mode_limited）"
else
  bad "B25-3 驱动工具混入受限集"
fi
# B25-4 单一来源：胶囊点按的记行字面在 HDR 段
# 内只此一份（入口定义处）；手势体只剩入口调
# 用；toggle/close 具名入口各一份且钮体调用。
if [ "$(echo "$HDR" | grep -c 'EDIT title focus via=capsule')" = 1 ] \
   && echo "$CAP" | grep -q 'activateTitleFromCapsule(' \
   && ! echo "$CAP" | grep -q 'onTapGesture' \
   && [ "$(echo "$HDR" | grep -c 'func toggleEditorMenu()')" = 1 ] \
   && [ "$(echo "$HDR" | grep -c 'func closeEditor()')" = 1 ] \
   && echo "$HDR" | grep -q 'toggleEditorMenu()' \
   && echo "$HDR" | grep -q 'closeEditor()'; then
  ok "B25-4 具名入口单一来源（胶囊/菜单钮/关闭三处）"
else
  bad "B25-4 具名入口缺失或动作体仍内联"
fi
# B25-5 注册点齐全：UITestAnchor 定义在位；三
# 个注册 id 字面在位（胶囊/菜单面/编辑器面）。
# 沿革：拆分 B13 后三注册面随编辑器视图族
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has 'struct UITestAnchor' "$UITEST" \
   && has '"editor.titleCapsule"' "$EVIEW" \
   && has '"editor.menuPanel"' "$EVIEW" \
   && has '"editor.view"' "$EVIEW"; then
  ok "B25-5 驱动注册点齐全（锚点 + 三面）"
else
  bad "B25-5 注册点缺失"
fi
# B25-6 夹具守卫：登记集校验 + fixture_guard 回
# 码；清理链三件（softRemove + commitPending-
# Deletion + libraryHash 对账）与 hygiene_failed
# 回码字面在位。
if echo "$ucode" | grep -q 'fixture_guard' \
   && echo "$ucode" | grep -q 'softRemove' \
   && echo "$ucode" | grep -q 'commitPendingDeletion' \
   && echo "$ucode" | grep -q 'libraryHash' \
   && echo "$ucode" | grep -q 'hygiene_failed'; then
  ok "B25-6 夹具双标记守卫 + 清理链 + 卫生回码在位"
else
  bad "B25-6 夹具守卫/清理链缺失"
fi
# B25-7 禁区零触碰：驱动代码行零 UITouch/
# UIEvent(/performSelector/exportZip(；对
# Library 的写调用只许白名单三符号（create/
# softRemove/commitPendingDeletion），persist
# 只许夹具自篇（persist(fixture 形参锚）。
# 定名豁免（fix_adjudicate_0993_cells 附带格
# G3）：.deleteBlock( 仅许 undo 景 G3 步段内
# 恰 2 处——被测面即 EditorModel.deleteBlock
# 的删除同点撤销、无第二驱动路径可达（桥工
# 具删块走库路径且与在席编辑互斥）；作用面
# 限本景夹具在席编辑器（与 undo 步直调
# ed.undo() 同信任域），段外任一新增即红。
B257G3="$(awk '/static func revokeDeleteStep/,/^enum /' "$UITEST" | grep -v '^[[:space:]]*//')"
if ! echo "$ucode" | grep -q 'UITouch' \
   && ! echo "$ucode" | grep -q 'UIEvent(' \
   && ! echo "$ucode" | grep -q 'performSelector' \
   && ! echo "$ucode" | grep -q 'exportZip(' \
   && ! echo "$ucode" | grep -qE '\.(deletePermanent|restoreDeleted|deleteCommitted|moveBlock)\(' \
   && [ "$(echo "$ucode" | grep -c '\.deleteBlock(')" = 2 ] \
   && [ "$(printf '%s' "$B257G3" | grep -c '\.deleteBlock(')" = 2 ] \
   && echo "$ucode" | grep -q '\.create()'; then
  ok "B25-7 驱动禁区零触碰（无事件注入/私有 API，写面白名单；G3 段内 deleteBlock 定名豁免恰 2）"
else
  bad "B25-7 驱动触碰禁区"
fi
# B25-8 打点齐全：UITEST 模板行（run begin/
# step/assert fail/fixture/hygiene/run end/
# restore failed）齐备。
diagok=1
for s in 'UITEST run begin' 'UITEST step' \
         'UITEST assert fail' 'UITEST fixture create' \
         'UITEST fixture cleanup' 'UITEST hygiene' \
         'UITEST restore failed' 'UITEST run end'; do
  grep -q "$s" "$UITEST" || diagok=0
done
if [ "$diagok" = 1 ]; then
  ok "B25-8 UITEST 打点模板齐全"
else
  bad "B25-8 UITEST 打点缺项"
fi
# B25-9 并发门与检查序：四码在位；受理序在
# run() 函数段内查——前置门（read_only_mode/
# ops_disabled）必须在驱动受理调用（begin，
# 并发门在其内）之前。
runseg=$(awk '/static func run\(/,/static func getResult/' "$UITEST")
rpos=$(echo "$runseg" | grep -n 'read_only_mode' | head -1 | cut -d: -f1)
bpos=$(echo "$runseg" | grep -n 'UITestDriver.shared.begin(' | head -1 | cut -d: -f1)
if echo "$ucode" | grep -q 'device_busy' \
   && echo "$ucode" | grep -q 'driver_busy' \
   && echo "$ucode" | grep -q 'aborted_user_active' \
   && echo "$ucode" | grep -q 'restore_failed' \
   && echo "$runseg" | grep -q 'ops_disabled' \
   && [ -n "$rpos" ] && [ -n "$bpos" ] && [ "$rpos" -lt "$bpos" ]; then
  ok "B25-9 并发门四码 + 前置门先于并发门的检查序"
else
  bad "B25-9 并发门缺码或检查序不对"
fi
# B25-10 名集镜像（方案 §7.3 交叉引用）：B16-3
# 的逐名枚举集与 BPROTO 清单名集差集为空——防
# [16] 与 [25] 两组各说各话（四方口径的仓内半
# 边；中继侧由 B16-15 盯）。
b163names=$(sed -n '/^for t in bridge_status/,/; do/p' "$0" \
  | grep -oE '[a-z_]+' | grep -v '^for$\|^in$\|^do$\|^t$' | sort -u)
protonames2=$(sed -n '/static let toolNames/,/\]/p' "$BPROTO" \
  | grep -o '"[a-z_]*"' | tr -d '"' | sort -u)
if [ "$b163names" = "$protonames2" ]; then
  ok "B25-10 B16-3 枚举名集与协议清单镜像一致"
else
  bad "B25-10 B16-3 枚举与协议清单漂移"
fi

# ── U4a 条目（B25-U4a-1..7，插 B25-10 后）──
# B25-U4a-1 场景目录查表：catalog 定义在位、
# begin() 走 Self.catalog 查表、七景名全注册
# （S1 + U4a 六景），无单景硬编码特判残留。
u4aok=1
for s in 'static let catalog' 'Self.catalog\[scenario\]' \
         'title_capsule_reedit' \
         'title_capsule_reedit_compact' \
         'title_caret_assert' 'title_commit_escape' \
         'done_capsule_cycle' 'slash_menu_flow' \
         'block_type_matrix'; do
  echo "$ucode" | grep -q "$s" || u4aok=0
done
if [ "$u4aok" = 1 ] \
   && ! echo "$ucode" | grep -q 'scenario == "title_capsule_reedit"'; then
  ok "B25-U4a-1 场景目录查表 + 七景全注册（无单景特判）"
else
  bad "B25-U4a-1 场景目录或注册名缺失"
fi
# B25-U4a-2 ctx 跨步存储：store 字段在位且六
# 景有消费点（blockIdByType/expectedCaret 等
# 键经 store 传递，非场景专属 ctx 字段）。
if echo "$ucode" | grep -q 'var store: \[String: Any\]' \
   && echo "$ucode" | grep -q 'store\["blockIdByType"\]' \
   && echo "$ucode" | grep -q 'store\["expectedCaret"\]'; then
  ok "B25-U4a-2 ctx 跨步存储在位且有消费点"
else
  bad "B25-U4a-2 ctx 跨步存储缺失"
fi
# B25-U4a-3 步证据前缀：步记录 Diag 过滤含
# SLASH /SCROLL 两前缀（U4a 新增证据面）。
if echo "$ucode" | grep -q '"SLASH "' \
   && echo "$ucode" | grep -q '"SCROLL "'; then
  ok "B25-U4a-3 步证据前缀含 SLASH/SCROLL"
else
  bad "B25-U4a-3 步证据前缀缺失"
fi
# B25-U4a-4 复原链清三位：restore 内斜杠/链
# 接表单/音乐输入三位置 nil（夹具编辑器限定）。
if echo "$ucode" | grep -q 'ed.slashBlockId = nil' \
   && echo "$ucode" | grep -q 'ed.linkFormBlockId = nil' \
   && echo "$ucode" | grep -q 'ed.focusMusicId = nil'; then
  ok "B25-U4a-4 复原链清斜杠/链接/音乐三位"
else
  bad "B25-U4a-4 复原链三位清理缺失"
fi
# B25-U4a-5 注册面扩展四处：doneCapsule/
# slashPanel 两新面 + scroll 滚动锚 +
# editor.view 的 dockCompact 读数。
# 沿革：拆分 B13 后五注册腿随编辑器视图族
# 迁 MomentEditorView.swift，改指 $EVIEW。
if grep -q '"editor.doneCapsule"' "$EVIEW" \
   && grep -q '"editor.slashPanel"' "$EVIEW" \
   && grep -q 'UITestScrollAnchor' "$EVIEW" \
   && grep -q '"dockCompact"' "$EVIEW" \
   && grep -q '"editor.scroll"' "$EVIEW"; then
  ok "B25-U4a-5 注册面扩展（完成胶囊/斜杠/滚动锚/坞态读）"
else
  bad "B25-U4a-5 注册面扩展缺处"
fi
# B25-U4a-6 待办勾选具名入口：EditorModel 定
# 义 toggleTodoChecked、勾选钮与驱动同呼此入
# 口（单一来源，防两处内联漂移）。
# 沿革：拆分 B13 后勾选钮调用点随 BlockRow
# 迁 MomentEditorView.swift，该腿改指
# $EVIEW（定义腿留 $SRC EditorModel）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if grep -q 'func toggleTodoChecked' "$EMODEL" \
   && grep -q 'editor.toggleTodoChecked(block)' "$EVIEW" \
   && echo "$ucode" | grep -q 'toggleTodoChecked(todo)'; then
  ok "B25-U4a-6 toggleTodoChecked 具名入口三方同源"
else
  bad "B25-U4a-6 toggleTodoChecked 入口缺失或仍内联"
fi
# B25-U4a-7 EDT-09 现行口径：完成胶囊景断言
# 以键盘通知行（EDIT kb visible=）与三行序为
# 准（fix_donecapsule_retract 后机制），驱动内
# 无 safeArea 派生键盘的旧口径字面。
if echo "$ucode" | grep -q 'EDIT kb visible=1' \
   && echo "$ucode" | grep -q 'EDIT kb visible=0' \
   && echo "$ucode" | grep -q 'triple_ordered' \
   && ! echo "$ucode" | grep -q 'safeAreaInsets'; then
  ok "B25-U4a-7 完成胶囊景以 kb 通知行 + 三行序断言"
else
  bad "B25-U4a-7 完成胶囊断言口径漂移"
fi

# ── E3 条目（转换语义单点化，impl_conversion_e3.md；
# 场景本体 EDT-16/17 归 U4a，本组只锁落码构造）──
# B25-E3-1 转换单点：convertNodeType 定义恰 1、
# clearTypeFields 定义恰 1；调用点全集逐个点名
# 恰 3——① setBlockType（块菜单路径）② applySlash
# 的 convert 闭包（斜杠路径）③ convertSmartPrefix
# （E1 智能前缀路径）。③系 2026-11-27 跨批对账
# 改锚：F-02 智能前缀转换与斜杠同构、正当经同
# 一漏斗（逐点列名与正当性见 impl_editor_loop_
# e1.md F-02 节）；三段各恰 1 + 总数恰 3，防无
# 名第四点混入、亦防任一点名路径脱漏斗。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
E3SEG_MENU=$(awk '/func setBlockType/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
E3SEG_SLASH=$(awk '/func applySlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
E3SEG_SMART=$(awk '/func convertSmartPrefix/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if [ "$(grep -c 'func convertNodeType' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func clearTypeFields' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'convertNodeType(b' "$EMODEL")" = 3 ] \
  && [ "$(echo "$E3SEG_MENU" | grep -c 'convertNodeType(b')" = 1 ] \
  && [ "$(echo "$E3SEG_SLASH" | grep -c 'convertNodeType(b')" = 1 ] \
  && [ "$(echo "$E3SEG_SMART" | grep -c 'convertNodeType(b')" = 1 ]; then
  ok "B25-E3-1 转换单点在位（定义 1 + 三路径逐点点名：菜单/斜杠/智能前缀）"
else
  bad "B25-E3-1 转换单点缺失或路径未收敛"
fi
# B25-E3-2 变体保留负查（M-04）：全文件不得再
# 有 calloutType 赋值写点（旧斜杠恒写 note 已删；
# 读取面 calloutVariant 不在此列）。
if [ "$(grep -c '\["calloutType"\] =' "$SRC")" = 0 ]; then
  ok "B25-E3-2 calloutType 零写点（重转变体保留）"
else
  bad "B25-E3-2 calloutType 出现写点（变体可能被抹）"
fi
# B25-E3-3 整表互换（F-04）：互换早路注释锚位
# 于 promoteListItem 调用之前（顺序即语义：先
# 判互换、才升格），且早路内含 start 清除。
swappos=$(grep -n '整表换型（F-04' "$EMODEL" | head -1 | cut -d: -f1)
prompos=$(grep -n 'promoteListItem(list: list, item: target)' "$EMODEL" | head -1 | cut -d: -f1)
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ -n "$swappos" ] && [ -n "$prompos" ] && [ "$swappos" -lt "$prompos" ] \
  && grep -q 'op_convert Item 臂' "$EMODEL"; then
  ok "B25-E3-3 列表互换整表换型早路在升格之前"
else
  bad "B25-E3-3 整表互换早路缺失或顺序漂移"
fi
# B25-E3-4 start 传递（F-05）：exitListItem 尾
# 表传递恰 2 处、mergeListItemBackward 首项摘
# 除递增恰 3 处；三个 start 助手定义各 1。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'setListStart(nl, listStart(of: list)' "$EMODEL")" = 2 ] \
  && [ "$(grep -c 'shiftListStart(list, by: 1)' "$EMODEL")" = 3 ] \
  && [ "$(grep -c 'func listStart(of' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func setListStart' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func shiftListStart' "$EMODEL")" = 1 ]; then
  ok "B25-E3-4 start 传递两处 + 首项递增三处齐全"
else
  bad "B25-E3-4 start 传递/递增计数漂移"
fi
# B25-E3-5 逐行拆项 + 剥前缀 + 尾随空段
# （F-06/M-05/M-03）：行集三助手定义在位、列表
# case 走 listLineRuns、尾随空段助手单点共用
# （ensureTrailingEmptyPara 定义 1 + 调用 3；
# 计数原为 3，callout 扩围微批新增斜杠调用 1
# 后改判为 4，见 fix_callout_trailing_para.md）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'func stripMdLineRuns' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func listLineRuns' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func runsSplitByLine' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'let lineRuns = listLineRuns(b)' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'ensureTrailingEmptyPara' "$EMODEL")" = 4 ]; then
  ok "B25-E3-5 逐行拆项/剥前缀/尾随空段构造齐全"
else
  bad "B25-E3-5 F-06/M-05/M-03 构造缺失"
fi
# B25-E3-6 callout 尾随空段（微批
# fix_callout_trailing_para.md，Web op_convert
# 顶层臂 callout 与 todo 同臂）：菜单路径补段
# 条件扩为 todo||callout 恰 1；斜杠 callout
# convert（全文件恰 1）后紧跟顶层守卫补段——
# 守卫与调用在其后 8 行内同在（列表项升格路
# 守卫外不补，Web Item 臂同口径）。
calloutpos=$(grep -n 'convert("callout")' "$EMODEL" | head -1 | cut -d: -f1)
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'type == "todo" || type == "callout"' "$EMODEL")" = 1 ] \
  && [ -n "$calloutpos" ] \
  && sed -n "${calloutpos},$((calloutpos + 8))p" "$EMODEL" | grep -q 'if parentList == nil' \
  && sed -n "${calloutpos},$((calloutpos + 8))p" "$EMODEL" | grep -q 'ensureTrailingEmptyPara(after: b)'; then
  ok "B25-E3-6 callout 尾随空段两路径接入（菜单扩条件 + 斜杠顶层守卫）"
else
  bad "B25-E3-6 callout 尾随空段接入缺失"
fi
# B25-11 UITest 目录普查（偿还批四 C-4，audit_
# patch_debt §九.4）：catalog 二十八景名集与
# 登记期望恒等（期望出处：plan_selftest_
# coverage 矩阵 §6 + U4a/U2/U3/U5 各批报告
# + 0.9.66 两景定案报告 + EDT-63（fix_native_
# gallery_batch）+ EDT-62（fix_image_card_
# skeleton_flash）+ EDT-65（fix_image_area_
# tap_matrix）+ EDT-66 两景（fix_card_edit_
# chrome_lifecycle，0.9.71 组版改号）+
# fix_avatar_longpress_dead 增 avatar_
# longpress_gate 景 +
# fix_math_render_chain 增 math_render_
# roundtrip 景（EDT-21 呈现面）+
# fix_math_capture_device 增 math_capture_
# probe 景（EDT-21 捕获分判），写于
# fix_cover_bucket 增 cover_bucket_direct
# 景（EDT-68）+
# fix_bg_transition_flash 增 bg_transition_
# flash 景（过渡帧级判读），写于
# feat_seed_placeholder_coverage 增 seed_
# placeholder_roundtrip 景（种子占位文可
# 执行覆盖），写于
# 本断言内、独立于被测代码）；
# 每景 steps 引用的构造器 enum 段内须真构造
# ≥1 步且 ≥1 条断言追加——B25-U4a-1/B68 组只
# 逐名查注册在位，景体空转（steps 返回 [] 或
# 断言被摘空）全绿，本条逐景点名普查；构造器
# enum 定义集与 catalog 引用集双向恒等。
B2511OUT=$(python3 - "$UITEST" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
catseg = text.split("static let catalog", 1)[1] \
    .split("for def in defs", 1)[0]
pairs = {}
for chunk in catseg.split("UITestScenarioDef(")[1:]:
    mn = re.search(r'name: "(\w+)"', chunk)
    ms = re.search(r"steps:\s*(UITestScenario\w+)",
                   chunk)
    if mn and ms:
        pairs[mn.group(1)] = ms.group(1)
want = {
    "title_capsule_reedit",
    "title_capsule_reedit_compact",
    "title_caret_assert", "title_commit_escape",
    "title_center_geometry", "done_capsule_cycle",
    "slash_menu_flow", "block_type_matrix",
    "undo_redo_roundtrip", "image_block_seated_load",
    "gallery_items_follow", "gallery_add_append",
    "drag_pickup_statemachine",
    "home_search_cycle", "home_surface_roundtrip",
    "home_list_actions", "home_row_delete_sync",
    "image_page_open",
    "image_page_open_cards",
    "image_reentry_cache_direct",
    "image_bigset_pin_direct",
    "cover_bucket_direct",
    "image_area_tap_matrix",
    "card_edit_chrome_lifecycle",
    "card_edit_chrome_gallery",
    "avatar_longpress_gate",
    "settings_surface_roundtrip",
    "seed_placeholder_roundtrip",
    "math_render_roundtrip",
    "math_capture_probe",
    "bg_transition_flash",
}
bad = []
if set(pairs) != want:
    bad.append("catalog!=want: "
               + ",".join(sorted(set(pairs) ^ want)))
enums = {}
for m in re.finditer(r"enum (UITestScenario\w+) \{",
                     text):
    enums[m.group(1)] = m.start()
if set(enums) != set(pairs.values()):
    bad.append("enums!=referenced: "
               + ",".join(sorted(
                   set(enums) ^ set(pairs.values()))))
starts = sorted(enums.values())
for name, pos in enums.items():
    ends = [s for s in starts if s > pos]
    seg = text[pos:min(ends) if ends else len(text)]
    n_steps = seg.count("UITestStep(")
    n_assert = seg.count("assertions.append")
    if n_steps < 1 or n_assert < 1:
        bad.append(f"{name}: steps={n_steps} "
                   f"assertions={n_assert}")
print(f"B25-11 catalog census: {len(pairs)} "
      "scenarios checked")
for b in bad:
    print("B25-11 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B2511CODE=$?
echo "$B2511OUT" | sed 's/^/  /'
if [ "$B2511CODE" = 0 ]; then
  ok "B25-11 UITest 目录普查（二十八景名集恒等 + 每景构造器步 ≥1 + 断言追加 ≥1 + enum 定义集 == 引用集）"
else
  bad "B25-11 UITest 目录普查漂移（见上 B25-11 行）"
fi

echo "[26] 标题落点映射（B-4，定案 plan_title_tap_caret.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEW")
# T26-1 字段常驻 representable：TitleTextField
# 定义在位（UIViewRepresentable + Coordinator
# 三委托）；CAP 段 SwiftUI 原生 TextField 零残
# 留（T24-1 同口径，此处盯定义侧）。
if has 'struct TitleTextField: UIViewRepresentable' "$TFIELD" \
   && has 'func makeCoordinator' "$TFIELD" \
   && has 'textFieldDidBeginEditing' "$TFIELD" \
   && has 'textFieldDidEndEditing' "$TFIELD"; then
  ok "T26-1 标题字段 representable + Coordinator 委托在位"
else
  bad "T26-1 representable 结构缺失"
fi
# T26-2 焦点单一真相：状态位在 TitleFieldControl
# （@Published focused）；HDR 段 @FocusState 零
# 残留、titleFocused 只剩只读别名定义一处。
if has 'final class TitleFieldControl' "$TFIELD" \
   && has '@Published var focused' "$TFIELD" \
   && ! echo "$HDR" | grep -q '@FocusState private' \
   && echo "$HDR" | grep -q 'private var titleFocused: Bool {'; then
  ok "T26-2 焦点单一真相在 control（别名只读、@FocusState 退场）"
else
  bad "T26-2 焦点真相分裂或旧状态位残留"
fi
# T26-3 入口签名冻结 + 行序：activateTitleFrom-
# Capsule(atX:) 定义在位；入口内 pendingCaret
# 赋值行必须在 focused=true 行之前（先定格后
# 置焦，方案 P5）。
# 取段沿革：拆分 B13 后入口本体随 Editor-
# HeaderView 迁 MomentEditorView.swift，
# ent 取段改指 $EVIEW（锁内容不变）。
ent=$(awk '/func activateTitleFromCapsule/,/^}/' "$EVIEW")
ppos=$(echo "$ent" | grep -n 'pendingCaret = ' | head -1 | cut -d: -f1)
fpos=$(echo "$ent" | grep -n 'titleControl.focused = true' | head -1 | cut -d: -f1)
if echo "$HDR" | grep -q 'func activateTitleFromCapsule(' \
   && echo "$ent" | grep -q 'atX: CGFloat?' \
   && [ -n "$ppos" ] && [ -n "$fpos" ] && [ "$ppos" -lt "$fpos" ]; then
  ok "T26-3 落点入口签名冻结 + 记号先于置焦的行序"
else
  bad "T26-3 入口签名漂移或行序反转"
fi
# T26-4 纯函数文件纪律：TitleTapCaret 只 import
# Foundation；两函数签名在位；数值断言主文件在
# 位（tree swiftc 独立编译真跑，见 impl 报告）。
if [ "$(grep -c '^import' "$TCARET")" = 1 ] \
   && has 'import Foundation' "$TCARET" \
   && has 'static func caretScalarIndex(' "$TCARET" \
   && has 'static func utf16Offset(' "$TCARET" \
   && [ -f tests/title_tap_caret_main.swift ]; then
  ok "T26-4 落点纯函数 Foundation-only + 断言主文件在位"
else
  bad "T26-4 纯函数纪律破坏"
fi
# T26-5 落定后只施加：Coordinator 施加点在位
# （didBegin 后一拍 + 回读比对 + 不符记 error
# 行）；updateUIView 编辑期禁反写锚（组字/编
# 辑中不回写 field.text 的守卫行）。
if has 'title caret readback ' "$TFIELD" \
   && has 'mismatch want=' "$TFIELD" \
   && has 'title caret -> ' "$TFIELD" \
   && has 'markedTextRange' "$TFIELD"; then
  ok "T26-5 落点施加 + 回读比对 + 组字守卫在位"
else
  bad "T26-5 落点施加链缺失"
fi
# T26-6 量测同源：titlePrefixWidths 在位且段内
# 粗体量测口径多处同源（capsuleWidth 与本量测
# 同为 14 粗体 + kern -0.2，P2 耦合钉子在函
# 数注释）。改判注（feat_font_weight_system_
# two_grade，2026-11-29）：原锁 14 semibold，
# 字重两档改判后标题归粗体、量测与呈现同源
# 关系不变，锁面随改判为 weight: .bold。
if [ "$(echo "$HDR" | grep -c 'weight: .bold')" -ge 2 ] \
   && echo "$HDR" | grep -q 'func titlePrefixWidths'; then
  ok "T26-6 前缀宽量测与呈现属性同源"
else
  bad "T26-6 量测口径漂移"
fi
# T26-7 驱动可调：胶囊注册动作 tap 指向同一入
# 口（atX 透传），S1 经注册表调入口而非另开路
# 径——CAP 段注册块内 activateTitleFromCapsule
# 调用在位（与 T24-2 的手势调用合计 ≥2 处）。
if [ "$(echo "$CAP" | grep -c 'activateTitleFromCapsule(')" -ge 2 ]; then
  ok "T26-7 胶囊入口双消费者（手势 + 驱动注册）在位"
else
  bad "T26-7 驱动未共用胶囊入口"
fi
# T26-8 字段尺寸契约（0.9.56 竖排渲染异常根
# 治，fix_title_vertical_render.md）：represen-
# table 必须自带 sizeThatFits——宽只认提议
# （proposal.width 在位）、高只认字段自身量
# 测（函数段内 proposal.height 零出现 = 纵向
# 提议不采）。缺此契约时字段按缺省口径成为
# 纵向灵活视图：胶囊 VStack 总高 66 内，竖
# 排灵活行吞掉全部余高、meta 行被顶到胶囊
# 底边（横排单行无第二行可挤、故独竖排异
# 常）。旧 [24]/[26] 条目只锁结构在位（字段
# 常驻/覆盖层/落点算式），锁不住「缺失的方
# 法」这一类缺席缺陷，故本条专锁契约本身。
TFIT=$(awk '/func sizeThatFits/{f=1} f{print} f&&/^    }$/{exit}' "$TFIELD")
if [ -n "$TFIT" ] \
   && echo "$TFIT" | grep -q 'proposal.width' \
   && echo "$TFIT" | grep -q 'sizeThatFits(CGSize(' \
   && ! echo "$TFIT" | grep -q 'proposal.height'; then
  ok "T26-8 字段尺寸契约在位（宽随提议、高为字段自身量测）"
else
  bad "T26-8 representable 尺寸契约缺失（纵向灵活回潮）"
fi
# T26-9 呈现对账锚（占位色）：旧 SwiftUI 字段
# 占位走系统占位色；representable 的 attrib-
# utedPlaceholder 须同色（UIColor.placeholder-
# Text 在位）——初版误填正文主色，空标题时
# 「无标题」呈正文强度（呈现参数漏复刻）。
if has 'UIColor.placeholderText' "$TFIELD" \
   && has 'attributedPlaceholder' "$TFIELD"; then
  ok "T26-9 占位色与旧字段同源（系统占位色）"
else
  bad "T26-9 占位色漏复刻（主色冒充占位色）"
fi

echo "[27] 桥场景库 M3a（方案 plan_bridge_m3.md，定案 impl_bridge_m3a.md）"
# B27-1 文件与构建：场景文件在位且进 build 三
# 名单（每遍名单 + 专属 .o + 链接行）；push_
# small 名单在本机仓外、存在时同查（同 B25-1
# 口径）。
scenpush=1
if [ -f "$PUSHSM" ]; then
  grep -q "MomentBridgeScenarios.swift" "$PUSHSM" || scenpush=0
fi
if [ -f "$BSCEN" ] \
   && [ "$(grep -c 'MomentBridgeScenarios.swift' "$SH")" -ge 19 ] \
   && has 'bridge_scenarios.o' "$SH" \
   && [ "$scenpush" = 1 ]; then
  ok "B27-1 场景文件在位、构建名单/primary 遍/链接行 + 传输名单齐全"
else
  bad "B27-1 场景文件缺失或构建/传输名单不全"
fi
# B27-2 注册表与清单：十八景 id 在注册表逐个
# 在位（M3a 四 + M3b 四 + 快照线回归景二 +
# M3c 运维三 + 连删压测景一 + 附件回收景一 +
# 回收页全环景一，计数与注册表条目数一致口
# 径，方案 §7；基数改判沿革：回归景 snapshot_pending_
# window_restore 随 fix_snapshot_restore_
# domains 入册 8→9；snapshot_deleted_rows_
# restore 随 fix_snapshot_zip_domain 入册
# 9→10；M3c 三景随 feat_bridge_m3c 入册
# 10→13；连删压测景 delete_burst_roundtrip
# 随 fix_consecutive_delete_crash 入册
# 13→14；附件回收景 attachment_gc_
# roundtrip 随 fix_orphan_attachment_gc
# 入册 14→15；回收页全环景 recycle_bin_
# roundtrip 随 feat_recycle_bin 入册
# 15→16（0.9.81 合流并集）；bg_apply_
# instant 随 fix_bg_apply_instant 入册
# 16→17（0.9.88）；home_scroll_perf 随
# fix_home_scroll_perf 入册 17→18
# （0.9.89 合流并集）；
# 场景三件 + 量测件在 BPROTO 清单（逐名由
# B16-3 守，本条查注册表侧）。
regok=1
for s in drag_trace_review weather_settings_flow \
         ops_convergence language_roundtrip \
         delete_restore_roundtrip \
         delete_burst_roundtrip \
         attachment_gc_roundtrip \
         recycle_bin_roundtrip \
         drag_semantic_reorder create_transition \
         bg_apply_instant \
         snapshot_restore_drill \
         snapshot_pending_window_restore \
         snapshot_deleted_rows_restore \
         safe_mode_drill ops_command_drill \
         cache_clear_drill home_scroll_perf; do
  grep -q "\"$s\"" "$BSCEN" || regok=0
done
if [ "$regok" = 1 ] \
   && [ "$(grep -c 'BridgeScenarioDescriptor(' "$BSCEN")" = 18 ]; then
  ok "B27-2 场景注册表十八景齐全（M3a 四 + M3b 四 + 回归景二 + M3c 三 + 连删压测一 + 附件回收一 + 回收全环一 + 背景即时一 + 性能量测一；0.9.89 合流并集改判 17→18）"
else
  bad "B27-2 场景注册表缺景或条目数漂移"
fi
# B27-3 场景门：分发器声明制验足（注册表解析 +
# 参数面校验 + scope_denied 点名缺层）与场级两
# 段条件（containsHighRisk 才入两段）在位；引
# 擎互斥回 run_conflict。
if has 'BridgeScenarioRegistry' "$BTOOLS" \
   && has 'validateParams' "$BTOOLS" \
   && has 'if let layer = missing.first' "$BTOOLS" \
   && has 'scenarioDesc?.containsHighRisk' "$BTOOLS" \
   && has 'code: "run_conflict"' "$BSCEN"; then
  ok "B27-3 场景声明制门（验足点名 + 参数面 + 场级两段条件 + run_conflict）"
else
  bad "B27-3 场景门机制缺失"
fi
# B27-4 正文红线（本组核心，方案 §5.3）：正文
# 级四件名在 BSCEN 与 BPROTO 的代码行零出现
# （注释提及不算，同 B16-3 口径——评审落地前
# 此断言不得删改，改判须连同桥方案 §12.1 结
# 论一并修订并在落码报告注明）；场景参数声明
# 零 text/blocks/runs 键；证据组装零 notesGet
# 正文回读符号。
scencode=$(grep -v '^[[:space:]]*//' "$BSCEN" "$BPROTO")
redok=1
for t in notes_create editor_insert_block \
         editor_update_block editor_set_block_type; do
  echo "$scencode" | grep -q "\"$t\"" && redok=0
done
if [ "$redok" = 1 ] \
   && ! grep -qE 'key: "(text|blocks|runs)"' "$BSCEN" \
   && ! grep -q 'notesGet' "$BSCEN"; then
  ok "B27-4 正文红线（四件零注册/零引用 + 参数表零正文键 + 证据零正文回读）"
else
  bad "B27-4 正文红线被破（四件混入/参数表含正文键/证据回读正文）"
fi
# B27-5 journal 与卫生：journal 落点/状态枚举
# （含 awaiting_manual_reopen）/7 天过期/单会
# 话景 libraryHash 对账与 hygiene_failed 降格
# 在位。
if has 'bridge-scenarios' "$BSCEN" \
   && has 'runs.json' "$BSCEN" \
   && has 'awaiting_manual_reopen' "$BSCEN" \
   && has '86_400_000' "$BSCEN" \
   && has 'code = "hygiene_failed"' "$BSCEN" \
   && has 'libraryHash()' "$BSCEN"; then
  ok "B27-5 journal 落盘/保留/过期 + 卫生对账降格在位"
else
  bad "B27-5 journal/卫生机制缺失"
fi
# B27-6 快照纪律：场景写步经 BridgeWriteSupport
# 快照入口；BSCEN 内 exportZip( 零出现（同
# B16-12 口径，不污染备份新鲜度）。
if has 'BridgeWriteSupport.shared' "$BSCEN" \
   && has 'ensureSnapshot' "$BSCEN" \
   && ! grep -q 'exportZip(' "$BSCEN"; then
  ok "B27-6 场景快照纪律（写前快照入口 + 零 exportZip）"
else
  bad "B27-6 快照纪律缺失或混入 exportZip"
fi
# B27-7 受限集排除：safeLimitedTools 与场景三
# 名 + 量测名交集为空（安全模式下场景面全拒，
# 方案 §5.4）。
SL27=$(sed -n '/static let safeLimitedTools/,/\]/p' "$BTOOLS")
if ! echo "$SL27" | grep -qE 'scenarios_|metrics_create_settle'; then
  ok "B27-7 安全模式受限集不收场景/量测四件"
else
  bad "B27-7 场景/量测工具混入受限集"
fi
# B27-8 续跑双钩子与打点：启动扫描（协调器
# start 尾 resumePendingRuns via=boot）+ 模式
# 翻转通知（try_normal 内 noteModeFlippedTo
# Normal）在位；SCENARIO 打点模板齐备；共用互
# 斥单锁在驱动核（tryClaimExternalRun）。
if has 'resumePendingRuns(' "$BRIDGE" \
   && has 'via: "boot")' "$BRIDGE" \
   && has 'noteModeFlippedToNormal' "$BOPS" \
   && has 'tryClaimExternalRun' "$UITEST" \
   && has 'SCENARIO run begin' "$BSCEN" \
   && has 'SCENARIO step' "$BSCEN" \
   && has 'SCENARIO suspend' "$BSCEN" \
   && has 'SCENARIO resume' "$BSCEN" \
   && has 'SCENARIO hygiene' "$BSCEN" \
   && has 'SCENARIO run end' "$BSCEN"; then
  ok "B27-8 续跑双钩子（boot/modeflip）+ SCENARIO 打点 + 共用互斥单锁"
else
  bad "B27-8 续跑钩子/打点/互斥缺失"
fi
# B27-9 描述符完整性：每条目含 requiredScopes
# 与 grades 声明（结构扫描：条目构造点逐个含
# 两字段名——注册表 4 条目 + 结构定义/字典面/
# 可用性计算合计 ≥7 处 requiredScopes、grades
# ≥6 处）。
if [ "$(grep -c 'requiredScopes' "$BSCEN")" -ge 7 ] \
   && [ "$(grep -c 'grades' "$BSCEN")" -ge 6 ]; then
  ok "B27-9 描述符完整性（requiredScopes/grades 逐条目声明）"
else
  bad "B27-9 描述符字段声明不全"
fi
# B27-10 注册↔分发恒等（偿还批四 C-4，audit_
# patch_debt §九.4）：注册表描述符 id 集与步表
# 分发（mainSteps）case 集双向恒等——描述符有
# 而分发无的景会以空步表「跑通」（mainSteps 对
# 未知 id 返回 []），B27-2 的逐名在位 + 条目计
# 数对此全绿，本条补派生恒等；跨重启景（phases
# = crossRestart）的 resumeSteps case 集须恰与
# 描述符 phases 声明集恒等（多/漏一条皆红）。
B2710OUT=$(python3 - "$BSCEN" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
allseg = text.split(
    "static let all: [BridgeScenarioDescriptor] = [",
    1)[1].split("static func descriptor", 1)[0]
desc = {}
for chunk in allseg.split(
        "BridgeScenarioDescriptor(")[1:]:
    mid = re.search(r'id: "(\w+)"', chunk)
    mph = re.search(r'phases: "(\w+)"', chunk)
    if mid:
        desc[mid.group(1)] = mph.group(1) if mph else ""
mainseg = text.split("static func mainSteps", 1)[1] \
    .split("static func resumeSteps", 1)[0]
main_cases = set(re.findall(r'case "(\w+)":', mainseg))
resumeseg = text.split("static func resumeSteps", 1)[1]
resume_cases = set(re.findall(
    r'case "(\w+)":',
    resumeseg.split("\n    }", 1)[0]))
want_resume = {k for k, v in desc.items()
               if v == "crossRestart"}
bad = []
if set(desc) != main_cases:
    bad.append("desc!=main: "
               + ",".join(sorted(
                   set(desc) ^ main_cases)))
if resume_cases != want_resume:
    bad.append("resume!=crossRestart: "
               + ",".join(sorted(
                   resume_cases ^ want_resume)))
print(f"B27-10 registry census: {len(desc)} desc / "
      f"{len(main_cases)} main / "
      f"{len(resume_cases)} resume")
for b in bad:
    print("B27-10 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B2710CODE=$?
echo "$B2710OUT" | sed 's/^/  /'
if [ "$B2710CODE" = 0 ]; then
  ok "B27-10 场景注册↔分发恒等（描述符集 == mainSteps 集 + resume 集 == crossRestart 声明集）"
else
  bad "B27-10 场景注册/分发漂移（见上 B27-10 行）"
fi
# B27-11 景体非空转普查（C-4 同批）：每个步表
# 构造器（被 main/resume 分发引用的 *Steps 函
# 数）段内须真构造 ≥1 步且 ≥1 条断言——景名登
# 记在册但步体空转/断言被摘空，B27-2/B67-1 的
# 在位口径全绿，本条逐景点名普查；构造器定义
# 集与分发引用集双向恒等（定义了没人分发、或
# 分发了无定义皆红）。
B2711OUT=$(python3 - "$BSCEN" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
defined = {}
for m in re.finditer(
        r"(?:private )?static func\s+(\w+Steps)\(\)",
        text):
    defined[m.group(1)] = m.start()
sw = text.split("static func mainSteps", 1)[1] \
    .split("private static func dragTraceReviewSteps",
           1)[0]
referenced = set(re.findall(r"return (\w+Steps)\(\)",
                            sw))
bad = []
if set(defined) != referenced:
    bad.append("defined!=referenced: "
               + ",".join(sorted(
                   set(defined) ^ referenced)))
starts = sorted(defined.values())
for name, pos in defined.items():
    ends = [s for s in starts if s > pos]
    banner = text.find("\n// ──", pos)
    if banner > 0:
        ends.append(banner)
    seg = text[pos:min(ends) if ends else len(text)]
    n_steps = seg.count("BridgeScenarioStep(")
    n_assert = seg.count("UITestAssertion(")
    if n_steps < 1 or n_assert < 1:
        bad.append(f"{name}: steps={n_steps} "
                   f"assertions={n_assert}")
print(f"B27-11 builder census: {len(defined)} "
      "builders checked")
for b in bad:
    print("B27-11 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
B2711CODE=$?
echo "$B2711OUT" | sed 's/^/  /'
if [ "$B2711CODE" = 0 ]; then
  ok "B27-11 景体非空转普查（十构造器逐个步 ≥1 + 断言 ≥1 + 定义集 == 分发引用集）"
else
  bad "B27-11 景体空转或构造器漂移（见上 B27-11 行）"
fi

echo "[28] 标题横排点按卡死根治（坞态会话锁存 + 翻转面包屑，定案 fix_title_compact_freeze.md）"
HDR=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEW")
CAP=$(awk '/^private func titleCapsule/,/^private var capsuleWidth/' "$EVIEW")
# CW/DOCKDEF 取段沿革：拆分 B13 后 capsule-
# Width 与 dockCompact 随 EditorHeaderView
# 迁 MomentEditorView.swift，两取段改指
# $EVIEW（段内容不变）。
CW=$(awk '/^private var capsuleWidth/,/^\/\/\/ meta/' "$EVIEW")
DOCKDEF=$(awk '/private var dockCompact: Bool \{/{f=1} f{print} f&&/^    \}$/{exit}' "$EVIEW")
# F28-1 锁存单一来源：坞分支 = 会话中读锁存、非
# 会话读实时；分支定义本身不直读 scrollY（实时
# 读数只在 liveDockCompact 一处）；旧活公式（阈
# 值与焦点同行）零残留；锁存载体（Observable-
# Object + @StateObject，本工具链无 @State）位。
if echo "$DOCKDEF" | grep -qF 'titleFocused ? dockSession.latchedCompact : liveDockCompact' \
   && ! echo "$DOCKDEF" | grep -q 'scrollY' \
   && [ "$(echo "$HDR" | grep -cF 'scroll.scrollY > 30 &&')" = 0 ] \
   && echo "$HDR" | grep -qF 'final class DockSession: ObservableObject' \
   && echo "$HDR" | grep -qF '@StateObject private var dockSession'; then
  ok "F28-1 坞分支会话锁存单点派生（旧活公式零残留）"
else
  bad "F28-1 坞分支仍为活公式或锁存缺失"
fi
# F28-2 同步三点在位：onAppear 初值、滚动变化
# （非会话守卫下）、失焦归位——锁存的实时赋值
# 恰三处，会话开始那一刻锁存必等于当刻实时值。
if echo "$HDR" | grep -qF '.onAppear { dockSession.latchedCompact = liveDockCompact }' \
   && echo "$HDR" | grep -qF 'if !titleFocused' \
   && [ "$(echo "$HDR" | grep -cF 'dockSession.latchedCompact = liveDockCompact')" = 3 ]; then
  ok "F28-2 锁存同步三点在位（出现/滚动/失焦）"
else
  bad "F28-2 锁存同步点缺失或多出"
fi
# F28-3 写者封闭：锁存的全部写点恰为同步三处
# （经 dockSession.latchedCompact 之名赋值计
# 数 = 3；类内初值不经此名）；会话期内无其他
# 写者（翻转只许发生在非会话期由此封闭保证）。
if [ "$(echo "$HDR" | grep -cF 'dockSession.latchedCompact =')" = 3 ]; then
  ok "F28-3 锁存写者封闭（同步三点，无会话期写者）"
else
  bad "F28-3 锁存出现未登记写者"
fi
# F28-4 面包屑在位：坞翻转逐次记行（带计数与
# 来源、计数自增恰一处）、标题会话结束记行——
# 下次同类问题仅凭 diag_tail 即可分辨翻转风暴
# 与单点冻住。
if echo "$HDR" | grep -qF 'EDIT dockflip compact=' \
   && [ "$(echo "$HDR" | grep -cF 'dockSession.flipCount += 1')" = 1 ] \
   && echo "$CAP" | grep -qF 'EDIT title session end'; then
  ok "F28-4 坞翻转/会话面包屑在位（计数 + 来源）"
else
  bad "F28-4 面包屑缺失"
fi
# F28-5 竖排路径与宽度口径零改动锚：两分支仍
# 各以 compact true/false 调同一 titleCapsule、
# meta 行仍按 compact 显隐；capsuleWidth 只消费
# 坞分支派生、不直读锁存/实时（宽与形同源）。
if echo "$HDR" | grep -qF 'titleCapsule(compact: true)' \
   && echo "$HDR" | grep -qF 'titleCapsule(compact: false)' \
   && echo "$CAP" | grep -qF 'if !compact {' \
   && ! echo "$CW" | grep -qE 'liveDockCompact|latchedCompact|dockSession'; then
  ok "F28-5 两分支/ meta 显隐/宽度同源零改动"
else
  bad "F28-5 竖排路径或宽度口径被波及"
fi

echo "[29] 编辑页完成胶囊（••• 圆钮键盘态向下延展成竖向胶囊，用户 2026-11-27 规格，定案 impl_editor_done_capsule.md）"
HDR29=$(awk '/^struct EditorHeaderView/,/^    \/\/\/ 背景色底表/' "$EVIEW")
# EXP29/FIN29 取段沿革：拆分 B13 后 done-
# Expanded 与 finishEditing 随 EditorHeader-
# View 迁 MomentEditorView.swift，两取段改
# 指 $EVIEW（段内容不变）。
EXP29=$(awk '/private var doneExpanded/{f=1} f{print} f&&/^}$/{exit}' "$EVIEW")
FIN29=$(awk '/private func finishEditing/{f=1} f{print} f&&/^}$/{exit}' "$EVIEW")
# GLY29 取段沿革：拆分 B7 后 CheckmarkGlyph
# 随令牌与玻璃族迁 MomentTokens.swift，改指
# $TOKENS（段内容不变）。
GLY29=$(awk '/struct CheckmarkGlyph/{f=1} f{print} f&&/^}$/{exit}' "$TOKENS")
# F29-1 单容器结构：尾随位只挂 moreCapsule 一处
# （HDR 内出现 2 次 = 调用点 + 定义）、帧宽 46 /
# 高 46↔92 / 顶锚、玻璃半径 pill 在 HDR 内恰 2
# 处（返回钮 + 胶囊容器）——旧 ••• 钮自带玻璃
# 已随容器化删除，第三处即回潮。
if echo "$HDR29" | grep -qF 'private var moreCapsule' \
   && [ "$(echo "$HDR29" | grep -cF 'moreCapsule')" = 2 ] \
   && echo "$HDR29" | grep -qF 'height: expanded ? 92 : 46' \
   && echo "$HDR29" | grep -qF 'alignment: .top' \
   && [ "$(echo "$HDR29" | grep -cF 'glassControl(radius: Radius.pill)')" = 2 ]; then
  ok "F29-1 完成胶囊单容器（宽 46/高 46↔92/顶锚/玻璃单面）"
else
  bad "F29-1 完成胶囊容器结构不符"
fi
# F29-2 触发源 = 键盘通知事实源（0.9.56 真机回
# 归根治，定案 fix_donecapsule_retract.md）：声
# 明恰一处、写点收敛 setKbVisible 一处、通知两
# 名各一处、旧 safeBottom 边沿喂入零残留、展开
# 派生仍以 ui.kbVisible 为首项。旧断言为何没拦
# 住：它只锁接线拓扑（一声明一写一派生），从不
# 问被测量的值语义——旧源 safeAreaInsets.bottom
# 是含设备安全区的量，静息 = 指示条 34 ≠ 0，
# sb > 0 在落下边沿永不回假，拓扑再单源也闩锁。
# 本条改锁「源的种类」：键盘可见性只许平台通知
# 喂入，任何几何量派生回潮即红。
# 沿革：拆分 B13 后 EditorUI 键盘设施随编
# 辑器视图族迁 MomentEditorView.swift，四
# 计数腿改指 $EVIEW、旧喂入零残留腿改判两
# 文件合计恒 0（同行算术和式、锁内容不变）。
if [ "$(grep -cF '@Published var kbVisible' "$EVIEW")" = 1 ] \
   && [ "$(grep -cF 'keyboardWillShowNotification' "$EVIEW")" = 1 ] \
   && [ "$(grep -cF 'keyboardWillHideNotification' "$EVIEW")" = 1 ] \
   && [ "$(grep -cF 'kbVisible = visible' "$EVIEW")" = 1 ] \
   && [ "$(( $(grep -cF 'ui.kbVisible = kbVis' "$SRC") + $(grep -cF 'ui.kbVisible = kbVis' "$EVIEW") ))" = 0 ] \
   && echo "$EXP29" | grep -qF 'ui.kbVisible'; then
  ok "F29-2 键盘触发事实源（通知单点喂入、旧几何派生零残留）"
else
  bad "F29-2 键盘触发源不符（须通知单点、禁几何派生）"
fi
# F29-3 旧钮零残留：键盘上方工具栏钮与块文本
# 视图键盘附件栏两处旧「完成」连同其构造码全
# 删——四个特征字面在源码内零出现。
if [ "$(grep -cF 'inputAccessoryView' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'ToolbarItemGroup' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'Button("完成")' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'title: "完成"' "$SRC")" = 0 ]; then
  ok "F29-3 旧完成钮零残留（工具栏 + 附件栏）"
else
  bad "F29-3 旧完成钮有残留"
fi
# F29-4 勾形在位：CheckmarkGlyph 为纯 Path 折
# 线（三点 = move + 两段 addLine）、描边圆头在
# 使用点（线宽 2.8），且无 Text 形态的完成字样
# 被渲染（accessibilityLabel 不在此列）。
if echo "$GLY29" | grep -qF 'struct CheckmarkGlyph: Shape' \
   && echo "$GLY29" | grep -qF 'var p = Path()' \
   && [ "$(echo "$GLY29" | grep -cF 'addLine')" = 2 ] \
   && echo "$HDR29" | grep -qF 'lineWidth: 2.8, lineCap: .round' \
   && [ "$(grep -cF 'Text("完成")' "$SRC")" = 0 ]; then
  ok "F29-4 打勾矢量形在位（纯 Path、无文字形）"
else
  bad "F29-4 勾形缺失或混入文字"
fi
# F29-5 抑制矩阵：展开派生六格齐全（菜单/导出/
# 底表/拖拽/卡片菜单/块菜单任一在位即抑制）。
if echo "$EXP29" | grep -qF '!ui.showMenu' \
   && echo "$EXP29" | grep -qF '!ui.showExport' \
   && echo "$EXP29" | grep -qF '!ui.showBgSheet' \
   && echo "$EXP29" | grep -qF 'editor.draggingId == nil' \
   && echo "$EXP29" | grep -qF 'editor.cardMenuBlockId == nil' \
   && echo "$EXP29" | grep -qF 'editor.blockMenuBlockId == nil'; then
  ok "F29-5 展开抑制矩阵六格齐全"
else
  bad "F29-5 抑制格缺失"
fi
# F29-6 动效与行为等价锚：高度动画 0.25 与坞同
# 族、勾淡入延迟 0.1 反序锚在位；Diag 三行中
# done 与 expand/collapse 两行（字面计数 2）；
# 完成动作 = 全文件唯一的 sendAction 辞焦（与
# 旧工具栏钮同路），finishEditing 内不另做提交。
# 沿革：拆分 B13 后两计数腿随 EditorHeader-
# View 迁 MomentEditorView.swift 改指
# $EVIEW（计数口径不变）。
if echo "$HDR29" | grep -qF '.easeInOut(duration: 0.25)' \
   && echo "$HDR29" | grep -qF '.delay(expanded ? 0.1 : 0)' \
   && [ "$(grep -cF 'EDIT donecapsule' "$EVIEW")" = 2 ] \
   && echo "$FIN29" | grep -qF 'sendAction(' \
   && [ "$(grep -cF '#selector(UIResponder.resignFirstResponder)' "$EVIEW")" = 1 ] \
   && ! echo "$FIN29" | grep -qF 'commitTitle'; then
  ok "F29-6 动效参数/Diag/辞焦单路在位"
else
  bad "F29-6 动效或完成动作链不符"
fi
# F29-7 事实链可判读 + 喂入生命周期 + 派生全输
# 入基数：kbVisible 翻转 Diag 行恰一处（src=
# notify 带键盘高，桥侧可逐段判读）；通知观察
# token 四点（声明/两注册/ deinit 遍历注销）在
# 位、removeObserver 全文件恰一处（EditorUI
# deinit，防观察泄漏与第二注销点）；doneExpan
# ded 输入基数 = 首项 kbVisible + 六抑制格
# （合取行 5 行：首行并两格；六格字面由 F29-5
# 逐个锁，本条锁基数——增删任一输入即红）。
# 沿革：拆分 B13 后三计数腿随 EditorUI 迁
# MomentEditorView.swift 改指 $EVIEW。
if [ "$(grep -cF 'EDIT kb visible=' "$EVIEW")" = 1 ] \
   && [ "$(grep -cF 'kbTokens' "$EVIEW")" = 4 ] \
   && [ "$(grep -cF 'removeObserver' "$EVIEW")" = 1 ] \
   && [ "$(echo "$EXP29" | grep -cF '&&')" = 5 ]; then
  ok "F29-7 kb 翻转行/观察注销/派生基数在位"
else
  bad "F29-7 事实链判读面或派生基数不符"
fi

echo "[30] 首页搜索胶囊同源派生 + 内容布局对齐（定案 fix_home_search_layout.md）"
# 段尾锚沿革：拆分 B11 后 CompactTitle 随设
# 置族迁出，ListView 段尾锚改 @main（段内
# 容不变；EMP30/PFSEG_HOME/F30-25 同改）。
LV=$(awk '/^struct ListView: View \{/,0' "$HOMEF")
# CAP30 改指（fix_home_scroll_perf）：搜索
# 胶囊随页眉抽 HomeFloatingHeader 迁
# $HHDR（订阅粒度根治），段改读新文件至
# 文件尾（胶囊为其末位成员）；锁值/判据
# 不变，字面随 FocusState.Binding 拼写改
# 判者见 F30-10/11/12 各注。
CAP30=$(awk '/private var searchCapsule/,0' "$HHDR")
GH30=$(awk '/private func groupHeader/{f=1} f{print} f&&/^    \}$/{exit}' "$HOMEF")
# GRIDH30 提取终点改锚（fix_home_grid_land-
# scape）：组头已移出 LazyVGrid、gridCellColumns
# 在首页网格退役，原终点锚失效；改以组内首个
# gridSublist 调用为界（组头块恒在其前）。
GRIDH30=$(awk '/Text\(group\.title\)/,/gridSublist\(group: group, kind: "img"/' "$HOMEF")
AV30=$(awk '/^struct AvatarView/,/^extension Notification/' "$HOMEF")
CT30=$(awk '/^struct CompactTitle/,/^struct ChromeView/' "$SETVIEWS")
# F30-1 搜索胶囊单一真相 + 字段常驻：展开态由
# @FocusState 派生、旧 searchOpen 标志的代码残
# 留（声明/读写）零——注释中的历史记述不计；
# 字段恒在层级：分支条件不得是焦点本身（同事
# 务置焦 + 条件插入字段，焦点请求因目标缺席被
# 吞、FocusState 回滚、点按净效果为零——
# 0.9.56 真机实报，fix_search_tap_dead 改写本
# 条：原锁的「分支条件即焦点」正是病灶）。锁：
# CAP30 内焦点分支字面零出现、TextField 恰一处。
if echo "$LV" | grep -qF '@FocusState private var searchFocused: Bool' \
   && ! echo "$CAP30" | grep -qF 'if searchFocused {' \
   && [ "$(echo "$CAP30" | grep -cF 'TextField(')" = 1 ] \
   && [ "$(grep -cE 'var searchOpen|nav\.searchOpen' "$SRC")" = 0 ]; then
  ok "F30-1 胶囊焦点单源派生 + 字段常驻（旧标志零残留）"
else
  bad "F30-1 胶囊开合结构漂移（独立标志/焦点分支/字段非常驻）"
fi
# F30-2 辞焦收敛路径齐全：字段焦点绑定 + 回车
# onSubmit 辞焦（src=submit）+ 清除钮辞焦
# （src=clear）+ 离开首页收敛点 resignSearch
# 无参调用全集（点名集版，补丁债偿还批三改
# 判，audit_patch_debt C-8）：旧式以 LV 段内
# 无参调用计数锁基数（沿革 4→8→13→11，每次
# 机制收口后改判）——「路径齐全」是集合命题
# 被表达成计数命题。改点名集普查：全文件
# resignSearch() 按段归名（离开首页收敛 4
# = 新建漏斗/打开漏斗/页眉头像/页眉紧凑标
# 题；动作辞焦 4 = 左滑 delete/pin + 网格菜
# 单 pin/delete；注册面同体 3 = tapAvatar +
# makeRowEntry pin/delete），与登记集恒等
# 且总数守恒——段内缺一、段外添一皆红（负
# 对照见 repay_patch_debt_3.md）。在席边界
# seat 带参调用由 F30-16 单独锁、不入本集。
# 改判（fix_home_scroll_perf）：页眉两点
# 随页眉抽子视图迁 $HHDR、辞焦经注入闭包
# onResignSearch 到达（调用字面改判），
# 接线点（ListView body 的闭包实参）新增
# 入册为第 12 点「header resign wiring」；
# 普查扩读两文件、点名集恒等口径不变。
F30CENSUS=$(python3 - "$HOMEF" "$HHDR" <<'PYEOF'
import sys
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
def is_code(i):
    return not lines[i].strip().startswith("//")
def find(pat, start=0):
    for i in range(start, len(lines)):
        if pat in lines[i]:
            return i
    return -1
def next_code(i):
    j = i + 1
    while j < len(lines) and (not lines[j].strip() or not is_code(j)):
        j += 1
    return lines[j] if j < len(lines) else ""
calls = [i for i, l in enumerate(lines)
         if "resignSearch()" in l and is_code(i)]
found = {}
def seg_calls(a, b):
    return [i for i in calls if a <= i < b]
def key_by_next(i, mapping):
    nxt = next_code(i)
    for pat, key in mapping:
        if pat in nxt:
            return key
    return None
a, b = find("struct ListView: View {"), find("private func resignSearch")
for i in seg_calls(a, b):
    above = "\n".join(lines[max(a, i - 6):i])
    if "onResignSearch: { resignSearch() }" in lines[i]:
        found["header resign wiring"] = i
    elif '"tapAvatar": { _ in' in above:
        found["home.view tapAvatar"] = i
    else:
        found[f"UNNAMED@{i + 1}"] = i
a, b = find("private func createAndOpen()"), find("private func openMemo")
for i in seg_calls(a, b):
    found["createAndOpen"] = i
a = find("private func openMemo")
b = find("private func ", a + 1)
for i in seg_calls(a, b):
    found["openMemo"] = i
# 页眉两点改读 $HHDR（fix_home_scroll_
# perf 页眉抽子视图）：辞焦经注入闭包
# onResignSearch 到达，调用字面随之改判；
# 本体仍为 ListView.resignSearch（接线点
# 在上文 body 段以 header resign wiring
# 入册），点名集恒等口径不变。
hlines = open(sys.argv[2], encoding="utf-8").read().splitlines()
hcalls = [i for i, l in enumerate(hlines)
          if "onResignSearch()" in l
          and not l.strip().startswith("//")]
for i in hcalls:
    fwd = "\n".join(hlines[i:i + 6])
    if "AvatarView(size: 72)" in fwd:
        found["header avatar"] = i
    elif "CompactTitle(text:" in fwd:
        found["header compactTitle"] = i
    else:
        found[f"UNNAMED@H{i + 1}"] = i
a = find("private func makeRowEntry")
b = find("private func ", a + 1)
for i in seg_calls(a, b):
    above = "\n".join(lines[max(a, i - 6):i])
    if '"pin": { _ in' in above:
        found["makeRowEntry pin"] = i
    elif '"delete": { _ in' in above:
        found["makeRowEntry delete"] = i
    else:
        found[f"UNNAMED@{i + 1}"] = i
a, b = find("private func squareCard"), find("private func squareTextCard")
for i in seg_calls(a, b):
    k = key_by_next(i, [("library.togglePin(memo)", "squareCard pin"),
                        ("library.softRemove(memo)", "squareCard delete")])
    found[k or f"UNNAMED@{i + 1}"] = i
a, b = find("private func memoRow"), find("private func titleRow")
for i in seg_calls(a, b):
    k = key_by_next(i, [("library.softRemove(memo)", "memoRow delete"),
                        ("library.togglePin(memo)", "memoRow pin")])
    found[k or f"UNNAMED@{i + 1}"] = i
REGISTERED = {
    "home.view tapAvatar", "createAndOpen", "openMemo",
    "header avatar", "header compactTitle",
    "header resign wiring",
    "makeRowEntry pin", "makeRowEntry delete",
    "squareCard pin", "squareCard delete",
    "memoRow delete", "memoRow pin",
}
got = set(found)
if got != REGISTERED or len(calls) + len(hcalls) \
        != len(REGISTERED):
    print(f"F30-2 census: calls={len(calls)} "
          f"hcalls={len(hcalls)} "
          f"segmented={len(found)} "
          f"missing={sorted(REGISTERED - got)} "
          f"extra={sorted(got - REGISTERED)}")
    sys.exit(1)
sys.exit(0)
PYEOF
)
F30CODE=$?
[ -n "$F30CENSUS" ] && echo "$F30CENSUS" | sed 's/^/  /'
if echo "$CAP30" | grep -qF '.focused(searchFocused)' \
   && echo "$CAP30" | grep -qF 'searchCloseSrc = "submit"' \
   && echo "$CAP30" | grep -qF 'searchCloseSrc = "clear"' \
   && [ "$F30CODE" = 0 ]; then
  ok "F30-2 回车/清除/辞焦路径点名集齐全（12 点恒等）"
else
  bad "F30-2 辞焦路径缺失"
fi
# F30-3 键盘同源：窄屏 List 与宽屏 ScrollView
# 均交互式滚动收键盘（辞焦即胶囊回缩）；状态
# 迁移 Diag 两行在位（展开一行、回缩带 src）。
if [ "$(echo "$LV" | grep -cF '.scrollDismissesKeyboard(.interactively)')" = 2 ] \
   && echo "$LV" | grep -qF 'APP search capsule open' \
   && echo "$LV" | grep -qF 'APP search capsule close src='; then
  ok "F30-3 滚动收键盘双形态在位 + 迁移打点齐全"
else
  bad "F30-3 滚动收起或打点缺失"
fi
# F30-4 首卡顶距占位账：窄屏占位 132 + 行
# inset 3 = 首卡顶 135 = 头像底 79 + Web 间
# 距 56；网格占位 135（无行 inset、同账）；
# 页眉框 82 不动。
if echo "$LV" | grep -qF '.frame(height: 132)' \
   && echo "$LV" | grep -qF '.frame(height: 135)' \
   && grep -qF '.frame(height: 82)' "$HHDR"; then
  ok "F30-4 首卡顶距占位账（132/135、页眉 82；页眉框改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-4 顶占位值漂移"
fi
# F30-5 分组头合成距：bottom 3（与首卡 top 3
# 合成 Web 文字下 6）+ tracking 0.3 + upper-
# case；top 自 AUD-A-08 改判形参化（旧字面
# top: 25 锁作废、沿革 fix_home_header_gap_
# adaptive）：top 恒经 HomeHeaderMath.first-
# GroupTopInset 按紧邻行 bottom 反推（卡邻
# 居态算得 25、原 28/6 账不变），量测面见
# [57] HG57-2（锁量测值不锁本字面）。
if echo "$GH30" | grep -qF 'top: topInset, leading: 20' \
   && echo "$GH30" | grep -qF 'bottom: 3, trailing: 16' \
   && echo "$GH30" | grep -qF '.tracking(0.3)' \
   && echo "$GH30" | grep -qF '.textCase(.uppercase)' \
   && ! echo "$GH30" | grep -qF 'top: 25'; then
  ok "F30-5 分组头合成距（top 动态形参 + bottom 3）+ 字距/大写在位"
else
  bad "F30-5 分组头度量漂移"
fi
# F30-6 网格组头：glass-label 色 + 左距 2 +
# 负底距 −6（与网格 gap 14 合成距首卡 8）。
if echo "$GRIDH30" | grep -qF 'T.glassLabel' \
   && echo "$GRIDH30" | grep -qF '.padding(.leading, 2)' \
   && echo "$GRIDH30" | grep -qF '.padding(.bottom, -6)'; then
  ok "F30-6 网格组头色/左距/负底距在位"
else
  bad "F30-6 网格组头度量漂移"
fi
# F30-7 空状态度量双形态同值：纵距 56、说明
# lineSpacing 7 + maxWidth 280、动作钮横 22
# ——窄屏 emptyRow 与网格 gridEmpty 各一份
# （LV 段内计数各 2，任一形态回退即红）。
if [ "$(echo "$LV" | grep -cF '.padding(.vertical, 56)')" = 2 ] \
   && [ "$(echo "$LV" | grep -cF '.lineSpacing(7)')" = 2 ] \
   && [ "$(echo "$LV" | grep -cF 'maxWidth: 280')" = 2 ] \
   && [ "$(echo "$LV" | grep -cF '.padding(.horizontal, 22)')" = 2 ]; then
  ok "F30-7 空状态度量双形态同值（56/7/280/22）"
else
  bad "F30-7 空状态度量双形态分叉"
fi
# F30-8 标签 chip 体系：强调色令牌逐值在位；
# 行卡 chip 高 18、方卡 chip 高 20/18；三处
# chip 均走 glassLabelAccent。高承载改判
# （DT 韧性补批，impl_dt_home_resilience
# R-1）：Web 的 18/20 是行高本体，定高在
# AX 档纵向裁字——改 minHeight 承载（默认
# 档托底恒 18/20 逐值不变、AX 随字生长），
# 本锚字面随之改 minHeight 形，机制锁转
# DT36-8。
# （令牌值腿沿革：拆分 B7 后 glassLabelAccent
# 定义随令牌族迁 MomentTokens.swift，该腿
# 改指 $TOKENS。）
if grep -qF 'dyn(0x005BBB, 0x72B7FF)' "$TOKENS" \
   && [ "$(echo "$LV" | grep -cF 'T.glassLabelAccent')" = 3 ] \
   && [ "$(echo "$LV" | grep -cF '.frame(minHeight: small ? 18 : 20)')" = 2 ]; then
  ok "F30-8 chip 令牌/三处色/最小高（18·20/18）在位"
else
  bad "F30-8 chip 体系漂移"
fi
# F30-9 材质档：紧凑胶囊 overlay 档、搜索面
# 板 overlay 档（pill）。头像恐龙构图原在本
# 条的字面锁（size−8 底对齐）已改判——用户
# 2026-11-28 参考图定案改比例常数构图，机
# 制锁转 F30-24（数值复算、容差 ±0.02）。
if echo "$CT30" | grep -qF '.overlayCard(radius: Radius.panelS)' \
   && ! echo "$CT30" | grep -qF '.glassCard(radius: 20)' \
   && echo "$CAP30" | grep -qF '.overlayCard(radius: Radius.pill)'; then
  ok "F30-9 紧凑/搜索 overlay 档"
else
  bad "F30-9 材质档漂移"
fi
# F30-24 头像恐龙圆内构图（用户 2026-11-28
# 参考图定案，fix_avatar_dino_position）：
# 构图常数单点在位 + 旧 size−8 字面零残留 +
# 数值复算——描边外接框（viewBox 口径
# x 79…481 / y 59…471）占圆径 D 比例：宽
# 0.698 / 左距 0.191 / 顶距 0.337（各
# ±0.02）、底边越圆底（1.00–1.10，下巴/颈
# 部由圆裁切贴下缘）。圆框本体不在本锁面。
if echo "$AV30" | grep -qF 'DinoView(size: size * Self.dinoCanvasScale)' \
   && ! grep -qF 'DinoView(size: size - 8)' "$SRC" "$HOMEF" \
   && python3 - "$HOMEF" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding='utf-8').read()
def const(name):
    m = re.search(name + r': CGFloat = ([0-9.]+)', src)
    return float(m.group(1)) if m else None
cs = const('dinoCanvasScale')
ox = const('dinoOffsetX')
oy = const('dinoOffsetY')
if None in (cs, ox, oy):
    sys.exit(1)
k = cs / 512.0
w = 402 * k
left = ox + 79 * k
top = oy + 59 * k
bottom = top + 412 * k
ok = (abs(w - 0.698) <= 0.02 and abs(left - 0.191) <= 0.02
      and abs(top - 0.337) <= 0.02
      and 1.00 <= bottom <= 1.10)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "F30-24 恐龙圆内构图（宽 .698/左 .191/顶 .337/底越圆裁切，±.02）"
else
  bad "F30-24 恐龙构图常数漂移或旧 size−8 残留"
fi
# F30-10 字段常驻机制（fix_search_tap_dead）：
# 字段宽由焦点派生（收起 0 / 展开 140）而非分
# 支插入；常驻层命中与焦点同源；置焦字面全仓
# 恰一处（具名入口内，见 F30-11）——任何第二
# 处直接置焦都会绕开 tap 打点与常驻前提。
if echo "$CAP30" | grep -qF '.frame(width: searchFocused.wrappedValue ? 140 : 0' \
   && echo "$CAP30" | grep -qF '.allowsHitTesting(searchFocused.wrappedValue)' \
   && [ "$(grep -cF 'searchFocused = true' "$HOMEF")" = 1 ]; then
  ok "F30-10 字段常驻（宽派生/命中同源/置焦单点；字面随 Binding 拼写改判，fix_home_scroll_perf）"
else
  bad "F30-10 字段常驻机制漂移"
fi
# F30-11 点按具名入口：activateSearch 同一函数
# 体内先记 tap 行再置焦（到达与置焦同点，桥侧
# 三段定位：无 tap=命中未达、有 tap 无 open=
# 置焦未立）；触发层 Button 动作即此入口、按
# 压样式在位。
ACT30=$(awk '/private func activateSearch\(\) \{/{f=1} f{print} f&&/^    \}$/{exit}' "$HOMEF")
if echo "$ACT30" | grep -qF 'APP search capsule tap' \
   && echo "$ACT30" | grep -qF 'searchFocused = true' \
   && echo "$CAP30" | grep -qF 'onActivateSearch()' \
   && echo "$CAP30" | grep -qF '.buttonStyle(CardPressStyle())'; then
  ok "F30-11 点按具名入口（tap 打点 + 置焦同闭包 + 真 Button 触发层；触发层经注入闭包到达同一入口，fix_home_scroll_perf）"
else
  bad "F30-11 点按入口或打点缺失"
fi
# F30-12 字段层级结构锁：TextField 必须位于触
# 发层分支（if !searchFocused）之前的常驻层
# 内——F30-1 的字面锁之外的顺序锁，防字段日
# 后被挪进任一焦点键控分支而常驻前提静默破。
TF30L=$(echo "$CAP30" | grep -nF 'TextField(' | head -1 | cut -d: -f1)
TR30L=$(echo "$CAP30" | grep -nF 'if !searchFocused.wrappedValue {' | head -1 | cut -d: -f1)
if [ -n "$TF30L" ] && [ -n "$TR30L" ] && [ "$TF30L" -lt "$TR30L" ]; then
  ok "F30-12 字段居常驻层（触发分支之前）"
else
  bad "F30-12 字段层级漂移（疑落入焦点分支）"
fi
# F30-13 行 insets 单源锁（fix_home_card_
# spacing）：ListView 内每一行必须显式声明
# listRowInsets、零默认依赖——未声明即静默
# 继承系统默认 insets（纵向合计 32），间距
# 账面值与实测分叉（C-A3 分隔行实测合成 72
# vs 账面 40，0.9.56 用户实报）。旧 [30] 断
# 言逐行锁各自的 insets 字面，却从没数过
# 「行数与 insets 声明数是否相等」——漏声明
# 的行在字面锁下不可见。本条以计数相等守单
# 源：行构造（listRowBackground 计数）与
# insets 声明计数恒等且基数 9。
if [ "$(echo "$LV" | grep -cF '.listRowBackground(Color.clear)')" = 9 ] \
   && [ "$(echo "$LV" | grep -cF '.listRowInsets(')" = 9 ]; then
  ok "F30-13 全行显式 insets（行数 = 声明数 = 9，零默认依赖）"
else
  bad "F30-13 存在未声明 insets 的行（默认继承会放大间距）"
fi
# F30-14 合成间距关键值锚：图/文分隔行 = 帧
# 高 6 + 显式零 insets（合成 3+6+3 = 12）。
# 账面沿革：Web 原账 22 = .img-card margin
# 0（:last-child）+ .swipe-wrapper margin 6
# + .gap-16 高 16（base.css:118/191-192/
# 205；再旧锚 40 系误记组间 margin、已于
# fix_home_regressions_0957 改判）；现值 12
# 系用户 2026-11-27 真机观感裁定（fix_
# home_grid_landscape），覆盖 Web parity
# 的 22、分隔行高按新账反推 12−3−3 = 6，
# 不许无声改数。空状态行显式零 insets（纵
# 56 账面值不被默认继承放大）。取段锚改判
# （fix_single_delete_crash）：分隔行自 List
# 内联块抽为 sublistDividerRow 构造件，SEP30
# 改按该属性取段，判据（高 6 + 零 insets）
# 不变。
SEP30=$(awk '/private var sublistDividerRow/,/^    }$/' "$HOMEF")
EMP30=$(awk '/private var emptyRow/,0' "$HOMEF")
if echo "$SEP30" | grep -qF '.frame(height: 6)' \
   && echo "$SEP30" | grep -qF '.listRowInsets(EdgeInsets())' \
   && [ "$(echo "$EMP30" | grep -cF '.listRowInsets(EdgeInsets())')" = 1 ]; then
  ok "F30-14 图/文分隔 12 合成锚 + 空行零 insets"
else
  bad "F30-14 分隔行或空行 insets 漂移（合成间距失守）"
fi
# F30-25 最小行高归零锁（fix_home_spacer_
# minrow）：F30-14 的 12 合成账（3+6+3）在
# 源码层成立、真机却量得 58.47——List 的
# defaultMinListRowHeight（名义 44、随
# Dynamic Type 缩放、真机 ≈52.4）把矮行
# 槽整槽钳至 ≈52.3–52.47（间隔行 6→
# 52.47、组头行 45.5→52.3、底部留白行
# 17→52.47），F30-13 的「全行显式 insets」
# 只锁了行内声明、锁不到 List 本体的环境
# 默认。本条以 python 机制普查锁三件：①
# 全 app Swift 中 .environment(\.default-
# MinListRowHeight, …) 写点恰一处；② 其值
# 恒 0；③ 写点位于 ListView 段内首页 List
# 本体的修饰链区间（List { 之后、.list-
# Style(.plain) 与 .scrollContentBack-
# ground(.hidden) 之间）——挂到行上/别的
# 视图上即红。普查形态不入 [73] 棘轮存量
# （与 [74] BG74 同纪律）。负对照：摘除该
# 修饰行本条恰红、余组不变（实证见
# fix_home_spacer_minrow.md）。
F30MR25OUT=$(python3 - "$HOMEF" <<'PYEOF'
import glob, re, sys
src_path = sys.argv[1]
mod_re = re.compile(
    r"\.environment\(\\\.defaultMinListRowHeight,"
    r"\s*([^)]*)\)")
sites = []
for fn in sorted(glob.glob("*.swift")):
    text = open(fn, encoding="utf-8").read()
    for m in mod_re.finditer(text):
        sites.append((fn, m.group(1).strip()))
problems = []
if len(sites) != 1:
    problems.append(f"F30-25 sites={sites}")
elif sites[0][1] != "0":
    problems.append(
        f"F30-25 value={sites[0][1]!r} != 0")
src = open(src_path, encoding="utf-8").read()
# 段尾锚沿革：拆分 B11 后设置族迁出，
# ListView 段尾锚由 CompactTitle 改 @main。
lv = src[src.index("struct ListView: View {"):]
try:
    i_list = lv.index("List {")
    i_mod = lv.index(
        ".environment(\\.defaultMinListRowHeight, 0)")
    i_style = lv.index(".listStyle(.plain)")
    i_end = lv.index(
        ".scrollContentBackground(.hidden)", i_list)
    if not (i_list < i_mod < i_end
            and i_list < i_style < i_end):
        problems.append(
            "F30-25 modifier outside home List chain")
    line_list = lv[:i_list].count("\n") + 1
    line_mod = lv[:i_mod].count("\n") + 1
except ValueError:
    problems.append("F30-25 chain anchor missing")
    line_list = line_mod = -1
for p in problems:
    print(p)
print(f"F30-25 census: sites={sites} "
      f"lv_lines list={line_list} mod={line_mod}")
sys.exit(1 if problems else 0)
PYEOF
)
F30MR25CODE=$?
echo "$F30MR25OUT" | sed 's/^/  /'
if [ "$F30MR25CODE" = 0 ]; then
  ok "F30-25 最小行高归零（List 本体单点、值 0、全 app 恰一处）"
else
  bad "F30-25 最小行高归零缺失/漂移（见上 F30-25 行）"
fi
# F30-15 网格框序（审计 L-1）：gridHome 段内左
# 右内距 24 必须先于 1240 框（1240 含内距、内
# 容宽 1192、框缘与页眉收轴同轴）；框在内距前
# 即内外反、≥1288 档卡宽与同轴同偏。
GH30=$(awk '/private var gridHome/,/private var gridColumns/' "$HOMEF")
p30=$(echo "$GH30" | grep -n 'padding(.horizontal, 24)' | head -1 | cut -d: -f1)
f30=$(echo "$GH30" | grep -n 'frame(maxWidth: 1240)' | head -1 | cut -d: -f1)
if [ -n "$p30" ] && [ -n "$f30" ] && [ "$p30" -lt "$f30" ]; then
  ok "F30-15 网格框序内距先于框（1240 含内距）"
else
  bad "F30-15 网格框序反（内距在框外，≥1288 档偏 24/12）"
fi
# F30-16 在席边界辞焦（fix_home_regressions_
# 0957，S1）：「搜索焦点不与编辑器会话共存」
# 的不变量锁在会话边界——EditorSeatRegistry
# 的 seat/unseat 各恰一处发 onSeatChange、
# ListView 在探针接线点登记钩子并以 src=seat
# 走同一 resignSearch 本体。任一环缺失，桥直
# 调 push 的呈现路径即绕开全部手指辞焦点、焦
# 点残存编辑器之下、返回时自弹键盘。
# 改判（补丁债偿还批一 A-4）：seat/unseat 的
# 对外通知收口至 publishSeatChange 发布单点
# （钩子发出全仓恰一处、seat/unseat 各调用
# 发布一次），本条改锁发布形态——不变量
# （会话边界恰发一次钩子）不变、发出点单
# 点化。
if [ "$(grep -cF 'onSeatChange?(seated)' "$TRANS")" = 1 ] \
   && [ "$(grep -cF 'publishSeatChange(true)' "$TRANS")" = 1 ] \
   && [ "$(grep -cF 'publishSeatChange(false)' "$TRANS")" = 1 ] \
   && grep -qF 'var onSeatChange' "$TRANS" \
   && echo "$LV" | grep -qF 'EditorSeatRegistry.shared.onSeatChange = {' \
   && [ "$(echo "$LV" | grep -cF 'resignSearch(src: "seat")')" = 1 ] \
   && echo "$LV" | grep -qF 'private func resignSearch(src: String = "nav")'; then
  ok "F30-16 在席边界辞焦（钩子单点 + src=seat 同本体）"
else
  bad "F30-16 在席边界辞焦缺失（焦点可残存于编辑器之下）"
fi
# F30-17 距顶量测机制（fix_home_regressions_
# 0957，S2/S3）：旧基线捕获制零残留（基线字段/
# 探针函数/命名坐标空间全删）；新制 = Home-
# ScrollProbe 直读 contentOffset + adjusted-
# ContentInset（KVO 双观察），scrollOffset 写
# 点恰 2（探针接线 + 形态切换归零）；紧凑迁移
# 与探针挂载 Diag 两行在位（真机判读面）。
# 改判注（fix_home_header_vanish）：0.9.58 装
# 机复报头像/胶囊仍偶尔不见——直读无误、病在
# 出口零消毒（首帧/重挂假偏移单帧直达呈现）。
# 本条的量测本体与写点计数不变，出口消毒与
# 边沿 Diag 由 F30-20..23 分锁，「直读即充分」
# 的旧结论作废。
HSP30=$(awk '/^struct HomeScrollProbe/,/^struct ListView/' "$HOMEF")
if [ "$(grep -cE 'nav\.firstRowMinY|var firstRowMinY' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'probeAction' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'momentList' "$SRC")" = 0 ] \
   && echo "$HSP30" | grep -qF 'adjustedContentInset' \
   && echo "$HSP30" | grep -qF '\.contentOffset' \
   && echo "$HSP30" | grep -qF 'APP home scrollprobe attach' \
   && [ "$(echo "$LV" | grep -cF 'nav.scroll.offset = ')" = 2 ] \
   && grep -qF 'APP home compact' "$HHDR"; then
  ok "F30-17 距顶直读量测（基线制零残留 + 写点 2 + Diag 两行；写点随独立对象改名、打点改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-17 距顶量测机制漂移（基线残留或探针/写点/打点缺失）"
fi
# SH-1 命中集写点全集（P3，定案 fix_search_
# hits_stale.md）：searchHits 赋值只许出自
# search 本体 4 条路径（空查询/lib 未开/成功/
# FFI 失败）与失效刷新 1 处；三同步锁 =
# searchQuery = query 恰 3（非空置 hits 三路）
# + = nil 恰 1（空查询同清）。任何新增写点
# （消费方补刷）或同步缺失即红。
# 沿革：拆分 B12 后 SH-1..4 四条的机制面
# （search/refresh/computeSearchHits 本体）
# 随 Library 迁 MomentLibrary.swift，四条
# 计数与 SH-4 取段改指 $LIBRARY（基数与口
# 径不变）。
if [ "$(grep -cF 'searchHits = ' "$LIBRARY")" = 5 ] \
   && [ "$(grep -cF 'searchQuery = query' "$LIBRARY")" = 3 ] \
   && [ "$(grep -cF 'searchQuery = nil' "$LIBRARY")" = 1 ]; then
  ok "SH-1 命中集写点全集（search 4 + refresh 1、三同步 3+1）"
else
  bad "SH-1 命中集写点漂移（消费方补刷或三同步缺失）"
fi
# SH-2 失效触发单点：refreshSearchHitsIfStale
# 全仓出现恰 2 行（定义 1 + touchMemos 内调
# 用 1）——触发收进版本漏斗本体，任何第二调
# 用点（reload/persist 收口补刷）即红。
if [ "$(grep -cF 'refreshSearchHitsIfStale()' "$LIBRARY")" = 2 ]; then
  ok "SH-2 失效触发单点（touchMemos 内恰 1 调用）"
else
  bad "SH-2 失效触发点漂移（第二调用点或触发缺失）"
fi
# SH-3 搜索计算单点：computeSearchHits 出现
# 恰 4 行（定义 1 + 调用 3：search /
# bridgeSearchIds / 失效刷新）——匹配逻辑全
# 仓一份，旧桥内嵌复制体回潮即红。
if [ "$(grep -cF 'computeSearchHits(query:' "$LIBRARY")" = 4 ]; then
  ok "SH-3 搜索计算单点（定义 1 + 调用 3）"
else
  bad "SH-3 搜索计算分叉（定义/调用计数漂移）"
fi
# SH-4 刷新守卫三条件：命中集在位、查询串非
# 空、命中集版本与现行 memosVersion 不等——
# 三条同在 refresh 函数体内（取段核），缺一
# 即失效语义破（未搜索误刷/陈旧不刷/塌态）。
RF30=$(awk '/func refreshSearchHitsIfStale\(\)/,/^    }/' "$LIBRARY")
if echo "$RF30" | grep -qF 'searchHits != nil' \
   && echo "$RF30" | grep -qF 'let query = searchQuery, !query.isEmpty' \
   && echo "$RF30" | grep -qF 'searchHitsVersion != memosVersion'; then
  ok "SH-4 刷新守卫三条件在位（hits/query/version）"
else
  bad "SH-4 刷新守卫缺失（失效语义破）"
fi
# F30-18 网格全跨结构锁（fix_home_grid_land-
# scape）：gridCellColumns 是 eager Grid 的
# API、LazyVGrid 静默忽略——首页网格段内该
# 修饰必须零残留（死修饰回潮即红）；组标题
# 必须位于组内 LazyVGrid **之前**（纵排组块
# 结构：标题在网格外、卡片在网格内连续流
# 排），顺序锚 = 标题行 < 网格行 < img 子列
# 调用行。任一回退（标题再入网格/修饰回潮）
# 即真机重现「标题占一列、卡不满 3 列」。
GHX30=$(awk '/private var gridHome/,/private var gridColumns/' "$HOMEF")
t30=$(echo "$GHX30" | grep -n 'Text(group.title)' | head -1 | cut -d: -f1)
g30=$(echo "$GHX30" | awk -v t="$t30" 'NR > t && /LazyVGrid\(/ { print NR; exit }')
s30=$(echo "$GHX30" | grep -n 'gridSublist(group: group,' | head -1 | cut -d: -f1)
if [ "$(echo "$GHX30" | grep -cF '.gridCellColumns(')" = 0 ] \
   && [ -n "$t30" ] && [ -n "$g30" ] && [ -n "$s30" ] \
   && [ "$t30" -lt "$g30" ] && [ "$g30" -lt "$s30" ]; then
  ok "F30-18 网格全跨结构（标题在网格外 + 死修饰零残留）"
else
  bad "F30-18 网格结构漂移（标题入网格或 gridCellColumns 回潮）"
fi
# F30-19 列数推导逐档锁（fix_home_grid_land-
# scape）：列数与宽屏谓词只许出自 syncHome-
# Size 一处（≥1280 四列、余三列；宽屏 = 宽
# ≥768 或横屏且高 ≤560，与 base.css:371/
# 613 逐项同构）；gridColumns 是列数唯一消
# 费点（count: nav.homeCols 恰 1）、homeCols
# 写点恰 1（syncHomeSize 本体，声明默认值
# 不计）。第二推导点或第二写点即红。
SHS30=$(awk '/private func syncHomeSize/,/^    }/' "$HOMEF")
if echo "$SHS30" | grep -qF 's.width >= 1280 ? 4 : 3' \
   && echo "$SHS30" | grep -qF 's.width >= 768' \
   && echo "$SHS30" | grep -qF 's.height <= 560' \
   && [ "$(grep -cF 'count: nav.homeCols' "$HOMEF")" = 1 ] \
   && [ "$(echo "$LV" | grep -cF 'nav.homeCols = ')" = 1 ]; then
  ok "F30-19 列数推导单点（逐档公式 + 写点/消费点各 1）"
else
  bad "F30-19 列数推导分叉（公式漂移或第二写点/消费点）"
fi
# F30-20 紧凑进度纯函数单源（fix_home_header_
# vanish）：compactP 只许经 HomeHeaderMath 纯
# 函数派生（硬不变量：距顶量 ≤0 恒 0、≥30 恒
# 1，逐档期望表在其定义注释）；LV 内旧内联公
# 式零残留、定义恰 1。呈现层私自再算（消费方
# 补丁式派生）即红。
if echo "$LV" | grep -qF 'HomeHeaderMath.compactP(' \
   && [ "$(grep -cF 'static func compactP(forOffset' "$HOMEF")" = 1 ] \
   && [ "$(echo "$LV" | grep -cF 'min(max(nav.scrollOffset / 30, 0), 1)')" = 0 ]; then
  ok "F30-20 compactP 纯函数单源（内联公式零残留）"
else
  bad "F30-20 compactP 派生分叉（纯函数缺失或内联公式回潮）"
fi
# F30-21 探针出口消毒机制（fix_home_header_
# vanish）：原始读数只许经 ScrollOffsetSani-
# tizer 单点发布——命中门带常量 30、两读确认
# 候选、未落定门（bounds 判定）、毛刺废弃
# Diag 行、feed 调用恰 1（KVO/首读/复读共用
# 同一入口）。消毒被绕（探针内直写 onScroll
# 第二路）或任一环缺失即红。门带沿革：旧值
# 15 ⇔ compactP ≥0.5 关门，AUD-A-04 页眉命
# 中阈值对齐 p<1 后关门点 = 满格点、本带联
# 动改判 30（fix_audit_batch6_home）。
HSPX30=$(awk '/^struct HomeScrollProbe/,/^struct ListView/' "$HOMEF")
if echo "$HSPX30" | grep -qF 'ScrollOffsetSanitizer' \
   && echo "$HSPX30" | grep -qF 'hitGateBand: CGFloat = 30' \
   && echo "$HSPX30" | grep -qF 'private var candidate' \
   && echo "$HSPX30" | grep -qF 'sv.bounds.width > 0' \
   && echo "$HSPX30" | grep -qF 'APP home scrollprobe spike discarded' \
   && [ "$(echo "$HSPX30" | grep -cF 'sanitizer.feed(')" = 1 ] \
   && [ "$(echo "$HSPX30" | grep -cF 'onScroll?(')" = 1 ]; then
  ok "F30-21 探针出口消毒（带 30/候选/落定门/毛刺行/feed 单点）"
else
  bad "F30-21 出口消毒缺失或被绕（第二发布路）"
fi
# F30-22 静止带边沿 Diag（fix_home_header_
# vanish）：compactP 离/入 0 的边沿行在位
# （带 offset 源值）——15–29 命中带的迁移判读
# 面，缺失则「偶尔不见」再犯时无从分型。
if grep -qF 'APP home compactband' "$HHDR" \
   && grep -qF 'onChange(of: compactP == 0)' "$HHDR"; then
  ok "F30-22 静止带边沿 Diag 在位（compactband + offset 源值；改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "F30-22 静止带边沿 Diag 缺失（命中带迁移无留痕）"
fi
# F30-23 探针目标选取硬化（fix_home_header_
# vanish）：findScroll 按面积最大选取（承载
# 面恒全屏、嵌套小滚动面不得夺目标），旧先
# 序首胜实现零残留。
if echo "$HSPX30" | grep -qF 'bestArea' \
   && ! echo "$HSPX30" | grep -qF 'if let hit = findScroll(sub)'; then
  ok "F30-23 探针目标面积最大选取（先序首胜零残留）"
else
  bad "F30-23 探针目标选取漂移（先序首胜回潮）"
fi

echo "[31] 圆角令牌单源收口（定案 impl_radius_consolidation.md / plan_dynamic_radius.md）"
# R31-1 令牌完备：新令牌四枚在表；三文件（主/
# 桥设置/救援）内修饰器半径数字字面零残留——
# 任何一处新写 radius: <数字> 即红。
# 沿革：拆分 B7 后令牌四枚定义随 Radius 迁
# MomentTokens.swift，定义四腿改指 $TOKENS、
# 零残留扫描面同扩 $TOKENS（四文件）。
if has 'static let panel: CGFloat = 28' "$TOKENS" \
   && has 'static let panelHero: CGFloat = 30' "$TOKENS" \
   && has 'static let panelS: CGFloat = 20' "$TOKENS" \
   && has 'static let controlS: CGFloat = 14' "$TOKENS" \
   && ! grep -qE '(glassCard|glassControl|overlayCard|contentCard)\(radius: [0-9]' "$SRC" "$RESCUE" "$BSET" "$TOKENS"; then
  ok "R31-1 令牌四枚在表 + 四文件修饰器数字半径零残留"
else
  bad "R31-1 令牌缺失或修饰器数字半径回潮"
fi
# R31-2 手搓面对清零：28/30/999/20 的 Rounded-
# Rectangle 字面（含跨行形）全清；背景色底表改
# 走 overlayCard(panel)——SRC 内 panel 档
# overlayCard 恰 3 处（首页吐司/备份吐司/底表）。
# 沿革：拆分 B11 后备份吐司随 BackupView 迁
# MomentSettings.swift，panel 计数改判两文件
# 合计恒 3、字面清零腿同扩两文件（同式）。
# 再沿革：拆分 B13 后底表消费随 EditorView
# 迁 MomentEditorView.swift，计数改判三文
# 件合计恒 3、清零腿同扩 $EVIEW（同式）。
if ! grep -qE 'cornerRadius: (28|30|999|20)([^0-9]|$)' "$SRC" "$SETVIEWS" "$EVIEW" "$HOMEF" \
   && [ "$(( $(grep -cF 'overlayCard(radius: Radius.panel)' "$SRC") + $(grep -cF 'overlayCard(radius: Radius.panel)' "$SETVIEWS") + $(grep -cF 'overlayCard(radius: Radius.panel)' "$EVIEW") + $(grep -cF 'overlayCard(radius: Radius.panel)' "$HOMEF") ))" = 3 ]; then
  ok "R31-2 手搓 28 对清零 + 底表走 overlayCard(panel)"
else
  bad "R31-2 手搓圆角字面对回潮或底表未走修饰器"
fi
# R31-3 glassControl 只许令牌：pill 总锚 15
# （收口 12 + 既有 2；fix_glass_blur_census
# +2：slash 最近丸与备份类型徽章两枚手写 tint
# 填充收编入 glassControl 单点；feat_diag_
# archive_date_cards −1：历史归档胶囊退役、其
# pill 消费随之消灭，16→15）、controlS
# 恰 4（AUD-A-06 批 6：图文方卡内联自绘收起
# 钮并入 squareFoldPill 单点、内联一份消灭，
# 5→4）。沿革：拆分 B4 后 pill 两消费（诊断
# 页归档胶囊与计数钮）随 DiagView 迁
# $DIAGVIEW，计数改判两文件合计恒 15（照
# SA78-2 合计式，不增棘轮存量）。再沿革：
# 拆分 B9 后 pill 两消费（MusicPillView 本
# 体 + CardBlockView 胶囊）随块视图余族迁
# $BVIEWS，计数改判三文件合计恒 15（同式）。
# 再沿革：拆分 B11 后 pill 两消费（Chrome-
# View 返回钮 + 备份类型徽章）随设置段迁
# $SETVIEWS，计数改判四文件合计恒 15（同式）。
# 再沿革：拆分 B13 后 pill 四消费（胶囊钮族）
# 随编辑器视图族迁 MomentEditorView.swift，
# 计数改判五文件合计恒 15（同式）。
# 再沿革：fix_home_scroll_perf 后 pill 一
# 消费（搜索触发层）随页眉迁 $HHDR，计数
# 改判六文件合计恒 15（同式）。
if [ "$(( $(grep -cF 'glassControl(radius: Radius.pill)' "$SRC") + $(grep -cF 'glassControl(radius: Radius.pill)' "$BVIEWS") + $(grep -cF 'glassControl(radius: Radius.pill)' "$DIAGVIEW") + $(grep -cF 'glassControl(radius: Radius.pill)' "$SETVIEWS") + $(grep -cF 'glassControl(radius: Radius.pill)' "$EVIEW") + $(grep -cF 'glassControl(radius: Radius.pill)' "$HOMEF") + $(grep -cF 'glassControl(radius: Radius.pill)' "$HHDR") ))" = 15 ] \
   && [ "$(grep -cF 'glassControl(radius: Radius.controlS)' "$HOMEF")" = 4 ]; then
  ok "R31-3 glassControl 令牌计数锚（pill 15 / controlS 4）"
else
  bad "R31-3 glassControl 令牌计数漂移"
fi
# R31-4 overlayCard 不重述默认值 cardS：
# overlayCard(radius: 22) 三文件零残留。
if ! grep -qF 'overlayCard(radius: 22)' "$SRC" "$RESCUE" "$BSET"; then
  ok "R31-4 overlayCard 默认值重述清零"
else
  bad "R31-4 overlayCard(radius: 22) 回潮"
fi
# R31-5 CornerRect 入参合法集：调用恰 8 处、
# 逐角入参只许 Radius.* / 0 / 条件式（裸数字
# 直入即红，承 [23] 内角规矩）。沿革：2026-
# 11-28 fix_imgtextcard_fill_corners 图文卡
# 三态收口图区容器单点、调用 10→8（卡图区
# 3→1、余 7 处不变）。沿革二：同日 fix_
# image_area_tap_matrix 图文行四态收口图半
# 容器单点、调用 8→7（行图半 3→2、余 5 处
# 不变）。沿革三：拆分 B9 后 7 处中 6 处随
# 块视图余族迁 MomentBlockViews.swift，计
# 数改判 $SRC+$BVIEWS 合计恒 7（同行算术
# 和式）、裸数字入参零残留腿同扩 $BVIEWS
# （锁内容不变）。
if [ "$(( $(grep -c 'CornerRect(' "$SRC") + $(grep -c 'CornerRect(' "$BVIEWS") + $(grep -c 'CornerRect(' "$HOMEF") ))" = 7 ] \
   && ! grep -qE '(tl|tr|bl|br): [0-9]' "$SRC" "$BVIEWS" "$HOMEF"; then
  ok "R31-5 CornerRect 7 处入参合法集（令牌/0）"
else
  bad "R31-5 CornerRect 计数或入参漂移"
fi
# R31-6 反 SPI 守卫：displayCornerRadius 全源
# 零出现（私有 API 永久排除）；utsname 恒为
# Diag 机型串一处（计数锚，防机型表偷渡）。
# （锚点沿革：拆分 B4 后该处随 DiagView 迁
# $DIAGVIEW，计数改指新文件。）
if ! grep -q 'displayCornerRadius' ./*.swift \
   && [ "$(grep -c 'utsname()' "$DIAGVIEW")" = 1 ]; then
  ok "R31-6 反 SPI 守卫 + utsname 单点锚"
else
  bad "R31-6 SPI 偷渡或 utsname 增殖"
fi
# R31-7 容器同心新 API 零引入（引入须显式改
# 本断言 = 显式评审，plan §1.3 裁定）。
if ! grep -q 'ConcentricRectangle' ./*.swift \
   && ! grep -q 'UICornerConfiguration' ./*.swift; then
  ok "R31-7 ConcentricRectangle/UICornerConfiguration 零引入"
else
  bad "R31-7 未经评审引入容器同心新 API"
fi
# R31-8 隐式形状计数锚：Capsule()/Circle()
# 与盘点值 9/8 对账，增减须改锚即须过目。
# 改判（impl_dt_layout_resilience）：错误徽章钮
# 底由 RoundedRectangle(18) 改 Capsule（定尺寸
# 圆改最小尺寸胶囊、随计数文案生长），Capsule
# 12 → 13。再改判（fix_glass_blur_census）：
# slash 最近丸与备份类型徽章的手写 Capsule 玻
# 璃填充各 2 处收编入 glassControl 单点，
# Capsule 13 → 9。沿革：拆分 B4 后错误徽章
# 的 Capsule 随 ErrBadge 迁 $DIAG，计数改
# 判两文件合计恒 9（照 SA78-2 合计式，不
# 增棘轮存量）。再沿革：拆分 B9 后 Capsule
# 2 处与 Circle 2 处随块视图余族迁
# $BVIEWS，两计数改判含 $BVIEWS 合计恒
# 9/8（同式）。再沿革：拆分 B11 后 Circle
# 1 处（ChromeView 页头钮底）随设置段迁
# $SETVIEWS，Circle 计数改判三文件合计恒
# 8（同式）；Capsule 段内为 0、原合计不变。
# 再沿革：拆分 B13 后 Capsule 2 处与 Circle
# 2 处随编辑器视图族迁 MomentEditorView
# .swift，两计数改判含 $EVIEW 合计恒 9/8
# （同式）。
if [ "$(( $(grep -c 'Capsule()' "$SRC") + $(grep -c 'Capsule()' "$BVIEWS") + $(grep -c 'Capsule()' "$DIAG") + $(grep -c 'Capsule()' "$EVIEW") + $(grep -c 'Capsule()' "$HOMEF") ))" = 9 ] \
   && [ "$(( $(grep -c 'Circle()' "$SRC") + $(grep -c 'Circle()' "$BVIEWS") + $(grep -c 'Circle()' "$SETVIEWS") + $(grep -c 'Circle()' "$EVIEW") + $(grep -c 'Circle()' "$HOMEF") ))" = 8 ]; then
  ok "R31-8 Capsule 9 / Circle 8 计数锚"
else
  bad "R31-8 隐式形状计数漂移"
fi
# R31-9 微装饰字面集封闭（0.9.52 定案保留）：
# 1.5×2 / 4×1 / 6×5 / 10×3 / 14×1 / 18×0，
# 任一增减即红（防无声增殖）。
# 改判（impl_dt_layout_resilience）：18 的唯一
# 用点（错误徽章钮底 RoundedRectangle）已改
# Capsule 退场，18×1 → 18×0。沿革：拆分 B4
# 后 6 的一用点（错误徽章描边）随 ErrBadge
# 迁 $DIAG，该值计数改判两文件合计恒 5
# （照 SA78-2 合计式，不增棘轮存量）。再沿
# 革：拆分 B8 后 1.5 的一用点（MD 引用左条）
# 随 MdBlockView 迁 $MDVIEWS，该值计数改判
# $SRC+$MDVIEWS 合计恒 2（同式）。再沿革：
# 拆分 B9 后 6 的三用点随块视图余族迁
# $BVIEWS，该值计数改判含 $BVIEWS 合计恒
# 5（同式；余值在 $BVIEWS 皆 0、原式不动）。
# 再沿革：拆分 B13 后 4/14 两用点与 10 的
# 三用点、6 的三用点随编辑器视图族迁
# MomentEditorView.swift——4/14 改指
# $EVIEW、6/10/18 改判含 $EVIEW 合计恒
# 5/3/0（同式）；1.5 的一用点（编辑引用
# 左条）亦随 BlockRow 同迁，改判 $SRC+
# $MDVIEWS+$EVIEW 合计恒 2（同式）。
if [ "$(( $(grep -cF 'cornerRadius: 1.5' "$SRC") + $(grep -cF 'cornerRadius: 1.5' "$MDVIEWS") + $(grep -cF 'cornerRadius: 1.5' "$EVIEW") ))" = 2 ] \
   && [ "$(grep -cF 'cornerRadius: 4)' "$EVIEW")" = 1 ] \
   && [ "$(( $(grep -cF 'cornerRadius: 6' "$SRC") + $(grep -cF 'cornerRadius: 6' "$BVIEWS") + $(grep -cF 'cornerRadius: 6' "$DIAG") + $(grep -cF 'cornerRadius: 6' "$EVIEW") ))" = 5 ] \
   && [ "$(( $(grep -cF 'cornerRadius: 10' "$SRC") + $(grep -cF 'cornerRadius: 10' "$EVIEW") ))" = 3 ] \
   && [ "$(grep -cF 'cornerRadius: 14' "$EVIEW")" = 1 ] \
   && [ "$(( $(grep -cF 'cornerRadius: 18' "$SRC") + $(grep -cF 'cornerRadius: 18' "$EVIEW") ))" = 0 ]; then
  ok "R31-9 微装饰字面集计数锚（1.5/4/6/10/14/18=0）"
else
  bad "R31-9 微装饰字面集漂移"
fi

echo "[32] 编辑器健壮性 E4（定案 impl_editor_robust_e4.md / 审计 F-17/F-18/F-19）"
# E4-1 切后台 flush：App 级 scenePhase 的 .background
# 支内，经在席注册表 saveNow 冲刷 + 打点，且 flush
# 记账行须在哨兵 launchSuspend 之前（序锚：先冲刷
# 后清哨兵，防回收窗口内序反转）。
SEG32=$(awk '/onChange\(of: scenePhase\)/{f=1} f{print} f&&/launchResume/{exit}' "$SRC")
if has 'EDIT flush src=background' "$SRC" \
   && has 'EditorSeatRegistry.shared' "$SRC" \
   && [ "$(printf '%s' "$SEG32" | grep -n 'EDIT flush' | head -1 | cut -d: -f1)" -lt "$(printf '%s' "$SEG32" | grep -n 'launchSuspend' | head -1 | cut -d: -f1)" ]; then
  ok "E4-1 切后台 flush 在位（注册表 saveNow + 打点 + 序在 launchSuspend 前）"
else
  bad "E4-1 切后台 flush 缺失或序反转"
fi
# E4-2 空文档打开守卫 + 空段节点单点：工厂定义恰
# 一处、调用恰三处（打开守卫/原子尾随/删块兜底）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'EDIT empty doc seeded' "$EMODEL" \
   && [ "$(grep -c 'static func emptyParagraphNode' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'Self.emptyParagraphNode()' "$EMODEL")" = 3 ]; then
  ok "E4-2 空 doc 打开守卫 + emptyParagraphNode 单点（定义 1 / 调用 3）"
else
  bad "E4-2 空 doc 守卫或空段单点漂移"
fi
# E4-3 未知块降级呈现：开发文案「后续轮支持」全仓
# 零残留 + logOnce 打点键 + 普查 unknown 字段在位。
# 沿革：拆分 B13 后未知块降级面随 BlockRow
# 迁 MomentEditorView.swift，两腿改指
# $EVIEW（锁内容不变）。
if ! grep -q '后续轮支持' ./*.swift \
   && has 'EDIT unknown block' "$EVIEW" \
   && has 'unknown-block:' "$EVIEW"; then
  ok "E4-3 未知块降级呈现（开发文案零残留 + logOnce 打点）"
else
  bad "E4-3 未知块呈现回潮或打点缺失"
fi
# E4-4 长文档量测普查：init 末普查行 + init 计时
# 基点在位（护栏专项的量测面，删即红）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'EDIT open census' "$EMODEL" \
   && has 'let initT0 = CFAbsoluteTimeGetCurrent()' "$EMODEL" \
   && has 'listItems=' "$EMODEL"; then
  ok "E4-4 打开普查量测点在位（census + init 计时）"
else
  bad "E4-4 普查量测点缺失"
fi

echo "[33] 媒体增强（Gallery 删/排序 + 视频插入，定案 impl_media_enhance.md / 审计 F-14/F-15）"
GB=$(awk '/^struct GalleryBlockView/,/^struct MusicPillView/' "$BVIEWS")
# M33-1 删项：模型单点 applyGalleryRemove（摘引用
# + 压栈 + 落盘 + Diag）在位，且 gallery 段内角标
# 真接线（xmark 角标点按直调 remove）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 图标批沿革：角标符号改引单源 Icons.xmarkCircleFill，值腿改钉 $ICONS 定义行，锁值不变。
if has 'func applyGalleryRemove' "$EMODEL" \
   && has 'EDIT gallery remove' "$EMODEL" \
   && echo "$GB" | grep -q 'Icons.xmarkCircleFill' && has 'static let xmarkCircleFill = "xmark.circle.fill"' "$ICONS" \
   && echo "$GB" | grep -q 'applyGalleryRemove'; then
  ok "M33-1 gallery 删项（模型单点 + 编辑态角标接线）"
else
  bad "M33-1 gallery 删项缺失或角标未接线"
fi
# M33-2 排序：实时换位单点 + drop 委托 + 拖起接线
# 三件齐备（DragPressEngine 不掺瓦级，独立轻量路）。
# （取段沿革：拆分 B9 后 GB 与 GalleryTile-
# DropDelegate 随块视图余族迁 MomentBlock-
# Views.swift，GB 与委托定义腿改指 $BVIEWS，
# 锁内容不变。）
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func applyGalleryMove' "$EMODEL" \
   && has 'struct GalleryTileDropDelegate' "$BVIEWS" \
   && has 'galleryDragTileIndex' "$EMODEL" \
   && echo "$GB" | grep -q 'onDrag'; then
  ok "M33-2 gallery 排序（applyGalleryMove + DropDelegate + onDrag）"
else
  bad "M33-2 gallery 排序链不完整"
fi
# M33-3 卡编辑态行拾起退场：dragAllowed 含卡编辑
# 排除（瓦拖拽与块拾起同触点竞抢的源头收口）。
# 沿革：2026-11-28 fix_card_edit_chrome_lifecycle
# ——排除判据收成状态机谓词 isCardEditing（与旧
# cardEditBlockId != id 逐值同义），锁随之迁移。
# 沿革：拆分 B13 后 dragAllowed 随 BlockRow
# 迁 MomentEditorView.swift，改指 $EVIEW。
if has '!editor.isCardEditing(block.id)' "$EVIEW"; then
  ok "M33-3 卡编辑态行不拾起（dragAllowed 排除在位）"
else
  bad "M33-3 卡编辑态仍武装拾起（瓦拖拽将与拾起竞抢）"
fi
# M33-4 视频成块：addVideoBlock 定义 1 + 调用 2
# （选片路 onPickVideo / 附件路 movie 分流），且
# 分流判据为 UTType .movie conformance。
# 沿革：拆分 B13 后两调用点与分流判据随编
# 辑器视图族迁 MomentEditorView.swift，计
# 数改判两文件合计恒 3、判据腿改指 $EVIEW
# （定义腿留 $SRC EditorModel）。
# 改指沿革：拆分 B14 后合计式中原 $SRC 项随 EditorModel 迁 MomentEditorModel.swift 改判 $EMODEL 项（合计值不变）。
if has 'func addVideoBlock' "$EMODEL" \
   && [ "$(( $(grep -c 'addVideoBlock(fileId:' "$EMODEL") + $(grep -c 'addVideoBlock(fileId:' "$EVIEW") ))" = 3 ] \
   && has 'conforms(to: .movie)' "$EVIEW"; then
  ok "M33-4 视频成块单点（定义 1 / 调用 2 + movie 分流判据）"
else
  bad "M33-4 addVideoBlock 落点漂移（应定义 1 + 调用 2）"
fi
# M33-5 选片器视频支：PhotoPicker 默认关、附件选
# 片路显式开启（allowVideo: true 恰一处）+ movie
# 文件表示读字节在位；余调用点不许误开。
# 沿革：拆分 B13 后附件选片路随 EditorView
# 迁 MomentEditorView.swift，allowVideo 计
# 数改指 $EVIEW（恰一处不变）；UTType 与
# loadFileRepresentation 两腿在 $SRC 不动。
# B16 沿革：两腿随选图器族迁 $IMGV 改指
# （PhotoPicker 本体所在；锁内容不变）。
if has 'loadFileRepresentation' "$IMGV" \
   && has 'UTType.movie.identifier' "$IMGV" \
   && [ "$(grep -c 'allowVideo: true' "$EVIEW")" = 1 ]; then
  ok "M33-5 选片器视频支（默认关 / 仅附件路开启）"
else
  bad "M33-5 选片器视频支缺失或开启面漂移"
fi

echo "[34] 权限声明 + Live Activity 实况（定案 impl_ios_entitlements_liveops.md / impl_entitlements_b.md）"
LIVEOPS=MomentLiveOps.swift
LACT=MomentLiveActivity.swift
LIVEATTR=MomentLiveOpsAttributes.swift
LIVEWIDGET=MomentLiveOpsWidget.swift
ENT=Moment.entitlements
WENT=MomentLiveOpsWidget.entitlements
# B34-1 用途声明拉满：主 plist 七键在位（定位沿用
# + 六项惰性就绪），缺串即 API 调用硬崩溃面。
miss=0
for k in NSLocationWhenInUseUsageDescription \
  NSCameraUsageDescription \
  NSPhotoLibraryUsageDescription \
  NSPhotoLibraryAddUsageDescription \
  NSMicrophoneUsageDescription \
  NSFaceIDUsageDescription \
  NSLocalNetworkUsageDescription; do
  has "$k" "$SH" || miss=1
done
if [ "$miss" = 0 ]; then
  ok "B34-1 用途声明七键在位（build-app2.sh plist）"
else
  bad "B34-1 用途声明缺键"
fi
# B34-2 实况 + 后台模式键集：Live Activities 两键、
# UIBackgroundModes 三成员、BGTask 两标识符；同行
# 禁 audio/location（虚假声明红线）。
if has 'NSSupportsLiveActivities' "$SH" \
   && has 'NSSupportsLiveActivitiesFrequentUpdates' "$SH" \
   && has '<string>remote-notification</string><string>processing</string><string>fetch</string>' "$SH" \
   && has 'com.canopies.moment.bg.processing' "$SH" \
   && has 'com.canopies.moment.bg.refresh' "$SH" \
   && ! grep 'UIBackgroundModes' "$SH" | grep -q 'audio\|location'; then
  ok "B34-2 实况/后台模式/BGTask 键集在位且无虚假模式"
else
  bad "B34-2 实况或后台模式键集漂移"
fi
# B34-3 五语 InfoPlist.strings：生成调用恰 5 份、
# 每份含显示名 + 七键（脚本以同一函数生成、键集
# 结构一致，此处锁调用数与函数内键数）。
if [ "$(grep -c '^write_infoplist_strings ' "$SH")" = 5 ] \
   && [ "$(grep -c 'printf ' "$SH")" -ge 8 ]; then
  ok "B34-3 InfoPlist.strings 五份生成（显示名+七键）"
else
  bad "B34-3 InfoPlist.strings 生成面漂移"
fi
# B34-4 entitlements 集 == 矩阵 B 级集：主 App 仅
# aps-environment=development；扩展为空集；禁区项
# （icloud-*/get-task-allow/application-groups）
# 在声明面零出现。
if has '<key>aps-environment</key><string>development</string>' "$ENT" \
   && [ "$(grep -c '<key>' "$ENT")" = 1 ] \
   && [ "$(grep -c '<key>' "$WENT")" = 0 ] \
   && ! grep -qi 'icloud\|get-task-allow\|application-groups' "$ENT" "$WENT" "$SH"; then
  ok "B34-4 entitlements 集与矩阵一致（主=aps / 扩展=空 / 禁区零）"
else
  bad "B34-4 entitlements 集漂移或禁区项混入"
fi
# B34-5 LiveOps 文件与构建接线：封装/属性/扩展三
# 文件在位，属性文件双目标（主 App 遍 + 扩展遍均
# 引用），扩展目标路径字符串在位。改判沿革
# （0.9.61 装机根治）：原预期「扩展产物入
# PlugIns/」已废——用户二分实测证 appex 一经捆
# 绑即整包拒装，交付包不再含 appex（编译保持、
# 入包由 BUNDLE_WIDGET_EXT 门控且现关，见 [52]
# INS52 组）；本条只锁编译接线与目标路径在位，
# 不再锁入包事实。
if [ -f "$LIVEOPS" ] && [ -f "$LIVEATTR" ] \
   && [ -f "$LIVEWIDGET" ] \
   && [ "$(grep -c 'MomentLiveOps.swift' "$SH")" -ge 18 ] \
   && [ "$(grep -c 'MomentLiveOpsAttributes.swift' "$SH")" -ge 20 ] \
   && has 'PlugIns/MomentLiveOpsWidget.appex' "$SH" \
   && has 'com.canopies.moment.liveops' MomentLiveOpsWidget-Info.plist; then
  ok "B34-5 LiveOps 三文件 + 双目标接线 + appex 编译接线（入包门控见 [52]）"
else
  bad "B34-5 LiveOps 接线不完整"
fi
# B34-6 挂点计数（§5.3 表）：start = 桥分发 1 +
# 驱动核 1 + 导出/导入 2；end = 桥 done 1 + 驱动
# finish 2 + 导出/导入 defer 2；update = 步进 1。
# 合计沿革：拆分 B12 后导出/导入挂点（start 2 /
# end 2）随 Library 迁 MomentLibrary.swift，
# 两计数改判四文件合计（同式求和、基数不变）。
if [ "$(grep -c 'MomentLiveOps.shared.start' "$BTOOLS" "$UITEST" "$SRC" "$LIBRARY" | awk -F: '{s+=$2} END {print s}')" = 4 ] \
   && [ "$(grep -c 'MomentLiveOps.shared.end' "$BTOOLS" "$UITEST" "$SRC" "$LIBRARY" | awk -F: '{s+=$2} END {print s}')" = 5 ] \
   && [ "$(grep -c 'MomentLiveOps.shared.update' "$UITEST")" = 1 ] \
   && has 'liveLongOpTools' "$BTOOLS"; then
  ok "B34-6 实况挂点计数与 §5.3 表一致（start 4 / end 5 / update 1）"
else
  bad "B34-6 实况挂点漂移"
fi
# B34-7 Diag 五式齐备（OPS live start/update/end/
# skip/grace）且节流常量 5s 与 staleDate 600 在位。
if has 'OPS live start' "$LIVEOPS" \
   && has 'OPS live update' "$LIVEOPS" \
   && has 'OPS live end' "$LIVEOPS" \
   && has 'OPS live skip' "$LIVEOPS" \
   && has 'OPS live grace' "$LIVEOPS" \
   && has 'addingTimeInterval(600)' "$LIVEOPS"; then
  ok "B34-7 OPS live Diag 五式 + staleDate 口径在位"
else
  bad "B34-7 OPS live Diag 不完整"
fi
# B34-8 BGTask 与通知面：注册点在 App.init、两
# handler 消费点（快照清理 / OPS 拉取）在位、桥
# 设置页通知开关接线。
if has 'MomentLiveOps.registerBackgroundTasks()' "$SRC" \
   && has 'pruneForBackground' "$LIVEOPS" \
   && has 'OpsDirectives.refreshInBackground' "$LIVEOPS" \
   && has 'bridge.notify' "$BSET" \
   && has 'MomentLiveOps.setNotifyEnabled' "$BSET"; then
  ok "B34-8 BGTask 注册/消费 + 通知开关在位"
else
  bad "B34-8 BGTask 或通知面缺失"
fi
# B34-9 语言包新键五份齐备（liveops.* 七键：
# 标题四键 + 实况设计批步名三键；+
# bridge.notify 两键，键数守恒由 [9] 另锁）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  for k in liveops.bridge_op liveops.export liveops.import \
           liveops.scenario liveops.done liveops.failed \
           liveops.running \
           bridge.notify bridge.notify_note; do
    grep -q "\"$k\"" "$f" || miss=1
  done
done
if [ "$miss" = 0 ]; then
  ok "B34-9 liveops/notify 键五语齐备"
else
  bad "B34-9 语言包新键缺份"
fi

echo "[35] MD 预览缓存失效单点（定案 fix_md_cache_stale.md）"
# MD35-1 失效单点：invalidateMdCache 定义恰一处，
# 且函数体内清树与复位 done 两写齐备（同点作废，
# 不变量：done 为真 ⟹ blocks 是 cacheText 的树）。
# 沿革：拆分 B12 后 invalidateMdCache 随
# BlockState 迁 MomentLibrary.swift，取段与
# 计数改指 $LIBRARY（锁内容不变）；mdKind/
# mdBlocks 本体（EditorModel）在 $SRC 不动。
SEG35A=$(awk '/func invalidateMdCache/{f=1} f{print} f&&/^    }$/{exit}' "$LIBRARY")
if [ "$(grep -c 'func invalidateMdCache' "$LIBRARY")" = 1 ] \
   && printf '%s' "$SEG35A" | grep -q 'mdCacheBlocks = \[\]' \
   && printf '%s' "$SEG35A" | grep -q 'mdCacheDone = false'; then
  ok "MD35-1 失效单点在位（定义 1 处，体内清树 + 复位 done 同点）"
else
  bad "MD35-1 失效单点缺失或体内两写不齐"
fi
# MD35-2 mdKind 失效路径经单点：段内含单点调用、
# 无散点直清；全文件经 block. 的散点直清/直复位
# 为零（mdBlocks 的回填写 = arr / = true 不在
# 此列——那是与命中口径成对的填充半边）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SEG35B=$(awk '/func mdKind/{f=1} f{print} f&&/^    }$/{exit}' "$EMODEL")
if printf '%s' "$SEG35B" | grep -q 'invalidateMdCache()' \
   && ! printf '%s' "$SEG35B" | grep -q 'mdCacheBlocks = \[\]' \
   && [ "$(( $(grep -c '\.mdCacheBlocks = \[\]' "$SRC") + $(grep -c '\.mdCacheBlocks = \[\]' "$LIBRARY") ))" = 0 ] \
   && [ "$(( $(grep -c '\.mdCacheDone = false' "$SRC") + $(grep -c '\.mdCacheDone = false' "$LIBRARY") ))" = 0 ]; then
  ok "MD35-2 mdKind 经失效单点（散点直写全仓为零）"
else
  bad "MD35-2 mdKind 未经单点或出现散点直写"
fi
# MD35-2 散点零残留沿革：拆分 B12 后散点直
# 写禁面扩至 $LIBRARY 同查（段内现行点式写
# 恒零、口径不变）。
# MD35-3 mdBlocks 命中/回填口径未动：命中仍以
# done 为凭、解析回填仍置 done（不变量消费半边）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SEG35C=$(awk '/func mdBlocks/{f=1} f{print} f&&/^    }$/{exit}' "$EMODEL")
if printf '%s' "$SEG35C" | grep -q 'block.mdCacheDone' \
   && printf '%s' "$SEG35C" | grep -q 'block.mdCacheDone = true'; then
  ok "MD35-3 mdBlocks 命中凭 done + 回填置 done 在位"
else
  bad "MD35-3 mdBlocks 命中/回填口径漂移"
fi

echo "[36] 文字大小真跟随防回潮（Dynamic Type 全量实装，impl_dynamic_type_full.md）"
# DT36-1 数字字面字号零回潮：四文件（主 App /
# 救援 / 桥设置 / 标题字段）内 .system(size:<数
# 字 与 UIFont.systemFont(ofSize:<数字 合计恒
# 为白名单 2——MomentApp.capsuleHeight 的行高
# delta 基准字体（未缩放 14 粗体 / 10 各
# 一：缩放基准本身不可缩放，否则 delta 恒
# 零）。跨行写法以 tr 合行后计数；新增字面字
# 号须先改走语义样式 / ScaledMetric / dynFont
# 并在此登记白名单理由。
# 改判注（fix_dynamic_type_follow，2026-11-27）：
# 「改走语义样式」一路已被 0.9.58 真机推翻——
# 语义样式面改系统字号纹丝不动；现行口径见
# [46]：SwiftUI 面一律喂点（编辑链 @Scaled
# Metric、根宿主链 FontHub 派生，fix_home_
# font_hub_follow 改判，见 DT46-7）、UIKit
# 面经 FontFactory + FontHub epoch 重刷。
# 本条只锁数字字面防回潮，机制锁在 [46]。
# 普查面沿革：拆分 B13 后 capsuleHeight 基
# 准字体随 EditorHeaderView 迁 MomentEditor-
# View.swift，普查文件集扩 $EVIEW 对应文件
# （白名单 2 处口径不变）。
DT_LIT=$(for f in MomentApp.swift MomentEditorView.swift MomentRescue.swift \
    MomentBridgeSettings.swift TitleTextField.swift; do
  tr '\n' ' ' < "$f"
done | grep -oE '\.system\(\s*size:\s*[0-9]|UIFont\.systemFont\(\s*ofSize:\s*[0-9]' \
  | wc -l | tr -d ' ')
if [ "$DT_LIT" = 2 ]; then
  ok "DT36-1 数字字面字号仅余胶囊高基准 2 处"
else
  bad "DT36-1 数字字面字号回潮（现 $DT_LIT 处，白名单 2）"
fi
# ── [36] 续：布局韧性（impl_dt_layout_resilience）──
# DT36-2 字形封顶全集：固定槽内的缩放字形一律封
# 顶至槽宽（min(同源度量, 槽宽)），槽与布局几何
# 不动。位点：min(f20,24)=菜单行/斜杠行图标（槽
# 24）、min(f22,34)=完成胶囊椭圆（槽 46、玻璃裁
# 切）、min(f22,30)=待办勾选（命中槽 44）、
# min(f16,24)=SetRow 图标、min(f17,28)=BackupRow
# 图标、min(f17,24)=双栏行图标、min(f15,28)=天气
# 可见性图标、min(f25,25)=手势图示。计数漂移 =
# 封顶位点增减，须同步报告白名单。
CAP_OK=1
for spec in 'min(f20, 24):2' 'min(f22, 34):1' \
  'min(f22, 30):1' 'min(f17, 24):1'; do
  tok=${spec%:*}; want=${spec#*:}
  [ "$(grep -cF "$tok" "$EVIEW")" = "$want" ] \
    || CAP_OK=0
done
# 计数改指沿革：拆分 B11 后设置族四位点随段迁
# MomentSettings.swift（SetRow/BackupRow 图标、
# 天气可见性图标、手势图示，段内各恰一），改自
# $SETVIEWS 计数；余四位点留 $SRC（计数不变）。
# 其后拆分 B13 后余四位点（菜单行/斜杠行图
# 标、完成胶囊、待办勾选、双栏行图标）随编
# 辑器视图族迁 MomentEditorView.swift，整
# 组改自 $EVIEW 计数（计数不变）。
for spec in 'min(f16, 24):1' 'min(f17, 28):1' \
  'min(f15, 28):1' 'min(f25, 25):1'; do
  tok=${spec%:*}; want=${spec#*:}
  [ "$(grep -cF "$tok" "$SETVIEWS")" = "$want" ] \
    || CAP_OK=0
done
if [ "$CAP_OK" = 1 ]; then
  ok "DT36-2 字形封顶全集在位（8 类槽封顶计数守恒）"
else
  bad "DT36-2 字形封顶位点漂移（见 impl_dt_layout_resilience 白名单）"
fi
# DT36-3 文字定高容器零残留：装缩放文字的定高帧
# 已全改最小高/胶囊生长——备份确认双钮（BackupView
# 段 minHeight 44 ×2、全文件 frame(height: 44)
# 零）、诊断日志页（DiagLogPage 段 minHeight 46
# 归零：原导出文字胶囊的生长式 minHeight 随胶囊
# 改图标钮退役——用户 2026-11-28 改判，图标钮定
# 尺寸 46 不装文字、形态由 [59] DL59 锁）、错误
# 徽章钮（minWidth/minHeight 36 胶囊、旧定尺寸零）。
BV36=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETVIEWS")
# 取段沿革：拆分 B4 后 DiagLogPage 迁 MomentDiagView
# .swift 且居文件尾——DL36 改自 $DIAGVIEW 抽至文件尾
# （尾锚 ListBlockView 留 $SRC、无对，语义不变）；
# EB36 随 ErrBadgeOverlay 改指 $DIAG。
DL36=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
EB36=$(awk '/^struct ErrBadgeOverlay/,/^final class DiagLog/' "$DIAG")
if [ "$(( $(grep -cF 'frame(height: 44)' "$SRC") + $(grep -cF 'frame(height: 44)' "$SETVIEWS") ))" = 0 ] \
   && [ "$(echo "$BV36" | grep -cF 'frame(minHeight: 44)')" = 2 ] \
   && [ "$(echo "$DL36" | grep -cF 'frame(minHeight: 46)')" = 0 ] \
   && [ "$(echo "$DL36" | grep -cF 'frame(height: 46)')" = 0 ] \
   && echo "$EB36" | grep -qF 'minWidth: 36, minHeight: 36' \
   && ! echo "$EB36" | grep -qF 'frame(width: 36, height: 36)'; then
  ok "DT36-3 文字定高容器全改生长式（钮/胶囊/徽章）"
else
  bad "DT36-3 文字定高容器有残留或生长式接线缺失"
fi
# DT36-4 列表标记同源缩放：MD 标记框 markerW =
# scaledBase × 1.125（间距账 J20-12 同步；
# scaledBase = FontFactory 按类别缩放的
# baseSize——fix_dynamic_type_follow 改判：旧
# 锚 baseSize 未含类别缩放、与已缩放的正文
# dynFont 脱档，现 em 账基字与正文同档）、编辑列
# 表标记框/嵌套缩进走 ScaledMetric（markerW /
# indentOrdered 在位、旧定宽 18/20 零残留）。
LB36=$(awk '/^struct ListBlockView/,/^struct GalleryBlockView/' "$BVIEWS")
# 沿革：拆分 B8 后 MD 支（scaledBase 定义与
# markerW 框）随 MdBlockView 迁 MomentMdViews
# .swift——首腿改指 $MDVIEWS、markerW 框计数
# 改判 $SRC+$MDVIEWS 合计恒 2（编辑列表 1 +
# MD 1，同行算术和式；锁内容不变）。
# 沿革（拆分 B9）：ListBlockView 随块视图余
# 族迁 MomentBlockViews.swift 且居新文件首
# 段——LB36 改自 $BVIEWS 取段、尾锚改新文件
# 内 GalleryBlockView（段内容不变）；markerW
# 框计数改判 $SRC+$BVIEWS+$MDVIEWS 合计恒 2
# （编辑列表 1 随迁 $BVIEWS + MD 1，同行算
# 术和式；锁内容不变）。
if [ "$(grep -cF 'scaledBase * 1.125' "$MDVIEWS")" = 1 ] \
   && [ "$(( $(grep -cF 'frame(width: markerW' "$SRC") + $(grep -cF 'frame(width: markerW' "$BVIEWS") + $(grep -cF 'frame(width: markerW' "$MDVIEWS") ))" = 2 ] \
   && [ "$(grep -cF 'frame(width: 18,' "$SRC")" = 0 ] \
   && [ "$(echo "$LB36" | grep -cF 'frame(width: 20')" = 0 ] \
   && echo "$LB36" | grep -qF 'indentOrdered'; then
  ok "DT36-4 列表标记框与缩进同源缩放（MD + 编辑列表）"
else
  bad "DT36-4 列表标记同源缩放缺失或旧定宽残留"
fi
# DT36-5 导出徽章盒同源缩放：盒随徽章字（caption2
# 同源 f34）缩放、旧定尺寸 34 零残留。
# 沿革：拆分 B13 后导出徽章随 EditorHeader-
# View 迁 MomentEditorView.swift，正腿改指
# $EVIEW、零残留腿改判两文件合计恒 0。
if [ "$(grep -cF 'frame(width: f34, height: f34)' "$EVIEW")" = 1 ] \
   && [ "$(( $(grep -cF 'frame(width: 34, height: 34)' "$SRC") + $(grep -cF 'frame(width: 34, height: 34)' "$EVIEW") ))" = 0 ]; then
  ok "DT36-5 导出徽章盒 f34 同源缩放"
else
  bad "DT36-5 导出徽章盒未同源或旧定尺寸残留"
fi
# DT36-6 面板/底表限高内滚三点：背景底表（实测
# 高回写 bgSheetH 段内 ≥3 处 + 帧高上限 视口
# − 28）、导出面板（exportPanelH 同机制 + 上限
# 视口 − 67）、链接表单（斜杠层 maxH 传入限高）。
# （取段沿革：拆分 B9 后 GalleryBlockView 随
# 块视图余族迁出 $SRC，HDR36 尾锚改 Editor-
# HeaderView 后下一段界 extension MemoItem
# ——段内容不变：bgSheetH 计数模式在两尾锚
# 间隔内恒零、普查在案。）
# 计数腿沿革：拆分 B13 后四计数腿（viewH-28
# /exportPanelH/viewH-67/linkFormPanel）随
# EditorView 迁 MomentEditorView.swift 改
# 指 $EVIEW（计数口径不变）。
HDR36=$(awk '/^struct EditorHeaderView/,/^extension MemoItem/' "$EVIEW")
if [ "$(echo "$HDR36" | grep -cF 'ui.bgSheetH')" -ge 3 ] \
   && [ "$(grep -cF 'ui.viewH - 28' "$EVIEW")" = 1 ] \
   && [ "$(grep -cF 'ui.exportPanelH' "$EVIEW")" -ge 3 ] \
   && [ "$(grep -cF 'ui.viewH - 67' "$EVIEW")" -ge 2 ] \
   && [ "$(grep -cF 'linkFormPanel(maxH: maxH)' "$EVIEW")" = 1 ]; then
  ok "DT36-6 限高内滚三点（底表/导出面板/链接表单）"
else
  bad "DT36-6 限高内滚接线缺失（底表/导出/链接表单）"
fi
# DT36-7 固定尺寸文字容器白名单计数锁：以下定尺
# 寸容器经盘点在册（理由见 impl_dt_layout_
# resilience §白名单）——216 菜单面板 ×2（行最小
# 高 + 内滚/自然高）、246 编辑菜单/导出面板 ×3
# （换行 + 内滚）、188 图文行 ×1（设计截断、全
# 文经编辑可达）、366 图库瓦 ×2（空态占位瓦
# 源行 ×1 + 图瓦源行 ×1；有图态添加瓦曾 +1、
# 2026-11-28 fix_gallery_skeleton_spawn 随瓦
# 形入口退役回 2、白名单同步见该报告）、救援
# 状态行键列 104 ×1（MomentRescue、键值换
# 行）。计数漂移须先改报告白名单再改此锁。
# （沿革：拆分 B9 后 188 图文行与 366 图库瓦
# 两类随块视图余族迁 MomentBlockViews
# .swift，两腿改指 $BVIEWS、计数不变。）
# （沿革：拆分 B13 后 216 菜单面板与 246 编
# 辑菜单/导出面板随编辑器视图族迁 Moment-
# EditorView.swift，两腿改指 $EVIEW。）
RS36=MomentRescue.swift
if [ "$(grep -cF 'frame(width: 216' "$EVIEW")" = 2 ] \
   && [ "$(grep -cF 'frame(width: 246' "$EVIEW")" = 3 ] \
   && [ "$(grep -cF 'frame(height: 188)' "$BVIEWS")" = 1 ] \
   && [ "$(grep -cF 'frame(height: 366)' "$BVIEWS")" = 2 ] \
   && [ "$(grep -cF 'frame(width: 104' "$RS36")" = 1 ]; then
  ok "DT36-7 固定尺寸文字容器白名单计数守恒（5 类在册）"
else
  bad "DT36-7 白名单计数漂移（先改 impl_dt_layout_resilience 白名单）"
fi
# ── [36] 续二：首页领地韧性补批（impl_dt_home_resilience）──
# DT36-8 标签 chip 定高改最小高（韧性批 §5 登记
# R-1，类 B 手法）：方卡 chip 两体 minHeight
# small ? 18 : 20、行卡 chip minHeight 18，
# 旧定高字面全文件零残留。Web 的 18/20 是行
# 高本体——默认档 minHeight 托底逐值不变，
# AX 档随字生长不被 glassControl 裁字。
if [ "$(grep -cF 'frame(minHeight: small ? 18 : 20)' "$HOMEF")" = 2 ] \
   && [ "$(grep -cF 'frame(minHeight: 18)' "$HOMEF")" = 1 ] \
   && [ "$(grep -cF 'frame(height: small ? 18 : 20)' "$HOMEF")" = 0 ] \
   && [ "$(grep -cF 'frame(height: 18)' "$HOMEF")" = 0 ]; then
  ok "DT36-8 首页标签 chip 三体最小高生长（18/20 托底）"
else
  bad "DT36-8 chip 最小高缺失或旧定高残留"
fi
# DT36-9 方卡图文区内容驱动下限（登记 R-2）：
# 文区 minHeight 78（默认档内容 ≈76.5 托底
# 恒 78、AX 随字生长、图区让位），旧定高
# 78 零残留；整卡 aspect 与列表交界账
# （22/16）不经此帧。
if [ "$(grep -cF 'frame(minHeight: 78)' "$HOMEF")" = 1 ] \
   && [ "$(grep -cF 'frame(height: 78)' "$HOMEF")" = 0 ]; then
  ok "DT36-9 方卡文区 minHeight 78 内容驱动"
else
  bad "DT36-9 方卡文区定高残留或最小高缺失"
fi

echo "[37] 标题提交同步冲刷（会话结束即提交点，定案 fix_title_commit_propagation.md）"
# TC37-1 提交点机制锁：commitTitle 函数体内标题
# 真变更分支只许同步冲刷（saveNow ×1）、不许再
# 走防抖（scheduleSave ×0）——S1 步 3 两遍确定
# 性回读旧标题的根源即提交走了 0.6s 防抖窗。
# 取段沿革：拆分 B13 后 commitTitle 随
# EditorHeaderView 迁 MomentEditorView
# .swift，CT37 取段改指 $EVIEW。
CT37=$(awk '/^private func commitTitle\(\) \{/,/^}/' "$EVIEW")
if [ "$(echo "$CT37" | grep -cF 'editor.saveNow()')" = 1 ] \
   && [ "$(echo "$CT37" | grep -cF 'editor.scheduleSave()')" = 0 ]; then
  ok "TC37-1 commitTitle 同步冲刷（saveNow ×1、防抖 ×0）"
else
  bad "TC37-1 commitTitle 提交路径漂移（须 saveNow 同步冲刷）"
fi
# TC37-2 漏斗守恒：commitTitle() 全文件恰 4 处
# （定义 1 + 调用 3：onEndEditing 会话结束 /
# closeEditor 退出 / 驱动 resign 动作）——标题
# 提交不许出现第二漏斗或漏斗外直写。
# 沿革：拆分 B13 后漏斗四处随 EditorHeader-
# View 迁 MomentEditorView.swift，计数改指
# $EVIEW（恰 4 不变）。
if [ "$(grep -cF 'commitTitle()' "$EVIEW")" = 4 ]; then
  ok "TC37-2 commitTitle 单漏斗（定义 1 + 调用 3）"
else
  bad "TC37-2 commitTitle 调用面漂移（期望定义 1 + 调用 3）"
fi
# TC37-3 正文流防抖不动：scheduleSave 函数体内
# 0.6s 防抖在位——本批只改标题提交点，不许以
# 缩短/删除防抖冒充根治（正文键入流口径不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SS37=$(awk '/^    func scheduleSave\(\) \{/,/^    }/' "$EMODEL")
if [ "$(echo "$SS37" | grep -cF '.now() + 0.6')" = 1 ]; then
  ok "TC37-3 scheduleSave 正文流防抖 0.6s 守恒"
else
  bad "TC37-3 scheduleSave 防抖口径漂移"
fi
# TC37-4 镜像不变量：Library.persist 内存储写
# （upsertMemoJson）恒先于内存镜像更新
# （memos[idx] = it）——桥回读读镜像，镜像只许
# 跟随写成功，不许在消费方或提交方提前刷新。
# 取段沿革：拆分 B12 后 persist 随 Library
# 迁 MomentLibrary.swift，PS37 改指
# $LIBRARY（段锚不变）。
PS37=$(awk '/^    func persist\(_ item: MemoItem\) \{/,/^    }/' "$LIBRARY")
U37=$(echo "$PS37" | grep -nF 'upsertMemoJson' | head -1 | cut -d: -f1)
M37=$(echo "$PS37" | grep -nF 'memos[idx] = it' | head -1 | cut -d: -f1)
if [ -n "$U37" ] && [ -n "$M37" ] && [ "$U37" -lt "$M37" ]; then
  ok "TC37-4 persist 镜像随写（upsert 先于 memos 更新）"
else
  bad "TC37-4 persist 镜像不变量漂移"
fi

echo "[38] 桥实况调度（原 impl_bridge_live_keepalive 连接态长驻口径退役，改判 fix_live_activity_scheduling：起落只归实际调用 + 静默窗 5s 收口 + 启动清扫）"
# B38-1 桥形态在属性同文件内扩：LiveOpKind 有
# bridge 枚举、opDetail 静态短记字段在位（双
# 目标同编同文件、类型全名不变）。
if has 'case bridge = "bridge"' "$LIVEATTR" \
   && has 'var opDetail: String = ""' "$LIVEATTR"; then
  ok "B38-1 桥会话形态（kind=bridge + opDetail 短记）"
else
  bad "B38-1 桥会话属性形态缺失"
fi
# B38-2 复用单栈：Activity.request 只许在封装
# start 一处单式（ActivityContent 形态）——
# 桥实况不许另起 request；调度段经 start 的
# kind: .bridge 起、判据本体是调度纯核心
# BridgeLiveScheduler（独立文件）。沿革：原
# 16.2 content / 16.1 旧式两式计数 2，2026-
# 11-30 target 抬 17 退役旧式后改判 1（单点判
# 据不变、更严）；同日 fix_live_activity_
# scheduling 改判第三腿：bridgeLiveSync 同步
# 段退役、改锁调度纯核心在位（PRES 等量）。
if [ "$(grep -c 'Activity.request' "$LIVEOPS")" = 1 ] \
   && has 'kind: .bridge' "$LIVEOPS" \
   && has 'struct BridgeLiveScheduler' "$LACT"; then
  ok "B38-2 桥实况复用 LiveOps 单栈（request 单点 + 调度纯核心）"
else
  bad "B38-2 桥实况另起实况栈或调度核心缺失"
fi
# B38-3 起落单点（改判 fix_live_activity_
# scheduling）：旧连接态收敛 syncBridgeLive
# 的定义/调用形态（syncBridgeLive(）全仓零残
# 留（沿革注释提名不计）；起落只在三处——协
# 调器 setState 段含会话终局收口恰 1、分发器
# dispatch 段含工作 began/ended 各恰 1（入
# 口/done 出口）。
SEG38A=$(awk '/private func setState/,/^    }/' "$BRIDGE")
SEG38B=$(awk '/func dispatch/,/let ctx/' "$BTOOLS")
if [ "$(grep -c 'syncBridgeLive(' "$BRIDGE" "$LIVEOPS" | awk -F: '{s+=$2} END {print s}')" = 0 ] \
   && [ "$(echo "$SEG38A" | grep -c 'bridgeSessionEnded()')" = 1 ] \
   && [ "$(echo "$SEG38B" | grep -c 'bridgeWorkBegan')" = 1 ] \
   && [ "$(echo "$SEG38B" | grep -c 'bridgeWorkEnded()')" = 1 ]; then
  ok "B38-3 桥实况起落单点（终局收口 + 分发入出钩子 + 旧收敛零残留）"
else
  bad "B38-3 桥实况起落点漂移"
fi
# B38-4 成对量测面：驻留行（dur/socket/live）
# 起表点 + 桥实况起（带触发工作名）/止（带原
# 因）/不可用 Diag 三行在位——无量测不宣称改
# 善的证据面。改判沿革：止行旧式 end state=
# （连接态词）随调度改判为 end reason=（idle-
# timeout/session-end/sweep），PRES 等量。
if has 'BRIDGE bg return dur=' "$BRIDGE" \
   && has 'backgroundAt = Date()' "$BRIDGE" \
   && has 'BRIDGE live start tool=' "$LIVEOPS" \
   && has 'BRIDGE live end reason=' "$LIVEOPS" \
   && has 'BRIDGE live unavailable' "$LIVEOPS"; then
  ok "B38-4 驻留成对量测 + 桥实况起止 Diag 在位"
else
  bad "B38-4 桥实况量测 Diag 缺失"
fi
# B38-5 边界守恒：宽限到期不打桥实况 waiting
# （expireGrace 段含 bridgeLiveId 跳过）；连通
# 路径（connectNow→handleSocketDown 段）零
# MomentLiveOps 引用——连接不启动不续命实况、
# 实况起落不改变连通语义。
SEG38C=$(awk '/private func expireGrace/,/^    }/' "$LIVEOPS")
SEG38D=$(awk '/private func connectNow/,/private func handleSocketDown/' "$BRIDGE")
if [ "$(echo "$SEG38C" | grep -c 'bridgeLiveId')" -ge 1 ] \
   && [ "$(echo "$SEG38D" | grep -c 'MomentLiveOps')" = 0 ]; then
  ok "B38-5 宽限跳过桥实况 + 连通路径零实况依赖"
else
  bad "B38-5 桥实况边界守恒漂移"
fi
# B38-6 呈现与文案：Widget 锁屏面读 opDetail
# （空则不呈现）；会话标题键五语齐备（键数守
# 恒由 [9] 另锁 429）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  grep -q '"liveops.bridge_session"' "$f" || miss=1
done
if has 'opDetail' "$LIVEWIDGET" && [ "$miss" = 0 ]; then
  ok "B38-6 指纹短记呈现 + 会话标题键五语齐备"
else
  bad "B38-6 桥实况呈现面或语言键缺失"
fi

echo "[39] iPad 大屏贴合新 8 项（定案 impl_ipad_fit8.md）"
# IPAD39-1 底表 600 同口径三点：备份确认底表与
# bgSheet 在主文件各一处 maxWidth 600、WatchdogBar
# 在救援文件一处——三者同为宽屏收窄居中口径，任一
# 漂移即破 iPad 贴合账。
# 沿革：拆分 B11 后备份确认底表随 BackupView
# 迁 MomentSettings.swift，600 计数改判
# $SRC+$SETVIEWS 合计恒 2（照 SA78-2 合计式）。
# 再沿革：拆分 B13 后 bgSheet 一处随 Editor-
# View 迁 MomentEditorView.swift，计数改判
# 三文件合计恒 2（同式）。
if [ "$(( $(grep -c 'frame(maxWidth: 600)' "$SRC") + $(grep -c 'frame(maxWidth: 600)' "$SETVIEWS") + $(grep -c 'frame(maxWidth: 600)' "$EVIEW") ))" = 2 ] \
   && [ "$(grep -c 'frame(maxWidth: 600)' "$RESCUE")" = 1 ]; then
  ok "IPAD39-1 底表 600 同口径（确认底表/bgSheet/WatchdogBar）"
else
  bad "IPAD39-1 底表 600 口径漂移（主文件+设置文件须 2、救援文件须 1）"
fi
# IPAD39-2 斜杠面板宽公式守恒：内容量测钳
# [220, 360] 且参与 viewW−24 同式（Web render.rs
# 移植式、定义单点）。
# 沿革：拆分 B13 后斜杠公式随 EditorView 迁
# MomentEditorView.swift，两腿改指 $EVIEW。
if has 'min(360, max(220, maxContent + 12' "$EVIEW" \
   && [ "$(grep -c 'func slashPanelWidth' "$EVIEW")" = 1 ]; then
  ok "IPAD39-2 斜杠面板宽钳 [220,360] 公式单点守恒"
else
  bad "IPAD39-2 斜杠面板宽公式漂移或定义多点"
fi
# IPAD39-3 编辑正文 1440 居中守恒：单列与双栏
# flow 两形态各一处 maxWidth 1440（frame 默认横
# 居中），缺一即某种形态在大屏全宽拉伸。
# 沿革：拆分 B13 后两形态随 EditorView 迁
# MomentEditorView.swift，计数改指 $EVIEW。
if [ "$(grep -c 'maxWidth: 1440' "$EVIEW")" = 2 ]; then
  ok "IPAD39-3 编辑正文 maxWidth 1440 双形态在位"
else
  bad "IPAD39-3 编辑正文 1440 上限漂移（须恰 2 处）"
fi
# IPAD39-4 浮层菜单锚块 + 视口钳制：panelLeftX
# 左缘钳制式单点（锚栏左缘、两侧 12）；上下翻转
# 式（越底改上方、顶钳 12）卡菜单/块菜单各一处。
# 沿革：拆分 B13 后菜单层随 EditorView 迁
# MomentEditorView.swift，两腿改指 $EVIEW。
if has 'min(max(x, 12), max(12, viewW - panelW - 12))' "$EVIEW" \
   && [ "$(grep -c '> geo.size.height - 12' "$EVIEW")" = 2 ]; then
  ok "IPAD39-4 菜单锚块定位 + 视口钳制/翻转双层守恒"
else
  bad "IPAD39-4 菜单锚定或视口钳制漂移"
fi
# IPAD39-5 DiagLogPage 设计形态：日志卡全宽全高
# 帧（段内 ≥1）+ 页眉 46 命中方成对（段内恰
# 2 = 返回钮 + 导出图标钮，用户 2026-11-28 改
# 判导出由文字胶囊改图标、与返回同形态）——宽
# 屏批刻意排除的全宽形态，不许被收窄居中批误伤。
# （取段沿革：拆分 B4 改指 $DIAGVIEW。）
SEG39=$(awk '/^struct DiagLogPage/,/func exportAll/' "$DIAGVIEW")
if [ "$(echo "$SEG39" | grep -c 'maxWidth: .infinity, maxHeight: .infinity')" -ge 1 ] \
   && [ "$(echo "$SEG39" | grep -c 'width: 46, height: 46')" = 2 ]; then
  ok "IPAD39-5 DiagLogPage 全宽日志卡 + 页眉 46 钮成对守恒"
else
  bad "IPAD39-5 DiagLogPage 形态漂移（全宽卡或页眉钮）"
fi
# IPAD39-6 备份 toast 全宽条 Web 口径：Web
# .backup-toast 引用恰 2 处（首页撤销条 C-A1 +
# 备份页 toast S4）——同组件两实例、全宽条形态
# 的出处锚，任一改回居中胶囊即丢锚。
# 沿革：拆分 B11 后备份页 toast 引用随
# BackupView 迁 MomentSettings.swift，计数
# 改判两文件合计恒 2（照 SA78-2 合计式）。
if [ "$(( $(grep -c 'Web .backup-toast' "$HOMEF") + $(grep -c 'Web .backup-toast' "$SETVIEWS") ))" = 2 ]; then
  ok "IPAD39-6 全宽 toast 条 Web 口径双实例守恒"
else
  bad "IPAD39-6 toast 全宽条口径漂移（Web 引用须恰 2）"
fi
# IPAD39-7 系统呈现面：选图走 PHPicker 两个
# representable、文件走 fileImporter、分享走
# UIActivityViewController——iPad 上均为系统居
# 中卡形态，App 侧不自绘弹窗几何（禁区 Photos-
# Picker 由 [2] 另锁）。
# （沿革：拆分 B11 后 fileImporter 一处随
# BackupView 迁 MomentSettings.swift，该腿
# 改判两文件合计 ≥2，照 SA78-2 合计式。）
# （再沿革：拆分 B13 后 fileImporter 两处随
# 编辑器视图族迁 MomentEditorView.swift，
# 该腿改判三文件合计 ≥2，同式。）
# B16 沿革：PHPicker 两 representable 随
# 选图器族迁 $IMGV，该腿改指（恰 2 不变）。
if [ "$(grep -c 'PHPickerViewController(configuration' "$IMGV")" = 2 ] \
   && [ "$(( $(grep -c 'fileImporter(isPresented' "$SRC") + $(grep -c 'fileImporter(isPresented' "$SETVIEWS") + $(grep -c 'fileImporter(isPresented' "$EVIEW") ))" -ge 2 ] \
   && [ "$(grep -c 'UIActivityViewController(' "$SRC")" -ge 1 ]; then
  ok "IPAD39-7 系统 sheet/PHPicker 呈现面守恒（系统居中卡）"
else
  bad "IPAD39-7 系统呈现面漂移（PHPicker/fileImporter/分享）"
fi
# IPAD39-8 命中尺寸不随屏放大：页眉/页头钮的
# 46×46 命中方全文件恰 8 处——命中贴合手指不
# 贴屏幕，iPad 同值；计数漂移须先改 impl_
# ipad_fit8.md 第 8 项账再改本锁。沿革：原 7
# 处（返回/关闭类），2026-11-28 DiagLogPage
# 导出改图标钮（与返回同形态成对）新增 1 处，
# 账已先行改至 8（fix_diaglog_header_
# spacing.md）。沿革：拆分 B4 后其中 2 处
# （视窗页返回/导出钮）随 DiagLogPage 迁
# $DIAGVIEW，计数改判两文件合计恒 8（照
# SA78-2 合计式，不增棘轮存量）。再沿革：
# 拆分 B11 后其中 1 处（ChromeView 返回钮）
# 随设置段迁 $SETVIEWS，计数改判三文件合
# 计恒 8（同式）。再沿革：拆分 B13 后其中
# 5 处（页头钮族）随编辑器视图族迁 Moment-
# EditorView.swift，计数改判四文件合计恒
# 8（同式）。
if [ "$(( $(grep -c 'width: 46, height: 46' "$SRC") + $(grep -c 'width: 46, height: 46' "$DIAGVIEW") + $(grep -c 'width: 46, height: 46' "$SETVIEWS") + $(grep -c 'width: 46, height: 46' "$EVIEW") ))" = 8 ]; then
  ok "IPAD39-8 命中 46 方八处守恒（不随屏放大）"
else
  bad "IPAD39-8 命中 46 方计数漂移（须恰 8，先改 fit8 账）"
fi

echo "[40] 备份小批（BK-1 契约拆分 / BK-2 死字段清理 / BK-3 toast 后移，定案 impl_backup_tail.md）"
# BK40-1 成败/计数契约拆分结构锁：ImportOutcome
# 单定义；commitStagedImport 体内 ok:false 记录
# 恰 2（AUD-C-01 lib 守卫 + importBackup 的
# catch；0.9.62 沿革——原「只许 catch 一处」随
# lib==nil 如实失败守卫新增第二记账点）、
# .failure 出口恰 3（writeBlocked + lib 守卫 +
# catch）、.success 出口恰 1；提交点（importOk
# = true）恒先于 reload——计数与重载不许再进
# 成败域（边沿 A/B 根治）。
# 取段沿革：拆分 B12 后 commitStagedImport
# 与 ImportOutcome 随 Library 迁
# MomentLibrary.swift，CSI40 取段与契约计
# 数改指 $LIBRARY（段锚与基数不变）。
CSI40=$(awk '/^    func commitStagedImport\(\) -> ImportOutcome \{/,/^    \}$/' "$LIBRARY")
OKT40=$(echo "$CSI40" | grep -nF 'importOk = true' | head -1 | cut -d: -f1)
RLD40=$(echo "$CSI40" | grep -nF 'try reload(lib: lib)' | head -1 | cut -d: -f1)
if [ "$(grep -c 'enum ImportOutcome' "$LIBRARY")" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'recordOp(kind: "import", ok: false')" = 2 ] \
   && [ "$(echo "$CSI40" | grep -cF 'return .failure')" = 3 ] \
   && [ "$(echo "$CSI40" | grep -cF 'return .success(stats: stats)')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'IMPORT stats unparsed')" = 1 ] \
   && [ -n "$OKT40" ] && [ -n "$RLD40" ] && [ "$OKT40" -lt "$RLD40" ]; then
  ok "BK40-1 ImportOutcome 契约拆分（成败单点、计数/重载出成败域）"
else
  bad "BK40-1 ImportOutcome 契约漂移（成败与计数重新耦合）"
fi
# BK40-2 stageImport 只回校验成败 + stagedStats
# 死字段零残留：stage 体内 validateBackup 在位、
# parseStats 零命中（计数不再作判据）；字段名全
# 文件零命中（BK-2 清理验收，退役即零残留）。
# 取段/合计沿革：拆分 B12 后 stageImport 随
# Library 迁 MomentLibrary.swift，STG40 改
# 指 $LIBRARY；stagedStats 零残留和式增
# $LIBRARY 项（恒 0、口径不变）。
STG40=$(awk '/^    func stageImport\(from picked: URL\) -> Bool \{/,/^    \}$/' "$LIBRARY")
if [ "$(echo "$STG40" | grep -cF 'validateBackup')" = 1 ] \
   && [ "$(echo "$STG40" | grep -cF 'parseStats')" = 0 ] \
   && [ "$(( $(grep -c 'stagedStats' "$SRC") + $(grep -c 'stagedStats' "$SETVIEWS") + $(grep -c 'stagedStats' "$LIBRARY") ))" = 0 ]; then
  ok "BK40-2 stageImport 回 Bool + stagedStats 零残留"
else
  bad "BK40-2 stageImport 契约或 stagedStats 残留漂移"
fi
# BK40-3 导出 toast 锚点后移：BackupView 段内
# ShareSheet 的 onComplete 恰 1 处；status.shared
# 在段内恰 2 处（opMessage 记录口径 + onComplete
# toast），确认底表段内零命中（生成成功不再即时
# 报「文件已分享」，BK-3）。
BV40=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETVIEWS")
SHT40=$(awk '/private var backupConfirmSheet/,/^    private func showToast/' "$SETVIEWS")
if [ "$(echo "$BV40" | grep -cF 'ShareSheet(url: url, onComplete:')" = 1 ] \
   && [ "$(echo "$BV40" | grep -cF '"status.shared"')" = 2 ] \
   && [ "$(echo "$SHT40" | grep -cF '"status.shared"')" = 0 ]; then
  ok "BK40-3 toast 锚分享完成（onComplete 单点、底表零即时 toast）"
else
  bad "BK40-3 toast 锚点漂移（回生成点或 onComplete 缺失）"
fi
# BK40-4 计数未知成功路 + 重载失败提示接线：
# 确认底表段内 ImportOutcome 分支与无计数成功
# 文案（复用 backup.hist_restored）在位；commit
# 体内重载失败 Diag + notice 键在位。
if [ "$(echo "$SHT40" | grep -cF 'case .success(let stats)')" = 1 ] \
   && [ "$(echo "$SHT40" | grep -cF 'Lang.t("backup.hist_restored")')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'notice.import_reload_failed')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF '导入后重载失败')" = 1 ]; then
  ok "BK40-4 计数未知走无计数成功文案 + 重载失败 Diag/notice 接线"
else
  bad "BK40-4 计数未知分支或重载失败提示缺失"
fi
# BK40-5 lib == nil 如实失败锁（AUD-C-01）：
# stageImport/commitStagedImport 两函数体内
# 可选链（lib?.）零命中 + guard let lib 各
# 恰 1——库未打开时禁假成功（校验假过 / 导
# 入假成功弹 toast），与 exportZip 样板同口径。
if [ "$(echo "$STG40" | grep -c 'lib?\.')" = 0 ] \
   && [ "$(echo "$CSI40" | grep -c 'lib?\.')" = 0 ] \
   && [ "$(echo "$STG40" | grep -cF 'guard let lib else')" = 1 ] \
   && [ "$(echo "$CSI40" | grep -cF 'guard let lib else')" = 1 ]; then
  ok "BK40-5 导入两面 lib 守卫（可选链零命中 + 显式守卫各 1）"
else
  bad "BK40-5 导入 lib 守卫漂移（可选链回潮或守卫缺失）"
fi

echo "[41] 桥呈现三项（定案 fix_bridge_presentation_trio.md；断言名 BRP40 沿设计，组号顺延——[40] 已被备份小批占用）"
# BRP40-1 回执写点单点：revokeOutcome 赋值恒 6
# （disconnectAndRevoke 收口段 4：pending /
# confirmed / unconfirmed ×2；清除点 2：
# beginPairing / finishPairing 置 nil）；吊销
# dataTask 的丢弃式空闭包零残留。
if [ "$(grep -c 'revokeOutcome =' "$BRIDGE")" = 6 ] \
   && [ "$(grep -c '_, _, _ in' "$BRIDGE")" = 0 ]; then
  ok "BRP40-1 吊销回执写点单点（赋值 6）+ 空闭包零残留"
else
  bad "BRP40-1 吊销回执写点漂移或空闭包回潮"
fi
# BRP40-2 Diag 三分行齐（confirmed / unconfirmed
# / skipped）+ 旧行 BRIDGE revoked via=app 在位
# （[16] B16-4 锁不破）。
if has 'BRIDGE revoke relay=confirmed' "$BRIDGE" \
   && has 'BRIDGE revoke relay=unconfirmed' "$BRIDGE" \
   && has 'BRIDGE revoke relay=skipped' "$BRIDGE" \
   && has 'BRIDGE revoked via=app' "$BRIDGE"; then
  ok "BRP40-2 吊销回执 Diag 三分行 + 旧行守恒"
else
  bad "BRP40-2 吊销回执 Diag 分行缺失"
fi
# BRP40-3 空集如实呈现：设置页已配对分支含
# bridge.scopes_none 渲染点；旧三元兜底式
# （空集断言成只读）零残留。
if has 'bridge.scopes_none' "$BSET" \
   && [ "$(grep -cF 'scopes.isEmpty ? Lang.t("bridge.scope_read")' "$BSET")" = 0 ]; then
  ok "BRP40-3 scopes 空集如实呈现 + 旧兜底零残留"
else
  bad "BRP40-3 scopes 空集呈现漂移或旧兜底回潮"
fi
# BRP40-4 规范集与派生单点：scopeUniverse 定义
# 恰 1、ungrantedScopes 派生在位；源头虚构兜底
# ?? ["read"] 全文件零残留（fail-closed 改判）。
if [ "$(grep -c 'static let scopeUniverse' "$BRIDGE")" = 1 ] \
   && has 'var ungrantedScopes' "$BRIDGE" \
   && [ "$(grep -cF '?? ["read"]' "$BRIDGE")" = 0 ]; then
  ok "BRP40-4 scopeUniverse 单点 + 未授派生 + 兜底改判守恒"
else
  bad "BRP40-4 scope 规范集/派生漂移或虚构兜底回潮"
fi
# BRP40-5 reason 留存单点：lastStateReason 赋值
# 恒 1（setState 内；声明行口径不计入本式）。
if [ "$(grep -c 'lastStateReason = ' "$BRIDGE")" = 1 ]; then
  ok "BRP40-5 lastStateReason 留存单点（setState）"
else
  bad "BRP40-5 lastStateReason 写点漂移（须恰 1）"
fi
# BRP40-6 reason 映射四路：network 两 token /
# timeout 两 token / unknown 兜底键 / 仅
# {backoff, connecting} 带因的门，两 token 对
# 与三键须齐在 stateReasonKey 派生处。
if has '"receive_error", "send_error"' "$BRIDGE" \
   && has '"heartbeat_timeout", "probe_timeout"' "$BRIDGE" \
   && has '"bridge.reason_network"' "$BRIDGE" \
   && has '"bridge.reason_timeout"' "$BRIDGE" \
   && has '"bridge.reason_unknown"' "$BRIDGE" \
   && has 'linkState == "backoff"' "$BRIDGE" \
   && has 'linkState == "connecting"' "$BRIDGE"; then
  ok "BRP40-6 reason 映射四路 + 状态门守恒"
else
  bad "BRP40-6 reason 映射漂移（token 对/兜底键/状态门）"
fi
# BRP40-7 五语 8 新键逐包齐 + 五包键数互等
# （绝对总数由 [9] 单点另锁，避免并行批次各写
# 一个数打架；本批对账见 fix_bridge_
# presentation_trio.md 落码节）。
miss=0
for f in ../../web/lang/zh-CN.json ../../web/lang/zh-TW.json \
         ../../web/lang/en-US.json ../../web/lang/ja-JP.json \
         ../../web/lang/ko-KR.json; do
  for k in bridge.revoke_pending bridge.revoke_confirmed \
           bridge.revoke_unconfirmed bridge.scopes_none \
           bridge.scopes_ungranted bridge.reason_network \
           bridge.reason_timeout bridge.reason_unknown; do
    grep -q "\"$k\"" "$f" || miss=1
  done
done
if [ "$miss" = 0 ] && python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
counts = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        counts.append(len(json.load(f)))
sys.exit(0 if len(set(counts)) == 1 else 1)
PYEOF
then
  ok "BRP40-7 五语 8 新键逐包齐 + 五包键数互等"
else
  bad "BRP40-7 桥呈现新键缺失或五包键数不齐"
fi

echo "[42] SVG 解码分流（P2-7 根治，定案 fix_svg_image_page.md）"
# SVG42-1 嗅探汇合点单点：isSvgData 定义在光栅
# 文件恰 1 处；ImageLoader.publish 段内嗅探调
# 用 / 光栅化调用 / 管线汇合调用各恰 1——
# fileId/URL 两路只许经 publish 汇合分流，不
# 许两路各备一份。沿革：原锁 decodeImage( 恒
# 2 行（定义 + 汇合点调用）；审计批 3 解码管
# 线收口后 decodeImage 整体退役、汇合点改
# MediaDecode.image(（全文件恰 1、即 publish
# 内），单汇合点不变量不变、符号随机制迁移。
# 拆分 B6 沿革：publish 随媒体解码族迁
# MomentMediaDecode.swift，PUB42 取段源与
# MediaDecode.image( 全文件计数改指 $MDEC
# （锁内容不变）；decodeImage 恒零仍查 $SRC。
PUB42=$(awk '/private func publish\(data: Data\?/,/^    }/' "$MDEC")
if [ -f "$SVGR" ] \
   && [ "$(grep -c 'func isSvgData' "$SVGR")" = 1 ] \
   && [ "$(echo "$PUB42" | grep -cF 'isSvgData(data)')" = 1 ] \
   && [ "$(echo "$PUB42" | grep -cF 'SvgRasterizer.shared.rasterize')" = 1 ] \
   && [ "$(echo "$PUB42" | grep -cF 'MediaDecode.image(')" = 1 ] \
   && [ "$(grep -cF 'MediaDecode.image(' "$MDEC")" = 1 ] \
   && [ "$(grep -cF 'decodeImage(' "$SRC")" = 0 ]; then
  ok "SVG42-1 内容嗅探单汇合点（两路共用 publish 分流）"
else
  bad "SVG42-1 嗅探分流点漂移（须单汇合点、两路共用）"
fi
# SVG42-2 光栅化器沙箱语义锁：SVG-as-image 口
# 径两件——禁脚本（allowsContentJavaScript =
# false）与 baseURL: nil（外部资源无基可解）
# 字面在位，任一漂移即破沙箱等价性。
if has 'allowsContentJavaScript = false' "$SVGR" \
   && has 'baseURL: nil' "$SVGR"; then
  ok "SVG42-2 光栅化沙箱语义（禁脚本 + baseURL nil）"
else
  bad "SVG42-2 光栅化沙箱语义漂移"
fi
# SVG42-3 判图守恒锁：名扩展集仍含 svg（判图
# 对账面 attIsImage 未被分流改动）；入口计数
# 改判（fix_image_tap_regression 沿革）：五入
# 口原直赋 editor.imageTarget 已收口路由单点，
# 计数改锁 editor.presentImagePage 调用恰 5
# （图块/gallery/附件整幅/文件行分发/图文卡图
# 区），防入口分流补丁混入的意图不变。
# 沿革二（fix_image_area_tap_matrix）：五入口
# 中四面（图块/gallery 瓦/附件整幅/图文两形
# 态）收口 MomentImageFace.swift 的 Editor-
# Model 扩展入口（扩展内无 editor. 前缀），
# 主文件只剩文件行分发 1 处——计数改跨文件
# 求和恒等（合计仍 5 = 主文件 1 + 新文件
# 4；逐面归属由 [70] TP70-1 点名普查锁、
# 强于本计数），任一面绕行/新增入口即红。
# 沿革三（拆分 B9）：主文件仅剩的文件行分
# 发 1 处随 AttachmentBlockView 迁 Moment-
# BlockViews.swift，求和扩 $BVIEWS 项（合
# 计仍 5 = 主文件 0 + $BVIEWS 1 + 面文件
# 4；同行算术和式，锁内容不变）。
if has '"bmp", "svg", "avif", "heic", "heif"' "$HOMEF" \
   && [ "$(( $(grep -c 'editor\.presentImagePage(' "$EMODEL") + $(grep -c 'editor\.presentImagePage(' "$BVIEWS") + $(grep -c 'presentImagePage(' "$FACE") ))" = 5 ]; then
  ok "SVG42-3 判图守恒（扩展集含 svg、路由单点入口跨文件合计恰 5）"
else
  bad "SVG42-3 判图口径或图片页入口计数漂移"
fi
# SVG42-4 构建名单锁：MomentSvgRaster.swift 在
# build-app2.sh 内 ≥21 处（20 遍次级输入 + 自
# 身 primary 遍），且 svg_raster.o 进链接行。
if [ "$(grep -c 'MomentSvgRaster.swift' "$SH")" -ge 21 ] \
   && has 'svg_raster.o' "$SH"; then
  ok "SVG42-4 光栅文件在构建名单（多遍 + primary + 链接）"
else
  bad "SVG42-4 光栅文件构建名单缺失"
fi
# SVG42-5 呈现守恒锁：ZoomableImageView fit 基
# 准 min(fitScale, 1)（小图不放大口径）字面未
# 动——本批靠 scale 回填使 image.size = 自然
# 尺寸、呈现公式零改动；缩放上限式与可用区公
# 式已分别由 K22-2 与图片页可用高检查锁定，
# 此处不重复立项（定案 §5 口径）。
# 取段沿革：拆分 B16 后该式随 Zoomable-
# ImageView 迁 $IMGV，本腿改指（锁内容不变）。
if has 'let base = min(fitScale, 1)' "$IMGV"; then
  ok "SVG42-5 fit 基准守恒（min(fitScale, 1)，呈现零改动）"
else
  bad "SVG42-5 fit 基准式漂移（呈现口径被动）"
fi

echo "[43] 编辑回路 E1（组字守卫/智能前缀/原子退格/斜杠守卫集/粘贴守卫/标题 Esc，定案 impl_editor_loop_e1.md / 审计 F-01/F-02/F-08/M-01/M-02/m-01）"
# E43-1 组字守卫位置锁（F-01）：didChange 段内
# marked 守卫必须在 runs 写模型之前（守卫在后 =
# 中间态已入模型，等于没守）。沿革：拆分 B10
# 后 textViewDidChange 随 BlockTextView 迁
# MomentEditorText.swift，取段改指 $ETEXT（锁
# 内容不变）。
E43SEG_DIDCHANGE=$(awk '/func textViewDidChange/ {f=1} f {print} f && /^        }$/ {exit}' "$ETEXT")
E43_ORDER=$(echo "$E43SEG_DIDCHANGE" | awk '/guard tv.markedTextRange == nil else \{ return \}/{g=NR} /parent.block.runs/{r=NR} END{print (g>0 && r>0 && g<r) ? 1 : 0}')
if [ "$E43_ORDER" = 1 ]; then
  ok "E43-1 组字守卫在 runs 入模型之前（F-01）"
else
  bad "E43-1 组字守卫缺失或位置漂移"
fi
# E43-2 智能前缀（F-02）：匹配函数定义恰 1、尾
# 扫定义 + 调用点合计恰 11、四类分派齐备。调
# 用点沿革：原六点（didChange/insertLines/
# splitBlock/mergeBlockBackward/mergeListItem-
# Backward 两出口）+ B-05 前向合并四点（merge-
# BlockForward 尾一、mergeListItemForward 三
# 出口，见 [58] FD 组）。计数沿革：拆分 B10
# 后 didChange 调用点随 BlockTextView 迁
# MomentEditorText.swift，调用点计数改判
# $SRC+$ETEXT 合计恒 11（同行算术和式；定义
# 与尾扫取段仍在 $SRC，锁内容不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
E43SEG_SMART=$(awk '/func applySmartPrefixIfNeeded/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if [ "$(grep -c 'func smartPrefixMatch' "$EMODEL")" = 1 ] \
  && [ "$(( $(grep -c 'applySmartPrefixIfNeeded' "$EMODEL") + $(grep -c 'applySmartPrefixIfNeeded' "$ETEXT") ))" = 11 ] \
  && [ "$(echo "$E43SEG_SMART" | grep -c 'case .divider')" = 1 ] \
  && [ "$(echo "$E43SEG_SMART" | grep -c 'case .heading')" = 1 ] \
  && [ "$(echo "$E43SEG_SMART" | grep -c 'case .quote')" = 1 ] \
  && [ "$(echo "$E43SEG_SMART" | grep -c 'case .todo')" = 1 ]; then
  ok "E43-2 智能前缀匹配 + 尾扫调用点普查（11） + 四类分派（F-02）"
else
  bad "E43-2 智能前缀构造漂移"
fi
# E43-3 原子退格（F-08）：选中态声明恰 1、顶层
# 与列表首项两支各恰 1 处赋值、Diag 行恰 2。
# 沿革：拆分 B14 后四腿随 EditorModel 迁
# MomentEditorModel.swift，全腿改指 $EMODEL
# （锁内容不变）。
if [ "$(grep -c '@Published var selectedBlockId' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'selectedBlockId = prev.id' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'selectedBlockId = blocks\[li - 1\].id' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'backspace before atomic' "$EMODEL")" = 2 ]; then
  ok "E43-3 原子前驱退格两支选中态 + Diag（F-08）"
else
  bad "E43-3 原子退格支缺失或漂移"
fi
# E43-4 斜杠守卫集（M-01）：updateSlash 段内
# heading/quote 排除各恰 1。
E43SEG_SLASH=$(awk '/func updateSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if [ "$(echo "$E43SEG_SLASH" | grep -c 'block.type != "heading"')" = 1 ] \
  && [ "$(echo "$E43SEG_SLASH" | grep -c 'block.type != "quote"')" = 1 ]; then
  ok "E43-4 斜杠守卫集含 heading/quote 排除（M-01）"
else
  bad "E43-4 斜杠守卫集漂移"
fi
# E43-5 粘贴块型守卫（M-02）：handlePaste 段内
# codeBlock 早退恰 1。
E43SEG_PASTE=$(awk '/func handlePaste\(block/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if [ "$(echo "$E43SEG_PASTE" | grep -c 'if block.type == "codeBlock" { return false }')" = 1 ]; then
  ok "E43-5 粘贴 codeBlock 守卫在位（M-02）"
else
  bad "E43-5 粘贴块型守卫缺失"
fi
# E43-6 标题 Esc 组字守卫（m-01）：TTF 组字态
# 声明 1 + 维护写点 2、handleEscape 标题支检查 1。
# 取段沿革：拆分 B13 后 handleEscape 随
# EditorHeaderView 迁 MomentEditorView
# .swift，E43SEG_ESC 取段改指 $EVIEW。
E43SEG_ESC=$(awk '/private func handleEscape/ {f=1} f {print} f && /^}$/ {exit}' "$EVIEW")
if [ "$(grep -c 'var composing = false' "$TFIELD")" = 1 ] \
  && [ "$(grep -c 'control.composing = f.markedTextRange != nil' "$TFIELD")" = 2 ] \
  && [ "$(echo "$E43SEG_ESC" | grep -c 'titleControl.composing')" = 1 ]; then
  ok "E43-6 标题 Esc 组字守卫（m-01）"
else
  bad "E43-6 标题 Esc 组字守卫漂移"
fi

echo "[44] 权限中心（impl_permission_center.md：声明矩阵运行时收口——状态真读/请求正道/本地网络探针/实况深链）"
PERMF=MomentPermissions.swift
# PC44-1 构建接线锁：MomentPermissions.swift 在
# build-app2.sh 内 ≥22 处（21 遍次级输入 + 自身
# primary 遍），permissions.o 两处（primary 输出
# + 链接行）。
if [ "$(grep -c 'MomentPermissions.swift' "$SH")" -ge 22 ] \
   && [ "$(grep -c 'permissions.o' "$SH")" -ge 2 ]; then
  ok "PC44-1 权限文件在构建名单（多遍 + primary + 链接）"
else
  bad "PC44-1 权限文件构建名单缺失"
fi
# PC44-2 状态真读锁：各框架状态读面在新文件内
# 各恰 1（通知走 getNotificationSettings 异步
# 读面；麦克风 recordPermission 读面 1——沿革：
# 原新旧两代读面合计 2，2026-11-30 target 抬
# 17 退役 AVAudioSession 旧代读面后改判 1；
# EventKit 日历/提醒两实体合计 2）。
if [ "$(grep -c 'getNotificationSettings' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'authorizationStatus(for: .video' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'authorizationStatus(for: .readWrite' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'authorizationStatus(for: .addOnly' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'recordPermission' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'canEvaluatePolicy' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'EKEventStore.authorizationStatus' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'areActivitiesEnabled' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'locManager.authorizationStatus' "$PERMF")" = 1 ]; then
  ok "PC44-2 权限页各项状态真读 API 在位（逐项恰一读面）"
else
  bad "PC44-2 状态真读 API 缺失或重复"
fi
# PC44-3 请求正道锁：请求 API 与权限项一一对
# 应、各恰 1（相册两路 requestAuthorization
# (for:) 合计恰 2；麦克风请求 API 1——沿革：
# 原新旧两代各 1 合计 2，2026-11-30 target
# 抬 17 退役旧代后改判 1；日历/提醒同批退役
# requestAccess(to:) 旧式、只留 fullAccess）。
if [ "$(grep -c 'requestWhenInUseAuthorization' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'requestAccess(for: .video' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'PHPhotoLibrary.requestAuthorization' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'requestRecordPermission' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'evaluatePolicy' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'requestFullAccessToEvents' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'requestFullAccessToReminders' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'NWBrowser' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'UNUserNotificationCenter.current()' "$PERMF")" = 2 ]; then
  ok "PC44-3 请求钮与框架请求 API 一一对应（各恰一）"
else
  bad "PC44-3 请求 API 对应关系漂移"
fi
# PC44-4 深链限定锁：openSettingsURLString 全
# App 仅权限文件 1 处（仅实况 (c) 类可用深链；
# 其余项一律页内请求/状态呈现）。
if [ "$(grep -c 'openSettingsURLString' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'openSettingsURLString' "$SRC")" = 0 ] \
   && [ "$(grep -c 'openSettingsURLString' "$LIVEOPS")" = 0 ]; then
  ok "PC44-4 系统设置深链仅限实况一类（全 App 恰一处）"
else
  bad "PC44-4 深链越界（非 (c) 类不得用深链代替请求）"
fi
# PC44-5 Diag 单点锁：请求结果行同式三处（通
# 用收口 / 定位委托回调 / 本地网络探针收口），
# 进页行恰 1；字号无裸字面（DT 口径：fix_
# dynamic_type_follow 改判——原「.system(size:
# 零」以语义样式为跟随通道，该通道已被真机推
# 翻；现全经 @ScaledMetric 喂点：.system(size:
# f 恰 4、数字字面 0，意图不变——无固定字号。
# 计数沿革：原 5 含文字胶囊 f13 一处，该胶囊
# 经 fix_permissions_feedback63 退役改图标标
# 示（字形走 frame 喂点、不经 .system(size:)），
# 故改判 4）。
# 改指（fix_search_text_font_factory）：权限页
# 常规档 4 面改走工厂出口，计数改按全形态合计
# ——原模式漏计 min( 形（基数 4 为少计），改指
# 后三式合计恰 5（工厂直形 3 + 工厂 min 形 1 +
# 裸 .system 粗体 1）；「无固定字号、字号全经
# 喂点」的锁意不变，数字字面 0 不变。
if [ "$(grep -c 'SET perm request kind=' "$PERMF")" = 3 ] \
   && [ "$(grep -c 'SET permissions enter' "$PERMF")" = 1 ] \
   && [ "$(( $(grep -c '\.system(size: f' "$PERMF") + $(grep -c 'FontFactory\.font(size: f' "$PERMF") + $(grep -c 'FontFactory\.font(size: min(f' "$PERMF") ))" = 5 ] \
   && [ "$(grep -cE '\.system\(size: [0-9]' "$PERMF")" = 0 ]; then
  ok "PC44-5 权限 Diag 单点（请求结果行 + 进页行）"
else
  bad "PC44-5 权限 Diag 打点漂移"
fi
# PC44-6 设置接线锁：权限子页在 Sub/导航/设置
# 行三处接线齐备（设置族侧；case 字面 2 处
# = Sub.id 映射 + 导航目标分派）。route 赋值
# 基数 1→2（U5 批增补：settings.view 注册面
# openPermissions 同体动作，与设置行同一赋值
# 本体、非新入口）。
# 沿革：拆分 B11 后三腿随设置段迁 Moment
# Settings.swift，改指 $SETVIEWS（锁内容不变）。
if [ "$(grep -c 'case .permissions:' "$SETVIEWS")" = 2 ] \
   && [ "$(grep -c 'PermissionsView()' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -c 'nav.route = .permissions' "$SETVIEWS")" = 2 ]; then
  ok "PC44-6 权限页设置族接线（枚举/导航/入口行）"
else
  bad "PC44-6 权限页接线缺失"
fi
# PC44-7 声明增补锁：日历/提醒四键 + Bonjour
# 服务在 plist 构造段在位；build 内 NSCalen-
# dars/NSReminders 字面各 4 行（plist 2 + 函
# 数 printf 2…函数按 locale 共用、与调用参数无
# 关），_moment._tcp 两处（plist + 探针）。
if [ "$(grep -c 'NSCalendars' "$SH")" = 4 ] \
   && [ "$(grep -c 'NSReminders' "$SH")" = 4 ] \
   && has 'NSBonjourServices' "$SH" \
   && [ "$(grep -c '_moment._tcp' "$SH")" = 1 ] \
   && [ "$(grep -c '_moment._tcp' "$PERMF")" = 1 ] \
   && [ "$(grep -c '\-65570' "$PERMF")" = 1 ]; then
  ok "PC44-7 日历/提醒声明 + Bonjour 服务 + 探针常量在位"
else
  bad "PC44-7 声明增补或探针常量漂移"
fi
# PC44-8 文案键锁：perm.* 48 键五包齐全，且新
# 文件内 Lang.t 引用的每个键五包都在（[9] 的
# 引用键检查只扫 MomentApp.swift，此处补扫新
# 文件；动态拼键 perm.item_/note_/status_ 以
# 前缀全集断言覆盖）。
if python3 - "$LANGDIR" "$PERMF" <<'PYEOF'
import json, re, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = []
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs.append(json.load(f))
perm = [k for k in packs[0] if k.startswith("perm.")]
if len(perm) != 48:
    sys.exit(1)
if any(set(p) != set(packs[0]) for p in packs):
    sys.exit(1)
src = open(sys.argv[2], encoding="utf-8").read()
used = set(re.findall(r'Lang\.t\(\s*"([^"]+)"', src))
sys.exit(0 if all(k in packs[0] for k in used) else 1)
PYEOF
then
  ok "PC44-8 perm.* 48 键五包齐 + 新文件引用键齐全"
else
  bad "PC44-8 perm.* 键缺失或引用键无包"
fi

echo "[45] 深色模式颜色单源（fix_dark_mode_full.md：正文显式前景/令牌归令/裸色字面普查）"
# DM45-1 裸色字面普查（机制锁）：MomentApp 代码行内
# (UIColor|Color)(red: 构造恒 6 行，逐个点名——
# T 工厂 2（memoBg 浅支/rgbOf 的 Color 支 + colorOf）
# 与 T 令牌定义 2（fillHighlightUI/fillAccent18UI）
# 与开屏艺术 2（NativeMomentSplash 开屏底深浅）；
# UIColor(red: 恒 3 行（memoBg 浅支 + 两令牌定义）；
# 子锚 35/31 各恒 1（开屏底一对的红分量）。
# 改判沿革（fix_splash_flash_sequence）：开屏画布
# 迁出主文件，其 splashColor 字面对（旧白名单的另
# 2 行）随迁并在开屏文件单源化为 UIColor 动态对
# ——开屏文件侧另锁：Color(red: 恒 2（即 UIColor
# 两行，子串同计）、UIColor(red: 恒 2、35 恒 1、
# 31 恒 2（深支红绿两分量同值）。新增任何裸字面
# 必破计数；改值必破点名子锚。
# 改判沿革（拆分 B7）：白名单中 T 工厂 2 +
# 令牌定义 2（Color(red: 面 4 行）与 UIColor
# (red: 3 行全量随令牌族迁 MomentTokens
# .swift——两计数改判 CODE($SRC)+去注释
# $TOKENS 合计恒 6/3（照 DM45-2/DM45-3
# 合计式，不增棘轮存量）；子锚 35/31 在
# 开屏艺术段（留 $SRC）不变。
SPLASHCODE=$(grep -v '^[[:space:]]*//' "$SPLASH")
if [ "$(( $(echo "$CODE" | grep -c 'Color(red:') + $(grep -v '^[[:space:]]*//' "$TOKENS" | grep -c 'Color(red:') ))" = 6 ] \
   && [ "$(( $(echo "$CODE" | grep -c 'UIColor(red:') + $(grep -v '^[[:space:]]*//' "$TOKENS" | grep -c 'UIColor(red:') ))" = 3 ] \
   && [ "$(echo "$CODE" | grep -c '35.0 / 255')" = 1 ] \
   && [ "$(echo "$CODE" | grep -c '31.0 / 255')" = 1 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c 'Color(red:')" = 2 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c 'UIColor(red:')" = 2 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c '35.0 / 255')" = 1 ] \
   && [ "$(echo "$SPLASHCODE" | grep -c '31.0 / 255')" = 2 ]; then
  ok "DM45-1 裸色字面普查 = 主文件白名单 6（工厂 2 / 令牌定义 2 / 开屏艺术 2）+ 开屏文件单源对 2"
else
  bad "DM45-1 裸色字面普查漂移（新增字面须先归令或登记白名单）"
fi
# DM45-2 .white 前景归零 + onAccent 归令在位：
# 填充强调面（accent/danger/warning 胶囊）标签色
# 恒走 T.onAccent（MomentApp 5 用点 + Rescue 1 用点）；
# Color.white 全仓只许配对二维码白底板 1 处
# （MomentBridgeSettings，功能要求非装饰）。
# （用点分布沿革：拆分 B4 后 5 用点中 1 点
# （错误徽章计数）随 ErrBadge 迁 $DIAG，计
# 数改判 $SRC+$DIAG 合计恒 5，照 SA78-2
# 合计式、不增棘轮存量。）
# （再沿革：拆分 B11 后 5 用点中 1 点随设
# 置段迁 $SETVIEWS，计数改判 $SRC+$DIAG+
# $SETVIEWS 合计恒 5，同式。）
# （三沿革：拆分 B13 后 5 用点中 1 点随编
# 辑器视图族迁 MomentEditorView.swift，计
# 数改判四文件合计恒 5，同式。）
# 改判沿革（实况设计批 impl_liveops_design）：
# 扩展目标（MomentLiveOpsWidget）跨进程无 T 令
# 牌，其徽章白字形（着色圆角底上的字形）与二
# 维码白底板同属功能性例外——归零普查排除扩
# 展文件，改为正向锁扩展内恰 1 处（徽章单点），
# 主 App 侧归零口径不变。
if [ "$(grep -h 'foregroundStyle(\.white)' $(ls ./*.swift | grep -v 'MomentLiveOpsWidget.swift') | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -c 'foregroundStyle(\.white)' MomentLiveOpsWidget.swift)" = 1 ] \
   && [ "$(( $(grep -c 'T\.onAccent' "$SRC") + $(grep -c 'T\.onAccent' "$DIAG") + $(grep -c 'T\.onAccent' "$SETVIEWS") + $(grep -c 'T\.onAccent' "$EVIEW") + $(grep -c 'T\.onAccent' "$HOMEF") ))" = 5 ] \
   && [ "$(grep -c 'T\.onAccent' "$RESCUE")" = 1 ] \
   && [ "$(grep -c 'Color\.white' "$BSET")" = 1 ]; then
  ok "DM45-2 .white 前景归零（扩展徽章例外 1 处）、onAccent 6 用点、二维码白底板单点"
else
  bad "DM45-2 .white 前景回潮或 onAccent/白底板计数漂移"
fi
# DM45-3 正文显式前景（核心机制）：Marks.attributed
# 与 MdRender.attributed 各带 baseColor 形参（同签
# 名恒 2 处）、普通 run 恒带 .foregroundColor:
# baseColor；BlockTextView.baseColorUI 单点定义且
# reloadContent 把 baseColor 喂进 attributed；
# 表格头把 quoteTextUI 同喂构建器与视图。
# 沿革：拆分 B5 后 Marks.attributed 随 Marks
# 迁 MomentMarks.swift，签名计数改判
# $SRC+$MARKS 合计恒 2（照 DM45-2 合计式，
# 不增棘轮存量）。
# 再沿革：拆分 B8 后 MdRender.attributed 随
# Md 族迁 MomentMdViews.swift，签名计数改判
# $SRC+$MARKS+$MDVIEWS 合计恒 2（同行算术
# 和式）；quoteTextUI 喂点腿随表格头迁
# $MDVIEWS（锁内容不变）。
# 三沿革：拆分 B10 后 .foregroundColor 用点、
# baseColorUI 定义与 reloadContent 喂点随
# BlockTextView 迁 MomentEditorText.swift，
# 三腿改指 $ETEXT（锁内容不变）。
if [ "$(( $(grep -c 'baseColor: UIColor = T.textMainUI' "$SRC") + $(grep -c 'baseColor: UIColor = T.textMainUI' "$MARKS") + $(grep -c 'baseColor: UIColor = T.textMainUI' "$MDVIEWS") ))" = 2 ] \
   && has '.foregroundColor: baseColor' "$ETEXT" \
   && has 'static func baseColorUI' "$ETEXT" \
   && has 'baseColor: baseColor' "$ETEXT" \
   && has 'baseColor: T.quoteTextUI' "$MDVIEWS"; then
  ok "DM45-3 编辑/MD 两构建器显式基准色 + baseColorUI 单点"
else
  bad "DM45-3 正文显式前景机制缺失（深色下正文将恒黑）"
fi
# DM45-4 textColor 死通道退役：reloadContent 不再
# 以 .label 作正文色（该通道不达 attributedText
# 渲染）；textColor 与 typingAttributes 恒由
# baseColor 同喂。沿革：拆分 B10 后喂点随
# BlockTextView 迁 MomentEditorText.swift，正
# 腿改指 $ETEXT（.label 零残留腿仍查 $SRC，
# 锁内容不变）。
if [ "$(grep -c 'tv\.textColor = \.label' "$SRC")" = 0 ] \
   && has 'tv.textColor = baseColor' "$ETEXT"; then
  ok "DM45-4 .label 死通道退役、textColor 由 baseColor 同喂"
else
  bad "DM45-4 .label 通道回潮或 textColor 喂点缺失"
fi
# DM45-5 令牌值锁：checkBorder 深值对 Web
# tokens.css:227（#B5B5BB）；新令牌五件定义在位；
# 消费点归令（doneTextUI / linkBlueUI 双用点 /
# termText+termBg 各 2 用点）。（term 两腿沿
# 革：拆分 B4 后消费点随 DiagLogPage 迁
# $DIAGVIEW，计数改指新文件。）（linkBlueUI
# 腿沿革：拆分 B5 后一用点随 Marks.attributed
# 迁 $MARKS，计数改判 CODE($SRC)+去注释
# $MARKS 合计恒 2，照 DM45-2/DM45-3 合计式。）
# （定义四腿沿革：拆分 B7 后 checkBorder/
# doneTextUI/codeBgUI/onAccent 定义随令牌
# 族迁 MomentTokens.swift，四腿改指 $TOKENS。）
# （B10 沿革：doneTextUI 用点与 linkBlueUI 的
# $CODE 用点随编辑器文本族迁 MomentEditorText
# .swift——doneTextUI 计数改指 $ETEXT；
# linkBlueUI 计数改判 CODE($SRC)+去注释
# $MARKS+去注释 $ETEXT 合计恒 2，同行算术
# 和式，锁内容不变。）
if has 'dyn(0x73737A, 0xB5B5BB)' "$TOKENS" \
   && has 'static var doneTextUI' "$TOKENS" \
   && has 'static var codeBgUI' "$TOKENS" \
   && has 'static var onAccent' "$TOKENS" \
   && [ "$(grep -c 'T\.termText' "$DIAGVIEW")" = 2 ] \
   && [ "$(grep -c 'T\.termBg' "$DIAGVIEW")" = 2 ] \
   && [ "$(grep -c 'value: T.doneTextUI' "$ETEXT")" = 1 ] \
   && [ "$(( $(echo "$CODE" | grep -c 'T\.linkBlueUI') + $(grep -v '^[[:space:]]*//' "$MARKS" | grep -c 'T\.linkBlueUI') + $(grep -v '^[[:space:]]*//' "$ETEXT" | grep -c 'T\.linkBlueUI') ))" = 2 ]; then
  ok "DM45-5 checkBorder 深值归正 + 新令牌定义/消费计数齐"
else
  bad "DM45-5 令牌值或归令消费计数漂移"
fi
# DM45-6 斜杠菜单逐项同面：24 命令恒经 slashRow
# 单点渲染（SlashCmds.all 定义在位、rows 引用在
# 位）；slashRow 段内前景/底恒令牌（accent/
# textMain/textSecondary/fillHover 四锚齐）且无
# 裸 Color( 字面；面板底恒 overlayCard。
# 取段沿革：拆分 B13 后 slashRow 随 Editor-
# View 迁 MomentEditorView.swift，SLASHROW
# 取段改指 $EVIEW（定义腿 SlashCmds 留 $SRC；
# 面板 overlayCard 腿同随段改指 $EVIEW）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
SLASHROW=$(awk '/private func slashRow/,/private func linkFormPanel/' "$EVIEW")
if has 'static let all' "$EMODEL" \
   && echo "$SLASHROW" | grep -q 'T\.accent' \
   && echo "$SLASHROW" | grep -q 'T\.textMain' \
   && echo "$SLASHROW" | grep -q 'T\.textSecondary' \
   && echo "$SLASHROW" | grep -q 'T\.fillHover' \
   && ! echo "$SLASHROW" | grep -q 'Color(red:' \
   && has '.overlayCard()' "$EVIEW"; then
  ok "DM45-6 斜杠 24 项单点 slashRow 全令牌 + 面板 overlayCard"
else
  bad "DM45-6 斜杠行令牌锚缺失或裸字面回潮"
fi
# DM45-7 待办勾选令牌双面同源：编辑面与 MD 预览
# 面的未选标记恒同走 T.checkBorder（用点恒 2）。
# 沿革：拆分 B8 后 MD 预览面用点随 MdBlockView
# 迁 MomentMdViews.swift，计数改判
# $SRC+$MDVIEWS 合计恒 2（同行算术和式）。
# 再沿革：拆分 B13 后编辑面用点随 BlockRow
# 迁 MomentEditorView.swift，计数改判三分
# 件合计恒 2（同式；编辑面 1 在 $EVIEW、MD
# 预览面 1 在 $MDVIEWS、$SRC 现为 0）。
if [ "$(( $(grep -c 'T\.checkBorder' "$SRC") + $(grep -c 'T\.checkBorder' "$MDVIEWS") + $(grep -c 'T\.checkBorder' "$EVIEW") ))" = 2 ]; then
  ok "DM45-7 checkBorder 双面同源（编辑 + MD 预览）"
else
  bad "DM45-7 checkBorder 用点漂移"
fi

echo "[46] 文字大小真跟随机制锁（fix_dynamic_type_follow：单源工厂 / 类别 epoch / 语义面收口；[36] 只锁形态、本组锁机制）"
FF46=MomentFontFactory.swift
# DT46-1 字体构造单源：UIFont.systemFont /
# monospacedSystemFont 构造点全集（去注释行）
# = 5——工厂 3（baseFont 双路 + derivedMono）
# + MomentApp 白名单 2（capsuleHeight 未缩放
# 基准，DT36-1 在册：缩放基准本身不可缩放）；
# UIFontMetrics 构造仅工厂 2 处。工厂外新增
# 构造点须先归工厂再改此锁。
# 白名单沿革：拆分 B13 后 capsuleHeight 基准
# 字体随 EditorHeaderView 迁 MomentEditorView
# .swift，SF46A 改自 $EVIEW 计数（恒 2）。
SF46=0; UM46=0
for f in *.swift; do
  SF46=$((SF46 + $(grep -v '^[[:space:]]*//' "$f" \
    | grep -c 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(')))
  UM46=$((UM46 + $(grep -v '^[[:space:]]*//' "$f" \
    | grep -c 'UIFontMetrics(')))
done
SF46F=$(grep -v '^[[:space:]]*//' "$FF46" \
  | grep -c 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(')
SF46A=$(grep -v '^[[:space:]]*//' "$EVIEW" \
  | grep -c 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(')
if [ "$SF46" = 5 ] && [ "$SF46F" = 3 ] \
   && [ "$SF46A" = 2 ] && [ "$UM46" = 2 ]; then
  ok "DT46-1 UIFont 构造单源（全集 5 = 工厂 3 + 白名单 2；UIFontMetrics 仅工厂）"
else
  bad "DT46-1 字体构造点漂移（全集 $SF46 / 工厂 $SF46F / 主 App $SF46A / Metrics $UM46）"
fi
# DT46-2 representable 文本面 adjustsFont 全置
# 真：BlockTextView + MdTextGroupView（主
# App 2）+ TitleTextField（1），逐个点名计数。
# 沿革：拆分 B8 后 MdTextGroupView 随 Md 族
# 迁 MomentMdViews.swift，主 App 计数改判
# $SRC+$MDVIEWS 合计恒 2（同行算术和式）。
# 再沿革：拆分 B10 后 BlockTextView 随编辑
# 器文本族迁 MomentEditorText.swift，计数改
# 判 $SRC+$MDVIEWS+$ETEXT 合计恒 2（同行
# 算术和式，锁内容不变）。
if [ "$(( $(grep -c 'adjustsFontForContentSizeCategory = true' "$SRC") + $(grep -c 'adjustsFontForContentSizeCategory = true' "$MDVIEWS") + $(grep -c 'adjustsFontForContentSizeCategory = true' "$ETEXT") ))" = 2 ] \
   && [ "$(grep -c 'adjustsFontForContentSizeCategory = true' "$TFIELD")" = 1 ]; then
  ok "DT46-2 三个 representable 文本面 adjustsFont 全置真"
else
  bad "DT46-2 adjustsFont 置真点缺失（编辑器/MD/标题字段）"
fi
# DT46-3 类别 epoch 机制在位：FontHub 监听
# didChangeNotification 并递增 epoch；编辑器
# 协调器以 fontEpoch 为失效键、持焦延迟经
# pendingFontRefresh 在失焦时 reloadContent。
# 沿革：拆分 B10 后协调器四腿随 BlockTextView
# 迁 MomentEditorText.swift，改指 $ETEXT（锁
# 内容不变）。
if has 'UIContentSizeCategory.didChangeNotification' "$FF46" \
   && has 'epoch += 1' "$FF46" \
   && has 'var fontEpoch = -1' "$ETEXT" \
   && has 'pendingFontRefresh = true' "$ETEXT" \
   && has 'parent.reloadContent(tv)' "$ETEXT" \
   && has 'func reloadContent' "$ETEXT"; then
  ok "DT46-3 FontHub epoch 发布 + 编辑器 epoch 失效键 + 失焦补刷在位"
else
  bad "DT46-3 类别变更传播机制缺失"
fi
# DT46-4 语义字体零残留：四文件（主 App / 桥
# 设置 / 救援 / 权限）代码行内 .font(.样式 与
# .font(.system(.样式 两式恒 0——语义样式通道
# 已被真机推翻，全量改走喂点。改判注（fix_
# home_font_hub_follow）：喂点形态两分——编
# 辑链仍 @ScaledMetric、根宿主链改 FontHub
# 派生（DT46-7）；本条只锁语义样式零残留、
# 判定逻辑不变，ok 串随改判更新。
SEM46=0
for f in "$SRC" "$BSET" "$RESCUE" "$PERMF"; do
  SEM46=$((SEM46 + $(grep -v '^[[:space:]]*//' "$f" \
    | grep -cE '\.font\([[:space:]]*\.(caption2|caption|footnote|subheadline|callout|body|headline|title3|title2|title|largeTitle)\b|\.font\([[:space:]]*\.system\([[:space:]]*\.(caption2|caption|footnote|subheadline|callout|body|headline|title3|title2|title|largeTitle)\b')))
done
if [ "$SEM46" = 0 ]; then
  ok "DT46-4 四文件语义字体零残留（全走喂点：ScaledMetric / hub 派生）"
else
  bad "DT46-4 语义字体残留 $SEM46 处（须改走喂点）"
fi
# DT46-5 字形封顶总计数锁（补 DT36-2 分项
# 锁）：min(f<度量>, <槽宽>) 形态全集恒 9，
# 新封顶位点不得静默新增——须先在报告给数
# （哪一档起封顶）并同步 DT36-2 分项。
# 沿革：拆分 B11 后设置族 4 位点随段迁
# MomentSettings.swift，总计数改判两文件
# 出现次合计恒 9（与 DT36-2 分项同步）。
if [ "$(( $(grep -o 'min(f[0-9]*, [0-9]*)' "$SRC" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$SETVIEWS" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$EVIEW" | wc -l | tr -d ' ') ))" = 9 ]; then
  ok "DT46-5 字形封顶位点全集 9（与 DT36-2 分项守恒）"
else
  bad "DT46-5 封顶位点总数漂移（现 $(( $(grep -o 'min(f[0-9]*, [0-9]*)' "$SRC" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$SETVIEWS" | wc -l | tr -d ' ') + $(grep -o 'min(f[0-9]*, [0-9]*)' "$EVIEW" | wc -l | tr -d ' ') )) 处）"
fi
# DT46-6 SwiftUI 侧重演算触发三点 + 工厂接
# 线（集合对账版，补丁债偿还批三改判，
# audit_patch_debt C-6）：旧式以 build-
# app2.sh 中 MomentFontFactory.swift 出现
# 次数锁基数（沿革 22→23→25→27→28→30→
# 29→30→28→29→30，九次改判，逐批注记见
# git 历史与各批报告）——「漏接一遍」与
# 「合法新增」在计数上不可区分，且漏接实
# 证存在：MomentSvgRaster 遍自立项起输入
# 名单独漏工厂文件、基数恰把「全遍减一」
# 编码在内而无人察觉（本批已补接线，见
# repay_patch_debt_3.md）。改集合对账：
# 观察点按所属 struct 点名集各恰一（集合
# 沿革：原 {EditorView, EditorHeaderView,
# MdBlockView} 三点为编辑链；fix_home_font_
# hub_follow 起根宿主链 15 面同式接入——
# ListView / ErrBadgeOverlay / DiagView /
# DiagLogPage / CompactTitle / ChromeView /
# SectionHeader / BackupSectionTitle /
# SetRow / BackupRow / SettingsView /
# BackupView / GesturesView / WeatherView /
# LanguageView，名集共 18；根宿主链的派生
# 喂点与零 ScaledMetric 残留由 DT46-7 锁，
# 桥设置 / 权限 / 救援三文件的观察点不在
# 本扫描面（扫描面 = $SRC + 拆分 B4 两诊断
# 文件 + 拆分 B8 的 $MDVIEWS + 拆分 B11
# 的 $SETVIEWS）、同归 DT46-7）；
# 构建接线逐遍解析——主目标每遍输入集与
# primary 集恒等期望集 E（本目录 *.swift
# − appex 专属 MomentLiveOpsWidget.swift
# + bindings 产出 moment_ffi.swift，两项
# 具名登记），小组件两遍恒等 {Widget,
# Attributes}。期望来自目录与登记集、非
# 手填基数；新文件未接线或任一遍漏列即
# 红（负对照三组见偿还报告）。Marks.
# dynFont 委托工厂 uiFont 仍以在位锁。
# 沿革：拆分 B5 后 dynFont 随 Marks 迁
# MomentMarks.swift（全文件 uiFont( 调用
# 仅此一处），委托在位腿改指 $MARKS。
DT46OUT=$(python3 - "$SRC" build-app2.sh . "$DIAG" "$DIAGVIEW" "$MDVIEWS" "$SETVIEWS" "$EVIEW" "$HOMEF" "$HHDR" <<'PYEOF'
import os, re, sys
src_path, sh_path, appdir = sys.argv[1], sys.argv[2], sys.argv[3]
fail = []
cur = None
obs = {}
# 扫描面沿革：拆分 B4 后 ErrBadgeOverlay 迁
# $DIAG、DiagView/DiagLogPage 迁 $DIAGVIEW，
# 观察点普查扩读两新文件（名集/恰一不变）。
# 其后拆分 B8 后 MdBlockView 随 Md 族迁
# $MDVIEWS，普查扩读三新文件（名集/恰一不变）。
# 其后拆分 B11 后设置族 11 面随段迁
# $SETVIEWS，普查扩读四新文件（名集/恰一不变）。
# 其后拆分 B13 后 EditorView/Editor-
# HeaderView 随编辑器视图族迁 $EVIEW，普查
# 扩读五新文件（名集/恰一不变）。
# 其后 fix_home_scroll_perf 页眉抽
# HomeFloatingHeader（自带 FontHub 观察）
# 迁 $HHDR，普查扩读六新文件、名集增
# HomeFloatingHeader（恰一不变）。
for path in [src_path] + sys.argv[4:11]:
    for ln in open(path, encoding="utf-8").read().splitlines():
        m = re.match(r'(?:private\s+)?struct\s+(\w+)', ln)
        if m:
            cur = m.group(1)
        if ln.strip().startswith("//"):
            continue
        if "@ObservedObject private var fontHub = FontHub.shared" in ln:
            obs[cur] = obs.get(cur, 0) + 1
want_obs = {"EditorView": 1, "EditorHeaderView": 1,
            "MdBlockView": 1, "ListView": 1,
            "HomeFloatingHeader": 1,
            "ErrBadgeOverlay": 1, "DiagView": 1,
            "DiagLogPage": 1, "CompactTitle": 1,
            "ChromeView": 1, "SectionHeader": 1,
            "BackupSectionTitle": 1, "SetRow": 1,
            "BackupRow": 1, "SettingsView": 1,
            "BackupView": 1, "GesturesView": 1,
            "WeatherView": 1, "LanguageView": 1}
if obs != want_obs:
    fail.append(f"observers {obs} != {want_obs}")
WIDGET_ONLY = {"MomentLiveOpsWidget.swift"}
W = {"MomentLiveOpsWidget.swift", "MomentLiveOpsAttributes.swift"}
dir_swift = {f for f in os.listdir(appdir) if f.endswith(".swift")}
E = (dir_swift - WIDGET_ONLY) | {"moment_ffi.swift"}
sh = open(sh_path, encoding="utf-8").read()
parts = sh.split("swift-frontend -frontend -c")
main_prims = []
widget_prims = []
for b in parts[1:]:
    files = set(re.findall(r"([A-Za-z0-9_]+\.swift)", b))
    pm = re.search(r'-primary-file "[^"]*/([A-Za-z0-9_]+\.swift)"', b)
    prim = pm.group(1) if pm else None
    if len(files) > 10:
        main_prims.append(prim)
        if files != E:
            fail.append(
                f"pass primary={prim} input set diff "
                f"missing={sorted(E - files)} extra={sorted(files - E)}")
    else:
        widget_prims.append(prim)
        if files != W:
            fail.append(
                f"widget pass primary={prim} input set "
                f"{sorted(files)} != {sorted(W)}")
if sorted(main_prims) != sorted(E):
    fail.append(
        f"main primaries diff missing="
        f"{sorted(E - set(main_prims))} extra="
        f"{sorted(set(main_prims) - E)} dup="
        f"{sorted(p for p in set(main_prims) if main_prims.count(p) > 1)}")
if sorted(widget_prims) != sorted(W):
    fail.append(f"widget primaries {sorted(widget_prims)} != {sorted(W)}")
for f in fail[:4]:
    print("DT46-6:", f)
if len(fail) > 4:
    print(f"DT46-6: …共 {len(fail)} 处漂移")
sys.exit(1 if fail else 0)
PYEOF
)
DT46CODE=$?
[ -n "$DT46OUT" ] && echo "$DT46OUT" | sed 's/^/  /'
if [ "$DT46CODE" = 0 ] && has 'FontFactory.uiFont(' "$MARKS"; then
  ok "DT46-6 FontHub 观察点名集 + 构建接线集合对账 + dynFont 委托在位"
else
  bad "DT46-6 观察点/构建接线集合漂移或 dynFont 委托缺失"
fi
# DT46-7 根宿主链 hub 派生喂点锁（fix_home_
# font_hub_follow）：根 ZStack 宿主（StatusBar
# HostingController）整树——ListView + 设置
# 族导航目标全集（SettingsView/SetRow 等族
# 构件 + Backup/Gestures/Language/Diag/
# BridgeSettings/Weather/Permissions 各页）
# + 根面（RescueView / WatchdogBar / Err
# BadgeOverlay）——喂点全数经 FontFactory
# .scaledSize 以 FontHub traits 派生、每面
# FontHub 观察恰一、@ScaledMetric 零残留
# （diag_home_system_follow §4 根治：绕开
# 环境穿透嵌套承载与 List 细胞物化两嫌疑）。
# 判外面守恒：编辑链（独立 EditorHosting
# Controller 承载 + FontHub 双通道既有）与
# 图片页（独立 Image 承载）的 @ScaledMetric
# 计数逐名守恒、不得被顺手改动。计数口径
# 与 DT46-6 同法：顶层类型段内计数（列首
# 类型声明切换归属、enum/extension/func 复
# 位、注释行不计）。负对照：摘任一面观察行
# 或任一喂点改回 @ScaledMetric 即红。
# 沿革：上帝文件拆分 B3 后判外面两段（视频
# 族/图片页，各含 @ScaledMetric 恰 1）迁出
# $SRC——普查扩读 $VIDEO/$IPAGE 两文件、
# 总量随之 60 → 58+1+1（逐名守恒不变）。
# 其后拆分 B4 诊断族两文件（@ScaledMetric
# 各 0）迁出 $SRC——普查扩读 $DIAG/$DIAGVIEW
# 两文件、总量随之 → 58+1+1+0+0（逐名守恒
# 不变；ErrBadgeOverlay/DiagView/DiagLogPage
# 的派生喂点与观察点改自两新文件计）。其后
# 拆分 B6 媒体解码族（段内 ScaledMetric/
# scaledSize/fontHub 皆 0）迁出 $SRC——普查
# 扩读 $MDEC、总量随之 → 58+1+1+0+0+0（逐
# 名守恒不变）。其后拆分 B7 令牌族（段内
# ScaledMetric/scaledSize/fontHub 皆 0）迁
# 出 $SRC——普查扩读 $TOKENS、总量随之
# → 58+1+1+0+0+0+0（逐名守恒不变）。其后
# 拆分 B8 Md 族（段内 @ScaledMetric 恰 7 =
# MdBlockView 2 + MdCalloutView 3 + MdMath-
# View 1 + MdPreviewView 1、fontHub 观察点
# MdBlockView 1）迁出 $SRC——普查扩读
# $MDVIEWS、总量随之 → 51+1+1+0+0+0+0+7
# （逐名守恒不变）。其后拆分 B9 块视图余族
# （段内 @ScaledMetric 恰 23 = ListBlock-
# View 4 + GalleryBlockView 5 + MusicPill-
# View 1 + CardBlockView 6 + AttachmentRow
# 3 + AttachmentBlockView 1 + ImgTextBlock-
# View 3、scaledSize/fontHub 观察点皆 0）
# 迁出 $SRC——普查扩读 $BVIEWS、总量随之
# → 28+1+1+0+0+0+0+7+23（逐名守恒不变）。
# 其后拆分 B10 编辑器文本族（段内 Scaled-
# Metric/scaledSize/fontHub 皆 0）迁出
# $SRC——普查扩读 $ETEXT、总量随之
# → 28+1+1+0+0+0+0+7+23+0（逐名守恒不变）。
# 其后拆分 B11 设置族（段内 @ScaledMetric
# 恰 0；scaledSize 派生 32 = 设置族 11 类
# 型逐名守恒、fontHub 观察点 11 面各一）
# 迁出 $SRC——普查扩读 $SETVIEWS、总量
# 随之 → 28+1+1+0+0+0+0+7+23+0+0（逐名
# 守恒不变）。其后拆分 B12 数据层段（段内
# ScaledMetric/scaledSize/fontHub 皆 0、
# 实测）迁出 $SRC——普查扩读 $LIBRARY、
# 总量随之 → 28+1+1+0+0+0+0+7+23+0+0+0
# （逐名守恒不变）。
# 其后拆分 B13 编辑器视图族（段内 @Scaled-
# Metric 恰 27 = EditorView 14 + Editor-
# HeaderView 8 + BlockRow 5、fontHub 观察
# 点 EditorView/EditorHeaderView 各 1）迁
# 出 $SRC——普查扩读 $EVIEW、总量随之
# → 1+0+0+0+1+1+0+0+0+0+7+23+0+0+0+27
# （逐名守恒不变）。
# 其后拆分 B14 编辑器模型层（段内 Scaled-
# Metric/scaledSize/fontHub 皆 0、实测）迁
# 出 $SRC——普查扩读 $EMODEL、总量随之
# → 1+0+0+0+1+1+0+0+0+0+7+23+0+0+0+27+0
# （逐名守恒不变）。DT46-6 不扩面（段内
# 三项皆 0、其观察点名集不涉段内落点、新
# 文件经 DT46-6 集合对账自动在册，同 B12
# 数据层处置）。
# 改判（refactor_math_jsc_svg §3.6）：块级
# 公式呈现 MdMathView（@ScaledMetric 恰 1
# = 失败文案 f14）自 $MDVIEWS 迁 $MMVIEWS
# ——普查扩读 $MMVIEWS（尾加、want 1）、
# $MDVIEWS 总量 7 → 6（逐名守恒不变：
# want_sm 的 MdMathView 1 改自新文件计）。
DT467OUT=$(python3 - "$SRC" "$BSET" "$RESCUE" "$PERMF" "$VIDEO" "$IPAGE" "$DIAG" "$DIAGVIEW" "$MDEC" "$TOKENS" "$MDVIEWS" "$BVIEWS" "$ETEXT" "$SETVIEWS" "$LIBRARY" "$EVIEW" "$EMODEL" "$HOMEF" "$IMGV" "$MMVIEWS" <<'PYEOF'
import re, sys
want = {
    "ListView": 12, "ErrBadgeOverlay": 6,
    "DiagView": 7, "DiagLogPage": 2,
    "CompactTitle": 1, "ChromeView": 1,
    "SectionHeader": 1, "BackupSectionTitle": 1,
    "SetRow": 3, "BackupRow": 4,
    "SettingsView": 5, "BackupView": 6,
    "GesturesView": 3, "WeatherView": 5,
    "LanguageView": 2, "BridgeSettingsView": 5,
    "PermissionsView": 2, "RescueView": 5,
    "WatchdogBar": 2,
}
want_sm = {
    "EditorView": 14, "EditorHeaderView": 8,
    "MdBlockView": 2, "BlockRow": 5,
    "CardBlockView": 6, "GalleryBlockView": 5,
    "ListBlockView": 4, "MdCalloutView": 3,
    "ImgTextBlockView": 5, "AttachmentRow": 3,
    "ImageBlockView": 1, "VideoBlockView": 2,
    "MusicPillView": 1, "MdPreviewView": 1,
    "MdMathView": 1, "AttachmentBlockView": 1,
    "ImagePageView": 1,
}
# want_tot/want_sm 沿革（audit_full_20261129
# 批 δ）：ImgTextBlockView +2（D-6 空态图标
# f30/f15）、VideoBlockView +1（D-2/D-3 文案
# f13）——判外面计数随新喂点改判，守恒口径不变。
# 0.9.78 合流对账：audit 侧数组为拆分前 17 元
# 序（idx0 含已迁出段的 1），合流以 0.9.77 的
# 19 元序为底叠加其实增（idx4 VIDEO 1→2、
# idx11 BVIEWS 23→25），尾两元 HOMEF 0 /
# IMGV 1 不变，终态实测复算为准。
# 改判（fix_search_capsule_glyph_size，
# 2026-11-30）：want ListView 14 → 12——
# 搜索图标两喂点（searchIconIn/Out）改判
# 为同面文本喂点的恒等别名（展开 f15 /
# 触发 groupFontSize；别名本体仍解析至
# 同类型内的 scaledSize 派生、无绕行），
# 派生计数随之 −2；守恒口径不变。
want_tot = [0, 0, 0, 0, 2, 1, 0, 0, 0, 0, 6, 25, 0, 0, 0, 27, 0, 0, 1, 1]
der, obs, sm = {}, {}, {}
fail = []
for idx, p in enumerate(sys.argv[1:21]):
    cur = None
    tot = 0
    for ln in open(p, encoding="utf-8").read().splitlines():
        m = re.match(
            r"(?:private\s+)?(struct|final class|class"
            r"|enum|extension|func)\s+(\w+)", ln)
        if m:
            cur = m.group(2) if m.group(1) in (
                "struct", "final class", "class") else None
        if ln.strip().startswith("//"):
            continue
        if "@ScaledMetric(relativeTo" in ln:
            tot += 1
            if cur:
                sm[cur] = sm.get(cur, 0) + 1
        if "FontFactory.scaledSize(" in ln:
            if cur:
                der[cur] = der.get(cur, 0) + 1
        if "@ObservedObject private var fontHub" in ln:
            if cur:
                obs[cur] = obs.get(cur, 0) + 1
    if tot != want_tot[idx]:
        fail.append(
            f"{p} ScaledMetric total {tot} != {want_tot[idx]}")
for name, n in want.items():
    if der.get(name, 0) != n:
        fail.append(f"{name} derived {der.get(name, 0)} != {n}")
    if obs.get(name, 0) != 1:
        fail.append(f"{name} fontHub obs {obs.get(name, 0)} != 1")
    if sm.get(name, 0) != 0:
        fail.append(f"{name} ScaledMetric residue {sm.get(name, 0)}")
for name, n in want_sm.items():
    if sm.get(name, 0) != n:
        fail.append(
            f"{name} ScaledMetric {sm.get(name, 0)} != {n} (判外面守恒)")
for f in fail[:5]:
    print("DT46-7:", f)
if len(fail) > 5:
    print(f"DT46-7: …共 {len(fail)} 处漂移")
sys.exit(1 if fail else 0)
PYEOF
)
DT467CODE=$?
[ -n "$DT467OUT" ] && echo "$DT467OUT" | sed 's/^/  /'
if [ "$DT467CODE" = 0 ]; then
  ok "DT46-7 根宿主链喂点全数 hub 派生 + 每面观察恰一 + ScaledMetric 零残留（判外面计数守恒）"
else
  bad "DT46-7 根宿主链 hub 派生喂点漂移"
fi
# DT46-8 scaledSize 样式名合法集锁（0.9.74 组版
# 本机冒烟实证补）：FontFactory.scaledSize 的
# style 参数类型是 UIFont.TextStyle，其成员集
# 只有 caption1/caption2、title1/title2/title3
# 等，SwiftUI Font.TextStyle 的 .caption /
# .title 在此不存在——6fa54fc 转换时按名直搬
# 15 处（.caption×13 / .title×2），grep 级断言
# 无感、首次真编译才红。规范映射：SwiftUI
# .caption ↔ UIFont .caption1、.title ↔
# .title1（UIFontMetrics 同表逐值等价）。本条
# 锁 scaledSize 调用点禁用此二名（全 app 目录
# 扫描），防同型再犯。
DT468OUT=$(python3 - <<'PYEOF'
import glob, re, sys
pat = re.compile(r'scaledSize\([^)]*style: \.(?:caption|title)\)')
fail = []
for f in sorted(glob.glob("*.swift")):
    for i, ln in enumerate(
            open(f, encoding="utf-8").read().splitlines(), 1):
        if ln.strip().startswith("//"):
            continue
        if pat.search(ln):
            fail.append(f"{f}:{i}")
for f in fail:
    print("DT46-8:", f)
if fail:
    print(f"DT46-8: …共 {len(fail)} 处非法样式名")
sys.exit(1 if fail else 0)
PYEOF
)
DT468CODE=$?
[ -n "$DT468OUT" ] && echo "$DT468OUT" | sed 's/^/  /'
if [ "$DT468CODE" = 0 ]; then
  ok "DT46-8 scaledSize 样式名合法集（.caption/.title 禁用，映射 caption1/title1）"
else
  bad "DT46-8 scaledSize 非法样式名（UIFont.TextStyle 无 .caption/.title）"
fi
# DT46-9 legibility 发布量类型锁（同批冒烟实证
# 补）：FontHub.legibility 的值类型是
# UILegibilityWeight（.bold/.regular 所属、
# iOS 8 起可用）；UITraitLegibilityWeight 是
# iOS 17 的 trait 定义结构体（Value 才是
# UILegibilityWeight），df42ced 曾把发布量与
# 局部量标注成后者——类型无 .bold/.regular
# 成员且带 17+ 可用性，真编译才红。本条锁
# （普查形态）：工厂文件内 UITraitLegibility
# Weight 零出现且 legibility 标注恒
# UILegibilityWeight。
DT469OUT=$(python3 - <<'PYEOF'
import sys
ff = open("MomentFontFactory.swift", encoding="utf-8").read()
fail = []
if "UITraitLegibilityWeight" in ff:
    fail.append("UITraitLegibilityWeight 出现")
lines = ff.splitlines()
leg_ok = any(
    "var legibility:" in lines[i]
    and "UILegibilityWeight" in lines[i + 1]
    for i in range(len(lines) - 1))
if not leg_ok:
    fail.append("legibility 标注非 UILegibilityWeight")
for f in fail:
    print("DT46-9:", f)
sys.exit(1 if fail else 0)
PYEOF
)
DT469CODE=$?
[ -n "$DT469OUT" ] && echo "$DT469OUT" | sed 's/^/  /'
if [ "$DT469CODE" = 0 ]; then
  ok "DT46-9 legibility 发布量类型恒 UILegibilityWeight（trait 定义类型禁用）"
else
  bad "DT46-9 legibility 类型漂移（须 UILegibilityWeight，禁 UITraitLegibilityWeight）"
fi

echo "[47] 撤销体系机制锁（E2 impl_editor_undo_e2：漏斗单点 / 爆发合并·去重·钳制 / 选区恢复 / 快捷面单轨）"
# E47-1 漏斗单点普查（F-12；点名集版，补丁
# 债偿还批三改判，audit_patch_debt C-11）：
# undo()/redo() 定义各一（EditorModel 漏斗
# 本体）；入口全集逐点点名——成员调用按最
# 近前置锚归名 {三指手势， 标题字段闭包，
# ••• 菜单行} × {undo, redo} 六点恒等；裸
# 调用有序序列 [redo, undo, redo] 且全数
# 落在 handleKey 段内（Cmd+Shift+Z /
# Cmd+Z / Cmd+Y）。旧式以六个计数（定义
# 1/1、成员 3/3、裸 1/2）锁全集——同数异点
# 不可辨；改判后任一入口摘除/新增/换位皆
# 点名红（负对照见 repay_patch_debt_3.md）。
# 普查面沿革：拆分 B10 后手势两入口（undo-
# SwipeFired/redoSwipeFired + 其成员调用）随
# EditorTextView 迁 MomentEditorText.swift，
# 普查行集改 $SRC+$ETEXT 拼接（点名集与归名
# 口径不变；手势调用的最近前置锚仍为其本
# 函数行）。
# 再沿革：拆分 B13 后菜单两入口（Lang.t
# menu.undo/menu.redo 锚 + 成员调用）随
# EditorHeaderView 迁 MomentEditorView
# .swift，普查行集扩 $SRC+$ETEXT+$EVIEW
# 拼接（点名集与归名口径不变）。
# 再沿革：拆分 B14 后撤销核心（undo/redo
# 定义 + handleKey 段 + 成员调用面）随
# EditorModel 迁 MomentEditorModel.swift，
# 普查行集扩 +$EMODEL 拼接（点名集与归名
# 口径不变）。
# 改判沿革（fix_undo_redo_apply）：手势两入
# 口的投递体由自加 UISwipeGestureRecognizer
# （undoSwipeFired/redoSwipeFired，真机从未
# 达漏斗）改判 EngineUndoManager 转发覆写
# （override func undo()/redo() → engine?.
# undo()/redo()）——点名集与归名（gesture）
# 不变、锚改指转发覆写行，细节见 [117]。
E47OUT=$(python3 - "$SRC" "$ETEXT" "$EVIEW" "$EMODEL" <<'PYEOF'
import re, sys
from collections import Counter
SRC = open(sys.argv[1], encoding="utf-8").read().splitlines() \
    + open(sys.argv[2], encoding="utf-8").read().splitlines() \
    + open(sys.argv[3], encoding="utf-8").read().splitlines() \
    + open(sys.argv[4], encoding="utf-8").read().splitlines()
fails = []
defs = Counter(); members = Counter(); bare = []
hk_a = next((i for i, l in enumerate(SRC) if "func handleKey" in l), -1)
hk_b = len(SRC)
for i in range(hk_a + 1, len(SRC)):
    if re.match(r"    func ", SRC[i]):
        hk_b = i
        break
ANCH = [("override func undo()", "gesture"),
        ("override func redo()", "gesture"),
        ("onUndoKey: { isRedo in", "title"),
        ('Lang.t("menu.undo")', "menu"),
        ('Lang.t("menu.redo")', "menu")]
for i, l in enumerate(SRC):
    if l.strip().startswith("//"):
        continue
    m = re.match(r"\s*func (undo|redo)\(\)", l)
    if m:
        defs[m.group(1)] += 1
    for kind in ("undo", "redo"):
        if f".{kind}()" in l:
            who = None
            for j in range(i, -1, -1):
                hit = [n for p, n in ANCH if p in SRC[j]]
                if hit:
                    who = hit[0]
                    break
            members[f"{who}.{kind}"] += 1
    m = re.match(r"\s*(undo|redo)\(\)\s*$", l)
    if m:
        bare.append((m.group(1), hk_a <= i < hk_b))
if defs != Counter({"undo": 1, "redo": 1}):
    fails.append(f"defs {dict(defs)}")
want = Counter({"gesture.undo": 1, "gesture.redo": 1,
                "title.undo": 1, "title.redo": 1,
                "menu.undo": 1, "menu.redo": 1})
if members != want:
    fails.append(f"members {dict(members)}")
if [k for k, _ in bare] != ["redo", "undo", "redo"] \
        or not all(s for _, s in bare):
    fails.append(f"bare {bare}")
for f in fails:
    print("E47-1:", f)
sys.exit(1 if fails else 0)
PYEOF
)
E47CODE=$?
[ -n "$E47OUT" ] && echo "$E47OUT" | sed 's/^/  /'
if [ "$E47CODE" = 0 ]; then
  ok "E47-1 撤销漏斗单点：定义点名 + 六入口点名集 + 裸调用序列守恒"
else
  bad "E47-1 漏斗入口全集漂移（见上 E47-1 行）"
fi
# E47-2 核心在位 + 旧栈零残留（F-10）：模型
# 只持一台 UndoHistoryCore；旧两裸数组与上
# 限 50 字面清零；合并窗 0.6 与上限 100 常量
# 在核心文件单点声明。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ -f "$UNDO" ] \
   && [ "$(grep -c 'UndoHistoryCore<' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'private var undoStack' "$SRC")" = 0 ] \
   && [ "$(grep -c 'undoStack.count > 50' "$SRC")" = 0 ] \
   && has 'undoBurstWindow: Double = 0.6' "$UNDO" \
   && has 'undoStackCap = 100' "$UNDO"; then
  ok "E47-2 UndoHistoryCore 单点持有 + 旧栈/上限 50 零残留 + 常量 0.6/100 在位"
else
  bad "E47-2 撤销核心在位/旧栈残留/常量缺失"
fi
# E47-3 核心行为表驱动：MomentUndo.swift 与
# 内嵌断言体一起以宿主 swiftc 编译运行——爆
# 发合并（一段键入一撤回整段）、幻影去重、
# 101 步钳制（栈 100 + 最旧出栈）、选区往
# 返、新编辑清重做尾、结构记录断链、选区替
# 换断链（EDT-14 步 5 复刻），任一不符即红
# （断言体与 impl_editor_undo_e2.md 规则表同
# 源；替换断链口径见 fix_undo_step5_selection
# .md）。
E47D=$(mktemp -d)
cat > "$E47D/main.swift" <<'UNDOEOF'
// E2 撤销核心行为表驱动（verify [47] E47-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 爆发合并 + 撤销链
var h = UndoHistoryCore<String>()
var r = h.recordOpBoundary(payload: "S0", key: "S0",
                           sel: UndoSel(blockId: "b1",
                                        location: 0,
                                        length: 0))
check(r == .pushed && h.undoDepth == 1, "anchor pushed")
r = h.noteTextWillChange(entry: { ("S0", "S0") },
                         sel: nil, now: 100.0)
check(r == .deduped && h.undoDepth == 1, "burst start dedup")
r = h.noteTextWillChange(entry: { ("S1", "S1") },
                         sel: nil, now: 100.3)
check(r == .withinBurst && h.undoDepth == 1, "burst merge 1")
r = h.noteTextWillChange(entry: { ("S2", "S2") },
                         sel: nil, now: 100.5)
check(r == .withinBurst && h.mergedCount == 2,
      "burst merge 2")
r = h.noteTextWillChange(entry: { ("S3", "S3") },
                         sel: nil, now: 101.2)
check(r == .pushed && h.undoDepth == 2, "burst next step")
var t = h.performUndo(currentPayload: "S4",
                      currentKey: "S4", currentSel: nil)
check(t?.payload == "S3" && h.canRedo, "undo to S3")
t = h.performUndo(currentPayload: "S3",
                  currentKey: "S3", currentSel: nil)
check(t?.payload == "S0", "undo to S0 one-shot")
t = h.performUndo(currentPayload: "S0",
                  currentKey: "S0", currentSel: nil)
check(t == nil, "undo empty nil")

// 去重幻影：两次同态边界记录只入一
var h2 = UndoHistoryCore<String>()
_ = h2.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
let r2 = h2.recordOpBoundary(payload: "A", key: "A",
                              sel: nil)
check(r2 == .deduped && h2.undoDepth == 1
      && h2.dedupedCount == 1, "phantom dedup")

// 上限钳制：101 个相异返回点 → 栈 100、最旧出栈
var h3 = UndoHistoryCore<String>()
for i in 0...100 {
    _ = h3.recordOpBoundary(payload: "k\(i)",
                            key: "k\(i)", sel: nil)
}
check(h3.undoDepth == 100 && h3.clampedCount == 1,
      "clamp depth")
let top3 = h3.performUndo(currentPayload: "now",
                          currentKey: "now",
                          currentSel: nil)
check(top3?.payload == "k100", "clamp top newest")
var last: UndoEntry<String>?
while let e = h3.performUndo(
    currentPayload: "x",
    currentKey: "x\(h3.undoDepth)",
    currentSel: nil) {
    last = e
}
check(last?.payload == "k1", "clamp oldest evicted k0")

// 选区往返：条目附选区经撤销保全、重做带回
var h4 = UndoHistoryCore<String>()
let sel = UndoSel(blockId: "b1", location: 3,
                  length: 2)
_ = h4.recordOpBoundary(payload: "P0", key: "P0",
                        sel: sel)
let u4 = h4.performUndo(currentPayload: "P1",
                        currentKey: "P1",
                        currentSel: UndoSel(
                            blockId: "b1", location: 5,
                            length: 0))
check(u4?.sel == sel, "undo restores sel")
let r4 = h4.performRedo(currentPayload: "P0",
                        currentKey: "P0",
                        currentSel: u4?.sel)
check(r4?.payload == "P1"
      && r4?.sel?.location == 5, "redo returns sel")

// 新编辑清重做尾
var h5 = UndoHistoryCore<String>()
_ = h5.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = h5.performUndo(currentPayload: "B",
                   currentKey: "B", currentSel: nil)
check(h5.canRedo, "redo armed")
_ = h5.noteTextWillChange(entry: { ("A", "A") },
                          sel: nil, now: 10.0)
check(!h5.canRedo, "new edit clears redo")

// 断链：结构记录后文本馈入不得命中合并窗
var h6 = UndoHistoryCore<String>()
_ = h6.noteTextWillChange(entry: { ("A", "A") },
                          sel: nil, now: 50.0)
_ = h6.recordOpBoundary(payload: "B", key: "B",
                        sel: nil)
let r6 = h6.noteTextWillChange(entry: { ("C", "C") },
                               sel: nil,
                               now: 50.2)
check(r6 == .pushed && h6.mergedCount == 0,
      "op boundary breaks chain")

// 选区替换断链（EDT-14 步 5 复刻，fix_undo_
// step5_selection.md）：锚→爆发→撤→重做→再
// 撤→续键起链，窗内非空替换恒起新返回点、
// 续键并入替换步、一撤恰回替换前态且条目
// 选区 = 被替换范围（旧行为：替换被爆发链
// 吞并、一撤多退一层、选区落爆发锚点）。
var h7 = UndoHistoryCore<String>()
let selA = UndoSel(blockId: "b", location: 5,
                   length: 0)
let selR = UndoSel(blockId: "b", location: 1,
                   length: 2)
_ = h7.recordOpBoundary(payload: "B", key: "B",
                        sel: selA)
_ = h7.noteTextWillChange(entry: { ("B", "B") },
                          sel: selA, now: 200.0)
_ = h7.noteTextWillChange(entry: { ("Bx", "Bx") },
                          sel: nil, now: 200.2)
var t7 = h7.performUndo(currentPayload: "B1",
                        currentKey: "B1",
                        currentSel: nil)
check(t7?.payload == "B", "h7 undo burst")
t7 = h7.performRedo(currentPayload: "B",
                    currentKey: "B",
                    currentSel: selA)
check(t7?.payload == "B1", "h7 redo burst")
t7 = h7.performUndo(currentPayload: "B1",
                    currentKey: "B1",
                    currentSel: nil)
check(t7?.payload == "B", "h7 undo again")
let rj = h7.noteTextWillChange(
    entry: { ("B", "B") }, sel: selA, now: 201.0)
check(rj == .pushed && !h7.canRedo
      && h7.undoDepth == 1,
      "h7 append restarts chain, clears redo")
let rr = h7.noteTextWillChange(
    entry: { ("B2", "B2") }, sel: selR,
    now: 201.3, breaksBurst: true)
check(rr == .pushed && h7.undoDepth == 2,
      "h7 replace breaks burst in window")
let ra = h7.noteTextWillChange(
    entry: { ("B3", "B3") }, sel: nil, now: 201.5)
check(ra == .withinBurst && h7.undoDepth == 2,
      "h7 next key merges into replace step")
t7 = h7.performUndo(currentPayload: "B3",
                    currentKey: "B3",
                    currentSel: nil)
check(t7?.payload == "B2" && t7?.sel == selR,
      "h7 one undo = pre-replace + replaced sel")

// 对照：零长插入（breaksBurst=false）窗内仍
// 合并，纯插入口径不因替换断链而变。
var h8 = UndoHistoryCore<String>()
_ = h8.noteTextWillChange(entry: { ("B", "B") },
                          sel: selA, now: 300.0)
let r8 = h8.noteTextWillChange(
    entry: { ("B2", "B2") }, sel: nil, now: 300.3)
check(r8 == .withinBurst && h8.undoDepth == 1,
      "h8 plain insert still merges")

// 去重 sel 刷新（fix_undo_redo_apply）：会话
// 锚以待定 sel 入栈（落点未落位、如 @0+0），
// 爆发首键馈入同 key 去重——栈顶条目 sel 须
// 被馈入的真值 sel 刷新（撤销恢复落点据
// 此）；载荷/深度不变；nil sel 不覆有。
var h9 = UndoHistoryCore<String>()
let selStale = UndoSel(blockId: "b1", location: 0,
                       length: 0)
let selTrue = UndoSel(blockId: "b1", location: 7,
                      length: 0)
_ = h9.recordOpBoundary(payload: "A", key: "A",
                        sel: selStale)
let r9 = h9.noteTextWillChange(
    entry: { ("A", "A") }, sel: selTrue, now: 400.0)
check(r9 == .deduped && h9.undoDepth == 1,
      "h9 burst start dedup")
let t9 = h9.performUndo(currentPayload: "A1",
                        currentKey: "A1",
                        currentSel: nil)
check(t9?.payload == "A" && t9?.sel == selTrue,
      "h9 dedup refreshes anchor sel")
var h10 = UndoHistoryCore<String>()
_ = h10.recordOpBoundary(payload: "A", key: "A",
                         sel: selTrue)
_ = h10.noteTextWillChange(
    entry: { ("A", "A") }, sel: nil, now: 500.0)
let t10 = h10.performUndo(currentPayload: "A1",
                          currentKey: "A1",
                          currentSel: nil)
check(t10?.sel == selTrue,
      "h10 nil sel does not erase")

if failures == 0 {
    print("UNDO_CORE_PASS")
} else {
    print("UNDO_CORE_FAIL \(failures)")
    exit(1)
}
UNDOEOF
SWIFTC47=""
for c47 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c47" ] && [ -x "$c47" ]; then
    SWIFTC47="$c47"; break
  fi
done
if [ -n "$SWIFTC47" ] \
   && "$SWIFTC47" -O -o "$E47D/undo_test" \
        "$UNDO" "$E47D/main.swift" 2>"$E47D/err.log" \
   && [ "$("$E47D/undo_test" 2>/dev/null)" = "UNDO_CORE_PASS" ]; then
  ok "E47-3 核心行为表驱动全过（合并/去重/钳制/选区往返/断链/替换断链/去重选区刷新）"
else
  bad "E47-3 核心行为表驱动失败（swiftc=$SWIFTC47，详见编译/运行输出）"
  sed 's/^/    E47-3: /' "$E47D/err.log" | head -5
  "$E47D/undo_test" 2>/dev/null | sed 's/^/    E47-3: /' | head -5
fi
rm -rf "$E47D"
# E47-4 选区恢复接线（F-11）：restoreSelection
# 单点 + 待投递选区长度字段与消费面在位 +
# 文本单元查找（顶层块/列表项）与兜底落点。
# 沿革：拆分 B10 后消费两支随 BlockTextView
# 迁 MomentEditorText.swift，末腿改指 $ETEXT
# （锁内容不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'func restoreSelection' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'var pendingSelectionLength' "$EMODEL")" = 1 ] \
   && has 'private func textUnit' "$EMODEL" \
   && has 'private func firstTextUnit' "$EMODEL" \
   && [ "$(grep -c 'ed.pendingSelectionLength = 0' "$ETEXT")" = 2 ]; then
  ok "E47-4 选区恢复单点 + 选区长度投递/消费两支 + 单元查找/兜底在位"
else
  bad "E47-4 选区恢复接线缺失"
fi
# E47-5 快捷面单轨接线（F-12）：正文与标题
# 两视图 undoManager 覆写各一；三指手势经转
# 发面投递；Cmd+Z 拦截在正文 handleKey 与标
# 题 TitleField 两处；标题回调 onUndoKey 定
# 义与接线在位。沿革：拆分 B10 后正文侧两腿
# 随 EditorTextView 迁 MomentEditorText.swift，
# 改指 $ETEXT（锁内容不变）。
# 再沿革：拆分 B13 后标题侧 onUndoKey 接线
# 随 EditorHeaderView 迁 MomentEditorView
# .swift 改指 $EVIEW（keyboardZ 腿在 $SRC
# 不动）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 改判沿革（fix_undo_redo_apply）：正文侧
# undoManager 由钉 nil 改判 EngineUndo-
# Manager 转发（系统手势面只投 undoManager、
# 钉 nil 即投虚空；自加三指滑动识别器真机
# 从未达漏斗、整套退役）——第三腿由识别器
# 计数改指转发类在位，标题侧钉 nil 不变、
# 单轨语义不变（记账仍只在模型栈），转发面
# 细锁见 [121] UR121-5。
if [ "$(grep -c 'override var undoManager' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'override var undoManager' "$TFIELD")" = 1 ] \
   && [ "$(grep -c 'final class EngineUndoManager' "$ETEXT")" = 1 ] \
   && has '.keyboardZ' "$EMODEL" \
   && has '.keyboardZ' "$TFIELD" \
   && has 'var onUndoKey' "$TFIELD" \
   && has 'onUndoKey:' "$EVIEW"; then
  ok "E47-5 单轨接线：undoManager 正文转发/标题钉 nil + 三指经转发面 + Cmd+Z 两面 + 标题回调"
else
  bad "E47-5 快捷面单轨接线缺失"
fi
# E47-6 检查点接线（F-10 馈入面）：feedUndo-
# Checkpoint 定义 1 + 调用 3（代码块换行/
# Shift+Enter 软换行/末尾兜底——普通文本放
# 行点全集）；模型与核心的 noteTextWillChange
# 各一（馈入单点对接）。沿革：拆分 B10 后
# feedUndoCheckpoint 定义与三调用随 Block-
# TextView 迁 MomentEditorText.swift，首腿与
# bad 回显改指 $ETEXT（锁内容不变）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'feedUndoCheckpoint(' "$ETEXT")" = 4 ] \
   && [ "$(grep -c 'func noteTextWillChange' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'func noteTextWillChange' "$UNDO")" = 1 ]; then
  ok "E47-6 撤销检查点：放行点全集 3 调用 + 馈入单点（模型/核心各一）"
else
  bad "E47-6 检查点接线漂移（feedUndoCheckpoint=$(grep -c 'feedUndoCheckpoint(' "$ETEXT")）"
fi
# E47-7 Diag 结果量：去重/钳制事件行 + undo/
# redo 行携合并/去重累计计数（两行）。0.9.62
# 沿革（AUD-E-05①）：dedup/clamp 事件行原由
# EditorModel 代记（「EDIT undo dedup skip」/
# 「EDIT undo clamp」两支）已删、收敛为引擎
# 本体 eventSink 自记 + init 单点承接行
# 「EDIT undo core 」恰 1（事件字面在核心侧
# 由 [54] AU54-2/3 锁）；本断言随之改锁承
# 接行 + 累计计数两行。
# 沿革：拆分 B14 后承接行与累计计数两行随
# EditorModel 迁 MomentEditorModel.swift，
# 两腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'EDIT undo core ' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'merged=\\(history.mergedCount)' "$EMODEL")" = 2 ]; then
  ok "E47-7 Diag 结果量在位（引擎事件承接行 + undo/redo 累计计数）"
else
  bad "E47-7 Diag 结果量缺失"
fi
# E47-8 构建接线（仿 PC44-1）：MomentUndo.swift
# 在 build-app2.sh 全遍登记（24 处 = 各遍输
# 入 + primary 遍）且 undo.o 恰 2 处（自有
# primary 遍产出 + 主链接行）。F-09 一期新增
# xsel/xsel_bridge 两 primary 遍后登记数 26；
# 状态栏采样批再增 statusbar/statusbar_
# bridge 两 primary 遍后 28；图片加载键控批
# 再增 imageload primary 遍后 29；状态栏二轮
# 批再增 statusbar_image/splash_host 两
# primary 遍后 31——均期望合法变更
# （impl_cross_block_selection_p1.md /
# fix_statusbar_sampling.md /
# fix_image_card_load.md /
# fix_statusbar_dynamic.md 沿革，同 DT46-6
# 口径）；状态栏回退批整遍拆除渲染采样器
# primary 遍后 30（fix_statusbar_rollback_
# all.md 沿革）；其后快照恢复批增 bridge_
# restore primary 遍至 31；采样去除批整遍
# 拆除采样两文件 primary 遍后 29（remove_
# statusbar_sampling 沿革）；其后补丁债偿
# 还批一增 treewait primary 遍至 30
# （repay_patch_debt_1 沿革）；其后补丁
# 债偿还批二增 blockkind primary 遍至
# 31（repay_patch_debt_2 沿革）；其后状态栏原生适应批增三文件 primary
# 遍，0.9.67 合并实测至 34（release_0.9.67 沿革）；其后
# fix_image_area_tap_matrix 增 imageface primary
# 遍至 35（本批沿革）。
if [ "$(grep -c 'MomentUndo.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'undo.o' build-app2.sh)" = 2 ]; then
  ok "E47-8 MomentUndo 构建接线 35 + undo.o ×2"
else
  bad "E47-8 构建接线漂移（MomentUndo.swift=$(grep -c 'MomentUndo.swift' build-app2.sh) undo.o=$(grep -c 'undo.o' build-app2.sh)）"
fi
# E47-9 选区替换断链接线（EDT-14 步 5 根治，
# fix_undo_step5_selection.md）：核心 noteText-
# WillChange 携 breaksBurst 形参（注释/声明/
# 合并窗守卫共 3 处），模型馈入面按被替换范
# 围非空传参恰 1——替换恒起新返回点的两端接
# 线在位（行为本体由 E47-3 的 h7/h8 用例锁）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'breaksBurst' "$UNDO")" = 3 ] \
   && [ "$(grep -c 'breaksBurst: range.length > 0' "$EMODEL")" = 1 ]; then
  ok "E47-9 替换断链接线：核心形参/守卫 + 模型按非空范围传参"
else
  bad "E47-9 替换断链接线漂移（UNDO breaksBurst=$(grep -c 'breaksBurst' "$UNDO") SRC传参=$(grep -c 'breaksBurst: range.length > 0' "$EMODEL")）"
fi

echo "[48] U4b 撤销回路场景（EDT-14 undo_redo_roundtrip，定案 impl_uitest_u4b.md / 矩阵 EDT-14）"
# U4b-1 场景注册全集：目录含 undo_redo_roundtrip
# 且八景名全在位（S1 + U4a 六景 + 本景），场景
# 本体枚举在位。
u4bok=1
for s in 'undo_redo_roundtrip' 'UITestScenarioUndoRedo' \
         'title_capsule_reedit' 'title_capsule_reedit_compact' \
         'title_caret_assert' 'title_commit_escape' \
         'done_capsule_cycle' 'slash_menu_flow' \
         'block_type_matrix'; do
  echo "$ucode" | grep -q "$s" || u4bok=0
done
if [ "$u4bok" = 1 ]; then
  ok "U4b-1 场景注册全集（八景，undo_redo_roundtrip 在位）"
else
  bad "U4b-1 场景注册缺名"
fi
# U4b-2 被测面接线：场景经漏斗与检查点喂入
# （undo()/redo() 直调漏斗、noteTextWillChange
# 检查点、toggleTodoChecked 压栈源），不另造
# 第二历史。
if echo "$ucode" | grep -q 'ed.undo()' \
   && echo "$ucode" | grep -q 'ed.redo()' \
   && echo "$ucode" | grep -q 'noteTextWillChange(' \
   && echo "$ucode" | grep -q 'toggleTodoChecked(todo)'; then
  ok "U4b-2 场景被测面 = E2 漏斗 + 检查点（无第二历史）"
else
  bad "U4b-2 场景未接漏斗/检查点"
fi
# U4b-3 断言锚：六面判据字面在位（合并计数/
# focus 回读串/幻影行/钳制深/余栈步行/单消费
# 计数）。
# 改指沿革（fix_undo_redo_apply）：幻影面判
# 据由去重行改指屏障行——幻影步改判屏障语义
# 后场景不再数 dedup 行（判据 = barrier 跳
# 步行 + 重做存活），字面改 'EDIT undo
# barrier'，六面构成不变。三轮改判沿革
# （refactor_undo_history_core）：屏障整组
# 退役后该字面在场景内只作「退役行缺席」的
# 过滤针（no_phantom_records 断言窗内恰 0
# 行），字面与六面构成仍不变。
u4bok=1
for s in 'burst_merged_4' 'focus_restored_sel' \
         'EDIT undo barrier' 'depth=100' \
         'EDIT undo 余栈' 'single_undo_one_line'; do
  echo "$ucode" | grep -q "$s" || u4bok=0
done
if [ "$u4bok" = 1 ]; then
  ok "U4b-3 六面断言锚在位（合并/选区/幻影/钳制/步行/单消费）"
else
  bad "U4b-3 断言锚缺失"
fi
# U4b-4 矩阵对应：EDT-14 行已回写 undo_redo_
# roundtrip 已覆盖（矩阵维护纪律：场景增删先
# 改矩阵）。
MATRIX=../../../../docs/reports/plan_selftest_coverage.md
if grep 'EDT-14' "$MATRIX" | grep -q 'undo_redo_roundtrip' \
   && grep 'EDT-14' "$MATRIX" | grep -q '已覆盖'; then
  ok "U4b-4 矩阵 EDT-14 行与场景对应（已覆盖回写）"
else
  bad "U4b-4 矩阵 EDT-14 行未回写"
fi

echo "[49] 签名面 AMFI 门（fix_install_signing_0958：0.9.58 起 macho-entitle 嵌坏签名面——LC 页哈希失效 + 签名区溢出 __LINKEDIT——而旧 verify 只回读 slot-5 自写值全程绿灯；本组锁根治三件）"
ENTOOL="$HOME/workspace/ios-tools/macho_entitle.py"
# tree 侧无 workspace 检出：回退部署态工具（同一脚本、
# 组版前已同步新版并对账哈希，见 release_0.9.60）。
[ -f "$ENTOOL" ] || ENTOOL="$HOME/ios-native/bin/macho-entitle"
# SG49-1 工具面：validate 全量校验存在、embed 收尾
# 自调 validate、__LINKEDIT 同步逻辑在位。
if [ -f "$ENTOOL" ] \
   && grep -q "def validate" "$ENTOOL" \
   && grep -q "validate(path, info_path)" "$ENTOOL" \
   && grep -q "find_linkedit" "$ENTOOL" \
   && grep -q "not inside __LINKEDIT" "$ENTOOL"; then
  ok "SG49-1 macho-entitle validate 在位且 embed 自调（AMFI 口径非自读）"
else
  bad "SG49-1 macho-entitle validate/embed 自调缺失"
fi
# SG49-2 构建双门：主程序与 appex 在 entitle 后各有
# 一道显式 validate 硬门（set -e 中断构建）。改判
# 沿革（0.9.61 装机根治）：计数口径不变（脚本内
# 调用点恰两处），但 appex 一道自本版起位于
# BUNDLE_WIDGET_EXT 门控块内、仅开关置 1 时执行
# （交付包不含 appex，见 [52]）；主程序一道恒执行。
nvg=$(grep -c '"$ENTITLE" validate' "$SH")
if [ "$nvg" = 2 ]; then
  ok "SG49-2 build-app2.sh validate 硬门恰两处（主程序恒行 + appex 门控内）"
else
  bad "SG49-2 validate 硬门数 = $nvg（应为 2）"
fi
# SG49-3 appex 版本单源同步：拷入后以主程序
# Info.plist 回写两键的步骤在位（静态 plist 版本
# 冻结脱钩的根治）。改判沿革（0.9.61）：该步骤
# 随 appex 拷入块一并受 BUNDLE_WIDGET_EXT 门控，
# 仅开关置 1 时执行；本条锁步骤在位、口径不变。
if grep -q "appex_plist" "$SH" \
   && grep -q "plistlib" "$SH"; then
  ok "SG49-3 appex 版本同步步骤在位（主程序 Info.plist 单源；随捆绑开关门控）"
else
  bad "SG49-3 appex 版本同步步骤缺失"
fi
# SG49-4 validate 行为对照（新增，补丁债偿还
# 批三，audit_patch_debt C-13）：SG49-1/2/3
# 皆在位锁——校验逻辑被掏空成自读自写、文本
# 仍可全绿（0.9.58 事故的断言面）。本条以本
# 地构建产物二进制为好样本，副本造两类坏样
# 本：代码页字节翻转（页哈希失效）、LC_CODE_
# SIGNATURE datasize 放大（签名区溢出
# __LINKEDIT）——恰为 0.9.58 的两处坏损；
# 断言 validate 退出码好 = 0、坏皆非 0。产
# 物缺失判红（fail-closed，与 [5] 产物面口
# 径一致）。负对照（空心 validate 替身必
# 红）见 repay_patch_debt_3.md。
if [ -f "$APPB/Moment" ] && [ -f "$ENTOOL" ]; then
  SG49TMP=$(mktemp -d)
  cp "$APPB/Moment" "$SG49TMP/good.bin"
  cp "$APPB/Moment" "$SG49TMP/badA.bin"
  cp "$APPB/Moment" "$SG49TMP/badB.bin"
  python3 - "$SG49TMP" <<'PYEOF'
import struct, sys
d = sys.argv[1]
b = bytearray(open(f"{d}/badA.bin", "rb").read())
b[100] ^= 0xFF
open(f"{d}/badA.bin", "wb").write(b)
b = bytearray(open(f"{d}/badB.bin", "rb").read())
ncmds = struct.unpack_from("<I", b, 16)[0]
off = 32
for _ in range(ncmds):
    cmd, size = struct.unpack_from("<II", b, off)
    if cmd == 0x1d:
        ds = struct.unpack_from("<I", b, off + 12)[0]
        struct.pack_into("<I", b, off + 12, ds + 0x10000)
    off += size
open(f"{d}/badB.bin", "wb").write(b)
PYEOF
  python3 "$ENTOOL" validate "$SG49TMP/good.bin" >/dev/null 2>&1
  SG49G=$?
  python3 "$ENTOOL" validate "$SG49TMP/badA.bin" >/dev/null 2>&1
  SG49A=$?
  python3 "$ENTOOL" validate "$SG49TMP/badB.bin" >/dev/null 2>&1
  SG49B=$?
  rm -rf "$SG49TMP"
  if [ "$SG49G" = 0 ] && [ "$SG49A" != 0 ] && [ "$SG49B" != 0 ]; then
    ok "SG49-4 validate 行为对照（好样本过/页哈希坏样本拒/签名区溢出拒）"
  else
    bad "SG49-4 validate 行为对照失败（good=$SG49G badA=$SG49A badB=$SG49B）"
  fi
else
  bad "SG49-4 产物二进制或签名工具缺失（行为对照无样本）"
fi

echo "[50] 跨块选区一期（F-09 桥接层，定案 plan_cross_block_selection §8.1 / impl_cross_block_selection_p1.md）"
# X50-1 桥接层单点：纯核心符号全集 + 桥接层入
# 口全集 + 模型选区状态声明集恒等（点名集版，
# 补丁债偿还批三改判，audit_patch_debt C-11：
# 旧式以 $SRC 内计数 = 1 锁声明单点——声明搬
# 去别文件计数照样绿、单点命题落空；改跨
# *.swift 提取全部 @Published var xsel 声明
# 行成集，与登记集 {MomentEditorModel.swift:
# @Published var xsel: XSel?} 恒等，声明搬
# 家/改型/新增第二选区模型皆红。登记集文
# 件名沿革：拆分 B14 后 xsel 声明随 Editor-
# Model 迁 MomentEditorModel.swift，登记集
# 改判新文件名（声明行逐字不变）。
x50ok=1
for s in 'struct XSel:' 'enum XSelCore' \
         'static func splitRuns' \
         'static func guardSpan' \
         'static func plainResultColumns' \
         'static func k5SegmentColumns' \
         'static func selectedText' \
         'static func ordered'; do
  grep -q -- "$s" "$XSEL" || x50ok=0
done
for s in 'func setXSel' 'func selectAllXSel' \
         'func replaceXSel' 'func replaceRangeUnits' \
         'func collapseXSel' \
         'func noteXSelNativeSelection' \
         'func xselRowCovered'; do
  grep -q -- "$s" "$XSELB" || x50ok=0
done
X50OUT=$(python3 - . <<'PYEOF'
import os, sys
decls = set()
for f in sorted(os.listdir(sys.argv[1])):
    if f.endswith(".swift"):
        for l in open(os.path.join(sys.argv[1], f),
                      encoding="utf-8").read().splitlines():
            if "@Published var xsel" in l \
                    and not l.strip().startswith("//"):
                decls.add((f, l.strip()))
if decls != {("MomentEditorModel.swift",
              "@Published var xsel: XSel?")}:
    print("X50-1 decls:", sorted(decls))
    sys.exit(1)
sys.exit(0)
PYEOF
)
[ -n "$X50OUT" ] && echo "$X50OUT" | sed 's/^/  /'
[ -z "$X50OUT" ] || x50ok=0
if [ "$x50ok" = 1 ]; then
  ok "X50-1 桥接层单点（核心 8 符号 + 桥接 7 入口 + xsel 声明集恒等）"
else
  bad "X50-1 桥接层符号/状态漂移"
fi
# X50-2 核心行为表驱动：MomentXSel.swift 与内
# 嵌断言体以宿主 swiftc 编译运行——行内劈分
# （含代理对对齐）/端点排序/源码禁区钳制/选区
# 文本/双路径结果列，任一不符即红（断言体与
# ops.rs 语义同源；沿 E47-3 先例）。
X50D=$(mktemp -d)
cat > "$X50D/main.swift" <<'XSELEOF'
// F-09 一期 XSelCore 行为表驱动（verify [50] X50-2）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

func R(_ t: String, bold: Bool = false) -> [String: Any] {
    var d: [String: Any] = ["text": t]
    if bold { d["bold"] = true }
    return d
}
func texts(_ runs: [[String: Any]]) -> [String] {
    runs.map { $0["text"] as? String ?? "?" }
}

// ── splitRuns ──
var sp = XSelCore.splitRuns([R("hello "), R("world")],
                            atUTF16: 6)
check(texts(sp.head) == ["hello "]
      && texts(sp.tail) == ["world"], "split boundary")
sp = XSelCore.splitRuns([R("hello "), R("world", bold: true)],
                        atUTF16: 8)
check(texts(sp.head) == ["hello ", "wo"]
      && texts(sp.tail) == ["rld"], "split mid-run")
check((sp.tail[0]["bold"] as? Bool) == true,
      "split keeps marks on tail half")
check((sp.head[1]["bold"] as? Bool) == true,
      "split keeps marks on head half")
sp = XSelCore.splitRuns([R("abc")], atUTF16: 0)
check(sp.head.isEmpty && texts(sp.tail) == ["abc"],
      "split at 0")
sp = XSelCore.splitRuns([R("abc")], atUTF16: 3)
check(texts(sp.head) == ["abc"] && sp.tail.isEmpty,
      "split at end")
// 代理对：a(1) 😀(2) b(1)；偏移 2 落在 😀 内部 →
// 进到其后（head 含 😀），与 Web utf16_byte_index
// 的标量对齐口径一致。
sp = XSelCore.splitRuns([R("a😀b")], atUTF16: 2)
check(texts(sp.head) == ["a😀"] && texts(sp.tail) == ["b"],
      "split surrogate snaps forward")
sp = XSelCore.splitRuns([R("a😀b")], atUTF16: 1)
check(texts(sp.head) == ["a"] && texts(sp.tail) == ["😀b"],
      "split before surrogate")

// ── ordered ──
let sel1 = XSel(anchorId: "c", anchorOff: 3,
                focusId: "a", focusOff: 2,
                fromStart: false, toEnd: false)
let ord1 = XSelCore.ordered(sel1, unitIds: ["a", "b", "c"])
check(ord1?.s.id == "a" && ord1?.s.off == 2
      && ord1?.e.id == "c" && ord1?.e.off == 3
      && ord1?.sIdx == 0 && ord1?.eIdx == 2,
      "ordered swaps reversed endpoints")
check(XSelCore.ordered(sel1, unitIds: ["a", "b"]) == nil,
      "ordered missing endpoint nil")
let selSame = XSel(anchorId: "a", anchorOff: 5,
                   focusId: "a", focusOff: 2,
                   fromStart: false, toEnd: false)
let ordSame = XSelCore.ordered(selSame, unitIds: ["a"])
check(ordSame?.s.off == 2 && ordSame?.e.off == 5,
      "ordered same unit by offset")

// ── guardSpan ──
let gu: [XSelUnitInfo] = [
    XSelUnitInfo(id: "p1", isSource: false, utf16Length: 4),
    XSelUnitInfo(id: "code", isSource: true, utf16Length: 9),
    XSelUnitInfo(id: "p2", isSource: false, utf16Length: 6),
]
var g = XSelCore.guardSpan(
    anchor: XSelPos(id: "p1", off: 1),
    focus: XSelPos(id: "p2", off: 3), units: gu)
check(g.id == "p1" && g.off == 4,
      "guardSpan forward clamps to prev tail")
g = XSelCore.guardSpan(
    anchor: XSelPos(id: "p2", off: 1),
    focus: XSelPos(id: "p1", off: 2), units: gu)
check(g.id == "p2" && g.off == 0,
      "guardSpan backward clamps to anchor-side edge")
g = XSelCore.guardSpan(
    anchor: XSelPos(id: "p1", off: 1),
    focus: XSelPos(id: "p1", off: 3), units: gu)
check(g.id == "p1" && g.off == 3,
      "guardSpan same unit untouched")
let gu2: [XSelUnitInfo] = [
    XSelUnitInfo(id: "p1", isSource: false, utf16Length: 4),
    XSelUnitInfo(id: "p2", isSource: false, utf16Length: 6),
]
g = XSelCore.guardSpan(
    anchor: XSelPos(id: "p1", off: 0),
    focus: XSelPos(id: "p2", off: 6), units: gu2)
check(g.id == "p2" && g.off == 6,
      "guardSpan no source passes")

// ── selectedText ──
let tunits: [(id: String, text: String)] = [
    (id: "a", text: "hello"), (id: "b", text: "mid"),
    (id: "c", text: "world!"),
]
let selT = XSel(anchorId: "a", anchorOff: 2,
                focusId: "c", focusOff: 3,
                fromStart: false, toEnd: false)
check(XSelCore.selectedText(selT, units: tunits)
        == "llo\n\nmid\n\nwor", "selectedText slices+joins")
let selT2 = XSel(anchorId: "c", anchorOff: 3,
                 focusId: "a", focusOff: 2,
                 fromStart: false, toEnd: false)
check(XSelCore.selectedText(selT2, units: tunits)
        == "llo\n\nmid\n\nwor", "selectedText reversed same")

// ── plainResultColumns ──
var pr = XSelCore.plainResultColumns(
    head: [R("ab")], tail: [R("yz")], text: "X",
    enter: false)
check(pr.cols.count == 1
      && texts(pr.cols[0]) == ["ab", "X", "yz"]
      && pr.caretCol == 0 && pr.caretOff == 3,
      "plain single line merges tail")
pr = XSelCore.plainResultColumns(
    head: [R("ab")], tail: [R("yz")], text: "X\nY",
    enter: false)
check(pr.cols.count == 2
      && texts(pr.cols[0]) == ["ab", "X"]
      && texts(pr.cols[1]) == ["Y", "yz"]
      && pr.caretCol == 1 && pr.caretOff == 1,
      "plain two lines tail in last col")
pr = XSelCore.plainResultColumns(
    head: [R("ab")], tail: [R("yz")], text: "X\n\nZ",
    enter: false)
check(pr.cols.count == 3 && pr.cols[1].isEmpty
      && texts(pr.cols[2]) == ["Z", "yz"]
      && pr.caretCol == 2 && pr.caretOff == 1,
      "plain empty middle line is empty col")
pr = XSelCore.plainResultColumns(
    head: [R("ab")], tail: [R("yz")], text: "",
    enter: true)
check(pr.cols.count == 2
      && texts(pr.cols[0]) == ["ab"]
      && texts(pr.cols[1]) == ["yz"]
      && pr.caretCol == 1 && pr.caretOff == 0,
      "plain enter head/tail two cols")
pr = XSelCore.plainResultColumns(
    head: [R("ab")], tail: [R("yz")], text: "",
    enter: false)
check(pr.cols.count == 1
      && texts(pr.cols[0]) == ["ab", "yz"]
      && pr.caretOff == 2, "plain delete joins head+tail")

// ── k5SegmentColumns ──
var k5 = XSelCore.k5SegmentColumns(
    head: [R("ab")], tail: [R("yz")], text: "X\nY",
    enter: false)
check(k5.segCols.count == 2
      && texts(k5.segCols[0]) == ["ab", "X"]
      && texts(k5.segCols[1]) == ["Y"]
      && k5.tailCol != nil
      && texts(k5.tailCol!) == ["yz"]
      && !k5.caretInTail && k5.caretCol == 1
      && k5.caretOff == 1,
      "k5 tail stays separate block")
k5 = XSelCore.k5SegmentColumns(
    head: [R("ab")], tail: [], text: "X", enter: false)
check(k5.tailCol == nil && k5.segCols.count == 1
      && k5.caretCol == 0 && k5.caretOff == 3,
      "k5 empty tail no block (select-all delete)")
k5 = XSelCore.k5SegmentColumns(
    head: [R("ab")], tail: [R("yz")], text: "",
    enter: true)
check(k5.segCols.count == 1 && k5.caretInTail
      && k5.tailCol != nil
      && texts(k5.tailCol!) == ["yz"],
      "k5 enter tail carried by end segment")

if failures == 0 {
    print("XSEL_CORE_PASS")
} else {
    print("XSEL_CORE_FAIL \(failures)")
    exit(1)
}
XSELEOF
SWIFTC50=""
for c50 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c50" ] && [ -x "$c50" ]; then
    SWIFTC50="$c50"; break
  fi
done
if [ -n "$SWIFTC50" ] \
   && "$SWIFTC50" -O -o "$X50D/xsel_test" \
        "$XSEL" "$X50D/main.swift" 2>"$X50D/err.log" \
   && [ "$("$X50D/xsel_test" 2>/dev/null)" = "XSEL_CORE_PASS" ]; then
  ok "X50-2 核心行为表驱动全过（劈分/排序/钳制/选区文本/双路径结果列）"
else
  bad "X50-2 核心行为表驱动失败（swiftc=$SWIFTC50，详见编译/运行输出）"
  sed 's/^/    X50-2: /' "$X50D/err.log" | head -5
  "$X50D/xsel_test" 2>/dev/null | sed 's/^/    X50-2: /' | head -5
fi
rm -rf "$X50D"
# X50-3 动作面接线全集：Cmd+A/C/X 与菜单覆写
# （copy/cut/selectAll/canPerformAction 各一）+
# 选区在位分流点 5 处（paste/shouldChange/
# didChangeSelection/handlePaste/菜单判定面）。
# 沿革：拆分 B10 后菜单覆写四件与在位分流全
# 集随 EditorTextView/BlockTextView 迁
# MomentEditorText.swift——四覆写与分流计数
# 改指 $ETEXT；全选/替换两计数改判
# $SRC+$ETEXT 合计恒 3/6（同行算术和式，
# 锁内容不变）。
# 改指沿革：拆分 B14 后合计式中原 $SRC 项随 EditorModel 迁 MomentEditorModel.swift 改判 $EMODEL 项（合计值不变）。
if [ "$(( $(grep -c 'selectAllXSel()' "$EMODEL") + $(grep -c 'selectAllXSel()' "$ETEXT") ))" = 3 ] \
   && [ "$(( $(grep -c 'replaceXSel(text:' "$EMODEL") + $(grep -c 'replaceXSel(text:' "$ETEXT") ))" = 6 ] \
   && [ "$(grep -c 'override func copy' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'override func cut' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'override func selectAll' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'override func canPerformAction' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'ed.xsel != nil' "$ETEXT")" = 5 ]; then
  ok "X50-3 动作面接线（全选 3 入口/替换 6 调用/菜单覆写 4 件/在位分流 5 点）"
else
  bad "X50-3 动作面接线漂移（selectAll=$(( $(grep -c 'selectAllXSel()' "$EMODEL") + $(grep -c 'selectAllXSel()' "$ETEXT") )) replace=$(( $(grep -c 'replaceXSel(text:' "$EMODEL") + $(grep -c 'replaceXSel(text:' "$ETEXT") )) inplace=$(grep -c 'ed.xsel != nil' "$ETEXT")）"
fi
# X50-4 守卫集：只读禁入两点（全选/替换）+ 组
# 字收拢挂组字判定点 + 失效对账入口 + 陈旧清
# 选 Diag。沿革：拆分 B10 后收拢点与对账入
# 口随 BlockTextView 迁 MomentEditorText
# .swift——单点腿改指 $ETEXT、收拢全集改判
# $SRC+$ETEXT 合计恒 5（同行算术和式）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'library.isReadOnly' "$XSELB")" = 2 ] \
   && [ "$(grep -c 'parent.editor?.collapseXSel()' "$ETEXT")" = 1 ] \
   && [ "$(( $(grep -c 'collapseXSel()' "$EMODEL") + $(grep -c 'collapseXSel()' "$ETEXT") ))" = 5 ] \
   && [ "$(grep -c 'ed.noteXSelNativeSelection(' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'EDIT xsel stale cleared' "$XSELB")" = 1 ]; then
  ok "X50-4 守卫集（只读 2/组字收拢 1+收拢全集 5/对账入口 1/陈旧清选 1）"
else
  bad "X50-4 守卫集接线漂移"
fi
# X50-5 单步撤销 + op 锚：replaceRangeUnits 内
# pushHistory 恰一（跨块替换 = 单个撤销步）+
# Diag 同 Web 式 + K5 atoms 行 + 列表 start 单
# 点复用（shiftListStart 4 调用点 = 双路径首尾
# 容器各一）。
if [ "$(grep -c 'pushHistory()' "$XSELB")" = 1 ] \
   && [ "$(grep -c 'EDIT replace range' "$XSELB")" = 1 ] \
   && [ "$(grep -c 'atoms kept=' "$XSELB")" = 1 ] \
   && [ "$(grep -c 'shiftListStart(' "$XSELB")" = 4 ]; then
  ok "X50-5 替换单步撤销（pushHistory 恰 1）+ Diag 同式 + start 单点复用 4 点"
else
  bad "X50-5 op 锚漂移（pushHistory=$(grep -c 'pushHistory()' "$XSELB") shift=$(grep -c 'shiftListStart(' "$XSELB")）"
fi
# X50-6 呈现接线：行面覆盖判定挂 BlockRow +
# 高亮令牌单点（T.xselHighlight 定义 + 行面消
# 费）+ 色值与 Web 同。计数沿革：一期 2/2（令
# 牌定义 + 行面消费、dynA 明暗两值）；二期加
# UIColor 变体令牌（段内分段着色：定义 + 属性
# 层消费 + 注记）后为 7/3——期望合法变更（同
# J20-12 先例），分段面明细由 [51] X51-4 分锁。
# 改判沿革（拆分 B7）：xselHighlight 家族定义
# （含 xselHighlightUI 与 0x0069D9 三值）随
# 令牌族迁 MomentTokens.swift——令牌计数
# 改判 $SRC+$TOKENS 合计恒 7、色值计数扩
# 两文件（照合计式，不增棘轮存量）。
# 再沿革（拆分 B10）：行面消费 2 点随编辑器
# 文本族迁 MomentEditorText.swift，令牌计数
# 改判 $SRC+$TOKENS+$ETEXT 合计恒 7（同行
# 算术和式；色值面段内零命中、不扩）。
# 三沿革（拆分 B13）：覆盖判定点与行面消费
# 余点随 BlockRow 迁 MomentEditorView
# .swift——覆盖判定计数改指 $EVIEW、令牌
# 计数改判四文件合计恒 7（同式）。
if [ "$(grep -c 'xselRowCovered(block)' "$EVIEW")" = 1 ] \
   && [ "$(( $(grep -c 'xselHighlight' "$SRC") + $(grep -c 'xselHighlight' "$TOKENS") + $(grep -c 'xselHighlight' "$ETEXT") + $(grep -c 'xselHighlight' "$EVIEW") ))" = 7 ] \
   && [ "$(grep -o '0x0069D9' "$SRC" "$TOKENS" | wc -l | tr -d ' ')" = 3 ]; then
  ok "X50-6 行面高亮接线（覆盖判定 1/令牌定义+消费+注记 7/Web 同值 0x0069D9 ×3）"
else
  bad "X50-6 呈现接线漂移"
fi
# X50-7 构建接线：两新文件在 build-app2.sh 全
# 遍登记（26 处 = 25 遍输入 + primary 遍）且
# xsel.o / xsel_bridge.o 各恰 2 处（自有
# primary 遍产出 + 主链接行）。状态栏采样批
# 新增 statusbar/statusbar_bridge 两 primary
# 遍后登记数各 28；图片加载键控批新增
# imageload primary 遍后各 29；状态栏二轮批
# 新增 statusbar_image/splash_host 两 primary
# 遍后各 31；状态栏回退批整遍拆除渲染采样
# 器 primary 遍后各 30——期望合法变更
# （fix_statusbar_sampling.md /
# fix_image_card_load.md /
# fix_statusbar_dynamic.md /
# fix_statusbar_rollback_all.md 沿革，同
# DT46-6 口径）；其后快照恢复批增 bridge_
# restore primary 遍后各 31；采样去除批整
# 遍拆除采样两文件 primary 遍后各 29
# （remove_statusbar_sampling 沿革）；其后
# 补丁债偿还批一增 treewait primary 遍至
# 各 30（repay_patch_debt_1 沿革）；其后
# 补丁债偿还批二增 blockkind primary 遍
# 至各 31（repay_patch_debt_2 沿革）；其后状态栏原生适应批增三文件
# primary 遍，0.9.67 合并实测至各 34（release_0.9.67 沿革）；其后
# fix_image_area_tap_matrix 增 imageface primary 遍至各 35（本批沿革）。
if [ "$(grep -c 'MomentXSel.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'MomentXSelBridge.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'xsel.o' build-app2.sh)" = 2 ] \
   && [ "$(grep -c 'xsel_bridge.o' build-app2.sh)" = 2 ]; then
  ok "X50-7 构建接线（双文件各 37 + xsel.o/xsel_bridge.o 各 ×2）"
else
  bad "X50-7 构建接线漂移（XSel=$(grep -c 'MomentXSel.swift' build-app2.sh) Bridge=$(grep -c 'MomentXSelBridge.swift' build-app2.sh)）"
fi

echo "[51] 跨块选区二期（F-09 Shift+方向任意端点扩展 + 段内分段着色，定案 plan_cross_block_selection §8.1 二期 / impl_cross_block_selection_p2.md）"
# X51-1 二期符号单点：纯核心决策全集（方向枚
# 举/stepChar/横向接管/纵向决策/分段计算）+
# 桥接层扩展与分段查询两入口。
x51ok=1
for s in 'enum XSelDirection' \
         'static func stepChar' \
         'static func extendHorizontal' \
         'static func verticalFocus' \
         'static func segmentRange'; do
  grep -q -- "$s" "$XSEL" || x51ok=0
done
for s in 'func xselExtend' 'func xselSegment'; do
  grep -q -- "$s" "$XSELB" || x51ok=0
done
if [ "$x51ok" = 1 ]; then
  ok "X51-1 二期符号单点（核心 5 符号 + 桥接 2 入口）"
else
  bad "X51-1 二期符号漂移"
fi
# X51-2 扩展决策表驱动：MomentXSel.swift 与内
# 嵌断言体以宿主 swiftc 编译运行——字符步进
# （代理对/跨界/文档端钳）/横向接管判定/纵向
# 决策全表/分段计算，任一不符即红（断言体与
# editor.js xselExtend/stepChar/paintXsel 语
# 义同源；沿 X50-2 先例）。
X51D=$(mktemp -d)
cat > "$X51D/main.swift" <<'XSELEOF'
// F-09 二期 XSelCore 扩展决策表驱动（verify [51] X51-2）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
func P(_ id: String, _ off: Int) -> XSelPos {
    XSelPos(id: id, off: off)
}

// 单元表：a="ab"(2)、b="😀x"(UTF-16 3)、c=""(0)。
let U: [(id: String, text: String)] = [
    (id: "a", text: "ab"),
    (id: "b", text: "😀x"),
    (id: "c", text: ""),
]

// ── stepChar ──
check(XSelCore.stepChar(units: U, idx: 0, off: 0, dir: 1)
        == P("a", 1), "step bmp forward")
check(XSelCore.stepChar(units: U, idx: 0, off: 2, dir: 1)
        == P("b", 0), "step crosses to next head")
check(XSelCore.stepChar(units: U, idx: 1, off: 0, dir: 1)
        == P("b", 2), "step skips surrogate pair")
check(XSelCore.stepChar(units: U, idx: 1, off: 2, dir: 1)
        == P("b", 3), "step after pair")
check(XSelCore.stepChar(units: U, idx: 1, off: 3, dir: 1)
        == P("c", 0), "step crosses into empty unit")
check(XSelCore.stepChar(units: U, idx: 2, off: 0, dir: 1)
        == P("c", 0), "step clamps at doc end")
check(XSelCore.stepChar(units: U, idx: 2, off: 0, dir: -1)
        == P("b", 3), "step back to prev tail")
check(XSelCore.stepChar(units: U, idx: 1, off: 2, dir: -1)
        == P("b", 0), "step back over pair")
check(XSelCore.stepChar(units: U, idx: 1, off: 3, dir: -1)
        == P("b", 2), "step back bmp")
check(XSelCore.stepChar(units: U, idx: 0, off: 1, dir: -1)
        == P("a", 0), "step back to head")
check(XSelCore.stepChar(units: U, idx: 0, off: 0, dir: -1)
        == P("a", 0), "step clamps at doc start")

// ── extendHorizontal 接管判定 ──
// 入口（原无选区）：跨界才接管、同块放行。
var eh = XSelCore.extendHorizontal(
    anchor: P("a", 2), focus: P("a", 2), hadSel: false,
    dir: 1, units: U)
check(eh != nil && eh!.focus == P("b", 0),
      "extend entry crosses boundary")
eh = XSelCore.extendHorizontal(
    anchor: P("a", 0), focus: P("a", 0), hadSel: false,
    dir: 1, units: U)
check(eh == nil, "extend entry in-block passes")
eh = XSelCore.extendHorizontal(
    anchor: P("b", 0), focus: P("b", 0), hadSel: false,
    dir: -1, units: U)
check(eh != nil && eh!.focus == P("a", 2),
      "extend entry crosses backward")
// 已有选区：同块步进亦接管（焦点逐格走）。
eh = XSelCore.extendHorizontal(
    anchor: P("a", 0), focus: P("a", 1), hadSel: true,
    dir: 1, units: U)
check(eh != nil && eh!.anchor == P("a", 0)
      && eh!.focus == P("a", 2),
      "extend with sel steps in-block")
// 焦点单元不在表中：不接管。
eh = XSelCore.extendHorizontal(
    anchor: P("a", 0), focus: P("zz", 0), hadSel: true,
    dir: 1, units: U)
check(eh == nil, "extend focus gone passes")

// ── verticalFocus 决策表 ──
let F = P("b", 1)
check(XSelCore.verticalFocus(
        hadSel: false, focus: F, onEdge: false,
        sameHit: P("b", 0), crossHit: nil,
        docClamp: nil) == nil,
      "vertical in-block entry passes")
check(XSelCore.verticalFocus(
        hadSel: true, focus: F, onEdge: false,
        sameHit: P("b", 0), crossHit: nil,
        docClamp: nil) == P("b", 0),
      "vertical in-block with sel takes hit")
check(XSelCore.verticalFocus(
        hadSel: true, focus: F, onEdge: false,
        sameHit: nil, crossHit: nil,
        docClamp: nil) == nil,
      "vertical in-block no hit fails")
check(XSelCore.verticalFocus(
        hadSel: false, focus: F, onEdge: true,
        sameHit: nil, crossHit: P("a", 2),
        docClamp: nil) == P("a", 2),
      "vertical edge cross hit entry")
check(XSelCore.verticalFocus(
        hadSel: true, focus: F, onEdge: true,
        sameHit: nil, crossHit: P("c", 0),
        docClamp: nil) == P("c", 0),
      "vertical edge cross hit with sel")
check(XSelCore.verticalFocus(
        hadSel: false, focus: F, onEdge: true,
        sameHit: nil, crossHit: nil,
        docClamp: F) == nil,
      "vertical doc clamp at focus passes entry")
check(XSelCore.verticalFocus(
        hadSel: true, focus: F, onEdge: true,
        sameHit: nil, crossHit: nil,
        docClamp: F) == F,
      "vertical doc clamp at focus with sel")
check(XSelCore.verticalFocus(
        hadSel: false, focus: F, onEdge: true,
        sameHit: nil, crossHit: nil,
        docClamp: P("a", 0)) == P("a", 0),
      "vertical doc clamp moves entry")
check(XSelCore.verticalFocus(
        hadSel: false, focus: F, onEdge: true,
        sameHit: nil, crossHit: nil,
        docClamp: nil) == nil,
      "vertical edge nothing fails")

// ── segmentRange 分段计算 ──
let ids = ["a", "b", "c"]
let lens = [2, 3, 0]
let selAB = XSel(anchorId: "a", anchorOff: 1,
                 focusId: "c", focusOff: 0,
                 fromStart: false, toEnd: false)
var sg = XSelCore.segmentRange(sel: selAB, unitIds: ids,
                               unitLens: lens, idx: 0)
check(sg != nil && sg!.from == 1 && sg!.to == 2,
      "segment start unit tail part")
sg = XSelCore.segmentRange(sel: selAB, unitIds: ids,
                           unitLens: lens, idx: 1)
check(sg != nil && sg!.from == 0 && sg!.to == 3,
      "segment middle unit whole")
sg = XSelCore.segmentRange(sel: selAB, unitIds: ids,
                           unitLens: lens, idx: 2)
check(sg != nil && sg!.from == 0 && sg!.to == 0,
      "segment end unit head part")
let selRev = XSel(anchorId: "c", anchorOff: 0,
                  focusId: "a", focusOff: 1,
                  fromStart: false, toEnd: false)
sg = XSelCore.segmentRange(sel: selRev, unitIds: ids,
                           unitLens: lens, idx: 0)
check(sg != nil && sg!.from == 1 && sg!.to == 2,
      "segment reversed same span")
let selOne = XSel(anchorId: "b", anchorOff: 0,
                  focusId: "b", focusOff: 2,
                  fromStart: false, toEnd: false)
check(XSelCore.segmentRange(sel: selOne, unitIds: ids,
                            unitLens: lens, idx: 0) == nil,
      "segment outside before nil")
sg = XSelCore.segmentRange(sel: selOne, unitIds: ids,
                           unitLens: lens, idx: 1)
check(sg != nil && sg!.from == 0 && sg!.to == 2,
      "segment single unit between ends")
check(XSelCore.segmentRange(sel: selOne, unitIds: ids,
                            unitLens: lens, idx: 2) == nil,
      "segment outside after nil")
let selGone = XSel(anchorId: "zz", anchorOff: 0,
                   focusId: "a", focusOff: 1,
                   fromStart: false, toEnd: false)
check(XSelCore.segmentRange(sel: selGone, unitIds: ids,
                            unitLens: lens, idx: 0) == nil,
      "segment endpoint gone nil")

if failures == 0 {
    print("XSEL_EXT_PASS")
} else {
    print("XSEL_EXT_FAIL \(failures)")
    exit(1)
}
XSELEOF
SWIFTC51=""
for c51 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c51" ] && [ -x "$c51" ]; then
    SWIFTC51="$c51"; break
  fi
done
if [ -n "$SWIFTC51" ] \
   && "$SWIFTC51" -O -o "$X51D/xsel_ext_test" \
        "$XSEL" "$X51D/main.swift" 2>"$X51D/err.log" \
   && [ "$("$X51D/xsel_ext_test" 2>/dev/null)" = "XSEL_EXT_PASS" ]; then
  ok "X51-2 扩展决策表驱动全过（步进/接管/纵向决策/分段）"
else
  bad "X51-2 扩展决策表驱动失败（swiftc=$SWIFTC51，详见编译/运行输出）"
  sed 's/^/    X51-2: /' "$X51D/err.log" | head -5
  "$X51D/xsel_ext_test" 2>/dev/null | sed 's/^/    X51-2: /' | head -5
fi
rm -rf "$X51D"
# X51-3 扩展接线（点名集版，补丁债偿还批三
# 改判，audit_patch_debt C-11）：xselExtend
# 调用按 dir 实参归名集 {在位支三元
# left/up、right/down，无选区入口 native
# 四向} 恒等 + 定义/活动端跟踪/量测函数具
# 名定义集 {xselExtend 定义、noteXSel-
# Selection 定义+委托回调、tvForBlock、
# hitOffset} 恒等 + lineBoxes 私有形零残
# 留（代码行口径）。旧式五计数（6/2/0/1/
# 1）同数异点不可辨，改判后摘一添一皆点名
# 红（负对照见 repay_patch_debt_3.md）。
# 普查面沿革：拆分 B10 后 noteXSelSelection
# 定义与委托回调随 EditorTextView 迁
# MomentEditorText.swift，普查行集改
# $SRC+$ETEXT 拼接（点名集恒等不变；段内
# xselExtend(/lineBoxes 皆零、不扰调用面与
# 残留面）。
# 再沿革：拆分 B14 后 tvForBlock/hitOffset
# 两定义随 EditorModel 迁 MomentEditor-
# Model.swift，普查行集扩 +$EMODEL 拼接
# （点名集恒等不变）。
X513OUT=$(python3 - "$SRC" "$XSELB" "$ETEXT" "$EMODEL" <<'PYEOF'
import re, sys
from collections import Counter
SRC = open(sys.argv[1], encoding="utf-8").read().splitlines() \
    + open(sys.argv[3], encoding="utf-8").read().splitlines() \
    + open(sys.argv[4], encoding="utf-8").read().splitlines()
XSELB = open(sys.argv[2], encoding="utf-8").read().splitlines()
def code(lines):
    return [(i, l) for i, l in enumerate(lines)
            if not l.strip().startswith("//")]
fails = []
ext = Counter()
for i, l in code(SRC):
    if "xselExtend(" in l:
        win = "\n".join(SRC[i:i + 3])
        if "native: nat" in win:
            m = re.search(r"dir: \.(\w+)", win)
            ext[f"native.{m.group(1)}"] += 1
        elif "code ==" in win:
            m = re.search(r"\? \.(\w+) : \.(\w+)", win)
            ext[f"active.{m.group(1)}/{m.group(2)}"] += 1
        else:
            ext[f"UNNAMED@{i + 1}"] += 1
want = Counter({"active.left/up": 1, "active.right/down": 1,
                "native.left": 1, "native.right": 1,
                "native.up": 1, "native.down": 1})
if ext != want:
    fails.append(f"extend {dict(ext)}")
defs = Counter()
for _, l in code(XSELB):
    if "func xselExtend(" in l:
        defs["xselExtend.def"] += 1
for pat, key in [("func noteXSelSelection()", "noteSel.def"),
                 ("?.noteXSelSelection()", "noteSel.call"),
                 ("func tvForBlock(", "tvForBlock.def"),
                 ("func hitOffset(", "hitOffset.def")]:
    defs[key] = sum(1 for _, l in code(SRC) if pat in l)
if defs != Counter({"xselExtend.def": 1, "noteSel.def": 1,
                    "noteSel.call": 1, "tvForBlock.def": 1,
                    "hitOffset.def": 1}):
    fails.append(f"defs {dict(defs)}")
if any("private func lineBoxes" in l for _, l in code(SRC)):
    fails.append("lineBoxes private residue")
for f in fails:
    print("X51-3:", f)
sys.exit(1 if fails else 0)
PYEOF
)
X513CODE=$?
[ -n "$X513OUT" ] && echo "$X513OUT" | sed 's/^/  /'
if [ "$X513CODE" = 0 ]; then
  ok "X51-3 扩展接线点名集（调用六点/定义集/零残留）恒等"
else
  bad "X51-3 扩展接线漂移（见上 X51-3 行）"
fi
# X51-4 分段着色接线（具名集版，补丁债偿还
# 批三改判，audit_patch_debt C-11）：旧式计
# 数把注释注记一并计入（refresh 4 = 定义 +
# 调用 + 注记 2；令牌 3 = 定义 + 消费 + 注
# 记 1）——注释增删即误红。改代码行口径具
# 名集：refreshXSelHighlight {定义， 段内
# 自调}、xselHighlightUI {定义， 消费}、
# 分段查询单点且位于 refreshXSelHighlight
# 段内、桥接层行面收窄严格不等式单点，恒
# 等（负对照见 repay_patch_debt_3.md）。
# 沿革（拆分 B7）：xselHighlightUI 定义随令牌
# 族迁 MomentTokens.swift——ui 具名集扩读
# $TOKENS（定义在令牌文件、消费在 $SRC，
# 具名集恒等不变）；refresh/seg 仍只读 $SRC。
# 再沿革（拆分 B10）：refreshXSelHighlight
# 定义/自调、xselSegment 查询点与 xselHigh-
# lightUI 消费随 BlockTextView 迁 Moment-
# EditorText.swift——主读面改指 $ETEXT（具名
# 集恒等不变），ui.def 仍自 $TOKENS 计。
X514OUT=$(python3 - "$ETEXT" "$XSELB" "$TOKENS" <<'PYEOF'
import re, sys
from collections import Counter
SRC = open(sys.argv[1], encoding="utf-8").read().splitlines()
XSELB = open(sys.argv[2], encoding="utf-8").read().splitlines()
TOK = open(sys.argv[3], encoding="utf-8").read().splitlines()
def code(lines):
    return [(i, l) for i, l in enumerate(lines)
            if not l.strip().startswith("//")]
r4 = Counter()
for _, l in code(SRC):
    if "refreshXSelHighlight" in l:
        r4["refresh.def" if "private func refreshXSelHighlight(" in l
           else "refresh.call"] += 1
    if "xselHighlightUI" in l:
        r4["ui.def" if "static var xselHighlightUI" in l
           else "ui.use"] += 1
for _, l in code(TOK):
    if "xselHighlightUI" in l:
        r4["ui.def" if "static var xselHighlightUI" in l
           else "ui.use"] += 1
segq = [i for i, l in code(SRC) if "xselSegment(forBlockId:" in l]
ra = next((i for i, l in enumerate(SRC)
           if "private func refreshXSelHighlight" in l), -1)
rb = len(SRC)
for i in range(ra + 1, len(SRC)):
    if re.match(r"    private func |    func ", SRC[i]):
        rb = i
        break
seg_ok = len(segq) == 1 and ra <= segq[0] < rb
ineq = sum(1 for _, l in code(XSELB)
           if "t > units[ord.sIdx].topIndex" in l)
if r4 != Counter({"refresh.def": 1, "refresh.call": 1,
                  "ui.def": 1, "ui.use": 1}) \
        or not seg_ok or ineq != 1:
    print(f"X51-4: {dict(r4)} seg_ok={seg_ok} ineq={ineq}")
    sys.exit(1)
sys.exit(0)
PYEOF
)
X514CODE=$?
[ -n "$X514OUT" ] && echo "$X514OUT" | sed 's/^/  /'
if [ "$X514CODE" = 0 ]; then
  ok "X51-4 分段着色接线具名集恒等（查询/刷新/令牌/原子行面）"
else
  bad "X51-4 分段着色接线漂移（见上 X51-4 行）"
fi
# X51-5 扩展 Diag：结果侧打点两行（成立 = 锚/
# 焦终值、步回收拢 = collapsed），与一期
# EDIT xsel 同族口径（具名集版，补丁债偿还
# 批三改判，audit_patch_debt C-11：旧式计数
# 2 不辨两行身份；改按行后缀具名集 {终值
# 行， collapsed 行} 恒等）。
X515OUT=$(python3 - "$XSELB" <<'PYEOF'
import sys
from collections import Counter
XSELB = open(sys.argv[1], encoding="utf-8").read().splitlines()
logs = Counter()
for l in XSELB:
    if l.strip().startswith("//"):
        continue
    if '"EDIT xsel extend' in l:
        logs["log.collapsed" if "collapsed" in l else "log.final"] += 1
if logs != Counter({"log.final": 1, "log.collapsed": 1}):
    print("X51-5:", dict(logs))
    sys.exit(1)
sys.exit(0)
PYEOF
)
X515CODE=$?
[ -n "$X515OUT" ] && echo "$X515OUT" | sed 's/^/  /'
if [ "$X515CODE" = 0 ]; then
  ok "X51-5 扩展 Diag 两行具名集恒等（终值/collapsed）"
else
  bad "X51-5 扩展 Diag 漂移"
fi

echo "[52] 装机根治：交付包不捆绑 appex（0.9.61，用户二分实测改判真阻因，定案 fix_install_signing_0958.md 附记）"
# INS52-1 捆绑开关在位且为关：BUNDLE_WIDGET_EXT=0
# 赋值恰一处（防第二出处改值漂移），且无置 1 赋值。
if [ "$(grep -c '^BUNDLE_WIDGET_EXT=0' "$SH")" = 1 ] \
   && [ "$(grep -c '^BUNDLE_WIDGET_EXT=1' "$SH")" = 0 ]; then
  ok "INS52-1 捆绑开关在位且为关（BUNDLE_WIDGET_EXT=0 恰一处）"
else
  bad "INS52-1 捆绑开关缺失或未关"
fi
# INS52-2 拷入步骤受开关门控 + 编译保持：门控判定
# 行在位（appex 拷入块以此开启），且 check-macho
# 校验行在门控外保持（appex 照常编译防腐烂）。
if grep -qF 'if [ "$BUNDLE_WIDGET_EXT" = 1 ]; then' "$SH" \
   && has 'check-macho.py' "$SH" \
   && has 'NOT bundled (BUNDLE_WIDGET_EXT=0' "$SH"; then
  ok "INS52-2 appex 拷入门控在位 + 编译/check-macho 保持"
else
  bad "INS52-2 appex 门控或编译保持缺失"
fi
# INS52-3 封包硬断言在位：开关关时 PlugIns 在场即
# 停构建的断言（判定行 + FATAL 行）两件齐备；判定
# 行含方括号、以 grep -F 定串匹配。
if grep -qF 'if [ "$BUNDLE_WIDGET_EXT" != 1 ] && [ -e "$APP/PlugIns" ]; then' "$SH" \
   && has 'FATAL: BUNDLE_WIDGET_EXT off but PlugIns present in app bundle' "$SH"; then
  ok "INS52-3 封包硬断言在位（PlugIns 在场即停构建）"
else
  bad "INS52-3 封包硬断言缺失"
fi

echo "[53] 状态栏原生适应（impl_statusbar_native_adaptation：数据自答 + 像素保底 + 回答者唯一；SB-1/SB-2 改判延续旧采样退役锁）+ 开屏单承载序列（fix_splash_flash_sequence）+ 方向锁（SB-8 改判：委托掩码门）"
# SB-1 旧采样家族零残留锁（改判，impl_
# statusbar_native_adaptation）：用户
# 2026-11-28 先裁定背景色采样整套去除（旧
# 符号集退役），同日改判以纯原生新架构重开
# ——新架构自有 MomentStatusBar* 三文件与
# preferredStatusBarStyle 回答点（SB-11 锁
# 其唯一性），故本锁改判为：旧采样符号集
# （纯核心 StatusBarCore / L* 阈值 61.65 /
# 带区采样 bandAverageColor / 登记栈
# registerCurrent / clearCurrent / 送达观
# 察器 StatusBarTraitObserver / 开屏公式
# 色 SplashBandColor / Diag 采样行
# STATUSBAR bg= / 旧代 0.1791 /
# evaluateLightness / BandRenderSampler /
# renderedStyle / lightnessThreshold）持
# 续全仓零命中 + 旧两文件持续不存在；新架
# 构的阈值常数名为 luminanceThreshold
# （SB-13 锁单源），与旧名互不冒充。
sb1z=0
for s in 'StatusBarCore' \
         'registerCurrent' 'clearCurrent' \
         'prefersLightContent' 'lightnessThreshold' \
         'bandAverageColor' 'SplashBandColor' \
         'StatusBarTraitObserver' 'STATUSBAR bg=' \
         '61.65' \
         '0.1791' 'evaluateLightness' \
         'BandRenderSampler' 'renderedStyle'; do
  if grep -q -- "$s" ./*.swift 2>/dev/null; then
    sb1z=1
    echo "    SB-1 残留 $s: $(grep -l -- "$s" ./*.swift 2>/dev/null | tr '\n' ' ')"
  fi
done
if [ "$sb1z" = 0 ] \
   && [ ! -f MomentStatusBar.swift ] \
   && [ ! -f MomentStatusBarBridge.swift ]; then
  ok "SB-1 旧采样家族零残留（旧符号集全仓零命中 + 旧两文件不存在；新架构符号归 SB-11..14 锁）"
else
  bad "SB-1 旧采样家族残留（sb1z=$sb1z）"
fi
# SB-2 构建接线（改判）：开屏承载遍数随全
# 文件口径——采样去除后 29、偿还批一
# treewait 遍后 30、本批状态栏三文件各增
# 自有 primary 遍后 33；0.9.67 合并再入 blockkind 遍实测至 34
# （全文件同口径——FontFactory 经偿还批三 SvgRaster 遍补接后亦为 34）；其后
# fix_image_area_tap_matrix 增 imageface primary 遍至 35（本批沿革）；splash_host.o 恰 2、状态栏三 .o 各
# 恰 2（自有遍 -o + 主链接行）；两代采样
# 器文件名（渲染/图片）延续零残留。
if [ "$(grep -c 'MomentSplashHost.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'splash_host.o' build-app2.sh)" = 2 ] \
   && [ "$(grep -c 'MomentStatusBarEngine.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'MomentStatusBarRoot.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'MomentStatusBarPixel.swift' build-app2.sh)" = 70 ] \
   && [ "$(grep -c 'statusbar_engine.o' build-app2.sh)" = 2 ] \
   && [ "$(grep -c 'statusbar_root.o' build-app2.sh)" = 2 ] \
   && [ "$(grep -c 'statusbar_pixel.o' build-app2.sh)" = 2 ] \
   && [ "$(grep -c 'MomentStatusBarRender.swift' build-app2.sh)" = 0 ] \
   && [ "$(grep -c 'MomentStatusBarImage.swift' build-app2.sh)" = 0 ] \
   && [ "$(grep -c 'statusbar_render.o' build-app2.sh)" = 0 ] \
   && [ "$(grep -c 'statusbar_image.o' build-app2.sh)" = 0 ]; then
  ok "SB-2 构建接线（开屏承载 69 遍 + splash_host.o ×2、状态栏三文件各 69 遍 + 三 .o 各 ×2、两代采样器文件名零残留）"
else
  bad "SB-2 构建接线漂移（Splash=$(grep -c 'MomentSplashHost.swift' build-app2.sh) Engine=$(grep -c 'MomentStatusBarEngine.swift' build-app2.sh)）"
fi
# SB-8 开屏方向锁 + iPad 守卫（改判，fix_
# splash_flash_sequence）：单承载重构后承载
# override 退役，方向决定面迁至应用委托掩码
# 门——委托方法（supportedInterface
# OrientationsFor）恰 1 且全仓仅开屏文件持有
# supportedInterfaceOrientations 系符号、旧
# override 全仓 0；门单点 LaunchOrientation
# Gate + idiom 闸（.phone 才 .portrait）+ 重
# 估入口在位；委托适配器在 App 挂载。iPad 守
# 卫三件沿旧：plist ~ipad 方向数组逐字在位、
# 无全局 UISupportedInterfaceOrientations 键
# 被引入（防全应用误锁）、开屏画布 isPad 分
# 支两处特征字面在位（foregroundScale 钳制 +
# logo 纵置 0.35）。
if [ "$(grep -c 'supportedInterfaceOrientationsFor' "$SPLASH")" = 1 ] \
   && [ "$(grep -l 'supportedInterfaceOrientations' ./*.swift 2>/dev/null)" = "./MomentSplashHost.swift" ] \
   && [ "$(grep -h 'override var supportedInterfaceOrientations' ./*.swift 2>/dev/null | wc -l | tr -d ' ')" = 0 ] \
   && has 'LaunchOrientationGate' "$SPLASH" \
   && has 'userInterfaceIdiom == .phone' "$SPLASH" \
   && has 'return .portrait' "$SPLASH" \
   && has 'setNeedsUpdateOfSupportedInterfaceOrientations' "$SPLASH" \
   && has 'UIApplicationDelegateAdaptor(MomentAppDelegate.self)' "$SRC" \
   && grep -qF 'UISupportedInterfaceOrientations~ipad</key><array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string></array>' build-app2.sh \
   && [ "$(grep -c 'UISupportedInterfaceOrientations</key>' build-app2.sh)" = 0 ] \
   && has 'min(0.72, size.width / 1200)' "$SRC" \
   && has 'isPad ? size.height' "$SRC"; then
  ok "SB-8 开屏方向锁单点（委托掩码门 + idiom 闸 + 重估入口、承载 override 已退役）+ iPad 守卫（plist 逐字/无全局键/画布 isPad 分支在位）"
else
  bad "SB-8 开屏方向锁/iPad 守卫漂移（Delegate=$(grep -c 'supportedInterfaceOrientationsFor' "$SPLASH") Holders=$(grep -l 'supportedInterfaceOrientations' ./*.swift 2>/dev/null | tr '\n' ' ')）"
fi
# SB-9 开屏序列不变量（fix_splash_flash_
# sequence）：① 退出门单点——beginExitIfReady
# 段内同含双条件且 gone 全仓（代码行）恰一
# 写；② 空态就绪门——两处空态呈现（emptyRow
# / gridEmpty）均以 && library.didLoad 为条
# 件、旧无门形态（一行条件直呈）零残留；
# ③ 呈现式承载退役符号集零残留（代码行）；
# ④ 窗口底色单点——window.backgroundColor
# 只许开屏文件持有（入窗开屏色 + exited 后
# 根页底共 2 写）；⑤ 相位打点五点在位
# （show/data/timeline/exit/end）。
GATESEG=$(awk '/private func beginExitIfReady/,/^    }/' "$SPLASH")
sb9z=0
for s in 'SplashPresenter' 'SplashHostingController' \
         'SplashHostedRootView' 'SplashGate' \
         'InlineSplashHost' \
         'modalPresentationCapturesStatusBarAppearance' \
         'SPLASH present vc'; do
  if cat ./*.swift | grep -v '^[[:space:]]*//' | grep -q -- "$s"; then
    sb9z=1
    echo "    SB-9 残留 $s"
  fi
done
if echo "$GATESEG" | grep -q 'library.didLoad' \
   && echo "$GATESEG" | grep -q 'state.timelineComplete' \
   && echo "$GATESEG" | grep -q 'gone = true' \
   && [ "$(for f in ./*.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -c 'gone = true')" = 1 ] \
   && [ "$(grep -c '&& library.didLoad' "$HOMEF")" = 2 ] \
   && [ "$(grep -A1 'if visibleMemos.isEmpty {$' "$HOMEF" | grep -c 'emptyRow\|gridEmpty')" = 0 ] \
   && [ "$sb9z" = 0 ] \
   && [ "$(grep -l 'window.backgroundColor' ./*.swift 2>/dev/null)" = "./MomentSplashHost.swift" ] \
   && [ "$(grep -c 'window.backgroundColor' "$SPLASH")" = 2 ] \
   && has 'SPLASH phase show' "$SPLASH" \
   && has 'SPLASH phase data' "$SPLASH" \
   && has 'SPLASH phase timeline' "$SPLASH" \
   && has 'SPLASH phase exit' "$SPLASH" \
   && has 'SPLASH phase end' "$SPLASH"; then
  ok "SB-9 开屏序列不变量（退出门单点双条件/gone 恰一写、空态就绪门 ×2、呈现式承载零残留、窗口底色单点 2 写、相位打点五点）"
else
  bad "SB-9 开屏序列不变量漂移（sb9z=$sb9z Gates=$(grep -c '&& library.didLoad' "$HOMEF") WinBg=$(grep -l 'window.backgroundColor' ./*.swift 2>/dev/null | tr '\n' ' ')）"
fi
# SB-10 开屏节奏构成锁（用户 2026-11-28 裁
# 定：根治不动整体节奏）：节拍常数四件在位
# （静止 500ms / progress 线性 1.0s / 再等
# 1.0s / 淡出 0.26 或减弱动态时 0）；退出门
# 段内无第三条件、无睡眠/延时（不许以加等待
# 换不闪——homeContentReady 类就绪条件与
# Task.sleep/asyncAfter 均不得入段）。
if has '500_000_000' "$SPLASH" \
   && has '.linear(duration: 1.0)' "$SPLASH" \
   && has '1_000_000_000' "$SPLASH" \
   && has 'exitDuration = reduceMotion ? 0 : 0.26' "$SPLASH" \
   && ! echo "$GATESEG" | grep -q 'homeContentReady' \
   && ! echo "$GATESEG" | grep -q 'Task.sleep' \
   && ! echo "$GATESEG" | grep -q 'asyncAfter'; then
  ok "SB-10 开屏节奏构成未动（500ms 静止 + 线性 1.0s + 1.0s + 淡出 0.26/0、退出门无第三条件无延时）"
else
  bad "SB-10 开屏节奏构成漂移（节拍常数或退出门形态被改动）"
fi
# SB-11 回答者唯一性（impl_statusbar_native_
# adaptation，用户方案第三条）：preferred
# StatusBarStyle 的 override 实现全仓代码恰
# 一处且在根容器文件；childForStatusBar
# Style 代码恰一处（根容器恒 nil 式）；重问
# 请求 setNeedsStatusBarAppearanceUpdate
# 代码恰一处且在引擎（触发单点）；编辑/图
# 片承载只登记面、不再 override（begin/end
# 在位）。计数走去注释口径（说明注释提及符
# 号不算实现，与 SB-9 gone 计数同式）。
SBCODE=$(for f in ./*.swift; do grep -v '^[[:space:]]*//' "$f"; done)
if [ "$(echo "$SBCODE" | grep -c 'override var preferredStatusBarStyle')" = 1 ] \
   && [ "$(grep -c 'override var preferredStatusBarStyle' MomentStatusBarRoot.swift)" = 1 ] \
   && [ "$(echo "$SBCODE" | grep -c 'childForStatusBarStyle')" = 1 ] \
   && has 'override var childForStatusBarStyle' MomentStatusBarRoot.swift \
   && [ "$(echo "$SBCODE" | grep -c 'setNeedsStatusBarAppearanceUpdate')" = 1 ] \
   && has 'setNeedsStatusBarAppearanceUpdate' MomentStatusBarEngine.swift \
   && has 'beginSurface(.editor' "$TRANS" \
   && has 'beginSurface(.image' "$TRANS" \
   && has 'endSurface(.editor' "$TRANS" \
   && has 'endSurface(.image' "$TRANS"; then
  ok "SB-11 回答者唯一（override 恰一@根容器 + child 恒 nil 恰一 + 重问请求恰一@引擎 + 两承载只登记面）"
else
  bad "SB-11 回答者唯一性漂移（ovr=$(echo "$SBCODE" | grep -c 'override var preferredStatusBarStyle') child=$(echo "$SBCODE" | grep -c 'childForStatusBarStyle') upd=$(echo "$SBCODE" | grep -c 'setNeedsStatusBarAppearanceUpdate')）"
fi
# SB-12 像素保底禁区与形态（用户方案第二
# 条）：状态栏三文件代码内整屏截图 API 零
# 命中（drawHierarchy / snapshotView /
# UIGraphicsImageRenderer / UIGraphics
# BeginImageContext 逐个列名；作用域限状态
# 栏路径三文件——桥自测台 MomentBridge
# UITest 的夹具渲染是另一面、不属本路径）；
# 像素文件代码无 UIWindow 引用；三采样器
# 形态在位（CGImage cropping 1×1 /
# CALayer render(in:) / AVPlayerItemVideo
# Output copyPixelBuffer）。
if [ "$(for f in MomentStatusBarEngine.swift MomentStatusBarRoot.swift MomentStatusBarPixel.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -cE 'drawHierarchy|snapshotView|UIGraphicsImageRenderer|UIGraphicsBeginImageContext')" = 0 ] \
   && [ "$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift | grep -c 'UIWindow')" = 0 ] \
   && has 'cropping(' MomentStatusBarPixel.swift \
   && has 'render(in:' MomentStatusBarPixel.swift \
   && has 'AVPlayerItemVideoOutput' MomentStatusBarPixel.swift \
   && has 'copyPixelBuffer' MomentStatusBarPixel.swift; then
  ok "SB-12 采样禁区（三文件代码截图 API 零命中 + 像素文件无 UIWindow）+ 三采样器形态在位"
else
  bad "SB-12 采样禁区/形态漂移（shot=$(for f in MomentStatusBarEngine.swift MomentStatusBarRoot.swift MomentStatusBarPixel.swift; do grep -v '^[[:space:]]*//' "$f"; done | grep -cE 'drawHierarchy|snapshotView|UIGraphicsImageRenderer|UIGraphicsBeginImageContext') win=$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift | grep -c 'UIWindow')）"
fi
# SB-13 参数单源（用户给定四值：阈值 0.45 /
# 去抖 48ms / 驻留 120ms / 淡变 160ms；像素
# 未就绪超时 1.0 为 fix_statusbar_sampling_
# integrity 对照案 L3 口径补入、同单源）：
# 五常数在引擎文件各恰一定义；阈值名
# luminanceThreshold 的定义单点仍在引擎
# （定义行计数恰一守恒）——引用面改判
# （fix_statusbar_appearance_toggle 注
# 明）：桥探针 statusbar_band 作为量测仪
# 器只读引用该常数回采样口径决议，不构成
# 第二定义，故引用文件集 = 引擎 + 探针文
# 件恰二；相对明度函数 func luminance(
# 全仓恰一。
if [ "$(grep -c 'luminanceThreshold: CGFloat = 0.45' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -c 'debounce: TimeInterval = 0.048' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -c 'minDwell: TimeInterval = 0.120' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -c 'fade: TimeInterval = 0.160' MomentStatusBarEngine.swift)" = 1 ] \
   && [ "$(grep -v '^[[:space:]]*//' MomentStatusBarEngine.swift | grep -c 'pixelReadyTimeout: TimeInterval = 1.0')" = 1 ] \
   && [ "$(grep -l 'luminanceThreshold' ./*.swift | tr '\n' ' ')" = "./MomentBridgeUITest.swift ./MomentStatusBarEngine.swift " ] \
   && [ "$(for f in ./*.swift; do cat "$f"; done | grep -c 'func luminance(')" = 1 ]; then
  ok "SB-13 参数单源（五常数引擎各恰一 + 阈值名/明度函数全仓单点）"
else
  bad "SB-13 参数单源漂移（thr=$(grep -c 'luminanceThreshold: CGFloat = 0.45' MomentStatusBarEngine.swift) files=$(grep -l 'luminanceThreshold' ./*.swift | tr '\n' ' ')）"
fi
# SB-14 触发接线（触发口径：scrollViewDid
# Scroll / viewDidLayoutSubviews 节流 +
# 落定必实算）：图面段内像素源注册/滚动重
# 估/拆卸清源在位；MomentApp 根包装与底层
# 报告在位；开屏数据输入经 SplashBandData
# 在位（引擎内建消费 + MomentApp 定义）。
# B16 沿革：图面段与 imagePoint 用点随段 8
# 迁 $IMGV，SBZOOM 取段与 imagePoint 腿
# 改指 $IMGV（锁内容不变）。
# SBZOOM 取段沿革：拆分 B16 后 Zoomable-
# ImageView/ItemImageView 随段 8 迁
# $IMGV，取段改指（段界锚不变）。
SBZOOM=$(awk '/struct ZoomableImageView/,/^struct ItemImageView/' "$IMGV")
if echo "$SBZOOM" | grep -q 'registerStatusBarSource' \
   && echo "$SBZOOM" | grep -q 'scrollViewDidScroll' \
   && echo "$SBZOOM" | grep -q 'setImagePixelSource(nil)' \
   && has 'StatusBarRootContainer(' "$SRC" \
   && has 'StatusBarEngine.shared.setBase(' "$SRC" \
   && has 'StatusBarPixel.imagePoint' "$IMGV" \
   && has 'SplashBandData.centerColor' MomentStatusBarEngine.swift \
   && has 'func centerColor(' "$SRC"; then
  ok "SB-14 触发接线（图面注册/滚动/清源 + 根包装/底层报告 + 开屏数据输入在位）"
else
  bad "SB-14 触发接线漂移（zoomreg=$(echo "$SBZOOM" | grep -c 'registerStatusBarSource') zoomscroll=$(echo "$SBZOOM" | grep -c 'scrollViewDidScroll')）"
fi
# SB-15 外观切换确定性触发（补遗 fix_
# statusbar_appearance_trigger，用户
# 2026-11-28 15:02）：外观订阅点恰一——
# 根容器 traitCollectionDidChange 以
# userInterfaceStyle 变化为过滤调引擎确
# 定性入口（全仓 noteAppearanceChanged
# 去注释口径恰二 = 引擎定义一 + 根容器调
# 用一，无第二订阅点）；确定性入口形态在
# 位（evaluate(deterministic: true) 恰
# 一、直落 trigger: "appearance" 恰一、
# 无翻转证据行 STATUSBAR appearance 恰
# 一）。计数走去注释口径（与 SB-11 同式）。
SBROOT=$(grep -v '^[[:space:]]*//' MomentStatusBarRoot.swift)
SBENG=$(grep -v '^[[:space:]]*//' MomentStatusBarEngine.swift)
if [ "$(echo "$SBROOT" | grep -c 'override func traitCollectionDidChange')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'previous?.userInterfaceStyle')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'noteAppearanceChanged')" = 1 ] \
   && [ "$(echo "$SBCODE" | grep -c 'noteAppearanceChanged')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'func noteAppearanceChanged')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'evaluate(deterministic: true)')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'trigger: "appearance"')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'STATUSBAR appearance')" = 1 ]; then
  ok "SB-15 外观确定性触发（订阅点恰一@根容器 style 过滤 + 引擎确定性入口/直落/证据行在位）"
else
  bad "SB-15 外观确定性触发漂移（rootCall=$(echo "$SBROOT" | grep -c 'noteAppearanceChanged') all=$(echo "$SBCODE" | grep -c 'noteAppearanceChanged') det=$(echo "$SBENG" | grep -c 'evaluate(deterministic: true)'))"
fi
# SB-16 数据面 trait 解析普查锁（补遗定
# 案二的防回潮：全数据面明度以当前 trait
# 解析的有效色算，不裸算存储色值）：引
# 擎内 resolvedColor(with: 恰四（根/救
# 援、开屏回落、编辑缺登记回落、图片面
# imageInput 单点解析）+ 开屏数据以
# trait 选停点（userInterfaceStyle 在
# 位）；编辑承载闭包 resolvedColor
# (with: 恰一；备忘底色本体 memoBgUI 为
# 动态色形态（UIColor { traits in 恰一
# + 深色变体分支 traits.userInterface
# Style == .dark 恰一，均在 MomentApp）。
# （所在沿革：拆分 B7 后 memoBgUI 与 UIColor
# 动态色工厂随令牌族迁 MomentTokens.swift，
# 末两腿改指 $TOKENS。）
# 改判沿革：基线计数 3 的第三点实为编辑
# 缺登记回落——图片回落当时跨行书写不在
# 计数内、注释归因有误；fix_statusbar_
# sampling_integrity 将图片面解析收口
# imageInput 单点后四点全入账，计数改 4。
# 再改判沿革（fix_bg_bottom_band_5）：TRANS
# 侧计数 1 → 3——带区自量测（BGBAND）为新
# 增数据面，其系统背景指纹解析 + 应有底色
# 解析两处同入普查（均在 runBandProbe、单
# 行形入账），编辑承载闭包原一处不变；判据
# 本体（全数据面 trait 解析普查）不变。
if [ "$(echo "$SBENG" | grep -c 'resolvedColor(with:')" = 4 ] \
   && [ "$(echo "$SBENG" | grep -c 'userInterfaceStyle')" = 1 ] \
   && [ "$(grep -c 'resolvedColor(with:' "$TRANS")" = 3 ] \
   && [ "$(grep -c 'UIColor { traits in' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'traits.userInterfaceStyle == .dark' "$TOKENS")" = 1 ]; then
  ok "SB-16 数据面 trait 解析（引擎 resolved ×4 + 开屏 trait 选数 + 编辑闭包 resolved ×1 + 带区自量测 resolved ×2 + memoBgUI 动态色形态）"
else
  bad "SB-16 数据面 trait 解析漂移（eng=$(echo "$SBENG" | grep -c 'resolvedColor(with:') trans=$(grep -c 'resolvedColor(with:' "$TRANS") dyn=$(grep -c 'UIColor { traits in' "$TOKENS"))"
fi
# SB-18 采样完整性（fix_statusbar_sampling_
# integrity，对照壳 App 采样翻车案 L1–L4）：
# 采样三态在采样层成型（结果枚举 + 失败原因
# 码四枚 + imagePoint 回三态恰一签名）；引
# 擎按态消费（源型回三态 + imageInput 消费
# 单点 + 四态分支词形在位）；覆盖门裁剪感知
# （图面段内 intersection 可见区门在位）；
# 未就绪暂缓成文（defer/fallback 两行 Diag
# 词形各恰一 + 已服务闩在位）；读数分账
# （flip 行 px= 拼接入参在位）。计数走去注
# 释口径的管道普查形态（SBENG/SBZOOM 既有
# 段复用 + 本锁 SBPIX 段；与 SB-11/15/16 同
# 形态、PD73 弱形态零增量）。
# 沿革（fix_statusbar_band_content 改判）：
# 暂缓泛化为按面记账后 defer/fallback 两行
# 词形由 surface=image 字面改为参数化形
# （surface= + 面名插值，image 面输出逐字不
# 变）；SBPIX 三态回点计数随 bandStrip 条带
# 采样器入列上调（签名 2→4、degenerate
# 1→2、crop 2→3、notCovered 1→2）——新增
# 采样面的三态回点与既有面同账，仍恰数。
SBPIX=$(grep -v '^[[:space:]]*//' MomentStatusBarPixel.swift)
if [ "$(echo "$SBPIX" | grep -c 'enum StatusBarPixelOutcome')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'enum StatusBarPixelFailure')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case noRaster')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case degenerate')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case crop')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'case transparent')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'func imagePoint(')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'func readSinglePixel(')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c '\-> StatusBarPixelOutcome')" = 4 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.noRaster)')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.degenerate)')" = 2 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.crop)')" = 3 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .failed(.transparent)')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .notCovered')" = 2 ] \
   && [ "$(echo "$SBPIX" | grep -c 'return .measured(color)')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c '\-> StatusBarPixelOutcome')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'func imageInput(')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .measured(let color):')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .notCovered:')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .failed(let reason):')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'case .notReady:')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'STATUSBAR defer surface=')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'STATUSBAR fallback surface=')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'pixelDeferServed')" -ge 3 ] \
   && [ "$(echo "$SBENG" | grep -c 'px=\\(\$0)')" = 2 ] \
   && [ "$(echo "$SBZOOM" | grep -c 'intersection(sv.convert')" = 1 ] \
   && [ "$(echo "$SBZOOM" | grep -c 'return .notCovered')" = 2 ] \
   && [ "$(echo "$SBZOOM" | grep -c 'return .notReady')" = 2 ]; then
  ok "SB-18 采样完整性（三态成型 + 引擎四态消费 + 裁剪感知覆盖门 + 暂缓两行 + 读数 px 分账）"
else
  bad "SB-18 采样完整性漂移（outcome=$(echo "$SBPIX" | grep -c 'enum StatusBarPixelOutcome') imageInput=$(echo "$SBENG" | grep -c 'func imageInput(') gate=$(echo "$SBZOOM" | grep -c 'intersection(sv.convert') defer=$(echo "$SBENG" | grep -c 'STATUSBAR defer surface='))"
fi
# SB-19 带下内容采样（fix_statusbar_band_
# content）：带下可为媒体内容的面（root/
# editor）答案由带下实景驱动——条带采样器
# 在采样层成型（bandStrip + 节流持有类）；
# 根容器单点登记带内容源（setBandContent
# Source 调用恰一 + 采样器持有/消费各一位）；
# 引擎带内容优先支在位（面判形 + 共享三态
# 消费单点 + 暂缓按面记账键四位）；滚动触发
# 三线接线（编辑 updateScrollY 段内送达恰
# 一 + independent 右栏 bandTriggerProbe
# 定义/挂载各一 + 首页 noteHomeScrolled 定
# 义/调用各一），inputChanged 全文件普查
# 恰 8（图片面既有 5 + 本批 3）作回潮兜底。
# 计数全走去注释口径的管道普查形态（既有
# SBENG/SBROOT/SBPIX 段 + 本锁 SBAPP2/
# SBEDT 段），PD73 弱形态零增量。
SBAPP2=$(grep -v '^[[:space:]]*//' "$SRC")
SBAPP2H=$(grep -v '^[[:space:]]*//' "$HOMEF")
# SBEDT/SBAPP2E 沿革：拆分 B13 后 updateScrollY
# 与 bandTriggerProbe 随 EditorView 迁
# MomentEditorView.swift——SBEDT 取段改指
# $EVIEW、bandTriggerProbe 两腿改自 SBAPP2E
# 计数、inputChanged 普查改判两文件去注释
# 合计恒 8（同行算术和式、锁内容不变）。
SBAPP2E=$(grep -v '^[[:space:]]*//' "$EVIEW")
SBEDT=$(awk '/private func updateScrollY/,/^    }$/' "$EVIEW")
if [ "$(echo "$SBPIX" | grep -c 'func bandStrip(')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'class StatusBarBandSampler')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'func sample(layer:')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'setBandContentSource')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'bandSampler')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'func setBandContentSource(')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'func consumeBandOutcome(')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'entry.surface == .root || entry.surface == .editor')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'bandDeferSurface')" = 4 ] \
   && [ "$(echo "$SBEDT" | grep -c 'StatusBarEngine.shared.inputChanged()')" = 1 ] \
   && [ "$(echo "$SBAPP2E" | grep -c 'var bandTriggerProbe')" = 1 ] \
   && [ "$(echo "$SBAPP2E" | grep -c '\.background(bandTriggerProbe)')" = 1 ] \
   && [ "$(echo "$SBAPP2H" | grep -c 'func noteHomeScrolled(')" = 1 ] \
   && [ "$(echo "$SBAPP2H" | grep -c 'noteHomeScrolled(d)')" = 1 ] \
   && [ "$(( $(echo "$SBAPP2" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(echo "$SBAPP2E" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(echo "$SBAPP2H" | grep -c 'StatusBarEngine.shared.inputChanged()') + $(grep -v '^[[:space:]]*//' "$IMGV" | grep -c 'StatusBarEngine.shared.inputChanged()') ))" = 8 ]; then
  ok "SB-19 带下内容采样（条带采样器 + 根容器登记 + 引擎带内容优先 + 滚动触发三线 + inputChanged 普查 8）"
else
  bad "SB-19 带下内容采样漂移（strip=$(echo "$SBPIX" | grep -c 'func bandStrip(') reg=$(echo "$SBROOT" | grep -c 'setBandContentSource') consume=$(echo "$SBENG" | grep -c 'func consumeBandOutcome(') trig=$(echo "$SBAPP2" | grep -c 'StatusBarEngine.shared.inputChanged()'))"
fi

# SB-20 落定收敛机制锁（fix_statusbar_
# appearance_toggle）：触发与内容落定解耦
# 的构造单点——评估单点武装收敛链
# （armSettle 出现 = 定义 + 评估入口 + 失
# 效入口）、帧驱动类、收敛二常数（预算/
# 节拍）、带面失败暂缓分账（pixelDeferPx
# 六点 + failed 分账调用）、采样缓存外观
# 键、托管控制器布局失效接线、回前台单点
# 订阅、两件桥探针注册。负对照：摘评估入
# 口的 armSettle 调用 / 摘采样缓存 style
# 键 / 摘托管控制器 invalidate 接线，三处
# 各恰红本组（/tmp 变异副本实跑）。
# 沿革（audit_full_20261129 B-2）：armSettle
# 已武装续期支新增一处 settleBudget 引用
# （续 deadline），计数 2 → 3；收敛二常数
# 本体与连 2 同判口径不变。
SBUIT=$(grep -v '^[[:space:]]*//' "$UITEST")
if [ "$(echo "$SBENG" | grep -c 'func invalidate()')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'func noteForeground()')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'armSettle()')" = 3 ] \
   && [ "$(echo "$SBENG" | grep -c 'func settleTick()')" = 1 ] \
   && [ "$(echo "$SBENG" | grep -c 'StatusBarSettleDriver')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'settleBudget')" = 3 ] \
   && [ "$(echo "$SBENG" | grep -c 'settleCadence')" = 2 ] \
   && [ "$(echo "$SBENG" | grep -c 'pixelDeferPx')" = 6 ] \
   && [ "$(echo "$SBENG" | grep -c 'px: "failed:')" = 1 ] \
   && [ "$(echo "$SBPIX" | grep -c 'cachedStyle')" = 3 ] \
   && [ "$(echo "$SBPIX" | grep -c 'style: UIUserInterfaceStyle')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'noteForeground()')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'StatusBarHostingController')" = 4 ] \
   && [ "$(echo "$SBROOT" | grep -c 'override func viewDidLayoutSubviews')" = 2 ] \
   && [ "$(echo "$SBROOT" | grep -c 'StatusBarEngine.shared.invalidate()')" = 1 ] \
   && [ "$(echo "$SBUIT" | grep -c '"statusbar_appearance"')" = 2 ] \
   && [ "$(echo "$SBUIT" | grep -c '"statusbar_band"')" = 2 ] \
   && [ "$(echo "$SBUIT" | grep -c 'func statusbarAppearance()')" = 1 ] \
   && [ "$(echo "$SBUIT" | grep -c 'func statusbarBand()')" = 1 ]; then
  ok "SB-20 settle-convergence wiring (evaluate-armed loop, hosting-layout invalidation, foreground entry, sampler style key, band-failure deferral, two probes)"
else
  bad "SB-20 settle-convergence lock broken (fix_statusbar_appearance_toggle)"
fi
# SB-17 根容器满幅锁（fix_statusbar_root_
# fullbleed）：根段 representable 须挂
# .ignoresSafeArea() 满幅承载（@main 段内
# 恰一——根内容树不被框架收进安全区矩形，
# 0.9.67 白带定因的防回潮）；embed 内托
# 管视图背景显式 clear 恰一（内容未画到
# 的带区透出窗口底色、不被托管视图自带
# 底冒充）。计数：App 段走原文、Root 走
# 去注释口径（与 SB-15 同式）；两式均整
# 行锚定——子串在位但整行被污染（后缀
# 拼接类）同样判红（负对照实证）。
SBAPP=$(awk '/^@main/,0' "$SRC")
if [ "$(echo "$SBAPP" | grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$')" = 1 ] \
   && [ "$(echo "$SBROOT" | grep -c 'host\.view\.backgroundColor = \.clear[[:space:]]*$')" = 1 ]; then
  ok "SB-17 根容器满幅（根段 ignoresSafeArea 恰一 + embed 托管视图背景 clear 恰一）"
else
  bad "SB-17 根容器满幅漂移（app=$(echo "$SBAPP" | grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$') clear=$(echo "$SBROOT" | grep -c 'host\.view\.backgroundColor = \.clear[[:space:]]*$'))"
fi

echo "[54] 审计 0.9.62 收尾（批 1+2+7 余项：E-03 原子写 / E-05① 本体打点接线 / E-05③ PdfMaker / A-02 附记 / E-02 配套；定案 fix_audit_0962_b127.md）"
# AU54-1 DiagLog 原子写（AUD-E-03）：write 函
# 数体内 .atomic 恰 1——Diag 落盘改同目录临
# 时文件 + rename 替换，写盘中崩溃旧文件完
# 好（原为全家唯一非原子落盘面）。
# （取段沿革：拆分 B4 改指 $DIAG。）
DW54=$(awk '/    private func write<T: Encodable>/,/^    \}$/' "$DIAG")
if [ "$(echo "$DW54" | grep -c 'options: .atomic')" = 1 ]; then
  ok "AU54-1 DiagLog.write 原子写（.atomic 在位）"
else
  bad "AU54-1 DiagLog.write 原子写漂移（.atomic 缺失）"
fi
# AU54-2 撤销本体打点接线（AUD-E-05①）：
# EditorModel init 注入 eventSink 恰 1 处 +
# Diag 词形「EDIT undo core 」在位；代记收
# 敛——logHistoryFeed 与 clampedBefore 全文
# 件零残留（代记/双记回潮即红）；引擎侧三
# 类事件出口各 2（undo/redo 两栈）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'history.eventSink = {' "$EMODEL")" = 1 ] \
   && has 'EDIT undo core ' "$EMODEL" \
   && [ "$(grep -c 'logHistoryFeed' "$SRC")" = 0 ] \
   && [ "$(grep -c 'clampedBefore' "$SRC")" = 0 ] \
   && [ "$(grep -c 'eventSink?("dedup' "$UNDO")" = 2 ] \
   && [ "$(grep -c 'eventSink?("clamp' "$UNDO")" = 2 ] \
   && [ "$(grep -c 'eventSink?("step-empty' "$UNDO")" = 2 ]; then
  ok "AU54-2 eventSink 接线单点 + 代记零残留 + 引擎三类出口各 2"
else
  bad "AU54-2 eventSink 接线/代记残留/引擎出口漂移（sink=$(grep -c 'history.eventSink = {' "$EMODEL") 代记=$(grep -c 'logHistoryFeed' "$EMODEL")）"
fi
# AU54-3 撤销引擎事件行为表驱动：MomentUndo
# 与内嵌断言体以宿主 swiftc 编译运行——捕获
# eventSink 断言事件序列：同键连馈出 dedup、
# 101 条馈入出 clamp（逐出 1）、空栈 undo/
# redo 步进各出 step-empty（[47] E47-3 的
# 事件面姊妹断言，锁引擎本体自记）。
E54D=$(mktemp -d)
cat > "$E54D/main.swift" <<'SINKEOF'
// AUD-E-05① 引擎事件序列表驱动（verify [54] AU54-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 同键连馈 → dedup 事件恰一（第二馈命中）
var events: [String] = []
var h = UndoHistoryCore<String>()
h.eventSink = { events.append($0) }
_ = h.recordOpBoundary(payload: "A", key: "A",
                       sel: nil)
_ = h.recordOpBoundary(payload: "A", key: "A",
                       sel: nil)
check(events.count == 1
      && events[0].hasPrefix("dedup side=undo"),
      "dedup event")

// 101 条相异馈入 → clamp 事件恰一（逐出 1）
events = []
var h2 = UndoHistoryCore<String>()
h2.eventSink = { events.append($0) }
for i in 0...100 {
    _ = h2.recordOpBoundary(payload: "k\(i)",
                            key: "k\(i)", sel: nil)
}
check(events.count == 1
      && events[0].hasPrefix("clamp side=undo n=1"),
      "clamp event")

// 空栈步进 → step-empty 事件（undo/redo 各一）
events = []
var h3 = UndoHistoryCore<String>()
h3.eventSink = { events.append($0) }
_ = h3.performUndo(currentPayload: "x",
                   currentKey: "x", currentSel: nil)
_ = h3.performRedo(currentPayload: "x",
                   currentKey: "x", currentSel: nil)
check(events == ["step-empty side=undo",
                 "step-empty side=redo"],
      "step-empty events")

if failures == 0 {
    print("UNDO_SINK_PASS")
} else {
    print("UNDO_SINK_FAIL \(failures)")
    exit(1)
}
SINKEOF
SWIFTC54=""
for c54 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c54" ] && [ -x "$c54" ]; then
    SWIFTC54="$c54"; break
  fi
done
if [ -n "$SWIFTC54" ] \
   && "$SWIFTC54" -O -o "$E54D/sink_test" \
        "$UNDO" "$E54D/main.swift" 2>"$E54D/err.log" \
   && [ "$("$E54D/sink_test" 2>/dev/null)" = "UNDO_SINK_PASS" ]; then
  ok "AU54-3 引擎事件序列表驱动全过（dedup/clamp/step-empty）"
else
  bad "AU54-3 引擎事件序列表驱动失败（swiftc=$SWIFTC54，详见编译/运行输出）"
fi
# AU54-4 PdfMaker 失败原因行（AUD-E-05③）：
# 两失败路径（导航失败 / createPDF 失败）各
# 一行带原因，全文件各恰 1——上层只报成败、
# 本体记因。沿革：上帝文件拆分 B2 后
# PdfMaker 迁 MomentExport.swift，取段改指
# $EXPORT（锁内容不变）。
if [ "$(grep -c 'PDF make nav failed' "$EXPORT")" = 1 ] \
   && [ "$(grep -c 'PDF make create failed' "$EXPORT")" = 1 ]; then
  ok "AU54-4 PdfMaker 两失败路径带原因 Diag 行（各 1）"
else
  bad "AU54-4 PdfMaker 失败原因行漂移"
fi
# AU54-5 haystack meta.url 滤 data:（AUD-
# A-02 附记）：searchHaystack 体内 url 键同
# 口径守卫在位（与 attrs 两处同形态：非
# data: 才入拼装文本）。
# 取段沿革：拆分 B12 后 searchHaystack 随
# Library 迁 MomentLibrary.swift，HS54 改
# 指 $LIBRARY（段锚不变）。
HS54=$(awk '/    static func searchHaystack\(of memo: MemoItem\) -> String \{/,/^    \}$/' "$LIBRARY")
if [ "$(echo "$HS54" | grep -cF 'key == "url"')" = 1 ] \
   && [ "$(echo "$HS54" | grep -cF 's.hasPrefix("data:")')" = 1 ]; then
  ok "AU54-5 haystack meta.url data: 过滤在位"
else
  bad "AU54-5 haystack meta.url 过滤漂移"
fi
# AU54-6 opsValidate 拆集配套（AUD-E-02）：
# 可 guard 集显式声明 + 不可 guard 集以
# subtracting 派生（禁手抄第二份名单）+ 回
# 报含 unguardedSteps 字段且 valid 判据含
# 其为空——点名核心步不再回「合法」。
if has 'static let guardableOpsSteps' "$BOPS" \
   && has 'knownOpsSteps.subtracting(guardableOpsSteps)' "$BOPS" \
   && has '"unguardedSteps": unguardedSteps' "$BOPS" \
   && has '&& unguardedSteps.isEmpty' "$BOPS"; then
  ok "AU54-6 opsValidate 拆集（派生单源 + 回报/判据在位）"
else
  bad "AU54-6 opsValidate 拆集漂移"
fi

echo "[55] 图片加载键控（fix_image_card_load）"
# IMG55-1 键控单点：纯核心三符号在位 + loader
# 已接闸门、旧一次性闩锁（private var started）
# 零残留——闩锁回潮即红（本症根因本体）。
# 拆分 B6 沿革：loader 接闸门点（private var
# gate）随 ImageLoader 迁 $MDEC，计数改指
# （阈值 ≥1 不变、锁内容不变）。
if has 'struct ImageSourceKey' "$IMGCORE" \
   && has 'enum ImageLoadDecision' "$IMGCORE" \
   && has 'struct ImageLoadGate' "$IMGCORE" \
   && [ "$(grep -c 'private var started' "$SRC")" = 0 ] \
   && [ "$(grep -c 'ImageLoadGate' "$MDEC")" -ge 1 ]; then
  ok "IMG55-1 键控单点（核心三符号 + loader 接闸门 + started 闩锁零残留）"
else
  bad "IMG55-1 键控单点漂移（核心符号/闸门接线/started 残留）"
fi
# IMG55-2 闸门行为表驱动：MomentImageLoad.swift
# 与内嵌断言体以宿主 swiftc 编译运行——呈键序
# 列（首呈/同键跳过/键变重载/nil↔fid↔url 迁
# 移）+ currentKey 跟踪 + hasSource/diagTag 形
# 态，任一不符即红（沿 SB-2 先例）。
IMG55D=$(mktemp -d)
cat > "$IMG55D/main.swift" <<'IMGEOF'
// 图片加载闸门纯核心表驱动（verify [54] IMG55-2）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

var g = ImageLoadGate()
check(g.offer(fileId: nil, urlString: nil)
        == .start, "first nil start")
check(g.offer(fileId: nil, urlString: nil)
        == .skip, "same nil skip")
check(g.offer(fileId: "att-a", urlString: nil)
        == .reload, "nil to fid reload")
check(g.offer(fileId: "att-a", urlString: nil)
        == .skip, "same fid skip")
check(g.offer(fileId: "att-b", urlString: nil)
        == .reload, "fid swap reload")
check(g.offer(fileId: nil, urlString: nil)
        == .reload, "fid to nil reload")
check(g.offer(fileId: nil,
              urlString: "https://x.test/a.png")
        == .reload, "nil to url reload")
check(g.offer(fileId: nil,
              urlString: "https://x.test/a.png")
        == .skip, "same url skip")
check(g.currentKey == ImageSourceKey(
        fileId: nil,
        urlString: "https://x.test/a.png"),
      "currentKey tracks last")
check(!ImageSourceKey(fileId: nil,
        urlString: nil).hasSource,
      "nosource hasSource false")
check(ImageSourceKey(fileId: "att-a",
        urlString: nil).hasSource,
      "fid hasSource true")
check(ImageSourceKey(fileId: "att-a",
        urlString: nil).diagTag == "fid=att-a",
      "diagTag fid")
check(ImageSourceKey(
        fileId: nil,
        urlString: "https://x.test/a.png")
        .diagTag == "url=x.test",
      "diagTag url host")
check(ImageSourceKey(fileId: nil,
        urlString: nil).diagTag == "none",
      "diagTag none")

if failures == 0 {
    print("IMGLOAD_GATE_PASS")
} else {
    print("IMGLOAD_GATE_FAIL \(failures)")
}
IMGEOF
SWIFTC55=""
for c54 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c54" ] && [ -x "$c54" ]; then
    SWIFTC55="$c54"; break
  fi
done
if [ -n "$SWIFTC55" ] \
   && "$SWIFTC55" -O -o "$IMG55D/img_test" \
        "$IMGCORE" "$IMG55D/main.swift" 2>"$IMG55D/err.log" \
   && [ "$("$IMG55D/img_test" 2>/dev/null)" = "IMGLOAD_GATE_PASS" ]; then
  ok "IMG55-2 闸门行为表驱动全过（呈键序列/键跟踪/标签形态）"
else
  bad "IMG55-2 闸门行为表驱动失败（swiftc=$SWIFTC55，详见编译/运行输出）"
  sed 's/^/    IMG55-2: /' "$IMG55D/err.log" | head -5
  "$IMG55D/img_test" 2>/dev/null | sed 's/^/    IMG55-2: /' | head -5
fi
rm -rf "$IMG55D"
# IMG55-3 变化钩子计数：三块视图（图片/图文/
# 视频）各有 fileId+imageURL 双钩、ItemImageView
# 有 fileId+urlString 双钩——只改闸门不补钩子
# 则重演算无人再呈、照样不刷（诊断 §6.2）。
# 沿革：拆分 B3 后视频块双钩随 VideoBlock
# View 迁 MomentVideoViews.swift，块钩计数
# 改判 $SRC+$VIDEO 合计恒 3（锁内容不变）。
# 沿革（拆分 B9）：图文块双钩随 ImgTextBlock-
# View 迁 MomentBlockViews.swift，块钩计数
# 改判 $SRC+$BVIEWS+$VIDEO 合计恒 3（同行算
# 术和式；锁内容不变）。
# 沿革（拆分 B16）：图块双钩随 ImageBlock-
# View 迁 $IMGV、ItemImageView 双钩改指
# $IMGV，块钩计数改判四文件合计恒 3（同式）。
if [ "$(( $(grep -c 'onChange(of: block.fileId)' "$SRC") + $(grep -c 'onChange(of: block.fileId)' "$BVIEWS") + $(grep -c 'onChange(of: block.fileId)' "$VIDEO") + $(grep -c 'onChange(of: block.fileId)' "$IMGV") ))" = 3 ] \
   && [ "$(( $(grep -c 'onChange(of: block.imageURL)' "$SRC") + $(grep -c 'onChange(of: block.imageURL)' "$BVIEWS") + $(grep -c 'onChange(of: block.imageURL)' "$VIDEO") + $(grep -c 'onChange(of: block.imageURL)' "$IMGV") ))" = 3 ] \
   && [ "$(grep -c 'onChange(of: fileId)' "$IMGV")" -ge 1 ] \
   && [ "$(grep -c 'onChange(of: urlString)' "$IMGV")" -ge 1 ]; then
  ok "IMG55-3 变化钩子（块三视图双钩 3+3、瓦面双钩在位）"
else
  bad "IMG55-3 变化钩子漂移（block.fileId=$(( $(grep -c 'onChange(of: block.fileId)' "$SRC") + $(grep -c 'onChange(of: block.fileId)' "$BVIEWS") + $(grep -c 'onChange(of: block.fileId)' "$VIDEO") )) block.imageURL=$(( $(grep -c 'onChange(of: block.imageURL)' "$SRC") + $(grep -c 'onChange(of: block.imageURL)' "$BVIEWS") + $(grep -c 'onChange(of: block.imageURL)' "$VIDEO") ))）"
fi
# IMG55-4 gallery 项键：GalleryBlockView 段内
# offset 身份零残留 + tileEntries 在位（定义 +
# ForEach 消费）。
# （取段沿革：拆分 B9 后 GalleryBlockView 随
# 块视图余族迁 MomentBlockViews.swift，取段
# 与 GalleryTileEntry 在位腿改指 $BVIEWS，
# 锁内容不变。）
IMG55SEG=$(sed -n '/^struct GalleryBlockView/,/^struct [A-Z]/p' "$BVIEWS")
if [ "$(printf '%s' "$IMG55SEG" | grep -c 'id: \.offset')" = 0 ] \
   && [ "$(printf '%s' "$IMG55SEG" | grep -c 'tileEntries')" -ge 2 ] \
   && has 'GalleryTileEntry' "$BVIEWS"; then
  ok "IMG55-4 gallery 项键（段内 offset 身份 0 + tileEntries 定义/消费在位）"
else
  bad "IMG55-4 gallery 项键漂移（offset 残留或 tileEntries 缺失）"
fi
# IMG55-5 Diag 行：重载起始/成功成对（IMG
# reload + IMG reload ok）、nil 源首行、视频
# 三静默出口 + 无源行（VIDEO prepare 四行）与
# prepare 键控（preparedKey）在位。沿革：拆
# 分 B3 后视频族迁 MomentVideoViews.swift，
# VIDEO 两计数改指 $VIDEO（阈值不变）。拆分
# B6 沿革：IMG 三行随 ImageLoader 迁
# MomentMediaDecode.swift，三计数改指 $MDEC
# （阈值不变、锁内容不变）。
if [ "$(grep -c 'IMG reload ' "$MDEC")" -ge 2 ] \
   && [ "$(grep -c 'IMG reload ok' "$MDEC")" = 1 ] \
   && [ "$(grep -c 'IMG load nosource' "$MDEC")" = 1 ] \
   && [ "$(grep -c 'VIDEO prepare ' "$VIDEO")" -ge 4 ] \
   && [ "$(grep -c 'preparedKey' "$VIDEO")" -ge 3 ]; then
  ok "IMG55-5 Diag 行（IMG 重载成对/nil 源首行 + VIDEO 出口四行/键控）"
else
  bad "IMG55-5 Diag 行漂移（IMG reload=$(grep -c 'IMG reload ' "$MDEC") VIDEO=$(grep -c 'VIDEO prepare ' "$VIDEO") preparedKey=$(grep -c 'preparedKey' "$VIDEO")）"
fi
# IMG55-6 场景与矩阵：两景名 + 两场景体 + 媒
# 体夹具接线（mediaFids 多处）在位；覆盖矩阵
# EDT-60/EDT-61 已登记。
if has 'image_block_seated_load' "$UITEST" \
   && has 'gallery_items_follow' "$UITEST" \
   && has 'UITestScenarioImageSeated' "$UITEST" \
   && has 'UITestScenarioGalleryFollow' "$UITEST" \
   && [ "$(grep -c 'mediaFids' "$UITEST")" -ge 3 ] \
   && has 'EDT-60' ../../../../docs/reports/plan_selftest_coverage.md \
   && has 'EDT-61' ../../../../docs/reports/plan_selftest_coverage.md; then
  ok "IMG55-6 场景与矩阵（两景/两体/夹具接线 + EDT-60/61 登记）"
else
  bad "IMG55-6 场景与矩阵漂移（景名/场景体/夹具/矩阵登记任一缺失）"
fi
# IMG55-7 构建名单：新文件与 XSel 同名单全覆
# 盖（计数一致）+ imageload.o 恰 2 处（自有遍
# 产出 + 链接行，仿 SB-5）。
if [ "$(grep -c 'MomentImageLoad.swift' "$SH")" = "$(grep -c 'MomentXSel.swift' "$SH")" ] \
   && [ "$(grep -c 'imageload.o' "$SH")" = 2 ]; then
  ok "IMG55-7 构建名单（ImageLoad 与 XSel 计数一致 + imageload.o ×2）"
else
  bad "IMG55-7 构建名单漂移（ImageLoad=$(grep -c 'MomentImageLoad.swift' "$SH") XSel=$(grep -c 'MomentXSel.swift' "$SH") imageload.o=$(grep -c 'imageload.o' "$SH")）"
fi

echo "[56] 诊断/日志页宽屏收窄（AUD-C-02，用户 2026-11-28 裁定；定案 fix_diag_pages_narrow.md）"
# DG56-1 收窄钳单点：720 字面在主文件恰一处
# 且位于 wideNarrowClamp 定义内；钳调用共 2 =
# 定义行 1 + 设置族内容框本体 1。沿革：C-02
# 落码时视窗页终端卡直调钳（共 3）；同日续批
# （用户实报，fix_diaglog_header_spacing.md）
# 视窗页改经设置框整框接入、间接入钳——计数
# 3→2，钳仍全仓唯一、无第二套收窄逻辑。
# （取段沿革：拆分 B7 后两定义随令牌族迁
# MomentTokens.swift，取段与计数改指 $TOKENS。）
DGDEF=$(awk '/func wideNarrowClamp/,/^    }$/' "$TOKENS")
SCFDEF=$(awk '/func settingsContentFrame/,/^    }$/' "$TOKENS")
if [ "$(grep -cF '.frame(maxWidth: 720)' "$TOKENS")" = 1 ] \
   && echo "$DGDEF" | grep -qF '.frame(maxWidth: 720)' \
   && echo "$SCFDEF" | grep -q 'wideNarrowClamp()' \
   && [ "$(grep -c 'wideNarrowClamp()' "$TOKENS")" = 2 ]; then
  ok "DG56-1 收窄钳单点（720 字面恰一处 + 设置框单点入钳）"
else
  bad "DG56-1 收窄钳单点漂移（720 字面=$(grep -cF '.frame(maxWidth: 720)' "$TOKENS") 钳调用=$(grep -c 'wideNarrowClamp()' "$TOKENS")）"
fi
# DG56-2 诊断页经设置族内容框单点接入：Diag-
# View 段内含内容框调用、且原手抄顶距零残留
# （手抄三行已收敛，宽屏与六页同形态、窄屏
# 逐值等价零变化）。顶距改判 126→81 后（用
# 户 2026-11-28 裁定，fix_frame_top_inset_
# 81.md）同锁新值字面零残留，防按新值手抄。
# （取段沿革：拆分 B4 改指 $DIAGVIEW。）
DIAGSEG=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if echo "$DIAGSEG" | grep -q 'settingsContentFrame()' \
   && [ "$(echo "$DIAGSEG" | grep -c 'padding(.top, 126)')" = 0 ] \
   && [ "$(echo "$DIAGSEG" | grep -c 'padding(.top, 81)')" = 0 ]; then
  ok "DG56-2 诊断页入收敛面（同框调用 + 手抄顶距零残留）"
else
  bad "DG56-2 诊断页收敛缺失（未接入或手抄回潮）"
fi
# DG56-3 日志视窗页终端卡入收敛面（改判）：
# C-02 时为「直调钳 + 自持三值（顶 126/横 20
# 手抄、底 40 + 安全区）」；同日续批（用户实
# 报，fix_diaglog_header_spacing.md）改整框
# 接入：段内含 settingsContentFrame() 调用 +
# 独立安全区底距项，旧合成字面（40 + 安全区
# 一行式）零残留——底距合成值仍为 40 + 安全
# 区（框平 40 + 独立项），窄屏等价守卫成立，
# 防整框顶替时把安全区项一并吞掉。
# （取段沿革：拆分 B4 后 DiagLogPage 迁 Moment-
# DiagView.swift 且居文件尾，改自 $DIAGVIEW 抽
# 至文件尾，尾锚 ListBlockView 留 $SRC、无对。）
LOGSEG=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if echo "$LOGSEG" | grep -q 'settingsContentFrame()' \
   && echo "$LOGSEG" | grep -qF '.padding(.bottom, geo.safeAreaInsets.bottom)' \
   && ! echo "$LOGSEG" | grep -q '40 + geo.safeAreaInsets.bottom'; then
  ok "DG56-3 日志视窗页入收敛面（整框接入 + 安全区底距独立在位）"
else
  bad "DG56-3 日志视窗页收敛缺失或底距口径漂移"
fi

echo "[57] 首组头顶距动态适应（AUD-A-08，用户 2026-11-28 裁定；定案 fix_home_header_gap_adaptive.md）"
# HG57-1 动态规则单点：节奏字面只许 Home-
# HeaderMath 持有（groupRhythm 定义恰 1）；
# 规则函数定义恰 1、全文件调用面 3（定义 +
# gap 内调 + 组头调用点）；紧邻派生定义 +
# 调用各 1。
if [ "$(grep -c 'groupRhythm: CGFloat = 28' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'static func firstGroupTopInset' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'firstGroupTopInset(' "$HOMEF")" = 3 ] \
   && [ "$(grep -c 'firstGroupAboveBottomInset' "$HOMEF")" = 2 ]; then
  ok "HG57-1 动态规则单点（节奏/函数/派生计数在位）"
else
  bad "HG57-1 动态规则单点漂移（节奏=$(grep -c 'groupRhythm: CGFloat = 28' "$HOMEF") 函数面=$(grep -c 'firstGroupTopInset(' "$HOMEF") 派生=$(grep -c 'firstGroupAboveBottomInset' "$HOMEF")）"
fi
# HG57-2 两态量测（本组核心，锁量测值不锁
# 文本）：四种紧邻行的 bottom inset 一律从
# 各行定义段提取实测值（新建卡/横幅/notice
# 取 EdgeInsets bottom、占位行零 insets 记
# 0），连同 HomeHeaderMath 源码真身段喂宿
# 主 swiftc 编译实跑——断言四态视觉间隔
# （bottom + 规则反推 top）全 = 基准 28、常
# 态 top = 25（原账零变化）、下限钳不变量
# （b=25→间隔 28、b=40→top 钳 3 且间隔
# 43 ≥ 28）；网格侧同法提取统一 spacing 与
# 组头顶 padding、断言两态间隔同值 22。任
# 一行几何漂移 → 提取值变 → 量测即红。
HH57=$(awk '/^enum HomeHeaderMath \{/{f=1} f{print} f&&/^\}$/{exit}' "$HOMEF")
NC57=$(awk '/private var newCardRow/,/private func groupHeader/' "$HOMEF" | grep -oE 'bottom: [0-9]+' | head -1 | grep -oE '[0-9]+')
BN57=$(awk '/private var readonlyBannerRow/,/^    \}$/' "$HOMEF" | grep -oE 'bottom: [0-9]+' | head -1 | grep -oE '[0-9]+')
NT57=$(awk '/private var noticeRow/,/^    \}$/' "$HOMEF" | grep -oE 'bottom: [0-9]+' | head -1 | grep -oE '[0-9]+')
SP57=1
echo "$LV" | awk '/private var spacerRow/,/^    \}$/' | grep -qF '.listRowInsets(EdgeInsets())' && SP57=0
GS57=$(awk '/private var gridHome/,/private var gridColumns/' "$HOMEF" | awk '/VStack\(spacing: [0-9]+\)/ { match($0, /spacing: [0-9]+/); v = substr($0, RSTART + 9, RLENGTH - 9) } /if library\.isReadOnly/ { print v; exit }')
GP57=$(awk '/private var gridHome/,/private var gridColumns/' "$HOMEF" | grep -oE 'padding\(\.top, [0-9]+\)' | head -1 | grep -oE '[0-9]+')
HG57D=$(mktemp -d)
{ printf 'import Foundation\n'; printf '%s\n' "$HH57"; } > "$HG57D/core.swift"
cat > "$HG57D/main.swift" <<'HGEOF'
// 首组头顶距量测断言体（verify [57] HG57-2）：
// argv = [newCard, banner, notice, spacer,
//         gridSpacing, gridHeadTopPad]，均自源码
// 行定义段提取的实测几何（shell 侧提取）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let args = CommandLine.arguments
guard args.count == 7,
      let nc = Double(args[1]), let bn = Double(args[2]),
      let nt = Double(args[3]), let sp = Double(args[4]),
      let gs = Double(args[5]), let gp = Double(args[6])
else {
    print("HOME_GAP_FAIL argv")
    exit(1)
}
// 四态视觉间隔全 = 基准节奏 28（动态规则目标）。
for (name, b) in [("newCard", nc), ("banner", bn),
                  ("notice", nt), ("spacer", sp)] {
    check(HomeHeaderMath.firstGroupGap(
            aboveBottomInset: CGFloat(b)) == 28,
          "gap \(name) == 28")
    check(HomeHeaderMath.firstGroupGap(
            aboveBottomInset: CGFloat(b))
          >= HomeHeaderMath.groupRhythm,
          "gap \(name) >= rhythm")
}
// 常态（卡邻居）top = 25：原 28/6 账零变化。
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 3) == 25,
      "card neighbor top == 25")
// 下限钳不变量：b 达节奏时 top 钳 3、间隔仍
// = 28；b 超节奏时间隔随 b（> 28、不贴脸）。
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 25) == 3,
      "floor at b=25")
check(HomeHeaderMath.firstGroupGap(
        aboveBottomInset: 25) == 28,
      "gap at b=25 == 28")
check(HomeHeaderMath.firstGroupTopInset(
        aboveBottomInset: 40) == 3,
      "floor at b=40")
check(HomeHeaderMath.firstGroupGap(
        aboveBottomInset: 40) == 43,
      "gap at b=40 == 43")
// 网格两态：统一 spacing + 组头顶 padding 构
// 造恒等（横幅只增行不改 spacing）——两态同
// 输入同值 22，与窄屏各形态内节奏自洽。
check(gs + gp == 22, "grid gap == 22")

if failures == 0 {
    print("HOME_GAP_PASS")
} else {
    print("HOME_GAP_FAIL \(failures)")
    exit(1)
}
HGEOF
SWIFTC57=""
for c57 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c57" ] && [ -x "$c57" ]; then
    SWIFTC57="$c57"; break
  fi
done
if [ -n "$SWIFTC57" ] && [ -n "$NC57" ] && [ -n "$BN57" ] \
   && [ -n "$NT57" ] && [ -n "$GS57" ] && [ -n "$GP57" ] \
   && "$SWIFTC57" -O -o "$HG57D/hg_test" \
        "$HG57D/core.swift" "$HG57D/main.swift" 2>"$HG57D/err.log" \
   && [ "$("$HG57D/hg_test" "$NC57" "$BN57" "$NT57" "$SP57" "$GS57" "$GP57" 2>/dev/null)" = "HOME_GAP_PASS" ]; then
  ok "HG57-2 两态量测全过（四态间隔 28 / 常态 top 25 / 钳不变量 / 网格 22）"
else
  bad "HG57-2 两态量测失败（提取 nc=$NC57 bn=$BN57 nt=$NT57 sp=$SP57 gs=$GS57 gp=$GP57，swiftc=$SWIFTC57）"
  sed 's/^/    HG57-2: /' "$HG57D/err.log" | head -5
  "$HG57D/hg_test" "$NC57" "$BN57" "$NT57" "$SP57" "$GS57" "$GP57" 2>/dev/null | sed 's/^/    HG57-2: /' | head -5
fi
rm -rf "$HG57D"
# HG57-3 紧邻派生判定序：newCard 条件与 body
# 字面同源（!loadFailed && !isReadOnly）在
# 派生段内在位；notice 判定先于 banner 判定
# （行序 = body 行序，notice 在横幅之下紧邻
# 组头——序反则只读+notice 并存态误取横幅
# 行、虽同值 6 亦属判定面漂移、锁序防混）。
AB57=$(awk '/private var firstGroupAboveBottomInset/,/^    \}$/' "$HOMEF")
n57a=$(echo "$AB57" | grep -nF 'notice.isEmpty' | head -1 | cut -d: -f1)
n57b=$(echo "$AB57" | grep -nF 'if library.isReadOnly { return 6 }' | head -1 | cut -d: -f1)
if echo "$AB57" | grep -qF '!library.loadFailed && !library.isReadOnly' \
   && [ -n "$n57a" ] && [ -n "$n57b" ] && [ "$n57a" -lt "$n57b" ]; then
  ok "HG57-3 紧邻派生判定序（newCard 同源 + notice 先于 banner）"
else
  bad "HG57-3 紧邻派生判定序漂移"
fi

echo "[61] 全页面内容框收敛（用户 2026-11-28 裁定：除编辑页/首页外全页对齐设置页口径；定案 fix_page_frame_align_all.md）"
# 沿革：本组原编 [58]（PF58-*），与前向删除
# 批 FD58 同号撞号；组版 0.9.63 定夺 FD 先到
# 留 [58]、本组顺延 [61] 并改断言名 PF61-*，
# 全文引用（定案报告与两批连带改判注）同步。
# PF61-1 内容框单点消费全集：盘点表（fix_
# page_frame_align_all.md §二）应接入页 8 页
# 逐段在位——主文件六页（设置主页/备份/手
# 势/天气/语言/诊断）各段内含 settingsCon-
# tentFrame() 调用；桥设置页、权限页各整文
# 件恰一调用（两文件各只有该页一个整页结
# 构）。任一页脱落，本断言即红。
PFSEG_SET=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETVIEWS")
PFSEG_BAK=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETVIEWS")
PFSEG_GES=$(awk '/^struct GesturesView/,/^struct WeatherView/' "$SETVIEWS")
PFSEG_WEA=$(awk '/^struct WeatherView/,/^struct LanguageView/' "$SETVIEWS")
# PFSEG_LAN 段尾锚沿革：拆分 B3 后
# ImagePageView 迁出、语言页后即 @main，
# 段尾锚改 @main（与 [13] LV 同步、段容不变）。
PFSEG_LAN=$(awk '/^struct LanguageView/,/^@main/' "$SETVIEWS")
# PFSEG_DIA 沿革：拆分 B4 后 DiagView 迁
# MomentDiagView.swift，取段改指 $DIAGVIEW。
PFSEG_DIA=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if echo "$PFSEG_SET" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_BAK" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_GES" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_WEA" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_LAN" | grep -q 'settingsContentFrame()' \
   && echo "$PFSEG_DIA" | grep -q 'settingsContentFrame()' \
   && [ "$(grep -c 'settingsContentFrame()' "$BSET")" = 1 ] \
   && [ "$(grep -c 'settingsContentFrame()' "$PERMF")" = 1 ]; then
  ok "PF61-1 内容框消费全集（应接入 8 页逐段在位）"
else
  bad "PF61-1 内容框消费全集缺页或漂移"
fi
# PF61-2 单点唯一 + 标准外字面零新增普查：
# 内容框/收窄钳定义全仓各恰一（无第二单
# 点）；判别字面全仓计数锁现状——顶 126 共
# 1（仅图片页呈现顶让，自持自分叉登记）、
# 顶 81 共 1（单点定义本体）；720 框共 2（主
# 文件钳定义 1 + 救援页 E-2 手抄 1，R19-14
# 登记）；横 20 共 4（主文件：定义 1 + 编
# 辑页豁免面 2；救援页手抄 1）。沿革：日志
# 视窗页原登记自持面（顶 126/横 20 各 1），
# 同日续批（用户实报，fix_diaglog_header_
# spacing.md）整框入单点、自持字面清零——
# 顶 126 由 3→2、横 20 由 5→4，盘点表该页
# 改判「接入面」。同日顶距改判（用户
# 2026-11-28 裁定，fix_frame_top_inset_
# 81.md）：单点定义顶 126→81（上滑 ≈45pt
# 截图位置为标准）——顶 126 由 2→1、顶 81
# 新锁恰 1。新页面手抄间距或新定义
# 出现，计数即变、本断言即红——须先改盘
# 点表再改此数。
if [ "$(grep -h 'func settingsContentFrame' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'func wideNarrowClamp' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'padding(.top, 126)' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -h 'padding(.top, 81)' ./*.swift | wc -l)" = 1 ] \
   && [ "$(grep -hF '.frame(maxWidth: 720)' ./*.swift | wc -l)" = 2 ] \
   && [ "$(grep -h 'padding(.horizontal, 20)' ./*.swift | wc -l)" = 4 ]; then
  ok "PF61-2 单点唯一 + 标准外字面零新增（定义 1/1 · 顶126=1 · 顶81=1 · 720框=2 · 横20=4）"
else
  bad "PF61-2 内容框普查漂移（定义=$(grep -h 'func settingsContentFrame' ./*.swift | wc -l)/$(grep -h 'func wideNarrowClamp' ./*.swift | wc -l) 顶126=$(grep -h 'padding(.top, 126)' ./*.swift | wc -l) 顶81=$(grep -h 'padding(.top, 81)' ./*.swift | wc -l) 720框=$(grep -hF '.frame(maxWidth: 720)' ./*.swift | wc -l) 横20=$(grep -h 'padding(.horizontal, 20)' ./*.swift | wc -l)）"
fi
# PF61-3 豁免/登记面守卫：盘点表非接入面保
# 持其登记形态——首页/编辑页（用户明示豁
# 免）段内零单点调用；图片页顶让 126 在位
# 且零单点调用（contain 可用区公式为既有
# 定案、不被整框顶替）；救援页手抄横 20 +
# 720 框在位且零单点调用（救援隔离：不依
# 赖主应用单点，E-2/R19-14 登记）。
# PFSEG_HOME 沿革：拆分 B11 后段尾锚由
# CompactTitle 改 @main（段内容不变）。
PFSEG_HOME=$(awk '/^struct ListView/,0' "$HOMEF")
PFSEG_EDIT=$(awk '/^struct EditorView/,/^struct EditorHeaderView/' "$EVIEW")
# PFSEG_IMG 沿革：拆分 B3 后取段改指
# $IPAGE（段居新文件尾、抽至文件尾）。
PFSEG_IMG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if [ "$(echo "$PFSEG_HOME" | grep -c 'settingsContentFrame()')" = 0 ] \
   && [ "$(echo "$PFSEG_EDIT" | grep -c 'settingsContentFrame()')" = 0 ] \
   && echo "$PFSEG_IMG" | grep -q 'padding(.top, 126)' \
   && [ "$(echo "$PFSEG_IMG" | grep -c 'settingsContentFrame()')" = 0 ] \
   && [ "$(grep -c 'padding(.horizontal, 20)' "$RESCUE")" = 1 ] \
   && [ "$(grep -cF '.frame(maxWidth: 720)' "$RESCUE")" = 1 ] \
   && [ "$(grep -c 'settingsContentFrame()' "$RESCUE")" = 0 ]; then
  ok "PF61-3 豁免/登记面守卫（首页/编辑页豁免 · 图片页公式面 · 救援手抄隔离）"
else
  bad "PF61-3 豁免/登记面形态漂移"
fi

echo "[58] 前向删除块末合并（AUD-B-05，用户 2026-11-28 裁定；定案 fix_forward_delete_merge.md）"
# FD58-1 定义单点：两合并函数 + 向后最近文本
# 块 + 按键面入口各恰 1。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'func mergeBlockForward' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func mergeListItemForward' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func nearestTextBlock(after' "$EMODEL")" = 1 ] \
  && [ "$(grep -c 'func mergeForwardFromKey' "$EMODEL")" = 1 ]; then
  ok "FD58-1 前向合并定义四点齐全（顶层/列表项/向后查找/按键入口）"
else
  bad "FD58-1 前向合并定义缺失或重复"
fi
# FD58-2 触发两面：delegate 块末空变更支与
# handleKey 硬件 Delete 支；调用普查（两函数
# 名各 3 = 定义 + delegate + 按键入口）与
# keyboardDeleteForward 普查（恰 2 = XSel 接
# 管支 + 本支）。沿革：拆分 B10 后 delegate
# 调用点随 BlockTextView 迁 MomentEditorText
# .swift，两计数改判 $SRC+$ETEXT 合计恒 3
# （同行算术和式，锁内容不变）。
# 改指沿革：拆分 B14 后合计式中原 $SRC 项随 EditorModel 迁 MomentEditorModel.swift 改判 $EMODEL 项（合计值不变）。
if [ "$(( $(grep -c 'mergeBlockForward(' "$EMODEL") + $(grep -c 'mergeBlockForward(' "$ETEXT") ))" = 3 ] \
  && [ "$(( $(grep -c 'mergeListItemForward(' "$EMODEL") + $(grep -c 'mergeListItemForward(' "$ETEXT") ))" = 3 ] \
  && [ "$(grep -c 'keyboardDeleteForward' "$EMODEL")" = 2 ]; then
  ok "FD58-2 前向删除触发两面在位（delegate + 硬件按键）"
else
  bad "FD58-2 前向删除触发面漂移"
fi
# FD58-3 撤销单点：两函数段内 pushHistory 普
# 查（顶层 3 = 空支/文本/列表；列表项 5 = 表
# 内/空末项两支/末项两支），每条落变路径恰一
# 检查点 = 单撤销单元（E2 体系）。
FD58SEG_B=$(awk '/func mergeBlockForward/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
FD58SEG_L=$(awk '/func mergeListItemForward/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if [ "$(echo "$FD58SEG_B" | grep -c 'pushHistory()')" = 3 ] \
  && [ "$(echo "$FD58SEG_L" | grep -c 'pushHistory()')" = 5 ]; then
  ok "FD58-3 前向合并检查点普查（顶层 3 + 列表项 5，单撤销单元）"
else
  bad "FD58-3 前向合并检查点普查漂移"
fi
# FD58-4 原子守卫：两函数各一选中态落点 +
# Diag 同行（原子块永不被键盘删除，F-08 镜像）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'selectedBlockId = next.id' "$EMODEL")" = 2 ] \
  && [ "$(grep -c 'EDIT merge fwd before atomic' "$EMODEL")" = 2 ]; then
  ok "FD58-4 前向原子守卫两支（选中保留 + Diag）"
else
  bad "FD58-4 前向原子守卫漂移"
fi
# FD58-5 Diag 谱系：fwd 行恰 7（mergeBlock-
# Forward 六行：空支两行/文本/列表首项/原子/守
# 卫自身，+ 列表项原子行一行）、列表项 fwd 行
# 恰 5（表内两 case/末项两 case/空末项收敛一
# 行）。守卫自身行 2026-11-28 随 [66] 卡片机制
# 统一新增（impl_card_guard_unify），计数 6→7 改判。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'EDIT merge fwd' "$EMODEL")" = 7 ] \
  && [ "$(grep -c 'EDIT merge list-item fwd' "$EMODEL")" = 5 ]; then
  ok "FD58-5 前向合并 Diag 谱系齐全（顶层 7 + 列表项 5）"
else
  bad "FD58-5 前向合并 Diag 谱系漂移"
fi

echo "[59] 日志视窗页页头图标钮 + 间距同源（用户 2026-11-28 实报；定案 fix_diaglog_header_spacing.md）"
# DL59-1 导出图标钮在位 + 文字胶囊零残留：
# DiagLogPage 段内含统一导出符号 + 无障碍标
# 签（diag.export 键转此一消费）；旧文字胶囊
# 构造（Text 直挂同键 + 生长式 minHeight 46）
# 零残留——防图标改判回潮为文字胶囊。
# （取段沿革：拆分 B4 改自 $DIAGVIEW 抽至文件
# 尾，见 DG56-3 注。图标批沿革：导出符号改引
# 单源 Icons.squareAndArrowUp，值腿改钉 $ICONS
# 定义行，锁值不变。）
DL59SEG=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if echo "$DL59SEG" | grep -qF 'Image(systemName: Icons.squareAndArrowUp)' && has 'static let squareAndArrowUp = "square.and.arrow.up"' "$ICONS" \
   && echo "$DL59SEG" | grep -qF '.accessibilityLabel(Lang.t("diag.export"))' \
   && ! echo "$DL59SEG" | grep -qF 'Text(Lang.t("diag.export"))' \
   && ! echo "$DL59SEG" | grep -qF 'frame(minHeight: 46)'; then
  ok "DL59-1 导出图标钮在位（统一符号 + 无障碍标签，文字胶囊零残留）"
else
  bad "DL59-1 导出钮形态漂移（图标缺失或文字胶囊回潮）"
fi
# DL59-2 黑卡间距同源机制锁：终端卡经设置族
# 内容框单点（settingsContentFrame）接入 +
# 安全区底距独立项在位；手抄间距字面（顶
# 126/81 / 横 20 / 底合成一行式）零残留——
# 顶距来源与设置页同源的源码面锁（量测面见
# 定案报告 §二对照表）。81 为顶距改判新值
# （用户 2026-11-28 裁定，fix_frame_top_
# inset_81.md），同入零残留防按新值手抄。
if echo "$DL59SEG" | grep -q 'settingsContentFrame()' \
   && echo "$DL59SEG" | grep -qF '.padding(.bottom, geo.safeAreaInsets.bottom)' \
   && ! echo "$DL59SEG" | grep -q 'padding(.top, 126)' \
   && ! echo "$DL59SEG" | grep -q 'padding(.top, 81)' \
   && ! echo "$DL59SEG" | grep -q 'padding(.horizontal, 20)' \
   && ! echo "$DL59SEG" | grep -q '40 + geo.safeAreaInsets.bottom'; then
  ok "DL59-2 黑卡间距同源（内容框单点 + 安全区底距，手抄字面零残留）"
else
  bad "DL59-2 黑卡间距同源缺失（单点未接入或手抄回潮）"
fi

echo "[60] 权限页呈现/交互调优（fix_permissions_uiux：图标列/行距/状态色分组/胶囊标示/整行命中/切换过渡——功能与状态口径零改动，PC44 组全数不破；fix_permissions_feedback63 追加：行注请求后才显/未请求文本去除/动作标示统一图标/文案缩短与已声明组归类，PU60-3 改判、PU60-6..8 新增）"
# PU60-1 图标列锁：PermKind.icon 映射在位且
# 13 项符号齐全（段内逐字核对；符号选型口径
# 见 fix_permissions_uiux §二）。
PU60ICON=$(sed -n '/var icon: String/,/^    }/p' "$PERMF")
# （图标批沿革：13 项符号改引单源 Icons.*，段内
# 计数腿改 return Icons. 计数、抽查腿改 Icons 名
# + $ICONS 定义行逐值钉，锁值不变。）
if [ "$(grep -c 'var icon: String' "$PERMF")" = 1 ] \
   && [ "$(echo "$PU60ICON" | grep -c 'return Icons\.')" = 13 ] \
   && echo "$PU60ICON" | grep -qF 'Icons.bellBadge' && has 'static let bellBadge = "bell.badge"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.photoOnRectangleAngled' && has 'static let photoOnRectangleAngled = "photo.on.rectangle.angled"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.photoBadgePlus' && has 'static let photoBadgePlus = "photo.badge.plus"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.arrowTriangle2Circlepath' && has 'static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"' "$ICONS" \
   && echo "$PU60ICON" | grep -qF 'Icons.paperplane' && has 'static let paperplane = "paperplane"' "$ICONS"; then
  ok "PU60-1 权限行图标列（13 项符号映射齐全）"
else
  bad "PU60-1 图标列缺失或符号漂移"
fi
# PU60-2 状态色分组锁：可用态走成功令牌、受
# 阻态（已拒绝/受限制）统一警告色、成功/警告
# 令牌在呈现层各恰一处（statusTint 单点）。
if [ "$(grep -c 'case .granted, .enabled, .available, .lanOK,' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'case .denied, .restricted:' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return T.success' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return T.warning' "$PERMF")" = 1 ]; then
  ok "PU60-2 状态色分组（可用=成功/受阻=警告/余次级，单点）"
else
  bad "PU60-2 状态色分组漂移"
fi
# PU60-3 动作标示统一图标化锁（fix_permis-
# sions_feedback63 改判旧胶囊口径）：文字胶囊
# pillLabel 零残留、f13 喂点随胶囊退役删除；
# 标示收口 actionMark 单点（定义 1 + 调用 2：
# 请求 / 去系统设置），字形 PermGuideGlyph
# 全页同一枚（定义 1、实例化仅 actionMark 内
# 1 处），无障碍标签经 accessibilityLabel
# 保留原文语义。
# 改判（fix_permissions_page，用户 2026-11-
# 29 明令）：玻璃圆包裹退役——pill 玻璃在
# PERMF 内应为零残留（原 = 1 锁「玻璃圆形态
# 在位」同行改判 = 0，棘轮同行改字净 0）；
# 字形裸呈、36 占位盒恒定（盒锁见 PP135-1，0.9.78 合流自 PP127 改判）。
if [ "$(grep -c 'pillLabel' "$PERMF")" = 0 ] \
   && [ "$(grep -c 'private var f13' "$PERMF")" = 0 ] \
   && [ "$(grep -c 'func actionMark' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'actionMark(label: Lang.t(' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'struct PermGuideGlyph: Shape' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'PermGuideGlyph()' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'accessibilityLabel(label)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'glassControl(radius: Radius.pill)' "$PERMF")" = 0 ]; then
  ok "PU60-3 动作标示统一图标（文字胶囊零残留、字形单点一枚、圆形包裹已退役）"
else
  bad "PU60-3 动作标示形态漂移（文字胶囊回潮、字形不统一或圆形包裹回潮）"
fi
# PU60-4 整行命中锁：行动作收口单点 + 整行钮
# （RowPressStyle radius 0）恰一，胶囊不再自
# 成嵌套钮（Button { 零处）。
if [ "$(grep -c 'func rowAction' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'RowPressStyle(radius: 0)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'Button(action: act)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'Button {' "$PERMF")" = 0 ]; then
  ok "PU60-4 整行命中（动作行整行成钮、无嵌套钮）"
else
  bad "PU60-4 整行命中形态漂移"
fi
# PU60-5 行距与过渡锁：长文行距（intro + 行
# 注）两处同式、状态切换 0.15 easeOut 一处、
# 图标字形封顶（min(f16, 24)）一处。
if [ "$(grep -c 'lineSpacing(f12 \* 0.55)' "$PERMF")" = 2 ] \
   && [ "$(grep -c 'easeOut(duration: 0.15)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'min(f16, 24)' "$PERMF")" = 1 ]; then
  ok "PU60-5 行距/切换过渡/字形封顶在位"
else
  bad "PU60-5 行距或过渡缺失"
fi
# PU60-6 无功能行注显示条件锁（fix_permis-
# sions_feedback63 ①⑥）：noteIsNoFeature 集
# 合恰八项（远程推送经已声明组归类改判移出、
# 注改真实状态说明），showsNote 谓词单点且
# 逐项条件在位（标准面请求后结果集 / 本地网
# 络非未探针 / Face ID 可用），行注渲染经该
# 谓词把关恰一处。
PU60NOTE=$(sed -n '/var noteIsNoFeature: Bool/,/^    }/p' "$PERMF")
if [ "$(grep -c 'var noteIsNoFeature: Bool' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'func showsNote' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'if showsNote(kind, status)' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return status != .unknown' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'return status == .available' "$PERMF")" = 1 ] \
   && [ "$(grep -c 'case .granted, .denied, .restricted, .writeOnly:' "$PERMF")" = 1 ] \
   && echo "$PU60NOTE" | grep -qF '.calendar' \
   && echo "$PU60NOTE" | grep -qF '.faceID' \
   && echo "$PU60NOTE" | grep -qF '.localNetwork' \
   && echo "$PU60NOTE" | grep -qF '.reminders' \
   && ! echo "$PU60NOTE" | grep -qF '.pushEnv'; then
  ok "PU60-6 无功能行注请求后才显（集合八项 + 谓词逐项条件）"
else
  bad "PU60-6 行注显示条件漂移"
fi
# PU60-7 「未请求」文本去除锁（fix_permis-
# sions_feedback63 ②）：trailing 段内状态词
# 渲染被「未定 + 请求标示在位」门挡恰一处；
# 状态词本体（Lang.t(status.langKey)）仍在
# 段内（余状态照常呈现、状态值不动）。
PU60TRAIL=$(sed -n '/private func trailing/,/^    }/p' "$PERMF")
if echo "$PU60TRAIL" | grep -qF 'if !(status == .notDetermined' \
   && echo "$PU60TRAIL" | grep -qF '&& showsRequest(kind, status)) {' \
   && echo "$PU60TRAIL" | grep -qF 'Text(Lang.t(status.langKey))'; then
  ok "PU60-7 未请求文本去除（与请求标示并置时隐去、余状态不动）"
else
  bad "PU60-7 未请求去除门缺失或状态词本体受损"
fi
# PU60-8 文案缩短/归类改写锁（fix_permis-
# sions_feedback63 ③⑥）：中英四键新文案逐字
# 在位、旧长文特征片段五包零残留、远程推送
# 注五语均已脱离无功能句（归类=声明+账号侧
# 配套）、后台注已脱离声明口径起句。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = {}
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json",
              encoding="utf-8") as f:
        packs[c] = json.load(f)
new = {
  "zh-CN": {
    "perm.note_notifications": "桥接长操作完成时提醒",
    "perm.note_location": "天气使用：显示所在城市的天气",
    "perm.note_live_activities":
        "桥接长操作与场景运行正在使用",
    "perm.note_background":
        "系统调度中：热修复指令拉取与附件快照清理",
    "perm.note_push_env": "发送需账号配套"},
  "en-US": {
    "perm.note_notifications":
        "Notifies when bridge long operations finish",
    "perm.note_location":
        "In use by Weather: your city's weather",
    "perm.note_live_activities":
        "In use by bridge long operations and scenario runs",
    "perm.note_background":
        "System-scheduled: hot-fix fetch and "
        "attachment snapshot cleanup",
    "perm.note_push_env":
        "Sending requires account-side setup"},
}
for c, kv in new.items():
    for k, v in kv.items():
        if packs[c].get(k) != v:
            sys.exit(1)
old_frag = ["同一授权", "同一授權",
            "same authorization", "同じ許可です",
            "같은 권한입니다", "中开关", "中開關",
            "toggle in Settings", "で切り替えます",
            "에서 전환합니다", "已声明，系统调度",
            "已宣告，系統排程", "Declared and scheduled",
            "宣言済みでシステムがスケジュールします",
            "선언되었고 시스템이 예약합니다"]
for c in codes:
    blob = "\n".join(str(v) for v in packs[c].values())
    if any(fr in blob for fr in old_frag):
        sys.exit(1)
nofeat = {"暂无功能使用", "暫無功能使用",
          "No feature uses it yet",
          "まだ使う機能はありません",
          "아직 사용하는 기능이 없습니다"}
for c in codes:
    if packs[c]["perm.note_push_env"] in nofeat:
        sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "PU60-8 文案缩短 + 已声明组归类措辞（新文案在位、旧长文零残留）"
else
  bad "PU60-8 文案漂移（新文案缺失或旧长文回潮）"
fi

echo "[62] 实况按功能样式设计（impl_liveops_design：kind 图标/色单点 / phase 参与渲染 / 灵动岛成卡治长黑条 / 终态步名）"
# LV62-1 样式单点：LiveOpStyle 恰一处；五 kind
# 图标各恰一（映射本体）；五 kind 主题色以
# kindTint 分支在位。
if [ "$(grep -c 'enum LiveOpStyle' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'wrench.and.screwdriver.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c '"checklist"' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'square.and.arrow.up.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'square.and.arrow.down.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'antenna.radiowaves.left.and.right' "$LIVEWIDGET")" = 1 ] \
   && has 'case .bridgeOp: return .indigo' "$LIVEWIDGET" \
   && has 'case .scenario: return .teal' "$LIVEWIDGET" \
   && has 'case .export: return .orange' "$LIVEWIDGET" \
   && has 'case .restore: return .purple' "$LIVEWIDGET" \
   && has 'case .bridge: return .blue' "$LIVEWIDGET"; then
  ok "LV62-1 kind 图标/主题色单点（五 kind 全映射）"
else
  bad "LV62-1 kind 样式单点缺失或映射漂移"
fi
# LV62-2 phase 参与渲染：三阶段覆盖图标各恰
# 一、symbol/tint 双函数以 (kind, phase) 入参
# 在位（终态/等待态覆盖 kind 本体的单点）。
if [ "$(grep -c 'checkmark.circle.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'exclamationmark.circle.fill' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'pause.circle.fill' "$LIVEWIDGET")" = 1 ] \
   && has 'static func symbol(kind: LiveOpKind,' "$LIVEWIDGET" \
   && has 'static func tint(kind: LiveOpKind,' "$LIVEWIDGET"; then
  ok "LV62-2 phase 渲染分支在位（done/failed/waiting 覆盖）"
else
  bad "LV62-2 phase 渲染分支缺失"
fi
# LV62-3 minimal 态新形态：旧无色圆点零残留；
# minimal 段以 kind/阶段图标呈现；全文件经样
# 式单点取图标共五处（徽章 / 展开 trailing /
# compact 两态 / minimal）。
SEG62=$(awk '/} minimal: {/,/liveOpsKeylineTint/' "$LIVEWIDGET")
if [ "$(grep -c 'Circle()' "$LIVEWIDGET")" = 0 ] \
   && [ "$(grep -c 'Image(systemName: LiveOpStyle.symbol' "$LIVEWIDGET")" = 5 ] \
   && printf '%s' "$SEG62" | grep -q 'Image(systemName: LiveOpStyle.symbol'; then
  ok "LV62-3 minimal 态图标化（无色圆点零残留）"
else
  bad "LV62-3 minimal 态形态漂移"
fi
# LV62-4 终态步名接线：导出/导入 defer 与场
# 景 finish 的 end 步名走 liveops.done/failed
# 本地化键（机器词 export/import/finalCode
# 直传已退役）；桥操作 end 保留工具名作步名
# （B34-6 计数不破，见报告口径）。
# 沿革：拆分 B12 后导出/导入 defer 步名随
# Library 迁 MomentLibrary.swift，三计数腿
# 改指 $LIBRARY（基数不变）；机器词直传零
# 残留两腿扩至两文件同查（段内现恒零）。
if [ "$(grep -c 'liveops.done' "$LIBRARY")" = 2 ] \
   && [ "$(grep -c 'liveops.failed' "$LIBRARY")" = 2 ] \
   && [ "$(grep -c 'liveops.running' "$LIBRARY")" = 2 ] \
   && [ "$(grep -c 'liveops.done' "$UITEST")" = 1 ] \
   && [ "$(grep -c 'liveops.failed' "$UITEST")" = 2 ] \
   && [ "$(( $(grep -c 'step: "export"' "$SRC") + $(grep -c 'step: "export"' "$LIBRARY") ))" = 0 ] \
   && [ "$(( $(grep -c 'step: "import"' "$SRC") + $(grep -c 'step: "import"' "$LIBRARY") ))" = 0 ] \
   && [ "$(grep -c 'step: finalCode)' "$UITEST")" = 0 ] \
   && [ "$(grep -c 'step: job.code)' "$UITEST")" = 0 ]; then
  ok "LV62-4 终态步名本地化接线（导出/导入/场景）"
else
  bad "LV62-4 终态步名接线漂移"
fi
# LV62-5 长黑条治法：展开三区在位、徽章锚两
# 处共用（锁屏 + 展开 leading）、背景淡染与
# keyline 着色齐备（keylineTint 为 DynamicIsland
# 自有方法直调——原 View 扩展包法类型不符，
# 0.9.63 组版构建实证后纠正，沿革见
# impl_liveops_design.md 组版附记）。
if [ "$(grep -c 'DynamicIslandExpandedRegion' "$LIVEWIDGET")" = 3 ] \
   && [ "$(grep -c 'LiveOpBadge(' "$LIVEWIDGET")" = 2 ] \
   && has 'activityBackgroundTint' "$LIVEWIDGET" \
   && has 'keylineTint' "$LIVEWIDGET" \
   && has 'struct LiveOpBadge' "$LIVEWIDGET"; then
  ok "LV62-5 灵动岛成卡 + 锁屏卡面着色在位"
else
  bad "LV62-5 展开成卡形态缺失"
fi

echo "[63] 全面审计批 4 编辑器遗留（fix_audit_batch4_editor.md：B-04/SL-16 校验/B-01/F-13/B-06/M-10/M-09/F-16/B-03）"
# EB63-1 URL 抑制逐字移植（B-04/m-03）：up-
# dateSlash 段内含剥前导集 + 大小写不敏感三前
# 缀判；旧口径两判（前字 : 或 / 抑制、所在词
# 词首 hasPrefix）段内零残留。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_US=$(awk '/func updateSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if echo "$EB63SEG_US" | grep -q 'leadChars' \
  && echo "$EB63SEG_US" | grep -q 'tokLow.hasPrefix("http://")' \
  && echo "$EB63SEG_US" | grep -q 'tokLow.hasPrefix("https://")' \
  && echo "$EB63SEG_US" | grep -q 'tokLow.hasPrefix("www.")' \
  && ! echo "$EB63SEG_US" | grep -q 'chars\[ts - 1\] == ":"' \
  && ! echo "$EB63SEG_US" | grep -q 'word.hasPrefix'; then
  ok "EB63-1 斜杠 URL 抑制与 Web 逐字同面（剥前导 + 大小写不敏感）"
else
  bad "EB63-1 URL 抑制判定面漂移"
fi
# EB63-2 链接提交校验面（SL-16）：applyLink
# 段内为解析 + scheme 白名单 + host 非空；旧
# 前缀判段内零残留。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_AL=$(awk '/func applyLink/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if echo "$EB63SEG_AL" | grep -q 'URL(string: trimmed)' \
  && echo "$EB63SEG_AL" | grep -q 'scheme == "http" || scheme == "https"' \
  && ! echo "$EB63SEG_AL" | grep -q 'trimmed.hasPrefix("http://")'; then
  ok "EB63-2 链接校验为解析 + 协议白名单（Web submit_slash_link 同面）"
else
  bad "EB63-2 链接校验面漂移"
fi
# EB63-3 公式块转换保内容（B-01）：mathBlock
# case 段内含空支（旧三行逐字产出）与非空支
# （围栏夹原 runs）；无条件整体替换式赋值消
# 失（段内 b.runs = 赋值恰 2 = 两支各一）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_MB=$(awk '/case "mathBlock":/ {f=1} f {print} f && /case "callout":/ {exit}' "$EMODEL")
if echo "$EB63SEG_MB" | grep -q 'if b.text.isEmpty' \
  && echo "$EB63SEG_MB" | grep -qF '["text": "$$\n"]] + b.runs' \
  && echo "$EB63SEG_MB" | grep -qF '"$$\n\n$$"' \
  && [ "$(echo "$EB63SEG_MB" | grep -c 'b.runs = ')" = 2 ]; then
  ok "EB63-3 公式块转换围栏保正文（空支产出与旧逐字同）"
else
  bad "EB63-3 公式块转换保内容形态漂移"
fi
# EB63-4 链接表单延迟剥离（F-13）：applyIn-
# lineSlash 段内 link 记账行号 < 首个 remove-
# RunRange 行号（打开不剥）；快照含 token 长；
# applyLink 段内提交剥除 + 同式换算在位；
# applySlash 段内 link 不落盘门在位。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_AIS=$(awk '/func applyInlineSlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
EB63_LN_LINK=$(echo "$EB63SEG_AIS" | grep -n 'if act == "link"' | head -1 | cut -d: -f1)
EB63_LN_RM=$(echo "$EB63SEG_AIS" | grep -n 'removeRunRange' | head -1 | cut -d: -f1)
EB63SEG_AS=$(awk '/func applySlash/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
if [ -n "$EB63_LN_LINK" ] && [ -n "$EB63_LN_RM" ] \
  && [ "$EB63_LN_LINK" -lt "$EB63_LN_RM" ] \
  && echo "$EB63SEG_AIS" | grep -q 'linkTokenLen = slashTokenLen' \
  && echo "$EB63SEG_AL" | grep -q 'removeRunRange(b, start: linkTokenStart' \
  && echo "$EB63SEG_AL" | grep -q 'adjustedSel(linkSelStart,' \
  && echo "$EB63SEG_AS" | grep -q 'if act != "link" { scheduleSave() }' \
  && grep -q 'private var linkTokenLen = 0' "$EMODEL"; then
  ok "EB63-4 链接打开不剥不压不落盘、提交才剥（取消零丢字）"
else
  bad "EB63-4 链接延迟剥离链漂移"
fi
# EB63-5 sheet 前清斜杠态（B-06/m-05）：三
# sheet 呈现真值各有一枚 onChange 清面板态
# （计数 3）；清法只置 slashBlockId（token
# 文本与 linkForm 会话不动）。
# 沿革：拆分 B13 后三 onChange 随 EditorView
# 迁 MomentEditorView.swift，四腿改指
# $EVIEW（计数 3 不变）。
if [ "$(grep -c 'if v { editor.slashBlockId = nil }' "$EVIEW")" = 3 ] \
  && grep -q '.onChange(of: ui.showPhotoPicker)' "$EVIEW" \
  && grep -q '.onChange(of: ui.showFilePicker)' "$EVIEW" \
  && grep -q '.onChange(of: editor.showReplacePicker)' "$EVIEW"; then
  ok "EB63-5 三 sheet 唤起前清斜杠面板态（幽灵面板根治）"
else
  bad "EB63-5 sheet 前清斜杠态漏斗漂移"
fi
# EB63-6 拾起取消清菜单（M-10）：clearDrag-
# State 单点定义在位（两菜单守卫清）；行侧调
# 用恰 2（onCancel + onDisappear）；commit-
# Drag 段不经此路（原地松手留菜单定案）。
EB63SEG_CD=$(awk '/func commitDrag/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODEL")
# 调用计数沿革：拆分 B13 后行侧两调用随
# BlockRow 迁 MomentEditorView.swift，计数
# 改指 $EVIEW（定义腿留 $SRC EditorModel）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if grep -q 'func clearDragState(for id: String)' "$EMODEL" \
  && [ "$(grep -c 'editor.clearDragState(for: block.id)' "$EVIEW")" = 2 ] \
  && ! echo "$EB63SEG_CD" | grep -q 'clearDragState'; then
  ok "EB63-6 拖拽取消/卸载单点复位含拾起菜单（落位路不经）"
else
  bad "EB63-6 拖拽复位单点漂移"
fi
# EB63-7 flow 不钳（M-09）：commitDrag 落点钳
# 制与 dragShift 栏界门同源同式——两段均含
# twoPaneIndependent 条件（flow 下两门皆开）。
# 取段沿革：拆分 B13 后 dragShift 随 Block-
# Row 迁 MomentEditorView.swift，EB63SEG_
# DS 取段改指 $EVIEW（commitDrag 段留 $SRC）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_DS=$(awk '/private var dragShift/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEW")
if echo "$EB63SEG_CD" | grep -q 'columnsActive, twoPaneIndependent,' \
  && echo "$EB63SEG_DS" | grep -q 'editor.twoPaneIndependent,'; then
  ok "EB63-7 拖拽钳制仅 independent（落点/让位两门同源）"
else
  bad "EB63-7 flow 钳制门漂移"
fi
# EB63-8 拖拽维护 layout 锚（F-16）：commit-
# Drag 段内含重排前分界数快照（normalize-
# Boundary）+ 同数切分重写 + Diag 打点。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if echo "$EB63SEG_CD" | grep -q 'Self.normalizeBoundary(blocks: blocks,' \
  && echo "$EB63SEG_CD" | grep -q '"left": Array(ids\[..<ab\])' \
  && echo "$EB63SEG_CD" | grep -q 'drag anchor maintained'; then
  ok "EB63-8 拖拽重排同数维护 independent 锚名单"
else
  bad "EB63-8 拖拽锚维护漂移"
fi
# EB63-9 面板锚改光标行（B-03）：行锚字段 +
# updateSlash 绑定写入 + 调用方同矩形传参 +
# slashLayer 锚优先（行底 +10）与异块回退门
# （slashAnchorBlockId == blk?.id）全在位。
# 沿革：拆分 B10 后调用方传参腿随 BlockText-
# View 迁 MomentEditorText.swift，改指 $ETEXT
# （锁内容不变）。
# 再沿革：拆分 B13 后 slashLayer 随 Editor-
# View 迁 MomentEditorView.swift，EB63SEG_
# SL 取段改指 $EVIEW（行锚字段声明在
# EditorModel、$SRC 不动）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EB63SEG_SL=$(awk '/private var slashLayer/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEW")
if grep -q 'var slashAnchorBlockId: String?' "$EMODEL" \
  && echo "$EB63SEG_US" | grep -q 'slashAnchorBlockId = block.id' \
  && grep -q 'caretLineTop: caretLineTop,' "$ETEXT" \
  && echo "$EB63SEG_SL" | grep -q 'editor.slashAnchorBlockId == blk?.id' \
  && echo "$EB63SEG_SL" | grep -q 'editor.slashAnchorBottomY + 10' \
  && echo "$EB63SEG_SL" | grep -q ': top + bh + 10'; then
  ok "EB63-9 斜杠面板纵向锚 = 光标行（缺失/异块回退块底）"
else
  bad "EB63-9 面板光标行锚漂移"
fi

echo "[64] 媒体解码管线收口（审计批 3）"
# MD64-1 管线单点：MediaDecode 本体（解码/共
# 享缓存/帧时长取数）+ ImageIO 缩略图降采样
# 路 + 三字典（GIF/APNG/WebP）取数在位；旧
# decodeImage 零残留（与 SVG42-1 分工：彼锁
# publish 汇合调用面、此锁管线本体）。拆分
# B6 沿革：管线本体随媒体解码族迁 $MDEC，
# 六 has 改指（锁内容不变）；decodeImage 恒
# 零仍查 $SRC。
if has 'enum MediaDecode' "$MDEC" \
   && has 'static func image(for key' "$MDEC" \
   && has 'NSCache<NSString, UIImage>' "$MDEC" \
   && has 'CGImageSourceCreateThumbnailAtIndex' "$MDEC" \
   && has 'kCGImagePropertyAPNGDictionary' "$MDEC" \
   && has 'kCGImagePropertyWebPDictionary' "$MDEC" \
   && [ "$(grep -cF 'decodeImage(' "$SRC")" = 0 ]; then
  ok "MD64-1 解码管线单点（缓存 + 降采样 + 三字典帧时长、旧路零残留）"
else
  bad "MD64-1 解码管线漂移"
fi
# MD64-2 帧时长裁定表驱动：MomentImageLoad
# .swift 纯核心（MediaFrameTiming）以宿主
# swiftc 编译运行——候选序（GIF 双位/APNG
# 位/WebP 位）+ 零负跳过 + 下限钳 + 缺省回
# 落，任一不符即红（沿 IMG55-2 先例）。
MD64D=$(mktemp -d)
cat > "$MD64D/main.swift" <<'MDEOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

check(MediaFrameTiming.resolve(candidates: [])
        == 0.1, "empty default")
check(MediaFrameTiming.resolve(candidates: [nil, nil])
        == 0.1, "nils default")
check(MediaFrameTiming.resolve(candidates: [0.05])
        == 0.05, "gif unclamped hit")
check(MediaFrameTiming.resolve(candidates: [nil, 0.2])
        == 0.2, "clamped fallback hit")
check(MediaFrameTiming.resolve(candidates: [0, 0.3])
        == 0.3, "zero skipped")
check(MediaFrameTiming.resolve(candidates: [-1, 0.4])
        == 0.4, "negative skipped")
check(MediaFrameTiming.resolve(candidates: [0.001])
        == 0.02, "floor clamp")
check(MediaFrameTiming.resolve(
        candidates: [nil, nil, nil, nil, 0.12, nil])
        == 0.12, "webp position hit")
check(MediaFrameTiming.resolve(
        candidates: [nil, nil, 0.08, nil, nil, nil])
        == 0.08, "apng position hit")
check(MediaDecodePolicy.blockMaxPixel == 2048,
      "block cap value")
check(MediaDecodePolicy.coverMaxPixel == 2048,
      "cover cap value")

if failures == 0 {
    print("MEDIA_TIMING_PASS")
} else {
    print("MEDIA_TIMING_FAIL \(failures)")
}
MDEOF
SWIFTC64=""
for c64 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c64" ] && [ -x "$c64" ]; then
    SWIFTC64="$c64"; break
  fi
done
if [ -n "$SWIFTC64" ] \
   && "$SWIFTC64" -O -o "$MD64D/media_test" \
        "$IMGCORE" "$MD64D/main.swift" 2>"$MD64D/err.log" \
   && [ "$("$MD64D/media_test" 2>/dev/null)" = "MEDIA_TIMING_PASS" ]; then
  ok "MD64-2 帧时长裁定表驱动全过（候选序/下限钳/缺省回落）"
else
  bad "MD64-2 帧时长裁定表驱动失败（swiftc=$SWIFTC64，详见编译/运行输出）"
  sed 's/^/    MD64-2: /' "$MD64D/err.log" | head -5
  "$MD64D/media_test" 2>/dev/null | sed 's/^/    MD64-2: /' | head -5
fi
rm -rf "$MD64D"
# MD64-3 块内动图承载（AUD-D-01）：AnimImage-
# View 定义恰 1、五面消费恰 5（ItemImageView
# 瓦/封面共用、图块、MD 图、图文卡两面）；
# 块内媒体面 Image(uiImage: 代码残留恰 1 =
# 头像自定义图（非媒体解码面、不在本批口径）。
# 拆分 B6 沿革：定义随 AnimImageView 迁
# $MDEC 改指（恰 1 不变）；消费 5 与头像残留
# 仍在 $SRC 不动。
# 拆分 B8 沿革：消费 5 中 MD 图 1 点随
# MdImageView 迁 $MDVIEWS，消费计数改判
# $SRC+$MDVIEWS 合计恒 5（同行算术和式）；
# 头像残留仍在 $SRC 不动。
# 拆分 B9 沿革：消费 5 中 2 点随块视图余族
# 迁 $BVIEWS，消费计数改判 $SRC+$BVIEWS+
# $MDVIEWS 合计恒 5（同式）。
# 拆分 B16 沿革：消费 5 中 ItemImageView/
# ImageBlockView 2 点随段 8 迁 $IMGV，消费
# 计数改判四文件合计恒 5（同式）。
if [ "$(grep -c 'struct AnimImageView' "$MDEC")" = 1 ] \
   && [ "$(( $(grep -c 'AnimImageView(' "$SRC") + $(grep -c 'AnimImageView(' "$BVIEWS") + $(grep -c 'AnimImageView(' "$MDVIEWS") + $(grep -c 'AnimImageView(' "$IMGV") ))" = 5 ] \
   && [ "$(grep -cF 'Image(uiImage:' "$HOMEF")" = 1 ]; then
  ok "MD64-3 动图承载五面统一（AnimImageView 定义 1 + 消费 5）"
else
  bad "MD64-3 动图承载漂移（AnimImageView=$(grep -c 'AnimImageView(' "$SRC") Image(uiImage:=$(grep -cF 'Image(uiImage:' "$HOMEF")）"
fi
# MD64-4 降采样接线（AUD-E-04/D-06）：块内四
# 视图的 load 调用全带 blockMaxPixel 桶恰 10
# （Item 3 + 图块 3 + MD 1 + 图文 3）；load
# 双入口默认参数在位（图片页不传 = 全尺寸
# 口径不破）。拆分 B6 沿革：双入口默认随
# ImageLoader 迁 $MDEC 改指（恰 2 不变）；
# 带桶 10 调用点仍在 $SRC 不动。
# 拆分 B8 沿革：带桶 10 中 MD 图 1 点随
# MdImageView 迁 $MDVIEWS，计数改判
# $SRC+$MDVIEWS 合计恒 10（同行算术和式）。
# 拆分 B9 沿革：带桶 10 中图文 3 点随
# ImgTextBlockView 迁 $BVIEWS，计数改判
# $SRC+$BVIEWS+$MDVIEWS 合计恒 10（同式）。
# 拆分 B16 沿革：带桶 10 中 Item 3 + 图块
# 3 点随段 8 迁 $IMGV，计数改判四文件合计
# 恒 10（同式）。
# fix_cover_bucket 改判：Item 3 点改带
# faceMaxPixel（面内单点派生：封面面 =
# coverMaxPixel、余面 = blockMaxPixel），
# 块桶字面降为 7、faceMaxPixel 3 点在
# $IMGV，计数改判 7 + 3 合计恒 10（同式，
# 全调用点显式带桶的不变量不变）。
if [ "$(( $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$SRC") + $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$BVIEWS") + $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$MDVIEWS") + $(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$IMGV") ))" = 7 ] \
   && [ "$(grep -c 'maxPixel: faceMaxPixel' "$IMGV")" = 3 ] \
   && [ "$(grep -c 'maxPixel: CGFloat? = nil' "$MDEC")" = 2 ]; then
  ok "MD64-4 降采样接线（块内 10 调用点带桶：块桶字面 7 + 面派生 3 + 双入口默认 nil）"
else
  bad "MD64-4 降采样接线漂移（带桶=$(grep -c 'maxPixel: MediaDecode.blockMaxPixel' "$SRC") 面派生=$(grep -c 'maxPixel: faceMaxPixel' "$IMGV") 默认=$(grep -c 'maxPixel: CGFloat? = nil' "$MDEC")）"
fi
# MD64-5 视频自然比例 + 失败态（AUD-D-04）：
# holder 比例/失败双状态 + 轨道回填与失败观
# 察两方法 + 失败面符号 + 播放失败行 + 临时
# 名扩展名派生（恒名 .mov 字面零残留）。
# 沿革：拆分 B3 后视频族迁 MomentVideoViews
# .swift，本组在位腿改指 $VIDEO；.mov 零残
# 留计数扩至 $SRC+$VIDEO 合计（锁内容不变）。
# 图标批沿革：失败面符号改引单源 Icons
# .videoBadgeExclamationmark，值腿改钉 $ICONS
# 定义行，锁值不变。
if has '@Published var aspect' "$VIDEO" \
   && has '@Published var failed' "$VIDEO" \
   && has 'private func resolveAspect' "$VIDEO" \
   && has 'private func watchItem' "$VIDEO" \
   && has 'Icons.videoBadgeExclamationmark' "$VIDEO" && has 'static let videoBadgeExclamationmark = "video.badge.exclamationmark"' "$ICONS" \
   && has 'VIDEO play failed' "$VIDEO" \
   && has 'preferredFilenameExtension' "$VIDEO" \
   && [ "$(( $(grep -cF 'video-\(fid).mov' "$SRC") + $(grep -cF 'video-\(fid).mov' "$VIDEO") ))" = 0 ]; then
  ok "MD64-5 视频自然比例 + 失败态 + 临时名派生在位"
else
  bad "MD64-5 视频形态漂移"
fi

# [65] 审计批 6 首页细项（fix_audit_batch6_home）
echo "[65] 审计批 6 首页细项（AUD-A-01/04/05/06/07）"
# HM65-1 封面 URL 白名单单点（AUD-A-01）：cover
# 段内 image/gallery 两支过 safeCoverURL、img-
# TextCard 支无 URL 路（与 Web cover_in_node 同
# 序）。段界：safeCoverURL 定义至 attachment 支。
CV65=$(awk '/static func safeCoverURL/,/case "attachment":/' "$HOMEF")
ITC65=$(echo "$CV65" | awk '/case "imgTextCard", "imageTextRow":/,/case "gallery":/')
if [ "$(echo "$CV65" | grep -cF 'MemoItem.safeCoverURL(')" = 2 ] \
   && ! echo "$ITC65" | grep -q 'url'; then
  ok "HM65-1 封面白名单单点（image/gallery 过检、图文卡无 URL 路）"
else
  bad "HM65-1 封面 URL 口径漂移（AUD-A-01）"
fi
# HM65-2 页眉命中阈值（AUD-A-04）：< 1 恰两处
# （头像/搜索胶囊）、< 0.5 零处（死区口径回潮
# 即红）；Sanitizer 门带由 F30-21 锚 30。
if [ "$(grep -cF 'allowsHitTesting(compactP < 1)' "$HHDR")" = 2 ] \
   && [ "$(grep -cF 'allowsHitTesting(compactP < 0.5)' "$HHDR")" = 0 ]; then
  ok "HM65-2 页眉命中阈值 p<1 ×2、死区阈值零回潮（改读 \$HHDR，fix_home_scroll_perf）"
else
  bad "HM65-2 页眉命中阈值漂移（AUD-A-04）"
fi
# HM65-3 网格组头大写（AUD-A-05）：组头段（至
# LazyVGrid）含 .textCase(.uppercase)。
GH65=$(awk '/Text\(group.title\)/,/LazyVGrid/' "$HOMEF")
if echo "$GH65" | grep -qF '.textCase(.uppercase)'; then
  ok "HM65-3 网格组头大写呈现 在位"
else
  bad "HM65-3 网格组头缺大写呈现（AUD-A-05）"
fi
# HM65-4 图文方卡药丸单点（AUD-A-06）：段内走
# squareFoldPill、无内联自绘收起钮。段界至
# squareTags。
SI65=$(awk '/private func squareImageCard/,/private func squareTags/' "$HOMEF")
if echo "$SI65" | grep -qF 'squareFoldPill(expand: expand,' \
   && ! echo "$SI65" | grep -qF 'Button(Lang.t("list.collapse"))'; then
  ok "HM65-4 图文方卡折叠药丸走 squareFoldPill 单点"
else
  bad "HM65-4 图文方卡药丸漂移（AUD-A-06）"
fi
# HM65-5 列表动作辞焦（AUD-A-07；有序配对
# 版，补丁债偿还批三改判，audit_patch_debt
# C-8 同型）：旧式以两段内 resignSearch()
# 计数锁基数（沿革 4→2：注册单点化后行同体
# 动作移出两段、收口 makeRowEntry——其辞焦
# 由 F30-2 点名集承接）。改有序配对：两段
# 内每次辞焦的后继动作序列逐名恒等——左滑
# 段 [delete, pin]、网格菜单段 [pin,
# delete]；缺一、添一、换序皆红（负对照见
# repay_patch_debt_3.md）。
HM65OUT=$(python3 - "$HOMEF" <<'PYEOF'
import sys
lines = open(sys.argv[1], encoding="utf-8").read().splitlines()
def is_code(i):
    return not lines[i].strip().startswith("//")
def find(pat, start=0):
    for i in range(start, len(lines)):
        if pat in lines[i]:
            return i
    return -1
def seq(a, b):
    out = []
    for i in range(a, b):
        if "resignSearch()" in lines[i] and is_code(i):
            j = i + 1
            while j < b and (not lines[j].strip() or not is_code(j)):
                j += 1
            nxt = lines[j] if j < b else ""
            if "library.softRemove" in nxt:
                out.append("delete")
            elif "library.togglePin" in nxt:
                out.append("pin")
            else:
                out.append(f"?@{i + 1}")
    return out
sw = seq(find("swipeActions(edge: .trailing"),
         find("private func titleRow"))
sq = find("private func squareCard")
cm = seq(find(".contextMenu {", sq),
         find("private func squareTextCard"))
bad = []
if sw != ["delete", "pin"]:
    bad.append(f"swipe seq {sw} != [delete, pin]")
if cm != ["pin", "delete"]:
    bad.append(f"menu seq {cm} != [pin, delete]")
for x in bad:
    print("HM65-5:", x)
sys.exit(1 if bad else 0)
PYEOF
)
HM65CODE=$?
[ -n "$HM65OUT" ] && echo "$HM65OUT" | sed 's/^/  /'
if [ "$HM65CODE" = 0 ]; then
  ok "HM65-5 左滑/网格菜单四动作辞焦有序配对在位"
else
  bad "HM65-5 列表动作辞焦缺失（AUD-A-07）"
fi
# [66] 卡片防误触机制统一收口（impl_card_guard_unify：codeBlock/embedCard 接入 cardMenuTypes + 结构守卫）
echo "[66] 卡片防误触机制统一（impl_card_guard_unify.md：成员集单点 + 合并守卫 + 选中描边同点消费）"
# CG66-1 成员集：cardMenuTypes 恰 11 型且含 codeBlock/embedCard。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
CM66=$(awk '/static let cardMenuTypes/,/\]/' "$EMODEL")
if [ "$(echo "$CM66" | grep -o '"[a-zA-Z-]*"' | sort -u | wc -l | tr -d ' ')" = 11 ] \
   && echo "$CM66" | grep -qF '"codeBlock"' \
   && echo "$CM66" | grep -qF '"embedCard"'; then
  ok "CG66-1 卡片机制成员集 11 型（基线 9 + codeBlock/embedCard）"
else
  bad "CG66-1 成员集漂移（应恰 11 型含 codeBlock/embedCard）"
fi
# CG66-2 非接入型不被误伤：纯文本流五型不在成员集内。
if ! echo "$CM66" | grep -qE '"(paragraph|heading|todo|quote|callout)"'; then
  ok "CG66-2 文本流五型（段落/标题/待办/引用/提示）不在成员集"
else
  bad "CG66-2 文本流块型误入成员集（合并模型被剥夺）"
fi
# CG66-3 editCardTypes 恒 5 型且不含新成员（新成员菜单只出删除）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
EC66=$(awk '/static let editCardTypes/,/\]/' "$EMODEL")
if [ "$(echo "$EC66" | grep -o '"[a-zA-Z-]*"' | sort -u | wc -l | tr -d ' ')" = 5 ] \
   && ! echo "$EC66" | grep -qE '"(codeBlock|embedCard)"'; then
  ok "CG66-3 editCardTypes 恒 5 型、新成员无编辑项（删除单项菜单）"
else
  bad "CG66-3 editCardTypes 漂移（新成员应只出删除此块）"
fi
# CG66-4 分类单点：isStructuralAtomic 定义式恒为
# !isText || cardMenuTypes 成员判定，全文件 cardMenuTypes.contains 恰两处消费（本谓词 + BlockRow.isCardType）。
# 沿革：拆分 B12 后 isStructuralAtomic 定义
# 随 BlockState 迁 MomentLibrary.swift，两
# 定义腿改指 $LIBRARY；contains 消费两处分
# 居两文件（谓词 $LIBRARY + BlockRow
# $SRC），计数改判两文件合计恒 2（同行算
# 术和式、基数不变）。
# 其后拆分 B13 后 BlockRow 消费点随编辑器
# 视图族迁 $EVIEW，计数改判三文件合计恒 2
# （同行算术和式、基数不变）。
if has 'var isStructuralAtomic: Bool' "$LIBRARY" \
   && has '!isText || EditorModel.cardMenuTypes.contains(type)' "$LIBRARY" \
   && [ "$(( $(grep -cF 'cardMenuTypes.contains' "$SRC") + $(grep -cF 'cardMenuTypes.contains' "$LIBRARY") + $(grep -cF 'cardMenuTypes.contains' "$EVIEW") ))" = 2 ]; then
  ok "CG66-4 结构原子分类单点（isStructuralAtomic）+ 成员集恰两处消费"
else
  bad "CG66-4 分类单点漂移（定义式/消费点数不符）"
fi
# CG66-5 退格守卫：mergeBlockBackward 段含自身守卫支 + prev 分类 + 专属 Diag。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
MB66=$(awk '/func mergeBlockBackward/,/func mergeBlockForward/' "$EMODEL")
if echo "$MB66" | grep -qF '} else if b.isStructuralAtomic {' \
   && echo "$MB66" | grep -qF 'prev.isText && !prev.isStructuralAtomic' \
   && echo "$MB66" | grep -qF 'EDIT merge backspace guarded self'; then
  ok "CG66-5 段首退格双向守卫（自身不并出 / 成员前驱落选中支）"
else
  bad "CG66-5 段首退格守卫缺件（mergeBlockBackward）"
fi
# CG66-6 前删守卫：mergeBlockForward 段含自身守卫支 + next 分类 + 专属 Diag。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
MF66=$(awk '/func mergeBlockForward/,/func mergeForwardFromKey/' "$EMODEL")
if echo "$MF66" | grep -qF 'if b.isStructuralAtomic {' \
   && echo "$MF66" | grep -qF 'next.isText && !next.isStructuralAtomic' \
   && echo "$MF66" | grep -qF 'EDIT merge fwd guarded self'; then
  ok "CG66-6 块末前向删除双向守卫（自身不吸收 / 成员后继落选中支）"
else
  bad "CG66-6 前向删除守卫缺件（mergeBlockForward）"
fi
# CG66-7 列表镜像：首项退格两支与末项前删一支同点分类。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
LB66=$(awk '/func mergeListItemBackward/,/func mergeListItemForward/' "$EMODEL")
LF66=$(awk '/func mergeListItemForward/,/func clearDragState/' "$EMODEL")
if echo "$LB66" | grep -qF '!blocks[li - 1].isStructuralAtomic' \
   && echo "$LB66" | grep -qF 'blocks[li - 1].isStructuralAtomic,' \
   && echo "$LF66" | grep -qF 'next.isText && !next.isStructuralAtomic'; then
  ok "CG66-7 列表项合并镜像三支同点分类（代码块邻接不被项合并溶解）"
else
  bad "CG66-7 列表镜像守卫缺件"
fi
# CG66-8 选中描边：F-08 描边段走 isStructuralAtomic、旧 !block.isText 直判清零于该段。
# 取段沿革：拆分 B13 后描边段随 BlockRow 迁
# MomentEditorView.swift，OL66 改指 $EVIEW。
OL66=$(awk '/原子块选中态描边/,/lineWidth: 2/' "$EVIEW")
if echo "$OL66" | grep -qF 'block.isStructuralAtomic' \
   && ! echo "$OL66" | grep -qF '!block.isText'; then
  ok "CG66-8 选中描边与守卫同点（代码块被选中同显描边）"
else
  bad "CG66-8 选中描边分类漂移"
fi
echo "[67] 桥场景库 M3b 写景四景（plan_bridge_m3.md §2.2，定案 impl_bridge_m3b_scenarios.md）"
# B67-1 注册与现形：四景步表分发全在位；快照
# 恢复景随工具批真接线——wiringMissing 标记
# 清零、可用性 arm_required 现形 + run 受理
# 武装拒绝两点齐全（wiring 通用机制保留在位
# 供未来未落景使用，本景不再命中）。
if has 'case "delete_restore_roundtrip"' "$BSCEN" \
   && has 'case "drag_semantic_reorder"' "$BSCEN" \
   && has 'case "create_transition"' "$BSCEN" \
   && has 'case "snapshot_restore_drill"' "$BSCEN" \
   && ! has 'wiringMissing: true' "$BSCEN" \
   && has 'return "arm_required"' "$BSCEN" \
   && has 'code: "arm_required"' "$BSCEN"; then
  ok "B67-1 M3b 四景注册（四景分发 + 快照景 arm 武装门现形/拒绝）"
else
  bad "B67-1 M3b 注册形态漂移"
fi
# B67-2 夹具链：建篇同路（create + 登记集）
# 与收尾清理链（softRemove + commitPending
# Deletion + 注销登记 + SCENARIO 打点）在位；
# journal fixture.ids 由 ctx 在 persist 同步。
if has 'UITestFixture.register' "$BSCEN" \
   && has 'SCENARIO fixture create' "$BSCEN" \
   && has 'SCENARIO fixture cleanup' "$BSCEN" \
   && has 'softRemove' "$BSCEN" \
   && has 'commitPendingDeletion' "$BSCEN" \
   && has 'run.fixtureIds = ctx.fixtureIds' "$BSCEN"; then
  ok "B67-2 夹具建篇/登记/收尾清理链 + journal 同步在位"
else
  bad "B67-2 夹具链缺失"
fi
# B67-3 删除恢复景：软删/恢复/永删内部同路 +
# 恢复前置（feat_recycle_bin 改判：旧「最近
# 待删比对」守卫随任意篇恢复落地改判为登记
# 在册前置断言；pendingDeletion?.id 在位腿
# 由连删景撤销腿与回收景非最近篇派生承接）
# + includePermanent 参数声明在位。
if has 'BridgeWriteTools.softDelete' "$BSCEN" \
   && has 'BridgeWriteTools.restoreDeleted' "$BSCEN" \
   && has 'BridgeWriteTools.deletePermanent' "$BSCEN" \
   && has 'pendingDeletion?.id' "$BSCEN" \
   && has 'key: "includePermanent"' "$BSCEN"; then
  ok "B67-3 删除恢复景（内部同路/恢复前置/永删段参数）"
else
  bad "B67-3 删除恢复景形态漂移"
fi
# B67-4 重排景：移块内部同路 + 导航通道重开/
# 关闭在位（块序证据走库镜像 id/type 序）。
if has 'BridgeWriteTools.moveBlock' "$BSCEN" \
   && has 'BridgeEditorTools.open' "$BSCEN" \
   && has 'requestClose' "$BSCEN"; then
  ok "B67-4 重排景（移块 + 导航重开腿）"
else
  bad "B67-4 重排景形态漂移"
fi
# B67-5 新建景：settle 解析复用单一解析器 +
# 基线护栏常量 + degraded 结论口径在位。
if has 'BridgeCreateSettleParser.parseLine' "$BSCEN" \
   && has 'settleMsGuard' "$BSCEN" \
   && has '"degraded"' "$BSCEN"; then
  ok "B67-5 新建景（settle 解析/护栏/degraded）"
else
  bad "B67-5 新建景形态漂移"
fi
# B67-6 高危声明：整场两段的景恰十条（删除恢
# 复 + 快照恢复 drill + 待删窗恢复回归景 +
# 已删态行恢复回归景 + M3c 运维三景 + 连删
# 压测景 + 附件回收景 + 回收页全环景；分发
# 器无参数条件两段，永删段在场内故整景从
# 严。基数改判沿革：snapshot_pending_
# window_restore 随 fix_snapshot_restore_
# domains 入册 2→3；snapshot_deleted_rows_
# restore 随 fix_snapshot_zip_domain 入册
# 同为全库恢复类高危 3→4；M3c 三景（布防/
# 运维命令签发/清缓存皆高危段）随 feat_
# bridge_m3c 入册 4→7；连删压测景 delete_
# burst_roundtrip（批量软删 + 直提真删段）
# 随 fix_consecutive_delete_crash 入册
# 7→8；附件回收景 attachment_gc_roundtrip
# （定删回收段）随 fix_orphan_attachment_
# gc 入册 8→9；回收页全环景 recycle_bin_
# roundtrip（软删 + 恢复 + 定删全环）随
# feat_recycle_bin 入册 9→10（0.9.81 合流
# 并集）；性能量测景 home_scroll_perf
# （大批量夹具播种 + 定删回收段）随
# fix_home_scroll_perf 入册 10→11）。
if [ "$(grep -c 'containsHighRisk: true' "$BSCEN")" = 11 ]; then
  ok "B67-6 高危声明恰十一景（场级两段从严口径）"
else
  bad "B67-6 高危声明漂移（=$(grep -c 'containsHighRisk: true' "$BSCEN")）"
fi
# B67-7 快照恢复景步表（工具批真接线，定案
# impl_bridge_backup_restore.md）：步表函数在
# 位 + 自取快照走 takeSnapshot 强制新取（非会
# 话复用）+ 恢复走 BridgeBackupTools 内部同
# 路（与工具本体单一实现）+ armRestore 参数
# 声明 + 恢复守卫结论键在位。
if has 'snapshotRestoreDrillSteps' "$BSCEN" \
   && has 'takeSnapshot(' "$BSCEN" \
   && has 'BridgeBackupTools' "$BSCEN" \
   && has 'key: "armRestore"' "$BSCEN" \
   && has '"restoreGuard"' "$BSCEN"; then
  ok "B67-7 快照恢复景步表（自取快照/内部同路恢复/武装参数/守卫）"
else
  bad "B67-7 快照恢复景步表缺失"
fi

echo "[68] 自检覆盖 U2/U3/U5（矩阵 plan_selftest_coverage.md §6.1/§6.2/§6.4，定案 impl_selftest_u2u3u5.md）"
# U68-1 U2 地基：BlockState face 通道五字段 +
# 三处回报点（行槽同值 / image 子视图 −1 /
# gallery 子视图 −1）。
# 沿革：拆分 B12 后五字段定义随 BlockState
# 迁 MomentLibrary.swift，两定义腿改指
# $LIBRARY；三回报点（行槽/图/gallery 写点）
# 在 $SRC 不动。
# 再沿革：拆分 B13 后三回报点随 BlockRow 迁
# MomentEditorView.swift，两腿改指 $EVIEW。
if has 'var faceMinX' "$LIBRARY" \
   && has 'var faceRadius: CGFloat = -2' "$LIBRARY" \
   && has 'block.faceMinX = block.frameMinX' "$EVIEW" \
   && [ "$(grep -c 'block.faceRadius = -1' "$EVIEW")" -ge 2 ]; then
  ok "U68-1 face 通道（字段 + 行槽/图/gallery 三回报点）"
else
  bad "U68-1 face 通道缺件"
fi
# U68-2 U2 斜杠 cap 通道：slashPanelMaxH 同点
# 回写 + 注册面两键。
# 沿革：拆分 B13 后回写点与注册面两键随
# EditorView 迁 MomentEditorView.swift，三
# 腿改指 $EVIEW（锁内容不变）。
if has 'slashPanelMaxH' "$EVIEW" \
   && has '"panelH"' "$EVIEW" \
   && has '"panelMaxH"' "$EVIEW"; then
  ok "U68-2 slashPanelMaxH 回写 + panelH/panelMaxH 两键"
else
  bad "U68-2 斜杠 cap 通道缺件"
fi
# U68-3 U2 探针六件：ids 齐全 + 落定两读 +
# surface_missing 码 + U1 壳文案清零。
if has '"card_alignment", "lift_gaps",' "$UITEST" \
   && has '"radius_derivation", "home_geometry",' "$UITEST" \
   && has 'code: "surface_missing"' "$UITEST" \
   && has 'enum UITestProbes' "$UITEST" \
   && ! grep -q 'probes are registered in U1' "$UITEST"; then
  ok "U68-3 探针六件落地（UITestProbes + 壳替换）"
else
  bad "U68-3 探针落地不全或 U1 壳残留"
fi
# U68-4 U3 单点化：DragPress 四入口抽取为方
# 法 + 锚点/行面共用接线 + editor.blockRow 面。
# 沿革：拆分 B13 后四入口与行面注册随
# BlockRow 迁 MomentEditorView.swift，五腿
# 改指 $EVIEW（锁内容不变）。
if has 'private func dragPickup()' "$EVIEW" \
   && has 'private func dragMove(_ dy: CGFloat)' "$EVIEW" \
   && has 'private func dragDrop()' "$EVIEW" \
   && has 'private func dragCancel()' "$EVIEW" \
   && has 'id: "editor.blockRow"' "$EVIEW"; then
  ok "U68-4 拖拽四入口单点化 + 行面接线"
else
  bad "U68-4 拖拽单点化缺件"
fi
# U68-5 U3 场景与证据上限：场景注册 + grades
# recognizer 恒 unknown 字面 + restore 步③ +
# drag_trace 收集单一来源与工具出货四方。
if has 'name: "drag_pickup_statemachine"' "$UITEST" \
   && has 'g["recognizer"] =' "$UITEST" \
   && has '"unknown (by construction)"' "$UITEST" \
   && has '驱动拾起态复位（U3 补实' "$UITEST" \
   && has 'BridgeDragTraceParser.collect' "$BSCEN" \
   && has 'metrics_drag_trace' "$BTOOLS" \
   && has 'metrics_drag_trace' "$RELAY"; then
  ok "U68-5 U3 场景/证据上限/restore③/工具出货"
else
  bad "U68-5 U3 落地缺件"
fi
# U68-6 U5 注册面十件：首页两面 + 设置六面 +
# 桥面 + 图片页面 + RowFrameStore 存储盒。
# 沿革：拆分 B3 后 image.view 注册随
# ImagePageView 迁 MomentImagePage.swift，
# 该腿改指 $IPAGE（余腿不变）。沿革：拆分
# B4 后 settings.diag 注册随 DiagView 迁
# $DIAGVIEW，该腿改指新文件。沿革：拆分
# B11 后 settings.view/settings.weather 两
# 注册随设置段迁 $SETVIEWS，两腿改指新文件。
if has 'id: "home.view"' "$HOMEF" \
   && has 'id: "home.row"' "$HOMEF" \
   && has 'final class RowFrameStore' "$HOMEF" \
   && has 'id: "settings.view"' "$SETVIEWS" \
   && has 'id: "settings.diag",' "$DIAGVIEW" \
   && has 'id: "settings.weather",' "$SETVIEWS" \
   && has 'id: "image.view"' "$IPAGE" \
   && has 'id: "settings.bridge"' "$BSET"; then
  ok "U68-6 U5 注册面（home/settings/bridge/image）"
else
  bad "U68-6 U5 注册面缺件"
fi
# U68-7 U5 场景五件注册 + home_geometry 探针
# 在 ids 内（P4 与 P1–P5 同表）。
if has 'name: "home_search_cycle"' "$UITEST" \
   && has 'name: "home_surface_roundtrip"' "$UITEST" \
   && has 'name: "home_list_actions"' "$UITEST" \
   && has 'name: "image_page_open"' "$UITEST" \
   && has 'name: "settings_surface_roundtrip"' "$UITEST"; then
  ok "U68-7 U5 场景五件注册齐全"
else
  bad "U68-7 U5 场景注册缺件"
fi
# U68-8 行盒高单点口径（fix_drag_pickup_quote_
# face 定案）：BlockState.height 全仓恰两写、
# 同出 BlockRow 行盒 GeometryReader（onAppear
# 的 geo.size.height + onChange 的 h），无
# isText 分流；UITextView 内容高只入 contentH
# 自守卫。旧双喂（文本块以内容高喂 height）
# 令含竖 padding 块型 face 与 row 逐值差
# padding 量（quote 实测 51 vs 31、差 20），
# drag_pickup_statemachine 步 2 两遍实证。景
# 侧 face_equals_row 仍以 block.height 为行
# 盒高对读——口径同源、景不改判。沿革：拆
# 分 B10 后 contentH 自守卫写点随 BlockText-
# View 迁 MomentEditorText.swift，该腿改指
# $ETEXT（锁内容不变；'block.height = h }'
# 负腿段内零命中、不扩）。拆分 B12 沿革：
# contentH 字段定义随 BlockState 迁
# MomentLibrary.swift，该腿改指 $LIBRARY。
# 拆分 B13 沿革：height 两写点随 BlockRow
# 迁 MomentEditorView.swift，两腿改指
# $EVIEW、'block.height = h }' 负腿同扩两
# 文件（锁内容不变）。
if [ "$(grep -c 'block.height =' "$EVIEW")" -eq 2 ] \
   && has 'block.height = geo.size.height' "$EVIEW" \
   && has 'var contentH: CGFloat = 0' "$LIBRARY" \
   && has 'async { block.contentH = h }' "$ETEXT" \
   && ! grep -q 'block.height = h }' "$SRC" "$EVIEW" \
   && has '- block.height) <= 0.5' "$UITEST"; then
  ok "U68-8 height 行盒单点（两写同源/contentH 分流/景对读口径）"
else
  bad "U68-8 height 双喂回潮或行盒单点漂移"
fi

echo "[69] 首页行注册面对账（fix_home_row_registry：注册/注销脱离 List 细胞生命周期、改呈现行集对账单点）"
# HR69-1 注册构造单点：home.row 条目全仓恰
# 一构造点（makeRowEntry）+ 对账存储盒在位；
# 旧锚点制两处行内注册已摘除（计数即证）。
if [ "$(grep -c 'id: "home.row"' "$HOMEF")" -eq 1 ] \
   && has 'func makeRowEntry(' "$HOMEF" \
   && has 'final class RowRegistryStore' "$HOMEF" \
   && has 'func syncRowRegistry()' "$HOMEF"; then
  ok "HR69-1 行注册构造/对账单点（锚点制摘除）"
else
  bad "HR69-1 行注册单点漂移或锚点制残留"
fi
# HR69-2 对账触发面：在位对账 + 签名变化对
# 账 + 离场全注销三触发齐全。
if has '.onAppear { syncRowRegistry() }' "$HOMEF" \
   && has '.onChange(of: rowSyncSignature)' "$HOMEF" \
   && has '.onDisappear { clearRowRegistry() }' "$HOMEF" \
   && has 'func clearRowRegistry()' "$HOMEF"; then
  ok "HR69-2 对账三触发（appear/change/disappear）"
else
  bad "HR69-2 对账触发面缺件"
fi
# HR69-3 注销连帧清：unregisterRow 单点内注
# 册摘除与帧清同笔（幽灵行带帧通道关闭）。
if has 'func unregisterRow(_ id: String)' "$HOMEF" \
   && has 'rowFrameStore.frames.id. = nil' "$HOMEF"; then
  ok "HR69-3 注销连帧清（unregisterRow 单点）"
else
  bad "HR69-3 注销未连帧清"
fi
# HR69-4 状态现查：条目状态/动作经 liveMemo
# 现查模型（注册时刻快照退役），调用点 ≥4
# （pin/delete/open + 状态四键共用漏斗）。
if has 'func liveMemo(_ id: String)' "$HOMEF" \
   && [ "$(grep -c 'liveMemo(id)' "$HOMEF")" -ge 4 ]; then
  ok "HR69-4 行面状态现查（liveMemo 漏斗）"
else
  bad "HR69-4 行面状态仍吃快照"
fi
# HR69-5 折叠派生同源：shownInSublist 定义 1
# + 消费 4（List 子列/网格子列/shownRows 两
# 子列）——渲染与注册的折叠集恒同源。
# 改判（fix_single_delete_crash）：折叠规则
# 本体收口派生核心 HomeRows.fold——shownIn-
# Sublist 只余定义 + 网格子列消费（=2）且体
# 内委托 fold；行集派生（cardRows/listRows）
# 在 MomentHomeRows.swift 内同消费 fold。
# 判据不弱化：规则全仓一份、三方同源由委托
# 形态 + 派生文件内消费双锁。
if has 'func shownInSublist(' "$HOMEF" && has 'HomeRows.fold(' "$HOMEF" && has 'static func fold(' "$HROWSF" \
   && [ "$(grep -c 'shownInSublist(' "$HOMEF")" -eq 2 ] \
   && [ "$(grep -c 'fold(' "$HROWSF")" -ge 2 ]; then
  ok "HR69-5 折叠派生单点（规则在派生核心 fold、网格与行集同消费）"
else
  bad "HR69-5 折叠派生分叉"
fi
# HR69-6 景侧两修：home_search_cycle 行断言
# 改等发布 poll；home_surface_roundtrip 首
# 步自密封（closeDest 收导航残留后断言）。
if has '等发布（fix_home_row_' "$UITEST" \
   && has '景自密封（fix_home_row_' "$UITEST"; then
  ok "HR69-6 景侧等发布 + 自密封"
else
  bad "HR69-6 景侧两修缺件"
fi
# HR69-7 @ViewBuilder 归属（0.9.65 组版修复）：
# builder 属性属 sublist（some View 多语句体靠
# 它组 ForEach）——批 5 插入 shownInSublist 时
# 属性留置挂到新函数头上，sublist 丢 builder
# 致 tree 首轮构建 opaque 推断失败（本机文本断
# 言无感、首次编译门抓出）。锁：sublist 签名紧
# 邻上一行 == @ViewBuilder，且 shownInSublist
# 签名上方 3 行内无 @ViewBuilder。
# 改判（fix_single_delete_crash）：sublist
# 随 List 行阵单点化退役，some View 多语句
# 构建者改 listRowView——锁改指 listRowView
# 签名紧邻上一行 == @ViewBuilder，余判据
# （shownInSublist 上方无 builder）不变。
SUBL_LINE=$(grep -n 'private func listRowView(' "$HOMEF" | head -1 | cut -d: -f1)
SHOWN_LINE=$(grep -n 'private func shownInSublist(' "$HOMEF" | head -1 | cut -d: -f1)
if [ -n "$SUBL_LINE" ] && [ -n "$SHOWN_LINE" ] \
   && [ "$(sed -n "$((SUBL_LINE-1))p" "$HOMEF" | grep -c '@ViewBuilder')" -eq 1 ] \
   && [ "$(sed -n "$((SHOWN_LINE-3)),$((SHOWN_LINE-1))p" "$HOMEF" | grep -c '@ViewBuilder')" -eq 0 ]; then
  ok "HR69-7 @ViewBuilder 归属 listRowView（纯数据函数不挂）"
else
  bad "HR69-7 @ViewBuilder 归属漂移"
fi

echo "[70] 图片页点按路由与命中形（fix_image_tap_regression：批 3 换承载切断图块点按——AnimImageView 被动承载不提供命中体、图块行级手势无 contentShape 声明命中域，点按恒不达；其余四面或有 contentShape 或有 GeometryReader 满框故独存）"
# TP70-1 路由单点普查（点名集版，补丁债偿
# 还批三改判，audit_patch_debt C-11）：调用
# 按所属 struct 与上文锚归名——{定义，
# BlockRow 图块， GalleryBlockView 瓦，
# AttachmentBlockView 整幅（singleImage
# 面）, AttachmentBlockView 文件行
# （attIsImage 分发）, ImgTextBlockView
# openImagePage 转调} 恒等；imageTarget
# 直拼单点且位于定义体内。旧式三计数（定
# 义 1/调用 6/直拼 1）同数异点不可辨，改
# 判后任一入口摘除/新增/绕行皆点名红（负
# 对照见 repay_patch_debt_3.md）。
# 沿革（fix_image_area_tap_matrix 改判）：
# 四面入口收口 MomentImageFace.swift 的
# EditorModel 扩展（tapImageBlockFace /
# tapImgTextFace / tapGalleryTileFace /
# tapAttachmentFace 各一调），主文件只剩定
# 义与文件行分发——普查改跨文件点名集恒
# 等：主文件 {def, AttachmentBlockView.
# filerow} + 新文件四入口各 1；直拼单点检
# 查不变。任一入口摘除/新增/绕行皆点名红
# 的意图不变。
# 沿革（拆分 B9）：文件行分发随 Attachment-
# BlockView 迁 MomentBlockViews.swift，普
# 查行集改 $SRC 行 + $BVIEWS 行拼接（$SRC
# 在前、定义与直拼单点的行序口径不变），
# 点名集期望不变。
# 沿革（拆分 B14）：presentImagePage 定义
# 与 ImageTarget 构造点随 EditorModel 迁
# MomentEditorModel.swift，普查行集扩
# +$EMODEL 拼接（点名集期望不变；段内无
# presentImagePage 调用点、归属口径不变）。
TP70OUT=$(python3 - "$SRC" "$FACE" "$BVIEWS" "$EMODEL" <<'PYEOF'
import re, sys
from collections import Counter
SRC = open(sys.argv[1], encoding="utf-8").read().splitlines() \
    + open(sys.argv[3], encoding="utf-8").read().splitlines() \
    + open(sys.argv[4], encoding="utf-8").read().splitlines()
sites = Counter()
cur = None
def_line = None
for i, l in enumerate(SRC):
    m = re.match(r"(?:private\s+)?struct\s+(\w+)", l)
    if m:
        cur = m.group(1)
    if l.strip().startswith("//"):
        continue
    if "func presentImagePage(" in l:
        sites["def"] += 1
        def_line = i
    elif "presentImagePage(" in l:
        above = "\n".join(SRC[max(0, i - 12):i])
        if cur == "AttachmentBlockView" \
                and "attIsImage(" in above:
            sites["AttachmentBlockView.filerow"] += 1
        elif cur:
            sites[cur] += 1
        else:
            sites[f"UNNAMED@{i + 1}"] += 1
want = Counter({"def": 1,
                "AttachmentBlockView.filerow": 1})
FACE = open(sys.argv[2], encoding="utf-8").read().splitlines()
fsites = Counter()
curf = None
for l in FACE:
    m = re.search(r"func (tap\w+Face)\(", l)
    if m:
        curf = m.group(1)
    if l.strip().startswith("//"):
        continue
    if "presentImagePage(" in l:
        fsites[curf or "UNNAMED"] += 1
fwant = Counter({"tapImageBlockFace": 1,
                 "tapImgTextFace": 1,
                 "tapGalleryTileFace": 1,
                 "tapAttachmentFace": 1})
cons = [i for i, l in enumerate(SRC)
        if "imageTarget = ImageTarget(" in l
        and not l.strip().startswith("//")]
bad = []
if sites != want:
    bad.append(f"sites {dict(sites)}")
if fsites != fwant:
    bad.append(f"face sites {dict(fsites)}")
if len(cons) != 1 or def_line is None \
        or not (def_line <= cons[0] <= def_line + 8):
    bad.append(f"construction {cons} def@{def_line}")
for x in bad:
    print("TP70-1:", x)
sys.exit(1 if bad else 0)
PYEOF
)
TP70CODE=$?
[ -n "$TP70OUT" ] && echo "$TP70OUT" | sed 's/^/  /'
if [ "$TP70CODE" = 0 ]; then
  ok "TP70-1 图片页路由单点点名集恒等（定义 + 文件行 + 图面四入口跨文件 + 直拼单点本体）"
else
  bad "TP70-1 路由单点漂移（见上 TP70-1 行）"
fi
# TP70-2 命中形：ImageBlockView 段内 AnimImage-
# View 链 contentShape(Rectangle()) 恰 1（图面
# 命中域声明本体）；承载被动不变量同锁——
# AnimImageView makeUIView 恒 isUserInteraction
# Enabled = false（其被动性正是命中形必须由容
# 器面声明的机制前提，翻转它会改拾起仲裁面）。
# 沿革（fix_image_area_tap_matrix 改判）：命
# 中形声明随点按一并收口面根 imageFaceHit
# 单点（四态共用、声明位于居中帧之前——成
# 图态命中域 = 图幅的旧声明位语义由修饰器
# 链序保持）；段内旧 contentShape 与行级
# onTapGesture 双处接线退役。本条改锁：段
# 内 imageFaceHit(Rectangle()) 恰 1、
# contentShape( 与 .onTapGesture 恒 0、承
# 载被动不变量不变；全图面口径由 [85]
# TM85 普查。
# TPSEG_IMG 取段沿革：拆分 B16 后 Image-
# BlockView 随段 8 迁 $IMGV，改指（锚不变）。
TPSEG_IMG=$(sed -n '/^struct ImageBlockView/,/^struct [A-Z]/p' "$IMGV")
# 拆分 B6 沿革：TPSEG_ANIM 取段源随
# AnimImageView 迁 $MDEC 改指（段界锚不变）。
TPSEG_ANIM=$(sed -n '/^struct AnimImageView/,/^final class/p' "$MDEC")
if [ "$(printf '%s' "$TPSEG_IMG" | grep -c 'imageFaceHit(Rectangle())')" = 1 ] \
   && [ "$(printf '%s' "$TPSEG_IMG" | grep -c 'contentShape(')" = 0 ] \
   && [ "$(printf '%s' "$TPSEG_IMG" | grep -cE '\.onTapGesture ?\{|\.onTapGesture\(')" = 0 ] \
   && printf '%s' "$TPSEG_ANIM" | grep -q 'isUserInteractionEnabled = false'; then
  ok "TP70-2 图块命中形（面根 imageFaceHit 恰 1 + 段内自带命中/手势 0 + 承载被动不变量）"
else
  bad "TP70-2 命中形漂移（faceHit=$(printf '%s' "$TPSEG_IMG" | grep -c 'imageFaceHit(Rectangle())') shape=$(printf '%s' "$TPSEG_IMG" | grep -c 'contentShape(') tap=$(printf '%s' "$TPSEG_IMG" | grep -cE '\.onTapGesture ?\{|\.onTapGesture\(') passive=$(printf '%s' "$TPSEG_ANIM" | grep -c 'isUserInteractionEnabled = false')）"
fi
# TP70-3 不可开集负空间：music/link 卡、MD 图、
# 视频三段内 presentImagePage/imageTarget 恒 0
# （防误开回归锁——2026-11-24 附件误入前科与
# 定案可开范围的负半）。
TPNEG=0
# 卡腿沿革：拆分 B9 后 CardBlockView 随块视
# 图余族迁 MomentBlockViews.swift，改自
# $BVIEWS 取段（锁内容不变：三段路由符号合
# 计恒 0）。
for seg in CardBlockView; do
  TPSEG=$(sed -n "/^struct $seg/,/^struct [A-Z]/p" "$BVIEWS")
  TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
done
# MD 图腿沿革：拆分 B8 后 MdImageView 随 Md
# 族迁 MomentMdViews.swift，改自 $MDVIEWS
# 取段（锁内容不变：三段路由符号合计恒 0）。
TPSEG=$(sed -n "/^struct MdImageView/,/^struct [A-Z]/p" "$MDVIEWS")
TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
# 视频腿沿革：拆分 B3 后 VideoBlockView 迁
# MomentVideoViews.swift，改自 $VIDEO 取段
# （锁内容不变：三段路由符号合计恒 0）。
TPSEG=$(sed -n "/^struct VideoBlockView/,/^struct [A-Z]/p" "$VIDEO")
TPNEG=$((TPNEG + $(printf '%s' "$TPSEG" | grep -c 'presentImagePage\|imageTarget')))
if [ "$TPNEG" = 0 ]; then
  ok "TP70-3 不可开集无路由（卡/MD 图/视频三段路由符号 0）"
else
  bad "TP70-3 不可开集出现路由（合计 $TPNEG）"
fi
# TP70-4 场景同路：UITest 内直拼 imageTarget
# 恒 0、presentImagePage 调用 ≥2（gallery 腿 +
# cards 景 openLeg）；新景与新夹具在册。
if [ "$(grep -c 'imageTarget = ImageTarget(' "$UITEST")" = 0 ] \
   && [ "$(grep -c 'presentImagePage(' "$UITEST")" -ge 2 ] \
   && has 'name: "image_page_open_cards"' "$UITEST" \
   && has 'case mediaOpen' "$UITEST" \
   && has 'enum UITestScenarioImageCards' "$UITEST"; then
  ok "TP70-4 场景同路（直拼 0 + 单点调用 + cards 景/夹具在册）"
else
  bad "TP70-4 场景同路漂移（direct=$(grep -c 'imageTarget = ImageTarget(' "$UITEST") calls=$(grep -c 'presentImagePage(' "$UITEST")）"
fi
# TP70-5 矩阵登记：IMG-01 行含新景名（入口覆
# 盖表与运行腿口径以矩阵为单一出处）。
if has 'image_page_open_cards' "$MATRIX"; then
  ok "TP70-5 矩阵 IMG-01 已登记 cards 景"
else
  bad "TP70-5 矩阵 IMG-01 未登记 cards 景"
fi

echo "[71] 补丁债偿还批一·事件面（audit_patch_debt §九.1：A-5 入树等待收口 / A-1 落焦认领入窗单点 / A-7 菜单预建改挂落定事件 / A-4 在席等待事件驱动）"
# PD71-1 入树等待机制单点（A-5）：共享工具本
# 体在位——CADisplayLink 逐帧复查 + wait/
# cancel 双口 + tick 裁决单点。期望来自总册
# 处置口径（机制形态），非被测代码自述。
if has 'final class ViewTreeWait' "$TREEWAIT" \
   && has 'CADisplayLink' "$TREEWAIT" \
   && has 'func wait(' "$TREEWAIT" \
   && has 'func cancel(' "$TREEWAIT" \
   && [ "$(grep -c '@objc private func tick' "$TREEWAIT")" = 1 ]; then
  ok "PD71-1 入树等待单点（DisplayLink 逐帧复查 + wait/cancel + tick 恰 1）"
else
  bad "PD71-1 入树等待单点缺失或形态漂移"
fi
# PD71-2 三处手写定时重试零残留（A-5）：转场
# 宿主 attachRetries、拖拽锚点 asyncRetried、
# 首页滚动探针 retries 计数器全删——任一回潮
# 即「参数同实现异」的三写复辟。
if [ "$(grep -c 'attachRetries' "$TRANS")" = 0 ] \
   && [ "$(grep -c 'asyncRetried' "$DRAG")" = 0 ] \
   && [ "$(grep -c 'retries' "$SRC")" = 0 ]; then
  ok "PD71-2 手写重试零残留（attachRetries/asyncRetried/retries 全 0）"
else
  bad "PD71-2 手写重试回潮（TRANS=$(grep -c 'attachRetries' "$TRANS") DRAG=$(grep -c 'asyncRetried' "$DRAG") SRC=$(grep -c 'retries' "$SRC")）"
fi
# PD71-3 三消费点各恰一处经共享工具等待
# （A-5）：转场宿主/首页探针/拖拽锚点各 1 处
# wait；探针与锚点各有 cancel 收口（离窗/达
# 成注销），等待不悬挂。
if [ "$(grep -c 'ViewTreeWait.shared.wait' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.wait' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.wait' "$DRAG")" = 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.cancel' "$HOMEF")" -ge 1 ] \
   && [ "$(grep -c 'ViewTreeWait.shared.cancel' "$DRAG")" -ge 1 ]; then
  ok "PD71-3 三消费点收口（wait 各 1 + 探针/锚点 cancel 在位）"
else
  bad "PD71-3 消费点收口漂移（TRANS=$(grep -c 'ViewTreeWait.shared.wait' "$TRANS") SRC=$(grep -c 'ViewTreeWait.shared.wait' "$SRC") DRAG=$(grep -c 'ViewTreeWait.shared.wait' "$DRAG")）"
fi
# PD71-4 构建接线（A-5）：新文件全遍登记
# （29 遍次级输入 + 自有 primary 遍 = 30）+
# treewait.o 恰 2（自有遍 -o + 主链接行）。
# 沿革：补丁债偿还批二增 blockkind primary
# 遍后全文件遍数各 +1、本条基数随之 31
# （repay_patch_debt_2）；其后状态栏原生适应批增三文件 primary 遍，
# 0.9.67 合并实测至 34（release_0.9.67 沿革）；其后 fix_image_area_
# tap_matrix 增 imageface primary 遍至 35（本批沿革）。
if [ "$(grep -c 'MomentTreeWait.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'treewait.o' "$SH")" = 2 ]; then
  ok "PD71-4 入树等待构建接线（69 遍 + treewait.o ×2）"
else
  bad "PD71-4 构建接线漂移（TreeWait=$(grep -c 'MomentTreeWait.swift' "$SH") o=$(grep -c 'treewait.o' "$SH")）"
fi
# PD71-5 开门恰一次（A-1）：转场宿主内 open-
# FocusGate() 调用恒 1（转场 completion 单点）；
# transitionCompleted 段内 0.2s 定时重开零残
# 留——重开门回潮即「定时近似兜底」复辟。
TCSEG=$(awk '/private func transitionCompleted/,/private func observeImage/' "$TRANS")
if [ "$(grep -c 'openFocusGate()' "$TRANS")" = 1 ] \
   && [ "$(printf '%s' "$TCSEG" | grep -c '+ 0.2')" = 0 ]; then
  ok "PD71-5 开门恰一次（completion 单点 + 0.2s 重开零残留）"
else
  bad "PD71-5 开门单点漂移（calls=$(grep -c 'openFocusGate()' "$TRANS") seg02=$(printf '%s' "$TCSEG" | grep -c '+ 0.2')）"
fi
# PD71-6 认领入窗单点（A-1）：EditorTextView
# 段内 didMoveToWindow 覆写 + 回调发出在位；
# 认领尝试单点 attemptInitialClaim 定义恰 1、
# 入窗接线 installWindowClaim 定义+两挂点恰 3。
# 沿革：拆分 B10 后整段随编辑器文本族迁
# MomentEditorText.swift，取段与两计数改指
# $ETEXT（锁内容不变）。
ETSEG=$(sed -n '/^final class EditorTextView/,/^struct BlockTextView/p' "$ETEXT")
if printf '%s' "$ETSEG" | grep -q 'override func didMoveToWindow' \
   && printf '%s' "$ETSEG" | grep -q 'onDidMoveToWindow?()' \
   && [ "$(grep -c 'func attemptInitialClaim' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'installWindowClaim(' "$ETEXT")" = 3 ]; then
  ok "PD71-6 认领入窗单点（didMoveToWindow 覆写 + 尝试单点 + 接线恰 3）"
else
  bad "PD71-6 认领入窗单点缺失（claim=$(grep -c 'func attemptInitialClaim' "$ETEXT") wire=$(grep -c 'installWindowClaim(' "$ETEXT")）"
fi
# PD71-7 预建常数零残留（A-7）：SRC 内
# now() + 0.6 恒 1——唯一存留是 scheduleSave
# 0.6s 防抖（设计内语义，§七排除登记）；菜
# 单预建的 0.6s 经验常数回潮即计数变 2 判红。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'now() + 0.6' "$EMODEL")" = 1 ]; then
  ok "PD71-7 预建 0.6s 常数零残留（now()+0.6 恒 1 = 保存防抖）"
else
  bad "PD71-7 预建常数回潮（now()+0.6=$(grep -c 'now() + 0.6' "$EMODEL")，期望 1）"
fi
# PD71-8 落定发布接线（A-7）：模型 settleTick
# 发布面在位、宿主落定单点调用恰 1、编辑页
# 双消费在位（onChange 落定建 + onAppear 已
# 落定即建）。
# 沿革：拆分 B13 后双消费随 EditorView 迁
# MomentEditorView.swift，两腿改指 $EVIEW。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has '@Published var settleTick' "$EMODEL" \
   && has 'func noteTransitionSettled' "$EMODEL" \
   && [ "$(grep -c 'noteTransitionSettled()' "$TRANS")" = 1 ] \
   && has 'onChange(of: editor.settleTick)' "$EVIEW" \
   && has 'editor.settleTick > 0' "$EVIEW"; then
  ok "PD71-8 落定发布接线（模型发布 + 宿主恰 1 + 编辑页双消费）"
else
  bad "PD71-8 落定发布接线缺失（host=$(grep -c 'noteTransitionSettled()' "$TRANS")）"
fi
# PD71-9 在席等待事件驱动（A-4）：100ms 递归
# 轮询零残留（deadline - 0.1 全删）；等待者
# 机制在位——注册表 addSeatWaiter 定义恰 1、
# 通道 awaitSeat 骨架定义恰 1 且经其注册恰 1。
if [ "$(grep -c 'deadline - 0.1' "$TRANS")" = 0 ] \
   && [ "$(grep -c 'func addSeatWaiter' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'seat.addSeatWaiter' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'func awaitSeat' "$TRANS")" = 1 ]; then
  ok "PD71-9 在席等待事件驱动（轮询零残留 + 等待者/骨架各恰 1）"
else
  bad "PD71-9 在席等待形态漂移（poll=$(grep -c 'deadline - 0.1' "$TRANS") add=$(grep -c 'func addSeatWaiter' "$TRANS") await=$(grep -c 'func awaitSeat' "$TRANS")）"
fi
# PD71-10 变更发布单点（A-4）：钩子发出恒一
# 处（onSeatChange?(seated)），发布点定义 +
# seat/unseat 两调用合计恰 3——变更通知多点
# 发出或发布点被绕过即红（与 F30-16 改判同
# 锁双面）。
if [ "$(grep -cF 'onSeatChange?(seated)' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'publishSeatChange' "$TRANS")" = 3 ]; then
  ok "PD71-10 变更发布单点（钩子发出恰 1 + 发布点合计恰 3）"
else
  bad "PD71-10 变更发布单点漂移（hook=$(grep -cF 'onSeatChange?(seated)' "$TRANS") pub=$(grep -c 'publishSeatChange' "$TRANS")）"
fi

echo "[72] 补丁债偿还批二·分类单点（audit_patch_debt §九.2：A-3 块型分类表收口 / A-2 卡片面型派生收口）"
# PD72-1 分类表派生集合恒等（A-3）：Moment
# BlockKind.swift 与内嵌断言体一起以宿主
# swiftc 编译运行——三派生集（文末尾随/预
# 览尾随后继/普查已知）逐集与登记集恒等
# （登记集独立于被测代码写在本断言内）、
# 行数与宇宙恒等、类型无重复、关键分叉成
# 员（todo 只入文末集、embedCard 与 divider
# 只入后继集、video 两集皆不入）逐点验。
# 表内任一成员漂移即红（期望来自被测代码
# 之外）。沿革：文末集登记集原为收口前字
# 面表有效成员（与 Web 有 +video +divider
# −todo 三成员出入）；2026-11-29 用户拍板
# 统一改判为与 Web TRAIL_END_ATOMIC 恒等
# （fix_trailing_atomic_weather_archive），
# 两端互比由 verify_rustweb §34 同锁。
PD72D=$(mktemp -d)
cat > "$PD72D/main.swift" <<'KINDEOF'
// 块型分类表派生集合表驱动（verify [72] PD72-1）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

let wantTrailEnd: Set<String> = ["image", "gallery",
    "musicCard", "link-card", "attachment", "imgTextCard",
    "imageTextRow", "todo"]
let wantTrailAfter: Set<String> = ["image", "gallery",
    "imgTextCard", "imageTextRow", "attachment", "link-card",
    "musicCard", "embedCard", "divider"]
let wantUniverse: Set<String> = ["paragraph", "heading",
    "todo", "quote", "callout", "codeBlock", "bulleted-list",
    "numbered-list", "image", "gallery", "video", "musicCard",
    "link-card", "attachment", "imgTextCard", "imageTextRow",
    "divider", "embedCard"]

check(BlockKind.trailEndAtomic == wantTrailEnd, "trailEnd set")
check(BlockKind.trailAfterAtomic == wantTrailAfter,
      "trailAfter set")
check(BlockKind.allTypes == wantUniverse, "universe set")
check(BlockKind.censusKnown == BlockKind.allTypes,
      "census == universe")
check(BlockKind.rows.count == wantUniverse.count, "row count")
check(Set(BlockKind.rows.map(\.type)).count
      == BlockKind.rows.count, "row types unique")
check(!BlockKind.isTrailEndAtomic("video"),
      "video not trailEnd")
check(!BlockKind.isTrailEndAtomic("embedCard"),
      "embedCard not trailEnd")
check(BlockKind.isTrailEndAtomic("todo"), "todo trailEnd")
check(!BlockKind.isTrailEndAtomic("divider"),
      "divider not trailEnd")
check(BlockKind.trailAfterAtomic.contains("embedCard"),
      "embedCard trailAfter")
check(!BlockKind.trailAfterAtomic.contains("video"),
      "video not trailAfter")

if failures == 0 {
    print("KIND_SETS_PASS")
} else {
    print("KIND_SETS_FAIL \(failures)")
    exit(1)
}
KINDEOF
SWIFTC72=""
for c72 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c72" ] && [ -x "$c72" ]; then
    SWIFTC72="$c72"; break
  fi
done
if [ -n "$SWIFTC72" ] \
   && "$SWIFTC72" -O -o "$PD72D/kind_test" \
        "$KIND" "$PD72D/main.swift" 2>"$PD72D/err.log" \
   && [ "$("$PD72D/kind_test" 2>/dev/null)" = "KIND_SETS_PASS" ]; then
  ok "PD72-1 分类表派生集合恒等（文末/后继/普查三集 + 分叉成员逐点）"
else
  bad "PD72-1 分类表派生集合漂移（swiftc=$SWIFTC72，详见编译/运行输出）"
  sed 's/^/    PD72-1: /' "$PD72D/err.log" | head -5
  "$PD72D/kind_test" 2>/dev/null | sed 's/^/    PD72-1: /' | head -5
fi
rm -rf "$PD72D"
# PD72-2 三处字面表零残留 + 消费收口（A-3）：
# 旧 isAtomicType 定义与两局部表（atomicNext
# /censusKnown）全删；三消费点（文末尾随、
# 普查 atomic/unknown、MD 尾随物化）各经
# BlockKind 派生集。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if [ "$(grep -c 'isAtomicType' "$SRC")" = 0 ] \
   && [ "$(grep -c 'atomicNext' "$SRC")" = 0 ] \
   && [ "$(grep -c 'let censusKnown' "$SRC")" = 0 ] \
   && has 'BlockKind.isTrailEndAtomic(last.type)' "$EMODEL" \
   && has 'BlockKind.censusKnown.contains' "$EMODEL" \
   && has 'BlockKind.trailAfterAtomic' "$EMODEL"; then
  ok "PD72-2 三表零残留 + 三消费点经分类表派生"
else
  bad "PD72-2 字面表残留或消费未收口（isAtomic=$(grep -c 'isAtomicType' "$SRC") atomicNext=$(grep -c 'atomicNext' "$SRC") census=$(grep -c 'let censusKnown' "$SRC")）"
fi
# PD72-3 分类表构建接线（A-3）：新文件全遍
# 登记（30 遍次级输入 + 自有 primary 遍 =
# 31）+ blockkind.o 恰 2（自有遍 -o + 主链
# 接行）。其后状态栏原生适应批增三文件
# primary 遍，0.9.67 合并实测至 34（release_
# 0.9.67 沿革）；其后 fix_image_area_tap_
# matrix 增 imageface primary 遍至 35（本批
# 沿革）。
if [ "$(grep -c 'MomentBlockKind.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'blockkind.o' "$SH")" = 2 ]; then
  ok "PD72-3 分类表构建接线（69 遍 + blockkind.o ×2）"
else
  bad "PD72-3 构建接线漂移（Kind=$(grep -c 'MomentBlockKind.swift' "$SH") o=$(grep -c 'blockkind.o' "$SH")）"
fi
# PD72-4 面型派生表驱动（A-2）：MomentBlock
# Kind.swift 与内嵌断言体一起以宿主 swiftc
# 编译运行——全输入格口逐格与登记面型恒等
# （登记面型 = 收口前呈现有效序的逐支真值、
# 独立于被测代码写在本断言内）：行分发序
# （input 先于 fileId）、音乐尾支落空态胶囊
# （旧拾起派生误判无面、偿还批二坐实并对
# 齐）、链接卡 input 字面不入胶囊、附件单
# 图/多文件/零文件三态、十面型半径令牌。
# 派生序任一漂移即红。
PD72F=$(mktemp -d)
cat > "$PD72F/main.swift" <<'FACEEOF'
// 卡片面型派生表驱动（verify [72] PD72-4）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

func face(_ type: String, _ status: String = "",
          _ url: String = "", _ title: String = "",
          _ fid: Bool = false, _ img: Bool = false,
          _ count: Int = 0) -> CardFace {
    CardFace.derive(CardFaceInput(
        type: type, status: status, url: url,
        title: title, hasFileId: fid,
        nodeImage: img, fileCount: count))
}

// 音乐卡：行分发序（input 先于 fileId）
check(face("musicCard", "input", "u", "t", true)
      == .inputPill, "music input beats fileId")
check(face("musicCard", "input") == .inputPill,
      "music input")
check(face("musicCard", "", "", "", true, true, 1)
      == .fileRow, "music fileId not singleImage")
check(face("musicCard", "loading", "", "", true)
      == .fileRow, "music loading with fileId")
check(face("musicCard", "loading") == .skeleton,
      "music loading")
check(face("musicCard", "error", "u") == .errorCard,
      "music error with url")
check(face("musicCard", "error") == .emptyPill,
      "music error empty url to emptyPill")
check(face("musicCard", "ready", "u", "t")
      == .readyCard, "music ready")
check(face("musicCard", "", "u", "t") == .readyCard,
      "music title beats url")
check(face("musicCard", "", "u") == .urlPill,
      "music url pill")
check(face("musicCard") == .emptyPill, "music empty tail")
// 链接卡
check(face("link-card", "", "", "", true) == .fileRow,
      "link fileId")
check(face("link-card", "", "u", "t") == .readyCard,
      "link ready")
check(face("link-card", "", "u") == .errCard, "link err")
check(face("link-card") == .errCard, "link empty err")
check(face("link-card", "input") == .errCard,
      "link input status ignored")
// 附件
check(face("attachment", "", "", "", false, true, 1)
      == .singleImage, "att single image")
check(face("attachment", "", "", "", false, true, 2)
      == .fileRow, "att image multi fileRow")
check(face("attachment", "", "", "", false, false, 1)
      == .fileRow, "att one file")
check(face("attachment", "", "", "", false, true, 0)
      == .plainNote, "att image zero plainNote")
check(face("attachment") == .plainNote, "att empty")
// 半径令牌十面型
check(CardFace.inputPill.radiusToken == .pill,
      "token inputPill")
check(CardFace.urlPill.radiusToken == .pill,
      "token urlPill")
check(CardFace.emptyPill.radiusToken == .pill,
      "token emptyPill")
check(CardFace.skeleton.radiusToken == .cardL,
      "token skeleton")
check(CardFace.errorCard.radiusToken == .cardL,
      "token errorCard")
check(CardFace.readyCard.radiusToken == .cardL,
      "token readyCard")
check(CardFace.errCard.radiusToken == .cardL,
      "token errCard")
check(CardFace.singleImage.radiusToken == .cardL,
      "token singleImage")
check(CardFace.fileRow.radiusToken == .attachmentFile,
      "token fileRow")
check(CardFace.plainNote.radiusToken
      == .attachmentFile, "token plainNote")

if failures == 0 {
    print("CARD_FACE_PASS")
} else {
    print("CARD_FACE_FAIL \(failures)")
    exit(1)
}
FACEEOF
if [ -n "$SWIFTC72" ] \
   && "$SWIFTC72" -O -o "$PD72F/face_test" \
        "$KIND" "$PD72F/main.swift" 2>"$PD72F/err.log" \
   && [ "$("$PD72F/face_test" 2>/dev/null)" = "CARD_FACE_PASS" ]; then
  ok "PD72-4 面型派生表驱动全过（分发序/尾支/附件三态/半径令牌）"
else
  bad "PD72-4 面型派生表驱动失败（swiftc=$SWIFTC72，详见编译/运行输出）"
  sed 's/^/    PD72-4: /' "$PD72F/err.log" | head -5
  "$PD72F/face_test" 2>/dev/null | sed 's/^/    PD72-4: /' | head -5
fi
rm -rf "$PD72F"
# PD72-5 面型共消费锁（A-2）：呈现分发、两呈
# 现本体、拾起面四方同消费 block.cardFace；
# 适配定义恰 1；旧单图私有判别零残留。
# （取段沿革：拆分 B9 后 CardBlockView 与
# AttachmentBlockView 随块视图余族迁
# MomentBlockViews.swift，CB72/AB72 改指
# $BVIEWS，两锚同文件、段内容不变。）
CB72=$(awk '/^struct CardBlockView/,/^final class ShareState/' "$BVIEWS")
AB72=$(awk '/^struct AttachmentBlockView/,/^struct ImgTextBlockView/' "$BVIEWS")
# 沿革：拆分 B12 后 cardFace 适配定义随
# BlockState 迁 MomentLibrary.swift，该计
# 数腿改指 $LIBRARY（恰 1 不变）；旧判别零
# 残留腿扩至两文件同查（段内现恒零）。
# 再沿革：拆分 B13 后呈现分发两腿随
# BlockRow 迁 MomentEditorView.swift，改指
# $EVIEW（锁内容不变）。
if has 'block.cardFace == .inputPill' "$EVIEW" \
   && echo "$CB72" | grep -q 'switch block.cardFace' \
   && echo "$AB72" | grep -q 'block.cardFace == .singleImage' \
   && has 'case "musicCard", "link-card", "attachment":' "$EVIEW" \
   && [ "$(grep -c 'var cardFace: CardFace' "$LIBRARY")" = 1 ] \
   && [ "$(( $(grep -c 'isImageAttachment' "$SRC") + $(grep -c 'isImageAttachment' "$LIBRARY") ))" = 0 ]; then
  ok "PD72-5 面型四方共消费（分发/卡本体/附件本体/拾起面 + 适配恰 1）"
else
  bad "PD72-5 面型共消费漂移（adapter=$(grep -c 'var cardFace: CardFace' "$LIBRARY") attJudge=$(grep -c 'isImageAttachment' "$SRC")）"
fi

echo "[73] 断言棘轮（补丁债偿还批三，audit_patch_debt §九.3：弱断言存量上限——棘轮只进不退）"
# PD73-1 弱断言存量棘轮：对本脚本 [73] 组之
# 前的全部断言行按形态独立分类计数，精确计
# 数（CNT）与在位（PRES）各设上限。分类口
# 径（与总册 §四 C 类定义同源、逐行计点）：
#   CNT   行内含 $(grep -c… 或 $(grep -o…
#         |wc -l) 命令替换且同行与数字字面
#         量相等比较（= N / ="N" / -eq N）；
#         或计数捕获入变量的 VAR=$(grep -c
#         …) 行（比较在别行、计 1 点）。
#   FLOOR 同上但比较为 -ge（门槛语义非精确
#         基数），只登记不设帽。
#   PRES  行内含 grep -q / grep -qE / has /
#         hasE 的在位判定行。
# 判定顺序 CNT > FLOOR > 变量捕获 > PRES，
# 首命中定类（一行至多计一类）。
# 整行注释不计；[73] 组本体不计（分类器截
# 断于本组标题行）。上限沿革：2026-11-28 批
# 三落锁 CNT 400 / PRES 1401（批三改前同口
# 径实测 422 / 1401；本批 C-6/C-7/C-8/C-11
# 升级净降 CNT 22、PRES 不变——在位是合法
# 形态、只防总量回涨）。纪律：上限只许随
# 「存量实降」下调；新增弱断言即红，须先升
# 级等量旧弱断言腾位；上调上限须偿还报告改
# 判 + 用户裁。负对照（回加一条精确计数断
# 言恰红）见 repay_patch_debt_3.md。
# 沿革二：2026-11-28 偿还批四（C-1 续/续二）
# 将 [13]/[19] 六处计数/在位升级为点名/派生普
# 查（R13-2 / R13-4 / R13-13 / R19-3 / R19-13
# / R19-15），同口径实测存量 CNT 400→394、
# PRES 1401→1388，帽同步下调至 394 / 1388；
# 本批其余新断言（R13-16..19 / B16-24 /
# B27-10..11 / B25-11）全为派生普查形态、零
# 弱形态增量（逐行分类实测）。
# 沿革三：2026-11-28 0.9.67 合并账（并行线
# 带入增量、逐行分类同口径实测，归因见
# release_0.9.67.md）：CNT 394→406——状态栏
# 线 [53] SB-11..16 机制普查净 +12（新增计
# 数形态 16、SB-1/2 改判摘除 4），各组计数
# 锁改值（31/33→34）为同行改字净 0；PRES
# 1388→1408——状态栏线 [53] +18、标题线
# [24] T24-13 +2。帽随合并实测设至
# 406 / 1408，FLOOR 34 不变。
PD73OUT=$(python3 - verify_ios.sh <<'PYEOF'
import re, sys
CNT_CAP, PRES_CAP = 406, 1408
cnt = floor_ = pres = 0
for ln in open(sys.argv[1], encoding="utf-8").read().splitlines():
    if 'echo "[73]' in ln:
        break
    if ln.strip().startswith("#"):
        continue
    has_count_sub = ("$(grep -c" in ln) or \
        ("$(grep -o" in ln and "wc -l" in ln)
    if has_count_sub and re.search(r'(=|-eq)\s*"?\d+', ln):
        cnt += 1
        continue
    if has_count_sub and "-ge" in ln:
        floor_ += 1
        continue
    if re.match(r'\s*[A-Za-z_][A-Za-z0-9_]*=\$\(grep -c', ln):
        cnt += 1
        continue
    if re.search(r'grep -q|grep -qE|\bhasE?\s', ln):
        pres += 1
print(f"PD73 stock: CNT={cnt} (cap {CNT_CAP}) "
      f"FLOOR={floor_} (登记) PRES={pres} (cap {PRES_CAP})")
bad = []
if cnt > CNT_CAP:
    bad.append(f"CNT {cnt} > cap {CNT_CAP}")
if pres > PRES_CAP:
    bad.append(f"PRES {pres} > cap {PRES_CAP}")
for b in bad:
    print("PD73-1 OVER:", b)
sys.exit(1 if bad else 0)
PYEOF
)
PD73CODE=$?
echo "$PD73OUT" | sed 's/^/  /'
if [ "$PD73CODE" = 0 ]; then
  ok "PD73-1 弱断言存量未超上限（棘轮在位）"
else
  bad "PD73-1 弱断言存量超上限（见上 PD73 行）"
fi

echo "[74] 根背景浅色默认色（2026-11-28 改判：浅 #DAE3F0，深色不变）"
# BG74-1 值锁：根令牌 T.bg / T.bgUI 的浅色解
# 析值恒为 0xDAE3F0、深色恒为 0x000000，且
# 0xDAE3F0 全文件恰两处（两定义本体、无第
# 三写点）。BG74-2 旧值残留普查：全 app
# Swift 源码中旧浅色值字面量（不分大小写）
# 的命中集恒等于开屏降级件豁免集——
# NativeSplashArtwork.degraded 的文档注释
# 与降级字面量各一处（开屏经用户裁定暂不
# 动、单项登记于 fix_light_bg_dae3f0.md）；
# 豁免区外新增任何一处即红。本组为 python
# 机制检查（集合恒等而非计数/在位），弱形
# 态计点为零、不入 [73] 棘轮存量。
# 沿革（拆分 B7）：T.bg/T.bgUI 定义随令牌族
# 迁 MomentTokens.swift——BG74-1 三读面
# （bg 定义/bgUI 块/0xDAE3F0 写点计数）
# 改读令牌文件；BG74-2 豁免窗（开屏降级
# 件仍在 MomentApp.swift）不变。
BG74OUT=$(python3 - <<'PYEOF'
import glob, re, sys
app_lines = open("MomentApp.swift",
                 encoding="utf-8").read().splitlines()
tok_lines = open("MomentTokens.swift",
                 encoding="utf-8").read().splitlines()
problems = []
bg_def = [ln for ln in tok_lines
          if "static var bg: Color" in ln]
if len(bg_def) != 1 or \
        "dyn(0xDAE3F0, 0x000000)" not in bg_def[0]:
    problems.append("BG74-1 T.bg 定义浅/深值不符")
ui_at = [i for i, ln in enumerate(tok_lines)
         if "static var bgUI" in ln]
ui_block = "\n".join(
    tok_lines[ui_at[0]:ui_at[0] + 8]) if ui_at else ""
if "0x000000 : 0xDAE3F0" not in ui_block:
    problems.append("BG74-1 T.bgUI 定义浅/深值不符")
n_new = sum(ln.count("0xDAE3F0") for ln in tok_lines)
if n_new != 2:
    problems.append(
        f"BG74-1 0xDAE3F0 写点集异常 count={n_new}")
deg = next((i for i, ln in enumerate(app_lines)
            if "static func degraded" in ln), -1)
hits = []
for path in sorted(glob.glob("*.swift")):
    src = open(path, encoding="utf-8").read()
    for i, ln in enumerate(src.splitlines()):
        if re.search(r"f2f2f7", ln, re.I):
            hits.append((path, i))
exempt = [h for h in hits
          if h[0] == "MomentApp.swift" and deg >= 0
          and deg - 8 <= h[1] <= deg + 16]
if len(hits) != 2 or len(exempt) != 2:
    problems.append(
        f"BG74-2 旧值残留集不等于豁免集 hits={hits}")
for p in problems:
    print(p)
print(f"BG74 census: hits={len(hits)} "
      f"exempt={len(exempt)} newval_writes={n_new}")
sys.exit(1 if problems else 0)
PYEOF
)
BG74CODE=$?
echo "$BG74OUT" | sed 's/^/  /'
if [ "$BG74CODE" = 0 ]; then
  ok "BG74-1 根令牌浅色解析值 == #DAE3F0（深色纯黑不变、写点恰两处）"
  ok "BG74-2 旧浅色值字面量残留集 == 开屏降级件豁免集（背景面零残留）"
else
  bad "BG74 根背景浅色值/残留普查不符（见上 BG74 行）"
fi

echo

echo "[75] 快照线两缺陷根治（fix_snapshot_restore_domains：drill 读面竞态+清理验净 / 库哈希规范域同源）+ 计数面四方同源（fix_snapshot_zip_domain）"
# SR75-1 清理验净结构锁（缺陷一）：收尾清理
# 逐篇以全集回读验净（allMemos 确认消失才注
# 销登记，残留记 ctx.cleanupResidue 且不注
# 销）；finish 段残留升级 hygiene_failed 在
# 位。旧形态（无条件注销 + 恒记成功行）回潮
# 即红。
SW73=$(awk '/enum BridgeScenarioFixtureCleanup/,/场景实装/' "$BSCEN")
FN73=$(awk '/private func finishAfterCleanup/,/private func releaseClaim/' "$BSCEN")
if echo "$SW73" | grep -q 'allMemos(ctx.library)' \
   && echo "$SW73" | grep -q 'ctx.cleanupResidue.append(id)' \
   && echo "$SW73" | grep -q 'RESIDUE' \
   && echo "$FN73" | grep -q 'ctx.cleanupResidue' \
   && echo "$FN73" | grep -q '"hygiene_failed"'; then
  ok "SR75-1 清理验净 + 残留升级 hygiene_failed 结构在位"
else
  bad "SR75-1 清理验净/残留升级缺件"
fi
# SR75-2 镜像同步发布锁（缺陷一根）：reload
# 发布段主线程同步落定（publishMirror 内联）
# 与后台异步派发双路在位——恒异步派发回潮即
# 红（恢复后同步消费方读旧镜像的竞态源）。
# 取段沿革：拆分 B12 后 reload 随 Library
# 迁 MomentLibrary.swift，RL73 改指
# $LIBRARY（段锚不变；与 R13-6 的 RL13 同段
# 两锁、各读各文件变量）。
# 锁面迁移（fix_scroll_arch_debt D3）：发布
# 段自 reload 局部闭包提炼为 publishMirror
# (visible:marked:) 方法单点（reload 与分阶
# reloadStaged 共用），双路派发随之迁为方法
# 内的 block 同步/异步两路——锁意图（双路在
# 位、恒异步即红）一字不变，grep 字面随单
# 点形态改判（旧字面在本线落码后实测恰红、
# 迁移后绿，锁咬合已证）。
RL73=$(awk '/private func reload\(lib:/,/func retryLoad/' "$LIBRARY")
if echo "$RL73" | grep -q 'Thread.isMainThread' \
   && echo "$RL73" | grep -q 'publishMirror(visible:' \
   && echo "$RL73" | grep -q 'DispatchQueue.main.async(execute: block)'; then
  ok "SR75-2 reload 镜像发布主线程同步/后台异步双路在位"
else
  bad "SR75-2 reload 发布形态漂移"
fi
# SR75-3 哈希三方同源 + 计数四方同源普查锁
# （缺陷二 + fix_snapshot_zip_domain）：铸清
# 单（appendManifest preHash）、恢复 verify
# （bridgeRestoreFromSnapshot 对账 hash）、
# FFI library_hash 三方同走规范域单点——
# storage Store::library_hash/active_memo_
# hashes（deleted_at 过滤）定义在位，FFI 本
# 体直调规范域且不再自拼全行 memo_hashes。
# 计数面（zip_domain 批补的第四方）：清单
# memoCount 恒由 takeSnapshot 回读自产 zip
# 的 validate 统计测得（parseValidateCount
# 解析 memos=），appendManifest 只收外部测
# 得值——镜像过滤计数（library.memos.filter）
# 回潮即红（0.9.67 桥自办 drill 步 5 红的直
# 接成因：镜像计数 7 vs zip 实测 8）。
AM73=$(awk '/private func appendManifest/,/private func pruneSnapshots/' "$BTOOLS")
# 取段沿革：拆分 B12 后 bridgeRestoreFrom-
# Snapshot 随 Library 迁 MomentLibrary
# .swift，BR73 改指 $LIBRARY（段锚不变）。
BR73=$(awk '/func bridgeRestoreFromSnapshot/,/var pickedImportName/' "$LIBRARY")
FH73=$(awk '/pub fn library_hash/,/^    }/' "$FFI_RS")
TS73=$(awk '/func takeSnapshot/,/func snapshotZipMemoCount/' "$BTOOLS")
if echo "$AM73" | grep -q 'preHash: library.libraryHash()' \
   && echo "$AM73" | grep -q 'memoCount: Int' \
   && ! echo "$AM73" | grep -q 'library.memos.filter' \
   && echo "$TS73" | grep -q 'ro.validateBackup(' \
   && echo "$TS73" | grep -q 'parseValidateCount' \
   && echo "$BR73" | grep -q 'hash: libraryHash()' \
   && echo "$FH73" | grep -q 'store.library_hash()' \
   && ! echo "$FH73" | grep -q 'memo_hashes' \
   && has 'pub fn active_memo_hashes' "$STORAGE_RS" \
   && has 'deleted_at.is_none()' "$STORAGE_RS" \
   && has 'pub fn library_hash(&self)' "$STORAGE_RS"; then
  ok "SR75-3 哈希三方同源 + 计数四方同源（清单计数恒测自产 zip，镜像计数清零）"
else
  bad "SR75-3 哈希/计数同源链缺件"
fi
# SR75-4 回归景接线锁（缺陷二运行腿）：新景
# 描述符/步表/分发三点在位；武装门收口
# armGatedIds 集合单点（两景同入、availability
# 与受理层同消费、旧逐景硬编码清零）。
AG73=$(awk '/static let armGatedIds/,/\]/' "$BSCEN")
if has 'case "snapshot_pending_window_restore"' "$BSCEN" \
   && [ "$(grep -c 'snapshotPendingWindowRestoreSteps' "$BSCEN")" -ge 2 ] \
   && echo "$AG73" | grep -q '"snapshot_restore_drill"' \
   && echo "$AG73" | grep -q '"snapshot_pending_window_restore"' \
   && has 'armGatedIds' "$BSCEN" \
   && ! grep -q 'desc.id == "snapshot_restore_drill"' "$BSCEN" \
   && ! grep -q 'sid == "snapshot_restore_drill"' "$BSCEN"; then
  ok "SR75-4 回归景三点接线 + 武装门集合单点在位"
else
  bad "SR75-4 回归景接线/武装门漂移"
fi
# SR75-5 域测试在位锁（缺陷二构建期腿 +
# zip 域批）：storage 哈希域测试三条与导出
# 过滤测试（规范域的同源孪生）+ zip 收录域
# 测试三条（导出条目 ≡ 活篇域集合 / 恢复不
# 复活 / 附件全表普查锁）齐全——删测试或改
# 域定义即红。
if has 'library_hash_domain_tests' "$STORAGE_RS" \
   && has 'library_hash_excludes_pending_deleted' "$STORAGE_RS" \
   && has 'snapshot_minted_in_pending_window_restores_to_same_hash' "$STORAGE_RS" \
   && has 'export_excludes_pending_deleted_and_types_surface' "$STORAGE_RS" \
   && has 'snapshot_zip_domain_tests' "$STORAGE_RS" \
   && has 'export_zip_domain_equals_active_domain' "$STORAGE_RS" \
   && has 'snapshot_restore_never_revives_deleted_rows' "$STORAGE_RS" \
   && has 'export_attachments_cover_whole_table_by_design' "$STORAGE_RS"; then
  ok "SR75-5 storage 域测试三条 + 导出过滤 + zip 收录域测试三条在位"
else
  bad "SR75-5 域测试缺件"
fi
# SR75-6 已删态行回归景接线锁（zip 域批运行
# 腿）：新景描述符/步表/分发三点 + 武装门同
# 集 + zip 条目对账断言（zip_count_matches_
# manifest）与不复活断言在位；zip 计数回读
# 辅助（snapshotZipMemoCount）在工具层。
AG75=$(awk '/static let armGatedIds/,/\]/' "$BSCEN")
if has 'case "snapshot_deleted_rows_restore"' "$BSCEN" \
   && [ "$(grep -c 'snapshotDeletedRowsRestoreSteps' "$BSCEN")" -ge 2 ] \
   && echo "$AG75" | grep -q '"snapshot_deleted_rows_restore"' \
   && has 'zip_count_matches' "$BSCEN" \
   && has 'soft_deleted' "$BSCEN" \
   && has 'snapshotZipMemoCount' "$BTOOLS"; then
  ok "SR75-6 已删态行回归景三点接线 + 武装门同集 + zip 对账断言在位"
else
  bad "SR75-6 回归景接线/对账断言漂移"
fi

echo

echo "[76] 日志两页打开性能根治（fix_diag_page_perf：格式化器单例 / 惰性行栈 / 呈现快照模型 / 拼装计数基线）"
# DP76-1 格式化器单点：DiagEntry 段内 Date-
# Formatter() 构造恰 2（只许在 dayFmt/timeFmt
# 两静态单例闭包内）+ 两单例声明各恰 1；行/
# 日键访问路径再无逐次新建。DiagLog 归档戳同
# 型收口：stampFormatter 单例恰 1 且 diagStamp
# 经它消费恰 1。
DE73=$(awk '/^struct DiagEntry/,/^struct DiagArchive/' "$DIAG")
if [ "$(echo "$DE73" | grep -c 'DateFormatter()')" = 2 ] \
   && [ "$(echo "$DE73" | grep -c 'static let dayFmt')" = 1 ] \
   && [ "$(echo "$DE73" | grep -c 'static let timeFmt')" = 1 ] \
   && [ "$(grep -c 'private static let stampFormatter' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'stampFormatter.string' "$DIAG")" = 1 ]; then
  ok "DP76-1 格式化器单例（DiagEntry 双单例 + DiagLog 戳单例，逐次新建清零）"
else
  bad "DP76-1 格式化器单点漂移（entry 构造=$(echo "$DE73" | grep -c 'DateFormatter()') stamp=$(grep -c 'private static let stampFormatter' "$DIAG")）"
fi
# DP76-2 惰性行栈：两页行容器各恰 1 处
# LazyVStack（诊断视图文件恰 2）——急切全量
# 行构建回潮即红。（计数面沿革：拆分 B4 后两
# 页同迁 MomentDiagView.swift，总数改自该文件
# 计；本组余取段亦随迁改指 $DIAG/$DIAGVIEW。）
DV73=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
DL73=$(sed -n '/^struct DiagLogPage/,$p' "$DIAGVIEW")
if [ "$(grep -c 'LazyVStack(alignment:' "$DIAGVIEW")" = 2 ] \
   && [ "$(echo "$DV73" | grep -c 'LazyVStack(alignment:')" = 1 ] \
   && [ "$(echo "$DL73" | grep -c 'LazyVStack(alignment:')" = 1 ]; then
  ok "DP76-2 两页行容器惰性化（LazyVStack 各 1、诊断视图文件恰 2）"
else
  bad "DP76-2 惰性行栈漂移（诊断视图文件=$(grep -c 'LazyVStack(alignment:' "$DIAGVIEW") 诊断页=$(echo "$DV73" | grep -c 'LazyVStack(alignment:') 视窗页=$(echo "$DL73" | grep -c 'LazyVStack(alignment:')）"
fi
# DP76-3 呈现快照模型：DiagView 不再直挂观察
# DiagLog（@ObservedObject 零残留）；快照存
# DiagUI 两 @Published 各恰 1；刷新单点
# refreshSnap 定义恰 1、调用面共 4（定义 +
# onAppear + 页内开关 + 自检动作）；卡面消费
# ui.todaySnap 共 3（过滤/基线行/刷新赋值）；
# 视窗页入参在导航时刻直读单例（新鲜度守恒）。
if ! echo "$DV73" | grep -q '@ObservedObject private var diag' \
   && [ "$(echo "$DV73" | grep -c '@Published var todaySnap')" = 1 ] \
   && [ "$(echo "$DV73" | grep -c '@Published var archSnap')" = 1 ] \
   && [ "$(echo "$DV73" | grep -c 'func refreshSnap()')" = 1 ] \
   && [ "$(echo "$DV73" | grep -c 'refreshSnap()')" = 4 ] \
   && [ "$(echo "$DV73" | grep -c 'ui.todaySnap')" = 3 ] \
   && [ "$(echo "$DV73" | grep -c 'entries: DiagLog.shared.today')" = 1 ]; then
  ok "DP76-3 诊断页快照模型（脱观察 + DiagUI 持快照 + 刷新单点 + 入参直读）"
else
  bad "DP76-3 快照模型漂移（refresh 面=$(echo "$DV73" | grep -c 'refreshSnap()') todaySnap 消费=$(echo "$DV73" | grep -c 'ui.todaySnap')）"
fi
# DP76-4 拼装计数基线：计数器声明恰 1、增点
# 恰 1（只在 line 拼装处）；两页自检面各暴露
# fmtCount 读数恰 1（全文件共 2）——桥侧开页
# 前后增量对账的机制前提。
# （计数面沿革：拆分 B4 后声明/增点随 DiagLog
# 迁 $DIAG、两页 fmtCount 读数随两页迁
# $DIAGVIEW，计数口径不变。）
if [ "$(grep -c 'static var lineFormatCount' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'lineFormatCount += 1' "$DIAG")" = 1 ] \
   && [ "$(grep -c '"fmtCount"' "$DIAGVIEW")" = 2 ]; then
  ok "DP76-4 拼装计数单点（声明/增点各 1、两页 fmtCount 读数齐）"
else
  bad "DP76-4 拼装计数漂移（增点=$(grep -c 'lineFormatCount += 1' "$DIAG") fmtCount=$(grep -c '"fmtCount"' "$DIAGVIEW")）"
fi
# DP76-5 打开基线行：两页 onAppear 各记恰 1
# 条 DIAGPERF open（时戳 + fmt 供桥侧对账）。
# （沿革：拆分 B4 后两行随两页迁 $DIAGVIEW。）
if [ "$(grep -c 'DIAGPERF open view=diag' "$DIAGVIEW")" = 1 ] \
   && [ "$(grep -c 'DIAGPERF open view=logpage' "$DIAGVIEW")" = 1 ]; then
  ok "DP76-5 两页打开基线行在位（diag/logpage 各 1）"
else
  bad "DP76-5 打开基线行缺失或重复"
fi

echo "[78] 安全区全面普查收口（fix_safearea_census：各面自答口径表 / 显式读数消费点普查 / ignoresSafeArea 点位普查 / 设备字面禁令 / 前提式底条形态锁）"
# SA78-1 顶距口径表（各面自答、用户裁定保
# 留分叉）：设置族内容框单点定义三值恰一
# （横 20 / 顶 81 / 底 40）且全仓调用点 9
# （三文件；沿革：拆分 B4 后诊断/视窗两面
# 的 2 调用随段迁 MomentDiagView.swift，
# 普查文件表扩至四文件、总量恒 9）；图片
# 页自持 126 三式恰一（判
# 定高两式 + 顶让一式，L-4 分叉）；共壳页
# 头与编辑页眉的 +7 各恰一（安全区相对自
# 答）。任一漂移即某面口径被改或新面绕过
# 单点，回普查表对账。
# （沿革：拆分 B7 后定义随令牌族迁 Moment
# Tokens.swift——SETDEF 改指 $TOKENS、调
# 用普查文件表扩至五文件、总量恒 9。）
# （沿革：拆分 B11 后设置族 5 调用随段迁
# MomentSettings.swift，普查文件表扩至六
# 文件、总量恒 9。）
SETDEF=$(awk '/func settingsContentFrame\(\)/{f=1} f{print} f&&/^    \}$/{exit}' "$TOKENS")
IMGPAGE=$(awk '/^struct ImagePageView/{f=1} f{print} f&&/^}$/{exit}' "$IPAGE")
CHROME=$(awk '/^struct ChromeView/{f=1} f{print} f&&/^}$/{exit}' "$SETVIEWS")
EDHDR=$(awk '/^struct EditorHeaderView/{f=1} f{print} f&&/^}$/{exit}' "$EVIEW")
if [ "$(echo "$SETDEF" | grep -c 'padding(.top, 81)')" = 1 ] \
   && [ "$(echo "$SETDEF" | grep -c 'padding(.bottom, 40)')" = 1 ] \
   && [ "$(echo "$SETDEF" | grep -c 'padding(.horizontal, 20)')" = 1 ] \
   && [ "$(grep -h 'settingsContentFrame()' MomentApp.swift MomentSettings.swift MomentBridgeSettings.swift MomentPermissions.swift MomentDiagView.swift MomentTokens.swift | grep -vc 'func settingsContentFrame')" = 9 ] \
   && [ "$(echo "$IMGPAGE" | grep -c 'geo.size.height - 126')" = 1 ] \
   && [ "$(echo "$IMGPAGE" | grep -c 's.height - 126')" = 1 ] \
   && [ "$(echo "$IMGPAGE" | grep -c 'padding(.top, 126)')" = 1 ] \
   && [ "$(echo "$CHROME" | grep -c 'padding(.top, 7)')" = 1 ] \
   && [ "$(echo "$EDHDR" | grep -c 'padding(.top, 7)')" = 1 ]; then
  ok "SA78-1 顶距口径表（设置框 81/40/20 单点 + 调用 9 / 图片页 126 三式 / 页头页眉 +7 各一）"
else
  bad "SA78-1 顶距口径漂移（set81=$(echo "$SETDEF" | grep -c 'padding(.top, 81)') calls=$(grep -h 'settingsContentFrame()' MomentApp.swift MomentSettings.swift MomentBridgeSettings.swift MomentPermissions.swift MomentDiagView.swift MomentTokens.swift | grep -vc 'func settingsContentFrame') img126=$(echo "$IMGPAGE" | grep -c 'padding(.top, 126)') chrome7=$(echo "$CHROME" | grep -c 'padding(.top, 7)') edhdr7=$(echo "$EDHDR" | grep -c 'padding(.top, 7)'))"
fi
# SA78-2 显式读数消费点普查（守恒）：geo
# 底 inset 读点恰 10（ErrBadge/Diag 终端/
# bgSheet 外层/编辑量测写+onChange/备份确
# 认内+外/图片页判定+顶底让+onChange）；
# ui.safeBottom 写点恰 2（编辑量测单点两
# 写：onAppear 直写 + onChange 写；计数用
# 精确写式、排除同名 == 比较行）；Moment
# App 内顶 inset 读点为 0（顶读数唯一在引
# 擎、以容器视图运行时 inset 为源）。沿革：
# 拆分 B3 后图片页 3 读点随段迁 MomentImage
# Page.swift，底读改判 $SRC+$IPAGE 合计
# 恒 10（守恒总量不变）；顶读同口径合计
# 恒 0（段内基线恒 0、合计不改值）。沿革：
# 拆分 B4 后 ErrBadge 1 读点随段迁 $DIAG、
# Diag 终端 1 读点随段迁 $DIAGVIEW，底读
# 改判四文件合计恒 10；顶读同口径合计恒
# 0（两新文件段内基线恒 0）。沿革：拆分
# B11 后备份确认内+外 2 读点随段迁
# $SETVIEWS，底读改判五文件合计恒 10；
# 顶读同口径合计恒 0（段内基线恒 0）。
# 再沿革：拆分 B13 后 bgSheet 外层 1 读点
# 与编辑量测 2 读点、safeBottom 两写点随
# EditorView 迁 MomentEditorView.swift，
# 底读改判六文件合计恒 10、写点计数改指
# $EVIEW；顶读同口径合计恒 0（段内恒 0）。
if [ "$(( $(grep -c 'geo.safeAreaInsets.bottom' "$SRC") + $(grep -c 'geo.safeAreaInsets.bottom' "$SETVIEWS") + $(grep -c 'geo.safeAreaInsets.bottom' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAG") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.bottom' "$EVIEW") ))" = 10 ] \
   && [ "$(grep -cE 'ui.safeBottom =($| sb)' "$EVIEW")" = 2 ] \
   && [ "$(( $(grep -c 'geo.safeAreaInsets.top' "$SRC") + $(grep -c 'geo.safeAreaInsets.top' "$SETVIEWS") + $(grep -c 'geo.safeAreaInsets.top' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.top' "$DIAG") + $(grep -c 'geo.safeAreaInsets.top' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.top' "$EVIEW") ))" = 0 ] \
   && [ "$(grep -c 'view.safeAreaInsets.top' MomentStatusBarEngine.swift)" = 1 ]; then
  ok "SA78-2 显式读数消费点普查（底读 10 / safeBottom 写 2 单点 / 顶读仅引擎 1）"
else
  bad "SA78-2 读数消费点漂移（bottom=$(( $(grep -c 'geo.safeAreaInsets.bottom' "$SRC") + $(grep -c 'geo.safeAreaInsets.bottom' "$SETVIEWS") + $(grep -c 'geo.safeAreaInsets.bottom' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAG") + $(grep -c 'geo.safeAreaInsets.bottom' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.bottom' "$EVIEW") )) writes=$(grep -cE 'ui.safeBottom =($| sb)' "$EVIEW") top=$(( $(grep -c 'geo.safeAreaInsets.top' "$SRC") + $(grep -c 'geo.safeAreaInsets.top' "$SETVIEWS") + $(grep -c 'geo.safeAreaInsets.top' "$IPAGE") + $(grep -c 'geo.safeAreaInsets.top' "$DIAG") + $(grep -c 'geo.safeAreaInsets.top' "$DIAGVIEW") + $(grep -c 'geo.safeAreaInsets.top' "$EVIEW") )) eng=$(grep -c 'view.safeAreaInsets.top' MomentStatusBarEngine.swift))"
fi
# SA78-3 ignoresSafeArea 点位普查（守恒）：
# MomentApp 内裸式恰 6（选图 sheet ×5 独立
# 呈现语境 + 根段满幅 SB-17）、键盘式恰 1
# （编辑内容层键盘免疫）；开屏宿主裸式恰
# 1（垫层）+ container 式恰 1（画布）。新
# 增任何忽略点（尤其给某页根 ZStack 整体
# 忽略——会击穿 SA78-5 前提式底条）须先
# 登记普查表再改此锁。（B11 普查：设置段
# 内两式基线为 0、本锁「MomentApp 内」口
# 径不变，判外不随迁。）
# 沿革：拆分 B13 后选图 sheet ×4 裸式与键
# 盘式随 EditorView 迁 MomentEditorView
# .swift——裸式改判两文件合计恒 5、键盘式
# 计数改指 $EVIEW（「App 内」总量口径不变）。
# feat_bg_image_option（2026-11-30）：背景
# 图选图器为第 5 个选图 sheet 呈现（与头像
# 面同封装同点位形态）——裸式登记 5 → 6。
if [ "$(( $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$SRC") + $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$EVIEW") ))" = 6 ] \
   && [ "$(grep -c 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEW")" = 1 ] \
   && [ "$(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' MomentSplashHost.swift)" = 1 ] \
   && [ "$(grep -c 'ignoresSafeArea(.container, edges: .all)' MomentSplashHost.swift)" = 1 ]; then
  ok "SA78-3 ignoresSafeArea 点位普查（App 裸 6 + 键盘 1 / 开屏宿主裸 1 + container 1）"
else
  bad "SA78-3 ignoresSafeArea 点位漂移（app=$(( $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$SRC") + $(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' "$EVIEW") )) kb=$(grep -c 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEW") host=$(grep -c '^[[:space:]]*\.ignoresSafeArea()[[:space:]]*$' MomentSplashHost.swift))"
fi
# SA78-4 设备字面禁令：布局中不许出现设
# 备 inset 形状的字面（底 34 / 顶 47 / 底
# 59 恒 0）——安全区一律运行时取值（既有
# 红线）；顶 59 恰 2 为登记例外（编辑 •••
# /导出面板的页眉几何和 7+46+6、安全区相
# 对空间内的设计常量、非设备读数，见普
# 查报告 §5）。（B11 普查：设置段内四式
# 基线为 0、顶 59 段内亦 0，本锁口径不
# 变，判外不随迁。）
# 沿革：拆分 B13 后顶 59 两例外随 Editor-
# HeaderView 迁 MomentEditorView.swift，
# 该计数改指 $EVIEW、三零腿改判两文件合计
# 恒 0（同行算术和式）。
if [ "$(( $(grep -c 'padding(.bottom, 34)' "$SRC") + $(grep -c 'padding(.bottom, 34)' "$EVIEW") ))" = 0 ] \
   && [ "$(( $(grep -c 'padding(.top, 47)' "$SRC") + $(grep -c 'padding(.top, 47)' "$EVIEW") ))" = 0 ] \
   && [ "$(( $(grep -c 'padding(.bottom, 59)' "$SRC") + $(grep -c 'padding(.bottom, 59)' "$EVIEW") ))" = 0 ] \
   && [ "$(grep -c 'padding(.top, 59)' "$EVIEW")" = 2 ]; then
  ok "SA78-4 设备字面禁令（底34/顶47/底59 恒 0、顶59 登记例外 2）"
else
  bad "SA78-4 设备字面漂移（b34=$(( $(grep -c 'padding(.bottom, 34)' "$SRC") + $(grep -c 'padding(.bottom, 34)' "$EVIEW") )) t47=$(( $(grep -c 'padding(.top, 47)' "$SRC") + $(grep -c 'padding(.top, 47)' "$EVIEW") )) b59=$(( $(grep -c 'padding(.bottom, 59)' "$SRC") + $(grep -c 'padding(.bottom, 59)' "$EVIEW") )) t59=$(grep -c 'padding(.top, 59)' "$EVIEW"))"
fi
# SA78-5 前提式底条形态锁：三条全宽底条
# （首页撤销条/备份 toast/看门狗浮条）以
# 「根 ZStack 底即 safe 底」为前提自答
# safe + 16——条内平 16 恰一且前提注记在
# 位；前提的另一半（承载 ZStack 不整体忽
# 略安全区）由 SA78-3 点位普查守恒。
UNDOSEG=$(awk '/private var undoToast/{f=1} f{print} f&&/transition/{exit}' "$HOMEF")
BTOASTSEG=$(awk '/if let toast = ui.toast/{f=1} f{print} f&&/if ui.confirmExport/{exit}' "$SETVIEWS")
WDOGSEG=$(awk '/看门狗浮条（S8）：挂在开屏之上/{f=1} f{print} f&&/padding\(\.bottom, 16\)/{exit}' "$SRC")
if [ "$(echo "$UNDOSEG" | grep -c 'padding(.bottom, 16)')" = 1 ] \
   && [ "$(echo "$UNDOSEG" | grep -c '根 ZStack 底即')" = 1 ] \
   && [ "$(echo "$BTOASTSEG" | grep -c 'padding(.bottom, 16)')" = 1 ] \
   && [ "$(echo "$BTOASTSEG" | grep -c '根 ZStack 底即')" = 1 ] \
   && [ "$(echo "$WDOGSEG" | grep -c 'padding(.bottom, 16)')" = 1 ] \
   && [ "$(echo "$WDOGSEG" | grep -c '根 ZStack 底即 safe 底')" = 1 ]; then
  ok "SA78-5 前提式底条（撤销条/备份 toast/看门狗浮条：平 16 + 前提注记各一）"
else
  bad "SA78-5 前提式底条漂移（undo=$(echo "$UNDOSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$UNDOSEG" | grep -c '根 ZStack 底即') toast=$(echo "$BTOASTSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$BTOASTSEG" | grep -c '根 ZStack 底即') wdog=$(echo "$WDOGSEG" | grep -c 'padding(.bottom, 16)')/$(echo "$WDOGSEG" | grep -c '根 ZStack 底即 safe 底'))"
fi

echo

echo "[77] 原生画廊批（fix_native_gallery_batch：添加缺口 / 卡内几何改判 / 图文卡接缝角，定案 audit_native_gallery_add.md §5 + fix_native_gallery_batch.md）"
# GA77-1 追加入口接线普查：GalleryBlockView 段
# 内——addEntryShown 呈现门（editing && !items.
# isEmpty、editing 单点派生自状态机谓词
# isCardEditing；2026-11-28 fix_card_edit_
# chrome_lifecycle 迁移、旧裸读 cardEditBlockId
# == block.id 与谓词逐值同义）、
# body 内 if addEntryShown 挂 addBar（格网下方
# 整宽操作条、最小高 44）、addBar 点按与空态瓦同一
# 对赋值（setter=true 全段恰 2 处：空态瓦 +
# addBar）、图瓦角位恒走 items.count；格网内图
# 瓦形入口（addTile/addTileShown/displayCount）
# 零残留——瓦形入口在偶数张时独占格网新行、
# 366 高占位形与空态骨架瓦同形、呈现为图卡下
# 方另起一张空卡（fix_gallery_skeleton_spawn
# 退役，沿革：本锁初版锁添加瓦形态、同日改判）。
# 沿革（fix_image_area_tap_matrix 改判）：
# 同一对赋值收口 MomentImageFace 的
# tapGalleryAddFace 单一入口——空态瓦与
# addBar 改经各自入口调用（tapGallery-
# EmptyFace / tapGalleryAddFace 各恰 1
# 处、段内 setter=true 归 0），赋值对本
# 体在新文件入口内恰 1 组；「两入口同路」
# 的意图由入口单点构造性成立、强于计数。
GA77OUT=$(python3 - "$BVIEWS" "$FACE" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
seg = text.split("struct GalleryBlockView", 1)[1] \
    .split("struct GalleryTileDropDelegate", 1)[0]
face = open(sys.argv[2], encoding="utf-8").read()
bad = []
def body_of(name, src):
    m = re.search(re.escape(name) + r"\s*\{(.*?)\n    \}",
                  src, re.S)
    return m.group(1) if m else ""
ed = body_of("private var editing: Bool", seg)
if "isCardEditing(block.id)" not in ed:
    bad.append("editing not derived from isCardEditing")
at = body_of("private var addEntryShown: Bool", seg)
if "editing && !items.isEmpty" not in at:
    bad.append("addEntryShown gate drift: " + at.strip()[:60])
if "if addEntryShown {" not in seg:
    bad.append("add entry not rendered under gate")
bar = body_of("private var addBar: some View", seg)
if "tapGalleryAddFace(" not in bar:
    bad.append("addBar not via tapGalleryAddFace")
if ".frame(minHeight: 44)" not in bar:
    bad.append("addBar not a min-44 bar")
if "private var addTile" in seg:
    bad.append("in-grid add tile remnant")
if "addTileShown" in seg:
    bad.append("addTileShown remnant")
if "displayCount" in seg:
    bad.append("displayCount remnant")
n_set = len(re.findall(
    r"showGalleryAddPicker\s*=\s*true", seg))
if n_set != 0:
    bad.append(f"setter=true in segment {n_set} != 0")
if seg.count("tapGalleryEmptyFace(") != 1:
    bad.append("empty tile entry call != 1")
if seg.count("tapGalleryAddFace(") != 1:
    bad.append("addBar entry call != 1")
addfn = face.split("func tapGalleryAddFace", 1)[1] \
    .split("\n    }", 1)[0]
if "galleryPickBlockId = block.id" not in addfn \
        or "showGalleryAddPicker = true" not in addfn:
    bad.append("tapGalleryAddFace assignment pair missing")
if ".clipShape(tileCorners(ix, items.count))" not in seg:
    bad.append("galleryTile clip not via items.count")
if "tileCorners(ix, displayCount)" in seg:
    bad.append("tileCorners(displayCount) remnant")
print(f"GA77-1 census: setterTrue={n_set} (in entry)")
for b in bad:
    print("GA77-1 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
GA77CODE=$?
echo "$GA77OUT" | sed 's/^/  /'
if [ "$GA77CODE" = 0 ]; then
  ok "GA77-1 追加入口接线（呈现门/两入口同调单点 + 赋值对在入口内/操作条形态/瓦形入口零残留）"
else
  bad "GA77-1 追加入口接线漂移（见上 GA77-1 行）"
fi
# GA77-2 消费链与场景：CardEditSheets 的 add
# 消费恰 1（applyGalleryAdd(blockId: bid）、场
# 景 gallery_add_append 在位且其构造器段内经
# 同路（putAttachment + applyGalleryAdd 本体 +
# notesGet 落盘回读）、矩阵 EDT-63 已登记。
# 沿革：拆分 B13 后 CardEditSheets 随编辑
# 器视图族迁 MomentEditorView.swift，消费
# 计数改指 $EVIEW（恰 1 不变）。
if [ "$(grep -c 'applyGalleryAdd(blockId: bid' "$EVIEW")" = 1 ] \
   && has 'gallery_add_append' "$UITEST" \
   && has 'UITestScenarioGalleryAddAppend' "$UITEST" \
   && has 'EDT-63' ../../../../docs/reports/plan_selftest_coverage.md; then
  ok "GA77-2 add 消费单点 + gallery_add_append 景 + EDT-63 登记"
else
  bad "GA77-2 add 消费/场景/矩阵登记漂移"
fi
GA77BOUT=$(python3 - "$UITEST" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r"enum UITestScenarioGalleryAddAppend \{",
              text)
seg = text[m.start():] if m else ""
nxt = seg.find("\nenum UITest", 10)
if nxt > 0:
    seg = seg[:nxt]
bad = []
for needle in ["applyGalleryAdd(blockId: gid",
               "putAttachment(",
               "persistedFids",
               "notesGet",
               "items_1_to_3_appended",
               "reenter_items",
               "blockList",
               "persistedBlockList",
               "block_list_unchanged_after_add",
               "persisted_block_list_unchanged",
               "block_list_unchanged_after_reenter"]:
    if needle not in seg:
        bad.append("scenario missing: " + needle)
print(f"GA77-2b scenario segment {len(seg)} chars")
for b in bad:
    print("GA77-2b DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
GA77BCODE=$?
echo "$GA77BOUT" | sed 's/^/  /'
if [ "$GA77BCODE" = 0 ]; then
  ok "GA77-2b 场景体同路（putAttachment + applyGalleryAdd + 落盘回读 + 重进断言 + 块清单对账）"
else
  bad "GA77-2b 场景体漂移（见上 GA77-2b 行）"
fi
# GA77-3 卡内几何改判：MediaGeom 令牌恰一源
# （gap = 4）、gridGap 派生恰一处、36 内缩三
# 元式（? 0 : 36）全文件零残留——瓦对半分填
# 满卡宽的结构前提（GridItem.flexible 双列 +
# 行内零内缩由 S23-2 守恒）。
# （定义两腿沿革：拆分 B7 后 MediaGeom 随令牌
# 族迁 MomentTokens.swift，两腿改指 $TOKENS。）
# （消费腿沿革：拆分 B9 后 gridGap 消费点随
# GalleryBlockView 迁 MomentBlockViews
# .swift 改指 $BVIEWS；36 内缩零残留腿同扩
# $BVIEWS 合计恒 0，锁内容不变。）
if [ "$(grep -c 'enum MediaGeom' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'static let gap: CGFloat = 4' "$TOKENS")" = 1 ] \
   && [ "$(( $(grep -c '? 0 : 36' "$SRC") + $(grep -c '? 0 : 36' "$BVIEWS") ))" = 0 ] \
   && [ "$(grep -c 'gridGap: CGFloat { MediaGeom.gap }' "$BVIEWS")" = 1 ]; then
  ok "GA77-3 媒体几何单一令牌（MediaGeom.gap = 4）+ 36 内缩零残留"
else
  bad "GA77-3 媒体几何令牌/内缩残留漂移（MediaGeom=$(grep -c 'enum MediaGeom' "$TOKENS") 三元36=$(grep -c '? 0 : 36' "$SRC")）"
fi
# GA77-4 复合卡接缝角逐点位普查（S23-4 计数锁
# 的逐点位升级）：各复合卡段内 CornerRect 角位
# 多重集与期望恒等——图文卡（上下布局图区收
# 口容器单点 tl+tr ×1；左右布局只圆左角
# tl+bl ×3）、链接/音乐卡封面 + 骨架
# （tl+tr cardL ×2）、gallery tileCorners 四角
# 条件式全在位、首页图卡图区（tl+tr grid ×1）。
# 任一子面角位漂移（含接缝角误加圆角）即红；
# 期望写于本断言内、独立于被测代码（实测基线
# 2026-11-28 fix_native_gallery_batch 普查）。
# 沿革：2026-11-28 fix_imgtextcard_fill_
# corners 改判——图文卡三态（成图/加载/空态）
# 子面各写一份角值的形态退役、三态收口图区
# 容器单点，tl+tr 期望 ×3→×1；逐点位保护由
# 本普查与 [79] IT79 容器结构锁双持、不降。
# 沿革二：2026-11-28 fix_image_area_tap_
# matrix 改判——图文行四态（成图/加载/失败/
# 空）子面各写一份角值的形态同式退役、四
# 态收口图半容器单点（容器 clip tl+bl ×1 +
# 加载/失败占位 fill tl+bl ×1），tl+bl 期
# 望 ×3→×2；角位语义不变（贴左只圆左角、
# 交界直角），逐点位保护由本普查与 [85]
# TM85 行容器结构锁双持、不降。
# 沿革（拆分 B3）：视频族迁出后 CardBlock
# View 段尾锚由 InlinePlayerView 改
# ShareState（段内容与角位期望不变）。
# 沿革（拆分 B7）：令牌族迁出后 ImgText-
# BlockView 段尾锚由 enum MediaGeom 改
# extension MemoItem（段内容与角位期望
# 不变：迁出段内 CornerRect 调用恒零、
# 普查在案）。
# 沿革（拆分 B9）：三段随块视图余族迁
# MomentBlockViews.swift——段源改读
# $BVIEWS（ImgText 段尾锚 extension
# MemoItem 不在新文件、seg 抽至新文件尾，
# 段内容与角位期望不变）；首页封面 grid
# 角计数面留在 $SRC（ListView 段）另读。
# GA77-1 段源同批改读 $BVIEWS（锁内容不变）。
GA77COUT=$(python3 - "$BVIEWS" "$HOMEF" <<'PYEOF'
import re, sys
from collections import Counter
text = open(sys.argv[1], encoding="utf-8").read()
srctext = open(sys.argv[2], encoding="utf-8").read()
def seg(a, b):
    return text.split(a, 1)[1].split(b, 1)[0]
def corners(s):
    return Counter(
        re.sub(r"\s+", " ", m.group(1)).strip()
        for m in re.finditer(
            r"CornerRect\(([^)]*)\)", s, re.S))
bad = []
it = corners(seg("struct ImgTextBlockView",
                 "extension MemoItem"))
want_it = Counter({
    "tl: Radius.cardS, tr: Radius.cardS": 1,
    "tl: Radius.cardS, bl: Radius.cardS": 2})
if it != want_it:
    bad.append(f"ImgText corners {dict(it)}")
cb = corners(seg("struct CardBlockView",
                 "final class ShareState"))
want_cb = Counter({
    "tl: Radius.cardL, tr: Radius.cardL": 2})
if cb != want_cb:
    bad.append(f"CardBlock corners {dict(cb)}")
gb = seg("struct GalleryBlockView",
         "struct GalleryTileDropDelegate")
for needle in [
        "tl: row == 0 && col == 0 ? Radius.cardS : 0",
        "tr: row == 0 && col == 1 ? Radius.cardS : 0",
        "bl: row == lastRow && col == 0",
        "br: row == lastRow && col == 1"]:
    if needle not in gb:
        bad.append("tileCorners missing: " + needle)
n_grid = len(re.findall(
    r"CornerRect\(\s*tl: Radius\.grid,"
    r"\s*tr: Radius\.grid\)", srctext))
if n_grid != 1:
    bad.append(f"home cover corners {n_grid} != 1")
print(f"GA77-4 census: imgText={sum(it.values())} "
      f"cardBlock={sum(cb.values())} grid={n_grid}")
for b in bad:
    print("GA77-4 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
GA77CCODE=$?
echo "$GA77COUT" | sed 's/^/  /'
if [ "$GA77CCODE" = 0 ]; then
  ok "GA77-4 接缝角逐点位（图文四面/链接音乐两面/gallery 四条件/首页图区）"
else
  bad "GA77-4 接缝角点位漂移（见上 GA77-4 行）"
fi

echo "[79] 图文卡满宽 + 图区单点（fix_imgtextcard_fill_corners：卡宽恒满栏 / 图区三态收口容器单点 / 占位改前景出面 / 高派生公式）"
# IT79 普查（ImgTextBlockView 段内，期望独立
# 写于本断言）：① 满宽单点——卡分支 VStack 的
# maxWidth 帧恰一处、图区容器定义恰一处、卡
# 宽量测通道（areaW）全段零残留（高度核查改
# 判：Layout 同步派生取代量测回写 + 首帧兜
# 底，见批报告沿革段）；② 接缝单点——图区容
# 器段内 CornerRect 恰 1 且为容器 clipShape、
# 卡分支旧 fit 量法（aspectRatio）零残留、占
# 位 .background 出面全段零残留；③ 高派生——
# HeightCappedLayout(cap: 468) 调用与
# min(nat.height, cap) 钳式、占位高 160 在
# 位。负对照见批报告。
# 沿革（拆分 B7）：令牌族迁出后段尾锚由
# enum MediaGeom 改 extension MemoItem、
# 图区尾锚由 struct HeightCappedLayout 同
# 改；高钳式本体（min(nat.height, cap)）
# 随 HeightCappedLayout 迁 MomentTokens
# .swift，该锁改读 $TOKENS。
# 沿革（拆分 B9）：ImgTextBlockView 随块视
# 图余族迁 MomentBlockViews.swift 且居文件
# 尾——段源改读 $BVIEWS（尾锚 extension
# MemoItem 不在新文件、seg/area 抽至新文件
# 尾，段内容与期望不变）。
IT79OUT=$(python3 - "$BVIEWS" "$TOKENS" <<'PYEOF'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
tok = open(sys.argv[2], encoding="utf-8").read()
seg = text.split("struct ImgTextBlockView", 1)[1] \
          .split("extension MemoItem", 1)[0]
card = seg.split('if block.type == "imgTextCard"', 1)[1] \
          .split("} else {", 1)[0]
area = seg.split("private var imageArea: some View", 1)[1] \
          .split("extension MemoItem", 1)[0]
bad = []
if seg.count("private var imageArea: some View") != 1:
    bad.append("imageArea def != 1")
if card.count(".frame(maxWidth: .infinity,") != 1:
    bad.append("card maxWidth frame != 1")
if "areaW" in seg:
    bad.append("areaW measurement channel residue")
n_cr = len(re.findall(r"CornerRect\(", area))
if n_cr != 1:
    bad.append(f"imageArea CornerRect {n_cr} != 1")
if ".clipShape(CornerRect(tl: Radius.cardS," not in area:
    bad.append("container clip missing")
if ".aspectRatio(" in card:
    bad.append("fit sizing residue in card branch")
if ".background(T.fillSubtle)" in seg:
    bad.append("background fillSubtle residue")
if "HeightCappedLayout(cap: 468)" not in area:
    bad.append("height cap layout call missing")
if "min(nat.height, cap)" not in tok:
    bad.append("height cap formula missing")
if ".frame(height: 160)" not in area:
    bad.append("placeholder height 160 missing")
print(f"IT79 census: areaCornerRect={n_cr}")
for b in bad:
    print("IT79 DRIFT:", b)
sys.exit(1 if bad else 0)
PYEOF
)
IT79CODE=$?
echo "$IT79OUT" | sed 's/^/  /'
if [ "$IT79CODE" = 0 ]; then
  ok "IT79 图文卡满宽单点 + 图区三态收口 + 高派生公式"
else
  bad "IT79 图文卡满宽/图区单点漂移（见上 IT79 行）"
fi

echo "[80] 玻璃模糊收口（fix_glass_blur_census：玻璃栈单点 / 罩层补偿值 / 浮层入栈 / 手写填充清零；组号沿革：本线自带 [79] GL80，0.9.69 合并时 IT79 先到留 [79]、本组改号 [80] GL80）"
# GL80-1 玻璃栈单点：Material 采样层全 App 恰 2 处
# （GlassCard 与 OverlayCard 两修饰器本体），三档
# 罩层只许经 GlassCard 的 control 三元分派消费。
# （取段沿革：拆分 B7 后 GlassCard/OverlayCard
# 与三档罩层令牌随令牌族迁 MomentTokens
# .swift——GCSEG/OCSEG 取段改指 $TOKENS、
# GL80-2 全腿改指 $TOKENS、GL80-3 定义零
# 残留腿同扩 $TOKENS；锁内容不变。）
GCSEG=$(awk '/^struct GlassCard/,/^struct CheckmarkGlyph/' "$TOKENS")
if [ "$(grep -rh 'fill(.ultraThinMaterial)' --include='*.swift' . | wc -l | tr -d ' ')" = 2 ] \
   && echo "$GCSEG" | grep -qF 'control ? T.glassControlTint' \
   && echo "$GCSEG" | grep -qF ': T.glassTint)'; then
  ok "GL80-1 玻璃栈单点（Material 恰 2 处 + GlassCard 三元分派罩层）"
else
  bad "GL80-1 玻璃栈单点漂移（material=$(grep -rh 'fill(.ultraThinMaterial)' --include='*.swift' . | wc -l | tr -d ' '))"
fi
# GL80-2 罩层值（用户 2026-11-28 透出再改判）：
# 三档统一目标透出 16%（废止初改判 50/40/45 分
# 档与 parity 26/10/16），按补偿式 t = 1 −
# 0.16/(1−m)（m 浅 0.60 / 暗 0.65）反推：浅
# 0.60、暗 ≈0.543，三档同值；合成透出 16% 在
# 面纱上限（40%/35%）内、无钳制。三代旧值 dynA
# 全串零残留：parity 补偿代（0.35/0.55、0.75/
# 0.88、0.60/0.83）、照抄代（0.74/0.86、0.90/
# 0.96）、初改判钳 0 代（0.0/0.0 三档）回潮任
# 一即红（照抄代回潮 = 合成 ≥0.92 读作实色）。
if grep -qF 'dynA(0xFFFFFF, 0.60, 0x202024, 0.543)' "$TOKENS" \
   && grep -qF 'dynA(0xFFFFFF, 0.60, 0x38383C, 0.543)' "$TOKENS" \
   && grep -qF 'dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.543)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.35, 0x202024, 0.55)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.75, 0x38383C, 0.88)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.60, 0x1C1C1E, 0.83)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.74, 0x202024, 0.86)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.90, 0x38383C, 0.96)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.0, 0x202024, 0.0)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.0, 0x38383C, 0.0)' "$TOKENS" \
   && ! grep -qF 'dynA(0xFFFFFF, 0.0, 0x1C1C1E, 0.0)' "$TOKENS"; then
  ok "GL80-2 罩层再改判值三档在位（统一透出 16%、t 浅 0.60 / 暗 0.543）+ 三代旧值清零"
else
  bad "GL80-2 罩层值漂移（补偿式见 GlassCard 注释）"
fi
# GL80-3 浮层入栈：OverlayCard 本体含 Material +
# glassOverlayTint；旧实色令牌 overlayBg 定义与
# 消费零残留（沿革注释提及旧名不在此列）。
OCSEG=$(awk '/^struct OverlayCard/,/^extension View/' "$TOKENS")
if echo "$OCSEG" | grep -qF '.fill(.ultraThinMaterial)' \
   && echo "$OCSEG" | grep -qF 'T.glassOverlayTint' \
   && [ "$(grep -rh 'T\.overlayBg' --include='*.swift' . | wc -l | tr -d ' ')" = 0 ] \
   && ! grep -qF 'static var overlayBg' "$SRC" \
   && ! grep -qF 'static var overlayBg' "$TOKENS"; then
  ok "GL80-3 浮层入玻璃栈 + overlayBg 清零"
else
  bad "GL80-3 浮层形态漂移（OverlayCard 未入栈或 overlayBg 残留）"
fi
# GL80-4 手写玻璃填充清零：罩层令牌的消费点全 App
# 恰 GlassCard 三元 1 处；任何 .background/.fill 直
# 填罩层（无材质层的近似玻璃）零残留。
if [ "$(grep -rh 'T\.glassControlTint' --include='*.swift' . | wc -l | tr -d ' ')" = 1 ] \
   && ! grep -rqF 'background(T.glassControlTint' --include='*.swift' . \
   && ! grep -rqF '.fill(T.glassTint)' --include='*.swift' .; then
  ok "GL80-4 手写罩层填充清零（消费单点 = GlassCard）"
else
  bad "GL80-4 手写罩层填充残留（glassControlTint 消费=$(grep -rh 'T\.glassControlTint' --include='*.swift' . | wc -l | tr -d ' '))"
fi

echo

echo "[81] 诊断归档日期卡片（feat_diag_archive_date_cards：一行一卡 + 右侧当日总计 Fmt.count 紧缩单点；组号沿革：本组原锁胶囊几何（fix_diag_archive_capsule），2026-11-29 用户改判日期卡片、同组改判续锁，与 Web §26 同步）"
# DC81-1 日期卡片形态（作用域 = DiagView 段）：
# ① 历史节后归档块走 VStack(spacing: 8) 纵列、
# 胶囊流 FlowLayout 在本段零残留；② 块内点入
# route = .archive(idx) 恰一、计数 Fmt.count(
# arch.entries.count) 恰一（与 route 同 idx 同
# arch——右侧计数与当日明细恒等为构造性成立）、
# 日期 Text(arch.stamp) 恰一；③ 卡面 glassCard
# (Radius.panelS) 恰一、内距 16/12 各恰一、胶囊
# 面 glassControl(Radius.pill) 与横距 18 在块内
# 零残留。
# DC81-2 格式器单点：Fmt 段内 static func count
# 恰一，式含阈值 10_000、整数式 (n * 10 + 500)
# / 1000、模板 "\(t / 10).\(t % 10)k"（空白归一
# 后判）；Fmt.count( 消费恰一（归档卡；拆分
# B4 后 Fmt 与 DiagView 分居两文件，改判两文
# 件合计恰一）。
# 边界值行为由 Web 同式 count_label 的 Rust 测
# 试逐值守（两端同式同值、§26 锁测试表在位）。
DC81OUT=$(python3 - "$DIAG" "$DIAGVIEW" <<'PYEOF'
import re, sys
# 沿革：拆分 B4 后 DiagView 段迁 $DIAGVIEW、
# Fmt 段迁 $DIAG——DiagView 段改自 src（=
# $DIAGVIEW）取、格式器段改自 diag 取、消费
# 计数两文件合计（锁内容不变）。
diag = open(sys.argv[1], encoding="utf-8").read()
src = open(sys.argv[2], encoding="utf-8").read()
problems = []
a = src.find("struct DiagView")
b = src.find("struct DiagLogPage", a)
seg = src[a:b] if a >= 0 and b > a else ""
if not seg:
    problems.append("DiagView segment missing")
    block = ""
else:
    if "FlowLayout" in seg:
        problems.append("capsule FlowLayout residue in DiagView")
    h = seg.find('Lang.t("diag.history")')
    f = seg.find("VStack(spacing: 8)", h) if h >= 0 else -1
    if f < 0:
        problems.append("archive VStack(spacing: 8) missing")
        block = ""
    else:
        block = seg[f:f + 1500]
if block:
    flat = re.sub(r"\s+", "", block)
    if block.count("ui.route = .archive(idx)") != 1:
        problems.append("route .archive(idx) count != 1")
    if flat.count("Fmt.count(arch.entries.count)") != 1:
        problems.append("Fmt.count(arch.entries.count) != 1")
    if block.count("Text(arch.stamp)") != 1:
        problems.append("Text(arch.stamp) count != 1")
    if block.count(".glassCard(radius: Radius.panelS)") != 1:
        problems.append("glassCard panelS count != 1")
    if block.count(".padding(.horizontal, 16)") != 1:
        problems.append("horizontal padding 16 count != 1")
    if block.count(".padding(.vertical, 12)") != 1:
        problems.append("vertical padding 12 count != 1")
    if ".glassControl(radius: Radius.pill)" in block:
        problems.append("capsule glassControl pill residue")
    if ".padding(.horizontal, 18)" in block:
        problems.append("capsule padding 18 residue")
fa = diag.find("enum Fmt {")
fb = diag.find("\n}\n", fa)
fseg = diag[fa:fb] if fa >= 0 and fb > fa else ""
if not fseg:
    problems.append("Fmt segment missing")
else:
    if fseg.count("static func count(") != 1:
        problems.append("Fmt.count definition count != 1")
    fflat = re.sub(r"\s+", "", fseg)
    if "n<10_000" not in fflat:
        problems.append("Fmt.count threshold 10_000 missing")
    if "(n*10+500)/1000" not in fflat:
        problems.append("Fmt.count integer formula missing")
    if '"\\(t/10).\\(t%10)k"' not in fflat:
        problems.append("Fmt.count template missing")
if diag.count("Fmt.count(") + src.count("Fmt.count(") != 1:
    problems.append("Fmt.count( consumers != 1")
if problems:
    print("DC81 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("DC81 OK")
PYEOF
)
if [ "$DC81OUT" = "DC81 OK" ]; then
  ok "DC81 归档日期卡片纵列（一行一卡/右计数与明细同源）+ Fmt.count 紧缩单点（阈值/整数式/模板）"
else
  bad "DC81 归档日期卡片形态漂移（纵列/计数同源/格式器单点）：$DC81OUT"
fi

echo "[82] 桥最近调用一卡式（refactor_bridge_calls_one_card：整卡包全部记录 + 卡内裸行平铺 + 与诊断页当天日志卡同式内滚 + BC82-4 滚动指示器隐藏 + BC82-6 指示器贴卡右内缘结构 + BC82-5 当天卡滚动指示器隐藏 + BC82-7 当天卡指示器贴卡右内缘结构；沿革：本组原锁独立小卡卡片式（fix_bridge_recent_calls_cards）与量测派生高度（fix_bridge_calls_safearea），用户 2026-11-29 改判后整组改判）"
# BC82-1 一卡构造（作用域 = MomentBridgeSettings
# 最近调用块：标题键 → settingsContentFrame）：①
# 整卡 .glassCard(Radius.panel) 恰一处且块内
# glassCard 总数恰一（无第二张面）；② 卡内普通
# 内滚 ScrollView 恰一处 + LazyVStack 恰一处
# （当天卡同式：只建可见行）；③ 高上限走
# .frame(maxHeight:) + 限高令牌引用恰一处，字
# 面式（空白归一 UIScreen.main.bounds.height
# *0.52）块内零残留、块内无写死固定高。
# BC82-2 裸行与数据锚：① 行胶囊面 glassCard
# (Radius.panelS) 块内零残留（行无自有面、平
# 铺卡内）；② 数据面锚不变（ForEach(bridge.
# recentCalls) / 空态 bridge.no_calls 各一）。
# BC82-3 空态居中（fix_bridge_nocalls_center 口
# 径不变、随新结构入卡）：no_calls 文案锚后窗
# 口内满宽帧 + 文本居中构造在位；改回左排恰红。
# BC82-4 滚动指示器隐藏（用户 2026-11-29 截
# 图指认，fix_bridge_calls_hide_scrollbar）：
# 块内内滚带 .scrollIndicators(.hidden, axes:
# .vertical) 恰一（空白归一全串锁）；摘除或改
# 轴恰红。只锁本卡，页级外滚与诊断当天卡不在
# 本组作用域。
# BC82-6 指示器贴卡右内缘结构（用户 2026-11-29
# 补充裁定）：旧构造 ScrollView 被外层横向
# padding 16 内缩，指示器悬在内容上方、离卡右
# 缘尚有 padding 距离——改为 ScrollView 横向
# 贴满卡内宽、横向留白内移由内容栈承担：以
# .scrollIndicators 为界分块两段查——界前（内
# 容栈）.padding(.horizontal, 16) 恰一、界后
# （ScrollView 外链）.padding(.horizontal 零
# 残留且 .padding(.vertical, 14) 恰一（纵向口
# 径不变）；行视觉位置与改前逐值恒等（左右
# inset 和 = 原外层横向 padding）。还原任一
# 腿恰红。
# 同源对锁：DiagView 当天卡段字面式零残留 +
# 令牌引用恰一处、令牌定义在限高文件恰一处。
# BC82-5 诊断当天卡滚动指示器隐藏（同症同
# 修：桥页最近调用卡隐藏滚动条的同式构造普
# 查发现，当天卡同为普通内滚 + 同一限高令
# 牌）：DiagView 段内 .scrollIndicators(
# .hidden, axes: .vertical) 空白归一全串恰
# 一；摘除或改轴恰红。同段全串恰一即锁页级
# 外滚不得擅自带此声明。
# BC82-7 当天卡指示器贴卡右内缘结构（用户
# 2026-11-29 补充裁定，与桥卡 BC82-6 同式）：
# 旧构造 ScrollView 被外层 .padding(12) 全向
# 内缩，指示器悬压内容——改横向贴满卡内宽、
# 横向留白内移由内容栈承担：以当天卡
# LazyVStack → .scrollIndicators 为头窗查
# .padding(.horizontal, 12) 恰一；以
# .scrollIndicators 后 600 字为尾窗查横向/
# 全向 padding 零残留 + .padding(.vertical,
# 12) 恰一（纵向口径不变）；行视觉位置与改
# 前逐值恒等（左右 inset 和 = 原外层 padding
# 横向分量 12）。还原任一腿恰红。
# （对锁取段沿革：拆分 B4 后 DiagView 迁
# MomentDiagView.swift，第二入参改指 $DIAGVIEW，
# BC82-5/7 当天卡段同自该文件取段、锁内容不变。）
BC82OUT=$(python3 - "$BSET" "$DIAGVIEW" "$CAPF" <<'PYEOF'
import re, sys
bset = open(sys.argv[1], encoding="utf-8").read()
src = open(sys.argv[2], encoding="utf-8").read()
capf = open(sys.argv[3], encoding="utf-8").read()
problems = []
a = bset.find('Lang.t("bridge.recent_calls")')
b = bset.find(".settingsContentFrame()", a)
block = bset[a:b] if a >= 0 and b > a else ""
if not block:
    problems.append("recent-calls block missing")
else:
    if block.count("ScrollView {") != 1:
        problems.append("inner ScrollView != 1")
    if block.count("LazyVStack") != 1:
        problems.append("LazyVStack != 1")
    if block.count("CappedScrollMetrics.cardListCap") != 1:
        problems.append("cap token reference != 1")
    if ".frame(maxHeight:" not in block:
        problems.append("maxHeight cap frame missing")
    flat = re.sub(r"\s+", "", block)
    if flat.count(".scrollIndicators(.hidden,axes:.vertical)") != 1:
        problems.append("scroll indicators hidden(vertical) != 1")
    si = block.find(".scrollIndicators(")
    headf = re.sub(r"\s+", "", block[:si]) if si >= 0 else ""
    tailf = re.sub(r"\s+", "", block[si:]) if si >= 0 else ""
    if headf.count(".padding(.horizontal,16)") != 1:
        problems.append("content-stack horizontal inset inside ScrollView != 1")
    if ".padding(.horizontal" in tailf:
        problems.append("outer horizontal padding residue on ScrollView chain")
    if tailf.count(".padding(.vertical,14)") != 1:
        problems.append("outer vertical padding 14 != 1")
    if flat.count("UIScreen.main.bounds.height*0.52") != 0:
        problems.append("height formula residue in block")
    if ".frame(height:" in block:
        problems.append("fixed height frame in block")
    da = src.find("struct DiagView")
    db = src.find("struct DiagLogPage", da)
    dseg = src[da:db] if da >= 0 and db > da else ""
    dflat = re.sub(r"\s+", "", dseg)
    if dflat.count("UIScreen.main.bounds.height*0.52") != 0:
        problems.append("Diag log card formula residue")
    if dseg.count("CappedScrollMetrics.cardListCap") != 1:
        problems.append("Diag cap token count != 1")
    if dflat.count(".scrollIndicators(.hidden,axes:.vertical)") != 1:
        problems.append("Diag today-card scroll indicators hidden(vertical) != 1")
    dsi = dseg.find(".scrollIndicators(")
    dlz = dseg.find("LazyVStack")
    dheadf = re.sub(r"\s+", "", dseg[dlz:dsi]) \
        if dlz >= 0 and dsi > dlz else ""
    dtailf = re.sub(r"\s+", "", dseg[dsi:dsi + 600]) \
        if dsi >= 0 else ""
    if dheadf.count(".padding(.horizontal,12)") != 1:
        problems.append("Diag today-card content-stack horizontal inset != 1")
    if ".padding(.horizontal" in dtailf \
            or ".padding(12)" in dtailf:
        problems.append("Diag today-card outer horizontal/all padding residue")
    if dtailf.count(".padding(.vertical,12)") != 1:
        problems.append("Diag today-card outer vertical padding 12 != 1")
    cflat = re.sub(r"\s+", "", capf)
    if cflat.count("UIScreen.main.bounds.height*0.52") != 1:
        problems.append("cap formula definition count != 1")
    if block.count(".glassCard(radius: Radius.panel)") != 1:
        problems.append("single-card glassCard(panel) != 1")
    if block.count(".glassCard(") != 1:
        problems.append("glassCard total in block != 1")
    if block.count(".glassCard(radius: Radius.panelS)") != 0:
        problems.append("capsule row face residue")
    if block.count("ForEach(bridge.recentCalls)") != 1:
        problems.append("ForEach(bridge.recentCalls) count != 1")
    if block.count('Lang.t("bridge.no_calls")') != 1:
        problems.append("empty-state no_calls count != 1")
    ni = block.find('Lang.t("bridge.no_calls")')
    nwin = re.sub(r"\s+", "", block[ni:ni + 350]) \
        if ni >= 0 else ""
    if "multilineTextAlignment(.center)" not in nwin \
            or ".frame(maxWidth:.infinity)" not in nwin:
        problems.append("empty-state no_calls not centered")
if problems:
    print("BC82 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BC82 OK")
PYEOF
)
if [ "$BC82OUT" = "BC82 OK" ]; then
  ok "BC82-1/2/3/4/5/6/7 最近调用一卡式（整卡 panel + 卡内裸行 + 普通内滚/惰性行栈 + 上限令牌单点与当天卡同源 + 数据面锚不变 + 空态卡内居中 + 滚动指示器隐藏 + 贴卡右内缘结构 + 当天卡滚动指示器隐藏 + 当天卡贴卡右内缘结构）"
else
  bad "BC82 最近调用呈现漂移（一卡构造/裸行/上限令牌/数据锚/空态居中/指示器隐藏/贴边结构/当天卡指示器隐藏/当天卡贴边结构）：$BC82OUT"
fi

echo "[83] 卡片编辑态选图换面（fix_card_edit_image_transitions：换图不断画 / 加图直达 / 换面过渡单点 / 占位令牌；组号沿革：本线自带 [82] IX82，0.9.70 合并时 BC82 先到留 [82]、本组改号 [83] IX83）"
# IX83-1 保留语义（机制级）：ImageLoader 段内
# 清图赋值零残留——reload 期已发布图保留至
# deliver 替换；缓存直达行（IMG reload cache）
# 与探针调用在位。负对照：reload 分支回填清
# 图行即红本条。拆分 B6 沿革：取段源随
# ImageLoader 迁 $MDEC 改指（段界锚不变）。
# 探针演进改判（fix_img_skeleton_audit）：
# 直达探针字面随单点迁 probeImage（两层探
# 针，见 [84] 改判注），在位不变量不变。
IXSEG=$(sed -n '/^final class ImageLoader/,/^\/\/\/ 自检读面用图主色调/p' "$MDEC")
if [ "$(printf '%s' "$IXSEG" | grep -c 'image = nil')" = 0 ] \
   && printf '%s' "$IXSEG" | grep -qF 'MediaDecode.probeImage(' \
   && printf '%s' "$IXSEG" | grep -qF 'IMG reload cache'; then
  ok "IX83-1 换图保留（loader 段清图 0 + 缓存直达探针/Diag 行在位）"
else
  bad "IX83-1 换图保留漂移（清图=$(printf '%s' "$IXSEG" | grep -c 'image = nil') 探针=$(printf '%s' "$IXSEG" | grep -cF 'MediaDecode.probeImage(')）"
fi
# IX83-2 预热单点：putAttachment 成功路恰一处
# prime 调用 + MediaDecode 内 prime/cachedImage
# 定义各一 + prime 的 SVG 跳过守卫在位。拆分
# B6 沿革：定义面与 IXPRIME 取段随媒体解码
# 族迁 $MDEC 改指；写入侧 prime 调用点仍在
# $SRC（Library 段）不动。
# 拆分 B12 沿革：写入侧 prime 调用点随
# Library 段迁 MomentLibrary.swift，该计数
# 腿改指 $LIBRARY（恰 1 不变）。
IXPRIME=$(awk '/static func prime\(fileId/,/^    }$/' "$MDEC")
if [ "$(grep -cF 'MediaDecode.prime(fileId: id, data: data)' "$LIBRARY")" = 1 ] \
   && [ "$(grep -cF 'static func prime(fileId:' "$MDEC")" = 1 ] \
   && [ "$(grep -cF 'static func cachedImage(' "$MDEC")" = 1 ] \
   && printf '%s' "$IXPRIME" | grep -qF 'isSvgData(data)'; then
  ok "IX83-2 加图预热单点（写入侧 prime 恰一 + 定义/SVG 守卫在位）"
else
  bad "IX83-2 预热单点漂移（调用=$(grep -cF 'MediaDecode.prime(fileId: id, data: data)' "$SRC") 定义=$(grep -cF 'static func prime(fileId:' "$MDEC")）"
fi
# IX83-3 像素换面单点：交叉淡化全文件恰一处且
# 在 AnimImageView 段内（块内图面唯一承载）+
# 时长 0.2 与既有 easeInOut 一族同值。拆分
# B6 沿革：取段源与全文件计数随 AnimImage-
# View 迁 $MDEC 改指（恰 1 不变）。
IXANIM=$(sed -n '/^struct AnimImageView/,/^final class/p' "$MDEC")
if [ "$(grep -cF 'transitionCrossDissolve' "$MDEC")" = 1 ] \
   && printf '%s' "$IXANIM" | grep -qF 'transitionCrossDissolve' \
   && printf '%s' "$IXANIM" | grep -qF 'duration: 0.2'; then
  ok "IX83-3 像素交叉淡化单点（AnimImageView 内恰一 + 0.2）"
else
  bad "IX83-3 交叉淡化漂移（全文件=$(grep -cF 'transitionCrossDissolve' "$MDEC")）"
fi
# IX83-4 几何换面动画三面：ItemImageView 与
# ImageBlockView 各有 swapID 键 + .animation
# 挂接、ImgTextBlockView 图区以图身份为键挂接
# ——高随图比的三面落图不跳变；定高面不在此列。
# （取段沿革：拆分 B9 后 ImgTextBlockView 随
# 块视图余族迁 MomentBlockViews.swift 且居
# 文件尾，IXIT 改自 $BVIEWS 取段至文件尾，
# 锁内容不变。）
# IX 取段沿革：拆分 B16 后 ItemImageView/
# ImageBlockView 随段 8 迁 $IMGV，两取段
# 改指（段界锚不变）。
IXITEM=$(sed -n '/^struct ItemImageView/,/^struct [A-Z]/p' "$IMGV")
IXBLOCK=$(sed -n '/^struct ImageBlockView/,/^struct [A-Z]/p' "$IMGV")
IXIT=$(sed -n '/^struct ImgTextBlockView/,/^struct [A-Z]/p' "$BVIEWS")
if [ "$(grep -cF 'private var swapID' "$IMGV")" = 2 ] \
   && printf '%s' "$IXITEM" | grep -qF 'value: swapID' \
   && printf '%s' "$IXBLOCK" | grep -qF 'value: swapID' \
   && printf '%s' "$IXIT" | grep -qF '.map(ObjectIdentifier.init)'; then
  ok "IX83-4 几何换面动画三面（swapID ×2 + 图文图区身份键）"
else
  bad "IX83-4 换面动画漂移（swapID=$(grep -cF 'private var swapID' "$SRC")）"
fi
# IX83-5 占位令牌（沿革：初版锁 T.fillSubtle
# 在位——fix_card_skeleton_face_color 改判占
# 位面引卡面变量后随迁：占位支引 T.contentBg、
# fillSubtle 段内退场、旧散写值仍零残留；占位
# 面全域单点锁见 [89] SK89）。
if printf '%s' "$IXITEM" | grep -qF '.fill(T.contentBg)' \
   && [ "$(printf '%s' "$IXITEM" | grep -cF '.fill(T.fillSubtle)')" = 0 ] \
   && [ "$(printf '%s' "$IXITEM" | grep -cF 'Color.secondary.opacity(0.15)')" = 0 ]; then
  ok "IX83-5 占位面令牌（卡面变量 contentBg 在位 + fillSubtle/散写清零）"
else
  bad "IX83-5 占位面漂移（contentBg=$(printf '%s' "$IXITEM" | grep -cF '.fill(T.contentBg)') fillSubtle=$(printf '%s' "$IXITEM" | grep -cF '.fill(T.fillSubtle)') 散写=$(printf '%s' "$IXITEM" | grep -cF 'Color.secondary.opacity(0.15)')）"
fi


echo "[84] 图片重进骨架闪根治（fix_image_card_skeleton_flash：解码缓存同步探查直达 / SVG 光栅回存 / 注册面 viaCache 机制键 + EDT-62 场景；组号沿革：本线自带 [82] SF82，0.9.70 合并时 BC82/IX83 先到、本组改号 [84] SF84）"
# SF84-1/2/3 派生普查（python 计点为零、不入
# [73] 棘轮存量，同 [81] 组纪律）：管线三件——
# ① MediaDecode 同步探查（只查缓存、无解码/
# 取字节）+ 回存在位；② ImageLoader.load 内
# 探查点先于两条异步派发（全局队列取字节 /
# URLSession）；③ publish 的 SVG 支回存恰一
# 处且在光栅调用之后。拆分 B6 沿革：管线
# 三件随媒体解码族迁 $MDEC，python 入参改
# 指（段锚与计数口径不变）。探针演进改判
# （fix_img_skeleton_audit）：同步探查单点
# 自 cachedImage 迁 probeImage（两层纯读：
# 会话驻留 + 共享缓存），cachedImage 降薄
# 包装、loader 咨询点随迁——①的纯度判据与
# ②的探查调用字面随单点迁移，机制不变量
# （同步纯读先于异步派发）逐字不变。
SF84OUT=$(python3 - "$MDEC" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
a = src.find("enum MediaDecode")
b = src.find("/// 块内动图承载", a)
md = src[a:b] if a >= 0 and b > a else ""
if not md:
    problems.append("MediaDecode segment missing")
else:
    if "static func cachedImage(" not in md:
        problems.append("cachedImage probe missing")
    if "static func store(" not in md:
        problems.append("store missing")
    # 探针单点演进改判（fix_img_skeleton_
    # audit）：纯缓存读单点自 cachedImage 迁
    # probeImage（两层：驻留 pinImages 先行、
    # 共享缓存次之），cachedImage 降为薄包
    # 装（prefetch/场景的既有咨询面逐字不
    # 变）；纯度判据随单点迁 probeImage 体。
    ci = md.find("static func cachedImage(")
    if ci >= 0:
        cend = md.find("\n    static func", ci + 10)
        cbody = md[ci:cend if cend > ci else len(md)]
        if "probeImage(" not in cbody:
            problems.append("cachedImage does not "
                            "delegate to probeImage")
    pi = md.find("static func probeImage(")
    if pi < 0:
        problems.append("probeImage missing")
    else:
        pend = md.find("\n    static func", pi + 10)
        pbody = md[pi:pend if pend > pi else len(md)]
        if "cache.object(forKey:" not in pbody:
            problems.append("probe does not read cache")
        if "pinImages[ck]" not in pbody:
            problems.append("probe does not read pin layer")
        if "decode(" in pbody or "attachmentData" in pbody:
            problems.append("probe decodes or fetches (not sync)")
a = src.find("final class ImageLoader")
b = src.find("/// 自检读面用图主色调", a)
ld = src[a:b] if a >= 0 and b > a else ""
if not ld:
    problems.append("ImageLoader segment missing")
else:
    p = ld.find("MediaDecode.probeImage(")
    g = ld.find("DispatchQueue.global(qos: .userInitiated).async")
    u = ld.find("URLSession.shared.dataTask")
    if p < 0:
        problems.append("loader probe call missing")
    else:
        if not (g > p and u > p):
            problems.append("probe not before async dispatch")
    if "viaCache = true" not in ld:
        problems.append("viaCache mark missing in loader")
    pa = ld.find("private func publish(")
    pb = ld.find("private func deliver(", pa)
    pub = ld[pa:pb] if pa >= 0 and pb > pa else ""
    if not pub:
        problems.append("publish segment missing")
    else:
        r = pub.find("SvgRasterizer.shared.rasterize")
        s = pub.find("MediaDecode.store(")
        if r < 0 or s < 0 or s < r:
            problems.append("svg store missing or before rasterize")
    if src.count("MediaDecode.store(") != 1:
        problems.append("MediaDecode.store( count != 1")
if problems:
    print("SF84 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SF84 OK")
PYEOF
)
if [ "$SF84OUT" = "SF84 OK" ]; then
  ok "SF84-1/2/3 管线单点：同步探查（纯缓存读）先于异步派发 + SVG 回存恰一处"
else
  bad "SF84-1/2/3 图片直达管线漂移：$SF84OUT"
fi
# SF84-4 注册面与场景：viaCache 键三面在位
# （item/block/imgtext）+ image.imgtext 面新
# 设 + EDT-62 场景登记。
# （普查源沿革：拆分 B9 后 image.imgtext 面
# 随 ImgTextBlockView 迁 MomentBlockViews
# .swift，普查源扩为 $SRC+$BVIEWS 拼接，
# 计数期望不变。）
SF84BOUT=$(python3 - "$SRC" "$UITEST" "$BVIEWS" "$IMGV" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
problems = []
if src.count('"viaCache"') < 3:
    problems.append("viaCache surface keys < 3")
if '"image.imgtext"' not in src:
    problems.append("image.imgtext surface missing")
if "image_reentry_cache_direct" not in uit:
    problems.append("scenario not registered")
if "UITestScenarioImageReentry" not in uit:
    problems.append("scenario impl missing")
if problems:
    print("SF84-4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SF84-4 OK")
PYEOF
)
if [ "$SF84BOUT" = "SF84-4 OK" ]; then
  ok "SF84-4 注册面 viaCache 三面 + image.imgtext 面 + EDT-62 场景登记"
else
  bad "SF84-4 注册面/场景漂移：$SF84BOUT"
fi

echo "[85] 图区点按矩阵根治（fix_image_area_tap_matrix + fix_image_edit_gate_uniform：图面命中/分流收口共享构件单点 + 添加门禁全图面统一 + 四态共用 + 分支自带手势零残留 + EDT-65 点按矩阵场景）"
# TM85 普查（python 计点为零、不入 [73] 棘轮
# 存量，同 [81]/[84] 组纪律）：① 共享构件单
# 点——MomentImageFace.swift 内分流纯函数
# resolve、命中修饰器 ImageFaceHit（content-
# Shape 与 onTapGesture 全文件各恰 1、只在
# 修饰器体内）、六面入口各恰 1 定义、点按留
# 痕单点；② 各面根调用点——主文件 .image-
# FaceHit( 恰 7 且按 struct 归属 {ImageBlock-
# View 1, ImgTextBlockView 2, GalleryBlock-
# View 3, AttachmentBlockView 1}；③ 零残留
# ——各面段内自带 .onTapGesture 计数恒等旧
# 非图面手势存量 {ImageBlockView 0, ImgText-
# BlockView 1（textLabel）, GalleryBlockView
# 1（删项角标）, AttachmentBlockView 1（文
# 件行）}、replaceImageBlockId 直赋在主文件
# 恒 0（收口新文件入口恰 2）、旧图文行本地
# 分流 tapImageArea 恒 0；④ 场景与驱动同
# 体——EDT-65 场景 24 腿 + blockRow 四图面
# 动作登记。负对照：摘修饰器 contentShape
# → TM85-1 红；任一面恢复自带 onTapGesture
# → TM85-3 红（见批报告）。
# fix_image_edit_gate_uniform 沿革（用户
# 2026-11-29 改判）：添加/更新图片统一门禁
# ——resolve 二谓词体形锁（.picker 恒只在卡
# 编辑支、非编辑支恒 hasSource ? .page :
# .none、旧例外谓词 emptyOpensPicker 零残
# 留）；场景 image_empty_normal 改判 .none
# （图块常态空态直达选图器的旧例外腿退役、
# 其余 23 腿逐值不变）；空态文案统一锁（原
# 生三面非编辑态只引新键 media.edit_add_
# hint、旧引导键 add_image_hint/gallery_
# add_hint 在原生与 Web 消费面零残留、五包
# 语言键新键在位旧键已删）。负对照：resolve
# 非编辑支改回任一 picker 路径 → 体形锁红；
# 任一面文案改回旧键 → 文案锁红（见批报告）。
# 段界锚沿革（拆分 B7）：令牌族迁出后 ImgText-
# BlockView 段尾锚由 struct HeightCappedLayout
# 改 extension MemoItem（段内计数期望不变：
# 迁出段内 imageFaceHit/onTapGesture 恒零）。
# 沿革（拆分 B9）：块视图余族迁 MomentBlock-
# Views.swift——普查源扩为 $SRC+$BVIEWS 拼
# 接（四面段归属与全文件计数期望不变；
# ImgText 段尾锚 extension MemoItem 在拼接
# 序中位于段前、seg 抽至拼接尾 = 段本体）。
# 沿革（拆分 B13）：编辑器视图族迁 Moment-
# EditorView.swift——普查源再扩 $SRC+
# $BVIEWS+$EVIEW 拼接；ImgText 段尾锚随之
# 改判 $EVIEW 首声明 struct CardEditSheets
# （段本体口径不变：锚前仅新文件头注释与
# import 行、计数模式恒零）。
TM85OUT=$(python3 - "$SRC" "$FACE" "$UITEST" "$BVIEWS" "$EVIEW" "$IMGV" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read() \
    + open(sys.argv[5], encoding="utf-8").read() \
    + open(sys.argv[6], encoding="utf-8").read()
face = open(sys.argv[2], encoding="utf-8").read()
uit = open(sys.argv[3], encoding="utf-8").read()
bad = []
# ① 共享构件单点
for sym in ["enum ImageFaceRoute",
            "static func resolve(cardEditing:",
            "struct ImageFaceHit",
            "func imageFaceHit",
            "func logFaceTap"]:
    if face.count(sym) != 1:
        bad.append(f"face symbol {sym} x{face.count(sym)}")
# 统一门禁体形锁：resolve 函数体内 .picker
# 恒恰 1（只在卡编辑支）、非编辑支恒
# hasSource ? .page : .none、旧例外谓词零残留。
rseg = face.split("static func resolve(", 1)[1] \
    .split("\n    }", 1)[0] \
    if "static func resolve(" in face else ""
if rseg.count(".picker") != 1:
    bad.append(f"resolve picker branches x{rseg.count('.picker')} != 1")
if "hasSource ? .page : .none" not in rseg:
    bad.append("resolve non-edit branch drift")
if "emptyOpensPicker" in face:
    bad.append("emptyOpensPicker exception residue")
if face.count(".contentShape(") != 1:
    bad.append(f"face contentShape x{face.count('.contentShape(')}")
if face.count(".onTapGesture(") != 1:
    bad.append(f"face onTapGesture x{face.count('.onTapGesture(')}")
for fn in ["tapImageBlockFace", "tapImgTextFace",
           "tapGalleryTileFace", "tapGalleryEmptyFace",
           "tapGalleryAddFace", "tapAttachmentFace"]:
    if face.count("func " + fn + "(") != 1:
        bad.append(f"entry {fn} def x{face.count('func ' + fn + '(')}")
if "IMG face tap" not in face:
    bad.append("face tap Diag line missing")
# ② 各面根调用点（按 struct 段归属）
def seg(text, a, b):
    return text.split(a, 1)[1].split(b, 1)[0]
segs = {
    "ImageBlockView": seg(src, "struct ImageBlockView",
                          "struct PhotoPicker"),
    "ImgTextBlockView": seg(src, "struct ImgTextBlockView",
                            "struct CardEditSheets"),
    "GalleryBlockView": seg(src, "struct GalleryBlockView",
                            "struct GalleryTileDropDelegate"),
    "AttachmentBlockView": seg(src, "struct AttachmentBlockView",
                               "struct ImgTextBlockView"),
}
want_hit = {"ImageBlockView": 1, "ImgTextBlockView": 2,
            "GalleryBlockView": 3, "AttachmentBlockView": 1}
for k, s in segs.items():
    n = s.count(".imageFaceHit(")
    if n != want_hit[k]:
        bad.append(f"{k} imageFaceHit x{n} != {want_hit[k]}")
if src.count(".imageFaceHit(") != 7:
    bad.append(f"src imageFaceHit total x{src.count('.imageFaceHit(')}")
# ③ 零残留（自带手势计数 = 非图面存量）
tap_pat = re.compile(r"\.onTapGesture ?\{|\.onTapGesture\(")
want_tap = {"ImageBlockView": 0, "ImgTextBlockView": 1,
            "GalleryBlockView": 1, "AttachmentBlockView": 1}
for k, s in segs.items():
    n = len(tap_pat.findall(s))
    if n != want_tap[k]:
        bad.append(f"{k} own onTapGesture x{n} != {want_tap[k]}")
if src.count("replaceImageBlockId = block.id") != 0:
    bad.append("src replaceImageBlockId direct assign residue")
if face.count("replaceImageBlockId = block.id") != 2:
    bad.append("face replaceImageBlockId assign != 2")
if "tapImageArea" in src:
    bad.append("tapImageArea residue")
# ④ 场景与驱动同体
if uit.count("out.append(leg(") != 24:
    bad.append(f"matrix legs x{uit.count('out.append(leg(')} != 24")
# 门禁改判腿锁：image_empty_normal 期望恒
# .none（旧直达腿退役的锚）。
ileg = uit.split('"image_empty_normal"', 1)[1] \
    .split("out.append(leg(", 1)[0] \
    if '"image_empty_normal"' in uit else ""
if "expect: .none" not in ileg:
    bad.append("image_empty_normal leg not none")
# 空态文案统一锁：原生四面引新键（图块/图
# 文卡/图文行/画廊空瓦各 1）、旧引导键在原
# 生与 Web 消费面零残留；五包新键在位、旧
# 键已删。改判沿革：原锁三面——图文行图半
# 旧形态只有图标、无文案，本锁与构成普查同
# 盲；fix_image_empty_state_overlap 补齐行
# 形态文案后改判四面，计数机制不变。
import os, json as _json
if src.count("media.edit_add_hint") != 4:
    bad.append(f"src edit_add_hint x{src.count('media.edit_add_hint')} != 4")
for old in ["media.add_image_hint",
            "media.gallery_add_hint"]:
    if old in src:
        bad.append(f"src old hint key residue {old}")
webroot = os.path.join(os.path.dirname(
    os.path.abspath(sys.argv[1])), "..", "..", "web")
try:
    blocks_rs = open(os.path.join(
        webroot, "src", "blocks.rs"),
        encoding="utf-8").read()
    if blocks_rs.count("media.edit_add_hint") != 2:
        bad.append("web edit_add_hint != 2")
    for old in ["media.add_image_hint",
                "media.gallery_add_hint"]:
        if old in blocks_rs:
            bad.append(f"web old hint key residue {old}")
    for lf in ["zh-CN", "en-US", "zh-TW",
               "ja-JP", "ko-KR"]:
        pack = _json.load(open(os.path.join(
            webroot, "lang", lf + ".json"),
            encoding="utf-8"))
        if "media.edit_add_hint" not in pack:
            bad.append(f"lang {lf} missing edit_add_hint")
        for old in ["media.add_image_hint",
                    "media.gallery_add_hint"]:
            if old in pack:
                bad.append(f"lang {lf} old key {old} not removed")
except OSError as e:
    bad.append(f"web/lang read fail {e}")
for sym in ['name: "image_area_tap_matrix"',
            "case tapMatrix",
            "enum UITestScenarioTapMatrix"]:
    if sym not in uit:
        bad.append(f"uitest missing {sym}")
brow = seg(src, "struct BlockRow", "struct EditorView")
for act in ['"tapFace"', '"tapTile"',
            '"tapEmptyTile"', '"tapAddBar"']:
    if act not in brow:
        bad.append(f"blockRow action missing {act}")
print("TM85 census: " + ("OK" if not bad
      else "DRIFT: " + "; ".join(bad)))
sys.exit(1 if bad else 0)
PYEOF
)
TM85CODE=$?
echo "$TM85OUT" | sed 's/^/  /'
if [ "$TM85CODE" = 0 ]; then
  ok "TM85-1/2/3/5 图面单点普查（构件/六入口/门禁体形/各面根 7 调用/自带手势零残留/矩阵场景 24 腿 + 驱动四动作/文案统一锁）"
else
  bad "TM85 图面单点普查漂移（见上 TM85 行）"
fi
# TM85-4 构建接线：新文件全遍登记（34 遍次
# 级输入 + 自有 primary 遍 = 35）+ image-
# face.o 恰 2（自有遍产出 + 主链接行）。沿
# 革：fix_bridge_calls_safearea 增 capped-
# scroll primary 遍后全文件计数 35 → 36；
# refactor_godfile_split 第一步增 weather
# primary 遍后 36 → 37（各计数锁同批改判）。
if [ "$(grep -c 'MomentImageFace.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'imageface.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentImageFace.swift"' "$SH"; then
  ok "TM85-4 图面文件构建接线（69 遍 + imageface.o ×2 + primary 在位）"
else
  bad "TM85-4 构建接线漂移（Face=$(grep -c 'MomentImageFace.swift' "$SH") o=$(grep -c 'imageface.o' "$SH")）"
fi

echo "[86] 卡编辑态蓝框三轴（fix_card_edit_chrome_lifecycle，0.9.71 组版改号：同心派生单点 / 出现谓词单点 / 退出接线全集 + EDT-66 场景；拾起框 LiftFrame 逐字不动、本组只断言其在位）"
# CE86-1/2 几何与谓词单点（python 计点）：EditStroke
# 同心派生在位、手写半径表零残留；isCardEditing 谓
# 词单点、消费面裸读 cardEditBlockId == block.id
# 零残留；进入经 cardMenuEditAction → enterCardEdit
# 单点（含 musicCard 即时分支）。0.9.71 组版改判：
# 谓词普查面扩为双文件（主文件 + MomentImageFace）
# ——点按矩阵线把三处旧手势消费点收口 Face 入口、
# Face 五处读面（四 resolve + logFaceTap）组版时
# 同步改走谓词，裸读零残留与消费计数按双文件合
# 计判（GA77/TM85 双文件普查同式），锁面只宽不窄。
# 沿革（拆分 B7）：EditStroke/LiftFrame 本体随
# 令牌族迁 MomentTokens.swift——四读面（定
# 义/同心派生式/offset 令牌/LiftFrame 体）
# 改读 $TOKENS，谓词与消费面仍在 $SRC/$FACE
# 不变。
# 沿革（拆分 B9）：块视图余族迁 MomentBlock-
# Views.swift——谓词消费面普查源扩为
# $SRC+$BVIEWS 拼接（消费计数与零残留期望
# 不变，锁面只宽不窄）。
# 沿革（拆分 B13）：编辑器视图族迁 Moment-
# EditorView.swift——CE86 普查源再扩
# $SRC+$BVIEWS+$EVIEW 拼接、CE86B 普查源
# 扩 $SRC+$EVIEW 拼接（BlockRow 描边/谓
# 词消费/cardMenuEditAction 与退出接线全
# 集随段同迁；计数与零残留期望不变）。
# 沿革（拆分 B14）：编辑器模型层迁 Moment-
# EditorModel.swift——CE86 普查源再扩
# +$EMODEL 拼接、CE86B 普查源扩 +$EMODEL
# 拼接（谓词本体 isCardEditing/enterCardEdit
# 与 noteRowTap/退出接线随 EditorModel 同
# 迁；计数与零残留期望不变）。

CE86OUT=$(python3 - "$SRC" "$FACE" "$TOKENS" "$BVIEWS" "$EVIEW" "$EMODEL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read() \
    + open(sys.argv[5], encoding="utf-8").read() \
    + open(sys.argv[6], encoding="utf-8").read()
face = open(sys.argv[2], encoding="utf-8").read()
tok = open(sys.argv[3], encoding="utf-8").read()
problems = []
if "struct EditStroke" not in tok:
    problems.append("EditStroke missing")
if tok.count("Radius.concentric(outer: face, inset: -offset)") != 1:
    problems.append("concentric derivation != 1")
if "static let offset: CGFloat = 3" not in tok:
    problems.append("EditStroke offset token missing")
if "EditStroke(faceRadius: editStrokeFaceRadius)" not in src:
    problems.append("overlay does not use EditStroke")
if "editRadius: CGFloat {" in src:
    problems.append("handwritten radius table residue")
if "Radius.cardL) : Radius.cardS" in src:
    problems.append("handwritten radius ternary residue")
if "if let r = liftFaceRadius { return r }" not in src:
    problems.append("face radius does not reuse lift table")
if "glassCard(radius: Radius.lift(face: faceRadius))" not in tok:
    problems.append("LiftFrame body drifted")
if "func isCardEditing(_ id: String) -> Bool" not in src:
    problems.append("predicate missing")
if src.count("cardEditBlockId == block.id") != 0 \
        or face.count("cardEditBlockId == block.id") != 0:
    problems.append("raw predicate reads residue")
if src.count("editor.isCardEditing(block.id)") \
        + face.count("isCardEditing(block.id)") < 6:
    problems.append("predicate consumers < 6")
if "func enterCardEdit(_ block: BlockState)" not in src:
    problems.append("enterCardEdit missing")
a = src.find("func cardMenuEditAction(_ block: BlockState)")
seg = src[a:a + 1600] if a >= 0 else ""
if not seg:
    problems.append("cardMenuEditAction segment missing")
else:
    if "musicCard" not in seg or "enterCardEdit(block)" not in seg:
        problems.append("menu edit action branches incomplete")
    if "editor.cardMenuBlockId = nil" not in seg:
        problems.append("menu edit action does not close menu")
if problems:
    print("CE86 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CE86 OK")
PYEOF
)
if [ "$CE86OUT" = "CE86 OK" ]; then
  ok "CE86-1/2 蓝框同心派生单点（手写表零残留）+ 出现谓词单点 + 进入单点"
else
  bad "CE86-1/2 蓝框几何/谓词漂移：$CE86OUT"
fi
# CE86-3/4 退出接线全集与场景/Web：行点按汇聚
# （手势 + 驱动面同体）、容器 tap、菜单 scrim、
# Esc、完成胶囊、删除收口、编辑行禁拖；注册面
# 回读键 + EDT-66 双场景 + Web CSS 同式规则。
CE86BOUT=$(python3 - "$SRC" "$UITEST" "$EVIEW" "$EMODEL" <<'PYEOF'
import sys, os
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
problems = []
if "func noteRowTap(_ id: String)" not in src:
    problems.append("noteRowTap missing")
if src.count("editor.noteRowTap(block.id)") < 2:
    problems.append("row tap convergence < 2 (gesture+surface)")
if "simultaneousGesture" not in src:
    problems.append("simultaneousGesture missing")
for via in ['"tap"', '"scrim"', '"esc"', '"done"', '"delete"',
            '"tapRow"']:
    if "exitCardEdit(via: %s)" % via not in src:
        problems.append("exit via %s missing" % via)
if "!editor.isCardEditing(block.id)" not in src:
    problems.append("dragAllowed predicate missing")
a = src.find("func deleteBlock(_ b: BlockState)")
b = src.find("\n    }", a)
seg = src[a:b] if a >= 0 and b > a else ""
if 'exitCardEdit(via: "delete")' not in seg:
    problems.append("deleteBlock does not close card state")
if '"cardEditBlockId": {' not in src:
    problems.append("editor.view cardEditBlockId readback missing")
if '"editStroke"' not in src or '"editRadius"' not in src:
    problems.append("row stroke readback missing")
if '"editor.cardMenu"' not in src:
    problems.append("cardMenu surface missing")
if "card_edit_chrome_lifecycle" not in uit:
    problems.append("EDT-66 scenario missing")
if "card_edit_chrome_gallery" not in uit:
    problems.append("EDT-66 gallery scenario missing")
if "UITestScenarioCardEditChrome" not in uit:
    problems.append("scenario impl missing")
css = os.path.join(os.path.dirname(os.path.abspath(
    sys.argv[1])), "..", "..", "web", "styles",
    "editor.css")
if os.path.exists(css):
    web = open(css, encoding="utf-8").read()
    if 'data-wtype="gallery"].card-editing' not in web:
        problems.append("web gallery radius rule missing")
    if ":has(.atomic-placeholder)" not in web:
        problems.append("web image placeholder rule missing")
if problems:
    print("CE86-3/4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CE86-3/4 OK")
PYEOF
)
if [ "$CE86BOUT" = "CE86-3/4 OK" ]; then
  ok "CE86-3/4 退出接线全集（tapRow/tap/scrim/esc/done/delete）+ 注册面 + EDT-66 场景 + Web 同式"
else
  bad "CE86-3/4 退出接线/场景漂移：$CE86BOUT"
fi

echo "[89] 卡骨架/占位面颜色统一（fix_card_skeleton_face_color，用户 2026-11-29 定：卡类块一切未成图/未填内容呈现面与卡面同一变量同源；段提取走花括号配平、不入 [73] 棘轮存量）"
# SK89 普查口径：编辑器卡面 = ContentCard →
# T.contentBg；首页卡面 = GlassCard 合成（面纱
# + T.glassTint）。占位面须随所在卡面同源：
# 编辑器各面引 T.contentBg、首页封面占位走
# ItemImageView.glassFace 同合成支。判外面不
# 入锁：MdImageView（MD 行内嵌图、非卡类块）
# 的 fillSubtle 为全文件唯一保留点、骨架文字
# 线条（字形占位）保留 T.borderSoft。补普查
# （fix_image_card_face_delta）：单图块空态
# 面为修饰器形态、不以 fill 呈现，初版未入
# 普查而独走玻璃合成——SK89-7 补入并锁实色。
# 沿革（拆分 B3）：VideoBlockView 迁
# MomentVideoViews.swift 后，普查源扩为
# $SRC+$VIDEO 拼接（类型定义全仓唯一、
# body 提取与全文本计数口径不变）。
# 沿革（拆分 B7）：GlassCard/GlassComposite
# Face 本体随令牌族迁 MomentTokens.swift，
# 普查源再扩 $TOKENS（三文件拼接；段内
# 负面字面贡献恒零、计数口径不变）。
# 沿革（拆分 B8）：MdImageView 随 Md 族迁
# MomentMdViews.swift，普查源再扩 $MDVIEWS
# （四文件拼接；body 提取与全文本计数口径
# 不变，fillSubtle 单点随段同迁）。
# 沿革（拆分 B9）：块视图余族迁 MomentBlock-
# Views.swift，普查源再扩 $BVIEWS（五文件拼
# 接；body 提取与全文本计数口径不变）。
SK89OUT=$(python3 - "$SRC" "$VIDEO" "$TOKENS" "$MDVIEWS" "$BVIEWS" "$HOMEF" "$IMGV" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read() \
    + open(sys.argv[5], encoding="utf-8").read() \
    + open(sys.argv[6], encoding="utf-8").read() \
    + open(sys.argv[7], encoding="utf-8").read()
def body(name):
    m = re.search(r"\bstruct %s\b" % name, src)
    if not m:
        return ""
    i = src.index("{", m.start())
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{": depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[m.start():j + 1]
    return ""
problems = []
item = body("ItemImageView")
if not ("var glassFace: Bool = false" in item
        and item.count("GlassCompositeFace(") == 1
        and item.count(".fill(T.contentBg)") == 1
        and ".fill(.ultraThinMaterial)" not in item
        and ".fill(T.glassTint)" not in item
        and ".fill(T.fillSubtle)" not in item):
    problems.append("SK89-1 ItemImageView placeholder faces")
face = body("GlassCompositeFace")
gc = body("GlassCard")
if not (face.count(".fill(.ultraThinMaterial)") == 1
        and "control ? T.glassControlTint" in face
        and ": T.glassTint)" in face
        and gc.count("GlassCompositeFace(") == 1):
    problems.append("SK89-1 glass composite single point")
if src.count("glassFace: true") != 2:
    problems.append("SK89-1 home cover call sites glassFace")
it = body("ImgTextBlockView")
if not (it.count(".fill(T.contentBg)") == 3
        and ".fill(T.fillSubtle)" not in it
        and ".fill(T.pressBg)" not in it):
    problems.append("SK89-2 ImgTextBlockView faces")
gal = body("GalleryBlockView")
if not (gal.count(".fill(T.contentBg)") == 1
        and gal.count(".background(T.contentBg, in:") == 1
        and ".fill(T.fillSubtle)" not in gal):
    problems.append("SK89-3 GalleryBlockView faces")
vid = body("VideoBlockView")
# SK89-4 沿革（audit_full_20261129 D-2）：视频
# 无源独立成态新增一 contentBg 面，计数 2 → 3。
if not (vid.count(".fill(T.contentBg)") == 3
        and ".fill(T.borderSoft)" not in vid):
    problems.append("SK89-4 VideoBlockView faces")
card = body("CardBlockView")
# 沿革：borderSoft 恰 3（三条骨架字形线）→ 恰 4
# （+ 骨架封面接缝分割线，fix_card_zone_divider
# 改判：封面底缘恒挂发丝线、与三线同令牌，接缝
# 线在位由 [90] DV90 另锁）。
if not (card.count(".fill(T.contentBg)") == 1
        and card.count(".background(T.contentBg)") == 1
        and card.count(".fill(T.borderSoft)") == 4):
    problems.append("SK89-5 CardBlockView faces/lines")
md = body("MdImageView")
if not (src.count(".fill(T.fillSubtle)") == 1
        and md.count(".fill(T.fillSubtle)") == 1
        and src.count(".fill(T.pressBg)") == 0
        and "fillSubtle2" not in src):
    problems.append("SK89-6 scattered gray residue")
# SK89-7（fix_image_card_face_delta 补普查）：
# 单图块空态面是修饰器形态（contentCard /
# glassCard）、不以 fill 呈现，初版 fill 形
# 态普查未见、本面独走 glassCard 玻璃合成
# 与同篇诸卡色差（用户实报）。现锁：段内
# contentCard(cardL) 恰一、glassCard 零残
# 留——编辑器块面玻璃合成仅许 LiftFrame /
# 首页 / 设置族等判外面，本段不在其列。
ibk = body("ImageBlockView")
if not (ibk.count(".contentCard(radius: Radius.cardL)") == 1
        and ".glassCard(" not in ibk):
    problems.append("SK89-7 ImageBlockView empty face")
if problems:
    print("SK89 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SK89 OK")
PYEOF
)
if [ "$SK89OUT" = "SK89 OK" ]; then
  ok "SK89-1..7 占位面供色单点（ItemImageView 双支/图文卡 3 面/画廊瓦+条/视频 2 面/链接卡封面+骨架线分工/散写灰清零/单图块空态实色面）"
else
  bad "SK89 占位面供色漂移：$SK89OUT"
fi

echo "[88] 限高上限令牌单点 + 量测组件退役零残留（沿革：本组原为 fix_bridge_calls_safearea 限高构件组——实测派生帧高/三态回读/场景腿；桥面 2026-11-29 改判一卡式（refactor_bridge_calls_one_card）后量测组件消费归零、整组件退役，本组改判，构建接线不变）"
# CS88-1 令牌单点：限高文件内上限定义恰一
# （static var cardListCap）；两消费面的令牌
# 引用与字面式零残留由 BC82 对锁、本组不重复。
# CS88-2 退役零残留：量测组件（内滚构件/量测
# 回写面）在限高文件与桥页均零残留；桥页三态
# 面（页滚动代理/调用段锚/滚至调用区动作/三
# 态回读键/布局留痕行）零残留；场景三态步与
# 三断言名在自检文件零残留。
# CS88-3 构建接线（不变）：限高文件 37 遍
# （次级输入 + 自有 primary 遍）+ capped_
# scroll.o 恰 2 + primary 在位（文件计数沿
# 革见 TM85-4 注；拆分第一步后基数 37）。
CS88OUT=$(python3 - "$CAPF" "$BSET" "$UITEST" <<'PYEOF'
import re, sys
capf = open(sys.argv[1], encoding="utf-8").read()
bset = open(sys.argv[2], encoding="utf-8").read()
uitest = open(sys.argv[3], encoding="utf-8").read()
problems = []
if capf.count("static var cardListCap") != 1:
    problems.append("cap token definition != 1")
if "CappedScrollView" in capf:
    problems.append("retired component residue in cap file")
if "CappedScrollMeasure" in capf:
    problems.append("retired measure residue in cap file")
for name in ("CappedScrollView", "CappedScrollMeasure",
             "pageProxy", "bridgeCallsSection",
             "scrollToCalls", "callsRenderedH",
             "callsContentH", "callsCap",
             "SET bridge calls layout"):
    if name in bset:
        problems.append("bridge residue: " + name)
if "bridgeCallsLayoutStep" in uitest:
    problems.append("scenario 3-state step residue")
for name in ("calls_first_entry",
             "calls_after_scroll", "calls_reentry"):
    if name in uitest:
        problems.append("scenario assertion residue: "
                        + name)
if problems:
    print("CS88 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CS88 OK")
PYEOF
)
if [ "$CS88OUT" = "CS88 OK" ] \
   && [ "$(grep -c 'MomentCappedScroll.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'capped_scroll.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentCappedScroll.swift"' "$SH"; then
  ok "CS88-1/2/3 限高令牌单点（定义恰一）+ 量测组件/三态面退役零残留（限高文件/桥页/场景）+ 构建接线 69 遍（组版 0.9.74 对账：单卡改判语义 + 文字大小线文件登记 37→38 合流；拆分 B2 增 export 遍 38→39；拆分 B3 增 video/imgpage 两遍 39→41；拆分 B4 增 diag/diagview 两遍 41→43；拆分 B5 增 marks/lang 两遍 43→45；拆分 B6 增 mediadecode 遍 45→46；拆分 B7 增 tokens 遍 46→47；拆分 B8 增 mdviews 遍 47→48；拆分 B9 增 blockviews 遍 48→49；拆分 B10 增 editortext 遍 49→50；拆分 B11 增 settings 遍 50→51；拆分 B12 增 library 遍 51→52；拆分 B13 增 editorview 遍 52→53；拆分 B14 增 editormodel 遍 53→54；图标批增 icons 遍 54→55；连删根治批增 pendingdeletion 遍 55→56；拆分 B15 增 home 遍 56→57；拆分 B16 增 imgviews 遍 57→58；单删根治批增 homerows 遍 58→59；回收页批增 recyclebin 遍 59→60；头像长按根治批增 avatarpress 遍 60→61；桥实况调度批增 liveactivity 遍 61→62）"
else
  bad "CS88 限高令牌/退役面漂移：$CS88OUT（CapF=$(grep -c 'MomentCappedScroll.swift' "$SH") o=$(grep -c 'capped_scroll.o' "$SH")）"
fi

echo "[87] 桥验收遗留四项（fix_bridge_verify_followups，0.9.71 装机验收定性批）"
# BF87-1 image.item 地标域分键（python 普查）：
# EDT-63 step4 全 none 定性 = 注册键被全部
# ItemImageView 调用点共用、封面与瓦面同 fid
# 夺键/悬空。本锁钉结构：anchorScope 声明与
# 实例组合在位；调用点恰 5、带域恰 4（cover
# ×2/link/att）；唯一裸键调用点 = 画廊瓦
# （galleryTile 段内无 anchorScope）。任一调
# 用点改回裸键或新增无域调用点即红（负对照
# 口径：摘任一 anchorScope → 计数即破）。
# （普查源沿革：拆分 B9 后画廊瓦/附件调用点
# 随块视图余族迁 MomentBlockViews.swift，
# 普查源扩为 $SRC+$BVIEWS 拼接，计数期望
# 不变。）
BF87AOUT=$(python3 - "$SRC" "$BVIEWS" "$HOMEF" "$IMGV" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
problems = []
if 'var anchorScope: String = ""' not in src:
    problems.append("anchorScope decl missing")
if 'anchorScope + ":"' not in src:
    problems.append("scoped instance composition missing")
if src.count("ItemImageView(") != 5:
    problems.append(
        "ItemImageView call census %d != 5"
        % src.count("ItemImageView("))
if src.count('anchorScope: "cover"') != 2:
    problems.append("cover scope census != 2")
if src.count('anchorScope: "link"') != 1:
    problems.append("link scope census != 1")
if src.count('anchorScope: "att"') != 1:
    problems.append("att scope census != 1")
i = src.find("private func galleryTile")
seg = src[i:i + 700] if i >= 0 else ""
if "ItemImageView(" not in seg:
    problems.append("gallery tile segment missing")
elif "anchorScope" in seg:
    problems.append("gallery tile must stay bare-key")
if problems:
    print("BF87-1 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BF87-1 OK")
PYEOF
)
if [ "$BF87AOUT" = "BF87-1 OK" ]; then
  ok "BF87-1 image.item 地标域分键（瓦裸键/封面 cover/链接 link/附件 att，调用点普查 5/4）"
else
  bad "BF87-1 image.item 地标键空间漂移：$BF87AOUT"
fi
# BF87-3/4 场景驱动形态（python 普查）：
# EDT-66 进入前滚行入视口（ensureVisible 在
# enter 内先于 pickup）+ exclusive actual 随
# 实测生成（硬编码字面零残留）；settings 桥
# 步回根断言 + 语言腿回根前置在位。
BF87BOUT=$(python3 - "$UITEST" <<'PYEOF'
import sys
uit = open(sys.argv[1], encoding="utf-8").read()
problems = []
if "static func ensureVisible(" not in uit:
    problems.append("ensureVisible missing")
j = uit.find("enum UITestScenarioCardEditChrome")
seg = uit[j:j + 20000] if j >= 0 else ""
if not seg:
    problems.append("CardEditChrome segment missing")
else:
    a = seg.find("ensureVisible(ctx, id)")
    b = seg.find('actions["pickup"]')
    if a < 0 or b < 0 or a > b:
        problems.append(
            "enter does not ensure visible before pickup")
if '"some row on"' in uit:
    problems.append("hardcoded exclusive actual residue")
if "onOthers.isEmpty" not in uit:
    problems.append("measured exclusive actual missing")
if '"bridge_returned_to_root"' not in uit:
    problems.append("bridge return assertion missing")
if "static func ensureSettingsRoot(" not in uit:
    problems.append("ensureSettingsRoot missing")
if "ensureSettingsRoot(ctx)" not in uit:
    problems.append("language leg root prologue missing")
if problems:
    print("BF87-3/4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BF87-3/4 OK")
PYEOF
)
if [ "$BF87BOUT" = "BF87-3/4 OK" ]; then
  ok "BF87-3/4 EDT-66 滚入视口 + exclusive 实测 actual + settings 回根断言/前置"
else
  bad "BF87-3/4 场景驱动形态漂移：$BF87BOUT"
fi

echo "[90] 复合卡图/文接缝分割线（fix_card_zone_divider，用户 2026-11-29 装机实报：骨架供色统一卡面后复合卡无图态图区/文区同色无界；段提取走花括号配平、不入 [73] 棘轮存量）"
# DV90 口径：复合卡（图文卡/图文行/链接·音乐卡）
# 无图态（空/加载/失败/骨架）在既有接缝裁切点恒
# 挂 0.5 发丝线、供色走分隔线令牌 T.borderSoft
# 单点；成图态无线（以图边为界，Web 现行同式）。
# 纯图区（单图块/画廊/视频/附件单图）与首页封面
# 不在射程：seam 声明只许出现在三复合面。
# （普查源沿革：拆分 B9 后 ImgTextBlockView/
# CardBlockView 随块视图余族迁 MomentBlock-
# Views.swift，普查源扩为 $SRC+$BVIEWS 拼
# 接，body 提取与计数期望不变。）
DV90OUT=$(python3 - "$SRC" "$BVIEWS" "$IMGV" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read()
def body(name):
    m = re.search(r"\bstruct %s\b" % name, src)
    if not m:
        return ""
    i = src.index("{", m.start())
    depth = 0
    for j in range(i, len(src)):
        if src[j] == "{": depth += 1
        elif src[j] == "}":
            depth -= 1
            if depth == 0:
                return src[m.start():j + 1]
    return ""
problems = []
it = body("ImgTextBlockView")
if not (it.count(".fill(T.borderSoft)") == 2
        and ".overlay(alignment: .bottom)" in it
        and ".overlay(alignment: .trailing)" in it
        and "if loader.image == nil" in it):
    problems.append("DV90-1 ImgTextBlockView seams")
item = body("ItemImageView")
if not (item.count("var bottomSeam: Bool = false") == 1
        and "if bottomSeam" in item
        and item.count(".fill(T.borderSoft)") == 1
        and ".overlay(alignment: .bottom)" in item):
    problems.append("DV90-2 ItemImageView bottomSeam")
card = body("CardBlockView")
if not (card.count("bottomSeam: true") == 1
        and card.count(".fill(T.borderSoft)") == 4
        and card.count(".overlay(alignment: .bottom)") == 1):
    problems.append("DV90-3 CardBlockView seams")
if src.count("bottomSeam: true") != 1:
    problems.append("DV90-3 seam opt-in call sites")
if problems:
    print("DV90 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("DV90 OK")
PYEOF
)
if [ "$DV90OUT" = "DV90 OK" ]; then
  ok "DV90-1..3 接缝分割线单点（图文卡横线/图文行竖线/封面 bottomSeam 声明 + 骨架封面线、供色 borderSoft、成图态无线）"
else
  bad "DV90 接缝分割线漂移：$DV90OUT"
fi
echo "[91] 首页线 B 调优三项 + 封面同管线（feat_home_b_tuning_coverimg，用户 2026-11-29 拍板：批 6 线 B 候选落码）"
# 编号沿革：本线自带号 [90] HB90，0.9.73 组版四组同号顺号为 [91] HB91（DV90 留 [90]）。
# HB91-1 字重两档改判（feat_font_weight_system_
# two_grade，2026-11-29，用户裁定全局字重只留
# 系统正常/粗体两档、supersede 本组原 650 定
# 案）：工厂 weight650 定义与 rawValue 0.35 恒
# 零残留、消费面恒零；SwiftUI Font 单点 font
# (size:weight:) 在位；首页标题族四面（titleRow
# / 方卡标题 / 图文方卡标题 / 天气温度）经工厂
# 出口恒 weight: .bold（逐面块内断言）。全仓中
# 间档普查锁归 [94] FW94。
# 改判注（fix_font_weight_two_bold_spots，
# 2026-11-29）：字重两档待裁两项终裁皆粗体、
# 同经工厂单点出口——附件文件名（Attachment-
# Row）与搜索图标对（searchCapsule 两面）并入
# 工厂面计数，四面 → 七面，逐面粗体断言不变。
# （0.9.75 合流对齐：AttachmentRow 随拆分 B9
# 迁 MomentBlockViews.swift，工厂面计数面扩
# 至 $SRC + $BVIEWS 两文件合计恰 7、逐面粗体
# 断言口径不变。）
# 改指（fix_search_text_font_factory）：工厂
# 出口推广为全仓常规档单点后，计数段改逐面身
# 份钉（粗体出口恰 7 + 六锚计数），七面规格
# 不变；详见 HB91OUT 内改指注与 [116]。
# HB91-2 chip 文字色：三面 chip（行卡 titleRow /
# 方卡 squareTags）文字恒 T.glassLabelAccent
# （B2 已落、本组改判为恒锁：灰字回潮即红）。
# HB91-3 搜索图标：专用喂点 searchIconIn=18 /
# searchIconOut=20 各定义恰一、消费恰一；两图标
# 不再借 f15/f17（恒小 3 回潮即红）。改判注
# （fix_home_font_hub_follow）：喂点定义形态
# 由 @ScaledMetric 存储属性改 hub 派生计算属
# 性，定义锁改锚派生式（基准 18/20 与样式
# subheadline/body 不变、消费恰一不变）。
# 改判注（fix_search_capsule_glyph_size，
# 2026-11-30）：18/20 口径被真机推翻——
# 18/20 是 Web SVG 的盒边、不是字形尺寸，
# 把盒边当字号喂 SF 使触发面字形实高约
# 为文本字形高的 1.43 倍（用户实报「文本
# 比图标小」）；裁定改判图标与同面文本同
# 喂一值（展开 = f15、触发 =
# groupFontSize，推导见 MomentHome 喂点
# 注与 [138] CP138）。本锁定义支随之改锚
# 恒等式：定义体恰为同面文本喂点名、各恰
# 一，18/20 字面改判恒零残留；消费恰一
# 不变。判据强度不变——喂点漂移（回
# 18/20 或改第三值）即红。
HB91OUT=$(python3 - "$HOMEF" "$FF46" "$BVIEWS" "$HHDR" <<'PYEOF'
import sys
# 普查源改判（fix_home_scroll_perf）：搜索
# 胶囊族（searchIconIn/Out 定义与消费）随
# 页眉迁 $HHDR，src 扩为 $HOMEF+$HHDR 拼
# 接（计数期望不变，DV90 拼接同式）。
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
ff = open(sys.argv[2], encoding="utf-8").read()
bviews = open(sys.argv[3], encoding="utf-8").read()
problems = []
if ff.count("static let weight650") != 0:
    problems.append("weight650 definition resurrected")
if "UIFont.Weight(rawValue: 0.35)" in ff:
    problems.append("weight650 rawValue 0.35 resurrected")
if "static func font(size: CGFloat," not in ff:
    problems.append("factory SwiftUI font entry missing")
if "Font(baseFont(" not in ff:
    problems.append("factory font does not route baseFont")
if src.count("weight: FontFactory.weight650") != 0:
    problems.append("weight650 consumers remain")
# 改指（fix_search_text_font_factory）：工厂出
# 口已推广为全仓常规档单点（两文件新增常规档出
# 口 53 处），「全出口皆粗体 + 总数恰 7」前提不
# 存；七面规格不变、改逐面身份钉——粗体出口总
# 计恰 7 + 六锚逐面计数（f16 两面同形合计 2、
# 余各 1）。常规档出口的白名单归 [116] SF116。
# 改判（audit_full_20261129 D-1）：卡面三处直
# 填 .system .bold 收编工厂（readyCard 标题
# f14 / errCard 标题 f14 / errorCard 重试 f13），
# 粗体出口总计 7 → 10、f14 锚 1 → 3、f13 锚
# 1 → 2；七面原规格逐面计数不变。
# 改判（refactor_bold_single_source）：首页
# 12 处 .system .bold 直填随粗体单源收口改走
# 工厂（MomentHome A 类全量），本组计数面内
# 粗体出口总计 10 → 22、f16 锚 2 → 7、f13
# 锚 2 → 3；原十面逐面计数不变、新增面身份
# 归 [182] BS182 全仓普查钉。
import re
def bold_outlets(text, anchor=None):
    n = 0
    for m in re.finditer(r"FontFactory\.font\(", text):
        win = text[m.start():m.start() + 160]
        if "weight: .bold" not in win:
            continue
        if anchor is not None and anchor not in win:
            continue
        n += 1
    return n
both = src + bviews
if bold_outlets(both) != 22:
    problems.append("factory bold faces != 22")
for anchor, want in (
        ("size: searchIconIn,", 1),
        ("size: searchIconOut,", 1),
        ("size: f16,", 7),
        ("size: f13,", 3),
        ("size: f14,", 3),
        ("size: size * titleFontScale,", 1)):
    if bold_outlets(both, anchor) != want:
        problems.append(
            "factory bold face drift: %s" % anchor)
if src.count("T.glassLabelAccent") < 3:
    problems.append("chip accent consumers < 3")
if src.count("FontFactory.scaledSize(18, style: .subheadline)") != 0:
    problems.append("searchIconIn 18 literal resurrected")
if src.count("FontFactory.scaledSize(20, style: .body)") != 0:
    problems.append("searchIconOut 20 literal resurrected")
m = re.search(r"private var searchIconIn: CGFloat \{\s*([A-Za-z0-9_]+)\s*\}", src)
if not m or m.group(1) != "f15":
    problems.append("searchIconIn definition != f15 identity")
m = re.search(r"private var searchIconOut: CGFloat \{\s*([A-Za-z0-9_]+)\s*\}", src)
if not m or m.group(1) != "groupFontSize":
    problems.append("searchIconOut definition != groupFontSize identity")
if src.count("size: searchIconIn,") != 1:
    problems.append("searchIconIn consumer != 1")
if src.count("size: searchIconOut,") != 1:
    problems.append("searchIconOut consumer != 1")
a = src.find("private var searchCapsule")
seg = src[a:a + 4200] if a >= 0 else ""
if not seg:
    problems.append("searchCapsule segment missing")
else:
    if "size: f15, weight: .medium" in seg:
        problems.append("expanded search icon still borrows f15")
    if "size: f17, weight: .medium" in seg:
        problems.append("trigger search icon still borrows f17")
if problems:
    print("HB91 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("HB91 OK")
PYEOF
)
if [ "$HB91OUT" = "HB91 OK" ]; then
  ok "HB91-1/2/3 字重两档改判（650 退役零残留/工厂七面恒粗体）+ chip accent 恒锁 + 搜索图标喂点与同面文本同值（展开 f15/触发 groupFontSize）"
else
  bad "HB91 首页线 B 三项漂移：$HB91OUT"
fi
echo "[92] 桥 M3c 运维打通（feat_bridge_m3c：运维命令四件 + 救援两件 + 运维三景；清单 43 件的四方对账归 [16] B16-3/15/24、本组锁机制面）"
# 编号沿革：本线自带号 [90] MC90，0.9.73 组版四组同号顺号为 [92] MC92（DV90 留 [90]、HB91、GS93）。
# MC92-1/2 命令存储/合并单点/消费点（python
# 取段）：merged 并集语义（步并集 + forceSafe
# 取或、无放松路径）、到期收口、三态 BRIDGEOPS
# 打点、判定消费记账；启动判定合并在 boot
# Applied 赋值后 + LAUNCH bridgeOps 摘要行；
# ops_get_effective 命令层并列；分发器深查三
# 处走 effectiveNow 合并口径。
# 沿革：拆分 B12 后 judgePreviousLaunch 随
# Library 迁 MomentLibrary.swift，第三入参
# 改指 $LIBRARY（判定段锚不变）。
MC92OUT=$(python3 - "$BOPS" "$BTOOLS" "$LIBRARY" <<'PYEOF'
import sys
ops = open(sys.argv[1], encoding="utf-8").read()
tools = open(sys.argv[2], encoding="utf-8").read()
src = open(sys.argv[3], encoding="utf-8").read()
problems = []
for frag in ["bridge-ops-command.json",
             "bridge-ops-command-book.json",
             "bridge-ops-command-audit.json",
             "enum BridgeOpsCommandStore",
             "BRIDGEOPS issued id=",
             "BRIDGEOPS applied id=",
             "BRIDGEOPS revoked id=",
             "BRIDGEOPS expired id=",
             "func noteAppliedAtLaunch()",
             '"bridgeCommand"', '"effectiveMerged"',
             'code: "ops_command_active"',
             'code: "command_not_found"']:
    if frag not in ops:
        problems.append("BOPS missing: " + frag)
a = ops.find("static func merged(")
seg = ops[a:a + 900] if a >= 0 else ""
if not seg:
    problems.append("merged() missing")
else:
    if "out.disableSteps.append" not in seg:
        problems.append("merged lacks step union")
    if "|| cmd.directive.forceSafeMode" not in seg:
        problems.append("merged lacks forceSafe OR")
    if "removeAll" in seg or ".subtract" in seg:
        problems.append("merged has a relax path")
    if "OpsDirectives.cachePath" in ops[
            ops.find("enum BridgeOpsCommandStore"):]:
        problems.append("command store writes "
                        "source cache")
j = src.find("private func judgePreviousLaunch()")
jseg = src[j:j + 1500] if j >= 0 else ""
if "bootAppliedOps = OpsDirectives.cached()" \
        not in jseg:
    problems.append("judge anchor line drifted")
if "noteAppliedAtLaunch()" not in jseg:
    problems.append("judge lacks command merge")
if "LAUNCH bridgeOps=" not in jseg:
    problems.append("judge lacks LAUNCH summary")
if tools.count(
        "BridgeOpsCommandStore.effectiveNow()") < 3:
    problems.append("dispatcher merged checks < 3")
if problems:
    print("MC92-1/2 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MC92-1/2 OK")
PYEOF
)
if [ "$MC92OUT" = "MC92-1/2 OK" ]; then
  ok "MC92-1/2 运维命令存储/合并单点（并集+取或、无放松）+ 到期收口 + 判定消费/LAUNCH 摘要 + 分发深查合并口径"
else
  bad "MC92-1/2 运维命令机制漂移：$MC92OUT"
fi
# MC92-3/4 门集与救援实装（python 集提取）：
# ops 门/两段集恰含 M3c 四件、preview/status
# 不入 ops 门（read 级）、issue 入 dataWrite
# 取幂等、受限集只收 open_readonly 一件；
# 清缓存走 RescueCacheCleaner 同面、只读打
# 开走 enterReadOnly + 安全模式守卫。
MC92BOUT=$(python3 - "$BTOOLS" "$BOPS" "$RESCUE" <<'PYEOF'
import re, sys
tools = open(sys.argv[1], encoding="utf-8").read()
ops = open(sys.argv[2], encoding="utf-8").read()
rescue = open(sys.argv[3], encoding="utf-8").read()
problems = []

def quoted(seg):
    return set(re.findall(r'"([a-z_]+)"', seg))

def app_set(name):
    start = re.search(
        r"static let " + name + r": Set<String>",
        tools).start()
    ends = [i for i in (
        tools.find("\n    ]", start),
        tools.find("\n        ])", start)) if i > 0]
    seg = tools[start:min(ends)]
    out = quoted(seg)
    ref = re.search(r"(\w+)\.union", seg)
    if ref:
        out |= app_set(ref.group(1))
    return out

m3c_ops = {"ops_command_issue", "ops_command_revoke",
           "rescue_clear_caches",
           "rescue_open_readonly"}
if not m3c_ops <= app_set("opsScopeTools"):
    problems.append("ops scope missing M3c tools")
if not m3c_ops <= app_set("twoStageTools"):
    problems.append("two-stage missing M3c tools")
if "ops_command_issue" not in app_set(
        "dataWriteTools"):
    problems.append("issue not in dataWriteTools")
if {"ops_command_preview", "ops_command_status"} \
        & app_set("opsScopeTools"):
    problems.append("preview/status in ops scope "
                    "(must stay read-level)")
limited = app_set("safeLimitedTools")
if "rescue_open_readonly" not in limited:
    problems.append("open_readonly not in "
                    "safe-limited set")
if {"ops_command_issue", "ops_command_revoke",
        "rescue_clear_caches"} & limited:
    problems.append("command/clear tools leaked "
                    "into safe-limited set")
for frag in ["RescueCacheCleaner.measure()",
             "RescueCacheCleaner.clear()",
             'recordRescueAction("cache-clear")',
             "library.enterReadOnly()",
             'recordRescueAction("readonly")',
             'code: "not_in_safe_mode"',
             'code: "readonly_open_failed"']:
    if frag not in ops:
        problems.append("BOPS missing: " + frag)
if "static func measure()" not in rescue \
        or "static func clear()" not in rescue:
    problems.append("cleaner single source moved")
for name in ["ops_command_preview",
             "ops_command_issue",
             "ops_command_revoke",
             "ops_command_status",
             "rescue_clear_caches",
             "rescue_open_readonly"]:
    if 'case "' + name + '":' not in tools:
        problems.append("dispatch case missing: "
                        + name)
if problems:
    print("MC92-3/4 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MC92-3/4 OK")
PYEOF
)
if [ "$MC92BOUT" = "MC92-3/4 OK" ]; then
  ok "MC92-3/4 M3c 门集（ops/两段/dataWrite/受限集单收只读打开）+ 救援两件同面实装 + 六件分发 case"
else
  bad "MC92-3/4 门集/救援实装漂移：$MC92BOUT"
fi
# MC92-5/6 三景接线与续跑预期（python 取段）：
# 注册↔分发恒等由 B27-10 守（crossRestart 集
# == resume 集），本条锁 M3c 具体面：三景步
# 函数齐、续跑预期两处按景分判（modeflip 跨
# 会话豁免 + 安全重开留 awaiting）、点名步受
# 理层验 guardable、内部同路调用点齐。
MC92COUT=$(python3 - "$BSCEN" <<'PYEOF'
import sys
scen = open(sys.argv[1], encoding="utf-8").read()
problems = []
for frag in ["safeModeDrillMainSteps",
             "safeModeDrillResumeSteps",
             "opsCommandDrillMainSteps",
             "opsCommandDrillResumeSteps",
             "cacheClearDrillSteps",
             "BridgeOpsCommandTools.issue(",
             '.revoke(["commandId": cid])',
             ".preview([",
             ".rescueClearCaches()",
             ".rescueArmSafeMode([",
             "let audit = BridgeSafeModeArmStore",
             ".loadAudit()",
             "reason=safe_mode_expected"]:
    if frag not in scen:
        problems.append("BSCEN missing: " + frag)
ev = scen[scen.find("private func evaluateResume"):]
ev = ev[:ev.find("private func retryResumeLater")]
if ev.count('"safe_mode_drill"') < 2:
    problems.append("resume expectation branches "
                    "< 2 for safe_mode_drill")
vp = scen[scen.find("static func validateParams"):]
vp = vp[:vp.find("static func availability")]
if "ops_command_drill" not in vp \
        or "guardableOpsSteps" not in vp:
    problems.append("stepName guardable check "
                    "missing in validateParams")
if problems:
    print("MC92-5/6 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MC92-5/6 OK")
PYEOF
)
if [ "$MC92COUT" = "MC92-5/6 OK" ]; then
  ok "MC92-5/6 运维三景步表/内部同路 + 续跑按景分判 + 点名步 guardable 受理验"
else
  bad "MC92-5/6 三景接线漂移：$MC92COUT"
fi
echo "[93] 上帝文件拆分第一步（refactor_godfile_split：WeatherService 整段迁 MomentWeather.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# 编号沿革：本线自带号 [90] GS90，0.9.73 组版四组同号顺号为 [93] GS93（DV90 留 [90]、HB91、MC92）。
# GS93-1 迁出单点 + 原文件零残留：类定义与段内
# 锚符号在 $SRC 恒零、在 $WEATHER 恒恰一（回迁
# 或复制第二份皆红）。
if [ "$(grep -c 'final class WeatherService' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class WeatherService' "$WEATHER")" = 1 ] \
   && [ "$(grep -c 'func cityToCn' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func invalidateAfterKeyChange' "$SRC")" = 0 ] \
   && [ "$(grep -c 'kCLLocationAccuracyKilometer' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum KeySource' "$WEATHER")" = 1 ]; then
  ok "GS93-1 WeatherService 单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS93-1 拆分落位漂移（SRC 类定义=$(grep -c 'final class WeatherService' "$SRC") WEATHER=$(grep -c 'final class WeatherService' "$WEATHER")）"
fi
# GS93-2 构建接线：新文件全遍登记（36 遍次级
# 输入 + 自有 primary 遍 = 37）+ weather.o 恰
# 2（自有遍产出 + 主链接行）+ primary 在位。
# 沿革：feat_text_size 新增 MomentTextSize
# .swift 后全遍基数 37→38（每遍输入集多一
# 文件 + 新文件自有 primary 遍），本锁与其余
# 12 处同式计数锁同步改判 38（集合对账本体
# 在 DT46-6，本锁只守计数面）。其后上帝文件
# 拆分 B2 增 export primary 遍，基数 38→39
# （同式计数锁同步改判）。其后拆分 B3 增
# video/imgpage 两 primary 遍，基数 39→41
# （同式计数锁同步改判）。其后拆分 B4 增
# diag/diagview 两 primary 遍，基数 41→43
# （同式计数锁同步改判）。其后拆分 B5 增
# marks/lang 两 primary 遍，基数 43→45（同
# 式计数锁同步改判）。其后拆分 B6 增
# mediadecode primary 遍，基数 45→46（同式
# 计数锁同步改判）。其后拆分 B7 增
# tokens primary 遍，基数 46→47（同式
# 计数锁同步改判）。其后拆分 B8 增
# mdviews primary 遍，基数 47→48（同式
# 计数锁同步改判）。其后拆分 B9 增
# blockviews primary 遍，基数 48→49（同式
# 计数锁同步改判）。其后拆分 B10 增
# editortext primary 遍，基数 49→50（同式
# 计数锁同步改判）。其后拆分 B11 增
# settings primary 遍，基数 50→51（同式
# 计数锁同步改判）。其后拆分 B12 增
# library primary 遍，基数 51→52（同式
# 计数锁同步改判）。其后拆分 B13 增
# editorview primary 遍，基数 52→53（同式
# 计数锁同步改判）。其后拆分 B14 增
# editormodel primary 遍，基数 53→54（同式
# 计数锁同步改判）。
if [ "$(grep -c 'MomentWeather.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'weather.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentWeather.swift"' "$SH"; then
  ok "GS93-2 天气文件构建接线（69 遍 + weather.o ×2 + primary 在位）"
else
  bad "GS93-2 构建接线漂移（Weather=$(grep -c 'MomentWeather.swift' "$SH") o=$(grep -c 'weather.o' "$SH")）"
fi

echo "[94] 字重两档普查锁（feat_font_weight_system_two_grade，用户 2026-11-29 裁定：全局字重只留跟随系统的正常/粗体两档、自定梯度退役；段提取走 python 计数、不入 [73] 棘轮存量）"
# FW94-1 中间档字面量普查：全 *.swift 中间档模式
# （semibold/heavy/black/light/thin/ultraLight 的
# weight: 与 .weight() 与 UIFont.Weight. 拼写 +
# weight650 + Weight(rawValue）恒零；weight:
# .medium 亦恒零——原登记例外 3 处待裁项（附件
# 行文件名 1 + 搜索图标对 2）已终裁归粗体、例
# 外退役（fix_font_weight_two_bold_spots，
# 2026-11-29）。UIFont.Weight( 构造原恰一 =
# 工厂 legibility 委托派生点，该派生已整组
# 退役（fix_search_capsule_align 改判两档互
# 换），构造面改判恒零。
# FW94-3 两面粗体单点钉（同上终裁）：附件行文
# 件名与搜索胶囊两图标的字重只许经 FontFactory
# .font(size:weight:) 出口取粗体档——段内工厂
# 出口计数（附件行 1 / 胶囊 2）+ 每出口 160 字
# 内 weight: .bold + 段内 weight: 总数恒等
# （附件行 1 / 胶囊 2）；直填 .system 字重或
# 回退 .medium 即红。
# FW94-2 legibility 单点：映射点 effectiveWeight
# 内两档互换字面（正常档 + legibility==.bold
# → return .bold）+ preferredFont 委托派生整
# 组退役零残留（改指沿革：fix_search_capsule_
# align，2026-11-29 真机终判委托响应为中间量
# 级、与两档互换裁定不符，改判直取粗体档；
# 旧锁「preferredFont 派生恰一」随之改判为
# 「preferredFont 全仓零 + 互换字面在位」）+
# isBoldTextEnabled 读取恰二（Hub 初值 + 变
# 更通知再查）+ 变更通知订阅恰一 + 工厂三出
# 口（uiFont / font / derivedMono）皆经
# effectiveWeight 映射（段内断言）。
FW94OUT=$(python3 - <<'PYEOF'
import glob, sys
problems = []
texts = {}
for path in sorted(glob.glob("*.swift")):
    texts[path] = open(path, encoding="utf-8").read()
INTER = ["weight: .semibold", "weight: .heavy", "weight: .black",
         "weight: .light", "weight: .thin", "weight: .ultraLight",
         ".weight(.semibold)", ".weight(.medium)", ".weight(.heavy)",
         "UIFont.Weight.semibold", "UIFont.Weight.medium",
         "UIFont.Weight.heavy", "UIFont.Weight.black",
         "weight650", "Weight(rawValue"]
for name, t in texts.items():
    for pat in INTER:
        c = t.count(pat)
        if c:
            problems.append("%s %s x%d" % (name, pat, c))
if sum(t.count("UIFont.Weight(") for t in texts.values()) != 0:
    problems.append("UIFont.Weight( constructions != 0 (raw-value weight construction retired with legibility delegation)")
src = texts.get("MomentHome.swift", "")
if sum(t.count("weight: .medium") for t in texts.values()) != 0:
    problems.append("medium residue != 0 (pending exceptions retired)")
def factory_bold_faces(seg):
    # 段内工厂粗体出口计数（HB91-1 同法）：只计
    # 160 字内取粗体档的出口。改指（fix_search_
    # text_font_factory）：同段新增常规档出口
    # （附件段 2 / 搜索段 2）后「全出口皆粗体」
    # 前提不存，改只计粗体出口；两面粗体规格不
    # 变，weight: 段内总数同步改判（附件 1→3 =
    # 粗体 1 + 常规档 2；胶囊 2→4 = 粗体 2 +
    # 常规档 2），常规档出口归 [116] SF116 钉。
    idx = 0
    n = 0
    while True:
        i = seg.find("FontFactory.font(", idx)
        if i < 0:
            break
        if "weight: .bold" in seg[i:i + 160]:
            n += 1
        idx = i + 1
    return n
# 拆分 B9 沿革：AttachmentRow 随块视图余族
# 迁 MomentBlockViews.swift，附件段改读新
# 文件（窗口与计数口径不变）；FW94-3 终态 =
# 值钉 $BVIEWS 附件段 + 出口钉 FontFactory。
bviews = texts.get("MomentBlockViews.swift", "")
a = bviews.find("struct AttachmentRow")
aseg = bviews[a:a + 4500] if a >= 0 else ""
if a < 0 or factory_bold_faces(aseg) != 1 \
        or aseg.count("weight:") != 3:
    problems.append("att-name factory bold outlet drift (AttachmentRow)")
hsrc = texts.get("MomentHomeHeader.swift", "")
b = hsrc.find("private var searchCapsule")
bseg = hsrc[b:b + 6000] if b >= 0 else ""
if b < 0 or factory_bold_faces(bseg) != 2 \
        or bseg.count("weight:") != 4:
    problems.append("search-icon factory bold outlets drift (searchCapsule)")
ff = texts.get("MomentFontFactory.swift", "")
# FW94-2 改指（fix_search_capsule_align）：委
# 托派生退役——preferredFont 全仓零残留、旧派
# 生函数名零残留；互换字面在 effectiveWeight
# 段内钉（guard 两条件 + return .bold）。
if sum(t.count("UIFont.preferredFont(") for t in texts.values()) != 0:
    problems.append("legibility delegation residue: preferredFont != 0")
if sum(t.count("legibilityResponseWeight") for t in texts.values()) != 0:
    problems.append("legibility delegation residue: legibilityResponseWeight != 0")
ei = ff.find("static func effectiveWeight(")
eb = ff[ei:ei + 600] if ei >= 0 else ""
if ei < 0 or "FontHub.shared.legibility == .bold" not in eb \
        or "return .bold" not in eb:
    problems.append("legibility swap literal missing in effectiveWeight")
if ff.count("UIAccessibility.isBoldTextEnabled") != 2:
    problems.append("boldText reads != 2 (hub init + change re-query)")
if ff.count("boldTextStatusDidChangeNotification") != 1:
    problems.append("boldText observer != 1")
if "effectiveWeight(weight," not in ff:
    problems.append("uiFont exit legibility mapping missing")
i = ff.find("static func font(size: CGFloat,")
if i < 0 or "effectiveWeight" not in ff[i:i + 500]:
    problems.append("SwiftUI font exit legibility mapping missing")
j = ff.find("static func derivedMono")
if j < 0 or "effectiveWeight" not in ff[j:j + 500]:
    problems.append("derivedMono exit legibility mapping missing")
if problems:
    print("FW94 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("FW94 OK")
PYEOF
)
if [ "$FW94OUT" = "FW94 OK" ]; then
  ok "FW94-1/2/3 字重两档普查（中间档零残留、medium 例外退役）+ legibility 单点（两档互换字面 + 委托派生零残留/三出口映射）+ 两面工厂粗体钉（附件文件名 1 + 搜索图标 2）"
else
  bad "FW94 字重两档漂移：$FW94OUT"
fi

echo "[95] 文字大小 App 档机制锁（feat_text_size，用户 2026-11-29 裁定：默认跟随系统 + 可选 App 自定义档、覆盖只经 FontHub 单点；呈现为行内展开、底部弹窗方案留备选；段提取走 python 普查、不入 [73] 棘轮存量）"
# TS95-1 覆盖单点：textSizeOverride 的引用面
# 只许 {工厂, 文字大小文件} 两文件；写点
# setTextSizeOverride 定义恰一且体内落盘两写
# （档值/"system"）+ 有效类别合并式在位；
# init 复原合并式恰一；overrideTrait 钉点只
# 在工厂 traitOverrideSink 一处。
# TS95-2 宿主 trait 同步接线：根托管 1 + 编
# 辑/图片承载 2，定义恰一。
# TS95-3 阶梯守恒：FontHub.ladder 标准 7 档
# 顺序全列、无障碍档不入。
# TS95-4 设置行接线：落点 TextSizeRow() 恰
# 一（拆分 B11 后随 SettingsView 迁 Moment
# Settings.swift，改自该文件计）、旧静态行
# 两键在主 App 归零（已迁新文件）；展开动
# 画/归位写/设置跳转三接线在新文件在位。
# TS95-5 控件固定度量：滑杆控件段内零缩放派
# 生（喂点/工厂/缩放调用皆无）+ 高度钉 58 +
# 滑杆→hub 写链在段内。
# TS95-6 五语新键 11 × 5 包齐备。
# TS95-7 构建接线：新文件 50 遍 + primary +
# textsize.o ×2（与 GS93-2 同式；基数沿革见
# GS93-2 注，拆分 B4 后 41→43、拆分 B5 后
# 43→45、拆分 B6 后 45→46、拆分 B7 后
# 46→47、拆分 B8 后 47→48、拆分
# B9 后 48→49、拆分 B10 后 49→50、拆分
# B11 后 50→51、拆分 B12 后 51→52、
# 拆分 B13 后 52→53、拆分 B14 后 53→54）。
TS95OUT=$(python3 - <<'PYEOF'
import glob, json, sys
problems = []
texts = {}
for path in sorted(glob.glob("*.swift")):
    texts[path] = open(path, encoding="utf-8").read()
ff = texts.get("MomentFontFactory.swift", "")
ts = texts.get("MomentTextSize.swift", "")
app = texts.get("MomentApp.swift", "")
stv = texts.get("MomentSettings.swift", "")
sh = open("build-app2.sh", encoding="utf-8").read()

def seg(text, start_pat, oc="{", cc="}"):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find(oc, i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == oc:
            depth += 1
        elif text[k] == cc:
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# TS95-1
refs = [n for n, t in texts.items()
        if "textSizeOverride" in t]
if sorted(refs) != ["MomentFontFactory.swift",
                    "MomentTextSize.swift"]:
    problems.append("override refs %s" % refs)
if ff.count("func setTextSizeOverride") != 1:
    problems.append("setter def != 1")
setter = seg(ff, "func setTextSizeOverride")
if setter.count("UserDefaults.standard.set") != 2:
    problems.append("setter persist writes != 2")
if "?? systemCategory" not in setter:
    problems.append("setter effective coalesce missing")
if ff.count("category = ovr ?? sys") != 1:
    problems.append("init restore coalesce != 1")
key_refs = [n for n, t in texts.items()
            if "fontSizePref" in t]
if key_refs != ["MomentFontFactory.swift"]:
    problems.append("pref key refs %s" % key_refs)
otc = {n: t.count("traitOverrides")
       for n, t in texts.items()
       if "traitOverrides" in t}
if otc != {"MomentFontFactory.swift": 1}:
    problems.append("traitOverrides sites %s" % otc)
# TS95-2
if ff.count("func traitOverrideSink") != 1:
    problems.append("trait sink def != 1")
if texts.get("MomentStatusBarRoot.swift", "") \
        .count("traitOverrideSink(for:") != 1:
    problems.append("root host sink != 1")
if texts.get("MomentEditorTransition.swift", "") \
        .count("traitOverrideSink(for:") != 2:
    problems.append("editor/image host sinks != 2")
# TS95-3
li = ff.find("static let ladder")
lad = seg(ff[li:], "= [", "[", "]") if li >= 0 else ""
ladder_want = [".extraSmall", ".small", ".medium",
               ".large", ".extraLarge",
               ".extraExtraLarge",
               ".extraExtraExtraLarge"]
pos = [lad.find(x) for x in ladder_want]
if any(p < 0 for p in pos) or pos != sorted(pos) \
        or ".accessibility" in lad:
    problems.append("ladder drift: %s" % lad[:120])
# TS95-4
if stv.count("TextSizeRow()") != 1:
    problems.append("settings row anchor != 1")
if app.count("settings.font_size") != 0 \
        or app.count("settings.font_system_note") != 0:
    problems.append("old static row keys remain in app")
for anchor in ["withAnimation",
               "setTextSizeOverride(nil)",
               "openSettingsURLString",
               "settings.font_app_note",
               "settings.font_more"]:
    if anchor not in ts:
        problems.append("textsize anchor missing: " + anchor)
# TS95-5
ctl = seg(ts, "struct TextSizeSliderControl")
for banned in ["@ScaledMetric", "FontFactory",
               "scaledSize", "UIFontMetrics"]:
    if banned in ctl:
        problems.append("slider control derives: " + banned)
if "frame(height: 58" not in ctl:
    problems.append("slider height pin missing")
if "setTextSizeOverride" not in ctl:
    problems.append("slider write chain missing")
# TS95-6
new_keys = ["settings.font_app_note", "settings.font_more",
            "settings.font_min_label",
            "settings.font_max_label",
            "settings.font_step_xs", "settings.font_step_s",
            "settings.font_step_m", "settings.font_step_l",
            "settings.font_step_xl",
            "settings.font_step_xxl",
            "settings.font_step_xxxl"]
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.load(open(
        "../../web/lang/%s.json" % code,
        encoding="utf-8"))
    miss = [k for k in new_keys if k not in pack]
    if miss:
        problems.append("lang %s missing %s" % (code, miss))
# TS95-7
if sh.count("MomentTextSize.swift") != 70:
    problems.append("build passes != 69")
if 'primary-file "$HERE/MomentTextSize.swift"' not in sh:
    problems.append("textsize primary missing")
if sh.count("textsize.o") != 2:
    problems.append("textsize.o != 2")
if problems:
    print("TS95 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("TS95 OK")
PYEOF
)
if [ "$TS95OUT" = "TS95 OK" ]; then
  ok "TS95-1..7 覆盖单点（引用面两文件/写点恰一/落盘两写）+ 宿主 trait 同步（1+2）+ 阶梯 7 档守恒 + 设置行落点与三接线 + 控件零派生（高钉 58）+ 五语 11 键 + 构建 69 遍"
else
  bad "TS95 文字大小 App 档漂移：$TS95OUT"
fi

echo "[96] 上帝文件拆分 B2（refactor_godfile_split：导出族 PdfMaker + ExportGen 整段迁 MomentExport.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS96-1 迁出单点 + 原文件零残留：两类型定义
# 与段内锚符号在 $SRC 恒零、在 $EXPORT 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'final class PdfMaker' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class PdfMaker' "$EXPORT")" = 1 ] \
   && [ "$(grep -c 'enum ExportGen' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum ExportGen' "$EXPORT")" = 1 ] \
   && [ "$(grep -c 'PDF make nav failed' "$SRC")" = 0 ] \
   && [ "$(grep -c 'static func mdRuns' "$SRC")" = 0 ] \
   && [ "$(grep -c 'static func htmlRuns' "$EXPORT")" = 1 ]; then
  ok "GS96-1 导出族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS96-1 拆分落位漂移（SRC 类定义=$(grep -c 'final class PdfMaker' "$SRC") EXPORT=$(grep -c 'final class PdfMaker' "$EXPORT")）"
fi
# GS96-2 构建接线：新文件全遍登记（45 遍次级
# 输入 + 自有 primary 遍 = 46）+ export.o 恰
# 2（自有遍产出 + 主链接行）+ primary 在位
# （集合对账本体在 DT46-6，本锁只守计数面；
# 基数沿革：拆分 B3 增两遍 39→41；拆分 B4
# 增两遍 41→43；拆分 B5 增两遍 43→45；拆
# 分 B6 增一遍 45→46）。
if [ "$(grep -c 'MomentExport.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'export.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentExport.swift"' "$SH"; then
  ok "GS96-2 导出文件构建接线（69 遍 + export.o ×2 + primary 在位）"
else
  bad "GS96-2 构建接线漂移（Export=$(grep -c 'MomentExport.swift' "$SH") o=$(grep -c 'export.o' "$SH")）"
fi

echo "[97] 种子 demo 5 条补齐（feat_seed_demo_backfill，2026-11-29 用户指示：原生种子集补原版示例 5 条 + 存量一次性守卫补入；组号沿革：[96] 为上帝文件拆分 B2 预留 GS96、本组取 [97] SD97；合流注：0.9.75 组版并入 main 时种子段已随拆分 B12 迁 MomentLibrary.swift，本组取段改读 $SRC + $LIBRARY 拼接、锁内容不变）"
# SD97-1 既有种子守恒：seedMemos 段内 guide /
#   welcome 两 id 各恰一（原生欢迎集不动）。
# SD97-2 demo 集锁：demoSeedIds 恰 5 id、
#   demoSeedMemos 段内 5 标题各恰一、4 个
#   musicCard url 逐字在位、meta null / status
#   loading 各 4、段内 pinned:true 零（demo_home
#   不推翻 pin-guide 定案）、pinned:false 恰 5。
# SD97-3 时间分布：相对偏移 ts(0/1/3/7/14) 五
#   点各恰一 + Clock.iso 助手定义恰一。
# SD97-4 补入接线：backfillDemoSeeds 段内按
#   id 判存 + upsert 在位；demoSeedMemos 调用
#   恰 2（播种 + 补入）；标记落点（set true）
#   恰 2（空库播种 + 存量补入）；补入 Diag 行
#   在位、backfillDemoSeeds 调用恰 1。
#   沿革（audit_full_20261129 E-6）：首灌改逐篇
#   容错 + incomplete 旗 + backfillAllSeeds 修
#   复支，demoSeedMemos 调用增至 3（播种 + 补
#   入 + 修复）；标记两落点口径不变（首灌全成
#   + 补入/修复收口），计数改正则容多行形。
SD97OUT=$(python3 - "$SRC" "$LIBRARY" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read()
problems = []

def seg(text, start_pat, oc="{", cc="}"):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find(oc, i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == oc:
            depth += 1
        elif text[k] == cc:
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

def arr_seg(text, name):
    i = text.find(name)
    if i < 0:
        return ""
    eq = text.find("=", i)
    if eq < 0:
        return ""
    return seg(text[eq:], "[", "[", "]")

seed_span = arr_seg(src, "static let seedMemos")
for mid in ['"id":"guide"', '"id":"welcome"']:
    if seed_span.count(mid) != 1:
        problems.append("seedMemos %s != 1" % mid)
ids_span = arr_seg(src, "static let demoSeedIds")
for did in ["demo_exhibit", "demo_home", "demo_tools",
            "demo_book", "demo_music"]:
    if ids_span.count('"%s"' % did) != 1:
        problems.append("demoSeedIds %s != 1" % did)
demo = seg(src, "static func demoSeedMemos")
for title in ["周末看展记录", "装修踩坑清单",
              "好用的工具网站", "读书笔记｜设计的觉醒",
              "最近在听的歌"]:
    if demo.count(title) != 1:
        problems.append("demo title %s != 1" % title)
for url in ["https://c6.y.qq.com/base/fcgi-bin/u?__=1RE7gOYaMZgO",
            "https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941",
            "https://163cn.tv/7ceoWN8",
            "https://open.spotify.com/track/7npPPrZEDmeHMk6mxvIeFa?si=zp0-QuSsTBWvhaGVKVUfjg"]:
    if demo.count(url) != 1:
        problems.append("music url missing %s" % url[:40])
if demo.count('"meta":null') != 4:
    problems.append("meta null != 4")
if demo.count('"status":"loading"') != 4:
    problems.append("status loading != 4")
if demo.count('"pinned":true') != 0:
    problems.append("demo pinned true present")
if demo.count('"pinned":false') != 5:
    problems.append("demo pinned false != 5")
for call in ["ts(0)", "ts(1)", "ts(3)", "ts(7)", "ts(14)"]:
    if demo.count(call) != 1:
        problems.append("offset %s != 1" % call)
if src.count("static func iso(_ date: Date)") != 1:
    problems.append("Clock.iso != 1")
bf = seg(src, "static func backfillDemoSeeds")
if "existing.contains(id)" not in bf:
    problems.append("backfill id guard missing")
if "upsertMemoJson" not in bf:
    problems.append("backfill upsert missing")
import re
if len(re.findall(r"set\(\s*true,\s*forKey: Self\.demoBackfillKey\)", src)) != 2:
    problems.append("backfill marker writes != 2")
if src.count("Self.backfillDemoSeeds(") != 1:
    problems.append("backfill call != 1")
if src.count("Self.demoSeedMemos(now:") != 3:
    problems.append("demoSeedMemos calls != 3")
if "SEED demo backfill inserted=" not in src:
    problems.append("backfill diag missing")
if problems:
    print("SD97 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SD97 OK")
PYEOF
)
if [ "$SD97OUT" = "SD97 OK" ]; then
  ok "SD97-1..4 既有种子 guide/welcome 守恒 + demo 5 条 id/标题/url 集锁（meta null/status loading 各 4、恒不置顶）+ 相对偏移 0/1/3/7/14 + 补入判存/标记两落点/Diag 接线"
else
  bad "SD97 种子 demo 补齐漂移：$SD97OUT"
fi

echo

echo "[98] 上帝文件拆分 B3（refactor_godfile_split：视频族 VideoHolder + InlinePlayerView + VideoBlockView 整段迁 MomentVideoViews.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS98-1 迁出单点 + 原文件零残留：三类型定义
# 与段内锚符号在 $SRC 恒零、在 $VIDEO 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'final class VideoHolder' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class VideoHolder' "$VIDEO")" = 1 ] \
   && [ "$(grep -c 'struct InlinePlayerView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct InlinePlayerView' "$VIDEO")" = 1 ] \
   && [ "$(grep -c 'struct VideoBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct VideoBlockView' "$VIDEO")" = 1 ] \
   && [ "$(grep -c 'VIDEO play failed' "$SRC")" = 0 ] \
   && [ "$(grep -c 'private func watchItem' "$SRC")" = 0 ]; then
  ok "GS98-1 视频族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS98-1 拆分落位漂移（SRC 视频定义=$(grep -c 'struct VideoBlockView' "$SRC") VIDEO=$(grep -c 'struct VideoBlockView' "$VIDEO")）"
fi
# GS98-2 构建接线：新文件全遍登记（45 遍次级
# 输入 + 自有 primary 遍 = 46）+ video.o 恰
# 2（自有遍产出 + 主链接行）+ primary 在位
# （集合对账本体在 DT46-6，本锁只守计数面；
# 基数沿革：拆分 B4 增两遍 41→43；拆分 B5
# 增两遍 43→45；拆分 B6 增一遍 45→46）。
if [ "$(grep -c 'MomentVideoViews.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'video.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentVideoViews.swift"' "$SH"; then
  ok "GS98-2 视频文件构建接线（69 遍 + video.o ×2 + primary 在位）"
else
  bad "GS98-2 构建接线漂移（Video=$(grep -c 'MomentVideoViews.swift' "$SH") o=$(grep -c 'video.o' "$SH")）"
fi

echo "[99] 上帝文件拆分 B3（refactor_godfile_split：ImagePageView 整段迁 MomentImagePage.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS99-1 迁出单点 + 原文件零残留：类型定义与
# 段内锚符号在 $SRC 恒零、在 $IPAGE 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'struct ImagePageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ImagePageView' "$IPAGE")" = 1 ] \
   && [ "$(grep -c 'imgpage.load_failed' "$SRC")" = 0 ] \
   && [ "$(grep -c 'imgpage.load_failed' "$IPAGE")" = 1 ] \
   && [ "$(grep -c 'IMGPAGE open' "$SRC")" = 0 ]; then
  ok "GS99-1 图片页单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS99-1 拆分落位漂移（SRC 图片页定义=$(grep -c 'struct ImagePageView' "$SRC") IMGPAGE=$(grep -c 'struct ImagePageView' "$IPAGE")）"
fi
# GS99-2 构建接线：新文件全遍登记（45 遍次级
# 输入 + 自有 primary 遍 = 46）+ imgpage.o
# 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守
# 计数面；基数沿革：拆分 B4 增两遍 41→43；
# 拆分 B5 增两遍 43→45；拆分 B6 增一遍
# 45→46）。
if [ "$(grep -c 'MomentImagePage.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'imgpage.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentImagePage.swift"' "$SH"; then
  ok "GS99-2 图片页文件构建接线（69 遍 + imgpage.o ×2 + primary 在位）"
else
  bad "GS99-2 构建接线漂移（ImgPage=$(grep -c 'MomentImagePage.swift' "$SH") o=$(grep -c 'imgpage.o' "$SH")）"
fi

echo "[100] 上帝文件拆分 B4（refactor_godfile_split：诊断管线 Fmt + Diag 数据/日志 + FlowLayout 整段迁 MomentDiag.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS100-1 迁出单点 + 原文件零残留：四类型定
# 义与段内锚符号在 $SRC 恒零、在 $DIAG 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'enum Fmt' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum Fmt' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'final class DiagLog' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class DiagLog' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'struct FlowLayout' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct FlowLayout' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'final class ErrBadge' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class ErrBadge' "$DIAG")" = 1 ] \
   && [ "$(grep -c 'func diagFiltered' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func diagFiltered' "$DIAG")" = 1 ]; then
  ok "GS100-1 诊断管线单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS100-1 拆分落位漂移（SRC DiagLog 定义=$(grep -c 'final class DiagLog' "$SRC") DIAG=$(grep -c 'final class DiagLog' "$DIAG")）"
fi
# GS100-2 构建接线：新文件全遍登记（45 遍次
# 级输入 + 自有 primary 遍 = 46）+ diag.o 恰
# 2（自有遍产出 + 主链接行）+ primary 在位
# （集合对账本体在 DT46-6，本锁只守计数面；
# 基数沿革：拆分 B5 增两遍 43→45；拆分 B6
# 增一遍 45→46）。
if [ "$(grep -c 'MomentDiag.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'diag\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentDiag.swift"' "$SH"; then
  ok "GS100-2 诊断管线文件构建接线（69 遍 + diag.o ×2 + primary 在位）"
else
  bad "GS100-2 构建接线漂移（Diag=$(grep -c 'MomentDiag.swift' "$SH") o=$(grep -c 'diag\.o' "$SH")）"
fi

echo "[101] 上帝文件拆分 B4（refactor_godfile_split：诊断页 DiagView + DiagLogPage 整段迁 MomentDiagView.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS101-1 迁出单点 + 原文件零残留：两类型定
# 义与段内锚符号在 $SRC 恒零、在 $DIAGVIEW
# 恒恰一（回迁或复制第二份皆红）。
if [ "$(grep -c 'struct DiagView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct DiagView' "$DIAGVIEW")" = 1 ] \
   && [ "$(grep -c 'struct DiagLogPage' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct DiagLogPage' "$DIAGVIEW")" = 1 ] \
   && [ "$(grep -c 'DIAG export ok' "$SRC")" = 0 ] \
   && [ "$(grep -c 'DIAG export ok' "$DIAGVIEW")" = 1 ]; then
  ok "GS101-1 诊断页单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS101-1 拆分落位漂移（SRC DiagView 定义=$(grep -c 'struct DiagView' "$SRC") DIAGVIEW=$(grep -c 'struct DiagView' "$DIAGVIEW")）"
fi
# GS101-2 构建接线：新文件全遍登记（45 遍次
# 级输入 + 自有 primary 遍 = 46）+ diagview.o
# 恰 2（自有遍产出 + 主链接行）+ primary 在
# 位（集合对账本体在 DT46-6，本锁只守计数面；
# 基数沿革：拆分 B5 增两遍 43→45；拆分 B6
# 增一遍 45→46）。
if [ "$(grep -c 'MomentDiagView.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'diagview\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentDiagView.swift"' "$SH"; then
  ok "GS101-2 诊断页文件构建接线（69 遍 + diagview.o ×2 + primary 在位）"
else
  bad "GS101-2 构建接线漂移（DiagView=$(grep -c 'MomentDiagView.swift' "$SH") o=$(grep -c 'diagview\.o' "$SH")）"
fi

echo "[102] 上帝文件拆分 B5（refactor_godfile_split：行内标记 Marks 整段迁 MomentMarks.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS102-1 迁出单点 + 原文件零残留：类型定义
# 与段内锚符号在 $SRC 恒零、在 $MARKS 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'enum Marks' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum Marks' "$MARKS")" = 1 ] \
   && [ "$(grep -c 'static func dynFont' "$SRC")" = 0 ] \
   && [ "$(grep -c 'static func dynFont' "$MARKS")" = 1 ] \
   && [ "$(grep -c 'func applyHighlightTint' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func applyHighlightTint' "$MARKS")" = 1 ] \
   && [ "$(grep -c 'static func runs(from' "$SRC")" = 0 ] \
   && [ "$(grep -c 'static func runs(from' "$MARKS")" = 1 ]; then
  ok "GS102-1 行内标记单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS102-1 拆分落位漂移（SRC Marks 定义=$(grep -c 'enum Marks' "$SRC") MARKS=$(grep -c 'enum Marks' "$MARKS")）"
fi
# GS102-2 构建接线：新文件全遍登记（45 遍次
# 级输入 + 自有 primary 遍 = 46）+ marks.o
# 恰 2（自有遍产出 + 主链接行）+ primary 在
# 位（集合对账本体在 DT46-6，本锁只守计数面；
# 基数沿革：拆分 B6 增一遍 45→46）。
if [ "$(grep -c 'MomentMarks.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'marks\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentMarks.swift"' "$SH"; then
  ok "GS102-2 行内标记文件构建接线（69 遍 + marks.o ×2 + primary 在位）"
else
  bad "GS102-2 构建接线漂移（Marks=$(grep -c 'MomentMarks.swift' "$SH") o=$(grep -c 'marks\.o' "$SH")）"
fi

echo "[103] 上帝文件拆分 B5（refactor_godfile_split：语言族 LangStore + Lang 整段迁 MomentLang.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS103-1 迁出单点 + 原文件零残留：两类型定
# 义与段内锚符号在 $SRC 恒零、在 $LANGF 恒
# 恰一（回迁或复制第二份皆红）。
if [ "$(grep -c 'final class LangStore' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class LangStore' "$LANGF")" = 1 ] \
   && [ "$(grep -c 'enum Lang' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum Lang' "$LANGF")" = 1 ] \
   && [ "$(grep -c 'LANG init' "$SRC")" = 0 ] \
   && [ "$(grep -c 'LANG init' "$LANGF")" = 1 ] \
   && [ "$(grep -c 'static func nativeName' "$SRC")" = 0 ] \
   && [ "$(grep -c 'static func nativeName' "$LANGF")" = 1 ]; then
  ok "GS103-1 语言族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS103-1 拆分落位漂移（SRC LangStore 定义=$(grep -c 'final class LangStore' "$SRC") LANGF=$(grep -c 'final class LangStore' "$LANGF")）"
fi
# GS103-2 构建接线：新文件全遍登记（45 遍次
# 级输入 + 自有 primary 遍 = 46）+ lang.o
# 恰 2（自有遍产出 + 主链接行）+ primary 在
# 位（集合对账本体在 DT46-6，本锁只守计数面；
# 基数沿革：拆分 B6 增一遍 45→46）。
if [ "$(grep -c 'MomentLang.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'lang\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentLang.swift"' "$SH"; then
  ok "GS103-2 语言文件构建接线（69 遍 + lang.o ×2 + primary 在位）"
else
  bad "GS103-2 构建接线漂移（Lang=$(grep -c 'MomentLang.swift' "$SH") o=$(grep -c 'lang\.o' "$SH")）"
fi

echo "[104] 上帝文件拆分 B6（refactor_godfile_split：媒体解码族 MediaDecode + AnimImageView + ImageLoader + imgToneHex 整段迁 MomentMediaDecode.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS104-1 迁出单点 + 原文件零残留：三类型定
# 义与段内锚符号在 $SRC 恒零、在 $MDEC 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'enum MediaDecode' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum MediaDecode' "$MDEC")" = 1 ] \
   && [ "$(grep -c 'struct AnimImageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AnimImageView' "$MDEC")" = 1 ] \
   && [ "$(grep -c 'final class ImageLoader' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class ImageLoader' "$MDEC")" = 1 ] \
   && [ "$(grep -c 'func imgToneHex' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func imgToneHex' "$MDEC")" = 1 ]; then
  ok "GS104-1 媒体解码族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS104-1 拆分落位漂移（SRC MediaDecode 定义=$(grep -c 'enum MediaDecode' "$SRC") MDEC=$(grep -c 'enum MediaDecode' "$MDEC")）"
fi
# GS104-2 构建接线：新文件全遍登记（45 遍次
# 级输入 + 自有 primary 遍 = 46）+ mediadecode
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentMediaDecode.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'mediadecode\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentMediaDecode.swift"' "$SH"; then
  ok "GS104-2 媒体解码文件构建接线（69 遍 + mediadecode.o ×2 + primary 在位）"
else
  bad "GS104-2 构建接线漂移（MDEC=$(grep -c 'MomentMediaDecode.swift' "$SH") o=$(grep -c 'mediadecode\.o' "$SH")）"
fi

echo "[105] 上帝文件拆分 B7（refactor_godfile_split：段 29 令牌与玻璃族整段迁 MomentTokens.swift 立全局样式变量单源，纯搬移零数值变更；总图见 docs/reports/plan_godfile_split.md）"
# GS105-1 迁出单点 + 原文件零残留：段内十四
# 锚符号在 $SRC 恒零、在 $TOKENS 恒恰一（回
# 迁或复制第二份皆红）。
if [ "$(grep -cF 'struct HeightCappedLayout' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct HeightCappedLayout' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'enum MediaGeom' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'enum MediaGeom' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'enum T {' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'enum T {' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'enum Radius' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'enum Radius' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct GlassCard' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct GlassCard' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct GlassCompositeFace' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct GlassCompositeFace' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct CheckmarkGlyph' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct CheckmarkGlyph' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct CornerRect' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct CornerRect' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct LiftFrame' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct LiftFrame' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct EditStroke' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct EditStroke' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct ContentCard' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct ContentCard' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct OverlayCard' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct OverlayCard' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct RowPressStyle' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct RowPressStyle' "$TOKENS")" = 1 ] \
   && [ "$(grep -cF 'struct CardPressStyle' "$SRC")" = 0 ] \
   && [ "$(grep -cF 'struct CardPressStyle' "$TOKENS")" = 1 ]; then
  ok "GS105-1 令牌与玻璃族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS105-1 拆分落位漂移（SRC Radius 定义=$(grep -cF 'enum Radius' "$SRC") TOKENS=$(grep -cF 'enum Radius' "$TOKENS")）"
fi
# GS105-2 构建接线：新文件全遍登记（46 遍次
# 级输入 + 自有 primary 遍 = 47）+ tokens.o
# 恰 2（自有遍产出 + 主链接行）+ primary 在
# 位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentTokens.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'tokens\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentTokens.swift"' "$SH"; then
  ok "GS105-2 令牌文件构建接线（69 遍 + tokens.o ×2 + primary 在位）"
else
  bad "GS105-2 构建接线漂移（TOKENS=$(grep -c 'MomentTokens.swift' "$SH") o=$(grep -c 'tokens\.o' "$SH")）"
fi

echo "[106] 上帝文件拆分 B8（refactor_godfile_split：段 24 Md 族整段迁 MomentMdViews.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS106-1 迁出单点 + 原文件零残留：段内十锚
# 符号在 $SRC 恒零、在 $MDVIEWS 恒恰一（回
# 迁或复制第二份皆红）。改判沿革
# （refactor_math_jsc_svg §3.6）：公式成像
# 族再拆出——MathImageStore 改指 $MSTORE
# 恰一（$MDVIEWS 归零）、MdMathView 改指
# $MMVIEWS 恰一（$MDVIEWS 归零）、Math-
# HeightBox 随旧链退役三文件恒零。
if [ "$(grep -c 'enum MdRender' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum MdRender' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdImageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdImageView' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdTextGroupView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdTextGroupView' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdSegsView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdSegsView' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdBlockView' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdCalloutView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdCalloutView' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'final class MathImageStore' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class MathImageStore' "$MSTORE")" = 1 ] \
   && [ "$(grep -c 'final class MathImageStore' "$MDVIEWS")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$MDVIEWS")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$MSTORE")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$MMVIEWS")" = 0 ] \
   && [ "$(grep -c 'struct MdMathView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdMathView' "$MMVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdMathView' "$MDVIEWS")" = 0 ] \
   && [ "$(grep -c 'struct MdPreviewView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdPreviewView' "$MDVIEWS")" = 1 ]; then
  ok "GS106-1 Md 族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS106-1 拆分落位漂移（SRC MdRender 定义=$(grep -c 'enum MdRender' "$SRC") MDVIEWS=$(grep -c 'enum MdRender' "$MDVIEWS")）"
fi
# GS106-2 构建接线：新文件全遍登记（47 遍次
# 级输入 + 自有 primary 遍 = 48）+ mdviews.o
# 恰 2（自有遍产出 + 主链接行）+ primary 在
# 位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentMdViews.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'mdviews\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentMdViews.swift"' "$SH"; then
  ok "GS106-2 Md 文件构建接线（69 遍 + mdviews.o ×2 + primary 在位）"
else
  bad "GS106-2 构建接线漂移（MDVIEWS=$(grep -c 'MomentMdViews.swift' "$SH") o=$(grep -c 'mdviews\.o' "$SH")）"
fi

echo "[107] 上帝文件拆分 B9（refactor_godfile_split：段 14+22+23+25+27+28 块视图余族整段迁 MomentBlockViews.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS107-1 迁出单点 + 原文件零残留：段内九锚
# 符号在 $SRC 恒零、在 $BVIEWS 恒恰一（回
# 迁或复制第二份皆红）。
if [ "$(grep -c 'struct ListBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ListBlockView' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct GalleryBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct GalleryBlockView' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct GalleryTileDropDelegate' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct GalleryTileDropDelegate' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MusicPillView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MusicPillView' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct CardBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct CardBlockView' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'final class ShareState' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class ShareState' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct AttachmentRow' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AttachmentRow' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct AttachmentBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AttachmentBlockView' "$BVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct ImgTextBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ImgTextBlockView' "$BVIEWS")" = 1 ]; then
  ok "GS107-1 块视图余族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS107-1 拆分落位漂移（SRC ListBlockView 定义=$(grep -c 'struct ListBlockView' "$SRC") BVIEWS=$(grep -c 'struct ListBlockView' "$BVIEWS")）"
fi
# GS107-2 构建接线：新文件全遍登记（48 遍次
# 级输入 + 自有 primary 遍 = 49）+ blockviews
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentBlockViews.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'blockviews\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentBlockViews.swift"' "$SH"; then
  ok "GS107-2 块视图文件构建接线（69 遍 + blockviews.o ×2 + primary 在位）"
else
  bad "GS107-2 构建接线漂移（BVIEWS=$(grep -c 'MomentBlockViews.swift' "$SH") o=$(grep -c 'blockviews\.o' "$SH")）"
fi

echo "[108] 上帝文件拆分 B10（refactor_godfile_split：段 6 编辑器文本族整段迁 MomentEditorText.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS108-1 迁出单点 + 原文件零残留：段内两锚
# 符号在 $SRC 恒零、在 $ETEXT 恒恰一（回
# 迁或复制第二份皆红）。
if [ "$(grep -c 'final class EditorTextView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class EditorTextView' "$ETEXT")" = 1 ] \
   && [ "$(grep -c 'struct BlockTextView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct BlockTextView' "$ETEXT")" = 1 ]; then
  ok "GS108-1 编辑器文本族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS108-1 拆分落位漂移（SRC EditorTextView 定义=$(grep -c 'final class EditorTextView' "$SRC") ETEXT=$(grep -c 'final class EditorTextView' "$ETEXT")）"
fi
# GS108-2 构建接线：新文件全遍登记（49 遍次
# 级输入 + 自有 primary 遍 = 50）+ editortext
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentEditorText.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'editortext\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentEditorText.swift"' "$SH"; then
  ok "GS108-2 编辑器文本文件构建接线（69 遍 + editortext.o ×2 + primary 在位）"
else
  bad "GS108-2 构建接线漂移（ETEXT=$(grep -c 'MomentEditorText.swift' "$SH") o=$(grep -c 'editortext\.o' "$SH")）"
fi

echo "[109] 上帝文件拆分 B11（refactor_godfile_split：段 37–42 设置族整段迁 MomentSettings.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS109-1 迁出单点 + 原文件零残留：段内六锚
# 符号在 $SRC 恒零、在 $SETVIEWS 恒恰一（回
# 迁或复制第二份皆红）。WeatherView 去向定
# 判：随设置族入本文件（设置页导航引用与各
# 子页同列、文案全走 settings.* 键、骨架用
# 设置原子；与 MomentWeather.swift 仅服务
# 消费关系，与 BackupView 消费备份引擎同
# 型——计划文档 B11 记录）。
if [ "$(grep -c 'struct CompactTitle' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct CompactTitle' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct SettingsView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct SettingsView' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct BackupView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct BackupView' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct GesturesView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct GesturesView' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct WeatherView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct WeatherView' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct LanguageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct LanguageView' "$SETVIEWS")" = 1 ]; then
  ok "GS109-1 设置族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS109-1 拆分落位漂移（SRC SettingsView 定义=$(grep -c 'struct SettingsView' "$SRC") SETVIEWS=$(grep -c 'struct SettingsView' "$SETVIEWS")）"
fi
# GS109-2 构建接线：新文件全遍登记（50 遍次
# 级输入 + 自有 primary 遍 = 51）+ settings
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentSettings.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/settings.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentSettings.swift"' "$SH"; then
  ok "GS109-2 设置族文件构建接线（69 遍 + settings.o ×2 + primary 在位）"
else
  bad "GS109-2 构建接线漂移（SETVIEWS=$(grep -c 'MomentSettings.swift' "$SH") o=$(grep -c '"$OUT/settings.o"' "$SH")）"
fi

echo "[110] 上帝文件拆分 B12（refactor_godfile_split：段 2+3+4 数据层整段迁 MomentLibrary.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS110-1 迁出单点 + 原文件零残留：段内四锚
# 符号（BlockState/MemoItem/BootMode/
# Library）在 $SRC 恒零、在 $LIBRARY 恒恰一
# （回迁或复制第二份皆红）。
if [ "$(grep -c 'final class BlockState' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class BlockState' "$LIBRARY")" = 1 ] \
   && [ "$(grep -c 'struct MemoItem' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MemoItem' "$LIBRARY")" = 1 ] \
   && [ "$(grep -c 'enum BootMode' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum BootMode' "$LIBRARY")" = 1 ] \
   && [ "$(grep -c 'final class Library' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class Library' "$LIBRARY")" = 1 ]; then
  ok "GS110-1 数据层单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS110-1 拆分落位漂移（SRC Library 定义=$(grep -c 'final class Library' "$SRC") LIBRARY=$(grep -c 'final class Library' "$LIBRARY")）"
fi
# GS110-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ library
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentLibrary.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/library.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentLibrary.swift"' "$SH"; then
  ok "GS110-2 数据层文件构建接线（69 遍 + library.o ×2 + primary 在位）"
else
  bad "GS110-2 构建接线漂移（LIBRARY=$(grep -c 'MomentLibrary.swift' "$SH") o=$(grep -c '"$OUT/library.o"' "$SH")）"
fi

echo "[111] 上帝文件拆分 B13（refactor_godfile_split：段 18+19+20+21 编辑器视图族整段迁 MomentEditorView.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS111-1 迁出单点 + 原文件零残留：段内五锚
# 符号（CardEditSheets/BlockRow/EditorView/
# EditorHeaderView/scalarPrefix）在 $SRC 恒
# 零、在 $EVIEW 恒恰一（回迁或复制第二份皆
# 红）。
if [ "$(grep -c 'struct CardEditSheets' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct CardEditSheets' "$EVIEW")" = 1 ] \
   && [ "$(grep -c 'struct BlockRow' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct BlockRow' "$EVIEW")" = 1 ] \
   && [ "$(grep -c 'struct EditorView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct EditorView' "$EVIEW")" = 1 ] \
   && [ "$(grep -c 'struct EditorHeaderView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct EditorHeaderView' "$EVIEW")" = 1 ] \
   && [ "$(grep -c 'func scalarPrefix' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func scalarPrefix' "$EVIEW")" = 1 ]; then
  ok "GS111-1 编辑器视图族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS111-1 拆分落位漂移（SRC EditorView 定义=$(grep -c 'struct EditorView' "$SRC") EVIEW=$(grep -c 'struct EditorView' "$EVIEW")）"
fi
# GS111-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ editorview
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentEditorView.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/editorview.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentEditorView.swift"' "$SH"; then
  ok "GS111-2 编辑器视图文件构建接线（69 遍 + editorview.o ×2 + primary 在位）"
else
  bad "GS111-2 构建接线漂移（EVIEW=$(grep -c 'MomentEditorView.swift' "$SH") o=$(grep -c '"$OUT/editorview.o"' "$SH")）"
fi

echo "[112] 上帝文件拆分 B14（refactor_godfile_split：段 15+16 编辑器模型层整段迁 MomentEditorModel.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md）"
# GS112-1 迁出单点 + 原文件零残留：段内五锚
# 符号（SlashCmd/SlashCmds/ImageTarget/
# EditorScrollState/EditorModel）在 $SRC 恒
# 零、在 $EMODEL 恒恰一（回迁或复制第二份皆
# 红）。
if [ "$(grep -c 'struct SlashCmd' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct SlashCmd' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'enum SlashCmds' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum SlashCmds' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'struct ImageTarget' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ImageTarget' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'final class EditorScrollState' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class EditorScrollState' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'final class EditorModel' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class EditorModel' "$EMODEL")" = 1 ]; then
  ok "GS112-1 编辑器模型层单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS112-1 拆分落位漂移（SRC EditorModel 定义=$(grep -c 'final class EditorModel' "$SRC") EMODEL=$(grep -c 'final class EditorModel' "$EMODEL")）"
fi
# GS112-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ editormodel
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentEditorModel.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/editormodel.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentEditorModel.swift"' "$SH"; then
  ok "GS112-2 编辑器模型文件构建接线（69 遍 + editormodel.o ×2 + primary 在位）"
else
  bad "GS112-2 构建接线漂移（EMODEL=$(grep -c 'MomentEditorModel.swift' "$SH") o=$(grep -c '"$OUT/editormodel.o"' "$SH")）"
fi

echo "[113] 图标集单源（refactor/icons-single-source：SF Symbol 名收编 MomentIcons.swift 全局单源，消费面全量引单源；总图见 docs/reports/refactor_icons_single_source.md）"
# GS113-1 单源定义点 + 消费面零残留：enum
# Icons 定义恰一（$ICONS）；76 个符号名定义
# 逐值在位（抽钉六值跨族：photo/chevron.left.
# forwardslash.chevron.right/rectangle.split.
# 2x1/arrow.triangle.2.circlepath/bell.badge/
# hand.draw）；消费面字面量零残留——直接消费
# 形态（Image(systemName:"…" / systemImage:"…"）
# 与 icon 字段形态（icon:"…"）在主 App 全部
# 文件（除 $ICONS 本身与判外 widget 文件）恒
# 零（python 普查，口径 = 落码普查清单）。
if [ "$(grep -c 'enum Icons' "$ICONS")" = 1 ] \
   && has 'static let photo = "photo"' "$ICONS" \
   && has 'static let chevronLeftForwardslashChevronRight = "chevron.left.forwardslash.chevron.right"' "$ICONS" \
   && has 'static let rectangleSplit2x1 = "rectangle.split.2x1"' "$ICONS" \
   && has 'static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"' "$ICONS" \
   && has 'static let bellBadge = "bell.badge"' "$ICONS" \
   && has 'static let handDraw = "hand.draw"' "$ICONS"; then
  ok "GS113-1a 图标单源定义点 + 抽钉六值逐值在位"
else
  bad "GS113-1a 图标单源定义点/抽钉值漂移"
fi
GS113OUT=$(python3 - <<'PYEOF'
import re, glob, sys
files = [f for f in glob.glob("*.swift")
         if f not in ("MomentIcons.swift",
                      "MomentLiveOpsWidget.swift")]
direct = []
fields = []
for f in files:
    txt = open(f, encoding="utf-8").read()
    for m in re.finditer(
            r'(Image\(systemName:|UIImage\(systemName:'
            r'|systemImage:)\s*"([^"]+)"', txt, re.S):
        direct.append(f + ":" + m.group(2))
    for m in re.finditer(
            r'(?:icon:\s*|menuItem\(icon:\s*)"([^"]+)"',
            txt):
        fields.append(f + ":" + m.group(1))
print(f"GS113 census: direct={len(direct)} "
      f"fields={len(fields)}")
for d in direct + fields:
    print("GS113 DRIFT:", d)
sys.exit(1 if (direct or fields) else 0)
PYEOF
)
GS113CODE=$?
echo "$GS113OUT" | sed 's/^/  /'
if [ "$GS113CODE" = 0 ]; then
  ok "GS113-1b 消费面符号字面量零残留（直接消费 + icon 字段两形态，主 App 全文件）"
else
  bad "GS113-1b 消费面仍有散落符号字面量（见上 GS113 行）"
fi
# GS113-2 判外三类仍自持：widget 的 LiveOp
# Style.symbol/kindSymbol 定义与五处消费仍在
# widget 文件内（扩展单独编译、不可引主 App
# 文件）；开屏 NativeFailureSplashIcon 与
# DinoView 仍在 $SRC 自持（Canvas/SVG 路径、
# 无 SF 字面）。
if [ "$(grep -c 'static func symbol(kind' "$LIVEWIDGET")" = 1 ] \
   && [ "$(grep -c 'Image(systemName: LiveOpStyle.symbol' "$LIVEWIDGET")" = 5 ] \
   && has 'struct NativeFailureSplashIcon' "$SRC" \
   && has 'struct DinoView' "$HOMEF"; then
  ok "GS113-2 判外三类仍自持（widget LiveOpStyle / 开屏图标 / DinoView）"
else
  bad "GS113-2 判外自持漂移"
fi
# GS113-3 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ icons.o
# 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentIcons.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/icons.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentIcons.swift"' "$SH"; then
  ok "GS113-3 图标文件构建接线（69 遍 + icons.o ×2 + primary 在位）"
else
  bad "GS113-3 构建接线漂移（ICONS=$(grep -c 'MomentIcons.swift' "$SH") o=$(grep -c '"$OUT/icons.o"' "$SH")）"
fi

echo "[122] 上帝文件拆分 B15（段 30–36 首页冻结区整段迁 MomentHome.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md 四之十七；合流改判：原 [116] GS116 与 SF116 撞号，0.9.77 合流改判 [122] GS122，锁值/判据一字不动）"
# GS122-1 迁出单点 + 原文件零残留：段内八锚
# 在 $SRC 恒 0、在 $HOMEF 恰 1（定义单点）。
if [ "$(grep -c 'extension MemoItem {' "$SRC")" = 0 ] \
   && [ "$(grep -c 'extension MemoItem {' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'struct DinoView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct DinoView' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'final class AvatarHolder' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class AvatarHolder' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'struct AvatarView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AvatarView' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'struct HomeScrollProbe' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct HomeScrollProbe' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'enum HomeHeaderMath' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum HomeHeaderMath' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'struct ScrollOffsetSanitizer' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ScrollOffsetSanitizer' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'struct ListView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ListView' "$HOMEF")" = 1 ]; then
  ok "GS122-1 首页族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS122-1 拆分落位漂移（SRC ListView=$(grep -c 'struct ListView' "$SRC") HOMEF=$(grep -c 'struct ListView' "$HOMEF")）"
fi
# GS122-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ home.o
# 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentHome.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/home.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentHome.swift"' "$SH"; then
  ok "GS122-2 首页文件构建接线（69 遍 + home.o ×2 + primary 在位）"
else
  bad "GS122-2 构建接线漂移（HOMEF=$(grep -c 'MomentHome.swift' "$SH") o=$(grep -c '"$OUT/home.o"' "$SH")）"
fi

echo "[114] image.item 注册面触发面改判（fix_image_item_face_registry：注册真值由 UIKit 锚点细胞生命周期改押视图自身 SwiftUI 生命周期——0.9.71/0.9.74 三景采样恒 missing 的根治；键空间口径仍归 [87] BF87-1；组号沿革：本线自带 [98] IF98，0.9.75 合流时主线 [98] 已归拆分 B2 GS98，本组改判 [114] IF114）"
# IF114-1 构造单点：image.item 条目构造全仓
#   恰一（registerFace 内）、register/unreg-
#   ister 定义各恰一、属主 @State UUID 恰一。
# IF114-2 触发面对账：registerFace() 调用恰
#   3（onAppear + fileId/urlString 两 onChange
#   重注册）、unregisterFace() 调用恰 1
#   （onDisappear）、段内 UITestAnchor 零残
#   留（锚点注册退役——负对照：复入锚点或摘
#   任一触发点即红）。
# IF114-3 证据面：注册/注销 Diag 行各恰一，
#   复跑时序可判（register 在位而 tone 不符
#   = 加载面、register 全无 = 视图未在席）。
# B16 沿革：ItemImageView/FaceOwnerBox 随
# 段 8 迁 $IMGV，本组普查改读 $IMGV（注册
# 面文本一字不动、计数口径不变）。
IF114OUT=$(python3 - "$IMGV" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
i = src.find("struct ItemImageView")
j = src.find("\nstruct ", i + 1) if i >= 0 else -1
seg = src[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("ItemImageView segment missing")
if src.count('id: "image.item"') != 1:
    problems.append("image.item construction != 1")
if seg.count("private func registerFace()") != 1:
    problems.append("registerFace def != 1")
if seg.count("private func unregisterFace()") != 1:
    problems.append("unregisterFace def != 1")
if src.count("final class FaceOwnerBox: ObservableObject") != 1:
    problems.append("FaceOwnerBox class != 1")
if seg.count("@StateObject private var faceOwnerBox") != 1:
    problems.append("faceOwnerBox stateObject != 1")
if seg.count("owner: faceOwnerBox.id") != 2:
    problems.append("faceOwnerBox.id owner uses != 2")
if seg.count("UITestRegistry.shared.register(") != 1:
    problems.append("registry register != 1")
if seg.count("UITestRegistry.shared.unregister(") != 1:
    problems.append("registry unregister != 1")
reg_calls = len(re.findall(r"(?<!un)registerFace\(\)", seg))
if reg_calls != 4:
    problems.append(
        "registerFace occurrences %d != 4 (def+3 hooks)"
        % reg_calls)
if seg.count("unregisterFace()") != 2:
    problems.append(
        "unregisterFace occurrences %d != 2 (def+onDisappear)"
        % seg.count("unregisterFace()"))
if ".onDisappear" not in seg:
    problems.append("onDisappear hook missing")
if "UITestAnchor(" in seg:
    problems.append("UITestAnchor call residue in ItemImageView")
if "instance: faceInstance" not in seg:
    problems.append("faceInstance composition not wired")
if src.count("UITEST face image.item register ") != 1:
    problems.append("register diag != 1")
if src.count("UITEST face image.item unregister ") != 1:
    problems.append("unregister diag != 1")
if problems:
    print("IF114 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("IF114 OK")
PYEOF
)
if [ "$IF114OUT" = "IF114 OK" ]; then
  ok "IF114-1..3 image.item 注册触发面改判（构造单点/定义各一/属主盒稳定 UUID + 触发 3 注册 1 注销 + 锚点零残留 + 注册注销 Diag 各一）"
else
  bad "IF114 image.item 注册面漂移：$IF114OUT"
fi

echo "[115] 桥腿回根见证口径（fix_settings_bridge_root_witness，0.9.74 装机步 4 route=none 定因批；组号沿革：本线自带 [98] BR98，0.9.75 合流时主线 [98] 已归拆分 B2 GS98，本组改判 [115] BR115）"
# BR115 口径：bridge_returned_to_root 的红格定
# 因 = 探针回读面——根面条目在桥腿时段持续缺
# 席（读 nil 只可能是条目缺席：route 闭包恒非
# 空、注册点单点），?? "none" 把仪器缺席伪装成
# 路由读数；导航模型层回根写入权威无回写、现
# 象先于一卡式重构（定因全文见报告）。本组锁
# 仪器修法不回潮：三态读（缺席令牌与 route 值
# 域不相交、缺席支绝不回 ""）+ 回根见证两支
# （直读支 + 缺席时旁证合取：桥面注销且 home
# dest=settings）+ 断言 actual 见证三元组 +
# ensureSettingsRoot 失败留痕分类。负对照口
# 径：桥步轮询改回裸 route=="" 恰红；摘 dest
# 旁证恰红；routeRead 缺席支改回 "" 恰红。
BR115OUT=$(python3 - "$UITEST" <<'PYEOF'
import sys
uit = open(sys.argv[1], encoding="utf-8").read()
problems = []
i = uit.find("enum UITestScenarioSettings")
seg = ""
if i < 0:
    problems.append("settings scenario segment missing")
else:
    j = uit.find("\nenum ", i + 10)
    seg = uit[i:j] if j > 0 else uit[i:]
def slc(a, b):
    x = seg.find(a)
    if x < 0:
        return ""
    y = seg.find(b, x + len(a)) if b else len(seg)
    return seg[x:y if y >= 0 else len(seg)]
rr = slc("static func routeRead(", "static func rootReached(")
if not rr:
    problems.append("routeRead missing")
else:
    if 'return "surface_absent"' not in rr:
        problems.append("routeRead absent token missing")
    if 'return ""' in rr:
        problems.append(
            "routeRead absent branch must not return empty")
    if '?? "none"' in rr:
        problems.append("routeRead none rendering residue")
    if 'guard ctx.surface("settings.view")' not in rr:
        problems.append("routeRead surface guard missing")
rc = slc("static func rootReached(", "static func witnessText(")
if not rc:
    problems.append("rootReached missing")
else:
    if 'r == ""' not in rc:
        problems.append("rootReached direct branch missing")
    if 'r == "surface_absent"' not in rc:
        problems.append("rootReached absent branch missing")
    if 'ctx.surface("settings.bridge")' not in rc \
            or "== nil" not in rc:
        problems.append(
            "rootReached bridge-absent witness missing")
    if 'ctx.state("home.view", "dest")' not in rc \
            or '== "settings"' not in rc:
        problems.append(
            "rootReached dest witness missing")
wt = slc("static func witnessText(", "static func bridgeStep(")
if not wt:
    problems.append("witnessText missing")
else:
    if "bridgeSurface=" not in wt or "dest=" not in wt \
            or "routeRead(ctx)" not in wt:
        problems.append("witnessText triple incomplete")
bs = slc("static func bridgeStep()", "static func ensureSettingsRoot")
if not bs:
    problems.append("bridgeStep missing")
else:
    if "rootReached(ctx)" not in bs:
        problems.append("bridgeStep does not poll witness")
    if "witnessText(ctx)" not in bs:
        problems.append("bridgeStep actual lacks witness")
    if '"bridge_returned_to_root"' not in bs:
        problems.append("bridge return assertion missing")
    if 'route=\\"\\" after leg' in bs:
        problems.append("bridgeStep legacy readback residue")
es = slc("static func ensureSettingsRoot(", "static func languageStep(")
if not es:
    problems.append("ensureSettingsRoot missing")
else:
    if 'actions["closeRoute"]' not in es:
        problems.append("ensureSettingsRoot drive missing")
    if "witnessText(ctx)" not in es \
            or "rootReached=" not in es:
        problems.append(
            "ensureSettingsRoot witness trace missing")
if "leg; witness: " not in seg:
    problems.append("language leg note witness missing")
if seg.count('"surface_absent"') < 4:
    problems.append(
        "surface_absent census %d < 4"
        % seg.count('"surface_absent"'))
if problems:
    print("BR115 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BR115 OK")
PYEOF
)
if [ "$BR115OUT" = "BR115 OK" ]; then
  ok "BR115-1..4 三态读（缺席令牌/缺席支不回空）+ 回根见证两支（直读 + 桥面注销∧dest=settings 旁证）+ 桥步 actual 三元组/旧读法零残留 + 回根前置失败留痕分类"
else
  bad "BR115 桥腿回根见证口径漂移：$BR115OUT"
fi

echo "[116] 搜索文本字重跟随系统（fix_search_text_font_factory：裸 .font(.system(size:)) 不经 FontFactory、不响应系统粗体开关（legibility）——搜索字段/触发文字与同胶囊已走工厂的图标分叉，用户 2026-11-29 实报定因；全仓同症普查 266 处分类：(a) 常规档 160 处全改工厂出口、(b) 粗体档 88 处按工厂映射表判非同症（effectiveWeight(.bold) 恒等、两态恒粗）、(c) 判外 18 处（等宽数据/代码面 16 + 文字大小滑杆固定度量段 2）与 Widget 独立进程 1 处）"
# SF116 口径：锁机制不锁计数——残留裸字面必须
# 逐处落入在册白名单形态（粗体档 / 等宽 design /
# 滑杆判外段 / Widget 文件），任一常规档裸字面
# 回植恰红（SF116-2 形态锁）；搜索两面经工厂出
# 口在 searchCapsule 段内钉死且段内裸字面零残留
# （SF116-1）；AttributedString 构造点同族收口 +
# capsuleHeight 量测基准的 UIFont.systemFont 工
# 厂外出现点锁在该段内恰 2（SF116-3，DT36-1 白
# 名单同族）。负对照：搜索 TextField 回植裸
# .system(size: f15) → SF116-1/2 双红。
SF116OUT=$(python3 - <<'PYEOF'
import glob, re, sys
problems = []

def balance(s, start):
    depth = 0
    i = start
    while i < len(s):
        c = s[i]
        if c == '(':
            depth += 1
        elif c == ')':
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return -1

def font_exprs(src):
    """逐处产出 (行号, .font(...) 全式压平)。"""
    for m in re.finditer(r'\.font\(\.system\(', src):
        close = balance(src, m.start() + 5)
        if close < 0:
            continue
        expr = re.sub(r'\s+', ' ',
                      src[m.start():close + 1])
        yield src[:m.start()].count('\n') + 1, expr

app = open("MomentHomeHeader.swift", encoding="utf-8").read()
# SF116-1 搜索段钉（合流 0.9.77 改指：searchCapsule
# 随 ListView 段迁 MomentHome.swift，B15 合流对账；
# 锁值/判据不变，段改读 $HOMEF 同文件）
# 再改指（fix_home_scroll_perf）：胶囊随页眉迁
# MomentHomeHeader.swift 且为其末位成员，段尾
# 改文件尾；锁值/判据不变。
i = app.find("private var searchCapsule")
j = len(app)
seg = app[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("searchCapsule segment missing")
else:
    if ".system(size:" in seg:
        problems.append(
            "searchCapsule bare .system(size:) residue")
    if seg.count("FontFactory.font(size: f15, "
                 "weight: .regular)") != 1:
        problems.append(
            "search field factory regular outlet != 1")
    if seg.count("FontFactory.font(size: "
                 "groupFontSize, weight: .regular)") != 1:
        problems.append(
            "search trigger factory regular outlet != 1")

# SF116-2 残留形态白名单普查
ts = open("MomentTextSize.swift", encoding="utf-8").read()
slider_at = ts[:ts.find("struct TextSizeSliderControl")] \
    .count('\n') + 1 if "struct TextSizeSliderControl" in ts \
    else 10 ** 9
residue = 0
for fn in sorted(glob.glob("*.swift")):
    if fn == "MomentFontFactory.swift":
        continue
    src = open(fn, encoding="utf-8").read()
    for ln, expr in font_exprs(src):
        residue += 1
        if fn == "MomentLiveOpsWidget.swift":
            continue
        if fn == "MomentTextSize.swift" and ln >= slider_at:
            continue
        if "design:" in expr:
            continue
        if "weight: .bold" in expr \
                or ".weight(.bold)" in expr:
            continue
        problems.append(
            f"unregistered bare font literal {fn}:{ln}")
# 残留普查沿革：106 → 103（audit_full_20261129
# D-1：MomentBlockViews 三处 .bold 直填收编工
# 厂、退出残留集；白名单形态口径不变）→ 109
# （feat_recycle_bin：新文件 MomentRecycleBin
# 六处 .bold 直填随设置族形态登记入册，皆白
# 名单 bold 形、零未登记裸字面）→ 112
# （feat_bg_image_option：背景底表图面三钮
# .bold 直填随底表形态登记入册，同上）→ 18
# （refactor_bold_single_source：(b) 类粗体
# 档 app 内 93 处 + 等宽粗体桥指纹行 1 处收
# 编工厂、退出残留集；残留 18 = (c) 判外面
# （等宽/代码/滑杆段）17 + Widget 文件 1。
# 口径注：(b) 类当年「非同症」是呈现判读
# （effectiveWeight 对 .bold 恒等、两态恒
# 粗），本批是构造单源判读，两判不悖；
# SF116-2 的 bold 白名单形态在 app 内自此
# 恒空集、仅 Widget/design 形存续，机制锁
# 不变；粗体收口全仓普查归 [182] BS182）。
if residue != 18:
    problems.append(f"residue census {residue} != 18")

# SF116-3 AttributedString 构造 + 量测基准
allswift = ""
for fn in sorted(glob.glob("*.swift")):
    allswift += open(fn, encoding="utf-8").read()
if ".font = .system(" in allswift:
    problems.append("AttributedString bare .system residue")
ev = open("MomentEditorView.swift", encoding="utf-8").read()
if ev.count("a.font = FontFactory.font") != 1 \
        or ev.count("m.font = FontFactory.font") != 1:
    problems.append("slashHlText factory outlets drift")
hits = []
for fn in sorted(glob.glob("*.swift")):
    if fn == "MomentFontFactory.swift":
        continue
    src = open(fn, encoding="utf-8").read()
    for m in re.finditer(r'UIFont\.systemFont\(', src):
        hits.append((fn, src[:m.start()].count('\n') + 1))
ci = ev.find("private var capsuleHeight")
cj = ev.find("private var capsuleWidth", ci)
lo = ev[:ci].count('\n') + 1 if ci >= 0 else -1
hi = ev[:cj].count('\n') + 1 if cj >= 0 else -1
if len(hits) != 2 or any(
        fn != "MomentEditorView.swift"
        or not (lo <= ln < hi) for fn, ln in hits):
    problems.append(
        f"UIFont.systemFont out-of-factory census {hits}")
if problems:
    print("SF116 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SF116 OK")
PYEOF
)
if [ "$SF116OUT" = "SF116 OK" ]; then
  ok "SF116-1 搜索两面工厂常规档钉 + 段内裸字面零残留；SF116-2 残留 103 处全落白名单形态（粗体档/等宽/滑杆判外段/Widget）；SF116-3 AttributedString 构造收口 + 量测基准 UIFont.systemFont 锁 capsuleHeight 段内恰 2"
else
  bad "SF116 搜索文本字重跟随漂移：$SF116OUT"
fi
echo "[118] 图片首入闪骨架根治（fix_image_first_entry_flash 线一：解码在途合流 + 开篇预解码 + 首载度量）"
# renumber-note: was [116] PF116, renumbered to [118] PF118 at 0.9.76 assembly (group-number collision closeout; [116] kept by SF116; lock values and criteria unchanged).
# PF118 口径：首入闪的机制面三件——① 解码合
# 流（同键只许一份在途：insert/wait/remove/
# broadcast 四点同在 image(for:) 段内）；② 预
# 解码单点（prefetch 定义恰一、含探针跳过/
# 字节读/SVG 跳过三件 + EditorModel.init 段
# 内调用恰一、附件经 attIsImage 过滤）；③ 度
# 量（首载完成行 IMG load ok 恰一、逐 fid 命
# 中行 IMG hit 恰一、既有 reload ok/cachehit
# 行各恰一不漂移）。负对照口径：摘 decode-
# InFlight.insert 恰红；摘 init 内 prefetch
# 调用恰红；IMG load ok 行改名恰红。
PF118OUT=$(python3 - "$MDEC" "$EMODEL" <<'PYEOF'
import sys
mdec = open(sys.argv[1], encoding="utf-8").read()
emodel = open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(src, a, b):
    i = src.find(a)
    if i < 0:
        return ""
    j = src.find(b, i + len(a)) if b else len(src)
    return src[i:j if j >= 0 else len(src)]
img = seg(mdec, "static func image(for key: ImageSourceKey,",
          "/// 缓存只读探针")
if not img:
    problems.append("image(for:) segment missing")
else:
    for token in ("decodeInFlight.insert(ck)",
                  "decodeGate.wait()",
                  "decodeInFlight.remove(ck)",
                  "decodeGate.broadcast()"):
        if token not in img:
            problems.append("coalesce token missing: "
                            + token)
if mdec.count("private static var decodeInFlight") != 1:
    problems.append("decodeInFlight decl != 1")
pf = seg(mdec, "static func prefetch(fileIds:",
         "/// 解码产物回存")
if not pf:
    problems.append("prefetch segment missing")
else:
    for token in ("cachedImage(", "attachmentData(fid)",
                  "isSvgData(data)"):
        if token not in pf:
            problems.append("prefetch token missing: "
                            + token)
if mdec.count("static func prefetch(fileIds:") != 1:
    problems.append("prefetch def != 1")
ldr = seg(mdec, "final class ImageLoader",
          "/// 自检读面用图主色调")
if not ldr:
    problems.append("ImageLoader segment missing")
else:
    if ldr.count('"IMG load ok ') != 1:
        problems.append("IMG load ok line != 1")
    if ldr.count('"IMG hit ') != 1:
        problems.append("IMG hit line != 1")
    if ldr.count('"IMG reload ok') != 1:
        problems.append("IMG reload ok drifted")
    if ldr.count('"IMG cachehit（') != 1:
        problems.append("IMG cachehit drifted")
    if "loadWasStart" not in ldr:
        problems.append("loadWasStart missing")
init = seg(emodel, "init(item: MemoItem, library: Library) {",
           "/// 空段落节点")
if not init:
    problems.append("EditorModel.init segment missing")
else:
    if init.count("MediaDecode.prefetch(fileIds: pfIds") != 1:
        problems.append("init prefetch call != 1")
    if "MemoItem.attIsImage(" not in init:
        problems.append("init attIsImage filter missing")
    if 'b.type == "gallery"' not in init:
        problems.append("init gallery collection missing")
if problems:
    print("PF118 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("PF118 OK")
PYEOF
)
if [ "$PF118OUT" = "PF118 OK" ]; then
  ok "PF118-1..3 解码合流四点 + 预解码单点（定义/探针/读字节/SVG 跳过）与 init 触发（调用恰一/判图过滤/画廊收集）+ 度量行（load ok/hit 各恰一、旧行不漂移）"
else
  bad "PF118 图片首入根治机制漂移：$PF118OUT"
fi

echo "[117] 首启静默与看门狗前台计时（fix_image_first_entry_flash 线二：加载链括号 + 两段式 + Clock 锚定）"
# LW117 口径：① 加载链括号三行同在 load() 段
# （begin/open ok/reload ok），且开库/种子补
# 入/reload 三件全在 DispatchQueue.global 派
# 发之后（「首启一次性工作不在主线程同步执
# 行」的结构锁）；
# 锁面迁移（fix_scroll_arch_debt D3）：load
# 的 reload 工作点改判分阶 reloadStaged（同
# 位置、同在 global 派发后），工作 token 随
# 之改判 self.reloadStaged(lib:；reload ok
# 括号行随收尾迁入 completion 闭包、仍在
# load 段内且字面连写。锁意图不变。② 看门狗两段式（pending 行
# + grace 复查 + fired 行同在 armWatchdog 段）
# + 前台计时钩子定义各一、根视图 scenePhase
# 段内与 launchSuspend/launchResume 同点接
# 线；③ Clock 原点锚定在 Library.init 段。
# 负对照口径：摘 pending 行恰红；摘 scene-
# Phase 内 resumed 调用恰红；begin 行移出
# load 段恰红。
LW117OUT=$(python3 - "$LIBRARY" "$SRC" <<'PYEOF'
import re, sys
lib = open(sys.argv[1], encoding="utf-8").read()
src = open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(s, a, b):
    i = s.find(a)
    if i < 0:
        return ""
    j = s.find(b, i + len(a)) if b else len(s)
    return s[i:j if j >= 0 else len(s)]
init = seg(lib, "    init() {", "    private func judgePreviousLaunch")
if not init:
    problems.append("Library.init segment missing")
elif "_ = Clock.ms()" not in init:
    problems.append("Clock anchor missing in init")
load = seg(lib, "    func load() {", "    private func reload(")
if not load:
    problems.append("load() segment missing")
else:
    for token in ('"LAUNCH load begin"',
                  '"LAUNCH open ok ms=',
                  '"LAUNCH reload ok ms='):
        if token not in load:
            problems.append("load bracket missing: "
                            + token)
    disp = load.find("DispatchQueue.global")
    for token in ("MomentLibrary.open(",
                  "backfillDemoSeeds(",
                  "self.reloadStaged(lib:"):
        k = load.find(token)
        if k < 0:
            problems.append("load work missing: "
                            + token)
        elif disp < 0 or k < disp:
            problems.append(
                "one-time work not off-main: " + token)
arm = seg(lib, "private func armWatchdog()",
          "private func cancelWatchdog()")
if not arm:
    problems.append("armWatchdog segment missing")
else:
    for token in ('"RESCUE watchdog pending step="',
                  '"RESCUE watchdog fired step="',
                  "watchdogGraceSeconds",
                  "watchdogRecheckWork = recheck"):
        if token not in arm:
            problems.append("watchdog token missing: "
                            + token)
if lib.count("func watchdogSceneSuspended()") != 1:
    problems.append("watchdogSceneSuspended != 1")
if lib.count("func watchdogSceneResumed()") != 1:
    problems.append("watchdogSceneResumed != 1")
if not re.search(
        r"Library\.launchSuspend\(\)"
        r"[\s\S]{0,800}library\.watchdogSceneSuspended\(\)",
        src):
    problems.append("scenePhase suspend hook unwired")
if not re.search(
        r"Library\.launchResume\(\)"
        r"[\s\S]{0,400}library\.watchdogSceneResumed\(\)",
        src):
    problems.append("scenePhase resume hook unwired")
if problems:
    print("LW117 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("LW117 OK")
PYEOF
)
if [ "$LW117OUT" = "LW117 OK" ]; then
  ok "LW117-1..3 加载链括号三行 + 一次性工作全在后台派发后 + 看门狗两段式（pending/grace/fired）与前台计时钩子同点接线 + Clock 锚定 init"
else
  bad "LW117 首启机制漂移：$LW117OUT"
fi

echo "[119] 音乐卡补拉谓词与状态迁移（fix_music_card_hydrate：种子卡 meta null + status loading 被旧谓词整类排除、骨架永恒的根治；组号 MC119）"
# renumber-note: was [116] MC116, renumbered to [119] MC119 at 0.9.76 assembly (group-number collision closeout; lock values and criteria unchanged).
# MC119 口径：打开补拉谓词与 Web cards_fx 逐项等
# 价——跳过仅限「已有标题 meta 且 status 非
# loading」，loading 恒为待拉（打开时无在途进程
# 的 loading 是存量待拉、非真在途：真在途只存于
# 本会话内的 Task、init 快照每开篇只跑一趟）。
# 锁面：谓词等价式在位 + 旧排除集零残留 + MUSIC
# 全链打点（hydrate/resolve start/迁移/竞态放弃）
# + fetchLinkMeta 超时 20s 对齐原版 + 失败三因分
# 立打点。负对照口径：谓词改回排除 loading 恰
# 红；超时改回 10 恰红；摘任一 MUSIC 行恰红。
MC119OUT=$(python3 - "$EMODEL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
def slc(a, b):
    x = src.find(a)
    if x < 0:
        return ""
    y = src.find(b, x + len(a)) if b else len(src)
    return src[x:y if y >= 0 else len(src)]
hyd = slc("// 卡片补拉（Web hydrate 口径）",
          "materializeMdTrails()")
if not hyd:
    problems.append("hydrate segment missing")
else:
    if 'return metaTitle.isEmpty || status == "loading"' \
            not in hyd:
        problems.append("hydrate predicate not Web-equivalent")
    if '["ready", "input", "loading"]' in hyd:
        problems.append("legacy loading exclusion residue")
    if '"MUSIC hydrate memo=' not in hyd:
        problems.append("MUSIC hydrate diag missing")
    if "startResolveCard(b)" not in hyd:
        problems.append("hydrate does not drive resolve")
flm = slc("func fetchLinkMeta(", "func startResolveCard(")
if not flm:
    problems.append("fetchLinkMeta missing")
else:
    if "req.timeoutInterval = 20" not in flm:
        problems.append("meta fetch timeout not 20s")
    if "req.timeoutInterval = 10" in flm:
        problems.append("meta fetch legacy 10s residue")
    for frag in ["CARD meta fetch", "transport ",
                 "-> http ", "bad json"]:
        if frag not in flm:
            problems.append(
                "meta fetch failure diag missing: " + frag)
src2 = slc("func startResolveCard(", "func submitMusicInput(")
if not src2:
    problems.append("startResolveCard missing")
else:
    for frag in ["MUSIC resolve start", "platform=",
                 "reason=url-changed", "scheduleSave()",
                 '"ready"', '"error"']:
        if frag not in src2:
            problems.append(
                "resolve chain fragment missing: " + frag)
    if "\\(fromStatus)->\\(newStatus)" not in src2:
        problems.append("MUSIC status migration diag missing")
tag = slc("static func musicPlatformTag(", "func fetchLinkMeta(")
if not tag:
    problems.append("musicPlatformTag missing")
else:
    for frag in ['"netease"', '"qq"', '"apple"',
                 '"spotify"']:
        if frag not in tag:
            problems.append("platform tag missing: " + frag)
if problems:
    print("MC119 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MC119 OK")
PYEOF
)
if [ "$MC119OUT" = "MC119 OK" ]; then
  ok "MC119-1..4 补拉谓词 Web 等价（loading 恒待拉/旧排除集零残留）+ MUSIC 全链打点（hydrate/start/迁移/放弃）+ meta 超时 20s 与失败三因分立 + 平台标四类"
else
  bad "MC119 音乐卡补拉机制漂移：$MC119OUT"
fi


echo
echo "[120] 连删闪退根治（fix_consecutive_delete_crash：待删决策核心值键控/身份键控 + 删除链 Diag 耐久化 + 连删压测景；事故复盘与负对照见 docs/reports/fix_consecutive_delete_crash.md）"
# renumber-note: was [116] DC116, renumbered to [120] DC120 at 0.9.76 assembly (group-number collision closeout; lock values and criteria unchanged).
# DC120-1 机制接线（段内普查）：softRemove
# 身份键控（按 id 回模型现行项）+ 落盘失败中
# 止（guard persistDeletionMark）+ 落盘行与
# 刷盘点 + toast 呈现 arm（纯呈现，feat_
# recycle_bin 改判：旧 armDeletion 到期提交
# 机制退役）；两参 commit 值键控裁定 + 只读
# 拦截先于摘登记（顺序断言）；reload/派生经
# 核心三符号（commitVerdict/latestId/
# registrationOrder）。
DC120OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
def seg(start_marker, length=3500):
    i = src.find(start_marker)
    return src[i:i + length] if i >= 0 else ""
s = seg("func softRemove(_ item: MemoItem)")
if not s:
    problems.append("softRemove missing")
else:
    for needle in [
        "memos.first { $0.id == item.id }",
        "guard persistDeletionMark(it, atMs: now)",
        "软删落盘 id=",
        "DiagLog.shared.flushNow()",
        "presentUndoToast(id: item.id)",
    ]:
        if needle not in s:
            problems.append("softRemove: " + needle)
c = seg("armedAtMs: Int64) {")
if not c:
    problems.append("commit two-arg missing")
else:
    for needle in [
        "PendingDeletionCore.commitVerdict",
        "定删跳过（轮次已变）",
    ]:
        if needle not in c:
            problems.append("commit: " + needle)
    wb = c.find('writeBlocked("delete")')
    un = c.find("pendingDeletions[id] = nil")
    if wb < 0 or un < 0 or wb > un:
        problems.append("commit: writeBlocked must "
                        "precede unregister")
for needle in [
    "PendingDeletionCore.latestId",
    "PendingDeletionCore.registrationOrder",
]:
    if needle not in src:
        problems.append("library: " + needle)
if problems:
    print("DC120-1 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("DC120-1 OK")
PYEOF
)
if [ "$DC120OUT" = "DC120-1 OK" ]; then
  ok "DC120-1 待删机制接线（身份键控/落盘中止/toast 呈现 arm/值键控裁定/只读先拦后摘/核心三符号消费）"
else
  bad "DC120-1 待删机制接线漂移：$DC120OUT"
fi
# DC120-2 Diag 耐久面：flushNow 定义在位 +
# Library 删除链五落点（softRemove 落盘 +
# softRemove 提交点 / restorePendingDele-
# tion / commit / toast 呈现执行点）各一。
# 改判沿革：fix_single_delete_crash 增
# softRemove 提交点落点（变更落定后记行刷
# 盘、死亡窗二分），落点 3→4；feat_recycle_
# bin 改判：旧 undoDeletion 落点随其降为薄
# 包装迁入核心恢复单点 restorePendingDele-
# tion，落点总数守恒 4（0.9.81 合流对账）；
# fix_delete_crash_0981 增 toast 呈现段耐
# 久行落点（presentUndoToast 呈现执行点同
# 点记行刷盘，呈现段 P3），落点 4→5。
if has 'func flushNow()' "$DIAG" \
   && [ "$(grep -c 'DiagLog.shared.flushNow()' "$LIBRARY")" = 5 ]; then
  ok "DC120-2 删除链 Diag 耐久化（flushNow 定义 + 五落点刷盘）"
else
  bad "DC120-2 Diag 耐久面漂移（flushNow=$(grep -c 'func flushNow()' "$DIAG") sites=$(grep -c 'DiagLog.shared.flushNow()' "$LIBRARY")）"
fi
# DC120-3 核心行为表驱动 + 连删压测：
# MomentPendingDeletion.swift 与内嵌断言体
# 一起以宿主 swiftc 编译运行——值键控三态、
# 最近篇定序、多待删并存连删模拟（连删 4 →
# 提交 1 → 撤销最近 → 同篇再删 → 旧轮时刻提
# 交须 stale → 新轮提交 → 再水化登记序对
# 账），任一不符即红。断言体内含旧形态（在
# 位键控）对照：同场输入下旧形态会误提新
# 轮、核心拒——回植在位键控即红（负对照同
# 源）。feat_recycle_bin 改判：再水化段由
# 「按窗分流 expired/rearm」改判为登记序
# （全量登记、无过期列），判据意图（重启后
# 标记集确定性重建）不变。
DC120D=$(mktemp -d)
cat > "$DC120D/main.swift" <<'PDCEOF'
// 连删压测（verify [116] DC120-3）：待删核
// 心在合成标记集上的全程模拟。Library 的
// 副作用（落盘/真删/计时）不在此面——本面
// 只锁裁定与派生的机制真值。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 值键控三态表
check(PendingDeletionCore.commitVerdict(
    registeredAt: nil, armedAt: 100) == .absent,
    "verdict absent")
check(PendingDeletionCore.commitVerdict(
    registeredAt: 100, armedAt: 100) == .commit,
    "verdict commit")
check(PendingDeletionCore.commitVerdict(
    registeredAt: 200, armedAt: 100) == .stale,
    "verdict stale")

// 最近篇派生：空集 / 最大值 / 同值定序
check(PendingDeletionCore.latestId(
    in: [String: Int64]()) == nil, "latest empty")
check(PendingDeletionCore.latestId(
    in: ["a": 5, "b": 9, "c": 9]) == "b",
    "latest tie smallest id")
check(PendingDeletionCore.latestId(
    in: ["x": 1, "y": 2]) == "y", "latest max")

// 连删模拟：marks = 模型待删集的纯投影，
// 登记/摘除由本表按 Library 语义手工推进，
// 每步裁定只经核心。
var marks: [String: Int64] = [:]
for (i, id) in ["A", "B", "C", "D"].enumerated() {
    marks[id] = Int64(10_000 + i)
}
check(marks.count == 4, "burst 4 pending")
check(PendingDeletionCore.latestId(in: marks)
    == "D", "burst latest D")
// B 直提（捕获时刻 = 登记时刻）→ 提交、摘除
check(PendingDeletionCore.commitVerdict(
    registeredAt: marks["B"], armedAt: 10_001)
    == .commit, "burst commit B")
marks["B"] = nil
check(marks.count == 3, "burst 3 after commit")
// 撤销最近（D）→ 再删（新一轮 @10050）
marks["D"] = nil
check(PendingDeletionCore.latestId(in: marks)
    == "C", "after undo latest C")
marks["D"] = 10_050
check(PendingDeletionCore.latestId(in: marks)
    == "D", "round2 latest D")
// 旧轮提交（捕获 @10003）此刻提交 → stale，
// 登记不动（核心断言；旧形态对照见下）
check(PendingDeletionCore.commitVerdict(
    registeredAt: marks["D"], armedAt: 10_003)
    == .stale, "round1 timer stale")
check(marks["D"] == 10_050, "stale keeps round2")
// 新轮提交 → commit
check(PendingDeletionCore.commitVerdict(
    registeredAt: marks["D"], armedAt: 10_050)
    == .commit, "round2 commit")
marks["D"] = nil
check(marks.count == 2, "burst 2 after round2")

// 旧形态对照（负面对照锚）：在位键控对同场
// 输入（登记在位）恒放行——与核心 stale 裁
// 定分叉，证明本表能分辨缺陷形态；核心若回
// 植在位键控，上方 round1 timer stale 即红。
func legacyPresenceVerdict(registered: Bool)
    -> Bool { registered }
check(legacyPresenceVerdict(
    registered: marks["A"] != nil)
    && PendingDeletionCore.commitVerdict(
        registeredAt: 10_050, armedAt: 10_003)
        == .stale,
    "legacy shape diverges on stale input")

// 再水化登记序（feat_recycle_bin 改判）：
// 两态模型无过期分流——全量登记、计数与标
// 记集对账全等；序确定（atMs 升序、同值 id
// 升序），与输入序无关（乱序输入同结果）。
let order = PendingDeletionCore
    .registrationOrder(
        marks: [(id: "E", atMs: 17_999),
                (id: "A", atMs: 10_000),
                (id: "C", atMs: 10_002),
                (id: "B", atMs: 10_002)])
check(order.map { $0.id }
    == ["A", "B", "C", "E"],
    "registration order sorted")
check(order.count == 4,
    "registration keeps all")
let order2 = PendingDeletionCore
    .registrationOrder(
        marks: [(id: "B", atMs: 10_002),
                (id: "E", atMs: 17_999),
                (id: "C", atMs: 10_002),
                (id: "A", atMs: 10_000)])
check(order2.map { $0.id }
    == ["A", "B", "C", "E"],
    "registration order input-independent")

if failures == 0 {
    print("PENDING_DEL_PASS")
} else {
    print("PENDING_DEL_FAIL \(failures)")
    exit(1)
}
PDCEOF
SWIFTC116=""
for c116 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c116" ] && [ -x "$c116" ]; then
    SWIFTC116="$c116"; break
  fi
done
if [ -n "$SWIFTC116" ] \
   && "$SWIFTC116" -O -o "$DC120D/pd_test" \
        "$PDCORE" "$DC120D/main.swift" 2>"$DC120D/err.log" \
   && [ "$("$DC120D/pd_test" 2>/dev/null)" = "PENDING_DEL_PASS" ]; then
  ok "DC120-3 待删核心表驱动 + 连删压测全过（值键控三态/定序/连删模拟/再水化登记序对账）"
else
  bad "DC120-3 待删核心表驱动失败（swiftc=$SWIFTC116，详见编译/运行输出）"
  sed 's/^/    DC120-3: /' "$DC120D/err.log" | head -5
  "$DC120D/pd_test" 2>/dev/null | sed 's/^/    DC120-3: /' | head -5
fi
rm -rf "$DC120D"
# DC120-4 构建接线：新文件 69 遍（各遍清单
# + 自有 primary 遍；合流对账：B15 home 遍
# 登记后 56→57；B16 imgviews 遍登记后
# 57→58；单删根治批 homerows 遍登记后
# 58→59；回收页批 recyclebin 遍登记后
# 59→60；头像长按根治批 avatarpress 遍登
# 记后 60→61，0.9.81 合流）+ .o 两处（出
# .o + 链接行）。
if [ "$(grep -c 'MomentPendingDeletion.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'pendingdeletion.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentPendingDeletion.swift"' "$SH"; then
  ok "DC120-4 待删核心文件构建接线（69 遍 + pendingdeletion.o ×2 + primary 在位）"
else
  bad "DC120-4 构建接线漂移（PD=$(grep -c 'MomentPendingDeletion.swift' "$SH") o=$(grep -c 'pendingdeletion.o' "$SH")）"
fi
# DC120-5 连删压测景在位：注册（B27-2 守基
# 数）+ 分发 + 核心断言名（值键控探针/计数
# 对账）在景体内。
if has 'case "delete_burst_roundtrip"' "$BSCEN" \
   && has 'func deleteBurstSteps' "$BSCEN" \
   && has 'stale_commit_refused' "$BSCEN" \
   && has 'counts_reconciled' "$BSCEN"; then
  ok "DC120-5 连删压测景（注册/分发/值键控探针/计数对账断言）"
else
  bad "DC120-5 连删压测景缺失或断言漂移"
fi
echo "[134] IT134 派生图磁盘层 + 预取有界并发（fix_editor_image_face_refactor；组号沿革：原 [124] IT124 与 0.9.77 的 [124] CH124 撞号，0.9.78 合流改判 [134] IT134，锁值/判据一字不动）"
# IT134 机制锁：内存解码缓存成本上限装不下整
# 篇真实图集（0.9.76 真机定因：16 图 × 约
# 12.6MB > 96MB 上限），跨开篇留存押磁盘派生
# 层——锁其机制面：落盘层形制（Caches/
# MediaThumbs、512MB 帽、LRU 记行、动图跳过、
# 原子写）、写钩恰 2（解码汇合点 + SVG 光栅
# store）、diskImage 解析点（读派生 + 回填内
# 存 + 命中记行）、loader fid 支磁盘先行于原
# 始字节读、prefetch 有界并发 + 完成行 + 磁盘
# 级、prime 同 id 失效恰 1、逐出计数、EDT-62
# 扩相场景面。摘任一写钩 / 摘 loader 磁盘先
# 行 / 摘信号量恰红（负对照实跑留报告）。
IT134OUT=$(python3 - <<'PYEOF'
import sys
mdec = open("MomentMediaDecode.swift",
            encoding="utf-8").read()
uit = open("MomentBridgeUITest.swift",
           encoding="utf-8").read()

def seg(s, a, b):
    i = s.find(a)
    j = s.find(b, i + 1) if i >= 0 else -1
    return s[i:j] if i >= 0 and j > i else ""

thumb = seg(mdec, "enum MediaThumbStore",
            "final class ImageLoader")
disk = seg(mdec, "static func diskImage(",
           "/// 场景专用整表逐出")
prime = seg(mdec, "static func prime(fileId:",
            "static func prefetch(fileIds:")
pf = seg(mdec, "static func prefetch(fileIds:",
         "/// 解码产物回存")
ldr = seg(mdec, "final class ImageLoader",
          "\n}\n")

problems = []
if not ("MediaThumbs" in thumb
        and ".cachesDirectory" in thumb
        and "512 * 1024 * 1024" in thumb
        and "IMG thumb write" in thumb
        and "IMG thumb trim" in thumb
        and "static func remove(fid:" in thumb
        and "image.images == nil" in thumb
        and ".atomic" in thumb):
    problems.append("IT134-1 thumb store shape")
if mdec.count("MediaThumbStore.write(") != 2:
    problems.append("IT134-2 write hooks != 2")
if not ("MediaThumbStore.read(" in disk
        and "cache.setObject" in disk
        and "IMG disk hit" in disk):
    problems.append("IT134-3 diskImage resolve")
di = ldr.find("MediaDecode.diskImage(")
ad = ldr.find("library.attachmentData(fid)")
if not (di >= 0 and ad > di):
    problems.append("IT134-4 loader disk-first")
if not ("DispatchSemaphore(value: 4)" in pf
        and "IMG prefetch done" in pf
        and "diskImage(" in pf
        and "cachedImage(" in pf
        and "attachmentData(fid)" in pf
        and "isSvgData(data)" in pf):
    problems.append("IT134-5 prefetch parallel")
if not ("MediaThumbStore.remove(fid: fileId)"
        in prime
        and mdec.count("MediaThumbStore.remove(")
        == 1):
    problems.append("IT134-6 prime invalidation")
if not ("willEvictObject" in mdec
        and "IMG cache evict total=" in mdec
        and "evictAllDecoded" in mdec):
    problems.append("IT134-7 evict observability")
if not ("evictAllDecoded" in uit
        and "MediaThumbStore.exists" in uit
        and "IMG disk hit fid=" in uit
        and "thumbs_on_disk" in uit
        and "disk_hit_" in uit):
    problems.append("IT134-8 scenario disk phase")
if problems:
    print("IT134 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("IT134 OK")
PYEOF
)
if [ "$IT134OUT" = "IT134 OK" ]; then
  ok "IT134-1..8 派生图磁盘层（形制/写钩恰2/diskImage 回填/loader 磁盘先行/prefetch 有界并发+磁盘级/prime 失效/逐出计数/场景扩相）"
else
  bad "IT134 派生层机制漂移：$IT134OUT"
fi

echo "[121] 撤销/重做应用链根治（fix_undo_redo_apply：协调器保鲜 / 持焦重载 / 历史屏障 / 手势转发 / 去重选区刷新；组号沿革：[116] 已由在飞批次 SF116/MC116 占用，本组自 [117] 起编；UR121-4/7 于 refactor_undo_history_core 改判：屏障退役零残留 + 焦点不记账，见各注）"
# renumber-note: was [117] UR117, renumbered to [121] UR121 at 0.9.76 assembly (group-number collision closeout; [117] kept by LW117; lock values and criteria unchanged).
# UR121 机制普查（点名/段位式，非计数）：三症
# 根治的七个机制面逐项在位且段位关系正确——
# 任一回植旧形态（协调器不保鲜/重载后置/无版
# 本承接/会话直压 pushHistory/滑动识别器回
# 潮/undoManager 钉 nil/去重不刷 sel/场景旧
# 账）皆点名红。负对照见 fix_undo_redo_
# apply.md。
UR121OUT=$(python3 - "$ETEXT" "$EMODEL" "$UNDO" "$UITEST" <<'PYEOF'
import sys
etext = open(sys.argv[1], encoding="utf-8").read()
emodel = open(sys.argv[2], encoding="utf-8").read()
undo = open(sys.argv[3], encoding="utf-8").read()
uitest = open(sys.argv[4], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
# UR121-1 协调器 parent 每轮保鲜（updateUIView
# 段内在位且先于认领）。
uv = seg(etext, "func updateUIView(_ tv: UITextView",
         "func makeCoordinator()")
if uv.count("context.coordinator.parent = self") != 1:
    problems.append("UR121-1 parent refresh missing")
elif uv.find("context.coordinator.parent = self") \
        > uv.find("attemptInitialClaim(tv)"):
    problems.append("UR121-1 parent refresh not first")
# UR121-2 内容重载前置于焦点消费支（重载调用
# 先于 !initialClaim 支）。
if not uv or uv.find("reloadContent(tv)") < 0 \
        or uv.find("reloadContent(tv)") \
        > uv.find("if !initialClaim"):
    problems.append("UR121-2 reload not ahead of focus branches")
# UR121-3 applySnapshot 版本承接（+1、递归
# itemStates/nestedList、接线在位）。
ap = seg(emodel, "private func applySnapshot",
         "private func textUnit(")
cv = seg(emodel, "private static func carryVersions",
         "private func applySnapshot")
if "carryVersions(into: fresh, from: blocks)" not in ap:
    problems.append("UR121-3 carryVersions not wired")
if "b.nodeVersion = v + 1" not in cv \
        or "collect(b.itemStates)" not in cv \
        or "b.nestedList" not in cv:
    problems.append("UR121-3 carryVersions body drift")
# UR121-4 改判（refactor_undo_history_core）：
# 历史屏障 + 会话锚整组退役——本项由「屏障
# 四腿在位」改判为「退役零残留 + 焦点不记
# 账」：会话专用面声明/调用、屏障键声明/赋
# 值、屏障 Diag 字面在模型侧皆须为零；
# didBeginEditing 段内不得出现任何历史记录
# 调用形态。幻影免疫的正向行为锁在场景幻
# 影步（no_phantom_records + 深度账）与
# [137]。旧四腿判据的使命（撤销后焦点回落
# 不造幻影步、不清重做尾）由「焦点根本不进
# 历史」整类达成，不再逐腿设防。
if "func pushHistorySessionStart" in emodel \
        or "pushHistorySessionStart()" in emodel \
        or "pushHistorySessionStart()" in etext:
    problems.append("UR121-4 session-start face residue")
if "var historyBarrierKey" in emodel \
        or "historyBarrierKey =" in emodel:
    problems.append("UR121-4 barrier key residue")
if "EDIT undo barrier" in emodel:
    problems.append("UR121-4 barrier diag residue")
dbe = seg(etext, "func textViewDidBeginEditing",
          "func textViewDidEndEditing")
for tok in ("pushHistory(", "recordOpBoundary(",
            "noteTextWillChange("):
    if tok in dbe:
        problems.append(
            "UR121-4 didBeginEditing records history: "
            + tok)
if "?.pushHistory()" in etext:
    problems.append("UR121-4 direct pushHistory residue in ETEXT")
# UR121-5 手势转发面（转发类/覆写/注册空转/
# 视图返回转发实例 + 滑动识别器全仓零残留）。
mgr = seg(etext, "final class EngineUndoManager",
          "// ── 自适应高度 UITextView")
if "final class EngineUndoManager: UndoManager" not in etext:
    problems.append("UR121-5 manager class missing")
if mgr.count("engine?.undo()") != 1 \
        or mgr.count("engine?.redo()") != 1:
    problems.append("UR121-5 manager does not forward to funnel")
if "override func registerUndo(" not in mgr:
    problems.append("UR121-5 registerUndo not inert")
if "return engineUndo" not in etext:
    problems.append("UR121-5 undoManager does not return forwarder")
for token in ("installUndoSwipes", "undoSwipeFired",
              "numberOfTouchesRequired"):
    if token in etext or token in emodel:
        problems.append("UR121-5 swipe residue: " + token)
# UR121-6 核心去重 sel 刷新（文本馈入段内）。
nf = seg(undo, "mutating func noteTextWillChange",
         "mutating func performUndo")
if "undoStack[undoStack.count - 1].sel = sel" not in nf \
        or "selrefresh side=undo" not in nf:
    problems.append("UR121-6 dedup sel refresh missing")
# UR121-7 场景新账（幻影/重做存活/视图同步
# 断言名在位、旧幻影账零残留；幻影断言名
# 沿革：dedup_lines_3 → barrier_skips_3 →
# no_phantom_records，refactor_undo_history_
# core 改判）。
scn = seg(uitest, "enum UITestScenarioUndoRedo",
          "enum UITestScenario")
for name in ("no_phantom_records",
             "redo_tail_survives_sessions",
             "redo_reaches_replaced",
             "view_reverts_while_focused",
             "caret_restored",
             "post_undo_type_survives_split",
             "viewSyncStep()"):
    if name not in scn:
        problems.append("UR121-7 scenario assertion missing: "
                        + name)
if "dedup_lines_3" in scn:
    problems.append("UR121-7 legacy phantom accounting residue")
if problems:
    print("UR121 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("UR121 OK")
PYEOF
)
if [ "$UR121OUT" = "UR121 OK" ]; then
  ok "UR121-1..7 协调器保鲜 + 重载前置 + 版本承接 + 屏障退役（焦点不记账） + 手势转发（识别器零残留） + 去重选区刷新 + 场景新账"
else
  bad "UR121 撤销应用链机制漂移：$UR121OUT"
fi
echo "[133] 搜索胶囊图标定高正方盒对齐（fix_search_capsule_align：SF 符号裸排的盒是字体排版盒、不等名义边长且字形在盒内按基线偏置，与文本行盒按 HStack 盒中心对齐后字形错位、呈现高度不一，用户 2026-11-29 真机实报；组号沿革：原 [123] CA123 与 0.9.77 的 [123] GS123 撞号，0.9.78 合流改判 [133] CA133，锁值/判据一字不动；取段随 searchCapsule 迁 MomentHome.swift 改读同文件，与 SF116-1 同形）"
# CA133 口径：锁机制不锁像素——两面搜索图标
# 必须带定高正方盒、且盒边与该面图标字号同喂
# 点（展开 searchIconIn / 触发 searchIconOut，
# 与 Web SVG 盒边 = 其 size 参数同源同值），与
# 设置行定槽口径（SetRow 24 / BackupRow 28）同
# 型；盒在全文件各恰一（防第二处分叉副本）。
# 负对照：摘任一面 .frame 定盒 → 对应支恰红。
CA133OUT=$(python3 - <<'PYEOF'
import re, sys
problems = []
# 改指（fix_home_scroll_perf）：胶囊随页眉
# 迁 MomentHomeHeader.swift 且为其末位成
# 员，段尾改文件尾；锁值/判据不变。
app = open("MomentHomeHeader.swift", encoding="utf-8").read()
i = app.find("private var searchCapsule")
j = len(app)
seg = app[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("searchCapsule segment missing")
else:
    flat = re.sub(r'\s+', ' ', seg)
    parts = flat.split("Image(systemName: "
                       "Icons.magnifyingglass)")
    if len(parts) != 3:
        problems.append(
            f"capsule magnifier count {len(parts) - 1} != 2")
    else:
        # CA133-1 展开面：字号喂点与定盒边同点。
        if "size: searchIconIn," not in parts[1]:
            problems.append("expanded icon feed missing")
        if parts[1].count(".frame(width: searchIconIn,"
                          " height: searchIconIn)") != 1:
            problems.append(
                "expanded icon fixed box != 1 in its block")
        # CA133-2 触发面：字号喂点与定盒边同点。
        if "size: searchIconOut," not in parts[2]:
            problems.append("trigger icon feed missing")
        if parts[2].count(".frame(width: searchIconOut,"
                           " height: searchIconOut)") != 1:
            problems.append(
                "trigger icon fixed box != 1 in its block")
    # CA133-3 定盒全文件各恰一（防分叉副本）。
    aflat = re.sub(r'\s+', ' ', app)
    if aflat.count(".frame(width: searchIconIn,"
                   " height: searchIconIn)") != 1:
        problems.append("searchIconIn fixed box census != 1")
    if aflat.count(".frame(width: searchIconOut,"
                   " height: searchIconOut)") != 1:
        problems.append("searchIconOut fixed box census != 1")
if problems:
    print("CA133 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CA133 OK")
PYEOF
)
if [ "$CA133OUT" = "CA133 OK" ]; then
  ok "CA133-1 展开面图标定盒边与字号同喂点 searchIconIn；CA133-2 触发面同 searchIconOut；CA133-3 两定盒全文件各恰一"
else
  bad "CA133 搜索胶囊图标定盒对齐漂移：$CA133OUT"
fi

echo "[123] 上帝文件拆分 B16（refactor_godfile_split：段 8 图像视图族整段迁 MomentImageViews.swift，纯搬移零行为变更；总图见 docs/reports/plan_godfile_split.md；合流改判：原 [116] GS116 与 SF116/GS122(B15) 撞号，0.9.77 合流改判 [123] GS123，锁值/判据一字不动）"
# GS123-1 迁出单点 + 原文件零残留：段内七锚
# 符号（ZoomableImageView/FaceOwnerBox/
# ItemImageView/ImageBlockView/pickerFileName/
# PhotoPicker/MultiPhotoPicker）在 $SRC 恒
# 零、在 $IMGV 恒恰一（回迁或复制第二份皆
# 红）。ItemImageView 的 image.item 注册面
# 本体随段同迁、文本一字不动（注册面口径
# 仍由 [114] IF114 锁、改读 $IMGV）。
if [ "$(grep -c 'struct ZoomableImageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ZoomableImageView' "$IMGV")" = 1 ] \
   && [ "$(grep -c 'final class FaceOwnerBox' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class FaceOwnerBox' "$IMGV")" = 1 ] \
   && [ "$(grep -c 'struct ItemImageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ItemImageView' "$IMGV")" = 1 ] \
   && [ "$(grep -c 'struct ImageBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ImageBlockView' "$IMGV")" = 1 ] \
   && [ "$(grep -c 'func pickerFileName' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func pickerFileName' "$IMGV")" = 1 ] \
   && [ "$(grep -c 'struct PhotoPicker' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct PhotoPicker' "$IMGV")" = 1 ] \
   && [ "$(grep -c 'struct MultiPhotoPicker' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MultiPhotoPicker' "$IMGV")" = 1 ]; then
  ok "GS123-1 图像视图族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS123-1 拆分落位漂移（SRC ItemImageView 定义=$(grep -c 'struct ItemImageView' "$SRC") IMGV=$(grep -c 'struct ItemImageView' "$IMGV")）"
fi
# GS123-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ imgviews
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentImageViews.swift' "$SH")" = 70 ] \
   && [ "$(grep -c '"$OUT/imgviews.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentImageViews.swift"' "$SH"; then
  ok "GS123-2 图像视图文件构建接线（69 遍 + imgviews.o ×2 + primary 在位）"
else
  bad "GS123-2 构建接线漂移（IMGV=$(grep -c 'MomentImageViews.swift' "$SH") o=$(grep -c '"$OUT/imgviews.o"' "$SH")）"
fi

echo "[124] Color hex 解析单源（拆分附带收编 B17：MomentApp 段 45 private Color(hex:) 收编 MomentTokens 的 T.rgbOf 解析核，行为逐值等价；报告 docs/reports/refactor_colorhex_consolidate.md；合流改判：原 [116] CH116 与 SF116/GS122/GS123 撞号，0.9.77 合流改判 [124] CH124，锁值/判据一字不动）"
# CH124-1 定义单源 + 原文件零残留：init(hex:
# 全仓（./*.swift）恒恰 1、在 $TOKENS 恒恰 1、
# 在 $SRC 恒 0；private extension Color 全仓
# 恒 0（回植旧 private 扩展恰红：定义面与私
# 有面两腿同破）。消费点 9 处全在 $SRC 段 45
# 开屏族、文本未动（签名同形收编）。
if [ "$(grep -h 'init(hex:' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && [ "$(grep -c 'init(hex:' "$TOKENS")" = 1 ] \
   && [ "$(grep -c 'init(hex:' "$SRC")" = 0 ] \
   && [ "$(grep -h 'private extension Color' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -c 'Color(hex:' "$SRC")" = 9 ]; then
  ok "CH124-1 Color(hex:) 定义单源（全仓恰 1 @ MomentTokens、MomentApp 定义零残留、private 扩展零残留、消费 9 点在位）"
else
  bad "CH124-1 Color(hex:) 单源漂移（全仓定义=$(grep -h 'init(hex:' ./*.swift | wc -l | tr -d ' ') TOKENS=$(grep -c 'init(hex:' "$TOKENS") SRC定义=$(grep -c 'init(hex:' "$SRC") 消费=$(grep -c 'Color(hex:' "$SRC")）"
fi
# CH124-2 等价语义锁（机制而非文本巧合）：单
# 源体内规范形支走 T.rgbOf 解析核、旧支保留
# UInt64 低 24 位掩码 + 失败回退 0xFFFFFF
# 白（改坏回退值恰红）；回白与 T.colorOf 的
# 回 .clear 分工不互代（colorOf 回清腿恒在）。
CH124SEG=$(awk '/^extension Color \{/,/^extension UIColor/' "$TOKENS")
if echo "$CH124SEG" | grep -q 'T\.rgbOf(hex)' \
   && echo "$CH124SEG" | grep -q 'UInt64(raw, radix: 16) ?? 0xFFFFFF' \
   && echo "$CH124SEG" | grep -q 'opacity: 1' \
   && grep -q 'guard let rgb = rgbOf(hex) else { return .clear }' "$TOKENS"; then
  ok "CH124-2 单源双支等价（规范形走 T.rgbOf 核 + 旧支 UInt64 掩码回白 0xFFFFFF、colorOf 回清分工不变）"
else
  bad "CH124-2 Color(hex:) 等价语义漂移（rgbOf 支/回白支/回清分工任一缺失）"
fi

echo "[125] 撤销步进同态跳步 + 三指手势单主 + 场景委托链量法（fix_undo_view_sync_step7：核心消费侧跳幻影 / UndoSwipeEngine 滚动视图级投递 + 系统编辑手势面退场 / viewSyncStep 弃 insertText；组号沿革：[122]–[124] 已由在飞批次预留，本组自 [125] 起编）"
# UR125 机制普查 + 核心表驱动：一次撤销/
# 重做调用必须恰落一个可见步（同态条目在核
# 心步进单点整段跳过、不在消费方打补丁）；
# 三指手势的识别与投递在滚动视图级单主（文
# 本视图小条识别器与 undoManager 转发两代死
# 路不许回潮）；场景视图同步步的量法必须走
# 委托链（insertText 绕过 shouldChange、非
# 键盘等价物，零残留）。负对照见
# fix_undo_view_sync_step7.md。
UR125OUT=$(python3 - "$UNDO" "$DRAG" "$ETEXT" "$EVIEW" "$EMODEL" "$UITEST" <<'PYEOF'
import sys
undo = open(sys.argv[1], encoding="utf-8").read()
drag = open(sys.argv[2], encoding="utf-8").read()
etext = open(sys.argv[3], encoding="utf-8").read()
eview = open(sys.argv[4], encoding="utf-8").read()
emodel = open(sys.argv[5], encoding="utf-8").read()
uitest = open(sys.argv[6], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
# UR125-1 撤销侧同态跳步（核心步进段内：键
# 等判据 + 整段丢弃 + step-skip 留痕）。
pu = seg(undo, "mutating func performUndo",
         "mutating func performRedo")
if "top.key == currentKey" not in pu \
        or "undoStack.removeLast()" not in pu \
        or "step-skip side=undo" not in pu:
    problems.append("UR125-1 undo phantom skip missing")
# UR125-2 重做侧镜像跳步。
pr = seg(undo, "mutating func performRedo",
         "\n}\n")
if "top.key == currentKey" not in pr \
        or "redoStack.removeLast()" not in pr \
        or "step-skip side=redo" not in pr:
    problems.append("UR125-2 redo phantom skip missing")
# UR125-4 三指手势引擎（滚动视图级单主：双
# 向三指识别器 + 路线行 + armed 行 + pan 触
# 点钳 + 锚点绑定与行构建点传参）。
eng = seg(drag, "final class UndoSwipeEngine",
          "/// 行级注册锚点")
if "final class UndoSwipeEngine" not in drag:
    problems.append("UR125-4 swipe engine missing")
if eng.count("numberOfTouchesRequired = 3") != 2 \
        or ".left" not in eng or ".right" not in eng:
    problems.append("UR125-4 swipe recognizers drift")
if "EDIT undo route system-gesture" not in eng \
        or "EDIT redo route system-gesture" not in eng \
        or "EDIT gesture swipe armed" not in eng:
    problems.append("UR125-4 swipe route/arm lines missing")
if "maximumNumberOfTouches = 1" not in eng:
    problems.append("UR125-4 pan touch cap missing")
if "UndoSwipeEngine.engine(for: sv)" not in drag \
        or ".bind(editor: anchor.editor)" not in drag:
    problems.append("UR125-4 swipe bind not wired in anchor")
if "var editor: EditorModel?" not in drag:
    problems.append("UR125-4 anchor editor field missing")
if "editor: editor" not in eview[eview.find(
        "DragPressAnchor("):eview.find(
        "DragPressAnchor(") + 400]:
    problems.append("UR125-4 call site does not pass editor")
# UR125-5 系统编辑手势面退场（文本视图 .none
# 单处 + 转发面保留：摇一摇/菜单面不误伤）。
if etext.count(
        "override var editingInteractionConfiguration") != 1 \
        or ".none }" not in seg(
            etext,
            "override var editingInteractionConfiguration",
            "override func paste"):
    problems.append("UR125-5 editing gestures not retired")
if "final class EngineUndoManager" not in etext:
    problems.append("UR125-5 forwarding manager removed")
# UR125-6 场景量法（委托链驱动在位且视图同
# 步步三处调用、insertText 调用零残留）。
scn = seg(uitest, "enum UITestScenarioUndoRedo",
          "enum UITestScenario")
if "static func typeViaDelegateChain" not in scn:
    problems.append("UR125-6 chain driver missing")
vs = seg(scn, "static func viewSyncStep()",
         "static func clampStep()")
if vs.count("typeViaDelegateChain(") < 3:
    problems.append("UR125-6 viewSyncStep not on chain driver")
if ".insertText(" in scn:
    problems.append("UR125-6 insertText residue in undo scenario")
# UR125-7 漏斗单点不移（跳步只在核心：模型
# undo/redo 仍各直调核心步进一次、无消费方
# 预剥栈）。
mu = seg(emodel, "func undo() {", "func redo() {")
mr = seg(emodel, "func redo() {", "/// 正文字数")
if mu.count("history.performUndo(") != 1 \
        or mr.count("history.performRedo(") != 1:
    problems.append("UR125-7 funnel call drift")
if "undoStack.removeLast" in emodel \
        or "redoStack.removeLast" in emodel:
    problems.append("UR125-7 consumer-side stack peel residue")
if problems:
    print("UR125 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("UR125 OK")
PYEOF
)
if [ "$UR125OUT" = "UR125 OK" ]; then
  ok "UR125-1/2/4/5/6/7 同态跳步（核心双侧） + 手势引擎接线 + 系统面退场 + 场景委托链量法 + 漏斗单点"
else
  bad "UR125 撤销步进/手势机制漂移：$UR125OUT"
fi
# UR125-3 核心同态跳步表驱动：MomentUndo
# .swift 与内嵌断言体一起以宿主 swiftc 编
# 译运行——单幻影跳过落真实步（当前态只压
# redo 一次）、全幻影抽干返 nil 且 redo 不
# 动、无幻影时零跳步、重做侧镜像、打字又删
# 回的净零爆发不留幻影步，任一不符即红。
U125D=$(mktemp -d)
cat > "$U125D/main.swift" <<'U125EOF'
// 同态跳步表驱动（verify [125] UR125-3）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 单幻影：真实步 A 之上压同态锚 S，当前 = S
// → 一次撤销跳过锚、恰落 A；当前态只压
// redo 一次（redo 深 1、顶 = S）。
var ev1: [String] = []
var g1 = UndoHistoryCore<String>()
g1.eventSink = { ev1.append($0) }
_ = g1.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = g1.recordOpBoundary(payload: "S", key: "S",
                        sel: nil)
let t1 = g1.performUndo(currentPayload: "S",
                        currentKey: "S",
                        currentSel: nil)
check(t1?.payload == "A", "g1 skip lands real step")
check(g1.undoDepth == 0 && g1.redoDepth == 1,
      "g1 depths after skip-step")
check(ev1.contains { $0.contains("step-skip side=undo n=1") },
      "g1 skip event logged")
let r1 = g1.performRedo(currentPayload: "A",
                        currentKey: "A",
                        currentSel: nil)
check(r1?.payload == "S", "g1 redo returns to S")

// 全幻影：栈内只有同态锚 → 抽干返 nil、
// redo 不动（不伪造重做尾）、canUndo 归假。
var g2 = UndoHistoryCore<String>()
_ = g2.recordOpBoundary(payload: "S", key: "S",
                        sel: nil)
let t2 = g2.performUndo(currentPayload: "S",
                        currentKey: "S",
                        currentSel: nil)
check(t2 == nil && g2.undoDepth == 0
      && !g2.canRedo && !g2.canUndo,
      "g2 all-phantom drains, redo untouched")

// 无幻影：栈顶异态 → 零跳步、照常一步、
// 无 step-skip 事件。
var ev3: [String] = []
var g3 = UndoHistoryCore<String>()
g3.eventSink = { ev3.append($0) }
_ = g3.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
let t3 = g3.performUndo(currentPayload: "B",
                        currentKey: "B",
                        currentSel: nil)
check(t3?.payload == "A", "g3 plain step")
check(!ev3.contains { $0.contains("step-skip") },
      "g3 no skip event")

// 混合链不受扰：连续 undo×2 → redo×1 的
// 常规往返（每步栈顶皆异态）深度与落点与
// 旧语义逐值一致、零跳步事件。
var ev4: [String] = []
var g4 = UndoHistoryCore<String>()
g4.eventSink = { ev4.append($0) }
_ = g4.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = g4.recordOpBoundary(payload: "B", key: "B",
                        sel: nil)
_ = g4.performUndo(currentPayload: "C",
                   currentKey: "C", currentSel: nil)
_ = g4.performUndo(currentPayload: "B",
                   currentKey: "B", currentSel: nil)
let r4 = g4.performRedo(currentPayload: "A",
                        currentKey: "A",
                        currentSel: nil)
check(r4?.payload == "B" && g4.redoDepth == 1
      && g4.undoDepth == 1, "g4 mixed chain sane")
check(!ev4.contains { $0.contains("step-skip") },
      "g4 no skip event")

// g5：redo 同态直构——recordOpBoundary
// 压 A；performUndo（当前 B）→ redo [B]；
// 外部把文档改回 B 态后（键 = B）再调
// performRedo（当前 B）：栈顶 B 同态应跳
// 过、其下无条目 → nil、redo 抽干、undo
// 不动（深 0）。
var ev5: [String] = []
var g5 = UndoHistoryCore<String>()
g5.eventSink = { ev5.append($0) }
_ = g5.recordOpBoundary(payload: "A", key: "A",
                        sel: nil)
_ = g5.performUndo(currentPayload: "B",
                   currentKey: "B", currentSel: nil)
let t5 = g5.performRedo(currentPayload: "B",
                        currentKey: "B",
                        currentSel: nil)
check(t5 == nil && g5.redoDepth == 0
      && g5.undoDepth == 0,
      "g5 redo phantom skipped to empty")
check(ev5.contains { $0.contains("step-skip side=redo n=1") },
      "g5 redo skip event logged")

// 净零爆发：锚 K0 → 键入（首键去重）→ 窗
// 内续键 → 文档被删回 K0（当前键 = K0）：
// 撤销不得弹出同态锚呈无事发生——跳过后
// 栈空返 nil、canUndo 归假。
var g6 = UndoHistoryCore<String>()
_ = g6.recordOpBoundary(payload: "K0", key: "K0",
                        sel: nil)
_ = g6.noteTextWillChange(entry: { ("K0", "K0") },
                          sel: nil, now: 100.0)
_ = g6.noteTextWillChange(entry: { ("K0x", "K0x") },
                          sel: nil, now: 100.2)
let t6 = g6.performUndo(currentPayload: "K0",
                        currentKey: "K0",
                        currentSel: nil)
check(t6 == nil && !g6.canUndo,
      "g6 net-zero burst leaves no phantom")

if failures == 0 {
    print("UNDO_SKIP_PASS")
} else {
    print("UNDO_SKIP_FAIL \(failures)")
    exit(1)
}
U125EOF
SWIFTC125=""
for c125 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c125" ] && [ -x "$c125" ]; then
    SWIFTC125="$c125"; break
  fi
done
if [ -n "$SWIFTC125" ] \
   && "$SWIFTC125" -O -o "$U125D/skip_test" \
        "$UNDO" "$U125D/main.swift" 2>"$U125D/err.log" \
   && [ "$("$U125D/skip_test" 2>/dev/null)" = "UNDO_SKIP_PASS" ]; then
  ok "UR125-3 核心同态跳步表驱动全过（单幻影落真步/全幻影抽干/无幻影零跳/重做镜像/净零爆发）"
else
  bad "UR125-3 核心同态跳步表驱动失败（swiftc=$SWIFTC125）"
  sed 's/^/    UR125-3: /' "$U125D/err.log" | head -5
  "$U125D/skip_test" 2>/dev/null | sed 's/^/    UR125-3: /' | head -5
fi
rm -rf "$U125D"

echo "[126] 设置栈呈现形态 item 化（fix_settings_bridge_return_step4，0.9.76 装机步 4 再红定因批；组号沿革：[122]–[125] 已预留他线，本组自 [126] 起编）"
# BR126 口径：0.9.76 复跑步 4 三元组
# route=surface_absent bridgeSurface=
# present dest=surface_absent——按 [115]
# 已校准口径 + Diag 旁证（桥页双次
# onAppear、根面 onAppear 不再触发、同
# 跑天气/诊断腿同驱动可回）定层 = app
# 呈现层：isPresented 派生绑定 + switch
# 现读 route 构造目标页的双份表示形态
# 下，桥目标写 nil 后呈现不退。根治落
# app 单点：目的地改 item 形态（呈现态
# 即路由值、目标页由 item 构造、转发绑
# 定直通 nav.route），七页本体与全部
# route 写入点不变（行为等价；feat_
# recycle_bin 后为八页，普查随之扩名）；
# 另加 SET route 迁移打点使复跑可分「写未
# 落/写已落呈现未退」。本组锁：item 形
# 态与转发绑定在位、旧派生绑定形态零
# 残留（0.9.78 组版改判隔离单例、见
# 下）、目的地八页普查恒等、路由打点
# 在位、Sub Hashable 显式声明、场景侧
# 桥步驱动不增点（防消费方补丁：回根
# 驱动恒为根面 openBridge/closeRoute
# 两点，桥面动作调用零）。负对照口径：
# 目的地改回 isPresented 恰红；目的地
# 摘一页恰红；摘路由打点恰红；桥步加
# 桥面 close 调用恰红。定因全文见报告
# fix_settings_bridge_return_step4.md。
# 组版构建门改判（0.9.78）：构建 target
# 恒 iOS 16.0、item 形态为 iOS 17+ API
# 直用构建报错——目的地改可用性双形
# （SettingsDestinationModifier：17+
# item 单份表示、16 回退旧派生形），目
# 标页构造收单点 SettingsSubPage；
# BR126-2 自「旧形零残留」改判「旧形
# 隔离单例」（全文件恰一处且在回退支
# 内），判据强度不变（双形共用构造点
# 计数锁 = 2）。
# 急修再改判（fix_settings_tap_dead，
# 0.9.78 装机实报）：双形形态装机全灭
# ——设置页几乎所有行点按无呈现（Diag
# route 写入全落、无一呈现留存，定因见
# fix_settings_tap_dead.md）；用户已裁
# target 抬 17 + 回退支退役，落码回
# body 直挂 item 单份表示、双形 modif-
# ier 整组删除。本组随之改判：BR126-1
# 锁直挂形态（body 链内 item 调用 + 转
# 发绑定、modifier 全文件零残留）、
# BR126-2 回改「旧形零残留」（派生绑
# 定 get 计数 = 0）、BR126-3 构造点计
# 数 2 → 1（直挂单点）；判据强度不变
# （回植双形/旧形任一恰红，[136] 另锁
# 注册间接层全仓禁入）。
# 裁定再改判（fix_bridge_return_step4_
# adjudicate，0.9.79 装机复跑）：步 4
# 同签名再红且同窗 SET route 全段无
# (root) 行——恰触发原报告 §五决策树
# 首支（无 (root) 行 → 回模型/驱动层
# 续查）；新证据（全段迁移序 + 步 2/3
# 106/207ms 快过 = 其模型读 poll 仅写
# 落才成立 + 全仓产品码 route=nil 直
# 写零处、唯一处即自检锚自身）推翻原
# 「驱动等价」前提：closeRoute 关页直
# 写自始非产品路径（产品返回恒经目标
# 页 dismiss），原 BR126-6 防补丁锁的
# 归属前提（呈现层缺陷）就此撤销。
# BR126-6 改判换形：桥步驱动恒两点 =
# 开页根面 openBridge 直写 + 回根桥面
# dismiss（产品返回路径本人）；桥步内
# closeRoute 零残留、设置段 dismiss
# 调用只许在桥步（恰一）。判据强度不
# 变（回植 closeRoute 回根/他步冒用
# dismiss 任一恰红）；机制全锁见新组
# [152] BR152，定因全文见该报告。
# 产线再改判（fix_settings_step4_
# witness，0.9.82 装机复跑）：步 4 驱
# 动改判已生效——dismiss 真回根（根
# 面在席直读 route=""、桥面注销、
# 821ms 收口，bridge_returned_to_
# root 支一真绿），唯 return_diag_
# witness 红：SET route 的 .onChange
# 产线系于根面渲染/更新周期，快速连
# 续导航（根面持续被覆盖/转场中）下
# →nil 迁移未被采样成行（同景步间
# nil 停留亦无行、真人节奏返回则成
# 对落行；DiagLog 1s 节流只延迟落
# 盘、入环同步， witness 读内存环，
# 节流吞行排除）。BR126-4 随之改判：
# 产线迁模型层单点（SettingsNav.
# route 的 didSet 写时落行——行点
# 按/锚动作/系统 dismiss 绑定回写全
# 过 setter），onChange 产线零残
# 留；行文本与 (root) 映射逐字同
# 前、witness 判据一字未动。判据强
# 度不变（摘 didSet 产线恰红、回植
# onChange 产线恰红）；机制全锁见
# 新组 [161] SW161，定因全文见报告
# fix_settings_step4_witness.md。
BR126OUT=$(python3 - "$SETVIEWS" "$UITEST" <<'PYEOF'
import sys
sv = open(sys.argv[1], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
problems = []
# 目的地段（fix_settings_tap_dead 改判
# 后形态）：body 链段 = struct Settings-
# View 至 SettingsSubPage 结构体（直挂
# 调用在此段内）；构造段 = SettingsSub-
# Page 至备份页节头。
vi = sv.find("struct SettingsView")
si = sv.find("struct SettingsSubPage")
body = ""
subp = ""
if vi < 0 or si < 0 or si < vi:
    problems.append(
        "BR126-1 direct-form structure missing")
else:
    body = sv[vi:si]
    sj = sv.find("\n// ──", si)
    subp = sv[si:sj if sj > 0 else len(sv)]
    if ".navigationDestination(item: Binding(" \
            not in body:
        problems.append(
            "BR126-1 destination not directly "
            "attached in SettingsView body")
    if "get: { nav.route }" not in body \
            or "set: { nav.route = $0 }" not in body:
        problems.append(
            "BR126-1 forwarding binding missing")
    if "SettingsDestinationModifier" in sv:
        problems.append(
            "BR126-1 modifier indirection residue")
# 旧派生绑定形态零残留（再改判口径）：全
# 文件计数 = 0；switch 现读 route 全文件
# 零（同前）。
if sv.count("get: { nav.route != nil }") != 0:
    problems.append(
        "BR126-2 legacy derived binding residue")
if "switch nav.route" in sv:
    problems.append(
        "BR126-2 destination reads route live")
if subp:
    if "switch sub" not in subp:
        problems.append(
            "BR126-3 destination switch over item "
            "missing")
    for page in ("BackupView(library:",
                 "RecycleBinView(library:",
                 "GesturesView()",
                 "LanguageView()",
                 "DiagView(library:",
                 "BridgeSettingsView()",
                 "WeatherView()",
                 "PermissionsView()"):
        if page not in subp:
            problems.append(
                "BR126-3 destination page missing: "
                + page)
    if sv.count("SettingsSubPage(sub:") != 1:
        problems.append(
            "BR126-3 construction point must be "
            "the single direct call")
# 路由迁移打点（fix_settings_step4_
# witness 改判）：产线在 SettingsNav.
# route 的 didSet（模型层单点、写时落
# 行）；根面 onChange 产线零残留。
navi = sv.find("final class SettingsNav")
navseg = ""
if navi >= 0:
    navend = sv.find("\n    }", navi)
    navseg = sv[navi:navend] \
        if navend > navi else ""
if "didSet" not in navseg \
        or "oldValue" not in navseg \
        or '"SET route ->"' not in navseg \
        or '"(root)"' not in navseg:
    problems.append(
        "BR126-4 route diag producer "
        "missing at SettingsNav setter")
if '.onChange(of: nav.route?.id' in sv:
    problems.append(
        "BR126-4 legacy onChange route "
        "producer residue")
# Sub Hashable 显式声明（item 型约束面）。
if "enum Sub: Identifiable, Hashable" not in sv:
    problems.append("BR126-5 Sub Hashable missing")
# 场景侧：桥步驱动恒两点（改判后形态）：
# 开页 = 根面 openBridge 直写（与行点按
# 同体）；回根 = 桥面 dismiss（产品返回
# 路径本人）；桥步内 closeRoute 零残
# 留、设置段 dismiss 调用只许桥步恰一
# （他步冒用即非产品路径回潮）。
i = uit.find("enum UITestScenarioSettings")
seg = ""
if i < 0:
    problems.append("BR126-6 settings segment missing")
else:
    j = uit.find("\nenum ", i + 10)
    seg = uit[i:j] if j > 0 else uit[i:]
    x = seg.find("static func bridgeStep()")
    y = seg.find("static func ensureSettingsRoot", x)
    bs = seg[x:y] if x >= 0 and y > x else ""
    if not bs:
        problems.append("BR126-6 bridgeStep missing")
    else:
        if 'actions["openBridge"]' not in bs \
                or 'actions["dismiss"]' not in bs:
            problems.append(
                "BR126-6 drive points missing "
                "(openBridge + bridge dismiss)")
        if '"closeRoute"]' in bs:
            problems.append(
                "BR126-6 model-write return "
                "drive residue in bridgeStep")
        if bs.count("actions[") != 2:
            problems.append(
                "BR126-6 bridgeStep drive count %d != 2"
                % bs.count("actions["))
    if 'actions["close"]' in seg:
        problems.append(
            "BR126-6 fabricated close drive residue")
    if seg.count('actions["dismiss"]') != 1 \
            or bs.count('actions["dismiss"]') != 1:
        problems.append(
            "BR126-6 dismiss drive not confined "
            "to bridgeStep (seg %d, step %d)"
            % (seg.count('actions["dismiss"]'),
               bs.count('actions["dismiss"]')))
if problems:
    print("BR126 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BR126 OK")
PYEOF
)
if [ "$BR126OUT" = "BR126 OK" ]; then
  ok "BR126-1..6 目的地 body 直挂 item 形态+转发绑定（双形 modifier 零残留） / 旧派生绑定零残留 / 七页普查恒等（直挂单一构造点） / SET route 迁移打点（产线模型层 setter 单点、-4 产线改判见块头注） / Sub Hashable / 桥步驱动恒两点（开页根面直写 + 回根桥面 dismiss 产品路径；-6 裁定改判见块头注）"
else
  bad "BR126 设置栈呈现形态漂移：$BR126OUT"
fi

echo "[135] 权限页两项根治（fix_permissions_page：动作标示去圆形包裹 + 本地网络结论留存/进页活检复检；组号沿革：原 [127] PP127 与审计线 [127] AU127 撞号，0.9.78 合流改判 [135] PP135，锁值/判据一字不动）"
# PP135-1 去包裹形态：actionMark 段内玻璃零
# 残留、36 占位盒与字形/描边/无障碍标签恒定
# （只摘底形）；全文件 pill 玻璃零残留与
# PU60-3 改判同向、此处锁段内机制。
# PP135-2 首帧种子：init 段以已定论标记为门
# 解码落盘结论写入本地网络状态；解码表三值
# 齐全（可用/已拒绝/未能确定）。
# PP135-3 复检门与发起分流：refreshAll 段内
# 标记门 + 自动探恰一；点按探恰一；探针定
# 义单点。
# PP135-4 探针状态机：进行中标志守卫（探针
# 与收口各一）、点按才呈检测中、结论落盘 +
# 定论立标记、自动复检未能定论的保留判据
# （含 Diag 行）在位。
# PP135-5 Diag 三段：发起（tap/auto）/ 浏
# 览器回调状态（ready/waiting/failed + 策
# 略拒绝位）/ 保留行三类字面齐全。
PP135OUT=$(python3 - "$PERMF" <<'PYEOF'
import sys
perm = open(sys.argv[1], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
# PP135-1
am = seg(perm, "private func actionMark",
         "private func openAppSettings")
if not am:
    problems.append("PP135-1 actionMark missing")
else:
    if "glassControl" in am:
        problems.append("PP135-1 wrap residue in actionMark")
    if ".frame(width: 36, height: 36)" not in am \
            or "PermGuideGlyph()" not in am \
            or "accessibilityLabel(label)" not in am:
        problems.append("PP135-1 box/glyph/label drift")
if "glassControl(radius: Radius.pill)" in perm:
    problems.append("PP135-1 pill wrap residue in PERMF")
# PP135-2
ini = seg(perm, "override init()",
          "// ── 状态真读")
if "Self.lanAskedKey" not in ini \
        or "Self.lanSeed(token)" not in ini \
        or "statuses[.localNetwork] = seed" not in ini:
    problems.append("PP135-2 init seed missing")
sd = seg(perm, "private static func lanSeed",
         "// ── 状态真读")
for tok, st in (('"lan_ok"', ".lanOK"),
                ('"denied"', ".denied"),
                ('"inconclusive"', ".inconclusive")):
    if ("case " + tok + ": return " + st) not in sd:
        problems.append("PP135-2 seed map missing " + tok)
# PP135-3
ra = seg(perm, "func refreshAll()",
         "private func refreshOne")
if "forKey: Self.lanAskedKey" not in ra \
        or "probeLocalNetwork(userInitiated: false)" not in ra:
    problems.append("PP135-3 refreshAll recheck gate missing")
if perm.count("probeLocalNetwork(userInitiated: false)") != 1 \
        or perm.count("probeLocalNetwork(userInitiated: true)") != 1 \
        or perm.count("func probeLocalNetwork(") != 1:
    problems.append("PP135-3 probe call sites drift")
# PP135-4
pb = seg(perm, "private func probeLocalNetwork(",
         "private func finishLan")
if "if lanProbing { return }" not in pb \
        or "lanProbing = true" not in pb \
        or "if userInitiated {" not in pb \
        or "apply(.localNetwork, .probing, log: false)" not in pb:
    problems.append("PP135-4 probe state machine drift")
fl = seg(perm, "private func finishLan",
         "static func isPolicyDenied")
if "guard lanProbing else { return }" not in fl \
        or "forKey: Self.lanLastKey" not in fl \
        or "forKey: Self.lanAskedKey" not in fl \
        or "status == .lanOK || status == .denied" not in fl \
        or "!lanProbeUser" not in fl:
    problems.append("PP135-4 finishLan persist/guard drift")
# PP135-5
for lit in ("SET perm lan probe source=",
            "SET perm lan browser state=ready",
            "state=waiting policy_denied=",
            "state=failed policy_denied=",
            "SET perm lan recheck inconclusive"):
    if lit not in perm:
        problems.append("PP135-5 diag literal missing: " + lit)
if problems:
    print("PP135 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("PP135 OK")
PYEOF
)
if [ "$PP135OUT" = "PP135 OK" ]; then
  ok "PP135-1..5 去包裹形态 + 首帧种子 + 复检门 + 探针状态机/落盘 + Diag 三段"
else
  bad "PP135 权限页两项机制漂移：$PP135OUT"
fi

echo
echo "[127] 全面排查批 α（audit_full_20261129：删除链落盘口径 E-1/E-2 + 种子自愈 E-6/E-7 + 列表序与身份 B-9/B-10；组号沿革：[122]–[126] 为在飞五线预留，本线自 [127] 起编）"
# AU127-1 E-1：恢复摘标落盘以 guard 前置于摘
#   登记（落盘失败整支中止），裸调用零。
#   feat_recycle_bin 改判：原 undoDeletion 段
#   随其降为薄包装迁至核心恢复单点
#   restorePendingDeletion，判据（guard 前置/
#   恰一/先落盘后摘登记）不变、段随迁。
# AU127-2 E-2：commitPendingDeletion 的摘登记
#   恰一且位于定删之后；失败支保留登记。定删
#   调用形态随 fix_orphan_attachment_gc 改指
#   回收漏斗 removeMemoWithReclaim（同点同
#   序、摘登记仍在删除成功之后），锁点随之
#   改指；armDeletion 段内计数随 feat_
#   recycle_bin 改判 3 → 0（旧「失败重 arm
#   整窗自愈」的只读/失败/库未开三支 arm 全
#   退役，自愈面改判为登记+落盘标记本身，
#   E-2 的「不落悬空态」意图由保留登记直
#   证；0.9.81 合流对账）。
# AU127-3 E-7：parse 委派 parseStrict；backfill
#   两函数均走 parseStrict（失败整支中止）。
# AU127-4 E-6：seedIncompleteKey 定义 + 置旗 +
#   清旗各一；backfillAllSeeds 定义/调用各一；
#   首灌逐篇容错行（SEED first fill failed）≥1。
# AU127-5 B-9：memoOrder 定义恰一、sort(by:)
#   消费恰 3（parse/撤销回列表/保存回排），旧字
#   符串比较器形（$0.updatedAt > $1.updatedAt）
#   零残留。
# AU127-6 B-10：parseStrict 段内 id 派生走
#   derivedId，UUID().uuidString 在该段零残留。
#   锁面迁移（fix_scroll_arch_debt D3）：
#   parseStrict 的 map 本体逐字迁出为 makeItem
#   （parseStrict 改组合壳：parseRawArray +
#   makeItem + 排序），id 派生随本体迁至
#   makeItem 段——取段锚随之改判 makeItem，
#   判据（派生走 derivedId、随机 UUID 零残
#   留）一字不变。
AU127OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

undo = seg(src, "func restorePendingDeletion(id: String)")
if "guard persistDeletionMark(it, atMs: nil)" not in undo:
    problems.append("AU127-1 restore persist guard missing")
if undo.count("persistDeletionMark(it, atMs: nil)") != 1:
    problems.append("AU127-1 restore persist call != 1")
gi = undo.find("guard persistDeletionMark")
ni = undo.find("pendingDeletions[id] = nil")
if not (0 <= gi < ni):
    problems.append("AU127-1 persist not before unregister")

commit = seg(src, "func commitPendingDeletion(id: String,")
if commit.count("pendingDeletions[id] = nil") != 1:
    problems.append("AU127-2 unregister count != 1")
ri = commit.find("try removeMemoWithReclaim(id: id, via: lib)")
ui = commit.find("pendingDeletions[id] = nil")
if not (0 <= ri < ui):
    problems.append("AU127-2 unregister not after removeMemo")
if commit.count("armDeletion(") != 0:
    problems.append("AU127-2 armDeletion residue (%d)"
                    % commit.count("armDeletion("))

if "parseStrict(json) ?? ([], 0)" not in src:
    problems.append("AU127-3 parse delegation missing")
for fn in ["static func backfillDemoSeeds",
           "static func backfillAllSeeds"]:
    if "parseStrict" not in seg(src, fn):
        problems.append("AU127-3 %s not strict" % fn)

if src.count('"moment_seed_incomplete_v1"') != 1:
    problems.append("AU127-4 incomplete key != 1")
if src.count("forKey: Self.seedIncompleteKey") != 3:
    problems.append("AU127-4 incomplete key uses != 3")
if src.count("static func backfillAllSeeds") != 1:
    problems.append("AU127-4 backfillAllSeeds def != 1")
if src.count("Self.backfillAllSeeds(") != 1:
    problems.append("AU127-4 backfillAllSeeds call != 1")
if src.count("SEED first fill failed:") < 1:
    problems.append("AU127-4 first fill tolerance diag missing")

if src.count("static func memoOrder") != 1:
    problems.append("AU127-5 memoOrder def != 1")
if src.count("sort(by: Self.memoOrder)") != 3:
    problems.append("AU127-5 memoOrder uses != 3")
if src.count("return $0.updatedAt > $1.updatedAt") != 0:
    problems.append("AU127-5 legacy string comparator residue")

ps = seg(src, "static func makeItem")
if "Self.derivedId(for: m)" not in ps:
    problems.append("AU127-6 derivedId not used in makeItem")
if "UUID().uuidString" in ps:
    problems.append("AU127-6 random UUID residue in makeItem")

if problems:
    print("AU127 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU127 OK")
PYEOF
)
if [ "$AU127OUT" = "AU127 OK" ]; then
  ok "AU127-1..6 恢复落盘前置 + 定删成功才摘登记/失败保留登记（arm 退役） + backfill 严格解析 + 首灌容错与修复支 + 列表序单点 + 确定性 id"
else
  bad "AU127 全面排查批 α 机制漂移：$AU127OUT"
fi

echo
echo "[128] 全面排查批 β（audit_full_20261129：斜杠会话陈旧与软件回车分叉 A-2 + 列表项粘图穿透 A-3）"
# AU128-1 A-2a：refreshSlash 定义恰一，didChange
#   与 didChangeSelection 两段均调用；选区段带
#   slashBlockId 在位守卫。
# AU128-2 A-2b：shouldChange 段内斜杠回车守卫
#   （slashApplySelected）在 splitBlock 之前。
# AU128-3 A-3：handlePasteImage 段含父列表锚形
#   且旧「listParent == nil 才消费」守卫零残留。
AU128OUT=$(python3 - "$ETEXT" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if src.count("func refreshSlash(_ tv: UITextView)") != 1:
    problems.append("AU128-1 refreshSlash def != 1")
dc = seg(src, "func textViewDidChange(_ tv: UITextView)")
if "refreshSlash(tv)" not in dc:
    problems.append("AU128-1 didChange not routed")
ds = seg(src, "func textViewDidChangeSelection")
if "refreshSlash(tv)" not in ds:
    problems.append("AU128-1 didChangeSelection not routed")
if "ed.slashBlockId == parent.block.id" not in ds:
    problems.append("AU128-1 selection slash guard missing")

sc = seg(src, "shouldChangeTextIn range: NSRange")
gi = sc.find("ed.slashApplySelected()")
si = sc.find("ed.splitBlock(parent.block")
if gi < 0:
    problems.append("AU128-2 slash enter guard missing")
elif not (gi < si):
    problems.append("AU128-2 slash enter guard not before split")

hp = seg(src, "func handlePasteImage")
if "parent.listParent ?? parent.block" not in hp:
    problems.append("AU128-3 list anchor missing")
if "guard parent.listParent == nil" in hp:
    problems.append("AU128-3 legacy reject guard residue")

if problems:
    print("AU128 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU128 OK")
PYEOF
)
if [ "$AU128OUT" = "AU128 OK" ]; then
  ok "AU128-1..3 斜杠量测单点双路刷新 + 软件回车执行命令守卫 + 列表粘图父锚恒消费"
else
  bad "AU128 全面排查批 β 机制漂移：$AU128OUT"
fi

echo
echo "[129] 全面排查批 γ（audit_full_20261129：光标偏移单位 A-1 + 跨块兜底落点旗 A-4 + 起始号单点 A-5 + 物化打点 A-6 + 行内代码字重 G-7）"
# AU129-1 A-1：EditorModel.utf16Offset 定义恰
#   一；ETEXT 消费调用恰 5（三落点面：聚焦消费
#   2 + 持焦落点 2 + 初始认领 1）；旧直用形
#   min(off, tv.text.count) 零残留。
# AU129-2 A-4：crossBlockArrow 兜底支置
#   focusCaretEnd = false；navFocus 兜底支按
#   offset == nil 置旗。
# AU129-3 A-5：listStart 非 private 定义恰一；
#   marker 走 editor.listStart；EMODEL 内尾表
#   直读形 attrs["start"] as? Int 仅存 listStart
#   本体一处（attrs?["start"] 带问号形不计）。
# AU129-4 A-6：物化 Diag 行恰一。
# AU129-5 G-7：Marks 走 FontFactory.derivedMono
#   且直造 monospacedSystemFont 零残留。
AU129OUT=$(python3 - "$EMODEL" "$ETEXT" "$BVIEWS" "$MARKS" <<'PYEOF'
import sys
emodel = open(sys.argv[1], encoding="utf-8").read()
etext = open(sys.argv[2], encoding="utf-8").read()
bviews = open(sys.argv[3], encoding="utf-8").read()
marks = open(sys.argv[4], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if emodel.count("static func utf16Offset") != 1:
    problems.append("AU129-1 utf16Offset def != 1")
if etext.count("EditorModel.utf16Offset(") != 5:
    problems.append("AU129-1 utf16Offset uses != 5 (%d)"
                    % etext.count("EditorModel.utf16Offset("))
if "min(off, tv.text.count)" in etext:
    problems.append("AU129-1 legacy direct caret residue")

cb = seg(emodel, "func crossBlockArrow")
if "focusCaretEnd = false" not in cb:
    problems.append("AU129-2 crossBlockArrow flag missing")
nf = seg(emodel, "private func navFocus")
if "focusCaretEnd = offset == nil" not in nf:
    problems.append("AU129-2 navFocus flag missing")

if emodel.count("func listStart(of list: BlockState)") != 1:
    problems.append("AU129-3 listStart def != 1")
if "private func listStart" in emodel:
    problems.append("AU129-3 listStart still private")
mk = seg(bviews, "private func marker")
if "editor.listStart(of: block)" not in mk:
    problems.append("AU129-3 marker not routed")
if emodel.count('attrs["start"] as? Int') != 0:
    problems.append("AU129-3 tail raw read residue")

if emodel.count("EDIT md trails materialized") != 1:
    problems.append("AU129-4 materialize diag != 1")

if "FontFactory.derivedMono(" not in marks:
    problems.append("AU129-5 derivedMono not used")
if ".monospacedSystemFont(" in marks:
    problems.append("AU129-5 direct mono construction residue")

if problems:
    print("AU129 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU129 OK")
PYEOF
)
if [ "$AU129OUT" = "AU129 OK" ]; then
  ok "AU129-1..5 光标字符→UTF-16 换算单点 + 跨块兜底落点旗 + 起始号三读收一 + 物化打点 + 行内代码走工厂"
else
  bad "AU129 全面排查批 γ 机制漂移：$AU129OUT"
fi

echo
echo "[130] 全面排查批 δ（audit_full_20261129：卡面字重收口 D-1 + 视频无源/失败面 D-2/D-3 + 图文空态图标 D-6 + 附件图命中形 D-9；原 D-5 经 SK89 判外口径核证为登记保留点、撤销，见报告）"
# AU130-1 D-1：MomentBlockViews 内 .system(size:
#   直填零残留（卡标题/err 标题/重试钮已走工厂）。
# AU130-2 D-2：VideoHolder.noSource 在位、
#   prepare 无源支置真、body 有 noSource 支且
#   呈 media.video_no_src。
# AU130-3 D-3：失败面含 media.retry 文案与清
#   键重试（preparedKey = nil 在 VideoViews 恰一）。
# AU130-4 D-6：ImgTextBlockView 段内 Icons.
#   camera 恰 2（行 f30 / 卡 f15 两面）。
# AU130-5 D-9：单图附件面 imageFaceHit 命中形
#   为 RoundedRectangle（空白归一后比对）。
AU130OUT=$(python3 - "$BVIEWS" "$VIDEO" <<'PYEOF'
import sys, re
bviews = open(sys.argv[1], encoding="utf-8").read()
video = open(sys.argv[2], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if ".system(size:" in bviews:
    problems.append("AU130-1 system(size:) residue in BlockViews")
if "@Published var noSource" not in video:
    problems.append("AU130-2 noSource state missing")
if "holder.noSource = true" not in video:
    problems.append("AU130-2 noSource not set in prepare")
if "holder.noSource" not in seg(video, "var body: some View"):
    problems.append("AU130-2 noSource branch missing")
if 'Lang.t("media.video_no_src")' not in video:
    problems.append("AU130-2 no-source copy missing")
if 'Lang.t("media.retry")' not in video:
    problems.append("AU130-3 retry copy missing")
if video.count("holder.preparedKey = nil") != 1:
    problems.append("AU130-3 retry key reset != 1")
itv = seg(bviews, "struct ImgTextBlockView")
if itv.count("Icons.camera") != 2:
    problems.append("AU130-4 camera icons != 2 (%d)"
                    % itv.count("Icons.camera"))
flat = re.sub(r"\s+", "", bviews)
if ".imageFaceHit(RoundedRectangle(cornerRadius:Radius.cardL))" not in flat:
    problems.append("AU130-5 attachment hit shape not rounded")

if problems:
    print("AU130 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU130 OK")
PYEOF
)
if [ "$AU130OUT" = "AU130 OK" ]; then
  ok "AU130-1..5 卡面字重走工厂 + 视频无源文案面/失败点按重试 + 图文空态 camera 双面 + 附件图命中随裁形"
else
  bad "AU130 全面排查批 δ 机制漂移：$AU130OUT"
fi

echo
echo "[131] 全面排查批 ε（audit_full_20261129：选包失败收口 C-1 + 暂存清理 C-2 + 导出命名/回收 C-3 + 诊断导出取现值 C-5 + ops 有效包判据 E-12 + 状态栏收敛续期 B-2 + Diag 落盘后台化/救援页去观察 G-13 + 无障碍标签 G-9）"
# AU131-1 C-1：fileImporter 段含 .failure 收口
#   （CancellationError 分流 + IMPORT pick
#   failed 行）。
# AU131-2 C-2：discardStagedImport 在位、commit
#   段含 defer 收口、设置页取消点恰 2 处调用。
# AU131-3 C-3：exportZip 段含 HHmmss 与回收
#   （EXPORT prune + dropLast(3)）。
# AU131-4 C-5：DiagLogPage 含 isTodayPage 与
#   liveEntries，exportAll 段吃 liveEntries。
# AU131-5 E-12：sanitize 段含已知键判据。
# AU131-6 B-2：armSettle 段含 if settleArmed
#   续期支且段内 settleStable = 0 恰 1（只在
#   新武装路）。
# AU131-7 G-13a：persistToday 段含 persistQueue
#   .async、persist 段含 drainPersistQueue()。
# AU131-8 G-13b：RescueView 无 DiagLog 直观察
#   且含快照直读计数。
# AU131-9 G-9：三标签键消费在位。
AU131OUT=$(python3 - "$SETVIEWS" "$LIBRARY" "$DIAGVIEW" "$OPS" MomentStatusBarEngine.swift "$DIAG" "$RESCUE" "$EVIEW" <<'PYEOF'
import sys
settings = open(sys.argv[1], encoding="utf-8").read()
library = open(sys.argv[2], encoding="utf-8").read()
diagview = open(sys.argv[3], encoding="utf-8").read()
ops = open(sys.argv[4], encoding="utf-8").read()
sbeng = open(sys.argv[5], encoding="utf-8").read()
diag = open(sys.argv[6], encoding="utf-8").read()
rescue = open(sys.argv[7], encoding="utf-8").read()
eview = open(sys.argv[8], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# fileImporter 段含 Binding 闭包、seg 花括号
# 配平会截断，改定长窗口检索结果闭包。
_at = settings.find(".fileImporter(isPresented:")
imp = settings[_at:_at + 2600] if _at >= 0 else ""
if "CancellationError" not in imp:
    problems.append("AU131-1 cancel split missing")
if "IMPORT pick failed" not in imp:
    problems.append("AU131-1 pick failure log missing")
if "func discardStagedImport" not in library:
    problems.append("AU131-2 discard missing")
if "defer { discardStagedImport() }" not in seg(
        library, "func commitStagedImport"):
    problems.append("AU131-2 commit defer missing")
if settings.count("library.discardStagedImport()") != 2:
    problems.append("AU131-2 cancel call sites != 2")
ez = seg(library, "func exportZip")
if "HHmmss" not in ez:
    problems.append("AU131-3 timestamp name missing")
if "EXPORT prune" not in ez or "dropLast(3)" not in ez:
    problems.append("AU131-3 prune missing")
if "var isTodayPage" not in diagview:
    problems.append("AU131-4 isTodayPage missing")
if "liveEntries" not in seg(diagview, "private func exportAll"):
    problems.append("AU131-4 export not live")
if 'obj["disableSteps"] != nil' not in seg(
        ops, "static func sanitize"):
    problems.append("AU131-5 known-key gate missing")
arm = seg(sbeng, "private func armSettle")
if "if settleArmed" not in arm:
    problems.append("AU131-6 renew branch missing")
if arm.count("settleStable = 0") != 1:
    problems.append("AU131-6 stable resets != 1 (%d)"
                    % arm.count("settleStable = 0"))
if "persistQueue.async" not in seg(diag, "private func persistToday"):
    problems.append("AU131-7 async persist missing")
if "drainPersistQueue()" not in seg(diag, "private func persist"):
    problems.append("AU131-7 persist drain missing")
if "@StateObject private var diag" in rescue:
    problems.append("AU131-8 rescue still observes DiagLog")
if "DiagLog.shared.today.count" not in rescue:
    problems.append("AU131-8 snapshot read missing")
if 'Lang.t("common.back_aria")' not in settings:
    problems.append("AU131-9 chrome back label missing")
if 'Lang.t("editor.back_aria")' not in eview:
    problems.append("AU131-9 editor back label missing")
if 'Lang.t("editor.menu_aria")' not in eview:
    problems.append("AU131-9 menu label missing")

if problems:
    print("AU131 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU131 OK")
PYEOF
)
if [ "$AU131OUT" = "AU131 OK" ]; then
  ok "AU131-1..9 选包失败收口 + 暂存全出口清理 + 导出时刻命名/保留 3 份 + 诊断导出动作时刻取数 + ops 已知键判据 + armSettle 续期不清计数 + Diag 后台串行写/救援页快照读 + 图标钮无障碍标签"
else
  bad "AU131 全面排查批 ε 机制漂移：$AU131OUT"
fi

echo
echo "[132] 全面排查批 ε2（audit_full_20261129 C-4：天气自填 key 状态诚实——服务端拒绝记账 + 设置页文案降级）"
# AU132-1：customKeyRejected 账本 + noteKeyOutcome
#   记账点在位。
# AU132-2：和风 401/403 判读、彩云 status 非 ok
#   判读（空白归一后比对）。
# AU132-3：invalidateAfterKeyChange 段含整集清。
# AU132-4：设置页观察服务 + effectiveText 降级
#   支 + 新键消费。
AU132OUT=$(python3 - "$WEATHER" "$SETVIEWS" <<'PYEOF'
import sys, re
weather = open(sys.argv[1], encoding="utf-8").read()
settings = open(sys.argv[2], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

if "var customKeyRejected" not in weather:
    problems.append("AU132-1 rejected ledger missing")
if "func noteKeyOutcome" not in weather:
    problems.append("AU132-1 noteKeyOutcome missing")
flat = re.sub(r"\s+", "", weather)
if 'qwCode=="401"||qwCode=="403"' not in flat:
    problems.append("AU132-2 qweather auth codes missing")
if 'noteKeyOutcome("caiyun",keyUsed:key,rejected:true)' \
        not in flat:
    problems.append("AU132-2 caiyun rejection note missing")
if "customKeyRejected = []" not in seg(
        weather, "func invalidateAfterKeyChange"):
    problems.append("AU132-3 invalidate clear missing")
if "@ObservedObject private var weatherService" \
        not in settings:
    problems.append("AU132-4 weather observation missing")
if "weatherService.customKeyRejected.contains(name)" \
        not in settings:
    problems.append("AU132-4 downgrade check missing")
if 'Lang.t("settings.weather_custom_rejected")' \
        not in settings:
    problems.append("AU132-4 rejected copy missing")

if problems:
    print("AU132 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AU132 OK")
PYEOF
)
if [ "$AU132OUT" = "AU132 OK" ]; then
  ok "AU132-1..4 自填 key 拒绝记账（和风 401/403、彩云 status）+ 成功/变更清账 + 设置页观察降级文案"
else
  bad "AU132 全面排查 C-4 机制漂移：$AU132OUT"
fi

echo "[136] 设置目的地注册直挂锁（fix_settings_tap_dead：0.9.78 装机实报设置页几乎所有行点按无呈现急修；组号沿革：[133]–[135] 为 0.9.78 合流改判占用，本组自 [136] 起编）"
# ST136 口径：0.9.78 的设置目的地注册
# 经 SettingsDestinationModifier 间接层
# （ViewModifier 体内 + 可用性条件分支
# 二选一）后装机全灭——route 写入全落
# （Diag SET route 逐值在行）而呈现无一
# 留存；同 App 其余目的地（首页设置推入、
# 诊断页内目的地）皆 body 直挂、同版无
# 恙。本组锁注册机制本身（与 [126] 的
# 表示形态锁分工：[126] 锁 item 单份表
# 示与七页恒等、本组锁注册位置与间接层
# 禁入）：ST136-1 全仓普查——任何 View-
# Modifier 顺从结构体内不得出现 naviga-
# tionDestination（注册间接层全仓禁
# 入）；ST136-2 设置 body 链段内目的地
# 调用恰一且为 item 形、段内无可用性条
# 件分支；ST136-3 设置文件内 item 形注
# 册全文件恰一（防第二注册点潜入）。
# 负对照口径：回植 modifier 包裹恰红
# ST136-1（且 BR126-1 同红）；目的地改
# 回派生形恰红 BR126-1/2；body 链内加
# 可用性分支包裹恰红 ST136-2。定因全
# 文见报告 fix_settings_tap_dead.md。
ST136OUT=$(python3 - "$SETVIEWS" <<'PYEOF'
import glob, os, re, sys
sv_path = sys.argv[1]
sv = open(sv_path, encoding="utf-8").read()
problems = []
def modifier_spans(text):
    out = []
    for m in re.finditer(
            r"struct\s+\w+\s*:[^{]*ViewModifier",
            text):
        i = text.find("{", m.end())
        if i < 0:
            continue
        depth = 0
        for j in range(i, len(text)):
            c = text[j]
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    out.append(text[i:j + 1])
                    break
    return out
for path in glob.glob(os.path.join(
        os.path.dirname(sv_path), "*.swift")):
    t = open(path, encoding="utf-8").read()
    for sp in modifier_spans(t):
        if "navigationDestination" in sp:
            problems.append(
                "ST136-1 destination inside "
                "ViewModifier: "
                + os.path.basename(path))
vi = sv.find("struct SettingsView")
si = sv.find("struct SettingsSubPage")
if vi < 0 or si < 0 or si < vi:
    problems.append("ST136-2 settings segment missing")
else:
    seg = sv[vi:si]
    if seg.count("navigationDestination(") != 1 \
            or "navigationDestination(item:" \
            not in seg:
        problems.append(
            "ST136-2 destination call not single "
            "item form in body chain")
    if "#available" in seg:
        problems.append(
            "ST136-2 availability branch in "
            "settings body chain")
if sv.count(
        "navigationDestination(item: Binding(") != 1:
    problems.append(
        "ST136-3 destination registration not "
        "singleton")
if problems:
    print("ST136 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("ST136 OK")
PYEOF
)
if [ "$ST136OUT" = "ST136 OK" ]; then
  ok "ST136-1..3 目的地注册间接层全仓禁入（ViewModifier 体内零） / 设置 body 链直挂恰一且 item 形、无可用性分支 / 设置文件注册单点"
else
  bad "ST136 设置目的地注册机制漂移：$ST136OUT"
fi
echo "[137] 撤销载荷完整性 + 焦点不记账（refactor_undo_history_core：三轮实证病灶在生产侧——焦点事件经会话锚/屏障污染历史栈；核心状态机经 E47-3/UR125 证明无病、本轮不动；本组锁三轮来缺失的载荷完整性 + 模型快照/规范键契约 + 场景改判账）"
# UR137-1 载荷完整性表驱动：以模型同规约
# （[String: Any] 文档字典载荷 + JSON
# sortedKeys 规范键，与 EditorModel 的
# snapshot/snapshotKey 同式，契约本体由
# UR137-2 普查锁定）驱动 UndoHistoryCore：
# 连续两次真实编辑的条目载荷互不相等、键互
# 不相等、且各自与当前态可区分；撤销/重做往
# 返逐值回读载荷文本；同态馈入去重不产生新
# 步。负对照：键函数回植常数（空键缺陷）→
# pairwise distinct 与往返回读恰红（见报告）。
U137D=$(mktemp -d)
cat > "$U137D/main.swift" <<'U137EOF'
// 撤销载荷完整性表驱动（verify [137] UR137-1）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

// 模型同规约：文档字典 + JSON sortedKeys 键
func doc(_ text: String) -> [String: Any] {
    ["title": "t",
     "doc": [["id": "b1", "type": "paragraph",
              "children": [["text": text]]]],
     "layout": "single"]
}
func key(_ d: [String: Any]) -> String {
    let data = try! JSONSerialization.data(
        withJSONObject: d, options: [.sortedKeys])
    return String(data: data, encoding: .utf8)!
}
func text(_ d: [String: Any]) -> String {
    let blocks = d["doc"] as? [[String: Any]] ?? []
    let kids = blocks.first?["children"]
        as? [[String: Any]] ?? []
    return kids.first?["text"] as? String ?? "<none>"
}

var h = UndoHistoryCore<[String: Any]>()
let d0 = doc("基线")
let d1 = doc("基线甲")
let d2 = doc("基线甲乙")
check(key(d0) != key(d1) && key(d1) != key(d2)
      && key(d0) != key(d2),
      "keys pairwise distinct")
check(text(d0) != text(d1) && text(d1) != text(d2),
      "payloads pairwise distinct")
var r = h.noteTextWillChange(
    entry: { (d0, key(d0)) }, sel: nil, now: 100.0)
check(r == .pushed && h.undoDepth == 1,
      "edit1 entry pushed")
r = h.noteTextWillChange(
    entry: { (d1, key(d1)) }, sel: nil, now: 100.3)
check(r == .withinBurst && h.undoDepth == 1,
      "burst merges")
r = h.noteTextWillChange(
    entry: { (d1, key(d1)) }, sel: nil, now: 101.5)
check(r == .pushed && h.undoDepth == 2,
      "edit2 entry pushed")
r = h.noteTextWillChange(
    entry: { (d1, key(d1)) }, sel: nil, now: 103.0)
check(r == .deduped && h.undoDepth == 2,
      "same-state feed deduped")
var t = h.performUndo(currentPayload: d2,
                      currentKey: key(d2),
                      currentSel: nil)
check(t != nil && text(t!.payload) == "基线甲",
      "undo1 returns edit1 state")
t = h.performUndo(currentPayload: d1,
                  currentKey: key(d1),
                  currentSel: nil)
check(t != nil && text(t!.payload) == "基线",
      "undo2 returns base state")
check(h.undoDepth == 0 && h.redoDepth == 2,
      "stacks after undos")
t = h.performRedo(currentPayload: d0,
                  currentKey: key(d0),
                  currentSel: nil)
check(t != nil && text(t!.payload) == "基线甲",
      "redo returns edit1 state")
t = h.performRedo(currentPayload: d1,
                  currentKey: key(d1),
                  currentSel: nil)
check(t != nil && text(t!.payload) == "基线甲乙",
      "redo returns edit2 state")

if failures == 0 {
    print("UNDO_PAYLOAD_PASS")
} else {
    print("UNDO_PAYLOAD_FAIL \(failures)")
    exit(1)
}
U137EOF
SWIFTC137=""
for c137 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c137" ] && [ -x "$c137" ]; then
    SWIFTC137="$c137"; break
  fi
done
if [ -n "$SWIFTC137" ] \
   && "$SWIFTC137" -O -o "$U137D/undo_payload_test" \
        "$UNDO" "$U137D/main.swift" 2>"$U137D/err.log" \
   && [ "$("$U137D/undo_payload_test" 2>/dev/null)" = "UNDO_PAYLOAD_PASS" ]; then
  ok "UR137-1 载荷完整性表驱动全过（两编辑条目载荷/键互异 + 往返逐值回读 + 同态去重）"
else
  bad "UR137-1 载荷完整性表驱动失败（swiftc=$SWIFTC137，详见编译/运行输出）"
  sed 's/^/    UR137-1: /' "$U137D/err.log" | head -5
  "$U137D/undo_payload_test" 2>/dev/null | sed 's/^/    UR137-1: /' | head -5
fi
rm -rf "$U137D"
# UR137-2/3 契约普查：模型快照/规范键与表驱
# 动同式（snapshot 经 flushedNode 派生 doc、
# snapshotKey = JSONSerialization sortedKeys、
# 馈入惰性工厂同式）；馈入落栈打点两面在位
# （装机判读链：feed push → route → 余栈）；
# 场景改判账（新断言名在位、旧名零残留）。
UR137OUT=$(python3 - "$EMODEL" "$UITEST" <<'PYEOF'
import sys
emodel = open(sys.argv[1], encoding="utf-8").read()
uitest = open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
snap = seg(emodel, "private func snapshot()",
           "private func snapshotKey")
if "flushedNode()" not in snap:
    problems.append("UR137-2 snapshot doc not flushed")
skey = seg(emodel, "private func snapshotKey",
           "private func restoreSelection")
if "JSONSerialization" not in skey \
        or "sortedKeys" not in skey:
    problems.append("UR137-2 snapshotKey drift")
if "return (s, snapshotKey(s))" not in emodel:
    problems.append("UR137-2 feed entry factory drift")
if emodel.count('"EDIT undo feed push depth="') != 2:
    problems.append("UR137-2 feed push diag faces != 2")
scn = seg(uitest, "enum UITestScenarioUndoRedo",
          "enum UITestScenario")
for name in ("no_record_on_focus",
             "no_phantom_records"):
    if name not in scn:
        problems.append("UR137-3 scenario assertion missing: "
                        + name)
for name in ("session_anchor_canUndo",
             "barrier_skips_3"):
    if name in scn:
        problems.append("UR137-3 legacy assertion residue: "
                        + name)
if problems:
    print("UR137 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("UR137 OK")
PYEOF
)
if [ "$UR137OUT" = "UR137 OK" ]; then
  ok "UR137-2/3 快照/规范键契约 + 馈入落栈打点 + 场景改判账（旧断言名零残留）"
else
  bad "UR137 契约漂移：$UR137OUT"
fi
echo "[138] 搜索胶囊图标与同面文本同喂一值（fix_search_capsule_glyph_size：0.9.78 装机后用户实报触发面文本仍比图标小；定因 = feat_home_b_tuning 把 Web SVG 的盒边 18/20 当字号喂 SF——SVG 字形主体（圆直径 = 盒 × 16/24）触发 13.3 / 展开 12.0、与汉字字形高同量级（CJK 字形高/字号实测 ≈ 0.92：触发 14 → 12.9 / 展开 15 → 13.8），SF 同字号字形高 ≈ 汉字字形高（SetRow 图标与标题同 f16 同喂为既有同值先例），旧值使触发面字形实高约为文本的 1.43 倍；改判两面图标喂点恒等同面文本喂点，推导全文见 MomentHome 喂点注与 docs/reports/fix_search_capsule_glyph_size.md；组号沿革：[136][137] 已预留他线，本组自 [138] 起编）"
# CP138 口径：锁关系不锁数值——逐面从胶
# 囊本体提取该面文本的工厂出口喂点名，
# 断言图标喂点定义体恰为该名（文本喂点
# 改指时图标必须同行、否则红）；旧 18/20
# 字面全文件恒零残留；两喂点定义各恰一。
# 与 HB91-3 改锚恒等式互补：HB91 钉定义
# 形态定名、CP138 钉两面关系随行。
# 负对照：图标改回 scaledSize(20) / 改喂
# 第三值 / 文本单独改指 → 对应支恰红。
CP138OUT=$(python3 - <<'PYEOF'
import re, sys
problems = []
# 改指（fix_home_scroll_perf）：胶囊随页眉
# 迁 MomentHomeHeader.swift 且为其末位成
# 员，段尾改文件尾；锁值/判据不变。
app = open("MomentHomeHeader.swift", encoding="utf-8").read()
i = app.find("private var searchCapsule")
j = len(app)
seg = app[i:j] if i >= 0 and j > i else ""
if not seg:
    problems.append("searchCapsule segment missing")
else:
    flat = re.sub(r'\s+', ' ', seg)
    parts = flat.split("Image(systemName: "
                       "Icons.magnifyingglass)")
    if len(parts) != 3:
        problems.append(
            f"capsule magnifier count {len(parts) - 1} != 2")
    else:
        def text_feed(part):
            m = re.search(
                r"FontFactory\.font\(size: "
                r"([A-Za-z0-9_]+), weight: "
                r"\.regular\)", part)
            return m.group(1) if m else None
        def icon_def(name):
            m = re.search(
                r"private var " + name +
                r": CGFloat \{\s*([A-Za-z0-9_]+)\s*\}",
                app)
            return m.group(1) if m else None
        # CP138-1 展开面：图标喂点 ≡ 字段文本喂点。
        tin = text_feed(parts[1])
        if tin is None:
            problems.append("expanded text feed not found")
        elif icon_def("searchIconIn") != tin:
            problems.append(
                "searchIconIn not identical to expanded text feed %s" % tin)
        # CP138-2 触发面：图标喂点 ≡ 触发文本喂点。
        tout = text_feed(parts[2])
        if tout is None:
            problems.append("trigger text feed not found")
        elif icon_def("searchIconOut") != tout:
            problems.append(
                "searchIconOut not identical to trigger text feed %s" % tout)
    # CP138-3 旧盒边字面恒零残留。
    if app.count("FontFactory.scaledSize(18, style: .subheadline)") != 0:
        problems.append("capsule icon 18 literal != 0")
    if app.count("FontFactory.scaledSize(20, style: .body)") != 0:
        problems.append("capsule icon 20 literal != 0")
    # CP138-4 两喂点定义各恰一。
    if app.count("private var searchIconIn") != 1:
        problems.append("searchIconIn definition count != 1")
    if app.count("private var searchIconOut") != 1:
        problems.append("searchIconOut definition count != 1")
if problems:
    print("CP138 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CP138 OK")
PYEOF
)
if [ "$CP138OUT" = "CP138 OK" ]; then
  ok "CP138-1 展开面图标喂点≡字段文本喂点；CP138-2 触发面图标喂点≡触发文本喂点；CP138-3 旧 18/20 字面零残留；CP138-4 两喂点定义各恰一"
else
  bad "CP138 搜索胶囊图文同喂关系漂移：$CP138OUT"
fi

echo
echo "[139] 头像长按门禁 + 手势页引导补齐（feat_avatar_longpress_gate，用户 2026-11-30 裁定审计登记项 D-7：标题坞头像换图纳入加图门禁——常态点按不开选图器、长按进编辑态才可换；头像面零引导文案；手势页补头像长按条）"
# AV139-1 门禁分流单点：avatarButton 段内
#   isCardEditing(avatarEditId) 守卫前置于两
#   换图面赋值、gated Diag 在位；换图面赋值
#   全文件计数恒定（选择面 1 = 头像钮、选图
#   面 2 = 头像钮 + 选择框「更换」项）。
# AV139-2 状态机同点：哨兵 id 单点定义、
#   enterAvatarEdit 写同一 cardEditBlockId、
#   isCardEditing 定义恰一、收尾时戳判定 +
#   exitCardEdit 退场清戳在位。
# AV139-3 长按口径与呈现：头像长按 0.48 与
#   DragPressEngine 拾起时长同值；编辑态蓝
#   环走 EditStroke(36)；谓词读点段内恰 4
#   （钮守卫/蓝环 overlay/自检面 editing/
#   stroke 两回读，同谓词单点）。沿革改判
#   （fix_avatar_longpress_dead）：初版锁
#   SwiftUI .onLongPressGesture 承载——该
#   载体 0.9.80 真机从未触发、整组退役，本
#   项改锁 UIKit 锚点承载（AvatarPress-
#   Anchor + avatarLongPressFired 同体进
#   入），旧载体段内零残留；0.48 同值锁移
#   [157] AP157-2 跨文件对读。
# AV139-4 头像面零引导文案：avatarButton
#   段内无 Lang.t 消费、无 edit_add_hint。
# AV139-5 手势页条目：GesturesView rows 内
#   头像条在位（图标走 Icons 单源）、序位在
#   长按拖拽条之后/斜杠条之前（相邻成组）。
# AV139-6 五语 parity：五包 JSON 均含
#   gestures.avatar_name/desc、非空、键总
#   数五包齐平。
AV139OUT=$(python3 - "$EVIEW" "$EMODEL" "$SETVIEWS" "$ICONS" "$DRAG" <<'PYEOF'
import sys, os, json
eview = open(sys.argv[1], encoding="utf-8").read()
emodel = open(sys.argv[2], encoding="utf-8").read()
settings = open(sys.argv[3], encoding="utf-8").read()
icons = open(sys.argv[4], encoding="utf-8").read()
drag = open(sys.argv[5], encoding="utf-8").read()
problems = []
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
ab = seg(eview, "private var avatarButton",
         "private func titleCapsule")
if not ab:
    problems.append("AV139-1 avatarButton missing")
else:
    gi = ab.find("guard editor.isCardEditing(")
    ai = ab.find("ui.showAvatarChoice = true")
    if gi < 0 or "EditorModel.avatarEditId" not in ab \
            or ai < 0 or gi > ai:
        problems.append("AV139-1 gate guard missing/misordered")
    if "EDIT avatar tap gated" not in ab:
        problems.append("AV139-1 gated diag missing")
    if "editor.avatarTapIsEnterTail()" not in ab \
            or "EDIT avatar tap enter-tail" not in ab:
        problems.append("AV139-2 enter-tail branch missing")
    if "AvatarPressAnchor" not in ab \
            or "avatarLongPressFired()" not in ab \
            or "editor.enterAvatarEdit()" not in ab:
        problems.append("AV139-3 press anchor entry missing")
    if ".onLongPressGesture" in ab:
        problems.append("AV139-3 retired gesture residue")
    if "EditStroke(faceRadius: 36)" not in ab:
        problems.append("AV139-3 edit stroke missing")
    if ab.count("editor.isCardEditing(") != 4:
        problems.append("AV139-3 predicate reads != 4")
    if "Lang.t(" in ab or "edit_add_hint" in ab:
        problems.append("AV139-4 hint copy on avatar face")
if eview.count("ui.showAvatarChoice = true") != 1 \
        or eview.count("ui.showAvatarPicker = true") != 2:
    problems.append("AV139-1 picker surface count drift")
if 'static let avatarEditId = "__avatar__"' not in emodel:
    problems.append("AV139-2 sentinel missing")
ea = seg(emodel, "func enterAvatarEdit()",
         "func avatarTapIsEnterTail()")
if "cardEditBlockId = Self.avatarEditId" not in ea \
        or "avatarEditEnteredAt = Date()" not in ea:
    problems.append("AV139-2 enterAvatarEdit drift")
if emodel.count("func isCardEditing(") != 1:
    problems.append("AV139-2 predicate not single")
ex = seg(emodel, "func exitCardEdit(via: String)",
         "// 图库选图")
if "id == Self.avatarEditId" not in ex \
        or "avatarEditEnteredAt = nil" not in ex:
    problems.append("AV139-2 exit clear missing")
if "minimumPressDuration = 0.48" not in drag:
    problems.append("AV139-3 drag duration source drift")
gv = seg(settings, "struct GesturesView",
         "// ── 天气页")
ia = gv.find('Lang.t("gestures.avatar_name")')
il = gv.find('Lang.t("gestures.longpress_name")')
is_ = gv.find('Lang.t("gestures.slash_name")')
if ia < 0 or 'Lang.t("gestures.avatar_desc")' not in gv \
        or "Icons.personCropCircle" not in gv:
    problems.append("AV139-5 gestures avatar row missing")
elif not (il >= 0 and is_ >= 0 and il < ia < is_):
    problems.append("AV139-5 row order drift")
if 'static let personCropCircle = "person.crop.circle"' \
        not in icons:
    problems.append("AV139-5 icon source missing")
langdir = os.path.join(os.getcwd(), "..", "..",
                       "web", "lang")
counts = []
for name in ("zh-CN", "zh-TW", "en-US", "ja-JP",
             "ko-KR"):
    try:
        pack = json.load(open(os.path.join(
            langdir, name + ".json"), encoding="utf-8"))
    except Exception:
        problems.append("AV139-6 lang unreadable " + name)
        continue
    counts.append(len(pack))
    for k in ("gestures.avatar_name",
              "gestures.avatar_desc"):
        if not pack.get(k):
            problems.append("AV139-6 key missing "
                            + name + " " + k)
if len(set(counts)) > 1:
    problems.append("AV139-6 key count mismatch")
if problems:
    print("AV139 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AV139 OK")
PYEOF
)
if [ "$AV139OUT" = "AV139 OK" ]; then
  ok "AV139-1..6 头像门禁分流单点 + 状态机同点/收尾时戳 + 长按 0.48 同值/蓝环 + 头像面零文案 + 手势页头像条序位 + 五语 parity"
else
  bad "AV139 头像门禁机制漂移：$AV139OUT"
fi
echo "[140] 天气状况/城市名进语言包（feat_weather_i18n，审计 G-5 落地；组号沿革：[136]–[139] 为在飞线预留，本组自 [140] 起编）"
# WI140-1：双端 skycon→状况键映射表恒等（原生
#   condKey 与 Web caiyun_condition_key 逐码对
#   账且与规范表全等：22 码 → 20 键）。
# WI140-2：五语包 weather.cond.* 20 键齐备、无
#   占位符；zh-CN/zh-TW 值锚（旧硬编码表定案值）。
# WI140-3：状况中文硬编码零残留（caiyunCondition
#   退役 + 旧状况词字面量零残留；全量 CJK 字面
#   量归类由 I5 门守恒）。
# WI140-4：取数本地化接线（和风 now/geo 两请求
#   lang 参数、地理编码 locale 随当前语言、geo
#   合成走 composeCity、英转中表中文门在位）。
# WI140-5：缓存 v2（写端 v/lang/condKey、读端
#   v 与语言守卫）+ 呈现单点（Now.displayText
#   定义 + 首页两处消费、无 w.text 直引残留）。
WI140OUT=$(python3 - "$WEATHER" "$HOMEF" ../../web/src/weather.rs "$LANGDIR" <<'PYEOF'
import sys, re, json
weather = open(sys.argv[1], encoding="utf-8").read()
home = open(sys.argv[2], encoding="utf-8").read()
rust = open(sys.argv[3], encoding="utf-8").read()
langdir = sys.argv[4]
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

CANON = {
    "CLEAR_DAY": "weather.cond.clear",
    "CLEAR_NIGHT": "weather.cond.clear",
    "PARTLY_CLOUDY_DAY": "weather.cond.partly_cloudy",
    "PARTLY_CLOUDY_NIGHT": "weather.cond.partly_cloudy",
    "CLOUDY": "weather.cond.cloudy",
    "LIGHT_RAIN": "weather.cond.light_rain",
    "MODERATE_RAIN": "weather.cond.moderate_rain",
    "HEAVY_RAIN": "weather.cond.heavy_rain",
    "STORM_RAIN": "weather.cond.storm_rain",
    "THUNDER_SHOWER": "weather.cond.thunder_shower",
    "SLEET": "weather.cond.sleet",
    "LIGHT_SNOW": "weather.cond.light_snow",
    "MODERATE_SNOW": "weather.cond.moderate_snow",
    "HEAVY_SNOW": "weather.cond.heavy_snow",
    "STORM_SNOW": "weather.cond.storm_snow",
    "HAIL": "weather.cond.hail",
    "LIGHT_HAZE": "weather.cond.light_haze",
    "MODERATE_HAZE": "weather.cond.moderate_haze",
    "HEAVY_HAZE": "weather.cond.heavy_haze",
    "FOG": "weather.cond.fog",
    "DUST": "weather.cond.dust",
    "WIND": "weather.cond.wind",
}
sw = {}
for m in re.finditer(
        r'case ([^:]+):\s*return "(weather\.cond\.[a-z_]+)"',
        seg(weather, "func condKey")):
    for code in re.findall(r'"([A-Z_]+)"', m.group(1)):
        sw[code] = m.group(2)
if sw != CANON:
    problems.append("WI140-1 swift condKey table mismatch")
rs = {}
for line in seg(rust, "fn caiyun_condition_key").splitlines():
    m = re.search(r'^(.+?)\s*=>\s*"(weather\.cond\.[a-z_]+)",?$',
                  line.strip())
    if m:
        for code in re.findall(r'"([A-Z_]+)"', m.group(1)):
            rs[code] = m.group(2)
if rs != CANON:
    problems.append("WI140-1 rust caiyun_condition_key table mismatch")

ZH = {
    "weather.cond.clear": "晴",
    "weather.cond.partly_cloudy": "多云",
    "weather.cond.cloudy": "阴",
    "weather.cond.light_rain": "小雨",
    "weather.cond.moderate_rain": "中雨",
    "weather.cond.heavy_rain": "大雨",
    "weather.cond.storm_rain": "暴雨",
    "weather.cond.thunder_shower": "雷阵雨",
    "weather.cond.sleet": "雨夹雪",
    "weather.cond.light_snow": "小雪",
    "weather.cond.moderate_snow": "中雪",
    "weather.cond.heavy_snow": "大雪",
    "weather.cond.storm_snow": "暴雪",
    "weather.cond.hail": "冰雹",
    "weather.cond.light_haze": "薄雾",
    "weather.cond.moderate_haze": "中度雾",
    "weather.cond.heavy_haze": "浓雾",
    "weather.cond.fog": "雾",
    "weather.cond.dust": "沙尘",
    "weather.cond.wind": "大风",
}
ZHT = {
    "weather.cond.clear": "晴",
    "weather.cond.partly_cloudy": "多雲",
    "weather.cond.cloudy": "陰",
    "weather.cond.light_rain": "小雨",
    "weather.cond.moderate_rain": "中雨",
    "weather.cond.heavy_rain": "大雨",
    "weather.cond.storm_rain": "暴雨",
    "weather.cond.thunder_shower": "雷陣雨",
    "weather.cond.sleet": "雨夾雪",
    "weather.cond.light_snow": "小雪",
    "weather.cond.moderate_snow": "中雪",
    "weather.cond.heavy_snow": "大雪",
    "weather.cond.storm_snow": "暴雪",
    "weather.cond.hail": "冰雹",
    "weather.cond.light_haze": "薄霧",
    "weather.cond.moderate_haze": "中度霧",
    "weather.cond.heavy_haze": "濃霧",
    "weather.cond.fog": "霧",
    "weather.cond.dust": "沙塵",
    "weather.cond.wind": "大風",
}
KEYS = sorted(set(CANON.values()))
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    with open(f"{langdir}/{c}.json", encoding="utf-8") as f:
        pack = json.load(f)
    for k in KEYS:
        v = pack.get(k)
        if not v or "{" in v or "}" in v:
            problems.append(f"WI140-2 {c} {k} missing/placeholder")
    anchor = ZH if c == "zh-CN" else ZHT if c == "zh-TW" else {}
    for k, want in anchor.items():
        if pack.get(k) != want:
            problems.append(f"WI140-2 {c} {k} value drift")

if "caiyunCondition" in weather:
    problems.append("WI140-3 caiyunCondition residue")
# 旧状况词不得再以字符串字面量出现于天气文件
# （cityToCn 为城名表、不含状况词；插值串使泛
# 字面量配对扫描不可靠，故按词面精确查；全量
# CJK 字面量归类另由 I5 门守恒）。
for w in ZH.values():
    if f'"{w}"' in weather:
        problems.append(
            "WI140-3 legacy condition literal: " + w)
        break

flat = re.sub(r"\s+", "", weather)
if weather.count("&lang=\\(Self.qweatherLang())") != 2:
    problems.append("WI140-4 qweather lang param != 2 sites")
if "identifier:LangStore.shared.code" not in flat:
    problems.append("WI140-4 geocoder locale not from LangStore")
if 'identifier: "zh_CN"' in weather:
    problems.append("WI140-4 zh_CN locale residue")
if "Self.composeCity(adm2:" not in flat:
    problems.append("WI140-4 composeCity call missing")
if '.hasPrefix("zh")' not in flat:
    problems.append("WI140-4 cityToCn zh gate missing")

wc = re.sub(r"\s+", "", seg(weather, "func writeCache"))
rc = re.sub(r"\s+", "", seg(weather, "func readCache"))
if '"v":2' not in wc or '"lang":LangStore.shared.code' not in wc:
    problems.append("WI140-5 writeCache v2/lang missing")
if '(obj["v"]as?Int)==2' not in rc:
    problems.append("WI140-5 readCache v guard missing")
if 'condKey:obj["condKey"]as?String' not in rc:
    problems.append("WI140-5 readCache condKey missing")
if "var displayText" not in weather:
    problems.append("WI140-5 displayText missing")
if home.count("w.displayText") != 2 or "[w.city, w.text]" in home:
    problems.append("WI140-5 home render not on displayText")

if problems:
    print("WI140 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("WI140 OK")
PYEOF
)
if [ "$WI140OUT" = "WI140 OK" ]; then
  ok "WI140-1..5 双端 skycon→状况键同表 + 五语键齐备/zh 值锚 + 状况中文零残留 + 和风 lang/地理编码取数接线 + 缓存 v2 语言守卫 + 首页 displayText 呈现"
else
  bad "WI140 天气本地化机制漂移：$WI140OUT"
fi
echo "[141] 单删闪退根治（fix_single_delete_crash：行集派生单源 + List 单点平铺渲染 + 提交点耐久行 + 行删除呈现同步景）"
# SD141-1 派生核心在位与纯度：纯 Foundation
# （无 UI 框架导入），三函数 + 行阵类型齐。
if [ -f "$HROWSF" ] \
   && has 'enum HomeRows' "$HROWSF" \
   && has 'static func fold(' "$HROWSF" \
   && has 'static func cardRows(' "$HROWSF" \
   && has 'static func listRows(' "$HROWSF" \
   && has 'enum HomeListRow' "$HROWSF" \
   && ! grep -q 'import SwiftUI\|import UIKit' "$HROWSF"; then
  ok "SD141-1 行集派生核心在位（纯 Foundation、fold/cardRows/listRows 三函数 + HomeListRow）"
else
  bad "SD141-1 派生核心缺件或纯度漂移"
fi
# SD141-2 List 单点平铺渲染：单一 ForEach
# (listRows)；旧 sublist 构造退役零残留；
# ForEach(shown) 只余网格子列一处。
if has 'ForEach(listRows)' "$HOMEF" \
   && has 'private func listRowView(' "$HOMEF" \
   && ! has 'private func sublist(' "$HOMEF" \
   && [ "$(grep -c 'ForEach(shown)' "$HOMEF")" -eq 1 ]; then
  ok "SD141-2 List 单一 ForEach(listRows) 平铺渲染（sublist 退役、ForEach(shown) 仅网格）"
else
  bad "SD141-2 List 渲染形态漂移（sublist=$(grep -c 'private func sublist(' "$HOMEF") foreachShown=$(grep -c 'ForEach(shown)' "$HOMEF"))"
fi
# SD141-3 同源消费：shownRows 经 cardRows、
# listRows 经 listRows、shownInSublist 委托
# fold——行集/注册/网格三方同源一份派生。
if has 'HomeRows.cardRows(' "$HOMEF" \
   && has 'HomeRows.listRows(' "$HOMEF" \
   && has 'HomeRows.fold(' "$HOMEF"; then
  ok "SD141-3 行集同源消费（cardRows/listRows/fold 三委托在位）"
else
  bad "SD141-3 行集派生同源漂移"
fi
# SD141-4 派生形态学表驱动（宿主 swiftc 实
# 跑）：折叠规则/折叠首卡删除升位/组消失/
# 间隔行规则/结构行序/展开提示/行阵与卡集
# 同段/身份唯一——删除形态学在派生层钉死。
SD141D=$(mktemp -d)
cat > "$SD141D/main.swift" <<'SDEOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func ids(_ rows: [HomeListRow]) -> [String] { rows.map { $0.id } }
// fold 规则：≤2 不折、3 未展开折（显 1）、
// 3 展开全显、0 恒空。
check(HomeRows.fold(total: 2, expanded: false).shown == 2
      && !HomeRows.fold(total: 2, expanded: false).folded, "fold2")
check(HomeRows.fold(total: 3, expanded: false).shown == 1
      && HomeRows.fold(total: 3, expanded: false).folded, "fold3")
check(HomeRows.fold(total: 3, expanded: true).shown == 3
      && !HomeRows.fold(total: 3, expanded: true).folded, "fold3x")
check(HomeRows.fold(total: 0, expanded: false).shown == 0, "fold0")
// 折叠文子列 [a,b,c]：只显首卡 a + 展开提示(3)。
let gFold = [HomeGroupShape(id: "today", imageIds: [], textIds: ["a", "b", "c"])]
let cards1 = HomeRows.cardRows(groups: gFold, expandedKeys: [])
check(cards1.count == 1 && cards1[0].memoId == "a", "folded_shows_first")
if case .card(_, _, _, .expand(let n)) = cards1[0] {
    check(n == 3, "expand_count")
} else { check(false, "expand_count") }
// 删首卡升位：余 [b,c]（≤2 不折）全显、无提示。
let gPromo = [HomeGroupShape(id: "today", imageIds: [], textIds: ["b", "c"])]
let cards2 = HomeRows.cardRows(groups: gPromo, expandedKeys: [])
check(cards2.map { $0.memoId } == ["b", "c"], "promotion_set")
check(cards2.allSatisfy {
    if case .card(_, _, _, .none) = $0 { return true }
    return false
}, "promotion_no_hint")
// 展开态 [a,b,c]：全显、末卡收起提示、首卡无提示。
let cards3 = HomeRows.cardRows(groups: gFold, expandedKeys: ["today-txt"])
check(cards3.map { $0.memoId } == ["a", "b", "c"], "expanded_set")
if case .card(_, _, _, .collapse) = cards3[2] {} else {
    check(false, "collapse_on_last")
}
if case .card(_, _, _, .none) = cards3[0] {} else {
    check(false, "first_no_hint")
}
// 组消失：单篇组删后行阵无组头/卡行（空态
// 旗开时只余结构行）。
let flagsEmpty = HomeListFlags(isReadOnly: false, hasNotice: false,
    showNewCard: true, hasVisible: false, showEmpty: true)
check(ids(HomeRows.listRows(groups: [], expandedKeys: [], flags: flagsEmpty))
      == ["row:top", "row:new", "row:empty"], "group_gone")
// 间隔行规则：图/文皆非空才在；纯文组无间隔。
let gMix = [HomeGroupShape(id: "g1", imageIds: ["i1"], textIds: ["t1"])]
let flagsFull = HomeListFlags(isReadOnly: true, hasNotice: true,
    showNewCard: true, hasVisible: true, showEmpty: false)
check(ids(HomeRows.listRows(groups: gMix, expandedKeys: [], flags: flagsFull))
      == ["row:top", "row:banner", "row:notice", "row:new",
          "row:gh:g1", "row:card:i1", "row:div:g1", "row:card:t1",
          "row:bottom"], "structure_order")
let gTxt = [HomeGroupShape(id: "g1", imageIds: [], textIds: ["t1"])]
check(!ids(HomeRows.listRows(groups: gTxt, expandedKeys: [], flags: flagsFull))
      .contains("row:div:g1"), "no_divider_textonly")
// 行阵卡段 == cardRows（同源）：多组混合集。
let gMulti = [
    HomeGroupShape(id: "pinned", imageIds: ["p1"], textIds: []),
    HomeGroupShape(id: "today", imageIds: ["i1", "i2"], textIds: ["a", "b", "c"]),
    HomeGroupShape(id: "week", imageIds: [], textIds: ["w1"]),
]
let listAll = HomeRows.listRows(groups: gMulti, expandedKeys: [], flags: flagsFull)
let cardSeg = listAll.filter { $0.memoId != nil }
check(cardSeg == HomeRows.cardRows(groups: gMulti, expandedKeys: []),
      "list_card_segment_equals_cardrows")
// 身份唯一：全阵 id 无重复。
check(Set(ids(listAll)).count == ids(listAll).count, "ids_unique")
if failures == 0 { print("HOME_ROWS_PASS") }
else { print("HOME_ROWS_FAIL \(failures)") }
SDEOF
SWIFTC141=""
for c141 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c141" ] && [ -x "$c141" ]; then
    SWIFTC141="$c141"; break
  fi
done
if [ -n "$SWIFTC141" ] \
   && "$SWIFTC141" -O -o "$SD141D/hr_test" \
        "$HROWSF" "$SD141D/main.swift" 2>"$SD141D/err.log" \
   && [ "$("$SD141D/hr_test" 2>/dev/null)" = "HOME_ROWS_PASS" ]; then
  ok "SD141-4 派生形态学表驱动全过（折叠/升位/组消失/间隔/行序/同源/唯一）"
else
  bad "SD141-4 派生形态学表驱动失败（swiftc=$SWIFTC141）"
  sed 's/^/    SD141-4: /' "$SD141D/err.log" | head -5
  "$SD141D/hr_test" 2>/dev/null | sed 's/^/    SD141-4: /' | head -5
fi
rm -rf "$SD141D"
# SD141-5 构建接线：新文件 69 遍 + homerows
# .o 两处 + primary 在位。
if [ "$(grep -c 'MomentHomeRows.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'homerows.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentHomeRows.swift"' "$SH"; then
  ok "SD141-5 行集派生文件构建接线（69 遍 + homerows.o ×2 + primary 在位）"
else
  bad "SD141-5 构建接线漂移（HR=$(grep -c 'MomentHomeRows.swift' "$SH") o=$(grep -c 'homerows.o' "$SH"))"
fi
# SD141-6 提交点耐久行：softRemove 段内
# 「软删提交」行在全部模型变更落定之后、
# 同段 flushNow 恰 2（变更前意图/落盘 +
# 提交点）。改判（0.9.81 合流）：原锚点
# armDeletion 随 feat_recycle_bin 两态模型
# 整套退役，锚点改指变更落定的末位动作
# presentUndoToast（toast 呈现），判据意
# 图（提交行在变更全部落定后、死亡窗二
# 分）不变。
SD141SEG=$(awk '/func softRemove/,/func restorePendingDeletion/' MomentLibrary.swift)
if echo "$SD141SEG" | grep -q '软删提交 id=' \
   && [ "$(echo "$SD141SEG" | grep -c 'flushNow()')" -eq 2 ] \
   && [ "$(echo "$SD141SEG" | grep -n 'presentUndoToast(id: item.id)' | cut -d: -f1)" -lt "$(echo "$SD141SEG" | grep -n '软删提交 id=' | cut -d: -f1)" ]; then
  ok "SD141-6 软删提交点耐久行（变更落定后记行 + 同段 flushNow ×2、死亡窗二分）"
else
  bad "SD141-6 提交点耐久行漂移"
fi
# SD141-7 行删除呈现同步景在位：目录 def +
# 景体 + 核心断言名（注册对账/计数对账）。
if has 'name: "home_row_delete_sync"' "$UITEST" \
   && has 'enum UITestScenarioHomeRowDelete' "$UITEST" \
   && has '"registry_reconciled"' "$UITEST" \
   && has '"counts_reconciled"' "$UITEST"; then
  ok "SD141-7 单删呈现同步景在位（home_row_delete_sync + 注册/计数对账断言）"
else
  bad "SD141-7 呈现同步景缺件"
fi

# ── [154] undo 步 7 前提裁定（fix_undo_step7_
# adjudicate）：0.9.80 装机步 7 两红定界为场景
# 前提缺陷——「文末键入」的落点不在 requestFocus
# 完成判据内（其契约只覆盖 editingBlockId）、场
# 景未显式落点亦未回读；应用两面（键入馈入记
# 0+0、撤销按所记恢复 0+0）忠实于记录、无缺陷，
# 产品码零改动。本组锁场景前提显式化形态与原判
# 据不放宽。组号沿革：本组在步 7 线自编
# [150] US150，与孤儿线 [150] OG150、头像
# 线 [150] AP150 三撞，0.9.81 组版改判
# [154] US154，锁值/判据一字不动。
US154SEG=$(awk '/static func viewSyncStep/,/static func clampStep/' "$UITEST")
US154RF=$(awk '/static func requestFocus/,/static func resignFocus/' "$UITEST")
# US154-1 前提断言在位：步 7 段内含键入前选区
# 回读断言名。
if echo "$US154SEG" | grep -q '"caret_at_end_before_type"'; then
  ok "US154-1 步 7 前提断言在位（caret_at_end_before_type）"
else
  bad "US154-1 步 7 前提断言缺失"
fi
# US154-2 落点次序：显式落文末（selectedRange
# 直置）→ 前提断言 → 委托链键入，段内行序恒定。
US154P=$(echo "$US154SEG" | grep -n 'tv.selectedRange = NSRange(' | head -1 | cut -d: -f1)
US154A=$(echo "$US154SEG" | grep -n '"caret_at_end_before_type"' | head -1 | cut -d: -f1)
US154T=$(echo "$US154SEG" | grep -n 'typeViaDelegateChain(tv, "庚")' | head -1 | cut -d: -f1)
if [ -n "$US154P" ] && [ -n "$US154A" ] && [ -n "$US154T" ] \
   && [ "$US154P" -lt "$US154A" ] && [ "$US154A" -lt "$US154T" ]; then
  ok "US154-2 步 7 落点次序（显式落文末 → 回读断言 → 键入）"
else
  bad "US154-2 步 7 落点次序漂移（place=$US154P assert=$US154A type=$US154T）"
fi
# US154-3 原判据一字不放宽：期望式两条与 wantCaret
# 单点声明恒在（real_path 期望 = baseText+庚、
# caret_restored 期望 = wantCaret+0）。
if echo "$US154SEG" | grep -q 'let typedText = baseText + "庚"' \
   && echo "$US154SEG" | grep -q 'liveAfterType?.text == typedText' \
   && echo "$US154SEG" | grep -q 'now?.selectedRange.location' \
   && echo "$US154SEG" | grep -q '== wantCaret' \
   && [ "$(echo "$US154SEG" | grep -c 'let wantCaret')" = 1 ]; then
  ok "US154-3 步 7 原判据不放宽（期望式两条 + wantCaret 单点）"
else
  bad "US154-3 步 7 原判据漂移"
fi
# US154-4 共享 helper 契约不动：requestFocus 完
# 成判据仍只认 editingBlockId、段内无 selectedRange
# （前提不塞共享面、不扰选区/幻影两步）。
if echo "$US154RF" | grep -q 'ed.editingBlockId == blockId' \
   && ! echo "$US154RF" | grep -q 'selectedRange'; then
  ok "US154-4 requestFocus 契约不动（判据只认 editingBlockId、无落点面）"
else
  bad "US154-4 requestFocus 契约漂移"
fi

# ── [155] 重做选区记录传递（fix_undo_step7_
# adjudicate 应用侧根治）：旧形态重做条目 sel
# 只靠撤销时刻实时抓取、无抓取即 nil 走兜底
# @0（真机：重做后光标落开头）。根治 = 条目
# 记编辑后选区 selAfter（馈入算定）+ 前驱选区
# selBefore 转存，步进间记录传递、实时抓取降
# 兜底。本组锁核心传递表驱动 + 接线普查。
UR155D=$(mktemp -d)
cat > "$UR155D/main.swift" <<'UREOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func sel(_ loc: Int, _ len: Int = 0) -> UndoSel {
    UndoSel(blockId: "A", location: loc, length: len)
}
// 单键：无实时选区往返，落点全由记录决定。
var h = UndoHistoryCore<String>()
_ = h.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
let u1 = h.performUndo(currentPayload: "S1",
                       currentKey: "S1",
                       currentSel: nil)
check(u1?.sel == sel(6), "undo_target_pre_sel")
let r1 = h.performRedo(currentPayload: "S0",
                       currentKey: "S0",
                       currentSel: nil)
check(r1?.payload == "S1", "redo_target_payload")
check(r1?.sel == sel(7), "redo_sel_from_record")
// 爆发：selAfter 随末键刷新，重做落爆发末位。
var hb = UndoHistoryCore<String>()
let f1 = hb.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
check(f1 == .pushed, "burst_first_pushed")
let f2 = hb.noteTextWillChange(
    entry: { ("Sx", "Sx") },
    sel: sel(7), selAfter: sel(8), now: 0.3)
check(f2 == .withinBurst, "burst_second_merged")
_ = hb.performUndo(currentPayload: "S2",
                   currentKey: "S2", currentSel: nil)
let rb = hb.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(rb?.sel == sel(8), "burst_redo_sel_last_key")
// 往返对称：再撤销回编辑前、再重做回编辑后。
var h3 = UndoHistoryCore<String>()
_ = h3.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
_ = h3.performUndo(currentPayload: "S1",
                   currentKey: "S1", currentSel: nil)
_ = h3.performRedo(currentPayload: "S0",
                   currentKey: "S0", currentSel: nil)
let u3 = h3.performUndo(currentPayload: "S1",
                        currentKey: "S1",
                        currentSel: nil)
check(u3?.sel == sel(6), "roundtrip_undo_sel")
let r3 = h3.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r3?.sel == sel(7), "roundtrip_redo_sel")
// 负对照：无记录 + 无抓取 → sel 恒 nil（降级
// 只在真不可映射时发生，核心不伪造落点）。
var h4 = UndoHistoryCore<String>()
_ = h4.recordOpBoundary(payload: "S0", key: "S0",
                        sel: sel(2))
_ = h4.performUndo(currentPayload: "S1",
                   currentKey: "S1", currentSel: nil)
let r4 = h4.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r4?.sel == nil, "unrecorded_redo_sel_nil")
// 无记录时实时抓取兜底仍在（旧行为不回退）。
var h5 = UndoHistoryCore<String>()
_ = h5.recordOpBoundary(payload: "S0", key: "S0",
                        sel: sel(2))
_ = h5.performUndo(currentPayload: "S1",
                   currentKey: "S1",
                   currentSel: sel(5))
let r5 = h5.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r5?.sel == sel(5), "live_capture_fallback")
// 去重刷新：sel/selAfter 同步刷新栈顶守卫。
var h6 = UndoHistoryCore<String>()
_ = h6.recordOpBoundary(payload: "S0", key: "S0",
                        sel: sel(0))
let f6 = h6.noteTextWillChange(
    entry: { ("S0", "S0") },
    sel: sel(6), selAfter: sel(7), now: 0)
check(f6 == .deduped, "dedup_feed")
let u6 = h6.performUndo(currentPayload: "S1",
                        currentKey: "S1",
                        currentSel: nil)
check(u6?.sel == sel(6), "dedup_sel_refreshed")
let r6 = h6.performRedo(currentPayload: "S0",
                        currentKey: "S0",
                        currentSel: nil)
check(r6?.sel == sel(7), "dedup_selafter_refreshed")
if failures == 0 { print("REDO_SEL_PASS") }
else { print("REDO_SEL_FAIL \(failures)") }
UREOF
SWIFTC151=""
for c151 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c151" ] && [ -x "$c151" ]; then
    SWIFTC151="$c151"; break
  fi
done
if [ -n "$SWIFTC151" ] \
   && "$SWIFTC151" -O -o "$UR155D/rs_test" \
        "$UNDO" "$UR155D/main.swift" 2>"$UR155D/err.log" \
   && [ "$("$UR155D/rs_test" 2>/dev/null)" = "REDO_SEL_PASS" ]; then
  ok "UR155-1 重做选区记录传递表驱动全过（单键/爆发末位/往返对称/负对照 nil/抓取兜底/去重刷新）"
else
  bad "UR155-1 记录传递表驱动失败（swiftc=$SWIFTC151）"
  sed 's/^/    UR155-1: /' "$UR155D/err.log" | head -5
  "$UR155D/rs_test" 2>/dev/null | sed 's/^/    UR155-1: /' | head -5
fi
rm -rf "$UR155D"
# UR155-2 模型接线：文本馈入恒传 selAfter（替
# 换起点 + 插入字符数，字符口径）。
UR155SEG=$(awk '/func noteTextWillChange\(blockId/,/func syncHistoryFlags/' MomentEditorModel.swift)
if echo "$UR155SEG" | grep -q 'selAfter: UndoSel(' \
   && echo "$UR155SEG" | grep -q 'location: loc + replacement.count'; then
  ok "UR155-2 文本馈入 selAfter 接线（loc + replacement.count）"
else
  bad "UR155-2 文本馈入 selAfter 接线漂移"
fi
# UR155-3 核心传递点：performUndo 取 selAfter/
# 转存 selBefore、performRedo 镜像。
# 沿革改判（fix_redo_caret_real_path，2026-
# 11-30）：performUndo 的 sel 取值次序重构为
# 派生（derivedAfter）→ 记录（selAfter）→ 抓
# 取——[155] 记录面降为第二顺位（真实路径存
# 储偏移不可靠、见 [158] RC158），本锁改指新
# 形态；selBefore 转存与 redo 镜像一字未动、
# UR155-1 表驱动（无派生器时记录传递全过）
# 判据不变。
UR155PU=$(awk '/mutating func performUndo/,/mutating func performRedo/' "$UNDO")
UR155PR=$(awk '/mutating func performRedo/,/^}/' "$UNDO")
if echo "$UR155PU" | grep -q 'sel: derivedAfter' \
   && echo "$UR155PU" | grep -q '?? target.selAfter' \
   && echo "$UR155PU" | grep -q 'selBefore: target.sel' \
   && echo "$UR155PR" | grep -q 'sel: target.selBefore' \
   && echo "$UR155PR" | grep -q 'selAfter: target.sel'; then
  ok "UR155-3 步进选区记录传递点（undo 派生→selAfter+转存 selBefore、redo 镜像）"
else
  bad "UR155-3 步进选区记录传递点漂移"
fi
# UR155-4 恢复面兜底形态不变：restoreSelection
# 仍以「sel 在位且单元可映射」为映射门、余者
# 才走 @0(fallback)（降级面不扩不缩）。
UR155RS=$(awk '/private func restoreSelection/,/func undo\(\)/' MomentEditorModel.swift)
if echo "$UR155RS" | grep -q 'if let sel, let unit = textUnit(id: sel.blockId)' \
   && echo "$UR155RS" | grep -q '@0(fallback)'; then
  ok "UR155-4 选区恢复映射门不变（可映射才落点、余者兜底）"
else
  bad "UR155-4 选区恢复映射门漂移"
fi

echo
echo "[142] 性能/数据四性审计 F1（audit_perf_data_20261130：搜索 haystack 按版本缓存 + 命中集 Set 化——G-12 余量 / B-8）"
# PD142-1：命中集 Set 持有（声明单点 + 数组形
#   零残留）——visibleMemos 成员判定回 O(1)。
# PD142-2：haystack 缓存接入计算单点（段内经
#   haystack(of:) 且直建调用零残留；静态构建器
#   定义恰 1）。
# PD142-3：缓存代际键 = memosVersion（段内失
#   效判定在位）——内容变更必失效、无陈旧窗。
# PD142-4：GroupsKey 命中分量随 Set 化（归组
#   相等比较口径不变）。
CS142=$(awk '/func computeSearchHits\(query:/,/^    }/' "$LIBRARY")
HS142=$(awk '/private func haystack\(of memo/,/^    }/' "$LIBRARY")
if [ "$(grep -cF '@Published var searchHits: Set<String>? = nil' "$LIBRARY")" = 1 ] \
   && [ "$(grep -cF 'var searchHits: [String]?' "$LIBRARY")" = 0 ]; then
  ok "PD142-1 命中集 Set 持有（声明单点 + 数组形零残留）"
else
  bad "PD142-1 命中集持有形态漂移（Set 声明缺失或数组形残留）"
fi
if echo "$CS142" | grep -qF 'haystack(of: m).contains(needle)' \
   && [ "$(echo "$CS142" | grep -cF 'Self.searchHaystack(of:')" = 0 ] \
   && [ "$(grep -cF 'static func searchHaystack(of memo: MemoItem)' "$LIBRARY")" = 1 ]; then
  ok "PD142-2 haystack 缓存接入计算单点（直建零残留 + 构建器单点）"
else
  bad "PD142-2 haystack 缓存接线漂移（计算单点未走缓存或构建器分叉）"
fi
if echo "$HS142" | grep -qF 'haystackCacheVersion != memosVersion' \
   && echo "$HS142" | grep -qF 'haystackCache = [:]'; then
  ok "PD142-3 haystack 缓存代际失效（memosVersion 键 + 整表作废）"
else
  bad "PD142-3 haystack 缓存失效键漂移（陈旧窗风险）"
fi
if [ "$(grep -cF 'var hits: Set<String>?' "$HOMEF")" = 1 ]; then
  ok "PD142-4 GroupsKey 命中分量 Set 化"
else
  bad "PD142-4 GroupsKey 命中分量形态漂移"
fi

echo
echo "[143] 性能/数据四性审计 F2（audit_perf_data_20261130 R-6：归组缓存键加本地日期分量——跨午夜分桶不刷新）"
# PD143-1：GroupsKey 日期分量在位（字段单点）。
# PD143-2：键构造点喂日期（构造单点计数 1）。
# PD143-3：日期键口径 = Calendar.current 本地
#   日界三元（与分桶同一时区源，段内取核）。
DK143=$(awk '/private static func localDayKey/,/^    }/' "$HOMEF")
if [ "$(grep -cF 'var day: String' "$HOMEF")" = 1 ]; then
  ok "PD143-1 GroupsKey 日期分量在位"
else
  bad "PD143-1 GroupsKey 日期分量缺失（跨午夜陈旧口径回潮）"
fi
if [ "$(grep -cF 'day: Self.localDayKey(Date())' "$HOMEF")" = 1 ]; then
  ok "PD143-2 归组键构造喂本地日期（单点）"
else
  bad "PD143-2 归组键构造未喂日期或喂点分叉"
fi
if echo "$DK143" | grep -qF 'Calendar.current.dateComponents' \
   && echo "$DK143" | grep -qF '[.year, .month, .day]'; then
  ok "PD143-3 日期键口径（Calendar.current 本地日界）"
else
  bad "PD143-3 日期键口径漂移（时区源与分桶分叉）"
fi

echo
echo "[144] 性能/数据四性审计 F3（audit_perf_data_20261130 D-4：SVG 光栅队列作业看门狗——单 job 楔死不再堵死全队列）"
# PD144-1：看门狗状态 + 时限常数在位。
# PD144-2：武装/撤销单点——pump 内武装、
#   finish 内撤销（健康收口先行、看门狗只兜
#   楔死）。
# PD144-3：楔死处置三件——error 行留痕、
#   webview 整只弃置（webView = nil）、
#   finish(nil) 推进队列。
PUMP144=$(awk '/private func pump\(\)/,/^    }/' "$SVGR")
FIN144=$(awk '/private func finish\(_ img/,/^    }/' "$SVGR")
WD144=$(awk '/private func armWatchdog/,/^    }/' "$SVGR")
if [ "$(grep -cF 'private var watchdog: DispatchWorkItem?' "$SVGR")" = 1 ] \
   && [ "$(grep -cF 'static let jobTimeout: TimeInterval = 15' "$SVGR")" = 1 ]; then
  ok "PD144-1 光栅看门狗状态 + 15s 时限常数在位"
else
  bad "PD144-1 光栅看门狗缺失（楔死无兜底回潮）"
fi
if echo "$PUMP144" | grep -qF 'armWatchdog(seq: jobSeq)' \
   && echo "$FIN144" | grep -qF 'watchdog?.cancel()'; then
  ok "PD144-2 看门狗武装/撤销单点（pump 武装 + finish 撤销）"
else
  bad "PD144-2 看门狗武装/撤销点漂移"
fi
if echo "$WD144" | grep -qF 'SVG 光栅化超时' \
   && echo "$WD144" | grep -qF 'self.webView = nil' \
   && echo "$WD144" | grep -qF 'self.finish(nil)' \
   && echo "$WD144" | grep -qF 'self.currentSeq == seq'; then
  ok "PD144-3 楔死处置（留痕 + webview 重建 + 失败推进 + seq 同一性核）"
else
  bad "PD144-3 楔死处置不全（留痕/重建/推进/同一性缺一）"
fi

echo
echo "[145] 性能/数据四性审计 F4（audit_perf_data_20261130 D-8：图片失败闸门级复位 + 图片页失败面点按重试）"
# PD145-1：闸门复位单点 + loader.retry 接线
#   （段内含 resetForRetry 调用与失败态先落）。
# PD145-2：闸门复位行为表驱动（宿主 swiftc
#   编译纯核心实跑：同键 skip → 复位 → 同键
#   回 .start → 再 skip；复位不扰键变语义）。
# PD145-3：图片页失败面消费（loader.retry
#   调用 + media.retry 文案在位）。
RT145=$(awk '/func retry\(fileId: String\?, urlString: String\?,/,/^    }/' "$MDEC")
if [ "$(grep -cF 'mutating func resetForRetry()' "$IMGCORE")" = 1 ] \
   && echo "$RT145" | grep -qF 'gate.resetForRetry()' \
   && echo "$RT145" | grep -qF 'failed = false'; then
  ok "PD145-1 闸门复位单点 + loader.retry 接线（复位 + 失败态先落）"
else
  bad "PD145-1 闸门复位/loader.retry 接线漂移"
fi
PD145D=$(mktemp -d)
cat > "$PD145D/main.swift" <<'PDEOF'
// 闸门复位行为表驱动（audit_perf_data F4）。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

var g = ImageLoadGate()
check(g.offer(fileId: "att-a", urlString: nil)
        == .start, "first start")
check(g.offer(fileId: "att-a", urlString: nil)
        == .skip, "same skip (pre-reset)")
g.resetForRetry()
check(g.currentKey == nil, "reset clears key")
check(g.offer(fileId: "att-a", urlString: nil)
        == .start, "same key start after reset")
check(g.offer(fileId: "att-a", urlString: nil)
        == .skip, "same skip after re-offer")
g.resetForRetry()
check(g.offer(fileId: "att-b", urlString: nil)
        == .start, "other key start after reset")
check(g.offer(fileId: "att-a", urlString: nil)
        == .reload, "key swap still reload")

if failures == 0 {
    print("IMGLOAD_GATE_RESET_PASS")
} else {
    print("IMGLOAD_GATE_RESET_FAIL \(failures)")
}
PDEOF
SWIFTC145=""
for c145 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c145" ] && [ -x "$c145" ]; then
    SWIFTC145="$c145"; break
  fi
done
if [ -n "$SWIFTC145" ] \
   && "$SWIFTC145" -O -o "$PD145D/gate_test" \
        "$IMGCORE" "$PD145D/main.swift" 2>"$PD145D/err.log" \
   && [ "$("$PD145D/gate_test" 2>/dev/null)" = "IMGLOAD_GATE_RESET_PASS" ]; then
  ok "PD145-2 闸门复位行为表驱动全过（skip→复位→start 语义）"
else
  bad "PD145-2 闸门复位行为表驱动失败（swiftc=$SWIFTC145）"
  sed 's/^/    PD145-2: /' "$PD145D/err.log" | head -5
  "$PD145D/gate_test" 2>/dev/null | sed 's/^/    PD145-2: /' | head -5
fi
rm -rf "$PD145D"
if [ "$(grep -cF 'loader.retry(' "$IPAGE")" = 1 ] \
   && [ "$(grep -cF 'Lang.t("media.retry")' "$IPAGE")" = 1 ]; then
  ok "PD145-3 图片页失败面点按重试（loader.retry + media.retry 文案）"
else
  bad "PD145-3 图片页失败面重试消费缺失"
fi

echo
echo "[146] 性能/数据四性审计 F5（audit_perf_data_20261130 E-4：备份导出/校验/导入整包重活脱主线程）"
# PD146-1：Library 备份串行队列 + 三异步入口
#   （本体在队列执行、完成回主线程）。
# PD146-2：设置页三调用点改异步消费、同步直
#   调零残留；同步本体保留（救援页导出仍在）。
# PD146-3：ErrBadge.add 主线程收口（后台投递
#   跳主线程再落 @Published）。
# PD146-4：busy 门（状态位 + 入口行 disabled）。
if [ "$(grep -cF 'label: "moment.backup"' "$LIBRARY")" = 1 ] \
   && [ "$(grep -cF 'func exportZipAsync(' "$LIBRARY")" = 1 ] \
   && [ "$(grep -cF 'func stageImportAsync(' "$LIBRARY")" = 1 ] \
   && [ "$(grep -cF 'func commitStagedImportAsync(' "$LIBRARY")" = 1 ] \
   && [ "$(grep -cF 'backupQueue.async' "$LIBRARY")" = 3 ]; then
  ok "PD146-1 备份串行队列 + 三异步入口在位"
else
  bad "PD146-1 备份异步入口漂移"
fi
if [ "$(grep -cF 'library.exportZipAsync' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -cF 'library.stageImportAsync' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -cF 'library.commitStagedImportAsync' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -cF 'library.commitStagedImport()' "$SETVIEWS")" = 0 ] \
   && [ "$(grep -cF 'library.stageImport(from: url)' "$SETVIEWS")" = 0 ] \
   && [ "$(grep -cF 'library.exportZip()' "$RESCUE")" = 1 ]; then
  ok "PD146-2 设置页三点异步消费 + 同步直调零残留（救援同步本体保留）"
else
  bad "PD146-2 设置页备份调用形态漂移"
fi
EB146=$(awk '/private func add\(kind: String, message: String,/,/^    }/' "$DIAG")
if echo "$EB146" | grep -qF 'guard Thread.isMainThread else' \
   && echo "$EB146" | grep -qF 'DispatchQueue.main.async'; then
  ok "PD146-3 ErrBadge.add 主线程收口（后台投递跳主线程）"
else
  bad "PD146-3 ErrBadge 线程收口缺失"
fi
if [ "$(grep -cF '@Published var backupBusy' "$SETVIEWS")" = 1 ] \
   && [ "$(grep -cF '.disabled(ui.backupBusy)' "$SETVIEWS")" = 1 ]; then
  ok "PD146-4 备份 busy 门（状态位 + 入口行禁用）"
else
  bad "PD146-4 备份 busy 门漂移"
fi

echo
echo "[147] 性能/数据四性审计 F6（audit_perf_data_20261130：Diag 归档解码脱冷启主线程 + 写出前载入纪律）"
# PD147-1：归档状态机在位 + loadIfNeeded 段
#   内全量同步解码已退役（只余后台解码启动）。
# PD147-2：三变更/写出点（persist/freeze-
#   Today/applyAutodelete）段内各有 ensure
#   同步补完——未载入绝不写盘清档的构造锁。
# PD147-3：落地合并形态（冻结在前 + 存量、
#   60 天截断、自动删除补跑）。
LD147=$(awk '/func loadIfNeeded\(\) \{/,/^    }/' "$DIAG")
if [ "$(grep -cF 'private var archivesState' "$DIAG")" = 1 ] \
   && echo "$LD147" | grep -qF 'startArchivesLoad()' \
   && ! echo "$LD147" | grep -qF 'read(archivePath)'; then
  ok "PD147-1 归档异步状态机 + loadIfNeeded 同步全解码退役"
else
  bad "PD147-1 归档加载形态漂移"
fi
PS147=$(awk '/private func persist\(\) \{/,/^    }/' "$DIAG")
FZ147=$(awk '/private func freezeToday\(\) \{/,/^    }/' "$DIAG")
AD147=$(awk '/func applyAutodelete\(\) \{/,/^    }/' "$DIAG")
if echo "$PS147" | grep -qF 'ensureArchivesLoaded()' \
   && echo "$FZ147" | grep -qF 'ensureArchivesLoaded()' \
   && echo "$AD147" | grep -qF 'ensureArchivesLoaded()'; then
  ok "PD147-2 三变更/写出点 ensure 补完纪律（persist/freeze/autodelete）"
else
  bad "PD147-2 ensure 纪律缺口（写盘清档风险回潮）"
fi
LA147=$(awk '/private func landArchives/,/^    }/' "$DIAG")
if echo "$LA147" | grep -qF 'pendingFrozen + decoded' \
   && echo "$LA147" | grep -qF 'prefix(60)' \
   && echo "$LA147" | grep -qF 'applyAutodelete()'; then
  ok "PD147-3 落地合并形态（冻结在前/60 截断/自动删除补跑）"
else
  bad "PD147-3 落地合并形态漂移"
fi

echo
echo "[148] 性能/数据四性审计 F7（audit_perf_data_20261130 准确性小批：字数同源口径 / lastEditTs 成功后推进 / verifyStore 待删拆分）"
# PD148-1：wordCount 段 = paragraph 集 + 去
#   \n + UTF-16 码元，isText 宽集零残留。
# PD148-2：persist 段内 lastEditTs 写入点在
#   upsertMemoJson 之后（行序锁：失败路不推
#   进）；段内 lastEditTs 恰 1 处。
# PD148-3：verifyStore 回 pending 拆分 + 两
#   消费面（Diag 行 pending= / 桥 payload
#   storePendingCount）同落。
WC148=$(awk '/var wordCount: Int \{/,/^    }/' "$EMODEL")
if echo "$WC148" | grep -qF 'type == "paragraph"' \
   && echo "$WC148" | grep -qF 'utf16.count' \
   && ! echo "$WC148" | grep -qF 'isText'; then
  ok "PD148-1 字数同源口径（paragraph 集 + UTF-16 码元，isText 宽集退役）"
else
  bad "PD148-1 字数口径漂移"
fi
PS148=$(awk '/^    func persist\(_ item: MemoItem\) \{/,/^    }/' "$LIBRARY")
LN_UP=$(echo "$PS148" | grep -n 'upsertMemoJson' | head -1 | cut -d: -f1)
LN_TS=$(echo "$PS148" | grep -n 'lastEditTs' | head -1 | cut -d: -f1)
if [ -n "$LN_UP" ] && [ -n "$LN_TS" ] \
   && [ "$LN_TS" -gt "$LN_UP" ] \
   && [ "$(echo "$PS148" | grep -c 'lastEditTs')" = 1 ]; then
  ok "PD148-2 lastEditTs 落盘成功后推进（行序锁，段内恰 1 处）"
else
  bad "PD148-2 lastEditTs 推进点漂移（up=$LN_UP ts=$LN_TS）"
fi
VS148=$(awk '/func verifyStore\(\)/,/^    }/' "$LIBRARY")
if echo "$VS148" | grep -qF 'pending: Int' \
   && echo "$VS148" | grep -qF 'deletedAtMs != nil' \
   && [ "$(grep -cF 'pending=\(v.pending)' "$DIAGVIEW")" = 1 ] \
   && [ "$(grep -cF '"storePendingCount"' "$BTOOLS")" = 1 ]; then
  ok "PD148-3 verifyStore 待删拆分 + Diag/桥两消费面同落"
else
  bad "PD148-3 verifyStore 拆分或消费面缺失"
fi

echo
echo "[149] 性能/数据四性审计 F10（audit_perf_data_20261130：桥回读在席分叉标 / 前台猝死冲刷补全 / 附件读失败留痕）"
# PD149-1：notesGet 段含 editorDirty 置键 +
#   isDiverged 判定（在席未落盘对读方可见）。
# PD149-2：冲刷触发三源齐备（background 既
#   有 + terminate + memwarn），同走 saveNow。
# PD149-3：attachmentData 段抛错留痕
#   （logErrorOnce + ATTACH 行），try? 吞错
#   形态零残留。
NG149=$(awk '/static func notesGet\(/,/^    }/' "$BTOOLS")
if echo "$NG149" | grep -qF 'payload["editorDirty"] = true' \
   && echo "$NG149" | grep -qF 'BridgeEditorSeat.isDiverged'; then
  ok "PD149-1 notes_get 在席分叉标（editorDirty + isDiverged）"
else
  bad "PD149-1 notes_get 分叉标缺失"
fi
if [ "$(grep -cF 'EDIT flush src=background' "$SRC")" = 1 ] \
   && [ "$(grep -cF 'EDIT flush src=terminate' "$SRC")" = 1 ] \
   && [ "$(grep -cF 'EDIT flush src=memwarn' "$SRC")" = 1 ]; then
  ok "PD149-2 冲刷三源齐备（background/terminate/memwarn 同走 saveNow）"
else
  bad "PD149-2 冲刷触发源不全"
fi
AD149=$(awk '/func attachmentData\(_ id: String\) -> Data \{/,/^    }/' "$LIBRARY")
if echo "$AD149" | grep -qF 'ATTACH read failed' \
   && echo "$AD149" | grep -qF 'logErrorOnce' \
   && ! echo "$AD149" | grep -qF 'try? lib?.attachmentData'; then
  ok "PD149-3 附件读失败留痕（抛错不再与缺失同形吞没）"
else
  bad "PD149-3 附件读失败诚实面漂移"
fi

echo "[150] 孤儿附件定删回收（fix_orphan_attachment_gc，用户 2026-11-30 裁定：永久删除时回收孤儿附件字节，接受备份口径随之变更）"
# OG150-1 回收漏斗单点（storage）：remove_memo
#   是全库唯一定删函数，回收在其同一事务内
#   （删行 → reclaim_orphans_tx → commit），
#   返回 ReclaimStats；逐 id 删字节行的 SQL
#   只在回收子程内（全表替换的 swap_library
#   整表 DELETE 不带 id 谓词、不在此列）。
# OG150-2 FFI 回串形态：remove_memo 回
#   `reclaimed/bytes/skipped/ids` 四键统计串
#   （Swift 漏斗按键扫描的契约面）。
# OG150-3 引用普查面（core 单点）：全树递归
#   收 fileId 键 + items 裸字符串条目两路、
#   空串不算——引用面清单（attrs.fileId /
#   gallery·attachment items 条目 / 旧形顶层
#   fileId / children 载体）由此二路全覆盖，
#   摘任一路恰红（行为面由 core/storage 单
#   测逐形态锁）。
# OG150-4 Swift 漏斗单点：lib.removeMemo(
#   全文件恰 1 处且在 removeMemoWithReclaim
#   漏斗段内；定删路径全经漏斗（合流改判：
#   本锁落线时三条路径——再水化过期 /
#   commitPendingDeletion / remove 直删；
#   0.9.81 合流随 feat_recycle_bin 两态模型
#   退役其余两路，定删只出 commitPending-
#   Deletion 漏斗，计数改判 def + 1 path，
#   判据意图（定删无旁路）不变）；漏斗段含
#   缩略图随源清（MediaThumbStore.remove）
#   与回收/跳过两条 Diag 记账行。回收页的
#   页面删除亦经此漏斗（同锁自动覆盖）。
# OG150-5 失败不回收 + 待删保留语义标记：
#   回收子程全表扫描 memo_json（无 deleted
#   谓词——待删行在表内、其引用照常保留）；
#   skipped 双路在位（坏行 JSON / 清单不可
#   解析各一）；清单摘除经 manifest_dirty
#   同事务回写（字节与名册不许只改一面）。
# OG150-6 桥景在册：attachment_gc_roundtrip
#   注册 + 分发 + 步表 + 关键断言名（共享回
#   收 / 待删保留）在位（基数由 B27-2/B67-6
#   改判同守）。2026-11-30 fix_gc_scene_
#   step4 改判注：步 4/7 定删驱动由「轮询
#   等窗到期自动提交」（旧步函数 WaitStep
#   形态）改「回收漏斗显式定删」（gcExplicit
#   CommitStep）——窗模型随 0.9.81 回收页
#   两态模型退役，0.9.82 装机实跑步 4 红定
#   界为场景量法缺陷（app 行为与现行口径一
#   致、判据意图不变）；原两断言（truly_
#   deleted_after_window / reclaim_diag_
#   line）逐字保留（前者名为沿革遗留词，
#   同 snapshot_pending_window_restore 景
#   id 口径），新增负对照两断言（定删前仍
#   在集内 / 附件未回收，防自动提交回潮）
#   同入本锁；旧步函数名与旧步标签零残留。
OG150OUT=$(python3 - "$STORAGE_RS" "$FFI_RS" ../../../crates/core/src/model.rs "$LIBRARY" "$BSCEN" <<'PYEOF'
import sys

def read(p):
    return open(p, encoding="utf-8").read()

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

storage = read(sys.argv[1])
ffi = read(sys.argv[2])
model = read(sys.argv[3])
library = read(sys.argv[4])
bscen = read(sys.argv[5])
problems = []

rm = seg(storage, "pub fn remove_memo(")
if "-> Result<ReclaimStats>" not in rm:
    problems.append("OG150-1 remove_memo return drift")
ci = rm.find("Self::reclaim_orphans_tx(&tx)")
ti = rm.find("tx.commit()")
if not (0 <= ci < ti):
    problems.append("OG150-1 reclaim not in remove_memo tx")
if storage.count("fn reclaim_orphans_tx") != 1:
    problems.append("OG150-1 reclaim fn count != 1")
rec = seg(storage, "fn reclaim_orphans_tx(")
if rec.count("DELETE FROM attachments WHERE id = ?1") != 1:
    problems.append("OG150-1 per-id byte delete not in reclaim")

fm = seg(ffi, "pub fn remove_memo(")
if "reclaimed={} bytes={} skipped={} ids={}" not in fm:
    problems.append("OG150-2 ffi stats line drift")

cen = seg(model, "pub fn attachment_refs_in_memo_json(")
for marker in ['k == "fileId"', 'k == "items"',
               "el.as_str()", "!s.is_empty()",
               "walk(val, out)"]:
    if marker not in cen:
        problems.append("OG150-3 census marker missing: "
                        + marker)

if library.count("lib.removeMemo(") != 1:
    problems.append("OG150-4 direct removeMemo count != 1")
fun = seg(library, "func removeMemoWithReclaim(")
if "try lib.removeMemo(id: id)" not in fun:
    problems.append("OG150-4 funnel does not wrap removeMemo")
if library.count("removeMemoWithReclaim(") != 2:
    problems.append("OG150-4 funnel uses != 2 (def + 1 path)")
for marker in ["MediaThumbStore.remove(fid:",
               "ATTACH reclaim memo=",
               "ATTACH reclaim skipped"]:
    if marker not in fun:
        problems.append("OG150-4 funnel marker missing: "
                        + marker)

if "SELECT memo_json FROM memos" not in rec:
    problems.append("OG150-5 census not full-table")
if "deleted" in rec.split("SELECT memo_json FROM memos")[1] \
        .split(";")[0]:
    problems.append("OG150-5 census filters deleted rows")
if rec.count("skipped: true") != 2:
    problems.append("OG150-5 skipped paths != 2")
if "manifest_dirty" not in rec:
    problems.append("OG150-5 manifest writeback missing")

for marker in ['id: "attachment_gc_roundtrip"',
               'case "attachment_gc_roundtrip"',
               "func attachmentGcSteps",
               "func gcExplicitCommitStep",
               "still_pending_before_commit",
               "attachment_not_yet_reclaimed",
               "shared_attachment_reclaimed",
               "pending_reference_retained",
               "reclaim_diag_line"]:
    if marker not in bscen:
        problems.append("OG150-6 scenario marker missing: "
                        + marker)
for retired in ["gcCommitWaitStep",
                "window expiry commits"]:
    if retired in bscen:
        problems.append("OG150-6 retired window-drive "
                        + "residue: " + retired)

# OG150-7 端侧注册表同摘（fix_gc_scene_
#   step5_adjudicate 改判新增）：storage 事
#   务摘的是字节行 + 磁盘清单条目，端侧名册/
#   类型注册表缓存（attachmentNames /
#   attachmentTypes）是清单的会话镜像——漏
#   斗收口段须按实回收集（r.ids 循环内、与
#   缩略图同摘、记账行之前）摘除两缓存，全
#   文件各恰一处（单点）；0.9.83 装机步 5 红
#   定界为此面残留（字节已真消、名册缓存报
#   present），非场景量法缺陷，场景判据一
#   字未动。
mi = fun.find("MediaThumbStore.remove(fid:")
ni = fun.find("attachmentNames.removeValue(forKey: fid)")
ti2 = fun.find("attachmentTypes.removeValue(forKey: fid)")
di = fun.find("ATTACH reclaim memo=")
if not (0 <= mi < ni < di and 0 <= mi < ti2 < di):
    problems.append("OG150-7 registry eviction not in "
                    + "reclaim branch (thumb<names/types<diag)")
if library.count("attachmentNames.removeValue") != 1:
    problems.append("OG150-7 names eviction count != 1")
if library.count("attachmentTypes.removeValue") != 1:
    problems.append("OG150-7 types eviction count != 1")

if problems:
    print("OG150 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("OG150 OK")
PYEOF
)
if [ "$OG150OUT" = "OG150 OK" ]; then
  ok "OG150-1..7 定删回收漏斗单点（storage 同事务）+ FFI 回串 + 普查两路 + Swift 漏斗/缩略图/记账 + 失败不回收/待删保留 + 回收桥景 + 端侧注册表同摘"
else
  bad "OG150 孤儿附件回收机制漂移：$OG150OUT"
fi

echo "[151] 回收页（feat_recycle_bin：两态模型——软删只进集不定删/定删只出 commitPendingDeletion 漏斗/toast 纯呈现过期零副作用/窗机制零残留/route 与入口/五语 recycle 族/构建接线/回收全环景；用户 2026-11-30 裁定；组号沿革：本组在回收线自编 [137] RB137，与已发 [137] UR137 撞号，0.9.81 组版改判 [151] RB151，锁值/判据一字不动）"
# RB151-1 生命周期单点：softRemove 段内无
#   定删调用（软删只登记）；全 Library 内
#   try lib.removeMemo 恰一且在漏斗段
#   removeMemoWithReclaim 内，commit 段经漏
#   斗包装落盘（0.9.81 合流改判：孤儿回收线
#   的漏斗包装在合流时替换 commit 段直调
#   点，锁点随之改指包装形，与 AU127-2 改
#   指同点；定删漏斗单点意图不变，孤儿直
#   删 remove 已随尾巴清零删除）；回收页定
#   删/恢复只走漏斗与恢复单点；桥 restore
#   走核心恢复单点、旧「仅最近一篇」守卫零
#   残留。
# RB151-2 窗机制零残留：窗状态机标识（arm/
#   窗常量/计时字典/再水化分流）与窗语义字
#   面（不支持错误码/到期字段键）在全部 app
#   源码计数为 0；新呈现常量 undoToastMs 与
#   presentUndoToast 在位。
# RB151-3 toast 纯呈现：Home 呈现绑
#   undoToastId、撤销钮按呈现 id 走恢复单
#   点；presentUndoToast 段内不触待删集与
#   定删（过期零副作用的执行面）。
# RB151-4 route/入口：Sub.recycle + 数据区
#   行（标题键 + 计数同源 pendingDeletions）
#   + openRecycle 动作（目的地构造由
#   BR126-3 八页普查同守）。
# RB151-5 回收页形态：行集由待删集单点派
#   生（values.sorted）、fontHub 观察恰一、
#   Diag 打点齐、ChromeView + 内容框在位；
#   五语 recycle.* 键族齐备（集合恒等由
#   [9] 同守，本条锁族在位）。改判沿革
#   （feat_recycle_multiselect）：多选改判后
#   页面 Diag 面由单篇四行（restore id= /
#   purge id= / purge_all n=）改批量两行
#   （restore_batch / purge_batch），本条针
#   随之改指批量行（进页行不变）；键族由
#   十键改十一键——清空三键（empty_all /
#   empty_title / empty_msg）与单篇确认两
#   键（purge_title / purge_msg）随面退役、
#   多选六键（edit / confirm / select_all /
#   deselect_all / purge_batch_title /
#   purge_batch_msg）新立，锁族在位意图不
#   变。多选机制全集由 [160] RM160 同守。
# RB151-6 构建接线：新文件 69 遍 +
#   recyclebin.o ×2 + primary 在位。
# RB151-7 回收全环景：注册（B27-2 守基
#   数）+ 分发 + 非最近篇恢复断言 + 负对照
#   断言在景体内。
RB151OUT=$(python3 - "$LIBRARY" "$RBV" "$BTOOLS" \
    "$SETVIEWS" "$HOMEF" "$BSCEN" "$LANGDIR" <<'PYEOF'
import glob, json, os, sys
lib = open(sys.argv[1], encoding="utf-8").read()
rbv = open(sys.argv[2], encoding="utf-8").read()
btools = open(sys.argv[3], encoding="utf-8").read()
sv = open(sys.argv[4], encoding="utf-8").read()
home = open(sys.argv[5], encoding="utf-8").read()
bscen = open(sys.argv[6], encoding="utf-8").read()
langdir = sys.argv[7]
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# RB151-1
sr = seg(lib, "func softRemove(_ item: MemoItem)")
if not sr:
    problems.append("RB151-1 softRemove missing")
else:
    if "commitPendingDeletion" in sr \
            or "removeMemo" in sr:
        problems.append(
            "RB151-1 softRemove must not commit")
    if "pendingDeletions[item.id] = (it, now)" \
            not in sr:
        problems.append(
            "RB151-1 softRemove registration missing")
if lib.count("try lib.removeMemo") != 1:
    problems.append("RB151-1 removeMemo call != 1")
commit = seg(lib, "func commitPendingDeletion(id: String,")
if "try removeMemoWithReclaim(id: id, via: lib)" \
        not in commit:
    problems.append(
        "RB151-1 removeMemo not in commit funnel")
if "func remove(_ item: MemoItem)" in lib:
    problems.append("RB151-1 orphan remove residue")
if rbv.count("commitPendingDeletion") < 2:
    problems.append(
        "RB151-1 recycle purge not via funnel")
if rbv.count("restorePendingDeletion(id:") != 1:
    problems.append(
        "RB151-1 recycle restore not via core")
rst = seg(btools, "static func restoreDeleted(")
if "library.restorePendingDeletion(id: id)" \
        not in rst:
    problems.append(
        "RB151-1 bridge restore not via core")
if "library.undoDeletion()" in rst:
    problems.append(
        "RB151-1 bridge restore still latest-only path")

# RB151-2
appdir = os.path.dirname(os.path.abspath(
    sys.argv[1]))
allsrc = ""
for p in glob.glob(os.path.join(appdir,
                                "*.swift")):
    with open(p, encoding="utf-8") as f:
        allsrc += f.read()
for token in ("armDeletion", "undoWindowMs",
              "deletionWorks", "rehydratePlan",
              "RehydratePlan",
              '"restore_unsupported"',
              '"undoExpiresAtMs"'):
    if token in allsrc:
        problems.append(
            "RB151-2 window residue: " + token)
if "static let undoToastMs" not in lib:
    problems.append("RB151-2 undoToastMs missing")
if "func presentUndoToast" not in lib:
    problems.append("RB151-2 presentUndoToast missing")

# RB151-3
if "library.undoToastId != nil" not in home:
    problems.append(
        "RB151-3 toast not bound to undoToastId")
toast = seg(lib, "func presentUndoToast")
if not toast:
    problems.append("RB151-3 toast arm missing")
else:
    if "pendingDeletions" in toast \
            or "commitPendingDeletion" in toast:
        problems.append(
            "RB151-3 toast arm touches deletion state")
if "library.restorePendingDeletion(id: id)" \
        not in home:
    problems.append(
        "RB151-3 toast undo not via restore core")

# RB151-4
for needle in ("case .recycle:",
               "nav.route = .recycle",
               '"openRecycle"',
               'Lang.t("recycle.title")',
               "library.pendingDeletions.count"):
    if needle not in sv:
        problems.append("RB151-4 settings: " + needle)

# RB151-5
if "library.pendingDeletions.values.sorted" \
        not in rbv:
    problems.append(
        "RB151-5 rows not derived from pending set")
if rbv.count("@ObservedObject private var "
             "fontHub") != 1:
    problems.append("RB151-5 fontHub observe != 1")
for needle in ("RECYCLE enter n=",
               "RECYCLE restore_batch n=",
               "RECYCLE purge_batch n=",
               "ChromeView(title:",
               ".settingsContentFrame()"):
    if needle not in rbv:
        problems.append("RB151-5 recycle: " + needle)
keys = ["recycle.title", "recycle.empty",
        "recycle.meta", "recycle.restore",
        "recycle.purge", "recycle.edit",
        "recycle.confirm", "recycle.select_all",
        "recycle.deselect_all",
        "recycle.purge_batch_title",
        "recycle.purge_batch_msg"]
for c in ("zh-CN", "zh-TW", "en-US", "ja-JP",
          "ko-KR"):
    with open(os.path.join(langdir, c + ".json"),
              encoding="utf-8") as f:
        pack = json.load(f)
    for k in keys:
        if k not in pack:
            problems.append(
                "RB151-5 lang %s missing %s" % (c, k))

# RB151-7
for needle in ('case "recycle_bin_roundtrip"',
               "func recycleBinSteps",
               "non_latest",
               "no_expiry_delete"):
    if needle not in bscen:
        problems.append("RB151-7 scenario: " + needle)

if problems:
    print("RB151 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RB151 OK")
PYEOF
)
if [ "$RB151OUT" = "RB151 OK" ] \
   && [ "$(grep -c 'MomentRecycleBin.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'recyclebin.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentRecycleBin.swift"' "$SH"; then
  ok "RB151-1..7 生命周期单点 + 窗机制零残留 + toast 纯呈现 + 设置入口 + 回收页形态/五语 + 构建接线（69 遍 + recyclebin.o ×2） + 回收全环景"
else
  bad "RB151 回收页机制漂移：$RB151OUT（RB=$(grep -c 'MomentRecycleBin.swift' "$SH") o=$(grep -c 'recyclebin.o' "$SH")）"
fi

echo "[152] 桥腿回根驱动裁定（fix_bridge_return_step4_adjudicate：0.9.79 装机复跑步 4 同签名再红、同窗 SET route 全段无 (root) 行——归属裁定 = 场景驱动量法缺陷为主：关页 route=nil 直写非产品路径；组号沿革：本组在裁定线自编 [143] BR143，与审计线 [143] PD143 撞号，0.9.81 组版改判 [152] BR152，锁值/判据一字不动）"
# BR152 口径：步 4 三轮红的常量因子 = 驱动
# 法 + 桥页本身（两代导航形态下签名不变）。
# 本组锁裁定落码三件：BR152-1 桥面条目
# dismiss 动作在位且绑本页 dismiss() 本人
# （与 ChromeView 返回钮 onBack 同调用、
# 全文件恰一）；BR152-2 桥步回根经桥面条
# 目本体驱动（guard 取桥面 + dismiss 调
# 用）；BR152-3 判据不放宽——回根断言仍
# 以 rootReached 见证判定、actual 仍带三
# 元组，且新增同窗 Diag (root) 行见证断
# 言（return_diag_witness：windowEntries
# 内 SET route ->(root) 恰以步窗为界）；
# BR152-4 桥步内 closeRoute 驱动零残留
# （与 BR126-6 改判同向、本组自带一份）。
# 负对照口径：桥步回根改回 closeRoute →
# BR152-2/4 + BR126-6 恰红；摘桥面
# dismiss 动作 → BR152-1 恰红；摘 Diag
# 见证断言 → BR152-3 恰红。定因全文见
# 报告 fix_bridge_return_step4_adjudicate
# .md（含对 fix_settings_bridge_return_
# step4 proven 驱动等价项的更正账）。
BR152OUT=$(python3 - "$UITEST" "$BSET" <<'PYEOF'
import sys
uit = open(sys.argv[1], encoding="utf-8").read()
bset = open(sys.argv[2], encoding="utf-8").read()
problems = []
# BR152-1 桥面 dismiss 动作（返回钮同体）。
if bset.count('"dismiss": { _ in dismiss() }') != 1:
    problems.append(
        "BR152-1 bridge dismiss action missing "
        "or not singleton")
else:
    bi = bset.find('id: "settings.bridge"')
    di = bset.find('"dismiss": { _ in dismiss() }')
    if bi < 0 or di < bi:
        problems.append(
            "BR152-1 dismiss action not inside "
            "settings.bridge entry")
# 场景段切片（与 BR115/BR126 同法）。
i = uit.find("enum UITestScenarioSettings")
seg = ""
if i < 0:
    problems.append("BR152 settings segment missing")
else:
    j = uit.find("\nenum ", i + 10)
    seg = uit[i:j] if j > 0 else uit[i:]
x = seg.find("static func bridgeStep()")
y = seg.find("static func ensureSettingsRoot", x)
bs = seg[x:y] if x >= 0 and y > x else ""
if not bs:
    problems.append("BR152 bridgeStep missing")
else:
    # BR152-2 回根经桥面本体 dismiss 驱动。
    if "guard let bridge = ctx.surface(" not in bs \
            or '"settings.bridge") else {' not in bs:
        problems.append(
            "BR152-2 bridge surface fetch missing")
    if 'bridge.actions["dismiss"]' not in bs:
        problems.append(
            "BR152-2 dismiss drive missing")
    # BR152-3 判据与见证（不放宽 + Diag 同窗）。
    if "rootReached(ctx)" not in bs \
            or '"bridge_returned_to_root"' not in bs \
            or "witnessText(ctx)" not in bs:
        problems.append(
            "BR152-3 root criterion weakened")
    if '"return_diag_witness"' not in bs \
            or '"SET route ->(root)"' not in bs \
            or "windowEntries()" not in bs:
        problems.append(
            "BR152-3 diag root witness missing")
    # BR152-4 模型直写回根零残留（桥步内）。
    if '"closeRoute"]' in bs:
        problems.append(
            "BR152-4 closeRoute drive residue "
            "in bridgeStep")
if problems:
    print("BR152 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BR152 OK")
PYEOF
)
if [ "$BR152OUT" = "BR152 OK" ]; then
  ok "BR152-1..4 桥面 dismiss 动作在位（返回钮同体、全文件恰一） / 桥步回根经桥面本体驱动 / 判据不放宽（rootReached + 三元组）+ Diag (root) 同窗见证断言 / 桥步 closeRoute 零残留"
else
  bad "BR152 桥腿回根驱动裁定漂移：$BR152OUT"
fi

# ── [153] EO153：媒体空态组合单点（fix_image_empty_state_overlap；组号沿革：本组在空态线自编 [144] EO144，与审计线 [144] PD144 撞号，0.9.81 组版改判 [153] EO153，锁值/判据一字不动）──
# EO153-1 构成单点：MediaEmptyState 全仓恰一、体内 VStack
# （间距 = MediaGeom.gap）图标先于文案、无 ZStack 第二居中通道。
# EO153-2 消费面计数：MomentBlockViews 内调用恰 3（gallery 空瓦 /
# 图文卡图区 / 图文行图半）。
# EO153-3 非同位机制：图文卡图区段内只有组件承载图标 + 文案（旧
# 「图标 overlay 居中 + 文案 ZStack 直子级居中」签名零残留——
# Image(systemName: Icons.camera) 全文件归零、图区段无 Text(editor
# 直子级）；图文行图半段含组件与双态文案键。
# EO153-4 文案口径守恒：edit_add_hint 全两文件恰 4、add_image 恰 3
# （行形态本批补齐后计数，摘任一面文案即红）。
EO153OUT=$(python3 - <<'PYEOF'
import sys
bv = open("MomentBlockViews.swift", encoding="utf-8").read()
iv = open("MomentImageViews.swift", encoding="utf-8").read()
problems = []
if iv.count("struct MediaEmptyState") != 1:
    problems.append("EO153-1 component not singleton")
else:
    seg = iv[iv.find("struct MediaEmptyState"):]
    nxt = seg.find("\nstruct ")
    if nxt >= 0:
        seg = seg[:nxt]
    if "VStack(spacing: MediaGeom.gap)" not in seg:
        problems.append("EO153-1 group stack/token missing")
    if "ZStack" in seg:
        problems.append("EO153-1 second centering channel")
    ii = seg.find("Image(systemName: icon)")
    ti = seg.find("Text(text)")
    if ii < 0 or ti < 0 or ti < ii:
        problems.append("EO153-1 icon/text order broken")
if bv.count("MediaEmptyState(") != 3:
    problems.append(
        "EO153-2 call sites != 3: %d"
        % bv.count("MediaEmptyState("))
gal = bv[bv.find("struct GalleryBlockView"):
         bv.find("struct MusicPillView")]
if gal.count("MediaEmptyState(") != 1:
    problems.append("EO153-2 gallery call site missing")
a0 = bv.find("private var imageArea")
a1 = bv.find(".imageFaceHit(Rectangle())", a0)
area = bv[a0:a1] if a0 >= 0 and a1 > a0 else ""
if "MediaEmptyState(" not in area:
    problems.append("EO153-3 card area not via component")
if "Text(editor" in area or "Image(systemName:" in area:
    problems.append("EO153-3 dual-layer residue in card area")
if bv.count("Image(systemName: Icons.camera)") != 0:
    problems.append("EO153-3 standalone camera image residue")
r0 = bv.find("private func rowImageFace")
r1 = bv.find("private var textLabel", r0)
row = bv[r0:r1] if r0 >= 0 and r1 > r0 else ""
if "MediaEmptyState(" not in row:
    problems.append("EO153-3 row face not via component")
if "media.edit_add_hint" not in row \
        or "media.add_image" not in row:
    problems.append("EO153-3 row state text missing")
both = bv + iv
if both.count('Lang.t("media.edit_add_hint")') != 4:
    problems.append(
        "EO153-4 edit_add_hint count != 4: %d"
        % both.count('Lang.t("media.edit_add_hint")'))
if both.count('Lang.t("media.add_image")') != 3:
    problems.append(
        "EO153-4 add_image count != 3: %d"
        % both.count('Lang.t("media.add_image")'))
if problems:
    print("EO153 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("EO153 OK")
PYEOF
)
if [ "$EO153OUT" = "EO153 OK" ]; then
  ok "EO153-1..4 媒体空态组合单点（MediaEmptyState 恰一、VStack 纵向成组无第二居中通道） / 消费面恰 3（gallery/图文卡/图文行） / 双层独立居中签名零残留、行形态双态文案在位 / 门禁文案计数守恒（4/3）"
else
  bad "EO153 媒体空态构成漂移：$EO153OUT"
fi

echo
echo "[156] 三指提示条（fix_undo_system_ui_feedback：系统三指快捷条的自持等价提示面——三指点按呼出常驻条 + 三指滑步进后同条闪现；组号沿革：本组在提示条线自编 [151] UB151，与步 7 线 [151] UR151 撞号，0.9.81 组版改判 [156] UB156，锁值/判据一字不动）"
# UB156 机制普查：提示面与投递面同点同主——
# 呈现触发（点按呼出/滑后闪现）只在 UndoSwipe-
# Engine 的既有触发点与条本体单点；条恒单实例
# 不叠层（在席刷新 + 世代计时 + 收起单点）；动
# 作单源（撤销/重做只经模型漏斗、编辑动作只经
# 响应链标准动作、条内无第二记账面）；Diag 三
# 行（show/action/hide）与图标单源、五语新键在
# 位。负对照见 fix_undo_system_ui_feedback.md。
UB156OUT=$(python3 - "$DRAG" "$ICONS" <<'PYEOF'
import json, sys
drag = open(sys.argv[1], encoding="utf-8").read()
icons = open(sys.argv[2], encoding="utf-8").read()
problems = []
def seg(text, start, end=None):
    i = text.find(start)
    if i < 0: return ""
    if end is None: return text[i:]
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
bar = seg(drag, "final class UndoGestureBar")
eng = seg(drag, "final class UndoSwipeEngine",
          "/// 行级注册锚点")
fired = seg(drag, "@objc private func fired(",
            "/// 步进后提示闪现")
# UB156-1 提示条单点 + 三指点按识别器（条段内
# 三指点按恰一；引擎段三指计数恒 2 不受扰）。
if drag.count("final class UndoGestureBar") != 1:
    problems.append("UB156-1 bar class count drift")
if bar.count("numberOfTouchesRequired = 3") != 1 \
        or bar.count("sv.addGestureRecognizer(t)") != 1:
    problems.append("UB156-1 tap recognizer drift")
if eng.count("numberOfTouchesRequired = 3") != 2:
    problems.append("UB156-1 engine recognizers disturbed")
# UB156-2 呈现触发与漏斗步进同点（fired 两向
# 步进后各恰一闪现调用、闪现漏斗与点按呼出在位）。
if fired.count("promptFlash(source: .flashUndo") != 1 \
        or fired.count("promptFlash(source: .flashRedo") != 1:
    problems.append("UB156-2 flash calls drift")
if ".flash(source: source, editor: ed)" not in drag \
        or "present(source: .tap, sticky: true)" not in bar:
    problems.append("UB156-2 present entries missing")
# UB156-3 单实例不叠层（在席刷新分支 + 世代计
# 时守卫 + 收起单点）。
if bar.count("private var barView") != 1 \
        or "if barView != nil" not in bar \
        or "refreshButtons()" not in bar:
    problems.append("UB156-3 single-instance drift")
if "generation += 1" not in bar \
        or "self.generation == gen" not in bar \
        or bar.count("private func dismiss(reason:") != 1:
    problems.append("UB156-3 dismiss machinery drift")
# UB156-4 动作单源（撤销/重做各恰一漏斗调用、
# 编辑动作经响应链投递、条内无第二记账面）。
if bar.count("editor?.undo()") != 1 \
        or bar.count("editor?.redo()") != 1:
    problems.append("UB156-4 funnel calls drift")
if "sendAction(" not in bar \
        or "canPerformAction(" not in bar:
    problems.append("UB156-4 responder dispatch missing")
for forbidden in ("performUndo(", "performRedo(",
                  "registerUndo", "noteTextWillChange"):
    if forbidden in bar:
        problems.append("UB156-4 second ledger: "
                        + forbidden)
# UB156-5 Diag 三行各恰一 + 图标单源三值 + 锚
# 点同点绑定（bar(for:) 调用恰二：闪现 + 锚点；
# bind 同点恰二：引擎 + 提示条）。
for line in ("EDIT gesture bar show src=",
             "EDIT gesture bar action ",
             "EDIT gesture bar hide reason="):
    if drag.count(line) != 1:
        problems.append("UB156-5 diag line drift: "
                        + line)
for ic in ('static let scissors = "scissors"',
           'static let docOnDoc = "doc.on.doc"',
           'static let docOnClipboard = '
           '"doc.on.clipboard"'):
    if ic not in icons:
        problems.append("UB156-5 icon missing: " + ic)
if drag.count("UndoGestureBar.bar(for: sv)") != 2 \
        or drag.count(
            ".bind(editor: anchor.editor)") != 2:
    problems.append("UB156-5 wiring count drift")
# UB156-6 五语新键（edit.cut/copy/paste 五包齐
# 平在位——条按钮无障碍标签的单源）。
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    try:
        pack = json.load(open(
            "../../web/lang/" + code + ".json",
            encoding="utf-8"))
    except Exception:
        problems.append("UB156-6 lang unreadable: "
                        + code)
        continue
    for k in ("edit.cut", "edit.copy", "edit.paste"):
        if k not in pack:
            problems.append("UB156-6 lang key missing: "
                            + code + " " + k)
if problems:
    print("UB156 FAIL: " + "; ".join(problems))
else:
    print("UB156 OK")
PYEOF
)
if [ "$UB156OUT" = "UB156 OK" ]; then
  ok "UB156-1..6 提示条单点/同点触发/单实例不叠层/动作单源/Diag 三行/五语新键"
else
  bad "UB156 三指提示条机制漂移：$UB156OUT"
fi

echo "[157] 头像长按没反应根治（fix_avatar_longpress_dead：SwiftUI 长按载体真机未触发整组退役、收编 DragPressEngine 同源 UIKit 单识别器 + 全程打点 + 头像门禁全链桥景；组号沿革：本组在头像线自编 [150] AP150，与孤儿线 [150] OG150、步 7 线 [150] US150 三撞，0.9.81 组版改判 [157] AP157，锁值/判据一字不动）"
# AP157-1 识别文件在位与构成：单识别器持
# 有者 + 注册锚点 + 双框架导入。
if [ -f "$APRESS" ] \
   && has 'final class AvatarPressRecognizer' "$APRESS" \
   && has 'UILongPressGestureRecognizer' "$APRESS" \
   && has 'struct AvatarPressAnchor' "$APRESS" \
   && has 'import SwiftUI' "$APRESS" \
   && has 'import UIKit' "$APRESS"; then
  ok "AP157-1 头像长按识别文件在位（AvatarPressRecognizer + AvatarPressAnchor）"
else
  bad "AP157-1 头像长按识别文件缺件"
fi
# AP157-2 参数同源：0.48/10 与 DragPress-
# Engine 逐值同（跨文件对读，不许单方漂移）。
if has 'lp.minimumPressDuration = 0.48' "$APRESS" \
   && has 'lp.allowableMovement = 10' "$APRESS" \
   && has 'lp.minimumPressDuration = 0.48' "$DRAG" \
   && has 'lp.allowableMovement = 10' "$DRAG"; then
  ok "AP157-2 长按参数同源（0.48s/10pt 与 DragPressEngine 逐值同）"
else
  bad "AP157-2 长按参数漂移（APRESS/DRAG 对读不一致）"
fi
# AP157-3 仲裁姿态与命中过滤：并行全放开
# （两 delegate 方法同式）、不取消触摸、
# 头像帧过滤认领。
if [ "$(grep -c 'gr === recognizer' "$APRESS")" -eq 2 ] \
   && has 'return gr === recognizer' "$APRESS" \
   && has 'lp.cancelsTouchesInView = false' "$APRESS" \
   && has 'frame.contains(pt)' "$APRESS" \
   && has 'shouldRecognizeSimultaneouslyWith' "$APRESS"; then
  ok "AP157-3 仲裁姿态全放开 + 帧过滤认领 + 点按不取消"
else
  bad "AP157-3 识别器姿态/过滤漂移（simul=$(grep -c 'gr === recognizer' "$APRESS"))"
fi
# AP157-4 全程打点：认领/状态/装载/超时四
# 行齐（[139] 零打点盲区根治的锁）。
if has 'EDIT avatar press target' "$APRESS" \
   && has 'EDIT avatar press state=' "$APRESS" \
   && has 'EDIT avatar press attached' "$APRESS" \
   && has 'EDIT avatar press attach timeout' "$APRESS"; then
  ok "AP157-4 长按全程打点（target/state/attached/timeout 四行）"
else
  bad "AP157-4 长按打点缺行"
fi
# AP157-5 接线与旧载体零残留：锚点挂钮 +
# 两单点（长按投递/点按分流）同体复用；
# SwiftUI 长按调用形全文件归零。
if has 'AvatarPressAnchor {' "$EVIEW" \
   && [ "$(grep -c 'avatarLongPressFired()' "$EVIEW")" -ge 3 ] \
   && [ "$(grep -c 'avatarTapAction()' "$EVIEW")" -ge 3 ] \
   && [ "$(grep -c 'onLongPressGesture(' "$EVIEW")" -eq 0 ]; then
  ok "AP157-5 头像钮接线（锚点 + 两单点同体）+ SwiftUI 长按载体零残留"
else
  bad "AP157-5 接线漂移（fired=$(grep -c 'avatarLongPressFired()' "$EVIEW") tap=$(grep -c 'avatarTapAction()' "$EVIEW") swiftuiLP=$(grep -c 'onLongPressGesture(' "$EVIEW"))"
fi
# AP157-6 构建接线：新文件 69 遍 +
# avatarpress.o 两处 + primary 在位。
if [ "$(grep -c 'MomentAvatarPress.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'avatarpress.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentAvatarPress.swift"' "$SH"; then
  ok "AP157-6 头像长按文件构建接线（69 遍 + avatarpress.o ×2 + primary 在位）"
else
  bad "AP157-6 构建接线漂移（AP=$(grep -c 'MomentAvatarPress.swift' "$SH") o=$(grep -c 'avatarpress.o' "$SH"))"
fi
# AP157-7 门禁全链桥景在位：目录 def + 景
# 体 + 头像注册面 + 核心断言名。
if has 'name: "avatar_longpress_gate"' "$UITEST" \
   && has 'enum UITestScenarioAvatarGate' "$UITEST" \
   && has '"picker_presented"' "$UITEST" \
   && has '"gated_again"' "$UITEST" \
   && has 'id: "editor.avatar"' "$EVIEW"; then
  ok "AP157-7 头像门禁全链景在位（avatar_longpress_gate + editor.avatar 面）"
else
  bad "AP157-7 门禁全链景缺件"
fi

echo "[159] 单删闪退 0.9.81 复发根治（fix_delete_crash_0981：呈现段重构——toast 呈现延拍分周期 + 动画作用域收口 + 三段耐久打点；home_row_delete_sync 景量法修法；定界与装机判读见 docs/reports/fix_delete_crash_0981.md；组号沿革：本组在线内自编 [158] DC158，与重做落点线 [158] RC158 撞号，0.9.82 组版改判 [159] DC159，锁值/判据一字不动）"
# DC159-1 toast 呈现延拍：presentUndoToast
# 段内真呈现（undoToastId 赋值）只出现在
# DispatchQueue.main.async 的待呈现闭包内、
# 且呈现轮次 token 守卫在位；同步直置归零
# （段内 undoToastId = id 只许在闭包内一
# 处——以「async(execute: work) 在位 + 段内
# DispatchWorkItem 计数与 token 引用」锁形
# 态，负对照回植同步形态恰红，见报告）。
DC159SEG=$(python3 - "$LIBRARY" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
i = src.find("func presentUndoToast")
j = src.find("func dismissUndoToast", i)
seg = src[i:j] if i >= 0 and j > i else ""
problems = []
if not seg:
    problems.append("segment missing")
else:
    if "DispatchQueue.main.async(execute: work)" not in seg:
        problems.append("no deferred present dispatch")
    if "undoToastPresentToken == token" not in seg:
        problems.append("no present token guard")
    if seg.count("self.undoToastId = id") != 1:
        problems.append("present assignment != 1")
    k = seg.find("self.undoToastId = id")
    a = seg.find("DispatchQueue.main.async(execute: work)")
    if k < 0 or a < 0:
        problems.append("present/dispatch anchor missing")
print("DC159SEG OK" if not problems else
      "DC159SEG FAIL: " + "; ".join(problems))
PYEOF
)
if [ "$DC159SEG" = "DC159SEG OK" ]; then
  ok "DC159-1 toast 呈现延拍（待呈现调度 + 轮次守卫 + 置位恰一在调度面内）"
else
  bad "DC159-1 呈现延拍漂移：$DC159SEG"
fi
# DC159-2 收起全清：dismissUndoToast 同步
# 取消待呈现 + 递增轮次 + 收已呈现（待呈现
# 期收起则 toast 永不出现）。
if awk '/func dismissUndoToast/,/^    }/' "$LIBRARY" | grep -q 'undoToastPresentWork?.cancel()' \
   && awk '/func dismissUndoToast/,/^    }/' "$LIBRARY" | grep -q 'undoToastPresentToken += 1'; then
  ok "DC159-2 toast 收起全清（取消待呈现 + 轮次递增 + 收已呈现）"
else
  bad "DC159-2 收起面漂移"
fi
# DC159-3 动画作用域收口：.animation(value:
# undoToastId) 全文恰一（toast 子树在位）+
# 根 ZStack 尾旧挂点零残留（旧挂点紧跟
# .onDisappear 之后——其后 3 行内无
# .animation；其余 .animation 属其他子视
# 图、不在本判据面）。
if [ "$(grep -c 'value: library.undoToastId ?? ""' "$HOMEF")" = 1 ] \
   && has 'toast 动画作用域（fix_delete_' "$HOMEF" \
   && ! awk '/onDisappear { clearRowRegistry\(\) }/{f=3; next} f>0 {print; f--}' "$HOMEF" | grep -q '\.animation'; then
  ok "DC159-3 toast 动画作用域收口（动画值恰一且在 toast 子树、List 不再被捕获）"
else
  bad "DC159-3 动画作用域漂移"
fi
# DC159-4 呈现段三段耐久打点在位：P1 派生
# 段行（Home listRows 签名变化点）+ P2 对
# 账行升耐久（rows sync 同点 flushNow）+
# P3 呈现执行点行（Library present 闭包
# 内、DC120-2 第五落点同点）。
if has 'APP home rows derived n=' "$HOMEF" \
   && awk '/func syncRowRegistry/,/private func clearRowRegistry/' "$HOMEF" | grep -q 'DiagLog.shared.flushNow()' \
   && has 'APP home toast present id=' "$LIBRARY"; then
  ok "DC159-4 呈现段三段耐久打点（派生 P1 / 对账 P2 / 呈现 P3）"
else
  bad "DC159-4 呈现打点缺段"
fi
# DC159-5 景量法修法：home_row_delete_sync
# 基线待删全集快照 + 步 3 定向恢复核心直
# 调 + 全集对账判据；latest 派生驱动
# （undoDeletion 直调 / pendingDeletionId
# 集空判据）在本景体内零残留。
if has 'hrdPending0' "$UITEST" \
   && has 'restorePendingDeletion(' "$UITEST" \
   && awk '/enum UITestScenarioHomeRowDelete/,/enum UITestScenarioImagePage/' "$UITEST" | grep -q 'pending = baseline set' \
   && ! awk '/enum UITestScenarioHomeRowDelete/,/enum UITestScenarioImagePage/' "$UITEST" | grep -q 'actions\["undoDelete"\]'; then
  ok "DC159-5 单删景量法修法（基线全集 + 定向恢复 + 全集对账）"
else
  bad "DC159-5 景量法漂移"
fi

echo
echo "[158] 重做落点真实路径根治（fix_redo_caret_real_path：0.9.81 真机复报——组字提交不经馈入面、存储 selAfter 只是组字会话开头的单字符碎片（loc 0 + count 1 = @1），整行重做仍落第一字右；重构 = 步进时刻以载荷前后态的单单元文本差分派生重做落点，取值次序 派生→记录→抓取，存储记录降兜底；断言组 RC158）"
# RC158-1 表驱动（核心独立编译实跑）：真实馈
# 入两形态（碎片馈入 + 组字静默提交 / 零馈入
# op 条目 + 无抓取）装派生器后 redo 落点恒为
# 文末、往返不漂；场景形态与 [155] 等价诸形态
# （单键/选区替换/删除爆发）落点逐值不变；派
# 生不可得面回落旧次序（无记录无抓取恒 nil）；
# 负对照（无派生器）旧签名 @1 同表在锁。
RC158D=$(mktemp -d)
cat > "$RC158D/main.swift" <<'RCEOF'
import Foundation

// 修复验证 harness：与复现 harness 同形态，核心装
// selDeriver（String 载荷下派生器 = undoDerivedSels
// 的 after 面，与 EditorModel.deriveAfterSel 的单
// 单元规则同构）。断言：真实形态落点恒为文末、场
// 景形态与 [155] 记录值逐值不变、无派生器时旧签名
// 复现（负对照）。

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func sel(_ loc: Int, _ len: Int = 0) -> UndoSel {
    UndoSel(blockId: "A", location: loc, length: len)
}
func fmt(_ s: UndoSel?) -> String {
    guard let s else { return "nil" }
    return "@\(s.location)+\(s.length)"
}
let line = "重做落点测试甲乙丙" // 9 字
let derive: (String, String) -> UndoSel? = { b, a in
    undoDerivedSels(blockId: "A", before: b, after: a)?.after
}

// ── C′ 碎片馈入 + 组字静默提交（装派生器）：存储
// selAfter 仍是 1（记录面不改），步进派生覆盖之。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    _ = h.noteTextWillChange(
        entry: { ("", "") },
        sel: sel(0), selAfter: sel(1), now: 0)
    check(h.undoStack.last?.selAfter == sel(1),
          "frag_stored_selafter_unchanged")
    let u = h.performUndo(currentPayload: line,
                          currentKey: line,
                          currentSel: nil)
    check(u?.sel == sel(0), "frag_undo_landing_record")
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(9), "frag_redo_landing_derived_end")
    // 往返稳定：再 undo/redo 落点不漂。
    let u2 = h.performUndo(currentPayload: line,
                           currentKey: line,
                           currentSel: nil)
    check(u2?.sel == sel(0), "frag_roundtrip_undo")
    let r2 = h.performRedo(currentPayload: "",
                           currentKey: "", currentSel: nil)
    check(r2?.sel == sel(9), "frag_roundtrip_redo")
}

// ── B′ 组字零馈入 + op 条目（装派生器）：无记录、
// 无抓取，派生仍给文末（情境依赖退役）。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    _ = h.recordOpBoundary(payload: "", key: "",
                           sel: sel(0))
    _ = h.performUndo(currentPayload: line,
                      currentKey: line, currentSel: nil)
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(9), "silent_redo_landing_derived_end")
}

// ── A′ 场景形态（装派生器）：整段馈入，派生值与
// 记录值同为文末、行为不变。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    _ = h.noteTextWillChange(
        entry: { ("", "") },
        sel: sel(0), selAfter: sel(9), now: 0)
    _ = h.performUndo(currentPayload: line,
                      currentKey: line, currentSel: nil)
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(9), "scenario_redo_landing_same")
}

// ── 等价性：忠实馈入的 [155] 诸形态装派生器后落
// 点逐值不变（单键/选区替换/删除爆发）。
do {
    // 单键（步 7 形态）：前态 6 字、键入 1 字。
    var h = UndoHistoryCore<String>()
    h.selDeriver = derive
    let b6 = "自检段落甲己", a7 = "自检段落甲己庚"
    _ = h.noteTextWillChange(
        entry: { (b6, b6) },
        sel: sel(6), selAfter: sel(7), now: 0)
    let u = h.performUndo(currentPayload: a7,
                          currentKey: a7, currentSel: nil)
    check(u?.sel == sel(6), "equiv_single_undo_sel")
    let r = h.performRedo(currentPayload: b6,
                          currentKey: b6, currentSel: nil)
    check(r?.sel == sel(7), "equiv_single_redo_sel")
    // 选区替换（步 5 形态）：前态选 (1,2) 替换为
    // 1 字——undo 落点仍走记录 sel（派生不介入
    // before 方向），redo 落派生 = 替换后光标。
    var h2 = UndoHistoryCore<String>()
    h2.selDeriver = derive
    let sb = "甲乙丙丁", sa = "甲戊丁"
    _ = h2.noteTextWillChange(
        entry: { (sb, sb) },
        sel: sel(1, 2), selAfter: sel(2), now: 0,
        breaksBurst: true)
    let u2 = h2.performUndo(currentPayload: sa,
                            currentKey: sa,
                            currentSel: nil)
    check(u2?.sel == sel(1, 2), "equiv_replace_undo_sel")
    let r2 = h2.performRedo(currentPayload: sb,
                            currentKey: sb,
                            currentSel: nil)
    check(r2?.sel == sel(2), "equiv_replace_redo_sel")
    // 删除爆发：末三字连删（600ms 内），redo 落
    // 删除后光标（派生 = 记录刷新值）。
    var h3 = UndoHistoryCore<String>()
    h3.selDeriver = derive
    let db = "甲乙丙丁戊"
    _ = h3.noteTextWillChange(
        entry: { (db, db) },
        sel: sel(4, 1), selAfter: sel(4), now: 0)
    _ = h3.noteTextWillChange(
        entry: { ("x", "x") },
        sel: sel(3, 1), selAfter: sel(3), now: 0.2)
    _ = h3.noteTextWillChange(
        entry: { ("x", "x") },
        sel: sel(2, 1), selAfter: sel(2), now: 0.4)
    _ = h3.performUndo(currentPayload: "甲乙",
                       currentKey: "甲乙",
                       currentSel: nil)
    let r3 = h3.performRedo(currentPayload: db,
                            currentKey: db,
                            currentSel: nil)
    check(r3?.sel == sel(2), "equiv_delburst_redo_sel")
}

// ── 派生不可得面：结构变更（载荷差分非单单元文
// 本——harness 以 deriver 返 nil 模拟）→ 回落记
// 录/抓取次序，旧行为不回退、无记录无抓取恒 nil。
do {
    var h = UndoHistoryCore<String>()
    h.selDeriver = { _, _ in nil }
    _ = h.recordOpBoundary(payload: "S0", key: "S0",
                           sel: sel(2))
    _ = h.performUndo(currentPayload: "S1",
                      currentKey: "S1", currentSel: nil)
    let r = h.performRedo(currentPayload: "S0",
                          currentKey: "S0",
                          currentSel: nil)
    check(r?.sel == nil, "underivable_redo_sel_nil")
    // 纯函数面：两态相等 → nil。
    check(undoDerivedSels(blockId: "A", before: "甲乙",
                          after: "甲乙") == nil,
          "derive_equal_texts_nil")
    // 纯函数 before 面 = 被替换范围（与馈入 sel
    // 同值口径）：中段替换 (1,2)→1 字。
    let d = undoDerivedSels(blockId: "A",
                            before: "甲乙丙丁",
                            after: "甲戊丁")
    check(d?.before == sel(1, 2), "derive_before_range")
    check(d?.after == sel(2), "derive_after_caret")
}

// ── 负对照：同 C 形态、无派生器 → 旧签名 @1 复现
// （证明治效来自派生面、非记录面改动）。
do {
    var h = UndoHistoryCore<String>()
    _ = h.noteTextWillChange(
        entry: { ("", "") },
        sel: sel(0), selAfter: sel(1), now: 0)
    _ = h.performUndo(currentPayload: line,
                      currentKey: line, currentSel: nil)
    let r = h.performRedo(currentPayload: "",
                          currentKey: "", currentSel: nil)
    check(r?.sel == sel(1), "negctl_no_deriver_old_signature")
}

if failures == 0 { print("REDO_CARET_PASS") }
else { print("REDO_CARET_FAIL \(failures)") }
RCEOF
SWIFTC158=""
for c158 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c158" ] && [ -x "$c158" ]; then
    SWIFTC158="$c158"; break
  fi
done
if [ -n "$SWIFTC158" ] \
   && "$SWIFTC158" -O -o "$RC158D/rc_test" \
        "$UNDO" "$RC158D/main.swift" 2>"$RC158D/err.log" \
   && [ "$("$RC158D/rc_test" 2>/dev/null)" = "REDO_CARET_PASS" ]; then
  ok "RC158-1 派生落点表驱动全过（碎片馈入/静默提交恒文末 + 等价诸形态不变 + 不可派生回落 + 无派生器负对照 @1）"
else
  bad "RC158-1 派生落点表驱动失败（swiftc=$SWIFTC158）"
  sed 's/^/    RC158-1: /' "$RC158D/err.log" | head -5
  "$RC158D/rc_test" 2>/dev/null | sed 's/^/    RC158-1: /' | head -5
fi
rm -rf "$RC158D"
# RC158-2 核心形态：派生注入面在位 + performUndo
# 以（被弹载荷, 当前载荷）调派生 + derive 事件
# 留痕 + 次序字面（派生在记录之前）。
RC158PU=$(awk '/mutating func performUndo/,/mutating func performRedo/' "$UNDO")
if grep -q 'var selDeriver:' "$UNDO" \
   && echo "$RC158PU" | grep -q 'selDeriver?(target.payload' \
   && echo "$RC158PU" | grep -q 'derive side=undo' \
   && echo "$RC158PU" | grep -q 'sel: derivedAfter'; then
  ok "RC158-2 核心派生面（selDeriver 注入 + 步进差分调用 + derive 留痕 + 派生优先次序）"
else
  bad "RC158-2 核心派生面漂移"
fi
# RC158-3 模型接线：init 装派生器 + deriveAfterSel
# 三重守卫（标题相等 / 单元 id 集相等 / 恰一单
# 元文本异）+ 载荷文本表提取面在位。
if grep -q 'history.selDeriver = {' MomentEditorModel.swift \
   && grep -q 'private static func deriveAfterSel' MomentEditorModel.swift \
   && grep -q 'Set(b.keys) == Set(a.keys)' MomentEditorModel.swift \
   && grep -q 'if hit != nil { return nil }' MomentEditorModel.swift \
   && grep -q 'private static func payloadTextUnits' MomentEditorModel.swift; then
  ok "RC158-3 模型派生接线（init 注入 + 单单元差分守卫 + 载荷文本表）"
else
  bad "RC158-3 模型派生接线漂移"
fi
# RC158-4 Diag 证据面：文本馈入全结果行（块/
# 结果/sel/after 同格）+ 旧 push 行保留（UR137-2
# 两面计数不动）。
if grep -q 'EDIT undo feed text block=' MomentEditorModel.swift \
   && grep -q 'after=@' MomentEditorModel.swift \
   && [ "$(grep -c '"EDIT undo feed push depth="' MomentEditorModel.swift)" = 2 ]; then
  ok "RC158-4 馈入全结果 Diag 行（feed text 同格落 sel/after + push 两面保留）"
else
  bad "RC158-4 馈入 Diag 证据面漂移"
fi
echo "[160] 回收页多选模式（feat_recycle_multiselect：行内钮/清空面退役、页头三态单点派生、批量恢复/定删经共享核心与单漏斗、底部悬浮胶囊钮文本成形；用户 2026-11-30 规格；组号沿革：本组在本线自编 [158] RM158，0.9.83 组版按合流序顺延改判 [160] RM160（[158] RC158 / [159] DC159 已在位），锁值/判据一字不动）"
# RM160-1 页头状态机单点：headerState 派
#   生恰一（模式 + 全选态），左槽/右槽/
#   动作钮呈现三消费面只读此派生。
# RM160-2 卡片按钮零残留：行内钮的形态件
#   （CardPressStyle/单篇确认态/单篇 Diag
#   行）在回收页文件计数为 0；行改点按勾
#   选形态（onTapGesture + 勾选圈图标）。
# RM160-3 清空面零残留：清空三键 + 单篇
#   确认两键 + purge_all Diag + 清空确认
#   态在全部 app 源码计数为 0、五语包同
#   步摘除（僵尸键反向扫描 [9] 同守）。
# RM160-4 批量路径：批量恢复经呈现序选集
#   + 恢复核心调用点恰一；批量定删在确认
#   面内经定删漏斗 + 批量消息键 + 计数
#   Diag 行。
# RM160-5 ChromeView 槽位单点：双槽可选参
#   数在 ChromeView 定义在位（默认 nil、
#   既有页面行为不变）；回收页双槽接线 +
#   编辑/确认图标 + 全选/取消全选键 + 空
#   集右槽隐藏守在位。
# RM160-6 Diag 多选全集：进/出多选、全选
#   /取消全选四行齐（批量两行由 RB151-5
#   同守）。
# RM160-7 悬浮胶囊成形：actionCapsule 段
#   内内距成形（横 18 / 纵 12）+ glassControl
#   pill + disabled 置灰在位，段内无写死
#   宽高 frame。
RM160OUT=$(python3 - "$RBV" "$SETVIEWS" \
    "$LANGDIR" <<'PYEOF'
import glob, json, os, sys
rbv = open(sys.argv[1], encoding="utf-8").read()
sv = open(sys.argv[2], encoding="utf-8").read()
langdir = sys.argv[3]
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

# RM160-1
if rbv.count("private var headerState: "
             "HeaderState") != 1:
    problems.append(
        "RM160-1 headerState derivation != 1")
for needle in ("case selecting(allSelected: Bool)",
               "guard case .selecting(let all) "
               "= headerState",
               "switch headerState",
               "if case .selecting = headerState"):
    if needle not in rbv:
        problems.append(
            "RM160-1 state consumer: " + needle)

# RM160-2
for token in ("CardPressStyle", "confirmPurgeId",
              "RECYCLE restore id=",
              "RECYCLE purge id="):
    if token in rbv:
        problems.append(
            "RM160-2 row-button residue: " + token)
row = seg(rbv, "private func recycleRow")
if not row:
    problems.append("RM160-2 recycleRow missing")
else:
    if "Button" in row:
        problems.append(
            "RM160-2 row still carries buttons")
    if "onTapGesture" not in row \
            or "Icons.checkmarkCircleFill" \
            not in row:
        problems.append(
            "RM160-2 row select form missing")

# RM160-3
appdir = os.path.dirname(os.path.abspath(
    sys.argv[1]))
allsrc = ""
for p in glob.glob(os.path.join(appdir,
                                "*.swift")):
    with open(p, encoding="utf-8") as f:
        allsrc += f.read()
for token in ("recycle.empty_all",
              "recycle.empty_title",
              "recycle.empty_msg",
              "recycle.purge_title",
              "recycle.purge_msg",
              "RECYCLE purge_all",
              "confirmEmptyAll"):
    if token in allsrc:
        problems.append(
            "RM160-3 cleared-surface residue: "
            + token)
deadkeys = ("recycle.empty_all",
            "recycle.empty_title",
            "recycle.empty_msg",
            "recycle.purge_title",
            "recycle.purge_msg")
for c in ("zh-CN", "zh-TW", "en-US", "ja-JP",
          "ko-KR"):
    with open(os.path.join(langdir, c + ".json"),
              encoding="utf-8") as f:
        pack = json.load(f)
    for k in deadkeys:
        if k in pack:
            problems.append(
                "RM160-3 cleared key residue "
                "%s %s" % (c, k))

# RM160-4
fa = seg(rbv, "private var floatingActions")
if "selectedInOrder" not in fa \
        or "RECYCLE restore_batch n=" not in fa:
    problems.append(
        "RM160-4 batch restore path missing")
cs = seg(rbv, "private var confirmSheet")
if "commitPendingDeletion" not in cs \
        or "RECYCLE purge_batch n=" not in cs \
        or "recycle.purge_batch_msg" not in cs:
    problems.append(
        "RM160-4 batch purge path missing")
if rbv.count("restorePendingDeletion(id:") != 1:
    problems.append(
        "RM160-4 restore core call sites != 1")

# RM160-5
for needle in ("var leadingOverride: "
               "AnyView? = nil",
               "var trailing: AnyView? = nil"):
    if needle not in sv:
        problems.append(
            "RM160-5 chrome slot: " + needle)
for needle in ("leadingOverride: headerLeading",
               "trailing: headerTrailing",
               "Icons.pencil", "Icons.checkmark",
               "recycle.select_all",
               "recycle.deselect_all",
               "guard !entries.isEmpty else "
               "{ return nil }"):
    if needle not in rbv:
        problems.append(
            "RM160-5 recycle header: " + needle)

# RM160-6
for needle in ("RECYCLE select_begin n=",
               "RECYCLE select_end",
               "RECYCLE select_all n=",
               "RECYCLE select_none"):
    if needle not in rbv:
        problems.append("RM160-6 diag: " + needle)

# RM160-7
ac = seg(rbv, "private func actionCapsule")
if not ac:
    problems.append("RM160-7 actionCapsule missing")
else:
    for needle in (".padding(.horizontal, 18)",
                   ".padding(.vertical, 12)",
                   "glassControl(radius: "
                   "Radius.pill)",
                   ".disabled(!enabled)"):
        if needle not in ac:
            problems.append(
                "RM160-7 capsule form: " + needle)
    if ".frame(width:" in ac \
            or ".frame(height:" in ac:
        problems.append(
            "RM160-7 capsule fixed-size residue")

if problems:
    print("RM160 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RM160 OK")
PYEOF
)
if [ "$RM160OUT" = "RM160 OK" ]; then
  ok "RM160-1..7 页头三态单点 + 卡片钮零残留 + 清空面零残留 + 批量经恢复核心/定删漏斗 + ChromeView 双槽 + Diag 多选全集 + 悬浮胶囊文本成形"
else
  bad "RM160 回收页多选漂移：$RM160OUT"
fi

echo "[161] 设置步 4 见证产线改判（fix_settings_step4_witness：0.9.82 装机步 4 dismiss 真回根而 return_diag_witness 红——SET route 产线原挂根面 .onChange 视图生命周期消费者、快速连续导航下 →nil 迁移不被采样成行；产线迁模型层单点 SettingsNav.route didSet 写时落行，判据/读面一字未动；BR126-4 同步改判见该块头注；定因全文见 docs/reports/fix_settings_step4_witness.md；组号沿革：本组在线内自编 [160] SW160，0.9.83 组版按合流序顺延改判 [161] SW161，锁值/判据一字不动）"
# SW161-1 全树单产线：SET route 行的产
# 生字面全 app 恰一处且在设置文件（防双
# 产线同迁移双行、防产线再漂移回视图
# 层）。
SW161PROD=$(grep -l '"SET route ->"' ./*.swift 2>/dev/null)
if [ "$SW161PROD" = "./MomentSettings.swift" ] \
   && [ "$(grep -c '"SET route ->"' MomentSettings.swift)" = 1 ]; then
  ok "SW161-1 SET route 全树单产线（仅 MomentSettings.swift 恰一处）"
else
  bad "SW161-1 SET route 产线单点漂移（files=$SW161PROD count=$(grep -c '"SET route ->"' MomentSettings.swift))"
fi
# SW161-2 写时产线形态：didSet 内 id 变
# 化守卫 + (root) 映射——同值写不落行
# （序列恒为真迁移序）、回根记 (root)。
SW161NAV=$(awk '/final class SettingsNav/,/^    }/' MomentSettings.swift)
if echo "$SW161NAV" | grep -q 'didSet' \
   && echo "$SW161NAV" | grep -q 'guard oldId != newId' \
   && echo "$SW161NAV" | grep -q '"(root)"'; then
  ok "SW161-2 产线写时形态（didSet + id 变化守卫 + (root) 映射）"
else
  bad "SW161-2 产线写时形态漂移"
fi
# SW161-3 见证判据与读面原样：桥步
# return_diag_witness 仍以全等匹配判
# 逐步窗、windowEntries 仍读内存环
# （ts ≥ stepStart）——本线只迁产线、
# 判据不放宽、读面不换。
SW161BS=$(awk '/static func bridgeStep\(\)/,/static func ensureSettingsRoot/' MomentBridgeUITest.swift)
if echo "$SW161BS" | grep -q 'return_diag_witness' \
   && echo "$SW161BS" | grep -q '== "SET route ->(root)"' \
   && grep -q 'DiagLog.shared.today.filter' MomentBridgeUITest.swift; then
  ok "SW161-3 见证判据原样（全等匹配 + 逐步窗 + 内存环读面未动）"
else
  bad "SW161-3 见证判据/读面漂移"
fi
echo "[162] QQ 音乐封面糊根治（fix_qq_music_cover_blur：原生卡封面读侧向 Web proxy_img 的 QQ 分支对齐——CardCoverURL.upgradeQQ 纯核心逐位扫描 T002R\d+x\d+ → T002R800x800、LinkCardView.cover 单点接入，mzstatic 分支不动；组号沿革：本组在线内自编 [161] QC161，0.9.83 组版按合流序顺延改判 [162] QC162（[160] 归回收页多选线 RM160），锁值/判据不动；置位沿革：本组须置于旧 [116] 汇总门之前的组区——门后在本地环境红下不可达（RC158 同坑先例））"
# QC162-1 行为表驱动：MomentImageLoad.swift 与
# 内嵌断言体一起以宿主 swiftc 编译运行——
# Worker 活探实形（300x300 + 专辑 ID 保全）、
# 各尺寸段升 800、已 800 幂等、查询串保全、
# 无扩展名、0x0 退化形（与 Web 逐位扫描同
# 果）恰改写；T001R/无数字/缺 x/缺二段数字/
# 异主机/网易云/Spotify/空串恰原样。任一不
# 符即红（目标尺寸回植 300 时改写六例恰红、
# 已实测）。
QC162D=$(mktemp -d)
cat > "$QC162D/main.swift" <<'QQEOF'
import Foundation
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let cases: [(String, String)] = [
    ("https://y.gtimg.cn/music/photo_new/T002R300x300M000000MkMni19ClKG.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000000MkMni19ClKG.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R150x150M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R500x500M000abc.jpg?x=1",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg?x=1"),
    ("https://y.gtimg.cn/music/photo_new/T002R300x300M000abc",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc"),
    ("https://y.gtimg.cn/music/photo_new/T002R0x0M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R800x800M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T001R300x300M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T001R300x300M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002RM000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002RM000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R300M000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R300M000abc.jpg"),
    ("https://y.gtimg.cn/music/photo_new/T002R300xM000abc.jpg",
     "https://y.gtimg.cn/music/photo_new/T002R300xM000abc.jpg"),
    ("https://example.com/music/photo_new/T002R300x300M000abc.jpg",
     "https://example.com/music/photo_new/T002R300x300M000abc.jpg"),
    ("https://p2.music.126.net/HXfXIIBCk5w96MiY1Wdsqw==/109951171836610847.jpg",
     "https://p2.music.126.net/HXfXIIBCk5w96MiY1Wdsqw==/109951171836610847.jpg"),
    ("https://i.scdn.co/image/ab67616d0000b273baf89eb11ec7c657805d2da0",
     "https://i.scdn.co/image/ab67616d0000b273baf89eb11ec7c657805d2da0"),
    ("", ""),
]
for (idx, c) in cases.enumerated() {
    check(CardCoverURL.upgradeQQ(c.0) == c.1,
          "case \(idx)")
}
if failures == 0 {
    print("QQ_COVER_PASS")
} else {
    print("QQ_COVER_FAIL \(failures)")
    exit(1)
}
QQEOF
SWIFTC162=""
for c161 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c161" ] && [ -x "$c161" ]; then
    SWIFTC162="$c161"; break
  fi
done
if [ -n "$SWIFTC162" ] \
   && "$SWIFTC162" -O -o "$QC162D/qq_test" \
        "$IMGCORE" "$QC162D/main.swift" 2>"$QC162D/err.log" \
   && [ "$("$QC162D/qq_test" 2>/dev/null)" = "QQ_COVER_PASS" ]; then
  ok "QC162-1 QQ 封面升尺寸行为表驱动全过（改写六形 + 透传八形、与 Web 逐位扫描同果）"
else
  bad "QC162-1 QQ 封面升尺寸行为表驱动失败（swiftc=$SWIFTC162，详见编译/运行输出）"
  sed 's/^/    QC162-1: /' "$QC162D/err.log" | head -5
  "$QC162D/qq_test" 2>/dev/null | sed 's/^/    QC162-1: /' | head -5
fi
rm -rf "$QC162D"
# QC162-2 单点锁：纯核心在位且全 App 仅此一
# 文件含目标尺寸字面；getter 恰一处接入；纯
# 核心保持 Foundation-only（无 SwiftUI 混入、
# 宿主可测性不丢）。
if grep -q 'enum CardCoverURL' "$IMGCORE" \
   && [ "$(grep -c 'static func upgradeQQ' "$IMGCORE")" = 1 ] \
   && [ "$(grep -l 'T002R800x800' ./*.swift)" = "./MomentImageLoad.swift" ] \
   && [ "$(grep -c '= CardCoverURL.upgradeQQ(raw)' "$BVIEWS")" = 1 ] \
   && ! grep -q 'import SwiftUI' "$IMGCORE"; then
  ok "QC162-2 QQ 升尺寸单点（纯核心独占字面 + getter 恰一接入 + Foundation-only）"
else
  bad "QC162-2 QQ 升尺寸单点漂移"
fi
# QC162-3 同 getter 邻支不动锁：mzstatic 归一
# （600x600bb）逐字在位——本批只加 QQ 分支、
# Apple 分支行为零漂移。
if grep -Fq 'mzstatic.com' "$BVIEWS" \
   && grep -Fq '"600x600bb."' "$BVIEWS"; then
  ok "QC162-3 mzstatic 归一邻支不动（600x600bb 在位）"
else
  bad "QC162-3 mzstatic 归一邻支漂移"
fi
echo "[163] 使用指南更新 + 老用户一次性刷新（feat_guide_refresh，用户 2026-11-30 拍板：种子指南换现行版；存量库 guide 与旧种子逐值等价才原地换新、改过/已删绝不碰、版本标记一次性；组号沿革：本组在线内自编 [161] GR161，0.9.83 组版按合流序顺延改判 [163] GR163（[160] 归回收页多选线 RM160），锁值/判据不动）"
# GR163-1 表驱动（抽段独立编译实跑）：纯段
# （legacyGuideSeedJson + seedDocValue +
# canonicalJSONData + guideRefreshVerdict，
# static 剥离后自包含）+ 现行种子 guide 本体
# 喂入——三态（未改→refreshed / 改过→
# skipped-edited / 缺篇→absent）+ current 防
# 御态 + 键序鲁棒（无序重序列化仍判等价）+
# 内容基线（旧 5 块 / 新 15 块、关键行为词、
# 过期词不在新版）。
GR163D=$(mktemp -d)
python3 - "$LIBRARY" "$GR163D/main.swift" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
b = src.index("// GUIDE-REFRESH-PURE-BEGIN")
e = src.index("// GUIDE-REFRESH-PURE-END")
seg = src[b:e]
seg = seg[seg.index("\n") + 1:]
seg = re.sub(r"^(\s*)static ", r"\1", seg, flags=re.M)
i = src.index("static let seedMemos")
j = src.index('"""', i)
k = src.index('"""', j + 3)
guide_json = src[j + 3:k]
out = "import Foundation\n" + seg \
    + '\nlet currentGuideJson = """' + guide_json + '"""\n'
out += r'''
var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func allText(_ doc: Any?) -> String {
    guard let nodes = doc as? [[String: Any]] else {
        return ""
    }
    var parts: [String] = []
    for n in nodes {
        for c in (n["children"] as? [[String: Any]]) ?? [] {
            if let t = c["text"] as? String {
                parts.append(t)
            }
        }
    }
    return parts.joined(separator: "\n")
}
let legacyDoc = seedDocValue(in: legacyGuideSeedJson)
let currentDoc = seedDocValue(in: currentGuideJson)
check(legacyDoc != nil, "legacy parses")
check(currentDoc != nil, "current parses")
check((legacyDoc as? [[String: Any]])?.count == 5,
      "legacy 5 blocks")
check((currentDoc as? [[String: Any]])?.count == 15,
      "current 15 blocks")
let curText = allText(currentDoc)
for kw in ["回收页", "长按编辑添加", "三指", "多选",
           "ZIP", "拼音", "头像"] {
    check(curText.contains(kw), "current covers " + kw)
}
for stale in ["后续轮", "只读占位", "原生阶段 2 首版"] {
    check(!curText.contains(stale),
          "current free of stale " + stale)
}
check(allText(legacyDoc).contains("只读占位"),
      "legacy reference authentic")
check(guideRefreshVerdict(present: true, doc: legacyDoc,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "refreshed", "untouched->refreshed")
let reser = try! JSONSerialization.data(
    withJSONObject: legacyDoc!)
let reparsed = try! JSONSerialization.jsonObject(with: reser)
check(guideRefreshVerdict(present: true, doc: reparsed,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "refreshed", "keyorder-robust")
var edited = legacyDoc as! [[String: Any]]
var n0 = edited[0]
var ch = n0["children"] as! [[String: Any]]
ch[0]["text"] = "改"
n0["children"] = ch
edited[0] = n0
check(guideRefreshVerdict(present: true, doc: edited,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "skipped-edited", "edited->skipped")
check(guideRefreshVerdict(present: false, doc: nil,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "absent", "missing->absent")
check(guideRefreshVerdict(present: true, doc: currentDoc,
      legacyDoc: legacyDoc, currentDoc: currentDoc)
      == "current", "current-form")
check(canonicalJSONData(legacyDoc!)
      != canonicalJSONData(currentDoc!), "legacy!=current")
if failures == 0 { print("GUIDE_REFRESH_PASS") }
else { print("GUIDE_REFRESH_FAIL \(failures)") }
'''
open(sys.argv[2], "w", encoding="utf-8").write(out)
PYEOF
SWIFTC162=""
for c161 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c161" ] && [ -x "$c161" ]; then
    SWIFTC162="$c161"; break
  fi
done
if [ -n "$SWIFTC162" ] \
   && "$SWIFTC162" -O -o "$GR163D/gr_test" \
        "$GR163D/main.swift" 2>"$GR163D/err.log" \
   && [ "$("$GR163D/gr_test" 2>/dev/null)" = "GUIDE_REFRESH_PASS" ]; then
  ok "GR163-1 刷新判定表驱动全过（三态 + current + 键序鲁棒 + 内容基线 5→15 块/关键行为词/过期词零残留）"
else
  bad "GR163-1 刷新判定表驱动失败（swiftc=$SWIFTC162）"
  sed 's/^/    GR163-1: /' "$GR163D/err.log" | head -5
  "$GR163D/gr_test" 2>/dev/null | sed 's/^/    GR163-1: /' | head -5
fi
rm -rf "$GR163D"
# GR163-2..4 静态锁（python 单点）：接线（标记
# 键定义恰一 / forKey 计数 3=门读一 + 落标二 /
# 执行调用恰一 / load 段序 门→执行→落标 /
# 首灌段双标同落 / 只读守卫在位）、执行面
# 锁面迁移（fix_scroll_arch_debt D3）：load
# 段尾锚随 load 改判分阶 reloadStaged 迁为
# try self.reloadStaged(lib: lib（段序判据
# 门→执行→落标与段内相对位置一字不变）。
# （待删同判 absent / raw 为底只换 doc+
# updatedAt / title·pinned·createdAt 零写 /
# Diag 行恰一 / parseStrict 中止面）、纯段
# 四态字面齐 + 内容锁（新版 guide 关键行为词
# 与过期词负断言 / 旧参照真实性 / welcome 未动）。
GR163OUT=$(python3 - "$LIBRARY" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []

def seg(text, start_pat, oc="{", cc="}"):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find(oc, i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == oc:
            depth += 1
        elif text[k] == cc:
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

def arr_seg(text, name):
    i = text.find(name)
    if i < 0:
        return ""
    eq = text.find("=", i)
    if eq < 0:
        return ""
    return seg(text[eq:], "[", "[", "]")

if src.count('static let guideRefreshKey = '
             '"moment_guide_refresh_v1"') != 1:
    problems.append("refresh key def != 1")
if src.count("forKey: Self.guideRefreshKey") != 3:
    problems.append("refresh key forKey != 3")
if src.count("Self.refreshGuideSeed(lib: lib)") != 1:
    problems.append("refresh call != 1")
load_seg = src[src.index("使用指南一次性刷新（feat_guide_refresh"):
               src.index("try self.reloadStaged(lib: lib")]
p_gate = load_seg.find("bool(")
p_call = load_seg.find("refreshGuideSeed(lib: lib)")
p_mark = load_seg.find("forKey: Self.guideRefreshKey",
                       load_seg.find("set("))
if not (0 <= p_gate < p_call < p_mark):
    problems.append("load order gate<call<mark broken")
if 'writeBlocked("seed")' not in load_seg:
    problems.append("load refresh writeBlocked missing")
ff = seg(src, "if seedFailures == 0")
if "demoBackfillKey" not in ff \
        or "guideRefreshKey" not in ff:
    problems.append("first fill dual marker missing")
ex = seg(src, "static func refreshGuideSeed")
if "deletedAtMs == nil ? $0 : nil" not in ex:
    problems.append("absent verdict (pending) missing")
if 'memo["doc"] = newDoc' not in ex:
    problems.append("doc replace missing")
if 'memo["updatedAt"] = Clock.isoNow()' not in ex:
    problems.append("updatedAt isoNow missing")
for banned in ['memo["title"]', 'memo["pinned"]',
               'memo["createdAt"]']:
    if banned in ex:
        problems.append("surgical breach %s" % banned)
if ex.count('"SEED guide refresh state=') != 1:
    problems.append("refresh diag != 1")
if "parseStrict" not in ex:
    problems.append("refresh parse abort missing")
pure = src[src.index("// GUIDE-REFRESH-PURE-BEGIN"):
           src.index("// GUIDE-REFRESH-PURE-END")]
for lit in ['"absent"', '"refreshed"', '"current"',
            '"skipped-edited"']:
    if lit not in pure:
        problems.append("verdict literal %s missing" % lit)
span = arr_seg(src, "static let seedMemos")
wpos = span.find('"id":"welcome"')
guide_part, welcome_part = span[:wpos], span[wpos:]
for kw in ["回收页", "长按编辑添加", "三指", "多选",
           "ZIP", "拼音"]:
    if kw not in guide_part:
        problems.append("guide missing %s" % kw)
for stale in ["后续轮", "只读占位", "原生阶段 2 首版",
              "欢迎来到此刻（原生版）"]:
    if stale in guide_part:
        problems.append("guide stale %s" % stale)
legacy_seg = seg(src, "static let legacyGuideSeedJson")
for auth in ["只读占位", "后续轮", "原生阶段 2 首版"]:
    if auth not in legacy_seg:
        problems.append("legacy reference lost %s" % auth)
if "点右上角 + 新建一篇" not in welcome_part \
        or "所有修改自动保存" not in welcome_part:
    problems.append("welcome drifted")
if problems:
    print("GR163 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("GR163 OK")
PYEOF
)
if [ "$GR163OUT" = "GR163 OK" ]; then
  ok "GR163-2 刷新接线（标记键恰一 + forKey 3 + load 段序 门→执行→落标 + 首灌双标 + 只读守卫）"
  ok "GR163-3 刷新执行面（待删同判 absent + raw 为底只换 doc/updatedAt + 标题/置顶/创建时间零写 + Diag 恰一 + 解析中止面）"
  ok "GR163-4 内容锁（四态字面齐 + 新版关键行为词在位/过期词零残留 + 旧参照真实 + welcome 未动）"
else
  bad "GR163 静态锁漂移：$GR163OUT"
fi
echo "[164] 背景图片可选项方案 A（feat_bg_image_option，用户 2026-11-30 拍板：选图豁免长按门禁 + 固定面纱；core bgImage 类型化字段 + 普查双向由 cargo 测锁——core/tests/bg_image.rs 三测 + storage orphan_gc_tests::bg_image_reference_lifecycle；本组锁原生面；组号沿革：本组在线内自编 [160] BG160，0.9.84 组版按合流序顺延改判 [164] BG164（[160]–[163] 已由 0.9.83 四组在位、LA 线同批自编 [160] 顺延 [165]），锁值/判据一字不动）"
# BG164-1 模型状态单点：bgImageFileId 状态 +
# init 读入 + preparedItem 写回/摘除 + 颜色面
# 生效清图（applyBgSheetColor 段内含清图行）
# + setBgImage 三态 Diag 行。
if grep -q '@Published var bgImageFileId' "$EMODEL" \
   && grep -q 'bgImageFileId = item.bgImageFileId' "$EMODEL" \
   && grep -q 'it.raw\["bgImage"\] = \["fileId": fid\]' "$EMODEL" \
   && grep -q 'it.raw.removeValue(forKey: "bgImage")' "$EMODEL" \
   && awk '/func applyBgSheetColor/,/^    }/' "$EMODEL" | grep -q 'bgImageFileId = nil' \
   && grep -q '"EDIT bg image ' "$EMODEL"; then
  ok "BG164-1 背景图模型单点（状态/读入/写回摘除/选色清图/三态 Diag）"
else
  bad "BG164-1 背景图模型面漂移"
fi
# BG164-2 读面形态：bgImage 恒 {fileId} 对象读
# （core 普查同形）；裸串读法零残留（裸串形态
# 普查不认、会被误回收——负面对照）。
if grep -q 'raw\["bgImage"\] as? \[String: Any\]' "$LIBRARY" \
   && ! grep -q 'raw\["bgImage"\] as? String' "$LIBRARY"; then
  ok "BG164-2 背景引用读面（{fileId} 对象形态、裸串零残留）"
else
  bad "BG164-2 背景引用读面漂移"
fi
# BG164-3 呈现合成单点：MemoBackgroundView 在
# 位（图层 + 面纱 + 背景桶）+ 背景构造消费恰
# 一 + 旧直引颜色面零残留（负面对照）。
# 改判沿革（feat_bg_blur_adaptive_veil /
# fix_bg_image_not_applied）：挂载字面随传播根
# 治改值输入呈递（editor: → library:/bgColor:/
# bgFid: 三参），判据由「旧字面恰一」改「挂载
# 恰一 + 值输入面在 BG169-1 另锁」，三级合成
# 在位与旧直引退役两判不变。再改判沿革
# （fix_bg_bottom_edge 承载重构）：构造点已由
# EVIEW 的 .background 挂载迁至承载宿主 TRANS
# 的 makeBgRoot 单点——判据本体（构造恰一）
# 不变、量面随迁。三改判沿革（fix_bg_bottom_
# band_5 背景整面重构）：合成本体由 SwiftUI
# 结构体改 UIKit 层类 MemoBackgroundLayer-
# View（构造点随迁 TRANS 的 configure、恰一
# 不变），底色消费改 T.memoBgUI(color) 在位、
# 面纱令牌判随令牌退役移 BG164-4 新形、背景
# 桶判（预览层消费）不变。
if grep -q 'final class MemoBackgroundLayerView' "$IMGV" \
   && grep -q 'T.memoBgUI(color)' "$IMGV" \
   && grep -q 'MediaDecode.backgroundMaxPixel' "$IMGV" \
   && [ "$(grep -c 'MemoBackgroundLayerView(' "$TRANS")" = 1 ] \
   && ! grep -q '.background(T.memoBg(editor.bgColor))' "$EVIEW"; then
  ok "BG164-3 背景合成单点（三级合成在位、构造恰一、旧直引退役）"
else
  bad "BG164-3 背景合成面漂移"
fi
# BG164-4 面纱令牌单源：定义在 TOKENS（色源
# 派生根背景 bg）+ bgImageVeil 全树只出现在
# 定义与背景层两文件（消费点不散写第二份）。
# 改判沿革（feat_bg_blur_adaptive_veil）：固
# 定 alpha 0.35 整组退役——令牌由 var 改 func
# （只把 BgVeilPolicy 派生 alpha 套到色源上），
# 判据由「bg.opacity(0.35) 在位」改「bg.
# opacity(alpha) 在位 + 0.35 字面零残留（负
# 对照在 BG170-3）」，单源/消费面两判不变。
# 再改判沿革（fix_bg_bottom_band_5）：合成下
# 沉 UIKit 后 SwiftUI 面纱令牌失去唯一消费
# 者、整令牌退役（bgImageVeil 全树零残留）；
# 色源单源纪律由 UIKit 侧同源承接——色走
# TOKENS 的 bgUI（与 bg 同值单源）、alpha 走
# BgVeilPolicy 派生、合成点（withAlpha-
# Component）在 IMGV 恰一处，判据本体（色源
# 单源 + 消费不散）不变、量面随迁。
if [ "$(grep -l 'bgImageVeil' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && grep -q 'static var bgUI' "$TOKENS" \
   && [ "$(grep -c 'withAlphaComponent' "$IMGV")" = 1 ] \
   && grep -q 'BgVeilPolicy.veilAlpha' "$IMGV"; then
  ok "BG164-4 面纱色源单源（令牌退役零残留 + bgUI 色源 + 派生 alpha 合成恰一）"
else
  bad "BG164-4 面纱令牌漂移"
fi
# BG164-5 底表三路 + 豁免边界：选/换/移除三键
# 在位 + 选图器呈现位 + 回程走 setBgImage +
# 移除行条件含图 + setBgImage 出现文件集恰为
# {模型定义, 编辑页选图回调, 桥场景夹具}——
# 豁免只限底表 UI 面（卡面加图门禁不经此
# 面）；改判沿革（fix_bg_apply_instant）：桥
# 场景 bg_apply_instant 经同一落值入口做真实
# 路径防回归（测试夹具面、非用户面），计数锁
# 升级为具名集锁、判据本体不变。
BG164FILES=$(grep -l 'setBgImage' ./*.swift \
  | xargs -n1 basename | sort | tr '\n' ' ')
if grep -q 'Lang.t("bg.image_add")' "$EVIEW" \
   && grep -q 'Lang.t("bg.image_change")' "$EVIEW" \
   && grep -q 'Lang.t("bg.image_remove")' "$EVIEW" \
   && grep -q 'ui.showBgImagePicker = true' "$EVIEW" \
   && grep -q 'editor.setBgImage(fid)' "$EVIEW" \
   && grep -q 'editor.bgImageFileId != nil' "$EVIEW" \
   && [ "$BG164FILES" = "MomentBridgeScenarios.swift MomentEditorModel.swift MomentEditorView.swift " ]; then
  ok "BG164-5 底表三路可达（选/换/移除 + 直达选图 + 豁免只限底表面；setBgImage 文件集 = 模型/编辑页/桥场景夹具）"
else
  bad "BG164-5 底表图面漂移"
fi
# BG164-6 五语新键齐平：bg.image_* 三键五包
# 都在 + 五包键数互等。
if python3 - <<'PYEOF'
import json
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
packs = []
for c in codes:
    with open(f"../../web/lang/{c}.json",
              encoding="utf-8") as f:
        packs.append(json.load(f))
need = ["bg.image_add", "bg.image_change", "bg.image_remove"]
ok = all(k in p for p in packs for k in need)
ok = ok and len({len(p) for p in packs}) == 1
raise SystemExit(0 if ok else 1)
PYEOF
then
  ok "BG164-6 五语背景图键齐平（三键五包齐 + 键数互等）"
else
  bad "BG164-6 五语背景图键缺失或不齐"
fi
# BG164-7 背景解码桶：纯核心 2800 单点 +
# MediaDecode CGFloat 面同源派生。改判沿革
# （fix_bg_bottom_band_5）：纵向拉伸填充下
# 纵向采样密度 = 解码高/渲染高，桶上限改判
# 4096（覆盖最大渲染高 ÷ 3:4 源宽高比），判
# 据本体（纯核心单点 + 解码面同源）不变、
# 锁值随迁。
if grep -q 'backgroundMaxPixel: Double = 4096' "$IMGCORE" \
   && grep -q 'CGFloat(MediaDecodePolicy.backgroundMaxPixel)' "$MDEC"; then
  ok "BG164-7 背景解码桶（4096 单点 + 解码面同源）"
else
  bad "BG164-7 背景解码桶漂移"
fi
echo "[165] 桥实况调度根治（fix_live_activity_scheduling：连接态长驻退役——起落只归实际调用、静默窗 5s 收口、启动清扫遗留；组号沿革：本线自编 [160] LA160，0.9.84 组版按合流序顺延改判 [165] LA165（BG 线同批自编 [160] 先行顺延 [164]），锁值/判据一字不动）"
# LA165-1 调度纯核心行为表驱动：MomentLive
# Activity.swift 与内嵌断言体一起以宿主 swiftc
# 编译运行——首工作 start 恰一次/活跃期 refresh
# 不重建/末次结束落窗、窗前 tick 不收口、窗到
# end(idle-timeout) 恰一次/突发串间隙合并（窗
# 内再工作只 refresh 且重起窗）/会话终局
# end(session-end) 恰一次/未配对 workEnded 钳
# 零；负对照三件：无工作时 tick 与 sessionEnded
# 恒 .none（只连接不调用 → 永不产出 start）、
# 清扫裁定在管豁免（自有活动不被误扫）、静默
# 窗取值锁 5（用户区间 5–10 取下限）。任一不
# 符即红。
LA165D=$(mktemp -d)
cat > "$LA165D/main.swift" <<'LAEOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let t0 = Date(timeIntervalSince1970: 1_000_000)

// 负对照：从未有工作——tick/sessionEnded 恒
// .none（只连接不调用，调度永不产出 start）。
var idle = BridgeLiveScheduler()
check(idle.tick(now: t0) == .none, "idle tick none")
check(idle.sessionEnded() == .none,
      "idle sessionEnded none")
check(!idle.active && idle.inFlight == 0,
      "idle state clean")

// 首个工作 → start 恰一次；重叠工作只 refresh
var s = BridgeLiveScheduler()
check(s.workBegan(label: "app_state")
      == .start(trigger: "app_state"),
      "first work starts")
check(s.workBegan(label: "notes_list")
      == .refresh(label: "notes_list"),
      "overlap work refreshes")
check(s.active && s.inFlight == 2,
      "two in flight")
// 一个结束仍有在飞：不落静默窗起点
check(s.workEnded(now: t0) == .none
      && s.lastWorkEndAt == nil,
      "partial end no window")
check(s.workEnded(now: t0) == .none
      && s.lastWorkEndAt == t0,
      "last end opens window")
// 窗前 tick 不收口；窗到收口恰一次
check(s.tick(now: t0.addingTimeInterval(4.9))
      == .none, "tick before window none")
check(s.tick(now: t0.addingTimeInterval(5.0))
      == .end(reason: .idleTimeout),
      "tick at window ends")
check(s.tick(now: t0.addingTimeInterval(6.0))
      == .none, "end exactly once")
check(!s.active, "inactive after end")

// 突发串合并：结束后窗内再来工作 → refresh
// （不重建），再结束重新起窗
var b = BridgeLiveScheduler()
_ = b.workBegan(label: "diag_tail")
_ = b.workEnded(now: t0)
check(b.workBegan(label: "diag_search")
      == .refresh(label: "diag_search"),
      "burst gap merges as refresh")
_ = b.workEnded(now: t0.addingTimeInterval(3))
check(b.tick(now: t0.addingTimeInterval(7.9))
      == .none, "recomputed window holds")
check(b.tick(now: t0.addingTimeInterval(8.0))
      == .end(reason: .idleTimeout),
      "recomputed window ends")

// 会话终局：在位即刻 end(session-end) 恰一次
var e = BridgeLiveScheduler()
_ = e.workBegan(label: "notes_get")
check(e.sessionEnded()
      == .end(reason: .sessionEnd),
      "session end immediate")
check(e.sessionEnded() == .none,
      "session end exactly once")

// 未配对 workEnded 钳零不打穿
var u = BridgeLiveScheduler()
_ = u.workEnded(now: t0)
check(u.inFlight == 0 && !u.active
      && u.tick(now: t0.addingTimeInterval(60))
        == .none, "unpaired end clamps")

// 清扫裁定：无在管全清；在管豁免（负对照：
// 本会话自有活动不被误扫）；空集零动作
check(BridgeLiveScheduler.sweepTargets(
        existing: ["a", "b"], owned: [])
      == ["a", "b"], "sweep all when none owned")
check(BridgeLiveScheduler.sweepTargets(
        existing: ["a", "b"], owned: ["a"])
      == ["b"], "sweep spares owned")
check(BridgeLiveScheduler.sweepTargets(
        existing: [], owned: ["a"]) == [],
      "sweep empty")

// 静默窗取值锁：5（用户区间 5–10s 取下限）
check(BridgeLiveScheduler.idleTimeout == 5,
      "idle timeout is 5")

if failures == 0 {
    print("LIVE_SCHED_PASS")
} else {
    print("LIVE_SCHED_FAIL \(failures)")
    exit(1)
}
LAEOF
SWIFTC160=""
for c160 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c160" ] && [ -x "$c160" ]; then
    SWIFTC160="$c160"; break
  fi
done
if [ -n "$SWIFTC160" ] \
   && "$SWIFTC160" -O -o "$LA165D/sched_test" \
        "$LACT" "$LA165D/main.swift" 2>"$LA165D/err.log" \
   && [ "$("$LA165D/sched_test" 2>/dev/null)" = "LIVE_SCHED_PASS" ]; then
  ok "LA165-1 调度纯核心表驱动全过（start 恰一次/refresh 不重建/静默窗恰一次收口/突发合并/终局即刻/负对照三件）"
else
  bad "LA165-1 调度纯核心表驱动失败（swiftc=$SWIFTC160，详见编译/运行输出）"
  sed 's/^/    LA165-1: /' "$LA165D/err.log" | head -5
  "$LA165D/sched_test" 2>/dev/null | sed 's/^/    LA165-1: /' | head -5
fi
rm -rf "$LA165D"
# LA165-2 三源钩子接线 + 清扫/终局接线 + 连接
# 面零续命锁：分发器 began/ended 各 1、场景引
# 擎 began 2（受理+续跑）/ended 1（release
# Claim 收敛）、UITest began/ended 各 1；协调
# 器 start 段含启动清扫恰 1；心跳段零
# MomentLiveOps 引用（心跳不续命）；回前台段
# MomentLiveOps 引用恰 1 且只是驻留量测的
# bridgeLiveActive 只读（前台返回不刷新不续命）。
SEG160A=$(awk '/func start/,/BRIDGE start enabled/' "$BRIDGE")
SEG160B=$(awk '/private func startHeartbeat/,/private func stopHeartbeat/' "$BRIDGE")
SEG160C=$(awk '/willEnterForegroundNotification/,/didBecomeActiveNotification/' "$BRIDGE")
if [ "$(grep -c 'bridgeWorkBegan' "$BTOOLS")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkEnded' "$BTOOLS")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkBegan' "$BSCEN")" = 2 ] \
   && [ "$(grep -c 'bridgeWorkEnded' "$BSCEN")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkBegan' "$UITEST")" = 1 ] \
   && [ "$(grep -c 'bridgeWorkEnded' "$UITEST")" = 1 ] \
   && [ "$(echo "$SEG160A" | grep -c 'sweepBridgeActivitiesAtLaunch()')" = 1 ] \
   && [ "$(echo "$SEG160B" | grep -c 'MomentLiveOps')" = 0 ] \
   && [ "$(echo "$SEG160C" | grep -c 'MomentLiveOps')" = 1 ]; then
  ok "LA165-2 三源钩子 + 启动清扫 + 心跳/前台零续命"
else
  bad "LA165-2 调度接线漂移"
fi
# LA165-3 壳层收口形态：桥收口走 .immediate
# （immediate: true 传参在位）、sweep 原因行、
# 起止行 flushNow 出节流面（壳层内 ≥3：start/
# end/sweep）、清扫与终局函数在位、静默窗常
# 量 5 在纯核心单点。
if has 'immediate: true' "$LIVEOPS" \
   && has 'BRIDGE live end reason=sweep' "$LIVEOPS" \
   && [ "$(grep -c 'DiagLog.shared.flushNow()' "$LIVEOPS")" -ge 3 ] \
   && has 'idleTimeout: TimeInterval = 5' "$LACT" \
   && has 'func sweepBridgeActivitiesAtLaunch' "$LIVEOPS" \
   && has 'func bridgeSessionEnded' "$LIVEOPS"; then
  ok "LA165-3 壳层收口（.immediate + 原因行 + flushNow ×3 + 清扫/终局在位 + 窗 5 单点）"
else
  bad "LA165-3 壳层收口形态漂移"
fi
# LA165-4 构建接线：新文件 69 遍 + liveactivity
# .o ×2 + primary 在位（遍数随文件登记逐增，
# 本批 61→62）。
if [ "$(grep -c 'MomentLiveActivity.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'liveactivity.o' "$SH")" = 2 ] \
   && has '-primary-file "$HERE/MomentLiveActivity.swift"' "$SH"; then
  ok "LA165-4 调度核心文件构建接线（69 遍 + liveactivity.o ×2 + primary 在位）"
else
  bad "LA165-4 构建接线漂移（MomentLiveActivity.swift=$(grep -c 'MomentLiveActivity.swift' "$SH") liveactivity.o=$(grep -c 'liveactivity.o' "$SH")）"
fi
echo
echo "[187] 滚动架构债三项根治（fix_scroll_arch_debt：fix_home_scroll_perf §7 登记 D1/D2/D3，用户 2026-11-30 21:37 批准「都做」——D1 搜索未命中线性扫改候选验证（索引+增量收窄、结果逐值等价、全扫只留对照源）、D2 归组全量重装改两层增量（per-memo 桶事实缓存 + 组签名复用、MemoGroup 构造收口单点）、D3 冷启全量 parse 改分阶（排序前缀首段先行发布、余篇后台整量发布、代次顶替判定）；机制细节与等价论证见 docs/reports/fix_scroll_arch_debt.md；组号合流定号 [187]（本线自编 [183] 顺延），锁值/判据一字不动；置位沿革：置于旧 [116] 汇总门之前（门后在本地环境红下不可达，[162] 先例），文件尾汇总列全组）"
# SD187-1 D1 候选验证在位 + 全扫退役出产品路径：
# computeSearchHitsFullScan 在 LIBRARY 恰 1（仅
# 定义——产品路径任何一处接回全扫即计数变 2 红）、
# BSCEN 恰 1（场景等价电池对照调用）。
n_fs_lib=$(grep -c 'computeSearchHitsFullScan' "$LIBRARY")
n_fs_scen=$(grep -c 'computeSearchHitsFullScan' "$BSCEN")
if has 'searchIndexBigram' "$LIBRARY" \
   && has 'supplementalCandidateIds' "$LIBRARY" \
   && has 'ensureSearchIndex' "$LIBRARY" \
   && [ "$n_fs_lib" = 1 ] && [ "$n_fs_scen" = 1 ]; then
  ok "SD187-1 搜索候选验证在位（索引+收窄）、全扫仅存对照源（LIBRARY 恰 1/BSCEN 恰 1）"
else
  bad "SD187-1 搜索索引缺失或全扫回潮产品路径（LIBRARY=$n_fs_lib 应 1、BSCEN=$n_fs_scen 应 1）"
fi
# SD187-2 D1 耗时/候选账记行面：search 三路记行
# 均带 searchPathSuffix（fts/scan/candidates）。
if has 'searchPathSuffix' "$LIBRARY" \
   && has 'cand=' "$LIBRARY" \
   && has 'lastSearchPath' "$LIBRARY"; then
  ok "SD187-2 搜索路耗时与候选数记行在位（lastSearchPath/searchPathSuffix）"
else
  bad "SD187-2 搜索耗时账缺失（未命中路成本将再度无判读面）"
fi
# SD187-3 D2 两层增量在位 + MemoGroup 构造收口：
# HOMEF 内 MemoGroup( 恰 1（仅 group() 复用构建
# 点——任何直构绕过复用即计数变 2 红）。
n_mg=$(grep -c 'MemoGroup(' "$HOMEF")
if has 'GroupFactsStore' "$HOMEF" \
   && has 'groupsById' "$HOMEF" \
   && has 'private func groupBucketKey' "$HOMEF" \
   && has 'HOME groups assemble' "$HOMEF" \
   && [ "$n_mg" = 1 ]; then
  ok "SD187-3 归组增量在位（事实缓存+组签名复用）、MemoGroup 构造收口单点（恰 1）"
else
  bad "SD187-3 归组增量缺失或 MemoGroup 直构回潮（构造计数=$n_mg 应 1）"
fi
# SD187-4 D3 分阶在位 + load 接线 + 整量 reload
# 保留（其余调用方的不变量不分阶）。
if has 'private func reloadStaged' "$LIBRARY" \
   && has 'reloadStaged(lib: lib,' "$LIBRARY" \
   && has 'LAUNCH staged first' "$LIBRARY" \
   && has 'LAUNCH staged rest' "$LIBRARY" \
   && has 'stagedFirstCount = 48' "$LIBRARY" \
   && has 'func reload(lib: MomentLibrary)' "$LIBRARY" \
   && has 'mirrorPublishGeneration' "$LIBRARY"; then
  ok "SD187-4 冷启分阶在位（首段 48+整量发布+代次顶替判定）、整量 reload 保留"
else
  bad "SD187-4 冷启分阶缺失或 load 接线漂移"
fi
# SD187-5 场景三步在位（等价电池/增量步/分阶步
# 的断言名逐一锁）。
if has 'search index equivalence (D1)' "$BSCEN" \
   && has 'search_equiv_all_needles' "$BSCEN" \
   && has 'search_miss_candidates_zero' "$BSCEN" \
   && has 'incremental regroup (D2)' "$BSCEN" \
   && has 'regroup_pin_back_facts_miss_one' "$BSCEN" \
   && has 'staged reload equivalence (D3)' "$BSCEN" \
   && has 'staged_final_equals_full_parse' "$BSCEN" \
   && has 'reloadStagedFromBridge' "$BSCEN"; then
  ok "SD187-5 场景三步在位（D1 等价电池/D2 增量步/D3 分阶等价步）"
else
  bad "SD187-5 场景三步缺失（机制无真机判读面）"
fi
# SD187-6 新记行已登记覆盖普查（DC181 双向对账的
# 声明面先行锁：三锚须在清单内）。
if has 'LAUNCH staged first' MomentDiagCoverage.swift \
   && has 'LAUNCH staged rest' MomentDiagCoverage.swift \
   && has 'HOME groups assemble' MomentDiagCoverage.swift; then
  ok "SD187-6 新记行锚已登记诊断覆盖清单（staged first/rest、groups assemble）"
else
  bad "SD187-6 新记行未登记覆盖清单（DC181 普查将红）"
fi

if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116])"; else echo "FAIL"; exit 1; fi



echo
echo "[166] 斜杠菜单新项渲染根治（fix_slash_menu_new_items：行内公式占位过门控 + 标题图标梯度；core \$\$ 围栏原子消费由 core 测 math_fence_blank_lines / slash_math_placeholder_contract 守；组号沿革：本组在本线自编 [164] SL164，0.9.84 已发（BG164/LA165 占 [164]/[165]），改判 [166] SL166，锁值/判据不动）"
# SL166-1 占位契约：mathInline 无选区占位 = $x$
# （过 core 内容门控、插入即渲染），光标落其后
# at + 3；旧占位 $文字$ 全文件零残留（负对照——
# CJK 占位过不了 looks_like_math_expression 门
# 控、段落永不入预览，即用户所报「插入如无操作」）。
# 改判注（2026-11-30，feat_math_gate_loosen）：门
# 控已按用户裁定放宽（纯字母词形也认定、[167]
# MG167 守），$文字$ 现亦过门控；本锁的占位口径
# 不变——占位选 $x$ 是插入即渲染的确定性口径，
# 不依赖放宽面，锁值/判据不动。
# SL166-2 图标梯度机制：Marks.headingPointSize 为
# 梯度单点（28/23/20/17），baseFont 非双栏支委托
# 之；SlashCmd.iconScale 三档 = 梯度值/28、默认 1；
# 由源码抽梯度值实算三档比例，断言互不相等、单
# 调递减、相邻差 ≥ 0.10（行标准字号 20 计 ≥ 2pt、
# 肉眼可辨）；slashRow 字号乘 iconScale 且旧无缩
# 放形态零残留（负对照）；三标题图标名仍同指
# Icons.textformatSize 单字形源（负对照：不逐项
# 分叉字形）。
SL166OUT=$(python3 - "$EMODEL" "$EVIEW" "$MARKS" <<'PYEOF'
import re, sys
model = open(sys.argv[1], encoding="utf-8").read()
view = open(sys.argv[2], encoding="utf-8").read()
marks = open(sys.argv[3], encoding="utf-8").read()
problems = []
segs = []
pos = 0
while True:
    try:
        k = model.index('act == "mathInline"', pos)
    except ValueError:
        break
    s = model[k:]
    segs.append(s[:s.index('} else {')])
    pos = k + 1
seg = next((s for s in segs if "insertRun(b, at: at" in s), "")
if not seg:
    problems.append("no-selection mathInline branch missing")
if '["text": "$x$"]' not in seg:
    problems.append("placeholder not $x$")
if "pendingCaretOffset = at + 3" not in seg:
    problems.append("caret not at+3")
if "$文字$" in model:
    problems.append("stale $ placeholder residue")
m = re.search(
    r"headingPointSize\(level: Int\) -> CGFloat \{\s*"
    r"level <= 1 \? (\d+) : level == 2 \? (\d+)\s*"
    r": level == 3 \? (\d+) : (\d+)", marks)
if not m:
    problems.append("headingPointSize ladder missing")
    ladder = []
else:
    ladder = [int(g) for g in m.groups()]
if "size = headingPointSize(level: block.level)" not in marks:
    problems.append("baseFont not delegating to ladder")
isc = model[model.index("var iconScale"):]
isc = isc[:isc.index("\n    }\n") + 6]
for lv in (1, 2, 3):
    if ("headingPointSize(level: %d) / 28" % lv) not in isc:
        problems.append("iconScale level %d missing" % lv)
if "default: return 1" not in isc:
    problems.append("iconScale default missing")
if len(ladder) == 4:
    top = ladder[0]
    scales = [ladder[0] / top, ladder[1] / top, ladder[2] / top]
    if not (scales[0] > scales[1] > scales[2]):
        problems.append("scales not strictly decreasing %s" % scales)
    if scales[0] - scales[1] < 0.10 or scales[1] - scales[2] < 0.10:
        problems.append("scale steps too small %s" % scales)
    eff = [20 * s for s in scales]
    if not (eff[0] - eff[1] >= 2.0 and eff[1] - eff[2] >= 2.0):
        problems.append("effective steps < 2pt %s" % eff)
row_seg = view[view.index("func slashRow"):]
row_seg = row_seg[:row_seg.index("\n    }\n") + 6] \
    if "\n    }\n" in row_seg else row_seg
if "min(f20, 24) * cmd.iconScale" not in row_seg:
    problems.append("slashRow not scaled")
if "size: min(f20, 24), weight: .regular" in row_seg:
    problems.append("unscaled slashRow font residue")
for act in ("heading1", "heading2", "heading3"):
    row = [ln for ln in model.splitlines()
           if ('act: "%s"' % act) in ln]
    if len(row) != 1 or "Icons.textformatSize" not in row[0]:
        problems.append("%s glyph source forked" % act)
if problems:
    print("SL166 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SL166 OK")
PYEOF
)
if [ "$SL166OUT" = "SL166 OK" ]; then
  ok "SL166-1 行内公式占位契约（\$x\$ + 光标 at+3 + 旧 CJK 占位零残留）"
  ok "SL166-2 标题图标梯度机制（梯度单点 28/23/20 + iconScale 三档实算单调递减/步差 ≥2pt + slashRow 乘值接线 + 单字形源不分叉）"
else
  bad "SL166 静态锁漂移：$SL166OUT"
fi
echo "[167] 公式内容门控放宽（feat_math_gate_loosen：用户 2026-11-30 裁定，纯字母词形也渲染、与原版门控有意分叉；core 谓词行为由 core 测 gate_plain_letters_math_by_ruling / gate_expression_heuristic / split_plain_letters_math_by_ruling / slash_math_placeholder_contract 改判锁守，本组锁三移植面同规不分叉）"
# MG167-1 三移植面同规：core looks_like_math_
# expression（渲染门控本体）、Web list.rs
# looks_like_math（摘要剥除）、原生 MomentHome
# stripLooksLikeMath（首页摘要剥除）三处须同含
# 「整串全字母即认定」放宽条；任一面缺失即三面
# 分叉（渲染认、摘要不剥或反之），红。
# MG167-2 改判锚点：core 契约测的旧规断言形态
# （$jdjdjdj$ 判 None）零残留、在位的是 Rich
# 改判形态——防改判被无声回滚回原版同规。
MG167OUT=$(python3 - ../../../crates/core/src/mathml.rs ../../../crates/core/src/md.rs ../../web/src/list.rs "$HOMEF" <<'PYEOF'
import sys
mathml = open(sys.argv[1], encoding="utf-8").read()
md = open(sys.argv[2], encoding="utf-8").read()
weblist = open(sys.argv[3], encoding="utf-8").read()
home = open(sys.argv[4], encoding="utf-8").read()
problems = []
if mathml.count("chars.iter().all(|c| c.is_alphabetic())") != 1:
    problems.append("core gate rule missing/duplicated")
if "fn gate_plain_letters_math_by_ruling" not in mathml:
    problems.append("core ruling test missing")
if "fn split_plain_letters_math_by_ruling" not in mathml:
    problems.append("core split ruling test missing")
if "v.chars().all(|c| c.is_alphabetic())" not in weblist:
    problems.append("web list gate port not synced")
seg = home[home.index("static func stripLooksLikeMath"):]
seg = seg[:seg.index("\n    }\n") + 6] \
    if "\n    }\n" in seg else seg
if "allSatisfy({ $0.isLetter })" not in seg:
    problems.append("swift home gate port not synced")
if 'gate("$jdjdjdj$"), "None"' in md \
        or 'gate("$abc$"), "None"' in md:
    problems.append("stale pre-ruling gate assertions in md contract")
if 'gate("$jdjdjdj$"), "Rich"' not in md:
    problems.append("md contract ruling form missing")
if problems:
    print("MG167 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MG167 OK")
PYEOF
)
if [ "$MG167OUT" = "MG167 OK" ]; then
  ok "MG167-1 门控三移植面同规（core 谓词 + Web 摘要剥除 + 原生首页摘要剥除同含全字母认定条）"
  ok "MG167-2 改判锚点（core 契约测旧规 None 形态零残留、Rich 改判形态在位）"
else
  bad "MG167 静态锁漂移：$MG167OUT"
fi
echo "[168] 背景满幅出血（fix_bg_image_edges：0.9.84 装机实报设图编辑页顶部/底部渲染异常——证据图像素量测：照片带恰为安全区矩形（上 59pt/下 34pt）、带外纯白 255；定因 = 编辑承载树被钳在安全区矩形内、.background 合成面随同钳，根容器 fix_statusbar_root_fullbleed（0.9.67）同型钳制在编辑承载面未解；根治 = 合成单点 MemoBackgroundView 自身 ignoresSafeArea 满幅出血，前景布局零动；组号沿革：本组在线内自编 [166] BG168（[165] 为 0.9.84 终组、未撞号）；0.9.85 组版改判：[166]/[167] 已由 SL166/MG167 在位，按合流序顺延改判 [168] BG168，锁值/判据一字不动；fix_bg_bottom_band_5 再改判：0.9.86 装机量测证托管根形态下带区逐值未变（照片仍止于 825.7pt），合成本体下沉 UIKit 层、满幅改由帧构造钉死（出血语义整组退役），本组判据量面随迁、判据本体（满幅单点 + 前景零扰动 + 面纱均匀）不变）"
# BG168-1 出血锁：MemoBackgroundView 段内三级
# 合成在位 + .ignoresSafeArea() 恰在该段（出血
# 只归合成面本体、位置漂移即红）。
# 改判沿革（feat_bg_blur_adaptive_veil /
# fix_bg_image_not_applied）：底色改读值输入
# bgColor（T.memoBg(editor.bgColor) → T.
# memoBg(bgColor)）、图层改视觉层 MemoBg
# VisualLayer（模糊 + 自适应面纱），出血判据
# 本体（段内合成 + ignoresSafeArea）不变。
# 再改判沿革（fix_bg_bottom_band_5）：段锚随
# 本体改 MemoBackgroundLayerView 段；三级合
# 成判据改读 UIKit 形——底色 T.memoBgUI
# (color) 赋值 + 填充两态之 fill 形（.scale-
# AspectFill）+ 面纱派生 BgVeilPolicy.veil-
# Alpha 在段内；满幅不再靠 ignoresSafeArea
# （帧构造判在 BG173-4/BG171-2 分账）。
# 三改判沿革（fix_bg_extreme_blur_band）：
# 填充扩三态、模式映射由三元式改 switch 三
# 支——fill 形判据改读 case .fill: 支的
# .scaleAspectFill 赋值行，判据本体（三级
# 合成在段内）不变。
BGSEG=$(sed -n '/final class MemoBackgroundLayerView/,/^struct MemoBgImageLayer/p' "$IMGV")
if echo "$BGSEG" | grep -q 'T.memoBgUI(color)' \
   && echo "$BGSEG" | grep -q 'imageView.contentMode = .scaleAspectFill' \
   && echo "$BGSEG" | grep -q 'BgVeilPolicy.veilAlpha'; then
  ok "BG168-1 背景合成面满幅构造（三级合成 + 填充/面纱派生在段内）"
else
  bad "BG168-1 背景出血面漂移"
fi
# BG168-2 出血不散 + 前景零扰动（负面对照）：
# IMGV 内 ignoresSafeArea 恰一处（合成面独占、
# 不许第二处出血）；合成构造单点在位且正文面
# 的键盘安全区口径原句在位（前景布局未被整体
# 忽略安全区）。改判沿革（fix_bg_bottom_
# edge 承载重构）：构造点已由 EVIEW 的 .back-
# ground 挂载迁至承载宿主 TRANS 的 makeBgRoot
# 单点——判据本体（构造恰一 + 前景口径不动）
# 不变、量面随迁。再改判沿革（fix_bg_bottom_
# band_5）：出血整组退役——IMGV 内 ignores-
# SafeArea 计数改判 0（背景族不再用它、回潮
# 即红）；构造单点随迁 TRANS 的 configure
# （MemoBackgroundLayerView 构造恰一）；宿
# 主帧钉点 bgView.frame = view.bounds 另在
# 此分账；键盘口径判不变。
if [ "$(grep -c '.ignoresSafeArea()' "$IMGV")" = 0 ] \
   && [ "$(grep -c 'MemoBackgroundLayerView(' "$TRANS")" = 1 ] \
   && grep -q 'bgView.frame = view.bounds' "$TRANS" \
   && grep -q '.ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEW"; then
  ok "BG168-2 满幅单点不散 + 前景安全区口径原样（构造单点/键盘口径在位）"
else
  bad "BG168-2 出血散布或前景口径漂移"
fi
# BG168-3 面纱均匀性守恒（负面对照）：背景合
# 成两段（MemoBackgroundView + MemoBgImage
# Layer）内无渐变/材质层——面纱恒 T.
# bgImageVeil 均匀单层，渐变压暗混入即红。
# 改判沿革（fix_bg_bottom_band_5）：段锚随本
# 体改 MemoBackgroundLayerView 起至文末；
# 面纱形态改 UIKit 均匀色层（veilView），均
# 匀性判据本体（无渐变/材质混入）不变。
BGBOTH=$(sed -n '/final class MemoBackgroundLayerView/,$p' "$IMGV")
if ! echo "$BGBOTH" | grep -q 'LinearGradient\|RadialGradient\|\.ultraThinMaterial\|\.regularMaterial'; then
  ok "BG168-3 背景合成无渐变/材质混入（面纱均匀单层守恒）"
else
  bad "BG168-3 背景合成混入渐变/材质层"
fi
echo "[169] 换图不立即生效根治（fix_bg_image_not_applied：0.9.84 真机实报——底表选图落值后编辑页背景不原地刷新、须返回首页重进才显图；定界 = 写点/模型发布 proven（persist 含值、重进可见），断点在合成面派生段两节本面独有形态——.background 宿主内自持 @ObservedObject 的合成视图不随发布重演算 + 图层可见性经 BgFadeState/onChange 中介翻转；根治 = 传播单点收口：挂载点在 EditorView body 遍内直读模型现值作值输入（与 0.9.84 前内联色面同传播形态）、两图层可见性改 loader 在位直派生（与 ItemImageView 已验形态同构），中介整组退役；与 [168] 分账、报告 feat_bg_blur_adaptive_veil 专节；组号沿革：本组在线内自编 [167] BG167，0.9.85 组版按合流序顺延改判 [169] BG169（[166] SL166/[167] MG167/[168] BG168 已在位），锁值/判据一字不动；fix_bg_bottom_band_5 再改判：Form B 的订阅换根呈递在 0.9.86 装机复现不达（换图又须重进），呈递改宿主命令式同步单点 syncBackground（初值/订阅/出现三路同点、apply 幂等），判据量面随迁、判据本体（落值当场生效的传播单点 + 合成面零自持订阅 + 可见性直派生）不变）"
# BG169-1 挂载值输入锁：背景两值由呈递点直读
# 模型现值（bgColor/bgFid/library 三参在位）+
# 构造恰一。负对照：任一值改回视图内自读（删
# 呈递）即红。改判沿革（fix_bg_bottom_edge
# 承载重构）：呈递点已由 EVIEW body 遍迁至承
# 载宿主 TRANS 的 makeBgRoot 单点（初值构造 +
# 订阅重建同出此点），EVIEW 侧构造归零——判据
# 本体（直读现值呈递 + 恰一构造）不变、量面随迁。
# 再改判沿革（fix_bg_bottom_band_5）：呈递改
# 命令式应用——三参直读现值在 TRANS 的
# syncBackground 单点（color:/fid:/library:
# 形），apply 调用全文件恰一（同步点之外不
# 许第二处应用），EVIEW 侧层构造归零不变。
if grep -q 'color: editor.bgColor' "$TRANS" \
   && grep -q 'fid: editor.bgImageFileId' "$TRANS" \
   && grep -q 'library: editor.library' "$TRANS" \
   && [ "$(grep -c 'bgView.apply(' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'MemoBackgroundLayerView(' "$EVIEW")" = 0 ]; then
  ok "BG169-1 值应用单点（背景两值宿主命令式同步 + apply 恰一）"
else
  bad "BG169-1 挂载呈递面漂移"
fi
# BG169-2 合成面值输入形态：MemoBackgroundView
# 段内值输入声明在位 + 底色读值输入 + 段内零
# @ObservedObject（负对照：合成面回自持订阅即
# 红——缺陷形态本体）。再改判沿革（fix_bg_
# bottom_band_5）：合成面改 UIKit 层——判据
# 改读 apply 命令式签名在段内（func apply
# (color:）+ 段内零 EditorModel 引用（层不识
# 模型、只收两值 + 库引用）+ 零 @Observed-
# Object，判据本体（合成面零自持订阅）不变。
BGSEG2=$(sed -n '/final class MemoBackgroundLayerView/,/^struct MemoBgImageLayer/p' "$IMGV")
if echo "$BGSEG2" | grep -q 'func apply(color:' \
   && ! echo "$BGSEG2" | grep -q 'EditorModel' \
   && ! echo "$BGSEG2" | grep -q '@ObservedObject'; then
  ok "BG169-2 合成面值输入形态（apply 命令式签名 + 零自持订阅）"
else
  bad "BG169-2 合成面形态漂移"
fi
# BG169-3 可见性直派生 + 中介退役（负对照）：
# 背景图层族（MemoBgImageLayer 起至文末）内
# 两层在位直派生 opacity 在位 + BgFadeState
# 实例化/fade.shown/onChange(of: loader 三形
# 零残留——中介任一回潮即红。再改判沿革
# （fix_bg_bottom_band_5）：视觉层已下沉
# UIKit——其在位直派生改读命令式设图（self.
# imageView.image = v.image、落定直设无中介
# 状态、量面 = BGSEG2 层段），预览层 opacity
# 直派生不变；中介零残留分段判：实例化形
# BgFadeState() 与 fade.shown 在背景合成族
# 全段零（沿革注只有 BgFadeState 字面提及、
# 不含此二形），onChange(of: loader 限预览
# 段（与基线同口径——预览沿革注含该字面提
# 及、以代码段为准不误伤注文）。
BGLAYERS=$(sed -n '/struct MemoBgImageLayer/,$p' "$IMGV")
BGFAMILY=$(sed -n '/编辑页背景合成族/,$p' "$IMGV")
if echo "$BGLAYERS" | grep -qF '.opacity(loader.image == nil ? 0 : 1)' \
   && echo "$BGSEG2" | grep -qF 'self.imageView.image = v.image' \
   && ! echo "$BGFAMILY" | grep -q 'BgFadeState()' \
   && ! echo "$BGFAMILY" | grep -q 'fade.shown' \
   && ! echo "$BGLAYERS" | grep -q 'onChange(of: loader'; then
  ok "BG169-3 可见性直派生（预览层在位派生 + 视觉层命令式设图 + 中介整组退役）"
else
  bad "BG169-3 可见性形态漂移"
fi
echo "[170] 背景模糊 + 自适应面纱（feat_bg_blur_adaptive_veil，用户 2026-11-30 拍板：固定白色面纱 0.35 效果差退役——背景图在合成单点加高斯模糊（作用于 2800 桶解码图、派生按 fid+半径入缓存一次成形、合成零重算）+ 对模糊图采样整体亮度（复用状态栏采样面的下采样口径）经纯函数映射派生面纱 alpha（分外观两账、单调有界表驱动）；面纱色仍走根背景令牌；无图面逐值不变；组号沿革：本组在线内自编 [168] BG168，0.9.85 组版按合流序顺延改判 [170] BG170，锁值/判据一字不动）"
# BG170-1 映射纯函数表驱动：IMGCORE 与内嵌断
# 言体宿主 swiftc 编译真跑——锚点精确命中（两
# 外观）/段中点插值/单调（浅非增、深非减）/有
# 界/域外钳制/半径锁 40/复合亮度带（浅账 L'
# 落 [0.45,1]、深账落 [0,0.45]，对状态栏引
# 擎 0.45 翻转阈值分账）。负对照：摘自适应派
# 生回任一固定值，锚点/单调/复合带必红。
BG170D=$(mktemp -d)
cat > "$BG170D/main.swift" <<'BGEOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) {
    if !c { failures += 1; print("FAIL \(n)") }
}
func approx(_ a: Double, _ b: Double) -> Bool {
    abs(a - b) < 1e-9
}
for (i, k) in BgVeilPolicy.knots.enumerated() {
    check(approx(BgVeilPolicy.veilAlpha(
        luminance: k, dark: false),
        BgVeilPolicy.lightAlphas[i]),
        "light anchor \(i)")
    check(approx(BgVeilPolicy.veilAlpha(
        luminance: k, dark: true),
        BgVeilPolicy.darkAlphas[i]),
        "dark anchor \(i)")
}
check(approx(BgVeilPolicy.veilAlpha(
    luminance: 0.05, dark: false), 0.615),
    "light mid 0.05")
check(approx(BgVeilPolicy.veilAlpha(
    luminance: 0.45, dark: true), 0.385),
    "dark mid 0.45")
var prevL = Double.greatestFiniteMagnitude
var prevD = -Double.greatestFiniteMagnitude
for s in 0...100 {
    let l = Double(s) / 100
    let aL = BgVeilPolicy.veilAlpha(
        luminance: l, dark: false)
    let aD = BgVeilPolicy.veilAlpha(
        luminance: l, dark: true)
    check(aL <= prevL + 1e-12,
          "light monotone \(l)")
    check(aD >= prevD - 1e-12,
          "dark monotone \(l)")
    check(aL >= 0.15 && aL <= 0.65,
          "light bounded \(l)")
    check(aD >= 0.12 && aD <= 0.62,
          "dark bounded \(l)")
    let cl = aL * 0.76 + (1 - aL) * l
    let cd = (1 - aD) * l
    check(cl >= 0.45 && cl <= 1.0,
          "light composite band \(l)")
    check(cd >= 0 && cd <= 0.45,
          "dark composite band \(l)")
    prevL = aL; prevD = aD
}
check(approx(BgVeilPolicy.veilAlpha(
    luminance: -0.5, dark: false), 0.65),
    "clamp low light")
check(approx(BgVeilPolicy.veilAlpha(
    luminance: 1.5, dark: true), 0.62),
    "clamp high dark")
check(BgVeilPolicy.blurRadius == 40,
      "radius 40")
if failures == 0 {
    print("BGVEIL_PASS")
} else {
    print("BGVEIL_FAIL \(failures)")
    exit(1)
}
BGEOF
SWIFTC168=""
for c168 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c168" ] && [ -x "$c168" ]; then
    SWIFTC168="$c168"; break
  fi
done
if [ -n "$SWIFTC168" ] \
   && "$SWIFTC168" -O -o "$BG170D/veil_test" \
        "$IMGCORE" "$BG170D/main.swift" 2>"$BG170D/err.log" \
   && [ "$("$BG170D/veil_test" 2>/dev/null)" = "BGVEIL_PASS" ]; then
  ok "BG170-1 面纱映射表驱动全过（锚点/插值/单调/有界/钳制/半径/复合带）"
else
  bad "BG170-1 面纱映射表驱动失败（swiftc=$SWIFTC168，详见编译/运行输出）"
  sed 's/^/    BG170-1: /' "$BG170D/err.log" | head -5
  "$BG170D/veil_test" 2>/dev/null | sed 's/^/    BG170-1: /' | head -5
fi
rm -rf "$BG170D"
# BG170-2 派生单点锁：模糊只在 MDEC（CIGaussian
# Blur 全树恰一文件）；采样面单点（imageLuminance
# 定义全树恰一、在采样文件、消费在 MDEC）；派生
# 缓存键含半径段（|bg|r）；同 id 失效接线
# （removeBgVisual 定义 + prime 调用恰二）；落
# 定 Diag 行 BGVEIL 恰一。
if [ "$(grep -l 'CIGaussianBlur' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && grep -q 'CIGaussianBlur' "$MDEC" \
   && [ "$(grep -l 'static func imageLuminance' ./*.swift | wc -l | tr -d ' ')" = 1 ] \
   && grep -q 'static func imageLuminance' MomentStatusBarPixel.swift \
   && grep -q 'imageLuminance' "$MDEC" \
   && grep -q '|bg|r' "$MDEC" \
   && [ "$(grep -c 'removeBgVisual' "$MDEC")" = 2 ] \
   && [ "$(grep -c '"BGVEIL ' "$MDEC")" = 1 ]; then
  ok "BG170-2 派生单点（模糊/采样/缓存键/失效/Diag 各单点）"
else
  bad "BG170-2 派生单点漂移"
fi
# BG170-3 负对照（固定面纱退役 + 无图面零变
# 化）：0.35 面纱字面全树零残留；合成段内底
# 色层恒在首级 + 视觉层只在 if let fid 分支内
# （无图时合成与旧逐值一致）；面纱消费恰一
# （视觉层 T.bgImageVeil(alpha:) 恰一处）。
# 改判沿革（fix_bg_bottom_band_5）：量面随
# UIKit 层迁——底色恒在改读 apply 内底色赋
# 值（backgroundColor = T.memoBgUI）在 fid
# 分支（guard let fid）之前、视觉只在 fid
# 在位时装载；面纱消费恰一改读 withAlpha-
# Component 在 IMGV 恰一（色源/派生分账见
# BG164-4 新形），判据本体不变。
if [ "$(grep -l 'bg.opacity(0.35)' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && echo "$BGSEG" | grep -q 'backgroundColor = T.memoBgUI(color)' \
   && echo "$BGSEG" | grep -q 'guard let fid' \
   && [ "$(grep -c 'withAlphaComponent' "$IMGV")" = 1 ]; then
  ok "BG170-3 负对照（固定面纱零残留 + 无图面零变化 + 面纱消费恰一）"
else
  bad "BG170-3 负对照漂移"
fi
# BG170-4 半径单点：纯核心 blurRadius = 40 在
# 位 + MDEC CGFloat 面同源派生。
if grep -q 'blurRadius: Double = 40' "$IMGCORE" \
   && grep -q 'CGFloat(BgVeilPolicy.blurRadius)' "$MDEC"; then
  ok "BG170-4 模糊半径单点（纯核心 40 + 解码面同源）"
else
  bad "BG170-4 半径单点漂移"
fi
echo "[171] 背景承载重构（fix_bg_bottom_edge：0.9.85 装机实报底部白带约 26pt 独存——像素量测照片止于 825.7pt、带内纯白 255 方差 0；桥 Diag 实读编辑根高 viewH=759 恒为安全区矩形；定界 = 合成面在钳制树内逐缘扩张底缘只达约 8pt 而顶缘 59pt 全达，同型三度发作（0.9.67 根容器 / BG168 出血 / 本次底缘）后按结构根治：背景下沉 EditorHostingController 宿主层专层——纯 UIKit 容器内嵌背景托管 + 本体托管、帧恒 = 承载 bounds、根级 ignoresSafeArea 满幅；内容树透明叠上、前景几何逐值不变；fix_bg_bottom_band_5 再改判：Form B 装机量测证托管根内合成仍被安全区传播钳底（照片仍止于 825.7pt、BGHOST 帧满幅而带区独存），背景专层改 UIKit 视图直挂（双托管退役为单托管 + UIKit 层）、帧 = 承载 bounds 与前景口径不变，本组判据量面随迁）"
# BG171-1 宿主专层结构锁：承载为纯 UIKit 容器
# + 两托管内嵌（背景在下/本体在上）+ 背景层禁
# 命中。负对照：承载退回 UIHostingController
# 单托管形态（摘任一内嵌行）即红。改判沿革
# （fix_bg_bottom_band_5）：背景专层改 UIKit
# 视图直挂——判据改读 view.addSubview
# (bgView) 在位 + 本体托管内嵌两行不变 + 禁
# 命中随迁背景层自身构造（IMGV 背景段内
# isUserInteractionEnabled = false），判据本
# 体（容器形态 + 层序 + 禁命中）不变。
if grep -q 'final class EditorHostingController: UIViewController' "$TRANS" \
   && grep -q 'view.addSubview(bgView)' "$TRANS" \
   && grep -q 'addChild(editorHost)' "$TRANS" \
   && grep -q 'view.addSubview(editorHost.view)' "$TRANS" \
   && echo "$BGSEG" | grep -q 'isUserInteractionEnabled = false'; then
  ok "BG171-1 宿主专层结构（容器 + 背景层直挂/本托管内嵌 + 背景禁命中）"
else
  bad "BG171-1 宿主专层结构漂移"
fi
# BG171-2 满幅构造 + 透出钉子 + 帧打点：专层
# 帧 = bounds（布局同步在位）、本体托管背景显
# 式 clear（未画区域透出专层）、BGHOST 帧行在
# 位。负对照：摘帧同步或 clear 行即红。改判
# 沿革（fix_bg_bottom_band_5）：帧钉点字面随
# 迁 bgView.frame = view.bounds，余判不变。
if grep -q 'bgView.frame = view.bounds' "$TRANS" \
   && grep -q 'editorHost.view.backgroundColor = .clear' "$TRANS" \
   && grep -q '"BGHOST frame=' "$TRANS"; then
  ok "BG171-2 专层满幅构造（帧 = bounds/clear 透出/BGHOST 打点）"
else
  bad "BG171-2 专层构造漂移"
fi
# BG171-3 旧挂载退役锁（负对照）：内容树
# MemoBackgroundView 零构造、.background 旧挂
# 载形态全应用零残留、构造只在宿主单点。负对
# 照：EVIEW 恢复旧挂载即红（与 BG171-1 的专层
# 在位同红不同因，防双挂载双面并存）。改判
# 沿革（fix_bg_bottom_band_5）：退役面扩至
# Form B 托管根整组——MemoBackgroundView
# 字面全树零残留（结构体 + makeBgRoot 构造
# 同灭）、新层构造只在宿主 configure 恰一。
if [ "$(grep -l 'MemoBackgroundView' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -l '.background(MemoBackgroundLayerView' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -c 'MemoBackgroundLayerView(' "$TRANS")" = 1 ]; then
  ok "BG171-3 旧挂载退役（SwiftUI 背景形态零残留/新层宿主构造单点）"
else
  bad "BG171-3 旧挂载残留或构造散布"
fi

echo "[172] 场景附件卫生（fix_scenario_fixture_hygiene：2026-11-30 桥验实证——GC 景定删经全库扫描式孤儿回收连带清掉用户换掉的两张背景图孤儿副本约 14MB、回收作用域从不入场景断言静默发生；根治 = GC 三 fid 本 run 新铸（固定 fid 退役）+ 种子步引用自检 + 定删步边界硬锁 + 末步全 run 对账，收尾清理全族三分入账（越界记 error、连带点名申报））"
# 组号沿革：本线自编 [171] SH171 与 [171] BG171 撞号，0.9.86 组版按合流序 BG 留 [171]、本组顺延 [172] SH172；锁名随组号改判，判据串/锁值一字不动。
# SH172-1 新铸单点：全文件 "att-uitest 字面恰
# 一（铸造帮手 scenarioFidMint 定义内）、三景
# 经帮手派生（let mint = scenarioFidMint() 恰
# 三）、GC 三 fid 均由 mint 派生、旧固定 fid
# 字面零残留（回加任一固定 fid 恰红）。改判
# 沿革（fix_bg_apply_instant）：背景即时景同
# 需新铸、三 fid 铸造抽共用帮手单点（原 GC
# 步内字面迁入帮手），量面随迁、判据本体
# （新铸单点 + 固定 fid 零残留）不变。0.9.89
# 合流改判：性能景 perfSeed 原自铸 runId 派
# 生字面（第二铸造点）并入单点，派生计数
# 2→3，判据本体不变。
if [ "$(grep -c '"att-uitest' "$BSCEN")" = 1 ] \
   && grep -q 'func scenarioFidMint()' "$BSCEN" \
   && [ "$(grep -c 'let mint = scenarioFidMint()' "$BSCEN")" = 3 ] \
   && grep -q 'mint + "-oa"' "$BSCEN" \
   && grep -q 'mint + "-ob"' "$BSCEN" \
   && grep -q 'mint + "-oc"' "$BSCEN" \
   && [ "$(grep -c '"att-uitest-oa"' "$BSCEN")" = 0 ] \
   && [ "$(grep -c '"att-uitest-ob"' "$BSCEN")" = 0 ] \
   && [ "$(grep -c '"att-uitest-oc"' "$BSCEN")" = 0 ]; then
  ok "SH172-1 场景 fid 本 run 新铸单点（铸造帮手恰一 + 三景共用 + 固定 fid 零残留）"
else
  bad "SH172-1 新铸单点漂移"
fi
# SH172-2 共享口径单点 + 种子自检：卫生口径
# enum 恰一、普查/回收解析各恰一、种子引用自
# 检断言与新铸集落账在位。
if [ "$(grep -c 'enum ScenarioAttachmentHygiene' "$BSCEN")" = 1 ] \
   && [ "$(grep -c 'static func census' "$BSCEN")" = 1 ] \
   && [ "$(grep -c 'static func reclaimedIds' "$BSCEN")" = 1 ] \
   && grep -q 'name: "fixture_refs_run_minted"' "$BSCEN" \
   && grep -q '"gcMinted"' "$BSCEN"; then
  ok "SH172-2 卫生口径单点 + 种子引用自检在位"
else
  bad "SH172-2 口径单点/自检漂移"
fi
# SH172-3 边界硬锁 + 对账入账面：步内边界断
# 言、run 级对账断言、GC 连带记行、引擎起点
# 普查、收尾三分入账各在位。
if grep -q 'name: "reclaim_within_hygiene_bounds"' "$BSCEN" \
   && grep -q 'name: "run_reclaim_accounting"' "$BSCEN" \
   && grep -q 'SCENARIO gc collateral' "$BSCEN" \
   && grep -q 'SCENARIO hygiene census' "$BSCEN" \
   && grep -q 'SCENARIO cleanup collateral' "$BSCEN" \
   && grep -q 'SCENARIO cleanup OUT-OF-BOUND' "$BSCEN"; then
  ok "SH172-3 边界硬锁 + 全 run/收尾对账入账面齐全"
else
  bad "SH172-3 边界/对账面缺失"
fi
# SH172-4 用例语义不变：GC 景既有断言面（独
# 有回收/共享保留/共享回收/待删保留/恢复完
# 整 + 种子/定删前置对照）逐名在位。
if grep -q 'own_attachment' "$BSCEN" \
   && grep -q 'shared_attachment' "$BSCEN" \
   && grep -q 'shared_attachment_reclaimed' "$BSCEN" \
   && grep -q 'pending_reference_retained' "$BSCEN" \
   && grep -q 'c_attachment' "$BSCEN" \
   && grep -q 'attachments_seeded' "$BSCEN" \
   && grep -q 'still_pending_before_commit' "$BSCEN" \
   && grep -q 'reclaim_diag_line' "$BSCEN"; then
  ok "SH172-4 GC 用例语义断言面不变"
else
  bad "SH172-4 GC 语义断言面漂移"
fi
echo "[173] 背景整面重构收官（fix_bg_bottom_band_5，用户 2026-11-30 17:36 总口径 + 17:45 填充规格：底部带区四代形态两度装机复现后整面重构——背景合成离开 SwiftUI 托管根、下沉 UIKit 层 MemoBackgroundLayerView（帧/铺满构造钉死、值应用命令式单点、合成后 BGBAND 自量测判读）；填充改 BgFillPolicy 两态（够高图等比填充逐值不变、不够高图只纵向拉伸、等比放大裁切不作回退、极端短缺 BGFILL extreme 记行报裁）；解码桶 4096 + 模糊半径按参考长边锚定（BG164-7/BG170 判据改判分账）；四代不入新架构者整组退役零残留（[164]/[168]/[169]/[171] 改判分账）；fix_bg_extreme_blur_band 扩判（用户 2026-11-30 18:04 (c) 案裁定 + 18:06 质感硬要求）：极端档（fy>2.5）改模糊延展带——本体等比居中不变形、缺口由图缘条带拉伸+追加模糊延展、交界羽化渐变掩码交叉淡化、自然度由 BGSEAM 渲染剖面阶跃判读（阈值 BgExtendPolicy.maxRowStep）；BG173-3/4/5 量面随迁、新增 BG173-6 延展结构锁）"
# BG173-1 UIKit 层结构 + SwiftUI 背景形态零
# 残留（负对照）：层类在位（UIView 子类）+
# 旧结构体/视觉层/托管根泛型三形全树零残留
# ——任一旧形态回潮即红。
if grep -q 'final class MemoBackgroundLayerView: UIView' "$IMGV" \
   && [ "$(grep -l 'struct MemoBackgroundView' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -l 'MemoBgVisualLayer' ./*.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -l 'UIHostingController<MemoBackgroundView>' ./*.swift | wc -l | tr -d ' ')" = 0 ]; then
  ok "BG173-1 UIKit 背景层结构（层类在位 + SwiftUI 背景形态零残留）"
else
  bad "BG173-1 背景层结构漂移"
fi
# BG173-2 值应用单点 + 触发面：TRANS 内
# bgView.apply( 恰一（只在 syncBackground
# 体内）+ syncBackground(editor, source: 调用
# 恰二（viewDidLoad 初值/变更合并跳）。改判
# 沿革（fix_bg_apply_instant）：0.9.87 的三触
# 发（初值/订阅 sink 内同步/viewWillAppear
# 重同步）装机四度不达——sink 内直读撞
# @Published willSet 发射得旧值、被 apply
# 成对值幂等吞掉，只剩出现支读到真值（「重
# 进才生效」本体）；根治 = 变更支改下一主轮
# 转合并跳读现值 + 出现支整支退役（掩盖路不
# 许在位，细锁在 [175] BA175），触发面随迁
# 三→二、判据本体（值应用单点）不变。
if [ "$(grep -c 'bgView.apply(' "$TRANS")" = 1 ] \
   && [ "$(grep -c 'syncBackground(editor, source:' "$TRANS")" = 2 ]; then
  ok "BG173-2 值应用单点（apply 恰一 + 同步两触发：初值/变更合并跳）"
else
  bad "BG173-2 值应用单点漂移"
fi
# BG173-3 运行时判读面：四判读行字面在位
# （BGAPPLY 在 IMGV、BGFILL 在 IMGV、BGBAND
# 在 TRANS、BGSEAM 在 TRANS——fix_bg_
# extreme_blur_band 扩）+ 底部条带采样面单
# 点（bottomStrip 定义在状态栏采样文件、
# TRANS 消费在位）——装机桥读判读的静态
# 前提，摘任一行即红。
if grep -q '"BGAPPLY trig=' "$IMGV" \
   && grep -q '"BGFILL fid=' "$IMGV" \
   && grep -q '"BGBAND bottom=' "$TRANS" \
   && grep -q '"BGSEAM maxstep=' "$TRANS" \
   && grep -q 'static func bottomStrip' MomentStatusBarPixel.swift \
   && grep -q 'StatusBarPixel.bottomStrip(' "$TRANS"; then
  ok "BG173-3 运行时判读面（BGAPPLY/BGFILL/BGBAND/BGSEAM + 底部采样面单点）"
else
  bad "BG173-3 判读面缺失"
fi
# BG173-4 强制铺满构造：背景段内子层帧钉点
# 两行（imageView/veilView 帧 = bounds）+
# 宿主帧钉点 + 填充判定消费（BgFillPolicy.
# resolve 在 IMGV）+ 模式→内容模式映射
# （三态 switch 三支 + 两内容模式赋值行 +
# 延展几何消费 BgExtendGeometry.resolve；
# 改判沿革 fix_bg_extreme_blur_band：旧三
# 元整行串随三态化退役、判据本体——映射摘
# 任一态即红——不变）——铺满回退布局协商
# 任一钉点缺位即红。
if echo "$BGSEG" | grep -q 'imageView.frame = bounds' \
   && echo "$BGSEG" | grep -q 'veilView.frame = bounds' \
   && grep -q 'bgView.frame = view.bounds' "$TRANS" \
   && echo "$BGSEG" | grep -q 'BgFillPolicy.resolve(' \
   && echo "$BGSEG" | grep -q 'case .fill:' \
   && echo "$BGSEG" | grep -q 'case .stretch:' \
   && echo "$BGSEG" | grep -q 'case .extend:' \
   && echo "$BGSEG" | grep -q 'imageView.contentMode = .scaleAspectFill' \
   && echo "$BGSEG" | grep -q 'imageView.contentMode = .scaleToFill' \
   && echo "$BGSEG" | grep -q 'BgExtendGeometry.resolve('; then
  ok "BG173-4 强制铺满构造（帧钉点齐 + 填充三态消费在位）"
else
  bad "BG173-4 铺满构造漂移"
fi
# BG173-5 填充判定表驱动：IMGCORE 与内嵌断
# 言体宿主 swiftc 编译真跑——够高图 fill/1
# （负对照：拉伸不误伤）/竖图 stretch 因子
# 精确/横图改判 extend + 极端标记（fix_bg_
# extreme_blur_band）/fy 恰 2.5 与两侧三
# 案/延展几何（等比居中/平铺/羽化重叠）/
# 剖面上界（羽化摊步 ≤ 阈值）/恰满边界
# fill/退化尺寸 fill——判定漂移必红。
BG173D=$(mktemp -d)
cat > "$BG173D/main.swift" <<'BGEOF'
import Foundation
var failures = 0
func check(_ c: Bool, _ n: String) {
    if !c { failures += 1; print("FAIL \(n)") }
}
func approx(_ a: Double, _ b: Double) -> Bool {
    abs(a - b) < 1e-9
}
let frame = CGSize(width: 393, height: 852)
let tall = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 3000),
    frameSize: frame)
check(tall.mode == .fill
    && approx(tall.verticalFactor, 1)
    && !tall.isExtreme, "tall fill")
let port = BgFillPolicy.resolve(
    imageSize: CGSize(width: 3000, height: 4000),
    frameSize: frame)
check(port.mode == .stretch
    && approx(port.verticalFactor, 852.0 / 524.0)
    && !port.isExtreme, "portrait stretch")
let land = BgFillPolicy.resolve(
    imageSize: CGSize(width: 4000, height: 3000),
    frameSize: frame)
check(land.mode == .extend
    && approx(land.verticalFactor, 852.0 / 294.75)
    && land.isExtreme, "landscape extend")
let exact = BgFillPolicy.resolve(
    imageSize: CGSize(width: 393, height: 852),
    frameSize: frame)
check(exact.mode == .fill
    && approx(exact.verticalFactor, 1),
    "exact fill")
let deg = BgFillPolicy.resolve(
    imageSize: CGSize(width: 0, height: 0),
    frameSize: frame)
check(deg.mode == .fill
    && approx(deg.verticalFactor, 1),
    "degenerate")
let f2 = CGSize(width: 400, height: 1000)
let atThr = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 1000),
    frameSize: f2)
check(atThr.mode == .stretch
    && approx(atThr.verticalFactor, 2.5)
    && !atThr.isExtreme, "fy==2.5 stretch")
let below = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 1001),
    frameSize: f2)
check(below.mode == .stretch
    && !below.isExtreme, "fy<2.5 stretch")
let above = BgFillPolicy.resolve(
    imageSize: CGSize(width: 1000, height: 999),
    frameSize: f2)
check(above.mode == .extend
    && above.isExtreme, "fy>2.5 extend")
let geo = BgExtendGeometry.resolve(
    imageSize: CGSize(width: 4000, height: 3000),
    frameSize: frame, feather: 36)
check(approx(Double(geo.bodyRect.width
        / geo.bodyRect.height), 4000.0 / 3000.0)
    && approx(Double(geo.bodyRect.minY),
        (852.0 - 294.75) / 2)
    && approx(Double(geo.topBandRect.minY), 0)
    && approx(Double(geo.bottomBandRect.maxY), 852)
    && approx(Double(geo.topBandRect.maxY
        - geo.bodyRect.minY), 36)
    && approx(Double(geo.bodyRect.maxY
        - geo.bottomBandRect.minY), 36),
    "extend geometry")
check(BgExtendPolicy.compositeStepBound(
        seamDelta: 0.5)
        <= BgExtendPolicy.maxRowStep
    && approx(BgExtendPolicy.compositeStepBound(
        seamDelta: 0.5), 0.5 / 36.0),
    "seam step bound")
print(failures == 0 ? "BGFILL_PASS" : "BGFILL_FAIL")
BGEOF
SWIFTC173=""
for c173 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c173" ] && [ -x "$c173" ]; then
    SWIFTC173="$c173"; break
  fi
done
if [ -n "$SWIFTC173" ] \
   && "$SWIFTC173" -O -o "$BG173D/fill_test" \
        "$IMGCORE" "$BG173D/main.swift" 2>"$BG173D/err.log" \
   && [ "$("$BG173D/fill_test" 2>/dev/null)" = "BGFILL_PASS" ]; then
  ok "BG173-5 填充判定表驱动全过（fill/stretch/extend/阈值两侧/几何/剖面上界/边界/退化）"
else
  bad "BG173-5 填充判定表驱动失败（swiftc=$SWIFTC173，详见编译/运行输出）"
  sed 's/^/    BG173-5: /' "$BG173D/err.log" | head -5
  "$BG173D/fill_test" 2>/dev/null | sed 's/^/    BG173-5: /' | head -5
fi
rm -rf "$BG173D"
# BG173-6 延展带结构（fix_bg_extreme_blur_
# band）：策略单点（BgExtendPolicy 在 IMG-
# CORE、四参数同点）+ 层内两延展视图与渐
# 变掩码对齐在位（BGSEG）+ 条带派生单点
# （extendStrips 在 MDEC）+ 纵向剖面采样面
# （verticalProfile 定义在状态栏采样文件、
# TRANS 消费在位）——派生/掩码/判读摘任
# 一环即红（负对照：摘 alignExtendMasks
# 调用行 → 本判红，本地实证）。
if grep -q 'enum BgExtendPolicy' "$IMGCORE" \
   && echo "$BGSEG" | grep -q 'extendTopView' \
   && echo "$BGSEG" | grep -q 'CAGradientLayer()' \
   && echo "$BGSEG" | grep -q 'alignExtendMasks(geometry:' \
   && grep -q 'static func extendStrips' "$MDEC" \
   && grep -q 'static func verticalProfile' MomentStatusBarPixel.swift \
   && grep -q 'StatusBarPixel.verticalProfile(' "$TRANS"; then
  ok "BG173-6 延展带结构（策略单点 + 条带派生 + 羽化掩码 + 剖面采样面）"
else
  bad "BG173-6 延展带结构漂移"
fi
# 组号改判（0.9.87 合流顺延）：FC 原 [173] → [174]——BG 线先合留 [173]，本组后合顺延；判据/锁值逐字不动，沿革另见 release_0.9.87.md 组号改判台账。

echo "[174] 聚焦请求认领硬化（fix_inline_math_enter_vanish：0.9.86 装机实报行内公式回车后渲染消失——定界 proven：core 分裂重解析往返保全（md.rs split_products_preserve_atomic_segs）与 splitBlock 数据面逐值保全，丢失环在焦点认领：拆块后新块视图首轮更新未入窗时 becomeFirstResponder 失败，而旧消费支丢弃返回值、无条件清 focusBlockId、源块滞留编辑态永不回 MD 预览分支；根治 = 认领收进 consumeFocusRequest 单点，成功才投递光标并清请求、失败记账 + 有界重试 + 入窗补认领，与 claimInitialFocus 的 0.9.48 硬化同口径；组号沿革：本线原编 [173] FC173、与先合的背景线 [173] BG173 撞号，0.9.87 合流按序顺延为 [174] FC174，判据与锁值本体逐字不动）"
# FC174-1 认领单点：定义恰一、调用四点（更
# 新消费支/递归重试/入窗钩经 attemptPending-
# FocusClaim/定义行）、入窗补认领定义+钩调用。
if [ "$(grep -c 'consumeFocusRequest(' "$ETEXT")" = 4 ] \
   && [ "$(grep -c 'attemptPendingFocusClaim(' "$ETEXT")" = 2 ] \
   && grep -q 'func consumeFocusRequest' "$ETEXT"; then
  ok "FC174-1 聚焦认领单点在位（定义+消费/重试/入窗三调用面）"
else
  bad "FC174-1 认领单点漂移"
fi
# FC174-2 成功校验 + 记账 + 负对照：返回值必
# 入账（let ok =）、Diag 认领行恰一；旧形态的
# 裸丢弃调用（行首 tv.becomeFirstResponder()）
# 零残留——回加即红。
if grep -q 'let ok = tv.becomeFirstResponder()' "$ETEXT" \
   && [ "$(grep -c 'EDIT focus claim' "$ETEXT")" = 1 ] \
   && [ "$(grep -cE '^[[:space:]]*tv\.becomeFirstResponder\(\)' "$ETEXT")" = 0 ]; then
  ok "FC174-2 认领成功校验 + Diag 记账在位（裸丢弃调用零残留）"
else
  bad "FC174-2 成功校验/记账漂移（裸丢弃调用回潮即红）"
fi
# FC174-3 有界重试 + 耗尽清账：attempt 计数
# 账（coordinator focusClaimFor/Attempts）、
# ≥3 耗尽支、成功/耗尽双路清账在位。
if grep -q 'if attempt >= 3' "$ETEXT" \
   && grep -q 'coordinator.focusClaimFor = nil' "$ETEXT" \
   && grep -q 'coordinator.focusClaimAttempts = 0' "$ETEXT"; then
  ok "FC174-3 有界重试（≤3）+ 耗尽清账在位"
else
  bad "FC174-3 重试/清账漂移"
fi
# FC174-4 落点投递等价：认领成功后的光标投
# 递仍走 utf16Offset 单点 + pendingCaret-
# Offset/focusCaretEnd 既有分支（行为等价锁）。
if grep -q 'EditorModel.utf16Offset' "$ETEXT" \
   && grep -q 'ed.focusCaretEnd' "$ETEXT" \
   && grep -q 'ed.pendingSelectionLength' "$ETEXT"; then
  ok "FC174-4 落点/选长投递口径不变"
else
  bad "FC174-4 落点投递漂移"
fi
echo "[175] 换图即时生效根治（fix_bg_apply_instant：0.9.84 出生即坏、0.9.85/0.9.86/0.9.87 三轮新造传播机制皆装机不达——本线全链实证定界：断点在承载订阅一环，bgValueSink 丢弃发布值、在 sink 内同步回读模型，而 @Published 在 willSet 发射、回读恒得变更前旧值（本仓 FontHub traitOverrideSink 同语义注释在案、背景 sink 独犯），syncBackground 以旧值调 apply、被其 (色, fid) 成对幂等账判「已应用」静默吞掉、无 BGAPPLY 行，只剩 viewWillAppear 出现支在 setter 落定后读到真值——与装机症状（每次慢一拍、重进即好）逐项吻合；前三轮的静态锁只查接线在位、不查流经值的时序，故全绿放行。根治 = 传播链收为一条：sink 只置合并门、同步跳下一主轮转以模型现值经 syncBackground 单点直达层（触发面二：initial/change，BG173-2 改判分账）；出现支整支退役（掩盖路）；apply 去记忆化——成对值账退役、分流只认工作同一性 boundFid、每次全量重申静态面；BGAPPLY 扩全账（trig + fid/色值 + via 派生来源）；真实路径防回归 = 桥场景 bg_apply_instant（在席编辑器经选图落值入口连换三图三态、全程不关编辑器、判读面 + 账面双断、窗口内 trig=initial 零容忍）+ 判读面 editor.background）"
# BA175-1 变更链时序结构（本线断点本体锁）：
# armBgChangeSync 段内合并门 + 主轮转跳在位；
# sink 本体（段首至 DispatchQueue.main.async
# 行）零 syncBackground 直调——回改 sink 内同
# 步即红（负对照：本地实证）。
BACHG=$(awk '/func armBgChangeSync/{f=1} f{print} /DispatchQueue.main.async/{if(f) exit}' "$TRANS")
BAHOP=$(sed -n '/private func armBgChangeSync/,/override func viewDidLoad/p' "$TRANS")
if echo "$BAHOP" | grep -q 'bgSyncPending' \
   && echo "$BAHOP" | grep -q 'bgChainAlive' \
   && echo "$BAHOP" | grep -q 'DispatchQueue.main.async' \
   && ! echo "$BACHG" | grep -q 'syncBackground(editor'; then
  ok "BA175-1 变更链时序（合并门 + 下一主轮转读现值；sink 内零直调同步）"
else
  bad "BA175-1 变更链时序漂移（sink 内直读同步回潮即红）"
fi
# BA175-2 出现支退役（负对照）：编辑承载
# viewWillAppear 段（首个出现钩至首个消失钩）
# 零 syncBackground + beginSurface 本职保留
# ——重加出现重同步即红（掩盖路不许回潮）。
BAVWA=$(awk '/override func viewWillAppear/{f=1} f{print} /override func viewDidDisappear/{if(f) exit}' "$TRANS")
if ! echo "$BAVWA" | grep -q 'syncBackground' \
   && echo "$BAVWA" | grep -q 'beginSurface'; then
  ok "BA175-2 出现支退役（viewWillAppear 零背景重同步 + 状态栏面登记保留）"
else
  bad "BA175-2 出现重同步回潮或状态栏面登记漂移"
fi
# BA175-3 apply 去记忆化：层段内 hasApplied
# 零残留（负对照）+ boundFid 工作同一性 +
# source 入参 + via 词表（cache/settled/
# inflight 派生来源）+ 旧账格式全树零残留。
if ! echo "$BGSEG2" | grep -q 'hasApplied' \
   && echo "$BGSEG2" | grep -q 'private var boundFid' \
   && echo "$BGSEG2" | grep -q 'source: String' \
   && echo "$BGSEG2" | grep -q 'via=cache' \
   && echo "$BGSEG2" | grep -q '"settled"' \
   && echo "$BGSEG2" | grep -q '"inflight"' \
   && ! grep -q '"BGAPPLY fid=' "$IMGV"; then
  ok "BA175-3 apply 去记忆化（成对值账退役 + boundFid 分流 + BGAPPLY 全账格式）"
else
  bad "BA175-3 apply 记忆账回潮或全账格式漂移"
fi
# BA175-4 真实路径场景 + 判读面接线：场景步
# 表在 BSCEN（落值入口 = 选图回调同点 setBg
# Image + 选色提交 applyBgSheetColor + 判读
# 面轮询 + trig=initial 零容忍断言）、判读面
# 注册/注销在 TRANS（属主制）。
if grep -q 'func bgApplyInstantSteps' "$BSCEN" \
   && grep -q 'ed.setBgImage(fid)' "$BSCEN" \
   && grep -q 'ed.applyBgSheetColor(' "$BSCEN" \
   && grep -q 'no_reentry_heal' "$BSCEN" \
   && grep -q '"editor.background"' "$TRANS" \
   && grep -q 'bgSurfaceOwner' "$TRANS" \
   && grep -q 'UITestRegistry.shared.unregister' "$TRANS"; then
  ok "BA175-4 真实路径场景 bg_apply_instant + editor.background 判读面接线"
else
  bad "BA175-4 场景/判读面接线缺失"
fi
# BA175-5 链与层同寿：收口点落存活标志（待
# 行合并跳让行）+ 订阅摘除在位。
if grep -q 'bgChainAlive = false' "$TRANS" \
   && grep -q 'bgValueSink = nil' "$TRANS"; then
  ok "BA175-5 变更链收口（存活标志落 + 订阅摘除）"
else
  bad "BA175-5 变更链收口漂移"
fi

echo "[176] 公式渲染链判读面 + 认领确定性 + 快照看门狗（fix_math_render_chain：0.9.87 装机实报点完成（Done）后行内公式完全没有任何渲染效果，而编辑→预览→出图全链零 Diag 记行、零场景覆盖，前三轮在此段盲修；定界 proven：core 分类/解析已被测试锁死（gate(\$x\$)==Rich、dump==P[M(x,false)]）、认领账全数 ok=1 但恒 try=3（前两拍烧在未入窗视图上）、失败形态与「entry 从未被请求 / 在飞回调丢失恒 pending」两形态在旧记行面下不可分；根治 = 全链永久记行（md enter/leave/branch + MD parse + MATH inline queued/ready/failed/timeout + textgroup attach）+ peek 无副作用判读面（行面 branch/math 状态）+ 认领入窗门（未入窗不投递不计尝试、入窗钩因果交付）+ 快照看门狗（6s 强制失败收口、停滞可判读）+ 真实路径场景 math_render_roundtrip（对照五态 + Done/回车/斜杠三路）；组号沿革：本线基线 6d87de28 现行末组 [174]、顺编 [175]，与同车 bg-apply 线 [175] BA175 撞号——0.9.88 组版定号顺延 [176]（MR176），判据锁值不动）"
# MR176-1 全链记行齐备：迁移三面（enter/
# leave/branch）+ 解析面 + 成像两行 + 换串行。
# 改判沿革（refactor_math_jsc_svg §3.6）：
# queued/ready 记行随 store 迁出，目标文件
# 由 $MDVIEWS 改指 $MSTORE，锁值不动。
if grep -q 'EDIT md enter' "$EMODEL" \
   && grep -q 'EDIT md leave' "$ETEXT" \
   && grep -q 'EDIT md branch' "$EVIEW" \
   && grep -q 'MD parse' "$EMODEL" \
   && grep -q 'MATH inline queued' "$MSTORE" \
   && grep -q 'MATH inline ready' "$MSTORE" \
   && grep -q 'MD textgroup attach' "$MDVIEWS"; then
  ok "MR176-1 渲染链记行齐备（迁移/解析/成像/换串）"
else
  bad "MR176-1 渲染链记行缺件"
fi
# MR176-2 认领入窗门（机制锁 + 序锁）：两认
# 领单点内 window 守卫须在 becomeFirst-
# Responder 之前（未入窗不投递构造锁）；守
# 卫后移/摘除即红（负对照：删 guard 行 →
# 序判失败，本地实证见报告）。
SEGC175=$(awk '/private func consumeFocusRequest/{f=1} f{print} f&&/^    }$/{exit}' "$ETEXT")
SEGI175=$(awk '/private func claimInitialFocus/{f=1} f{print} f&&/^    }$/{exit}' "$ETEXT")
G175=$(printf '%s' "$SEGC175" | grep -n 'guard tv.window != nil' | head -1 | cut -d: -f1)
B175=$(printf '%s' "$SEGC175" | grep -n 'becomeFirstResponder' | head -1 | cut -d: -f1)
if [ -n "$G175" ] && [ -n "$B175" ] \
   && [ "$G175" -lt "$B175" ] \
   && printf '%s' "$SEGI175" | grep -q 'guard tv.window != nil'; then
  ok "MR176-2 认领入窗门在位（两单点守卫先于投递）"
else
  bad "MR176-2 入窗门漂移（consume guard=$G175 deliver=$B175）"
fi
# MR176-3 作业看门狗 + reason 集改判
# （refactor_math_jsc_svg §3.6/E4）：看门
# 狗机制随 store 迁出保留（jobWatchdog +
# timeout 记行 + 强制收口）；reason 集由旧
# 快照链 {measure, nav, snapshot, capture}
# 整替为新链 {mjx, raster, blank, timeout,
# jscinit} 五值在 $MSTORE 全在位；摘看门狗
# 或摘任一 reason 即红。
if grep -q 'jobWatchdog' "$MSTORE" \
   && grep -q 'MATH inline timeout' "$MSTORE" \
   && grep -q 'reason: "timeout"' "$MSTORE" \
   && grep -q '"mjx"' "$MSTORE" \
   && grep -q '"raster"' "$MSTORE" \
   && grep -q '"blank"' "$MSTORE" \
   && grep -q '"jscinit"' "$MSTORE"; then
  ok "MR176-3 作业看门狗 + 失败 reason 五面在位"
else
  bad "MR176-3 看门狗/reason 漂移"
fi
# MR176-4 peek 判读面 + 行面键：peek 定义
# （随 store 迁出改指 $MSTORE，refactor_
# math_jsc_svg §3.6）、mdMathSurfaceState
# （含 unrequested 态）、行面 branch/math
# 状态与 beginMdEdit 动作。
if grep -q 'func peek(' "$MSTORE" \
   && grep -q 'func mdMathSurfaceState' "$EMODEL" \
   && grep -q 'unrequested' "$EMODEL" \
   && grep -q '"branch": { mdBranch }' "$EVIEW" \
   && grep -q '"beginMdEdit": { _ in' "$EVIEW"; then
  ok "MR176-4 peek 判读面 + 行面 branch/math/beginMdEdit 在位"
else
  bad "MR176-4 判读面漂移"
fi
# MR176-5 分支单源：mdBranch 定义恰一、
# rowMain 消费 mdBranch == "preview"、旧行
# 内联四条件零残留（focusBlockId != 形态在
# EVIEW 恒 0）；判据再分叉即红。
if [ "$(grep -c 'private var mdBranch' "$EVIEW")" = 1 ] \
   && grep -q 'mdBranch == "preview"' "$EVIEW" \
   && [ "$(grep -c 'editor.focusBlockId != block.id' "$EVIEW")" = 0 ]; then
  ok "MR176-5 MD 分支单源（定义恰一 + 旧内联判据零残留）"
else
  bad "MR176-5 分支单源漂移"
fi
# MR176-6 真实路径场景在册：目录注册 +
# .math 夹具 + 场景本体 + 三路步名。
if grep -q 'name: "math_render_roundtrip"' "$UITEST" \
   && grep -q 'fixture: .math' "$UITEST" \
   && grep -q 'case math' "$UITEST" \
   && grep -q 'enum UITestScenarioMathRender' "$UITEST" \
   && grep -q 'claim_first_try' "$UITEST"; then
  ok "MR176-6 math_render_roundtrip 场景 + .math 夹具在册"
else
  bad "MR176-6 场景/夹具缺件"
fi
echo "[177] 实况活动全链排查收口（fix_live_activity_chain_audit：用户 2026-11-30 全链复核——调度/内容/生命周期三环逐环对账设计真值（impl_ios_entitlements_liveops §五 + LA165 调度改判）；查实两缺口本批根治：① 设计 §5.5 relevanceScore 50 三处 ActivityContent 全漏写（内容整体替换口径下漏写即回落 0）→ 常量单点 + start/update/end 同值写入；② 系统侧结束（用户划掉/系统回收）全仓无观察面、账面恒假（更新打空靶、驻留 live= 误报、桥活动被划掉后只 refresh 空靶不再现）→ activityStateUpdates 观察 + reconcileSystemEnded 收敛单点 + 调度纯核心 externalEnded 清账；组号沿革：本线自编 [173] LA177，0.9.87 组版三线（BG/FC/极端延展）已先行占用 [173] 起组号，本组随其后组版按合流序顺延、锁值/判据一字不动；0.9.88 组版定号 [177] LA177）"
# LA177-1 系统侧结束调度行为表驱动：Moment
# LiveActivity.swift 与内嵌断言体以宿主 swiftc
# 编译运行——externalEnded 在位清账（返 true、
# 在飞保留、收尾照常、无幻影 end/不落窗）、
# 被划掉后新工作重新 start 且静默窗收口照
# 常、窗内被收走清窗；负对照：从未在位时
# externalEnded 恒 false 且状态零变化（自家
# end 的状态回声不重复记账）。变异负对照
# （externalEnded 空转）实测恰红 6 条（本线
# 报告 §五）。
LA177D=$(mktemp -d)
cat > "$LA177D/main.swift" <<'LAEOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
let t0 = Date(timeIntervalSince1970: 2_000_000)

var idle = BridgeLiveScheduler()
check(idle.externalEnded() == false,
      "external end when inactive is false")
check(!idle.active && idle.inFlight == 0
      && idle.lastWorkEndAt == nil,
      "inactive state untouched")

var s = BridgeLiveScheduler()
check(s.workBegan(label: "scenarios_run")
      == .start(trigger: "scenarios_run"),
      "work starts")
check(s.workBegan(label: "scenario:gc")
      == .refresh(label: "scenario:gc"),
      "overlap refreshes")
check(s.externalEnded() == true,
      "external end reports was-active")
check(!s.active && s.inFlight == 2,
      "active cleared, in-flight preserved")
check(s.workEnded(now: t0) == .none,
      "ended still bookkeeps")
check(s.workEnded(now: t0) == .none
      && s.lastWorkEndAt == nil,
      "no window after external end")
check(s.tick(now: t0.addingTimeInterval(3600))
      == .none, "no phantom end from tick")

check(s.workBegan(label: "app_state")
      == .start(trigger: "app_state"),
      "next work re-starts after external end")
_ = s.workEnded(now: t0)
check(s.tick(now: t0.addingTimeInterval(5.0))
      == .end(reason: .idleTimeout),
      "idle end still works after re-start")

var w = BridgeLiveScheduler()
_ = w.workBegan(label: "diag_tail")
_ = w.workEnded(now: t0)
check(w.externalEnded() == true,
      "external end inside window")
check(w.tick(now: t0.addingTimeInterval(60))
      == .none, "window cleared, tick none")
check(w.sessionEnded() == .none,
      "session end after external is none")

if failures == 0 {
    print("LIVE_EXT_PASS")
} else {
    print("LIVE_EXT_FAIL \(failures)")
    exit(1)
}
LAEOF
SWIFTC173=""
for c173 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c173" ] && [ -x "$c173" ]; then
    SWIFTC173="$c173"; break
  fi
done
if [ -n "$SWIFTC173" ] \
   && "$SWIFTC173" -O -o "$LA177D/ext_test" \
        "$LACT" "$LA177D/main.swift" 2>"$LA177D/err.log" \
   && [ "$("$LA177D/ext_test" 2>/dev/null)" = "LIVE_EXT_PASS" ]; then
  ok "LA177-1 系统侧结束调度表驱动全过（清账/在飞保留/无幻影 end/再 start/负对照）"
else
  bad "LA177-1 系统侧结束调度表驱动失败（swiftc=$SWIFTC173，详见编译/运行输出）"
  sed 's/^/    LA177-1: /' "$LA177D/err.log" | head -5
  "$LA177D/ext_test" 2>/dev/null | sed 's/^/    LA177-1: /' | head -5
fi
rm -rf "$LA177D"
# LA177-2 系统侧结束接线锁：状态观察恰一处
# （activityStateUpdates）、收敛单点定义一 +
# 调用二（观察回调 + 主线程兜底转发）、纯核
# 心 externalEnded 定义一 + 壳层调用一、
# reason=system 行在位。
if [ "$(grep -c 'activityStateUpdates' "$LIVEOPS")" = 1 ] \
   && [ "$(grep -c 'reconcileSystemEnded' "$LIVEOPS")" = 3 ] \
   && [ "$(grep -c 'func externalEnded' "$LACT")" = 1 ] \
   && [ "$(grep -c 'bridgeScheduler.externalEnded()' "$LIVEOPS")" = 1 ] \
   && has 'BRIDGE live end reason=system' "$LIVEOPS"; then
  ok "LA177-2 系统侧结束观察 + 收敛单点 + 调度清账接线"
else
  bad "LA177-2 系统侧结束接线漂移（activityStateUpdates=$(grep -c 'activityStateUpdates' "$LIVEOPS") reconcile=$(grep -c 'reconcileSystemEnded' "$LIVEOPS"))"
fi
# LA177-3 relevanceScore 定值锁（设计 §5.5）：
# 常量单点 50 恰一、三处 ActivityContent 同
# 值写入恰三（start/update/end——漏一处即在
# 内容整体替换下回落 0，本线变异负对照实测
# 摘一处恰红，见报告 §五）。
if [ "$(grep -c 'static let relevanceScore: Double = 50' "$LIVEOPS")" = 1 ] \
   && [ "$(grep -c 'Self.relevanceScore' "$LIVEOPS")" = 3 ]; then
  ok "LA177-3 relevanceScore 50 单点 + 三处同值写入"
else
  bad "LA177-3 relevanceScore 写入漂移（常量=$(grep -c 'static let relevanceScore' "$LIVEOPS") 写入=$(grep -c 'Self.relevanceScore' "$LIVEOPS"))"
fi
echo "[178] 会话驻留层（fix_img_skeleton_audit：0.9.87 真机复报图片块进笔记闪骨架——全链定罪 proven：共享解码缓存 96MB 装不下图篇整集（12–16 fid × 2048 桶 ≤12.6MB ≈ 150–200MB）、NSCache 逐出无保证（真机 4.5 分钟逐出 160 次、两篇交替互冲），行首帧同步直达只认内存命中（0.9.69 决策点）→ 整集级闪占位；Web 等价面 MEDIA_URL_CACHE 进程级无上限、已解析恒同步直达。根治 = MediaDecode 会话驻留层：在席篇 fid 集经 EditorModel init/deinit 登记/注销、三解析汇合点回填强持（成本封顶 pinCostLimit 256MB 按真机图篇分布定容）、探针先驻留后共享缓存、面加载对未收口兴趣键挂等共用预热解析（via=pin）、IMG present 逐面判读行（via/ms/sync）永久在位；组号沿革：本线基于 0.9.87 基线（组至 [174]）编 [175]，与 0.9.88 已发的 BA175/MR176/LA177 撞号，0.9.89 组版定号顺延 [178]（SK178），判据锁值不动）"
# SK178 机制锁（全为结构/接线判据、负对照见
# 报告 §五：摘 begin 调用/摘探针驻留查/摘
# deinit 任一 → 本组恰红）：
# 1 驻留层五件定义各恰一 + 成本令牌恰一；
# 2 回填汇合点：notePinned( 全文恰 5（定义 1
#   + 收编 1 + 解码/磁盘/光栅三汇合 3）；
# 3 探针两层：probeImage 定义恰一、cached-
#   Image 转调它、探针段内查 pinImages；
# 4 失效同步：evictAll 段清驻留图、prime 段
#   pinRemove、内存警告订阅字面恰一；
# 5 会话接线：init 段 begin 恰一且序在
#   prefetch 前、deinit 段 end 恰一；
# 6 挂等接线：loader 段 pinPending/pinWait
#   各恰一、prefetch 段 pinSettle 收口恰一；
# 7 判读面：IMG present 源字面恰二（同步/
#   异步各一）、resolvedVia/syncDirect 声
#   明各恰一；注册面 via 键（图面 ≥2、图文
#   ≥1）；
# 8 场景与夹具：目录名恰一、.mediaBig 接线
#   ≥3、场景 enum 引用形态由 B25-11 普查锁。
SK178OUT=$(python3 - "$MDEC" "$EMODEL" "$IMGV" "$BVIEWS" "$UITEST" "$IMGCORE" <<'PYEOF'
import sys
md = open(sys.argv[1]).read()
em = open(sys.argv[2]).read()
iv = open(sys.argv[3]).read()
bv = open(sys.argv[4]).read()
ut = open(sys.argv[5]).read()
il = open(sys.argv[6]).read()
bad = []
def chk(name, cond, detail=""):
    print(("SK178 OK " if cond else "SK178 FAIL ")
          + name + (" " + detail if detail else ""))
    if not cond:
        bad.append(name)
for fn in ["pinSessionBegin", "pinSessionEnd",
           "pinPending", "pinWait", "pinSettle"]:
    chk("def_" + fn,
        md.count("static func " + fn) == 1,
        "count=%d" % md.count("static func " + fn))
chk("pinCostLimit",
    il.count("pinCostLimit") == 1
    and "256 * 1024 * 1024" in il)
chk("notePinned_funnels",
    md.count("notePinned(") == 5,
    "count=%d" % md.count("notePinned("))
chk("probe_def", md.count(
    "static func probeImage(") == 1)
ci = md.find("static func cachedImage(")
chk("cachedImage_via_probe",
    ci >= 0 and "probeImage(" in md[ci:ci + 400])
pi = md.find("static func probeImage(")
chk("probe_checks_pin",
    pi >= 0 and "pinImages[ck]" in md[pi:pi + 700])
ev = md.find("static func evictAllDecoded()")
chk("evict_clears_pin",
    ev >= 0 and "pinImages.removeAll"
    in md[ev:ev + 700])
pr = md.find("static func prime(")
chk("prime_pin_remove",
    pr >= 0 and "pinRemove(cacheKey:"
    in md[pr:pr + 900])
chk("memory_warning",
    md.count("didReceiveMemoryWarning"
             "Notification") == 1)
i0 = em.find("init(item: MemoItem, "
             "library: Library) {")
i1 = em.find("/// 空段落节点", i0)
init_seg = em[i0:i1] if i0 >= 0 and i1 > i0 else ""
chk("init_begin_once",
    init_seg.count("pinSessionBegin(") == 1)
chk("init_begin_before_prefetch",
    0 <= init_seg.find("pinSessionBegin(")
    < init_seg.find(
        "MediaDecode.prefetch(fileIds: pfIds"))
d0 = em.find("deinit {")
chk("deinit_end_once",
    d0 >= 0 and em[d0:d0 + 300].count(
        "pinSessionEnd(") == 1)
chk("loader_pin_wait",
    md.count("pinPending(") == 2
    and md.count("pinWait(") == 2,
    "pending=%d wait=%d" % (md.count("pinPending("),
                            md.count("pinWait(")))
pf = md.find("static func prefetch(")
# 收口字面改判（feat_media_scheduling
# [205]）：pinSettle 随驻留键泛化改源键
# 形，两 prefetch（fid 形/源键形）各一
# 收口——判据由「fid 形字面恰一」改「源
# 键形收口恰二」，收口单点性不降。
chk("prefetch_settle",
    pf >= 0 and ev > pf and md[pf:ev].count(
        "pinSettle(sources:") == 2)
chk("present_lines",
    md.count('"IMG present ') == 2,
    "count=%d" % md.count('"IMG present '))
chk("loader_fields",
    md.count("private(set) var resolvedVia") == 1
    and md.count("private(set) var syncDirect")
    == 1)
chk("face_via_keys",
    iv.count('"via":') >= 2
    and bv.count('"via":') >= 1,
    "iv=%d bv=%d" % (iv.count('"via":'),
                     bv.count('"via":')))
chk("scene_catalog",
    ut.count('"image_bigset_pin_direct"') == 1
    and ut.count(".mediaBig") >= 3,
    "mediabig=%d" % ut.count(".mediaBig"))
sys.exit(1 if bad else 0)
PYEOF
)
SK178CODE=$?
echo "$SK178OUT" | sed 's/^/  /'
if [ "$SK178CODE" = 0 ]; then
  ok "SK178 会话驻留层机制锁全过（驻留五件/回填汇合/探针两层/失效同步/会话接线/挂等/判读面/场景夹具）"
else
  bad "SK178 会话驻留层机制锁漂移（见上 SK178 行）"
fi
echo "[179] 首页滚动性能线（fix_home_scroll_perf，用户 2026-11-30 19:47 全面排查令 + 19:50 纠偏 + 19:51 规模扩围 + 19:54 原生≥Web 立标：量测先行——帧量测器 + 帧内工作分桶（顿帧当窗归因，采样只作线索不作结论）；结构根治三件——距顶量拆独立对象 + 页眉抽子视图（订阅粒度收敛、ListView body 退出滚动关键路径）、liveMemo 索引化（每行 O(N) 线性扫→O(1)）、卡面派生有界缓存（封面探针/摘要/标签/时间戳按内容键命中）；状态栏面只装量测不改行为（翻转判定与时机逐字不动、效果锁定只许等价更优）；规模量测景 home_scroll_perf（13/100/1000 三档 + 定距驱动 + flip 序列 A/B 账）；构建基数随两新文件 62→64 全册改判（计数锁 30 处 + 遍数文 37 处，DT46-6 集合对账派生自动跟随、FontHub 名集增 HomeFloatingHeader）；组号沿革：本线在 0.9.87 基线编 [175]，与 0.9.88 已发的 BA175/MR176/LA177 撞号，0.9.89 组版定号顺延 [179]（SP179），判据与锁值逐字不动）"
# SP179-1 帧量测器在位：类（NSObject，CADisplay-
# Link target 前提）+ 会话/长帧两行式 + 强制会话
# 双口（场景取数面）。
if grep -q 'final class ScrollFrameMeter: NSObject' "$HPERF" \
   && grep -q '"SCROLLPERF session src=' "$HPERF" \
   && grep -q '"SCROLLPERF frame ms=' "$HPERF" \
   && grep -q 'func beginForcedSession' "$HPERF" \
   && grep -q 'func endForcedSession' "$HPERF"; then
  ok "SP179-1 帧量测器在位（会话汇总 + 长帧构成 + 强制会话取数）"
else
  bad "SP179-1 帧量测器漂移"
fi
# SP179-2 分桶接线全点：五桶各归其位（引擎判
# 定 sbEval / 带采样 sbSample / 图片送达
# imgMain / 距顶发布 publish / 行派生 rows 恰
# 二（listRows + rowSyncSignature 包装）/ 卡
# 派生 card 在缓存未命中段）——摘任一桶即红。
if grep -q '"sbEval"' MomentStatusBarEngine.swift \
   && grep -q '"sbSample"' MomentStatusBarPixel.swift \
   && grep -q '"imgMain"' MomentMediaDecode.swift \
   && grep -q 'measure("publish")' "$HOMEF" \
   && [ "$(grep -c 'measure("rows")' "$HOMEF")" = 2 ] \
   && grep -q 'measure("card")' "$HPERF"; then
  ok "SP179-2 分桶接线全点（sbEval/sbSample/imgMain/publish/rows×2/card）"
else
  bad "SP179-2 分桶接线缺位"
fi
# SP179-3 订阅粒度拆分 + 负对照：NavState 旧
# @Published scrollOffset 零残留、独立对象在
# 位、页眉子视图只观察该对象、两 compact 打
# 点钩随迁（HHDR 恰二、HOMEF 零残留——回加
# 或复制回即红）。
if [ "$(grep -c '@Published var scrollOffset' "$HOMEF")" = 0 ] \
   && grep -q 'let scroll = HomeScrollOffset()' "$HOMEF" \
   && grep -q 'final class HomeScrollOffset: ObservableObject' "$HHDR" \
   && grep -q '@ObservedObject var scroll: HomeScrollOffset' "$HHDR" \
   && grep -q 'HomeFloatingHeader(' "$HOMEF" \
   && [ "$(grep -c 'APP home compact' "$HHDR")" = 2 ] \
   && [ "$(grep -c 'APP home compact' "$HOMEF")" = 0 ]; then
  ok "SP179-3 距顶量独立对象 + 页眉子视图 + 打点钩随迁（旧发布零残留）"
else
  bad "SP179-3 订阅粒度拆分漂移"
fi
# SP179-4 行回查索引 + 负对照：liveMemo 走
# memosVersion 懒重建字典、旧线性扫形态零残
# 留（回加即红）。
if grep -q 'final class MemoIndexStore: ObservableObject' "$HOMEF" \
   && grep -q 'memoIndexStore.byId\[id\]' "$HOMEF" \
   && [ "$(grep -c 'library.memos.first { $0.id == id }' "$HOMEF")" = 0 ]; then
  ok "SP179-4 liveMemo 索引化（O(1) 查 + 线性扫零残留）"
else
  bad "SP179-4 行回查索引漂移"
fi
# SP179-5 卡派生有界缓存：缓存类 + 键构成
# （manifestVersion 入键）+ 容量帽 600；调用
# 面 ≥7 行；卡面直接 coverPair 调用零残留
# （HOMEF 内 coverPair( 恰二 = 定义 + 自检锚
# 状态闭包的快照读，非渲染路径）。
if grep -q 'final class HomeCardDerivations' "$HPERF" \
   && grep -q 'library.manifestVersion' "$HPERF" \
   && grep -q 'private let cap = 600' "$HPERF" \
   && [ "$(grep -c 'HomeCardDerivations.shared' "$HOMEF")" -ge 7 ] \
   && [ "$(grep -c 'coverPair(' "$HOMEF")" = 2 ]; then
  ok "SP179-5 卡派生有界缓存（键含清单版本 + 帽 600 + 卡面直调零残留）"
else
  bad "SP179-5 卡派生缓存漂移"
fi
# SP179-6 两新文件构建接线（SD141-5 同式）：
# 各 69 遍 + 自有 .o ×2 + primary 在位。
if [ "$(grep -c 'MomentHomePerf.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'homeperf.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentHomePerf.swift"' "$SH" \
   && [ "$(grep -c 'MomentHomeHeader.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'homeheader.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentHomeHeader.swift"' "$SH"; then
  ok "SP179-6 新文件构建接线（69 遍 + homeperf.o/homeheader.o ×2 + primary）"
else
  bad "SP179-6 构建接线漂移（HPERF=$(grep -c 'MomentHomePerf.swift' "$SH") HHDR=$(grep -c 'MomentHomeHeader.swift' "$SH"))"
fi
# SP179-7 规模量测景在册 + 分级诚实锁：
# frameMetrics=proven 仅限程序化口径、
# gestureFeel 恒 unknown（真手指口径不许冒
# 充）、coldLoad 恒 inferred——改判任一即红。
if grep -q '"home_scroll_perf"' "$BSCEN" \
   && grep -q 'homeScrollPerfSteps' "$BSCEN" \
   && grep -q '"frameMetrics": "proven"' "$BSCEN" \
   && grep -q '"gestureFeel": "unknown"' "$BSCEN" \
   && grep -q '"coldLoad": "inferred"' "$BSCEN"; then
  ok "SP179-7 性能景在册（分级诚实锁：手感 unknown/冷启 inferred）"
else
  bad "SP179-7 性能景注册/分级漂移"
fi
# SP179-8 状态栏行为等价锁：判定面逐字不动
# 的静态前提——flip 记行本体在位、armSettle
# 调用恰三（基线值）、采样节流常量在位；本
# 线在引擎/采样两文件只许增量测行（sbEval/
# sbSample 桶，SP179-2 守）。
if grep -q '"STATUSBAR flip surface=' MomentStatusBarEngine.swift \
   && [ "$(grep -c 'armSettle()' MomentStatusBarEngine.swift)" = 3 ] \
   && grep -q '"sbSample"' MomentStatusBarPixel.swift; then
  ok "SP179-8 状态栏判定面未动（flip 行 + armSettle 恰三 + 仅增量测）"
else
  bad "SP179-8 状态栏判定面漂移"
fi
echo "[180] 行内公式呈现末环根治（fix_math_display_link：0.9.88 真机实报斜杠插入行内公式回车后整行空白、回首页重进仍空白，状态链 leave/parse/queued/ready/branch 全绿——定罪（排除法）：重进冷挂载首帧即同步消费 ready 构建附件串、不经失效传播仍空白 ⇒ 失效链无罪、bounds 有实测值无罪，断点 = 快照图本身无墨：旧产图机制 didFinish 即快照、ready 不验内容，离屏（-4000）未绘制的空白捕获与真图同路 certify 成 ready；根治 = 整机制替换两件：① 产图验证式收口（在窗内底层 alpha 0 承载 + 绘制等待递增重拍 + ink 墨迹验证、ready 只经验证点写入、空白终败 reason=blank 落红码）② 呈现失效下沉承载（Coordinator 直订 store 终态经单点 swap 交付、MdSegsView @ObservedObject 观察链退役删除、表格单元格同得）；留痕 = MD build 构建行 + attach via 分面 + ready ink 入账 + 行面 display 键（活承载实态注册表）；场景升格 = 斜杠路第一优先 + 各路独立门禁 + 重进格 + disp 期望按产品原文（含字面换行、断言侧裁定）；组号沿革：本线自编 [178]，0.9.89 组版在他线已占 [178]/[179]、0.9.90 组版定号顺延 [180]、锁值/判据一字不动）"
# MD180-1 承载直达交付（机制锁）：Coordina-
# tor 直订 store $version + via=store 换串 +
# swap 单点（attributedText 赋值点恰二 =
# makeUIView 首设 + swap，updateUIView 无自
# 有赋值）；摘订阅/旁路 swap 即红。
if grep -q 'func attach(to tv' "$MDVIEWS" \
   && grep -q '\$version' "$MDVIEWS" \
   && grep -q 'via: "store"' "$MDVIEWS" \
   && [ "$(grep -c 'static func swap' "$MDVIEWS")" = 1 ] \
   && [ "$(grep -c 'tv.attributedText = attr' "$MDVIEWS")" = 2 ]; then
  ok "MD180-1 承载直达交付（Coordinator 直订 + swap 单点）"
else
  bad "MD180-1 直达交付漂移（swap=$(grep -c 'static func swap' "$MDVIEWS") assign=$(grep -c 'tv.attributedText = attr' "$MDVIEWS"))"
fi
# MD180-2 旧观察链退役（零残留锁）：MdSegs-
# View 的 mathStore 观察全文件零残留——观察
# 链回潮（重加 @ObservedObject）即红。
if [ "$(grep -c 'mathStore' "$MDVIEWS")" = 0 ]; then
  ok "MD180-2 MdSegsView 观察链退役零残留"
else
  bad "MD180-2 观察链残留（mathStore=$(grep -c 'mathStore' "$MDVIEWS"))"
fi
# MD180-3 验证式收口（ink 门）改判
# （refactor_math_jsc_svg §3.6/E3）：ink
# 门随 store 迁出保留于 $MSTORE——inkPixels
# + blank 记行/reason + ready 行 ink 入账；
# 旧捕获腿 captureAttempt 随快照链退役删
# 除；离屏放置代码形（x: -4000）于 $MDVIEWS
# 零残留保留。摘 ink 门或离屏回潮即红。
if grep -q 'static func inkPixels' "$MSTORE" \
   && grep -q 'if ink > 0' "$MSTORE" \
   && grep -q 'MATH inline blank' "$MSTORE" \
   && grep -q 'reason = "blank"' "$MSTORE" \
   && grep -q 'ink=\\(ink)' "$MSTORE" \
   && [ "$(grep -c 'x: -4000' "$MDVIEWS")" = 0 ]; then
  ok "MD180-3 验证式收口（ink 门 + 栅格验墨）"
else
  bad "MD180-3 ink 门漂移（x:-4000=$(grep -c 'x: -4000' "$MDVIEWS"))"
fi
# MD180-4 呈现判读面：注册表 + 模型读面 +
# 行面 display 键 + 承载同步点 ≥3（make/
# update/直达换串）。
if grep -q 'final class MdDisplayRegistry' "$MDVIEWS" \
   && grep -q 'func mdDisplaySurfaceState' "$EMODEL" \
   && grep -q '"display": {' "$EVIEW" \
   && [ "$(grep -c 'MdDisplayRegistry.shared.sync' "$MDVIEWS")" -ge 3 ]; then
  ok "MD180-4 display 判读面（注册表 + 行面键 + 同步点）"
else
  bad "MD180-4 判读面漂移（sync=$(grep -c 'MdDisplayRegistry.shared.sync' "$MDVIEWS"))"
fi
# MD180-5 呈现构建留痕：MD build 构建行 +
# 步记录 diag 过滤含 MATH/MD 前缀（新留痕
# 桥读可达）。
if grep -q 'MD build' "$MDVIEWS" \
   && grep -q 'logBuildIfMath' "$MDVIEWS" \
   && grep -q '"MATH "' "$UITEST" \
   && grep -q '"MD "' "$UITEST"; then
  ok "MD180-5 MD build 构建行 + 步记录 MATH/MD 可达"
else
  bad "MD180-5 构建留痕缺件"
fi
# MD180-6 场景独立门禁（序锁 + 结构锁）：
# continueOnFailure 机制在位、斜杠步先于对
# 照步、重进格在册、disp 期望按产品原文
# （含字面换行）、display 断言名在册。
SL180=$(grep -n 'gated(slashStep())' "$UITEST" | head -1 | cut -d: -f1)
CT180=$(grep -n 'gated(controlStep())' "$UITEST" | head -1 | cut -d: -f1)
if grep -q 'continueOnFailure' "$UITEST" \
   && [ -n "$SL180" ] && [ -n "$CT180" ] \
   && [ "$SL180" -lt "$CT180" ] \
   && grep -q 'static func reentryStep' "$UITEST" \
   && grep -qF '"\n\\frac{a}{b}\n=ready"' "$UITEST" \
   && grep -q 'x_display_attach' "$UITEST" \
   && grep -q 'reentry_display' "$UITEST"; then
  ok "MD180-6 场景独立门禁（斜杠第一 + 重进格 + disp 原文期望）"
else
  bad "MD180-6 场景结构漂移（slash=$SL180 control=$CT180）"
fi
echo "[181] 诊断覆盖普查锁（feat_diag_coverage_census：用户 2026-11-21 硬规矩「每个功能模块、每个页面都要接入诊断日志」+ 2026-11-26 原生与 Web 全面对齐令——此前覆盖靠记性分批补，公式上屏环无判读面致同症三轮返工（2026-11-30 用户追问「没落地？」）；本组把覆盖改判为构造强制：声明真值源 = MomentDiagCoverage.swift 的 DiagCoverage.entries（模块 × 文件/注册面/探针/记行锚/判读键/失败面），普查以源码为另一真值源双向对账——文件认领恰一、注册面认领恰一、探针认领恰一、记行锚行首词界实存、判读键实存于面 state 字典、无 warn/error 记行点的模块 failNote 必填、豁免模块 exempt+cover 必填；新模块/新页面/新文件不入清单即红。覆盖矩阵与判读法全文见 docs/reports/diag_coverage_census.md；组号沿革：本线自编 [178]，0.9.90 组版定号顺延 [181]（[178]/[179] 已由 0.9.89 占用、[180] 同车 MD 线），锁值/判据一字不动）"
DCOV=MomentDiagCoverage.swift
# DC181-1 构建接线：新文件 69 遍（各遍清单
# 恰一，与全仓文件同遍数；DC120-4 先例）。
if [ "$(grep -c 'MomentDiagCoverage.swift' "$SH")" = 70 ]; then
  ok "DC181-1 覆盖清单文件构建接线 69 遍"
else
  bad "DC181-1 覆盖清单构建接线漂移（count=$(grep -c 'MomentDiagCoverage.swift' "$SH"))"
fi
# DC181-2 全量普查本体（python）：清单解析 ×
# 源码普查（文件/面/探针认领 + 记行锚 + 判读
# 键 + 失败面规则）。变异负对照（本线实测，
# 见报告 §五）：摘除任一条目 → 文件认领恰红
# 一；改名任一判读键 → 判读恰红一；改名任一
# 记行前缀 → 锚恰红一（行首词界判据防 enterX
# 式子串蒙混）；加未认领面 → 面认领恰红一；
# 摘失败注记 → 失败面恰红一。
DC181OUT=$(python3 - "$DCOV" all <<'PYEOF'
import glob, os, re, sys
import string as _string
from collections import Counter

MODE = sys.argv[2] if len(sys.argv) > 2 else "all"
problems = []

def read_string(text, i):
    if text.startswith('"""', i):
        j = text.find('"""', i + 3)
        if j < 0: j = len(text)
        return text[i + 3:j], min(j + 3, len(text))
    j = i + 1; buf = []
    while j < len(text):
        c = text[j]
        if c == "\\":
            if j + 1 < len(text) and text[j + 1] == "(":
                depth = 1; j += 2
                while j < len(text) and depth > 0:
                    if text[j] == '"':
                        _, j = read_string(text, j); continue
                    if text[j] == "(": depth += 1
                    elif text[j] == ")": depth -= 1
                    j += 1
                buf.append("\x00"); continue
            buf.append(text[j + 1] if j + 1 < len(text) else "")
            j += 2; continue
        if c == '"':
            return "".join(buf), j + 1
        buf.append(c); j += 1
    return "".join(buf), j

def literals(text):
    out = []; i = 0; n = len(text); line = 1
    while i < n:
        c = text[i]
        if c == "\n": line += 1; i += 1; continue
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i); i = n if j < 0 else j; continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            j = text.find("*/", i + 2)
            if j < 0: break
            line += text[i:j + 2].count("\n"); i = j + 2; continue
        if c == '"':
            lit, ni = read_string(text, i)
            out.append((lit, i, ni, line))
            line += text[i:ni].count("\n"); i = ni; continue
        i += 1
    return out

def paired(text, open_idx, oc, cc):
    depth = 0; i = open_idx
    while i < len(text):
        c = text[i]
        if c == '"':
            _, i = read_string(text, i); continue
        if c == oc: depth += 1
        elif c == cc:
            depth -= 1
            if depth == 0: return i
        i += 1
    return len(text)

def call_spans(text, pat):
    return [(m.start(), paired(text, m.end() - 1, "(", ")"))
            for m in re.finditer(pat, text)]

# ── 清单解析 ──
cov = open(sys.argv[1], encoding="utf-8").read()
entries = []
for m in re.finditer(r"DiagCoverageEntry\(", cov):
    en = paired(cov, m.end() - 1, "(", ")")
    seg = cov[m.start():en + 1]
    e = {}
    def field_str(name):
        mm = re.search(name + r":\s*", seg)
        if not mm: return ""
        q = seg.find('"', mm.end())
        if q < 0: return ""
        val, _ = read_string(seg, q)
        return val
    def field_arr(name):
        mm = re.search(name + r":\s*\[", seg)
        if not mm: return []
        br = seg.find("[", mm.start())
        en2 = paired(seg, br, "[", "]")
        return [v for v, _, _, _ in literals(seg[br:en2 + 1])]
    e["module"] = field_str("module")
    e["files"] = field_arr("files")
    e["surfaces"] = field_arr("surfaces")
    e["probes"] = field_arr("probes")
    e["anchors"] = field_arr("anchors")
    e["readout"] = field_arr("readout")
    e["failNote"] = field_str("failNote")
    e["exempt"] = field_str("exempt")
    e["cover"] = field_str("cover")
    entries.append(e)
if not entries:
    problems.append("manifest empty/unparseable")

texts = {}
for p in sorted(glob.glob("*.swift")):
    texts[os.path.basename(p)] = open(p, encoding="utf-8").read()

# ── 面普查：注册面 id + state 键 ──
def dict_keys(text, br):
    en = paired(text, br, "[", "]")
    seg = text[br:en + 1]
    keys = []
    depth = 0; i = 0
    while i < len(seg):
        c = seg[i]
        if c == '"':
            val, ni = read_string(seg, i)
            if depth == 1:
                j = ni
                while j < len(seg) and seg[j] in " \t\n": j += 1
                if j < len(seg) and seg[j] == ":":
                    keys.append(val)
            i = ni; continue
        if c == "[": depth += 1
        elif c == "]": depth -= 1
        i += 1
    return keys

surf_keys = {}
for fname, text in texts.items():
    for m in re.finditer(r"UITestSurfaceEntry\(", text):
        en = paired(text, m.end() - 1, "(", ")")
        seg = text[m.start():en + 1]
        idm = re.search(r'id:\s*"', seg)
        if not idm:
            problems.append(
                f"surface without literal id @{fname}")
            continue
        sid, _ = read_string(seg, seg.find('"', idm.start()))
        keys = set()
        sm = re.search(r"state:\s*", seg)
        if sm:
            rest = seg[sm.end():]
            if rest.startswith("["):
                br = seg.find("[", sm.start())
                keys |= set(dict_keys(seg, br))
            else:
                im = re.match(r"(\w+)", rest)
                if im:
                    ident = im.group(1)
                    dm = re.search(
                        r"(?:var|let) " + ident + r"\b[^=\n]*=\s*\[",
                        text)
                    if dm:
                        br = dm.end() - 1
                        keys |= set(dict_keys(text, br))
                    for wm in re.finditer(
                            re.escape(ident)
                            + r'\["([^"]+)"\]\s*=', text):
                        keys.add(wm.group(1))
        surf_keys.setdefault(sid, set()).update(keys)

# ── 探针普查 ──
probe_ids = []
bt = texts.get("MomentBridgeUITest.swift", "")
pm = re.search(r"enum UITestProbes\b", bt)
if pm:
    im = re.search(r"static let ids\s*=\s*\[", bt[pm.start():])
    if im:
        br = bt.find("[", pm.start() + im.start())
        en = paired(bt, br, "[", "]")
        probe_ids = [v for v, _, _, _ in
                     literals(bt[br:en + 1])]
if not probe_ids:
    problems.append("UITestProbes.ids unparseable")

if MODE in ("all", "census"):
    # 文件认领恰一
    allfiles = sorted(texts.keys())
    claimed = [f for e in entries for f in e["files"]]
    cc = Counter(claimed)
    for f in allfiles:
        if cc.get(f, 0) != 1:
            problems.append(
                f"file claim {f} x{cc.get(f, 0)}")
    for f in claimed:
        if f not in texts:
            problems.append(f"phantom file {f}")
    # 面认领恰一（双向）
    msurf = [s for e in entries for s in e["surfaces"]]
    sc = Counter(msurf)
    for s in sorted(set(list(surf_keys) + msurf)):
        if sc.get(s, 0) != 1 or s not in surf_keys:
            problems.append(
                f"surface claim {s} manifest x{sc.get(s, 0)}"
                f" code {'yes' if s in surf_keys else 'no'}")
    # 探针认领恰一（双向）
    mprobe = [p for e in entries for p in e["probes"]]
    pc = Counter(mprobe)
    for p in sorted(set(probe_ids + mprobe)):
        if pc.get(p, 0) != 1 or p not in probe_ids:
            problems.append(
                f"probe claim {p} manifest x{pc.get(p, 0)}"
                f" code {'yes' if p in probe_ids else 'no'}")
    # 模块名唯一
    mc = Counter(e["module"] for e in entries)
    for mod, n in mc.items():
        if n != 1:
            problems.append(f"module dup {mod} x{n}")

if MODE in ("all", "depth"):
    for e in entries:
        mod = e["module"]
        if e["exempt"]:
            if not e["cover"]:
                problems.append(f"{mod}: exempt w/o cover")
            continue
        lits = []
        sites = 0; warnerr = 0
        for f in e["files"]:
            text = texts.get(f, "")
            for a, b in call_spans(
                    text,
                    r"DiagLog\.shared\.(?:log|logOnce|logErrorOnce)\("):
                span = text[a:b + 1]
                sites += 1
                if re.search(r"\.(?:error|warn)\b", span):
                    warnerr += 1
                lits.extend(
                    v for v, _, _, _ in literals(span))
        if sites == 0:
            problems.append(f"{mod}: zero diag sites")
        def anchor_hit(a):
            # 锚 = 记行字面量的行首词组：须有字面量
            # 以锚开首且锚尾成词界（锚尾非 ASCII 字
            # 母、或其后非 ASCII 字母、或字面量恰止
            # 于锚）——防 RECYCLE enterX 式前缀漂移
            # 以子串蒙混（变异负对照实证）。
            for L in lits:
                if not L.startswith(a):
                    continue
                if len(L) == len(a):
                    return True
                if not (a[-1].isascii() and a[-1].isalpha()):
                    return True
                if L[len(a)] not in _string.ascii_letters:
                    return True
            return False
        for a in e["anchors"]:
            if not anchor_hit(a):
                problems.append(f"{mod}: anchor missing {a!r}")
        if not e["anchors"]:
            problems.append(f"{mod}: no anchors declared")
        if warnerr == 0 and not e["failNote"]:
            problems.append(
                f"{mod}: no warn/error site and no failNote")
        for r in e["readout"]:
            if "#" not in r:
                problems.append(f"{mod}: bad readout {r!r}")
                continue
            sid, key = r.split("#", 1)
            if sid not in e["surfaces"]:
                problems.append(
                    f"{mod}: readout surface undeclared {sid}")
            elif key not in surf_keys.get(sid, set()):
                problems.append(
                    f"{mod}: readout key missing {r}")

if problems:
    for p in problems:
        print("DC181 " + p)
    sys.exit(1)
print("DC181 OK")
PYEOF
)
if [ "$DC181OUT" = "DC181 OK" ]; then
  ok "DC181-2 诊断覆盖普查全过（23 模块 × 文件/面/探针/锚/判读键/失败面双向对账）"
else
  bad "DC181-2 诊断覆盖普查漂移：$DC181OUT"
fi
echo "[183] 公式捕获层真机定罪与整机制再修（fix_math_capture_device）——整组退役存根（refactor_math_jsc_svg §3.6）：旧快照捕获链（根层承载/捕获面级联/双口径墨门/捕获探针 MathCaptureProbe）随成像链整替全数删除、本组锁面（MC183-1..4）随之退役；与机制无关的两锁——斜杠按身份选中（原 MC183-5）与时间账拆步（原 MC183-6）——迁入 [189] 续锁为 MJ189-7/8；新链锁面见 [189]。本组保留组号与存根回声，中段 ALL PASS 清单不动。"
# （退役存根：无断言。）
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116])"; else echo "FAIL"; exit 1; fi
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181])"; else echo "FAIL"; exit 1; fi
echo "[182] 场景量法定罪修正（fix_scenario_adjudicate，0.9.89 装机桥跑两红：① image_bigset_pin_direct 重进取色逐值相等误判管线舍入（实测偏差 ≤2/通道、夹具无损 PNG 纯色）→ 取色身份改逐通道 ±8 容差带（色板最小通道距 ≥127、绝不串色）；② home_scroll_perf frames_flowed 的 >50 为档位盲常量（驱动 16ms 步进、13 档行程 275.7pt 双向 ≈40 步、满帧仅 39）→ 改帧率口径（帧数/驱动时长 ≥50fps + 帧数下限、短行程退化豁免）；③ footprintAfterSeed 紧贴快照+种子峰值窗、phys_footprint 峰后不即释 → 增落定复读 footprintAfterSettleMB 为驻留判读面。产品代码零改动；组号合流定号 [182]（本线自编 [180] 顺延）、锁值不动）"
# SA182-1 取色容差助手在位：三通道 ±8 比较 +
# hex 解析（解析失败恒不命中）。
if grep -q 'static func toneMatches' "$UITEST" \
   && [ "$(grep -c '<= 8' "$UITEST")" -ge 3 ] \
   && grep -q 'private static func toneRGB' "$UITEST"; then
  ok "SA182-1 取色容差带在位（toneMatches 三通道 ±8 + toneRGB）"
else
  bad "SA182-1 取色容差带漂移"
fi
# SA182-2 大图集重进取色走容差口径 + 负对照：
# BigsetPin 枚举段内 toneMatches 在位、旧逐值
# 相等形态（tone == bigTones 直比）零残留。
if [ "$(awk '/enum UITestScenarioBigsetPin/,/enum UITestScenarioTapMatrix/' "$UITEST" | grep -c 'toneMatches')" -ge 1 ] \
   && [ "$(awk '/enum UITestScenarioBigsetPin/,/enum UITestScenarioTapMatrix/' "$UITEST" | grep -c 'bigTones\[toneIdx\]' )" -ge 1 ]; then
  ok "SA182-2 重进取色容差口径（BigsetPin 段 toneMatches 在位）"
else
  bad "SA182-2 重进取色口径漂移"
fi
# SA182-3 帧率口径 + 负对照：driveFps 判据在
# 位、旧帧数常量（snap.frames > 50）零残留、
# frames_flowed 断言名不丢。
if grep -q 'driveFps' "$BSCEN" \
   && grep -q '"frames_flowed"' "$BSCEN" \
   && [ "$(grep -c 'snap.frames > 50' "$BSCEN")" = 0 ]; then
  ok "SA182-3 帧率口径在位（driveFps + 旧帧数常量零残留）"
else
  bad "SA182-3 帧率口径漂移"
fi
# SA182-4 footprint 双读：瞬态读保留 + 落定
# 复读在位（驻留判读面）。
if grep -q 'footprintAfterSeedMB' "$BSCEN" \
   && grep -q 'footprintAfterSettleMB' "$BSCEN"; then
  ok "SA182-4 footprint 双读（瞬态账 + 落定复读）"
else
  bad "SA182-4 footprint 复读缺位"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183])"; else echo "FAIL"; exit 1; fi
echo "[184] 诊断覆盖两缺口补齐（feat_diag_gaps_fill：覆盖普查 §四-6/§四-7 登记项，用户 2026-11-30 21:37 批准「都做」——① 天气呈现：WEATHER 记行全链齐但首页天气块当前状态（loading/ok/failed 与数据新旧）无面键 → home.view 增 weather/weatherStale/weatherFail 三键（派生单点 WeatherService.presentState/presentStale/lastFailReason，只报状态不报内容）+ WEATHER present 迁移记行（终局落点签名去重、失败带 reason）；② 视频块呈现：VIDEO 记行齐但块呈现（封面/播放态）无判读位、blockRow branch 只代其半 → editor.blockRow 增 video 键（VideoPresentRegistry 只由活承载 VideoBlockView 登记/注销、读时从活 holder 派生 poster/ready/playing/buffering/failed/nosource，EditorModel.videoSurfaceState 单点）+ VIDEO present 呈现记行（URL/附件两备源点）；两面同步登记 DiagCoverage 清单（home/editor readout + weather/video anchors），与 [181] DC181 普查双向对账成对——摘实存键 DC181 红、摘清单声明本组红；组号合流定号 [184]（本线自编 [182] 按合流序顺延）、锁值/判据一字不动）"
# DG184-1 天气面三键实存（home.view state 字面
# + WeatherService 派生单点）。
if [ "$(grep -c '"weather": { weather.presentState }' "$HOMEF")" = 1 ] \
   && [ "$(grep -c '"weatherStale": {' "$HOMEF")" = 1 ] \
   && [ "$(grep -c '"weatherFail": {' "$HOMEF")" = 1 ] \
   && [ "$(grep -c 'var presentState: String' "$WEATHER")" = 1 ] \
   && [ "$(grep -c 'var presentStale: Bool?' "$WEATHER")" = 1 ] \
   && [ "$(grep -c 'private(set) var lastFailReason' "$WEATHER")" = 1 ]; then
  ok "DG184-1 天气呈现三键在位（home.view#weather/#weatherStale/#weatherFail + 服务派生单点）"
else
  bad "DG184-1 天气呈现判读位漂移（weather=$(grep -c '"weather":' "$HOMEF") stale=$(grep -c '"weatherStale":' "$HOMEF") fail=$(grep -c '"weatherFail":' "$HOMEF") svc=$(grep -c 'var presentState' "$WEATHER"))"
fi
# DG184-2 天气呈现记行（WEATHER present 两字面
# + 清单锚登记恰一）。
if [ "$(grep -c 'WEATHER present state=' "$WEATHER")" = 2 ] \
   && [ "$(grep -c '"WEATHER present"' "$DCOV")" = 1 ]; then
  ok "DG184-2 WEATHER present 迁移记行（failed 带 reason/余态两字面 + 清单锚）"
else
  bad "DG184-2 WEATHER present 记行漂移（lit=$(grep -c 'WEATHER present state=' "$WEATHER") cov=$(grep -c '"WEATHER present"' "$DCOV"))"
fi
# DG184-3 视频面键实存（blockRow state 字面 +
# EditorModel 派生单点 + 注册表登记/注销）。
if [ "$(grep -c '"video": {' "$EVIEW")" = 1 ] \
   && [ "$(grep -c 'func videoSurfaceState' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'final class VideoPresentRegistry' "$VIDEO")" = 1 ] \
   && [ "$(grep -c 'VideoPresentRegistry.shared.register' "$VIDEO")" = 1 ] \
   && [ "$(grep -c 'VideoPresentRegistry.shared.remove' "$VIDEO")" = 1 ]; then
  ok "DG184-3 视频呈现键在位（editor.blockRow#video + 注册表登记/注销 + 派生单点）"
else
  bad "DG184-3 视频呈现判读位漂移（key=$(grep -c '"video": {' "$EVIEW") derive=$(grep -c 'func videoSurfaceState' "$EMODEL") reg=$(grep -c 'final class VideoPresentRegistry' "$VIDEO"))"
fi
# DG184-4 视频呈现记行（VIDEO present 两备源点
# + 清单锚登记恰一）。
if [ "$(grep -c 'VIDEO present key=' "$VIDEO")" = 2 ] \
   && [ "$(grep -c '"VIDEO present"' "$DCOV")" = 1 ]; then
  ok "DG184-4 VIDEO present 呈现记行（URL/附件两点 + 清单锚）"
else
  bad "DG184-4 VIDEO present 记行漂移（lit=$(grep -c 'VIDEO present key=' "$VIDEO") cov=$(grep -c '"VIDEO present"' "$DCOV"))"
fi
# DG184-5 清单登记（四判读键声明各恰一——与
# DC181-2 的「声明 ⇒ 实存」反向成对：摘声明
# 本组红、摘实存键 DC181 红）。
if [ "$(grep -c '"home.view#weather"' "$DCOV")" = 1 ] \
   && [ "$(grep -c '"home.view#weatherStale"' "$DCOV")" = 1 ] \
   && [ "$(grep -c '"home.view#weatherFail"' "$DCOV")" = 1 ] \
   && [ "$(grep -c '"editor.blockRow#video"' "$DCOV")" = 1 ]; then
  ok "DG184-5 两面判读键清单登记齐备（home 三键 + blockRow video 键各恰一）"
else
  bad "DG184-5 判读键清单登记漂移（w=$(grep -c '"home.view#weather"' "$DCOV") ws=$(grep -c '"home.view#weatherStale"' "$DCOV") wf=$(grep -c '"home.view#weatherFail"' "$DCOV") v=$(grep -c '"editor.blockRow#video"' "$DCOV"))"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184])"; else echo "FAIL"; exit 1; fi
# ── [185] DA185 定界符内回车自动闭合
# （feat_delim_autoclose，用户 2026-11-30
# 批准立项的增强，原登记 fix_inline_math_
# enter_vanish §47「基线不改、增强待裁」；
# Web 无自动闭合面、原生自立规格见报告 §0）：
# 分析器独立文件纯函数（切分口径镜像 core
# split_math、门控复用首页同规移植不造副本）、
# splitBlock 段落门后单点接入（pushHistory
# 前调整 = 一步撤销）、Diag 触发/skip 记行、
# 构建 66 遍接线、场景七格。本组锁机制在
# 位；分析器行为由本地真编译用例表 25 格锁
# （报告 §四），真机行为由 math_render_
# roundtrip 场景自动闭合格锁（0.9.91 装机
# 判读）。组号合流定号 [185]（本线自编
# [183]：当时 [182] 为场景量法线 SA 预留）。
echo "[185] DA185 定界符自动闭合（分析器/接入/Diag/构建/场景）"
DELIM=MomentDelimClose.swift
if [ -f "$DELIM" ] \
   && has 'enum DelimAutoclose' "$DELIM" \
   && has 'static func evaluate' "$DELIM" \
   && has 'static func apply(' "$DELIM" \
   && has 'MemoItem.stripLooksLikeMath(' "$DELIM" \
   && ! grep -q 'import UIKit' "$DELIM" \
   && ! grep -q 'import SwiftUI' "$DELIM" \
   ; then ok "DA185-1 分析器独立成文：纯函数 evaluate/apply 在位、门控复用 stripLooksLikeMath 单源、无 UI 框架依赖"; else bad "DA185-1 分析器形态漂移（文件/入口/门控复用/纯度）"; fi
if has 'EDIT delim autoclose' "$EMODEL" \
   && has 'skip reason=' "$EMODEL" \
   && [ "$(grep -c 'DelimAutoclose.evaluate' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'DelimAutoclose.apply' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'DelimAutoclose' "$ETEXT")" = 0 ] \
   ; then ok "DA185-2 splitBlock 单点接入：evaluate/apply 各恰一处、shouldChange 面零介入、触发与 skip reason 记行在位"; else bad "DA185-2 接入漂移（接入点复数/消费方打补丁/记行缺失）"; fi
if [ "$(grep -c 'MomentDelimClose.swift' "$SH")" = 70 ] \
   && [ "$(grep -c 'delim_close.o' "$SH")" = 2 ] \
   && has '-primary-file "$HERE/MomentDelimClose.swift"' "$SH" \
   ; then ok "DA185-3 构建接线：66 遍全列 + 自有 primary 遍 + 链接行 delim_close.o"; else bad "DA185-3 构建接线漂移（遍数/primary/链接）"; fi
if has '"MomentDelimClose.swift"' "$DCOV" \
   && has '"EDIT delim autoclose"' "$DCOV" \
   ; then ok "DA185-4 诊断普查认领：文件入 editor 模块 + 锚入 editor anchors（DC181 双向对账覆盖）"; else bad "DA185-4 普查认领缺失"; fi
if [ "$(grep -c 'autocloseStep' "$UITEST")" = 2 ] \
   && has 'ac_inline_pair' "$UITEST" \
   && has 'ac_display_pair' "$UITEST" \
   && has 'ac_inline_open' "$UITEST" \
   && has 'ac_display_open' "$UITEST" \
   && has 'nt_outside' "$UITEST" \
   && has 'nt_code' "$UITEST" \
   && has 'nt_gate' "$UITEST" \
   && has 'text: "$$a+b$$"' "$UITEST" \
   && has 'text: "$x+y"' "$UITEST" \
   ; then ok "DA185-5 场景七格在位：steps 接入 autocloseStep（enter 后/reentry 前）+ 四正格三对照格 + 夹具新块"; else bad "DA185-5 场景格漂移"; fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185])"; else echo "FAIL"; exit 1; fi
echo "[186] 显式粗体形态单源收口锁（refactor_bold_single_source，用户 2026-11-30 21:37 批准：(b) 类约 88 处显式粗体散落形态全量收口——普查实测 A 类 SwiftUI .system(size:weight:.bold) 直造 94（app 内 93 + 扩展 1）+ B 类 .weight(.bold) 5（app 内 1 + 扩展 4）+ D 类 descriptor UIFont.Weight.bold 字面 1；收口 = app 内 A 类逐处改走 FontFactory.font(size:weight:)（参数逐字不变、effectiveWeight 对 .bold 恒等、呈现逐值等价）、B 类桥指纹行经工厂 mono 形参、D 类构造逐字迁入工厂新单点 boldVariant(of:)；白名单两处明示——MomentLiveOpsWidget.swift 扩展独立模块（与 Attributes 两文件单独成模块、链不到 app 进程工厂，其 5 处形态为扩展面自有）、MomentEditorView.capsuleHeight 未缩放基准常量（DT36-1 同族：缩放基准本身不可缩放、且只读 lineHeight）；E 类 Marks traitBold 为属性串变体/回读判定机制（基字体经工厂、非字重字面）不在字面收口面、登记在册；组号合流定号 [186]（本线自编 [182] 按合流序顺延）、锁值/判据一字不动）"
# BS186-1 旁路粗体形态普查：.system( 跨度含
# .bold / .weight(.bold) / UIFont.Weight.bold
# 三形态在单点（MomentFontFactory.swift）外
# 恒零，唯白名单扩展文件（计数钉 1/4）；
# UIFont.systemFont 直造在单点外只许
# capsuleHeight 基准段（段内计数钉 2）。
# BS186-2 单点出口在位：工厂 boldVariant 定
# 义恰一 + Marks 消费恰一；工厂 font mono 形
# 参在位 + 桥指纹行 mono 出口在位；工厂粗体
# 出口（FontFactory.font 跨度含 .bold、app
# 面）基线钉 108（收口后实测：原在册 14 +
# A 类收口 93 + B 类 1）。
BS186OUT=$(python3 - <<'PYEOF'
import glob, re, sys
problems = []
texts = {}
for path in sorted(glob.glob("*.swift")):
    texts[path] = open(path, encoding="utf-8").read()

def spans_with(t, head, needle):
    n = 0
    for m in re.finditer(re.escape(head), t):
        j = m.end(); depth = 1; k = j
        while k < len(t) and depth:
            if t[k] == "(": depth += 1
            elif t[k] == ")": depth -= 1
            k += 1
        if needle in t[m.start():k]:
            n += 1
    return n

WIDGET = "MomentLiveOpsWidget.swift"
for name, t in texts.items():
    if name == "MomentFontFactory.swift":
        continue
    a = spans_with(t, ".system(", ".bold")
    b = t.count(".weight(.bold)")
    d = t.count("UIFont.Weight.bold")
    if name == WIDGET:
        if a != 1 or b != 4 or d != 0:
            problems.append(
                "widget whitelist drift %s a=%d b=%d d=%d"
                % (name, a, b, d))
    elif a or b or d:
        problems.append(
            "bold bypass residue %s a=%d b=%d d=%d"
            % (name, a, b, d))
# UIFont 直造白名单段：EditorView capsuleHeight
ev = texts.get("MomentEditorView.swift", "")
ci = ev.find("private var capsuleHeight")
cseg = ev[ci:ci + 1300] if ci >= 0 else ""
direct = 0
for name, t in texts.items():
    if name == "MomentFontFactory.swift":
        continue
    direct += t.count("UIFont.systemFont(")
    direct += t.count("UIFont.monospacedSystemFont(")
if ci < 0 or cseg.count("UIFont.systemFont(") != 2 \
        or direct != 2:
    problems.append(
        "UIFont direct whitelist drift (seg=%d total=%d)"
        % (cseg.count("UIFont.systemFont("), direct))
ff = texts.get("MomentFontFactory.swift", "")
if ff.count("static func boldVariant(of font: UIFont)") != 1:
    problems.append("boldVariant definition != 1")
if "UIFont.Weight.bold" not in ff:
    problems.append("boldVariant weight literal missing in factory")
mk = texts.get("MomentMarks.swift", "")
if mk.count(".boldVariant(of:") != 1:
    problems.append("Marks boldVariant consumption != 1")
if "mono: Bool = false" not in ff or "mono: mono" not in ff:
    problems.append("factory font mono exit missing")
bs = texts.get("MomentBridgeSettings.swift", "")
fi = bs.find("Text(pending.fingerprint)")
fseg = bs[fi:fi + 220] if fi >= 0 else ""
if fi < 0 or "FontFactory.font(size: f20" not in fseg \
        or "mono: true" not in fseg:
    problems.append("fingerprint mono factory outlet missing")
outlets = 0
for name, t in texts.items():
    if name in ("MomentFontFactory.swift", WIDGET):
        continue
    outlets += spans_with(t, "FontFactory.font(", ".bold")
if outlets != 108:
    problems.append("factory bold outlets != 108 (%d)" % outlets)
if problems:
    print("BS186 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("BS186 OK")
PYEOF
)
if [ "$BS186OUT" = "BS186 OK" ]; then
  ok "BS186-1/2 粗体单源普查（旁路三形态单点外零、白名单扩展 1/4 与基准段 2 钉）+ 单点出口（boldVariant 定义/消费恰一、mono 出口、工厂粗体出口 108 钉）"
else
  bad "BS186 粗体单源漂移：$BS186OUT"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187])"; else echo "FAIL"; exit 1; fi
echo "[188] 首页封面专用桶/池（fix_cover_bucket：封面 2048 桶 + 独立 96MB 池隔离编辑洪流 / 探针按池身份判读 cover 层 / 失效面同点收口 / EDT-68 场景；组号合流定号 [188]（本线自带 [180] 按合流序顺延）、锁值不动）"
# CV188-1..7（python 普查）：① 封面桶值
# 2048（IMGCORE 纯值面）+ 封面池 96MB 与共
# 享池 96MB 双定容在位 + 池路由单点
# laneCache；② 影子接入恰 4（image(for:)/
# store/diskImage 写读三路 + probeImage 探
# 针——摘任一处影子封面流量即落共享池、计
# 数破）；③ 探针按池身份
# 判读（命中层即所属池、层值随 lane 派生）；
# ④ 失效面对齐
# （prime 摘封面桶 + evictAllDecoded 清封
# 面池）；⑤ loader via=cover 派生在位；
# ⑥ 呈现接线（coverFace 声明 + faceMax
# Pixel 双桶派生 + 首页 coverFace: true 恰
# 2）；⑦ EDT-68 场景在册（目录名恰 1 +
# 构造器 enum + cover 探针断言 ≥2）。
# 路由判据改判（fix_adjudicate_0993_cells
# 格二，0.9.93 装机定罪）：双桶同值 2048 后
# 「桶值 == 封面桶值」判据恒真、两池实为一
# 池、隔离从未生效——①③⑥ 随机制改判为显
# 式 lane（laneCache(lane:) 按 Lane 分池、
# 桶值分池判据全仓零残留、探针单池读 +
# lane 派生层值、faceLane 与 loader
# activeLane 贯穿），判据强度不降（回潮任
# 一形：桶值判据复活/影子摘除/lane 缺省吞
# 掉封面身份，皆点名红）。
CV188OUT=$(python3 - "$MDEC" "$IMGCORE" "$IMGV" "$HOMEF" "$UITEST" <<'PYEOF'
import sys
mdec = open(sys.argv[1], encoding="utf-8").read()
core = open(sys.argv[2], encoding="utf-8").read()
imgv = open(sys.argv[3], encoding="utf-8").read()
home = open(sys.argv[4], encoding="utf-8").read()
uit = open(sys.argv[5], encoding="utf-8").read()
problems = []
if "static let coverMaxPixel: Double = 2048" \
        not in core:
    problems.append("cover bucket value")
ci = mdec.find("static let coverCache")
cseg = mdec[ci:ci + 700] if ci >= 0 else ""
if "96 * 1024 * 1024" not in cseg:
    problems.append("cover pool cap")
if "totalCostLimit = 96 * 1024 * 1024" \
        not in mdec:
    problems.append("shared pool cap drift")
li = mdec.find("static func laneCache(")
lend = mdec.find("\n    }", li + 10)
lbody = mdec[li:lend] if li >= 0 else ""
if "lane: Lane" not in lbody \
   or "lane == .cover" not in lbody \
   or "coverCache" not in lbody:
    problems.append("lane routing single point")
if "maxPixel == coverMaxPixel" in mdec:
    problems.append("bucket-value routing "
                    "remnant")
if mdec.count(
        "let cache = laneCache(lane: lane)") != 4:
    problems.append("lane shadow sites != 4")
if "enum Lane" not in mdec \
   or "case standard, cover" not in mdec:
    problems.append("lane enum missing")
if "activeLane" not in mdec:
    problems.append("loader lane threading")
pi = mdec.find("static func probeImage(")
pend = mdec.find("\n    static func", pi + 10)
pbody = mdec[pi:pend] if pi >= 0 else ""
if "laneCache(lane: lane)" not in pbody \
   or "cache.object(forKey: ck)" not in pbody \
   or "lane == .cover ? .cover : .cache" \
        not in pbody \
   or "coverCache.object" in pbody:
    problems.append("probe lane by pool identity")
qi = mdec.find("static func prime(")
qend = mdec.find("\n    static func", qi + 10)
qbody = mdec[qi:qend] if qi >= 0 else ""
if "coverCache.removeObject" not in qbody:
    problems.append("prime cover invalidation")
ei = mdec.find("static func evictAllDecoded(")
eend = mdec.find("\n    static func", ei + 10)
ebody = mdec[ei:eend] if ei >= 0 else ""
if "coverCache.removeAllObjects()" not in ebody:
    problems.append("evict cover pool")
if 'case .cover: resolvedVia = "cover"' \
        not in mdec:
    problems.append("loader via cover")
if "var coverFace: Bool = false" not in imgv:
    problems.append("coverFace decl")
fi = imgv.find("private var faceMaxPixel")
fseg = imgv[fi:fi + 300] if fi >= 0 else ""
if "MediaDecode.coverMaxPixel" not in fseg \
   or "MediaDecode.blockMaxPixel" not in fseg:
    problems.append("face bucket derivation")
fj = imgv.find("private var faceLane")
fseg2 = imgv[fj:fj + 200] if fj >= 0 else ""
if "coverFace ? .cover : .standard" \
   not in fseg2:
    problems.append("face lane derivation")
if imgv.count("lane: faceLane") != 3:
    problems.append("face lane load sites != 3")
if home.count("coverFace: true") != 2:
    problems.append("home cover sites != 2")
if uit.count('"cover_bucket_direct"') != 1 \
   or "enum UITestScenarioCoverBucket" \
        not in uit \
   or uit.count("coverProbe() == .cover") < 2:
    problems.append("scenario registration")
if problems:
    print("CV188 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CV188 OK")
PYEOF
)
if [ "$CV188OUT" = "CV188 OK" ]; then
  ok "CV188-1..7 封面桶/池机制（2048 桶 + 96MB 独立池 + 显式 lane 路由影子 4 + 探针单池身份判读 + 失效面对齐 + via=cover + 呈现接线 2 + EDT-68 在册）"
else
  bad "CV188 封面桶/池漂移：$CV188OUT"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188])"; else echo "FAIL"; exit 1; fi
echo "[189] 公式成像链整替锁（refactor_math_jsc_svg §3.6：WKWebView 快照链整类退役 → JavaScriptCore + MathJax-SVG + 原生栅格；生产配置硬约束 = mathjax-full 3.2.2 / TeX AllPackages / SVG fontCache=local / liteAdaptor，与门二验证配置逐项同值；本组锁新链机制面——JSC 接线与版本、确定性与度量、五文件退役零残留、裸 & 归一化表驱动、资产对账、store 收口单点、块级同换与判读改判，并续锁自 [183] 迁入的斜杠身份选中与时间账两锁（原 MC183-5/6））"
# MJ189-1 JSC 接线与版本：引擎面 JSContext
# + 资产全局名/函数名 + 版本常量；store 以
# 引擎 convert + 栅格 rasterize 为作业体；
# 资产自 Bundle mathjax 子目录读入。
if grep -q 'JSContext' "$MENGINE" \
   && grep -q '__momentMathVersion' "$MENGINE" \
   && grep -q 'momentMathConvert' "$MENGINE" \
   && grep -q 'expectedVersion = "3.2.2"' "$MENGINE" \
   && grep -q 'subdirectory: "mathjax"' "$MENGINE" \
   && grep -q 'MathJaxEngine' "$MSTORE" \
   && grep -q 'MathSvgRaster' "$MSTORE"; then
  ok "MJ189-1 JSC 接线（引擎/版本断言/store 作业体）"
else
  bad "MJ189-1 JSC 接线漂移"
fi
# MJ189-2 确定性 + SVG 度量：node 无头跑生
# 产 bundle 探针（同 tex 交错双转字节恒等 +
# 度量恒等且为正）；node 缺失即红（不静默
# 跳过——本机/tree 皆有 node）。
NODE189="$(command -v node 2>/dev/null)"
if [ -n "$NODE189" ] \
   && [ "$("$NODE189" tests/mathcorpus/probe_determinism.mjs assets/mathjax/mathjax-svg.js 2>/dev/null)" = "DETERMINISM PASS" ]; then
  ok "MJ189-2 JSC 确定性 + SVG 度量真值（双转恒等）"
else
  bad "MJ189-2 确定性探针失败（node=$NODE189）"
fi
# MJ189-3 退役零残留（逐文件限定 §3.3）：
# MDVIEWS + 新四文件内旧链符号（网页视图/
# 快照/绘制捕获/入树承载/量测 JS/捕获探针/
# 旧 FFI 排版入口/双口径分歧行）恒零。
MJ189Z=1
for f189 in "$MDVIEWS" "$MENGINE" "$MRASTER" "$MSTORE" "$MMVIEWS"; do
  if [ "$(grep -E -c 'WKWebView|takeSnapshot|drawHierarchy|hostInViewTree|measureJS|MathCaptureProbe|renderMathml|inkdiverge' "$f189")" != 0 ]; then
    MJ189Z=0
  fi
done
if [ "$MJ189Z" = 1 ]; then
  ok "MJ189-3 旧链符号五文件零残留"
else
  bad "MJ189-3 旧链符号残留"
fi
# MJ189-4 裸 & 归一化表驱动：自 $MENGINE
# awk 提取生产 MathTexNormalize（顶层
# enum、列 0 收尾）+ 表驱动 main 以宿主
# swiftc 编译真跑——7 类用例（环境外裸 &/
# 已转义/\text 跨度/对齐环境/未知环境/无 &
# 原样/嵌套）+ 逐例幂等；摘任一规则恰红
# （负对照见报告）。
MJ189D="$(mktemp -d)"
awk '/^enum MathTexNormalize \{/{f=1} f{print} f&&/^\}/{exit}' "$MENGINE" > "$MJ189D/norm.swift"
cat > "$MJ189D/main.swift" <<'NORMEOF'
import Foundation
var bad = 0
func chk(_ input: String, _ want: String) {
    let got = MathTexNormalize.normalize(input)
    if got != want {
        bad += 1
        print("NORM FAIL \(input) -> \(got) want \(want)")
    }
    if MathTexNormalize.normalize(got) != got {
        bad += 1
        print("NORM IDEMPOTENT FAIL \(input)")
    }
}
chk("a & b", "a \\& b")
chk("&", "\\&")
chk("a \\& b", "a \\& b")
chk("\\text{a & b}", "\\text{a & b}")
chk("\\begin{matrix} a & b \\end{matrix}",
    "\\begin{matrix} a & b \\end{matrix}")
chk("\\begin{align} a &= b \\end{align}",
    "\\begin{align} a &= b \\end{align}")
chk("\\begin{foo} a & b \\end{foo}",
    "\\begin{foo} a \\& b \\end{foo}")
chk("\\begin{matrix} a & \\text{x & y} \\end{matrix}",
    "\\begin{matrix} a & \\text{x & y} \\end{matrix}")
chk("x^2 + y^2", "x^2 + y^2")
print(bad == 0 ? "NORM_TABLE_PASS" : "NORM_TABLE_FAIL")
NORMEOF
SWIFTC189=""
for c189 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c189" ] && [ -x "$c189" ]; then
    SWIFTC189="$c189"; break
  fi
done
if [ -n "$SWIFTC189" ] \
   && grep -q 'static func normalize' "$MJ189D/norm.swift" \
   && "$SWIFTC189" -O -o "$MJ189D/norm_test" "$MJ189D/norm.swift" "$MJ189D/main.swift" 2>"$MJ189D/err.log" \
   && [ "$("$MJ189D/norm_test" 2>/dev/null)" = "NORM_TABLE_PASS" ]; then
  ok "MJ189-4 裸 & 归一化表驱动全过（7 类 + 幂等）"
else
  bad "MJ189-4 归一化表驱动失败（swiftc=$SWIFTC189）"
  sed 's/^/    MJ189-4: /' "$MJ189D/err.log" | head -5
  "$MJ189D/norm_test" 2>/dev/null | sed 's/^/    MJ189-4: /' | head -5
fi
rm -rf "$MJ189D"
# MJ189-5 资产对账：VERSION 首行版本 + 次
# 行 sha256 与产物实算恒等 + 构建拷贝块在
# 位（build-app2.sh 拷 mathjax-svg.js 与
# VERSION 入 .app/mathjax）。
MJ189V1="$(sed -n '1p' assets/mathjax/VERSION)"
MJ189V2="$(sed -n '2p' assets/mathjax/VERSION)"
MJ189SHA="$(sha256sum assets/mathjax/mathjax-svg.js | cut -d' ' -f1)"
if [ "$MJ189V1" = "3.2.2" ] \
   && [ "$MJ189V2" = "$MJ189SHA" ] \
   && grep -q 'mathjax asset injected' "$SH" \
   && grep -q 'cp "$MJXSRC/mathjax-svg.js" "$MJXSRC/VERSION"' "$SH"; then
  ok "MJ189-5 MathJax 资产对账（3.2.2 + sha256 + 构建拷贝）"
else
  bad "MJ189-5 资产对账漂移（v1=$MJ189V1 sha=$MJ189SHA）"
fi
# MJ189-6 store 收口单点：entries 赋值恰一
# 处（finishCurrent 内）、ready 行 via=jsc、
# 缓存键含 display 维度；收口分叉即红。
if [ "$(grep -c 'entries\[key\] =' "$MSTORE")" = 1 ] \
   && grep -q 'func finishCurrent' "$MSTORE" \
   && grep -q 'via=jsc' "$MSTORE" \
   && grep -q 'display ? 1 : 0' "$MSTORE"; then
  ok "MJ189-6 store 收口单点（entries 恰一写 + via=jsc + display 分键）"
else
  bad "MJ189-6 store 收口漂移"
fi
# MJ189-7 斜杠按身份选中（自 MC183-5 迁
# 入续锁，判据不动）：身份步进函数定义形 +
# 斜杠步调用形各一 + moveSel 入口在位。
if grep -q 'static func selectSlashIdentity' "$UITEST" \
   && grep -q 'selectSlashIdentity(ctx)' "$UITEST" \
   && grep -q 'panel.actions\["moveSel"\]' "$UITEST"; then
  ok "MJ189-7 斜杠按身份选中（moveSel 步进 + selAct 直读命中）"
else
  bad "MJ189-7 斜杠身份选中漂移（def=$(grep -c 'static func selectSlashIdentity' "$UITEST") call=$(grep -c 'selectSlashIdentity(ctx)' "$UITEST"))"
fi
# MJ189-8 时间账与拆步（自 MC183-6 迁入续
# 锁 + 等待口径改判 E17）：推导常数
# mathSettleMs = 3000（成像链口径）+
# branchSettleMs + 对照二步在位。
if grep -q 'static let mathSettleMs = 3000' "$UITEST" \
   && grep -q 'static let branchSettleMs' "$UITEST" \
   && grep -q 'static func controlRestStep' "$UITEST" \
   && grep -q 'gated(controlRestStep())' "$UITEST"; then
  ok "MJ189-8 时间账收口（mathSettleMs=3000 + 对照拆二步）"
else
  bad "MJ189-8 时间账/拆步漂移"
fi
# MJ189-9 块级同换 + 判读改判 + 普查锚：
# 块级呈现以 display 入 store、行面块级支
# 以 peek(display) 读态、UITEST 旧 =display
# 期望零残留；普查清单 md 锚含 MATH jsc
# init 且旧探针/分歧锚零残留。
if grep -q 'display: true' "$MMVIEWS" \
   && grep -q 'display: true' "$EMODEL" \
   && [ "$(grep -c '=display"' "$UITEST")" = 0 ] \
   && grep -q 'MATH jsc init' MomentDiagCoverage.swift \
   && [ "$(grep -c 'MATH probe' MomentDiagCoverage.swift)" = 0 ] \
   && [ "$(grep -c 'inkdiverge' MomentDiagCoverage.swift)" = 0 ]; then
  ok "MJ189-9 块级同换 + 判读改判 + 普查锚改判"
else
  bad "MJ189-9 块级/判读/普查锚漂移"
fi
echo "[193] 背景过渡闪白根治（fix_bg_transition_flash：extend 条带备妥改同步单点——旧异步派生在缓存路击穿「延展未就位整幅不呈现」契约（本体先亮、上下缺口露底色、窗口恰落开篇过渡首帧附近，真机实报 10–20ms 苍白闪）；备妥点即落定点、本体与两带同帧在位，取材/模糊/羽化/填充判据逐值不变；组号 [193]（[190]–[192] 为 0.9.93 同车三线占用、本线预占免合流改判））"
# BGF193-1 同步备妥单点：prepareExtend 段内
# 同步 extendStrips + mountExtend、异步分发
# 零在位；extendRequestedGen 全文件零残留。
if awk '/private func prepareExtend/,/private func mountExtend/' "$IMGV" | grep -q 'MediaDecode.extendStrips' \
   && awk '/private func prepareExtend/,/private func mountExtend/' "$IMGV" | grep -q 'mountExtend(' \
   && ! awk '/private func prepareExtend/,/private func mountExtend/' "$IMGV" | grep -q 'DispatchQueue' \
   && [ "$(grep -c 'extendRequestedGen' "$IMGV")" = 0 ]; then
  ok "BGF193-1 条带同步备妥单点（落定点同帧装入 + 异步代次零残留）"
else
  bad "BGF193-1 条带备妥时序漂移（async 回潮或单点丢失）"
fi
# BGF193-2 探针读面：背景层亮度/形态/就绪
# 三读 + 宿主注册面两键 + 在位承载弱引用。
if grep -q 'func probeLuminance' "$IMGV" \
   && grep -q 'var probeFillMode' "$IMGV" \
   && grep -q 'var probeExtendReady' "$IMGV" \
   && grep -q '"fillMode"' "$TRANS" \
   && grep -q '"extendReady"' "$TRANS" \
   && grep -q 'static weak var active' "$TRANS"; then
  ok "BGF193-2 背景层探针读面（probeLuminance/形态/就绪 + 注册面两键）"
else
  bad "BGF193-2 探针读面漂移"
fi
# BGF193-3 帧采样器与场景：采样器本体 + 校
# 准自证（摘盖一 tick + pale 捕获判据）+
# 目录登记恰一 + BGFLASH 普查锚。
if grep -q 'final class BgFlashSampler' "$UITEST" \
   && grep -q 'cover.removeFromSuperlayer()' "$UITEST" \
   && grep -q 'sampler.paleTicks >= 1' "$UITEST" \
   && [ "$(grep -c '\"bg_transition_flash\"' "$UITEST")" = 1 ] \
   && grep -q '"BGFLASH"' MomentDiagCoverage.swift; then
  ok "BGF193-3 帧采样器 + 校准负对照 + 场景登记 + BGFLASH 锚"
else
  bad "BGF193-3 采样器/场景/普查锚漂移"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][193])"; else echo "FAIL"; exit 1; fi
echo "[190] RA190 roundtrip 窗口锚法与格表裁定（fix_roundtrip_adjudicate_0992，0.9.92 装机判读步 2/4/7 三红裁定：步 2/4 = 计数窗口锚步起始 + settle 逐键墙钟保险丝的量法问题（真机事件全在、迟至步窗外约 20s 落定，步内采样点落在事件之前）；步 7 nt_code = 场景格 caret 与 wants 差一位的格表自相矛盾（产品按规格基线切分无误）。本组锁：动作锚原语与 runner 清锚、两路标锚点、doneOrder 读动作窗、斜杠路 branch 落定级 + 已转段三键合并落定、nt_code caret 对齐值。组号合流定号待组版（本线自编 [190]））"
# RA190-1 动作锚原语：锚字段/标锚/动作窗
# 三件在位 + runner 每步清锚恰一处。
if has 'var actionStart: Date?' "$UITEST" \
   && has 'func markAction()' "$UITEST" \
   && has 'func actionEntries()' "$UITEST" \
   && [ "$(grep -c 'ctx.actionStart = nil' "$UITEST")" = 1 ]; then
  ok "RA190-1 动作锚原语（actionStart/markAction/actionEntries + runner 清锚）"
else
  bad "RA190-1 动作锚原语漂移"
fi
# RA190-2 标锚点恰二：斜杠/Done 两路在
# done 按下前各标一次，多标少标皆漂移。
if [ "$(grep -c 'ctx.markAction()' "$UITEST")" = 2 ]; then
  ok "RA190-2 标锚点恰二（slash/done 两路 done 前标锚）"
else
  bad "RA190-2 标锚点漂移（n=$(grep -c 'ctx.markAction()' "$UITEST")）"
fi
# RA190-3 doneOrder 读动作窗而非步窗：
# 函数体跨度内 actionEntries 在位、
# windowEntries 零出现。
if awk '/static func doneOrder/,/static func gated/' "$UITEST" | grep -q 'ctx.actionEntries()' \
   && ! awk '/static func doneOrder/,/static func gated/' "$UITEST" | grep -q 'ctx.windowEntries()'; then
  ok "RA190-3 doneOrder 计数窗锚动作时刻（actionEntries）"
else
  bad "RA190-3 doneOrder 窗口锚漂移（回步窗即红）"
fi
# RA190-4 settle 链形态：斜杠路 branch 落
# 定断言在位 + 已转段三键合并落定（定义/
# 调用各一 + 合并预算 poll 形）。
if has 'slash_branch_state' "$UITEST" \
   && has 'static func runSlashPlainChecks' "$UITEST" \
   && [ "$(grep -c 'runSlashPlainChecks(' "$UITEST")" = 2 ] \
   && has 'poll(timeoutMs: branchSettleMs' "$UITEST"; then
  ok "RA190-4 settle 链（branch 落定级 + 三键合并落定单预算）"
else
  bad "RA190-4 settle 链漂移"
fi
# RA190-5 nt_code 格对齐：caret 与 wants
# 同口径值 5（回退 4 即格表自相矛盾回潮）。
if has 'text: "码 `$a$` 尾", caret: 5' "$UITEST"; then
  ok "RA190-5 nt_code caret 对齐（5 = 内容 a 之后、与 wants 同口径）"
else
  bad "RA190-5 nt_code caret 漂移（格表自相矛盾回潮）"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190])"; else echo "FAIL"; exit 1; fi
echo "[191] 编辑器聚焦竞态根治（fix_focus_request_revoke：0.9.92 装机判读 fix_roundtrip_adjudicate_0992 §1.3 伴生定罪——斜杠 apply 置下的聚焦请求投递/清账皆异步，done 落在未清账窗口内时残留 focusBlockId 在辞焦后更新轮被重新投递、把已 leave 块拉回编辑（donecapsule expand 键盘重现、branch 恒 editing、须第二次 done）；根治 = 请求生命周期单点 EditorModel.revokePendingFocusRequest（收口即撤销：done 无条件形 + DidEndEditing/deleteBlock 目标限定形——目标限定防误杀拆/并/撤销迁移的新请求），消费面投递/清账形态逐字不动；组号 [191]（[190] 为同车裁定线 RA 组、合流时组版对账））"
# FR191-1 撤销单点本体：EMODEL 内定义恰
# 一处，函数体含三元组清账（focusBlockId/
# pendingCaretOffset/pendingSelection-
# Length）+ 撤销记行；清账点在 EMODEL 内
# 恰二（restoreSelection 无目标收口 + 本
# 单点），新增第三清账点即红。
FR191BODY="$(awk '/func revokePendingFocusRequest/{f=1} f{print} f&&/^    }$/{exit}' "$EMODEL")"
if [ "$(grep -c 'func revokePendingFocusRequest' "$EMODEL")" = 1 ] \
   && [ "$(grep -c 'focusBlockId = nil' "$EMODEL")" = 2 ] \
   && echo "$FR191BODY" | grep -q 'focusBlockId = nil' \
   && echo "$FR191BODY" | grep -q 'pendingCaretOffset = nil' \
   && echo "$FR191BODY" | grep -q 'pendingSelectionLength = 0' \
   && echo "$FR191BODY" | grep -q 'if let target, focusBlockId != target' \
   && echo "$FR191BODY" | grep -q 'EDIT focus revoke'; then
  ok "FR191-1 撤销单点（定义恰一 + 三元组清账 + 目标限定守卫 + 记行 + 清账点恰二）"
else
  bad "FR191-1 撤销单点漂移"
fi
# FR191-2 done 收口：finishEditing 内先撤
# 销后辞焦（revoke 行序在 sendAction 之前、
# 无条件形 via=done）。
FR191DONE="$(awk '/^private func finishEditing\(\)/{f=1} f{print} f&&/^\}/{exit}' "$EVIEW")"
FR191R="$(echo "$FR191DONE" | grep -n 'revokePendingFocusRequest(via: "done")' | cut -d: -f1)"
FR191S="$(echo "$FR191DONE" | grep -n 'sendAction' | cut -d: -f1)"
if [ -n "$FR191R" ] && [ -n "$FR191S" ] \
   && [ "$FR191R" -lt "$FR191S" ]; then
  ok "FR191-2 done 收口（finishEditing 先撤销后辞焦）"
else
  bad "FR191-2 done 收口漂移（revoke=$FR191R send=$FR191S）"
fi
# FR191-3 失焦收口：textViewDidEndEditing
# 内目标限定撤销（target = 本块 id）。
FR191END="$(awk '/func textViewDidEndEditing/{f=1} f{print} f&&/^        }$/{exit}' "$ETEXT")"
if echo "$FR191END" | grep -q 'revokePendingFocusRequest(' \
   && echo "$FR191END" | grep -q 'target: parent.block.id'; then
  ok "FR191-3 失焦收口（DidEndEditing 目标限定撤销）"
else
  bad "FR191-3 失焦收口漂移"
fi
# FR191-4 删除收口：deleteBlock 内目标限
# 定撤销（target = 被删块 id）。
FR191DEL="$(awk '/func deleteBlock/{f=1} f{print} f&&/^    }$/{exit}' "$EMODEL")"
if echo "$FR191DEL" | grep -q 'revokePendingFocusRequest(' \
   && echo "$FR191DEL" | grep -q 'target: b.id'; then
  ok "FR191-4 删除收口（deleteBlock 目标限定撤销）"
else
  bad "FR191-4 删除收口漂移"
fi
# FR191-5 记行登记：撤销记行锚入覆盖普查
# 清单 editor 模块（DC181 双向对账覆盖）。
if grep -q '"EDIT focus revoke"' MomentDiagCoverage.swift \
   && grep -q '"EDIT focus revoke' "$EMODEL"; then
  ok "FR191-5 撤销记行 + 普查登记"
else
  bad "FR191-5 记行/登记缺失"
fi
# FR191-6 消费面形态守恒（防消费方补丁回
# 潮）：ETEXT 内 focusBlockId 清账恰三处
# （既有投递成功异步清/认领耗尽清/已聚焦
# 落点异步清）、EVIEW 内零清账；投递单点
# consumeFocusRequest 与入窗补认领在位。
if [ "$(grep -c 'focusBlockId = nil' "$ETEXT")" = 3 ] \
   && [ "$(grep -c 'focusBlockId = nil' "$EVIEW")" = 0 ] \
   && grep -q 'private func consumeFocusRequest' "$ETEXT" \
   && grep -q 'private func attemptPendingFocusClaim' "$ETEXT"; then
  ok "FR191-6 消费面形态守恒（清账恰三 + 投递单点在位）"
else
  bad "FR191-6 消费面漂移（ETEXT nil=$(grep -c 'focusBlockId = nil' "$ETEXT") EVIEW nil=$(grep -c 'focusBlockId = nil' "$EVIEW")）"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191])"; else echo "FAIL"; exit 1; fi
echo "[192] 结转格首跑红裁定锁（fix_carryover_adjudicate，0.9.92 装机首跑两红定级后修场景侧、产品码零改动：① home_scroll_perf 步 3 rows_sync_settled——对账行为「呈现行集变化时才发」的事件行、本步不产生变化，旧步窗等待靠步 2 同步播种阻塞主线程后的对账积压溢入（0.9.89 settle 103ms 即积压），SD 增量组装后积压排空不再可靠、且 count=0 空转必红（run 37ce7d94 实证步 1/2 ms=0、无快照行、步内零对账行）；改锚播种动作起点（步 2 记 seedWindowStart、步 3 自锚回读 DiagLog.today、firstFrameSettleMs 锚同步前移）+ count=0 明示豁免（不空等、量测不记）。② cover_bucket_direct 步 1——判读面为视图级实现面、旧形无任何步建立「夹具卡在视口内」前提（首跑实证：行集含夹具而面零注册、b0 零加载行、探针 miss）；prime/return 改经前提密封（编辑器/dest 先收）+ cover_row_present 行集分开判读 + revealCoverFace 揭示扫掠，判读强度不变。组号合流改判 [192]（本线自编 [191]；[190]=RA190、[191]=FR191 已定号），锁值/判据以本组为准）"
BSCEN192="$(awk '/static func homeScrollPerfSteps/,/static func perfSeed/' "$BSCEN")"
# CA192-1 播种锚一写一读 + settle 量测锚
# 前移至动作点（摘写/改锚即红）。
if [ "$(printf '%s' "$BSCEN192" | grep -c 'ctx.scratch\["seedWindowStart"\] =')" = 1 ] \
   && [ "$(printf '%s' "$BSCEN192" | grep -c '"seedWindowStart"\] as? Double')" = 1 ] \
   && printf '%s' "$BSCEN192" | grep -q '(e.ts - seedAnchor) \* 1000'; then
  ok "CA192-1 播种锚一写一读 + settle 量测锚前移"
else
  bad "CA192-1 播种锚漂移（w=$(printf '%s' "$BSCEN192" | grep -c 'ctx.scratch\["seedWindowStart"\] =') r=$(printf '%s' "$BSCEN192" | grep -c '"seedWindowStart"\] as? Double'))"
fi
# CA192-2 count=0 明示豁免：豁免判定与量
# 测守门（非豁免才记 settle）同在。
if printf '%s' "$BSCEN192" | grep -q 'exempt (count=0: ' \
   && printf '%s' "$BSCEN192" | grep -q 'let settleExempt = count == 0' \
   && printf '%s' "$BSCEN192" | grep -q 'settled, !settleExempt'; then
  ok "CA192-2 count=0 明示豁免（不空等、不冒充落定）"
else
  bad "CA192-2 豁免口径漂移"
fi
COVER192="$(awk '/^enum UITestScenarioCoverBucket/,/^enum UITestScenarioTapMatrix/' "$UITEST")"
# CA192-3 行集分开判读 + 揭示扫掠定义与两
# 调用点（prime/return 各一）。
if printf '%s' "$COVER192" | grep -q 'cover_row_present' \
   && [ "$(printf '%s' "$COVER192" | grep -c 'revealCoverFace(ctx)')" = 2 ] \
   && printf '%s' "$COVER192" | grep -q 'static func revealCoverFace'; then
  ok "CA192-3 封面行集判读 + 揭示扫掠（prime/return 两调用）"
else
  bad "CA192-3 封面前提密封漂移（reveal=$(printf '%s' "$COVER192" | grep -c 'revealCoverFace(ctx)'))"
fi
# CA192-4 prime 旧裸等退役：封面段内
# 15000ms 轮询只剩洪流相一处。
if [ "$(printf '%s' "$COVER192" | grep -c 'timeoutMs: 15000')" = 1 ]; then
  ok "CA192-4 prime 旧裸等退役（15000 仅洪流相）"
else
  bad "CA192-4 裸等残留（n=$(printf '%s' "$COVER192" | grep -c 'timeoutMs: 15000'))"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193])"; else echo "FAIL"; exit 1; fi
echo "[194] 0.9.93 装机三格未决裁定锁（fix_adjudicate_0993_cells：格一 roundtrip 步 2 = 公式仓暖缓存前提未立（store 记行每键每进程恰一次、暖态下链事件永不发生，产品无罪）→ slashStep 步首清仓密封，前提由场景自建、断言逐字不变；格二 cover 步 3 = 产品路由错误（laneCache 按桶值分池、双桶同值 2048 判据恒真、两池实为一池 96MB、驻留收编直读错池落空，CV188 锁随机制改判为显式 lane，见 [188] 注）；格三 scroll 步 8 = 参考集口径错位（镜像派生集冒充 storage 真值）→ 真值改 storage 直读 + 差集逐 id 留账 + 镜像分叉降量测；附带格 G3 = undo 景末步补删目标块撤销判读（目标限定负对照同格）。组号 [194]（[193] 为并行线 fix_bg_transition_flash 预占，组版合流时其段落先行、本组随后））"
# AJ194-1 格一清仓钩子 + 步首密封位（钩
# 子摘条目 + 排队两面、调用在 beginMdEdit
# 之前——密封晚于入编辑即与既有渲染相遇、
# 前提不成立）。
AJ194STORE="$(awk '/func evictAllForTex/,/^    }/' "$MSTORE")"
AJ194SLASH="$(awk '/static func slashStep/,/static func reentryStep/' "$UITEST")"
AJ194EVICTPOS="$(printf '%s' "$AJ194SLASH" | grep -n 'evictAllForTex("x")' | head -1 | cut -d: -f1)"
AJ194EDITPOS="$(printf '%s' "$AJ194SLASH" | grep -n 'beginMdEdit' | head -1 | cut -d: -f1)"
if printf '%s' "$AJ194STORE" | grep -q 'entries = entries.filter' \
   && printf '%s' "$AJ194STORE" | grep -q 'queue.removeAll' \
   && [ -n "$AJ194EVICTPOS" ] && [ -n "$AJ194EDITPOS" ] \
   && [ "$AJ194EVICTPOS" -lt "$AJ194EDITPOS" ]; then
  ok "AJ194-1 格一清仓密封（store 按 tex 摘条目+排队、slashStep 步首 beginMdEdit 前调用）"
else
  bad "AJ194-1 格一清仓密封漂移（evict=$AJ194EVICTPOS edit=$AJ194EDITPOS）"
fi
# AJ194-2 格二收编池口径 + 封面景探针
# lane（收编经 laneCache(.standard) 单点、
# coverProbe 显式 .cover——任一回落直读/
# 缺省，收编与判读即失真）。
if [ "$(grep -c 'laneCache(lane: .standard)' "$MDEC")" = 1 ] \
   && printf '%s' "$(awk '/static func coverProbe/,/^    }/' "$UITEST")" | grep -q 'lane: .cover'; then
  ok "AJ194-2 格二收编/探针 lane 口径（收编读 standard 池、封面探针显式 .cover）"
else
  bad "AJ194-2 格二 lane 口径漂移（adopt=$(grep -c 'laneCache(lane: .standard)' "$MDEC"))"
fi
# AJ194-3 格三真值源：步 8 段内 storage
# 直读在位 + 差集/分叉量测在位 + Library
# 真值面定义恰一。
AJ194S8="$(awk '/label: "staged reload equivalence/,/label: "open fixture memo"/' "$BSCEN")"
if printf '%s' "$AJ194S8" | grep -q 'lib.storageParsedItems()' \
   && printf '%s' "$AJ194S8" | grep -q 'let visibleTruth = stored' \
   && printf '%s' "$AJ194S8" | grep -q '"stagedFirstDiffIds"' \
   && printf '%s' "$AJ194S8" | grep -q '"mirrorDivergenceCount"' \
   && [ "$(grep -c 'func storageParsedItems()' "$LIBRARY")" = 1 ]; then
  ok "AJ194-3 格三真值改 storage 直读（+差集逐 id 留账 + 镜像分叉量测）"
else
  bad "AJ194-3 格三真值源漂移"
fi
# AJ194-4 G3 步在册 + 格内四断言（正格
# 撤销判读 + 目标限定负对照 + 记行格）。
AJ194UNDO="$(awk '/^enum UITestScenarioUndoRedo/,/^enum UITestScenarioImageSeated/' "$UITEST")"
if [ "$(printf '%s' "$AJ194UNDO" | grep -c 'revokeDeleteStep()')" = 2 ] \
   && printf '%s' "$AJ194UNDO" | grep -q 'g3_other_delete_keeps_request' \
   && printf '%s' "$AJ194UNDO" | grep -q 'g3_focus_cleared' \
   && printf '%s' "$AJ194UNDO" | grep -q 'g3_revoke_logged' \
   && printf '%s' "$AJ194UNDO" | grep -q 'via=delete'; then
  ok "AJ194-4 G3 删目标块撤销格（undo 景末步：置下→删他块负对照→删目标块撤销+记行）"
else
  bad "AJ194-4 G3 格漂移（revokeDeleteStep refs=$(printf '%s' "$AJ194UNDO" | grep -c 'revokeDeleteStep()'))"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194])"; else echo "FAIL"; exit 1; fi
echo "[195] 0.9.94 装机三格未决裁定锁（fix_adjudicate_0994_cells：格一 bg 闪白校准 = 采样器/应用帧率配置面（DisplayLink 未申请帧率范围 + Info.plist 未声明高刷支持，iPhone 钳 60Hz；用户确认低电量未开、环境压帧排除）→ 采样器显式申请 120Hz + plist 声明键 + 校准分检出/前提两面（premise_unmet 与 pale 检出分开）；格二 cover 步 3 读数 pin = pin ∧ cover 并存、探针 pin 先行遮蔽池态（量法）→ 封面探针改池直读 probePoolImage、pin 并存另报，via 语义不动；格三 scroll 步 7 = 场景前提（种子 i%25 置顶、夹具首篇开局 pinned，旧形假设未置顶 + 绝对计数归因）→ 基线锚归因 + 期望由掀后实测状态派生 + 复用不变量 built<=2，产品增量机制真机逐值证成、无罪。组号 [195]（[193]/[194] 已占））"
# AJ195-1 格一帧率申请 + 高刷声明 + 校准
# 两面分判（申请在采样器单点 start()、
# 声明键在构建脚本 plist 恰一、校准断言
# 名分立 + premise_unmet 标注在位、旧揉
# 合名 sampler_calibration 退役零残留）。
AJ195SAMPLER="$(awk '/final class BgFlashSampler/,/enum UITestScenarioBgFlash/' "$UITEST")"
if printf '%s' "$AJ195SAMPLER" | grep -q 'preferredFrameRateRange' \
   && printf '%s' "$AJ195SAMPLER" | grep -q 'CAFrameRateRange(minimum: 80' \
   && [ "$(grep -c 'CADisableMinimumFrameDurationOnPhone' "$SH")" = 1 ] \
   && grep -q 'sampler_detects_gap' "$UITEST" \
   && grep -q 'sampler_rate_premise' "$UITEST" \
   && grep -q 'premise_unmet' "$UITEST" \
   && ! grep -q 'sampler_calibration' "$UITEST"; then
  ok "AJ195-1 格一帧率配置（采样器申请 120Hz + plist 高刷声明 + 校准检出/前提分判）"
else
  bad "AJ195-1 格一帧率配置漂移（range=$(printf '%s' "$AJ195SAMPLER" | grep -c 'preferredFrameRateRange') key=$(grep -c 'CADisableMinimumFrameDurationOnPhone' "$SH"))"
fi
# AJ195-2 格二池直读探针（定义恰一、体
# 内无 pin 咨询——池驻留判读不得再被会
# 话驻留层遮蔽；封面探针经它读 + pin 并
# 存另报在位）。
AJ195POOL="$(awk '/static func probePoolImage/,/^    }/' "$MDEC")"
if [ "$(grep -c 'static func probePoolImage(' "$MDEC")" = 1 ] \
   && printf '%s' "$AJ195POOL" | grep -q 'laneCache(lane: lane)' \
   && ! printf '%s' "$AJ195POOL" | grep -q 'pinImages' \
   && printf '%s' "$(awk '/static func coverProbe/,/^    }/' "$UITEST")" | grep -q 'probePoolImage(' \
   && printf '%s' "$(awk '/static func coverProbe/,/^    }/' "$UITEST")" | grep -q 'lane: .cover' \
   && [ "$(grep -c 'coverPinEngaged' "$UITEST")" -ge 2 ]; then
  ok "AJ195-2 格二池直读（probePoolImage 无 pin 咨询 + coverProbe 池读 + pin 并存另报）"
else
  bad "AJ195-2 格二池直读漂移（pool=$(grep -c 'static func probePoolImage(' "$MDEC") pinRefs=$(grep -c 'coverPinEngaged' "$UITEST"))"
fi
# AJ195-3 格三步 7 归因与期望（基线锚三
# 段 + 状态派生 miss + 复用不变量；旧绝
# 对计数轮询退役零残留）。
AJ195S7="$(awk '/label: "incremental regroup \(D2\)"/,/label: "staged reload equivalence \(D3\)"/' "$BSCEN")"
if printf '%s' "$AJ195S7" | grep -q 'assembleCount() > base1' \
   && printf '%s' "$AJ195S7" | grep -q 'assembleCount() > base2' \
   && printf '%s' "$AJ195S7" | grep -q 'assembleCount() > base3' \
   && printf '%s' "$AJ195S7" | grep -q 'func fixtureInRest' \
   && printf '%s' "$AJ195S7" | grep -q 'p2?.miss == miss2' \
   && printf '%s' "$AJ195S7" | grep -q 'p3?.miss == miss3' \
   && printf '%s' "$AJ195S7" | grep -q 'p.reused >= p.total - 2' \
   && ! printf '%s' "$AJ195S7" | grep -q 'assembleLines().count >='; then
  ok "AJ195-3 格三步 7（基线锚归因 + 掀后状态派生期望 + built<=2 复用不变量）"
else
  bad "AJ195-3 格三步 7 漂移（base1=$(printf '%s' "$AJ195S7" | grep -c 'assembleCount() > base1'))"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195])"; else echo "FAIL"; exit 1; fi
echo "[196] 0.9.95 装机两格未决裁定锁（fix_adjudicate_0995_cells：格一 cover 步 5 via=disk = 量法前提证伪（注册条目消失≠新一轮 load——加载器跨视图注销/重实现存活、步 5 所读 via 为步 1 首载陈值；run b9ddc88c Diag 时间线对读：注销 …478643/重注册 …478668 后至 run 终零 load 行、run 后新鲜面首载 via=cover sync=1）→ via 分支键改 Diag load 账（会话收口锚 = 末个 IMG pin end 配平、锚后首个 IMG present 定回程 load），coverFaceGone 记账退役零残留；格二 scroll 步 9 editor_settled 超时 = 判据构造不可达（CREATE settle 只为刚新建的那篇发：Library.createTrace 单槽、EditorModel.init 按 id 认领即清；种子 create() 连铸后槽内只剩末篇痕、本步开 count/2 篇在 count>=3 永等不到，非开篇慢）→ 落定判据改普通开篇证据对（TRANSITION kind=open 行 + 在席登记），openMs 以证据行 ts 量、口径不变。两格产品皆无罪、断言强度不降）"
# AJ196-1 格一 via 改判（分支键 = Diag
# load 账：pin end 收口锚 + 锚后 IMG
# present 定回程 load；旧记账退役零残留）。
AJ196RET="$(awk '/static func returnStep/,/enum UITestScenarioTapMatrix/' "$UITEST")"
if printf '%s' "$AJ196RET" | grep -q 'sessionEndAnchor' \
   && printf '%s' "$AJ196RET" | grep -q 'IMG pin end' \
   && printf '%s' "$AJ196RET" | grep -q 'returnLoadVia' \
   && printf '%s' "$AJ196RET" | grep -q 'IMG present fid=' \
   && printf '%s' "$AJ196RET" | grep -q 'via=cover (return load)' \
   && printf '%s' "$AJ196RET" | grep -q 'no return load (image ' \
   && [ "$(grep -c 'coverFaceGone' "$UITEST")" = 0 ]; then
  ok "AJ196-1 格一 via 改判（pin end 锚 + 锚后首个 IMG present 定回程 load、coverFaceGone 零残留）"
else
  bad "AJ196-1 格一 via 改判漂移（anchor=$(printf '%s' "$AJ196RET" | grep -c 'sessionEndAnchor') gone=$(grep -c 'coverFaceGone' "$UITEST"))"
fi
# AJ196-2 格二步 9 判据改判（落定 = 转场
# 行 + 在席；旧 CREATE settle 等待退役、
# 该段内零残留；openMs 证据行量测在位）。
AJ196S9="$(awk '/label: "open fixture memo"/,/label: "close editor/' "$BSCEN")"
if printf '%s' "$AJ196S9" | grep -q 'TRANSITION id=' \
   && printf '%s' "$AJ196S9" | grep -q 'kind=open' \
   && printf '%s' "$AJ196S9" | grep -q 'TRANSITION kind=open' \
   && printf '%s' "$AJ196S9" | grep -q 'EditorSeatRegistry' \
   && printf '%s' "$AJ196S9" | grep -q '"openMs"' \
   && printf '%s' "$AJ196S9" | grep -q 'name: "editor_settled"' \
   && ! printf '%s' "$AJ196S9" | grep -q '"CREATE settle "'; then
  ok "AJ196-2 格二步 9 判据（TRANSITION kind=open + 在席、CREATE settle 等待零残留、openMs 在位）"
else
  bad "AJ196-2 格二步 9 判据漂移（trans=$(printf '%s' "$AJ196S9" | grep -c 'TRANSITION id=') create=$(printf '%s' "$AJ196S9" | grep -c 'CREATE settle'))"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196])"; else echo "FAIL"; exit 1; fi
echo "[197] 语言即时刷新机制锁（fix_i18n_live_refresh：0.9.95 真机实报——语言切走切回后设置页文字大小展开块整块冻结旧语言；定因 = 该子树 body 内经 Lang.t 现读文案却未持 LangStore 观察，父级（SettingsView）重演算时其入参零变更、子树被 SwiftUI 跳过。根治 = 全 App 规矩收口：凡 body 内消费 Lang.t/Lang.tf 的 View/ViewModifier 必持 LangStore 观察（@EnvironmentObject/@ObservedObject），普查 14 处缺失全量补齐（TextSize 三件/块视图六件/EditorHeader/CardEditSheets/BridgeSettings/ChromeView/WatchdogBar/开屏图标）；非 View 消费（SlashCmd/Weather.Now 计算属性、TitleTextField representable 经 updateUIView 刷占位）为裁定豁免、不入本锁。字体跟随审计同批：UIFont 构造单点 FontFactory 不变，锁外白名单仅 capsuleHeight 量测基准 2 处；.system(size:) 无显式 weight 形态经环境 legibility 跟随、不算绕开，带 weight 形态锁外出零。组号 [197]（[196] 已由 0.9.96 线占））"
# IL197-1 消费面观察全覆盖（结构扫描：
# View/ViewModifier 结构体内含 Lang.t/tf
# 调用 ⟹ 同体内必有 LangStore 观察声明）。
if python3 - . <<'PYEOF'
import re, sys
from pathlib import Path
root = Path(sys.argv[1])
def structs(text):
    out = []
    for m in re.finditer(
            r'(struct)\s+(\w+)[^{]*\{', text):
        start = m.start(); i = m.end() - 1
        depth = 0; j = i
        while j < len(text):
            if text[j] == '{': depth += 1
            elif text[j] == '}':
                depth -= 1
                if depth == 0: break
            j += 1
        out.append((m.group(2), text[start:j + 1],
                    text[m.start():m.end()]))
    return out
bad = []
for f in sorted(root.glob("*.swift")):
    text = f.read_text(encoding="utf-8")
    for name, body, header in structs(text):
        conf = header[header.find(':'):] \
            if ':' in header else ''
        if not re.search(r'(?<![A-Za-z])View(?![A-Za-z])'
                         r'|(?<![A-Za-z])ViewModifier'
                         r'(?![A-Za-z])', conf):
            continue
        if 'Lang.t(' not in body \
                and 'Lang.tf(' not in body:
            continue
        if not re.search(
                r'@(EnvironmentObject|ObservedObject)'
                r'[^\n]*LangStore', body):
            bad.append(f"{f.name}:{name}")
if bad:
    print("  unobserved Lang consumers:",
          ", ".join(bad))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "IL197-1 Lang 消费面观察全覆盖（View/ViewModifier 内 Lang.t 必持 LangStore 观察）"
else
  bad "IL197-1 有 Lang 消费面缺 LangStore 观察（见上清单）"
fi
# IL197-2 渲染探针 + 面 + 场景步在位。
if [ "$(grep -c 'RenderedLangProbe.record' "$TSIZE")" -ge 8 ] \
   && grep -q 'enum RenderedLangProbe' "$LANGF" \
   && grep -q '"settings.textsize"' "$TSIZE" \
   && grep -q '"toggleExpand"' "$TSIZE" \
   && grep -q '"fontLegibility"' "$TSIZE" \
   && grep -q '"firstRowRendered"' "$SETVIEWS" \
   && grep -q '"firstGroupTitleRendered"' "$HOMEF" \
   && [ "$(grep -c 'languageLiveRefreshStep' "$UITEST")" -ge 2 ]; then
  ok "IL197-2 渲染探针/面/场景步在位（textsize 七槽 + gestures/home 回读 + FontHub 三读 + 两跳步）"
else
  bad "IL197-2 探针或场景步缺失（probe=$(grep -c 'RenderedLangProbe.record' "$TSIZE") step=$(grep -c 'languageLiveRefreshStep' "$UITEST"))"
fi
# IL197-3 字体构造单点守恒（工厂外 UIFont
# 直造仅 capsuleHeight 量测基准白名单 2 处；
# .system(size:weight:) 显式字重形态外出零）。
FONTOUT=$(for f in ./*.swift; do
  [ "$f" = "./MomentFontFactory.swift" ] \
    && continue
  grep -q 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(' "$f" \
    && echo "$f"
done)
FONTN=$(for f in ./*.swift; do
  [ "$f" = "./MomentFontFactory.swift" ] \
    && continue
  grep -h 'UIFont\.systemFont(\|UIFont\.monospacedSystemFont(' "$f"
done | sed 's/^ *//' | grep -v '^//' \
  | grep -c .)
SYSW=$(for f in ./*.swift; do
  [ "$f" = "./MomentFontFactory.swift" ] \
    && continue
  grep -h '\.system(size:[^)]*weight:' "$f"
done | sed 's/^ *//' | grep -v '^//' \
  | grep -c .)
if [ "$FONTOUT" = "./MomentEditorView.swift" ] \
   && [ "$FONTN" = 2 ] && [ "$SYSW" = 0 ]; then
  ok "IL197-3 字体构造单点守恒（工厂外直造 = 白名单量测基准 2 处、显式字重 .system 外出零）"
else
  bad "IL197-3 字体单点漂移（out=$FONTOUT n=$FONTN sysw=$SYSW）"
fi

echo "[198] 键值覆盖补全锁（fix_i18n_live_refresh 键值普查：既有 [9] 五语键集合恒等 + 深检 7a 占位符齐平 + 7b 僵尸键（含 D1–D7 动态认领）已锁存量，本组补三处实测缺口——① 值完整性（五包逐值非空、值≠键名本身的未译残留）此前无门；② Swift 引用 ⊆ 包的 [9] 扫描只读两文件，本组扩全域 *.swift；③ Web 引用 ⊆ 包（含 rsx 转义引号形态）此前无门。死键口径以深检 7b 为准（本线窄口径初查 25 键经抽验均为 Web rsx 转义引用，伪影销账）。组号 [198]）"
if python3 - "$LANGDIR" . ../../web/src <<'PYEOF'
import json, re, sys
from pathlib import Path
langdir, appdir, websrc = sys.argv[1:4]
codes = ["zh-CN", "zh-TW", "en-US",
         "ja-JP", "ko-KR"]
packs = {}
for c in codes:
    with open(f"{langdir}/{c}.json",
              encoding="utf-8") as f:
        packs[c] = json.load(f)
keys = set(packs["zh-CN"])
problems = []
for c in codes:
    for k, v in packs[c].items():
        if not isinstance(v, str) or not v.strip():
            problems.append(f"empty:{c}:{k}")
        elif v == k:
            problems.append(f"residue:{c}:{k}")
keyshape = re.compile(
    r'^[a-z][a-z0-9_]*(\.[a-z0-9_]+)+$')
swift_refs = set()
for f in Path(appdir).glob("*.swift"):
    src = f.read_text(encoding="utf-8")
    # 闭合括号紧随字面量才算整键引用；
    # 前缀拼接族（"bridge.scope_" + …）不入。
    for m in re.finditer(
            r'Lang\.tf?\(\s*"([a-z0-9_.]+)"\s*\)',
            src):
        swift_refs.add(m.group(1))
for k in sorted(swift_refs - keys):
    problems.append(f"swift-missing:{k}")
web_refs = set()
pats = [r'i18n::tf?\(\s*"([^"]+)"',
        r'i18n::tf?\(\\"([^\\"]+)\\"']
for f in Path(websrc).rglob("*.rs"):
    src = f.read_text(encoding="utf-8",
                       errors="replace")
    for p in pats:
        for m in re.finditer(p, src):
            if keyshape.match(m.group(1)):
                web_refs.add(m.group(1))
for k in sorted(web_refs - keys):
    problems.append(f"web-missing:{k}")
if problems:
    print("  coverage problems:",
          ", ".join(problems[:20]))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "IL198-1 值完整性 + 双端引用 ⊆ 包（五包逐值非空/无键名残留、Swift 全域与 Web 引用无缺键）"
else
  bad "IL198-1 键值覆盖有缺（见上清单）"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198])"; else echo "FAIL"; exit 1; fi
echo "[199] 图文卡种子占位文走键锁（fix_seed_placeholder_i18n，用户 2026-12-01 裁定双端同改走键：图文卡/图文行斜杠建卡的种子占位文旧为双端硬编码字面量落数据——原生 MomentEditorModel 与 Web ops.rs 各一份、恒中文；改判写入时经语言包键 media.imgtext_seed / media.imgtext_row_seed 按当前语言解析（与标题回退 editor.untitled 落盘同式）、落盘仍为纯文本、双端文档形态不变，存量文档已落盘字面量是用户内容不在本锁面。组号 [199]（[197]/[198] 为先行合流的 fix_i18n_live_refresh 占用））"
# SP199-1 字面量零残留（两端落码文件）+
# SP199-2 双端写入点经键解析在位。
WEBOPS=../../web/src/editor/ops.rs
if [ "$(grep -c '点击输入文字' "$EMODEL")" = 0 ] \
   && [ "$(grep -c '点击输入说明文字' "$EMODEL")" = 0 ] \
   && [ "$(grep -c '点击输入文字' "$WEBOPS")" = 0 ] \
   && [ "$(grep -c '点击输入说明文字' "$WEBOPS")" = 0 ] \
   && grep -q 'Lang.t("media.imgtext_seed")' "$EMODEL" \
   && grep -q 'Lang.t("media.imgtext_row_seed")' "$EMODEL" \
   && grep -q 'i18n::t("media.imgtext_seed")' "$WEBOPS" \
   && grep -q 'i18n::t(' "$WEBOPS" \
   && grep -q 'media.imgtext_row_seed' "$WEBOPS"; then
  ok "SP199-1/2 种子占位文字面量双端零残留 + 写入点经 media.imgtext_seed/media.imgtext_row_seed 解析"
else
  bad "SP199-1/2 种子占位文走键漂移（swift=$(grep -c '点击输入文字' "$EMODEL")/$(grep -c 'media.imgtext_seed' "$EMODEL") web=$(grep -c '点击输入文字' "$WEBOPS")/$(grep -c 'media.imgtext_seed' "$WEBOPS"))"
fi
# SP199-3 两新键五包齐备（键集等集的整体
# 口径由 [9]/深检/[198] 守，本锁只钉本批
# 两键：五包皆有、值非空、zh-CN 逐字守恒）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
langdir = sys.argv[1]
want = {"media.imgtext_seed": "点击输入文字",
        "media.imgtext_row_seed": "点击输入说明文字"}
ok = True
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    with open(f"{langdir}/{c}.json", encoding="utf-8") as f:
        pack = json.load(f)
    for k, zh in want.items():
        v = pack.get(k)
        if not isinstance(v, str) or not v.strip():
            ok = False
        elif c == "zh-CN" and v != zh:
            ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SP199-3 media.imgtext_seed/media.imgtext_row_seed 五包齐备（非空、zh-CN 逐字守恒）"
else
  bad "SP199-3 种子占位文新键五包不齐"
fi

echo "[200] 工厂种子文走键第二批锁（fix_factory_seed_i18n_2，用户 2026-12-01 裁定同类两处也双端走键、双端工厂普查同类全集一并纳入：callout 空正文种子/列表空正文种子仅 Web ops.rs apply_true_block_form 有写点（原生斜杠转换保 runs、空即空，无同写点，普查定形）；行内命令无选区占位与链接无选区字面文本双端有写点——原生 MomentEditorModel、Web editor.js 桥内 applyInline/__mnApplyLink（桥本体静态 include_str 无从查包，装载时由 bridge_wire 在同一 eval 串头部以当前语言解析 editor.inline_seed/editor.link_seed 注入 window 全局，两条调用路径共用）。四键五语齐补 518→522，写入时解析落盘纯文本、存量不迁移，与第一批 [199] 同口径。组号 [200]）"
WEBJS=../../web/src/editor/js/editor.js
WEBWIRE=../../web/src/editor/hooks/bridge_wire.rs
# FS200-1 Web ops.rs 生产面（首个 #[cfg(test)]
# 之前）字面量零残留 + 写入点经键在位。测试段
# 的期望值断言以 zh-CN 解析值为准、不在本锁面。
if [ "$(awk '/#\[cfg\(test\)\]/{exit} {print}' "$WEBOPS" | grep -c '"提示内容"')" = 0 ] \
   && [ "$(awk '/#\[cfg\(test\)\]/{exit} {print}' "$WEBOPS" | grep -c '"列表项"')" = 0 ] \
   && grep -q 'i18n::t("editor.callout_seed")' "$WEBOPS" \
   && grep -q 'i18n::t("editor.list_seed")' "$WEBOPS"; then
  ok "FS200-1 ops.rs 生产面种子字面量零残留 + 写入点经 editor.callout_seed/editor.list_seed 解析"
else
  bad "FS200-1 ops.rs 种子文走键漂移（callout=$(grep -c 'editor.callout_seed' "$WEBOPS") list=$(grep -c 'editor.list_seed' "$WEBOPS"))"
fi
# FS200-2 editor.js 字面量零残留 + 桥种子
# 注入（bridge_wire 经键解析）在位。
if [ "$(grep -c "'文字'" "$WEBJS")" = 0 ] \
   && [ "$(grep -c '链接文字' "$WEBJS")" = 0 ] \
   && grep -q '__mnSeedInline' "$WEBJS" \
   && grep -q '__mnSeedLink' "$WEBJS" \
   && grep -q 'i18n::t("editor.inline_seed")' "$WEBWIRE" \
   && grep -q 'i18n::t("editor.link_seed")' "$WEBWIRE"; then
  ok "FS200-2 editor.js 种子字面量零残留 + bridge_wire 经 editor.inline_seed/editor.link_seed 注入"
else
  bad "FS200-2 editor.js 种子文走键漂移（inline=$(grep -c '__mnSeedInline' "$WEBJS") link=$(grep -c '__mnSeedLink' "$WEBJS"))"
fi
# FS200-3 原生写入点经键在位 + 字面量写形
# 零残留（写形口径：带引号的 run 字面量与链接
# 字面文本；注释中概念性提及不在本锁面）。
if [ "$(grep -c '"==文字=="' "$EMODEL")" = 0 ] \
   && [ "$(grep -c '"text": "文字"' "$EMODEL")" = 0 ] \
   && [ "$(grep -c '链接文字' "$EMODEL")" = 0 ] \
   && grep -q 'Lang.t("editor.inline_seed")' "$EMODEL" \
   && grep -q 'Lang.t("editor.link_seed")' "$EMODEL"; then
  ok "FS200-3 原生行内/链接种子写形零残留 + 写入点经 editor.inline_seed/editor.link_seed 解析"
else
  bad "FS200-3 原生种子文走键漂移（inline=$(grep -c 'editor.inline_seed' "$EMODEL") link=$(grep -c 'editor.link_seed' "$EMODEL"))"
fi
# FS200-4 四新键五包齐备（口径同 SP199-3）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, sys
langdir = sys.argv[1]
want = {"editor.callout_seed": "提示内容",
        "editor.list_seed": "列表项",
        "editor.inline_seed": "文字",
        "editor.link_seed": "链接文字"}
ok = True
for c in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    with open(f"{langdir}/{c}.json", encoding="utf-8") as f:
        pack = json.load(f)
    for k, zh in want.items():
        v = pack.get(k)
        if not isinstance(v, str) or not v.strip():
            ok = False
        elif c == "zh-CN" and v != zh:
            ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "FS200-4 editor.callout_seed/editor.list_seed/editor.inline_seed/editor.link_seed 五包齐备（非空、zh-CN 逐字守恒）"
else
  bad "FS200-4 第二批新键五包不齐"
fi

echo "[201] 天气城市名区级解析（fix_native_weather_district：原生旧序以 CLGeocoder 为首选——其 locality 只到地级市、区级 subLocality 从未被读，且 geocoder 对国内坐标几乎恒有回值、其后的和风 GeoAPI 反查实际不可达，区级就此丢失、首页只显市；Web 无此短路、直查 GeoAPI 以 location[0].name（区县级）+ adm2（地级市）经 compose 合成「市+区」。根治 = 原生解析收敛单点 resolveCity 并与 Web fetch_qweather 同序：GeoAPI 反查首选、CLGeocoder 降兜底、IP 城市原文末位；来源标记 citysrc 随 WEATHER fetched 记行落 Diag 供装机对账。组号 [201]：[197]–[200] 为 0.9.97 组版占用、本线基于 main 0.9.96 尾 [196] 续编，合流时本组置于 [200] 后、ALL PASS 清单补 [197]–[200]）"
# WD201-1 解析单点与序：resolveCity 段内
# GeoAPI 反查在 geocoder 调用之前、合成走
# composeCity、三级来源标记齐、末位回 IP。
WD201RES="$(awk '/private func resolveCity/,/^    }$/' "$WEATHER")"
WD201GEO=$(printf '%s' "$WD201RES" | grep -n 'geo/v2/city/lookup' | head -1 | cut -d: -f1)
WD201GC=$(printf '%s' "$WD201RES" | grep -n 'await geocoderCity' | head -1 | cut -d: -f1)
if [ -n "$WD201GEO" ] && [ -n "$WD201GC" ] && [ "$WD201GEO" -lt "$WD201GC" ] \
   && printf '%s' "$WD201RES" | grep -q 'Self.composeCity(adm2:' \
   && printf '%s' "$WD201RES" | grep -q 'return (city, "geoapi")' \
   && printf '%s' "$WD201RES" | grep -q 'return (city, "geocoder")' \
   && printf '%s' "$WD201RES" | grep -q 'return (ipCity, "ip")'; then
  ok "WD201-1 resolveCity 解析序（GeoAPI 区级反查首选 → geocoder 兜底 → IP 末位、composeCity 合成、三级来源标记）"
else
  bad "WD201-1 resolveCity 解析序漂移（geo=${WD201GEO:-none} geocoder=${WD201GC:-none})"
fi
# WD201-2 消费单点与旧短路零残留：fetchQ-
# Weather 只经 resolveCity 解析（段内无
# geocoder 直调、无 geo URL 直拼）；geo
# URL 全文件恰一处（解析单点内）。
WD201FQ="$(awk '/private func fetchQWeather/,/^    }$/' "$WEATHER")"
if printf '%s' "$WD201FQ" | grep -q 'await resolveCity(' \
   && ! printf '%s' "$WD201FQ" | grep -q 'geocoderCity' \
   && ! printf '%s' "$WD201FQ" | grep -q 'geo/v2/city/lookup' \
   && [ "$(grep -c 'geo/v2/city/lookup' "$WEATHER")" = 1 ]; then
  ok "WD201-2 fetchQWeather 经 resolveCity 单点解析（geocoder 直调/geo URL 直拼零残留、geo URL 全文件恰一）"
else
  bad "WD201-2 fetchQWeather 解析消费漂移（resolve=$(printf '%s' "$WD201FQ" | grep -c 'await resolveCity(') geoURL=$(grep -c 'geo/v2/city/lookup' "$WEATHER"))"
fi
# WD201-3 Diag 对账：fetched 记行带 citysrc
# 来源标记（全文件恰一处）、DC181 清单
# WEATHER fetched 锚仍在位。
if [ "$(grep -c 'citysrc=\\(citySource)' "$WEATHER")" = 1 ] \
   && [ "$(grep -c '"WEATHER fetched"' "$DCOV")" = 1 ]; then
  ok "WD201-3 WEATHER fetched 记行 citysrc 来源标记 + DC181 锚在位"
else
  bad "WD201-3 citysrc 记行漂移（src=$(grep -c 'citysrc=\\(citySource)' "$WEATHER") cov=$(grep -c '"WEATHER fetched"' "$DCOV"))"
fi
# WD201-4 双端同源：Web fetch_qweather 同以
# geo 反查 + compose_city(adm2, name) 合成
# （原生首选级与 Web 逐环同源的对账锁）。
WD201WEB="$(awk '/async fn fetch_qweather/,/^}/' ../../web/src/weather.rs)"
if printf '%s' "$WD201WEB" | grep -q 'geo/v2/city/lookup' \
   && printf '%s' "$WD201WEB" | grep -q 'compose_city(adm2, name)'; then
  ok "WD201-4 Web 同源对账（fetch_qweather geo 反查 + compose_city(adm2, name)）"
else
  bad "WD201-4 Web 天气解析同源漂移"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201]"; else echo "FAIL"; exit 1; fi
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][202])"; else echo "FAIL"; exit 1; fi

echo "[202] 新建过渡闪根治锁（fix_create_transition_flicker，用户 2026-12-01 16:58 在 0.9.97 真机实报「点新建进入编辑页过渡期间首页列表卡片闪」：门一当窗归因 proven——用户实点两笔的 Diag 原文示 dest 后 +6ms 首页归组/行派生落、+1/−1 折叠首卡被新建空卡顶替、+53ms 封面细胞换挂（出 att-90e77a64/入 att-uitest-b0）、新挂封面同步池未命中异步磁盘 68ms 才呈图，过渡窗 619ms 内占位面约 2–4 帧即所见之闪；纯打开窗零封面 churn 对照、段速（model 0–3ms/listpass 1）排除。根治双腿：呈现时机——转场宿主在飞发布（push 前置位、落定/取消/无协调器/会话收口四路清）+ NavState.editorFlight + groups/listRowsDerived 两派生点冻结回快照（0.9.50「新行不与转场共演」由禁动画扩为冻结派生，变更落定后一趟呈现、最终状态逐值不变）；呈现连续性——呈现封面驻留单点（syncRowRegistry 对账点呈呈现集 fid、MediaDecode.updateHomeCoverPins 集变才动登记、pinSessionBegin 收编扩双池 standard 优先序 + AJ194-2 字面恰一守恒），封面面任何重挂载恒 via=pin 同步直达、不再押 NSCache 尽力驻留。Diag 新行 IMG homepin set 已登记 DC181 media 锚；create_transition 场景扩同回合新建+打开窗扫步（窗内行派生/封面注册两零断言）。组号 [202]（[201] 为天气区级线 WD201、合流时置于本组之前，总判清单序随合流对账））"
# CF202 机制锁（结构/接线判据；负对照见报告
# §六：摘在飞接线/摘冻结消费/摘驻留驱动任一
# → 对应锁恰红）：
CF202OUT=$(python3 - "$TRANS" "$HOMEF" "$MDEC" "$BSCEN" "$DCOV" <<'PYEOF'
import sys
tr = open(sys.argv[1]).read()
ho = open(sys.argv[2]).read()
md = open(sys.argv[3]).read()
bs = open(sys.argv[4]).read()
dc = open(sys.argv[5]).read()
bad = []
def chk(name, cond, detail=""):
    print(("CF202 OK " if cond else "CF202 FAIL ")
          + name + (" " + detail if detail else ""))
    if not cond:
        bad.append(name)
def seg(text, start, end=None, span=None):
    i = text.find(start)
    if i < 0:
        return ""
    if end is not None:
        j = text.find(end, i)
        return text[i:j] if j > i else ""
    return text[i:i + (span or 3000)]
chk("flight_decl",
    tr.count("var onFlightChange") == 1
    and tr.count("private var flightSession") == 1)
push = seg(tr, "func pushEditor(", span=4200)
chk("flight_push_order",
    0 <= push.find("setFlight(true")
    < push.find("pushViewController(hc")
    and push.count("setFlight(false") >= 2,
    "clear=%d" % push.count("setFlight(false"))
chk("flight_endsession",
    "setFlight(false" in seg(
        tr, "private func endSession(", span=700))
chk("nav_wiring",
    ho.count("@Published var editorFlight = false") == 1
    and ho.count("editorHost.onFlightChange = {") == 1)
grp = seg(ho, "var groups: [MemoGroup] {",
          "assembleGroups()")
chk("freeze_groups",
    "nav.editorFlight" in grp
    and "groupsCache.value" in grp)
rows = seg(ho, "private var listRowsDerived",
           "HomeRows.listRows(")
rows2 = seg(ho, "HomeRows.listRows(", span=2500)
chk("freeze_rows",
    "nav.editorFlight" in rows
    and "presentMarkStore.lastRows" in rows
    and "presentMarkStore.lastRows = rows" in rows2
    and ho.count("var lastRows: [HomeListRow]") == 1)
hp = seg(md, "static func updateHomeCoverPins(",
         span=2800)
# 集字面改判（feat_media_scheduling
# [205]）：驻留集由 fid 集泛化为源键集
# （URL 封面同入），判据随签名改源键形、
# 集变才动登记/注销→登记→预热序不变。
chk("homepin_def",
    md.count("static func updateHomeCoverPins") == 1
    and "orderedSources != homePinSources" in hp
    and "pinSessionEnd(token: token)" in hp
    and "pinSessionBegin(" in hp
    and "sources: orderedSources" in hp
    and "prefetch(sources: orderedSources" in hp)
sync = seg(ho, "private func syncRowRegistry()",
           span=900)
chk("homepin_drive",
    "updateHomeCoverPins(" in sync
    and "coverPair(" in sync)
adopt = seg(md, "static func pinSessionBegin(",
            span=3200)
chk("adopt_dual_pool",
    md.count("laneCache(lane: .standard)") == 1
    and "laneCache(lane: .cover)" in adopt,
    "std=%d" % md.count("laneCache(lane: .standard)"))
chk("dc181_anchor",
    dc.count('"IMG homepin set"') >= 1
    and md.count('"IMG homepin set n=') == 1)
steps = seg(bs, "static func createTransitionSteps",
            "private static func snapshotRestoreDrillSteps")
chk("scene_leg",
    "window_no_rows_derived" in steps
    and "window_no_cover_register" in steps
    and steps.count("createFixture(") >= 2,
    "fixtures=%d" % steps.count("createFixture("))
sys.exit(1 if bad else 0)
PYEOF
)
CF202CODE=$?
echo "$CF202OUT" | sed 's/^/  /'
if [ "$CF202CODE" = 0 ]; then
  ok "CF202 新建过渡闪机制锁全过（在飞发布/派生冻结/呈现封面驻留/收编双池/DC181 锚/场景窗扫）"
else
  bad "CF202 新建过渡闪机制锁漂移（见上 CF202 行）"
fi

echo "[203] 种子占位文可执行覆盖全锁（feat_seed_placeholder_coverage，用户 2026-12-01 裁定六串覆盖全、消灭人工抽验格：[199]/[200] 只锁写入点经键解析（静态），「新建时实际写入值 == 当前语言包解析值」此前无可执行面、0.9.97 装机判读只能人工抽验。本组锁覆盖矩阵完整性——六串逐串必须有归属的可执行覆盖锚：图文/行内/链接四串双端（原生桥场景 seed_placeholder_roundtrip 三语真跑读回 + Web 探针 probe_seed_placeholder 五语真跑读回落盘），callout/list 两串 Web 写点由 ops.rs cargo 两测守 + 原生侧负覆盖（场景断言转换不写种子串、且原生写入面恒不经这两键解析）。缺任一格即红。组号 [203]（[201] 天气区级、[202] 新建过渡闪为同乘 0.9.98 的先行线占用））"
SP203PROBE=../../../../tests/probe_seed_placeholder.mjs
SP203RUNALL=../../../../tests/run_all_tests.sh
# SP203-1 原生场景三件在位：目录注册 +
# .seedBank 夹具 + 场景枚举本体。
if grep -q 'name: "seed_placeholder_roundtrip"' "$UITEST" \
   && grep -q 'case seedBank' "$UITEST" \
   && grep -q 'enum UITestScenarioSeedPlaceholder' "$UITEST"; then
  ok "SP203-1 原生场景 seed_placeholder_roundtrip 注册 + seedBank 夹具 + 场景枚举在位"
else
  bad "SP203-1 原生种子场景缺件（reg=$(grep -c 'seed_placeholder_roundtrip' "$UITEST") fixture=$(grep -c 'case seedBank' "$UITEST"))"
fi
# SP203-2 Web 探针在位 + run_all 登记 +
# 探针覆盖四串 Web 写点键名。
if [ -f "$SP203PROBE" ] \
   && grep -q 'probe_seed_placeholder' "$SP203RUNALL" \
   && grep -q 'media.imgtext_seed' "$SP203PROBE" \
   && grep -q 'media.imgtext_row_seed' "$SP203PROBE" \
   && grep -q 'editor.inline_seed' "$SP203PROBE" \
   && grep -q 'editor.link_seed' "$SP203PROBE"; then
  ok "SP203-2 Web 探针 probe_seed_placeholder 在位 + run_all 登记 + 四串写点覆盖"
else
  bad "SP203-2 Web 种子探针缺件/未登记"
fi
# SP203-3 callout/list 的 Web 可执行覆盖 =
# ops.rs cargo 两测（断言写入值逐字 ==
# zh-CN 解析值，与 FS200-4 包值锁链式闭合）。
if grep -q 'fn true_form_callout_sets_note_and_strips_source' "$WEBOPS" \
   && grep -q 'fn true_form_list_splits_per_line' "$WEBOPS"; then
  ok "SP203-3 callout/list Web 覆盖 = ops.rs cargo 两测在位（true_form_callout/list）"
else
  bad "SP203-3 ops.rs cargo 种子两测缺失"
fi
# SP203-4 原生负覆盖前提：原生写入面恒不
# 经 callout/list 两键解析（无同写点为构造
# 事实；将来若新增写点本锁先红、矩阵重定）。
if [ "$(grep -c 'Lang.t("editor.callout_seed")' "$EMODEL")" = 0 ] \
   && [ "$(grep -c 'Lang.t("editor.list_seed")' "$EMODEL")" = 0 ]; then
  ok "SP203-4 原生侧 callout/list 无写点（负覆盖前提成立）"
else
  bad "SP203-4 原生侧出现 callout/list 种子写点——覆盖矩阵须重定"
fi
# SP203-5 覆盖矩阵完整性：六串逐串归属
# 对账（场景含六串键名 = 四正串断言 + 两串
# 负覆盖名单；探针含四串；cargo 两测在位）。
if python3 - "$UITEST" "$SP203PROBE" "$WEBOPS" <<'PYEOF'
import sys
uitest = open(sys.argv[1], encoding="utf-8").read()
probe = open(sys.argv[2], encoding="utf-8").read()
ops = open(sys.argv[3], encoding="utf-8").read()
cells = {
  "media.imgtext_seed":     ["scenario", "probe"],
  "media.imgtext_row_seed": ["scenario", "probe"],
  "editor.inline_seed":     ["scenario", "probe"],
  "editor.link_seed":       ["scenario", "probe"],
  "editor.callout_seed":    ["scenario-neg", "cargo"],
  "editor.list_seed":       ["scenario-neg", "cargo"],
}
def has(kind, key):
    if kind in ("scenario", "scenario-neg"):
        return key in uitest
    if kind == "probe":
        return key in probe
    if kind == "cargo":
        fn = {"editor.callout_seed": "true_form_callout_sets_note_and_strips_source",
              "editor.list_seed": "true_form_list_splits_per_line"}[key]
        return ("fn " + fn) in ops
    return False
missing = [k + ":" + c for k, cs in cells.items() for c in cs if not has(c, k)]
if missing:
    print("SP203-5 missing cells:", ", ".join(missing))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "SP203-5 六串覆盖矩阵完整（四串双端可执行 + 两串 Web cargo + 原生负覆盖）"
else
  bad "SP203-5 种子覆盖矩阵有缺格"
fi

echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203]"; else echo "FAIL"; exit 1; fi
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][201])"; else echo "FAIL"; exit 1; fi
echo "[204] 天气位置名按语言覆盖（fix_native_weather_lang_coverage：双端语言传递 G-5 已接通且映射与和风官方取值域逐值吻合，缺口在覆盖与一处在飞污染面——① qweatherLang 映射表值此前无锁（WI140-4 只数喂参点位），错值可全绿过门；② 缓存读端 lang 守卫未锁；③ WEATHER fetched 记行无 lang 字段，判读/活验无从对账每趟取数实际所用提供方语言；④ 无活验场景（G-5 报告 §7 留账未跑真实取数）；⑤ fetch 在飞窗内语言切换时旧语言结果会按完成时语言写缓存/置值/打点（writeCache 戳与数据语言分家、被读端守卫误认）。根治 = 语言世代守卫（与 key 世代 W-T1 同型：LangStore.code 变更自增、fetch 入口捕获、两落盘块与两置值点同验、作废经 refreshPending 续跑重拉）+ fetched 双行加 lang= 字段 + 桥景 weather_lang_roundtrip 活验（切语言→刷新→lang 证据断言 + 脚本形态分档）+ 本组锁。组号 [204]：0.9.98 组版序第四（[201] 区级/[202] 过渡闪/[203] 种子覆盖），合流时 ALL PASS 清单并 [197]–[203] 一并对齐）"
# WL204-1：原生 qweatherLang 映射表值（四显
#   式臂 + default zh 兜 zh-CN）与规范表全等。
# WL204-2：Web qweather_lang 表值与原生恒等
#   （双端同表对账，含 _ 臂 zh）。
# WL204-3：缓存语言绑定——原生 readCache 读
#   端 lang 等式守卫 + 语言世代机制在位
#   （订阅自增/落盘置值四点同验）；Web
#   cached() lang 守卫 + cache_set 写 lang。
# WL204-4：WEATHER fetched 双行 lang= 字段
#   （全文件恰二）+ DC181 WEATHER fetched
#   锚在位。
# WL204-5：活验景 weather_lang_roundtrip 注
#   册/分发/参数校验/自持期望表齐 + lang 证
#   据断言与 language_left_changed 红标在位。
WL204OUT=$(python3 - "$WEATHER" "$BSCEN" "$DCOV" ../../web/src/weather.rs <<'PYEOF'
import sys, re
weather = open(sys.argv[1], encoding="utf-8").read()
bscen = open(sys.argv[2], encoding="utf-8").read()
dcov = open(sys.argv[3], encoding="utf-8").read()
rust = open(sys.argv[4], encoding="utf-8").read()
problems = []

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "{":
            depth += 1
        elif text[k] == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

def flat(s):
    return re.sub(r"\s+", "", s)

CANON = {"zh-TW": "zh-hant", "en-US": "en",
         "ja-JP": "ja", "ko-KR": "ko"}

ql = seg(weather, "func qweatherLang")
sw = dict(re.findall(
    r'case "([a-z]{2}-[A-Z]{2})": return "([a-z-]+)"',
    ql))
if sw != CANON or 'default: return "zh"' not in ql:
    problems.append("WL204-1 swift qweatherLang table mismatch")

qr = seg(rust, "fn qweather_lang")
rs = dict(re.findall(
    r'"([a-z]{2}-[A-Z]{2})" => "([a-z-]+)"', qr))
if rs != CANON or '_ => "zh"' not in qr:
    problems.append("WL204-2 rust qweather_lang table mismatch")
if sw != rs:
    problems.append("WL204-2 lang tables diverge")

rc = flat(seg(weather, "func readCache"))
if '(obj["lang"]as?String)==LangStore.shared.code' not in rc:
    problems.append("WL204-3 readCache lang guard missing")
if "LangStore.shared.$code" not in weather \
        or "langGeneration += 1" not in weather:
    problems.append("WL204-3 lang generation feed missing")
if weather.count("langGen == self.langGeneration") < 4:
    problems.append("WL204-3 langGen landing guards < 4")
wc = seg(rust, "pub fn cached")
if '.get("lang")' not in wc or "current()" not in wc:
    problems.append("WL204-3 web cached lang guard missing")
cs = seg(rust, "fn cache_set")
if '"lang": crate::i18n::current()' not in cs:
    problems.append("WL204-3 web cache_set lang write missing")

if weather.count('" lang=\\(Self.qweatherLang())"') != 2:
    problems.append("WL204-4 fetched lang field != 2")
if dcov.count('"WEATHER fetched"') != 1:
    problems.append("WL204-4 DC181 WEATHER fetched anchor drift")

if 'id: "weather_lang_roundtrip"' not in bscen:
    problems.append("WL204-5 scenario descriptor missing")
if 'case "weather_lang_roundtrip":' not in bscen:
    problems.append("WL204-5 scenario dispatch missing")
if 'desc.id == "weather_lang_roundtrip"' not in bscen:
    problems.append("WL204-5 param validation missing")
scen = seg(bscen, "func weatherLangRoundtripSteps")
exp = seg(bscen, "func expectedQWeatherLang")
esw = dict(re.findall(
    r'case "([a-z]{2}-[A-Z]{2})": return "([a-z-]+)"',
    exp))
if esw != CANON or 'default: return "zh"' not in exp:
    problems.append("WL204-5 scenario expectation table mismatch")
for needle in ['"fetched_lang_"', '"city_form_"',
               '"city_present"',
               '"language_left_changed"',
               "refreshIfNeeded()"]:
    if needle not in scen:
        problems.append("WL204-5 scenario segment missing: "
                        + needle)

if problems:
    print("WL204 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("WL204 OK")
PYEOF
)
if [ "$WL204OUT" = "WL204 OK" ]; then
  ok "WL204-1..5 双端 lang 映射表值恒等 + 缓存读端语言守卫/语言世代 + fetched lang 记行 + 活验景注册与证据断言"
else
  bad "WL204 天气位置名语言覆盖漂移：$WL204OUT"
fi
echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203][204]"; else echo "FAIL"; exit 1; fi
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][202][205])"; else echo "FAIL"; exit 1; fi

echo "[205] 媒体调度根治锁（feat_media_scheduling，用户 2026-12-01 17:20 裁：什么情况读什么、读哪里、写哪里，调度从根处理好、避免再出现类似情况）：门一普查证调度缺位面四处——首页 URL 封面被驻留集排除（pin 集只收 fid、预热以附件字节为源）、loader 驻留挂等只挂 fid 支（URL 面即便入集也自起网络路）、头像在调度外私自全尺寸直解（无桶无池无记账）、bg/ext 两派生缓存逐出无声。根治 = MediaDecode 文件头立「媒体调度契约」六条（呈现同步可达/解码单点/落点唯一/逐出有账/预取有界/呈现帧禁同步解码）+ 驻留键集泛化源键（pinSessionBegin/pinSettle 改 sources+maxPixel 形、编辑器调用点随改、prefetch(fileIds:) 编辑器路逐字不动）+ 新增 prefetch(sources:) 源键预热（fid 三级/URL 网络支、并发 ≤4、收口单点 settle 空集也落定）+ updateHomeCoverPins 改呈源键集（syncRowRegistry 以 coverPair 双分量呈报）+ loader 挂等改 fid/URL 统一门（回落分发 startAsync 单点）+ 头像收口 avatarImage（SHA256 键、头像桶 600、头像池 16MB）+ bg/ext 逐出记账三行并登记 DC181 media 锚。旧锁改判两处（判据不降、留账报告）：SK178 prefetch_settle 字面随泛化改源键形恰二、CF202 homepin_def 集字面改源键形。组号 [205]（合流序 [201]→[202]→[203]→[204]→[205]，[203][204] 在并行线、合流时置于本组之前，总判清单随合流对账））"
# MS205 机制锁（结构/接线判据；负对照见报告
# §五：sync 只传 fid/挂等门退回 fid 支/摘
# bg 记行/Home 副本加直解任一 → 对应锁恰红）：
MS205OUT=$(python3 - "$MDEC" "$HOMEF" "$EMODEL" "$IMGCORE" "$DCOV" . <<'PYEOF'
import sys, glob, os
md = open(sys.argv[1]).read()
ho = open(sys.argv[2]).read()
em = open(sys.argv[3]).read()
il = open(sys.argv[4]).read()
dc = open(sys.argv[5]).read()
appdir = sys.argv[6]
bad = []
def chk(name, cond, detail=""):
    print(("MS205 OK " if cond else "MS205 FAIL ")
          + name + (" " + detail if detail else ""))
    if not cond:
        bad.append(name)
def seg(text, start, end=None, span=None):
    i = text.find(start)
    if i < 0:
        return ""
    if end is not None:
        j = text.find(end, i)
        return text[i:j] if j > i else ""
    return text[i:i + (span or 3000)]
chk("contract_block",
    "媒体调度契约" in md
    and "呈现同步可达" in md
    and "解码单点" in md
    and "落点唯一" in md
    and "逐出有账" in md
    and "预取有界" in md
    and "呈现帧禁同步解码" in md)
chk("begin_sources",
    md.count("static func pinSessionBegin(") == 1
    and "sources: [ImageSourceKey]" in md
    and "maxPixel: CGFloat" in seg(
        md, "static func pinSessionBegin(", span=400)
    and "sources: pfIds.map" in em
    and "maxPixel: MediaDecode.blockMaxPixel" in em)
sync = seg(ho, "private func syncRowRegistry()",
           span=1400)
chk("home_sources",
    "urlString: pair.1" in sync
    and "fileId: pair.0" in sync
    and "sources: shown.filter" in sync
    and md.count("private static var homePinSources")
        == 1
    and md.count("homePinFids") == 0)
pf2 = seg(md, "static func prefetch(sources:",
          span=5600)
chk("prefetch_sources",
    md.count("static func prefetch(sources:") == 1
    and "URLSession.shared.dataTask" in pf2
    and "pinSettle(sources:" in pf2
    and "DispatchSemaphore(value: 4)" in pf2
    and "guard !pending.isEmpty else" in pf2
    and "settle()" in pf2)
load = seg(md, "func load(fileId:",
           "private func startAsync(")
chk("loader_gate",
    load.count("MediaDecode.pinPending(") == 1
    and load.count("MediaDecode.pinWait(") == 1
    and 0 <= load.find("probeImage(")
        < load.find("pinPending(")
        < load.find("startAsync(key:")
    and "startAsyncFid(" not in load
    and "if key.hasSource,\n           MediaDecode.pinPending("
        in load)
chk("avatar_single",
    md.count("static func avatarImage(") == 1
    and "MediaDecode.avatarImage(" in ho
    and "avatarMaxPixel" in il
    and "avatarMaxPixel" in md)
chk("evict_ledger",
    '"IMG avatar evict total=' in md
    and '"IMG bg evict total=' in md
    and '"IMG bgext evict total=' in md
    and '"IMG avatar evict"' in dc
    and '"IMG bg evict"' in dc
    and '"IMG bgext evict"' in dc)
def code_lines(path):
    out = []
    for ln in open(path, encoding="utf-8",
                   errors="replace"):
        if ln.lstrip().startswith("//"):
            continue
        out.append(ln)
    return "".join(out)
async_files = []
direct_files = []
for p in sorted(glob.glob(
        os.path.join(appdir, "*.swift"))):
    body = code_lines(p)
    if "AsyncImage" in body:
        async_files.append(os.path.basename(p))
    if "UIImage(data:" in body:
        direct_files.append(os.path.basename(p))
chk("decode_census",
    async_files == []
    and set(direct_files)
        <= {"MomentMediaDecode.swift",
            "MomentEditorView.swift"}
    and "MomentHome.swift" not in direct_files,
    "async=%s direct=%s" % (async_files,
                            direct_files))
sys.exit(1 if bad else 0)
PYEOF
)
MS205CODE=$?
echo "$MS205OUT" | sed 's/^/  /'
if [ "$MS205CODE" = 0 ]; then
  ok "MS205 媒体调度契约锁全过（契约条文/驻留源键泛化/首页源键呈报/源键预热/loader 统一挂等门/头像收口/逐出记账/解码收敛普查）"
else
  bad "MS205 媒体调度契约锁漂移（见上 MS205 行）"
fi

echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202]"; else echo "FAIL"; exit 1; fi
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203][204][205]"; else echo "FAIL"; exit 1; fi

echo "[206] 孤儿数据彻底回收治理（feat_orphan_reclamation，用户 2026-12-01 令：孤儿附件/笔记/图片等彻底删除后也要清除、不许堆积成垃圾堆）：普查定格的主堆积路 = 编辑内删块/删图/换图、画廊删项只改备忘内容（upsert），失引字节与清单条目要等下一次任一篇定删才被 remove_memo 同事务快路顺带扫——长期不定删即无限堆积；另死篇头像条目（avatars_json）旧形态定删从不摘、永久滞留。根治 = 回收单点不二：storage reclaim_orphans_tx 仍是唯一实现（remove_memo 快路与新公开入口 Store::reclaim_orphans 兜底扫同归此点），引用扫描同事务双读对账（两遍逐值一致才动刀、不一致/未成 skipped 零回收），头像面同程按存续集摘死条目（avatars_json 不可解析为对象时仅头像面跳过 avatars_skipped、不连坐附件面）；FFI 新方法 reclaim_orphans 统计行与 remove_memo 同形尾加 avatars/avbytes/avskip（bindings 已重生、契约 checksum 16230 同步入 ffi 契约测试）；端侧 OrphanSweep 启动调度（MomentLaunch.swift，挂 Library.load 完成收尾）：FFI 扫后台跑、端侧账回主队列（回收 fid 的派生图 + 名册/类型注册表同摘，与定删漏斗同形）、MediaThumbStore.reconcile 按活附件集清派生残留、UITest 夹具扫按场景清理同路实删但减 journal 未终结 run（running/awaiting_manual_reopen）的跨重启保护集；Diag 记行 ATTACH sweep（含 avatars/avbytes）/ATTACH sweep skipped/IMG thumb reconcile/UITEST fixture sweep 已登 DC181（library/media 模块锚）；补（用户 2026-12-01 18:00 裁）：桥快照无清单 zip（铸造中途被杀、不在清单内）按文件 mtime 超 7 天清——pruneSnapshots 同链尾接纯核 sweepUnlistedSnapshotZips（与清单面共用同一 7 天 cutoff、清单内快照一律不碰、只删 zip 本体不动清单、逐个记行 BRIDGE snapshot orphan pruned（name/mtime/bytes）+ 总量行、锚已登 DC181 bridge 模块），OR206-7 结构锁 + 抽段 swiftc 三态实跑（无清单 8 天清/1 天留/清单内 8 天留）。负对照 = storage cargo 测 sweep_negative_controls（共享/待删/画廊旧形裸串/背景四形态引用逐个无损）+ sweep 跳过口径两测。本组判定行注：[201]-[205] 为兄弟线组号、组版合流时交错并入累计清单，本线先行只列 [206]）"
OR206OUT=$(python3 - "$STORAGE_RS" "$FFI_RS" "$LIBRARY" "$LAUNCH" "$MDEC" "$DCOV" ../bindings/moment_ffi.swift <<'PYEOF'
import sys

def read(p):
    return open(p, encoding="utf-8").read()

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        c = text[k]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

storage = read(sys.argv[1])
ffi = read(sys.argv[2])
library = read(sys.argv[3])
launch = read(sys.argv[4])
mdec = read(sys.argv[5])
dcov = read(sys.argv[6])
bindings = read(sys.argv[7])
problems = []

# OR206-1 回收单点收敛：子程唯一、快路与兜底
#   扫同归此点、FFI 只转发存储层公开入口。
rec = seg(storage, "fn reclaim_orphans_tx(")
if storage.count("fn reclaim_orphans_tx") != 1:
    problems.append("OR206-1 reclaim_orphans_tx not single")
sweep = seg(storage, "pub fn reclaim_orphans(")
if storage.count("pub fn reclaim_orphans(") != 1:
    problems.append("OR206-1 public sweep entry not single")
if "Self::reclaim_orphans_tx(&tx)" not in sweep \
        or "tx.commit()" not in sweep:
    problems.append("OR206-1 sweep does not wrap tx + commit")
rm = seg(storage, "pub fn remove_memo(")
if "Self::reclaim_orphans_tx(&tx)" not in rm:
    problems.append("OR206-1 remove fast path not converged")
fsweep = seg(ffi, "pub fn reclaim_orphans(")
if "store.reclaim_orphans()" not in fsweep:
    problems.append("OR206-1 ffi does not forward store sweep")

# OR206-2 双读对账：同事务两遍独立扫描、逐值
#   一致才动刀。
if rec.count("scan(conn)?") != 2:
    problems.append("OR206-2 double scan passes != 2")
if "(Some(a), Some(b)) if a == b" not in rec:
    problems.append("OR206-2 equality guard missing")
if "pass_a" not in rec or "pass_b" not in rec:
    problems.append("OR206-2 pass bindings missing")

# OR206-3 头像面：死条目按存续集摘除、判据
#   不全仅头像面跳过、空映射回落 "null"。
for marker in ["avatars_json", "dead_keys",
               "avatars_skipped = true", "live_ids",
               '"null"']:
    if marker not in rec:
        problems.append("OR206-3 avatar prune marker missing: "
                        + marker)

# OR206-4 FFI 统计行同形 + avatars 三键、
#   契约 checksum 与 bindings 期望值在位。
if "avatars={} avbytes={} avskip={}" not in fsweep:
    problems.append("OR206-4 ffi line lacks avatar keys")
if "checksum_method_momentlibrary_reclaim_orphans" not in ffi:
    problems.append("OR206-4 checksum contract missing")
if "func reclaimOrphans()" not in bindings \
        or "16230" not in bindings:
    problems.append("OR206-4 bindings not regenerated")

# OR206-5 Swift 调度面：启动挂点唯一、端侧账
#   同形、夹具扫带 journal 保护集、派生对账
#   在位、DC181 锚已登记。
for marker in ["enum OrphanSweep",
               "try lib.reclaimOrphans()",
               "ATTACH sweep",
               "ATTACH sweep skipped",
               "UITEST fixture sweep",
               "BridgeScenarioJournal.load()",
               "awaiting_manual_reopen",
               "softRemove(item)",
               "commitPendingDeletion(id: item.id)",
               "MediaThumbStore.remove(fid: fid)",
               "attachmentNames[fid] = nil",
               "attachmentTypes[fid] = nil",
               "MediaThumbStore.reconcile("]:
    if marker not in launch:
        problems.append("OR206-5 launch marker missing: "
                        + marker)
if library.count("OrphanSweep.runAtLaunch(") != 1:
    problems.append("OR206-5 launch hook count != 1")
thumb = seg(mdec, "enum MediaThumbStore")
if "static func reconcile(liveFids:" not in thumb \
        or "IMG thumb reconcile" not in thumb:
    problems.append("OR206-5 thumb reconcile missing")
if mdec.count("MediaThumbStore.remove(") != 1:
    problems.append("OR206-5 thumbstore qualified remove "
                    "count drift (IT134-6 shared)")
for anchor in ['"ATTACH sweep"', '"UITEST fixture sweep"',
               '"IMG thumb reconcile"']:
    if anchor not in dcov:
        problems.append("OR206-5 DC181 anchor missing: "
                        + anchor)

# OR206-6 可执行验证在位（cargo 测：主堆积
#   路回收/负对照/头像摘除/双跳过口径 + FFI
#   统计行实效）。
for tname in ["fn sweep_reclaims_block_edit_orphans"
              "_without_any_delete",
              "fn sweep_negative_controls_keep"
              "_referenced_bytes",
              "fn sweep_prunes_dead_avatar_entries"
              "_keeps_live",
              "fn sweep_skips_everything_on"
              "_unparseable_row",
              "fn sweep_avatars_skipped_when"
              "_avatars_json_corrupt"]:
    if tname not in storage:
        problems.append("OR206-6 storage test missing: "
                        + tname)
if "fn reclaim_orphans_sweep_line_and_effect" not in ffi:
    problems.append("OR206-6 ffi sweep test missing")

if problems:
    for p in problems:
        print(p)
    sys.exit(1)
print("OR206 OK")
PYEOF
)
if [ "$OR206OUT" = "OR206 OK" ]; then
  ok "OR206 孤儿回收单点收敛/双读对账/头像摘除面/FFI 契约/Swift 启动调度（含夹具保护集与派生对账）/cargo 可执行验证锁全过"
else
  bad "OR206 孤儿回收治理漂移：$OR206OUT"
fi
# OR206-7 桥快照无清单 zip 清扫（用户
# 2026-12-01 18:00 裁补入本线）：结构锁
# （清扫核唯一、pruneSnapshots 同链尾接、
# 清单集与 cutoff 同源、记行形态、DC181
# 锚登记）+ 抽段以宿主 swiftc 编译实跑
# 三态断言（无清单 8 天清/无清单 1 天留/
# 清单内 8 天留，非 zip 负对照、总量与
# 逐个记行对账、二次扫幂等）。
OR2067OUT=$(python3 - "$BTOOLS" "$DCOV" <<'PYEOF'
import sys

def read(p):
    return open(p, encoding="utf-8").read()

def seg(text, start_pat):
    i = text.find(start_pat)
    if i < 0:
        return ""
    j = text.find("{", i)
    if j < 0:
        return ""
    depth = 0
    for k in range(j, len(text)):
        c = text[k]
        if c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

btools = read(sys.argv[1])
dcov = read(sys.argv[2])
problems = []

core = seg(btools, "static func sweepUnlistedSnapshotZips(")
if btools.count("sweepUnlistedSnapshotZips(") != 2:
    problems.append("OR206-7 sweep core not single + single call")
if not core:
    problems.append("OR206-7 sweep core missing")
for marker in ['hasSuffix(".zip")',
               "listedIds.contains(stem)",
               ".modificationDate",
               "mtimeMs >= cutoffMs",
               "removeItem(atPath: path)",
               "BRIDGE snapshot orphan pruned",
               "name=\\(name) mtime=\\(mtimeMs)",
               "bytes=\\(bytes)"]:
    if marker not in core:
        problems.append("OR206-7 core marker missing: "
                        + marker)
# 纯核纪律：不得引用应用面符号或触碰
# 清单（抽段编译实跑的前提 + 只删 zip
# 本体的安全界）。
for banned in ["DiagLog", "Library.",
               "saveManifest", "loadManifest",
               "manifest"]:
    if banned in core:
        problems.append("OR206-7 core purity breach: "
                        + banned)
prune = seg(btools, "private func pruneSnapshots()")
for marker in ["sweepUnlistedSnapshotZips(",
               "listedIds: Set(entries.map",
               "cutoffMs: cutoff",
               "BRIDGE snapshot orphan sweep",
               "n=\\(orphan.n)"]:
    if marker not in prune:
        problems.append("OR206-7 prune marker missing: "
                        + marker)
if '"BRIDGE snapshot orphan"' not in dcov:
    problems.append("OR206-7 DC181 anchor missing")

if problems:
    for p in problems:
        print(p)
    sys.exit(1)
print("OR206-7 OK")
PYEOF
)
if [ "$OR2067OUT" = "OR206-7 OK" ]; then
  ok "OR206-7 无清单快照 zip 清扫结构锁全过（清扫核唯一/同链尾接/清单集与 7 天 cutoff 同源/纯核不碰清单/DC181 锚登记）"
else
  bad "OR206-7 无清单快照 zip 清扫漂移：$OR2067OUT"
fi
T206D=$(mktemp -d)
python3 - "$BTOOLS" "$T206D/sweep.swift" <<'PYEOF'
import sys

text = open(sys.argv[1], encoding="utf-8").read()
i = text.find("static func sweepUnlistedSnapshotZips(")
assert i >= 0, "sweep core not found"
j = text.find("{", i)
depth = 0
end = -1
for k in range(j, len(text)):
    c = text[k]
    if c == "{":
        depth += 1
    elif c == "}":
        depth -= 1
        if depth == 0:
            end = k
            break
assert end > 0, "sweep core segment unbalanced"
seg = text[i:end + 1]
with open(sys.argv[2], "w", encoding="utf-8") as f:
    f.write("import Foundation\n\n"
            "enum SnapshotOrphanSweepCore {\n"
            + seg + "\n}\n")
PYEOF
cat > "$T206D/main.swift" <<'SWEEPEOF'
// 无清单快照 zip 清扫三态实证（verify
// [206] OR206-7）：被测体 = MomentBridge-
// Tools.swift 的 sweepUnlistedSnapshotZips
// 抽段（上方 sweep.swift），期望由用户裁
// 定口径独立给出（无清单且 mtime 超 7 天
// 才清），非被测算式自证。
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}

let fm = FileManager.default
let dir = NSTemporaryDirectory()
    + "snap-orphan-test-"
    + UUID().uuidString
try! fm.createDirectory(atPath: dir,
    withIntermediateDirectories: true)
let nowMs = Int64(Date().timeIntervalSince1970
    * 1000)
let dayMs: Int64 = 86_400_000
let cutoffMs = nowMs - 7 * dayMs

func plant(_ name: String, bytes: Int,
           ageDays: Int64) {
    let path = dir + "/" + name
    try! Data(repeating: 0x41, count: bytes)
        .write(to: URL(fileURLWithPath: path))
    let mtime = Date(timeIntervalSince1970:
        Double(nowMs - ageDays * dayMs) / 1000)
    try! fm.setAttributes(
        [.modificationDate: mtime],
        ofItemAtPath: path)
}

plant("snap-unlisted-old.zip", bytes: 111,
      ageDays: 8)
plant("snap-unlisted-new.zip", bytes: 222,
      ageDays: 1)
plant("snap-listed-old.zip", bytes: 333,
      ageDays: 8)
plant("manifest.json", bytes: 444, ageDays: 8)
plant("operations.jsonl", bytes: 555,
      ageDays: 8)

var logs: [String] = []
let r = SnapshotOrphanSweepCore
    .sweepUnlistedSnapshotZips(
        dir: dir,
        listedIds: ["snap-listed-old"],
        cutoffMs: cutoffMs) { logs.append($0) }

func exists(_ name: String) -> Bool {
    fm.fileExists(atPath: dir + "/" + name)
}
check(!exists("snap-unlisted-old.zip"),
      "unlisted-8d-deleted")
check(exists("snap-unlisted-new.zip"),
      "unlisted-1d-kept")
check(exists("snap-listed-old.zip"),
      "listed-8d-kept")
check(exists("manifest.json"),
      "nonzip-manifest-kept")
check(exists("operations.jsonl"),
      "nonzip-jsonl-kept")
check(r.n == 1, "count-1 got \(r.n)")
check(r.freed == 111, "freed-111 got \(r.freed)")
let pruned = logs.filter {
    $0.hasPrefix("BRIDGE snapshot orphan pruned")
}
check(pruned.count == 1,
      "pruned-line-1 got \(pruned.count)")
if pruned.count == 1 {
    check(pruned[0].contains(
        "name=snap-unlisted-old.zip"),
        "pruned-line-name")
    check(pruned[0].contains("mtime="),
        "pruned-line-mtime")
    check(pruned[0].contains("bytes=111"),
        "pruned-line-bytes")
}
check(!logs.contains {
    $0.contains("snap-unlisted-new")
        || $0.contains("snap-listed-old")
}, "no-log-for-kept")

let r2 = SnapshotOrphanSweepCore
    .sweepUnlistedSnapshotZips(
        dir: dir,
        listedIds: ["snap-listed-old"],
        cutoffMs: cutoffMs) { _ in }
check(r2.n == 0 && r2.freed == 0,
      "second-sweep-idempotent")

try? fm.removeItem(atPath: dir)
if failures == 0 {
    print("SNAP_ORPHAN_PASS")
} else {
    print("SNAP_ORPHAN_FAIL \(failures)")
    exit(1)
}
SWEEPEOF
SWIFTC206=""
for c206 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c206" ] && [ -x "$c206" ]; then
    SWIFTC206="$c206"; break
  fi
done
if [ -n "$SWIFTC206" ] \
   && "$SWIFTC206" -O -o "$T206D/sweep_test" \
        "$T206D/sweep.swift" "$T206D/main.swift" 2>"$T206D/err.log" \
   && [ "$("$T206D/sweep_test" 2>/dev/null)" = "SNAP_ORPHAN_PASS" ]; then
  ok "OR206-7 无清单 zip 清扫三态实跑全过（8 天清/1 天留/清单内 8 天留 + 非 zip 负对照 + 记行对账 + 幂等）"
else
  bad "OR206-7 无清单 zip 清扫实跑失败（swiftc=$SWIFTC206，详见编译/运行输出）"
  sed 's/^/    OR206-7: /' "$T206D/err.log" | head -5
  "$T206D/sweep_test" 2>/dev/null | sed 's/^/    OR206-7: /' | head -5
fi
rm -rf "$T206D"

echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203][204][205][206]"; else echo "FAIL"; exit 1; fi

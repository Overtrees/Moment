# verify_ios 分段 01：组 [1] 至 [15]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "[1] 版本串三处一致"
v_sh=$(grep -o 'CFBundleShortVersionString</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
# 取值锚定 settings.version 标签之后首个数字 Text
# （AUD-C-06 改锚：旧法取全文件首个数字 Text、仅因
# 现行文件恰一处而偶合正确，属锁文本不锁机制）。
v_sw=$(awk '/settings\.version/{f=1} f' "$SETALL" | grep -o 'Text("[0-9][0-9.]*")' | head -1 | sed 's/Text("//; s/")//')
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
  grep -v '^[[:space:]]*//' "$SETALL"; \
  grep -v '^[[:space:]]*//' "$LIBALL"; \
  grep -v '^[[:space:]]*//' "$EVIEWALL"; \
  grep -v '^[[:space:]]*//' "$EMODELALL"; \
  grep -v '^[[:space:]]*//' "$HOMEALL"; \
  grep -v '^[[:space:]]*//' "$IMGVALL"; } )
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
if grep -nE '27\.1|\.ios-sdk' smoke_ios.sh "$SH" \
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
DTGT=$(python3 - "$SH" <<'PYEOF'
import re, sys
scripts = ["smoke_ios.sh", "build-app2.sh",
           "../build-app.sh", "../build-ipa.sh",
           "../spike/build-spike.sh"]
texts = {}
for p in scripts:
    try:
        texts[p] = open(p, encoding="utf-8").read()
    except OSError:
        texts[p] = ""
# 构建脚本拆分后 build-app2.sh 为编排入口：正文经合读面
# 回读（主调以 $SH 合读面路径为 argv[1] 传入，判据不变）。
texts["build-app2.sh"] = open(
    sys.argv[1], encoding="utf-8").read()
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
if has 'quarantined' "$LIBALL"; then ok "list 包装形解析在位"; else bad "Swift 侧未见包装形解析（quarantined）"; fi
if has 'list_memos_tolerant' ../../../crates/storage/src/lib.rs; then ok "storage 逐篇容错在位"; else bad "storage 缺 list_memos_tolerant"; fi
if has '"quarantined"' ../../../crates/ffi/src/lib.rs; then ok "ffi 包装形输出在位"; else bad "ffi 未输出包装形"; fi
# 沿革：拆分 B5 后 launchInProgress 哨兵表
# 随 LangStore.hasExistingState 迁
# MomentLang.swift，本腿改指 $LANGF（锁内
# 容不变：哨兵键在位）。
if has 'launchInProgress' "$LANGF"; then ok "启动守卫在位"; else bad "启动守卫缺失"; fi
# 沿革：拆分 B12 后冷启 SMOKE 行随 Library
# 迁 MomentLibrary.swift，本腿改指 $LIBRARY。
if has 'SMOKE' "$LIBALL"; then ok "冷启 SMOKE 行在位"; else bad "冷启 SMOKE 行缺失（真机冒烟证据链断）"; fi
# 沿革：拆分 B12 后清单查名接线随 Library 迁
# MomentLibrary.swift，本腿改指 $LIBRARY。
if has 'attachmentNamesJson' "$LIBALL"; then ok "清单查名接线在位（图片页标题真值源）"; else bad "Swift 侧未接 attachmentNamesJson（图片页标题将回退「图片」）"; fi
if grep -q 'let panelH: CGFloat = 320' "$SRC" "$EVIEWALL"; then bad "斜杠面板 320 写死估高回潮（#52 实测高定位被回退）"; else ok "斜杠面板无写死估高（实测高定位在位）"; fi
# 沿革：拆分 B13 后 slashEstimateH/slashPanelH
# 随 EditorView 迁 MomentEditorView.swift，
# 两腿改指 $EVIEW（锁内容不变）；320 写死负
# 腿同行折入两文件同查。
if has 'slashEstimateH' "$EVIEWALL" && has 'slashPanelH' "$EVIEWALL"; then ok "斜杠实测高状态 + 首帧估高在位"; else bad "斜杠实测高机制缺失（#52）"; fi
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
if grep -q 'errBadgeLayer' "$SRC" "$EVIEWALL"; then bad "EditorView 旧徽章层回潮（与根层双份呈现）"; else ok "EditorView 无旧徽章层（单份呈现）"; fi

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
  ok "35 项 checksum 双向一致（C1 +2：looks_like_math_expression/slash_specs_json）（改导出面未重生 bindings 会在此红）"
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
hstart=$(grep -n '^struct EditorHeaderView' "$EVIEWALL" | cut -d: -f1)
hend=$(awk -v s="$hstart" 'NR > s && /^struct [A-Z]/ { print NR; exit }' "$EVIEWALL")
[ -z "$hend" ] && hend=$(wc -l < "$EVIEWALL")
HDR=$(sed -n "${hstart},${hend}p" "$EVIEWALL" | grep -v '^[[:space:]]*//')
# 计数域收窄到标题行段（struct 起 → 胶囊上限公式行）：
# J1 反链行（同 struct 段内）自带一枚尾随 Spacer，
# 与页眉前提无关；整段计数会误红（探针随结构复审，
# 2026-11-27 tree 冒烟实证）。
hend2=$(awk -v s="$hstart" 'NR > s && /headerW - 124/ { print NR; exit }' "$EVIEWALL")
HDR2=$(sed -n "${hstart},${hend2}p" "$EVIEWALL" | grep -v '^[[:space:]]*//')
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
if has 'let gap: CGFloat = 6' "$EVIEWALL" \
   && has 'VStack(alignment: .leading, spacing: 6)' "$EVIEWALL" \
   && has 'top: 2, left: 0, bottom: 2' "$ETEXTALL"; then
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
n_g366=$(( $(echo "$CODE" | grep -c 'frame(height: 366)') + $(grep -c 'frame(height: 366)' "$BVIEWSALL") ))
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
# 改判（fix_native_123_verdicts_20261205 件 3c，
# R51）：缩放公式收敛 DragLift 单点（MomentDrag
# .swift），公式腿改指 $DRAG、判据不变。
if has 'struct LiftFrame' "$TOKENS" && has 'padding(-Radius.liftInset)' "$TOKENS" \
   && has '(dim - 8) / dim' "$DRAG"; then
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
if grep -q "CFBundleIconName" "$SH" \
   && grep -q "UIColorName" "$SH" \
   && grep -q "UIStatusBarStyleLightContent" "$SH" \
   && grep -q "UIViewControllerBasedStatusBarAppearance</key><true/>" "$SH" \
   && ! grep -q "UIViewControllerBasedStatusBarAppearance</key><false/>" "$SH" \
   && grep -q "accord" "$SH"; then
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
SPL8=$(awk '/private static func load\(theme: String\)/,/private static func degraded/' MomentSplash.swift)
if [ "$(echo "$SPL8" | grep -c 'fatalError')" = 0 ] \
   && has 'SPLASH artwork decode failed theme=' MomentSplash.swift \
   && has 'resource.start.count >= 2' MomentSplash.swift \
   && has 'resource.end.count >= 2' MomentSplash.swift \
   && has 'resource.stops.isEmpty' MomentSplash.swift \
   && has 'init(solid color: Color)' MomentSplash.swift; then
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
# 产物五包 md5 对账原在此处（[9] 唯一产物依赖
# 子检）——2026-12-04 断言登记面前置治理迁出
# 至 [233]（ARTIFACT 类）：本组其余子检（五语
# 键集/Swift 引用键/I3/I4/I5 全量 CJK 门等）
# 均纯源码扫描，自此整组入本机静态段、合流
# 前本地门禁可拦（0.9.109 I5 未归类红即此漏）。
# Swift 引用键五语齐全：提取 Lang.t / Lang.tf 键名
# （含跨行调用），逐个断言五包都在。
# 沿革：拆分 B14 后 EditorModel 段（含
# errbadge.pdf_failed/imgpage.untitled/
# slash.recent 三个段独占 Lang 键）迁
# MomentEditorModel.swift，本 python 增收
# $EMODEL 为第四入参拼接（键集口径不变）。
if python3 - "$LANGDIR" "$SRC" "$EMODELALL" <<'PYEOF'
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
LV=$(awk '/^struct LanguageView/,/^@main/' "$SETALL")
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
if grep -q 'meta: "简体中文"' "$SRC" "$SETALL"; then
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
if python3 - "$SRC" "$DIAG" "$LIBALL" "$HOMEALL" <<'PYEOF'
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
if [ "$(grep -c 'Lang\.t("imgpage\.untitled")' "$EMODELALL")" = 1 ] \
   && ! grep -q '?? "图片"' "$SRC" "$EMODELALL"; then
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
# I4：斜杠表换键锁——25 项 titleLangKey/subLangKey
# 存键 + 计算属性解析面在位（与 Web 存键同构）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 计数沿革：24 → 25（2026-12-04 hashtag 恢复，restore_hashtag_20261204；新项专锁见 [224] HT224）。
# C1 规格单源改判（2026-12-07）：25 项文案键本体迁
# core slash_spec.rs，原生经 FFI slashSpecsJson 派生；
# 本锁改判为 core 表 25 组键 + 原生派生接线 + Lang.t
# 解析面（判据意图不变：存键不存文、随语言重演算）。
CORESPEC=../../../crates/core/src/slash_spec.rs
if [ "$(grep -c 'title_key: "slash\.' "$CORESPEC")" = 25 ] \
   && [ "$(grep -c 'sub_key: "slash\.' "$CORESPEC")" = 25 ] \
   && has 'let json = slashSpecsJson()' "$EMODELALL" \
   && has 'titleLangKey: r.titleKey' "$EMODELALL" \
   && has 'var title: String { Lang.t(titleLangKey) }' "$EMODELALL" \
   && has 'var sub: String { Lang.t(subLangKey) }' "$EMODELALL"; then
  ok "I4 斜杠表 25 项规格单源派生（core 存键 + FFI 派生 + Lang.t 解析面）"
else
  bad "I4 斜杠表规格派生不全（core 25 组键 + FFI 派生接线 + 解析面须齐备）"
fi
# AUD-C-04：EditorView 头部须有 LangStore 观察声明
# （编辑器整树含斜杠面板随语言重演算）。
# 取段沿革：拆分 B13 后 EditorView 迁
# $EVIEW，行号取段改指新文件（相对差口径不变）。
EVSTART=$(grep -n '^struct EditorView' "$EVIEWALL" | cut -d: -f1)
EVLANG=$(awk -v s="$EVSTART" 'NR>=s && /@EnvironmentObject private var langStore: LangStore/{print NR; exit}' "$EVIEWALL")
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
               "MomentLaunch.swift", "MomentOps.swift",
               # 上帝文件第二轮拆分沿革（refactor_
               # godfile_round2）：UITest 场景族迁出
               # 9 件与原文件同为自检夹具字面量面，
               # 豁免随内容迁移、口径不变。
               # 桥核心道第二轮再拆沿革：UITest 核心
               # 迁出 3 件、UITestImage 迁出 2 件、
               # Scenarios 核心迁出 2 件，同为自检
               # 夹具字面量面，豁免随迁。
               "MomentBridgeUITestFixture.swift",
               "MomentBridgeUITestDriver.swift",
               "MomentBridgeUITestDriverRun.swift",
               "MomentBridgeUITestGallery.swift",
               "MomentBridgeUITestProbes.swift",
               "MomentBridgeScenariosEngine.swift",
               "MomentBridgeScenariosCleanup.swift",
               "MomentBridgeUITestEditor.swift",
               # HT236 增补（fix_editor_hashtag_
               # pill_20261204）：标签胶囊景分册同
               # 为自检夹具字面量面，豁免随新文件。
               "MomentBridgeUITestHashtag.swift",
               # TF239 续增补（fix_editor_tap_
               # session_20261204）：正文点按落焦
               # 景分册同为自检夹具字面量面，豁
               # 免随新文件。
               "MomentBridgeUITestTapFocus.swift",
               "MomentBridgeUITestMath.swift",
               "MomentBridgeUITestBlocks.swift",
               "MomentBridgeUITestImage.swift",
               "MomentBridgeUITestHome.swift",
               "MomentBridgeUITestCover.swift",
               "MomentBridgeUITestSettings.swift",
               "MomentBridgeUITestChrome.swift",
               "MomentBridgeUITestMedia.swift",
               # 桥 Scenarios 拆分沿革（同批）：场景
               # 族迁出 6 件同为夹具字面量面，豁免随迁。
               "MomentBridgeScenariosRead.swift",
               "MomentBridgeScenariosOps.swift",
               "MomentBridgeScenariosWrite.swift",
               # 写族第二轮再拆沿革（设置+写景道）：
               # Write 迁出 3 件同为夹具字面量面，
               # 豁免随迁。
               "MomentBridgeScenariosWriteDelete.swift",
               "MomentBridgeScenariosWriteRecycle.swift",
               "MomentBridgeScenariosWriteDrag.swift",
               # SEL238 增补（fix_editor_crossline_
               # selection_20261204）：跨行选择景分
               # 册同为自检夹具字面量面，豁免随新文件。
               "MomentBridgeScenariosWriteSelect.swift",
               # 跨空段步分册增补（fix_selection_
               # cross_empty_20261205）：同景 xdrag
               # 步分册同为自检夹具字面量面，豁免随迁。
               "MomentBridgeScenariosXDrag.swift",
               "MomentBridgeScenariosSnapshot.swift",
               "MomentBridgeScenariosPerf.swift",
               "MomentBridgeScenariosTools.swift",
               # 尾批 F 道再拆沿革：桥 UITest/Scenarios
               # 族迁出 12 件同为自检夹具字面量面，
               # 豁免随迁。
               "MomentBridgeScenariosRestore.swift",
               "MomentBridgeScenariosLang.swift",
               "MomentBridgeScenariosPerfSeed.swift",
               "MomentBridgeUITestSlash.swift",
               # 121 增补沿革（fix_run_decor_
               # carrier_20261205）：回车拆段景
               # 分册同为自检夹具字面量面，豁免
               # 随立（口径不变：夹具面恒归类）。
               "MomentBridgeUITestEnterSplit.swift",
               # 双态增补沿革（fix_editor_md_
               # dual_state_20261205）：MD 双
               # 态景分册同为自检夹具字面量面，
               # 豁免随立（口径不变：夹具面恒
               # 归类）。
               "MomentBridgeUITestMdDualState.swift",
               # 普查增补沿革（audit_md_menu_
               # census_20261205）：MD 双态逐
               # 项循环景分册同为自检夹具字面
               # 量面，豁免随立（口径不变：夹
               # 具面恒归类）。
               "MomentBridgeUITestMdDualStateCycles.swift",
               "MomentBridgeUITestMathSteps.swift",
               "MomentBridgeUITestSettingsRoutes.swift",
               "MomentBridgeUITestTapMatrix.swift",
               "MomentBridgeUITestCoverBucket.swift",
               "MomentBridgeUITestBg.swift",
               "MomentBridgeUITestTitle.swift",
               "MomentBridgeUITestHomeActions.swift",
               "MomentBridgeUITestUndoTail.swift",
               # 导出整链重写沿革（2026-12-03）：
               # 桥导出探针的合成夹具字面量面（夹
               # 具块文/断言期望串/文件名），与
               # UITest 夹具族同性质，整文件豁免
               # 随新立（口径不变：夹具面恒归类）。
               # 探针夹具拆分沿革（2026-12-04，
               # fix_pdf_bg_fullpage）：夹具段迁
               # 出 MomentBridgeExportProbeFixture
               # .swift 同为夹具字面量面，豁免随迁。
               # 探针判读拆分沿革（2026-12-04，
               # pdf-selfdraw 基线）：PDF 判读段
               # 迁出 MomentBridgeExportProbePdf
               # .swift（片段期望串同性质），豁
               # 免随迁。
               "MomentBridgeExportProbe.swift",
               "MomentBridgeExportProbeFixture.swift",
               "MomentBridgeExportProbePdf.swift",
               # 0.9.114 合流再拆沿革：背景覆盖面
               # 判读段迁 MomentBridgeExportProbeBg
               # .swift（同性质片段期望串），豁免随迁。
               # 像素判读入册沿革（2026-12-05，
               # fix_export_print_scale）：打印面
               # 像素判读段新立 MomentBridgeExport-
               # ProbePixel.swift（同性质判读串），
               # 豁免随立。
               "MomentBridgeExportProbeBg.swift",
               "MomentBridgeExportProbePixel.swift"}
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
                  "MomentLibrary.swift",
                  "MomentLibrarySeed.swift"):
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
        # 原文件）。第二轮媒体道再拆：ImageLoader
        # 本体迁 MomentImageLoader.swift，豁免
        # 文件集随迁扩为两件（口径不变）。
        if p.name in ("MomentMediaDecode.swift",
                      "MomentImageLoader.swift") \
                and 'failNote:' in lines[ln - 1]: continue
        # 拆分 B9 沿革：平台名「哔哩哔哩」随
        # CardBlockView 迁 MomentBlockViews
        # .swift，PLATFORM_NAMES 豁免随迁
        # （口径不变：同集合、同一值；余豁
        # 免仍仅原文件）。第二轮分道E再拆：
        # CardBlockView 本体迁 MomentCard-
        # BlockView.swift，豁免随迁（口径不变）。
        if p.name in ("MomentBlockViews.swift",
                      "MomentCardBlockView.swift") \
                and val in PLATFORM_NAMES: continue
        # 导出整链重写沿革（2026-12-03）：平台
        # 名「哔哩哔哩」在导出链接卡判定点新立
        # 消费（编辑页卡面同规），PLATFORM_
        # NAMES 豁免随值迁 MomentExportBlocks
        # .swift（口径不变：同集合、同一值）。
        if p.name == "MomentExportBlocks.swift" \
                and val in PLATFORM_NAMES: continue
        # 导出整链重写沿革（2026-12-03）：MD 图
        # 片占位四值（Web md_image 同字面口径：
        # [图片：名]/[图片]/URL 形前缀片段）为
        # 内容结构字面、非界面文案（界面文案走
        # Lang 键），值集限定 MomentExport-
        # Markdown.swift 归类（口径：同值集、
        # 段外不豁免）。
        if p.name == "MomentExportMarkdown.swift" \
                and (val.startswith("[图片")
                     or val.startswith("![图片]")): continue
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
        # 上帝文件第二轮库道沿革：timing 赋值
        # （启动进度/冷启记行赋值面）随加载族
        # 迁 MomentLibraryLoad.swift、「此刻
        # 备份_」导出文件名前缀随备份族迁
        # MomentLibraryBackup.swift，两豁免
        # 随迁（口径不变：同窗口判据、同前
        # 缀；Load 内此刻备份_ 实测零命中、
        # Backup 内 timing 实测零命中，各不
        # 迁对方那面）。
        if p.name == "MomentLibraryLoad.swift":
            _lines = text.splitlines()
            _window = "\n".join(
                _lines[max(0, ln - 4):ln])
            if re.search(r'\btiming\s*=', _window) \
                    or 'var timing' in _window: continue
        if p.name == "MomentLibraryBackup.swift":
            if "此刻备份_" in val: continue
        # fix_expand_count_format 沿革（2026-12-03）：
        # 折叠计数单位后缀表（按语言码选档的数
        # 据值、非界面文案——界面文案走 Lang
        # 键）随 ExpandCountCore 纯核心立于
        # MomentHomeRows.swift，值集限定该文件
        # 归类（口径不变：同值集、段外不豁免）。
        if p.name == "MomentHomeRows.swift" \
                and val in {"萬", "億", "兆",
                            "万", "亿"}: continue
        # 拆分 B14 沿革：SlashCmds 的 kw 过滤
        # 全集（24 条命令关键词行）与图文卡占
        # 位模板两值（PH_TEMPLATES）随编辑器
        # 模型层段迁 MomentEditorModel.swift，
        # 两豁免随迁（口径不变：同行 kw: 标
        # 记、同模板值集；AUTONYMS/平台名/
        # timing/failNote/此刻备份_ 五面段内
        # 实测零命中、不迁，仍仅原文件）。
        if p.name in ("MomentEditorModel.swift",
                      "MomentEditorModelSlashCmds.swift"):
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

echo "[233] 产物语言包对账（2026-12-04 前置治理自 [9] 迁出：[9] 唯一产物依赖子检——产物含五包且与 Web 源 md5 一致，单一真源对账；APPB 沿 [8] 的 build/Moment.app。本组归 ARTIFACT 类、只在组版全量 verify 跑，判据逐字不变）"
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

echo "[10] 审计二轮 G+H 与追加项（0.9.43）"
# G 分组序（fix_settings_reorg 改判，用户
# 2026-11-28 定案）：外观→数据→手势→关于；天气
# 不再是分区——天气行在数据组内（数据组头之后、
# 手势组头之前）。旧账「外观→数据→天气→关于」
# （分组方案 A）随天气独立栏退役作废。
ln_app=$(grep -n '"settings.appearance"' "$SETALL" | head -1 | cut -d: -f1)
ln_dat=$(grep -n '"settings.data"' "$SETALL" | head -1 | cut -d: -f1)
ln_wea=$(grep -n '"settings.weather"' "$SETALL" | head -1 | cut -d: -f1)
ln_ges=$(grep -n '"settings.tips"' "$SETALL" | head -1 | cut -d: -f1)
ln_abo=$(grep -n '"settings.about"' "$SETALL" | head -1 | cut -d: -f1)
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
SV=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETALL")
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
  ok "SR-2 行归属：语言∈外观 / 天气∈数据 / 手势速览行∈使用技巧栏（各恰一）"
else
  bad "SR-2 行归属漂移：外观=$p_app 语言=$p_lang 数据=$p_dat 天气=$p_wea 手势头=$p_ges 手势行=$p_grow 关于=$p_abo"
fi
if python3 - "$SETALL" "$UITESTALL" <<'PYEOF'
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
# SR-5 高级页收纳锁（P-07，2026-12-03）：诊
# 断/桥两行自根数据组零残留、高级行恰一且
# 数据组行序 = 备份<回收<权限<天气<高级
# （用户功能层级与顺序不变）；高级页本体
# （目的地 body 直挂 item 恰一、两页构造、
# 行序 诊断<桥、自检面与 Diag 产线、分隔
# 线同值）+ settings.advanced 五语值锁 +
# 新文件构建接线计数（184 遍 + .o 恰 2）。
if python3 - "$LANGDIR" "$SH" <<'PYEOF'
import json, pathlib, sys
root = pathlib.Path("MomentSettings.swift").read_text(encoding="utf-8")
adv = pathlib.Path("MomentSettingsAdvanced.swift").read_text(encoding="utf-8")
ok = True
vi = root.find("struct SettingsView")
si = root.find("struct SettingsSubPage")
seg = root[vi:si] if 0 <= vi < si else ""
if seg.count('SetRow(title: Lang.t("settings.diag")') != 0:
    ok = False
if seg.count('SetRow(title: Lang.t("settings.bridge")') != 0:
    ok = False
if seg.count('SetRow(title: Lang.t("settings.advanced")') != 1:
    ok = False
order = ['SetRow(title: Lang.t("settings.backup")',
         'SetRow(title: Lang.t("recycle.title")',
         'SetRow(title: Lang.t("perm.title")',
         'SetRow(title: Lang.t("settings.weather")',
         'SetRow(title: Lang.t("settings.advanced")',
         'Lang.t("settings.tips")']
pos = [seg.find(s) for s in order]
if any(p < 0 for p in pos) or pos != sorted(pos):
    ok = False
if "struct AdvancedView" not in adv:
    ok = False
if adv.count("navigationDestination(item: Binding(") != 1:
    ok = False
if "DiagView(library:" not in adv or "BridgeSettingsView()" not in adv:
    ok = False
dpos = adv.find('SetRow(title: Lang.t("settings.diag")')
bpos = adv.find('SetRow(title: Lang.t("settings.bridge")')
if dpos < 0 or bpos < 0 or dpos > bpos:
    ok = False
for lit in ('id: "settings.advanced",', '"openDiag"',
            '"openBridge"', '"dismiss"',
            '"SET adv route ->"', '"SET advanced enter"',
            "T.borderSoft", "frame(height: 0.5)"):
    if lit not in adv:
        ok = False
exp = {"zh-CN": "高级", "zh-TW": "進階",
       "en-US": "Advanced", "ja-JP": "詳細設定",
       "ko-KR": "고급"}
d = pathlib.Path(sys.argv[1])
for code, want in exp.items():
    pack = json.loads((d / f"{code}.json").read_text(encoding="utf-8"))
    if pack.get("settings.advanced") != want:
        ok = False
# 构建接线（PD73 纪律：计数判定在本普查内
# 行计点、不以 shell 精确计数形态落锁）：
# 新文件全遍登记 186 行 + .o 行恰 2（自有
# 遍产出 + 主链接行）+ primary 在位。
# （基数沿革：184 → 185，fix_editor_body_
# tap_focus 增 editortextview primary 遍；
# 185 → 186，fix_editor_tap_session 增
# bridgeuitesttapfocus primary 遍；
# 185 → 186，fix_bg_sheet_remove_stale_r2
# 增 bgsheet 场景 primary 遍；116 合流树
# 两增并存，基数 185 → 187 据实合并改判；
# 其后逐文件基数随入册增长至 189；文本层
# 原生化重构再改判 189 → 197：新文件 8 件
# 入册各增一 primary 遍、本线实测据实改判；
# 同线 S4 退役四文件整删再改判 197 → 193；
# 其后随入册增长至 195；[216] 体量锁拆分
# fix_sz216_split_20261205 两新文件入册各
# 增一遍、实测改判 195 → 197。其后随入册
# 增长至 198；0.9.123 合流两增并存（编辑
# 附件条 + MD 双态 cycles 景两 primary 遍）
# 实测改判 198 → 199，账见 release_0.9.
# 123.md §二。其后 SZ216 拆分 MomentEditor-
# RunSpan 入册增一遍、实测改判 199 → 200。）
sh_lines = pathlib.Path(sys.argv[2]).read_text(
    encoding="utf-8").splitlines()
if sum(1 for ln in sh_lines
       if "MomentSettingsAdvanced.swift" in ln) != 199:
    ok = False
if sum(1 for ln in sh_lines
       if '"$OUT/settings_advanced.o"' in ln) != 2:
    ok = False
if not any('primary-file "$HERE/'
           'MomentSettingsAdvanced.swift"' in ln
           for ln in sh_lines):
    ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SR-5 高级页收纳：根数据组诊断/桥零残留 + 高级行末位（行序 备份<回收<权限<天气<高级）/ 高级页目的地直挂+两页构造+行序+自检面+Diag 产线 / 五语值锁 / 构建接线 194 遍"
else
  bad "SR-5 高级页收纳结构漂移"
fi
# S8 组头 uppercase 接线（SectionHeader 块内）。
SHDR=$(awk '/^struct SectionHeader/,/^struct BackupSectionTitle/' "$SETALL")
if echo "$SHDR" | grep -q 'textCase(.uppercase)'; then
  ok "S8 组头 uppercase 在位"
else
  bad "S8 组头缺 textCase(.uppercase)"
fi
# S3/S6 备份专用组件在位。
if has 'struct BackupSectionTitle' "$SETALL" \
   && has 'struct BackupRow' "$SETALL"; then
  ok "S3/S6 BackupSectionTitle/BackupRow 在位"
else
  bad "S3/S6 备份专用组件缺失"
fi
# S4/S5：备份 toast 全宽条（overlayCard panel、旧
# 999 胶囊零残留）、hero radius panelHero、成功色令牌。
BV=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETALL")
if echo "$BV" | grep -q 'overlayCard(radius: Radius.panel)' \
   && ! echo "$BV" | grep -q 'glassCard(radius: 999)' \
   && echo "$BV" | grep -q 'glassCard(radius: Radius.panelHero)'; then
  ok "S4/S5 备份 toast 全宽条 + hero radius 30"
else
  bad "S4/S5 备份 toast/hero 形态不对"
fi
# P-04 常驻数据风险提示（原生面，2026-12-03）：此前
# 数据丢失警示只在 Web 救援层/故障面出现；现备份页
# 导出导入区下方常驻本机口径一行（删 App 即失），
# 与 Web §56 同批。判据：BackupView 段内引用在位 +
# 两键五包齐备非空（警示色 T.warning 与引用同块、
# 由代码评审面守，不另设色锚防误伤同段横幅）。负
# 对照：摘引用或删任一键本项恰红。
if echo "$BV" | grep -q 'Lang.t("backup.data_risk_note_app")' \
   && python3 - "$LANGDIR" <<'PYEOF'
import json, sys
codes = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
for c in codes:
    with open(f"{sys.argv[1]}/{c}.json", encoding="utf-8") as f:
        pack = json.load(f)
    for k in ("backup.data_risk_note", "backup.data_risk_note_app"):
        if not pack.get(k, "").strip():
            sys.exit(1)
PYEOF
then
  ok "P-04 备份页常驻风险提示（原生本机口径）在位、两键五包齐备"
else
  bad "P-04 原生备份页常驻风险提示缺失（引用/警示色/五包键）"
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
if grep -q 'glassBorder.opacity(0.5)' "$SRC" "$SETALL"; then
  bad "M8 旧分隔线色 glassBorder.opacity(0.5) 残留"
else
  ok "M8 分隔线已全换 T.borderSoft"
fi
# H1 分组日期边界 ≤7/≤30。
if has 'if days <= 7 { return "week" }' "$HOMEALL" \
   && has 'if days <= 30 { return "month" }' "$HOMEALL"; then
  ok "H1 分组边界 ≤7/≤30"
else
  bad "H1 分组边界口径缺失"
fi
# H2 折叠态整卡点按优先走展开提示。
if has 'if let hint = expandHint' "$HOMEALL"; then
  ok "H2 折叠卡整卡点按展开在位"
else
  bad "H2 折叠卡整卡点按语义缺失"
fi
# H3 网格/窄屏空状态三态：搜索态键两处在位
# （gridEmpty 与 emptyRow 各一）。
n_st=$(grep -c 'empty.search_title' "$HOMEALL")
n_cs=$(grep -c 'empty.clear_search' "$HOMEALL")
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
TP=$(awk '/func togglePin/,/^    }$/' "$LIBALL")
if echo "$TP" | grep -q 'persist(it)' \
   && has 'it.updatedAt = Clock.isoNow()' "$LIBALL"; then
  ok "H5 置顶经 persist 刷新 updatedAt"
else
  bad "H5 置顶刷新 updatedAt 机制缺失"
fi
# 追加·小差 6：分组遇见序（byBucket 扫描成序、
# 旧固定序辅助量零残留）。
if has 'if byBucket\[b\] == nil { names.append(b) }' "$HOMEALL" \
   && ! grep -q 'bucketNewest' "$SRC"; then
  ok "小差6 分组遇见序在位、旧序辅助量零残留"
else
  bad "小差6 分组序实现不对"
fi
# 追加·小差 9：方卡药丸（旧 squareFoldRow 零
# 残留、squareFoldPill 在位）。
if ! grep -q 'squareFoldRow' "$SRC" \
   && has 'squareFoldPill' "$HOMEALL"; then
  ok "小差9 方卡展开药丸在位、旧实现零残留"
else
  bad "小差9 方卡药丸形态不对"
fi
# 追加·微差 11/12：标题上限 flex 推导式在位。
# 2026-12-04 改判（align_card_face_text_image，
# 用户令以图片卡为准对齐）：原推导（文本卡上限
# mainW * 0.6）退役、两卡统一 = mainW——本格改锁
# 新推导在位 + 旧式零残留；严口径单点锁在 [225]。
# 同日再改判（fix_card_align_native_runtime_
# 20261204，0.9.110 装机运行时实测推翻「上限
# 即分配」：软帧协商下标题/胶囊实渲染均未达
# 上限、随内容漂移）：布局决定收口纯核心
# HomeTitleRowMath 定额分配，titleCap 软上限
# 形态退役——本格改锁核心消费在位 + 两代旧
# 式（0.6 系数 / titleCap 软帧）零残留；严口
# 径单点锁改指 [226]。
if has 'HomeTitleRowMath.layout(' "$HOMEALL" \
   && ! has 'mainW \* 0.6' "$HOMEALL" \
   && ! has 'let titleCap = mainW' "$HOMEALL"; then
  ok "微差11/12 标题行布局定额单点在位（2026-12-04 运行时复核改判）"
else
  bad "微差11/12 标题行布局推导缺失"
fi
# 追加·小差 7：摘要 strip_markdown 全规则链在位。
if has 'static func stripFootnoteDef' "$HOMEALL" \
   && has 'static func stripMarkdown' "$HOMEALL" \
   && has 'static func stripTagTokens' "$HOMEALL"; then
  ok "小差7 摘要 strip 规则链在位"
else
  bad "小差7 摘要 strip 规则链缺失"
fi
# 追加·小差 10：附件清单判图在位。
if has 'static func attNameIsImage' "$HOMEALL" \
   && has 'manifestNames' "$HOMEALL"; then
  ok "小差10 附件清单判图在位"
else
  bad "小差10 附件清单判图缺失"
fi
# 追加·微差 16：多篇待删集（单槽旧字段零残留、
# 标记读面在位）。
# 沿革：拆分 B12 后待删集随 Library 迁
# MomentLibrary.swift，两在位腿改指 $LIBRARY、
# 单槽零残留腿扩至两文件同查（锁内容不变）。
if has 'pendingDeletions' "$LIBALL" \
   && has 'var deletedAtMs' "$LIBALL" \
   && ! grep -q 'private var deletionWork:' "$SRC" && ! grep -q 'private var deletionWork:' "$LIBALL"; then
  ok "微差16 多篇待删集在位、单槽零残留"
else
  bad "微差16 待删实现不对"
fi

echo "[11] 修复批 J1（0.9.44）：跨块导航/整页落焦/MD 公式/斜杠四缺/高亮/反链/判图 MIME/底表"
# J1-1 跨块导航机制链在位（按键钩 → handleKey →
# crossBlockArrow → textUnits 扁平链 + 弱注册表 +
# TextKit 2 行量测）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has 'func handleKey' "$EMODELALL" \
   && has 'func crossBlockArrow' "$EMODELALL" \
   && has 'func textUnits' "$EMODELALL" \
   && has 'func registerTV' "$EMODELALL" \
   && has 'enumerateTextLayoutFragments' "$EMODELALL" \
   && has 'EDIT caret cross-block' "$EMODELALL"; then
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
if ! grep -q 'frame(height: 220)' "$SRC" "$EVIEWALL" \
   && has 'minHeight: 220, maxHeight: .infinity' "$EVIEWALL" \
   && has 'ui.viewH - 195' "$EVIEWALL" \
   && has 'ui.viewH - 179' "$EVIEWALL" \
   && has 'ui.viewH - 187' "$EVIEWALL" \
   && has 'EDIT canvas focus ->' "$EVIEWALL"; then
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
   && has '"mathTex"' "$MDVIEWSALL"; then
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
if has 'static func rows' "$EMODELALL" \
   && ! grep -q 'static func filtered' "$SRC" \
   && has 'func slashMoveSel' "$EMODELALL" \
   && has 'slashSel' "$EMODELALL" \
   && has 'fillAccent18' "$TOKENS" \
   && has 'c.ty' "$EMODELALL"; then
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
if has '"highlight": true' "$MDVIEWSALL" \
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
MDJ1=$(sed -n '/^struct MdImageView/,/^struct [A-Z]/p' "$MDVIEWSALL")
if has 'struct MdImageView' "$MDVIEWSALL" \
   && has 'MdImageView(urlString: src' "$MDVIEWSALL" \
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
if has 'stripBacktickSpans' "$LIBALL" \
   && has 'stripEscapedWiki' "$LIBALL" \
   && has 'scanWikiTargets' "$LIBALL" \
   && ! grep -q 'inner.count > 200' "$SRC" && ! grep -q 'inner.count > 200' "$LIBALL" \
   && has 'Text("↗")' "$EVIEWALL"; then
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
if has 'attachmentTypesJson' "$LIBALL" \
   && has 'func attIsImage' "$HOMEALL" \
   && has 'refreshAttachmentTypes' "$LIBALL" \
   && ! grep -q 'imageExts' "$SRC" && ! grep -q 'imageExts' "$LIBALL"; then
  ok "J1-8 判图 MIME 优先（双表 + FFI 接线）"
else
  bad "J1-8 判图 MIME 实现不对"
fi
# J1-9 底表 padding 账：BackupView 段内卡底距
# 14+safe（Web panels.css 静态账）。
BV2=$(awk '/^struct BackupView/,/^struct GesturesView/' "$SETALL")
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
SEG1=$(awk '/^struct MdSegsView/,/^struct MdBlockView/' "$MDVIEWSALL")
SEG2=$(awk '/^struct MdBlockView/,/^struct MdCalloutView/' "$MDVIEWSALL")
if has 'struct MdTextGroupView' "$MDVIEWSALL" \
   && has 'shouldInteractWith' "$MDVIEWSALL" \
   && has 'textContainerInset = .zero' "$MDVIEWSALL" \
   && has 'lineFragmentPadding = 0' "$MDVIEWSALL" \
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
# 分发集 + mathBlock 围栏产出。
# 改判（2026-12-05，fix_editor_md_dual_state，
# R51）：mathBlock 产出形态随双态 forge 整替——
# 旧逐字三行字面与写死光标偏移 3 两腿退役，改
# 锁 forgeMd 段的围栏构造（codeBlock/mathBlock
# 同臂、fence 按项选 $$）与计算落点（pending-
# CaretOffset = caret：围栏项落内容行），命题
# 不变（公式块经斜杠产出围栏、光标落围栏内）。
MATHSEG=$(awk '/func forgeMd/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
# 锁值沿革（2026-12-07 P2 双端统一）：行内公式
# act 自原生独名 mathInline 改判 Web 表项 formula
# （oid/ty/标题键同步、表内位置随 Web 序），两腿
# 字面随行；命题不变（行内公式入行内分发集）。
# C1 规格单源改判（2026-12-07）：两项定义本体迁
# core slash_spec.rs 规格表，原生经 FFI 派生——
# 定义两腿改指 core 表（同 HT224-1 式），Swift 侧
# 分发/forge/落点消费腿原样保留；命题不变（定义
# 缺失或消费断线仍红）。
if has 'act: "mathBlock", oid: "mathBlock", ty: "math_block"' ../../../crates/core/src/slash_spec.rs \
   && has 'act: "formula", oid: "formula", ty: "inline_formula"' ../../../crates/core/src/slash_spec.rs \
   && has '"highlight", "link", "formula"' "$EMODELALL" \
   && echo "$MATHSEG" | grep -q 'case "codeBlock", "mathBlock":' \
   && echo "$MATHSEG" | grep -q '"$$"' \
   && has 'pendingCaretOffset = caret' "$EMODELALL"; then
  ok "0.9.46 斜杠公式块/行内公式（定义 + 分发 + forge 围栏产出）"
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
LV13=$(awk '/^struct ListView/,0' "$HOMEALL")
# 沿革：拆分 B12 后 judgePreviousLaunch 定义
# 与 init 调用随 Library 迁 MomentLibrary
# .swift，本普查入参改指 $LIBRARY（点名集与
# 归名口径不变；ListView 段零出现腿仍查
# $SRC 的 LV13 段）。
R132OUT=$(python3 - "$LIBALL" <<'PYEOF'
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
RL13=$(awk '/func reload\(lib/,/^    func retryLoad/' "$LIBALL")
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
   && [ "$(( $(grep -c 'OPS skip step=' "$SRC") + $(grep -c 'OPS skip step=' "$LIBALL") + $(grep -c 'OPS skip step=' "$HOMEALL") ))" -ge 3 ] \
   && echo "$RV" | grep -q 'OpsDirectives.shared.fetch' \
   && has 'bootAppliedOps.forceSafeMode' "$LIBALL"; then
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
JUDGE13=$(sed -n '/private func judgePreviousLaunch/,/^    }$/p' "$LIBALL")
if has 'bridge-safe-mode-arm.json' "$BOPSALL" \
   && has 'bridge-safe-mode-arm-audit.json' "$BOPSALL" \
   && has 'enum BridgeSafeModeArmStore' "$BOPSALL" \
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
BOOTSEG=$(awk '/^enum BootMode/,/^}/' "$LIBALL")
if has 'func enterRescueManually()' "$LIBALL" \
   && has 'source: "manual"' "$LIBALL" \
   && has 'src=manual' "$LIBALL" \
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
if has 'SMOKE 冷启失败 v=' "$LIBALL" \
   && has 'SMOKE 冷启完成 v=' "$LIBALL"; then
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
LD13=$(awk '/func launchDone/,/^    }$/' "$LIBALL")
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
SUSP13=$(awk '/static func launchSuspend/,/^    }$/' "$LIBALL")
RESU13=$(awk '/static func launchResume/,/^    }$/' "$LIBALL")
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
R1317OUT=$(python3 - "$SRC" "$DIAG" "$LIBALL" "$HOMEALL" <<'PYEOF'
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
R1318OUT=$(python3 - "$LIBALL" <<'PYEOF'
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
BROW=$(awk '/^struct BlockRow/,/^struct EditorView/' "$EVIEWALL")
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
   && has 'DRAG pickup id=' "$EVIEWALL" \
   && has 'DRAG menu show id=' "$EVIEWALL"; then
  ok "J14-5 拖拽全链打点五点齐备"
else
  bad "J14-5 拖拽打点缺失（下轮真机将无从定位）"
fi
# J14-6 菜单改由拾起呈现：统一菜单状态 + 呈现层 +
# 拾起置位齐备（旧 contextMenu 项集的行为等价承
# 接面）。
# 取点沿革：拆分 B13 后呈现层/置位/面板三点
# 随 BlockRow/EditorView 迁 $EVIEW，改指新
# 文件；状态点（EditorModel）留 $SRC。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
# 改判（2026-12-04，fix_style_menu_pickup_retire，
# R51）：样式转换七项退役——本锁改守「删除块单
# 项菜单由拾起呈现」：面板段负查（转换项零残
# 留）+ 删除项正查（两腿并行落码，PD73 净增 2）。
# 改判（2026-12-04，fix_menu_unify_formU，R51）：
# 用户裁形态 U——第二套菜单层（文本族单项层）
# 整段退役、统一层泛化全块型、拾起无条件置位单
# 字段。本锁随之改守统一形态：状态/层/置位三腿
# 改指统一字段与层；面板段（$EMENUS 取段：标题
# 分派函数 + 面本体）正查删除动作单点与两族标
# 题键同在（删除标题逐族保原值 = 甲等价）；负
# 查两腿——旧层标识全 app 零残留（grep *.swift）
# + 解耦负对照（文本族七型不在结构原子分类集
# 内而菜单可达：菜单路由与原子分类解耦、硬禁
# 扩集）。腿数与原式同为 6（段正查并一行、两负
# 查各一行），PD73 PRES 中性、不动帽。
# 血统续注（2026-12-04，fix_setblocktype_
# retire，116 合流并注）：负查字面 setBlockType
# 的模型本体已整段退役（产品消费方归零、用户
# 裁整段去除），该字面并入下式零残留腿作防复
# 活守、判据与计数不变。
CMSEG=$(awk '/func deleteTitleKey/,/func cardMenuEditAction/' "$EMENUS")
# 改判（文本层原生化重构 S3，2026-12-05，R51）：
# 拾起置位本体自 BlockRow 抽为 EditorModel 拖
# 拽核心单点（dragPickupCore，BlockRow/RunRow
# 双行共用），置位字面随迁为模型内自赋值
# `cardMenuBlockId = block.id`（EVIEWALL 含
# BlockRowDrag 分册、取面不变；锁的机制 =
# 拾起同拍置位单点，判据不变）。
if has '@Published var cardMenuBlockId' "$EMODELALL" \
   && has 'var cardMenuLayer' "$EVIEWALL" \
   && has 'cardMenuBlockId = block.id' "$EVIEWALL" \
   && echo "$CMSEG" | grep -qF 'editor.deleteBlock(block)' && echo "$CMSEG" | grep -qF '"menu.delete_block"' && echo "$CMSEG" | grep -qF '"editor.delete_block"' && echo "$CMSEG" | grep -qF 'deleteTitleKey(for: block)' \
   && ! grep -rqE 'blockMenu|isCardType' --include='*.swift' . \
   && ! awk '/static let cardMenuTypes/,/\]/' "$EMODELALL" | grep -qE '"paragraph"|"heading"|"todo"|"quote"|"callout"|"bulleted-list"|"numbered-list"' \
   && ! echo "$CMSEG" | grep -qF 'setBlockType'; then
  ok "J14-6 拾起菜单统一单层（全块型置位 + 删除单点双标题 + 旧层零残留 + 解耦负对照）"
else
  bad "J14-6 拾起菜单统一形态缺失（分层残留/标题分派缺失/分类集被扩）"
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
# 改判（文本层原生化重构 S3，2026-12-05，R51）：
# 同 J14-6——置位/收敛本体迁 EditorModel 拖拽
# 核心（BROW 段跨 BlockRowDrag 分册、段内含
# 核心本体），字面改判模型内自赋值形态。
if ! echo "$BROW" | grep -v '^[[:space:]]*//' \
     | grep -q 'if isCardType { return false }' \
   && echo "$BROW" | grep -q 'cardMenuBlockId = block.id' \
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
if has 'tv.textDragInteraction?.isEnabled = false' "$ETEXTALL" \
   && has 'func convergeSelectionOnPickup' "$EMODELALL"; then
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
ROWBG=$(echo "$BROW" | awk '/var rowBackground/,/^    }/')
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
# 改判（fix_persist_premutation_leak）：
# touchMemos 写点 +1（persist 写失败回滚换
# 块 = 内容变更，写点 6→7、总数 7→8），同
# 上口径入集。
n_tm=$(grep -c 'touchMemos()' "$LIBALL")
n_tf=$(grep -c 'touchManifest()' "$LIBALL")
if has 'private func assembleGroups' "$HOMEALL" \
   && has 'groupsCache.key == key' "$HOMEALL" \
   && has 'var memosVersion' "$LIBALL" \
   && [ "$n_tm" = 8 ] && [ "$n_tf" = 5 ]; then
  ok "T15-1 归组按版本缓存（bump 写点全集 memos 7 + manifest 4）"
else
  bad "T15-1 归组缓存缺失或 bump 计数漂移（memos=$n_tm 应 8、manifest=$n_tf 应 5）"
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
AVT=$(awk '/func loadAvatar/,/^    }/' "$LIBALL")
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
if has '@Published var menuBuilt' "$EVIEWALL" \
   && has 'if ui.menuBuilt {' "$EVIEWALL" \
   && has 'final class HeaderMeasure' "$EVIEWALL" \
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
if has 'func claimInitialFocus' "$ETEXTALL" \
   && has 'func recordCreateClaim' "$EMODELALL" \
   && has 'createClaimAttempts' "$EMODELALL" \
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
if has 'CREATE dest' "$EMODELALL" && has 'CREATE listpass' "$HOMEALL" \
   && has 'CREATE avatar' "$LIBALL" && has 'CREATE claim' "$EMODELALL" \
   && has 'CREATE kb' "$EMODELALL" && has 'CREATE settle' "$EMODELALL" \
   && has 'traceBodyPasses' "$EMODELALL"; then
  ok "T15-6 CREATE 打点七点齐全（dest/listpass/avatar/claim/kb/settle/bodypass）"
else
  bad "T15-6 CREATE 打点缺项（下轮真机将无从定案）"
fi
# T15-7 focus 段口径修复：未记基点输出 na（取代旧
# 巨值/-1），settle 总账函数在位。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if has '"na"' "$EMODELALL" && has 'func logCreateSettle' "$EMODELALL" \
   && has 'func traceMs' "$EMODELALL"; then
  ok "T15-7 分段未记基点输出 na + settle 总账在位"
else
  bad "T15-7 traceMs/settle 缺失（focus 段巨值缺陷未修）"
fi
# T15-8 键盘编排（治 S3）：内容层键盘安全区免疫 +
# 落定底距通道在位，单列底距账含 kbPad。
# 沿革：拆分 B13 后三腿随 EditorView 迁
# MomentEditorView.swift，改指 $EVIEW（锁
# 内容不变）。
if has 'ignoresSafeArea(.keyboard, edges: .bottom)' "$EVIEWALL" \
   && has 'func settleKbPad' "$EVIEWALL" \
   && has '40 + ui.kbPad' "$EVIEWALL"; then
  ok "T15-8 编辑区键盘免疫 + kbPad 落定一次应用"
else
  bad "T15-8 键盘免疫/落定底距缺失"
fi


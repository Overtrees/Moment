# verify_ios 分段 01：组 [1] 至 [15]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
# census 集合恒等普查引擎（Phase2/W-d
# 子线 B，2026-12-07）：把原 shell 文本锁（在位/缺席/精确计数/出现数）登记为(源, 模式, 期望) 集合，
# 实测命中集与登记集恒等才过；任一不合逐条打印源/模式/期望/实测。判据与原 grep 形逐字等价：模式默认
# BRE（同 has/grep -q），期望后缀 F为定串、E 为 ERE、I 为不分大小写；计数为命中行数（同grep -c），O
# 前缀为出现次数（同 grep -o|wc -l）。源：@f 路径（读文件）、@e 标签 "$VAR"（同 echo 管道）、@t
# 标签 "$VAR"（同 printf '%s' 管道）；其后 (模式 期望)成对登记，换源再写 @f/@e/@t。@a N 路径…
# 为多文件任一在位（同 grep -q 多文件）；@+ 期望 模式 源… @. 为跨源计数和（同 $((grep -c + grep
# -c))）。定义置 01 段首（静态抽取前置区与全量 source 序均先于各组）。
# 引擎本体单源 verify_ios_census.py（infra 批抽出）：
# 常驻 serve 进程跨调用复用文件行/正则缓存，@e/@t 内容
# 直传免临时文件；判据与原内嵌 heredoc 逐字等价。常驻
# 起不来（无 python3/文件缺失）回退一次性模式，判据不变。
_CENSUS_OK=
census() {
  local _rc _n _line _a
  if [ -z "$_CENSUS_OK" ]; then
    if [ -f verify_ios_census.py ] && command -v python3 >/dev/null 2>&1; then
      coproc _CENSUS { python3 verify_ios_census.py --serve; } 2>/dev/null
      _CENSUS_OK=1
    else
      _CENSUS_OK=0
    fi
  fi
  if [ "$_CENSUS_OK" != 1 ]; then
    python3 verify_ios_census.py "$@"
    return $?
  fi
  {
    printf '%s\n' "$#"
    for _a in "$@"; do
      local LC_ALL=C
      printf '%s\n' "${#_a}"
      printf '%s' "$_a"
    done
  } >&"${_CENSUS[1]}" || { _CENSUS_OK=0; python3 verify_ios_census.py "$@"; return $?; }
  IFS= read -r _rc <&"${_CENSUS[0]}" || { _CENSUS_OK=0; python3 verify_ios_census.py "$@"; return $?; }
  IFS= read -r _n <&"${_CENSUS[0]}"
  while [ "$_n" -gt 0 ]; do
    IFS= read -r _line <&"${_CENSUS[0]}"
    printf '%s\n' "$_line"
    _n=$((_n - 1))
  done
  return "$_rc"
}
# 硬编清理 A 路（2026-12-22，用户裁定存量清零）派生计数助手：
# cntA/cntAF/cntAE 模式 文件… = BRE/定串/ERE 命中行数合计（同 census
# 行计数口径）；cntAV/cntAVF 模式 段文本 = 段内命中行数。期望计数由此
# 从配对模式/注册表/枚举集现算，不再写死绝对值；派生源与被锁模式须为
# 不同面（配对/定义/清单），同面自计数恒等不算派生、禁用。
cntA() { local _p=$1; shift; grep -h -c -- "$_p" "$@" 2>/dev/null | awk '{s+=$1} END{print s+0}'; }
cntAF() { local _p=$1; shift; grep -h -cF -- "$_p" "$@" 2>/dev/null | awk '{s+=$1} END{print s+0}'; }
cntAE() { local _p=$1; shift; grep -h -cE -- "$_p" "$@" 2>/dev/null | awk '{s+=$1} END{print s+0}'; }
cntAV() { printf '%s\n' "$2" | grep -c -- "$1" || true; }
cntAVF() { printf '%s\n' "$2" | grep -cF -- "$1" || true; }
# partA 模式 源 模式字面 上下文锚…：把源按锚序切段（锚为定串、须按序
# 出现，末锚可为 @end:锚 表示末段止于该锚、不计入上下文数），每段内
# 模式字面 eq 恰一次 / ge 至少一次才打印上下文数，否则打印 0（调用方
# 以 -gt 1 守卫判红，防模式全缺时 census 零期望假绿）。源为 - 时读
# stdin（段文本）；模式 eqf/gef 时锚为文件清单、逐文件判模式出现次数，
# 打印文件数。上下文即登记集：新增落点不在登记上下文内即总数恒等破裂
# 判红，登记上下文内重复落点即 partA 归零判红，锁强度不低于绝对计数。
_partA_py=$(cat <<'PYEOF'
import sys
mode, src, pat = sys.argv[1], sys.argv[2], sys.argv[3]
anchors = sys.argv[4:]
def ok_counts(counts):
    if mode in ('eq', 'eqf'):
        return all(c == 1 for c in counts)
    return all(c >= 1 for c in counts)
if mode in ('eqf', 'gef'):
    counts = []
    for f in anchors:
        try:
            counts.append(open(f, encoding='utf-8', errors='ignore').read().count(pat))
        except OSError:
            counts.append(0)
    print(len(anchors) if anchors and ok_counts(counts) else 0)
    sys.exit(0)
text = sys.stdin.read() if src == '-' else open(src, encoding='utf-8', errors='ignore').read()
end = None
if anchors and anchors[-1].startswith('@end:'):
    end = anchors[-1][5:]; anchors = anchors[:-1]
pos = []
cur = 0
for a in anchors:
    i = text.find(a, cur)
    if i < 0:
        print(0); sys.exit(0)
    pos.append(i); cur = i + len(a)
if end is not None:
    j = text.find(end, cur)
    if j < 0:
        print(0); sys.exit(0)
    bounds = pos + [j]
else:
    bounds = pos + [len(text)]
counts = [text[bounds[k]:bounds[k+1]].count(pat) for k in range(len(anchors))]
print(len(anchors) if anchors and ok_counts(counts) else 0)
PYEOF
)
partA() { python3 -c "$_partA_py" "$@"; }
echo "[1] 版本串三处一致"
v_sh=$(grep -o 'CFBundleShortVersionString</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
# 取值锚定版本号行构件段（2026-12-27 改判：「关于」行改版本号项、settings.about 键退役，
# 旧锚 settings.about 恒不命中致 bundle读=0 假红；改锚 SettingsVersionRow 段界、段内认
# settings.version 标签 + bundle 读，段外数字 Text 不入账）（AUD-C-06 改锚血统：旧法取全文件
# 首个数字 Text、仅因现行文件恰一处而偶合正确，属锁文本不锁机制）。
# 设置页版本认包内 Info.plist 单源（bundle 读），禁数字字面第二源（1.3.9 出包根治：字面与版本源脱节）。
VROW=$(awk '/struct SettingsVersionRow/{f=1} f&&/^}/{print; exit} f' "$SETALL")
v_sw=$(printf '%s\n' "$VROW" | grep -c 'CFBundleShortVersionString')
v_lab=$(printf '%s\n' "$VROW" | grep -c 'settings\.version')
v_lit=$(printf '%s\n' "$VROW" | grep -o 'Text("[0-9][0-9.]*")' | head -1)
b_sh=$(grep -o 'CFBundleVersion</key><string>[^<]*' "$SH" | sed 's/.*<string>//')
if [ -n "$v_sh" ] && [ "$v_sw" -ge 1 ] && [ "$v_lab" -ge 1 ] && [ -z "$v_lit" ]; then
  ok "版本 $v_sh（设置页认包内单源，build $b_sh）"
else
  bad "版本单源漂移：脚本=$v_sh bundle读=$v_sw 字面=$v_lit"
fi

echo "[2] 工具链禁区零回潮（本工具链 + iOS 27.2.1 定案）"
# 只查代码行：整行注释里提及禁区词（交代口径）不算回潮。派生面沿革：拆分 B11 后设置族迁
# MomentSettings.swift，原对 $SRC 全文的去注释口径扩为 $SRC +$SETVIEWS 两文件拼接——段只是换了文件、
# 内容恒段只是换了文件、内容恒等，[2] 禁区与
CODE=$( { grep -v '^[[:space:]]*//' "$SRC"; \
  grep -v '^[[:space:]]*//' "$SETALL"; \
  grep -v '^[[:space:]]*//' "$LIBALL"; \
  grep -v '^[[:space:]]*//' "$EVIEWALL"; \
  grep -v '^[[:space:]]*//' "$EMODELALL"; \
  grep -v '^[[:space:]]*//' "$HOMEALL"; \
  grep -v '^[[:space:]]*//' "$IMGVALL"; } )
if census @e CODE "$CODE" 'Section[[:space:]]*\(' AE '^[[:space:]]*Section[[:space:]]*\{' AE; then
  ok "无 Section builder"
else
  bad "出现 Section builder（构建即 trap 的定案禁区）"
fi
# @State 禁区改判（0.9.81 组版）：旧口径只扫$CODE 七文件拼接面——feat_recycle_bin 的新文件
# MomentRecycleBin.swift 不在面内、误用@State 漏过本机 verify，tree 冒烟构建段实
CODEALL=$( { for f in ./*.swift; do \
  grep -v '^[[:space:]]*//' "$f"; done; } )
if census @e CODEALL "$CODEALL" '@State[[:space:]]' AE '@State$' AE; then
  ok "无 @State"
else
  bad "出现 @State（宏插件缺失，须 ObservableObject）"
fi
if census @e CODE "$CODE" 'PhotosPicker' A; then
  ok "无 PhotosPicker"
else
  bad "出现 PhotosPicker（本工具链不可见，须 PHPicker）"
fi
if census @e CODE "$CODE" 'VideoPlayer' A; then
  ok "无 SwiftUI VideoPlayer"
else
  bad "出现 SwiftUI VideoPlayer（不可见，须 AVPlayerViewController）"
fi
# SDK 单点锁（2026-11-29 合并定案）：构建脚本只许引用iPhoneOS27.2.sdk（$HOME/ios-native 口径），
# 27.1 与.ios-sdk 布局零残留；部署目标由 -target 钉住、与 sysroot 版本无关，改指行为等价（钉值沿革：
# ios16.0 → ios17.0，2026-11-30 target 抬 17 裁定，
if grep -nE '27\.1|\.ios-sdk' smoke_ios.sh "$SH" \
     ../build-app.sh ../build-ipa.sh >/dev/null 2>&1; then
  bad "构建脚本仍引用 iPhoneOS27.1/.ios-sdk（SDK 单点 27.2 定案）"
else
  ok "构建脚本 SDK 单点 27.2（无 27.1/.ios-sdk 残留）"
fi
# 部署目标锁（2026-11-30 用户裁定 target 抬 17）：构建面（与 SDK 单点锁同脚本集）ios16
# 钉值零残留（-target / MinimumOSVersion / accord 部署目标 /pack-ipa --min-os 四形态），
# 且主构建与冒烟的
DTGT=$(python3 - "$SH" <<'PYEOF'
import re, sys
scripts = ["smoke_ios.sh", "build-app2.sh",
           "../build-app.sh", "../build-ipa.sh"]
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
            avatarData setAvatar mdClassify mdIsBlockPreview mdParseJson; do
    if has "$fn" "$BIND"; then ok "ffi $fn"; else bad "ffi 缺 $fn"; fi
  done
else
  bad "bindings 文件不存在：$BIND"
fi

echo "[4] 数据契约守卫（批 A/B 定案形态在位）"
# 沿革：拆分 B12 后包装形解析随 Library 迁MomentLibrary.swift，本腿改指 $LIBRARY（锁内容不变）。
if census @f "$LIBALL" 'quarantined' P; then ok "list 包装形解析在位"; else bad "Swift 侧未见包装形解析（quarantined）"; fi
if census @f ../../../crates/storage/src/lib.rs 'list_memos_tolerant' P; then ok "storage 逐篇容错在位"; else bad "storage 缺 list_memos_tolerant"; fi
if census @f ../../../crates/ffi/src/lib.rs '"quarantined"' P; then ok "ffi 包装形输出在位"; else bad "ffi 未输出包装形"; fi
# 沿革：拆分 B5 后 launchInProgress 哨兵表随 LangStore.hasExistingState 迁MomentLang.swift，
# 本腿改指 $LANGF（锁内容不变：哨兵键在位）。
if census @f "$LANGF" 'launchInProgress' P; then ok "启动守卫在位"; else bad "启动守卫缺失"; fi
# 沿革：拆分 B12 后冷启 SMOKE 行随 Library迁 MomentLibrary.swift，本腿改指 $LIBRARY。
if census @f "$LIBALL" 'SMOKE' P; then ok "冷启 SMOKE 行在位"; else bad "冷启 SMOKE 行缺失（真机冒烟证据链断）"; fi
# 沿革：拆分 B12 后清单查名接线随 Library 迁MomentLibrary.swift，本腿改指 $LIBRARY。
if census @f "$LIBALL" 'attachmentNamesJson' P; then ok "清单查名接线在位（图片页标题真值源）"; else bad "Swift 侧未接 attachmentNamesJson（图片页标题将回退「图片」）"; fi
if census @q @a 2 "$SRC" "$EVIEWALL" 'let panelH: CGFloat = 320' P; then bad "斜杠面板 320 写死估高回潮（#52 实测高定位被回退）"; else ok "斜杠面板无写死估高（实测高定位在位）"; fi
# 沿革：拆分 B13 后 slashEstimateH/slashPanelH随 EditorView 迁 MomentEditorView.swift，两腿改指
# $EVIEW（锁内容不变）；320 写死负腿同行折入两文件同查。
if census @f "$EVIEWALL" 'slashEstimateH' P 'slashPanelH' P; then ok "斜杠实测高状态 + 首帧估高在位"; else bad "斜杠实测高机制缺失（#52）"; fi
# 截断锚定 ImagePageView 段内的真实截断式（AUD-D-02改锚：旧法全文件 grep 'prefix(12)' 恒命中 UUID
# 等九处无关用例、断言恒真）。段界至 @main（开屏状态机迁出主文件后改锚，fix_splash_flash_
IMGPG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if census @e IMGPG "$IMGPG" 'String(n.prefix(12))' PF '+ "…"' PF; then ok "图片页标题 12 字截断在位"; else bad "图片页标题截断缺失（用户定 12 字 + …）"; fi
# G7 沿革：拆分 B4 后 logOnce/logErrorOnce 随DiagLog 迁 MomentDiag.swift，取源改指 $DIAG。
if census @f "$DIAG" 'func logOnce' P 'func logErrorOnce' P; then ok "Diag 去重原语在位（G7）"; else bad "Diag logOnce/logErrorOnce 缺失（G7）"; fi
# G8 沿革：拆分 B4 后 ErrBadgeOverlay 定义迁MomentDiag.swift、应用根实例化仍在 $SRC——定义改指
# $DIAG、实例化留 $SRC（锁内容不变）。改判（2026-12-08 FailToast 整替错误徽章）：挂根面改
# FailToastOverlay（定义 $DIAG、根实例化 $SRC 同位），ErrBadge 字面两文件零残留锁退役。
if census @f "$DIAG" 'struct FailToastOverlay' P 'ErrBadge' A @f "$SRC" 'FailToastOverlay()' P 'ErrBadge' A; then ok "失败 toast 已上提应用根（G8，原徽章位）"; else bad "失败 toast 未上提应用根（G8）"; fi
# errBadgeLayer 负腿沿革：拆分 B13 后EditorView 随编辑器视图族迁 $EVIEW，
# 零残留腿同行折入两文件同查（锁内容不变）。
if census @q @a 2 "$SRC" "$EVIEWALL" 'errBadgeLayer' P; then bad "EditorView 旧徽章层回潮（与根层双份呈现）"; else ok "EditorView 无旧徽章层（单份呈现）"; fi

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
  ok "107 项 checksum 双向一致（线 AM MD 资产包三函数 +3 至 107；导出下沉 A 卡臂四函数 +4 至 104；第六合流附件文件面 +2、线 I3 文法单源 +2 至 100；run-in/kv chip +2 至 98；行内原子 core 取材/MD 导入 +2 至 96；Phase 3 +19 至 52；Phase 4 回收四 52→56；Phase 3b A4 +2/A5 +1/A6 +13 至 72；ios_sync 入店 +1、摘要回退 +1 至 74；导出整链 MD +1/斜杠 +2/HTML 块模板十三 +13 至 90，任务36 流式文件面 +2 至 92，未解析音乐骨架判定+模板 +2 至 94，ZIP 重复面销账统一 buildZip）（改导出面未重生 bindings 会在此红）"
else
  bad "checksum 不一致：bindings 与 ffi 契约测试表对不上"
fi

# [6b] bindings Swift 引用的 uniffi 符号须在 C 头声明齐备（2026-12-14 I3 手加 Swift 绑定漏头文件，
# 静态全绿而交叉编译/Actions 编译红；符号集差集锁机制，负对照删任一声明即红）。
hdr_missing=$(python3 - <<'PYEOF'
import re
sw=open('../bindings/moment_ffi.swift').read()
hd=open('../bindings/moment_ffiFFI.h').read()
syms=set(re.findall(r'\b(?:uniffi_moment_ffi|ffi_moment_ffi)_[a-z0-9_]+',sw))
decl=set(re.findall(r'\b(?:uniffi_moment_ffi|ffi_moment_ffi)_[a-z0-9_]+(?=\()',hd))
print(' '.join(sorted(syms-decl)))
PYEOF
)
if [ -z "$hdr_missing" ]; then
  ok "bindings Swift uniffi 符号在 C 头声明齐备（[6b]）"
else
  bad "bindings C 头缺声明：$hdr_missing"
fi

echo "[7] 几何前提断言（数字依赖的结构前提，改一漏一即红）"
# 标题胶囊横排不溢出的前提组：坞上限 W−124/W−204 只在页眉两段 Spacer 紧贴（minLength 0）时成立——
# 0.9.35 长标题溢出定因即此账漏算。两处 Spacer 与公式必须同在。取段沿革：拆分 B13 后
# EditorHeaderView 随不变：Spacer 计数与胶囊公式口径恒等）。
hstart=$(grep -n '^struct EditorHeaderView' "$EVIEWALL" | cut -d: -f1)
hend=$(awk -v s="$hstart" 'NR > s && /^struct [A-Z]/ { print NR; exit }' "$EVIEWALL")
[ -z "$hend" ] && hend=$(wc -l < "$EVIEWALL")
HDR=$(sed -n "${hstart},${hend}p" "$EVIEWALL" | grep -v '^[[:space:]]*//')
# 计数域收窄到标题行段（struct 起 → 胶囊上限公式行）：J1 反链行（同 struct 段内）自带一枚尾随
# Spacer，与页眉前提无关；整段计数会误红（探针随结构复审，2026-11-27 tree 冒烟实证）。
# 改判（方案A 2026-12-26）：胶囊上限按形态扣减，公式锚改 sideDeduct
hend2=$(awk -v s="$hstart" 'NR > s && /headerW - sideDeduct/ { print NR; exit }' "$EVIEWALL")
HDR2=$(sed -n "${hstart},${hend2}p" "$EVIEWALL" | grep -v '^[[:space:]]*//')
n_sp0=$(echo "$HDR2" | grep -c 'Spacer(minLength: 0)')
# 改判（2026-12-09 Duo 竖栏批）：页眉双形态——竖栏 railHeaderOverlay
# 标题坞两侧紧贴 Spacer ×2 + 普通横排 ×2，计数域（struct 起→胶囊
# 上限公式行）实测 4，两形态前提同为紧贴、公式不变。
if census @e HDR "$HDR" 'headerW - sideDeduct' P && [ "$n_sp0" = 4 ]; then
  ok "页眉 Spacer 紧贴 ×4（竖栏/普通双形态各 2）+ 胶囊上限坞口径（横排不溢出前提组）"
else
  bad "页眉紧贴 Spacer=$n_sp0（应 4）或胶囊上限公式不在——横排溢出前提已坏"
fi
# 段距整组前提：栏 spacing 与拖拽让位 gap 必须同值（0.9.33 段距重算的结构账：改栏距必同步改 gap）。
# 沿革：拆分 B10 后 inset 腿随 EditorTextView迁 MomentEditorText.swift，改指 $ETEXT（锁
if census @f "$EVIEWALL" 'let gap: CGFloat = 6' P 'VStack(alignment: .leading, spacing: 6)' P @f "$ETEXTALL" \
   'top: 2, left: 0, bottom: 2' P; then
  ok "段距合成前提组（栏 spacing 6 == 拖拽 gap 6、文本 inset 2）"
else
  bad "段距前提组缺项：栏 spacing / 拖拽 gap / UITextView inset 三者须同改"
fi
# gallery 瓦高前提：图瓦与空瓦同高 366（0.9.33 #33/#34）；2026-11-28 fix_native_gallery_batch
# 曾增补有图态添加瓦同高入册（3 处），同日 fix_gallery_skeleton_spawn 随瓦形追加入口退役回 2
# 处（图瓦 + 空瓦源行）。
# 2026-12-28 [386] 改判：瓦高认 tileH 单源（双栏窄屏 220/余 366），同高前提不变。
n_g366=$(( $(echo "$CODE" | grep -c 'frame(height: tileH)') + $(grep -c 'frame(height: tileH)' "$BVIEWSALL") ))
if [ "$n_g366" = 2 ]; then
  ok "gallery 图瓦/空瓦同高 tileH（366/双栏窄屏220）"
else
  bad "gallery tileH 高出现 $n_g366 处（应 2：图瓦 + 空瓦）"
fi
# 图片页判定前提：小/大图判定用可用高，与呈现同高（0.9.35 排查修复的同源口径）；让位数值随 L-4 对齐
# Web（顶 126 + 底 40 + safe）后本条同步改判——同源性不变、只换数值。
if census @f "$IPAGE" 'geo.size.height - 126' P; then
  ok "图片页判定用可用高（全屏 − 126 − 40 − safe）"
else
  bad "图片页判定高口径不在（边界图会走错分支被裁）"
fi
# 拖拽仲裁回潮哨（2026-11-26 真机「拖不了」定因）：按压引擎段内禁止再出现 require(toFail ——
# 该关系使长按等 pan 判失败、拾起永不触发；拾起锁滚动认禁 pan 识别器（2026-12-22 改判：
# 触点中翻 isScrollEnabled 取消在途触点、changed 断流，真机拖拽无反应）。取段来源随
INST=$(grep -v '^[[:space:]]*//' "$DRAG")
if census @q @e INST "$INST" 'require(toFail' P; then
  bad "拖拽仲裁回潮：引擎内出现 require(toFail（拾起永不触发）"
else
  ok "拖拽仲裁无 require(toFail 回潮"
fi
# 缺席判据用 A 期望单调用（2026-12-25 改判：negated P 形恒打印 census FAIL 噪声行，CI 假红；判据本体不变）。
if census @e INST "$INST" 'panGestureRecognizer' P '.isEnabled = false' P 'isScrollEnabled = false' A; then
  ok "拾起锁滚动在位（禁 pan、不翻滚动开关）"
else
  bad "拾起锁滚动缺失或回潮翻 isScrollEnabled（跟指断流/内容被 pan 带走）"
fi
# 卡拖跟手三锁（2026-12-22 真机：拾起/菜单正常、拖拽无反应）：行重挂保留会话、菜单遮罩跟手期不拦截。
if census @e INST "$INST" 'reregister-keep' P && census @f "$EMENUS" 'allowsHitTesting(' P 'editor.draggingId == nil' P; then
  ok "卡拖跟手：行重挂保留会话+遮罩不拦截"
else
  bad "卡拖跟手锁缺失（行重挂取消会话或遮罩拦截触点）"
fi
# 拾起呈现前提组（Web 规格：LIFT_INSET 4 等距框 +liftScaleFor 双轴公式）：LiftFrame
# 的外扩与缩放公式 (dim - 8) 必须同在。外扩量 0.9.52 起走Radius.liftInset 派生（原字面 padding(-4)）
# ，前提不变、断言随单源口径同步（fix_card_radius.md）。.swift），公式腿改指 $DRAG、判据不变。
# 改判（第五合流，任务34）：DragLift 令牌单点迁 MomentDragLift.swift、双轴公式收敛
# uniformScale 单因子（任务31 压扁根治）；公式腿改指 $DRAGLIFT + uniformScale 定义腿，
# 判据（(dim-8)/dim 缩放前提）不变。
if census @f "$TOKENS" 'struct LiftFrame' P 'top: -ins.top' P 'var insets: EdgeInsets?' P @f "$DRAGLIFT" '(dim - 8) / dim' P 'static func uniformScale' P; then
  ok "拾起框 + 双轴缩放公式前提组在位"
else
  bad "拾起框/双轴缩放前提缺失（LiftFrame insets 派生、(dim - 8) / dim 须同在）"
fi

echo "[8] 资源断言（图标/开屏：Assets.car 路线）"
AST="assets"
ISRC="icon-src"
if [ -f "$ISRC/moment.icon/icon.json" ] \
   && [ -f "$ISRC/Assets.xcassets/LaunchBackground.colorset/Contents.json" ] \
   && [ -f "$ISRC/Assets.xcassets/AppIcon.appiconset/any.png" ] \
   && [ -f "$ISRC/Assets.xcassets/AppIcon.appiconset/dark.png" ] \
   && [ -f "$ISRC/Assets.xcassets/AppIcon.appiconset/tintable.png" ] \
   && [ -f "$ISRC/gen_legacy_icon.py" ]; then
  ok "car 真源在位（moment.icon + colorset + legacy 中值母版三外观 + 生成脚本）"
else
  bad "car 真源缺失（moment.icon/colorset/appiconset 母版/gen_legacy_icon.py）"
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
# 散落 AppIcon*.png 入包 = 系统按普通 PNG 图标处理、不读 car（技能 package.md），必须零残留。
if ls "$APPB"/AppIcon*.png >/dev/null 2>&1; then
  bad "产物含散落 AppIcon*.png（会遮蔽 Assets.car）"
else
  ok "产物无散落 AppIcon*.png（car 不被遮蔽）"
fi
# car 内容（合并形态锁，2026-12-15 用户裁定「合并+iphone-only」，
# 账见 docs/reports/fix_ios_assets_car_slim_20261215.md）：accord
# 在位时 inspect 核对——facet AppIcon=Part245 图层栈、legacy
# Part220 三外观（any/dark/tintable）同 Identifier 并存、idiom
# 账只有 Idiom=1（Idiom=2 零残留）、LaunchBackground colorset、
# 体积上限 1100000B（实测 1062296；2026-12-19 线 AN 去色带
# 颗粒致 car 802040→1062296，观感优先于体积、账见
# fix_icon_banding_20261219.md；旧形态 5663560 必红）。负对
# 照：未 patch accord 吞 legacy → Part220=0 红；fallback 回潮
# → 体积与 Idiom=2 双红。
ACCORD_BIN="$HOME/ios-native/bin/accord"
if [ -x "$ACCORD_BIN" ] && [ -f "$APPB/Assets.car" ]; then
  INSPECT="$("$ACCORD_BIN" inspect "$APPB/Assets.car" 2>/dev/null)"
  CARBYTES=$(wc -c < "$APPB/Assets.car" | tr -d ' ')
  LEGACY220=$(printf '%s\n' "$INSPECT" | grep -c 'Part=220' || true)
  IDIOM2=$(printf '%s\n' "$INSPECT" | grep -c 'Idiom=2' || true)
  if census @e INSPECT "$INSPECT" 'facet "AppIcon": Element=85 Part=245' P \
     'UIAppearanceDark' P 'ISAppearanceTintable' P 'Idiom=2' A \
     && census @e INSPECT "$INSPECT" 'Color.*"LaunchBackground"' P \
     && [ "$LEGACY220" -eq 3 ] && [ "$IDIOM2" -eq 0 ] \
     && [ "$CARBYTES" -ge 900000 ] && [ "$CARBYTES" -le 1100000 ]; then
    ok "car 合并形态：facet Part245 图层栈 + legacy Part220×3 三外观并存 + iphone-only（Idiom=2 零残留）+ colorset，900000≤${CARBYTES}B≤1100000"
  else
    bad "car 合并形态漂移（bytes=$CARBYTES legacy220=$LEGACY220 idiom2=$IDIOM2；facet 须 Part245、legacy 三外观、iphone-only、900000..1100000B，未 patch accord 或 fallback 回潮）"
  fi
else
  # 2026-12-27 273 根治：inspect 不可跑不得静默跳过，
  # 否则未 patch accord 的空白图标包能绕过 [8]。
  bad "car 合并形态未验：accord 或 Assets.car 缺失（inspect 跳过即红，装 patched accord 后重跑）"
fi
# 图标源哈希锁（线 AN：量化撤销+去色带后母版/图层钉版，防
# 静默漂移；重生须走 deband_layers.py + gen_legacy_icon.py
# 双门后同步改钉）。负对照：量化版 dark.png 哈希必红。
ICONHASH=$(sha256sum \
  "$ISRC/Assets.xcassets/AppIcon.appiconset/any.png" \
  "$ISRC/Assets.xcassets/AppIcon.appiconset/dark.png" \
  "$ISRC/Assets.xcassets/AppIcon.appiconset/tintable.png" \
  "$ISRC/moment.icon/Assets/background-dark.png" \
  "$ISRC/moment.icon/Assets/background-light.png" 2>/dev/null | awk '{print $1}' | tr '\n' ' ')
if [ "$ICONHASH" = "b0439e6bc9c42db22d9ddec776454a998fa8a12d44ba49ca2dd35d0cd04f2d30 df25086d036ebd7a154fefce26e8154c8502c657e331c85e6267ed6da88b6fdc 43a65ae8417dee0c7403f470d85acc28aa3e45d270ab760f929e3ae77d445c34 2921d8ebcd0c506099b6213f656ae0d023a053143e5ff4460c83c4c05d9ed2d9 a4935cb2c411b925d24eaececfdaf4bca25790dc7b0a381f81da925b8e2ec9c2 " ] \
   && [ -f "$ISRC/icon_deband.py" ] && [ -f "$ISRC/deband_layers.py" ]; then
  ok "图标源哈希锁（去色带母版三外观+背景图层双钉版，deband 脚本在位）"
else
  bad "图标源哈希漂移（母版/图层被改或 deband 脚本缺失；重生走 deband_layers.py + gen_legacy_icon.py 双门后改钉）"
fi
# 状态栏声明口径（fix_statusbar_sampling 改判）：UIStatusBarStyle 保留 LightContent 只作开屏帧，
# 字色决定权已翻 UIViewControllerBasedStatusBar Appearance=true 交承载链采样决定（[53]）；旧
if census @f "$SH" 'CFBundleIconName' P 'UIColorName' P 'UIStatusBarStyleLightContent' P \
   'UIViewControllerBasedStatusBarAppearance</key><true/>' P \
   'UIViewControllerBasedStatusBarAppearance</key><false/>' A 'accord' P; then
  ok "Info.plist 图标/开屏/状态栏声明在构建脚本内（开屏帧 LightContent + VC 化已翻 true）"
else
  bad "构建脚本缺 CFBundleIconName/UIColorName/状态栏/accord 任一项（或 VC 化未翻、<false/> 回潮）"
fi
# 开屏解码面锁（AUD-E-01 升级，原 [8] 只验资源在位）：构建期以 python3 实解码两份矢量JSON，字段集与
# NativeSplashVectorResource的 Decodable 结构逐项对齐——background 与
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
# 开屏降级面源码锁（AUD-E-01）：load 体内陷阱退出（fatalError）零命中、降级 Diag 行在位；
# 渐变下标守卫（start/end 计数 + stops空回退）与单色 init 在位——解码失败走降级
SPL8=$(awk '/private static func load\(theme: String\)/,/private static func degraded/' MomentSplash.swift)
if census @e SPL8 "$SPL8" 'fatalError' =0 @f MomentSplash.swift 'SPLASH artwork decode failed theme=' P \
   'resource.start.count >= 2' P 'resource.end.count >= 2' P 'resource.stops.isEmpty' P \
   'init(solid color: Color)' P; then
  ok "开屏降级面（load 零陷阱 + Diag 行 + 渐变守卫/单色 init）"
else
  bad "开屏降级面漂移（陷阱回潮或守卫/降级件缺失）"
fi

echo "[9] 语言包完整性（原生 i18n I1–I3，立项 plan_native_i18n.md）"
LANGDIR=../../web/lang
# 五语键集合一致：真源自身的常驻门，任一包缺键即红（补键纪律：新键五语齐全才许引用）。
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
# 键数绝对数锁已退役（补丁债偿还批三改判，audit_patch_debt C-7）：旧式锁死 464
# 并以逐批人肉流水账注释维护期望（307 起累加至464，沿革全文见 git 历史）——
# 键集恒等才是合恒等（新增键五语齐全的集合差）、下条认领）、7c 豁免登记棘轮（实算集 == 登记集）。
# 负对照三组见 repay_patch_debt_3.md。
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
# 语言页接通：点选/跟随系统 apply 与 LANG 打点在位、旧硬编码行数组零残留、设置行 meta 不再写死。
# 段尾锚沿革：拆分 B3 后 ImagePageView 迁出MomentImagePage.swift，语言页后即 @main，
LV=$(awk '/^struct LanguageView/,/^@main/' "$SETALL")
if census @e LV "$LV" 'applyFollowSystem' P 'langStore.apply(code)' P @f "$LANGF" 'LANG applied' P \
   'LANG follow-system' P 'LANG init' P; then
  ok "语言页已接通 LangStore（点选切换 + LANG 打点）"
else
  bad "语言页未接通（apply/applyFollowSystem/LANG 打点缺）"
fi
if census @q @e LV "$LV" '使用中", true' P; then
  bad "语言页旧硬编码行数组残留"
else
  ok "语言页无旧硬编码行数组"
fi
# 负腿沿革：拆分 B11 后设置行随段迁出，负腿扩查 $SRC + $SETVIEWS 两文件（只查 $SRC
# 会在段内回潮时假绿）。
if census @q @a 2 "$SRC" "$SETALL" 'meta: "简体中文"' P; then
  bad "设置页语言行 meta 仍写死「简体中文」"
else
  ok "设置页语言行 meta 已随 store 解析"
fi
if census @f "$SH" 'web/lang' P 'lang packs injected' P; then
  ok "构建脚本含语言包拷入段（Web 源 → .app/lang）"
else
  bad "构建脚本缺语言包拷入段"
fi
# I3：Fmt 日期词去硬编码 + 首页范围 CJK 残留白名单。白名单逐条列清（仅此一条，不得为过断言增补）：
#  W1 "场景·首页"（ListView 1 处）：启动守卫的场景
#     哨兵标识，写入 UserDefaults 与既有值跨版本对
#     判定，属 Diag/状态载荷——立项 §3「Diag 不本地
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
# 改判（2026-12-08 FailToast 整替徽章）：CJK 残留扫描段改指 FailToastOverlay 段（文案由投递点
# Lang.t("failtoast.*") 供给、呈现层零硬编码），langStore 观察判据不变。
a, b = block(r'^struct FailToastOverlay',
             r'^final class DiagLog', dlines)
bad += [("FailToast", ln, s) for ln, s in lits(a, b, dlines)]
if 'langStore: LangStore' not in "\n".join(dlines[a:b]):
    bad.append(("FailToast", 0, "no langStore"))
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
# i18n 收尾批（T-1..T-4）：图片页回退/失败文案换键、ImagePageView 观察接线、followSystem 的locale
# 变更重解析锚。
# T-1 基数改判（fix_image_tap_regression 沿革）：
if census @f "$EMODELALL" 'Lang\.t("imgpage\.untitled")' =1 '?? "图片"' A @f "$SRC" '?? "图片"' A; then
  ok "T-1 图片页回退文案单点引 imgpage.untitled（?? \"图片\" 零残留）"
else
  bad "T-1 图片页回退文案未全换键（imgpage.untitled 引用须恰 1 处（路由单点）、?? \"图片\" 须归零）"
fi
# T-2 沿革：拆分 B3 后 ImagePageView 迁MomentImagePage.swift——引键腿改指$IPAGE，
# 硬编码零残留腿扩至两文件同查（锁内容不变：失败文案恒走语言键）。
if census @f "$SRC" 'Text("图片加载失败")' AF @f "$IPAGE" 'Text("图片加载失败")' AF 'Lang\.t("imgpage\.load_failed")' P; then
  ok "T-2 图片加载失败已引 imgpage.load_failed（硬编码零残留）"
else
  bad "T-2 imgpage.load_failed 引用缺失"
fi
IPVSEG=$(awk '/^struct ImagePageView/,/^@main/' "$IPAGE")
if census @e IPVSEG "$IPVSEG" '@EnvironmentObject private var langStore: LangStore' P; then
  ok "T-3 ImagePageView 已声明 langStore 观察（切语言即时刷新）"
else
  bad "T-3 ImagePageView 缺 langStore 观察声明"
fi
# 沿革：拆分 B5 后 LangStore + Lang 迁MomentLang.swift，LANGSEG 取段改指$LANGF（段内容不变）。
LANGSEG=$(awk '/^final class LangStore/,/^enum Lang/' "$LANGF")
if census @e LANGSEG "$LANGSEG" 'currentLocaleDidChangeNotification' P 'self.followSystem' P; then
  ok "T-4 LangStore 已监听 locale 变更（仅 followSystem 重解析）"
else
  bad "T-4 LangStore locale 变更监听缺失"
fi
# i18n 深检（2026-11-27 移植批，与 Web verify_rustweb.sh 第 7 节共源）：占位符跨包齐平（7a）+
# 僵尸键反向扫描（7b）两道硬门禁 + 疑似漏译警告（7c，不判红）。实现单源在scripts/i18n_deep_check.py
# ，两脚本共读、禁止在行）按 fail-closed 判红。CI 单跑（波次2）：MOMENT_I18N_DEEP_DONE=1
# 时深检已由同 CI 的verify_rustweb §7 执行，本组只登记结论不重复跑（省 ~28s/CI）；
if [ "${MOMENT_I18N_DEEP_DONE:-}" = 1 ]; then
  DEEPOUT="✓ 占位符跨包一致（CI 单跑）
✓ 僵尸键扫描零僵尸（CI 单跑）"
else
  DEEPOUT=$(python3 ../../../../scripts/i18n_deep_check.py \
    "$PWD/../../web" "$PWD/../../../.." 2>&1)
fi
DEEPCODE=$?
echo "$DEEPOUT" | sed 's/^/  /'
if census @e DEEPOUT "$DEEPOUT" '^✓ 占位符跨包一致' P; then
  ok "占位符跨包一致（i18n 深检 7a，与 Web 共源）"
elif census @q @e DEEPOUT "$DEEPOUT" '^✗ 占位符不一致' P; then
  bad "占位符跨包不一致（见上 ✗ 行，i18n 深检 7a）"
else
  bad "i18n 深检 7a 未得出结论（脚本异常，退出码 $DEEPCODE）"
fi
if census @e DEEPOUT "$DEEPOUT" '^✓ 僵尸键扫描' P; then
  ok "僵尸键扫描零僵尸（i18n 深检 7b，与 Web 共源）"
elif census @q @e DEEPOUT "$DEEPOUT" '^✗ 僵尸键：' P; then
  bad "存在僵尸键（见上 ✗ 行，删键或补引用；i18n 深检 7b）"
else
  bad "i18n 深检 7b 未得出结论（脚本异常，退出码 $DEEPCODE）"
fi
# I5：7c 豁免登记棘轮——与 zh-CN 同值且含汉字的键须逐键定性登记于 scripts/i18n_7c_exemptions.txt（繁
# 简同形 / 日汉同形词两类，真漏译为零，定性表见 impl_i18n_i4i5.md）；实算集与登记集恒等，新增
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
# I4：斜杠表换键锁——26 项（2026-12-09 表格补项） titleLangKey/subLangKey存键 + 计算属性解析面在位（与 Web 存键同构）。
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指
# $EMODEL（锁内容不变）。计数沿革：24 → 25（2026-12-04 hashtag 恢复，restore_hashtag_20261204；
# 新项专锁见 [224] HT224）。C1 规格单源改判（2026-12-07）：26 项文案键本体迁解析面（判据意图不变：
# 存键不存文、随语言重演算）。
# 硬编清理 A 路：斜杠键期望认规格表行数派生（每行须同带 title/sub
# 两键，增项只改表、两键计数随行数恒等，不锁项数绝对值）。
CORESPEC=../../../crates/core/src/slash_spec.rs
ha_i4=$(cntA 'SlashSpec { act:' "$CORESPEC")
# 副标题撤行改判（2026-12-27）：复述标题的 11 项 sub_key 置空撤行，
# 非空副标题键 + 空键恒等于规格行数，解析面空键回空串不查 Lang。
ha_i4sub=$(cntA 'sub_key: "slash\.' "$CORESPEC")
ha_i4empty=$(cntA 'sub_key: ""' "$CORESPEC")
if census @f "$EMODELALL" 'let json = slashSpecsJson()' P 'titleLangKey: r.titleKey' P \
   'var title: String { Lang.t(titleLangKey) }' P 'var sub: String { subLangKey.isEmpty ? "" : Lang.t(subLangKey) }' P @f "$CORESPEC" \
   'title_key: "slash\.' "=$ha_i4" 'sub_key: "slash\.' "=$ha_i4sub" \
   && [ $((ha_i4sub + ha_i4empty)) -eq "$ha_i4" ] && [ "$ha_i4" -gt 1 ]; then
  ok "I4 斜杠表 26 项规格单源派生（core 存键 + FFI 派生 + Lang.t 解析面）"
else
  bad "I4 斜杠表规格派生不全（core 26 组键 + FFI 派生接线 + 解析面须齐备）"
fi
# AUD-C-04：EditorView 头部须有 LangStore 观察声明（编辑器整树含斜杠面板随语言重演算）。取段沿革：
# 拆分 B13 后 EditorView 迁$EVIEW，行号取段改指新文件（相对差口径不变）。
EVSTART=$(grep -n '^struct EditorView' "$EVIEWALL" | cut -d: -f1)
EVLANG=$(awk -v s="$EVSTART" 'NR>=s && /@EnvironmentObject private var langStore: LangStore/{print NR; exit}' "$EVIEWALL")
if [ -n "$EVLANG" ] && [ $((EVLANG - EVSTART)) -lt 60 ]; then
  ok "AUD-C-04 EditorView 已声明 langStore 观察（头部 60 行内）"
else
  bad "AUD-C-04 EditorView 缺 langStore 观察声明"
fi
# I4/I5 扫尾零残留：本批换键的旧硬编码原文逐条归零（任一回潮即红）。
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
if census @q @f TitleTextField.swift 'string: "无标题"' PF; then
  echo "  sweep residual: TitleTextField string: \"无标题\""
  sweep=1
fi
if [ "$sweep" = 0 ]; then
  ok "I4/I5 扫尾旧硬编码原文零残留（12 锚）"
else
  bad "I4/I5 扫尾有旧原文残留（见上 sweep residual 行）"
fi
# I5：CJK 全量门转正（AUD-C-05）——全 App *.swift 的CJK 字符串字面量逐个归类：未归类即红。
# 归类规则（与立项 §3 口径一致，逐类登记、不得为过断言增补）：
# 文件级豁免：桥自检夹具/场景（证据面）、启动步名、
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
               "MomentBridgeScenariosTools.swift",
               # 尾批 F 道再拆沿革：桥 UITest/Scenarios
               # 族迁出 12 件同为自检夹具字面量面，
               # 豁免随迁。
               "MomentBridgeScenariosRestore.swift",
               "MomentBridgeScenariosLang.swift",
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
               "MomentBridgeUITestMdDualState.swift",
               # 普查增补沿革（audit_md_menu_
               # census_20261205）：MD 双态逐
               # 项循环景分册同为自检夹具字面
               # 量面，豁免随立（口径不变：夹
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
               "MomentBridgeExportProbe.swift",
               "MomentBridgeExportProbeFixture.swift",
               "MomentBridgeExportProbePdf.swift",
               # 0.9.114 合流再拆沿革：背景覆盖面
               # 判读段迁 MomentBridgeExportProbeBg
               # .swift（同性质片段期望串），豁免随迁。
               # 像素判读入册沿革（2026-12-05，
               "MomentBridgeExportProbeBg.swift",
               "MomentBridgeExportProbePixel.swift",
               # SZ216 拆分（线 CS-①b 合并对账）：带扫描与待办分组量测迁 MomentBridgeExportProbeBand.swift，同性质豁免随迁
               "MomentBridgeExportProbeBand.swift",
               "MomentSimScenes.swift",
               "MomentSimAuditMd.swift",
               "MomentSimAuditPlain.swift",
               # 线AD SZ216 拆分（2026-12-19）：落定信号段迁 MomentSimSettle 同性质豁免随迁
               "MomentSimSettle.swift",
               "MomentSimNext.swift",
               # SZ216 拆分（2026-12-19 合流）：已有笔记混排景分册自 MomentSimNext 迁出，sim 夹具字面量面同性质豁免随迁
               "MomentSimExistingBlock.swift",
               "MomentSimCaretEnter.swift",
               # 线BM SZ216 拆分（2026-12-20）：caret-anchor 景分册自 MomentSimCaretEnter 迁出，sim 夹具字面量面同性质豁免随迁
               "MomentSimCaretAnchor.swift",
               # SZ216 拆分（合流 1.3.7/187）：kb 避让景/真斜杠景分册同性质豁免随迁
               "MomentSimKbAvoid.swift",
               "MomentSimKbSlashInsert.swift",
               "MomentSimSlashSeq.swift",
               "MomentSimMixHeadBold.swift",
               # 线 G 景分册（2026-12-15）：sim 夹具字面量面同性质豁免随立
               "MomentSimCaretJump.swift",
               "MomentSimBgColorHold.swift",
               "MomentSimCalloutParity.swift",
               # 线 D 白角判别景（2026-12-16）：sim 夹具字面量面（几何排查夹具正文）同性质豁免随立；SZ216 拆分 Dump 分册同性质随迁（2026-12-17 合流）
               "MomentSimKbCornerScenes.swift",
               "MomentSimKbCornerDump.swift",
               "MomentSimSearchRotate.swift",
               # 自验批景（2026-12-17）：sim 夹具字面量面同性质豁免随立
               "MomentSimSelfVerify.swift",
               # 线Y桥景分册（2026-12-18 SZ216 拆分）：sim 夹具字面量面同性质豁免随迁
               "MomentSimBridgeScenes.swift",
               # 线X路A景分册（2026-12-17）：sim 夹具字面量面同性质豁免随立
               "MomentSimLineXA.swift",
               # 线X路C1景分册（2026-12-17）：sim 夹具字面量面同性质豁免随立
               "MomentSimLineXC1.swift",
               # 线X路C2景分册（2026-12-17）：sim 夹具字面量面同性质豁免随立
               "MomentSimLineXC2.swift",
               # 线X路B景分册（2026-12-17）：sim 夹具字面量面同性质豁免随立
               "MomentSimLineXB.swift",
               # 线W景分册（2026-12-18）：文末空段避让景自 MomentSimKbAvoid 拆出、看门狗前台感知景新立，sim 夹具字面量面同性质豁免随迁随立
               "MomentSimKbEmptyTail.swift",
               # 线 N 全选全篇景（2026-12-22）：混合
               # 块夹具标记字面同性质豁免随立
               "MomentSimUndoBlocks.swift",
               # compose-real真键组字景（2026-12-28）：sim夹具字面量面同性质豁免随立（线N补登记）
               "MomentSimComposeReal.swift",
               "MomentSimWatchdog.swift",
               # 308 B 件整替全型景夹具同性质豁免随立
               "MomentSimMdFull.swift"}
FUNC_SPANS = {"envHeaderText", "buildExportFile",
              "mdBlock", "htmlBlock",
              "applyInlineSlash", "applyLink",
              "demoSeedMemos",
              # 块混搭种子篇（2026-12-09 demo_mix）：
              # mixSeedMemo 与 demoSeedMemos 同为种子
              # 数据字面量面，整函数归类；同行混排篇
              # （2026-12-11 demo_studio）同口径。
              "mixSeedMemo", "studioSeedMemo",
              # Spotlight 景判读（线 CJ/CK）：
              # sceneProbe 为 MOMENT_SIM_SCREENSHOTS
              # 门控的证据面夹具函数（对照组条目+
              # 读回对账字面），非界面文案，整函数
              # 归类。
              "sceneProbe",
              # 天气插件 units 选项值（摄氏/华氏
              # manifest 声明值比对，非界面文案）
              "pluginConfig"}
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
        lg = decl_string_span(
            text, "legacyGuideSeedJson")
        if lg: fspans.append(
            ("legacyGuideSeedJson", lg))
        # 种子刷新 v2 沿革（2026-12-09，4d3d1781）：
        # 上一版指南参照常量 prevGuideSeedJson 与
        # legacyGuideSeedJson 同类（刷新判据参照系、
        # 只读永不播种的种子数据字面量），同归类。
        pg = decl_string_span(
            text, "prevGuideSeedJson")
        if pg: fspans.append(
            ("prevGuideSeedJson", pg))
    # feat_diag_coverage_census 沿革：诊断覆盖
    # 清单（MomentDiagCoverage.swift）的
    # DiagCoverage.entries 声明段是数据声明面
    # （记行锚字面量含 CJK 前缀族，如软删/定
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
        if p.name in ("MomentMediaDecode.swift",
                      "MomentImageLoader.swift") \
                and 'failNote:' in lines[ln - 1]: continue
        # 拆分 B9 沿革：平台名「哔哩哔哩」随
        # CardBlockView 迁 MomentBlockViews
        # .swift，PLATFORM_NAMES 豁免随迁
        # （口径不变：同集合、同一值；余豁
        if p.name in ("MomentBlockViews.swift",
                      "MomentCardBlockView.swift") \
                and val in PLATFORM_NAMES: continue
        # 导出整链重写沿革（2026-12-03）：平台
        # 名「哔哩哔哩」在导出链接卡判定点新立
        # 消费（编辑页卡面同规），PLATFORM_
        # NAMES 豁免随值迁 MomentExportBlocks
        if p.name == "MomentExportBlocks.swift" \
                and val in PLATFORM_NAMES: continue
        # PDF 阶段二沿革（2026-12-07）：平台名
        # 随链接卡自绘判定迁 DrawMedia 分册，
        # PLATFORM_NAMES 豁免随迁（同值同集）。
        if p.name == "MomentExportPdfDrawMedia.swift" \
                and val in PLATFORM_NAMES: continue
        # 导出整链重写沿革（2026-12-03）：MD 图
        # 片占位四值（Web md_image 同字面口径：
        # [图片：名]/[图片]/URL 形前缀片段）为
        # 内容结构字面、非界面文案（界面文案走
        if p.name == "MomentExportMarkdown.swift" \
                and (val.startswith("[图片")
                     or val.startswith("![图片]")): continue
        # 拆分 B12 沿革：文件名限定豁免中
        # timing 赋值（Library 备份元数据读
        # 数）与「此刻备份_」导出文件名前缀
        # 随数据层段迁 MomentLibrary.swift，
        # 两豁免随迁（口径不变：同窗口判据、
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
        # 随迁（口径不变：同窗口判据、同前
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
        # 键）随旧 ExpandCountCore 立于（Phase 3 已迁 core，豁免留作历史面）
        if p.name == "MomentHomeRows.swift" \
                and val in {"萬", "億", "兆",
                            "万", "亿"}: continue
        # 拆分 B14 沿革：SlashCmds 的 kw 过滤
        # 全集（24 条命令关键词行）与图文卡占
        # 位模板两值（PH_TEMPLATES）随编辑器
        # 模型层段迁 MomentEditorModel.swift，
        if p.name in ("MomentEditorModel.swift",
                      "MomentEditorModelSlashCmds.swift"):
            if val in PH_TEMPLATES: continue
            if 'kw: "' in lines[ln - 1]: continue
        # QQ元信息根治（2026-12-30）：Worker通用
        # 占位标题「QQ音乐分享」为平台判别值、
        # 非界面文案，ModelCards判error消费点豁免。
        # 汇合登记（2026-12-30）：平台注册表单源
        # CardPlatform（BlockKind）占位/来源名、
        # CardStyleCore 样式预览样本来源/标题、
        # PDF 副题去重表同为平台判别/样本数据值，
        # 非界面文案，同集豁免随消费面扩登记。
        if p.name in ("MomentEditorModelCards.swift",
                      "MomentCardBlockView.swift",
                      "MomentBlockKind.swift",
                      "MomentCardStyleCore.swift",
                      "MomentExportPdfDrawMedia.swift") \
                and val in {"QQ音乐分享", "小红书",
                            "未命名页面", "抖音视频",
                            "Bilibili视频", "微信公众号",
                            "rednote (小红书)", "QQ音乐",
                            "抖音", "微博", "网易云音乐",
                            "哔哩哔哩", "B站视频 BV",
                            "微信公众号文章",
                            "微信文章 (需验证)", "微博正文",
                            "哈利波特三版对比，插画版"}: continue
        if p.name == "MomentRescue.swift" \
                and "锚步" in val: continue
        # appex 不读语言包：图库 displayName/
        # description 与型名定格中文（2027-01-02
        # 全型进图库，各型逐型对应登记）。
        if p.name in ("MomentHomeWidgets.swift",
                      "MomentLiveOpsAttributes.swift") \
                and val in {"最近笔记", "置顶笔记",
                            "今日待办", "天气",
                            "显示最近编辑的笔记",
                            "显示置顶的笔记",
                            "显示未完成的待办",
                            "显示当前天气"}: continue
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
# 产物含五包且与 Web 源 md5 一致（单一真源对账；APPB 沿 [8] 的 build/Moment.app）。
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
# G 分组序（扩展融合改判 2026-12-27）：通用→扩展→数据→权限→其他，
# 定义序认组函数、展示序由 [348] 锁 body 组装（原 [344] 撞号顺延）。
# 线N改判：四卡序认settingsRows声明表段键序（骨架分期四整替段函数，乱序/缺段即红）
ln_app=$(grep -n 'key: "visual", page: .root' MomentTextSize.swift | head -1 | cut -d: -f1)
ln_ext=$(grep -n 'key: "extensions", page: .root' MomentTextSize.swift | head -1 | cut -d: -f1)
ln_dat=$(grep -n 'key: "data", page: .root' MomentTextSize.swift | head -1 | cut -d: -f1)
ln_oth=$(grep -n 'key: "other", page: .root' MomentTextSize.swift | head -1 | cut -d: -f1)
if [ -n "$ln_app" ] && [ -n "$ln_ext" ] \
   && [ -n "$ln_dat" ] && [ -n "$ln_oth" ] \
   && [ "$ln_app" -lt "$ln_ext" ] \
   && [ "$ln_ext" -lt "$ln_dat" ] \
   && [ "$ln_dat" -lt "$ln_oth" ]; then
  ok "G 设置四卡序 视觉<扩展<数据<其他（2026-12-27重构改判）"
else
  bad "G 设置四卡序不对：视觉=$ln_app 扩展=$ln_ext 数据=$ln_dat 其他=$ln_oth"
fi
SV=$(awk '/^struct SettingsView/,/^struct BackupView/' "$SETALL")
# S1 卡距（2026-12-27 改判）：无组头，
# 四卡统一 top 12、分组键零消费。
# 线N改判：四卡共用rootCard单点top12（声明表迭代，删单点即红）
if census @e SV "$SV" 'glassCard(radius: Radius.panel)' P 'padding(.top, 12)' P 'rootCard($0)' P '"settings.data"' AF; then
  ok "S1 四卡卡距 top12/无组头"
else
  bad "S1 四卡卡距缺失"
fi
# SR-1 根页组头键集为空（2026-12-27：
# 标题标签只用于二级子页）
sr_hdrs=$(echo "$SV" | grep -A1 'SectionHeader(' \
  | grep -o 'Lang\.t("[^"]*")' \
  | sed -e 's/Lang\.t("//' -e 's/")$//' | tr '\n' ' ')
if [ -z "$sr_hdrs" ]; then
  ok "SR-1 设置根页无组头键"
else
  bad "SR-1 设置组头键序漂移：[$sr_hdrs]"
fi
sv_ln() { echo "$SV" | grep -n "$1" | tail -1 | cut -d: -f1; }
sv_cnt() { echo "$SV" | grep -c "$1"; }
# 线N改判：行归属认声明表行序（语言行在visual段内、指南在other段、天气不在根表）
p_app=$(grep -n 'titleKey: "settings.visual"' MomentTextSize.swift | head -1 | cut -d: -f1)
p_lang=$(grep -n 'titleKey: "settings.language"' MomentTextSize.swift | head -1 | cut -d: -f1)
p_wea=$(sv_ln '"settings.weather"') # 分组差项批：天气归扩展，设置行零残留
p_grow=$(grep -n 'titleKey: "guide.title"' MomentTextSize.swift | head -1 | cut -d: -f1)
if [ -n "$p_app" ] && [ -n "$p_lang" ] \
   && [ -z "$p_wea" ] && [ -n "$p_grow" ] \
   && [ "$p_app" -lt "$p_lang" ] \
   && [ "$(grep -c 'key: "language", kind: .nav' MomentTextSize.swift)" = 1 ] \
   && [ "$p_lang" -lt "$p_grow" ]; then
  ok "SR-2 行归属：语言∈视觉卡 / 天气归扩展不在设置 / 指南∈其他卡"
else
  bad "SR-2 行归属漂移：视觉=$p_app 语言=$p_lang 天气=$p_wea 指南=$p_grow"
fi
if python3 - "$SETALL" "$UITESTALL" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
uit = open(sys.argv[2], encoding="utf-8").read()
# 线N改判：sections串认声明表派生（map key joined），uitest前缀期望不变
ok = ('SettingsSkeleton.sections(page: .root).map' in src
      and 'joined(separator: ",")' in src
      and '"visual,extensions,"' in uit
      and "appearance,data,tips,about" not in src
      and "appearance,data,tips,about" not in uit)
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SR-3 自检 sections 四卡串在位"
else
  bad "SR-3 自检 sections 串未改判或旧串残留"
fi
# SR-4 指南命名值锁（用户 2026-11-28 续定；2026-12-30
# 孤儿手势预览页退役并指南）：行键 guide.title 五语
# 逐值锁，退役键 gestures.title/shortcuts.line 五语
# 零残留（快捷键说明并入 guide.s7_web_body）。
if python3 - "$LANGDIR" <<'PYEOF'
import json, pathlib, sys
exp = {
    "guide.title": {
        "zh-CN": "使用指南", "zh-TW": "使用指南",
        "en-US": "User Guide",
        "ja-JP": "使い方ガイド",
        "ko-KR": "사용 가이드"},
}
retired = ("gestures.title", "shortcuts.line")
d = pathlib.Path(sys.argv[1])
ok = True
for key, per in exp.items():
    for code, want in per.items():
        pack = json.loads((d / f"{code}.json").read_text(encoding="utf-8"))
        if pack.get(key) != want:
            ok = False
        if any(k in pack for k in retired):
            ok = False
sys.exit(0 if ok else 1)
PYEOF
then
  ok "SR-4 指南命名值锁：guide.title 五语逐值 + 退役键零残留"
else
  bad "SR-4 指南命名值漂移或退役键回潮"
fi
# SR-5 设置四卡锁（2026-12-27 12条重构改判，血统：五组→四卡；
# 视觉[界面视觉/语言]→扩展[扩展/应用权限]→数据→其他[指南/版本号/联系]）
if python3 - "$LANGDIR" "$SH" <<'PYEOF'
import json, pathlib, sys
root = pathlib.Path("MomentSettings.swift").read_text(encoding="utf-8")
adv = pathlib.Path("MomentSettingsAdvanced.swift").read_text(encoding="utf-8")
ok = True
vi = root.find("struct SettingsView")
seg = root[vi:] if vi >= 0 else ""
for lit, want in (
    ('"settings.diag")', 0),
    ('SetRow(title: Lang.t("settings.advanced")', 0),
    ('"openAdvanced"', 0),
    ('"settings.advanced"', 0),
):
    if seg.count(lit) != want:
        ok = False
# 线N改判：四卡序与行归属认声明表（MomentTextSize骨架表）
decl = pathlib.Path("MomentTextSize.swift").read_text(encoding="utf-8")
order = ['key: "visual", page: .root',
         'key: "extensions", page: .root',
         'key: "data", page: .root',
         'key: "other", page: .root']
pos = [decl.find(x) for x in order]
if any(x < 0 for x in pos) or pos != sorted(pos):
    ok = False
if '"settings.weather"' in seg:
    ok = False
gen = decl[decl.find(order[0]):decl.find(order[1])]
if not (0 <= gen.find('"settings.visual"')
        < gen.find('"settings.language"')):
    ok = False
if "generalSection" in seg or \
        "permissionsSection" in seg:
    ok = False
if "struct AdvancedView" in adv:
    ok = False
if "DiagView(library:" not in adv:
    ok = False
if '"openDiag"' not in seg:
    ok = False
exp = {"zh-CN": "界面视觉", "zh-TW": "介面視覺",
       "en-US": "Display", "ja-JP": "表示",
       "ko-KR": "화면 표시"}
d = pathlib.Path(sys.argv[1])
for code, want in exp.items():
    pack = json.loads((d / f"{code}.json").read_text(encoding="utf-8"))
    if pack.get("settings.visual") != want:
        ok = False
# 构建接线（PD73 纪律：计数判定在本普查内
# 行计点、不以 shell 精确计数形态落锁）：
# 新文件全遍登记 207 行（2026-12-09 合流三新
# 文件 NavSwipeBack/Handoff/InlineHighlight 入册
# 各增一遍，201→204；第五合流 DragLift primary
# 补登 + SZ216 拆 RunPaste/WidthCappedLayout 各
# 增一遍，204→207）+ .o 行恰 2（自有
# 遍产出 + 主链接行）+ primary 在位。
# 123.md §二。其后 SZ216 拆分 MomentEditor-
sh_lines = pathlib.Path(sys.argv[2]).read_text(
    encoding="utf-8").splitlines()
# 硬编清理 A 路：提及遍数认锚文件恒等（与 B16-1b 构建名单普查同锚，
# 文件集增减时两面同增，不锁遍数绝对值）。
if sum(1 for ln in sh_lines
       if "MomentSettingsAdvanced.swift" in ln) != sum(
        1 for ln in sh_lines if "MomentApp.swift" in ln):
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
  ok "SR-5 设置四卡：视觉/扩展/数据/其他、诊断不在设置、旧高级路由零残留/五语视觉值锁/构建接线"
else
  bad "SR-5 设置四卡结构漂移"
fi
# S8 组头 uppercase 接线（SectionHeader 块内）。
SHDR=$(awk '/^struct SectionHeader/,/^struct SetRow/' "$SETALL")
if census @e SHDR "$SHDR" 'textCase(.uppercase)' P; then
  ok "S8 组头 uppercase 在位"
else
  bad "S8 组头缺 textCase(.uppercase)"
fi
# S3/S6 设置族一致性（2026-12-26）：备份专用
# BackupSectionTitle/BackupRow 退役，组头/行认
# SectionHeader/SetRow 单源；负对照=专用组件回潮。
if census @f "$SETALL" 'struct BackupSectionTitle' A 'struct BackupRow' A \
   'struct SectionHeader' P 'struct SetRow' P; then
  ok "S3/S6 备份行认 SectionHeader/SetRow 单源"
else
  bad "S3/S6 备份专用组件回潮或单源缺失"
fi
# S4/S5：备份 toast 全宽条（overlayCard panel、旧
# 999 胶囊零残留）、hero radius panelHero、成功色令牌。
BV=$(awk '/^struct BackupView/,/^struct UserGuideView/' "$SETALL")
if census @e BV "$BV" 'overlayCard(radius: Radius.panel)' P 'glassCard(radius: 999)' A \
   'glassCard(radius: Radius.panelHero)' P; then
  ok "S4/S5 备份 toast 全宽条 + hero radius 30"
else
  bad "S4/S5 备份 toast/hero 形态不对"
fi
# P-04 常驻数据风险提示（272 批定版入状态卡弱警示副行，常态认本机口径句、
# stale/从未备份认统一告警句）。判据：BackupView 段内键引用在位 +
if census @e BV "$BV" '"backup.data_risk_note_app"' PF \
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
# （沿革：拆分 B7 后 T.success 定义随令牌族迁 MomentTokens.swift，该腿改指 $TOKENS。）
if census @f "$TOKENS" 'dyn(0x34C759, 0x34C759)' P; then
  ok "S4 成功色令牌 T.success = #34C759"
else
  bad "S4 成功色令牌 T.success 缺失"
fi
# S2/S7 诊断：当天日志组头 topPad 32、日志视窗页终端卡底距 40+safe。（取段沿革：拆分 B4改指
# $DIAGVIEW。）
DV=$(awk '/^struct DiagView/,/^struct DiagLogPage/' "$DIAGVIEW")
if census @e DV "$DV" 'topPad: 32' P; then
  ok "S2 诊断当天日志组头 topPad 32"
else
  bad "S2 诊断当天日志组头 topPad 不对"
fi
# S7 沿革（拆分 B3 普查发现）：本式在基线全仓恒唯一命中、且命中点恒在 ImagePage段内（日志页本体式由
# DL59/LOGSEG 段锁另行锁定）——拆分后改指 $IPAGE 保其
if census @f "$IPAGE" '40 + geo.safeAreaInsets.bottom' P; then
  ok "S7 日志页终端卡底距 40+safe 在位"
else
  bad "S7 日志页终端卡底距口径缺失"
fi
# M8：设置族分隔线 borderSoft 化——旧glassBorder.opacity(0.5) 全文件零残留。
# B11：设置段迁出后零残留腿扩查 $SRC +$SETVIEWS 两文件（只查 $SRC 会假绿）。
if census @q @a 2 "$SRC" "$SETALL" 'glassBorder.opacity(0.5)' P; then
  bad "M8 旧分隔线色 glassBorder.opacity(0.5) 残留"
else
  ok "M8 分隔线已全换 T.borderSoft"
fi
# H1 分组日期边界 ≤7/≤30。
if census @f "$HOMEALL" 'if days <= 7 { return "week" }' P 'if days <= 30 { return "month" }' P; then
  ok "H1 分组边界 ≤7/≤30"
else
  bad "H1 分组边界口径缺失"
fi
# H2 折叠态整卡点按优先走展开提示。
if census @f "$HOMEALL" 'if let hint = expandHint' P; then
  ok "H2 折叠卡整卡点按展开在位"
else
  bad "H2 折叠卡整卡点按语义缺失"
fi
# H3 网格/窄屏空状态三态：搜索态键两处在位（gridEmpty 与 emptyRow 各一）。
# 硬编清理 A 路：下限认双形态文件集派生（网格/网格空态逐面在位）。
ha_h3=$(partA gef - 'empty.search_title' MomentHomeGrid.swift MomentHomeGridEmpty.swift)
if census @f "$HOMEALL" 'empty.search_title' ">=$ha_h3" 'empty.clear_search' ">=$ha_h3" && [ "$ha_h3" -gt 1 ]; then
  ok "H3 搜索零结果态两处在位（网格+窄屏）"
else
  bad "H3 搜索零结果态不全"
fi
# H5 置顶刷新 updatedAt 的机制在位：togglePin 经persist 落盘，persist 无条件刷新 updatedAt。沿革：
# 拆分 B12 后 togglePin 与 persist 随Library 迁 MomentLibrary.swift，取段与在位
TP=$(awk '/func togglePin/,/^    }$/' "$LIBALL")
if census @e TP "$TP" 'persist(it)' P @f "$LIBALL" 'it.updatedAt = Clock.isoNow()' P; then
  ok "H5 置顶经 persist 刷新 updatedAt"
else
  bad "H5 置顶刷新 updatedAt 机制缺失"
fi
# 追加·小差 6：分组遇见序（byBucket 扫描成序、旧固定序辅助量零残留）。
if census @f "$HOMEALL" 'if byBucket\[b\] == nil { names.append(b) }' P @f "$SRC" 'bucketNewest' A; then
  ok "小差6 分组遇见序在位、旧序辅助量零残留"
else
  bad "小差6 分组序实现不对"
fi
# 追加·小差 9 改判（2026-12-22 用户裁定 iOS 网格对齐 Web 不折叠）：
# 方卡折叠药丸整套退役（squareFoldRow/squareFoldPill 零残留），
# 网格子列全显 ForEach(memos)；列表折叠药丸在 memoRow 不在此面。
if census @f "$SRC" 'squareFoldRow' A @f "$HOMEALL" 'squareFoldPill' A 'ForEach(memos)' P; then
  ok "小差9 网格不折叠（方卡药丸退役零残留、子列全显）"
else
  bad "小差9 网格折叠残留或子列未全显"
fi
# 追加·微差 11/12：标题上限 flex 推导式在位。2026-12-04 改判（align_card_face_text_image，
# 用户令以图片卡为准对齐）：原推导（文本卡上限mainW * 0.6）退役、两卡统一 = mainW——
# 本格改锁20261204，0.9.110 装机运行时实测推翻「上限上限、随内容漂移）：
# 布局决定收口纯核心HomeTitleRowMath 定额分配，titleCap 软上限
if census @f "$HOMEALL" 'HomeTitleRowMath.layout(' P 'mainW \* 0.6' A 'let titleCap = mainW' A; then
  ok "微差11/12 标题行布局定额单点在位（2026-12-04 运行时复核改判）"
else
  bad "微差11/12 标题行布局推导缺失"
fi
# 追加·小差 7/10（Phase 3 A2/A7 改判，合流并 census 机制）：摘要 strip 规则单源迁
# core preview、判图核迁 core att_is_image，原生经 FFI 消费，移植/副本零残留。
if census @f "$HOMEALL" 'stripMarkdownPreview(' PF 'static func stripMarkdown' A \
   'static func stripTagTokens' A; then
  ok "小差7 摘要 strip 规则链 core 单源在位"
else
  bad "小差7 摘要 strip 规则链缺失/移植回潮"
fi
if census @f "$HOMEALL" 'attIsImage(' PF 'attNameIsImage' A 'manifestNames' P; then
  ok "小差10 附件清单判图 core 单源在位"
else
  bad "小差10 附件清单判图缺失/副本回潮"
fi
# 追加·微差 16：多篇待删集（单槽旧字段零残留、标记读面在位）。沿革：拆分 B12 后待删集随 Library
# 迁MomentLibrary.swift，两在位腿改指 $LIBRARY、
if census @f "$LIBALL" 'pendingDeletions' P 'var deletedAtMs' P 'private var deletionWork:' A @f "$SRC" \
   'private var deletionWork:' A; then
  ok "微差16 多篇待删集在位、单槽零残留"
else
  bad "微差16 待删实现不对"
fi

echo "[11] 修复批 J1（0.9.44）：跨块导航/整页落焦/MD 公式/斜杠四缺/高亮/反链/判图 MIME/底表"
# J1-1 跨块导航机制链在位（按键钩 → handleKey →crossBlockArrow → textUnits 扁平链 + 弱注册表
# +TextKit 2 行量测）。改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，
# 相关腿改指 $EMODEL（锁内容不变）。
if census @f "$EMODELALL" 'func handleKey' P 'func crossBlockArrow' P 'func textUnits' P 'func registerTV' P \
   'enumerateTextLayoutFragments' P 'EDIT caret cross-block' P; then
  ok "J1-1 跨块导航机制链在位"
else
  bad "J1-1 跨块导航机制缺件"
fi
# J1-2 热区整页化：固定 220 高旧形零残留、弹性热区 + 三形态 minHeight 占位账在位（线N改判：占位账认editorTopPadNow/editorBottomPad令牌派生，硬编195/179退役）。
if census @f "$SRC" 'frame(height: 220)' A @f "$EVIEWALL" 'frame(height: 220)' A \
   '? 220 : nil' P 'explicitH: CGFloat? = nil' P '- editorTopPadNow' P 'editorBottomPad(dual: false)' P \
   'let colMinH = max(0, ui.viewH' P 'editorBottomPad(dual: true)' P 'minContentH: max(0, colMinH - 7)' =2 \
   'EDIT canvas focus ->' P; then
  ok "J1-2 整页落焦（弹性热区 + 三形态占位账）"
else
  bad "J1-2 热区整页化口径不对"
fi
# J1-3 公式：块级可横滚 + 失败色令牌；行内MathImageStore 成像链 + mathTex run 键。沿革：拆分 B8 后
# Md 族迁 MomentMdViews.swift，本组七腿全数在段内、改指 $MDVIEWS jsc_svg §3.6）：成像链整替后 store
# 迁
# 308 B 件整替改判：块公式超宽认 overlay 横滚、失败色认面令牌。
if census @f "$MSTORE" 'class MathImageStore' P @f "$MDVIEWSALL" 'faceOverlays' P \
   'contentSize' P 'T.mathFailUI' P '"mathTex"' P; then
  ok "J1-3 公式块级横滚 + 行内成像链在位"
else
  bad "J1-3 公式实现缺件"
fi
# J1-4 斜杠四缺：rows 单源（旧 filtered 零残留）、slashSel + moveSel、命中高亮令牌 fillAccent18、ty
# 字段进 haystack。低风险消融改判（2026-12-08）：过滤/分组/最近规则下沉 core slash_spec::slash_rows
# （haystack 含 spec.ty 在 core 锁），原生 rows 只留 FFI 委托 slashRowsJson + collation 排序——c.ty
# 腿改指 core 文件、增 slashRowsJson 委托腿，旧过滤实现形（normQuery）零残留。（令牌腿沿革：拆分 B7 后 fillAccent18 定义
if census @f "$EMODELALL" 'static func rows' P 'slashRowsJson' P 'slashRecentRecordJson' P \
   'func slashMoveSel' P 'slashSel' P 'normQuery' A \
   @f ../../../crates/core/src/slash_spec.rs 'spec.ty' P 'pub fn slash_rows' P \
   @f "$SRC" 'static func filtered' A @f "$TOKENS" 'fillAccent18' P; then
  ok "J1-4 斜杠 rows 单源 + 键盘选中 + 命中高亮"
else
  bad "J1-4 斜杠四缺实现不对"
fi
# J1-5 高亮 ==：MdRender push highlight 键 +Marks mdFaceHighlightUI 渲染（任务39 浅30/深35）。沿革：拆分
# B5 后 Marks 迁MomentMarks.swift，渲染腿改指 $MARKS。
# 2026-12-29 SZ216拆分改判：令牌迁 MomentMdFaceTokens 分册。
if census @f "$MDVIEWSALL" '"highlight": true' P @f "$MARKS" 'mdFaceHighlightUI' P @f MomentMdFaceTokens.swift \
   'dynA(0xFFCC00, 0.30, 0xFFCC00, 0.35)' P; then
  ok "J1-5 == 高亮渲染（fill-highlight 底、不加粗 2026-12-08 改判）"
else
  bad "J1-5 高亮渲染缺件"
fi
# J1-6 MD 预览图片专用视图（自然比例 + radius 10，不走填充裁切的 ItemImageView）。沿革：
# 原锁scaledToFit() 字面；审计批 3（AUD-D-01）MD图承载换 AnimImageView 的 fit 模式（自然比
# 308 B 件整替改判：MD 图认单宿主图面+图仓+动图 overlay 活帧（自然比例封顶文宽、
# radius mdImage，不走填充裁切）；旧 MdImageView 零残留为负对照腿。
MDJ1=$(sed -n '/final class MdFaceOverlayView/,/^}/p' "$MDVIEWSALL")
if census @f "$MDVIEWSALL" 'struct MdImageView' A 'imagePiece(' P 'MdImageStore' P \
   'imagePlaceholder(' P @t MDJ1 "$MDJ1" \
   'animationImages' P 'scaleAspectFit' P; then
  ok "J1-6 MD 预览图单宿主图面在位（图仓+动图 overlay fit 承载）"
else
  bad "J1-6 MD 预览图未换专用视图"
fi
# J1-7 反链管线（Phase 3b A4 改判）：纯逻辑下沉 core wiki、iOS 只留 FFI 批量派生适配
# （wikiBacklinkIdsJson/wikiNavMatchIdJson 接线在位）+ 旧本地管线四段与 200 字上限零残留；
# 形态半边（↗ 前缀 + 顶分隔扁平行）不变。沿革：拆分 B12 后管线三段随 Library 迁
# MomentLibrary.swift 改指 $LIBRARY；A4 本地管线整删、锁面随迁 FFI 接线（判据不放宽：
# 旧实现回潮任一段即红，行为边界由 core 单测 + FFI 契约测锁）。
if census @f "$LIBALL" 'wikiBacklinkIdsJson' P 'wikiNavMatchIdJson' P 'stripBacktickSpans' A \
   'stripEscapedWiki' A 'scanWikiTargets' A 'wikiTargets' A 'wikiKey' A 'inner.count > 200' A \
   @f "$SRC" 'inner.count > 200' A @f "$EVIEWALL" 'Text("↗")' P; then
  ok "J1-7 wiki core 单源 FFI 接线 + 旧管线零残留 + 反链扁平形态"
else
  bad "J1-7 反链管线/形态不对"
fi
# J1-8 判图 MIME 优先：FFI attachmentTypesJson 接线 + attIsImage core 单源（Phase 3 A7
# 改判，合流并 census 机制）+ 旧 imageExts 表零残留。
# 沿革：拆分 B12 后 FFI 接线与类型表刷新随Library 迁 MomentLibrary.swift 改指
if census @f "$LIBALL" 'attachmentTypesJson' P 'refreshAttachmentTypes' P 'imageExts' A @f "$HOMEALL" \
   'attIsImage(' PF 'static func attIsImage' A @f "$SRC" 'imageExts' A; then
  ok "J1-8 判图 MIME 优先（双表 + FFI 接线）"
else
  bad "J1-8 判图 MIME 实现不对"
fi
# J1-9 底表 padding 账：BackupView 段内卡底距14+safe（Web panels.css 静态账）。
BV2=$(awk '/^struct BackupView/,/^struct UserGuideView/' "$SETALL")
if census @e BV2 "$BV2" '14 + geo.safeAreaInsets.bottom' P; then
  ok "J1-9 底表卡底距 14+safe 在位"
else
  bad "J1-9 底表 padding 账缺失"
fi
# J1-10 行内公式承载：MdTextGroupView 在位（只读UITextView、inset/padding 清零、
# shouldInteractWith恒 false 转发），MdSegsView/MdBlockView 段内旧形态
# Text(AttributedString(MdRender 直喂零残留
# 308 B 件整替改判：段面认编译面 nativeSegs + 预览单宿主承载段，旧段组/块视图零残留。
SEG1=$(awk '/static func nativeSegs/,/static func imagePiece/' "$MDVIEWSALL")
SEG2=$(awk '/func singleHostView/,/func routeTapSegs/' "$MDVIEWSALL")
if census @f "$MDVIEWSALL" 'struct MdTextGroupView' P 'shouldInteractWith' P 'textContainerInset = .zero' P \
   'lineFragmentPadding = 0' P @e SEG1 "$SEG1" 'MdRender.attributed(' P 'Text(AttributedString' A @e SEG2 \
   "$SEG2" 'MdTextGroupView(' P 'Text(AttributedString' A; then
  ok "J1-10 行内公式承载换 UITextView（旧 Text 直喂零残留）"
else
  bad "J1-10 行内公式承载未换/旧形态残留"
fi
# 改指沿革：拆分 B14 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指
# $EMODEL（锁内容不变）。0.9.46 斜杠公式命令（原生增强，原版无此二项）：定义两项（ty 对渲染面口径）
# + mathInline 入行内分发集 + mathBlock 围栏产出。锁值沿革（2026-12-07 P2 双端统一）：行内公式act
# 自原生独名 mathInline 改判 Web 表项 formula（oid/ty/标题键同步、表内位置随 Web 序），
# 两腿字面随行；命题不变（行内公式入行内分发集）。C1 规格单源改判（2026-12-07）：两项定义本体迁core
# 规格表；波次 2 斜杠双轨收口再改判：forge围栏字面 "$$" 退役、改读规格行
# source_prefix/source_suffix（SlashCmds.spec），本锁围栏腿改指规格行 fence 形 + forge 消费面，
# 命题不变；判据升级 python 精确计数普查（PD73 腾位）。
MATH046OUT=$(python3 - "$EMODELALL" <<'PYEOF'
import pathlib, sys
spec = pathlib.Path(
    "../../../crates/core/src/slash_spec.rs"
).read_text(encoding="utf-8")
em = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
seg = em[em.index("func forgeMd"):]
seg = seg[:seg.index("\n    }\n")]
want = [
    (spec, 'act: "mathBlock", oid: "mathBlock", ty: "math_block"', 1),
    (spec, 'act: "formula", oid: "formula", ty: "inline_formula"', 1),
    (spec, 'act: "mathBlock", kind: "md", source_shape: "fence", source_prefix: "$$", source_suffix: "$$"', 1),
    (em, '"highlight", "link", "formula"', 1),
    (seg, 'case "codeBlock", "mathBlock":', 1),
    (seg, "let spec = SlashCmds.spec(act)", 1),
    (seg, "spec?.sourceSuffix ?? specPrefix", 1),
    (seg, '"$$"', 0),
    # 改判（线 X 项3/5 拆分，2026-12-17）：beginMdEdit
    # 族迁 MdEnter 后落点写点三处（forgeMd 段内恰 1
    # + MdEnter 双入口各 1），分段计数防新增写点。
    (seg, "pendingCaretOffset = caret", 1),
    (em, "pendingCaretOffset = caret", 3),
]
bad = [p for t, p, n in want if t.count(p) != n]
print("MATH046 FAIL " + ";".join(bad) if bad else "MATH046 OK")
PYEOF
)
if [ "$MATH046OUT" = "MATH046 OK" ]; then
  ok "0.9.46 斜杠公式块/行内公式（定义 + 分发 + forge 围栏产出经 core 规格）"
else
  bad "0.9.46 斜杠公式命令缺件"
fi

echo "[12] 初始化环防回归（0.9.44 热修）：DiagLog 零依赖"
# 0.9.43 点开闪退定因：LangStore.init 记 Diag →loadIfNeeded 经 Fmt.fullStamp 回读 LangStore.shared→
# dispatch_once 递归锁 SIGTRAP。红线：DiagLog 类体内（注释行除外）不得出现 Fmt./LangStore/Lang.t(
DIAGBODY=$(awk '/^final class DiagLog/,/^struct FlowLayout/' "$DIAG" | grep -v '^[[:space:]]*//')
if census @e DIAGBODY "$DIAGBODY" 'Fmt\.' A 'LangStore' A 'Lang\.t(' A @f "$DIAG" 'static func diagStamp' P; then
  ok "J12-1 DiagLog 零依赖（无 Fmt/LangStore/Lang.t 引用，diagStamp 在位）"
else
  bad "J12-1 DiagLog 出现回读单例引用（初始化环风险）"
fi
# J12-2 当天环容量双端同值（2026-11-28 用户裁定300→2000，定案 diag_reachback_attribution.md）：原生
# appendEntry 裁剪点与 Web diag.rs CAP 是同一机制事实的两端，任一端漂移即红（与 verify_rustweb §20
# 同锁对侧）。
J12WEBCAP=$(grep -oE 'const CAP: usize = [0-9]+' ../../web/src/diag.rs | grep -oE '[0-9]+$')
if census @e DIAGBODY "$DIAGBODY" 'today.count > 2000' P 'today.count - 2000' P && [ "$J12WEBCAP" = "2000" ]; then
  ok "J12-2 Diag 当天环双端同值 2000（原生裁剪点 + Web CAP）"
else
  bad "J12-2 Diag 当天环容量双端漂移（原生须 >2000/-2000、Web CAP 须 2000，现 Web=$J12WEBCAP）"
fi

echo "[13] 自救机制 R1 + 热更新通道（0.9.45，规格 plan_native_rescue.md S1/S2/S3/S6/S9 + S13）"
# R13-1 哨兵文件 + 步名集中（S11#1）：LaunchStep枚举含全步名；
# 代码行无散写步名字面量（launchMark/loadStepMark/markScene 调用一律传常量）。
LS=$(awk '/^enum LaunchStep/,/^struct LaunchSentinel/' "$LAUNCH")
CODE=$(grep -v '^[[:space:]]*//' "$SRC")
if census @f "$LAUNCH" 'launch-sentinel.json' P 'enum LaunchStep' P @e LS "$LS" '"开库·FFI"' P '"读数据·列表"' P \
   '"读数据·解析"' P '"再水化·待删"' P '"附件名表"' P '"附件类型"' P '"首帧"' P @e CODE "$CODE" 'launchMark("' A \
   'loadStepMark("' A 'markScene("' A; then
  ok "R13-1 哨兵文件直写 + LaunchStep 步名集中（无散写字面量）"
else
  bad "R13-1 哨兵/步名集中缺失或有散写步名字面量"
fi
# R13-2 判定前移（S11#2）：judgePreviousLaunch 全文件恰两处（定义 + Library.init 调用），
# ListView段无判定调用（防旧点位回潮双记）。偿还批四 C-1 改判：恰两处计数改点名普查——出
LV13=$(awk '/^struct ListView/,0' "$HOMEALL")
# 沿革：拆分 B12 后 judgePreviousLaunch 定义与 init 调用随 Library 迁 MomentLibrary.swift，
# 本普查入参改指 $LIBRARY（点名集与归名口径不变；ListView 段零出现腿仍查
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
if census @e LV13 "$LV13" 'judgePreviousLaunch' A && [ "$R132CODE" = 0 ]; then
  ok "R13-2 判定前移 Library.init（点名普查：定义 + init 调用各一、ListView 段零出现）"
else
  bad "R13-2 判定点位异常（定义/init 调用归名失败或 ListView 段有判定）"
fi
# R13-3 bootMode 分流（S11#3）：根段 RescueView 在ListView 之前且以 bootIsSafe 互斥分流。
ROOT13=$(awk '/^struct MomentApp/,/^import SwiftUI/' "$SRC")
p_rescue=$(echo "$ROOT13" | grep -n 'RescueView(library' | head -1 | cut -d: -f1)
p_list=$(echo "$ROOT13" | grep -n 'ListView(library' | head -1 | cut -d: -f1)
if census @e ROOT13 "$ROOT13" 'bootIsSafe' P && [ -n "$p_rescue" ] && [ -n "$p_list" ] \
   && [ "$p_rescue" -lt "$p_list" ]; then
  ok "R13-3 根 ZStack 按 bootMode 分流（.safe 不构建 ListView）"
else
  bad "R13-3 根分流缺失或次序异常"
fi
# R13-4 安全模式动作符号（S11#4，R1 范围）：导出走 DiagView 共用链、尝试正常启动/导出/ZIP
# 三动作函数在位、只读打开留 R2 附着点标记。
RV=$(sed -n '/^\/\/ ── 安全模式页/,$p' "$RESCUE")
# 偿还批四 C-1 改判：三动作「func 在位」改消费普查——每动作定义恰一且在 RescueView
# 段内有真消费点（调用 name() 或 Button(action: name)函数引用式），定义了没人接的动作即点名红。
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
if census @e RV "$RV" 'buildExportFile' P 'R2 附着点' P && [ "$R134CODE" = 0 ]; then
  ok "R13-4 RescueView 动作齐备（导出同链 + 三动作定义/消费普查 + R2 附着点）"
else
  bad "R13-4 RescueView 动作符号缺失或未接线"
fi
# R13-5 红线扫描（S11#5）：RescueView 段内零可写FFI/库打开调用（只许 FileManager 元数据 +
# Diag导出链 + 置灰守卫后的 exportZip 只读消费）。
if census @e RV "$RV" 'upsertMemoJson' A 'removeMemo' A 'putAttachment' A 'MomentLibrary.open' A; then
  ok "R13-5 RescueView 零可写 FFI 调用（红线）"
else
  bad "R13-5 RescueView 段内出现可写 FFI 调用"
fi
# R13-6 延后清单（S11#10）：reload 段不再直调refreshAttachmentTypes（走 defer 延后入口）；Diag
# loadIfNeeded 结构写盘走延后 flush（无同步 persist() 直写行）。（DIAGLD 取段沿革：
RL13=$(awk '/func reload\(lib/,/^    func retryLoad/' "$LIBALL")
DIAGLD=$(awk '/func loadIfNeeded/,/^    }[[:space:]]*$/' "$DIAG")
if census @e RL13 "$RL13" 'deferRefreshAttachmentTypes()' P 'self\.refreshAttachmentTypes()' A @e DIAGLD \
   "$DIAGLD" 'scheduleStructuralFlush()' P '^[[:space:]]*persist\(\)$' AE; then
  ok "R13-6 延后清单落地（类型表 defer + Diag 结构写盘延后）"
else
  bad "R13-6 延后清单未落地（reload 直调或 Diag 同步直写）"
fi
# R13-7 热更新通道（S13）：端点双源常量（Worker主源 + GitHub Pages 备源）、白名单解析、guard点
# ≥3（附件类型/Diag 冻结/天气）、RescueView含 fetch 入口、判定消费 forceSafeMode（M1 起
OPSSEG=$(sed -n '/^final class OpsDirectives/,$p' "$OPS")
# 硬编清理 A 路：guard 下限认三守卫面文件集派生（附件类型/看门狗/首页逐面在位）。
ha_r13=$(partA gef - 'OPS skip step=' MomentLibraryPersist.swift MomentLibrary.swift MomentHome.swift)
if census @+ ">=$ha_r13" 'OPS skip step=' @f "$SRC" @f "$LIBALL" @f "$HOMEALL" @. && [ "$ha_r13" -gt 1 ] \
   && census @f "$OPS" 'https://moment-ops.overtrees.workers.dev/ops.json' P  'https://overtrees.github.io/moment-ops/ops.json' P @e OPSSEG "$OPSSEG" '"disableSteps"' P  '"forceSafeMode"' P 'func sanitize' P 'OPS directives fetched src=' P @e RV "$RV"  'OpsDirectives.shared.fetch' P @f "$LIBALL" 'bootAppliedOps.forceSafeMode' P; then
  ok "R13-7 热更新指令通道（双源/白名单/guard ≥3/fetch 入口/判定消费）"
else
  bad "R13-7 热更新通道缺件（端点/白名单/guard/入口）"
fi
# R13-7 guard 计数沿革：拆分 B12 后 guard 点2 处（附件类型/Diag 冻结）随 Library
# 迁MomentLibrary.swift、1 处（天气）仍在$SRC——计数改判两文件合计 ≥3（同行算术和定义残留（只许引用）
# 。
if census @f "$LAUNCH" 'enum LaunchStep' P 'enum LaunchSentinelStore' P @f "$OPS" \
   'final class OpsDirectives' P @f "$RESCUE" 'struct RescueView' P @f "$SRC" 'enum LaunchStep' A \
   'enum LaunchSentinelStore' A 'final class OpsDirectives' A 'struct RescueView' A && [ -f "$LAUNCH" ] \
   && [ -f "$OPS" ] && [ -f "$RESCUE" ]; then
  ok "R13-8 自救批三文件独立成文件（主文件零定义残留）"
else
  bad "R13-8 拆分不完整（新文件缺失或主文件仍有定义残留）"
fi
# R13-9 桥布防第三路消费（M2 §7.3 接线批）：标记存储在 BOPS（diag 域双文件：活动标记 + 审计）；
# judgePreviousLaunch 段内 take() 消费 + 定源source: "bridge" + consumed/cleared 两行 Diag；
# 标记文件名字面只许在存储定义处出现（消费方不
JUDGE13=$(sed -n '/private func judgePreviousLaunch/,/^    }$/p' "$LIBALL")
if census @f "$BOPSALL" 'bridge-safe-mode-arm.json' P 'bridge-safe-mode-arm-audit.json' P \
   'enum BridgeSafeModeArmStore' P @e JUDGE13 "$JUDGE13" 'BridgeSafeModeArmStore.take()' P \
   'source: "bridge"' P 'RESCUE arm consumed id=' P 'RESCUE arm cleared id=' P @f "$SRC" \
   'bridge-safe-mode-arm' =0; then
  ok "R13-9 桥布防第三路（判定点消费恰一次 + 转审计 + 双行 Diag）"
else
  bad "R13-9 桥布防消费点缺失或标记路径散写"
fi
# R13-10 哨兵写串行化（救援完整性批，审计 §5.2 c/d）：LaunchSentinelStore.update（锁内读改写）在位；
# 主文件零 LaunchSentinelStore.save 直调（全部改写点收敛经 update，纯读 load 不在此
if census @f "$LAUNCH" 'static func update(' P 'updateLock' P @f "$SRC" 'LaunchSentinelStore.save(' =0 @e LS \
   "$LS" '"场景·救援"' P @f "$RESCUE" 'markScene(LaunchStep.sceneRescue)' P; then
  ok "R13-10 哨兵串行 update + 救援场景步（streak 虚增收口）"
else
  bad "R13-10 哨兵仍有无锁直写或救援场景步缺失"
fi
# R13-11 手动救援入口（救援完整性批，P2-3）：Library.enterRescueManually（source="manual" +RESCUE
# enter src=manual 行）+ DiagView 入口行直引 diag.enter_rescue + BootMode source 注记含
BOOTSEG=$(awk '/^enum BootMode/,/^}/' "$LIBALL")
if census @f "$LIBALL" 'func enterRescueManually()' P 'source: "manual"' P 'src=manual' P @f "$DIAGVIEW" \
   'Lang.t("diag.enter_rescue")' P @e BOOTSEG "$BOOTSEG" '"watchdog"' P '"manual"' P; then
  ok "R13-11 手动救援入口（Diag 页 → src=manual + 注记补齐）"
else
  bad "R13-11 手动救援入口缺失或 BootMode 注记未补"
fi
# R13-12 SMOKE 失败行（救援完整性批，审计 §5.1 a）：冷启失败路与成功行同前缀 SMOKE
# 行在位（发版清单按 SMOKE 检索不漏失败冷启）。沿革：拆分 B12 后两行随 Library 迁
if census @f "$LIBALL" 'SMOKE 冷启失败 v=' P 'SMOKE 冷启完成 v=' P; then
  ok "R13-12 SMOKE 成功/失败双行（失败冷启可检索）"
else
  bad "R13-12 SMOKE 失败行缺失"
fi
# R13-13 哨兵/快照 schema 扩展（LCH-02 根治批，设计 fix_launch_verdict_lch02.md §3.1）：
# 哨兵streakStep/suspendedStep + 快照 streakStep 三字段在位；两 struct 各一份自定义
# init(from:)自定义 init 的 forKey 解码集恒等（增删字段时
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
if census @f "$LAUNCH" 'streakStep=\(s.streakStep' PF && [ "$R1313CODE" = 0 ]; then
  ok "R13-13 哨兵/快照 schema（字段集 == 解码键集逐 struct 派生对账 + 锚步/墓碑字段 + 导出附锚步）"
else
  bad "R13-13 哨兵 schema 扩展缺失或解码兜底不在位"
fi
# R13-14 streak 同一步锚定（LCH-02 根治批 §3.2）：judge 段含锚步比对 + 换锚/递增后锚步落盘
# +呈现字段同点赋值 + F2 注记（不可分）在行；launchDone 清零面含 streak 与 streakStep；
LD13=$(awk '/func launchDone/,/^    }$/' "$LIBALL")
if census @e JUDGE13 "$JUDGE13" 'prevStep == s.streakStep' P '\$0\.streakStep = prevStep' P \
   'prevLaunchStreakStep = prevStep' P '不可分，平台事实' P @e LD13 "$LD13" '\$0\.streak = 0' P \
   '\$0\.streakStep = ""' P @f "$RESCUE" '锚步' P; then
  ok "R13-14 streak 同一步锚定（换锚重计 + launchDone 清锚 + 锚步呈现）"
else
  bad "R13-14 streak 锚定缺失（比对/落盘/清锚/呈现任一不在位）"
fi
# R13-15 suspend/resume 保存恢复对 + 墓碑消费（LCH-02 根治批 §3.3）：launchSuspend 先记墓碑再清标、
# launchResume 读墓碑恢复步名；judge墓碑 warn 行在位且其后 6 行内清墓碑、无
SUSP13=$(awk '/static func launchSuspend/,/^    }$/' "$LIBALL")
RESU13=$(awk '/static func launchResume/,/^    }$/' "$LIBALL")
TOMB13=$(echo "$JUDGE13" | grep -A6 '上次加载未完成即退后台')
if census @e SUSP13 "$SUSP13" 's\.suspendedStep = s\.step' P @e RESU13 "$RESU13" 's\.suspendedStep' P @e \
   TOMB13 "$TOMB13" '\$0\.suspendedStep = ""' P 'bootMode' A; then
  ok "R13-15 suspend/resume 保存恢复对 + 墓碑只留痕不计数"
else
  bad "R13-15 墓碑机制缺失（保存/恢复/消费留痕任一不在位）"
fi
# ── 偿还批四 C-1 机制化（audit_patch_debt §九.4）──
# R13-16 OpsStep 注册两面恒等：OpsStep 声明集与effectiveScopeDict 的 steps
# 键集由代码两侧各自派生后恒等，且同为登记六步——任一面新增/漏登漏登不红，本条补双向派生恒等）。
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
# R13-17 guard 消费点名普查 + skip 行配对：全部isDisabled 消费按步归名，
# 消费集须恰为登记六步减去具名例外 mathPreheat（文件内自述「现无预热调用点、步名先行登记」——
# 例外双向锁：真出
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
# R13-18 judge 决策表：judgePreviousLaunch 段内决策点有序恒等——判定快照先行、加载步分流、
# 同步锚比对、阈值序（≥3 出 notice / ≥2 进安全模式，规格 plan_native_rescue.md S2 定案）、留痕）
# 段内不得出现 .safe 赋值（只留痕不计数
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
    bad.append("streak bound to safe assign missing")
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
# R13-19 LaunchStep 标记普查：声明步集与三标记入口（launchMark/loadStepMark/markScene）
# 的实际标记步集双向恒等——声明了永不推进的步（判定面虚设）或标记未声明步（散写回潮）
# 皆本条补消费面恒等。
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
# J14-1 单识别器：全工程（主文件 + 引擎文件）代码行中 UILongPressGestureRecognizer( 恰一处——
# 每行一枚识别器的旧结构整段已删，不得以任何形式回潮。
n_lp=$(cat "$SRC" "$DRAG" | grep -v '^[[:space:]]*//' \
       | grep -c 'DragPressRecognizer()')
if census @f "$DRAG" 'final class DragPressEngine' P 'static func engine(for' P 'struct DragPressAnchor' P \
   && [ "$n_lp" = 1 ]; then
  ok "J14-1 按压引擎单识别器（引擎/锚点在独立文件）"
else
  bad "J14-1 按压识别器计数=$n_lp（应 1）或引擎符号缺失"
fi
# J14-2 旧路零残留：DragPickupInstaller 定义与调用在代码行中零命中（只许注释提及沿革）。
DRAGCODE=$(cat "$SRC" "$DRAG" | grep -v '^[[:space:]]*//')
if census @e DRAGCODE "$DRAGCODE" 'DragPickupInstaller' A; then
  ok "J14-2 旧 DragPickupInstaller 零残留（代码行）"
else
  bad "J14-2 旧 DragPickupInstaller 仍有代码残留"
fi
# J14-3 行级长按竞争清零：BlockRow 段内无.contextMenu（UIContextMenuInteraction 与拾起同抢长按）；
# CardMenuGesture 已整段退役（0.9.49：卡片改走引擎拾起、菜单骑拾起），
# 全工程代码行零残留（只许注释提及沿革）。
BROW=$(awk '/^struct BlockRow/,/^struct EditorView/' "$EVIEWALL")
BROWCODE=$(echo "$BROW" | grep -v '^[[:space:]]*//')
if census @e BROWCODE "$BROWCODE" '\.contextMenu' A @e DRAGCODE "$DRAGCODE" 'CardMenuGesture' A; then
  ok "J14-3 BlockRow 无 .contextMenu 竞争、CardMenuGesture 零残留"
else
  bad "J14-3 BlockRow 仍有 .contextMenu 或 CardMenuGesture 残留"
fi
# J14-4 仲裁姿态（0.9.49 全放开）：与全部识别器并行（引擎降为纯计时+位移判定，Web 按压计时器同构）+
# 命中过滤 + disarmed 留痕三件齐备。
if census @f "$DRAG" 'shouldRecognizeSimultaneouslyWith' P 'return gr === recognizer' P \
   'shouldReceive touch' P 'DRAG press disarmed' P; then
  ok "J14-4 并行全放开 + 命中过滤 + disarmed 留痕在位"
else
  bad "J14-4 引擎仲裁接法缺件（并行/过滤/留痕）"
fi
# J14-5 全链打点：attached/target（引擎侧）与pickup/menu show（行侧）、drop/cancel（引擎侧）
# 五点齐备——真机一次导出可定位死点。打点腿沿革：拆分 B13 后行侧两打点（pickup/
if census @f "$DRAG" 'DRAG engine attached' P 'DRAG press target' P 'DRAG drop id=' P 'DRAG cancel id=' P @f \
   "$EVIEWALL" 'DRAG pickup id=' P 'DRAG menu show id=' P; then
  ok "J14-5 拖拽全链打点五点齐备"
else
  bad "J14-5 拖拽打点缺失（下轮真机将无从定位）"
fi
# J14-6 菜单改由拾起呈现：统一菜单状态 + 呈现层 +拾起置位齐备（旧 contextMenu 项集的行为等价承接面）
# 。取点沿革：拆分 B13 后呈现层/置位/面板三点用户裁形态 U——第二套菜单层（文本族单项层）+
# 解耦负对照（文本族七型不在结构原子分类集的模型本体已整段退役（产品消费方归零、用户活守、
# 判据与计数不变。
CMSEG=$(awk '/func deleteTitleKey/,/func cardMenuEditAction/' "$EMENUS")
# 改判（文本层原生化重构 S3，2026-12-05，R51）：拾起置位本体自 BlockRow 抽为 EditorModel
# 拖拽核心单点（dragPickupCore，BlockRow/RunRow双行共用），
# 置位字面随迁为模型内自赋值拾起同拍置位单点，判据不变）。
if census @f "$EMODELALL" '@Published var cardMenuBlockId' P @f "$EVIEWALL" 'var cardMenuLayer' P \
   'cardMenuBlockId = block.id' P @e CMSEG "$CMSEG" 'editor.deleteBlock(block)' PF '"menu.delete_block"' PF \
   '"editor.delete_block"' PF 'deleteTitleKey(for: block)' PF 'setBlockType' AF \
   && ! grep -rqE 'blockMenu|isCardType' --include='*.swift' . \
   && census @e CMTYPES "$(awk '/static let cardMenuTypes/,/\]/' "$EMODELALL")" '"paragraph"|"heading"|"todo"|"quote"|"callout"|"bulleted-list"|"numbered-list"' AE; then
  ok "J14-6 拾起菜单统一单层（全块型置位 + 删除单点双标题 + 旧层零残留 + 解耦负对照）"
else
  bad "J14-6 拾起菜单统一形态缺失（分层残留/标题分派缺失/分类集被扩）"
fi
# J14-7 构建接入：MomentDrag.swift 在构建脚本的primary 轮与链接行中在位（漏接 = 符号缺失构建红，
# 此断言锁其存在性口径）。
if census @f "$SH" 'MomentDrag.swift' P '"$OUT/drag.o"' P; then
  ok "J14-7 MomentDrag.swift 构建接入（primary + drag.o 链接）"
else
  bad "J14-7 构建脚本未接入 MomentDrag.swift"
fi
# J14-8 参数未动（0.9.49 红线）：拾起时长与按压期位移容忍与 Web 逐项等值，
# 不许以放宽参数掩盖真因（audit_drag_pickup_round3 五.2）。
# 改判（第五合流，任务34）：0.48 迁 DragLift.pressDuration 令牌单点（MomentDragLift.swift），
# 引擎消费腿 + 令牌值腿双锁，规格值判据不变。
if census @f "$DRAGLIFT" 'pressDuration: TimeInterval = 0.48' P @f "$DRAG" 'DragLift.pressDuration' P 'disp <= 10' P; then
  ok "J14-8 拾起参数 0.48s/10pt 未动（Web 等值）"
else
  bad "J14-8 拾起参数被改动（0.48/10 为规格值）"
fi
# J14-9 全状态打点补全（0.9.49 补 0.9.47 留痕洞）：handle 入口状态行（state/ms/disp）+ began
# orphan+ 无行命中留痕三件齐备——未拾起即失败也必须可指认死法。
if census @f "$DRAG" 'DRAG pickup-fire id=' P 'DRAG drag-move id=' P 'DRAG press norow' P \
   'DRAG press reject button' P; then
  ok "J14-9 全状态打点补全（state 行/orphan/拒绝路径）"
else
  bad "J14-9 状态打点缺件（下轮真机将重回盲区）"
fi
# J14-10 卡片武装（0.9.49，用户纠正口径）：BlockRow的 dragAllowed 不再按卡型 disarm；
# 拾起置位卡菜单（cardMenuBlockId）与选区收敛在行侧在位。改判（文本层原生化重构 S3，2026-12-05，
# R51）：
if census @e BROW "$BROW" 'cardMenuBlockId = block.id' P 'convergeSelectionOnPickup' P @e BROWCODE "$BROWCODE" 'if isCardType { return false }' AF; then
  ok "J14-10 卡片块武装 + 卡菜单骑拾起 + 拾起收敛选区"
else
  bad "J14-10 卡片武装缺件（dragAllowed/卡菜单置位/收敛）"
fi
# J14-11 文本拖放关闭（0.9.49）：BlockTextView 关dragInteraction（lift 不再与拾起争）+
# EditorModel收敛函数在位。沿革：拆分 B10 后关闭腿随BlockTextView 迁 MomentEditorText.swift，改指
if census @f "$ETEXTALL" 'tv.textDragInteraction?.isEnabled = false' P @f "$EMODELALL" \
   'func convergeSelectionOnPickup' P; then
  ok "J14-11 文本拖放 lift 关闭 + 收敛函数在位"
else
  bad "J14-11 文本拖放处置缺件（dragInteraction/收敛）"
fi
# J14-12 拾起行底恒常态（0.9.50 根治，定案fix_drag_pickup_visual.md）：rowBackground 函数体内零
# draggingId、零 glassTint——拖动态行盒换底是「卡片拾起多出白色背景块」的根因（image/许由 LiftFrame
# + 缩放承担，此写法不得回潮。
ROWBG=$(echo "$BROW" | awk '/var rowBackground/,/^    }/')
if census @e ROWBG "$ROWBG" 'draggingId' A 'glassTint' A && [ -n "$ROWBG" ]; then
  ok "J14-12 拾起行底恒常态（rowBackground 无拖动态换底）"
else
  bad "J14-12 rowBackground 仍有拖动态换底（拾起白板将回潮）"
fi

echo "[15] 新建过渡第二轮根治（0.9.48，定案 fix_new_note_transition_round2.md）"
# T15-1 归组版本缓存（治 S1 趟基数）：缓存包装 +assembleGroups 在位；版本 bump
# 写点全集计数锁定（touchMemos = 定义 1 + 写点 6（R2/R3 批新增prepareNormalStart 清列表复位一处，
# 见impl_rescue_r2r3.md；feat_recycle_bin 随孤儿
# 硬编清理 A 路：两 bump 写点认配对恒等（定义各恰一），不锁写点绝对数。
ha_t15=$(cntAF 'touchMemos()' "$LIBALL")
if census @f "$HOMEALL" 'private func assembleGroups' P 'groupsCache.key == key' P @f "$LIBALL" \
   'var memosVersion' P 'func touchMemos()' =1 'func touchManifest()' =1 'touchMemos()' "=$ha_t15" 'touchManifest()' "=$ha_t15" && [ "$ha_t15" -gt 1 ]; then
  ok "T15-1 归组按版本缓存（bump 写点全集与登记集恒等，ios_sync 入店漏斗登记在内）"
else
  bad "T15-1 归组缓存缺失或 bump 计数漂移"
fi
# T15-2 parseISO 共享 formatter（治 S1 单价）：Clock
# 段内 formatter 构造恰两处（两形态预建），且经锁。
CLK=$(awk '/^enum Clock/,/^}/' "$SRC")
n_fmt=$(echo "$CLK" | grep -c 'ISO8601DateFormatter()')
if census @f "$SRC" 'isoFull' P 'isoLock' P && [ "$n_fmt" = 2 ]; then
  ok "T15-2 parseISO 共享 formatter（构造恰 2、锁串行）"
else
  bad "T15-2 formatter 构造=$n_fmt（应 2）或共享实例/锁缺失"
fi
# T15-3 头像离开首帧同步路径（治 S1 触发源）：loadAvatar 段内为后台队列读 + 在途去重 + CREATE
# avatar 打点，段内不得再有主线程同步回写形态。取段沿革：拆分 B12 后 loadAvatar 随 Library
AVT=$(awk '/func loadAvatar/,/^    }/' "$LIBALL")
if census @e AVT "$AVT" 'DispatchQueue.global' P 'avatarLoadsInFlight' P 'CREATE avatar' P; then
  ok "T15-3 loadAvatar 异步化（后台读/在途去重/回写主线程）"
else
  bad "T15-3 loadAvatar 仍同步或去重/打点缺失"
fi
# T15-4 首帧发布收敛（治 S2）：menuPanel 惰性门 +headerW 独立量测通道；EditorUI 的 headerW
# 发布通道零残留（代码行无 ui.headerW）。沿革：拆分 B13 后 EditorUI/HeaderMeasure
if census @f "$EVIEWALL" '@Published var menuBuilt' P 'if ui.menuBuilt {' P 'final class HeaderMeasure' P @e \
   CODE "$CODE" 'ui\.headerW' A; then
  ok "T15-4 menuPanel 惰性 + headerW 自消费通道（旧发布通道零残留）"
else
  bad "T15-4 惰性门/量测通道缺失或 ui.headerW 残留"
fi
# T15-5 认领成功校验（治 S4）：claimInitialFocus +recordCreateClaim + 有界计数在位；旧「尝试前清旗」
# 形态零残留。沿革：拆分 B10 后 claimInitial-Focus 随 BlockTextView 迁 MomentEditorText
if census @f "$ETEXTALL" 'func claimInitialFocus' P @f "$EMODELALL" 'func recordCreateClaim' P \
   'createClaimAttempts' P @e CODE "$CODE" 'if initialClaim { editor?.wantsInitialFocus = false }' A; then
  ok "T15-5 落焦认领校验 + 有界重试（旧静默清旗零残留）"
else
  bad "T15-5 认领校验缺失或旧清旗形态残留"
fi
# T15-6 CREATE 分段打点七点齐全：dest/listpass/avatar/claim/kb/settle 六行 + bodypass 计数入口。
# 沿革：拆分 B12 后 CREATE avatar 打点随Library（loadAvatar）迁 MomentLibrary
if census @f "$EMODELALL" 'CREATE dest' P 'CREATE claim' P 'CREATE kb' P 'CREATE settle' P 'traceBodyPasses' \
   P @f "$HOMEALL" 'CREATE listpass' P @f "$LIBALL" 'CREATE avatar' P; then
  ok "T15-6 CREATE 打点七点齐全（dest/listpass/avatar/claim/kb/settle/bodypass）"
else
  bad "T15-6 CREATE 打点缺项（下轮真机将无从定案）"
fi
# T15-7 focus 段口径修复：未记基点输出 na（取代旧巨值/-1），settle 总账函数在位。改指沿革：拆分 B14
# 后本锁段面随 EditorModel 迁 MomentEditorModel.swift，相关腿改指 $EMODEL（锁内容不变）。
if census @f "$EMODELALL" '"na"' P 'func logCreateSettle' P 'func traceMs' P; then
  ok "T15-7 分段未记基点输出 na + settle 总账在位"
else
  bad "T15-7 traceMs/settle 缺失（focus 段巨值缺陷未修）"
fi
# T15-8 键盘编排（286 改判；2026-12-31
# 避让单账改判）：正文面退出系统键盘安全
# 区、胶囊占位删，避让认 reveal 单账，
# kbPad 三账整删；量测面忽略键盘安全区
# 保 viewH 满屏语义。占位回潮即红。
if census @f "$EVIEWALL" '.safeAreaInset(edge: .bottom' A 'ignoresSafeArea(.keyboard,' P 'editorRevealMargins' P 'var kbPad: CGFloat' A 'editorKbBottomPad' A 'setContentOffset' P 'applyRevealInset' A; then
  ok "T15-8 避让单账（正文退键盘安全区+占位删）"
else
  bad "T15-8 避让单账缺失/占位回潮"
fi


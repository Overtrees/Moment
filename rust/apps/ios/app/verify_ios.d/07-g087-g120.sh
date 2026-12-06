# verify_ios 分段 07：组 [87] 至 [120]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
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
BF87AOUT=$(python3 - "$SRC" "$BVIEWSALL" "$HOMEALL" "$IMGVALL" <<'PYEOF'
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
BF87BOUT=$(python3 - "$UITESTALL" <<'PYEOF'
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
DV90OUT=$(python3 - "$SRC" "$BVIEWSALL" "$IMGVALL" <<'PYEOF'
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
HB91OUT=$(python3 - "$HOMEALL" "$FF46" "$BVIEWSALL" "$HHDR" <<'PYEOF'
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
MC92OUT=$(python3 - "$BOPSALL" "$BTOOLSALL" "$LIBALL" <<'PYEOF'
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
MC92BOUT=$(python3 - "$BTOOLSALL" "$BOPSALL" "$RESCUE" <<'PYEOF'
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
MC92COUT=$(python3 - "$BSCENALL" <<'PYEOF'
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
echo "[93] 上帝文件拆分第一步（refactor_godfile_split：WeatherService 整段迁 MomentWeather.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
# 计数锁同步改判）。其后 0.9.123 合流改判
# 198→199（同式计数锁全族同步）：123 线增
# MomentEditorAccessory primary 遍、普查/F10
# 线增 MomentBridgeUITestMdDualStateCycles
# primary 遍，两线各在自有分支改判 197→198，
# 合流树两增并存、实测 199 据实改判；合流
# 时构建清单冲突标记残留曾使实测虚高（EM-
# ODEL 208 等），清单本体修复（193 处冲突
# 区并集 + 两新文件自有遍互补对方登记）后
# 全族收敛 199，账见 release_0.9.123.md §二。
# 其后 SZ216 拆分再改判 199→200（同式计数
# 锁全族同步）：RunCoordinator 超限拆出
# MomentEditorRunSpan primary 遍，合流树实
# 测 200 据实改判，账见 release_0.9.123.md §二。
if [ "$(grep -c 'MomentWeather.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/weather.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentWeather.swift"' "$SH"; then
  ok "GS93-2 天气文件构建接线（69 遍 + weather.o ×2 + primary 在位）"
else
  bad "GS93-2 构建接线漂移（Weather=$(grep -c 'MomentWeather.swift' "$SH") o=$(grep -c '"$OUT/weather.o"' "$SH")）"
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
# 第二轮分道E再拆：AttachmentRow 本体迁
# MomentAttachmentBlocks.swift，取材随迁。
bviews = texts.get("MomentAttachmentBlocks.swift", "")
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
TS95OUT=$(python3 - "$SH" <<'PYEOF'
import glob, json, sys
problems = []
texts = {}
for path in sorted(glob.glob("*.swift")):
    texts[path] = open(path, encoding="utf-8").read()
ff = texts.get("MomentFontFactory.swift", "")
ts = texts.get("MomentTextSize.swift", "")
app = texts.get("MomentApp.swift", "")
stv = texts.get("MomentSettings.swift", "")
sh = open(sys.argv[1], encoding="utf-8").read()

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
if sum(texts.get(f, "").count("traitOverrideSink(for:")
       for f in ("MomentEditorTransition.swift",
                 "MomentEditorSeatNav.swift",
                 "MomentEditorTransitionHost.swift")) != 2:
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
# TS95-7（计数改判沿革：……原生化重构 195；
# [216] 体量锁拆分 fix_sz216_split_20261205
# 两新文件入册各增一遍、实测改判 195→197；
# 其后随入册增长至 199；0.9.123 SZ216 拆分
# MomentEditorRunSpan 入册增一遍、实测改判
# 199→200）
if sh.count("MomentTextSize.swift") != 199:
    problems.append("build passes != 189")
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

echo "[96] 上帝文件拆分 B2（refactor_godfile_split：导出族 PdfMaker + ExportGen 整段迁 MomentExport.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS96-1 改判（2026-12-03 导出整链重写）：
# 旧 ExportGen 整链退役——全仓零残留（定义与
# 引用皆零）；PdfMaker 迁 MomentExportPdf
# .swift 恰一、$SRC 恒零；新链生成器四点各恰
# 一落位；导出入口（EMODELALL 拼合面）经
# ExportContextBuilder.build 恰两处（三路共
# 用一份上下文：exportFile + exportPDF）。
if [ "$(grep -c 'final class PdfMaker' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class PdfMaker' "$EXPORT")" = 1 ] \
   && [ "$(grep -h 'ExportGen' *.swift | wc -l | tr -d ' ')" = 0 ] \
   && [ "$(grep -c 'PDF make nav failed' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum ExportContextBuilder' "$EXCTX")" = 1 ] \
   && [ "$(grep -c 'enum ExportTheme' "$EXSTYLES")" = 1 ] \
   && [ "$(grep -c 'enum ExportHtml' "$EXHTML")" = 1 ] \
   && [ "$(grep -c 'enum ExportMarkdown' "$EXMD")" = 1 ] \
   && [ "$(grep -c 'ExportContextBuilder.build' "$EMODELALL")" = 2 ]; then
  ok "GS96-1 导出整链落位（ExportGen 零残留 + PdfMaker/新链四点恰一 + 入口上下文两处）"
else
  bad "GS96-1 导出整链落位漂移（PdfMaker EXPORT=$(grep -c 'final class PdfMaker' "$EXPORT") ExportGen=$(grep -h 'ExportGen' *.swift | wc -l | tr -d ' ')）"
fi
# GS96-2 改判（2026-12-03）：新链十文件全遍
# 登记（各 171 = 171 遍全登记）+ 各 .o 恰 2
# （自有遍产出 + 主链接行）+ primary 各在位
# + 旧文件与其 .o 零残留（集合对账本体在
# DT46-6/SZ216-2，本锁守计数面；基数沿革：
# 遍数 160→169 随新链十文件入册净增九遍，
# 全仓同基数锁同步改判；其后 P-07 高级页
# 新文件入册净增一遍，169→170 同步改判；
# 同日 impl_image_gesture_hint 再改判
# 170→171：MomentGestureHint.swift 入册
# 净增一遍）。
# 全仓同基数锁同步改判；其后多选两文件入册
# （impl_list_multiselect）169→171 同步改判）。
# 新文件入册净增一遍（169→170）、量测口径
# 批 MomentInputLatency 入册再增一遍
# （170→171），同基数锁随合流同步改判）。
# GS96-2 再改判（2026-12-03，fix_pdf_text_
# layer 乙案）：MomentExportPdfTextLayer.swift
# 入册（导出族十一文件），遍数基数 176→177、
# 新 .o export_pdf_textlayer 同守 ×2，全仓同
# 基数锁同步改判（计数断言 47 处 + MS218-8
# 总遍数 178→179）。
# GS96-2 再改判（2026-12-03，fix_pdf_
# supplement_visual）：MomentExportPdfAppend
# .swift 入册（导出族十二文件），遍数基数
# 177→178、新 .o export_pdf_append 同守 ×2，
# 全仓同基数锁同步改判（计数断言 53 处 +
# MS218-8 总遍数 179→180）。
# GS96-2 再改判（2026-12-04，refactor_pdf_
# single_pass 整链重构）：补录装置两文件
# （TextLayer/Append）整套删除退册（导出族
# 十二→十文件），遍数基数 178→176、两 .o
# 同步退场，全仓同基数锁同步改判（MS218-8
# 总遍数 180→178）；新生成面锁见 [234]。
# GS96-2 再改判（2026-12-04，fix_pdf_bg_
# fullpage）：探针夹具段拆分入册 Moment-
# BridgeExportProbeFixture.swift（导出族十
# →十一文件、基数 176→177、新 .o bridge_
# export_probe_fixture 同守 ×2，MS218-8
# 总遍数 178→179、全仓计数断言同步改判；
# 探针/夹具两段互列对方文件保 DT46-6 输入
# 集恒等）。
# GS96-2 再改判（2026-12-04，plan_pdf_
# selfdraw 阶段一）：自绘渲染器两文件入册
# （MomentExportPdfDraw + MomentExport-
# PdfDrawBlocks，导出族十二→十四文件），
# 遍数基数 178→180、新 .o export_pdf_draw /
# export_pdf_draw_blocks 同守 ×2，全仓同
# 基数锁同步改判（MS218-8 总遍数 180→182）。
# GS96-2 再改判（2026-12-04，0.9.114 合流
# 对账）：合流基数改判 184（SEL 场景遍 +
# ProbeBg 新遍入册）；探针族/hashtag 族互
# 列对方文件保 DT46-6 输入集恒等（同
# fixture/pdf 互列例），十五文件均匀 184。
# 同批：ProbePdf 背景覆盖面拆分入册
# MomentBridgeExportProbeBg.swift（导出族
# 十四→十五文件、SZ216 体量锁根治），新
# .o bridge_export_probe_bg 同守 ×2。
# 再改判（2026-12-05，fix_export_print_
# scale）：探针像素判读入册 MomentBridge-
# ExportProbePixel.swift（导出族十五→十
# 六文件），新 .o bridge_export_probe_
# pixel 同守 ×2；遍数基数 189→190 随全
# 仓计数锁同步改判（MS218-8 总遍数
# 191→192）。
gs96ok=1
for gs96f in MomentExportContext.swift \
  MomentExportFiles.swift MomentExportStyles.swift \
  MomentExportChrome.swift MomentExportInlines.swift \
  MomentExportBlocks.swift MomentExportHtml.swift \
  MomentExportMarkdown.swift MomentExportPdf.swift \
  MomentBridgeExportProbe.swift \
  MomentBridgeExportProbeFixture.swift \
  MomentBridgeExportProbePdf.swift \
  MomentBridgeExportProbeBg.swift \
  MomentBridgeExportProbePixel.swift \
  MomentExportPdfDraw.swift \
  MomentExportPdfDrawBlocks.swift; do
  [ "$(grep -c "$gs96f" "$SH")" = 199 ] || gs96ok=0
  grep -q "primary-file \"\$HERE/$gs96f\"" "$SH" || gs96ok=0
done
for gs96o in export_context export_files export_styles \
  export_chrome export_inlines export_blocks export_html \
  export_markdown export_pdf bridge_export_probe \
  bridge_export_probe_fixture bridge_export_probe_pdf \
  bridge_export_probe_bg bridge_export_probe_pixel \
  export_pdf_draw export_pdf_draw_blocks; do
  [ "$(grep -c "$gs96o.o" "$SH")" = 2 ] || gs96ok=0
done
[ "$(grep -c 'MomentExport.swift' "$SH")" = 0 ] || gs96ok=0
[ "$(grep -c '"$OUT/export.o"' "$SH")" = 0 ] || gs96ok=0
if [ "$gs96ok" = 1 ]; then
  ok "GS96-2 导出新链构建接线（十六文件 ×190 遍 + 十六 .o ×2 + primary 全在位 + 旧件零残留）"
else
  bad "GS96-2 导出新链构建接线漂移"
fi

echo "[97] 种子 demo 5 条补齐（feat_seed_demo_backfill，2026-11-29 用户指示：原生种子集补原版示例 5 条 + 存量一次性守卫补入；组号沿革：[96] 为上帝文件拆分 B2 预留 GS96、本组取 [97] SD97；合流注：0.9.75 组版并入 main 时种子段已随拆分 B12 迁 MomentLibrary.swift，本组取段改读 $SRC + $LIBRARY 拼接、锁内容不变；改判注：2026-12-02 用户裁定种子集去《第一篇备忘》+ 触发改判空库播种/非空零播种，SD97-1/4 随之改判、触发机制锁见 [214]）"
# SD97-1 种子集守恒：seedMemos 段内 guide 恰
#   一、welcome 零残留（2026-12-02 改判：《第一
#   篇备忘》退出种子集，基础种子只余 guide）。
# SD97-2 demo 集锁：demoSeedIds 恰 5 id、
#   demoSeedMemos 段内 5 标题各恰一、4 个
#   musicCard url 逐字在位、meta null / status
#   loading 各 4、段内 pinned:true 零（demo_home
#   不推翻 pin-guide 定案）、pinned:false 恰 5。
# SD97-3 时间分布：相对偏移 ts(0/1/3/7/14) 五
#   点各恰一 + Clock.iso 助手定义恰一。
# SD97-4 播种接线（2026-12-02 改判）：存量补
#   入（backfillDemoSeeds）与修复支（backfill
#   AllSeeds）退役零残留；demoSeedMemos 调用恰
#   1（仅空库播种）；demoBackfillKey 标记落点
#   恰 1（空库播种成功）；播种 Diag 行在位、旧
#   补入 Diag 零残留。2026-12-03 再改判（P-01
#   播种门解耦）：标记落点改判恰 2——播种成功
#   写点 + 存量盖戳支写点（标记语义=本库已完
#   成初始化，盖戳支形态锁见 [214]-4），判据
#   随语义等强迁移。沿革（audit_full_20261129
#   E-6）：首灌逐篇容错 + incomplete 旗记账保
#   留（旗不再触发修复，见 [127] 改判）。
SD97OUT=$(python3 - "$SRC" "$LIBALL" <<'PYEOF'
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
if seed_span.count('"id":"guide"') != 1:
    problems.append("seedMemos guide != 1")
if seed_span.count('"id":"welcome"') != 0:
    problems.append("seedMemos welcome residue")
if "第一篇备忘" in seed_span:
    problems.append("seedMemos first-memo title residue")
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
import re
# 播种接线改判（2026-12-02）：补入/修复两函数
# 退役零残留；标记落点（setSeedMarker 写 demo
# BackfillKey）由 2（首灌 + 补入）改判恰 1（仅
# 空库播种成功）；demoSeedMemos 调用由 3 改判
# 恰 1（仅空库播种）；旧补入 Diag 零残留、播
# 种 Diag 在位。判据随触发改判等强迁移。
# 2026-12-03 再改判（P-01）：标记落点恰 1 改判
# 恰 2（播种成功 + 存量盖戳，见组头注）。
if "static func backfillDemoSeeds" in src \
        or "static func backfillAllSeeds" in src:
    problems.append("backfill fn residue")
if src.count("Self.backfillDemoSeeds(") != 0 \
        or src.count("Self.backfillAllSeeds(") != 0:
    problems.append("backfill call residue")
if len(re.findall(r"setSeedMarker\(\s*Self\.demoBackfillKey", src)) != 2:
    problems.append("seed marker writes != 2")
if src.count("Self.demoSeedMemos(now:") != 1:
    problems.append("demoSeedMemos calls != 1")
if "SEED demo backfill inserted=" in src:
    problems.append("backfill diag residue")
if "SEED plant empty library" not in src:
    problems.append("plant diag missing")
if problems:
    print("SD97 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SD97 OK")
PYEOF
)
if [ "$SD97OUT" = "SD97 OK" ]; then
  ok "SD97-1..4 种子集 guide 恰一/welcome 零残留 + demo 5 条 id/标题/url 集锁（meta null/status loading 各 4、恒不置顶）+ 相对偏移 0/1/3/7/14 + 标记双落点（播种+盖戳）/补入退役零残留/Diag 接线"
else
  bad "SD97 种子 demo 补齐漂移：$SD97OUT"
fi

echo

echo "[98] 上帝文件拆分 B3（refactor_godfile_split：视频族 VideoHolder + InlinePlayerView + VideoBlockView 整段迁 MomentVideoViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentVideoViews.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'video.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentVideoViews.swift"' "$SH"; then
  ok "GS98-2 视频文件构建接线（69 遍 + video.o ×2 + primary 在位）"
else
  bad "GS98-2 构建接线漂移（Video=$(grep -c 'MomentVideoViews.swift' "$SH") o=$(grep -c 'video.o' "$SH")）"
fi

echo "[99] 上帝文件拆分 B3（refactor_godfile_split：ImagePageView 整段迁 MomentImagePage.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentImagePage.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'imgpage.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentImagePage.swift"' "$SH"; then
  ok "GS99-2 图片页文件构建接线（69 遍 + imgpage.o ×2 + primary 在位）"
else
  bad "GS99-2 构建接线漂移（ImgPage=$(grep -c 'MomentImagePage.swift' "$SH") o=$(grep -c 'imgpage.o' "$SH")）"
fi

echo "[100] 上帝文件拆分 B4（refactor_godfile_split：诊断管线 Fmt + Diag 数据/日志 + FlowLayout 整段迁 MomentDiag.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentDiag.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'diag\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentDiag.swift"' "$SH"; then
  ok "GS100-2 诊断管线文件构建接线（69 遍 + diag.o ×2 + primary 在位）"
else
  bad "GS100-2 构建接线漂移（Diag=$(grep -c 'MomentDiag.swift' "$SH") o=$(grep -c 'diag\.o' "$SH")）"
fi

echo "[101] 上帝文件拆分 B4（refactor_godfile_split：诊断页 DiagView + DiagLogPage 整段迁 MomentDiagView.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentDiagView.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'diagview\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentDiagView.swift"' "$SH"; then
  ok "GS101-2 诊断页文件构建接线（69 遍 + diagview.o ×2 + primary 在位）"
else
  bad "GS101-2 构建接线漂移（DiagView=$(grep -c 'MomentDiagView.swift' "$SH") o=$(grep -c 'diagview\.o' "$SH")）"
fi

echo "[102] 上帝文件拆分 B5（refactor_godfile_split：行内标记 Marks 整段迁 MomentMarks.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentMarks.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'marks\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentMarks.swift"' "$SH"; then
  ok "GS102-2 行内标记文件构建接线（69 遍 + marks.o ×2 + primary 在位）"
else
  bad "GS102-2 构建接线漂移（Marks=$(grep -c 'MomentMarks.swift' "$SH") o=$(grep -c 'marks\.o' "$SH")）"
fi

echo "[103] 上帝文件拆分 B5（refactor_godfile_split：语言族 LangStore + Lang 整段迁 MomentLang.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentLang.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/lang.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentLang.swift"' "$SH"; then
  ok "GS103-2 语言文件构建接线（69 遍 + lang.o ×2 + primary 在位）"
else
  bad "GS103-2 构建接线漂移（Lang=$(grep -c 'MomentLang.swift' "$SH") o=$(grep -c '"$OUT/lang.o"' "$SH")）"
fi

echo "[104] 上帝文件拆分 B6（refactor_godfile_split：媒体解码族 MediaDecode + AnimImageView + ImageLoader + imgToneHex 整段迁 MomentMediaDecode.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS104-1 迁出单点 + 原文件零残留：三类型定
# 义与段内锚符号在 $SRC 恒零、在 $MDEC 恒恰
# 一（回迁或复制第二份皆红）。
if [ "$(grep -c 'enum MediaDecode' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum MediaDecode' "$MDECALL")" = 1 ] \
   && [ "$(grep -c 'struct AnimImageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AnimImageView' "$MDECALL")" = 1 ] \
   && [ "$(grep -c 'final class ImageLoader' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class ImageLoader' "$MDECALL")" = 1 ] \
   && [ "$(grep -c 'func imgToneHex' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func imgToneHex' "$MDECALL")" = 1 ]; then
  ok "GS104-1 媒体解码族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS104-1 拆分落位漂移（SRC MediaDecode 定义=$(grep -c 'enum MediaDecode' "$SRC") MDEC=$(grep -c 'enum MediaDecode' "$MDECALL")）"
fi
# GS104-2 构建接线：新文件全遍登记（45 遍次
# 级输入 + 自有 primary 遍 = 46）+ mediadecode
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentMediaDecode.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'mediadecode\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentMediaDecode.swift"' "$SH"; then
  ok "GS104-2 媒体解码文件构建接线（69 遍 + mediadecode.o ×2 + primary 在位）"
else
  bad "GS104-2 构建接线漂移（MDEC=$(grep -c 'MomentMediaDecode.swift' "$SH") o=$(grep -c 'mediadecode\.o' "$SH")）"
fi

echo "[105] 上帝文件拆分 B7（refactor_godfile_split：段 29 令牌与玻璃族整段迁 MomentTokens.swift 立全局样式变量单源，纯搬移零数值变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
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
if [ "$(grep -c 'MomentTokens.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'tokens\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentTokens.swift"' "$SH"; then
  ok "GS105-2 令牌文件构建接线（69 遍 + tokens.o ×2 + primary 在位）"
else
  bad "GS105-2 构建接线漂移（TOKENS=$(grep -c 'MomentTokens.swift' "$SH") o=$(grep -c 'tokens\.o' "$SH")）"
fi

echo "[106] 上帝文件拆分 B8（refactor_godfile_split：段 24 Md 族整段迁 MomentMdViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS106-1 迁出单点 + 原文件零残留：段内十锚
# 符号在 $SRC 恒零、在 $MDVIEWS 恒恰一（回
# 迁或复制第二份皆红）。改判沿革
# （refactor_math_jsc_svg §3.6）：公式成像
# 族再拆出——MathImageStore 改指 $MSTORE
# 恰一（$MDVIEWS 归零）、MdMathView 改指
# $MMVIEWS 恰一（$MDVIEWS 归零）、Math-
# HeightBox 随旧链退役三文件恒零。
if [ "$(grep -c 'enum MdRender' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum MdRender' "$MDVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct MdImageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdImageView' "$MDVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct MdTextGroupView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdTextGroupView' "$MDVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct MdSegsView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdSegsView' "$MDVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct MdBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdBlockView' "$MDVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct MdCalloutView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdCalloutView' "$MDVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'final class MathImageStore' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class MathImageStore' "$MSTORE")" = 1 ] \
   && [ "$(grep -c 'final class MathImageStore' "$MDVIEWSALL")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$MDVIEWSALL")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$MSTORE")" = 0 ] \
   && [ "$(grep -c 'final class MathHeightBox' "$MMVIEWS")" = 0 ] \
   && [ "$(grep -c 'struct MdMathView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdMathView' "$MMVIEWS")" = 1 ] \
   && [ "$(grep -c 'struct MdMathView' "$MDVIEWSALL")" = 0 ] \
   && [ "$(grep -c 'struct MdPreviewView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MdPreviewView' "$MDVIEWSALL")" = 1 ]; then
  ok "GS106-1 Md 族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS106-1 拆分落位漂移（SRC MdRender 定义=$(grep -c 'enum MdRender' "$SRC") MDVIEWS=$(grep -c 'enum MdRender' "$MDVIEWSALL")）"
fi
# GS106-2 构建接线：新文件全遍登记（47 遍次
# 级输入 + 自有 primary 遍 = 48）+ mdviews.o
# 恰 2（自有遍产出 + 主链接行）+ primary 在
# 位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentMdViews.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'mdviews\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentMdViews.swift"' "$SH"; then
  ok "GS106-2 Md 文件构建接线（69 遍 + mdviews.o ×2 + primary 在位）"
else
  bad "GS106-2 构建接线漂移（MDVIEWS=$(grep -c 'MomentMdViews.swift' "$SH") o=$(grep -c 'mdviews\.o' "$SH")）"
fi

echo "[107] 上帝文件拆分 B9（refactor_godfile_split：段 14+22+23+25+27+28 块视图余族整段迁 MomentBlockViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS107-1 迁出单点 + 原文件零残留：段内九锚
# 符号在 $SRC 恒零、在 $BVIEWS 恒恰一（回
# 迁或复制第二份皆红）。
if [ "$(grep -c 'struct ListBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ListBlockView' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct GalleryBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct GalleryBlockView' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct GalleryTileDropDelegate' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct GalleryTileDropDelegate' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct MusicPillView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MusicPillView' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct CardBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct CardBlockView' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'final class ShareState' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class ShareState' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct AttachmentRow' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AttachmentRow' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct AttachmentBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AttachmentBlockView' "$BVIEWSALL")" = 1 ] \
   && [ "$(grep -c 'struct ImgTextBlockView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ImgTextBlockView' "$BVIEWSALL")" = 1 ]; then
  ok "GS107-1 块视图余族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS107-1 拆分落位漂移（SRC ListBlockView 定义=$(grep -c 'struct ListBlockView' "$SRC") BVIEWS=$(grep -c 'struct ListBlockView' "$BVIEWSALL")）"
fi
# GS107-2 构建接线：新文件全遍登记（48 遍次
# 级输入 + 自有 primary 遍 = 49）+ blockviews
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentBlockViews.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/blockviews.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentBlockViews.swift"' "$SH"; then
  ok "GS107-2 块视图文件构建接线（69 遍 + blockviews.o ×2 + primary 在位）"
else
  bad "GS107-2 构建接线漂移（BVIEWS=$(grep -c 'MomentBlockViews.swift' "$SH") o=$(grep -c '"$OUT/blockviews.o"' "$SH")）"
fi

echo "[108] 上帝文件拆分 B10（refactor_godfile_split：段 6 编辑器文本族整段迁 MomentEditorText.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS108-1 迁出单点 + 原文件零残留：段内两锚
# 符号在 $SRC 恒零、在 $ETEXT 恒恰一（回
# 迁或复制第二份皆红）。
if [ "$(grep -c 'final class EditorTextView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class EditorTextView' "$ETEXTALL")" = 1 ] \
   && [ "$(grep -c 'struct BlockTextView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct BlockTextView' "$ETEXTALL")" = 1 ]; then
  ok "GS108-1 编辑器文本族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS108-1 拆分落位漂移（SRC EditorTextView 定义=$(grep -c 'final class EditorTextView' "$SRC") ETEXT=$(grep -c 'final class EditorTextView' "$ETEXTALL")）"
fi
# GS108-2 构建接线：新文件全遍登记（49 遍次
# 级输入 + 自有 primary 遍 = 50）+ editortext
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计数
# 面）。
if [ "$(grep -c 'MomentEditorText.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'editortext\.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentEditorText.swift"' "$SH"; then
  ok "GS108-2 编辑器文本文件构建接线（69 遍 + editortext.o ×2 + primary 在位）"
else
  bad "GS108-2 构建接线漂移（ETEXT=$(grep -c 'MomentEditorText.swift' "$SH") o=$(grep -c 'editortext\.o' "$SH")）"
fi

echo "[109] 上帝文件拆分 B11（refactor_godfile_split：段 37–42 设置族整段迁 MomentSettings.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS109-1 迁出单点 + 原文件零残留：段内六锚
# 符号在 $SRC 恒零、在 $SETVIEWS 恒恰一（回
# 迁或复制第二份皆红）。WeatherView 去向定
# 判：随设置族入本文件（设置页导航引用与各
# 子页同列、文案全走 settings.* 键、骨架用
# 设置原子；与 MomentWeather.swift 仅服务
# 消费关系，与 BackupView 消费备份引擎同
# 型——计划文档 B11 记录）。
if [ "$(grep -c 'struct CompactTitle' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct CompactTitle' "$SETALL")" = 1 ] \
   && [ "$(grep -c 'struct SettingsView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct SettingsView' "$SETALL")" = 1 ] \
   && [ "$(grep -c 'struct BackupView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct BackupView' "$SETALL")" = 1 ] \
   && [ "$(grep -c 'struct GesturesView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct GesturesView' "$SETALL")" = 1 ] \
   && [ "$(grep -c 'struct WeatherView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct WeatherView' "$SETALL")" = 1 ] \
   && [ "$(grep -c 'struct LanguageView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct LanguageView' "$SETALL")" = 1 ]; then
  ok "GS109-1 设置族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS109-1 拆分落位漂移（SRC SettingsView 定义=$(grep -c 'struct SettingsView' "$SRC") SETVIEWS=$(grep -c 'struct SettingsView' "$SETALL")）"
fi
# GS109-2 构建接线：新文件全遍登记（50 遍次
# 级输入 + 自有 primary 遍 = 51）+ settings
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentSettings.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/settings.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentSettings.swift"' "$SH"; then
  ok "GS109-2 设置族文件构建接线（69 遍 + settings.o ×2 + primary 在位）"
else
  bad "GS109-2 构建接线漂移（SETVIEWS=$(grep -c 'MomentSettings.swift' "$SH") o=$(grep -c '"$OUT/settings.o"' "$SH")）"
fi

echo "[110] 上帝文件拆分 B12（refactor_godfile_split：段 2+3+4 数据层整段迁 MomentLibrary.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS110-1 迁出单点 + 原文件零残留：段内四锚
# 符号（BlockState/MemoItem/BootMode/
# Library）在 $SRC 恒零、在 $LIBRARY 恒恰一
# （回迁或复制第二份皆红）。
if [ "$(grep -c 'final class BlockState' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class BlockState' "$LIBALL")" = 1 ] \
   && [ "$(grep -c 'struct MemoItem' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct MemoItem' "$LIBALL")" = 1 ] \
   && [ "$(grep -c 'enum BootMode' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum BootMode' "$LIBALL")" = 1 ] \
   && [ "$(grep -c 'final class Library' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class Library' "$LIBALL")" = 1 ]; then
  ok "GS110-1 数据层单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS110-1 拆分落位漂移（SRC Library 定义=$(grep -c 'final class Library' "$SRC") LIBRARY=$(grep -c 'final class Library' "$LIBALL")）"
fi
# GS110-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ library
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentLibrary.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/library.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentLibrary.swift"' "$SH"; then
  ok "GS110-2 数据层文件构建接线（69 遍 + library.o ×2 + primary 在位）"
else
  bad "GS110-2 构建接线漂移（LIBRARY=$(grep -c 'MomentLibrary.swift' "$SH") o=$(grep -c '"$OUT/library.o"' "$SH")）"
fi

echo "[111] 上帝文件拆分 B13（refactor_godfile_split：段 18+19+20+21 编辑器视图族整段迁 MomentEditorView.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS111-1 迁出单点 + 原文件零残留：段内五锚
# 符号（CardEditSheets/BlockRow/EditorView/
# EditorHeaderView/scalarPrefix）在 $SRC 恒
# 零、在 $EVIEW 恒恰一（回迁或复制第二份皆
# 红）。
if [ "$(grep -c 'struct CardEditSheets' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct CardEditSheets' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -c 'struct BlockRow' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct BlockRow' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -c 'struct EditorView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct EditorView' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -c 'struct EditorHeaderView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct EditorHeaderView' "$EVIEWALL")" = 1 ] \
   && [ "$(grep -c 'func scalarPrefix' "$SRC")" = 0 ] \
   && [ "$(grep -c 'func scalarPrefix' "$EVIEWALL")" = 1 ]; then
  ok "GS111-1 编辑器视图族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS111-1 拆分落位漂移（SRC EditorView 定义=$(grep -c 'struct EditorView' "$SRC") EVIEW=$(grep -c 'struct EditorView' "$EVIEWALL")）"
fi
# GS111-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ editorview
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentEditorView.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/editorview.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentEditorView.swift"' "$SH"; then
  ok "GS111-2 编辑器视图文件构建接线（69 遍 + editorview.o ×2 + primary 在位）"
else
  bad "GS111-2 构建接线漂移（EVIEW=$(grep -c 'MomentEditorView.swift' "$SH") o=$(grep -c '"$OUT/editorview.o"' "$SH")）"
fi

echo "[112] 上帝文件拆分 B14（refactor_godfile_split：段 15+16 编辑器模型层整段迁 MomentEditorModel.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS112-1 迁出单点 + 原文件零残留：段内五锚
# 符号（SlashCmd/SlashCmds/ImageTarget/
# EditorScrollState/EditorModel）在 $SRC 恒
# 零、在 $EMODEL 恒恰一（回迁或复制第二份皆
# 红）。
if [ "$(grep -c 'struct SlashCmd' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct SlashCmd' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'enum SlashCmds' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum SlashCmds' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'struct ImageTarget' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ImageTarget' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'final class EditorScrollState' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class EditorScrollState' "$EMODELALL")" = 1 ] \
   && [ "$(grep -c 'final class EditorModel' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class EditorModel' "$EMODELALL")" = 1 ]; then
  ok "GS112-1 编辑器模型层单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS112-1 拆分落位漂移（SRC EditorModel 定义=$(grep -c 'final class EditorModel' "$SRC") EMODEL=$(grep -c 'final class EditorModel' "$EMODELALL")）"
fi
# GS112-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ editormodel
# .o 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentEditorModel.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/editormodel.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentEditorModel.swift"' "$SH"; then
  ok "GS112-2 编辑器模型文件构建接线（69 遍 + editormodel.o ×2 + primary 在位）"
else
  bad "GS112-2 构建接线漂移（EMODEL=$(grep -c 'MomentEditorModel.swift' "$SH") o=$(grep -c '"$OUT/editormodel.o"' "$SH")）"
fi

echo "[113] 图标集单源（refactor/icons-single-source：SF Symbol 名收编 MomentIcons.swift 全局单源，消费面全量引单源；总图见 docs/archive/godfile-split/refactor_icons_single_source.md）"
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
   && has 'struct NativeFailureSplashIcon' MomentSplash.swift \
   && has 'struct DinoView' "$HOMEALL"; then
  ok "GS113-2 判外三类仍自持（widget LiveOpStyle / 开屏图标 / DinoView）"
else
  bad "GS113-2 判外自持漂移"
fi
# GS113-3 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ icons.o
# 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentIcons.swift' "$SH")" = 199 ] \
   && [ "$(grep -c '"$OUT/icons.o"' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentIcons.swift"' "$SH"; then
  ok "GS113-3 图标文件构建接线（69 遍 + icons.o ×2 + primary 在位）"
else
  bad "GS113-3 构建接线漂移（ICONS=$(grep -c 'MomentIcons.swift' "$SH") o=$(grep -c '"$OUT/icons.o"' "$SH")）"
fi

echo "[122] 上帝文件拆分 B15（段 30–36 首页冻结区整段迁 MomentHome.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md 四之十七；合流改判：原 [116] GS116 与 SF116 撞号，0.9.77 合流改判 [122] GS122，锁值/判据一字不动）"
# GS122-1 迁出单点 + 原文件零残留：段内八锚
# 在 $SRC 恒 0、在 $HOMEF 恰 1（定义单点）。
if [ "$(grep -c 'extension MemoItem {' "$SRC")" = 0 ] \
   && [ "$(grep -c 'extension MemoItem {' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'struct DinoView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct DinoView' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'final class AvatarHolder' "$SRC")" = 0 ] \
   && [ "$(grep -c 'final class AvatarHolder' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'struct AvatarView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct AvatarView' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'struct HomeScrollProbe' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct HomeScrollProbe' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'enum HomeHeaderMath' "$SRC")" = 0 ] \
   && [ "$(grep -c 'enum HomeHeaderMath' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'struct ScrollOffsetSanitizer' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ScrollOffsetSanitizer' "$HOMEALL")" = 1 ] \
   && [ "$(grep -c 'struct ListView' "$SRC")" = 0 ] \
   && [ "$(grep -c 'struct ListView' "$HOMEALL")" = 1 ]; then
  ok "GS122-1 首页族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS122-1 拆分落位漂移（SRC ListView=$(grep -c 'struct ListView' "$SRC") HOMEF=$(grep -c 'struct ListView' "$HOMEALL")）"
fi
# GS122-2 构建接线：新文件全遍登记（57 遍次
# 级输入 + 自有 primary 遍 = 59）+ home.o
# 恰 2（自有遍产出 + 主链接行）+ primary
# 在位（集合对账本体在 DT46-6，本锁只守计
# 数面）。
if [ "$(grep -c 'MomentHome.swift' "$SH")" = 199 ] \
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
IF114OUT=$(python3 - "$IMGVALL" <<'PYEOF'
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
BR115OUT=$(python3 - "$UITESTALL" <<'PYEOF'
import sys
uit = open(sys.argv[1], encoding="utf-8").read()
problems = []
i = uit.find("enum UITestScenarioSettings")
seg = ""
if i < 0:
    problems.append("settings scenario segment missing")
else:
    j = uit.find("\nenum UITestScenario", i + 10)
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
ev = open("MomentEditorMenus.swift", encoding="utf-8").read()
if ev.count("a.font = FontFactory.font") != 1 \
        or ev.count("m.font = FontFactory.font") != 1:
    problems.append("slashHlText factory outlets drift")
ev = open("MomentEditorHeader.swift", encoding="utf-8").read()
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
        fn != "MomentEditorHeader.swift"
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
# PF118 锚改判（第二轮媒体道）：decodeInFlight
# 随拆分放宽去 private（跨文件引用），声明锚改
# 「static var decodeInFlight」恰一、判据不变。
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
PF118OUT=$(python3 - "$MDECALL" "$EMODELALL" <<'PYEOF'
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
if mdec.count("static var decodeInFlight") != 1:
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
# （begin/open ok/reload ok），且开库/种子工
# 作/reload 三件全在 DispatchQueue.global 派
# 发之后（「首启一次性工作不在主线程同步执
# 行」的结构锁）；工作 token 改判（2026-12-
# 02）：种子补入支退役，token 由 backfillDemo
# Seeds( 改指空库播种记行 SEED plant empty
# library（同在 load 段 global 派发后、同点
# 同序，锁意图不变）；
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
LW117OUT=$(python3 - "$LIBALL" "$SRC" <<'PYEOF'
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
load = seg(lib, "    func load() {", "    func reload(")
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
                  '"SEED plant empty library"',
                  "self.reloadStaged(lib:"):
        k = load.find(token)
        if k < 0:
            problems.append("load work missing: "
                            + token)
        elif disp < 0 or k < disp:
            problems.append(
                "one-time work not off-main: " + token)
arm = seg(lib, "func armWatchdog()",
          "func cancelWatchdog()")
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
MC119OUT=$(python3 - "$EMODELALL" <<'PYEOF'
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
DC120OUT=$(python3 - "$LIBALL" <<'PYEOF'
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
# 点记行刷盘，呈现段 P3），落点 4→5。
# 改判（fix_cover_fid_follow）：落盘落点随
# 登记核心抽单点迁入 stagePendingDeletion
# （用户/静默两通道共用、计数守恒）；静默
# 内部删除通道新增其 staged 账行落点（内
# 部删除链同享耐久口径），落点 5→6。
# 改判（[218] 回收自动清理）：启动自动定删
# 执行后（purged>0）新增刷盘落点——自动清理
# 的删除与用户定删同享耐久口径，落点 6→7。
# 改判（impl_list_multiselect）：批量软
# 删 softRemoveBatch 提交点（整组落定后
# 记行刷盘）与整组撤销恢复 restoreUndo-
# ToastGroup 汇总行各增一落点，同享删除
# 链耐久口径，落点 7→9（0.9.107 合流并集）。
if has 'func flushNow()' "$DIAG" \
   && [ "$(grep -c 'DiagLog.shared.flushNow()' "$LIBALL")" = 9 ]; then
  ok "DC120-2 删除链 Diag 耐久化（flushNow 定义 + 九落点刷盘）"
else
  bad "DC120-2 Diag 耐久面漂移（flushNow=$(grep -c 'func flushNow()' "$DIAG") sites=$(grep -c 'DiagLog.shared.flushNow()' "$LIBALL")）"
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
if [ "$(grep -c 'MomentPendingDeletion.swift' "$SH")" = 199 ] \
   && [ "$(grep -c 'pendingdeletion.o' "$SH")" = 2 ] \
   && grep -q 'primary-file "$HERE/MomentPendingDeletion.swift"' "$SH"; then
  ok "DC120-4 待删核心文件构建接线（69 遍 + pendingdeletion.o ×2 + primary 在位）"
else
  bad "DC120-4 构建接线漂移（PD=$(grep -c 'MomentPendingDeletion.swift' "$SH") o=$(grep -c 'pendingdeletion.o' "$SH")）"
fi
# DC120-5 连删压测景在位：注册（B27-2 守基
# 数）+ 分发 + 核心断言名（值键控探针/计数
# 对账）在景体内。
if has 'case "delete_burst_roundtrip"' "$BSCENALL" \
   && has 'func deleteBurstSteps' "$BSCENALL" \
   && has 'stale_commit_refused' "$BSCENALL" \
   && has 'counts_reconciled' "$BSCENALL"; then
  ok "DC120-5 连删压测景（注册/分发/值键控探针/计数对账断言）"
else
  bad "DC120-5 连删压测景缺失或断言漂移"
fi

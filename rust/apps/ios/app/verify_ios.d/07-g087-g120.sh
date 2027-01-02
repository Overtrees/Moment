# verify_ios 分段 07：组 [87] 至 [120]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[87] 桥验收遗留四项（fix_bridge_verify_followups，0.9.71 装机验收定性批）"
# BF87-1 image.item 地标域分键（python 普查）：
# EDT-63 step4 全 none 定性 = 注册键被全部ItemImageView 调用点共用、封面与瓦面同 fid夺键/悬空。
# 本锁钉结构：anchorScope 声明与用点改回裸键或新增无域调用点即红（负对照
BF87AOUT=$(python3 - "$SRC" "$BVIEWSALL" "$HOMEALL" "$IMGVALL" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read() \
    + open(sys.argv[3], encoding="utf-8").read() \
    + open(sys.argv[4], encoding="utf-8").read()
problems = []
if 'var anchorScope: String = ""' not in src:
    problems.append("anchorScope decl missing")
if 'anchorScope + ":"' not in src:
    problems.append("scoped instance composition missing")
_scopes = re.findall(r'anchorScope: "([^"]+)"', src)
if src.count("ItemImageView(") != len(_scopes) + 1 \
        or sorted(_scopes) != ["att", "cover", "cover", "link"]:
    problems.append(
        "ItemImageView call census %d scopes %s"
        % (src.count("ItemImageView("), sorted(_scopes)))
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
# EDT-66 进入前滚行入视口（ensureVisible 在enter 内先于 pickup）+ exclusive actual
# 随实测生成（硬编码字面零残留）；settings 桥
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
# DV90 口径：复合卡（图文卡/图文行/链接·音乐卡）无图态（空/加载/失败/骨架）在既有接缝裁切点恒挂 0.5
# 发丝线、供色走分隔线令牌 T.borderSoft单点；成图态无线（以图边为界，Web 现行同式）。不在射程：seam
# 声明只许出现在三复合面。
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
        and card.count(".fill(T.borderSoft)")
        == card.count("RoundedRectangle(cornerRadius: 6)")
        + card.count(".overlay(alignment: .bottom)")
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
# HB91-1 字重两档改判（feat_font_weight_system_two_grade，2026-11-29，
# 用户裁定全局字重只留系统正常/粗体两档、supersede 本组原 650 定为文本字形高的 1.43
# 倍（用户实报「文本比图标小」）；裁定改判图标与同面文本同恒等式：定义体恰为同面文本喂点名、
# 各恰不变。判据强度不变——喂点漂移（回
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
# 12 处 .system .bold 直填随粗体单源收口改走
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
# 改判（2026-12-09 Duo 竖栏批）：竖栏搜索钮 searchIconOut 粗体出口 +1，22→23。
_bold_sizes = {}
for _m in re.finditer(r"FontFactory\.font\(", both):
    _win = both[_m.start():_m.start() + 160]
    if "weight: .bold" not in _win:
        continue
    _sm = re.search(r"size:\s*([^,]+),", _win)
    _k = _sm.group(1).strip() if _sm else "?"
    _bold_sizes[_k] = _bold_sizes.get(_k, 0) + 1
# 改判血统（2026-12-31 cardLayout v2）：卡标题 f14 粗体出口随文区组件迁
# MomentCardLayout CardTextBlockView（titleSize 形参），普查面内 f14 3→2；
# 迁出面以正文调用点 titleSize: f14 在位钉住（下方），粗体档由 BS186 出口账守。
_bold_want = {"f16": 7, "groupFontSize": 4, "f13": 3, "f14": 2,
              "f12": 2, "size * titleFontScale": 1,
              "metrics.iconSize": 1, "railSearchIcon": 1,
              "searchIconOut": 1, "searchIconIn": 1}
if _bold_sizes != _bold_want:
    problems.append("factory bold faces drift %s" % _bold_sizes)
for anchor, want in (
        ("size: searchIconIn,", 1),
        ("size: searchIconOut,", 1),
        ("size: railSearchIcon,", 1),
        ("size: f16,", 7),
        ("size: f13,", 3),
        ("size: f14,", 2),
        ("size: size * titleFontScale,", 1)):
    if bold_outlets(both, anchor) != want:
        problems.append(
            "factory bold face drift: %s" % anchor)
if bviews.count("titleSize: f14,") < 1:
    problems.append("card title f14 callsite missing")
if src.count("T.glassLabelAccent") < 3:
    problems.append("chip accent consumers < 3")
if src.count("FontFactory.scaledSize(18, style: .subheadline)") != 0:
    problems.append("searchIconIn 18 literal resurrected")
if src.count("FontFactory.scaledSize(20, style: .body)") != 0:
    problems.append("searchIconOut 20 literal resurrected")
m = re.search(r"private var searchIconIn: CGFloat \{\s*([A-Za-z0-9_]+)\s*\}", src)
if not m or m.group(1) != "f15":
    problems.append("searchIconIn definition != f15 identity")
# 改判（2026-12-13 全页顶栏审计）：searchIconOut = groupFontSize×chromeScale 单点缩放。
if "groupFontSize * duo.chromeScale" not in src:
    problems.append("searchIconOut definition != groupFontSize*chromeScale")
if src.count("size: searchIconIn,") != 1:
    problems.append("searchIconIn consumer != 1")
if src.count("size: searchIconOut,") != 2:
    problems.append("searchIconOut consumer != 2")
if src.count("size: railSearchIcon,") != 1:
    problems.append("railSearchIcon consumer != 1")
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
# MC92-1/2 命令存储/合并单点/消费点（python取段）：merged 并集语义（步并集 + forceSafe取或、
# 无放松路径）、到期收口、三态 BRIDGEOPS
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
# MC92-3/4 门集与救援实装（python 集提取）：ops 门/两段集恰含 M3c 四件、preview/status不入 ops
# 门（read 级）、issue 入 dataWrite取幂等、受限集只收 open_readonly 一件；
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
# MC92-5/6 三景接线与续跑预期（python 取段）：注册↔分发恒等由 B27-10 守（crossRestart 集== resume
# 集），本条锁 M3c 具体面：三景步函数齐、续跑预期两处按景分判（modeflip 跨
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
# GS93-1 迁出单点 + 原文件零残留：类定义与段内锚符号在 $SRC 恒零、在 $WEATHER
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'final class WeatherService' =0 'func cityToCn' =0 'func invalidateAfterKeyChange' =0 \
   'kCLLocationAccuracyKilometer' =0 @f "$WEATHER" 'final class WeatherService' =1 'enum KeySource' =1; then
  ok "GS93-1 WeatherService 单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS93-1 拆分落位漂移（SRC 类定义=$(grep -c 'final class WeatherService' "$SRC") WEATHER=$(grep -c 'final class WeatherService' "$WEATHER")）"
fi
# GS93-2 构建接线：新文件全遍登记（36 遍次级输入 + 自有 primary 遍 = 37）+ weather.o
# 恰2（自有遍产出 + 主链接行）+ primary 在位。沿革：feat_text_size 新增 MomentTextSize全族收敛 199，
# 账见 release_0.9.123.md §二。测 200 据实改判，账见 release_0.9.123.md §二。
if census @f "$SH" '"$OUT/weather.o"' P; then
  ok "GS93-2 天气文件构建接线（weather.o 产出与链接双登记）"
else
  bad "GS93-2 构建接线漂移（Weather=$(grep -c 'MomentWeather.swift' "$SH") o=$(grep -c '"$OUT/weather.o"' "$SH")）"
fi

echo "[94] 字重两档普查锁（feat_font_weight_system_two_grade，用户 2026-11-29 裁定：全局字重只留跟随系统的正常/粗体两档、自定梯度退役；段提取走 python 计数、不入 [73] 棘轮存量）"
# FW94-1 中间档字面量普查：全 *.swift 中间档模式（semibold/heavy/black/light/thin/ultraLight
# 的weight: 与 .weight() 与 UIFont.Weight. 拼写 +weight650 + Weight(rawValue）恒零；
# weight:件名与搜索胶囊两图标的字重只许经 FontFactory内 weight: .bold + 段内 weight: 总数恒等级、
# 与两档互换裁定不符，改判直取粗体档；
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
bviews = texts.get("MomentAttachmentBlocks.swift", "")
a = bviews.find("struct AttachmentRow")
aseg = bviews[a:a + 4500] if a >= 0 else ""
if a < 0 or factory_bold_faces(aseg) != 1 \
        or aseg.count("weight:") != aseg.count("weight: .bold") + aseg.count("weight: .regular"):
    problems.append("att-name factory bold outlet drift (AttachmentRow)")
hsrc = texts.get("MomentHomeHeader.swift", "")
b = hsrc.find("private var searchCapsule")
bseg = hsrc[b:b + 6000] if b >= 0 else ""
if b < 0 or factory_bold_faces(bseg) != 2 \
        or bseg.count("weight:") != bseg.count("weight: .bold") + bseg.count("weight: .regular"):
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
# TS95-1 覆盖单点：textSizeOverride 的引用面只许 {工厂, 文字大小文件} 两文件；
# 写点setTextSizeOverride 定义恰一且体内落盘两写（档值/"system"）+ 有效类别合并式在位；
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
# 2026-12-27 改判：文字大小行归界面视
# 觉页独立卡，设置根只留视觉入口行。
if stv.count("TextSizeRow()") != 0 \
        or ts.count("TextSizeRow()") != 1 \
        or '"settings.visual"' not in stv:
    problems.append("settings row anchor != 1")
if app.count("settings.font_size") != 0 \
        or app.count("settings.font_system_note") != 0:
    problems.append("old static row keys remain in app")
for anchor in ["SubpageTransition.perform",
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
# 2026-12-09 合流三新文件入册各增一遍：201→204；第五合流 DragLift primary 补登 +
# SZ216 拆两文件入册各增一遍：204→207；第六合流任务39 MomentMdFace 入册增一遍，207→208；第六合流 MomentIOS27 入册：208→209；子页大屏批 SubpageLayout 入册 + DuoRail 补登：209→211。
if sh.count("MomentTextSize.swift") != sh.count("MomentApp.swift"):  # 全遍登记恒等：每文件提及数与主文件同遍（B16-1b 集合恒等同口径）
    problems.append("build passes drift vs MomentApp.swift")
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
  ok "TS95-1..7 覆盖单点（引用面两文件/写点恰一/落盘两写）+ 宿主 trait 同步（1+2）+ 阶梯 7 档守恒 + 设置行落点与三接线 + 控件零派生（高钉 58）+ 五语 11 键 + 构建 217 遍"
else
  bad "TS95 文字大小 App 档漂移：$TS95OUT"
fi

echo "[96] 上帝文件拆分 B2（refactor_godfile_split：导出族 PdfMaker + ExportGen 整段迁 MomentExport.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS96-1 改判（2026-12-03 导出整链重写）：旧 ExportGen 整链退役——全仓零残留（定义与引用皆零）；
# PdfMaker 迁 MomentExportPdf.swift 恰一、$SRC 恒零；新链生成器四点各恰
if census @f "$SRC" 'final class PdfMaker' =0 'PDF make nav failed' =0 @f "$EXPORT" 'final class PdfMaker' \
   =1 @f "$EXCTX" 'enum ExportContextBuilder' =1 @f "$EXSTYLES" 'enum ExportTheme' =1 @f "$EXHTML" \
   'enum ExportHtml' =1 @f "$EXMD" 'enum ExportMarkdown' =1 @f "$EMODELALL" 'func exportFile(format:' =1 \
   'func exportHTMLShare(' =1 'func exportPDF(completion:' =1 'func shareCardImage(' =1 \
   && [ "$(cntF 'ExportContextBuilder.build(editor: self)' "$EMODELALL")" -eq $(( $(cntF 'func exportFile(format:' "$EMODELALL") + $(cntF 'func exportHTMLShare(' "$EMODELALL") + $(cntF 'func exportPDF(completion:' "$EMODELALL") + $(cntF 'func shareCardImage(' "$EMODELALL") )) ] \
   && [ "$(grep -h 'ExportGen' *.swift | wc -l | tr -d ' ')" = 0 ]; then
  ok "GS96-1 导出整链落位（ExportGen 零残留 + PdfMaker/新链四点恰一 + 入口上下文四处（任务25 增 exportHTMLShare、2026-12-26 内容卡图片双载增 shareCardImage））"
else
  bad "GS96-1 导出整链落位漂移（PdfMaker EXPORT=$(grep -c 'final class PdfMaker' "$EXPORT") ExportGen=$(grep -h 'ExportGen' *.swift | wc -l | tr -d ' ')）"
fi
# GS96-2 改判（2026-12-03）：新链十文件全遍登记（各 171 = 171 遍全登记）+ 各 .o 恰 2（自有遍产出 +
# 主链接行）+ primary 各在位+ 旧文件与其 .o 零残留（集合对账本体在集恒等）。列对方文件保 DT46-6
# 输入集恒等（同
# GS96-2 十八文件全遍登记/.o 恰 2/primary 在位归
# B16-1b 构建名单集合恒等普查（[16]）；此处只留旧文件与其 .o 零残留。
if census @f "$SH" 'MomentExport.swift' =0 '"$OUT/export.o"' =0; then
  ok "GS96-2 导出新链构建接线（十八文件 ×217 遍 + 十八 .o ×2 + primary 全在位 + 旧件零残留）"
else
  bad "GS96-2 导出新链构建接线漂移"
fi

echo "[97] 种子 demo 5 条补齐（feat_seed_demo_backfill，2026-11-29 用户指示：原生种子集补原版示例 5 条 + 存量一次性守卫补入；组号沿革：[96] 为上帝文件拆分 B2 预留 GS96、本组取 [97] SD97；合流注：0.9.75 组版并入 main 时种子段已随拆分 B12 迁 MomentLibrary.swift，本组取段改读 $SRC + $LIBRARY 拼接、锁内容不变；改判注：2026-12-02 用户裁定种子集去《第一篇备忘》+ 触发改判空库播种/非空零播种，SD97-1/4 随之改判、触发机制锁见 [214]）"
# SD97-1 种子集守恒：seedMemos 段内 guide 恰
#  一、welcome 零残留（2026-12-02 改判：《第一
#  篇备忘》退出种子集，基础种子只余 guide）。
# SD97-2 demo 集锁：demoSeedIds 恰 5 id、
#  成初始化，盖戳支形态锁见 [214]-4），判据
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
# 改判（2026-12-31 fix_qq_card_url_extract）：
# dm3 种子链由已过期 QQ 分享短链换标准长链
# songDetail/MID，断言随种子改判、等强迁移。
for url in ["https://y.qq.com/n/ryqq/songDetail/002UCKuk0dYPns",
            "https://music.apple.com/cn/album/%E6%9C%88%E4%BA%AE%E4%BB%A3%E8%A1%A8%E8%B0%81%E7%9A%84%E5%BF%83/914664926?i=914664941",
            "https://163cn.tv/7ceoWN8",
            "https://open.spotify.com/track/7npPPrZEDmeHMk6mxvIeFa?si=zp0-QuSsTBWvhaGVKVUfjg"]:
    if demo.count(url) != 1:
        problems.append("music url missing %s" % url[:40])
if demo.count('"meta":null') != demo.count('"status":"loading"'):
    problems.append("meta null / status loading pair drift")
if demo.count('"pinned":true') != 0:
    problems.append("demo pinned true present")
_demo_ids = ["demo_exhibit", "demo_home", "demo_tools",
             "demo_book", "demo_music"]
if demo.count('"pinned":false') != len(_demo_ids) \
        or any(ids_span.count('"%s"' % d) != 1 for d in _demo_ids):
    problems.append("demo pinned false / demoSeedIds drift")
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
# 种 Diag 在位。判据随触发改判等强迁移。
if "static func backfillDemoSeeds" in src \
        or "static func backfillAllSeeds" in src:
    problems.append("backfill fn residue")
if src.count("Self.backfillDemoSeeds(") != 0 \
        or src.count("Self.backfillAllSeeds(") != 0:
    problems.append("backfill call residue")
if len(re.findall(r"setSeedMarker\(\s*Self\.demoBackfillKey", src)) != 2:
    problems.append("seed marker writes != 2")
# 改判（2026-12-09，4d3d1781 种子全集常规粗体）：
# demoSeedMemos 调用恰 2——空库播种 1 + 存量刷新
# refreshDemoSeeds 内 1（未改动篇原地换新 doc，
# 非补入回潮）；两落点逐个点名锁，第三调用即红。
if src.count("Self.demoSeedMemos(now:") != 2:
    problems.append("demoSeedMemos calls != 2")
_refresh = seg(src, "static func refreshDemoSeeds")
if _refresh.count("Self.demoSeedMemos(now:") != 1:
    problems.append("refreshDemoSeeds demo call != 1")
if "SEED demo backfill inserted=" in src:
    problems.append("backfill diag residue")
if "SEED plant empty library" not in src:
    problems.append("plant diag missing")
# SD97-5 块混搭种子篇（feat_seed_mix_note，
# 2026-12-09 纳入种子集）：mixSeedMemo 恰一篇
# demo_mix/标题/mx1..mx13 全集、恒不置顶；
# 追加判定四态与执行面/加载接线/Diag 在位，
# 标记键与 Web seedMixAppended 双桥同名族。
mix = seg(src, "static func mixSeedMemo")
if mix.count('"id":"demo_mix"') != 1:
    problems.append("mix id != 1")
if mix.count("周末小旅行计划") != 1:
    problems.append("mix title != 1")
for i in range(1, 14):
    if mix.count('"id":"mx%d"' % i) != 1:
        problems.append("mix block mx%d != 1" % i)
if mix.count('"pinned":false') != 1 \
        or mix.count('"pinned":true') != 0:
    problems.append("mix pinned drift")
if src.count('mixAppendKey = "moment_seed_mix_v1"') != 1:
    problems.append("mixAppendKey != 1")
verdict = seg(src, "static func mixAppendVerdict")
for state in ['"settled"', '"empty"', '"present"', '"append"']:
    if state not in verdict:
        problems.append("mix verdict missing %s" % state)
if src.count("Self.appendMixSeed(") != 1:
    problems.append("appendMixSeed calls != 1")
_mix_forms = ["for m in [Self.mixSeedMemo(now:",
              "json: Self.mixSeedMemo(now:",
              "in: Self.mixSeedMemo(now:"]
if src.count("Self.mixSeedMemo(now:") != sum(src.count(x) for x in _mix_forms) \
        or any(x not in src for x in _mix_forms):
    problems.append("mixSeedMemo calls drift")
if "SEED mix append state=" not in src:
    problems.append("mix diag missing")
# SD97-6 同行混排种子篇（feat_seed_studio_note，
# 2026-12-11 纳入种子集）：studioSeedMemo 恰一
# 篇 demo_studio/标题/st1..st17 全集、恒不置
# 顶；同行原子三型（quote/callout/codeBlock）
# 在位；追加执行面/加载接线/Diag 在位，标记
# 键与 Web seedStudioAppended 双桥同名族。
studio = seg(src, "static func studioSeedMemo")
if studio.count('"id":"demo_studio"') != 1:
    problems.append("studio id != 1")
if studio.count("阳台小花园手记") != 1:
    problems.append("studio title != 1")
for i in range(1, 18):
    if studio.count('"id":"st%d"' % i) != 1:
        problems.append("studio block st%d != 1" % i)
for atom in ['"id":"st3q","type":"quote"',
             '"id":"st4c","type":"callout"',
             '"id":"st4k","type":"codeBlock"']:
    if atom not in studio:
        problems.append("studio atom missing %s" % atom)
if studio.count('"pinned":false') != 1 \
        or studio.count('"pinned":true') != 0:
    problems.append("studio pinned drift")
if src.count('studioAppendKey = "moment_seed_studio_v1"') != 1:
    problems.append("studioAppendKey != 1")
if src.count("Self.appendStudioSeed(") != 1:
    problems.append("appendStudioSeed calls != 1")
if src.count("Self.studioSeedMemo(now:") != 2:
    problems.append("studioSeedMemo calls != 2")
if "SEED studio append state=" not in src:
    problems.append("studio diag missing")
if problems:
    print("SD97 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SD97 OK")
PYEOF
)
if [ "$SD97OUT" = "SD97 OK" ]; then
  ok "SD97-1..6 混搭篇集锁/追加四态接线 + 种子集 guide 恰一/welcome 零残留 + demo 5 条 id/标题/url 集锁（meta null/status loading 各 4、恒不置顶）+ 相对偏移 0/1/3/7/14 + 标记双落点（播种+盖戳）/补入退役零残留/Diag 接线"
else
  bad "SD97 种子 demo 补齐漂移：$SD97OUT"
fi

echo

echo "[98] 上帝文件拆分 B3（refactor_godfile_split：视频族 VideoHolder + InlinePlayerView + VideoBlockView 整段迁 MomentVideoViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS98-1 迁出单点 + 原文件零残留：三类型定义与段内锚符号在 $SRC 恒零、在 $VIDEO
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'final class VideoHolder' =0 'struct InlinePlayerView' =0 'struct VideoBlockView' =0 \
   'VIDEO play failed' =0 'private func watchItem' =0 @f "$VIDEO" 'final class VideoHolder' =1 \
   'struct InlinePlayerView' =1 'struct VideoBlockView' =1; then
  ok "GS98-1 视频族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS98-1 拆分落位漂移（SRC 视频定义=$(grep -c 'struct VideoBlockView' "$SRC") VIDEO=$(grep -c 'struct VideoBlockView' "$VIDEO")）"
fi
# GS98-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ video.o 恰2（自有遍产出
# + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数面；
# GS98-2 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。

echo "[99] 上帝文件拆分 B3（refactor_godfile_split：ImagePageView 整段迁 MomentImagePage.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS99-1 迁出单点 + 原文件零残留：类型定义与段内锚符号在 $SRC 恒零、在 $IPAGE
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'struct ImagePageView' =0 'imgpage.load_failed' =0 'IMGPAGE open' =0 @f "$IPAGE" \
   'struct ImagePageView' =1 'imgpage.load_failed' =1; then
  ok "GS99-1 图片页单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS99-1 拆分落位漂移（SRC 图片页定义=$(grep -c 'struct ImagePageView' "$SRC") IMGPAGE=$(grep -c 'struct ImagePageView' "$IPAGE")）"
fi
# GS99-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ imgpage.o恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守
# GS99-2 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。

echo "[100] 上帝文件拆分 B4（refactor_godfile_split：诊断管线 Fmt + Diag 数据/日志 + FlowLayout 整段迁 MomentDiag.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS100-1 迁出单点 + 原文件零残留：四类型定落位改判（2026-12-07 SZ216）：diagFiltered
# 迁MomentDiagView.swift（呈现面），该腿改指 $DIAGVIEW。义与段内锚符号在 $SRC 恒零、在 $DIAG
# 恒恰一（回迁或复制第二份皆红）。改判（2026-12-27 日志分类四条）：等级门槛
# diagFiltered 退役，分类过滤 diagCategoryFiltered 单点在 MomentSettingsAdvanced。
# 改判（2026-12-08 FailToast 整替徽章）：落位类型 ErrBadge 改 FailToast（$SRC 零 / $DIAG 恰一），
# ErrBadge 字面在 $DIAG 零残留锁退役。
if census @f "$SRC" 'enum Fmt' =0 'final class DiagLog' =0 'struct FlowLayout' =0 'final class FailToast' =0 \
   'func diagFiltered' =0 @f "$DIAG" 'enum Fmt' =1 'final class DiagLog' =1 'struct FlowLayout' =1 \
   'final class FailToast' =1 'ErrBadge' A @f MomentSettingsAdvanced.swift 'func diagCategoryFiltered' =1 'func diagFiltered' =0 @f "$DIAGVIEW" 'func diagFiltered' =0; then
  ok "GS100-1 诊断管线单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS100-1 拆分落位漂移（SRC DiagLog 定义=$(grep -c 'final class DiagLog' "$SRC") DIAG=$(grep -c 'final class DiagLog' "$DIAG")）"
fi
# GS100-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ diag.o 恰2（自有遍产出
# + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数面；
if census @f "$SH" 'diag\.o' P; then
  ok "GS100-2 诊断管线文件构建接线（69 遍 + diag.o ×2 + primary 在位）"
else
  bad "GS100-2 构建接线漂移（Diag=$(grep -c 'MomentDiag.swift' "$SH") o=$(grep -c 'diag\.o' "$SH")）"
fi

echo "[101] 上帝文件拆分 B4（refactor_godfile_split：诊断页 DiagView + DiagLogPage 整段迁 MomentDiagView.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS101-1 迁出单点 + 原文件零残留：两类型定义与段内锚符号在 $SRC 恒零、在
# $DIAGVIEW恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'struct DiagView' =0 'struct DiagLogPage' =0 'DIAG export ok' =0 @f "$DIAGVIEW" \
   'struct DiagView' =1 'struct DiagLogPage' =1 'DIAG export ok' =1; then
  ok "GS101-1 诊断页单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS101-1 拆分落位漂移（SRC DiagView 定义=$(grep -c 'struct DiagView' "$SRC") DIAGVIEW=$(grep -c 'struct DiagView' "$DIAGVIEW")）"
fi
# GS101-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ diagview.o恰
# 2（自有遍产出 + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数面；
if census @f "$SH" 'diagview\.o' P; then
  ok "GS101-2 诊断页文件构建接线（69 遍 + diagview.o ×2 + primary 在位）"
else
  bad "GS101-2 构建接线漂移（DiagView=$(grep -c 'MomentDiagView.swift' "$SH") o=$(grep -c 'diagview\.o' "$SH")）"
fi

echo "[102] 上帝文件拆分 B5（refactor_godfile_split：行内标记 Marks 整段迁 MomentMarks.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS102-1 迁出单点 + 原文件零残留：类型定义与段内锚符号在 $SRC 恒零、在 $MARKS
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'enum Marks' =0 'static func dynFont' =0 'func applyHighlightTint' =0 \
   'static func runs(from' =0 @f "$MARKS" 'enum Marks' =1 'static func dynFont' =1 'func applyHighlightTint' \
   =1 'static func runs(from' =1; then
  ok "GS102-1 行内标记单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS102-1 拆分落位漂移（SRC Marks 定义=$(grep -c 'enum Marks' "$SRC") MARKS=$(grep -c 'enum Marks' "$MARKS")）"
fi
# GS102-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ marks.o恰 2（自有遍产出
# + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数面；
if census @f "$SH" 'marks\.o' P; then
  ok "GS102-2 行内标记文件构建接线（69 遍 + marks.o ×2 + primary 在位）"
else
  bad "GS102-2 构建接线漂移（Marks=$(grep -c 'MomentMarks.swift' "$SH") o=$(grep -c 'marks\.o' "$SH")）"
fi

echo "[103] 上帝文件拆分 B5（refactor_godfile_split：语言族 LangStore + Lang 整段迁 MomentLang.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS103-1 迁出单点 + 原文件零残留：两类型定义与段内锚符号在 $SRC 恒零、在 $LANGF
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'final class LangStore' =0 'enum Lang' =0 'LANG init' =0 'static func nativeName' =0 @f \
   "$LANGF" 'final class LangStore' =1 'enum Lang' =1 'LANG init' =1 'static func nativeName' =1; then
  ok "GS103-1 语言族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS103-1 拆分落位漂移（SRC LangStore 定义=$(grep -c 'final class LangStore' "$SRC") LANGF=$(grep -c 'final class LangStore' "$LANGF")）"
fi
# GS103-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ lang.o恰 2（自有遍产出
# + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数面；
if census @f "$SH" '"$OUT/lang.o"' P; then
  ok "GS103-2 语言文件构建接线（69 遍 + lang.o ×2 + primary 在位）"
else
  bad "GS103-2 构建接线漂移（Lang=$(grep -c 'MomentLang.swift' "$SH") o=$(grep -c '"$OUT/lang.o"' "$SH")）"
fi

echo "[104] 上帝文件拆分 B6（refactor_godfile_split：媒体解码族 MediaDecode + AnimImageView + ImageLoader + imgToneHex 整段迁 MomentMediaDecode.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS104-1 迁出单点 + 原文件零残留：三类型定义与段内锚符号在 $SRC 恒零、在 $MDEC
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'enum MediaDecode' =0 'struct AnimImageView' =0 'final class ImageLoader' =0 \
   'func imgToneHex' =0 @f "$MDECALL" 'enum MediaDecode' =1 'struct AnimImageView' =1 \
   'final class ImageLoader' =1 'func imgToneHex' =1; then
  ok "GS104-1 媒体解码族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS104-1 拆分落位漂移（SRC MediaDecode 定义=$(grep -c 'enum MediaDecode' "$SRC") MDEC=$(grep -c 'enum MediaDecode' "$MDECALL")）"
fi
# GS104-2 构建接线：新文件全遍登记（45 遍次级输入 + 自有 primary 遍 = 46）+ mediadecode.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" 'mediadecode\.o' P; then
  ok "GS104-2 媒体解码文件构建接线（69 遍 + mediadecode.o ×2 + primary 在位）"
else
  bad "GS104-2 构建接线漂移（MDEC=$(grep -c 'MomentMediaDecode.swift' "$SH") o=$(grep -c 'mediadecode\.o' "$SH")）"
fi

echo "[105] 上帝文件拆分 B7（refactor_godfile_split：段 29 令牌与玻璃族整段迁 MomentTokens.swift 立全局样式变量单源，纯搬移零数值变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS105-1 迁出单点 + 原文件零残留：段内十四锚符号在 $SRC 恒零、在 $TOKENS
# 恒恰一（回迁或复制第二份皆红）。改判（2026-12-22 深浅滞后线）：
# HeightCappedLayout 迁布局族 MomentMdWidthCappedLayout（$MDVIEWSALL
# 含之）腾令牌文件行数给玻璃面 RT 整替，落位认新址、TOKENS 恒零。
if census @f "$SRC" 'struct HeightCappedLayout' =0F 'enum MediaGeom' =0F 'enum T {' =0F 'enum Radius' =0F \
   'struct GlassCard' =0F 'struct GlassCompositeFace' =0F 'struct CheckmarkGlyph' =0F 'struct CornerRect' \
   =0F 'struct LiftFrame' =0F 'struct EditStroke' =0F 'struct ContentCard' =0F 'struct OverlayCard' =0F \
   'struct RowPressStyle' =0F 'struct CardPressStyle' =0F @f "$MDVIEWSALL" 'struct HeightCappedLayout' =1F \
   @f "$TOKENS" 'struct HeightCappedLayout' =0F \
   'enum MediaGeom' =1F 'enum T {' =1F 'enum Radius' =1F 'struct GlassCard' =1F 'struct GlassCompositeFace' \
   =1F 'struct CheckmarkGlyph' =1F 'struct CornerRect' =1F 'struct LiftFrame' =1F 'struct EditStroke' =1F \
   'struct ContentCard' =1F 'struct OverlayCard' =1F 'struct RowPressStyle' =1F 'struct CardPressStyle' =1F \
   @f "$GLASS" 'struct GlassCard' =1F 'struct GlassCompositeFace' =1F 'struct CheckmarkGlyph' =1F \
   'struct CornerRect' =1F 'struct LiftFrame' =1F 'struct EditStroke' =1F 'struct ContentCard' =1F \
   'struct OverlayCard' =1F 'struct RowPressStyle' =1F 'struct CardPressStyle' =1F \
   @f MomentTokens.swift 'struct GlassCard' =0F 'struct GlassCompositeFace' =0F 'struct CheckmarkGlyph' =0F \
   'struct CornerRect' =0F 'struct LiftFrame' =0F 'struct EditStroke' =0F 'struct ContentCard' =0F \
   'struct OverlayCard' =0F 'struct RowPressStyle' =0F 'struct CardPressStyle' =0F; then
  ok "GS105-1 令牌与玻璃族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS105-1 拆分落位漂移（SRC Radius 定义=$(grep -cF 'enum Radius' "$SRC") TOKENS=$(grep -cF 'enum Radius' "$TOKENS")）"
fi
# GS105-2 构建接线：新文件全遍登记（46 遍次级输入 + 自有 primary 遍 = 47）+ tokens.o恰
# 2（自有遍产出 + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数
if census @f "$SH" 'tokens\.o' P; then
  ok "GS105-2 令牌文件构建接线（69 遍 + tokens.o ×2 + primary 在位）"
else
  bad "GS105-2 构建接线漂移（TOKENS=$(grep -c 'MomentTokens.swift' "$SH") o=$(grep -c 'tokens\.o' "$SH")）"
fi

echo "[106] 上帝文件拆分 B8（refactor_godfile_split：段 24 Md 族整段迁 MomentMdViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS106-1 迁出单点 + 原文件零残留：段内十锚符号在 $SRC 恒零、在 $MDVIEWS
# 恒恰一（回迁或复制第二份皆红）。改判沿革（refactor_math_jsc_svg §3.6）：公式成像
if census @f "$SRC" 'enum MdRender' =0 'struct MdImageView' =0 'struct MdTextGroupView' =0 \
   'struct MdSegsView' =0 'struct MdBlockView' =0 'struct MdCalloutView' =0 'final class MathImageStore' =0 \
   'final class MathHeightBox' =0 'struct MdMathView' =0 'struct MdPreviewView' =0 @f "$MDVIEWSALL" \
   'enum MdRender' =1 'struct MdImageView' =0 'struct MdTextGroupView' =1 'struct MdSegsView' =0 \
   'struct MdBlockView' =0 'struct MdCalloutView' =0 'final class MathImageStore' =0 \
   'final class MathHeightBox' =0 'struct MdMathView' =0 'struct MdPreviewView' =1 \
   'enum MdSingleHost' =1 'enum SingleHostFace' =1 @f "$MSTORE" \
   'final class MathImageStore' =1 'final class MathHeightBox' =0 @f "$MMVIEWS" 'final class MathHeightBox' \
   =0 'struct MdMathView' =0; then
  ok "GS106-1 Md 族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS106-1 拆分落位漂移（SRC MdRender 定义=$(grep -c 'enum MdRender' "$SRC") MDVIEWS=$(grep -c 'enum MdRender' "$MDVIEWSALL")）"
fi
# GS106-2 构建接线：新文件全遍登记（47 遍次级输入 + 自有 primary 遍 = 48）+ mdviews.o恰
# 2（自有遍产出 + 主链接行）+ primary 在位（集合对账本体在 DT46-6，本锁只守计数
if census @f "$SH" 'mdviews\.o' P; then
  ok "GS106-2 Md 文件构建接线（69 遍 + mdviews.o ×2 + primary 在位）"
else
  bad "GS106-2 构建接线漂移（MDVIEWS=$(grep -c 'MomentMdViews.swift' "$SH") o=$(grep -c 'mdviews\.o' "$SH")）"
fi

echo "[107] 上帝文件拆分 B9（refactor_godfile_split：段 14+22+23+25+27+28 块视图余族整段迁 MomentBlockViews.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS107-1 迁出单点 + 原文件零残留：段内九锚符号在 $SRC 恒零、在 $BVIEWS
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'struct ListBlockView' =0 'struct GalleryBlockView' =0 'struct GalleryTileDropDelegate' \
   =0 'struct MusicPillView' =0 'struct CardBlockView' =0 'final class ShareState' =0 'struct AttachmentRow' \
   =0 'struct AttachmentBlockView' =0 'struct ImgTextBlockView' =0 @f "$BVIEWSALL" 'struct ListBlockView' =1 \
   'struct GalleryBlockView' =1 'struct GalleryTileDropDelegate' =1 'struct MusicPillView' =1 \
   'struct CardBlockView' =1 'final class ShareState' =1 'struct AttachmentRow' =1 \
   'struct AttachmentBlockView' =1 'struct ImgTextBlockView' =1; then
  ok "GS107-1 块视图余族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS107-1 拆分落位漂移（SRC ListBlockView 定义=$(grep -c 'struct ListBlockView' "$SRC") BVIEWS=$(grep -c 'struct ListBlockView' "$BVIEWSALL")）"
fi
# GS107-2 构建接线：新文件全遍登记（48 遍次级输入 + 自有 primary 遍 = 49）+ blockviews.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计数
if census @f "$SH" '"$OUT/blockviews.o"' P; then
  ok "GS107-2 块视图文件构建接线（69 遍 + blockviews.o ×2 + primary 在位）"
else
  bad "GS107-2 构建接线漂移（BVIEWS=$(grep -c 'MomentBlockViews.swift' "$SH") o=$(grep -c '"$OUT/blockviews.o"' "$SH")）"
fi

echo "[108] 上帝文件拆分 B10（refactor_godfile_split：段 6 编辑器文本族整段迁 MomentEditorText.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS108-1 迁出单点 + 原文件零残留：段内两锚符号在 $SRC 恒零、在 $ETEXT
# 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'final class EditorTextView' =0 'struct BlockTextView' =0 @f "$ETEXTALL" \
   'final class EditorTextView' =1 'struct BlockTextView' =1; then
  ok "GS108-1 编辑器文本族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS108-1 拆分落位漂移（SRC EditorTextView 定义=$(grep -c 'final class EditorTextView' "$SRC") ETEXT=$(grep -c 'final class EditorTextView' "$ETEXTALL")）"
fi
# GS108-2 构建接线：新文件全遍登记（49 遍次级输入 + 自有 primary 遍 = 50）+ editortext.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计数
if census @f "$SH" 'editortext\.o' P; then
  ok "GS108-2 编辑器文本文件构建接线（69 遍 + editortext.o ×2 + primary 在位）"
else
  bad "GS108-2 构建接线漂移（ETEXT=$(grep -c 'MomentEditorText.swift' "$SH") o=$(grep -c 'editortext\.o' "$SH")）"
fi

echo "[109] 上帝文件拆分 B11（refactor_godfile_split：段 37–42 设置族整段迁 MomentSettings.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS109-1 迁出单点 + 原文件零残留：段内六锚符号在 $SRC 恒零、在 $SETVIEWS
# 恒恰一（回迁或复制第二份皆红）。WeatherView 去向定判：随设置族入本文件（设置页导航引用与各
if census @f "$SRC" 'struct CompactTitle' =0 'struct SettingsView' =0 'struct BackupView' =0 \
   'struct UserGuideView' =0 'struct WeatherView' =0 'struct LanguageView' =0 @f "$SETALL" \
   'struct CompactTitle' =0 'struct SettingsView' =1 'struct BackupView' =1 'struct UserGuideView' =1 \
   'struct WeatherView' =0 'struct LanguageView' =1 @f MomentSubpageLayout.swift 'struct CompactTitle' =1; then
  ok "GS109-1 设置族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS109-1 拆分落位漂移（SRC SettingsView 定义=$(grep -c 'struct SettingsView' "$SRC") SETVIEWS=$(grep -c 'struct SettingsView' "$SETALL")）"
fi
# GS109-2 构建接线：新文件全遍登记（50 遍次级输入 + 自有 primary 遍 = 51）+ settings.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/settings.o"' P; then
  ok "GS109-2 设置族文件构建接线（69 遍 + settings.o ×2 + primary 在位）"
else
  bad "GS109-2 构建接线漂移（SETVIEWS=$(grep -c 'MomentSettings.swift' "$SH") o=$(grep -c '"$OUT/settings.o"' "$SH")）"
fi

echo "[110] 上帝文件拆分 B12（refactor_godfile_split：段 2+3+4 数据层整段迁 MomentLibrary.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS110-1 迁出单点 + 原文件零残留：段内四锚符号（BlockState/MemoItem/BootMode/Library）在 $SRC
# 恒零、在 $LIBRARY 恒恰一（回迁或复制第二份皆红）。
if census @f "$SRC" 'final class BlockState' =0 'struct MemoItem' =0 'enum BootMode' =0 \
   'final class Library' =0 @f "$LIBALL" 'final class BlockState' =1 'struct MemoItem' =1 'enum BootMode' =1 \
   'final class Library' =1; then
  ok "GS110-1 数据层单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS110-1 拆分落位漂移（SRC Library 定义=$(grep -c 'final class Library' "$SRC") LIBRARY=$(grep -c 'final class Library' "$LIBALL")）"
fi
# GS110-2 构建接线：新文件全遍登记（57 遍次级输入 + 自有 primary 遍 = 59）+ library.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/library.o"' P; then
  ok "GS110-2 数据层文件构建接线（69 遍 + library.o ×2 + primary 在位）"
else
  bad "GS110-2 构建接线漂移（LIBRARY=$(grep -c 'MomentLibrary.swift' "$SH") o=$(grep -c '"$OUT/library.o"' "$SH")）"
fi

echo "[111] 上帝文件拆分 B13（refactor_godfile_split：段 18+19+20+21 编辑器视图族整段迁 MomentEditorView.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS111-1 迁出单点 + 原文件零残留：段内五锚符号（CardEditSheets/BlockRow/EditorView/EditorHeaderView
# /scalarPrefix）在 $SRC 恒零、在 $EVIEW 恒恰一（回迁或复制第二份皆
if census @f "$SRC" 'struct CardEditSheets' =0 'struct BlockRow' =0 'struct EditorView' =0 \
   'struct EditorHeaderView' =0 'func scalarPrefix' =0 @f "$EVIEWALL" 'struct CardEditSheets' =1 \
   'struct BlockRow' =1 'struct EditorView' =1 'struct EditorHeaderView' =1 'func scalarPrefix' =1; then
  ok "GS111-1 编辑器视图族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS111-1 拆分落位漂移（SRC EditorView 定义=$(grep -c 'struct EditorView' "$SRC") EVIEW=$(grep -c 'struct EditorView' "$EVIEWALL")）"
fi
# GS111-2 构建接线：新文件全遍登记（57 遍次级输入 + 自有 primary 遍 = 59）+ editorview.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/editorview.o"' P; then
  ok "GS111-2 编辑器视图文件构建接线（69 遍 + editorview.o ×2 + primary 在位）"
else
  bad "GS111-2 构建接线漂移（EVIEW=$(grep -c 'MomentEditorView.swift' "$SH") o=$(grep -c '"$OUT/editorview.o"' "$SH")）"
fi

echo "[112] 上帝文件拆分 B14（refactor_godfile_split：段 15+16 编辑器模型层整段迁 MomentEditorModel.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md）"
# GS112-1 迁出单点 + 原文件零残留：段内五锚符号（SlashCmd/SlashCmds/ImageTarget/EditorScrollState/Ed
# itorModel）在 $SRC 恒零、在 $EMODEL 恒恰一（回迁或复制第二份皆
if census @f "$SRC" 'struct SlashCmd' =0 'enum SlashCmds' =0 'struct ImageTarget' =0 \
   'final class EditorScrollState' =0 'final class EditorModel' =0 @f "$EMODELALL" 'struct SlashCmd' =1 \
   'enum SlashCmds' =1 'struct ImageTarget' =1 'final class EditorScrollState' =1 'final class EditorModel' \
   =1; then
  ok "GS112-1 编辑器模型层单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS112-1 拆分落位漂移（SRC EditorModel 定义=$(grep -c 'final class EditorModel' "$SRC") EMODEL=$(grep -c 'final class EditorModel' "$EMODELALL")）"
fi
# GS112-2 构建接线：新文件全遍登记（57 遍次级输入 + 自有 primary 遍 = 59）+ editormodel.o 恰
# 2（自有遍产出 + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/editormodel.o"' P; then
  ok "GS112-2 编辑器模型文件构建接线（69 遍 + editormodel.o ×2 + primary 在位）"
else
  bad "GS112-2 构建接线漂移（EMODEL=$(grep -c 'MomentEditorModel.swift' "$SH") o=$(grep -c '"$OUT/editormodel.o"' "$SH")）"
fi

echo "[113] 图标集单源（refactor/icons-single-source：SF Symbol 名收编 MomentIcons.swift 全局单源，消费面全量引单源；总图见 docs/archive/godfile-split/refactor_icons_single_source.md）"
# GS113-1 单源定义点 + 消费面零残留：enum Icons 定义恰一（$ICONS）；76
# 个符号名定义逐值在位（抽钉六值跨族：photo/chevron.left.forwardslash.chevron.right/rectangle.split.
if census @f "$ICONS" 'enum Icons' =1 'static var photo: String' P \
   'static let chevronLeftForwardslashChevronRight = "chevron.left.forwardslash.chevron.right"' P \
   'static var rectangleSplit2x1: String' P @f MomentIconPack.swift '("photo", "photo")' P \
   '("columns", "rectangle.split.2x1")' P @f "$ICONS" \
   'static let arrowTriangle2Circlepath = "arrow.triangle.2.circlepath"' P \
   'static let bellBadge = "bell.badge"' P 'static let handDraw = "hand.draw"' P; then
  ok "GS113-1a 图标单源定义点 + 抽钉六值逐值在位"
else
  bad "GS113-1a 图标单源定义点/抽钉值漂移"
fi
GS113OUT=$(python3 - <<'PYEOF'
import re, glob, sys
files = [f for f in glob.glob("*.swift")
         if f not in ("MomentIcons.swift",
                      "MomentLiveOpsWidget.swift",
                      "MomentHomeWidgets.swift")]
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
# GS113-2 判外三类仍自持：widget 的 LiveOp Style.symbol/kindSymbol 定义与五处消费仍在widget
# 文件内（扩展单独编译、不可引主 App文件）；开屏 NativeFailureSplashIcon 与
if census @f "$LIVEWIDGET" 'static func symbol(kind' =1 \
   'struct LiveOpBadge' P 'struct MomentLiveOpsWidget:' P \
   @f MomentSplash.swift 'struct NativeFailureSplashIcon' P @f "$HOMEALL" 'struct DinoView' P \
   && [ "$(cntF 'LiveOpStyle.symbol(' "$LIVEWIDGET")" -eq $(( $(awk '/private struct LiveOpBadge/,/struct MomentLiveOpsWidget:/' "$LIVEWIDGET" | grep -cF 'LiveOpStyle.symbol(') + $(awk '/struct MomentLiveOpsWidget:/,0' "$LIVEWIDGET" | grep -cF 'LiveOpStyle.symbol(') )) ] \
   && [ "$(awk '/private struct LiveOpBadge/,/struct MomentLiveOpsWidget:/' "$LIVEWIDGET" | grep -cF 'LiveOpStyle.symbol(')" -ge 1 ]; then
  ok "GS113-2 判外三类仍自持（widget LiveOpStyle / 开屏图标 / DinoView）"
else
  bad "GS113-2 判外自持漂移"
fi
# GS113-3 构建接线：新文件全遍登记（57 遍次级输入 + 自有 primary 遍 = 59）+ icons.o恰 2（自有遍产出
# + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/icons.o"' P; then
  ok "GS113-3 图标文件构建接线（69 遍 + icons.o ×2 + primary 在位）"
else
  bad "GS113-3 构建接线漂移（ICONS=$(grep -c 'MomentIcons.swift' "$SH") o=$(grep -c '"$OUT/icons.o"' "$SH")）"
fi

echo "[122] 上帝文件拆分 B15（段 30–36 首页冻结区整段迁 MomentHome.swift，纯搬移零行为变更；总图见 docs/archive/godfile-split/plan_godfile_split.md 四之十七；合流改判：原 [116] GS116 与 SF116 撞号，0.9.77 合流改判 [122] GS122，锁值/判据一字不动）"
# GS122-1 迁出单点 + 原文件零残留：段内八锚在 $SRC 恒 0、在 $HOMEF 恰 1（定义单点）。
if census @f "$SRC" 'extension MemoItem {' =0 'struct DinoView' =0 'final class AvatarHolder' =0 \
   'struct AvatarView' =0 'struct HomeScrollProbe' =0 'enum HomeHeaderMath' =0 \
   'struct ScrollOffsetSanitizer' =0 'struct ListView' =0 @f "$HOMEALL" 'extension MemoItem {' =1 \
   'struct DinoView' =1 'final class AvatarHolder' =1 'struct AvatarView' =1 'struct HomeScrollProbe' =1 \
   'enum HomeHeaderMath' =1 'struct ScrollOffsetSanitizer' =1 'struct ListView' =1; then
  ok "GS122-1 首页族单点落位（原文件段锚零残留 + 新文件定义恰一）"
else
  bad "GS122-1 拆分落位漂移（SRC ListView=$(grep -c 'struct ListView' "$SRC") HOMEF=$(grep -c 'struct ListView' "$HOMEALL")）"
fi
# GS122-2 构建接线：新文件全遍登记（57 遍次级输入 + 自有 primary 遍 = 59）+ home.o恰 2（自有遍产出
# + 主链接行）+ primary在位（集合对账本体在 DT46-6，本锁只守计
if census @f "$SH" '"$OUT/home.o"' P; then
  ok "GS122-2 首页文件构建接线（69 遍 + home.o ×2 + primary 在位）"
else
  bad "GS122-2 构建接线漂移（HOMEF=$(grep -c 'MomentHome.swift' "$SH") o=$(grep -c '"$OUT/home.o"' "$SH")）"
fi

echo "[114] image.item 注册面触发面改判（fix_image_item_face_registry：注册真值由 UIKit 锚点细胞生命周期改押视图自身 SwiftUI 生命周期——0.9.71/0.9.74 三景采样恒 missing 的根治；键空间口径仍归 [87] BF87-1；组号沿革：本线自带 [98] IF98，0.9.75 合流时主线 [98] 已归拆分 B2 GS98，本组改判 [114] IF114）"
# IF114-1 构造单点：image.item 条目构造全仓
#  恰一（registerFace 内）、register/unreg-
#  ister 定义各恰一、属主 @State UUID 恰一。
# IF114-2 触发面对账：registerFace() 调用恰
#  留（锚点注册退役——负对照：复入锚点或摘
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
if reg_calls != seg.count("private func registerFace()") \
        + seg.count("loader.load(fileId: fileId,"):
    problems.append(
        "registerFace occurrences %d drift (def+hooks)"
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
# BR115 口径：bridge_returned_to_root 的红格定因 = 探针回读面——根面条目在桥腿时段持续缺席（读 nil
# 只可能是条目缺席：route 闭包恒非空、注册点单点），?? "none" 把仪器缺席伪装成ensureSettingsRoot
# 失败留痕分类。负对照口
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
# SF116 口径：锁机制不锁计数——残留裸字面必须逐处落入在册白名单形态（粗体档 / 等宽 design
# /滑杆判外段 / Widget 文件），任一常规档裸字面回植恰红（SF116-2 形态锁）；
# 搜索两面经工厂出名单同族）。负对照：搜索 TextField 回植裸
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
                 "searchIconOut, weight: .regular)") != 1:
        problems.append(
            "search trigger factory regular outlet != 1")

# SF116-2 残留形态白名单普查
ts = open("MomentTextSize.swift", encoding="utf-8").read()
slider_at = ts[:ts.find("struct TextSizeSliderControl")] \
    .count('\n') + 1 if "struct TextSizeSliderControl" in ts \
    else 10 ** 9
residue = 0
_res_cats = {"widget": 0, "slider": 0, "design": 0, "bold": 0, "other": 0}
for fn in sorted(glob.glob("*.swift")):
    if fn == "MomentFontFactory.swift":
        continue
    src = open(fn, encoding="utf-8").read()
    for ln, expr in font_exprs(src):
        residue += 1
        if fn in ("MomentLiveOpsWidget.swift",
                  "MomentHomeWidgets.swift"):
            _res_cats["widget"] += 1
            continue
        if fn == "MomentTextSize.swift" and ln >= slider_at:
            _res_cats["slider"] += 1
            continue
        if "design:" in expr:
            _res_cats["design"] += 1
            continue
        if "weight: .bold" in expr \
                or ".weight(.bold)" in expr:
            _res_cats["bold"] += 1
            continue
        _res_cats["other"] += 1
        problems.append(
            f"unregistered bare font literal {fn}:{ln}")
# 残留普查沿革：106 → 103（audit_full_20261129
# D-1：MomentBlockViews 三处 .bold 直填收编工
# 厂、退出残留集；白名单形态口径不变）→ 109
# （feat_recycle_bin：新文件 MomentRecycleBin
# （effectiveWeight 对 .bold 恒等、两态恒
# 粗），本批是构造单源判读，两判不悖；
# 改判（2026-12-08 FailToast 整替徽章）：面板 detail 等宽 .font(.system(size: f9,
# design: .monospaced)) 随面板退役，残留普查 18→17，白名单形态口径不变。
if residue != sum(_res_cats.values()) or _res_cats["other"] != 0 \
        or _res_cats["widget"] == 0 or _res_cats["slider"] == 0:
    problems.append(f"residue census {residue} cats={_res_cats}")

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
# renumber-note: was [116] PF116, renumbered to [118] PF118 at 0.9.76 assembly (group-number
# collision closeout; [116] kept by SF116; lock values and criteria unchanged).PF118
# 锚改判（第二轮媒体道）：decodeInFlight随拆分放宽去 private（跨文件引用），声明锚改「static var
# decodeInFlight」恰一、判据不变。流（同键只许一份在途：insert/wait/remove/行各恰一不漂移）。
# 负对照口径：摘 decode-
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
    if "attIsImage(" not in init:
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
# LW117 口径：① 加载链括号三行同在 load() 段（begin/open ok/reload ok），且开库/种子工作/reload
# 三件全在 DispatchQueue.global 派发之后（「首启一次性工作不在主线程同步执负对照口径：摘 pending
# 行恰红；摘 scene-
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
# renumber-note: was [116] MC116, renumbered to [119] MC119 at 0.9.76 assembly (group-number
# collision closeout; lock values and criteria unchanged).MC119 口径：打开补拉谓词与 Web cards_fx
# 逐项等价——跳过仅限「已有标题 meta 且 status 非loading」，loading
# 恒为待拉（打开时无在途进程立打点。负对照口径：谓词改回排除 loading 恰
# 汇合改判（2026-12-30）：补拉谓词升格认
# CardPlatform.isUsableTitle（占位标题存量假
# ready 同补拉，loading 恒待拉不变）；平台标
# 委托注册表 musicTag（host 后缀判定，旧子串
# 表退役），四标认注册表行 id。
MC119OUT=$(python3 - "$EMODELALL" "$KIND" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
kind = open(sys.argv[2], encoding="utf-8").read()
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
    if 'return !CardPlatform.isUsableTitle(metaTitle)' \
            not in hyd \
            or '|| status == "loading"' not in hyd:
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
elif "CardPlatform.musicTag(forURL: url)" not in tag:
    problems.append("platform tag not registry-delegated")
else:
    for frag in ['id: "netease"', 'id: "qq"',
                 'id: "apple"', 'id: "spotify"']:
        if frag not in kind:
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
# DC120-1 机制接线（段内普查）：softRemove身份键控（按 id 回模型现行项）+ 落盘失败中止（guard
# persistDeletionMark）+ 落盘行与机制退役）；两参 commit 值键控裁定 + 只读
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
# DC120-2 Diag 耐久面：flushNow 定义在位 +Library 删除链五落点（softRemove 落盘 +softRemove 提交点
# / restorePendingDele-tion / commit / toast 呈现执行点）各一。（用户/静默两通道共用、计数守恒）；
# 静默的删除与用户定删同享耐久口径，落点 6→7。
DC120FUNCS=(presentUndoToast softRemove stagePendingDeletion softRemoveBatch restoreUndoToastGroup removeSilently restorePendingDeletion commitPendingDeletion runRecycleAutopurge)
if census @f "$DIAG" 'func flushNow()' P \
   && allIn MomentLibraryDeletion.swift "${DC120FUNCS[@]}" \
   && [ "$(cntF 'DiagLog.shared.flushNow()' "$LIBALL")" -eq "$(cntF 'DiagLog.shared.flushNow()' MomentLibraryDeletion.swift)" ] \
   && [ "$(cntF 'DiagLog.shared.flushNow()' MomentLibraryDeletion.swift)" -eq "${#DC120FUNCS[@]}" ]; then
  ok "DC120-2 删除链 Diag 耐久化（flushNow 定义 + 九落点刷盘）"
else
  bad "DC120-2 Diag 耐久面漂移（flushNow=$(grep -c 'func flushNow()' "$DIAG") sites=$(grep -c 'DiagLog.shared.flushNow()' "$LIBALL")）"
fi
# DC120-3 核心行为表驱动 + 连删压测：Phase 4 消融批改判（2026-12-07）——
# commitVerdict/latestId/registrationOrder 本体下沉 core recycle 单源、Swift 只留
# FFI 签名门面，宿主抽段表驱动退役；行为表（值键控三态/最近篇定序/登记序/
# 连删 stale 负对照）迁 core recycle 单测 + FFI recycle_ffi_contract 双跑。
# 本锁改判为门面委托 census + 实现残留负对照：四 FFI 调用在位、旧实现形
# （marks.max / marks.sorted / registeredAt == armedAt）在 PendingDeletion
# 文件零残留，任一复活即红。
DC120COUT=$(python3 - "$PDCORE" <<'PYEOF'
import sys
src = open(sys.argv[1], encoding="utf-8").read()
problems = []
for needle in ["recycleCommitVerdict(", "recycleLatestId(",
               "recycleRegistrationOrder(", "recycleAutopurgePlan(",
               "static func commitVerdict(", "static func latestId(",
               "static func registrationOrder("]:
    if needle not in src:
        problems.append("facade missing: " + needle)
for dead in ["marks.max", "marks.sorted",
             "registeredAt == armedAt"]:
    if dead in src:
        problems.append("implementation residue: " + dead)
if problems:
    print("DC120-3 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("DC120-3 OK")
PYEOF
)
if [ "$DC120COUT" = "DC120-3 OK" ]; then
  ok "DC120-3 待删核心 FFI 门面委托 + 实现零残留（行为表迁 core/FFI cargo 双跑）"
else
  bad "DC120-3 待删核心门面漂移：$DC120COUT"
fi
# DC120-4 构建接线：新文件 69 遍（各遍清单+ 自有 primary 遍；合流对账：B15 home 遍登记后 56→57；B16
# imgviews 遍登记后57→58；单删根治批 homerows 遍登记后
# DC120-4 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。
# DC120-5 连删压测景在位：注册（B27-2 守基数）+ 分发 + 核心断言名（值键控探针/计数对账）在景体内。
if census @f "$BSCENALL" 'case "delete_burst_roundtrip"' P 'func deleteBurstSteps' P 'stale_commit_refused' \
   P 'counts_reconciled' P; then
  ok "DC120-5 连删压测景（注册/分发/值键控探针/计数对账断言）"
else
  bad "DC120-5 连删压测景缺失或断言漂移"
fi

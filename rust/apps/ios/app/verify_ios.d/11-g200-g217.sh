# verify_ios 分段 11：组 [200] 至 [217]（编排入口verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/refactor_build_scripts_20261203.md）。
echo "[200] 工厂种子文走键第二批锁（fix_factory_seed_i18n_2，用户 2026-12-01 裁定同类两处也双端走键、双端工厂普查同类全集一并纳入：callout 空正文种子/列表空正文种子仅 Web ops.rs apply_true_block_form 有写点（原生斜杠转换保 runs、空即空，无同写点，普查定形）；行内命令无选区占位与链接无选区字面文本双端有写点——原生 MomentEditorModel、Web editor.js 桥内 applyInline/__mnApplyLink（桥本体静态 include_str 无从查包，装载时由 bridge_wire 在同一 eval 串头部以当前语言解析 editor.inline_seed/editor.link_seed 注入 window 全局，两条调用路径共用）。四键五语齐补 518→522，写入时解析落盘纯文本、存量不迁移，与第一批 [199] 同口径。组号 [200]）"
WEBJS=$(mktemp)
cat ../../web/src/editor/js/core.js ../../web/src/editor/js/selection.js ../../web/src/editor/js/md-session.js ../../web/src/editor/js/canvas.js ../../web/src/editor/js/apply.js ../../web/src/editor/js/drag.js > "$WEBJS"
WEBWIRE=../../web/src/editor/hooks/bridge_wire.rs
# FS200-1 Web ops.rs 生产面（首个 #[cfg(test)]之前）字面量零残留 + 写入点经键在位。
# 测试段的期望值断言以 zh-CN 解析值为准、不在本锁面。波次 2 改判（2026-12-07）：callout/list
# 种子键迁 core 规格表 seed_key，ops.rs md_source_for改读 spec.seed_key（
# per_line/per_line_numbered/callout 三臂恰 3 处 i18n::t(spec.seed_key)），键字面量在 ops.rs
# 生产面零残留。判据升级 python 精确计数普查（PD73 腾位）。
FS201OUT=$(python3 - "$WEBOPS" <<'PYEOF'
import pathlib, sys
ops = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
prod = ops[:ops.index("#[cfg(test)]")]
seg = ops[ops.index("pub(super) fn md_source_for"):]
seg = seg[:seg.index("/// 源码落形")]
spec = pathlib.Path(
    "../../../crates/core/src/slash_spec.rs"
).read_text(encoding="utf-8")
want = [
    (prod, '"提示内容"', 0), (prod, '"列表项"', 0),
    # 改判（2026-12-09 行内原子批）：行内原子分流种子键直写各一
    # （callout/quote；quote 块形态规格 seed_key 为空、原子种子
    # 不经规格表，键字面计数精确钉防增殖）。
    (prod, "editor.callout_seed", 2),
    (prod, "editor.quote_seed", 2),
    (prod, "editor.list_seed", 1),
    (spec, 'act: "callout", kind: "md", source_shape: "callout", source_prefix: "> [!NOTE] ", source_suffix: "", seed_key: "editor.callout_seed"', 1),
    (spec, 'act: "bulletList", kind: "md", source_shape: "per_line", source_prefix: "- ", source_suffix: "", seed_key: "editor.list_seed"', 1),
    (spec, 'act: "numberList", kind: "md", source_shape: "per_line_numbered", source_prefix: "{n}. ", source_suffix: "", seed_key: "editor.list_seed"', 1),
    # 改判（2026-12-10 CI 红修复）：斜杠表格项 table 臂种子读点增一，3→4。
    (seg, "i18n::t(spec.seed_key)", 4),
]
bad = [p for tx, p, n in want if tx.count(p) != n]
print("FS201 FAIL " + ";".join(bad) if bad else "FS201 OK")
PYEOF
)
if [ "$FS201OUT" = "FS201 OK" ]; then
  ok "FS200-1 ops.rs 生产面种子字面量零残留 + 写入点经 core 规格 seed_key（editor.callout_seed/editor.list_seed）解析"
else
  bad "FS200-1 ops.rs 种子文走键漂移（$FS201OUT）"
fi
# FS200-2 editor.js 字面量零残留 + 桥种子注入（bridge_wire 经键解析）在位。波次 2 改判（2026-12-07）
# ：bridge_wire 改经core 规格 seed_key 解析（seed_key("bold") 取editor.inline_seed、
# seed_key("link") 取editor.link_seed），键字面量在 bridge_wire零残留；editor.js 注入面不变。
# 判据升级 python 精确计数普查（PD73 腾位）。
FS202OUT=$(python3 - "$WEBJS" "$WEBWIRE" <<'PYEOF'
import pathlib, sys
js = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
wire = pathlib.Path(sys.argv[2]).read_text(encoding="utf-8")
spec = pathlib.Path(
    "../../../crates/core/src/slash_spec.rs"
).read_text(encoding="utf-8")
want = [
    (js, "'文字'", 0), (js, "链接文字", 0),
    (js, "__mnSeedInline", 8), (js, "__mnSeedLink", 3),
    (wire, "editor.inline_seed", 0),
    (wire, "editor.link_seed", 0),
    (spec, 'act: "bold", kind: "inline", source_shape: "inline_mark", source_prefix: "**", source_suffix: "**", seed_key: "editor.inline_seed"', 1),
    (spec, 'act: "link", kind: "link", source_shape: "link_form", source_prefix: "", source_suffix: "", seed_key: "editor.link_seed"', 1),
    (wire, 'crate::i18n::t(seed_key("bold"))', 1),
    (wire, 'crate::i18n::t(seed_key("link"))', 1),
    (wire, "slash_source_spec(act)", 1),
]
bad = [p for tx, p, n in want if tx.count(p) != n]
print("FS202 FAIL " + ";".join(bad) if bad else "FS202 OK")
PYEOF
)
if [ "$FS202OUT" = "FS202 OK" ]; then
  ok "FS200-2 editor.js 种子字面量零残留 + bridge_wire 经 core 规格 seed_key（editor.inline_seed/editor.link_seed）注入"
else
  bad "FS200-2 editor.js 种子文走键漂移（$FS202OUT）"
fi
# FS200-3 原生写入点经键在位 + 字面量写形零残留（写形口径：带引号的 run 字面量与链接字面文本；
# 注释中概念性提及不在本锁面）。波次 2 改判（2026-12-07）：原生改读规格seedKey（行内三处
# Lang.t(spec?.seedKey)/SlashCmds.spec(act)?.seedKey、链接SlashCmds.spec("link")?.seedKey），
# 键字面量在 EditorModel 族零残留，规格行见 FS200-2。判据升级 python 精确计数普查（PD73 腾位）。
FS203OUT=$(python3 - "$EMODELALL" <<'PYEOF'
import pathlib, sys
em = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
want = [
    (em, '"==文字=="', 0), (em, '"text": "文字"', 0),
    (em, "链接文字", 0),
    (em, "editor.inline_seed", 1),
    (em, "editor.link_seed", 0),
    # 改判（2026-12-09 行内原子批 + 锁对齐批根治）：引用原子种子
    # 改 editor.quote_seed 与 Web 同键（旧误用 inline_seed 已修，
    # 上行零残留锁之）；callout 规格回退键字面恰一。
    (em, "editor.quote_seed", 1),
    (em, "editor.callout_seed", 0),
    # 2026-12-08 改判：applyInlineSlash spec 收
    # 变量单读，Lang.t(spec?.seedKey 两处（标签/
    # 字面种子，轮4统一字面后标记种子路退役）、
    # spec(act)?.seedKey 余图文卡一处。
    # 改判（2026-12-10 CI 红修复）：斜杠表格项 table 臂种子读点增一，2→3。
    (em, "Lang.t(spec?.seedKey", 3),
    # 原子分流 callout 规格读 + 图文卡一处 + F2 卡拆段占位一处，合计 3。
    (em, "SlashCmds.spec(act)?.seedKey", 3),
    (em, 'SlashCmds.spec("link")?.seedKey', 1),
]
bad = [p for tx, p, n in want if tx.count(p) != n]
print("FS203 FAIL " + ";".join(bad) if bad else "FS203 OK")
PYEOF
)
if [ "$FS203OUT" = "FS203 OK" ]; then
  ok "FS200-3 原生行内/链接种子写形零残留 + 写入点经 core 规格 seedKey（editor.inline_seed/editor.link_seed）解析"
else
  bad "FS200-3 原生种子文走键漂移（$FS203OUT）"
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
# WD201-1 解析单点与序：resolveCity 段内GeoAPI 反查在 geocoder 调用之前、解析/合成走
# core weatherParseQweatherGeo（A6 下沉）、三级来源标记齐、末位回 IP。
WD201RES="$(awk '/func resolveCity\(/,/^    }$/' "$WEATHER")"
WD201GEO=$(printf '%s' "$WD201RES" | grep -n 'geo/v2/city/lookup' | head -1 | cut -d: -f1)
WD201GC=$(printf '%s' "$WD201RES" | grep -n 'await geocoderCity' | head -1 | cut -d: -f1)
if census @t WD201RES "$WD201RES" 'weatherParseQweatherGeo(' P 'return (city, "geoapi")' P \
   'return (city, "geocoder")' P 'return (ipCity, "ip")' P && [ -n "$WD201GEO" ] && [ -n "$WD201GC" ] \
   && [ "$WD201GEO" -lt "$WD201GC" ]; then
  ok "WD201-1 resolveCity 解析序（GeoAPI 区级反查首选 → geocoder 兜底 → IP 末位、core 解析/合成、三级来源标记）"
else
  bad "WD201-1 resolveCity 解析序漂移（geo=${WD201GEO:-none} geocoder=${WD201GC:-none})"
fi
# WD201-2 消费单点与旧短路零残留：fetchQ-Weather 只经 resolveCity 解析（段内无geocoder 直调、无 geo
# URL 直拼）；geo URL 全文件恰一处（解析单点内）。
WD201FQ="$(awk '/private func fetchQWeather/,/^    }$/' "$WEATHER")"
if census @t WD201FQ "$WD201FQ" 'await resolveCity(' P 'geocoderCity' A 'geo/v2/city/lookup' A @f "$WEATHER" \
   'geo/v2/city/lookup' =1; then
  ok "WD201-2 fetchQWeather 经 resolveCity 单点解析（geocoder 直调/geo URL 直拼零残留、geo URL 全文件恰一）"
else
  bad "WD201-2 fetchQWeather 解析消费漂移（resolve=$(printf '%s' "$WD201FQ" | grep -c 'await resolveCity(') geoURL=$(grep -c 'geo/v2/city/lookup' "$WEATHER"))"
fi
# WD201-3 Diag 对账：fetched 记行带 citysrc来源标记（全文件恰一处）、DC181 清单WEATHER fetched
# 锚仍在位。
if census @f "$WEATHER" 'citysrc=\\(citySource)' =1 @f "$DCOV" '"WEATHER fetched"' =1; then
  ok "WD201-3 WEATHER fetched 记行 citysrc 来源标记 + DC181 锚在位"
else
  bad "WD201-3 citysrc 记行漂移（src=$(grep -c 'citysrc=\\(citySource)' "$WEATHER") cov=$(grep -c '"WEATHER fetched"' "$DCOV"))"
fi
# WD201-4 双端同源：Web fetch_qweather 同以geo 反查 + core parse_qweather_geo 解析/合成
# （原生首选级与 Web 逐环同源的对账锁，A6 下沉后合成单点在 core）。
WD201WEB="$(awk '/async fn fetch_qweather/,/^}/' ../../web/src/weather.rs)"
if census @t WD201WEB "$WD201WEB" 'geo/v2/city/lookup' P 'moment_core::weather::parse_qweather_geo' P; then
  ok "WD201-4 Web 同源对账（fetch_qweather geo 反查 + core parse_qweather_geo）"
else
  bad "WD201-4 Web 天气解析同源漂移"
fi
echo

echo "[202] 新建过渡闪根治锁（fix_create_transition_flicker，用户 2026-12-01 16:58 在 0.9.97 真机实报「点新建进入编辑页过渡期间首页列表卡片闪」：门一当窗归因 proven——用户实点两笔的 Diag 原文示 dest 后 +6ms 首页归组/行派生落、+1/−1 折叠首卡被新建空卡顶替、+53ms 封面细胞换挂（出 att-90e77a64/入 att-uitest-b0）、新挂封面同步池未命中异步磁盘 68ms 才呈图，过渡窗 619ms 内占位面约 2–4 帧即所见之闪；纯打开窗零封面 churn 对照、段速（model 0–3ms/listpass 1）排除。根治双腿：呈现时机——转场宿主在飞发布（push 前置位、落定/取消/无协调器/会话收口四路清）+ NavState.editorFlight + groups/listRowsDerived 两派生点冻结回快照（0.9.50「新行不与转场共演」由禁动画扩为冻结派生，变更落定后一趟呈现、最终状态逐值不变）；呈现连续性——呈现封面驻留单点（syncRowRegistry 对账点呈呈现集 fid、MediaDecode.updateHomeCoverPins 集变才动登记、pinSessionBegin 收编扩双池 standard 优先序 + AJ194-2 字面恰一守恒），封面面任何重挂载恒 via=pin 同步直达、不再押 NSCache 尽力驻留。Diag 新行 IMG homepin set 已登记 DC181 media 锚；create_transition 场景扩同回合新建+打开窗扫步（窗内行派生/封面注册两零断言）。组号 [202]（[201] 为天气区级线 WD201、合流时置于本组之前，总判清单序随合流对账））"
# CF202 机制锁（结构/接线判据；负对照见报告
# §六：摘在飞接线/摘冻结消费/摘驻留驱动任一→ 对应锁恰红）：
CF202OUT=$(python3 - "$TRANS" "$HOMEALL" "$MDECALL" "$BSCENALL" "$DCOV" <<'PYEOF'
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
# 改判（2026-12-27）：endSession 内 assume-
# Isolated 重锁段入体，固定字窗截断
# setFlight；改认函数体界（至下一
# TRANSITION 注）+ 重锁<closeSession<
# setFlight(false) 序位，强度不降。
endsess = seg(tr, "private func endSession(",
              "/// TRANSITION")
chk("flight_endsession",
    0 <= endsess.find("relock(")
    < endsess.find("closeSession(")
    < endsess.find("setFlight(false"))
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
sync = seg(ho, "func syncRowRegistry()",
           span=1500)
# 判据改判（fix_persist_premutation_leak）：
# 封面源集改落盘态账本先行——sync 段须见
# persistedCoverPair 先行 + coverPair 兜底 +
# updateHomeCoverPins 驱动；窗口随函数体放宽
# 段锚去 private 形（段体判据不变）。
chk("homepin_drive",
    "updateHomeCoverPins(" in sync
    and "persistedCoverPair(" in sync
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
# 段尾锚改判（第二轮拆分 F 道）：snapshotRestore
# DrillSteps 迁 Restore 分册后去 private 形，
# 段尾锚随迁（段体判据不变）。
steps = seg(bs, "static func bgApplyInstantSteps",
            "static func snapshotRestoreDrillSteps")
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

echo "[203] 种子占位文可执行覆盖全锁（feat_seed_placeholder_coverage，用户 2026-12-01 裁定六串覆盖全、消灭人工抽验格：[199]/[200] 只锁写入点经键解析（静态），「新建时实际写入值 == 当前语言包解析值」此前无可执行面、0.9.97 装机判读只能人工抽验。本组锁覆盖矩阵完整性——六串逐串必须有归属的可执行覆盖锚：图文/行内/链接四串双端（原生桥场景 seed_placeholder_roundtrip 五语真跑读回 + Web 探针 probe_seed_placeholder 五语真跑读回落盘），callout/list 两串 Web 写点由 ops.rs cargo 两测守 + 原生侧负覆盖（场景断言转换不写种子串、且原生写入面恒不经这两键解析）。缺任一格即红。组号 [203]（[201] 天气区级、[202] 新建过渡闪为同乘 0.9.98 的先行线占用）；2026-12-02 补轮改判（fix_seed_scenario_ja_tw_rounds，主线桥跑实证缺口）：原生场景原三轮（zh-CN/ko-KR/en-US）缺 ja-JP/zh-TW，补至五语惯序（LangStore.codes 序 zh-CN/zh-TW/en-US/ja-JP/ko-KR）+ seedBank 夹具 24→38 段（五轮 35 段 + 余 3 备荒，沿原余量设计）+ 新增 SP203-6 语言集锁/SP203-7 容量锁）"
SP203PROBE=../../../../tests/probe_seed_placeholder.mjs
SP203RUNALL=../../../../tests/l1_manifest.json
# SP203-1 原生场景三件在位：目录注册 +.seedBank 夹具 + 场景枚举本体。取材改判（第二轮拆分 D 道）：
# 注册迁 Driver分册、seedBank 夹具迁 Fixture 分册——前两锚改读 UITESTALL 族合读面（判据不变）。
if census @f "$UITESTALL" 'name: "seed_placeholder_roundtrip"' P 'case seedBank' P @f "$UITESTMED" \
   'enum UITestScenarioSeedPlaceholder' P; then
  ok "SP203-1 原生场景 seed_placeholder_roundtrip 注册 + seedBank 夹具 + 场景枚举在位"
else
  bad "SP203-1 原生种子场景缺件（reg=$(grep -c 'seed_placeholder_roundtrip' "$UITESTALL") fixture=$(grep -c 'case seedBank' "$UITESTALL"))"
fi
# SP203-2 Web 探针在位 + run_all 登记 +探针覆盖四串 Web 写点键名。
if census @f "$SP203RUNALL" 'probe_seed_placeholder' P @f "$SP203PROBE" 'media.imgtext_seed' P \
   'media.imgtext_row_seed' P 'editor.inline_seed' P 'editor.link_seed' P && [ -f "$SP203PROBE" ]; then
  ok "SP203-2 Web 探针 probe_seed_placeholder 在位 + run_all 登记 + 四串写点覆盖"
else
  bad "SP203-2 Web 种子探针缺件/未登记"
fi
# SP203-3 callout/list 的 Web 可执行覆盖 =ops.rs cargo 两测（断言写入值逐字 ==zh-CN 解析值，与
# FS200-4 包值锁链式闭合）。双态合流批改判（2026-12-06）：true_form 两测随真型产出
if census @f "$WEBOPS" 'fn md_source_callout_seed' P 'fn md_source_list_seed' P; then
  ok "SP203-3 callout/list Web 覆盖 = ops.rs cargo 两测在位（md_source_callout/list_seed）"
else
  bad "SP203-3 ops.rs cargo 种子两测缺失"
fi
# SP203-4 原生负覆盖前提：原生写入面恒不经 callout/list 两键解析（无同写点为构造事实；
# 将来若新增写点本锁先红、矩阵重定）。
if census @f "$EMODELALL" 'Lang.t("editor.callout_seed")' =0 'Lang.t("editor.list_seed")' =0; then
  ok "SP203-4 原生侧 callout/list 无写点（负覆盖前提成立）"
else
  bad "SP203-4 原生侧出现 callout/list 种子写点——覆盖矩阵须重定"
fi
# SP203-5 覆盖矩阵完整性：六串逐串归属对账（场景含六串键名 = 四正串断言 + 两串负覆盖名单；
# 探针含四串；cargo 两测在位）。
if python3 - "$UITESTALL" "$SP203PROBE" "$WEBOPS" <<'PYEOF'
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
        fn = {"editor.callout_seed": "md_source_callout_seed",
              "editor.list_seed": "md_source_list_seed"}[key]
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
# SP203-6 语言集锁：原生场景 roundStep 轮次序列恰为五语惯序（LangStore.codes 序），
# 缺轮/多轮/乱序即红（2026-12-02 补轮批）。
# SP203-7 夹具容量锁：seedBank 段数 ≥ 轮数
if python3 - MomentBridgeUITestFixture.swift "$UITESTMED" <<'PYEOF'
import re, sys
# 拆分沿革：roundStep 轮次在 Media 件、seedBank
# 容量字面原在 UITest 核心件，第二轮拆分 D 道
# 后迁 Fixture 分册——取材随迁 Fixture+Media
# 双文件合读（口径不变）。
uitest = open(sys.argv[1], encoding="utf-8").read() \
    + open(sys.argv[2], encoding="utf-8").read()
rounds = re.findall(r'roundStep\("([a-zA-Z-]+)"\)', uitest)
want = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
problems = []
if rounds != want:
    problems.append(
        "rounds %s != five-lang order %s"
        % (rounds, want))
m = re.search(
    r'case \.seedBank:\s*\n\s*nodes = '
    r'\(1\.\.\.(\d+)\)', uitest)
if not m:
    problems.append("seedBank capacity literal missing")
else:
    cap = int(m.group(1))
    if cap < 35 or cap < len(rounds) * 7:
        problems.append(
            "seedBank cap %d < rounds*7=%d (min 35)"
            % (cap, len(rounds) * 7))
if problems:
    print("SP203-6/7:", "; ".join(problems))
    sys.exit(1)
sys.exit(0)
PYEOF
then
  ok "SP203-6/7 原生场景五语轮次齐全（惯序 zh-CN/zh-TW/en-US/ja-JP/ko-KR）+ seedBank 容量 ≥35"
else
  bad "SP203-6/7 原生种子场景语言集/夹具容量缺格"
fi
echo "[220] 手势预览页补「长按多选」条（audit_gesture_preview_multiselect_20261203，用户 2026-12-03 问询核查：P-02 列表多选手势此前双端手势页与双端种子指南均无条目，本组补齐并锁。锁机制面：原生/Web 手势页条目在位与序位（左滑之后、长按拖拽之前）、五语两键 parity、双端种子指南试行条（原生 g17 / Web dg13）；行为面由 Web probe_gestures 与装机手势页走查守。负对照：摘任一条目/任一语键/任一试行条 → 对应子项即红）"
# GM220-1..4 单点 python 对账（子项失败逐名回报）。
GM220OUT=$(python3 - <<'PYEOF'
import json, os, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
gv = rd("MomentUserGuide.swift")
lib = rd("MomentLibrary.swift")
icons = rd("MomentIcons.swift")
wset = rd("../../web/src/settings.rs")
wmain = rd("../../web/src/main.rs")
wguide = rd("../../web/src/guide.rs")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
def seg(text, start, end):
    i = text.find(start)
    if i < 0: return ""
    j = text.find(end, i + len(start))
    return text[i:j] if j >= 0 else text[i:]
gseg = gv
isw = gseg.find('"gestures.swipe_name"')
ims = gseg.find('"gestures.multiselect_name"')
ilp = gseg.find('"gestures.longpress_name"')
need("GM220-1 native-row", ims >= 0
     and '"gestures.multiselect_desc"' in gseg
     and "Icons.checklist" in gseg)
need("GM220-1 native-order",
     isw >= 0 and ilp >= 0 and isw < ims < ilp)
need("GM220-1 icon-source",
     'static var checklist: String' in icons
     and '("checklist", "checklist")'
     in rd("MomentIconPack.swift"))
langdir = os.path.join("..", "..", "web", "lang")
counts = []
for name in ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"):
    try:
        pack = json.load(open(os.path.join(
            langdir, name + ".json"), encoding="utf-8"))
    except Exception:
        problems.append("GM220-2 lang unreadable " + name)
        continue
    counts.append(len(pack))
    for k in ("gestures.multiselect_name",
              "gestures.multiselect_desc"):
        if not pack.get(k):
            problems.append("GM220-2 key missing "
                            + name + " " + k)
    if name == "zh-CN":
        need("GM220-2 zh-value",
             pack.get("gestures.multiselect_name")
             == "长按多选"
             and pack.get("gestures.multiselect_desc")
             == "长按任意一篇笔记进入多选，可合并导出 ZIP 或一起删除。")
if len(set(counts)) > 1:
    problems.append("GM220-2 key count mismatch")
# 行表单源改判（270 整批合入；2026-12-30 孤儿
# 手势预览页退役并指南）：Web 手势行抽
# GESTURE_ROWS 常量单源、指南第四组唯一消费，
# 锁认单源行表本体 + 指南消费在位 + 独立页/
# 路由零残留，序位判据不变。
wseg = seg(wset, "pub(crate) const GESTURE_ROWS",
           "fn start_backup_export")
# 行数 6->7 改判（2026-12-06 主干合并批）：Web 手势页
# 随 2026-12-04 头像条定案增至 7 行（长按换头像），
# 锁随机制更新、序位判据不变。
# 改判（2026-12-27 B族清账）：行表加第四字段语义色（--icon-*），
# 判据认行名前三字段+四元行表，序位/行数判据不变。
need("GM220-3 web-row",
     '("todo", "gestures.multiselect_name", '
     '"gestures.multiselect_desc",' in wseg
     and "[(&str, &str, &str, &str); 7]" in wseg
     and "GESTURE_ROWS" in wguide
     and "GesturesView" not in wset
     and "GesturesView" not in wmain
     and '"gestures"' not in wmain)
wsw = wseg.find('"gestures.swipe_name"')
wms = wseg.find('"gestures.multiselect_name"')
wlp = wseg.find('"gestures.longpress_name"')
need("GM220-3 web-order",
     wsw >= 0 and wlp >= 0 and wsw < wms < wlp)
need("GM220-4 native-seed", '"id":"g17"' in lib
     and "长按列表里任意一篇笔记进入多选" in lib)
need("GM220-4 web-seed", '"dg13"' in wmain
     and "长按列表里任意一篇笔记进入多选" in wmain)
if problems:
    print("GM220 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("GM220 OK")
PYEOF
)
if [ "$GM220OUT" = "GM220 OK" ]; then
  ok "GM220-1..4 手势页多选条双端在位/序位 + 图标单源 + 五语两键 parity/zh 值 + 双端种子试行条 g17/dg13"
else
  bad "GM220 手势页多选条漂移：$GM220OUT"
fi


echo
echo "[204] 天气位置名按语言覆盖（fix_native_weather_lang_coverage：双端语言传递 G-5 已接通且映射与和风官方取值域逐值吻合，缺口在覆盖与一处在飞污染面——① qweatherLang 映射表值此前无锁（WI140-4 只数喂参点位），错值可全绿过门；② 缓存读端 lang 守卫未锁；③ WEATHER fetched 记行无 lang 字段，判读/活验无从对账每趟取数实际所用提供方语言；④ 无活验场景（G-5 报告 §7 留账未跑真实取数）；⑤ fetch 在飞窗内语言切换时旧语言结果会按完成时语言写缓存/置值/打点（writeCache 戳与数据语言分家、被读端守卫误认）。根治 = 语言世代守卫（与 key 世代 W-T1 同型：LangStore.code 变更自增、fetch 入口捕获、两落盘块与两置值点同验、作废经 refreshPending 续跑重拉）+ fetched 双行加 lang= 字段 + 桥景 weather_lang_roundtrip 活验（切语言→刷新→lang 证据断言 + 脚本形态分档）+ 本组锁。组号 [204]：0.9.98 组版序第四（[201] 区级/[202] 过渡闪/[203] 种子覆盖），合流时 ALL PASS 清单并 [197]–[203] 一并对齐）"
# WL204-1：qweatherLang 映射表单源（A6 下沉：
#  core weather::qweather_lang 四显式臂 + _
#  臂 zh 兜 zh-CN，与规范表全等）。
# WL204-2：双端接线（原生门面转调 FFI、Web 直调
#  core；双端本地表零残留）。
WL204OUT=$(python3 - "$WEATHER" "$BSCENALL" "$DCOV" ../../web/src/weather.rs ../../../crates/core/src/weather.rs <<'PYEOF'
import sys, re
weather = open(sys.argv[1], encoding="utf-8").read()
bscen = open(sys.argv[2], encoding="utf-8").read()
dcov = open(sys.argv[3], encoding="utf-8").read()
rust = open(sys.argv[4], encoding="utf-8").read()
core_weather = open(sys.argv[5], encoding="utf-8").read()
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

qr = seg(core_weather, "pub fn qweather_lang")
rs = dict(re.findall(
    r'"([a-z]{2}-[A-Z]{2})" => "([a-z-]+)"', qr))
if rs != CANON or '_ => "zh"' not in qr:
    problems.append("WL204-1 core qweather_lang table mismatch")
ql = seg(weather, "func qweatherLang")
if "weatherQweatherLang(" not in ql:
    problems.append("WL204-2 swift qweatherLang facade not on FFI")
if "moment_core::weather::qweather_lang" not in rust:
    problems.append("WL204-2 web qweather_lang not on core")
if "fn qweather_lang" in rust:
    problems.append("WL204-2 web local qweather_lang residue")

rc = flat(seg(weather, "func readCache"))
if '(obj["lang"]as?String)==LangStore.shared.code' not in rc:
    problems.append("WL204-3 readCache lang guard missing")
if "LangStore.shared.$code" not in weather \
        or "langGeneration += 1" not in weather:
    problems.append("WL204-3 lang generation feed missing")
# 312 present 单点三源同守卫（旧双呈现点+双落盘=4，单点化后呈现1+落盘2=3，判据不降）
if weather.count("langGen == self.langGeneration") < 3:
    problems.append("WL204-3 langGen landing guards < 3")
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
  ok "WL204-1..5 lang 映射 core 单源表 + 双端接线 + 缓存读端语言守卫/语言世代 + fetched lang 记行 + 活验景注册与证据断言"
else
  bad "WL204 天气位置名语言覆盖漂移：$WL204OUT"
fi
echo

echo "[205] 媒体调度根治锁（feat_media_scheduling，用户 2026-12-01 17:20 裁：什么情况读什么、读哪里、写哪里，调度从根处理好、避免再出现类似情况）：门一普查证调度缺位面四处——首页 URL 封面被驻留集排除（pin 集只收 fid、预热以附件字节为源）、loader 驻留挂等只挂 fid 支（URL 面即便入集也自起网络路）、头像在调度外私自全尺寸直解（无桶无池无记账）、bg/ext 两派生缓存逐出无声。根治 = MediaDecode 文件头立「媒体调度契约」六条（呈现同步可达/解码单点/落点唯一/逐出有账/预取有界/呈现帧禁同步解码）+ 驻留键集泛化源键（pinSessionBegin/pinSettle 改 sources+maxPixel 形、编辑器调用点随改、prefetch(fileIds:) 编辑器路逐字不动）+ 新增 prefetch(sources:) 源键预热（fid 三级/URL 网络支、并发 ≤4、收口单点 settle 空集也落定）+ updateHomeCoverPins 改呈源键集（syncRowRegistry 以 coverPair 双分量呈报）+ loader 挂等改 fid/URL 统一门（回落分发 startAsync 单点）+ 头像收口 avatarImage（SHA256 键、头像桶 600、头像池 16MB）+ bg/ext 逐出记账三行并登记 DC181 media 锚。旧锁改判两处（判据不降、留账报告）：SK178 prefetch_settle 字面随泛化改源键形恰二、CF202 homepin_def 集字面改源键形。组号 [205]（合流序 [201]→[202]→[203]→[204]→[205]，[203][204] 在并行线、合流时置于本组之前，总判清单随合流对账））"
# MS205 机制锁（结构/接线判据；负对照见报告
# §五：sync 只传 fid/挂等门退回 fid 支/摘bg 记行/Home 副本加直解任一 → 对应锁恰红）：
MS205OUT=$(python3 - "$MDECALL" "$HOMEALL" "$EMODELALL" "$IMGCORE" "$DCOV" . <<'PYEOF'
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
sync = seg(ho, "func syncRowRegistry()",
           span=1400)
# 集字面改判（fix_cover_register_forensics
# [211]）：呈报源集由内联式改预抽单变量
# coverSources（与取证记行 rowsync 同出
# 一变量、保证记行所记即呈报所呈），判据
# 以 sources: 呈报——判据不降反增（旧形
chk("home_sources",
    "urlString: pair.1" in sync
    and "fileId: pair.0" in sync
    and "shown.filter" in sync
    and "sources: coverSources" in sync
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
            "MomentEditorView.swift",
            # 桥探针夹具解码自有合成夹具字节判
            # 尺寸（非呈现面，线 AS img_opt 面）。
            "MomentBridgeExportProbeFixture.swift",
            # 分享内容卡首图解码自有导出文件表字节
            # （导出动作面非呈现帧，272批E）。
            "MomentEditorModelDragExport.swift"}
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


echo "[206] 孤儿数据彻底回收治理（feat_orphan_reclamation，用户 2026-12-01 令：孤儿附件/笔记/图片等彻底删除后也要清除、不许堆积成垃圾堆）：普查定格的主堆积路 = 编辑内删块/删图/换图、画廊删项只改备忘内容（upsert），失引字节与清单条目要等下一次任一篇定删才被 remove_memo 同事务快路顺带扫——长期不定删即无限堆积；另死篇头像条目（avatars_json）旧形态定删从不摘、永久滞留。根治 = 回收单点不二：storage reclaim_orphans_tx 仍是唯一实现（remove_memo 快路与新公开入口 Store::reclaim_orphans 兜底扫同归此点），引用扫描同事务双读对账（两遍逐值一致才动刀、不一致/未成 skipped 零回收），头像面同程按存续集摘死条目（avatars_json 不可解析为对象时仅头像面跳过 avatars_skipped、不连坐附件面）；FFI 新方法 reclaim_orphans 统计行与 remove_memo 同形尾加 avatars/avbytes/avskip（bindings 已重生、契约 checksum 16230 同步入 ffi 契约测试）；端侧 OrphanSweep 启动调度（MomentLaunch.swift，挂 Library.load 完成收尾）：FFI 扫后台跑、端侧账回主队列（回收 fid 的派生图 + 名册/类型注册表同摘，与定删漏斗同形）、MediaThumbStore.reconcile 按活附件集清派生残留、UITest 夹具扫按场景清理同路实删但减 journal 未终结 run（running/awaiting_manual_reopen）的跨重启保护集；Diag 记行 ATTACH sweep（含 avatars/avbytes）/ATTACH sweep skipped/IMG thumb reconcile/UITEST fixture sweep 已登 DC181（library/media 模块锚）；补（用户 2026-12-01 18:00 裁）：桥快照无清单 zip（铸造中途被杀、不在清单内）按文件 mtime 超 7 天清——pruneSnapshots 同链尾接纯核 sweepUnlistedSnapshotZips（与清单面共用同一 7 天 cutoff、清单内快照一律不碰、只删 zip 本体不动清单、逐个记行 BRIDGE snapshot orphan pruned（name/mtime/bytes）+ 总量行、锚已登 DC181 bridge 模块），OR206-7 结构锁 + 抽段 swiftc 三态实跑（无清单 8 天清/1 天留/清单内 8 天留）。负对照 = storage cargo 测 sweep_negative_controls（共享/待删/画廊旧形裸串/背景四形态引用逐个无损）+ sweep 跳过口径两测。本组判定行注：[201]-[205] 为兄弟线组号、组版合流时交错并入累计清单，本线先行只列 [206]）"
OR206OUT=$(python3 - "$STORAGE_RS" "$FFI_RS" "$LIBALL" "$LAUNCH" "$MDECALL" "$DCOV" ../bindings/moment_ffi.swift <<'PYEOF'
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
               # 改判（fix_cover_fid_follow）：夹具扫
               # 删除入口由用户软删通道改走静默内部
               # 入口 removeSilently（与 softRemove
               # 共享登记核心、后接同一定删漏斗——
               # 本组判据的漏斗意图不变，commit 标
               "removeSilently(item)",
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
# OR206-7 桥快照无清单 zip 清扫（用户2026-12-01 18:00 裁补入本线）：结构锁（清扫核唯一、
# pruneSnapshots 同链尾接、清单集与 cutoff 同源、记行形态、DC181清单内 8 天留，非 zip 负对照、总量与
OR2067OUT=$(python3 - "$BTOOLSALL" "$DCOV" <<'PYEOF'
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
python3 - "$BTOOLSALL" "$T206D/sweep.swift" <<'PYEOF'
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

let orphanBytes = 111
plant("snap-unlisted-old.zip", bytes: orphanBytes,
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
check(r.freed == orphanBytes, "freed-plant got \(r.freed)")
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
    check(pruned[0].contains("bytes=\(orphanBytes)"),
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
echo "[207] 媒体调度四维保障锁（feat_media_scheduling_4dim，用户 2026-12-01 17:36/17:37 裁：调度根治同时保障实时性/准确性/完整性/可靠性；头号验收例 = 笔记内图片更新或删除后呈现面仍显旧图）：门一审计（变更×呈现面收敛矩阵，见报告）证四缺口——prime 只摘块桶一桶（全尺寸/背景原图两桶残留旧解码、同 fid 换字节后图片页与背景呈旧图）、已挂载面无收敛路径（键不变则闸门恒 skip、loader 永不重探）、落存点无世代守卫（失效前读入的在飞旧解码可回填覆新真值）、整库替换两漏斗对媒体层零失效（新库同 fid 异字节全域串图）+ 定删回收只摘派生盘与注册表（内存解码层未摘）。根治收敛调度单点 = MediaDecode 立单一失效通道（invalidate(fid:) 全层摘除 + 世代推进 + IMG invalidate 记行 + 通知广播；invalidateAllMedia 整库整层作废）+ 内容世代令牌（五落存点入场捕获/落存校验）+ ImageLoader 订阅广播以闸门 forceReload 同键重载收敛 + 三漏斗接线（prime 内部化/commitStagedImport 与 bridgeRestoreFromSnapshot 在 importBackup 成功后、removeMemoWithReclaim 回收 id 集）。实跑锚 = 场景 media_content_convergence（同 fid 换字节编辑不关红→蓝/换 fid 黄/删块封面跟随绿/定删后探针全 miss+派生盘全无）。组号 [207]（合流序接 [205] 后、为 0.9.98 组版第七件；[203][204][206] 在并行线、总判清单随合流对账）"
# MD207 机制锁（一般不变量判据：变更经单一失效通道即时广播、各呈现面只消费带世代的真值；负对照见报告
# §五：摘导入失效/摘 image 落存守卫/摘 loader 订阅/失效漏一桶任一 → 对应锁恰红）：
MD207OUT=$(python3 - "$MDECALL" "$LIBALL" "$IMGCORE" "$DCOV" "$UITESTALL" . <<'PYEOF'
import sys, glob, os
md = open(sys.argv[1]).read()
lib = open(sys.argv[2]).read()
il = open(sys.argv[3]).read()
dc = open(sys.argv[4]).read()
ut = open(sys.argv[5]).read()
appdir = sys.argv[6]
bad = []
def chk(name, cond, detail=""):
    print(("MD207 OK " if cond else "MD207 FAIL ")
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
# INV-1 单一失效通道：invalidate 定义恰一、prime
# 体内只经 invalidate（不再手摘各层）、派生盘与
# 背景派生摘除的调用面收敛（消费面零私自失效）。
prime = seg(md, "static func prime(", span=1500)
chk("channel_single",
    md.count("static func invalidate(fid:") == 1
    and "invalidate(fid: fileId)" in prime
    and "coverCache.removeObject" not in prime
    and "MediaThumbStore.remove" not in prime)
thumb_files = sorted(os.path.basename(p)
    for p in glob.glob(os.path.join(appdir, "*.swift"))
    if "MediaThumbStore.remove(fid:" in open(p).read())
launch = open(os.path.join(appdir,
    "MomentLaunch.swift")).read()
dele = open(os.path.join(appdir,
    "MomentLibraryDeletion.swift")).read()
gen = open(os.path.join(appdir,
    "MomentMediaGeneration.swift")).read()
# 普查集改判（0.9.98 组版）：[206] 启动清扫
# （ATTACH sweep）对已回收孤儿 fid 摘派生盘，
# 属回收面定名点（fid 已无任何备忘引用、非内
# 容失效旁路）；集扩至三文件、逐文件恰 1，
# 恰 1 与族合读面恰 1 判据不变。
chk("channel_thumb_census",
    thumb_files == ["MomentLaunch.swift",
                    "MomentLibraryDeletion.swift",
                    "MomentMediaGeneration.swift"]
    and lib.count("MediaThumbStore.remove(fid:") == 1
    and md.count("MediaThumbStore.remove(fid:") == 1
    and launch.count("MediaThumbStore.remove(fid:") == 1
    and dele.count("MediaThumbStore.remove(fid:") == 1
    and gen.count("MediaThumbStore.remove(fid:") == 1,
    ",".join(thumb_files))
bgv_files = sorted(os.path.basename(p)
    for p in glob.glob(os.path.join(appdir, "*.swift"))
    if "removeBgVisual(for:" in open(p).read())
# 普查集随迁改判（第二轮拆分 B 道）：remove-
# BgVisual 调用点随 invalidate 迁 Generation
# 分册（定义在 Bg 分册、声明形不入普查字面），
# 集改 Generation 单文件、族面恰 1 不变。
chk("channel_bgvisual_census",
    bgv_files == ["MomentMediaGeneration.swift"]
    and md.count("removeBgVisual(for:") == 1,
    ",".join(bgv_files))
# INV-2 失效桶完备：invalidate 段内全桶/双 pin 键/
# 背景派生/封面池/派生盘/世代/广播/记行全在位。
inv = seg(md, "static func invalidate(fid:",
          end="static func invalidateAllMedia")
chk("invalidate_buckets",
    "maxPixel: nil" in inv
    and "maxPixel: blockMaxPixel" in inv
    and "maxPixel: backgroundMaxPixel" in inv
    and "maxPixel: coverMaxPixel" in inv
    and inv.count("pinRemove(cacheKey:") >= 2
    and "removeBgVisual(for: key)" in inv
    and "coverCache.removeObject" in inv
    and "MediaThumbStore.remove(fid: fid)" in inv
    and "bumpFidGeneration(fid)" in inv
    and "contentChangedNotification" in inv
    and "IMG invalidate fid=" in inv)
# INV-3 整库失效：本体整层作废全在位 + 两漏斗在
# importBackup 成功后接线（调用点恰二）。
# 改判（0.9.107 合流，P-05 合并导入）：合并提交
# 同为整库内容变更，commitStagedMerge 在
# 调用点恰三，增合并段顺序腿，判据形态不变。
inva = seg(md, "static func invalidateAllMedia(",
           end="/// 选图回程预热")
chk("invalidate_all_body",
    "cache.removeAllObjects()" in inva
    and "coverCache.removeAllObjects()" in inva
    and "bgCache.removeAllObjects()" in inva
    and "extCache.removeAllObjects()" in inva
    and "avatarCache.removeAllObjects()" in inva
    and "pinImages.removeAll()" in inva
    and "MediaThumbStore.removeAll()" in inva
    and "globalGeneration += 1" in inva
    and "IMG invalidate all reason=" in inva
    and "contentChangedNotification" in inva)
imp = seg(lib, "func commitStagedImport()",
          end="func commitStagedImportAsync")
mrg = seg(lib, "func commitStagedMerge()",
          end="func commitStagedImportAsync")
rst = seg(lib, "func bridgeRestoreFromSnapshot(",
          span=4500)
chk("invalidate_all_wiring",
    lib.count("MediaDecode.invalidateAllMedia(")
    == lib.count('invalidateAllMedia(\n            reason: "import")')
    + lib.count('invalidateAllMedia(\n            reason: "restore")')
    and "invalidateAllMedia" in imp
    and imp.find("importBackup")
        < imp.find("invalidateAllMedia")
    and "invalidateAllMedia" in mrg
    and mrg.find("applyMergeBackup")
        < mrg.find("invalidateAllMedia")
    and "invalidateAllMedia" in rst
    and rst.find("importBackup")
        < rst.find("invalidateAllMedia"))
# INV-4 落存世代守卫：五落存点入场捕获 + 落存校
# 验全在位（image 落存校验须先于池写点）。
imgf = seg(md, "static func image(for key",
           end="static func cachedImage")
chk("guard_image",
    "generationToken(for: key)" in imgf
    and "generationIsCurrent(token, for: key)" in imgf
    and imgf.find("generationIsCurrent")
        < imgf.find("cache.setObject"))
dsk = seg(md, "static func diskImage(",
          end="── 头像调度")
chk("guard_disk",
    "generationToken(for: key)" in dsk
    and "generationIsCurrent(token, for: key)" in dsk)
sto = seg(md, "static func store(_ img",
          end="static func diskImage(")
chk("guard_store",
    "token: GenerationToken" in sto
    and "generationIsCurrent(token, for: key)" in sto)
bgv = seg(md, "static func bgVisual(for key",
          end="static func removeBgVisual")
chk("guard_bgvisual",
    "generationToken(for: key)" in bgv
    and "generationIsCurrent(token, for: key)" in bgv)
ext = seg(md, "static func extendStrips(",
          end="高斯模糊单点")
chk("guard_extstrips",
    "generationToken(for: key)" in ext
    and "generationIsCurrent(token, for: key)" in ext)
# INV-5 呈现面收敛：闸门 forceReload 武装 + loader
# 订阅广播并以存档参数同键重演。
ldr = seg(md, "final class ImageLoader",
          end="final class BgVisualLoader")
chk("loader_convergence",
    "mutating func forceReload()" in il
    and "armedReload" in il
    and "contentChangedNotification" in ldr
    and "addObserver" in ldr
    and "gate.forceReload()" in ldr
    and "lastLibrary = library" in ldr
    and "removeObserver" in ldr)
# INV-6 删除侧接线：定删回收收口段内经失效单点同
# 摘内存解码层（与派生盘摘除并列）。
rec = seg(lib, "func removeMemoWithReclaim",
          span=3200)
chk("reclaim_wiring",
    "MediaDecode.invalidate(fid: fid)" in rec
    and "MediaThumbStore.remove(fid: fid)" in rec)
# INV-7 诊断锚与实跑锚：DC181 登记 IMG invalidate
# + 场景目录与关键断言名在位。
chk("diag_and_scenario_anchor",
    '"IMG invalidate"' in dc
    and 'name: "media_content_convergence"' in ut
    and "UITestScenarioMediaConvergence" in ut
    and "samefid_tone_blue" in ut
    and "purge_probes_miss" in ut)
print("MD207 BAD " + ",".join(bad) if bad
      else "MD207 ALL OK")
sys.exit(1 if bad else 0)
PYEOF
)
MD207CODE=$?
printf '%s\n' "$MD207OUT"
if [ "$MD207CODE" = 0 ]; then
  ok "MD207 媒体四维保障锁全过（单一失效通道/桶完备/整库失效接线/五落存世代守卫/loader 收敛/回收接线/诊断与场景锚）"
else
  bad "MD207 媒体四维保障锁漂移（见上 MD207 行）"
fi

echo


echo
echo "[208] 导入后演示篇回填根治锁（fix_demo_backfill_after_import：种子生命周期标记与库同生共死——判定证据收敛到库内三居所（core BackupFile.seedDemoBackfilled 字段 / SQLite meta 三键 / IDB 信封同名字段），导入 swap 同事务收口（盖 demo 戳 + 清旧库欠账/指南两旗），sync/replace 单调盖戳、导出与 worker load_all 双向桥接；设备级旧标记（Web localStorage / 原生 UserDefaults）退役为收编来源、禁止再写。行为面由 storage/ffi cargo 测 + Web 探针 probe_demo_backfill_import 实跑守（2026-12-03 改判后六例：导入非空零回填/旧存量非空零补入/标记脱钩零回填/空库整集播种/已收口空库零播种/导入空备份零重播），本组锁机制形态（触发改判锁见 [214]）。组号 [208]）"
COREBK=../../../crates/core/src/backup.rs
STORRS=../../../crates/storage/src/lib.rs
WORKERRS=../../storage-worker/src/lib.rs
FFIRS208=../../../crates/ffi/src/lib.rs
WEBMAIN=../../web/src/main.rs
WEBSET=../../web/src/settings.rs
WEBIDB=../../web/src/idb.rs
# DB208-1 core 字段在位（serde 名与字段名）。
if census @f "$COREBK" '"seedDemoBackfilled"' P 'pub seed_demo_backfilled: bool' P; then
  ok "DB208-1 core BackupFile.seedDemoBackfilled 字段在位（旧备份缺省 false、false 不产出）"
else
  bad "DB208-1 core 种子收口字段缺失"
fi
# DB208-2 storage：swap 段同事务收口三键 + sync/replace 单调盖戳两处 + 导出读 meta 桥。
SWAPSEG=$(awk '/fn swap_library\(/{f=1} f{print} f&&/^    }$/{exit}' "$STORRS")
if census @e SWAPSEG "$SWAPSEG" 'SEED_DEMO_BACKFILL_KEY' P 'SEED_INCOMPLETE_KEY' P 'GUIDE_REFRESH_KEY' P @f \
   "$STORRS" 'meta(SEED_DEMO_BACKFILL_KEY)' P \
   && [ "$(cntF 'if backup.seed_demo_backfilled' "$STORRS")" -ge "$(cntF 'fn sync_library(' "$STORRS")" ] \
   && [ "$(cntF 'if backup.seed_demo_backfilled' "$STORRS")" -ge 1 ]; then
  ok "DB208-2 storage swap 同事务收口（盖戳+清欠账/指南旗）+ sync/replace 单调盖戳 + 导出桥"
else
  bad "DB208-2 storage 种子收口形态漂移（swap 三键/单调盖戳/导出桥）"
fi
# DB208-3 worker load_all 桥（SQLite meta → 模型字段）。
if census @f "$WORKERRS" 'SEED_DEMO_BACKFILL_KEY' P; then
  ok "DB208-3 storage-worker cmd_load_all 经 SEED_DEMO_BACKFILL_KEY 桥接模型字段"
else
  bad "DB208-3 worker load_all 桥缺失（Web 双写面读不到库内戳）"
fi
# DB208-4 FFI meta 三方法：ffi 导出 + bindings +契约断言计数 31（0.9.98 组版改判：23 基线 +[206]
# reclaim_orphans 1 + [208] meta 3 = 27；0.9.107 合流改判：[218] attachment_sizes_json协议白名单、
# core 单源直出），合计 33；同日 C1 规则单源 +2（looks_like_math_expression/波次 2
# 改判（2026-12-07）：线 A 退役两死导出render_mathml/run_phase0_checks（FFI 面零消费，core
# render_mathml 本体保留），契约断言 35→33并钉两退役导出在 ffi/bindings 零残留绑血统。判据升级
# python 精确计数普查（PD73 腾位）。Phase 3 +19 至 52；Phase 4 消融合流改判
# （2026-12-07）：新增回收四 FFI 自由函数（格式化二已由 Phase 3 先行），52→56；Phase 3b
# （2026-12-08）：A4 wiki +2、A5 +1、A6 +13 至 72、ios_sync 入店 +1、摘要回退 +1 至 74；
# 导出整链合流 MD +1/斜杠 +2/HTML 块模板十三 +13 至 90（ZIP 重复面销账统一 buildZip）。
DB208OUT=$(python3 - "$FFIRS208" "$BIND" <<'PYEOF'
import pathlib, sys
ffi = pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")
bind = pathlib.Path(sys.argv[2]).read_text(encoding="utf-8")
want = [
    (ffi, "pub fn get_meta", 1),
    (ffi, "pub fn set_meta", 1),
    (ffi, "pub fn remove_meta", 1),
    (bind, "func getMeta(key: String)", 2),
    (bind, "func setMeta(key: String", 2),
    (bind, "func removeMeta(key: String", 2),
    (ffi, "pub fn render_mathml", 0),
    (ffi, "pub fn run_phase0_checks", 0),
    (bind, "func renderMathml", 0),
    (bind, "func runPhase0Checks", 0),
    (ffi, "assert_eq!(uniffi_moment_ffi_checksum", 112),  # 线 AS export_image_data_url +1；2026-12-30 导出汇合 cardLayout +3（export_link_card_html_styled/export_card_layout_css/card_layout_tokens_json，bindings 期望同值）
]
bad = [p for tx, p, n in want if tx.count(p) != n]
print("DB208 FAIL " + ";".join(bad) if bad else "DB208 OK")
PYEOF
)
if [ "$DB208OUT" = "DB208 OK" ]; then
  ok "DB208-4 FFI getMeta/setMeta/removeMeta 三方法齐备（bindings + 契约断言 112（线 AS 导出图片单点 +1、线 AO MD 体积估算 +1、线 AM MD 资产包 +3、导出下沉 A 卡臂 +4、线 I3 文法单源 +2、run-in/kv chip +2、第六合流附件文件面 +2、未解析音乐骨架 +2、行内原子 core +2、导出汇合 cardLayout +3），Phase 3 +19/Phase 4 回收 +4/Phase 3b +16/ios_sync 入店 +1/摘要回退 +1/导出整链 +16，退役两死导出零残留）"
else
  bad "DB208-4 FFI meta 面漂移（$DB208OUT）"
fi
# DB208-4b 合并导入面（P-05）：FFI 三方法 + bindings+ core/storage 合并单点在位（语义断言在 cargo
# 测试：core merge 7 + storage merge_import 4 + ffi往返 1，本锁只锁接线面不漂移）。
STORAGEMERGE="$(dirname "$FFIRS208")/../../storage/src/merge.rs"
COREMERGE="$(dirname "$FFIRS208")/../../core/src/merge.rs"
if census @f "$FFIRS208" 'pub fn preview_merge_backup' P 'pub fn apply_merge_backup' P \
   'pub fn cancel_merge_backup' P @f "$BIND" \
   'func previewMergeBackup(zipPath: String, copyTitleSuffix: String)' P 'func applyMergeBackup()' P \
   'func cancelMergeBackup()' P && [ -f "$STORAGEMERGE" ] && [ -f "$COREMERGE" ]; then
  ok "DB208-4b 合并导入 FFI 三方法 + bindings + core/storage 合并单点齐备"
else
  bad "DB208-4b 合并导入面漂移（FFI/bindings/合并单点缺一）"
fi
# DB208-5 Web 判定面：加载只认模型字段、旧键零写入（只读收编 + 退役删除）、导入 apply 强制置真、
# 信封带字段。
if census @f "$WEBMAIN" 'parsed.seed_demo_backfilled' P 'set_item("moment_seed_demo_backfill_v1"' =0 \
   'remove_item("moment_seed_demo_backfill_v1")' P @f "$WEBSET" 'pkg.backup.seed_demo_backfilled = true' P \
   @f "$WEBIDB" '"seedDemoBackfilled"' P; then
  ok "DB208-5 Web 判定收敛模型字段 + 旧 LS 键零写入（收编/退役在位）+ 导入置真 + 信封同行"
else
  bad "DB208-5 Web 种子判定面漂移（字段判定/旧键写入/导入置真/信封）"
fi
# DB208-6 原生判定面：seedMarker 单点经 FFI 读库内 meta、收编在 load 调用、三键旧
# UserDefaults直读直写形态（forKey: Self.<键>）零残留。
if census @f "$LIBALL" 'func seedMarker(' P 'lib.getMeta(key: key)' P 'adoptSeedMarkers(lib: lib)' P \
   'forKey: Self.demoBackfillKey' =0 'forKey: Self.seedIncompleteKey' =0 'forKey: Self.guideRefreshKey' =0; then
  ok "DB208-6 原生种子判定收敛 seedMarker（FFI 库内 meta）+ 收编在位 + 旧 UD 直访零残留"
else
  bad "DB208-6 原生种子判定面漂移（seedMarker/收编/UD 直访残留）"
fi
# DB208-7 探针在册（文件 + run_all 登记）。
if census @f ../../../../tests/l1_manifest.json 'probe_demo_backfill_import' P \
   && [ -f ../../../../tests/probe_demo_backfill_import.mjs ]; then
  ok "DB208-7 probe_demo_backfill_import 在册并登记 run_all_tests"
else
  bad "DB208-7 探针缺失或未登记"
fi

echo
echo "[209] 派生盘失效同步锁（fix_media_convergence_surface，0.9.98 装机判读红项根治）：[207] 失效通道对派生盘的摘除旧形态为 queue.async 只排队待删——失效广播后已挂载面同键重演的 diskImage 同步直读抢先读到未删旧派生（其世代守卫只防读期间再失效、本案失效在读前已完成、盘面物理滞后于世代号无从察觉），旧派生被回填刚摘净的内存池/驻留层后，prime 新字节在解码汇合点命中缓存旧图永不入池——同 fid 换字节后已挂载面永久呈旧图（真机两轮逐字复现：IMG invalidate 已记行、gen 已递增、tone 等满 8s 仍旧）。根治收敛 MediaThumbStore 单点：remove(fid:)/removeAll 改写队列同步段执行（返回时盘面已净、与世代推进同点成真）+ 失效纪元（fid/全局两级、只在两摘除点推进）+ write 调用段捕获纪元快照、执行段比对不过即弃写（失效前入队的旧写不得写回）。消费面零改动；实跑锚仍为场景 media_content_convergence 第 3 步（主线装机桥跑补跑定级）"
# MC209 机制锁（一般不变量判据：派生盘摘除与世代推进同点同步生效、失效后盘面只许新纪元写入；
# 负对照见报告：remove 改回 async / write摘纪元比对任一 → 对应锁恰红）：
MC209OUT=$(python3 - "$MDECALL" <<'PYEOF'
import sys
md = open(sys.argv[1]).read()
bad = []
def chk(name, cond, detail=""):
    print(("MC209 OK " if cond else "MC209 FAIL ")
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
# TS-1 摘除同步生效：remove/removeAll 删除段在
# 写队列同步段内、无 async 待删形态；纪元推进
# 与删除同点。
rem = seg(md, "static func remove(fid: String)",
          end="/// 启动对账")
chk("remove_sync",
    "queue.sync" in rem
    and "queue.async" not in rem
    and "fidEpochs[fid, default: 0] += 1" in rem)
rema = seg(md, "static func removeAll()",
           end="/// 总量收口")
chk("removeall_sync",
    "queue.sync" in rema
    and "queue.async" not in rema
    and "allEpoch += 1" in rema)
# TS-2 write 纪元守卫：调用段捕获快照、执行段
# 比对且比对先于「已在不重写」的存在性检查
# （旧写连存在性判断都不许碰盘面）。
wrt = seg(md, "static func write(image: UIImage",
          end="/// 摘除某 fid")
chk("write_epoch_guard",
    "let epoch = epochSnapshot(fid: fid)" in wrt
    and "let now = epochSnapshot(fid: fid)" in wrt
    and wrt.find("let now = epochSnapshot")
        < wrt.find("fileExists(atPath: url.path)"))
# TS-3 纪元单点普查：fid 纪元推进恰一（remove）、
# 全局纪元推进恰一（removeAll）、快照面恰三
# （定义 + write 捕获 + 执行段比对），旁路推
# 进/私自快照即红。
chk("epoch_census",
    md.count("fidEpochs[fid, default: 0] += 1") == 1
    and md.count("allEpoch += 1") == 1
    and md.count("epochSnapshot(")
    == md.count("func epochSnapshot(")
    + wrt.count("epochSnapshot(fid: fid)"))
print("MC209 BAD " + ",".join(bad) if bad
      else "MC209 ALL OK")
sys.exit(1 if bad else 0)
PYEOF
)
MC209CODE=$?
printf '%s\n' "$MC209OUT"
if [ "$MC209CODE" = 0 ]; then
  ok "MC209 派生盘失效同步锁全过（摘除同步生效/整库同口径/write 纪元守卫/纪元单点普查）"
else
  bad "MC209 派生盘失效同步锁漂移（见上 MC209 行）"
fi

echo

echo "[210] 内容变更收敛全类锁（fix_cover_fid_follow，0.9.99 装机判读第 6 步红项扩围根治）：普查定因——派生层全以 updatedAt 为键恒新鲜、解码层失效/广播在位，独首页行呈现与行登记两处身份键不含内容戳：行内容（memoRow）为快照纯函数、行子树无节点观察 Library，List 细胞重配置由不含内容戳的行身份 diff 决定 → 首图换 fid/删首图/换序/标题变更在行集序不变时永不达行内容（ItemImageView 的 onChange 机制完好却永不被喂新值，真机两轮：gd 从未 register）；行对账签名又明文排除封面变化，其呈报的封面驻留集（updateHomeCoverPins 吃快照、无 live 读法）恒旧。根治收敛单点：R1 对账签名补封面源键分量（与呈报同一派生出处、封面源变即对账重跑收新集）；R2 列表卡行抽观察型 HomeCardRowView（自观察 Library + liveMemo 现查 + memoRow 本体经闭包注入逐字构造），行内容与细胞重配置解耦、行身份与 List diff 面零变化。并入同族缺陷：首启弹「笔记已删除」——内部清扫（sweepFixtures 等）借用户软删通道，presentUndoToast 延拍呈现（0981 死亡窗根治形态）下同拍 commitPendingDeletion 的收起判据只认已呈现态、漏待呈现态 → 定删后 toast 照弹且撤销已死；根治 (a) 待呈现目标落记 + 收起单点 dismissUndoToast(ifTargeting:) 覆盖双态、定删/恢复两判据同改；(b) 内部清扫改走静默入口 removeSilently（与 softRemove 共享 stagePendingDeletion 登记核心、零 toast arm、零用户意图行），用户通道（首页三手势/桥软删/burst 与 recycle 两景）逐字不动。实跑锚 = 场景 media_content_convergence 全 11 步装机桥跑一次判完（主线判读）"
# CV210 机制锁（一般不变量判据：行内容有独立于细胞 diff 的模型观察通道、对账签名含呈现集全身份、
# 行身份不掺内容戳；收起判据覆盖待呈现态、内部清扫零呈现 arm；负对照见报告：
# 摘行视任一收起判据退回裸形态/静默入口掺 arm → 对应
CV210OUT=$(python3 - "$HOMEALL" "$LIBALL" "$LAUNCH" "$UITESTALL" "$BSCENALL" "$BTOOLSALL" "$HROWSF" "MomentHomeMultiSelect.swift" <<'PYEOF'
import sys
homef = open(sys.argv[1]).read()
lib = open(sys.argv[2]).read()
launch = open(sys.argv[3]).read()
uitest = open(sys.argv[4]).read()
bscen = open(sys.argv[5]).read()
tools = open(sys.argv[6]).read()
hrows = open(sys.argv[7]).read()
bad = []
def chk(name, cond, detail=""):
    print(("CV210 OK " if cond else "CV210 FAIL ")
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
rowview = seg(homef, "struct HomeCardRowView",
              span=2600)
chk("rowview_observe",
    "@ObservedObject var library" in rowview
    and "liveMemo(memoId)" in rowview
    and "content(memo)" in rowview)
chk("rowview_wired",
    homef.count("HomeCardRowView(") == 1
    and "AnyView(memoRow(" in homef)
sig = seg(homef, "private var rowSyncSignatureDerived",
          end="/// 行面状态/动作的模型现查")
chk("signature_cover_key",
    ".cover(for: row.memo" in sig
    and "pair.0 ?? pair.1" in sig)
rowsenum = seg(hrows, "enum HomeListRow", span=3200)
chk("row_identity_clean",
    "updatedAt" not in rowsenum
    and "cover" not in rowsenum)
# 声明锚改判（第二轮拆分）：undoToastPendingId
# 随删除分册跨文件写读放宽 private→internal，
# 锚去 private 形（生命周期判据不变）。工具面
# 取材同批改判：tools 入参改 BTOOLSALL 族面
chk("pending_target_lifecycle",
    "undoToastPendingId = id" in lib
    and lib.count("undoToastPendingId = nil") >= 2
    and "var undoToastPendingId" in lib)
helper = seg(lib, "func dismissUndoToast(ifTargeting",
             span=700)
chk("retract_single_point",
    "undoToastId == id" in helper
    and "undoToastPendingId == id" in helper
    and lib.count("dismissUndoToast(ifTargeting: id)") == 2
    and lib.count("undoToastId == id") == 2
    and lib.count("self.undoToastId == id") == 1)
# 取段随迁（0.9.107 合流，P-02 批量软删）：
# stagePendingDeletion 与 removeSilently 之间新
# 增 softRemoveBatch（用户通道、合法持 toast），
# stage 段尾锚改指其文档注记——段恢复为登记核心
# 本体，纯度判据不变。
stage = seg(lib, "private func stagePendingDeletion",
            end="/// 批量软删")
silent = seg(lib, "func removeSilently",
             end="/// 恢复回收集内任意一篇")
soft = seg(lib, "func softRemove",
           end="/// 待删登记核心")
chk("silent_channel_purity",
    "presentUndoToast" not in stage
    and "presentUndoToast" not in silent
    and soft.count("presentUndoToast(id: item.id)") == 1
    and "stagePendingDeletion(item)" in soft
    and "stagePendingDeletion(item)" in silent)
sweepfx = seg(launch, "private static func sweepFixtures",
              span=2400)
scensweep = seg(bscen, "static func sweep(ctx:",
                span=1500)
chk("internal_sites_silent",
    "removeSilently(item)" in sweepfx
    and "softRemove" not in sweepfx
    and "removeSilently(item)" in scensweep
    and uitest.count("lib.removeSilently(item)") == 2
    and "lib.softRemove(item)" not in uitest)
# 扩源改判（0.9.107 合流，P-02）：行尾段自
# ListRows 迁 MomentHomeMultiSelect.swift，其左滑
# 删除 softRemove 调用面随迁——首页用户调用面
# 计数改两文件合计（恰 3 不变）。
homef_ms = open(sys.argv[8]).read()
_home_forms = ["library.softRemove(memo)",
               "library.softRemove(m)"]
chk("user_sites_intact",
    homef.count(".softRemove(")
        + homef_ms.count(".softRemove(")
        == sum((homef + homef_ms).count(x)
               for x in _home_forms)
    and all(x in homef + homef_ms for x in _home_forms)
    and "library.softRemove(item)" in tools
    and bscen.count(".softRemove(item)")
        == bscen.count("ctx.library.softRemove(item)"))
print("CV210 BAD " + ",".join(bad) if bad
      else "CV210 ALL OK")
sys.exit(1 if bad else 0)
PYEOF
)
CV210CODE=$?
printf '%s\n' "$CV210OUT"
if [ "$CV210CODE" = 0 ]; then
  ok "CV210 内容变更收敛全类锁全过（行视图观察通道/对账签名封面源/行身份零漂移/待呈现收起单点/静默通道纯度与调用面/用户通道在位）"
else
  bad "CV210 内容变更收敛全类锁漂移（见上 CV210 行）"
fi
echo "[211] 诊断决策层覆盖锁（audit_diag_decision_coverage，用户 2026-12-01 红线第 8 条：诊断全覆盖 + MCP 检测——DC181 只验「记行有无」的判绿口径作废：封面登记链记行齐全、普查判绿，而「为什么这次不登记」零记行，装机三轮靠猜。本组为 DC181 后继锁，验收标准改判双维：① 决策层可解释——每非豁免模块须在 DiagCoverage.decision 登记「跳过/弃置/不收敛」决策记行锚且实存于本模块 Diag 字面量（decision 为空则 decisionNote 必填、写明判读归属）；② 桥侧可达——每模块 mcp 声明逐 token 验真：diag:<前缀> 须有实存 Diag 字面量以其开首、scenario:<id> 须在桥场景/UITest 场景注册表实存、tool:<名> 须在桥工具分发表实存、surface:<id> 须在注册面实存。本线补齐的决策行：WEATHER discard（世代弃置 present/cache 四点）/WEATHER cache discard（版本/语言）/WEATHER citysrc geoapi miss/ATTACH sweep notrun/SEED gate/HOME derive frozen/STATUSBAR settle stop/BGAPPLY stale drop，逐行已登记 DC181 锚与本组 decision。负对照（本线实测，见报告）：decision 锚改名或删码侧记行 → DD211/DC181 恰红一；mcp 场景 token 改不存在 id → 恰红一；decision 清空且无 note → 恰红一）"
# DD211 普查本体（python）：清单 decision/mcp解析 × 源码真值（模块 Diag 字面量 / 全域Diag 字面量 /
# 场景注册表 / 工具分发表 /注册面表）双向对账。
DD211OUT=$(python3 - "$DCOV" <<'PYEOF'
import glob, os, re, sys
import string as _string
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
    out = []; i = 0; n = len(text)
    while i < n:
        c = text[i]
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i); i = n if j < 0 else j; continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            j = text.find("*/", i + 2)
            if j < 0: break
            i = j + 2; continue
        if c == '"':
            lit, ni = read_string(text, i)
            out.append(lit); i = ni; continue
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

cov = open(sys.argv[1], encoding="utf-8").read()
entries = []
for m in re.finditer(r"DiagCoverageEntry\(", cov):
    en = paired(cov, m.end() - 1, "(", ")")
    seg = cov[m.start():en + 1]
    e = {}
    def field_str(name, seg=seg):
        mm = re.search(name + r":\s*", seg)
        if not mm: return ""
        q = seg.find('"', mm.end())
        if q < 0: return ""
        val, _ = read_string(seg, q)
        return val
    def field_arr(name, seg=seg):
        mm = re.search(name + r":\s*\[", seg)
        if not mm: return []
        br = seg.find("[", mm.start())
        en2 = paired(seg, br, "[", "]")
        return literals(seg[br:en2 + 1])
    e["module"] = field_str("module")
    e["files"] = field_arr("files")
    e["exempt"] = field_str("exempt")
    e["decision"] = field_arr("decision")
    e["decisionNote"] = field_str("decisionNote")
    e["srcExempt"] = field_arr("srcExempt")
    # mcp 允许 Swift 形态的相邻字面量 + 拼接：
    # 连读全部段（单字面量解析会只得首段）。
    mm = re.search(r"mcp:\s*", seg)
    mcp_val = ""
    if mm:
        i = mm.end()
        while True:
            q = seg.find('"', i)
            if q < 0: break
            v, ni = read_string(seg, q)
            mcp_val += v
            j = ni
            while j < len(seg) and seg[j] in " \t\n": j += 1
            if j < len(seg) and seg[j] == "+":
                i = j + 1; continue
            break
    e["mcp"] = mcp_val
    entries.append(e)
if not entries:
    problems.append("manifest empty/unparseable")

texts = {}
for p in sorted(glob.glob("*.swift")):
    texts[os.path.basename(p)] = open(p, encoding="utf-8").read()

def module_literals(files):
    lits = []
    for f in files:
        text = texts.get(f, "")
        for a, b in call_spans(
                text,
                r"DiagLog\.shared\.(?:log|logOnce|logErrorOnce)\("):
            lits.extend(literals(text[a:b + 1]))
    return lits

all_lits = module_literals(sorted(texts.keys()))

def anchor_hit(lits, a):
    for L in lits:
        if fmt_anchor_match(L, a):
            return True
    return False

def module_anchor_candidates(files):
    # B3 改判：锚可跨字面量分段（fmt 由多段拼接），
    # 候选 = 单段字面量 ∪ 每记行点拼接 fmt。
    cands = []
    for f in files:
        text = texts.get(f, "")
        for a, b in call_spans(
                text,
                r"DiagLog\.shared\.(?:log|logOnce|logErrorOnce)\("):
            span = text[a:b + 1]
            lits = literals(span)
            cands.extend(lits)
            lm = re.search(r"\.(info|warn|error|trace)\b", span)
            if lm:
                i = 0; parts = []
                while i < len(span):
                    c = span[i]
                    if c == "/" and i + 1 < len(span) and span[i + 1] == "/":
                        j = span.find("\n", i); i = len(span) if j < 0 else j; continue
                    if c == '"':
                        lit, ni = read_string(span, i)
                        if i >= lm.end():
                            parts.append(lit)
                        i = ni; continue
                    i += 1
                cands.append("".join(parts))
            else:
                cands.append("".join(lits))
    return cands

def fmt_anchor_match(fmt, a):
    # B3 改判（2026-12-17）：行首插值占位（如宿主
    # 前缀 \(host)）不击败锚登记——剥除行首占位
    # 与空格后做前缀+词界匹配，判据其余不变。
    L = fmt.lstrip("\x00 ")
    if not L.startswith(a):
        return False
    if len(L) == len(a):
        return True
    if not (a[-1].isascii() and a[-1].isalpha()):
        return True
    return L[len(a)] not in _string.ascii_letters

# 场景注册表：桥场景 id + UITest 场景 name
scenario_ids = set()
# 拆分沿革：场景 id 字面随场景族分置 7 件，
# 改 Scenarios 族全汇总（口径不变）。
for fname, ftext in texts.items():
    if fname.startswith("MomentBridgeScenarios"):
        scenario_ids |= set(
            re.findall(r'id:\s*"([^"]+)"', ftext))
# 上帝文件第二轮拆分沿革：UITest 场景 name 现分
# 散 UITest 族 10 件，改全族汇总（口径不变）。
for fname, ftext in texts.items():
    if fname.startswith("MomentBridgeUITest"):
        scenario_ids |= set(
            re.findall(r'name:\s*"([a-z0-9_]+)"', ftext))
# 桥工具分发表
tool_names = set(re.findall(
    r'case\s+"([a-z_]+)"',
    texts.get("MomentBridgeTools.swift", "")))
# 注册面 id 集
surface_ids = set()
for fname, text in texts.items():
    for m in re.finditer(r"UITestSurfaceEntry\(", text):
        en = paired(text, m.end() - 1, "(", ")")
        seg = text[m.start():en + 1]
        idm = re.search(r'id:\s*"', seg)
        if idm:
            sid, _ = read_string(seg, seg.find('"', idm.start()))
            surface_ids.add(sid)

for e in entries:
    mod = e["module"]
    if e["exempt"]:
        continue
    lits = module_anchor_candidates(e["files"])
    if e["decision"]:
        for a in e["decision"]:
            if not anchor_hit(lits, a):
                problems.append(
                    f"{mod}: decision anchor missing {a!r}")
    elif not e["decisionNote"]:
        problems.append(
            f"{mod}: decision empty and no decisionNote")
    if not e["mcp"]:
        problems.append(f"{mod}: mcp empty")
        continue
    for tok in e["mcp"].split(";"):
        tok = tok.strip()
        if not tok:
            continue
        if ":" not in tok:
            problems.append(f"{mod}: bad mcp token {tok!r}")
            continue
        kind, val = tok.split(":", 1)
        val = val.strip()
        if kind == "diag":
            if not any(L.startswith(val) for L in all_lits):
                problems.append(
                    f"{mod}: mcp diag prefix not found {val!r}")
        elif kind == "scenario":
            if val not in scenario_ids:
                problems.append(
                    f"{mod}: mcp scenario not registered {val!r}")
        elif kind == "tool":
            if val not in tool_names:
                problems.append(
                    f"{mod}: mcp tool not found {val!r}")
        elif kind == "surface":
            if val not in surface_ids:
                problems.append(
                    f"{mod}: mcp surface not registered {val!r}")
        else:
            problems.append(
                f"{mod}: mcp unknown kind {kind!r}")

# B3 src 全域普查（2026-12-17 改判）：L1 记行点
# = 非 trace 级 DiagLog 记行点中，fmt 命中本模块
# decision 锚或决策词表者。每点须 fmt 含 src=
# 来源面字段，或命中本模块 srcExempt 登记锚；
# srcExempt 锚须实存于一个无 src 的 L1 点且理由
# 非空（过期豁免判红）。trace 级属 L3 流水、
# 分级豁免不入普查。负对照：摘任一 src= → 恰红
# 一；给已有 src 的点加豁免 → 过期豁免恰红一；
# 新增决策词行不带 src 不登记 → 恰红一。
SRC_KW = ["discard", "skip", "deny", "stale", "drop",
          "frozen", "notrun", "reject", "suppress",
          "gate", "coalesce", "defer", "abort",
          "veto", "fallback", "degrade", "expire",
          "timeout", "miss", "decision", "verdict",
          "reveal", "blocked", "hold", "retry",
          "cancel", "ignore", "bail", "unavailable",
          "failed", "commit", "leave", "merge",
          "clear", "kept", "guarded", "exhausted",
          "失败"]

def call_sites(text):
    out = []
    for a, b in call_spans(
            text,
            r"DiagLog\.shared\.(?:log|logOnce|logErrorOnce)\("):
        span = text[a:b + 1]
        lm = re.search(r"\.(info|warn|error|trace)\b", span)
        level = lm.group(1) if lm else "error"
        lits = literals(span)
        if lm:
            # fmt = 级别 token 之后的字面量拼接
            # （logOnce 的键字面量在级别之前）
            pos = 0
            fmt_lits = []
            # 逐字面量定位：重扫 span 取位置
            i = 0
            spans_lit = []
            while i < len(span):
                c = span[i]
                if c == "/" and i + 1 < len(span) and span[i + 1] == "/":
                    j = span.find("\n", i); i = len(span) if j < 0 else j; continue
                if c == '"':
                    lit, ni = read_string(span, i)
                    spans_lit.append((lit, i)); i = ni; continue
                i += 1
            fmt = "".join(l for l, p in spans_lit if p >= lm.end())
        else:
            fmt = "".join(lits)
        line = text.count("\n", 0, a) + 1
        out.append((line, level, fmt))
    return out

for e in entries:
    mod = e["module"]
    if e["exempt"]:
        continue
    exempts = []
    for item in e.get("srcExempt", []):
        if "|" not in item:
            problems.append(f"{mod}: srcExempt 缺理由分隔 {item!r}")
            continue
        ea, er = item.split("|", 1)
        if not er.strip():
            problems.append(f"{mod}: srcExempt 理由为空 {item!r}")
        exempts.append(ea)
    exempt_used = set()
    for f in e["files"]:
        text = texts.get(f, "")
        for line, level, fmt in call_sites(text):
            if level == "trace":
                continue
            is_anchor = any(fmt_anchor_match(fmt, a)
                            for a in e["decision"])
            low = fmt.lower()
            is_kw = any(re.search(r"\b" + k, low)
                        for k in SRC_KW)
            if not (is_anchor or is_kw):
                continue
            if "src=" in fmt:
                continue
            hit = [ea for ea in exempts
                   if fmt_anchor_match(fmt, ea)]
            if hit:
                exempt_used.update(hit)
                continue
            problems.append(
                f"{mod}: L1 记行点缺 src {f}:{line} {fmt[:60]!r}")
    for ea in exempts:
        if ea not in exempt_used:
            problems.append(
                f"{mod}: srcExempt 过期或锚失效 {ea!r}")

if problems:
    for p in problems:
        print("DD211 " + p)
    sys.exit(1)
print("DD211 OK")
PYEOF
)
if [ "$DD211OUT" = "DD211 OK" ]; then
  ok "DD211 诊断决策层覆盖全过（21 非豁免模块 × 决策锚实存/判读归属 + MCP 路径逐 token 验真 + B3 src 全域普查：L1 记行点 src 齐全/豁免登记有效）"
else
  bad "DD211 诊断决策层覆盖漂移：$DD211OUT"
fi

echo "[212] 封面收敛链取证与诊断覆盖锁（fix_cover_register_forensics，用户 2026-12-01 22:28 升级直令：不行就重构 + 加诊断覆盖、不要猜不要打补丁；组号沿革：本组初版 [211] FR211，与 audit/diag-decision-coverage 线 DD211 撞号，组版合流时按既定口径顺延 [212] 改号 FR212）：第 6 步三版同红而 [210] 静态锁全绿——分叉根因之一是封面链中段（persist 封面源变更 → 对账呈报源集 → 行封面源派生）在 Diag 里无账，断点只能靠静态读码猜。本组锁三件：(1) 封面全链诊断覆盖——源变更（MEMO persist coverchg）→ 呈报（APP home rowsync）→ 行派生（APP home rowcover）→ 登记/注销（UITEST face image.item register/unregister）→ 解码/呈现（IMG disk hit / IMG present）逐点记行字面实存且全部登记 DC181 覆盖清单（home/library/media 三模块 anchors），今后此链任何一格不收敛 Diag 直接读出断点；(2) 场景运行时形态——media_content_convergence 改 collect-all（首步 setup 外全步 continueOnFailure、单步失败只记不断）+ coverStep 内运行时登记断言（register_present：注册表条目在位独立于 tone 判读），静态锁绿/真机红的分叉在场景内自证；(3) 定案修法机制锁（0.9.101 取证定案，报告 §五：断点在已挂载封面面原地源跟随）——两封面调用点派生提出 GeometryReader 且源键作面子树身份 .id()（face_derivation_hoisted/face_identity_keying，摘 .id 或派生回落 GeometryReader 内恰红）"
# FR212 机制锁（负对照见报告：摘任一记行字面/摘任一覆盖登记/场景退回中断形态/摘运行时登记断言 →
# 对应锁恰红）：
FR212OUT=$(python3 - "$HOMEALL" "$LIBALL" "$UITESTALL" "$DCOV" <<'PYEOF'
import re, sys
homef = open(sys.argv[1]).read()
lib = open(sys.argv[2]).read()
uitest = open(sys.argv[3]).read()
dcov = open(sys.argv[4]).read()
iv = open("MomentImageViews.swift",
          encoding="utf-8").read()
# 取材改判（第二轮拆分 B 道）：IMG disk hit /
# IMG present 记行随 Prefetch/Loader 分册迁出
# 核心件——md 改读媒体族八件合读（判据不变）。
md = "".join(open(f, encoding="utf-8").read()
             for f in ["MomentMediaDecode.swift",
                       "MomentMediaPin.swift",
                       "MomentMediaBg.swift",
                       "MomentMediaGeneration.swift",
                       "MomentMediaPrefetch.swift",
                       "MomentMediaAvatar.swift",
                       "MomentImageLoader.swift",
                       "MomentMediaThumbStore.swift"])
bad = []
def chk(name, cond, detail=""):
    print(("FR212 OK " if cond else "FR212 FAIL ")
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
chk("chain_source_anchor",
    "MEMO persist coverchg" in lib
    and "MEMO persist coverchg" in dcov)
chk("chain_presented_anchor",
    "APP home rowsync" in homef
    and "APP home rowsync" in dcov)
chk("chain_row_anchor",
    "APP home rowcover" in homef
    and "APP home rowcover" in dcov)
chk("chain_register_anchor",
    "UITEST face image.item register" in iv
    and "UITEST face image.item register" in dcov
    and "UITEST face image.item unregister" in iv
    and "UITEST face image.item unregister" in dcov)
chk("chain_decode_present_anchor",
    "IMG disk hit" in md
    and "IMG present" in md
    and "IMG disk hit" in dcov
    and "IMG present" in dcov)
media = seg(uitest,
            "enum UITestScenarioMediaConvergence",
            span=14000)
chk("collect_all_shape",
    "cover_newfid_yellow" in media
    and "s.continueOnFailure = true" in media
    and "i == 0 ? s : ca(s)" in media)
cover = seg(media, "static func coverStep(",
            span=4500)
chk("runtime_register_assertion",
    "_register_present" in cover
    and ".entry(" in cover
    and "cover:" in cover)
flat = re.sub(r"\s+", " ", homef)
chk("face_derivation_hoisted",
    flat.count(".cover(for: memo, library: library)")
    >= 2)
# 改判（2026-12-27 锁定批二）：身份键增 masked
# 分支（遮蔽面/图面 crossfade 重挂载），两封面
# 调用点同形恰二，源键作身份口径不变。
chk("face_identity_keying",
    flat.count('.id(masked ? "locked" '
               ': (pair.0 ?? pair.1 ?? "-"))') == 2)
print("FR212 BAD " + ",".join(bad) if bad
      else "FR212 ALL OK")
sys.exit(1 if bad else 0)
PYEOF
)
FR212CODE=$?
printf '%s\n' "$FR212OUT"
if [ "$FR212CODE" = 0 ]; then
  ok "FR212 封面全链诊断覆盖 + 场景 collect-all/运行时登记断言 + 面身份机制全过"
else
  bad "FR212 封面收敛链取证与诊断覆盖锁漂移（见上 FR212 行）"
fi

echo "[213] 背景冷首入闪空根治锁（fix_bg_first_entry_flash，用户 2026-12-02 实报：首次进入有自定义图片背景的备忘闪默认背景色约 10–20ms、第二次进正常）：定因 = 编辑器首帧构建本在转场窗外（宿主 loadViewIfNeeded 前置），唯背景派生不在此纪律内——冷首入 apply 探 bgCache 未命中转异步（图面 alpha=0 只剩底色、多为默认根色），push 不等派生、转场首帧即空态，窗口 = 派生全程（附件读/解码/模糊分段由 BGTIME 账实测）；热重入缓存直达故无闪。根治 = 背景就绪门：pushEditor/replaceTopEditor 两呈现路在建承载前经 prepareBackground 备妥派生（与背景层共用 BgVisualLoader.loadAndSettle 收口、落定后 apply 必 via=cache 同步直达），决策全记 BGPREP（cache/async/failed/timeout 回落、超时常量 1500ms）。本组锁：(1) 门在两路在位 + 门内构造（缓存探针/loadAndSettle/超时回落字面）；(2) 计时与收口机制（loader 分段 BGTIME + fireSettle、层 BGTIME settle + applyStartAt）；(3) 诊断覆盖登记（BGTIME 入 media anchors、BGPREP 入 background anchors + decision BGPREP timeout + mcp scenario token）；(4) 冷首入场景形态（invalidate 造冷 + 冷热两轮 + BGPREP 两路断言）。负对照（本线实测，见报告）：摘任一呈现路的门调用/摘 BGTIME 字面/摘覆盖登记 → 对应锁恰红"
# BFE213 机制锁：
BFE213OUT=$(python3 - "$TRANS" "$MDECALL" "$DCOV" "$UITESTALL" <<'PYEOF'
import sys
trans = open(sys.argv[1]).read()
mdec = open(sys.argv[2]).read()
dcov = open(sys.argv[3]).read()
uitest = open(sys.argv[4]).read()
# 取材改判（第二轮拆分 E 道）：背景层（BGTIME
# settle/applyStartAt）自 ImageViews 迁独立
# MemoBackground 件——iv 改读该件（判据不变）。
iv = open("MomentMemoBackground.swift",
          encoding="utf-8").read()
bad = []
def chk(name, cond, detail=""):
    print(("BFE213 OK " if cond else "BFE213 FAIL ")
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
push = seg(trans, "func pushEditor",
           end="private func proceedPush")
chk("gate_in_push",
    "prepareBackground(editor)" in push)
repl = seg(trans, "func replaceTopEditor",
           end="private func proceedReplace")
chk("gate_in_replace",
    "prepareBackground(editor)" in repl)
gate = seg(trans, "private func prepareBackground",
           span=4200)
chk("gate_shape",
    "cachedBgVisual" in gate
    and "loadAndSettle" in gate
    and "via=cache" in gate
    and '"async" : "failed"' in gate
    and "BGPREP timeout" in gate)
chk("gate_timeout_const",
    "bgPrepTimeoutMs = 1500" in trans)
chk("loader_settle_api",
    "func loadAndSettle" in mdec
    and "fireSettle" in mdec
    and "settleWaiters" in mdec)
chk("loader_bgtime",
    "BGTIME \\(key.diagTag)" in mdec
    and "plain=" in mdec
    and "derive=" in mdec and "total=" in mdec)
chk("layer_settle_timing",
    "BGTIME settle" in iv
    and "applyStartAt" in iv)
chk("coverage_registered",
    '"BGTIME"' in dcov and '"BGPREP"' in dcov
    and '"BGPREP timeout"' in dcov
    and "scenario:bg_first_entry_flash" in dcov)
scen = seg(uitest,
           "enum UITestScenarioBgFirstEntry",
           span=14000)
chk("scenario_shape",
    "MediaDecode.invalidate" in scen
    and "loadAndSettle" in scen
    and "bfe_push_pale_zero" in scen
    and "bfe_gate_async" in scen
    and "bfe_gate_cache" in scen
    and "bfe_bgtime_window" in scen)
print("BFE213 BAD " + ",".join(bad) if bad
      else "BFE213 ALL OK")
sys.exit(1 if bad else 0)
PYEOF
)
BFE213CODE=$?
printf '%s\n' "$BFE213OUT"
if [ "$BFE213CODE" = 0 ]; then
  ok "BFE213 背景就绪门 + 分段计时 + 覆盖登记 + 冷首入场景全过"
else
  bad "BFE213 背景冷首入闪空根治锁漂移（见上 BFE213 行）"
fi

echo


echo
echo "[214] 种子集改判与播种门锁（fix_seed_set_first_memo_removed + fix_seed_replant_gate，用户 2026-12-02 裁定种子集去《第一篇备忘》余 6 篇；2026-12-03 改判播种门，supersede 2026-12-02 的「空库即播」：播种门 = 库内记录为零 且 收口标记缺失（标记 = 本库已完成初始化，居所 [208] 不变）——真首启/全新数据才整集播种，删光定删后重启、导入空备份均为「空库 + 标记在位」零重播，非空绝不播种且非空标记缺失由加载盖戳堵残孔。双端同集同门；行为面由 Web cargo seed_plant_tests 六测 + 探针 probe_demo_backfill_import 六例（A 导入非空零回填/B 非空零播种/C 标记脱钩/D 空库播种/E 已收口空库零播种/F 导入空备份零重播）实跑守，本组锁机制形态。组号 [214]）"
# SEED214-1 原生种子集恰 6：seedMemos 基础集
#  恰 1（guide）+ demoSeedIds 恰 5；welcome 与
#  《第一篇备忘》在 seedMemos 段零残留。
# SEED214-2 原生触发形态：load 首灌支条件 =
SEED214OUT=$(python3 - "$LIBALL" ../../web/src/main.rs ../../../../tests/probe_demo_backfill_import.mjs <<'PYEOF'
import sys
lib = open(sys.argv[1], encoding="utf-8").read()
web = open(sys.argv[2], encoding="utf-8").read()
probe = open(sys.argv[3], encoding="utf-8").read()
problems = []

def arr_seg(text, name):
    i = text.find(name)
    if i < 0:
        return ""
    eq = text.find("=", i)
    if eq < 0:
        return ""
    j = text.find("[", eq)
    depth = 0
    for k in range(j, len(text)):
        if text[k] == "[":
            depth += 1
        elif text[k] == "]":
            depth -= 1
            if depth == 0:
                return text[i:k + 1]
    return text[i:]

span = arr_seg(lib, "static let seedMemos")
if span.count('"id":"guide"') != 1:
    problems.append("native base seed guide != 1")
if span.count('"id":"welcome"') != 0 \
        or "第一篇备忘" in span:
    problems.append("native seed welcome residue")
ids_span = arr_seg(lib, "static let demoSeedIds")
_demo_ids = ["demo_exhibit", "demo_home", "demo_tools",
             "demo_book", "demo_music"]
n_demo = sum(ids_span.count('"%s"' % d) for d in _demo_ids)
if n_demo != len(_demo_ids):
    problems.append("native demoSeedIds drift")

# 改判（2026-12-09 demo_mix 批）：mixAppendVerdict 的
# if memoCount == 0 在合读序先于播种门，旧首命中取段误红；
# 改直查门条件全式（行为判据不变）。
if "if memoCount == 0 && !seedGateMarker" not in lib:
    problems.append("native empty trigger not marker-gated")
# 种子集 6→7：块混搭篇 demo_mix（mixSeedId 单点 + 种子体）；
# 7→8（2026-12-11）：同行混排篇 demo_studio。
if 'static let mixSeedId = "demo_mix"' not in lib \
        or "func mixSeedMemo" not in lib:
    problems.append("native mix seed missing")
if 'static let studioSeedId = "demo_studio"' not in lib \
        or "func studioSeedMemo" not in lib:
    problems.append("native studio seed missing")
if "if memoCount > 0 && !seedGateMarker" not in lib:
    problems.append("native stock stamp branch missing")
if "SEED gate count=" not in lib:
    problems.append("native seed gate diag missing")
if "SEED gate stamp stock library" not in lib:
    problems.append("native stock stamp diag missing")
if "SEED plant empty library" not in lib:
    problems.append("native plant diag missing")

j = web.find("fn sample_data_at")
seg6 = web[j:j + 20000] if j >= 0 else ""
_web_seeds = _demo_ids + ["demo_guide", "demo_mix",
                          "demo_studio"]
if seg6.count('memo("demo_') != len(_web_seeds) \
        or any('memo("%s"' % d not in seg6
               for d in _web_seeds):
    problems.append("web seed set drift")
if "fn plant_seed_if_empty" not in web:
    problems.append("web plant fn missing")
k = web.find("fn plant_seed_if_empty")
fnseg = web[k:k + 300] if k >= 0 else ""
if "|| data.seed_demo_backfilled" not in fnseg:
    problems.append("web plant gate does not read marker")
if "plant_seed_if_empty(&mut parsed" not in web:
    problems.append("web plant call missing")
if "seed_demo_backfill(" in web:
    problems.append("web legacy backfill residue")
if "seed gate memos=" not in web \
        or "seed planted (empty library, 8 memos)" not in web:
    problems.append("web seed diag missing")
if "seed gate stamped stock library" not in web:
    problems.append("web stock stamp diag missing")

if "非空零播种" not in probe or "空库播种" not in probe:
    problems.append("probe B/D anchors missing")
if "已收口空库零播种" not in probe \
        or "导入空备份零重播" not in probe:
    problems.append("probe E/F anchors missing")
if problems:
    print("SEED214 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SEED214 OK")
PYEOF
)
if [ "$SEED214OUT" = "SEED214 OK" ]; then
  ok "SEED214-1..4 双端种子集恰 8（去《第一篇备忘》+ 块混搭 demo_mix + 同行混排 demo_studio）+ 播种门形态（记录为零且标记缺失、双端同门 + 存量盖戳）+ Web plant 单点/旧补入零残留 + 探针六例锚"
else
  bad "SEED214 种子改判漂移：$SEED214OUT"
fi

echo "[215] persist 前变异残余根治锁（fix_persist_premutation_leak，用户 2026-12-02 裁定按四维根治；核实 diagnose_persist_premutation_leak_20261202）：定因 = 自动保存的块变异即时写共享 BlockState 实例、persist 成功后才换 memos 结构体——落盘前窗内三类残余：S1 写失败分歧驻留（persist 三段失败不触 memos、块已变异，内存与 DB 分歧至下次成功 persist/重载）、S9/S10 直读面窗内呈报（rowsync 封面源/首页派生/桥 snippet/docHash 直读活块，未落盘变异对外可见）、S11 persist 内 oldPair 取自已变异实例、编辑器驱动的封面变更 coverchg 记行恒不触发。根治 = 落盘态账本单点收口（MomentPersistedLedger：publishMirror 全量对齐/persist 成功记账/定删摘除，值持有、只出副本）：直读面一律经 Library.persistedView/persistedCoverPair 读账本；persist 三段失败统一 rollbackToPersisted 确定性回滚（换回账本块 + bump + MEMO persist rollback 记行，告警仍走原 ErrBadge/notice 不重复）；oldPair 改读账本恢复 coverchg 取证。行为面由桥场景 persist_snapshot_isolation 装机跑守（隔离三断言 + 落盘收敛 + coverchg 行断言）。负对照（本线实测，见报告）：摘账本任一记账点/摘一处失败回滚/oldPair 回读活实例 → 对应锁恰红"
# 连带改判（本批合法变更，同既往各批沿革口径）：build-app2.sh 新增 persisted-ledger primary 遍 →
# 全文件构建接线计数锁期望 70→71（shell 41 处 + TS95 python
PS215OUT=$(python3 - MomentPersistedLedger.swift "$LIBALL" "$HOMEALL" MomentHomePerf.swift "$BTOOLSALL" "$BSCENALL" MomentDiagCoverage.swift <<'PYEOF'
import sys
led, lib, home, perf, tools, scen, dcov = (
    open(p, encoding="utf-8").read() for p in sys.argv[1:8])
problems = []
def seg(src, start, end=None):
    i = src.index(start)
    j = src.index(end, i) if end else len(src)
    return src[i:j]
if "final class PersistedLedger" not in led:
    problems.append("PS215-1 ledger class missing")
for fn in ["func record(id: String, doc: [[String: Any]])",
           "func align(items: [MemoItem])",
           "func forget(id: String)",
           "func doc(id: String) -> [[String: Any]]?",
           "func blocks(id: String) -> [BlockState]?"]:
    if fn not in led:
        problems.append("PS215-1 ledger fn missing: " + fn)
# 取材/锚改判（第二轮拆分）：home/tools/scen
# 入参改族合读面（HOMEALL/BTOOLSALL/BSCENALL，
# 计数判据不变）；reloadStaged 随 Load 分册
# 放宽去 private 形、rb 段尾锚改同文件后继
pub = seg(lib, "func publishMirror(", "func reloadStaged(")
if "persistedLedger.align(" not in pub:
    problems.append("PS215-2 publishMirror align missing")
per = seg(lib, "func persist(_ item: MemoItem)",
          "func persistedView(_ item: MemoItem)")
if "persistedLedger.record(id: it.id," not in per \
        or "doc: writtenDoc)" not in per:
    problems.append("PS215-2 persist record missing")
if per.count("rollbackToPersisted(id: it.id)") \
        != per.count("func persist(_ item: MemoItem)") \
        + per.count("persistedLedger.record(id: it.id,") + 1:
    problems.append("PS215-2 persist rollback sites drift")
li = per.find("let oldPair = persistedLedger.doc(")
lv = per.find("memos[idx].coverPair")
if li < 0:
    problems.append("PS215-2 oldPair ledger read missing")
elif 0 <= lv < li:
    problems.append("PS215-2 oldPair live read precedes ledger")
if lib.count("persistedLedger.forget(id: id)") != 1 \
        or lib.index("persistedLedger.forget(id: id)") \
        < lib.index("armedAtMs: Int64)"):
    problems.append("PS215-2 commit forget missing")
for fn in ["func persistedView(_ item: MemoItem) -> MemoItem",
           "func persistedCoverPair(_ item: MemoItem)",
           "func rollbackToPersisted(id: String)"]:
    if fn not in lib:
        problems.append("PS215-2 accessor missing: " + fn)
rb = seg(lib, "func rollbackToPersisted(id: String)",
         "func touchMemos()")
if "memos[idx].blocks = blocks" not in rb \
        or "touchMemos()" not in rb \
        or "MEMO persist rollback" not in rb:
    problems.append("PS215-2 rollback body drift")
if "static func coverPair(" not in home:
    problems.append("PS215-3 static cover probe missing")
if ".persistedCoverPair(row.memo)" not in home:
    problems.append("PS215-3 rowsync persisted cover missing")
if "library.persistedCoverPair($0)" not in home:
    problems.append("PS215-3 row entry persisted cover missing")
if "let view = library.persistedView(memo)" not in perf:
    problems.append("PS215-3 derivation persistedView missing")
if tools.count("memoSummary(library.persistedView($0))") != 2:
    problems.append("PS215-3 bridge list/search persistedView != 2")
if "let item = library.persistedView(rawItem)" not in tools:
    problems.append("PS215-3 notesGet persistedView missing")
if scen.count("persist_snapshot_isolation") < 2:
    problems.append("PS215-4 scenario registration < 2")
if "func persistSnapshotIsolationSteps()" not in scen:
    problems.append("PS215-4 scenario steps missing")
if dcov.count('"MEMO persist rollback"') != 2:
    problems.append("PS215-4 diagcov rollback anchors != 2")
if "scenario:persist_snapshot_isolation" not in dcov:
    problems.append("PS215-4 diagcov mcp scenario missing")
if "diag:MEMO" not in dcov:
    problems.append("PS215-4 diagcov mcp diag:MEMO missing")
if problems:
    print("PS215 FAIL: " + "; ".join(problems))
else:
    print("PS215 OK")
PYEOF
)
if [ "$PS215OUT" = "PS215 OK" ]; then
  ok "PS215-1..4 落盘态账本单点（值持有五口）+ Library 三记账点/三失败路回滚/oldPair 账本优先（活读仅兜底居后）+ 直读面全经 persistedView/persistedCoverPair + 场景与诊断覆盖登记"
else
  bad "PS215 persist 落盘态收口漂移：$PS215OUT"
fi

echo "[216] 上帝文件第二轮拆分体量锁（refactor_godfile_round2，用户 2026-12-02 立项：第一轮拆分只覆盖主程序四批、桥场景/自检两文件在计划外长成 9112/14566 行且无体量守门、同批编辑器模型/视图/库/首页仍 4100–5100 行。判据：单文件上限 2500 行——第一轮拆分后不在本轮盘内、已被接受的最大内聚单元（MomentBridgeTools 2432 行）恰在其下，上限不罪既有粒度；同时约为最重犯（14566）的六分之一、把中段犯（4100–5100）一分为二有余。现存超限 7 件以豁免清单入锁：豁免上限 = 立锁时行数、只减不增（增长即红），拆至 ≤2500 必须销豁免（残留豁免即红 stale），豁免文件改名/消失即红（防逃锁）；非豁免文件超限即红。改判（用户 2026-12-02）：单文件上限收紧为 1000 行——存量超限 30 件全部重新入豁免清单（上限 = 改判时行数、只减不增、增长即红），拆至 ≤1000 必须销豁免；含第一轮与本轮已拆达 2500 旧限、仍超 1000 的核心/分册文件（桥 UITest/Scenarios、编辑器模型/视图、库核心等）重新入册续拆。拆分进度、续拆队列与逐件销账见 docs/reports/refactor_godfile_round2_20261202.md。组号 [216]）"
# SZ216-1 体量锁：遍历本目录全部 *.swift 逐件判。补录沿革（2026-12-07）：清零后
# MomentBridgeExportProbe.swift由导出探针四制增项长至 1107（git 面最后改动 bf032c5，非本线引入），
# 入册续拆——上限 = 现测 1107、只减不增；拆至 ≤1000波次 2 合流销账（2026-12-07）：Bridge
# 测试面隔离头（+6 行/册）与 Diag trace 档使六册破限，处置= ExportProbe HTML 几何判读迁 Pixel
# 册（899）、diagFiltered 迁 DiagView 册（Diag 995）、其余四册压隔离头/文件头注释（995–998）；
# 豁免清单清零，单文件 1000 上限无豁免。
SZ216_LIMIT=1000
SZ216_EXEMPT=""
sz216_bad=""
for sz216_f in ./*.swift; do
  sz216_base=${sz216_f#./}
  sz216_n=$(wc -l < "$sz216_f")
  sz216_cap=""
  for sz216_e in $SZ216_EXEMPT; do
    if [ "${sz216_e%%:*}" = "$sz216_base" ]; then sz216_cap=${sz216_e##*:}; fi
  done
  if [ -n "$sz216_cap" ]; then
    if [ "$sz216_n" -gt "$sz216_cap" ]; then
      sz216_bad="$sz216_bad $sz216_base:$sz216_n>cap$sz216_cap"
    fi
    if [ "$sz216_n" -le "$SZ216_LIMIT" ]; then
      sz216_bad="$sz216_bad $sz216_base:stale-exempt($sz216_n<=$SZ216_LIMIT)"
    fi
  else
    if [ "$sz216_n" -gt "$SZ216_LIMIT" ]; then
      sz216_bad="$sz216_bad $sz216_base:$sz216_n>limit$SZ216_LIMIT"
    fi
  fi
done
for sz216_e in $SZ216_EXEMPT; do
  if [ ! -f "${sz216_e%%:*}" ]; then
    sz216_bad="$sz216_bad ${sz216_e%%:*}:exempt-missing"
  fi
done
# SZ216-2 构建接线防回归：build-app2.sh 每遍-primary-file
# 指向的文件在本遍入参段内恰出现一次（拆分接线曾把自家件再登记进遍内列表行，swift-frontend
# duplicate input 判死——UITest/
SZ216B=$(python3 - "$SH" <<'PYEOF'
import re, sys
src = open(sys.argv[1], encoding="utf-8").read()
marker = "$TC/usr/bin/swift-frontend -frontend -c \\\n"
bad = []
for b in src.split(marker)[1:]:
    m = re.search(r'-o "\$OUT/([a-z_0-9]+\.o)"', b)
    if not m:
        continue
    seg = b[:m.end()]
    pm = re.search(r'-primary-file "\$HERE/([A-Za-z0-9_]+\.swift)"', seg)
    if not pm:
        continue
    if seg.count('"$HERE/%s"' % pm.group(1)) != 1:
        bad.append(m.group(1))
print(" ".join(bad))
PYEOF
)
if [ -z "$SZ216B" ]; then
  ok "SZ216-2 构建每遍 primary 恰一登记（无 duplicate input 面）"
else
  bad "SZ216-2 构建遍 primary 重复登记：$SZ216B"
fi
# SZ216-3 链接完整性防回归：build-app2.sh 全部编译遍产出的 .o 必须恰入一条链接行——主 App链接行或
# LiveOps widget 链接行，不得只编不链（第二轮拆分 B/D/E 三道接线漏补主链接行 25 件，
SZ216C=$(python3 - "$SH" <<'PYEOF'
import re, sys
lines = open(sys.argv[1], encoding="utf-8").read().split("\n")
cmds = []
cur = ""
for ln in lines:
    cur += ln + "\n"
    if not ln.rstrip().endswith("\\"):
        cmds.append(cur)
        cur = ""
outs = set(re.findall(r'-o "\$OUT/([A-Za-z0-9_]+)\.o"', "\n".join(lines)))
def objs(marker):
    sel = [c for c in cmds if marker in c]
    if len(sel) != 1:
        return None
    return set(re.findall(r'\$OUT/([A-Za-z0-9_]+)\.o"', sel[0]))
main_objs = objs('-o "$OUT/Moment"')
appex_objs = objs('-o "$OUT/MomentLiveOpsWidget"')
bad = []
if main_objs is None or appex_objs is None:
    bad.append("linkcmd-shape")
else:
    bad += ["unlinked:" + x for x in sorted(outs - main_objs - appex_objs)]
    bad += ["phantom:" + x for x in sorted(main_objs - outs)]
print(" ".join(bad))
PYEOF
)
if [ -z "$SZ216C" ]; then
  ok "SZ216-3 链接完整性（编译产出全入主链/appex 链、无只编不链、无幻影链接）"
else
  bad "SZ216-3 链接清单漂移：$SZ216C"
fi
if [ -z "$sz216_bad" ]; then
  ok "SZ216-1 单文件上限 1000 行 + 豁免清单清零（改判入册 30 件全部拆至 ≤1000 逐件销账、全件 ≤1000、零豁免形态）+ 豁免实存防逃锁（零豁免下豁免面恒空）"
# 改判沿革：2026-12-02 用户裁定上限 2500→1000，存量超限 30 件重新入册（上限 = 改判时行数）；
# 此前已销豁免的 UITest/Scenarios/EditorModel/EditorView/Library 五件核心因仍 >1000 重新入册，
else
  bad "SZ216 体量锁漂移：$sz216_bad"
fi

echo "[217] 导出快照复刻保真（impl_export_snapshot_rewrite_20261203，用户 2026-12-03 裁定整链重写：旧生成器整链退役、新链十文件按作用拆分、上下文一次收齐编辑页当下真值——头像/背景/明暗/双栏/字号/语言；锁机制面：chrome 存在性、data: 内嵌、背景落值、卡面字段、层级直出、字重两档、字号变量、斜杠 24 项落点、桥检测路；行为面由桥 export_probe 合成夹具实跑）"
# EX217-1..18 单点 python 对账（子项失败逐名回报；负对照：任一新文件回退旧形态——如attachment://
# 复现、CSS 写死字号、中间字重、斜杠落点缺失——对应子项即红）。
EX217OUT=$(python3 - "$SH" <<'PYEOF'
import json, re, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
ctx = rd("MomentExportContext.swift")
files = rd("MomentExportFiles.swift")
styles = rd("MomentExportStyles.swift")
chrome = rd("MomentExportChrome.swift")
inlines = rd("MomentExportInlines.swift")
blocks = rd("MomentExportBlocks.swift")
html = rd("MomentExportHtml.swift")
md = rd("MomentExportMarkdown.swift")
probe = rd("MomentBridgeExportProbe.swift") \
    + rd("MomentBridgeExportProbePdf.swift") \
    + rd("MomentBridgeExportProbePixel.swift") \
    + rd("MomentBridgeExportProbeHeader.swift") \
    + rd("MomentBridgeExportProbeBg.swift") \
    + rd("MomentBridgeExportProbeFixture.swift") \
    + rd("MomentBridgeExportFailProbe.swift")
# （audit_export_md_fidelity_20261205 改判注血
# 统：探针本体达体量锁临界、bodyMarkup/
# metaInsidePill 两判读辅助与 MD 双态判读迁
# 夹具 extension——探针族读面补齐夹具文件，
# 各断言判据逐字不变。）
proto = rd("MomentBridgeProtocol.swift")
tools = rd("MomentBridgeTools.swift")
cover = rd("MomentDiagCoverage.swift")
drag = rd("MomentEditorModelDragExport.swift")
build = rd(sys.argv[1])
gen = ctx + files + styles + chrome + inlines + blocks + html + md
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# EX217-1 上下文完整性：六面入链单点
for tok in ["avatarDataURL", "bgImageFileId", "bgColor",
            "columnBoundaryIndex", "missingFiles",
            "BgVeilPolicy", "exportAvatarDataURL"]:
    need("EX217-1 ctx:" + tok, tok in ctx)
need("EX217-1 entry",
     drag.count("ExportContextBuilder.build(editor: self)")
     == drag.count("func exportFile(format:")
     + drag.count("func exportHTMLShare(")
     + drag.count("func exportPDF(completion:")
     + drag.count("func shareCardImage(")
     and "ExportMarkdown.document" in drag
     and "ExportHtml.document" in drag)
# EX217-2 chrome 存在性 + 恐龙单源 + 语言 aria
for tok in ["moment-export-header", "moment-export-avatar",
            "moment-export-title-pill", "moment-export-meta",
            "moment-export-back", "moment-export-more"]:
    need("EX217-2 chrome:" + tok, tok in chrome)
need("EX217-2 dino", "DinoView.paths" in chrome)
need("EX217-2 aria-lang", 'Lang.t("export.header_aria")' in chrome)
# EX217-3 资源内嵌：死引用零残留 + data: 构造点
# （audit_export_md_fidelity_20261205 改判注血
# 统：MD 解析树图片的 attachment:// 前缀剥除是
# 「消费死引用 → data: 内嵌」的解析点、非发射
# 切除该位后其余生成面零残留的原判据不变，并
_gen_noatt = gen
_ai = _gen_noatt.find("/// 解析树图片（编辑页")
_aj = _gen_noatt.find("/// 标注（解析树形）", _ai)
if _ai >= 0 and _aj > _ai:
    _gen_noatt = _gen_noatt[:_ai] + _gen_noatt[_aj:]
need("EX217-3 no-dead-ref", "attachment://" not in _gen_noatt
     and 'src.hasPrefix("attachment://")' in blocks)
need("EX217-3 dataurl", "data:\\(mime);base64," in files
     and "dataURL" in blocks)
# EX217-4 背景与模式：主题钉入 + 令牌解析
for tok in ["data-export-theme", "color-scheme",
            "background-color:", "export-bg"]:
    need("EX217-4 theme:" + tok, tok in html + chrome)
need("EX217-4 token-resolved", styles.count("css(T.") >= 15
     and "resolvedColor" in styles)
hexes = re.findall(r"#[0-9a-fA-F]{6}\b", styles)
need("EX217-4 css-hex<=1", len(hexes) <= 1)
# EX217-5 卡面字段逐类（导出下沉 A 改判，
# 2026-12-17 用户裁定：卡臂四模板同下沉 core
# export_html，锁 core 模板字面 + Swift FFI
# 委托在位、本地模板零残留。2026-12-30 改判：
# 链接卡委托认 Styled 版（cardLayout 声明入
# 参；旧版 core 内转调 Styled 单源）。）
core_html = rd("../../../crates/core/src/export_html.rs")
for tok in ["lkc-title", "lkc-subtitle",
            "lkc-source", "attachment-card", "img-text-card",
            "img-text-row", "note-music-card", "<video",
            "<pre><code>"]:
    need("EX217-5 card:" + tok, tok in core_html)
for fn in ["exportLinkCardHtmlStyled(", "exportFileCardHtml(",
           "exportImgTextHtml(", "exportVideoHtml("]:
    need("EX217-5 delegate:" + fn, fn in blocks)
for tok in ["lkc-title", "attachment-card",
            "img-text-card", "note-music-card"]:
    need("EX217-5 noresidue:" + tok, tok not in blocks)
for tok, fn in [("gallery-grid", "exportGalleryHtml("),
                ("note-callout", "exportCalloutHtml("),
                ("todo-checkbox", "exportTodoHtml(")]:
    need("EX217-5 card:" + tok,
         tok in core_html and fn in blocks
         and tok not in blocks)
# EX217-6 行内保真 + 层级直出
for tok in ["moment-highlight", "<sup>", "<sub>",
            "ExportMath", "highlightSegments"]:
    need("EX217-6 inline:" + tok, tok in inlines)
# EX217-6 改判（导出整链下沉批）：MD 层级直出
# 下沉 core export_md（heading_level 钳 1..6），
# Swift MD 面只留门面+卡臂；HTML 层级锁不变。
core_md = rd("../../../crates/core/src/export_md.rs")
need("EX217-6 level", "exportHeadingHtml(" in blocks
     and "level.clamp(1, 6)" in core_html
     and "heading_level(node).clamp(1, 6)" in core_md
     and "exportMarkdownJson(" in md)
# EX217-7 字重两档（CSS 普查）
weights = set(re.findall(r"font-weight:\s*(\d+)", styles))
need("EX217-7 weights", weights <= {"400", "700"})
# EX217-8 字号变量（零写死字号）
need("EX217-8 font-vars", '"--font-body"' in styles
     and '"--font-title"' in styles and '"--font-code"' in styles)
need("EX217-8 no-fixed-size",
     not re.search(r"font-size:\s*\d", styles))
# EX217-9 五语键（export. 新 9 键 × 5 包）
keys = ["export.img_failed", "export.att_download",
        "export.itc_empty", "export.gallery_aria",
        "export.header_aria", "export.music_link",
        "export.web_link", "export.md_caption",
        "export.video"]
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.load(open("../../web/lang/%s.json" % code,
                          encoding="utf-8"))
    miss = [k for k in keys if k not in pack]
    need("EX217-9 lang:" + code, not miss)
# EX217-10 界面文案走 Lang（生成面引用计数）
need("EX217-10 lang-usage",
     gen.count('Lang.t("export.') >= 6)
# EX217-11 双栏真容器 + 分界单点
need("EX217-11 columns", "export-columns" in html
     and "export-col" in styles)
# EX217-12 斜杠 24 项落点（块型 case 全集）
for t in ["heading", "quote", "callout", "todo", "codeBlock",
          "divider", "decorative_divider", "image", "gallery",
          "imgTextCard", "imageTextRow", "musicCard",
          "link-card", "attachment", "video",
          "bulleted-list", "numbered-list", "embedCard"]:
    need("EX217-12 html-block:" + t, ('case "%s"' % t) in blocks
         or ('"%s", ' % t) in blocks or ('"%s":' % t) in blocks)
# EX217-12 改判（导出下沉 A，2026-12-17 用户
# 裁定）：MD 卡臂同下沉 core（card_block_md
# 单源、平台预渲染注入面退役）；Swift 面锁门
# 面委托 + caption 模板标签注入；旧卡臂实现
# （cardBlock/mdRuns/isCardBlock/mdImage 本地
# 副本）零残留，复活即红。
for tok in ["> [!{variant}]", "📎 {}", "- [{}] {}",
            "md_fence(&text)", "pub fn memo_to_markdown(",
            "roundtrip_export_reparses", "fn card_block_md("]:
    need("EX217-12 md-core:" + tok, tok in core_md)
for tok in ["exportMarkdownJson(",
            'Lang.t("export.md_caption")']:
    need("EX217-12 md-facade:" + tok, tok in md)
for tok in ["static func list(", "case \"callout\":",
            "case \"codeBlock\":", "case \"gallery\":",
            "case \"attachment\":", "case \"video\":",
            "func cardBlock(", "func mdRuns(",
            "isCardBlock", "func mdImage(",
            "cardBlocksJson"]:
    need("EX217-12 md-noresidue:" + tok, tok not in md)
# EX217-13 桥检测路四点
need("EX217-13 toolname", '"export_probe"' in proto)
need("EX217-13 dispatch", 'case "export_probe"' in tools)
need("EX217-13 coverage", "tool:export_probe" in cover)
need("EX217-13 failprobe-tool", '"export_fail_probe"' in proto)
need("EX217-13 failprobe-dispatch",
     'case "export_fail_probe"' in tools)
need("EX217-13 failprobe-cover",
     "tool:export_fail_probe" in cover)
need("EX217-13 failprobe-inject",
     "enum PdfFailInject" in rd("MomentExportPdf.swift")
     and "BridgeExportFailProbe" in probe)
need("EX217-13 probe-diag", "EXPORT probe" in probe
     and "PdfMaker" in probe)
# EX217-13 探针否定面收口（0.9.106 根治，审计
# D-L2）：否定断言须经 bodyMarkup 收口至正文标
# 记段（样式表段类名恒在位、整文档否定永假）；
# 旧整文档否定形态复现即红（负对照）。
need("EX217-13 probe-neg-scope",
     "func bodyMarkup" in probe
     and "bodyMarkup(htmlAv)" in probe
     and "bodyMarkup(html)" in probe)
need("EX217-13 probe-neg-noregress",
     "!htmlAv.contains(" not in probe
     and '!html.contains("export-columns")'
     not in probe)
# EX217-14 公式面（SVG 门面 + 原码回落）
need("EX217-14 math", "MathJaxEngine" in inlines
     and "math-source" in inlines
     and "math-display" in inlines)
# EX217-15 meta 入胶囊（fix_export_html_style_
# 20261203：双端编辑页真形态 = meta 在胶囊内标
# 题之下；初版照 Web 兜底页眉排成胶囊外兄弟行、
# 用户实报。胶囊外形态 + 页眉高 185 定值（含
pi = chrome.find("moment-export-title-pill")
mi = chrome.find("moment-export-meta")
need("EX217-15 meta-in-pill", 0 <= pi < mi
     and "</div><div class=\"moment-export-meta\""
     not in chrome
     and "height:var(--header-h)" in chrome)
need("EX217-15 no-185", "185px" not in chrome
     and "185px" not in styles)
# EX217-16 排版真值（同批：行距等效变量——编辑
# 页 lineHeightMultiple 乘自然行高、CSS 名义值
# 直写即红；段距 .5em（2026-12-09 节奏调优
# bc1795e0，旧 .65em 退役）；列表规则；正文字重钉
# 入；探针行为断言四点在位）
for tok in ["--line-body",
            "line-height:var(--line-body)",
            "--line-h1", "--line-quote",
            "--line-callout", "--line-code",
            "--font-weight-body", "--pill-h",
            "--header-h",
            ".note-paragraph{margin:0 0 .5em}",
            ".editor-body ul{", ".editor-body ol{",
            ".editor-body li{"]:
    need("EX217-16 type:" + tok, tok in styles)
need("EX217-16 no-nominal-lh",
     "line-height:1.75" not in styles)
need("EX217-16 probe-meta",
     "html_meta_inside_pill" in probe
     and "metaInsidePill" in probe)
need("EX217-16 probe-line", "html_line_body" in probe)
need("EX217-16 probe-para", "html_para_margin" in probe)
need("EX217-16 probe-mdmeta",
     "md_meta_absent_by_design" in probe)
# EX217-17 PDF 内容级断言（线C：探针 PDF 段：文
# 本层抽取 + 像素采样底色对账 + 图片对象计数；
# 桥 PDF 面不止字节数——红线第 9 条 PDF 面闭
# 合；原编号 EX217-15 与样式线 15/16 撞号，合
# 流改判 17、判据不变）
for tok in ["pdf_pages", "pdf_text_title",
            "pdf_text_body", "pdf_visual_body",
            "pdf_bg_color", "pdf_images"]:
    need("EX217-17 pdfcheck:" + tok, tok in probe)
need("EX217-17 pdfkit", "import PDFKit" in probe
     and "PDFDocument" in probe
     and "thumbnail" in probe)
need("EX217-17 cgpdf", "CGPDFDocument" in probe
     and "CGPDFDictionaryApplyBlock" in probe)
need("EX217-17 framework", "-framework PDFKit" in build)
# EX217-17 视觉通道（pdf_text_body 定因补，2026-
# 12-03）：正文片段视觉面经 Vision OCR 独立判
# 读，与文本层分立——通道缺位（import/请求/检
# 查名/框架任一回退）即红，防双通道退化回单
need("EX217-17 vision", "import Vision" in probe
     and "VNRecognizeTextRequest" in probe
     and "pdfVisualMissing" in probe
     and "pdf_visual_body" in probe)
need("EX217-17 vision-framework",
     "-framework Vision" in build)
# EX217-18 未解析音乐骨架（用户 2026-12-09 裁
# 定：种子音乐卡 loading 态编辑页骨架 vs 导出
# URL 卡分叉收口）：判定+模板 core 单源、双端
# HTML 委托 FFI/core、iOS PDF 自绘同判、导出
# CSS 骨架几何在位、桥探针行为判读在位；本地
# 骨架模板复活（Swift/Web 手写 link-card-
# skeleton 标记）即红——CSS 类名规则除外。
pdfmedia = rd("MomentExportPdfDrawMedia.swift")
need("EX217-18 core-predicate",
     "pub fn music_card_export_is_skeleton" in core_html
     and "pub fn export_music_skeleton_html" in core_html
     and "music_skeleton_predicate_and_template" in core_html)
need("EX217-18 ios-html-delegate",
     "musicCardExportIsSkeleton(" in blocks
     and "exportMusicSkeletonHtml(" in blocks
     and "link-card-skeleton" not in blocks)
need("EX217-18 ios-pdf-skeleton",
     "musicCardExportIsSkeleton(" in pdfmedia
     and "func drawMusicSkeleton" in pdfmedia)
need("EX217-18 css-skeleton",
     ".link-card-skeleton-cover{" in styles
     and "aspect-ratio:2.4/1" in styles
     and ".link-card-skeleton-line{" in styles)
need("EX217-18 probe",
     "html_music_skeleton" in probe
     and "163cn.tv" in probe)
web_export = rd("../../web/src/editor/export.rs")
need("EX217-18 web-delegate",
     "music_card_export_is_skeleton" in web_export
     and "export_music_skeleton_html" in web_export
     and "export_unresolved_music_card_is_skeleton"
         in web_export)
if problems:
    print("EX217 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("EX217 OK")
PYEOF
)
if [ "$EX217OUT" = "EX217 OK" ]; then
  ok "EX217-1..18 导出保真（上下文六面/chrome/data: 内嵌/背景模式/卡面全集/行内+层级/字重两档/字号变量/五语 9 键/双栏/斜杠落点/桥检测路/公式双面/meta 入胶囊/排版真值/PDF 内容断言/未解析音乐骨架）"
else
  bad "EX217 导出保真漂移：$EX217OUT"
fi

# ── 原 [218] 量测段（ML218-1..3）已整段迁出
# 为 [241]（fix_gate_static_coverage_20261204：该段纯源码扫描、原被同号 [218] 他段的宿主实跑拖入
# TREE 类；迁出后入静态段，子检号ML218-* 与判据逐字不变，见本文件尾 [241]）。


echo "[259] 列表多选（impl_list_multiselect_20261203，用户 2026-12-03 定案 + 同日改判打包双选 + 交互细节追加：长按进多选、底部操作栏导出/删除；导出走现行链双入口同体、多篇 ZIP/合并双选、合并逐篇分段各带底色；删除走登记核心批量软删 + 整组撤销；锁机制面：上下文双入口单点、批量删除单点、手势仲裁、交互令牌、五语键、构建接线、场景注册；纯核心以宿主表驱动真跑 + zipfile 消费方口径回读；2026-12-04 门禁治理改判：静态对账 MS218-1..10 已迁出为 [240] 入静态段，本组只余 MS218-11；A6 改判（2026-12-08）：ZIP 写出下沉 core，MS218-11 改静态接线锁入静态段；导出整链合流销账：core 取 STORED 确定性口径、FFI 统一 buildZip、multiExportZip 重复面删除）"
# ── MS218-1..10 静态对账已整段迁出为 [240]
# （fix_gate_static_coverage_20261204：该块纯源码对账、原被同组 MS218-11 的宿主实跑拖入TREE 类，
# 0.9.115 冒烟首轮 MS218-8 总遍数红号 MS218-* 与判据逐字不变，见本文件尾

# MS218-11 ZIP 写出接线（A6 改判 + 导出整链合流
# 销账）：写出本体单源 core zip_store::build_zip，
# 口径取低风险线 STORED 确定性形（金值字节 = 原
# Swift 手写段实跑形，core 单测
# zip_golden_bytes_match_retired_swift_writer 锁），
# FFI 统一 main buildZip 形、重复面 multiExportZip
# 删除（复活即红）；宿主抽段实跑退役，行为由 core
# 单测 + FFI 契约测守，本组静态接线锁：适配单点、
# 本地写出/CRC 零残留、失败记行、金值锁在位。
MS218CORE=../../../crates/core/src/zip_store.rs
if census @f MomentMultiExportCore.swift 'try buildZip(' P \
   'func zipData' =1 'func crc32' A 'ZIP-CORE' A \
   'multiExportZip(' A \
   '多选导出 zip 写出失败' P \
   && census @f "$MS218CORE" 'pub fn build_zip' P \
   'zip_golden_bytes_match_retired_swift_writer' P \
   && census @f ../bindings/moment_ffi.swift \
   'func buildZip' P 'func multiExportZip' A; then
  ok "MS218-11 ZIP 写出 core 单源接线（buildZip 适配单点 + STORED 金值锁 + 本地写出/CRC/multiExportZip 零残留 + 失败记行；行为归 core/FFI 单测）"
else
  bad "MS218-11 ZIP 写出接线漂移"
fi


echo "[219] 一次性手势提示（impl_image_gesture_hint_20261203，审计 P-09：加图门禁——长按进卡编辑态才可加图/换头像——定案不变、只补发现路径。锁机制面：判定单点与呈现即落旗的只出一次机制、五触发点与启用条件、宿主浮层与桥注册面、五语文案、指南种子试行条、诊断覆盖登记、门禁本体零变更（空态常驻文案计数守恒）；行为面由桥场景（editor.gestureHint 面 reset→触发→三判读键）装机跑守。负对照：摘任一触发点/摘落旗写/摘注册面/摘任一语键 → 对应子项即红）"
# GH219-1..8 单点 python 对账（子项失败逐名回报）。
GH219OUT=$(python3 - "$SH" <<'PYEOF'
import json, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
hint = rd("MomentGestureHint.swift")
build = rd(sys.argv[1])
bv = rd("MomentBlockViews.swift")
iv = rd("MomentImageViews.swift")
ab = rd("MomentAttachmentBlocks.swift")
eh = rd("MomentEditorHeader.swift")
ev = rd("MomentEditorView.swift")
lib = rd("MomentLibrary.swift")
cover = rd("MomentDiagCoverage.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# GH219-1 新文件落位 + 构建接线（遍数基数
# 随新文件入册同步改判：176→177，fix_pdf_
# text_layer 乙案补录文件入册；0.9.123 合
# 流两增并存改判 →199，账见 release_0.9.
# 2026-12-09 合流三新文件入册：201→204；第五合流 DragLift primary 补登 +
# SZ216 拆 RunPaste/WidthCappedLayout 入册：204→207。
# 123.md §二；其后 SZ216 拆分 RunSpan 入
need("GH219-1 file", len(hint) > 1000)
need("GH219-1 build-count",
     build.count("MomentGestureHint.swift")
     == build.count("MomentApp.swift") > 0)  # 相对锁：全遍入参同数（SZ216-2/3 集合锁守完整），不锁绝对遍数
need("GH219-1 build-obj",
     build.count("gesture_hint.o") == 2)
need("GH219-1 build-primary",
     build.count('-primary-file "$HERE/MomentGestureHint.swift"') == 1)
# GH219-2 只出一次机制：两旗键 + 呈现即落旗 +
# 查旗先行 + busy 不消费 + 世代守卫计时收起
for tok in ["moment_hint_image_card_v1",
            "moment_hint_avatar_v1",
            "UserDefaults.standard.set(true",
            "reason: \"shown\"", "reason: \"busy\"",
            "self.generation == gen",
            "HINT show", "HINT hide", "HINT skip"]:
    need("GH219-2 mech:" + tok, tok in hint)
need("GH219-2 flag-before-show",
     hint.index("Self.hasShown(kind)")
     < hint.index("UserDefaults.standard.set(true"))
# GH219-3 五触发点与启用条件（编辑态不教）
need("GH219-3 gallery", bv.count("gestureHintTrigger") == 1
     and "items.isEmpty && !editing" in bv)
need("GH219-3 image", iv.count("gestureHintTrigger") == 1
     and "isCardEditing" in iv)
need("GH219-3 attach", ab.count("gestureHintTrigger") == 2
     and ab.count("block.imageURL == nil") >= 2)
need("GH219-3 avatar", eh.count("gestureHintTrigger") == 1
     and "EditorModel.avatarEditId" in eh)
# GH219-4 宿主浮层 + 桥注册面（三判读键 + reset）
need("GH219-4 host", ev.count("GestureHintOverlay()") == 1)
need("GH219-4 surface", '"editor.gestureHint"' in ev
     and "resetForProbe" in ev)
for tok in ['"imageShown"', '"avatarShown"', '"active"']:
    need("GH219-4 state:" + tok, tok in ev)
# GH219-5 五语两键（值逐字守 zh-CN 任务书原文）
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.load(open("../../web/lang/%s.json" % code,
                          encoding="utf-8"))
    need("GH219-5 lang:" + code,
         "hint.image_add_longpress" in pack
         and "hint.avatar_longpress" in pack)
zh = json.load(open("../../web/lang/zh-CN.json",
                    encoding="utf-8"))
need("GH219-5 zh-value",
     zh.get("hint.image_add_longpress")
     == "长按进入编辑可添加图片"
     and zh.get("hint.avatar_longpress")
     == "长按头像进入编辑可更换头像")
# GH219-6 指南种子试行条（源头补、g16 独立块）
need("GH219-6 seed", '"id":"g16"' in lib
     and "长按任意一张图片卡进入编辑态" in lib
     and "头像也是先长按进入编辑态" in lib)
# GH219-7 诊断覆盖登记（模块 + 决策锚 + 桥路径）
need("GH219-7 coverage", 'module: "gesturehint"' in cover
     and '"editor.gestureHint"' in cover
     and 'decision: ["HINT skip"]' in cover
     and "surface:editor.gestureHint" in cover)
# GH219-8 门禁本体零变更：空态常驻文案四面计
# 数守恒（1/1/2）+ 触发修饰只报到不调门禁入口
need("GH219-8 gate-copy",
     bv.count("media.edit_add_hint") == 1
     and iv.count("media.edit_add_hint") == 1
     and ab.count("media.edit_add_hint") == 2)
need("GH219-8 hint-no-gate-touch",
     "enterCardEdit" not in hint
     and "enterAvatarEdit" not in hint
     and "pickImage" not in hint)
if problems:
    print("GH219 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("GH219 OK")
PYEOF
)
if [ "$GH219OUT" = "GH219 OK" ]; then
  ok "GH219-1..8 手势提示（构建接线 184 遍/只出一次机制/五触发点/宿主+注册面/五语两键/指南 g16/覆盖登记/门禁零变更）"
else
  bad "GH219 手势提示漂移：$GH219OUT"
fi

echo "[232] VoiceOver 标注普查（impl_voiceover_labels_20261203，P-06：基线 accessibilityLabel 全仓 13 处 → 逐面补齐；锁机制面：五语 a11y 键齐、Button 标签普查分类（图标钮无标签即红、CUSTOM 须入裁定册）、空标题 Toggle 必带标签、onTapGesture 处置普查（已治/遮罩隐藏/登记豁免）、图面命中点必随 imageFaceA11y 收口、点名锁；负对照：撤任一处标签/处置对应子项即红；组号沿革：本段原挂 [218] 与多组撞号、整号被静态段抽取器归 TREE 类（同号他段含宿主实跑），普查本体纯源码扫描，2026-12-04 断言登记面前置治理独立成组 [232] 入本机静态段，子检号 AX218-* 与判据一字不变——0.9.111 AX218-2 头像钮未登记红即此漏）"
AX218OUT=$(python3 - <<'AXEOF'
import json, os, re, sys

APP = "."
EXCLUDE = ("UITest", "Scenarios", "Export", "DiagCoverage",
           "LiveOps", "LiveActivity", "BridgeTools",
           "BridgeProtocol", "BridgeTransport", "BridgeOps",
           "BridgeRestore", "BridgeEditorTools",
           "BridgeReadTools", "BridgeExportProbe",
           "BridgeSettingsTools")
files = {}
for fn in sorted(os.listdir(APP)):
    if fn.endswith(".swift") and not any(x in fn for x in EXCLUDE):
        files[fn] = open(os.path.join(APP, fn),
                         encoding="utf-8").read()
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)

# AX218-1 五语键齐（a11y.* 12 键 × 5 包；
# 2026-12-05 0.9.122 合流门改判：mdBar 三入
# 口③样式钮（MomentEditorMenus）为纯图标新
# UI、无既有键可复用，五语包同批新增
# a11y.md_styles、键表 11→12 扩容，判据不变
A11Y_KEYS = ["a11y.home_avatar", "a11y.watchdog_dismiss",
             "a11y.todo", "a11y.todo_done", "a11y.todo_pending",
             "a11y.remove_image", "a11y.image",
             "a11y.tap_to_edit", "a11y.selected",
             "a11y.not_selected", "a11y.bg_color",
             "a11y.md_styles"]
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.load(open("../../web/lang/%s.json" % code,
                          encoding="utf-8"))
    miss = [k for k in A11Y_KEYS if k not in pack]
    need("AX218-1 lang:" + code, not miss)

# ---- Button 普查分类器 ----
def balanced(src, i, open_c, close_c):
    depth = 0
    j = i
    while j < len(src):
        c = src[j]
        if c == open_c:
            depth += 1
        elif c == close_c:
            depth -= 1
            if depth == 0:
                return src[i:j + 1], j + 1
        j += 1
    return src[i:], len(src)

def parse_button(src, start):
    """return (args, label_region, tail) or None"""
    i = start + len("Button")
    while i < len(src) and src[i] in " \t\n":
        i += 1
    args = ""
    if i < len(src) and src[i] == "(":
        args, i = balanced(src, i, "(", ")")
        while i < len(src) and src[i] in " \t\n":
            i += 1
    if i >= len(src) or src[i] != "{":
        return None
    blk1, e1 = balanced(src, i, "{", "}")
    j = e1
    while j < len(src) and src[j] in " \t\n":
        j += 1
    label = None
    lend = e1
    if src[j:j + 6] == "label:":
        k = src.find("{", j)
        if k >= 0:
            label, lend = balanced(src, k, "{", "}")
    elif j < len(src) and src[j] == "{":
        label, lend = balanced(src, j, "{", "}")
    if label is None:
        # 单尾随闭包：带 action: 的形参表 → 闭包即 label；
        # 无形参表（Button {）→ 闭包为 action、无 label 区
        if "action:" in args or "action)" in args:
            label, lend = blk1, e1
        elif args:
            label, lend = blk1, e1
        else:
            return (args, "", src[e1:e1 + 500])
    return (args, label, src[lend:lend + 500])

# 已裁定 CUSTOM（label 为含 Text 的自定义视图/标题串入参）
# 2026-12-04 0.9.111 补登（沿革）：MomentHomeAvatar 的
# ProfileAvatarFace 为纯图面，其 VoiceOver 标签面不在
# 本体文件内——唯一消费点 MomentHomeHeader 以 P-06
# （五语键经 AX218-1 证齐），属已有等值标签面，裁定
# 入册；判据意图不变（无标签的 CUSTOM 仍红）。
REGISTRY = [
    ("MomentHomeAvatar.swift", "ProfileAvatarFace"),
    ("MomentHomeGrid.swift", "state.action"),
    ("MomentBridgeSettings.swift", "ui.keyCopied"),
    ("MomentBridgeSettings.swift", "ui.confirmRevoke"),
    ("MomentHomeHeader.swift", "CompactTitle"),
    ("MomentPermissionsView.swift", "rowContent(item, status)"),
    ("MomentSettingsLanguage.swift", "rowCard("),
    ("MomentBridgePluginStoreFilter.swift", "categoryRow("),
]
PRIMS = ("Image(", "ZStack", "HStack", "VStack", "Circle",
         "RoundedRectangle", "Rectangle", "Color", "Spacer",
         "Capsule", "Ellipse", "Path", "Group")
for fn, src in files.items():
    for m in re.finditer(r"\bButton\b(?!Style)", src):
        parsed = parse_button(src, m.start())
        if parsed is None:
            continue
        args, label, tail = parsed
        if re.match(r'\(\s*"', args) or "Lang.t" in args[:40]:
            continue  # 标题串 init
        if "Text(" in label or "Label(" in label:
            continue
        if "accessibilityLabel" in tail:
            continue
        if any(fn == f and a in (args + label)
               for f, a in REGISTRY):
            continue
        # 判定 label 区构成：仅图元 = ICON-ONLY；含其它
        # 自定义视图调用 = CUSTOM 未裁定
        views = set(re.findall(r"\b([A-Z]\w*)\s*\(", label))
        custom = views - {v.rstrip("(") for v in PRIMS} \
            - {"FontFactory"}
        kind = "CUSTOM" if custom else "ICON-ONLY"
        line = src.count("\n", 0, m.start()) + 1
        problems.append("AX218-2 %s:%d %s label=%r"
                        % (fn, line, kind, label[:40]))

# AX218-3 空标题 Toggle 必带标签
# 改判（2026-12-27）：标签认 Toggle 本体括号
# 配平后的修饰链，不认固定字符窗——长 Binding
# （双栏默认开关）把标签推出旧 1500 窗误红；
# 链外标签不算数，判据不降。
for fn, src in files.items():
    for m in re.finditer(r'Toggle\(\s*""', src):
        _args, _end = balanced(src, m.start() + 6,
                               "(", ")")
        _tail = src[_end:_end + 600]
        _chain = "\n".join(
            ln for ln in _tail.split("\n")
            if ln.strip().startswith("."))
        need("AX218-3 toggle:%s:%d"
             % (fn, src.count("\n", 0, m.start()) + 1),
             "accessibilityLabel" in _chain)

# AX218-4 onTapGesture 处置普查（已治/遮罩隐藏/登记豁免）
TAP_TOKENS = ("accessibilityHidden(true)",
              "accessibilityElement(",
              "accessibilityAddTraits(",
              "accessibilityAction(",
              "imageFaceA11y(")
TAP_EXEMPT = [
    ("MomentEditorView.swift", "exitCardEdit(via:"),
    ("MomentEditorViewContent.swift", "EDIT canvas focus"),
    ("MomentImageFace.swift", "perform: onTap"),
    # 2026-12-03 合流批登记三件（AX218 首跑全量
    # 普查面）：多选两尾巴的点按收口在组合点
    # （行/卡本体 accessibilityElement .combine +
    # isButton，MomentHomeGrid 两面）、不在修饰器
    ("MomentHomeMultiSelect.swift",
     "store.toggleFromRow(id: memo.id)"),
    ("MomentHomeGridSwipe.swift",
     "store.toggleFromRow(id: memo.id)"),
    ("MomentSettingsBackup.swift", "cancelStagedMerge()"),
    ("MomentGestureHint.swift", "center.dismissByTap()"),
    # 2026-12-05 0.9.122 合流批登记：公式点按面
    # （MdMathView，两宿主 MdBlockView/MdSegs-
    # View 恒在 MdPreviewView 容器内）——点按的
    # 无障碍等价路在组合点：容器 .accessibility-
    ("MomentMdPreviewView.swift", "editor.beginMdEdit("),  # 308 B 件整替：公式点按面认预览容器
]
for fn, src in files.items():
    for m in re.finditer(r"\.onTapGesture", src):
        win = src[max(0, m.start() - 450):m.start() + 420]
        if any(t in win for t in TAP_TOKENS):
            continue
        winx = src[m.start():m.start() + 700]
        if any(fn == f and a in winx for f, a in TAP_EXEMPT):
            continue
        problems.append("AX218-4 tap:%s:%d"
                        % (fn, src.count("\n", 0, m.start()) + 1))

# AX218-5 图面命中点必随无障碍收口
for fn, src in files.items():
    for m in re.finditer(r"\.imageFaceHit\(", src):
        win = src[m.start():m.start() + 500]
        need("AX218-5 face:%s:%d"
             % (fn, src.count("\n", 0, m.start()) + 1),
             ".imageFaceA11y(" in win)

# AX218-6 点名锁（高值面标签在位）
SPOTS = [
    ("MomentEditorHeader.swift",
     '.accessibilityLabel(Lang.t("editor.avatar_aria"))'),
    ("MomentSettings.swift",
     'Lang.t("common.back_aria")'),
    ("MomentHomeHeader.swift", 'Lang.t("a11y.home_avatar")'),
    ("MomentHomeHeader.swift", 'Lang.t("empty.clear_search")'),
    ("MomentRescue.swift", 'Lang.t("a11y.watchdog_dismiss")'),
    ("MomentExportPanel.swift",
     'Lang.t("export.back_aria")'),
    ("MomentEditorViewPanels.swift", '"a11y.bg_color"'),
    ("MomentEditorBlockRow.swift", '"a11y.todo_done"'),
    ("MomentEditorViewContent.swift",
     '.accessibilityLabel(Lang.t("menu.twopane"))'),
    ("MomentBridgeSettings.swift", ".accessibilityLabel(name)"),
    ("MomentImageFace.swift", "func imageFaceA11y"),
    ("MomentImageFace.swift", "func faceA11yLabel"),
]
for fn, tok in SPOTS:
    body = files.get(fn, "")
    if not body and os.path.exists(fn):
        body = open(fn, encoding="utf-8").read()
    need("AX218-6 spot:%s:%s" % (fn, tok[:28]),
         tok in body)
need("AX218-6 diag-count",
     files.get("MomentDiagView.swift", "")
     .count("accessibilityLabel") >= 3)
need("AX218-6 bridge-count",
     sum(files.get(f, "").count("accessibilityLabel")
         for f in ("MomentBridgeSettings.swift",
                   "MomentBridgeExtUX.swift",
                   "MomentBridgeAdvanced.swift")) >= 3)

if problems:
    print("AX218 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AX218 OK")
AXEOF
)
if [ "$AX218OUT" = "AX218 OK" ]; then
  ok "AX218-1..6 VoiceOver 普查（五语键/Button 分类/Toggle 标签/点按面处置/图面收口/点名锁）"
else
  bad "AX218 VoiceOver 普查漂移：$AX218OUT"
fi

echo "[260] 搜索单源与新鲜度（ios_sync 改判，血统：原组锁补充索引增量维护 impl_search_index_incremental_20261203；补充扫描退役后索引/登记/审计面不存在，改锁退役零残留 + FFI 单源接线 + 新鲜度场景步 + 自建篇登记）"
# SI218-1 退役零残留：gram 索引/登记漏斗/同步审计/拼装缓存
# 全退（回潮任一即红）。
if census @f "$LIBALL" 'SearchGramIndex' =0F 'noteSearch' =0F 'ensureSearchIndex' =0F \
   'searchIndex' =0F 'haystackCache' =0F 'SEARCH index' =0F; then
  ok "SI218-1 补充索引退役零残留"
else
  bad "SI218-1 补充索引残留回潮"
fi
# SI218-2 计算单点 FFI 接线：computeSearchHits 只走
# searchIdsJson、结果按 memos 序。
SEG218C2=$(awk '/func computeSearchHits\(query:/,/^    }/' "$LIBALL")
if census @e SEG218C2 "$SEG218C2" 'lib.searchIdsJson(query: query)' PF \
   'memos.map(\.id).filter' PF 'contains(needle)' =0F; then
  ok "SI218-2 计算单点只走 FFI core 单源（memos 序）"
else
  bad "SI218-2 计算单点接线漂移"
fi
# SI218-3 新鲜度承接面（线 BU2 移除 perf 景新鲜度步后：搜索新鲜度运行时面由 home_search_cycle
# 景（改题回首页新鲜度合取）+ Web probe_search_hits/cache 承接，perf 步零残留）。
if census @f "$UITESTALL" 'name: "home_search_cycle"' P @f "$BSCENALL" 'search_fresh_edit_hit' A 'perfSearchFreshness' A; then
  ok "SI218-3 新鲜度承接面在位（home_search_cycle + perf 步零残留）"
else
  bad "SI218-3 新鲜度承接面漂移"
fi
# SI218-4 附件入店漏斗接线（ios_sync）：Library 漏斗单点 +
# 原生入口全走漏斗（putAttachment 直写只剩定义与桥种子面，
# 编辑器三文件零直写）+ attach_store 景登记。
if census @f "$LIBALL" 'func storeAttachment(' =1F 'lib.storeAttachment(' =1F \
   'attach.storage_full' P @f "$UITESTALL" 'attach_store' P 'attach_dedup_reuse' P \
   'attach_large_accepted' P; then
  ok "SI218-4 附件入店漏斗接线 + attach_store 景在位"
else
  bad "SI218-4 附件入店漏斗接线漂移"
fi
# SI218-5 场景自建篇登记普查（清理泄漏防回归）：铸篇/登记总计数对账（线 BU2 移除 perf 景
# 新鲜度步后总计数 4/4/4→2/2/2，登记恒等口径不变）。
if census @f "$BSCENALL" 'UITestFixture.register(' PF 'fixtureIds.append(' PF \
   'BridgeScenarioFixtureCleanup.run' P \
   && [ "$(grep -cE 'let [a-zA-Z]+ = [a-zA-Z.]*\.create\(\)' "$BSCENALL")" -eq "$(cntF 'UITestFixture.register(' "$BSCENALL")" ] \
   && [ "$(cntF 'UITestFixture.register(' "$BSCENALL")" -eq "$(cntF 'fixtureIds.append(' "$BSCENALL")" ]; then
  ok "SI218-5 场景自建篇登记普查（总计数 2/2/2 恒等）"
else
  bad "SI218-5 场景自建篇登记漂移"
fi


echo "[261] 跨栏拖拽（impl_cross_column_drag_20261203，产品审计 P-08 定案补齐：independent 双栏此前落点栏内钳制、跨栏一步未做——本组锁新机制全集：DragTargetCore 指针规则（Web computeTarget 等价：二维最近单元 + 中点判前后 + remove/insert 终位）纯核心编译实跑、引擎双轴位移、窗口帧同点回报、拾起几何快照 + ids 对账失效回退、落点单点 commitDrag/dragShift 同源消费、区间让位跨界、被拖行横移跟指 + 拖拽期裁剪放行、DRAG trace 四段记行、桥景 drag_cross_column 注册；flow 不跨栏定案不变（主路与钳制同以 twoPaneIndependent 为门、flow 恒走原路），落盘恒一刀切（F-16 锚同数维护，EB63-8 不动））"
# XC218-1 纯核心在位 + 纯度（负对照：混入UI 框架即失去宿主编译资格、行为表失效）。
if census @f MomentDragTarget.swift 'enum DragTargetCore' P 'static func targetIndex' P \
   'static func dividerX' P 'static func pointerColumn' P 'import SwiftUI' A 'import UIKit' A; then
  ok "XC218-1 跨栏落点纯核心在位（DragTargetCore + 纯度无 UI 依赖）"
else
  bad "XC218-1 纯核心缺件或纯度漂移"
fi
# XC218-2 核心行为表驱动：MomentDragTarget.swift 与内嵌断言体以宿主 swiftc 编译运行——
# 跨栏双向/栏内上下/命中自身不动/中点严界（py == midY 判后、py == midY−1 判前）/
XC218D=$(mktemp -d)
cat > "$XC218D/main.swift" <<'XC218EOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond {
        failures += 1
        print("FAIL \(name)")
    }
}
func R(_ x: Double, _ y: Double) -> DragTargetRect {
    DragTargetRect(x: x, y: y, w: 280, h: 50)
}
// 双栏合成几何（分界 3）：左栏 x=16、右栏
// x=344、栏宽 280、行高 50、栏内 y 200/256/312。
let rects = [R(16, 200), R(16, 256), R(16, 312),
             R(344, 200), R(344, 256), R(344, 312)]
func T(_ from: Int, _ px: Double, _ py: Double)
    -> Int {
    DragTargetCore.targetIndex(
        rects: rects, from: from, px: px, py: py)
}
let boundary = rects.count / 2
check(T(0, 484, 240) == boundary, "cross L2R after right head")
check(T(0, 484, 210) == 2, "before right head is left tail")
check(T(4, 156, 210) == 0, "cross R2L to head")
check(T(1, 156, 352) == 2, "in-column down")
check(T(2, 156, 210) == 0, "in-column up to head")
check(T(1, 156, 281) == 1, "own center no move")
check(T(5, 484, 337) == rects.count - 1, "own center right tail")
check(T(0, 156, 700) == 2, "far below stays own column end")
check(T(0, 484, 225) == boundary, "midpoint exact is after")
check(T(0, 484, 224) == 2, "midpoint minus one is before")
check(DragTargetCore.dividerX(
        rects: rects, boundary: boundary)
      == (rects[boundary - 1].x + rects[boundary - 1].w
          + rects[boundary].x) / 2,
      "divider derived midpoint")
check(DragTargetCore.dividerX(
        rects: rects, boundary: 0) == nil,
      "divider nil at boundary 0")
check(DragTargetCore.dividerX(
        rects: rects, boundary: 6) == nil,
      "divider nil at boundary count")
check(DragTargetCore.pointerColumn(
        rects: rects, boundary: 3, px: 484) == 1,
      "pointer column right")
check(DragTargetCore.pointerColumn(
        rects: rects, boundary: 3, px: 156) == 0,
      "pointer column left")
check(DragTargetCore.column(of: 3, boundary: 3) == 1
      && DragTargetCore.column(of: 2, boundary: 3) == 0,
      "index column attribution")
check(DragTargetCore.targetIndex(
        rects: [], from: 0, px: 10, py: 10) == 0,
      "empty rects returns from")

if failures == 0 {
    print("DRAG_TARGET_PASS")
} else {
    print("DRAG_TARGET_FAIL \(failures)")
    exit(1)
}
XC218EOF
SWIFTC218=""
for c218 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c218" ] && [ -x "$c218" ]; then
    SWIFTC218="$c218"; break
  fi
done
if [ -n "$SWIFTC218" ] \
   && "$SWIFTC218" -O -o "$XC218D/dt_test" \
        MomentDragTarget.swift "$XC218D/main.swift" \
        2>"$XC218D/err.log" \
   && [ "$("$XC218D/dt_test" 2>/dev/null)" = "DRAG_TARGET_PASS" ]; then
  ok "XC218-2 落点核心行为表全过（跨栏双向/栏内/自身/中点严界/分界派生）"
else
  bad "XC218-2 落点核心行为表失败（swiftc=$SWIFTC218，详见编译/运行输出）"
  sed 's/^/    XC218-2: /' "$XC218D/err.log" | head -5
  "$XC218D/dt_test" 2>/dev/null | sed 's/^/    XC218-2: /' | head -5
fi
rm -rf "$XC218D"
# XC218-3 引擎双轴面：拾起携窗口点、拖动携
# 双轴位移（旧单轴 startY 口径退役）。
# 改判沿革（0.9.123）：拾起分诊盖戳（fix_native_123_verdicts 件 3a）令 onPickup 增携按压时刻 (CGPoint, CFAbsoluteTime)、调用点同增 pressStart 实参——双轴投递判据不变，字面据实改判。
# 改判（2026-12-23 卡块拾起整替自有触点识别器后）：投递形为
# onPickup(self.startPoint, self.pressStart) + dx/dy 派生后
# onDrag(dx, dy)，双轴判据不变、字面据实改判并锁 dx/dy 派生源。
if census @f MomentDrag.swift 'var onPickup: (CGPoint, CFAbsoluteTime) -> Void' P \
   'var onDrag: (CGFloat, CGFloat) -> Void' P 'row.onPickup(self.startPoint,' P \
   'self.pressStart)' P 'let dx = lastWindowPoint.x - startPoint.x' P \
   'let dy = lastWindowPoint.y - startPoint.y' P 'row.onDrag(dx, dy)' P; then
  ok "XC218-3 按压引擎双轴投递（拾起点+盖戳 + dx/dy）"
else
  bad "XC218-3 引擎投递面漂移"
fi
# XC218-4 窗口帧通道：BlockState 两字段 + 行盒位置路同点回报（.global）。
# 改判血统（2026-12-29）：行盒 GeometryReader 整替 RowPosSnap 两路，
# winMin 写点认 snap 形、global 查询在位置路变换（详锁 [419]）。
if census @f MomentLibraryTypes.swift 'var winMinX: CGFloat = 0' P 'var winMinY: CGFloat = 0' P @f \
   "$EVIEWALL" 'block.winMinX = win.x' P 'block.winMinY = win.y' P; then
  ok "XC218-4 窗口帧字段 + 行盒同点回报"
else
  bad "XC218-4 窗口帧通道缺件"
fi
# XC218-5 模型单点：快照捕获（缺帧记行回退）+ 落点单点（ids 对账守卫）+ 变化打点+ commit 记行四件。
if census @f "$EMODELALL" 'func captureDragGeom(pointer: CGPoint?)' P 'DRAG geom captured' P \
   'DRAG geom missing' P 'func dragTargetIndex() -> Int?' P 'dragGeomIds == blocks.map' P \
   'func logDragTargetIfChanged()' P 'DRAG target to=' P 'DRAG commit from=' P; then
  ok "XC218-5 几何快照 + 落点单点 + trace 记行四件"
else
  bad "XC218-5 模型跨栏面缺件"
fi
# XC218-6 commitDrag 两路分流：主路指针规则在位 + 回退路钳制保留（负对照同锁）。
# W5 改判：回退账收口 dragFallbackTarget 单点（任务34，与跟手刻度同源），
# commitDrag 段认单点调用、钳制双锚改在单点段内锁，判据强度不变。
XC218SEG_CD=$(awk '/func commitDrag/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
XC218SEG_FB=$(awk '/func dragFallbackTarget/ {f=1} f {print} f && /^    }$/ {exit}' "$EMODELALL")
if census @e XC218SEG_CD "$XC218SEG_CD" 'let target = dragTargetIndex()' P \
   'to = dragFallbackTarget(from: from)' P 'crossFlag' P \
   @e XC218SEG_FB "$XC218SEG_FB" 'to = min(to, b - 1)' P 'to = max(to, b)' P; then
  ok "XC218-6 落位主路（指针规则）+ 回退钳制并存"
else
  bad "XC218-6 落位两路分流漂移"
fi
# XC218-7 dragShift 两路：区间让位（跨界统一式）+ 回退栏界门保留。
XC218SEG_DS=$(awk '/var dragShift/ {f=1} f {print} f && /^    }$/ {exit}' "$EVIEWALL")
if census @e XC218SEG_DS "$XC218SEG_DS" 'me > from && me <= to' P 'me < from && me >= to' P \
   'if (from < b) != (me < b) { return 0 }' P; then
  ok "XC218-7 让位区间式（跨界）+ 回退栏界门并存"
else
  bad "XC218-7 让位两路漂移"
fi
# XC218-8 呈现接线：被拖行横移跟指 + 拖拽期裁剪放行 + 行面 dragX 驱动同体。
if census @f "$EVIEWALL" 'var rowDragOffsetX: CGFloat' P '.offset(x: rowDragOffsetX, y: rowDragOffset)' P \
   'scrollClipDisabled(' P '"dragX": { d in' P 'dragMove(dx: dx, dy: dy)' P; then
  ok "XC218-8 横移跟指 + 裁剪放行 + dragX 驱动接线"
else
  bad "XC218-8 呈现接线缺件"
fi
# XC218-9 桥景注册 + 断言面（一刀切 + trace commit 双向）；名集恒等由 B25-11 普查守。
if census @f "$UITESTALL" 'name: "drag_cross_column"' P 'UITestScenarioDragCrossColumn' P 'anchor_one_cut' P \
   'DRAG commit from=' P 'cross=false' P; then
  ok "XC218-9 跨栏桥景注册 + 一刀切/trace 断言面"
else
  bad "XC218-9 桥景缺件"
fi
# XC218-10 构建接线：两新文件全遍登记 +两 .o 恰 2（primary 产出 + 主链接行）。
# XC218-10 构建接线归 B16-1b 构建名单集合恒等普查（[16]）。

echo "[234] PDF 单次生成整链重构（refactor_pdf_single_pass，2026-12-04 用户改判：补录架构本身是消费方打补丁——乙案补录[220]→增量叠加[222]→拒因记行与字体改名[228]四层叠加仍在真机回落（0.9.111 装机判读表第三支 append-verify 命中）；改判生成面重构：PdfMaker 弃 createPDF、经 viewPrintFormatter 打印面 + UIPrintPageRenderer 单长页纸面一次成文（真实文本算子 + CG 合规嵌入子集字体带 ToUnicode、文本层按构造可抽），补录装置整套删除（两文件 + 量测/自验/回落路 + 记行面、零残留）；打印面几何与屏面逐值对齐（@media print shell 内距/页眉宽与下距同屏面值）消解分页等价性缺口，合并文档分页指令在生成面单点中和、保单长页堆叠形态；PL220/PT221/PV222/PV228 四组随装置删除改判为本组——判据意图（pdf_text_body 文本真在层内、export_probe 57 项）由探针在新生成面继续守、一条不降；本组归静态段（纯源码扫描））"
# PR234-1 新生成面落位（打印面单次生成 +单长页纸面 + 生成路径决策记行）
if census @f MomentExportPdf.swift 'viewPrintFormatter' P 'UIPrintPageRenderer' P 'override var paperRect' P \
   'override var printableRect' P 'EXPORT pdf render path=print' P 'UIGraphicsBeginPDFContextToData' P; then
  ok "PR234-1 打印面单次生成落位（formatter + 单长页纸面 + 决策记行）"
else
  bad "PR234-1 打印面单次生成缺件"
fi
# PR234-2 createPDF 与补录装置源码面零残留（两文件不存在 + 全仓 swift 补录 token 清零 + createPDF
# 调用面退场）
if census @f MomentExportPdf.swift 'createPDF(configuration' =0 'WKPDFConfiguration' =0 \
   && [ ! -f MomentExportPdfTextLayer.swift ] && [ ! -f MomentExportPdfAppend.swift ] \
   && [ "$(grep -l 'PdfAppendCore\|PdfTextLayer\|EXPORT pdf supplement\|EXPORT pdf measure' *.swift 2>/dev/null | wc -l | tr -d ' ')" = 0 ]; then
  ok "PR234-2 补录装置零残留（两文件退场 + 补录 token 全仓清零 + createPDF 退场）"
else
  bad "PR234-2 补录装置残留"
fi
# PR234-3 构建面零残留（两文件与两 .o 自构建清单退场）
if census @f "$SH" 'MomentExportPdfTextLayer.swift' =0 'MomentExportPdfAppend.swift' =0 \
   'export_pdf_textlayer.o' =0 'export_pdf_append.o' =0; then
  ok "PR234-3 构建面零残留（两文件/两 .o 退场）"
else
  bad "PR234-3 构建面残留"
fi
# PR234-4 打印面几何（改判 2026-12-04 fix_pdf_content_inset：原判据「shell 打印内距与屏面逐值同值」
# 已被 0.9.115 装机证伪——它放行了 @page 边距归零后的内容总内缩塌full：61.35 量尺经 0.9.117
# 装机被用户判退（编辑页同位对比仍不足），总判据换编
if census @f MomentExportStyles.swift \
   '.moment-export-shell{width:100%;max-width:none;margin:0;padding:0 4.0712% 40px}' P '24px 44px' =0 \
   'calc(16mm' =0 'width:100cqw;margin:0 0 0 calc(50% - 50cqw);break-inside:avoid' P; then
  ok "PR234-4 打印面几何对齐（页眉同屏面值 + 横向内距编辑页比例单点）"
else
  bad "PR234-4 打印面几何漂移"
fi
# PR234-5 合并分页中和（生成面单点：page-break 内联指令中和为 auto，保单长页堆叠）
if census @f MomentExportPdf.swift 'page-break-before:auto' P 'replacingOccurrences' P; then
  ok "PR234-5 合并分页中和（生成面单点）"
else
  bad "PR234-5 合并分页中和缺件"
fi
# PR234-6 诊断覆盖登记（export 条目认领新记行面、补录锚退场）
if census @f MomentDiagCoverage.swift '"EXPORT pdf render"' P 'EXPORT pdf supplement' =0 \
   'MomentExportPdfTextLayer' =0; then
  ok "PR234-6 DiagCoverage 导出条目登记（render 锚 + 补录面退场）"
else
  bad "PR234-6 诊断覆盖登记漂移"
fi
# PR234-29 超限块边界分割（2026-12-09 用户改判：超 14000pt 不整体
# 缩小，JS 块分组逐段单页 + PDFKit 合并；等比压缩面零残留）
if census @f MomentExportPdf.swift 'pageHeightCap: CGFloat = 14000' P \
   'EXPORT pdf split segments=' P 'PDFDocument(data:' P \
   'break-inside:avoid' P '等比压缩' =0 'sliceH' =0; then
  ok "PR234-29 超限块边界分割（上限单点 + 分组记行 + 合并 + 分片守卫）"
else
  bad "PR234-29 超限分割机制漂移"
fi
echo "[234b] PDF 长文档尺寸落定（fix_pdf_longdoc_settle，2026-12-04：0.9.112 装机实报长篇导出直接失败——Diag 原因行「PDF make create failed: empty content size」定层：didFinish 同步单读 contentSize、长文档首布局未落定恒读 0；改判落定等待（挂窗后轮询至连续两读不变、有界超时、末值续行），量测读落定值与 AGENTS 量测纪律同型；探针补长文档夹具一例（短夹具布局早落定、竞态不显形））"
# PR234-7 尺寸落定等待机制（2026-12-09 超限分割改判：落定出口
# render→settled 分流；等待入口 + 轮询 + 稳定判据 + 拍数上限 + settle 读数入决策记行；
# contentSize 读取收敛轮询单点、didFinish 直读形态清零；191 SZ216 拆 MomentExportSharePreview 后本文件 contentSize 读取 2→1、分享预览面读取随迁新文件）
if census @f MomentExportPdf.swift 'beginSettle' P 'settlePoll' P 'settleMaxTicks' P 'settleStable' P \
   'settled(wv, content: settleLast)' P 'settle=' P 'wv.scrollView.contentSize' =1 'didFinish' '>=1'; then
  ok "PR234-7 尺寸落定等待（轮询单点 + 稳定判据 + 有界上限 + settle 读数）"
else
  bad "PR234-7 尺寸落定等待缺件"
fi
# PR234-8 探针长文档夹具（长夹具构造 + 第二制文件名 + pdf_long_* 三项检查名在位）
if census @f MomentBridgeExportProbeFixture.swift 'makeLongContext' P @f MomentBridgeExportProbe.swift \
   'export-probe-long.pdf' P @f MomentBridgeExportProbePdf.swift 'pdf_long_made' P 'pdf_long_pages' P \
   'pdf_long_tail' P; then
  ok "PR234-8 探针长文档夹具（长夹具 + 第二制 + pdf_long 三项）"
else
  bad "PR234-8 探针长文档夹具缺件"
fi
echo "[234c] PDF 打印面页底色（fix_pdf_bgcanvas_20261204 改判，承 fix_pdf_longdoc_settle (a) 面：PR234-9 的 @media print 壳规则绘画盒止于内容高、0.9.113 装机再证伪——绘画者收敛为 .moment-export-page 包装层本体：底色由其 background 直画（--page-bg 保留为画源单点）、盒以画布全域定义（屏面 min-height:100vh、打印面 html/body 高度链 + min-height:100% 取页框高），色/图同构、与内容高解耦；壳规则删净零残留、合并文档不定义 --page-bg 不压平）"
# PR234-9 背景绘画域单点（包装层本体任绘画者 + 双面画布域在位 + 壳规则清零 + 变量单点）
if census @f MomentExportHtml.swift '--page-bg' P 'page-bg:' =1 @f MomentExportStyles.swift \
   '.moment-export-page{position:relative;container-type:inline-size;min-height:100vh;background:var(--page-bg)}' \
   P '.moment-export-page{min-height:100%}' P 'html,body{height:100%' P \
   'moment-export-shell{background:var(--page-bg)}' =0; then
  ok "PR234-9 背景绘画域单点（包装层绘画者 + 画布全域 + 壳规则清零）"
else
  bad "PR234-9 背景绘画域单点缺件"
fi
echo "[234d] PDF 文本层三缺二分对照（0.9.113 组版追加，承 fix_pdf_longdoc_settle §3.2：(b) 三缺八轴普查全轴证伪、定因未闭合——探针短夹具同文档同趟注入八对照控件（元素/规格/包裹/嵌套各变一轴），pdf_text_controls 首跑作量测跑回缺失集供二分判读，判读后锁期望集；本锁只守夹具构造面与检查在位，判读结论归装机桥验）"
# PR234-10 二分对照夹具（控件矩阵构造 + 注入单点 + pdf_text_controls 检查名在位）
if census @f MomentBridgeExportProbePdf.swift 'pdfControlTexts' P 'controlsMarkup' P 'injectingControls' P \
   'pdf_text_controls' P '对照甲' P '对照辛' P; then
  ok "PR234-10 二分对照夹具（八控件矩阵 + 注入单点 + 量测检查）"
else
  bad "PR234-10 二分对照夹具缺件"
fi
echo "[234f] PDF 探针可观测性（fix_pdf_probe_observability_20261204，0.9.113 装机 56/61 定因线：五红判别曾卡在读数不足——格式化器页数只入 Diag、底色只回众数、长文档尾部只有总数、OCR 整页单趟恒漏已办；改判探针单趟自带全判别读数：渲染回调回页数/拍数进 payload、页高入检查 detail、底色回前三桶、长文档补末块锚点分流截断 vs 单块丢失、OCR 整页+半页三趟并集；产品行为零改动）"
# PR234-12 探针可观测性升级（渲染回调 + 页高读数 + 底色前三桶 + 末块锚点 + OCR 并集）
if census @f MomentExportPdf.swift 'onRenderInfo' P @f MomentBridgeExportProbe.swift 'onRenderInfo' P \
   'renderInfoLong' P @f MomentBridgeExportProbePdf.swift 'pdf_long_end' P 'top3=' P 'ocrText' P; then
  ok "PR234-12 探针可观测性（页数/页高/前三桶/末块锚点/OCR 并集）"
else
  bad "PR234-12 探针可观测性缺件"
fi
echo "[234e] PDF 背景图全页覆盖（fix_pdf_bg_fullpage_20261204，0.9.113 真机实报：带自定义背景图的实篇导出、背景只盖上半页且右缘留平色窄边——定层：单篇 .export-bg 为 position:fixed，包含块是打印页框/布局视口（612×792 帧）而非文档内容盒，高度止于帧高、宽度被页框收窄；合并分段早已用 absolute+relative section 同病已免、单篇未跟上。改判：背景层构造双面统一——单篇加 .moment-export-page 定位包装层、.export-bg 基础规则改 absolute inset:0（包含块 = 内容盒、全幅全高由构造保证），section 侧重声明删净归基础单点；print 页底守卫选择器随结构改（:has(.export-bg)，PR234-9 同步改判）；探针补背景+高内容夹具第三制、页底/右缘像素采样断言覆盖 + 无图长夹具负对照；Diag 补 EXPORT bg 决策行与渲染行 bg/尺寸读数、探针 bgcover 判读行）"
# PR234-11 背景层全页覆盖构造（包装层定位上下文 + 背景层 absolute 单点 + fixed 形态清零 + section
# 重声明删净 + shell 叠序单点）
if census @f MomentExportStyles.swift \
   '.moment-export-page{position:relative;container-type:inline-size;min-height:100vh;background:var(--page-bg)}' \
   P '.export-bg{position:absolute;inset:0;z-index:0;overflow:hidden}' P 'export-bg{position:fixed' =0 \
   '.moment-export-shell{position:relative;z-index:1' P @f MomentExportHtml.swift \
   'moment-export-section .export-bg' =0 'moment-export-page' P; then
  ok "PR234-11 背景层全页覆盖构造（包装层 + absolute 单点 + fixed 清零）"
else
  bad "PR234-11 背景层全页覆盖构造缺件"
fi
# PR234-13 背景覆盖探针与记行（背景高夹具 +第三制 + 页底/右缘覆盖检查 + 负对照 + 决策/判读记行 +
# DiagCoverage 锚登记；原 bg 线自编 PR234-12 与定因线可观测性锁撞号，
if census @f MomentBridgeExportProbeFixture.swift 'makeBgTallContext' P @f MomentBridgeExportProbe.swift \
   'export-probe-bg.pdf' P @f MomentBridgeExportProbeBg.swift 'pdf_bgimg_made' P 'pdf_bgimg_cover_bottom' P \
   'pdf_bgimg_cover_right' P 'EXPORT pdf bgcover' P @f MomentBridgeExportProbePdf.swift \
   'pdf_bgimg_absent_control' P @f MomentExportContext.swift 'EXPORT bg fid=' P @f MomentExportPdf.swift \
   'hasBgLayer' P @f MomentDiagCoverage.swift '"EXPORT bg"' P; then
  ok "PR234-13 背景覆盖探针与记行（夹具 + 四检查 + 双记行 + 锚登记）"
else
  bad "PR234-13 背景覆盖探针与记行缺件"
fi
echo "[234g] 背景画布全域根治（fix_pdf_bgcanvas_20261204，用户 2026-12-04 三报 + 问题矩阵：PDF 三形态短篇只盖内容高、HTML 只有背景图止于内容尾——代码层定因 C1–C4：背景绘画盒恒等于内容盒、画布（页框/视口）无人任绘画者；根治收敛快照构造单点：包装层本体任绘画者 + 画布域双面定义（PR234-9 改判）、PdfMaker 纸面按格式化器页数收敛至单页、合并包装层仅打印面任尾部绘画者；探针补短篇四形态矩阵 + 合并尾部 + HTML 几何三面检测路，判读以真机实篇为准、静态绿不冒充）"
# PR234-14 背景矩阵检测路（短夹具四形态 +落位改判（2026-12-07 SZ216）：htmlBgFillChecks迁 Pixel 册，
# 相关腿改指该册。页底判读 + 合并判读 + HTML 几何量测 +记行锚登记）
if census @f MomentBridgeExportProbeFixture.swift 'bgShortVariants' P 'func makeBgShortContext(' P \
   'func makeBgTinyContext(' P @f MomentBridgeExportProbeBg.swift 'func pdfBgShortChecks(' P 'pdf_bgs_' P \
   'func pdfMergedBgChecks(' P 'EXPORT pdf bgshort' P @f MomentBridgeExportProbePixel.swift \
   'func htmlBgFillChecks(' P 'html_bgfill_image' P 'EXPORT html bgfill' P @f MomentBridgeExportProbe.swift \
   'export-probe-bgs-' P 'export-probe-merged.pdf' P @f MomentDiagCoverage.swift '"EXPORT pdf bgshort"' P \
   '"EXPORT html bgfill"' P; then
  ok "PR234-14 背景矩阵检测路（短篇四形态 + 合并尾部 + HTML 几何）"
else
  bad "PR234-14 背景矩阵检测路缺件"
fi
# PR234-15 纸面收敛与合并尾部绘画者（2026-12-09 超限分割改判：
# 收敛放大封顶上限；页数收敛有界迭代 + rawpages 记行 + 合并包装层打印面规则 +
# --merged-tail 单点）
if census @f MomentExportPdf.swift 'pageH = min(pageH \* CGFloat(n),' P 'rawpages=' P @f MomentExportHtml.swift \
   'moment-export-merged' P '--merged-tail' P '.moment-export-merged{' P; then
  ok "PR234-15 纸面收敛与合并尾部绘画者（收敛迭代 + merged-tail）"
else
  bad "PR234-15 纸面收敛与合并尾部绘画者缺件"
fi
echo "[234h] 导出背景覆盖补齐（fix_pdf_bgcanvas_20261204 覆盖普查，用户 2026-12-04 16:44 令：盲区当线补齐、不作降级判读借口——背景图未解析静默降级补记行、纯色形态上下文侧记行新立、DiagCoverage 导出条目锚集补 EXPORT ctx/bg missing/bgshort/html bgfill/mergedbg 五锚；文件清单 MomentExportContext.swift 原已在册、WIP 误加重复条目已于收官复核清零）"
# PR234-16 覆盖补齐记行（ctx 形态行 + bg missing 降级行 + 登记三件）
if census @f MomentExportContext.swift 'EXPORT ctx form=' P 'EXPORT bg missing' P @f \
   MomentDiagCoverage.swift '"MomentExportContext.swift"' P '"EXPORT ctx"' P '"EXPORT bg missing"' P; then
  ok "PR234-16 覆盖补齐记行（ctx 形态行 + missing 记行 + 清单登记）"
else
  bad "PR234-16 覆盖补齐记行缺件"
fi
# PR234-17 背景覆盖采样框改判与刺激自检（fix_pdf_bgimg_probe_caliber：页框分数取点改文档框取点——
# 底缘/右缘由渲染像素自扫定界；夹具图完好形态特征段 + 刺激自解码
if census @f MomentBridgeExportProbeBg.swift 'pdf_bgimg_stimulus' P 'docFrame' P 'bottomPoints' P \
   'frameMatch' P @f MomentBridgeExportProbe.swift 'renderInfoBg' P @f MomentBridgeExportProbeFixture.swift \
   'EQVR42u3SQQ0AAAgDsSnB' P; then
  ok "PR234-17 背景覆盖采样框改判（文档框取点 + 刺激自检 + 背景制读数）"
else
  bad "PR234-17 背景覆盖采样框改判缺件"
fi
# PR234-18 纸面框量测与 @page 边距清零（fix_pdf_side_white：@page margin:0 在位且 16mm 退役——绘画域
# = 纸面全框的定义点；paperFrame 背景色四边扫描 + 纸面检查接入 tall/短篇四形态 + 窄化负对照 stage
if census @f MomentExportStyles.swift '@page{size:auto;margin:0}' P 'margin:16mm' A @f \
   MomentBridgeExportProbeBg.swift 'func paperFrame(' P 'func pdfPaperFrameCheck(' P 'pdf_bgimg_paper_frame' \
   P 'func pdfPaperNarrowControlChecks(' P 'pdf_paper_narrow_control' P 'EXPORT pdf paperframe' P @f \
   MomentBridgeExportProbe.swift 'runPaperNarrowStage' P @f MomentDiagCoverage.swift \
   '"EXPORT pdf paperframe"' P; then
  ok "PR234-18 纸面框量测与 @page 边距清零（四边扫描 + 窄化负对照）"
else
  bad "PR234-18 纸面框量测与 @page 边距清零缺件"
fi

echo "[234d] 内容列几何收敛（fix_pdf_content_inset_20261204，用户 2026-12-04 升格全面统一收敛：@page margin 在 114 前一职二用——既是背景绘画盒的边距输入、又是内容总内缩的提供者之一；side_white 线只按背景环一职归零，0.9.115 装机实报内容列贴左缘（总内缩 61.35→16、列宽仍旧盒宽、右侧空带），且纸面框只守背景、内容几何无守而全绿出厂。收敛：每个几何量只留一个提供者——背景出血 = .moment-export-page 绘画域 + @page margin:0（PR234-18 守）；内容横向总内缩（打印面）= shell padding 单点 calc(16mm + 16px)，总量守恒 61.35；屏面内缩 = 同一 shell padding 的屏面值 16px；纵向 = 高度链 + 两面同值 24/40。双面守 = 纸面框（背景）+ 内容带量测（内容列），HTML/PDF 两出口、单栏/双栏同守）【2026-12-05 fix_export_fidelity_full 再改判：61.35 量尺经 117 装机被用户判退，总判据换编辑页宽比例（内缩 16/393、列宽 361/393）——提供者唯一性不变（shell padding-inline 4.0712% 两面同值、自绘 margin 同式），改判锁见 PR234-4/19/21/26/27】"
# PR234-19 内缩提供者收敛单点（打印面 calc在位 + @page margin:0 与之成对 + shell
# 规则全仓恰三处（屏面基规/窄屏面/打印面）且组装层零 shell 规则——平行提供者无共
# 改判（2026-12-31 exportTheme）：页边距档两条
# 属性门控 shell 规则（narrow/wide，基准认
# --export-margin-base）为声明面单点、默认档
# 不出属性零覆写，计数方程 +2 精确守恒。
if census @f MomentExportStyles.swift '@page{size:auto;margin:0}' P 'padding:0 4.0712% 40px' P \
   '.moment-export-shell{position:relative' =1 '@media print{' =1F \
   'data-export-theme-margin' P \
   @f MomentExportHtml.swift 'moment-export-shell{' =0 \
   && [ "$(cntF 'moment-export-shell{' MomentExportStyles.swift)" -eq $(( $(cntF '.moment-export-shell{position:relative' MomentExportStyles.swift) + $(cntF '@media print{' MomentExportStyles.swift) + 2 )) ]; then
  ok "PR234-19 内容内缩收敛单点（比例 padding + @page 0 成对 + shell 规则恰两处+主题边距两处）"
else
  bad "PR234-19 内容内缩收敛单点缺件"
fi
# PR234-20 内容列几何双面守覆盖（PDF 代码落位改判（2026-12-07 SZ216）：htmlGeoChecks 迁Pixel 册，
# 相关腿改指该册。带量测 + 单/双栏判读 + 加宽负对照 + HTML JS rect 量测三读 + geo stage 接线 +
# 夹具+ geoband 记行锚双登记）
if census @f MomentBridgeExportProbeBg.swift 'func codeBandFrame(' P 'func pdfGeoBandChecks(' P \
   'pdf_geo_band_columns' P 'func pdfGeoNarrowControlChecks(' P 'EXPORT pdf geoband' P @f \
   MomentBridgeExportProbePixel.swift 'func htmlGeoChecks(' P 'html_geo_band' P 'html_geo_columns' P \
   'html_geo_narrow_control' P 'ProbeGeoMeasurer' P @f MomentBridgeExportProbe.swift 'runGeoStage' P @f \
   MomentBridgeExportProbeFixture.swift 'makeGeoContext' P @f MomentDiagCoverage.swift \
   '"EXPORT pdf geoband"' P '"EXPORT html geoband"' P; then
  ok "PR234-20 内容几何双面守覆盖（带量测 + 双栏 + 负对照 + HTML 三读 + 锚登记）"
else
  bad "PR234-20 内容几何双面守覆盖缺件"
fi
# PR234-21 自绘边距规格绑定（fix_export_geo_converge2，用户 2026-12-04 裁两笔登记欠账不留置）：自绘
# margin 由平行值 45 改判收敛规格同账表达式 45.35 + 16——与打印面 calc
if census @f MomentExportPdfDraw.swift 'static let margin: CGFloat = pageW \* 16 / 393' P '45.35' =0 \
   'static let margin: CGFloat = 45$' =0 @f MomentExportStyles.swift 'padding:0 4.0712% 40px' P; then
  ok "PR234-21 自绘边距规格绑定（编辑页比例同式 + CSS 单点成对 + 旧字面清零）"
else
  bad "PR234-21 自绘边距规格绑定缺件"
fi
# PR234-22 自绘内容几何守覆盖（fix_export_geo_converge2：双面守扩展到自绘出口——几何带判读 +
# 无带负对照 + 对照夹具 + stage接线 + draw geoband 记行锚登记）
if census @f MomentBridgeExportProbePixel.swift 'func pdfDrawGeoBandChecks(' P 'pdf_draw_geo_band' P \
   'func pdfDrawGeoControlChecks(' P 'pdf_draw_geo_noband_control' P 'EXPORT pdf draw geoband' P \
   'final class DrawGeoStageRunner' P @f MomentBridgeExportProbeFixture.swift 'makeDrawGeoControlContext' P \
   @f MomentBridgeExportProbe.swift 'drawGeoRunner.run(' P @f MomentDiagCoverage.swift \
   '"EXPORT pdf draw geoband"' P; then
  ok "PR234-22 自绘内容几何守覆盖（带判读 + 无带对照 + 锚登记）"
else
  bad "PR234-22 自绘内容几何守覆盖缺件"
fi
# PR234-23 纸面框负对照夹具形态（fix_export_geo_converge2：对照有效性的构造点——
# body底色压白注入与包装层 80% 窄化成对在位 +定量带判据；原单窄包装层形态自始不成立
if census @f MomentBridgeExportProbe.swift 'body{background-color:' P '#ffffff !important}' P \
   'width:80%;margin-left:auto;' P @f MomentBridgeExportProbeBg.swift 'f.left >= 0.07' P 'f.right <= 0.93' P; then
  ok "PR234-23 纸面框负对照夹具形态（压白 + 窄化成对 + 定量带）"
else
  bad "PR234-23 纸面框负对照夹具形态缺件"
fi
# PR234-24 待办行几何守覆盖（fix_export_todo_inset_20261204：用户 116 装机实报面补检测路——
# 待办行量测器 + 期望推导 + 双面判读 +双面负对照 + 无待办夹具 + HTML 直读判读 +
if census @f MomentBridgeExportProbePixel.swift 'func todoRowFrame(' P 'func todoGeoExpect(' P \
   'func pdfTodoGeoChecks(' P 'pdf_draw_todo_geo' P 'DrawGeoStageRunner' P @f \
   MomentBridgeExportProbeBg.swift 'func pdfTodoGeoControlChecks(' P 'pdf_todo_geo_control' P \
   'func htmlTodoGeoChecks(' P @f MomentBridgeExportProbe.swift 'html_todo_geo' P @f \
   MomentBridgeExportProbeFixture.swift 'makeGeoNoTodoContext' P @f MomentDiagCoverage.swift \
   '"EXPORT pdf todogeo"' P '"EXPORT html todogeo"' P '"EXPORT pdf draw todogeo"' P; then
  ok "PR234-24 待办行几何守覆盖（量测 + 双面判读 + 双面负对照 + HTML 直读 + 锚登记）"
else
  bad "PR234-24 待办行几何守覆盖缺件"
fi
# PR234-25 窄对照期望改判锁（fix_export_todo_inset_20261204，R51 血统见 Bg 判读头注）：
# 打印面窄对照判据 = 双侧定量带 [0.170,0.225]、旧单侧 ≥0.20 字面在 Bg 册清零
if census @f MomentBridgeExportProbeBg.swift 'f.left >= 0.170' P 'f.left <= 0.225' P 'seen = f.left >= 0.20' \
   =0; then
  ok "PR234-25 窄对照期望改判（双侧定量带 + 旧字面清零）"
else
  bad "PR234-25 窄对照期望改判缺件"
fi
# PR234-26 待办规格收敛锁（fix_export_todo_inset_20261204：两导出面待办度量收敛编辑页单点的构造点——
# CSS 槽 44/圆 ::before/--todo-d 派生/居中/删除线 + 自绘文 +62/
if census @f MomentExportStyles.swift '--todo-d' P '.note-todo{display:flex;gap:2.7701%;align-items:center' \
   P 'todo-checkbox::before' P 'width:12.1884%;aspect-ratio:1/1' P 'text-decoration:line-through' P \
   'width:44px;height:44px' =0 'width:20px;height:20px' =0 @f MomentExportPdfDrawMedia.swift 'todoD' P \
   'parseVW' P @f MomentExportPdfDrawBlocks.swift 'colX + 62 \* k' P 'colW - 70 \* k' P 'colX + 30' =0; then
  ok "PR234-26 待办规格收敛（双面比例同式 + --todo-d cqw 单点 + 旧字面清零）"
else
  bad "PR234-26 待办规格收敛缺件"
fi
# PR234-27 编辑页比例制总锁（fix_export_fidelity_full_20261205 新增，R51）：本批机制 =
# 导出横向几何单点比例化——判据构造点成套在位（页眉 calc 栈 + chrome 比
if census @f MomentExportStyles.swift '(85 + pillH) / 393' P 'width:11.7048%;aspect-ratio:1/1' P \
   'width:26.7658%;aspect-ratio:1/1' P 'padding:24px 16px 40px' =0 @f MomentExportPdfDraw.swift \
   'var scaleK: CGFloat' P @f MomentExportPdfDrawMedia.swift '85 \* (PdfDrawEngine.pageW' P @f \
   MomentBridgeExportProbePixel.swift '78 / 393' P 'let base = draw' =0 'bandLeft \* (base' =0; then
  ok "PR234-27 编辑页比例制总锁（双面比例构造 + 期望编辑页推导 + 旧量尺清零）"
else
  bad "PR234-27 编辑页比例制总锁缺件"
fi
# PR234-28 打印面量尺与待办绘画序锁（fix_export_print_scale_20261205
# +fix_export_todo_check_20261205，R51 新立）：机制两件——① 横向量尺 vw→cqw：
if census @f MomentExportStyles.swift 'container-type:inline-size' P '%.4fcqw' P 'grid-area:1/1' P \
   '.todo-check{grid-area:1/1;position:relative}' P '[0-9]vw' =0 'position:absolute;left:50%;top:50%' =0 @f \
   MomentExportHtml.swift 'container-type:inline-size' P @f MomentExportBlocks.swift 'todo-check' P @f \
   MomentBridgeExportProbePixel.swift 'pdf_todo_checked_glyph' P 'pdf_todo_unchecked_hollow' P \
   'todoRowDiameter' P @f MomentBridgeExportProbeHeader.swift 'pdf_header_back_left' P 'pdf_header_btn_diam' P @f \
   MomentBridgeExportProbe.swift 'pdfTodoPixelChecks' P; then
  ok "PR234-28 打印面 cqw 量尺 + 待办绘画序 + 像素/页眉/圆径判读落位"
else
  bad "PR234-28 打印面量尺/绘画序锁缺件"
fi
# CS1-4 待办行分组期望行高派生锁（线 CS-①，pdf_todo_* 假红根治）：
# 分组单点 todoRowGroups（桥接 0.35H + 谷底拆分）+ 合成自检负对照
# 在位，旧固定 3px 拆组式清零（负对照：gap > 3 不得残留）。
if census @f MomentBridgeExportProbeBand.swift 'func todoRowGroups(' P \
   'todoGroupingSelfCheck' P 'func bandRegion(' P 'bandRegionSelfCheck' P \
   @f MomentBridgeExportProbePixel.swift 'pdf_todo_grouping_selfcheck' P \
   'pdf_todo_band_selfcheck' P 'gap > 3' =0; then
  ok "CS1-4 待办行分组行高派生 + 自检负对照在位、旧 3px 式清零；带区选段单点与自检在位（CS-①b，SZ216 拆分随迁 Band 册）"
else
  bad "CS1-4 待办行分组锁缺件"
fi

echo "[237] PDF 自绘渲染阶段一（plan_pdf_selfdraw_20261204，用户 2026-12-04 裁 D1=B：CoreText 直绘 CGPDFContext 一并收齐 T1 真分页/T2 背景跨页一致/T3 文本层全量可抽——打印格式化器的特征化缺失集（figcaption 全形态/标题@28/blockquote 非裸形态）在打印面内无根治点、自绘为整链替换非补丁；阶段一 = 平行小样路径（生产 PdfMaker 不动）+ 切片夹具 + T3 普查口径探针，过关停报确认后才进阶段二换核；设计与映射全文见 docs/reports/plan_pdf_selfdraw_20261204.md）"
# SD237-1 渲染器落位与零 WebKit 耦合（自绘与打印面分立：禁 import WebKit、帧绘制经CTFramesetter
# 单点、纸面常量在位）。
if census @f MomentExportPdfDraw.swift 'final class PdfDrawMaker' P 'final class PdfDrawFlow' P \
   'UIGraphicsBeginPDFContextToData' P 'import WebKit' =0 @f MomentExportPdfDrawFlow.swift \
   'CTFramesetterCreateFrame' P @f MomentExportPdfDrawBlocks.swift 'import WebKit' =0; then
  ok "SD237-1 自绘渲染器落位（Maker/Flow + CoreText 帧绘制 + 零 WebKit）"
else
  bad "SD237-1 自绘渲染器落位缺件"
fi
# SD237-2 主题单源与归因复用（色/半径经令牌、计算标量经 ExportTheme.vars、runs 归因经编辑面 Marks
# 单点——禁自绘侧另抄规格）。
if census @f MomentExportPdfDrawMedia.swift 'ExportTheme.vars' P @f MomentExportPdfDrawBlocks.swift \
   'Marks.attributed' P 'Marks.withRhythm' P 'Marks.baseFont' P; then
  ok "SD237-2 自绘主题单源（vars 解析 + Marks 归因复用）"
else
  bad "SD237-2 自绘主题单源缺件"
fi
# SD237-3 Diag 记行与覆盖登记（成功/失败两行 + DiagCoverage 锚与决策键双登记）。
if census @f MomentExportPdfDraw.swift 'EXPORT pdf draw' P 'PDF draw failed' P @f MomentDiagCoverage.swift \
   '"EXPORT pdf draw"' P '"PDF draw failed"' P 'MomentExportPdfDraw.swift' P \
   'MomentExportPdfDrawBlocks.swift' P; then
  ok "SD237-3 自绘 Diag 记行与覆盖登记"
else
  bad "SD237-3 自绘 Diag 记行与覆盖登记缺件"
fi
# SD237-4 探针小样接线（切片夹具 + 普查期望集单点 + 六检查 + 第四制串行接线）。
if census @f MomentBridgeExportProbeFixture.swift 'makeDrawSliceContext' P 'drawCensusFragments' P @f \
   MomentBridgeExportProbePdf.swift 'drawCensusFragments' P 'pdf_draw_census' P 'pdf_draw_bg_lastpage' P @f \
   MomentBridgeExportProbe.swift 'PdfDrawMaker' P 'export-probe-draw.pdf' P; then
  ok "SD237-4 自绘探针小样接线（夹具 + 普查 + 六检查 + 第四制）"
else
  bad "SD237-4 自绘探针小样接线缺件"
fi
# SD237-5 渲染线程与产物守门（fix_pdf_draw_probe_chain：Maker 恒主线程 + 引擎 CGPDF页数对账守门、
# invalid-output 失败行落点；负对照 = 文件内 DispatchQueue.global 零命判据沿革（2026-12-07）：
# 失败行自固定串改为DispatchQueue.global 负对照。
if python3 - <<'PYEOF'
import sys
src = open("MomentExportPdfDraw.swift", encoding="utf-8").read()
need = ["DispatchQueue.main.async", "CGPDFDocument",
        "numberOfPages", "PDF draw failed: \\(reason)",
        '"invalid-output"']
miss = [n for n in need if n not in src]
if "DispatchQueue.global" in src:
    miss.append("DispatchQueue.global")
if miss:
    print("  SD237-5 miss: " + ", ".join(miss))
    sys.exit(1)
PYEOF
then
  ok "SD237-5 自绘主线程渲染与产物守门（定因落锁）"
else
  bad "SD237-5 自绘主线程渲染与产物守门缺件"
fi
# SD237-6 检查层失败分段与普查记行（六项no-pdf 旧形三态塌一 + 普查行 guard 后失落——detail
# 分段带字节、失败分支普查行同落，断点 Diag 单面可读）。
if census @f MomentBridgeExportProbePdf.swift 'no-pdf:' P 'censusMissing=na' P 'stage=' P; then
  ok "SD237-6 自绘检查失败分段与普查记行"
else
  bad "SD237-6 自绘检查失败分段与普查记行缺件"
fi
# SD237-7 字节成形序（fix_pdf_draw_invalid_bytes 装机定因：renderAll 旧形 defer End +return buf as
# Data——返回值先于 defer 物化，NSMutableData→Data 快照取到 End 前未先于取数；负对照 = defer End
# 形态零命中）。
sd7body=$(awk '/func renderAll\(\)/{f=1} f{print} f&&/^    }$/{exit}' MomentExportPdfDraw.swift)
sd7end=$(printf '%s\n' "$sd7body" | grep -n 'UIGraphicsEndPDFContext()' | head -1 | cut -d: -f1)
sd7ret=$(printf '%s\n' "$sd7body" | grep -n 'return buf as Data' | head -1 | cut -d: -f1)
if census @f MomentExportPdfDraw.swift 'defer { UIGraphicsEndPDFContext() }' =0 && [ -n "$sd7end" ] \
   && [ -n "$sd7ret" ] && [ "$sd7end" -lt "$sd7ret" ]; then
  ok "SD237-7 自绘字节成形序（End 先于取数 + defer 形态零命中）"
else
  bad "SD237-7 自绘字节成形序缺件"
fi

echo "[235] 诊断存储残留治理（audit_diag_web_remnants_20261204，用户 2026-12-04 实问「为什么原来旧版 Web 的诊断还残留」；普查定性：DiagLog 存量自 0.8.0 落地起无格式版本标、loadIfNeeded 无条件解码全部存量，历代已退役记行只能以存储形态留在 60 份归档里被现行诊断页原样展示——残留正体是原生旧版本条目（全仓历史关键词普查证明原生发射面从未有 Web 存储时代记行：双写/IDB/dualwatch/serviceWorker 零命中）；治理四件：① DiagLog 存储格式版本门（v2 标记，无标/异标一次性清存量 + 审计行入新账首行、Diag 账面可审计）；② 启动哨兵旧 UserDefaults 三键一次性收口（0.9.45 迁文件后写方退役，load 两路读毕必删、迁移自灭）；③ ErrBadge loc 死字段删除（Web 形态、原生恒空、K22-9 同笔改判）；④ 备份旧键 backupOps 孤儿清理（0.6.x 字符串数组键、V2 取代后读方退役，唯一读口在位即删）。ErrBadge 本体为内存态、重启即清（用户 2026-11-26 裁定设计，非残留）；本组归静态段（纯源码扫描））"
# DG235-1 格式门落位（版本常量 + 标记文件 +清理函数 + 调用点在 loadIfNeeded 内且先于存量首读 +
# 清理删两文件）
DG235_CALL=$(grep -n '^        purgeLegacyStoreIfNeeded()$' MomentDiag.swift | head -1 | cut -d: -f1)
DG235_STORED=$(grep -n 'let stored: \[DiagEntry\] = read(todayPath)' MomentDiag.swift | head -1 | cut -d: -f1)
if census @f MomentDiag.swift 'static let storeFormatVersion = 2' P 'store-format.txt' P \
   'private func purgeLegacyStoreIfNeeded()' P 'removeItem(atPath: todayPath)' P \
   'removeItem(atPath: archivePath)' P && [ -n "$DG235_CALL" ] && [ -n "$DG235_STORED" ] \
   && [ "$DG235_CALL" -lt "$DG235_STORED" ]; then
  ok "DG235-1 Diag 存储格式门（v2 标记 + 解码前验标 + 清两文件）"
else
  bad "DG235-1 Diag 存储格式门缺件或调用序漂移（call=$DG235_CALL stored=$DG235_STORED）"
fi
# DG235-2 审计落账 + 覆盖登记（审计行模板在DiagLog 本体、计数暂存面在位、新锚入DiagCoverage diag
# 条目）
if census @f MomentDiag.swift 'DIAG store legacy purge today=' P 'legacyPurgeAudit' P @f \
   MomentDiagCoverage.swift '"DIAG store legacy purge"' P; then
  ok "DG235-2 清理审计行 + DiagCoverage 新锚登记"
else
  bad "DG235-2 清理审计行或覆盖登记缺失"
fi
# DG235-3 哨兵旧键收口（删除点在位 + 旧键字面量只许存于 Launch 本体与 Lang 存量判据名列表两文件 +
# 全仓无写方）
if census @f MomentLaunch.swift 'removeLegacyDefaults' P 'removeObject(forKey: k)' P \
   && [ "$(grep -l '"launchInProgress"' *.swift | sort | tr '\n' ' ')" = "MomentLang.swift MomentLaunch.swift " ] \
   && [ "$(grep -cE 'set\([^)]*forKey: "(launchInProgress|launchStep|launchCrashStreak)"' *.swift | grep -v ':0' | wc -l | tr -d ' ')" = 0 ]; then
  ok "DG235-3 哨兵旧 UserDefaults 三键收口（删点在位 + 无写方 + 字面量两文件）"
else
  bad "DG235-3 哨兵旧键收口漂移"
fi
# DG235-4 负对照：ErrBadge loc 死字段零残留（字段/构造实参/面板读点三形态全清；回潮任一即红）
if census @f MomentDiag.swift 'var loc: String' =0 'loc: \"\"' =0 'e\.loc' =0; then
  ok "DG235-4 ErrBadge loc 死字段零残留（负对照）"
else
  bad "DG235-4 ErrBadge loc 死字段回潮"
fi
# DG235-5 备份旧键孤儿清理（0.6.x 的"backupOps" 字符串数组键，V2 取代后读方退役）：删点在唯一读口
# loadOps、旧键字面量只许存于 MomentLibraryBackup.swift 一
if census @f MomentLibraryBackup.swift 'removeObject(forKey: "backupOps")' P \
   && [ "$(grep -l '"backupOps"' *.swift | tr '\n' ' ')" = "MomentLibraryBackup.swift " ] \
   && [ "$(grep -c 'stringArray(forKey: "backupOps")' *.swift | grep -v ':0' | wc -l | tr -d ' ')" = 0 ]; then
  ok "DG235-5 备份旧键 backupOps 孤儿清理（删点单点 + 旧读形态零残留）"
else
  bad "DG235-5 备份旧键孤儿清理漂移"
fi

echo "[262] 长按触发触感对齐（tune_longpress_feel_20261203：离散长按触发点确认反馈——多选进入 .medium + 记行、头像长按进入 .light；与编辑器拾起/落位既有触感同生成器同族；负对照：撤任一触发点的 impactOccurred 对应子项即红；体感终判归真机、本锁只守调用接线与记行）"
# LP220-1..3 单点 python 对账。
LP220OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
multi = rd("MomentHomeMultiSelect.swift") + rd("MomentHomeMultiSelectActions.swift")
header = rd("MomentEditorHeader.swift")
drag = rd("MomentEditorBlockRowDrag.swift")
lift = rd("MomentDragLift.swift")
cover = rd("MomentDiagCoverage.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# LP220-1 多选进入：.medium 触感在 enterFromRow
# 体内、enter 记行之后（触发点同体），且有专属
# haptic 记行与 UIKit 导入。
seg = multi.split("func enterFromRow")[1].split("func ")[0] \
    if "func enterFromRow" in multi else ""
need("LP220-1 multi-haptic",
     "UIImpactFeedbackGenerator(style: .medium)" in seg
     and "impactOccurred()" in seg
     and "APP multi haptic impact medium" in seg
     and seg.index("APP multi enter")
         < seg.index("APP multi haptic impact medium"))
need("LP220-1 multi-uikit", "import UIKit" in multi)
# LP220-2 头像长按进入：.light 触感在投递单点内、
# 先于 enterAvatarEdit 调用。
seg2 = header.split("func avatarLongPressFired()")[1].split("}")[0] \
    if "func avatarLongPressFired()" in header else ""
need("LP220-2 avatar-haptic",
     "UIImpactFeedbackGenerator(style: .light)" in seg2
     and "impactOccurred()" in seg2
     and seg2.index("impactOccurred()")
         < seg2.index("enterAvatarEdit()"))
# LP220-3 同族守恒 + 覆盖登记：编辑器拾起/落位
# 触感仍在（.medium 拾起/.light 落位）、新记行
# 入 DiagCoverage 锚与 decision。
# 改判（第五合流，任务34）：触感生成器收敛 DragLift.Haptics 令牌单点
# （MomentDragLift.swift：pickup .medium/drop·cancel .light），行侧改消费腿
# Haptics.pickup/drop；同族同档判据不变。
need("LP220-3 drag-haptics-kept",
     "DragLift.Haptics.pickup()" in drag
     and "DragLift.Haptics.drop()" in drag
     and "UIImpactFeedbackGenerator(" in lift
     and "style: .medium" in lift
     and "style: .light" in lift)
need("LP220-3 coverage",
     '"APP multi haptic"' in cover)
if problems:
    print("LP220 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("LP220 OK")
PYEOF
)
if [ "$LP220OUT" = "LP220 OK" ]; then
  ok "LP220-1..3 长按触发触感（多选 .medium+记行 / 头像 .light / 拾起落位同族守恒 + 覆盖登记）"
else
  bad "LP220 长按触感漂移：$LP220OUT"
fi

echo "[222] 折叠计数缩写格式化（fix_expand_count_format_20261203，用户 2026-12-03 定案：缩写恒 1 位小数、整数部分 ≤3 位、再大跳档；单位按语言自动；Phase 3 A3 改判：规则单源迁 core fmt::compact_for，iOS ExpandCountCore 纯核心与 Web countfmt.rs 双退役，原生经 FFI compactFor + ExpandCount 门面消费，Grid 两消费点全走它；边界集表驱动随迁 core 单测 compact_*（cargo test 守），本组改静态接线锁入静态段；Web 同规 verify_rustweb §65）"
# CF222-1 单点与消费接线 python 对账（core 定义 +
# 门面 FFI 接线 + 旧纯核心零残留负对照）。
CF222OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
rows = rd("MomentHomeRows.swift")
grid = rd("MomentHomeGrid.swift")
corefmt = rd("../../../crates/core/src/fmt.rs")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("CF222-1 core-defined",
     corefmt.count("pub fn compact_for") == 1
     and "compact_negative_shape_sweep" in corefmt
     and '"12.3万"' in corefmt and '"123.5k"' in corefmt)
need("CF222-1 no-local-core",
     "ExpandCountCore" not in rows
     and "PURE-CORE" not in rows
     and "ExpandCountCore" not in grid)
need("CF222-1 facade",
     "enum ExpandCount" in grid
     and "compactFor(" in grid
     and "LangStore.shared.code" in grid)
need("CF222-1 rows-pure",
     "LangStore" not in rows)
# 2026-12-22 网格不折叠改判：方卡折叠钮退役，消费点只余列表提示一处。
need("CF222-1 consume-count",
     grid.count('Lang.tf("list.expand_n"') == 1)
need("CF222-1 consume-routed",
     grid.count("ExpandCount.format(total)") == 0
     and grid.count("ExpandCount.format(hint.0)") == 1)
need("CF222-1 no-raw-interp",
     '"\\(total)"' not in grid
     and '"\\(hint.0)"' not in grid)
# Phase 4 合流注：fmt 已由 Phase 3 先行单源，本批
# 重复实现销账，CF222 以 Phase 3 锁面为准。
if problems:
    print("CF222 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("CF222 OK")
PYEOF
)
if [ "$CF222OUT" = "CF222 OK" ]; then
  ok "CF222-1 折叠计数 core 单源（定义恰一 + 边界表锚 + 门面 FFI 接线 + 列表消费点走格式化 + 旧纯核心零残留）"
else
  bad "CF222-1 折叠计数接线漂移：$CF222OUT"
fi
# CF222-2 合流销账（Phase 3 A3）：ExpandCountCore 已退役、折叠计数单源迁
# core fmt::compact_for，五语边界集由 core cargo 单测守（fmt.rs 6 测），
# 本段抽段真跑随退役删除，不留孤儿锁。
echo "[225] 卡面截断口径对齐（align_card_face_text_image，2026-12-04 用户令：文本卡与图片卡标题/胶囊截断以图片卡为单源对齐；判据 docs/reports/align_card_face_text_image_20261204.md；Web 同规在 verify_rustweb §67 + probe_card_face_align 同内容双卡对照探针）"
# AF225-1 改判注（fix_card_align_native_runtime_20261204，同日运行时复核）：0.9.110 装机实测证明
# AF225 的上限口径虽已统一、分配机制（maxWidth软帧 + Spacer 协商）使实渲染恒未达上限且随内容
AF225OUT=$(python3 - <<'PYEOF'
import glob, re, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
grid = rd("MomentHomeGrid.swift")
rows = rd("MomentHomeRows.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("AF225-1 chipcap-in-core",
     rows.count("let chipCap = w * 0.25 - 2") == 1)
# 改判（2026-12-27 B族清账）：titleRow 加 showLockBadge 参数（图文行卡
# 遮蔽态单锁），签名/字号判据认参数表首参，两卡字号统一判据不变。
need("AF225-1 sig-nobranch",
     re.search(r"titleRow\(size: CGFloat[,)]",  # 272批G：titleRow 随 HomeMemoCard 抽出认 memo 属性
               grid) is not None
     and "isImage: Bool = false) -> some View" not in grid)
need("AF225-1 consume-count",
     grid.count("titleRow(size:") - grid.count("func titleRow(size:") == 2)  # 272批G：定义行同含字面，消费计数扣定义
need("AF225-1 fontsize-unified",
     len(re.findall(r"titleRow\(size: 15[,)]", grid)) == 2
     and grid.count("titleRow(size: 16") == 0)
residue = []
for p in glob.glob("*.swift"):
    t = rd(p)
    code = "\n".join(l for l in t.split("\n")
                     if not l.strip().startswith("//"))
    if "mainW * 0.6" in code or "let titleCap =" in code \
            or ".frame(maxWidth: chipCap)" in code:
        residue.append(p)
need("AF225-1 no-legacy-residue", not residue)
if problems:
    print("AF225 FAIL: " + "; ".join(problems)
          + ("; residue=" + ",".join(residue) if residue else ""))
    sys.exit(1)
print("AF225 OK")
PYEOF
)
if [ "$AF225OUT" = "AF225 OK" ]; then
  ok "AF225-1 卡面对齐口径迁核（chipCap 同式入布局核心 + 字号两调用点统一 15 + titleCap 软帧旧形态全 app 零残留）"
else
  bad "AF225-1 卡面对齐接线漂移：$AF225OUT"
fi

echo "[229] 场景行查找折叠口径（fix_scenario_row_lookup_20261204：0.9.109 装机桥验 multiselect_export 两跑同点红——夹具落折叠子列被折去位、行不入呈现行集、注册表无其条目，场景按「行必在册」旧口径直调 surfaceInvoke 即 missing；多选功能本体无回退（真机手用正常）。根治三件：① 展开/收起收口 expandSublist/collapseSublist 单点（列表提示/网格钮/桥面三路同体、Diag 同行），expandedKeys 裸写清零；② syncRowRegistry 对账扩面——折叠子列挂 home.sublist 面（expand 动作 + hiddenIds/expanded 回读、与行面同对账点同生灭），对账签名扩折叠集分量（隐藏集变即触发对账）；③ 场景行查找改 surfaceInvokeRow(s) 折叠感知口径（不在册且属折叠子列 → 经 home.sublist 展开 → 轮询入册再调；不属任何折叠子列如实失败 + SCENARIO rowlookup error 行，禁硬编码跳过）。同族普查：SI 搜索景走索引直读、拖拽景走块序/Diag、perf 景走 Diag 行等待——均不经行注册表，无同盲区（报告列账）。新面/新行已登记 DiagCoverage（home surfaces/readout/decision + bridge anchor）"
# SR229-1..4 机制对账（python 单点核查 + 负对照）。
SR229OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
rows = rd("MomentHomeListRows.swift") + rd("MomentHomeMultiSelect.swift") + rd("MomentHomeMultiSelectActions.swift")
grid = rd("MomentHomeGrid.swift")
home = rd("MomentHome.swift")
clean = rd("MomentBridgeScenariosCleanup.swift")
write = rd("MomentBridgeScenariosWrite.swift")
wdel = rd("MomentBridgeScenariosWriteDelete.swift")
cov = rd("MomentDiagCoverage.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# SR229-1 展开/收起单点：定义恰一 + 记行在定义内 +
# 四消费面全走单点 + 裸写清零（负对照）。
need("SR229-1 expand-single",
     rows.count("func expandSublist(key: String)") == 1
     and rows.count("func collapseSublist(key: String)") == 1
     and rows.count("APP row expand tap") == 1
     and rows.count("APP row collapse tap") == 1)
need("SR229-1 no-raw-writes",
     "expandedKeys.insert" not in grid
     and "expandedKeys.remove" not in grid
     and rows.count("expandedKeys.insert") == 1
     and rows.count("expandedKeys.remove") == 1)
# 2026-12-22 网格不折叠改判：网格钮消费面退役，只余列表提示+桥面。
need("SR229-1 routed",
     rows.count("expandSublist(key: key)") == 2
     and rows.count("collapseSublist(key: key)") == 1
     and grid.count("expandSublist(key: key)") == 0
     and grid.count("collapseSublist(key: key)") == 0)
# SR229-2 子列面与对账扩面：条目构造单点 + 同点对账
# （集外注销/离场全清）+ 签名覆盖折叠集 + 折叠派生
# 只走 HomeRows.fold 单点（负对照：无第二份 >2 规则）。
need("SR229-2 sublist-entry",
     rows.count('id: "home.sublist"') == 1
     and "func makeSublistEntry" in rows
     and '"hiddenIds"' in rows
     and '"expanded"' in rows)
need("SR229-2 reconcile",
     "sublistOwners" in home
     and rows.count("unregisterSublist") >= 3
     and "let foldedNow = foldedSublists" in rows)
need("SR229-2 signature-and-fold",
     rows.count("foldedSublists") >= 3
     and rows.count("HomeRows.fold(") == 1
     and "guard !nav.homeWide else { return [] }" in rows
     and "total > 2" not in rows)
# SR229-3 场景折叠感知口径：helper 定义 + 决策记行
# 齐 + 两景全部行调用改走 helper（负对照：Write/
# WriteDelete 内 surfaceInvoke 直调 home.row 零残留）
# + 失败路 done(false) 在位（不假成功）。
def direct_row_invokes(src):
    n = 0
    i = 0
    while True:
        i = src.find("surfaceInvoke(", i)
        if i < 0:
            return n
        if '"home.row"' in src[i:i + 80]:
            n += 1
        i += 1
need("SR229-3 helper",
     clean.count("func surfaceInvokeRow(") == 1
     and clean.count("func surfaceInvokeRows(") == 1
     and "SCENARIO rowlookup expand" in clean
     and "SCENARIO rowlookup missing" in clean
     and "SCENARIO rowlookup timeout" in clean
     and clean.count("done(false)") >= 2)
need("SR229-3 migrated",
     write.count("surfaceInvokeRows(") == 1
     and wdel.count("surfaceInvokeRows(") == 2
     and direct_row_invokes(write) == 0
     and direct_row_invokes(wdel) == 0)
# SR229-4 诊断普查登记：新面/新回读键/新锚双向在册。
need("SR229-4 coverage",
     '"home.sublist"' in cov
     and "home.sublist#hiddenIds" in cov
     and "home.sublist#expanded" in cov
     and '"SCENARIO rowlookup"' in cov
     and '"APP row expand tap"' in cov)
if problems:
    print("SR229 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SR229 OK")
PYEOF
)
if [ "$SR229OUT" = "SR229 OK" ]; then
  ok "SR229-1..4 场景行查找折叠口径（展开单点四路同体 + home.sublist面对账扩面 + 签名覆盖折叠集 + 场景 helper 折叠感知 + 普查登记，负对照齐）"
else
  bad "SR229 场景行查找折叠口径漂移：$SR229OUT"
fi

echo "[223] 选中高亮形状同心锁（fix_square_highlight_corners_20261204，用户 2026-12-04 真机实报：多选已选卡背后浅蓝矩形四角直角突出于胶囊卡圆角之外；定因 = 两行尾修饰器以裸 Color 作 background——裸色层挂卡面之外、不吃卡自身 clipShape，帧同框而角必直；根治 = 高亮收 SelectionTint 形状单点（宿主同半径圆角形填充），半径随宿主面令牌（行卡 cardL / 方卡 grid、与各面 glassCard 同值）；负对照：旧裸色形态回潮 / 半径与宿主面脱钩 / 未选中落层——对应子项即红；几何终判（逐角像素）归组版装机桥验，本组锁机制形态）"
# SH223-1..4 单点 python 对账。
SH223OUT=$(python3 - <<'PYEOF'
import glob, re, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
tokens = (rd("MomentTokens.swift") + rd("MomentGlass.swift"))
multi = rd("MomentHomeMultiSelect.swift")
grid = rd("MomentHomeGrid.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# SH223-1 形状单点本体：圆角形填充 + 色值单源
# + 未选中不落层（if selected 守卫在填充之前）。
seg = tokens.split("struct SelectionTint")[1] \
    .split("struct ContentCard")[0] \
    if "struct SelectionTint" in tokens else ""
need("SH223-1 body", "RoundedRectangle(cornerRadius: radius)" in seg
     and ".fill(T.accent.opacity(0.08))" in seg
     and "if selected" in seg
     and seg.index("if selected")
         < seg.index("RoundedRectangle(cornerRadius: radius)"))
need("SH223-1 facade", "func selectionTint(_ selected: Bool" in tokens
     and "modifier(SelectionTint(selected: selected," in tokens)
# SH223-2 两调用点：列表行尾 cardL、网格卡尾
# grid，各经单点门面、无第二实现。
ltail = multi.split("struct MultiListRowTail")[1] \
    .split("struct MultiGridCardTail")[0] \
    if "struct MultiListRowTail" in multi else ""
gtail = rd("MomentHomeGridSwipe.swift")
# 改判血统（2026-12-31 noteCardLayout）：高亮半径
# 改认样式令牌 rowRadius/squareRadius（缺省
# cardL/grid），与宿主卡面同令牌同值。
need("SH223-2 list", ".selectionTint(" in ltail
     and ".rowRadius" in ltail)
need("SH223-2 grid", ".selectionTint(" in gtail
     and ".squareRadius" in gtail)
# SH223-3 半径同值对账：宿主面本体半径与高亮
# 半径同令牌（行卡 glassCard 默认 cardL、方卡
# glassCard(radius: noteStyle.squareRadius)）。
need("SH223-3 face-list",
     "var radius: CGFloat = Radius.cardL" in tokens)
need("SH223-3 face-grid",
     ".glassCard(radius: noteStyle.squareRadius)"
     in grid)
# SH223-4 负对照：旧裸 Color 选中底全仓零残
# 留——色值字面全仓恰一处（单点本体）、多选
# 文件内无三元裸色 background 形态。
# 改判（2026-12-27 锁定批）：accent 8% 另有
# 登记面——锁定封面占位浅染（NoteLockCover-
# Face 方案 A），与选中高亮不同面；字面恰一
# 认选中面全集（NoteLock 外恰一 + NoteLock
# 内恰一逐名），选中裸色回潮仍红。
hits = 0
for p in glob.glob("*.swift"):
    if p not in ("MomentNoteLock.swift", "MomentNoteLockFace.swift"):
        hits += rd(p).count("T.accent.opacity(0.08)")
need("SH223-4 literal-once", hits == 1
     and (rd("MomentNoteLock.swift") + rd("MomentNoteLockFace.swift")).count(
         "T.accent.opacity(0.08)") == 1)
need("SH223-4 no-bare-ternary",
     re.search(r"selection\.contains\(memo\.id\)\s*"
               r"\?\s*T\.accent", multi) is None)
if problems:
    print("SH223 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SH223 OK")
PYEOF
)
if [ "$SH223OUT" = "SH223 OK" ]; then
  ok "SH223-1..4 选中高亮形状同心（单点圆角形填充 / 两调用点半径随宿主令牌 / 旧裸色零残留 + 未选中不落层）"
else
  bad "SH223 选中高亮形状漂移：$SH223OUT"
fi


echo "[224] 斜杠标签恢复（restore_hashtag_20261204，用户 2026-12-04 裁定：原版 2026-11-17 v2.2.7 删除的 7 项斜杠命令只恢复 hashtag 一项，其余 6 项不动；原版定义 inline_hashtag ['#','']——选区加 # 前缀、无选区 #+种子文，产出纯文本 #标签，与首页标签扫描派生胶囊同口径、不造第二格式；落位 = highlight 之后、codeBlock 之前（原版邻位）；计数基线 I4 改判 24 → 25 同批；搜索值映射经 storage/FFI 实测现行已覆盖（带 # 只命中带标签篇、不带 # 按值命中、编辑收敛），断言在 storage hashtag_search_tests、本组只锁菜单/分发/执行/图标/五语键面）"
# HT224-1 定义面：命令表条目全字段（act/oid/ty/icon/文案键）在位。C1 规格单源改判：条目本体在 core
# slash_spec.rs，原生只留图标映射 + FFI 派生（判据不变）。
if census @f ../../../crates/core/src/slash_spec.rs \
   'act: "hashtag", oid: "hashtag", ty: "inline_hashtag", title_key: "slash.hashtag", sub_key: "slash.hashtag_sub"' \
   P @f "$EMODELALL" 'case "hashtag": return Icons.number' P 'let json = slashSpecsJson()' P; then
  ok "HT224-1 斜杠表 hashtag 条目在位（core 规格 + number 图标映射 + FFI 派生）"
else
  bad "HT224-1 斜杠表 hashtag 条目缺失或字段漂移"
fi
# HT224-2 分发 + 执行：inlineActs 收编 hashtag；选区臂字面前缀 run、无选区臂
# '#'+种子文纯文本run（负面对照：hashtag 不得落入通例标记 run——标记键 act:true 形即第二格式）。
# 波次2 改判（2026-12-07）：执行层消费 core 规格——前缀/种子键经SlashCmds.spec(act)
# 派生（sourcePrefix/seedKey），旧字面量腿退役。
if census @f "$EMODELALL" '"strikethrough", "hashtag",' P \
   'if act == "hashtag",' =1 'let mark = SlashCmds.spec(act)?' P \
   'Lang.t(spec?.seedKey ?? "")' P \
   && [ "$(cntF 'if act == "hashtag" {' "$EMODELALL")" -eq $(( $(cntF 'let mark = SlashCmds.spec(act)?' "$EMODELALL") + $(cntF 'let mark = spec?.sourcePrefix' "$EMODELALL") )) ]; then
  ok "HT224-2 hashtag 分发与双臂执行在位（选区前缀/无选区占位，纯文本族）"
else
  bad "HT224-2 hashtag 分发或执行臂缺失"
fi
# HT224-3 图标单源：number 符号名只在MomentIcons.swift 定义（GS113 单源口径）。
if census @f MomentIcons.swift 'static var number: String' P @f MomentIconPack.swift '("tag", "number")' P; then
  ok "HT224-3 Icons.number 单源在位"
else
  bad "HT224-3 Icons.number 缺失"
fi
# HT224-4 五语键：slash.hashtag/_sub 五包齐且非空（消费方 = 本表与 Web SLASH_CMDS 同键，
# 僵尸键门禁由 verify_rustweb §1 + 深检守）。
HT224KEYS=$(python3 - <<'PYEOF'
import json, sys
ok = True
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    d = json.load(open(f"../../web/lang/{code}.json"))
    for k in ("slash.hashtag", "slash.hashtag_sub"):
        if not d.get(k):
            ok = False
print("OK" if ok else "MISSING")
PYEOF
)
if [ "$HT224KEYS" = "OK" ]; then
  ok "HT224-4 五语包 slash.hashtag/_sub 齐备非空"
else
  bad "HT224-4 五语包 hashtag 键缺失"
fi
echo "[230] 个人头像（impl_home_avatar_20261204，用户 2026-12-04 定案：首页头像补与编辑页标题坞头像同款编辑——长按门禁 + 同一换图链；显示三级优先派生 编辑头像 > iCloud 账号头像 > 默认恐龙，编辑恒最高、账号更新只在未编辑时跟随且走事件驱动（NSUbiquityIdentityDidChange + 回前台重读、无轮询无 TTL）；派生单点 ProfileAvatarCore.resolve（纯核心夹具直测）、存储单点 ProfileAvatarStore（设备级 UserDefaults 单键、非库内容不进 avatars 逐篇通道）；iCloud 账号级现行 = 能力位占位（无公开 API 返回 Apple ID 头像图 + entitlements 无 iCloud 容器 + TEST SIGNING 零容器授权，实证见报告），provider 面可替换、派生与呈现不随实现变；组号 [230]（基点自编 [226]、0.9.111 合流与 AF226 撞号重排定号）；本组归 TREE 类（静态段抽取器登记））"
# PA230-1 单点与接线 python 对账（定义唯一/派生只在存储内/存储键全仓唯一字面/页眉消费新钮/编辑页逐篇
# 头像面未动/长按 tag 分面/事件驱动两信号面在位 + 无轮询负对照/Diag 决策行六面在位）。
PA230=$(python3 - <<'PYEOF'
import glob, re
def read(p):
    return open(p, encoding="utf-8").read()
bad = []
home = read("MomentHomeAvatar.swift")
hdr = read("MomentHomeHeader.swift")
press = read("MomentAvatarPress.swift")
ehdr = read("MomentEditorHeader.swift")
if home.count("enum ProfileAvatarCore") != 1:
    bad.append("core-not-single")
if home.count("ProfileAvatarCore.resolve(") != 2:
    bad.append("resolve-calls=%d" % home.count("ProfileAvatarCore.resolve("))
others = [p for p in glob.glob("*.swift")
          if p != "MomentHomeAvatar.swift"
          and "ProfileAvatarCore" in read(p)]
if others:
    bad.append("core-leak:%s" % ",".join(others))
key_hits = [p for p in glob.glob("*.swift")
            if "moment_profile_avatar_v1" in read(p)]
if key_hits != ["MomentHomeAvatar.swift"] \
        or home.count("moment_profile_avatar_v1") != 1:
    bad.append("key-not-single:%s" % ",".join(key_hits))
# W5 改判：头像径随大屏档 72 * duo.chromeScale（TOPBAR 同账），锚认缩放形。
if "HomeAvatarButton(size: 72 * duo.chromeScale)" not in hdr:
    bad.append("header-not-wired")
if "AvatarView(size: 72)" in hdr:
    bad.append("header-old-avatar-remains")
if "AvatarView(size: 72 * duo.chromeScale," not in ehdr:
    bad.append("editor-avatar-moved")
if press.count('var tag: String = "EDIT"') != 2:
    bad.append("press-tag-default")
if 'AvatarPressAnchor(tag: "HOME")' not in home:
    bad.append("home-tag-missing")
for sig in ["NSUbiquityIdentityDidChange",
            "didBecomeActiveNotification"]:
    if sig not in home:
        bad.append("signal-missing:%s" % sig)
if "scheduledTimer" in home:
    bad.append("polling-found")
for line in ["HOME avatar source ",
             "HOME avatar account refresh via=",
             "HOME avatar edited set",
             "HOME avatar edited reset",
             "HOME avatar edit enter",
             "HOME avatar edit exit"]:
    if line not in home:
        bad.append("diag-missing:%s" % line)
print(" ".join(bad))
PYEOF
)
if [ -z "$PA230" ]; then
  ok "PA230-1 个人头像单点/接线/事件面/Diag 决策行对账（派生只在存储内解析、存储键全仓唯一、页眉已换新钮、编辑页逐篇头像零触碰、长按 tag 分面、双信号事件驱动无轮询）"
else
  bad "PA230-1 个人头像对账漂移：$PA230"
fi
# PA230-2 纯核心夹具实跑：PROFILE-CORE 抽段 +优先级四态表驱动 + 负对照扫掠（编辑在位时账号永不覆盖）
# + 清除回落链 + Diag 同名字面锁。
E230D=$(mktemp -d)
sed -n '/PROFILE-CORE-BEGIN/,/PROFILE-CORE-END/p' \
  MomentHomeAvatar.swift > "$E230D/core.swift"
cat > "$E230D/main.swift" <<'CORE230EOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
// 四态全表（优先级 编辑 > 账号 > 恐龙）。
check(ProfileAvatarCore.resolve(hasEdited: true, hasAccount: true) == .edited, "tt")
check(ProfileAvatarCore.resolve(hasEdited: true, hasAccount: false) == .edited, "tf")
check(ProfileAvatarCore.resolve(hasEdited: false, hasAccount: true) == .account, "ft")
check(ProfileAvatarCore.resolve(hasEdited: false, hasAccount: false) == .dino, "ff")
// 负对照扫掠：编辑在位时账号无论何值永不覆盖。
for a in [true, false] {
    check(ProfileAvatarCore.resolve(hasEdited: true, hasAccount: a) == .edited, "neg-override-\(a)")
}
// 清除编辑后的回落链：有账号落账号、无账号落恐龙。
check(ProfileAvatarCore.resolve(hasEdited: false, hasAccount: true) == .account, "fallback-account")
check(ProfileAvatarCore.resolve(hasEdited: false, hasAccount: false) == .dino, "fallback-dino")
// 来源字面与 Diag 行同名（改名即红）。
check(ProfileAvatarSource.edited.rawValue == "edited", "raw-edited")
check(ProfileAvatarSource.account.rawValue == "account", "raw-account")
check(ProfileAvatarSource.dino.rawValue == "dino", "raw-dino")
if failures == 0 {
    print("PROFILE_AVATAR_CORE_PASS")
} else {
    print("PROFILE_AVATAR_CORE_FAIL \(failures)")
}
CORE230EOF
SWIFTC230=""
for c230 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c230" ] && [ -x "$c230" ]; then
    SWIFTC230="$c230"; break
  fi
done
if [ -n "$SWIFTC230" ] \
   && "$SWIFTC230" -O -o "$E230D/core_test" \
        "$E230D/core.swift" "$E230D/main.swift" \
        2>"$E230D/err.log" \
   && [ "$("$E230D/core_test" 2>/dev/null)" = "PROFILE_AVATAR_CORE_PASS" ]; then
  ok "PA230-2 个人头像纯核心表驱动全过（四态优先级 + 负对照：编辑在位账号永不覆盖 + 清除回落链 + 字面锁）"
else
  bad "PA230-2 个人头像纯核心表驱动失败（swiftc=$SWIFTC230，详见编译/运行输出）"
fi
rm -rf "$E230D"


echo "[226] 标题行布局定额单点（fix_card_align_native_runtime_20261204，用户 2026-12-04 装 0.9.110 后实报「为什么还是不一样」；定因 = AF225 只收敛上限常数、分配仍走 maxWidth 软帧 + Spacer 协商（装机实测标题/胶囊实渲染均未达上限且随内容漂移）+ 两调用点字号 16/15 分叉直决标题字数；根治 = 布局决定收口纯核心 HomeTitleRowMath 定额分配（标题/标签区定宽帧、胶囊等额水位配宽 + 呈现串按实测宽预截断、核心无卡种入参）+ 字号统一 15 + Diag「HOME titlerow」布局记行；判据 docs/reports/fix_card_align_native_runtime_20261204.md；本组归 TREE 类——静态段抽取器登记 226 于 TREE 集）"
# AF226-1 源码形态对账（纯文本断言、无工具链依赖）：
# ① 核心纯度：TITLEROW 段在 MomentHomeRows.swift
#   恰一对标记、含 HomeTitleRowMath、段内无卡种
#   入参（isImage 零）、文件恒纯 Foundation；
AF226OUT=$(python3 - <<'PYEOF'
import re, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
rows = rd("MomentHomeRows.swift")
grid = rd("MomentHomeGrid.swift")
perf = rd("MomentHomePerf.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("AF226-1 markers",
     rows.count("TITLEROW-CORE-BEGIN") == 1
     and rows.count("TITLEROW-CORE-END") == 1)
seg = ""
m = re.search(r"TITLEROW-CORE-BEGIN(.*?)TITLEROW-CORE-END",
              rows, re.S)
if m:
    seg = m.group(1)
need("AF226-1 core-defined", "enum HomeTitleRowMath" in seg)
need("AF226-1 no-cardtype-input", "isImage" not in seg)
need("AF226-1 rows-pure",
     "import SwiftUI" not in rows
     and "import UIKit" not in rows)
need("AF226-1 consume-single",
     grid.count("HomeTitleRowMath.layout(") == 1)
need("AF226-1 fixed-frames",
     ".frame(width: layout.titleWidth," in grid
     and ".frame(width: layout.tagAreaWidth," in grid
     and grid.count(".frame(width: chip.width)") == 1)
tbody = ""
m2 = re.search(r"private func titleRow\(.*?\n    \}\n",
               grid, re.S)
if m2:
    # 剥注释行后查（函数头沿革注里有旧形态字面、
    # 非执行面，与 AF225 残留检查同口径）。
    tbody = "\n".join(
        l for l in m2.group(0).split("\n")
        if not l.strip().startswith("//"))
need("AF226-1 no-negotiation",
     len(tbody) > 0 and "maxWidth" not in tbody
     and "Spacer(" not in tbody)
need("AF226-1 diag-gate",
     grid.count("TitleRowDiagGate.record(") == 1
     and "enum TitleRowDiagGate" in perf
     and perf.count("\"HOME titlerow memo=") == 1)
if problems:
    print("AF226 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("AF226 OK")
PYEOF
)
if [ "$AF226OUT" = "AF226 OK" ]; then
  ok "AF226-1 标题行布局单点（核心纯 Foundation 无卡种入参 + titleRow 定宽三帧零协商 + Diag 记行闸在位）"
else
  bad "AF226-1 标题行布局接线漂移：$AF226OUT"
fi
# AF226-2 纯核心表驱动：抽段编译 + 实跑（真机两篇内容复刻逐值 + 水位冻结序 + chipCap 生效点
# +负对照扫掠：多行宽下 Σ配宽/单枚上限/呈现串可入帧恒成立——协商旧形态下皆可破）。
E226D=$(mktemp -d)
{ echo 'import Foundation'
  sed -n '/TITLEROW-CORE-BEGIN/,/TITLEROW-CORE-END/p' \
    MomentHomeRows.swift
} > "$E226D/core.swift"
cat > "$E226D/main.swift" <<'CORE226EOF'
import Foundation

var failures = 0
func check(_ cond: Bool, _ name: String) {
    if !cond { failures += 1; print("FAIL \(name)") }
}
func approx(_ a: CGFloat, _ b: CGFloat,
            _ tol: CGFloat = 0.01) -> Bool {
    abs(a - b) <= tol
}
// 确定性桩度量（10pt 名义面）：CJK/省略号满
// 格 10、# 5.5、拉丁小写/数字 5.5、大写 7、
// 空格 3、其余 6。本表只验分配算法与截断契
// 约（度量同源性由消费方 UIFont 注入保证、
// 归装机 Diag 读数验）。
func stubMeasure(_ s: String) -> CGFloat {
    var w: CGFloat = 0
    for ch in s {
        if ch == "…" { w += 10 }
        else if ch == "#" { w += 5.5 }
        else if ch == " " { w += 3 }
        else if let v = ch.unicodeScalars.first?.value,
                v >= 0x2E80 { w += 10 }
        else if ch.isUppercase { w += 7 }
        else if ch.isLetter || ch.isNumber { w += 5.5 }
        else { w += 6 }
    }
    return w
}
let layRowW: CGFloat = 329
func lay(_ w: CGFloat = layRowW, pinned: Bool = false,
         tags: [String]) -> HomeTitleRowMath.Layout {
    HomeTitleRowMath.layout(rowWidth: w, pinned: pinned,
                            tags: tags, measure: stubMeasure)
}
func fitOK(_ l: HomeTitleRowMath.Layout) -> Bool {
    for c in l.chips {
        if stubMeasure(c.text) + 10 > c.width + 0.001 {
            return false
        }
        if c.text.hasSuffix("…")
            && stubMeasure(c.text) + 10 > c.width - 0.5 + 0.001 {
            return false
        }
    }
    return true
}

// A 真机文本篇复刻（w=329、标签实值）。
// 0.9.111 合流改判（TH227 去 # 叠加）：呈现串
// 改标签值本体后，首枚理想宽 50 恰 ≤ 水位 →
// 冻结贴合全显、余两枚同落水位 50.25——A 的
// 几何不再与饱和篇 B 逐值同（旧期望 [#标题…]
// 系含 # 口径）；饱和输入跨内容逐值同改由
// A2（全饱和）与 B 对账担（见下）。
let t34 = String(repeating: "t", count: 34)
let aTags = ["标题胶囊", "rryyuuuiiiiiii", "Thettttyyy"]
let a = lay(tags: aTags)
check(approx(a.titleWidth, 164.5), "A titleWidth")
check(approx(a.tagAreaWidth, 158.5), "A tagAreaWidth")
check(a.chips.count == aTags.count, "A count")
check(approx(a.chips[0].width, 50)
      && approx(a.chips[1].width, 50.25)
      && approx(a.chips[2].width, 50.25),
      "A widths (first ideal-fit, rest water-level)")
check(approx(a.chips.reduce(0) { $0 + $1.width }, 150.5),
      "A sum")
check(a.chips.map(\.text) == ["标题胶囊", "rryyu…", "Thett…"],
      "A texts \(a.chips.map(\.text))")
check(fitOK(a), "A fit")

// B 真机图片篇复刻：三枚全饱和 → 等额三分；
// 全饱和的 A2 输入与 B 逐值同（跨内容同规）
let b = lay(tags: ["你笨呐嗯OKJoe", t34, "ttttttyttyyy"])
check(b.chips.allSatisfy { approx($0.width, 150.5 / 3, 0.02) },
      "B widths equal-thirds")
let a2 = lay(tags: ["标题胶囊标题胶囊", "rryyuuuiiiiiii", "Thettttyyy"])
check(a2.chips.map(\.width) == b.chips.map(\.width),
      "B widths == saturated-A2 widths")
check(b.chips.map(\.text) == ["你笨…", "ttttt…", "ttttt…"],
      "B texts \(b.chips.map(\.text))")
check(fitOK(b), "B fit")

// C 同输入同输出（决定性）
check(lay(tags: ["标题胶囊", "rryyuuuiiiiiii", "Thettttyyy"]) == a,
      "C deterministic")

// D 短标签贴合（不拉长、不截断）
let d = lay(tags: ["The", "标题"])
check(d.chips.map(\.width) == [28, 30], "D widths")
check(d.chips.map(\.text) == ["The", "标题"], "D texts")

// E 无标签：标题整行、标签区 0
let e = lay(tags: [])
check(e.titleWidth == layRowW && e.tagAreaWidth == 0
      && e.chips.isEmpty, "E notags")

// F 置顶：标题宽扣圆点区 12
let f = lay(pinned: true, tags: ["标题胶囊"])
check(approx(f.titleWidth, 152.5), "F titleWidth")
check(f.chips.first?.width == stubMeasure("标题胶囊") + 10
      && f.chips.first?.text == "标题胶囊", "F chip")

// G 单枚长标签：chipCap 恰生效（80.25）
let g = lay(tags: [t34])
check(g.chips.first.map { approx($0.width, 80.25, 0.001) } ?? false,
      "G chipCap")
check(g.chips.first?.text == "tttttttttt…",
      "G text \(g.chips.first?.text ?? "-")")
check(fitOK(g), "G fit")

// H 水位冻结序：短枚冻结贴合、中枚冻结、长
// 枚吃余量（按输入位决定、不按大小重排）
let h = lay(tags: ["The", t34, "标题胶囊"])
check(h.chips.map(\.width) == [28, 72.5, 50],
      "H widths \(h.chips.map(\.width))")
check(h.chips[0].text == "The"
      && h.chips[2].text == "标题胶囊"
      && h.chips[1].text == "ttttttttt…", "H texts")
check(fitOK(h), "H fit")

// I 负对照扫掠：多行宽 × 多标签集，恒满足
// Σ配宽 + 间距 ≤ 标签区、单枚 ≤ chipCap、
// 呈现串可入帧、标题/标签区划分恒等行宽
let sets: [[String]] = [
    ["标题胶囊", "rryyuuuiiiiiii", "Thettttyyy"],
    ["你笨呐嗯OKJoe", t34, "ttttttyttyyy"],
    ["The"], ["a", "bb", "ccc"], [t34, t34, t34],
    ["短", "中等长度标签词", "x"],
]
for w in [CGFloat(320), 329, 361, 393, 500] {
    for tags in sets {
        let l = lay(w, tags: tags)
        let n = l.chips.count
        let sum = l.chips.reduce(0) { $0 + $1.width }
            + CGFloat(max(0, n - 1)) * 4
        check(sum <= l.tagAreaWidth + 0.01,
              "I sum w=\(w) tags=\(tags.count)")
        check(l.chips.allSatisfy {
            $0.width <= w * 0.25 - 2 + 0.01 && $0.width >= 0
        }, "I cap w=\(w) tags=\(tags.count)")
        check(fitOK(l), "I fit w=\(w) tags=\(tags.count)")
        check(approx(l.titleWidth + 6 + l.tagAreaWidth, w, 0.001),
              "I partition w=\(w)")
    }
}

if failures == 0 {
    print("TITLEROW_CORE_PASS")
} else {
    print("TITLEROW_CORE_FAIL \(failures)")
}
CORE226EOF
SWIFTC226=""
for c226 in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
            "$(command -v swiftc 2>/dev/null)"; do
  if [ -n "$c226" ] && [ -x "$c226" ]; then
    SWIFTC226="$c226"; break
  fi
done
if [ -n "$SWIFTC226" ] \
   && "$SWIFTC226" -O -o "$E226D/core_test" \
        "$E226D/core.swift" "$E226D/main.swift" \
        2>"$E226D/err.log" \
   && [ "$("$E226D/core_test" 2>/dev/null)" = "TITLEROW_CORE_PASS" ]; then
  ok "AF226-2 标题行布局纯核心表驱动全过（真机两篇复刻逐值 + 水位冻结序 + chipCap 生效点 + 负对照扫掠）"
else
  bad "AF226-2 标题行布局纯核心表驱动失败（swiftc=$SWIFTC226，详见编译/运行输出）"
fi
rm -rf "$E226D"


echo "[227] 卡面胶囊去 # 前缀（impl_card_tag_no_hash_20261204，用户 2026-12-04 评估后裁定：卡面没必要显示 #——「这是标签」的信号已由蓝色胶囊本体承担、# 是重复标记且白占一字宽；# 的作用面在编辑输入语法与搜索提示、两处保留；落点 = 呈现单点：标签值由 MomentHomeDerive 扫描派生、本就不含 #，两呈现点（squareTags 方卡 / titleRow 行卡）此前各自在 Text 插值补前缀——补前缀形态全 app 清零、胶囊文本 = 标签值本体；截断按无 # 文本计（titleRow chipCap 帧与方卡行宽对新文本本体咬合、每枚多显一字，宽度机制 AF225 不动）；编辑面字面/斜杠菜单产出/搜索值映射一律不动（负面对照 TH227-3）；Web 同规在 list.rs TagList + verify_rustweb §70；编号沿革：本组基点自编 [227]、0.9.111 合流定号 [227]（110 基点空位）；合流改判（与 AF226 同改 MomentHomeGrid/Rows）：titleRow 呈现已改经 HomeTitleRowMath 定额核心（宽度段以 AF226 为准、文本口径叠加），TH227-2 行卡判据由 Text(tag) 改为 Text(chip.text)、TH227-1 增核心段代码行无 # 字面构造——两呈现点呈标签值本体的判据强度不变）"
# TH227-1..3 单点 python 对账（纯文本断言、无工具链依赖）。
TH227OUT=$(python3 - <<'PYEOF'
import glob, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
grid = rd("MomentHomeGrid.swift")
derive = rd("MomentHomeDerive.swift")
slash = rd("MomentEditorModelSlash.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# TH227-1 补 # 前缀形态全 app 零残留（代码行口径，
# 注释提及不计）：任一 .swift 代码行含 "#\(tag)"
# 即回潮。
residue = []
for p in glob.glob("*.swift"):
    for l in rd(p).split("\n"):
        if l.strip().startswith("//"):
            continue
        if '"#\\(tag)"' in l:
            residue.append(p)
            break
need("TH227-1 noprefix-residue", not residue)
# TH227-1 核心面（0.9.111 合流改判）：行卡呈现串
# 由 HomeTitleRowMath 核心构造——核心段代码行
# （剥注释）含 "#" 字面构造即回潮。
rows = rd("MomentHomeRows.swift")
core_seg = rows.split("TITLEROW-CORE-BEGIN")[1] \
    .split("TITLEROW-CORE-END")[0] \
    if "TITLEROW-CORE-BEGIN" in rows else ""
core_code = "\n".join(
    l for l in core_seg.split("\n")
    if not l.strip().startswith("//"))
need("TH227-1 core-noprefix", '"#"' not in core_code)
# TH227-2 两呈现点各渲染标签值本体：方卡
# Text(tag) 全文件恰 1 处且在 squareTags 段；
# 行卡经核心呈现 Text(chip.text) 在 titleRow
# 段（单点之外的第三呈现面出现即红）。
need("TH227-2 chip-count", grid.count("Text(tag)") == 1)
sq = grid.split("private func squareTags")[1] \
    .split("var newCardRow")[0] \
    if "private func squareTags" in grid else ""
tr = grid.split("private func titleRow")[1] \
    .split("private func metaRow")[0] \
    if "private func titleRow" in grid else ""
need("TH227-2 square-site", "Text(tag)" in sq)
need("TH227-2 titlerow-site", "Text(chip.text)" in tr)
# TH227-3 负面对照（不动面）：斜杠 hashtag 无选区
# 臂仍产出 '#'+种子文纯文本（编辑面产出不变）；
# 派生扫描仍以 # 为标签标记（值映射本体不变）。
# 波次2 改判：种子文经规格 seedKey 派生（core slash_spec seed_key=
# editor.inline_seed），编辑产出 '#'+种子文口径不变。
need("TH227-3 editor-seed",
     'Lang.t(spec?.seedKey ?? "")' in slash
     and '.sourcePrefix ?? "#"' in slash)
# Phase 3 A2 改判：扫描文法迁 core tag_spans，
# derive 经 FFI tagSpansUtf16Json 消费（# 标记
# 本体在 core，值映射不变）。
need("TH227-3 scan-marker",
     "tagSpansUtf16Json(text:" in derive)
if problems:
    print("TH227 FAIL: " + "; ".join(problems)
          + ("; residue=" + ",".join(residue) if residue else ""))
    sys.exit(1)
print("TH227 OK")
PYEOF
)
if [ "$TH227OUT" = "TH227 OK" ]; then
  ok "TH227-1..3 卡面胶囊去 #（补前缀形态全 app 零残留 / 两呈现点渲染值本体 / 编辑产出与扫描标记不动）"
else
  bad "TH227 卡面胶囊去 # 漂移：$TH227OUT"
fi

echo "[236] 正文行内标签（fix_editor_hashtag_pill_20261204 立组 HT236；呈现改判 fix_native_123_verdicts_20261205 件 2，用户 2026-12-05 21:35 终裁：正文面改回蓝字形——# + 标签蓝文本、无胶囊背景/描边/内距；卡面 .glass-tag 胶囊保留不动（异路、非本组面）；沿革：HT236 初版胶囊包裹（定制片段绘底/边）→ 2026-12-05 18:28 HT236-8 胶囊去 #（同日 21:35 被本改判推翻其正文部分）→ 本改判整替：涂装 = 标记 + 全段前景蓝（HashtagTagPaint）、片段绘制与 # 抑制整段退役；扫描单点/成形时机/runs 零侵入逐值不变；行为面由装机景 hashtag_pill_roundtrip（id 沿用、期望改判）守"
HT236OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
core = rd("MomentEditorHashtag.swift")
text = rd("MomentEditorText.swift")
inline = rd("MomentEditorInline.swift")
runview = rd("MomentEditorRunView.swift")
marks = rd("MomentMarks.swift")
tokens = (rd("MomentTokens.swift") + rd("MomentGlass.swift"))
driver = rd("MomentBridgeUITestDriver.swift")
decor = rd("MomentEditorRunDecor.swift")
scen = rd("MomentBridgeUITestHashtag.swift") + rd("MomentBridgeUITestChrome.swift")  # SZ216 拆分合读面（像素判读步迁 Chrome 册）
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# HT236-1 扫描单点与口径（Phase 3 A2 改判：文法
# 单源迁 core tag_spans，HashtagScan 只留 FFI
# UTF-16 区间适配，手写字符类扫描零残留）。
need("HT236-1 scan-def", core.count("enum HashtagScan") == 1)
need("HT236-1 scan-ffi",
     "tagSpansUtf16Json(text: text)" in core)
need("HT236-1 scan-no-local",
     "CharacterSet.alphanumerics" not in core
     and "isTagChar" not in core)
# HT236-2 涂装单点：定义在核心文件、消费面随
# 文本层原生化重构改判（2026-12-05，R51）——
# 建串 apply 随单一派生单点 InlineDerive 收敛
# （BlockTextView 与 RunTextView 两建串面同经
# 锁的机制 = 涂装单点 + 消费面有账，判据随
need("HT236-2 paint-def",
     core.count("enum HashtagTagPaint") == 1
     and "HashtagPillPaint" not in core)
need("HT236-2 apply-site",
     inline.count("HashtagTagPaint.apply(") == 1
     and text.count("HashtagTagPaint.apply(") == 0)
need("HT236-2 refresh-site",
     text.count("HashtagTagPaint.refresh(") == 1
     and inline.count("HashtagTagPaint.refresh(") == 1
     and runview.count("HashtagTagPaint.refresh(") == 0
     and runview.count("InlineDerive.repaint(") >= 1)
# HT236-3 负面对照（数据零侵入）：runs 回读本体
# 不得消费胶囊键/字色键——胶囊恒显示层、落盘逐字。
runs_seg = marks.split("static func runs(from")[-1]
need("HT236-3 runs-clean",
     "momentHashtag" not in runs_seg
     and "glassLabelAccent" not in runs_seg)
need("HT236-3 key-def",
     core.count("static let momentHashtag") == 1)
# HT236-4 代码块排除两面在位（源码面不涂装）。
need("HT236-4 codeblock-guard",
     text.count('block.type != "codeBlock"') >= 2)
# HT236-5 令牌单源：字色 UI 变体在令牌文件定义、
# 绘制只消费 glass 三令牌、无裸值色。
# 改判（fix_run_present_residuals_20261205
# F-3，R51）：描边令牌由 glassBorderUI 改判
# 钉成了期望值；判据随设计真值改判、旧值入
# 负对照。
need("HT236-5 token-def",
     "static var glassLabelAccentUI" in tokens
     and "static var glassControlBorderUI"
     in tokens)
# 改判（fix_native_123_verdicts_20261205 件 2，
# R51）：胶囊绘制退役——填充/描边令牌在正文涂装
# 文件的消费归零（入负对照），字色令牌为唯一消费。
need("HT236-5 token-use",
     "T.glassLabelAccentUI" in core
     and "T.glassControlTintUI" not in core
     and "T.glassControlBorderUI" not in core
     and "T.glassBorderUI" not in core)
# HT236-6 绘制与记行面：布局片段 + 委托安装 +
# decision 记行（layout/form/pills 三行首实存）。
# 改判（文本层原生化重构，2026-12-05，R51）：
# 片段类去 final——游程片段 RunDecorFragment
# 制 = 胶囊绘制单点类在位，判据随形态改判。
# 安装在正文涂装文件零残留（负对照），游程段
need("HT236-6 fragment-retired",
     "HashtagPillLayoutFragment" not in core
     and "HashtagPillLayout" not in core
     and "class RunDecorFragment" in decor
     and "NSTextLayoutFragment {" in decor)
need("HT236-6 diag",
     "EDIT hashtag layout delegate=1" in runview
     and "EDIT hashtag form" in text
     and "EDIT hashtag tags" in text
     and "EDIT hashtag pills" not in text)
# HT236-7 装机景注册在位（行为面归该景实跑）。
need("HT236-7 scenario",
     '"hashtag_pill_roundtrip"' in driver)
# HT236-8 改判推翻（fix_native_123_verdicts_
# 20261205 件 2，用户 2026-12-05 21:35 终裁）：
# 本项初版锁「渲染态去 # 字形抑制」（18:28 裁
# 定）——同日装机判读证胶囊呈现仍异常、用户改
# 补偿整段退役（负对照：定义与调用零残留、
need("HT236-8 suppression-retired",
     core.count("suppressHashGlyph") == 0
     and core.count("restoreHashGlyph") == 0
     and core.count("reassertHashSuppression") == 0
     and inline.count("reassertHashSuppression") == 0
     and "UIColor.clear" not in core)
need("HT236-8 scenario-rejudged",
     "tag_color_formed" in scen
     and "tag_chip_fill_attr" in scen
     and "tag_blue_ink_present" in scen
     and "tag_fill_present" in scen
     and "pill_fragment_class" not in scen
     and "fontSize * 0.34" not in scen
     and "fontSize * 1.62" not in scen)
need("HT236-8 runs-kern-clean",
     "kern" not in runs_seg)
if problems:
    print("HT236 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("HT236 OK")
PYEOF
)
if [ "$HT236OUT" = "HT236 OK" ]; then
  ok "HT236-1..8 正文行内标签蓝字（扫描单点同口径 / 涂装两面单点 / runs 零侵入负对照 / 代码块排除 / 字色令牌单源+绘图令牌零消费 / 片段绘制退役+记行改判 / 装机景注册 / 去 # 抑制退役+景期望改判）"
else
  bad "HT236 正文行内标签胶囊漂移：$HT236OUT"
fi
echo "[238] 正文选区跨行根治（fix_editor_crossline_selection_20261204，用户 2026-12-04 15:00 于 0.9.113 真机实报：正文区选择文本不能跨行；定因 proven（构造级）：非编辑文本块长按有双所有者——按压引擎（480ms、与全部识别器并行放开）与 UITextView 选区长按同启，引擎拾起后 converge 清选区、或选区在已拾起块内起步且拖动被块跟随吃掉（单栏拾起只跟 Y：行内横移仍推进选区、纵向越行冻结，恰为实报形态）；编辑块内路径全量通读无钳制代码（负对照面）；根治 = 选区门按编辑态确定性分工：BlockTextView 的 isSelectable 随 editingBlockId 逐轮同步（与 dragAllowed 同谓词两面同源），非编辑块文本交互根本不启动、长按恒归拾起，编辑块内选区纯系统面零竞争；Diag 判读面 EDIT sel（门翻转 gate 行 + 选区行跨度 span 行）补齐红线第 9 条（此前原生选区全程零记行）；桥景 editor_selection_crossline 锁状态机（门不变量/落焦开门/跨行选区保持/迁移回关/拾起负对照），手指仲裁 grades 声明 unknown、靠门构造与 Diag 对位判读；本组归静态段。【fix_editor_tap_session 机制替换改判】状态门本体已被后续定案整段退役（0.9.114/115 连坏于门耦合）：分工改由规则单点 isEditingTextBlock + 手势层两执行点（dragAllowed 武装 / EditorTextView 识别器否决）承担，可选性恒开；本组锁面随之改写为规则单点与零残留形态，跨行选择与拾起分工的行为判据逐值不变）"
# SEL238-1..5 单点 python 对账（纯文本断言、无工具链依赖）。
SEL238OUT=$(python3 - <<'PYEOF'
import glob, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
text = rd("MomentEditorText.swift")
import re
emodel = rd("MomentEditorModel.swift")
tview = rd("MomentEditorTextView.swift")
coord = rd("MomentEditorTextCoordinator.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
rowdrag = rd("MomentEditorBlockRowDrag.swift")
drag = rd("MomentDrag.swift")
lift = rd("MomentDragLift.swift")
dcov = rd("MomentDiagCoverage.swift")
scen = rd("MomentBridgeScenarios.swift")
cleanup = rd("MomentBridgeScenariosCleanup.swift")
sel = rd("MomentBridgeScenariosWriteSelect.swift")
fixture = rd("MomentBridgeUITestFixture.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# SEL238-1 仲裁机制（fix_editor_tap_session
# 机制替换再改判，2026-12-04）：SEL238 初版
# 的 isSelectable 状态门（谓词逐轮同步）与
# TF239 的意图条款先后于 0.9.114/115 坏在同
# 改判（259 系统单写者）：规则谓词与死裁决同批退役，
# 长按分工只剩 pickupAllowed 注册面，零残留为据。
need("SEL238-1 rule-single-source",
     "func isEditingTextBlock" not in emodel
     and "func pickupAllowed" in rowdrag)
need("SEL238-1 gate-gone",
     "selGateWanted" not in text
     and "applySelGate" not in text
     and "EDIT sel gate" not in text)
# 改判（文本层原生化重构 S4，2026-12-05，
# R51）：块面否决点退役——裁决面迁游程段级
# （TextView 游程支路由 + RunCoordinator 段
# 级裁决消费规则单点），本锁改守新形态（机
# 制 = 规则单点 + 手势层执行点，判据随迁）。
need("SEL238-1 veto-point",
     "gestureRecognizerShouldBegin" not in tview
     and "shouldAllowSelectionPress" not in tview
     and "shouldAllowSelectionPress" not in runcoord
     and "isEditingTextBlock" not in runcoord)
need("SEL238-1 drag-consumes-rule",
     "pickupAllowed" in rowdrag)
# SEL238-2 负对照（恒开不变量）：编辑器文本
# 面 isSelectable 零赋值（恒开靠无人写）；全
# app isSelectable 赋值点只许 MD 预览承载一
# 文件（编辑器面回潮任一赋值即红）。
need("SEL238-2 text-no-assignment",
     "isSelectable =" not in text
     and "isSelectable =" not in tview)
# 改判（线 X 项5 拆分，2026-12-17）：文本组
# 承载自 MdViews 拆至 MdTextGroupView，赋值单
# 源随迁、MdViews 零残留（stray 普查同守）。
allowed = {"MomentMdTextGroupView.swift"}
stray = []
assign_re = re.compile(r"isSelectable\s*=[^=]")
for p in glob.glob("*.swift"):
    if p in allowed:
        continue
    for l in rd(p).split("\n"):
        if l.strip().startswith("//"):
            continue
        if assign_re.search(l):
            stray.append(p)
            break
need("SEL238-2 assignment-single-source", not stray)
# SEL238-3 负对照（分工不回归）：行侧武装经
# 规则单点求值（不在行层重述编辑比较）+ 引
# 擎计时逐字在位（拾起面未被仲裁改动）。
need("SEL238-3 dragallowed-via-rule",
     "editor.pickupAllowed(block)" in rowdrag
     and "editor.editingBlockId == block.id"
         not in rowdrag)
# 改判（第五合流，任务34）：引擎计时 0.48 迁 DragLift.pressDuration 令牌
# 单点（MomentDragLift.swift），锁令牌值 + 引擎消费腿，计时判据不变。
need("SEL238-3 engine-timing-intact",
     "DragLift.pressDuration" in drag
     and "pressDuration: TimeInterval = 0.48" in lift)
# SEL238-4 Diag 判读面：Coordinator 记行本体 +
# DiagCoverage 三登记（anchor/decision/mcp）。
need("SEL238-4 span-logger", "noteSelSpan" in coord)
need("SEL238-4 span-literal",
     "EDIT sel \\(parent.block.id)" in coord)
need("SEL238-4 dcov-anchor", '"EDIT sel"' in dcov)
need("SEL238-4 dcov-decision",
     '"EDIT sel gate"' not in dcov)
need("SEL238-4 dcov-mcp",
     "scenario:editor_selection_crossline" in dcov)
# SEL238-5 场景与夹具：描述符/分发/步体三面 +
# longtext 夹具两面（枚举 + 构建支）。
need("SEL238-5 descriptor",
     'id: "editor_selection_crossline"' in scen)
need("SEL238-5 dispatch",
     'case "editor_selection_crossline"' in cleanup)
need("SEL238-5 steps",
     "editorSelectionCrosslineSteps" in sel
     and "system_single_writer_ungated" in sel
     and "system_single_writer_editing" in sel
     and "selection_unchanged" in sel
     and "pickup_text_family_deleted" in sel
     and "selGateWanted" not in sel)
need("SEL238-5 fixture",
     "case longtext" in fixture
     and "case .longtext:" in fixture)
if problems:
    print("SEL238 FAIL: " + "; ".join(problems)
          + ("; stray=" + ",".join(stray) if stray else ""))
    sys.exit(1)
print("SEL238 OK")
PYEOF
)
if [ "$SEL238OUT" = "SEL238 OK" ]; then
  ok "SEL238-1..5 正文选区跨行（仲裁规则单点+门零残留 / 可选性恒开零赋值负对照 / 拾起分工经规则单点不回归 / EDIT sel 判读面+gate 登记退役 / 跨行选择场景仲裁回读与夹具）"
else
  bad "SEL238 正文选区跨行漂移：$SEL238OUT"
fi
echo "[239] 正文点按落焦根治（fix_editor_body_tap_focus_20261204，用户 2026-12-04 18:25 于 0.9.114 真机实报：编辑页点正文区无反应、光标不出键盘不弹；定因 proven（桥复现 + 代码对读）：SEL238 选区门谓词只认编辑态构成自指涉死锁——落焦投递（点按/画布 claim/初始认领/桥 focus）到达时目标门恒关，becomeFirstResponder 回 true 而编辑会话不启动（桥实证：claim ok=1 后 EDIT focus begin 恒缺席、editingBlockId 高频采样恒 None、EDIT sel gate 全天零翻转；标题路径全程正常）；反模式族「置焦时目标未就绪」（0.9.53/0.9.56 同族、载体由层级缺席变为交互门关）；根治 = 门谓词单点 selGateWanted 含聚焦意图项（claim 时目标必已就绪、构造性质）+ EditorTextView 旁观式点按识别器恢复点按入口（写意图走认领单点、落点经 closestPosition 换算）+ Diag 判读面补齐（EDIT tap focus 决策行 / EDIT focus begin 见证行 / claim 行 gate= 字段）；SEL238 长按分工与跨行场景不变量同步改判（场景门不变量改读 selGateWanted 单点）；本组归静态段，装机判读见报告 fix_editor_body_tap_focus_20261204.md。【fix_editor_tap_session 机制替换改判】115 装机续证本组形态仍不立会话（claim/gate 全通、begin 恒缺席），门 + 旁观识别器 + 意图就绪整组退役：点按归 UIKit 原生、认领降为纯投递、意图退役收敛 begin 单点；本组锁面改写为新机制形态与旧形态零残留，报告 fix_editor_tap_session_20261204.md）"
# TF239-1..6 单点 python 对账（纯文本断言、无工具链依赖）。
TF239OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
text = rd("MomentEditorText.swift")
tview = rd("MomentEditorTextView.swift")
coord = rd("MomentEditorTextCoordinator.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
dcov = rd("MomentDiagCoverage.swift")
sel = rd("MomentBridgeScenariosWriteSelect.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# TF239-1..7 于 fix_editor_tap_session 机制
# 替换再改判：旁观识别器与意图门形态整组退
# 役（点按归 UIKit 原生、无应用代码），旧锁
# 的 handler 段提取与写入序/守卫诸项随之作
need("TF239-1 recognizer-gone",
     "installFocusTap" not in tview
     and "focusTapFired" not in tview
     and "handleFocusTap" not in tview)
# 改判（fix_ios_plain_tap_edit）：点按落焦单点恢复，QTP 锁新形态。
# 改判（fix_ios_caret_tap_position）：已聚焦亦显式移光标。
# 改判（2026-12-25 长按跳行）：verdict=move 旧字面
# 只在注释、决策行真值认 tap-place。
# 改判（259 系统单写者）：自研落焦写者整删，观测拍
# 记 tap-place writer=system，落焦/选区恒系统。
need("TF239-1 tap-focus-single-point",
     "handleEditTap" not in tview
     and "verdict=tap-place" in tview
     and "writer=system" in tview)
# TF239-2 仲裁否决形态：长按族 + 规则单点求
# 值（不在视图层重述编辑比较）。
# 改判（文本层原生化重构 S4，2026-12-05，
# R51）：否决形态随裁决面迁游程段级——形态
need("TF239-2 veto-form",
     "isEditingTextBlock(" not in runcoord
     and "EDIT sel run veto" not in runcoord
     and "shouldAllowSelectionPress" not in tview)
# TF239-3 点按路径无应用记行（EDIT tap focus
# 随识别器退役、两文件零残留）。
need("TF239-3 tap-line-gone",
     "EDIT tap focus" not in tview
     and "EDIT tap focus" not in text)
# TF239-4 判读面：claim 行 gate= 字段（恒开
# 见证）+ begin 见证行在位。
need("TF239-4 claim-gate-field",
     "gate=\\(tv.isSelectable" in text)
need("TF239-4 begin-witness",
     "EDIT focus begin" in coord)
# TF239-5 DiagCoverage 登记：tap 行登记已摘
# （计数 0）；begin 行 anchor + decision 双
# 登记（计数 ≥2）。
need("TF239-5 dcov-tap",
     dcov.count('"EDIT tap focus"') == 0)
need("TF239-5 dcov-begin",
     dcov.count('"EDIT focus begin"') >= 2)
# TF239-6 跨行场景仲裁不变量改读否决点回读
# （场景与产品机制同源、防再分叉）。
# 改判（文本层原生化重构 S5，2026-12-05，R51）：
# 桥景随新面重写——回读点自块面否决点（long-
need("TF239-6 scenario-single-source",
     "selGateWanted" not in sel
     and "observerPure" in sel
     and "shouldAllowSelectionPress" not in sel)
# TF239-7 全仓普查收口：跨块导航 navFocus 的
# 同步投递形态——意图先行 + 直投（目标恒就
# 绪、无开门调用），二序锁死。
nav = rd("MomentEditorModelNav.swift")
# 改判（文本层原生化重构 S1，2026-12-05，R51）：
# navFocus 由 private 放宽 internal（游程边缘
# 键共用落焦单点），取段锚随放宽形态改判（锁
# 的机制 = 意图先行 + 直投二序，判据不变）。
navseg = nav.split("func navFocus")[1] \
    .split("struct LineBox")[0] \
    if "func navFocus" in nav else ""
need("TF239-7 nav-readiness",
     "focusBlockId = unit.block.id" in navseg
     and "applySelGate" not in navseg
     and "becomeFirstResponder()" in navseg
     and navseg.index("focusBlockId = unit.block.id")
         < navseg.index("becomeFirstResponder()"))
# TF239-8..10 续锁（fix_editor_tap_session，
# 0.9.115 装机续证：tap/claim/gate 三段全通而
# begin 恒缺席；机制替换后本组锁新机制的时
# 序维与零残留——中途形态（翻转推迟投递）未
need("TF239-8 defer-gone",
     "EDIT focus defer" not in text
     and "focusClaimDeferred" not in text
     and "focusClaimDeferred" not in coord
     and "gateFlipped" not in text)
need("TF239-8 dcov-defer",
     dcov.count('"EDIT focus defer"') == 0)
# TF239-9 意图退役单点 = begin：MomentEditor-
# Text.swift 内 focusBlockId 清账只余耗尽定账
# 一处（成功异步清账与已持焦落点支清账清零的
# 负对照）；didBeginEditing 内含目标限定退役；
need("TF239-9 text-single-clear",
     text.count("ed.focusBlockId = nil") == 0
     and text.count("ed.focusClaimExhausted(") == 1)
beginseg = coord.split(
    "func textViewDidBeginEditing")[1] \
    .split("func textViewDidEndEditing")[0] \
    if "func textViewDidBeginEditing" in coord else ""
need("TF239-9 begin-retires",
     "focusBlockId == parent.block.id" in beginseg
     and "focusBlockId = nil" in beginseg)
need("TF239-9 nav-no-revoke",
     "revokePendingFocusRequest" not in navseg)
# TF239-10 装机景与判读面：新景注册在位、
# 景内以原生落焦等效序列（closestPosition
# 求落点）判读 begin、并回读仲裁否决点（驱
# 动不另造投递路径的构造锁）。
driver = rd("MomentBridgeUITestDriver.swift")
tapscen = rd("MomentBridgeUITestTapFocus.swift")
need("TF239-10 scenario-registered",
     '"editor_body_tap_focus"' in driver)
need("TF239-10 scenario-entry",
     "closestPosition" in tapscen
     and "EDIT focus begin" in tapscen
     and "handleFocusTap" not in tapscen)
need("TF239-10 scenario-arbitration",
     "observerPure(tv)" in tapscen)
if problems:
    print("TF239 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("TF239 OK")
PYEOF
)
if [ "$TF239OUT" = "TF239 OK" ]; then
  ok "TF239-1..10 正文点按落焦（识别器零残留+视图无落焦代码 / 仲裁否决经规则单点 / 点按无应用记行 / claim·begin 判读面 / tap 登记退役+begin 双登记 / 场景仲裁同源 / 跨块导航直投二序 / 推迟形态零残留 / 意图退役单点=begin+nav 同病清零 / 点按装机景原生序列+仲裁回读注册）"
else
  bad "TF239 正文点按落焦漂移：$TF239OUT"
fi

echo "[263] 背景底表派生订阅归属根治（fix_bg_sheet_remove_stale：0.9.114 真机实报——底表内移除图片后编辑页即时收敛（Diag EDIT bg image remove → BGAPPLY fid=- +7ms proven）、底表按钮布局冻结在有图态不回选择图片钮；定因 = 底表全部状态派生的唯一读点在 EditorView 计算属性内、求值于 body 的 GeometryReader 闭包子面，订阅归宿主而派生子面不随对象级失效重演算（同树对照：编辑页走宿主 Combine 命令式同步恒活、预览层自持 @StateObject 恒活；同族前科 [169] 合成面自持订阅失效、呈递两度改判终落命令式单点）；根治 = 底表本体抽为自持订阅的独立视图 BgSheetView（@ObservedObject editor/ui + LangStore 观察，与 EditorHeaderView 同形），派生与落值同归一视图；Diag 补 EDIT bgsheet derive 派生决策行（editor 模块 anchors/decision 双登记、diag:EDIT 桥检测在位）；r2 再根治（fix_bg_sheet_remove_stale_r2，0.9.115 装机实报迟一拍签名）：115 形态未根治——派生输入收口 BgSheetMirror（本体 @StateObject 自持、喂入与宿主背景链同规），本组三锁随机制改判、[244] 锁喂入纪律/呈报通道/桥场景）"
PANELS=MomentEditorViewPanels.swift
BGSRANGE=$(awk '/^struct BgSheetView: View \{/,/^}/' "$PANELS")
BGSMRANGE=$(awk '/^final class BgSheetMirror/,/^}/' "$PANELS")
# BGS239-1 改判（r2，R51）：订阅归属由「本体自持 @ObservedObject editor」
# 改判为「本体自持@StateObject 镜像 + editor 退纯引用」——115形态装机实证迟一拍未根治，
# 旧期望随根治同批
if census @f "$PANELS" 'struct BgSheetView: View' P 'BgSheetView(editor: editor, ui: ui)' P @t BGSRANGE \
   "$BGSRANGE" '@StateObject private var mirror: BgSheetMirror' P 'let editor: EditorModel' P \
   '@ObservedObject var ui: EditorView.EditorUI' P '@EnvironmentObject private var langStore: LangStore' P; then
  ok "BGS239-1 底表派生输入收口自持镜像（editor 退纯引用 + ui/LangStore 观察不变）"
else
  bad "BGS239-1 底表镜像订阅归属漂移"
fi
# BGS239-2 改判（r2）：派生读点作用域由「全数在本体内」改判为「本体段 editor 两值直读清零 +
# 模型读点全数收口镜像类」（负面对照：本体任一派生回直读 editor 两值即红——那正
BGS_IN_FID=$(printf '%s' "$BGSRANGE" | grep -c 'editor\.bgImageFileId')
BGS_IN_COL=$(printf '%s' "$BGSRANGE" | grep -c 'editor\.bgColor')
BGS_MIR_FID=$(printf '%s' "$BGSMRANGE" | grep -c 'editor\.bgImageFileId')
BGS_MIR_COL=$(printf '%s' "$BGSMRANGE" | grep -c 'editor\.bgColor')
if census @t BGSRANGE "$BGSRANGE" 'if let bgFid = mirror.bgImageFileId' P 'mirror.bgColor == hex' P \
   && [ "$BGS_IN_FID" = 0 ] && [ "$BGS_IN_COL" = 0 ] && [ "$BGS_MIR_FID" -ge 3 ] && [ "$BGS_MIR_COL" -ge 3 ]; then
  ok "BGS239-2 底表派生只读镜像（本体直读清零、模型读面收口镜像类）"
else
  bad "BGS239-2 底表派生读面漂移（body fid=$BGS_IN_FID col=$BGS_IN_COL mir fid=$BGS_MIR_FID col=$BGS_MIR_COL）"
fi
# BGS239-3 改判（r2）：derive 记行双钩改挂镜像两值；DiagCoverage 双登记不变。
if census @f "$PANELS" 'EDIT bgsheet derive fid=' P 'onChange(of: mirror.bgImageFileId)' P \
   'onChange(of: mirror.bgColor)' P \
   && [ "$(cntF '"EDIT bgsheet derive"' MomentDiagCoverage.swift)" -eq $(( $(cntF '"EDIT bgsheet derive", "avatar press attach failed"' MomentDiagCoverage.swift) + $(grep -cE '^\s*"EDIT bgsheet derive",$' MomentDiagCoverage.swift) )) ]; then
  ok "BGS239-3 底表派生 Diag 决策行（derive 记行改读镜像 + 镜像双钩 + 覆盖表双登记）"
else
  bad "BGS239-3 底表派生 Diag 覆盖漂移"
fi
echo "[240] 多选静态对账（fix_gate_static_coverage_20261204 迁出：MS218-1..10 自 [218] 列表多选组整段迁入——原组含 MS218-11 宿主实跑、整号归静态段抽取器 TREE 类，静态对账只在组版冒烟第 4 步才跑，0.9.115 冒烟首轮 MS218-8 总遍数过期（186≠187 实测）即此漏、合流门拦不住；迁出后本组入静态段、合流前本地门禁可拦，判据逐字不变（仅 ok 行显示文案 9 键→8 键、184 遍→187 遍随实值更正、116 合流树再实测 189 遍）、全量 verify 仍按组序跑本组；MS218-11 宿主实跑保留于 [218]（冒烟第 4 步全量 verify），口径不变）"
# MS218-1..10 单点 python 对账（负对照：首页导出若构造 EditorModel、批量删除若绕开登记核心、
# 合并若共用一套底、网格菜单若与长按同挂无条件——对应子项即红）。
MS218OUT=$(python3 - "$SH" <<'PYEOF'
import json, re, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
ctx = rd("MomentExportContext.swift")
emodel = rd("MomentEditorModel.swift") \
    + rd("MomentEditorModelDragExport.swift")
multi = rd("MomentHomeMultiSelect.swift") + rd("MomentMultiSelectStore.swift") + rd("MomentHomeGridSwipe.swift")  # SZ216 拆分合读
core = rd("MomentMultiExportCore.swift")
home = rd("MomentHome.swift")
grid = rd("MomentHomeGridView.swift") + rd("MomentHomeGrid.swift")  # SZ216 拆分合读
rows = rd("MomentHomeListRows.swift") + rd("MomentHomeMultiSelect.swift")
dele = rd("MomentLibraryDeletion.swift")
lib = rd("MomentLibrary.swift")
html = rd("MomentExportHtml.swift")
cover = rd("MomentDiagCoverage.swift")
scen = rd("MomentBridgeScenarios.swift")
scenClean = rd("MomentBridgeScenariosCleanup.swift")
scenWrite = rd("MomentBridgeScenariosWrite.swift")
scenDel = rd("MomentBridgeScenariosWriteDelete.swift")
sh = rd(sys.argv[1])
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# MS218-1 上下文双入口同体：Input 单点 + 两
# build 入口 + 派生单点（twoPane/columnBoundary/
# wordCount 静态化且 init/实例面转调）
need("MS218-1 input", "struct Input" in ctx
     and ctx.count("build(input: Input(") == 2
     and "build(memo:" in ctx)
need("MS218-1 derive", "static func twoPaneIndependent" in emodel
     and "static func columnBoundary" in emodel
     and "Self.twoPaneIndependent(for: item)" in emodel)
need("MS218-1 no-editor-ctor", "EditorModel(" not in multi)
# MS218-2 多选状态与呈现接线
for tok in ["final class MultiSelectStore",
            "@Published var active",
            "@Published var selection",
            "var multiSelectBar",
            "func runMultiExport",
            "func multiDelete",
            "MultiExportCore.dedupeFileNames",
            "ExportHtml.mergedDocument",
            "MultiExportCore.zipData"]:
    need("MS218-2 multi:" + tok, tok in multi)
need("MS218-2 home-store",
     "@StateObject var multiSelect = MultiSelectStore()" in home)
for tok in ['"multiDelete"', '"multiExit"',
            '"multiExportZip"', '"multiExportMerge"',
            '"multiActive"', '"multiCount"',
            '"multiManifest"']:
    need("MS218-2 home.view:" + tok, tok in home)
for tok in ['"multiSelect"', '"multiSelected"',
            '"multiActive"']:
    need("MS218-2 home.row:" + tok, tok in rows)
# MS218-3 批量删除单点：登记核心三调用点
# （softRemove/removeSilently/softRemoveBatch）
# + 撤销组声明与整组恢复 + toast 组分支
need("MS218-3 stage-calls",
     dele.count("stagePendingDeletion(")
     == dele.count("private func stagePendingDeletion(")
     + dele.count("guard let staged = stagePendingDeletion(item)")
     + dele.count("if stagePendingDeletion(item) != nil"))
need("MS218-3 batch", "func softRemoveBatch" in dele
     and "func restoreUndoToastGroup" in dele
     and "undoToastGroup = stagedIds" in dele)
need("MS218-3 group-decl", "var undoToastGroup" in lib)
need("MS218-3 toast-branch",
     "restoreUndoToastGroup()" in rows
     and "list.deleted_toast_n" in rows)
need("MS218-3 group-clear",
     dele.count("undoToastGroup = []") >= 3)
# MS218-4 合并文档逐篇分段：section + 本篇底
# 色 + 分页 + 单篇正文单点不分叉
need("MS218-4 merged", "func mergedDocument" in html
     and "moment-export-section" in html
     and "page-break-before:always" in html
     and "sectionCSS" in html)
need("MS218-4 body-single",
     html.count("bodyContent(ctx:") >= 2)
# MS218-5 交互令牌：长按 0.45 双修饰器 + 按下
# 弹簧 0.22 + 栏弹簧经 body 作用域 + 勾选圈过
# 渡 + 计数 numericText + 按压样式 + 零裸 hex
need("MS218-5 longpress",
     multi.count("minimumDuration: 0.45") == 2)
need("MS218-5 press-spring",
     multi.count("response: 0.22") >= 2
     and "MultiCheckCircle" in multi
     and ".combined(with: .opacity)" in multi)
need("MS218-5 bar-motion",
     "contentTransition(.numericText())" in multi
     and multi.count("CardPressStyle()") >= 3
     and "value: multiSelect.active" in home)
need("MS218-5 no-raw-hex",
     not re.search(r"#[0-9a-fA-F]{6}\b", multi))
# MS218-5b 勾选框改位（impl_multiselect_check_
# left_20261203，用户 2026-12-03 16:09 改判）：
# 回收页形态单点（20 号 Icons.circle/实心填、
# 无底盘）+ 双尾左让位 32（框 20 + 间隙 12）
# 负对照：右上 overlay 与旧未选图标零残留。
need("MS218-5b check-form",
     "Icons.circle" in multi
     and "size: 20" in multi
     and "Icons.checkmarkCircle)" not in multi)
need("MS218-5b inset-32",
     multi.count(
       ".padding(.leading, store.active ? 32 : 0)")
     == 2)
need("MS218-5b overlay-leading",
     multi.count(".overlay(alignment: .leading)")
     == 2
     and ".topTrailing" not in multi)
need("MS218-5b inset-anim",
     multi.count("value: store.active") >= 2)
# MS218-6 手势仲裁（线 V 改判：网格长按菜单
# 退役，左滑揭示+长按多选与 List 同口径）+
# 行尾/网格尾收口修饰器（原位零残留）
need("MS218-6 grid-swipe-arbitration",
     ".contextMenu" not in multi
     and "UIPanGestureRecognizer(" in multi
     and "gridRevealId" in multi
     and "minimumDuration: 0.45" in multi)
need("MS218-6 tails", "MultiListRowTail(" in grid
     and "MultiGridCardTail(" in grid
     and ".swipeActions" not in grid
     and ".contextMenu" not in grid)
# MS218-7 五语新键 8 × 5（改判：action.done
# 自始无消费面——多选退出走 action.cancel，
# 该键与 i18n 僵尸普查相冲，本批删键并同步
# 本表，9→8）
keys = ["action.export",
        "list.multi_selected_n", "list.multi_package",
        "list.multi_zip", "list.multi_zip_detail",
        "list.multi_merge", "list.multi_merge_detail",
        "list.deleted_toast_n"]
for code in ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]:
    pack = json.load(open("../../web/lang/%s.json" % code,
                          encoding="utf-8"))
    miss = [k for k in keys if k not in pack]
    need("MS218-7 lang:" + code, not miss)
# MS218-8 构建接线：总遍数 + 两 primary + 链
# 接行两 .o（2026-12-03 合流批改判：总遍数
# 176→178——血统对账：基 173 + 跨栏 +2 + 多选
# +2 + 量测 +1 = 178，构建产物实测一致；
# 2026-12-09 合流三新文件入册各增一遍：203→206；第五合流 DragLift
# primary 补登 + SZ216 拆 RunPaste/WidthCappedLayout 入册：206→209；
# 第六合流 MdFace/IOS27 入册各增一遍 + AppIntents const-values 抽取遍：209→212；子页大屏批 SubpageLayout 入册 + DuoRail 补登：212→214；SZ216 拆 MomentEditorHeaderCapsule 入册增一遍：214→215；2026-12-12 四支合流 MomentSimNext 入册：215→216。
need("MS218-8 passes",
     sh.count("swift-frontend -frontend -c")
     >= sh.count("MomentApp.swift") > 0)  # 相对锁：编译遍不少于全遍入参文件数（SZ216-2/3 集合锁守完整）
need("MS218-8 primary-multi",
     sh.count('-primary-file "$HERE/MomentHomeMultiSelect.swift"') == 1)
need("MS218-8 primary-core",
     sh.count('-primary-file "$HERE/MomentMultiExportCore.swift"') == 1)
need("MS218-8 link", '"$OUT/home_multiselect.o"' in sh
     and '"$OUT/multi_export_core.o"' in sh)
# MS218-9 场景注册三点 + Diag 认领
for tok in ['"multiselect_export"', '"multiselect_delete"']:
    need("MS218-9 desc:" + tok, tok in scen)
    need("MS218-9 steps:" + tok, tok in scenClean)
scenSel = rd("MomentBridgeScenariosWriteSelect.swift")
need("MS218-9 exp-steps", "multiselectExportSteps" in scenWrite
     and "panelMergeExportStep" in scenWrite
     and "share_shown" in scenSel
     and "merge_manifest_exact" in scenSel
     and "section_bg_and_title" in scenWrite)
need("MS218-9 del-steps", "multiselectDeleteSteps" in scenDel
     and "undo_group_exact" in scenDel
     and "restored_count_2" in scenDel)
need("MS218-9 coverage",
     "MomentHomeMultiSelect.swift" in cover
     and "MomentMultiExportCore.swift" in cover
     and "APP multi enter" in cover
     and "批量软删提交" in cover)
# MS218-10 纯核心三面在位（Phase 3 A3 去重/合并
# + A6 ZIP 写出下沉 core，皆 FFI 适配；锁接线 +
# 旧 splitExt/本地 ZIP 写出/CRC 表零残留，ZIP
# 行为由 core zip_store 单测 + FFI 契约测守）
for tok in ["func zipData", "func dedupeFileNames",
            "func mergedMarkdown",
            "dedupeFilenamesJson", "mergedMarkdownJson",
            "buildZip("]:
    need("MS218-10 core:" + tok, tok in core)
need("MS218-10 no-local-split", "func splitExt" not in core)
need("MS218-10 no-local-zip",
     "func crc32" not in core
     and "ZIP-CORE" not in core
     and "0x0403_4b50" not in core)
if problems:
    print("MS218 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("MS218 OK")
PYEOF
)
if [ "$MS218OUT" = "MS218 OK" ]; then
  ok "MS218-1..10 多选静态对账（双入口单点/状态接线/批量删除单点/合并分段/交互令牌/手势仲裁/五语 8 键/构建 191 遍/场景注册/纯核心在位）"
else
  bad "MS218 多选静态漂移：$MS218OUT"
fi

echo "[241] 量测口径静态锁（fix_gate_static_coverage_20261204 迁出：ML218-1..3 自 [218] 原生量测口径统一组整段迁入——该段纯源码扫描（埋点存在性与记行形态），原被同号 [218] 他段（多选/搜索/跨栏/回收）的宿主实跑拖入 TREE 类；迁出后入静态段，子检号 ML218-* 与判据逐字不变、全量 verify 仍按组序跑本组；数值面仍由桥实跑判读，不在本组）"
# ML218-1 首块可见埋点链：模型戳字段 + 记点函数 + 转场宿主 TRANSITION 行 firstblock 段（改指沿革：
# [216] 体量锁拆分 fix_sz216_split_20261205 后记点函数随 CREATE 计时面（全仓恰一发点，负对照）+
# 编辑器两处块行渲
if census @f MomentEditorModel.swift 'var traceFirstBlock: CFAbsoluteTime = 0' P @f \
   MomentEditorModelTrace.swift 'func noteFirstBlockVisible()' P @f MomentEditorTransitionHost.swift \
   'firstblock=\\(rel(ed.traceFirstBlock))' P @f MomentEditorViewContent.swift \
   'editor.noteFirstBlockVisible()' P \
   && [ "$(cntF 'editor.noteFirstBlockVisible()' MomentEditorViewContent.swift)" -eq 2 ] \
   && [ "$(grep -hF 'firstblock=\(rel' *.swift | wc -l | tr -d ' ')" = 1 ]; then
  ok "ML218-1 首块可见同口径埋点（模型戳 + TRANSITION firstblock 段恰一发点 + 两渲染点记点；线 BU2 移除 perf 量测景后产品埋点链为面）"
else
  bad "ML218-1 首块可见埋点链漂移"
fi
# ML218-2 输入延迟量测面：INPUTLAT 行形态（id/n/avg/p95/max，恰一发点文件，负对照）+ DisplayLink
# 呈现帧口径 + Coordinator 三接点（变更记点/失焦 flush/析构收口）。
if census @f MomentInputLatency.swift '"INPUTLAT id=\\(memoId) n=\\(n) "' P \
   'avg=\\(f1(avg))ms p95=\\(f1(p95))ms' P 'max=\\(f1(mx))ms' P 'link.targetTimestamp' P \
   && [ "$(grep -lF '"INPUTLAT id=\(memoId)' *.swift | wc -l | tr -d ' ')" = 1 ]  && has 'inputMeter.noteChange(' MomentEditorTextCoordinator.swift  && has 'inputMeter.flush()' MomentEditorTextCoordinator.swift  && has 'inputMeter.invalidate()' MomentEditorTextCoordinator.swift; then
  ok "ML218-2 输入延迟量测面（INPUTLAT 行形态 + 呈现帧口径 + Coordinator 三接点）"
else
  bad "ML218-2 输入延迟量测面漂移"
fi
# ML218-3 桥侧可读：两共享解析器 + 两工具本体 + 两分发 case（清单名/哈希由 B16-3/15/24 锁，
# 本条锁解析与分发实体在位）。
if census @f MomentBridgeScenariosTools.swift 'enum BridgeTransitionParser' P 'enum BridgeInputLatParser' P \
   'static func openSettle(' P 'static func inputLatency(' P @f MomentBridgeTools.swift \
   'case "metrics_open_settle":' P 'case "metrics_input_latency":' P; then
  ok "ML218-3 桥量测读面（TRANSITION/INPUTLAT 双解析器 + metrics_open_settle/metrics_input_latency 分发）"
else
  bad "ML218-3 桥量测读面漂移"
fi

echo "[242] 构建脚本拼接语法（fix_gate_static_coverage_20261204，0.9.114 组版留账①：10-tail 链接清单误字致引号奇偶错位、尾段语法断裂，静态门不覆盖构建脚本语法、唯真实构建可判；本组对构建合读面 $SH——build-app2.sh 编排入口 + build-app2.d 全分段按源序拼接、与构建本体同面——跑 bash -n，拼接产物语法断裂在合流门即红）"
# BS242-1 拼接产物 bash -n（负对照：任一分段引号奇偶错位/关键字未闭合 → 拼接面语法错即红）。
BS242ERR=$(mktemp /tmp/bs242_err.XXXXXX)
if bash -n "$SH" 2>"$BS242ERR"; then
  ok "BS242-1 构建拼接语法（build-app2 合读面 bash -n 通过）"
else
  bad "BS242-1 构建拼接语法断裂：$(head -1 "$BS242ERR")"
fi
rm -f "$BS242ERR"

echo "[243] 跨文件 private 作用域（fix_gate_static_coverage_20261204，0.9.114 组版留账②：文件拆分后 private 声明被他文件引用——DocFrame 拆分后 private 未随口径改 internal、ProbeBg/Pdf 跨文件共用面随迁改 internal 两例，静态门不覆盖跨文件作用域、唯真实构建可判；本组三规则静态普查：PV243-1 顶层 private 类型（全仓同名声明恰一）被他文件引用；PV243-2 顶层 private 自由函数/变量同上（点号成员引用不计）；PV243-3 同型跨文件 private 成员——类型声明恰居一文件、函数按参数标签集区分重载——被同型他文件块内裸引用或 T.name 限定引用命中；任一命中即红，覆盖面与盲区见报告 fix_gate_static_coverage_20261204）"
# PV243-1..3 单点 python 普查（负对照：任一private 声明被他文件引用——对应规则即红）。
PV243OUT=$(python3 - <<'PYEOF'
#!/usr/bin/env python3
# PV243 prototype v4: rules 1+2 (depth-0) + rule 3 (unique-type members,
# functions keyed by argument labels; word-set prefilter for speed).
import re, sys, glob, os

D = "."
files = sorted(glob.glob(os.path.join(D, "*.swift")))

BLOCK_COMMENT = re.compile(r'/\*.*?\*/', re.S)
LINE_COMMENT = re.compile(r'//[^\n]*')
ML_STRING = re.compile(r'"""(?:\\.|[^\\])*?"""', re.S)
STRING = re.compile(r'"(?:\\.|[^"\\\n])*"')

def strip(src):
    src = BLOCK_COMMENT.sub(' ', src)
    src = ML_STRING.sub('""', src)
    src = STRING.sub('""', src)
    src = LINE_COMMENT.sub('', src)
    return src

DECLKW = r'(?:class|struct|enum|protocol|actor|func|var|let|typealias)'
PRIV_DECL = re.compile(r'\b(?:private|fileprivate)\s+(?:(?:final|static|class|lazy|weak|override|mutating|nonmutating|convenience|required)\s+)*(' + DECLKW + r')\s+([A-Za-z_][A-Za-z0-9_]*)')
ANY_DECL = re.compile(r'\b' + DECLKW + r'\s+([A-Za-z_][A-Za-z0-9_]*)')
TYPE_DECL = re.compile(r'\b(?:class|struct|enum|protocol|actor)\s+([A-Za-z_][A-Za-z0-9_]*)')
EXT_HEAD = re.compile(r'\b(private\s+)?extension\s+([A-Za-z_][A-Za-z0-9_.]*)')
WORD = re.compile(r'[A-Za-z_][A-Za-z0-9_]*')

texts, lines_of, depth_of, words_in = {}, {}, {}, {}
for f in files:
    t = strip(open(f, encoding="utf-8").read())
    texts[f] = t
    ls = t.split("\n")
    lines_of[f] = ls
    words_in[f] = set(WORD.findall(t))
    ds = []; d = 0
    for ln in ls:
        ds.append(d)
        d += ln.count("{") - ln.count("}")
    depth_of[f] = ds

any_decl, type_decl_files = {}, {}
for f, ls in lines_of.items():
    base = os.path.basename(f)
    for ln in ls:
        for m in ANY_DECL.finditer(ln):
            any_decl.setdefault(m.group(1), set()).add(base)
        for m in TYPE_DECL.finditer(ln):
            type_decl_files.setdefault(m.group(1), set()).add(base)

problems = []
n1 = n2 = 0
for f, ls in lines_of.items():
    base = os.path.basename(f)
    for i, ln in enumerate(ls):
        if depth_of[f][i] != 0:
            continue
        for m in PRIV_DECL.finditer(ln):
            kw, name = m.group(1), m.group(2)
            if len(any_decl.get(name, set())) != 1:
                continue
            is_type = kw in ("class", "struct", "enum", "protocol", "actor", "typealias")
            if is_type: n1 += 1
            else: n2 += 1
            pat = re.compile(r'\b' + re.escape(name) + r'\b')
            for g, gt in texts.items():
                gb = os.path.basename(g)
                if gb == base or name not in words_in[g]:
                    continue
                for mm in pat.finditer(gt):
                    if not is_type and mm.start() > 0 and gt[mm.start()-1] == '.':
                        continue
                    problems.append("PV243-%d %s: private %s in %s, referenced in %s"
                                    % (1 if is_type else 2, name, kw, base, gb))
                    break

def blocks_of(t):
    spans = []
    for m in EXT_HEAD.finditer(t):
        b = t.find("{", m.end())
        if b < 0: continue
        depth = 1; j = b + 1
        while j < len(t) and depth:
            if t[j] == "{": depth += 1
            elif t[j] == "}": depth -= 1
            j += 1
        spans.append((m.group(2).split(".")[-1], b, j, bool(m.group(1))))
    for m in TYPE_DECL.finditer(t):
        b = t.find("{", m.end())
        if b < 0: continue
        depth = 1; j = b + 1
        while j < len(t) and depth:
            if t[j] == "{": depth += 1
            elif t[j] == "}": depth -= 1
            j += 1
        spans.append((m.group(1), b, j, False))
    return spans

def labels_of(t, pos):
    """pos just after 'name'; if next non-space is '(', parse arg labels."""
    i = pos
    while i < len(t) and t[i] in " \t\n": i += 1
    if i >= len(t) or t[i] != "(":
        return None
    depth = 1; j = i + 1; start = j
    while j < len(t) and depth:
        if t[j] == "(": depth += 1
        elif t[j] == ")": depth -= 1
        j += 1
    inner = t[start:j-1]
    if not inner.strip():
        return ()
    labels = []
    d = 0; cur = ""
    parts = []
    for ch in inner:
        if ch in "([<": d += 1
        elif ch in ")]>": d -= 1
        if ch == "," and d == 0:
            parts.append(cur); cur = ""
        else:
            cur += ch
    parts.append(cur)
    for p in parts:
        p = p.strip()
        mm = re.match(r'(?:@\w+\s+)?([A-Za-z_][A-Za-z0-9_]*|_)\s*:', p)
        if mm: labels.append(mm.group(1))
        else:
            mm2 = re.match(r'([A-Za-z_][A-Za-z0-9_]*|_)', p)
            labels.append(mm2.group(1) if mm2 else "?")
    return tuple(labels)

type_blocks = {f: blocks_of(t) for f, t in texts.items()}
FUNC_DECL = re.compile(r'\bfunc\s+([A-Za-z_][A-Za-z0-9_]*)')
VAR_DECL = re.compile(r'\b(?:var|let)\s+([A-Za-z_][A-Za-z0-9_]*)')
# member keys: (type, kind, name, labels) -> (priv_files, all_files)
memb = {}
for f, bl in type_blocks.items():
    base = os.path.basename(f)
    for (tn, s, e, pext) in bl:
        body = texts[f][s:e]
        for m in FUNC_DECL.finditer(body):
            lab = labels_of(body, m.end())
            key = (tn, "func", m.group(1), lab)
            memb.setdefault(key, (set(), set()))[1].add(base)
        for m in VAR_DECL.finditer(body):
            key = (tn, "var", m.group(1), None)
            memb.setdefault(key, (set(), set()))[1].add(base)
        if pext:
            for m in FUNC_DECL.finditer(body):
                lab = labels_of(body, m.end())
                memb.setdefault((tn, "func", m.group(1), lab), (set(), set()))[0].add(base)
            for m in VAR_DECL.finditer(body):
                memb.setdefault((tn, "var", m.group(1), None), (set(), set()))[0].add(base)
        for m in PRIV_DECL.finditer(body):
            if m.group(1) == "func":
                lab = labels_of(body, m.end())
                memb.setdefault((tn, "func", m.group(2), lab), (set(), set()))[0].add(base)
            elif m.group(1) in ("var", "let"):
                memb.setdefault((tn, "var", m.group(2), None), (set(), set()))[0].add(base)

n3 = 0
for (tn, kind, name, lab), (pfiles, afiles) in sorted(memb.items()):
    if not pfiles or pfiles != afiles:
        continue
    if len(type_decl_files.get(tn, set())) != 1:
        continue
    n3 += 1
    for f, bl in type_blocks.items():
        base = os.path.basename(f)
        if base in pfiles or name not in words_in[f]:
            continue
        t = texts[f]
        hit = False
        if kind == "func":
            # qualified call T.name(labels...) anywhere in file
            for m in re.finditer(r'\b' + re.escape(tn) + r'\.' + re.escape(name) + r'\b', t):
                if labels_of(t, m.end()) == lab:
                    hit = True; break
            if not hit:
                for (tn2, s, e, pext) in bl:
                    if tn2 != tn: continue
                    body = t[s:e]
                    for m in re.finditer(r'(?<![A-Za-z0-9_.])' + re.escape(name) + r'\b', body):
                        if labels_of(body, m.end()) == lab:
                            hit = True; break
                    if hit: break
        else:
            for (tn2, s, e, pext) in bl:
                # 点号成员引用（editor.mdBranch）非裸引用，不计
                if tn2 == tn and re.search(r'(?<![A-Za-z0-9_.])' + re.escape(name) + r'\b', t[s:e]):
                    hit = True; break
            if not hit and re.search(r'\b' + re.escape(tn) + r'\.' + re.escape(name) + r'\b', t):
                hit = True
        if hit:
            problems.append("PV243-3 %s.%s%s: private member in %s, referenced in %s"
                            % (tn, name, lab if lab is not None else "",
                               sorted(pfiles), base))

if problems:
    print("PV243 FAIL: " + "; ".join(problems[:6]))
    sys.exit(1)
print("PV243 OK")
PYEOF
)
if [ "$PV243OUT" = "PV243 OK" ]; then
  ok "PV243-1..3 跨文件 private 作用域（顶层类型/自由符号/同型成员三规则普查零命中）"
else
  bad "PV243 跨文件 private 作用域漂移：$PV243OUT"
fi
echo "[244] 背景底表镜像喂入纪律 + 呈报通道 + 桥场景登记（fix_bg_sheet_remove_stale_r2，116 合流改判：组号原 [240] 与门禁治理线迁出组撞号、本组合流树改判为 [244]、子检号 BGS244-* 判据不变：锁「状态变更后同拍派生即呈现」的机制——镜像喂入与宿主背景链 armBgChangeSync 同规：Publishers.Merge 订阅两发布者、sink 只置合并门不直读发射值、跳下一主轮转回读模型现值、相等守卫防无谓发布；呈报通道 bgSheetPresentedBranch 为非 @Published 量测通道（menuPanelFrame 同纪律）、只由 BgSheetView 更新落定点回写，驱动据此分判派生未达/呈现未随；驱动面 editor.bgSheet（open 与菜单同两写、removeImage 与移除钮同模型单点）+ 场景 bg_sheet_remove_refresh 双登记为桥侧收口路径）"
# BGS244-1 镜像喂入纪律四件在位（负面对照：sink 内直读发射值/同步回填即回 0.9.87 旧病，本条锁 Merge
# + 下轮转 + 现值回读 + 守卫）。
if census @f "$PANELS" 'Publishers.Merge(' P 'editor.$bgColor.map { _ in () }' P \
   'editor.$bgImageFileId.map { _ in () }' P @t BGSMRANGE "$BGSMRANGE" 'DispatchQueue.main.async' P \
   'if self.bgColor != editor.bgColor' P 'if self.bgImageFileId' P; then
  ok "BGS244-1 镜像喂入纪律（Merge 订阅 + 下轮转现值回读 + 相等守卫）"
else
  bad "BGS244-1 镜像喂入纪律漂移"
fi
# BGS244-2 呈报通道：非发布形声明 + 本体回写在位（负面对照：通道改 @Published 即引入回写重演算环、
# 本条先红）。
if census @f MomentEditorUI.swift 'var bgSheetPresentedBranch: String = ""' P \
   '@Published var bgSheetPresentedBranch' A @t BGSRANGE "$BGSRANGE" 'ui.bgSheetPresentedBranch =' P; then
  ok "BGS244-2 呈报通道非发布形 + 底表本体回写在位"
else
  bad "BGS244-2 呈报通道形态漂移"
fi
# BGS244-3 驱动面 + 场景双登记（收口证据的桥侧路径存在性；场景本体步序见报告）。
if census @f MomentEditorView.swift 'id: "editor.bgSheet"' P '"removeImage": { _ in' P @f \
   MomentBridgeUITestDriver.swift 'name: "bg_sheet_remove_refresh"' P @f MomentBridgeUITestBgSheet.swift \
   'enum UITestScenarioBgSheetRemove' P 'bgs_flip_first' P; then
  ok "BGS244-3 驱动面 editor.bgSheet + 移除刷新场景双登记在位"
else
  bad "BGS244-3 驱动面/场景登记漂移"
fi

# （退役存根：无断言。）
echo

echo "[245] 列表面标签检测路补齐（fix_hashtag_list_surface_20261204，0.9.116 装机用户实报「#标签不在首页列表面出现」：通读定性——派生（MemoItem.tags 段落首子扫描）与两呈现点（squareTags/titleRow）代码全链在位、与 Web 同口径，断点不在代码缺失而在检测路缺失：桥读面 memoSummary 无 tags 字段、home.row 注册面无 tags 状态键、派生零标签的非事件无 Diag 记行——装机无从判读派生真值、故障只能靠肉眼。本组锁检测路三件 + 桥景登记 + 派生单点负对照；呈现本体与扫描口径逐字不动，行为判读归桥景 home_card_tags 与装机 Diag）"
# HT245-1 桥读面 tags 字段（源 = 落盘态视图的MemoItem.tags 同点，非第二扫描）。
if census @f MomentBridgeReadTools.swift '"tags": item.tags' P; then
  ok "HT245-1 memoSummary tags 字段在位（派生单点同源）"
else
  bad "HT245-1 memoSummary tags 字段缺失"
fi
# HT245-2 行面 tags 状态键（与卡 body 同一派生缓存 HomeCardDerivations.tags）。
if census @f MomentHomeListRows.swift '"tags": {' P '.tagsJoined(' P @f MomentHomePerf.swift \
   'func tagsJoined' P; then
  ok "HT245-2 home.row tags 状态键在位（派生缓存同源）"
else
  bad "HT245-2 home.row tags 状态键缺失"
fi
# HT245-3 派生非事件 Diag 行 + 覆盖登记三件（anchors/decision/readout）。
if census @f MomentHomePerf.swift 'HOME tagscan memo=' P @f MomentDiagCoverage.swift '"HOME tagscan"' P \
   '"home.row#tags"' P; then
  ok "HT245-3 HOME tagscan 非事件记行 + 覆盖登记在位"
else
  bad "HT245-3 tagscan 记行/登记缺失"
fi
# HT245-4 桥景 + 夹具登记（场景普查 want 集同批已在 [25] B25-U4a-1 增 home_card_tags）。
if census @f MomentBridgeUITestDriver.swift 'name: "home_card_tags"' P @f MomentBridgeUITestHome.swift \
   'enum UITestScenarioHomeCardTags' P @f MomentBridgeUITestFixture.swift 'case tags' P 'case .tags:' P; then
  ok "HT245-4 home_card_tags 景 + .tags 夹具双登记在位"
else
  bad "HT245-4 景/夹具登记缺失"
fi
# HT245-5 派生单点负对照：首页族内标签派生定义恰一（MemoItem.tags），
# 检测路三件只消费不另起扫描（第二扫描出现即红）。
if census @f "$HOMEALL" 'var tags: \[String\]' =1; then
  ok "HT245-5 标签派生单点（首页族定义恰一）"
else
  bad "HT245-5 标签派生定义数漂移"
fi

echo "[245b] 标签全链根治（fix_hashtag_fullchain_20261204，用户 22:21 升级口径：映射异常全面排查、四维逐维落码——派生取材对 run 分段不敏感 + IME 组字提交成形触发 + 整段单标签桥景 + 覆盖登记）"
# HT245-6 派生取材修复：tags 扫描基面 = 段落行内纯文本（paraPlainTexts），tagscan 非事件记行同基面；
# 摘要取材（paraFirstTexts）保持不动（负对照：summary 仍走 firstParaText 面）。
if census @f MomentHomeDerive.swift 'var paraPlainTexts' P 'paraPlainTexts.joined' P \
   'func summary(isImage: Bool)' P @f MomentHomePerf.swift 'view.paraPlainTexts' P; then
  ok "HT245-6 派生取材=段落行内纯文本（分段不敏感）+ tagscan 同基面"
else
  bad "HT245-6 派生取材/tagscan 基面漂移"
fi
# HT245-7 IME 组字提交成形触发（轮4改判：刷新单点 InlineDerive.repaint）：组字在途旗 +提交拍涂装刷新 + commit-form
# 记行三件同在协调器（触发单点、非呈现层补丁）。
if census @f MomentEditorTextCoordinator.swift 'var wasComposing' P 'EDIT hashtag commit-form' P \
   'InlineDerive.repaint(' P; then
  ok "HT245-7 组字提交成形触发单点在位（旗+刷新+记行）"
else
  bad "HT245-7 组字提交成形触发缺失/漂移"
fi
# HT245-8 整段单标签形态并入 home_card_tags（线 BU2 合并原 tagonly 景）：
# .tags 夹具含 run 分段三变体 + 期望集三面同值；tagonly 独立登记零残留（负对照）。
if census @f MomentBridgeUITestDriver.swift 'name: "home_card_tags"' P 'home_card_tagonly' A \
   @f MomentBridgeUITestFixture.swift \
   '"独行"' P '"#远"' P '"#空首"' P @f MomentBridgeUITestHome.swift \
   'let want = \["独行", "远方", "空首"\]' P; then
  ok "HT245-8 整段单标签三变体并入 home_card_tags 夹具+期望集在位"
else
  bad "HT245-8 合并夹具/期望集登记缺失或 tagonly 残留"
fi
# HT245-9 覆盖登记：commit-form 决策行 + home_card_tags 场景入 DiagCoverage（红线 9 可审计面）。
if census @f MomentDiagCoverage.swift '"EDIT hashtag commit-form"' P 'scenario:home_card_tags' P @f \
   MomentBridgeUITestHashtag.swift 'ime commit forms tag' P 'ime commit plain no tag' P; then
  ok "HT245-9 commit-form/home_card_tags 覆盖登记 + IME 双步在位"
else
  bad "HT245-9 覆盖登记/IME 场景步缺失"
fi

echo "[245c] 回车成形触发收敛（fix_hashtag_enter_form_20261205，0.9.117 装机桥验 hashtag_pill_roundtrip 步 3 红复盘：双断点——量法断点 = 场景以 UITextInput insertText 键入回车，而 insertText 直写文本存储绕过 shouldChangeTextIn（0.9.76 真机计数器实证、UndoRedo 驱动件头注在案），回车永不达拆块支、换行原生落字进模型（步 3 actual 正文 = 带换行的整串为决定性证据）；产品断点 = BlockTextView.updateUIView 重载门的 versionChanged 只放宽第一响应者条件、未入触发析取，块末拆块（源块文本不变）时源块整串重建永不触发、成形被推迟到焦点迁走后的 blur 刷新副作用而非同拍。根治 = 重载门触发析取并入 versionChanged（其定义注的既定意图）+ 场景结构键/普通键入改走真委托链 typeViaDelegateChain（步 3 断言逐字不动）；成形触发集收敛为三面同调 HashtagTagPaint 单点（原名 HashtagPillPaint、2026-12-05 改判更名）：重建面 reloadContent / 非编辑刷新面 / IME 提交拍 commit-form。本组锁触发单点与量法，行为判读归桥景全步 + 118 装机）"
# HT245-10 重载门触发单点：versionChanged 在触发析取内（与放宽第一响应者条件的第二处同在，
# 缺一即退回「版本变而文本不变则不重载」旧病）。
if census @f MomentEditorText.swift '|| epochChanged || versionChanged)' P \
   '(!tv.isFirstResponder || versionChanged)' P; then
  ok "HT245-10 重载门触发析取含 versionChanged（拆块同拍重载）"
else
  bad "HT245-10 重载门触发析取漂移（versionChanged 脱落）"
fi
# HT245-11 场景量法：回车经真委托链投递；负对照——场景内 insertText 结构键与
# deleteBackward零残留（IME 提交的两处 insertText 为组字投递本体、不在此列，
# 其字面为中文提交串非结构键）。
if census @f MomentBridgeUITestHashtag.swift 'typeViaDelegateChain(tv, "\n")' PF 'insertText("\n")' AF \
   'deleteBackward()' AF; then
  ok "HT245-11 桥景回车走真委托链 + insertText 结构键/deleteBackward 零残留"
else
  bad "HT245-11 桥景量法漂移（结构键回落 insertText 或委托链缺失）"
fi
# HT245-12 两臂负对照 + 断言完整性：斜杠臂仍为模型级纯文本插入（不打 act 标记、成形归 T1重建面）；
# 场景步 3 断言键逐字在位（量法更正不得弱化断言）。fix3 改判（2026-12-08）：含标签段失焦转预览，
# 步 3 断言键 tag_formed_on_enter/diag_form_logged 改判 tag_preview_on_enter/diag_preview_chain_logged
# （回车提交转预览 + preview-kind/preview-paint 成链，血统 Revyl fix3 #ZZ 失焦黑字）。波次 2 改判（2026-12-07）：hashtag 前缀字面
# "#"迁 core 规格 source_prefix，斜杠臂改读SlashCmds.spec(act)?.sourcePrefix 后以["text": mark]
# 纯文本插入（仍不打 act 标记），本锁改指规格行 + 消费面。判据升级 python 精确计数普查（PD73 腾位）
# 。
HT245OUT=$(python3 - <<'PYEOF'
import pathlib
spec = pathlib.Path(
    "../../../crates/core/src/slash_spec.rs"
).read_text(encoding="utf-8")
slash = pathlib.Path(
    "MomentEditorModelSlash.swift").read_text(encoding="utf-8")
tag = pathlib.Path(
    "MomentBridgeUITestHashtag.swift").read_text(encoding="utf-8")
want = [
    (spec, 'act: "hashtag", kind: "inline", source_shape: "inline_prefix", source_prefix: "#", source_suffix: "", seed_key: "editor.inline_seed"', 1),
    (slash, "let mark = SlashCmds.spec(act)?", 1),
    (slash, '.sourcePrefix ?? "#"', 2),
    (slash, 'insertRun(b, at: s, run: ["text": mark])', 1),
    (slash, 'run: ["text": mark, act: true]', 0),
    (tag, "tag_preview_on_enter", 1),
    (tag, "source_text_intact", 1),
    (tag, "diag_preview_chain_logged", 1),
]
bad = [p for tx, p, n in want if tx.count(p) != n]
print("HT245 FAIL " + ";".join(bad) if bad else "HT245 OK")
PYEOF
)
if [ "$HT245OUT" = "HT245 OK" ]; then
  ok "HT245-12 斜杠臂经 core 规格前缀纯文本插入在位 + 步 3 断言键逐字未弱化"
else
  bad "HT245-12 斜杠臂形态/步 3 断言键漂移（$HT245OUT）"
fi
# （退役存根：无断言。）
echo "[248] 文本层原生化重构新面（refactor_editor_native_text_run_20261205：游程文本层——RunMap 映射单点 / runReloadGate 签名守卫（118 versionChanged 不变量的游程等价形态）/ InlineDerive 单一派生渲染单点 / 段级否决 / 退役面 grep 零残留 / Diag 新行登记 / 桥景新面。本组归静态段，行为判读归桥景 editor_selection_crossline + hashtag_pill_roundtrip 与装机 Diag 对位）"
RN248OUT=$(python3 - <<'PYEOF'
import glob, sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
runmap = rd("MomentEditorRunMap.swift")
runview = rd("MomentEditorRunView.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
runspan = rd("MomentEditorRunSpan.swift")
runkeys = rd("MomentEditorRunKeys.swift")
text = rd("MomentEditorText.swift")
tview = rd("MomentEditorTextView.swift")
inline = rd("MomentEditorInline.swift")
dcov = rd("MomentDiagCoverage.swift")
sel = rd("MomentBridgeScenariosWriteSelect.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RN248-1 RunMap 映射单点：定义恰一 + 消费面
# 经 locate/segment/offset 换算（协调器/边缘
# 键/撤销取数三面在位）。
need("RN248-1 runmap-def",
     runmap.count("struct RunMap") == 1)
need("RN248-1 runmap-uses",
     runcoord.count("runMap.locate(") >= 1
     and runcoord.count("runMap.segment(") >= 1
     and runkeys.count("runMap") >= 1)
# RN248-2 重载门等价不变量（§3.8）：签名含
# nodeVersion、门析取含 sigChanged 且持焦支
# 以 sigChanged 放行（versionChanged 等价支）。
need("RN248-2 signature-version",
     "nodeVersion" in runview)
need("RN248-2 gate-form",
     "let sigChanged = coord.lastSignature != sig"
         in runview
     and "(contentMismatch || sigChanged || epochChanged)"
         in runview
     and "(!tv.isFirstResponder || sigChanged)"
         in runview)
# RN248-3 退役零残留：四文件不存在 + 全 app
# 代码行（剥注释）退役符号零残留。
import os
for f in ["MomentXSel.swift", "MomentXSelBridge.swift",
          "MomentEditorSelDrag.swift",
          "MomentBridgeScenariosXDrag.swift"]:
    need("RN248-3 file-gone:" + f, not os.path.exists(f))
residue = []
for p in glob.glob("*.swift"):
    for ln in rd(p).split("\n"):
        if ln.strip().startswith("//"):
            continue
        for sym in ["XSel", "xsel", "SelDrag", "selDrag",
                    "selectAllXSel", "replaceXSel",
                    "xselRowCovered", "refreshXSelHighlight",
                    "installSelectionDragObservation",
                    "EDIT sel veto", "EDIT replace range"]:
            if sym in ln:
                residue.append(p + ":" + sym)
                break
need("RN248-3 zero-residue", not residue)
# RN248-4 Diag 登记：新行四锚 + decision 两锚
# 在位、退役锚零残留。
# 改判（259）：sel run veto 锚退役，sel-write 跃迁锚入册。
for a in ['"EDIT sel run"', '"EDIT gesture=sel verdict=sel-write"',
          '"EDIT replace run-span"',
          '"EDIT run rebuild"',
          '"EDIT hashtag derive"']:
    need("RN248-4 dcov:" + a, a in dcov)
for a in ['"EDIT sel veto"', '"EDIT sel drag"',
          '"EDIT sel lock"', '"EDIT sel recog"',
          '"EDIT sel xdrag"', '"EDIT xsel"',
          '"EDIT replace range"']:
    need("RN248-4 dcov-gone:" + a, a not in dcov)
# RN248-5 段级否决：裁决点 + 记行在协调器、
# TextView 游程支路由在位。
# 改判（259）：段级否决死裁决整删，gated census 为据。
need("RN248-5 segment-veto",
     "func shouldAllowSelectionPress" not in runcoord
     and "EDIT sel run veto" not in runcoord
     and "func tapCensus" in tview)
# RN248-6 单一派生单点：InlineDerive 定义恰
# 一、两建串面同调 build、派生记行在位。
need("RN248-6 derive-def",
     inline.count("enum InlineDerive") == 1)
need("RN248-6 derive-uses",
     "InlineDerive.buildBlock" in text
     and "InlineDerive.build" in runview
     and "EDIT hashtag derive" in runspan)
# RN248-7 桥景新面：段级回读 + 双态断言名 +
# D-1 连接断言名在位。
need("RN248-7 scenario",
     "observerPure" in sel
     and "system_single_writer_editing" in sel
     and "system_single_writer_blur" in sel
     and "junction_single_newlines_d1" in sel)
if problems:
    print("RN248 FAIL: " + "; ".join(problems)
          + ("; residue=" + ",".join(residue[:5])
             if residue else ""))
    sys.exit(1)
print("RN248 OK")
PYEOF
)
if [ "$RN248OUT" = "RN248 OK" ]; then
  ok "RN248-1..7 游程新面（RunMap 单点 / 重载门签名守卫 / 退役零残留 / Diag 新行登记 / 段级否决 / InlineDerive 单点 / 桥景新面）"
else
  bad "RN248 游程新面漂移：$RN248OUT"
fi
echo "[249] 游程呈现链根治（fix_run_decor_todo_hashtag_20261205：勾选呈现直达刷新 / 重载门签名不预消费 / 缘饰呈现与量测分离 / 派生分账与范围枚举 / 选区行序增量枚举 / 快照捕获换原语 / 呈现链 Diag 决策覆盖。本组归静态段，行为判读归装机 Diag 时序对账（toggle→present、frag factory→decor draw、snap box/img）与桥景 hashtag_pill_roundtrip）。121 改判注记（fix_run_decor_carrier_20261205，R51）：RD249-1/2/8/9 随呈现单点整替改判——勾选呈现由属性 splice 旁路改判 op 直达 presentFromModel 整游程重建、门执行体收口单点、快照由 drawHierarchy 改判片段直绘 + 墨量断言；新机制全量锁见 [250] 组）"
RD249OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
runview = rd("MomentEditorRunView.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
runspan = rd("MomentEditorRunSpan.swift")
runlayout = rd("MomentEditorRunLayout.swift")
runrow = rd("MomentEditorRunRow.swift")
inline = rd("MomentEditorInline.swift")
hashtag = rd("MomentEditorHashtag.swift")
decor = rd("MomentEditorRunDecor.swift")
modelblocks = rd("MomentEditorModelBlocks.swift")
dcov = rd("MomentDiagCoverage.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD249-1 勾选呈现直达（121 改判）：状态变更
# 单点记行 + 经 presentRun 转接直达呈现单点；
# 旧属性 splice 旁路整段退役（负对照：定义与
# 调用与 splice 原语在运行面零残留）。
need("RD249-1 toggle-line",
     "EDIT todo toggle" in modelblocks)
need("RD249-1 toggle-route",
     "presentRun(anchorId: b.id, reason: \"toggle\")"
     in modelblocks)
need("RD249-1 splice-retired",
     "func refreshTodoPresentation"
     not in runlayout
     and "refreshTodoPresentation(b)"
     not in modelblocks
     and ".refreshTodoPresentation("
     not in runlayout + modelblocks
     and "setAttributes" not in runlayout
     and "displayKeys" not in runlayout)
# RD249-2 重载门签名不预消费：无条件赋值形态
# 退役（负对照）、skip 记行与签名留待重试在位。
need("RD249-2 no-preconsume",
     "let sigChanged = coord.lastSignature != sig\n"
     "        coord.lastSignature = sig"
     not in runview)
need("RD249-2 skip-line",
     "EDIT run reload-skip" in runview
     and "reloadSkipSig" in runview)
need("RD249-2 consume-on-reload",
     "presentFromModel(reason: \"gate\"" in runview
     and "reloadRun(tv)" in runlayout
     and "lastSignature = parent.signature()"
     in runlayout)
# RD249-3 缘饰呈现与量测分离：updateUIView 每
# 轮复位呈现 + 段帧空自愈直调布局面。
need("RD249-3 edge-refresh",
     "func refreshEdgePresentations" in runlayout
     and "coord.refreshEdgePresentations()"
         in runview)
need("RD249-3 layout-selfheal",
     "coord.segmentFrames[$0.block.id]" in runview
     and "coord.handleLayout()" in runview)
# RD249-4 布局面决策记行三行（首帧/空帧/恢复）。
# 首帧行 2026-12-25 滚动结构线改判：行体迁
# RunDecor layerCensusLine（层树普查字段并入、
# 升 info），发射点仍在 RunLayout 首布局拍。
need("RD249-4 layout-lines",
     "EDIT run layout first" in decor
     and "layerCensusLine(tv)" in runlayout
     and "EDIT run layout empty" in runlayout
     and "EDIT run layout recover" in runlayout)
# RD249-5 派生分账：repaint 回 RepaintResult、
# derive 记行只认 pills；旧合并回退形态退役
# （负对照：回退计数表达式零残留）。
need("RD249-5 repaint-split",
     "struct RepaintResult" in inline
     and "res.tags" in inline)
need("RD249-5 repaint-nofallback",
     "tags ?? HashtagTagPaint" not in inline)
need("RD249-5 derive-tags-only",
     runspan.count(".tags") >= 1
     and "EDIT hashtag derive" in runspan)
# RD249-6 标记枚举范围化：范围版定义在位、
# refresh(range:) 内不再全长枚举（负对照以
# 函数体切片核）。
need("RD249-6 scoped-def",
     "markedRanges(\n        in: attr: NSAttributedString,"
     in hashtag
     or "range: NSRange) -> [NSRange]" in hashtag)
body = hashtag[hashtag.find("storage: NSTextStorage, range: NSRange"):]
# 切片尾锚改判（fix_native_123_verdicts 件 2）：
# 旧锚「胶囊绘制片段」随片段节退役消失——范围
# 版 refresh 现居文件尾（其后无他函数），切片
# 直达文尾、判据不变。
need("RD249-6 refresh-scoped",
     "markedRanges(in: storage, range: scope)"
     in body
     and "markedRanges(in: storage)" not in body)
# RD249-7 选区行序增量枚举：全量 ensure 退役
# （负对照）、枚举无 ensuresLayout 预热。负对照
# 认协调器本体文件（SZ216 拆分后 runcoord 为合
# 读面，RunView 的片段绘制 ensure 合法不在此列）。
need("RD249-7 lineindex-incr",
     "ensureLayout(for: lm.documentRange)"
     not in rd("MomentEditorRunCoordinator.swift"))
# RD249-8 快照捕获换原语（121 改判）：片段直
# 绘 + 墨量回读；drawHierarchy 整面退役（负对
# 照：运行面零残留——它只重放图层已提交内容、
# 永不触发片段绘制，F-3）；浮层 resizable +
need("RD249-8 snap-fragdraw",
     "frag.draw(at:" in runlayout
     and "enumerateTextLayoutFragments"
     in runlayout
     and "inkScan" in runlayout)
need("RD249-8 snap-nohierarchy",
     "drawHierarchy(in:" not in runlayout
     and ".drawHierarchy" not in runlayout)
need("RD249-8 snap-display",
     ".resizable()" in runrow
     and "EDIT drag snap" in runrow
     and "why=blank" in runrow
     and "px=" in runrow)
# RD249-9 呈现链 Diag 覆盖：新锚登记于覆盖清
# 单 + 发射点实存（双向）。
for a in ["EDIT todo toggle", "EDIT run present",
          "EDIT run layout", "EDIT run reload-skip",
          "EDIT run frag", "EDIT hashtag tags",
          "EDIT run decor draw", "EDIT drag snap"]:
    need("RD249-9 dcov:" + a, a in dcov)
# 改判（fix_native_123_verdicts_20261205 件 2，
# R51）：单块面片段工厂（factory=single）与
# pilldraw 发射点随胶囊片段节退役——负对照锁
# 其零残留；游程工厂/绘制行不变。
need("RD249-9 emit-factory",
     "EDIT run frag factory=run" in decor
     and "EDIT run frag factory=single" not in hashtag)
need("RD249-9 emit-draw",
     "EDIT hashtag pilldraw" not in hashtag
     and "EDIT run decor draw" in decor)
if problems:
    print("RD249 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD249 OK")
PYEOF
)
if [ "$RD249OUT" = "RD249 OK" ]; then
  ok "RD249-1..9 游程呈现链（勾选直达呈现单点[121改判] / 签名单点落账[121改判] / 缘饰呈现分离 / 布局记行 / 派生分账 / 范围枚举 / 增量行序 / 快照片段直绘[121改判] / Diag 覆盖）"
else
  bad "RD249 游程呈现链漂移：$RD249OUT"
fi

echo "[250] 呈现单点与片段工厂契约（fix_run_decor_carrier_20261205：op 驱动呈现单点 presentFromModel + 工厂契约三参签名修通 + done 灰派生单点 + enter_split 景注册。本组归静态段，行为判读归装机 Diag 时序对账（op 记行→EDIT run present <reason>、frag factory→decor draw、snap px）与桥景 enter_split + hashtag_pill_roundtrip + md_dual_state + editor_selection_crossline）。122 改判注记（fix_run_present_residuals_20261205 代双态线完成处置，R51）：RD250-1 接线清单 reason:smart 一项随双态线 smart prefix 整替退役（基点 370ee693 已零残留、双态报告 §退役账在案）自清单摘除——静态段在 122 基点因此预存一红、非本线引入"
RD250OUT=$(python3 - <<'PYEOF'
import sys, glob
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
runview = rd("MomentEditorRunView.swift")
runlayout = rd("MomentEditorRunLayout.swift")
runrow = rd("MomentEditorRunRow.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
runspan = rd("MomentEditorRunSpan.swift")
inline = rd("MomentEditorInline.swift")
hashtag = rd("MomentEditorHashtag.swift")
decor = rd("MomentEditorRunDecor.swift")
modelblocks = rd("MomentEditorModelBlocks.swift")
modelslash = rd("MomentEditorModelSlash.swift")
modeldetect = rd("MomentEditorModelSlashDetect.swift")
modelcards = rd("MomentEditorModelCards.swift")
tokens = (rd("MomentTokens.swift") + rd("MomentGlass.swift"))
marks = rd("MomentMarks.swift")
driver = rd("MomentBridgeUITestDriver.swift")
entersplit = rd("MomentBridgeUITestEnterSplit.swift")
mddual = rd("MomentBridgeUITestMdDualState.swift") + rd("MomentBridgeUITestMathSteps.swift")  # SZ216 拆分合读面（公式两步迁 MathSteps 册）
appall = ""
for p in glob.glob("Moment*.swift"):
    appall += rd(p)
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD250-1 呈现单点：定义恰一处（布局面）、
# presentRun 转接定义在位、op 调用面清单逐个
# 在位（split/insert/merge-back/merge-fwd/
# exit-empty/exit-list/heading-enter/smart/
need("RD250-1 present-def-once",
     appall.count("func presentFromModel(") == 1
     and "func presentFromModel(" in runlayout)
need("RD250-1 present-line",
     "EDIT run present" in runlayout
     and "reason:" in runlayout)
need("RD250-1 presentRun-def",
     "func presentRun(anchorId: String" in modelblocks
     and "EDIT run present" in modelblocks)
for src, frag in [
    (modelblocks, 'reason: "split"'),
    (modelblocks, 'reason: "insert"'),
    (modelblocks, 'reason: "merge-back"'),
    (modelblocks, 'reason: "merge-fwd"'),
    (modelblocks, 'reason: "exit-empty"'),
    (modelblocks, 'reason: "exit-list"'),
    (modelblocks, 'reason: "toggle"'),
    # 改指（2026-12-09 原子批）：headingEnter 随段迁
    # MomentEditorModelSlashDetect.swift，wire 改指新文件。
    (modeldetect, 'reason: "heading-enter"'),
    (modeldetect, 'reason: "atom-edit"'),
    (modelcards, 'reason: "merge-back"'),
    (modelcards, 'reason: "merge-fwd"'),
    # 改指（123 SZ216 拆分，R51）：跨段替换单点
    # replaceRunSpan 迁出 RunSpan，两 span 调用点
    # 随迁改指新文件（锁内容不变、font 仍指协调器）。
    (runspan, 'reason: "span"'),
    (runcoord, 'reason: "font"'),
    (runview, 'reason: "gate"'),
]:
    need("RD250-1 wire:" + frag, frag in src)
# RD250-2 工厂契约签名：三参形在位（两委托）、
# 两参旧形零残留（负对照，F-1 根因形态）。
need("RD250-2 factory-run",
     "in textElement: NSTextElement" in decor
     and ") -> NSTextLayoutFragment {" in decor)
# 改判（fix_native_123_verdicts_20261205 件 2，
# R51）：单块面片段工厂随胶囊片段节退役——正
# 文涂装文件零委托残留（负对照），单块面回归
# 系统默认片段。
need("RD250-2 factory-single-retired",
     "textLayoutFragmentFor" not in hashtag
     and "NSTextLayoutManagerDelegate" not in hashtag)
need("RD250-2 factory-oldform-gone",
     "textLayoutFragmentFor location: "
     "NSTextLocation\n" not in decor
     and "textLayoutFragmentFor location: "
     "NSTextLocation\n" not in hashtag
     and ") -> NSTextLayoutFragment {" in decor
     and ") -> NSTextLayoutFragment {" not in hashtag
     and ") -> NSTextLayoutFragment? {" not in decor
     and ") -> NSTextLayoutFragment? {"
     not in hashtag)
# RD250-3 done 灰派生单点：doneTextUI 消费方
# 恰两处 = Inline 派生点（与删除线同函数同
# 拍）+ Marks 键入属性覆写（fix_ios_todo_
# done_20261209 改判）；呈现面无第三写色点。
need("RD250-3 done-single-consumer",
     appall.count("doneTextUI")
     == appall.count("static var doneTextUI")
     + appall.count("value: T.doneTextUI")
     + appall.count("out[.foregroundColor] = T.doneTextUI")
     + appall.count("? T.doneTextUI : T.textMainUI")
     and "doneTextUI" in inline
     and "doneTextUI" in marks
     and "doneTextUI" in tokens)
need("RD250-3 done-with-strike",
     "applyDoneStyle" in inline
     and "strikethroughStyle" in inline)
# RD250-4 enter_split 景：注册 + 委托链真发
# 回车 + 呈现行断言 + 软换行负对照在位。
need("RD250-4 scenario-registered",
     '"enter_split"' in driver
     and "UITestScenarioEnterSplit" in driver)
need("RD250-4 scenario-body",
     "typeViaDelegateChain(tv, \"\\n\")"
     in entersplit
     and "EDIT run present " in entersplit
     and "shiftHeld = true" in entersplit
     and "no_new_block" in entersplit)
# RD250-5 md_dual_state 景（fix_editor_md_
# dual_state §6.2）：注册 + 双态回路关键步与
# 三入口步在位（景体判读归桥景实跑）。
need("RD250-5 scenario-registered",
     '"md_dual_state"' in driver
     and "UITestScenarioMdDualState" in driver)
need("RD250-5 scenario-body",
     "forge todo enters editing" in mddual
     and "enter commits to preview" in mddual
     and "selection applies heading" in mddual
     and "browse opens and applies" in mddual
     and "math para enter commits" in mddual
     and "enter_commits_preview" in mddual
     and "text_literal_unchanged" in mddual
     and "no_split" in mddual
     and "no_delim_line" in mddual)
if problems:
    print("RD250 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD250 OK")
PYEOF
)
if [ "$RD250OUT" = "RD250 OK" ]; then
  ok "RD250-1..5 呈现单点（op 直达清单 / 工厂契约签名 / done 灰派生单点 / enter_split 景 / md_dual_state 景）"
else
  bad "RD250 呈现单点漂移：$RD250OUT"
fi
echo "[251] 122 残件根治机制锁（fix_run_present_residuals_20261205：成员集自模型真值解析 / 标签恒涂改判 / 胶囊几何逐值对 Web / 待办钮段帧对中 / 拾起玻璃板层序 / 落焦意图站立消费。本组归静态段，行为判读归装机 Diag 时序对账（present split members=2、members resolve 行、键入即成形 derive 行）与桥景 enter_split + hashtag_pill_roundtrip + editor_selection_crossline 复跑）"
RD251OUT=$(python3 - <<'PYEOF'
import sys, glob
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
runview = rd("MomentEditorRunView.swift")
runlayout = rd("MomentEditorRunLayout.swift")
runrow = rd("MomentEditorRunRow.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
runspan = rd("MomentEditorRunSpan.swift")
runmap = rd("MomentEditorRunMap.swift")
inline = rd("MomentEditorInline.swift")
hashtag = rd("MomentEditorHashtag.swift")
tokens = (rd("MomentTokens.swift") + rd("MomentGlass.swift"))
appall = ""
for p in glob.glob("Moment*.swift"):
    appall += rd(p)
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD251-1 成员解析（F-1）：解析点定义在位且在
# presentFromModel 内先于 reloadRun 调用；
# resolve 决策行在位；列表切片单点在
# RunFormation、RunRow 只消费（旧内联分组零
# 残留，负对照）。
need("RD251-1 resolve-def",
     "func resolveMembersFromModel()" in runlayout
     and "EDIT run members resolve" in runlayout)
_pm = runlayout.find("func presentFromModel(")
need("RD251-1 resolve-before-reload",
     _pm >= 0
     and runlayout.find("resolveMembersFromModel()",
                        _pm)
         < runlayout.find("parent.reloadRun(tv)",
                          _pm))
# RD251-1b tv.font 赋值序（2026-12-09 实证：
# attributedText 在位时设 tv.font 覆写整串字
# 体——标题首段游程全段标题字号、常规首段粗
# 体被抹）：reloadRun 内 font 先于 attributed-
# Text、epoch 支零 tv.font 赋值。
_rv = runview.find("func reloadRun(")
need("RD251-1b font-before-attributed",
     _rv >= 0
     and runview.find("tv.font =", _rv)
         < runview.find("tv.attributedText = joined",
                        _rv))
need("RD251-1b font-assign-single",
     runview.count("tv.font =") == 1)
need("RD251-1 slices-single-point",
     "static func listSlices(" in runmap
     and "RunFormation.listSlices(" in runrow
     and "RunFormation.listSlices(" in runlayout)
need("RD251-1 rowrow-inline-grouping-gone",
     "func flush()" not in runrow
     and "cur.append(item)" not in runrow)
# RD251-2 成形分工改判（轮4，血统 F-2 编辑
# 中抑制致 #ZZ 恒黑）：forming/formTags 开
# 关退役零残留（负对照）、didChange 恒涂、
# 提交拍对账记行名不变。
need("RD251-2 forming-switch-gone",
     "forming: Bool" not in hashtag
     and "formTags" not in inline
     and "formTags" not in runcoord)
need("RD251-2 didchange-always-forms",
     "InlineDerive.repaint(" in runspan
     and "isFirstResponder)" not in runspan.split(
         "let rp = InlineDerive.repaint(")[1][:200])
need("RD251-2 commit-form-kept",
     "EDIT hashtag commit-form " in runspan
     and "commit-literal" not in appall)
# RD251-3 改判（fix_native_123_verdicts_
# 20261205 件 2，R51）：本项原锁胶囊几何
# （F-3：drawPills 令牌/7pt/行盒派生）——胶囊
# 绘制机制随正文改判整段退役，本项改锁退役
# 留（负对照）；令牌本体保留（卡面等他面消
need("RD251-3 token",
     "glassControlBorderUI" in tokens
     and "withAlphaComponent(0.24)" in tokens
     and "withAlphaComponent(0.20)" in tokens)
need("RD251-3 drawpills-retired",
     "drawPills" not in hashtag
     and "let pad: CGFloat = 7" not in hashtag
     and "segFont?.lineHeight" not in hashtag
     and "T.glassControlBorderUI" not in hashtag)
need("RD251-3 old-values-gone",
     "glassBorderUI" not in hashtag
     and "fontSize * 0.34" not in hashtag
     and "fontSize * 1.62" not in hashtag)
# RD251-4 待办钮锚改判（2026-12-09 合流：钮槽改 TodoGeom.slot 单点、锁随机制改判；fix_native_123_
# verdicts_20261205 件 4，R51）：F-4 的段帧
# 并集中点锚装机未达位（多行段落全段中间、
# 单行含 1.75 行距分配）——锚整替为首行字
need("RD251-4 glyph-centered",
     "var segmentFirstLineCenters" in runcoord
     and "segmentFirstLineCenters" in runlayout
     and "line.glyphOrigin.y" in runlayout
     and "font.ascender" in runlayout
     and "font.descender" in runlayout
     and "centerY - TodoGeom.slot / 2" in runlayout
     and "EDIT run todo anchor" in runlayout)
need("RD251-4 box-anchor-gone",
     "(box.height - 44) / 2" not in runlayout)
# RD251-5 拾起层序（F-5）：快照浮层的
# LiftFrame 挂 .background（内容之下）；旧
# .overlay 挂法零残留（负对照）。
_img = runrow.find("Image(uiImage: img)")
need("RD251-5 liftframe-background",
     _img >= 0
     and ".background {" in runrow[_img:]
     and runrow.find("LiftFrame(",
                     _img)
         > runrow.find(".background {", _img))
need("RD251-5 liftframe-overlay-gone",
     ".overlay {" not in runrow)
# RD251-6 落焦站立消费（F-6）：意图账在位、
# updateUIView 边沿触发 + deliverFocusCaret
# 单点调用；投递体恰一处定义；旧内联投递面
# 零残留（负对照）。
need("RD251-6 intent-ledger",
     "var lastFocusIntent" in runcoord
     and "coord.lastFocusIntent = editor?.focusBlockId"
         in runview)
need("RD251-6 standing-consumer",
     "coord.lastFocusIntent != fid" in runview
     and "coord.deliverFocusCaret(tv)" in runview)
need("RD251-6 deliver-once",
     appall.count("func deliverFocusCaret(") == 1
     and "func deliverFocusCaret(" in runlayout)
need("RD251-6 inline-face-gone",
     "let fid = ed.focusBlockId,\n"
     "           let off = ed.pendingCaretOffset"
     not in runview)
if problems:
    print("RD251 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD251 OK")
PYEOF
)
if [ "$RD251OUT" = "RD251 OK" ]; then
  ok "RD251-1..6 残件根治（成员解析 / 成形分工 / 胶囊几何[123改判退役] / 待办对中[123改判字形中心锚] / 拾起层序 / 落焦消费）"
else
  bad "RD251 残件根治机制漂移：$RD251OUT"
fi

echo "[252] 公式源区间精度机制锁（fix_formula_src_range_20261205：core Math 段源区间（行基址 threading + remap + 抽取层行映射）/ FFI md_parse_json 注释改判 bindgen 重生 checksum 49460 / 原生 MdSegsView display 组与行内公式按区间挂点按面、落点单点 beginMdEdit(mathStart:) / md_dual_state 景精确落点步。本组归静态段，行为判读归装机桥景 md_dual_state（math tap lands in tex range）与 Diag 时序对账（EDIT md enter math@<start>+<openLen>））"
RD252OUT=$(python3 - <<'PYEOF'
import sys, glob
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
coremd = rd("../../../crates/core/src/md.rs")
ffirs = rd("../../../crates/ffi/src/lib.rs")
bindings = rd("../bindings/moment_ffi.swift")
modelmd = rd("MomentEditorModelMd.swift") + rd("MomentEditorModelMdEnter.swift")
mdviews = rd("MomentMdViews.swift")
mathviews = rd("MomentMdSingleHost.swift") + rd("MomentMdPreviewView.swift")  # 308 B 件整替：公式面/路由合读
marks = rd("MomentMarks.swift")
blockviews = rd("MomentMdSingleHost.swift") + rd("MomentMdSingleHostPieces.swift") + rd("MomentMdPreviewView.swift")  # 308 B 件整替合读面
dualstate = rd("MomentBridgeUITestMdDualState.swift") + rd("MomentBridgeUITestMathSteps.swift")  # SZ216 拆分合读面（公式两步迁 MathSteps 册）
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD252-1 core 源区间：Math 段 start/end 字段、
# remap 折算点、抽取层行基址账三件在位。
need("RD252-1 core-fields",
     "start: usize" in coremd
     and "end: usize" in coremd
     and "fn remap_seg_ranges" in coremd)
need("RD252-1 core-extraction-map",
     "body_line_bases" in coremd
     and "fn_line_map" in coremd
     and "link_line_map" in coremd)
# RD252-2 FFI/bindgen：契约表与 bindings 期望
# 值同为实测 49460（注释改判血统，见 ffi 契
# 约测试头注）；旧值在断言/期望语境零残留
# （负对照；血统注释中的旧值字面不在此列）。
import re as _re252
_ck_ffi = _re252.search(
    r"checksum_func_md_parse_json\(\), (\d+)", ffirs)
_ck_bind = _re252.search(
    r"checksum_func_md_parse_json\(\) != (\d+)",
    bindings)
need("RD252-2 checksum-synced",
     _ck_ffi is not None and _ck_bind is not None
     and _ck_ffi.group(1) == _ck_bind.group(1))
# RD252-3 落点单点：区间入口定义在位且记行
# 带 math@ 坐标；mathTex 扫描口径改建其上
# （命中后经区间入口）；旧记行形零残留。
need("RD252-3 range-entry",
     "mathStart: Int, openLen: Int" in modelmd
     and "math@\\(mathStart)+\\(openLen)" in modelmd
     and "Self.graphemeOffset(" in modelmd
     and "scalarOffset: mathStart) + openLen"
         in modelmd
     and "pendingCaretOffset = mathStart + openLen"
         not in modelmd)
need("RD252-3 scan-delegates",
     "beginMdEdit(block, mathStart: Self"
         in modelmd
     and "graphemeOffset: span.start)" in modelmd)
need("RD252-3 old-diag-gone",
     "math=\\(String(tex.prefix(24)))" not in modelmd)
# RD252-4 点按面：MdMathView 区间直入分支、
# MdSegsView editor 入参 + 组区间表 + 文本组
# 回调、Marks 序号打标、MdBlockView 三调用
# 点透传 editor；旧裸调用零残留（负对照）。
# 308 B 件整替改判：公式源区间认编译 TapSeg.math(srcStart) + 路由
# beginMdEdit(mathStart:)；行内区间表认 MdSegsMath 单点。
need("RD252-4 mathview-range",
     "kind: .math(" in mathviews or ".math(tex:" in mathviews
     and "mathStart: srcStart" in mathviews)
need("RD252-4 segsview-wiring",
     "static func inlineMathRanges" in mdviews
     and "routeTapSegs" in mathviews)
need("RD252-4 group-start",
     'mv["start"] as? Int' in mathviews)
need("RD252-4 marks-ordinal",
     "mathTapIndexKey" in marks
     and "attrs[mathTapIndexKey] = mathOrdinal"
         in marks)
# 改判（2026-12-09 待办序号 taskBase/done 形参
# 后置）：editor 不再恒居调用尾参，旧尾形计数
# 2/9 失效；改锁透传位点全集恰 9（标题/段落/
# 列表 MdSegsView 3 + 公式 MdMathView 1 + 引用/
# 列表/Callout/顶层 MdBlockView 4 + MdCalloutView
# 1），任一透传摘除即红，判据强于旧下限口径。
# 改判（2026-12-28 [378]）：MdCalloutView 调用
# 尾参加 fillColumn，taskBase 形分闭合/续行
# 两式计数，透传全集口径不变。
# 308 B 件整替改判：editor 透传认编译 mode 路由（route/inner/footnote
# 三档）+ 预览 selectionEditor 接线，旧逐子块透传零残留。
need("RD252-4 blockview-passthrough",
     "enum TapMode" in blockviews
     and "selectionEditor: editor" in blockviews
     and "editor: editor, fitWidth" not in blockviews)
need("RD252-4 bare-mathview-gone",
     "MdMathView(tex: tex)" not in mdviews and "struct MdMathView" not in blockviews)
# RD252-5 景步：精确落点步在位（双段同 tex、
# 第二段命中、Diag 坐标断言）。坐标期望出
# 区间派生（线 BU 锁行为改判：expInl/expDisp
# .start 派生，不硬编 10/2 落点字面）。
need("RD252-5 scenario-step",
     "math tap lands in tex range" in dualstate
     and "spans_from_tree" in dualstate
     and "math@\\(expInl.start)+1" in dualstate
     and "math@\\(expDisp.start)+2" in dualstate)
if problems:
    print("RD252 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD252 OK")
PYEOF
)
if [ "$RD252OUT" = "RD252 OK" ]; then
  ok "RD252-1..5 公式源区间（core 区间 / FFI checksum / 落点单点 / 点按面接线 / 景步）"
else
  bad "RD252 公式源区间机制漂移：$RD252OUT"
fi

echo "[256] 0.9.122 装机判读四件根治（fix_native_123_verdicts_20261205：工具栏整替键盘附件条（系统停靠/去长胶囊）/ 拾起自创会话辞焦 / 快照等比缩放+抓握补偿+缩放单点；正文蓝字与待办字形锚的锁在 [236]/RD251-4 改判、本组锁其余三件的新机制形态；行为判读归装机（附件条停靠 + DRAG converge kb-suppress 记行 + 拾起手感）与桥景 hashtag_pill_roundtrip 改判期望）。0.9.125 再改判（用户 2026-12-06 装机裁定）：附件条整套退役——MD 条恢复悬浮胶囊形态（Menus mdBarLayer、无条形底衬）、停靠改认 kbHeight 键盘真高、完成 ✓ 回页眉竖向胶囊原位——KB256-1..3 据此改判并注血统"
KB256OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
import os
view = rd("MomentEditorView.swift") + rd("MomentEditorUI.swift")  # SZ216 合读面（EditorUI 迁册）
menus = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面（mdBarLayer 迁 MdBar）
text = rd("MomentEditorText.swift")
runview = rd("MomentEditorRunView.swift")
header = rd("MomentEditorHeader.swift") + rd("MomentEditorHeaderCapsule.swift") + rd("MomentEditorHeaderActions.swift")  # SZ216 拆分合读
drag = rd("MomentDrag.swift")
lift = rd("MomentDragLift.swift")
model = rd("MomentEditorModel.swift")
modelnav = rd("MomentEditorModelNav.swift")
modelmd = rd("MomentEditorModelMd.swift") + rd("MomentEditorModelMdEnter.swift")  # 线 X 项3/5 拆分合读面（beginMdEdit 族迁 MdEnter）
modelslash = rd("MomentEditorModelSlash.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
textcoord = rd("MomentEditorTextCoordinator.swift")
runlayout = rd("MomentEditorRunLayout.swift")
rowdrag = rd("MomentEditorBlockRowDrag.swift")
runrow = rd("MomentEditorRunRow.swift")
dragexport = rd("MomentEditorModelDragExport.swift")
slash = rd("MomentEditorModelSlash.swift")
modelmd = rd("MomentEditorModelMd.swift") + rd("MomentEditorModelMdEnter.swift")  # 同上合读面
detect = rd("MomentEditorModelSlashDetect.swift")
menus = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面（mdBarLayer 迁 MdBar）
diagcov = rd("MomentDiagCoverage.swift")
cycles = rd("MomentBridgeUITestMdDualStateCycles.swift")
driver = rd("MomentBridgeUITestDriver.swift")
cmddefs = rd("MomentEditorModelSlashCmds.swift")
emodel = slash + modelmd + detect + menus
bar = (menus.split("var mdBarLayer", 1)[1]
       if "var mdBarLayer" in menus else "")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# KB256-1 悬浮条承载（0.9.125 改判回 122 形
# 态、用户 2026-12-06 裁定）：Menus mdBar-
# Layer 定义在位 + EditorView 宿主以 kbVisible
# 把关挂载 + 停靠认 kbHeight 键盘真高（View
# KB256-1 改判（合流 1.3.7/187，线 E 令牌单源）：
# 底距字面量 ui.kbHeight + 1 退役，改认令牌消费
# ui.kbHeight + duoChrome.kbCapsuleGap（令牌值 1、
# 呈现逐值等价）+ 负对照字面量零残留；判据强度不变。
# 287 W11 改判（286 真机横屏双栏胶囊被键盘
# 覆盖）：inset 内容横屏紧凑高落键盘后
# （12-11 首页胶囊同证），停靠分账——渲染
# 认键盘帧 kbHeight+kbCapsuleGap+底双免疫，
# safeAreaInset 只挂遮挡占位 spacer；谓词
# mdBarPresented 单源双账同进同退。286
# inset 本体停靠形态为负对照。2026-12-31
# 改判：占位层删、正文退系统键盘安全区，
# 避让认 reveal 单账（详锁 414/457），占
# 位回潮即红。
need("KB256-1 floating-bar",
     "var mdBarLayer" in menus
     and "var mdBarPresented" in menus
     and "mdBarLayer" in view
     and "mdBarInsetSpacer" not in view
     and ".safeAreaInset(edge: .bottom" not in view
     and ".ignoresSafeArea(.keyboard," in view
     and "ui.kbHeight" in bar
     and "duoChrome.kbCapsuleGap" in menus
     and "ui.kbHeight + 1" not in menus
     and "var kbCapsuleGap: CGFloat { 1 }" in rd("MomentDuoRail.swift")
     and ".ignoresSafeArea(.all, edges: .bottom)" in bar
     and "@Published var kbHeight" in view
     and "kbHeight = visible ? height : 0" in view)
need("KB256-1 accessory-retired",
     not os.path.exists("MomentEditorAccessory.swift")
     and "EditorAccessory.install(" not in text
     and "EditorAccessory.install(" not in runview
     and "inputAccessoryView" not in text
     and "inputAccessoryView" not in runview)
# KB256-2 悬浮形态：无条形底衬（负对照：
# regularMaterial/背景容器在条段零残留——
# 0.9.124 白带根因）、控件自身小胶囊保留
# （glassControl 至少两处 = 套用项 + 样式
# 完成勾不在条（负对照：finish 调用与勾字
need("KB256-2 floating-form",
     ".regularMaterial" not in bar
     and ".background(" not in bar
     and bar.count(".glassControl(") >= 2
     and "liveSelHasRange" in bar
     and "openSlashBrowse()" in bar
     and "applySlashFromSelection(" in bar
     and "$0.group == 0" in bar
     and "finishEditingSession()" not in bar
     and "CheckmarkGlyph" not in bar)
# KB256-3 完成单点：定义恰一（Header 段、
# 125 迁回）、旧本地体退役（负对照）；✓ 呈
# 现回页眉竖向胶囊（0.9.125 用户裁定恢复
# 2026-11-27 规格：moreCapsule 在位 + 勾字
need("KB256-3 done-single-point",
     header.count("func finishEditingSession()") == 1
     and "private func finishEditing()" not in header
     and "var moreCapsule" in header
     and "moreMenuButton" not in header
     and "CheckmarkGlyph()" in header
     and "expanded ? 92 : 46" in header)
# KB256-4 会话盖戳（件 3a）：盖戳单点定义恰
# 一 + 五写点同呼（两协调器 begin/MD 双入口/
# 斜杠锻造）+ converge 分诊三件（pressStart
# 参/戳比对/kb-suppress 记行）+ 引擎携时刻。
need("KB256-4 stamp-single-point",
     modelnav.count("func noteFocusSessionBegan") == 1
     and "noteFocusSessionBegan(bid)" in runcoord
     and "noteFocusSessionBegan(" in textcoord
     and modelmd.count("noteFocusSessionBegan(block.id)")
     == len([ln for ln in modelmd.splitlines()
             if ln.strip()
             == "noteFocusSessionBegan(block.id)"])
     and "noteFocusSessionBegan(b.id)" in modelslash)
need("KB256-4 converge-triage",
     "pressStart: CFAbsoluteTime? = nil" in modelnav
     and "focusSessionBeganAt >= ps" in modelnav
     and "DRAG converge kb-suppress" in modelnav
     and "var focusSessionBeganAt" in model
     and "(CGPoint, CFAbsoluteTime) -> Void" in drag
     and "pressStart: pressStart" in runlayout)
# KB256-5 缩放单点 + 等比快照 + 抓握补偿：
# DragLift 定义恰一、两旧副本转发/退役；快
# 照浮层单因子 scaleEffect（双轴旧形负对
# 照）；补偿状态/计算/消费/清零四面在位。
# 改判（第五合流，任务31/34）：DragLift 定义迁 MomentDragLift.swift 令牌
# 单点（旧文件零残留负对照）、消费面改 uniformScale 单因子（压扁根治），
# 缩放单点判据不变。
need("KB256-5 lift-single-point",
     lift.count("enum DragLift") == 1
     and drag.count("enum DragLift") == 0
     and "DragLift.uniformScale(" in rowdrag
     and "DragLift.uniformScale(" in runrow)
need("KB256-5 snapshot-uniform",
     ".scaleEffect(rowState.snapScale)" in runrow
     and "x: liftScale(snapBox.width)" not in runrow
     and "var snapScale" in runrow)
need("KB256-5 lift-comp",
     "@Published var dragLiftComp" in model
     and "private func computeLiftComp" in rowdrag
     and "editor.dragLiftComp.y" in rowdrag
     and "editor.dragLiftComp.x" in runrow
     and dragexport.count("dragLiftComp = .zero") >= 2)
if problems:
    print("KB253 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("KB253 OK")
PYEOF
)
if [ "$KB256OUT" = "KB253 OK" ]; then
  ok "KB256-1..5 悬浮条承载+附件条退役/悬浮形态/完成单点回页眉/会话盖戳分诊/缩放单点+等比+补偿"
else
  bad "KB253 123 判读根治机制漂移：$KB256OUT"
fi

echo "[257] 导出 MD 保真机制锁（audit_export_md_fidelity_20261205：MD 源段落经解析树导出（同门分发 + ExportMdTree 节点全集）/ typed quote·todo 两臂 runs 化 / 引用面底色令牌正绑 + 全边 / 标注标题面收归 CSS / H1 下边线 / 分隔线渐变类 / 正文标签涂装导出面 / export_probe MD 双态扩项。本组归静态段，行为判读归装机桥景 export_probe（html_md_* / md_md_source_form）与装机导出实物对账）"
EX257OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
blocks = rd("MomentExportBlocks.swift")
inlines = rd("MomentExportInlines.swift")
styles = rd("MomentExportStyles.swift")
probe = rd("MomentBridgeExportProbe.swift")
fixture = rd("MomentBridgeExportProbeFixture.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
def seg(src, a, b):
    i = src.find(a)
    j = src.find(b, i + 1) if i >= 0 else -1
    return src[i:j] if i >= 0 and j > i else ""
# EX257-1 MD 源段落分发单点：与编辑页 mdKind
# 同门（mdClassify != none）、同 FFI 解析点。
need("EX257-1 dispatch",
     "ExportMdTree.isMdSource(b)" in blocks
     and 'mdClassify(text: b.text) != "none"' in blocks
     and "mdParseJson(text: b.text)" in blocks)
# EX257-2 解析树节点全集（与 MdBlockView.
# content 同集 + Divider 单元变体）。
for kind in ['"Heading"', '"Para"', '"Code"',
             '"Math"', '"Quote"', '"Callout"',
             '"List"', '"Table"', '"Footnotes"',
             '"Divider"']:
    need("EX257-2 node:" + kind,
         ("case " + kind + ":") in blocks
         or ('name == "Divider"' in blocks
             and kind == '"Divider"'))
# EX257-3 typed quote/todo 两臂 runs 化（旧纯
# 文本臂零残留于两臂切片内）。
# 改判（第五合流，任务32）：两臂行内面改 innerHtml 单点——取 flushedNode
# 原始 children 递归（ExportInlines.html(children:) 原子压平不丢字），
# 不再读 runs 派生面；行内标记保真判据不变、纯文本/runs 旧臂零残留。
need("EX257-3 inner-single-point",
     "static func innerHtml(_ b: BlockState)" in blocks
     and 'b.flushedNode()["children"]' in blocks
     and "ExportInlines.html(children: kids)" in blocks
     and "html(children:" in inlines)
qseg = seg(blocks, 'case "quote":', 'case "callout":')
need("EX257-3 quote-runs",
     "inner: innerHtml(b)" in qseg
     and "escapeText(text:" not in qseg
     and "b.runs" not in qseg)
tseg = seg(blocks, 'case "todo":', 'case "codeBlock":')
need("EX257-3 todo-runs",
     "inner: innerHtml(b)" in tseg
     and "escapeText(text: b.text)" not in tseg
     and "b.runs" not in tseg)
# EX257-4 标注标题面：行内 accent 字色退役、
# CSS 单点承担（15 bold textMain 变量面）。
cseg = seg(blocks, 'case "callout":', 'case "todo":')
need("EX257-4 callout-title",
     "color:var(--callout-" not in cseg
     and ".callout-title{font-weight:700;"
         "font-size:var(--font-callout-title);"
         "color:var(--text-main)" in styles)
# EX257-5 引用面：--quote-bg 正绑 mdFaceBgUI（任务39 玻璃面；2026-12-30 加回改判：导出与编辑面共引单源）
# （旧误绑 quoteTextUI 零残留）+ CSS 消费。
need("EX257-5 quote-bg",
     '("--quote-bg", css(T.mdFaceBgUI))' in styles
     and '("--quote-bg", css(T.quoteTextUI))'
         not in styles
     and "background:var(--md-face-bg)" in styles)
# EX257-6 H1 下边线退役（任务39）+ 分隔线渐变类（导出整链
# 合流改判：divider 模板下沉 core export_html，
# typed/解析树两臂经 exportDividerHtml 委托共用
# .note-divider，锁 core 模板 + 双委托 + CSS）。
core_html257 = rd("../../../crates/core/src/export_html.rs")
need("EX257-6 h1-hr",
     "border-bottom:1px solid var(--border-color);"
     "padding-bottom:7px" not in styles
     and ".note-divider{border:0;height:1px;"
         "background:linear-gradient" in styles
     and "note-divider" in core_html257
     and blocks.count("exportDividerHtml(") >= 2
     and 'class="note-divider"' not in blocks)
# EX257-7 正文标签涂装导出面：同扫描单点 +
# 终裁形 CSS + 变量正绑。
need("EX257-7 tag",
     "HashtagScan.ranges" in inlines
     and 'class=\\"mn-tag\\"' in inlines
     and ".mn-tag{color:var(--label-accent);"
         "background:var(--md-face-tag-bg)" in styles
     and '("--label-accent", css('
         "T.glassLabelAccentUI))" in styles)
# EX257-8 探针扩项在位（夹具 + 十五检；判读
# 本体在夹具文件 mdChecks、探针 run() 留调用
# 点——体量锁分工，见报告落码账）。
need("EX257-8 fixture",
     "makeMdContext" in fixture
     and "mdChecks(ck:" in probe)
for ck in ["html_md_heading", "html_md_inline",
           "html_md_tag", "html_md_task",
           "html_md_quote", "html_md_code",
           "html_md_callout", "html_md_table",
           "html_md_divider", "html_md_math_display",
           "html_md_list_nested", "html_md_footnote",
           "html_quote_marks", "html_todo_marks",
           "md_md_source_form"]:
    need("EX257-8 probe:" + ck,
         ('ck("' + ck + '"') in fixture)
if problems:
    print("EX257 FAIL: " + "; ".join(problems))
else:
    print("EX257 OK")
PYEOF
)
if [ "$EX257OUT" = "EX257 OK" ]; then
  ok "EX257-1..8 导出 MD 保真（解析树分发/节点全集/两臂 runs 化/标注标题/引用底色/H1 线与分隔线/标签涂装/探针扩项）"
else
  bad "EX257 导出 MD 保真机制漂移：$EX257OUT"
fi
echo "[258] 0.9.123 编辑页闪退热修锁（release_0.9.124：computeSegmentFrames 段首字体读须以存储长度为界——尾随空行片段起点 == 长度、locate 钳制回末段，无守卫 attribute(at:) 必陷阱；负对照 = 无守卫直读形态零残留。本组归静态段，行为判读归装机点开任意备忘不崩 + 桥景）"
if census @f MomentEditorRunLayout.swift 's < tv.textStorage.length' P '\.attribute(' =1; then
  ok "CR258-1 段首字体读长度守卫在位（越界走视图字体回落）"
else
  bad "CR258-1 段首字体读守卫漂移（0.9.123 闪退面）"
fi
echo "[253] MD 菜单普查根治机制锁（audit_md_menu_census_20261205：strip 全树走查整替（混合块不丢尾随/嵌套、不漏骨架）+ 元数据保真（callout 头/围栏/起始号）/ toggle 翻转 core 单源（A5 下沉：core md_toggle_task 复用解析原语、iOS 经 FFI/Web 直调、双端扫描副本零残留）/ 多段逐段套用 span 路 / 选区条项集收基础组 / link 决策记行 + 覆盖锚 / 逐项循环景 md_dual_state_cycles。本组归静态段，行为判读归装机桥景 md_dual_state_cycles 与 Diag 时序对账）"
RD253OUT=$(python3 - <<'PYEOF'
import re
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
slash = rd("MomentEditorModelSlash.swift")
modelmd = rd("MomentEditorModelMd.swift")
detect = rd("MomentEditorModelSlashDetect.swift")
menus = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面（mdBarLayer 迁 MdBar）
bar253 = (menus.split("var mdBarLayer", 1)[1]
          if "var mdBarLayer" in menus else "")
diagcov = rd("MomentDiagCoverage.swift")
cycles = rd("MomentBridgeUITestMdDualStateCycles.swift") + rd("MomentBridgeUITestSlash.swift")  # SZ216 拆分合读面（行内八项步迁 Slash 册）
driver = rd("MomentBridgeUITestDriver.swift")
cmddefs = rd("MomentEditorModelSlashCmds.swift")
emodel = slash + modelmd + detect + menus
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD253-1 strip 整替：全树走查单点在位、旧逐
# 行助手与勾选预扫零残留（负对照）；元数据
# 三键（callout 头/围栏/起始号）随 strip 出。
need("RD253-1 strip-single",
     "func stripMdContent" in slash
     and "struct MdStrip" in slash)
need("RD253-1 strip-gone",
     "stripMdLineRuns" not in emodel
     and "mdTaskChecks" not in emodel)
need("RD253-1 strip-meta",
     "var calloutHeader: String?" in slash
     and "var codeFence: String?" in slash
     and "var listStart: Int?" in slash)
# RD253-2 toggle 单源（A5 改判，2026-12-08）：
# 翻转判定只在 core md_toggle_task 一处（复用
# fence_start/list_marker/task_split 解析原语），
# iOS 经 FFI mdToggleTaskJson 消费、Web ops/render
# 直调 core；双端旧扫描副本零残留（负对照：旧
# 助手名/围栏态变量/Web 本地函数复活即红）。行
# 为判据在 core 单测 md_toggle_task_* 四测（分
# 叉裁定 + 负对照）与 ffi md_toggle_task_ffi_
# contract，本锁只锁接线面不漂移。分隔线整行弱
# 化与引用逐层剥在 skeletonPrefixLen 在位（不
# 变）。
core_md = rd("../../../crates/core/src/md.rs")
web_ops = rd("../../web/src/editor/ops.rs")
web_render253 = rd("../../web/src/editor/render.rs")
need("RD253-2 toggle-core-single",
     "pub fn md_toggle_task(" in core_md
     and "fn task_marker_offset(" in core_md)
need("RD253-2 toggle-ios-ffi",
     "mdToggleTaskJson(" in modelmd
     and "func toggleMdTaskItem" in modelmd)
need("RD253-2 toggle-web-core",
     "moment_core::md_toggle_task(&plain, ordinal)"
         in web_ops
     and "moment_core::md_toggle_task(&plain, n)"
         in web_render253)
need("RD253-2 toggle-copies-gone",
     "func quoteStripped" not in modelmd
     and "func taskMarkerOffset" not in modelmd
     and "func isBlockBoundaryLine" not in modelmd
     and "var inMath" not in modelmd
     and "fn md_toggle_task_text" not in web_ops
     and "md_toggle_task_text" not in web_render253)
need("RD253-2 skeleton-divider",
     "trimmed.count >= 3" in modelmd
     and "trimmed.allSatisfy({ $0 == c0 })" in modelmd)
# RD253-3 span 套用：项集单源 + 多段路在位
# （迁 Detect 同文件，体量锁拆分）；执行体
# 读同一单源。
need("RD253-3 span-path",
     "static var mdForgeActs" in detect
     and "func applyMdSpan" in detect
     and "EDIT md apply span" in detect)
need("RD253-3 span-single-source",
     "Self.mdForgeActs.contains(act)" in slash)
# RD253-4 选区条项集：基础组过滤在位（卡片
# 项无套用语义、点之吞选区文本）。
# 改指（123 合流补全，R51）：选区条整块自 Menus
# 迁附件条、F6 过滤补入迁位体——过滤字面改指
need("RD253-4 bar-group0",
     "$0.group == 0" in bar253)
# RD253-5 link 决策记行：成功/否决双记行 +
# 覆盖锚认领。
# 改判（2026-12-10 SZ216 拆分）：applyLink 迁 SlashDetect，link 记行查 slash+detect 合面。
need("RD253-5 link-diag",
     "EDIT md link apply" in slash + detect
     and "EDIT md link invalid" in slash + detect
     and '"EDIT md link",' in diagcov)
# RD253-6 逐项循环景：七步 label + 场景注
# 册在位。
for label in ["block act cycles",
              "detach and divider",
              "strip mixed roundtrips",
              "reforge idempotent headers",
              "toggle scan aligns parse",
              "inline act cycles",
              "span apply across paragraphs"]:
    need("RD253-6 step:" + label, label in cycles)
need("RD253-6 registered",
     '"md_dual_state_cycles"' in driver
     and "UITestScenarioMdDualStateCycles" in driver)
# RD253-7 菜单项集基线：group 0 锚项在位
# （菜单缩水负对照基线）。
for act in ['"heading1"', '"heading2"', '"heading3"',
            '"paragraph"', '"quote"', '"todo"',
            '"divider"', '"codeBlock"', '"mathBlock"',
            '"bulletList"', '"numberList"', '"callout"',
            '"bold"', '"italic"', '"highlight"',
            '"hashtag"', '"link"', '"code"',
            '"formula"', '"strikethrough"']:
    need("RD253-7 act:" + act, act in cmddefs)
# RD253-8 斜杠规格单源契约（C1 改判，2026-12-07）：
# 规格本体只在 core slash_spec.rs 一份表；Web
# render.rs 直消费 SLASH_SPECS、原生 SlashCmds 经
# FFI slashSpecsJson 派生（旧双表逐项比对退役）。
# 字面零残留（负对照）；icon 平台映射不入判据。
core_spec = rd("../../../crates/core/src/slash_spec.rs")
need("RD253-8 core-source", bool(core_spec))
tri = r'act:\s*"([^"]+)".*?oid:\s*"([^"]+)".*?ty:\s*"([^"]+)"'
core_tri = re.findall(tri, core_spec)
_act_want = ["heading1", "heading2", "heading3", "paragraph",
             "quote", "todo", "divider", "bold", "italic",
             "highlight", "hashtag", "codeBlock",
             "bulletList", "numberList", "callout", "link",
             "code", "strikethrough", "formula",
             "mathBlock", "table", "imgTextCard",
             "imageTextRow", "musicCard", "image",
             "gallery"]
need("RD253-8 triples",
     [a for a, _, _ in core_tri] == _act_want)
core_ti = re.findall(r'title_key:\s*"(slash\.[^"]+)"', core_spec)
need("RD253-8 title-keys",
     len(core_ti) == len(core_tri)
     and len(set(core_ti)) == len(core_ti))
web_render = rd("../../web/src/editor/render.rs")
need("RD253-8 web-consume",
     "const SLASH_CMDS: &[SlashCmd] = moment_core::SLASH_SPECS;"
     in web_render)
need("RD253-8 ios-consume",
     "let json = slashSpecsJson()" in cmddefs)
need("RD253-8 old-tables-gone",
     'act: "heading1", icon:' not in web_render
     and '.init(act: "heading1"' not in cmddefs)
# RD253-9 divider 选即渲染（Web ops.rs 特例
# 对齐）：forge dividerImmediate 臂清 editing
# + 尾随段承接（复用单点 dividerTrail）+
# 去向记行；选区/多段路传 false 不入特例；
# 探针旧锁 divider_editing 改判即 preview。
need("RD253-9 divider-immediate",
     "dividerImmediate" in slash
     and "immediate-render" in slash
     and "func dividerTrail" in detect
     and "dividerImmediate: via" in slash
     and "dividerImmediate: false" in detect)
need("RD253-9 divider-probe",
     '"divider_preview_immediate"' in cycles
     and '"divider_trail_reused"' in cycles
     and '"divider_editing",' not in cycles)
# RD253-10 面板跨块残留根治：updateSlash 关
# 闭单点无 ifBlock 限定、原因细分（token-
# Gone/urlSuppress/queryTooLong/ineligible/
# browseMovedBlock）全在位，旧限定形零残留。
need("RD253-10 slash-close-single",
     "func close(_ reason: String)" in detect
     and 'close("tokenGone")' in detect
     and 'close("urlSuppress")' in detect
     and 'close("queryTooLong")' in detect
     and 'close("ineligible")' in detect
     and '"browseMovedBlock"' in detect
     and "ifBlock: block.id" not in detect)
# RD253-11 未知 act 否决：已知集单源 + 执行
# 体/forge 双首判记行，否决在剥 token/压历
# 史之前（顺序锁：veto 位 < pushHistory 位）。
need("RD253-11 unknown-veto",
     "static var slashKnownActs" in detect
     and "EDIT slash veto unknown" in slash
     and "EDIT slash veto forge" in slash
     and slash.index("EDIT slash veto unknown")
         < slash.index("pushHistory()",
                       slash.index("func executeSlash")))
# RD253-12 strip 回 nil 原因记行：bail 单点
# + 原因枚举（notMd/singlePara/unsupported）。
need("RD253-12 strip-nil-diag",
     "EDIT md forge strip nil" in slash
     and 'bail("notMd")' in slash
     and 'bail("singlePara")' in slash
     and "unsupportedNode" in slash)
# RD253-13 MD 全链审计批（2026-12-08）：组字
# 守卫两面/游程 leave+物化/shiftHeld 直赋/
# 骨架涂装单点/选区续项删选区/粘贴留字面。
nav253 = rd("MomentEditorModelNav.swift")
runkeys253 = rd("MomentEditorRunKeys.swift")
runcoord253 = rd("MomentEditorRunCoordinator.swift")
runspan253 = rd("MomentEditorRunSpan.swift")
textview253 = rd("MomentEditorTextView.swift")
inline253 = rd("MomentEditorInline.swift")
blocks253 = rd("MomentEditorModelBlocks.swift")
need("RD253-13 marked-slash-guard",
     "markedTextRange == nil" in nav253
     and "markedTextRange == nil" in runkeys253)
# RD253-13 run-leave 改判（2026-12-09 H3 闪
# 白条批）：物化不再由协调器直调、收口至交
# 接单点 endEditingToPreview（无动画事务内
# 清 editing + 物化，锁 RD253-42）；本锁改
# 断 leave 记行 + 交接单点消费。
need("RD253-13 run-leave-materialize",
     "EDIT md leave" in runcoord253
     and "commit-other-block" in runcoord253
     and "endEditingToPreview(eid)" in runcoord253)
need("RD253-14 skeleton-single-point",
     "applyMdSkeleton" in inline253
     and "EDIT md skeleton" in inline253
     and '"EDIT md skeleton",' in diagcov)
need("RD253-15 selection-paste",
     "mdLiveSelectionLength" in modelmd
     and "pasteStaysLiteral" in modelmd
     and "EDIT md paste literal" in blocks253
     and "EDIT exit list-item" in blocks253)
# RD253-16 模拟器清单批（2026-12-08）：面板
# 跨块关闭选区路（selectionOnly 判定 + 两协
# 调器面板在位门 + didBeginEditing 焦点转移
# 关，旧本块门零残留）；空骨架粘贴字面
# （mdSkeletonShaped）；标题/引用正文混合渲
# 染涂装 + 回读原粗体扣除；列表标记基线偏
# 移单点三面共读、旧定值退役。
textcoord253 = rd("MomentEditorTextCoordinator.swift")
marks253 = rd("MomentMarks.swift")
mdviews253 = rd("MomentMdSingleHost.swift") + rd("MomentMdSingleHostPieces.swift") + rd("MomentSingleHostFace.swift") + rd("MomentMdPreviewView.swift") + rd("MomentMdTextGroupView.swift")  # 308 B 件整替合读面
layout253 = rd("MomentMdSingleHostPieces.swift")  # 308 B 件整替：限高布局迁 Pieces
mdsegs253 = rd("MomentMdViews.swift")
bviews253 = rd("MomentBlockViews.swift")
decor253 = rd("MomentEditorRunDecor.swift")
need("RD253-16 slash-focus-close",
     "selectionOnly" in detect
     and '"focusMovedBlock"' in detect
     and "selectionOnly: true" in textcoord253
     and "selectionOnly: true" in runcoord253
     and '"focusMovedBlock"' in textcoord253
     and '"focusMovedBlock"' in runcoord253
     and "ed.slashBlockId != nil" in textcoord253
     and "ed.slashBlockId != nil" in runcoord253
     and "ed.slashBlockId == caret.block.id"
         not in runcoord253)
need("RD253-17 empty-skeleton-paste",
     "mdSkeletonShaped" in modelmd
     and "mdSessionState(for: block) == .editing"
         in modelmd)
need("RD253-18 md-body-paint",
     "mdBodyPaints" in inline253
     and "momentMdBody" in inline253
     and "momentMdBody" in marks253
     and 'tag.hasSuffix("|1")' in marks253
     and "body=" in inline253)
need("RD253-19 list-marker-baseline",
     "listMarkerTopOffset" in marks253
     and "markerAttachmentY" in mdviews253
     and "listMarkerTopOffset" in bviews253
     and "listMarkerTopOffset" in decor253
     and "firstLine.minY + 3" not in decor253)
# RD253-20..25 斜杠行内项批（2026-12-08 模拟
# 器逐项实测）：①种子选中（pendingSelection-
# Length 投递 + Diag 记行，link 选链接文）；
# ②MD 源码态字面标记（literalWrap 单判据 +
# pasteStaysLiteral 分流，选区入口前缀位移同
# 源）；③行内标记弱化（inlineMarkerRanges 入
# 骨架集 + 涂序正文先骨架后）与高亮不加粗
# （Marks highlight 支无 boldVariant 负对照）；
# ④MD 预览 hashtag 蓝字（MdRender.attributed
# 读 HashtagTagPaint 单点）；⑤链接字面斜杠抑
# 制（]( / :// 内嵌判据）；⑥图/画廊长按属卡
# 机制冻结只登记（editCardTypes 在位、占位点
# 按分流单点不变，本批不改卡面）。
mdviews253b = rd("MomentMdViews.swift")
# 改判（2026-12-10 SZ216 拆分）：link 种子选中随 applyLink 迁 SlashDetect，查合面。
need("RD253-20 seed-selected",
     "EDIT slash inline seed selected" in slash + detect
     and "pendingSelectionLength = seed.count"
         in slash + detect
     and "pendingCaretOffset = at + mark.count"
         in slash
     and "act=link" in slash + detect)
# RD253-21 改判（轮4统一字面 + F2-6）：分流
# 判据退役零残留（负对照）；选区入口回投改
# 读执行体真实区间，sourcePrefix 推算退役。
need("RD253-21 inline-source-literal",
     "literalWrap" not in slash
     and "literalWrap" not in detect
     and "pasteStaysLiteral(b)" not in slash
     and "sourcePrefix.count" not in detect
     and "appliedStart" in detect
     and "pre + seed + suf" in slash)
# RD253-22 改判（线 I3）：文法表退役、跨度经
# FFI core mark_grammar 单源，弱化面不变。
need("RD253-22 inline-marker-weaken",
     "inlineMarkSpans" in modelmd
     and "inlineMarkSpansJson(text: text)" in modelmd
     and '("**", "bold")' not in modelmd
     and inline253.index("paintBody(m, paints: body)")
         < inline253.index(
             "paintSkeleton(m, ranges: ranges)"))
need("RD253-23 highlight-no-bold",
     ".boldVariant(of:" not in marks253
     and "mdFaceHighlightUI" in marks253)
need("RD253-24 preview-hashtag-paint",
     "HashtagTagPaint.apply(" in mdviews253b
     and "to: m, baseColor: baseColor" in mdviews253b)
need("RD253-25 link-slash-suppress",
     'tok.contains("](")' in detect
     and 'tokLow.contains("://")' in detect)
# RD253-26..29 复测残留轮3（2026-12-08
# Revyl 0.9.129-fix1）：①标记基线 lineHeight
# 推导（ascender 式量不足 3pt 负对照）；②③
# 种子替换标记继承（Marks.typingAttributes
# 采样单点 + 两协调器/两视图面同点消费、选
# 区复位基准旧式零残留）；④hashtag 提交成
# 形（游程失焦 via=endEditing + 转移 via=
# commit-other-block 两提交点）。
runview253 = rd("MomentEditorRunView.swift")
viewcontent253 = rd("MomentEditorViewContent.swift") + rd("MomentEditorCaretFollow.swift")  # SZ216 合读面
text253 = rd("MomentEditorText.swift")
need("RD253-26 marker-lineheight",
     "font.lineHeight" in marks253
     and "font.ascender" not in marks253
     and "markerAttachmentY" in mdviews253
     and "listMarkerTopOffset" in bviews253
     and "listMarkerTopOffset" in decor253)
need("RD253-27 typing-inherit-single-point",
     "static func typingAttributes" in marks253
     and "selection.length > 0" in marks253
     and "EDIT typing inherit" in marks253
     and "in: tv.textStorage" in runcoord253
     and ".typingAttributes" in textcoord253)
need("RD253-28 typing-inherit-surfaces",
     "refreshTypingAttributes" in runview253
     and "Marks.typingAttributes" in text253
     and "for: caret.block),\n                    .foregroundColor" not in runcoord253)
need("RD253-29 hashtag-commit-form-run",
     "via=endEditing" in runcoord253
     and "via=commit-other-block" in runcoord253
     # 同步体迁 flushUnsyncedEdit（RunSpan，
     # fix_plain_text_enter_sync 血统）：提交
     # 拍 commit-form 随迁，三面合计计数。
     and runcoord253.count("EDIT hashtag commit-form")
         + runspan253.count("EDIT hashtag commit-form") >= 3)
# RD253-30..33 行内残留轮4（Revyl fix2 复测：
# Bold/Italic 种子替换无标记无样式、Code 灰
# 底消失、Hashtag #ZZ 黑；Strike/Highlight/
# Formula/Link 已通）：统一字面标记 + derive
# 单点恒涂（内文样式/标签蓝），runs 种子路
# 与 F-2 抑制退役（负对照），Diag 登记。
diagcov253 = rd("MomentDiagCoverage.swift")
hashtag253 = rd("MomentEditorHashtag.swift")
need("RD253-30 inline-derive-paint",
     "paintInlineMarks" in inline253
     and "repaintInlineMarks" in inline253
     and "momentInlineMark" in inline253
     and "inlineMarkSpans" in modelmd
     and "EDIT inline mark" in inline253
     and '"EDIT inline mark"' in diagcov253)
need("RD253-31 runs-seed-gone",
     '"text": seed, act: true' not in slash
     and "markRunRange(b, start: s" not in slash)
need("RD253-32 hashtag-always-paint",
     "forming: Bool" not in hashtag253
     and "formTags" not in inline253
     and "formed_while_typing" in rd(
         "MomentBridgeUITestHashtag.swift")
     and "literal_before_enter" not in rd(
         "MomentBridgeUITestHashtag.swift"))
need("RD253-33 block-repaint",
     "InlineDerive.repaint(" in textcoord253
     and "EDIT hashtag derive" in textcoord253)
# RD253-34..36 hashtag 失焦转预览（Revyl
# fix3 复测：#ZZ 编辑态蓝、失焦黑字且层级仍
# 可编辑 TextArea '#ZZ\n'，其余行内项失焦变
# 静态文字）：有效分类单点改判 rich（FFI
# none + 标签段）、只读面同源、预览涂装 Diag
# 成链、桥景回车提交转预览期望（旧拆块成形
# 期望退役负对照）、导出面直读 FFI 不经改判
# （负对照防口径漂移）。
modelmd253 = rd("MomentEditorModelMd.swift") + rd("MomentEditorModelMdHandoff.swift")  # 交接面拆分后并读（2026-12-09 合流体量拆分）
export253 = rd("MomentExportBlocks.swift")
need("RD253-34 hashtag-preview-kind",
     "static func effectiveMdKind" in hashtag253
     and "HashtagScan.ranges(in: text)" in hashtag253
     and '("rich", tags)' in hashtag253
     and "EDIT hashtag preview-kind" in hashtag253
     and "effectiveMdKind(" in modelmd253
     and "effectiveMdKind(" in inline253
     and "mdClassify(text: b.text)" in export253
     and "effectiveMdKind" not in export253)
need("RD253-35 hashtag-preview-paint-diag",
     "EDIT hashtag preview-paint" in mdviews253b
     and '"EDIT hashtag preview-kind"' in diagcov253
     and '"EDIT hashtag preview-paint"' in diagcov253)
need("RD253-36 hashtag-preview-scenario",
     "tag_preview_on_enter" in rd(
         "MomentBridgeUITestHashtag.swift")
     and "previewCarrier(" in rd(
         "MomentBridgeUITestHashtag.swift")
     and "tag_formed_on_enter" not in rd(
         "MomentBridgeUITestHashtag.swift"))
# RD253-37 光标回车根治（合并并集：清单批
# 占用 16..36，本锁顺延）（2026-12-08）：typing
# Attributes 单点带段落样式（七赋值面全走
# Marks.typingAttributes、无裸字典残留）/ caret
# 高钳制已按用户 2026-12-08 裁定去除（原生
# 光标直通；改判 2026-12-10 RD253-60：空段
# 间距钳制致光标短竖条，caretRect 仅空段作
# 用域按行盒高展开、非空直通，缺席锁退役）
# / present 单次落点记行。
marks253 = rd("MomentMarks.swift")
runview253 = rd("MomentEditorRunView.swift")
runlayout253 = rd("MomentEditorRunLayout.swift")
text253 = rd("MomentEditorText.swift")
textcoord253 = rd("MomentEditorTextCoordinator.swift")
need("RD253-37 caret-enter",
     "static func typingAttributes(" in marks253
     and ".paragraphStyle: paragraphStyle" in marks253
     and "typingAttributes = [" not in runview253
     and "typingAttributes = [" not in runcoord253
     and "typingAttributes = [" not in text253
     and "typingAttributes = [" not in textcoord253
     and "r.size.height = 20" not in textview253
     and "willMigrate" in runlayout253
     and "EDIT caret present" not in runlayout253)  # 310 诊断瘦身改判：present 中间态删行，终态认 run present
# RD253-38 行距/滚动锚根治（合并并集：清单批占用 16..37，本锁顺延）（2026-12-08）：
# typingAttributes 刷新单点 + 程序化落点两面
# 同拍刷新（防 spacingBefore 残留步长 33/45）/
# 滚动锚 1pt 标记不锚弹性热区 + 位移锚记行。
content253 = rd("MomentEditorViewContent.swift") + rd("MomentEditorCaretFollow.swift")  # SZ216 合读面
need("RD253-38 rhythm-scroll-anchor",
     "func refreshTypingAttributes(" in runcoord253
     and "in: tv.textStorage" in runcoord253
     and 'reason: "deliver"' in runlayout253
     and 'reason: "deliver"' in runview253
     and "typingAttributes = Marks" not in runview253
     # 同步面 applySegmentStyle 随 flush 单点
     # 迁 RunSpan（fix_plain_text_enter_sync）。
     and "applySegmentStyle" in runspan253
     and "applySegmentStyle" in runview253
     and "setContentOffset" in content253
     and "editorRevealMargins" in content253
     and "adjustedContentInset" in content253
     and "caretMarkerWinYByKey" not in content253
     and "kbTopWinY" in content253
     and "noteCaretWinBottom" in runlayout253
     and "EDIT caret reveal" in content253
     and "EDIT caret scroll" not in content253
     and "adjBottom=" in content253
     and "caretBottom=" in content253)  # RD253-38 304 改判：滚动锚认 contentMargins 声明账+预言落点直写，旧 marker/delta/clamped 三账与命令式 inset 写零残留为负对照
# RD253-39 面板卡死根治 + 控件裁定（2026-12-08
# 真机四面卡死）：量测通道同值不发布（caretWin
# Bottom/liveSel/height 三面守卫）/ pending 同拍
# 消费清零无 async 饿死 / 面板动态高 belowSpace
# 优先行下 / 浏览锚跟随 / 胶囊居中 + 选中条定宽
# 4 槽 / 分享图标光学上移。
menus253 = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面
slashdetect253 = rd("MomentEditorModelSlashDetect.swift")
diagview253 = rd("MomentDiagView.swift")
need("RD253-39 panel129-freeze",
     "abs(rect.maxY - caretWinBottom) > 0.5"
         in rd("MomentEditorModel.swift")
     and "ed.liveSelHasRange != hasRange" in runcoord253
     and "ed.liveSelHasRange != hasRange" in textcoord253
     and "abs(b.height - box.height) > 0.5" in runlayout253
     and "EDIT caret deliver consumed" not in nav253  # 310 诊断瘦身改判：consumed 中间态删行，skip 分叉保留
     and "EDIT caret deliver skip" in nav253
     and "DispatchQueue.main.async" not in runlayout253.split("func deliverFocusCaret")[1].split("func refreshEdgePresentations")[0]
     and "belowSpace" in menus253
     and "slotW * 4 + 18" in menus253
     and "notePanelAnchor(blockId:" in slashdetect253
     and ".offset(y: -1.5)" in diagview253)
# RD253-40 CJK 斜体合成倾斜（2026-12-09 用户
# 报粗斜体无效）：traitItalic 只换 SF 斜体面、
# 苹方无斜体面不合成——中文斜体逐像素同普通；
# 描述符矩阵倾斜单点只施 CJK 段（拉丁真斜体
# 不双倾；.obliqueness 在 TextKit 2 不生效实
# 测退役），attributed + 编辑面涂装双消费、
# 清涂摘矩阵。负对照：矩阵构造只许 Marks 单
# 点 + 清涂身份矩阵一处。
need("RD253-40 cjk-italic-skew",
     "applyCJKItalicSkew" in marks253
     and ".matrix" in marks253
     and "applyCJKItalicSkew" in inline253
     and "cgAffineTransform: .identity" in inline253
     and ".obliqueness" not in marks253
     and ".obliqueness" not in inline253)
# RD253-41 CJK 粗体加档（2026-12-09 用户真机
# 判读中文粗体与常规无异）：苹方封顶 Semibold
# 无更重字面，负描边宽合成加粗只施 CJK 段
# （拉丁不双重），attributed + 编辑面双消费、
# 清涂摘描边。负对照：描边构造只许 Marks 单点。
need("RD253-41 cjk-heavy-bold",
     "applyCJKHeavyBold" in marks253
     and ".strokeWidth" in marks253
     and "applyCJKHeavyBold" in inline253
     and "removeAttribute(.strokeWidth" in inline253
     and ".strokeWidth" not in inline253.replace(
         "removeAttribute(.strokeWidth", ""))
# RD253-42（原 h3flash 线 RD253-40，合流顺延）H3 完成渲染闪白条根治（2026-12-09
# 用户实报：/ 插入标题3级点完成、渲染标题期
# 间原处闪两行白条）：行身份恒锚块 id 无宿主
# 前缀（run→single 交接同身份槽换宿主、不走
# 插入/移除转场）+ 编辑→预览交接单点无动画
# 事务（清 editing 与尾随物化同帧）+ 行转场
# 恒 identity；负对照：旧 run-/list- 前缀键
# 与两协调器直清 editing 形态零残留。
runmap253 = rd("MomentEditorRunMap.swift")
need("RD253-42 h3-flash-handoff",
     '"run-" +' not in runmap253
     and '"list-" + host.id' not in runmap253
     and "return blocks.first?.id" in runmap253
     and "func endEditingToPreview(" in modelmd253
     and "txn.disablesAnimations = true" in modelmd253
     and "EDIT md handoff" in modelmd253
     and "endEditingToPreview(eid)" in runcoord253
     and "endEditingToPreview(" in textcoord253
     and "editingBlockId = nil" not in runcoord253
     and ".transition(.identity)" in content253)
# RD253-43（原 tododone 线 RD253-40，合流顺延）待办完成态双面达位（2026-12-09
# 用户裁定打勾=删除线+muted）：真型建串/
# repaint 收尾/键入属性三面同覆写，MD 预览
# 任务项经 MdSegsView done 同单点涂装。
mdviews253b = rd("MomentMdViews.swift")
need("RD253-43 todo-done-style",
     "applyDoneStyle(m, block: block)" in inline253
     and "applyDoneStyle(storage, done: true" in inline253
     and "doneOverlay" in marks253
     and "T.doneTextUI" in marks253
     and "applyDoneStyle" in mdviews253
     and 'item["checked"]' in mdviews253)
# RD253-44（原 todoalign 线 RD253-42，合流顺延）待办双形态几何同构（2026-12-09
# 用户裁定种子须用 / 渲染构建）：TodoGeom
# 单点账 leading8+slot44+gap10=textStart62，
# 真型三面（游程钮/段缩进/BlockRow）与 MD
# 预览任务项共用，MD 布局高不被命中槽撑高。
tokens253 = rd("MomentIcons.swift")
runlayout253 = rd("MomentEditorRunLayout.swift")
runmap253 = rd("MomentEditorRunMap.swift")
blockrow253 = rd("MomentEditorBlockRow.swift")
need("RD253-44 todo-geometry-single-source",
     "enum TodoGeom" in tokens253
     and "textStart: CGFloat = leading + slot + gap" in tokens253
     and "TodoGeom.leading" in runlayout253
     and "TodoGeom.textStart" in runmap253
     and "TodoGeom.slot" in blockrow253
     and "TodoGeom.slot" in mdviews253
     and "TodoGeom.leading" in mdviews253
     and "markerAttachmentY" in mdviews253)
# RD253-45 MD 节奏调优（2026-12-09 用户裁定双端
# 按交互/UIUX 调优）：MD 预览子块 spacing 与游
# 程段间 gap 同源 6（编辑↔渲染零跳变），标题净
# 顶距与 Web margin-top .65em 同档（2026-12-10 收紧：
# 预览补差 11/8/6/5、游程 topPad 11/8/6/5），
# 列表项距 2 与列表游程同源。负对照：旧 spacing
# 10 与旧补差 25/18.75 零残留。
need("RD253-45 md-rhythm-tune",
     "spacing: 6, mode: .route" in mdviews253
     # 308 B 件整替改判：标题补差认编译 spacingBefore 分级值。
     and "before += level" in mdviews253
     and "? 11" in mdviews253
     and "22.6" not in mdviews253 and "18.75" not in mdviews253
     and [int(a) for a, _ in re.findall(
         r"b\.level (?:<=|==) (\d+) \? (\d+)",
         runmap253)] == [1, 2, 3]
     and "emptyParagraphLineHeight" in runmap253
     and "RunStyle.emptyParagraphLineHeight" not in runview253  # 224 量测整替系统、钳高支退役
     and "maximumLineHeight = 10" not in runmap253
     and viewcontent253.count("gapHotZone(after: unit)") == 2
     and "gapHotZone(after: unit)\n                        .padding(.bottom, 6)" not in viewcontent253
     and "gapHotZone(after: unit)\n                    .padding(.bottom, 6)" not in viewcontent253)
# RD253-46 引用/callout 预览面收宽（任务21，
# 用户 2026-12-09 评估矩阵：有面块随文本自适
# 配、编辑预览同宽）：子块 fitWidth 全程传播、
# 承载按最长行宽回报尺寸。改判（2026-12-28
# [378]）：只双栏填栏、单列收宽保留——条件
# 满宽帧（wideTop/fillColumn ? .infinity :
# nil）在位，无条件满宽帧仍零残留为负对照。
# 308 B 件整替改判：引用/callout 收宽认面自然宽+双栏 fillWidth 填栏，
# 单列不填（fillWidth: ctx.wide），旧 fitWidth 传播零残留。
need("RD253-46 quote-callout-preview-fit",
     mdviews253.count("fillWidth:") >= 2
     and "topLevel && ctx.wide" in mdviews253
     and "fillWidth: Bool" in mdviews253
     and "fillWidth ? textWidth" in mdviews253
     and "fitWidth: true" not in mdviews253
     and "maxWidth: wideTop" not in mdviews253)
# RD253-47 代码块预览/编辑面收宽（任务24，任
# 务21 评估矩阵尾巴：代码自适配封顶、面宽 =
# 最长行封顶容器、长行横滚）：预览 Width-
# CappedLayout 同步派生 min(理想宽, 提议宽)、
# 编辑 BlockTextView 最长行量测回报 + 行盒去
# Spacer/满宽帧，交接同口径。负对照：预览代
# 码面 maxWidth infinity 满宽帧零残留。
# 改判（第五合流，SZ216）：WidthCappedLayout 按作用拆 MomentMdWidth-
# CappedLayout.swift，定义腿改指新文件、消费腿留 MdBlockViews，判据不变。
# 308 B 件整替改判：代码面自然宽封顶文宽+超宽 overlay 横滚（收宽同
# 口径），旧 WidthCappedLayout 零残留；编辑面同宽腿不变。
need("RD253-47 code-preview-edit-fit",
     "struct WidthCappedLayout" not in layout253
     and "codeNaturalWidth" in mdviews253
     and "faceOverlays" in mdviews253
     and "longestLineWidth" in text253
     and "block.type != \"codeBlock\""
     in blockrow253)
# RD253-49（合流顺延：46/47 quotefit、48 分享预览）待办单行文本
# 下沉根治（2026-12-09 用户真机判读+模拟器插桩
# 量测）：游程基线计入 typographicBounds 纵偏移
# （段前距 6，旧漏计圆心高 6pt）；MD 预览/
# BlockRow 圆心以 TodoGeom.firstLineCenterOffset
# 字体度量单点锚首行字形中心（旧布局高/2 锚
# 下沉约 10pt、BlockRow 整行居中）。负对照：
# 对称负 padding 与 todo .center 对齐零残留。
need("RD253-49 todo-vcenter-glyph-anchor",
     "firstLineCenterOffset" in tokens253
     and "line.typographicBounds.origin.y" in runlayout253
     and "markerAttachmentY" in mdviews253
     and "firstLineCenterOffset" in blockrow253
     and 'block.type == "todo"\n                ? .center' not in blockrow253)
# RD253-48 HTML 分享预览自备图（任务25，
# 2026-12-09 用户真机实报 QL 缩略图卡空白）：
# ShareSheet 有预览图走 SharePreviewItemSource
# LPLinkMetadata、单篇/多选 HTML 同经
# ExportSharePreviewRenderer 同文档首屏渲染，
# 无图回落裸 URL。负对照：HTML 出口不再直走
# exportFile 裸分享（Panels 无 html 裸调用）。
app253 = rd("MomentApp.swift")
pdf253 = rd("MomentExportPdf.swift") + rd("MomentExportSharePreview.swift")
panels253 = rd("MomentEditorViewPanels.swift") + rd("MomentExportPanel.swift")
multi253 = rd("MomentHomeMultiSelect.swift")
need("RD253-48 html-share-preview",
     "SharePreviewItemSource" in app253
     and "LPLinkMetadata" in app253
     and "meta.imageProvider" in app253
     and "ExportSharePreviewRenderer" in pdf253
     and "takeSnapshot" in pdf253
     and "EXPORT share preview" in pdf253
     and "exportHTMLShare" in panels253
     and "ExportSharePreviewRenderer.render" in multi253
     and 'format: "html"' not in panels253)
# RD253-50 标题/引用组字自动退出根治（任务28，
# 2026-12-09 用户真机+模拟器复现）：组字期
# didChange 平移段账（EDIT compose shift）、
# 选区回调组字期不迁移 editingBlockId；预览
# 点按内容底缘判据（旧过半判据零残留）。
need("RD253-50 compose-session-hold",
     "EDIT compose shift" in runcoord253
     and "组字期选区不迁移会话" in runcoord253
     and "inkFrame" in mdviews253
     and "EDIT md tap" in mdviews253
     and "boxH / 2" not in mdviews253)
# RD253-52 拾起预览单因子等比（合流顺延，原50）（任务31，2026-12-09
# 用户真机判读：未编辑态长按文本/MD 块拾起预览
# 压扁）：DragLift.uniformScale 双轴之小者单点，
# BlockRow 活视图/RunRow 快照/抓握补偿三面同消费，
# 预览高随块高动态派生、纵横比恒等。负对照：
# BlockRow 双轴 scaleEffect(x:y:) 与单轴转发
# liftScale( 零残留。
drag253 = rd("MomentDragLift.swift")
blockdrag253 = rd("MomentEditorBlockRowDrag.swift")
runrow253 = rd("MomentEditorRunRow.swift")
need("RD253-52 pickup-uniform-scale",
     "static func uniformScale" in drag253
     and "min(scale(for: width), scale(for: height))"
     in drag253
     and "liftUniformScale" in blockrow253
     and "DragLift.uniformScale" in blockdrag253
     and "DragLift.uniformScale" in runrow253
     and ".scaleEffect(\n            x:" not in blockrow253
     and "func liftScale(" not in blockdrag253)
# RD253-53 拾起手感打磨（合流顺延，原51）（任务34）：运动/触感
# 令牌单点 DragLift、按压充能 arm/end 双面、
# 取消回落核心、落点刻度同源账、菜单弹簧入
# 场。负对照：散写弹簧字面与瞬时取消路零残留。
menus253 = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面
runlayout253 = rd("MomentEditorRunLayout.swift")
need("RD253-53 pickup-polish",
     "static var liftSpring" in drag253
     and "static var settleSpring" in drag253
     and "enum Haptics" in drag253
     and "onPressArm" in rd("MomentDrag.swift")
     and "pressArm(id:" in blockrow253
     and "pressingId" in blockrow253
     and "func dragCancelCore" in blockdrag253
     and "dragFallbackTarget(from: from)"
         in rd("MomentEditorModelDragExport.swift")
     and "Haptics.targetTick" in blockdrag253
     and "Haptics.delete" in menus253
     and "dragCancelCore" in runlayout253
     and ".spring(response: 0.22" not in blockrow253
     and "editor.clearDragState(for: block.id)\n    }\n\n    /// 行纵向偏移"
         not in blockdrag253)
# RD253-51 旧端保真（合流顺延，原50）（任务32，止损门不过后前置
# 改造）：未知 typed 行内节点占位 run（显纯文
# 本+_atom 原节点往返）、Marks 原子属性穿回读、
# 键入继承剥 _atom、childrenFrom 原节点还原、
# HTML 导出原始 children 递归。负对照：runsFrom
# 不再整节点跳过 typed 子节点（占位分支在场）。
libtypes253 = rd("MomentLibraryTypes.swift")
marks253 = rd("MomentMarks.swift")
expinlines253 = rd("MomentExportInlines.swift")
expblocks253 = rd("MomentExportBlocks.swift")
need("RD253-51 opaque-atom-fidelity",
     "isOpaqueAtom" in libtypes253
     and '"_atom": c' in libtypes253
     and "atomPlainText" in libtypes253
     and "moment.atom" in marks253
     and 'removeValue(forKey: "_atom")' in marks253
     and "html(children:" in expinlines253
     and "innerHtml(b)" in expblocks253
     and "runs: b.runs" not in expblocks253)
# RD253-54 FFI checksum 双侧奇偶（0.9.133 真机闪
# 退根治）：出包链自带 cargo 重建静态库 + 链接前
# 后双跑奇偶门。负对照：奇偶脚本缺失/任一门被摘
# 即红（存量静态库直链形态退役）。
need("RD253-54 ffi-checksum-parity",
     "cargo build -p moment-ffi" in rd("build-app2.sh")
     and "check_ffi_checksum_parity.py"
         in rd("build-app2.sh")
     and "check_ffi_checksum_parity.py"
         in rd("build-app2.d/10-tail.sh")
     and "apiChecksumMismatch"
         in rd("../bindings/moment_ffi.swift")
     and "FFI CHECKSUM PARITY FAIL" in rd(
         "../../../../scripts/"
         "check_ffi_checksum_parity.py"))
# RD253-55 拾起预览留白归一（2026-12-09 用户真机
# 图证：待办预览贴底/顶大/右空，扩围 / 全项）：
# DragLift 留白令牌单点（padH12/padV10/radius14）、
# 游程快照墨迹界扫描、BlockRow 按型墨迹表 + MD
# 内容界喂点（2026-12-11 体检线3 墨迹账迁
# MdInk 单点，锁随迁）、LiftFrame 四边
# 内距；Web drag.js 同
# 值同式。负对照：令牌/墨迹扫描/双端消费任一缺
# 失即红；有面块恒等距（insets nil 路）在场。
need("RD253-55 pickup-preview-padding",
     "static let previewPadH: CGFloat = 12" in drag253
     and "static let previewPadV: CGFloat = 10" in drag253
     and "static func frameInsets" in drag253
     and "inkScan" in runlayout253
     and "snapInsets" in runrow253
     and "liftFrameInsets" in blockdrag253
     and "inkWidth" in rd("MomentMdSingleHost.swift")  # 308 B 件整替：墨迹宽认编译账
     and "var insets: EdgeInsets?" in (rd("MomentTokens.swift") + rd("MomentGlass.swift"))
     and "PREVIEW_PAD_H = 12" in rd(
         "../../web/src/editor/js/drag.js")
     and "inkRectOf" in rd(
         "../../web/src/editor/js/drag.js"))
# RD253-56 Duo 竖栏沉浸（2026-12-09 用户实报折叠
# 侧边黑带）：DuoChrome 单点判定（trailing 安全区
# ≥60）、根背景延展、返回/更多迁竖栏。用户同日
# 裁定编辑页标题胶囊与头像恢复原 iPhone 布局：
# titleDock 单点双消费（普通/竖栏同坞）、头像恒
# 72、竖栏段零 avatarButton。负对照：判定/延展/
# 双消费任一缺失或头像回迁竖栏即红；非竖栏设
# 备 hasRail 恒假。中心线改判（2026-12-18 展开
# 竖钮偏左根治）：字面量 48 改认中心线令牌
# railCenterFromTrailing（三形态环心像素量测
# 47.7–48.0），修正式锁令牌形、旧字面量式退役。
eh253 = rd("MomentEditorHeader.swift")
rail253 = eh253.split("railHeaderOverlay", 1)[-1].split(
    "headerOverlay", 1)[0]
need("RD253-56 duo-rail-immersive",
     "barTrailing >= 60" in rd("MomentDuoRail.swift")
     and ".ignoresSafeArea()" not in rd(
         "MomentDuoRail.swift")
     and "DUO chrome win=" in rd("MomentDuoRail.swift")
     # 根背景延展形态改判（fix_ios_keyboard_
     # white_corners）：默认 regions 改显式
     # [.container, .keyboard]，竖栏延展不变。
     and "[.container, .keyboard]" in rd(
         "MomentApp.swift")
     and "railHeaderOverlay" in eh253
     and eh253.count("titleDock") >= 3
     and "AvatarView(size: duo.editorDockHeight," in eh253
     and "var chromeScale" in rd("MomentDuoRail.swift")
     and "var titleLimit" in rd("MomentDuoRail.swift")
     and "duoChrome.chromeScale" in (rd(
         "MomentEditorMenus.swift") + rd(
         "MomentEditorMdBar.swift"))  # SZ216 合读面：chromeScale 消费随 mdBarLayer 迁 MdBar
     and "hasRail ? 56" not in eh253
     and "avatarButton" not in rail253
     and "backButton" in rail253
     and "moreCapsule" in rail253
     and "railBody" in rd("MomentHomeHeader.swift")
     and rd("MomentHomeHeader.swift").count(
         "railButtonSize") >= 5
     and "46 * duo.chromeScale" not in rd(
         "MomentHomeHeader.swift")
     and "railSearchIcon" in rd(
         "MomentHomeHeader.swift")
     and "railTopPad" in rd(
         "MomentHomeHeader.swift")
     and "railColumnWidth" in rd(
         "MomentHomeHeader.swift")
     and "chromeScale" in rd("MomentHomeHeader.swift")
     and "chromeScale" in rd("MomentSettings.swift")
     and "var railCenterOffsetX" in rd(
         "MomentDuoRail.swift")
     and "railCenterFromTrailing" in rd(
         "MomentDuoRail.swift")
     and "barTrailing / 2 - Self.railCenterFromTrailing" in rd(
         "MomentDuoRail.swift")
     and "railOffsetX" in rd(
         "MomentHomeHeader.swift")
     and "railOffsetX" in rd(
         "MomentEditorHeader.swift")
     and "var chromeTopPad" in rd(
         "MomentDuoRail.swift")
     and "chromeTopPad" in rd(
         "MomentHomeHeader.swift")
     and "chromeTopPad" in rd(
         "MomentEditorHeader.swift")
     and "chromeTopPad" in rd(
         "MomentSettings.swift")
     and "72 * duo.chromeScale" in rd(
         "MomentHomeHeader.swift")
     and 'ChromeView(title: Lang.t("recycle.title")' in rd("MomentRecycleBin.swift")  # 272批G：页头缩放收 ChromeView 单点，回收直读 chromeScale 退役
     and "MomentDuoRail.swift" in rd("build-app2.d/01-core.sh"))
# RD253-57 行内原子 iOS（一期 quote/callout +
# 二期短代码 codeBlock，2026-12-10 改判：旧
# 「代码不入白名单」负对照随二期单行短代码
# 落地退役）：一格占位坐标账（atomPlaceholder
# 三面同账）+ attachment 面同 MdFace（代码臂
# 等宽 13+代码面底）+ 斜杠段内插入/整段
# forge 分流（代码选区多行内容门不升格）+
# 点按子编辑（代码等宽+换行折空格）+
# childrenFrom 占位还原 + HTML mn-atom-code/
# PDF 原子面 + 复制展开/粘贴摘占位。改判
# （2026-12-12 用户裁定除表格外全型原子化）：
# 型集单源 BlockKind.inlineAtomTypes（标题/
# 待办/列表/公式/分隔/媒体入集）、逐型面+
# 子编辑 chip、table 拆段保文本；负对照只留
# 表格/卡块不入集、多行嵌段 codeBlock 不升
# 格（内容门）、未知原子不透明保真（RD253-51）。
atomface253 = rd("MomentMdFace.swift")
slash253 = rd("MomentEditorModelSlashDetect.swift")
textview253 = rd("MomentEditorTextView.swift")
# 308 PDF叠字件拆册：pdfAtomified/atomDelegate 迁 DrawList、调用在 DrawFlow，合读三册（机制不变）
pdf253 = rd("MomentExportPdf.swift") + rd("MomentExportPdfDrawFlow.swift") + rd("MomentExportPdfDrawList.swift")
need("RD253-57 inline-atom-ios",
     "atomPlaceholder" in libtypes253
     and "isInlineAtom" in libtypes253
     and "canonicalAtomType" in libtypes253
     and "inlineAtomTypes" in rd(
         "MomentBlockKind.swift")
     and '"heading", "todo"' in rd(
         "MomentBlockKind.swift")
     and '"image", "imageTextRow", "gallery"'
         in rd("MomentBlockKind.swift")
     and "atomSlashActs" in rd(
         "MomentAtomKind.swift")
     and "splitSegmentForTable" in rd(
         "MomentAtomKind.swift")
     and "atomWithBody" in rd(
         "MomentAtomKind.swift")
     and "MomentAtomKind.swift" in rd(
         "build-app2.d/06-media-math.sh")
     and 'body.contains("\\n")' in libtypes253
     and "mdFaceCodeBgUI" in atomface253
     and "13 * scale" in atomface253
     and "mono: true" in atomface253
     and "codeBlock multiline" in slash253
     and "newline-fold" in slash253
     and "mn-atom-code" in expinlines253
     and ".mn-atom-code{" in rd(
         "MomentExportStyles.swift")
     and "atomTitleKey" in rd(
         "MomentEditorViewPanels.swift")
     and "slash.code_block" in rd(
         "MomentAtomKind.swift")
     and "makeInlineAtom" in libtypes253
     and "enum InlineAtomFace" in atomface253
     and "mdFaceCalloutBgUI" in atomface253
     and "NSTextAttachment" in marks253
     and "InlineAtomFace.render" in marks253
     and "shouldInsertInlineAtom" in slash253
     and "applyInlineAtomSlash" in slash253
     and "commitAtomEdit" in slash253
     and "openAtomEdit" in textview253
     and "handleAtomTap" in textview253
     and "cancelsTouchesInView = false" in textview253
     and "EDIT atom copy expand" in textview253
     and "mn-atom-quote" in expinlines253
     and "mn-atom-callout" in expinlines253
     and ".mn-atom{" in rd("MomentExportStyles.swift")
     and "pdfAtomified" in pdf253
     and "atomDelegate" in pdf253
     and "EDIT atom" in rd("MomentDiagCoverage.swift"))
# RD253-58 行内原子 core 取材消费（合入 core 路
# 后）：摘要/标签取材单源切 paragraphSources-
# Json（段首原子下钻/原子内标签），本端首子/
# 直属自算退役（仅 FFI 解析失败回退保留）；绑
# 定含新两函（checksum 奇偶另门）。负对照：
# HomeDerive 不再以 kids.first text 为摘要主路
# （回退臂在 paraSources 内、主路恒 FFI）。
derive253 = rd("MomentHomeDerive.swift")
need("RD253-58 inline-atom-core-sources",
     "paragraphSourcesJson(" in derive253
     and "paraSources" in derive253
     and "flushedNode()" in derive253
     and "paragraphSourcesJson" in rd(
         "../bindings/moment_ffi.swift")
     and "inlineAtomMdLineChildrenJson" in rd(
         "../bindings/moment_ffi.swift"))
# RD253-59 三指撤销横幅面复用（2026-12-10 用户
# 问）：UndoGestureBar 面走标题胶囊同栈
# glassControl 单点、钮色 textMainUI 令牌；负对
# 照手写 systemChromeMaterial 异栈零残留。
drag253 = rd("MomentDrag.swift")
need("RD253-59 undo-bar-glass-reuse",
     "glassControl(" in drag253
     and "T.textMainUI" in drag253
     and "UIBlurEffect(style:" not in drag253)
# RD253-60 空段光标高解耦（2026-12-10 用户真机
# 实报空白行蓝色竖条变短）：空段行高钳制只收
# 间距，光标呈现按 ceil(字体行高×段行高倍数)
# +2 展开居中（确切量测：原生36.0pt、行盒
# 34.0pt、字体行高20.0pt）；非空段原生直通。
# 负对照：恒高钳制字面零残留。
need("RD253-60 system-caret-super-clamp",
     textview253.count("override func caretRect(") == 1
     and "super.caretRect(for: position)" in textview253
     and "caretBaseline" not in textview253)
# RD253-61 引用直打自动退出根治（2026-12-10
# 用户真机：引用点进编辑态段末输入数字/英文
# 一位即退出、中文正常）：选区回调在原生变更
# 在途（pendingEdit 在位、didChange 未消费段
# 账未平移）时不迁移会话，与组字守卫同口径；
# Diag 决策行 EDIT sel pending-edit hold。
need("RD253-61 pending-edit-session-hold",
     "pendingEdit != nil" in runcoord253
     and "EDIT sel pending-edit hold" in runcoord253
     and "原生变更在途同口径" in runcoord253)
# RD253-62 引用直打二报根治（27.2 模拟器
# Diag 实证 run 48498099922）：不经
# shouldChange 的原生写入无 pendingEdit
# 账，选区先迁尾随段、同步误归尾随段。
# 长度差非零即在途：选区不迁移，didChange
# 按插入点归编辑段。Diag EDIT sel
# unsynced hold / EDIT run sync-editing。
need("RD253-62 unsynced-session-hold",
     "unsyncedDelta(tv) != 0" in runcoord253
     and "EDIT sel unsynced hold" in runcoord253
     # 缺账同步调用随 flush 单点迁 RunSpan
     # （fix_plain_text_enter_sync 血统）。
     and "syncFallbackTarget(tv)" in runspan253
     and "func syncFallbackTarget" in runspan253
     and "EDIT run sync-editing" in runspan253)

# RD253-63 回车前冲刷（fix_plain_text_enter_
# sync，2026-12-10 新建首行回车二行消失）：
# shouldChange 分发前 flushUnsyncedEdit 对账
# 未同步原生写入（pending/长度差/组字提交
# 三分证），同步体单点在 RunSpan、didChange
# 同点消费；Diag EDIT run flush-enter。
# 负对照：分发前无冲刷的旧序零残留（段账
# 切分前必经 flush，顺序锁）。
need("RD253-63 enter-flush-unsynced",
     "func flushUnsyncedEdit" in runspan253
     and "EDIT run flush-" in runspan253
     and 'flushUnsyncedEdit(tv, reason: "didChange")'
         in runcoord253
     and runcoord253.index("flushUnsyncedEdit(tv, reason:")
         < runcoord253.index("let idxs = runMap.segmentIndices")
     and "分发前冲刷未同步原生写入" in runcoord253)
# RD253-64 split 落点同拍迁移会话 + 组字认
# 光标段：landEditingSession 单点（模型 op
# 源段守卫 + deliverFocusCaret 兜底），组字
# 平移认 marked 起点段、缺账同步认插入点段；
# Diag EDIT session land / compose shift
# via=marked-start / run sync-point。负对照
# 组字先认 editingBlockId 旧序零残留。
modelblocks253 = rd("MomentEditorModelBlocks.swift")
modelnav253 = rd("MomentEditorModelNav.swift")
need("RD253-64 session-land-compose-cursor-seg",
     "func landEditingSession" in modelnav253
     and "EDIT session land" in modelnav253
     and 'via: "split"' in modelblocks253
     and 'via: "deliver"' in runlayout253
     and "via=marked-start" in runcoord253
     and "EDIT run sync-point" in runspan253
     and "目标段认 marked 起点段" in runcoord253)
# RD253-65 空段钳制不入 typing：paragraph-
# Style clampEmpty 参数、refreshTyping-
# Attributes 恒传 false；呈现/量测钳制保留
# （emptyParagraphLineHeight 单点仍在）。
need("RD253-65 typing-no-empty-clamp",
     "clampEmpty: Bool = true" in runmap253
     and "clampEmpty: false" in runcoord253
     and "emptyParagraphLineHeight" in runmap253
     and "钳制只归空段呈现/量测" in runmap253)
# RD253-66 拾起内收放开双端：iOS frameInsets
# 与 Web frameInsetsOf 旧 -pad*4 钳制零残留、
# 墨迹裁盒后精确内收；Web 框几何按墨迹界逆
# 映射（空白带不除缩放因子）。卡面等距外扩
# 负对照：liftInset 回落支保留。
dragjs253 = rd("../../web/src/editor/js/drag.js")
draglift253 = rd("MomentDragLift.swift")
need("RD253-66 pickup-inset-open",
     "min(max(v, -pad * 4), pad)" not in draglift253
     and "Math.max(v, -pad * 4)" not in dragjs253
     and "ink.intersection" in draglift253
     and "内收恒放开" in draglift253
     and "ins.ink.w + 2 * PREVIEW_PAD_H / sx"
         in dragjs253
     and "Radius.liftInset" in draglift253)
# RD253-67 滚动手势仲裁单点（fix_ios_scroll_
# jank_press_state）：充能 arm 延迟静止证明、
# pan 始取消按压会话、窗口位移守卫拾起；负
# 对照 touch-down 即 arm 旧形零残留。短篇/
# 长篇同机制（与篇长无关），模拟器双景在册。
drag253 = rd("MomentDrag.swift")
need("RD253-67 scroll-press-arbitration",
     "pressArmDelay: TimeInterval = 0.15" in draglift253
     and "pressChargeDuration" in draglift253
     and "scheduleArm(id: id)" in drag253
     and "scrollPanChanged" in drag253
     and "cancelPressSession" in drag253
     and "verdict=cancel-press" in drag253
     and "schedulePickup(id: id)" in drag253
     and "pressOriginWindow" in drag253
     and "row.onPressArm?()" in drag253
     and drag253.count("onPressArm?()") == 1
     and "scroll-short" in rd("MomentSimScenes.swift")
     and "scroll-long" in rd("MomentSimScenes.swift"))
# RD253-68 状态栏滚动即时评估（续修改判，
# 血统：节流版使翻转检出最坏延迟 +约250ms
# 属打折，用户 2026-12-11 追问后退役）：滚动
# 三触发点恢复 inputChanged 每帧直达；负对
# 照节流通道符号全仓零残留。
sbeng253 = rd("MomentStatusBarEngine.swift")
sbpix253 = rd("MomentStatusBarPixel.swift")
need("RD253-68 statusbar-scroll-immediate",
     (rd("MomentEditorViewContent.swift")
      + rd("MomentEditorHotZone.swift")).count(
         "StatusBarEngine.shared.inputChanged()") == 2
     and "StatusBarEngine.shared.inputChanged()"
         in rd("MomentHomeListRows.swift")
     and "inputChangedFromScroll" not in sbeng253
     and "scrollEvalWork" not in sbeng253
     and "inputChangedFromScroll" not in rd(
         "MomentEditorViewContent.swift")
     and "inputChangedFromScroll" not in rd(
         "MomentEditorHotZone.swift")
     and "inputChangedFromScroll" not in rd(
         "MomentHomeListRows.swift"))
# RD253-70 带下身份门（续修）：已知纯色/文本
# 零采样回 knownData、媒体/未知入带当帧采
# 样、门输入由引擎传值（阈值名不入像素文
# 件，SB-13 单源）、手感四值逐字不变；负对
# 照无门直采旧形（sample 无 dataLuminance
# 参）零残留，翻转场景在册。
need("RD253-70 statusbar-band-gate",
     "case knownData" in sbpix253
     and "func bandGate(" in sbpix253
     and "return .knownData" in sbpix253
     and "STATUSBAR band gate=" in sbpix253
     and "dataLuminance: ctx.dataLuminance" in rd(
         "MomentStatusBarRoot.swift")
     and "ctx.flipThreshold" in sbeng253
     and "case .knownData:" in sbeng253
     and "debounce: TimeInterval = 0.048" in sbeng253
     and "minDwell: TimeInterval = 0.120" in sbeng253
     and "fade: TimeInterval = 0.160" in sbeng253
     and "statusbar-flip" in rd("MomentSimScenes.swift"))
# RD253-69 列表宿主高同值不发布：宿主行盒
# 两路 RowGeometryFeed 尺寸路单写点，
# @Published height 同值写抑制（改判血统
# 2026-12-29：feedHostMetrics 整替两路）。
need("RD253-69 host-height-same-value-no-publish",
     "radius: 0, geoCb:" in rd(
         "MomentEditorRunRow.swift")
     and "if block.height != snap.size.height"
         in rd("MomentEditorBlockRow.swift"))
# RD253-71 按压会话孤儿根治（fix_ios_first_
# line_enter_jitter）：新触点认领前终局旧会话
# （已 arm 必 pressEnd）、arm 延迟任务只在识
# 别器 possible（触点仍在）时点亮；负对照旧
# 形 armed=false 直覆写零残留。首行场景在册。
need("RD253-71 press-session-no-orphan",
     "verdict=end-superseded" in drag253
     and "self.recognizer.state == .possible"
         in drag253
     and drag253.count("armed = false") >= 3
     and "first-line-enter" in rd(
         "MomentSimScenes.swift"))
if problems:
    print("RD253 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD253 OK")
PYEOF
)
if [ "$RD253OUT" = "RD253 OK" ]; then
  ok "RD253-1..70 普查根治（strip 整替 / toggle core 单源 / span 套用 / 选区条项集 / link 记行 / 循环景 / 菜单基线 / 双端表契约 / divider 即渲染 / 跨块关闭 / 未知否决 / strip 记行 / 模拟器清单：焦点转移关面板 / 空骨架粘贴 / 正文混合渲染 / 标记基线 / 斜杠行内：种子选中 / 源码字面标记 / 行内标记弱化 / 高亮不加粗 / 预览标签蓝字 / 链接斜杠抑制 / 复测轮3：标记 lineHeight 推导 / 种子替换标记继承 / hashtag 提交成形 / 轮4：统一字面标记 derive 恒涂 / runs 种子退役 / hashtag 恒蓝 / 单块 repaint / fix3：hashtag 失焦转预览分类单点 / 预览涂装 Diag 成链 / 桥景提交转预览 / 光标回车段落样式单点 / 行距步长恒定+滚动锚+标记继承并集单点）"
else
  bad "RD253 MD 菜单普查根治机制漂移：$RD253OUT"
fi

echo "[254] F10 回车分歧消除机制锁（audit_md_menu_census_20261205 F10、用户 2026-12-05 22:22 裁：原生回车分界单点 mdEnterRoute + 执行单点 mdEnterPerform 双端统一 Web AL 裁决——代码非空行续行/空行提交、列表非空项续项/空项删行提交、其余 kind 提交、Shift 先行臂不入路由；两协调器 MD 臂只调执行单点、续行回 true 本面记账放行、旧无条件 commit 臂退役。本组归静态段，行为判读归装机桥景 md_dual_state/md_dual_state_cycles 两拍步与 Diag EDIT md route 时序对账）"
RD254OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
modelmd = rd("MomentEditorModelMd.swift")
modelblocks = rd("MomentEditorModelBlocks.swift")
textcoord = rd("MomentEditorTextCoordinator.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
diagcov = rd("MomentDiagCoverage.swift")
mddual = rd("MomentBridgeUITestMdDualState.swift") + rd("MomentBridgeUITestMathSteps.swift")  # SZ216 拆分合读面（公式两步迁 MathSteps 册）
cycles = rd("MomentBridgeUITestMdDualStateCycles.swift") + rd("MomentBridgeUITestSlash.swift")  # SZ216 拆分合读面（行内八项步迁 Slash 册）
uieditor = rd("MomentBridgeUITestEditor.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD254-1 路由单点：决策函数在位、两协调器
# MD 臂同点消费（caretLine 单点同式）；旧无
# 条件 commit 臂注释零残留（负对照）。
need("RD254-1 route-def",
     "func mdEnterRoute" in modelmd
     and "func mdEnterPerform" in modelmd
     and "static func mdCaretLine" in modelmd)
need("RD254-1 route-consumers",
     "mdEnterPerform(" in textcoord
     and "mdEnterPerform(" in runcoord
     and "mdCaretLine(" in textcoord
     and "mdCaretLine(" in runcoord)
need("RD254-1 old-arm-gone",
     "MD 编辑态回车 = 提交生效" not in textcoord
     and "MD 编辑态回车 = 提交生效" not in runcoord)
# RD254-2 四路齐备：kind 分界（code/list/
# 其余）+ 路由名四值（Diag 决策行同源）。
need("RD254-2 kind-branches",
     'case "code", "formula":' in modelmd
     and 'case "list":' in modelmd)
need("RD254-2 route-names",
     '"newline"' in modelmd
     and '"next-item"' in modelmd
     and '"drop-item"' in modelmd)
# RD254-3 项形解析镜像：任务次项未勾选骨
# 架 + 有序自增（Web mdItemOf 同规）。
need("RD254-3 item-grammar",
     "static func mdListItem" in modelmd
     and '"- [ ] "' in modelmd
     and "n + 1" in modelmd)
# RD254-4 两 op：续项（落点投递 + present
# 收口）/ 空项删行提交（commit 单点收口）。
need("RD254-4 ops",
     "func mdEnterNextItem" in modelblocks
     and "func mdEnterDropItemAndCommit"
     in modelblocks
     and 'reason: "md-next-item"' in modelblocks
     and 'reason: "md-drop-item"' in modelblocks
     and "pendingCaretOffset" in modelblocks)
# RD254-5 决策记行 + 覆盖锚：路由记行在位
# 且 DiagCoverage 认领。
need("RD254-5 route-diag",
     "EDIT md route" in modelmd
     and '"EDIT md route",' in diagcov)
# RD254-6 桥景改判步：主景两拍断言（续项逐
# 字 + 仍在编辑态负对照）与循环景两拍后缀
# 表在位。
need("RD254-6 scene-mddual",
     "continued_text" in mddual
     and "still_editing_after_continue" in mddual
     and "enterTwice" in mddual
     and "func enterTwice" in uieditor)
need("RD254-6 scene-cycles",
     "contSuffix" in cycles
     and "still_editing" in cycles)
if problems:
    print("RD254 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD254 OK")
PYEOF
)
if [ "$RD254OUT" = "RD254 OK" ]; then
  ok "RD254-1..6 F10 回车分界（路由单点 / 四路 / 项形镜像 / 两 op / 决策记行锚 / 桥景两拍改判）"
else
  bad "RD254 F10 回车分界机制漂移：$RD254OUT"
fi

echo "[255] 桥景增补件机制锁（audit_md_menu_census_20261205 桥景增补件、用户 2026-12-05 22:32 口径：md_dual_state step 8 below 路静默落空先分级后处置——定级为桥面/可诊断性面：同面 editor.blockRow 两锚（BlockRow/RunRow 成员锚）动作集分叉、tapBelow 仅 BlockRow 锚有 → 经成员锚命中时可选链静默落空；focusBelowMd 身份守卫为 MD 具名入口中唯一守卫落空不记行者 → 决策点静默。处置 = 两锚动作集对齐 + 守卫落空记行，产品行为（focusBelowMd 落点逻辑与真机点按分工）不动；enter_split step 5 改判自带前提。本组归静态段，行为判读归装机桥景复跑 step 8 与 EDIT md below 时序对账）"
RD255OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
blockrow = rd("MomentEditorBlockRow.swift")
runrow = rd("MomentEditorRunRow.swift")
modelmd = rd("MomentEditorModelMd.swift")
entersplit = rd("MomentBridgeUITestEnterSplit.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# RD255-1 两锚动作集对齐：tapBelow 在两注册
# 点各一（同面同名同体、缺键静默面清零）。
need("RD255-1 anchor-parity",
     '"tapBelow": {' in blockrow
     and '"tapBelow": {' in runrow)
# RD255-2 守卫落空记行：focusBelowMd 身份守
# 卫退出带 Diag 行（below 记行共两处：守卫
# 落空 + 正常落点）。
need("RD255-2 guard-diag",
     "stale-instance" in modelmd
     and modelmd.count("EDIT md below") >= 2)
# RD255-3 enter_split 步 5 改判在位：自带前
# 提标记 + 软换行断言名保留（判读面不缩）。
need("RD255-3 entersplit-premise",
     "改判为自带前提" in entersplit
     and "soft_break_in_block" in entersplit
     and "focus not landed" in entersplit)
if problems:
    print("RD255 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("RD255 OK")
PYEOF
)
if [ "$RD255OUT" = "RD255 OK" ]; then
  ok "RD255-1..3 桥景增补件（两锚动作集对齐 / below 守卫落空记行 / enter_split 步 5 自带前提改判）"
else
  bad "RD255 桥景增补件机制漂移：$RD255OUT"
fi

echo "[264] 系统原生右滑返回机制锁（feat_nav_swipe_back、用户 2026-12-09 裁：iOS 适配系统原生右滑手势——导航栏恒隐+自带返回钮形态下 SwiftUI 收走 interactivePop 裁决，编辑页/设置页边缘右滑双面实测不返回；裁决门单点接管 delegate、根页与转场在飞否决、三安装点重申。本组归静态段，行为判读归模拟器边缘右滑/非边缘横滑/编辑页横滑不变 + Diag NAVSWIPE 时序对账）"
# NAV264 系统原生右滑返回（feat_nav_swipe_back）：
# 裁决门单点 + 三安装点重申 + 否决面（根页/转场
# 在飞）+ 决策记行，防 delegate 被重置后静默失效。
NAV264OUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
gate = rd("MomentNavSwipeBack.swift")
host = rd("MomentEditorTransitionHost.swift")
trans = rd("MomentEditorTransition.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# NAV264-1 整替机制：系统 pop 识别器实证恒不
# 开始，自有左缘识别器驱动 percent-driven 系统
# pop 转场，导航 delegate 转发 SwiftUI 原 delegate。
need("NAV264-1 gate-install",
     "UIPanGestureRecognizer" in gate
     and "UIPercentDrivenInteractiveTransition" in gate
     and "origDelegate" in gate
     and "interactivePopGestureRecognizer?.isEnabled = false" in gate)
# NAV264-2 否决面双全：根页与转场在飞恒否决，
# 放行记 NAVSWIPE begin（决策入账）。
need("NAV264-2 deny-faces",
     "reason=root" in gate
     and "reason=transition" in gate
     and "NAVSWIPE begin" in gate)
# NAV264-3 三安装点重申：宿主 attach + 编辑承载
# + 图片承载 viewWillAppear 各一。
settings = rd("MomentSettings.swift")
# NAV264-4 进入过渡（fix_nav_push_animation）：
# 编程式 destination 写不包 withAnimation 时
# SwiftUI 恒 animated=0 push（NAVTRANS willShow
# 实证）、子页进入无过渡而 dismiss 返回有。四
# 导航模型打开单点各包 withAnimation，入口直写
# 路由值零残留（绑定回写 nil/$0 不在此列）。
home = rd("MomentHome.swift") + rd("MomentHomeHeader.swift")
adv = rd("MomentSettingsAdvanced.swift")
diag = rd("MomentDiagView.swift")
import re as _re
need("NAV264-4 push-animation",
     "withAnimation { dest = .settings }" in home
     and "withAnimation { route = sub }" in settings
     and "withAnimation { route = r }" in diag
     and not _re.search(r"nav\.dest = \.", home)
     and not _re.search(r"nav\.route = \.", settings + adv)
     and not _re.search(r"ui\.route = \.", diag)
     and "NAVTRANS willShow" in gate
     and "delegate restored" in gate
     and "nav.delegate = self" in gate)
need("NAV264-3 install-sites",
     host.count("NavSwipeBackGate.install") >= 2
     and trans.count("NavSwipeBackGate.install") >= 2
     and "NavSwipeBackProbe()" in settings)
if problems:
    print("NAV264 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("NAV264 OK")
PYEOF
)
if [ "$NAV264OUT" = "NAV264 OK" ]; then
  ok "NAV264-1..4 系统原生右滑返回+进入过渡（裁决门接管 / 根页与转场否决 / 三安装点重申 / 打开单点包动画）"
else
  bad "NAV264 右滑返回机制漂移：$NAV264OUT"
fi

# MD22 多设备宽屏布局两机制锁（任务22，2026-12-09
# iPhone/iPad/Duo 模拟器实测）：① MD 代码/表格横滚
# 容器纵向定高——双栏 HStack 有限高提议下横滚容器
# 纵向可压缩被压至一行裁行（iPad/Duo 复现、单列
# 正常），fixedSize vertical 取内容自然高；② 斜杠/
# 链接面板帧高 = min(内容实测高, cap)——旧
# frame(maxHeight:) 任 ScrollView 贪高撑满 cap，
# 过滤剩两行仍占满高大片空白（iPhone/Duo 复现）。
MD22OUT=$(python3 - <<'PYEOF'
import pathlib
def rd(n):
    return pathlib.Path(n).read_text(encoding="utf-8")
md = rd("MomentMdSingleHost.swift") + rd("MomentMdSingleHostPieces.swift") + rd("MomentMdTextGroupView.swift")  # 308 B 件整替合读
menus = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面（mdBarLayer 迁 MdBar）
probes = rd("MomentBridgeUITestProbes.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# 改判（2026-12-10 CI 红修复）：表格支 fixedSize 折行排版，计数改空白不敏感正则（锁机制不锁排版）。
import re as _re22
# 308 B 件整替改判：代码/表格超宽认 overlay 自然高（contentSize 认面
# 自然尺寸、纵向不压缩），旧横滚容器定高退役。
need("MD22-1 code-table-fixed-height",
     "contentSize = natural" in md
     and "faceOverlays" in md)
need("MD22-2 slash-content-height-frame",
     menus.count("ui.slashPanelH = newH") == 1  # 线H高度账分离改判（atomPanelH 独立账，slash 只剩一处回写）
     and menus.count("? ui.atomPanelH") >= 1
     and ".frame(maxHeight: maxH)" not in menus
     and menus.count("? ui.slashPanelH") >= 2)
need("MD22-3 probe-rendered-derived",
     '"renderedH": cap > 0 ? min(h, cap) : h' in probes)
if problems:
    print("MD22 FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("MD22 OK")
PYEOF
)
if [ "$MD22OUT" = "MD22 OK" ]; then
  ok "MD22-1..3 多设备宽屏布局（代码/表格横滚纵向定高 / 斜杠链接面板内容高定帧 / 探针渲染高派生）"
else
  bad "MD22 多设备宽屏布局机制漂移：$MD22OUT"
fi

# MD39 MD 样式融合锁（任务39，2026-12-09 用户裁定
# 圆角 18/引用去左条，其余按融合方案默认）：令牌
# 单源 MomentMdFace（块面 18/行内 8/高亮 6/chip
# 999、玻璃罩 0.84、标题梯 26/21/18、引用 15 正文
# 色、callout 语义淡面、公式极淡面）；旧形态负对照
# （Radius.quote/block、quoteBar、H1 下划线、实灰
# 代码面）全仓零残留；预览/编辑面饰/导出壳同令牌。
MD39OUT=$(python3 - <<'PYEOF'
import pathlib, glob
def rd(n):
    return pathlib.Path(n).read_text(encoding="utf-8")
face = rd("MomentMdFace.swift") + rd("MomentMdFaceTokens.swift")  # 2026-12-29 SZ216拆分改判 + rd("MomentMdFaceTokens.swift")  # 2026-12-29 SZ216拆分改判：令牌族迁 Tokens 分册
md = rd("MomentMdSingleHost.swift") + rd("MomentSingleHostFace.swift")  # 308 B 件整替合读
decor = rd("MomentEditorRunDecor.swift")
styles = rd("MomentExportStyles.swift")
allswift = "\n".join(rd(p) for p in glob.glob("*.swift"))
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("MD39-1 radius18", "mdFaceRadius: CGFloat = 18" in face
     and "Radius.quote" not in allswift
     and "Radius.block" not in allswift)
# 改判血统（2026-12-31 blockLayout）：边饰认
# quoteEdge 令牌 MdQuoteEdge（缺省 mark 引号标）。
need("MD39-2 quote-no-bar", "quoteBar" not in allswift
     and "quoteEdge" in md
     and "MdQuoteMark()" in face
     and "mdFaceQuoteMarkUI" in decor)
need("MD39-3 heading-ladder",
     "level <= 1 ? 26 : level == 2 ? 21" in face)
# MD39-4 改判（fix_ios_formula_edit_box）：编辑面
# 填充经 editFace 规格单源（mdFaceBgUI 在 RunMap）。
need("MD39-4 glass-face", "dynA(0xFFFFFF, 0.84, 0x202024, 0.84)" in face
     and "T.mdFaceBg" in md and "mdFaceBgUI" in rd("MomentEditorRunMap.swift")
     and "--md-face-bg" in styles)
need("MD39-5 callout-chip", "mdFaceCalloutChip" in md
     and "mdFaceCalloutBg" in face)
need("MD39-6 math-face", "mdFaceMathBgUI" in md)
need("MD39-7 inline", "mdFaceTagBgUI" in rd("MomentEditorHashtag.swift")
     and "mdFaceLinkUnderlineUI" in rd("MomentMarks.swift"))
if problems:
    print("MD39 FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("MD39 OK")
PYEOF
)
if [ "$MD39OUT" = "MD39 OK" ]; then
  ok "MD39-1..7 MD 样式融合（圆角18/去左条引号标/标题梯/玻璃面/callout chip/公式面/行内面，旧形态零残留）"
else
  bad "MD39 MD 样式融合机制漂移：$MD39OUT"
fi

# MD40 块公式 MdFace 面 + 标题字阶核账锁（裁定
# 落地 2026-12-09「按建议处理」）：公式面四面
# 同令牌（预览 MdMathView/编辑游程面饰 RunDecor/
# HTML 导出 .math-display/PDF 自绘 drawMathBlock，
# pad 12/14 单源 mdFacePadV/H、极淡面 .45、0.5
# 边、圆角 18）；标题梯 26/21/18 导出面同源
# headingPointSize 转调令牌（不散写字面量）。
MD40OUT=$(python3 - <<'PYEOF'
import pathlib, re
def rd(n):
    return pathlib.Path(n).read_text(encoding="utf-8")
face = rd("MomentMdFace.swift") + rd("MomentMdFaceTokens.swift")  # 2026-12-29 SZ216拆分改判
math = rd("MomentSingleHostFace.swift")  # 308 B 件整替：公式面认栅格面
decor = rd("MomentEditorRunDecor.swift")
runmap = rd("MomentEditorRunMap.swift")
styles = rd("MomentExportStyles.swift")
pdf = rd("MomentExportPdfDrawFlow.swift")
theme = rd("MomentExportPdfDrawMedia.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("MD40-1 pad-token", "mdFacePadV: CGFloat = 12" in face
     and "mdFacePadH: CGFloat = 14" in face
     and "T.mdFacePadV" in math and "T.mdFacePadH" in math)
# MD40-2 改判（fix_ios_formula_edit_box）：编辑面
# 整段一层布局面绘制，公式面填充经 editFace 规格
# 单源（mdFaceMathBgUI 在 RunMap），片段面退役。
need("MD40-2 edit-face", "isMathBlockSource" in runmap
     and "mdFaceMathBgUI" in runmap
     and "drawFace" not in decor)
need("MD40-3 pdf-face", "mdFaceMathBg" in theme
     and "theme.mdFaceMathBg.setFill()" in pdf
     and "T.mdFacePadV" in pdf)
need("MD40-4 export-face",
     ".math-display{display:block" in styles
     and "padding:12px 14px" in styles
     and "background:var(--md-face-math-bg)" in styles)
need("MD40-5 heading-export",
     styles.count("Marks.headingPointSize(level:") >= 3
     and "level <= 1 ? 26 : level == 2 ? 21" in face
     and [int(a) for a, _ in re.findall(
         r"level (?:<=|==) (\d+) \? (\d+)",
         face)] == [1, 2, 3, 4, 5])
if problems:
    print("MD40 FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("MD40 OK")
PYEOF
)
if [ "$MD40OUT" = "MD40 OK" ]; then
  ok "MD40-1..5 块公式 MdFace 面四面同令牌 + 标题梯 26/21/18 导出同源"
else
  bad "MD40 块公式面/标题核账机制漂移：$MD40OUT"
fi

# MD41 编辑面整段一层锁（fix_ios_formula_edit_
# box）：面分类/几何单源 RunStyle.editFace（真型
# + MD 公式/代码/引用/callout 四型同面）、布局面
# faceLayers 整段一层随文本收宽、片段绘面零残留。
MD41OUT=$(python3 - <<'PYEOF'
import pathlib
def rd(n):
    return pathlib.Path(n).read_text(encoding="utf-8")
runmap = rd("MomentEditorRunMap.swift")
layout = rd("MomentEditorRunLayout.swift")
decor = rd("MomentEditorRunDecor.swift")
face = rd("MomentMdFace.swift") + rd("MomentMdFaceTokens.swift")  # 2026-12-29 SZ216拆分改判
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("MD41-1 spec", "static func editFace" in runmap
     and "mdFaceQuotePadV: CGFloat = 10" in face
     and "case math, code, quote, callout" in runmap)
need("MD41-2 layer", "layoutFaceLayers" in decor
     and "insertSublayer(l, at: 0)" in decor
     and "T.mdFaceRadius" in decor
     and "layoutFaceLayers(tv)" in layout)
need("MD41-3 no-frag-face", "drawFace" not in decor
     and "faceRect" not in decor)
need("MD41-4 indent-pad", "editFace(b)?.padV" in runmap
     and "f.textX" in runmap
     and "f.lineMultiple" in runmap)
need("MD41-5 inner-spacing", "m.paragraphSpacing = 0" in runmap
     and "starts.append(i + 1)" in runmap)
inline = rd("MomentEditorInline.swift")
marks = rd("MomentMarks.swift")
need("MD41-6 code-font", "static func editFont" in runmap
     and "dynFont(size: 13, mono: true)" in runmap
     and "RunStyle.editFont(block)" in inline
     and "RunStyle.editFont(block)" in marks)
view = rd("MomentEditorRunView.swift")
coord = rd("MomentEditorRunCoordinator.swift")
need("MD41-7 face-frame-converge",
     "bounds.height" in layout
     and "sizeLayoutSig" in view
     and "sizeLayoutSig" in coord
     and "NSIntersectionRange" in layout)
row = rd("MomentEditorRunRow.swift")
# MD41-8 改判（线E 2026-12-15 用户裁定去除充能长条）：
# 原锁充能带面矩形几何，面已退役，改锁长条零残留。
need("MD41-8 charge-bar-removed",
     "chargeInsets" not in row
     and ".fill(T.pressBg)" not in row
     and "editor.pressingId" not in row)
need("MD41-9 face-topgap",
     "faceRowGapExtra: CGFloat = 9" in runmap
     and "before += Self.faceRowGapExtra" in runmap
     and "editFace(b) != nil" in runmap
     and "(!isFirst || hasPrev)" in runmap)
# MD41-12..13（合流顺延，原8..11） 全 Md 块同类异常统一（空骨架/空预览）
mdviews = rd("MomentMdViews.swift")
mdblocks = rd("MomentMdSingleHost.swift") + rd("MomentMdPreviewView.swift")  # 308 B 件整替合读面
need("MD41-10 empty-preview-height",
     "raws.isEmpty" in mdblocks
     and "blankSegment" in mdblocks
     and "mdSkeletonEmpty(block.text)" in mdblocks)  # 2026-12-11 合流改判：空骨架最小高收口改名
need("MD41-11 trailing-newline-pad",
     "let spans: [(Int, Int)]" in runmap
     and "idx + 1 < spans.count" in runmap)
need("MD41-12 empty-skeleton-paint",
     inline.count("mdSkeletonShaped") >= 2)
need("MD41-13 md-heading-rhythm",
     "static func mdHeadingLevel" in runmap
     and runmap.count("mdHeadingLevel(b)") >= 3)
if problems:
    print("MD41 FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("MD41 OK")
PYEOF
)
if [ "$MD41OUT" = "MD41 OK" ]; then
  ok "MD41-1..13 编辑面整段一层+全Md空骨架（四型同面/随文本收宽/片段绘面退役）"
else
  bad "MD41 编辑面机制漂移：$MD41OUT"
fi

# TZ41 列表/详情时间时区一致（fix_timezone_list_
# detail）：ago 派生单点 agoLabel（列表卡缓存派生
# 与详情 meta 活值派生共用、formatter 显式本地
# 时区）；列表侧三缓存键（卡派生/归组/桶事实）
# 并入时区偏移分量，跨时区不命中旧时区标签；
# 详情 meta/导出副行读 liveAgo/liveItem 活值
# （persist 后自库镜像回读），不冻结打开快照。
TZ41OUT=$(python3 - <<'PYEOF'
import pathlib
def rd(n):
    return pathlib.Path(n).read_text(encoding="utf-8")
diag = rd("MomentDiag.swift")
derive = rd("MomentHomeDerive.swift")
perf = rd("MomentHomePerf.swift")
home = rd("MomentHome.swift")
model = rd("MomentEditorModel.swift")
hist = rd("MomentEditorModelHistory.swift")
header = rd("MomentEditorHeader.swift")
export = rd("MomentExportContext.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("TZ41-1 tz-key", "static var tzOffsetKey" in diag
     and "secondsFromGMT()" in diag)
need("TZ41-2 ago-single", "static func agoLabel(for d: Date)" in derive
     and "Self.agoLabel(for: updatedDate)" in derive
     and "f.timeZone = .current" in derive)
need("TZ41-3 card-cache-tz", "Fmt.tzOffsetKey" in perf)
need("TZ41-4 groups-tz", home.count("Fmt.tzOffsetKey") >= 3
     and "var tz: Int" in home)
need("TZ41-5 detail-live", "@Published var liveUpdatedAt" in model
     and "func refreshLiveUpdatedAt()" in model
     and "editor.liveAgo" in header
     and "editor.liveItem" in export
     and hist.count("refreshLiveUpdatedAt()") >= 2)
need("TZ41-6 no-frozen-meta", "editor.item.ago" not in header)
if problems:
    print("TZ41 FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("TZ41 OK")
PYEOF
)
if [ "$TZ41OUT" = "TZ41 OK" ]; then
  ok "TZ41-1..6 列表/详情时间时区一致（ago单点+缓存键时区+详情活值）"
else
  bad "TZ41 列表/详情时间时区机制漂移：$TZ41OUT"
fi

# MID4 编辑页体检线3 四项（2026-12-11，报告
# editor_full_audit_20261211 分面1 A1/A2/A3 +
# 分面2 A6）：①键盘帧 ChangeFrame 跟随+hide
# 甄别+动画同步 ②空段方向键行判定认 midY
# 单点 ③纯选区移动刷行底+双栏跟随单点+胶囊
# 高令牌余量 ④拾起墨迹账收宽（heading/rich/
# list/math/divider，todo 例外、卡冻结）。行为
# 面由 Actions 严格 27.2 audit-mid4 景量测
# （含旧 minY 法/todo 满宽负对照），本锁守机制
# 单点与零残留：任一面回退旧形态即红。
MID4OUT=$(python3 - <<'PYEOF'
import pathlib
def rd(n):
    return pathlib.Path(n).read_text(encoding="utf-8")
eview = rd("MomentEditorView.swift") + rd("MomentEditorUI.swift")  # SZ216 合读面（EditorUI 迁册）
menus = rd("MomentEditorMenus.swift") + rd("MomentEditorMdBar.swift")  # SZ216 合读面（mdBarLayer 迁 MdBar）
duo = rd("MomentDuoRail.swift")
nav = rd("MomentEditorModelNav.swift")
runkeys = rd("MomentEditorRunKeys.swift")
runcoord = rd("MomentEditorRunCoordinator.swift") + rd("MomentEditorRunView.swift")  # SZ216 拆分随迁（2026-12-17 合流 1.3.8：shouldAllowSelectionPress 迁 RunView，判据不变）
textcoord = rd("MomentEditorTextCoordinator.swift")
content = rd("MomentEditorViewContent.swift") + rd("MomentEditorCaretFollow.swift")  # SZ216 合读面
model = rd("MomentEditorModel.swift")
ink = rd("MomentMdSingleHost.swift")  # 308 B 件整替：墨迹账认编译
mathv = rd("MomentMdPreviewView.swift")
drag = rd("MomentEditorBlockRowDrag.swift")
sim = rd("MomentSimScenes.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("MID4-1 kb-changeframe",
     "keyboardWillChangeFrameNotification" in (eview + rd("MomentEditorUI.swift"))
     and "noteKbFrame" in (eview + rd("MomentEditorUI.swift"))
     and "EDIT kb frame via=" in (eview + rd("MomentEditorUI.swift")))
# 290 系统整替改判：胶囊升降认键盘帧动画
# 同步，reveal 落定复检拍删、系统动画承接。
# 改判血统（2026-12-31 287W11+避让单账汇合）：
# 胶囊停靠退 safeAreaInset（横屏落键盘后已证伪），
# 改认键盘帧底距 kbHeight+kbCapsuleGap + 忽略底
# 安全区，动画认 kbAnimDuration 同拍。
need("MID4-2 kb-anim-sync",
     "kbAnimDuration" in eview
     and "keyboardAnimationDurationUserInfoKey"
         in eview
     and "followScrollUntilByKey" in content
     and ".safeAreaInset(edge: .bottom" not in eview
     and "ui.kbHeight" in menus
     and "kbCapsuleGap" in menus
     and ".ignoresSafeArea(.all, edges: .bottom)"
         in menus
     and "value: ui.kbHeight" in menus)
need("MID4-3 caret-line-midy",
     "func caretLineIndex" in nav
     and "caretWin.midY" in nav
     and "caretLineIndex(" in runkeys
     and "caretWin.minY" not in nav
     and "caretWin.minY" not in runkeys)
need("MID4-4 sel-note-caret",
     "func noteCaretRect" in model
     and runcoord.count("noteCaretWinBottom(tv)")
         >= 2
     and "ed.noteCaretRect" in textcoord)
# 改判血统（2026-12-15 线 A 合流）：followCaret 双触发路
# （caretScrollSig + kbFollowSig）×四滚动面 = 8 调用点，
# 旧单触发计数口径退役，判据强度不变。
# MID4-5 改判（合流 1.3.7/187，线 E）：调用点
# 8 触发面 + 3 重裁决漏斗（settleFollowCaret/
# scheduleFollowRetry/scheduleRevealRecheck）= 11，
# 仍全汇 followCaret 单点裁决；settle 键盘门在位。
# MID4-5 再改判（线 W，2026-12-18）：落定复检
# 漏斗 scheduleSettleRecheck 入列，11→12，仍全
# 汇 followCaret 单点裁决（判据强度不变）。
_surfaces = ["single", "col0", "col1", "flow"]
# MID4-5 286 改判：revealCaret 双触发×四面，
# 落定/重试漏斗同汇单点，判据强度不变。
need("MID4-5 wide-follow-single",
     content.count("revealCaret(surface:")
     >= len(_surfaces)
     and all('surface: "%s"' % s in content
             for s in _surfaces)
     and "func settleRevealCaret(" in content
     and "scheduleRevealRetry" not in content
     and content.count("onChange(of: kbFollowSig)")
     == len(_surfaces)
     and 'surface: "col0"' in content
     and 'surface: "col1"' in content
     and 'surface: "flow"' in content
     and 'surface: "single"' in content
     and "kbTop - 41" not in content)
# 290 系统整替改判：胶囊带单点计入 inset
# 单账底边，余量令牌退役零残留。
need("MID4-6 capsule-h-token",
     "var mdBarCapsuleH" in duo
     and "32 * chromeScale" in duo
     and "duoChrome.mdBarCapsuleH" in (menus + rd("MomentEditorMdBar.swift"))
     and "caretRevealMargin" not in content
     and content.count("mdBarCapsuleH") == 1
     and "let capsuleBand = mdBarPresented" in content)
# 308 B 件整替改判：墨迹宽认编译 inkWidth 单帧账（面自然宽入账），
# 旧 topFitWidth/公式帧账零残留；Divider 面高 1 不变。
need("MID4-7 ink-fitwidth",
     "static func inkWidth" in ink
     and "result.inkWidth" in ink
     and "topFitWidth" not in ink)
need("MID4-8 ink-math-divider",
     "mdMathFaceFrames" not in mathv
     and '"Divider"' in ink
     and "block.mdContentMinX" in drag)
# MID4-9 改判（线 BU2）：audit-mid4 量测景退役——机制面由 MID4-1..8 静态锁承接，
# 本条锁景零残留（注册表/派发无 audit-mid4）。
need("MID4-9 sim-scene-retired",
     "audit-mid4" not in sim)
if problems:
    print("MID4 FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("MID4 OK")
PYEOF
)
if [ "$MID4OUT" = "MID4 OK" ]; then
  ok "MID4-1..9 体检线3四项机制单点（键盘帧/空段行判定/滚动跟随/墨迹账；量测景退役）"
else
  bad "MID4 体检线3机制漂移：$MID4OUT"
fi

echo "[KBW] 键盘圆角露白根治机制锁（fix_ios_keyboard_white_corners，用户 2026-12-11 真机实报首页搜索键盘四角白色直角、收起白块跟随）：根容器底色认 T.bgUI 单源、根背景显式延展键盘安全区、宿主/编辑承载 clear 透出根底；负对照容器底色未设形态零残留。本组归静态段，形态判读归严格 27.2 模拟器搜索景截图与真机终判）"
KBWOUT=$(python3 - <<'PYEOF'
import sys
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
root = rd("MomentStatusBarRoot.swift")
app = rd("MomentApp.swift")
trans = rd("MomentEditorTransition.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("KBW-1 chain-clear-backdrop",
     "APP root backdrop bg=chain-clear" in root
     and "cur.backgroundColor = .clear" in root
     and "cur.isOpaque = false" in root
     and "inner.isOpaque = false" in root)
need("KBW-2 root-bg-keyboard-region",
     "[.container, .keyboard]" in app)
# KBW-4..9 改判（fix_ios_kb_corner_white2，
# 2026-12-16 判别实证）：祖先链涂色/键盘窗
# 涂透明/落定重涂机器整删（开/关角区同白
# 证非根因层）；满幅延展单层认 underlay
# （backdrop 采样面内，红底景实证），容器
# 内 underlay 旧位零残留。负对照：私有类
# 名涂色形态全零残留。
# KBW-4 再改判（fix_ios_launch_underlay_
# spin，判别 3 run 49783164399 定案）：背
# 景面认 SwiftUI 自有 representable（根
# ZStack 背层 KbBackdropSurface，UIKit 绘
# 制面被采样、SwiftUI 管序位结构上盖不了
# 内容）；外来子视图安装形态全零残留（根
# 背序位战已被 SwiftUI 每趟重钉证伪、窗背
# 不采样）。负对照：任一外来安装形态回潮
# 即红。
need("KBW-4 repr-backdrop-surface",
     "struct KbBackdropSurface" in root
     and "kb-backdrop-surface" in root
     and "KbBackdropSurface()" in app
     and "installKbUnderlay" not in root
     and "belowSubview" not in root
     and "sendSubviewToBack" not in root
     and "APP kb backdrop surface=repr" in root
     and "applyBackdrop()" in root)
need("KBW-5 no-keyboard-paint",
     "paintKeyboardWindow" not in root
     and "UIKeyboardItemContainerView" not in root
     and "_UIRemoteKeyboard" not in root
     and "scheduleKbRepaint" not in root
     and "kbRepaintWork" not in root
     and "APP keyboard backdrop surface="
         not in root)
need("KBW-6 no-ancestor-chain",
     "backdropLogged" not in root
     and "APP backdrop chain page" not in root
     and root.count("layer.backgroundColor = T.bgUI")
         == 0)
need("KBW-7 no-foreign-underlay",
     "let underlay = UIView" not in root
     and "addSubview(underlay)" not in root)
need("KBW-3 hosts-clear-over-root",
     "host.view.backgroundColor = .clear" in root
     and "editorHost.view.backgroundColor = .clear"
         in trans)
# KBW-8 改判（线 BU2 合流）：kb-corner2 判别变体
# 集为 main 现行判别矩阵面（BO 白角判别在用），
# 注册面认全集（search/weather/plain/rootred2/
# winred/conred/transred/clearhost/reprbg/
# drawbg/bgonly/xhost 双面 + launch-underlay 冷
# 启对）；线 BU2 移除的红窗判别景（home-search-
# kb/kb-plain-field）残留注册即红（负对照）。
need("KBW-8 kb-scenes-registered",
     "kb-corner2-search" in rd("MomentSimScenes.swift")
     and "kb-corner2-weather" in rd("MomentSimScenes.swift")
     and "kb-corner2-plain" in rd("MomentSimScenes.swift")
     and "kb-corner2-search-rootred2" in rd("MomentSimScenes.swift")
     and "kb-corner2-weather-rootred2" in rd("MomentSimScenes.swift")
     and "kb-corner2-search-winred" in rd("MomentSimScenes.swift")
     and "kb-corner2-search-clearhost" in rd("MomentSimScenes.swift")
     and "home-search-kb" not in rd("MomentSimScenes.swift")
     and "kb-plain-field" not in rd("MomentSimScenes.swift")
     and "launch-underlay" in rd("MomentSimScenes.swift")
     and "launch-underlay-top" in rd("MomentSimScenes.swift")
     and "openLaunchUnderlayScene" in rd("MomentSimKbCornerScenes.swift"))
need("KBW-9 kbdiag-on-didshow",
     "keyboardDidShowNotification" in root
     and "kbDiagDump()" in root
     and "kb-paint-appearance" in rd("MomentSimScenes.swift"))
need("KBW-10 kbdiag-dump",
     "func kbDiagDump()" in root
     and '"KBDIAG begin style="' in root
     and "kbDiagSig" in root
     and "isReduceTransparencyEnabled" in root
     and "firstResponder=" in root)
# KBW-11..14 分层诊断覆盖（2026-12-16 代码层
# 对账落码）：didShow 决策行常开（绘制覆盖/
# 宿主层/外观/FR 四层）、KBDIAG 全树开关化
# 默认关、underlay 根变更重装+显式不透明、
# 外观切换 trait 决策账。负对照：删决策行、
# 去开关门、underlay 移出窗根校验、删 trait
# 账任一即红。
need("KBW-11 kb-decision-log",
     "func kbDecisionLog()" in root
     and "APP kb decision coverage=" in root
     and "repr-surface" in root
     and "opaque:" in root
     and '" src=" + src' in root
     and 'src = "weather"' in root
     and 'src = "editor"' in root
     and 'var src = "search"' in root
     and "isSecureTextEntry" in root)
need("KBW-12 kbdiag-gated",
     "moment.kbdiag.tree" in root)
# KBW-13 改判（fix_ios_launch_underlay_
# spin）：背景面入窗账每窗一次（窗身份守
# 卫），面本体不透明由 representable 认；
# 负对照：删每窗守卫/不透明即红。
need("KBW-13 surface-per-window-log",
     "kbSurfaceWindow !== window" in root
     and "noteKbSurfaceWindow()" in root
     and "v.isOpaque = true" in root)
need("KBW-14 backdrop-trait-log",
     "APP kb backdrop trait style=" in root
     and "color=dynamic-reresolve" in root)
# KBW-17 sim 景跨文件访问锁（合流 1.3.7/188 SZ216 拆 MomentSimKbCornerDump）：
# Dump 分册跨文件调用 Scenes 三助手，private 即 sim 编译红（设备构建不编 sim 面、
# 本地门禁测不出，CI 49854547194 实锤）。负对照：任一助手回 private 即红。
need("KBW-17 sim-crossfile-access",
     "func kbCorner2Dump" in rd("MomentSimKbCornerDump.swift")
     and "private func kbFindContainerView" not in rd("MomentSimKbCornerScenes.swift")
     and "private func kbFindBackdropSurface" not in rd("MomentSimKbCornerScenes.swift")
     and "private func kbSafeRegions" not in rd("MomentSimKbCornerScenes.swift"))
# KBW-15..16 启动卡死根治锁（fix_ios_
# launch_underlay_spin，真机验证日志定
# 案 H1 盖层）：容器零层级变更（背景面归
# SwiftUI 自有 representable），布局回调
# 零层级变更；coverage 认背景面事实判定
# （identifier+帧底延展+不透明，不认类名
# 子串）。负对照：布局段注入 addSubview
# 即红；删 identifier 判定即红。
_layout_segs = root.split(
    "override func viewDidLayoutSubviews()")[1:]
_layout_clean = all(
    "addSubview" not in seg.split("override func")[0]
    and "insertSubview" not in seg.split("override func")[0]
    and "removeFromSuperview" not in seg.split("override func")[0]
    for seg in _layout_segs) and len(_layout_segs) >= 2
need("KBW-15 no-layout-hierarchy",
     "didMoveToWindow" in root
     and "onMoveToWindow" in root
     and "noteKbSurfaceWindow()" in root
     and _layout_clean)
need("KBW-16 coverage-surface-fact",
     "func kbFindBackdropSurface(" in root
     and root.count('"kb-backdrop-surface"') >= 2
     and "none:no-surface" in root
     and "none:hidden" in root
     and "none:chain-opaque:" in root
     and "surfaceBottom=" in root)
if problems:
    print("KBW FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("KBW OK")
PYEOF
)
if [ "$KBWOUT" = "KBW OK" ]; then
  ok "KBW-1..16 键盘角区系统基线（根底单源/键盘区延展/承载透底/representable背景面单层/禁键盘窗涂色/禁祖先链/禁外来underlay/判别景注册/KBDIAG/分层决策账/全树开关化/每窗一次入窗账/trait账/布局零层级变更/背景面事实判定）"
else
  bad "KBW 键盘露白机制漂移：$KBWOUT"
fi

echo "[FML] 公式闪面/外观不即时根治机制锁（fix_ios_formula_trait_flash，用户 2026-12-11 实报公式块提交闪编辑胶囊长条约1秒、公式浅深切换须退出重进；同类烘焙面行内原子/表格格/代码 chip/callout 一并收敛）：预览 MdBlockView 单点读 colorScheme 重演算子树、块公式直挂面同读、编辑游程签名入外观经重载门重建、pending 不上面、交接预取；负对照 pending 空面形态零残留。本组归静态段，形态判读归严格 27.2 模拟器截图与真机终判）"
FMLOUT=$(python3 - <<'PYEOF'
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
block = rd("MomentMdPreviewView.swift")  # 308 B 件整替：外观单点认预览
math = rd("MomentMdSingleHost.swift") + rd("MomentMdPreviewView.swift")
run = rd("MomentEditorRunView.swift")
hand = rd("MomentEditorModelMdHandoff.swift")
marks = rd("MomentMarks.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
need("FML-1 preview-trait-single-point",
     "@Environment(\\.colorScheme)" in block
     and "dark: colorScheme == .dark" in block)
need("FML-2 mathview-trait+pending-faceless",
     "dark: ctx.dark" in math
     and "image: nil" in math)
need("FML-3 run-signature-appearance",
     'colorScheme == .dark ? "dark;"' in run)
need("FML-4 handoff-prefetch",
     "EDIT md math prefetch" in hand
     and "MathImageStore.shared.entry" in hand)
store = rd("MomentMathStore.swift")
segs = rd("MomentMdViews.swift")
need("FML-6 explicit-dark-no-ambient",
     "display: Bool, dark: Bool" in store
     and "let dark = UITraitCollection.current" not in store
     and "dark: colorScheme == .dark" in math
     and "dark: Bool" in math)
need("FML-5 inline-pending-faceless",
     marks.count("attrs[.backgroundColor]\n                        = T.mdFaceMathBgUI") == 1)
if problems:
    print("FML FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("FML OK")
PYEOF
)
if [ "$FMLOUT" = "FML OK" ]; then
  ok "FML-1..6 公式闪面/外观失效单点+明暗显式传参（预览/块公式/游程/预取/行内 pending/ambient 退役）"
else
  bad "FML 公式机制漂移：$FMLOUT"
fi

echo "[QTP] 普通文本点按进编辑机制锁（fix_ios_plain_tap_edit，用户 2026-12-11 实报须长按进编辑与拾起删除冲突）：点按未聚焦显式落焦落光标、已聚焦不干预、长按拾起时长不变；Diag 记手势决策）"
QTPOUT=$(python3 - <<'PYEOF'
def rd(p):
    try:
        return open(p, encoding="utf-8").read()
    except OSError:
        return ""
tv = rd("MomentEditorTextView.swift")
lift = rd("MomentDragLift.swift")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# 改判（259 系统单写者）：未聚焦落焦认系统单点，
# 自研写者/显式 becomeFirstResponder 零残留。
need("QTP-1 tap-focus-unfocused",
     "handleEditTap" not in tv
     and "writer=system" in tv)
# 改判（fix_ios_caret_tap_position，用户 2026-12-11
# 21:24 光标不能跟随点按）：已聚焦不干预旧口径退
# 役，点按恒显式落光标、组字期守卫。
need("QTP-5 tap-move-focused",
     "verdict=tap-place" in tv
     and "markedTextRange == nil" in tv
     and "verdict=already" not in tv)
need("QTP-2 caret-at-tap",
     "closestPosition(to: point)" in tv)
need("QTP-3 diag-decision",
     "EDIT gesture=tap verdict=" in tv)
need("QTP-4 pickup-duration-unchanged",
     "pressDuration: TimeInterval = 0.48" in lift)
if problems:
    print("QTP FAIL: " + "; ".join(problems))
    raise SystemExit(1)
print("QTP OK")
PYEOF
)
if [ "$QTPOUT" = "QTP OK" ]; then
  ok "QTP-1..5 点按进编辑/已聚焦移光标/长按拾起分工"
else
  bad "QTP 点按进编辑机制漂移：$QTPOUT"
fi

echo "[ATT] 附件选择/视频异步机制锁（fix_attach_picker_video_async）：DocumentPicker 多选桥整替 fileImporter 零残留、视频 URL 通道不整读、占位队列不落盘、后台入店"
ATTOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_s = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("ATT-1 no-fileImporter", ".fileImporter(" not in all_s)
need("ATT-2 docpicker-multi", "allowsMultipleSelection = multi" in all_s and "asCopy: true" in all_s)
need("ATT-3 video-url-channel", "onPickVideo: ((URL, String) -> Void)?" in all_s)
need("ATT-4 placeholder-queue", "pendingImports" in all_s and "AttachImportPlaceholder" in all_s)
need("ATT-5 bg-store", "storeAttachmentFileBackground" in all_s)
need("ATT-6 diag", "ATTACH picker pick count=" in all_s and "ATTACH import done" in all_s)
print("ATT FAIL: " + "; ".join(problems) if problems else "ATT OK")
PYEOF
)
if [ "$ATTOUT" = "ATT OK" ]; then
  ok "ATT-1..6 附件桥/视频异步占位"
else
  bad "ATT 附件机制漂移：$ATTOUT"
fi

echo "[MIX] 混排原子机制锁（2026-12-12 混排矩阵真机定因）：含原子段不进 rich 预览（Web has_inline_atom 同门）、预览交互组普通点按回编辑、原子点按矩形认附件帧"
MIXOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_s = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("MIX-1 atom-kind-gate", "EDIT atom kind-gate none" in all_s and "block.hasAtomRun" in src.get("MomentEditorModelMd.swift","")) # F1 改判：判据收口 hasAtomRun 单点（真+不透明原子同门，Web has_inline_atom 同口径），旧 isInlineAtom 窄门退役
need("MIX-2 plain-tap-fallback", "onCharTap" in src.get("MomentMdTextGroupView.swift","") and "handleMdPreviewCharTap" in all_s and "routeTapSegs" in all_s)  # 308 B 件整替：普通点按认编译段路由 # 线E续改判：普通点按回编辑并入字符点按分流（标记开面板/普通进编辑），旧 onPlainTap 退役
need("MIX-3 atom-tap-attachment-rect", "selectionRects(" in src.get("MomentEditorTextView.swift","") and "boundingRect(\n                forGlyphRange" not in src.get("MomentEditorTextView.swift",""))
need("MIX-9 single-tap-dispatch", src.get("MomentEditorTextView.swift","").count("EditorTapRecognizer(") == 1 and "handleTap(_:)" in src.get("MomentEditorTextView.swift",""))
need("MIX-10 atom-tap-face-only", "characterIndex(" not in src.get("MomentEditorTextView.swift","") and "candidates.min" in src.get("MomentEditorTextView.swift","") and "frags.first(where:" in src.get("MomentEditorTextView.swift",""))
need("MIX-4 atom-tap-no-expand", "insetBy(dx: -2, dy: -4)" not in src.get("MomentEditorTextView.swift","") and "热区随面收敛" in src.get("MomentEditorTextView.swift",""))
need("MIX-5 atom-all-types-face", all(x in src.get("MomentMdFace.swift","") for x in ['case "heading":','case "todo":','case "divider":','case "gallery":','case "mathBlock":']))
need("MIX-6 atom-table-split", "EDIT atom table split" in all_s and "atomSlashActs" in all_s)
need("MIX-7 atom-select-type", "interceptAtomSelectionEdit" in src.get("MomentAtomKind.swift","") and "interceptAtomSelectionEdit" in src.get("MomentEditorRunCoordinator.swift","") and "interceptAtomSelectionEdit" in src.get("MomentEditorTextCoordinator.swift","") and "EDIT atom select-type intercept" in all_s)
need("FIRST-1 skeleton-promote", "promoteSkeletonAtom" in src.get("MomentAtomKind.swift","") and "EDIT atom skeleton-promote" in all_s and "promoteSkeletonAtom(" in src.get("MomentEditorModelSlashDetect.swift",""))
need("MIX-8 slash-trigger-consume", "consumeSlashTriggerIfNeeded" in all_s and "EDIT slash trigger consume" in all_s)
print("MIX FAIL: " + "; ".join(problems) if problems else "MIX OK")
PYEOF
)
if [ "$MIXOUT" = "MIX OK" ]; then
  ok "MIX-1..10 混排原子面/点按机制"
else
  bad "MIX 混排机制漂移：$MIXOUT"
fi

echo "[TOPBAR] 全页顶栏令牌锁（2026-12-13 审计）：chromeScale 单源谓词（高<560 恒1/宽 ≥ 600 入1.18/≥ 1000 入1.3）、子页直读单源、逐页顶栏控件图标/字随档"
TOPBAROUT=$(python3 - <<'PYEOF'
import glob, re
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
src.update({p: open(p, encoding="utf-8").read() for p in glob.glob("Title*.swift")})
problems = []
def need(name, cond):
    if not cond: problems.append(name)
duo = src.get("MomentDuoRail.swift","")
need("TOPBAR-1 predicate", duo.count("winSize.height < 560") >= 3 and "winSize.width >= 600" in duo and "winSize.width >= 700" not in duo)
need("TOPBAR-2 subpage-single-source", "DuoChrome.shared.chromeScale" in src.get("MomentSubpageLayout.swift","") and "case .regular: return 1.18" not in src.get("MomentSubpageLayout.swift",""))
need("TOPBAR-3 editor-icons", "f22 * duo.chromeScale" in src.get("MomentEditorHeader.swift","") and "22 * duo.chromeScale" in src.get("MomentEditorHeaderCapsule.swift",""))
need("TOPBAR-4 home-search", "duo.searchFieldExpandedW" in src.get("MomentHomeHeader.swift","") and "groupFontSize * duo.chromeScale" in src.get("MomentHomeHeader.swift",""))
need("TOPBAR-5 subpage-icons", "iconToken(.chrome," in src.get("MomentSettings.swift","") and "iconToken(.chrome," in src.get("MomentRecycleBin.swift",""))
need("TOPBAR-6 title-font", "chromeScale: duo.chromeScale" in src.get("MomentEditorHeader.swift","") and "14 * scale" in src.get("TitleTextField.swift",""))
print("TOPBAR FAIL: " + "; ".join(problems) if problems else "TOPBAR OK")
PYEOF
)
if [ "$TOPBAROUT" = "TOPBAR OK" ]; then
  ok "TOPBAR-1..6 全页顶栏令牌单源/逐页随档"
else
  bad "TOPBAR 全页顶栏令牌漂移：$TOPBAROUT"
fi

echo "[SELPP] 选区乒乓环机制锁（fix_ios_sel_pingpong 2026-12-14 真机：md below 新空行后点普通文本 sel 13/14 两块交替刷屏卡死）：呈现期选区回调不派生会话、sel-step 去重记行不刷盘刷屏"
SELPPOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
coord = src.get("MomentEditorRunCoordinator.swift","")
layout = src.get("MomentEditorRunLayout.swift","")
view = src.get("MomentEditorRunView.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("SELPP-1 presenting-flag", "var presentingFromModel = false" in coord)
need("SELPP-2 present-sets-flag", "presentingFromModel = true" in layout and "defer { presentingFromModel = false }" in layout and "coord.presentingFromModel = true" in view)
# 守卫须在 editing 派生之前（机制序）：presenting hold 早退在 editingBlockId 写点之前
need("SELPP-3 guard-before-derive", 0 < coord.find("EDIT sel presenting hold") < coord.find("ed.editingBlockId = caret.block.id"))
need("SELPP-4 selstep-dedup", 'logOnce("sel-step-' in coord and 'crumb("EDIT sel-step' not in coord)
print("SELPP FAIL: " + "; ".join(problems) if problems else "SELPP OK")
PYEOF
)
if [ "$SELPPOUT" = "SELPP OK" ]; then
  ok "SELPP-1..4 呈现期选区守卫/sel-step 去重"
else
  bad "SELPP 选区乒乓机制漂移：$SELPPOUT"
fi

echo "[CARETALIGN] 光标对齐/回车落点机制锁（fix_ios_caret_align_enter 2026-12-14 真机：光标中心恒高字形约7.7pt、回车后光标显示跳首行行首；线 BM 2026-12-20 改判：caret 高随字号=字号×Web 行高比单点、基线居中单源、split/headingEnter 落点 pending 显式投递）"
CARETALIGNOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
tv = src.get("MomentEditorTextView.swift","")
marks = src.get("MomentMarks.swift","")
blocks = src.get("MomentEditorModelBlocks.swift","")
slash = src.get("MomentEditorModelSlashDetect.swift","")
layout = src.get("MomentEditorRunLayout.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
# 基线派生单源：glyphOrigin 基线 + 字形中心居中；高随字号单点派生（锁行为：字号×行高比、居中半高），定值 26 零残留
need("CARETALIGN-1+5 system-caret-super-clamp", tv.count("override func caretRect(") == 1 and "super.caretRect(for: position)" in tv and "fs * 1.625" in tv and "func caretBaseline(" not in tv and "caretHeight" not in marks)
# 行归属优先行首恰为 offset（空行 caret 归新行不归前行尾）
need("CARETALIGN-2 no-affinity-layer", "selectionAffinity ==" not in tv)
# split/headingEnter 落点 pending 显式（不被 deliver 已在段守卫吞）
need("CARETALIGN-3 split-pending", "pendingCaretOffset = 0" in blocks.split("func splitBlock")[1].split("func exitEmptyBlock")[0] and "pendingCaretOffset = 0" in slash.split("func headingEnter")[1].split("func ")[0])
# deliver 落点记账 + 守卫命中记行（断点可读）
need("CARETALIGN-4 deliver-diag", "EDIT deliver-step" in src.get("MomentEditorModelNav.swift","") and "EDIT deliver hold" in layout)
# 旧居中收高形态退役判据已并入 CARETALIGN-1+5（同判据子集，
# need 棘轮只减不增，覆盖不降）。
print("CARETALIGN FAIL: " + "; ".join(problems) if problems else "CARETALIGN OK")
PYEOF
)
if [ "$CARETALIGNOUT" = "CARETALIGN OK" ]; then
  ok "CARETALIGN-1..5 光标全认系统/split落点pending"
else
  bad "CARETALIGN 光标对齐机制漂移：$CARETALIGNOUT"
fi

echo "[MIXHEAD] 混排物化机制锁（fix_ios_mix_head_bold + F2 扩大根治 2026-12-14）：物化单点、原子段标记落 runs、表格/多行围栏逐行豁免、提交边界物化、斜杠缺口先物化、forge 守卫、卡拆段保文本、工具栏真实区间回投"
MIXHEADOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
atom = src.get("MomentAtomKind.swift","") + src.get("MomentEditorModelMdHandoff.swift","")
detect = src.get("MomentEditorModelSlashDetect.swift","")
slash = src.get("MomentEditorModelSlash.swift","")
handoff = src.get("MomentEditorModelMdHandoff.swift","") + src.get("MomentEditorModelMdEnter.swift","")  # 287 合读面：commit/forge 迁 MdEnter
modelmd = src.get("MomentEditorModelMd.swift","")
nav = src.get("MomentEditorModelNav.swift","")
runcoord = src.get("MomentEditorRunCoordinator.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("MIXHEAD-1 materialize-single-point", "func materializeMixSegment(" in atom and "EDIT mix materialize " in atom)
need("MIXHEAD-2 atom-insert-materializes", "materializeMixSegment(b)" in detect and detect.find("promoteSkeletonAtom(") < detect.find("materializeMixSegment(b)"))
need("MIXHEAD-3 inline-mark-atom-segment", "func applyInlineMarkInAtomSegment(" in handoff and "applyInlineMarkInAtomSegment(act, on: b," in slash and "markRunRange(b, start: s, len: l, key: act)" in handoff)
need("MIXHEAD-4 exempt-table-code", "exempt=" in atom and "emitVerbatim" in atom and "veto code-multiline" not in atom and "materialize veto" not in atom and "mdClassify(text: text" in atom)
need("MIXHEAD-5 mark-kinds", all(k in handoff for k in ['"bold"', '"italic"', '"code"', '"strikethrough"', '"highlight"']) and 'type: "formula"' in atom)
need("MIXHEAD-6 line-atom-kinds", all(k in atom for k in ['"heading\\(hashes)"', '"quote"', '"callout"', '"codeBlock"', '"todo"', '"bulletList"', '"numberList"', '"divider"', '"mathBlock"']))
need("MIXHEAD-7 commit-boundary", "func commitMaterializeMixSegment(" in handoff and "commitMaterializeMixSegment(" in handoff and "via: \"handoff\"" in handoff and "via: \"mdcommit\"" in modelmd and "via: \"transfer\"" in nav and "EDIT mix commit skip marked" in handoff and "undo=fold" in handoff and "landEditingSession(" in runcoord and "sel-transfer" in runcoord)
need("MIXHEAD-8 slash-gaps-materialize", "materializeAtomSegment(b)" in slash and "materializeAtomSegment(b)" in detect and "\"_link\": trimmed" in detect and "atom-materialize" in handoff and "materializeAtomSegment(b)" in atom and "sel-atom-preserve" in atom)
need("MIXHEAD-9 forge-guard", "func forgeAtomSegmentGuard(" in handoff and "forgeAtomSegmentGuard(act, on: b)" in slash and "EDIT md forge veto" in handoff and "atom-identity" in handoff and "EDIT md forge atomize" not in handoff and "atomSkipped" in detect and "segmentHasInlineAtom(target)" in slash)  # I4 血统：整段原子化压平已退役，含原子 forge 改否决保身份
need("MIXHEAD-10 card-split", "func splitSegmentForCard(" in handoff and "EDIT card split" in handoff and slash.count("splitSegmentForCard(act, on: b)") == 2)
need("MIXHEAD-11 exempt-unclosed-fence", "未闭合围栏按" in atom and "段尾闭合" in atom and "table_aligns" in atom)
need("MIXHEAD-12 toolbar-applied-interval", "appliedStart" in nav and "slashSession.appliedStart = s" in slash + handoff and "src=applied" in detect and "sourcePrefix.count" not in detect)
print("MIXHEAD FAIL: " + "; ".join(problems) if problems else "MIXHEAD OK")
PYEOF
)
if [ "$MIXHEADOUT" = "MIXHEAD OK" ]; then
  ok "MIXHEAD-1..12 混排物化/提交边界/forge守卫/卡拆段/豁免/真实区间"
else
  bad "MIXHEAD 混排物化机制漂移：$MIXHEADOUT"
fi

echo "[MIXHEAD-F1] 数据丢失三项锁（混排扩大 F1 审计实证）：highlight 回读专用键、导出 HTML/PDF 原子门与字面剥定界、callout 头行正文/numberList 起始号保真"
MIXHEADF1OUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
marks = src.get("MomentMarks.swift","")
inline = src.get("MomentEditorInline.swift","")
hl = src.get("MomentEditorInlineHighlight.swift","")
lib = src.get("MomentLibraryTypes.swift","")
md = src.get("MomentEditorModelMd.swift","")
blocks = src.get("MomentExportBlocks.swift","")
pdf = src.get("MomentExportPdfDrawBlocks.swift","")
atom = src.get("MomentAtomKind.swift","") + src.get("MomentEditorModelMdHandoff.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("MIXHEAD-13 highlight-roundtrip", "momentRunMarks" in inline and "attrs[.momentRunMarks]" in marks and "attrs[.momentRunMarks]" in marks.split("func runs(from")[-1] and ".momentRunMarks" in hl)
need("MIXHEAD-14 runsEqual-full-keys", all(k in lib.split("func runsEqual")[-1].split("func childrenFrom")[0] for k in ['"highlight"','"wiki"','"sup"','"sub"','"underline"']))
need("MIXHEAD-15 export-atom-gate", "var hasAtomRun" in lib and "!b.hasAtomRun" in blocks and "block.hasAtomRun" in md and "!b.hasAtomRun" in pdf)
need("MIXHEAD-16 pdf-per-run-strip", "ExportInlines.plain(runs: b.runs)" not in pdf and "func stripLiteralMarks(" in pdf and "inlineMarkSpans(text)" in pdf and 'r["_atom"] != nil' in pdf)
need("MIXHEAD-17 callout-head-body", "markedLinesKids(body)" in atom and "tail.isEmpty ? []" in atom and "stripDelims(" not in atom)
need("MIXHEAD-18 number-start-lang-field", 'a["start"] = start' in atom and "围栏语言收字段（I2" in atom and "无 lang 字段" not in atom)
print("MIXHEAD-F1 FAIL: " + "; ".join(problems) if problems else "MIXHEAD-F1 OK")
PYEOF
)
if [ "$MIXHEADF1OUT" = "MIXHEAD-F1 OK" ]; then
  ok "MIXHEAD-13..18 highlight回读/导出原子门/PDF剥定界/callout头行"
else
  bad "MIXHEAD-F1 数据丢失机制漂移：$MIXHEADF1OUT"
fi

echo "[MARKGRAM] 标记文法 core 单源锁（线 I3 2026-12-14）：inlineMarkSpans 委托 FFI core mark_grammar、升格正文 markedChildren 构造、涂装 boldItalic、PDF 顶层剥定界、Diag 文法记行；旧 Swift 文法表与 stripDelims 零残留"
MARKGRAMOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_s = "\n".join(src.values())
md = src.get("MomentEditorModelMd.swift","")
mat = src.get("MomentEditorModelMdHandoff.swift","")
inline = src.get("MomentEditorInline.swift","")
pdf = src.get("MomentExportPdfDrawBlocks.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("MARKGRAM-1 ffi-grammar-single-source", "inlineMarkSpansJson(text: text)" in md and "markedChildrenJson(" in md and '("**", "bold")' not in md)
need("MARKGRAM-2 marked-children-constructor", "func markedChildren(" in md and "markedKids(" in mat and "markedLinesKids(body)" in mat and "stripDelims(" not in all_s)
need("MARKGRAM-3 paint-bolditalic", '"boldItalic"' in inline and 'paintInlineInner(m, kind: "bold"' in inline)
need("MARKGRAM-4 pdf-top-level-strip", "$0.depth == 0" in pdf and '"boldItalic"' in pdf and '"escape"' in pdf)
need("MARKGRAM-5 diag-grammar", "grammar=core-mark" in mat)
need("MARKGRAM-6 promote-children", "bodyChildren" in src.get("MomentAtomKind.swift","") and "children: bodyChildren" in src.get("MomentAtomKind.swift",""))
print("MARKGRAM FAIL: " + "; ".join(problems) if problems else "MARKGRAM OK")
PYEOF
)
if [ "$MARKGRAMOUT" = "MARKGRAM OK" ]; then
  ok "MARKGRAM-1..6 文法core单源/标记children/涂装粗斜/PDF顶层/Diag/升格children"
else
  bad "MARKGRAM 文法单源机制漂移：$MARKGRAMOUT"
fi
echo "[MIXHEAD-I1] highlight core 字段双端同批锁（登记线 I1 2026-12-14）：Node 字段/双读取或/物化落字段/iOS runs 同名对账/导出三面"
MIXHEADIOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
def rd(p):
    try: return open(p, encoding="utf-8").read()
    except OSError: return ""
model = rd("../../../crates/core/src/model.rs")
ihtml = rd("../../../crates/core/src/inline_html.rs")
ied = rd("../../../crates/core/src/inline_editor.rs")
iatom = rd("../../../crates/core/src/inline_atom.rs")
emd = rd("../../../crates/core/src/export_md.rs")
mig = rd("../../../crates/core/src/migrate.rs")
ops = rd("../../web/src/editor/ops.rs")
blocks = rd("../../web/src/blocks.rs")
exp = src.get("MomentExportInlines.swift","")
expmd = src.get("MomentExportMarkdown.swift","")
pdf = src.get("MomentExportPdfDrawBlocks.swift","")
lib = src.get("MomentLibraryTypes.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("MIXHEAD-19 core-field", "pub highlight: Option<bool>" in model and '"highlight"' in mig and "highlight_field_roundtrip_and_dual_read" in model)
need("MIXHEAD-20 dual-read-or", "let hi = hi || marks.highlight" in ihtml and "m.highlight = true" in ihtml and "mark_to_literal" not in ihtml and "hi || field_hi" in emd and "hi || field_hi" in blocks)
need("MIXHEAD-21 materialize-field", "marked_children(text, true)" in ops and "MarkKind::Highlight" in ops and "n.highlight = Some(true)" in ops and "highlight_field=" in ops and "m.highlight = true" in iatom and '"highlight" => node.highlight' in ied and "fn literal_mark_spans" not in ops)  # 合流改判注血统：I1 旧字面扫描退役，文法归 I3 core 单源、字段落位归 I1
# MIXHEAD-22 改判（导出下沉 A，2026-12-17）：iOS MD
# 面 mdRuns 退役、MD 双读归 core export_md
# （hi || field_hi，MIXHEAD-20 同锁 core 面），
# 本腿 MD 位改锁 core、iOS 门面零本地双读残留。
need("MIXHEAD-22 ios-runs-export-dual", '"highlight"' in lib.split("func runsEqual")[-1].split("func childrenFrom")[0] and "segHi || fieldHi" in exp and "hi || field_hi" in emd and "fieldHi" not in expmd and "segHi || fieldHi" in pdf)
print("MIXHEAD-I1 FAIL: " + "; ".join(problems) if problems else "MIXHEAD-I1 OK")
PYEOF
)
if [ "$MIXHEADIOUT" = "MIXHEAD-I1 OK" ]; then
  ok "MIXHEAD-19..22 highlight字段/双读/物化/iOS对账导出"
else
  bad "MIXHEAD-I1 highlight字段机制漂移：$MIXHEADIOUT"
fi
echo "[FENLANG] 围栏语言 lang 字段全链锁（I2 2026-12-14）：core Attrs 位/归一单源/MD 头形/物化升格 forge 收 lang/子编辑 chip/面与导出消费/FFI 账"
FENLANGOUT=$(python3 - <<'PYEOF'

import glob, re
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
def rd(p):
    try: return open(p, encoding="utf-8").read()
    except OSError: return ""
core_atom = rd("../../../crates/core/src/inline_atom.rs")
core_model = rd("../../../crates/core/src/model.rs")
core_md = rd("../../../crates/core/src/md.rs")
core_emd = rd("../../../crates/core/src/export_md.rs")
core_ehtml = rd("../../../crates/core/src/export_html.rs")
ffi = rd("../../../crates/ffi/src/lib.rs")
web_ops = rd("../../web/src/editor/ops.rs")
web_apply = rd("../../web/src/editor/js/apply.js")
web_dispatch = rd("../../web/src/editor/dispatch.rs")
atom = src.get("MomentAtomKind.swift","")
lib = src.get("MomentLibraryTypes.swift","")
panels = src.get("MomentEditorViewPanels.swift","")
detect = src.get("MomentEditorModelSlashDetect.swift","")
handoff = src.get("MomentEditorModelMdHandoff.swift","") + src.get("MomentEditorModelMdEnter.swift","")  # 287 合读面：commit/forge 迁 MdEnter
face = src.get("MomentMdFace.swift","")
eblocks = src.get("MomentExportBlocks.swift","")
einlines = src.get("MomentExportInlines.swift","")
pdf = src.get("MomentExportPdfDrawBlocks.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("FENLANG-1 core-field-normalize", "pub lang: Option<String>" in core_model and "pub fn normalize_code_lang" in core_atom and "pub fn code_lang" in core_atom and "CODE_LANG_CHIPS" in core_atom and "make_code_atom(id: Option<String>, code: &str, lang: Option<&str>)" in core_atom)
need("FENLANG-2 md-head-roundtrip", "normalize_code_lang" in core_emd and "lang_ok" in core_atom and "code_lang_field_roundtrip_and_stock_dual_read" in core_atom and "code_lang_export_roundtrip" in core_emd)
need("FENLANG-3 classify-lang", "Code {\n        lang: Option<String>," in core_md and "normalize_code_lang(Some(&info))" in core_md)
# 合流改判注血统：物化本体 I3 迁 Handoff、lang 收字段随迁；I4 forge 含原子否决保原原子（lang 随原节点保），keepLang 原子化路退役
need("FENLANG-4 ios-materialize-promote-forge", "langs=\\(codeLangs)" in handoff and "codeLang = BlockState.normalizeCodeLang" in atom and "atom-identity" in handoff and "normalizeCodeLang" in lib and "atomLang" in lib)
need("FENLANG-5 subedit-chip-both", "codeLangChips" in panels and "editor.code_lang_none" in panels and "lang: st.type == \"codeBlock\"" in detect and "codeLangs" in web_apply and "lang: codeLang" in web_apply and '"lang"' in web_dispatch)
need("FENLANG-6 face-export-consume", "atomLang(node)" in face and "data-lang" in eblocks and "data-lang" in einlines and "b.codeLang" in pdf and "data-lang" in core_ehtml)
need("FENLANG-7 web-materialize-forge", "mix materialize code lang=" in web_ops and "MdKind::Code { lang, code }" in web_ops and "源围栏语言重套保真" in web_ops)
# chip 集双端同序对账：core 表 vs iOS 镜像逐字同集同序。
core_chips = re.findall(r'"([a-z]+)"', core_atom.split("CODE_LANG_CHIPS")[1].split("];")[0]) if "CODE_LANG_CHIPS" in core_atom else []
ios_chips = re.findall(r'"([a-z]+)"', lib.split("codeLangChips")[1].split("]")[0]) if "codeLangChips" in lib else []
_chip_want = ["rust", "swift", "python", "javascript",
              "typescript", "go", "java", "c", "cpp",
              "html", "css", "json", "markdown", "bash",
              "sql", "kotlin"]
need("FENLANG-8 chip-set-parity",
     core_chips == ios_chips == _chip_want)
need("FENLANG-9 ffi-account", "export_code_block_html(&text, nested_code, None)" in ffi and "bindgen" in ffi)
print("FENLANG FAIL: " + "; ".join(problems) if problems else "FENLANG OK")
PYEOF
)
if [ "$FENLANGOUT" = "FENLANG OK" ]; then
  ok "FENLANG-1..9 lang字段/归一/MD头形/物化forge/chip双端/面导出/chip集对账/FFI账"
else
  bad "FENLANG lang 全链机制漂移：$FENLANGOUT"
fi

echo "[MIXHEAD-I4] 原子身份/children 标记保真锁（登记项 I4 2026-12-14）：草稿字面标记往返、未改不回写、面渲染、选区套用保原子身份、forge 否决、Web/core 同口径；占号 MIXHEAD-23 起，合流与 I1/I2/I3 协调重编"
MIXHEAD_I4_OUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
def rd(path):
    try:
        return open(path, encoding="utf-8").read()
    except OSError:
        return ""
atom = src.get("MomentAtomKind.swift", "")
detect = src.get("MomentEditorModelSlashDetect.swift", "")
slash = src.get("MomentEditorModelSlash.swift", "")
handoff = src.get("MomentEditorModelMdHandoff.swift", "") + src.get("MomentEditorModelMdEnter.swift", "")  # 287 合读面同上
face = src.get("MomentMdFace.swift", "")
model = src.get("MomentEditorModel.swift", "")
core_atom = rd("../../../crates/core/src/inline_atom.rs")
core_editor = rd("../../../crates/core/src/inline_editor.rs")
core_html = rd("../../../crates/core/src/inline_html.rs")
core_test = rd("../../../crates/core/tests/inline_editor.rs")
web_dispatch = rd("../../web/src/editor/dispatch.rs")
web_ops = rd("../../web/src/editor/ops.rs")
web_js = rd("../../web/src/editor/js/apply.js")
problems = []
def need(name, cond):
    if not cond:
        problems.append(name)
# 合流改判注血统：草稿扩展迁 MomentAtomKind（体量锁）；升格构造归 I3 markedChildren、<mark> 字段归 I1、Web 物化归 marked_child_nodes，I4 草稿往返/身份语义不变
need("MIXHEAD-23 ios-draft-encode", "static func atomDraftText(" in atom and "draftFromChildren(" in atom and 'marks.append(("==", "=="))' in atom and '("`` ", " ``")' in atom and "origDraft" in model and "origDraft: BlockState.atomDraftText(atom)" in detect)
need("MIXHEAD-24 ios-draft-parse-veto", "static func atomChildrenFromDraft(" in atom and "inlineAtomMdLineChildrenJson(" in atom and "if nested || parsed.isEmpty" in atom and 't != "link"' in atom)
need("MIXHEAD-25 unchanged-shortcut", "let unchanged = draft == origDraft" in atom and "EDIT atom draft commit" in atom and "atomEditNode(" in detect and "text == moment_core::atom_body_draft(k)" in web_dispatch and "if !unchanged" in web_dispatch)
need("MIXHEAD-26 ios-face-marks-cache", "BlockState.atomDraftText(node)" in face and "func appendBody(" in face and "BlockState.isTextAtom(node)" in face and "T.mdFaceHighlightUI" in face and "Marks.inlineCodeBg" in face)
need("MIXHEAD-27 mark-skips-atom", 'r["_atom"] != nil' in slash and "EDIT mark sel-atom-preserve" in slash and "atoms=\\(atomSkipped)" in slash)
need("MIXHEAD-28 formula-atom-insert-preserve", "EDIT slash formula veto" in handoff and "selContainsAtom(b, start: selStart" in handoff and "EDIT atom insert sel-atom-preserve" in detect and "at0 = s; l = 0" in detect)
need("MIXHEAD-29 forge-veto-span", "atom-identity" in handoff and "EDIT md forge atomize" not in handoff and 'act != "paragraph"' in detect and "atom-identity \\(b.id) via=span" in detect and "atomSkipped=\\(atomSkipped)" in detect)
need("MIXHEAD-30 materialize-marked-children", "markedKids(" in handoff and "markedLinesKids(body)" in handoff and "func stripDelims" not in atom and "stripDelims(" not in atom and "atomFromDraft" not in atom)
need("MIXHEAD-31 web-draft-expand-range", "data-mn-atom-draft" in core_editor and "getAttribute('data-mn-atom-draft')" in web_js and web_js.count("expandRangeToAtoms(el);") >= 2 and "function expandRangeToAtoms(el)" in web_js)
need("MIXHEAD-32 core-draft-roundtrip", "pub fn is_text_atom_type(" in core_atom and "pub fn atom_children_to_draft(" in core_atom and "pub fn atom_body_draft(" in core_atom and "pub fn draft_to_atom_children(" in core_atom and "fn atom_draft_marks_roundtrip()" in core_atom)
need("MIXHEAD-33 core-wrap-identity", "fn is_atom_node(" in core_html and "fn mark_to_literal(" not in core_html and "is_atom_node(&kid)" in core_html and "fn mark_wrap_over_atom_preserves_identity()" in core_test)
need("MIXHEAD-34 web-materialize-identity", web_ops.count("marked_child_nodes(") >= 6 and "draft_to_atom_children(" in web_dispatch and "strip_literal_delims" not in web_ops and "inline atom draft" in web_dispatch and "a.plain_text().encode_utf16().count()" in web_dispatch)
print("MIXHEAD-I4 FAIL: " + "; ".join(problems) if problems else "MIXHEAD-I4 OK")
PYEOF
)
if [ "$MIXHEAD_I4_OUT" = "MIXHEAD-I4 OK" ]; then
  ok "MIXHEAD-23..34 原子草稿往返/未改保真/面渲染/选区保身份/forge否决/Web-core同口径"
else
  bad "MIXHEAD-I4 原子身份机制漂移：$MIXHEAD_I4_OUT"
fi
echo "[CLIPMAT] 剪贴板原子身份+未聚焦物化锁（登记线 I5 2026-12-14）：私有载荷双写/校验对账/续号/粘贴 splice/打开有界物化/双端同 schema"
CLIPMATOUT=$(python3 - <<'PYEOF'
import glob, os
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
clip = src.get("MomentEditorRunPaste.swift","")
tv = src.get("MomentEditorTextView.swift","")
model = src.get("MomentEditorModel.swift","")
runpaste = src.get("MomentEditorRunPaste.swift","")
coord = src.get("MomentEditorTextCoordinator.swift","")
web = ""
for p in ["../../web/src/editor/clipmat.rs",
          "../../web/src/editor/js/core.js",
          "../../web/src/editor/js/canvas.js",
          "../../web/src/editor/js/selection.js",
          "../../web/src/editor/dispatch.rs",
          "../../web/src/editor.rs"]:
    if os.path.exists(p):
        web += open(p, encoding="utf-8").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("CLIPMAT-1 payload-dual-write", "com.canopies.moment.inlines" in clip and "public.utf8-plain-text" in clip and "setItems" in clip and "moment-inlines" in clip)
need("CLIPMAT-2 copy-cut-structured", "writeAtomSelection" in tv and "override func cut" in tv and "deleteBackward()" in tv)
need("CLIPMAT-3 paste-validate-renew", "plain-mismatch" in clip and "clipboard-mismatch" in clip and "blockOnlyTypes" in clip and "func renew" in clip and "readPasteboard" in tv)
need("CLIPMAT-4 paste-splice-materialize", "func insertPastedInlines(" in clip and "materializeMixSegment(b)" in clip and "pasteStaysLiteral" in clip and "handlePasteInlines" in runpaste and "handlePasteInlines" in coord)
need("CLIPMAT-5 open-bounded-materialize", "func materializeImportedSegmentsOnOpen(" in clip and "materializeImportedSegmentsOnOpen()" in model and "deferred=" in clip and "maxSegments = 200" in clip and "hasLiteralMdTrace" in clip)
need("CLIPMAT-6 web-same-schema", "application/x-moment-inlines+json" in clip and "application/x-moment-inlines+json" in web and "data-moment-inlines" in web and "pasteInlines" in web and "sanitize_clipboard_inlines" in web)
need("CLIPMAT-7 web-open-materialize", "materialize_atom_segments_on_open" in web and "mix open materialize" in web and "clipmat_open_materialize_bounded" in web)
need("CLIPMAT-9 cross-end-html-blocks", "func htmlCarrier(" in clip and "plain: String) -> Data" in clip and "-> String {" not in clip.split("func htmlCarrier(")[1].split("func carrierData(")[0] and "func carrierData(" in clip and clip.count('"public.html"') >= 3 and "moment-blocks" in web and "sanitize_clipboard_blocks" in web and "op_paste_blocks" in web and "copyBlocks" in web and "__mnClipWriteBlocks" in web and "clipSpanIsDocWide" in web)
need("CLIPMAT-8 diag-decisions", "EDIT clip copy structured" in clip and "EDIT clip paste structured" in clip and "EDIT clip paste reject" in clip and "EDIT mix open materialize" in clip)
need("CLIPMAT-10 href-carrier-sanitize-proof", "moment.invalid/clip#" in clip and "moment.invalid/clip#" in web and "clipHrefPrefix" in clip and "CLIP_HREF" in web and "htmlLen=" in web)
print("CLIPMAT FAIL: " + "; ".join(problems) if problems else "CLIPMAT OK")
PYEOF
)
if [ "$CLIPMATOUT" = "CLIPMAT OK" ]; then
  ok "CLIPMAT-1..9 剪贴板身份/校验续号/splice/打开有界物化/双端同schema"
else
  bad "CLIPMAT 剪贴板物化机制漂移：$CLIPMATOUT"
fi

echo "[TAPFACE] 行内点按命中账单源锁（线E 2026-12-14）：原子+标记+标签三族同账认模型 runs、统一编辑框面板、miss 记面数/最近面；旧只认 atomKey 账零残留"
TAPFACEOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
tv = src.get("MomentEditorTextView.swift","")
# 改判（线 X 项5 体量锁拆册）：预览映射族自 Hashtag 拆至 MomentEditorMdPreviewMap.swift，合读面随迁、判据本体不变。
hashf = src.get("MomentEditorHashtag.swift","") + src.get("MomentEditorMdPreviewMap.swift","")
panels = src.get("MomentEditorViewPanels.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("TAPFACE-1 faces-single-source", "enum InlineTapFaces" in hashf and "InlineTapFaces.faces(" in tv and "Marks.atomKey" not in tv.split("func handleAtomTap")[-1])
need("TAPFACE-2 mark-kinds-account", all(k in hashf for k in ['"_link", "link"','"highlight", "highlight"','"bold", "bold"','"strikethrough", "strikethrough"','"hashtag"']) and "HashtagScan.ranges(in: t)" in hashf)
need("TAPFACE-3 unified-panel", "func openMarkEdit" in hashf and "func commitMarkEdit" in hashf and "ed.openMarkEdit(face: face)" in tv and "ed.openAtomEdit(block: face.block" in tv)
need("TAPFACE-4 miss-diag-decision", "faces=" in tv and "nearest=" in tv and "EDIT inline tap hit" in tv)
need("TAPFACE-5 writeback-drift-guard", "mark edit commit drift" in hashf and "st.origDraft" in hashf and "removeRunRange(b, start: lo" in hashf)
need("TAPFACE-6 link-url-field", 'editor.atomEdit?.type == "link"' in panels and "editor.atomEdit?.url" in panels)
mdv = src.get("MomentMdTextGroupView.swift","")  # 308 B 件整替：字符点按认承载回调
need("TAPFACE-7 md-preview-span-single-source", "func mdSrcSpans" in hashf and "inlineMarkSpans(text)" in hashf and "handleMdPreviewCharTap" in hashf and "onCharTap" in mdv)
need("TAPFACE-8 md-preview-no-materialize", "func commitMdMarkEdit" in hashf and "src-preserved" in hashf and "materialize" not in hashf.split("func commitMdMarkEdit")[-1] and "markedChildren" not in hashf.split("func commitMdMarkEdit")[-1])
need("TAPFACE-9 md-preview-drift-guard", "md mark edit commit drift" in hashf and "st.srcOrigFull" in hashf and "prefix + draft + suffix" in hashf)
need("TAPFACE-10 md-preview-footnote-def", "mdFootnoteDef" in hashf and '"footnote"' in hashf)
print("TAPFACE FAIL: " + "; ".join(problems) if problems else "TAPFACE OK")
PYEOF
)
if [ "$TAPFACEOUT" = "TAPFACE OK" ]; then
  ok "TAPFACE-1..10 命中账三族/统一面板/miss决策/写回对账/链接URL/预览span保源码"
else
  bad "TAPFACE 行内点按机制漂移：$TAPFACEOUT"
fi

echo "[SLASHHEAD] iOS 空段斜杠首插同行混排锁（线G 2026-12-14，Web EMPTY_HEAD_ATOM_ACTS 同口径）：胶囊五型空段产原子+开面板，标题/列表/待办保留块级forge续行（Web三型定案改判），升格逐项保checked/start，表格等负对照不入集，模拟器 slash-head 真序列景登记"
SLASHHEADOUT=$(python3 - <<'PYEOF'
import glob, re
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
atom = src.get("MomentAtomKind.swift","")
detect = src.get("MomentEditorModelSlashDetect.swift","")
scenes = src.get("MomentSimScenes.swift","") + src.get("MomentSimAuditMd.swift","") + src.get("MomentSimCaretEnter.swift","") + src.get("MomentSimKbAvoid.swift","") + src.get("MomentSimKbSlashInsert.swift","") + src.get("MomentSimSlashSeq.swift","")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
m = re.search(r"emptyHeadAtomActs: Set<String> \{\s*\[(.*?)\]\s*\}", atom, re.S)
acts = set(re.findall(r'"(\w+)"', m.group(1))) if m else set()
need("SLASHHEAD-1 acts-exact", acts == {"quote","callout","codeBlock","formula","mathBlock"})
need("SLASHHEAD-2 negative-acts", not acts & {"table","divider","image","gallery","imageTextRow","paragraph","imgTextCard","musicCard","heading1","heading2","heading3","todo","bulletList","numberList"})
need("SLASHHEAD-3 empty-gate", "return !restTrimmed.isEmpty" in detect and "|| Self.emptyHeadAtomActs.contains(act)" in detect)
need("SLASHHEAD-4 panel-open-diag", "let emptyHead = l == 0" in detect and "EDIT slash head atom insert" in detect and "form=atom panel=open" in detect and "openAtomEdit(block: b, atom: node)" in detect)
blocks = src.get("MomentEditorModelBlocks.swift","")
need("SLASHHEAD-5 promote-per-item", "hosts.append(n)" in atom and 'attrs["checked"] = c' in atom and 'attrs["start"] = st' in atom and "EDIT atom continue" not in blocks)
need("SLASHHEAD-6 sim-scene", '"slash-head"' in scenes and "func planSlashHead()" in scenes and "slash-head \\(act)" in scenes)
# 乙去向 oracle（audit 49300927569 三型假红）：forge 乙升格入宿主原子正文、b.text 只剩占位，终判须查 atomBodyText 展开且 forge 查首原子正文，禁回 b.text.contains 凑判；中间 typed 账分辨键入未落/升格丢文。
need("SLASHHEAD-7 yi-oracle-atom-body", "BlockState.atomBodyText($0)" in scenes and 'bodies.first?.contains("乙")' in scenes and 'b.text.contains("乙")' not in scenes)
need("SLASHHEAD-8 typed-midlog", "slash-head \\(act) typed" in scenes and "bodies=[" in scenes)
print("SLASHHEAD FAIL: " + "; ".join(problems) if problems else "SLASHHEAD OK")
PYEOF
)
if [ "$SLASHHEADOUT" = "SLASHHEAD OK" ]; then
  ok "SLASHHEAD-1..8 五型产原子/三型forge改判/升格逐项/真序列景登记/乙正文oracle"
else
  bad "SLASHHEAD 空段首插机制漂移：$SLASHHEADOUT"
fi

echo "[GLASSSUB] 玻璃面副标题深色对比锁（线K 2026-12-14）：glassSubtitle 令牌单源浅同 textSecondary/深提亮，浮动玻璃面次级文全消费、内容卡面负对照不串，模拟器深/浅景登记"
GLASSSUBOUT=$(python3 - <<'PYEOF'
import glob, re
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
tok = (src.get("MomentTokens.swift", "") + src.get("MomentGlass.swift", ""))
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("GLASSSUB-1 token-values", "dyn(0x48494F, 0xD8D8DE)" in tok and "var glassSubtitle" in tok)
need("GLASSSUB-2 light-no-regress", "dyn(0x626267, 0x98989D)" in tok)
consumers = ["MomentEditorHeader.swift","MomentHomeHeader.swift","MomentEditorMenus.swift",
 "MomentEditorViewPanels.swift","MomentEditorFindBar.swift","MomentExportPanel.swift","MomentSettingsBackup.swift","MomentRecycleBin.swift",
 "MomentHomeMultiSelect.swift","MomentEditorBlockRow.swift","MomentSingleHostFace.swift"]  # 308 B 件整替：代码 chip 消费面随单宿主面迁
# 线 AT 改判：弱字形两面（菜单 chevron/斜杠空态图标）改走 panelGlyphMuted，
# 副标题文面仍 glassSubtitle 全消费；计数认两令牌合计（字形面迁移不算消费退潮）。
# 线 BA 改判：导出行副标改主色提对比（蓝玻璃最坏界），该面一处迁移不算退潮，阈值 26→25。
need("GLASSSUB-3 consumers", all("T.glassSubtitle" in src.get(c, "") for c in consumers)
     and sum(src.get(c, "").count("T.glassSubtitle") + src.get(c, "").count("T.panelGlyphMuted") for c in consumers) >= 25
     and sum(src.get(c, "").count("T.panelGlyphMuted") for c in consumers) >= 2)
need("GLASSSUB-4 content-face-negative", "T.glassSubtitle" not in src.get("MomentHomeGrid.swift", "")
     and "T.glassSubtitle" not in src.get("MomentCardBlockView.swift", ""))
scenes = src.get("MomentSimScenes.swift", "") + src.get("MomentSimCaretEnter.swift", "") + src.get("MomentSimKbAvoid.swift", "") + src.get("MomentSimKbSlashInsert.swift", "") + src.get("MomentSimSlashSeq.swift", "")
need("GLASSSUB-5 sim-scenes", '"glass-subtitle-dark"' in scenes and '"glass-subtitle-light"' in scenes
     and "func openGlassSubtitleScene" in scenes)
print("GLASSSUB FAIL: " + "; ".join(problems) if problems else "GLASSSUB OK")
PYEOF
)
if [ "$GLASSSUBOUT" = "GLASSSUB OK" ]; then
  ok "GLASSSUB-1..5 令牌单源/浅零回归/浮动玻璃消费/内容面负对照/深浅景"
else
  bad "GLASSSUB 玻璃副标题机制漂移：$GLASSSUBOUT"
fi

echo "[DINODARK] 恐龙头像深色线宽12锁（线L 2026-12-14 用户选模拟④）：现状色不变、深12/浅22 单源令牌，头像面+导出同消费，模拟器深/浅景登记"
DINODARKOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
av = src.get("MomentHomeAvatar.swift", "")
tok = (src.get("MomentTokens.swift", "") + src.get("MomentGlass.swift", ""))
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("DINODARK-1 token", "static func strokeWidth(dark: Bool)" in av and "dark ? 12 : 22" in av)
need("DINODARK-2 color-unchanged", "dyn(0x8A9BB0, 0xE5E7EB)" in tok and "T.iconMuted" in av)
need("DINODARK-3 avatar-consume", "Self.strokeWidth(" in av and "colorScheme == .dark" in av and "lineWidth: 22" not in av)
need("DINODARK-4 export-consume", "DinoView.strokeWidth(" in src.get("MomentExportPdfDraw.swift", "")
     and "setLineWidth(22" not in src.get("MomentExportPdfDraw.swift", ""))
scenes = src.get("MomentSimScenes.swift", "") + src.get("MomentSimCaretEnter.swift", "") + src.get("MomentSimKbAvoid.swift", "") + src.get("MomentSimKbSlashInsert.swift", "") + src.get("MomentSimSlashSeq.swift", "")
need("DINODARK-5 sim-scenes", '"dino-dark-line12"' in scenes and '"dino-light-line22"' in scenes
     and "func openDinoLineScene" in scenes)
print("DINODARK FAIL: " + "; ".join(problems) if problems else "DINODARK OK")
PYEOF
)
if [ "$DINODARKOUT" = "DINODARK OK" ]; then
  ok "DINODARK-1..5 深12/浅22单源/色不变/头像+导出消费/深浅景"
else
  bad "DINODARK 恐龙深色线宽机制漂移：$DINODARKOUT"
fi

echo "[DINOWHITE] 恐龙浅色白边4锁（线M 2026-12-14 用户定版 white 4）：浅原灰蓝/22+白边4（白线30先画）、深近白/12白边0，头像+PDF+HTML导出同单点，模拟器景登记"
DINOWHITEOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
av = src.get("MomentHomeAvatar.swift", "")
pdf = src.get("MomentExportPdfDraw.swift", "")
chrome = src.get("MomentExportChrome.swift", "")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("DINOWHITE-1 token", "static func whiteOutlineWidth(dark: Bool)" in av and "dark ? 0 : 4" in av and "dark ? 12 : 22" in av)
need("DINOWHITE-2 avatar-consume", "Self.whiteOutlineWidth(" in av and "Color.white" in av and "line + 2 * outline" in av)
need("DINOWHITE-3 pdf-consume", "DinoView.whiteOutlineWidth(" in pdf and "UIColor.white" in pdf and "line + 2 * outline" in pdf)
need("DINOWHITE-4 html-consume", "DinoView.whiteOutlineWidth(" in chrome and "DinoView.strokeWidth(" in chrome and 'stroke-width=\\"22\\"' not in chrome)
scenes = src.get("MomentSimScenes.swift", "") + src.get("MomentSimAuditPlain.swift", "")
need("DINOWHITE-5 sim-scene", '"dino-light-white4"' in scenes and '"dino-dark-line12"' in scenes)
print("DINOWHITE FAIL: " + "; ".join(problems) if problems else "DINOWHITE OK")
PYEOF
)
if [ "$DINOWHITEOUT" = "DINOWHITE OK" ]; then
  ok "DINOWHITE-1..5 浅白边4/深0单源/头像+PDF+HTML消费/景登记"
else
  bad "DINOWHITE 恐龙浅色白边机制漂移：$DINOWHITEOUT"
fi

echo "[ATOMOVERFLOW] 原子输入态面层跟随锁（线R 2026-12-14 真机引用单行溢出）：didChange组字/提交双支同拍handleLayout、面宽段帧派生封顶、模拟器atom-input-overflow四面型同拍量测景登记"
ATOMOVERFLOWOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
coord = src.get("MomentEditorRunCoordinator.swift", "")
decor = src.get("MomentEditorRunDecor.swift", "")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
did = coord.split("func textViewDidChange(_ tv: UITextView)")[1].split("func textViewDidChangeSelection")[0] if "func textViewDidChange(_ tv: UITextView)" in coord else ""
need("ATOMOVERFLOW-1 didchange-layout", did.count("handleLayout()") >= 2 and "wasComposing = true" in did and 'flushUnsyncedEdit(tv, reason: "didChange")' in did)
# 改判（2026-12-28 [378]）：引用/提示只双栏填栏，面宽条件式 fillColumn ? 栏宽 : min(栏宽,内容宽)，单列/代码/公式封顶口径不变。
need("ATOMOVERFLOW-2 face-geometry", "var width = frame.maxX + face.rightPad" in decor and "? tv.bounds.width" in decor and ": min(tv.bounds.width, width)" in decor and "Marks.spreadWidth > 0" in decor)
need("ATOMOVERFLOW-3 negative-layoutonly", "onLayoutSubviews" in src.get("MomentEditorRunView.swift", ""))
scenes = src.get("MomentSimScenes.swift", "") + src.get("MomentSimUndoBlocks.swift", "") + src.get("MomentSimAuditMd.swift", "")
need("ATOMOVERFLOW-4 sim-scene", '"atom-input-overflow"' in scenes and "func planAtomInputOverflow()" in scenes and "atom-overflow \\(kind)" in scenes)
need("ATOMOVERFLOW-5 four-kinds", all(k in scenes for k in ['("quote"', '("callout"', '("code"', '("math"']))
print("ATOMOVERFLOW FAIL: " + "; ".join(problems) if problems else "ATOMOVERFLOW OK")
PYEOF
)
if [ "$ATOMOVERFLOWOUT" = "ATOMOVERFLOW OK" ]; then
  ok "ATOMOVERFLOW-1..5 didChange双支同拍布局/面几何封顶/四面型景登记"
else
  bad "ATOMOVERFLOW 原子输入态面层机制漂移：$ATOMOVERFLOWOUT"
fi

echo "[CARETANCHOR] 光标锚统一锁（线X 2026-12-14）：意图代次防异步误清、投递负选长钳制+组字守卫、forge内容坐标、空项退出显式意图、affinity行归属、撤销原子占位+嵌套单元、caret-anchor景登记"
CARETANCHOROUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("CARETANCHOR-1 intent-gen", "caretIntentGen" in src.get("MomentEditorModel.swift","") and "clearCaretIntent(ifGen" in all_src)
need("CARETANCHOR-2 no-unguarded-async-clear", "DispatchQueue.main.async {\n                ed.pendingCaretOffset = nil" not in all_src and "DispatchQueue.main.async {\n                    ed.pendingCaretOffset = nil" not in all_src)
need("CARETANCHOR-3 delivery-clamp", all_src.count("max(0, endLoc - loc)") >= 2)
need("CARETANCHOR-4 forge-content-coord", "contentCol" in src.get("MomentEditorModelSlash.swift","") and "tokCol, lineLen" not in src.get("MomentEditorModelSlash.swift",""))
# 改判血统（2026-12-15 合流分诊）：线 X 落码用 .backward
# （UITextView affinity 上游值），锁误写 .upstream 自入仓
# 即红（基线 f8eee36d 同红实证）；改锁真值 + upstream 归前行变量。
# 改判（2026-12-23 系统层面对齐）：affinity 行归属自研层整替退役，亲和全认系统。
# 221 census 并入同 need（棘轮不增）：产品码选区写者恒 17 处（新写者必先 census
# 判组字可达性并更新本账；第 17 处=选区删除漏斗删后光标塌缩，marked 守卫
# 组字不可达）、组字期零自研写入守卫全点在位、布局/光标发布合并
# defer 调度单点在位——任一漂移即红，防组字期选区/重活回潮。
# 改判（2026-12-24 250 上屏跳末字左侧）：geo 诊断去 caretRect 量测
# （cr.height 判据退役、矮帧认 bounds.height<fs*2）；第 18 处写者=
# 提交拍 caret 校正（RunSig，marked 已清才写、组字不可达）入账。
# 改判血统（2026-12-31 组字整替）：三写者整删，
# 合计 20→16、组字面零写者；其余写者组字不可达。
census_expected = {"MomentEditorModelNav.swift": 3, "MomentEditorRunLayout.swift": 1, "MomentEditorRunSpan.swift": 1, "MomentEditorTextView.swift": 2, "MomentMdTextGroupView.swift": 2, "MomentEditorCompose.swift": 0, "MomentEditorSelectAll.swift": 6, "TitleTextField.swift": 1} # 改判血统（2026-12-31 整替）：三写者整删，产品面合计16、组字面零写者
census_counts = {f: open(f, encoding="utf-8").read().count("selectedRange = NSRange") + open(f, encoding="utf-8").read().count("selectedTextRange = ") for f in census_expected}
need("CARETANCHOR-5 system-affinity+super-clamp-height+compose-census", "selectionAffinity ==" not in src.get("MomentEditorTextView.swift","") and "override func caretRect(" in src.get("MomentEditorTextView.swift","") and "super.caretRect(for: position)" in src.get("MomentEditorTextView.swift","") and "fs * 1.625" in src.get("MomentEditorTextView.swift","") and "EDIT caret compose-geo" in src.get("MomentEditorTextView.swift","") and "lag=" in src.get("MomentEditorTextView.swift","") and "noteComposeGeo()" in src.get("MomentEditorRunCoordinator.swift","") and census_counts == census_expected and "func scheduleComposeFlush()" in src.get("MomentEditorRunSig.swift","") and "scheduleComposeFlush()" in src.get("MomentEditorRunLayout.swift","") and "scheduleComposeFlush()" in src.get("MomentEditorRunCoordinator.swift","") and src.get("MomentEditorModelNav.swift","").count("markedTextRange == nil") >= 4 and "guard tv.markedTextRange == nil" in src.get("MomentEditorRunSpan.swift","") and "tv.markedTextRange == nil" in src.get("MomentEditorRunView.swift","") and "tv.markedTextRange == nil" in src.get("MomentEditorCompose.swift","") and "guard markedTextRange == nil" in src.get("MomentMdTextGroupView.swift","") and src.get("MomentEditorText.swift","").count("guard tv.markedTextRange == nil else { return }") >= 2 and "measureDelta" in src.get("MomentSimCaretAnchor.swift","") and "branch=short" in src.get("MomentEditorRunView.swift","") and "fixComposeCommitCaret" not in src.get("MomentEditorRunSig.swift","") and "composeMeasureGen" in src.get("MomentEditorRunSig.swift","") and "composeMeasureGen" in src.get("MomentEditorModel.swift","") and "bounds.height < fs * 2" in src.get("MomentEditorTextView.swift","") and {f: src.get(f,"").count("emptyParagraphLineHeight") for f in ["MomentEditorRunLayoutFill.swift","MomentEditorRunMap.swift","MomentEditorRunView.swift"]} == {"MomentEditorRunLayoutFill.swift":3,"MomentEditorRunMap.swift":2,"MomentEditorRunView.swift":0} and "preH" in src.get("MomentSimCaretAnchor.swift","") and "func emptyRowClamp" in src.get("MomentEditorRunRow.swift","") and "EDIT run rowclamp" in src.get("MomentEditorRunRow.swift","") and "? 24" not in src.get("MomentEditorRunRow.swift","") and "topOK" in src.get("MomentSimCaretAnchor.swift","") and "cardBottom" in src.get("MomentSimCaretAnchor.swift","") and "compose-collapse" in src.get("MomentSimCaretAnchor.swift","") and "compose-flush" in src.get("MomentSimCaretAnchor.swift","") and "lastRowClampBranch" in src.get("MomentEditorRunRow.swift","") and "alignment: .top" in src.get("MomentEditorRunRow.swift","") and "shiftedShadow" in src.get("MomentEditorRunSig.swift","") and "fixMarkedCaretEnd" not in all_src and "growthLagTarget" not in all_src)
need("CARETANCHOR-6 undo-units", "item.nestedList" in src.get("MomentEditorModelHistory.swift","") and "\\u{FFFC}" in src.get("MomentEditorModelHistory.swift",""))
scenes = src.get("MomentSimScenes.swift","") + src.get("MomentSimAuditMd.swift","") + src.get("MomentSimCaretEnter.swift","") + src.get("MomentSimCaretAnchor.swift","") + src.get("MomentSimCaretAnchorMeasure.swift","") + src.get("MomentSimKbAvoid.swift","") + src.get("MomentSimKbSlashInsert.swift","") + src.get("MomentSimSlashSeq.swift","")
# 改判（2026-12-23 caretRect 整替后）：caret-height 旧比值带锁自研高作废，
# 同一 need 合计式改锁行为谓词+负对照在位、旧带字面零残留（need 棘轮不增）。
need("CARETANCHOR-7 sim-scene+behavior-caret", '"caret-anchor"' in scenes and "func planCaretAnchor()" in scenes and scenes.count("caret-anchor ") >= 6 and "func caretFitsLine(" in scenes and "caret-negctl" in scenes and "compose-marked" in scenes and "setMarkedText(" in scenes and "tall=" in scenes and "let lineTol: CGFloat = 1" in src.get("MomentSimCaretAnchorMeasure.swift","") and "ratio1 >= 1.45" not in src.get("MomentSimCaretAnchorMeasure.swift","") and "compose-empty" in scenes and "ca-empty" in scenes and "delete-boundary" in scenes and "card-boundary" in src.get("MomentEditorModelBlocks.swift","") and "card-boundary" in src.get("MomentEditorModelCards.swift",""))
print("CARETANCHOR FAIL: " + "; ".join(problems) if problems else "CARETANCHOR OK")
PYEOF
)
if [ "$CARETANCHOROUT" = "CARETANCHOR OK" ]; then
  ok "CARETANCHOR-1..7 意图代次/投递钳制/forge坐标/affinity/撤销单元/景登记"
else
  bad "CARETANCHOR 光标锚机制漂移：$CARETANCHOROUT"
fi

echo "[FORMULACARET] 公式后光标锁（2026-12-15 真机）：投递成功退役focus意图与认领路单账/claim早退记因/formula-caret景登记"
FORMULACARETOUT=$(python3 - <<'PYEOF'
import glob
src={p:open(p,encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_src="\n".join(src.values()); problems=[]
def need(n,c):
    if not c: problems.append(n)
need("FORMULACARET-1 retire", all_src.count("retireDeliveredFocus(ed, fid)") == len([ln for ln in all_src.splitlines() if ln.strip() == "retireDeliveredFocus(ed, fid)"]) and "EDIT focus retire delivered" in all_src)
# 2026-12-26 改判：no-window 为入窗前构造常态，游程面对齐块面静默留账（入窗钩驱动），warn 只留 non-member 真异常；锁 [300] 同账。
need("FORMULACARET-2 claim-skip-diag", "why=non-member" in all_src and "why=no-window" not in all_src)
need("FORMULACARET-3 scene", "func planFormulaCaret()" in all_src and '"formula-caret"' in all_src)
print("FORMULACARET FAIL: "+"; ".join(problems) if problems else "FORMULACARET OK")
PYEOF
)
if [ "$FORMULACARETOUT" = "FORMULACARET OK" ]; then ok "FORMULACARET-1..3 投递退役/claim记因/景登记"; else bad "FORMULACARET 机制漂移：$FORMULACARETOUT"; fi

echo "[SPLASHDITHER] 深色开屏渐变色带锁（2026-12-15 真机下半部波浪纹）：±1LSB确定性噪点平铺打散8-bit等高线/渐变色值不动"
SPLASHDITHEROUT=$(python3 - <<'PYEOF'
import pathlib
src=pathlib.Path("MomentSplash.swift").read_text()
problems=[]
def need(name,cond):
    if not cond: problems.append(name)
need("SPLASHDITHER-1 tile", "enum SplashDither" in src and "resizingMode: .tile" in src)
need("SPLASHDITHER-2 amplitude", "% 3" in src and "scale: 3" in src)
need("SPLASHDITHER-3 overlay", "Image(uiImage: SplashDither.tile)" in src)
print("SPLASHDITHER FAIL: "+"; ".join(problems) if problems else "SPLASHDITHER OK")
PYEOF
)
if [ "$SPLASHDITHEROUT" = "SPLASHDITHER OK" ]; then ok "SPLASHDITHER-1..3 抖动瓦片/幅度/平铺"; else bad "SPLASHDITHER 机制漂移：$SPLASHDITHEROUT"; fi
echo "[SIMONCE] 模拟器景单次启动锁（2026-12-15 empty-note 三跑）：onAppear 重触发不得重开多例 runner"
SIMONCEOUT=$(python3 - <<'PYEOF'
import glob
src={p:open(p,encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_src="\n".join(src.values()); problems=[]
def need(n,c):
    if not c: problems.append(n)
need("SIMONCE-1 guard", "static var launched = false" in all_src and "guard !SimScene.launched else { return }" in all_src)
need("SIMONCE-2 diag", "SIM scene launch" in all_src and "once=1" in all_src)
print("SIMONCE FAIL: "+"; ".join(problems) if problems else "SIMONCE OK")
PYEOF
)
if [ "$SIMONCEOUT" = "SIMONCE OK" ]; then ok "SIMONCE-1..2 单次启动门/Diag记账"; else bad "SIMONCE 机制漂移：$SIMONCEOUT"; fi

echo "[KBAVOID] 键盘升起光标行可见锁（线A 2026-12-15 真机点最下行不上推）：键盘事实第二触发路/现取光标矩形/delta直调offset钳域/手动滚动不抢/面板开合重判/kb-avoid真点景登记"
KBAVOIDOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
vc = src.get("MomentEditorViewContent.swift", "") + src.get("MomentEditorCaretFollow.swift", "") + src.get("MomentEditorHotZone.swift", "")  # SZ216 拆分合读面（合流 1.3.7/187）：跟随机制迁 CaretFollow，判据不变
problems = []
def need(name, cond):
    if not cond: problems.append(name)
_kb_surfaces = ["single", "col0", "col1", "flow"]
need("KBAVOID-1 kb-trigger", "var kbFollowSig" in vc and vc.count("onChange(of: kbFollowSig)") == len(_kb_surfaces) and all('surface: "%s"' % s in vc for s in _kb_surfaces) and "ui.kbVisible" in vc and "ui.kbPad" not in vc)
need("KBAVOID-2 fresh-caret-rect", "tv.caretRect(for: pos)" in vc and "editor.tvForBlock(bid)" in vc)
need("KBAVOID-3 predicted-write", "setContentOffset" in vc and "adjustedContentInset" in vc and "sv.scrollRectToVisible" not in vc and "sv.contentOffset = CGPoint(" not in vc)
need("KBAVOID-4 user-scroll-guard", "reason=userScrolled" in vc and "kbVisibleAtUserScroll" in vc and "caretEventAt" in src.get("MomentEditorModel.swift", ""))
need("KBAVOID-5 panel-sig", "caretScrollSig" in vc)
need("KBAVOID-6 negative-old-sig-only", "onChange(of: caretScrollSig)" in vc and vc.count("reason: .keyboard") >= vc.count("onChange(of: kbFollowSig)"))
scenes = src.get("MomentSimScenes.swift", "") + src.get("MomentSimCaretEnter.swift", "") + src.get("MomentSimKbAvoid.swift", "") + src.get("MomentSimKbSlashInsert.swift", "") + src.get("MomentSimSlashSeq.swift", "")
need("KBAVOID-7 sim-scene", '"kb-avoid"' in scenes and "func planKbAvoid()" in scenes and scenes.count("kbavoid ") >= 4)
need("KBAVOID-8 settle-refollow", "func settleRevealCaret(" in vc and vc.count("settleRevealCaret(") >= len(_kb_surfaces) and "guard ui.kbVisible else { return }" in vc)
need("KBAVOID-9 diag-decision", "EDIT caret reveal key=" in vc and "caretBottom=" in vc and "adjBottom=" in vc and "band=" in vc and "logOnce(" in vc and "EDIT caret scroll key=" not in vc)
need("KBAVOID-10 tail-scene", '"kb-avoid-tail"' in scenes and "func planKbAvoidTail()" in scenes and scenes.count("kbavoidtail ") >= 7)
# 290 系统整替改判：inset 单账双边、target
# 只向下扩、重试/exhausted/守卫拒绝整删。
need("KBAVOID-11 margin-single-account", "revealMarginTop" in vc and "revealMarginBottom" in vc and "editorRevealMargins" in vc and "contentInset.top +=" not in vc and "contentInset.bottom +=" not in vc and "caretRevealMargin" not in vc and "exhausted" not in vc)
need("KBAVOID-12 no-retry", "scheduleRevealRetry" not in vc and "followRetry" not in vc and "segmentFrames[bid]" in vc)
need("KBAVOID-13 user-scroll-gesture", "isDragging" in vc and "isDecelerating" in vc)
need("KBAVOID-14 settle-trigger", "func settleRevealCaret(" in vc and "reason: .keyboard" in vc)
need("KBAVOID-15 card-blank-scene", '"kb-card-blank"' in scenes and "func planKbCardBlank()" in scenes and scenes.count("kbcardblank ") >= 5 and "clampconsist" in scenes and "blank-stable" in scenes and "caretseg" in scenes)
need("KBAVOID-16..21 system-inset-single-source", "var kbPad" not in src.get("MomentEditorUI.swift","") and "restoreFollowOffsetIfReset" not in vc and "followTransient" not in src.get("MomentEditorUI.swift","") and "caretPlausible" not in vc and "anchorTop" not in vc and vc.count("src=editor-caret") >= 4)
print("KBAVOID FAIL: " + "; ".join(problems) if problems else "KBAVOID OK")
PYEOF
)
if [ "$KBAVOIDOUT" = "KBAVOID OK" ]; then
  ok "KBAVOID-1..21+kbpad-single-source+hotzone220 键盘触发路/现取矩形/delta钳域/手动守卫/面板签名/真点景/落定补推/L1决策行/尾行景/边距令牌/就绪重试/手势分类/钳位复检/卡片空白建行景/落点复检与基线单源/系统曲线同拍与锚定恢复防振荡"
else
  bad "KBAVOID 键盘避让机制漂移：$KBAVOIDOUT"
fi

echo "[CARETLAND] 光标落点双异常锁（线 P）：终点段首归一三面/endnorm决策行/回车不切分/方向键入预览段按向落点/景登记"
CARETLANDOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
problems = []
def need(name, cond):
    if not cond: problems.append(name)
span = src.get("MomentEditorRunSpan.swift", "")
coord = src.get("MomentEditorRunCoordinator.swift", "")
nav = src.get("MomentEditorModelNav.swift", "")
scene = src.get("MomentSimLineXC2.swift", "")
need("CARETLAND-1 endnorm-span", span.count("endAtSegStart") >= 6 and span.count("endnorm=") >= 3)
need("CARETLAND-2 endnorm-enter", "终点段首归一" in coord and "$0.range.location == endOff" in coord)
need("CARETLAND-3 arrow-preview-dir", "focusCaretEnd = up" in nav)
need("CARETLAND-4 scene", "func planEndAtSegStart()" in scene and "func planArrowPreview()" in scene and scene.count("endseg-") >= 9 and scene.count("arrow-") >= 4)
print("CARETLAND FAIL: " + "; ".join(problems) if problems else "CARETLAND OK")
PYEOF
)
if [ "$CARETLANDOUT" = "CARETLAND OK" ]; then
  ok "CARETLAND-1..4 终点段首归一/回车不切分/方向键入预览段按向落点/linex-c2 景登记"
else
  bad "CARETLAND 光标落点机制漂移：$CARETLANDOUT"
fi

echo "[EDITBAR] 半透明充能长条去除锁（线E 2026-12-15 用户裁定）：RunRow长条渲染/chargeInsets零残留、arm时刻武装复检+编辑中不arm双守卫、原子面/MD编辑面/选中描边保留、edit-bar五型景登记"
EDITBAROUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
row = src.get("MomentEditorRunRow.swift", "")
need("EDITBAR-1 bar-removed", ".fill(T.pressBg)" not in row and "chargeInsets" not in row and "editor.pressingId" not in row)
need("EDITBAR-2 arm-recheck", "disarmed-at-arm" in src.get("MomentDrag.swift","") and "if !row.enabled()" in src.get("MomentDrag.swift",""))
need("EDITBAR-3 arm-editing-guard", "press arm skip editing" in src.get("MomentEditorModelDragExport.swift","") and "guard editingBlockId != id" in src.get("MomentEditorModelDragExport.swift",""))
need("EDITBAR-4 faces-kept", "layoutFaceLayers" in src.get("MomentEditorRunDecor.swift","") and "InlineAtomFace" in src.get("MomentMdFace.swift","") and "selectedBlockId == block.id" in src.get("MomentEditorBlockRow.swift","") and ".brightness(editor.pressingId" in src.get("MomentEditorBlockRow.swift",""))
scenes = src.get("MomentSimScenes.swift","") + src.get("MomentSimAuditMd.swift","") + src.get("MomentSimCaretEnter.swift","") + src.get("MomentSimKbAvoid.swift","") + src.get("MomentSimKbSlashInsert.swift","") + src.get("MomentSimSlashSeq.swift","")
need("EDITBAR-5 sim-scene", '"edit-bar"' in scenes and "func planEditBar()" in scenes and all(k in scenes for k in ['"quote"', '"callout"', '"codeBlock"', '"formula"', '"mathBlock"']))
need("EDITBAR-6 negative-orphan-render", all_src.count(".fill(T.pressBg)") == 0)
print("EDITBAR FAIL: " + "; ".join(problems) if problems else "EDITBAR OK")
PYEOF
)
if [ "$EDITBAROUT" = "EDITBAR OK" ]; then
  ok "EDITBAR-1..6 长条去除/arm双守卫/既定面保留/五型景登记"
else
  bad "EDITBAR 长条去除机制漂移：$EDITBAROUT"
fi

echo "[CARETJUMP] 加粗后跳首行锁（线G 2026-12-15 真机日志08:39）：预览墨迹命中判据/字符字形命中/mark drift落焦回原段/didBegin意图优先不回落首段/景登记"
CARETJUMPOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
problems = []
def need(name, cond):
    if not cond: problems.append(name)
# 改判（线 X 项3/5 拆分）：判据随 beginMdEdit 族迁 MdEnter、整盒手势迁 MdPreviewView、字形命中迁 MdTextGroupView，锁面随迁、判据不变。
need("CARETJUMP-1 ink-verdict", "mdPreviewTapVerdict" in src.get("MomentEditorModelMdEnter.swift","") and "case edit, below, miss" in src.get("MomentEditorModelMdEnter.swift",""))
need("CARETJUMP-2 gesture-uses-verdict", "mdPreviewTapVerdict(" in src.get("MomentMdPreviewView.swift","") and "case .miss:" in src.get("MomentMdPreviewView.swift",""))
need("CARETJUMP-3 glyph-hit", "EDIT md char tap miss" in src.get("MomentMdTextGroupView.swift","") and "lineFragmentUsedRect" in src.get("MomentMdTextGroupView.swift",""))
need("CARETJUMP-4 drift-focus", "drift 弃写后落焦回原段" in src.get("MomentEditorHashtag.swift",""))
need("CARETJUMP-5 begin-intent-first", "会话归属认意图/既有编辑段优先" in src.get("MomentEditorRunCoordinator.swift",""))
scenes = src.get("MomentSimScenes.swift","") + src.get("MomentSimAuditMd.swift","") + src.get("MomentSimCaretJump.swift","")
need("CARETJUMP-6 sim-scene", '"caret-jump-head"' in scenes and "func planCaretJumpHead()" in scenes and scenes.count("caret-jump ") >= 6)
print("CARETJUMP FAIL: " + "; ".join(problems) if problems else "CARETJUMP OK")
PYEOF
)
if [ "$CARETJUMPOUT" = "CARETJUMP OK" ]; then
  ok "CARETJUMP-1..6 墨迹判据/字形命中/drift落焦/didBegin意图优先/景登记"
else
  bad "CARETJUMP 跳首行机制漂移：$CARETJUMPOUT"
fi

echo "[PANELBTN] 原子面板按钮溢出锁（线H 2026-12-15 真机Callout双钮半溢底缘）：三面板高度账分离/按钮钉底/正文框定高/翻转认所需高/玻璃裁剪/景登记/负对照共用账零残留"
PANELBTNOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
problems = []
def need(name, cond):
    if not cond: problems.append(name)
menus = src.get("MomentEditorMenus.swift","")
panels = src.get("MomentEditorViewPanels.swift","")
need("PANELBTN-1 height-accounts-split", "atomPanelH" in src.get("MomentEditorUI.swift","") and "linkPanelH" in src.get("MomentEditorUI.swift","") and "ui.atomPanelH = total" in panels and "ui.linkPanelH = total" in menus)
need("PANELBTN-2 buttons-pinned", "按钮行钉底" in panels and "按钮行钉底" in menus and panels.count("panelBtnFrameProbe") >= 1 and menus.count("panelBtnFrameProbe") >= 1)
need("PANELBTN-3 editor-fixed-height", ".frame(height: 96)" in panels and ".frame(minHeight: 72)" not in panels)
need("PANELBTN-4 flip-need-height", "let needH" in menus and "belowSpace < needH" in menus and "func atomEstimateH()" in menus)
need("PANELBTN-5 glass-clip", ".clipShape(Capsule())" in (src.get("MomentTokens.swift","") + src.get("MomentGlass.swift","")) and ".clipShape(shape)" in (src.get("MomentTokens.swift","") + src.get("MomentGlass.swift","")))
scenes = src.get("MomentSimScenes.swift","") + src.get("MomentSimAuditMd.swift","") + src.get("MomentSimCaretJump.swift","")
need("PANELBTN-6 sim-scene", '"atom-panel"' in scenes and "func planAtomPanel()" in scenes and scenes.count("atom-panel ") >= 1)  # 日志模板单行×十型（合流改判）
need("PANELBTN-7 negative-shared-account", "ui.slashPanelH = newH" not in panels and panels.count("slashPanelH") == 1)
print("PANELBTN FAIL: " + "; ".join(problems) if problems else "PANELBTN OK")
PYEOF
)
if [ "$PANELBTNOUT" = "PANELBTN OK" ]; then
  ok "PANELBTN-1..7 高度账分离/按钮钉底/正文框定高/翻转认所需高/玻璃裁剪/景登记"
else
  bad "PANELBTN 面板按钮溢出机制漂移：$PANELBTNOUT"
fi

echo "[CALLOUTPARITY] 提示原子样式统一锁（线I 2026-12-15 真机实报混排与单行不协调）：令牌单源派生紧凑档/chip玻璃底同源/行内圆角12/导出chip/景登记/负对照暗实底残留零"
CALLOUTPARITYOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
problems = []
def need(name, cond):
    if not cond: problems.append(name)
face = src.get("MomentMdFace.swift", "") + src.get("MomentMdFaceTokens.swift", "")  # 2026-12-29 SZ216拆分改判
need("CALLOUTPARITY-1 tokens", all(k in face for k in ["mdFaceCalloutChipInline", "mdFaceCalloutGlyphInline", "mdFaceCalloutTitleInline", "mdFaceCalloutChipBgUI", "mdFaceInlineFaceRadius", "mdFaceInlinePadH", "mdFaceInlinePadV"]))
need("CALLOUTPARITY-2 chip-glass", "T.mdFaceCalloutChipBgUI.setFill()" in face and "drawLinearGradient" in face and "withAlphaComponent(0.18)" in face and "withAlphaComponent(0.10)" in face)
need("CALLOUTPARITY-3 radius-pad", "T.mdFaceInlineFaceRadius" in face and "static let padH: CGFloat = T.mdFaceInlinePadH" in face and "static let padV: CGFloat = T.mdFaceInlinePadV" in face)
need("CALLOUTPARITY-4 block-same-source", "T.mdFaceCalloutChipBgUI" in src.get("MomentEditorRunLayout.swift","") and "T.mdFaceCalloutGlyph" in src.get("MomentEditorRunLayout.swift","") and "glassControl(radius: chip / 2)" in face and "face: .content" not in face)  # 2026-12-30 加回改判：callout chip 无分类参数
need("CALLOUTPARITY-5 export-chip", "mn-atom-chip" in src.get("MomentExportStyles.swift","") and "mn-atom-chip" in src.get("MomentExportInlines.swift","") and "--radius-md-inline-face" in src.get("MomentExportStyles.swift",""))
scenes = src.get("MomentSimScenes.swift","") + src.get("MomentSimAuditMd.swift","") + src.get("MomentSimCalloutParity.swift","")
need("CALLOUTPARITY-6 sim-scene", '"callout-parity"' in scenes and "func planCalloutParity()" in scenes and scenes.count("callout-parity ") >= 6)
need("CALLOUTPARITY-7 negative-dark-chip", "circle.fill()" in face and face.count("T.mdFaceBgUI.setFill()") == 1 and "glassControlTintUI" not in face.split("mdFaceCalloutChipBgUI")[1].split("}")[0])
need("CALLOUTPARITY-8 icon-center", "centerX: chipRect.midX" in face and "$0 - isz.width / 2" in face)
need("CALLOUTPARITY-9 pixel-gate", "icon-center-" in scenes and "chip-glass-" in scenes and "calloutPixels" in scenes)
print("CALLOUTPARITY FAIL: " + "; ".join(problems) if problems else "CALLOUTPARITY OK")
PYEOF
)
if [ "$CALLOUTPARITYOUT" = "CALLOUTPARITY OK" ]; then
  ok "CALLOUTPARITY-1..9 令牌单源/chip玻璃包裹/圆角内距/块面同源/导出chip/景登记/图标居中/像素门"
else
  bad "CALLOUTPARITY 提示原子样式统一机制漂移：$CALLOUTPARITYOUT"
fi

echo "[EMPTYNOTE] 新建空笔记退出不保存锁（用户2026-12-15）：指纹全字段+id归一/合成标题归一、仅新建漏斗武装、返回与宿主收口双点判丢弃、完成胶囊不判、已丢弃封死复活保存、硬删不进回收、meta标记+启动清理、景登记、build登记"
EMPTYNOTEOUT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
all_src = "\n".join(src.values())
build = "\n".join(open(p, encoding="utf-8").read() for p in glob.glob("build-app2.d/*.sh"))
problems = []
def need(name, cond):
    if not cond: problems.append(name)
en = src.get("MomentEmptyNote.swift", "")
need("EMPTYNOTE-1 fingerprint-fields", all(k in en for k in ['"title": title', '"pinned": pinned', '"doc": canonicalDoc(stripIds(doc))', '"bgColor"', '"bgImage"', '"layout"', '"avatar"']) and "removeValue(forKey: \"id\")" in en)
need("EMPTYNOTE-11 doc-canonical", "func canonicalDoc" in en and '(c["text"] as? String) == ""' in en and 'c["children"] == nil' in en)
need("EMPTYNOTE-2 synthetic-title", "syntheticTitle" in en and "func noteTitleCommit" in en and "noteTitleCommit(trimmed:" in src.get("MomentEditorHeader.swift", ""))
need("EMPTYNOTE-3 arm-only-create", all_src.count(".armEmptyNewNote()") == 1 and "armEmptyNewNote()" in src.get("MomentHomeListRows.swift", ""))
need("EMPTYNOTE-4 close-points", 'closeSession(via: "back")' in src.get("MomentEditorHeader.swift", "") and 'closeSession(via: "session-end")' in src.get("MomentEditorTransitionHost.swift", "") and src.get("MomentEditorHeader.swift", "").count("closeSession(") == 1)
need("EMPTYNOTE-5 no-resurrect", src.get("MomentEditorModelHistory.swift", "").count("emptyNewNote?.discarded") >= 3)
need("EMPTYNOTE-6 hard-delete", "removeSilently(item)" in en and "commitPendingDeletion(id: id)" in en and "softRemove" not in en)
need("EMPTYNOTE-7 marker-startup", "moment_empty_new_note_v1" in en and "runEmptyNewNoteStartupCleanup" in en and src.get("MomentLibraryLoad.swift", "").index("runEmptyNewNoteStartupCleanup()") < src.get("MomentLibraryLoad.swift", "").index("OrphanSweep.runAtLaunch("))
need("EMPTYNOTE-8 diag-decision", "EDIT empty-new discard" in en and "EDIT empty-new keep" in en and "EDIT empty-new startup" in en and '"EDIT empty-new discard"' in src.get("MomentDiagCoverage.swift", ""))
scenes = src.get("MomentSimScenes.swift", "") + src.get("MomentSimEmptyNote.swift", "")
need("EMPTYNOTE-9 sim-scene", '"empty-note"' in scenes and all(k in scenes for k in ["pristine-discard", "title-keep", "body-keep", "avatar-keep", "bg-keep", "edit-delete-discard", "tag-keep", "bgimg-keep", "undo-discard", "existing-keep"]) and scenes.count("empty-note ") >= 1)
# EMPTYNOTE-10 遍数锚（线W入册增四遍 251→255；合流 1.3.8 SZ216 拆 MomentHomeGridEmpty+线M MomentSimHomeGrid 入册 233→235；此前自验批入册 232→233）
need("EMPTYNOTE-10 build-register", build.count("MomentEmptyNote.swift") == build.count("MomentApp.swift") > 0 and build.count("MomentSimEmptyNote.swift") == build.count("MomentApp.swift") and '-primary-file "$HERE/MomentEmptyNote.swift"' in build and '-primary-file "$HERE/MomentSimEmptyNote.swift"' in build and '"$OUT/emptynote.o"' in build and '"$OUT/simemptynote.o"' in build)
need("EMPTYNOTE-12 startup-race", "startup deferred" in en and en.count("runEmptyNewNoteStartupCleanup()") >= 1)
need("EMPTYNOTE-11 negative-existing", "emptyNewNote" not in src.get("MomentLibraryPersist.swift", "") and en.count("func closeSession") == 1)
print("EMPTYNOTE FAIL: " + "; ".join(problems) if problems else "EMPTYNOTE OK")
PYEOF
)
if [ "$EMPTYNOTEOUT" = "EMPTYNOTE OK" ]; then
  ok "EMPTYNOTE-1..12 指纹/武装单点/收口双点/防复活/硬删/标记启动清理/景/build登记"
else
  bad "EMPTYNOTE 新建空笔记丢弃机制漂移：$EMPTYNOTEOUT"
fi

echo "[SELFVERIFY] 自验批锁（2026-12-17）：深色/头像/导出失败/横屏形态四景登记+build遍数+编辑页形态单点+搜索胶囊间距令牌"
SELFVERIFYOUT=$(python3 - <<'PYEOF'
import glob
src = {}
for f in glob.glob("*.swift"):
    src[f] = open(f, encoding="utf-8", errors="ignore").read()
build = ""
for f in sorted(glob.glob("build-app2.d/*.sh")):
    build += open(f, encoding="utf-8", errors="ignore").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
scenes = src.get("MomentSimScenes.swift", "")
sv = src.get("MomentSimSelfVerify.swift", "") + src.get("MomentSimBridgeScenes.swift", "")  # SZ216 拆分合读面（桥景入口迁 BridgeScenes 册）
need("SELFVERIFY-1 scenes", all(k in scenes for k in ['"selfverify-dark"', '"selfverify-avatar"', '"selfverify-export-fail"', '"selfverify-editor-landscape"']) and all(k in sv for k in ["openSelfVerifyDarkScene", "openSelfVerifyAvatarScene", "openSelfVerifyExportFailScene", "openSelfVerifyEditorLandscapeScene"]))
need("BRIDGESIM-1 scenes", all(k in scenes for k in ['"bridge-export-probe"', '"bridge-uitest-md-dual-state"', '"bridge-uitest-md-dual-state-cycles"', '"bridge-uitest-hashtag-pill"', '"bridge-uitest-enter-split"', '"bridge-scenario-selection-crossline"']) and all(k in sv for k in ["openBridgeExportProbeScene", "openBridgeUITestScene", "openBridgeScenarioScene", "UITestDriver.shared.begin", "BridgeExportProbe.run", "BridgeScenarioTools.run"]))
need("BRIDGESIM-2 sim-build-flag", "-D MOMENT_BRIDGE_TESTS" in open("../../../../scripts/revyl-sim-build.sh", encoding="utf-8").read())
need("SELFVERIFY-2 build-register", build.count("MomentSimSelfVerify.swift") == build.count("MomentApp.swift") > 0 and '-primary-file "$HERE/MomentSimSelfVerify.swift"' in build and '"$OUT/simselfverify.o"' in build and build.count("MomentSimBridgeScenes.swift") == build.count("MomentApp.swift") and '-primary-file "$HERE/MomentSimBridgeScenes.swift"' in build and '"$OUT/simbridgescenes.o"' in build)
# SELFVERIFY-3 改判（方案A 2026-12-26）：编辑页判定与首页同单点 homeForm != .inline，duoRail 独判退役
need("SELFVERIFY-3 editor-form-singlepoint", "duo.homeForm != .inline" in src.get("MomentEditorHeader.swift", "") and "duo.homeForm == .duoRail" not in src.get("MomentEditorHeader.swift", "") and "if duo.hasRail" not in src.get("MomentEditorHeader.swift", ""))
need("SELFVERIFY-4 search-gap-token", "duo.kbCapsuleGap" in src.get("MomentHomeHeader.swift", ""))
need("SELFVERIFY-5 export-rollback-asserts", all(k in sv for k in ["fallback-valid", "file-rollback", "lib-rollback", "inject-cleared", "success-control"]))
need("SELFVERIFY-6 avatar-realpress", "anchor-target" in sv and "picker-presented" in sv and "avatar press attach" in sv)
need("SELFVERIFY-7 memo-bg-chain-exempt", 'accessibilityIdentifier = "memo-background"' in src.get("MomentMemoBackground.swift", "") and '"memo-background"' in src.get("MomentStatusBarRoot.swift", ""))
need("SELFVERIFY-8 grid-empty-reveal", "ScrollViewReader" in src.get("MomentHomeGridView.swift", "") and 'scrollTo("gridEmpty"' in src.get("MomentHomeGridView.swift", "") and "HOME grid empty reveal" in src.get("MomentDiagCoverage.swift", ""))
wf = open("../../../../.github/workflows/ios-simulator.yml", encoding="utf-8", errors="ignore").read()
need("SELFVERIFY-9 ipad-icon-prodcar", "sim-ipad-springboard-prodcar.png" in wf and "ipad_icon_scan.py" in wf and "prodcar idiom-pad zero confirmed" in wf and "--target-device iphone" in build)
print("SELFVERIFY FAIL: " + "; ".join(problems) if problems else "SELFVERIFY OK")
PYEOF
)
if [ "$SELFVERIFYOUT" = "SELFVERIFY OK" ]; then
  ok "SELFVERIFY-1..9 四景/build登记/形态单点/间距令牌/回滚断言/真长按靶/备忘背景清链豁免/网格空态揭示/iPad图标生产car回落"
else
  bad "SELFVERIFY 自验批机制漂移：$SELFVERIFYOUT"
fi

echo "[SLIM] 包体瘦身锁（2026-12-15 用户裁定全套）：-Osize 双链同档/dead_strip 双链/strip-all 入包+未剥侧档/check 与 parity 剥前跑/mathjax deflate/负对照 -Onone 与明文 js 入包零残留"
SLIMOUT=$(python3 - <<'PYEOF'
import glob
build = open("build-app2.sh", encoding="utf-8").read()
tail = open("build-app2.d/10-tail.sh", encoding="utf-8").read()
sim = open("../../../../scripts/revyl-sim-build.sh", encoding="utf-8").read()
engine = open("MomentMathEngine.swift", encoding="utf-8").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("SLIM-1 osize-prod", "-parse-as-library -Osize" in build and "-parse-as-library -Onone" not in build)
need("SLIM-2 osize-sim", "-Osize -Xlinker -dead_strip" in sim)
need("SLIM-3 dead-strip", tail.count("-Wl,-dead_strip") == 2)
# 316 判别改判：appex 对齐探针不 strip，strip-all 只剩主 App 一处（图库出现后恢复再改判）
need("SLIM-4 strip-side-archive", tail.count("--strip-all") == 1 and "Moment.unstripped" in tail and "Moment.symbols.txt" in tail)
need("SLIM-5 checks-before-strip", tail.index("check-macho.py") < tail.index("--strip-all") and tail.index("check_ffi_checksum_parity") < tail.index("--strip-all"))
need("SLIM-6 mathjax-deflate", "mathjax-svg.js.deflate" in tail and "mathjax-svg.js.deflate" in sim and "decompressed(using: .zlib)" in engine)
need("SLIM-7 negative-plaintext", 'cp "$MJXSRC/mathjax-svg.js"' not in tail and 'test -s "$APP/mathjax/mathjax-svg.js"' not in sim)
# Assets.car 合并形态（2026-12-15 用户裁定合并+iphone-only）：关 fallback +
# xcode26 + 文档序 xcassets 在前 + iphone-only，负对照 ipad/fallback 回潮；
# patched accord 真源入仓（patch+构建脚本），legacy 母版生成脚本在位。
_carargs = tail[tail.index("--enable-icon-stack-fallback-generation NO"):] if "--enable-icon-stack-fallback-generation NO" in tail else ""
need("SLIM-8 car-merged-args", "--xcode-version 26" in tail and '"$CARWORK/Assets.xcassets" "$CARWORK/AppIcon.icon"' in _carargs)
need("SLIM-9 car-iphone-only", "--target-device iphone \\" in tail and "--target-device ipad" not in tail)
import os
need("SLIM-10 accord-patch-in-repo", os.path.isfile("../tools/accord/accord-merged-icon.patch") and os.path.isfile("../tools/accord/build_accord.sh") and os.path.isfile("icon-src/gen_legacy_icon.py"))
print("SLIM FAIL: " + "; ".join(problems) if problems else "SLIM OK")
PYEOF
)
if [ "$SLIMOUT" = "SLIM OK" ]; then
  ok "SLIM-1..10 -Osize双链/dead_strip/strip+侧档/剥前双门/mathjax deflate/负对照/car合并形态+iphone-only/patched accord入仓"
else
  bad "SLIM 包体瘦身机制漂移：$SLIMOUT"
fi

# WRAPTAP 跨行样式面点按劫持锁（2026-12-15 真机 18:13 hashtag 跨行点续打仍开面板）：
# 命中逐分片 contains、负对照 union 包围矩形回潮、wrap-tap-real 真触摸景登记；
# 景几何自校准（run49525139824 393 宽 frags=1/plain x=436 越界）：探针 cap 派生
# fill、plain 认续打字形实帧、几何自检记行，负对照固定 fill 与面端盲偏移回潮。
# 宿主自建（audit49532294758 wt9 tv=nil/bold ok）：hashtag 段失焦 rich→preview
# 无编辑宿主，景置 editing 建游程宿主+stepWait 物化等待，plain 序门认 caret 落
# 续打区间保编辑态，负对照失焦量测/辞焦清会话回潮。
WRAPOUT=$(python3 - <<'PYEOF'
import glob
all_src = "\n".join(open(f, encoding="utf-8").read() for f in sorted(glob.glob("Moment*.swift")))
tv = open("MomentEditorTextView.swift", encoding="utf-8").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("WRAPTAP-1 fragment-hit", "let frags = selectionRects(for: tr)" in tv and "frags.first(where:" in tv)
need("WRAPTAP-2 negative-union", ".reduce(CGRect.null)" not in tv)
need("WRAPTAP-3 scene", "func planWrapTapReal()" in all_src and '"wrap-tap-real"' in all_src)
need("WRAPTAP-4 probe-cap-fill", "wraptap probe cap=" in all_src and "count: cap - 3" in all_src and "count: cap - 2" in all_src)
need("WRAPTAP-5 plain-glyph-frame", "let plainRange = NSRange(" in all_src and "let pf = frags(plainRange)" in all_src)
need("WRAPTAP-6 geometry-selfcheck", "wraptap geometry " in all_src and "union.contains(CGPoint(" in all_src)
need("WRAPTAP-7 negative-fixed-fill", 'repeating: "哦", count: 19' not in all_src)
need("WRAPTAP-8 negative-blind-offset", "maxX + 51" not in all_src)
cj = open("MomentSimCaretJump.swift", encoding="utf-8").read()
wt = cj[cj.index("func planWrapTapReal()"):]
need("WRAPTAP-9 editing-host-wait", 'self.ed.editingBlockId = "wt9"' in wt and wt.count("stepWait(8") >= 2 and "wraptap host " in wt and "host-timeout" in wt)
need("WRAPTAP-10 plain-caret-gate", "plainCaretRanges[bid]" in wt and "tv.selectedRange.location" in wt and "> pr.location" in wt and "pendingPlain" in wt and wt.count("resignFirstResponder") == 2)
print("WRAPTAP FAIL: " + "; ".join(problems) if problems else "WRAPTAP OK")
PYEOF
)
if [ "$WRAPOUT" = "WRAPTAP OK" ]; then
  ok "WRAPTAP-1..10 跨行面逐分片命中/union负对照/wrap-tap-real景/探针cap派生fill/plain字形实帧/几何自检/固定fill与盲偏移负对照/editing建宿主+stepWait/plain caret序门"
else
  bad "WRAPTAP 跨行点按机制漂移：$WRAPOUT"
fi

echo "[PERMREFRESH] 权限授权后同拍刷新锁（2026-12-15 用户实报：推送授权后页内不显已授权、退页重进才显；根因 refreshOne(.notifications) 空操作、异步读只挂 refreshAll，授权回调重读落空）"
PERMOUT=$(python3 - <<'PYEOF'
src = open("MomentPermissions.swift", encoding="utf-8").read()
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("PR-1 notify-async-in-refreshOne", src.count("getNotificationSettings") == 1 and "log: logResult" in src)
need("PR-2 finish-logResult", "refreshOne(kind, logResult: true)" in src)
need("PR-3 no-noop-branch", "异步读面，走 refreshAll" not in src)
need("PR-4 refreshAll-loop", "where item.probe.autoRefresh" in src and "self != .localNetwork" in src)
# 拓展排查账：其余请求项回调均经 finishRequest 同步真读或委托/探针收口，无第二异步空读面
need("PR-5 all-request-finish", src.count("finishRequest(kind)") >= 8 and "locationManagerDidChangeAuthorization" in src and "finishLan" in src)
print("PERMREFRESH FAIL: " + "; ".join(problems) if problems else "PERMREFRESH OK")
PYEOF
)
if [ "$PERMOUT" = "PERMREFRESH OK" ]; then
  ok "PERMREFRESH-1..5 推送异步读入refreshOne单点/授权回调同拍刷新/空操作退役/全项回调收口账"
else
  bad "PERMREFRESH 权限刷新机制漂移：$PERMOUT"
fi

echo "[BGPOP] 输入态弹窗挤压锁（2026-12-15 用户真机图：输入态点背景色键盘不收、色圆8列重叠、底表异常高大片空白；根因无文本面不收键盘+viewH/safeBottom键盘污染误判横屏）"
BGPOPOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
hdr = src.get("MomentEditorHeader.swift", "") + src.get("MomentEditorHeaderActions.swift", "")
cap = src.get("MomentEditorHeaderCapsule.swift", "")
pan = src.get("MomentEditorViewPanels.swift", "") + src.get("MomentExportPanel.swift", "")
view = src.get("MomentEditorView.swift", "") + src.get("MomentEditorUI.swift", "")  # SZ216 合读面
need("BGPOP-1 dismiss-single-point", hdr.count("func dismissKeyboardForSurface") == 1 and "EDIT kb dismiss surface=" in hdr and 'revokePendingFocusRequest(\n            via: "surface-' in hdr)
need("BGPOP-2 surface-matrix", all(f'reason: "{r}"' in cap for r in ["menu","bgSheet","export","attach","avatar","avatarPicker","share"]) and "SurfaceKbDismiss(" in view)
need("BGPOP-3 text-adjunct-keep", "dismissKeyboardForSurface" not in src.get("MomentEditorMenus.swift","") and "dismissKeyboardForSurface" not in pan)
need("BGPOP-4 columns-width-gate", "bgColumns(fullViewH:" in pan and ">= 436" in pan and "ui.viewH < 500 ? 8 : 4" not in pan)
need("BGPOP-5 device-safe-bottom", "20 + ui.deviceSafeBottom" in pan and "20 + ui.safeBottom" not in pan and view.count("ui.deviceSafeBottom =") == 2)
need("BGPOP-6 full-height-caps", "var fullViewH" in view and pan.count("menuPanelTopPad - 8") == 2 and "ui.fullViewH - 28" in pan)
need("BGPOP-7 sim-scene", '"bg-popup-kb"' in all_src and "func planBgPopupKb()" in all_src and all_src.count("bgpop ") >= 6)
need("BGPOP-8 negative-no-exit-card", "exitCardEdit" not in hdr.split("func dismissKeyboardForSurface")[1].split("func finishEditingSession")[0])
print("BGPOP FAIL: " + "; ".join(problems) if problems else "BGPOP OK")
PYEOF
)
if [ "$BGPOPOUT" = "BGPOP OK" ]; then
  ok "BGPOP-1..8 收键盘单点/无文本面矩阵/文本adjunct保留/列数宽门/设备底距/满高限高/景登记/不退卡编辑负对照"
else
  bad "BGPOP 输入态弹窗机制漂移：$BGPOPOUT"
fi
echo "[SLASHBRW] 浏览斜杠快照刷新锁（线X项1：同块只更新锚不刷快照致执行落旧位；快照单点刷新+锚X移出纵向条件+applySlash活选区兜底+撤销/重做整关）"
SLASHBRWOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
nav = src.get("MomentEditorModelNav.swift", "")
det = src.get("MomentEditorModelSlashDetect.swift", "")
sla = src.get("MomentEditorModelSlash.swift", "")
his = src.get("MomentEditorModelHistory.swift", "")
# 浏览分支段：refresh 在 return 前、锚 X 写在纵向位移条件前（顺序断言）
brw = det[det.index("if slashBrowse {"):]
brw = brw[:brw.index('invalidateSlashSession(\n                reason: "browseMovedBlock")')]
need("SLASHBRW-1 refresh-before-return", "refreshBrowseSnapshot(" in brw and brw.index("refreshBrowseSnapshot(") < brw.index("return"))
need("SLASHBRW-2 anchorx-outside-ycond", "notePanelAnchorX(blockId:" in brw and brw.index("notePanelAnchorX(blockId:") < brw.index("abs(caretLineTop"))
need("SLASHBRW-3 refresh-single-point", nav.count("func refreshBrowseSnapshot(") == 1 and nav.count("func applyBrowseSnapshot(") == 1 and "EDIT slash browse refresh" in nav)
need("SLASHBRW-4 apply-live-fetch", sla.index("browseLiveRefreshOrClose()") < sla.index("executeSlash(act, target: target") and "liveTextSelection()" in nav and 'reason: "browseLiveMismatch"' in nav)
undo_seg = his[his.index("func undo()"):]
undo_seg = undo_seg[:undo_seg.index("func redo()")]
redo_seg = his[his.index("func redo()"):]
redo_seg = redo_seg[:redo_seg.index("var wordCount")]
need("SLASHBRW-5 undo-redo-close", 'invalidateSlashSession(reason: "undo")' in undo_seg and 'invalidateSlashSession(reason: "redo")' in redo_seg)
need("SLASHBRW-6 scene", "func planLineXA()" in all_src and '"linex-a"' in src.get("MomentSimScenes.swift", "") and 'case "linex-a": planLineXA()' in src.get("MomentSimAuditMd.swift", ""))
print("SLASHBRW FAIL: " + "; ".join(problems) if problems else "SLASHBRW OK")
PYEOF
)
if [ "$SLASHBRWOUT" = "SLASHBRW OK" ]; then
  ok "SLASHBRW-1..6 浏览分支刷新在return前/锚X移出纵向条件/快照单点+trace/applySlash活选区兜底/撤销重做整关/linex-a景登记"
else
  bad "SLASHBRW 浏览快照机制漂移：$SLASHBRWOUT"
fi

echo "[MIXMAP] 物化结构化映射锁（线X项2：emitAtom单值右吸附致组内选区塌零长；正文首感知点映射+区间扩张保整原子+五面改调+Web同病双修）"
MIXMAPOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
problems = []
def need(name, cond):
    if not cond: problems.append(name)
mm = src.get("MomentEditorModelMixMap.swift", "")
hand = src.get("MomentEditorModelMdHandoff.swift", "")
need("MIXMAP-1 structured-map", "struct MixMap" in mm and "var groups: [Group]" in mm and "func mapMixRange(" in mm)
need("MIXMAP-2 body-head-point", "cx <= g.bodyStart" in mm and "g.newPos + 1" in mm)
need("MIXMAP-3 emit-bodyStart", "bodyStart: Int" in hand and hand.count("bodyStart:") == hand.count("func emitAtom(") + hand.count("bodyStart: bodyStart") + hand.count("bodyStart: calloutBody") + hand.count("bodyStart: l[f.fs].old") + hand.count("bodyStart: (group.first?.old") + hand.count("bodyStart: old + lead + 1") and "MixMap.Group(" in hand and hand.count("emitAtom(") == hand.count("func emitAtom(") + hand.count("emitAtom(group,") + hand.count("emitAtom(l,") + len([ln for ln in hand.splitlines() if ln.strip() == "emitAtom("]))
need("MIXMAP-4 five-surfaces", src.get("MomentEditorModelSlashDetect.swift", "").count("mapMixRange(") == 2 and src.get("MomentEditorModelSlash.swift", "").count("mapMixRange(") == 1 and src.get("MomentAtomKind.swift", "").count("mapMixRange(") == 1 and hand.count("mapMixRange(") == 1)
all_prod = "".join(src.get(f, "") for f in ["MomentEditorModelSlashDetect.swift", "MomentEditorModelSlash.swift", "MomentAtomKind.swift", "MomentEditorModelMdHandoff.swift"])
need("MIXMAP-5 negative-paired-residue", "mapMixOffset(map, s + l)" not in all_prod and "mapMixOffset(map, ls + ll)" not in all_prod and "map[max(0, min(x, map.count" not in all_prod)
need("MIXMAP-6 diag", "groups=" in hand and "EDIT mix range expand" in mm and "expand=" in mm)
need("MIXMAP-7 promote-body-head", "skeletonBodyStart(" in src.get("MomentAtomKind.swift", "") and "tokAt == 0" not in src.get("MomentAtomKind.swift", ""))
ops = open("../../web/src/editor/ops.rs", encoding="utf-8").read()
need("MIXMAP-8 web-body-head", "$body_start_rel:expr" in ops and ops.count("map_group!(") == ops.count("macro_rules! map_group") + ops.count("map_group!(u16len") + 1)
need("MIXMAP-9 web-opaque-side", "tok_pos == old_off + plen" in ops and "fn mix_tok_body_head_linex()" in ops)
wf = open("../../../../.github/workflows/ios-simulator.yml", encoding="utf-8").read()
need("MIXMAP-10 workflow-scene", "linex-a" in wf and "LINEX-A PASS" in wf and "linex-a .* FAIL" in wf)
print("MIXMAP FAIL: " + "; ".join(problems) if problems else "MIXMAP OK")
PYEOF
)
if [ "$MIXMAPOUT" = "MIXMAP OK" ]; then
  ok "MIXMAP-1..10 结构化映射/正文首点映射/emitAtom四发射bodyStart/五面区间改调/成对点映射负对照/Diag groups+扩张/promote正文首/Web map_group+opaque同侧/景门"
else
  bad "MIXMAP 物化映射机制漂移：$MIXMAPOUT"
fi
echo "[PANELFOCUS] 面板焦点恢复单点锁（线X 项4：开启记 prePanelCaret 快照、关闭统一 closePanel 写意图，保存落点/取消快照；三 commit 与取消点普查经单点，miss/noatom/drift 经单点恢复，草稿框 FocusState 夺焦，linkFieldFocused 提交/取消复位）"
PFOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
prod = {f: s for f, s in src.items() if "BridgeUITest" not in f and "Sim" not in f}
problems = []
def need(name, cond):
    if not cond: problems.append(name)
pf = src.get("MomentEditorPanelFocus.swift", "")
need("PANELFOCUS-1 snapshot-capture", "struct PanelCaretSnapshot" in pf and "func capturePanelCaret" in pf and "EDIT panel caret capture" in pf and "src=panel" in pf)
need("PANELFOCUS-2 close-single-point", pf.count("func closePanel") == 1 and "EDIT panel close restore=" in pf and "case landing" in pf and "case snapshot" in pf)
opens = all_src.count("capturePanelCaret(blockId:") - all_src.count("func capturePanelCaret(blockId:")
_open_forms = ["capturePanelCaret(blockId: face.block.id,",
               "capturePanelCaret(blockId: block.id,",
               "capturePanelCaret(blockId: b.id,"]
need("PANELFOCUS-3 open-points",
     opens == sum(all_src.count(x) for x in _open_forms)
     and all(x in all_src for x in _open_forms))
need("PANELFOCUS-4 commit-routes", all_src.count('via: "atom-save"') == 1 and all_src.count('via: "mark-save"') == 1 and all_src.count('via: "link-save"') == 1)
need("PANELFOCUS-5 miss-routes", all(v in all_src for v in ['via: "atom-miss"', 'via: "atom-noatom"', 'via: "mark-miss"', 'via: "mark-drift"', 'via: "link-miss"']))
need("PANELFOCUS-6 cancel-census", all(v in all_src for v in ['via: "atom-cancel"', 'via: "link-cancel"', 'via: "link-esc"']))
# 生产面取消写点普查：atomEdit=nil / linkFormBlockId=nil 只许在 closePanel 单点内
bad_writes = []
for f, s in prod.items():
    if f == "MomentEditorPanelFocus.swift": continue
    if "atomEdit = nil" in s: bad_writes.append(f + ":atomEdit")
    if "linkFormBlockId = nil" in s: bad_writes.append(f + ":linkForm")
need("PANELFOCUS-7 no-direct-cancel-writes", not bad_writes)
need("PANELFOCUS-8 draft-focusstate", "@Published var atomDraftFocused" in all_src and "ui.atomDraftFocused = true" in all_src and "get: { ui.atomDraftFocused }" in all_src)
need("PANELFOCUS-9 linkfocus-reset", all_src.count("linkFieldFocused = false") >= 3)
need("PANELFOCUS-10 link-presentRun", 'reason: "link-apply"' in all_src)
need("PANELFOCUS-11 sim-scene", '"linex-c1"' in all_src and "func planLineXC1()" in all_src and all_src.count("linexc1 ") >= 8)
print("PANELFOCUS FAIL: " + "; ".join(problems) if problems else "PANELFOCUS OK")
PYEOF
)
if [ "$PFOUT" = "PANELFOCUS OK" ]; then
  ok "PANELFOCUS-1..11 快照捕获/关闭单点/四开启点/三commit经单点/miss恢复/取消普查/无直写取消/草稿夺焦/link焦点复位/link presentRun/景登记"
else
  bad "PANELFOCUS 面板焦点机制漂移：$PFOUT"
fi

echo "[ATTRGEN] 属性代次布局签名锁（线X 项7：storage delegate 在字体/段落样式直写时 bump attrGen、颜色不 bump；handleLayout 与双 sizeThatFits 共用 RunLayoutSig 单点含 attrGen+epoch；RunLayout 体量拆分）"
AGOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
sig = src.get("MomentEditorRunSig.swift", "")
need("ATTRGEN-1 sig-single-point", sig.count("static func make(") == 1 and "a\\(attrGen)" in sig and "e\\(epoch)" in sig)
need("ATTRGEN-2 layout-uses-sig", "RunLayoutSig.make(" in src.get("MomentEditorRunLayout.swift", "") and "attrGen: attrGen" in src.get("MomentEditorRunLayout.swift", ""))
need("ATTRGEN-3 sizefits-uses-sig", src.get("MomentEditorRunView.swift", "").count("RunLayoutSig.make(") == 1 and src.get("MomentEditorText.swift", "").count("RunLayoutSig.make(") == 1)
need("ATTRGEN-4 delegate-both", sig.count("NSTextStorageDelegate {") == 2 and sig.count("didProcessEditing") == 2)
need("ATTRGEN-5 bump-gate", ".editedAttributes" in sig and "layoutAttrsChanged" in sig and "attrShadow" in sig and "attrs[.font]" in sig and "attrs[.paragraphStyle]" in sig and ".foregroundColor" not in sig)
need("ATTRGEN-6 delegate-installed", all_src.count("textStorage.delegate =") == 2)
need("ATTRGEN-7 measure-counter", "layoutMeasureCount" in all_src and "layoutMeasureCount &+= 1" in src.get("MomentEditorRunLayout.swift", ""))
need("ATTRGEN-8 runlayout-split", "func refreshDecorContext" in sig and "func refreshDecorContext" not in src.get("MomentEditorRunLayout.swift", ""))
need("ATTRGEN-9 sim-negative", "attrgen-color-neg" in all_src and "addAttribute(\n                .foregroundColor" in all_src)
print("ATTRGEN FAIL: " + "; ".join(problems) if problems else "ATTRGEN OK")
PYEOF
)
if [ "$AGOUT" = "ATTRGEN OK" ]; then
  ok "ATTRGEN-1..9 sig单点含attrGen+epoch/布局与双sizeThatFits共用/双delegate装配/字体段落门颜色负对照/量测计数/拆文件/景负对照"
else
  bad "ATTRGEN 属性代次机制漂移：$AGOUT"
fi
echo "[SPANPASTE] 跨段粘贴/撤销选区锁（线X C2 项6：粘贴三面 selLocal 钳制尾段残留、撤销选区单段钳制丢跨段尾两病根治——结构化走 replaceRunSpanRuns 单点、成卡/图片先收敛接合点全程恰一步历史、UndoSel 跨段形双端捕获与恢复、Web 图片粘贴先删选区）"
SPANOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
rp = src.get("MomentEditorRunPaste.swift", "")
rs = src.get("MomentEditorRunSpan.swift", "")
undo = src.get("MomentUndo.swift", "")
hist = src.get("MomentEditorModelHistory.swift", "")
cards = src.get("MomentEditorModelCards.swift", "")
blocks = src.get("MomentEditorModelBlocks.swift", "")
model = src.get("MomentEditorModel.swift", "")
# 三粘贴面跨段先判（segmentIndices count>1 恰三处：图片/文本/结构化）
need("SPANPASTE-1 three-span-guards", rp.count("count > 1") == rp.count("intersecting: tv.selectedRange).count > 1") + rp.count("intersecting: range).count > 1") and rp.count("segmentIndices(") >= rp.count("count > 1"))
# 结构化单点与收敛/投递三件在 RunSpan，粘贴面只调用不自算
need("SPANPASTE-2 span-single-points", "func replaceRunSpanRuns(" in rs and "func collapseSpanToJunction(" in rs and "func applySpanSelection(" in rs and "replaceRunSpanRuns(" in rp and "collapseSpanToJunction(" in rp)
need("SPANPASTE-3 span-reuse", "removeSegments(" in rs and "focusJunction(" in rs and "applyPastedInlinesSplice(" in rs and "func applyPastedInlinesSplice(" in rp)
# selLocal 钳制只剩单段支两处、跨段支零残留（跨段判定后至函数单段支前无 selLocal）
need("SPANPASTE-4 sellocal-single-only", rp.count("seg.range.length - caret.local") == 2 and rs.count("seg.range.length - caret.local") == 1 and "collapseSpanToJunction(" in rs.split("func handlePasteBlocks")[1][:900] if "func handlePasteBlocks" in rs else False)
seg = rp[rp.index("func handlePaste(text:"):rp.index("func copyRuns(")]
need("SPANPASTE-4b card-branch-no-sellocal", "selLocal" not in seg.split("guard let caret")[0])
seg2 = rp[rp.index("func handlePasteInlines("):]
need("SPANPASTE-4c inlines-branch-no-sellocal", "selLocal" not in seg2.split("guard let caret")[0])
# 恰一步历史：成卡判定单点 + recordHistory 抑制 + 图片 prepare 钩
need("SPANPASTE-5 one-history", "func pasteCardTarget(" in cards and "recordHistory: Bool = true" in cards and "recordHistory: false" in rp and "prepare: (() -> Void)? = nil" in blocks and "prepare: { [weak self] in" in rp)
# UndoSel 跨段形 + 双端捕获/恢复/派生接线
need("SPANPASTE-6 undosel-span", "var endBlockId: String" in undo and "var endLocation: Int" in undo and "var isCrossSegment: Bool" in undo and "endBlockId = blockId" in undo)
need("SPANPASTE-7 capture-restore", "rc.runMap.locate(\n                       r.location + r.length)" in hist and "sel.isCrossSegment" in hist and "pendingSpanRestore" in hist and "applyPendingSpanRestore()" in hist and "var pendingSpanRestore: UndoSel?" in model)
need("SPANPASTE-8 derive-span", "static func deriveSpanSels(" in hist and "deriveSpanSels(" in model and "spanSel ?? currentSel()" in hist)
# Web 图片跨段先删选区（sendReplaceSpan paste-image 在 placeNativeAt 收拢之前）
js = open("../../web/src/editor/js/canvas.js", encoding="utf-8").read()
need("SPANPASTE-9 web-image-span", "sendReplaceSpan(nspan, '', 'paste-image')" in js and js.index("paste-image") < js.index("placeNativeAt(nspan.ord[0])") and "function pasteImageItems(" in js)
# 景登记：场景名 + 景文件入构建清单 + workflow 判定
wf = open("../../../../.github/workflows/ios-simulator.yml", encoding="utf-8").read()
build = open("build-app2.d/01-core.sh", encoding="utf-8").read()
need("SPANPASTE-10 scene", '"linex-c2": openLineXC2Scene()' in src.get("MomentSimScenes.swift", "") and "MomentSimLineXC2.swift" in build and "LINEX-C2 PASS" in wf and "func planStructured()" in src.get("MomentSimLineXC2.swift", ""))
# 成员解析按 id 不按实例（快照换实例后 === 锚失配→旧文本重建，景实证）
lay = src.get("MomentEditorRunLayout.swift", "")
res = lay[lay.index("func resolveMembersFromModel("):lay.index("func captureAnchorRun(")]
need("SPANPASTE-11 resolve-by-id", "$0.id == b.id" in res and "=== b" not in res and "=== anchor" not in res and "instancesChanged" in res)
# 跨段恢复投递序：未持焦不消费（defer），两投递单点收尾消费
need("SPANPASTE-12 span-deliver-order", "span-restore defer" in hist and "applyPendingSpanRestore()" in src.get("MomentEditorModelNav.swift", ""))
# textUnit 文本单元判据含列表项（isText 不含 list-item，撤销恢复恒 fallback @0）
need("SPANPASTE-13 textunit-listitem", 'b.isText || b.type == "list-item"' in hist)
print("SPANPASTE FAIL: " + "; ".join(problems) if problems else "SPANPASTE OK")
PYEOF
)
if [ "$SPANOUT" = "SPANPASTE OK" ]; then
  ok "SPANPASTE-1..13 三面跨段先判/结构化单点与收敛投递/复用 removeSegments·focusJunction/selLocal 钳制仅单段支/恰一步历史/UndoSel 跨段形/双端捕获恢复/跨段派生/Web 图片先删选区/景登记/成员解析按id/跨段恢复投递序/textUnit含列表项"
else
  bad "SPANPASTE 跨段粘贴撤销机制漂移：$SPANOUT"
fi
echo "[266] 标量↔簇折算单点锁（SCALAR，宿主真跑归 TREE）（线 X 项3：core 标量口径与 iOS 簇口径分叉，ZWJ/星平面前缀下跨度与落点整体错位；折算单点 ScalarGrapheme 整替三消费面直用）"
SCALARD=$(mktemp -d)
if [ -f tests/scalar_grapheme_main.swift ]; then
  cp tests/scalar_grapheme_main.swift "$SCALARD/main.swift"
  SWIFTC_SCALAR=""
  for c in "$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "/opt/tc/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc" \
           "$(command -v swiftc 2>/dev/null)"; do
    if [ -n "$c" ] && [ -x "$c" ]; then SWIFTC_SCALAR="$c"; break; fi
  done
  SCALAR_RUN=""
  if [ -n "$SWIFTC_SCALAR" ] \
     && "$SWIFTC_SCALAR" -O -o "$SCALARD/scalar_test" \
          MomentScalarGrapheme.swift "$SCALARD/main.swift" 2>"$SCALARD/err.log"; then
    SCALAR_RUN=$("$SCALARD/scalar_test" 2>/dev/null)
  fi
  case "$SCALAR_RUN" in *SCALARGRAPHEME_PASS*) SCALAR_RUN_OK=1;; *) SCALAR_RUN_OK=0;; esac
  if [ "$SCALAR_RUN_OK" = 1 ]; then
    ok "SCALAR-1 折算纯函数宿主真跑（往返恒等/吸附/ZWJ 语料/负对照旧直用差值）"
  else
    bad "SCALAR-1 折算纯函数宿主真跑失败（swiftc=$SWIFTC_SCALAR）"
    sed 's/^/    SCALAR-1: /' "$SCALARD/err.log" 2>/dev/null | head -5
  fi
else
  bad "SCALAR-1 宿主测文件 tests/scalar_grapheme_main.swift 缺失"
fi
rm -rf "$SCALARD"
SCALAROUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
sg = src.get("MomentScalarGrapheme.swift", "")
md = src.get("MomentEditorModelMd.swift", "")
ent = src.get("MomentEditorModelMdEnter.swift", "")
his = src.get("MomentEditorModelHistory.swift", "")
nav = src.get("MomentEditorModelNav.swift", "")
need("SCALAR-2 single-point-def", "enum ScalarGrapheme" in sg and "static func scalarStarts" in sg and sg.count("static func graphemeOffset") >= 3 and "static func scalarOffset" in sg and "static func utf16Boundaries" in sg)
need("SCALAR-3 spans-via-point", "ScalarGrapheme.scalarStarts(text)" in md and "ScalarGrapheme.graphemeOffset(" in md and "ScalarGrapheme.utf16Boundaries(text)" in md)
need("SCALAR-4 formula-entry-fold", "Self.graphemeOffset(\n                text: block.text,\n                scalarOffset: mathStart) + openLen" in ent and "scalarOffset(text: block.text," in ent)
need("SCALAR-5 no-direct-use", "pendingCaretOffset = mathStart + openLen" not in all_src and "scalarOffset: mathStart) + openLen" in ent)
need("SCALAR-6 charoffset-snap", "ScalarGrapheme.graphemeOffset(" in his and "ScalarGrapheme.utf16Offset(" in his)
need("SCALAR-7 hitoffset-cluster-bounds", ".utf16Boundaries(tv.text)" in nav and "for off in start...end" not in nav)
need("SCALAR-8 scene", '"linex-b"' in all_src and "func planLineXB()" in all_src and "linexb ALL PASS" in all_src)
need("SCALAR-9 host-test-present", "SCALARGRAPHEME_PASS" in open("tests/scalar_grapheme_main.swift", encoding="utf-8").read())
print("SCALAR FAIL: " + "; ".join(problems) if problems else "SCALAR OK")
PYEOF
)
if [ "$SCALAROUT" = "SCALAR OK" ]; then
  ok "SCALAR-2..9 折算单点定义/三消费面经单点/公式入口折算/旧直用零残留/charOffset 吸附/hitOffset 簇界/景登记/宿主测在位"
else
  bad "SCALAR 折算机制漂移：$SCALAROUT"
fi

echo "[267] MD 预览点按映射锁（MDPREV）（线 X 项5：预览点按恒段尾，映射单点 mdPreviewSourceCaret 落被点簇位，块级整盒手势走帧映射）"
MDPREVOUT=$(python3 - <<'PYEOF'
import glob
src = {f: open(f, encoding="utf-8").read() for f in glob.glob("*.swift")}
all_src = "\n".join(src.values())
problems = []
def need(name, cond):
    if not cond: problems.append(name)
mp = src.get("MomentEditorMdPreviewMap.swift", "")
ent = src.get("MomentEditorModelMdEnter.swift", "")
pv = src.get("MomentMdPreviewView.swift", "")
tg = src.get("MomentMdTextGroupView.swift", "")
need("MDPREV-1 map-single-point", "func mdPreviewSourceCaret(" in mp and "struct MdPreviewTapMap" in mp)
need("MDPREV-2 caret-entry", "caretChar: Int," in ent and "src=\\(src)" in ent and "caret=end" in ent and "src=fallback" in ent)
need("MDPREV-3 route-not-tail", "func routeMdPreviewTap(" in mp and "func handleMdPreviewCharTap(" in mp and "EDIT md preview map" in mp)
# 308 B 件整替改判：块级映射认面账（cellRects/面自然坐标），旧帧账零残留。
need("MDPREV-4 block-frames", "func mdCodeFaceCaret(" in mp and "func mdTableCellSourceStart(" in mp and "static func tapCarrier(atWindowPoint" in tg and "mdCodeFaceCaret(" in pv)
need("MDPREV-5 no-x48", "x < 48" not in pv and "routeFaceTap" in pv)
need("MDPREV-6 cell-frames", "mdTableCellFrames" not in src.get("MomentLibraryTypes.swift", "") and "handleMdTableCellTap" in mp)
need("MDPREV-7 scene-faces", all(("linexb target " + f) in all_src or ("target(\"" + f + "\"") in all_src for f in ["mark", "head", "tail", "code", "table", "fallback"]) and "linexb verdict" in all_src)
print("MDPREV FAIL: " + "; ".join(problems) if problems else "MDPREV OK")
PYEOF
)
if [ "$MDPREVOUT" = "MDPREV OK" ]; then
  ok "MDPREV-1..7 映射单点/落点入口/分发非恒尾/块级帧映射/x48 退役/cell 帧账/景六面登记"
else
  bad "MDPREV 预览映射机制漂移：$MDPREVOUT"
fi

echo "[AE-EXPORT] 导出抽验根治锁（线 AE：musicCard 带 fileId 恒文件行+清单名回退、附件清单名回退、mathBlock/formula 块公式面；旧链接臂丢名/裸 tex 形复活即红）"
AEEXPORT=$(python3 - <<'PYEOF'
import glob
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
blocks = src.get("MomentExportBlocks.swift", "")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("AE-1 music-file-row", "if let fid = b.fileId {" in blocks and "ctx.fileNames[fid]" in blocks)
need("AE-2 att-name-fallback", "ctx.fileNames[$0]" in blocks)
need("AE-3 math-block-arm", 'case "mathBlock", "formula":' in blocks and "ExportMath.html(" in blocks)
need("AE-4 skeleton-first", "musicCardExportIsSkeleton(" in blocks)
# 线 AE2 三缺陷锁：MD 标准形（core 降级面在位）、
# callout 头行 chip（样式+自绘+探针像素锁）、
# PDF 回落 MD 树绘制（新分册注册+分发在位）。
styles = src.get("MomentExportStyles.swift", "")
need("AE2-1 chip-absolute-center", ".mn-atom-chip{position:absolute" in styles and "translateY(-50%)" in styles)
need("AE2-2 callout-header-css", ".callout-header{display:flex;align-items:center" in styles)
pdfmd = src.get("MomentExportPdfDrawMd.swift", "")
need("AE2-3 pdf-md-tree", "func drawMdTree" in pdfmd and "ExportMdTree.isMdSource(b)" in src.get("MomentExportPdfDrawBlocks.swift", ""))
need("AE2-4 pdf-callout-chip", "func drawCalloutChip" in pdfmd and "drawCalloutChip(variant:" in src.get("MomentExportPdfDrawBlocks.swift", ""))
need("AE2-5 probe-chip-locks", "pdf_draw_callout_chip" in src.get("MomentBridgeExportProbePdf.swift", "") and "md_no_extension" in src.get("MomentBridgeExportProbe.swift", ""))
core_md = open("../../../crates/core/src/export_md.rs", encoding="utf-8").read()
need("AE2-6 md-standard-forms", "fn inline_atom_md" in core_md and "fn block_atom_md" in core_md)
core_html = open("../../../crates/core/src/export_html.rs", encoding="utf-8").read()
need("AE2-7 callout-glyph-template", "fn callout_glyph" in core_html and "callout-header" in core_html)
build = open("build-app2.d/01-core.sh", encoding="utf-8").read()
need("AE2-8 pdfmd-registered", "MomentExportPdfDrawMd.swift" in build)
print("AE-EXPORT FAIL: " + "; ".join(problems) if problems else "AE-EXPORT OK")
PYEOF
)
if [ "$AEEXPORT" = "AE-EXPORT OK" ]; then
  ok "AE-EXPORT 1..4+AE2 1..8 musicCard文件行/清单名回退/块公式面/骨架判定先行/MD标准形/callout图标居中/PDF树绘制"
else
  bad "AE-EXPORT 导出抽验机制漂移：$AEEXPORT"
fi

echo "[BA-EXPORTPANEL] 导出面板层级锁（线 BA：子面板共用单点+每组一行合并说明+选中强调淡染+主钮玻璃族+内容贴合高；主面板徽章玻璃胶囊+副标主色+弱字形档；同类面多选徽章/底栏/斜杠错误行同档；深浅景登记）"
BAEXPORT=$(python3 - <<'PYEOF'
import glob, json
src = {p: open(p, encoding="utf-8").read() for p in glob.glob("Moment*.swift")}
panel = src.get("MomentExportPanel.swift", "")
multi = src.get("MomentHomeMultiExportOptions.swift", "")
msel = src.get("MomentHomeMultiSelect.swift", "")
menus = src.get("MomentEditorMenus.swift", "")
problems = []
def need(name, cond):
    if not cond: problems.append(name)
need("BA-1 shared-sheet-single", panel.count("struct ExportOptionsSheet") == 1
     and "ExportOptionsSheet(" in panel and "ExportOptionsSheet(" in multi)
need("BA-2 form-retired", "Form {" not in panel and "Form {" not in multi
     and ".pickerStyle(.segmented)" not in panel and ".pickerStyle(.segmented)" not in multi)
need("BA-3 merged-detail", "private var formDetail" in panel
     and "private var compressDetail" in panel
     and panel.count('" · " + Lang.t("export.large_guide")') == 1
     and panel.count('Lang.t("export.compress_scope")') == 1
     and panel.count('Lang.t("export.format_webp_note")') == 1)
need("BA-4 hierarchy-tokens", "size: fonts.title, weight: .bold" in panel
     and "size: fonts.detail" in panel and "ExportSheetFonts" in panel
     and "struct ExportSegmented" in panel)
need("BA-5 segment-accent-tint", "? T.glassLabelAccent" in panel
     and "T.accent.opacity(0.16)" in panel and "T.accent\n                                            .opacity(0.35)" in panel
     and "? T.bg" not in panel and "minHeight: 44" in panel
     and ".isSelected" in panel)
need("BA-6 primary-glass", ".dialogButtonGlass(tint: T.accent)" in panel
     and "foregroundStyle(T.onAccent)" in panel
     and ".borderedProminent" not in panel
     and ".presentationBackground" in panel and ".background(T.bg)" not in panel)
need("BA-7 fit-detent", ".height(detentH)" in panel
     and "contentH + 68" in panel)
need("BA-8 badge-glass", "ExportFormatIcon(glyph: glyph)" in panel.split("func exportChoice")[1].split("RowPressStyle")[0]
     and ".glassTag(radius: Radius.pill)" not in panel
     and "foregroundStyle(T.bg)" not in panel)
need("BA-9 detail-main-rowchevron", "foregroundStyle(T.textMain)" in panel.split("func exportChoice")[1]
     and "RowChevron()" in panel.split("func exportChoice")[1]
     and "T.placeholderStrong" not in panel.split("func exportChoice")[1])
need("BA-10 multi-same-class", "ExportFormatIcon(glyph: glyph)" in msel
     and ".glassTag(radius: Radius.pill)" not in msel
     and "foregroundStyle(T.bg)" not in msel
     and "foregroundStyle(T.panelIcon)" in msel
     and "foregroundStyle(T.panelIconDanger)" in msel)
need("BA-11 slash-error-face", "Icons.exclamationmarkCircleFill" in menus
     and "foregroundStyle(T.textMain)" in menus.split("slash.link_invalid")[1][:400])
langs = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
scope_ok = True
for lg in langs:
    d = json.load(open(f"../../web/lang/{lg}.json", encoding="utf-8"))
    if "PDF" not in d.get("export.compress_scope", ""):
        scope_ok = False
    if "WebP" not in d.get("export.format_webp_note", ""):
        scope_ok = False
need("BA-12 lang-merged-five", scope_ok)
tsv = open("../../../../scripts/sim_scenes.tsv", encoding="utf-8").read()
scenes = src.get("MomentSimScenes.swift", "")
need("BA-13 scenes-registered", all(s in tsv and s in scenes for s in
     ["export-md-dark", "export-md-light", "export-html-dark",
      "export-html-light", "export-main-dark", "export-main-light"]))
print("BA-EXPORTPANEL FAIL: " + "; ".join(problems) if problems else "BA-EXPORTPANEL OK")
PYEOF
)
if [ "$BAEXPORT" = "BA-EXPORTPANEL OK" ]; then
  ok "BA-EXPORTPANEL 1..13 共用单点/Form退役/合并说明/层级/选中强调淡染/主钮玻璃族/贴合高/徽章玻璃/副标主色/多选同类/斜杠错误行/五语/景登记"
else
  bad "BA-EXPORTPANEL 导出面板层级机制漂移：$BAEXPORT"
fi

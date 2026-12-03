# verify_ios 分段 11：组 [200] 至 [217]（编排入口
# verify_ios.sh 按序 source；与原单文件同序同文，
# 切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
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
if [ "$(grep -c '"==文字=="' "$EMODELALL")" = 0 ] \
   && [ "$(grep -c '"text": "文字"' "$EMODELALL")" = 0 ] \
   && [ "$(grep -c '链接文字' "$EMODELALL")" = 0 ] \
   && grep -q 'Lang.t("editor.inline_seed")' "$EMODELALL" \
   && grep -q 'Lang.t("editor.link_seed")' "$EMODELALL"; then
  ok "FS200-3 原生行内/链接种子写形零残留 + 写入点经 editor.inline_seed/editor.link_seed 解析"
else
  bad "FS200-3 原生种子文走键漂移（inline=$(grep -c 'editor.inline_seed' "$EMODELALL") link=$(grep -c 'editor.link_seed' "$EMODELALL"))"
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
sync = seg(ho, "func syncRowRegistry()",
           span=1500)
# 判据改判（fix_persist_premutation_leak）：
# 封面源集改落盘态账本先行——sync 段须见
# persistedCoverPair 先行 + coverPair 兜底 +
# updateHomeCoverPins 驱动；窗口随函数体放宽
# （账本注释入段后驱动点落于 900 窗外 967）。
# 锚改判（第二轮拆分 A 道）：syncRowRegistry
# 随 ListRows 分册放宽 private→internal，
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
steps = seg(bs, "static func createTransitionSteps",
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
SP203RUNALL=../../../../tests/run_all_tests.sh
# SP203-1 原生场景三件在位：目录注册 +
# .seedBank 夹具 + 场景枚举本体。
# 取材改判（第二轮拆分 D 道）：注册迁 Driver
# 分册、seedBank 夹具迁 Fixture 分册——前两
# 锚改读 UITESTALL 族合读面（判据不变）。
if grep -q 'name: "seed_placeholder_roundtrip"' "$UITESTALL" \
   && grep -q 'case seedBank' "$UITESTALL" \
   && grep -q 'enum UITestScenarioSeedPlaceholder' "$UITESTMED"; then
  ok "SP203-1 原生场景 seed_placeholder_roundtrip 注册 + seedBank 夹具 + 场景枚举在位"
else
  bad "SP203-1 原生种子场景缺件（reg=$(grep -c 'seed_placeholder_roundtrip' "$UITESTALL") fixture=$(grep -c 'case seedBank' "$UITESTALL"))"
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
if [ "$(grep -c 'Lang.t("editor.callout_seed")' "$EMODELALL")" = 0 ] \
   && [ "$(grep -c 'Lang.t("editor.list_seed")' "$EMODELALL")" = 0 ]; then
  ok "SP203-4 原生侧 callout/list 无写点（负覆盖前提成立）"
else
  bad "SP203-4 原生侧出现 callout/list 种子写点——覆盖矩阵须重定"
fi
# SP203-5 覆盖矩阵完整性：六串逐串归属
# 对账（场景含六串键名 = 四正串断言 + 两串
# 负覆盖名单；探针含四串；cargo 两测在位）。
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
# SP203-6 语言集锁：原生场景 roundStep 轮次
# 序列恰为五语惯序（LangStore.codes 序），
# 缺轮/多轮/乱序即红（2026-12-02 补轮批）。
# SP203-7 夹具容量锁：seedBank 段数 ≥ 轮数
# ×7 且 ≥35——五轮满消耗不触 roundStep 的
# seedBank exhausted 守卫。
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
WL204OUT=$(python3 - "$WEATHER" "$BSCENALL" "$DCOV" ../../web/src/weather.rs <<'PYEOF'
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
# 随形改：shown.filter 派生在位 + 同变量
# 以 sources: 呈报——判据不降反增（旧形
# 无从证记行与呈报同集）。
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

if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202]"; else echo "FAIL"; exit 1; fi
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203][204][205]"; else echo "FAIL"; exit 1; fi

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
               # 记下行同守）。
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
# OR206-7 桥快照无清单 zip 清扫（用户
# 2026-12-01 18:00 裁补入本线）：结构锁
# （清扫核唯一、pruneSnapshots 同链尾接、
# 清单集与 cutoff 同源、记行形态、DC181
# 锚登记）+ 抽段以宿主 swiftc 编译实跑
# 三态断言（无清单 8 天清/无清单 1 天留/
# 清单内 8 天留，非 zip 负对照、总量与
# 逐个记行对账、二次扫幂等）。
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
echo "[207] 媒体调度四维保障锁（feat_media_scheduling_4dim，用户 2026-12-01 17:36/17:37 裁：调度根治同时保障实时性/准确性/完整性/可靠性；头号验收例 = 笔记内图片更新或删除后呈现面仍显旧图）：门一审计（变更×呈现面收敛矩阵，见报告）证四缺口——prime 只摘块桶一桶（全尺寸/背景原图两桶残留旧解码、同 fid 换字节后图片页与背景呈旧图）、已挂载面无收敛路径（键不变则闸门恒 skip、loader 永不重探）、落存点无世代守卫（失效前读入的在飞旧解码可回填覆新真值）、整库替换两漏斗对媒体层零失效（新库同 fid 异字节全域串图）+ 定删回收只摘派生盘与注册表（内存解码层未摘）。根治收敛调度单点 = MediaDecode 立单一失效通道（invalidate(fid:) 全层摘除 + 世代推进 + IMG invalidate 记行 + 通知广播；invalidateAllMedia 整库整层作废）+ 内容世代令牌（五落存点入场捕获/落存校验）+ ImageLoader 订阅广播以闸门 forceReload 同键重载收敛 + 三漏斗接线（prime 内部化/commitStagedImport 与 bridgeRestoreFromSnapshot 在 importBackup 成功后、removeMemoWithReclaim 回收 id 集）。实跑锚 = 场景 media_content_convergence（同 fid 换字节编辑不关红→蓝/换 fid 黄/删块封面跟随绿/定删后探针全 miss+派生盘全无）。组号 [207]（合流序接 [205] 后、为 0.9.98 组版第七件；[203][204][206] 在并行线、总判清单随合流对账）"
# MD207 机制锁（一般不变量判据：变更经单一失效通道
# 即时广播、各呈现面只消费带世代的真值；负对照见报告
# §五：摘导入失效/摘 image 落存守卫/摘 loader 订阅/
# 失效漏一桶任一 → 对应锁恰红）：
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
# 集外新增调用面仍红。
# 普查集随迁改判（第二轮拆分）：定删漏斗迁
# LibraryDeletion 分册、invalidate 本体迁
# MediaGeneration 分册——集改三新址、逐文件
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
rst = seg(lib, "func bridgeRestoreFromSnapshot(",
          span=4500)
chk("invalidate_all_wiring",
    lib.count("MediaDecode.invalidateAllMedia(") == 2
    and "invalidateAllMedia" in imp
    and imp.find("importBackup")
        < imp.find("invalidateAllMedia")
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
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203][204][205][206][207])"; else echo "FAIL"; exit 1; fi
echo "[208] 导入后演示篇回填根治锁（fix_demo_backfill_after_import：种子生命周期标记与库同生共死——判定证据收敛到库内三居所（core BackupFile.seedDemoBackfilled 字段 / SQLite meta 三键 / IDB 信封同名字段），导入 swap 同事务收口（盖 demo 戳 + 清旧库欠账/指南两旗），sync/replace 单调盖戳、导出与 worker load_all 双向桥接；设备级旧标记（Web localStorage / 原生 UserDefaults）退役为收编来源、禁止再写。行为面由 storage/ffi cargo 测 + Web 探针 probe_demo_backfill_import 实跑守（2026-12-02 改判后四例：导入非空零回填/旧存量非空零补入/标记脱钩零回填/空库整集播种），本组锁机制形态（触发改判锁见 [214]）。组号 [208]）"
COREBK=../../../crates/core/src/backup.rs
STORRS=../../../crates/storage/src/lib.rs
WORKERRS=../../storage-worker/src/lib.rs
FFIRS208=../../../crates/ffi/src/lib.rs
WEBMAIN=../../web/src/main.rs
WEBSET=../../web/src/settings.rs
WEBIDB=../../web/src/idb.rs
# DB208-1 core 字段在位（serde 名与字段名）。
if grep -q '"seedDemoBackfilled"' "$COREBK" \
   && grep -q 'pub seed_demo_backfilled: bool' "$COREBK"; then
  ok "DB208-1 core BackupFile.seedDemoBackfilled 字段在位（旧备份缺省 false、false 不产出）"
else
  bad "DB208-1 core 种子收口字段缺失"
fi
# DB208-2 storage：swap 段同事务收口三键 + sync/
# replace 单调盖戳两处 + 导出读 meta 桥。
SWAPSEG=$(awk '/fn swap_library\(/{f=1} f{print} f&&/^    }$/{exit}' "$STORRS")
if echo "$SWAPSEG" | grep -q 'SEED_DEMO_BACKFILL_KEY' \
   && echo "$SWAPSEG" | grep -q 'SEED_INCOMPLETE_KEY' \
   && echo "$SWAPSEG" | grep -q 'GUIDE_REFRESH_KEY' \
   && [ "$(grep -c 'if backup.seed_demo_backfilled' "$STORRS")" -ge 2 ] \
   && grep -q 'meta(SEED_DEMO_BACKFILL_KEY)' "$STORRS"; then
  ok "DB208-2 storage swap 同事务收口（盖戳+清欠账/指南旗）+ sync/replace 单调盖戳 + 导出桥"
else
  bad "DB208-2 storage 种子收口形态漂移（swap 三键/单调盖戳/导出桥）"
fi
# DB208-3 worker load_all 桥（SQLite meta → 模型字段）。
if grep -q 'SEED_DEMO_BACKFILL_KEY' "$WORKERRS"; then
  ok "DB208-3 storage-worker cmd_load_all 经 SEED_DEMO_BACKFILL_KEY 桥接模型字段"
else
  bad "DB208-3 worker load_all 桥缺失（Web 双写面读不到库内戳）"
fi
# DB208-4 FFI meta 三方法：ffi 导出 + bindings +
# 契约断言计数 27（0.9.98 组版改判：23 基线 +
# [206] reclaim_orphans 1 + [208] meta 3）。
if grep -q 'pub fn get_meta' "$FFIRS208" \
   && grep -q 'pub fn set_meta' "$FFIRS208" \
   && grep -q 'pub fn remove_meta' "$FFIRS208" \
   && grep -q 'func getMeta(key: String)' "$BIND" \
   && grep -q 'func setMeta(key: String' "$BIND" \
   && grep -q 'func removeMeta(key: String' "$BIND" \
   && [ "$(grep -c 'assert_eq!(uniffi_moment_ffi_checksum' "$FFIRS208")" = 27 ]; then
  ok "DB208-4 FFI getMeta/setMeta/removeMeta 三方法齐备（bindings + 契约断言 27）"
else
  bad "DB208-4 FFI meta 面漂移（asserts=$(grep -c 'assert_eq!(uniffi_moment_ffi_checksum' "$FFIRS208"))"
fi
# DB208-5 Web 判定面：加载只认模型字段、旧键零写
# 入（只读收编 + 退役删除）、导入 apply 强制置
# 真、信封带字段。
if grep -q 'parsed.seed_demo_backfilled' "$WEBMAIN" \
   && [ "$(grep -c 'set_item("moment_seed_demo_backfill_v1"' "$WEBMAIN")" = 0 ] \
   && grep -q 'remove_item("moment_seed_demo_backfill_v1")' "$WEBMAIN" \
   && grep -q 'pkg.backup.seed_demo_backfilled = true' "$WEBSET" \
   && grep -q '"seedDemoBackfilled"' "$WEBIDB"; then
  ok "DB208-5 Web 判定收敛模型字段 + 旧 LS 键零写入（收编/退役在位）+ 导入置真 + 信封同行"
else
  bad "DB208-5 Web 种子判定面漂移（字段判定/旧键写入/导入置真/信封）"
fi
# DB208-6 原生判定面：seedMarker 单点经 FFI 读库
# 内 meta、收编在 load 调用、三键旧 UserDefaults
# 直读直写形态（forKey: Self.<键>）零残留。
if grep -q 'func seedMarker(' "$LIBALL" \
   && grep -q 'lib.getMeta(key: key)' "$LIBALL" \
   && grep -q 'adoptSeedMarkers(lib: lib)' "$LIBALL" \
   && [ "$(grep -c 'forKey: Self.demoBackfillKey' "$LIBALL")" = 0 ] \
   && [ "$(grep -c 'forKey: Self.seedIncompleteKey' "$LIBALL")" = 0 ] \
   && [ "$(grep -c 'forKey: Self.guideRefreshKey' "$LIBALL")" = 0 ]; then
  ok "DB208-6 原生种子判定收敛 seedMarker（FFI 库内 meta）+ 收编在位 + 旧 UD 直访零残留"
else
  bad "DB208-6 原生种子判定面漂移（seedMarker/收编/UD 直访残留）"
fi
# DB208-7 探针在册（文件 + run_all 登记）。
if [ -f ../../../../tests/probe_demo_backfill_import.mjs ] \
   && grep -q 'probe_demo_backfill_import' ../../../../tests/run_all_tests.sh; then
  ok "DB208-7 probe_demo_backfill_import 在册并登记 run_all_tests"
else
  bad "DB208-7 探针缺失或未登记"
fi

echo
echo "[209] 派生盘失效同步锁（fix_media_convergence_surface，0.9.98 装机判读红项根治）：[207] 失效通道对派生盘的摘除旧形态为 queue.async 只排队待删——失效广播后已挂载面同键重演的 diskImage 同步直读抢先读到未删旧派生（其世代守卫只防读期间再失效、本案失效在读前已完成、盘面物理滞后于世代号无从察觉），旧派生被回填刚摘净的内存池/驻留层后，prime 新字节在解码汇合点命中缓存旧图永不入池——同 fid 换字节后已挂载面永久呈旧图（真机两轮逐字复现：IMG invalidate 已记行、gen 已递增、tone 等满 8s 仍旧）。根治收敛 MediaThumbStore 单点：remove(fid:)/removeAll 改写队列同步段执行（返回时盘面已净、与世代推进同点成真）+ 失效纪元（fid/全局两级、只在两摘除点推进）+ write 调用段捕获纪元快照、执行段比对不过即弃写（失效前入队的旧写不得写回）。消费面零改动；实跑锚仍为场景 media_content_convergence 第 3 步（主线装机桥跑补跑定级）"
# MC209 机制锁（一般不变量判据：派生盘摘除与世
# 代推进同点同步生效、失效后盘面只许新纪元写
# 入；负对照见报告：remove 改回 async / write
# 摘纪元比对任一 → 对应锁恰红）：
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
    and md.count("epochSnapshot(") == 3)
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
# CV210 机制锁（一般不变量判据：行内容有独立于
# 细胞 diff 的模型观察通道、对账签名含呈现集全
# 身份、行身份不掺内容戳；收起判据覆盖待呈现
# 态、内部清扫零呈现 arm；负对照见报告：摘行视
# 图观察/摘签名封面分量/任一内部点退回 softRemove/
# 任一收起判据退回裸形态/静默入口掺 arm → 对应
# 锁恰红）：
CV210OUT=$(python3 - "$HOMEALL" "$LIBALL" "$LAUNCH" "$UITESTALL" "$BSCENALL" "$BTOOLSALL" "$HROWSF" <<'PYEOF'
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
# （softRemove 桥工具迁 WriteTools 分册）。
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
stage = seg(lib, "private func stagePendingDeletion",
            end="/// 静默内部删除")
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
chk("user_sites_intact",
    homef.count(".softRemove(") == 3
    and "library.softRemove(item)" in tools
    and bscen.count(".softRemove(item)") == 3)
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
# DD211 普查本体（python）：清单 decision/mcp
# 解析 × 源码真值（模块 Diag 字面量 / 全域
# Diag 字面量 / 场景注册表 / 工具分发表 /
# 注册面表）双向对账。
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
        if not L.startswith(a):
            continue
        if len(L) == len(a):
            return True
        if not (a[-1].isascii() and a[-1].isalpha()):
            return True
        if L[len(a)] not in _string.ascii_letters:
            return True
    return False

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
    lits = module_literals(e["files"])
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

if problems:
    for p in problems:
        print("DD211 " + p)
    sys.exit(1)
print("DD211 OK")
PYEOF
)
if [ "$DD211OUT" = "DD211 OK" ]; then
  ok "DD211 诊断决策层覆盖全过（21 非豁免模块 × 决策锚实存/判读归属 + MCP 路径逐 token 验真）"
else
  bad "DD211 诊断决策层覆盖漂移：$DD211OUT"
fi

echo "[212] 封面收敛链取证与诊断覆盖锁（fix_cover_register_forensics，用户 2026-12-01 22:28 升级直令：不行就重构 + 加诊断覆盖、不要猜不要打补丁；组号沿革：本组初版 [211] FR211，与 audit/diag-decision-coverage 线 DD211 撞号，组版合流时按既定口径顺延 [212] 改号 FR212）：第 6 步三版同红而 [210] 静态锁全绿——分叉根因之一是封面链中段（persist 封面源变更 → 对账呈报源集 → 行封面源派生）在 Diag 里无账，断点只能靠静态读码猜。本组锁三件：(1) 封面全链诊断覆盖——源变更（MEMO persist coverchg）→ 呈报（APP home rowsync）→ 行派生（APP home rowcover）→ 登记/注销（UITEST face image.item register/unregister）→ 解码/呈现（IMG disk hit / IMG present）逐点记行字面实存且全部登记 DC181 覆盖清单（home/library/media 三模块 anchors），今后此链任何一格不收敛 Diag 直接读出断点；(2) 场景运行时形态——media_content_convergence 改 collect-all（首步 setup 外全步 continueOnFailure、单步失败只记不断）+ coverStep 内运行时登记断言（register_present：注册表条目在位独立于 tone 判读），静态锁绿/真机红的分叉在场景内自证；(3) 定案修法机制锁（0.9.101 取证定案，报告 §五：断点在已挂载封面面原地源跟随）——两封面调用点派生提出 GeometryReader 且源键作面子树身份 .id()（face_derivation_hoisted/face_identity_keying，摘 .id 或派生回落 GeometryReader 内恰红）"
# FR212 机制锁（负对照见报告：摘任一记行字面/
# 摘任一覆盖登记/场景退回中断形态/摘运行时登记
# 断言 → 对应锁恰红）：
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
chk("face_identity_keying",
    flat.count('.id(pair.0 ?? pair.1 ?? "-")') == 2)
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
echo "[214] 种子集改判与空库播种锁（fix_seed_set_first_memo_removed，用户 2026-12-02 裁定：种子集去掉《第一篇备忘》、余 6 篇保留；播种触发 = 首次启动或空库自动播种——supersede [208] 的 settled 空库门控与存量一次性补入：触发只认库内记录数，记录为零整集播种（删光定删后重启重播、导入空备份播种均为本裁明示后果），非空库绝不播种（导入非空库零回填由触发面本身保证）。双端同集同触发；行为面由 Web cargo seed_plant_tests 四测 + 探针 probe_demo_backfill_import 四例（A 导入非空零回填/B 非空零播种/C 标记脱钩/D 空库播种）实跑守，本组锁机制形态。组号 [214]）"
# SEED214-1 原生种子集恰 6：seedMemos 基础集
#   恰 1（guide）+ demoSeedIds 恰 5；welcome 与
#   《第一篇备忘》在 seedMemos 段零残留。
# SEED214-2 原生触发形态：load 首灌支条件 =
#   memoCount == 0 单条（无 seedMarker 门控复合
#   形态）、SEED gate 决策行与播种记行在位。
# SEED214-3 Web 同口径：sample_data_at 恰 6 篇
#   memo 构造、plant_seed_if_empty 在位且 load
#   面调用、旧 seed_demo_backfill 零残留、gate/
#   planted 两记行在位。
# SEED214-4 探针四例在册（文件含 B/D 两例锚）。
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
n_demo = sum(ids_span.count('"%s"' % d) for d in
             ["demo_exhibit", "demo_home", "demo_tools",
              "demo_book", "demo_music"])
if n_demo != 5:
    problems.append("native demoSeedIds != 5")

i = lib.find("if memoCount == 0")
cond = lib[i:i + 160] if i >= 0 else ""
if i < 0 or "seedMarker" in cond.split("{")[0]:
    problems.append("native empty trigger gated or missing")
if "SEED gate count=" not in lib:
    problems.append("native seed gate diag missing")
if "SEED plant empty library" not in lib:
    problems.append("native plant diag missing")

j = web.find("fn sample_data_at")
seg6 = web[j:j + 12000] if j >= 0 else ""
if seg6.count('memo("demo_') != 6:
    problems.append("web seed set != 6")
if "fn plant_seed_if_empty" not in web:
    problems.append("web plant fn missing")
if "plant_seed_if_empty(&mut parsed" not in web:
    problems.append("web plant call missing")
if "seed_demo_backfill(" in web:
    problems.append("web legacy backfill residue")
if "seed gate memos=" not in web \
        or "seed planted (empty library, 6 memos)" not in web:
    problems.append("web seed diag missing")

if "非空零播种" not in probe or "空库播种" not in probe:
    problems.append("probe B/D anchors missing")
if problems:
    print("SEED214 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("SEED214 OK")
PYEOF
)
if [ "$SEED214OUT" = "SEED214 OK" ]; then
  ok "SEED214-1..4 双端种子集恰 6（去《第一篇备忘》）+ 空库播种触发形态（记录数单判据、无标记门控）+ Web plant 单点/旧补入零残留 + 探针四例锚"
else
  bad "SEED214 种子改判漂移：$SEED214OUT"
fi

echo "[215] persist 前变异残余根治锁（fix_persist_premutation_leak，用户 2026-12-02 裁定按四维根治；核实 diagnose_persist_premutation_leak_20261202）：定因 = 自动保存的块变异即时写共享 BlockState 实例、persist 成功后才换 memos 结构体——落盘前窗内三类残余：S1 写失败分歧驻留（persist 三段失败不触 memos、块已变异，内存与 DB 分歧至下次成功 persist/重载）、S9/S10 直读面窗内呈报（rowsync 封面源/首页派生/桥 snippet/docHash 直读活块，未落盘变异对外可见）、S11 persist 内 oldPair 取自已变异实例、编辑器驱动的封面变更 coverchg 记行恒不触发。根治 = 落盘态账本单点收口（MomentPersistedLedger：publishMirror 全量对齐/persist 成功记账/定删摘除，值持有、只出副本）：直读面一律经 Library.persistedView/persistedCoverPair 读账本；persist 三段失败统一 rollbackToPersisted 确定性回滚（换回账本块 + bump + MEMO persist rollback 记行，告警仍走原 ErrBadge/notice 不重复）；oldPair 改读账本恢复 coverchg 取证。行为面由桥场景 persist_snapshot_isolation 装机跑守（隔离三断言 + 落盘收敛 + coverchg 行断言）。负对照（本线实测，见报告）：摘账本任一记账点/摘一处失败回滚/oldPair 回读活实例 → 对应锁恰红"
# 连带改判（本批合法变更，同既往各批沿
# 革口径）：build-app2.sh 新增 persisted-
# ledger primary 遍 → 全文件构建接线计数
# 锁期望 70→71（shell 41 处 + TS95 python
# 计数 1 处）；B27-2 场景注册表 19→20
# （新景入册）；T15-1 touchMemos 计数
# 7→8（见该组改判注）。
# PS215-1 账本文件形态（值持有 + 五口）。
# PS215-2 Library 接线：三记账点 + 三失败路回滚
# 恰 3 + oldPair 账本优先（活读兜底须居
# 其后）+ 回滚本体（换块/bump/记行）。
# PS215-3 直读面全经落盘态口：rowsync/行条目
# 封面源、首页派生、桥 list/search/get。
# PS215-4 场景注册（描述符 + 分发 + 步骤体）
# + 诊断覆盖登记（rollback 锚 ×2 + mcp 两
# token；DD211 另验 token 实存）。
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
# touchMemos（memosVersion 声明迁核心件且拼
# 接序在 Persist 之前、不可作段尾）。
pub = seg(lib, "func publishMirror(", "func reloadStaged(")
if "persistedLedger.align(" not in pub:
    problems.append("PS215-2 publishMirror align missing")
per = seg(lib, "func persist(_ item: MemoItem)",
          "func persistedView(_ item: MemoItem)")
if "persistedLedger.record(id: it.id," not in per \
        or "doc: writtenDoc)" not in per:
    problems.append("PS215-2 persist record missing")
if per.count("rollbackToPersisted(id: it.id)") != 3:
    problems.append("PS215-2 persist rollback sites != 3")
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
# SZ216-1 体量锁：遍历本目录全部 *.swift 逐件判。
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
# SZ216-2 构建接线防回归：build-app2.sh 每遍
# -primary-file 指向的文件在本遍入参段内恰出现
# 一次（拆分接线曾把自家件再登记进遍内列表行，
# swift-frontend duplicate input 判死——UITest/
# Scenarios/EditorModel 三道接线共 22 遍中招，
# 2026-12-02 接管线全量扫描定点修复后立此锁）。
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
# SZ216-3 链接完整性防回归：build-app2.sh 全部
# 编译遍产出的 .o 必须恰入一条链接行——主 App
# 链接行或 LiveOps widget 链接行，不得只编不链
# （第二轮拆分 B/D/E 三道接线漏补主链接行 25 件，
# 0.9.104 首轮冒烟链接期 undefined symbol 群发、
# verify 静态面未检出，2026-12-02 组版线定因后立
# 此锁：集合对账 编译产出 − 主链 − appex 链 = ∅
# 且 主链 − 编译产出 = ∅）。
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
# 改判沿革：2026-12-02 用户裁定上限 2500→1000，
# 存量超限 30 件重新入册（上限 = 改判时行数）；
# 此前已销豁免的 UITest/Scenarios/EditorModel/
# EditorView/Library 五件核心因仍 >1000 重新入册，
# 旧销账沿革（2500 限下达标）保留于下、不作废。
# 销账沿革：2026-12-02 UITest 拆分达标（余部
# 1971 ≤2500），MomentBridgeUITest.swift 豁免移除。
# 销账沿革：2026-12-02 Scenarios 拆分达标（核心
# 1931 ≤2500），MomentBridgeScenarios.swift 豁免移除。
# 销账沿革：2026-12-02 EditorModel 拆分达标（核心
# 1164 ≤2500），MomentEditorModel.swift 豁免移除。
# 销账沿革：2026-12-02 EditorView 拆分达标（主视图
# 1721 ≤2500），MomentEditorView.swift 豁免移除。
# 销账沿革：2026-12-02 Library 拆分达标（核心
# 1643 ≤2500），MomentLibrary.swift 豁免移除。
# 销账沿革：2026-12-02 分道E二次拆分达标
# （EditorView 主视图 759、Library 核心 886、
# BlockViews 余部 468 ≤1000），MomentEditor-
# View.swift、MomentLibrary.swift 与
# MomentBlockViews.swift 豁免移除（EditorView/
# Library 为 1000 限下二次销账）。
# 销账沿革：2026-12-02 媒体+桥工具道拆分达标
# （MediaDecode 核心 524、BridgeTools 核心 702
# ≤1000），MomentMediaDecode.swift 与
# MomentBridgeTools.swift 豁免移除。
# 销账沿革：2026-12-02 尾批 F 道拆分达标 18 件
# （ScenariosSnapshot/UITestMath/UITestSettings/
# UITestCover/EditorTransition/UITestChrome/
# UITestEditor/ImageViews/Bridge/UITestHome/
# UITestBlocks/EditorText/MdViews/ScenariosPerf/
# EditorBlockRow/ScenariosRead/BridgeOps/App 各
# 核心 ≤1000），对应 18 条豁免移除；豁免清单
# 仅余 MomentEditorModel.swift:1164 一件——该
# 件未入 F 道拆分范围（F 道 19 件含 BlockViews
# 而不含 EditorModel，与队列构成差一件），保留
# 待后续批次，本锁只减不增口径不变。
# 销账沿革：2026-12-02 桥核心道拆分达标
# （UITest 核心 526、Scenarios 核心 699、
# UITestImage 核心 463 ≤1000），MomentBridge-
# UITest.swift、MomentBridgeScenarios.swift 与
# MomentBridgeUITestImage.swift 豁免移除（1000
# 限下二次销账；上方 2500 限下旧销账为同三件
# 首轮记录、并存不作废）。
# 销账沿革：2026-12-02 设置+写景道拆分达标
# （Settings 核心 777、ScenariosWrite 核心 705
# ≤1000），MomentSettings.swift 与
# MomentBridgeScenariosWrite.swift 豁免移除。
# 销账沿革（终笔·豁免清零）：2026-12-02 豁免
# 清零道拆分达标（EditorModel 核心 1164 切出
# 斜杠命令表分册 MomentEditorModelSlashCmds
# .swift 207 行、核心余 964 ≤1000），Moment-
# EditorModel.swift 豁免移除——改判入册 30 件
# 至此全部销账，SZ216_EXEMPT 清空，本锁转入
# 零豁免形态：全件 ≤1000、新超限即红、无豁免
# 可逃。上方 F 道沿革「仅余 EditorModel 一件
# 保留待后续批次」即本笔销清。
else
  bad "SZ216 体量锁漂移：$sz216_bad"
fi

echo "[217] 导出快照复刻保真（impl_export_snapshot_rewrite_20261203，用户 2026-12-03 裁定整链重写：旧生成器整链退役、新链十文件按作用拆分、上下文一次收齐编辑页当下真值——头像/背景/明暗/双栏/字号/语言；锁机制面：chrome 存在性、data: 内嵌、背景落值、卡面字段、层级直出、字重两档、字号变量、斜杠 24 项落点、桥检测路；行为面由桥 export_probe 合成夹具实跑）"
# EX217-1..14 单点 python 对账（子项失败逐名
# 回报；负对照：任一新文件回退旧形态——如
# attachment:// 复现、CSS 写死字号、中间字重、
# 斜杠落点缺失——对应子项即红）。
EX217OUT=$(python3 - <<'PYEOF'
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
probe = rd("MomentBridgeExportProbe.swift")
proto = rd("MomentBridgeProtocol.swift")
tools = rd("MomentBridgeTools.swift")
cover = rd("MomentDiagCoverage.swift")
drag = rd("MomentEditorModelDragExport.swift")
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
need("EX217-1 entry", drag.count("ExportContextBuilder.build") == 2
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
need("EX217-3 no-dead-ref", "attachment://" not in gen)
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
# EX217-5 卡面字段逐类
for tok in ["gallery-grid", "lkc-title", "lkc-subtitle",
            "lkc-source", "attachment-card", "img-text-card",
            "img-text-row", "note-music-card", "<video",
            "note-callout", "todo-checkbox", "<pre><code>"]:
    need("EX217-5 card:" + tok, tok in blocks)
# EX217-6 行内保真 + 层级直出
for tok in ["moment-highlight", "<sup>", "<sub>",
            "ExportMath", "splitHighlight"]:
    need("EX217-6 inline:" + tok, tok in inlines)
need("EX217-6 level", "min(max(b.level, 1), 6)" in blocks
     and "min(max(b.level, 1), 6)" in md)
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
        "export.web_link", "export.itc_caption_prefix",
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
for tok in ["> [!", "📎 ", "- [", "mdFence", "==\\(s)=="]:
    need("EX217-12 md:" + tok, tok in md)
# EX217-13 桥检测路四点
need("EX217-13 toolname", '"export_probe"' in proto)
need("EX217-13 dispatch", 'case "export_probe"' in tools)
need("EX217-13 coverage", "tool:export_probe" in cover)
need("EX217-13 probe-diag", "EXPORT probe" in probe
     and "PdfMaker" in probe)
# EX217-14 公式面（SVG 门面 + 原码回落）
need("EX217-14 math", "MathJaxEngine" in inlines
     and "math-source" in inlines
     and "math-display" in inlines)
if problems:
    print("EX217 FAIL: " + "; ".join(problems))
    sys.exit(1)
print("EX217 OK")
PYEOF
)
if [ "$EX217OUT" = "EX217 OK" ]; then
  ok "EX217-1..14 导出保真（上下文六面/chrome/data: 内嵌/背景模式/卡面全集/行内+层级/字重两档/字号变量/五语 9 键/双栏/斜杠落点/桥检测路/公式双面）"
else
  bad "EX217 导出保真漂移：$EX217OUT"
fi

echo
if [ "$fail" = 0 ]; then echo "ALL PASS (incl [65][66][67][68][69][70][71][72][73][74][75][76][77][78][79][80][81][82][83][84][85][86][87][88][89][90][91][92][93][94][95][96][97][98][99][100][101][102][103][104][105][106][107][108][109][110][111][112][113][114][115][116][117][118][119][120][121][122][123][124][125][126][127][128][129][130][131][132][133][134][135][136][137][138][139][140][141][142][143][144][145][146][147][148][149][150][151][152][153][154][155][156][157][158][159][160][161][162][163][164][165][166][167][168][169][170][171][172][173][174][175][176][177][178][179][180][181][182][183][184][185][186][187][188][189][190][191][192][193][194][195][196][197][198][199][200][201][202][203][204][205][206][207][208][209][210][211][212][213][214][215][216][217])"; else echo "FAIL"; exit 1; fi
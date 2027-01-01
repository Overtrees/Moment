#!/usr/bin/env bash
# Sim CI 公共库（线 AB）：等待窗令牌单点 + 驱动/量测 helper。
# 令牌实测依据（docs/reports/v1.3.md）：
#   idb 派发停滞实证上界 113s（线 S）→ 派发预算 120s；
#   冷 daemon install 可超 300s（run 48773610107）→ install 总预算 600s；
#   冷启 ready 可超 60s（run 49744643164）→ ready 预算 120s。
# 景等待一律消费令牌或注册表 done_budget_s；静态门禁
# verify_ios.d/13-g268.sh 禁硬编码短窗。
SIM_DISPATCH_BUDGET=${SIM_DISPATCH_BUDGET:-120}
SIM_READY_BUDGET=${SIM_READY_BUDGET:-120}
SIM_SETTLE_BUDGET=${SIM_SETTLE_BUDGET:-180}
SIM_INSTALL_BUDGET=${SIM_INSTALL_BUDGET:-600}
SIM_REGISTRY=${SIM_REGISTRY:-scripts/sim_scenes.tsv}
# 派生子预算（硬编根治 B 路）：单次系统操作/截图/install
# 单试窗认令牌派生，不再散写字面秒数；数值与旧字面等价
# （派发 120 的 1/2、1/4，install 总预算 600 的 1/2）。
SIM_OP_BUDGET=${SIM_OP_BUDGET:-$((SIM_DISPATCH_BUDGET / 2))}
SIM_SHOT_BUDGET=${SIM_SHOT_BUDGET:-$((SIM_DISPATCH_BUDGET / 4))}
SIM_INSTALL_OP_BUDGET=${SIM_INSTALL_OP_BUDGET:-$((SIM_INSTALL_BUDGET / 2))}
# 等待窗分档令牌（硬编根治 C 路）：单次外部操作窗按语义
# 分档，数值与旧 bounded 字面逐项等价——证据截图/boot/
# hinge 常规操作认 SIM_OP_BUDGET 档（派发预算 1/2，
# 截图挂死 alarm 实证见 workflow 核心段注释）；
# terminate/privacy 快操作认 1/4 档；hinge 冷开合认
# 派发全档（短窗 alarm 杀开合实证 run 50216451236）。
SIM_QUICK_OP_BUDGET=${SIM_QUICK_OP_BUDGET:-$((SIM_DISPATCH_BUDGET / 4))}
SIM_EVIDENCE_SHOT_BUDGET=${SIM_EVIDENCE_SHOT_BUDGET:-$SIM_OP_BUDGET}
SIM_BOOT_BUDGET=${SIM_BOOT_BUDGET:-$SIM_OP_BUDGET}
SIM_HINGE_OP_BUDGET=${SIM_HINGE_OP_BUDGET:-$SIM_OP_BUDGET}
SIM_HINGE_OPEN_BUDGET=${SIM_HINGE_OPEN_BUDGET:-$SIM_DISPATCH_BUDGET}
# 轮询次数令牌：标记轮询节拍认 SIM_POLL_INTERVAL_S
# （现行主导节拍），窗口档次数认等待预算派生
# （次数=窗/节拍），预算随实测停滞上界调整时轮询窗
# 同比例缩放；数值与旧 seq 字面逐项等价（派发/落定/
# 靶发布/单操作/快操作/长相位/校验窗）。
SIM_POLL_INTERVAL_S=${SIM_POLL_INTERVAL_S:-2}
SIM_POLL_TRIES_DISPATCH=${SIM_POLL_TRIES_DISPATCH:-$((SIM_DISPATCH_BUDGET / SIM_POLL_INTERVAL_S))}
SIM_POLL_TRIES_SETTLE=${SIM_POLL_TRIES_SETTLE:-$((SIM_SETTLE_BUDGET / SIM_POLL_INTERVAL_S))}
SIM_POLL_TRIES_TARGET=${SIM_POLL_TRIES_TARGET:-$((SIM_SETTLE_BUDGET / 2 / SIM_POLL_INTERVAL_S))}
SIM_POLL_TRIES_OP=${SIM_POLL_TRIES_OP:-$((SIM_OP_BUDGET / SIM_POLL_INTERVAL_S))}
SIM_POLL_TRIES_QUICK=${SIM_POLL_TRIES_QUICK:-$((SIM_QUICK_OP_BUDGET / SIM_POLL_INTERVAL_S))}
SIM_POLL_TRIES_LONG=${SIM_POLL_TRIES_LONG:-$((SIM_INSTALL_OP_BUDGET / SIM_POLL_INTERVAL_S))}
SIM_POLL_TRIES_VERIFY=${SIM_POLL_TRIES_VERIFY:-$((SIM_DISPATCH_BUDGET / 3 / SIM_POLL_INTERVAL_S))}
# 动作重试/点按确认次数（经验档，单源登记）：确认窗
# 随驱动映射轮次分档（末轮映射给更长确认窗），数值与
# 旧 seq 字面逐项等价；调整须带 CI 实证改此单点。
SIM_ACK_TRIES_FORM=${SIM_ACK_TRIES_FORM:-3}
SIM_ACK_TRIES_FORM_FINAL=${SIM_ACK_TRIES_FORM_FINAL:-5}
SIM_ACK_TRIES_ROT=${SIM_ACK_TRIES_ROT:-4}
SIM_ACK_TRIES_ROT_FINAL=${SIM_ACK_TRIES_ROT_FINAL:-6}
SIM_ACK_TRIES_BACK=${SIM_ACK_TRIES_BACK:-6}
SIM_ACK_TRIES_MULTI=${SIM_ACK_TRIES_MULTI:-5}
SIM_ACK_TRIES_OPEN=${SIM_ACK_TRIES_OPEN:-10}
SIM_HOLD_TRIES=${SIM_HOLD_TRIES:-20}
SIM_RETAP_TRIES=${SIM_RETAP_TRIES:-5}
SIM_SCROLL_TRIES=${SIM_SCROLL_TRIES:-12}
SIM_SCROLL_BACK_TRIES=${SIM_SCROLL_BACK_TRIES:-6}
SIM_SUBPAGE_GATE_TRIES=${SIM_SUBPAGE_GATE_TRIES:-12}
# bgcolor 点按喂食上限：须覆盖景 done_budget（注册表
# 登记）+逐 tap 派发累积，DONE lines= 到达即 break，
# 上限只防景停滞时无限喂食；数值与旧 seq 字面等价。
SIM_TAP_FEED_TRIES=${SIM_TAP_FEED_TRIES:-600}
# 景检查名集单源（PASS 下限改集合恒等，硬编根治 C
# 路）：workflow 驱动与门禁两处认同一名集逐项在位，
# 不认计数下限；景增删检查须同步此名集（零 FAIL 与
# DONE 门仍在）。无名集/DONE 总数的景归协调缺口清单。
SIM_GRIDSWIPE_STAGES="rebound pin delete multi flick tapclose scrollclose mutex close3 overdrag"
SIM_LISTSWIPE_STAGES="longpress swipe-delete swipe-pin"
SIM_SLASH_HEAD_ACTS="quote callout codeBlock formula mathBlock heading1 todo bulletList table"
# 逐项在位判定：require_lines <file> <pattern...>
require_lines() { local f=$1; shift; local pat; for pat in "$@"; do grep -a -q "$pat" "$f" 2>/dev/null || { echo "MISSING-LINE file=$f pattern=$pat"; return 1; }; done; }
# DONE 总数恒等判定（硬编根治 F 路）：景侧 DONE 带
# fails/passes/checks 总数（E 路，计数谓词与 workflow
# 每景 P grep 逐字同义），判定认恒等不认 PASS 下限：
# P==passes、F==fails（调用方有 FAIL 计数时传第三参）、
# checks==passes+fails 且 checks>0。DONE 总数缺失/解析
# 失败显式红（DONE-TALLY-MISSING），不回落下限；既有
# FAIL grep 判定语义在调用方保留、本函数只替下限。
# 用法：done_tally_ok <file> <P> [F]
done_tally_ok() {
  local f=$1 p=$2 fc=${3:--} line fails passes checks
  line=$(grep -a -oE 'DONE .*fails=[0-9]+ passes=[0-9]+ checks=[0-9]+' "$f" 2>/dev/null | tail -1 || true)
  if [ -z "$line" ]; then echo "DONE-TALLY-MISSING file=$f P=$p"; return 1; fi
  fails=$(printf '%s' "$line" | sed -E 's/.*fails=([0-9]+) passes=[0-9]+ checks=[0-9]+.*/\1/')
  passes=$(printf '%s' "$line" | sed -E 's/.*fails=[0-9]+ passes=([0-9]+) checks=[0-9]+.*/\1/')
  checks=$(printf '%s' "$line" | sed -E 's/.*fails=[0-9]+ passes=[0-9]+ checks=([0-9]+).*/\1/')
  if [ "$p" != "$passes" ] || { [ "$fc" != "-" ] && [ "$fc" != "$fails" ]; } \
     || [ "$checks" != "$((passes + fails))" ] || [ "$checks" -le 0 ]; then
    echo "DONE-TALLY-MISMATCH file=$f P=$p F=$fc done-fails=$fails done-passes=$passes done-checks=$checks"
    return 1
  fi
  echo "DONE-TALLY-OK file=$f passes=$passes fails=$fails checks=$checks"
}
# 假覆盖根治通用门（一刀口径）：verdict=done 景若无专属
# 判读块，旧口径只认 DONE 在位即绿——零检查/全 FAIL 亦
# 绿，覆盖账虚报。通用门只认 DONE tally 恒等：fails=0、
# checks>0、passes=checks；tally 缺失/不恒等显式红
# （DONE-TALLY-GATE-FAIL），不回落 DONE 在位放行。
# 用法：done_tally_gate <file>
done_tally_gate() {
  local f=$1 line fails passes checks
  line=$(grep -a -oE 'DONE .*fails=[0-9]+ passes=[0-9]+ checks=[0-9]+' "$f" 2>/dev/null | tail -1 || true)
  if [ -z "$line" ]; then echo "DONE-TALLY-GATE-FAIL file=$f reason=tally-missing"; return 1; fi
  fails=$(printf '%s' "$line" | sed -E 's/.*fails=([0-9]+) passes=[0-9]+ checks=[0-9]+.*/\1/')
  passes=$(printf '%s' "$line" | sed -E 's/.*fails=[0-9]+ passes=([0-9]+) checks=[0-9]+.*/\1/')
  checks=$(printf '%s' "$line" | sed -E 's/.*fails=[0-9]+ passes=[0-9]+ checks=([0-9]+).*/\1/')
  if [ "$fails" != "0" ] || [ "$checks" -le 0 ] || [ "$passes" != "$checks" ]; then
    echo "DONE-TALLY-GATE-FAIL file=$f done-fails=$fails done-passes=$passes done-checks=$checks"
    return 1
  fi
  echo "DONE-TALLY-GATE-OK file=$f passes=$passes fails=$fails checks=$checks"
}
# tally 门名集单源（verify [280] 与注册表恒等锁）：无专属
# 判读块、判读只认 DONE tally 的景。L1 十三景 + L2/NL
# 十一景；bridge 景旧 DONE code=ok 判读保留，tally 门兜底
# 防零检查假绿（P>0 由 checks>0 与 passes=checks 保证，
# 景侧 tally 计数谓词与 PASS 行同源）。
SIM_TALLY_GATE_SCENES="atom-all audit-md-a audit-md-b audit-md-matrix md-full-types audit-md-slashseq first-line-quote existing-mix bridge-uitest-md-dual-state bridge-uitest-md-dual-state-cycles bridge-uitest-hashtag-pill bridge-uitest-enter-split bridge-scenario-selection-crossline bridge-scenario-multiselect-export next-attach next-search-kb audit-md-mix imgtext-sheet-kb atom-all-b audit-md-lift imgtext-sheet-kb-dark scheme-toggle-home scheme-toggle-settings scheme-toggle-subpage selfverify-editor-duoportrait"
# L1 专属判读豁免名集：其余 L1 非 core 景逐项在 workflow
# 有专属判读块（真触摸序列/像素/Diag 对账等强于 tally
# 的判据，DONE 形态各异不认 tally 恒等）。L1 非 core
# 全集 = tally 名集内 L1 十三 ∪ 本豁免集，两集不交，
# verify [280] 恒等锁；新 L1 非 core 景未登记任一集时
# workflow 通用门默认走 tally 判读、恒等锁先红促登记。
SIM_TALLY_EXEMPT_L1="kb-reveal-landscape bg-color-hold bg-pop-flush kb-slash-insert enter-caret caret-anchor caret-jump-head formula-caret linex-a linex-b linex-c1 linex-c2 atom-tap-real mark-tap-real wrap-tap-real md-mark-preview existing-block sel-pingpong slash-head mix-head-bold empty-note select-all-doc undo-blocks bridge-export-probe next-caret"

bounded() { local t=$1; shift; echo "+ bounded ${t}s $*"; perl -e 'alarm shift; exec @ARGV' "$t" "$@"; local rc=$?; echo "rc=$rc"; return $rc; }
T0=${T0:-$(date +%s)}
phase() { echo "== PHASE $1 elapsed=$(( $(date +%s) - T0 ))s =="; }

# 注册表查询：scene_budget <scene> 输出 done_budget_s（缺失回退 SIM_SETTLE_BUDGET 并登记）
scene_budget() {
  local b
  b=$(awk -F'\t' -v s="$1" '$1==s{print $4; exit}' "$SIM_REGISTRY" 2>/dev/null)
  if [ -z "$b" ]; then echo "REGISTRY-GAP scene=$1 budget-fallback=$SIM_SETTLE_BUDGET" >&2; b=$SIM_SETTLE_BUDGET; fi
  echo "$b"
}
scene_core() { awk -F'\t' -v s="$1" '$1==s{print $3; exit}' "$SIM_REGISTRY" 2>/dev/null; }
scene_quarantine() { awk -F'\t' -v s="$1" '$1==s{print $6; exit}' "$SIM_REGISTRY" 2>/dev/null; }
scene_verdict_kind() { awk -F'\t' -v s="$1" '$1==s{print $7; exit}' "$SIM_REGISTRY" 2>/dev/null; }
scene_level() { awk -F'\t' -v s="$1" '$1==s{print $8; exit}' "$SIM_REGISTRY" 2>/dev/null; }

# 判定门（线 BW，用户 2026-12-20 裁定）：判定结论只认 L1
# 全绿（注册表 level 列 L1 + core 烟雾景）；L2/L3/NL 红只
# 登记清单、不判红、不重跑、不挡合入与出包。逐景成败先
# 入账本，终局 l1_gate 统一判定；登记后归 WORKFLOW §4.6
# 假红登记册跟踪根治。
FAILURES_FILE=${FAILURES_FILE:-sim-scene-failures.txt}
scene_fail_record() { # scene reason
  echo "SCENE-FAIL scene=$1 level=$(scene_level "$1") reason=${2:-verdict-fail}"
  echo "$1 ${2:-verdict-fail}" >> "$FAILURES_FILE"
}
l1_gate() {
  [ -f "$FAILURES_FILE" ] || { echo "L1-GATE PASS（无景失败）"; return 0; }
  echo "== 景失败登记清单（判定门只认 L1 全绿）=="
  cat "$FAILURES_FILE"
  local bad=0 s r lv q qd today
  today=$(date +%F)
  while read -r s r; do
    lv=$(scene_level "$s")
    q=$(scene_quarantine "$s"); qd=${q##*:}
    # §4.6 已登记假红（quarantine 期限未到）：L1 景亦登记
    # 不判红，期限到未销账则恢复判红（登记册跟踪根治）。
    if [ -n "$q" ] && [ "$q" != "-" ] && [ ! "$qd" \< "$today" ]; then
      echo "L1-GATE REGISTERED scene=$s level=${lv:-?} quarantine=$q reason=${r}（§4.6 登记假红，期限内不判红）"
    elif [ "$lv" = "L1" ] || [ -z "$lv" ] || [ "$(scene_core "$s")" = "1" ]; then
      echo "L1-GATE RED scene=$s level=${lv:-REGISTRY-GAP} reason=$r"; bad=1
    else
      echo "L1-GATE REGISTERED scene=$s level=$lv reason=${r}（登记不判红、不重跑）"
    fi
  done < "$FAILURES_FILE"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    { echo "### 景失败登记（判定门只认 L1）"; sed 's/^/- /' "$FAILURES_FILE"; } >> "$GITHUB_STEP_SUMMARY"
  fi
  [ "$bad" = "1" ] && { echo "::error::L1 景失败，判定红"; return 1; }
  echo "L1-GATE PASS（L1 全绿，非 L1 红已登记）"
  return 0
}
# matrix 形态面全 NL：逐设备失败登记清单，判定不红。
MATRIX_FAILURES_FILE=${MATRIX_FAILURES_FILE:-sim-matrix-failures.txt}
matrix_fail_record() { # target reason
  echo "MATRIX-FAIL target=$1 reason=${2:-device-fail}"
  echo "$1 ${2:-device-fail}" >> "$MATRIX_FAILURES_FILE"
}
matrix_gate() {
  [ -f "$MATRIX_FAILURES_FILE" ] || { echo "MATRIX-GATE PASS（无形态失败）"; return 0; }
  echo "== matrix 形态失败登记清单（NL 面，登记不判红）=="
  cat "$MATRIX_FAILURES_FILE"
  if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    { echo "### matrix 形态失败登记（NL）"; sed 's/^/- /' "$MATRIX_FAILURES_FILE"; } >> "$GITHUB_STEP_SUMMARY"
  fi
  echo "MATRIX-GATE REGISTERED（判定门只认 L1，matrix 红登记不重跑）"
  return 0
}

# 场景落定条件等待：app 写 Documents/sim-ready.txt（场景名+时刻）
wait_ready() { # udid scene [timeout_s]
  local udid=$1 scene=$2 limit=${3:-$SIM_READY_BUDGET} start=$(date +%s) container ready
  container=$(xcrun simctl get_app_container "$udid" app.tiger4240.lychee1720 data 2>/dev/null || true)
  while [ $(( $(date +%s) - start )) -lt "$limit" ]; do
    ready=$(cat "$container/Documents/sim-ready.txt" 2>/dev/null || true)
    case "$ready" in "$scene "*) echo "ready $scene after $(( $(date +%s) - start ))s"; return 0;; esac
    sleep 0.5
  done
  echo "::error::场景 $scene 落定超时 ${limit}s（ready=${ready}）"; return 1
}
clear_ready() { # udid
  local container
  container=$(xcrun simctl get_app_container "$1" app.tiger4240.lychee1720 data 2>/dev/null || true)
  [ -n "$container" ] && rm -f "$container/Documents/sim-ready.txt" || true
}
# 量测文件 DONE 条件等待
wait_done() { # file timeout_s
  local start=$(date +%s)
  while [ $(( $(date +%s) - start )) -lt "$2" ]; do
    grep -q '^DONE' "$1" 2>/dev/null && { echo "done $1 after $(( $(date +%s) - start ))s"; return 0; }
    sleep 2
  done
  echo "::error::量测 $1 DONE 超时 $2s"; return 1
}
# 设备 booted 状态轮询（bootstatus -b 在此 runner 恒 alarm 142，
# 不可作硬门；simctl list 状态轮询可用）
wait_booted() { # udid
  local start=$(date +%s) st
  while [ $(( $(date +%s) - start )) -lt "$SIM_READY_BUDGET" ]; do
    st=$(xcrun simctl list devices 2>/dev/null | grep "$1" | grep -o 'Booted' | head -1)
    [ "$st" = "Booted" ] && { echo "booted $1 after $(( $(date +%s) - start ))s"; return 0; }
    sleep 2
  done
  echo "booted-wait timeout $1 (continue, install retries absorb)"
  return 0
}
# install：先 boot+等 Booted，再在总预算内重试（冷 daemon
# Missing bundle ID 由重试吸收；总预算耗尽硬失败不假绿）
install_app() { # udid
  phase "install-start"
  bounded "$SIM_OP_BUDGET" xcrun simctl boot "$1" || true
  wait_booted "$1"
  local start=$(date +%s) i=0
  while [ $(( $(date +%s) - start )) -lt "$SIM_INSTALL_BUDGET" ]; do
    i=$((i+1))
    if bounded "$SIM_INSTALL_OP_BUDGET" xcrun simctl install "$1" build-sim/Moment.app; then phase "install-done"; return 0; fi
    echo "install retry $i $1 elapsed=$(( $(date +%s) - start ))s"
    sleep 5
  done
  echo "::error::install 预算耗尽 ${SIM_INSTALL_BUDGET}s $1"; return 1
}
launch_app() { # udid scene
  bounded "$SIM_OP_BUDGET" xcrun simctl launch "$1" app.tiger4240.lychee1720 -momentScene "$2" && return 0
  echo "launch retry $2"
  xcrun simctl terminate "$1" app.tiger4240.lychee1720 || true
  bounded "$SIM_OP_BUDGET" xcrun simctl launch "$1" app.tiger4240.lychee1720 -momentScene "$2"
}
# orient 带重试与方向回读（#1220 matrix 实证：hinge orient 瞬态
# 失败被 || echo 吞掉，景在错误方向跑、GRID-COLS 误红产品）。
# 回读认截图像素宽高（横屏 w>h、竖屏 w<h），不认 hinge 自报；
# 3 次未达方向返回 1，调用方登记 INCONCLUSIVE 跳过该方向门禁。
orient_retry() { # udid landscape-left|portrait
  local udid=$1 want=$2 i dims w h
  for i in 1 2 3; do
    bounded "$SIM_OP_BUDGET" hinge -d "$udid" orient "$want" || true
    sleep 3
    w=""; h=""
    if bounded "$SIM_OP_BUDGET" xcrun simctl io "$udid" screenshot --display=1 /tmp/orient-check.png >/dev/null 2>&1; then
      dims=$(sips -g pixelWidth -g pixelHeight /tmp/orient-check.png 2>/dev/null)
      w=$(echo "$dims" | awk '/pixelWidth/{print $2}')
      h=$(echo "$dims" | awk '/pixelHeight/{print $2}')
      case "$want" in
        landscape*) [ -n "$w" ] && [ -n "$h" ] && [ "$w" -gt "$h" ] && { echo "orient $want verified ${w}x${h} try=$i"; return 0; } ;;
        portrait) [ -n "$w" ] && [ -n "$h" ] && [ "$w" -lt "$h" ] && { echo "orient $want verified ${w}x${h} try=$i"; return 0; } ;;
      esac
    fi
    echo "orient $want retry $i (dims=${w:-?}x${h:-?})"
  done
  echo "::error::orient $want 3 次未达方向（基础设施）"
  return 1
}
# 子页形态落定等待（#1223 matrix 实证：recycle 景 ready 固定
# settle 不等导航 push 与页头形态落定，截图读到过渡帧——
# 内联页头+内容未渲染，SUBPAGE-CENTER 误红产品；settings
# 同型靠扫描重试侥幸）。认 ChromeView onAppear 的 SUBPAGE
# 决策行：调用前记末行，等末行变化且 align 认期望形态
# （认末行内容不认行数：diag 文件轮转时行数会回落，行数
# 比较永不成立，50448028680 实证）；预算内未落定返回 1，
# 调用方登记 INCONCLUSIVE 跳过该页扫描门禁（verdict 只认
# 落定标记后状态，线 AB 口径）。
subpage_diag_last() { # udid
  local c
  c=$(xcrun simctl get_app_container "$1" app.tiger4240.lychee1720 data 2>/dev/null || true)
  [ -n "$c" ] || { echo ""; return; }
  grep -a "SUBPAGE tier=" "$c/Library/Application Support/diag/today.json" 2>/dev/null | tail -1 || true
}
# 子页视觉落定单拍（线 B 尾巴清理，folded 175.3 三候选
# 盲点整替）：截图面认决策行 win= 尺寸对账选面——先默认
# 面，尺寸不对（Duo 默认截图无 display 参数拍异面/失败，
# 折叠认 display=1、展开认 display=3，workflow shotarg
# 同口径）再逐 display 试拍，认尺寸与 win 逐值对上的面；
# 全面失败返回 1（未落定），绝不回落行稳定放行（旧口径
# 截图失败即 settled，Duo 上视觉门恒空转，175.3 过渡帧
# 直达扫描门 FAIL×12 实证）。
subpage_shot_win() { # udid file win
  local udid=$1 file=$2 win=$3 disp
  local pybin="${PYBIN:-/tmp/simvenv/bin/python3}"
  [ -x "$pybin" ] || pybin=python3
  rm -f "$file"
  if bounded "$SIM_SHOT_BUDGET" xcrun simctl io "$udid" screenshot "$file" >/dev/null 2>&1 \
     && "$pybin" scripts/shot_stable_scan.py --win-check "$file" "$win" >/dev/null; then
    echo "subpage shot face=default win=$win"; return 0
  fi
  for disp in 1 3; do
    rm -f "$file"
    if bounded "$SIM_SHOT_BUDGET" xcrun simctl io "$udid" screenshot --display="$disp" "$file" >/dev/null 2>&1 \
       && "$pybin" scripts/shot_stable_scan.py --win-check "$file" "$win" >/dev/null; then
      echo "subpage shot face=display$disp win=$win"; return 0
    fi
  done
  echo "subpage shot no face matches win=$win (not settled)"
  return 1
}
wait_subpage_align() { # udid align lastline pagepat
  # 落定认目标页（线 AB 落定门认目标页根治，#1329 实证）：
  # 二级路由景（bridge/diag 经 Advanced 中转）启动链上
  # Settings/Advanced 先后各记一行同 align 的 SUBPAGE
  # 行，旧口径认首个新行即落定，截图落在 push 过渡帧
  # （bridge 返回钮顶 174.0 vs 落定 188.0，SUBPAGE-
  # CENTER 误红）。新口径：新行须 align 认期望且 page=
  # 认目标页（pagepat 为 grep -E 模式，en 标题空格转
  # 下划线口径同产品 pageTag；CI 模拟器 locale=en）。
  # 视觉落定（线 B 整替）：行命中后双截图须同时满足
  # ①面尺寸与决策行 win= 对账（subpage_shot_win 选面，
  # 异面/失败不放行）②页头带像素稳定（shot_stable_scan
  # --win）③内容锚：稳定帧过 rail_center_scan auto
  # --subpage --expect（钮顶/钮心认产品令牌；冻结过渡
  # 帧像素自稳定但钮位错位，稳定性单独不算落定）。
  # 任一不满足继续等至落定预算耗尽返回 1，调用方登记
  # INCONCLUSIVE；产品真错位同走此路登记（matrix NL，
  # §4.6 跟踪），不冒充落定后扫描 FAIL 误判时序。
  local udid=$1 want=$2 prev=$3 pagepat=${4:-} start=$(date +%s) c line win
  c=$(xcrun simctl get_app_container "$udid" app.tiger4240.lychee1720 data 2>/dev/null || true)
  [ -n "$c" ] || return 1
  local pybin="${PYBIN:-/tmp/simvenv/bin/python3}"
  [ -x "$pybin" ] || pybin=python3
  while [ $(( $(date +%s) - start )) -lt "$SIM_SETTLE_BUDGET" ]; do
    line=$(grep -a "SUBPAGE tier=" "$c/Library/Application Support/diag/today.json" 2>/dev/null | tail -1 || true)
    if [ -n "$line" ] && [ "$line" != "$prev" ]; then
      case "$line" in *"align=${want}"*)
        if [ -z "$pagepat" ] || printf '%s' "$line" | grep -qE "page=${pagepat}( |$)"; then
          win=$(printf '%s' "$line" | sed -nE 's/.* win=([0-9]+x[0-9]+) .*/\1/p')
          if [ -z "$win" ]; then
            echo "subpage decision line missing win= (not settled): $line"
          elif subpage_shot_win "$udid" /tmp/subpage-stable-a.png "$win"; then
            sleep 2
            if subpage_shot_win "$udid" /tmp/subpage-stable-b.png "$win" \
               && "$pybin" scripts/shot_stable_scan.py /tmp/subpage-stable-a.png /tmp/subpage-stable-b.png --win "$win" \
               && "$pybin" scripts/rail_center_scan.py /tmp/subpage-stable-b.png auto --subpage --expect; then
              echo "subpage align=${want} page=${pagepat} settled after $(( $(date +%s) - start ))s"; return 0
            fi
            echo "subpage visual not settled (stable/anchor), keep waiting"
          fi
        fi;;
      esac
    fi
    sleep 2
  done
  echo "::error::subpage align=${want} page=${pagepat} 落定超时 ${SIM_SETTLE_BUDGET}s"
  return 1
}
# INCONCLUSIVE 登记（线 AB）：量测缺失/未落定/基础设施签名
# 判景侧无结论，不与产品 FAIL 同判。核心景 inconclusive
# 仍使整轮红（冒烟层必须有结论）；audit 景登记清单并在
# 汇总步点名，归假红登记册跟踪。
INCONCLUSIVE_FILE=${INCONCLUSIVE_FILE:-sim-inconclusive.txt}
scene_inconclusive() { # scene reason
  echo "SCENE-INCONCLUSIVE scene=$1 reason=$2 quarantine=$(scene_quarantine "$1")"
  echo "$1 $2" >> "$INCONCLUSIVE_FILE"
}
inconclusive_gate() {
  [ -f "$INCONCLUSIVE_FILE" ] || return 0
  echo "== INCONCLUSIVE 清单（景侧无结论，非产品红）=="
  cat "$INCONCLUSIVE_FILE"
  local core_bad=0 s r q qd today
  today=$(date +%F)
  while read -r s r; do
    q=$(scene_quarantine "$s"); qd=${q##*:}
    if [ -n "$q" ] && [ "$q" != "-" ] && [ ! "$qd" \< "$today" ]; then
      echo "INCONCLUSIVE-REGISTERED scene=$s quarantine=${q}（§4.6 登记假红，期限内不判红）"
    elif [ "$(scene_level "$s")" = "L1" ] || [ "$(scene_core "$s")" = "1" ]; then
      echo "INCONCLUSIVE-L1 scene=$s"; core_bad=1
    fi
  done < "$INCONCLUSIVE_FILE"
  [ "$core_bad" = "1" ] && { echo "::error::L1/核心景无结论，整轮判红"; return 1; }
  echo "INCONCLUSIVE 非 L1 景不判产品红（登记假红登记册跟踪）"
  return 0
}

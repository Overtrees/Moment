#!/usr/bin/env bash
# 按「改动点 + 联动消费方」跑冒烟/探针（日常默认入口）。
# 名称与路径映射以本脚本为真源；对照表见 TESTING.md「场景分流」。
# 用法：
#   bash tests/run_scenarios.sh --list
#   bash tests/run_scenarios.sh md-bistate
#   bash tests/run_scenarios.sh probe_md_bistate smoke-rustweb-w2
#   bash tests/run_scenarios.sh --from-diff
#   bash tests/run_scenarios.sh --live --from-diff --base origin/main
#   bash tests/run_scenarios.sh --dry-run editor
set -u
cd "$(dirname "$0")/.."
export PATH="$HOME/.cargo/bin:$PATH"

usage() {
  cat <<'EOF'
用法：bash tests/run_scenarios.sh [--live] [--build] [--dry-run] [--from-diff] [--base <rev>] <名称…>
      bash tests/run_scenarios.sh --list

日常只跑「改动点 + 联动消费方」，不要默认用 run_all_tests.sh 跑全套，
也不要因为改了某页一处就跑整个大场景（例如不要只改双态就跑整个 editor）。

名称可以是：切片（推荐）、套件文件名（如 probe_md_bistate）、或整面场景。
  --from-diff  按相对 --base 的改动文件自动选套件（默认 base=origin/main，否则 HEAD）
  --dry-run    只打印将跑的套件，不执行
  --live       打 https://canopies-moment.pages.dev/（不启本机服务）
  --build      先跑 rust/apps/web/build.sh（生产口径，默认 MOMENT_SQLITE=1）
  --list       列出切片、场景与套件
EOF
}

# 每行：名称|cargo 测试参数（可空）|套件
SCENES_DEF='
editor||smoke-rustweb-w2 smoke-rustweb-w3 smoke-rustweb-highlight smoke-rustweb-blocks smoke-rustweb-editor2 smoke-rustweb-wiki probe_md_bistate probe_run_host probe_slash_anchor probe_inline_paint probe_tag_derive probe_canvas_focus probe_undo_granularity probe_caret_fontscale probe_shortcuts probe_twocol_flow_span
title-drag||smoke-rustweb-tails probe_title_geom probe_title_dock probe_drag_sort probe_drag_pickup probe_lift_surface
list-cards||smoke-rustweb-list smoke-rustweb-tails probe_list_cards probe_card_menu probe_card_face_align probe_multiselect probe_longpress_feel probe_gestures probe_swipe_mouse probe_occupied_readonly probe_b_group probe_batch3 probe_delete_undo
persist|-p moment-web seed_|smoke-rustweb smoke-rustweb-export probe_idb_split probe_pin_guide probe_storage_mode probe_sqlite_default probe_demo_backfill_import probe_seed_placeholder probe_backup_fresh probe_recycle_bin probe_load_stock probe_state_resilience
shell||smoke-rustweb-misc probe_launch_readability probe_splash_replica probe_sw_update probe_rescue probe_page_transitions probe_root_dim probe_empty_states probe_bottom_slot_stack probe_undo_toast_safearea smoke-rustweb-visual probe_editor_bg_seam
media||probe_weather probe_music_cover probe_music_capsule probe_img_reserve probe_img_firstframe probe_lightbox_page probe_attachment_open probe_menu_attach probe_itc_fill
bridge||probe_bridge_input probe_bridge_kill
settings||smoke-rustweb-settings smoke-rustweb-i18n smoke-rustweb-visual probe_diag_ui probe_a11y probe_tap_targets probe_click_dead probe_secondary_text_aa probe_avatar_button probe_icon_unify
'

# 日常默认粒度：比场景更窄的切片
SLICES_DEF='
md-bistate||probe_md_bistate smoke-rustweb-w2 smoke-rustweb-w3
slash||probe_slash_anchor probe_long_url_typing smoke-rustweb-w2
wiki||smoke-rustweb-wiki probe_tag_derive
highlight||smoke-rustweb-highlight probe_inline_paint
blocks||smoke-rustweb-blocks
editor-input||smoke-rustweb-editor2 probe_run_host probe_undo_granularity probe_caret_fontscale probe_shortcuts probe_canvas_focus
twocol||probe_twocol_flow_span
title||probe_title_geom probe_title_dock
drag||smoke-rustweb-tails probe_drag_sort probe_drag_pickup probe_lift_surface
list||smoke-rustweb-list probe_list_cards probe_card_face_align probe_multiselect
card-menu||probe_card_menu
multiselect||probe_multiselect probe_batch3 probe_b_group
swipe||probe_gestures probe_swipe_mouse probe_delete_undo probe_occupied_readonly probe_longpress_feel
idb||probe_idb_split probe_storage_mode probe_sqlite_default probe_state_resilience
pin||probe_pin_guide
seed|-p moment-web seed_|probe_seed_placeholder probe_load_stock
backup||smoke-rustweb smoke-rustweb-export probe_backup_fresh probe_demo_backfill_import probe_recycle_bin
splash||probe_splash_replica probe_launch_readability
sw||probe_sw_update probe_rescue
chrome||smoke-rustweb-misc probe_page_transitions probe_root_dim probe_empty_states probe_bottom_slot_stack probe_undo_toast_safearea smoke-rustweb-visual probe_editor_bg_seam
weather||probe_weather
music||probe_music_cover probe_music_capsule
image||probe_img_reserve probe_img_firstframe probe_lightbox_page
attach||probe_attachment_open probe_menu_attach probe_itc_fill probe_attach_stream
i18n||smoke-rustweb-i18n
settings-page||smoke-rustweb-settings probe_diag_ui
a11y||probe_a11y probe_tap_targets probe_click_dead probe_secondary_text_aa
visual||smoke-rustweb-visual probe_avatar_button probe_icon_unify
'

# 路径前缀|cargo|套件|flag|说明
# flag: 空=按表选；wide=内核较宽已给紧默认；cross=跨层提示；docs/ios/skip=不跑浏览器
PATH_RULES='
rust/crates/core/src/md.rs|-p moment-core md|probe_md_bistate smoke-rustweb-w2 smoke-rustweb-w3 smoke-rustweb-highlight smoke-rustweb-blocks smoke-rustweb-wiki probe_tag_derive smoke-rustweb-export||md 解析：编辑双态 + 列表摘要/导出/Wiki/标签联动
rust/crates/core/src/wiki.rs|-p moment-core wiki|smoke-rustweb-wiki probe_tag_derive||wiki 链接/反链单源（A4 下沉）：目标提取/键归一/派生/指纹
rust/crates/core/src/inline_html.rs|-p moment-core inline_html|probe_inline_paint probe_md_bistate smoke-rustweb-highlight||行内 HTML 呈现
rust/crates/core/src/inline_editor.rs|-p moment-core inline_editor|probe_inline_paint probe_md_bistate||行内编辑
rust/crates/core/src/mathml.rs|-p moment-core mathml|probe_md_bistate smoke-rustweb-highlight||公式呈现
rust/crates/core/src/backup.rs|-p moment-core backup|smoke-rustweb smoke-rustweb-export probe_backup_fresh probe_demo_backfill_import||备份核心
rust/crates/core/src/backup_zip.rs|-p moment-core backup_zip|smoke-rustweb-export probe_backup_fresh||
rust/crates/core/src/zip_store.rs|-p moment-core zip_store|smoke-rustweb-export probe_backup_fresh||
rust/crates/core/src/merge.rs|-p moment-core merge|smoke-rustweb probe_demo_backfill_import||
rust/crates/core/src/migrate.rs|-p moment-core migrate|smoke-rustweb probe_demo_backfill_import||
rust/crates/core/src/escape.rs|-p moment-core escape|probe_md_bistate||
rust/crates/core/src/model.rs|-p moment-core model|probe_md_bistate smoke-rustweb-w2 smoke-rustweb||wide|core 模型，紧默认
rust/crates/core/tests/|-p moment-core||wide|core 单测夹具，默认只跑相关 cargo
rust/crates/core/|-p moment-core md|probe_md_bistate smoke-rustweb||wide|core 未单列文件
rust/crates/storage/|-p moment-storage|probe_idb_split probe_storage_mode probe_sqlite_default smoke-rustweb||存储层联动 persist
rust/apps/web/src/editor/title.rs||probe_title_geom probe_title_dock smoke-rustweb-tails||
rust/apps/web/src/editor/title_controller.rs||probe_title_geom probe_title_dock||
rust/apps/web/src/editor/hooks/slash.rs||probe_slash_anchor smoke-rustweb-w2||斜杠面板
rust/apps/web/src/editor/hooks/focus.rs||probe_canvas_focus||
rust/apps/web/src/editor/hooks/bridge_wire.rs||probe_bridge_input probe_bridge_kill||
rust/apps/web/src/editor/bridge.rs||probe_bridge_input probe_bridge_kill||
rust/apps/web/src/editor/hooks/cards_fx.rs||smoke-rustweb-list probe_list_cards probe_card_menu probe_card_face_align probe_multiselect||
rust/apps/web/src/editor/cards.rs||smoke-rustweb-list probe_list_cards probe_card_menu||
rust/apps/web/src/editor/hooks/columns.rs||probe_twocol_flow_span||
rust/apps/web/src/editor/columns.rs||probe_twocol_flow_span||
rust/apps/web/src/editor/hooks/overlay.rs||probe_slash_anchor probe_lift_surface probe_card_menu||浮层联动斜杠/拖拽/菜单
rust/apps/web/src/editor/hooks/scroll.rs||probe_canvas_focus||
rust/apps/web/src/editor/hooks/sheets_state.rs||smoke-rustweb-settings probe_diag_ui||
rust/apps/web/src/editor/sheets.rs||smoke-rustweb-settings||
rust/apps/web/src/editor/export.rs||smoke-rustweb-export probe_backup_fresh||
rust/apps/web/src/editor/ops.rs||probe_md_bistate smoke-rustweb-w2 smoke-rustweb-w3 probe_undo_granularity probe_run_host probe_shortcuts|wide|编辑 ops 内核，紧默认；面更宽请加切片
rust/apps/web/src/editor/dispatch.rs||probe_md_bistate smoke-rustweb-w2 probe_shortcuts probe_undo_granularity|wide|分发内核，紧默认
rust/apps/web/src/editor/render.rs||probe_md_bistate smoke-rustweb-highlight smoke-rustweb-blocks probe_inline_paint|wide|渲染内核，紧默认
rust/apps/web/src/editor/model.rs||probe_md_bistate smoke-rustweb-w2 probe_undo_granularity|wide|
rust/apps/web/src/editor/js/||probe_md_bistate smoke-rustweb-w2 probe_canvas_focus probe_undo_granularity|wide|编辑器 JS 内核，紧默认
rust/apps/web/src/editor/hooks/mod.rs||probe_md_bistate smoke-rustweb-w2|wide|
rust/apps/web/src/editor.rs||smoke-rustweb-w2 smoke-rustweb-editor2 probe_md_bistate probe_run_host probe_canvas_focus|wide|编辑页壳，紧默认
rust/apps/web/src/wiki.rs||smoke-rustweb-wiki probe_tag_derive||
rust/apps/web/src/list.rs||smoke-rustweb-list probe_list_cards probe_card_face_align probe_multiselect||
rust/apps/web/src/persist.rs|-p moment-web seed_|probe_idb_split probe_pin_guide probe_storage_mode probe_sqlite_default probe_state_resilience probe_tab_lock_release smoke-rustweb|wide|持久化内核，含重开/种子联动
rust/apps/web/src/idb.rs|-p moment-web seed_|probe_idb_split probe_storage_mode probe_sqlite_default probe_state_resilience||
rust/apps/web/src/tab_lock.rs|-p moment-web tab_lock|probe_tab_lock_release probe_occupied_readonly||多标签持有者仲裁与释放唤醒（Web Locks+广播）
rust/apps/web/src/occupied_snapshot.rs|-p moment-web occupied_snapshot|probe_occupied_readonly probe_occupied_snapshot_export||占用快照通道（持有者供 SQLite 真值）
rust/apps/web/src/backup.rs||smoke-rustweb-export probe_backup_fresh probe_demo_backfill_import probe_recycle_bin||
rust/apps/web/src/recycle.rs||probe_recycle_bin||
rust/apps/web/src/settings.rs||smoke-rustweb-settings probe_diag_ui probe_caret_fontscale||
rust/apps/web/src/diag.rs||probe_diag_ui||
rust/apps/web/src/i18n.rs||smoke-rustweb-i18n||
rust/apps/web/lang/||smoke-rustweb-i18n||
rust/apps/web/src/splash.rs||probe_splash_replica probe_launch_readability||
rust/apps/web/src/warmup.rs||probe_launch_readability probe_sw_update||
rust/apps/web/src/weather.rs||probe_weather||
rust/apps/web/src/share.rs||smoke-rustweb-misc||
rust/apps/web/src/imgzoom.rs||probe_lightbox_page probe_img_reserve||
rust/apps/web/src/imgsize.rs||probe_img_reserve probe_img_firstframe||
rust/apps/web/src/icons.rs||probe_icon_unify smoke-rustweb-visual||
rust/apps/web/src/failtoast.rs||smoke-rustweb-misc probe_icon_unify||
rust/crates/core/src/fmt.rs||smoke-rustweb-list||
rust/apps/web/src/timeutil.rs||smoke-rustweb-list||
rust/apps/web/src/blocks.rs||smoke-rustweb-blocks||
rust/apps/web/src/dualwatch.rs||probe_storage_mode probe_sqlite_default probe_state_resilience||
rust/apps/web/sw.js||probe_sw_update probe_rescue probe_launch_readability|cross|SW 跨层：若改更新策略，考虑全套
rust/apps/web/src/main.rs||smoke-rustweb-misc probe_page_transitions probe_root_dim|cross|入口壳跨层
rust/apps/web/styles/splash.css||probe_splash_replica probe_launch_readability||
rust/apps/web/styles/editor.css||probe_md_bistate probe_title_geom probe_editor_bg_seam smoke-rustweb-visual|wide|编辑样式较宽，紧默认
rust/apps/web/styles/panels.css||smoke-rustweb-settings probe_card_menu probe_slash_anchor||
rust/apps/web/styles/base.css||smoke-rustweb-visual probe_root_dim probe_tap_targets|wide|
rust/apps/web/styles/tokens.css||smoke-rustweb-visual probe_secondary_text_aa|cross|全局色板
rust/apps/web/build.sh|||cross|构建链，考虑 verify_rustweb / 生产构建
rust/apps/ios/|||ios|iOS 改动不走本脚本，请用 iOS 冒烟门
docs/|||docs|
CONTEXT.md|||docs|
TESTING.md|||docs|
DEVELOPMENT.md|||docs|
DESIGN.md|||docs|
ARCHITECTURE.md|||docs|
CHANGELOG.md|||docs|
PLATFORM.md|||docs|
README.md|||docs|
scripts/|||docs|
tests/run_scenarios.sh|||docs|
tests/run_all_tests.sh|||docs|
'

NAMES_DEF="$(printf '%s\n%s\n' "$SCENES_DEF" "$SLICES_DEF")"

name_cargo() {
  printf '%s\n' "$NAMES_DEF" | awk -F'|' -v s="$1" '$1==s {print $2; exit}'
}
name_suites() {
  printf '%s\n' "$NAMES_DEF" | awk -F'|' -v s="$1" '$1==s {print $3; exit}'
}
all_names_in() {
  printf '%s\n' "$1" | awk -F'|' 'NF && $1!="" {print $1}'
}

is_suite() {
  [ -f "tests/$1.mjs" ]
}

print_group() {
  local title="$1" def="$2" s cargo_args suites n
  echo "$title"
  for s in $(all_names_in "$def"); do
    cargo_args="$(printf '%s\n' "$def" | awk -F'|' -v x="$s" '$1==x {print $2; exit}')"
    suites="$(printf '%s\n' "$def" | awk -F'|' -v x="$s" '$1==x {print $3; exit}')"
    n=$(printf '%s\n' $suites | grep -c .)
    if [ -n "$cargo_args" ]; then
      echo "  $s  ($n 套 + cargo test $cargo_args)"
    else
      echo "  $s  ($n 套)"
    fi
    echo "      $suites"
  done
}

list_scenes() {
  echo "日常请优先点切片或套件名，或用 --from-diff。八个场景只在整面都动过时用。"
  echo
  print_group "切片：" "$SLICES_DEF"
  echo
  print_group "场景（整面）：" "$SCENES_DEF"
  echo
  echo "也可直接传套件名，如 probe_md_bistate、smoke-rustweb-w2。"
}

lookup_path_rule() {
  local f="$1"
  printf '%s\n' "$PATH_RULES" | awk -F'|' -v f="$f" '
 /^[[:space:]]*#/ || $1=="" {next}
    {
      p=$1
      ok=0
      if (f==p) ok=1
      else if (index(f, p)==1) {
        last=substr(p, length(p), 1)
        nextc=substr(f, length(p)+1, 1)
 if (last=="/" || nextc=="/") ok=1
      }
      if (ok && length(p)>=bestlen) { bestlen=length(p); best=$0 }
    }
    END { if (bestlen>0) print best }
  '
}

CARGO_JOBS=()
SUITES=()
NOTES=()

add_one_suite() {
  local t="$1" u already
  [ -z "$t" ] && return
  already=0
  for u in "${SUITES[@]+"${SUITES[@]}"}"; do
    [ "$u" = "$t" ] && already=1 && break
  done
  [ "$already" -eq 0 ] && SUITES+=("$t")
}

add_suites_str() {
  local t
  for t in $1; do
    add_one_suite "$t"
  done
}

add_cargo() {
  local job="$1" u already
  [ -z "$job" ] && return
  already=0
  for u in "${CARGO_JOBS[@]+"${CARGO_JOBS[@]}"}"; do
    [ "$u" = "$job" ] && already=1 && break
  done
  [ "$already" -eq 0 ] && CARGO_JOBS+=("$job")
}

add_note() {
  local n="$1" u
  for u in "${NOTES[@]+"${NOTES[@]}"}"; do
    [ "$u" = "$n" ] && return
  done
  NOTES+=("$n")
}

resolve_name() {
  local s="$1" suites cargo_args
  suites="$(name_suites "$s")"
  if [ -n "$suites" ]; then
    add_suites_str "$suites"
    add_cargo "$(name_cargo "$s")"
    return 0
  fi
  if is_suite "$s"; then
    add_one_suite "$s"
    return 0
  fi
  echo "未知名称：$s（用 --list 查看切片/场景，或直接传 tests/ 下的套件名）" >&2
  return 2
}

apply_path_rule() {
  local f="$1" rule prefix cargo suites flag why
  if [[ "$f" =~ ^tests/(probe_.*|smoke-.*)\.mjs$ ]]; then
    add_one_suite "$(basename "$f" .mjs)"
    add_note "改测试 $f → 只跑该套"
    return 0
  fi
  rule="$(lookup_path_rule "$f")"
  if [ -z "$rule" ]; then
    case "$f" in
      rust/apps/web/*|rust/crates/*|tests/*)
        add_note "未映射：$f（请显式点切片或套件）"
        ;;
      *)
        add_note "忽略：$f"
        ;;
    esac
    return 0
  fi
  prefix="$(printf '%s\n' "$rule" | awk -F'|' '{print $1}')"
  cargo="$(printf '%s\n' "$rule" | awk -F'|' '{print $2}')"
  suites="$(printf '%s\n' "$rule" | awk -F'|' '{print $3}')"
  flag="$(printf '%s\n' "$rule" | awk -F'|' '{print $4}')"
  why="$(printf '%s\n' "$rule" | awk -F'|' '{print $5}')"
  case "$flag" in
    docs)
      add_note "文档/工具：$f（不跑浏览器；需要时 bash scripts/verify_docs.sh）"
      ;;
    ios)
      add_note "iOS：$f（本脚本不跑；请用 rust/apps/ios/app/smoke_ios.sh 等 iOS 门）"
      ;;
    skip) ;;
    wide)
      add_cargo "$cargo"
      add_suites_str "$suites"
      add_note "宽文件 $f → 紧默认${why:+（$why）}；若改动面更宽请显式加切片"
      ;;
    cross)
      add_cargo "$cargo"
      add_suites_str "$suites"
      add_note "跨层 $f${why:+（$why）}；若动壳/SW/默认存储/编辑器架构，考虑对应胖场景或全套 run_all"
      ;;
    *)
      add_cargo "$cargo"
      add_suites_str "$suites"
      add_note "${f} → ${why:-$prefix}"
      ;;
  esac
}

collect_changed() {
  local base="$1"
  {
    git diff --name-only "$base"
    git diff --name-only --cached "$base"
    git ls-files --others --exclude-standard
  } | sed '/^$/d' | sort -u
}

LIVE=0
BUILD=0
DRY=0
FROM_DIFF=0
BASE_REV=""
NAMES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --live) LIVE=1 ;;
    --build) BUILD=1 ;;
    --dry-run) DRY=1 ;;
    --from-diff) FROM_DIFF=1 ;;
    --base)
      shift
      if [ $# -eq 0 ]; then
        echo "--base 需要一个 git 修订" >&2
        exit 2
      fi
      BASE_REV="$1"
      ;;
    --list) list_scenes; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; NAMES+=("$@"); break ;;
    -*)
      echo "未知选项：$1" >&2
      usage >&2
      exit 2
      ;;
    *) NAMES+=("$1") ;;
  esac
  shift
done

if [ "$FROM_DIFF" -eq 0 ] && [ ${#NAMES[@]} -eq 0 ]; then
  usage >&2
  exit 2
fi

if [ "$FROM_DIFF" -eq 1 ]; then
  if [ -z "$BASE_REV" ]; then
    if git rev-parse --verify --quiet origin/main >/dev/null; then
      BASE_REV=origin/main
    else
      BASE_REV=HEAD
    fi
  fi
  echo "按改动选套件（相对 $BASE_REV）："
  mapfile -t CHANGED < <(collect_changed "$BASE_REV")
 if [ ${#CHANGED[@]} -eq 0 ] || [ -z "${CHANGED[0]:-}" ]; then
    echo "  （无改动文件）"
  else
    for f in "${CHANGED[@]}"; do
      echo "  $f"
      apply_path_rule "$f"
    done
  fi
fi

for s in "${NAMES[@]+"${NAMES[@]}"}"; do
 resolve_name "$s" || exit 2
done

if [ ${#NOTES[@]} -gt 0 ]; then
  echo
  echo "映射说明："
  for n in "${NOTES[@]}"; do
    echo "  - $n"
  done
fi

echo
if [ ${#CARGO_JOBS[@]} -gt 0 ]; then
  echo "cargo：${CARGO_JOBS[*]}"
else
  echo "cargo：（无）"
fi
if [ ${#SUITES[@]} -gt 0 ]; then
  echo "套件：${SUITES[*]}"
else
  echo "套件：（无）"
fi

if [ ${#SUITES[@]} -eq 0 ] && [ ${#CARGO_JOBS[@]} -eq 0 ]; then
  if [ "$FROM_DIFF" -eq 1 ]; then
    echo
    echo "没有需要跑的浏览器套件或定向 cargo。文档改动请跑 bash scripts/verify_docs.sh。"
    exit 0
  fi
  echo "没有选到任何套件" >&2
  exit 2
fi

if [ "$DRY" -eq 1 ]; then
  echo
  echo "DRY RUN（未执行）"
  exit 0
fi

FAIL=0
step() { echo; echo "######## $1"; }

if [ "$BUILD" -eq 1 ]; then
  step "build web"
 bash rust/apps/web/build.sh || { echo "BUILD FAILED"; exit 1; }
fi

SERVE_PID=""
if [ ${#SUITES[@]} -eq 0 ]; then
  BASE=""
elif [ "$LIVE" -eq 1 ]; then
  BASE="https://canopies-moment.pages.dev/"
else
 if [ ! -d rust/apps/web/dist ] || [ ! -f rust/apps/web/dist/index.html ]; then
    echo "本机 dist 不存在。请先 bash rust/apps/web/build.sh，或加 --build。" >&2
    exit 1
  fi
  BASE="http://127.0.0.1:8096/"
  if curl -sf -o /dev/null --connect-timeout 1 --max-time 2 "$BASE"; then
    echo "复用已在 8096 的静态服务"
  else
    python3 tools/serve_headers.py rust/apps/web/dist 8096 >/tmp/moment-serve-scenarios.log 2>&1 &
    SERVE_PID=$!
    trap 'kill $SERVE_PID 2>/dev/null' EXIT
    for i in 1 2 3 4 5 6 7 8 9 10; do
      curl -sf -o /dev/null --connect-timeout 1 --max-time 2 "$BASE" && break
      sleep 0.2
    done
    if ! curl -sf -o /dev/null --connect-timeout 1 --max-time 2 "$BASE"; then
      echo "无法在 8096 拉起本机 dist 服务" >&2
      exit 1
    fi
  fi
fi

[ -n "${BASE:-}" ] && echo "BASE=$BASE"

for job in "${CARGO_JOBS[@]+"${CARGO_JOBS[@]}"}"; do
  # shellcheck disable=SC2086
  step "cargo test $job"
  # shellcheck disable=SC2086
  if (cd rust && cargo test $job); then
    echo "PASS cargo test $job"
  else
    echo "FAIL cargo test $job"
    FAIL=1
  fi
done

for t in "${SUITES[@]+"${SUITES[@]}"}"; do
  step "$t"
  out="/tmp/${t}.out"
  if node "tests/${t}.mjs" "$BASE" >"$out" 2>&1; then
    if [[ "$t" == probe_* ]]; then
      if grep -q "ALL PASS" "$out"; then
        tail -2 "$out"
        echo "PASS $t"
      else
        tail -5 "$out"
        echo "FAIL $t（未输出 ALL PASS）"
        FAIL=1
      fi
    else
      grep -E "^✗" "$out" && FAIL=1
 grep -qE "ERRORS: none" "$out" || echo "（$t 未输出 ERRORS: none）"
      tail -2 "$out"
      echo "PASS $t"
    fi
  else
    tail -5 "$out"
    echo "FAIL $t"
    FAIL=1
  fi
done

echo
if [ $FAIL -eq 0 ]; then
  echo "SCENES GREEN"
  exit 0
else
  echo "SOME SUITES FAILED"
  exit 1
fi

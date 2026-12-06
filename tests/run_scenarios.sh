#!/usr/bin/env bash
# 按消费面场景跑冒烟/探针（日常默认入口）。
# 套件名单以本脚本为真源；对照表见 TESTING.md「场景分流」。
# 用法：
#   bash tests/run_scenarios.sh --list
#   bash tests/run_scenarios.sh editor persist
#   bash tests/run_scenarios.sh --live editor
#   bash tests/run_scenarios.sh --build persist
set -u
cd "$(dirname "$0")/.."
export PATH="$HOME/.cargo/bin:$PATH"

usage() {
  cat <<'EOF'
用法：bash tests/run_scenarios.sh [--live] [--build] <场景…>
      bash tests/run_scenarios.sh --list

日常只跑改动消费面，不要默认用 run_all_tests.sh 跑全套。
  --live   打 https://canopies-moment.pages.dev/（不启本机服务）
  --build  先跑 rust/apps/web/build.sh（生产口径，默认 MOMENT_SQLITE=1）
  --list   列出场景与套件

场景：
  editor       编辑正文 / MD 双态
  title-drag   标题坞 / 拖拽画布
  list-cards   列表 / 卡片 / 多选
  persist      存储 / 种子 / 导入导出
  shell        启动 / 开屏 / 壳与过渡
  media        媒体 / 天气 / 附件
  bridge       桥接输入
  settings     设置 / 语言 / 诊断 / 视觉壳
EOF
}

# 每行：场景名|cargo 测试参数（可空）|套件（空格分隔，冒烟与探针混排，按 run_all 相近顺序）
SCENES_DEF='
editor||smoke-rustweb-w2 smoke-rustweb-w3 smoke-rustweb-highlight smoke-rustweb-blocks smoke-rustweb-editor2 smoke-rustweb-wiki probe_md_bistate probe_run_host probe_slash_anchor probe_inline_paint probe_tag_derive probe_canvas_focus probe_undo_granularity probe_shortcuts probe_twocol_flow_span
title-drag||smoke-rustweb-tails probe_title_geom probe_title_dock probe_drag_sort probe_drag_pickup probe_drag_handle probe_lift_surface
list-cards||smoke-rustweb-list smoke-rustweb-tails probe_list_cards probe_card_menu probe_card_face_align probe_selected_highlight probe_multiselect probe_ms_check_left probe_longpress_feel probe_gestures probe_swipe_mouse probe_occupied_readonly probe_b_group probe_batch3 probe_delete_undo
persist|-p moment-web seed_|smoke-rustweb smoke-rustweb-export probe_idb_split probe_pin_guide probe_storage_mode probe_demo_backfill_import probe_seed_placeholder probe_backup_fresh probe_recycle_bin probe_load_stock probe_state_resilience
shell||smoke-rustweb-misc probe_launch_readability probe_splash_replica probe_sw_update probe_rescue probe_page_transitions probe_root_dim probe_empty_states probe_bottom_slot_stack probe_undo_toast_safearea probe_banner_radius probe_editor_bg_seam
media||probe_weather probe_music_cover probe_music_capsule probe_img_reserve probe_img_firstframe probe_lightbox_page probe_attachment_open probe_menu_attach probe_itc_fill probe_svg_blob
bridge||probe_bridge_input probe_bridge_kill
settings||smoke-rustweb-settings smoke-rustweb-i18n smoke-rustweb-visual probe_diag_ui probe_a11y probe_tap_targets probe_click_dead probe_secondary_text_aa probe_avatar_button probe_icon_unify
'

scene_cargo() {
  printf '%s\n' "$SCENES_DEF" | awk -F'|' -v s="$1" '$1==s {print $2; exit}'
}
scene_suites() {
  printf '%s\n' "$SCENES_DEF" | awk -F'|' -v s="$1" '$1==s {print $3; exit}'
}
all_scene_names() {
  printf '%s\n' "$SCENES_DEF" | awk -F'|' 'NF && $1!="" {print $1}'
}

list_scenes() {
  echo "场景（套件真源：tests/run_scenarios.sh）："
  for s in $(all_scene_names); do
    cargo_args="$(scene_cargo "$s")"
    suites="$(scene_suites "$s")"
    n=$(printf '%s\n' $suites | grep -c .)
    if [ -n "$cargo_args" ]; then
      echo "  $s  ($n 套 + cargo test $cargo_args)"
    else
      echo "  $s  ($n 套)"
    fi
    echo "      $suites"
  done
}

LIVE=0
BUILD=0
SCENES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --live) LIVE=1 ;;
    --build) BUILD=1 ;;
    --list) list_scenes; exit 0 ;;
    -h|--help) usage; exit 0 ;;
    --) shift; SCENES+=("$@"); break ;;
    -*)
      echo "未知选项：$1" >&2
      usage >&2
      exit 2
      ;;
    *) SCENES+=("$1") ;;
  esac
  shift
done

if [ ${#SCENES[@]} -eq 0 ]; then
  usage >&2
  exit 2
fi

CARGO_JOBS=()
SUITES=()
for s in "${SCENES[@]}"; do
  suites="$(scene_suites "$s")"
  if [ -z "$suites" ]; then
    echo "未知场景：$s（用 --list 查看）" >&2
    exit 2
  fi
  cargo_args="$(scene_cargo "$s")"
  if [ -n "$cargo_args" ]; then
    CARGO_JOBS+=("$cargo_args")
  fi
  for t in $suites; do
    already=0
    for u in "${SUITES[@]+"${SUITES[@]}"}"; do
      [ "$u" = "$t" ] && already=1 && break
    done
    [ "$already" -eq 0 ] && SUITES+=("$t")
  done
done

FAIL=0
step() { echo; echo "######## $1"; }

if [ "$BUILD" -eq 1 ]; then
  step "build web"
  bash rust/apps/web/build.sh || { echo "BUILD FAILED"; exit 1; }
fi

SERVE_PID=""
if [ "$LIVE" -eq 1 ]; then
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

echo "BASE=$BASE"
echo "场景：${SCENES[*]}"
echo "套件：${SUITES[*]}"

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

for t in "${SUITES[@]}"; do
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
  echo "SCENES GREEN: ${SCENES[*]}"
  exit 0
else
  echo "SOME SUITES FAILED: ${SCENES[*]}"
  exit 1
fi

#!/usr/bin/env bash
# iOS 日常测试定向入口：按「改动点 + 联动消费方」列出
# 本机该跑什么、推送前该跑什么、真机 MCP 测试桥该跑什么。
# 名称与路径映射以本脚本为真源；对照见 TESTING.md「桥景」
# 与 docs/WORKFLOW.md 3.3 / 5.4 / 8.6。
#
# 诊断日志（diag_tail / 覆盖普查）是定位取证，不是冒烟入口，
# 本脚本不把它当测试场景。跑桥景时可用 Diag 判读，但是证据。
#
# 用法：
#   bash tests/run_ios_scenarios.sh --list
#   bash tests/run_ios_scenarios.sh md-bistate
#   bash tests/run_ios_scenarios.sh --from-diff
#   bash tests/run_ios_scenarios.sh --dry-run --from-diff
#   bash tests/run_ios_scenarios.sh --cargo seed
set -u
cd "$(dirname "$0")/.."
export PATH="$HOME/.cargo/bin:$PATH"

usage() {
  cat <<'EOF'
用法：bash tests/run_ios_scenarios.sh [--from-diff] [--base <rev>] [--dry-run] [--cargo] [--static] <切片…>
      bash tests/run_ios_scenarios.sh --list

按「改动点 + 联动消费方」分流，不要因为改了编辑页一处就跑
smoke_ios.sh 全套，也不要日常在真机跑 export_probe 全项。

  --from-diff  按相对 --base 的改动文件自动选切片（默认 origin/main，否则 HEAD）
  --dry-run    只打印计划（默认也只打印真机桥命令，不向设备发调用）
  --cargo      执行本批建议的 cargo test（须在本机 rust 工具链可用时）
  --static     执行 verify_ios_static.sh 全段（默认不跑；合流前请用 merge gate）
  --list       列出切片与对应真机桥景

三层口径：
  落码后（本机）：相关 cargo，不构建 ipa，不跑 smoke_ios.sh，
                  不跑全量 verify_ios.sh（无新产物时 [5] 等本就会红）。
  推送前：文档门 + 本批定向项。这不是出包门。
  出包前 / 合流前：合流跑 verify_ios_merge_gate.sh；出包跑 smoke_ios.sh（默认契约+本批相关）。
  真机（MCP 测试桥）：App 须前台。点相关 uitest / scenarios；
                  导出面改动才跑 export_probe（按 html/md/pdf 面，全项归装机后 8.6）。
EOF
}

# 切片|cargo|uitest 景（空格）|scenarios 景|export 提示（空或 html/md/pdf/all）
SLICES_DEF='
md-bistate|-p moment-core md|md_dual_state md_dual_state_cycles||
slash||md_dual_state_cycles||
hashtag||hashtag_pill_roundtrip||
blocks||block_type_matrix math_render_roundtrip math_capture_probe||
editor-input||enter_split editor_body_tap_focus undo_redo_roundtrip done_capsule_cycle editor_session|editor_selection_crossline|
title||title_capsule_reedit title_capsule_reedit_compact title_caret_assert title_commit_escape title_center_geometry||
drag||drag_pickup_statemachine drag_cross_column|drag_semantic_reorder drag_trace_review|
list||home_search_cycle home_surface_roundtrip home_card_tags home_card_tagonly avatar_longpress_gate|create_transition|
card-menu||home_list_actions card_edit_chrome_lifecycle card_edit_chrome_gallery||
multiselect||home_list_actions|multiselect_export multiselect_delete|
swipe||home_row_delete_sync|delete_restore_roundtrip delete_burst_roundtrip|
seed|-p moment-web seed_|seed_placeholder_roundtrip||
persist|-p moment-core model||persist_snapshot_isolation|
backup||seed_placeholder_roundtrip|snapshot_restore_drill snapshot_pending_window_restore snapshot_deleted_rows_restore|all
recycle||home_row_delete_sync|recycle_bin_roundtrip attachment_gc_roundtrip delete_restore_roundtrip|
export|||multiselect_export|all
weather|| |weather_settings_flow weather_lang_roundtrip|
image||image_block_seated_load image_page_open image_page_open_cards image_reentry_cache_direct image_bigset_pin_direct image_area_tap_matrix gallery_items_follow gallery_add_append cover_bucket_direct media_content_convergence||
bg||bg_transition_flash bg_sheet_remove_refresh bg_first_entry_flash|bg_apply_instant|
attach||gallery_add_append attach_store|attachment_gc_roundtrip|
settings||settings_surface_roundtrip|language_roundtrip|
ops|| |ops_convergence ops_command_drill safe_mode_drill cache_clear_drill|
perf|| |home_scroll_perf|
bridge|| |ops_convergence|
release-e2e||md_dual_state md_dual_state_cycles hashtag_pill_roundtrip enter_split|editor_selection_crossline|all
'

slice_field() {
  printf '%s\n' "$SLICES_DEF" | awk -F'|' -v s="$1" -v n="$2" '$1==s {print $n; exit}'
}
all_slices() {
  printf '%s\n' "$SLICES_DEF" | awk -F'|' 'NF && $1!="" {print $1}'
}

list_slices() {
  cat <<'EOF'
日常请点切片或用 --from-diff，不要默认跑 smoke_ios.sh。
八个 Web 场景的对应面在此用更细切片；release-e2e 只在装机后收口用。
slash_menu_flow 已由 md_dual_state / md_dual_state_cycles 代替，不再点名。
诊断日志覆盖不是本入口的测试面。

切片（真机列的是 MCP 测试桥：uitest / scenarios / export_probe）：
EOF
  local s cargo uit scen exp
  for s in $(all_slices); do
    cargo="$(slice_field "$s" 2)"
    uit="$(slice_field "$s" 3)"
    scen="$(slice_field "$s" 4)"
    exp="$(slice_field "$s" 5)"
    printf '  %s\n' "$s"
    [ -n "$cargo" ] && echo "      本机 cargo: cargo test $cargo"
    [ -n "$uit" ] && echo "      真机 uitest: $uit"
    [ -n "$scen" ] && echo "      真机 scenarios: $scen"
    if [ "$exp" = "all" ]; then
      echo "      真机 export_probe：装机后全项；日常若只动一面可按 html/md/pdf 收窄"
    elif [ -n "$exp" ]; then
      echo "      真机 export_probe 面：$exp"
    fi
  done
}

# 路径前缀|切片名（空格）|flag|说明
# flag: docs / ios-tool / web / skip
PATH_RULES='
rust/crates/core/src/md.rs|md-bistate blocks||
rust/crates/core/src/mathml.rs|blocks||
rust/crates/core/src/backup.rs|backup export||
rust/crates/core/src/backup_zip.rs|backup export||
rust/crates/core/src/zip_store.rs|backup||
rust/crates/core/src/migrate.rs|backup||
rust/crates/core/src/merge.rs|backup||
rust/crates/core/src/model.rs|persist md-bistate||
rust/crates/ffi/|persist||ffi 改动须重生 bindings，出包前走 smoke 第 2/4 阶与 verify [6]
rust/apps/web/|web|web|Web 改动请用 tests/run_scenarios.sh
rust/apps/ios/app/MomentEditorModelMd.swift|md-bistate||
rust/apps/ios/app/MomentMdViews.swift|md-bistate||
rust/apps/ios/app/MomentMdBlockViews.swift|md-bistate blocks||
rust/apps/ios/app/MomentBridgeUITestMdDualState.swift|md-bistate||
rust/apps/ios/app/MomentBridgeUITestMdDualStateCycles.swift|md-bistate||
rust/apps/ios/app/MomentEditorModelSlash.swift|slash md-bistate||
rust/apps/ios/app/MomentEditorModelSlashCmds.swift|slash||
rust/apps/ios/app/MomentEditorModelSlashDetect.swift|slash||
rust/apps/ios/app/MomentBridgeUITestSlash.swift|slash||
rust/apps/ios/app/MomentEditorHashtag.swift|hashtag||
rust/apps/ios/app/MomentBridgeUITestHashtag.swift|hashtag||
rust/apps/ios/app/MomentBlockKind.swift|blocks||
rust/apps/ios/app/MomentBlockViews.swift|blocks||
rust/apps/ios/app/MomentBridgeUITestBlocks.swift|blocks||
rust/apps/ios/app/MomentMathEngine.swift|blocks||
rust/apps/ios/app/MomentMathViews.swift|blocks||
rust/apps/ios/app/MomentBridgeUITestMath.swift|blocks||
rust/apps/ios/app/MomentBridgeUITestMathSteps.swift|blocks||
rust/apps/ios/app/MomentBridgeUITestEnterSplit.swift|editor-input||
rust/apps/ios/app/MomentBridgeUITestTapFocus.swift|editor-input||
rust/apps/ios/app/MomentUndo.swift|editor-input||
rust/apps/ios/app/MomentBridgeUITestUndoTail.swift|editor-input||
rust/apps/ios/app/MomentEditorText.swift|editor-input||
rust/apps/ios/app/MomentEditorTextView.swift|editor-input||
rust/apps/ios/app/MomentEditorView.swift|editor-input md-bistate||
rust/apps/ios/app/MomentEditorHeader.swift|title||
rust/apps/ios/app/MomentBridgeUITestTitle.swift|title||
rust/apps/ios/app/MomentDrag.swift|drag||
rust/apps/ios/app/MomentDragTarget.swift|drag||
rust/apps/ios/app/MomentEditorBlockRowDrag.swift|drag||
rust/apps/ios/app/MomentEditorModelDragExport.swift|drag export||
rust/apps/ios/app/MomentBridgeUITestDragCross.swift|drag||
rust/apps/ios/app/MomentHome.swift|list||
rust/apps/ios/app/MomentHomeRows.swift|list||
rust/apps/ios/app/MomentHomeListRows.swift|list||
rust/apps/ios/app/MomentHomeGrid.swift|list||
rust/apps/ios/app/MomentHomeDerive.swift|list||
rust/apps/ios/app/MomentHomeHeader.swift|list||
rust/apps/ios/app/MomentBridgeUITestHome.swift|list||
rust/apps/ios/app/MomentBridgeUITestHomeActions.swift|list swipe card-menu||
rust/apps/ios/app/MomentHomeMultiSelect.swift|multiselect||
rust/apps/ios/app/MomentBridgeScenariosWriteSelect.swift|multiselect||
rust/apps/ios/app/MomentLibrarySeed.swift|seed||
rust/apps/ios/app/MomentLibraryPersist.swift|persist||
rust/apps/ios/app/MomentLibrary.swift|persist list||
rust/apps/ios/app/MomentLibraryBackup.swift|backup export||
rust/apps/ios/app/MomentLibraryDeletion.swift|recycle swipe||
rust/apps/ios/app/MomentRecycleBin.swift|recycle||
rust/apps/ios/app/MomentPendingDeletion.swift|recycle||
rust/apps/ios/app/MomentBridgeScenariosWriteRecycle.swift|recycle||
rust/apps/ios/app/MomentBridgeScenariosRestore.swift|backup||
rust/apps/ios/app/MomentBridgeScenariosSnapshot.swift|backup||
rust/apps/ios/app/MomentExportMarkdown.swift|export||
rust/apps/ios/app/MomentExportHtml.swift|export||
rust/apps/ios/app/MomentExportPdf.swift|export||
rust/apps/ios/app/MomentExportPdfDraw.swift|export||
rust/apps/ios/app/MomentExportPdfDrawBlocks.swift|export||
rust/apps/ios/app/MomentExportChrome.swift|export||
rust/apps/ios/app/MomentExportBlocks.swift|export||
rust/apps/ios/app/MomentExportInlines.swift|export||
rust/apps/ios/app/MomentExportStyles.swift|export||
rust/apps/ios/app/MomentExportContext.swift|export||
rust/apps/ios/app/MomentExportFiles.swift|export||
rust/apps/ios/app/MomentBridgeExportProbe.swift|export||
rust/apps/ios/app/MomentBridgeExportProbePdf.swift|export||
rust/apps/ios/app/MomentBridgeExportProbePixel.swift|export||
rust/apps/ios/app/MomentBridgeExportProbeBg.swift|export||
rust/apps/ios/app/MomentBridgeExportProbeFixture.swift|export||
rust/apps/ios/app/MomentMultiExportCore.swift|export multiselect||
rust/apps/ios/app/MomentWeather.swift|weather||
rust/apps/ios/app/MomentSettingsWeather.swift|weather||
rust/apps/ios/app/MomentImagePage.swift|image||
rust/apps/ios/app/MomentImageViews.swift|image||
rust/apps/ios/app/MomentImageLoad.swift|image||
rust/apps/ios/app/MomentImageLoader.swift|image||
rust/apps/ios/app/MomentImageFace.swift|image||
rust/apps/ios/app/MomentBridgeUITestImage.swift|image||
rust/apps/ios/app/MomentBridgeUITestGallery.swift|image attach||
rust/apps/ios/app/MomentBridgeUITestCover.swift|image||
rust/apps/ios/app/MomentBridgeUITestCoverBucket.swift|image||
rust/apps/ios/app/MomentMediaDecode.swift|image||
rust/apps/ios/app/MomentMediaPin.swift|image||
rust/apps/ios/app/MomentMediaBg.swift|bg||
rust/apps/ios/app/MomentMemoBackground.swift|bg||
rust/apps/ios/app/MomentBridgeUITestBg.swift|bg||
rust/apps/ios/app/MomentBridgeUITestBgSheet.swift|bg||
rust/apps/ios/app/MomentSettings.swift|settings||
rust/apps/ios/app/MomentSettingsLanguage.swift|settings||
rust/apps/ios/app/MomentSettingsBackup.swift|backup settings||
rust/apps/ios/app/MomentSettingsAdvanced.swift|settings||
rust/apps/ios/app/MomentSettingsGestures.swift|settings||
rust/apps/ios/app/MomentLang.swift|settings||
rust/apps/ios/app/MomentBridgeScenariosLang.swift|settings||
rust/apps/ios/app/MomentBridgeUITestSettings.swift|settings||
rust/apps/ios/app/MomentBridgeUITestSettingsRoutes.swift|settings||
rust/apps/ios/app/MomentOps.swift|ops||
rust/apps/ios/app/MomentRescue.swift|ops||
rust/apps/ios/app/MomentBridgeOps.swift|ops||
rust/apps/ios/app/MomentBridgeOpsCommand.swift|ops||
rust/apps/ios/app/MomentBridgeScenariosOps.swift|ops||
rust/apps/ios/app/MomentLaunch.swift|ops||
rust/apps/ios/app/MomentSplash.swift|ops||
rust/apps/ios/app/MomentHomePerf.swift|perf||
rust/apps/ios/app/MomentHomeScroll.swift|perf list||
rust/apps/ios/app/MomentBridgeScenariosPerf.swift|perf||
rust/apps/ios/app/MomentBridge.swift|bridge||
rust/apps/ios/app/MomentBridgeTools.swift|bridge||
rust/apps/ios/app/MomentBridgeProtocol.swift|bridge||
rust/apps/ios/app/MomentBridgeTransport.swift|bridge||
rust/apps/ios/app/MomentBridgeUITestDriver.swift|bridge||
rust/apps/ios/app/verify_ios.sh||ios-tool|断言脚本本身：合流前跑 merge gate，不要当日常冒烟
rust/apps/ios/app/verify_ios.d/||ios-tool|同上
rust/apps/ios/app/verify_ios_static.sh||ios-tool|同上
rust/apps/ios/app/verify_ios_merge_gate.sh||ios-tool|同上
rust/apps/ios/app/smoke_ios.sh||ios-tool|出包门脚本：改它本身算出包棵切，应用 --full
rust/apps/ios/app/verify_ios_select.sh||ios-tool|出包按组薄封装，改它算出包棵切
rust/apps/ios/app/MomentDiag.swift||ios-tool|诊断取证面，不是冒烟场景
rust/apps/ios/app/MomentDiagCoverage.swift||ios-tool|诊断覆盖普查（DC181）随静态段/合流门，不是冒烟场景
rust/apps/ios/app/MomentDiagView.swift||ios-tool|同上
docs/| |docs|
TESTING.md| |docs|
DEVELOPMENT.md| |docs|
CONTEXT.md| |docs|
CHANGELOG.md| |docs|
DESIGN.md| |docs|
ARCHITECTURE.md| |docs|
PLATFORM.md| |docs|
README.md| |docs|
scripts/| |docs|
tests/run_ios_scenarios.sh| |docs|
tests/run_scenarios.sh| |docs|
tests/run_all_tests.sh| |docs|
'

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
UITESTS=()
SCENARIOS=()
EXPORT_FACES=()
SLICES_SEL=()
NOTES=()

add_unique() {
  local -n arr=$1
  local v="$2" u
  [ -z "$v" ] && return
  for u in "${arr[@]+"${arr[@]}"}"; do
    [ "$u" = "$v" ] && return
  done
  arr+=("$v")
}

add_note() {
  add_unique NOTES "$1"
}

merge_slice() {
  local s="$1" cargo uit scen exp t
  if [ -z "$(slice_field "$s" 1)" ] && [ -z "$(slice_field "$s" 3)$(slice_field "$s" 4)$(slice_field "$s" 5)" ]; then
    # empty slice name check: slice_field 1 is the name if exists
    :
  fi
  if ! printf '%s\n' "$(all_slices)" | grep -qx "$s"; then
    echo "未知切片：$s（用 --list 查看）" >&2
    return 2
  fi
  add_unique SLICES_SEL "$s"
  cargo="$(slice_field "$s" 2)"
  [ -n "$cargo" ] && add_unique CARGO_JOBS "$cargo"
  for t in $(slice_field "$s" 3); do
    add_unique UITESTS "$t"
  done
  for t in $(slice_field "$s" 4); do
    add_unique SCENARIOS "$t"
  done
  exp="$(slice_field "$s" 5)"
  [ -n "$exp" ] && add_unique EXPORT_FACES "$exp"
  return 0
}

apply_path_rule() {
  local f="$1" rule slices flag why s
  rule="$(lookup_path_rule "$f")"
  if [ -z "$rule" ]; then
    case "$f" in
      rust/apps/ios/*)
        add_note "未映射：$f（请显式点切片）"
        ;;
      rust/apps/web/*|tests/smoke-*|tests/probe_*)
        add_note "Web 文件 $f：请用 bash tests/run_scenarios.sh --from-diff"
        ;;
      *)
        add_note "忽略：$f"
        ;;
    esac
    return 0
  fi
  slices="$(printf '%s\n' "$rule" | awk -F'|' '{print $2}')"
  flag="$(printf '%s\n' "$rule" | awk -F'|' '{print $3}')"
  why="$(printf '%s\n' "$rule" | awk -F'|' '{print $4}')"
  case "$flag" in
    docs)
      add_note "文档/工具：$f（不跑 iOS 冒烟；需要时 bash scripts/verify_docs.sh）"
      ;;
    ios-tool)
      add_note "${why:-工具面}：$f"
      ;;
    web)
      add_note "Web 改动 $f：请用 tests/run_scenarios.sh"
      ;;
    *)
      add_note "$f → ${slices:-（无切片）}${why:+；$why}"
      for s in $slices; do
        merge_slice "$s" || return 2
      done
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

print_plan() {
  echo
  echo "======== 落码后（本机）========"
  echo "不构建 ipa，不跑 smoke_ios.sh，不跑全量 verify_ios.sh。"
  if [ ${#CARGO_JOBS[@]} -gt 0 ]; then
    echo "相关 cargo："
    local job
    for job in "${CARGO_JOBS[@]}"; do
      echo "  (cd rust && cargo test $job)"
    done
  else
    echo "相关 cargo：无（未改 Rust 核心/种子面，或请显式加 --cargo 切片）"
  fi
  echo "收官时仍做改动 Swift 的真类型检（R23）。新呈现面登记走合流门，不必当日常冒烟。"

  echo
  echo "======== 推送前 ========"
  echo "文档若有改动：bash scripts/verify_docs.sh"
  echo "再跑上面的本批定向 cargo。这不是出包门，不要为此跑 smoke_ios.sh。"

  echo
  echo "======== 出包前 / 合流前（本脚本默认不执行）========"
  echo "合流：bash rust/apps/ios/app/verify_ios_merge_gate.sh"
  echo "出包：bash rust/apps/ios/app/smoke_ios.sh（默认契约+本批相关；--full/棵切才全量）"

  echo
  echo "======== 真机（MCP 测试桥，App 须前台）========"
  if [ ${#UITESTS[@]} -eq 0 ] && [ ${#SCENARIOS[@]} -eq 0 ] && [ ${#EXPORT_FACES[@]} -eq 0 ]; then
    echo "没有选出桥景。可用 --list 点切片，或 --from-diff。"
  else
    echo "调用前先 bridge_status。UITest 与 scenarios 结果通道勿混。"
    echo "client 例：python3 <moment-bridge>/bin/client.py call-tool --name <工具> --arguments-file <json>"
    if [ ${#UITESTS[@]} -gt 0 ]; then
      echo
      echo "UITest（uitest_run dryRun 取 60 秒 actionToken → 带 token 实跑 → uitest_get_result）："
      local u
      for u in "${UITESTS[@]}"; do
        echo "  - $u"
      done
    fi
    if [ ${#SCENARIOS[@]} -gt 0 ]; then
      echo
      echo "scenarios（scenarios_run → scenarios_get_result）："
      local s
      for s in "${SCENARIOS[@]}"; do
        echo "  - $s"
        if [ "$s" = "snapshot_restore_drill" ] || [ "$s" = "snapshot_pending_window_restore" ] || [ "$s" = "snapshot_deleted_rows_restore" ]; then
          echo "    （恢复类须 armRestore: true 才真正恢复）"
        fi
      done
    fi
    if [ ${#EXPORT_FACES[@]} -gt 0 ]; then
      echo
      if printf '%s\n' "${EXPORT_FACES[@]}" | grep -qx all; then
        if printf '%s\n' "${SLICES_SEL[@]+"${SLICES_SEL[@]}"}" | grep -qx release-e2e; then
          echo "export_probe：装机后全项（现行 127 项），并先在桥上打开编辑页。"
        else
          echo "export_probe：导出面有改动。日常按 html / md / pdf 收窄；全项只在装机后收口（WORKFLOW 8.6）。"
        fi
      else
        echo "export_probe 面：${EXPORT_FACES[*]}（全项只在装机后）"
      fi
    fi
    echo
    echo "体感、光标、视觉、崩溃、拼音组合输入仍须真机终判，不在桥景里自动完成。"
    echo "Diag 可用于判读桥景对错，但不是要跑的一类测试。"
  fi
}

FROM_DIFF=0
DRY=0
DO_CARGO=0
DO_STATIC=0
BASE_REV=""
NAMES=()
while [ $# -gt 0 ]; do
  case "$1" in
    --from-diff) FROM_DIFF=1 ;;
    --dry-run) DRY=1 ;;
    --cargo) DO_CARGO=1 ;;
    --static) DO_STATIC=1 ;;
    --base)
      shift
      if [ $# -eq 0 ]; then
        echo "--base 需要一个 git 修订" >&2
        exit 2
      fi
      BASE_REV="$1"
      ;;
    --list) list_slices; exit 0 ;;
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
  echo "按改动选切片（相对 $BASE_REV）："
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
  merge_slice "$s" || exit 2
done

if [ ${#NOTES[@]} -gt 0 ]; then
  echo
  echo "映射说明："
  local_n=
  for local_n in "${NOTES[@]}"; do
    echo "  - $local_n"
  done
fi

if [ ${#SLICES_SEL[@]} -gt 0 ]; then
  echo
  echo "切片：${SLICES_SEL[*]}"
fi

print_plan

if [ "$DRY" -eq 1 ]; then
  echo
  echo "DRY RUN（未执行本机命令，也未向设备发桥调用）"
  exit 0
fi

FAIL=0
if [ "$DO_CARGO" -eq 1 ]; then
  if [ ${#CARGO_JOBS[@]} -eq 0 ]; then
    echo
    echo "未选到 cargo 任务，--cargo 无事可做。"
  else
    for job in "${CARGO_JOBS[@]}"; do
      echo
      echo "######## cargo test $job"
      # shellcheck disable=SC2086
      if (cd rust && cargo test $job); then
        echo "PASS cargo test $job"
      else
        echo "FAIL cargo test $job"
        FAIL=1
      fi
    done
  fi
fi

if [ "$DO_STATIC" -eq 1 ]; then
  echo
  echo "######## verify_ios_static.sh（全段，非日常默认）"
  if bash rust/apps/ios/app/verify_ios_static.sh; then
    echo "PASS verify_ios_static.sh"
  else
    echo "FAIL verify_ios_static.sh"
    FAIL=1
  fi
fi

echo
if [ $FAIL -eq 0 ]; then
  echo "PLAN READY（真机桥景需在 App 前台按上面名单跑，本脚本不代发）"
  exit 0
else
  echo "SOME LOCAL STEPS FAILED"
  exit 1
fi

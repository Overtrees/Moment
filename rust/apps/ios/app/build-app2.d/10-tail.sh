# build-app2 分段 10-tail：链接/组装/签名/小组件/封包
# （编排入口 build-app2.sh 按序 source；与原单文件
# 同序同文，切分账见 docs/reports/
# refactor_build_scripts_20261203.md）。
echo "objects ok"

"$CLANG" -target arm64-apple-ios17.0 -isysroot "$SDK" -c \
  "$IOSDIR/src/stub.c" -o "$OUT/stub.o"
export PATH=$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin:$HOME/tools/wasi-sdk/bin:/usr/lib/llvm-18/bin:$PATH
"$CLANG" -target arm64-apple-ios17.0 -isysroot "$SDK" \
  -fuse-ld=lld -Wl,-adhoc_codesign -Wl,-dead_strip -Wl,-u,___isPlatformVersionAtLeast \
  -L$SDK/usr/lib/swift -Wl,-rpath,/usr/lib/swift \
  -framework SwiftUI -framework WebKit -framework JavaScriptCore -framework UIKit -framework Foundation -framework CoreLocation -framework WeatherKit -framework PDFKit -framework Vision -framework AppIntents -framework CoreSpotlight -framework Intents -Wl,-weak_framework,FoundationModels \
  -o "$OUT/Moment" "$OUT/app.o" "$OUT/moment_ffi.o" \
  "$OUT/launch.o" "$OUT/ops.o" "$OUT/rescue.o" \
  "$OUT/drag.o" "$OUT/drag_lift.o" "$OUT/transition.o" \
  "$OUT/bridge_protocol.o" "$OUT/bridge_transport.o" \
  "$OUT/bridge.o" "$OUT/bridge_tools.o" \
  "$OUT/bridge_readtools.o" "$OUT/bridge_writesupport.o" "$OUT/bridge_editortools.o" "$OUT/bridge_writetools.o" "$OUT/bridge_crypto.o" "$OUT/bridge_bodytools.o" "$OUT/bridge_batch.o" "$OUT/bridge_plugin.o" "$OUT/bridge_pluginconfig.o" "$OUT/bridge_pluginconfigform.o" "$OUT/bridge_pluginconfiglayout.o" "$OUT/bridge_pluginnet.o" "$OUT/bridge_pluginnettransport.o" "$OUT/bridge_plugintriggers.o" "$OUT/bridge_plugintriggerui.o" "$OUT/bridge_plugincommands.o" "$OUT/bridge_pluginai.o" "$OUT/bridge_pluginaiui.o" "$OUT/bridge_pluginhost.o" "$OUT/bridge_plugin_host_call.o" "$OUT/bridge_pluginhostops.o" "$OUT/bridge_uidrive.o" "$OUT/bridge_uidrivetools.o" "$OUT/bridge_pluginsettings.o" "$OUT/bridge_pluginsettings_actions.o" "$OUT/bridge_pluginstorefilter.o" "$OUT/bridge_plugintools.o" "$OUT/home_group.o" "$OUT/editor_runenter.o" "$OUT/editor_slashestimate.o" "$OUT/editor_hotzone.o" "$OUT/notelock_face.o" "$OUT/home_multiselectactions.o" "$OUT/editor_headeractions.o" "$OUT/editor_scrollstate.o" "$OUT/editor_selectall.o" "$OUT/editor_compose.o" "$OUT/bridge_pluginattachments.o" "$OUT/bridge_events.o" "$OUT/bridge_pluginindex.o" "$OUT/bridge_pluginindexpage.o" "$OUT/bridge_settingstools.o" \
  "$OUT/bridge_ops.o" "$OUT/bridge_settings.o" "$OUT/bridge_extux.o" "$OUT/card_style_core.o" "$OUT/card_style_settings.o" "$OUT/export_theme_settings.o" "$OUT/card_author_fallback.o" "$OUT/card_layout.o" "$OUT/block_layout.o" "$OUT/card_layout_hosts.o" "$OUT/bridge_plugin_detail.o" "$OUT/bridge_pluginskeleton.o" "$OUT/bridge_advanced.o" "$OUT/permissions_view.o" "$OUT/liveops_notify.o" "$OUT/theme_layout.o" "$OUT/live_style.o" "$OUT/theme_layout_detail.o" "$OUT/bridge_identity.o" "$OUT/bridge_plugin_data.o" "$OUT/bridge_plugin_detail_scope.o" "$OUT/export_pdf_draw_list.o" "$OUT/icon_pack.o" \
  "$OUT/bridge_scope_editor.o" "$OUT/bridge_toolsets.o" "$OUT/editor_findbar.o" "$OUT/home_grid_view.o" "$OUT/multiselect_store.o" "$OUT/note_ai.o" \
  "$OUT/bridge_uitest.o" "$OUT/bridge_uitest_editor.o" "$OUT/bridge_uitest_hashtag.o" "$OUT/bridge_uitest_tapfocus.o" "$OUT/bridge_uitest_math.o" "$OUT/bridge_uitest_blocks.o" "$OUT/bridge_uitest_image.o" "$OUT/bridge_uitest_home.o" "$OUT/bridge_uitest_cover.o" "$OUT/bridge_uitest_settings.o" "$OUT/bridge_uitest_chrome.o" "$OUT/bridge_uitest_media.o" "$OUT/title_field.o" \
  "$OUT/bridge_uitest_fixture.o" "$OUT/bridge_uitest_driver.o" "$OUT/bridge_uitest_driverrun.o" "$OUT/bridge_uitest_gallery.o" "$OUT/bridge_uitest_probes.o" \
  "$OUT/title_caret.o" "$OUT/liveops.o" "$OUT/liveops_labels.o" "$OUT/continued.o" \
  "$OUT/bridge_scenarios.o" "$OUT/bridge_scenarios_read.o" "$OUT/bridge_scenarios_ops.o" "$OUT/bridge_scenarios_write.o" "$OUT/bridge_scenarios_write_delete.o" "$OUT/bridge_scenarios_write_recycle.o" "$OUT/bridge_scenarios_write_drag.o" "$OUT/bridge_scenarios_write_select.o" "$OUT/bridge_scenarios_snapshot.o" "$OUT/bridge_scenarios_tools.o" \
  "$OUT/bridge_scenarios_engine.o" "$OUT/bridge_scenarios_cleanup.o" \
  "$OUT/liveops_attr.o" "$OUT/bridge_qr.o" \
  "$OUT/bridge_restore.o" \
  "$OUT/svg_raster.o" "$OUT/permissions.o" "$OUT/notelock.o" \
  "$OUT/font_factory.o" "$OUT/undo.o" \
  "$OUT/drag_target.o" "$OUT/uitest_drag_cross.o" \
  "$OUT/pendingdeletion.o" \
  "$OUT/recyclebin.o" \
  \
  "$OUT/imageload.o" \
  "$OUT/imageface.o" \
  "$OUT/capped_scroll.o" \
  "$OUT/weather.o" "$OUT/weather_keys.o" "$OUT/weather_location.o" \
  "$OUT/textsize.o" \
  "$OUT/export_context.o" "$OUT/export_files.o" "$OUT/export_styles.o" "$OUT/export_chrome.o" "$OUT/export_inlines.o" "$OUT/export_blocks.o" "$OUT/export_html.o" "$OUT/export_markdown.o" "$OUT/export_image_options.o" "$OUT/export_panel.o" "$OUT/export_pdf.o" "$OUT/export_share_preview.o" "$OUT/bridge_export_probe.o" "$OUT/bridge_export_probe_fixture.o" "$OUT/bridge_export_probe_pdf.o" "$OUT/bridge_export_probe_bg.o" "$OUT/bridge_export_probe_band.o" "$OUT/bridge_export_probe_pixel.o" "$OUT/bridge_export_probe_header.o" "$OUT/bridge_export_probe_fail.o" "$OUT/export_pdf_draw.o" "$OUT/export_pdf_draw_blocks.o" "$OUT/export_pdf_draw_flow.o" "$OUT/export_pdf_draw_media.o" "$OUT/export_pdf_draw_md.o" "$OUT/input_latency.o" \
  "$OUT/gesture_hint.o" "$OUT/editor_inline.o" "$OUT/editor_inline_highlight.o" "$OUT/editor_runmap.o" "$OUT/editor_runview.o" "$OUT/editor_runcoord.o" "$OUT/editor_runpaste.o" "$OUT/editor_runspan.o" "$OUT/editor_runkeys.o" "$OUT/editor_runlayout.o" "$OUT/editor_runlayoutfill.o" "$OUT/editor_runsig.o" "$OUT/editor_rundecor.o" "$OUT/editor_runrow.o" \
  "$OUT/video.o" \
  "$OUT/imgpage.o" \
  "$OUT/diag.o" "$OUT/ios27.o" "$OUT/spotlight.o" "$OUT/spotlightscene.o" \
  "$OUT/diagcoverage.o" \
  "$OUT/diagview.o" \
  "$OUT/marks.o" \
  "$OUT/lang.o" \
  "$OUT/mediadecode.o" \
  "$OUT/media_pin.o" "$OUT/media_bg.o" "$OUT/media_generation.o" "$OUT/media_prefetch.o" "$OUT/media_avatar.o" "$OUT/media_thumbstore.o" "$OUT/image_loader.o" \
  "$OUT/tokens.o" "$OUT/glass.o" \
  "$OUT/mdface.o" "$OUT/mdface_tokens.o" "$OUT/atom_kind.o" \
  "$OUT/duorail.o" \
  "$OUT/subpage_layout.o" \
  "$OUT/mdviews.o" "$OUT/md_text_group_view.o" "$OUT/md_preview_view.o" "$OUT/scroll_arm.o" "$OUT/single_host_face.o" \
  "$OUT/math_engine.o" "$OUT/math_raster.o" \
  "$OUT/math_store.o" "$OUT/math_views.o" \
  "$OUT/blockviews.o" \
  "$OUT/card_blockview.o" "$OUT/attachment_blocks.o" \
  "$OUT/editortext.o" "$OUT/editortextview.o" "$OUT/editor_textview_tap.o" "$OUT/editorhashtag.o" \
  "$OUT/settings.o" "$OUT/settings_backup.o" "$OUT/settings_weather.o" "$OUT/settings_gestures.o" "$OUT/settings_language.o" "$OUT/settings_advanced.o" \
  "$OUT/library.o" "$OUT/librarywatchdog.o" "$OUT/library_load.o" "$OUT/library_deletion.o" "$OUT/library_persist.o" "$OUT/library_backup.o" "$OUT/library_mdimport.o" "$OUT/library_links.o" "$OUT/library_types.o" "$OUT/library_seed.o" "$OUT/home_derive.o" "$OUT/home_avatar.o" "$OUT/home_scroll.o" "$OUT/home_listrows.o" "$OUT/home_grid.o" "$OUT/home_grid_empty.o" "$OUT/home_multiselect.o" "$OUT/home_multi_export_options.o" "$OUT/multi_export_core.o" \
  "$OUT/persistedledger.o" \
  "$OUT/editorview.o" "$OUT/editor_scrollrestore.o" "$OUT/editorui.o" "$OUT/editor_blockrow.o" "$OUT/editor_header.o" "$OUT/editor_header_capsule.o" "$OUT/editor_menus.o" "$OUT/editor_mdbar.o" \
  "$OUT/editorview_panels.o" "$OUT/editor_panelfocus.o" "$OUT/editorview_content.o" "$OUT/editor_caretfollow.o" \
  "$OUT/editormodel.o" "$OUT/editormodel_trace.o" "$OUT/editormodel_md.o" "$OUT/editormodel_md_enter.o" "$OUT/scalar_grapheme.o" "$OUT/editor_modelmd_handoff.o" "$OUT/editor_mixmap.o" "$OUT/editormodel_history.o" "$OUT/editormodel_historyslash.o" "$OUT/editorbg.o" "$OUT/editormodel_blocks.o" "$OUT/editormodel_nav.o" "$OUT/editormodel_slash.o" "$OUT/editormodel_slashdetect.o" "$OUT/editormodel_slashcmds.o" "$OUT/editormodel_cards.o" "$OUT/editormodel_dragexport.o" \
  "$OUT/icons.o" "$OUT/perm_icons.o" \
"$OUT/home.o" "$OUT/simscenes.o" "$OUT/simkbscenes.o" "$OUT/simkbcorner.o" "$OUT/simhomegrid.o" "$OUT/simhomegridswipe.o" "$OUT/simhomelistswipe.o" "$OUT/simkbcornerdump.o" "$OUT/simsearchrotate.o" "$OUT/simlinexa.o" "$OUT/simlinexc1.o" "$OUT/simauditmd.o" "$OUT/simslashseq.o" "$OUT/simauditplain.o" "$OUT/simsettle.o" "$OUT/simnext.o" "$OUT/simexistingblock.o" "$OUT/caretenter.o" "$OUT/caretanchor.o" "$OUT/caretanchormeasure.o" "$OUT/composereal.o" "$OUT/simkbavoid.o" "$OUT/simwatchdog.o" "$OUT/simkbemptytail.o" "$OUT/simkbslashinsert.o" "$OUT/mixheadbold.o" "$OUT/undoblocks.o" "$OUT/linexc2.o" "$OUT/sim_linex_b.o" "$OUT/caretjump.o" "$OUT/bgcolorhold.o" "$OUT/bgpopflush.o" "$OUT/calloutparity.o" "$OUT/emptynote.o" "$OUT/simemptynote.o" "$OUT/simselfverify.o" "$OUT/simbridgescenes.o" "$OUT/simsubpageaudit.o" "$OUT/gridswipe.o" \
  "$OUT/homeperf.o" \
  "$OUT/homeheader.o" \
  "$OUT/homerows.o" \
  "$OUT/avatarpress.o" \
  "$OUT/liveactivity.o" \
  "$OUT/imgviews.o" \
  "$OUT/splash_host.o" "$OUT/treewait.o" \
  "$OUT/blockkind.o" \
  "$OUT/statusbar_engine.o" "$OUT/statusbar_root.o" \
  "$OUT/statusbar_pixel.o" \
  "$IOSDIR/../../target/aarch64-apple-ios/ios/libmoment_ffi.a" \
  "$OUT/stub.o" "$OUT/bridge_scenarios_restore.o" "$OUT/bridge_uitest_slash.o" "$OUT/bridge_uitest_entersplit.o" "$OUT/bridge_uitest_mddualstate.o" "$OUT/bridge_uitest_mddualstatecycles.o" "$OUT/bridge_uitest_mathsteps.o" "$OUT/bridge_uitest_settingsroutes.o" "$OUT/bridge_uitest_tapmatrix.o" "$OUT/bridge_uitest_coverbucket.o" "$OUT/editor_seatnav.o" "$OUT/editor_transitionhost.o" "$OUT/nav_swipeback.o" "$OUT/bridge_uitest_bg.o" "$OUT/bridge_uitest_bgsheet.o" "$OUT/bridge_uitest_title.o" "$OUT/memo_background.o" "$OUT/bridge_pairing.o" "$OUT/bridge_uitest_homeactions.o" "$OUT/bridge_uitest_undotail.o" "$OUT/editortext_coordinator.o" "$OUT/md_blockviews.o" "$OUT/editor_md_preview_map.o" "$OUT/md_widthcappedlayout.o" "$OUT/bridge_scenarios_lang.o" "$OUT/editor_blockrowdrag.o" "$OUT/bridge_opscommand.o" "$OUT/splash.o"
python3 "$SKILL/scripts/check-macho.py" "$OUT/Moment"
# checksum 双侧奇偶门·产物面（0.9.133 闪退根治，
# 机制见 build-app2.sh 头注）：链接后对最终二进制
# 复核 bindings 期望 vs 产物 checksum 函数，硬停。
python3 "$IOSDIR/../../../scripts/check_ffi_checksum_parity.py" \
  "$IOSDIR/bindings/moment_ffi.swift" "$OUT/Moment"
# dead_strip 产物面核查：App Intents 类型靠
# Metadata.appintents 按名运行时发现、代码零
# 引用（MomentShortcuts/SummarizeNoteIntent），
# 被摘即 Siri/快捷指令静默失效且源码锁全绿；
# 链接后对未剥产物核类型名在元数据字符串面。
python3 - "$OUT/Moment" <<'PYEOF'
import sys
data = open(sys.argv[1], "rb").read()
want = [b"CreateNoteIntent", b"OpenNoteIntent",
        b"OpenNoteSpotlightIntent",
        b"SummarizeNoteIntent", b"RunOpsSuiteIntent",
        b"FetchQueueIntent", b"RunPluginIntent",
        b"MomentShortcuts",
        b"NoteEntity", b"NoteEntityQuery"]
missing = [w.decode() for w in want if w not in data]
assert not missing, f"dead_strip ate AppIntents types: {missing}"
print(f"appintents types survive dead_strip ({len(want)}/{len(want)})")
PYEOF

APP=$OUT/Moment.app
rm -rf "$APP" && mkdir -p "$APP"
# 包体瘦身 strip（2026-12-15）：check-macho 与
# FFI parity 已在上方对未剥产物跑完（剥后符号
# 面不存在、两门必红）；未剥副本留 $OUT 作
# dSYM 侧档（无 -g 无 DWARF，符号化靠此副本
# + nm 符号表），入包件 strip-all 后再走下方
# entitle embed 重签（签名面以剥后字节为准）。
cp "$OUT/Moment" "$OUT/Moment.unstripped"
"$TC/usr/bin/llvm-nm" "$OUT/Moment" \
  > "$OUT/Moment.symbols.txt" 2>/dev/null || true
"$TC/usr/bin/llvm-objcopy" --strip-all \
  "$OUT/Moment" "$APP/Moment"
chmod 755 "$APP/Moment"
echo "stripped: $(stat -c%s "$OUT/Moment") -> $(stat -c%s "$APP/Moment") (unstripped side archive in build/)"
cat > "$APP/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>zh_CN</string>
  <key>CFBundleLocalizations</key><array><string>zh-Hans</string><string>zh-Hant</string><string>en</string><string>ja</string><string>ko</string></array>
  <key>CFBundleDisplayName</key><string>此刻</string>
  <key>CFBundleExecutable</key><string>Moment</string>
  <key>CFBundleIdentifier</key><string>app.tiger4240.lychee1720</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>Moment</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>2.2.0</string>
  <key>CFBundleVersion</key><string>327</string>
  <key>MinimumOSVersion</key><string>17.0</string>
  <key>UIDeviceFamily</key><array><integer>1</integer><integer>2</integer></array>
  <key>UISupportedInterfaceOrientations~ipad</key><array><string>UIInterfaceOrientationPortrait</string><string>UIInterfaceOrientationLandscapeLeft</string><string>UIInterfaceOrientationLandscapeRight</string></array>
  <key>NSLocationWhenInUseUsageDescription</key><string>用于显示你所在城市的天气</string>
  <key>NSCameraUsageDescription</key><string>用于拍摄照片并添加到备忘</string>
  <key>NSPhotoLibraryUsageDescription</key><string>用于从相册选取照片和视频添加到备忘</string>
  <key>NSPhotoLibraryAddUsageDescription</key><string>用于把备忘中的图片保存到相册</string>
  <key>NSMicrophoneUsageDescription</key><string>用于录制语音并添加到备忘</string>
  <key>NSSiriUsageDescription</key><string>用于通过 Siri 新建和打开备忘</string>
  <key>NSFaceIDUsageDescription</key><string>用于通过面容 ID 解锁应用</string>
  <key>NSLocalNetworkUsageDescription</key><string>用于在局域网内发现并连接你的其他设备</string>
  <key>NSBonjourServices</key><array><string>_moment._tcp</string></array>
  <key>CFBundleURLTypes</key><array><dict><key>CFBundleURLName</key><string>com.canopies.moment</string><key>CFBundleURLSchemes</key><array><string>moment</string></array></dict></array>
  <key>NSUserActivityTypes</key><array><string>com.apple.corespotlightitem</string><string>com.canopies.moment.viewNote</string></array>
  <key>INIntentsSupported</key><array><string>INCreateNoteIntent</string></array>
  <key>INAlternativeAppNames</key><array><dict><key>INAlternativeAppName</key><string>Moment</string><key>INAlternativeAppNamePronunciationHint</key><string>Moment</string><key>INPreferredForAppShortcuts</key><true/></dict><dict><key>INAlternativeAppName</key><string>此刻</string><key>INAlternativeAppNamePronunciationHint</key><string>此 刻</string></dict></array>
  <key>NSCalendarsUsageDescription</key><string>用于访问你的日历</string>
  <key>NSCalendarsFullAccessUsageDescription</key><string>用于访问你的日历</string>
  <key>NSRemindersUsageDescription</key><string>用于访问你的提醒事项</string>
  <key>NSRemindersFullAccessUsageDescription</key><string>用于访问你的提醒事项</string>
  <key>NSSupportsLiveActivities</key><true/>
  <key>NSSupportsLiveActivitiesFrequentUpdates</key><true/>
  <key>CADisableMinimumFrameDurationOnPhone</key><true/>
  <key>UIBackgroundModes</key><array><string>remote-notification</string><string>processing</string><string>fetch</string></array>
  <key>BGTaskSchedulerPermittedIdentifiers</key><array><string>com.canopies.moment.bg.processing</string><string>com.canopies.moment.bg.refresh</string><string>com.canopies.moment.continued.*</string><string>app.tiger4240.lychee1720.bg.processing</string><string>app.tiger4240.lychee1720.bg.refresh</string><string>app.tiger4240.lychee1720.continued.*</string></array>
  <key>UILaunchScreen</key><dict><key>UIColorName</key><string>LaunchBackground</string><key>UIImageRespectsSafeAreaInsets</key><false/></dict>
  <key>UIStatusBarStyle</key><string>UIStatusBarStyleLightContent</string>
  <key>UIViewControllerBasedStatusBarAppearance</key><true/>
  <key>CFBundleIcons</key><dict><key>CFBundlePrimaryIcon</key><dict><key>CFBundleIconName</key><string>AppIcon</string></dict></dict>
  <key>CFBundleIcons~ipad</key><dict><key>CFBundlePrimaryIcon</key><dict><key>CFBundleIconName</key><string>AppIcon</string></dict></dict>
</dict>
</plist>
PLIST

# 五语 InfoPlist.strings：生成单源 scripts/gen_infoplist_
# strings.py（与模拟器链 revyl-sim-build.sh 共读；模拟器链
# 此前漏生成 .lproj，英文系统定位弹窗中英混排根治）。
python3 "$HERE/../../../../scripts/gen_infoplist_strings.py" "$APP"

# App Intents 五语 .strings（线 AY）：生成单源
# scripts/gen_appintents_strings.py（与模拟器链共读），
# 文案源 = 五语语言包 intent.* 键；Localizable +
# AppShortcuts 两表，系统按系统语言解析意图标题与
# Siri 短语。五包缺键或短语缺占位即脚本断言硬停。
python3 "$HERE/../../../../scripts/gen_appintents_strings.py" "$APP"

# Entitlements 嵌入（权限批）：ld64.lld 的 adhoc 签名
# 不带 entitlements，装机重签会原样保留二进制内嵌集，
# 故构建期以 macho-entitle（tree ~/ios-native/bin，
# 自补工具、仓内真源 rust/apps/ios/tools/macho_entitle.py）
# 把 Moment.entitlements 嵌进主二进制——embed 收尾自
# 带 AMFI 口径全量校验（validate：签名区落 __LINKEDIT
# 内 + 全部页哈希自洽），不过即非零退出、set -e 中断
# 构建，不带病出包；下方再显式 validate 一道硬门
# （fix_install_signing_0958：0.9.58 起旧工具嵌坏签名
# 面而自带弱校验全程绿灯的根治）。工具在位由脚本头
# 部前置检查硬保证（缺失即断，E-B3 根治），此处无
# 条件执行。
"$ENTITLE" embed "$APP/Moment" \
  "$HERE/Moment.entitlements" --info "$APP/Info.plist"
"$ENTITLE" validate "$APP/Moment" --info "$APP/Info.plist"
echo "entitlements embedded + validated (312 full table)"

# 应用图标 + 开屏底色（Assets.car 合并形态，2026-12-15
# 用户裁定「合并+iphone-only」，账见 docs/reports/
# fix_ios_assets_car_slim_20261215.md）：真源在 icon-src/
# ——moment.icon（Icon Composer 三外观图层栈，iOS 26+
# 实时玻璃渲染消费）+ Assets.xcassets（LaunchBackground
# colorset 浅 #2379DC / 深 #1F1F21 + AppIcon.appiconset
# 中值去噪 legacy 扁平母版三外观，旧系统消费，生成法
# icon-src/gen_legacy_icon.py）。编译须 patched accord
# （关 fallback 时不跳过同名 appiconset，复刻 Xcode 26.0；
# patch 与构建法入仓 rust/apps/ios/tools/accord/，未
# patch 的 accord 会吞 legacy、verify [8] 红拦）。文档序
# xcassets 在前：AppIcon facet=Part245 图层栈胜出，
# legacy Part220 同 Identifier 并存。iphone-only：只出
# idiom1，iPad 按 facet 回落消费（模拟器实证归 audit）。
# .icon 包名即 catalog 内图标名，故先复制改名
# AppIcon.icon 对齐 CFBundleIconName=AppIcon（包内一字
# 不动）。只把 Assets.car 装进 .app；accord 顺手吐的散
# 落 AppIcon*.png 绝不入包（入包系统就按普通 PNG 图标
# 处理、不读 car——技能 package.md 口径）。accord 缺失
# 时不中断构建，但 verify [8] 会红、出包门拦下。构建目
# 录放 $OUT（/tmp 是 512M tmpfs，car 中间产物会撑爆）。
ACCORD="$HOME/ios-native/bin/accord"
CARWORK="$OUT/carbuild"
if [ -x "$ACCORD" ] && [ -f "$HERE/icon-src/moment.icon/icon.json" ]; then
  rm -rf "$CARWORK" && mkdir -p "$CARWORK"
  cp -R "$HERE/icon-src/moment.icon" "$CARWORK/AppIcon.icon"
  cp -R "$HERE/icon-src/Assets.xcassets" "$CARWORK/Assets.xcassets"
  "$ACCORD" --compile "$CARWORK/out" \
    --platform iphoneos \
    --minimum-deployment-target 17.0 \
    --app-icon AppIcon \
    --target-device iphone \
    --xcode-version 26 \
    --enable-icon-stack-fallback-generation NO \
    --output-partial-info-plist "$CARWORK/out/partial.plist" \
    --output-format human-readable-text \
    "$CARWORK/Assets.xcassets" "$CARWORK/AppIcon.icon"
  cp "$CARWORK/out/Assets.car" "$APP/Assets.car"
  CARBYTES=$(wc -c < "$APP/Assets.car" | tr -d ' ')
  # 硬门（2026-12-27 273 图标空白根治）：未 patch accord 吞
  # legacy 三外观，car 从 1062296B 缩到 281288B 且旧系统
  # 图标空白。打包步当场 inspect 判 legacy Part220×3，
  # 缺失即 FATAL 停构建，不靠事后 verify 放行。
  LEGACY220=$("$ACCORD" inspect "$APP/Assets.car" 2>/dev/null | grep -c 'Part=220' || true)
  if [ "$LEGACY220" -ne 3 ]; then
    echo "FATAL: Assets.car legacy Part220=$LEGACY220 (want 3, ${CARBYTES}B) — accord 未 patch 吞 legacy，跑 rust/apps/ios/tools/accord/build_accord.sh 装 patched accord 后重出包" >&2
    exit 1
  fi
  echo "Assets.car injected (merged: layer stack Part245 + legacy Part220 x3, iphone-only, ${CARBYTES} B)"
else
  echo "FATAL: accord or icon-src NOT found, bundle without Assets.car — 图标必空白，拒绝出包" >&2
  exit 1
fi

# 开屏矢量资源（用户素材包 native-splash）：原生开屏
# 视图只读这两份 vector.json（Canvas 矢量绘制，PNG
# 素材同目录留档、位图路径未启用）。
for th in light dark; do
  SJ="$HERE/assets/native-splash/MomentSplash-$th-vector.json"
  if [ -f "$SJ" ]; then
    cp "$SJ" "$APP/"
    echo "splash vector injected ($th)"
  else
    echo "splash vector NOT found ($th)"
  fi
done

# 卡片样式预览风景照封面（单源 Web
# plugin-host/card-cover-*.jpg，Web 同图）：
# 原样拷入 bundle 根，预览段 Bundle 读取，
# 缺失回落平台渐变不白屏（verify [438]
# 对账源在位）。
for cover in music link; do
  CSRC="$HERE/../../web/plugin-host/card-cover-$cover.jpg"
  if [ -f "$CSRC" ]; then
    cp "$CSRC" "$APP/"
    echo "card cover injected ($cover)"
  else
    echo "card cover NOT found ($cover)"
  fi
done

# 天气 key 构建注入（用户裁定）：源文件在仓外
# ~/ios-native/weather-keys.json（不入 git）；存在则打进
# bundle，缺失则天气链按 Web 无 key 口径静默不发请求。
if [ -f "$HOME/ios-native/weather-keys.json" ]; then
  cp "$HOME/ios-native/weather-keys.json" "$APP/weather-keys.json"
  echo "weather keys injected (bundle)"
else
  echo "weather keys NOT found, bundle without keys"
fi

# 五语语言包（原生 i18n I1，立项 plan_native_i18n.md）：
# 真源 = Web 语言包 rust/apps/web/lang/*.json，构建
# 时原样拷入 .app/lang/——单一真源、与 Web 永远同
# 源，完整性由 verify [9] 以 md5 对账。缺源时不中断
# 构建，但 verify [9] 会红、出包门拦下。
LANGSRC="$HERE/../../web/lang"
if [ -f "$LANGSRC/zh-CN.json" ]; then
  mkdir -p "$APP/lang"
  cp "$LANGSRC"/*.json "$APP/lang/"
  echo "lang packs injected (5, from web source)"
else
  echo "lang packs NOT found, bundle without lang"
fi

# 公式引擎资产（refactor_math_jsc_svg §3.5）：
# MathJax 打包产物（assets/mathjax/，打包脚本
# tools/build_mathjax_bundle.mjs）原样拷入
# .app/mathjax/——引擎在运行时自 Bundle 读
# 入、版本与 sha256 以同目录 VERSION 为账，
# 完整性由 verify [189] 对账。缺源时不中断
# 构建，但 verify [189] 会红、出包门拦下。
MJXSRC="$HERE/assets/mathjax"
if [ -f "$MJXSRC/mathjax-svg.js" ]; then
  mkdir -p "$APP/mathjax"
  # 包体瘦身：明文 1.82MB 构建期压 raw DEFLATE
  # 入包（运行时 NSData .zlib 解压，见
  # MomentMathEngine bootstrap）；VERSION 原样
  # 入包、sha 仍对仓内明文真源。
  python3 - "$MJXSRC/mathjax-svg.js" \
    "$APP/mathjax/mathjax-svg.js.deflate" <<'PYEOF'
import sys, zlib
src = open(sys.argv[1], "rb").read()
c = zlib.compressobj(9, zlib.DEFLATED, -15)
open(sys.argv[2], "wb").write(
    c.compress(src) + c.flush())
PYEOF
  cp "$MJXSRC/VERSION" "$APP/mathjax/"
  echo "mathjax asset injected (3.2.2, deflate)"
else
  echo "mathjax asset NOT found, bundle without mathjax"
fi

# AppIntents 元数据（任务37尾巴）：Siri/快捷指令系统
# 发现需 .app/Metadata.appintents。Linux 链无 Apple
# processor：const 抽取（frontend primary 单编
# MomentIOS27.swift+桩，协议表 appintents-protocols.json
# 同 Xcode SWIFT_EMIT_CONST_VALUE_PROTOCOLS）+ 入仓
# clean-room processor（scripts/appintentsmetadata-
# processor.py，Apache-2.0，产物内容已与 Revyl 上
# Xcode 27 真 processor 对照等价）。声明面迁出
# MomentIOS27.swift 或元数据缺项即硬停，不带病出包。
# 守卫分面（2027-01-02）：主 App 面只认
# MomentIOS27.swift；MomentHomeWidgets.swift
# （四型配置意图）与 MomentLiveOpsWidget.swift
# （ToggleTodoWidgetIntent）为 appex 面，
# 其元数据在 appex 段双 primary 单独生成（见下）。
# 旧式 \\b 双转义恒不命中、守卫形同虚设，一并修正。
if grep -lE ': (AppIntent|WidgetConfigurationIntent|AppEntity|AppEnum|AppShortcutsProvider|EntityQuery|EntityStringQuery|IndexedEntity)\b' \
    "$HERE"/*.swift | grep -vE 'Moment(IOS27|HomeWidgets|LiveOpsWidget)\.swift$' | grep -q .; then
  echo "FATAL: AppIntents 声明面迁出 MomentIOS27.swift，元数据抽取面须同步扩" >&2
  exit 1
fi
mkdir -p "$OUT/constvalues"
cp "$HERE/../../../../scripts/appintents_stubs.swift" \
  "$OUT/constvalues/stubs.swift"
$TC/usr/bin/swift-frontend -frontend -c \
  "$OUT/constvalues/stubs.swift" \
  -primary-file "$HERE/MomentIOS27.swift" \
  $COMMON \
  -const-gather-protocols-file "$HERE/appintents-protocols.json" \
  -emit-const-values-path "$OUT/constvalues/MomentIOS27.swiftconstvalues" \
  -o "$OUT/constvalues/ios27-const.o"
printf '%s\n' "$OUT/constvalues/MomentIOS27.swiftconstvalues" \
  > "$OUT/constvalues/list.txt"
SDKVER=$(basename "$SDK" | sed -E 's/iPhoneOS([0-9.]+)\.sdk/\1/')
python3 "$HERE/../../../../scripts/appintentsmetadataprocessor.py" \
  --output "$APP" --module-name MomentMain \
  --xcode-version "$SDKVER" \
  --swift-const-vals-list "$OUT/constvalues/list.txt" \
  --compile-time-extraction
python3 - "$APP/Metadata.appintents/extract.actionsdata" \
  "$HERE/../../../../scripts/appintents-metadata-fixture.json" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
want_actions = {"CreateNoteIntent", "OpenNoteIntent",
                "OpenNoteSpotlightIntent",
                "SummarizeNoteIntent",
                "RunOpsSuiteIntent",
                "FetchQueueIntent",
                "RunPluginIntent",
                "RunPluginTriggerIntent"}
assert want_actions <= set(d["actions"]), d["actions"].keys()
assert "NoteEntity" in d["entities"], d["entities"].keys()
assert "NoteEntityQuery" in d["queries"], d["queries"].keys()
assert len(d["autoShortcuts"]) == 6, d["autoShortcuts"]
assert all(x.get("actionConfiguration") for x in d["actions"].values()), "parameterSummary missing (515)"
print("appintents metadata injected (8 actions/entity/query/6 shortcuts)")
# B34-14 零差异锁（线 CK/CL）：Linux 处理器产出
# 的 entities/queries/actions 三节须与 Mac 链
# Xcode 真处理器收割 fixture 逐字段恒等（语义
# 面声明 spotlightAttributeKey、IndexedEntityQuery
# capabilities 326、OpenIntent typeSpecificMetadata
# 键值对顺序在内）；漂移即硬停，fixture 更新须
# 经 CI Mac 产物重新收割。
fx = json.load(open(sys.argv[2]))
for sec in ("entities", "queries", "actions"):
    assert d[sec] == fx[sec], \
        f"B34-14 metadata drift in {sec}"
print("B34-14 metadata zero-diff vs Xcode fixture OK")
PYEOF

# SSU 灵活匹配资产入包（线 BR）：资产由 Mac 链
# Apple 真处理器生成后收割入仓（rust/apps/ios/
# app/ssu-assets/，manifest 首行指纹）；Linux 链
# 只拷贝。指纹与当前短语集/备用名/bundle id 不
# 等即硬停（资产过期须重收割），资产目录缺失亦
# 硬停——无资产包 Siri 只剩精确匹配，不许静默
# 出包。收割路径见 scripts/revyl-sim-build.sh。
SSU_DIR="$HERE/ssu-assets"
if [ ! -f "$SSU_DIR/manifest.txt" ]; then
  echo "FATAL: SSU assets missing ($SSU_DIR/manifest.txt) — harvest via Revyl SSU step first" >&2
  exit 1
fi
SSU_WANT=$(python3 "$HERE/../../../../scripts/ssu_fingerprint.py")
SSU_HAVE=$(sed -n 's/^# fingerprint //p' "$SSU_DIR/manifest.txt")
if [ "$SSU_WANT" != "$SSU_HAVE" ]; then
  echo "FATAL: SSU fingerprint stale want=$SSU_WANT have=$SSU_HAVE — re-harvest" >&2
  exit 1
fi
grep -v '^#' "$SSU_DIR/manifest.txt" | while IFS= read -r rel; do
  [ -n "$rel" ] || continue
  mkdir -p "$APP/$(dirname "$rel")"
  cp "$SSU_DIR/$rel" "$APP/$rel"
done
echo "SSU assets injected (fingerprint $SSU_WANT)"

# Live Activity 扩展（权限批，定案 §5.2）：可见实况
# 必须有 widget extension 绘制。两文件以 $COMMON 同
# 旗标编译（模块名与主 App 同为 MomentMain——
# ActivityAttributes 跨进程按类型全名匹配，两侧同名
# 同构是硬要求），单独链接成 appex 二进制、自有
# Info.plist、entitlements 为空集（实况不依赖 app
# group 共享容器，矩阵 #27）。编译与 check-macho
# 保持（防代码腐烂），捆绑与否由下方开关门控。
# 捆绑开关（0.9.61 装机过渡处置，定案 fix_
# install_signing_0958.md 附记）：用户二分实测
# ——交付包去掉 appex 后可装（剥 entitlements
# 版与保留 entitlements 版均可装）、带 appex
# 的两版（原版与 VB）均不可装，消去法闭合：
# 真阻因 = appex 本体被捆绑。机理未定，候选
# 含现行签名通道的 profile 不覆盖 appex 的
# bundle id（app.tiger4240.lychee1720.liveops，2027-01-01 appex常驻改认签名身份派生（312））、
# 签名通道对嵌套 bundle 的处理、appex 结构面
# 等，根治排查另线展开（diag_appex_install.
# md）——本开关只是过渡：保证本版可装，appex
# 照常编译 + check-macho（防腐烂）但不拷入
# PlugIns/ 交付；待根治定案、appex 以可装形
# 态回归时，把开关置 1 即恢复捆绑（下方版本
# 同步与 entitle/validate 随开关一并恢复）。
BUNDLE_WIDGET_EXT=1
# appex 构建形态：链接无
# -fapplication-extension 且显式
# -framework ActivityKit/CloudKit（316 判别
# 变量保留）；-Onone/不 strip 两项判别变量
# 已撤（2027-01-01 体积清理：图库搜不到
# 根因定为入口符号、与优化档/符号表无关，
# 恢复与主 App 同 -Osize + strip-all，
# 实测压缩省约 104KB，锁 506 同批改判）。
WCOMMON="$COMMON"
# appex 四源同模块：LiveOpsWidget（Bundle/
# 灵动岛/锁屏/槽位/Toggle）+ HomeWidgets
# （主屏四型/配置意图）+ HomeWidgetsBody
# （内容体面 extension，2027-01-02 收口
# 拆分）+ LiveOpsAttributes（共享属性）。
$TC/usr/bin/swift-frontend -frontend -c \
  -primary-file "$HERE/MomentLiveOpsWidget.swift" \
  "$HERE/MomentHomeWidgets.swift" \
  "$HERE/MomentHomeWidgetsBody.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  $WCOMMON -o "$OUT/liveops_widget.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$HERE/MomentLiveOpsWidget.swift" \
  -primary-file "$HERE/MomentHomeWidgets.swift" \
  "$HERE/MomentHomeWidgetsBody.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  $WCOMMON -o "$OUT/home_widgets.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$HERE/MomentLiveOpsWidget.swift" \
  "$HERE/MomentHomeWidgets.swift" \
  -primary-file "$HERE/MomentHomeWidgetsBody.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  $WCOMMON -o "$OUT/home_widgets_body.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$HERE/MomentLiveOpsWidget.swift" \
  "$HERE/MomentHomeWidgets.swift" \
  "$HERE/MomentHomeWidgetsBody.swift" \
  -primary-file "$HERE/MomentLiveOpsAttributes.swift" \
  $WCOMMON -o "$OUT/liveops_widget_attr.o"
"$CLANG" -target arm64-apple-ios17.0 -isysroot "$SDK" \
  -fuse-ld=lld -Wl,-adhoc_codesign -Wl,-dead_strip -Wl,-u,___isPlatformVersionAtLeast \
  -L$SDK/usr/lib/swift -Wl,-rpath,/usr/lib/swift \
  -framework SwiftUI -framework WidgetKit \
  -framework UIKit -framework Foundation \
  -framework ActivityKit -framework CloudKit \
  -Wl,-e,_NSExtensionMain \
  -o "$OUT/MomentLiveOpsWidget" \
  "$OUT/liveops_widget.o" "$OUT/home_widgets.o" \
  "$OUT/home_widgets_body.o" \
  "$OUT/liveops_widget_attr.o" \
  "$OUT/stub.o"
python3 "$SKILL/scripts/check-macho.py" \
  "$OUT/MomentLiveOpsWidget"
# appex 入口符号硬断言（2027-01-01 Lychee
# 判别 v10 真机实测）：手工链接须
# -Wl,-e,_NSExtensionMain，否则 LC_MAIN 指
# Swift @main，provider 永不调用、小组件
# 搜不到、灵动岛空胶囊。_NSExtensionMain
# 是未定义导入（n_value=0），LC_MAIN 入口
# 落其 __stubs 跳板：认入口地址所在 stub
# 的间接符号名全等，不认旗标文本在位。
python3 - "$OUT/MomentLiveOpsWidget" <<'PYEOF'
import struct, sys
d = open(sys.argv[1], "rb").read()
assert struct.unpack_from("<I", d, 0)[0] == 0xfeedfacf
ncmds = struct.unpack_from("<I", d, 16)[0]
off, entry, text, stubs = 32, None, None, None
symtab = indirect_off = None
for _ in range(ncmds):
    cmd, size = struct.unpack_from("<II", d, off)
    if cmd == 0x19:  # LC_SEGMENT_64
        name = d[off+8:off+24].split(b"\0")[0]
        vmaddr, _, fileoff = struct.unpack_from(
            "<QQQ", d, off+24)
        if name == b"__TEXT":
            text = (vmaddr, fileoff)
        nsects = struct.unpack_from("<I", d, off+64)[0]
        for s in range(nsects):
            so = off + 72 + s*80
            sname = d[so:so+16].split(b"\0")[0]
            if sname == b"__stubs":
                addr, ssize = struct.unpack_from(
                    "<QQ", d, so+32)
                r1, r2 = struct.unpack_from(
                    "<II", d, so+68)
                stubs = (addr, ssize, r1, r2)
    elif cmd == 0x80000028:  # LC_MAIN
        entry = struct.unpack_from("<Q", d, off+8)[0]
    elif cmd == 0x2:  # LC_SYMTAB
        symtab = struct.unpack_from("<IIII", d, off+8)
    elif cmd == 0xb:  # LC_DYSYMTAB
        indirect_off = struct.unpack_from(
            "<I", d, off+56)[0]
    off += size
assert entry is not None and text and stubs, \
    "no LC_MAIN/__TEXT/__stubs"
entry_addr = text[0] + (entry - text[1])
saddr, ssize, r1, r2 = stubs
assert saddr <= entry_addr < saddr + ssize, (
    f"LC_MAIN {entry_addr:#x} not in __stubs")
idx = r1 + (entry_addr - saddr) // r2
sym_idx = struct.unpack_from(
    "<I", d, indirect_off + idx*4)[0]
symoff, nsyms, stroff, _ = symtab
n_strx = struct.unpack_from(
    "<I", d, symoff + sym_idx*16)[0]
end = d.find(b"\0", stroff + n_strx)
got = d[stroff+n_strx:end]
assert got == b"_NSExtensionMain", (
    f"LC_MAIN stub -> {got!r} != _NSExtensionMain")
print("appex LC_MAIN -> _NSExtensionMain verified")
PYEOF
# appex strip（2027-01-01 体积清理）：上方
# LC_MAIN 硬断言已对未剥产物跑完（剥后本地
# 符号面不存在、断言必红）；未剥副本留 $OUT
# 作符号化侧档，入包件 strip-all（入口地址
# 与未定义导入符号不变，entitle embed 在其
# 后以剥后字节为准）。
cp "$OUT/MomentLiveOpsWidget" \
  "$OUT/MomentLiveOpsWidget.unstripped"
if [ "$BUNDLE_WIDGET_EXT" = 1 ]; then
APPEX="$APP/PlugIns/MomentLiveOpsWidget.appex"
mkdir -p "$APPEX"
"$TC/usr/bin/llvm-objcopy" --strip-all \
  "$OUT/MomentLiveOpsWidget" \
  "$APPEX/MomentLiveOpsWidget"
echo "appex stripped: $(stat -c%s "$OUT/MomentLiveOpsWidget") -> $(stat -c%s "$APPEX/MomentLiveOpsWidget")"
chmod 755 "$APPEX/MomentLiveOpsWidget"
cp "$HERE/MomentLiveOpsWidget-Info.plist" \
  "$APPEX/Info.plist"
# appex 版本与主程序单源同步（fix_install_signing_
# 0958）：静态 plist 的版本曾冻在 0.9.57/84、与主程序
# 逐版脱钩；拷入后以刚生成的主程序 Info.plist 为单
# 源回写两键，再走 entitle（slot-1 哈希的须是同步
# 后的 plist，故同步必须在 embed 之前）。
python3 - "$APP/Info.plist" "$APPEX/Info.plist" <<'PYEOF'
import plistlib, sys
with open(sys.argv[1], "rb") as f:
    main_plist = plistlib.load(f)
with open(sys.argv[2], "rb") as f:
    appex_plist = plistlib.load(f)
appex_plist["CFBundleShortVersionString"] = \
    main_plist["CFBundleShortVersionString"]
appex_plist["CFBundleVersion"] = main_plist["CFBundleVersion"]
# 316 判别变量：appex Info.plist 极简 10 键
# 对齐探针，不回写 MinimumOSVersion。
with open(sys.argv[2], "wb") as f:
    plistlib.dump(appex_plist, f, fmt=plistlib.FMT_XML)
PYEOF
# appex AppIntents 元数据（2027-01-02）：四型
# 配置意图声明在 MomentHomeWidgets.swift、待办
# 勾选 ToggleTodoWidgetIntent 声明在
# MomentLiveOpsWidget.swift（同为 appex 面），
# 系统发现认 appex 内 Metadata.appintents。
# const 抽取只认 primary 文件，故双遍抽取
# （HomeWidgets + LiveOpsWidget 各一 primary，
# 输入集同为 appex 四源）合清单生成；缺任一
# primary 即丢对应 actions，下方恰集断言硬停。
# processor 已建立 WidgetConfigurationIntent
# 形态（配置意图入 actions 面、参数枚举与
# 默认值在位），严格模式生成——relax 留出
# 配置意图致桌面脱敏占位，不再回潮。actions
# 恰 Toggle+四配置、enums 恰 WidgetRowCap，
# 默认值逐项断言，漂移即硬停。
$TC/usr/bin/swift-frontend -frontend -c \
  -primary-file "$HERE/MomentHomeWidgets.swift" \
  "$HERE/MomentLiveOpsWidget.swift" \
  "$HERE/MomentHomeWidgetsBody.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  $WCOMMON \
  -const-gather-protocols-file "$HERE/appintents-protocols.json" \
  -emit-const-values-path "$OUT/constvalues/HomeWidgets.swiftconstvalues" \
  -o "$OUT/constvalues/homewidgets-const.o"
$TC/usr/bin/swift-frontend -frontend -c \
  "$HERE/MomentHomeWidgets.swift" \
  -primary-file "$HERE/MomentLiveOpsWidget.swift" \
  "$HERE/MomentHomeWidgetsBody.swift" \
  "$HERE/MomentLiveOpsAttributes.swift" \
  $WCOMMON \
  -const-gather-protocols-file "$HERE/appintents-protocols.json" \
  -emit-const-values-path "$OUT/constvalues/LiveOpsWidget.swiftconstvalues" \
  -o "$OUT/constvalues/liveopswidget-const.o"
printf '%s\n' "$OUT/constvalues/HomeWidgets.swiftconstvalues" \
  "$OUT/constvalues/LiveOpsWidget.swiftconstvalues" \
  > "$OUT/constvalues/appex-list.txt"
python3 \
  "$HERE/../../../../scripts/appintentsmetadataprocessor.py" \
  --output "$APPEX" --module-name MomentMain \
  --xcode-version "$SDKVER" \
  --swift-const-vals-list "$OUT/constvalues/appex-list.txt" \
  --compile-time-extraction
python3 - "$APPEX/Metadata.appintents/extract.actionsdata" <<'PYEOF'
import json, sys
d = json.load(open(sys.argv[1]))
cfg = {"RecentWidgetConfigIntent",
       "PinnedWidgetConfigIntent",
       "TodoWidgetConfigIntent",
       "WeatherWidgetConfigIntent"}
assert set(d["actions"]) == cfg | {
    "ToggleTodoWidgetIntent"}, d["actions"].keys()
assert [e["identifier"] for e in d["enums"]] == \
    ["WidgetRowCap"], d["enums"]
assert [c["identifier"]
        for c in d["enums"][0]["cases"]] == \
    ["auto", "two", "three", "five"]
def defaults(aid):
    out = {}
    for par in d["actions"][aid]["parameters"]:
        meta = par["typeSpecificMetadata"]
        i = meta.index(
            "LNValueTypeSpecificMetadataKeyDefaultValue")
        out[par["name"]] = meta[i + 1]
    return out
for aid in cfg:
    a = d["actions"][aid]
    assert a["isDiscoverable"] is False, aid
    assert a["outputFlags"] == 0, aid
for aid in ("RecentWidgetConfigIntent",
            "PinnedWidgetConfigIntent",
            "TodoWidgetConfigIntent"):
    assert defaults(aid)["rows"] == \
        {"string": {"wrapper": "auto"}}, aid
    rows = [p for p in d["actions"][aid]["parameters"]
            if p["name"] == "rows"][0]
    assert rows["valueType"] == {"linkEnumeration": {
        "wrapper": {"identifier": "WidgetRowCap"}}}, aid
assert defaults("TodoWidgetConfigIntent")[
    "hideChecked"] == {"int": {"wrapper": 0}}
assert defaults("WeatherWidgetConfigIntent") == {
    "showHourly": {"int": {"wrapper": 1}},
    "showSource": {"int": {"wrapper": 1}}}
print("appex appintents metadata injected "
      "(Toggle + 4 widget configuration intents, strict)")
PYEOF
# 工具在位由头部前置检查硬保证（E-B3），无条件执行。
"$ENTITLE" embed "$APPEX/MomentLiveOpsWidget" \
  "$HERE/MomentLiveOpsWidget.entitlements" \
  --info "$APPEX/Info.plist"
"$ENTITLE" validate "$APPEX/MomentLiveOpsWidget" \
  --info "$APPEX/Info.plist"
echo "widget extension injected (312 entitlements, validated)"
else
  echo "widget extension compiled + checked only, NOT bundled (BUNDLE_WIDGET_EXT=0; install root-fix)"
fi

# 封包硬断言（0.9.61 装机根治）：开关关闭时交付
# .app 内绝不允许出现 PlugIns/，在场即停构建、
# 不带病出包（与 verify [52] INS52-3 同锁）。
if [ "$BUNDLE_WIDGET_EXT" != 1 ] && [ -e "$APP/PlugIns" ]; then
  echo "FATAL: BUNDLE_WIDGET_EXT off but PlugIns present in app bundle" >&2
  exit 1
fi

rm -rf "$OUT/Payload" && mkdir -p "$OUT/Payload"
cp -r "$APP" "$OUT/Payload/"
IPA=$OUT/Moment-stage2.ipa
(cd "$OUT" && rm -f "$IPA" && zip -9 -qr "$IPA" Payload)
ls -la "$IPA"

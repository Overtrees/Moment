#!/bin/bash
# Moment arm64 iOS 模拟器 .app 构建（Revyl 云构建 recipe 内联执行；
# 本文件为同文留档，config 内嵌同一脚本以免未跟踪文件不上传）。
# 机制与设备包 build-app2.sh 等价：同源码集（除 widget appex 专属
# 三件 MomentLiveOpsWidget/MomentHomeWidgets/
# MomentHomeWidgetsBody.swift——生产主 App 不链接
# 此三件、只进 appex，sim 主集同口径排除）、同 Info.plist
# 键集（自 10-tail.sh heredoc 单源抽取）、同资源清单；差异仅目标
# 三元组/SDK/签名（模拟器 adhoc + aps entitlements）。
set -euo pipefail
ROOT="$PWD"
APP_DIR="$ROOT/rust/apps/ios/app"
OUT="$ROOT/build-sim"
APP="$OUT/Moment.app"
# bundle id 单源认 10-tail.sh Info.plist（烘焙签名身份后硬编旧 id 使 SSU 处理器拒生成）
BUNDLE_ID=$(sed -n 's|.*<key>CFBundleIdentifier</key><string>\([^<]*\)</string>.*|\1|p' "$APP_DIR/build-app2.d/10-tail.sh" | head -1)
test -n "$BUNDLE_ID"
echo "== env =="; pwd; uname -a; xcodebuild -version; xcrun swiftc --version | head -2
SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
echo "SDK=$SDK"

echo "== rust ffi (aarch64-apple-ios-sim) =="
export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v cargo >/dev/null 2>&1; then
  curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs | sh -s -- -y --profile minimal
  export PATH="$HOME/.cargo/bin:$PATH"
fi
rustc --version; cargo --version
# target 已装不重复 rustup 网络检查（CI 预装钉版工具链）
rustup target list --installed 2>/dev/null | grep -qx aarch64-apple-ios-sim \
  || rustup target add aarch64-apple-ios-sim
T_CARGO=$SECONDS
cargo build --manifest-path "$ROOT/rust/Cargo.toml" -p moment-ffi \
  --target aarch64-apple-ios-sim --profile sim
echo "PHASE cargo elapsed=$((SECONDS-T_CARGO))s"
FFI="$ROOT/rust/target/aarch64-apple-ios-sim/sim/libmoment_ffi.a"
test -f "$FFI"; ls -lh "$FFI"

build_appintents_metadata() {
echo "== AppIntents metadata =="
# 系统发现 Intents 需 Metadata.appintents（任务37 尾巴）：
# swift-frontend const 抽取 + appintentsmetadataprocessor。
# 协议表自备入仓（appintents-protocols.json，裸协议名
# JSON 数组，内容同 Xcode SWIFT_EMIT_CONST_VALUE_PROTOCOLS
# 15+2；Xcode 按 target 生成该表、无 toolchain 固定路径）。
# 抽取只认 primary 文件：以桩依赖单编 MomentIOS27.swift
# （实体/意图声明面与真身同文，桩只补 Diag/Library/
# MemoItem/BlockState）；意图声明面若迁出该文件，下方
# 守卫硬停，防元数据静默缺项。
# 守卫分面（2027-01-02）：主 App 声明面只认
# MomentIOS27.swift；MomentHomeWidgets.swift
# （四型配置意图）与 MomentLiveOpsWidget.swift
# （ToggleTodoWidgetIntent）为 appex 面，sim
# 包无 appex、其元数据由真机链双 primary
# 抽取入 appex，不入主 App 面。
if grep -lE ': (AppIntent|WidgetConfigurationIntent|AppEntity|AppEnum|AppShortcutsProvider|EntityQuery|EntityStringQuery|IndexedEntity)\b' \
    "$APP_DIR"/*.swift | grep -vE 'Moment(IOS27|HomeWidgets|LiveOpsWidget)\.swift$' | grep -q .; then
  echo "FATAL: AppIntents 声明面迁出 MomentIOS27.swift，元数据抽取面须同步扩" >&2
  exit 1
fi
# appex 面分面守卫（2027-01-02 线2）：四型配置
# 意图+AppIntentConfiguration 恒在 HomeWidgets
# （sim 包无 appex、其元数据由真机链 10-tail
# 严格生成入 appex，不入主 App 面）；配置面
# 回退静态配置或配置意图缺型即硬停，防 sim
# 绿掩盖真机配置面漂移。
for cfg in RecentWidgetConfigIntent \
    PinnedWidgetConfigIntent \
    TodoWidgetConfigIntent \
    WeatherWidgetConfigIntent; do
  grep -q "struct $cfg: WidgetConfigurationIntent" \
    "$APP_DIR/MomentHomeWidgets.swift" \
    || { echo "FATAL: appex 配置意图缺 $cfg" >&2; exit 1; }
done
grep -q 'AppIntentConfiguration(' \
  "$APP_DIR/MomentHomeWidgets.swift" \
  || { echo "FATAL: 四型回退静态配置" >&2; exit 1; }
if grep -q 'StaticConfiguration(' \
    "$APP_DIR/MomentHomeWidgets.swift"; then
  echo "FATAL: 四型回退静态配置" >&2; exit 1
fi
mkdir -p "$OUT/conststub" "$OUT/constvalues"
cp "$ROOT/scripts/appintents_stubs.swift" \
  "$OUT/conststub/stubs.swift"
FRONTEND="$(xcrun --find swiftc | sed 's|/swiftc$|/swift-frontend|')"
"$FRONTEND" -frontend -c "$OUT/conststub/stubs.swift" \
  -primary-file "$APP_DIR/MomentIOS27.swift" \
  -target arm64-apple-ios17.0-simulator -sdk "$SDK" \
  -module-name MomentMain -swift-version 5 -parse-as-library -Onone -D MOMENT_SIM_SCREENSHOTS -g \
  -const-gather-protocols-file "$APP_DIR/appintents-protocols.json" \
  -emit-const-values-path "$OUT/constvalues/MomentIOS27.swiftconstvalues" \
  -o "$OUT/conststub/ios27.o"
test -s "$OUT/constvalues/MomentIOS27.swiftconstvalues"
grep -q 'CreateNoteIntent' "$OUT/constvalues/MomentIOS27.swiftconstvalues"
printf '%s\n' "$OUT/constvalues/MomentIOS27.swiftconstvalues" \
  > "$OUT/constvalues/list.txt"
printf '%s\n' "$APP_DIR/MomentIOS27.swift" > "$OUT/constvalues/sources.txt"
xcrun appintentsmetadataprocessor \
  --output "$APP" \
  --toolchain-dir "$(xcrun --find swiftc | sed 's|/usr/bin/swiftc||')" \
  --module-name MomentMain \
  --sdk-root "$SDK" \
  --xcode-version "$(xcodebuild -version | head -1 | awk '{print $2}')" \
  --platform-family iOS \
  --deployment-target 17.0 \
  --bundle-identifier "$BUNDLE_ID" \
  --target-triple arm64-apple-ios17.0-simulator \
  --source-file-list "$OUT/constvalues/sources.txt" \
  --swift-const-vals-list "$OUT/constvalues/list.txt" \
  --compile-time-extraction
test -d "$APP/Metadata.appintents"
ls -la "$APP/Metadata.appintents"
grep -rl 'CreateNoteIntent' "$APP/Metadata.appintents" \
  || { echo "FATAL: Metadata.appintents 缺 CreateNoteIntent" >&2; exit 1; }
echo "APPINTENTS METADATA OK"
}
build_assets_car() {
echo "== Assets.car via actool =="
CARWORK="$OUT/carbuild"; mkdir -p "$CARWORK/out"
cp -R "$APP_DIR/icon-src/moment.icon" "$CARWORK/AppIcon.icon"
cp -R "$APP_DIR/icon-src/Assets.xcassets" "$CARWORK/Assets.xcassets"
mkdir -p "$CARWORK/Assets.xcassets/LaunchBackground.imageset"
cp "$APP_DIR/icon-src/LaunchBackground-light.png" \
   "$CARWORK/Assets.xcassets/LaunchBackground.imageset/"
cp "$APP_DIR/icon-src/LaunchBackground-dark.png" \
   "$CARWORK/Assets.xcassets/LaunchBackground.imageset/"
cat > "$CARWORK/Assets.xcassets/Contents.json" <<'JSON'
{ "info" : { "author" : "xcode", "version" : 1 } }
JSON
xcrun actool --compile "$CARWORK/out" \
  --platform iphonesimulator \
  --minimum-deployment-target 17.0 \
  --app-icon AppIcon \
  --target-device iphone \
  --enable-icon-stack-fallback-generation NO \
  --output-partial-info-plist "$CARWORK/out/partial.plist" \
  --output-format human-readable-text \
  "$CARWORK/Assets.xcassets" "$CARWORK/AppIcon.icon"
cp "$CARWORK/out/Assets.car" "$APP/Assets.car"
}
echo "== swift compile+link =="
rm -rf "$OUT"; mkdir -p "$APP"
SOURCES=()
for f in "$APP_DIR"/*.swift; do
  case "$(basename "$f")" in
    MomentLiveOpsWidget.swift) echo "skip appex-only: $f" ;;
    MomentHomeWidgets.swift) echo "skip appex-only: $f" ;;
    MomentHomeWidgetsBody.swift) echo "skip appex-only: $f" ;;
    *) SOURCES+=("$f") ;;
  esac
done
# actool/AppIntents 与 swift 编译无依赖(distinct 输出面),并行;
# 须在 rm -rf "$OUT" 之后起,防竞态删 carbuild
build_assets_car > "$OUT-actool.log" 2>&1 & ACTOOL_PID=$!
build_appintents_metadata > "$OUT-metadata.log" 2>&1 & META_PID=$!
T_SWIFT=$SECONDS
echo "swift sources: ${#SOURCES[@]} + bindings"
xcrun swiftc \
  -target arm64-apple-ios17.0-simulator -sdk "$SDK" \
  -module-name MomentMain -swift-version 5 -parse-as-library -Osize -Xlinker -dead_strip -num-threads "$(sysctl -n hw.ncpu 2>/dev/null || echo 4)" -D MOMENT_SIM_SCREENSHOTS -D MOMENT_BRIDGE_TESTS -g \
  -I "$ROOT/rust/apps/ios/bindings" \
  -Xcc -fmodule-map-file="$ROOT/rust/apps/ios/bindings/moment_ffiFFI.modulemap" \
  "${SOURCES[@]}" "$ROOT/rust/apps/ios/bindings/moment_ffi.swift" \
  "$FFI" \
  -framework SwiftUI -framework WebKit -framework UIKit \
  -framework Foundation -framework CoreLocation -framework PDFKit \
  -framework Vision -framework CoreFoundation -framework Security \
  -framework AVKit -framework PhotosUI -framework ImageIO \
  -framework UniformTypeIdentifiers -framework UserNotifications \
  -framework ActivityKit -framework WidgetKit -framework AppIntents -framework CoreSpotlight -framework Intents -Xlinker -weak_framework -Xlinker FoundationModels \
  -lc++ -liconv \
  -o "$APP/Moment"
echo "PHASE swift elapsed=$((SECONDS-T_SWIFT))s"
chmod 755 "$APP/Moment"
# strip 本地符号（swift 符号表是大头）：install
# 拷贝/签名校验量随体积降；截图判读不需符号。
ls -lh "$APP/Moment"
# 未 strip 副本留仓根供崩溃帧 atos 符号化（CI 判别用，
# 不进 .app 包体）。
cp "$APP/Moment" "$OUT/Moment.unstripped"
xcrun strip -x "$APP/Moment" || strip -x "$APP/Moment"
ls -lh "$APP/Moment"
T_WAIT=$SECONDS
wait "$ACTOOL_PID" || { cat "$OUT-actool.log"; echo "FATAL actool" >&2; exit 1; }
wait "$META_PID" || { cat "$OUT-metadata.log"; echo "FATAL appintents metadata" >&2; exit 1; }
cat "$OUT-actool.log" "$OUT-metadata.log"
echo "PHASE parallel-wait elapsed=$((SECONDS-T_WAIT))s"

echo "== Info.plist (single-source from 10-tail.sh) =="
awk "/^cat > \"\\\$APP\/Info.plist\" <<'PLIST'/{f=1;next} f&&/^PLIST\$/{exit} f" \
  "$APP_DIR/build-app2.d/10-tail.sh" > "$APP/Info.plist"
test -s "$APP/Info.plist"
plutil -lint "$APP/Info.plist"
python3 "$ROOT/scripts/gen_infoplist_strings.py" "$APP"
# App Intents 五语 .strings（线 AY，与真机链共读生成单源）
python3 "$ROOT/scripts/gen_appintents_strings.py" "$APP"

echo "== AppIntents SSU assets (Siri flexible matching) =="
# 线 BR：Siri 灵活匹配（语义相似索引）资产由 Xcode
# 构建期 appintentsnltrainingprocessor 训练生成并随
# 包分发；Linux 真机链无此处理器，资产在此（Mac
# Xcode 链）以 Apple 真处理器生成入 sim 包，再收割
# 入仓供真机链拷贝（资产与架构无关，xcspec
# IsArchitectureNeutral）。处理器缺失即硬停——无资
# 产的包 Siri 只剩精确匹配，静默降级不许出包面。
SSU_TOOL="$(xcrun --find appintentsnltrainingprocessor 2>/dev/null || true)"
if [ -z "$SSU_TOOL" ]; then
  echo "FATAL: appintentsnltrainingprocessor not found via xcrun" >&2
  xcrun --find appintentsmetadataprocessor || true
  exit 1
fi
echo "SSU tool: $SSU_TOOL"
mkdir -p "$OUT/ssu"
"$SSU_TOOL" \
  --infoplist-path "$APP/Info.plist" \
  --temp-dir-path "$OUT/ssu" \
  --bundle-id "$BUNDLE_ID" \
  --product-path "$APP" \
  --extracted-metadata-path "$APP/Metadata.appintents" \
  --archive-ssu-assets
echo "-- ssu temp dir --"; find "$OUT/ssu" -type f | head -20
echo "-- app bundle ssu-related files --"
find "$APP" -iname "*ssu*" -o -path "*Metadata.appintents*" | sort
# 收割面：把 SSU 产物清单落 sidecar 供入仓对账
# （真机链按清单拷贝，verify 锁清单与包内一致）。
find "$APP" -type f \( -iname "*ssu*" -o -path "*Metadata.appintents/*" \) \
  | sed "s|^$APP/||" | sort > "$OUT/ssu-manifest.txt"
cat "$OUT/ssu-manifest.txt"


echo "== resources =="
cp "$APP_DIR/assets/native-splash/MomentSplash-light-vector.json" "$APP/"
cp "$APP_DIR/assets/native-splash/MomentSplash-dark-vector.json" "$APP/"
mkdir -p "$APP/lang" "$APP/mathjax"
cp "$ROOT/rust/apps/web/lang"/*.json "$APP/lang/"
python3 - "$APP_DIR/assets/mathjax/mathjax-svg.js" "$APP/mathjax/mathjax-svg.js.deflate" <<'PYEOF'
import sys, zlib
src = open(sys.argv[1], "rb").read()
c = zlib.compressobj(9, zlib.DEFLATED, -15)
open(sys.argv[2], "wb").write(c.compress(src) + c.flush())
PYEOF
cp "$APP_DIR/assets/mathjax/VERSION" "$APP/mathjax/"

echo "== app size breakdown =="
du -sh "$APP"; du -sh "$APP"/* | sort -rh | head -12
echo "== adhoc sign with entitlements =="
codesign --force --sign - "$APP"
codesign --verify --verbose=2 "$APP"

echo "== assertions =="
file "$APP/Moment"
# Mach-O 平台必须是 iossimulator（LC_BUILD_VERSION platform=7）
python3 - "$APP/Moment" <<'PY'
import struct, sys
d = open(sys.argv[1], 'rb').read()
assert d[:4] == b'\xcf\xfa\xed\xfe', 'not 64-bit Mach-O'
ncmds = struct.unpack_from('<I', d, 16)[0]
off, plat = 32, None
for _ in range(ncmds):
    cmd, size = struct.unpack_from('<II', d, off)
    if cmd == 0x32:  # LC_BUILD_VERSION
        plat = struct.unpack_from('<I', d, off + 8)[0]
    off += size
print('LC_BUILD_VERSION platform =', plat)
assert plat == 7, f'platform {plat} != 7 (iossimulator)'
PY
for k in CFBundleIdentifier CFBundleExecutable CFBundleShortVersionString MinimumOSVersion; do
  echo "$k = $(plutil -extract "$k" raw "$APP/Info.plist")"
done
test "$(plutil -extract CFBundleIdentifier raw "$APP/Info.plist")" = "$BUNDLE_ID"
test -s "$APP/Assets.car"
test -s "$APP/lang/zh-CN.json"
for loc in zh-Hans zh-Hant en ja ko; do
  test -s "$APP/$loc.lproj/InfoPlist.strings" || { echo "FATAL: $loc.lproj InfoPlist.strings 缺失" >&2; exit 1; }
  test -s "$APP/$loc.lproj/Localizable.strings" || { echo "FATAL: $loc.lproj Localizable.strings 缺失" >&2; exit 1; }
  test -s "$APP/$loc.lproj/AppShortcuts.strings" || { echo "FATAL: $loc.lproj AppShortcuts.strings 缺失" >&2; exit 1; }
done
python3 - "$APP/zh-Hans.lproj/AppShortcuts.strings" <<'PYEOF'
import sys
body = open(sys.argv[1], 'rb').read().decode('utf-16')
assert '在 ${applicationName} 中新建笔记' in body, body
assert '在 ${applicationName} 中打开笔记' in body, body
print('zh-Hans AppShortcuts.strings OK (phrases localized)')
PYEOF
python3 - "$APP/en.lproj/InfoPlist.strings" <<'PYEOF'
import sys
body = open(sys.argv[1], 'rb').read().decode('utf-16')
assert 'Show the weather' in body, body
assert not any('\u4e00' <= c <= '\u9fff' for c in body), body
print('en InfoPlist.strings OK (no CJK)')
PYEOF
test -s "$APP/mathjax/mathjax-svg.js.deflate"
test -s "$APP/MomentSplash-light-vector.json"
test ! -e "$APP/PlugIns"
ls -la "$APP"
echo "SIM BUILD OK"

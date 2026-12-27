#!/usr/bin/env bash
# iOS 出包机预检（本机 / 构建机同构）。不构建 App，只核工具债。
# 用法：bash rust/apps/ios/tools/doctor_ios_native.sh
# 权威步骤见 docs/WORKFLOW.md §2.3 / §2.6。
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
IOSDIR=$(cd "$HERE/.." && pwd)
ROOT=$(cd "$IOSDIR/../.." && pwd)
NATIVE="${IOS_NATIVE:-$HOME/ios-native}"
SDK="${SDKROOT:-$NATIVE/iPhoneOS27.2.sdk}"
SKILL="${IOS_DEV_SKILL:-$HOME/workspace/custom-skills/ios-build/references/linux}"
ok=0; bad=0
pass() { echo "  ✓ $*"; ok=$((ok+1)); }
fail() { echo "  ✗ $*" >&2; bad=$((bad+1)); }

echo "== doctor_ios_native =="
echo "NATIVE=$NATIVE"
echo "SDK=$SDK"

# --- host packages ---
if command -v zip >/dev/null 2>&1; then pass "zip on PATH"; else fail "zip missing (apt/brew install zip — build-app2 Payload 封包需要)"; fi
if command -v python3 >/dev/null 2>&1; then pass "python3"; else fail "python3 missing"; fi

# --- toolchain tree ---
[ -d "$NATIVE/swift-6.4.2-RELEASE-ubuntu22.04" ] && pass "Swift 6.4.2 tree" || fail "Swift tree missing under $NATIVE"
[ -d "$SDK" ] && pass "iPhoneOS27.2.sdk" || fail "SDK missing: $SDK"
[ -d "$NATIVE/swift-resource" ] && pass "swift-resource" || fail "swift-resource missing"
[ -d "$NATIVE/mods" ] && pass "mods/" || fail "mods/ missing (compile swiftmodules first)"

# clang: prefer llvm-18 path Moment scripts hardcode; accept 19 shim
if [ -x "$HOME/tools/wasi-sdk/bin/clang" ]; then
  pass "clang at ~/tools/wasi-sdk/bin (home 持久层)"
elif [ -x /usr/lib/llvm-18/bin/clang ]; then
  pass "clang at /usr/lib/llvm-18/bin (or shim→19)"
elif [ -x /usr/lib/llvm-19/bin/clang ]; then
  fail "llvm-19 present but /usr/lib/llvm-18/bin/clang missing — create shim symlinks (see WORKFLOW §2.6)"
else
  fail "neither llvm-18 nor llvm-19 clang found"
fi
if [ -x "$HOME/tools/wasi-sdk/bin/ld64.lld" ] || [ -x /usr/lib/llvm-18/bin/ld64.lld ] || [ -x /usr/lib/llvm-19/bin/ld64.lld ]; then
  pass "ld64.lld available"
else
  fail "ld64.lld missing"
fi

# --- bin tools ---
if [ -x "$NATIVE/bin/macho-entitle" ]; then
  if "$NATIVE/bin/macho-entitle" 2>&1 | head -1 | grep -q embed; then
    pass "macho-entitle executable"
  else
    # CLI prints usage to stderr and exits 2 — still OK if file is the tool
    pass "macho-entitle present ($NATIVE/bin/macho-entitle)"
  fi
else
  fail "macho-entitle missing — install: cp $HERE/macho_entitle.py $NATIVE/bin/macho-entitle && chmod +x …"
fi
[ -x "$NATIVE/bin/accord" ] && pass "accord" || fail "accord missing (Assets.car; verify [8] will red)"
# accord patch 在位判别（2026-12-27 273 图标空白根治）：
# 只查可执行不够——未 patch accord 会吞 legacy 三外观，
# 旧系统图标空白。用仓内 icon-src 试编，inspect 须见
# legacy Part220×3，否则 fail 并指 build_accord.sh。
if [ -x "$NATIVE/bin/accord" ] && [ -f "$IOSDIR/app/icon-src/moment.icon/icon.json" ]; then
  _carwork=$(mktemp -d)
  cp -R "$IOSDIR/app/icon-src/moment.icon" "$_carwork/AppIcon.icon"
  cp -R "$IOSDIR/app/icon-src/Assets.xcassets" "$_carwork/Assets.xcassets"
  if "$NATIVE/bin/accord" --compile "$_carwork/out" \
       --platform iphoneos --minimum-deployment-target 17.0 \
       --app-icon AppIcon --target-device iphone --xcode-version 26 \
       --enable-icon-stack-fallback-generation NO \
       --output-partial-info-plist "$_carwork/out/partial.plist" \
       --output-format human-readable-text \
       "$_carwork/Assets.xcassets" "$_carwork/AppIcon.icon" >/dev/null 2>&1 \
     && [ "$("$NATIVE/bin/accord" inspect "$_carwork/out/Assets.car" 2>/dev/null | grep -c 'Part=220' || true)" -eq 3 ]; then
    pass "accord patched (legacy Part220x3 trial compile)"
  else
    fail "accord 未 patch（吞 legacy，图标空白）— run: bash $HERE/accord/build_accord.sh"
  fi
  rm -rf "$_carwork"
fi
[ -x "$NATIVE/bin/ios-clang-link" ] || [ -x "$NATIVE/bin/ld64.lld" ] && pass "FFI linker wrapper (ios-clang-link or ld64.lld)" || fail "FFI linker wrapper missing"

# xcrun shim (cc-rs on Linux)
if command -v xcrun >/dev/null 2>&1 || [ -x "$NATIVE/bin/xcrun" ]; then
  pass "xcrun shim available"
else
  fail "xcrun shim missing (cc-rs libsqlite3-sys needs it on Linux; see WORKFLOW §2.6)"
fi

# --- UIKitCore.tbd patch ---
UC="$SDK/System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore.tbd"
if [ -f "$UC" ] && grep -q '_\$s5UIKit16UITraitOverridesVMa' "$UC"; then
  pass "UIKitCore.tbd traitOverrides symbols present"
else
  fail "UIKitCore.tbd missing traitOverrides symbols — run: python3 $HERE/patch_uikitcore_tbd.py --sdk $SDK"
fi

# --- stub availability true implementation (fb4cb3ab 整替旧阈值桩) ---
STUB="$IOSDIR/src/stub.c"
if [ -f "$STUB" ] && grep -q '_availability_version_check' "$STUB" && grep -q '__isPlatformVersionAtLeast' "$STUB"; then
  pass "stub.c availability true implementation (_availability_version_check)"
elif [ -f "$STUB" ]; then
  fail "stub.c present but not the _availability_version_check true implementation (old threshold stub breaks #available on device)"
else
  fail "stub.c missing at $STUB"
fi

# --- skill scripts ---
if [ -f "$SKILL/scripts/check-macho.py" ] && [ -f "$SKILL/scripts/pack-ipa.py" ]; then
  pass "ios-dev-linux skill scripts (check-macho, pack-ipa)"
else
  fail "skill scripts missing at $SKILL/scripts — symlink custom-skills/ios-build/references/linux"
fi

# --- repo tools present ---
[ -f "$HERE/macho_entitle.py" ] && pass "repo macho_entitle.py" || fail "repo tools/macho_entitle.py missing"
[ -f "$HERE/patch_uikitcore_tbd.py" ] && pass "repo patch_uikitcore_tbd.py" || fail "repo patch script missing"

echo "== result: $ok ok, $bad bad =="
[ "$bad" -eq 0 ]

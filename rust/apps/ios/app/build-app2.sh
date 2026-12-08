#!/bin/bash
# Moment 原生阶段 2 构建：SwiftUI 应用 + moment-ffi →
# Moment.app（bundle id com.canopies.moment）→ ipa。
# 链路同 spike/build-spike.sh（ios-dev-linux 口径）。
set -euo pipefail
TC=$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04
SDK=$HOME/ios-native/iPhoneOS27.2.sdk
RD=$HOME/ios-native/swift-resource
MODS=$HOME/ios-native/mods
SKILL=$HOME/workspace/custom-skills/ios-dev-linux
HERE=$(cd "$(dirname "$0")" && pwd)
IOSDIR=$(dirname "$HERE")
OUT=$HERE/build
mkdir -p "$OUT"
CLANG=${CLANG:-$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/clang}
[ -x "$CLANG" ] || CLANG=/usr/lib/llvm-18/bin/clang

# 出包链前置检查（2026-12-03 审计 E-B3 根治）：
# macho-entitle 是签名面硬依赖（主二进制 + widget
# appex 两处 embed/validate 皆经它）。缺失即硬停、
# 不开工——此前口径是嵌入段 echo 后继续产出无
# entitlements 的包、靠 verify [33] 事后拦：构建白
# 跑一整轮且产物面带病。改为入口即断；[33] 保留为
# 产物面事后锁（双层）。accord 缺失口径不变（图标
# 面有 verify [8] 兜底、非签名面，不在此列）。
ENTITLE="$HOME/ios-native/bin/macho-entitle"
if [ ! -x "$ENTITLE" ]; then
  echo "FATAL: macho-entitle NOT found at $ENTITLE" \
    "— 出包链硬停（entitlements 无法嵌入/校验，" \
    "拒绝产出签名面不全的包）" >&2
  exit 1
fi

XCC="-Xcc -I$SDK/usr/include -Xcc -fmodule-map-file=$SDK/usr/include/dispatch.modulemap -Xcc -fmodule-map-file=$IOSDIR/bindings/moment_ffiFFI.modulemap"
# Bridge 测试面隔离（波次 2）：默认生产包不定义
# MOMENT_BRIDGE_TESTS，52 个测试面文件（UITest/
# Scenarios/ExportProbe）整面不编入；smoke/桥验
# 证包显式 MOMENT_BRIDGE_TESTS=1 开启。
BRIDGE_TEST_FLAG=""
if [ "${MOMENT_BRIDGE_TESTS:-0}" = "1" ]; then
  BRIDGE_TEST_FLAG="-D MOMENT_BRIDGE_TESTS"
  echo "== build-app2: MOMENT_BRIDGE_TESTS=1（桥测试面包）=="
else
  echo "== build-app2: 生产包（Bridge 测试面不编入）=="
fi
COMMON="$BRIDGE_TEST_FLAG -target arm64-apple-ios17.0 -sdk $SDK -resource-dir $RD -module-cache-path $HOME/ios-native/swift-cache -module-name MomentMain -swift-version 5 -parse-as-library -Onone -I$MODS -I$IOSDIR/bindings $XCC"

# ── 编译遍与尾段分段（build-app2.d/，按族拆分、
# 按序 source；与原单文件同序同文，切分账见
# docs/reports/refactor_build_scripts_20261203.md）──
. "$HERE/build-app2.d/01-core.sh"
. "$HERE/build-app2.d/02-bridge.sh"
. "$HERE/build-app2.d/03-uitest.sh"
. "$HERE/build-app2.d/04-scenarios.sh"
. "$HERE/build-app2.d/05-misc-export.sh"
. "$HERE/build-app2.d/06-media-math.sh"
. "$HERE/build-app2.d/07-editor-lib.sh"
. "$HERE/build-app2.d/08-editor-model.sh"
. "$HERE/build-app2.d/09-home-status.sh"
. "$HERE/build-app2.d/10-tail.sh"

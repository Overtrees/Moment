#!/bin/bash
# Moment 原生阶段 2 构建：SwiftUI 应用 + moment-ffi →
# Moment.app（bundle id com.canopies.moment）→ ipa。
# 链路为 ios-dev-linux 口径（swift-frontend 编目标文件
# → clang + ld64.lld 链接 → 组 .app → 核包）。
set -euo pipefail
TC=$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04
SDK=$HOME/ios-native/iPhoneOS27.2.sdk
RD=$HOME/ios-native/swift-resource
MODS=$HOME/ios-native/mods
SKILL=$HOME/workspace/custom-skills/ios-build/references/linux
HERE=$(cd "$(dirname "$0")" && pwd)
IOSDIR=$(dirname "$HERE")
OUT=$HERE/build
mkdir -p "$OUT"
# 出包隔离（2026-12-28 根治，取代 281 快照守卫
# 硬停）：各段 primary 遍顺序编译、链接在尾段，
# 在落码树构建时 main 中途推进使早段 .o 旧、晚段
# .o 新混编（editorKbBottomPad 链接红定因），守卫
# 硬停又使整轮重跑、出包与落码互扰。机制整替：
# 入口把当刻源码（HEAD+dirty+未跟踪，认 gitignore）
# 封成独立快照源树，构建只读快照树，落码树此后
# 怎么推进都不进本包；产物回拷落码树 build/。
# 快照封存前后源哈希复核，不一致有界重试封存，
# 封存成功后构建永不因落码推进重跑。
REPO_ROOT=$(cd "$HERE/../../../.." && pwd)
src_snapshot() {
  if [ "${MOMENT_BUILD_ISOLATED:-0}" = "1" ]; then
    (cd "$REPO_ROOT" && find . -type f \
      -not -path './rust/target/*' \
      -not -path './rust/apps/ios/app/build/*' \
      -not -path './node_modules/*' -print0 \
      | sort -z | xargs -0 -r sha256sum \
      | sha256sum | cut -d' ' -f1)
  else
    (cd "$REPO_ROOT" && {
      git rev-parse HEAD
      git status --porcelain
      git diff HEAD --binary
      git ls-files --others --exclude-standard -z \
        | sort -z | xargs -0 -r sha256sum
    } | sha256sum | cut -d' ' -f1)
  fi
}
if [ "${MOMENT_BUILD_ISOLATED:-0}" != "1" ]; then
  SNAP_ROOT=${MOMENT_PACKAGE_SNAPSHOT_ROOT:-$HOME/workspace/.moment-package-snapshots}
  mkdir -p "$SNAP_ROOT"
  SNAP_DIR=""; SNAP_TREE=""; SNAP_HEAD=""; SRC_SNAPSHOT=""
  for attempt in 1 2 3; do
    before=$(src_snapshot)
    SNAP_HEAD=$(cd "$REPO_ROOT" && git rev-parse HEAD)
    tmp_index=$(mktemp)
    rm -f "$tmp_index"
    (cd "$REPO_ROOT" && GIT_INDEX_FILE="$tmp_index" git read-tree HEAD \
      && GIT_INDEX_FILE="$tmp_index" git add -A -- . \
      && git ls-files 'rust/target*' \
           | GIT_INDEX_FILE="$tmp_index" xargs -r git rm -r -q --cached --ignore-unmatch --)
    SNAP_TREE=$(cd "$REPO_ROOT" && GIT_INDEX_FILE="$tmp_index" git write-tree)
    rm -f "$tmp_index"
    after=$(src_snapshot)
    if [ "$before" = "$after" ]; then SRC_SNAPSHOT=$before; break; fi
    echo "== build-app2: 封存期间源码变化，重封（$attempt/3）=="
  done
  if [ -z "$SRC_SNAPSHOT" ]; then
    echo "FATAL: 源码持续变化无法封存快照（3 次），稍后再出包" >&2
    exit 1
  fi
  SNAP_DIR=$(mktemp -d "$SNAP_ROOT/pkg-${SNAP_HEAD:0:8}-${SNAP_TREE:0:8}-XXXXXX")
  mkdir -p "$SNAP_DIR/src"
  (cd "$REPO_ROOT" && git archive "$SNAP_TREE") | tar -x -C "$SNAP_DIR/src"
  printf 'head=%s\ntree=%s\nsrc_snapshot=%s\nsealed_at=%s\n' \
    "$SNAP_HEAD" "$SNAP_TREE" "$SRC_SNAPSHOT" "$(date -Iseconds)" \
    > "$SNAP_DIR/SNAPSHOT.txt"
  echo "== build-app2: 隔离快照 $SNAP_DIR（HEAD ${SNAP_HEAD:0:8} tree ${SNAP_TREE:0:8}）=="
  if [ "${1:-}" = "--snapshot-only" ]; then
    echo "$SNAP_DIR"
    exit 0
  fi
  set +e
  MOMENT_BUILD_ISOLATED=1 bash "$SNAP_DIR/src/rust/apps/ios/app/build-app2.sh" "$@"
  rc=$?
  set -e
  if [ -d "$SNAP_DIR/src/rust/apps/ios/app/build" ]; then
    mkdir -p "$OUT"
    cp -a "$SNAP_DIR/src/rust/apps/ios/app/build/." "$OUT/"
    cp "$SNAP_DIR/SNAPSHOT.txt" "$OUT/SNAPSHOT.txt"
  fi
  if [ $rc -eq 0 ] && [ "${MOMENT_KEEP_PACKAGE_SNAPSHOT:-0}" != "1" ]; then
    rm -rf "$SNAP_DIR"
  else
    echo "== build-app2: 快照保留 $SNAP_DIR（rc=$rc）=="
  fi
  exit $rc
fi
SRC_SNAPSHOT=$(src_snapshot)
echo "== build-app2: 隔离构建源码哈希 $SRC_SNAPSHOT =="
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
# 包体瘦身（2026-12-15 用户裁定全套）：生产档
# -Osize（原 -Onone 调试档，代码段与运行时性能
# 同步受益）；模拟器链 revyl-sim-build.sh 同档，
# audit 验的即生产优化档行为。
COMMON="$BRIDGE_TEST_FLAG -target arm64-apple-ios17.0 -sdk $SDK -resource-dir $RD -module-cache-path $HOME/ios-native/swift-cache -module-name MomentMain -swift-version 5 -parse-as-library -Osize -I$MODS -I$IOSDIR/bindings $XCC"

# FFI 静态库现编 + checksum 双侧奇偶门（0.9.133 真机
# 闪退根治）：此前本链直接链接 target/ 存量
# libmoment_ffi.a——bindings 随 API 面（含 doc 注释）
# 更新而静态库陈旧时，UniFFI checksum 不等，首个 FFI
# 调用（开库·FFI）即 fatalError，模拟器链 cargo 现编
# 恒绿掩盖此面。机制整替：出包链自带 cargo 增量重建
# （新鲜时秒级），且链接前对静态库、链接后对产物
# （10-tail）双跑奇偶门，不等硬停禁止出包。
FFI_LIB="$IOSDIR/../../target/aarch64-apple-ios/ios/libmoment_ffi.a"
echo "== build-app2: 重建 FFI 静态库（cargo 增量）=="
export PATH="$HOME/.cargo/bin:$HOME/ios-native/bin:$TC/usr/bin:$PATH"
export CC_aarch64_apple_ios="clang -target arm64-apple-ios17.0 -isysroot $SDK"
export AR_aarch64_apple_ios=$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/llvm-ar
export CARGO_TARGET_AARCH64_APPLE_IOS_LINKER="$HOME/ios-native/bin/ld64.lld"
(cd "$IOSDIR/../.." && cargo build -p moment-ffi --lib \
  --target aarch64-apple-ios --profile ios 2>&1 | tail -2)
test -f "$FFI_LIB"
python3 "$IOSDIR/../../../scripts/check_ffi_checksum_parity.py" \
  "$IOSDIR/bindings/moment_ffi.swift" "$FFI_LIB"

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
if [ "$(src_snapshot)" != "$SRC_SNAPSHOT" ]; then
  echo "FATAL: 隔离快照树构建中途被改（$SRC_SNAPSHOT" \
    "→ $(src_snapshot)），新旧 .o 混编禁止链接" >&2
  exit 1
fi
. "$HERE/build-app2.d/10-tail.sh"

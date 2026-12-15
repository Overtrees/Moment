#!/usr/bin/env bash
# 构建并安装 patched accord（Assets.car 合并形态的工具链真源，
# 2026-12-15 用户裁定「合并+iphone-only」）。
#
# 上游：MiloLug/dine-accord v2.4.0，钉 commit
# 405ddf992c5837e55b51b41cb742f165e1bfe378。patch 一行
# （accord-merged-icon.patch）：--enable-icon-stack-fallback-
# generation NO 时不跳过与 .icon 同名的 .appiconset，复刻
# Xcode 26.0 行为——图层栈（Part245 facet）与中值去噪 legacy
# 扁平图（Part220）同 Identifier 并存；未 patch 的 accord
# （及 Xcode 26.1+ actool）会吞掉同名 appiconset，旧系统
# 无图标面。机制账见 docs/reports/fix_ios_assets_car_slim_
# 20261215.md 与本目录 README.md。
#
# 用法：bash build_accord.sh
#   ACCORD_SRC=<已有 dine-accord checkout> 时跳过 clone
#   （离线/复现用，须为钉住的 commit，脚本会核对）。
#   ACCORD_DEST=<路径> 改安装位（默认 ~/ios-native/bin/accord，
#   build-app2.d/10-tail.sh 的消费位）。二进制不入仓。
set -euo pipefail
export PATH="$HOME/.cargo/bin:$PATH"
HERE="$(cd "$(dirname "$0")" && pwd)"
PIN=405ddf992c5837e55b51b41cb742f165e1bfe378
DEST="${ACCORD_DEST:-$HOME/ios-native/bin/accord}"
WORK="$(mktemp -d "$HOME/.tmp/accord-build.XXXXXX" 2>/dev/null || mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

if [ -n "${ACCORD_SRC:-}" ]; then
  cp -R "$ACCORD_SRC" "$WORK/src"
else
  git clone --quiet https://github.com/MiloLug/dine-accord "$WORK/src"
fi
cd "$WORK/src"
HEAD="$(git rev-parse HEAD 2>/dev/null || echo none)"
if [ "$HEAD" != "$PIN" ]; then
  git checkout --quiet "$PIN" 2>/dev/null || {
    echo "FATAL: accord 源码不在钉住 commit $PIN（现 $HEAD），拒绝构建" >&2
    exit 1
  }
fi
git checkout --quiet -- . 2>/dev/null || true
git apply "$HERE/accord-merged-icon.patch"
echo "patched accord: dine-accord v2.4.0 @ $PIN + accord-merged-icon.patch"
cargo build --release --quiet
mkdir -p "$(dirname "$DEST")"
cp target/release/accord "$DEST"
chmod +x "$DEST"
echo "installed: $DEST"
sha256sum "$DEST" || shasum -a 256 "$DEST"

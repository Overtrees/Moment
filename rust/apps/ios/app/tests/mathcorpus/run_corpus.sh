#!/bin/bash
# 公式语料全量复跑（refactor_math_jsc_svg 门五
# 账一）：111 条语料在生产链本地真跑——归一
# 化取自生产源码 MomentMathEngine.swift 的
# MathTexNormalize（awk 提取 + 宿主 swiftc
# 编译为 normtool，零复刻）；convert 取自生
# 产资产 assets/mathjax/mathjax-svg.js（vm
# 无头载入，与 JSC 同为无 DOM 环境）。逐条
# 与 expected.json 对账：同渲零失败、同败映
# 射抛错、& 归一化后可渲、align 增项可渲、
# 全量双转确定性、方言普查不出栅格子集。
# 用法：bash run_corpus.sh（在 tests/mathcorpus
# 目录或任意目录均可，路径自解析）。
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
APP="$(cd "$HERE/../.." && pwd)"
SWIFTC="${SWIFTC:-$HOME/ios-native/swift-6.4.2-RELEASE-ubuntu22.04/usr/bin/swiftc}"
[ -x "$SWIFTC" ] || SWIFTC="$(command -v swiftc || true)"
[ -n "$SWIFTC" ] && [ -x "$SWIFTC" ] || {
  echo "swiftc not found" >&2; exit 1; }
command -v node >/dev/null || {
  echo "node not found" >&2; exit 1; }
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
# 提取生产归一化实现（顶层 enum，收尾 } 在
# 列 0——verify [189] 同口径锁此形态）。
awk '/^enum MathTexNormalize \{/{f=1} f{print}
     f&&/^\}/{exit}' \
  "$APP/MomentMathEngine.swift" > "$TMP/norm.swift"
grep -q "static func normalize" "$TMP/norm.swift" || {
  echo "normalize extraction failed" >&2; exit 1; }
cat > "$TMP/main.swift" <<'EOF'
import Foundation
// normtool: stdin 每行 <idx>\t<base64 tex>，
// stdout 每行 <idx>\t<base64 normalized>。
while let line = readLine() {
    let parts = line.split(separator: "\t",
                           maxSplits: 1)
    guard parts.count == 2,
          let data = Data(base64Encoded:
                            String(parts[1])),
          let tex = String(data: data,
                           encoding: .utf8) else {
        continue
    }
    let out = MathTexNormalize.normalize(tex)
    let b64 = Data(out.utf8).base64EncodedString()
    print("\(parts[0])\t\(b64)")
}
EOF
"$SWIFTC" "$TMP/norm.swift" "$TMP/main.swift" \
  -o "$TMP/normtool"
node "$HERE/run_corpus.mjs" \
  "$APP/assets/mathjax/mathjax-svg.js" \
  "$HERE/corpus.json" "$HERE/expected.json" \
  "$TMP/normtool"

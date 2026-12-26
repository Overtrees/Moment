#!/bin/bash
# sim 构建产物缓存键与产物对账（CI 判定加速，2026-12-23 用户裁定）。
# 等价性口径：缓存只在键逐字相等时命中（workflow 不设
# restore-keys 部分命中）；键 = 构建输入全集内容哈希 +
# 工具链标识（Xcode/SDK 版本 + Rust 钉版），任一输入文件
# 内容变化或工具链变化键必变（selftest 负对照锁）。
# 命中后产物树哈希与构建时清单对账，不符硬失败，
# 不静默重编掩盖缓存污染。
set -euo pipefail
cd "$(dirname "$0")/.."

sha256() { # stdin -> hex
  if command -v sha256sum >/dev/null 2>&1; then sha256sum | awk '{print $1}';
  else shasum -a 256 | awk '{print $1}'; fi
}

# 构建输入全集（与 revyl-sim-build.sh 消费面逐项对应）：
# iOS 源码/资源/bindings、Rust crates 与锁文件、Web 语言包
# （拷贝入包）、构建脚本与两个生成脚本。git ls-files 认
# 跟踪集，未跟踪垃圾不入键、已跟踪删除即出键。
input_files() {
  git ls-files rust/apps/ios rust/crates rust/apps/web/lang \
    rust/Cargo.toml rust/Cargo.lock \
    scripts/revyl-sim-build.sh \
    scripts/appintents_stubs.swift \
    scripts/gen_infoplist_strings.py \
    scripts/gen_appintents_strings.py | LC_ALL=C sort -u
}

cmd_key() {
  local toolchain="${SIM_TOOLCHAIN_ID:?SIM_TOOLCHAIN_ID 未设（Xcode/SDK/Rust 工具链标识）}"
  {
    echo "toolchain=$toolchain"
    input_files | while IFS= read -r f; do
      printf '%s %s\n' "$(sha256 < "$f")" "$f"
    done
  } | sha256
}

tree_hash() { # app 目录 -> 全文件相对路径+内容哈希的哈希
  local app="$1"
  (cd "$app" && find . -type f | LC_ALL=C sort | while IFS= read -r f; do
     printf '%s %s\n' "$(sha256 < "$f")" "$f"
   done) | sha256
}

cmd_manifest() { # app key out
  local app="$1" key="$2" out="$3"
  test -x "$app/Moment"
  {
    echo "cache_key=$key"
    echo "app_tree_sha256=$(tree_hash "$app")"
  } > "$out"
  cat "$out"
}

cmd_verify() { # app key manifest
  local app="$1" key="$2" manifest="$3" want_key want_tree got_tree
  test -f "$manifest" || { echo "::error::CACHE-MANIFEST-MISSING $manifest"; exit 1; }
  want_key=$(sed -n 's/^cache_key=//p' "$manifest")
  want_tree=$(sed -n 's/^app_tree_sha256=//p' "$manifest")
  [ "$want_key" = "$key" ] || { echo "::error::CACHE-KEY-MISMATCH manifest=$want_key current=$key"; exit 1; }
  got_tree=$(tree_hash "$app")
  [ "$got_tree" = "$want_tree" ] || { echo "::error::CACHE-PRODUCT-MISMATCH tree=$got_tree manifest=$want_tree"; exit 1; }
  test -x "$app/Moment"
  echo "CACHE-PRODUCT-OK key=$key tree=$got_tree"
}

cmd_selftest() {
  local tmp; tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' RETURN
  # 负对照一：任一输入内容变化键必变（以临时副本仓模拟，
  # 不动真源码）。
  mkdir -p "$tmp/repo/rust/apps/ios" "$tmp/repo/rust/crates" \
    "$tmp/repo/rust/apps/web/lang" "$tmp/repo/scripts"
  cp scripts/sim_build_cache.sh "$tmp/repo/scripts/"
  echo 'fn a() {}' > "$tmp/repo/rust/apps/ios/A.swift"
  echo '[workspace]' > "$tmp/repo/rust/Cargo.toml"
  echo '# lock' > "$tmp/repo/rust/Cargo.lock"
  echo '{}' > "$tmp/repo/rust/apps/web/lang/zh-CN.json"
  echo '# build' > "$tmp/repo/scripts/revyl-sim-build.sh"
  echo '# gen' > "$tmp/repo/scripts/gen_infoplist_strings.py"
  echo '# gen' > "$tmp/repo/scripts/gen_appintents_strings.py"
  (cd "$tmp/repo" && git init -q && git add -A)
  local k1 k2 k3
  k1=$(cd "$tmp/repo" && SIM_TOOLCHAIN_ID='xcode27.2 rust1.99.0' bash scripts/sim_build_cache.sh key)
  echo 'fn a() { /* changed */ }' > "$tmp/repo/rust/apps/ios/A.swift"
  k2=$(cd "$tmp/repo" && SIM_TOOLCHAIN_ID='xcode27.2 rust1.99.0' bash scripts/sim_build_cache.sh key)
  [ "$k1" != "$k2" ] || { echo "SELFTEST FAIL 源码变化键未变"; exit 1; }
  k3=$(cd "$tmp/repo" && SIM_TOOLCHAIN_ID='xcode27.3 rust1.99.0' bash scripts/sim_build_cache.sh key)
  [ "$k2" != "$k3" ] || { echo "SELFTEST FAIL 工具链变化键未变"; exit 1; }
  # 负对照二：产物被篡改对账必红；未篡改必绿。
  mkdir -p "$tmp/Moment.app"
  printf 'binary' > "$tmp/Moment.app/Moment"; chmod +x "$tmp/Moment.app/Moment"
  bash scripts/sim_build_cache.sh manifest "$tmp/Moment.app" "$k1" "$tmp/manifest.txt" >/dev/null
  bash scripts/sim_build_cache.sh verify "$tmp/Moment.app" "$k1" "$tmp/manifest.txt" >/dev/null
  printf 'tampered' > "$tmp/Moment.app/Moment"
  if bash scripts/sim_build_cache.sh verify "$tmp/Moment.app" "$k1" "$tmp/manifest.txt" >/dev/null 2>&1; then
    echo "SELFTEST FAIL 产物篡改对账未红"; exit 1
  fi
  if bash scripts/sim_build_cache.sh verify "$tmp/Moment.app" "$k2" "$tmp/manifest.txt" >/dev/null 2>&1; then
    echo "SELFTEST FAIL 键不符对账未红"; exit 1
  fi
  echo "SIM-BUILD-CACHE SELFTEST PASS key-change-on-source/toolchain + product-tamper-red"
}

case "${1:-}" in
  key) cmd_key ;;
  manifest) cmd_manifest "$2" "$3" "$4" ;;
  verify) cmd_verify "$2" "$3" "$4" ;;
  selftest) cmd_selftest ;;
  *) echo "usage: $0 key|manifest <app> <key> <out>|verify <app> <key> <manifest>|selftest" >&2; exit 2 ;;
esac

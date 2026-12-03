#!/usr/bin/env bash
# iOS 断言静态段独立入口（二三批·线A）：在无 iOS 工
# 具链、无构建产物的普通 Linux 环境（CI runner）上，
# 只跑 verify_ios.sh 中源码形态/普查/清单类组。
# 切片由 verify_ios_static_extract.py 自 verify_ios.sh
# 逐字抽取（单一真源、组内逻辑零改动）；产物依赖组
# 与 swiftc 实跑组仍归组版全量 verify，口径不变。
# 用法：bash verify_ios_static.sh；全过打印 STATIC ALL PASS。
set -u
cd "$(dirname "$0")"
GEN=$(mktemp ./.verify_static_gen.XXXXXX)
trap 'rm -f "$GEN"' EXIT
python3 verify_ios_static_extract.py verify_ios.sh > "$GEN" || {
  echo "verify_ios_static: extract failed" >&2
  exit 1
}
bash "$GEN"

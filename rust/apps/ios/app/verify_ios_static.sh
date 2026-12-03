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
# 校验脚本拆分后组段分置 verify_ios.d/：抽取器改读
# VERIFYALL 合读面（编排入口前导 + 全分段按名序拼接，
# 与 verify_ios.sh 内 $VERIFYALL 同式）；入口尾部的
# source 段必须剔除——抽取器以前置区原文入生成脚本，
# 带 source 行会把全量组（含产物组）整份重跑。
VALL=$(mktemp ./.verify_static_all.XXXXXX)
trap 'rm -f "$GEN" "$VALL"' EXIT
{
  sed '/^# ── 组段分段/,$d' verify_ios.sh
  for vf in verify_ios.d/*.sh; do
    [ -f "$vf" ] && cat "$vf"
  done
} > "$VALL"
python3 verify_ios_static_extract.py "$VALL" > "$GEN" || {
  echo "verify_ios_static: extract failed" >&2
  exit 1
}
bash "$GEN"

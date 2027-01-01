#!/usr/bin/env bash
# iOS 组版合流前本地硬门（2026-12-04 断言登记面前置
# 治理立，DEVELOPMENT.md R50）：合流树 bundle 同步
# tree 之前，必须在本机跑完本门并全绿，未绿不得同步。
# 立项实证：0.9.109 verify 2 红（I5 归类 / HomeRows
# 自含）、0.9.111 连环 2 红（MD64-3 头像额度 /
# AX218-2 头像钮未登记）——全是「新功能加了新呈现
# 面、跨切登记册没跟上」，而普查旧时只在 tree 冒烟
# 第 4 步全量段跑，遗漏必然到冒烟才爆、每爆一次 =
# 一笔修复 + 一轮全量重跑 + 一次用户批准。普查面
# 已于同批前置入静态段（[9] I5 / [181] DC181 /
# [211] DD211 / [231] MD64 / [232] AX218），本门
# 把「合流前必跑」钉成脚本单点。
# 四检：① 工作树干净（合流内容已成笔，防测 A 发 B）；
# ② verify_ios_static.sh 全绿（源码形态 + 全部普查面）；
# ③ scripts/verify_docs.sh 全绿（索引/引用/结构）；
# ④ scripts/compile_preflight.sh 编译预检全绿
# （2027-01-01 补：diff 定向 Rust check/Swift 双 -D
# typecheck/触构建面全链链接，断言锁行为、预检锁能
# 编过；314/315 构建试错教训，口径见 GATES 4.6）。
# 全绿打印 MERGE GATE PASS + HEAD 戳，组版报告须引
# 此戳为据。用量：bash verify_ios_merge_gate.sh
set -u
cd "$(dirname "$0")"
ROOT=$(cd ../../../.. && pwd)
fail=0

echo "== [gate 1/4] 工作树干净（合流内容已成笔）=="
if [ -n "$(git -C "$ROOT" status --porcelain 2>/dev/null)" ]; then
  echo "  ✗ 工作树有未成笔改动——先成笔再过门（bundle 只同步已提交内容）"
  git -C "$ROOT" status --porcelain | head -10
  fail=1
else
  echo "  ✓ 工作树干净"
fi

echo "== [gate 2/4] verify_ios_static.sh（源码形态 + 普查面全量）=="
if bash verify_ios_static.sh > /tmp/merge_gate_static.log 2>&1; then
  tail -1 /tmp/merge_gate_static.log
else
  echo "  ✗ 静态段红（明细 /tmp/merge_gate_static.log）："
  grep '✗' /tmp/merge_gate_static.log | head -10
  fail=1
fi

echo "== [gate 3/4] verify_docs.sh（文档门）=="
if bash "$ROOT/scripts/verify_docs.sh" > /tmp/merge_gate_docs.log 2>&1; then
  tail -3 /tmp/merge_gate_docs.log
else
  echo "  ✗ 文档门红（明细 /tmp/merge_gate_docs.log）："
  tail -10 /tmp/merge_gate_docs.log
  fail=1
fi

echo "== [gate 4/4] compile_preflight.sh（diff 定向编译/链接预检）=="
if bash "$ROOT/scripts/compile_preflight.sh" "${MERGE_GATE_BASE:-origin/main}"; then
  :
else
  echo "  ✗ 编译预检红（明细 /tmp/compile_preflight_*.log）"
  fail=1
fi

if [ "$fail" = 0 ]; then
  echo "MERGE GATE PASS head=$(git -C "$ROOT" rev-parse HEAD) $(date -u +%Y-%m-%dT%H:%M:%SZ)"
else
  echo "MERGE GATE FAIL — 不得同步 bundle 先修门内红项"
  exit 1
fi

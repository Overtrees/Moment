#!/usr/bin/env bash
# 计数/清单一键再生（线 AB）：verify 失败输出指向本脚本。
# 再生面：docs/DOCS.md §三证据层名录（gen_docs_index.py）。
# 景注册表为手维护单点（scripts/sim_scenes.tsv），本脚本只
# 做完整性自检并打印缺口（REGISTRY-GAP），不自动改注册表。
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "== 再生 docs/DOCS.md §三 =="
python3 scripts/gen_docs_index.py
echo "== 景注册表自检 =="
python3 - <<'PYEOF'
import re
reg = {}
for ln in open('scripts/sim_scenes.tsv'):
    if ln.startswith('#') or not ln.strip():
        continue
    f = ln.rstrip('\n').split('\t')
    reg[f[0]] = f
wf = open('.github/workflows/ios-simulator.yml').read()
names = set()
for m in re.finditer(r'^\s+([a-z0-9][a-z0-9*|-]*)\s*\)', wf, re.M):
    names.update(m.group(1).split('|'))
core = {'home','editor-mix','home-search-hit','home-search-empty','recycle','scroll-short','scroll-long','statusbar-flip'}
gaps = []
for n in sorted(names):
    if n in ('*',) or n.startswith('measure-') or n in core:
        continue
    if n.endswith('*'):
        if not any(k.startswith(n[:-1]) for k in reg):
            gaps.append(n)
    elif n not in reg:
        gaps.append(n)
print(f"注册景 {len(reg)}；workflow 景名缺口：{gaps or '无'}")
for g in gaps:
    print(f"REGISTRY-GAP scene={g} 请在 scripts/sim_scenes.tsv 登记消费面")
PYEOF
echo "== 完成：复跑 bash scripts/verify_docs.sh 与 verify_ios [266] 组确认 =="

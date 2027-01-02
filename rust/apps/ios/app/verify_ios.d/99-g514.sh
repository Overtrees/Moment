# verify_ios 分段 99：组 [514] 通知分类
# 语言键在位（318 真机：后台任务页四行
# 显原始键 notify.cat_*，定因 titleKey/
# noteKey 以 rawValue 拼接、僵尸键扫描
# 无法认领误删五语键）。行为：八键五语
# 值非空且不等于键名，Swift 认字面量
# 单源无拼接。负对照：删任一键/值回键
# 名/回拼接任一即红。
echo "[514] 通知分类语言键在位（负对照：删键/值=键名/回拼接即红）"
ord514=$(python3 - <<'PYEOF'
import json, pathlib
keys = ["notify.cat_" + c + s
        for c in ("task", "plugin",
                  "backup", "weather")
        for s in ("", "_note")]
packs = {}
for f in sorted(pathlib.Path(
        "../../web/lang").glob("*.json")):
    packs[f.stem] = json.loads(
        f.read_text(encoding="utf-8"))
swift = pathlib.Path(
    "MomentLiveOpsNotify.swift").read_text(
        encoding="utf-8")

def ok(packs, swift):
    if len(packs) != 5:
        return False
    for pack in packs.values():
        for k in keys:
            v = pack.get(k, "")
            if not v or v == k:
                return False
    if '"notify.cat_" +' in swift:
        return False
    return all(f'"{k}"' in swift
               for k in keys)

checks = {"keys": ok(packs, swift)}
mut = {n: dict(p) for n, p in packs.items()}
mut["zh-CN"].pop(keys[0], None)
mut2 = {n: dict(p) for n, p in packs.items()}
mut2["en-US"][keys[1]] = keys[1]
mutants = [ok(mut, swift), ok(mut2, swift),
           ok(packs, swift + '"notify.cat_" +')]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord514" ] && ok "CC514 通知分类八键五语在位" \
  || bad "CC514 缺项：$ord514"

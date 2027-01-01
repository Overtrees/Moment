# verify_ios 分段 99：组 [507] 合流门编译预检
# （2027-01-01 用户令补）：合流门第四格认
# scripts/compile_preflight.sh，diff 定向三段
# （rust cargo check/swift 双 -D typecheck/link
# 全链构建），每段 900s 超时记 STALL 升级，
# 工具链缺失触面即红不假绿。负对照：门内删
# 预检格/段缺失/超时界放大/缺失改 skip 即红。
echo "[507] 合流门编译预检在位（负对照：预检缺失/绕过即红）"
ord507=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("#"))
try:
    gate = code("verify_ios_merge_gate.sh")
except Exception as e:
    print("readfail"); raise SystemExit
pre = code("../../../../scripts/compile_preflight.sh")

def gate_ok(g):
    return "[gate 4/4]" in g \
        and "compile_preflight.sh" in g

def stages_ok(p):
    return "cargo check" in p \
        and "sim_typecheck_preflight.sh" in p \
        and "build-app2.sh" in p \
        and "--self-test" in p

def stall_ok(p):
    return "STALL_SECS:-900" in p \
        and 'timeout "$STALL_SECS"' in p \
        and "STALL" in p

def no_fake_green(p):
    return p.count("不假绿") >= 3 \
        and "COMPILE PREFLIGHT PASS" in p

checks = {
  "gate": gate_ok(gate),
  "stages": stages_ok(pre),
  "stall": stall_ok(pre),
  "nofake": no_fake_green(pre),
}
mutants = [
  gate_ok(gate.replace("compile_preflight.sh",
                       "true", 1)),
  stages_ok(pre.replace("build-app2.sh",
                        "true", 1)),
  stall_ok(pre.replace("STALL_SECS:-900",
                       "STALL_SECS:-86400", 1)),
  no_fake_green(pre.replace("不假绿", "跳过")),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok else "")
PYEOF
)
[ -z "$ord507" ] && ok "CC507 合流门编译预检在位" \
  || bad "CC507 缺项：$ord507"

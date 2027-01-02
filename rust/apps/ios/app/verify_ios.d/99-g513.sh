# verify_ios 分段 99：组 [513] 待办语法区
# 光标钳制（evidence7：字面语法段点按落
# "- [ ] " 前缀内 ss3、组字提交破语法成
# "- [测 ]"；选区回调只判块归属不判块内
# 语法前缀）。行为：折叠光标 local 1..<6
# snap 至语法后正文首 6，local=0 段首导
# 航位与非折叠选区不钳，决策行带 src。
# 负对照：钳制删除/区间放宽含 0/非折叠
# 同钳/决策行缺失任一即红。
echo "[513] 待办语法区光标钳制（负对照：钳制删/含0/非折叠同钳/无决策行即红）"
ord513=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
rc = code("MomentEditorRunCoordinator.swift")

def clamp_ok(s):
    i = s.find("todo-syntax clamp")
    if i < 0:
        return False
    seg = s[max(0, i - 900):i + 400]
    return all(k in seg for k in [
        "tv.selectedRange.length == 0",
        "caret.local > 0, caret.local < 6",
        'hasPrefix("- [ ] ")',
        'hasPrefix("- [x] ")',
        'hasPrefix("- [X] ")',
        "local: 6",
        "src=editor-run"])

checks = {"clamp": clamp_ok(rc)}
mutants = [
  clamp_ok(rc.replace("caret.local > 0",
                      "caret.local >= 0")),
  clamp_ok(rc.replace(
      "tv.selectedRange.length == 0", "true")),
  clamp_ok(rc.replace("todo-syntax clamp",
                      "todo-syntax")),
  clamp_ok(rc.replace("local: 6", "local: 5")),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord513" ] && ok "CC513 待办语法区光标钳制在位" \
  || bad "CC513 缺项：$ord513"

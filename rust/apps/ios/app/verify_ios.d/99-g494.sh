# verify_ios 分段 99：组 [494]（设置页脚
# slogan+斜体锁）。2027-01-01 真机照片：设
# 置页底部只剩「此刻」、字体变正体。定因：
# 2026-12-31 Web 设置批四（108762337）页脚
# 极简把五语 settings.footer slogan 缩为品牌
# 名、Web .settings-footer 斜体改正体+字距，
# 汇合 51e06f9dc 入 main 双端同失；iOS 页脚
# .italic() 对 CJK 无斜体面本就不合成倾斜。
# 行为：五语 slogan 原句在席、Web 页脚斜体、
# iOS 页脚认 Marks 单点（拉丁真斜体+CJK 矩
# 阵倾斜）。负对照：slogan 缩短/斜体回潮即红。
echo "[494] 设置页脚 slogan+斜体（负对照：极简/正体回潮即红）"
ord494=$(python3 - <<'PYEOF'
import json, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
set_ = code("MomentSettings.swift")
panels = open("../../web/styles/panels.css").read()
langs = ["zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR"]
footers = {}
for c in langs:
    pack = json.load(open(f"../../web/lang/{c}.json"))
    footers[c] = pack.get("settings.footer", "")

def slogan_ok(fs):
    return all(len(v) > 8 for v in fs.values())

def italic_ok(css):
    return bool(re.search(
        r"\.settings-footer\s*\{[^}]*font-style:\s*italic",
        css))

def ios_ok(s):
    return ("Text(footerText)" in s
        and "Marks.applyCJKItalicSkew" in s
        and "italic: true" in s
        and 'Lang.t("settings.footer")' in s)

checks = {
  "slogan_five_lang": slogan_ok(footers),
  "web_italic": italic_ok(panels),
  "ios_skew": ios_ok(set_),
}
mutants = [
  slogan_ok({**footers, "zh-CN": "此刻"}),
  italic_ok(panels.replace("font-style: italic",
                          "font-style: normal", 1)),
  ios_ok(set_.replace("Marks.applyCJKItalicSkew",
                      "Marks.gone", 1)),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord494" ] && ok "CC494 页脚 slogan+斜体在位" \
  || bad "CC494 缺项：$ord494"

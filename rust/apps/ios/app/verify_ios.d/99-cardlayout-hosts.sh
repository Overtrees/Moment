# verify_ios 分段 99：卡片样式域名族匹配
# （cardLayout v1 二期，docs/CARD-LAYOUT-HOSTS.md）。
# 三端解析单点同算法：优先级 exact>suffix>
# cardType>global、后缀认标签边界、同分认启用序
# （遍历序先到胜、不替换）、坏声明不扩围、
# JS 资产构建+懒加载接线、Swift 入构建清单。
# 负对照：合成变异（去标签边界/同分替换/
# 删接线）任一必红。行为向量真判在
# bridge/contract/card-layout-host-conformance.mjs
# 与 Rust 单测，本段锁三端判据在位不漂移。
echo "[card-hosts] 域名族匹配三端单点（负对照：去边界/同分替换/删接线即红）"
ordch=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
swift = code("MomentCardLayoutHosts.swift")
js = code("../../web/plugin-host/card-layout-hosts.js")
rs = code("../../web/src/card_layout_hosts.rs")
build = open("../../web/build.sh").read()
phost = open("../../web/src/plugin_host.rs").read()
import glob
buildlists = "".join(
    open(p).read() for p in glob.glob("build-app2.d/*.sh"))

def judge(swift, js, rs, build, phost, buildlists):
    return {
      # 后缀族认标签边界（三端同形）
      "boundary": 'hasSuffix("." + d)' in swift
          and 'endsWith("." + d)' in js
          and "== b'.'" in rs,
      # 档位表 exact/suffix/cardType/global 三端在位
      "tiers": all(
          t in swift and t in js and t in rs
          for t in ('"exact"', '"suffix"',
                    '"cardType"', '"global"')),
      # 同分不替换（启用序/变体序先到胜）
      "tiebreak": "s <= w.0" in swift
          and "score > *s" in rs,
      # 坏声明不扩围：hosts 全无效不参选
      "failsafe": "declared.isEmpty" in swift
          and "declared.length === 0" in js
          and "declared.is_empty()" in rs,
      # JS 资产构建+懒加载接线
      "web_wiring":
          "cp plugin-host/card-layout-hosts.js "
          "dist/plugin-card-layout-hosts.js" in build
          and "'plugin-card-layout-hosts.js'" in phost,
      # Swift 入构建清单（每遍在位，计数>100）
      "ios_buildlist":
          buildlists.count(
              "MomentCardLayoutHosts.swift") > 100,
    }

checks = judge(swift, js, rs, build, phost, buildlists)
# 负对照：去标签边界必红
checks["neg_boundary_red"] = not judge(
    swift.replace('hasSuffix("." + d)',
                  'hasSuffix(d)'),
    js, rs, build, phost, buildlists)["boundary"]
# 负对照：同分替换（后到胜）必红
checks["neg_tiebreak_red"] = not judge(
    swift.replace("s <= w.0", "s < w.0"),
    js, rs, build, phost, buildlists)["tiebreak"]
# 负对照：删 JS 接线必红
checks["neg_wiring_red"] = not judge(
    swift, js, rs, build.replace(
        "plugin-card-layout-hosts.js", "x.js"),
    phost, buildlists)["web_wiring"]
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ordch" ] && ok "card-hosts 域名族匹配三端单点在位" \
  || bad "card-hosts 缺项：$ordch"

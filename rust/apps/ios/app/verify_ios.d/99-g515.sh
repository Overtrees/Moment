# verify_ios 分段 99：组 [515] AppIntents
# 注册面（319 真机：快捷指令找不到 app、
# Siri 指令不行、设置详情无「通过 Siri
# 请求使用」开关，三面同源=系统未登记
# 注册面）。行为：八 Intent 恒带
# parameterSummary（必填参数全引用）、
# provider 保活引用+注册决策行带
# shortcuts 数与 Siri entitlement 实签
# 真值、fixture actions 全带
# actionConfiguration。负对照：删任一
# summary/保活/决策行字段即红。
echo "[515] AppIntents 注册面（负对照：删 summary/保活/分责行即红）"
ord515=$(python3 - <<'PYEOF'
import json, pathlib, re
swift = pathlib.Path(
    "MomentIOS27.swift").read_text(
        encoding="utf-8")
scene = pathlib.Path(
    "MomentSpotlightScene.swift").read_text(
        encoding="utf-8")
host = pathlib.Path(
    "MomentSplashHost.swift").read_text(
        encoding="utf-8")
tail = pathlib.Path(
    "build-app2.d/10-tail.sh").read_text(
        encoding="utf-8")
fx = json.loads(pathlib.Path(
    "../../../../scripts/"
    "appintents-metadata-fixture.json")
    .read_text(encoding="utf-8"))

def ok(swift, fx, scene=scene, host=host,
       tail=tail):
    if swift.count(
            "parameterSummary") != 8:
        return False
    for ref in ("\\.$note", "\\.$target",
                "\\.$pluginId",
                "\\.$triggerId"):
        if ref not in swift:
            return False
    if "_ = MomentShortcuts.self" \
            not in swift:
        return False
    if "siriEntitlement=" not in swift:
        return False
    if "siriAuth=" not in swift:
        return False
    # SiriKit 请求面登记（320 开关缺失）：
    # INIntentsSupported 声明 + handlerFor
    # 处理者 + 笔记域 conformance 三件齐。
    if "INIntentsSupported" not in tail:
        return False
    if "INCreateNoteIntent" not in tail:
        return False
    if "handlerFor intent" not in host:
        return False
    if "INCreateNoteIntentHandling" \
            not in scene:
        return False
    acts = fx.get("actions", {})
    if len(acts) != 8:
        return False
    return all(
        a.get("actionConfiguration")
        for a in acts.values())

checks = {"reg": ok(swift, fx)}
mut = swift.replace(
    "parameterSummary", "summaryX", 1)
mut2 = swift.replace(
    "_ = MomentShortcuts.self", "")
import copy
fx2 = copy.deepcopy(fx)
next(iter(fx2["actions"].values())).pop(
    "actionConfiguration", None)
mutants = [ok(mut, fx), ok(mut2, fx),
           ok(swift, fx2),
           ok(swift, fx, tail=tail.replace(
               "INIntentsSupported", "X", 1)),
           ok(swift, fx, host=host.replace(
               "handlerFor intent", "X", 1)),
           ok(swift, fx, scene=scene.replace(
               "INCreateNoteIntentHandling",
               "X", 1))]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord515" ] && ok "CC515 AppIntents 注册面在位" \
  || bad "CC515 缺项：$ord515"

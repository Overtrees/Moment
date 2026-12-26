#!/usr/bin/env python3
"""272 批 F 线静态锁：扩展高级页重叠收口。

单一真源执行面唯一：队列只在状态组队列卡
（点开展开明细）、最近调用只在记录组、配对
动作只在安全子页、未配对/未开启状态只认
hero（高级页无 blocked 横幅）、通知授权态
只在授权行常显、hero 文案键避 guide 词。
--self-test 为负对照：内存变异（自动化组回
队列行/状态组回调用卡/hero 回开始配对钮/
blocked 横幅回潮/授权行藏态/guide 键回潮）
必须被判红。锁呈现归属与唯一性，不锁数值。
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "rust/apps/ios/app"
LANGS = ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR")
RETIRED_KEYS = (
    "bridge.adv_blocked_off",
    "bridge.adv_blocked_unpaired",
    "bridge.adv_queue_blocked_wait",
    "bridge.adv_queue_normal",
    "bridge.adv_calls_line",
    "bridge.adv_last_failure",
    "bridge.queue_title",
    "bridge.adv_notify_denied_note",
    "bridge.guide_title",
    "bridge.guide_note",
)


def read(name, overrides=None):
    if overrides and name in overrides:
        return overrides[name]
    return (APP / name).read_text()


def section(src, start, end=None):
    i = src.find(start)
    if i < 0:
        return ""
    j = src.find(end, i) if end else -1
    return src[i:j if j > i else len(src)]


def check(overrides=None, lang_overrides=None):
    fails = []

    def need(cond, msg):
        if not cond:
            fails.append(msg)

    adv = read("MomentBridgeAdvanced.swift", overrides)
    setv = read("MomentBridgeSettings.swift", overrides)
    ext = read("MomentBridgeExtUX.swift", overrides)

    # 队列行唯一：状态组队列卡一处展开明细，
    # 自动化组无队列行/队列键。
    need(adv.count("queueCard") >= 2
         and adv.count("showQueueDetail.toggle()") == 1,
         "queue execution surface not unique")
    automation = section(adv, "private var automationGroup",
                         "private var notifyGroup")
    need("queue" not in automation.lower()
         and "adv_shortcuts" in automation,
         "automation group still carries queue row")
    need("BridgeQueueDetailView" in adv,
         "queue detail surface missing")

    # 调用卡唯一：状态组无汇总卡，记录组承
    # 最近调用/失败记录/逐条行。
    status = section(adv, "private var statusGroup",
                     "private var automationGroup")
    need("callsCard" not in adv
         and "recentCalls" not in status
         and "adv_calls_line" not in adv
         and "adv_last_failure" not in adv,
         "status group still carries calls card")
    records = section(adv, "private var recordsGroup",
                      "private var developerGroup")
    need("bridge.recentCalls" in records
         and "adv_failed_records" in records
         and "callRow" in records,
         "records group missing recent calls")

    # blocked 横幅退役：无横幅/暗淡/退役键，
    # 状态只认 hero 合成状态。
    need("blockedBanner" not in adv
         and "adv_blocked" not in adv
         and ".opacity(blocked" not in adv
         and "BridgeStatusSummary" in setv,
         "blocked banner still present")

    # 配对动作面唯一：安全子页 pairingSection
    # 一处调用；hero/控制面无配对动作调用，
    # 只显状态引导键。
    need(setv.count("pairingSection(") == 1,
         "pairingSection call site not unique")
    security = section(setv, "private var securityGroup",
                       "private var advancedGroup")
    need("pairingSection(" in security,
         "pairing action surface not in security page")
    for action in ("beginPairing()", "confirmPairing(",
                   "cancelPairing()",
                   "disconnectAndRevoke()"):
        need(action not in setv,
             f"pairing action {action} outside security")
        need(action in ext,
             f"pairing action {action} missing in ExtUX")
    hero = section(setv, "private var heroCard",
                   "private var controlGroup")
    need("hero_connect_title" in hero
         and "hero_connect_note" in hero
         and "hero_pair_pending_note" in hero
         and '"bridge.pair_start"' not in hero,
         "hero not status-guidance only")

    # 通知授权行常显状态：三态 meta 恒显、
    # 回前台复读、拒绝态才带箭头去系统设置；
    # 开关注不复述拒绝说明。
    notify = section(adv, "private var notifyGroup",
                     "private var recordsGroup")
    need("meta: authMeta" in notify
         and "adv_auth_granted" in adv
         and "adv_auth_denied" in adv
         and "adv_auth_notasked" in adv
         and 'chevron:\n                        ui.authStatus == "denied"'
             in adv
         and "adv_notify_denied_note" not in adv
         and "scenePhase" in adv
         and "refreshNotifyState()" in adv,
         "notification auth row not always-on status")

    # 五语：退役键零残留、新键齐备、hero
    # 引导文案指向安全页（认各语安全页名）。
    for code in LANGS:
        if lang_overrides and code in lang_overrides:
            data = lang_overrides[code]
        else:
            data = json.loads(
                (ROOT / "rust/apps/web/lang"
                 / f"{code}.json").read_text())
        for key in RETIRED_KEYS:
            need(key not in data,
                 f"{code}: retired key {key} remains")
        for key in ("bridge.hero_connect_title",
                    "bridge.hero_connect_note",
                    "bridge.hero_pair_pending_note"):
            need(bool(data.get(key)),
                 f"{code}: missing {key}")
        need(data.get("bridge.security_title", "")
             in data.get("bridge.hero_connect_note", ""),
             f"{code}: hero note not pointing to security")

    for name, src in (("Advanced", adv),
                      ("Settings", setv),
                      ("ExtUX", ext)):
        need(len(src.splitlines()) <= 1000,
             f"{name} over 1000 lines")
    return fails


def self_test():
    adv = read("MomentBridgeAdvanced.swift")
    setv = read("MomentBridgeSettings.swift")
    zh = json.loads((ROOT / "rust/apps/web/lang"
                     / "zh-CN.json").read_text())
    cases = {
        "automation queue row back": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                'title: Lang.t(\n                        "bridge.adv_shortcuts")',
                'title: Lang.t("bridge.queue_title")',
                1)}, None),
        "status calls card back": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                "            queueCard\n",
                "            queueCard\n            callsCard\n",
                1)}, None),
        "hero pairing action back": (
            {"MomentBridgeSettings.swift": setv.replace(
                "                    heroCard\n",
                "                    heroCard\n"
                "                    pairingSection(\n"
                "                        containerW: "
                "controlContainerW)\n", 1)}, None),
        "blocked banner back": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                "            statusGroup\n",
                "            blockedBanner\n"
                "            statusGroup\n", 1)}, None),
        "auth row status hidden": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                "                    meta: authMeta,\n",
                "", 1)}, None),
        "guide key back": (
            None,
            {"zh-CN": {**zh,
                       "bridge.guide_title": "x"}}),
    }
    bad = []
    for label, (ov, lov) in cases.items():
        mutated = False
        if ov:
            for name, text in ov.items():
                mutated |= text != read(name)
        if lov:
            mutated = True
        if not mutated:
            bad.append(f"{label}: mutation no-op")
        elif not check(ov, lov):
            bad.append(f"{label}: negative control not red")
    return bad


if __name__ == "__main__":
    fails = check()
    if "--self-test" in sys.argv:
        fails += self_test()
    if fails:
        print("ADVANCED-OVERLAP FAIL")
        for f in fails:
            print(" -", f)
        sys.exit(1)
    print("ADVANCED-OVERLAP PASS"
          + (" (incl. negative controls)"
             if "--self-test" in sys.argv else ""))

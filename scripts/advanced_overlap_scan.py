#!/usr/bin/env python3
"""272 批 F 线静态锁：扩展高级页重叠收口。

单一真源执行面唯一：队列只在状态组队列卡
（点开展开明细）、最近调用只在记录组、连接
只认 hero（272 批 H 线合并页：安全卡承指纹
与断开、授权只认权限行，细锁见 bridge_
merge_scan [336]）、未配对/未开启状态只认
hero（高级页无 blocked 横幅）、通知授权态
只在授权行常显、hero 文案键避 guide 词。
--self-test 为负对照：内存变异（自动化组回
队列行/状态组回调用卡/配对入口双面/blocked
横幅回潮/授权行藏态/guide 键回潮）必须被
判红。锁呈现归属与唯一性，不锁数值。
"""
import json
import pathlib
import re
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
    # 272 批 H 线合并页退役键（子页/动态行）。
    "bridge.security_title",
    "bridge.security_summary",
    "bridge.hero_pair_pending_note",
    "bridge.unpaired_note",
    "bridge.pair_status_paired",
    "bridge.pair_status_unpaired",
    "bridge.recent_activity",
    "bridge.recent_activity_none",
    "bridge.recent_activity_line",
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

    # 自动化两行图标语义分工：快捷指令行与
    # 打开快捷指令 App 行各认专属字形，不再
    # 同为闪电只靠颜色区分（2027-01-02）。
    icons = read("MomentIcons.swift", overrides)
    row_icons = re.findall(
        r"icon:\s*Icons\.(\w+)", automation)
    symbol = dict(re.findall(
        r'static let (\w+)\s*=\s*"([^"]+)"',
        icons))
    symbol.update(re.findall(
        r'static let (\w+)\s*=\s*\n\s*"([^"]+)"',
        icons))
    need(row_icons == ["shortcutsGuide",
                       "openShortcutsApp"]
         and symbol.get("shortcutsGuide")
         != symbol.get("openShortcutsApp")
         and "bolt" not in {
             symbol.get("shortcutsGuide"),
             symbol.get("openShortcutsApp")},
         "automation row icons collide")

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

    # 连接入口唯一（272 批 H 线合并页改判，
    # 原安全子页动作面整替）：hero 承开始与
    # 待配对确认、安全卡承断开、入口无配对/
    # 动态行；细粒度唯一性见 [336]。
    need("pairingSection" not in setv + ext
         and "securityGroup" not in setv,
         "retired pairing subpage remains")
    hero = section(setv, "private var heroCard",
                   "private var securityCard")
    need("hero_connect_title" in hero
         and "hero_connect_note" in hero
         and '"bridge.pair_start"' in hero
         and hero.count("bridge.beginPairing()") == 1
         and hero.count("pairPending(pending") == 1
         and setv.count("bridge.beginPairing()") == 1,
         "hero not sole connection entry")
    card = section(setv, "private var securityCard",
                   "private var controlGroup")
    need(card.count("bridge.disconnectAndRevoke()")
         == 1 and "deviceFingerprint" in card,
         "security card not revoke owner")
    need("recent_activity" not in setv
         and '"bridge.first_call_line"' in setv,
         "recent row not merged into advanced")

    # 通知分面（融合批）：偏好开关在运行状态、
    # 系统授权行退役（归设置权限面），文案互链。
    notify = section(adv, "private var notifyGroup",
                     "private var recordsGroup")
    need("adv_notify_note" in notify
         and "adv_auth" not in adv
         and "authMeta" not in adv
         and "openSettingsURLString" not in adv,
         "notification auth row not retired to settings")

    # 五语：退役键零残留、现行键齐备（合并
    # 页后 hero 文案不再指向已撤子页，[336]
    # 逐语核旧页名零残留）。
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
                    "bridge.first_call_line"):
            need(bool(data.get(key)),
                 f"{code}: missing {key}")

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
        "pairing entry duplicated": (
            {"MomentBridgeSettings.swift": setv.replace(
                "                    securityCard\n",
                "                    securityCard\n"
                "                    Button(\"\") {"
                " bridge.beginPairing() }\n", 1)},
            None),
        "blocked banner back": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                "            statusGroup\n",
                "            blockedBanner\n"
                "            statusGroup\n", 1)}, None),
        "auth row back": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                "    private var notifyGroup",
                "    private var notifyGroup"
                " // meta: authMeta\n",
                1)}, None),
        "automation icons collide": (
            {"MomentBridgeAdvanced.swift": adv.replace(
                "Icons.openShortcutsApp",
                "Icons.shortcutsGuide", 1)}, None),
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

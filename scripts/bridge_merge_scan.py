#!/usr/bin/env python3
"""272 批 H 线静态锁：撤配对子页并入扩展主页。

合并页口径：hero 连接唯一入口（开始/待配对
确认流）、安全卡承指纹与断开吊销、授权只认
权限行、入口卡无配对/动态行（首条调用摘要
并入高级行、记录组空态入卡）、吊销回执只
显一次；配对确认流逻辑零改动（confirm 单
点、过期重开/取消在确认流内）。退役路由与
键五语零残留。--self-test 负对照：配对入口
双面/授权双面/回执双显/子页路由回潮/动态
行回潮/退役键回潮必须判红。锁归属与唯一
性，不锁数值/文案。
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "rust/apps/ios/app"
LANGS = ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR")
RETIRED_KEYS = (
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
OLD_TITLES = {
    "zh-CN": "配对与安全",
    "zh-TW": "配對與安全",
    "en-US": "Pairing & security",
    "ja-JP": "ペアリングとセキュリティ",
    "ko-KR": "페어링 및 보안",
}
FILES = ("MomentBridgeSettings.swift",
         "MomentBridgeExtUX.swift",
         "MomentBridgeAdvanced.swift",
         "MomentSubpageLayout.swift")


def read(name, overrides=None):
    if overrides and name in overrides:
        return overrides[name]
    if name == "DESIGN.md":
        return (ROOT / name).read_text()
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

    setv = read("MomentBridgeSettings.swift", overrides)
    ext = read("MomentBridgeExtUX.swift", overrides)
    adv = read("MomentBridgeAdvanced.swift", overrides)
    layout = read("MomentSubpageLayout.swift", overrides)
    design = read("DESIGN.md", overrides)
    home = setv + ext + adv

    # 退役路由零残留：子页只剩插件/高级，
    # 旧子页组/动作面/入口行标识全域不在。
    for token in ("pairingSection", "securityGroup",
                  "securitySummary", ".security",
                  "case security", "recent_activity",
                  "recentActivity"):
        need(token not in home + layout + design,
             f"retired route token remains: {token}")
    sub = section(setv, "enum Sub:", "}\n\n}")
    need("case plugins" in sub
         and "case status" in sub
         and "case diag" in sub
         and "case advanced" not in sub,
         "subpage enum not plugins/status/diag only")

    # hero 连接唯一入口：开始钮与待配对确认
    # 流只在 hero；确认/取消只在确认流内，
    # 开始全域两处（hero 首开+过期重开）。
    hero = section(setv, "private var heroCard",
                   "private var securityCard")
    need('"bridge.pair_start"' in hero
         and hero.count("bridge.beginPairing()") == 1
         and hero.count("pairPending(pending") == 1
         and "disabled: bridge.opsDisabled" in hero,
         "hero not sole connection entry")
    need(setv.count("bridge.beginPairing()") == 1
         and setv.count("pairPending(pending") == 1
         and ext.count("bridge.beginPairing()") == 1
         and ext.count(
             "bridge.confirmPairing(scopes: sel)") == 1
         and ext.count("bridge.cancelPairing()") == 2
         and "confirmPairing" not in setv
         and "cancelPairing" not in setv,
         "pairing flow call sites drifted")
    need("ui.grantWrite = false" in hero
         and "bridge.pendingPairing?.id" in hero,
         "grant reset not following hero")

    # 安全卡承指纹与断开吊销：指纹全值与吊销
    # 动作只在此卡，hero/入口不复述。
    card = section(setv, "private var securityCard",
                   "private var leftGroup")
    need('"bridge.fingerprint"' in card
         and "bridge.deviceFingerprint" in card
         and setv.count("bridge.deviceFingerprint") == 1
         and '"bridge.disconnect_note"' not in setv
         and '"bridge.hero_enable_note"' not in setv
         and card.count(
             "bridge.disconnectAndRevoke()") == 1
         and home.count(
             "bridge.disconnectAndRevoke()") == 1
         and '"moment.safety.revoke"' in card
         and "if bridge.pendingPairing == nil" in setv,
         "security card not fingerprint/revoke owner")

    # 吊销回执只显一次：状态读点与文案映射
    # 调用全域各一（定义除外），且在安全卡。
    need(home.count("bridge.revokeOutcome") == 1
         and "bridge.revokeOutcome" in card
         and home.count("revokeOutcomeKey(outcome)") == 1
         and "revokeOutcomeKey(outcome)" in card,
         "revoke receipt not shown exactly once")
    need("bridge.pairStartFailed" in hero
         and home.count(
             '"bridge.pair_start_failed_note"') == 1,
         "pair-start failure not hero-only")

    # 授权只认权限行：四层摘要与调整 sheet
    # 只在权限行；已配对授权胶囊面退役。
    perm = section(setv, "private var permissionGrid",
                   "private var pluginSection")
    # 2026-12-27 改判：分组标签退役，
    # 授权面只认四格+调整编辑器。
    need('"bridge.group_permissions"' not in perm
         and "permissionGrid" in setv
         and setv.count("BridgeScopeEditorView(") == 1
         and "BridgeScopeEditorView(" in perm
         and "ForEach(bridge.scopes" not in home,
         "authorization surface not permission grid only")
    # 2027-01-01 去描述：四格只留图标+标题+
    # 圆勾，三者统一 18 同水平线、槽 18；
    # 间距双端同值（格间 10、格内左右 12
    # 上下 15、内间距 10）；格圆角对齐外卡
    # 同令牌（iOS Radius.panel、Web
    # --radius-28），不认 concentric 派生。
    panel_js = (ROOT / "rust/apps/web/plugin-host"
                / "panel.js").read_text()
    cap_at = panel_js.find('data-role="cap-grid"')
    cap_seg = panel_js[cap_at:cap_at + 2200]
    need('"bridge.exclusion_locked"' not in perm
         and '"bridge.exclusion_confirm"' not in perm
         and "size: 18" in perm
         and "size: 22" not in perm
         and "width: 18, height: 18" in perm
         and "width: 28, height: 28" not in perm
         and "size: f16" in perm
         and "size: f18" not in perm
         and "alignment: .center" in perm
         and "spacing: 10) {" in perm
         and "minHeight: 48" in perm
         and "padding(.horizontal, 12)" in perm
         and "cornerRadius: Radius.panel" in perm
         and "Radius.concentric" not in perm
         and "border-radius:var(--radius-28,28px)"
             in cap_seg
         and "border-radius:12px" not in cap_seg
         and "gap:10px" in cap_seg
         and "subpage-card-gap" not in cap_seg
         and "padding:15px 12px" in cap_seg
         and "width:18px;height:18px" in cap_seg
         and "capSvg(layer, granted, 18)" in cap_seg
         and "capSvg(layer, granted, 22)"
             not in cap_seg
         and "font-size:16px" in cap_seg
         and "CAP_OPTICAL" in panel_js
         and "0.95, 1.15" in panel_js
         and "line-height:18px" in cap_seg
         and "align-items:center" in cap_seg,
         "perm cells not icon+title+check only")

    # 入口卡三行：首条调用摘要并入高级行，
    # 记录组空态在卡内（分隔行式）。
    summary = section(setv,
                      "private var statusSummary",
                      "/// 子页内容单点")
    need("firstCallSummary" in summary
         and '"bridge.first_call_line"' in setv
         and setv.count("bridge.recentCalls.first") == 1,
         "first-call summary not merged into status")
    records = section(adv, "private var recordsGroup",
                      "private func callRow")
    empty_at = records.find('"bridge.adv_calls_none"')
    need(empty_at > 0
         and "divider" in records[:empty_at]
         and ".glassCard" in records[empty_at:],
         "records empty state not inside card")

    # 五语：退役键零残留、现行键齐备、指南与
    # hero 文案不再指向已撤子页、键数齐平。
    counts = set()
    for code in LANGS:
        if lang_overrides and code in lang_overrides:
            data = lang_overrides[code]
        else:
            data = json.loads(
                (ROOT / "rust/apps/web/lang"
                 / f"{code}.json").read_text())
        counts.add(len(data))
        for key in RETIRED_KEYS:
            need(key not in data,
                 f"{code}: retired key {key} remains")
        for key in ("bridge.hero_connect_title",
                    "bridge.hero_connect_note",
                    "bridge.first_call_line",
                    "bridge.fingerprint",
                    "bridge.disconnect",
                    "bridge.revoke_pending",
                    "bridge.revoke_confirmed",
                    "bridge.revoke_unconfirmed"):
            need(bool(data.get(key)),
                 f"{code}: missing {key}")
        for key in ("bridge.hero_connect_note",
                    "guide.s6_body", "guide.s6b_body"):
            need(OLD_TITLES[code]
                 not in data.get(key, ""),
                 f"{code}: {key} still points to "
                 "retired subpage")
    need(len(counts) == 1,
         f"lang key counts diverged: {counts}")

    for name in FILES[:3]:
        need(len(read(name, overrides)
                 .splitlines()) <= 1000,
             f"{name} over 1000 lines")
    return fails


def self_test():
    setv = read("MomentBridgeSettings.swift")
    zh = json.loads((ROOT / "rust/apps/web/lang"
                     / "zh-CN.json").read_text())
    cases = {
        "pairing entry duplicated": (
            {"MomentBridgeSettings.swift": setv.replace(
                "                    securityCard\n",
                "                    securityCard\n"
                "                    Button(\"\") {"
                " bridge.beginPairing() }\n", 1)},
            None),
        "authorization duplicated": (
            {"MomentBridgeSettings.swift": setv.replace(
                "                    securityCard\n",
                "                    securityCard\n"
                "                    BridgeScopeEditorView("
                "bridge: bridge)\n", 1)},
            None),
        "receipt duplicated": (
            {"MomentBridgeSettings.swift": setv.replace(
                '"bridge.hero_connect_title"))',
                '"bridge.hero_connect_title"))\n'
                "                Text(bridge."
                "revokeOutcome == nil ? \"\" : \"\")",
                1)},
            None),
        "security route back": (
            {"MomentBridgeSettings.swift": setv.replace(
                "        case status\n",
                "        case status\n"
                "        case security\n", 1)},
            None),
        "recent row back": (
            {"MomentBridgeSettings.swift": setv.replace(
                "            pluginSection\n",
                "            Text(Lang.t("
                "\"bridge.recent_activity\"))\n"
                "            pluginSection\n", 1)},
            None),
        "retired key back": (
            None,
            {"zh-CN": {**zh,
                       "bridge.security_title": "x"}}),
    }
    bad = []
    for label, (ov, lov) in cases.items():
        mutated = lov is not None
        if ov:
            for name, text in ov.items():
                mutated |= text != read(name)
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
        print("BRIDGE-MERGE FAIL")
        for f in fails:
            print(" -", f)
        sys.exit(1)
    print("BRIDGE-MERGE PASS"
          + (" (incl. negative controls)"
             if "--self-test" in sys.argv else ""))

#!/usr/bin/env python3
"""272 批 A 线静态锁：子页容器谓词/槽距单源/
扩展族容器形态/入口图标/chips 口径。

锁行为不锁数值：槽距与最小列宽只认令牌名与
消费引用，数值字面只在令牌定义点出现。
--self-test 为负对照：内存变异（回退整窗谓词/
槽距字面/删图标/chips 实心）必须被判红。
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "rust/apps/ios/app"

A_FILES = [
    "MomentSubpageLayout.swift",
    "MomentBridgeSettings.swift",
    "MomentBridgeAdvanced.swift",
    "MomentBridgeExtUX.swift",
    "MomentBridgeScopeEditor.swift",
    "MomentBridgePluginDetail.swift",
    "MomentBridgePluginSettings.swift",
    "MomentBridgePluginStoreFilter.swift",
    "MomentPermissionsView.swift",
    "MomentRescue.swift",
]


def read(name, overrides=None):
    if overrides and name in overrides:
        return overrides[name]
    return (APP / name).read_text()


def check(overrides=None):
    fails = []

    def need(cond, msg):
        if not cond:
            fails.append(msg)

    layout = read("MomentSubpageLayout.swift", overrides)
    # 槽距令牌单源定义点
    for tok in ("groupGutter", "cardGutter", "innerGutter"):
        need(f"static let {tok}" in layout,
             f"missing gutter token {tok}")
    # 容器谓词核心 + 分栏宽
    need("func twoColumn(\n        containerW:" in layout
         or "containerW: CGFloat" in layout,
         "container predicate core missing")
    need("func splitColumnWidth(" in layout,
         "splitColumnWidth missing")
    # 决策行认容器/实际槽距/src + card 族并记
    for field in ("containerW=", "gutter=", "cardCol=",
                  "src=\\(src)"):
        need(field in layout, f"logDecision missing {field}")

    for name in A_FILES:
        src = read(name, overrides)
        # 槽距字面退役（定义点在 layout 令牌行除外）
        body = re.sub(r"static let \w+Gutter: CGFloat = \d+",
                      "", src)
        need(not re.search(r"gutter: \d", body),
             f"{name}: gutter literal remains")
        need(not re.search(r"spacing: 28\b", body),
             f"{name}: spacing 28 literal remains")
        need(len(src.splitlines()) <= 1000,
             f"{name}: over 1000 lines")

    bridge = read("MomentBridgeSettings.swift", overrides)
    need("bridgeTwoColumn" not in bridge,
         "bridge page still reads whole-window predicate")
    need("containerW: pageContainerW" in bridge
         or "containerW: subContainerW" in bridge,
         "bridge subfaces missing container width")
    # 272 批 H 线：入口三行图标+安全卡锁图标
    # （动态行 timer 随行退役）。
    # 2026-12-27 改判：权限组头盾形随分
    # 组标签退役，应用权限盾形在设置扩展
    # 卡；扩展入口图标认插件/后台任务/锁。
    for icon in ("Icons.puzzlePiece",
                 "glyph: .wrench", "Icons.lock"):
        need(icon in bridge, f"entry icon missing {icon}")
    need("PermGlyphIcon(glyph: .shield" not in bridge
         and "permCell(.eye" in bridge,
         "permission grid header glyph back")

    adv = read("MomentBridgeAdvanced.swift", overrides)
    # 272 批 F 线改判：调用卡退役后状态组单
    # 队列卡满栏宽，不再认容器阈值并排；
    # 容器谓词其余消费面（配对/插件/救援/
    # 权限 sheet）口径不变。
    need("queueCard" in adv
         and "callsCard" not in adv
         and "statusSideBySide" not in adv,
         "advanced status not single queue card")
    need("var wide: Bool" not in adv,
         "advanced still takes whole-window wide flag")

    ext = read("MomentBridgeExtUX.swift", overrides)
    need("bridgeTwoColumn" not in ext,
         "pairing still reads whole-window predicate")
    need("SubpageTier.minColumnWidth" in ext
         and "SubpageTier.cardGutter" in ext,
         "pairing threshold not token-derived")
    # 线N改判：detail/scope双列滚动认共享
    # SheetDualColumn组件（栏内独立滚动单源
    # 在SubpageLayout），两面各消费组件、组件
    # 本体含ScrollView，任一面退组件即红。
    scope = read("MomentBridgeScopeEditor.swift",
                 overrides)
    detail = read("MomentBridgePluginDetail.swift",
                  overrides)
    # 287 改判：权限调整不劈栏（自持 ScrollView
    # + ExtensionTier 判 2x2），详情仍 SheetDualColumn。
    need("ScrollView {" in scope
         and "featureTwoColumn" in scope
         and "SheetDualColumn" not in scope
         and "SheetDualColumn" in detail
         and layout.count("ScrollView {") >= 1,
         "detail/scope sheets missing scroll")

    plug = read("MomentBridgePluginSettings.swift", overrides)
    need("dualColumn" in plug
         and "ExtensionTier(containerW: containerW" in plug
         and "featureTwoColumn" in plug,
         "plugin grid not container-gated")
    filt = read("MomentBridgePluginStoreFilter.swift",
                overrides)
    chips = filt.rsplit("storeFilterCard", 1)[-1]
    need("frame(height: 40)" in chips,
         "filter row height not 40")
    need("T.onAccent" not in chips,
         "filter selected still solid accent")
    need("T.fillHoverStrong" in chips
         and "Capsule()" in chips,
         "filter tint/surface tokens missing")

    perm = read("MomentPermissionsView.swift", overrides)
    # 改判（2026-12-27 19:43 权限三条）：互链
    # sheet 退役、AI 描述只留摘要卡文本，权限
    # 页不再呈 BridgeSettingsView sheet，无
    # containerW 传参面；判据改认 sheet/跳转
    # 零残留 + 请求/已声明双列谓词在位。
    need("BridgeSettingsView" not in perm
         and "showBridge" not in perm,
         "permissions interlink sheet back")
    need("settingsTwoColumn" in perm
         and "requestItems" in perm
         and "declaredItems" in perm,
         "permissions two-column groups missing")

    rescue = read("MomentRescue.swift", overrides)
    need(".padding(.horizontal, 20)" not in rescue,
         "rescue frame still hardcodes padding 20")
    need("subpageContentFrame(.wide" in rescue,
         "rescue frame not token-aligned")
    need('src: "rescue"' in rescue,
         "rescue decision line missing src")

    return fails


def self_test():
    base = {n: read(n) for n in A_FILES}
    cases = {
        "whole-window predicate": (
            "MomentBridgeExtUX.swift",
            base["MomentBridgeExtUX.swift"].replace(
                "SubpageTier.minColumnWidth",
                "SubpageLayout.tier.bridgeTwoColumn"
                " ? 0 : SubpageTier.minColumnWidth")),
        "gutter literal": (
            "MomentRescue.swift",
            base["MomentRescue.swift"].replace(
                "gutter: SubpageTier.groupGutter",
                "gutter: 28")),
        "entry icon removed": (
            "MomentBridgeSettings.swift",
            base["MomentBridgeSettings.swift"].replace(
                "Image(systemName: Icons.lock)", "")),
        "chips solid accent": (
            "MomentBridgePluginStoreFilter.swift",
            base["MomentBridgePluginStoreFilter.swift"].replace(
                "? T.fillHoverStrong",
                "? T.onAccent")),
        "permissions sheet back": (
            "MomentPermissionsView.swift",
            base["MomentPermissionsView.swift"].replace(
                "ChromeView(", "BridgeSettingsView( ChromeView(",
                1)),
        "scope split back": (
            "MomentBridgeScopeEditor.swift",
            base["MomentBridgeScopeEditor.swift"].replace(
                "featureTwoColumn", "SheetDualColumn", 1)),
        "plugin grid ungated": (
            "MomentBridgePluginSettings.swift",
            base["MomentBridgePluginSettings.swift"].replace(
                "featureTwoColumn", "true", 1)),
        "rescue padding literal": (
            "MomentRescue.swift",
            base["MomentRescue.swift"].replace(
                ".subpageContentFrame(.wide,",
                ".padding(.horizontal, 20)"
                ".subpageContentFrame(.wide,")),
    }
    bad = []
    for label, (name, mutated) in cases.items():
        if mutated == base[name]:
            bad.append(f"{label}: mutation no-op")
        elif not check({name: mutated}):
            bad.append(f"{label}: negative control not red")
    return bad


if __name__ == "__main__":
    fails = check()
    if "--self-test" in sys.argv:
        fails += self_test()
    if fails:
        print("SUBPAGE-CONTAINER FAIL")
        for f in fails:
            print(" -", f)
        sys.exit(1)
    print("SUBPAGE-CONTAINER PASS"
          + (" (incl. negative controls)"
             if "--self-test" in sys.argv else ""))

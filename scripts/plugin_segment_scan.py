#!/usr/bin/env python3
"""272 批 D 线静态锁：插件页分段职责。

口径（用户 2026-12-26 裁定）：商店管获得、
已安装管生命周期——侧载区只在商店段、更新
执行面只在已安装段（可更新行 + 分段计数
徽章）、商店已装条目只显状态徽章且点按跳
已安装（商店行与商店详情均无第二更新入口）。

锁行为归属不锁数值：按函数区段切分源码核
入口落点。--self-test 负对照：商店行回加
更新钮、侧载回共用区、徽章不跳转、徽章
计数消失、详情回更新执行，必须判红。
"""
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "rust/apps/ios/app"
LANG = ROOT / "rust/apps/web/lang"
LANGS = ("zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR")
NEW_KEYS = (
    "bridge.plugins_update_badge",
    "bridge.plugin_badge_updatable",
    "bridge.plugin_view_installed",
)
SIDELOAD_KEYS = (
    "bridge.plugin_other_install",
    "bridge.plugin_import",
    "bridge.plugin_link_placeholder",
    "bridge.plugin_link_install",
)


def read(name, overrides=None):
    if overrides and name in overrides:
        return overrides[name]
    return (APP / name).read_text()


def section(src, start, end=None, fails=None):
    if start not in src:
        if fails is not None:
            fails.append(f"missing anchor {start!r}")
        return ""
    i = src.index(start)
    if end and end not in src[i:]:
        if fails is not None:
            fails.append(f"missing anchor {end!r}")
        return src[i:]
    j = src.index(end, i) if end else len(src)
    return src[i:j]


def check(overrides=None):
    fails = []

    def need(cond, msg):
        if not cond:
            fails.append(msg)

    plug = read("MomentBridgePluginSettings.swift",
                overrides)
    ext = read("MomentBridgePluginDetail.swift", overrides)
    skel = read("MomentBridgePluginSkeleton.swift", overrides)
    settings = read("MomentBridgeSettings.swift", overrides)
    for name, src in (("PluginSettings", plug),
                      ("ExtUX", ext)):
        need(len(src.splitlines()) <= 1000,
             f"{name}: over 1000 lines")

    body = section(plug, "    var body: some View",
                   "    /// 商店页", fails)
    store_page = section(body, "case .store:",
                         "case .installed:", fails)
    installed_page = section(body, "case .installed:",
                             "case .developer:", fails)
    installed_row = section(
        plug, "    private func pluginRow(",
        "    /// 超时横幅")
    sideload = section(
        plug, "    private var otherInstallGroup",
        "    private func showToast", fails)  # 改判血统（2026-12-31 真分页）：filteredEntries 全量筛选退役，侧载段尾锚随迁 showToast
    store_row = section(
        plug, "    private func indexRow(",
        "    func downloadFromIndex(")
    # 线N改判：详情动作认 detailStoreAction 区段
    detail_index = section(
        ext, "    func detailStoreAction(",
        "    @ViewBuilder\n    func detailPendingAction(")

    # 可更新徽章挂扩展主页插件行（条目1）
    need("pluginsUpdateBadge" in settings
         and "pluginStore.updateCount > 0" in settings
         and "bridge.plugins_update_badge" in settings,
         "plugins row missing update badge count")

    # 侧载只在商店段：共用 body 与已安装行
    # 零侧载键，商店段引用 otherInstallSection
    for key in SIDELOAD_KEYS:
        need(key not in body,
             f"sideload key {key} back in shared body")
        need(key not in installed_row,
             f"sideload key {key} in installed row")
        need(key in sideload,
             f"sideload key {key} missing in store segment")
    # 287 改判：侧载迁开发者页工具栏，
    # 商店/已安装零引用、开发者模式门控。
    tools = section(plug, "private var developerToolsCard",
                    "    // 工具用户话", fails)
    need(body.count("otherInstallGroup") == 0
         and "otherInstallGroup" not in store_page
         and "otherInstallGroup" in tools
         and "if store.developerMode" in tools,
         "sideload not developer-page gated")
    need("otherInstallGroup" not in installed_page,
         "sideload referenced from installed page")

    # 更新执行面唯一：更新钮键只在已安装行，
    # 商店行/商店详情零更新执行
    need("bridge.plugin_index_update\"" in installed_row
         and "downloadFromIndex(entry)" in installed_row
         and "if let version = updateVersion(item)"
         and "resolveIndexEntry(" in installed_row  # 改判血统（2026-12-31 真分页）：更新行认 slim 恒显+按页定位
         in installed_row,
         "installed row missing update execution")
    need("bridge.plugin_index_update\"" not in store_row,
         "store row regained update execution")
    need("bridge.plugin_index_update\"" not in detail_index,
         "store detail regained update execution")
    need(plug.count("bridge.plugin_index_update\"") == 1
         and ext.count("bridge.plugin_index_update\"") == 0,
         "update execution surface not unique")

    # 商店已装只显静态徽章（2026-12-28
    # 锤子菜单分专属页，已安装不在同页）；
    # 未装保留安装（获得面）
    # 线N改判：行尾徽章认 rowBadges 声明表
    need("BridgeCapsule(" in store_row
         and "rowBadge(surface: .store" in store_row
         and "bridge.plugin_badge_updatable" in skel
         and "ui.tab" not in store_row,
         "store installed badge missing")
    need("badge.kind == .action" in store_row
         and "bridge.plugin_index_install" in skel,
         "store install for uninstalled missing")
    # 查看已安装须关弹层+切已安装专属页：
    # 只关弹层回商店页等于无跳转（2026-
    # 12-28 真机点名，分页面后旧同页假设
    # 失效）。
    need("bridge.plugin_view_installed" in detail_index
         and "ui.detail = nil" in detail_index
         and "page = .installed" in detail_index
         and "ui.tab" not in detail_index,
         "store detail view-installed missing")

    # 五语新键齐全且占位符同账
    for code in LANGS:
        data = json.loads(
            (LANG / f"{code}.json").read_text())
        for key in NEW_KEYS:
            need(key in data and data[key],
                 f"{code}: missing {key}")
        need("{updates}" in data.get(NEW_KEYS[0], ""),
             f"{code}: update badge placeholders drift")
        need("bridge.plugin_view_installed_name"
             not in data,
             f"{code}: retired view-installed-name back")

    return fails


def self_test():
    base = {n: read(n) for n in (
        "MomentBridgePluginSettings.swift",
        "MomentBridgePluginDetail.swift",
        "MomentBridgePluginSkeleton.swift",
        "MomentBridgeSettings.swift")}
    plug = base["MomentBridgePluginSettings.swift"]
    ext = base["MomentBridgePluginDetail.swift"]
    skel = base["MomentBridgePluginSkeleton.swift"]
    settings = base["MomentBridgeSettings.swift"]
    cases = {
        "store row update button back": (
            "MomentBridgePluginSkeleton.swift",
            skel.replace(
                '"bridge.plugin_badge_updatable"',
                '"bridge.plugin_index_update"', 1)),
        "sideload back in shared body": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "                case .installed:",
                "                case .installed:\n"
                "                    otherInstallGroup", 1)),
        "badge removed": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "badge.kind == .action",
                "badge.kind == .status", 1)),
        "segment update badge removed": (
            "MomentBridgeSettings.swift",
            settings.replace(
                "bridge.plugins_update_badge",
                "bridge.plugins_update_count")),
        "store detail update back": (
            "MomentBridgePluginDetail.swift",
            ext.replace(
                '"bridge.plugin_view_installed")',
                '"bridge.plugin_index_update")', 1)),
        "view-installed page switch removed": (
            "MomentBridgePluginDetail.swift",
            ext.replace(
                "                    page = .installed\n",
                "", 1)),
        "installed update row removed": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "downloadFromIndex(entry)",
                "downloadFromIndex(entry) //x", 1).replace(
                '"bridge.plugin_index_update"',
                '"bridge.plugin_index_upd"', 1)),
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
        print("PLUGIN-SEGMENT FAIL")
        for f in fails:
            print(" -", f)
        sys.exit(1)
    print("PLUGIN-SEGMENT PASS"
          + (" (incl. negative controls)"
             if "--self-test" in sys.argv else ""))

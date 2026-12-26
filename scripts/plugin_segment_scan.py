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
    "bridge.plugin_tab_installed_updates",
    "bridge.plugin_badge_updatable",
    "bridge.plugin_view_installed",
    "bridge.plugin_view_installed_name",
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


def section(src, start, end=None):
    i = src.index(start)
    j = src.index(end, i) if end else len(src)
    return src[i:j]


def check(overrides=None):
    fails = []

    def need(cond, msg):
        if not cond:
            fails.append(msg)

    plug = read("MomentBridgePluginSettings.swift",
                overrides)
    ext = read("MomentBridgeExtUX.swift", overrides)
    for name, src in (("PluginSettings", plug),
                      ("ExtUX", ext)):
        need(len(src.splitlines()) <= 1000,
             f"{name}: over 1000 lines")

    body = section(plug, "    var body: some View",
                   "    /// 工具名用户话映射")
    installed_row = section(
        plug, "    private func pluginRow(",
        "    /// 超时横幅")
    store = section(plug, "    private var indexSection",
                    "    private var filteredEntries")
    sideload = section(
        plug, "    private var otherInstallSection",
        "    private var filteredEntries")
    store_row = section(
        plug, "    private func indexRow(",
        "    func downloadFromIndex(")
    actions = section(ext, "    func detailActions(")
    detail_index = section(
        actions, "        case .index(let id):",
        "        case .pending:")

    # 分段计数徽章：可更新数挂已安装段
    need("bridge.plugin_tab_installed_updates" in body
         and "store.updateCount" in body,
         "installed segment missing update badge count")

    # 侧载只在商店段：共用 body 与已安装行
    # 零侧载键，商店段引用 otherInstallSection
    for key in SIDELOAD_KEYS:
        need(key not in body,
             f"sideload key {key} back in shared body")
        need(key not in installed_row,
             f"sideload key {key} in installed row")
        need(key in sideload,
             f"sideload key {key} missing in store segment")
    need("otherInstallSection" in store,
         "store segment missing sideload section")
    need(body.count("otherInstallSection") == 0,
         "sideload referenced from shared body")

    # 更新执行面唯一：更新钮键只在已安装行，
    # 商店行/商店详情零更新执行
    need("bridge.plugin_index_update\"" in installed_row
         and "downloadFromIndex(entry)" in installed_row
         and "if let entry = updateEntry(item) {"
         in installed_row,
         "installed row missing update execution")
    need("bridge.plugin_index_update\"" not in store_row,
         "store row regained update execution")
    need("bridge.plugin_index_update\"" not in detail_index,
         "store detail regained update execution")
    need(plug.count("bridge.plugin_index_update\"") == 1
         and ext.count("bridge.plugin_index_update\"") == 0,
         "update execution surface not unique")

    # 商店已装只显徽章 + 点按跳已安装；
    # 未装保留安装（获得面）
    need("BridgeCapsule(" in store_row
         and "bridge.plugin_badge_updatable" in store_row
         and "ui.tab = .installed" in store_row,
         "store installed badge/jump missing")
    need("if installed == nil {" in store_row
         and "bridge.plugin_index_install" in store_row,
         "store install for uninstalled missing")
    need("bridge.plugin_view_installed" in detail_index
         and "ui.tab = .installed" in detail_index,
         "store detail jump-to-installed missing")

    # 五语新键齐全且占位符同账
    for code in LANGS:
        data = json.loads(
            (LANG / f"{code}.json").read_text())
        for key in NEW_KEYS:
            need(key in data and data[key],
                 f"{code}: missing {key}")
        need("{count}" in data.get(NEW_KEYS[0], "")
             and "{updates}" in data.get(NEW_KEYS[0], ""),
             f"{code}: tab updates placeholders drift")
        need("{name}" in data.get(NEW_KEYS[3], ""),
             f"{code}: view installed name placeholder drift")

    return fails


def self_test():
    base = {n: read(n) for n in (
        "MomentBridgePluginSettings.swift",
        "MomentBridgeExtUX.swift")}
    plug = base["MomentBridgePluginSettings.swift"]
    ext = base["MomentBridgeExtUX.swift"]
    cases = {
        "store row update button back": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                'Lang.t(updatable\n'
                '                            ? "bridge.plugin_badge_updatable"',
                'Lang.t(updatable\n'
                '                            ? "bridge.plugin_index_update"')),
        "sideload back in shared body": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "            if store.developerMode,",
                "            otherInstallSection\n"
                "            if store.developerMode,", 1)),
        "badge jump removed": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "                Button {\n"
                "                    ui.tab = .installed\n",
                "                Button {\n"
                "                    ui.tab = .index\n")),
        "segment update badge removed": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "bridge.plugin_tab_installed_updates",
                "bridge.plugin_tab_installed_count")),
        "store detail update back": (
            "MomentBridgeExtUX.swift",
            ext.replace(
                '"bridge.plugin_view_installed")',
                '"bridge.plugin_index_update")')),
        "installed update row removed": (
            "MomentBridgePluginSettings.swift",
            plug.replace(
                "if let entry = updateEntry(item) {",
                "if let entry = updateEntry(item), false {")),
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

# verify_ios 分段 37：组 [302]（MCP 桥升级阶段二可达性锁）。
echo "[302] 桥入口提升根直达/未配对引导卡/裁定记入（负对照：根桥行缺失或重复、引导卡无条件常驻、方案裁定未记即红）"
ord302=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
root = strip("MomentSettings.swift")
bs = strip("MomentBridgeSettings.swift")
adv = strip("MomentSettingsAdvanced.swift")
doc = open("../../../../docs/MCP-BRIDGE-UPGRADE.md").read()
checks = {
  # 根数据组桥行恰一、直达目的地与自检动作在位
  # 线N改判：根桥行认声明表extensions行route=.bridge
  "root_bridge_row": 'key: "extensions", kind: .nav' in open("MomentTextSize.swift").read()
      and "route: .bridge" in open("MomentTextSize.swift").read()
      and "case .bridge:" in adv
      and "BridgeSettingsView(" in adv,
  # 未配对连接卡条件呈现（配对后退场），非无条件常驻
  # （272 批 H 线合并页改判：hero 为连接唯一入口，
  # 开始动作只在 hero 一处、确认流入 hero）
  "guide_card_conditional": "else if !bridge.isPaired" in bs
      and '"bridge.hero_connect_title"' in bs
      and '"bridge.hero_connect_note"' in bs
      and bs.count("bridge.beginPairing()") == 1
      and bs.count("pairPending(pending") == 1,
  # 内容升级：概览卡在位；插件占位卡阶段四
  # 退役改挂管理面（改判血统：占位→真面，
  # plugins_title 键迁管理面文件消费；五组重组改判：组头作标题迁回桥页、卡内去重）
  # （272 批 A 线改判：插件面带容器宽参数，
  # 无参字面退役、认构造点）
  "overview_plugins": "heroCard" in bs
      and "BridgePluginSectionView(" in bs
      and '"bridge.plugins_title"' in bs
      and 'Lang.t("bridge.plugins_title")'
          not in strip("MomentBridgePluginSettings.swift"),
  # 四项裁定记入方案文档
  "decisions_recorded": all(k in doc for k in (
      "端到端加密帧", "自有 Git", "工具级声明",
      "二→三→四→五")),
  # 定名 Moment 扩展（2026-12-26 用户裁定）：
  # 五语用户面旧名零残留、新名在位、副标题键退役零残留
  "rename_extensions": all(
      old not in open(f"../../web/lang/{lang}.json").read()
      and "Moment" in open(f"../../web/lang/{lang}.json").read()
      and '"bridge.subtitle"' not in open(
          f"../../web/lang/{lang}.json").read()
      for lang, old in (
          ("zh-CN", "MCP 桥"), ("zh-TW", "MCP 橋"),
          ("en-US", "MCP Bridge"),
          ("ja-JP", "MCP ブリッジ"),
          ("ko-KR", "MCP 브리지")))
      and 'Lang.t("bridge.subtitle")' not in bs,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord302" ] && ok "CC302 桥可达性在位" \
  || bad "CC302 缺项：$ord302"

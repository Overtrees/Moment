# verify_ios 分段 99：组 [452] 卡片样式
# 生效单源（2026-12-31 真机：多件安装后
# 正文默认生效已装件、详情提示未设为当前/
# 当前生效默认，提示与实际分叉）。定因：
# 一期解释器/导出认首个启用声明、二期选择
# 面认选择键，两派生未汇合。根治：实际
# 生效只认选择键所指且已装启用声明有效件，
# 详情提示/正文/导出三面同认派生单点，仅
# 安装未选恒默认骨架。负对照：正文/导出
# 回首个启用件、Web 正文抽令牌类必红。
echo "[452] 卡片样式生效单源（负对照：首个启用件生效/抽接线即红）"
ord452=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//")
        and not ln.lstrip().startswith("#"))
core = code("MomentCardStyleCore.swift")
view = code("MomentCardStyleSettings.swift")
layout = code("MomentCardLayout.swift")
export_ios = code("MomentExportBlocks.swift")
hosts = code("../../web/src/card_layout_hosts.rs")
blocks = code("../../web/src/blocks.rs")
export_web = code("../../web/src/editor/export.rs")
panel = code("../../web/plugin-host/panel.js")
web = code("../../web/plugin-host/card-style.js")
KEY = "moment.cardStyle.selectedPluginId.v1"

def judge(core, view, layout, export_ios,
          hosts, blocks, export_web, panel, web):
    return {
      # iOS 派生单点：effectiveOption 只认
      # 选择键，详情提示与 effectiveInstalled
      # 同认 effectiveId
      "ios_derivation": "effectiveOption" in core
          and "$0.id == selected" in core
          and "func effectiveInstalled" in view
          and view.count(
              "CardStyleSelection.effectiveId") >= 2,
      # iOS 正文：只认生效件，无首个启用循环
      "ios_body": "effectiveInstalled" in layout
          and "for item in BridgePluginStore" not in layout
          and "where item.enabled" not in layout,
      # iOS 导出：只供生效件，无全启用供数
      "ios_export": "effectiveInstalled" in export_ios
          and ".filter { $0.enabled }" not in export_ios,
      # Web 派生单点：选择键字面+有效性门+
      # 只认所指件（manifest.id 对账）
      "web_derivation": KEY in hosts
          and "fn effective_declaration" in hosts
          and "declaration_valid" in hosts
          and 'manifest.get("id")' in hosts
          and "effective_declaration_from_storage"
              in hosts,
      # Web 正文：两卡型 ready 面挂令牌类，
      # 认存储面生效单点（冷载不靠面板脚本）
      "web_body": "fn card_style_classes" in blocks
          and "effective_declaration_from_storage"
              in blocks
          and 'card_style_classes("musicCard"'
              in blocks
          and 'card_style_classes("link-card"'
              in blocks,
      # Web 导出：只供生效件，无全启用抽取
      "web_export": "effective_declaration("
              in export_web
          and "effective_declaration_from_storage"
              in export_web
          and "按插件 id 序" not in export_web,
      # Web 提示同派生：详情/列表认
      # CS.effectiveId（只认选择键）
      "web_prompt": panel.count("CS.effectiveId") >= 2
          and "function effectiveId(selected, options)"
              in web,
    }

srcs = (core, view, layout, export_ios,
        hosts, blocks, export_web, panel, web)
checks = judge(*srcs)
mutants = []
for i, old in [
        (2, "effectiveInstalled"),
        (3, "effectiveInstalled"),
        (4, "fn effective_declaration"),
        (5, 'card_style_classes("musicCard"'),
        (5, 'card_style_classes("link-card"'),
        (6, "effective_declaration_from_storage"),
        (1, "func effectiveInstalled")]:
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
# 旧形态复活：正文回首个启用件循环必红
m = list(srcs)
m[2] = m[2] + ("\nfor item in BridgePluginStore"
               ".shared.installed where item.enabled {}")
mutants.append(tuple(m))
m = list(srcs)
m[3] = m[3] + "\n.filter { $0.enabled }"
mutants.append(tuple(m))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord452" ] && ok "CC452 生效单源三面接线在位" \
  || bad "CC452 缺项：$ord452"
# 行为锁：Web 派生多件未选恒默认、选谁
# 生效谁（与 Rust effective_only_selected
# 单测、Swift 核心 [442] 同格）
if command -v node >/dev/null 2>&1 \
   && node -e '
const CS = require("../../web/plugin-host/card-style.js");
let f = 0; const ck = (c, n) => { if (!c) { f++; console.log("FAIL " + n); } };
const opts = CS.optionsFromInstalled({
  a: { manifest: { id: "a", name: "A", cardLayout: {version:1,variants:[{layout:"row"}]} }, enabled: true },
  b: { manifest: { id: "b", name: "B", cardLayout: {version:1,variants:[{layout:"compact"}]} }, enabled: true },
});
ck(opts.length === 2, "two installed");
ck(CS.effectiveId(null, opts) === null, "installed-not-selected default");
ck(CS.effectiveId("b", opts) === "b", "selected wins");
ck(CS.effectiveId("a", opts.map(o => o.id === "a" ? {...o, enabled:false} : o)) === null, "disabled fallback");
process.exit(f ? 1 : 0);
'; then
  ok "CC452 Web 派生行为（未选默认/选谁生效谁）"
else
  bad "CC452 Web 派生行为漂移"
fi

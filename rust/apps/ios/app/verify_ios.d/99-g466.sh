# verify_ios 分段 99：组 [466] 卡片样式
# 状态实时共享（2026-12-31 真机：已设其他
# 样式后，未设为当前的插件详情仍显示默认
# 样式）。定因：横屏对比预览目标是详情会
# 话暂态却跨会话残留（iOS PluginUI 预览
# 主人/键、Web panel 同账），重开详情仍认
# 上次预览的默认骨架/他件，段标题/预览/
# 状态词与选择键单源派生分叉。根治：详情
# 开/关/换插件即清预览目标（双端同面），
# 详情恒认本插件+effectiveId 派生；样式2
# 设为当前直接覆盖样式1（单键写者无恢复
# 前置），插件1自动回未设为当前且详情明
# 示当前生效样式名/默认。负对照：抽清预览
# 接线/加恢复前置守卫必红。
echo "[466] 卡片样式状态共享（负对照：预览残留/恢复前置即红）"
ord466=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//")
        and not ln.lstrip().startswith("#"))
settings = code("MomentBridgePluginSettings.swift")
view = code("MomentCardStyleSettings.swift")
panel = code("../../web/plugin-host/panel.js")
web = code("../../web/plugin-host/card-style.js")

def judge(settings, view, panel, web):
    return {
      # iOS 预览暂态随详情目标切换清零
      "ios_preview_reset":
          "didSet" in settings
          and "resetCardStylePreview(" in settings
          and "old?.id != detail?.id" in view
          and "cardStylePreviewOwner = nil" in view
          and "cardStylePreviewKey = nil" in view,
      # iOS 切换直覆盖：主钮单键写目标，
      # 无先恢复默认守卫；非当前详情明示
      # 当前生效名（默认认 default 键）
      "ios_switch_overwrite":
          "styleStore.select(targetId)" in view
          and "selectedId == nil" not in
              view.split("styleStore.select(targetId)")[0][-400:]
          and "bridge.card_style_current_is" in view
          and "bridge.card_style_default" in view
          and "bridge.card_style_not_current" in view,
      # Web 预览暂态：开/关/换详情全清
      # （定义 1 + 调用 >=6）
      "web_preview_reset":
          panel.count("resetCardStylePreview") >= 7
          and "cardStylePreviewOwner = null"
              in panel
          and "cardStylePreviewKey = null"
              in panel,
      # Web 切换直覆盖+当前名明示同面
      "web_switch_overwrite":
          "CS.saveSelected(id)" in panel
          and "bridge.card_style_current_is" in panel
          and "bridge.card_style_not_current" in panel
          and "function saveSelected" in web,
    }

srcs = (settings, view, panel, web)
checks = judge(*srcs)
mutants = []
for i, old in [
        (1, "cardStylePreviewOwner = nil"),
        (1, "old?.id != detail?.id"),
        (0, "resetCardStylePreview("),
        (1, "styleStore.select(targetId)"),
        (1, "bridge.card_style_current_is"),
        (2, "resetCardStylePreview();"),
        (2, "CS.saveSelected(id)")]:
    m = list(srcs)
    m[i] = m[i].replace(old, "x")
    mutants.append(tuple(m))
checks["neg_mutants_red"] = all(
    not all(judge(*m).values()) for m in mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad))
PYEOF
)
[ -z "$ord466" ] && ok "CC466 状态共享接线在位" \
  || bad "CC466 缺项：$ord466"
# 行为锁：单键切换序列——选1生效1、选2
# 直覆盖生效2（1 自动未设为当前）、清键
# 回默认；与 iOS CardStyleSelection 同派生
if command -v node >/dev/null 2>&1 \
   && node -e '
const CS = require("../../web/plugin-host/card-style.js");
let f = 0; const ck = (c, n) => { if (!c) { f++; console.log("FAIL " + n); } };
const store = { v: null,
  getItem() { return this.v; },
  setItem(k, v) { this.v = v; },
  removeItem() { this.v = null; } };
const opts = CS.optionsFromInstalled({
  a: { manifest: { id: "a", name: "A", cardLayout: {version:1,variants:[{layout:"row"}]} }, enabled: true },
  b: { manifest: { id: "b", name: "B", cardLayout: {version:1,variants:[{layout:"compact"}]} }, enabled: true },
});
const eff = () => CS.effectiveId(CS.loadSelected(store), opts);
ck(eff() === null, "default before select");
CS.saveSelected("a", store);
ck(eff() === "a", "style1 current");
CS.saveSelected("b", store);
ck(eff() === "b", "style2 overwrites without restore");
ck(eff() !== "a", "style1 back to not-current");
CS.saveSelected(null, store);
ck(eff() === null, "restore default");
process.exit(f ? 1 : 0);
'; then
  ok "CC466 单键切换行为（直覆盖/回默认）"
else
  bad "CC466 单键切换行为漂移"
fi

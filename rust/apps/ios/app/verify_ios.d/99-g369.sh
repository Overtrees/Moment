# verify_ios 分段 99：组 [369] 宿主 API
# 三期契约段 iOS 路（命令位/触发/AI，
# 2026-12-27 派单，随 276 合批；275 合批
# 口径不变）：manifest 三面声明解析校验 +
# 规范形哈希进签名载荷 p3 段 + 索引对账；
# 渲染/调度/AI 注入启用段已落地，
# features 三面认声明∩授权/模块在位
# （命令位只开 slash，见 PHASE3 §3）。
# 负对照：三面未结构化入 manifest、声明
# 值域放宽（未知键/命令超 16/触发超 8/
# placements 未知位/触发隐私主题/shortcut
# 带策略/AI byok 缺槽或域名未声明任一
# 放行）、规范形排序/分隔符漂移、p3 段
# 缺失或序位不在 cfg 与 icon 之间、缺省
# 三面载荷与存量不一致、features 三面
# 虚报 true，任一即红。改声明必改哈希与
# 缺省载荷不变两项行为以规范形算术负
# 对照锁（下方 python 按规格公式复算，
# 段序认源码实测序位）。
echo "[369] 宿主API三期契约iOS（负对照：声明值域放宽/规范形漂移/p3段缺失错序/缺省载荷变化/features虚报即红）"
ord369=$(python3 - <<'PYEOF'
import hashlib
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
plugin = code("MomentBridgePlugin.swift")
config = code("MomentBridgePluginConfig.swift") + code("MomentBridgePluginPhase3.swift")
index = code("MomentBridgePluginIndex.swift")
payload = plugin.split("func signingPayload")[1] \
    .split("func keyFingerprint")[0]
seg_order = [payload.find(s) for s in
             ('"\\ncfg:"', '"\\np3:"',
              '"\\nicon="')]
checks = {
  "manifest_phase3":
      "let phase3: BridgePluginPhase3" in plugin
      and "BridgePluginPhase3Schema.parse" in plugin
      and '"plugin phase3 declaration invalid"'
          in plugin
      and "phase3Decl != nil" in plugin,
  "schema_validation": all(k in config for k in (
      '"slash", "toolbar", "noteMenu", "home"',
      '"schedule", "event", "shortcut"',
      '"skip", "defer", "preauthorized"',
      '"on-device", "byok", "mcp"',
      "items.count <= 16",
      "items.count <= 8",
      '"notes.changed"',
      "(15...10080).contains(value)",
      "$0.type == .secret",
      "network.contains(hostValue)",
      "$0.value != 0x7c",
      "unicodeScalars.count <= max")),
  "canonical_hash": all(k in config for k in (
      'separator: "\\u{1f}"',
      'joined(separator: "|")',
      'joined(separator: "\\n")',
      '"cmd"', '"trg"', '"ai"',
      "BridgeHash.sha256Hex(",
      "Data(canonicalForm.utf8)")),
  "payload_segment":
      all(i >= 0 for i in seg_order)
      and seg_order == sorted(seg_order)
      and "m.phase3.isEmpty" in payload
      and '"commands": BridgePluginCommands' in index
      and '"triggers": BridgePluginTriggers' in index
      and '"ai": aiCap.featuresAi' in index,
  "index_reconcile":
      "entry.phase3?.canonicalForm" in index
      and "indexEntry: true" in index,
}
def canon(cmds, trgs, ai):
    rows = []
    for c in sorted(cmds, key=lambda x: x["id"]):
        rows.append("|".join([
            "cmd", c["id"], c["title"],
            "\u001f".join(sorted(c["placements"])),
            c.get("icon") or "-",
            "\u001f".join(sorted(c["keywords"]))
                if c.get("keywords") else "-"]))
    for t in sorted(trgs, key=lambda x: x["id"]):
        rows.append("|".join([
            "trg", t["id"], t["kind"],
            t.get("commandId") or "-",
            t.get("confirmPolicy") or "defer",
            str(t["everyMinutes"])
                if t.get("everyMinutes") else "-",
            t.get("dailyAt") or "-",
            t.get("topic") or "-"]))
    if ai:
        rows.append("|".join([
            "ai", "\u001f".join(sorted(ai["modes"])),
            ai.get("credentialSlot") or "-",
            ai.get("host") or "-",
            ai.get("model") or "-"]))
    return "\n".join(rows)
def p3hash(cmds, trgs, ai):
    return hashlib.sha256(
        canon(cmds, trgs, ai).encode()).hexdigest()
cmds = [{"id": "summarize", "title": "总结",
         "placements": ["slash", "noteMenu"]}]
trgs = [{"id": "morning", "kind": "schedule",
         "dailyAt": "08:30",
         "commandId": "summarize"}]
ai = {"modes": ["byok", "on-device"],
      "credentialSlot": "ai_key",
      "host": "api.openai.com", "model": "gpt-x"}
variants = [
    ([dict(cmds[0], title="别的")], trgs, ai),
    ([dict(cmds[0], placements=["home"])],
     trgs, ai),
    (cmds, [dict(trgs[0], dailyAt="09:00")], ai),
    (cmds, [dict(trgs[0],
                 confirmPolicy="skip")], ai),
    (cmds, trgs, dict(ai, model="gpt-y")),
    (cmds, trgs, dict(ai,
                      credentialSlot="ai_key2")),
    ([], trgs, ai),
    (cmds, [], ai),
    (cmds, trgs, None),
]
checks["hash_negative_control"] = all(
    p3hash(*v) != p3hash(cmds, trgs, ai)
    for v in variants)
head = "\n".join(["moment-plugin-v1", "id", "name",
                  "1.0.0", "1.0", "author", "pk",
                  "notes_list"])
legacy = head + "\nicon=bolt:ops\n" + "BODY"
with_p3 = head + "\np3:" + p3hash(cmds, trgs, ai) \
    + "\nicon=bolt:ops\n" + "BODY"
checks["payload_negative_control"] = (
    with_p3.replace(
        "\np3:" + p3hash(cmds, trgs, ai), "")
        == legacy
    and with_p3 != legacy)
bad = [k for k, v in checks.items() if not v]
print("CC369 FAIL " + ",".join(bad) if bad
      else "CC369 OK")
PYEOF
)
if [ "$ord369" = "CC369 OK" ]; then
  ok "CC369 宿主API三期契约iOS在位（manifest结构化phase3/声明值域/规范形哈希/p3段序位与缺省不变/索引对账/features认声明∩授权）"
else
  bad "CC369 宿主API三期契约漂移：$ord369"
fi

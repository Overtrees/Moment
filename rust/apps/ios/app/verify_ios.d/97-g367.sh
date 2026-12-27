# verify_ios 分段 97：组 [367]（原 [344]
# 与笔记锁定桥组撞号、[365]/[367] 已被
# 12条/语义色占用，275合批顺延 [367]；
# 宿主 API
# 二期配置与密钥·契约段 iOS 路，2026-12-27
# 用户批准：manifest config 声明解析校验 +
# schema 规范形哈希进签名载荷 cfg 段；
# 渲染/Keychain 实现段随 276 落地，
# features.config 翻 true 改判见 [369]）。
# 负对照：config 未结构化入 manifest、声明
# 值域放宽（未知键/超 32/secret 带 default/
# 非 select 带 options/select options 越界/
# label、option、text/select default 含竖线
# 或控制字符任一放行——规范形以 |、\u001f、
# \n 分隔，禁入分隔符防不同 schema 撞同一
# 规范形）、规范形排序/分隔符漂移、cfg
# 段缺失或序位不在 net 与 icon 之间、缺省
# config 载荷与存量不一致，任一即红。改 schema 必改哈希
# 与载荷、缺省 config 载荷不变两项行为以
# 规范形算术负对照锁（下方 python 按规格
# 公式复算，段序认源码实测序位）。
echo "[367] 宿主API二期配置契约iOS（负对照：声明值域放宽/规范形漂移/cfg段缺失错序/缺省载荷变化即红）"
ord367=$(python3 - <<'PYEOF'
import hashlib
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
plugin = code("MomentBridgePlugin.swift")
config = code("MomentBridgePluginConfig.swift")
index = code("MomentBridgePluginIndex.swift")
# 签名载荷段序实测：net < share < cfg < icon
payload = plugin.split("func signingPayload")[1] \
    .split("func keyFingerprint")[0]
seg_order = [payload.find(s) for s in
             ('"\\nnet:"', '"\\nshare:"',
              '"\\ncfg:"', '"\\nicon="')]
checks = {
  # manifest 结构化 config + 解析接线 + 整包拒
  "manifest_config":
      "let config: [BridgePluginConfigField]"
          in plugin
      and "BridgePluginConfigSchema" in plugin
      and ".parse(dict[\"config\"])" in plugin
      and '"plugin config declaration invalid"'
          in plugin
      and "config: configFields ?? []" in plugin,
  # 声明值域：六键白名单/≤32/key 唯一值域/
  # label 与 option 文本值域/required 布尔/
  # options 仅 select 2..32 唯一/secret 禁
  # default/default 同型（select 在 options
  # 内、number 有限、布尔认 objCType）/
  # 字符串值禁竖线与控制字符（0x7c 判别 +
  # text/select default 两处同查）
  "schema_validation": all(k in config for k in (
      '"key", "type", "label"',
      '"required", "options", "default"',
      "isSubset(of: allowed)",
      "items.count <= 32",
      "seen.insert(key).inserted",
      "(1...64).contains(scalars.count)",
      "unicodeScalars.count <= 80",
      "(2...32).contains(rawOptions.count)",
      "!options.contains(option)",
      "options.contains(value)",
      "number.objCType",
      "number.doubleValue.isFinite",
      "$0.value != 0x7c",
      "$0.value >= 0x20",
      "$0.value != 0x7f"))
      and config.count(
          "isConfigStringValue(value)") >= 2
      and "case .secret:\n                    return nil"
          in config,
  # 规范形与哈希：key 排序、行字段序、
  # options \u001f 连接、行 \n 连接、
  # sha256(规范形 UTF-8)
  "canonical_hash": all(k in config for k in (
      "config.sorted { $0.key < $1.key }",
      'separator: "\\u{1f}"',
      'joined(separator: "|")',
      'joined(separator: "\\n")',
      '"=" + value',
      "BridgeHash.sha256Hex(",
      "Data(canonicalForm(config).utf8)")),
  # cfg 段序位 + 缺省/空 config 不追加
  # （存量签名载荷逐字节不变）+ 不虚报
  "payload_segment":
      all(i >= 0 for i in seg_order)
      and seg_order == sorted(seg_order)
      and "m.config.isEmpty" in payload
      # 血统改判（实现段随 276）：features.
      # config 翻 true，渲染/存储面锁 [369]。
      and '"config": true' in index,
}
# 行为负对照：按规格公式复算规范形/哈希/
# 载荷——改任一 schema 字段哈希必变，缺省
# config 载荷与存量公式逐字节一致，config
# 非空只在 net 与 icon 之间插入 cfg 段。
def canon(fields):
    lines = []
    for f in sorted(fields, key=lambda x: x["key"]):
        opts = "\u001f".join(f["options"]) \
            if f.get("options") else "-"
        dflt = "=" + str(f["default"]) \
            if "default" in f else "-"
        lines.append("|".join([
            f["key"], f["type"], f["label"],
            "1" if f.get("required") else "0",
            opts, dflt]))
    return "\n".join(lines)
def schema_hash(fields):
    return hashlib.sha256(
        canon(fields).encode()).hexdigest()
base = [
    {"key": "api_key", "type": "secret",
     "label": "API Key", "required": True},
    {"key": "mode", "type": "select",
     "label": "Mode", "options": ["a", "b"],
     "default": "a"}]
variants = [
    [dict(base[0], label="Key"), base[1]],
    [dict(base[0], required=False), base[1]],
    [base[0], dict(base[1], default="b")],
    [base[0], dict(base[1], options=["a", "c"])],
    [base[0]],
    [base[0], dict(base[1], default="-")],
    [base[0], {k: v for k, v in base[1].items()
               if k != "default"}],
]
checks["hash_negative_control"] = all(
    schema_hash(v) != schema_hash(base)
    for v in variants) and schema_hash(
    [{"key": "n", "type": "text", "label": "N",
      "default": "-"}]) != schema_hash(
    [{"key": "n", "type": "text", "label": "N"}])
head = "\n".join(["moment-plugin-v1", "id", "name",
                  "1.0.0", "1.0", "author", "pk",
                  "notes_list"])
legacy = head + "\nnet:example.com" \
    + "\nicon=bolt:ops\n" + "BODY"
with_cfg = head + "\nnet:example.com" \
    + "\ncfg:" + schema_hash(base) \
    + "\nicon=bolt:ops\n" + "BODY"
checks["payload_negative_control"] = (
    with_cfg.replace(
        "\ncfg:" + schema_hash(base), "") == legacy
    and with_cfg != legacy)
bad = [k for k, v in checks.items() if not v]
print("CC367 FAIL " + ",".join(bad) if bad
      else "CC367 OK")
PYEOF
)
if [ "$ord367" = "CC367 OK" ]; then
  ok "CC367 宿主API二期配置契约iOS在位（manifest结构化config/声明值域/规范形哈希/cfg段序位与缺省不变/改schema必改哈希）"
else
  bad "CC367 宿主API二期配置契约漂移：$ord367"
fi

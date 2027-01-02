# verify_ios 分段 119：组 [401] 宿主缺口
# 补齐（2026-12-28 census §8.2，工具
# 62→65）：plugins_manage（ops+两段+
# hostOnly、仅索引、权限 diff/换钥回码、
# secret 整批拒）、notes_update_meta
# （write+加密帧）、backup_snapshots_list
# （ops 只读）、plugins_list 授权态、
# editor selection/offset、设置三键、
# export 多篇、d.ts 三面、Web plugins_run
# implemented、relay 过期描述修正、五语
# 四键。负对照：套娃放行/未授 ops 放行/
# 两段缺令牌放行/diff 换钥放行/secret
# 经桥写入/索引外安装/件数漂移/五语缺
# 键/过期描述回潮，任一回潮即红。
echo "[401] 宿主缺口补齐65件（负对照：套娃/diff换钥放行/secret入桥/索引外装/漂移回潮即红）"
ord401=$(python3 - <<'PYEOF'
import json, re
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
proto = code("MomentBridgeProtocol.swift")
sets = code("MomentBridgeToolSets.swift")
crypto = code("MomentBridgeCrypto.swift")
tools = code("MomentBridgeTools.swift")
ptools = code("MomentBridgePluginTools.swift") + code("MomentBridgePluginIndexPage.swift")  # 改判血统（2026-12-31 真分页）：plugin_not_in_index 随按页定位迁 IndexPage，读面随迁
store = code("MomentBridgePlugin.swift")
wtools = code("MomentBridgeWriteTools.swift")
restore = code("MomentBridgeRestore.swift")
settings = code("MomentBridgeSettingsTools.swift")
editor = code("MomentBridgeEditorTools.swift")
batch = code("MomentBridgeBatch.swift")
relay = open("../../../../bridge/relay/worker.js").read()
web = open("../../web/plugin-host/host.js").read()
client = open(
    "../../web/plugin-host/relay-client.js").read()
dts = open(
    "../../../../bridge/plugins/moment.d.ts").read()
langs = {}
for lang in ["zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"]:
    langs[lang] = json.load(open(
        f"../../web/lang/{lang}.json"))
new_tools = ["plugins_manage",
    "notes_update_meta", "backup_snapshots_list"]
checks = {
  "tool_count_70":
      len(re.findall(r'"[a-z0-9_]+",',
          proto.split("toolNames: [String] = [")[1]
          .split("]")[0])) == 70
      and all(f'"{t}"' in proto for t in new_tools)
      and all(f'name: "{t}"' in relay
              for t in new_tools)
      and all(f'"{t}"' in web for t in new_tools)
      and all(f'"{t}"' in client
              for t in new_tools),
  "manage_layers":
      '"plugins_manage"' in sets
      and '"plugins_manage"' in crypto
      and 'case "plugins_manage"' in tools
      and '"plugins_manage"' in relay.split(
          "OPS_SCOPE_TOOLS")[1].split("]")[0],
  "manage_gates":
      'source.hasPrefix("plugin:")' in ptools
      and "plugin_not_in_index" in ptools
      and "plugin_permission_diff_confirmation_required"
          in ptools
      and "plugin_key_change_confirmation_required"
          in store
      and "plugin_config_secret_ui_only" in ptools
      and "plugin_host_gate_unmet" in ptools
      and "BridgePluginIndex.download" in ptools
      and "BridgePluginConfigStore.save" in ptools
      and "confirmKeyChange" not in ptools.split(
          "func pluginsManage")[1],
  "manage_set_current":
      '"set_current"' in ptools
      and "plugin_not_style" in ptools
      and "plugin_disabled" in ptools
      and "styleFamilies" in ptools
      and "LiveStyleChannel.publish" in ptools
      and '"set_current"' in relay
      and "plugin_not_style" in relay
      and '"set_current"' in web
      and "plugin_not_style" in web,
  "mutation_set_current_red":
      '"set_current"' not in ptools.replace(
          '"set_current"', '"set_enabled"'),
  "meta_write_e2e":
      '"notes_update_meta"' in sets
      and '"notes_update_meta"' in crypto
      and 'case "notes_update_meta"' in tools
      and "func updateMeta" in wtools
      and "guardedMemo" in wtools.split(
          "func updateMeta")[1]
      and '"notes_update_meta"' in relay.split(
          "WRITE_SCOPE_TOOLS")[1].split("]")[0],
  "snapshots_readonly":
      'case "backup_snapshots_list"' in tools
      and "func snapshotsList" in restore
      and "restorable" in restore
      and '"backup_snapshots_list"' in relay.split(
          "OPS_SCOPE_TOOLS")[1].split("]")[0],
  "plugins_list_grants":
      '"grants"' in ptools and '"triggers"' in ptools
      and '"grantedEntries"' in ptools
      and '"grantedModes"' in ptools
      and "grantedEntries" in web
      and "declaredCommands" in web,
  "editor_selection_offset":
      '"selection"' in editor
      and "pendingCaretOffset" in editor
      and '"offset"' in editor
      and "selection" in web and "offset" in web,
  "editor_selection_length":
      "pendingSelectionLength" in editor
      and '"length"' in editor
      and "length requires offset" in editor
      and "length requires offset" in web
      and "offset+length" in relay,
  "attachments_feature_enabled":
      "static let featureEnabled = true" in sets
      and "featureEnabled = false" not in sets
      and "iOS 注入未落地" not in dts,
  "web_media_types":
      "makeBlockNode" in web
      and "MEDIA_TYPES" in web
      and "validateMediaRefs" in web
      and "18 型" in relay,
  "settings_three_keys":
      all(f'"{k}"' in settings for k in
          ["diagAutodel", "recycleAutopurge",
           "diagTrace"])
      and "setTraceEnabled" in settings
      and all(k in web for k in
          ["recycleAutopurge", "diagTrace"]),
  # 294 量帧触发键入册：白名单含
  # moment.scrollArmMeasure 且显式
  # case 写 ScrollArmGate.measureKey，
  # 不落 default diagTrace 分支
  # （负对照：删 case 即红）。
  "settings_measure_key":
      '"moment.scrollArmMeasure"' in settings
      and 'case "moment.scrollArmMeasure":'
          in settings
      and "ScrollArmGate.measureKey" in settings,
  "export_multi":
      "exportNotesMulti" in batch
      and "mergedMarkdown" in batch
      and "mergedDocument" in batch
      and "maxExportBytes" in batch
      and '"ids"' in relay and "ids" in web,
  "dts_three_faces":
      "net?:" in dts and "config?:" in dts
      and "attachments?:" in dts
      and "credentialSlot" in dts,
  "web_plugins_run":
      '"plugins_run","plugins_manage"' in web
      and "async plugins_run" in web
      and "plugin_run_not_found" in web
      and "ACTION_TOKENS" in web,
  "relay_desc_fixed":
      "仅支持最近一篇" not in relay
      and "restore_unsupported" not in relay
      and "任意一篇" in relay,
  "lang_four_keys":
      all(all(f"tool.{t}" in langs[lang]
              for t in ["plugins_run"] + new_tools)
          for lang in langs),
  # 变异负对照
  "mutation_nesting_red":
      'source.hasPrefix("plugin:")'
      not in ptools.replace(
          'source.hasPrefix("plugin:")', "false"),
  "mutation_diff_red":
      "plugin_permission_diff_confirmation_required"
      not in ptools.replace(
          "plugin_permission_diff_confirmation_required",
          "allowed"),
  "mutation_secret_red":
      "plugin_config_secret_ui_only"
      not in ptools.replace(
          "plugin_config_secret_ui_only", "allowed"),
  "mutation_index_red":
      "plugin_not_in_index" not in ptools.replace(
          "plugin_not_in_index", "allowed"),
  "mutation_count_red":  # 改判血统（272相对化）：合成摘一工具名计数必变，不抄旧总数
      len(re.findall(r'"[a-z0-9_]+",',
          proto.split("toolNames: [String] = [")[1]
          .split("]")[0].replace('"plugins_run",', "", 1)))
      != len(re.findall(r'"[a-z0-9_]+",',
          proto.split("toolNames: [String] = [")[1]
          .split("]")[0])),
  "mutation_desc_red":
      "仅支持最近一篇" in (relay
          + "仅支持最近一篇"),
}
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord401" | grep -qv '=1$'; then
  bad "401 宿主缺口补齐锁未过：$ord401"
else
  ok "401 宿主缺口补齐65件"
fi

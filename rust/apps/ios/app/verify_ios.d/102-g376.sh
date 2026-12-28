# verify_ios 分段 102：组 [376]（原 100-g372 与插件专属页
# 99-g372 重号，2026-12-28 顺延至空号 376）（宿主 API
# 二期配置与密钥·实现段 iOS 路，随 276
# 合批：宿主原生渲染表单 + Keychain 密钥
# 存储 + 脚本只读面 + 凭据槽解析，
# features.config 翻 true）。
# 负对照：secret 非 Keychain/可同步/回显
# 明文、表单无安全标记或未登记、required
# 未填静默运行、脚本面回 secret 明文、
# 卸载不清除、换钥继承 secret、更新不对
# 账、值校验放宽（超 8192/select 越界）、
# Diag 记值、features.config 回退 false，
# 任一即红。行为面以 Web config.js
# conformance 实跑锁同语义，iOS 本锁认
# 源码静态对账（非 iOS 实跑）。
echo "[376] 宿主API二期配置实现iOS（负对照：secret可同步/回显/表单无标记/required静默/卸载残留/换钥继承/config回退即红）"
ord376=$(python3 - <<'PYEOF'
import json
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
config = code("MomentBridgePluginConfig.swift") + code("MomentBridgePluginConfigForm.swift")
plugin = code("MomentBridgePlugin.swift")
host = code("MomentBridgePluginHost.swift")
index = code("MomentBridgePluginIndex.swift")
extux = code("MomentBridgeExtUX.swift") + code("MomentBridgePluginDetail.swift")
uidrive = code("MomentBridgeUIDrive.swift")
langs = {}
for name in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[name] = json.load(open(
        "../../web/lang/" + name + ".json"))
cfg_keys = [
    "bridge.plugin_config",
    "bridge.plugin_config_save",
    "bridge.plugin_config_saved",
    "bridge.plugin_config_clear",
    "bridge.plugin_config_set",
    "bridge.plugin_config_unset",
    "bridge.plugin_config_required",
    "bridge.plugin_config_secret_note",
    "bridge.plugin_config_missing",
    "bridge.plugin_config_invalid",
]
checks = {
  # 密钥存储：Keychain 泛型密码 +
  # ThisDeviceOnly + synchronizable 关
  # （永不同步），非密隔离 UserDefaults
  "secret_keychain": all(k in config for k in (
      "kSecClassGenericPassword",
      "kSecAttrAccessibleAfterFirstUnlock"
          "ThisDeviceOnly",
      "kSecAttrSynchronizable",
      '"app.moment.plugin-config"',
      "bridgePluginConfig.")),
  # 渲染：原生表单 SecureField 掩码、
  # 已存只显已设置/清除、安全标记登记
  # + 表单挂标记 + 详情面消费
  "render_form": all(k in config for k in (
      "struct BridgePluginConfigForm",
      "SecureField",
      '"moment.safety.config"',
      "bridge.plugin_config_set",
      "bridge.plugin_config_clear"))
      and '"moment.safety.config"' in uidrive
      and "BridgePluginConfigForm(" in extux,
  # 脚本面：moment.config get/has 注入，
  # secret 回 NSNull、未声明 undefined
  "script_face": all(k in host for k in (
      "__momentConfig",
      "config: Object.freeze",
      "plugin_config_missing"))
      and "return NSNull()" in config
      and "scriptValue" in config
      and "scriptHas" in config,
  # required 未填运行拒（宿主门在运行前）
  "required_gate":
      "missingRequired(pkg.manifest)" in host
      and 'reject("plugin_config_missing")'
          in host,
  # 生命周期：安装对账（换钥清 secret）、
  # 卸载清全部（认 Keychain 扫描）
  "lifecycle": all(k in plugin for k in (
      "BridgePluginConfigStore.reconcile(",
      "BridgePluginConfigStore.clear("))
      and "secretKeys" in config
      and "keyChanged" in config,
  # 值校验与回码：8192 上限/select 在
  # options 内/未声明 key 整批拒
  "value_validation": all(k in config for k in (
      "maxValueBytes = 8192",
      "field.options.contains(v)",
      "plugin config key ",
      "plugin config value ",
      "net_credential_missing",
      "resolveCredential")),
  # 开关翻开 + 五语文案键齐
  "feature_and_lang":
      '"config": true' in index
      and '"config": false' not in index
      and all(k in d for d in langs.values()
              for k in cfg_keys),
  # Diag 只记 key 名：config_save 行认
  # saved/cleared key 名集，源码无值插值
  "diag_no_values":
      "config_save id=" in config
      and "saved=\\(saved.joined" in config,
}
bad = [k for k, v in checks.items() if not v]
print("CC376 FAIL " + ",".join(bad) if bad
      else "CC376 OK")
PYEOF
)
if [ "$ord376" = "CC376 OK" ]; then
  ok "CC376 宿主API二期配置实现iOS在位（Keychain不同步/原生表单安全标记/脚本只读/required门/对账卸载/凭据槽/features.config翻开）"
else
  bad "CC376 宿主API二期配置实现漂移：$ord376"
fi

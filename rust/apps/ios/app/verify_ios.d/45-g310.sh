# verify_ios 分段 45：组 [310]（界面操控第四层锁）。
echo "[310] uiDrive 四门（负对照：第四层默认勾选、未声明/未勾选放行、安全面可驱动、停止不断、签名载荷不绑声明即红）"
ord310=$(python3 - <<'PYEOF'
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
coord = strip("MomentBridge.swift")
pair = strip("MomentBridgePairing.swift")
setg = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgePluginDetail.swift") + strip("MomentBridgeAdvanced.swift")
plug = strip("MomentBridgePlugin.swift")
host = strip("MomentBridgePluginHost.swift") + strip("MomentBridgePluginHostOps.swift")  # HostOps拆分合读（driveUI搬移，线K）
eng = strip("MomentBridgeUIDrive.swift")
app = strip("MomentApp.swift")
relay = open("../../../../bridge/relay/worker.js").read()
conf = open(
    "../../../../bridge/contract/conformance.mjs").read()
sign = open(
    "../../../../bridge/plugins/sign-plugin.mjs").read()
checks = {
  # 第四层 scope 全链：宇宙集/配对确认/中继
  # 存储与网页表单/设置勾选默认不勾
  "scope_chain": '"read", "write", "ops", "ui"' in coord
      and 'selected.contains("ui")' in pair
      and 'scopes.includes("ui")' in relay
      and 'form.get("scope_ui")' in relay
      and "@Published var grantUI = false" in setg
      and "grantUI = true" not in setg
      and '"bridge.cap_uidrive"' in setg
      and '"bridge.pair_cap_uidrive_note"' in setg,
  # manifest 逐项声明 + 值域拒载 + 签名载荷
  # 绑定（作者工具/conformance 同式）
  "manifest_decl": "let uiDrive: [String]" in plug
      and 'dict["uiDrive"]' in plug
      and "BridgeUIDriveCapability.all" in plug
      and '"\\nui:"' in plug
      and '"\\nui:"' in conf
      and '"\\nui:"' in sign
      and "uiDrive ⊆" in conf,
  # 宿主四门：未声明拒、未勾选拒、deadline/
  # 配额共用、moment.ui 三能力注入
  "host_gates": "why=undeclared" in host
      and "why=ui_scope_ungranted" in host
      and 'coordinator.scopes.contains("ui")' in host
      and "manifest.uiDrive" in host
      and "__momentUI" in host
      and "beginSession" in host
      and "endSession" in host,
  # 引擎：安全面免疫（标记+alert 全拒）、
  # 停止即时断、落空记 Diag src=plugin
  "engine_safety": "moment.safety." in eng
      and "UIAlertController" in eng
      and "ui_drive_safety_surface" in eng
      and "ui_drive_stopped" in eng
      and "stopByUser" in eng
      and "src=plugin:" in eng
      and '"moment.safety.pairing-scopes"' in setg
      and '"moment.safety.pairing-confirm"' in setg
      and '"moment.safety.revoke"' in setg
      and '"moment.safety.uidrive-banner"' in eng,
  # 横幅根挂载 + 安装确认明示声明
  "banner_install": "BridgeUIDriveBanner()" in app
      and '"bridge.uidrive_banner"' in eng
      and '"bridge.uidrive_stop"' in eng,
}
psetg = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift") + strip("MomentBridgePluginDetail.swift") + strip("MomentBridgePluginDetailScope.swift")  # SZ216 拆分合读
# 改判（2026-12-26 插件详情 UI）：安装确认弹窗
# 文本串退役，uiDrive 声明改详情权限分组明示。
checks["install_declared"] = \
    '"bridge.plugin_uidrive_tap"' in psetg \
    and "data.uiDrive.isEmpty" in psetg \
    and "groupedTools" in psetg
import json
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    pack = json.load(open(
        f"../../web/lang/{code}.json"))
    if any(f"bridge.{k}" not in pack for k in (
            "cap_uidrive", "pair_cap_uidrive_note",
            "uidrive_banner", "uidrive_stop",
            "plugin_uidrive_tap")):
        checks[f"uidrive_keys_{code}"] = False
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord310" ] && ok "CC310 uiDrive 四门在位" \
  || bad "CC310 缺项：$ord310"

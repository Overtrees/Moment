# verify_ios 分段 39：组 [304]（MCP 升级阶段四
# 脚本宿主锁）。负对照：声明交集钳制失效、签名篡
# 改可装/可跑、脚本死循环无超时、未声明工具
# 可调、localCall 豁免扩散到远程路即红。
echo "[304] 脚本宿主/JSC沙箱/验签/声明交集/超时配额/插件管理面（负对照：声明越界调用、签名篡改、死循环、未声明工具即红）"
ord304=$(python3 - <<'PYEOF'
import json, re
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
plugin = strip("MomentBridgePlugin.swift")
host = strip("MomentBridgePluginHost.swift")
pset = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift")
bset = strip("MomentBridgeSettings.swift") + strip("MomentBridgeExtUX.swift")
disp = strip("MomentBridgeTools.swift")
coord = strip("MomentBridge.swift")
sign = open("../../../../bridge/plugins/"
            "sign-plugin.mjs").read()
example = open("../../../../bridge/plugins/examples/"
               "batch-tag.mplugin").read()
build = ""
import glob
for f in sorted(glob.glob("build-app2.d/*.sh")):
    build += open(f).read()
# 示例 manifest 解析（与宿主同口径）
hdr = example.split("*/", 1)[0]
man = json.loads(hdr[hdr.index("{"):hdr.rindex("}")+1])
checks = {
  # JSC 沙箱：只注入 moment 三函数，无 DOM/FS/
  # 网络注入面（URLSession/FileManager 不入宿主）
  "jsc_sandbox": "import JavaScriptCore" in host
      and "JSContext()" in host
      and "Object.freeze" in host
      and "URLSession" not in host
      and "FileManager" not in host
      and "-framework JavaScriptCore" in build,
  # 同路分发：宿主经 BridgeDispatcher + 声明集
  # + localCall，远程路恒不传 localCall
  "same_dispatch": "BridgeDispatcher.shared.dispatch("
        in host
      and "declaredTools: effective" in host
      and "localCall: true" in host
      and "localCall" not in coord
      and "if !localCall" in disp
      and '"e2e_required"' in disp,
  # 声明校验：preview 走声明校验（未知/测试专用拒，
  # write/ops 声明按配对授权交集钳制，13:23 裁定）
  "declaration_gate":
      "BridgeToolDeclaration.validate(" in plugin
      and "scopes: scopes" in plugin,
  # 未声明工具拒绝：宿主声明门 + 分发器声明门
  # 双层（运行时有效集=声明∩配对可调集）
  "undeclared_rejected":
      "manifest.tools.contains(tool)" in host
      and "not in declared" in host
      and "intersection(callable)" in host
      and "callableTools(scopes:" in host,
  # 签名篡改拒绝：Ed25519 验签单点，安装与
  # 运行双复验，未签名须开发者模式+标记双条件
  "signature_gate":
      "Curve25519.Signing" in plugin
      and "isValidSignature" in plugin
      and '"plugin_signature_invalid"' in plugin
      and '"plugin_signature_required"' in plugin
      and plugin.count("verifySignature(") >= 3
      and "verifySignature(pkg)" in host
      and "developerMode" in host,
  # 死循环超时：watchdog + deadline 门 +
  # plugin_timeout + 单并发闸 + 调用配额
  "timeout_quota":
      "timeoutSeconds" in host
      and "plugin_timeout" in host
      and "Date() < currentDeadline" in host  # [308] confirm顺延改判
      and "maxCallsPerRun" in host
      and "plugin_quota_exceeded" in host
      and "DispatchSemaphore(value: 1)" in host
      and "exceptionHandler" in host,
  # 桥总开关/启用态前置门 + Diag src 面
  "run_gates_diag":
      "plugin_bridge_disabled" in host
      and "plugin_disabled" in host
      and "src=plugin:" in host
      and "src=plugin:" in plugin,
  # 管理面：列表/启停/权限/导入两段/运行，
  # 桥页占位退役改挂管理面
  "management_ui":
      "BridgePluginSectionView(" in bset  # 272批A：容器宽传参
      and "DocumentPicker(" in pset
      and "confirmationDialog" in strip(
          "MomentBridgeExtUX.swift")
      and "plugin_permissions" in strip(
          "MomentBridgeExtUX.swift")
      and "setEnabled" in pset
      and "uninstall" in pset,
  # 构建名单：三新文件 primary 遍 + 链接 .o
  "build_roster": all(
      ('-primary-file "$HERE/%s"' % n) in build
      for n in ("MomentBridgePlugin.swift",
                "MomentBridgePluginHost.swift",
                "MomentBridgePluginSettings.swift"))
      and "bridge_plugin.o" in build
      and "bridge_pluginhost.o" in build
      and "bridge_pluginsettings.o" in build,
  # 示例插件：已签名、声明工具在清单内、签名
  # 载荷口径与作者工具同式
  "example_signed":
      len(man.get("publicKey", "")) > 0
      and len(man.get("signature", "")) > 0
      and set(man["tools"]) == {
          "notes_list", "editor_insert_block"}
      and "moment-plugin-v1" in plugin
      and "moment-plugin-v1" in sign
      and "moment.call" in example,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord304" ] && ok "CC304 阶段四脚本宿主/验签/声明/超时在位" \
  || bad "CC304 缺项：$ord304"

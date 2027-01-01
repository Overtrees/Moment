# verify_ios 分段 99：组 [500]（本地通知
# 分发单点+插件通知能力）。行为：既有两触发
# 点（持续处理收尾/快捷指令结果）同认
# MomentNotify.post 三门（总开关/分类/前台，
# 前台不发与岛面停留不重复）；点按深链入
# SystemNoteBridge 漏斗；插件 moment.notify
# 认声明 notify∩配对 notify scope 独立勾选，
# 无声明/无勾选回码不静默；备份提醒排程与
# 天气异常去重认单点。负对照：任一门脱钩/
# 旧直发回潮/深链丢弃即红。
echo "[500] 本地通知分发单点（负对照：前台发/直发回潮/无授权发即红）"
ord500=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
notify = code("MomentLiveOpsNotify.swift")
cont = code("MomentContinuedProcessing.swift")
ios27 = code("MomentIOS27.swift")
host = code("MomentBridgePluginHost.swift")
ops = code("MomentBridgePluginHostOps.swift")
manifest = code("MomentBridgePlugin.swift")
pairing = code("MomentBridgePairing.swift")
advanced = code("MomentBridgeAdvanced.swift")

def gate_ok(n):
    return ("static func gate(" in n
        and 'return "master"' in n
        and 'return "category"' in n
        and 'return "foreground"' in n
        and 'return "posted"' in n
        and "applicationState == .active" in n
        and "case task, plugin, backup, weather" in n)

def converge_ok(c, i):
    # 既有两触发点只认分发单点，无直发残留
    return ("MomentNotify.post(" in c
        and "MomentNotify.post(" in i
        and "UNNotificationRequest(" not in c
        and "UNNotificationRequest(" not in i)

def deeplink_ok(n, i):
    return ('"deeplink": deepLink' in n
        and "didReceive response" in n
        and "willPresent notification" in n
        and ".backgroundTasks" in n
        and ".backupSettings" in n
        and "case backupSettings" in i
        and "nav.openBackup()" in i)

def plugin_ok(h, o, m, p):
    return ("__momentNotify" in h
        and "notify: function (payload)" in h
        and "manifest.notify" in o
        and 'scopes.contains("notify")' in o
        and "notify_not_declared" in o
        and "notify_not_granted" in o
        and '\\nntf:1' in m
        and 'selected.contains("notify")' in p)

def sched_ok(n, a):
    return ("refreshBackupReminder" in n
        and "weatherAlert" in n
        and "notifyWeatherStamp" in n
        and "MomentNotify.Kind.allCases" in a
        and "notificationAuthStatus" in a)

checks = {
  "gate": gate_ok(notify),
  "converge": converge_ok(cont, ios27),
  "deeplink": deeplink_ok(notify, ios27),
  "plugin": plugin_ok(host, ops, manifest, pairing),
  "sched": sched_ok(notify, advanced),
}
mutants = [
  gate_ok(notify.replace(
      'return "foreground"', 'return "posted"', 1)),
  converge_ok(cont + "UNNotificationRequest(", ios27),
  deeplink_ok(notify.replace(
      '"deeplink": deepLink', '"x": deepLink', 1),
      ios27),
  plugin_ok(host, ops.replace(
      'scopes.contains("notify")', "true", 1),
      manifest, pairing),
  sched_ok(notify.replace(
      "refreshBackupReminder", "gone", 1),
      advanced),
]
neg_ok = not any(mutants)
bad = [k for k, v in checks.items() if not v]
print(",".join(bad) if bad or not neg_ok
      else "")
PYEOF
)
[ -z "$ord500" ] && ok "CC500 通知分发三门+深链+插件声明scope在位" \
  || bad "CC500 缺项：$ord500"

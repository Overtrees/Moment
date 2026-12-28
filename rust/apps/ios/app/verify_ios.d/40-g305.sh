# verify_ios 分段 40：组 [305]（MCP 升级阶段五
# 事件订阅/export_note/Git 索引锁）。负对照：
# 明文订阅可达、事件明文经 relay、队列无上限
# 静默丢、吊销不清订阅、export 截断冒充完整、
# 索引下载不验哈希/签名、http 索引可拉即红。
echo "[305] 事件订阅封帧/背压/重连/export_note生产化/Git索引校验（负对照：明文订阅、事件明文、静默丢弃、哈希不验即红）"
ord305=$(python3 - <<'PYEOF'
import glob, json
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
events = strip("MomentBridgeEvents.swift")
index = strip("MomentBridgePluginIndex.swift")
pset = strip("MomentBridgePluginSettings.swift") + strip("MomentBridgeExtUX.swift")
proto = strip("MomentBridgeProtocol.swift")
crypto = strip("MomentBridgeCrypto.swift")
disp = strip("MomentBridgeToolSets.swift") + strip("MomentBridgeTools.swift")  # SZ216 拆分合读
coord = strip("MomentBridge.swift")
pairing = strip("MomentBridgePairing.swift")
read = strip("MomentBridgeReadTools.swift")
worker = open("../../../../bridge/relay/"
              "worker.js").read()
build = ""
for f in sorted(glob.glob("build-app2.d/*.sh")):
    build += open(f).read()
langs = {}
for code in ("zh-CN", "zh-TW", "en-US",
             "ja-JP", "ko-KR"):
    langs[code] = json.load(open(
        "../../web/lang/%s.json" % code))
checks = {
  # 清单四新工具 + 中继描述符同批（56 件）
  "manifest_56": all(
      ('"%s"' % n) in proto
      and ('name: "%s"' % n) in worker
      for n in ("export_note", "events_subscribe",
                "events_unsubscribe",
                "events_poll")),
  # 明文订阅拒绝：subscribe/unsubscribe 入
  # 强制加密帧集，分发器 e2e_required 门在位
  "subscribe_e2e_required":
      '"events_subscribe"' in crypto
      and '"events_unsubscribe"' in crypto
      and "requiredTools" in crypto
      and '"e2e_required"' in disp,
  # scope 门：事件/export 不入 write/ops 集
  # （read 层），安全模式受限集不收
  "read_scope_safe_limited": all(
      n not in disp.split("safeLimitedTools")[1]
          .split("]")[0]
      for n in ("export_note", "events_subscribe",
                "events_unsubscribe",
                "events_poll"))
      # [342] 改判：中继四件集单源迁
      # BridgeToolDeclaration.relayExecutedTools
      and "relayExecutedTools" in disp
      and "relay-executed" in disp,
  # 事件封帧：客户端公钥 ECDH + 事件 info/
  # AAD 绑订阅与配对，relay 只见密文
  "event_sealed":
      "moment-bridge-event-v1" in events
      and "moment-event-v1|" in events
      and "sharedSecretFromKeyAgreement" in events
      and '"moment.control": "event"' in events
      and "clientPubKeyB64" in events,
  # 背压：设备队列+中继环双上限、丢弃计数、
  # droppedBefore 告知客户端重同步
  "backpressure":
      "queueCap = 200" in events
      and "droppedLocal" in events
      and "droppedBefore" in events
      and "events:" in worker
      and "dropped" in worker,
  # 断线重连：订阅/seq 落盘、welcome flush、
  # 幂等重订阅、吊销双路清订阅
  "reconnect_revoke":
      "bridgeEventSubs" in events
      and "func flush()" in events
      and "BridgeEventHub.shared.flush()" in coord
      and "BridgeEventHub.shared.attach(" in coord
      # [342] 改判：吊销清订阅收口单点
      # revokeLocalCleanup（pairing 定义、
      # coord 中继路径同调）
      and "revokeLocalCleanup()" in coord
      and "clearAll()" in pairing
      and "event_purge" in events
      and "event_purge" in worker,
  # 事件源：memos 差分去抖 + 在席钩子，
  # 桥关/未配对不产
  "event_sources":
      "library.$memos" in events
      and "addSeatWaiter" in events
      and "coordinator.enabled" in events
      and "coordinator.isPaired" in events
      and "notes.changed" in events
      and "editor.state" in events,
  # export_note 生产化：生产导出同链、落盘态、
  # 512KiB 上限拒不截断、格式校验
  # [343] 改判：上限单源迁 BridgeProto
  # .maxExportBytes，分块续读同面。
  "export_note":
      "ExportContextBuilder.build(" in read
      and "ExportMarkdown.document" in read
      and "ExportHtml.document" in read
      and "persistedView" in read
      and "export_too_large" in read
      and "BridgeProto.maxExportBytes" in read
      and '"export_note"' in disp,
  # Git 索引：https-only、sha256 对账、manifest
  # 与索引一致、复用 preview 验签声明、semver
  # 更新判定、管理面确认页不自动安装
  "git_index":
      "raw.githubusercontent.com" in index
      and 'hasPrefix("https://")' in index
      and "plugin_sha_mismatch" in index
      and "plugin_index_mismatch" in index
      and "preview(" in index
      and "compareVersion" in index
      and "compareVersion" in pset
      and "downloadFromIndex" in pset
      and "ui.pending = pkg" in pset,
  # 构建名单：两新文件 primary + 链接 .o
  "build_roster": all(
      ('-primary-file "$HERE/%s"' % n) in build
      for n in ("MomentBridgeEvents.swift",
                "MomentBridgePluginIndex.swift"))
      and "bridge_events.o" in build
      and "bridge_pluginindex.o" in build,
  # 超时横幅（[342] 一期③改判：超时即持久
  # 停用、横幅保留至知悉、去直达停用钮，
  # 手动再启用走扩展页开关）
  "timeout_banner":
      "timeoutNotice" in strip(
          "MomentBridgePluginHost.swift")
      and "timeout_auto_disabled" in strip(
          "MomentBridgePluginHost.swift")
      and "plugin_timeout_title" in pset
      and "plugin_timeout_guide" in pset
      and "plugin_timeout_dismiss" in pset
      and "clearTimeoutNotice" in pset,
  # 五语索引+超时键齐全
  # 2026-12-28 改判：锤子菜单纯标签，计数键
  # plugin_tab_*_count 退役，plugin_index_title 同退。
  "lang_keys": all(
      "bridge.plugin_tab_store" in d
      and "bridge.plugin_tab_store_count" not in d
      and "bridge.plugin_index_title" not in d
      and "bridge.plugin_index_refresh" in d
      and "bridge.plugin_index_update" in d
      and "bridge.plugin_timeout_title" in d
      and "bridge.plugin_timeout_guide" in d
      and "bridge.plugin_timeout_dismiss" in d
      and "bridge.plugin_key_changed" in d
      for d in langs.values()),
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord305" ] && ok "CC305 阶段五事件/export/索引在位" \
  || bad "CC305 缺项：$ord305"

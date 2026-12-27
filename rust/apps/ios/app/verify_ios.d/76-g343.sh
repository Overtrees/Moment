# verify_ios 分段 76：组 [343]（原契约路 [342]
# 与 iOS 路撞号顺延，宿主 API 一期契约 iOS 面，2026-12-27 用户批准：读面字节
# 守卫+续读游标、export 分块、帧超限回码、
# capabilities 同形、脚本返回值超限回码、
# 幂等 source 认插件 id、batch 子声明）。
# 负对照：静默丢帧/截断报成功回潮、游标或
# 分块面缺失、capabilities 缺键、source 认
# 插件名、batch 子声明门缺失，任一即红。
# 行为面由 bridge/contract/conformance.mjs
# 与 dual-script.mjs 向量锁（Web 实跑），
# 本组锁 iOS 源码面不漂移。
echo "[343] 宿主 API 一期 iOS 面（负对照：静默丢帧/截断报成功/缺键/认名即红）"
ord343=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
proto = code("MomentBridgeProtocol.swift")
read = code("MomentBridgeReadTools.swift")
coord = code("MomentBridge.swift") \
    + code("MomentBridgeEvents.swift")
host = code("MomentBridgePluginHost.swift") \
    + code("MomentBridgePluginIndex.swift")
batch = code("MomentBridgeBatch.swift")
disp = code("MomentBridgeTools.swift")
checks = {
  "budget": all(k in proto for k in (
      "maxPayloadBytes = 261120",
      "maxExportBytes = 512 << 10",
      "maxFrameBytes = 1 << 20")),
  "read_guards": all(k in read for k in (
      "trimSummaryPage", "fitSummary",
      '"nextCursor"', '"nextBlockCursor"',
      '"nextBlockTextOffset"', '"totalBlocks"',
      '"textTruncated": true')),
  "export_chunk": all(k in read for k in (
      '"maxBytes"', '"nextOffset"',
      '"returnedBytes"', "utf8Slice(",
      "export_too_large")),
  "frame_code": all(k in coord for k in (
      "sendFrameError", '"frame_too_large"',
      "frame_too_large inbound",
      '"outbound bytes="')),
  "caps_shape": all(('"' + k + '":') in host
      for k in ("apiVersion", "platform", "tools",
          "implementedTools", "timeoutSeconds",
          "maxCalls", "uiDrive", "limits",
          "features", "events", "queue", "data")),
  "result_cap": "plugin_result_too_large" in host
      and "detail.prefix(1024)" not in host,
  "source_id": "self.package.id" in host
      and '"plugin:" + pluginName' not in host,
  "batch_subdecl": "declaredTools" in batch
      and "not declared" in batch
      and "declaredTools: declaredTools" in disp,
}
bad = [k for k, v in checks.items() if not v]
print("CC343 FAIL " + ",".join(bad) if bad
      else "CC343 OK")
PYEOF
)
if [ "$ord343" = "CC343 OK" ]; then
  ok "CC343 宿主 API 一期 iOS 面（字节守卫续读/export分块/帧回码/capabilities同形/返回值回码/source认id/batch子声明）"
else
  bad "CC343 宿主 API 一期 iOS 面漂移：$ord343"
fi

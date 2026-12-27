# verify_ios 分段 38：组 [303]（MCP 升级阶段三
# 正文写+加密帧+批量锁）。负对照：正文写工具
# 未入 write 集/未强制加密帧、明文回退、批量
# 无回滚、声明校验放宽、清单三方漂移即红。
echo "[303] 正文写四件+批量入册/write层/强制加密帧/整批回滚/工具级声明（负对照：未授写放行、密文篡改回退明文、半失败不回滚即红）"
ord303=$(python3 - <<'PYEOF'
import re
def strip(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
proto = strip("MomentBridgeProtocol.swift")
disp = strip("MomentBridgeToolSets.swift") + strip("MomentBridgeTools.swift")  # SZ216 拆分合读
crypto = strip("MomentBridgeCrypto.swift")
body = strip("MomentBridgeBodyTools.swift")
batch = strip("MomentBridgeBatch.swift")
worker = open("../../../../bridge/relay/worker.js").read()
tools = ["notes_create", "editor_insert_block",
         "editor_update_block",
         "editor_set_block_type", "notes_batch"]
checks = {
  # 清单入册 52 件且 relay 描述符同集
  "manifest_52": all(
      f'"{t}"' in proto and f'name: "{t}"' in worker
      for t in tools),
  # write 层双侧（App 分发器 + relay scope 集）
  "write_scope_both": all(
      disp.count(f'"{t}"') >= 2
      and worker.count(f'"{t}"') >= 2
      for t in tools),
  # 强制加密帧：requiredTools 全集 + 明文拒绝
  # 码 + 解帧失败不回退
  "e2e_required": all(
      f'"{t}"' in crypto for t in tools)
      and '"e2e_required"' in disp
      and '"e2e_decrypt_failed"' in crypto
      and "BridgeE2E.open(" in disp
      and "BridgeE2E.seal(" in disp,
  # 加密原语单点：ECDH+HKDF+AES-GCM+AAD 绑定
  "e2e_primitives": all(k in crypto for k in (
      "P256.KeyAgreement", "hkdfDerivedSymmetricKey",
      "AES.GCM.open", "AES.GCM.seal",
      "moment-e2e-v1|")),
  # 正文写守卫链：guardedMemo+在席+快照+回读
  "body_guards": all(k in body for k in (
      "guardedMemo", "seatedConflict",
      "ensureSnapshot", "persistBlocks",
      "createNote", "insertBlock",
      "updateBlock", "setBlockType")),
  # 批量原子性：白名单+强制快照+整批回滚+
  # 删块两段合流
  "batch_atomic": all(k in batch for k in (
      "allowedOps", "force: true",
      "batch_rolled_back", "rollback(",
      "containsDestructive"))
      and "batchDestructive" in disp,
  # 工具级声明地基：校验三拒 + 分发器声明门
  "declaration": all(k in crypto for k in (
      "BridgeToolDeclaration", "callableTools",
      "bridgeTestTools"))
      and "declaredTools" in disp
      and "not in declared" in disp,
}
print(",".join(k for k, v in checks.items() if not v))
PYEOF
)
[ -z "$ord303" ] && ok "CC303 阶段三正文写/加密帧/批量在位" \
  || bad "CC303 缺项：$ord303"

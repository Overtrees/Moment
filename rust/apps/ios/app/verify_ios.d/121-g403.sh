# verify_ios 分段 121：组 [403] iOS 附件
# 句柄注入+媒体引用插入（线 K，2026-12-28
# 编辑页 census 真缺口 6 根治：附件 5 项
# 可达、选区 length 停报随 G2 合并）。
# 锁行为：注入同形八 op、声明∩配对
# read/write 分层、锁定拒、篇属主引用、
# 在席 memo_busy、预授权默认拒、运行结束
# revoke、commit 落块形、媒体型 fileId
# 必填+在店/锁定独占校验、capabilities
# 认开关∩声明、配额计入 call 共用账。
# 负对照：未声明放行/锁定可读/空源媒体/
# 锁定独占引用放行/预授权放行任一回潮红
# （变异自检在锁内实跑）。
echo "[403] iOS附件注入+媒体引用（负对照：未声明/锁定/空源/预授权放行回潮即红）"
ord403=$(python3 - <<'PYEOF'
def code(p):
    return "\n".join(
        ln for ln in open(p).read().split("\n")
        if not ln.lstrip().startswith("//"))
att = code("MomentBridgePluginAttachments.swift")
host = code("MomentBridgePluginHost.swift")
body = code("MomentBridgeBodyTools.swift")
idx = code("MomentBridgePluginIndex.swift")
toolsets = open("MomentBridgeToolSets.swift").read()
web = open("../../web/plugin-host/"
           "attachment-handles.js").read()
census = open(
    "../../../../docs/"
    "EDITOR-COVERAGE-CENSUS.md").read()

def audit(a, h, b, i):
    bad = []
    # 注入同形八 op（JS 面 + 原生分发）
    for op in ["open", "stat", "readChunk",
               "close", "beginWrite",
               "writeChunk", "commitWrite",
               "abortWrite"]:
        if f'"{op}"' not in a:
            bad.append("op-" + op)
        if op + ": function" not in h:
            bad.append("js-" + op)
    if "__momentAttachments" not in h:
        bad.append("native-block")
    if "injectAttachmentsNative" not in h:
        bad.append("inject-call")
    # 声明∩配对分层授权（注册表 ctx）
    if "declared: package.manifest.attachments" \
            not in a:
        bad.append("declared-gate")
    if '.intersection(["read", "write"])' not in a:
        bad.append("grants-layer")
    if "enabled: true" not in a:
        bad.append("registry-enabled")
    # 锁定拒 + 篇属主引用 + 在席守卫
    if "locked: true" not in a \
            or "memoRefs(item).contains" not in a:
        bad.append("locked-owner")
    if "seatedConflict" not in a \
            or "memo_busy" not in a \
            and "busy.code" not in a:
        bad.append("seated-guard")
    # 预授权默认拒 + 配额共用账 + revoke
    if 'preauthGate(\n            kind: "attachments")' \
            not in a and \
            'kind: "attachments"' not in a:
        bad.append("preauth")
    if "callCount += 1" not in a:
        bad.append("quota")
    if "revokeAttachments()" not in h \
            or "revokeAll" not in a:
        bad.append("revoke")
    # commit 落块形（image/attachment 分判）
    if 'mime.hasPrefix("image/")' not in a \
            or '"type": "attachment"' not in a \
            or "storeAttachment" not in a:
        bad.append("commit-shape")
    # capabilities 认开关∩声明
    if "BridgePluginAttachments.enabled" not in i \
            or "package.manifest.attachments" \
            not in i:
        bad.append("capabilities")
    # 媒体型面：creatable 入册+fileId 必填
    for t in ["image", "gallery", "attachment"]:
        if f'"{t}"' not in b:
            bad.append("media-" + t)
    if "mediaTypes" not in b \
            or "requires fileId" not in b \
            or "requires " not in b:
        bad.append("media-gate")
    if "validateMediaRefs" not in b \
            or "attachment_not_found" not in b \
            or "note_locked" not in b:
        bad.append("media-validate")
    if "lockedRef && !openRef" not in b:
        bad.append("locked-exclusive")
    return bad

checks = {"audit_clean": audit(att, host, body, idx) == []}
# 上限同账：iOS 注册表常量 == Web LIMITS
for v in ["65536", "33554432", "300000"]:
    checks["limit_" + v] = v in toolsets and v in web
checks["census_64"] = "65/71" in census \
    and "92%" in census # 线N改判：G2后现行计数
# 变异负对照：逐项破坏须被 audit 抓红
checks["mutation_undeclared_red"] = audit(
    att.replace(
        "declared: package.manifest.attachments",
        "declared: true"), host, body, idx) != []
checks["mutation_locked_red"] = audit(
    att.replace("locked: true", "locked: false"),
    host, body, idx) != []
checks["mutation_owner_red"] = audit(
    att.replace("memoRefs(item).contains", "true || ("),
    host, body, idx) != []
checks["mutation_preauth_red"] = audit(
    att.replace('kind: "attachments"',
                'kind: "data"'),
    host, body, idx) != []
checks["mutation_media_gate_red"] = audit(
    att, host,
    body.replace("requires fileId", "fileId"),
    idx) != []
checks["mutation_locked_ref_red"] = audit(
    att, host,
    body.replace("lockedRef && !openRef", "false"),
    idx) != []
checks["mutation_capabilities_red"] = audit(
    att, host, body,
    idx.replace("BridgePluginAttachments.enabled",
                "true")) != []
for k, v in checks.items():
    print(k + "=" + ("1" if v else "0"))
PYEOF
)
if printf '%s\n' "$ord403" | grep -qv '=1$'; then
  bad "403 iOS附件注入锁未过：$ord403"
else
  ok "403 iOS附件注入+媒体引用"
fi

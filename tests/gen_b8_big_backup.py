#!/usr/bin/env python3
"""B-8 峰值量测夹具：大附件备份包生成（fix_b5_b8 报告）。

产出一个原生形备份 ZIP：memos.json（8 篇、每篇 doc 内嵌
一个 image 块引用附件）+ manifest.json（附件条目）+
attachments/<id> 原始字节（默认 4 份 × 16 MiB 不可压缩随
机字节，合计 64 MiB）。附件总量即旧代码在导入时额外整
份克隆的量级，探针以 usedJSHeapSize 峰值增量改前/改后
对照。

用法：python3 gen_b8_big_backup.py [out.zip] [份数] [每份MiB]
"""
import io
import json
import os
import sys
import zipfile

out = sys.argv[1] if len(sys.argv) > 1 else "/tmp/b8_big_backup.zip"
n_att = int(sys.argv[2]) if len(sys.argv) > 2 else 4
mib = int(sys.argv[3]) if len(sys.argv) > 3 else 16

memos = []
manifest_atts = {}
for i in range(n_att):
    fid = f"b8att-{i}"
    manifest_atts[fid] = {"name": f"b8-{i}.bin", "size": mib * 1024 * 1024,
                          "mime": "application/octet-stream"}
    memos.append({
        "id": f"b8memo-{i}",
        "title": f"B8 量测篇 {i}",
        "createdAt": "2026-06-01T08:00:00.000Z",
        "updatedAt": "2026-06-01T08:00:00.000Z",
        "doc": [
            {"type": "paragraph", "children": [{"text": f"量测篇 {i} 正文。"}]},
            {"type": "image", "attrs": {"fileId": fid},
             "children": [{"text": ""}]},
        ],
    })
backup = {"version": 2, "memos": memos}
manifest = {"version": 1, "attachments": manifest_atts}

with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("memos.json", json.dumps(backup, ensure_ascii=False))
    z.writestr("manifest.json", json.dumps(manifest, ensure_ascii=False))
    for i in range(n_att):
        z.writestr(f"attachments/b8att-{i}", os.urandom(mib * 1024 * 1024))
print(f"wrote {out}: atts={n_att} x {mib} MiB")

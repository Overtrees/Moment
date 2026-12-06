#!/usr/bin/env python3
"""生成 Web 冒烟仓内构造备份 ZIP（tests/fixtures/web-smoke.zip）。

口径（T-1 精神 / 与 make_allblocks.py 同形）：
- 原生包结构 = memos.json + manifest.json + attachments/<id>
- 内容全为构造样本（标题/正文/小图 JPEG/小 PDF），不含真实笔记或照片
- 不写仓库外 moment-zip-acceptance/，不冒充 real_backup.zip
- 供 smoke-rustweb / list / misc / visual / w3§6 / probe_pages_settings 默认导入

构造篇：
  封面样例 — 图片卡（单张 64×48 JPEG + 构造 PDF），供封面/详情图/删块/图片页
  检索样例 — 纯文本卡（含「鹭江」检索词 + 原生 todo 块），供搜索收窄、斜杠 MD 预览与真型勾选圈几何

用法：python3 tests/make_web_smoke_fixture.py [out.zip]
"""
from __future__ import annotations

import io
import json
import os
import sys
import zipfile

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
DEFAULT_OUT = os.path.join(HERE, "fixtures", "web-smoke.zip")

DUMMY_AVATAR = (
    "data:image/png;base64,"
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=="
)
TS_A = "2026-12-01T10:00:00.000Z"
TS_B = "2026-12-02T11:00:00.000Z"


def jpeg_bytes(w: int, h: int, color: tuple[int, int, int]) -> bytes:
    im = Image.new("RGB", (w, h), color)
    buf = io.BytesIO()
    im.save(buf, "JPEG", quality=90)
    return buf.getvalue()


def build(out: str) -> None:
    img1 = jpeg_bytes(64, 48, (40, 120, 200))

    memo_cover = {
        "id": "web-smoke-cover",
        "title": "封面样例",
        "pinned": False,
        "createdAt": TS_A,
        "updatedAt": TS_A,
        "doc": [
            {
                "id": "wsc-i1",
                "type": "image",
                "attrs": {"fileId": "ws-img-1"},
                "children": [{"text": ""}],
            },
            {
                "id": "wsc-p1",
                "type": "paragraph",
                "children": [{"text": "构造封面篇正文，不含检索独占词。"}],
            },
            {
                "id": "wsc-a1",
                "type": "attachment",
                "fileId": "ws-file-1",
                "status": "done",
                "image": False,
                "children": [{"text": ""}],
            },
        ],
    }
    memo_search = {
        "id": "web-smoke-search",
        "title": "检索样例",
        "pinned": False,
        "createdAt": TS_B,
        "updatedAt": TS_B,
        "doc": [
            {
                "id": "wss-p1",
                "type": "paragraph",
                "children": [{"text": "构造检索词组鹭江，以及实用说明段落。"}],
            },
            {
                "id": "wss-t1",
                "type": "todo",
                "attrs": {"checked": False},
                "children": [{"text": "几何样例待办"}],
            },
            {
                "id": "wss-p2",
                "type": "paragraph",
                "children": [{"text": "第二段供斜杠待办取样。"}],
            },
        ],
    }
    backup = {
        "version": 2,
        "exportedAt": "2026-12-06T12:00:00.000Z",
        "memos": [memo_cover, memo_search],
        "avatars": {"web-smoke-cover": DUMMY_AVATAR},
    }
    manifest = {
        "version": 1,
        "attachments": {
            "ws-img-1": {"name": "cover-sample.jpg", "type": "image/jpeg"},
            "ws-file-1": {"name": "sample.pdf", "type": "application/pdf"},
        },
    }

    os.makedirs(os.path.dirname(out), exist_ok=True)
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("memos.json", json.dumps(backup, ensure_ascii=False, indent=2))
        z.writestr("manifest.json", json.dumps(manifest, ensure_ascii=False, indent=2))
        z.writestr("attachments/ws-img-1", img1)
        z.writestr("attachments/ws-file-1", b"%PDF-1.4 constructed sample\n")

    with zipfile.ZipFile(out) as z:
        names = z.namelist()
    print(f"wrote {out} ({os.path.getsize(out)} B, {len(names)} entries)")
    print("  memos: 封面样例 (image card, 单图+PDF), 检索样例 (text)")
    print("  attachments: ws-img-1 64x48 JPEG, ws-file-1 PDF")
    print(f"  entries: {names}")


if __name__ == "__main__":
    build(sys.argv[1] if len(sys.argv) > 1 else DEFAULT_OUT)

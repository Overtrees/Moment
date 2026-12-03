#!/usr/bin/env python3
"""Deploy a directory to a Cloudflare Pages project via the API.

Replaces `wrangler pages deploy`, which broke when the dynamic
credential's surrogate changed form (colon handle) after a runtime
restart: wrangler puts it in an Authorization header verbatim and
Cloudflare rejects the format. This deployer calls the API through
the surrogate exchange (add_surrogate_to_request), like cf.py does.

Asset protocol (from wrangler's bundle):
  hash = blake3(base64(content) + extension).hexdigest()[:32]
  upload = POST /pages/assets/upload [{key, value: base64, metadata:
           {contentType}, base64: true}] with the project upload JWT.

Usage: deploy_api.py <dir> <project>
"""
import base64
import json
import mimetypes
import os
import sys
import urllib.request
import uuid

sys.path.insert(0, "/opt/muse/skills/custom-connector-setup/bin")
from dynamic_credentials import add_surrogate_to_request, read_json_response

import blake3

ACCOUNT = "3beaa4fb210f88e81fe5dfeef19255fc"
BASE = "https://api.cloudflare.com/client/v4"
CONNECTION = "custom.cloudflare"


def api(method, path, body=None, surrogate=True, headers=None, raw=None, ctype=None):
    data = raw if raw is not None else (json.dumps(body).encode() if body is not None else None)
    req = urllib.request.Request(BASE + path, data=data, method=method)
    if raw is not None and ctype:
        req.add_header("Content-Type", ctype)
    elif body is not None:
        req.add_header("Content-Type", "application/json")
    for k, v in (headers or {}).items():
        req.add_header(k, v)
    if surrogate:
        add_surrogate_to_request(req, CONNECTION, allowed_hosts=["api.cloudflare.com"])
    with urllib.request.urlopen(req, timeout=300) as resp:
        return read_json_response(resp)


def file_hash(content: bytes, ext: str) -> str:
    return blake3.blake3((base64.b64encode(content).decode() + ext).encode()).hexdigest()[:32]


def main() -> int:
    directory, project = sys.argv[1], sys.argv[2]
    files = []  # (manifest_path, abspath, content, hash, content_type)
    for root, _dirs, names in os.walk(directory):
        for name in names:
            abspath = os.path.join(root, name)
            rel = os.path.relpath(abspath, directory).replace(os.sep, "/")
            with open(abspath, "rb") as f:
                content = f.read()
            ext = os.path.splitext(name)[1].lstrip(".")
            ctype = mimetypes.guess_type(name)[0] or "application/octet-stream"
            files.append(("/" + rel, abspath, content, file_hash(content, ext), ctype))
    print(f"{len(files)} files, {sum(len(f[2]) for f in files)} bytes")

    jwt = api("GET", f"/accounts/{ACCOUNT}/pages/projects/{project}/upload-token")["result"]["jwt"]
    auth = {"Authorization": f"Bearer {jwt}"}

    hashes = [f[3] for f in files]
    missing = set(api("POST", "/pages/assets/check-missing", {"hashes": hashes},
                      surrogate=False, headers=auth)["result"] or [])
    todo = [f for f in files if f[3] in missing]
    print(f"{len(todo)} to upload, {len(files) - len(todo)} already present")
    # upload in buckets of <= 200 files / ~60MB
    bucket, size = [], 0
    buckets = []
    for f in todo:
        if bucket and (len(bucket) >= 200 or size + len(f[2]) > 60_000_000):
            buckets.append(bucket)
            bucket, size = [], 0
        bucket.append(f)
        size += len(f[2])
    if bucket:
        buckets.append(bucket)
    for b in buckets:
        payload = [
            {
                "key": f[3],
                "value": base64.b64encode(f[2]).decode(),
                "metadata": {"contentType": f[4]},
                "base64": True,
            }
            for f in b
        ]
        r = api("POST", "/pages/assets/upload", payload, surrogate=False, headers=auth)
        if not r.get("success"):
            print("upload failed:", r.get("errors"))
            return 1
    if todo:
        r = api("POST", "/pages/assets/upsert-hashes", {"hashes": hashes},
                surrogate=False, headers=auth)
        if not r.get("success"):
            print("upsert failed:", r.get("errors"))
            return 1

    manifest = {f[0]: f[3] for f in files}
    boundary = "----mynote" + uuid.uuid4().hex
    parts = []
    fields = {
        "manifest": json.dumps(manifest),
        "branch": "main",
        "commit_dirty": "true",
    }
    for k, v in fields.items():
        parts.append(
            f"--{boundary}\r\nContent-Disposition: form-data; name=\"{k}\"\r\n\r\n{v}\r\n".encode()
        )
    # _headers / _redirects 必须作为独立表单字段随部署提交（wrangler
    # 同款协议）：只进 asset manifest 会被当普通文件发布，Pages 不解析，
    # COOP/COEP 与缓存规则全部失效（2026-11-21 生产实测踩中）。
    for special in ("_headers", "_redirects"):
        spath = os.path.join(directory, special)
        if os.path.exists(spath):
            with open(spath, "rb") as f:
                content = f.read()
            parts.append(
                f"--{boundary}\r\nContent-Disposition: form-data; name=\"{special}\"; filename=\"{special}\"\r\nContent-Type: application/octet-stream\r\n\r\n".encode()
                + content
                + b"\r\n"
            )
    parts.append(f"--{boundary}--\r\n".encode())
    body = b"".join(parts)
    r = api(
        "POST",
        f"/accounts/{ACCOUNT}/pages/projects/{project}/deployments",
        surrogate=True,
        raw=body,
        ctype=f"multipart/form-data; boundary={boundary}",
    )
    if not r.get("success"):
        print("deployment failed:", r.get("errors"))
        return 1
    result = r["result"]
    print("DEPLOYED", result.get("url"), "env:", result.get("environment"))
    return 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""部署 staging 预压缩（fix_web_precompressed_br11）。

判别实证（2026-12-23，canopies-brtest.pages.dev）：
Cloudflare Pages 认 _headers 的 Content-Encoding: br
——资产以 br11 字节存于 .wasm 名下，边缘按
Accept-Encoding 协商：br 客户端 wire = 预压缩字节
逐字（主 wasm 1,248,007 B）、gzip 客户端边缘转码
gzip、identity 客户端回原始字节，无双压。Safari
br 自 iOS 11/macOS 10.13（HTTPS），更旧自动落
gzip 变体。SW Cache API 存解码后字节、命中
compileStreaming 正常（Chromium 实测；生产现行
边缘即时 br 本就同形态经 SW 缓存、真机二启在案）。

形态：dist/归档保持原始字节（探针、verify §8、
指纹与戳口径零改动），仅部署 staging 副本把双
*_bg.wasm、编辑器资产、index.html、胶水 JS 与
snippets 换 br11 字节并在 _headers 声明
Content-Encoding: br（fix_web_index_slim 扩围：
index/胶水/snippets 此前走边缘即时压缩、质量差
同 wasm 面）。天气双 key 注入同 staging 一步完成
（值只从仓外文件读、不打印不入仓），注入先于
index 预压缩。sw.js 不预压缩（更新字节比对面）。

Usage:
  precompress_staging.py <dist> <staging> [--weather-keys FILE]
  precompress_staging.py --selftest
"""
import argparse
import hashlib
import json
import shutil
import sys
import tempfile
from pathlib import Path

PLACEHOLDER = "<!-- MN-APP-CONFIG:INJECT -->"


def _brotli():
    try:
        import brotli
    except ImportError:
        print("缺 python brotli 模块：预压缩停步（不静默回落即时压缩）",
              file=sys.stderr)
        raise SystemExit(2)
    return brotli


def precompress(src: Path, dst: Path, weather_keys: Path | None) -> list[str]:
    brotli = _brotli()
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)
    report = []
    headers_path = dst / "_headers"
    headers = headers_path.read_text(encoding="utf-8") \
        if headers_path.exists() else ""
    if weather_keys is not None:
        keys = json.loads(weather_keys.read_text(encoding="utf-8"))
        idx = dst / "index.html"
        html = idx.read_text(encoding="utf-8")
        if PLACEHOLDER not in html:
            print("index 缺 MN-APP-CONFIG 占位符：停步", file=sys.stderr)
            raise SystemExit(2)
        config = {
            "QWEATHER_API_KEY": keys.get("qweather", ""),
            "CAIYUN_API_KEY": keys.get("caiyun", ""),
        }
        if not all(config.values()):
            print("天气 key 缺失：停步（不部署无 key 版）", file=sys.stderr)
            raise SystemExit(2)
        # 键名无引号形态：verify_live 核值正则认此形。
        body = ",".join(f'{k}:{json.dumps(v)}' for k, v in config.items())
        html = html.replace(
            PLACEHOLDER,
            "<script>window.__APP_CONFIG__={" + body + "};</script>", 1)
        idx.write_text(html, encoding="utf-8")
        report.append("weather config injected (values not printed)")
    wasms = sorted(dst.rglob("*_bg.wasm"))
    if not wasms:
        print("staging 内无 *_bg.wasm：停步", file=sys.stderr)
        raise SystemExit(2)
    # 编辑器资产（B 件分片）同走 br11：指纹 JS 资产
    # 边缘即时 br 质量差同 wasm 面，预压缩省 wire。
    assets = sorted(dst.glob("editor-asset.*.js"))
    # index/胶水/snippets 同走 br11（fix_web_index_slim）。
    shell = [dst / "index.html"] + sorted(dst.glob("moment-web.*.js")) \
        + sorted(dst.rglob("snippets/**/*.js"))
    for wasm in wasms + assets + shell:
        raw = wasm.read_bytes()
        is_wasm = wasm.name.endswith("_bg.wasm")
        if is_wasm and raw[:4] != b"\x00asm":
            print(f"{wasm} 非原始 wasm（已压缩？）：停步", file=sys.stderr)
            raise SystemExit(2)
        if wasm.name.startswith("editor-asset.") and \
                not raw.startswith(b"window.__mnEditorAssetGen="):
            print(f"{wasm} 非原始编辑器资产（已压缩？）：停步", file=sys.stderr)
            raise SystemExit(2)
        if wasm.name == "index.html" and \
                not raw.startswith(b"<!DOCTYPE html>"):
            print(f"{wasm} 非原始 index（已压缩？）：停步", file=sys.stderr)
            raise SystemExit(2)
        if wasm.suffix == ".js" and not wasm.name.startswith("editor-asset."):
            try:
                raw.decode("utf-8")
            except UnicodeDecodeError:
                print(f"{wasm} 非原始 JS（已压缩？）：停步", file=sys.stderr)
                raise SystemExit(2)
        comp = brotli.compress(raw, quality=11)
        # 一比一门：解压逐字节全等才落盘（压缩项门禁同口径）。
        if hashlib.sha256(brotli.decompress(comp)).digest() != \
                hashlib.sha256(raw).digest():
            print(f"{wasm} br11 解压与原始不全等：停步", file=sys.stderr)
            raise SystemExit(2)
        wasm.write_bytes(comp)
        rel = "/" + wasm.relative_to(dst).as_posix()
        # _headers 规则键：snippets 用通配块、index 双键
        # （/ 与 /index.html 同字节面，缺一根路径不协商）。
        rule_keys = [rel]
        if rel.startswith("/snippets/"):
            rule_keys = ["/snippets/*"]
        elif rel == "/index.html":
            rule_keys = ["/", "/index.html"]
        report.append(f"{rel} raw={len(raw)} br11={len(comp)}")
        # _headers：已有该路径规则块则块内补行，否则新块。
        # 存储 wasm 名无指纹，只声明编码不加 immutable
        # （同名换版时 HTTP 长缓存会毒化旧字节）。
        for rule_key in rule_keys:
            lines = headers.splitlines()
            out, in_block, done = [], False, False
            for ln in lines:
                if ln.strip() == rule_key:
                    in_block = True
                    out.append(ln)
                    continue
                if in_block and ln and not ln[0].isspace():
                    if not done:
                        out.append("  Content-Encoding: br")
                        done = True
                    in_block = False
                if in_block and "Content-Encoding" in ln:
                    done = True
                out.append(ln)
            if in_block and not done:
                out.append("  Content-Encoding: br")
                done = True
            headers = "\n".join(out) + ("\n" if out else "")
            if not done:
                headers += f"{rule_key}\n  Content-Encoding: br\n"
    headers_path.write_text(headers, encoding="utf-8")
    return report


def selftest() -> int:
    brotli = _brotli()
    with tempfile.TemporaryDirectory() as td:
        src, dst = Path(td) / "dist", Path(td) / "staging"
        (src / "storage-worker/pkg").mkdir(parents=True)
        main = b"\x00asm" + bytes(range(256)) * 64
        store = b"\x00asm" + b"\x01" * 4096
        (src / "moment-web-0123456789_bg.wasm").write_bytes(main)
        (src / "storage-worker/pkg/moment_storage_worker_bg.wasm") \
            .write_bytes(store)
        asset = b"window.__mnEditorAssetGen='0123456789';" + b"x" * 8192
        (src / "editor-asset.0123456789.js").write_bytes(asset)
        (src / "index.html").write_text(
            f"<!DOCTYPE html><html>{PLACEHOLDER}</html>",
            encoding="utf-8")
        glue = b"import init from './x.js';\n" + b"y" * 4096
        (src / "moment-web.0123456789.js").write_bytes(glue)
        (src / "snippets/pkg").mkdir(parents=True)
        snippet = b"export const a = 1;\n" + b"z" * 2048
        (src / "snippets/pkg/inline0.js").write_bytes(snippet)
        (src / "_headers").write_text(
            "/moment-web-0123456789_bg.wasm\n"
            "  Cache-Control: public, max-age=31536000, immutable\n",
            encoding="utf-8")
        keys = Path(td) / "keys.json"
        keys.write_text(json.dumps(
            {"qweather": "q-test", "caiyun": "c-test"}), encoding="utf-8")
        precompress(src, dst, keys)
        # 解压全等 + 头声明 + 存储块无 immutable + key 注入
        assert brotli.decompress(
            (dst / "moment-web-0123456789_bg.wasm").read_bytes()) == main
        assert brotli.decompress(
            (dst / "storage-worker/pkg/moment_storage_worker_bg.wasm")
            .read_bytes()) == store
        assert brotli.decompress(
            (dst / "editor-asset.0123456789.js").read_bytes()) == asset
        h = (dst / "_headers").read_text(encoding="utf-8")
        assert h.count("Content-Encoding: br") == 7, h
        store_block = h.split("/storage-worker/")[1]
        assert "immutable" not in store_block, h
        # index/胶水/snippets 预压缩扩围：解压全等（index
        # 含注入 config）+ 双键/通配头声明。
        assert b"__APP_CONFIG__" in brotli.decompress(
            (dst / "index.html").read_bytes())
        assert brotli.decompress(
            (dst / "moment-web.0123456789.js").read_bytes()) == glue
        assert brotli.decompress(
            (dst / "snippets/pkg/inline0.js").read_bytes()) == snippet
        assert "\n/\n  Content-Encoding: br" in "\n" + h
        assert "/snippets/*" in h
        # 负对照：已压缩字节再入必须停步（防双压）
        try:
            precompress(dst, Path(td) / "again", None)
            print("selftest FAIL: 双压未拦")
            return 1
        except SystemExit:
            pass
    print("precompress selftest PASS")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="部署 staging br11 预压缩")
    ap.add_argument("src", nargs="?")
    ap.add_argument("dst", nargs="?")
    ap.add_argument("--weather-keys")
    ap.add_argument("--selftest", action="store_true")
    args = ap.parse_args()
    if args.selftest:
        return selftest()
    if not args.src or not args.dst:
        ap.error("src dst 必填（或 --selftest）")
    for line in precompress(
            Path(args.src), Path(args.dst),
            Path(args.weather_keys).expanduser()
            if args.weather_keys else None):
        print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())

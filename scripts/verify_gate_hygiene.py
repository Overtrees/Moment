#!/usr/bin/env python3
"""门禁卫生门（行为锁 W-a，2026-12-07）。

两件此前缺位/过宽的事收口单点：
1. 密钥通用扫描：git 已跟踪文件扫已知密钥前缀形态
   （GitHub/OpenAI/AWS/私钥块/通用赋值高熵串），命中
   即红；只报文件:行与形态名，永不打印命中值。
   天气 key 注入走 staging、不入仓（既有口径），本门
   守「新密钥不得入仓」。
2. 退役残留段内扫：退役符号登记表（符号→作用域目录），
   只在登记作用域内按词边界扫，禁全域裸词 sweep
   （MG167 全域误伤教训）。新增退役符号登记一行；
   复审期满一个大版本且有行为覆盖后可删行。
"""
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SECRET_PATTERNS = [
    ("github-token", re.compile(r"gh[pousr]_[A-Za-z0-9]{30,}")),
    ("github-pat", re.compile(r"github_pat_[A-Za-z0-9_]{30,}")),
    ("openai-key", re.compile(r"sk-(?:proj-)?[A-Za-z0-9_-]{32,}")),
    ("aws-access-key", re.compile(r"AKIA[0-9A-Z]{16}")),
    ("private-key-block",
     re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----")),
    ("slack-token", re.compile(r"xox[baprs]-[A-Za-z0-9-]{20,}")),
    ("generic-assignment", re.compile(
        r"(?i)(?:api[_-]?key|secret|access[_-]?token|password)"
        r"\s*[:=]\s*[\"'][A-Za-z0-9+/=_-]{32,}[\"']")),
]

# 退役符号登记：(符号, 作用域目录列表)。作用域 = 该符号
# 退役前消费面；作用域外同名合法用法不误伤。
RESIDUE_REGISTRY = [
    ("gallery-add-tile", ["rust/apps/web/src", "rust/apps/web/styles"]),
    ("mn-splash-edge", ["rust/apps/web/src", "rust/apps/web/styles",
                        "rust/apps/web/index.html"]),
    ("install_error_kind", ["rust/apps/web/src"]),
]


def tracked_files():
    out = subprocess.run(
        ["git", "ls-files"], cwd=ROOT, capture_output=True,
        text=True, check=True).stdout
    return [ln for ln in out.splitlines() if ln]


def scan_secrets(files):
    bad = []
    for rel in files:
        if rel == "scripts/verify_gate_hygiene.py":
            continue  # 本文件含形态正则字面
        p = ROOT / rel
        try:
            text = p.read_text(encoding="utf-8", errors="strict")
        except (UnicodeDecodeError, OSError):
            continue  # 二进制/不可读跳过
        for i, line in enumerate(text.splitlines(), 1):
            for name, pat in SECRET_PATTERNS:
                if pat.search(line):
                    bad.append(f"{rel}:{i} [{name}]")
    return bad


def scan_residue():
    bad = []
    for symbol, scopes in RESIDUE_REGISTRY:
        pat = re.compile(r"(?<![A-Za-z0-9_-])" + re.escape(symbol)
                         + r"(?![A-Za-z0-9_-])")
        for scope in scopes:
            base = ROOT / scope
            targets = [base] if base.is_file() else sorted(
                q for q in base.rglob("*") if q.is_file())
            for q in targets:
                try:
                    text = q.read_text(encoding="utf-8",
                                       errors="strict")
                except (UnicodeDecodeError, OSError):
                    continue
                for i, line in enumerate(text.splitlines(), 1):
                    if pat.search(line):
                        bad.append(
                            f"{q.relative_to(ROOT)}:{i} [{symbol}]")
    return bad


def main():
    files = tracked_files()
    secrets = scan_secrets(files)
    residue = scan_residue()
    fail = 0
    if secrets:
        fail = 1
        print("✗ 密钥扫描命中（值不打印，须轮换并出仓）：")
        for s in secrets:
            print("  " + s)
    else:
        print(f"✓ 密钥通用扫描：{len(files)} 跟踪文件零命中"
              f"（{len(SECRET_PATTERNS)} 形态）")
    if residue:
        fail = 1
        print("✗ 退役残留（登记作用域内）：")
        for s in residue:
            print("  " + s)
    else:
        print(f"✓ 退役残留段内扫：{len(RESIDUE_REGISTRY)} 符号"
              "登记作用域零残留")
    return fail


if __name__ == "__main__":
    sys.exit(main())

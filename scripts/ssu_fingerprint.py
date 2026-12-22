#!/usr/bin/env python3
# SSU 资产指纹单源（线 BR）：Siri 灵活匹配资产由
# 短语集+应用名集+bundle id 决定，任一变化资产即
# 过期。指纹 = sha256(五语短语值全集 + 备用名 +
# bundle id)，收割入仓时写入 manifest，真机链拷
# 贝前与 verify 均重算比对，不等即硬停提示重收割
# （scripts/revyl-sim-build.sh SSU 段）。
# bundle id 与备用名启动时解析 build-app2.d/
# 10-tail.sh 的 Info.plist 单源（CFBundleIdentifier
# + INAlternativeAppName 条目），不硬编副本；
# 解析失败显式失败（stderr + 非零退出），不回落。
# stdout 只输出指纹（构建链命令替换捕获），
# 解析值账走 stderr。
import hashlib, json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LANG_DIR = ROOT / "rust" / "apps" / "web" / "lang"
TAIL = (ROOT / "rust" / "apps" / "ios" / "app"
        / "build-app2.d" / "10-tail.sh")


def parse_identity():
    try:
        text = TAIL.read_text(encoding="utf-8")
    except OSError as e:
        raise ValueError(f"10-tail.sh unreadable: {e}")
    m = re.search(
        r"<key>CFBundleIdentifier</key>"
        r"<string>([^<]+)</string>", text)
    if not m:
        raise ValueError(
            "CFBundleIdentifier not found in 10-tail.sh")
    bundle = m.group(1)
    alt = re.findall(
        r"<key>INAlternativeAppName</key>"
        r"<string>([^<]+)</string>", text)
    if not alt:
        raise ValueError(
            "INAlternativeAppName not found in 10-tail.sh")
    return bundle, alt


def fingerprint() -> str:
    bundle, alt_names = parse_identity()
    print(f"ssu identity bundle={bundle} alt={alt_names}",
          file=sys.stderr)
    parts = []
    for p in sorted(LANG_DIR.glob("*.json")):
        pack = json.loads(p.read_text(encoding="utf-8"))
        for k in sorted(pack):
            if k.startswith("intent.phrase."):
                parts.append(f"{p.name}:{k}={pack[k]}")
    parts += [f"alt={n}" for n in alt_names]
    parts.append(f"bundle={bundle}")
    return hashlib.sha256(
        "\n".join(parts).encode("utf-8")).hexdigest()


if __name__ == "__main__":
    try:
        print(fingerprint())
    except ValueError as e:
        print(f"SSU-FINGERPRINT FAIL {e}", file=sys.stderr)
        sys.exit(1)

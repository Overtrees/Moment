#!/usr/bin/env python3
# SSU 资产指纹单源（线 BR）：Siri 灵活匹配资产由
# 短语集+应用名集+bundle id 决定，任一变化资产即
# 过期。指纹 = sha256(五语短语值全集 + Swift 短语
# 模板/shortTitle 全集 + 备用名 + bundle id)——
# Swift 面入账（2026-12-27）：档3 扩张新增两
# Shortcut 短语未入五语表，指纹只认语言包时资产
# 静默过期（训练集仍两 Shortcut、元数据已四）。
# 收割入仓时写入 manifest，真机链拷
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
SWIFT = (ROOT / "rust" / "apps" / "ios" / "app"
         / "MomentIOS27.swift")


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
    # INPreferredForAppShortcuts 标记入身份账：
    # 2027-01-02 真机判别「打开此刻新建笔记」中、
    # Moment 名不中，同义词未展开；preferred 标记
    # 变化即 SSU 资产过期须重收割。
    pref = re.findall(
        r"<key>INAlternativeAppName</key>"
        r"<string>([^<]+)</string>"
        r"(?:(?!</dict>).)*"
        r"<key>INPreferredForAppShortcuts</key>"
        r"<true/>", text, re.S)
    alt += [f"preferred={n}" for n in pref]
    if not alt:
        raise ValueError(
            "INAlternativeAppName not found in 10-tail.sh")
    return bundle, alt


def swift_phrases():
    """Swift 短语模板+shortTitle 全集（解析失败显
    式失败不回落）：短语认 \\(.applicationName)
    插值字面量、shortTitle 认同名字面量。"""
    try:
        text = SWIFT.read_text(encoding="utf-8")
    except OSError as e:
        raise ValueError(f"MomentIOS27.swift unreadable: {e}")
    phrases = re.findall(
        r'"([^"]*\\\(\.applicationName\)[^"]*)"', text)
    titles = re.findall(r'shortTitle: "([^"]+)"', text)
    if not phrases or not titles:
        raise ValueError(
            "Swift phrases/shortTitles not found")
    return phrases, titles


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
    phrases, titles = swift_phrases()
    parts += [f"swift-phrase={s}" for s in phrases]
    parts += [f"swift-title={s}" for s in titles]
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

#!/usr/bin/env python3
# SSU 资产指纹单源（线 BR）：Siri 灵活匹配资产由
# 短语集+应用名集+bundle id 决定，任一变化资产即
# 过期。指纹 = sha256(五语短语值全集 + 备用名 +
# bundle id)，收割入仓时写入 manifest，真机链拷
# 贝前与 verify 均重算比对，不等即硬停提示重收割
# （scripts/revyl-sim-build.sh SSU 段）。
import hashlib, json, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
LANG_DIR = ROOT / "rust" / "apps" / "web" / "lang"
ALT_NAMES = ["Moment", "此刻"]
BUNDLE_ID = "com.canopies.moment"


def fingerprint() -> str:
    parts = []
    for p in sorted(LANG_DIR.glob("*.json")):
        pack = json.loads(p.read_text(encoding="utf-8"))
        for k in sorted(pack):
            if k.startswith("intent.phrase."):
                parts.append(f"{p.name}:{k}={pack[k]}")
    parts += [f"alt={n}" for n in ALT_NAMES]
    parts.append(f"bundle={BUNDLE_ID}")
    return hashlib.sha256(
        "\n".join(parts).encode("utf-8")).hexdigest()


if __name__ == "__main__":
    print(fingerprint())

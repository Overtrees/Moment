#!/usr/bin/env python3
"""Patch UIKitCore.tbd: inject traitOverrides-family Swift symbols.

Public SDK mirrors ship UIKit.tbd with these Swift symbols nested under
an embedded UIKitCore document, but the standalone UIKitCore.tbd that
ld64.lld actually resolves has zero Swift exports. Linking Moment
(FontHub traitOverrides, deploy target iOS 17) then fails with
undefined symbols. Proven in release_0.9.74 / 0.9.106 reports.

Usage:
  patch_uikitcore_tbd.py [--sdk ROOT] [--dry-run]

Default SDK root: $SDKROOT, else $HOME/ios-native/iPhoneOS27.2.sdk
Idempotent: skips when symbols already present. Writes sibling
UIKitCore.tbd.bak-moment once per first patch.
"""
from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path

SYMS = [
    "_$s5UIKit15UIMutableTraitsPAAE28preferredContentSizeCategorySo09UIContentfG0avs",
    "_$s5UIKit16UITraitOverridesVAA15UIMutableTraitsAAMc",
    "_$s5UIKit16UITraitOverridesVAA15UIMutableTraitsAAWP",
    "_$s5UIKit16UITraitOverridesVMa",
    "_$s5UIKit16UITraitOverridesVMn",
    "_$sSo16UIViewControllerC5UIKitE14traitOverridesAC07UITraitE0VvM",
    "_$sSo16UIViewControllerC5UIKitE14traitOverridesAC07UITraitE0Vvg",
    "_$sSo16UIViewControllerC5UIKitE14traitOverridesAC07UITraitE0VvpMV",
    "_$sSo16UIViewControllerC5UIKitE14traitOverridesAC07UITraitE0Vvs",
]

NEEDLE = (
    "exports:\n"
    "  - targets:              [ armv7-ios, armv7s-ios, arm64-ios, arm64e-ios ]\n"
    "    symbols:              [ "
    "_BUG_IN_CLIENT_OF_DIFFABLE_DATA_SOURCE__APPLYING_SNAPSHOTS_REENTRANTLY_OR_ON_MAIN_AND_BACKGROUND_THREADS,"
)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sdk", default=os.environ.get("SDKROOT") or "")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()
    sdk = args.sdk or str(Path.home() / "ios-native" / "iPhoneOS27.2.sdk")
    uc = (
        Path(sdk)
        / "System/Library/PrivateFrameworks/UIKitCore.framework/UIKitCore.tbd"
    )
    if not uc.is_file():
        print(f"FAIL: UIKitCore.tbd not found: {uc}", file=sys.stderr)
        return 1
    text = uc.read_text()
    if "_$s5UIKit16UITraitOverridesVMa" in text:
        print(f"OK already patched: {uc}")
        return 0
    if NEEDLE not in text:
        print(
            "FAIL: expected exports needle not found — SDK layout changed; "
            "update this script before patching",
            file=sys.stderr,
        )
        return 2
    insert = ",\n                            ".join(SYMS)
    repl = NEEDLE.replace(
        "[ _BUG_IN_CLIENT_OF_DIFFABLE_DATA_SOURCE__APPLYING_SNAPSHOTS_REENTRANTLY_OR_ON_MAIN_AND_BACKGROUND_THREADS,",
        "[ "
        + insert
        + ",\n                            _BUG_IN_CLIENT_OF_DIFFABLE_DATA_SOURCE__APPLYING_SNAPSHOTS_REENTRANTLY_OR_ON_MAIN_AND_BACKGROUND_THREADS,",
    )
    new = text.replace(NEEDLE, repl, 1)
    if args.dry-run:
        print(f"DRY-RUN would patch {uc} (+{len(new) - len(text)} bytes)")
        return 0
    bak = uc.with_suffix(uc.suffix + ".bak-moment")
    if not bak.exists():
        bak.write_text(text)
        print(f"backup: {bak}")
    uc.write_text(new)
    for s in SYMS:
        if s not in uc.read_text():
            print(f"FAIL: missing after write: {s}", file=sys.stderr)
            return 3
    print(f"OK patched: {uc}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

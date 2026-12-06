#!/usr/bin/env python3
"""macho-entitle: embed entitlements into ld64.lld -adhoc_codesign Mach-O.

Rebuilds the code signature superblob so an entitlements blob
(CSSLOT_CODE_ENTITLEMENTS=5, magic 0xfade7171) is present and its
SHA-256 is recorded in CodeDirectory special slot -5. Optional
--info fills special slot -1 with SHA-256(Info.plist).

AMFI-facing validate checks: superblob vs LC datasize, signature
inside __LINKEDIT, all code-page hashes (codeLimit-clipped),
slot-1/5(/7) consistency. embed() finishes with validate.

CLI: embed <bin> <ent.plist> [--info Info.plist]
     read <bin>
     verify <bin>          # weak: slot-5 only
     validate <bin> [--info Info.plist]
"""
from __future__ import annotations

import hashlib
import os
import struct
import sys
from typing import List, Optional, Tuple

CSMAGIC_EMBEDDED_SIGNATURE = 0xFADE0CC0
CSMAGIC_CODEDIRECTORY = 0xFADE0C02
CSMAGIC_ENTITLEMENT = 0xFADE7171

CSSLOT_CODEDIRECTORY = 0
CSSLOT_INFOSLOT = 1
CSSLOT_ENTITLEMENTS = 5
CSSLOT_DER_ENTITLEMENTS = 7

LC_SEGMENT_64 = 0x19
LC_CODE_SIGNATURE = 0x1D
MH_MAGIC_64 = 0xFEEDFACF

HASH_SHA256 = 2
HASH_SIZE = 32


class EntitleError(Exception):
    pass


def _u32be(x: int) -> bytes:
    return struct.pack(">I", x)


def _sha256(b: bytes) -> bytes:
    return hashlib.sha256(b).digest()


def _parse_macho(data: bytearray):
    if len(data) < 32 or struct.unpack_from("<I", data, 0)[0] != MH_MAGIC_64:
        raise EntitleError("not a little-endian Mach-O 64")
    ncmds, sizeofcmds = struct.unpack_from("<II", data, 16)
    off = 32
    linkedit_cmd = None
    cs_cmd = None
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from("<II", data, off)
        if cmd == LC_SEGMENT_64:
            name = data[off + 8 : off + 24].split(b"\0", 1)[0]
            if name == b"__LINKEDIT":
                linkedit_cmd = off
        elif cmd == LC_CODE_SIGNATURE:
            cs_cmd = off
        off += cmdsize
    if cs_cmd is None:
        raise EntitleError("no LC_CODE_SIGNATURE")
    if linkedit_cmd is None:
        raise EntitleError("no __LINKEDIT")
    return linkedit_cmd, cs_cmd


def _cs_loc(data: bytearray, cs_cmd: int) -> Tuple[int, int]:
    dataoff, datasize = struct.unpack_from("<II", data, cs_cmd + 8)
    return dataoff, datasize


def _linkedit_fields(data: bytearray, le_cmd: int):
    # segname@+8, vmaddr@+24, vmsize@+32, fileoff@+40, filesize@+48
    vmaddr, vmsize, fileoff, filesize = struct.unpack_from("<QQQQ", data, le_cmd + 24)
    return vmaddr, vmsize, fileoff, filesize


def _parse_superblob(blob: bytes):
    if len(blob) < 12:
        raise EntitleError("superblob too short")
    magic, length, count = struct.unpack_from(">III", blob, 0)
    if magic != CSMAGIC_EMBEDDED_SIGNATURE:
        raise EntitleError(f"bad superblob magic {magic:#x}")
    if length > len(blob):
        raise EntitleError("superblob length exceeds slice")
    entries = []
    for i in range(count):
        typ, boff = struct.unpack_from(">II", blob, 12 + 8 * i)
        entries.append((typ, boff))
    return magic, length, entries


def _parse_cd(cd: bytes):
    if len(cd) < 40:
        raise EntitleError("CodeDirectory too short")
    magic, length = struct.unpack_from(">II", cd, 0)
    if magic != CSMAGIC_CODEDIRECTORY:
        raise EntitleError(f"bad CD magic {magic:#x}")
    ver, flags, hash_offset, ident_offset, n_special, n_code, code_limit = struct.unpack_from(
        ">IIIIIII", cd, 8
    )
    hash_size, hash_type, platform, page_size_log = struct.unpack_from(">BBBB", cd, 36)
    if hash_type != HASH_SHA256 or hash_size != HASH_SIZE:
        raise EntitleError(f"unsupported hash type/size {hash_type}/{hash_size}")
    return {
        "raw": cd,
        "length": length,
        "version": ver,
        "flags": flags,
        "hash_offset": hash_offset,
        "ident_offset": ident_offset,
        "n_special": n_special,
        "n_code": n_code,
        "code_limit": code_limit,
        "hash_size": hash_size,
        "hash_type": hash_type,
        "platform": platform,
        "page_size_log": page_size_log,
        "page_size": 1 << page_size_log,
    }


def _get_cd_blob(sb: bytes, entries) -> Tuple[int, bytes]:
    for typ, boff in entries:
        if typ == CSSLOT_CODEDIRECTORY:
            m, ln = struct.unpack_from(">II", sb, boff)
            return boff, sb[boff : boff + ln]
    raise EntitleError("no CodeDirectory in superblob")


def _get_ent_blob(sb: bytes, entries) -> Optional[bytes]:
    for typ, boff in entries:
        if typ == CSSLOT_ENTITLEMENTS:
            m, ln = struct.unpack_from(">II", sb, boff)
            return sb[boff : boff + ln]
    return None


def _special_hash(cd_info, slot_neg: int) -> bytes:
    """slot_neg is negative index like -1, -5, -7."""
    hs = cd_info["hash_size"]
    ho = cd_info["hash_offset"]
    raw = cd_info["raw"]
    if -slot_neg > cd_info["n_special"]:
        return b"\0" * hs
    off = ho + slot_neg * hs  # slot_neg negative → before code hashes
    return raw[off : off + hs]


def _set_special_hash(cd: bytearray, cd_info, slot_neg: int, digest: bytes):
    hs = cd_info["hash_size"]
    ho = cd_info["hash_offset"]
    off = ho + slot_neg * hs
    cd[off : off + hs] = digest


def _code_hash(cd_info, idx: int) -> bytes:
    hs = cd_info["hash_size"]
    ho = cd_info["hash_offset"]
    raw = cd_info["raw"]
    off = ho + idx * hs
    return raw[off : off + hs]


def _set_code_hash(cd: bytearray, cd_info, idx: int, digest: bytes):
    hs = cd_info["hash_size"]
    ho = cd_info["hash_offset"]
    off = ho + idx * hs
    cd[off : off + hs] = digest


def _page_bytes(data: bytes, code_limit: int, page_size: int, idx: int) -> bytes:
    start = idx * page_size
    end = min(start + page_size, code_limit)
    return bytes(data[start:end])


def _build_entitlements_blob(plist_bytes: bytes) -> bytes:
    # Keep plist as provided (XML). Blob = magic + length + body.
    body = plist_bytes
    if not body.endswith(b"\n"):
        # Match common Apple tooling; don't force if already exact.
        pass
    length = 8 + len(body)
    return _u32be(CSMAGIC_ENTITLEMENT) + _u32be(length) + body


def _expand_cd_special(cd_info, target_special: int = 7) -> bytearray:
    """Return a new CD blob with nSpecialSlots expanded to target_special.

    Existing special hashes (if any) are preserved by absolute slot number.
    New slots are zero-filled. Identifier and header fields before hashes
    stay at the same offsets; hashOffset grows by delta * hashSize.
    """
    raw = bytearray(cd_info["raw"])
    old_n = cd_info["n_special"]
    hs = cd_info["hash_size"]
    if old_n >= target_special:
        # Still rewrite n_special field in case we only need to refresh hashes
        struct.pack_into(">I", raw, 24, target_special)  # nSpecialSlots at offset 8+16=24
        # Actually offsets: magic@0 len@4 ver@8 flags@12 hashOff@16 ident@20 nSpecial@24
        return raw

    delta = target_special - old_n
    insert_at = cd_info["hash_offset"] - old_n * hs  # start of special-hash region
    # With old_n=0, insert_at == hash_offset (right where code hashes start)
    pad = b"\0" * (delta * hs)
    new_cd = bytearray(raw[:insert_at] + pad + raw[insert_at:])
    new_hash_offset = cd_info["hash_offset"] + delta * hs
    new_length = len(new_cd)
    # Update length, hashOffset, nSpecialSlots
    struct.pack_into(">I", new_cd, 4, new_length)
    struct.pack_into(">I", new_cd, 16, new_hash_offset)
    struct.pack_into(">I", new_cd, 24, target_special)
    return new_cd


def _rebuild_superblob(cd_blob: bytes, ent_blob: bytes) -> bytes:
    # Layout: header(12) + 2 index entries(16) + cd + ent
    # Offsets are from start of superblob.
    count = 2
    header_and_index = 12 + 8 * count
    cd_off = header_and_index
    ent_off = cd_off + len(cd_blob)
    total = ent_off + len(ent_blob)
    out = bytearray()
    out += _u32be(CSMAGIC_EMBEDDED_SIGNATURE)
    out += _u32be(total)
    out += _u32be(count)
    out += _u32be(CSSLOT_CODEDIRECTORY) + _u32be(cd_off)
    out += _u32be(CSSLOT_ENTITLEMENTS) + _u32be(ent_off)
    out += cd_blob
    out += ent_blob
    assert len(out) == total
    return bytes(out)


def _rehash_changed_pages(
    orig: bytes,
    new_data: bytearray,
    cd: bytearray,
    cd_info: dict,
):
    """Recompute code-slot hashes for pages whose bytes changed vs orig.

    codeLimit is unchanged (signature lives past codeLimit). Pages that
    only change because LC/__LINKEDIT headers were rewritten must be
    refreshed; page set is derived by byte diff, not hard-coded.
    """
    cl = cd_info["code_limit"]
    ps = cd_info["page_size"]
    n = cd_info["n_code"]
    # Refresh cd_info hash_offset from the mutated cd
    ho = struct.unpack_from(">I", cd, 16)[0]
    n_special = struct.unpack_from(">I", cd, 24)[0]
    local = dict(cd_info)
    local["hash_offset"] = ho
    local["n_special"] = n_special
    local["raw"] = cd
    bad = []
    for i in range(n):
        start = i * ps
        end = min(start + ps, cl)
        if start >= cl:
            break
        old_page = bytes(orig[start:end])
        new_page = bytes(new_data[start:end])
        if old_page != new_page:
            digest = _sha256(new_page)
            _set_code_hash(cd, local, i, digest)
            bad.append(i)
    return bad


def validate(path: str, info_path: Optional[str] = None) -> int:
    data = bytearray(open(path, "rb").read())
    le_cmd, cs_cmd = _parse_macho(data)
    dataoff, datasize = _cs_loc(data, cs_cmd)
    vmaddr, vmsize, fileoff, filesize = _linkedit_fields(data, le_cmd)
    fails: List[str] = []

    if dataoff + datasize > len(data):
        fails.append(f"FAIL signature extends past EOF ({dataoff}+{datasize} > {len(data)})")
    sb = bytes(data[dataoff : dataoff + datasize])
    try:
        magic, length, entries = _parse_superblob(sb)
    except EntitleError as e:
        fails.append(f"FAIL superblob: {e}")
        _print_fails(fails)
        return 3
    if length != datasize:
        fails.append(f"FAIL superblob length {length} != LC datasize {datasize}")
    sig_end = dataoff + datasize
    le_end = fileoff + filesize
    if not (fileoff <= dataoff and sig_end <= le_end):
        fails.append(
            f"FAIL signature [{dataoff}, {sig_end}) not inside __LINKEDIT [{fileoff}, {le_end})"
        )

    try:
        _, cd_raw = _get_cd_blob(sb, entries)
        cd_info = _parse_cd(cd_raw)
    except EntitleError as e:
        fails.append(f"FAIL CodeDirectory: {e}")
        _print_fails(fails)
        return 3

    if cd_info["length"] != len(cd_raw):
        fails.append(f"FAIL CD length field {cd_info['length']} != blob {len(cd_raw)}")

    expected_slots = (cd_info["code_limit"] + cd_info["page_size"] - 1) // cd_info["page_size"]
    if cd_info["n_code"] != expected_slots:
        fails.append(
            f"FAIL nCodeSlots {cd_info['n_code']} != ceil(codeLimit/page) {expected_slots}"
        )

    hash_end = cd_info["hash_offset"] + cd_info["n_code"] * cd_info["hash_size"]
    if hash_end > cd_info["length"]:
        fails.append(f"FAIL hash region ends at {hash_end} past CD length {cd_info['length']}")

    # Blob bounds
    for typ, boff in entries:
        if boff + 8 > length:
            fails.append(f"FAIL blob type {typ} offset {boff} past superblob")
            continue
        bm, bl = struct.unpack_from(">II", sb, boff)
        if boff + bl > length:
            fails.append(f"FAIL blob type {typ} overflows superblob")

    # Page hashes
    bad_pages = []
    for i in range(cd_info["n_code"]):
        page = _page_bytes(data, cd_info["code_limit"], cd_info["page_size"], i)
        stored = _code_hash(cd_info, i)
        if _sha256(page) != stored:
            bad_pages.append(i)
    if bad_pages:
        fails.append(f"FAIL page hash mismatch at slots {bad_pages} ({len(bad_pages)} bad)")

    # Special slots
    ent = _get_ent_blob(sb, entries)
    if cd_info["n_special"] >= 5:
        slot5 = _special_hash(cd_info, -5)
        if ent is None:
            if slot5 != b"\0" * HASH_SIZE:
                fails.append("FAIL slot-5 non-zero but no entitlements blob")
        else:
            if slot5 != _sha256(ent):
                fails.append("FAIL slot-5 hash != entitlements blob hash")
    elif ent is not None:
        fails.append("FAIL entitlements blob present but nSpecial < 5")

    if info_path is not None and cd_info["n_special"] >= 1:
        info_bytes = open(info_path, "rb").read()
        slot1 = _special_hash(cd_info, -1)
        if slot1 != _sha256(info_bytes):
            fails.append("FAIL slot-1 hash != Info.plist hash")

    if cd_info["n_special"] >= 7:
        slot7 = _special_hash(cd_info, -7)
        # DER optional; if non-zero must have blob type 7
        has_der = any(t == CSSLOT_DER_ENTITLEMENTS for t, _ in entries)
        if slot7 != b"\0" * HASH_SIZE and not has_der:
            fails.append("FAIL slot-7 non-zero but no DER entitlements blob")

    if fails:
        _print_fails(fails)
        return 3
    print("OK")
    return 0


def _print_fails(fails: List[str]):
    for f in fails:
        print(f, file=sys.stderr)


def verify_weak(path: str) -> int:
    """Legacy weak verify: only slot-5 vs entitlements blob."""
    data = bytearray(open(path, "rb").read())
    _, cs_cmd = _parse_macho(data)
    dataoff, datasize = _cs_loc(data, cs_cmd)
    sb = bytes(data[dataoff : dataoff + datasize])
    _, _, entries = _parse_superblob(sb)
    _, cd_raw = _get_cd_blob(sb, entries)
    cd_info = _parse_cd(cd_raw)
    ent = _get_ent_blob(sb, entries)
    if ent is None:
        print("NONE")
        return 0
    if cd_info["n_special"] < 5:
        print("FAIL no special slot 5", file=sys.stderr)
        return 1
    if _special_hash(cd_info, -5) != _sha256(ent):
        print("FAIL slot-5 mismatch", file=sys.stderr)
        return 1
    print("OK")
    return 0


def read_ents(path: str) -> int:
    data = bytearray(open(path, "rb").read())
    _, cs_cmd = _parse_macho(data)
    dataoff, datasize = _cs_loc(data, cs_cmd)
    sb = bytes(data[dataoff : dataoff + datasize])
    _, _, entries = _parse_superblob(sb)
    ent = _get_ent_blob(sb, entries)
    if ent is None:
        print("NONE")
        return 0
    # Strip magic+length
    body = ent[8:]
    sys.stdout.buffer.write(body)
    if not body.endswith(b"\n"):
        sys.stdout.buffer.write(b"\n")
    return 0


def embed(bin_path: str, ent_path: str, info_path: Optional[str] = None) -> int:
    orig = open(bin_path, "rb").read()
    data = bytearray(orig)
    le_cmd, cs_cmd = _parse_macho(data)
    dataoff, datasize = _cs_loc(data, cs_cmd)
    sb = bytes(data[dataoff : dataoff + datasize])
    _, _, entries = _parse_superblob(sb)
    _, cd_raw = _get_cd_blob(sb, entries)
    cd_info = _parse_cd(cd_raw)

    plist = open(ent_path, "rb").read()
    # Normalize: use exact file bytes (Moment.entitlements is 245 B with trailing newline)
    ent_blob = _build_entitlements_blob(plist)

    # Expand special slots to 7
    new_cd = _expand_cd_special(cd_info, 7)
    # Refresh info from new_cd
    new_info = _parse_cd(bytes(new_cd))
    new_info["raw"] = new_cd

    # Slot -5 = hash of entitlements blob (entire blob including magic/length)
    _set_special_hash(new_cd, new_info, -5, _sha256(ent_blob))
    # Slot -1 = Info.plist if provided
    if info_path is not None:
        info_bytes = open(info_path, "rb").read()
        _set_special_hash(new_cd, new_info, -1, _sha256(info_bytes))
    # Other special slots stay zero (from expand)

    new_sb = _rebuild_superblob(bytes(new_cd), ent_blob)
    new_datasize = len(new_sb)
    delta = new_datasize - datasize

    # Assemble file: prefix up to old signature + new signature
    # Truncate any bytes past old signature end first.
    out = bytearray(data[:dataoff] + new_sb)
    # If file had trailing junk past signature, drop it (lld puts sig at EOF)

    # --- Fix headers BEFORE page rehash (fix_install_signing_0958) ---
    # Re-parse offsets on `out` (same header layout; only tail grew)
    le_cmd2, cs_cmd2 = _parse_macho(out)
    # Update LC_CODE_SIGNATURE.datasize
    struct.pack_into("<I", out, cs_cmd2 + 12, new_datasize)
    # Update __LINKEDIT filesize and vmsize by delta
    vmaddr, vmsize, fileoff, filesize = _linkedit_fields(out, le_cmd2)
    struct.pack_into("<Q", out, le_cmd2 + 32, vmsize + delta)  # vmsize
    struct.pack_into("<Q", out, le_cmd2 + 48, filesize + delta)  # filesize

    # Re-parse CD from out for rehash (CD is inside signature at end;
    # codeLimit pages are in the file prefix — LC changes affect early pages)
    dataoff2, datasize2 = _cs_loc(out, cs_cmd2)
    sb2 = bytes(out[dataoff2 : dataoff2 + datasize2])
    _, _, entries2 = _parse_superblob(sb2)
    cd_off2, _ = _get_cd_blob(sb2, entries2)
    # Work on CD inside `out` directly
    cd_slice_start = dataoff2 + cd_off2
    cd_len = struct.unpack_from(">I", out, cd_slice_start + 4)[0]
    cd_view = memoryview(out)[cd_slice_start : cd_slice_start + cd_len]
    cd_buf = bytearray(cd_view)

    cd_info2 = _parse_cd(bytes(cd_buf))
    cd_info2["raw"] = cd_buf
    _rehash_changed_pages(orig, out, cd_buf, cd_info2)
    out[cd_slice_start : cd_slice_start + cd_len] = cd_buf

    # Write atomically
    tmp = bin_path + ".entitle.tmp"
    with open(tmp, "wb") as f:
        f.write(out)
    os.replace(tmp, bin_path)

    rc = validate(bin_path, info_path)
    if rc != 0:
        return rc
    return 0


def main(argv: List[str]) -> int:
    if len(argv) < 2:
        print(
            "usage: macho-entitle embed <bin> <ent.plist> [--info Info.plist]\n"
            "       macho-entitle read <bin>\n"
            "       macho-entitle verify <bin>\n"
            "       macho-entitle validate <bin> [--info Info.plist]",
            file=sys.stderr,
        )
        return 2
    cmd = argv[1]
    try:
        if cmd == "embed":
            if len(argv) < 4:
                print("embed requires <bin> <ent.plist>", file=sys.stderr)
                return 2
            info = None
            if "--info" in argv:
                i = argv.index("--info")
                info = argv[i + 1]
            return embed(argv[2], argv[3], info)
        if cmd == "read":
            return read_ents(argv[2])
        if cmd == "verify":
            return verify_weak(argv[2])
        if cmd == "validate":
            info = None
            if "--info" in argv:
                i = argv.index("--info")
                info = argv[i + 1]
            return validate(argv[2], info)
        print(f"unknown command: {cmd}", file=sys.stderr)
        return 2
    except EntitleError as e:
        print(f"ERROR: {e}", file=sys.stderr)
        return 1
    except Exception as e:
        print(f"ERROR: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))

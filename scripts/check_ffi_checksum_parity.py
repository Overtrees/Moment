#!/usr/bin/env python3
"""UniFFI checksum 双侧奇偶门（0.9.133 真机闪退根治）。

背景：Swift bindings 的 initializationResult 逐项核对
uniffi_*_checksum_*() 返回值与 bindings 内嵌期望，不等即
fatalError("UniFFI API checksum mismatch")——首个 FFI 调用
（开库·FFI）即崩。checksum 由 API 面（含 doc 注释）派生，
改注释即变；设备包 build-app2 曾直接链接 target/ 下的
存量 libmoment_ffi.a（不重建、不核对），bindings 已更新而
静态库陈旧时必然产出启动即崩的包（模拟器链 cargo 现编、
恒绿，掩盖了此面）。

本脚本复刻消费方校验口径：期望取自 bindings swift 源码，
实际取自产物（链接后 Mach-O 可执行或 .a 静态库）中每个
checksum 函数首条 movz w0,#imm16 的立即数，逐项比对。
任一缺失/不可解码/不等 → 非零退出并逐项点名。

用法: check_ffi_checksum_parity.py <bindings.swift> <binary-or-.a>
"""
import re
import struct
import sys

LC_SYMTAB = 0x2
LC_SEGMENT_64 = 0x19


def expected_from_bindings(path):
    text = open(path, encoding="utf-8").read()
    pairs = re.findall(
        r"\((uniffi_moment_ffi_checksum_\w+)\(\) != (\d+)\)", text)
    if not pairs:
        raise SystemExit(f"FATAL: bindings 内未解析到 checksum 期望: {path}")
    return {name: int(val) for name, val in pairs}


def _macho_symbols(data, base=0):
    """返回 {symbol: file_offset_of_code}（相对 data 起点）。"""
    magic, = struct.unpack_from("<I", data, base)
    if magic != 0xFEEDFACF:
        return {}
    ncmds, = struct.unpack_from("<I", data, base + 16)
    off = base + 32
    segments = []  # (vmaddr, fileoff, filesize)
    sections = []  # (addr, offset, size) 按 n_sect 顺序（1-based）
    symtab = None
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from("<II", data, off)
        if cmd == LC_SEGMENT_64:
            vmaddr, _vmsize, fileoff, filesize = struct.unpack_from(
                "<QQQQ", data, off + 24)
            segments.append((vmaddr, fileoff, filesize))
            nsects, = struct.unpack_from("<I", data, off + 64)
            soff = off + 72
            for _i in range(nsects):
                addr, size = struct.unpack_from("<QQ", data, soff + 32)
                offset, = struct.unpack_from("<I", data, soff + 48)
                sections.append((addr, offset, size))
                soff += 80
        elif cmd == LC_SYMTAB:
            symoff, nsyms, stroff, strsize = struct.unpack_from(
                "<IIII", data, off + 8)
            symtab = (symoff, nsyms, stroff, strsize)
        off += cmdsize
    if symtab is None:
        return {}
    symoff, nsyms, stroff, _strsize = symtab
    out = {}
    for i in range(nsyms):
        n_strx, n_type, n_sect, _n_desc, n_value = struct.unpack_from(
            "<IBBHQ", data, base + symoff + i * 16)
        if n_strx == 0 or n_sect == 0:
            continue
        end = data.index(b"\0", base + stroff + n_strx)
        name = data[base + stroff + n_strx:end].decode("utf-8", "replace")
        if not name.startswith("_uniffi_moment_ffi_checksum_"):
            continue
        # 可执行：n_value=虚拟地址，经 segment 映射；
        # .o：n_value=段内地址，经 section 映射。
        fileoff = None
        for vmaddr, seg_off, filesize in segments:
            if vmaddr and vmaddr <= n_value < vmaddr + filesize:
                fileoff = seg_off + (n_value - vmaddr)
                break
        if fileoff is None and 1 <= n_sect <= len(sections):
            addr, offset, size = sections[n_sect - 1]
            if addr <= n_value < addr + size:
                fileoff = offset + (n_value - addr)
        if fileoff is not None:
            out[name[1:]] = base + fileoff
    return out


def actual_from_artifact(path):
    data = open(path, "rb").read()
    symbols = {}
    if data[:8] == b"!<arch>\n":
        pos = 8
        while pos + 60 <= len(data):
            hdr = data[pos:pos + 60]
            try:
                size = int(hdr[48:58].decode().strip() or "0")
            except ValueError:
                break
            body = pos + 60
            name = hdr[0:16].decode("utf-8", "replace").strip()
            extra = 0
            if name.startswith("#1/"):  # BSD 长名
                extra = int(name[3:])
            symbols.update(_macho_symbols(data, body + extra))
            pos = body + size + (size & 1)
    else:
        symbols = _macho_symbols(data)
    actual = {}
    for name, off in symbols.items():
        word, = struct.unpack_from("<I", data, off)
        # movz w0, #imm16（checksum 函数恒此形；异形即不可解码）
        if (word & 0xFF80001F) == 0x52800000:
            actual[name] = (word >> 5) & 0xFFFF
        else:
            actual[name] = None
    return actual


def main(argv):
    if len(argv) != 3:
        raise SystemExit(__doc__)
    expected = expected_from_bindings(argv[1])
    actual = actual_from_artifact(argv[2])
    bad = []
    for name, want in sorted(expected.items()):
        got = actual.get(name, "missing")
        if got != want:
            bad.append(f"  {name}: bindings={want} artifact={got}")
    if bad:
        print(f"FFI CHECKSUM PARITY FAIL ({len(bad)}/{len(expected)}):",
              file=sys.stderr)
        print("\n".join(bad), file=sys.stderr)
        print("产物与 bindings 不同代——重建 FFI 静态库后重链，"
              "禁止出包（首个 FFI 调用即 fatalError）。", file=sys.stderr)
        return 1
    print(f"FFI CHECKSUM PARITY OK ({len(expected)} 项双侧一致)")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

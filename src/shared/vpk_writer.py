"""Zero-dependency pure-Python Valve VPK v1 writer, index reader, and CRC32 verifier."""
from __future__ import annotations

import os
import struct
import zlib
from collections import defaultdict
from pathlib import Path


def _read_cstring(f) -> str:
    buf = bytearray()
    while True:
        c = f.read(1)
        if not c or c == b"\x00":
            break
        buf.extend(c)
    return buf.decode("utf-8", errors="replace")


def parse_vpk_index(path: Path) -> dict:
    """Parse VPK v1/v2 directory tree."""
    entries: list[dict] = []
    with open(path, "rb") as f:
        hdr = f.read(12)
        if len(hdr) < 12:
            raise ValueError("File too small to be a VPK")
        sig, ver, tree_size = struct.unpack("<III", hdr)
        if sig != 0x55AA1234:
            raise ValueError(f"Bad VPK signature: {hex(sig)}")
        if ver == 2:
            f.read(16)
            tree_end = 28 + tree_size
        elif ver == 1:
            tree_end = 12 + tree_size
        else:
            raise ValueError(f"Unsupported VPK version: {ver}")

        while f.tell() < tree_end:
            ext = _read_cstring(f)
            if ext == "":
                break
            while True:
                dirpath = _read_cstring(f)
                if dirpath == "":
                    break
                while True:
                    fname = _read_cstring(f)
                    if fname == "":
                        break
                    crc, pb, ai, off, ln, _term = struct.unpack("<IHHIIH", f.read(18))
                    pp = f.tell()
                    if pb:
                        f.seek(pb, 1)
                    rel = ("" if dirpath == " " else dirpath + "/") + fname + ("" if ext == " " else "." + ext)
                    entries.append({
                        "rel": rel,
                        "low": rel.lower(),
                        "crc": crc,
                        "preload_pos": pp,
                        "preload_bytes": pb,
                        "archive_idx": ai,
                        "data_offset": tree_end + off,
                        "data_len": ln,
                        "size": pb + ln,
                    })
    return {"version": ver, "tree_end": tree_end, "entries": entries}


def verify_vpk_crc(path: Path) -> int:
    """Verify CRC32 checksum of every entry in a single-file VPK archive."""
    idx = parse_vpk_index(path)
    entries = idx["entries"]
    with open(path, "rb") as f:
        for e in entries:
            if e["archive_idx"] != 0x7FFF:
                continue
            buf = bytearray()
            if e["preload_bytes"]:
                f.seek(e["preload_pos"])
                buf.extend(f.read(e["preload_bytes"]))
            if e["data_len"]:
                f.seek(e["data_offset"])
                buf.extend(f.read(e["data_len"]))
            actual = zlib.crc32(buf) & 0xFFFFFFFF
            if actual != e["crc"]:
                raise AssertionError(
                    f"CRC32 mismatch for {e['rel']}: expected {e['crc']:#010x}, got {actual:#010x}"
                )
    return len(entries)


def validate_keyvalues(txt: str) -> list[str]:
    """Validate Valve KeyValues (addoninfo.txt) quote and brace balance."""
    issues: list[str] = []
    in_q = False
    braces = 0
    i, n = 0, len(txt)
    while i < n:
        ch = txt[i]
        if ch == '"':
            in_q = not in_q
        elif not in_q and ch == "/" and i + 1 < n and txt[i + 1] == "/":
            while i < n and txt[i] != "\n":
                i += 1
        elif not in_q:
            if ch == "{":
                braces += 1
            elif ch == "}":
                braces -= 1
        i += 1
    if in_q:
        issues.append("Unclosed quote in addoninfo.txt")
    if braces != 0:
        issues.append(f"Unbalanced braces in addoninfo.txt (balance={braces})")
    return issues


def write_vpk_v1(files_dict: dict[str, bytes], out_path: Path) -> None:
    """Write a spec-compliant Valve VPK v1 single-file archive."""
    tree: dict[str, dict[str, list[tuple[str, bytes]]]] = defaultdict(lambda: defaultdict(list))
    for rel, data in sorted(files_dict.items()):
        rel_norm = rel.replace("\\", "/").lstrip("/")
        if "/" in rel_norm:
            dirpath, base = rel_norm.rsplit("/", 1)
        else:
            dirpath, base = " ", rel_norm
        if "." in base:
            stem, ext = base.rsplit(".", 1)
        else:
            stem, ext = base, " "
        tree[ext][dirpath].append((stem, data))

    tree_buf = bytearray()
    chunks: list[bytes] = []
    offset = 0
    for ext in sorted(tree.keys()):
        tree_buf.extend(ext.encode("utf-8") + b"\x00")
        for dirpath in sorted(tree[ext].keys()):
            tree_buf.extend(dirpath.encode("utf-8") + b"\x00")
            for stem, data in sorted(tree[ext][dirpath], key=lambda x: x[0]):
                tree_buf.extend(stem.encode("utf-8") + b"\x00")
                crc = zlib.crc32(data) & 0xFFFFFFFF
                tree_buf.extend(struct.pack("<IHHIIH", crc, 0, 0x7FFF, offset, len(data), 0xFFFF))
                chunks.append(data)
                offset += len(data)
            tree_buf.append(0)
        tree_buf.append(0)
    tree_buf.append(0)

    header = struct.pack("<III", 0x55AA1234, 1, len(tree_buf))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    tmp = out_path.with_suffix(out_path.suffix + ".tmp")
    with open(tmp, "wb") as f:
        f.write(header)
        f.write(tree_buf)
        for c in chunks:
            f.write(c)
    os.replace(tmp, out_path)

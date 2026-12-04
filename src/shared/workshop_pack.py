"""Shared standalone VPK packaging, Squirrel 2.2 linter, and loader generator."""
from __future__ import annotations

from collections.abc import Sequence
import re
import shutil
from pathlib import Path

from vpk_writer import parse_vpk_index, validate_keyvalues, verify_vpk_crc, write_vpk_v1


def _normalize_modules(modules: str | Sequence[str]) -> list[str]:
    if isinstance(modules, str):
        return [modules]
    return [str(m) for m in modules]


def _build_loader_nut(banner: str, tag: str, modules: list[str]) -> bytes:
    mod_lines = "\n".join(f'\t"{m}",' for m in modules)
    return (
        f"// {banner}\n"
        "local mods = [\n"
        f"{mod_lines}\n"
        "];\n"
        "foreach (modName in mods)\n"
        "{\n"
        "\ttry\n"
        "\t{\n"
        "\t\tIncludeScript(modName, getroottable());\n"
        "\t}\n"
        "\tcatch (e)\n"
        "\t{\n"
        f'\t\tprintl("[{tag}] Load failed (" + modName + "): " + e);\n'
        "\t}\n"
        "}\n"
    ).encode("utf-8")


def make_standalone_loader_entries(
    module_names: str | Sequence[str],
    label: str,
    *,
    mode_modules: str | Sequence[str] | None = None,
    include_scriptedmode: bool = True,
) -> dict[str, bytes]:
    """Generate standalone `director_base_addon.nut` (and optionally `scriptedmode_addon.nut`)."""
    safe_label = re.sub(r"[^A-Za-z0-9_]", "", label) or "WorkshopMod"
    dir_mods = _normalize_modules(module_names)
    entries: dict[str, bytes] = {
        "scripts/vscripts/director_base_addon.nut": _build_loader_nut(
            f"Standalone Steam Workshop entrypoint ({safe_label})",
            f"{safe_label}/Director",
            dir_mods,
        ),
    }
    if include_scriptedmode:
        m_mods = _normalize_modules(mode_modules) if mode_modules is not None else dir_mods
        entries["scripts/vscripts/scriptedmode_addon.nut"] = _build_loader_nut(
            f"Standalone Steam Workshop scriptedmode entrypoint ({safe_label})",
            f"{safe_label}/Mode",
            m_mods,
        )
    return entries


def check_squirrel_syntax_basic(source_text: str, *, allow_backslash: bool = False) -> None:
    """Validate bracket/quote/comment balance, Squirrel 2.2 syntax, and backslash policy."""
    if source_text.startswith("\ufeff"):
        raise AssertionError("Unexpected UTF-8 BOM in Squirrel source")
    unreplaced = re.findall(r"__[A-Z0-9_]+__", source_text)
    if unreplaced:
        raise AssertionError(f"Unreplaced template token(s): {unreplaced}")
    if not allow_backslash and "\\" in source_text:
        raise AssertionError("Unexpected backslash found in Squirrel source")

    i, n = 0, len(source_text)
    stk: list[tuple[str, int]] = []
    in_str, in_cmt, in_blk_cmt = False, False, False
    code_chars: list[str] = []
    pairs = {"{": "}", "(": ")", "[": "]"}
    closing = set(pairs.values())
    while i < n:
        c = source_text[i]
        if in_cmt:
            if c == "\n":
                in_cmt = False
                code_chars.append(c)
        elif in_blk_cmt:
            if source_text[i : i + 2] == "*/":
                in_blk_cmt = False
                i += 1
            elif c == "\n":
                code_chars.append(c)
        elif in_str:
            if c == "\\" and i + 1 < n:
                i += 1
            elif c == '"':
                in_str = False
        else:
            if source_text[i : i + 2] == "//":
                in_cmt = True
                i += 1
            elif source_text[i : i + 2] == "/*":
                in_blk_cmt = True
                i += 1
            elif c == '"':
                in_str = True
                code_chars.append(" ")
            elif c in pairs:
                stk.append((c, i))
                code_chars.append(c)
            elif c in closing:
                if not stk or pairs[stk[-1][0]] != c:
                    raise AssertionError(f"Bracket mismatch at offset {i}: {c}")
                stk.pop()
                code_chars.append(c)
            else:
                code_chars.append(c)
        i += 1
    if stk or in_str or in_blk_cmt:
        raise AssertionError(f"Unclosed Squirrel token: stack={stk}, in_str={in_str}, in_blk_cmt={in_blk_cmt}")

    code_only = "".join(code_chars)
    s3_captures = re.findall(r"\bfunction\s*(?:[A-Za-z_][A-Za-z0-9_]*\s*)?\([^)]*\)\s*:\s*\(", code_only)
    if s3_captures:
        raise AssertionError(f"Squirrel 3 capture syntax ': (...)' is unsupported in L4D2 Squirrel 2.2: {s3_captures}")


def build_workshop_vpk(
    vpk_name: str,
    dist_dir: Path,
    staging_dir: Path,
    entries: dict[str, bytes],
) -> Path:
    """Write unpacked `staging_dir/`, pack `dist_dir/<vpk_name>`, validate addoninfo & CRC32."""
    norm_map = {k.lower(): k for k in entries}
    if "addoninfo.txt" not in norm_map:
        raise ValueError("Workshop VPK must include addoninfo.txt")

    addoninfo_txt = entries[norm_map["addoninfo.txt"]].decode("utf-8", errors="replace")
    kv_issues = validate_keyvalues(addoninfo_txt)
    if kv_issues:
        raise AssertionError(f"Invalid addoninfo.txt: {kv_issues}")

    if staging_dir.exists():
        shutil.rmtree(staging_dir)
    for rel, data in entries.items():
        p = staging_dir / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)

    dist_dir.mkdir(parents=True, exist_ok=True)
    out_vpk = dist_dir / vpk_name
    write_vpk_v1(entries, out_vpk)

    n_crc = verify_vpk_crc(out_vpk)
    idx = parse_vpk_index(out_vpk)
    if len(idx.get("entries", [])) != len(entries) or n_crc != len(entries):
        raise AssertionError(
            f"VPK count mismatch: expected {len(entries)}, indexed {len(idx.get('entries', []))}, crc {n_crc}"
        )

    print(f"[Build] Packed {out_vpk} | {out_vpk.stat().st_size:,} bytes | {n_crc} entries | CRC32 OK")
    return out_vpk

"""Build standalone 2-in-1 Steam Workshop release for 3D Damage, Kill HUD & Hitmarkers.

Combines:
  - `workbench/projects/dmg_hud/build_dmg_hud_vpk.py` (3D damage + 3-tier skulls + HP rings + 120Hz triple-skull HUD)
  - `workbench/projects/hitmarker/build_hitmarker_vpk.py` (3-tier 120Hz fluid hitmarkers + AI tactical SFX)

Produces:
  - `workshop_releases/damage_kill_hud/dist/Damage_Kill_HUD_Hitmarker_Workshop_<ver>.vpk`
  - `workshop_releases/damage_kill_hud/preview.jpg` (512x512 fallback cover + `addonimage.jpg`)
  - `workshop_releases/damage_kill_hud/update_gif.vdf` (SteamCMD template for <1MB GIF cover)
  - `workshop_releases/damage_kill_hud/staging/` (unpacked inspection mirror)
"""
from __future__ import annotations

import io
import struct
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RELEASE_DIR = Path(__file__).resolve().parent
SRC_ROOT = RELEASE_DIR.parent
REPO_ROOT = SRC_ROOT.parent

sys.path.insert(0, str(SRC_ROOT / "shared"))
sys.path.insert(0, str(SRC_ROOT / "dmg_hud"))
sys.path.insert(0, str(SRC_ROOT / "hitmarker"))

import build_dmg_hud_vpk as dmg_src  # noqa: E402
import build_hitmarker_vpk as hm_src  # noqa: E402
from workshop_pack import (  # noqa: E402
    build_workshop_vpk,
    check_squirrel_syntax_basic,
    make_standalone_loader_entries,
)

OUT_VPK_NAME_PREFIX = "Damage_Kill_HUD_Hitmarker_Workshop"
RELEASE_VERSION_NUM = "0.0.4"
RELEASE_VERSION_TAG = f"v{RELEASE_VERSION_NUM}"
OUT_VPK_NAME = f"{OUT_VPK_NAME_PREFIX}_{RELEASE_VERSION_TAG}.vpk"
YOUTUBE_URL = "https://youtu.be/IZUYw4plrf8"
PUBLISHED_FILE_ID = "3849650006"
DIST_DIR = REPO_ROOT / "dist"
STAGING_DIR = REPO_ROOT / "staging" / "main_pack"
PREVIEW_OUT = REPO_ROOT / "assets_preview" / "main_pack_preview.jpg"
VSCRIPTS_READABLE_DIR = REPO_ROOT / "vscripts_readable"


def _load_ui_font(size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for candidate in (dmg_src.FONT_PATH, dmg_src.FALLBACK_FONT_PATH):
        if candidate.is_file():
            return ImageFont.truetype(str(candidate), size)
    return ImageFont.load_default()


def _tint_glyph(im: Image.Image, rgb: tuple[int, int, int]) -> Image.Image:
    r, g, b, a = im.split()
    return Image.merge(
        "RGBA",
        (
            Image.eval(r, lambda v: (v * rgb[0]) // 255),
            Image.eval(g, lambda v: (v * rgb[1]) // 255),
            Image.eval(b, lambda v: (v * rgb[2]) // 255),
            a,
        ),
    )


def _merge_disjoint(dst: dict[str, bytes], src: dict[str, bytes], label: str) -> None:
    overlap = sorted(set(dst.keys()) & set(src.keys()))
    if overlap:
        raise AssertionError(f"Asset path collision in {label}: {overlap}")
    dst.update(src)


def build_preview_jpg(
    all_frames: dict[str, dict[str, Image.Image]],
    all_advances: dict[str, dict[str, float]],
    all_rings: dict[str, list[Image.Image]],
) -> bytes:
    """Render a 512x512 Steam Workshop cover & addonimage.jpg using real built glyphs, skulls, rings & hitmarkers."""
    w, h = 512, 512
    canvas = Image.new("RGBA", (w, h), (18, 22, 29, 255))
    draw = ImageDraw.Draw(canvas)

    for y in range(h):
        t = abs(y - h * 0.46) / (h * 0.54)
        tone = int(34 - 14 * min(1.0, t))
        draw.line([(0, y), (w, y)], fill=(tone - 2, tone + 2, tone + 9, 255))
    for gx in range(32, w, 48):
        draw.line([(gx, 72), (gx, h - 88)], fill=(36, 43, 54, 255), width=1)
    for gy in range(88, h - 88, 48):
        draw.line([(20, gy), (w - 20, gy)], fill=(36, 43, 54, 255), width=1)

    def draw_word(
        style: str,
        text: str,
        rgb: tuple[int, int, int] | list[tuple[int, int, int]],
        cx: int,
        cy: int,
        scale: float,
    ) -> None:
        advs = all_advances[style]
        frames = all_frames[style]
        glyph_px = int(round(64 * scale))
        tot_w = sum(advs[ch] * glyph_px for ch in text)
        cur = cx - 0.5 * tot_w
        per_char = isinstance(rgb, list)
        for idx, ch in enumerate(text):
            adv = advs[ch] * glyph_px
            col = rgb[idx] if per_char else rgb
            tile = _tint_glyph(frames[ch], col).resize((glyph_px, glyph_px), Image.Resampling.LANCZOS)
            px = int(round(cur + 0.5 * adv - 0.5 * glyph_px))
            py = int(round(cy - 0.5 * glyph_px))
            canvas.alpha_composite(tile, (px, py))
            cur += adv

    def draw_ring(style: str, step: int, rgb: tuple[int, int, int], cx: int, cy: int, scale: float) -> None:
        ring_px = int(round(64 * scale))
        tile = _tint_glyph(all_rings[style][step], rgb).resize((ring_px, ring_px), Image.Resampling.LANCZOS)
        canvas.alpha_composite(tile, (cx - ring_px // 2, cy - ring_px // 2))

    def draw_hitmarker(kind: str, cx: int, cy: int, target_px: int) -> None:
        raw_hm = hm_src.render_frame_rgba(0.16, kind)
        bbox = raw_hm.getbbox()
        cropped = raw_hm.crop(bbox) if bbox else raw_hm
        cw, ch = cropped.size
        scale = target_px / float(max(cw, ch))
        nw, nh = max(1, round(cw * scale)), max(1, round(ch * scale))
        hm_tile = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
        canvas.alpha_composite(hm_tile, (cx - nw // 2, cy - nh // 2))

    f_title = _load_ui_font(26)
    f_sub = _load_ui_font(13)
    f_hud = _load_ui_font(19)
    f_tag = _load_ui_font(13)
    f_foot = _load_ui_font(13)

    # Header banner
    draw.rectangle([(0, 0), (w, 72)], fill=(14, 17, 23, 255))
    draw.line([(0, 72), (w, 72)], fill=(255, 196, 68, 255), width=2)
    draw.text((w // 2, 25), "3D DAMAGE · KILLS · HITMARKERS", font=f_title, fill=(248, 250, 252, 255), anchor="mm")
    draw.text(
        (w // 2, 52),
        f"White Hit | Red HS | 3-Skull HUD | HP Ring | 120Hz Hitmarker ({RELEASE_VERSION_TAG})",
        font=f_sub,
        fill=(255, 210, 96, 255),
        anchor="mm",
    )

    # Column 1: Normal white hit + White Hitmarker X + Green Common Kill
    draw_hitmarker("body", 90, 122, 42)
    draw_word("light", "-34", (252, 253, 255), 90, 182, 1.08)
    draw_word("light", "k+1", (104, 255, 156), 90, 238, 0.88)
    draw.text((90, 272), "COMMON / BODY", font=f_tag, fill=(176, 230, 196, 255), anchor="mm")

    # Column 2: Red Headshot + Red Hitmarker X + Yellow SI Kill + HP Ring
    draw_hitmarker("head", 256, 122, 46)
    draw_word("light", "-132", (255, 108, 118), 256, 182, 1.12)
    draw_word("light", "k+1", (255, 224, 92), 220, 238, 0.86)
    draw_ring("light", 14, (255, 194, 64), 300, 238, 0.88)
    draw.text((256, 272), "HEADSHOT / SI", font=f_tag, fill=(255, 218, 146, 255), anchor="mm")

    # Column 3: Boss Kill + Gold Double Hitmarker X + Pink Boss Skull + Low HP Ring
    draw_hitmarker("sikill", 422, 122, 54)
    draw_word("light", "-320", (252, 253, 255), 422, 182, 1.08)
    draw_word("light", "k+1", (233, 155, 155), 386, 238, 0.86)
    draw_ring("light", 5, (255, 124, 46), 466, 238, 0.88)
    draw.text((422, 272), "BOSS / SI KILL", font=f_tag, fill=(248, 182, 196, 255), anchor="mm")

    # Persistent 120Hz Triple-Skull Counter HUD mockup pill
    draw.rounded_rectangle([(86, 294), (w - 86, 338)], radius=10, fill=(14, 18, 25, 230), outline=(88, 200, 142, 160), width=1)
    hud_items = [
        ((104, 255, 156), "83", 148),
        ((255, 224, 92), "2", 258),
        ((233, 155, 155), "1", 360),
    ]
    for col, txt, hx in hud_items:
        sk = _tint_glyph(all_frames["light"]["k"], col).resize((30, 30), Image.Resampling.LANCZOS)
        canvas.alpha_composite(sk, (hx - 28, 301))
        draw.text((hx + 8, 316), txt, font=f_hud, fill=(*col, 255), anchor="lm")

    # 3 Outline Presets strip
    draw.rectangle([(24, 352), (w - 24, 434)], fill=(17, 21, 28, 235), outline=(64, 75, 92, 255), width=1)
    styles_row = [("light", "LIGHT (Default)"), ("bold", "BOLD"), ("none", "NONE")]
    for idx, (st_key, st_label) in enumerate(styles_row):
        bx = 104 + idx * 152
        draw_word(st_key, "k+1", (255, 224, 92), bx - 24, 384, 0.70)
        draw_ring(st_key, 13, (255, 194, 64), bx + 40, 384, 0.78)
        draw.text((bx, 419), st_label, font=f_tag, fill=(196, 206, 222, 255), anchor="mm")

    # Footer command bar
    draw.rectangle([(0, h - 64), (w, h)], fill=(14, 17, 23, 255))
    draw.text(
        (w // 2, h - 42),
        "!dh / !dmghud (Menu)  |  !dmgtest  |  !hmtest  |  Zero hudlayout Conflict",
        font=f_foot,
        fill=(148, 226, 255, 255),
        anchor="mm",
    )
    draw.text(
        (w // 2, h - 19),
        "Singleplayer & Local Host Only (All co-op players must subscribe)",
        font=f_foot,
        fill=(166, 176, 192, 255),
        anchor="mm",
    )

    buf = io.BytesIO()
    canvas.convert("RGB").save(buf, format="JPEG", quality=93, optimize=True)
    return buf.getvalue()


def build_workshop_addoninfo_txt() -> bytes:
    text = f'''"AddonInfo"
{{
\taddonSteamAppID\t\t550
\taddontitle\t\t"3D Damage, Kill HUD & Hitmarkers ({RELEASE_VERSION_TAG})"
\taddonversion\t\t"{RELEASE_VERSION_NUM}"
\taddonauthor\t\t"GVH"
\taddonURL0\t\t"{YOUTUBE_URL}"
\taddonContent_Script\t1
\taddonContent_Sound\t1
\taddonDescription\t"2-in-1 120Hz Combat HUD: 3D floating damage (white hit / red headshot), 3-tier skull +1 kill combo & persistent triple-skull counter (Green Common / Yellow SI / Pink Tank-Witch), circular SI/Boss HP ring, plus 3-tier MW19-style hitmarker X & custom tactical SFX. Zero hudlayout.res override (compatible with B4BHUD 2.0 & CSGO HUD). Singleplayer & Local Host only; co-op teammates must subscribe. Chat: !dh or !dmghud (settings menu)."
}}
'''
    return text.encode("utf-8")


def export_readable_vscripts(entries: dict[str, bytes]) -> None:
    VSCRIPTS_READABLE_DIR.mkdir(parents=True, exist_ok=True)
    written: set[str] = set()
    for rel, data in entries.items():
        if rel.startswith("scripts/vscripts/") and rel.endswith(".nut"):
            fname = Path(rel).name
            (VSCRIPTS_READABLE_DIR / fname).write_bytes(data)
            written.add(fname)
    for stale in VSCRIPTS_READABLE_DIR.glob("*.nut"):
        if stale.name not in written:
            stale.unlink()


def main() -> int:
    all_frames, all_advances = dmg_src.render_all_style_frames()
    all_rings = dmg_src.render_all_style_rings()

    dmg_nut_bytes = dmg_src.build_vscript_nut(all_advances)
    check_squirrel_syntax_basic(dmg_nut_bytes.decode("utf-8"), allow_backslash=False)

    hm_entries = hm_src.build_shared_asset_entries(
        include_hudlayout=False,
        use_elem00_combined=True,
        include_soundmixers=False,
        use_vanilla_loud_mix=True,
    )
    check_squirrel_syntax_basic(hm_entries["scripts/vscripts/aaa_hitmarker.nut"].decode("utf-8"), allow_backslash=False)

    # Host the combined 91-frame 3-tier Hitmarker on `Elem11Im` (`HUD_SCORE_1`, slot 11 — unused by
    # single-box HUDs on slot 0 AND unused across all 3 layout modes of LinGe HUD on slots 0..4/12..14).
    # Load strictly via `director_base_addon.nut` (no `scriptedmode_addon.nut`) so we never run
    # prematurely before ScriptMode_Init / L4D2Lxc_HOOKS (ADS) / VSLib (LinGe / Admin System).
    loader_entries = make_standalone_loader_entries(
        ["aaa_hitmarker", "aaa_dmg_hud"],
        "DamageHitmarkerHUD",
        include_scriptedmode=False,
    )
    for code_bytes in loader_entries.values():
        check_squirrel_syntax_basic(code_bytes.decode("utf-8"), allow_backslash=False)

    preview_bytes = build_preview_jpg(all_frames, all_advances, all_rings)
    PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
    PREVIEW_OUT.write_bytes(preview_bytes)

    entries: dict[str, bytes] = {
        "addoninfo.txt": build_workshop_addoninfo_txt(),
        "addonimage.jpg": preview_bytes,
        "scripts/vscripts/aaa_dmg_hud.nut": dmg_nut_bytes,
    }
    _merge_disjoint(entries, loader_entries, "standalone_loader")
    _merge_disjoint(
        entries,
        dmg_src.build_shared_asset_entries(all_frames, all_rings, include_elem00_hitmarker=True),
        "dmg_hud",
    )
    _merge_disjoint(entries, hm_entries, "hitmarker")

    assert not any(k.lower().startswith("scripts/hudlayout") for k in entries), (
        "Workshop release must not override scripts/hudlayout.res"
    )
    assert not any(k.lower() == "scripts/soundmixers.txt" for k in entries), (
        "Workshop release must not override scripts/soundmixers.txt"
    )
    assert "scripts/vscripts/scriptedmode_addon.nut" not in entries, (
        "Workshop release must not include scriptedmode_addon.nut (prevents pre-ScriptMode_Init hook clashes)"
    )
    hsm_text = entries["resource/ui/hud/hudscriptedmode.res"].decode("utf-8")
    assert '"aaa_dmg_hud/hitmarker_anim"' in hsm_text, "Missing hitmarker_anim in hudscriptedmode.res"
    assert '"fgcolor_override"\t"0 0 0 0"' not in hsm_text, (
        "ElemXXData must keep readable vanilla text color so external HUDs (e.g. LinGe HUD) remain visible"
    )
    # Verify Slot 0 (Elem00) stays untouched vanilla and Slot 11 (Elem11Im) hosts Hitmarker X
    idx_e00 = hsm_text.index('"Elem00Im"')
    idx_e01 = hsm_text.index('"Elem01Data"', idx_e00)
    idx_e11 = hsm_text.index('"Elem11Im"')
    assert "ScalablePanel_bgBlack50_outlineGrey" in hsm_text[idx_e00:idx_e01], "Elem00 must stay vanilla free!"
    assert "aaa_dmg_hud/hitmarker_anim" in hsm_text[idx_e11 : idx_e11 + 400], "Elem11Im must host hitmarker_anim!"
    assert "materials/vgui/aaa_dmg_hud/hitmarker_anim.vtf" in entries
    assert "materials/vgui/aaa_dmg_hud/hitmarker_anim.vmt" in entries
    # Verify every packaged VTF is a valid v7.2 DXT5 (BC3) texture with exact byte length
    for path_key, blob in entries.items():
        if path_key.lower().endswith(".vtf"):
            assert len(blob) >= 80 and blob[:4] == b"VTF\x00", f"Invalid VTF header: {path_key}"
            v1, v2, hsz, vw, vh, vflags, vframes, _ = struct.unpack_from("<IIIHHIHH", blob, 4)
            vfmt = struct.unpack_from("<I", blob, 52)[0]
            expected_len = 80 + vframes * (vw // 4) * (vh // 4) * 16
            assert (v1, v2, hsz, vfmt) == (7, 2, 80, 15), f"Unexpected VTF meta for {path_key}: {(v1, v2, hsz, vfmt)}"
            assert len(blob) == expected_len, f"VTF length mismatch for {path_key}: {len(blob)} != {expected_len}"

    build_workshop_vpk(OUT_VPK_NAME, DIST_DIR, STAGING_DIR, entries)
    export_readable_vscripts(entries)
    print(f"[MainPack] Preview saved: {PREVIEW_OUT} ({len(preview_bytes):,} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

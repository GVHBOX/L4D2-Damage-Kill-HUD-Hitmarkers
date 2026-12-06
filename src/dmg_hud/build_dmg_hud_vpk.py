"""Build [Script_Local]_Damage_Kill_HUD_VScript.vpk (v0.5.0).

Pure VPK + VScript real damage calculation + rolling kill combo (+1 -> +2 -> +3)
using 3D world-space multi-color `env_sprite` floating numbers ("飘字") plus a
120Hz GPU-driven 13-slot triple-skull persistent counter HUD (`Elem02..Elem14`).

Architecture notes:
  1. 3D floating popups use per-glyph / per-ring Sprite VMTs switched via `ent.SetModel()`,
     using `SetOrigin()` only on Tick 0 for clean `EF_NOINTERP` snap and `SetLocalOrigin()` on Tick 1+
     so client-side `CInterpolatedVar` Hermite interpolation runs at full display FPS on 30–100 Tick.
  2. Persistent bottom triple-skull counter (`[绿💀 CI]  [黄💀 SI]  [粉💀 BOSS]`)
     renders all 3 skulls (Green Common, Yellow SI, Pink Tank/Witch) and individual digits
     (`ciKills` 0..9999, `siKills` 0..999, `hiKills` 0..999) as proportional 1:1
     equal-height `ImagePanel`s driven at 120 FPS by `UnlitGeneric` material proxies
     (`CurrentTime` + client ConVars `cl_ideal_spec_mode` & `dsp_player`).
"""

from __future__ import annotations

import io
import math
import re
import shutil
import struct
import subprocess
import sys
import wave
import xml.etree.ElementTree as ET
from pathlib import Path

import numpy as np
from numpy.fft import irfft2, rfft2
from PIL import Image, ImageDraw, ImageFont
from scipy.signal import butter, filtfilt

MODULE_DIR = Path(__file__).resolve().parent
_SHARED_DIR = MODULE_DIR.parent / "shared"
if _SHARED_DIR.is_dir() and str(_SHARED_DIR) not in sys.path:
    sys.path.insert(0, str(_SHARED_DIR))

from vtf_dxt5 import encode_vtf_dxt5  # noqa: E402

VERSION_NUM = "0.6.0"
VERSION_TAG = f"v{VERSION_NUM}"
VPK_NAME = "[Script_Local]_Damage_Kill_HUD_VScript.vpk"
DEV_DIR = MODULE_DIR / "dev_files"
ASSETS_DIR = MODULE_DIR / "assets"
SKULL_SVG_PATH = ASSETS_DIR / "skull.svg"
HUD_RES_TEMPLATE_PATH = ASSETS_DIR / "hudscriptedmode_stock.res"

HUD_SKULL_COLORS: dict[str, tuple[int, int, int]] = {
    "skull_green_anim": (104, 255, 156),
    "skull_yellow_anim": (255, 224, 92),
    "skull_pink_anim": (233, 155, 155),
}
HUD_SKULL_SZ = 128
HUD_DIGIT_SZ = 64
HUD_CI_FRAMES = 36
HUD_SI_FRAMES = 44
HUD_HI_FRAMES = 44
HUD_DIGIT_SLICE_FRAMES = 31
HUD_VMT_FPS = 120
HUD_CI_DIGIT_FPS = 102
HUD_SI_DIGIT_FPS = 84
HUD_HI_DIGIT_FPS = 84
HUD_BOX_VGUI = 25.0
HUD_REST_HEIGHT_FRAC = 26.0 / 64.0   # 52/128 == 26/64 -> exact 1:1 resting cap height (~23px @ 1080p)
HUD_REST_CENTERY_FRAC = 42.0 / 64.0  # 84/128 == 42/64 -> exact vertical midline alignment
HUD_CVAR_PACKED = "cl_ideal_spec_mode"  # FCVAR_SERVER_CAN_EXECUTE | [4.0, 6.0] float -> exact ci (0..9999 @ 1e-4)
HUD_CVAR_PACKED_2 = "dsp_player"        # FCVAR_SERVER_CAN_EXECUTE | [0.0, 0.999999] fractional -> m_nValue==0 (zero audio DSP!) & exact (hi, si)
HUD_CI_MAX = 9999
HUD_SI_MAX = 999
HUD_HI_MAX = 999
UI_SFX_VOL_TIERS: tuple[tuple[int, float], ...] = (
    (100, 0.0),
    (75, -3.5),
    (50, -7.5),
    (25, -13.0),
)
BAHN_FONT_PATH = Path(r"C:\Windows\Fonts\bahnschrift.ttf")

SPRITE_W = 64
SPRITE_H = 64
RING_STEPS = 20
RING_PREFIXES: dict[str, str] = {
    "light": "rl",
    "bold": "rb",
    "none": "rn",
}
GLYPH_CHARS: list[tuple[str, str]] = [
    ("0", "0"),
    ("1", "1"),
    ("2", "2"),
    ("3", "3"),
    ("4", "4"),
    ("5", "5"),
    ("6", "6"),
    ("7", "7"),
    ("8", "8"),
    ("9", "9"),
    ("-", "m"),
    ("+", "p"),
    ("k", "k"),
]
MINI_GLYPH_CHARS: list[tuple[str, str]] = [
    ("0", "0"),
    ("1", "1"),
    ("2", "2"),
    ("3", "3"),
    ("4", "4"),
    ("5", "5"),
    ("6", "6"),
    ("7", "7"),
    ("8", "8"),
    ("9", "9"),
    ("-", "m"),
    ("+", "p"),
    ("k", "k"),
]
MINI_GLYPH_SCALE = 0.68
MICRO_SPRITE_W = 32
MICRO_SPRITE_H = 32
OUTLINE_STYLES: dict[str, dict[str, float | int | str]] = {
    "light": {"prefix": "gl", "stroke": 9, "stroke_alpha": 225, "shadow_dy": 6, "shadow_alpha": 130, "overlap": 2.0},
    "bold": {"prefix": "gb", "stroke": 20, "stroke_alpha": 250, "shadow_dy": 9, "shadow_alpha": 185, "overlap": 4.5},
    "none": {"prefix": "gn", "stroke": 0, "stroke_alpha": 0, "shadow_dy": 7, "shadow_alpha": 155, "overlap": 0.5},
}
FONT_PATH = Path(r"C:\Windows\Fonts\segoeuib.ttf")
FALLBACK_FONT_PATH = Path(r"C:\Windows\Fonts\arialbd.ttf")


def _eval_cubic_bezier(p0: np.ndarray, p1: np.ndarray, p2: np.ndarray, p3: np.ndarray, steps: int = 32) -> list[tuple[float, float]]:
    t = np.linspace(0.0, 1.0, steps + 1)[1:, None]
    omt = 1.0 - t
    pts = (omt ** 3) * p0 + 3 * (omt ** 2) * t * p1 + 3 * omt * (t ** 2) * p2 + (t ** 3) * p3
    return [(float(x), float(y)) for x, y in pts]


def _parse_svg_path_points(d_str: str) -> list[tuple[float, float]]:
    tokens = re.findall(r"[MmLlCcZz]|[-+]?[0-9]*\.?[0-9]+", d_str)
    pts: list[tuple[float, float]] = []
    idx = 0
    cmd: str | None = None
    cur = np.array([0.0, 0.0])
    start = np.array([0.0, 0.0])
    while idx < len(tokens):
        tok = tokens[idx]
        if tok.isalpha():
            cmd = tok
            idx += 1
            if cmd in ("Z", "z"):
                pts.append((float(start[0]), float(start[1])))
                cur = start.copy()
            continue
        if cmd == "M":
            cur = np.array([float(tokens[idx]), float(tokens[idx + 1])])
            start = cur.copy()
            pts.append((float(cur[0]), float(cur[1])))
            idx += 2
            cmd = "L"
        elif cmd == "L":
            cur = np.array([float(tokens[idx]), float(tokens[idx + 1])])
            pts.append((float(cur[0]), float(cur[1])))
            idx += 2
        elif cmd == "C":
            p1 = np.array([float(tokens[idx]), float(tokens[idx + 1])])
            p2 = np.array([float(tokens[idx + 2]), float(tokens[idx + 3])])
            p3 = np.array([float(tokens[idx + 4]), float(tokens[idx + 5])])
            pts.extend(_eval_cubic_bezier(cur, p1, p2, p3))
            cur = p3
            idx += 6
        else:
            raise ValueError(f"Unsupported SVG path command: {cmd}")
    return pts


def _rasterize_skull_masks(
    svg_path: Path, ss_svg: int = 1024, zoom: float = 1.0
) -> tuple[Image.Image, Image.Image]:
    """Rasterize `assets/skull.svg` silhouette and eye/nose/teeth cutout masks."""
    root = ET.parse(svg_path).getroot()
    vb = [float(x) for x in root.attrib["viewBox"].split()]
    scale = (float(ss_svg) / vb[2]) * zoom
    off = 0.5 * float(ss_svg) * (1.0 - zoom)

    sil_mask = Image.new("L", (ss_svg, ss_svg), 0)
    cut_mask = Image.new("L", (ss_svg, ss_svg), 0)
    d_sil = ImageDraw.Draw(sil_mask)
    d_cut = ImageDraw.Draw(cut_mask)

    for elem in root:
        tag = elem.tag.split("}")[-1]
        fill = elem.attrib.get("fill", "").lower()
        target = d_sil if fill == "#ffffff" else d_cut
        if tag == "path":
            pts = [
                (x * scale + off, y * scale + off)
                for x, y in _parse_svg_path_points(elem.attrib["d"])
            ]
            target.polygon(pts, fill=255)
        elif tag == "rect":
            x = float(elem.attrib["x"]) * scale + off
            y = float(elem.attrib["y"]) * scale + off
            w = float(elem.attrib["width"]) * scale
            h = float(elem.attrib["height"]) * scale
            rx = float(elem.attrib.get("rx", 0.0)) * scale
            target.rounded_rectangle([x, y, x + w, y + h], radius=rx, fill=255)
    return sil_mask, cut_mask


def render_skull_from_svg(
    svg_path: Path,
    scfg: dict[str, float | int | str],
    fill_rgb: tuple[int, int, int] = (255, 255, 255),
    zoom: float = 1.0,
    center_tight: bool = False,
) -> Image.Image:
    """Rasterize `assets/skull.svg` at 1024x1024 and bake outline + shadow to 64x64 RGBA."""
    sil_mask, cut_mask = _rasterize_skull_masks(svg_path, ss_svg=1024, zoom=zoom)

    work_sz = 256
    sil_256 = sil_mask.resize((work_sz, work_sz), Image.Resampling.LANCZOS)
    cut_256 = cut_mask.resize((work_sz, work_sz), Image.Resampling.LANCZOS)

    stroke = int(scfg["stroke"])
    sa = int(scfg["stroke_alpha"])
    sdy = int(scfg["shadow_dy"])
    sha = int(scfg["shadow_alpha"])
    y_off = -max(0, sdy // 3)

    base = Image.new("RGBA", (work_sz, work_sz), (0, 0, 0, 0))
    sil_arr = np.array(sil_256, dtype=np.float32) / 255.0
    shifted = np.roll(sil_arr, shift=y_off, axis=0)
    if y_off < 0:
        shifted[y_off:, :] = 0.0

    def dilate_disk(arr: np.ndarray, rad: float) -> np.ndarray:
        if rad <= 0.5:
            return arr
        k = int(math.ceil(rad))
        ky, kx = np.mgrid[-k : k + 1, -k : k + 1]
        disk = ((kx * kx + ky * ky) <= rad * rad).astype(np.float32)
        pad = np.zeros((work_sz, work_sz), dtype=np.float32)
        pad[: disk.shape[0], : disk.shape[1]] = disk
        pad = np.roll(pad, (-k, -k), axis=(0, 1))
        conv = irfft2(rfft2(arr) * rfft2(pad), s=(work_sz, work_sz))
        return np.clip(conv * 1.15, 0.0, 1.0)

    if sha > 0:
        sh_mask = dilate_disk(shifted, float(stroke) * 0.90)
        sh_roll = np.roll(sh_mask, shift=sdy, axis=0)
        if sdy > 0:
            sh_roll[:sdy, :] = 0.0
        sh_img = Image.new("RGBA", (work_sz, work_sz), (0, 0, 0, 255))
        sh_img.putalpha(Image.fromarray(np.clip(sh_roll * sha, 0, 255).astype(np.uint8)))
        base.alpha_composite(sh_img, (0, 0))

    if stroke > 0:
        ol_mask = dilate_disk(shifted, float(stroke) * 0.90)
        ol_img = Image.new("RGBA", (work_sz, work_sz), (12, 15, 20, 255))
        ol_img.putalpha(Image.fromarray(np.clip(ol_mask * sa, 0, 255).astype(np.uint8)))
        base.alpha_composite(ol_img, (0, 0))

    body = Image.new("RGBA", (work_sz, work_sz), (fill_rgb[0], fill_rgb[1], fill_rgb[2], 255))
    body.putalpha(sil_256)
    cuts = Image.new("RGBA", (work_sz, work_sz), (12, 15, 20, 255))
    cuts.putalpha(cut_256)
    body.alpha_composite(cuts, (0, 0))
    base.alpha_composite(body, (0, y_off))

    if center_tight:
        bbox = base.getbbox()
        if bbox is not None:
            cropped = base.crop(bbox)
            cw, ch = cropped.size
            target_span = round(58.0 * (float(work_sz) / float(SPRITE_W)))
            fit_scale = float(target_span) / float(max(cw, ch))
            nw = max(1, round(cw * fit_scale))
            nh = max(1, round(ch * fit_scale))
            fitted = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
            centered = Image.new("RGBA", (work_sz, work_sz), (0, 0, 0, 0))
            centered.paste(fitted, ((work_sz - nw) // 2, (work_sz - nh) // 2))
            base = centered

    return base.resize((SPRITE_W, SPRITE_H), Image.Resampling.LANCZOS)


def render_all_style_frames() -> tuple[dict[str, dict[str, Image.Image]], dict[str, dict[str, float]]]:
    """Render supersampled RGBA glyphs (`0..9`, `-`, `+`, SVG skull `k`) and advances."""
    ss = 4
    cw, ch = SPRITE_W * ss, SPRITE_H * ss
    font_file = FONT_PATH if FONT_PATH.exists() else FALLBACK_FONT_PATH
    font = ImageFont.truetype(str(font_file), 178)
    mini_font = ImageFont.truetype(str(font_file), round(178 * MINI_GLYPH_SCALE))

    all_frames: dict[str, dict[str, Image.Image]] = {}
    all_advances: dict[str, dict[str, float]] = {}

    for style_name, scfg in OUTLINE_STYLES.items():
        stroke = int(scfg["stroke"])
        stroke_alpha = int(scfg["stroke_alpha"])
        shadow_dy = int(scfg["shadow_dy"])
        shadow_alpha = int(scfg["shadow_alpha"])
        overlap = float(scfg["overlap"])

        frames: dict[str, Image.Image] = {}
        advances: dict[str, float] = {}

        for glyph, _suffix in GLYPH_CHARS:
            if glyph == "k":
                resized = render_skull_from_svg(SKULL_SVG_PATH, scfg)
                frames[glyph] = resized
                bbox = resized.getbbox()
                ink_w = (bbox[2] - bbox[0]) if bbox else 40
                advances[glyph] = round(max(24.0, ink_w - overlap + 3.0) / float(SPRITE_W), 4)
                continue

            canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
            draw = ImageDraw.Draw(canvas)
            cx, cy = cw // 2, ch // 2

            if shadow_alpha > 0:
                sh_stroke = max(2, stroke // 2) if stroke > 0 else 4
                draw.text(
                    (cx, cy + shadow_dy),
                    glyph,
                    font=font,
                    fill=(0, 0, 0, shadow_alpha),
                    anchor="mm",
                    stroke_width=sh_stroke,
                    stroke_fill=(0, 0, 0, shadow_alpha),
                )
            if stroke > 0:
                draw.text(
                    (cx, cy),
                    glyph,
                    font=font,
                    fill=(255, 255, 255, 255),
                    anchor="mm",
                    stroke_width=stroke,
                    stroke_fill=(12, 15, 20, stroke_alpha),
                )
            else:
                draw.text(
                    (cx, cy),
                    glyph,
                    font=font,
                    fill=(255, 255, 255, 255),
                    anchor="mm",
                )

            resized = canvas.resize((SPRITE_W, SPRITE_H), Image.Resampling.LANCZOS)
            frames[glyph] = resized

            bbox = resized.getbbox()
            ink_w = (bbox[2] - bbox[0]) if bbox else 32
            advances[glyph] = round(max(18.0, ink_w - overlap) / float(SPRITE_W), 4)

        # Compact 0.68x mini-glyph set for Style B Hybrid sparks & close-range anti-occlusion (digits, -, +, mini SVG skull)
        m_stroke = max(1, round(stroke * 0.74)) if stroke > 0 else 0
        m_shadow_dy = max(1, round(shadow_dy * 0.75)) if shadow_dy > 0 else 0
        m_overlap = overlap * MINI_GLYPH_SCALE
        mini_scfg = dict(scfg)
        mini_scfg["stroke"] = m_stroke
        mini_scfg["shadow_dy"] = m_shadow_dy
        for glyph, _suffix in MINI_GLYPH_CHARS:
            m_key = f"m{glyph}"
            if glyph == "k":
                m_resized = render_skull_from_svg(SKULL_SVG_PATH, mini_scfg, zoom=MINI_GLYPH_SCALE)
                frames[m_key] = m_resized
                m_bbox = m_resized.getbbox()
                m_ink_w = (m_bbox[2] - m_bbox[0]) if m_bbox else 28
                advances[m_key] = round(max(16.0, m_ink_w - m_overlap + 2.0) / float(SPRITE_W), 4)
                continue
            m_canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
            m_draw = ImageDraw.Draw(m_canvas)
            cx, cy = cw // 2, ch // 2
            if shadow_alpha > 0:
                m_sh_stroke = max(2, m_stroke // 2) if m_stroke > 0 else 3
                m_draw.text(
                    (cx, cy + m_shadow_dy),
                    glyph,
                    font=mini_font,
                    fill=(0, 0, 0, shadow_alpha),
                    anchor="mm",
                    stroke_width=m_sh_stroke,
                    stroke_fill=(0, 0, 0, shadow_alpha),
                )
            if m_stroke > 0:
                m_draw.text(
                    (cx, cy),
                    glyph,
                    font=mini_font,
                    fill=(255, 255, 255, 255),
                    anchor="mm",
                    stroke_width=m_stroke,
                    stroke_fill=(12, 15, 20, stroke_alpha),
                )
            else:
                m_draw.text(
                    (cx, cy),
                    glyph,
                    font=mini_font,
                    fill=(255, 255, 255, 255),
                    anchor="mm",
                )
            m_resized = m_canvas.resize((SPRITE_W, SPRITE_H), Image.Resampling.LANCZOS)
            m_key = f"m{glyph}"
            frames[m_key] = m_resized
            m_bbox = m_resized.getbbox()
            m_ink_w = (m_bbox[2] - m_bbox[0]) if m_bbox else 22
            advances[m_key] = round(max(13.0, m_ink_w - m_overlap) / float(SPRITE_W), 4)

        # Ultra-compact 32x32 (~0.48x world height at 1x scale) micro-glyph set for point-blank / melee range:
        # C_Sprite world width = texture_px * sprite_scale, so 32x32 halves the 64x64 minimum quantized quad (8.03u vs 16.06u).
        u_font = ImageFont.truetype(str(font_file), 170)
        u_stroke = max(1, round(stroke * 0.85)) if stroke > 0 else 0
        u_shadow_dy = max(1, round(shadow_dy * 0.85)) if shadow_dy > 0 else 0
        u_overlap = overlap * 0.50
        u_scfg = dict(scfg)
        u_scfg["stroke"] = u_stroke
        u_scfg["shadow_dy"] = u_shadow_dy
        for glyph, _suffix in MINI_GLYPH_CHARS:
            u_key = f"u{glyph}"
            if glyph == "k":
                u_resized = render_skull_from_svg(SKULL_SVG_PATH, u_scfg, zoom=0.94).resize(
                    (MICRO_SPRITE_W, MICRO_SPRITE_H), Image.Resampling.LANCZOS
                )
                frames[u_key] = u_resized
                u_bbox = u_resized.getbbox()
                u_ink_w = (u_bbox[2] - u_bbox[0]) if u_bbox else 20
                advances[u_key] = round(max(12.0, u_ink_w - u_overlap + 1.5) / float(MICRO_SPRITE_W), 4)
                continue
            u_canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
            u_draw = ImageDraw.Draw(u_canvas)
            cx, cy = cw // 2, ch // 2
            if shadow_alpha > 0:
                u_sh_stroke = max(2, u_stroke // 2) if u_stroke > 0 else 4
                u_draw.text(
                    (cx, cy + u_shadow_dy),
                    glyph,
                    font=u_font,
                    fill=(0, 0, 0, shadow_alpha),
                    anchor="mm",
                    stroke_width=u_sh_stroke,
                    stroke_fill=(0, 0, 0, shadow_alpha),
                )
            if u_stroke > 0:
                u_draw.text(
                    (cx, cy),
                    glyph,
                    font=u_font,
                    fill=(255, 255, 255, 255),
                    anchor="mm",
                    stroke_width=u_stroke,
                    stroke_fill=(12, 15, 20, stroke_alpha),
                )
            else:
                u_draw.text(
                    (cx, cy),
                    glyph,
                    font=u_font,
                    fill=(255, 255, 255, 255),
                    anchor="mm",
                )
            u_resized = u_canvas.resize((MICRO_SPRITE_W, MICRO_SPRITE_H), Image.Resampling.LANCZOS)
            frames[u_key] = u_resized
            u_bbox = u_resized.getbbox()
            u_ink_w = (u_bbox[2] - u_bbox[0]) if u_bbox else 16
            advances[u_key] = round(max(9.0, u_ink_w - u_overlap) / float(MICRO_SPRITE_W), 4)

        all_frames[style_name] = frames
        all_advances[style_name] = advances

    return all_frames, all_advances


def render_single_ring_frame(step: int, scfg: dict[str, float | int | str]) -> Image.Image:
    """Render one anti-aliased circular HP progress ring (step 0..RING_STEPS) with style outline."""
    canvas_sz = 256
    yy, xx = np.mgrid[0:canvas_sz, 0:canvas_sz].astype(np.float32)

    sdy = float(scfg["shadow_dy"])
    sa = float(scfg["stroke_alpha"]) / 255.0
    sha = float(scfg["shadow_alpha"]) / 255.0
    stroke = float(scfg["stroke"])
    cx = 128.0
    cy = 128.0 - sdy * 0.25

    r_out = 84.0
    r_in = 54.0
    r_mid = 0.5 * (r_out + r_in)
    half_w = 0.5 * (r_out - r_in)
    outline_w = stroke * 0.85

    dx = xx - cx
    dy = yy - cy
    rr = np.sqrt(dx * dx + dy * dy)
    d_ring = np.abs(rr - r_mid) - half_w

    out = np.zeros((canvas_sz, canvas_sz, 4), dtype=np.float32)
    if sha > 0.0:
        dy_sh = yy - (cy + sdy)
        r_sh = np.sqrt(dx * dx + dy_sh * dy_sh)
        d_sh = np.abs(r_sh - r_mid) - (half_w + outline_w)
        out[..., 3] = np.clip(0.5 - d_sh / 4.0, 0.0, 1.0) * sha

    a_border_outer = np.clip(0.5 - (d_ring - outline_w) / 2.0, 0.0, 1.0)
    a_groove = np.clip(0.5 - d_ring / 2.0, 0.0, 1.0)
    track_rgb = np.array([20.0 / 255.0, 24.0 / 255.0, 32.0 / 255.0], dtype=np.float32)
    border_rgb = np.array([12.0 / 255.0, 15.0 / 255.0, 20.0 / 255.0], dtype=np.float32)

    border_alpha = np.where(outline_w > 0.0, a_border_outer * sa, 0.0)
    track_alpha = np.maximum(border_alpha, a_groove * 0.72)
    mix_track = np.clip(a_groove, 0.0, 1.0)[..., None]
    track_col = border_rgb * (1.0 - mix_track) + track_rgb * mix_track

    sa_bg = out[..., 3:4]
    new_a = track_alpha[..., None] + sa_bg * (1.0 - track_alpha[..., None])
    out[..., :3] = (
        track_col * track_alpha[..., None]
        + out[..., :3] * sa_bg * (1.0 - track_alpha[..., None])
    ) / np.maximum(new_a, 1e-6)
    out[..., 3:4] = new_a

    if step > 0:
        arc_hw = half_w - (1.8 if outline_w > 0.0 else 0.6)
        a_rad = np.clip(0.5 - (np.abs(rr - r_mid) - arc_hw) / 1.8, 0.0, 1.0)
        if step >= RING_STEPS:
            a_arc = a_rad
        else:
            theta = np.mod(np.arctan2(dy, dx) + 0.5 * math.pi, 2.0 * math.pi)
            end_ang = 2.0 * math.pi * (float(step) / float(RING_STEPS))
            px_step0 = np.maximum(rr, 1.0) * theta
            px_step1 = np.maximum(rr, 1.0) * (end_ang - theta)
            px_wrap = np.maximum(rr, 1.0) * (2.0 * math.pi - theta)
            in_sec = np.where(
                theta <= end_ang,
                np.minimum(px_step0, px_step1),
                -np.minimum(px_wrap, np.maximum(rr, 1.0) * (theta - end_ang)),
            )
            a_arc = a_rad * np.clip(0.5 + in_sec / 2.0, 0.0, 1.0)

        arc_a = a_arc[..., None]
        sa_cur = out[..., 3:4]
        fin_a = arc_a + sa_cur * (1.0 - arc_a)
        out[..., :3] = (1.0 * arc_a + out[..., :3] * sa_cur * (1.0 - arc_a)) / np.maximum(
            fin_a, 1e-6
        )
        out[..., 3:4] = fin_a

    u8 = np.clip(np.round(out * 255.0), 0, 255).astype(np.uint8)
    return Image.fromarray(u8, mode="RGBA").resize(
        (SPRITE_W, SPRITE_H), Image.Resampling.LANCZOS
    )


def render_all_style_rings() -> dict[str, list[Image.Image]]:
    """Render 0..RING_STEPS circular HP ring textures for every outline preset."""
    return {
        style_name: [
            render_single_ring_frame(step, scfg) for step in range(RING_STEPS + 1)
        ]
        for style_name, scfg in OUTLINE_STYLES.items()
    }


def eval_hud_pulse(
    u: float, is_si: bool, peak_override: float | None = None
) -> tuple[float, float, float]:
    """Evaluate approved kinetic kill bounce `(scale, hop_px_1080, shake_px_1080)` at `u in [0, 1]`."""
    if u <= 0.0 or u >= 1.0:
        return 1.0, 0.0, 0.0
    attack_frac = 0.22
    if u < attack_frac:
        p = u / attack_frac
        env = 1.0 - (1.0 - p) ** 2.5
    else:
        r = (u - attack_frac) / (1.0 - attack_frac)
        decay = -4.6 if is_si else -5.0
        freq = 1.45 if is_si else 0.72
        env = math.exp(decay * r) * math.cos(r * math.pi * freq)
    peak = peak_override if peak_override is not None else (1.65 if is_si else 1.45)
    hop_max = 13.2 if is_si else 10.5
    sc = max(0.86, 1.0 + (peak - 1.0) * env)
    hop_1080 = -hop_max * env
    shake_1080 = (sc - 1.0) * 6.0
    return sc, hop_1080, shake_1080


def _render_scaled_with_shadow(
    master_rgba: Image.Image,
    out_sz: int,
    rest_h_px: float,
    rest_cy_px: float,
    shadow_dy_px: float,
    sc: float,
    hop_1080: float,
    dx_1080: float,
    ss: int = 4,
    shadow_alpha: int = 82,
) -> Image.Image:
    """Scale & place a tight master RGBA sprite at 4x supersample with matching soft drop shadow."""
    ss_sz = out_sz * ss
    px_scale = float(ss_sz) / (HUD_BOX_VGUI * 2.25)
    mw, mh = master_rgba.size
    th = rest_h_px * float(ss) * sc
    tw = th * (float(mw) / float(mh))
    nw = max(1, round(tw))
    nh = max(1, round(th))
    fg = master_rgba.resize((nw, nh), Image.Resampling.LANCZOS)

    cx = 0.5 * float(ss_sz) + dx_1080 * px_scale
    cy = rest_cy_px * float(ss) + hop_1080 * px_scale
    x0 = round(cx - 0.5 * float(nw))
    y0 = round(cy - 0.5 * float(nh))
    sh_dy = max(1, round(shadow_dy_px * float(ss) * sc))

    canvas = Image.new("RGBA", (ss_sz, ss_sz), (0, 0, 0, 0))
    sh_alpha = fg.getchannel("A").point(lambda a: (a * shadow_alpha) // 255)
    sh_img = Image.new("RGBA", (nw, nh), (0, 0, 0, 255))
    sh_img.putalpha(sh_alpha)
    sh_layer = Image.new("RGBA", (ss_sz, ss_sz), (0, 0, 0, 0))
    sh_layer.paste(sh_img, (x0, y0 + sh_dy))
    canvas.alpha_composite(sh_layer, (0, 0))

    fg_layer = Image.new("RGBA", (ss_sz, ss_sz), (0, 0, 0, 0))
    fg_layer.paste(fg, (x0, y0))
    canvas.alpha_composite(fg_layer, (0, 0))
    return canvas.resize((out_sz, out_sz), Image.Resampling.LANCZOS)


def render_hud_skull_anim_frames(
    rgb: tuple[int, int, int],
    num_frames: int,
    is_si: bool,
) -> list[Image.Image]:
    """Render `num_frames` 128x128 RGBA frames (Frame 0 = resting 52px tall at cy=84)."""
    sil_hi, cut_hi = _rasterize_skull_masks(SKULL_SVG_PATH, ss_svg=1024, zoom=1.0)
    hi_body = Image.new("RGBA", (1024, 1024), (rgb[0], rgb[1], rgb[2], 255))
    hi_body.putalpha(sil_hi)
    hi_cuts = Image.new("RGBA", (1024, 1024), (12, 15, 20, 255))
    hi_cuts.putalpha(cut_hi)
    hi_body.alpha_composite(hi_cuts, (0, 0))
    master_skull = hi_body.crop(sil_hi.getbbox())

    rest_h = float(HUD_SKULL_SZ) * HUD_REST_HEIGHT_FRAC     # 52.0px
    rest_cy = float(HUD_SKULL_SZ) * HUD_REST_CENTERY_FRAC   # 84.0px
    active_steps = max(1, num_frames - 2)

    frames: list[Image.Image] = []
    for idx in range(num_frames):
        if idx == 0 or idx == num_frames - 1:
            sc, hop_1080, shake_1080 = 1.0, 0.0, 0.0
        else:
            u = (float(idx) - 0.5) / float(active_steps)
            sc, hop_1080, shake_1080 = eval_hud_pulse(u, is_si)
        frames.append(
            _render_scaled_with_shadow(
                master_skull,
                HUD_SKULL_SZ,
                rest_h,
                rest_cy,
                2.0,
                sc,
                hop_1080,
                -shake_1080 * 1.15,
                ss=4,
                shadow_alpha=82,
            )
        )
    return frames


def render_hud_digit_anim_frames() -> list[Image.Image]:
    """Render 360 frames (`10` digits x `36` frames) of white+shadow 64x64 digit glyphs."""
    hi_sz = 320
    font_file = BAHN_FONT_PATH if BAHN_FONT_PATH.exists() else (FONT_PATH if FONT_PATH.exists() else FALLBACK_FONT_PATH)
    font = ImageFont.truetype(str(font_file), 200)
    if font_file == BAHN_FONT_PATH:
        font.set_variation_by_axes([580, 90])

    # Measure unified ink Y-span across 0..9 so flat/round digits share identical cap-line & height
    raw_renders: list[tuple[Image.Image, tuple[int, int, int, int]]] = []
    y_mins: list[int] = []
    y_maxs: list[int] = []
    for d in "0123456789":
        im = Image.new("RGBA", (hi_sz, hi_sz), (0, 0, 0, 0))
        dr = ImageDraw.Draw(im)
        dr.text((hi_sz // 2, hi_sz // 2), d, font=font, fill=(255, 255, 255, 255), anchor="mm")
        bb = im.getbbox()
        assert bb is not None, f"Empty digit render for {d}"
        raw_renders.append((im, bb))
        y_mins.append(bb[1])
        y_maxs.append(bb[3])
    common_top = min(y_mins)
    common_bot = max(y_maxs)

    rest_h = float(HUD_DIGIT_SZ) * HUD_REST_HEIGHT_FRAC     # 26.0px (exact 1:1 with 52/128 skull)
    rest_cy = float(HUD_DIGIT_SZ) * HUD_REST_CENTERY_FRAC   # 42.0px (exact midline with 84/128 skull)
    active_steps = max(1, HUD_DIGIT_SLICE_FRAMES - 2)

    all_frames: list[Image.Image] = []
    for im, bb in raw_renders:
        # Preserve shared top/bottom span across 0..9 while cropping tightly horizontally
        master_digit = im.crop((bb[0], common_top, bb[2], common_bot))
        for idx in range(HUD_DIGIT_SLICE_FRAMES):
            if idx == 0 or idx == HUD_DIGIT_SLICE_FRAMES - 1:
                sc, hop_1080, shake_1080 = 1.0, 0.0, 0.0
            else:
                u = (float(idx) - 0.5) / float(active_steps)
                sc, hop_1080, shake_1080 = eval_hud_pulse(u, is_si=False, peak_override=1.24)
            all_frames.append(
                _render_scaled_with_shadow(
                    master_digit,
                    HUD_DIGIT_SZ,
                    rest_h,
                    rest_cy,
                    1.0,
                    sc,
                    hop_1080,
                    shake_1080 * 1.15,
                    ss=4,
                    shadow_alpha=82,
                )
            )
    return all_frames


def encode_vtf_bgra8888(frames: list[Image.Image]) -> bytes:
    """Encode 1+ frames into VTF v7.2 uncompressed BGRA8888 texture (NOMIP|NOLOD|CLAMP)."""
    assert len(frames) >= 1
    width, height = frames[0].size
    # CLAMPS (0x4) | CLAMPT (0x8) | NOMIP (0x100) | NOLOD (0x200) | EIGHTBITALPHA (0x2000)
    flags = 0x230C
    header = struct.pack(
        "<4s2II2HI2H4x3f4xfIBI2BH15x",
        b"VTF\x00",
        7,
        2,
        80,
        width,
        height,
        flags,
        len(frames),
        0,
        0.5,
        0.5,
        0.5,
        1.0,
        12,  # IMAGE_FORMAT_BGRA8888
        1,   # mipmapCount
        0xFFFFFFFF,
        0,
        0,
        1,
    )
    assert len(header) == 80, f"Unexpected VTF header size: {len(header)}"

    chunks = [header]
    for frame in frames:
        rgba = frame.convert("RGBA")
        assert rgba.size == (width, height)
        chunks.append(rgba.tobytes("raw", "BGRA"))
    return b"".join(chunks)


def encode_singleframe_vtf_bgra8888(frame: Image.Image) -> bytes:
    """Encode a 1-frame VTF v7.2 uncompressed BGRA8888 texture (NOMIP|NOLOD|CLAMP)."""
    return encode_vtf_bgra8888([frame])


def build_glyph_vmt(stem: str) -> bytes:
    """Generate dedicated Sprite VMT pointing to `sprites/aaa_dmg_hud/<stem>`."""
    text = (
        '"Sprite"\n'
        "{\n"
        '\t"$spriteorientation"\t"vp_parallel"\n'
        '\t"$spriteorigin"\t\t"[ 0.50 0.50 ]"\n'
        f'\t"$basetexture"\t\t"sprites/aaa_dmg_hud/{stem}"\n'
        '\t"$translucent"\t\t1\n'
        '\t"$ignorez"\t\t\t1\n'
        '\t"$nofog"\t\t\t1\n'
        "}\n"
    )
    return text.encode("utf-8")


def build_hud_anim_vmt(
    basetexture: str,
    role: str,
    fps: int,
    max_off: float,
    blank_frame: int,
    divisor: int | None = None,
) -> bytes:
    """Generate 120Hz `UnlitGeneric` animated VMT unpacking `ci` (`cl_ideal_spec_mode`) or `(hi, si)` (`dsp_player`).

    Visibility gate: `cl_ideal_spec_mode` defaults to `5` in vanilla L4D2 (bounds `[4.0, 6.0]`).
    When our Kill HUD is active, we drive `cl_ideal_spec_mode` in `[4.0000, 4.9999]`; when OFF,
    auto-yielded, or uninitialized (`5.0`), `$vis_cv > 4.99995` switches `$frame` to `$blank_frame`
    (100% transparent RGBA 0,0,0,0). This lets VScript strip `HUD_FLAG_NOBG (0x40)` on slots
    `1..10, 12..14` so Valve `CHudScriptedMode::OffsetElemPos` ALWAYS moves `ElemXXData` and
    `ElemXXIm` in 100% lockstep — making coordinate desync and ghost icons mathematically impossible!
    """
    assert role in ("ci", "si", "hi")
    if role == "ci":
        cvar_name = HUD_CVAR_PACKED
        vis_read_block = (
            '\t\tEquals\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tresultVar\t"$vis_cv"\n\t\t}\n'
        )
        unpack_block = (
            '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tsrcVar2\t\t"$four"\n\t\t\tresultVar\t"$norm"\n\t\t}\n'
            '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$norm"\n\t\t\tsrcVar2\t\t"$ten_k"\n\t\t\tresultVar\t"$packed"\n\t\t}\n'
            '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$packed"\n\t\t\tsrcVar2\t\t"$half"\n\t\t\tresultVar\t"$packed"\n\t\t}\n'
            '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$packed"\n\t\t\tresultVar\t"$cur_val"\n\t\t}\n'
            '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$vis_cv"\n\t\t\tsrcVar2\t\t\t"$vis_max"\n\t\t\tresultVar\t\t"$cur_val"\n\t\t\tLessEqualVar\t"$cur_val"\n\t\t\tgreaterVar\t\t"$last_val"\n\t\t}\n'
        )
    else:
        cvar_name = HUD_CVAR_PACKED_2
        vis_read_block = (
            f'\t\tConVar\n\t\t{{\n\t\t\tconvar\t\t"{HUD_CVAR_PACKED}"\n\t\t\tresultVar\t"$vis_cv"\n\t\t}}\n'
            '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$vis_cv"\n\t\t\tsrcVar2\t\t"$one"\n\t\t\tresultVar\t"$vis_cv"\n\t\t}\n'
        )
        role_finish = (
            '\t\tEquals\n\t\t{\n\t\t\tsrcVar1\t\t"$hi_val"\n\t\t\tresultVar\t"$cur_val"\n\t\t}\n'
            if role == "hi"
            else (
                '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$hi_val"\n\t\t\tsrcVar2\t\t"$thousand"\n\t\t\tresultVar\t"$hi_scaled"\n\t\t}\n'
                '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$packed"\n\t\t\tsrcVar2\t\t"$hi_scaled"\n\t\t\tresultVar\t"$cur_val"\n\t\t}\n'
                '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$cur_val"\n\t\t\tsrcVar2\t\t"$half"\n\t\t\tresultVar\t"$cur_val"\n\t\t}\n'
                '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$cur_val"\n\t\t\tresultVar\t"$cur_val"\n\t\t}\n'
            )
        )
        unpack_block = (
            '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tsrcVar2\t\t"$one_m"\n\t\t\tresultVar\t"$scaled"\n\t\t}\n'
            '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$scaled"\n\t\t\tsrcVar2\t\t"$half"\n\t\t\tresultVar\t"$scaled"\n\t\t}\n'
            '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$scaled"\n\t\t\tresultVar\t"$cand_packed"\n\t\t}\n'
            '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$raw_cv"\n\t\t\tsrcVar2\t\t\t"$max_frac"\n\t\t\tresultVar\t\t"$packed"\n\t\t\tLessEqualVar\t"$cand_packed"\n\t\t\tgreaterVar\t\t"$packed"\n\t\t}\n'
            '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$packed"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$packed"\n\t\t\tLessEqualVar\t"$zero"\n\t\t\tgreaterVar\t\t"$packed"\n\t\t}\n'
            '\t\tDivide\n\t\t{\n\t\t\tsrcVar1\t\t"$packed"\n\t\t\tsrcVar2\t\t"$thousand"\n\t\t\tresultVar\t"$hi_tmp"\n\t\t}\n'
            '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$hi_tmp"\n\t\t\tsrcVar2\t\t"$eps"\n\t\t\tresultVar\t"$hi_tmp"\n\t\t}\n'
            '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$hi_tmp"\n\t\t\tresultVar\t"$hi_val"\n\t\t}\n'
            + role_finish
        )
    digit_extract_block = ""
    if divisor is not None:
        digit_extract_block = (
            '\t\tDivide\n\t\t{\n\t\t\tsrcVar1\t\t"$cur_val"\n\t\t\tsrcVar2\t\t"$divisor"\n\t\t\tresultVar\t"$shifted"\n\t\t}\n'
            '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$shifted"\n\t\t\tsrcVar2\t\t"$eps"\n\t\t\tresultVar\t"$shifted"\n\t\t}\n'
            '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$shifted"\n\t\t\tresultVar\t"$shifted"\n\t\t}\n'
            '\t\tDivide\n\t\t{\n\t\t\tsrcVar1\t\t"$shifted"\n\t\t\tsrcVar2\t\t"$ten"\n\t\t\tresultVar\t"$div10"\n\t\t}\n'
            '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$div10"\n\t\t\tsrcVar2\t\t"$eps"\n\t\t\tresultVar\t"$div10"\n\t\t}\n'
            '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$div10"\n\t\t\tresultVar\t"$quot"\n\t\t}\n'
            '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$quot"\n\t\t\tsrcVar2\t\t"$ten"\n\t\t\tresultVar\t"$tens_part"\n\t\t}\n'
            '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$shifted"\n\t\t\tsrcVar2\t\t"$tens_part"\n\t\t\tresultVar\t"$dig"\n\t\t}\n'
            '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$dig"\n\t\t\tresultVar\t"$dig"\n\t\t}\n'
            '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$dig"\n\t\t\tsrcVar2\t\t"$block_frames"\n\t\t\tresultVar\t"$base_frame"\n\t\t}\n'
        )
    div_val = float(divisor if divisor is not None else 1)
    raw_cv_init = "5.0" if role == "ci" else "0.0"
    # Note: every custom proxy var MUST be declared with a decimal point so Source KeyValues
    # assigns MATERIAL_VAR_TYPE_FLOAT (0) instead of TYPE_INT (4), which truncates proxy results.
    text = (
        '"UnlitGeneric"\n'
        "{\n"
        f'\t"$basetexture"\t\t"vgui/aaa_dmg_hud/{basetexture}"\n'
        '\t"$translucent"\t\t1\n'
        '\t"$vertexcolor"\t\t1\n'
        '\t"$vertexalpha"\t\t1\n'
        '\t"$ignorez"\t\t\t1\n'
        '\t"$no_fullbright"\t1\n'
        '\t"$nocull"\t\t\t1\n'
        '\t"$nofog"\t\t\t1\n'
        '\t"$nomip"\t\t\t1\n'
        '\t"$nolod"\t\t\t1\n'
        '\t"$nodecal"\t\t\t1\n'
        '\t"$additive"\t\t\t0\n'
        '\t"$clamps"\t\t\t1\n'
        '\t"$clampt"\t\t\t1\n'
        "\n"
        '\t"$time"\t\t\t\t0.0\n'
        f'\t"$raw_cv"\t\t\t{raw_cv_init}\n'
        '\t"$vis_cv"\t\t\t5.0\n'
        '\t"$vis_max"\t\t\t4.99995\n'
        f'\t"$blank_frame"\t\t{float(blank_frame):.1f}\n'
        '\t"$norm"\t\t\t\t0.0\n'
        '\t"$scaled"\t\t\t0.0\n'
        '\t"$cand_packed"\t\t0.0\n'
        '\t"$packed"\t\t\t0.0\n'
        '\t"$hi_tmp"\t\t\t0.0\n'
        '\t"$hi_val"\t\t\t0.0\n'
        '\t"$hi_scaled"\t\t0.0\n'
        '\t"$cur_val"\t\t\t0.0\n'
        '\t"$last_val"\t\t\t0.0\n'
        '\t"$delta"\t\t\t0.0\n'
        '\t"$has_delta"\t\t0.0\n'
        '\t"$gt_zero"\t\t\t0.0\n'
        '\t"$trig"\t\t\t\t0.0\n'
        '\t"$start_time"\t\t-100.0\n'
        '\t"$elapsed"\t\t\t0.0\n'
        '\t"$anim_off"\t\t\t0.0\n'
        '\t"$active_frame"\t\t0.0\n'
        '\t"$base_frame"\t\t0.0\n'
        '\t"$shifted"\t\t\t0.0\n'
        '\t"$div10"\t\t\t0.0\n'
        '\t"$quot"\t\t\t\t0.0\n'
        '\t"$tens_part"\t\t0.0\n'
        '\t"$dig"\t\t\t\t0.0\n'
        "\n"
        '\t"$zero"\t\t\t\t0.0\n'
        '\t"$one"\t\t\t\t1.0\n'
        '\t"$four"\t\t\t\t4.0\n'
        '\t"$half"\t\t\t\t0.5\n'
        '\t"$ten"\t\t\t\t10.0\n'
        '\t"$thousand"\t\t\t1000.0\n'
        '\t"$ten_k"\t\t\t10000.0\n'
        '\t"$one_m"\t\t\t1000000.0\n'
        '\t"$max_frac"\t\t\t0.9999994\n'
        '\t"$eps"\t\t\t\t0.0001\n'
        '\t"$bias"\t\t\t\t1.05\n'
        '\t"$neg_hundred"\t\t-100.0\n'
        f'\t"$divisor"\t\t\t{div_val:.1f}\n'
        f'\t"$block_frames"\t\t{float(HUD_DIGIT_SLICE_FRAMES):.1f}\n'
        f'\t"$fps"\t\t\t\t{float(fps):.1f}\n'
        f'\t"$max_off"\t\t\t{max_off:.2f}\n'
        "\n"
        "\tProxies\n"
        "\t{\n"
        '\t\tCurrentTime\n\t\t{\n\t\t\tresultVar\t"$time"\n\t\t}\n'
        f'\t\tConVar\n\t\t{{\n\t\t\tconvar\t\t"{cvar_name}"\n\t\t\tresultVar\t"$raw_cv"\n\t\t}}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tsrcVar2\t\t"$one"\n\t\t\tresultVar\t"$raw_cv"\n\t\t}\n'
        + vis_read_block
        + unpack_block
        + digit_extract_block
        + '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$cur_val"\n\t\t\tsrcVar2\t\t"$last_val"\n\t\t\tresultVar\t"$delta"\n\t\t}\n'
        '\t\tAbs\n\t\t{\n\t\t\tsrcVar1\t\t"$delta"\n\t\t\tresultVar\t"$delta"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$delta"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$has_delta"\n\t\t\tLessEqualVar\t"$zero"\n\t\t\tgreaterVar\t\t"$one"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$cur_val"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$gt_zero"\n\t\t\tLessEqualVar\t"$zero"\n\t\t\tgreaterVar\t\t"$one"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$has_delta"\n\t\t\tsrcVar2\t\t"$gt_zero"\n\t\t\tresultVar\t"$trig"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$trig"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$start_time"\n\t\t\tLessEqualVar\t"$start_time"\n\t\t\tgreaterVar\t\t"$time"\n\t\t}\n'
        '\t\tEquals\n\t\t{\n\t\t\tsrcVar1\t\t"$cur_val"\n\t\t\tresultVar\t"$last_val"\n\t\t}\n'
        '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$time"\n\t\t\tsrcVar2\t\t"$start_time"\n\t\t\tresultVar\t"$elapsed"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$zero"\n\t\t\tsrcVar2\t\t\t"$elapsed"\n\t\t\tresultVar\t\t"$start_time"\n\t\t\tLessEqualVar\t"$start_time"\n\t\t\tgreaterVar\t\t"$neg_hundred"\n\t\t}\n'
        '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$time"\n\t\t\tsrcVar2\t\t"$start_time"\n\t\t\tresultVar\t"$elapsed"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$elapsed"\n\t\t\tsrcVar2\t\t"$fps"\n\t\t\tresultVar\t"$anim_off"\n\t\t}\n'
        '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$anim_off"\n\t\t\tsrcVar2\t\t"$bias"\n\t\t\tresultVar\t"$anim_off"\n\t\t}\n'
        '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$base_frame"\n\t\t\tsrcVar2\t\t"$anim_off"\n\t\t\tresultVar\t"$active_frame"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$anim_off"\n\t\t\tsrcVar2\t\t\t"$max_off"\n\t\t\tresultVar\t\t"$frame"\n\t\t\tLessEqualVar\t"$active_frame"\n\t\t\tgreaterVar\t\t"$base_frame"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$vis_cv"\n\t\t\tsrcVar2\t\t\t"$vis_max"\n\t\t\tresultVar\t\t"$frame"\n\t\t\tLessEqualVar\t"$frame"\n\t\t\tgreaterVar\t\t"$blank_frame"\n\t\t}\n'
        "\t}\n"
        "}\n"
    )
    return text.encode("utf-8")


def build_hudscriptedmode_res(*, extra_panels: str = "", include_elem00_hitmarker: bool = False) -> bytes:
    """Patch `Elem01..10, 12..14` as 13 animated Kill HUD `ImagePanel`s and `Elem11` as Hitmarker.

    Compatibility design:
      - Leaves `Elem00` (`HUD_LEFT_TOP`, slot 0 — #1 slot for single-box speedometers/timers)
        100% untouched vanilla.
      - Places Crosshair Hitmarker X on `Elem11` (`HUD_SCORE_1`, slot 11 — unused across ALL 3
        layout modes of LinGe HUD on slots 0..4 and 12..14!) so disabling Bottom Kill HUD lets
        LinGe HUD + 3D Damage + 120Hz Hitmarker X coexist seamlessly.
      - Keeps vanilla readable `Label` text color on `Elem01Data..Elem14Data` (no alpha-0
        `fgcolor_override`): our own image slots pass empty `dataval=""`, while external text
        HUDs using `HUD_FLAG_NOBG` automatically hide `ElemXXIm` and display crisp white text.
    """
    raw = HUD_RES_TEMPLATE_PATH.read_text(encoding="utf-8")
    nl = "\r\n" if "\r\n" in raw else "\n"

    start_tok = '\t"Elem01Data"'
    end_tok = f"{nl}/////////////////// "
    s_idx = raw.find(start_tok)
    e_idx = raw.find(end_tok, s_idx)
    assert s_idx > 0 and e_idx > s_idx, "Failed to locate Elem01..14 section in hudscriptedmode_stock.res"

    s11_stock = raw.find('\t"Elem11Data"', s_idx, e_idx)
    s12_stock = raw.find('\t"Elem12Data"', s11_stock, e_idx)
    assert s11_stock > s_idx and s12_stock > s11_stock, "Failed to locate Elem11Data..Elem12Data in hudscriptedmode_stock.res"
    stock_elem11 = raw[s11_stock:s12_stock].rstrip()

    def _slot(idx: int, x_pos: int, img_name: str, draw_rgba: str) -> str:
        # Anchor Elem01..10,12..14 at (0, 0, 0, 0) in .res across every resolution & aspect ratio:
        # Valve CHudScriptedMode::OffsetElemPos applies HUDPlace deltas to ElemXXData always,
        # but skips ElemXXIm when HUD_FLAG_NOBG (0x40) is set. Anchoring at (0,0,0,0) lets our
        # VScript re-sync ElemXXData back to (0,0,0,0) under NOBG (0.00001 -> int 0px) before
        # reclaiming slots, guaranteeing zero negative-width or coordinate drift on repeated swaps.
        del x_pos
        lines = [
            f'\t"Elem{idx:02d}Data"',
            "\t{",
            f'\t\t"fieldName"\t"Elem{idx:02d}Data"',
            '\t\t"xpos"\t\t"0"',
            '\t\t"ypos"\t\t"0"',
            '\t\t"wide"\t\t"0"',
            '\t\t"tall"\t\t"0"',
            '\t\t"textAlignment"\t"west"',
            '\t\t"zpos"\t\t"1"',
            '\t\t"ControlName"\t"Label"',
            '\t\t"visible"\t"0"',
            "\t}",
            "",
            f'\t"Elem{idx:02d}Im"',
            "\t{",
            f'\t\t"fieldName"\t"Elem{idx:02d}Im"',
            '\t\t"xpos"\t\t"0"',
            '\t\t"ypos"\t\t"0"',
            '\t\t"wide"\t\t"0"',
            '\t\t"tall"\t\t"0"',
            '\t\t"zpos"\t\t"2"',
            f'\t\t"image"\t\t"aaa_dmg_hud/{img_name}"',
            '\t\t"scaleImage"\t"1"',
            '\t\t"ControlName"\t"ImagePanel"',
            '\t\t"visible"\t"0"',
            '\t\t"enabled"\t"1"',
            '\t\t"paintborder"\t"0"',
            '\t\t"fillcolor"\t"0 0 0 0"',
            f'\t\t"drawcolor"\t"{draw_rgba}"',
            "\t}",
            "",
            f'\t"Elem{idx:02d}Fl"',
            "\t{",
            f'\t\t"fieldName"\t"Elem{idx:02d}Fl"',
            '\t\t"xpos"\t\t"0"',
            '\t\t"ypos"\t\t"0"',
            '\t\t"wide"\t\t"0"',
            '\t\t"tall"\t\t"0"',
            '\t\t"zpos"\t\t"-2"',
            '\t\t"scaleImage"\t"1"',
            '\t\t"ControlName"\t"ImagePanel"',
            '\t\t"visible"\t"0"',
            '\t\t"enabled"\t"1"',
            '\t\t"paintbackground"\t"0"',
            '\t\t"paintborder"\t"0"',
            '\t\t"fillcolor"\t"0 0 0 0"',
            "\t}",
        ]
        return nl.join(lines)

    ci_rgba = "104 255 156 255"
    si_rgba = "255 224 92 255"
    hi_rgba = "233 155 155 255"
    slot_specs_before = [
        (1, 234, "skull_green_anim", "255 255 255 255"),
        (2, 242, "ci_d3", ci_rgba),
        (3, 250, "ci_d2", ci_rgba),
        (4, 258, "ci_d1", ci_rgba),
        (5, 266, "ci_d0", ci_rgba),
        (6, 294, "skull_yellow_anim", "255 255 255 255"),
        (7, 302, "si_d2", si_rgba),
        (8, 310, "si_d1", si_rgba),
        (9, 318, "si_d0", si_rgba),
        (10, 346, "skull_pink_anim", "255 255 255 255"),
    ]
    slot_specs_after = [
        (12, 354, "hi_d2", hi_rgba),
        (13, 362, "hi_d1", hi_rgba),
        (14, 370, "hi_d0", hi_rgba),
    ]
    blocks = [_slot(*spec) for spec in slot_specs_before]
    if include_elem00_hitmarker:
        elem11_hm = nl.join([
            '\t"Elem11Data"',
            "\t{",
            '\t\t"fieldName"\t"Elem11Data"',
            '\t\t"xpos"\t\t"277"',
            '\t\t"ypos"\t\t"197"',
            '\t\t"wide"\t\t"86"',
            '\t\t"tall"\t\t"86"',
            '\t\t"textAlignment"\t"west"',
            '\t\t"zpos"\t\t"4"',
            '\t\t"ControlName"\t"Label"',
            '\t\t"visible"\t"0"',
            "\t}",
            "",
            '\t"Elem11Im"',
            "\t{",
            '\t\t"fieldName"\t"Elem11Im"',
            '\t\t"xpos"\t\t"277"',
            '\t\t"ypos"\t\t"197"',
            '\t\t"wide"\t\t"86"',
            '\t\t"tall"\t\t"86"',
            '\t\t"zpos"\t\t"5"',
            '\t\t"image"\t\t"aaa_dmg_hud/hitmarker_anim"',
            '\t\t"scaleImage"\t"1"',
            '\t\t"ControlName"\t"ImagePanel"',
            '\t\t"visible"\t"0"',
            '\t\t"enabled"\t"1"',
            '\t\t"paintborder"\t"0"',
            '\t\t"fillcolor"\t"0 0 0 0"',
            '\t\t"drawcolor"\t"255 255 255 255"',
            "\t}",
            "",
            '\t"Elem11Fl"',
            "\t{",
            '\t\t"fieldName"\t"Elem11Fl"',
            '\t\t"xpos"\t\t"277"',
            '\t\t"ypos"\t\t"197"',
            '\t\t"wide"\t\t"86"',
            '\t\t"tall"\t\t"86"',
            '\t\t"zpos"\t\t"-2"',
            '\t\t"scaleImage"\t"1"',
            '\t\t"ControlName"\t"ImagePanel"',
            '\t\t"visible"\t"0"',
            '\t\t"enabled"\t"1"',
            '\t\t"paintbackground"\t"0"',
            '\t\t"paintborder"\t"0"',
            '\t\t"fillcolor"\t"0 0 0 0"',
            "\t}",
        ])
        blocks.append(elem11_hm)
    else:
        blocks.append(stock_elem11)
    blocks.extend(_slot(*spec) for spec in slot_specs_after)

    patched_mid = (nl + nl).join(blocks) + nl
    out_text = raw[:s_idx] + patched_mid + raw[e_idx:]
    if extra_panels.strip():
        close_idx = out_text.rfind("}")
        assert close_idx > 0, "Failed to locate closing brace in hudscriptedmode_stock.res"
        norm_extra = extra_panels.replace("\r\n", "\n").replace("\n", nl)
        out_text = out_text[:close_idx].rstrip() + nl + nl + norm_extra + nl + out_text[close_idx:]
    assert out_text.count("{") == out_text.count("}"), "Unbalanced braces in hudscriptedmode.res"
    return out_text.encode("utf-8")


def _resolve_ffmpeg_exe() -> str:
    exe = shutil.which("ffmpeg")
    if exe:
        return exe
    import imageio_ffmpeg  # type: ignore[import-not-found]
    return imageio_ffmpeg.get_ffmpeg_exe()


def _encode_mono_mp3(sig: np.ndarray, sr: int = 44100) -> bytes:
    pcm = (np.clip(sig, -0.99, 0.99) * 32767.0).astype("<i2").tobytes()
    buf = io.BytesIO()
    with wave.open(buf, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm)
    res = subprocess.run(
        [
            _resolve_ffmpeg_exe(),
            "-hide_banner",
            "-loglevel",
            "error",
            "-i",
            "pipe:0",
            "-ar",
            str(sr),
            "-ac",
            "1",
            "-c:a",
            "libmp3lame",
            "-b:a",
            "192k",
            "-write_xing",
            "0",
            "-id3v2_version",
            "0",
            "-f",
            "mp3",
            "pipe:1",
        ],
        input=buf.getvalue(),
        capture_output=True,
        check=True,
    )
    if len(res.stdout) < 256:
        raise RuntimeError(f"Synthesized UI MP3 unexpectedly small: {len(res.stdout)} bytes")
    return res.stdout


def build_ui_menu_sfx_entries() -> dict[str, bytes]:
    """Synthesize a cohesive set of 5 procedural DSP UI tactile menu clicks (~29 KB total).

    Placed under `sound/ui/aaa_dmg_hud/` so L4D2 routes them to the vanilla `UI` mixgroup
    (`vol = 0.70`, `dsp = 0.0` pure dry, zero soundmixers.txt override).
    Each clip includes a 4ms clean pre-pad and trailing silence padded to >= 240ms (>= 10 MPEG
    frames) so LAME encoder delay + `vaudio_miles` (`mssmp3.asi`) priming never swallows short clicks.
    """
    sr = 44100
    rng = np.random.default_rng(20261203)

    def bp(x: np.ndarray, lo: float, hi: float) -> np.ndarray:
        b, a = butter(2, [lo / (sr * 0.5), hi / (sr * 0.5)], btype="band")
        return filtfilt(b, a, x)

    def lp(x: np.ndarray, cut: float) -> np.ndarray:
        b, a = butter(2, cut / (sr * 0.5), btype="low")
        return filtfilt(b, a, x)

    def micro_click(n: int, lo: float, hi: float, tau_ms: float, gain: float) -> np.ndarray:
        t = np.arange(n) / sr
        noise = rng.standard_normal(n)
        env = np.exp(-t / (tau_ms / 1000.0)) * (1.0 - np.exp(-t / 0.0005))
        return bp(noise * env, lo, hi) * gain

    def tone_ping(
        t: np.ndarray,
        f0: float,
        f1: float,
        tau_ms: float,
        h2: float = 0.22,
        h3: float = 0.08,
        start_s: float = 0.0,
    ) -> np.ndarray:
        dt = t - start_s
        m = dt >= 0.0
        out = np.zeros_like(t)
        d = dt[m]
        tau_f = max(0.008, (tau_ms / 1000.0) * 0.45)
        phase = 2.0 * np.pi * (f1 * d + (f0 - f1) * tau_f * (1.0 - np.exp(-d / tau_f)))
        env = (1.0 - np.exp(-d / 0.0014)) * np.exp(-d / (tau_ms / 1000.0))
        sig = (
            np.sin(phase)
            + h2 * np.sin(2.0 * phase) * np.exp(-d / (tau_ms * 0.65 / 1000.0))
            + h3 * np.sin(3.0 * phase) * np.exp(-d / (tau_ms * 0.45 / 1000.0))
        )
        out[m] = sig * env
        return out

    def finalize(sig: np.ndarray, target_peak_db: float = -0.3, drive: float = 1.65, min_dur_s: float = 0.24) -> np.ndarray:
        fade = min(len(sig) // 4, int(sr * 0.006))
        if fade > 1:
            sig = sig.copy()
            sig[-fade:] *= np.linspace(1.0, 0.0, fade)
        pk = float(np.max(np.abs(sig)))
        if pk > 1e-9:
            # Gentle tanh warmth raises perceived RMS loudness cleanly without harsh clipping
            sig = np.tanh((sig / pk) * drive) / np.tanh(drive)
            sig = sig * (10.0 ** (target_peak_db / 20.0))
        pre_pad = np.zeros(int(sr * 0.004), dtype=np.float64)
        padded = np.concatenate([pre_pad, sig])
        min_samples = int(sr * min_dur_s)
        if len(padded) < min_samples:
            padded = np.concatenate([padded, np.zeros(min_samples - len(padded), dtype=np.float64)])
        return np.clip(padded, -0.99, 0.99)

    clips: dict[str, np.ndarray] = {}

    # 1. ui_nav: crisp warm tactile tap (open / navigate / cycle)
    n = int(sr * 0.075)
    t = np.arange(n) / sr
    clips["ui_nav"] = finalize(
        micro_click(n, 1600, 5600, 3.6, 0.65) + tone_ping(t, 920.0, 740.0, 22.0, h2=0.26, h3=0.10),
        target_peak_db=-0.3,
        drive=1.8,
    )

    # 2. ui_on: tactile switch + bright rising fifth (toggle ON)
    n = int(sr * 0.115)
    t = np.arange(n) / sr
    clips["ui_on"] = finalize(
        micro_click(n, 2000, 6800, 3.0, 0.58)
        + 0.78 * tone_ping(t, 700.0, 740.0, 24.0, h2=0.22, start_s=0.0)
        + 1.00 * tone_ping(t, 1050.0, 1110.0, 34.0, h2=0.20, start_s=0.020),
        target_peak_db=-0.3,
        drive=1.7,
    )

    # 3. ui_off: clean muted switch + falling fifth (toggle OFF / close menu)
    n = int(sr * 0.115)
    t = np.arange(n) / sr
    clips["ui_off"] = finalize(
        lp(
            micro_click(n, 1200, 4200, 3.5, 0.55)
            + 0.84 * tone_ping(t, 760.0, 700.0, 22.0, h2=0.16, start_s=0.0)
            + 0.96 * tone_ping(t, 520.0, 480.0, 34.0, h2=0.14, start_s=0.022),
            6200.0,
        ),
        target_peak_db=-0.3,
        drive=1.7,
    )

    # 4. ui_tick: crisp mechanical detent (↑↓←→ HUD pixel nudge & step size)
    n = int(sr * 0.062)
    t = np.arange(n) / sr
    clips["ui_tick"] = finalize(
        micro_click(n, 2200, 7200, 2.6, 0.72) + 0.90 * tone_ping(t, 1380.0, 1120.0, 15.0, h2=0.22, h3=0.10),
        target_peak_db=-0.4,
        drive=1.85,
    )

    # 5. ui_reset: warm dual chime (reset default / clear stats)
    n = int(sr * 0.175)
    t = np.arange(n) / sr
    clips["ui_reset"] = finalize(
        micro_click(n, 1800, 6000, 3.0, 0.45)
        + 0.88 * tone_ping(t, 784.0, 784.0, 32.0, h2=0.20, start_s=0.0)
        + 1.00 * tone_ping(t, 1175.0, 1175.0, 48.0, h2=0.18, start_s=0.052),
        target_peak_db=-0.3,
        drive=1.6,
        min_dur_s=0.26,
    )

    out_entries: dict[str, bytes] = {}
    for vol_pct, att_db in UI_SFX_VOL_TIERS:
        scale = 10.0 ** (att_db / 20.0) if att_db < 0.0 else 1.0
        sub = "" if vol_pct == 100 else f"v{vol_pct}/"
        for name, sig in clips.items():
            out_entries[f"sound/ui/aaa_dmg_hud/{sub}{name}.mp3"] = _encode_mono_mp3(sig * scale, sr)
    return out_entries


def build_shared_asset_entries(
    all_frames: dict[str, dict[str, Image.Image]],
    all_rings: dict[str, list[Image.Image]],
    *,
    extra_hud_panels: str = "",
    include_elem00_hitmarker: bool = False,
) -> dict[str, bytes]:
    """Build all shared sprite/VGUI materials and HudScriptedMode layout for local and Workshop VPKs."""
    entries: dict[str, bytes] = {
        "resource/ui/hud/hudscriptedmode.res": build_hudscriptedmode_res(
            extra_panels=extra_hud_panels,
            include_elem00_hitmarker=include_elem00_hitmarker,
        ),
    }
    for style_name, scfg in OUTLINE_STYLES.items():
        prefix = str(scfg["prefix"])
        r_prefix = RING_PREFIXES[style_name]
        frames = all_frames[style_name]
        rings = all_rings[style_name]
        for glyph, sfx in GLYPH_CHARS:
            stem = f"{prefix}{sfx}"
            entries[f"materials/sprites/aaa_dmg_hud/{stem}.vmt"] = build_glyph_vmt(stem)
            entries[f"materials/sprites/aaa_dmg_hud/{stem}.vtf"] = encode_vtf_dxt5([frames[glyph]])
        for glyph, sfx in MINI_GLYPH_CHARS:
            mstem = f"m{prefix}{sfx}"
            entries[f"materials/sprites/aaa_dmg_hud/{mstem}.vmt"] = build_glyph_vmt(mstem)
            entries[f"materials/sprites/aaa_dmg_hud/{mstem}.vtf"] = encode_vtf_dxt5([frames[f"m{glyph}"]])
            ustem = f"u{prefix}{sfx}"
            entries[f"materials/sprites/aaa_dmg_hud/{ustem}.vmt"] = build_glyph_vmt(ustem)
            entries[f"materials/sprites/aaa_dmg_hud/{ustem}.vtf"] = encode_vtf_dxt5([frames[f"u{glyph}"]])
        for step in range(RING_STEPS + 1):
            rstem = f"{r_prefix}{step:02d}"
            entries[f"materials/sprites/aaa_dmg_hud/{rstem}.vmt"] = build_glyph_vmt(rstem)
            entries[f"materials/sprites/aaa_dmg_hud/{rstem}.vtf"] = encode_vtf_dxt5([rings[step]])

    # 120Hz GPU-driven multi-frame skull & shared digit textures + material proxies
    # Each VTF appends 1 fully transparent blank frame selected by GPU when cl_ideal_spec_mode >= 5.0
    skull_specs = [
        ("skull_green_anim", HUD_SKULL_COLORS["skull_green_anim"], "ci", HUD_CI_FRAMES, False),
        ("skull_yellow_anim", HUD_SKULL_COLORS["skull_yellow_anim"], "si", HUD_SI_FRAMES, True),
        ("skull_pink_anim", HUD_SKULL_COLORS["skull_pink_anim"], "hi", HUD_HI_FRAMES, True),
    ]
    for stem, rgb, role, n_frames, is_si in skull_specs:
        anim_frames = render_hud_skull_anim_frames(rgb, n_frames, is_si)
        anim_frames.append(Image.new("RGBA", (HUD_SKULL_SZ, HUD_SKULL_SZ), (0, 0, 0, 0)))
        blank_idx = len(anim_frames) - 1
        entries[f"materials/vgui/aaa_dmg_hud/{stem}.vtf"] = encode_vtf_dxt5(anim_frames)
        entries[f"materials/vgui/aaa_dmg_hud/{stem}.vmt"] = build_hud_anim_vmt(
            stem, role, HUD_VMT_FPS, float(n_frames) - 1.1, blank_frame=blank_idx
        )

    digit_frames = render_hud_digit_anim_frames()
    digit_frames.append(Image.new("RGBA", (HUD_DIGIT_SZ, HUD_DIGIT_SZ), (0, 0, 0, 0)))
    digit_blank_idx = len(digit_frames) - 1
    entries["materials/vgui/aaa_dmg_hud/hud_digits_anim.vtf"] = encode_vtf_dxt5(digit_frames)
    for role, count, fps in (("ci", 4, HUD_CI_DIGIT_FPS), ("si", 3, HUD_SI_DIGIT_FPS), ("hi", 3, HUD_HI_DIGIT_FPS)):
        for place_idx, div in enumerate((1, 10, 100, 1000)[:count]):
            entries[f"materials/vgui/aaa_dmg_hud/{role}_d{place_idx}.vmt"] = build_hud_anim_vmt(
                "hud_digits_anim",
                role,
                fps,
                float(HUD_DIGIT_SLICE_FRAMES) - 1.1,
                blank_frame=digit_blank_idx,
                divisor=div,
            )
    entries.update(build_ui_menu_sfx_entries())
    return entries


def build_addoninfo_txt() -> bytes:
    text = f'''"AddonInfo"
{{
\taddonSteamAppID\t\t550
\taddontitle\t\t"[Vault] Damage & Kill +1 Color HUD ({VERSION_TAG})"
\taddonversion\t\t"{VERSION_NUM}"
\taddonauthor\t\t"GVH / L4D2 Mod Vault"
\taddonDescription\t"3D floating damage (white hit / red headshot), skull +1 kill combo (green common / yellow SI / pink Tank-Witch), circular HP ring, and triple-skull persistent campaign kill counter HUD. Chat: !dmg, !dmgtest, !dmg hud on|off."
\taddonContent_Script\t1
}}
'''
    return text.encode("utf-8")


def build_vscript_nut(all_advances: dict[str, dict[str, float]]) -> bytes:
    style_model_blocks = []
    style_adv_blocks = []
    style_mini_model_blocks = []
    style_mini_adv_blocks = []
    style_micro_model_blocks = []
    style_micro_adv_blocks = []
    style_ring_blocks = []
    for style_name, scfg in OUTLINE_STYLES.items():
        prefix = str(scfg["prefix"])
        r_prefix = RING_PREFIXES[style_name]
        advs = all_advances[style_name]
        m_items = ", ".join(
            f'["{ch}"] = "sprites/aaa_dmg_hud/{prefix}{sfx}.vmt"' for ch, sfx in GLYPH_CHARS
        )
        a_items = ", ".join(f'["{ch}"] = {advs[ch]:.4f}' for ch, _sfx in GLYPH_CHARS)
        mm_items = ", ".join(
            f'["{ch}"] = "sprites/aaa_dmg_hud/m{prefix}{sfx}.vmt"' for ch, sfx in MINI_GLYPH_CHARS
        )
        ma_items = ", ".join(
            f'["{ch}"] = {advs.get(f"m{ch}", advs[ch] * MINI_GLYPH_SCALE):.4f}'
            for ch, _sfx in MINI_GLYPH_CHARS
        )
        um_items = ", ".join(
            f'["{ch}"] = "sprites/aaa_dmg_hud/u{prefix}{sfx}.vmt"' for ch, sfx in MINI_GLYPH_CHARS
        )
        ua_items = ", ".join(
            f'["{ch}"] = {advs.get(f"u{ch}", advs[ch]):.4f}'
            for ch, _sfx in MINI_GLYPH_CHARS
        )
        r_items = ", ".join(
            f'"sprites/aaa_dmg_hud/{r_prefix}{step:02d}.vmt"'
            for step in range(RING_STEPS + 1)
        )
        style_model_blocks.append(f'\t\t\t["{style_name}"] = {{ {m_items} }}')
        style_adv_blocks.append(f'\t\t\t["{style_name}"] = {{ {a_items} }}')
        style_mini_model_blocks.append(f'\t\t\t["{style_name}"] = {{ {mm_items} }}')
        style_mini_adv_blocks.append(f'\t\t\t["{style_name}"] = {{ {ma_items} }}')
        style_micro_model_blocks.append(f'\t\t\t["{style_name}"] = {{ {um_items} }}')
        style_micro_adv_blocks.append(f'\t\t\t["{style_name}"] = {{ {ua_items} }}')
        style_ring_blocks.append(f'\t\t\t["{style_name}"] = [ {r_items} ]')
    model_entries = ",\n".join(style_model_blocks)
    adv_entries = ",\n".join(style_adv_blocks)
    mini_model_entries = ",\n".join(style_mini_model_blocks)
    mini_adv_entries = ",\n".join(style_mini_adv_blocks)
    micro_model_entries = ",\n".join(style_micro_model_blocks)
    micro_adv_entries = ",\n".join(style_micro_adv_blocks)
    ring_entries = ",\n".join(style_ring_blocks)
    script = '''// Pure VPK + VScript 3D Floating Sprite Damage + Green Kill Combo + Circular HP Ring
// Uses single-frame per-glyph and per-step ring Sprite VMTs switched via entity.SetModel().
// Loaded via `[Script_Local]_00_VScript_Loader.vpk`.

if (!("AAA_DmgHud" in getroottable()))
{
\t::AAA_DmgHud <- {
\t\tVERSION = "__VERSION_TAG__",
\t\tPREFS_FILE = "aaa_dmg_hud_prefs.cfg",
\t\tMAX_POOL = 96,
\t\tMAX_ACTIVE_POPUPS = 26,
\t\tMAX_DMG_POPUPS = 20,
\t\tMAX_PER_TARGET_DMG = 16,
\t\tFIRE_DOT_WINDOW = 0.35,
\t\tFIRE_DOT_BATCH = 0.09,
\t\tDEG2RAD = 0.0174532925,
\t\tMODELS = {
__MODEL_ENTRIES__
\t\t},
\t\tADV = {
__ADV_ENTRIES__
\t\t},
\t\tMINI_MODELS = {
__MINI_MODEL_ENTRIES__
\t\t},
\t\tMINI_ADV = {
__MINI_ADV_ENTRIES__
\t\t},
\t\tMICRO_MODELS = {
__MICRO_MODEL_ENTRIES__
\t\t},
\t\tMICRO_ADV = {
__MICRO_ADV_ENTRIES__
\t\t},
\t\tRINGS = {
__RING_ENTRIES__
\t\t},
\t\tCFG = {
\t\t\tenabled = true,
\t\t\tpopup_mode = "all",     // "all" (dmg + k+1) | "dmg" (dmg only, no 3D kill skulls) | "kill" (k+1 only) | "skull" (pure skull icon, no digits)
\t\t\tshow_common_dmg = true,
\t\t\tshow_si_dmg = true,
\t\t\tshow_target_hp = true,
\t\t\thp_ring_mode = "fade",  // "fade" (default: graceful fade-out) | "instant" (clear immediately on kill) | "off"
\t\t\thud_enabled = true,
\t\t\thud_force = false,      // true when user explicitly toggled Kill HUD ON over a conflicting external HUD
\t\t\thud_mode = "kills",     // "kills" = green💀 common + yellow💀 SI + pink💀 Tank/Witch
\t\t\thud_pos = "bot",        // "bot" | "low" | "top" | "tr" | "tl"
\t\t\thud_scale = "1080p",    // "720p" | "1080p" | "2k" | "4k"
\t\t\thud_off_x = 0,          // fine-tune X offset in 1080p-baseline px (-960..+960)
\t\t\thud_off_y = 0,          // fine-tune Y offset in 1080p-baseline px (-540..+540)
\t\t\thud_step = 6,           // nudge step size: 2 | 4 | 6 | 8 | 10 | 20 px
\t\t\tround_report = true,
\t\t\tignore_fire_dot = false,
\t\t\tignore_shove = true,
\t\t\tcombo_window = 2.0,
\t\t\tsize_bias = 0,          // -1 = small, 0 = medium, +1 = large
\t\t\toutline = "light",      // "light" (default) | "bold" | "none"
\t\t\tdmg_anim = "apex",      // "apex" (Hybrid: SI/Boss warm-gold total + mini sparks, default) | "arc" (1:1 compact parabolic fountain)
\t\t\tdmg_alpha = "auto",     // "auto" (default: 100% mid/far, 62% close-range) | "100" | "75" | "50"
\t\t\tdmg_speed = "normal",   // "normal" (1.0x, default) | "fast" (1.35x) | "slow" (0.72x)
\t\t\tmenu_lang = "cn",       // "cn" | "en" (auto-detected on first launch; toggled in menu or via !dmghud cn|en)
\t\t\tlang_manual = false,    // true once player explicitly sets/upgrades menu_lang
\t\t\thm_enabled = true,      // synced with AAA_Hitmarker.CFG.enabled & persisted to disk
\t\t\thm_sound = true,        // derived from hm_vol > 0 (kept synced for backward compatibility)
\t\t\thm_vol = 50,            // hitmarker SFX volume tier: 0 (OFF) | 25 | 50 (default) | 75 | 100
\t\t\tui_sfx = true,          // derived from ui_vol > 0 (kept synced for backward compatibility)
\t\t\tui_vol = 50,            // menu tactile UI button SFX volume tier: 0 (OFF) | 25 | 50 (default) | 75 | 100
\t\t\tdur_dmg = 0.80,
\t\t\tdur_kill = 1.15,
\t\t\tdur_hp = 1.25,
\t\t\t// Color roles: white damage, red headshot, green kills, yellow SI, pink Tank/Witch, amber/orange HP ring
\t\t\tcol_white = [252, 253, 255],
\t\t\tcol_gold = [255, 226, 102],
\t\t\tcol_red = [255, 112, 120],
\t\t\tcol_green = [104, 255, 156],
\t\t\tcol_yellow = [255, 224, 92],
\t\t\tcol_pink = [233, 155, 155],
\t\t\tcol_hp = [255, 194, 64],
\t\t\tcol_hp_low = [255, 132, 48],
\t\t\tcol_zero = [168, 178, 194],
\t\t},
\t\t_pool = [],
\t\t_activePopups = [],
\t\t_thinkEnt = null,
\t\t_lastThinkTime = 0.0,
\t\t_srvTickDt = 0.033333,
\t\t_tickProbed = false,
\t\t_wasProbeTick = false,
\t\t_wasActiveTick = false,
\t\t_interpCache = {},
\t\t_pStats = {},
\t\t_maxHpCache = {},
\t\t_killedBosses = {},
\t\t_killedBossHs = {},
\t\t_bossLastAttacker = {},
\t\t_propOwners = {},
\t\t_killedMeta = {},
\t\t_creditedKills = {},
\t\t_recentBlastSources = [],
\t\t_recentFireSources = [],
\t\t_lastAnonBossTime = -99.0,
\t\t_forcedChallenge = false,
\t\t_hudLastText = "",
\t\t_hudLastKey = "",
\t\t_hudErr = "",
\t\t_pointCmd = null,
\t\t_cmdLastCi = -1,
\t\t_cmdLastSi = -1,
\t\t_cmdLastHi = -1,
\t\t_hudPrimed = false,
\t\t_hudPrimeTime = -99.0,
\t\t_cmdSentCount = 0,
\t\t_vmRestored = false,
\t\t_chapterEntryStats = {},
\t\t_precachedStyles = {},
\t\t_spriteClassPrecached = false,
\t\t_poolBuildScheduled = false,
\t\t_fireBuckets = {},
\t\t_fireLastFlush = {},
\t\t_hasWitchCached = false,
\t\t_witchScanTime = -99.0,
\t\t_menuUntil = {},
\t\t_menuLang = {},
\t\t_langDetected = false,
\t\t_guardScheduled = false,
\t\t_inFinaleEscape = false,
\t\t_hudSuppressed = false,
\t\t_roundStartTime = 0.0,
\t\t_uiSfxPrecached = false,
\t\t_uiSfxPrecachedVols = {},
\t\t_origHudSetLayout = null,
\t\t_origHudPlace = null,
\t\t_inInternalHudApply = false,
\t\t_inInternalHudPlace = false,
\t\t_ownHudFields = {},
\t\t_ownActiveSlots = {},
\t\t_extHudFields = {},
\t\t_extHudPlace = {},
\t\t_lastExtHudTime = -99.0,
\t\t_hudBlanked = false,
\t\t_extHasKillConflict = false,
\t\t_autoYieldHud = false,
\t\t_userForcedHud = false,
\t\t_autoYieldNotified = false,
\t\t_hudConflictNotified = false,
\t\t_hudConflictSlot = -1,
\t\t_hudConflictName = "",
\t\t_lastPlaceCi = "",
\t\t_lastPlaceSi = "",
\t\t_lastPlaceHi = "",
\t\t_lastPlaceHm = false,
\t\t_ourUccFn = null,
\t\t_inUccFallback = false,
\t\t_lastUccTime = -99.0,
\t\t_lastUccArg = "",
\t\t_menuPollUntil = {},
\t\t_lastMenuPoll = -99.0,
\t\t_lastUccByPlayer = {},
\t\t_convarAckWait = {},
\t\t_convarSeenInit = {},
\t\t_lastUiSfx = "nav",
\t\tUI_SFX_FILES = {
\t\t\tnav = "ui_nav.mp3",
\t\t\ton = "ui_on.mp3",
\t\t\toff = "ui_off.mp3",
\t\t\ttick = "ui_tick.mp3",
\t\t\treset = "ui_reset.mp3",
\t\t},
\t\tUI_SFX = {
\t\t\tnav = "ui/aaa_dmg_hud/ui_nav.mp3",
\t\t\ton = "ui/aaa_dmg_hud/ui_on.mp3",
\t\t\toff = "ui/aaa_dmg_hud/ui_off.mp3",
\t\t\ttick = "ui/aaa_dmg_hud/ui_tick.mp3",
\t\t\treset = "ui/aaa_dmg_hud/ui_reset.mp3",
\t\t},
\t};
}
else
{
\t::AAA_DmgHud.VERSION = "__VERSION_TAG__";
\t::AAA_DmgHud.MAX_POOL = 96;
\t::AAA_DmgHud.MAX_ACTIVE_POPUPS <- 26;
\t::AAA_DmgHud.MAX_DMG_POPUPS <- 20;
\t::AAA_DmgHud.MAX_PER_TARGET_DMG <- 16;
\t::AAA_DmgHud.FIRE_DOT_WINDOW <- 0.35;
\t::AAA_DmgHud.FIRE_DOT_BATCH <- 0.09;
\t::AAA_DmgHud._thinkEnt = null;
\t::AAA_DmgHud._lastThinkTime = 0.0;
\tif (!("_srvTickDt" in ::AAA_DmgHud)) ::AAA_DmgHud._srvTickDt <- 0.033333;
\t::AAA_DmgHud._tickProbed <- false;
\t::AAA_DmgHud._wasProbeTick <- false;
\tif (!("_wasActiveTick" in ::AAA_DmgHud)) ::AAA_DmgHud._wasActiveTick <- false;
\tif (!("_interpCache" in ::AAA_DmgHud)) ::AAA_DmgHud._interpCache <- {};
\t::AAA_DmgHud.MODELS = {
__MODEL_ENTRIES__
\t};
\t::AAA_DmgHud.ADV = {
__ADV_ENTRIES__
\t};
\t::AAA_DmgHud.MINI_MODELS <- {
__MINI_MODEL_ENTRIES__
\t};
\t::AAA_DmgHud.MINI_ADV <- {
__MINI_ADV_ENTRIES__
\t};
\t::AAA_DmgHud.MICRO_MODELS <- {
__MICRO_MODEL_ENTRIES__
\t};
\t::AAA_DmgHud.MICRO_ADV <- {
__MICRO_ADV_ENTRIES__
\t};
\t::AAA_DmgHud.RINGS = {
__RING_ENTRIES__
\t};
\tif (!("_maxHpCache" in ::AAA_DmgHud)) ::AAA_DmgHud._maxHpCache <- {};
\tif (!("_killedBosses" in ::AAA_DmgHud)) ::AAA_DmgHud._killedBosses <- {};
\tif (!("_killedBossHs" in ::AAA_DmgHud)) ::AAA_DmgHud._killedBossHs <- {};
\tif (!("_bossLastAttacker" in ::AAA_DmgHud)) ::AAA_DmgHud._bossLastAttacker <- {};
\tif (!("_propOwners" in ::AAA_DmgHud)) ::AAA_DmgHud._propOwners <- {};
\tif (!("_killedMeta" in ::AAA_DmgHud)) ::AAA_DmgHud._killedMeta <- {};
\tif (!("_creditedKills" in ::AAA_DmgHud)) ::AAA_DmgHud._creditedKills <- {};
\tif (!("_recentBlastSources" in ::AAA_DmgHud)) ::AAA_DmgHud._recentBlastSources <- [];
\tif (!("_recentFireSources" in ::AAA_DmgHud)) ::AAA_DmgHud._recentFireSources <- [];
\tif (!("_lastAnonBossTime" in ::AAA_DmgHud)) ::AAA_DmgHud._lastAnonBossTime <- -99.0;
\tif (!("_forcedChallenge" in ::AAA_DmgHud)) ::AAA_DmgHud._forcedChallenge <- false;
\tif (!("_hudLastText" in ::AAA_DmgHud)) ::AAA_DmgHud._hudLastText <- "";
\tif (!("_hudLastKey" in ::AAA_DmgHud)) ::AAA_DmgHud._hudLastKey <- "";
\tif (!("_hudErr" in ::AAA_DmgHud)) ::AAA_DmgHud._hudErr <- "";
\tif (!("_pointCmd" in ::AAA_DmgHud)) ::AAA_DmgHud._pointCmd <- null;
\tif (!("_cmdLastCi" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdLastCi <- -1;
\tif (!("_cmdLastSi" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdLastSi <- -1;
\tif (!("_cmdLastHi" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdLastHi <- -1;
\tif (!("_hudPrimed" in ::AAA_DmgHud)) ::AAA_DmgHud._hudPrimed <- false;
\tif (!("_hudPrimeTime" in ::AAA_DmgHud)) ::AAA_DmgHud._hudPrimeTime <- -99.0;
\tif (!("_cmdSentCount" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdSentCount <- 0;
\tif (!("_vmRestored" in ::AAA_DmgHud)) ::AAA_DmgHud._vmRestored <- false;
\tif (!("_chapterEntryStats" in ::AAA_DmgHud)) ::AAA_DmgHud._chapterEntryStats <- {};
\tif (!("_precachedStyles" in ::AAA_DmgHud)) ::AAA_DmgHud._precachedStyles <- {};
\tif (!("_spriteClassPrecached" in ::AAA_DmgHud)) ::AAA_DmgHud._spriteClassPrecached <- false;
\tif (!("_poolBuildScheduled" in ::AAA_DmgHud)) ::AAA_DmgHud._poolBuildScheduled <- false;
\tif (!("_fireBuckets" in ::AAA_DmgHud)) ::AAA_DmgHud._fireBuckets <- {};
\tif (!("_fireLastFlush" in ::AAA_DmgHud)) ::AAA_DmgHud._fireLastFlush <- {};
\tif (!("_hasWitchCached" in ::AAA_DmgHud)) ::AAA_DmgHud._hasWitchCached <- false;
\tif (!("_witchScanTime" in ::AAA_DmgHud)) ::AAA_DmgHud._witchScanTime <- -99.0;
\tif (!("_menuUntil" in ::AAA_DmgHud)) ::AAA_DmgHud._menuUntil <- {};
\tif (!("_menuLang" in ::AAA_DmgHud)) ::AAA_DmgHud._menuLang <- {};
\tif (!("_langDetected" in ::AAA_DmgHud)) ::AAA_DmgHud._langDetected <- false;
\tif (!("_guardScheduled" in ::AAA_DmgHud)) ::AAA_DmgHud._guardScheduled <- false;
\tif (!("_inFinaleEscape" in ::AAA_DmgHud)) ::AAA_DmgHud._inFinaleEscape <- false;
\tif (!("_hudSuppressed" in ::AAA_DmgHud)) ::AAA_DmgHud._hudSuppressed <- false;
\tif (!("_roundStartTime" in ::AAA_DmgHud)) ::AAA_DmgHud._roundStartTime <- 0.0;
\tif (!("_uiSfxPrecached" in ::AAA_DmgHud)) ::AAA_DmgHud._uiSfxPrecached <- false;
\tif (!("_uiSfxPrecachedVols" in ::AAA_DmgHud)) ::AAA_DmgHud._uiSfxPrecachedVols <- {};
\tif (!("_origHudSetLayout" in ::AAA_DmgHud)) ::AAA_DmgHud._origHudSetLayout <- null;
\tif (!("_origHudPlace" in ::AAA_DmgHud)) ::AAA_DmgHud._origHudPlace <- null;
\tif (!("_inInternalHudApply" in ::AAA_DmgHud)) ::AAA_DmgHud._inInternalHudApply <- false;
\tif (!("_inInternalHudPlace" in ::AAA_DmgHud)) ::AAA_DmgHud._inInternalHudPlace <- false;
\tif (!("_ownHudFields" in ::AAA_DmgHud)) ::AAA_DmgHud._ownHudFields <- {};
\tif (!("_ownActiveSlots" in ::AAA_DmgHud)) ::AAA_DmgHud._ownActiveSlots <- {};
\tif (!("_extHudFields" in ::AAA_DmgHud)) ::AAA_DmgHud._extHudFields <- {};
\tif (!("_extHudPlace" in ::AAA_DmgHud)) ::AAA_DmgHud._extHudPlace <- {};
\tif (!("_lastExtHudTime" in ::AAA_DmgHud)) ::AAA_DmgHud._lastExtHudTime <- -99.0;
\tif (!("_hudBlanked" in ::AAA_DmgHud)) ::AAA_DmgHud._hudBlanked <- false;
\tif (!("_extHasKillConflict" in ::AAA_DmgHud)) ::AAA_DmgHud._extHasKillConflict <- false;
\tif (!("_autoYieldHud" in ::AAA_DmgHud)) ::AAA_DmgHud._autoYieldHud <- false;
\tif (!("_userForcedHud" in ::AAA_DmgHud)) ::AAA_DmgHud._userForcedHud <- false;
\tif (!("_autoYieldNotified" in ::AAA_DmgHud)) ::AAA_DmgHud._autoYieldNotified <- false;
\tif (!("_hudConflictNotified" in ::AAA_DmgHud)) ::AAA_DmgHud._hudConflictNotified <- false;
\tif (!("_hudConflictSlot" in ::AAA_DmgHud)) ::AAA_DmgHud._hudConflictSlot <- -1;
\tif (!("_hudConflictName" in ::AAA_DmgHud)) ::AAA_DmgHud._hudConflictName <- "";
\tif (!("_lastPlaceCi" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceCi <- "";
\tif (!("_lastPlaceSi" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceSi <- "";
\tif (!("_lastPlaceHi" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceHi <- "";
\tif (!("_lastPlaceHm" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceHm <- false;
\tif (!("_ourUccFn" in ::AAA_DmgHud)) ::AAA_DmgHud._ourUccFn <- null;
\tif (!("_inUccFallback" in ::AAA_DmgHud)) ::AAA_DmgHud._inUccFallback <- false;
\tif (!("_lastUccTime" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUccTime <- -99.0;
\tif (!("_lastUccArg" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUccArg <- "";
\tif (!("_menuPollUntil" in ::AAA_DmgHud)) ::AAA_DmgHud._menuPollUntil <- {};
\tif (!("_lastMenuPoll" in ::AAA_DmgHud)) ::AAA_DmgHud._lastMenuPoll <- -99.0;
\tif (!("_lastUccByPlayer" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUccByPlayer <- {};
\tif (!("_convarAckWait" in ::AAA_DmgHud)) ::AAA_DmgHud._convarAckWait <- {};
\tif (!("_convarSeenInit" in ::AAA_DmgHud)) ::AAA_DmgHud._convarSeenInit <- {};
\tif (!("_lastUiSfx" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUiSfx <- "nav";
\t::AAA_DmgHud.UI_SFX_FILES <- {
\t\tnav = "ui_nav.mp3",
\t\ton = "ui_on.mp3",
\t\toff = "ui_off.mp3",
\t\ttick = "ui_tick.mp3",
\t\treset = "ui_reset.mp3",
\t};
\t::AAA_DmgHud.UI_SFX <- {
\t\tnav = "ui/aaa_dmg_hud/ui_nav.mp3",
\t\ton = "ui/aaa_dmg_hud/ui_on.mp3",
\t\toff = "ui/aaa_dmg_hud/ui_off.mp3",
\t\ttick = "ui/aaa_dmg_hud/ui_tick.mp3",
\t\treset = "ui/aaa_dmg_hud/ui_reset.mp3",
\t};
\tif (!("col_pink" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.col_pink <- [233, 155, 155];
\tif (!("col_gold" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.col_gold <- [255, 226, 102];
\tif (!("dmg_anim" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.dmg_anim <- "apex";
\tif (!("dmg_alpha" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.dmg_alpha <- "auto";
\tif (!("dmg_speed" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.dmg_speed <- "normal";
\tif (!("hp_ring_mode" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hp_ring_mode <- ::AAA_DmgHud.CFG.show_target_hp ? "fade" : "off";
\tif (!("hud_enabled" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_enabled <- true;
\tif (!("hud_force" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_force <- false;
\tif (!("hud_mode" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_mode <- "kills";
\tif (!("hud_pos" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_pos <- "bot";
\tif (!("hud_scale" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_scale <- "1080p";
\tif (!("hud_off_x" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_off_x <- 0;
\tif (!("hud_off_y" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_off_y <- 0;
\tif (!("hud_step" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_step <- 6;
\tif (!("popup_mode" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.popup_mode <- "all";
\tif (!("menu_lang" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.menu_lang <- "cn";
\tif (!("lang_manual" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.lang_manual <- false;
\tif (!("hm_enabled" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hm_enabled <- true;
\tif (!("hm_sound" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hm_sound <- true;
\tif (!("hm_vol" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hm_vol <- 50;
\tif (!("ui_sfx" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.ui_sfx <- true;
\tif (!("ui_vol" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.ui_vol <- 50;
\tif (!("PREFS_FILE" in ::AAA_DmgHud)) ::AAA_DmgHud.PREFS_FILE <- "aaa_dmg_hud_prefs.cfg";
}

::AAA_DmgHud.ScheduleCode <- function(code, delay)
{
\tlocal w = Entities.First();
\tif (w != null && w.IsValid())
\t{
\t\tDoEntFire("!self", "RunScriptCode", code, delay, null, w);
\t}
\telse
\t{
\t\tEntFire("worldspawn", "RunScriptCode", code, delay);
\t}
};

::AAA_DmgHud.GetStyle <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal s = self.CFG.outline;
\tif (s in self.MODELS) return s;
\treturn "light";
};

::AAA_DmgHud.PrecacheStyleAssets <- function(styleName)
{
\tlocal self = ::AAA_DmgHud;
\tif (!(styleName in self.MODELS) || (styleName in self._precachedStyles)) return;
\tlocal didEnt = self._spriteClassPrecached;
\tforeach (tbl in [self.MODELS[styleName], self.MINI_MODELS[styleName], self.MICRO_MODELS[styleName], self.RINGS[styleName]])
\t{
\t\tforeach (_, mPath in tbl)
\t\t{
\t\t\ttry
\t\t\t{
\t\t\t\tif (!IsModelPrecached(mPath)) PrecacheModel(mPath);
\t\t\t}
\t\t\tcatch (e)
\t\t\t{
\t\t\t\ttry { PrecacheModel(mPath); } catch (e0) {}
\t\t\t}
\t\t\tif (!didEnt)
\t\t\t{
\t\t\t\ttry { PrecacheEntityFromTable("env_sprite", { model = mPath }); didEnt = true; } catch (e2) {}
\t\t\t}
\t\t}
\t}
\tself._spriteClassPrecached = didEnt;
\tself._precachedStyles[styleName] <- true;
};

::AAA_DmgHud.PrecacheAssets <- function()
{
\tlocal self = ::AAA_DmgHud;
\tself.PrecacheStyleAssets(self.GetStyle());
};

::AAA_DmgHud.IsHumanSurvivor <- function(ent)
{
\tif (ent == null) return false;
\ttry
\t{
\t\tif (!ent.IsValid()) return false;
\t\tif (!ent.IsPlayer()) return false;
\t\tif (!ent.IsSurvivor()) return false;
\t\tif (IsPlayerABot(ent)) return false;
\t\treturn true;
\t}
\tcatch (e) {}
\treturn false;
};

::AAA_DmgHud.IsShoveDamage <- function(attacker, dmgType)
{
\tif (dmgType != 128) return false;
\tlocal aw = attacker.GetActiveWeapon();
\tif (aw != null && aw.IsValid())
\t{
\t\tif (aw.GetClassname() == "weapon_melee" && NetProps.GetPropInt(aw, "m_bInMeleeSwing") > 0)
\t\t\treturn false;
\t}
\treturn true;
};

::AAA_DmgHud.HasLiveWitch <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tif ((now - self._witchScanTime) < 0.45) return self._hasWitchCached;
\tself._witchScanTime = now;
\tself._hasWitchCached = (Entities.FindByClassname(null, "witch") != null);
\treturn self._hasWitchCached;
};

::AAA_DmgHud.GetEntityWorldAnchor <- function(ent)
{
\tif (ent == null || !ent.IsValid()) return null;
\ttry
\t{
\t\treturn ent.EyePosition() + Vector(0, 0, 4);
\t}
\tcatch (e) {}
\treturn ent.GetOrigin() + Vector(0, 0, 56);
};

::AAA_DmgHud.GetCameraBasis <- function(player)
{
\tlocal self = ::AAA_DmgHud;
\tlocal ang = player.EyeAngles();
\tlocal pitch = ang.x * self.DEG2RAD;
\tlocal yaw = ang.y * self.DEG2RAD;
\tlocal cp = cos(pitch);
\tlocal sp = sin(pitch);
\tlocal cy = cos(yaw);
\tlocal sy = sin(yaw);
\treturn {
\t\tfwd = Vector(cp * cy, cp * sy, -sp),
\t\tright = Vector(sy, -cy, 0.0),
\t\tup = Vector(sp * cy, sp * sy, cp),
\t};
};

::AAA_DmgHud.CreatePooledSprite <- function(slotIdx, modelKey, modelPath)
{
\tlocal ent = null;
\ttry
\t{
\t\tent = SpawnEntityFromTable("env_sprite", {
\t\t\ttargetname = "_aaa_dmg_sp_" + slotIdx,
\t\t\tmodel = modelPath,
\t\t\trendermode = "2",
\t\t\trenderfx = "0",
\t\t\trenderamt = "0",
\t\t\trendercolor = "255 255 255",
\t\t\tframerate = "0",
\t\t\tscale = "0.28",
\t\t\tHDRColorScale = "1.0",
\t\t\tGlowProxySize = "2.0",
\t\t\tspawnflags = "0",
\t\t\torigin = Vector(0, 0, -4096),
\t\t});
\t}
\tcatch (e)
\t{
\t\treturn null;
\t}
\tif (ent == null || !ent.IsValid()) return null;
\tNetProps.SetPropInt(ent, "m_nRenderMode", 2);
\tNetProps.SetPropInt(ent, "m_nBrightness", 0);
\treturn {
\t\tidx = slotIdx,
\t\tent = ent,
\t\tmodelKey = modelKey,
\t\tcolStr = "255 255 255",
\t\tinUse = false,
\t\tvisible = false,
\t\thideAt = -10.0,
\t};
};

::AAA_DmgHud.HideSlot <- function(slot, now)
{
\tslot.inUse = false;
\tlocal ent = slot.ent;
\tif (ent == null || !ent.IsValid())
\t{
\t\tslot.visible = false;
\t\treturn;
\t}
\tif (!slot.visible) return;
\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.0);
\tNetProps.SetPropFloat(ent, "m_flScaleTime", 0.0);
\tNetProps.SetPropInt(ent, "m_nBrightness", 0);
\tent.__KeyValueFromInt("renderamt", 0);
\tDoEntFire("!self", "HideSprite", "", 0.0, null, ent);
\tslot.visible = false;
\tslot.hideAt = now;
};

::AAA_DmgHud.PruneDeadPool <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal kept = [];
\tforeach (slot in self._pool)
\t{
\t\tif (slot.ent != null && slot.ent.IsValid())
\t\t{
\t\t\tkept.append(slot);
\t\t}
\t}
\tself._pool = kept;
};

::AAA_DmgHud.EnsureWarmPool <- function(count = 16, maxPerTick = 6)
{
\tlocal self = ::AAA_DmgHud;
\tself.PrecacheAssets();
\tself.PruneDeadPool();
\tif (count > self.MAX_POOL) count = self.MAX_POOL;
\tlocal st = self.GetStyle();
\tlocal mapTbl = self.MODELS[st];
\tlocal seedChars = ["-", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "+"];
\tlocal created = 0;
\twhile (self._pool.len() < count && created < maxPerTick)
\t{
\t\tlocal ch = seedChars[self._pool.len() % seedChars.len()];
\t\tlocal s = self.CreatePooledSprite(self._pool.len(), st + ":" + ch, mapTbl[ch]);
\t\tif (s == null) break;
\t\tself._pool.append(s);
\t\tcreated += 1;
\t}
\tif (self._pool.len() < count && !self._poolBuildScheduled)
\t{
\t\tself._poolBuildScheduled = true;
\t\tself.ScheduleCode("::AAA_DmgHud._ContinueWarmPool(" + count + ")", 0.06);
\t}
};

::AAA_DmgHud._ContinueWarmPool <- function(targetCount)
{
\tlocal self = ::AAA_DmgHud;
\tself._poolBuildScheduled = false;
\tself.EnsureWarmPool(targetCount, 6);
};

::AAA_DmgHud.AcquireSlots <- function(targetKeys, targetModels)
{
\tlocal self = ::AAA_DmgHud;
\tlocal needed = targetKeys.len();
\tlocal now = Time();
\tlocal result = array(needed, null);
\tlocal remaining = needed;

\t// Single-pass pool scan: match exact cached glyph models first, keep general/recent fallbacks, avoid closure/array churn
\tlocal anyFree = [];
\tlocal recentFree = [];
\tlocal reuseCooldown = self._srvTickDt * 2.2;
\tif (reuseCooldown < 0.04) reuseCooldown = 0.04;
\tlocal hasDead = false;
\tforeach (slot in self._pool)
\t{
\t\tlocal ent = slot.ent;
\t\tif (ent == null || !ent.IsValid())
\t\t{
\t\t\thasDead = true;
\t\t\tcontinue;
\t\t}
\t\tif (slot.inUse) continue;
\t\tif ((now - slot.hideAt) <= reuseCooldown)
\t\t{
\t\t\trecentFree.append(slot);
\t\t\tcontinue;
\t\t}

\t\tlocal claimed = false;
\t\tif (remaining > 0)
\t\t{
\t\t\tfor (local i = 0; i < needed; i += 1)
\t\t\t{
\t\t\t\tif (result[i] == null && targetKeys[i] == slot.modelKey)
\t\t\t\t{
\t\t\t\t\tslot.inUse = true;
\t\t\t\t\tresult[i] = slot;
\t\t\t\t\tremaining -= 1;
\t\t\t\t\tclaimed = true;
\t\t\t\t\tbreak;
\t\t\t\t}
\t\t\t}
\t\t}
\t\tif (!claimed) anyFree.append(slot);
\t}
\tif (hasDead) self.PruneDeadPool();

\tlocal anyIdx = 0;
\tfor (local i = 0; i < needed && anyIdx < anyFree.len(); i += 1)
\t{
\t\tif (result[i] != null) continue;
\t\tlocal sl = anyFree[anyIdx];
\t\tanyIdx += 1;
\t\tsl.inUse = true;
\t\tresult[i] = sl;
\t\tremaining -= 1;
\t}

\tif (remaining > 0)
\t{
\t\tfor (local i = 0; i < needed && self._pool.len() < self.MAX_POOL; i += 1)
\t\t{
\t\t\tif (result[i] != null) continue;
\t\t\tlocal ns = self.CreatePooledSprite(self._pool.len(), targetKeys[i], targetModels[i]);
\t\t\tif (ns == null) break;
\t\t\tns.inUse = true;
\t\t\tself._pool.append(ns);
\t\t\tresult[i] = ns;
\t\t\tremaining -= 1;
\t\t}
\t}

\tif (remaining > 0 && recentFree.len() > 0)
\t{
\t\tlocal recIdx = 0;
\t\tfor (local i = 0; i < needed && recIdx < recentFree.len(); i += 1)
\t\t{
\t\t\tif (result[i] != null) continue;
\t\t\tlocal sl = recentFree[recIdx];
\t\t\trecIdx += 1;
\t\t\tsl.inUse = true;
\t\t\tresult[i] = sl;
\t\t\tremaining -= 1;
\t\t}
\t}

\t// Evict oldest active popups only if pool is completely saturated
\tlocal nextNeed = 0;
\twhile (nextNeed < needed && self._activePopups.len() > 0)
\t{
\t\twhile (nextNeed < needed && result[nextNeed] != null) nextNeed += 1;
\t\tif (nextNeed >= needed) break;
\t\tlocal old = self._activePopups[0];
\t\tself._activePopups.remove(0);
\t\tforeach (sItem in old.items)
\t\t{
\t\t\tlocal sl = sItem.slot;
\t\t\tif (sl.ent == null || !sl.ent.IsValid()) continue;
\t\t\twhile (nextNeed < needed && result[nextNeed] != null) nextNeed += 1;
\t\t\tif (nextNeed < needed)
\t\t\t{
\t\t\t\tsl.inUse = true;
\t\t\t\tresult[nextNeed] = sl;
\t\t\t\tnextNeed += 1;
\t\t\t}
\t\t\telse
\t\t\t{
\t\t\t\tself.HideSlot(sl, now);
\t\t\t}
\t\t}
\t}

\tlocal out = [];
\tforeach (sl in result)
\t{
\t\tif (sl != null) out.append(sl);
\t}
\treturn out;
};

::AAA_DmgHud.RetirePopupAt <- function(idx, now)
{
\tlocal self = ::AAA_DmgHud;
\tlocal p = self._activePopups[idx];
\tforeach (item in p.items)
\t{
\t\tself.HideSlot(item.slot, now);
\t}
\tself._activePopups.remove(idx);
};

::AAA_DmgHud.RetirePopupTag <- function(ownerIdx, tag)
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tfor (local i = self._activePopups.len() - 1; i >= 0; i -= 1)
\t{
\t\tlocal p = self._activePopups[i];
\t\tif (p.ownerIdx == ownerIdx && p.tag == tag)
\t\t{
\t\t\tself.RetirePopupAt(i, now);
\t\t}
\t}
};

::AAA_DmgHud.VecDot <- function(a, b)
{
\treturn a.x * b.x + a.y * b.y + a.z * b.z;
};

::AAA_DmgHud.StartFastRetire <- function(p, now, fadeDur = 0.11)
{
\tlocal targetDie = now + fadeDur;
\tif (p.retiring && p.dieAt <= targetDie) return;
\tp.retiring = true;
\tif (p.dieAt > targetDie) p.dieAt = targetDie;
\tp.fadeStarted = true;
\tforeach (item in p.items)
\t{
\t\tlocal ent = item.slot.ent;
\t\tif (ent == null || !ent.IsValid()) continue;
\t\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", fadeDur);
\t\tNetProps.SetPropInt(ent, "m_nBrightness", 0);
\t}
};

::AAA_DmgHud.GetPlayerInterpPad <- function(ownerIdx, now)
{
\tlocal self = ::AAA_DmgHud;
\tif (ownerIdx in self._interpCache)
\t{
\t\tlocal ent = self._interpCache[ownerIdx];
\t\tif ((now - ent.t) < 1.0) return ent.pad;
\t}
\tlocal tickDt = self._srvTickDt;
\tlocal lerp = (tickDt > 0.020) ? 0.10 : 0.02;
\ttry
\t{
\t\tlocal sInterp = Convars.GetClientConvarValue("cl_interp", ownerIdx);
\t\tlocal sRatio = Convars.GetClientConvarValue("cl_interp_ratio", ownerIdx);
\t\tlocal sUp = Convars.GetClientConvarValue("cl_updaterate", ownerIdx);
\t\tlocal ci = (sInterp != null && sInterp != "") ? sInterp.tofloat() : 0.1;
\t\tlocal cr = (sRatio != null && sRatio != "") ? sRatio.tofloat() : 2.0;
\t\tlocal cu = (sUp != null && sUp != "") ? sUp.tofloat() : 30.0;
\t\tif (cu < 10.0) cu = 10.0;
\t\tlocal ratioLerp = (cr > 0.0) ? (cr / cu) : 0.0;
\t\tlerp = (ci > ratioLerp) ? ci : ratioLerp;
\t}
\tcatch (e) {}
\tif (lerp < 0.0) lerp = 0.0;
\telse if (lerp > 0.25) lerp = 0.25;
\t// client.dll GetInterpolationAmount ~= lerp + 1 tick; pad lifetime beyond ~25ms baseline
\t// so full Hermite rise completes cleanly before HideSprite at any tickrate / cl_interp setting.
\tlocal pad = (lerp + tickDt) - 0.025;
\tif (pad < 0.0) pad = 0.0;
\telse if (pad > 0.18) pad = 0.18;
\tself._interpCache[ownerIdx] <- { t = now, pad = pad };
\treturn pad;
};

::AAA_DmgHud.EvalRiseT <- function(t, smoothLaunch = false)
{
\tif (t <= 0.0) return 0.0;
\tif (t >= 1.0) return 1.0;
\t// Gentle monotonic ease-out (1.28 -> 0.72 velocity ratio): brisk immediate launch so rapid hits
\t// clear the spawn zone cleanly even under 100ms 30-Tick lerp with zero top-of-arc catch-up.
\treturn t * (1.28 - 0.28 * t);
};

::AAA_DmgHud.ChooseDmgArcParams <- function(st, targetKey, hasKill, now, isMiniSpark = false)
{
\tif (!("dmgArcSeq" in st)) st.dmgArcSeq <- 0;
\tif (!("dmgArcTarget" in st)) st.dmgArcTarget <- 0;
\tif (!("dmgArcTime" in st)) st.dmgArcTime <- -99.0;
\tif (targetKey <= 0 || st.dmgArcTarget != targetKey || (now - st.dmgArcTime) > 0.65)
\t{
\t\tst.dmgArcSeq = 0;
\t}
\tlocal idx = st.dmgArcSeq;
\tst.dmgArcSeq += 1;
\tst.dmgArcTarget = targetKey;
\tst.dmgArcTime = now;

\tif (isMiniSpark)
\t{
\t\t// Compact 0.72x ember plume emerging right from behind warm-gold cumulative total (tight stacked overlap).
\t\tlocal sVx = [1.85, 2.75, 1.35, 2.35, 3.05, 1.65];
\t\tlocal sVy = [3.95, 3.25, 4.45, 3.60, 2.95, 4.20];
\t\tlocal sDx = [ 0.04,  0.16, -0.10,  0.10,  0.20, -0.04];
\t\tlocal sDy = [ 0.04, -0.06,  0.16,  0.00, -0.08,  0.12];
\t\tlocal k = idx % 6;
\t\tlocal j = (((idx * 37 + 13) % 100) / 100.0 - 0.5) * 0.22;
\t\treturn {
\t\t\tvx = sVx[k] + j * 0.65,
\t\t\tvy = sVy[k] + j * 0.55,
\t\t\tgrav = 8.4,
\t\t\tdx = sDx[k] + j * 0.22,
\t\t\tdy = sDy[k],
\t\t\tdur = 0.48,
\t\t\talign = 0,
\t\t};
\t}

\tif (hasKill)
\t{
\t\t// Reserve left side strictly for k+N skull combo: compact 1:1 right-curving arcs.
\t\tlocal kPat = [0.34, 0.84, 0.52, 0.96, 0.28, 0.68];
\t\tlocal pVal = kPat[idx % kPat.len()];
\t\tlocal j = (((idx * 43 + 11) % 100) / 100.0 - 0.5) * 0.16;
\t\tlocal dir = pVal + j;
\t\tif (dir < 0.22) dir = 0.22;
\t\treturn {
\t\t\tvx = dir * 3.45 + 0.62,
\t\t\tvy = 4.85 + ((idx * 29) % 36) * 0.030,
\t\t\tgrav = 9.95,
\t\t\tdx = 0.46 + (dir - 0.22) * 0.25,
\t\t\tdy = 0.50 + ((idx % 3) - 1) * 0.14,
\t\t\tdur = 0.74,
\t\t\talign = 1,
\t\t};
\t}

\t// 1:1 HTML-calibrated compact parabolic fountain (scaled by real visible glyph cap-height):
\t// bursts from a tight central cluster with natural newest-on-top layered overlap.
\tlocal pat = [0.25, 0.85, -0.45, 0.55, -0.80, 0.10, 0.95, -0.25];
\tlocal pVal = pat[idx % pat.len()];
\tlocal j = (((idx * 53 + 17) % 100) / 100.0 - 0.5) * 0.24;
\tlocal dir = pVal + j;
\treturn {
\t\tvx = dir * 3.85 + 0.52,
\t\tvy = 4.75 + ((idx * 29) % 42) * 0.030,
\t\tgrav = 9.95,
\t\tdx = 0.44 + dir * 0.48,
\t\tdy = 0.50 + ((idx % 3) - 1) * 0.15,
\t\tdur = 0.74,
\t\talign = 0,
\t};
};

::AAA_DmgHud.BumpDmgDepthLayers <- function(ownerIdx, targetKey, maxDepth)
{
\tlocal self = ::AAA_DmgHud;
\tforeach (p in self._activePopups)
\t{
\t\tif (p.ownerIdx != ownerIdx || p.tag != "dmg") continue;
\t\tif (targetKey > 0 && p.targetKey != targetKey) continue;
\t\tif (p.depthLayers < maxDepth) p.depthLayers += 1;
\t}
};

::AAA_DmgHud.TrimPerTargetDmg <- function(targetKey, maxKeep, now)
{
\tlocal self = ::AAA_DmgHud;
\tif (targetKey <= 0 || maxKeep <= 0) return;
\tlocal live = [];
\tforeach (p in self._activePopups)
\t{
\t\tif (p.tag == "dmg" && p.targetKey == targetKey && !p.retiring)
\t\t{
\t\t\tlive.append(p);
\t\t}
\t}
\twhile (live.len() >= maxKeep)
\t{
\t\tself.StartFastRetire(live[0], now, 0.14);
\t\tlive.remove(0);
\t}
};

::AAA_DmgHud.FindEvictIdx <- function(wantTag)
{
\tlocal self = ::AAA_DmgHud;
\tlocal firstAny = -1;
\tlocal firstDmg = -1;
\tfor (local i = 0; i < self._activePopups.len(); i += 1)
\t{
\t\tlocal p = self._activePopups[i];
\t\tif (wantTag != "" && p.tag != wantTag) continue;
\t\tif (firstAny < 0) firstAny = i;
\t\tif (wantTag == "" && p.tag == "dmg" && firstDmg < 0) firstDmg = i;
\t\tif (p.retiring) return i;
\t}
\tif (wantTag == "" && firstDmg >= 0) return firstDmg;
\treturn firstAny;
};

::AAA_DmgHud.EnforcePopupBudget <- function(tag, now)
{
\tlocal self = ::AAA_DmgHud;
\tif (tag == "dmg")
\t{
\t\tlocal dmgCount = 0;
\t\tforeach (p in self._activePopups)
\t\t{
\t\t\tif (p.tag == "dmg") dmgCount += 1;
\t\t}
\t\twhile (dmgCount >= self.MAX_DMG_POPUPS)
\t\t{
\t\t\tlocal rmIdx = self.FindEvictIdx("dmg");
\t\t\tif (rmIdx < 0) break;
\t\t\tself.RetirePopupAt(rmIdx, now);
\t\t\tdmgCount -= 1;
\t\t}
\t}
\twhile (self._activePopups.len() >= self.MAX_ACTIVE_POPUPS)
\t{
\t\tlocal rmIdx = self.FindEvictIdx("");
\t\tif (rmIdx < 0) break;
\t\tself.RetirePopupAt(rmIdx, now);
\t}
};

::AAA_DmgHud.EnsureThinker <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tif (self._thinkEnt != null && self._thinkEnt.IsValid() && self._lastThinkTime > 0.0 && (now - self._lastThinkTime) < 0.4)
\t{
\t\treturn self._thinkEnt;
\t}

\tlocal tname = "_aaa_dmg_thinker";
\tlocal ent = Entities.FindByName(null, tname);
\tif (ent == null || !ent.IsValid())
\t{
\t\ttry
\t\t{
\t\t\tent = SpawnEntityFromTable("info_target", { targetname = tname });
\t\t}
\t\tcatch (e)
\t\t{
\t\t\treturn null;
\t\t}
\t}
\tif (ent != null && ent.IsValid())
\t{
\t\tent.ValidateScriptScope();
\t\tlocal sc = ent.GetScriptScope();
\t\tsc.DmgHudThink <- function() {
\t\t\treturn ::AAA_DmgHud.TickPopups();
\t\t};
\t\tAddThinkToEnt(ent, "DmgHudThink");
\t\tself._thinkEnt = ent;
\t\tself._lastThinkTime = now;
\t}
\treturn ent;
};

::AAA_DmgHud.TickPopups <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tlocal rawDt = (self._lastThinkTime > 0.0) ? (now - self._lastThinkTime) : self._srvTickDt;
\tif (self._wasActiveTick && rawDt >= 0.005 && rawDt <= 0.045)
\t{
\t\tif (!self._tickProbed)
\t\t{
\t\t\tself._srvTickDt = rawDt;
\t\t\tself._tickProbed = true;
\t\t}
\t\telse
\t\t{
\t\t\tself._srvTickDt = self._srvTickDt * 0.7 + rawDt * 0.3;
\t\t}
\t}
\tlocal dt = rawDt;
\tif (dt < 0.002) dt = 0.01;
\telse if (dt > 0.05) dt = 0.05;
\tlocal lowTick = (self._srvTickDt > 0.020);
\tlocal pushAlpha = dt * 15.0;
\tif (lowTick && pushAlpha > 0.45) pushAlpha = 0.45;
\telse if (pushAlpha > 1.0) pushAlpha = 1.0;
\tself._lastThinkTime = now;
\tself.PollMenuConvarCommands(now);
\t// Measure exact server interval_per_tick on first 2 idle ticks, then sleep light when idle;
\t// when popups are active, run every server tick (30Hz @ 30-tick, 100Hz @ 100-tick) to feed uniform
\t// samples into client-side CInterpolatedVar Hermite interpolation via SetLocalOrigin().
\tif (self._activePopups.len() == 0)
\t{
\t\tself._wasActiveTick = false;
\t\tif (!self._tickProbed)
\t\t{
\t\t\tif (!self._wasProbeTick)
\t\t\t{
\t\t\t\tself._wasProbeTick = true;
\t\t\t\treturn 0.001;
\t\t\t}
\t\t\tif (rawDt >= 0.005 && rawDt <= 0.045)
\t\t\t{
\t\t\t\tself._srvTickDt = rawDt;
\t\t\t\tself._tickProbed = true;
\t\t\t}
\t\t\tself._wasProbeTick = false;
\t\t}
\t\treturn 0.04;
\t}
\tself._wasActiveTick = true;

\tlocal nextList = [];
\tforeach (p in self._activePopups)
\t{
\t\tif (now >= p.dieAt)
\t\t{
\t\t\tforeach (item in p.items)
\t\t\t{
\t\t\t\tself.HideSlot(item.slot, now);
\t\t\t}
\t\t\tcontinue;
\t\t}

\t\tlocal motion = ("motion" in p) ? p.motion : "rise";
\t\tif (motion == "cum")
\t\t{
\t\t\t// Style B (Apex Hybrid): anchored warm-gold rolling cumulative total with smooth target tracking,
\t\t\t// crit red flash + 0.12s scale punch, per-digit Tick-0 snap safety, and gentle idle float-away.
\t\t\tif (p.isCritCol && !p.retiring && now >= p.critUntil)
\t\t\t{
\t\t\t\tlocal goldStr = format("%d %d %d", self.CFG.col_gold[0], self.CFG.col_gold[1], self.CFG.col_gold[2]);
\t\t\t\tforeach (item in p.items)
\t\t\t\t{
\t\t\t\t\tlocal sl = item.slot;
\t\t\t\t\tif (sl.ent != null && sl.ent.IsValid() && sl.visible)
\t\t\t\t\t{
\t\t\t\t\t\t// KeyValue("rendercolor", "R G B") resets m_clrRender.a to 0 in server.dll; restore renderamt=255
\t\t\t\t\t\t// (m_nBrightness already carries p.peakAlpha so renderamt stays 255 to avoid double-alpha dimming).
\t\t\t\t\t\tsl.ent.__KeyValueFromString("rendercolor", goldStr);
\t\t\t\t\t\tsl.ent.__KeyValueFromInt("renderamt", 255);
\t\t\t\t\t\tsl.colStr <- goldStr;
\t\t\t\t\t}
\t\t\t\t}
\t\t\t\tp.isCritCol = false;
\t\t\t}

\t\t\tlocal startFloatFade = false;
\t\t\tlocal floatFadeDur = 0.34;
\t\t\tif (!p.cumFloating && now >= p.floatAt)
\t\t\t{
\t\t\t\tp.cumFloating = true;
\t\t\t\tp.floatStart = now;
\t\t\t\tp.trackEnt = null;
\t\t\t\tif (!p.fadeStarted)
\t\t\t\t{
\t\t\t\t\tstartFloatFade = true;
\t\t\t\t\tlocal remF = p.dieAt - now;
\t\t\t\t\tfloatFadeDur = (remF < 0.08) ? 0.08 : remF;
\t\t\t\t\tp.fadeStarted = true;
\t\t\t\t}
\t\t\t}

\t\t\tlocal drawOrigin = p.curOrigin;
\t\t\tif (!p.cumFloating)
\t\t\t{
\t\t\t\tif (p.trackEnt != null && p.trackEnt.IsValid())
\t\t\t\t{
\t\t\t\t\tlocal alive = true;
\t\t\t\t\tif (p.trackEnt.IsPlayer())
\t\t\t\t\t{
\t\t\t\t\t\tif (p.trackEnt.GetHealth() <= 0 || p.trackEnt.IsIncapacitated()) alive = false;
\t\t\t\t\t}
\t\t\t\t\telse
\t\t\t\t\t{
\t\t\t\t\t\tif (p.trackEnt.GetHealth() <= 0) alive = false;
\t\t\t\t\t}
\t\t\t\t\tif (!alive)
\t\t\t\t\t{
\t\t\t\t\t\tp.trackEnt = null;
\t\t\t\t\t\tp.targetDead = true;
\t\t\t\t\t\tlocal deadHold = 0.38 / self.GetDmgSpeedMult();
\t\t\t\t\t\tif (p.floatAt > now + deadHold)
\t\t\t\t\t\t{
\t\t\t\t\t\t\tp.floatAt = now + deadHold;
\t\t\t\t\t\t\tp.dieAt = p.floatAt + p.floatDur + p.interpPad;
\t\t\t\t\t\t}
\t\t\t\t\t}
\t\t\t\t\telse
\t\t\t\t\t{
\t\t\t\t\t\tlocal liveRaw = self.GetEntityWorldAnchor(p.trackEnt);
\t\t\t\t\t\tif (liveRaw != null)
\t\t\t\t\t\t{
\t\t\t\t\t\t\tlocal fOff = ("frontOffset" in p) ? p.frontOffset : 0.0;
\t\t\t\t\t\t\tlocal ePull = ("eyePull" in p) ? p.eyePull : 16.0;
\t\t\t\t\t\t\tlocal wantOrig = liveRaw + p.eyeDir * (ePull + fOff) + p.camRight * (0.46 * p.unit) + p.upDir * (0.58 * p.unit);
\t\t\t\t\t\t\tlocal trackA = dt * 14.0;
\t\t\t\t\t\t\tif (trackA > 0.65) trackA = 0.65;
\t\t\t\t\t\t\tp.curOrigin = p.curOrigin + (wantOrig - p.curOrigin) * trackA;
\t\t\t\t\t\t\tdrawOrigin = p.curOrigin;
\t\t\t\t\t\t}
\t\t\t\t\t}
\t\t\t\t}
\t\t\t}
\t\t\telse
\t\t\t{
\t\t\t\tlocal ft = (p.floatDur > 0.0) ? ((now - p.floatStart) / p.floatDur) : 1.0;
\t\t\t\tif (ft < 0.0) ft = 0.0;
\t\t\t\telse if (ft > 1.25) ft = 1.25;
\t\t\t\tlocal easeF = ft * (1.28 - 0.28 * ft);
\t\t\t\tdrawOrigin = p.curOrigin + p.upDir * (1.45 * p.unit * easeF);
\t\t\t}

\t\t\tlocal doPunchRet = (p.needPunch && !p.punchSent && now > p.punchTick + 0.0001);
\t\t\tforeach (item in p.items)
\t\t\t{
\t\t\t\tlocal ent = item.slot.ent;
\t\t\t\tif (ent == null || !ent.IsValid()) continue;
\t\t\t\tif (now <= item.spawnTick + 0.0001) continue;
\t\t\t\tif (!item.noInterpCleared)
\t\t\t\t{
\t\t\t\t\tlocal fxC = NetProps.GetPropInt(ent, "m_fEffects");
\t\t\t\t\tif ((fxC & 8) != 0) NetProps.SetPropInt(ent, "m_fEffects", fxC & (~8));
\t\t\t\t\titem.noInterpCleared = true;
\t\t\t\t}
\t\t\t\tif (doPunchRet)
\t\t\t\t{
\t\t\t\t\tNetProps.SetPropFloat(ent, "m_flScaleTime", 0.12);
\t\t\t\t\tNetProps.SetPropFloat(ent, "m_flSpriteScale", p.targetScale);
\t\t\t\t}
\t\t\t\tlocal tPos = drawOrigin + p.camRight * item.charOff;
\t\t\t\tlocal lpC = item.lastPos;
\t\t\t\tlocal movedC = (lpC == null);
\t\t\t\tif (!movedC)
\t\t\t\t{
\t\t\t\t\tlocal dxC = tPos.x - lpC.x;
\t\t\t\t\tlocal dyC = tPos.y - lpC.y;
\t\t\t\t\tlocal dzC = tPos.z - lpC.z;
\t\t\t\t\tif ((dxC * dxC + dyC * dyC + dzC * dzC) >= 0.000001) movedC = true;
\t\t\t\t}
\t\t\t\tif (movedC)
\t\t\t\t{
\t\t\t\t\tent.SetLocalOrigin(tPos);
\t\t\t\t\titem.lastPos = tPos;
\t\t\t\t}
\t\t\t\tif (startFloatFade)
\t\t\t\t{
\t\t\t\t\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", floatFadeDur);
\t\t\t\t\tNetProps.SetPropInt(ent, "m_nBrightness", 0);
\t\t\t\t}
\t\t\t\telse if (item.needFadeIn && !item.fadeInSent && !p.fadeStarted && !p.retiring)
\t\t\t\t{
\t\t\t\t\tlocal cumPeakFi = ("peakAlpha" in p) ? p.peakAlpha : 255;
\t\t\t\t\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.055);
\t\t\t\t\tNetProps.SetPropInt(ent, "m_nBrightness", cumPeakFi);
\t\t\t\t\titem.fadeInSent = true;
\t\t\t\t}
\t\t\t}
\t\t\tif (doPunchRet)
\t\t\t{
\t\t\t\tp.punchSent = true;
\t\t\t\tp.needPunch = false;
\t\t\t}
\t\t\tnextList.append(p);
\t\t\tcontinue;
\t\t}

\t\t// Tick-0 guard: if TickPopups runs on the exact same server tick as SpawnSpriteList,
\t\t// keep Tick-0's SetOrigin() (EF_NOINTERP) snapshot intact so recycled sprites never streak.
\t\tif (now <= p.startTime + 0.0001)
\t\t{
\t\t\tnextList.append(p);
\t\t\tcontinue;
\t\t}

\t\tlocal elapsed = now - p.startTime;
\t\tlocal smoothLaunch = ("smoothLaunch" in p) ? p.smoothLaunch : false;
\t\tlocal moveOff = null;
\t\tif (motion == "arc")
\t\t{
\t\t\tlocal dtMove = elapsed;
\t\t\tlocal maxMove = p.riseDur + 0.05;
\t\t\tif (dtMove > maxMove) dtMove = maxMove;
\t\t\tlocal dStep = ("depthStep" in p) ? p.depthStep : 2.6;
\t\t\tmoveOff = p.velVec * dtMove - p.upDir * (0.5 * p.gravAcc * dtMove * dtMove) + p.awayDir * (p.depthLayers * dStep);
\t\t}
\t\telse
\t\t{
\t\t\tlocal t = (p.riseDur > 0.0) ? (elapsed / p.riseDur) : 1.0;
\t\t\tif (t < 0.0) t = 0.0;
\t\t\telse if (t > 1.0) t = 1.0;
\t\t\tlocal easeT = self.EvalRiseT(t, smoothLaunch);

\t\t\tlocal pushDiff = p.targetPush - p.curPush;
\t\t\tlocal absDiff = (pushDiff < 0.0) ? -pushDiff : pushDiff;
\t\t\tif (absDiff > 0.015) p.curPush += pushDiff * pushAlpha;
\t\t\telse p.curPush = p.targetPush;
\t\t\tmoveOff = p.riseVec * easeT + p.upDir * p.curPush + p.awayDir * (p.depthLayers * 2.5);
\t\t}

\t\tlocal clearNoInterp = !p.noInterpCleared;
\t\tlocal doFadeIn = (!p.fadeInSent && ("needFadeIn" in p) && p.needFadeIn);
\t\tlocal doPunch = (!p.punchSent && p.needPunch);
\t\tlocal rem = p.dieAt - now;
\t\tlocal fadeWin = ("fadeOutDur" in p) ? p.fadeOutDur : 0.22;
\t\tlocal doFade = (!p.fadeStarted && rem <= fadeWin);
\t\tlocal fadeDur = (rem < 0.08) ? 0.08 : rem;
\t\tlocal peakAlpha = ("peakAlpha" in p) ? p.peakAlpha : 255;

\t\tforeach (item in p.items)
\t\t{
\t\t\tlocal ent = item.slot.ent;
\t\t\tif (ent == null || !ent.IsValid()) continue;
\t\t\tif (clearNoInterp)
\t\t\t{
\t\t\t\tlocal fx = NetProps.GetPropInt(ent, "m_fEffects");
\t\t\t\tif ((fx & 8) != 0)
\t\t\t\t{
\t\t\t\t\tNetProps.SetPropInt(ent, "m_fEffects", fx & (~8));
\t\t\t\t}
\t\t\t}
\t\t\tif (doPunch)
\t\t\t{
\t\t\t\tNetProps.SetPropFloat(ent, "m_flScaleTime", smoothLaunch ? 0.13 : 0.11);
\t\t\t\tNetProps.SetPropFloat(ent, "m_flSpriteScale", p.targetScale);
\t\t\t}
\t\t\tlocal targetPos = item.basePos + moveOff;
\t\t\tlocal lp = ("lastPos" in item) ? item.lastPos : null;
\t\t\tlocal moved = (lp == null);
\t\t\tif (!moved)
\t\t\t{
\t\t\t\tlocal dx = targetPos.x - lp.x;
\t\t\t\tlocal dy = targetPos.y - lp.y;
\t\t\t\tlocal dz = targetPos.z - lp.z;
\t\t\t\tif ((dx * dx + dy * dy + dz * dz) >= 0.000001) moved = true;
\t\t\t}
\t\t\tif (moved)
\t\t\t{
\t\t\t\t// SetLocalOrigin updates m_vecOrigin, m_cellX/Y/Z, m_flSimulationTime, and spatial partition
\t\t\t\t// WITHOUT invoking Teleport/EF_NOINTERP, unlocking full display-FPS Hermite interpolation.
\t\t\t\tent.SetLocalOrigin(targetPos);
\t\t\t\titem.lastPos = targetPos;
\t\t\t}
\t\t\tif (doFade)
\t\t\t{
\t\t\t\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", fadeDur);
\t\t\t\tNetProps.SetPropInt(ent, "m_nBrightness", 0);
\t\t\t}
\t\t\telse if (doFadeIn && !p.fadeStarted && !p.retiring)
\t\t\t{
\t\t\t\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.055);
\t\t\t\tNetProps.SetPropInt(ent, "m_nBrightness", peakAlpha);
\t\t\t}
\t\t}
\t\tif (clearNoInterp) p.noInterpCleared = true;
\t\tif (doFadeIn) p.fadeInSent = true;
\t\tif (doPunch) p.punchSent = true;
\t\tif (doFade) p.fadeStarted = true;
\t\tnextList.append(p);
\t}

\tself._activePopups = nextList;
\treturn 0.01;
};

::AAA_DmgHud.ApplySlotVisual <- function(sl, chKey, modelPath, pos, now, scaleVal, colStr, resetInterp, initAlpha = 255)
{
\tlocal ent = sl.ent;
\tif (sl.modelKey != chKey)
\t{
\t\tent.SetModel(modelPath);
\t\tsl.modelKey = chKey;
\t}
\tif (resetInterp)
\t{
\t\t// Tick 0 snap: SetOrigin() invokes Teleport + EF_NOINTERP (auto-cleared after Tick-0 snapshot)
\t\tent.SetOrigin(pos);
\t}
\telse
\t{
\t\t// Continuous in-place update (e.g. active HP ring): preserve client Hermite interpolation
\t\tent.SetLocalOrigin(pos);
\t}
\tNetProps.SetPropFloat(ent, "m_flScaleTime", 0.0);
\tNetProps.SetPropFloat(ent, "m_flSpriteScale", scaleVal);
\tif (!("colStr" in sl) || sl.colStr != colStr)
\t{
\t\tent.__KeyValueFromString("rendercolor", colStr);
\t\tsl.colStr <- colStr;
\t}
\tNetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.0);
\tNetProps.SetPropInt(ent, "m_nBrightness", initAlpha);
\tent.__KeyValueFromInt("renderamt", 255);
\tif (!sl.visible)
\t{
\t\tDoEntFire("!self", "ShowSprite", "", 0.0, null, ent);
\t\tsl.visible = true;
\t}
};

::AAA_DmgHud.SpawnSpriteList <- function(ownerIdx, tag, targetKeys, targetModels, itemAdvs, totalAdv, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseVec, alignMode, isPunch, targetKey = 0, awayDir = null, unit = 16.06, lane = 0, initAlpha = 115, peakAlpha = 255)
{
\t// alignMode: -1 = right-align ending at anchorPos, 0 = centered, +1 = left-align starting at anchorPos
\tlocal self = ::AAA_DmgHud;
\tlocal len = targetKeys.len();
\tif (len <= 0) return;

\tif (scaleIdx < 1) scaleIdx = 1;
\tif (scaleIdx > 4) scaleIdx = 4;

\t// CSprite m_flSpriteScale is 8-bit SPROP_ROUNDDOWN over [0..64] -> steps of 0.25098.
\tlocal targetScale = scaleIdx * 0.25098 + 0.025;
\tlocal needPunch = (isPunch && scaleIdx < 4);
\tlocal initScale = needPunch ? ((scaleIdx + 1) * 0.25098 + 0.025) : targetScale;

\tlocal now = Time();
\tlocal interpPad = self.GetPlayerInterpPad(ownerIdx, now);
\tlocal smoothLaunch = (interpPad >= 0.05);
\tlocal awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
\tself.EnforcePopupBudget(tag, now);

\tlocal slots = self.AcquireSlots(targetKeys, targetModels);
\tif (slots.len() < len)
\t{
\t\tforeach (sl in slots) self.HideSlot(sl, now);
\t\treturn;
\t}

\tlocal perItem = (typeof(rgbArr[0]) == "array");
\tlocal cursor = -0.5 * totalAdv;
\tif (alignMode > 0) cursor = 0.0;
\telse if (alignMode < 0) cursor = -totalAdv;

\t// Crisp in-sync 170-FPS fade-in for all new 3D popups (damage, crits, skull +1, pure skull, initial HP ring):
\t// Tick 0 starts at alpha=115 (immediately legible with zero 100ms invisible lag),
\t// then Tick 1 ramps 115 -> 255 smoothly over 0.055s in lockstep across all glyphs.
\tlocal items = [];
\tfor (local i = 0; i < len; i += 1)
\t{
\t\tlocal sl = slots[i];
\t\tlocal chKey = targetKeys[i];
\t\tlocal centerOffset = cursor + 0.5 * itemAdvs[i];
\t\tcursor += itemAdvs[i];
\t\tlocal itemCol = perItem ? rgbArr[i] : rgbArr;
\t\tlocal colStr = format("%d %d %d", itemCol[0], itemCol[1], itemCol[2]);
\t\tlocal pos = anchorPos + camRight * centerOffset;
\t\tself.ApplySlotVisual(sl, chKey, targetModels[i], pos, now, initScale, colStr, true, initAlpha);
\t\titems.append({
\t\t\tslot = sl,
\t\t\tbasePos = pos,
\t\t\tlastPos = pos,
\t\t});
\t}

\tlocal wasEmpty = (self._activePopups.len() == 0);
\tself._activePopups.append({
\t\townerIdx = ownerIdx,
\t\ttag = tag,
\t\tmotion = "rise",
\t\ttargetKey = targetKey,
\t\tlane = lane,
\t\tstartTime = now,
\t\triseDur = dur,
\t\tdieAt = now + dur + interpPad,
\t\tanchorPos = anchorPos,
\t\tupDir = camUp,
\t\tawayDir = awayVec,
\t\ttotalAdv = totalAdv,
\t\tunit = unit,
\t\triseVec = riseVec,
\t\tcurPush = 0.0,
\t\ttargetPush = 0.0,
\t\tdepthLayers = 0,
\t\tretiring = false,
\t\tneedPunch = needPunch,
\t\tneedFadeIn = true,
\t\tfadeInSent = false,
\t\tpeakAlpha = peakAlpha,
\t\tfadeOutDur = 0.22 / self.GetDmgSpeedMult(),
\t\tsmoothLaunch = smoothLaunch,
\t\tnoInterpCleared = false,
\t\tpunchSent = false,
\t\ttargetScale = targetScale,
\t\tfadeStarted = false,
\t\titems = items,
\t});
\tlocal tent = self.EnsureThinker();
\tif (wasEmpty && tent != null && tent.IsValid())
\t{
\t\tAddThinkToEnt(tent, "DmgHudThink");
\t}
};

::AAA_DmgHud.SpawnParabolicNumber <- function(ownerIdx, tag, text, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, velVec, gravAcc, alignMode, isPunch, targetKey, awayDir, baseDepth, depthStep = 2.6, initAlpha = 115, peakAlpha = 255, fadeOutDur = 0.22, maxPerTarget = 16, glyphTier = 0, maxDepth = 12)
{
\tlocal self = ::AAA_DmgHud;
\tlocal len = text.len();
\tif (len <= 0) return;

\tlocal sc = scaleIdx;
\tif (sc < 1) sc = 1;
\tif (sc > 4) sc = 4;
\tlocal gTier = (glyphTier == true) ? 1 : ((glyphTier == false || glyphTier == null) ? 0 : glyphTier);
\tlocal styleKey = self.GetStyle();
\tlocal useMicro = (gTier >= 2 && ("MICRO_MODELS" in self) && (styleKey in self.MICRO_MODELS));
\tlocal useMini = (!useMicro && gTier == 1 && (styleKey in self.MINI_MODELS));
\tlocal quadSize = (useMicro ? 8.03 : 16.06) * sc;
\tlocal targetScale = sc * 0.25098 + 0.025;
\tlocal needPunch = (isPunch && sc < 4);
\tlocal initScale = needPunch ? ((sc + 1) * 0.25098 + 0.025) : targetScale;

\tlocal modelMap = useMicro ? self.MICRO_MODELS[styleKey] : (useMini ? self.MINI_MODELS[styleKey] : self.MODELS[styleKey]);
\tlocal advMap = useMicro ? self.MICRO_ADV[styleKey] : (useMini ? self.MINI_ADV[styleKey] : self.ADV[styleKey]);
\tlocal keyPfx = useMicro ? (styleKey + ":u:") : (useMini ? (styleKey + ":m:") : (styleKey + ":"));

\tlocal targetKeys = [];
\tlocal targetModels = [];
\tlocal charAdvs = [];
\tlocal totalAdv = 0.0;
\tfor (local i = 0; i < len; i += 1)
\t{
\t\tlocal ch = text.slice(i, i + 1);
\t\tif (!(ch in modelMap)) ch = "0";
\t\tlocal adv = ((ch in advMap) ? advMap[ch] : (useMini ? 0.32 : 0.45)) * quadSize;
\t\ttargetKeys.append(keyPfx + ch);
\t\ttargetModels.append(modelMap[ch]);
\t\tcharAdvs.append(adv);
\t\ttotalAdv += adv;
\t}

\tlocal now = Time();
\tlocal interpPad = self.GetPlayerInterpPad(ownerIdx, now);
\tlocal smoothLaunch = (interpPad >= 0.05);
\tlocal awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
\tself.TrimPerTargetDmg(targetKey, maxPerTarget, now);
\tself.BumpDmgDepthLayers(ownerIdx, targetKey, maxDepth);
\tself.EnforcePopupBudget(tag, now);

\tlocal slots = self.AcquireSlots(targetKeys, targetModels);
\tif (slots.len() < len)
\t{
\t\tforeach (sl in slots) self.HideSlot(sl, now);
\t\treturn;
\t}

\tlocal colStr = format("%d %d %d", rgbArr[0], rgbArr[1], rgbArr[2]);
\tlocal cursor = -0.5 * totalAdv;
\tif (alignMode > 0) cursor = 0.0;
\telse if (alignMode < 0) cursor = -totalAdv;
\tlocal depthBaseVec = awayVec * (baseDepth * depthStep);

\tlocal items = [];
\tfor (local i = 0; i < len; i += 1)
\t{
\t\tlocal sl = slots[i];
\t\tlocal centerOffset = cursor + 0.5 * charAdvs[i];
\t\tcursor += charAdvs[i];
\t\tlocal pos = anchorPos + depthBaseVec + camRight * centerOffset;
\t\tself.ApplySlotVisual(sl, targetKeys[i], targetModels[i], pos, now, initScale, colStr, true, initAlpha);
\t\titems.append({
\t\t\tslot = sl,
\t\t\tbasePos = pos,
\t\t\tlastPos = pos,
\t\t});
\t}

\tlocal wasEmpty = (self._activePopups.len() == 0);
\tself._activePopups.append({
\t\townerIdx = ownerIdx,
\t\ttag = tag,
\t\tmotion = "arc",
\t\ttargetKey = targetKey,
\t\tstartTime = now,
\t\triseDur = dur,
\t\tdieAt = now + dur + interpPad,
\t\tanchorPos = anchorPos,
\t\tupDir = camUp,
\t\tawayDir = awayVec,
\t\ttotalAdv = totalAdv,
\t\tunit = quadSize,
\t\tvelVec = velVec,
\t\tgravAcc = gravAcc,
\t\tdepthLayers = 0,
\t\tdepthStep = depthStep,
\t\tretiring = false,
\t\tneedPunch = needPunch,
\t\tneedFadeIn = true,
\t\tfadeInSent = false,
\t\tpeakAlpha = peakAlpha,
\t\tfadeOutDur = fadeOutDur,
\t\tsmoothLaunch = smoothLaunch,
\t\tnoInterpCleared = false,
\t\tpunchSent = false,
\t\ttargetScale = targetScale,
\t\tfadeStarted = false,
\t\titems = items,
\t});
\tlocal tent = self.EnsureThinker();
\tif (wasEmpty && tent != null && tent.IsValid())
\t{
\t\tAddThinkToEnt(tent, "DmgHudThink");
\t}
};

::AAA_DmgHud.MarkCumulativeTargetDead <- function(ownerIdx, targetKey, now)
{
\tlocal self = ::AAA_DmgHud;
\tforeach (p in self._activePopups)
\t{
\t\tif (p.ownerIdx == ownerIdx && p.tag == "dmg_tot" && p.targetKey == targetKey && !p.retiring)
\t\t{
\t\t\tp.trackEnt = null;
\t\t\tp.targetDead = true;
\t\t\tlocal deadHold = 0.40 / self.GetDmgSpeedMult();
\t\t\tif (!p.cumFloating && p.floatAt > now + deadHold)
\t\t\t{
\t\t\t\tp.floatAt = now + deadHold;
\t\t\t\tp.dieAt = p.floatAt + p.floatDur + p.interpPad;
\t\t\t}
\t\t}
\t}
};

::AAA_DmgHud.UpdateOrSpawnCumulativeTotal <- function(ownerIdx, targetEnt, targetKey, dmg, isHs, isKill, anchor, camRight, camUp, eyeDir, scaleIdx, awayDir, frontOffset, now, glyphTier = 0, peakAlpha = 255, allowPunch = true, eyePull = 16.0)
{
\tlocal self = ::AAA_DmgHud;
\tlocal sc = scaleIdx;
\tif (sc < 1) sc = 1;
\tif (sc > 4) sc = 4;
\tlocal gTier = (glyphTier == true) ? 1 : ((glyphTier == false || glyphTier == null) ? 0 : glyphTier);
\tlocal styleKey = self.GetStyle();
\tlocal useMicro = (gTier >= 2 && ("MICRO_MODELS" in self) && (styleKey in self.MICRO_MODELS));
\tlocal useMini = (!useMicro && gTier == 1 && (styleKey in self.MINI_MODELS));
\tlocal quadSize = (useMicro ? 8.03 : 16.06) * sc;
\tlocal targetScale = sc * 0.25098 + 0.025;
\tlocal effUnit = useMicro ? quadSize : (quadSize * (useMini ? 0.72 : 1.0));
\tlocal totPos = anchor + eyeDir * frontOffset + camRight * (0.46 * effUnit) + camUp * (0.58 * effUnit);
\tlocal interpPad = self.GetPlayerInterpPad(ownerIdx, now);
\tlocal spdMult = self.GetDmgSpeedMult();
\tlocal holdDur = (isKill ? 0.42 : 0.88) / spdMult;
\tlocal floatDur = 0.38 / spdMult;
\tlocal mergeWin = (0.88 / spdMult) + 0.04;

\tlocal found = null;
\tforeach (p in self._activePopups)
\t{
\t\tif (p.ownerIdx == ownerIdx && p.tag == "dmg_tot" && p.targetKey == targetKey && !p.retiring && !p.cumFloating)
\t\t{
\t\t\tif ((now - p.lastHitTime) <= mergeWin)
\t\t\t{
\t\t\t\tfound = p;
\t\t\t\tbreak;
\t\t\t}
\t\t}
\t}

\tlocal newTotal = (found != null) ? (found.cumDmg + dmg) : dmg;
\tlocal text = "-" + newTotal;
\tlocal len = text.len();
\tlocal modelMap = useMicro ? self.MICRO_MODELS[styleKey] : (useMini ? self.MINI_MODELS[styleKey] : self.MODELS[styleKey]);
\tlocal advMap = useMicro ? self.MICRO_ADV[styleKey] : (useMini ? self.MINI_ADV[styleKey] : self.ADV[styleKey]);
\tlocal keyPfx = useMicro ? (styleKey + ":u:") : (useMini ? (styleKey + ":m:") : (styleKey + ":"));

\tlocal targetKeys = [];
\tlocal targetModels = [];
\tlocal charAdvs = [];
\tlocal totalAdv = 0.0;
\tfor (local i = 0; i < len; i += 1)
\t{
\t\tlocal ch = text.slice(i, i + 1);
\t\tif (!(ch in modelMap)) ch = "0";
\t\tlocal adv = ((ch in advMap) ? advMap[ch] : (useMini ? 0.32 : 0.45)) * quadSize;
\t\ttargetKeys.append(keyPfx + ch);
\t\ttargetModels.append(modelMap[ch]);
\t\tcharAdvs.append(adv);
\t\ttotalAdv += adv;
\t}

\tlocal useRed = isHs || (found != null && now < found.critUntil);
\tlocal critUntil = isHs ? (now + 0.24) : ((found != null && now < found.critUntil) ? found.critUntil : -1.0);
\tlocal colArr = useRed ? self.CFG.col_red : self.CFG.col_gold;
\tlocal colStr = format("%d %d %d", colArr[0], colArr[1], colArr[2]);
\tlocal doPunchNow = (allowPunch && (isHs || isKill) && sc < 4);
\tlocal applyScale = doPunchNow ? ((sc + 1) * 0.25098 + 0.025) : targetScale;
\tlocal updNewAlpha = (peakAlpha < 160) ? peakAlpha : 160;
\tlocal spawnInitAlpha = (peakAlpha * 0.52 + 0.5).tointeger();
\tif (spawnInitAlpha < 75) spawnInitAlpha = 75;
\telse if (spawnInitAlpha > 130) spawnInitAlpha = 130;

\tif (found != null)
\t{
\t\tlocal oldLen = found.items.len();
\t\tif (len > oldLen)
\t\t{
\t\t\tlocal extraKeys = [];
\t\t\tlocal extraModels = [];
\t\t\tfor (local k = oldLen; k < len; k += 1)
\t\t\t{
\t\t\t\textraKeys.append(targetKeys[k]);
\t\t\t\textraModels.append(targetModels[k]);
\t\t\t}
\t\t\tlocal extraSlots = self.AcquireSlots(extraKeys, extraModels);
\t\t\tif (extraSlots.len() < extraKeys.len())
\t\t\t{
\t\t\t\tforeach (esl in extraSlots) self.HideSlot(esl, now);
\t\t\t\treturn { hitCount = found.hitCount, totalAdv = found.totalAdv, origin = found.curOrigin, frontOffset = found.frontOffset, unit = found.unit };
\t\t\t}
\t\t\tforeach (esl in extraSlots)
\t\t\t{
\t\t\t\tfound.items.append({
\t\t\t\t\tslot = esl,
\t\t\t\t\tcharOff = 0.0,
\t\t\t\t\tbasePos = totPos,
\t\t\t\t\tlastPos = null,
\t\t\t\t\tnoInterpCleared = false,
\t\t\t\t\tspawnTick = now,
\t\t\t\t\tneedFadeIn = true,
\t\t\t\t\tfadeInSent = false,
\t\t\t\t});
\t\t\t}
\t\t}
\t\telse if (len < oldLen)
\t\t{
\t\t\tfor (local r = oldLen - 1; r >= len; r -= 1)
\t\t\t{
\t\t\t\tself.HideSlot(found.items[r].slot, now);
\t\t\t\tfound.items.remove(r);
\t\t\t}
\t\t}

\t\tlocal delta = totPos - found.curOrigin;
\t\tif (delta.Length() > 140.0) found.curOrigin = totPos;
\t\telse found.curOrigin = found.curOrigin + delta * 0.65;

\t\tlocal cursor = 0.0;
\t\tfor (local i = 0; i < len; i += 1)
\t\t{
\t\t\tlocal item = found.items[i];
\t\t\tlocal sl = item.slot;
\t\t\tlocal centerOffset = cursor + 0.5 * charAdvs[i];
\t\t\tcursor += charAdvs[i];
\t\t\tlocal pos = found.curOrigin + camRight * centerOffset;
\t\t\tlocal isNewDigit = (i >= oldLen);
\t\t\tif (sl.ent != null && sl.ent.IsValid())
\t\t\t{
\t\t\t\tself.ApplySlotVisual(sl, targetKeys[i], targetModels[i], pos, now, applyScale, colStr, isNewDigit, isNewDigit ? updNewAlpha : peakAlpha);
\t\t\t}
\t\t\titem.charOff = centerOffset;
\t\t\titem.basePos = pos;
\t\t\titem.lastPos = pos;
\t\t}

\t\tfound.cumDmg = newTotal;
\t\tfound.hitCount += 1;
\t\tfound.lastHitTime = now;
\t\tfound.floatAt = now + holdDur;
\t\tfound.floatDur = floatDur;
\t\tfound.interpPad = interpPad;
\t\tfound.dieAt = now + holdDur + floatDur + interpPad;
\t\tfound.camRight = camRight;
\t\tfound.upDir = camUp;
\t\tfound.eyeDir = eyeDir;
\t\tfound.frontOffset = frontOffset;
\t\tfound.eyePull <- eyePull;
\t\tfound.unit = effUnit;
\t\tfound.totalAdv = totalAdv;
\t\tfound.targetScale = targetScale;
\t\tfound.peakAlpha = peakAlpha;
\t\tfound.critUntil = critUntil;
\t\tfound.isCritCol = useRed;
\t\tif (isKill)
\t\t{
\t\t\tfound.trackEnt = null;
\t\t\tfound.targetDead = true;
\t\t}
\t\telse if (targetEnt != null && targetEnt.IsValid())
\t\t{
\t\t\tfound.trackEnt = targetEnt;
\t\t}
\t\tif (doPunchNow)
\t\t{
\t\t\tfound.needPunch = true;
\t\t\tfound.punchSent = false;
\t\t\tfound.punchTick = now;
\t\t}
\t\treturn { hitCount = found.hitCount, totalAdv = totalAdv, origin = found.curOrigin, frontOffset = frontOffset, unit = effUnit };
\t}

\tself.EnforcePopupBudget("dmg_tot", now);
\tlocal slots = self.AcquireSlots(targetKeys, targetModels);
\tif (slots.len() < len)
\t{
\t\tforeach (sl in slots) self.HideSlot(sl, now);
\t\treturn { hitCount = 0, totalAdv = 0.0, origin = totPos, frontOffset = frontOffset, unit = effUnit };
\t}

\tlocal items = [];
\tlocal cursor = 0.0;
\tfor (local i = 0; i < len; i += 1)
\t{
\t\tlocal sl = slots[i];
\t\tlocal centerOffset = cursor + 0.5 * charAdvs[i];
\t\tcursor += charAdvs[i];
\t\tlocal pos = totPos + camRight * centerOffset;
\t\tself.ApplySlotVisual(sl, targetKeys[i], targetModels[i], pos, now, applyScale, colStr, true, spawnInitAlpha);
\t\titems.append({
\t\t\tslot = sl,
\t\t\tcharOff = centerOffset,
\t\t\tbasePos = pos,
\t\t\tlastPos = pos,
\t\t\tnoInterpCleared = false,
\t\t\tspawnTick = now,
\t\t\tneedFadeIn = true,
\t\t\tfadeInSent = false,
\t\t});
\t}

\tlocal awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
\tlocal wasEmpty = (self._activePopups.len() == 0);
\tself._activePopups.append({
\t\townerIdx = ownerIdx,
\t\ttag = "dmg_tot",
\t\tmotion = "cum",
\t\ttargetKey = targetKey,
\t\tcumDmg = newTotal,
\t\thitCount = 1,
\t\tstartTime = now,
\t\tlastHitTime = now,
\t\tfloatAt = now + holdDur,
\t\tfloatDur = floatDur,
\t\tinterpPad = interpPad,
\t\tcumFloating = false,
\t\tfloatStart = 0.0,
\t\tdieAt = now + holdDur + floatDur + interpPad,
\t\tcurOrigin = totPos,
\t\tcamRight = camRight,
\t\tupDir = camUp,
\t\teyeDir = eyeDir,
\t\tfrontOffset = frontOffset,
\t\teyePull = eyePull,
\t\tawayDir = awayVec,
\t\tunit = effUnit,
\t\ttotalAdv = totalAdv,
\t\ttrackEnt = isKill ? null : targetEnt,
\t\ttargetDead = isKill,
\t\tcritUntil = critUntil,
\t\tisCritCol = useRed,
\t\tneedPunch = doPunchNow,
\t\tpunchSent = false,
\t\tpunchTick = now,
\t\ttargetScale = targetScale,
\t\tpeakAlpha = peakAlpha,
\t\tfadeStarted = false,
\t\tretiring = false,
\t\titems = items,
\t});
\tlocal tent = self.EnsureThinker();
\tif (wasEmpty && tent != null && tent.IsValid())
\t{
\t\tAddThinkToEnt(tent, "DmgHudThink");
\t}
\treturn { hitCount = 1, totalAdv = totalAdv, origin = totPos, frontOffset = frontOffset, unit = effUnit };
};

::AAA_DmgHud.SpawnFloatingNumber <- function(ownerIdx, tag, text, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseDistOrVec, alignMode, isPunch, targetKey = 0, awayDir = null, lane = 0, glyphTier = 0, initAlpha = 115, peakAlpha = 255)
{
\tlocal self = ::AAA_DmgHud;
\tlocal len = text.len();
\tif (len <= 0) return;

\tlocal sc = scaleIdx;
\tif (sc < 1) sc = 1;
\tif (sc > 4) sc = 4;
\tlocal gTier = (glyphTier == true) ? 1 : ((glyphTier == false || glyphTier == null) ? 0 : glyphTier);
\tlocal styleKey = self.GetStyle();
\tlocal useMicro = (gTier >= 2 && ("MICRO_MODELS" in self) && (styleKey in self.MICRO_MODELS));
\tlocal useMini = (!useMicro && gTier == 1 && (styleKey in self.MINI_MODELS));
\tlocal quadSize = (useMicro ? 8.03 : 16.06) * sc;

\tlocal modelMap = useMicro ? self.MICRO_MODELS[styleKey] : (useMini ? self.MINI_MODELS[styleKey] : self.MODELS[styleKey]);
\tlocal advMap = useMicro ? self.MICRO_ADV[styleKey] : (useMini ? self.MINI_ADV[styleKey] : self.ADV[styleKey]);
\tlocal keyPfx = useMicro ? (styleKey + ":u:") : (useMini ? (styleKey + ":m:") : (styleKey + ":"));

\tlocal targetKeys = [];
\tlocal targetModels = [];
\tlocal charAdvs = [];
\tlocal totalAdv = 0.0;
\tfor (local i = 0; i < len; i += 1)
\t{
\t\tlocal ch = text.slice(i, i + 1);
\t\tif (!(ch in modelMap)) ch = "0";
\t\tlocal adv = ((ch in advMap) ? advMap[ch] : (useMini ? 0.32 : 0.45)) * quadSize;
\t\ttargetKeys.append(keyPfx + ch);
\t\ttargetModels.append(modelMap[ch]);
\t\tcharAdvs.append(adv);
\t\ttotalAdv += adv;
\t}

\tlocal riseVec = (typeof(riseDistOrVec) == "float" || typeof(riseDistOrVec) == "integer") ? (camUp * riseDistOrVec) : riseDistOrVec;
\tself.SpawnSpriteList(ownerIdx, tag, targetKeys, targetModels, charAdvs, totalAdv, anchorPos, camRight, camUp, sc, rgbArr, dur, riseVec, alignMode, isPunch, targetKey, awayDir, quadSize, lane, initAlpha, peakAlpha);
};

::AAA_DmgHud.SpawnHpRing <- function(ownerIdx, step, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseDist, peakAlpha = 255)
{
\tlocal self = ::AAA_DmgHud;
\tlocal sc = scaleIdx;
\tif (sc < 1) sc = 1;
\tif (sc > 4) sc = 4;
\tlocal styleKey = self.GetStyle();
\tlocal ringArr = self.RINGS[styleKey];
\tlocal sIdx = step;
\tif (sIdx < 0) sIdx = 0;
\tif (sIdx >= ringArr.len()) sIdx = ringArr.len() - 1;
\tlocal chKey = styleKey + ":r" + sIdx;
\tlocal modelPath = ringArr[sIdx];
\tlocal initA = (peakAlpha * 0.48 + 0.5).tointeger();
\tif (initA < 75) initA = 75;
\telse if (initA > 115) initA = 115;

\t// Reuse active HP ring sprite in-place to eliminate Hide/Show EntFire & SetModel thrash on continuous ticks
\tforeach (p in self._activePopups)
\t{
\t\tif (p.ownerIdx == ownerIdx && p.tag == "hp" && !p.retiring && p.items.len() == 1)
\t\t{
\t\t\tlocal sl = p.items[0].slot;
\t\t\tif (sl.ent != null && sl.ent.IsValid())
\t\t\t{
\t\t\t\tlocal now = Time();
\t\t\t\tlocal interpPad = self.GetPlayerInterpPad(ownerIdx, now);
\t\t\t\tlocal targetScale = sc * 0.25098 + 0.025;
\t\t\t\tlocal colStr = format("%d %d %d", rgbArr[0], rgbArr[1], rgbArr[2]);
\t\t\t\tself.ApplySlotVisual(sl, chKey, modelPath, anchorPos, now, targetScale, colStr, false, peakAlpha);
\t\t\t\tlocal sameTick = (now <= p.startTime + 0.0001);
\t\t\t\tp.startTime = now;
\t\t\t\tp.riseDur = dur;
\t\t\t\tp.dieAt = now + dur + interpPad;
\t\t\t\tp.anchorPos = anchorPos;
\t\t\t\tp.upDir = camUp;
\t\t\t\tp.riseVec = camUp * riseDist;
\t\t\t\tp.targetScale = targetScale;
\t\t\t\tp.peakAlpha = peakAlpha;
\t\t\t\tp.smoothLaunch = (interpPad >= 0.05);
\t\t\t\tp.fadeStarted = false;
\t\t\t\tp.fadeInSent = true;
\t\t\t\tif (!sameTick) p.noInterpCleared = true;
\t\t\t\tp.items[0].basePos = anchorPos;
\t\t\t\tp.items[0].lastPos = anchorPos;
\t\t\t\treturn;
\t\t\t}
\t\t}
\t}

\tself.RetirePopupTag(ownerIdx, "hp");
\tself.SpawnSpriteList(ownerIdx, "hp", [chKey], [modelPath], [0.0], 0.0, anchorPos, camRight, camUp, sc, rgbArr, dur, camUp * riseDist, 0, false, 0, null, 16.06 * sc, 0, initA, peakAlpha);
};

::AAA_DmgHud.GetPlayerState <- function(player)
{
\tlocal self = ::AAA_DmgHud;
\tlocal key = player.GetEntityIndex();
\tif (!(key in self._pStats))
\t{
\t\tlocal pname = player.GetPlayerName();
\t\tlocal saved = null;
\t\tif (pname in self._chapterEntryStats)
\t\t{
\t\t\tsaved = self._chapterEntryStats[pname];
\t\t}
\t\telse if ("__host" in self._chapterEntryStats)
\t\t{
\t\t\tlocal host = null;
\t\t\ttry { host = GetListenServerHost(); } catch (e) {}
\t\t\tif (host == player) saved = self._chapterEntryStats["__host"];
\t\t}

\t\tself._pStats[key] <- {
\t\t\tplayer = player,
\t\t\tname = pname,
\t\t\tkills = (saved != null && ("kills" in saved)) ? saved.kills : 0,
\t\t\tciKills = (saved != null && ("ciKills" in saved)) ? saved.ciKills : 0,
\t\t\tsiKills = (saved != null && ("siKills" in saved)) ? saved.siKills : 0,
\t\t\thiKills = (saved != null && ("hiKills" in saved)) ? saved.hiKills : 0,
\t\t\ths = (saved != null && ("hs" in saved)) ? saved.hs : 0,
\t\t\ttotalDmg = (saved != null && ("totalDmg" in saved)) ? saved.totalDmg : 0,
\t\t\tcomboCi = 0,
\t\t\tlastCiKillTime = -999.0,
\t\t\tcomboSi = 0,
\t\t\tlastSiKillTime = -999.0,
\t\t\tcomboHi = 0,
\t\t\tlastHiKillTime = -999.0,
\t\t\tdmgSeq = 0,
\t\t\tdmgArcSeq = 0,
\t\t\tdmgArcTarget = 0,
\t\t\tdmgArcTime = -99.0,
\t\t\tlastHitTime = -999.0,
\t\t\tlastVictimPos = null,
\t\t\thsVictims = {},
\t\t\tanonInfDeaths = [],
\t\t\twitchPreCredit = [],
\t\t\tflushScheduled = false,
\t\t\tflushSeq = 0,
\t\t\tpendingTime = -1.0,
\t\t\tpendingDmg = 0,
\t\t\tpendingHs = false,
\t\t\tpendingSpecial = false,
\t\t\tpendingCiKills = 0,
\t\t\tpendingSiKills = 0,
\t\t\tpendingHiKills = 0,
\t\t\tpendingTarget = null,
\t\t\tpendingTargetKey = 0,
\t\t\tpendingTargetDead = false,
\t\t\tpendingTargetPos = null,
\t\t\tpendingShowHp = false,
\t\t\tpendingHpPct = -1.0,
\t\t};
\t}
\tlocal st = self._pStats[key];
\tst.player = player;
\tif (!("hiKills" in st)) st.hiKills <- 0;
\tif (!("comboCi" in st)) st.comboCi <- 0;
\tif (!("lastCiKillTime" in st)) st.lastCiKillTime <- -999.0;
\tif (!("comboSi" in st)) st.comboSi <- 0;
\tif (!("flushSeq" in st)) st.flushSeq <- 0;
\tif (!("pendingTime" in st)) st.pendingTime <- -1.0;
\tif (!("lastSiKillTime" in st)) st.lastSiKillTime <- -999.0;
\tif (!("comboHi" in st)) st.comboHi <- 0;
\tif (!("lastHiKillTime" in st)) st.lastHiKillTime <- -999.0;
\tif (!("pendingCiKills" in st)) st.pendingCiKills <- 0;
\tif (!("pendingSiKills" in st)) st.pendingSiKills <- 0;
\tif (!("pendingHiKills" in st)) st.pendingHiKills <- 0;
\tif (!("anonInfDeaths" in st)) st.anonInfDeaths <- [];
\tif (!("witchPreCredit" in st)) st.witchPreCredit <- [];
\treturn st;
};

::AAA_DmgHud.EnsurePointCmd <- function()
{
\tlocal self = ::AAA_DmgHud;
\tif (self._pointCmd != null && self._pointCmd.IsValid()) return self._pointCmd;
\tlocal tname = "_aaa_dmg_clientcmd";
\tlocal ent = Entities.FindByName(null, tname);
\tif (ent == null || !ent.IsValid())
\t{
\t\ttry
\t\t{
\t\t\tent = SpawnEntityFromTable("point_clientcommand", { targetname = tname });
\t\t}
\t\tcatch (e)
\t\t{
\t\t\tself._hudErr = "pc_spawn:" + e;
\t\t\treturn null;
\t\t}
\t}
\tself._pointCmd = ent;
\treturn ent;
};

::AAA_DmgHud.SendClientCmd <- function(player, cmd, delay = 0.0)
{
\tlocal self = ::AAA_DmgHud;
\tlocal pc = self.EnsurePointCmd();
\tif (pc == null || !pc.IsValid()) return false;
\tlocal target = (player != null && player.IsValid()) ? player : null;
\tif (target == null)
\t{
\t\ttry { target = GetListenServerHost(); } catch (e) {}
\t}
\tif (target == null || !target.IsValid()) return false;
\tDoEntFire("!self", "Command", cmd, delay, target, pc);
\tself._cmdSentCount += 1;
\treturn true;
};

::AAA_DmgHud.GetAllHumanSurvivors <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal out = [];
\tlocal p = null;
\twhile ((p = Entities.FindByClassname(p, "player")) != null)
\t{
\t\tif (self.IsHumanSurvivor(p)) out.append(p);
\t}
\tif (out.len() == 0)
\t{
\t\tlocal host = null;
\t\ttry { host = GetListenServerHost(); } catch (e) {}
\t\tif (host != null && host.IsValid()) out.append(host);
\t}
\treturn out;
};

::AAA_DmgHud.SyncHudHidden <- function(forceCmd = false)
{
\tlocal self = ::AAA_DmgHud;
\tif (!forceCmd && self._hudBlanked) return;
\tlocal humans = self.GetAllHumanSurvivors();
\tif (humans.len() == 0) return;
\tlocal cmd = "__HUD_CVAR_PACKED__ 5;";
\tforeach (p in humans)
\t{
\t\tself.SendClientCmd(p, cmd, 0.0);
\t}
\tself._hudBlanked = true;
\tself._cmdLastCi = -1;
};

::AAA_DmgHud.SyncHudConVars <- function(ciVal, siVal, hiVal, forceCmd = false)
{
\tlocal self = ::AAA_DmgHud;
\tlocal c = (ciVal < 0 ? 0 : (ciVal > __HUD_CI_MAX__ ? __HUD_CI_MAX__ : ciVal)).tointeger();
\tlocal s = (siVal < 0 ? 0 : (siVal > __HUD_SI_MAX__ ? __HUD_SI_MAX__ : siVal)).tointeger();
\tlocal h = (hiVal < 0 ? 0 : (hiVal > __HUD_HI_MAX__ ? __HUD_HI_MAX__ : hiVal)).tointeger();
\tlocal needCi = forceCmd || !self._hudPrimed || self._hudBlanked || c != self._cmdLastCi;
\tlocal needSiHi = forceCmd || !self._hudPrimed || s != self._cmdLastSi || h != self._cmdLastHi;
\tif (!needCi && !needSiHi) return true;
\tlocal humans = self.GetAllHumanSurvivors();
\tif (humans.len() == 0) return false;
\tlocal host = null;
\ttry { host = GetListenServerHost(); } catch (e) {}
\tlocal ciPart = needCi ? format("%s %d.%04d;", "__HUD_CVAR_PACKED__", 4 + (c / 10000), c % 10000) : "";
\tlocal siHiPart = needSiHi ? format("%s 0.%03d%03d;", "__HUD_CVAR_PACKED_2__", h, s) : "";
\tlocal hostDspBusy = false;
\tif (needSiHi && self._hudPrimed)
\t{
\t\tlocal curDsp = 0.0;
\t\ttry { curDsp = Convars.GetFloat("__HUD_CVAR_PACKED_2__"); } catch (eDsp) {}
\t\tif (curDsp >= 1.0) hostDspBusy = true;
\t}
\tlocal attempted = false;
\tlocal sentAny = false;
\tforeach (p in humans)
\t{
\t\tlocal isHost = (host != null && host.IsValid() && p == host);
\t\tlocal cmd = ciPart;
\t\tif (siHiPart != "" && (!isHost || !hostDspBusy)) cmd += siHiPart;
\t\tif (cmd != "")
\t\t{
\t\t\tattempted = true;
\t\t\tif (self.SendClientCmd(p, cmd, 0.0)) sentAny = true;
\t\t}
\t}
\tif (attempted && !sentAny) return false;
\tself._hudBlanked = false;
\tself._cmdLastCi = c;
\tself._cmdLastSi = s;
\tself._cmdLastHi = h;
\tif (!self._hudPrimed)
\t{
\t\tself._hudPrimed = true;
\t\tself._hudPrimeTime = Time();
\t}
\tself.EnsureHudGuard();
\treturn true;
};

::AAA_DmgHud.RestorePacked2IfDrifted <- function(force = false)
{
\tlocal self = ::AAA_DmgHud;
\tif (!self.CFG.hud_enabled || self._autoYieldHud || self._hudBlanked || !self._hudPrimed) return;
\tif (self._cmdLastSi < 0 || self._cmdLastHi < 0) return;
\tlocal expected = (self._cmdLastHi * 1000 + self._cmdLastSi).tofloat() / 1000000.0;
\tlocal cur = -1.0;
\ttry { cur = Convars.GetFloat("__HUD_CVAR_PACKED_2__"); } catch (e) {}
\t// Respect genuine vanilla integer DSP presets (e.g. underwater/explosion >= 1); VMT holds last valid count.
\tlocal hostBusy = (cur >= 1.0);
\tlocal hostDrifted = (!hostBusy) && (cur < 0.0 || (cur - expected) > 0.0000004 || (expected - cur) > 0.0000004);
\tif (!force && !hostDrifted) return;
\tlocal host = null;
\ttry { host = GetListenServerHost(); } catch (e2) {}
\tlocal packedCmd = format("%s 0.%03d%03d;", "__HUD_CVAR_PACKED_2__", self._cmdLastHi, self._cmdLastSi);
\tif (force)
\t{
\t\tlocal humans = self.GetAllHumanSurvivors();
\t\tlocal ciCmd = (self._cmdLastCi >= 0)
\t\t\t? format("%s %d.%04d;", "__HUD_CVAR_PACKED__", 4 + (self._cmdLastCi / 10000), self._cmdLastCi % 10000)
\t\t\t: "";
\t\tforeach (p in humans)
\t\t{
\t\t\tlocal isHost = (host != null && host.IsValid() && p == host);
\t\t\tlocal cmd = ciCmd;
\t\t\tif (!isHost || !hostBusy) cmd += packedCmd;
\t\t\tif (cmd != "") self.SendClientCmd(p, cmd, 0.0);
\t\t}
\t}
\telse if (hostDrifted && host != null && host.IsValid())
\t{
\t\tself.SendClientCmd(host, packedCmd, 0.0);
\t}
};

::AAA_DmgHud.GuardHudConVarsTick <- function()
{
\tlocal self = ::AAA_DmgHud;
\tself._guardScheduled = false;
\tlocal introNow = self.IsIntroCameraActive();
\tif (introNow != self._hudSuppressed)
\t{
\t\tself.UpdateScriptedHud(true);
\t}
\tif (!introNow)
\t{
\t\tself.RestorePacked2IfDrifted(false);
\t\tself.CheckExternalHudOverwrite();
\t}
\tif (!self._guardScheduled)
\t{
\t\tself._guardScheduled = true;
\t\tlocal earlyRound = (Time() - self._roundStartTime) < 20.0;
\t\tlocal nextDelay = (introNow || self._hudSuppressed || earlyRound) ? 0.10 : 0.25;
\t\tself.ScheduleCode("::AAA_DmgHud.GuardHudConVarsTick()", nextDelay);
\t}
};

::AAA_DmgHud.EnsureHudGuard <- function()
{
\tlocal self = ::AAA_DmgHud;
\tif (!self._guardScheduled)
\t{
\t\tself._guardScheduled = true;
\t\tself.ScheduleCode("::AAA_DmgHud.GuardHudConVarsTick()", 0.10);
\t}
};

::AAA_DmgHud.GetHudZoom <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal s = self.CFG.hud_scale;
\tif (s == "720p" || s == "l") return 1.24;
\tif (s == "2k" || s == "s") return 0.82;
\tif (s == "4k" || s == "xs") return 0.68;
\treturn 1.00;
};

::AAA_DmgHud.GetHudSlotIds <- function()
{
\tlocal self = ::AAA_DmgHud;
\t// L4D2 server.dll enum order:
\t//   0=HUD_LEFT_TOP (left 100% vanilla free for external single-box VScript HUDs)
\t//   1..10, 12..14=Kill Counter HUD (13 slots)
\t//   11=HUD_SCORE_1 (Crosshair 3-Tier Hitmarker X — unused across all 3 LinGe HUD layout modes!)
\treturn [
\t\tself.ResolveHudConst("HUD_LEFT_BOT", 1),
\t\tself.ResolveHudConst("HUD_MID_TOP", 2),
\t\tself.ResolveHudConst("HUD_MID_BOT", 3),
\t\tself.ResolveHudConst("HUD_RIGHT_TOP", 4),
\t\tself.ResolveHudConst("HUD_RIGHT_BOT", 5),
\t\tself.ResolveHudConst("HUD_TICKER", 6),
\t\tself.ResolveHudConst("HUD_FAR_LEFT", 7),
\t\tself.ResolveHudConst("HUD_FAR_RIGHT", 8),
\t\tself.ResolveHudConst("HUD_MID_BOX", 9),
\t\tself.ResolveHudConst("HUD_SCORE_TITLE", 10),
\t\tself.ResolveHudConst("HUD_SCORE_2", 12),
\t\tself.ResolveHudConst("HUD_SCORE_3", 13),
\t\tself.ResolveHudConst("HUD_SCORE_4", 14),
\t];
};

::AAA_DmgHud.PlaceHudGroup <- function(layout, skullArrIdx, endArrIdx, dLen, gLeft)
{
\tlocal self = ::AAA_DmgHud;
\tlocal boxSz = layout.boxSz;
\tlocal boxY = layout.boxY;
\tlocal boxW = layout.boxW;
\tlocal boxH = layout.boxH;
\tlocal slots = layout.slots;
\tlocal skullCx = gLeft + layout.skVisW * 0.5;
\tself.CallNativeHudPlace(slots[skullArrIdx], (skullCx - boxSz * 0.5 + 0.001) / 640.0, boxY, boxW, boxH);

\tlocal firstCx = gLeft + layout.skVisW + layout.skGap + layout.digVisW * 0.5;
\tlocal startArr = (endArrIdx + 1) - dLen;
\tfor (local idx = 0; idx < dLen; idx += 1)
\t{
\t\tlocal dCx = firstCx + idx * layout.digStep;
\t\tself.CallNativeHudPlace(slots[startArr + idx], (dCx - boxSz * 0.5 + 0.001) / 640.0, boxY, boxW, boxH);
\t}
};

::AAA_DmgHud.ApplyHudPositions <- function(ciStr, siStr, hiStr)
{
\tlocal self = ::AAA_DmgHud;
\tlocal zoom = self.GetHudZoom();
\tlocal boxSz = __HUD_BOX_VGUI__ * zoom;
\tlocal skVisW = 9.18 * zoom;
\tlocal skGap = 4.40 * zoom;
\tlocal digVisW = 5.30 * zoom;
\tlocal digGap = 1.55 * zoom;
\tlocal digStep = digVisW + digGap;
\tlocal midGap = 16.00 * zoom;

\tlocal ciLen = ciStr.len();
\tlocal siLen = siStr.len();
\tlocal hiLen = hiStr.len();
\tlocal baseGroupW = skVisW + skGap - digGap;
\tlocal ciGroupW = baseGroupW + ciLen * digStep;
\tlocal siGroupW = baseGroupW + siLen * digStep;
\tlocal hiGroupW = baseGroupW + hiLen * digStep;
\tlocal totalW = ciGroupW + midGap + siGroupW + midGap + hiGroupW;

\tlocal pos = self.CFG.hud_pos;
\tlocal centerY = 424.0;
\tlocal baseLeft = 320.0 - totalW * 0.5;
\tif (pos == "low") centerY = 446.0;
\telse if (pos == "top") centerY = 24.0;
\telse if (pos == "tr") { centerY = 26.0; baseLeft = 622.0 - totalW; }
\telse if (pos == "tl") { centerY = 26.0; baseLeft = 18.0; }

\tbaseLeft += self.CFG.hud_off_x.tofloat() / 3.0;
\tcenterY += self.CFG.hud_off_y.tofloat() / 2.25;
\tif (baseLeft < 4.0) baseLeft = 4.0;
\tif (baseLeft > 636.0 - totalW) baseLeft = 636.0 - totalW;
\tif (centerY < 10.0) centerY = 10.0;
\tif (centerY > 470.0) centerY = 470.0;

\tlocal layout = {
\t\tslots = self.GetHudSlotIds(),
\t\tboxSz = boxSz,
\t\tboxY = (centerY - boxSz * __HUD_CENTERY_FRAC__ + 0.001) / 480.0,
\t\tboxW = (boxSz + 0.001) / 640.0,
\t\tboxH = (boxSz + 0.001) / 480.0,
\t\tskVisW = skVisW,
\t\tskGap = skGap,
\t\tdigVisW = digVisW,
\t\tdigStep = digStep
\t};

\t// Green Common (slots[0..4]), Yellow SI (slots[5..8]), Pink Tank/Witch Boss (slots[9..12])
\tself.PlaceHudGroup(layout, 0, 4, ciLen, baseLeft);
\tlocal siLeft = baseLeft + ciGroupW + midGap;
\tself.PlaceHudGroup(layout, 5, 8, siLen, siLeft);
\tlocal hiLeft = siLeft + siGroupW + midGap;
\tself.PlaceHudGroup(layout, 9, 12, hiLen, hiLeft);
};

::AAA_DmgHud.ResolveHudConst <- function(name, fallbackVal)
{
\tlocal rt = getroottable();
\tif (name in rt) return rt[name];
\tif ("DirectorScript" in rt && typeof rt.DirectorScript == "table" && name in rt.DirectorScript)
\t\treturn rt.DirectorScript[name];
\treturn fallbackVal;
};

::AAA_DmgHud.ReadChallengeFlag <- function(gr)
{
\tif (gr == null || !gr.IsValid()) return -1;
\tlocal v = -1;
\ttry { v = NetProps.GetPropInt(gr, "terror_gamerules_data.m_bChallengeModeActive"); } catch (e) {}
\tif (v < 0)
\t{
\t\ttry { v = NetProps.GetPropInt(gr, "m_bChallengeModeActive"); } catch (e2) {}
\t}
\treturn v;
};

::AAA_DmgHud.WriteChallengeFlag <- function(gr, val)
{
\tif (gr == null || !gr.IsValid()) return false;
\tlocal self = ::AAA_DmgHud;
\ttry
\t{
\t\tNetProps.SetPropInt(gr, "terror_gamerules_data.m_bChallengeModeActive", val);
\t\tif (self.ReadChallengeFlag(gr) == val) return true;
\t}
\tcatch (e) { self._hudErr = "" + e; }
\ttry
\t{
\t\tNetProps.SetPropInt(gr, "m_bChallengeModeActive", val);
\t\treturn self.ReadChallengeFlag(gr) == val;
\t}
\tcatch (e2) { self._hudErr = "" + e2; }
\treturn false;
};

::AAA_DmgHud.ReadIntroFlag <- function(gr)
{
\tif (gr == null || !gr.IsValid()) return 0;
\tlocal v = -1;
\ttry { v = NetProps.GetPropInt(gr, "terror_gamerules_data.m_bInIntro"); } catch (e) {}
\tif (v < 0)
\t{
\t\ttry { v = NetProps.GetPropInt(gr, "m_bInIntro"); } catch (e2) {}
\t}
\treturn (v > 0) ? 1 : 0;
};

::AAA_DmgHud.IsIntroCameraActive <- function(gr = null)
{
\tlocal self = ::AAA_DmgHud;
\tif (self._inFinaleEscape) return false;
\tlocal rules = gr;
\tif (rules == null || !rules.IsValid())
\t{
\t\trules = Entities.FindByClassname(null, "terror_gamerules");
\t}
\tif (self.ReadIntroFlag(rules) == 1) return true;
\tlocal host = null;
\ttry { host = GetListenServerHost(); } catch (e) {}
\tif (host != null && host.IsValid())
\t{
\t\tlocal ve = null;
\t\ttry { ve = NetProps.GetPropEntity(host, "m_hViewEntity"); } catch (e1) {}
\t\tif (ve == null)
\t\t{
\t\t\ttry { ve = NetProps.GetPropEntity(host, "localdata.m_hViewEntity"); } catch (e2) {}
\t\t}
\t\tif (ve != null && ve.IsValid() && ve != host)
\t\t{
\t\t\tlocal cn = "";
\t\t\ttry { cn = ve.GetClassname().tolower(); } catch (e3) {}
\t\t\tif (cn.find("point_viewcontrol") != null) return true;
\t\t}
\t\tlocal hh = 0;
\t\ttry { hh = NetProps.GetPropInt(host, "m_Local.m_iHideHUD"); } catch (e4) {}
\t\tif (hh == 0)
\t\t{
\t\t\ttry { hh = NetProps.GetPropInt(host, "m_iHideHUD"); } catch (e5) {}
\t\t}
\t\tif ((hh & 4) != 0) return true;
\t}
\treturn false;
};

::AAA_DmgHud.GetHudPrimaryState <- function()
{
\tlocal self = ::AAA_DmgHud;
\t// Ensure host state is initialized (loads campaign-saved kills in solo/co-op)
\tlocal host = null;
\ttry { host = GetListenServerHost(); } catch (e) {}
\tif (self.IsHumanSurvivor(host)) self.GetPlayerState(host);
\t// Aggregate across all human survivors so solo == personal kills and local co-op displays
\t// an aligned, identical squad total across every player's shared HudScriptedMode layout.
\tlocal totCi = 0;
\tlocal totSi = 0;
\tlocal totHi = 0;
\tlocal totK = 0;
\tlocal any = false;
\tforeach (_, st in self._pStats)
\t{
\t\tany = true;
\t\ttotCi += st.ciKills;
\t\ttotSi += st.siKills;
\t\ttotHi += ("hiKills" in st) ? st.hiKills : 0;
\t\ttotK += st.kills;
\t}
\tif (!any) return null;
\treturn {
\t\tplayer = host,
\t\tciKills = totCi,
\t\tsiKills = totSi,
\t\thiKills = totHi,
\t\tkills = totK,
\t};
};

::AAA_DmgHud.ReadHudPropInt <- function(gr, propName, idx)
{
\tif (gr == null || !gr.IsValid()) return -1;
\tlocal v = -1;
\ttry { v = NetProps.GetPropIntArray(gr, "terror_gamerules_data." + propName, idx); } catch (e1) {}
\tif (v < 0)
\t{
\t\ttry { v = NetProps.GetPropIntArray(gr, propName, idx); } catch (e2) {}
\t}
\treturn v;
};

::AAA_DmgHud.FormatCounterText <- function(st)
{
\tlocal ci = (st != null) ? st.ciKills : 0;
\tlocal si = (st != null) ? st.siKills : 0;
\tlocal hi = (st != null && ("hiKills" in st)) ? st.hiKills : 0;
\treturn format("普感%d 特感%d 高危%d", ci, si, hi);
};

::AAA_DmgHud.ReportHudConflict <- function(slotId, extName = "")
{
\tlocal self = ::AAA_DmgHud;
\tself._hudConflictSlot = slotId;
\tself._hudConflictName = extName;
\tif (self._hudConflictNotified) return;
\tself._hudConflictNotified = true;
\tlocal isCn = (self.CFG.menu_lang == "cn");
\tlocal msg = isCn
\t\t? format("[伤害HUD] 检测到其他脚本 HUD 占用了冲突槽位 (slot %d); 如需与排行榜/计分板 HUD 共存，输入 !dh 关闭「底部三色计数栏」即可同时保留对方 HUD + 3D飘字 + 准星命中 X!", slotId)
\t\t: format("[DmgHUD] Another VScript HUD uses slot %d. To coexist (keep their HUD + 3D Damage + Hitmarker X), type !dh and disable Bottom Kill HUD!", slotId);
\tlocal humans = self.GetAllHumanSurvivors();
\tforeach (p in humans)
\t{
\t\tClientPrint(p, 5, msg);
\t}
\tprintl("[AAA_DmgHud] HUDSetLayout conflict detected on slot " + slotId + " (" + extName + ")");
};

::AAA_DmgHud.ReportHudAutoYield <- function(slotId, extName = "")
{
\tlocal self = ::AAA_DmgHud;
\tself._hudConflictSlot = slotId;
\tself._hudConflictName = extName;
\tif (self._autoYieldNotified) return;
\tlocal humans = self.GetAllHumanSurvivors();
\tif (humans.len() == 0)
\t{
\t\tprintl("[AAA_DmgHud] Auto-yielded Bottom Kill HUD for external HUD on slot " + slotId + " (" + extName + ") [deferred chat notice]");
\t\treturn;
\t}
\tself._autoYieldNotified = true;
\tlocal isCn = (self.CFG.menu_lang == "cn");
\tlocal cW = format("%c", 1);
\tlocal cO = format("%c", 4);
\tlocal msg = isCn
\t\t? (cO + "[伤害HUD] " + cW + "检测到其他脚本 HUD，底部计数栏已自动让位以共存 (3D飘字/血环/准星X正常)；输入 " + cO + "!dh 7" + cW + " 可强制切回并永久保存。")
\t\t: (cO + "[DmgHUD] " + cW + "External VScript HUD detected; Bottom Kill HUD auto-yielded (3D Damage / Hitmarker X stay active). Type " + cO + "!dh 7" + cW + " to switch back & save.");
\tforeach (p in humans)
\t{
\t\tClientPrint(p, 3, msg);
\t}
\tprintl("[AAA_DmgHud] Auto-yielded Bottom Kill HUD for external HUD on slot " + slotId + " (" + extName + ")");
};

::AAA_DmgHud.CallNativeHudPlace <- function(slot, x, y, w, h)
{
\tlocal self = ::AAA_DmgHud;
\tself.EnsureHudProxyHook();
\tlocal rt = getroottable();
\tlocal fn = self._origHudPlace;
\tif (fn == null && ("HUDPlace" in rt) && rt.HUDPlace != self.WrappedHudPlace)
\t{
\t\tfn = rt.HUDPlace;
\t}
\tif (fn == null) return false;
\tself._inInternalHudPlace = true;
\tlocal ok = false;
\ttry
\t{
\t\tfn.call(rt, slot, x, y, w, h);
\t\tok = true;
\t}
\tcatch (e) {}
\tself._inInternalHudPlace = false;
\treturn ok;
};

::AAA_DmgHud.WrappedHudPlace <- function(slot, x, y, w, h)
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tlocal orig = self._origHudPlace;
\tif (orig == null) return;
\tif (self._inInternalHudPlace) return orig.call(rt, slot, x, y, w, h);
\t// Generic recorder: remember ANY external mod's slot coordinates so yielding restores them 100%
\tself._extHudPlace[slot] <- [x, y, w, h];
\tself._lastExtHudTime = Time();
\tif (slot in self._ownActiveSlots) return;
\tself._inInternalHudPlace = true;
\tlocal res = null;
\ttry { res = orig.call(rt, slot, x, y, w, h); } catch (e0) {}
\tself._inInternalHudPlace = false;
\treturn res;
};

::AAA_DmgHud.ClearOwnSlotTextNetProps <- function(gr, activeSlots)
{
\tif (gr == null || !gr.IsValid()) return;
\tforeach (s, _ in activeSlots)
\t{
\t\tif (s <= 0) continue;
\t\ttry { NetProps.SetPropStringArray(gr, "terror_gamerules_data.m_szScriptedHUDStringSet", "", s); } catch (e1) {}
\t}
};

::AAA_DmgHud.StripNobgOnKillSlots <- function(fieldsTbl)
{
\tlocal self = ::AAA_DmgHud;
\tif (fieldsTbl == null || typeof(fieldsTbl) != "table") return;
\t// Valve CHudScriptedMode::OffsetElemPos skips moving/resizing ElemXXIm whenever HUD_FLAG_NOBG
\t// (0x40) is set, causing permanent ElemXXData vs ElemXXIm coordinate/width desync.
\t// On our 13 slots (1..10, 12..14), ElemXXIm is GPU-blanked to a transparent frame when Kill HUD
\t// is OFF (cl_ideal_spec_mode >= 5.0), so clearing 0x40 keeps ElemXXData & ElemXXIm in 100%
\t// permanent lockstep while preserving untouched vanilla Slot 0 (Elem00) NOBG behavior.
\tlocal flagNobg = self.ResolveHudConst("HUD_FLAG_NOBG", 0x40);
\tlocal killSlotSet = {};
\tforeach (ks in self.GetHudSlotIds()) killSlotSet[ks] <- true;
\tforeach (_, f in fieldsTbl)
\t{
\t\tif (f == null || typeof(f) != "table" || !("slot" in f)) continue;
\t\tif (!(f.slot in killSlotSet)) continue;
\t\tif (("flags" in f) && (f.flags & flagNobg) != 0)
\t\t{
\t\t\tf.flags = f.flags & (~flagNobg);
\t\t}
\t}
};

::AAA_DmgHud.ReapplyExternalHudPlacements <- function()
{
\tlocal self = ::AAA_DmgHud;
\tforeach (s, coords in self._extHudPlace)
\t{
\t\tif (s in self._ownActiveSlots) continue;
\t\tif (!(s in self._extHudFields)) continue;
\t\tif (coords == null || coords.len() < 4) continue;
\t\tself.CallNativeHudPlace(s, coords[0], coords[1], coords[2], coords[3]);
\t}
};

::AAA_DmgHud.ReapplyOwnHudPlacement <- function()
{
\tlocal self = ::AAA_DmgHud;
\tif (self._hudSuppressed) return;
\tlocal rt = getroottable();
\tif (!("HUDPlace" in rt)) return;
\tlocal slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
\tif (self.CFG.hud_enabled && !self._autoYieldHud && self._lastPlaceCi != "")
\t{
\t\ttry { self.ApplyHudPositions(self._lastPlaceCi, self._lastPlaceSi, self._lastPlaceHi); } catch (e1) {}
\t}
\tif (self._lastPlaceHm)
\t{
\t\tself.CallNativeHudPlace(slotHm, 277.001 / 640.0, 197.001 / 480.0, 86.001 / 640.0, 86.001 / 480.0);
\t}
};

::AAA_DmgHud.BuildMergedHudFields <- function(ownFields, ownActiveSlots)
{
\tlocal self = ::AAA_DmgHud;
\tlocal merged = {};
\tlocal claimedSlots = {};
\tforeach (k, f in ownFields)
\t{
\t\tlocal s = ("slot" in f) ? f.slot : -1;
\t\tif ((s in ownActiveSlots) || !(s in self._extHudFields))
\t\t{
\t\t\tmerged[k] <- f;
\t\t\tif (s >= 0) claimedSlots[s] <- true;
\t\t}
\t}
\tforeach (s, rec in self._extHudFields)
\t{
\t\tif (s in ownActiveSlots) continue;
\t\tif (s in claimedSlots) continue;
\t\tlocal ek = rec.key;
\t\tif (ek in merged) ek = "ext_s" + s;
\t\tmerged[ek] <- rec.field;
\t\tclaimedSlots[s] <- true;
\t}
\tself.StripNobgOnKillSlots(merged);
\treturn merged;
};

::AAA_DmgHud.CallNativeHudSetLayout <- function(fieldsTbl)
{
\tlocal self = ::AAA_DmgHud;
\tself.EnsureHudProxyHook();
\tlocal rt = getroottable();
\tlocal fn = self._origHudSetLayout;
\tif (fn == null && ("HUDSetLayout" in rt) && rt.HUDSetLayout != self.WrappedHudSetLayout)
\t{
\t\tfn = rt.HUDSetLayout;
\t}
\tif (fn == null) return false;
\tself._inInternalHudApply = true;
\tlocal ok = false;
\ttry
\t{
\t\tfn.call(rt, { Fields = fieldsTbl });
\t\tok = true;
\t}
\tcatch (e)
\t{
\t\tself._hudErr = "" + e;
\t}
\tself._inInternalHudApply = false;
\treturn ok;
};

::AAA_DmgHud.WrappedHudSetLayout <- function(tbl)
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tlocal orig = self._origHudSetLayout;
\tif (orig == null) return;
\tif (self._inInternalHudApply) return orig.call(rt, tbl);
\tif (tbl == null || typeof(tbl) != "table" || !("Fields" in tbl) || typeof(tbl.Fields) != "table")
\t{
\t\treturn orig.call(rt, tbl);
\t}
\tlocal extFields = tbl.Fields;
\tself.StripNobgOnKillSlots(extFields);
\tlocal newExt = {};
\tlocal killSlotSet = {};
\tforeach (ks in self.GetHudSlotIds()) killSlotSet[ks] <- true;
\tlocal slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
\tlocal flagNotVis = self.ResolveHudConst("HUD_FLAG_NOTVISIBLE", 0x4000);
\tlocal killConflictCount = 0;
\tlocal firstKillSlot = -1;
\tlocal firstKillName = "";
\tlocal hmConflict = false;
\tlocal hmConflictName = "";
\tforeach (k, f in extFields)
\t{
\t\tif (f == null || typeof(f) != "table" || !("slot" in f)) continue;
\t\tlocal s = f.slot;
\t\tlocal fFlags = ("flags" in f) ? f.flags : 0;
\t\tlocal isHidden = ((fFlags & flagNotVis) != 0);
\t\tlocal hasContent = ("datafunc" in f) || ("special" in f) || (("dataval" in f) && f.dataval != null && ("" + f.dataval) != "");
\t\tif (!isHidden)
\t\t{
\t\t\t// Always preserve live external field refs so yielding restores them cleanly mid-game
\t\t\tnewExt[s] <- { key = ("" + k), field = f };
\t\t\tif (s in killSlotSet)
\t\t\t{
\t\t\t\tkillConflictCount += 1;
\t\t\t\tif (firstKillSlot < 0)
\t\t\t\t{
\t\t\t\t\tfirstKillSlot = s;
\t\t\t\t\tfirstKillName = ("name" in f && f.name != null) ? ("" + f.name) : ("" + k);
\t\t\t\t}
\t\t\t}
\t\t\telse if (s == slotHm && hasContent)
\t\t\t{
\t\t\t\thmConflict = true;
\t\t\t\thmConflictName = ("name" in f && f.name != null) ? ("" + f.name) : ("" + k);
\t\t\t}
\t\t}
\t}
\tlocal prevKillConflict = self._extHasKillConflict;
\tself._extHudFields = newExt;
\tself._extHasKillConflict = (killConflictCount > 0);
\tself._lastExtHudTime = Time();

\t// Smart Auto-Yield: if any external VScript HUD actively uses Kill HUD slots (1..10, 12..14),
\t// automatically yield our Bottom Kill HUD (without modifying saved prefs!) so BOTH their HUD
\t// and our 3D Damage + Hitmarker X (slot 11) + SFX work out-of-the-box with zero troubleshooting.
\t// If the external HUD later clears/disables itself (killConflictCount == 0), auto-restore ours!
\tlocal yieldChanged = false;
\tif (killConflictCount > 0)
\t{
\t\tif (self.CFG.hud_enabled && !self._userForcedHud)
\t\t{
\t\t\tif (!self._autoYieldHud)
\t\t\t{
\t\t\t\tself._autoYieldHud = true;
\t\t\t\tyieldChanged = true;
\t\t\t}
\t\t\tself.SyncHudHidden(true);
\t\t\tself.ReportHudAutoYield(firstKillSlot, firstKillName);
\t\t}
\t\telse if (self.CFG.hud_enabled && self._userForcedHud && !self._autoYieldNotified && !self.CFG.hud_force)
\t\t{
\t\t\tself.ReportHudConflict(firstKillSlot, firstKillName);
\t\t}
\t}
\telse if (self._autoYieldHud)
\t{
\t\tself._autoYieldHud = false;
\t\tyieldChanged = true;
\t}
\telse if (prevKillConflict && self._userForcedHud)
\t{
\t\tyieldChanged = true;
\t}

\tif (hmConflict && (slotHm in self._ownActiveSlots))
\t{
\t\tself.ReportHudConflict(slotHm, hmConflictName);
\t}

\tif (self._ownHudFields.len() == 0)
\t{
\t\tself._inInternalHudApply = true;
\t\tlocal res = null;
\t\ttry { res = orig.call(rt, tbl); } catch (e0) {}
\t\tself._inInternalHudApply = false;
\t\treturn res;
\t}
\tif (yieldChanged)
\t{
\t\tself.UpdateScriptedHud(true);
\t\treturn;
\t}
\tlocal merged = self.BuildMergedHudFields(self._ownHudFields, self._ownActiveSlots);
\tif (self.CallNativeHudSetLayout(merged))
\t{
\t\tself.ClearOwnSlotTextNetProps(Entities.FindByClassname(null, "terror_gamerules"), self._ownActiveSlots);
\t\tself.ReapplyExternalHudPlacements();
\t\tself.ReapplyOwnHudPlacement();
\t}
};

::AAA_DmgHud.EnsureHudProxyHook <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tif (!("HUDSetLayout" in rt)) return false;
\tif (rt.HUDSetLayout != self.WrappedHudSetLayout)
\t{
\t\tif (self._origHudSetLayout == null) self._origHudSetLayout = rt.HUDSetLayout;
\t\trt.HUDSetLayout <- self.WrappedHudSetLayout;
\t}
\tif ("HUDPlace" in rt && rt.HUDPlace != self.WrappedHudPlace)
\t{
\t\tif (self._origHudPlace == null) self._origHudPlace = rt.HUDPlace;
\t\trt.HUDPlace <- self.WrappedHudPlace;
\t}
\tif ("DirectorScript" in rt && typeof(rt.DirectorScript) == "table")
\t{
\t\tif (("HUDSetLayout" in rt.DirectorScript) && rt.DirectorScript.HUDSetLayout != self.WrappedHudSetLayout)
\t\t{
\t\t\trt.DirectorScript.HUDSetLayout <- self.WrappedHudSetLayout;
\t\t}
\t\tif (("HUDPlace" in rt.DirectorScript) && rt.DirectorScript.HUDPlace != self.WrappedHudPlace)
\t\t{
\t\t\trt.DirectorScript.HUDPlace <- self.WrappedHudPlace;
\t\t}
\t}
\treturn true;
};

::AAA_DmgHud.CheckExternalHudOverwrite <- function()
{
\tlocal self = ::AAA_DmgHud;
\tif (self._hudConflictNotified || self._hudSuppressed || !self._hudPrimed) return;
\tif (self._hudLastKey == "" || self._hudLastKey == "intro" || self._hudLastKey == "off") return;
\tif ((Time() - self._roundStartTime) < 3.5) return;
\tlocal gr = Entities.FindByClassname(null, "terror_gamerules");
\tif (gr == null || !gr.IsValid()) return;
\tlocal flagNotVis = self.ResolveHudConst("HUD_FLAG_NOTVISIBLE", 0x4000);
\tlocal flagTeamSurv = self.ResolveHudConst("HUD_FLAG_TEAM_SURVIVORS", 0x400);
\tlocal rt = getroottable();
\tlocal hmVis = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker) && rt.AAA_Hitmarker.CFG.enabled && rt.AAA_Hitmarker.CFG.enable_visual;
\tlocal slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
\tif (hmVis)
\t{
\t\tlocal fHm = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slotHm);
\t\tif (fHm >= 0 && ((fHm & flagTeamSurv) == 0 || (fHm & flagNotVis) != 0))
\t\t{
\t\t\tself.ReportHudConflict(slotHm, "HudScriptedMode");
\t\t\treturn;
\t\t}
\t}
\tif (self.CFG.hud_enabled && !self._autoYieldHud)
\t{
\t\tlocal slot1 = self.ResolveHudConst("HUD_LEFT_BOT", 1);
\t\tlocal f1 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slot1);
\t\tif (f1 >= 0 && ((f1 & flagTeamSurv) == 0 || (f1 & flagNotVis) != 0))
\t\t{
\t\t\tself.ReportHudConflict(slot1, "HudScriptedMode");
\t\t}
\t}
};

::AAA_DmgHud.UpdateScriptedHud <- function(forceApply = false)
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tif (!("HUDSetLayout" in rt) || !("HUDPlace" in rt))
\t{
\t\tself._hudErr = "missing_HUDSetLayout_or_HUDPlace";
\t\treturn;
\t}
\tself.EnsureHudProxyHook();

\t// Server registers HUD_* constants in ::DirectorScript rather than root table ::
\tlocal slots = self.GetHudSlotIds();
\tlocal slot0 = self.ResolveHudConst("HUD_LEFT_TOP", 0);
\tlocal slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
\tlocal flagNotVis = self.ResolveHudConst("HUD_FLAG_NOTVISIBLE", 0x4000);
\tlocal flagTeamSurv = self.ResolveHudConst("HUD_FLAG_TEAM_SURVIVORS", 0x400);
\tlocal flagNobg = self.ResolveHudConst("HUD_FLAG_NOBG", 0x40);

\tlocal gr = Entities.FindByClassname(null, "terror_gamerules");
\tlocal introHide = self.IsIntroCameraActive(gr);
\tlocal wasSuppressed = self._hudSuppressed;
\tlocal effectiveHudOn = self.CFG.hud_enabled && !self._autoYieldHud;
\tif (introHide)
\t{
\t\tself._hudSuppressed = true;
\t\tif (forceApply || self._hudLastKey != "intro")
\t\t{
\t\t\tself.SyncHudHidden();
\t\t\tlocal hideIntro = {};
\t\t\thideIntro["e11"] <- { slot = slotHm, dataval = "", flags = flagNotVis, name = "aaa_hm_e11" };
\t\t\tfor (local k = 0; k < 13; k += 1)
\t\t\t{
\t\t\t\thideIntro[format("k%02d", k + 1)] <- { slot = slots[k], dataval = "", flags = flagNotVis, name = format("aaa_dmg_k%02d", k + 1) };
\t\t\t}
\t\t\tself._ownHudFields = hideIntro;
\t\t\tself._ownActiveSlots = {};
\t\t\tself._lastPlaceHm = false;
\t\t\tlocal mergedIntro = self.BuildMergedHudFields(hideIntro, self._ownActiveSlots);
\t\t\tself.CallNativeHudSetLayout(mergedIntro);
\t\t\tself.ReapplyExternalHudPlacements();
\t\t\tif (self._forcedChallenge && self._extHudFields.len() == 0 && gr != null && gr.IsValid())
\t\t\t{
\t\t\t\tself.WriteChallengeFlag(gr, 0);
\t\t\t\tself._forcedChallenge = false;
\t\t\t}
\t\t\tself._hudLastText = "";
\t\t\tself._hudLastKey = "intro";
\t\t}
\t\treturn;
\t}
\tself._hudSuppressed = false;
\tif (wasSuppressed) forceApply = true;
\tlocal hmVis = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker) && rt.AAA_Hitmarker.CFG.enabled && rt.AAA_Hitmarker.CFG.enable_visual;
\tif (!effectiveHudOn)
\t{
\t\tlocal offKey = (self._autoYieldHud ? "yield_" : "off_") + (hmVis ? "hm" : "0");
\t\tif (forceApply || self._hudLastKey != offKey)
\t\t{
\t\t\tself.SyncHudHidden(forceApply);
\t\t\tlocal hideFields = {};
\t\t\tlocal activeOff = {};
\t\t\thideFields["e11"] <- { slot = slotHm, dataval = hmVis ? " " : "", flags = hmVis ? flagTeamSurv : flagNotVis, name = "aaa_hm_e11" };
\t\t\tif (hmVis) activeOff[slotHm] <- true;
\t\t\tfor (local k = 0; k < 13; k += 1)
\t\t\t{
\t\t\t\thideFields[format("k%02d", k + 1)] <- { slot = slots[k], dataval = "", flags = flagNotVis, name = format("aaa_dmg_k%02d", k + 1) };
\t\t\t}
\t\t\tself._ownHudFields = hideFields;
\t\t\tself._ownActiveSlots = activeOff;
\t\t\tself._lastPlaceCi = "";
\t\t\tself._lastPlaceHm = hmVis;
\t\t\tlocal mergedOff = self.BuildMergedHudFields(hideFields, activeOff);
\t\t\tif (self.CallNativeHudSetLayout(mergedOff))
\t\t\t{
\t\t\t\tself.ClearOwnSlotTextNetProps(gr, activeOff);
\t\t\t\tself.ReapplyExternalHudPlacements();
\t\t\t\tif (hmVis)
\t\t\t\t{
\t\t\t\t\tself.CallNativeHudPlace(slotHm, 277.001 / 640.0, 197.001 / 480.0, 86.001 / 640.0, 86.001 / 480.0);
\t\t\t\t}
\t\t\t}
\t\t\tif (hmVis || self._extHudFields.len() > 0)
\t\t\t{
\t\t\t\tif (gr != null && gr.IsValid() && self.ReadChallengeFlag(gr) == 0)
\t\t\t\t{
\t\t\t\t\tif (self.WriteChallengeFlag(gr, 1)) self._forcedChallenge = true;
\t\t\t\t}
\t\t\t}
\t\t\telse if (self._forcedChallenge && self._extHudFields.len() == 0 && gr != null && gr.IsValid())
\t\t\t{
\t\t\t\tself.WriteChallengeFlag(gr, 0);
\t\t\t\tself._forcedChallenge = false;
\t\t\t}
\t\t\tself._hudLastText = "";
\t\t\tself._hudLastKey = offKey;
\t\t}
\t\treturn;
\t}

\tlocal st = self.GetHudPrimaryState();
\tlocal rawCi = (st != null) ? st.ciKills : 0;
\tlocal rawSi = (st != null) ? st.siKills : 0;
\tlocal rawHi = (st != null && ("hiKills" in st)) ? st.hiKills : 0;
\tlocal ciVal = rawCi < 0 ? 0 : (rawCi > __HUD_CI_MAX__ ? __HUD_CI_MAX__ : rawCi);
\tlocal siVal = rawSi < 0 ? 0 : (rawSi > __HUD_SI_MAX__ ? __HUD_SI_MAX__ : rawSi);
\tlocal hiVal = rawHi < 0 ? 0 : (rawHi > __HUD_HI_MAX__ ? __HUD_HI_MAX__ : rawHi);
\tlocal synced = self.SyncHudConVars(ciVal, siVal, hiVal, (forceApply && !self._hudPrimed) || self._hudBlanked || wasSuppressed);
\tif (!synced) return;
\tif ((self._hudLastKey == "" || self._hudLastKey == "intro") && (Time() - self._hudPrimeTime) < 0.08)
\t{
\t\tself.ScheduleCode("::AAA_DmgHud.UpdateScriptedHud(true);", 0.09);
\t\treturn;
\t}

\tif (gr != null && gr.IsValid())
\t{
\t\tlocal curChal = self.ReadChallengeFlag(gr);
\t\tif (curChal == 0)
\t\t{
\t\t\tif (self.WriteChallengeFlag(gr, 1)) self._forcedChallenge = true;
\t\t}
\t}

\tlocal ciStr = format("%d", ciVal);
\tlocal siStr = format("%d", siVal);
\tlocal hiStr = format("%d", hiVal);
\tlocal ciLen = ciStr.len();
\tlocal siLen = siStr.len();
\tlocal hiLen = hiStr.len();
\tlocal suppressExtAll = self._userForcedHud && self._extHasKillConflict;
\tlocal lenKey = format("%s|%s|%d|%d|%d|%d|%d|1|%d|%d", self.CFG.hud_pos, self.CFG.hud_scale, self.CFG.hud_off_x, self.CFG.hud_off_y, ciLen, siLen, hiLen, hmVis ? 1 : 0, suppressExtAll ? 1 : 0);
\tself._hudLastText = format("%d|%d|%d", ciVal, siVal, hiVal);
\tif (!forceApply && lenKey == self._hudLastKey) return;

\tlocal fields = {};
\tlocal activeSlots = {};
\tfields["e11"] <- { slot = slotHm, dataval = hmVis ? " " : "", flags = hmVis ? flagTeamSurv : flagNotVis, name = "aaa_hm_e11" };
\tif (hmVis) activeSlots[slotHm] <- true;
\tif (suppressExtAll)
\t{
\t\t// Clean mutual swap: hide Slot 0 title/header only when swapping over a conflicting multi-slot HUD
\t\t// (non-conflicting Slot 0 speedometers/timers have _extHasKillConflict == false and stay untouched).
\t\tfields["e00"] <- { slot = slot0, dataval = "", flags = flagNotVis, name = "aaa_dmg_e00_hide" };
\t\tactiveSlots[slot0] <- true;
\t}
\tlocal ciStartArr = 5 - ciLen;
\tlocal siStartArr = 9 - siLen;
\tlocal hiStartArr = 13 - hiLen;
\tfor (local k = 0; k < 13; k += 1)
\t{
\t\tlocal isVis = (k == 0) || (k >= ciStartArr && k <= 4)
\t\t\t|| (k == 5) || (k >= siStartArr && k <= 8)
\t\t\t|| (k == 9) || (k >= hiStartArr && k <= 12);
\t\tactiveSlots[slots[k]] <- true;
\t\tfields[format("k%02d", k + 1)] <- {
\t\t\tslot = slots[k],
\t\t\tdataval = isVis ? " " : "",
\t\t\tflags = isVis ? flagTeamSurv : flagNotVis,
\t\t\tname = format("aaa_dmg_k%02d", k + 1),
\t\t};
\t}
\tself._ownHudFields = fields;
\tself._ownActiveSlots = activeSlots;
\tself._lastPlaceCi = ciStr;
\tself._lastPlaceSi = siStr;
\tself._lastPlaceHi = hiStr;
\tself._lastPlaceHm = hmVis;
\tlocal merged = self.BuildMergedHudFields(fields, activeSlots);
\tif (self.CallNativeHudSetLayout(merged))
\t{
\t\tself.ClearOwnSlotTextNetProps(gr, activeSlots);
\t\tself.ReapplyExternalHudPlacements();
\t\tself.ReapplyOwnHudPlacement();
\t\tself._hudLastKey = lenKey;
\t\tself._hudErr = "";
\t}
};

::AAA_DmgHud.SyncHitmarkerToCfg <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tif (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
\t{
\t\tself.CFG.hm_enabled = rt.AAA_Hitmarker.CFG.enabled ? true : false;
\t\tlocal hv = ("sound_volume" in rt.AAA_Hitmarker.CFG) ? self.NormalizeAudioVol(rt.AAA_Hitmarker.CFG.sound_volume, 50) : self.NormalizeAudioVol(self.CFG.hm_vol, 50);
\t\tif (!rt.AAA_Hitmarker.CFG.enable_sound) hv = 0;
\t\tself.CFG.hm_vol = hv;
\t\tself.CFG.hm_sound = (hv > 0);
\t}
};

::AAA_DmgHud.ApplyHitmarkerPrefs <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
\tself.CFG.hm_vol = hv;
\tself.CFG.hm_sound = (hv > 0);
\tlocal uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\tself.CFG.ui_vol = uv;
\tself.CFG.ui_sfx = (uv > 0);
\tlocal rt = getroottable();
\tif (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
\t{
\t\tlocal hm = rt.AAA_Hitmarker;
\t\thm.CFG.enabled = self.CFG.hm_enabled ? true : false;
\t\thm.CFG.sound_volume <- hv;
\t\thm.CFG.enable_sound = (hv > 0);
\t\thm.CFG.ignore_fire_dot = self.CFG.ignore_fire_dot ? true : false;
\t}
};

::AAA_DmgHud.BuildPrefsPayload <- function()
{
\tlocal self = ::AAA_DmgHud;
\tself.SyncHitmarkerToCfg();
\tlocal hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
\tlocal uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\treturn {
\t\tv = 5,
\t\tenabled = self.CFG.enabled,
\t\tpopup_mode = self.NormalizePopupMode(self.CFG.popup_mode),
\t\tdmg_anim = self.NormalizeDmgAnim(self.CFG.dmg_anim),
\t\tdmg_alpha = self.NormalizeDmgAlpha(self.CFG.dmg_alpha),
\t\tdmg_speed = self.NormalizeDmgSpeed(self.CFG.dmg_speed),
\t\toutline = self.CFG.outline,
\t\tsize_bias = self.CFG.size_bias,
\t\tshow_common_dmg = self.CFG.show_common_dmg,
\t\tshow_si_dmg = self.CFG.show_si_dmg,
\t\tshow_target_hp = (self.NormalizeHpRingMode(self.CFG.hp_ring_mode) != "off"),
\t\thp_ring_mode = self.NormalizeHpRingMode(self.CFG.hp_ring_mode),
\t\thud_enabled = self.CFG.hud_enabled,
\t\thud_force = self.CFG.hud_force,
\t\thud_mode = self.CFG.hud_mode,
\t\thud_pos = self.CFG.hud_pos,
\t\thud_scale = self.CFG.hud_scale,
\t\thud_off_x = self.CFG.hud_off_x,
\t\thud_off_y = self.CFG.hud_off_y,
\t\thud_step = self.NormalizeHudStep(self.CFG.hud_step),
\t\tignore_fire_dot = self.CFG.ignore_fire_dot,
\t\tmenu_lang = self.CFG.menu_lang,
\t\tlang_manual = self.CFG.lang_manual,
\t\thm_enabled = self.CFG.hm_enabled,
\t\thm_sound = (hv > 0),
\t\thm_vol = hv,
\t\tui_sfx = (uv > 0),
\t\tui_vol = uv,
\t};
};

::AAA_DmgHud.ApplyPrefs <- function(prefs)
{
\tlocal self = ::AAA_DmgHud;
\tif (typeof(prefs) != "table") return;
\tlocal pv = ("v" in prefs) ? prefs.v.tointeger() : 3;
\tif ("enabled" in prefs) self.CFG.enabled = prefs.enabled ? true : false;
\tif ("popup_mode" in prefs) self.CFG.popup_mode = self.NormalizePopupMode(prefs.popup_mode);
\tif ("dmg_anim" in prefs) self.CFG.dmg_anim = self.NormalizeDmgAnim(prefs.dmg_anim);
\tif ("dmg_alpha" in prefs) self.CFG.dmg_alpha = self.NormalizeDmgAlpha(prefs.dmg_alpha);
\tif ("dmg_speed" in prefs) self.CFG.dmg_speed = self.NormalizeDmgSpeed(prefs.dmg_speed);
\tif (("outline" in prefs) && (prefs.outline in self.MODELS)) self.CFG.outline = prefs.outline;
\tif ("size_bias" in prefs) self.CFG.size_bias = prefs.size_bias;
\tif ("show_common_dmg" in prefs) self.CFG.show_common_dmg = prefs.show_common_dmg ? true : false;
\tif ("show_si_dmg" in prefs) self.CFG.show_si_dmg = prefs.show_si_dmg ? true : false;
\tif ("show_target_hp" in prefs) self.CFG.show_target_hp = prefs.show_target_hp ? true : false;
\tif ("hp_ring_mode" in prefs)
\t{
\t\tself.CFG.hp_ring_mode = self.NormalizeHpRingMode(prefs.hp_ring_mode);
\t\tself.CFG.show_target_hp = (self.CFG.hp_ring_mode != "off");
\t}
\telse if ("show_target_hp" in prefs)
\t{
\t\tself.CFG.hp_ring_mode = self.CFG.show_target_hp ? "fade" : "off";
\t}
\tif ("hud_enabled" in prefs) self.CFG.hud_enabled = prefs.hud_enabled ? true : false;
\tif ("hud_force" in prefs) self.CFG.hud_force = prefs.hud_force ? true : false;
\tself._userForcedHud = (self.CFG.hud_enabled && self.CFG.hud_force) ? true : false;
\tif (self._userForcedHud) self._autoYieldHud = false;
\tif (("hud_mode" in prefs) && prefs.hud_mode == "kills") self.CFG.hud_mode = "kills";
\tif (("hud_pos" in prefs) && (prefs.hud_pos == "bot" || prefs.hud_pos == "low" || prefs.hud_pos == "top" || prefs.hud_pos == "tr" || prefs.hud_pos == "tl")) self.CFG.hud_pos = prefs.hud_pos;
\tif (("hud_scale" in prefs) && (prefs.hud_scale == "720p" || prefs.hud_scale == "1080p" || prefs.hud_scale == "2k" || prefs.hud_scale == "4k" || prefs.hud_scale == "l" || prefs.hud_scale == "m" || prefs.hud_scale == "s" || prefs.hud_scale == "xs")) self.CFG.hud_scale = prefs.hud_scale;
\tif ("hud_off_x" in prefs)
\t{
\t\tlocal ox = prefs.hud_off_x.tointeger();
\t\tif (ox < -960) ox = -960;
\t\tif (ox > 960) ox = 960;
\t\tself.CFG.hud_off_x = ox;
\t}
\tif ("hud_off_y" in prefs)
\t{
\t\tlocal oy = prefs.hud_off_y.tointeger();
\t\tif (oy < -540) oy = -540;
\t\tif (oy > 540) oy = 540;
\t\tself.CFG.hud_off_y = oy;
\t}
\tif ("hud_step" in prefs) self.CFG.hud_step = self.NormalizeHudStep(prefs.hud_step.tointeger());
\tif ("ignore_fire_dot" in prefs) self.CFG.ignore_fire_dot = prefs.ignore_fire_dot ? true : false;
\tif (("menu_lang" in prefs) && (prefs.menu_lang == "cn" || prefs.menu_lang == "en")) self.CFG.menu_lang = prefs.menu_lang;
\tif ("lang_manual" in prefs) self.CFG.lang_manual = prefs.lang_manual ? true : false;
\tif ("hm_enabled" in prefs) self.CFG.hm_enabled = prefs.hm_enabled ? true : false;
\tif ("hm_vol" in prefs) self.CFG.hm_vol = self.NormalizeAudioVol(prefs.hm_vol, 50);
\tif ("ui_vol" in prefs) self.CFG.ui_vol = self.NormalizeAudioVol(prefs.ui_vol, 50);
\tif (pv < 4)
\t{
\t\tif (("hm_sound" in prefs) && !prefs.hm_sound) self.CFG.hm_vol = 0;
\t\telse if (self.CFG.hm_vol == 100) self.CFG.hm_vol = 50;
\t\tif (("ui_sfx" in prefs) && !prefs.ui_sfx) self.CFG.ui_vol = 0;
\t}
\tif (pv < 5)
\t{
\t\tself.CFG.dmg_anim = "apex";
\t}
\tself.CFG.hm_sound = (self.CFG.hm_vol > 0);
\tself.CFG.ui_sfx = (self.CFG.ui_vol > 0);
\tself.ApplyHitmarkerPrefs();
};

::AAA_DmgHud.SavePrefsToDisk <- function()
{
\tlocal self = ::AAA_DmgHud;
\tself.SyncHitmarkerToCfg();
\tlocal hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
\tlocal uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\tlocal data = format(
\t\t"v=5;enabled=%d;popup_mode=%s;show_common_dmg=%d;show_si_dmg=%d;show_target_hp=%d;hud_enabled=%d;hud_force=%d;hud_pos=%s;hud_scale=%s;hud_off_x=%d;hud_off_y=%d;hud_step=%d;outline=%s;size_bias=%d;ignore_fire_dot=%d;menu_lang=%s;hm_enabled=%d;hm_sound=%d;hm_vol=%d;ui_sfx=%d;ui_vol=%d;",
\t\tself.CFG.enabled ? 1 : 0,
\t\tself.NormalizePopupMode(self.CFG.popup_mode),
\t\tself.CFG.show_common_dmg ? 1 : 0,
\t\tself.CFG.show_si_dmg ? 1 : 0,
\t\tself.CFG.show_target_hp ? 1 : 0,
\t\tself.CFG.hud_enabled ? 1 : 0,
\t\tself.CFG.hud_force ? 1 : 0,
\t\tself.CFG.hud_pos,
\t\tself.NormalizeHudScale(self.CFG.hud_scale),
\t\tself.CFG.hud_off_x,
\t\tself.CFG.hud_off_y,
\t\tself.NormalizeHudStep(self.CFG.hud_step),
\t\tself.GetStyle(),
\t\tself.CFG.size_bias,
\t\tself.CFG.ignore_fire_dot ? 1 : 0,
\t\tself.CFG.menu_lang,
\t\tself.CFG.hm_enabled ? 1 : 0,
\t\t(hv > 0) ? 1 : 0,
\t\thv,
\t\t(uv > 0) ? 1 : 0,
\t\tuv
\t) + format("lang_manual=%d;dmg_anim=%s;hp_ring_mode=%s;dmg_alpha=%s;dmg_speed=%s;", self.CFG.lang_manual ? 1 : 0, self.NormalizeDmgAnim(self.CFG.dmg_anim), self.NormalizeHpRingMode(self.CFG.hp_ring_mode), self.NormalizeDmgAlpha(self.CFG.dmg_alpha), self.NormalizeDmgSpeed(self.CFG.dmg_speed));
\ttry { StringToFile(self.PREFS_FILE, data); } catch (e) {}
};

::AAA_DmgHud.LoadPrefsFromDisk <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal raw = null;
\ttry { raw = FileToString(self.PREFS_FILE); } catch (e) {}
\tif (raw == null || typeof(raw) != "string" || raw.len() == 0) return false;
\tlocal prefs = {};
\tlocal tokens = split(raw, ";");
\tforeach (tok in tokens)
\t{
\t\tlocal clean = strip(tok);
\t\tif (clean.len() == 0) continue;
\t\tlocal eq = clean.find("=");
\t\tif (eq == null || eq <= 0) continue;
\t\tlocal k = strip(clean.slice(0, eq));
\t\tlocal v = strip(clean.slice(eq + 1));
\t\tif (k == "enabled" || k == "show_common_dmg" || k == "show_si_dmg" || k == "show_target_hp" || k == "hud_enabled" || k == "hud_force" || k == "ignore_fire_dot" || k == "hm_enabled" || k == "hm_sound" || k == "ui_sfx" || k == "lang_manual")
\t\t{
\t\t\tprefs[k] <- (v == "1" || v == "true");
\t\t}
\t\telse if (k == "size_bias")
\t\t{
\t\t\tlocal sb = 0;
\t\t\ttry { sb = v.tointeger(); } catch (e2) { sb = 0; }
\t\t\tif (sb < -1) sb = -1;
\t\t\tif (sb > 1) sb = 1;
\t\t\tprefs[k] <- sb;
\t\t}
\t\telse if (k == "v" || k == "hud_off_x" || k == "hud_off_y" || k == "hud_step" || k == "hm_vol" || k == "ui_vol")
\t\t{
\t\t\tlocal iv = 0;
\t\t\ttry { iv = v.tointeger(); } catch (e3) { iv = 0; }
\t\t\tprefs[k] <- iv;
\t\t}
\t\telse if (k == "hud_pos" || k == "hud_scale" || k == "outline" || k == "popup_mode" || k == "menu_lang" || k == "dmg_anim" || k == "hp_ring_mode" || k == "dmg_alpha" || k == "dmg_speed")
\t\t{
\t\t\tprefs[k] <- v;
\t\t}
\t}
\tif (prefs.len() == 0) return false;
\tlocal legacyLangPresent = (!("lang_manual" in prefs) && ("menu_lang" in prefs) && (prefs.menu_lang == "cn" || prefs.menu_lang == "en"));
\tif (legacyLangPresent) prefs.lang_manual <- true;
\tlocal needUpgradeSave = (!("v" in prefs) || prefs.v < 5 || legacyLangPresent);
\tself.ApplyPrefs(prefs);
\tif (needUpgradeSave) self.SavePrefsToDisk();
\treturn true;
};

::AAA_DmgHud.SaveCampaignState <- function(activeFlag)
{
\tlocal self = ::AAA_DmgHud;
\tlocal players = {};
\tlocal host = null;
\ttry { host = GetListenServerHost(); } catch (e) {}
\tforeach (_, st in self._pStats)
\t{
\t\tlocal rec = {
\t\t\tkills = st.kills,
\t\t\tciKills = st.ciKills,
\t\t\tsiKills = st.siKills,
\t\t\thiKills = ("hiKills" in st) ? st.hiKills : 0,
\t\t\ths = st.hs,
\t\t\ttotalDmg = st.totalDmg,
\t\t};
\t\tplayers[st.name] <- rec;
\t\tif (host != null && st.player == host)
\t\t{
\t\t\tplayers["__host"] <- rec;
\t\t}
\t}
\ttry
\t{
\t\tSaveTable("_aaa_dmg_hud_campaign", {
\t\t\tactive = activeFlag,
\t\t\tplayers = players,
\t\t\tprefs = self.BuildPrefsPayload(),
\t\t});
\t}
\tcatch (e2) {}
};

::AAA_DmgHud.InitCampaignFromSave <- function()
{
\tlocal self = ::AAA_DmgHud;
\tif (self._vmRestored) return;
\tself._vmRestored = true;
\tlocal rec = {};
\ttry { RestoreTable("_aaa_dmg_hud_campaign", rec); } catch (e) {}
\tlocal loadedDisk = self.LoadPrefsFromDisk();
\tif (!loadedDisk && ("prefs" in rec)) self.ApplyPrefs(rec.prefs);
\tself.EnsureAutoLanguage(null);
\tself.ApplyHitmarkerPrefs();
\tif (("active" in rec) && rec.active == 1 && ("players" in rec) && typeof(rec.players) == "table")
\t{
\t\tself._chapterEntryStats = rec.players;
\t}
\telse
\t{
\t\tself._chapterEntryStats = {};
\t}
\t// Clear active carryover flag right away so chapter wipe or restart resets to 0/0 cleanly
\tself.SaveCampaignState(0);
};

::AAA_DmgHud.ContainsCjkHanzi <- function(name)
{
\tif (name == null || typeof(name) != "string") return false;
\tlocal n = name.len();
\tfor (local i = 0; i + 2 < n; i++)
\t{
\t\tlocal b0 = name[i] & 0xFF;
\t\tif (b0 < 0xE4 || b0 > 0xE9) continue;
\t\tlocal b1 = name[i + 1] & 0xFF;
\t\tlocal b2 = name[i + 2] & 0xFF;
\t\tif (b1 < 0x80 || b1 > 0xBF || b2 < 0x80 || b2 > 0xBF) continue;
\t\tif (b0 == 0xE4 && b1 < 0xB8) continue;
\t\treturn true;
\t}
\treturn false;
};

::AAA_DmgHud.DetectClientLanguage <- function(player = null)
{
\tlocal self = ::AAA_DmgHud;
\tlocal target = null;
\ttry
\t{
\t\tlocal host = GetListenServerHost();
\t\tif (self.IsHumanSurvivor(host)) target = host;
\t}
\tcatch (e0) {}
\tif (target == null && self.IsHumanSurvivor(player)) target = player;
\tlocal entIdx = 0;
\tif (target != null)
\t{
\t\ttry { entIdx = target.GetEntityIndex(); } catch (e1) { entIdx = 0; }
\t}

\t// 1) Check `english` (FCVAR_USERINFO) FIRST: client.dll sets `english=1` strictly when the actual
\t//    running L4D2 UI language (`-language` launch arg or Steam per-game language) is English,
\t//    whereas `cl_language` reads the global Steam client registry (HKCU/Software/Valve/Steam/Language)
\t//    and stays `schinese` even when the user explicitly sets L4D2 to English.
\tlocal engFlag = "";
\tif (entIdx > 0)
\t{
\t\ttry
\t\t{
\t\t\tlocal ev = Convars.GetClientConvarValue("english", entIdx);
\t\t\tif (ev != null && typeof(ev) == "string") engFlag = strip(ev).tolower();
\t\t}
\t\tcatch (e5) {}
\t}
\tif (engFlag == "")
\t{
\t\ttry
\t\t{
\t\t\tlocal sev = Convars.GetStr("english");
\t\t\tif (sev != null && typeof(sev) == "string") engFlag = strip(sev).tolower();
\t\t}
\t\tcatch (e6) {}
\t}
\tif (engFlag == "1" || engFlag == "true")
\t{
\t\treturn "en";
\t}

\t// 2) Running a non-English game UI (`english=0`) or convar unavailable: inspect `cl_language`
\t//    to separate Chinese (`schinese`/`tchinese`) from other non-English locales (`russian`, `japanese`, etc.).
\tlocal clLang = "";
\tif (entIdx > 0)
\t{
\t\ttry
\t\t{
\t\t\tlocal cv = Convars.GetClientConvarValue("cl_language", entIdx);
\t\t\tif (cv != null && typeof(cv) == "string") clLang = strip(cv).tolower();
\t\t}
\t\tcatch (e2) {}
\t}
\tif (clLang == "")
\t{
\t\ttry
\t\t{
\t\t\tlocal sv = Convars.GetStr("cl_language");
\t\t\tif (sv != null && typeof(sv) == "string") clLang = strip(sv).tolower();
\t\t}
\t\tcatch (e3) {}
\t}

\tif (clLang == "schinese" || clLang == "tchinese" || clLang == "simplified chinese" || clLang == "traditional chinese" || clLang == "chinese" || clLang == "zh" || clLang.find("chinese") != null)
\t{
\t\treturn "cn";
\t}
\tif (clLang != "" && clLang != "english" && clLang != "unknown")
\t{
\t\treturn "en";
\t}

\t// 3) Rare case: English Steam client (`cl_language=english` or empty) running a non-English game UI
\t//    (`english=0`, e.g. `-language schinese`): disambiguate Chinese via UTF-8 Hanzi in player name.
\tif (engFlag == "0" || engFlag == "false")
\t{
\t\tif (target != null)
\t\t{
\t\t\tlocal pname = "";
\t\t\ttry { pname = target.GetPlayerName(); } catch (e4) { pname = ""; }
\t\t\tif (self.ContainsCjkHanzi(pname)) return "cn";
\t\t}
\t}
\treturn "en";
};

::AAA_DmgHud.EnsureAutoLanguage <- function(player = null)
{
\tlocal self = ::AAA_DmgHud;
\tif (self.CFG.lang_manual)
\t{
\t\tself._langDetected = true;
\t\treturn;
\t}
\tif (self._langDetected) return;
\tlocal hasTarget = false;
\ttry
\t{
\t\tlocal host = GetListenServerHost();
\t\tif (self.IsHumanSurvivor(host)) hasTarget = true;
\t}
\tcatch (e) {}
\tif (!hasTarget && self.IsHumanSurvivor(player)) hasTarget = true;
\tself.CFG.menu_lang = self.DetectClientLanguage(player);
\tif (hasTarget)
\t{
\t\tself._langDetected = true;
\t}
};

::AAA_DmgHud.HydrateConnectedPlayers <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal p = null;
\twhile ((p = Entities.FindByClassname(p, "player")) != null)
\t{
\t\tif (self.IsHumanSurvivor(p))
\t\t{
\t\t\tself.GetPlayerState(p);
\t\t\tself.EnsureAutoLanguage(p);
\t\t}
\t}
};

::AAA_DmgHud.ComputeScaleForDistance <- function(dist)
{
\tlocal self = ::AAA_DmgHud;
\tlocal s = 1;
\tif (dist > 1450.0) s = 4;
\telse if (dist > 800.0) s = 3;
\telse if (dist > 340.0) s = 2;
\ts += self.CFG.size_bias;
\tif (s < 1) s = 1;
\tif (s > 4) s = 4;
\treturn s;
};

::AAA_DmgHud.EmitPopupBundle <- function(entIdx, player, st, dmg, isHs, isSpecialHit, killsCi, killsSi, killsHi, targetEnt, targetKey, targetDead, targetPos, showHp, hpPctOverride)
{
\tlocal self = ::AAA_DmgHud;
\tlocal anyKill = (killsCi > 0 || killsSi > 0 || killsHi > 0);
\tif (!self.CFG.enabled)
\t{
\t\tif (anyKill) self.UpdateScriptedHud(false);
\t\treturn;
\t}

\tlocal pMode = self.NormalizePopupMode(self.CFG.popup_mode);
\tlocal isSpecialKill = (killsSi > 0 || killsHi > 0);
\tlocal now = Time();
\tlocal basis = self.GetCameraBasis(player);
\tlocal eyePos = player.EyePosition();

\tlocal rawPos = targetPos;
\tif (rawPos == null && targetEnt != null && targetEnt.IsValid())
\t{
\t\trawPos = self.GetEntityWorldAnchor(targetEnt);
\t}
\tif (rawPos == null && st.lastVictimPos != null && (now - st.lastHitTime) <= 0.6)
\t{
\t\trawPos = st.lastVictimPos;
\t}
\tif (rawPos == null)
\t{
\t\trawPos = eyePos + basis.fwd * 155.0;
\t}
\telse
\t{
\t\tst.lastVictimPos = rawPos;
\t\tst.lastHitTime = now;
\t}

\tlocal toEye = eyePos - rawPos;
\tlocal dist = toEye.Length();
\tif (dist < 42.0) dist = 42.0;
\tlocal eyeDir = toEye * (1.0 / dist);
\t// Do not pull sprites toward the player's eyeball at close range ($ignorez 1 already prevents clipping):
\t// 0u pull under 110u, smoothly ramping to 16u above 220u -> avoids 1.5x point-blank perspective blow-up!
\tlocal eyePull = (dist <= 110.0) ? 0.0 : ((dist >= 220.0) ? 16.0 : ((dist - 110.0) * (16.0 / 110.0)));
\tlocal anchor = rawPos + eyeDir * eyePull;

\tlocal scaleIdx = self.ComputeScaleForDistance(dist);
\tlocal unit = 16.06 * scaleIdx;
\tlocal depthStep = dist * 0.014;
\tif (depthStep < 0.85) depthStep = 0.85;
\telse if (depthStep > 4.0) depthStep = 4.0;

\t// 3-tier close-range anti-occlusion (melee / point-blank shotgun) + player-selectable opacity (dmg_alpha):
\t//   Sizing: >= 165u 1.0x full | 115..165u 0.68x mini | < 115u 0.48x 32x32 micro (no double-size punch)
\t//   Opacity: "auto" (100% mid/far, smoothly softens to 62% <=55u) | "100" | "75" | "50"
\tlocal alphaMode = self.NormalizeDmgAlpha(self.CFG.dmg_alpha);
\tlocal spdMult = self.GetDmgSpeedMult();
\tlocal spdSq = spdMult * spdMult;
\tlocal closeAlpha = 1.0;
\tif (alphaMode == "auto")
\t{
\t\tlocal closeT = (dist >= 155.0) ? 1.0 : ((dist <= 55.0) ? 0.0 : ((dist - 55.0) / 100.0));
\t\tcloseAlpha = 0.62 + 0.38 * closeT;
\t}
\telse if (alphaMode == "75") closeAlpha = 0.75;
\telse if (alphaMode == "50") closeAlpha = 0.50;
\tlocal allowClosePunch = (dist >= 115.0);
\tlocal closeScaleIdx = scaleIdx;
\tlocal closeTier = 0;
\tif (dist < 115.0)
\t{
\t\tif (closeScaleIdx > 1)
\t\t{
\t\t\tcloseScaleIdx -= 1;
\t\t\tcloseTier = 1;
\t\t}
\t\telse
\t\t{
\t\t\tcloseTier = 2;
\t\t}
\t}
\telse if (dist < 165.0)
\t{
\t\tif (closeScaleIdx > 1) closeScaleIdx -= 1;
\t\telse closeTier = 1;
\t}
\tlocal closeUnit = (closeTier >= 2) ? (8.03 * closeScaleIdx) : (16.06 * closeScaleIdx * ((closeTier == 1) ? 0.72 : 1.0));
\tlocal closePeak = (255.0 * closeAlpha + 0.5).tointeger();
\tif (closePeak < 90) closePeak = 90;
\telse if (closePeak > 255) closePeak = 255;
\tlocal closeInit = (closePeak * 0.48 + 0.5).tointeger();
\tif (closeInit < 50) closeInit = 50;
\telse if (closeInit > 115) closeInit = 115;
\tlocal statsDirty = false;

\t// 1) Floating Damage (-dmg): shown in "all" and "dmg" modes, independently filterable for Common vs SI/Boss
\tlocal isSpecialTarget = (isSpecialHit || isSpecialKill || killsSi > 0 || killsHi > 0);
\tlocal showDmgNums = (pMode == "all" || pMode == "dmg");
\tlocal showKillSkulls = (pMode != "dmg");
\tif (dmg > 0 && showDmgNums)
\t{
\t\tlocal allowDmg = isSpecialTarget ? self.CFG.show_si_dmg : self.CFG.show_common_dmg;
\t\tif (allowDmg)
\t\t{
\t\t\tlocal animMode = self.NormalizeDmgAnim(self.CFG.dmg_anim);
\t\t\tlocal awayDir = eyeDir * -1.0;
\t\t\tif (animMode == "apex" && isSpecialTarget && targetKey > 0)
\t\t\t{
\t\t\t\t// Style B (Apex Hybrid, default for SI/Tank/Witch): foreground warm-gold rolling total +
\t\t\t\t// compact sparks emerging tightly from behind it in newest-on-top depth order.
\t\t\t\tlocal frontOff = depthStep * 3.0;
\t\t\t\tlocal cumTier = closeTier;
\t\t\t\tlocal sparkTier = (closeTier == 0) ? 1 : 2;
\t\t\t\tlocal cumPeak = (alphaMode == "auto" && closePeak < 178) ? 178 : closePeak;
\t\t\t\tlocal totInfo = self.UpdateOrSpawnCumulativeTotal(entIdx, targetEnt, targetKey, dmg, isHs, (targetDead || isSpecialKill), anchor, basis.right, basis.up, eyeDir, closeScaleIdx, awayDir, frontOff, now, cumTier, cumPeak, allowClosePunch, eyePull);
\t\t\t\tif (totInfo.hitCount >= 2)
\t\t\t\t{
\t\t\t\t\tlocal spArc = self.ChooseDmgArcParams(st, targetKey, true, now, true);
\t\t\t\t\tlocal spUnit = totInfo.unit;
\t\t\t\t\tlocal sparkRef = totInfo.origin - eyeDir * totInfo.frontOffset;
\t\t\t\t\tlocal sparkBase = sparkRef + basis.right * (totInfo.totalAdv * 0.56 + spArc.dx * spUnit) + basis.up * (spArc.dy * spUnit);
\t\t\t\t\tlocal sparkVel = (basis.right * (spArc.vx * spUnit) + basis.up * (spArc.vy * spUnit)) * spdMult;
\t\t\t\t\tlocal sparkCol = isHs ? self.CFG.col_red : self.CFG.col_white;
\t\t\t\t\tlocal baseSparkPeak = isHs ? 225.0 : 200.0;
\t\t\t\t\tlocal sparkPeak = (baseSparkPeak * closeAlpha + 0.5).tointeger();
\t\t\t\t\tif (sparkPeak < 85) sparkPeak = 85;
\t\t\t\t\tlocal sparkInit = (sparkPeak * 0.54 + 0.5).tointeger();
\t\t\t\t\tif (sparkInit < 48) sparkInit = 48;
\t\t\t\t\tself.SpawnParabolicNumber(entIdx, "dmg", "-" + dmg, sparkBase, basis.right, basis.up, closeScaleIdx, sparkCol, spArc.dur / spdMult, sparkVel, spArc.grav * spUnit * spdSq, spArc.align, false, targetKey, awayDir, 2, depthStep, sparkInit, sparkPeak, 0.16 / spdMult, 8, sparkTier, 9);
\t\t\t\t}
\t\t\t}
\t\t\telse
\t\t\t{
\t\t\t\t// Style A (1:1 HTML compact parabolic fountain, also used for Common Infected under Hybrid)
\t\t\t\tlocal dmgCol = isHs ? self.CFG.col_red : self.CFG.col_white;
\t\t\t\tlocal arc = self.ChooseDmgArcParams(st, targetKey, (anyKill && showKillSkulls), now, false);
\t\t\t\tlocal dmgPos = anchor + basis.right * (arc.dx * closeUnit) + basis.up * (arc.dy * closeUnit);
\t\t\t\tlocal dmgVel = (basis.right * (arc.vx * closeUnit) + basis.up * (arc.vy * closeUnit)) * spdMult;
\t\t\t\tlocal isPunch = (allowClosePunch && (isHs || isSpecialKill));
\t\t\t\tself.SpawnParabolicNumber(entIdx, "dmg", "-" + dmg, dmgPos, basis.right, basis.up, closeScaleIdx, dmgCol, arc.dur / spdMult, dmgVel, arc.grav * closeUnit * spdSq, arc.align, isPunch, targetKey, awayDir, 0, depthStep, closeInit, closePeak, 0.22 / spdMult, self.MAX_PER_TARGET_DMG, closeTier, 12);
\t\t\t}
\t\t}
\t}
\telse if ((targetDead || isSpecialKill) && targetKey > 0)
\t{
\t\tself.MarkCumulativeTargetDead(entIdx, targetKey, now);
\t}

\t// 2) Independent Per-Tier Kill Popups (zero cross-tier color or count pollution):
\t//    Common Infected -> Green, Special Infected -> Yellow, Tank/Witch Boss -> Pink
\t//    pMode: "all"/"kill" -> rolling "k+N", "skull" -> pure skull glyph "k" (zero digits), "dmg" -> suppressed (HUD still counts!)
\tlocal killBatches = [];
\tif (killsCi > 0)
\t{
\t\tst.comboCi = ((now - st.lastCiKillTime) <= self.CFG.combo_window) ? (st.comboCi + killsCi) : killsCi;
\t\tst.lastCiKillTime = now;
\t\tif (showKillSkulls && self.CFG.show_common_dmg)
\t\t{
\t\t\tkillBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboCi), col = self.CFG.col_green, punch = false });
\t\t}
\t\tstatsDirty = true;
\t}
\tif (killsSi > 0)
\t{
\t\tst.comboSi = ((now - st.lastSiKillTime) <= self.CFG.combo_window) ? (st.comboSi + killsSi) : killsSi;
\t\tst.lastSiKillTime = now;
\t\tif (showKillSkulls && self.CFG.show_si_dmg)
\t\t{
\t\t\tkillBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboSi), col = self.CFG.col_yellow, punch = allowClosePunch });
\t\t}
\t\tstatsDirty = true;
\t}
\tif (killsHi > 0)
\t{
\t\tst.comboHi = ((now - st.lastHiKillTime) <= self.CFG.combo_window) ? (st.comboHi + killsHi) : killsHi;
\t\tst.lastHiKillTime = now;
\t\tif (showKillSkulls && self.CFG.show_si_dmg)
\t\t{
\t\t\tkillBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboHi), col = self.CFG.col_pink, punch = allowClosePunch });
\t\t}
\t\tstatsDirty = true;
\t}
\tif (showKillSkulls && killBatches.len() > 0)
\t{
\t\tif (pMode != "skull") self.RetirePopupTag(entIdx, "combo");
\t\tlocal kAlign = (pMode == "all") ? -1 : 0;
\t\tfor (local kIdx = 0; kIdx < killBatches.len(); kIdx += 1)
\t\t{
\t\t\tlocal kb = killBatches[kIdx];
\t\t\tlocal killPos = (pMode == "all")
\t\t\t\t? (anchor + eyeDir * (depthStep * 3.0) - basis.right * (0.42 * closeUnit) + basis.up * ((0.82 + kIdx * 0.92) * closeUnit))
\t\t\t\t: (anchor + eyeDir * (depthStep * 3.0) + basis.up * ((0.72 + kIdx * 0.92) * closeUnit));
\t\t\tself.SpawnFloatingNumber(entIdx, "combo", kb.text, killPos, basis.right, basis.up, closeScaleIdx, kb.col, self.CFG.dur_kill / spdMult, 2.35 * closeUnit, kAlign, kb.punch, 0, null, 0, closeTier, closeInit, closePeak);
\t\t}
\t}

\t// 3) Circular Remaining HP Ring for SI / Tank / Witch below right lane (fade / instant-on-kill / off)
\tlocal hpMode = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
\tif (hpMode != "off" && showHp)
\t{
\t\tlocal hpStep = 0;
\t\tif (hpPctOverride >= 0.0)
\t\t{
\t\t\tif (hpPctOverride > 0.0)
\t\t\t{
\t\t\t\thpStep = (hpPctOverride * 20.0 + 0.5).tointeger();
\t\t\t\tif (hpStep < 1) hpStep = 1;
\t\t\t\tif (hpStep > 20) hpStep = 20;
\t\t\t}
\t\t}
\t\telse if (!targetDead && targetEnt != null && targetEnt.IsValid())
\t\t{
\t\t\tlocal hpVal = 0;
\t\t\tif (targetEnt.IsPlayer())
\t\t\t{
\t\t\t\tif (!targetEnt.IsIncapacitated()) hpVal = targetEnt.GetHealth();
\t\t\t}
\t\t\telse
\t\t\t{
\t\t\t\thpVal = targetEnt.GetHealth();
\t\t\t}
\t\t\tif (hpVal > 0)
\t\t\t{
\t\t\t\tlocal tIdx = targetEnt.GetEntityIndex();
\t\t\t\tlocal maxHp = 0;
\t\t\t\ttry { maxHp = targetEnt.GetMaxHealth(); } catch (e) {}
\t\t\t\tif (maxHp <= 0)
\t\t\t\t{
\t\t\t\t\ttry { maxHp = NetProps.GetPropInt(targetEnt, "m_iMaxHealth"); } catch (e2) {}
\t\t\t\t}
\t\t\t\tif ((tIdx in self._maxHpCache) && self._maxHpCache[tIdx] > maxHp)
\t\t\t\t{
\t\t\t\t\tmaxHp = self._maxHpCache[tIdx];
\t\t\t\t}
\t\t\t\tif (hpVal > maxHp) maxHp = hpVal;
\t\t\t\tif (maxHp > 0)
\t\t\t\t{
\t\t\t\t\tself._maxHpCache[tIdx] <- maxHp;
\t\t\t\t\tif (self._maxHpCache.len() > 128) self._maxHpCache = {};
\t\t\t\t\thpStep = ((hpVal.tofloat() / maxHp.tofloat()) * 20.0 + 0.5).tointeger();
\t\t\t\t}
\t\t\t\telse
\t\t\t\t{
\t\t\t\t\thpStep = 20;
\t\t\t\t}
\t\t\t\tif (hpStep < 1) hpStep = 1;
\t\t\t\tif (hpStep > 20) hpStep = 20;
\t\t\t}
\t\t}

\t\tif (hpStep <= 0 && hpMode == "instant")
\t\t{
\t\t\tself.RetirePopupTag(entIdx, "hp");
\t\t}
\t\telse
\t\t{
\t\t\tlocal hpCol = self.CFG.col_zero;
\t\t\tif (hpStep > 7) hpCol = self.CFG.col_hp;
\t\t\telse if (hpStep > 0) hpCol = self.CFG.col_hp_low;
\t\t\tlocal hpDur = ((hpStep <= 0) ? 0.85 : self.CFG.dur_hp) / spdMult;
\t\t\tlocal hpPos = anchor + basis.right * (0.62 * closeUnit) - basis.up * (0.78 * closeUnit);
\t\t\tlocal hpPeak = (alphaMode == "auto" && closePeak < 170) ? 170 : closePeak;
\t\t\tself.SpawnHpRing(entIdx, hpStep, hpPos, basis.right, basis.up, closeScaleIdx, hpCol, hpDur, 0.70 * closeUnit, hpPeak);
\t\t}
\t}

\tif (statsDirty)
\t{
\t\tself.UpdateScriptedHud(false);
\t}
};

::AAA_DmgHud.FlushPlayer <- function(entIdx, seq = -1)
{
\tlocal self = ::AAA_DmgHud;
\tif (!(entIdx in self._pStats)) return;
\tlocal st = self._pStats[entIdx];
\tif (seq >= 0 && ("flushSeq" in st) && seq != st.flushSeq) return;
\tst.flushScheduled = false;
\tst.pendingTime = -1.0;

\tlocal player = st.player;
\tif (!self.IsHumanSurvivor(player)) return;

\tlocal dmg = st.pendingDmg;
\tlocal isHs = st.pendingHs;
\tlocal isSpecialHit = st.pendingSpecial;
\tlocal killsCi = st.pendingCiKills;
\tlocal killsSi = st.pendingSiKills;
\tlocal killsHi = st.pendingHiKills;
\tlocal targetEnt = st.pendingTarget;
\tlocal targetKey = st.pendingTargetKey;
\tlocal targetDead = st.pendingTargetDead;
\tlocal targetPos = st.pendingTargetPos;
\tlocal showHp = st.pendingShowHp;
\tlocal hpPctOverride = st.pendingHpPct;

\tst.pendingDmg = 0;
\tst.pendingHs = false;
\tst.pendingSpecial = false;
\tst.pendingCiKills = 0;
\tst.pendingSiKills = 0;
\tst.pendingHiKills = 0;
\tst.pendingTarget = null;
\tst.pendingTargetKey = 0;
\tst.pendingTargetDead = false;
\tst.pendingTargetPos = null;
\tst.pendingShowHp = false;
\tst.pendingHpPct = -1.0;

\tif (targetKey <= 0 && targetEnt != null && targetEnt.IsValid())
\t{
\t\ttargetKey = targetEnt.GetEntityIndex();
\t}

\tself.EmitPopupBundle(entIdx, player, st, dmg, isHs, isSpecialHit, killsCi, killsSi, killsHi, targetEnt, targetKey, targetDead, targetPos, showHp, hpPctOverride);
};

::AAA_DmgHud.QueueFireDot <- function(attacker, victimEnt, vIdx, amt)
{
\tlocal self = ::AAA_DmgHud;
\tlocal aIdx = attacker.GetEntityIndex();
\tlocal bKey = aIdx * 4096 + vIdx;
\tif (self._fireBuckets.len() > 64) self._fireBuckets = {};
\tif (self._fireLastFlush.len() > 128) self._fireLastFlush = {};

\tlocal now = Time();
\tif (!(bKey in self._fireBuckets))
\t{
\t\tself._fireBuckets[bKey] <- {
\t\t\taIdx = aIdx,
\t\t\tvIdx = vIdx,
\t\t\tattacker = attacker,
\t\t\tvictim = victimEnt,
\t\t\tdmg = 0,
\t\t\tscheduled = false,
\t\t};
\t}
\tlocal b = self._fireBuckets[bKey];
\tb.attacker = attacker;
\tb.victim = victimEnt;
\tb.dmg += amt;

\tif (!b.scheduled)
\t{
\t\tlocal lastF = (vIdx in self._fireLastFlush) ? self._fireLastFlush[vIdx] : -99.0;
\t\tlocal wait = self.FIRE_DOT_BATCH;
\t\tif ((now - lastF) < self.FIRE_DOT_WINDOW)
\t\t{
\t\t\tlocal rem = (lastF + self.FIRE_DOT_WINDOW) - now;
\t\t\tif (rem > wait) wait = rem;
\t\t}
\t\tb.scheduled = true;
\t\tself.ScheduleCode("::AAA_DmgHud.FlushFireBucket(" + aIdx + "," + vIdx + ")", wait);
\t}
};

::AAA_DmgHud.FlushFireBucket <- function(aIdx, vIdx)
{
\tlocal self = ::AAA_DmgHud;
\tlocal bKey = aIdx * 4096 + vIdx;
\tif (!(bKey in self._fireBuckets)) return;
\tlocal b = self._fireBuckets[bKey];
\tdelete self._fireBuckets[bKey];

\tif (!self.CFG.enabled || b.dmg <= 0) return;
\tif (!self.IsHumanSurvivor(b.attacker)) return;
\tlocal v = b.victim;
\tif (v == null || !v.IsValid()) return;
\tif (v.IsPlayer() && (v.GetHealth() <= 0 || v.IsIncapacitated())) return;

\tself._fireLastFlush[vIdx] <- Time();
\tlocal st = self.GetPlayerState(b.attacker);
\tself.EmitPopupBundle(aIdx, b.attacker, st, b.dmg, false, true, 0, 0, 0, v, vIdx, false, null, true, -1.0);
};

::AAA_DmgHud.PreparePendingTick <- function(player, st, now, targetKey = 0, allowSameTargetMerge = true)
{
\tlocal self = ::AAA_DmgHud;
\t// Never coalesce hits from different server ticks, and never merge consecutive single-bullet
\t// hits on the same target (e.g. rapid SMG/rifle bursts landing 2 usercmds in one 30-Tick frame);
\t// shotgun buckshot (0x20000000), melee cleaves (0x200000), blasts (0x40), and hurt+death still batch.
\tlocal diffTick = (st.flushScheduled && ("pendingTime" in st) && st.pendingTime >= 0.0 && (now - st.pendingTime) > 0.001);
\tlocal sameTgtSingle = (!allowSameTargetMerge && st.pendingDmg > 0 && targetKey > 0 && st.pendingTargetKey == targetKey);
\tif (diffTick || sameTgtSingle)
\t{
\t\tself.FlushPlayer(player.GetEntityIndex(), -1);
\t}
\tif (!("pendingTime" in st) || st.pendingTime < 0.0) st.pendingTime <- now;
};

::AAA_DmgHud.ScheduleFlush <- function(player, st)
{
\tlocal self = ::AAA_DmgHud;
\tif (!st.flushScheduled)
\t{
\t\tst.flushScheduled = true;
\t\tif (!("flushSeq" in st)) st.flushSeq <- 0;
\t\tst.flushSeq += 1;
\t\tlocal eid = player.GetEntityIndex();
\t\tself.ScheduleCode("::AAA_DmgHud.FlushPlayer(" + eid + "," + st.flushSeq + ")", 0.0);
\t}
};

::AAA_DmgHud.GetMenuLang <- function()
{
\treturn (::AAA_DmgHud.CFG.menu_lang == "en") ? "en" : "cn";
};

::AAA_DmgHud.PrintStatsSummary <- function(targetPlayer, titleTag, titleTagEn = null)
{
\tlocal self = ::AAA_DmgHud;
\tlocal isEn = (self.GetMenuLang() == "en");
\tlocal tag = (isEn && titleTagEn != null) ? titleTagEn : titleTag;
\tlocal rows = [];
\tforeach (eid, st in self._pStats)
\t{
\t\trows.append(st);
\t}
\trows.sort(function(a, b) {
\t\tif (a.kills != b.kills) return (a.kills > b.kills) ? -1 : 1;
\t\treturn (a.totalDmg > b.totalDmg) ? -1 : 1;
\t});

\tif (rows.len() == 0)
\t{
\t\tif (targetPlayer != null && targetPlayer.IsValid())
\t\t\tClientPrint(targetPlayer, 5, tag + (isEn ? " No kills or damage recorded yet" : " 暂无击杀或伤害记录"));
\t\treturn;
\t}

\tforeach (idx, st in rows)
\t{
\t\tlocal hiVal = ("hiKills" in st) ? st.hiKills : 0;
\t\tlocal line = isEn
\t\t\t? format("%s #%d %s: Kills %d (Common %d / SI %d / Boss %d / HS %d) | DMG %d",
\t\t\t\ttag, idx + 1, st.name, st.kills, st.ciKills, st.siKills, hiVal, st.hs, st.totalDmg)
\t\t\t: format("%s #%d %s: 击杀 %d (普感 %d / 特感 %d / Boss %d / 爆头 %d) | 伤害 %d",
\t\t\t\ttag, idx + 1, st.name, st.kills, st.ciKills, st.siKills, hiVal, st.hs, st.totalDmg);
\t\tif (targetPlayer != null && targetPlayer.IsValid())
\t\t\tClientPrint(targetPlayer, 5, line);
\t\telse
\t\t\tClientPrint(null, 5, line);
\t}
};

::AAA_DmgHud.OnGameEvent_round_start <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself.InitCampaignFromSave();
\tself._thinkEnt = null;
\tself._lastThinkTime = 0.0;
\tself._pool = [];
\tself._activePopups = [];
\tself._pStats = {};
\tself._maxHpCache = {};
\tself._killedBosses = {};
\tself._killedBossHs = {};
\tself._bossLastAttacker = {};
\tself._propOwners = {};
\tself._killedMeta = {};
\tself._creditedKills = {};
\tself._recentBlastSources = [];
\tself._recentFireSources = [];
\tself._lastAnonBossTime = -99.0;
\tself._hudLastText = "";
\tself._hudLastKey = "";
\tself._pointCmd = null;
\tself._cmdLastCi = -1;
\tself._cmdLastSi = -1;
\tself._cmdLastHi = -1;
\tself._hudPrimed = false;
\tself._hudPrimeTime = -99.0;
\tself._precachedStyles = {};
\tself._spriteClassPrecached = false;
\tself._poolBuildScheduled = false;
\tself._fireBuckets = {};
\tself._fireLastFlush = {};
\tself._hasWitchCached = false;
\tself._witchScanTime = -99.0;
\tself._guardScheduled = false;
\tself._inFinaleEscape = false;
\tself._hudSuppressed = false;
\tself._roundStartTime = Time();
\tself._uiSfxPrecached = false;
\tself._uiSfxPrecachedVols = {};
\tself._ownHudFields = {};
\tself._ownActiveSlots = {};
\tself._hudBlanked = false;
\t// Preserve external HUD fields/placements if another mod's round_start fired earlier in this same tick!
\tlocal keepRecentExt = ((Time() - self._lastExtHudTime) >= 0.0 && (Time() - self._lastExtHudTime) < 1.0);
\tif (!keepRecentExt)
\t{
\t\tself._extHudFields = {};
\t\tself._extHudPlace = {};
\t\tself._extHasKillConflict = false;
\t\tself._autoYieldHud = false;
\t\tself._autoYieldNotified = false;
\t}
\tself._userForcedHud = (self.CFG.hud_enabled && self.CFG.hud_force) ? true : false;
\tif (self._userForcedHud) self._autoYieldHud = false;
\tself._hudConflictNotified = false;
\tself._hudConflictSlot = -1;
\tself._hudConflictName = "";
\tself._lastPlaceCi = "";
\tself._lastPlaceSi = "";
\tself._lastPlaceHi = "";
\tself._lastPlaceHm = false;
\tself._menuPollUntil = {};
\tself._lastMenuPoll = -99.0;
\tself._lastUccByPlayer = {};
\tself._convarAckWait = {};
\tself._convarSeenInit = {};
\tself.EnsureHudProxyHook();
\tself.InstallUserCmdHook();
\tself.PrecacheUiSfx();
\tself.EnsureHitmarkerLoaded();
\tself.ApplyHitmarkerPrefs();
\tself.HydrateConnectedPlayers();
\t// Blank GPU skull/digit frames immediately at round_start (prevents 1-frame stretched flash
\t// across chapter transitions before external HUD auto-yield settles at 0.25s).
\tself.SyncHudHidden(true);
\t// Defer initial UpdateScriptedHud by 0.25s so every other mod's round_start HUDPlace/HUDSetLayout
\t// runs cleanly first (prevents painting Elem01..14 before external HUD auto-yield is detected on no-intro maps).
\tself.EnsureHudGuard();
\tself.ScheduleCode("::AAA_DmgHud.EnsureHitmarkerLoaded(); ::AAA_DmgHud.EnsureThinker(); ::AAA_DmgHud.HydrateConnectedPlayers(); ::AAA_DmgHud.UpdateScriptedHud(true);", 0.25);
\tself.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook();", 0.50);
\tself.ScheduleCode("::AAA_DmgHud.EnsureWarmPool(36, 4);", 0.85);
\tself.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook(); ::AAA_DmgHud.UpdateScriptedHud(true);", 1.60);
};

::AAA_DmgHud.OnGameEvent_round_start_post_nav <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself.InitCampaignFromSave();
\tself.HydrateConnectedPlayers();
\tself.EnsureThinker();
\tif ((Time() - self._roundStartTime) >= 0.22) self.UpdateScriptedHud(true);
};

::AAA_DmgHud.OnGameEvent_round_freeze_end <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif ((Time() - self._roundStartTime) >= 0.22) self.UpdateScriptedHud(true);
};

::AAA_DmgHud.OnGameEvent_player_spawn <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params)) return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tif (!self.IsHumanSurvivor(p)) return;
\tself.InitCampaignFromSave();
\tself.GetPlayerState(p);
\tself.EnsureAutoLanguage(p);
\tself.EnsureThinker();
\tif ((Time() - self._roundStartTime) >= 0.22)
\t{
\t\tif (self.CFG.hud_enabled && !self._autoYieldHud && !self._hudSuppressed)
\t\t{
\t\t\tlocal stHud = self.GetHudPrimaryState();
\t\t\tlocal hudCi = (stHud != null) ? stHud.ciKills : 0;
\t\t\tlocal hudSi = (stHud != null) ? stHud.siKills : 0;
\t\t\tlocal hudHi = (stHud != null && ("hiKills" in stHud)) ? stHud.hiKills : 0;
\t\t\tself.SyncHudConVars(hudCi, hudSi, hudHi, true);
\t\t}
\t\telse
\t\t{
\t\t\tself.SyncHudHidden();
\t\t}
\t\tself.UpdateScriptedHud(true);
\t}
\tif (self._pool.len() < 18)
\t{
\t\tself.ScheduleCode("::AAA_DmgHud.EnsureWarmPool(36, 4); ::AAA_DmgHud.UpdateScriptedHud(true);", 0.65);
\t}
\tif (self._autoYieldHud && !self._autoYieldNotified)
\t{
\t\tself.ScheduleCode("if (::AAA_DmgHud._autoYieldHud && !::AAA_DmgHud._autoYieldNotified) ::AAA_DmgHud.ReportHudAutoYield(::AAA_DmgHud._hudConflictSlot, ::AAA_DmgHud._hudConflictName);", 1.0);
\t}
};

::AAA_DmgHud.IsFireDotDamage <- function(dmgType, weapon = "")
{
\t// Note: In L4D2 server.dll, bit 21 (0x200000) is DMG_MELEE (NOT HL2 DMG_SLOWBURN).
\t// Real CEntityFlame/CInferno fire DOT always carries DMG_BURN (0x08; e.g. 0x10000008).
\tif ((dmgType & 0x20000002) != 0) return false;
\tif ((dmgType & 0x08) != 0) return true;
\tlocal w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
\treturn (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov");
};

::AAA_DmgHud.CanHeadshotDamage <- function(dmgType, weapon = "", amt = 1)
{
\tlocal self = ::AAA_DmgHud;
\tif (amt <= 0) return false;
\tif (self.IsFireDotDamage(dmgType, weapon)) return false;
\tlocal isBullet = ((dmgType & 0x20000002) != 0);
\t// Block non-bullet fake headshots from DMG_DIRECT (0x10000000), DMG_BLAST (0x40), DMG_BURN (0x08);
\t// allow DMG_MELEE (0x200000) headshots cleanly.
\tif (!isBullet && (dmgType & 0x10000048) != 0) return false;
\tlocal w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
\tif (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov" || w == "pipe_bomb" || w == "propanecanister" || w == "oxygentank" || w == "gascan" || w == "grenade_launcher_projectile") return false;
\treturn true;
};

::AAA_DmgHud.IsAnySurvivor <- function(ent)
{
\treturn (ent != null && ent.IsValid() && ent.IsPlayer() && ent.IsSurvivor());
};

::AAA_DmgHud.ClassifyExplosiveProp <- function(ent)
{
\tif (ent == null || !ent.IsValid()) return "";
\tlocal cls = "";
\ttry { cls = ent.GetClassname().tolower(); } catch (e1) {}
\tlocal mdl = "";
\ttry { mdl = NetProps.GetPropString(ent, "m_ModelName").tolower(); } catch (e2) {}
\tif (cls == "prop_fuel_barrel" || cls == "weapon_gascan" || cls == "weapon_fireworkcrate"
\t\t|| mdl.find("gascan") != null || mdl.find("gas_can") != null || mdl.find("firework") != null || mdl.find("fuel_barrel") != null)
\t{
\t\treturn "fire_blast";
\t}
\tif (cls == "weapon_propanetank" || cls == "weapon_oxygentank"
\t\t|| mdl.find("propane") != null || mdl.find("oxygen") != null || mdl.find("explosive") != null)
\t{
\t\treturn "blast";
\t}
\treturn "";
};

::AAA_DmgHud.PushIndirectSource <- function(list, player, isBot, pos, maxAge)
{
\tif (player == null && !isBot) return;
\tif (list.len() >= 8) list.remove(0);
\tlist.append({ player = player, isBot = isBot, pos = pos, t = Time(), maxAge = maxAge });
};

::AAA_DmgHud.MatchIndirectSource <- function(list, victimPos, maxDist)
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tlocal bestRec = null;
\tlocal bestDist = 999999.0;
\tfor (local i = list.len() - 1; i >= 0; i -= 1)
\t{
\t\tlocal rec = list[i];
\t\tif ((now - rec.t) > rec.maxAge)
\t\t{
\t\t\tlist.remove(i);
\t\t\tcontinue;
\t\t}
\t\tif (maxDist > 0.0 && victimPos != null && rec.pos != null)
\t\t{
\t\t\tlocal d = (victimPos - rec.pos).Length();
\t\t\tif (d <= maxDist && d < bestDist)
\t\t\t{
\t\t\t\tbestDist = d;
\t\t\t\tbestRec = rec;
\t\t\t}
\t\t}
\t\telse if (bestRec == null)
\t\t{
\t\t\tbestRec = rec;
\t\t}
\t}
\tif (bestRec == null) return null;
\tif (bestRec.isBot) return "BOT";
\tif (self.IsHumanSurvivor(bestRec.player)) return bestRec.player;
\treturn null;
};

::AAA_DmgHud.ResolveEntityOwner <- function(entIdx, depth = 0)
{
\tlocal self = ::AAA_DmgHud;
\tif (entIdx == null || entIdx <= 0 || depth > 2) return null;
\tlocal now = Time();
\tif (entIdx in self._propOwners)
\t{
\t\tlocal prec = self._propOwners[entIdx];
\t\tif ((now - prec.t) <= 65.0)
\t\t{
\t\t\tif (prec.isBot) return "BOT";
\t\t\tif (self.IsHumanSurvivor(prec.player)) return prec.player;
\t\t}
\t}
\tlocal ent = EntIndexToHScript(entIdx);
\tif (ent == null || !ent.IsValid()) return null;
\tif (ent.IsPlayer())
\t{
\t\tif (self.IsHumanSurvivor(ent)) return ent;
\t\tif (ent.IsSurvivor()) return "BOT";
\t\treturn null;
\t}
\tlocal props = ["m_hThrower", "m_hAttacker", "m_hBreaker", "m_hPhysicsAttacker", "m_hOwnerEntity", "m_hPlayerOwner", "m_hOwner", "m_hLastAttacker", "m_hActivator", "m_hKiller"];
\tforeach (pName in props)
\t{
\t\tlocal cand = null;
\t\ttry { cand = NetProps.GetPropEntity(ent, pName); } catch (e1) {}
\t\tif (cand == null || !cand.IsValid() || cand == ent) continue;
\t\tif (self.IsHumanSurvivor(cand)) return cand;
\t\tif (self.IsAnySurvivor(cand)) return "BOT";
\t\tlocal sub = self.ResolveEntityOwner(cand.GetEntityIndex(), depth + 1);
\t\tif (sub != null) return sub;
\t}
\tlocal own = null;
\ttry { own = ent.GetOwnerEntity(); } catch (e2) {}
\tif (own != null && own.IsValid() && own != ent)
\t{
\t\tif (self.IsHumanSurvivor(own)) return own;
\t\tif (self.IsAnySurvivor(own)) return "BOT";
\t\tlocal sub2 = self.ResolveEntityOwner(own.GetEntityIndex(), depth + 1);
\t\tif (sub2 != null) return sub2;
\t}
\treturn null;
};

::AAA_DmgHud.RememberTargetAttacker <- function(entIdx, attacker, isFire = false)
{
\tlocal self = ::AAA_DmgHud;
\tif (entIdx <= 0 || !self.IsAnySurvivor(attacker)) return;
\tif (self._bossLastAttacker.len() > 128) self._bossLastAttacker = {};
\tself._bossLastAttacker[entIdx] <- { attacker = attacker, isBot = !self.IsHumanSurvivor(attacker), t = Time(), fire = isFire };
};

::AAA_DmgHud.RegisterPropOwner <- function(entIdx, ent, kind, rawPlayer)
{
\tlocal self = ::AAA_DmgHud;
\tif (entIdx <= 0 || kind == "") return;
\tlocal pos = (ent != null && ent.IsValid()) ? ent.GetOrigin() : null;
\tlocal owner = null;
\tlocal isBot = false;
\tif (self.IsHumanSurvivor(rawPlayer))
\t{
\t\towner = rawPlayer;
\t}
\telse if (self.IsAnySurvivor(rawPlayer))
\t{
\t\towner = rawPlayer;
\t\tisBot = true;
\t}
\telse
\t{
\t\tlocal res = self.ResolveEntityOwner(entIdx, 0);
\t\tif (res == "BOT") { isBot = true; }
\t\telse if (self.IsHumanSurvivor(res)) { owner = res; }
\t\telse
\t\t{
\t\t\t// Chain-reaction explosive prop triggered by nearby blast or fire
\t\t\tlocal chain = self.MatchIndirectSource(self._recentBlastSources, pos, 540.0);
\t\t\tif (chain == null) chain = self.MatchIndirectSource(self._recentFireSources, pos, 540.0);
\t\t\tif (chain == "BOT") { isBot = true; }
\t\t\telse if (self.IsHumanSurvivor(chain)) { owner = chain; }
\t\t}
\t}
\tif (owner == null && !isBot) return;
\tif (self._propOwners.len() > 64) self._propOwners = {};
\tself._propOwners[entIdx] <- { player = owner, isBot = isBot, pos = pos, t = Time(), kind = kind };
\tself.PushIndirectSource(self._recentBlastSources, owner, isBot, pos, 8.0);
\tif (kind == "fire_blast")
\t{
\t\tself.PushIndirectSource(self._recentFireSources, owner, isBot, pos, 65.0);
\t}
};

::AAA_DmgHud.ResolveIndirectKillAttacker <- function(rawAttacker, victimEnt, victimIdx, rawAtkEntIdx = 0, dmgType = 0, weapon = "", isBlast = false, isFire = false, isBoss = false)
{
\tlocal self = ::AAA_DmgHud;
\tif (self.IsHumanSurvivor(rawAttacker)) return rawAttacker;
\t// Never steal a real killing blow landed by a Survivor Bot
\tif (self.IsAnySurvivor(rawAttacker)) return null;

\tif (rawAtkEntIdx > 0)
\t{
\t\tlocal r0 = self.ResolveEntityOwner(rawAtkEntIdx, 0);
\t\tif (r0 == "BOT") return null;
\t\tif (self.IsHumanSurvivor(r0)) return r0;
\t}

\tlocal now = Time();
\tif (victimIdx > 0 && (victimIdx in self._killedMeta))
\t{
\t\tlocal km = self._killedMeta[victimIdx];
\t\tif ((now - km.t) <= 0.25)
\t\t{
\t\t\tdmgType = dmgType | km.bits;
\t\t\tif ((km.bits & 0x40) != 0) isBlast = true;
\t\t\tif (self.IsFireDotDamage(km.bits, weapon)) isFire = true;
\t\t\tlocal r1 = self.ResolveEntityOwner(km.atk, 0);
\t\t\tif (r1 == "BOT") return null;
\t\t\tif (self.IsHumanSurvivor(r1)) return r1;
\t\t\tlocal r2 = self.ResolveEntityOwner(km.inf, 0);
\t\t\tif (r2 == "BOT") return null;
\t\t\tif (self.IsHumanSurvivor(r2)) return r2;
\t\t}
\t}

\tif (victimIdx > 0 && (victimIdx in self._bossLastAttacker))
\t{
\t\tlocal rec = self._bossLastAttacker[victimIdx];
\t\tlocal maxAge = (isBoss || rec.fire) ? 65.0 : 12.0;
\t\tif ((now - rec.t) <= maxAge)
\t\t{
\t\t\tif (rec.isBot) return null;
\t\t\tif (self.IsHumanSurvivor(rec.attacker)) return rec.attacker;
\t\t}
\t}

\t// Inspect attached entityflame owner/attacker NetProps
\tlocal flame = null;
\tif (victimEnt != null && victimEnt.IsValid())
\t{
\t\ttry { flame = NetProps.GetPropEntity(victimEnt, "m_hEffectEntity"); } catch (e1) {}
\t\tif (flame != null && flame.IsValid())
\t\t{
\t\t\tisFire = true;
\t\t\tlocal rf = self.ResolveEntityOwner(flame.GetEntityIndex(), 0);
\t\t\tif (rf == "BOT") return null;
\t\t\tif (self.IsHumanSurvivor(rf)) return rf;
\t\t}
\t\tif (!isFire)
\t\t{
\t\t\ttry { if ((NetProps.GetPropInt(victimEnt, "m_fFlags") & 0x08000000) != 0) isFire = true; } catch (e2) {}
\t\t}
\t}

\tlocal vPos = (victimEnt != null && victimEnt.IsValid()) ? victimEnt.GetOrigin() : null;
\tif (isBlast || ((dmgType & 0x40) != 0))
\t{
\t\tlocal rb = self.MatchIndirectSource(self._recentBlastSources, vPos, 680.0);
\t\tif (rb == "BOT") return null;
\t\tif (self.IsHumanSurvivor(rb)) return rb;
\t}
\tif (isFire || self.IsFireDotDamage(dmgType, weapon))
\t{
\t\tlocal rf2 = self.MatchIndirectSource(self._recentFireSources, vPos, isBoss ? 0.0 : 900.0);
\t\tif (rf2 == "BOT") return null;
\t\tif (self.IsHumanSurvivor(rf2)) return rf2;
\t}
\treturn null;
};

::AAA_DmgHud.OnGameEvent_break_prop <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal entIdx = ("entindex" in params) ? params.entindex : -1;
\tif (entIdx <= 0) return;
\tlocal ent = EntIndexToHScript(entIdx);
\tlocal kind = self.ClassifyExplosiveProp(ent);
\tif (kind == "") return;
\tlocal p = ("userid" in params && params.userid != null && params.userid > 0) ? GetPlayerFromUserID(params.userid) : null;
\tself.RegisterPropOwner(entIdx, ent, kind, p);
};

::AAA_DmgHud.OnGameEvent_break_breakable <- function(params)
{
\t::AAA_DmgHud.OnGameEvent_break_prop(params);
};

::AAA_DmgHud.OnGameEvent_weapon_fire <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("weapon" in params) || !("userid" in params)) return;
\tlocal w = params.weapon;
\tif (w != "pipe_bomb" && w != "molotov" && w != "grenade_launcher") return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tif (!self.IsAnySurvivor(p)) return;
\tlocal isBot = !self.IsHumanSurvivor(p);
\tlocal pos = p.GetOrigin();
\tif (w == "molotov")
\t{
\t\tself.PushIndirectSource(self._recentFireSources, p, isBot, pos, 65.0);
\t}
\telse if (w == "pipe_bomb")
\t{
\t\tself.PushIndirectSource(self._recentBlastSources, p, isBot, null, 12.0);
\t}
\telse if (w == "grenade_launcher")
\t{
\t\tself.PushIndirectSource(self._recentBlastSources, p, isBot, null, 6.0);
\t}
};

::AAA_DmgHud.OnGameEvent_molotov_thrown <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params)) return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tif (!self.IsAnySurvivor(p)) return;
\tself.PushIndirectSource(self._recentFireSources, p, !self.IsHumanSurvivor(p), p.GetOrigin(), 65.0);
};

::AAA_DmgHud.OnGameEvent_hegrenade_detonate <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal detPos = ("x" in params && "y" in params && "z" in params) ? Vector(params.x, params.y, params.z) : null;
\tlocal p = ("userid" in params && params.userid != null && params.userid > 0) ? GetPlayerFromUserID(params.userid) : null;
\tlocal owner = null;
\tlocal isBot = false;
\tif (self.IsHumanSurvivor(p))
\t{
\t\towner = p;
\t}
\telse if (self.IsAnySurvivor(p))
\t{
\t\towner = p;
\t\tisBot = true;
\t}
\telse if (detPos != null)
\t{
\t\tlocal chain = self.MatchIndirectSource(self._recentBlastSources, detPos, 540.0);
\t\tif (chain == null) chain = self.MatchIndirectSource(self._recentFireSources, detPos, 540.0);
\t\tif (chain == "BOT") { isBot = true; }
\t\telse if (self.IsHumanSurvivor(chain)) { owner = chain; }
\t}
\tif (owner == null && !isBot) return;
\tself.PushIndirectSource(self._recentBlastSources, owner, isBot, detPos, 6.0);
\tif (detPos != null)
\t{
\t\tlocal isFireDet = (Entities.FindByClassnameWithin(null, "prop_fuel_barrel", detPos, 96.0) != null)
\t\t\t|| (Entities.FindByClassnameWithin(null, "molotov_projectile", detPos, 96.0) != null)
\t\t\t|| (Entities.FindByClassnameWithin(null, "inferno", detPos, 160.0) != null);
\t\tif (isFireDet)
\t\t{
\t\t\tself.PushIndirectSource(self._recentFireSources, owner, isBot, detPos, 65.0);
\t\t}
\t}
};

::AAA_DmgHud.OnGameEvent_witch_harasser_set <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params) || !("witchid" in params)) return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tlocal wIdx = params.witchid;
\tif (wIdx > 0 && self.IsAnySurvivor(p))
\t{
\t\tself._hasWitchCached = true;
\t\tself._witchScanTime = Time();
\t\tself.RememberTargetAttacker(wIdx, p, false);
\t}
};

::AAA_DmgHud.MarkKillCredited <- function(eid)
{
\tlocal self = ::AAA_DmgHud;
\tif (eid <= 0) return;
\tif (self._creditedKills.len() > 128) self._creditedKills = {};
\tself._creditedKills[eid] <- Time();
};

::AAA_DmgHud.IsKillCredited <- function(eid, now)
{
\tlocal self = ::AAA_DmgHud;
\treturn (eid > 0 && (eid in self._creditedKills) && (now - self._creditedKills[eid]) < 5.0);
};

::AAA_DmgHud.OnGameEvent_entity_killed <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal kIdx = ("entindex_killed" in params) ? params.entindex_killed : -1;
\tif (kIdx <= 0) return;
\tlocal atkIdx = ("entindex_attacker" in params) ? params.entindex_attacker : 0;
\tlocal infIdx = ("entindex_inflictor" in params) ? params.entindex_inflictor : 0;
\tlocal bits = ("damagebits" in params) ? params.damagebits : 0;
\tlocal killedEnt = EntIndexToHScript(kIdx);
\tif (killedEnt == null || !killedEnt.IsValid()) return;

\t// 1) Explosive/fire prop destroyed (handles direct shots & chain-reaction explosions)
\tlocal propKind = self.ClassifyExplosiveProp(killedEnt);
\tif (propKind != "")
\t{
\t\tlocal pOwner = (atkIdx > 0) ? EntIndexToHScript(atkIdx) : null;
\t\tself.RegisterPropOwner(kIdx, killedEnt, propKind, pOwner);
\t\treturn;
\t}

\tlocal cls = "";
\ttry { cls = killedEnt.GetClassname(); } catch (e1) {}
\tlocal isPlayerVictim = killedEnt.IsPlayer();
\tif (isPlayerVictim && killedEnt.IsSurvivor()) return;
\tif (!isPlayerVictim && cls != "infected" && cls != "witch") return;

\tlocal now = Time();
\tif (self._killedMeta.len() > 128) self._killedMeta = {};
\tself._killedMeta[kIdx] <- { atk = atkIdx, inf = infIdx, bits = bits, t = now };

\t// 2) Fallback credit ONLY for non-player killers (props / explosions / flames) when
\t//    entity_killed fires AFTER infected_death / player_death / witch_killed missed it
\tlocal atkEnt = (atkIdx > 0) ? EntIndexToHScript(atkIdx) : null;
\tif (atkEnt != null && atkEnt.IsValid() && atkEnt.IsPlayer()) return;
\tif (self.IsKillCredited(kIdx, now)) return;
\tif ((kIdx in self._killedBosses) && (now - self._killedBosses[kIdx]) < 5.0) return;

\tlocal isWitch = (cls == "witch");
\tlocal isTank = (isPlayerVictim && killedEnt.GetZombieType() == 8);
\tlocal isBoss = (isWitch || isTank);
\tlocal isBlast = ((bits & 0x40) != 0);
\tlocal isFire = self.IsFireDotDamage(bits, "");
\tlocal attacker = self.ResolveIndirectKillAttacker(null, killedEnt, kIdx, atkIdx, bits, "", isBlast, isFire, isBoss);
\tif (!self.IsHumanSurvivor(attacker)) return;

\tif (isBoss)
\t{
\t\tself.RecordBossKill(attacker, killedEnt, kIdx, false, isWitch, true);
\t\treturn;
\t}
\tself.MarkKillCredited(kIdx);
\tlocal st = self.GetPlayerState(attacker);
\tself.PreparePendingTick(attacker, st, now);
\tif (kIdx in self._bossLastAttacker) delete self._bossLastAttacker[kIdx];
\tif (self.CFG.enabled)
\t{
\t\tlocal pos = self.GetEntityWorldAnchor(killedEnt);
\t\tif (pos != null && st.pendingTargetPos == null) st.pendingTargetPos = pos;
\t\tif (st.pendingTargetKey == 0) st.pendingTargetKey = kIdx;
\t}
\tif (isPlayerVictim)
\t{
\t\tst.kills += 1;
\t\tst.siKills += 1;
\t\tst.pendingSiKills += 1;
\t\tst.pendingSpecial = true;
\t\tst.pendingShowHp = true;
\t\tst.pendingTargetDead = true;
\t\tself.ScheduleFlush(attacker, st);
\t\tlocal rt = getroottable();
\t\tif ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
\t\t{
\t\t\ttry { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.SI_KILL, false, true); } catch (eHmK) {}
\t\t}
\t}
\telse
\t{
\t\tst.kills += 1;
\t\tst.ciKills += 1;
\t\tst.pendingCiKills += 1;
\t\tself.ScheduleFlush(attacker, st);
\t}
};

::AAA_DmgHud.OnGameEvent_infected_hurt <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal dmgType = ("type" in params) ? params.type : 0;
\tlocal weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
\tlocal isFireDot = self.IsFireDotDamage(dmgType, weapon);
\tlocal entIdx = ("entityid" in params) ? params.entityid : -1;
\tlocal rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
\tlocal attacker = rawAtk;
\tlocal ent = null;
\tlocal isWitch = false;
\tif (self.IsAnySurvivor(rawAtk))
\t{
\t\tif (!isFireDot || self.HasLiveWitch())
\t\t{
\t\t\tent = (entIdx > 0) ? EntIndexToHScript(entIdx) : null;
\t\t\tisWitch = (ent != null && ent.IsValid() && ent.GetClassname() == "witch");
\t\t\tif (isWitch)
\t\t\t{
\t\t\t\tself._hasWitchCached = true;
\t\t\t\tself._witchScanTime = Time();
\t\t\t}
\t\t}
\t\tif ((isWitch || isFireDot) && entIdx > 0)
\t\t{
\t\t\tself.RememberTargetAttacker(entIdx, rawAtk, isFireDot);
\t\t}
\t\tif (!self.IsHumanSurvivor(rawAtk)) return;
\t}
\telse
\t{
\t\tlocal isBlast = ((dmgType & 0x40) != 0);
\t\tif (!isBlast && !(isFireDot && self.HasLiveWitch())) return;
\t\tent = (entIdx > 0) ? EntIndexToHScript(entIdx) : null;
\t\tisWitch = (ent != null && ent.IsValid() && ent.GetClassname() == "witch");
\t\tif (!isBlast && !isWitch) return;
\t\tlocal atkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
\t\tattacker = self.ResolveIndirectKillAttacker(null, ent, entIdx, atkEntIdx, dmgType, weapon, isBlast, isFireDot, isWitch);
\t\tif (!self.IsHumanSurvivor(attacker)) return;
\t\tif (isWitch)
\t\t{
\t\t\tself._hasWitchCached = true;
\t\t\tself._witchScanTime = Time();
\t\t\tself.RememberTargetAttacker(entIdx, attacker, isFireDot);
\t\t}
\t}
\tif (self.CFG.ignore_fire_dot && isFireDot) return;
\tif (self.CFG.ignore_shove && self.IsShoveDamage(attacker, dmgType)) return;

\tlocal amt = ("amount" in params) ? params.amount : 0;
\tif (amt <= 0) return;

\tlocal st = self.GetPlayerState(attacker);
\tif (isFireDot)
\t{
\t\tst.totalDmg += amt;
\t\tif (self.CFG.enabled && isWitch)
\t\t{
\t\t\tself.QueueFireDot(attacker, ent, entIdx, amt);
\t\t}
\t\treturn;
\t}

\tlocal hg = ("hitgroup" in params) ? params.hitgroup : 0;
\tlocal isHs = (hg == 1) && self.CanHeadshotDamage(dmgType, weapon, amt);

\t// Common Infected headshots skip z_non_head_damage_factor and emit un-multiplied bullet damage
\t// before instant-kill decapitation (e.g. Pistol reports 36 instead of 4x headshot 144).
\t// Witch does not take 4x headshot scaling in L4D2 (her non-head shots only take difficulty scaling).
\tif (!isWitch && isHs && ((dmgType & 0x20000002) != 0))
\t{
\t\tamt = amt * 4;
\t}

\tif (isHs && entIdx > 0)
\t{
\t\tif (st.hsVictims.len() > 256) st.hsVictims = {};
\t\tst.hsVictims[entIdx] <- true;
\t}
\telse if (entIdx > 0 && (entIdx in st.hsVictims))
\t{
\t\tdelete st.hsVictims[entIdx];
\t}
\tst.totalDmg += amt;
\tif (!self.IsHumanSurvivor(rawAtk))
\t{
\t\tlocal rt = getroottable();
\t\tif ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
\t\t{
\t\t\ttry { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.BODY, false, false); } catch (eHmI) {}
\t\t}
\t}
\tif (!self.CFG.enabled) return;

\tself.PreparePendingTick(attacker, st, Time(), entIdx, (dmgType & 0x20200040) != 0);
\tif (entIdx > 0) st.pendingTargetKey = entIdx;

\tif ((st.pendingTargetPos == null || isHs) && ent != null && ent.IsValid())
\t{
\t\tlocal pos = self.GetEntityWorldAnchor(ent);
\t\tif (pos != null) st.pendingTargetPos = pos;
\t}

\tst.pendingDmg += amt;
\tif (isHs) st.pendingHs = true;

\tif (isWitch)
\t{
\t\tst.pendingSpecial = true;
\t\tst.pendingShowHp = true;
\t\tst.pendingTarget = ent;
\t}

\tself.ScheduleFlush(attacker, st);
};

::AAA_DmgHud.OnGameEvent_player_hurt <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params)) return;
\tlocal victim = GetPlayerFromUserID(params.userid);
\tif (victim == null || !victim.IsValid() || victim.IsSurvivor()) return;
\tif (victim.GetZombieType() == 8 && victim.IsIncapacitated()) return;

\tlocal dmgType = ("type" in params) ? params.type : 0;
\tlocal weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
\tlocal isFireDot = self.IsFireDotDamage(dmgType, weapon);
\tlocal vIdx = victim.GetEntityIndex();
\tlocal rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
\tif (self.IsAnySurvivor(rawAtk))
\t{
\t\tself.RememberTargetAttacker(vIdx, rawAtk, isFireDot);
\t}
\tlocal rawAtkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
\tlocal isBlast = ((dmgType & 0x40) != 0);
\tlocal isTank = (victim.GetZombieType() == 8);
\tlocal attacker = self.IsHumanSurvivor(rawAtk)
\t\t? rawAtk
\t\t: self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, rawAtkEntIdx, dmgType, weapon, isBlast, isFireDot, isTank);
\tif (!self.IsHumanSurvivor(attacker) || victim == attacker) return;
\tif (!self.IsAnySurvivor(rawAtk)) self.RememberTargetAttacker(vIdx, attacker, isFireDot);
\tif (self.CFG.ignore_fire_dot && isFireDot) return;
\tif (self.CFG.ignore_shove && self.IsShoveDamage(attacker, dmgType)) return;

\tlocal amt = ("dmg_health" in params) ? params.dmg_health : 0;
\tif (amt <= 0) return;

\tlocal st = self.GetPlayerState(attacker);
\tif (isFireDot)
\t{
\t\tst.totalDmg += amt;
\t\tif (self.CFG.enabled) self.QueueFireDot(attacker, victim, vIdx, amt);
\t\treturn;
\t}

\tlocal hg = ("hitgroup" in params) ? params.hitgroup : 0;
\tlocal isHs = (hg == 1) && self.CanHeadshotDamage(dmgType, weapon, amt);
\tif (isHs)
\t{
\t\tif (st.hsVictims.len() > 256) st.hsVictims = {};
\t\tst.hsVictims[vIdx] <- true;
\t}
\telse if (vIdx in st.hsVictims)
\t{
\t\tdelete st.hsVictims[vIdx];
\t}
\tst.totalDmg += amt;
\tif (!self.IsHumanSurvivor(rawAtk))
\t{
\t\tlocal rt = getroottable();
\t\tif ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
\t\t{
\t\t\ttry { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.BODY, false, false); } catch (eHmI) {}
\t\t}
\t}
\tif (!self.CFG.enabled) return;

\tself.PreparePendingTick(attacker, st, Time(), vIdx, (dmgType & 0x20200040) != 0);
\tlocal pos = self.GetEntityWorldAnchor(victim);
\tif (pos != null) st.pendingTargetPos = pos;

\tst.pendingDmg += amt;
\tst.pendingSpecial = true;
\tst.pendingShowHp = true;
\tst.pendingTarget = victim;
\tst.pendingTargetKey = vIdx;
\tif (isHs) st.pendingHs = true;

\tself.ScheduleFlush(attacker, st);
};

::AAA_DmgHud.TrackAnonInfDeath <- function(st, gender, isHs, now)
{
\tif (gender != 2 && gender != 19 && gender != 0) return;
\tif (!("anonInfDeaths" in st)) st.anonInfDeaths <- [];
\tif (st.anonInfDeaths.len() >= 8) st.anonInfDeaths.remove(0);
\tst.anonInfDeaths.append({ t = now, g = gender, hs = isHs });
};

::AAA_DmgHud.ConsumeWitchPreCredit <- function(st, now)
{
\tif (!("witchPreCredit" in st)) return false;
\tlocal arr = st.witchPreCredit;
\tfor (local i = arr.len() - 1; i >= 0; i -= 1)
\t{
\t\tlocal t = arr[i];
\t\tif ((now - t) < 0.002)
\t\t{
\t\t\tarr.remove(i);
\t\t\treturn true;
\t\t}
\t\tif ((now - t) > 0.5) arr.remove(i);
\t}
\treturn false;
};

::AAA_DmgHud.RefundWitchCommonDeath <- function(st, now)
{
\tif (!("anonInfDeaths" in st)) return null;
\tlocal arr = st.anonInfDeaths;
\tfor (local i = arr.len() - 1; i >= 0; i -= 1)
\t{
\t\tlocal entry = arr[i];
\t\tif ((now - entry.t) < 0.002)
\t\t{
\t\t\tarr.remove(i);
\t\t\tif (st.kills > 0) st.kills -= 1;
\t\t\tif (st.ciKills > 0) st.ciKills -= 1;
\t\t\tif (st.pendingCiKills > 0) st.pendingCiKills -= 1;
\t\t\tif (entry.hs && st.hs > 0) st.hs -= 1;
\t\t\treturn entry;
\t\t}
\t\tif ((now - entry.t) > 0.5) arr.remove(i);
\t}
\treturn null;
};

::AAA_DmgHud.OnGameEvent_infected_death <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tlocal eid = ("infected_id" in params) ? params.infected_id : (("entityid" in params) ? params.entityid : -1);
\tif (eid > 0 && (eid in self._killedBosses) && (now - self._killedBosses[eid]) < 5.0) return;
\tif (self.IsKillCredited(eid, now)) return;
\tlocal ent = (eid > 0) ? EntIndexToHScript(eid) : null;
\tif (ent != null && ent.IsValid() && ent.GetClassname() == "witch") return;

\tlocal rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
\tlocal attacker = rawAtk;
\tif (!self.IsHumanSurvivor(rawAtk))
\t{
\t\tif (self.IsAnySurvivor(rawAtk))
\t\t{
\t\t\tself.MarkKillCredited(eid);
\t\t\treturn;
\t\t}
\t\t// Never run indirect fallback on anonymous eid<=0 infected_death (emitted by Witch before witch_killed)
\t\tif (eid <= 0) return;
\t\tlocal isBlast = ("blast" in params) && (params.blast == true || params.blast == 1);
\t\tattacker = self.ResolveIndirectKillAttacker(null, ent, eid, 0, isBlast ? 0x40 : 0, "", isBlast, false, false);
\t\tif (!self.IsHumanSurvivor(attacker)) return;
\t}

\tlocal st = self.GetPlayerState(attacker);
\t// server.dll Witch::Event_Killed calls Infected::Event_Killed (emitting infected_death with infected_id=0 and gender=2/19) before witch_killed
\tlocal gender = ("gender" in params) ? params.gender : 0;
\tif (eid <= 0 && (gender == 2 || gender == 19 || gender == 0) && self.ConsumeWitchPreCredit(st, now)) return;
\tself.MarkKillCredited(eid);
\tself.PreparePendingTick(attacker, st, now);
\tif (eid > 0 && (eid in self._bossLastAttacker)) delete self._bossLastAttacker[eid];
\tif (self.CFG.enabled)
\t{
\t\tif (eid > 0 && st.pendingTargetKey == 0) st.pendingTargetKey = eid;
\t\tif (eid > 0 && st.pendingTargetPos == null)
\t\t{
\t\t\tlocal pos = self.GetEntityWorldAnchor(ent);
\t\t\tif (pos != null) st.pendingTargetPos = pos;
\t\t}
\t}

\tlocal isHs = ("headshot" in params) && (params.headshot == true || params.headshot == 1);
\tif (!isHs && eid > 0 && (eid in st.hsVictims))
\t{
\t\tisHs = true;
\t}
\tif (eid > 0 && (eid in st.hsVictims))
\t{
\t\tdelete st.hsVictims[eid];
\t}
\tif (st.hsVictims.len() > 256)
\t{
\t\tst.hsVictims = {};
\t}

\tst.kills += 1;
\tst.ciKills += 1;
\tif (isHs) st.hs += 1;
\tst.pendingCiKills += 1;
\tif (eid <= 0) self.TrackAnonInfDeath(st, gender, isHs, now);
\tself.ScheduleFlush(attacker, st);
};

::AAA_DmgHud.RecordBossKill <- function(attacker, victimEnt, vIdx, isHs, isWitch = false, triggerHmFallback = false)
{
\tlocal self = ::AAA_DmgHud;
\tlocal st = self.GetPlayerState(attacker);
\tlocal now = Time();
\tself.PreparePendingTick(attacker, st, now);
\tlocal isWitchKill = isWitch || (victimEnt != null && victimEnt.IsValid() && victimEnt.GetClassname() == "witch");
\tlocal pos = (victimEnt != null && victimEnt.IsValid()) ? self.GetEntityWorldAnchor(victimEnt) : null;
\tif (pos != null) st.pendingTargetPos = pos;
\tif (vIdx > 0 && !isHs && (vIdx in st.hsVictims)) isHs = true;
\tif (vIdx > 0 && (vIdx in st.hsVictims)) delete st.hsVictims[vIdx];
\tif (vIdx > 0 && (vIdx in self._maxHpCache)) delete self._maxHpCache[vIdx];
\tif (vIdx > 0 && (vIdx in self._bossLastAttacker)) delete self._bossLastAttacker[vIdx];

\t// Deduplicate Tank (player_incapacitated + player_death) and Witch (witch_killed + player_death)
\t// across arbitrary event ordering or adjacent server frames so Boss kills NEVER double-count.
\tif (vIdx > 0 && (vIdx in self._killedBosses) && (now - self._killedBosses[vIdx]) < 5.0)
\t{
\t\tif (isHs && !(vIdx in self._killedBossHs))
\t\t{
\t\t\tself._killedBossHs[vIdx] <- true;
\t\t\tst.hs += 1;
\t\t}
\t\tif (!st.pendingSpecial)
\t\t{
\t\t\tst.pendingShowHp = true;
\t\t\tst.pendingTargetDead = true;
\t\t\tst.pendingTargetKey = vIdx;
\t\t\tself.ScheduleFlush(attacker, st);
\t\t}
\t\treturn;
\t}
\tif (vIdx <= 0 && (now - self._lastAnonBossTime) < 0.15)
\t{
\t\treturn;
\t}

\tif (self._killedBosses.len() > 64)
\t{
\t\tself._killedBosses = {};
\t\tself._killedBossHs = {};
\t}
\tself._lastAnonBossTime = now;
\tif (vIdx > 0)
\t{
\t\tself._killedBosses[vIdx] <- now;
\t\tif (isHs) self._killedBossHs[vIdx] <- true;
\t}

\tif (isWitchKill)
\t{
\t\tlocal refunded = self.RefundWitchCommonDeath(st, now);
\t\tif (refunded != null)
\t\t{
\t\t\tif (refunded.hs) isHs = true;
\t\t}
\t\telse
\t\t{
\t\t\tif (!("witchPreCredit" in st)) st.witchPreCredit <- [];
\t\t\tif (st.witchPreCredit.len() >= 8) st.witchPreCredit.remove(0);
\t\t\tst.witchPreCredit.append(now);
\t\t}
\t}

\tst.kills += 1;
\tst.hiKills += 1;
\tif (isHs) st.hs += 1;
\tst.pendingHiKills += 1;
\tst.pendingSpecial = true;
\tst.pendingShowHp = true;
\tst.pendingTargetDead = true;
\tif (vIdx > 0) st.pendingTargetKey = vIdx;
\tself.ScheduleFlush(attacker, st);
\tif (triggerHmFallback)
\t{
\t\tlocal rt = getroottable();
\t\tif ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
\t\t{
\t\t\ttry { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.SI_KILL, isHs, true); } catch (eHm) {}
\t\t}
\t}
};

::AAA_DmgHud.OnGameEvent_player_incapacitated <- function(params)
{
\t// Tank death in L4D2 fires player_incapacitated right before cleanup
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params)) return;
\tlocal victim = GetPlayerFromUserID(params.userid);
\tif (victim == null || !victim.IsValid() || victim.GetZombieType() != 8) return;

\tlocal vIdx = victim.GetEntityIndex();
\tlocal weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
\tlocal dmgType = ("type" in params) ? params.type : 0;
\tlocal rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
\tlocal rawAtkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
\tlocal attacker = self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, rawAtkEntIdx, dmgType, weapon, (dmgType & 0x40) != 0, self.IsFireDotDamage(dmgType, weapon), true);
\tif (!self.IsHumanSurvivor(attacker)) return;

\tlocal st = self.GetPlayerState(attacker);
\tlocal canHs = self.CanHeadshotDamage(dmgType, weapon, 1);
\tlocal isHs = canHs && ((NetProps.GetPropInt(victim, "m_LastHitGroup") == 1) || (vIdx in st.hsVictims));
\tself.RecordBossKill(attacker, victim, vIdx, isHs, false, !self.IsHumanSurvivor(rawAtk));
};

::AAA_DmgHud.OnGameEvent_player_death <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tlocal rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
\tlocal rawAtkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
\tlocal weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
\tlocal dmgType = ("type" in params) ? params.type : 0;
\tlocal isBlast = ((dmgType & 0x40) != 0);
\tlocal isFire = self.IsFireDotDamage(dmgType, weapon);
\tlocal canHs = self.CanHeadshotDamage(dmgType, weapon, 1);
\tlocal isHs = canHs && ("headshot" in params) && (params.headshot == true || params.headshot == 1);
\tif ("userid" in params && params.userid != null && params.userid > 0)
\t{
\t\tlocal victim = GetPlayerFromUserID(params.userid);
\t\tif (victim == null || !victim.IsValid() || victim.IsSurvivor()) return;
\t\tlocal vIdx = victim.GetEntityIndex();
\t\tlocal isTank = (victim.GetZombieType() == 8);
\t\tif (!isTank && self.IsKillCredited(vIdx, now)) return;
\t\tlocal attacker = self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, rawAtkEntIdx, dmgType, weapon, isBlast, isFire, isTank);
\t\tif (!self.IsHumanSurvivor(attacker) || victim == attacker)
\t\t{
\t\t\tif (!isTank && self.IsAnySurvivor(rawAtk)) self.MarkKillCredited(vIdx);
\t\t\treturn;
\t\t}
\t\tif (isTank)
\t\t{
\t\t\tif (!isHs && canHs) isHs = (NetProps.GetPropInt(victim, "m_LastHitGroup") == 1);
\t\t\tself.RecordBossKill(attacker, victim, vIdx, isHs, false, !self.IsHumanSurvivor(rawAtk));
\t\t\treturn;
\t\t}

\t\tself.MarkKillCredited(vIdx);
\t\tlocal st = self.GetPlayerState(attacker);
\t\tself.PreparePendingTick(attacker, st, now);
\t\tlocal pos = self.GetEntityWorldAnchor(victim);
\t\tif (pos != null) st.pendingTargetPos = pos;
\t\tif (!isHs && canHs && vIdx > 0 && (vIdx in st.hsVictims)) isHs = true;
\t\tif (vIdx > 0 && (vIdx in st.hsVictims)) delete st.hsVictims[vIdx];
\t\tif (vIdx > 0 && (vIdx in self._maxHpCache)) delete self._maxHpCache[vIdx];
\t\tif (vIdx > 0 && (vIdx in self._bossLastAttacker)) delete self._bossLastAttacker[vIdx];

\t\tst.kills += 1;
\t\tst.siKills += 1;
\t\tif (isHs) st.hs += 1;
\t\tst.pendingSiKills += 1;
\t\tst.pendingSpecial = true;
\t\tst.pendingShowHp = true;
\t\tst.pendingTargetDead = true;
\t\tif (vIdx > 0) st.pendingTargetKey = vIdx;
\t\tself.ScheduleFlush(attacker, st);
\t\tif (!self.IsHumanSurvivor(rawAtk))
\t\t{
\t\t\tlocal rt = getroottable();
\t\t\tif ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
\t\t\t{
\t\t\t\ttry { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.SI_KILL, isHs, true); } catch (eHm2) {}
\t\t\t}
\t\t}
\t}
\telse if ("entityid" in params)
\t{
\t\tlocal wIdx = params.entityid;
\t\tlocal went = (wIdx > 0) ? EntIndexToHScript(wIdx) : null;
\t\tif (went == null || !went.IsValid() || went.GetClassname() != "witch") return;
\t\tlocal attacker = self.ResolveIndirectKillAttacker(rawAtk, went, wIdx, rawAtkEntIdx, dmgType, weapon, isBlast, isFire, true);
\t\tif (!self.IsHumanSurvivor(attacker)) return;
\t\tself.RecordBossKill(attacker, went, wIdx, isHs, true, !self.IsHumanSurvivor(rawAtk));
\t}
};

::AAA_DmgHud.OnGameEvent_tank_killed <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params)) return;
\tlocal victim = GetPlayerFromUserID(params.userid);
\tif (victim == null || !victim.IsValid() || victim.GetZombieType() != 8) return;
\tlocal vIdx = victim.GetEntityIndex();
\tlocal rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
\tlocal attacker = self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, 0, 0, "", false, false, true);
\tif (!self.IsHumanSurvivor(attacker)) return;
\tself.RecordBossKill(attacker, victim, vIdx, false, false, !self.IsHumanSurvivor(rawAtk));
};

::AAA_DmgHud.OnGameEvent_witch_spawn <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself._hasWitchCached = true;
\tself._witchScanTime = Time();
};

::AAA_DmgHud.OnGameEvent_witch_killed <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tlocal wIdx = ("witchid" in params) ? params.witchid : -1;
\tlocal went = (wIdx > 0) ? EntIndexToHScript(wIdx) : null;
\tlocal rawAtk = ("userid" in params && params.userid != null && params.userid > 0) ? GetPlayerFromUserID(params.userid) : null;
\tlocal attacker = self.ResolveIndirectKillAttacker(rawAtk, went, wIdx, 0, 0, "", false, false, true);
\tif (!self.IsHumanSurvivor(attacker)) return;
\tlocal oneShot = ("oneshot" in params) && (params.oneshot == true || params.oneshot == 1);
\tself.RecordBossKill(attacker, went, wIdx, oneShot, true, !self.IsHumanSurvivor(rawAtk));
};

::AAA_DmgHud.OnGameEvent_map_transition <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself.SaveCampaignState(1);
\tif ((self.CFG.enabled || self.CFG.hud_enabled) && self.CFG.round_report)
\t{
\t\tself.PrintStatsSummary(null, "[过关结算]", "[Chapter Stats]");
\t}
};

::AAA_DmgHud.OnGameEvent_mission_lost <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself._chapterEntryStats = {};
\tself.SaveCampaignState(0);
};

::AAA_DmgHud.OnGameEvent_finale_vehicle_leaving <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself._inFinaleEscape = true;
\tif (self._hudSuppressed) self.UpdateScriptedHud(true);
\tself.RestorePacked2IfDrifted(true);
\tself.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.15);
\tself.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.50);
\tself.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 1.20);
\tself.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 2.50);
};

::AAA_DmgHud.OnGameEvent_finale_win <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tself._inFinaleEscape = true;
\tself._chapterEntryStats = {};
\tself.SaveCampaignState(0);
\tif (self._hudSuppressed) self.UpdateScriptedHud(true);
\tself.RestorePacked2IfDrifted(true);
\tself.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.20);
\tself.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.80);
\tif ((self.CFG.enabled || self.CFG.hud_enabled) && self.CFG.round_report)
\t{
\t\tself.PrintStatsSummary(null, "[通关战绩]", "[Campaign Stats]");
\t}
};

::AAA_DmgHud.DemoStep <- function(eid, stepIdx)
{
\tlocal self = ::AAA_DmgHud;
\tlocal p = EntIndexToHScript(eid);
\tif (!self.IsHumanSurvivor(p)) return;
\tlocal st = self.GetPlayerState(p);
\tlocal basis = self.GetCameraBasis(p);
\tlocal eyePos = p.EyePosition();
\tlocal offsets = [-44.0, -22.0, 0.0, 22.0, 44.0];
\tlocal pos = eyePos + basis.fwd * 155.0 + basis.right * offsets[stepIdx] - basis.up * 4.0;
\tst.pendingTargetPos = pos;

\tif (stepIdx == 0)
\t{
\t\tst.totalDmg += 36;
\t\tst.pendingDmg = 36;
\t}
\telse if (stepIdx == 1)
\t{
\t\tst.totalDmg += 144;
\t\tst.kills += 1;
\t\tst.ciKills += 1;
\t\tst.hs += 1;
\t\tst.pendingDmg = 144;
\t\tst.pendingHs = true;
\t\tst.pendingCiKills = 1;
\t}
\telse if (stepIdx == 2)
\t{
\t\tst.totalDmg += 168;
\t\tst.pendingDmg = 168;
\t\tst.pendingSpecial = true;
\t\tst.pendingTargetKey = 9001;
\t\tst.pendingShowHp = true;
\t\tst.pendingHpPct = 0.55;
\t}
\telse if (stepIdx == 3)
\t{
\t\tst.totalDmg += 180;
\t\tst.kills += 1;
\t\tst.siKills += 1;
\t\tst.pendingDmg = 180;
\t\tst.pendingSpecial = true;
\t\tst.pendingTargetKey = 9001;
\t\tst.pendingSiKills = 1;
\t\tst.pendingShowHp = true;
\t\tst.pendingTargetDead = true;
\t}
\telse
\t{
\t\tst.totalDmg += 320;
\t\tst.kills += 1;
\t\tst.hiKills += 1;
\t\tst.pendingDmg = 320;
\t\tst.pendingSpecial = true;
\t\tst.pendingTargetKey = 9002;
\t\tst.pendingHiKills = 1;
\t\tst.pendingShowHp = true;
\t\tst.pendingTargetDead = true;
\t}
\tself.FlushPlayer(eid);
};

::AAA_DmgHud.RunDemo <- function(player)
{
\tlocal self = ::AAA_DmgHud;
\tif (!self.IsHumanSurvivor(player)) return;
\tself.EnsureWarmPool(16, 16);
\tlocal eid = player.GetEntityIndex();
\tself.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 0)", 0.05);
\tself.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 1)", 0.40);
\tself.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 2)", 0.75);
\tself.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 3)", 1.10);
\tself.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 4)", 1.45);
};

::AAA_DmgHud.ResetPlayerStats <- function(p)
{
\tlocal self = ::AAA_DmgHud;
\tself.GetPlayerState(p);
\tforeach (_, st in self._pStats)
\t{
\t\tst.kills = 0;
\t\tst.ciKills = 0;
\t\tst.siKills = 0;
\t\tst.hiKills = 0;
\t\tst.hs = 0;
\t\tst.totalDmg = 0;
\t\tst.comboCi = 0;
\t\tst.comboSi = 0;
\t\tst.comboHi = 0;
\t\tst.lastCiKillTime = -99.0;
\t\tst.lastSiKillTime = -99.0;
\t\tst.lastHiKillTime = -99.0;
\t\tst.hsVictims = {};
\t\tst.anonInfDeaths = [];
\t\tst.witchPreCredit = [];
\t}
\tself._killedBosses = {};
\tself._killedBossHs = {};
\tself._bossLastAttacker = {};
\tself._propOwners = {};
\tself._killedMeta = {};
\tself._creditedKills = {};
\tself._recentBlastSources = [];
\tself._recentFireSources = [];
\tself._chapterEntryStats = {};
\tself.SaveCampaignState(0);
\tif (self.CFG.hud_enabled && !self._autoYieldHud && !self._hudSuppressed)
\t{
\t\tself.SyncHudConVars(0, 0, 0, true);
\t}
\tself.UpdateScriptedHud(true);
};

::AAA_DmgHud.EnsureHitmarkerLoaded <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tif ("AAA_Hitmarker" in rt) return true;
\ttry
\t{
\t\tIncludeScript("aaa_hitmarker", rt);
\t}
\tcatch (e) {}
\tif ("AAA_Hitmarker" in rt)
\t{
\t\tself.ApplyHitmarkerPrefs();
\t\treturn true;
\t}
\treturn false;
};

::AAA_DmgHud.NormalizeHudScale <- function(s)
{
\tif (s == "720p" || s == "l") return "720p";
\tif (s == "2k" || s == "s") return "2k";
\tif (s == "4k" || s == "xs") return "4k";
\treturn "1080p";
};

::AAA_DmgHud.NormalizeHudStep <- function(v)
{
\tif (v == 2 || v == 4 || v == 6 || v == 8 || v == 10 || v == 20) return v;
\treturn 6;
};

::AAA_DmgHud.NormalizeAudioVol <- function(v, fallback = 50)
{
\tlocal iv = fallback;
\ttry { iv = v.tointeger(); } catch (e) { iv = fallback; }
\tif (iv == 0 || iv == 25 || iv == 50 || iv == 75 || iv == 100) return iv;
\treturn fallback;
};

::AAA_DmgHud.NextAudioVol <- function(v, fallback = 50)
{
\tlocal cur = ::AAA_DmgHud.NormalizeAudioVol(v, fallback);
\tif (cur == 0) return 25;
\tif (cur == 25) return 50;
\tif (cur == 50) return 75;
\tif (cur == 75) return 100;
\treturn 0;
};

::AAA_DmgHud.FormatVolLabel <- function(v, lang)
{
\tlocal iv = ::AAA_DmgHud.NormalizeAudioVol(v, 50);
\tif (iv <= 0) return (lang == "cn") ? "关(0%)" : "OFF(0%)";
\treturn format("%d%%", iv);
};

::AAA_DmgHud.GetPosLabel <- function(pos, lang)
{
\tif (lang == "cn")
\t{
\t\tif (pos == "low") return "更靠下";
\t\tif (pos == "top") return "顶部居中";
\t\tif (pos == "tr") return "右上角";
\t\tif (pos == "tl") return "左上角";
\t\treturn "中下";
\t}
\tif (pos == "low") return "Lower Bottom";
\tif (pos == "top") return "Top Center";
\tif (pos == "tr") return "Top Right";
\tif (pos == "tl") return "Top Left";
\treturn "Bottom";
};

::AAA_DmgHud.GetOutlineLabel <- function(st, lang)
{
\tif (lang == "cn")
\t{
\t\tif (st == "bold") return "粗描边";
\t\tif (st == "none") return "无描边";
\t\treturn "轻描边";
\t}
\tif (st == "bold") return "Bold";
\tif (st == "none") return "None";
\treturn "Light";
};

::AAA_DmgHud.GetSizeLabel <- function(bias, lang)
{
\tif (lang == "cn")
\t{
\t\tif (bias < 0) return "小";
\t\tif (bias > 0) return "大";
\t\treturn "中";
\t}
\tif (bias < 0) return "Small";
\tif (bias > 0) return "Large";
\treturn "Medium";
};

::AAA_DmgHud.NormalizeHpRingMode <- function(mode)
{
\tif (mode == "instant" || mode == "fast") return "instant";
\tif (mode == "off" || mode == "none" || mode == "0") return "off";
\treturn "fade";
};

::AAA_DmgHud.GetHpRingLabel <- function(mode, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizeHpRingMode(mode);
\tif (lang == "cn")
\t{
\t\tif (m == "instant") return "瞬消";
\t\tif (m == "off") return "关";
\t\treturn "渐出";
\t}
\tif (m == "instant") return "Instant";
\tif (m == "off") return "OFF";
\treturn "Fade";
};

::AAA_DmgHud.NormalizeDmgAnim <- function(mode)
{
\tif (mode == "arc" || mode == "fountain") return "arc";
\treturn "apex";
};

::AAA_DmgHud.GetDmgAnimLabel <- function(mode, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizeDmgAnim(mode);
\tif (lang == "cn")
\t{
\t\tif (m == "apex") return "累计混合";
\t\treturn "抛物线";
\t}
\tif (m == "apex") return "Hybrid";
\treturn "Fountain";
};

::AAA_DmgHud.NormalizeDmgAlpha <- function(val)
{
\tlocal s = ("" + val).tolower();
\tif (s == "100" || s == "full" || s == "opaque" || s == "1") return "100";
\tif (s == "75" || s == "75%") return "75";
\tif (s == "50" || s == "50%" || s == "half") return "50";
\treturn "auto";
};

::AAA_DmgHud.GetDmgAlphaLabel <- function(val, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizeDmgAlpha(val);
\tif (m == "100") return "100%";
\tif (m == "75") return "75%";
\tif (m == "50") return "50%";
\treturn (lang == "cn") ? "自动(近淡)" : "Auto (Close)";
};

::AAA_DmgHud.GetDmgAlphaShortLabel <- function(val, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizeDmgAlpha(val);
\tif (m == "auto") return (lang == "cn") ? "自动" : "Auto";
\treturn m + "%";
};

::AAA_DmgHud.NormalizeDmgSpeed <- function(val)
{
\tlocal s = ("" + val).tolower();
\tif (s == "fast" || s == "quick" || s == "high" || s == "1") return "fast";
\tif (s == "slow" || s == "low" || s == "-1") return "slow";
\treturn "normal";
};

::AAA_DmgHud.GetDmgSpeedMult <- function(val = null)
{
\tlocal m = ::AAA_DmgHud.NormalizeDmgSpeed((val == null) ? ::AAA_DmgHud.CFG.dmg_speed : val);
\tif (m == "fast") return 1.35;
\tif (m == "slow") return 0.72;
\treturn 1.0;
};

::AAA_DmgHud.GetDmgSpeedLabel <- function(val, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizeDmgSpeed(val);
\tif (lang == "cn")
\t{
\t\tif (m == "fast") return "快";
\t\tif (m == "slow") return "慢";
\t\treturn "标准";
\t}
\tif (m == "fast") return "Fast";
\tif (m == "slow") return "Slow";
\treturn "Normal";
};

::AAA_DmgHud.GetDmgSpeedShortLabel <- function(val, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizeDmgSpeed(val);
\tif (lang == "cn")
\t{
\t\tif (m == "fast") return "快";
\t\tif (m == "slow") return "慢";
\t\treturn "标准";
\t}
\tif (m == "fast") return "Fast";
\tif (m == "slow") return "Slow";
\treturn "Norm";
};

::AAA_DmgHud.NormalizePopupMode <- function(mode)
{
\tif (mode == "dmg" || mode == "damage" || mode == "dmgonly" || mode == "damage_only" || mode == "noskull") return "dmg";
\tif (mode == "kill" || mode == "skull") return mode;
\treturn "all";
};

::AAA_DmgHud.GetPopupModeLabel <- function(mode, lang)
{
\tlocal m = ::AAA_DmgHud.NormalizePopupMode(mode);
\tif (lang == "cn")
\t{
\t\tif (m == "dmg") return "仅伤害";
\t\tif (m == "kill") return "仅击杀+1";
\t\tif (m == "skull") return "纯骷髅";
\t\treturn "伤害+骷髅";
\t}
\tif (m == "dmg") return "Damage Only";
\tif (m == "kill") return "Kill +1";
\tif (m == "skull") return "Skulls Only";
\treturn "Dmg+Skulls";
};

::AAA_DmgHud.GetDmgTargetLabel <- function(lang = "cn")
{
\tlocal self = ::AAA_DmgHud;
\tlocal c = self.CFG.show_common_dmg;
\tlocal s = self.CFG.show_si_dmg;
\tif (lang == "cn")
\t{
\t\tif (c && s) return "全部";
\t\tif (!c && s) return "仅特感/Boss";
\t\tif (c && !s) return "仅普通感染者";
\t\treturn "全关";
\t}
\tif (c && s) return "All";
\tif (!c && s) return "SI/Boss Only";
\tif (c && !s) return "Common Only";
\treturn "None";
};

::AAA_DmgHud.ResolvePopupMenuName <- function(page, lang)
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tself.EnsureHitmarkerLoaded();
\tlocal hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
\tlocal tag = (lang == "cn") ? "CN" : "EN";
\tif (page == "main" || page == "0")
\t{
\t\tlocal d = self.CFG.enabled ? 1 : 0;
\t\tlocal h = (self.CFG.hud_enabled && !self._autoYieldHud) ? 1 : 0;
\t\tlocal m = (hasHm && rt.AAA_Hitmarker.CFG.enabled) ? 1 : 0;
\t\treturn format("DmgHudMain_%s_%d%d%d", tag, d, h, m);
\t}
\tif (page == "dmg" || page == "sw" || page == "1" || page == "sw1" || page == "2" || page == "sw2")
\t{
\t\tlocal d = self.CFG.enabled ? 1 : 0;
\t\tlocal pmRaw = self.NormalizePopupMode(self.CFG.popup_mode);
\t\tlocal pm = (pmRaw == "dmg") ? "d" : ((pmRaw == "kill") ? "k" : ((pmRaw == "skull") ? "s" : "a"));
\t\tlocal c = self.CFG.show_common_dmg ? 1 : 0;
\t\tlocal s = self.CFG.show_si_dmg ? 1 : 0;
\t\treturn format("DmgHudDmg_%s_%d_%s_%d%d", tag, d, pm, c, s);
\t}
\tif (page == "dmg_style" || page == "text" || page == "style")
\t{
\t\tlocal hm = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
\t\tlocal r = (hm == "off") ? 0 : ((hm == "instant") ? 2 : 1);
\t\tlocal o = self.GetStyle();
\t\tlocal sz = (self.CFG.size_bias < 0) ? "s" : ((self.CFG.size_bias > 0) ? "l" : "m");
\t\treturn format("DmgHudDmgSt_%s_%d_%s_%s", tag, r, o, sz);
\t}
\tif (page == "dmg_style2" || page == "style2" || page == "alpha" || page == "speed")
\t{
\t\tlocal a = self.NormalizeDmgAnim(self.CFG.dmg_anim);
\t\tlocal al = self.NormalizeDmgAlpha(self.CFG.dmg_alpha);
\t\tlocal sp = self.NormalizeDmgSpeed(self.CFG.dmg_speed);
\t\treturn format("DmgHudDmgSt2_%s_%s_%s_%s", tag, a, al, sp);
\t}
\tif (page == "hud")
\t{
\t\tlocal h = (self.CFG.hud_enabled && !self._autoYieldHud) ? 1 : 0;
\t\tlocal pos = self.CFG.hud_pos;
\t\tif (pos != "bot" && pos != "low" && pos != "top" && pos != "tr" && pos != "tl") pos = "bot";
\t\tlocal sc = self.NormalizeHudScale(self.CFG.hud_scale);
\t\treturn format("DmgHudKill_%s_%d_%s_%s", tag, h, pos, sc);
\t}
\tif (page == "nudge")
\t{
\t\treturn format("DmgHudNudge_%s_%d", tag, self.NormalizeHudStep(self.CFG.hud_step));
\t}
\tif (page == "nudge2")
\t{
\t\treturn format("DmgHudNudgeOpt_%s_%d", tag, self.NormalizeHudStep(self.CFG.hud_step));
\t}
\tif (page == "hit" || page == "audio" || page == "sfx" || page == "vol")
\t{
\t\tlocal m = (hasHm && rt.AAA_Hitmarker.CFG.enabled) ? 1 : 0;
\t\tlocal hv = self.NormalizeAudioVol((hasHm && ("sound_volume" in rt.AAA_Hitmarker.CFG)) ? rt.AAA_Hitmarker.CFG.sound_volume : self.CFG.hm_vol, 50);
\t\tif (hasHm && !rt.AAA_Hitmarker.CFG.enable_sound) hv = 0;
\t\tlocal f = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot)) ? 1 : 0;
\t\treturn format("DmgHudHit_%s_%d_%d_%d", tag, m, hv, f);
\t}
\tif (page == "sys")
\t{
\t\tlocal uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\t\treturn format("DmgHudSys_%s_%d", tag, uv);
\t}
\treturn page;
};

::AAA_DmgHud.OpenPopupPage <- function(p, page, lang, delay = 0.0)
{
\tlocal self = ::AAA_DmgHud;
\tlocal menuName = self.ResolvePopupMenuName(page, lang);
\tif (menuName != "" && menuName != "none")
\t{
\t\tlocal eid = p.GetEntityIndex();
\t\tself._menuPollUntil[eid] <- Time() + 45.0;
\t\tself._convarSeenInit[eid] <- true;
\t\tself.EnsureThinker();
\t\tself.SendClientCmd(p, "setinfo aaa_dh_cmd _;show_menu " + menuName + ";", delay);
\t}
};

::AAA_DmgHud.PrintMenu <- function(p, lang = "cn", notice = "")
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tself.EnsureHitmarkerLoaded();
\tlocal hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
\tlocal fireOn = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot));
\tlocal hmVol = self.NormalizeAudioVol((hasHm && ("sound_volume" in rt.AAA_Hitmarker.CFG)) ? rt.AAA_Hitmarker.CFG.sound_volume : self.CFG.hm_vol, 50);
\tif (hasHm && !rt.AAA_Hitmarker.CFG.enable_sound) hmVol = 0;
\tlocal uiVol = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\tlocal cW = format("%c", 1);
\tlocal cC = format("%c", 3);
\tlocal cO = format("%c", 4);
\tlocal cG = format("%c", 5);
\tlocal stCol = function(v, cn)
\t{
\t\tif (v) return cG + (cn ? "开" : "ON") + cW;
\t\treturn cO + (cn ? "关" : "OFF") + cW;
\t};
\tlocal volCol = function(v, cn)
\t{
\t\tlocal lbl = ::AAA_DmgHud.FormatVolLabel(v, cn ? "cn" : "en");
\t\treturn ((v > 0) ? cG : cO) + lbl + cW;
\t};
\tif (lang == "cn")
\t{
\t\tlocal hmS = hasHm ? stCol(rt.AAA_Hitmarker.CFG.enabled, true) : (cO + "未加载" + cW);
\t\tlocal hdr = (notice != "")
\t\t\t? (cO + "[伤害HUD] " + cW + notice)
\t\t\t: (cO + "[伤害HUD] " + cW + "输入 " + cO + "!dh 编号" + cW + " 切换 (例: !dh 1)");
\t\tClientPrint(p, 3, hdr);
\t\tClientPrint(p, 3, format("%s飘字 | %s1.%s开关:%s  %s2.%s内容:%s  %s3.%s目标:%s  %s16.%s透明:%s",
\t\t\tcC,
\t\t\tcO, cW, stCol(self.CFG.enabled, true),
\t\t\tcO, cW, self.GetPopupModeLabel(self.CFG.popup_mode, "cn"),
\t\t\tcO, cW, self.GetDmgTargetLabel("cn"),
\t\t\tcO, cW, self.GetDmgAlphaShortLabel(self.CFG.dmg_alpha, "cn")));
\t\tlocal hpM = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
\t\tlocal hpColCn = ((hpM != "off") ? cG : cO) + self.GetHpRingLabel(hpM, "cn") + cW;
\t\tClientPrint(p, 3, format("%s外观 | %s4.%s血环:%s  %s5.%s描边:%s  %s6.%s字号:%s  %s15.%s样式:%s  %s17.%s速度:%s",
\t\t\tcC,
\t\t\tcO, cW, hpColCn,
\t\t\tcO, cW, self.GetOutlineLabel(self.GetStyle(), "cn"),
\t\t\tcO, cW, self.GetSizeLabel(self.CFG.size_bias, "cn"),
\t\t\tcO, cW, self.GetDmgAnimLabel(self.CFG.dmg_anim, "cn"),
\t\t\tcO, cW, self.GetDmgSpeedShortLabel(self.CFG.dmg_speed, "cn")));
\t\tlocal hudLblCn = self._autoYieldHud ? (cO + "让位" + cW) : stCol(self.CFG.hud_enabled, true);
\t\tClientPrint(p, 3, format("%s计数 | %s7.%s计数栏:%s  %s8.%s位置:%s  %s9.%s大小:%s  %s0.%s清零",
\t\t\tcC,
\t\t\tcO, cW, hudLblCn,
\t\t\tcO, cW, self.GetPosLabel(self.CFG.hud_pos, "cn"),
\t\t\tcO, cW, self.NormalizeHudScale(self.CFG.hud_scale),
\t\t\tcO, cW));
\t\tClientPrint(p, 3, format("%s打击 | %s10.%s打击X:%s  %s11.%s打击音:%s  %s12.%s火烧:%s",
\t\t\tcC,
\t\t\tcO, cW, hmS,
\t\t\tcO, cW, volCol(hmVol, true),
\t\t\tcO, cW, stCol(fireOn, true)));
\t\tClientPrint(p, 3, format("%s系统 | %s13.%s菜单音:%s  %s14.%sLanguage/语言:中文  %s重置:%s!dh reset",
\t\t\tcC,
\t\t\tcO, cW, volCol(uiVol, true),
\t\t\tcO, cW,
\t\t\tcO, cW));
\t\treturn;
\t}
\tlocal hmOn = hasHm ? stCol(rt.AAA_Hitmarker.CFG.enabled, false) : (cO + "N/A" + cW);
\tlocal hdrEn = (notice != "")
\t\t? (cO + "[DmgHUD] " + cW + notice)
\t\t: (cO + "[DmgHUD] " + cW + "Type " + cO + "!dh #" + cW + " to toggle (e.g. !dh 1)");
\tClientPrint(p, 3, hdrEn);
\tClientPrint(p, 3, format("%s3D   | %s1.%sDmg:%s  %s2.%sMode:%s  %s3.%sTarget:%s  %s16.%sAlpha:%s",
\t\tcC,
\t\tcO, cW, stCol(self.CFG.enabled, false),
\t\tcO, cW, self.GetPopupModeLabel(self.CFG.popup_mode, "en"),
\t\tcO, cW, self.GetDmgTargetLabel("en"),
\t\tcO, cW, self.GetDmgAlphaShortLabel(self.CFG.dmg_alpha, "en")));
\tlocal hpMEn = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
\tlocal hpColEn = ((hpMEn != "off") ? cG : cO) + self.GetHpRingLabel(hpMEn, "en") + cW;
\tClientPrint(p, 3, format("%sLook | %s4.%sRing:%s  %s5.%sOut:%s  %s6.%sSize:%s  %s15.%sStyle:%s  %s17.%sSpd:%s",
\t\tcC,
\t\tcO, cW, hpColEn,
\t\tcO, cW, self.GetOutlineLabel(self.GetStyle(), "en"),
\t\tcO, cW, self.GetSizeLabel(self.CFG.size_bias, "en"),
\t\tcO, cW, self.GetDmgAnimLabel(self.CFG.dmg_anim, "en"),
\t\tcO, cW, self.GetDmgSpeedShortLabel(self.CFG.dmg_speed, "en")));
\tlocal hudLblEn = self._autoYieldHud ? (cO + "Yield" + cW) : stCol(self.CFG.hud_enabled, false);
\tClientPrint(p, 3, format("%sHUD  | %s7.%sKillHUD:%s  %s8.%sPos:%s  %s9.%sScale:%s  %s0.%sZero",
\t\tcC,
\t\tcO, cW, hudLblEn,
\t\tcO, cW, self.GetPosLabel(self.CFG.hud_pos, "en"),
\t\tcO, cW, self.NormalizeHudScale(self.CFG.hud_scale),
\t\tcO, cW));
\tClientPrint(p, 3, format("%sHit  | %s10.%sHitX:%s  %s11.%sHitVol:%s  %s12.%sFire:%s",
\t\tcC,
\t\tcO, cW, hmOn,
\t\tcO, cW, volCol(hmVol, false),
\t\tcO, cW, stCol(fireOn, false)));
\tClientPrint(p, 3, format("%sSys  | %s13.%sUIVol:%s  %s14.%sLang/语言:EN  %sReset:%s!dh reset",
\t\tcC,
\t\tcO, cW, volCol(uiVol, false),
\t\tcO, cW,
\t\tcO, cW));
};

::AAA_DmgHud.ResolveUiSfxPath <- function(kind = "nav", volOverride = null)
{
\tlocal self = ::AAA_DmgHud;
\tlocal v = self.NormalizeAudioVol((volOverride != null) ? volOverride : self.CFG.ui_vol, 50);
\tif (v <= 0) return null;
\tlocal sub = (v == 100) ? "" : ("v" + v + "/");
\tlocal fn = (kind in self.UI_SFX_FILES) ? self.UI_SFX_FILES[kind] : self.UI_SFX_FILES.nav;
\treturn "ui/aaa_dmg_hud/" + sub + fn;
};

::AAA_DmgHud.PrecacheUiSfx <- function(volOverride = null)
{
\tlocal self = ::AAA_DmgHud;
\tlocal v = self.NormalizeAudioVol((volOverride != null) ? volOverride : self.CFG.ui_vol, 50);
\tif (v <= 0) return;
\tlocal vKey = "" + v;
\tif ((vKey in self._uiSfxPrecachedVols) && self._uiSfxPrecachedVols[vKey]) return;
\tforeach (k, _ in self.UI_SFX_FILES)
\t{
\t\tlocal snd = self.ResolveUiSfxPath(k, v);
\t\tif (snd == null) continue;
\t\ttry
\t\t{
\t\t\tif (!IsSoundPrecached(snd)) PrecacheSound(snd);
\t\t}
\t\tcatch (e)
\t\t{
\t\t\ttry { PrecacheSound(snd); } catch (e2) {}
\t\t}
\t}
\tself._uiSfxPrecachedVols[vKey] <- true;
\tself._uiSfxPrecached = true;
};

::AAA_DmgHud.PlayUiSfx <- function(p, kind = "nav")
{
\tlocal self = ::AAA_DmgHud;
\tif (kind == "none" || kind == "") return;
\tif (kind == "hm_preview")
\t{
\t\tlocal hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
\t\tif (hv <= 0) return;
\t\tlocal rt = getroottable();
\t\tself.EnsureHitmarkerLoaded();
\t\tif (("AAA_Hitmarker" in rt) && ("BuildPlayCmd" in rt.AAA_Hitmarker))
\t\t{
\t\t\tlocal playCmd = rt.AAA_Hitmarker.BuildPlayCmd("body", hv);
\t\t\tif (playCmd != "") self.SendClientCmd(p, playCmd, 0.0);
\t\t\treturn;
\t\t}
\t\tkind = "on";
\t}
\tlocal uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\tif (uv <= 0) return;
\tlocal effKind = (kind == "ui_preview") ? "tick" : kind;
\tself.PrecacheUiSfx(uv);
\tlocal snd = self.ResolveUiSfxPath(effKind, uv);
\tif (snd != null) self.SendClientCmd(p, "playgamesound " + snd + ";", 0.0);
};

::AAA_DmgHud.ApplyMenuAction <- function(p, choice, lang = "cn")
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();
\tlocal st = self.GetPlayerState(p);
\tlocal isCn = (lang == "cn");
\tlocal cW = format("%c", 1);
\tlocal cO = format("%c", 4);
\tlocal cG = format("%c", 5);
\tlocal onOff = function(v, cn)
\t{
\t\tif (v) return cG + (cn ? "开" : "ON") + cW;
\t\treturn cO + (cn ? "关" : "OFF") + cW;
\t};
\tlocal notice = "";
\tself._lastUiSfx = "nav";
\tif (choice == "1")
\t{
\t\tself.CFG.enabled = !self.CFG.enabled;
\t\tself._lastUiSfx = self.CFG.enabled ? "on" : "off";
\t\tif (!self.CFG.enabled)
\t\t{
\t\t\tlocal now = Time();
\t\t\tforeach (pPop in self._activePopups)
\t\t\t{
\t\t\t\tforeach (item in pPop.items) self.HideSlot(item.slot, now);
\t\t\t}
\t\t\tself._activePopups = [];
\t\t}
\t\telse
\t\t{
\t\t\tself.EnsureWarmPool(16, 6);
\t\t}
\t\tnotice = (isCn ? "3D 伤害飘字 -> " : "3D Damage -> ") + onOff(self.CFG.enabled, isCn);
\t}
\telse if (choice == "2")
\t{
\t\t// Cycle: All (1,1) -> SI/Boss Only (0,1) -> Common Only (1,0) -> All (1,1)
\t\tif (self.CFG.show_common_dmg && self.CFG.show_si_dmg)
\t\t{
\t\t\tself.CFG.show_common_dmg = false;
\t\t\tself.CFG.show_si_dmg = true;
\t\t}
\t\telse if (!self.CFG.show_common_dmg && self.CFG.show_si_dmg)
\t\t{
\t\t\tself.CFG.show_common_dmg = true;
\t\t\tself.CFG.show_si_dmg = false;
\t\t}
\t\telse
\t\t{
\t\t\tself.CFG.show_common_dmg = true;
\t\t\tself.CFG.show_si_dmg = true;
\t\t}
\t\tself._lastUiSfx = "tick";
\t\tnotice = (isCn ? "飘字目标 -> " : "Dmg Targets -> ") + self.GetDmgTargetLabel(lang);
\t}
\telse if (choice == "3" || choice == "hp_fade" || choice == "hp_instant" || choice == "hp_off")
\t{
\t\tlocal curH = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
\t\tlocal nxtH = "fade";
\t\tif (choice == "hp_fade") nxtH = "fade";
\t\telse if (choice == "hp_instant") nxtH = "instant";
\t\telse if (choice == "hp_off") nxtH = "off";
\t\telse nxtH = (curH == "fade") ? "instant" : ((curH == "instant") ? "off" : "fade");
\t\tself.CFG.hp_ring_mode = nxtH;
\t\tself.CFG.show_target_hp = (nxtH != "off");
\t\tif (nxtH == "off") self.RetirePopupTag(p.GetEntityIndex(), "hp");
\t\tself._lastUiSfx = (nxtH == "off") ? "off" : ((curH == "off") ? "on" : "tick");
\t\tlocal lblH = ((nxtH != "off") ? cG : cO) + self.GetHpRingLabel(nxtH, lang) + cW;
\t\tlocal extraH = "";
\t\tif (nxtH == "instant") extraH = isCn ? " (击杀瞬间消失)" : " (Clear on Kill)";
\t\tnotice = (isCn ? "特感/Boss 血环 -> " : "HP Ring -> ") + lblH + extraH;
\t}
\telse if (choice == "4")
\t{
\t\tlocal effHud = self.CFG.hud_enabled && !self._autoYieldHud;
\t\tif (!effHud)
\t\t{
\t\t\tself.CFG.hud_enabled = true;
\t\t\tself._autoYieldHud = false;
\t\t\tself._userForcedHud = true;
\t\t\tif (self._extHasKillConflict) self.CFG.hud_force = true;
\t\t}
\t\telse
\t\t{
\t\t\tself.CFG.hud_enabled = false;
\t\t\tself._autoYieldHud = false;
\t\t\tself._userForcedHud = false;
\t\t\tself.CFG.hud_force = false;
\t\t}
\t\tself._lastUiSfx = self.CFG.hud_enabled ? "on" : "off";
\t\tself.UpdateScriptedHud(true);
\t\tif (self._extHasKillConflict)
\t\t{
\t\t\tnotice = self.CFG.hud_enabled
\t\t\t\t? (isCn ? "底部三色计数栏 -> " + onOff(true, true) + " (已覆盖外部 HUD 并永久保存，再次关闭可随时切回)" : "Bottom Kill HUD -> " + onOff(true, false) + " (saved override over external HUD; toggle OFF to restore)")
\t\t\t\t: (isCn ? "底部三色计数栏 -> " + onOff(false, true) + " (已自动切回外部 HUD 并永久保存)" : "Bottom Kill HUD -> " + onOff(false, false) + " (restored external HUD & saved)");
\t\t}
\t\telse
\t\t{
\t\t\tnotice = (isCn ? "底部三色计数栏 -> " : "Bottom Kill HUD -> ") + onOff(self.CFG.hud_enabled, isCn);
\t\t}
\t}
\telse if (choice == "5")
\t{
\t\tlocal cur = self.GetStyle();
\t\tlocal nxt = (cur == "light") ? "bold" : ((cur == "bold") ? "none" : "light");
\t\tself.CFG.outline = nxt;
\t\tself.PrecacheStyleAssets(nxt);
\t\tnotice = (isCn ? "描边风格 -> " : "Outline -> ") + self.GetOutlineLabel(nxt, lang);
\t}
\telse if (choice == "outline_light" || choice == "outline_bold" || choice == "outline_none")
\t{
\t\tlocal nxt = choice.slice(8);
\t\tself.CFG.outline = nxt;
\t\tself.PrecacheStyleAssets(nxt);
\t\tnotice = (isCn ? "描边风格 -> " : "Outline -> ") + self.GetOutlineLabel(nxt, lang);
\t}
\telse if (choice == "6")
\t{
\t\tself.CFG.size_bias = (self.CFG.size_bias < 0) ? 0 : ((self.CFG.size_bias == 0) ? 1 : -1);
\t\tnotice = (isCn ? "飘字字号 -> " : "Text Size -> ") + self.GetSizeLabel(self.CFG.size_bias, lang);
\t}
\telse if (choice == "dmg_anim" || choice == "anim" || choice == "style" || choice == "anim_arc" || choice == "anim_apex")
\t{
\t\tlocal curA = self.NormalizeDmgAnim(self.CFG.dmg_anim);
\t\tlocal nxtA = "arc";
\t\tif (choice == "anim_arc") nxtA = "arc";
\t\telse if (choice == "anim_apex") nxtA = "apex";
\t\telse nxtA = (curA == "arc") ? "apex" : "arc";
\t\tself.CFG.dmg_anim = nxtA;
\t\tself._lastUiSfx = "tick";
\t\tnotice = (isCn ? "飘字样式 -> " : "Popup Style -> ") + self.GetDmgAnimLabel(nxtA, lang);
\t}
\telse if (choice == "dmg_alpha" || choice == "alpha" || choice == "opacity" || choice == "alpha_auto" || choice == "alpha_100" || choice == "alpha_75" || choice == "alpha_50")
\t{
\t\tlocal curAl = self.NormalizeDmgAlpha(self.CFG.dmg_alpha);
\t\tlocal nxtAl = "auto";
\t\tif (choice == "alpha_auto") nxtAl = "auto";
\t\telse if (choice == "alpha_100") nxtAl = "100";
\t\telse if (choice == "alpha_75") nxtAl = "75";
\t\telse if (choice == "alpha_50") nxtAl = "50";
\t\telse nxtAl = (curAl == "auto") ? "100" : ((curAl == "100") ? "75" : ((curAl == "75") ? "50" : "auto"));
\t\tself.CFG.dmg_alpha = nxtAl;
\t\tself._lastUiSfx = "tick";
\t\tnotice = (isCn ? "飘字不透明度 -> " : "Popup Opacity -> ") + self.GetDmgAlphaLabel(nxtAl, lang);
\t}
\telse if (choice == "dmg_speed" || choice == "speed" || choice == "spd" || choice == "speed_normal" || choice == "speed_fast" || choice == "speed_slow")
\t{
\t\tlocal curSp = self.NormalizeDmgSpeed(self.CFG.dmg_speed);
\t\tlocal nxtSp = "normal";
\t\tif (choice == "speed_normal") nxtSp = "normal";
\t\telse if (choice == "speed_fast") nxtSp = "fast";
\t\telse if (choice == "speed_slow") nxtSp = "slow";
\t\telse nxtSp = (curSp == "normal") ? "fast" : ((curSp == "fast") ? "slow" : "normal");
\t\tself.CFG.dmg_speed = nxtSp;
\t\tself._lastUiSfx = "tick";
\t\tnotice = (isCn ? "飘字速度 -> " : "Popup Speed -> ") + self.GetDmgSpeedLabel(nxtSp, lang);
\t}
\telse if (choice == "11" || choice == "popup_mode" || choice == "mode" || choice == "content" || choice == "pm_all" || choice == "pm_dmg" || choice == "pm_kill" || choice == "pm_skull" || choice == "toggle_skull")
\t{
\t\tlocal curPm = self.NormalizePopupMode(self.CFG.popup_mode);
\t\tlocal nxtPm = "all";
\t\tif (choice == "pm_all" || choice == "pm_dmg" || choice == "pm_kill" || choice == "pm_skull")
\t\t{
\t\t\tnxtPm = choice.slice(3);
\t\t}
\t\telse if (choice == "toggle_skull")
\t\t{
\t\t\tnxtPm = (curPm == "skull") ? "all" : "skull";
\t\t}
\t\telse
\t\t{
\t\t\tnxtPm = (curPm == "all") ? "dmg" : ((curPm == "dmg") ? "kill" : ((curPm == "kill") ? "skull" : "all"));
\t\t}
\t\tself.CFG.popup_mode = nxtPm;
\t\tself._lastUiSfx = "tick";
\t\tnotice = (isCn ? "3D 飘字内容 -> " : "3D Content -> ") + self.GetPopupModeLabel(nxtPm, lang);
\t}
\telse if (choice == "7")
\t{
\t\tlocal order = ["bot", "low", "top", "tr", "tl"];
\t\tlocal idx = 0;
\t\tfor (local i = 0; i < order.len(); i += 1)
\t\t{
\t\t\tif (order[i] == self.CFG.hud_pos) { idx = (i + 1) % order.len(); break; }
\t\t}
\t\tself.CFG.hud_pos = order[idx];
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself.UpdateScriptedHud(true);
\t\tnotice = (isCn ? "计数栏位置 -> " : "HUD Position -> ") + self.GetPosLabel(self.CFG.hud_pos, lang);
\t}
\telse if (choice == "pos_bot" || choice == "pos_low" || choice == "pos_top" || choice == "pos_tr" || choice == "pos_tl")
\t{
\t\tself.CFG.hud_pos = choice.slice(4);
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself.UpdateScriptedHud(true);
\t\tnotice = (isCn ? "计数栏位置 -> " : "HUD Position -> ") + self.GetPosLabel(self.CFG.hud_pos, lang);
\t}
\telse if (choice == "8")
\t{
\t\tlocal curS = self.NormalizeHudScale(self.CFG.hud_scale);
\t\tlocal nxtS = "1080p";
\t\tif (curS == "720p") nxtS = "1080p";
\t\telse if (curS == "1080p") nxtS = "2k";
\t\telse if (curS == "2k") nxtS = "4k";
\t\telse nxtS = "720p";
\t\tself.CFG.hud_scale = nxtS;
\t\tself.UpdateScriptedHud(true);
\t\tnotice = (isCn ? "计数栏大小 -> " : "HUD Scale -> ") + nxtS;
\t}
\telse if (choice == "scale_720p" || choice == "scale_1080p" || choice == "scale_2k" || choice == "scale_4k")
\t{
\t\tself.CFG.hud_scale = choice.slice(6);
\t\tself.UpdateScriptedHud(true);
\t\tnotice = (isCn ? "计数栏大小 -> " : "HUD Scale -> ") + self.CFG.hud_scale;
\t}
\telse if (choice == "hud_default")
\t{
\t\tself.CFG.hud_pos = "bot";
\t\tself.CFG.hud_scale = "1080p";
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself._lastUiSfx = "reset";
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "计数栏已恢复默认 (中下 / 1080p / 偏移归零)" : "HUD layout reset to default (Bottom / 1080p / 0,0)";
\t}
\telse if (choice == "nudge_u" || choice == "up" || choice == "u" || choice == "nudge_d" || choice == "down" || choice == "d" || choice == "nudge_l" || choice == "left" || choice == "l" || choice == "nudge_r" || choice == "right" || choice == "r")
\t{
\t\tlocal step = self.NormalizeHudStep(self.CFG.hud_step);
\t\tif (choice == "nudge_u" || choice == "up" || choice == "u") self.CFG.hud_off_y -= step;
\t\telse if (choice == "nudge_d" || choice == "down" || choice == "d") self.CFG.hud_off_y += step;
\t\telse if (choice == "nudge_l" || choice == "left" || choice == "l") self.CFG.hud_off_x -= step;
\t\telse self.CFG.hud_off_x += step;
\t\tif (self.CFG.hud_off_x < -960) self.CFG.hud_off_x = -960;
\t\tif (self.CFG.hud_off_x > 960) self.CFG.hud_off_x = 960;
\t\tif (self.CFG.hud_off_y < -540) self.CFG.hud_off_y = -540;
\t\tif (self.CFG.hud_off_y > 540) self.CFG.hud_off_y = 540;
\t\tself._lastUiSfx = "tick";
\t\tself.UpdateScriptedHud(true);
\t\tlocal sx = (self.CFG.hud_off_x > 0) ? ("+" + self.CFG.hud_off_x) : ("" + self.CFG.hud_off_x);
\t\tlocal sy = (self.CFG.hud_off_y > 0) ? ("+" + self.CFG.hud_off_y) : ("" + self.CFG.hud_off_y);
\t\tnotice = isCn
\t\t\t? format("计数栏微调 -> X:%spx  Y:%spx  (幅度:%dpx)", sx, sy, step)
\t\t\t: format("HUD Offset -> X:%spx  Y:%spx  (Step:%dpx)", sx, sy, step);
\t}
\telse if (choice == "nudge_step" || choice == "step")
\t{
\t\tlocal steps = [2, 4, 6, 8, 10, 20];
\t\tlocal curStep = self.NormalizeHudStep(self.CFG.hud_step);
\t\tlocal nxtIdx = 0;
\t\tfor (local si = 0; si < steps.len(); si += 1)
\t\t{
\t\t\tif (steps[si] == curStep) { nxtIdx = (si + 1) % steps.len(); break; }
\t\t}
\t\tself.CFG.hud_step = steps[nxtIdx];
\t\tself._lastUiSfx = "tick";
\t\tnotice = isCn
\t\t\t? format("位置微调幅度 -> %dpx", self.CFG.hud_step)
\t\t\t: format("Nudge Step -> %dpx", self.CFG.hud_step);
\t}
\telse if (choice == "nudge_reset" || choice == "zero")
\t{
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself._lastUiSfx = "reset";
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "计数栏微调偏移已归零 (0, 0)" : "HUD offset reset to (0, 0)";
\t}
\telse if (choice == "9")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tif (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
\t\t{
\t\t\tlocal hm = rt.AAA_Hitmarker;
\t\t\thm.CFG.enabled = !hm.CFG.enabled;
\t\t\tself.CFG.hm_enabled = hm.CFG.enabled;
\t\t\tself._lastUiSfx = hm.CFG.enabled ? "on" : "off";
\t\t\tif (!hm.CFG.enabled)
\t\t\t{
\t\t\t\thm._flushScheduled = false;
\t\t\t\thm._clearScheduled = false;
\t\t\t\thm._pendingPlayer = null;
\t\t\t\thm._pendingTier = 0;
\t\t\t\thm._pendingHeadshot = false;
\t\t\t\thm._pendingSiKill = false;
\t\t\t\thm.SendClientCmd(p, "name2 " + hm._markerCount + ";", 0.0);
\t\t\t}
\t\t\tself.UpdateScriptedHud(true);
\t\t\tnotice = (isCn ? "准星打击反馈 X -> " : "Hitmarker X -> ") + onOff(hm.CFG.enabled, isCn);
\t\t}
\t\telse
\t\t{
\t\t\tnotice = isCn ? "打击反馈模块未加载" : "Hitmarker module not loaded";
\t\t}
\t}
\telse if (choice == "13" || choice == "hmvol" || choice == "hmvol_0" || choice == "hmvol_25" || choice == "hmvol_50" || choice == "hmvol_75" || choice == "hmvol_100")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tlocal nxtV = (choice == "13" || choice == "hmvol") ? self.NextAudioVol(self.CFG.hm_vol, 50) : self.NormalizeAudioVol(choice.slice(6), 50);
\t\tself.CFG.hm_vol = nxtV;
\t\tself.CFG.hm_sound = (nxtV > 0);
\t\tself.ApplyHitmarkerPrefs();
\t\tself._lastUiSfx = (nxtV > 0) ? "hm_preview" : "none";
\t\tnotice = (isCn ? "打击音效音量 -> " : "Hitmarker Volume -> ") + self.FormatVolLabel(nxtV, lang);
\t}
\telse if (choice == "hmsfx" || choice == "sfx" || choice == "sound")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tlocal curV = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
\t\tlocal nxtV = (curV > 0) ? 0 : 50;
\t\tself.CFG.hm_vol = nxtV;
\t\tself.CFG.hm_sound = (nxtV > 0);
\t\tself.ApplyHitmarkerPrefs();
\t\tself._lastUiSfx = (nxtV > 0) ? "hm_preview" : "none";
\t\tnotice = (isCn ? "打击音效音量 -> " : "Hitmarker Volume -> ") + self.FormatVolLabel(nxtV, lang);
\t}
\telse if (choice == "14" || choice == "16" || choice == "uivol" || choice == "menuvol" || choice == "uivol_0" || choice == "uivol_25" || choice == "uivol_50" || choice == "uivol_75" || choice == "uivol_100")
\t{
\t\tlocal nxtUv = (choice == "14" || choice == "16" || choice == "uivol" || choice == "menuvol") ? self.NextAudioVol(self.CFG.ui_vol, 50) : self.NormalizeAudioVol(choice.slice(6), 50);
\t\tself.CFG.ui_vol = nxtUv;
\t\tself.CFG.ui_sfx = (nxtUv > 0);
\t\tself._lastUiSfx = (nxtUv > 0) ? "ui_preview" : "none";
\t\tnotice = (isCn ? "菜单按键音量 -> " : "Menu UI Volume -> ") + self.FormatVolLabel(nxtUv, lang);
\t}
\telse if (choice == "15" || choice == "uisfx" || choice == "menusfx")
\t{
\t\tlocal curUv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\t\tlocal nxtUv = (curUv > 0) ? 0 : 50;
\t\tself.CFG.ui_vol = nxtUv;
\t\tself.CFG.ui_sfx = (nxtUv > 0);
\t\tself._lastUiSfx = (nxtUv > 0) ? "ui_preview" : "none";
\t\tnotice = (isCn ? "菜单按键音量 -> " : "Menu UI Volume -> ") + self.FormatVolLabel(nxtUv, lang);
\t}
\telse if (choice == "audio_default")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.CFG.hm_vol = 50;
\t\tself.CFG.hm_sound = true;
\t\tself.CFG.ui_vol = 50;
\t\tself.CFG.ui_sfx = true;
\t\tself.ApplyHitmarkerPrefs();
\t\tself._lastUiSfx = "reset";
\t\tnotice = isCn ? "音效与音量已恢复默认 (打击 50% / 菜单 50%)" : "Audio & Volume reset to default (Hit 50% / Menu 50%)";
\t}
\telse if (choice == "10")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tlocal hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
\t\tlocal curOn = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot));
\t\tlocal nextIgnore = curOn;
\t\tself.CFG.ignore_fire_dot = nextIgnore;
\t\tif (hasHm) rt.AAA_Hitmarker.CFG.ignore_fire_dot = nextIgnore;
\t\tself._lastUiSfx = (!nextIgnore) ? "on" : "off";
\t\tnotice = (isCn ? "燃烧瓶火烧反馈 -> " : "Fire DOT Feedback -> ") + onOff(!nextIgnore, isCn);
\t}
\telse if (choice == "dmg_default")
\t{
\t\tself.CFG.enabled = true;
\t\tself.CFG.popup_mode = "all";
\t\tself.CFG.dmg_anim = "apex";
\t\tself.CFG.dmg_alpha = "auto";
\t\tself.CFG.dmg_speed = "normal";
\t\tself.CFG.show_common_dmg = true;
\t\tself.CFG.show_si_dmg = true;
\t\tself.CFG.show_target_hp = true;
\t\tself.CFG.hp_ring_mode = "fade";
\t\tself.CFG.outline = "light";
\t\tself.CFG.size_bias = 0;
\t\tself._lastUiSfx = "reset";
\t\tself.PrecacheStyleAssets("light");
\t\tself.EnsureWarmPool(16, 4);
\t\tnotice = isCn ? "3D 伤害飘字已全部恢复默认 (开 / 伤害+骷髅 / 累计混合 / 自动透明 / 标准速度 / 血环渐出 / 轻描边 / 中)" : "3D Damage settings reset to default";
\t}
\telse if (choice == "hit_default")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.CFG.hm_enabled = true;
\t\tself.CFG.hm_vol = 50;
\t\tself.CFG.hm_sound = true;
\t\tself.CFG.ignore_fire_dot = false;
\t\tself.ApplyHitmarkerPrefs();
\t\tself._lastUiSfx = "reset";
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "准星打击与音效已恢复默认 (打击X开 / 音量50% / 火烧开)" : "Hitmarker & SFX reset to default (X ON / 50% / Fire ON)";
\t}
\telse if (choice == "all_default")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.CFG.enabled = true;
\t\tself.CFG.popup_mode = "all";
\t\tself.CFG.dmg_anim = "apex";
\t\tself.CFG.dmg_alpha = "auto";
\t\tself.CFG.dmg_speed = "normal";
\t\tself.CFG.show_common_dmg = true;
\t\tself.CFG.show_si_dmg = true;
\t\tself.CFG.show_target_hp = true;
\t\tself.CFG.hp_ring_mode = "fade";
\t\tself.CFG.outline = "light";
\t\tself.CFG.size_bias = 0;
\t\tself.CFG.hud_enabled = true;
\t\tself.CFG.hud_force = false;
\t\tself._autoYieldHud = false;
\t\tself._userForcedHud = true;
\t\tself.CFG.hud_pos = "bot";
\t\tself.CFG.hud_scale = "1080p";
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself.CFG.hud_step = 6;
\t\tself.CFG.ignore_fire_dot = false;
\t\tself.CFG.hm_enabled = true;
\t\tself.CFG.hm_sound = true;
\t\tself.CFG.hm_vol = 50;
\t\tself.CFG.ui_sfx = true;
\t\tself.CFG.ui_vol = 50;
\t\tself.ApplyHitmarkerPrefs();
\t\tself.PrecacheStyleAssets("light");
\t\tself._lastUiSfx = "reset";
\t\tself.EnsureWarmPool(16, 6);
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "全部设置已恢复默认 (已保留当前语言)" : "All settings reset to default (language preserved)";
\t}
\telse if (choice == "text_default")
\t{
\t\tself.CFG.outline = "light";
\t\tself.CFG.size_bias = 0;
\t\tself.CFG.popup_mode = "all";
\t\tself.CFG.dmg_anim = "apex";
\t\tself.CFG.dmg_alpha = "auto";
\t\tself.CFG.dmg_speed = "normal";
\t\tself._lastUiSfx = "reset";
\t\tself.PrecacheStyleAssets("light");
\t\tnotice = isCn ? "飘字样式已恢复默认 (累计混合 / 自动透明 / 标准速度 / 轻描边 / 中 / 伤害+骷髅)" : "Floating text style reset to default (Hybrid / Auto Opacity / Normal Speed / Light / Medium / Dmg+Skulls)";
\t}
\telse if (choice == "style_default")
\t{
\t\tself.CFG.outline = "light";
\t\tself.CFG.size_bias = 0;
\t\tself.CFG.popup_mode = "all";
\t\tself.CFG.dmg_anim = "apex";
\t\tself.CFG.dmg_alpha = "auto";
\t\tself.CFG.dmg_speed = "normal";
\t\tself.CFG.hud_pos = "bot";
\t\tself.CFG.hud_scale = "1080p";
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself._lastUiSfx = "reset";
\t\tself.PrecacheStyleAssets("light");
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "外观与布局已全部恢复默认" : "All style & HUD layout settings reset to default";
\t}
\telse if (choice == "core_default")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.CFG.enabled = true;
\t\tself.CFG.hud_enabled = true;
\t\tself.CFG.hud_force = false;
\t\tself._autoYieldHud = false;
\t\tself._userForcedHud = true;
\t\tself.CFG.hm_enabled = true;
\t\tif (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
\t\t{
\t\t\trt.AAA_Hitmarker.CFG.enabled = true;
\t\t}
\t\tself._lastUiSfx = "reset";
\t\tself.EnsureWarmPool(16, 6);
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "核心开关已恢复默认 (飘字 / 计数栏 / 打击反馈 全开)" : "Core toggles reset to default (All ON)";
\t}
\telse if (choice == "detail_default")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.CFG.show_common_dmg = true;
\t\tself.CFG.show_si_dmg = true;
\t\tself.CFG.show_target_hp = true;
\t\tself.CFG.hp_ring_mode = "fade";
\t\tself.CFG.ignore_fire_dot = false;
\t\tif (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
\t\t{
\t\t\trt.AAA_Hitmarker.CFG.ignore_fire_dot = false;
\t\t}
\t\tself._lastUiSfx = "reset";
\t\tnotice = isCn ? "细节开关已恢复默认 (飘字目标:全部 / 血环 / 火烧 全开)" : "Detail toggles reset to default (Targets:All / HP Ring / Fire ON)";
\t}
\telse if (choice == "toggles_default")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.CFG.enabled = true;
\t\tself.CFG.show_common_dmg = true;
\t\tself.CFG.show_si_dmg = true;
\t\tself.CFG.show_target_hp = true;
\t\tself.CFG.hp_ring_mode = "fade";
\t\tself.CFG.hud_enabled = true;
\t\tself.CFG.hud_force = false;
\t\tself._autoYieldHud = false;
\t\tself._userForcedHud = true;
\t\tself.CFG.ignore_fire_dot = false;
\t\tself.CFG.hm_enabled = true;
\t\tself.CFG.hm_sound = true;
\t\tself.CFG.hm_vol = 50;
\t\tself.CFG.ui_sfx = true;
\t\tself.CFG.ui_vol = 50;
\t\tself.ApplyHitmarkerPrefs();
\t\tself._lastUiSfx = "reset";
\t\tself.EnsureWarmPool(16, 6);
\t\tself.UpdateScriptedHud(true);
\t\tnotice = isCn ? "全部功能开关与音量已恢复默认 (全开 / 50%)" : "All toggles & volumes reset to default (All ON / 50%)";
\t}
\telse if (choice == "status")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tlocal hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
\t\tlocal fireOn = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot));
\t\tlocal hmVol = self.NormalizeAudioVol((hasHm && ("sound_volume" in rt.AAA_Hitmarker.CFG)) ? rt.AAA_Hitmarker.CFG.sound_volume : self.CFG.hm_vol, 50);
\t\tif (hasHm && !rt.AAA_Hitmarker.CFG.enable_sound) hmVol = 0;
\t\tif (isCn)
\t\t{
\t\t\tnotice = format("飘字:%s(%s/%s) 血环:%s 计数栏:%s(%s/%s) 描边:%s 字号:%s 打击反馈:%s 打击音量:%s 菜单音量:%s 火烧:%s | 本局击杀:%d",
\t\t\t\tonOff(self.CFG.enabled, true),
\t\t\t\tself.GetPopupModeLabel(self.CFG.popup_mode, "cn"),
\t\t\t\tself.GetDmgAnimLabel(self.CFG.dmg_anim, "cn"),
\t\t\t\tself.GetHpRingLabel(self.CFG.hp_ring_mode, "cn"),
\t\t\t\tonOff(self.CFG.hud_enabled, true),
\t\t\t\tself.GetPosLabel(self.CFG.hud_pos, "cn"),
\t\t\t\tself.NormalizeHudScale(self.CFG.hud_scale),
\t\t\t\tself.GetOutlineLabel(self.GetStyle(), "cn"),
\t\t\t\tself.GetSizeLabel(self.CFG.size_bias, "cn"),
\t\t\t\thasHm ? onOff(rt.AAA_Hitmarker.CFG.enabled, true) : "未加载",
\t\t\t\tself.FormatVolLabel(hmVol, "cn"),
\t\t\t\tself.FormatVolLabel(self.CFG.ui_vol, "cn"),
\t\t\t\tonOff(fireOn, true),
\t\t\t\tst.kills);
\t\t}
\t\telse
\t\t{
\t\t\tnotice = format("Dmg:%s(%s/%s) HP:%s HUD:%s(%s/%s) Out:%s Size:%s HM:%s HitVol:%s UIVol:%s Fire:%s | Kills:%d",
\t\t\t\tonOff(self.CFG.enabled, false),
\t\t\t\tself.GetPopupModeLabel(self.CFG.popup_mode, "en"),
\t\t\t\tself.GetDmgAnimLabel(self.CFG.dmg_anim, "en"),
\t\t\t\tself.GetHpRingLabel(self.CFG.hp_ring_mode, "en"),
\t\t\t\tonOff(self.CFG.hud_enabled, false),
\t\t\t\tself.GetPosLabel(self.CFG.hud_pos, "en"),
\t\t\t\tself.NormalizeHudScale(self.CFG.hud_scale),
\t\t\t\tself.GetOutlineLabel(self.GetStyle(), "en"),
\t\t\t\tself.GetSizeLabel(self.CFG.size_bias, "en"),
\t\t\t\thasHm ? onOff(rt.AAA_Hitmarker.CFG.enabled, false) : "N/A",
\t\t\t\tself.FormatVolLabel(hmVol, "en"),
\t\t\t\tself.FormatVolLabel(self.CFG.ui_vol, "en"),
\t\t\t\tonOff(fireOn, false),
\t\t\t\tst.kills);
\t\t}
\t}
\telse if (choice == "12" || choice == "toggle_lang" || choice == "lang")
\t{
\t\tself.CFG.menu_lang = (self.CFG.menu_lang == "cn") ? "en" : "cn";
\t\tself.CFG.lang_manual = true;
\t\tself._langDetected = true;
\t\tself._menuLang[p.GetEntityIndex()] <- self.CFG.menu_lang;
\t\tnotice = (self.CFG.menu_lang == "cn") ? "已切换为中文菜单 (永久保存)" : "Switched to English menu (saved)";
\t}
\telse if (choice == "0")
\t{
\t\tself.ResetPlayerStats(p);
\t\tself._lastUiSfx = "reset";
\t\tnotice = isCn ? "已清零本局击杀与伤害计数" : "Match kill & damage stats reset";
\t}
\tif (notice != "" && choice != "status" && choice != "0")
\t{
\t\tself.SavePrefsToDisk();
\t}
\treturn notice;
};

::AAA_DmgHud.MapChatMenuChoice <- function(choice)
{
\tif (choice == "1" || choice == "dmg") return "1";
\tif (choice == "2" || choice == "mode" || choice == "content") return "popup_mode";
\tif (choice == "dmgonly" || choice == "noskull" || choice == "damageonly") return "pm_dmg";
\tif (choice == "skull" || choice == "skulls") return "toggle_skull";
\tif (choice == "3" || choice == "target" || choice == "targets") return "2";
\tif (choice == "4" || choice == "hp" || choice == "ring") return "3";
\tif (choice == "5" || choice == "outline") return "5";
\tif (choice == "6" || choice == "size") return "6";
\tif (choice == "7" || choice == "hud") return "4";
\tif (choice == "8" || choice == "pos") return "7";
\tif (choice == "9" || choice == "scale") return "8";
\tif (choice == "0" || choice == "zero" || choice == "clear") return "0";
\tif (choice == "10" || choice == "hm" || choice == "hit" || choice == "hitmarker") return "9";
\tif (choice == "11" || choice == "hmvol" || choice == "vol") return "hmvol";
\tif (choice == "12" || choice == "fire") return "10";
\tif (choice == "13" || choice == "uivol" || choice == "menuvol") return "uivol";
\tif (choice == "14" || choice == "lang" || choice == "toggle_lang") return "toggle_lang";
\tif (choice == "15" || choice == "style" || choice == "anim" || choice == "dmg_anim") return "dmg_anim";
\tif (choice == "arc" || choice == "fountain") return "anim_arc";
\tif (choice == "apex" || choice == "hybrid") return "anim_apex";
\tif (choice == "16" || choice == "alpha" || choice == "opacity" || choice == "dmg_alpha") return "dmg_alpha";
\tif (choice == "alpha_auto" || choice == "alpha_100" || choice == "alpha_75" || choice == "alpha_50") return choice;
\tif (choice == "17" || choice == "speed" || choice == "spd" || choice == "dmg_speed") return "dmg_speed";
\tif (choice == "speed_normal" || choice == "speed_fast" || choice == "speed_slow") return choice;
\tif (choice == "reset" || choice == "default" || choice == "all_default") return "all_default";
\treturn choice;
};

::AAA_DmgHud.HandleMenuChoice <- function(p, choice, lang = "cn")
{
\tlocal self = ::AAA_DmgHud;
\tlocal mapped = self.MapChatMenuChoice(choice);
\tlocal notice = self.ApplyMenuAction(p, mapped, lang);
\tif (notice == "") return false;
\tself.PlayUiSfx(p, self._lastUiSfx);
\tlocal activeLang = (mapped == "toggle_lang") ? self.CFG.menu_lang : lang;
\tself._menuLang[p.GetEntityIndex()] <- activeLang;
\tself.PrintMenu(p, activeLang, notice);
\treturn true;
};

::AAA_DmgHud.PollMenuConvarCommands <- function(now)
{
\tlocal self = ::AAA_DmgHud;
\tlocal anyOpen = false;
\tforeach (_, untilT in self._menuPollUntil)
\t{
\t\tif (untilT > now)
\t\t{
\t\t\tanyOpen = true;
\t\t\tbreak;
\t\t}
\t}
\tlocal minInterval = anyOpen ? 0.03 : 0.25;
\tif ((now - self._lastMenuPoll) < minInterval) return;
\tself._lastMenuPoll = now;

\tlocal p = null;
\twhile ((p = Entities.FindByClassname(p, "player")) != null)
\t{
\t\tif (!self.IsHumanSurvivor(p)) continue;
\t\tlocal eid = p.GetEntityIndex();
\t\tlocal rawVal = "";
\t\ttry { rawVal = Convars.GetClientConvarValue("aaa_dh_cmd", eid); } catch (eCv) { rawVal = ""; }
\t\tlocal trimmed = (rawVal != null && typeof(rawVal) == "string") ? strip(rawVal) : "";
\t\tif (!(eid in self._convarSeenInit))
\t\t{
\t\t\tself._convarSeenInit[eid] <- true;
\t\t\tif (trimmed != "" && trimmed != "_")
\t\t\t{
\t\t\t\tself._convarAckWait[eid] <- { arg = trimmed, until = now + 1.0 };
\t\t\t\tself.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.0);
\t\t\t}
\t\t\tcontinue;
\t\t}
\t\tif (trimmed == "" || trimmed == "_")
\t\t{
\t\t\tif (eid in self._convarAckWait) delete self._convarAckWait[eid];
\t\t\tif (eid in self._lastUccByPlayer) delete self._lastUccByPlayer[eid];
\t\t\tcontinue;
\t\t}
\t\tif (!(trimmed.len() >= 3 && trimmed.slice(0, 3).tolower() == "dh,")) continue;
\t\tif (eid in self._lastUccByPlayer)
\t\t{
\t\t\tlocal u = self._lastUccByPlayer[eid];
\t\t\tif (u.arg == trimmed && (now - u.t) < 2.50)
\t\t\t{
\t\t\t\tcontinue;
\t\t\t}
\t\t}
\t\tif (eid in self._convarAckWait)
\t\t{
\t\t\tlocal w = self._convarAckWait[eid];
\t\t\tif (w.arg == trimmed && now < w.until)
\t\t\t{
\t\t\t\tcontinue;
\t\t\t}
\t\t}
\t\tself._convarAckWait[eid] <- { arg = trimmed, until = now + 0.60 };
\t\tself.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.0);
\t\tself.OnUserCmd(p, trimmed, true);
\t}
};

::AAA_DmgHud.OnUserCmd <- function(player, rawArg, fromConvar = false)
{
\tlocal self = ::AAA_DmgHud;
\tlocal now = Time();
\tlocal pEnt = player;
\tif (pEnt != null)
\t{
\t\ttry { if ("_ent" in pEnt) pEnt = pEnt._ent; } catch (eW1) {}
\t\tif (pEnt == player)
\t\t{
\t\t\ttry { if ("GetBaseEntity" in pEnt) pEnt = pEnt.GetBaseEntity(); } catch (eW2) {}
\t\t}
\t}
\tlocal p = self.IsHumanSurvivor(pEnt) ? pEnt : null;
\tif (p == null)
\t{
\t\ttry { local h = GetListenServerHost(); if (self.IsHumanSurvivor(h)) p = h; } catch (e) {}
\t}
\tif (p == null) return;
\tif (rawArg == self._lastUccArg && (now - self._lastUccTime) < 0.04) return;
\tself._lastUccTime = now;
\tself._lastUccArg = rawArg;
\tlocal eid = p.GetEntityIndex();
\tself._convarSeenInit[eid] <- true;
\tif (!fromConvar)
\t{
\t\tself._lastUccByPlayer[eid] <- { arg = rawArg, t = now };
\t}
\tlocal parts = split(rawArg, ",");
\tif (parts.len() < 2) return;
\tlocal action = strip(parts[1].tolower());
\tif (action == "close")
\t{
\t\tself.PlayUiSfx(p, "off");
\t\tif (!fromConvar) self.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.05);
\t\treturn;
\t}
\tif (action == "open")
\t{
\t\tself.EnsureAutoLanguage(p);
\t\tlocal openLang = self.CFG.menu_lang;
\t\tif (parts.len() >= 3)
\t\t{
\t\t\tlocal reqL = strip(parts[2].tolower());
\t\t\tif (reqL == "cn" || reqL == "en")
\t\t\t{
\t\t\t\topenLang = reqL;
\t\t\t\tlocal changed = (!self.CFG.lang_manual || self.CFG.menu_lang != reqL);
\t\t\t\tself.CFG.menu_lang = reqL;
\t\t\t\tself.CFG.lang_manual = true;
\t\t\t\tself._langDetected = true;
\t\t\t\tif (changed) self.SavePrefsToDisk();
\t\t\t}
\t\t}
\t\tself._menuLang[eid] <- openLang;
\t\tself._menuPollUntil[eid] <- now + 45.0;
\t\tself.EnsureThinker();
\t\tlocal openMenu = self.ResolvePopupMenuName("main", openLang);
\t\tlocal uvOpen = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
\t\tlocal openDelay = fromConvar ? 0.0 : 0.05;
\t\tif (uvOpen > 0)
\t\t{
\t\t\tself.PrecacheUiSfx(uvOpen);
\t\t\tlocal openSnd = self.ResolveUiSfxPath("nav", uvOpen);
\t\t\tself.SendClientCmd(p, "setinfo aaa_dh_cmd _;" + (openSnd != null ? ("playgamesound " + openSnd + ";") : "") + "show_menu " + openMenu + ";", openDelay);
\t\t}
\t\telse
\t\t{
\t\t\tself.SendClientCmd(p, "setinfo aaa_dh_cmd _;show_menu " + openMenu + ";", openDelay);
\t\t}
\t\treturn;
\t}
\tif (action == "page")
\t{
\t\tlocal targetPage = (parts.len() >= 3) ? strip(parts[2].tolower()) : "1";
\t\tlocal pageLang = (parts.len() >= 4 && (strip(parts[3].tolower()) == "cn" || strip(parts[3].tolower()) == "en")) ? strip(parts[3].tolower()) : self.CFG.menu_lang;
\t\tself.PlayUiSfx(p, "nav");
\t\tself.OpenPopupPage(p, targetPage, pageLang, 0.05);
\t\treturn;
\t}
\tlocal reopenTarget = (parts.len() >= 3) ? strip(parts[2]) : "";
\tlocal lang = (parts.len() >= 4 && (strip(parts[3].tolower()) == "cn" || strip(parts[3].tolower()) == "en")) ? strip(parts[3].tolower()) : self.CFG.menu_lang;
\tlocal notice = self.ApplyMenuAction(p, action, lang);
\tlocal outLang = (action == "toggle_lang" || action == "12" || action == "lang") ? self.CFG.menu_lang : lang;
\tif (notice != "")
\t{
\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\tlocal cW = format("%c", 1);
\t\tlocal cO = format("%c", 4);
\t\tClientPrint(p, 3, cO + ((outLang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + cW + notice);
\t}
\tif (reopenTarget != "" && reopenTarget != "none")
\t{
\t\tself.OpenPopupPage(p, reopenTarget, outLang, 0.05);
\t}
\telse if (!fromConvar)
\t{
\t\tself.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.05);
\t}
};

::AAA_DmgHud.HandleUserCmdRaw <- function(player, arg)
{
\tif (arg == null || typeof(arg) != "string") return false;
\tlocal trimmed = strip(arg);
\tif (trimmed.len() >= 3 && trimmed.slice(0, 3).tolower() == "dh,")
\t{
\t\tif ("AAA_DmgHud" in getroottable() && "OnUserCmd" in ::AAA_DmgHud)
\t\t{
\t\t\t::AAA_DmgHud.OnUserCmd(player, trimmed, false);
\t\t\treturn true;
\t\t}
\t}
\treturn false;
};

::AAA_DmgHud.HandleUserCmdVslib <- function(vplayer, argArray, rawArg)
{
\tlocal ent = vplayer;
\tif (vplayer != null)
\t{
\t\t// VSLib.Entity overrides _typeof(), so never gate on typeof(vplayer) == "instance"!
\t\ttry { if ("_ent" in vplayer) ent = vplayer._ent; } catch (e1) {}
\t\tif (ent == vplayer)
\t\t{
\t\t\ttry { if ("GetBaseEntity" in vplayer) ent = vplayer.GetBaseEntity(); } catch (e2) {}
\t\t}
\t}
\t::AAA_DmgHud.HandleUserCmdRaw(ent, rawArg);
};

::AAA_DmgHud.InstallUserCmdHook <- function()
{
\tlocal self = ::AAA_DmgHud;
\tlocal rt = getroottable();

\t// 1) Left 4 Lib / Left 4 Bots 2 (HooksHub): native registration, zero monkey-patching
\tif ("HooksHub" in rt && rt.HooksHub != null && "SetUserConsoleCommand" in rt.HooksHub)
\t{
\t\ttry
\t\t{
\t\t\trt.HooksHub.SetUserConsoleCommand("AAA_DmgHud", self.HandleUserCmdRaw);
\t\t\treturn;
\t\t}
\t\tcatch (eHh) {}
\t}

\t// 2) Aim Down Sight Addon [VScript] (3576501343) / L4D2Lxc_HOOKS:
\t//    Never pollute g_MapScript/g_ModeScript before L4D2Lxc_HOOKS initializes (prevents
\t//    `delete g_ModeScript["UserConsoleCommand"]` delegate crash in L4D2Lxc_HOOKS).
\tlocal hasLxc = ("L4D2Lxc_HOOKS" in rt && typeof(rt.L4D2Lxc_HOOKS) == "table" && "AddHooks" in rt.L4D2Lxc_HOOKS);
\tif (hasLxc)
\t{
\t\ttry { rt.L4D2Lxc_HOOKS.AddHooks("OTH", "cmd", "AAA_DmgHud", self.HandleUserCmdRaw); } catch (eLxc) {}
\t\tif (("Initialized" in rt.L4D2Lxc_HOOKS) && rt.L4D2Lxc_HOOKS.Initialized)
\t\t{
\t\t\treturn;
\t\t}
\t}

\t// 3) VSLib (LinGe Base 2819659703, LinGe All-in-One 2587952986, Admin System):
\t//    Register cleanly into ::VSLib.EasyLogic.OnUserCommand (prevents UserConsoleCommand recursion).
\tif ("VSLib" in rt && typeof(rt.VSLib) == "table" && "EasyLogic" in rt.VSLib && typeof(rt.VSLib.EasyLogic) == "table" && "OnUserCommand" in rt.VSLib.EasyLogic)
\t{
\t\ttry
\t\t{
\t\t\trt.VSLib.EasyLogic.OnUserCommand.AAA_DmgHud <- self.HandleUserCmdVslib;
\t\t\treturn;
\t\t}
\t\tcatch (eVs) {}
\t}

\t// If L4D2Lxc_HOOKS is loaded but still waiting for director_base load #2, stay hands-off
\tif (hasLxc) return;

\t// 4) Universal fallback: wrap ONLY the highest-priority scope, detect brute-force overwrites
\t//    by comparing against our stored wrapper ref, and chain cleanly down g_MapScript -> root table
\t//    so amateur mods defining ::UserConsoleCommand are never shadowed or broken.
\tlocal targetTbl = null;
\tlocal mapTbl = ("DirectorScript" in rt && typeof(rt.DirectorScript) == "table"
\t\t&& "MapScript" in rt.DirectorScript && typeof(rt.DirectorScript.MapScript) == "table")
\t\t? rt.DirectorScript.MapScript
\t\t: null;
\tif ("g_ModeScript" in rt && typeof(rt.g_ModeScript) == "table") targetTbl = rt.g_ModeScript;
\telse if (mapTbl != null) targetTbl = mapTbl;
\telse targetTbl = rt;

\tif (targetTbl.rawin("UserConsoleCommand") && self._ourUccFn != null && targetTbl.rawget("UserConsoleCommand") == self._ourUccFn)
\t{
\t\treturn;
\t}
\tlocal chainedPrev = (targetTbl.rawin("UserConsoleCommand") && typeof(targetTbl.rawget("UserConsoleCommand")) == "function")
\t\t? targetTbl.rawget("UserConsoleCommand")
\t\t: null;
\tif (chainedPrev == self._ourUccFn) chainedPrev = null;
\tlocal wrapperFn = function(player, arg)
\t{
\t\tif ("AAA_DmgHud" in getroottable() && ::AAA_DmgHud.HandleUserCmdRaw(player, arg))
\t\t{
\t\t\treturn;
\t\t}
\t\tif (!("AAA_DmgHud" in getroottable()) || ::AAA_DmgHud._inUccFallback) return;
\t\tlocal selfFn = ::AAA_DmgHud._ourUccFn;
\t\t::AAA_DmgHud._inUccFallback = true;
\t\ttry
\t\t{
\t\t\tif (chainedPrev != null && chainedPrev != selfFn)
\t\t\t{
\t\t\t\tchainedPrev.call(this, player, arg);
\t\t\t}
\t\t\telse
\t\t\t{
\t\t\t\tlocal rtNow = getroottable();
\t\t\t\tlocal msNow = ("DirectorScript" in rtNow && typeof(rtNow.DirectorScript) == "table"
\t\t\t\t\t&& "MapScript" in rtNow.DirectorScript && typeof(rtNow.DirectorScript.MapScript) == "table")
\t\t\t\t\t? rtNow.DirectorScript.MapScript
\t\t\t\t\t: null;
\t\t\t\tlocal lowerFn = null;
\t\t\t\tlocal lowerEnv = this;
\t\t\t\tif (msNow != null && msNow != targetTbl && msNow.rawin("UserConsoleCommand"))
\t\t\t\t{
\t\t\t\t\tlocal candMs = msNow.rawget("UserConsoleCommand");
\t\t\t\t\tif (typeof(candMs) == "function" && candMs != selfFn) { lowerFn = candMs; lowerEnv = msNow; }
\t\t\t\t}
\t\t\t\tif (lowerFn == null && rtNow != targetTbl && rtNow.rawin("UserConsoleCommand"))
\t\t\t\t{
\t\t\t\t\tlocal candRt = rtNow.rawget("UserConsoleCommand");
\t\t\t\t\tif (typeof(candRt) == "function" && candRt != selfFn) { lowerFn = candRt; lowerEnv = rtNow; }
\t\t\t\t}
\t\t\t\tif (lowerFn != null) lowerFn.call(lowerEnv, player, arg);
\t\t\t}
\t\t}
\t\tcatch (ePrev) {}
\t\t::AAA_DmgHud._inUccFallback = false;
\t};
\tself._ourUccFn = wrapperFn;
\ttargetTbl.UserConsoleCommand <- wrapperFn;
};

::AAA_DmgHud.OnGameEvent_player_say <- function(params)
{
\tlocal self = ::AAA_DmgHud;
\tif (!("userid" in params) || !("text" in params)) return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tif (!self.IsHumanSurvivor(p)) return;
\tlocal txt = strip(params.text.tolower());
\tlocal eid = p.GetEntityIndex();
\tlocal st = self.GetPlayerState(p);

\tif (txt == "!dmghud" || txt == "!dh")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.InstallUserCmdHook();
\t\tself.EnsureAutoLanguage(p);
\t\tlocal openLang = self.CFG.menu_lang;
\t\tself._menuLang[eid] <- openLang;
\t\tself.PlayUiSfx(p, "nav");
\t\tself.OpenPopupPage(p, "main", openLang, 0.0);
\t\tself.PrintMenu(p, openLang, "");
\t\treturn;
\t}
\tif (txt == "!dmghud cn" || txt == "!dmghud zh" || txt == "!dh cn" || txt == "!dh zh" || txt == "!dhcn" || txt == "!伤害" || txt == "!设置" || txt == "!cndmghud" || txt == "!chdmghud")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.InstallUserCmdHook();
\t\tlocal changedCn = (!self.CFG.lang_manual || self.CFG.menu_lang != "cn");
\t\tself.CFG.menu_lang = "cn";
\t\tself.CFG.lang_manual = true;
\t\tself._langDetected = true;
\t\tif (changedCn) self.SavePrefsToDisk();
\t\tself._menuLang[eid] <- "cn";
\t\tself.PlayUiSfx(p, "nav");
\t\tself.OpenPopupPage(p, "main", "cn", 0.0);
\t\tself.PrintMenu(p, "cn", "");
\t\treturn;
\t}
\tif (txt == "!dmghud en" || txt == "!dh en" || txt == "!dhen" || txt == "!endmghud")
\t{
\t\tself.EnsureHitmarkerLoaded();
\t\tself.InstallUserCmdHook();
\t\tlocal changedEn = (!self.CFG.lang_manual || self.CFG.menu_lang != "en");
\t\tself.CFG.menu_lang = "en";
\t\tself.CFG.lang_manual = true;
\t\tself._langDetected = true;
\t\tif (changedEn) self.SavePrefsToDisk();
\t\tself._menuLang[eid] <- "en";
\t\tself.PlayUiSfx(p, "nav");
\t\tself.OpenPopupPage(p, "main", "en", 0.0);
\t\tself.PrintMenu(p, "en", "");
\t\treturn;
\t}
\tif (txt.len() > 4 && txt.slice(0, 4) == "!dh ")
\t{
\t\tlocal arg = strip(txt.slice(4));
\t\tif (self.HandleMenuChoice(p, arg, self.CFG.menu_lang)) return;
\t}
\tif (txt.len() > 8 && txt.slice(0, 8) == "!dmghud ")
\t{
\t\tlocal arg = strip(txt.slice(8));
\t\tif (self.HandleMenuChoice(p, arg, self.CFG.menu_lang)) return;
\t}

\tif (txt == "!hmvol" || txt == "!hmvol 100" || txt == "!hmvol 75" || txt == "!hmvol 50" || txt == "!hmvol 25" || txt == "!hmvol 0")
\t{
\t\tlocal actV = (txt == "!hmvol") ? "hmvol" : ("hmvol_" + strip(txt.slice(7)));
\t\tlocal msgV = self.ApplyMenuAction(p, actV, self.CFG.menu_lang);
\t\tif (msgV != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgV);
\t\t}
\t\treturn;
\t}
\tif (txt == "!uisfx" || txt == "!menusfx")
\t{
\t\tlocal msgU = self.ApplyMenuAction(p, "uisfx", self.CFG.menu_lang);
\t\tif (msgU != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgU);
\t\t}
\t\treturn;
\t}
\tif (txt == "!uivol" || txt == "!menuvol" || txt == "!uivol 100" || txt == "!uivol 75" || txt == "!uivol 50" || txt == "!uivol 25" || txt == "!uivol 0" || txt == "!menuvol 100" || txt == "!menuvol 75" || txt == "!menuvol 50" || txt == "!menuvol 25" || txt == "!menuvol 0")
\t{
\t\tlocal actU = "uivol";
\t\tif (txt.find(" 100") != null) actU = "uivol_100";
\t\telse if (txt.find(" 75") != null) actU = "uivol_75";
\t\telse if (txt.find(" 50") != null) actU = "uivol_50";
\t\telse if (txt.find(" 25") != null) actU = "uivol_25";
\t\telse if (txt.find(" 0") != null) actU = "uivol_0";
\t\tlocal msgUv = self.ApplyMenuAction(p, actU, self.CFG.menu_lang);
\t\tif (msgUv != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgUv);
\t\t}
\t\treturn;
\t}

\tif (txt == "!kills" || txt == "!stats")
\t{
\t\tself.PrintStatsSummary(p, "[战绩]", "[Stats]");
\t}
\telse if (txt == "!dmg" || txt == "!dmg status")
\t{
\t\tClientPrint(p, 5, format("[DmgHud %s] %s | mode=%s style=%s alpha=%s spd=%s outline=%s hud=%s(%s:%s@%s) size=%d common=%s si=%s hp=%s | 击杀=%d 特感=%d 高危=%d 爆头=%d | 设置菜单:!dh / !dmghud",
\t\t\tself.VERSION,
\t\t\tself.CFG.enabled ? "ON" : "OFF",
\t\t\tself.NormalizePopupMode(self.CFG.popup_mode),
\t\t\tself.NormalizeDmgAnim(self.CFG.dmg_anim),
\t\t\tself.NormalizeDmgAlpha(self.CFG.dmg_alpha),
\t\t\tself.NormalizeDmgSpeed(self.CFG.dmg_speed),
\t\t\tself.GetStyle(),
\t\t\tself.CFG.hud_enabled ? "ON" : "OFF",
\t\t\tself.CFG.hud_mode,
\t\t\tself.CFG.hud_pos,
\t\t\tself.CFG.hud_scale,
\t\t\tself.CFG.size_bias,
\t\t\tself.CFG.show_common_dmg ? "ON" : "OFF",
\t\t\tself.CFG.show_si_dmg ? "ON" : "OFF",
\t\t\tself.NormalizeHpRingMode(self.CFG.hp_ring_mode),
\t\t\tst.kills, st.siKills, st.hiKills, st.hs));
\t}
\telse if (txt == "!dmg skull" || txt == "!dmg skulls" || txt == "!dmg dmg" || txt == "!dmg noskull" || txt == "!dmg mode all" || txt == "!dmg mode dmg" || txt == "!dmg mode damage" || txt == "!dmg mode kill" || txt == "!dmg mode skull" || txt == "!dmg num on" || txt == "!dmg num off" || txt == "!dmg numbers on" || txt == "!dmg numbers off")
\t{
\t\tlocal nxtPm = self.NormalizePopupMode(self.CFG.popup_mode);
\t\tif (txt == "!dmg mode all" || txt == "!dmg num on" || txt == "!dmg numbers on") nxtPm = "all";
\t\telse if (txt == "!dmg mode dmg" || txt == "!dmg mode damage" || txt == "!dmg dmg" || txt == "!dmg noskull") nxtPm = "dmg";
\t\telse if (txt == "!dmg mode kill") nxtPm = "kill";
\t\telse if (txt == "!dmg mode skull" || txt == "!dmg num off" || txt == "!dmg numbers off") nxtPm = "skull";
\t\telse nxtPm = (nxtPm == "skull") ? "all" : "skull";
\t\tself.CFG.popup_mode = nxtPm;
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, format("[DmgHud] 3D 飘字内容 -> %s (%s，已永久保存)",
\t\t\tself.GetPopupModeLabel(nxtPm, "cn"),
\t\t\tself.GetPopupModeLabel(nxtPm, "en")));
\t}
\telse if (txt == "!dmg common" || txt == "!dmg common on" || txt == "!dmg common off")
\t{
\t\tif (txt == "!dmg common on") self.CFG.show_common_dmg = true;
\t\telse if (txt == "!dmg common off") self.CFG.show_common_dmg = false;
\t\telse self.CFG.show_common_dmg = !self.CFG.show_common_dmg;
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, format("[DmgHud] 普通感染者 3D 飘字 -> %s | 当前目标: %s (已永久保存)",
\t\t\tself.CFG.show_common_dmg ? "开 (ON)" : "关 (OFF)",
\t\t\tself.GetDmgTargetLabel(self.CFG.menu_lang)));
\t}
\telse if (txt == "!dmg si" || txt == "!dmg si on" || txt == "!dmg si off" || txt == "!dmg special" || txt == "!dmg special on" || txt == "!dmg special off")
\t{
\t\tif (txt.find(" on") != null) self.CFG.show_si_dmg = true;
\t\telse if (txt.find(" off") != null) self.CFG.show_si_dmg = false;
\t\telse self.CFG.show_si_dmg = !self.CFG.show_si_dmg;
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, format("[DmgHud] 特感/Boss 3D 飘字 -> %s | 当前目标: %s (已永久保存)",
\t\t\tself.CFG.show_si_dmg ? "开 (ON)" : "关 (OFF)",
\t\t\tself.GetDmgTargetLabel(self.CFG.menu_lang)));
\t}
\telse if (txt == "!dmg target all" || txt == "!dmg target si" || txt == "!dmg target common")
\t{
\t\tif (txt == "!dmg target all") { self.CFG.show_common_dmg = true; self.CFG.show_si_dmg = true; }
\t\telse if (txt == "!dmg target si") { self.CFG.show_common_dmg = false; self.CFG.show_si_dmg = true; }
\t\telse { self.CFG.show_common_dmg = true; self.CFG.show_si_dmg = false; }
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 飘字目标 -> " + self.GetDmgTargetLabel(self.CFG.menu_lang) + " (已永久保存)");
\t}
\telse if (txt == "!dmg off")
\t{
\t\tself.CFG.enabled = false;
\t\tlocal now = Time();
\t\tforeach (pPop in self._activePopups)
\t\t{
\t\t\tforeach (item in pPop.items) self.HideSlot(item.slot, now);
\t\t}
\t\tself._activePopups = [];
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 已关闭 3D 伤害飘字 (底部计数栏仍正常计分，已永久保存)");
\t}
\telse if (txt == "!dmg on")
\t{
\t\tself.CFG.enabled = true;
\t\tself.EnsureWarmPool(16, 6);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 已开启 3D 伤害与击杀飘字 (已永久保存)");
\t}
\telse if (txt == "!dmg hp" || txt == "!dmg hp on" || txt == "!dmg hp fade" || txt == "!dmg hp instant" || txt == "!dmg hp fast" || txt == "!dmg hp off")
\t{
\t\tlocal actH = "3";
\t\tif (txt == "!dmg hp on" || txt == "!dmg hp fade") actH = "hp_fade";
\t\telse if (txt == "!dmg hp instant" || txt == "!dmg hp fast") actH = "hp_instant";
\t\telse if (txt == "!dmg hp off") actH = "hp_off";
\t\tlocal msgH = self.ApplyMenuAction(p, actH, self.CFG.menu_lang);
\t\tif (msgH != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgH);
\t\t}
\t}
\telse if (txt == "!dmg hud on" || txt == "!dmg center on")
\t{
\t\tself.CFG.hud_enabled = true;
\t\tself._autoYieldHud = false;
\t\tself._userForcedHud = true;
\t\tif (self._extHasKillConflict) self.CFG.hud_force = true;
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, self._extHasKillConflict
\t\t\t? ("[DmgHud] 已开启常驻计数 HUD (已覆盖外部 HUD 并永久保存，输入 !dmg hud off 或 !dh 7 关闭即可切回 | " + self.FormatCounterText(st) + ")")
\t\t\t: ("[DmgHud] 已开启常驻计数 HUD (" + self.FormatCounterText(st) + ")"));
\t}
\telse if (txt == "!dmg hud off" || txt == "!dmg center off")
\t{
\t\tself.CFG.hud_enabled = false;
\t\tself._autoYieldHud = false;
\t\tself._userForcedHud = false;
\t\tself.CFG.hud_force = false;
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, self._extHasKillConflict
\t\t\t? "[DmgHud] 已关闭常驻计数 HUD (已自动切回外部 HUD，已永久保存)"
\t\t\t: "[DmgHud] 已关闭常驻计数 HUD (已永久保存)");
\t}
\telse if (txt == "!dmg hudmode kills" || txt == "!dmg hudmode hs" || txt == "!dmg hudmode head" || txt == "!dmg hudmode si" || txt == "!dmg hudmode special")
\t{
\t\tself.CFG.hud_mode = "kills";
\t\tself.UpdateScriptedHud(true);
\t\tClientPrint(p, 5, "[DmgHud] 常驻 HUD 已统一为三色骷髅计数 (" + self.FormatCounterText(st) + ")");
\t}
\telse if (txt == "!dmg hudpos bot" || txt == "!dmg hudpos low" || txt == "!dmg hudpos top" || txt == "!dmg hudpos tr" || txt == "!dmg hudpos tl")
\t{
\t\tself.CFG.hud_pos = txt.slice(12);
\t\tself.CFG.hud_off_x = 0;
\t\tself.CFG.hud_off_y = 0;
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 计数 HUD 位置: " + self.CFG.hud_pos + " (已永久保存)");
\t}
\telse if (txt == "!dmg hudscale 720p" || txt == "!dmg hudscale 720" || txt == "!dmg hudscale l")
\t{
\t\tself.CFG.hud_scale = "720p";
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 大 (720p/l, 1.24x, 全分辨率自动 1:1 同比高)");
\t}
\telse if (txt == "!dmg hudscale 1080p" || txt == "!dmg hudscale 1080" || txt == "!dmg hudscale m")
\t{
\t\tself.CFG.hud_scale = "1080p";
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 默认 (1080p/m, 1.00x, 全分辨率自动 1:1 同比高)");
\t}
\telse if (txt == "!dmg hudscale 2k" || txt == "!dmg hudscale 1440p" || txt == "!dmg hudscale 1440" || txt == "!dmg hudscale s")
\t{
\t\tself.CFG.hud_scale = "2k";
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 紧凑 (2k/s, 0.82x, 全分辨率自动 1:1 同比高)");
\t}
\telse if (txt == "!dmg hudscale 4k" || txt == "!dmg hudscale 2160p" || txt == "!dmg hudscale 2160" || txt == "!dmg hudscale xs")
\t{
\t\tself.CFG.hud_scale = "4k";
\t\tself.UpdateScriptedHud(true);
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 极小 (4k/xs, 0.68x, 全分辨率自动 1:1 同比高)");
\t}
\telse if (txt == "!dmg hudchk")
\t{
\t\tlocal rt = getroottable();
\t\tlocal gr = Entities.FindByClassname(null, "terror_gamerules");
\t\tlocal chBefore = self.ReadChallengeFlag(gr);
\t\tlocal prevErr = self._hudErr;
\t\tself.UpdateScriptedHud(true);
\t\tlocal chAfter = self.ReadChallengeFlag(gr);
\t\tlocal slots = self.GetHudSlotIds();
\t\tlocal slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
\t\tlocal f01 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slots[0]);
\t\tlocal f06 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slots[5]);
\t\tlocal f10 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slots[9]);
\t\tlocal fHm = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slotHm);
\t\tlocal cvStr = "?";
\t\tlocal cv2Str = "?";
\t\ttry { cvStr = Convars.GetClientConvarValue("__HUD_CVAR_PACKED__", p.GetEntityIndex()); } catch (e5) {}
\t\ttry { cv2Str = format("%.6f", Convars.GetFloat("__HUD_CVAR_PACKED_2__")); } catch (e6) {}
\t\tClientPrint(p, 5, format("[DmgHudChk %s %s] fn=%d/%d ch=%d->%d intro=%d primed=%d ci=%d si=%d hi=%d cmds=%d cv='%s/%s' s01=0x%X s06=0x%X s10=0x%X s11=0x%X ext=%d/%d yld=%d cfl=%d err='%s'",
\t\t\tself.VERSION,
\t\t\tself.CFG.hud_scale,
\t\t\t("HUDSetLayout" in rt) ? 1 : 0,
\t\t\t("HUDPlace" in rt) ? 1 : 0,
\t\t\tchBefore, chAfter,
\t\t\tself._hudSuppressed ? 1 : 0,
\t\t\tself._hudPrimed ? 1 : 0,
\t\t\tself._cmdLastCi, self._cmdLastSi, self._cmdLastHi, self._cmdSentCount, cvStr, cv2Str,
\t\t\tf01, f06, f10, fHm, self._extHudFields.len(), self._extHudPlace.len(), self._autoYieldHud ? 1 : 0, self._hudConflictSlot,
\t\t\t(self._hudErr != "" ? self._hudErr : prevErr)));
\t}
\telse if (txt == "!dmg size s")
\t{
\t\tself.CFG.size_bias = -1;
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 飘字字号: 小 (s)");
\t}
\telse if (txt == "!dmg size m")
\t{
\t\tself.CFG.size_bias = 0;
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 飘字字号: 默认 (m)");
\t}
\telse if (txt == "!dmg size l")
\t{
\t\tself.CFG.size_bias = 1;
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 飘字字号: 大 (l)");
\t}
\telse if (txt == "!dmg outline light" || txt == "!dmg outline thin" || txt == "!dmg outline 1" || txt == "!dmg light")
\t{
\t\tself.CFG.outline = "light";
\t\tself.PrecacheStyleAssets("light");
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 描边风格: 轻描边 (light，默认)");
\t}
\telse if (txt == "!dmg outline bold" || txt == "!dmg outline heavy" || txt == "!dmg outline thick" || txt == "!dmg outline 2" || txt == "!dmg bold")
\t{
\t\tself.CFG.outline = "bold";
\t\tself.PrecacheStyleAssets("bold");
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 描边风格: 粗描边 (bold)");
\t}
\telse if (txt == "!dmg outline none" || txt == "!dmg outline off" || txt == "!dmg outline 0" || txt == "!dmg clean")
\t{
\t\tself.CFG.outline = "none";
\t\tself.PrecacheStyleAssets("none");
\t\tself.SavePrefsToDisk();
\t\tClientPrint(p, 5, "[DmgHud] 描边风格: 无描边纯投影 (none)");
\t}
\telse if (txt == "!dmg style" || txt == "!dmg anim" || txt == "!dmg arc" || txt == "!dmg fountain" || txt == "!dmg apex" || txt == "!dmg hybrid")
\t{
\t\tlocal actA = "dmg_anim";
\t\tif (txt == "!dmg arc" || txt == "!dmg fountain") actA = "anim_arc";
\t\telse if (txt == "!dmg apex" || txt == "!dmg hybrid") actA = "anim_apex";
\t\tlocal msgA = self.ApplyMenuAction(p, actA, self.CFG.menu_lang);
\t\tif (msgA != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgA);
\t\t}
\t}
\telse if (txt == "!dmg alpha" || txt == "!dmg opacity" || txt == "!dmg alpha auto" || txt == "!dmg alpha 100" || txt == "!dmg alpha 75" || txt == "!dmg alpha 50" || txt == "!dmg opacity auto" || txt == "!dmg opacity 100" || txt == "!dmg opacity 75" || txt == "!dmg opacity 50")
\t{
\t\tlocal actAl = "dmg_alpha";
\t\tif (txt.find(" auto") != null) actAl = "alpha_auto";
\t\telse if (txt.find(" 100") != null) actAl = "alpha_100";
\t\telse if (txt.find(" 75") != null) actAl = "alpha_75";
\t\telse if (txt.find(" 50") != null) actAl = "alpha_50";
\t\tlocal msgAl = self.ApplyMenuAction(p, actAl, self.CFG.menu_lang);
\t\tif (msgAl != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgAl);
\t\t}
\t}
\telse if (txt == "!dmg speed" || txt == "!dmg spd" || txt == "!dmg speed normal" || txt == "!dmg speed fast" || txt == "!dmg speed slow" || txt == "!dmg spd normal" || txt == "!dmg spd fast" || txt == "!dmg spd slow" || txt == "!dmg fast" || txt == "!dmg slow")
\t{
\t\tlocal actSp = "dmg_speed";
\t\tif (txt.find(" normal") != null) actSp = "speed_normal";
\t\telse if (txt.find(" fast") != null) actSp = "speed_fast";
\t\telse if (txt.find(" slow") != null) actSp = "speed_slow";
\t\tlocal msgSp = self.ApplyMenuAction(p, actSp, self.CFG.menu_lang);
\t\tif (msgSp != "")
\t\t{
\t\t\tself.PlayUiSfx(p, self._lastUiSfx);
\t\t\tClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgSp);
\t\t}
\t}
\telse if (txt == "!dmg reset")
\t{
\t\tself.ResetPlayerStats(p);
\t\tClientPrint(p, 5, "[DmgHud] 已清零整局计数统计");
\t}
\telse if (txt == "!dmgtest")
\t{
\t\tClientPrint(p, 5, "[DmgHud 3D] 演示: 白(-36) -> 红爆头(-144)+绿骷髅+1(普感) -> 白(-168)+血环 -> 黄骷髅+1(特感) -> 粉骷髅+1(Boss)");
\t\tself.RunDemo(p);
\t}
};

::AAA_DmgHud.EnsureHooks <- function()
{
\tlocal self = ::AAA_DmgHud;
\t__CollectEventCallbacks(self, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
};

::AAA_DmgHud._roundStartTime = Time();
::AAA_DmgHud.PrecacheUiSfx();
::AAA_DmgHud.InitCampaignFromSave();
::AAA_DmgHud.EnsureHitmarkerLoaded();
::AAA_DmgHud.HydrateConnectedPlayers();
::AAA_DmgHud.EnsureHooks();
::AAA_DmgHud.InstallUserCmdHook();
::AAA_DmgHud.EnsureHudProxyHook();
::AAA_DmgHud.EnsureThinker();
::AAA_DmgHud.EnsureHudGuard();
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.InitCampaignFromSave(); ::AAA_DmgHud.EnsureHitmarkerLoaded(); ::AAA_DmgHud.HydrateConnectedPlayers(); ::AAA_DmgHud.EnsureHooks(); ::AAA_DmgHud.EnsureThinker(); ::AAA_DmgHud.UpdateScriptedHud(true); ::AAA_DmgHud.EnsureHudGuard();", 0.35);
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook();", 0.50);
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.EnsureWarmPool(24, 4);", 0.95);
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook(); ::AAA_DmgHud.UpdateScriptedHud(true);", 1.60);
printl("[AAA_DmgHud] Ready " + ::AAA_DmgHud.VERSION + " (120Hz 3D Sprite + 120Hz GPU Triple-Skull HUD)");
'''
    script = (
        script.replace("__VERSION_TAG__", VERSION_TAG)
        .replace("__MODEL_ENTRIES__", model_entries)
        .replace("__ADV_ENTRIES__", adv_entries)
        .replace("__MINI_MODEL_ENTRIES__", mini_model_entries)
        .replace("__MINI_ADV_ENTRIES__", mini_adv_entries)
        .replace("__MICRO_MODEL_ENTRIES__", micro_model_entries)
        .replace("__MICRO_ADV_ENTRIES__", micro_adv_entries)
        .replace("__RING_ENTRIES__", ring_entries)
        .replace("__HUD_CVAR_PACKED__", HUD_CVAR_PACKED)
        .replace("__HUD_CVAR_PACKED_2__", HUD_CVAR_PACKED_2)
        .replace("__HUD_CI_MAX__", str(HUD_CI_MAX))
        .replace("__HUD_SI_MAX__", str(HUD_SI_MAX))
        .replace("__HUD_HI_MAX__", str(HUD_HI_MAX))
        .replace("__HUD_BOX_VGUI__", f"{HUD_BOX_VGUI:.2f}")
        .replace("__HUD_CENTERY_FRAC__", f"{HUD_REST_CENTERY_FRAC:.6f}")
    )
    return script.encode("utf-8")


def clean_stale_dev_files() -> None:
    """Remove legacy scheme/material files from dev_files before rebuilding."""
    for stale_path in (
        DEV_DIR / "resource",
        DEV_DIR / "materials" / "sprites" / "aaa_dmg_hud",
        DEV_DIR / "materials" / "vgui" / "aaa_dmg_hud",
    ):
        if stale_path.exists():
            shutil.rmtree(stale_path)


def main() -> int:
    clean_stale_dev_files()
    all_frames, all_advances = render_all_style_frames()
    all_rings = render_all_style_rings()
    entries: dict[str, bytes] = {
        "addoninfo.txt": build_addoninfo_txt(),
        "scripts/vscripts/aaa_dmg_hud.nut": build_vscript_nut(all_advances),
        **build_shared_asset_entries(all_frames, all_rings),
    }

    from vpk_writer import write_vpk_v1
    out_dir = MODULE_DIR.parents[1] / "dist"
    out_dir.mkdir(parents=True, exist_ok=True)
    write_vpk_v1(entries, out_dir / VPK_NAME)
    print(f"Built {VPK_NAME} ({VERSION_TAG}) with {len(entries)} entries ({len(OUTLINE_STYLES)} outline styles + {RING_STEPS + 1}-step HP rings + triple-skull HUD)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

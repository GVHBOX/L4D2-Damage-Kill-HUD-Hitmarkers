"""Build [Script_Local]_AAA_Hitmarker_Feedback.vpk — v13 (AI-Synthesized 3-Tier SFX + 120 FPS Fluid HUD).

Design (verified user spec):
  1. 3-Tier Visuals & AI SFX (`SI_KILL = 3 > HEAD = 2 > BODY = 1`):
     - Type 1 (`BODY`, White `#f8faff`, 27f @ 120fps = 225ms): AI tactile polymer tick (`hm_body.wav`, 88ms, -19.5 dBFS)
       with subtle pool pitch humanization [98, 100, 102]. Triggers on all normal damage (bullets, fire, blast, shove).
     - Type 2 (`HEAD`, Red `#ff343c`, 29f @ 120fps = 241.7ms): AI crunch + titanium dink (`hm_head.wav`, 205ms, -17.0 dBFS).
     - Type 3 (`SI_KILL`, Gold `#ffb82e` dbl-X, 30f @ 120fps = 250ms): AI chest slam + dual-chime confirm (`hm_sikill.wav`, 316ms, -16.0 dBFS).
  2. Responsive Horde Spray (`priority_hold = 0.05`) & Common Infected death spam removed.
  3. 120 FPS Client CurrentTime-Delta Material Proxy (`$frame_bias 0.15`) + hudlayout.res (zero itempickup.res conflict).
"""
from __future__ import annotations

import math
import os
import shutil
import struct
import subprocess
import sys
import zlib
from pathlib import Path

from PIL import Image, ImageDraw

PROJECT_DIR = Path(__file__).resolve().parent
REPO_ROOT = PROJECT_DIR.parents[1]
_SHARED_DIR = PROJECT_DIR.parent / "shared"
if _SHARED_DIR.is_dir() and str(_SHARED_DIR) not in sys.path:
    sys.path.insert(0, str(_SHARED_DIR))
from vpk_writer import parse_vpk_index  # noqa: E402
from vtf_dxt5 import encode_vtf_dxt5  # noqa: E402

ASSETS_DIR = PROJECT_DIR / "assets"
SFX_DIR = ASSETS_DIR / "sfx"
MOD_VPK = REPO_ROOT / "dist" / "[Script_Local]_AAA_Hitmarker_Feedback.vpk"
GAME_ADDONS_VPK = None
BODY_SFX_FILES = (
    "hm_body_3.mp3",   # active legacy #3
    "hm_body_4.mp3",   # active legacy #4
    "hm_body_5.mp3",   # 01_drum_damped_tom
    "hm_body_6.mp3",   # 02_drum_tactical_thump
    "hm_body_7.mp3",   # 03_drum_muted_kick
    "hm_body_8.mp3",   # 04_drum_wood_bodhran
    "hm_body_9.mp3",   # 05_drum_visceral_punch
    "hm_body_10.mp3",  # 06_drum_rubber_mallet
)
HEAD_SFX_FILE = "hm_head.mp3"
SIKILL_SFX_FILE = "hm_sikill.mp3"
# Baked pure-timbre MP3 tiers (100% original WAV spectrum, zero EQ/distortion):
#   0%   = muted (0 channels, no files)
#   25%  = 1x channel @ -6.0 dB (0.50x linear, subdir v25/)
#   50%  = 1x channel @  0.0 dB (1.00x linear, root dir — DEFAULT, zero clipping at any volume)
#   75%  = 2x same-tick phase-aligned channels @ -2.5 dB (1.50x / +3.5 dB linear, subdir v75/)
#   100% = 2x same-tick phase-aligned channels @  0.0 dB (2.00x / +6.0 dB linear, reuses root dir)
AUDIO_VOL_TIERS: tuple[tuple[int, float], ...] = (
    (50, 0.0),
    (75, -2.5),
    (25, -6.0),
)
SOUNDMIXERS_TXT = ASSETS_DIR / "soundmixers.txt"
HUDLAYOUT_DEF = ASSETS_DIR / "hudlayout_def.res"
DEV_DIR = PROJECT_DIR / "dev_files"
BACKUP_VPK = PROJECT_DIR / "backup_prev.vpk"
VERSION_NUM = "0.2.1"
VERSION_TAG = f"v{VERSION_NUM}"
STAGED_VPK = PROJECT_DIR / "[Script_Local]_AAA_Hitmarker_Feedback_staged.vpk"
PREVIEW_PNG = REPO_ROOT / "dist" / "hitmarker_preview.png"

ANIM_FPS = 120

TIERS_SPEC = {
    "body": {
        "frames": 27,   # 225.0ms @ 120fps
        "gap": 5.6,
        "len": 15.0,
        "stroke": 1.38,
        "kick": 13.5,
        "col_main": (248, 250, 255, 162),  # Pure crisp translucent white #f8faff
        "col_core": None,
        "col_outer": None,
        "col_shadow": (8, 10, 14, 78),
    },
    "head": {
        "frames": 29,   # 241.7ms @ 120fps
        "gap": 6.0,
        "len": 15.8,
        "stroke": 1.50,
        "kick": 14.5,
        "col_main": (255, 52, 60, 194),    # Vivid tactical red #ff343c
        "col_core": (255, 198, 194, 172),  # Crisp coral inner highlight #ffc6c2
        "col_outer": None,
        "col_shadow": (10, 8, 12, 90),
    },
    "sikill": {
        "frames": 30,   # 250.0ms @ 120fps
        "gap": 6.2,
        "len": 16.0,
        "stroke": 1.54,
        "kick": 15.0,
        "col_main": (255, 184, 46, 195),   # Golden yellow #ffb82e
        "col_core": (255, 245, 200, 180),  # Bright cream core #fff5c8
        "col_outer": (255, 233, 153, 168), # Outer double chevron #ffe999
        "col_shadow": (8, 10, 14, 86),
    },
}

# VGUI 480p virtual size "86" -> 86 * 3 = 258 px at 2560x1440 (0.992x 1:1 with 256x256 VTF)
VTF_SIZE = 256
VGUI_PANEL_SIZE = 86
VGUI_PANEL_OFFSET = -(VGUI_PANEL_SIZE // 2)  # c-43
PANEL_2K_PX = float(VGUI_PANEL_SIZE * 3)     # 258.0 px on 2560x1440
PX_PER_UNIT_2K = 1.85
TEXELS_PER_UNIT = PX_PER_UNIT_2K * (VTF_SIZE / PANEL_2K_PX)
SS = 4


def eval_fluid_curve(t: float, kind: str) -> dict:
    sp_cfg = TIERS_SPEC[kind]
    gap_base = sp_cfg["gap"]
    len_base = sp_cfg["len"]
    stroke_base = sp_cfg["stroke"]
    kick = sp_cfg["kick"]

    if t < 0.20:
        u = t / 0.20
        ease = math.sin(u * math.pi * 0.5)
        f = 0.35 + 0.65 * ease
        gap = gap_base + kick * f
        length = len_base + kick * 0.18 * f
        stroke = stroke_base * (1.0 + 0.14 * f)
    elif t < 0.58:
        u = (t - 0.20) / 0.38
        c = 0.5 * (1.0 + math.cos(u * math.pi))
        sp = (c ** 1.15) * 1.05 - 0.05 * math.sin(u * math.pi)
        gap = gap_base + kick * sp
        length = len_base + kick * 0.18 * max(0.0, sp)
        stroke = stroke_base * (1.0 + 0.14 * max(0.0, sp))
    else:
        eu = (t - 0.58) / 0.42
        s = eu ** 1.15
        gap = max(2.2, gap_base * (1.0 - 0.55 * s))
        length = max(1.8, len_base * (1.0 - 0.86 * s))
        stroke = max(0.85, stroke_base * (1.0 - 0.36 * s))

    if t < 0.08:
        alpha_mul = 0.58 + 0.42 * (t / 0.08)
    elif t < 0.60:
        alpha_mul = 1.0
    else:
        fu = min(1.0, (t - 0.60) / 0.40)
        alpha_mul = max(0.08, 0.5 * (1.0 + math.cos(fu * math.pi * 0.92)))

    return {
        "gap": gap,
        "len": length,
        "stroke": stroke,
        "alpha_mul": alpha_mul,
    }


def _scale_alpha(color: tuple[int, int, int, int], mul: float) -> tuple[int, int, int, int]:
    if mul >= 0.999:
        return color
    return (color[0], color[1], color[2], max(0, min(255, round(color[3] * mul))))


def draw_arm(draw: ImageDraw.ImageDraw, cx: float, cy: float, angle: float,
             gap: float, length: float, width: float, color: tuple[int, int, int, int]) -> None:
    ux, uy = math.cos(angle), math.sin(angle)
    px, py = -uy, ux
    x0, y0 = cx + ux * gap, cy + uy * gap
    x1, y1 = cx + ux * (gap + length), cy + uy * (gap + length)
    hw0 = width * 0.44
    hw1 = width * 0.54
    pts = [
        (x0 + px * hw0, y0 + py * hw0),
        (x1 + px * hw1, y1 + py * hw1),
        (x1 - px * hw1, y1 - py * hw1),
        (x0 - px * hw0, y0 - py * hw0),
    ]
    draw.polygon(pts, fill=color)


def render_frame_rgba(t: float, kind: str) -> Image.Image:
    sp_cfg = TIERS_SPEC[kind]
    st = eval_fluid_curve(t, kind)
    am = st["alpha_mul"]
    k = TEXELS_PER_UNIT * SS
    big = VTF_SIZE * SS
    cx = (VTF_SIZE * 0.5) * SS
    cy = (VTF_SIZE * 0.5) * SS
    gap = st["gap"] * k
    length = st["len"] * k
    sw = st["stroke"] * k
    has_outer = sp_cfg["col_outer"] is not None
    has_core = sp_cfg["col_core"] is not None
    angles = [math.pi * 0.25, math.pi * 0.75, math.pi * 1.25, math.pi * 1.75]

    base = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    sh_layer = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d_sh = ImageDraw.Draw(sh_layer)
    sh_col = _scale_alpha(sp_cfg["col_shadow"], am)
    for a in angles:
        draw_arm(d_sh, cx, cy, a, max(1.0 * SS, gap - 0.55 * k), length + 1.1 * k, sw + 0.85 * k, sh_col)
        if has_outer:
            g2 = gap + length + 3.1 * k
            l2 = max(2.6 * k, length * 0.38)
            draw_arm(d_sh, cx, cy, a, g2 - 0.45 * k, l2 + 0.9 * k, sw * 0.78 + 0.75 * k, sh_col)
    base.alpha_composite(sh_layer)

    fg = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    d_fg = ImageDraw.Draw(fg)
    col_main = _scale_alpha(sp_cfg["col_main"], am)
    col_core = _scale_alpha(sp_cfg["col_core"], am) if has_core else None
    col_outer = _scale_alpha(sp_cfg["col_outer"], am) if has_outer else None
    for a in angles:
        draw_arm(d_fg, cx, cy, a, gap, length, sw, col_main)
        if col_core is not None:
            draw_arm(d_fg, cx, cy, a, gap + 0.45 * k, max(1.4 * SS, length - 0.9 * k), sw * 0.38, col_core)
        if col_outer is not None:
            g2 = gap + length + 3.1 * k
            l2 = max(2.6 * k, length * 0.38)
            draw_arm(d_fg, cx, cy, a, g2, l2, sw * 0.76, col_outer)
    base.alpha_composite(fg)

    return base.resize((VTF_SIZE, VTF_SIZE), Image.Resampling.LANCZOS)


def encode_multiframe_vtf_bgra8888(frames: list[Image.Image]) -> bytes:
    assert len(frames) >= 1
    w, h = frames[0].size
    flags = 0x230C  # CLAMPS | CLAMPT | NOMIP | NOLOD | EIGHTBITALPHA
    hdr = bytearray(80)
    hdr[0:4] = b"VTF\x00"
    struct.pack_into("<II", hdr, 4, 7, 2)
    struct.pack_into("<IHH", hdr, 12, 80, w, h)
    struct.pack_into("<I", hdr, 20, flags)
    struct.pack_into("<HH", hdr, 24, len(frames), 0)
    struct.pack_into("<fff", hdr, 32, 0.5, 0.5, 0.5)
    struct.pack_into("<f", hdr, 48, 1.0)
    struct.pack_into("<I", hdr, 52, 12)  # IMAGE_FORMAT_BGRA8888
    hdr[56] = 1
    struct.pack_into("<IBB", hdr, 57, 0xFFFFFFFF, 0, 0)
    struct.pack_into("<H", hdr, 63, 1)

    chunks = [bytes(hdr)]
    for im in frames:
        im_rgba = im.convert("RGBA")
        assert im_rgba.size == (w, h)
        chunks.append(im_rgba.tobytes("raw", "BGRA"))
    return b"".join(chunks)


def build_shared_shader_vmt() -> bytes:
    """Explicit CurrentTime-delta Material Proxy @ 120 FPS with +0.15 phase centering."""
    return """UnlitGeneric
{
\t$ignorez 1
\t$no_fullbright 1
\t$nocull 1
\t$nofog 1
\t$nomip 1
\t$nolod 1
\t$nodecal 1
\t$translucent 1

\t$time 0
\t$frame_start_time 0
\t$past_time 0
\t$temp_frame 0
\t$is_last_frame 0
\t$need_hide 0
\t$frame_hide 1

\t$con_var 0
\t$hit_count 0
\t$last_count 0
\t$new_marker 0

\t$marker_type 0
\t$not_choose_me 0

\t$zero 0.0
\t$one 1.0
\t$neg_hundred -100.0
\t$type_factor 10.0

\t$my_type 0
\t$frame_rate 120
\t$start_frame 0
\t$end_frame 1
\t$frame_bias 0.15
\t$no_loop 1
\t$new_dynamic_effect 1

\tProxies
\t{
\t\tCurrentTime
\t\t{
\t\t\tresultVar $time
\t\t}

\t\tConVar
\t\t{
\t\t\tconvar name2
\t\t\tresultVar $con_var
\t\t}

\t\tMultiply
\t\t{
\t\t\tsrcVar1 $con_var
\t\t\tsrcVar2 $one
\t\t\tresultVar $con_var
\t\t}

\t\tInt
\t\t{
\t\t\tsrcVar1 $con_var
\t\t\tresultVar $hit_count
\t\t}

\t\tSubtract
\t\t{
\t\t\tsrcVar1 $hit_count
\t\t\tsrcVar2 $last_count
\t\t\tresultVar $new_marker
\t\t}

\t\tAbs
\t\t{
\t\t\tsrcVar1 $new_marker
\t\t\tresultVar $new_marker
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $new_marker
\t\t\tsrcVar2 $zero
\t\t\tresultVar $frame_start_time
\t\t\tgreaterVar $time
\t\t\tLessEqualVar $frame_start_time
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $new_marker
\t\t\tsrcVar2 $zero
\t\t\tresultVar $frame_hide
\t\t\tgreaterVar $zero
\t\t\tLessEqualVar $frame_hide
\t\t}

\t\tEquals
\t\t{
\t\t\tsrcVar1 $hit_count
\t\t\tresultVar $last_count
\t\t}

\t\tSubtract
\t\t{
\t\t\tsrcVar1 $time
\t\t\tsrcVar2 $frame_start_time
\t\t\tresultVar $past_time
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $zero
\t\t\tsrcVar2 $past_time
\t\t\tresultVar $frame_start_time
\t\t\tLessEqualVar $frame_start_time
\t\t\tgreaterVar $neg_hundred
\t\t}

\t\tSubtract
\t\t{
\t\t\tsrcVar1 $time
\t\t\tsrcVar2 $frame_start_time
\t\t\tresultVar $past_time
\t\t}

\t\tMultiply
\t\t{
\t\t\tsrcVar1 $past_time
\t\t\tsrcVar2 $frame_rate
\t\t\tresultVar $temp_frame
\t\t}

\t\tAdd
\t\t{
\t\t\tsrcVar1 $temp_frame
\t\t\tsrcVar2 $start_frame
\t\t\tresultVar $temp_frame
\t\t}

\t\tAdd
\t\t{
\t\t\tsrcVar1 $temp_frame
\t\t\tsrcVar2 $frame_bias
\t\t\tresultVar $temp_frame
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $end_frame
\t\t\tsrcVar2 $temp_frame
\t\t\tresultVar $is_last_frame
\t\t\tLessEqualVar $one
\t\t\tgreaterVar $zero
\t\t}

\t\tMultiply
\t\t{
\t\t\tsrcVar1 $is_last_frame
\t\t\tsrcVar2 $new_dynamic_effect
\t\t\tresultVar $need_hide
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $need_hide
\t\t\tsrcVar2 $zero
\t\t\tresultVar $frame_hide
\t\t\tgreaterVar $no_loop
\t\t\tLessEqualVar $frame_hide
\t\t}

\t\tFrac
\t\t{
\t\t\tsrcVar1 $con_var
\t\t\tresultVar $marker_type
\t\t}

\t\tMultiply
\t\t{
\t\t\tsrcVar1 $marker_type
\t\t\tsrcVar2 $type_factor
\t\t\tresultVar $marker_type
\t\t}

\t\tInt
\t\t{
\t\t\tsrcVar1 $marker_type
\t\t\tresultVar $marker_type
\t\t}

\t\tSubtract
\t\t{
\t\t\tsrcVar1 $my_type
\t\t\tsrcVar2 $marker_type
\t\t\tresultVar $not_choose_me
\t\t}

\t\tAbs
\t\t{
\t\t\tsrcVar1 $not_choose_me
\t\t\tresultVar $not_choose_me
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $not_choose_me
\t\t\tsrcVar2 $zero
\t\t\tresultVar $frame_hide
\t\t\tgreaterVar $one
\t\t\tLessEqualVar $frame_hide
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $frame_hide
\t\t\tsrcVar2 $zero
\t\t\tresultVar $alpha
\t\t\tgreaterVar $zero
\t\t\tLessEqualVar $one
\t\t}

\t\tLessOrEqual
\t\t{
\t\t\tsrcVar1 $is_last_frame
\t\t\tsrcVar2 $zero
\t\t\tresultVar $frame
\t\t\tgreaterVar $start_frame
\t\t\tLessEqualVar $temp_frame
\t\t}
\t}
}
""".encode("utf-8")


def build_patch_vmt(tex_rel: str, my_type: int, end_frame: int, fps: int) -> bytes:
    return f"""patch
{{
\tinclude "materials/aaa_hitmarker/shared_shader.vmt"
\tinsert
\t{{
\t\t$basetexture "{tex_rel}"
\t\t$translucent 1

\t\t$my_type {my_type}
\t\t$frame_rate {fps}
\t\t$start_frame 0
\t\t$end_frame {end_frame}
\t\t$no_loop 1
\t}}
}}
""".encode("utf-8")


def build_hudlayout_res() -> bytes:
    return (
        '#base "hudlayout/aaa_hitmarker.res"\n'
        '#base "hudlayout/def.res"\n'
    ).encode("utf-8")


def build_hitmarker_panel_blocks(
    zpos: str = "-1",
    *,
    xpos: str | None = None,
    ypos: str | None = None,
) -> str:
    off = str(VGUI_PANEL_OFFSET)
    sz = str(VGUI_PANEL_SIZE)
    x_val = xpos if xpos is not None else f"c{off}"
    y_val = ypos if ypos is not None else f"c{off}"
    panels = [
        ("HitMarkerBody", "../aaa_hitmarker/hm_body"),
        ("HitMarkerHead", "../aaa_hitmarker/hm_head"),
        ("HitMarkerSiKill", "../aaa_hitmarker/hm_sikill"),
    ]
    blocks = []
    for name, img in panels:
        blocks.append(f"""\t"{name}"
\t{{
\t\t"ControlName"\t"ImagePanel"
\t\t"fieldName"\t\t"{name}"
\t\t"xpos"\t\t\t"{x_val}"
\t\t"ypos"\t\t\t"{y_val}"
\t\t"zpos"\t\t\t"{zpos}"
\t\t"wide"\t\t\t"{sz}"
\t\t"tall"\t\t\t"{sz}"
\t\t"visible"\t\t"1"
\t\t"enabled"\t\t"1"
\t\t"scaleImage"\t"1"
\t\t"autoResize"\t"0"
\t\t"pinCorner"\t\t"0"
\t\t"image"\t\t\t"{img}"
\t\t"drawcolor"\t\t"255 255 255 255"
\t}}""")
    return "\n\n".join(blocks)


def build_aaa_hitmarker_res() -> bytes:
    return (
        '// MW19 3-Tier Fluid Hitmarker ImagePanels (conflict-free vs itempickup.res)\n'
        '"Scripts/HudLayout/aaa_hitmarker.res"\n'
        '{\n' + build_hitmarker_panel_blocks(zpos="-1") + '\n}\n'
    ).encode("utf-8")


def build_vscript_nut(snd_prefix: str = "ui/aaa_hitmarker") -> bytes:
    script = """// COD MW19 3-Tier Fluid Hitmarker (White Hit / Red Headshot / Gold SI Kill) + 2D Audio
// Architecture v12 (120 FPS CurrentTime-delta + Phase Bias Proxy via hudlayout.res + name2):
//   - Type 1 (White Single X): ALL non-headshot hits (bullets, melee, fire burn, blasts, shove).
//   - Type 2 (Red Single X):   Headshot hits (CI / SI / Witch).
//   - Type 3 (Yellow Double):  Special Infected / Tank / Witch kills (overrides Red Headshot).
//   - Common Infected death events removed to keep horde spray rhythm clean.
// Chat commands: !hm (toggle), !hmtest (3-tier demo), !hmchk (inspect state)

if (!("AAA_Hitmarker" in getroottable()))
{
\t::AAA_Hitmarker <- {
\t\tCFG = {
\t\t\tenabled = true,
\t\t\tenable_visual = true,
\t\t\tenable_sound = true,
\t\t\tsound_volume = 50,
\t\t\tignore_fire_dot = false,
\t\t\tfire_cooldown = 0.11,
\t\t\tignore_shove = false,
\t\t\tsound_cooldown = 0.042,
\t\t\tpriority_hold = 0.05,
\t\t\tsnd_prefix = "__SND_PREFIX__",
\t\t\tsnd_body_files = [
__BODY_FILE_LINES__
\t\t\t],
\t\t\tsnd_head_file = "__HEAD_SFX__",
\t\t\tsnd_si_kill_file = "__SIKILL_SFX__",
\t\t\tsnd_body_pool = [
__BODY_POOL_LINES__
\t\t\t],
\t\t\tsnd_head = "__SND_PREFIX__/__HEAD_SFX__",
\t\t\tsnd_si_kill = "__SND_PREFIX__/__SIKILL_SFX__",
\t\t},

\t\tTIERS = {
\t\t\tNONE = 0,
\t\t\tBODY = 1,
\t\t\tHEAD = 2,
\t\t\tSI_KILL = 3,
\t\t},

\t\t_pointCmd = null,
\t\t_sndIdx = { body = 0, head = 0, si = 0 },

\t\t_pState = {},
\t\t_markerCount = RandomInt(10, 800),
\t\t_seq = 0,
\t\t_lastBodySnd = 0.0,
\t\t_lastHeadSnd = 0.0,
\t\t_lastKillSnd = 0.0,
\t\t_lastFireDot = -99.0,
\t\t_lastTier = 0,
\t\t_lastTierTime = 0.0,

\t\t_flushScheduled = false,
\t\t_pendingPlayer = null,
\t\t_pendingTier = 0,
\t\t_pendingHeadshot = false,
\t\t_pendingSiKill = false,

\t\t_dbgHits = 0,
\t\t_dbgVis = 0,
\t\t_dbgSnd = 0,
\t\t_dbgInfHurt = 0,
\t\t_dbgPlyHurt = 0,
\t\t_dbgFirePassed = 0,
\t\t_dbgFireBlocked = 0,
\t\t_dbgLastNonFireType = 0,
\t\t_dbgLastCmd = "",
\t\t_precachedSounds = false,
\t\t_precachedVols = {},
\t\t_clearScheduled = false,
\t\t_clearDeadline = 0.0,
\t};
}
if (!("_pState" in ::AAA_Hitmarker)) ::AAA_Hitmarker._pState <- {};
if (!("_precachedSounds" in ::AAA_Hitmarker)) ::AAA_Hitmarker._precachedSounds <- false;
if (!("_precachedVols" in ::AAA_Hitmarker)) ::AAA_Hitmarker._precachedVols <- {};
if (!("_prevSoundVol" in ::AAA_Hitmarker)) ::AAA_Hitmarker._prevSoundVol <- 50;
if (!("sound_volume" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.sound_volume <- 50;
if (!("snd_prefix" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_prefix <- "__SND_PREFIX__";
if (!("snd_body_files" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_body_files <- [
__BODY_FILE_LINES__
];
if (!("snd_head_file" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_head_file <- "__HEAD_SFX__";
if (!("snd_si_kill_file" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_si_kill_file <- "__SIKILL_SFX__";
if (!("_clearScheduled" in ::AAA_Hitmarker)) ::AAA_Hitmarker._clearScheduled <- false;
if (!("_clearDeadline" in ::AAA_Hitmarker)) ::AAA_Hitmarker._clearDeadline <- 0.0;
if (!("_lastFireDot" in ::AAA_Hitmarker)) ::AAA_Hitmarker._lastFireDot <- -99.0;
if (!("_dbgInfHurt" in ::AAA_Hitmarker)) ::AAA_Hitmarker._dbgInfHurt <- 0;
if (!("_dbgPlyHurt" in ::AAA_Hitmarker)) ::AAA_Hitmarker._dbgPlyHurt <- 0;
if (!("_dbgFirePassed" in ::AAA_Hitmarker)) ::AAA_Hitmarker._dbgFirePassed <- 0;
if (!("_dbgFireBlocked" in ::AAA_Hitmarker)) ::AAA_Hitmarker._dbgFireBlocked <- 0;
if (!("_dbgLastNonFireType" in ::AAA_Hitmarker)) ::AAA_Hitmarker._dbgLastNonFireType <- 0;
if (!("fire_cooldown" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.fire_cooldown <- 0.11;

::AAA_Hitmarker.ScheduleCode <- function(code, delay)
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

::AAA_Hitmarker.IsLocalHumanSurvivor <- function(ent)
{
\tif (ent == null || !ent.IsValid()) return false;
\tif (!ent.IsPlayer()) return false;
\tif (!ent.IsSurvivor()) return false;
\tif (IsPlayerABot(ent)) return false;
\treturn true;
};

::AAA_Hitmarker.EnsurePointCmd <- function()
{
\tlocal self = ::AAA_Hitmarker;
\tif (self._pointCmd != null && self._pointCmd.IsValid()) return self._pointCmd;
\tlocal tname = "_aaa_hm_clientcmd";
\tlocal ent = Entities.FindByName(null, tname);
\tif (ent == null || !ent.IsValid())
\t{
\t\ttry {
\t\t\tent = SpawnEntityFromTable("point_clientcommand", { targetname = tname });
\t\t} catch (e) {
\t\t\tprintl("[AAA_Hitmarker] EnsurePointCmd ERR: " + e);
\t\t}
\t}
\tself._pointCmd = ent;
\treturn ent;
};

::AAA_Hitmarker.SendClientCmd <- function(player, cmd, delay = 0.0)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal pc = self.EnsurePointCmd();
\tif (pc == null || !pc.IsValid()) return;
\tlocal target = (player != null && player.IsValid()) ? player : GetListenServerHost();
\tif (target == null || !target.IsValid()) return;
\tDoEntFire("!self", "Command", cmd, delay, target, pc);
};

::AAA_Hitmarker.NormalizeVolume <- function(vol)
{
\tlocal v = 50;
\ttry { v = vol.tointeger(); } catch (e) { v = 50; }
\tif (v == 0 || v == 25 || v == 50 || v == 75 || v == 100) return v;
\treturn 50;
};

::AAA_Hitmarker.ResolveSoundPath <- function(fileName, volOverride = null)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
\tif (v <= 0) return null;
\tlocal sub = (v == 50 || v == 100) ? "" : ("v" + v + "/");
\treturn self.CFG.snd_prefix + "/" + sub + fileName;
};

::AAA_Hitmarker.NextSoundPath <- function(kind, volOverride = null)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
\tif (v <= 0) return null;
\tself.PrecacheAudio(v);
\tif (kind == "si") return self.ResolveSoundPath(self.CFG.snd_si_kill_file, v);
\tif (kind == "head") return self.ResolveSoundPath(self.CFG.snd_head_file, v);
\tlocal arr = self.CFG.snd_body_files;
\tlocal idx = self._sndIdx.body % arr.len();
\tself._sndIdx.body = (idx + 1) % arr.len();
\treturn self.ResolveSoundPath(arr[idx], v);
};

::AAA_Hitmarker.BuildPlayCmd <- function(kind, volOverride = null)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
\tif (v <= 0) return "";
\tlocal sndPath = self.NextSoundPath(kind, v);
\tif (sndPath == null) return "";
\tif (v >= 75) return "playgamesound " + sndPath + ";playgamesound " + sndPath + ";";
\treturn "playgamesound " + sndPath + ";";
};

::AAA_Hitmarker.PrecacheAudio <- function(volOverride = null)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
\tif (v <= 0) return;
\tlocal vKey = (v == 50 || v == 100) ? "base" : ("v" + v);
\tif ((vKey in self._precachedVols) && self._precachedVols[vKey]) return;
\tlocal files = clone self.CFG.snd_body_files;
\tfiles.append(self.CFG.snd_head_file);
\tfiles.append(self.CFG.snd_si_kill_file);
\tforeach (fn in files)
\t{
\t\tlocal snd = self.ResolveSoundPath(fn, v);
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
\tself._precachedVols[vKey] <- true;
\tself._precachedSounds = true;
};

::AAA_Hitmarker.Init <- function()
{
\tlocal self = ::AAA_Hitmarker;
\tself.PrecacheAudio();
\tself.EnsurePointCmd();
};

::AAA_Hitmarker.GetPlayerState <- function(player)
{
\tlocal self = ::AAA_Hitmarker;
\tif (player == null || !player.IsValid()) return null;
\tlocal idx = player.GetEntityIndex();
\tif (!(idx in self._pState))
\t{
\t\tself._pState[idx] <- {
\t\t\tplayer = player,
\t\t\tmarkerCount = RandomInt(10, 800),
\t\t\tlastTier = 0,
\t\t\tlastTierTime = 0.0,
\t\t\tlastBodySnd = 0.0,
\t\t\tlastHeadSnd = 0.0,
\t\t\tlastKillSnd = 0.0,
\t\t\tlastFireDot = -99.0,
\t\t\tclearDeadline = 0.0,
\t\t\tpendingTier = 0,
\t\t\tpendingHeadshot = false,
\t\t\tpendingSiKill = false,
\t\t};
\t}
\tlocal st = self._pState[idx];
\tst.player = player;
\treturn st;
};

::AAA_Hitmarker.CheckClearDecimal <- function()
{
\tlocal self = ::AAA_Hitmarker;
\tself._clearScheduled = false;
\tif (!self.CFG.enabled || !self.CFG.enable_visual) return;
\tlocal now = Time();
\tlocal nextRem = -1.0;
\tforeach (_, st in self._pState)
\t{
\t\tif (st.clearDeadline <= 0.0) continue;
\t\tlocal rem = st.clearDeadline - now;
\t\tif (rem > 0.02)
\t\t{
\t\t\tif (nextRem < 0.0 || rem < nextRem) nextRem = rem;
\t\t}
\t\telse
\t\t{
\t\t\tst.clearDeadline = 0.0;
\t\t\tif (st.player != null && st.player.IsValid())
\t\t\t{
\t\t\t\tself.SendClientCmd(st.player, "name2 " + st.markerCount + ";", 0.0);
\t\t\t}
\t\t}
\t}
\tif (nextRem > 0.0)
\t{
\t\tself._clearScheduled = true;
\t\tself.ScheduleCode("::AAA_Hitmarker.CheckClearDecimal()", nextRem + 0.02);
\t}
};

::AAA_Hitmarker.Dispatch <- function(player, tier, isHeadshot, isSpecialKill)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!self.IsLocalHumanSurvivor(player)) return;
\tlocal st = self.GetPlayerState(player);
\tif (st == null) return;

\tself.Init();
\tlocal now = Time();
\tlocal cmd = "";

\tif (self.CFG.enable_visual)
\t{
\t\tlocal allowVisual = (tier >= st.lastTier) || ((now - st.lastTierTime) >= self.CFG.priority_hold);
\t\tif (allowVisual)
\t\t{
\t\t\tst.lastTier = tier;
\t\t\tst.lastTierTime = now;
\t\t\tself._lastTier = tier;
\t\t\tself._lastTierTime = now;
\t\t\tself._seq += 1;
\t\t\tself._dbgVis += 1;
\t\t\tst.markerCount = (st.markerCount % 899) + 1;
\t\t\tself._markerCount = st.markerCount;
\t\t\tlocal valStr = st.markerCount + "." + tier + "5";
\t\t\tcmd += ("name2 " + valStr + ";");
\t\t\tst.clearDeadline = now + 0.85;
\t\t\tself._clearDeadline = st.clearDeadline;
\t\t\tif (!self._clearScheduled)
\t\t\t{
\t\t\t\tself._clearScheduled = true;
\t\t\t\tself.ScheduleCode("::AAA_Hitmarker.CheckClearDecimal()", 0.86);
\t\t\t}
\t\t}
\t}

\tlocal effVol = self.NormalizeVolume(self.CFG.sound_volume);
\tif (self.CFG.enable_sound && effVol > 0)
\t{
\t\tlocal sndKind = null;
\t\tif (tier == self.TIERS.SI_KILL || isSpecialKill)
\t\t{
\t\t\tif ((now - st.lastKillSnd) >= 0.055)
\t\t\t{
\t\t\t\tst.lastKillSnd = now;
\t\t\t\tsndKind = "si";
\t\t\t}
\t\t}
\t\telse if (tier == self.TIERS.HEAD || isHeadshot)
\t\t{
\t\t\tif ((now - st.lastHeadSnd) >= 0.045)
\t\t\t{
\t\t\t\tst.lastHeadSnd = now;
\t\t\t\tsndKind = "head";
\t\t\t}
\t\t}
\t\telse if ((now - st.lastBodySnd) >= self.CFG.sound_cooldown)
\t\t{
\t\t\tst.lastBodySnd = now;
\t\t\tsndKind = "body";
\t\t}
\t\tif (sndKind != null)
\t\t{
\t\t\tlocal playCmd = self.BuildPlayCmd(sndKind, effVol);
\t\t\tif (playCmd != "")
\t\t\t{
\t\t\t\tself._dbgSnd += 1;
\t\t\t\tcmd += playCmd;
\t\t\t}
\t\t}
\t}

\tif (cmd != "")
\t{
\t\tself._dbgLastCmd = cmd;
\t\tself.SendClientCmd(player, cmd, 0.0);
\t}
};

::AAA_Hitmarker.DispatchByIndex <- function(entIdx, tier, isHeadshot, isSpecialKill)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal p = null;
\ttry { p = EntIndexToHScript(entIdx); } catch (e) {}
\tif (p == null || !p.IsValid())
\t{
\t\ttry { p = GetListenServerHost(); } catch (e2) {}
\t}
\tif (p != null && p.IsValid()) self.Dispatch(p, tier, isHeadshot, isSpecialKill);
};

::AAA_Hitmarker.FlushTick <- function()
{
\tlocal self = ::AAA_Hitmarker;
\tself._flushScheduled = false;
\tforeach (_, st in self._pState)
\t{
\t\tif (st.pendingTier <= 0) continue;
\t\tlocal p = st.player;
\t\tlocal t = st.pendingTier;
\t\tlocal hs = st.pendingHeadshot;
\t\tlocal si = st.pendingSiKill;
\t\tst.pendingTier = 0;
\t\tst.pendingHeadshot = false;
\t\tst.pendingSiKill = false;
\t\tif (p != null && p.IsValid() && t > 0)
\t\t{
\t\t\tself.Dispatch(p, t, hs, si);
\t\t}
\t}
};

::AAA_Hitmarker.QueueTrigger <- function(attacker, tier, isHeadshot = false, isSpecialKill = false)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!self.IsLocalHumanSurvivor(attacker)) return;
\tlocal st = self.GetPlayerState(attacker);
\tif (st == null) return;

\tself._dbgHits += 1;
\tif (tier > st.pendingTier) st.pendingTier = tier;
\tif (isHeadshot) st.pendingHeadshot = true;
\tif (isSpecialKill) st.pendingSiKill = true;

\tif (!self._flushScheduled)
\t{
\t\tself._flushScheduled = true;
\t\tself.ScheduleCode("::AAA_Hitmarker.FlushTick()", 0.0);
\t}
};

::AAA_Hitmarker.IsShoveDamage <- function(attacker, dmgType)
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

::AAA_Hitmarker.IsFireDotDamage <- function(dmgType, weapon = "")
{
\t// Note: In L4D2 server.dll, bit 21 (0x200000) is DMG_MELEE (NOT HL2 DMG_SLOWBURN).
\t// Real CEntityFlame/CInferno fire DOT always carries DMG_BURN (0x08; e.g. 0x10000008).
\tif ((dmgType & 0x20000002) != 0) return false;
\tif ((dmgType & 0x08) != 0) return true;
\tlocal w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
\treturn (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov");
};

::AAA_Hitmarker.CanHeadshotDamage <- function(dmgType, weapon = "", amt = 1)
{
\tlocal self = ::AAA_Hitmarker;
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

::AAA_Hitmarker.AllowHurtEvent <- function(attacker, dmgType, weapon = "")
{
\tlocal self = ::AAA_Hitmarker;
\tif (self.CFG.ignore_shove && self.IsShoveDamage(attacker, dmgType)) return false;
\tif (self.IsFireDotDamage(dmgType, weapon))
\t{
\t\tif (self.CFG.ignore_fire_dot)
\t\t{
\t\t\tself._dbgFireBlocked += 1;
\t\t\treturn false;
\t\t}
\t\tlocal now = Time();
\t\tlocal st = self.GetPlayerState(attacker);
\t\tlocal lastFd = (st != null) ? st.lastFireDot : self._lastFireDot;
\t\tif ((now - lastFd) < self.CFG.fire_cooldown)
\t\t{
\t\t\tself._dbgFireBlocked += 1;
\t\t\treturn false;
\t\t}
\t\tif (st != null) st.lastFireDot = now;
\t\tself._lastFireDot = now;
\t\tself._dbgFirePassed += 1;
\t\treturn true;
\t}
\tself._dbgLastNonFireType = dmgType;
\treturn true;
};

::AAA_Hitmarker.TryTriggerHurt <- function(attacker, params, amtKey)
{
\tlocal self = ::AAA_Hitmarker;
\tlocal dmgType = ("type" in params) ? params.type : 0;
\tlocal weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
\tlocal amt = (amtKey in params) ? params[amtKey] : 1;
\t// Allow shoves (DMG_CLUB 128) and CInferno fire ticks even when damage truncates to int 0
\tif (amt <= 0 && (dmgType & 128) == 0 && !self.IsFireDotDamage(dmgType, weapon)) return;
\tif (!self.AllowHurtEvent(attacker, dmgType, weapon)) return;

\tlocal hg = ("hitgroup" in params) ? params.hitgroup : 0;
\tlocal isHs = (hg == 1) && self.CanHeadshotDamage(dmgType, weapon, amt);
\tself.QueueTrigger(attacker, isHs ? self.TIERS.HEAD : self.TIERS.BODY, isHs, false);
};

::AAA_Hitmarker.OnGameEvent_round_start <- function(params)
{
\tlocal self = ::AAA_Hitmarker;
\tself._pointCmd = null;
\tself._pState = {};
\tself._seq += 1;
\tself._lastTier = 0;
\tself._lastTierTime = 0.0;
\tself._lastBodySnd = 0.0;
\tself._lastHeadSnd = 0.0;
\tself._lastKillSnd = 0.0;
\tself._lastFireDot = -99.0;
\tself._flushScheduled = false;
\tself._pendingPlayer = null;
\tself._pendingTier = 0;
\tself._pendingHeadshot = false;
\tself._pendingSiKill = false;
\tself._dbgHits = 0;
\tself._dbgVis = 0;
\tself._dbgSnd = 0;
\tself._dbgInfHurt = 0;
\tself._dbgPlyHurt = 0;
\tself._dbgFirePassed = 0;
\tself._dbgFireBlocked = 0;
\tself._dbgLastNonFireType = 0;
\tself._dbgLastCmd = "";
\tself._precachedSounds = false;
\tself._precachedVols = {};
\tself._clearScheduled = false;
\tself._clearDeadline = 0.0;
\tself.Init();
};

::AAA_Hitmarker.OnGameEvent_player_spawn <- function(params)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!("userid" in params)) return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tif (self.IsLocalHumanSurvivor(p))
\t{
\t\tself.Init();
\t\tlocal st = self.GetPlayerState(p);
\t\tlocal mc = (st != null) ? st.markerCount : self._markerCount;
\t\tself.SendClientCmd(p, "name2 " + mc + ";", 0.15);
\t}
};

::AAA_Hitmarker.OnGameEvent_infected_hurt <- function(params)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!("attacker" in params)) return;
\tlocal attacker = GetPlayerFromUserID(params.attacker);
\tif (!self.IsLocalHumanSurvivor(attacker)) return;
\tself._dbgInfHurt += 1;

\tself.TryTriggerHurt(attacker, params, "amount");
};

::AAA_Hitmarker.OnGameEvent_player_hurt <- function(params)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!("attacker" in params) || !("userid" in params)) return;
\tlocal attacker = GetPlayerFromUserID(params.attacker);
\tlocal victim = GetPlayerFromUserID(params.userid);
\tif (!self.IsLocalHumanSurvivor(attacker)) return;
\tif (victim == null || !victim.IsValid() || victim == attacker || victim.IsSurvivor()) return;
\tif (victim.GetZombieType() == 8 && victim.IsIncapacitated()) return;
\tself._dbgPlyHurt += 1;

\tself.TryTriggerHurt(attacker, params, "dmg_health");
};

::AAA_Hitmarker.OnGameEvent_player_incapacitated <- function(params)
{
\t// Tank death -> Tier 3 Gold Yellow SI Kill
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!("attacker" in params) || !("userid" in params)) return;
\tlocal attacker = GetPlayerFromUserID(params.attacker);
\tlocal victim = GetPlayerFromUserID(params.userid);
\tif (!self.IsLocalHumanSurvivor(attacker)) return;
\tif (victim == null || !victim.IsValid() || victim.GetZombieType() != 8) return;

\tlocal weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
\tlocal dmgType = ("type" in params) ? params.type : 0;
\tlocal isHs = self.CanHeadshotDamage(dmgType, weapon, 1) && (NetProps.GetPropInt(victim, "m_LastHitGroup") == 1);
\tself.QueueTrigger(attacker, self.TIERS.SI_KILL, isHs, true);
};

::AAA_Hitmarker.OnGameEvent_player_death <- function(params)
{
\t// ONLY Special Infected & Witch kills trigger Gold Yellow (CI deaths intentionally excluded!)
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!("attacker" in params)) return;
\tlocal attacker = GetPlayerFromUserID(params.attacker);
\tif (!self.IsLocalHumanSurvivor(attacker)) return;

\tif ("userid" in params)
\t{
\t\tlocal victim = GetPlayerFromUserID(params.userid);
\t\tif (victim == null || !victim.IsValid() || victim == attacker || victim.IsSurvivor()) return;
\t\tif (victim.GetZombieType() == 8) return; // Tank handled in player_incapacitated
\t}
\telse if ("entityid" in params)
\t{
\t\tlocal ent = EntIndexToHScript(params.entityid);
\t\tif (ent == null || !ent.IsValid() || ent.GetClassname() != "witch")
\t\t\treturn;
\t}
\telse
\t{
\t\treturn;
\t}

\tlocal isHs = ("headshot" in params) && (params.headshot == true || params.headshot == 1);
\tself.QueueTrigger(attacker, self.TIERS.SI_KILL, isHs, true);
};

::AAA_Hitmarker.OnGameEvent_witch_killed <- function(params)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!self.CFG.enabled) return;
\tif (!("userid" in params)) return;
\tlocal attacker = GetPlayerFromUserID(params.userid);
\tif (!self.IsLocalHumanSurvivor(attacker)) return;
\tlocal oneShot = ("oneshot" in params) && (params.oneshot == true || params.oneshot == 1);
\tself.QueueTrigger(attacker, self.TIERS.SI_KILL, oneShot, true);
};

::AAA_Hitmarker.RunQuickDemo <- function(p)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!self.IsLocalHumanSurvivor(p)) return;
\tlocal st = self.GetPlayerState(p);
\tif (st != null) { st.lastTier = 0; st.lastTierTime = 0.0; }
\tlocal idx = p.GetEntityIndex();
\tself.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 1, false, false)", 0.05);
\tself.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 2, true, false)", 0.40);
\tself.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 1, false, false)", 0.75);
\tself.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 3, false, true)", 1.45);
};

::AAA_Hitmarker.SyncPrefsToDmgHud <- function()
{
\tlocal self = ::AAA_Hitmarker;
\tlocal rt = getroottable();
\tif ("AAA_DmgHud" in rt && typeof(rt.AAA_DmgHud) == "table")
\t{
\t\tlocal dh = rt.AAA_DmgHud;
\t\tif ("CFG" in dh)
\t\t{
\t\t\tdh.CFG.hm_enabled <- self.CFG.enabled ? true : false;
\t\t\tdh.CFG.hm_sound <- self.CFG.enable_sound ? true : false;
\t\t\tdh.CFG.hm_vol <- self.NormalizeVolume(self.CFG.sound_volume);
\t\t}
\t\tif ("SavePrefsToDisk" in dh) dh.SavePrefsToDisk();
\t}
};

::AAA_Hitmarker.OnGameEvent_player_say <- function(params)
{
\tlocal self = ::AAA_Hitmarker;
\tif (!("userid" in params) || !("text" in params)) return;
\tlocal p = GetPlayerFromUserID(params.userid);
\tif (!self.IsLocalHumanSurvivor(p)) return;
\tlocal txt = strip(params.text.tolower());
\tif (txt == "!hm")
\t{
\t\tself.CFG.enabled = !self.CFG.enabled;
\t\tif (!self.CFG.enabled)
\t\t{
\t\t\tself._flushScheduled = false;
\t\t\tself._clearScheduled = false;
\t\t\tforeach (_, st in self._pState)
\t\t\t{
\t\t\t\tst.pendingTier = 0;
\t\t\t\tst.pendingHeadshot = false;
\t\t\t\tst.pendingSiKill = false;
\t\t\t\tst.clearDeadline = 0.0;
\t\t\t\tif (st.player != null && st.player.IsValid())
\t\t\t\t{
\t\t\t\t\tself.SendClientCmd(st.player, "name2 " + st.markerCount + ";", 0.0);
\t\t\t\t}
\t\t\t}
\t\t\tlocal stP = self.GetPlayerState(p);
\t\t\tself.SendClientCmd(p, "name2 " + ((stP != null) ? stP.markerCount : self._markerCount) + ";", 0.0);
\t\t}
\t\tself.SyncPrefsToDmgHud();
\t\tif ("AAA_DmgHud" in getroottable() && "UpdateScriptedHud" in ::AAA_DmgHud) ::AAA_DmgHud.UpdateScriptedHud(true);
\t\tClientPrint(p, 5, self.CFG.enabled ? "[Hitmarker __VERSION_TAG__] Enabled (saved)" : "[Hitmarker __VERSION_TAG__] Disabled (saved)");
\t}
\telse if (txt == "!hmsfx" || txt == "!hmsound")
\t{
\t\tlocal curV = self.NormalizeVolume(self.CFG.sound_volume);
\t\tif (self.CFG.enable_sound && curV > 0)
\t\t{
\t\t\tself._prevSoundVol <- curV;
\t\t\tself.CFG.sound_volume = 0;
\t\t\tself.CFG.enable_sound = false;
\t\t}
\t\telse
\t\t{
\t\t\tlocal restoreV = (("_prevSoundVol" in self) && self._prevSoundVol > 0) ? self.NormalizeVolume(self._prevSoundVol) : 50;
\t\t\tif (restoreV <= 0) restoreV = 50;
\t\t\tself.CFG.sound_volume = restoreV;
\t\t\tself.CFG.enable_sound = true;
\t\t}
\t\tself.SyncPrefsToDmgHud();
\t\tlocal vPct = self.NormalizeVolume(self.CFG.sound_volume);
\t\tif (self.CFG.enable_sound && vPct > 0)
\t\t{
\t\t\tlocal pCmd = self.BuildPlayCmd("body", vPct);
\t\t\tif (pCmd != "") self.SendClientCmd(p, pCmd, 0.0);
\t\t}
\t\tClientPrint(p, 5, (self.CFG.enable_sound && vPct > 0) ? format("[Hitmarker __VERSION_TAG__] Hit SFX: ON (%d%%, saved)", vPct) : "[Hitmarker __VERSION_TAG__] Hit SFX: OFF (0%%, visual X kept, saved)");
\t}
\telse if (txt == "!hmfire")
\t{
\t\tself.CFG.ignore_fire_dot = !self.CFG.ignore_fire_dot;
\t\tlocal rt = getroottable();
\t\tif ("AAA_DmgHud" in rt && "CFG" in rt.AAA_DmgHud) rt.AAA_DmgHud.CFG.ignore_fire_dot = self.CFG.ignore_fire_dot;
\t\tself.SyncPrefsToDmgHud();
\t\tClientPrint(p, 5, self.CFG.ignore_fire_dot ? "[Hitmarker __VERSION_TAG__] Fire DOT Hitmarker: OFF (saved)" : format("[Hitmarker __VERSION_TAG__] Fire DOT Hitmarker: ON (%.2fs, saved)", self.CFG.fire_cooldown));
\t}
\telse if (txt == "!hmchk")
\t{
\t\tlocal pc = (self._pointCmd != null && self._pointCmd.IsValid()) ? "OK" : "NULL";
\t\tlocal n2 = Convars.GetClientConvarValue("name2", p.GetEntityIndex());
\t\tClientPrint(p, 5, "[HM __VERSION_TAG__] on=" + (self.CFG.enabled ? 1 : 0) + " sfx=" + (self.CFG.enable_sound ? 1 : 0) + " vol=" + self.NormalizeVolume(self.CFG.sound_volume) + "% pc=" + pc + " fire=" + (self.CFG.ignore_fire_dot ? 0 : 1) + " hits=" + self._dbgHits + " vis=" + self._dbgVis + " snd=" + self._dbgSnd + " n2=" + n2);
\t\tClientPrint(p, 5, "[HM __VERSION_TAG__] inf=" + self._dbgInfHurt + " ply=" + self._dbgPlyHurt + " fOk=" + self._dbgFirePassed + " fBlk=" + self._dbgFireBlocked + " nf=" + self._dbgLastNonFireType + " last=" + self._dbgLastCmd);
\t}
\telse if (txt == "!hmtest")
\t{
\t\tlocal nBody = self.CFG.snd_body_pool.len();
\t\tClientPrint(p, 5, "[Hitmarker __VERSION_TAG__] " + nBody + "-Way Drum Body -> Head MW Crunch -> SI Helmet Thump");
\t\tlocal st = self.GetPlayerState(p);
\t\tif (st != null) { st.lastTier = 0; st.lastTierTime = 0.0; }
\t\tlocal idx = p.GetEntityIndex();
\t\tfor (local i = 0; i < nBody; i += 1)
\t\t{
\t\t\tlocal t = i * 0.22;
\t\t\tif (i == 0) self.Dispatch(p, self.TIERS.BODY, false, false);
\t\t\telse self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 1, false, false)", t);
\t\t}
\t\tself.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 2, true, false)", nBody * 0.22 + 0.20);
\t\tself.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 3, false, true)", nBody * 0.22 + 0.62);
\t}
};

::AAA_Hitmarker.PrimeHostConVar <- function()
{
\tlocal self = ::AAA_Hitmarker;
\tif (self._dbgHits > 0) return;
\tself.Init();
\tlocal p = null;
\tlocal primedAny = false;
\twhile ((p = Entities.FindByClassname(p, "player")) != null)
\t{
\t\tif (self.IsLocalHumanSurvivor(p))
\t\t{
\t\t\tlocal st = self.GetPlayerState(p);
\t\t\tself.SendClientCmd(p, "name2 " + ((st != null) ? st.markerCount : self._markerCount) + ";", 0.0);
\t\t\tprimedAny = true;
\t\t}
\t}
\tif (!primedAny)
\t{
\t\tlocal host = null;
\t\ttry { host = GetListenServerHost(); } catch (e) {}
\t\tif (self.IsLocalHumanSurvivor(host))
\t\t{
\t\t\tlocal stH = self.GetPlayerState(host);
\t\t\tself.SendClientCmd(host, "name2 " + ((stH != null) ? stH.markerCount : self._markerCount) + ";", 0.0);
\t\t}
\t}
};

::AAA_Hitmarker.EnsureHooks <- function()
{
\tlocal self = ::AAA_Hitmarker;
\t__CollectEventCallbacks(self, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
};

::AAA_Hitmarker.EnsureHooks();
::AAA_Hitmarker.Init();
if ("AAA_DmgHud" in getroottable() && "ApplyHitmarkerPrefs" in ::AAA_DmgHud) ::AAA_DmgHud.ApplyHitmarkerPrefs();
::AAA_Hitmarker.ScheduleCode("::AAA_Hitmarker.EnsureHooks(); ::AAA_Hitmarker.PrimeHostConVar();", 0.35);
::AAA_Hitmarker.ScheduleCode("::AAA_Hitmarker.EnsureHooks()", 1.25);
printl("[AAA_Hitmarker] Ready __VERSION_TAG__ (8-way Drum Body SFX + Combat-Cut Mix)");
"""
    snd_dir = snd_prefix.strip("/")
    body_pool_lines = "\n".join(f'\t\t\t\t"{snd_dir}/{name}",' for name in BODY_SFX_FILES)
    body_file_lines = "\n".join(f'\t\t\t\t"{name}",' for name in BODY_SFX_FILES)
    script = (
        script.replace("__BODY_POOL_LINES__", body_pool_lines)
        .replace("__BODY_FILE_LINES__", body_file_lines)
        .replace("__SND_PREFIX__", snd_dir)
        .replace("__HEAD_SFX__", HEAD_SFX_FILE)
        .replace("__SIKILL_SFX__", SIKILL_SFX_FILE)
        .replace("__VERSION_TAG__", VERSION_TAG)
    )
    return script.encode("utf-8")


def pack_vpk_v1(entries: dict[str, bytes], out_path: Path) -> None:
    tree: dict[str, dict[str, list[tuple[str, bytes]]]] = {}
    for rel, data in entries.items():
        rel_clean = rel.replace("\\", "/").lstrip("/")
        if "/" in rel_clean:
            dirpath, filename = rel_clean.rsplit("/", 1)
        else:
            dirpath, filename = " ", rel_clean
        if "." in filename:
            stem, ext = filename.rsplit(".", 1)
        else:
            stem, ext = filename, " "
        tree.setdefault(ext, {}).setdefault(dirpath, []).append((stem, data))

    tree_buf = bytearray()
    ordered_records: list[tuple[int, bytes]] = []

    for ext in sorted(tree.keys()):
        tree_buf.extend(ext.encode("utf-8") + b"\x00")
        dirs = tree[ext]
        for dirpath in sorted(dirs.keys()):
            tree_buf.extend(dirpath.encode("utf-8") + b"\x00")
            for stem, data in sorted(dirs[dirpath], key=lambda x: x[0]):
                tree_buf.extend(stem.encode("utf-8") + b"\x00")
                crc = zlib.crc32(data) & 0xFFFFFFFF
                entry_pos = len(tree_buf)
                tree_buf.extend(struct.pack("<IHHIIH", crc, 0, 0x7FFF, 0, len(data), 0xFFFF))
                ordered_records.append((entry_pos + 8, data))
            tree_buf.extend(b"\x00")
        tree_buf.extend(b"\x00")
    tree_buf.extend(b"\x00")

    cur_off = 0
    for off_pos, data in ordered_records:
        struct.pack_into("<I", tree_buf, off_pos, cur_off)
        cur_off += len(data)

    header = struct.pack("<III", 0x55AA1234, 1, len(tree_buf))
    tmp_path = out_path.with_suffix(".vpk.tmp")
    with open(tmp_path, "wb") as f:
        f.write(header)
        f.write(tree_buf)
        for _, data in ordered_records:
            f.write(data)
    os.replace(tmp_path, out_path)


def is_game_running() -> bool:
    r = subprocess.run(["tasklist", "/FI", "IMAGENAME eq left4dead2.exe"], capture_output=True, text=True)
    return "left4dead2.exe" in r.stdout.lower()


def build_elem00_hitmarker_vmt() -> bytes:
    """Plain UnlitGeneric float-typed Material Proxy driving 91-frame combined 3-tier Hitmarker on Elem00Im.

    Frame layout (256x256 DXT5, 91 frames total, stride = 30 per tier):
      - Frame  0:     100% transparent idle/blank frame (zero $alpha proxy needed!)
      - Frames 1..30: Tier 1 White Body X (27 active frames + 3 blank tail)
      - Frames 31..60: Tier 2 Red Headshot X (29 active frames + 1 blank tail)
      - Frames 61..90: Tier 3 Gold Double-X SI Kill (30 active frames)

    Every custom proxy var uses a decimal point so Source KeyValues assigns MATERIAL_VAR_TYPE_FLOAT.
    """
    return (
        '"UnlitGeneric"\n'
        "{\n"
        '\t"$basetexture"\t\t"vgui/aaa_dmg_hud/hitmarker_anim"\n'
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
        '\t"$raw_cv"\t\t\t0.0\n'
        '\t"$hit_count"\t\t0.0\n'
        '\t"$last_count"\t\t0.0\n'
        '\t"$frac"\t\t\t\t0.0\n'
        '\t"$tier_f"\t\t\t0.0\n'
        '\t"$tier"\t\t\t\t0.0\n'
        '\t"$delta"\t\t\t0.0\n'
        '\t"$has_delta"\t\t0.0\n'
        '\t"$has_tier"\t\t\t0.0\n'
        '\t"$trig"\t\t\t\t0.0\n'
        '\t"$start_time"\t\t-100.0\n'
        '\t"$elapsed"\t\t\t0.0\n'
        '\t"$anim_off"\t\t\t0.0\n'
        '\t"$t_idx"\t\t\t0.0\n'
        '\t"$base_frame"\t\t1.0\n'
        '\t"$active_frame"\t\t0.0\n'
        '\t"$cand_frame"\t\t0.0\n'
        "\n"
        '\t"$zero"\t\t\t\t0.0\n'
        '\t"$one"\t\t\t\t1.0\n'
        '\t"$three"\t\t\t3.0\n'
        '\t"$ten"\t\t\t\t10.0\n'
        '\t"$stride"\t\t\t30.0\n'
        f'\t"$fps"\t\t\t\t{float(ANIM_FPS):.1f}\n'
        '\t"$bias"\t\t\t\t0.15\n'
        '\t"$max_off"\t\t\t28.9\n'
        '\t"$neg_hundred"\t\t-100.0\n'
        "\n"
        "\tProxies\n"
        "\t{\n"
        '\t\tCurrentTime\n\t\t{\n\t\t\tresultVar\t"$time"\n\t\t}\n'
        '\t\tConVar\n\t\t{\n\t\t\tconvar\t\t"name2"\n\t\t\tresultVar\t"$raw_cv"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tsrcVar2\t\t"$one"\n\t\t\tresultVar\t"$raw_cv"\n\t\t}\n'
        '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tresultVar\t"$hit_count"\n\t\t}\n'
        '\t\tFrac\n\t\t{\n\t\t\tsrcVar1\t\t"$raw_cv"\n\t\t\tresultVar\t"$frac"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$frac"\n\t\t\tsrcVar2\t\t"$ten"\n\t\t\tresultVar\t"$tier_f"\n\t\t}\n'
        '\t\tInt\n\t\t{\n\t\t\tsrcVar1\t\t"$tier_f"\n\t\t\tresultVar\t"$tier"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$tier"\n\t\t\tsrcVar2\t\t\t"$three"\n\t\t\tresultVar\t\t"$tier"\n\t\t\tLessEqualVar\t"$tier"\n\t\t\tgreaterVar\t\t"$zero"\n\t\t}\n'
        '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$hit_count"\n\t\t\tsrcVar2\t\t"$last_count"\n\t\t\tresultVar\t"$delta"\n\t\t}\n'
        '\t\tAbs\n\t\t{\n\t\t\tsrcVar1\t\t"$delta"\n\t\t\tresultVar\t"$delta"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$delta"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$has_delta"\n\t\t\tLessEqualVar\t"$zero"\n\t\t\tgreaterVar\t\t"$one"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$tier"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$has_tier"\n\t\t\tLessEqualVar\t"$zero"\n\t\t\tgreaterVar\t\t"$one"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$has_delta"\n\t\t\tsrcVar2\t\t"$has_tier"\n\t\t\tresultVar\t"$trig"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$trig"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$start_time"\n\t\t\tLessEqualVar\t"$start_time"\n\t\t\tgreaterVar\t\t"$time"\n\t\t}\n'
        '\t\tEquals\n\t\t{\n\t\t\tsrcVar1\t\t"$hit_count"\n\t\t\tresultVar\t"$last_count"\n\t\t}\n'
        '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$time"\n\t\t\tsrcVar2\t\t"$start_time"\n\t\t\tresultVar\t"$elapsed"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$zero"\n\t\t\tsrcVar2\t\t\t"$elapsed"\n\t\t\tresultVar\t\t"$start_time"\n\t\t\tLessEqualVar\t"$start_time"\n\t\t\tgreaterVar\t\t"$neg_hundred"\n\t\t}\n'
        '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$time"\n\t\t\tsrcVar2\t\t"$start_time"\n\t\t\tresultVar\t"$elapsed"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$elapsed"\n\t\t\tsrcVar2\t\t"$fps"\n\t\t\tresultVar\t"$anim_off"\n\t\t}\n'
        '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$anim_off"\n\t\t\tsrcVar2\t\t"$bias"\n\t\t\tresultVar\t"$anim_off"\n\t\t}\n'
        '\t\tSubtract\n\t\t{\n\t\t\tsrcVar1\t\t"$tier"\n\t\t\tsrcVar2\t\t"$one"\n\t\t\tresultVar\t"$t_idx"\n\t\t}\n'
        '\t\tMultiply\n\t\t{\n\t\t\tsrcVar1\t\t"$t_idx"\n\t\t\tsrcVar2\t\t"$stride"\n\t\t\tresultVar\t"$base_frame"\n\t\t}\n'
        '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$base_frame"\n\t\t\tsrcVar2\t\t"$one"\n\t\t\tresultVar\t"$base_frame"\n\t\t}\n'
        '\t\tAdd\n\t\t{\n\t\t\tsrcVar1\t\t"$base_frame"\n\t\t\tsrcVar2\t\t"$anim_off"\n\t\t\tresultVar\t"$active_frame"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$anim_off"\n\t\t\tsrcVar2\t\t\t"$max_off"\n\t\t\tresultVar\t\t"$cand_frame"\n\t\t\tLessEqualVar\t"$active_frame"\n\t\t\tgreaterVar\t\t"$zero"\n\t\t}\n'
        '\t\tLessOrEqual\n\t\t{\n\t\t\tsrcVar1\t\t\t"$tier"\n\t\t\tsrcVar2\t\t\t"$zero"\n\t\t\tresultVar\t\t"$frame"\n\t\t\tLessEqualVar\t"$zero"\n\t\t\tgreaterVar\t\t"$cand_frame"\n\t\t}\n'
        "\t}\n"
        "}\n"
    ).encode("utf-8")


def _resolve_ffmpeg_exe() -> str:
    exe = shutil.which("ffmpeg")
    if exe:
        return exe
    import imageio_ffmpeg  # type: ignore[import-not-found]
    return imageio_ffmpeg.get_ffmpeg_exe()


def encode_calibrated_mp3(
    wav_path: Path,
    gain_db: float,
    min_dur_s: float = 0.20,
    out_att_db: float = 0.0,
) -> bytes:
    """Encode a lossless WAV to clean 44.1kHz mono 192kbps CBR MP3 with transparent loud mastering.

    Note: `engine.dll` (`SND_SetChannelVolume @ 0x1000d103`) hard-clamps channel gain at 255 (1.0 / 0 dB),
    so vanilla `LOUD` (`vol = 3.0`) caps at `1.0` (+4.4 dB over vanilla gunfire `0.60`, NOT +9.54 dB).
    We therefore master cleanly in float64 with a transparent soft-knee ceiling at -1.2 dBFS (preserving
    100% of the original WAV timbre with zero EQ/distortion and zero inter-sample MP3 clipping), optionally
    apply post-limiter output attenuation `out_att_db` for perceptual volume tiers (identical timbre across
    25/50/75/100%), and pad to >= 200ms (>= 8 MPEG frames) for Miles MP3 decoder safety.
    """
    import io
    import wave
    import numpy as np

    with wave.open(str(wav_path), "rb") as wf:
        ch = wf.getnchannels()
        sw = wf.getsampwidth()
        sr = wf.getframerate()
        raw = wf.readframes(wf.getnframes())
    if sw != 2:
        raise ValueError(f"Expected 16-bit PCM WAV for {wav_path}, got {sw * 8}-bit")
    sig = np.frombuffer(raw, dtype="<i2").astype(np.float64) / 32768.0
    if ch > 1:
        sig = sig.reshape(-1, ch).mean(axis=1)
    # Apply gain + transparent soft-knee limiter above 0.72 -> ceiling 0.87 (-1.2 dBFS pre-MP3 so
    # lossy MP3 MDCT reconstruction stays strictly <= 0.0 dBFS with zero inter-sample clipping)
    sig = sig * (10.0 ** (gain_db / 20.0))
    fade_in = min(len(sig) // 8, int(sr * 0.0005))
    if fade_in > 1:
        sig[:fade_in] *= np.linspace(0.0, 1.0, fade_in)
    knee = 0.72
    ceil = 0.87
    head = ceil - knee
    mag = np.abs(sig)
    over = mag > knee
    if np.any(over):
        sig[over] = np.sign(sig[over]) * (knee + head * np.tanh((mag[over] - knee) / head))
    if out_att_db < 0.0:
        sig = sig * (10.0 ** (out_att_db / 20.0))
    min_samples = int(sr * min_dur_s)
    if len(sig) < min_samples:
        sig = np.concatenate([sig, np.zeros(min_samples - len(sig), dtype=np.float64)])
    pcm = (np.clip(sig, -0.95, 0.95) * 32767.0).astype("<i2").tobytes()
    buf = io.BytesIO()
    with wave.open(buf, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm)
    ffmpeg = _resolve_ffmpeg_exe()
    cmd = [
        ffmpeg,
        "-hide_banner",
        "-loglevel",
        "error",
        "-i",
        "pipe:0",
        "-ar",
        "44100",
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
    ]
    res = subprocess.run(cmd, input=buf.getvalue(), capture_output=True, check=True)
    if len(res.stdout) < 2048:
        raise RuntimeError(f"Encoded MP3 unexpectedly small for {wav_path}: {len(res.stdout)} bytes")
    return res.stdout


def build_shared_asset_entries(
    *,
    include_hudlayout: bool = True,
    use_elem00_combined: bool = False,
    include_soundmixers: bool = True,
    use_vanilla_loud_mix: bool = False,
) -> dict[str, bytes]:
    """Build all runtime hitmarker materials, optional HUD layouts, soundmixers, VScript, and AI SFX entries."""
    if include_hudlayout and not HUDLAYOUT_DEF.is_file():
        raise FileNotFoundError(f"Missing baseline hudlayout_def.res: {HUDLAYOUT_DEF}")

    body_frames = [
        render_frame_rgba((i + 0.5) / TIERS_SPEC["body"]["frames"], "body")
        for i in range(TIERS_SPEC["body"]["frames"])
    ]
    head_frames = [
        render_frame_rgba((i + 0.5) / TIERS_SPEC["head"]["frames"], "head")
        for i in range(TIERS_SPEC["head"]["frames"])
    ]
    sikill_frames = [
        render_frame_rgba((i + 0.5) / TIERS_SPEC["sikill"]["frames"], "sikill")
        for i in range(TIERS_SPEC["sikill"]["frames"])
    ]

    snd_prefix = "loud/aaa_hitmarker" if use_vanilla_loud_mix else "ui/aaa_hitmarker"
    entries: dict[str, bytes] = {
        "scripts/vscripts/aaa_hitmarker.nut": build_vscript_nut(snd_prefix=snd_prefix),
    }
    if include_soundmixers:
        entries["scripts/soundmixers.txt"] = SOUNDMIXERS_TXT.read_bytes()
    if use_elem00_combined:
        blank = Image.new("RGBA", (VTF_SIZE, VTF_SIZE), (0, 0, 0, 0))
        stride = 30
        combined_frames: list[Image.Image] = [blank]
        for tier_frames in (body_frames, head_frames, sikill_frames):
            assert len(tier_frames) <= stride
            combined_frames.extend(tier_frames)
            combined_frames.extend([blank] * (stride - len(tier_frames)))
        assert len(combined_frames) == 91
        entries["materials/vgui/aaa_dmg_hud/hitmarker_anim.vtf"] = encode_vtf_dxt5(combined_frames)
        entries["materials/vgui/aaa_dmg_hud/hitmarker_anim.vmt"] = build_elem00_hitmarker_vmt()
    else:
        entries.update({
            "materials/aaa_hitmarker/shared_shader.vmt": build_shared_shader_vmt(),
            "materials/aaa_hitmarker/hm_body.vtf": encode_vtf_dxt5(body_frames),
            "materials/aaa_hitmarker/hm_body.vmt": build_patch_vmt(
                "aaa_hitmarker/hm_body", 1, len(body_frames), ANIM_FPS
            ),
            "materials/aaa_hitmarker/hm_head.vtf": encode_vtf_dxt5(head_frames),
            "materials/aaa_hitmarker/hm_head.vmt": build_patch_vmt(
                "aaa_hitmarker/hm_head", 2, len(head_frames), ANIM_FPS
            ),
            "materials/aaa_hitmarker/hm_sikill.vtf": encode_vtf_dxt5(sikill_frames),
            "materials/aaa_hitmarker/hm_sikill.vmt": build_patch_vmt(
                "aaa_hitmarker/hm_sikill", 3, len(sikill_frames), ANIM_FPS
            ),
        })
    if include_hudlayout:
        entries["scripts/hudlayout.res"] = build_hudlayout_res()
        entries["scripts/hudlayout/aaa_hitmarker.res"] = build_aaa_hitmarker_res()
        entries["scripts/hudlayout/def.res"] = HUDLAYOUT_DEF.read_bytes()

    for snd_name in (*BODY_SFX_FILES, HEAD_SFX_FILE, SIKILL_SFX_FILE):
        if use_vanilla_loud_mix:
            # Vanilla L4D2 `soundmixers.txt` matches substring "LOUD" with `vol = 3.0`, which
            # `engine.dll` (`SND_SetChannelVolume @ 0x1000d103`) clamps at `255` (`1.0` = +4.4 dB
            # over vanilla gunfire `0.60`, +3.1 dB over `UI` `0.70`) with ZERO soundmixers.txt
            # override. Master lossless WAVs with transparent soft-limiting up to -0.2 dBFS peak
            # so body/head/SI-kill hitmarkers cut clearly through AK-47 & Auto-Shotgun gunfire.
            wav_path = SFX_DIR / Path(snd_name).with_suffix(".wav").name
            if not wav_path.is_file():
                raise FileNotFoundError(f"Missing lossless WAV SFX source: {wav_path}")
            gain_db = 5.0 if snd_name in BODY_SFX_FILES else (3.5 if snd_name == HEAD_SFX_FILE else 2.2)
            for vol_pct, att_db in AUDIO_VOL_TIERS:
                sub = "" if vol_pct == 50 else f"v{vol_pct}/"
                entries[f"sound/{snd_prefix}/{sub}{snd_name}"] = encode_calibrated_mp3(
                    wav_path, gain_db, min_dur_s=0.20, out_att_db=att_db
                )
        else:
            snd_path = SFX_DIR / snd_name
            if not snd_path.is_file():
                raise FileNotFoundError(f"Missing AI SFX asset: {snd_path}")
            entries[f"sound/{snd_prefix}/{snd_name}"] = snd_path.read_bytes()

    return entries


def main() -> None:
    PROJECT_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEW_PNG.parent.mkdir(parents=True, exist_ok=True)

    if not HUDLAYOUT_DEF.is_file():
        raise FileNotFoundError(f"Missing baseline hudlayout_def.res: {HUDLAYOUT_DEF}")

    if not BACKUP_VPK.is_file() and MOD_VPK.is_file():
        shutil.copy2(MOD_VPK, BACKUP_VPK)

    entries: dict[str, bytes] = {}
    preview_jpg = REPO_ROOT / "assets_preview" / "main_pack_preview.jpg"
    if preview_jpg.is_file():
        entries["addonimage.jpg"] = preview_jpg.read_bytes()

    entries["addoninfo.txt"] = (
        '"AddonInfo"\n'
        '{\n'
        '\taddonSteamAppID\t\t550\n'
        f'\taddontitle\t\t"MW19 3-Tier Fluid Hitmarker & AI SFX ({VERSION_TAG})"\n'
        f'\taddonversion\t\t"{VERSION_NUM}"\n'
        '\taddonauthor\t\t"GVH / L4D2 Mod Vault"\n'
        '\taddonDescription\t"White hit / Red headshot / Gold SI Kill @ 120FPS + Stable Audio Open 1.0 custom tactical SFX."\n'
        '\taddonContent_Script\t1\n'
        '\taddonContent_Sound\t1\n'
        '}\n'
    ).encode("utf-8")

    body_frames = [render_frame_rgba((i + 0.5) / TIERS_SPEC["body"]["frames"], "body") for i in range(TIERS_SPEC["body"]["frames"])]
    head_frames = [render_frame_rgba((i + 0.5) / TIERS_SPEC["head"]["frames"], "head") for i in range(TIERS_SPEC["head"]["frames"])]
    sikill_frames = [render_frame_rgba((i + 0.5) / TIERS_SPEC["sikill"]["frames"], "sikill") for i in range(TIERS_SPEC["sikill"]["frames"])]

    # 3-row preview sheet (every 2nd frame, 14 columns x 3 rows)
    idxs = list(range(0, TIERS_SPEC["body"]["frames"], 2))
    sheet = Image.new("RGBA", (len(idxs) * VTF_SIZE, 3 * VTF_SIZE), (15, 18, 25, 255))
    for row_i, flist in enumerate([body_frames, head_frames, sikill_frames]):
        for col_i, f_i in enumerate(idxs):
            fi = min(f_i, len(flist) - 1)
            bg = Image.new("RGBA", (VTF_SIZE, VTF_SIZE), (15, 18, 25, 255))
            bg.alpha_composite(flist[fi])
            sheet.paste(bg, (col_i * VTF_SIZE, row_i * VTF_SIZE))
    sheet.save(PREVIEW_PNG)
    print(f"Saved preview sheet ({len(body_frames)} body + {len(head_frames)} head + {len(sikill_frames)} sikill @ {ANIM_FPS}fps): {PREVIEW_PNG}")

    entries.update(build_shared_asset_entries())

    if DEV_DIR.exists():
        shutil.rmtree(DEV_DIR)
    for rel, data in entries.items():
        p = DEV_DIR / rel
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)

    if is_game_running():
        pack_vpk_v1(entries, STAGED_VPK)
        idx = parse_vpk_index(STAGED_VPK)
        print(f"left4dead2.exe is RUNNING -> packed safely to STAGED_VPK: {STAGED_VPK} ({STAGED_VPK.stat().st_size:,} bytes, {len(idx['entries'])} entries)")
        print("SYNC_PENDING: Exit L4D2 and re-run build_hitmarker_vpk.py (or let assistant sync) to deploy.")
        return

    pack_vpk_v1(entries, MOD_VPK)
    if STAGED_VPK.exists():
        STAGED_VPK.unlink()
    idx = parse_vpk_index(MOD_VPK)
    print(f"Packed {MOD_VPK} ({MOD_VPK.stat().st_size:,} bytes, {len(idx['entries'])} entries)")

    if GAME_ADDONS_VPK is not None and GAME_ADDONS_VPK.parent.is_dir():
        if GAME_ADDONS_VPK.exists():
            GAME_ADDONS_VPK.unlink()
        try:
            os.link(MOD_VPK, GAME_ADDONS_VPK)
            print("Synced via NTFS hardlink:", GAME_ADDONS_VPK)
        except OSError:
            shutil.copy2(MOD_VPK, GAME_ADDONS_VPK)
            print("Synced via copy:", GAME_ADDONS_VPK)


if __name__ == "__main__":
    main()

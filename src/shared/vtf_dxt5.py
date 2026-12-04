"""Pure-Python + NumPy alpha-aware BC3 / DXT5 VTF v7.2 encoder & verifier.

Produces Source Engine VTF v7.2 textures (`IMAGE_FORMAT_DXT5 = 15`, 1 byte/pixel,
4:1 compression vs BGRA8888) specifically optimized for crisp alpha-blended UI,
crosshair hitmarkers, 3D glyphs, and animated HUD icons:

  - Dual-mode BC4 alpha block encoding per 4x4 block: tests both 8-level smooth
    interpolation (`a0 > a1`) and 6-level + exact `{0, 255}` mode (`a0 <= a1`),
    picking the lower-SSE mode and guaranteeing exact 0 on transparent pixels.
  - Alpha^2-weighted BC1 color endpoint fitting: minimizes the exact squared
    error of alpha-composited output (`a * (C - C_hat)`), ignores near-invisible
    Lanczos ringing specks (`alpha < 8`) when seeding endpoints, tests PCA +
    bounding-box + 4-pass weighted least-squares refinement (strictly monotonic
    SSE), and assigns visible-mean color to transparent edge pixels so GPU
    bilinear filtering never pulls dark fringes across strokes.
"""
from __future__ import annotations

import struct
from collections.abc import Sequence

import numpy as np
from PIL import Image

IMAGE_FORMAT_DXT5 = 15
# CLAMPS (0x4) | CLAMPT (0x8) | NOMIP (0x100) | NOLOD (0x200) | EIGHTBITALPHA (0x2000)
VTF_FLAGS_UI_DXT5 = 0x230C


def _rgb888_to_565(rgb: np.ndarray) -> np.ndarray:
    """Quantize (..., 3) float/uint8 RGB in [0, 255] to uint16 RGB565."""
    r = np.clip(np.rint(rgb[..., 0] * (31.0 / 255.0)), 0, 31).astype(np.uint16)
    g = np.clip(np.rint(rgb[..., 1] * (63.0 / 255.0)), 0, 63).astype(np.uint16)
    b = np.clip(np.rint(rgb[..., 2] * (31.0 / 255.0)), 0, 31).astype(np.uint16)
    return (r << 11) | (g << 5) | b


def _rgb565_to_888(c565: np.ndarray) -> np.ndarray:
    """Expand (...) uint16 RGB565 to (..., 3) float32 RGB in [0, 255] matching GPU hardware."""
    r5 = (c565 >> 11) & 31
    g6 = (c565 >> 5) & 63
    b5 = c565 & 31
    r8 = ((r5 << 3) | (r5 >> 2)).astype(np.float32)
    g8 = ((g6 << 2) | (g6 >> 4)).astype(np.float32)
    b8 = ((b5 << 3) | (b5 >> 2)).astype(np.float32)
    return np.stack([r8, g8, b8], axis=-1)


def _encode_alpha_blocks(alpha_blk: np.ndarray) -> np.ndarray:
    """Encode (N, 16) uint8 alpha blocks into (N, 8) uint8 BC4/DXT5 alpha blocks."""
    n = alpha_blk.shape[0]
    out = np.zeros((n, 8), dtype=np.uint8)
    if n == 0:
        return out

    af = alpha_blk.astype(np.float32)
    amin = alpha_blk.min(axis=1)
    amax = alpha_blk.max(axis=1)

    # Mode A: 8-value smooth ramp (a0 > a1; constant blocks use a0 == a1 with idx 0)
    a0_8 = amax.astype(np.float32)
    a1_8 = amin.astype(np.float32)
    pal8 = np.stack(
        [
            a0_8,
            a1_8,
            (6.0 * a0_8 + 1.0 * a1_8) / 7.0,
            (5.0 * a0_8 + 2.0 * a1_8) / 7.0,
            (4.0 * a0_8 + 3.0 * a1_8) / 7.0,
            (3.0 * a0_8 + 4.0 * a1_8) / 7.0,
            (2.0 * a0_8 + 5.0 * a1_8) / 7.0,
            (1.0 * a0_8 + 6.0 * a1_8) / 7.0,
        ],
        axis=1,
    )
    diff8 = af[:, :, None] - pal8[:, None, :]
    err8_mat = diff8 * diff8
    idx8 = np.argmin(err8_mat, axis=2).astype(np.uint64)
    sse8 = np.take_along_axis(err8_mat, idx8[:, :, None], axis=2).sum(axis=(1, 2))

    is_const = amax == amin
    idx8[is_const] = 0

    best_a0 = amax.copy()
    best_a1 = amin.copy()
    best_idx = idx8

    # Mode B: 6-value ramp + exact {0, 255} (a0 <= a1)
    mid_mask = (alpha_blk > 0) & (alpha_blk < 255)
    has_mid = mid_mask.any(axis=1)
    has_ext = ((alpha_blk == 0) | (alpha_blk == 255)).any(axis=1)
    try_6 = has_mid & has_ext & (~is_const)

    if np.any(try_6):
        sub_a = alpha_blk[try_6]
        sub_af = af[try_6]
        sub_mid = mid_mask[try_6]
        m_min = np.where(sub_mid, sub_a, 255).min(axis=1)
        m_max = np.where(sub_mid, sub_a, 0).max(axis=1)
        a0_6 = m_min.astype(np.float32)
        a1_6 = m_max.astype(np.float32)
        pal6 = np.stack(
            [
                a0_6,
                a1_6,
                (4.0 * a0_6 + 1.0 * a1_6) / 5.0,
                (3.0 * a0_6 + 2.0 * a1_6) / 5.0,
                (2.0 * a0_6 + 3.0 * a1_6) / 5.0,
                (1.0 * a0_6 + 4.0 * a1_6) / 5.0,
                np.zeros_like(a0_6),
                np.full_like(a0_6, 255.0),
            ],
            axis=1,
        )
        diff6 = sub_af[:, :, None] - pal6[:, None, :]
        err6_mat = diff6 * diff6
        idx6 = np.argmin(err6_mat, axis=2).astype(np.uint64)
        sse6 = np.take_along_axis(err6_mat, idx6[:, :, None], axis=2).sum(axis=(1, 2))

        better = sse6 < sse8[try_6]
        if np.any(better):
            t_indices = np.nonzero(try_6)[0][better]
            best_a0[t_indices] = m_min[better]
            best_a1[t_indices] = m_max[better]
            best_idx[t_indices] = idx6[better]

    out[:, 0] = best_a0
    out[:, 1] = best_a1
    bits = np.zeros(n, dtype=np.uint64)
    for p in range(16):
        bits |= (best_idx[:, p] & np.uint64(7)) << np.uint64(3 * p)
    for b in range(6):
        out[:, 2 + b] = ((bits >> np.uint64(8 * b)) & np.uint64(0xFF)).astype(np.uint8)
    return out


def _encode_color_blocks_alpha_weighted(rgb_blk: np.ndarray, alpha_blk: np.ndarray) -> np.ndarray:
    """Encode (N, 16, 3) uint8 RGB + (N, 16) uint8 alpha into (N, 8) uint8 BC1/DXT5 color blocks."""
    n = rgb_blk.shape[0]
    out = np.zeros((n, 8), dtype=np.uint8)
    if n == 0:
        return out

    rgb = rgb_blk.astype(np.float32)
    w = (alpha_blk.astype(np.float32) / 255.0) ** 2
    c_wt = np.array([1.0, 1.35, 0.75], dtype=np.float32)

    w_sum = np.maximum(w.sum(axis=1, keepdims=True), 1e-8)
    mean = (rgb * w[:, :, None]).sum(axis=1) / w_sum
    centered = rgb - mean[:, None, :]

    # Power-iteration principal axis on alpha^2-weighted covariance
    wc = centered * w[:, :, None]
    cov = np.einsum("npi,npj->nij", wc, centered)

    vis = alpha_blk > 0
    has_sig = (alpha_blk >= 8).any(axis=1, keepdims=True)
    vis_sig = np.where(has_sig, alpha_blk >= 8, vis)

    vis_max = np.where(vis_sig[:, :, None], rgb, -1.0).max(axis=1)
    vis_min = np.where(vis_sig[:, :, None], rgb, 256.0).min(axis=1)
    axis = vis_max - vis_min
    axis_norm = np.linalg.norm(axis, axis=1, keepdims=True)
    axis = np.where(axis_norm > 1e-4, axis / np.maximum(axis_norm, 1e-8), np.array([1.0, 1.0, 1.0], dtype=np.float32))
    for _ in range(4):
        nxt = np.einsum("nij,nj->ni", cov, axis)
        nn = np.linalg.norm(nxt, axis=1, keepdims=True)
        axis = np.where(nn > 1e-6, nxt / np.maximum(nn, 1e-8), axis)

    proj = np.einsum("npi,ni->np", centered, axis)
    idx_hi = np.argmax(np.where(vis_sig, proj, -1e9), axis=1)
    idx_lo = np.argmin(np.where(vis_sig, proj, 1e9), axis=1)
    ar = np.arange(n)
    end0 = rgb[ar, idx_hi].copy()
    end1 = rgb[ar, idx_lo].copy()

    t_vals = np.array([0.0, 1.0, 1.0 / 3.0, 2.0 / 3.0], dtype=np.float32)

    def _eval_pair(e0: np.ndarray, e1: np.ndarray):
        c0_q = _rgb888_to_565(e0)
        c1_q = _rgb888_to_565(e1)
        p0 = _rgb565_to_888(c0_q)
        p1 = _rgb565_to_888(c1_q)
        pal = np.stack([p0, p1, (2.0 * p0 + p1) / 3.0, (p0 + 2.0 * p1) / 3.0], axis=1)
        diff = rgb[:, :, None, :] - pal[:, None, :, :]
        dist = (diff * diff * c_wt[None, None, None, :]).sum(axis=3)
        cidx_local = np.argmin(dist, axis=2)
        min_d = np.take_along_axis(dist, cidx_local[:, :, None], axis=2)[:, :, 0]
        sse = (min_d * w).sum(axis=1)
        return c0_q, c1_q, cidx_local, sse

    best_c0, best_c1, cidx, best_sse = _eval_pair(end0, end1)

    bb_c0, bb_c1, bb_idx, bb_sse = _eval_pair(vis_max, vis_min)
    use_bb = bb_sse < best_sse
    if np.any(use_bb):
        best_c0 = np.where(use_bb, bb_c0, best_c0)
        best_c1 = np.where(use_bb, bb_c1, best_c1)
        cidx = np.where(use_bb[:, None], bb_idx, cidx)
        best_sse = np.where(use_bb, bb_sse, best_sse)

    for _ in range(4):
        t = t_vals[cidx]
        a_coef = 1.0 - t
        b_coef = t
        aa = (w * a_coef * a_coef).sum(axis=1)
        bb = (w * b_coef * b_coef).sum(axis=1)
        ab = (w * a_coef * b_coef).sum(axis=1)
        det = aa * bb - ab * ab
        rhs0 = (rgb * (w * a_coef)[:, :, None]).sum(axis=1)
        rhs1 = (rgb * (w * b_coef)[:, :, None]).sum(axis=1)
        good = det > 1e-6
        if not np.any(good):
            break
        inv_d = np.where(good, 1.0 / np.maximum(det, 1e-8), 0.0)[:, None]
        cand0 = np.clip((bb[:, None] * rhs0 - ab[:, None] * rhs1) * inv_d, 0.0, 255.0)
        cand1 = np.clip((aa[:, None] * rhs1 - ab[:, None] * rhs0) * inv_d, 0.0, 255.0)
        c0_q, c1_q, cand_idx, cand_sse = _eval_pair(cand0, cand1)
        imp = good & (cand_sse < best_sse)
        if not np.any(imp):
            break
        best_c0 = np.where(imp, c0_q, best_c0)
        best_c1 = np.where(imp, c1_q, best_c1)
        cidx = np.where(imp[:, None], cand_idx, cidx)
        best_sse = np.where(imp, cand_sse, best_sse)

    # Canonical BC3 4-color ordering (c0 >= c1; if c0 == c1 force all idx = 0)
    c0, c1 = best_c0, best_c1
    swap = c0 < c1
    if np.any(swap):
        c0_s = np.where(swap, c1, c0)
        c1_s = np.where(swap, c0, c1)
        c0, c1 = c0_s, c1_s

    p0 = _rgb565_to_888(c0)
    p1 = _rgb565_to_888(c1)
    pal = np.stack([p0, p1, (2.0 * p0 + p1) / 3.0, (p0 + 2.0 * p1) / 3.0], axis=1)
    diff = rgb[:, :, None, :] - pal[:, None, :, :]
    dist = (diff * diff * c_wt[None, None, None, :]).sum(axis=3)
    cidx_u32 = np.argmin(dist, axis=2).astype(np.uint32)

    # Fill transparent texels inside edge blocks with nearest color to visible mean
    # so GPU bilinear sampling across alpha edges avoids dark fringing.
    if np.any(~vis):
        mean_diff = mean[:, None, :] - pal
        mean_idx = np.argmin((mean_diff * mean_diff * c_wt[None, None, :]).sum(axis=2), axis=1).astype(np.uint32)
        cidx_u32 = np.where(vis, cidx_u32, mean_idx[:, None])

    eq = c0 == c1
    if np.any(eq):
        cidx_u32[eq] = 0

    out[:, 0] = (c0 & 0xFF).astype(np.uint8)
    out[:, 1] = ((c0 >> 8) & 0xFF).astype(np.uint8)
    out[:, 2] = (c1 & 0xFF).astype(np.uint8)
    out[:, 3] = ((c1 >> 8) & 0xFF).astype(np.uint8)
    bits32 = np.zeros(n, dtype=np.uint32)
    for p in range(16):
        bits32 |= (cidx_u32[:, p] & np.uint32(3)) << np.uint32(2 * p)
    for b in range(4):
        out[:, 4 + b] = ((bits32 >> np.uint32(8 * b)) & np.uint32(0xFF)).astype(np.uint8)
    return out


def encode_rgba_to_dxt5_blocks(rgba: np.ndarray) -> bytes:
    """Encode an (H, W, 4) uint8 RGBA array (H, W multiples of 4) to raw BC3/DXT5 bytes."""
    if rgba.ndim != 3 or rgba.shape[2] != 4:
        raise ValueError(f"Expected (H, W, 4) RGBA array, got {rgba.shape}")
    h, w, _ = rgba.shape
    if h % 4 != 0 or w % 4 != 0:
        raise ValueError(f"DXT5 dimensions must be multiples of 4, got {w}x{h}")
    bh, bw = h // 4, w // 4
    blocks = rgba.reshape(bh, 4, bw, 4, 4).transpose(0, 2, 1, 3, 4).reshape(bh * bw, 16, 4)
    alpha = blocks[:, :, 3]
    rgb = blocks[:, :, :3]

    out = np.zeros((bh * bw, 16), dtype=np.uint8)
    active = alpha.any(axis=1)
    if np.any(active):
        out[active, :8] = _encode_alpha_blocks(alpha[active])
        out[active, 8:] = _encode_color_blocks_alpha_weighted(rgb[active], alpha[active])
    return out.tobytes()


def decode_dxt5_blocks_to_rgba(raw: bytes, width: int, height: int) -> np.ndarray:
    """Decode raw BC3/DXT5 bytes back into an (H, W, 4) uint8 RGBA array (for verification)."""
    bh, bw = height // 4, width // 4
    n = bh * bw
    expected = n * 16
    if len(raw) != expected:
        raise ValueError(f"Expected {expected} DXT5 bytes for {width}x{height}, got {len(raw)}")
    data = np.frombuffer(raw, dtype=np.uint8).reshape(n, 16)

    a0 = data[:, 0].astype(np.float32)
    a1 = data[:, 1].astype(np.float32)
    bits48 = np.zeros(n, dtype=np.uint64)
    for b in range(6):
        bits48 |= data[:, 2 + b].astype(np.uint64) << np.uint64(8 * b)
    aidx = np.stack([((bits48 >> np.uint64(3 * p)) & np.uint64(7)).astype(np.int32) for p in range(16)], axis=1)

    pal_gt = np.stack(
        [
            a0,
            a1,
            (6 * a0 + 1 * a1) / 7.0,
            (5 * a0 + 2 * a1) / 7.0,
            (4 * a0 + 3 * a1) / 7.0,
            (3 * a0 + 4 * a1) / 7.0,
            (2 * a0 + 5 * a1) / 7.0,
            (1 * a0 + 6 * a1) / 7.0,
        ],
        axis=1,
    )
    pal_le = np.stack(
        [
            a0,
            a1,
            (4 * a0 + 1 * a1) / 5.0,
            (3 * a0 + 2 * a1) / 5.0,
            (2 * a0 + 3 * a1) / 5.0,
            (1 * a0 + 4 * a1) / 5.0,
            np.zeros_like(a0),
            np.full_like(a0, 255.0),
        ],
        axis=1,
    )
    apal = np.where((a0 > a1)[:, None], pal_gt, pal_le)
    alpha_dec = np.rint(np.take_along_axis(apal, aidx, axis=1)).clip(0, 255).astype(np.uint8)

    c0 = data[:, 8].astype(np.uint16) | (data[:, 9].astype(np.uint16) << 8)
    c1 = data[:, 10].astype(np.uint16) | (data[:, 11].astype(np.uint16) << 8)
    p0 = _rgb565_to_888(c0)
    p1 = _rgb565_to_888(c1)
    cpal = np.stack([p0, p1, (2 * p0 + p1) / 3.0, (p0 + 2 * p1) / 3.0], axis=1)
    bits32 = (
        data[:, 12].astype(np.uint32)
        | (data[:, 13].astype(np.uint32) << 8)
        | (data[:, 14].astype(np.uint32) << 16)
        | (data[:, 15].astype(np.uint32) << 24)
    )
    cidx = np.stack([((bits32 >> np.uint32(2 * p)) & np.uint32(3)).astype(np.int32) for p in range(16)], axis=1)
    rgb_dec = np.rint(np.take_along_axis(cpal, cidx[:, :, None].repeat(3, axis=2), axis=1)).clip(0, 255).astype(np.uint8)

    out_blk = np.concatenate([rgb_dec, alpha_dec[:, :, None]], axis=2)
    return out_blk.reshape(bh, bw, 4, 4, 4).transpose(0, 2, 1, 3, 4).reshape(height, width, 4)


def encode_vtf_dxt5(frames: Sequence[Image.Image], *, flags: int = VTF_FLAGS_UI_DXT5) -> bytes:
    """Encode 1+ PIL images into a VTF v7.2 DXT5 (BC3) texture (NOMIP|NOLOD|CLAMP|EIGHTBITALPHA)."""
    if not frames:
        raise ValueError("encode_vtf_dxt5 requires at least 1 frame")
    width, height = frames[0].size
    if width % 4 != 0 or height % 4 != 0:
        raise ValueError(f"VTF DXT5 size must be multiple of 4, got {width}x{height}")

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
        IMAGE_FORMAT_DXT5,
        1,          # mipmapCount
        0xFFFFFFFF, # lowResImageFormat = IMAGE_FORMAT_NONE
        0,          # lowResImageWidth
        0,          # lowResImageHeight
        1,          # depth
    )
    assert len(header) == 80, f"Unexpected VTF header size: {len(header)}"

    frame_bytes = (width // 4) * (height // 4) * 16
    chunks = [header]
    for im in frames:
        rgba_im = im.convert("RGBA")
        if rgba_im.size != (width, height):
            raise ValueError(f"Frame size mismatch: expected {(width, height)}, got {rgba_im.size}")
        blk = encode_rgba_to_dxt5_blocks(np.asarray(rgba_im, dtype=np.uint8))
        assert len(blk) == frame_bytes
        chunks.append(blk)

    blob = b"".join(chunks)
    assert len(blob) == 80 + len(frames) * frame_bytes
    return blob

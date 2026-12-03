# L4D2 3D Damage, Kills & Hitmarkers

[简体中文](README.md) | **English**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Steam Workshop](https://img.shields.io/badge/Steam%20Workshop-3849650006-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006)

120Hz 3D floating damage numbers, triple-skull persistent kill counter HUD, circular SI/Boss HP rings, and MW19-style 3-tier hitmarkers with custom tactical SFX for **Left 4 Dead 2** (pure Steam Workshop VScript, zero HUD/audio conflicts).

| Main Pack Cover | Optional Popup Menu Cover |
| :---: | :---: |
| ![Main Pack Preview](assets_preview/main_pack_preview.jpg) | ![Popup Menu Preview](assets_preview/popup_menu_preview.jpg) |

- **Steam Workshop (Main Pack)**: https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006
- **YouTube Showcase**: https://youtu.be/IZUYw4plrf8
- **Bilibili Showcase**: https://www.bilibili.com/video/BV1h5kqz2Ewg
- **Credits**: Programmer: `Gemini 4 Hydrogen & Neon` · Tester: `港村村长 (GVHBOX)`

---

## Key Features

- **120Hz 3D Floating Damage & Circular HP Rings**: Client-interpolated (`CInterpolatedVar`) `env_sprite` damage popups (white normal / red headshot), 3-tier rolling skull kill combos (Green Common / Yellow SI / Pink Tank & Witch), and 360° HP progress rings on SI & Bosses, with 3 outline styles and 3 font sizes.
- **120Hz GPU-Driven Triple-Skull Counter HUD**: Persistent campaign kill tracker with 120Hz bounce animation, automatic hiding during official & custom opening camera cutscenes (`point_viewcontrol*`), rescue-escape `dsp_player` drift protection, 5 preset anchors, 4 resolution scales (`720p/1080p/2k/4k`), and live **`↑↓←→` pixel fine-tuning (`2/4/6/8/10/20 px`)**.
- **120Hz 3-Tier MW19-Style Hitmarkers & Tactical SFX**: Combined 91-frame animated VTF hosted directly on native `Elem00Im` (`HUD_LEFT_TOP`)—white hit X (including Molotov burn ticks), red headshot X, gold double-X on SI/Boss kills—paired with 10 lossless-sourced, soft-limited tactical SFX routed via L4D2's vanilla `LOUD` mixgroup (preserving vanilla gunfire volume) with an independent SFX mute toggle (`!hmsfx`).
- **Zero-Conflict Architecture**: The main pack does **not** override `scripts/hudlayout.res`, `scripts/soundmixers.txt`, or `scripts/clientmenu.txt`—compatible with **B4BHUD 2.0**, **CSGO HUD**, **Admin Menu**, and audio/soundmixer mods out of the box.
- **Unified `!dmghud` (`!dh`) Menu & Permanent Disk Persistence**: Instant CN/EN switching on Page 1, 5 procedural DSP tactile UI button sounds, and automatic saving to `left4dead2/ems/aaa_dmg_hud_prefs.cfg`. Pairs with an optional lightweight `scripts/clientmenu.txt` popup addon using only keys `1–5` (visual divider above fixed key `5` Back/Close, no `slot6/7` binds required).
- **Scope**: Pure Steam Workshop VScript solution for **Singleplayer & Local Server host** (all co-op teammates must subscribe).

---

## Build From Source

Requires **Python 3.10+** (pure-Python VPK v1 packing + `imageio-ffmpeg` bundled FFmpeg—no Valve `vpk.exe` or external FFmpeg installation required):

```bash
pip install -r requirements.txt
python build_all.py
```

Outputs are generated under `dist/` (with unpacked mirrors under `staging/`):
- `dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.2.vpk` — Main 2-in-1 Workshop addon
- `dist/Damage_Kill_HUD_Popup_Menu_Optional_v0.0.1.vpk` — Optional native `1–5` key popup menu addon

---

## Repository Layout

```text
├── build_all.py                                # One-command builder for both VPKs
├── requirements.txt                            # Python dependencies
├── CHANGELOG.md                                # Release history
├── vscripts_readable/                          # Ready-to-read generated Squirrel 2.2 VScripts
│   ├── aaa_dmg_hud.nut                         # 3D Damage, HP rings, Triple-Skull HUD, menu & persistence
│   ├── aaa_hitmarker.nut                       # 3-Tier Hitmarker X & 8-way drum SFX controller
│   ├── director_base_addon.nut                 # Standalone Workshop autoloader
│   └── scriptedmode_addon.nut                  # Standalone scriptedmode autoloader
├── src/
│   ├── shared/
│   │   ├── vpk_writer.py                       # Pure-Python VPK v1 packer & CRC32 verifier
│   │   └── workshop_pack.py                    # Squirrel 2.2 linter & VPK build helper
│   ├── dmg_hud/
│   │   ├── build_dmg_hud_vpk.py                # Glyph/skull/ring VTF renderer, UI DSP synth & VScript builder
│   │   └── assets/                             # Vector skull.svg & stock hudscriptedmode.res template
│   ├── hitmarker/
│   │   ├── build_hitmarker_vpk.py              # 120Hz 3-tier hitmarker VTF renderer, audio master & VScript builder
│   │   └── assets/sfx/                         # 10 lossless 16-bit 44.1kHz WAV hitmarker SFX sources
│   ├── main_pack/                              # Main 2-in-1 Workshop release bundler & BBCode description
│   └── popup_menu/                             # Optional ClientMenu.txt popup addon builder & stock baseline
└── assets_preview/                             # 512x512 preview covers
```

---

## Community Porting Guide (Skeeto / SourceMod)

Licensed under **MIT**—community ports of the visuals, animation curves, or SFX to **Skeeto** or **SourceMod dedicated servers** are warmly welcomed:

- **Lossless Hitmarker Audio Sources**: [`src/hitmarker/assets/sfx/`](src/hitmarker/assets/sfx/) (`hm_body_3.wav`–`hm_body_10.wav`, `hm_head.wav`, `hm_sikill.wav`)
- **Vector & Procedural Visual Specs**:
  - Skull vector icon: [`src/dmg_hud/assets/skull.svg`](src/dmg_hud/assets/skull.svg)
  - 120Hz Hitmarker geometry & animation curves (`TIERS_SPEC`, `render_frame_rgba`): [`src/hitmarker/build_hitmarker_vpk.py`](src/hitmarker/build_hitmarker_vpk.py)
  - 3D glyph / HP ring styling & palette (`OUTLINE_STYLES`, `HUD_SKULL_COLORS`): [`src/dmg_hud/build_dmg_hud_vpk.py`](src/dmg_hud/build_dmg_hud_vpk.py)
  - Readable Squirrel runtime logic: [`vscripts_readable/`](vscripts_readable/)
- **Attribution**: Per the MIT License, please retain the copyright notice and link back to this repository & the original Steam Workshop item (`3849650006`).

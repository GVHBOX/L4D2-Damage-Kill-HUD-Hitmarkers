# L4D2 3D Damage, Kills & Hitmarkers

[简体中文](README.md) | **English**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Steam Workshop Main](https://img.shields.io/badge/Steam%20Workshop-3849650006-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006)
[![Steam Workshop Menu](https://img.shields.io/badge/Custom%20Settings%20Menu-3849992101-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849992101)

Bring modern 120Hz FPS combat feedback straight into **Left 4 Dead 2**—subscribe and play, no game-folder edits required.

| Main Pack Cover | Custom Settings Menu Cover |
| :---: | :---: |
| ![Main Pack Preview](assets_preview/main_pack_preview.jpg) | ![Custom Settings Menu Preview](assets_preview/popup_menu_preview.jpg) |

- **Steam Workshop (Main Pack)**: https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006
- **Steam Workshop (Custom Settings Menu — Optional 1–5 Key Popup)**: https://steamcommunity.com/sharedfiles/filedetails/?id=3849992101
- **YouTube Showcase**: https://youtu.be/IZUYw4plrf8
- **Bilibili Showcase**: https://www.bilibili.com/video/BV1h5kqz2Ewg
- **Credits**: Programmer: `Gemini 4 Hydrogen & Neon` · Tester: `港村村长 (GVHBOX)`

---

## Highlights & In-Game Feel

- **Crisp 3D Damage Popups & Boss HP Rings**
  - White normal damage, red headshots, and display-FPS smooth world-space popups (native client Hermite interpolation on both vanilla 30-Tick and 100-Tick servers); kills bounce a color-coded skull combo (Green = Common, Yellow = Special Infected, Pink = Tank / Witch).
  - Supports **Dual 3D Popup Styles** (**`Hybrid`** default: warm-gold anchored cumulative total on SI/Boss + compact `0.68×` mini-sparks bubbling behind, with compact fountain on Commons; or **`Fountain`** 1:1 layered arc), **3D Content Modes** (`Dmg+Skulls` / `Damage Only` / `Kill +1` / `Skulls Only`), independent **Common vs SI/Boss target filters**, **3-Tier Close-Range Anti-Occlusion** (down to `0.48×` ultra-mini glyphs/skull at melee range), **4-Tier Opacity Control** (`Auto (Fade Near)` / `100%` / `75%` / `50%`), and **3-Tier Popup Speed** (`Normal / Fast / Slow`); turning OFF 3D Damage keeps the Bottom Kill HUD and `!kills` counting in real time.
  - Special Infected, Tanks, and Witches display a 360° circular HP ring with 3 modes (**`Fade [Default]` / `Instant` / `OFF`**); choose from 3 outline styles (Light / Bold / None) and 3 text sizes.
- **Persistent Triple-Skull Kill Counter You Can Place Anywhere**
  - Tracks Common, Special, and Boss kills across the entire campaign with snappy 120Hz bounce animations and **full local co-op squad sync**.
  - Unified **indirect kill & damage attribution** covering Molotovs, Pipe Bombs, Grenade Launchers, Propane Tanks, Oxygen Tanks, Gas Cans, Firework Crates, Fuel Barrels, and multi-stage chain explosions (never steals Survivor Bot kills; zero double-counting).
  - Automatically hides during opening map cutscenes and keeps your counts intact during finale rescue escapes.
  - Offers 5 preset screen anchors, 4 resolution scales (`720p / 1080p / 2K / 4K`), and live **`↑↓←→` pixel nudging** (`2/4/6/8/10/20 px` steps) so it never overlaps your HUD.
- **3-Tier Crosshair Hitmarkers & Custom Tactical SFX**
  - White X on body/burn hits, red X on headshots, and gold double-X on SI/Boss kills—rendered cleanly at 120Hz around your crosshair with strict per-player isolation in local co-op.
  - Includes 10 lossless-mastered hitmarker sounds preserving 100% original drum timbre **without lowering vanilla weapon volume**, plus 5-tier `0%(OFF) / 25% / 50%(default) / 75% / 100%` independent volume controls with live preview for both Hitmarker and Menu UI SFX.
- **In-Game Settings Menu That Remembers Everything**
  - Type `!dh` (or `!dmghud`) in chat for a crisp **6-line color-coded sidebar reference**—toggle any item directly with `!dh 1`–`17` or short aliases (`!dh skull`, `!dh alpha`, `!dh speed`, `!dh reset`); every preference saves automatically across restarts and new campaigns.
  - With the optional **`Custom Settings Menu`** addon (powered by a zero-cheat `scripted_user_func` + `setinfo` dual-channel pipeline working in both pure vanilla `sv_cheats 0` Co-op and `VSLib` lobbies), navigate **4 intuitive feature modules** (`3D Damage` / `Bottom Kill HUD` / `Hitmarker & SFX` / `System / Language`) using only keys **`1–5`** with crisp white `[● ON]` vs grey `[○ OFF]` state badges—no keybind tweaks needed.

---

## Compatibility, Conflict-Free Design & Server Scope

| Area | Technical Details & Touched Files |
| :--- | :--- |
| **HUD Compatibility (Zero Conflict + Smart Auto-Yield)** | Does **not** override `scripts/hudlayout.res`. All 3 hitmarker tiers live on native **`Elem11Im` (`HUD_SCORE_1`)** inside `resource/ui/hud/hudscriptedmode.res`, leaving **`Slot 0` (`Elem00`) 100% untouched vanilla** (safe for single-box speedometers/timers)—**zero conflict** with **B4BHUD 2.0**, **CSGO HUD**, custom HUDs, and `itempickup.res` crosshairs. Includes a generic `HUDPlace` recorder proxy + Smart Auto-Yield (with persistent `hud_force` override) for conflicting external ScriptedMode HUDs while keeping 3D Damage, HP rings, and Hitmarkers active. |
| **VScript Framework Compatibility** | Loads strictly via `director_base_addon.nut` (no `scriptedmode_addon.nut`) with native hook registration for `HooksHub` (Left 4 Lib) → `L4D2Lxc_HOOKS` (ADS) → `VSLib` (LinGe / Admin System) plus self-healing chain fallback—coexists cleanly with **Aim Down Sight (`3576501343`)**, **LinGe Base / All-in-One**, and **Admin System (`214630948`)**. |
| **Audio & Package Footprint** | Does **not** override `scripts/soundmixers.txt` (Hitmarker SFX use vanilla `LOUD`; UI clicks use dry `ui/`, zero audio conflict). All 185 VTFs (including `0.68×` mini and `0.48×` `32×32` ultra-mini glyph & skull sprites) use custom Alpha²-weighted dual-mode **BC3/DXT5** compression—keeping the main VPK at **`~10.72 MB`** (`10.22 MiB`) with 75% less VRAM and zero frames dropped. |
| **Popup Menu Compatibility** | The main pack does **not** include `scripts/clientmenu.txt` (**zero conflict** with **Admin Menu / Admin Menu 2.0**). The popup UI is separated into `Custom_Settings_Menu` (Workshop ID `3849992101`), which only extends `scripts/clientmenu.txt` (preserving stock vote menus), works in both pure vanilla `sv_cheats 0` and `Admin System` (`VSLib`), and conflicts only with other `clientmenu.txt` addons. |
| **Singleplayer / Local / Dedicated Servers** | Pure Steam Workshop **VScript (Squirrel 2.2)** implementation: works in **Singleplayer** and **Local Server (Listen Host)** only (**all co-op teammates must subscribe**). Due to L4D2 engine rules, it **cannot run on official Valve servers or unmodded third-party dedicated servers** (see the Porting Guide below for Skeeto / SourceMod). |
| **Zero-Audio-DSP Fractional Sync & Cutscene Guard** | Encodes SI/Boss counts in the fractional part of `dsp_player` (`0.XXXYYY`) so `engine.dll` audio always reads `GetInt() == 0` (zero echo/muffling) while preserving genuine underwater/explosion DSP; auto-hides during intro cameras and preserves counts on finale escape. |
| **Config Persistence Path** | Settings are saved via L4D2's native VScript sandbox to `left4dead2/ems/aaa_dmg_hud_prefs.cfg` (written once on change, zero disk I/O during combat). |

---

## Build From Source

Requires **Python 3.10+** (pure-Python VPK v1 packing + `imageio-ffmpeg` bundled FFmpeg—no Valve `vpk.exe` or external FFmpeg installation required):

```bash
pip install -r requirements.txt
python build_all.py
```

Outputs are generated under `dist/` (with unpacked mirrors under `staging/`):
- `dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.6.vpk` — Main 2-in-1 Workshop addon (`~10.72 MB`)
- `dist/Custom_Settings_Menu_v0.0.6.vpk` — Optional native `1–5` key popup menu addon (`Custom Settings Menu`)

---

## Repository Layout

```text
├── build_all.py                                # One-command builder for both VPKs
├── requirements.txt                            # Python dependencies
├── CHANGELOG.md                                # Release history
├── vscripts_readable/                          # Ready-to-read generated Squirrel 2.2 VScripts
│   ├── aaa_dmg_hud.nut                         # 3D Damage, HP rings, Kill HUD, indirect attribution & menu
│   ├── aaa_hitmarker.nut                       # Per-player co-op isolated 3-Tier Hitmarker X & 8-way SFX
│   └── director_base_addon.nut                 # Standalone Workshop autoloader
├── src/
│   ├── shared/
│   │   ├── vpk_writer.py                       # Pure-Python VPK v1 packer & CRC32 verifier
│   │   ├── vtf_dxt5.py                         # Alpha²-weighted dual-mode BC3/DXT5 VTF v7.2 encoder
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

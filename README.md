# L4D2 3D Damage, Kills & Hitmarkers

**120Hz 3D 悬浮伤害飘字 · 三色骷髅计数 HUD · 360° 血环 · MW19 风格三阶打击反馈与定制音效**  
**120Hz 3D Floating Damage, Triple-Skull Kill HUD, Circular HP Rings & MW19-Style 3-Tier Hitmarkers for Left 4 Dead 2**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Steam Workshop](https://img.shields.io/badge/Steam%20Workshop-3849650006-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006)

| Main Pack Cover | Optional Popup Menu Cover |
| :---: | :---: |
| ![Main Pack Preview](assets_preview/main_pack_preview.jpg) | ![Popup Menu Preview](assets_preview/popup_menu_preview.jpg) |

- **Steam Workshop (Main Pack)**: https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006
- **Bilibili Showcase**: https://www.bilibili.com/video/BV1h5kqz2Ewg
- **YouTube Showcase**: https://youtu.be/IZUYw4plrf8
- **Credits**: 天才程序员 / Programmer: `Gemini 4 Hydrogen & Neon` · 测试 / Tester: `港村村长 (GVHBOX)`

---

## 核心亮点 / Key Features

### 中文
- **120Hz 3D 悬浮伤害飘字 & 圆形血环**：白字普攻 / 红字爆头，击杀弹出绿（普感）/ 黄（特感）/ 粉（Tank & Witch）连跳骷髅计数；特感、Tank、Witch 附带 360° 进度血环；支持轻描边 / 粗描边 / 无描边与小/中/大字号。
- **120Hz 三色骷髅常驻计数 HUD**：屏幕底部常驻统计，过关自动累计；开场过场动画自动隐藏（兼容官图与三方图 `point_viewcontrol*`），终章救援撤离不丢数；支持 5 种预设位置、4 档分辨率缩放（720p / 1080p / 2K / 4K）与 **`↑↓←→` 像素级微调（2/4/6/8/10/20px）**。
- **120Hz 三阶准星打击反馈 X & 定制战术音效**：常规白 X（含燃烧瓶持续跳字）、爆头红 X、特感/Boss 击杀金双 X；10 条无损源软限幅母带打击音效（走原版 `LOUD` 满格通道，不压低枪声），支持独立开关静音。
- **零冲突架构**：主包**完全不修改** `scripts/hudlayout.res`、`scripts/soundmixers.txt`、`scripts/clientmenu.txt`，可与 **B4BHUD 2.0**、**CSGO HUD**、**Admin Menu** 及绝大多数音效/混音/皮肤 Mod 零冲突共存。
- **统一 `!dmghud`（`!dh`）设置菜单 + 永久存盘**：支持中/英首页一键切换、程序 DSP 合成的 5 种按键触感音效，所有偏好自动持久化至 `left4dead2/ems/aaa_dmg_hud_prefs.cfg`（重开游戏/新开战役不重置）。配套**可选轻量弹窗扩展包**，纯 `1–5` 键操作（全页横线分割，固定 `5` 键返回/关闭，无需绑 `slot6/7`）。
- **适用范围**：纯原版 Steam 创意工坊 VScript 方案，仅限**单人模式与本地主机（Local Host）**；本地联机时队友需同步订阅。

### English
- **120Hz 3D Floating Damage & Circular HP Rings**: Client-interpolated (`CInterpolatedVar`) `env_sprite` damage popups (white normal / red headshot), 3-tier rolling skull kill combos (Green Common / Yellow SI / Pink Tank & Witch), and 360° HP progress rings on SI & Bosses, with 3 outline styles and 3 font sizes.
- **120Hz GPU-Driven Triple-Skull Counter HUD**: Persistent campaign kill tracker with 120Hz bounce animation, automatic hiding during official & custom opening camera cutscenes, rescue-escape `dsp_player` drift protection, 5 preset anchors, 4 resolution scales (`720p/1080p/2k/4k`), and live **`↑↓←→` pixel fine-tuning (`2/4/6/8/10/20 px`)**.
- **120Hz 3-Tier MW19-Style Hitmarkers & Tactical SFX**: Combined 91-frame animated VTF hosted directly on native `Elem00Im` (`HUD_LEFT_TOP`)—white hit X, red headshot X, gold double-X on SI/Boss kills—paired with 10 lossless-sourced, soft-limited tactical SFX routed via L4D2's vanilla `LOUD` mixgroup (preserving vanilla gunfire volume) with an independent SFX mute toggle (`!hmsfx`).
- **Zero-Conflict Architecture**: The main pack does **not** override `scripts/hudlayout.res`, `scripts/soundmixers.txt`, or `scripts/clientmenu.txt`—compatible with **B4BHUD 2.0**, **CSGO HUD**, **Admin Menu**, and audio/soundmixer mods out of the box.
- **Unified `!dmghud` (`!dh`) Menu & Permanent Disk Persistence**: Instant CN/EN switching on Page 1, 5 procedural DSP tactile UI button sounds, and automatic saving to `left4dead2/ems/aaa_dmg_hud_prefs.cfg`. Pairs with an optional lightweight `scripts/clientmenu.txt` popup addon using only keys `1–5` (visual divider above fixed key `5` Back/Close).
- **Scope**: Pure Steam Workshop VScript solution for **Singleplayer & Local Server host** (all co-op teammates must subscribe).

---

## 快速构建 / Build From Source

Requires **Python 3.10+** (uses pure-Python VPK v1 packing + `imageio-ffmpeg` bundled FFmpeg—no Valve `vpk.exe` or external FFmpeg installation required).

```bash
pip install -r requirements.txt
python build_all.py
```

Outputs are generated under `dist/` (and unpacked inspection trees under `staging/`):
- `dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.2.vpk` — Main 2-in-1 Workshop addon
- `dist/Damage_Kill_HUD_Popup_Menu_Optional_v0.0.1.vpk` — Optional native `1–5` key popup menu addon

---

## 目录结构 / Repository Layout

```text
├── build_all.py                                # One-command builder for both VPKs
├── requirements.txt                            # Python dependencies
├── CHANGELOG.md                                # Full bilingual release history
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

## 社区二创与服务器移植指南 / Porting Guide (Skeeto / SourceMod)

本项目以 **MIT 协议** 开源，非常欢迎社区开发者将本项目的美术风格、动画参数或音效移植到 **Skeeto**（客户端框架）或 **SourceMod**（第三方服务器 `.smx` 插件）中，让更多服务器玩家也能体验这套视觉与打击感！

Community ports to **Skeeto** or **SourceMod dedicated servers** are warmly welcomed under the MIT License:
- **Lossless Hitmarker Audio Sources**: All 10 uncompressed 16-bit 44.1kHz WAV files are directly available in [`src/hitmarker/assets/sfx/`](src/hitmarker/assets/sfx/) (`hm_body_3.wav`–`hm_body_10.wav`, `hm_head.wav`, `hm_sikill.wav`).
- **Vector & Procedural Visuals**:
  - Skull vector icon: [`src/dmg_hud/assets/skull.svg`](src/dmg_hud/assets/skull.svg)
  - 120Hz Hitmarker geometry & animation curves (`TIERS_SPEC`, `render_frame_rgba`): [`src/hitmarker/build_hitmarker_vpk.py`](src/hitmarker/build_hitmarker_vpk.py)
  - 3D glyph / HP ring styling & palette (`OUTLINE_STYLES`, `HUD_SKULL_COLORS`): [`src/dmg_hud/build_dmg_hud_vpk.py`](src/dmg_hud/build_dmg_hud_vpk.py)
  - Readable Squirrel runtime logic: [`vscripts_readable/`](vscripts_readable/)
- **Attribution**: Per the MIT License, please retain the original copyright notice and link back to this repository & the original Steam Workshop item (`3849650006`).

# Changelog — 3D Damage, Kills & Hitmarkers

Steam Workshop ID: `3849650006` (`https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006`)

---

## v0.0.3 (2026-12-03) — 零回声音频修复 + 双音效 4 档调音量 + 准星黑底与字形修复 / Zero Audio Echo Fix + 4-Tier Audio Volume + HUD & Font Fixes

### 更新内容（中文）

#### 音效与音量升级
- **彻底修复击杀特感后游戏声音出现山洞回声、发闷/发虚的 Bug**：
  - 将特感（黄）与 Boss（粉）计数在 `dsp_player` 中的同步编码由整数改为纯小数（`0.XXXYYY`，范围 `0.000000 ~ 0.999999`）。经 `engine.dll` 二进制验证，引擎音频 DSP 层 100% 只读整数部分 `GetInt()`（现恒为 `0`，完全不触发房间/山洞/水下/爆炸音频滤镜），而材质代理读取 `GetFloat()` 并在全量 100 万种组合下精确还原计数。
  - 当玩家正常触发游戏原版水下/爆炸耳鸣（`dsp_player >= 1`）时，脚本自动让位不抢占原版音效，材质代理保持当前计数不闪归零。
- **新增「打击反馈音效」与「菜单按键触感音」5 档独立音量调节（0% 关 / 25% / 50% 默认 / 75% / 100%）**：
  - 打击音效 **100% 保留原始无损鼓点 WAV 原音色（零 EQ / 零失真 / 零声音变形）**，并把默认 **50%** 校准为单声道满格 `1.0x` 原音（即此前 `100%` 的正常响度）；`75%`（`1.5x / +3.5 dB`）与 `100%`（`2.0x / +6.0 dB`）通过 `engine.dll` 32 位混音器同帧同相双通道线性叠加实现无损提响，保持 **0 `soundmixers.txt` 冲突**与开黑不串音；调至 **`0%`** 即静音，无需额外开关。
  - 菜单按键触感音默认 **50%**（`0% 关 / 25% / 50% / 75% / 100%`），调档立即试播真实音效；全部音频偏好自动永久存盘（`v=4` 配置向下兼容旧存档并自动平滑迁移旧版音量与静音状态）。
- **精简设置菜单与可选 `1–5` 键弹窗菜单（同步升级至 `v0.0.3`）**：
  - 移除无效的分项飘字开关，统一保留「**3D 伤害飘字**」总开关；移除核心开关与音效页里重复的独立音效开/关按钮（改由音量 `0%` 一体静音，更省格子），「**音效与音量**」单页精简为 `1. 打击音效音量`、`2. 菜单按键音量`、`3. 恢复默认 (50%)`、`5. << 返回`。

#### 视觉、战斗逻辑与文字修复
- **修复燃烧 Tank 期间打头导致后续燃烧伤害被污染为红色爆头反馈的 Bug**：
  - 针对 Source 引擎 `CEntityFlame` / `CInferno` 燃烧跳字沿用实体旧 `m_LastHitGroup` 的特性，在打击反馈与 3D 飘字双模块新增 `IsFireDotDamage` + `CanHeadshotDamage` 判定：燃烧/爆炸等非弹道/非近战持续伤害永远保持常规白色反馈，不再因期间子弹爆头而被误判为红 X / 爆头音效，也不再误计燃烧致死爆头数。
- **上移默认「中下」计数栏预设位置 18px（480p 虚拟坐标 `432 → 424`）**：
  - 彻底避开原版 HUD 底部队友栏的白色医疗包 `+` 图标，开箱即不遮挡。
- **加固准星打击反馈与计数栏无黑底/越界防护**：
  - 为 `resource/ui/hud/hudscriptedmode.res` 中全部 14 组槽位的文本/闪光面板锁定 `paintbackground "0"` / `bgcolor_override "0 0 0 0"`，同时为 `Elem00Im` 与 `Elem02Im..Elem14Im` 图像面板显式锁定 `fillcolor "0 0 0 0"` 与 `paintborder "0"`（保持原生 `ImagePanel` 贴图正常渲染），防止搭配修改 `ClientScheme.res` 的第三方 HUD 时在准星处闪出黑色背景层；并为 `hitmarker_anim.vmt` 增加 `$tier > 3` 越界归零保护。
- **修复过关结算与聊天提示在原版字体下出现 `?` 问号的问题**：
  - 将聊天输出中的 Unicode 中点 `·` 与 emoji `💀` 全部替换为 L4D2 原版聊天字体 100% 支持的纯 ASCII 分隔符（`/`、`|`）与纯文字；过关结算、通关战绩与 `!kills` 同步支持跟随中/英文设置自动切换语言。

### Changes (English)

#### Audio Fixes & Volume Controls
- **Fixed cave echo / muffled / fading game audio after killing Special Infected**:
  - Switched SI (Yellow) & Boss (Pink) counter encoding on `dsp_player` from integers to pure fractional values (`0.XXXYYY`, range `0.000000`–`0.999999`). Binary-verified in `engine.dll` that all Source audio DSP code reads only `GetInt()` (now permanently `0` = DSP off), while the 120Hz Material Proxy reads `GetFloat()` with 0 errors across all 1,000,000 states, and preserves genuine vanilla underwater/explosion DSP (`>= 1`) without flickering counts to 0.
- **Added 5-tier independent volume control (`0% OFF / 25% / 50% default / 75% / 100%`) for Hitmarker & Menu UI SFX**:
  - Preserves **100% of the original lossless `.wav` drum timbre** (zero EQ, zero distortion, zero timbre shift): **50% default** equals full single-channel `1.0x` output (matching the previous `100%` baseline with zero clipping), while `75%` (`1.5x / +3.5 dB`) and `100%` (`2.0x / +6.0 dB`) use phase-aligned same-tick dual-channel linear summation in `engine.dll`'s 32-bit mixer with **zero `soundmixers.txt` conflict**; setting volume to **`0%`** mutes cleanly (`!dmghud` slots `[13]/[14]` or `!hmvol` / `!uivol [0|25|50|75|100]`).
  - Menu UI tactile clicks default to **50%** (`0% OFF / 25% / 50% / 75% / 100%`) with instant audio preview; all preferences auto-save permanently (`v=4` seamlessly migrates older `v=2`/`v=3` configs).
- **Streamlined Settings & Optional `1–5` Key Popup Menu (`v0.0.3`)**:
  - Removed the redundant per-category floating-damage toggle (leaving the single master **3D Damage** toggle) and removed duplicate Audio ON/OFF buttons in favor of unified `0%`–`100%` volume controls (`Audio & Volume` subpage now cleanly fits `1. Hitmarker Vol`, `2. Menu UI Vol`, `3. Reset Default (50%)`, `5. << Back`).

#### Visual, Combat Logic & Chat Font Fixes
- **Fixed bullet headshots on a burning Tank contaminating subsequent fire burn ticks into red headshot feedback**:
  - Added unified `IsFireDotDamage` + `CanHeadshotDamage` guards across both Hitmarker and 3D Damage scripts so fire/inferno/blast ticks never inherit a victim's stale `m_LastHitGroup == 1` (`HITGROUP_HEAD`) after a bullet headshot.
- **Raised default `Bottom` Kill HUD preset by 18px (`432 → 424` in 480p VGUI coordinates)**:
  - Clears the vanilla teammate panel's white medkit `+` icon out of the box with zero overlap.
- **Hardened Hitmarker & Counter HUD against flickering black layers**:
  - Locked `paintbackground "0"` / `bgcolor_override "0 0 0 0"` on all `Elem*Data` & `Elem*Fl` panels and `fillcolor "0 0 0 0"` / `paintborder "0"` on all `Elem00Im` & `Elem02Im..Elem14Im` image panels in `resource/ui/hud/hudscriptedmode.res`, preventing third-party `ClientScheme.res` HUDs from drawing a dark box behind the crosshair hitmarker while keeping `ImagePanel` rendering intact, plus `$tier > 3` bounds clamping in `hitmarker_anim.vmt`.
- **Fixed `?` missing-glyph symbols in chapter/campaign stats & chat notices on vanilla L4D2 fonts**:
  - Replaced unsupported Unicode middle dots (`·`) and emoji (`💀`) across all `ClientPrint` messages with vanilla-safe ASCII separators (`/` and `|`), and added automatic EN/CN localization for `[Chapter Stats]`, `[Campaign Stats]`, and `!kills`.

---

## v0.0.2 (2026-12-03) — 零 HUD/音效冲突 + `!dmghud` 菜单 + 永久存盘 + 过场与撤离修复

### 更新内容（中文）

#### 兼容性与底层重构
- **彻底移除 `scripts/hudlayout.res` 覆盖**：将准星三阶 Hitmarker X（白 / 红 / 金双 X）合成 91 帧单图并迁移至 `resource/ui/hud/hudscriptedmode.res` 原生 `Elem00Im`（`HUD_LEFT_TOP`）槽位，由 `HUDSetLayout` + `HUDPlace` 驱动显隐与全宽高比精准居中，与 **B4BHUD 2.0（`Beau仿B4BHUD`）**、**CSGO HUD** 及绝大多数第三方 HUD / `itempickup.res` 自定义准星实现 **0 文件冲突共存**。
- **彻底移除 `scripts/soundmixers.txt` 覆盖**：将 10 条打击反馈音效从无损源采用透明软限幅母带校准并迁移至游戏原版内置 `LOUD` 混音通道（`sound/loud/aaa_hitmarker/`，满格 `1.0` 通道响度 + 尾部安全补帧防 Miles 截断），**不再压低原版枪声/环境音**，既能在枪林弹雨中清脆穿透，又与特感脚步增强、枪声平衡、自定义混音包及其他音效 Mod 实现 **0 文件冲突共存**。
- **加固打击反馈自动补载**：`aaa_dmg_hud.nut` 启动及开局自动补载 `aaa_hitmarker.nut`，材质代理采用全浮点变量与跨图负时间钳位保护，与 `Winter Aesthetics 2.0` 等覆写 `director_base_addon.nut` 的脚本 Mod 共存时打击反馈依然稳定生效。

#### 菜单、开关与永久保存
- **新增 `!dmghud`（简写 `!dh`）统一设置菜单 + 首页一键切中/英文**：
  - 按 `Y` 输入 `!dmghud` 或 `!dh` 即可打开实时状态设置菜单；首页直接呈现「功能开关 / 外观 / 清零本局击杀计数 / 语言切换（中文 ↔ English）」四大项，精简冗余提示与演示页，各分组均配备一键「恢复默认」，中外玩家第一页一眼就能切换语言，也支持 `!dmghud cn` / `!dmghud en` / `!伤害` 一步直达。
  - 主包内置静默弹窗回调钩子，配套**可选原生弹窗扩展包**即可仅用键盘 `1`~`5` 键点选、实时显示 `[开]/[关]` 与 `[ON]/[OFF]`；每页均用分割线把功能选项与底部固定 `5` 键隔开（所有子页 `5` 永远固定 `<< 返回`、首页 `5` 为 `关闭`，肌肉记忆完全统一），主包本身不含 `scripts/clientmenu.txt`，与 `Admin Menu` 依然保持 **0 冲突**。
  - 所有旧指令（`!dmg`、`!dmgtest`、`!hm`、`!hmtest`、`!kills`）100% 保留兼容。
- **新增独立「打击反馈音效 开/关」开关（已整合进「核心开关」）**：可在 `!dmghud` 菜单（`13` / 弹窗包「功能开关 → 核心开关」第 4 项，与 3D 飘字、计数栏、打击反馈 X 并列）或直接输入 `!hmsfx` / `!hmsound` 单独静音打击音效（切回 `[开]` 时会立刻试播一声真实命中音效方便确认），保留 120Hz 三阶准星 X 视觉反馈与其他全部功能。
- **新增底部计数栏 `↑↓←→` 像素级位置微调（6 档可调幅度）**：在「外观 → 计数栏布局 → 位置微调 → 方向移动 (↑↓←→)」下可直接按 `1/2/3/4` 实时上/下/左/右移动（聊天菜单亦支持 `u/d/l/r/step/zero`），可在上一级自由切换微调幅度（`2px / 4px / 6px / 8px / 10px / 20px`，以 1080p 为基准按分辨率等比映射）或一键偏移归零，带屏幕边界防丢失钳位，轻松避开任意第三方 HUD 元素。
- **新增菜单微触感按键音效反馈（程序 DSP 合成）**：合成 5 条同源无底噪 UI 触感音效（总计仅 ~34 KB，全员 ≥ 11 帧防 Miles 解码吞音，走原版 `ui/` 纯干声通道 `dsp=0`），按操作语义自动区分：**翻页/打开**（轻触）、**开关开启**（清脆升调，开启打击音效时直接试播命中音）、**开关关闭/退出**（沉稳降调）、**位置微调与步进**（精密棘轮滴答）、**恢复默认/清零**（双音确认），弹窗与聊天菜单全部生效。
- **新增全部设置项永久存盘（重启游戏/另开新局不重置）**：改动任意设置（3D 飘字、普感飘字、血环、计数栏开关/位置/大小/微调偏移与幅度、描边风格、字号、火烧反馈、中英文语言、打击反馈总开关、打击音效开关）时，通过 L4D2 原生沙盒接口自动写入 `left4dead2/ems/aaa_dmg_hud_prefs.cfg`（平时游戏过程 0 磁盘读写）；下次启动游戏、换图或重开回合自动恢复全部偏好，同时本局击杀计数保持独立，新开局/团灭正常清零。

#### 过场动画与 Bug 修复
- **开场相机过场自动隐藏三色骷髅 HUD**：通过检测官图 `m_bInIntro`、三方图/官图相机实体 `m_hViewEntity`（`point_viewcontrol*`）与原版隐藏标志 `m_Local.m_iHideHUD`（`HIDEHUD_ALL`），在地图开场过场动画期间自动隐藏三色骷髅计数栏与准星 HUD，动画结束交还操作权时自动显现（同时保留终章救援载具撤离时的计数显示）。
- **修复救援载具撤离时黄/粉骷髅计数被清零的 Bug**：新增 `dsp_player` 防漂移守护（`0.25s` 自动校验恢复）及 `finale_vehicle_leaving` / `finale_win` 即时重同步，防止乘机/乘船/乘车撤离过场或水下/房间音效切换改写 `dsp_player` 导致特感与高危 Boss 计数异常归零或跳数。
- **优化 `!dmg hud off` 与 Hitmarker 联动**：关闭底部三色骷髅计数栏时，`Elem00` 打击反馈槽位与 `HudScriptedMode` 保持独立开启，准星打击反馈不受影响。

### Changes (English)

#### Compatibility & Core Refactor
- **Removed `scripts/hudlayout.res` override completely**: Combined all 3 Hitmarker tiers into a 91-frame animated texture hosted on native `Elem00Im` (`HUD_LEFT_TOP`) inside `resource/ui/hud/hudscriptedmode.res`, positioned via `HUDSetLayout` + `HUDPlace`—now **zero-conflict compatible** with **B4BHUD 2.0**, **CSGO HUD**, custom HUDs, and `itempickup.res` crosshairs.
- **Removed `scripts/soundmixers.txt` override completely**: Mastered all 10 hitmarker SFX cleanly from lossless WAV sources with transparent soft-knee limiting under L4D2's built-in vanilla `LOUD` mixgroup (`sound/loud/aaa_hitmarker/`, full `1.0` channel ceiling + safe frame padding for Miles MP3 decoding), preserving vanilla gunfire/ambient audio while cutting clearly through combat with **zero conflict** against custom soundmixer, footstep, and weapon audio mods.
- **Hardened Hitmarker auto-loading & map-transition stability**: `aaa_dmg_hud.nut` automatically bootstraps `aaa_hitmarker.nut` if another addon shadows `director_base_addon.nut`, and `hitmarker_anim.vmt` uses float-typed proxy vars with negative-time clamping across map changes.

#### Unified Menu, Independent SFX Toggle & Persistent Disk Config
- **Added unified `!dmghud` (alias `!dh`) settings menu with Page 1 CN/EN toggle**:
  - Press `Y` and type `!dmghud` or `!dh` to open a streamlined Page 1 hub (Toggles / Appearance / Reset Match Stats / Language switch right on Page 1), with dedicated one-click **Reset Default** inside categories; `!dmghud en` / `!dmghud cn` also work directly. Pairs seamlessly with the optional lightweight `1`–`5` key popup addon (live `[ON]`/`[OFF]` badges, horizontal divider above key `5`, consistent muscle memory with `5` locked to `<< Back` on every subpage and `Close` on Main) while keeping the main pack 100% conflict-free with Admin Menu.
- **Added independent Hitmarker SFX ON/OFF toggle (inside Core Toggles)**: Mute hitmarker sounds via `!dmghud` (`13` / Popup `Toggles -> Core Toggles` slot 4, right alongside 3D Damage, Bottom Kill HUD, and Hitmarker X) or chat `!hmsfx` / `!hmsound` while keeping 120Hz visual X hitmarkers active (toggling ON immediately previews a hitmarker sound).
- **Added directional `↑↓←→` pixel fine-tuning for the triple-skull HUD**: Under `Appearance -> Kill HUD Layout -> Fine-Tune Pos -> Move (↑↓←→)` (or chat `u/d/l/r/step/zero`), press `1–4` to nudge Up/Down/Left/Right live with selectable step sizes (`2 / 4 / 6 / 8 / 10 / 20 px` at 1080p baseline, screen-clamped so it never goes off-screen) to clear any third-party HUD cleanly.
- **Added procedural DSP tactile UI button SFX for settings menu**: Synthesized 5 cohesive, noise-free UI feedback sounds (~34 KB total, padded to >= 11 MPEG frames for Miles MP3 stability, routed via vanilla dry `ui/` channel with `dsp=0`) mapped by action—Navigate/Open, Toggle ON (rising fifth; live hitmarker preview when enabling Hit SFX), Toggle OFF/Close (falling fifth), HUD Nudge/Step (fine detent tick), and Reset Default (warm dual chime)—active across both popup and chat menus.
- **Added permanent disk persistence for all settings**: Changing any preference writes once to `left4dead2/ems/aaa_dmg_hud_prefs.cfg` via L4D2's native VScript sandbox (zero disk I/O during gameplay). All 15 settings (including X/Y pixel offsets & step size) persist across chapters, restarts, new campaigns, and game relaunches, while match kill counters still reset cleanly on new runs/wipes.

#### Cutscene Polish & Bug Fixes
- **Auto-hide triple-skull HUD during map opening camera cutscenes**: Detects official `m_bInIntro`, `point_viewcontrol*` cameras (`m_hViewEntity`), and `HIDEHUD_ALL` (`m_Local.m_iHideHUD`) to hide `HudScriptedMode` cleanly during opening/custom intro cameras and reveal it seamlessly when gameplay begins (while keeping finale rescue escape counters visible).
- **Fixed Yellow/Pink skull counters resetting on rescue vehicle escape**: Added a lightweight `0.25s` `dsp_player` drift watchdog plus `finale_vehicle_leaving` / `finale_win` re-sync hooks so outro soundscapes/DSP transitions never clear or corrupt SI & Boss kill counts.
- **Improved `!dmg hud off` + `!hm` coordination**: Turning off the bottom triple-skull kill counter keeps `Elem00` crosshair hitmarkers active independently.

### Crowbar / Steam 改动说明（可直接复制进 Change Note）
```text
v0.0.2:
- 彻底移除 scripts/hudlayout.res 与 scripts/soundmixers.txt 覆盖：三阶准星 Hitmarker 重构至原生 Elem00 槽位，打击音效改走游戏原版内置混音通道（不再压低枪声），与 B4BHUD 2.0、CSGO HUD 及各类音效/混音 Mod 零冲突共存。
- 新增 !dmghud（简写 !dh）统一设置菜单：首页一键切中/英文，配备程序 DSP 合成的 5 种按键触感音效，支持独立关闭打击音效（!hmsfx）、各分组一键恢复默认与底部计数栏 ↑↓←→ 像素微调（2/4/6/8/10/20px），并配套可选原生 1-5 键弹窗扩展包（主包与 Admin Menu 仍为 0 冲突）。
- 新增全部设置项自动永久存盘（left4dead2/ems/aaa_dmg_hud_prefs.cfg），退出游戏、重启回合或另开新局均不再重置偏好。
- 新增开场相机动画期间自动隐藏三色骷髅 HUD（兼容官图与三方图过场镜头），动画结束后自动恢复显示。
- 修复救援载具撤离过场音效重置 dsp_player 导致黄/粉骷髅计数清零的 Bug，并加固与其他脚本 Mod 共存时的打击反馈自动补载。

- Removed both scripts/hudlayout.res and scripts/soundmixers.txt overrides: moved 3-tier Hitmarkers onto native Elem00 and calibrated SFX onto L4D2's vanilla mixgroup (preserving vanilla gunfire volume), achieving zero conflict with B4BHUD 2.0, CSGO HUD, and soundmixer/audio mods.
- Added unified !dmghud (alias !dh) settings menu with Page 1 EN/CN toggle, procedural DSP tactile button SFX, independent Hitmarker SFX mute (!hmsfx), per-category Reset Default, directional ↑↓←→ HUD pixel nudging (2/4/6/8/10/20px steps), and optional native 1-5 key popup addon support (main pack remains 0-conflict with Admin Menu).
- Added permanent disk persistence for all settings (left4dead2/ems/aaa_dmg_hud_prefs.cfg) so preferences survive game restarts, chapter restarts, and new campaigns.
- Auto-hide the triple-skull HUD during map opening camera cutscenes (both official & custom campaigns) and reveal it automatically when gameplay begins.
- Fixed Yellow (SI) & Pink (Boss) kill counters clearing during rescue vehicle escape cutscenes when L4D2 soundscapes reset dsp_player, and hardened Hitmarker auto-bootstrap against director_base_addon.nut shadowing.
```

---

## v0.0.1 (2026-12-02) — 首发版本 / Initial Release

### 更新内容（中文）
- 首发二合一整合包：3D 悬浮伤害飘字（白字普攻 / 红字爆头 / 绿黄粉骷髅连跳）、特感/Boss 360° 圆形血环、120Hz 常驻三色骷髅计数 HUD、MW19 风格三阶流体 Hitmarker X + 定制战术打击音效。
- 修复首发工坊包沿用本地 CSGO HUD 版 `hudlayout.res` 导致原版 HUD 错位的问题（已在 `v0.0.2` 进一步彻底移除 `hudlayout.res`）。

### Changes (English)
- Initial 2-in-1 Workshop release: 120Hz client-interpolated 3D floating damage & kill combos, 360° circular SI/Boss HP rings, persistent triple-skull counter HUD, and MW19-style 3-tier fluid hitmarkers with custom tactical SFX.
- Hotfixed vanilla HUD layout mismatch in initial upload (fully superseded in `v0.0.2` by removing `hudlayout.res` altogether).

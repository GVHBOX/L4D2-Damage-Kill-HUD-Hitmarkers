# Changelog — 3D Damage, Kills & Hitmarkers

Steam Workshop ID: `3849650006` (`https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006`)

---

## v0.0.6 (2026-12-06) — 3D「仅伤害」模式 + 近身 3 档防挡视野 + 4 档不透明度 + 3 档飘字速度自定义 / Damage-Only 3D Mode + 3-Tier Close-Range Anti-Occlusion + 4-Tier Opacity + 3-Tier Popup Speed

### 更新内容（中文）
- **新增 3D 显示内容第 4 档「仅伤害 (`dmg`)」**（回应 Steam 玩家 `夏目目` 反馈）：
  - `!dh 2` 与弹窗菜单 **`1. 3D 伤害飘字 → 2. 显示内容`** 升级为 4 态循环：**`伤害+骷髅 [默认] → 仅伤害 → 仅击杀+1 → 纯骷髅`**；
  - 选中 **`仅伤害`** 时仅显示 3D 伤害数字（支持累计混合与抛物线双样式），**完全隐藏头顶 3D 击杀骷髅 `+1`**；底部三色击杀计数栏、`!kills` 战绩、特感血环与准星打击反馈照常生效；
  - 新增快捷指令：`!dmg mode dmg` / `!dmg dmg` / `!dmg noskull` / `!dh dmgonly`；同步更新 **`Custom Settings Menu v0.0.6`**（所有老存档自动兼容）。
- **新增近身贴脸 3 档自动防挡视野优化**（回应 B 站玩家 `圆酥酥、` 反馈）：
  - **取消近距往镜头前拉**：贴脸（`< 110u`）不再把飘字向玩家眼球前移 `16u~22u`（`$ignorez 1` 已天然防穿模），直接消除近战距离的 1.5× 透视放大；
  - **新增 `32×32` 超迷你字模与矢量骷髅（`~0.48×` 世界高度，39 张仅 `~58 KB`）**，形成 3 档距离自适应：`>= 165u` 保持原版 `1.0×`；`115u~165u` 自动切 `0.68×` 迷你档；`< 115u` 近战/贴脸喷子自动切 **`0.48×` 超迷你档**并禁用爆头/击杀双倍弹大；
  - 修复累计混合模式贴脸暴击红闪回落暖金时的 `renderamt` 恢复逻辑（恒定保持 `255`），杜绝与 `m_nBrightness` 叠乘导致的双重变暗。
- **新增 3D 飘字不透明度 4 档自定义（`dmg_alpha`）**：
  - 支持 4 档自由切换并持久化保存：**`自动(近淡)` [默认]**（`>= 155u` 100% 满不透明，贴脸 `< 155u` 渐进柔化至 `~62%`）、**`100%`（全程不透明）**、**`75%`（轻度半透）**、**`50%`（清爽半透）**；
  - 聊天菜单入口：**`!dh 16`**（支持 `!dh alpha` / `!dh opacity`）及直达指令 **`!dmg alpha auto|100|75|50`**；
  - 弹窗菜单 **`Custom Settings Menu v0.0.6`** 将原 `1 → 4` 拆分为两页（均严格保持 `1–5` 键与 `5 = << 返回`）：**`1. 3D 伤害飘字 → 4. 外观与样式 → 4. 样式 · 透明 · 速度 → 2. 不透明度`**。
- **新增 3D 飘字速度 3 档自定义（`dmg_speed`）**：
  - 支持 **`标准`（`1.0×`，默认） / `快`（`1.35×`） / `慢`（`0.72×`）** 三档自由切换并永久保存；按物理时间倍率同步缩放抛物线初速（`×s`）、重力（`×s²`）、滞空/淡出时长及累计总伤停留窗口，快/慢档抛物线弧高与落点形状保持 100% 一致不变形；
  - 入口：聊天菜单 **`!dh 17`**（支持 `!dh speed`）、快捷指令 **`!dmg speed normal|fast|slow`**（`!dmg fast` / `!dmg slow`），以及弹窗菜单 **`1 → 4 → 4 → 3. 飘字速度`**。

### Changes (English)
- **Added 4th 3D Content Mode: `Damage Only` (`dmg`)** (in response to Steam player `夏目目`):
  - `!dh 2` and Popup Menu **`1. 3D Damage → 2. Content`** now cycle 4 states: **`Dmg+Skulls [Default] → Damage Only → Kill +1 → Skulls Only`**;
  - **`Damage Only`** shows floating 3D damage numbers (both Hybrid and Fountain styles) while **suppressing floating 3D kill skulls (`k+1`)**—Bottom Kill HUD, `!kills`, HP rings, and hitmarkers remain unaffected;
  - Added chat aliases `!dmg mode dmg` / `!dmg dmg` / `!dmg noskull` / `!dh dmgonly` and shipped matching **`Custom Settings Menu v0.0.6`** (100% backward-compatible with existing saves).
- **Added 3-Tier Close-Range Anti-Occlusion** (in response to Bilibili player `圆酥酥、`):
  - **Removed point-blank camera pull-in**: under `110u`, sprites no longer shift `16–22u` toward the camera (`$ignorez 1` already prevents clipping), eliminating 1.5× melee perspective blow-up;
  - **Added 39 supersampled `32×32` (`~0.48×` world height, `~58 KB` total) ultra-mini glyph & vector skull sprites**: `>= 165u` stays full `1.0×`, `115–165u` steps down to `0.68×` mini, and `< 115u` melee/point-blank switches to **`0.48×` ultra-mini** with double-size scale punch suppressed;
  - Preserved exact `renderamt=255` on Hybrid crit-to-gold color revert to prevent double-dimming with `m_nBrightness`.
- **Added 4-Tier 3D Popup Opacity Customization (`dmg_alpha`)**:
  - Choose and persist 4 opacity modes: **`Auto (Fade Near)` [Default]** (`100%` at `>= 155u`, smoothly fading down to `~62%` at `<= 55u`), **`100%` (Full)**, **`75%`**, or **`50%`**;
  - Chat entry: **`!dh 16`** (`!dh alpha` / `!dh opacity`) and direct commands **`!dmg alpha auto|100|75|50`**;
  - **`Custom Settings Menu v0.0.6`** splits `1 → 4` into two tidy `1–5` key pages: **`1. 3D Damage → 4. Style & HP Ring → 4. Style · Opacity · Speed → 2. Opacity`**.
- **Added 3-Tier 3D Popup Speed Customization (`dmg_speed`)**:
  - Choose and persist **`Normal` (`1.0×`, Default) / `Fast` (`1.35×`) / `Slow` (`0.72×`)**; scales parabolic velocity (`×s`), gravity (`×s²`), lifetime/fade durations, and Hybrid cumulative hold windows in lockstep so arc apex and trajectory geometry stay 100% invariant across all speeds;
  - Entry points: chat **`!dh 17`** (`!dh speed`), direct commands **`!dmg speed normal|fast|slow`** (`!dmg fast` / `!dmg slow`), and Popup Menu **`1 → 4 → 4 → 3. Popup Speed`**.

---

## v0.0.5 (2026-12-05) — 3D 飘字双样式（默认累计混合 + 1:1 紧凑抛物线）+ 0.71× 迷你字模 + 血环击杀瞬消选项 + 30-Tick 丝滑插值与近战修复 / Dual 3D Popup Styles (Hybrid Default + 1:1 Compact Fountain) + 0.71× Mini Glyphs + Instant-Clear HP Ring Option + 30-Tick Hermite Fix & Melee Fix

### 更新内容（中文）

#### 3D 伤害飘字视觉重构（玩家可自由切换）
- **新增「累计混合（`apex`，默认）」与「抛物线（`arc`）」双样式切换**：
  - **累计混合（默认）**：特感 / Tank / Witch 启用**前景暖金原位累加总伤**（`#FFE266`，原地平滑跟随移动目标，爆头/暴击瞬闪亮红并 `0.12s` 脉冲弹大回弹；跨位数自动原位扩容零闪烁；停火约 `0.88s` 或击杀后 `0.42s` 轻柔上浮淡出），第 2 发连击起从总伤后方集中涌出 **0.71× 迷你半透白字微抛叠叠乐**（一枪秒特感绝不重复弹两个数字；普通感染者自动走抛物线，尸潮视野清爽）；
  - **抛物线（可选）**：按贴图真实可见字高 1:1 标定，从目标头肩紧凑中心涌出并呈「新压旧」叠叠乐层次，最高点收紧至旧版竖排高度的一半以内；致命一击自动避让左侧 `k+1` 骷髅；
  - **新增 `0.71×` 专属迷你字模与确定性景深分层**：内置 33 张 `64×64` DXT5 迷你数字贴图（总增量仅 `~150 KB`），使贴脸打 Tank 时单发白字真正比暖金总伤小一圈；同时通过沿镜头方向确定性景深分层（暖金总伤与击杀骷髅固定最前景、白字后景按「新压旧」排布），在 `50u` 贴脸至远距全场景下保证白字永不盖住黄字且零夹心闪烁；
  - 切换入口：弹窗菜单 **`1. 3D 伤害飘字 → 4. 外观与样式 → 4. 飘字样式`**、聊天菜单 **`!dh 15`** 或快捷指令 **`!dmg style` / `!dmg apex` / `!dmg arc`**；配置文件平滑升级至 `v=5` 并完整保留原有全部偏好。

#### 特感/Boss 血环 3 态自定义 & 体验优化
- **「特感/Boss 血环」升级为 3 态循环（`渐出 [默认] / 瞬消 / 关`）**（回应 Steam 玩家 `J a k i y` 反馈）：
  - 默认保留原有的优雅渐入渐出归零反馈；选择 **`瞬消` (`instant`)** 时，特感活体照常显示血环，**击杀瞬间血环立刻消失**（告别黑色空环滞空），配合 `k+1` 骷髅更加干脆利落；
  - 切换入口：弹窗菜单 **`1. 3D 伤害飘字 → 4. 外观与样式 → 1. 特感/Boss 血环`**、聊天 **`!dh 4`** 或 **`!dmg hp fade|instant|off`**（老存档 `show_target_hp=1/0` 自动无损映射）。
- **本地建主加载预热错峰优化**：将 3D 精灵实体池预热（`EnsureWarmPool`）错峰推迟至开局 `0.85s` 并放缓每帧生成步长，避开加载画面退场与 VGUI 贴图载入主线程高峰，缓解低配/机械硬盘本地建主进图瞬间的短暂闪黑顿挫。
- **修复 30-Tick 原版服 3D 飘字卡顿、连射漏字与近战无伤害飘字**：
  - 仅在 Tick 0 实体池就位时调用 `SetOrigin()`，Tick 1 起全部位移与跟随改用 `SetLocalOrigin()`，恢复 30/60/100 Tick 全显示器帧率客户端三次 Hermite 插值，并加入 `0.055s` 全元素同步短渐入；
  - `PreparePendingTick` 区分单发连射与霰弹/近战/爆炸同帧合数，冲锋枪/步枪 30 发扫射逐发弹出不吞字；
  - 修正 `IsFireDotDamage`（`0x200008 → 0x08`）与 `CanHeadshotDamage`（`0x10200048 → 0x10000048`），彻底恢复近战普攻与近战爆头的 3D 伤害飘字与打击反馈；
  - 修复累计混合模式爆头亮红闪完回落暖金时因引擎 `rendercolor` 清零透明度导致的数字中断消失问题；
  - 升级 **`Custom Settings Menu v0.0.5`** 为 `scripted_user_func` + `setinfo` 零作弊双通道架构，并修复 `VSLib`（如 `Admin System`）下 `VSLib.Player` 对象解包异常，彻底解决纯原版单机/本地房与 VSLib 环境下弹窗菜单按 `1~4` 直接关闭的问题；
  - 补齐 `!kills` 战绩汇总中缺失的 `GetMenuLang` 辅助函数。

### Changes (English)

#### Dual 3D Damage Popup Styles (Player-Selectable)
- **Added selectable `Hybrid` (`apex`, new default) and `Fountain` (`arc`) floating damage styles**:
  - **`Hybrid` (Default)**: On Special Infected / Tank / Witch, displays a foreground **warm-gold anchored cumulative total** (`#FFE266`, smoothly tracks moving targets, flashes red + `0.12s` scale punch on headshots/crits, expands digits in-place with zero flicker, floats up and fades after `0.88s` idle / `0.42s` on kill) with compact **`0.71×` translucent mini-sparks** bubbling tightly from behind it starting on hit #2 (zero duplicate numbers on 1-shot SI kills; Common Infected cleanly use the compact parabolic fountain).
  - **`Fountain` (Optional)**: Calibrated 1:1 to real visible glyph height for a compact, layered newest-on-top parabolic cluster at less than half the old vertical height; killing blows automatically arc right to clear left-side `k+1` skulls.
  - **Built-in `0.71×` mini-glyph textures & deterministic camera-axis depth layering**: Added 33 supersampled `64×64` DXT5 mini-digit sprites (`~150 KB` total) so sparks remain genuinely smaller than the gold total even at point-blank `1×` scale, paired with strict foreground/background depth layering so white sparks never occlude the gold total or interleave at any distance (`50u` point-blank to long range).
  - Toggle via Popup Menu **`1. 3D Damage → 4. Style & HP Ring → 4. Popup Style`**, chat **`!dh 15`**, or **`!dmg style` / `!dmg apex` / `!dmg arc`** (prefs smoothly upgrade `v=4 → v=5` while preserving all existing settings).

#### 3-State HP Ring Mode & Load/Gameplay Fixes
- **Upgraded `SI / Boss HP Ring` to a 3-state cycle (`Fade [Default] / Instant / OFF`)** (in response to Steam player `J a k i y`):
  - **`Fade` (Default)** preserves the graceful empty-ring fade-out; **`Instant`** removes the HP ring immediately upon kill so no dark empty circle lingers in mid-air.
  - Switch via Popup Menu **`1 → 4 → 1`**, chat **`!dh 4`**, or **`!dmg hp fade|instant|off`** (backward-compatible with existing saves).
- **Staggered 3D sprite pool warm-up during local map load**: Deferred `EnsureWarmPool` to `0.85s` post-`round_start` with smaller per-tick batches to avoid stacking entity precaching onto the initial loading-screen-to-world VGUI texture upload frame.
- **30-Tick Hermite interpolation, melee `DMG_MELEE` (`0x200000`), Hybrid crit-flash & Popup Menu fixes**:
  - Switched Tick 1+ popup motion/tracking to `SetLocalOrigin()` for native display-FPS interpolation on 30-Tick servers, added crisp `0.055s` fade-in, prevented single-bullet bursts from coalescing in 30-Tick frames, fixed `IsFireDotDamage`/`CanHeadshotDamage` so all melee hits & headshots display popups and hitmarkers, and fixed `GetMenuLang` in `!kills` summaries;
  - Fixed Hybrid cumulative total disappearing after a red headshot flash (`KeyValue("rendercolor")` resetting alpha without restoring `renderamt`);
  - Upgraded **`Custom Settings Menu v0.0.5`** to a zero-cheat dual-channel (`scripted_user_func` + `setinfo`) pipeline and fixed `VSLib.Player` unwrapping under `VSLib` (`Admin System` / `LinGe`), resolving popup menu digits `1–4` closing without action in both pure vanilla Co-op and VSLib-modded lobbies.

---

## v0.0.4 (2026-12-04) — 体积瘦身 73.5%（DXT5 压缩）+ 多人联机同步 + ADS/LinGe/Admin 深度兼容 + 4 大模块菜单 + 间接道具击杀归属 / 73.5% Smaller VPK (DXT5) + Co-op Sync + Deep Mod Compat + 4-Pillar Menu + Unified Indirect Attribution

### 更新内容（中文）

#### 贴图与体积优化
- **全包 107 张 VTF 贴图升级为 Alpha² 加权双模式 BC3/DXT5 压缩，主包体积暴降 73.5%**：
  - 主包体积由 `39.38 MB`（`37.55 MiB`）大幅缩小至 **`10.44 MB`（`9.96 MiB`，缩小 3.77 倍）**，显存占用同步降至原来的 1/4。
  - **100% 保留原有 `256×256` / `128×128` / `64×64` 分辨率与完整 120Hz 帧数（一帧未删）**；编码器采用 Alpha² 加权最小二乘端点拟合、双模式 Alpha 块择优（透明像素保证绝对 `0` Alpha）、剔除 Lanczos 弱噪点及透明边缘可见均值防黑边处理，实机明/暗场景下边缘锐利度肉眼与原版无压缩 `BGRA8888` 几乎无异。

#### 多人本地联机修复
- **修复多人本地开黑时队友底部三色骷髅计数栏停在 `0 / 0 / 0` 不同步的问题**：
  - 将 `SyncHudConVars` 与 `RestorePacked2IfDrifted` 从仅发给房主 (`host`) 升级为同步推送给全部真人幸存者（同时继续保护房主在原版水下/爆炸 `dsp_player >= 1` 期间的音频状态）；
  - 单人模式仍严格显示个人击杀数；多人本地联机下底部计数栏聚合全队真人击杀总数，使所有队友共享的 `HudScriptedMode` 位数与居中排版 100% 对齐无前导 `0` 错位（`!kills`、过关结算与战役结算仍按每位玩家单独统计）；
  - 修复中途加入/重生的真人队友触发 `player_spawn` 时将房主计数栏临时覆盖为 `0` 的隐患，并使「清零本局击杀计数」正确同步清空全部真人玩家统计。
- **修复多人本地开黑时准星打击反馈与音效的跨玩家串扰与残余小数位问题**：
  - 将 `aaa_hitmarker.nut` 中的同帧触发队列（`QueueTrigger` / `FlushTick`）、视觉优先级冷却、三阶音效冷却、燃烧跳字冷却、`name2` 计数器与 `0.85s` 小数清零定时（`CheckClearDecimal`）全部重构为**按玩家实体索引完全隔离的状态表 `_pState[entIdx]`**；
  - 彻底杜绝多名真人玩家在同一服务器 Tick 内同时命中目标时互相覆盖/吞掉准星 X 或音效的问题；`!hmtest`、开局预初始化及关闭 `!hm` 均正确作用于对应真人玩家客户端。

#### VScript 兼容修复（ADS 机瞄 / LinGe 基础库与整合版 / Left 4 Lib / VSLib）
- **彻底修复与 `Aim Down Sight Addon [VScript]` (`3576501343`) 的隐性冲突（不标红但机瞄失效）**：
  - 移除主包多余的 `scripts/vscripts/scriptedmode_addon.nut` 入口（仅保留标准 `director_base_addon.nut`），并将 `UserConsoleCommand` 挂载延后至框架初始化之后；避免提前污染 `g_MapScript.UserConsoleCommand` 触发 `L4D2Lxc_HOOKS` 委托链 `delete g_ModeScript["UserConsoleCommand"]` 运行时异常导致 ADS 监听失效。
- **彻底修复与 `LinGe VScripts Base 基础库` (`2819659703`) 及 `LinGe 整合版` (`2587952986`) 的 `VSLib` 冲突，并实现抗覆写通用指令链**：
  - `InstallUserCmdHook()` 全面升级为原生框架直连（按 `HooksHub` (Left 4 Lib) → `L4D2Lxc_HOOKS` (ADS) → `VSLib.EasyLogic.OnUserCommand` (LinGe / Admin System) 优先级自动注册）；
  - 纯原版及未知野生 Mod 兜底升级为**函数引用自愈 + 全作用域链式转发**（`g_ModeScript → g_MapScript → getroottable()` 零遮蔽 + 防重入保护），即便遇到后加载暴力覆写 `UserConsoleCommand` 或直接挂根表的野生脚本 Mod，双方依然互不破坏。
- **零耦合通用 `HUDPlace` 坐标记忆代理 + 多槽外部 HUD 智能自动礼让（通杀全工坊同类 HUD，免玩家手动排错）**：
  - 将准星打击反馈 X 迁至 **`Slot 11`（`HUD_SCORE_1`，`Elem11`）**，同时保持最热门的 **`Slot 0`（`HUD_LEFT_TOP`，`Elem00`）** 100% 原版无修改（单槽速度表/计时器免冲突），底部三色骷髅计数栏使用 `Slot 1..10, 12..14`；
  - 移除 `hudscriptedmode.res` 中 `Elem01Data..Elem14Data` 的全透明 `fgcolor_override "0 0 0 0"` 覆写（恢复原版可读文本色，任何携带 `HUD_FLAG_NOBG` 的第三方文本 HUD 均可清晰显示原版白字并自动隐藏图像层）；
  - 新增通用 **`HUDPlace` 坐标记忆代理** 与 **`HUDSetLayout` 协作合并代理**（零特定 Mod 硬编码）：自动缓存任意第三方脚本 HUD 的实时字段与屏幕坐标，一旦检测到其他脚本 HUD（如 LinGe 排行榜、官方突变计时器或任意野生计分板）正在使用底部计数槽位，**自动临时隐藏本 Mod 底部三色计数栏并原样还原对方位置与数据**（`!dh` 菜单明确显示 `让位 / Yield` 且玩家出生后给出彩色提示；若对方 HUD 关闭则自动恢复本 Mod 计数栏；一旦玩家主动输入 `!dh 7` / 弹窗开启覆盖，自动持久化 `hud_force=1` 永久记住玩家优先偏好，换图重启不再被顶回），同时完整保留本 Mod 的 **3D 伤害飘字 + 血环 + 120Hz 准星命中 X + 打击音效**；
  - 彻底根治无过场动画地图（如 TUMTaRA 测试图）与**反复快速来回开关**时的残影/缺图标/错位 Bug（逆向 `client.dll` `CHudScriptedMode` 实证根治）：`client.dll` 中 `HUD_FLAG_NOBG (0x40)` 仅在两处生效（跳过 `ElemXXIm` 的显隐与增量位移动画，导致 `ElemXXData` 与 `ElemXXIm` 永久脱节），而原版 `cl_ideal_spec_mode` 默认值恰为 `5`（区间 `[4.0, 6.0]`，天然与本 Mod 激活区 `[4.0000, 4.9999]` 分离）。据此采用**无状态零 `NOBG` + GPU 透明空白帧**架构：为 4 张计数 VTF 贴图末尾各追加 1 帧全透明空白帧（总增量仅 `+52 KB`），材质代理在 `cl_ideal_spec_mode >= 5.0`（关闭/礼让/开局默认）时由 GPU 瞬切全透明帧；同时 VScript 自动剥离己方 13 槽（`1..10, 12..14`）上的 `HUD_FLAG_NOBG` 位（`Slot 0` 保持原版不动），令引擎在任何时候都 100% 锁步移动/缩放 `ElemXXData` 与 `ElemXXIm`——彻底无需多帧定时冲洗，支持 **`0.00s` 瞬时无限次连点互顶切换**，数学上杜绝错位、负宽消失与双层残影；手动覆盖冲突多槽 HUD 时一并隐藏/还原其 `Slot 0` 标题（不干扰非冲突单槽速度表/计时器），且仅清理己方槽位 `m_szScriptedHUDStringSet`，不再误触全局 `m_iScriptedHUDTimerMode`。

#### 新增功能、菜单重构与细节修复
- **重构可选弹窗菜单（`Custom Settings Menu v0.0.4`）为「按功能模块直觉分区」+ 引擎原生开/关状态色**：
  - 将原本分散在「功能开关 / 外观」多层的选项整合为 **4 大模块直觉入口**（首页实时展示 `1. 3D 伤害飘字 [开/关]`、`2. 底部击杀计数栏 [开/关]`、`3. 准星打击与音效 [开/关]`、`4. 通用设置 / Language`，严守 `1–5` 键且 `5` 永远为返回/关闭，所有高频选项 **2 步直达**）；
  - 利用 `CHudMenu` 原生 `"Labels" "0"` + `>>` / `//` 分色机制（**0 `ClientScheme.res` 改动、0 HUD 冲突**），全菜单统一纯白色排版：**`[● 开]` / 音量 > 0% 为纯亮白**，**`[○ 关]` / 0% 静音为灰色**（搭配实心/空心圆点双重标识，按数字键随时可点）；
  - 聊天栏设置菜单（`!dh`）同步重构为 **6 行左分栏彩色速查表**（`飘字 |` / `外观 |` / `计数 |` / `打击 |` / `系统 |` 严格顺序编号 `1~14` + `0` + `!dh reset`，原生亮绿 `开` / 橙黄 `关`），并取消旧版 30 秒裸数字拦截（杜绝开黑聊天扣 `1` 误触），直接输 `!dh 编号` 或语义短词（如 `!dh skull` / `!dh reset`）随时切换。
- **恢复并增强「普通感染者 vs 特感/Boss」3D 飘字独立开关**（回应 Steam 玩家 `糯米饭团` 反馈）：
  - 在 **`1. 3D 伤害飘字 → 3. 生效目标`** 提供 `[全部 / 仅特感/Boss / 仅普通感染者]`（支持中/英文与永久存盘，聊天指令 `!dh 3` / `!dh target`）；
  - 支持聊天指令：`!dmg common`（切换，或 `!dmg common on|off`）、`!dmg si`（切换，或 `!dmg si on|off`）、`!dmg target all|si|common`；隐藏对应目标 3D 飘字时仍正常计入底部三色计数栏与 `!kills` 战绩统计。
- **新增「3D 飘字内容模式：伤害+骷髅 / 仅击杀+1 / 纯骷髅」**（回应 Steam 玩家 `努估誰悠鳥` 反馈）：
  - 在 **`1. 3D 伤害飘字 → 2. 显示内容`** 提供 `[伤害+骷髅 / 仅击杀+1 / 纯骷髅]`（聊天指令 `!dh 2` / `!dh skull`，支持中/英文与永久存盘）；
  - 切换为 **`纯骷髅` (`skull`)** 时完全隐藏所有伤害数字与 `+1` 连杀数字，仅在击杀目标正上方弹出对应颜色的 3D 骷髅图标（绿普感 / 黄特感 / 粉 Boss），且每个击杀独立漂浮不互顶；切换为 **`仅击杀+1` (`kill`)** 时隐藏伤害数字、仅居中保留彩色连杀计数；
  - 新增快捷聊天指令：`!dmg skull`（一键切换纯骷髅与默认）、`!dmg mode all|kill|skull`、`!dmg num on|off`。
- **修复关闭「3D 伤害飘字」时底部三色计数栏停止计数的问题**：
  - 将击杀事件、伤害累计与爆头统计从 3D 飘字总开关 `CFG.enabled` 中解耦：玩家关闭 3D 飘字后（零 3D 精灵实体开销），**底部三色骷髅计数栏、`!kills` 战绩与过关/通关结算依然实时准确计数**。
- **全面升级间接伤害与击杀归因引擎（燃烧瓶 / 土制炸弹 / 榴弹 / 煤气罐 / 氧气瓶 / 红色油桶 / 烟花箱 / 场景大油桶 / 连锁引爆）**：
  - 经 `server.dll`（`Witch::Event_Killed`、`Infected::Event_Killed`、`entity_killed`、`break_prop`）实证：火焰持续灼烧（`CEntityFlame`）、爆炸道具（`propanecanister` / `oxygentank` / `gascan` / `fireworkcrate` / `prop_fuel_barrel`）及连锁引爆在击杀普感、特感、Witch 与 Tank 时，原生事件的 `attacker / userid` 常为 `0` 或 `-1`，此前存在漏计与漏弹飘字/反馈的判定疏漏；
  - 新增统一间接归因管线：联动监听 `break_prop` / `break_breakable` / `entity_killed` / `molotov_thrown` / `weapon_fire`（仅过滤投掷物与榴弹）/ `hegrenade_detonate`（含精确爆点坐标 `x/y/z` 与 `prop_fuel_barrel`/`molotov_projectile` 火源绑定）/ `witch_harasser_set`，结合 `m_hThrower`、`m_hAttacker`、`m_hBreaker`、`m_hPhysicsAttacker`、`m_hOwnerEntity`、`m_hEffectEntity` 等 10 项实体属主链、目标历史伤害缓存（65 秒覆盖 Tank 灼烧全程）与爆炸/火焰时空匹配（支持多级连锁引爆继承，且严格识别并拒抢 Bot 击杀，零重复计数）；
  - 完整补齐所有手雷与爆炸/燃烧道具造成的普感/特感/Boss 底部三色计数、3D 伤害与击杀骷髅、`!kills` 战绩统计及准星打击/Boss 击杀反馈。
- **新增首次启动客户端语言自动检测（开箱自动匹配中 / 英文菜单与提示）**：
  - 首次加载且尚未保存手动语言偏好时，优先读取 `client.dll` 根据游戏实际界面语言（`-language` 启动项或 Steam 游戏属性语言）写入的 `english`（`FCVAR_USERINFO`）——英文游戏环境直接匹配英文，不再被中文 Steam 客户端注册表或中文昵称误覆盖；非英文环境下再按 `cl_language`（`schinese` / `tchinese` → 中文，俄/日/韩等其他语言 → 英文）与 UTF-8 汉字昵称兜底识别；
  - 已保存旧版 `aaa_dmg_hud_prefs.cfg` 的老玩家及通过 `!dh 14` / `!dh cn|en` / 弹窗菜单手动切换过语言的玩家会被永久标记 `lang_manual=1` 锁定偏好，绝不覆盖现有设置。
- **彻底修复原版 30 Tick 环境下 3D 飘字（伤害数字 / 骷髅头 / 血量圆环）30 FPS 卡顿跳格问题，并加入全元素同步渐入与连射防重叠分离**：
  - 经 `server.dll` 与 `client.dll` 反汇编定位：VScript 的 `ent.SetOrigin()` 底层走 `CBaseEntity::Teleport()`，每次调用均强制附加 `EF_NOINTERP (8)`，导致客户端每 Tick 清空 `C_Sprite` 的 `m_iv_vecOrigin` 插值缓冲，使 30 Tick 下所有 3D 飘字退化为 30 FPS 硬瞬移；
  - 改为仅在 **Tick 0（实体池复用就位）** 调用一次 `SetOrigin()`（利用 `EF_NOINTERP` 防拉丝，发完快照由引擎 `PostClientMessagesSent` 自动清除，并加同帧竞态守卫），从 **Tick 1 起全部运动、连射堆叠顶让与血环原地跟踪统一改用原生 `ent.SetLocalOrigin()`**，完整恢复客户端三次 Hermite 样条插值（在 30 / 60 / 100 Tick 下均按玩家显示器帧率丝滑渲染）；
  - 为全部 3D 飘字（伤害数字、暴击红字、绿/黄/粉骷髅 `+1`、纯骷髅与首次血环）加入 **170 FPS 同步短渐入（`115 → 255 / 0.055s`，首帧即清晰可读，消除与准星 X 之间的延迟感）**，并与末尾 `0.22s` 渐出呼应；
  - 重构连射防重叠与容量预算：采用**3 车道水平错开（单发默认右侧主位，连射在右内 / 右外 / 左上三车道交替，击杀帧自动避让左侧 `k+1` 骷髅）+ 同车道严格单调向上顶让 + 舒缓匀减速上升**，彻底消除旧版上下反插造成的奇偶两发追尾叠字；单目标并发上限由 `4 → 16`、全局伤害并发 `8 → 20`、精灵池上限 `48 → 96`（预热 `36`），满弹匣 30 发扫射 Tank 全程逐发清晰弹出不提前腰斩；
  - 区分单发连射与散射合数（`PreparePendingTick` + `flushSeq`）：霰弹枪（`DMG_BUCKSHOT`）、近战横扫（`DMG_MELEE`）与爆炸（`DMG_BLAST`）继续同帧合数，冲锋枪/步枪/手枪等单发武器在 30 Tick 下逐发独立弹出绝不误合并；
  - 自动在开局 2 Tick 内精确测量服务端真实 `interval_per_tick`，并结合每位玩家的客户端 `cl_interp` / `cl_interp_ratio` / `cl_updaterate` 动态对齐生命周期补偿与槽位回收冷却，不修改玩家任何客户端配置。
- **彻底修复近战武器完全不弹 3D 伤害飘字与近战爆头被误拦截的问题**：
  - 经 `server.dll` 反汇编实证：L4D2 引擎将 Source SDK 第 21 位（`0x200000`）重定义为 **`DMG_MELEE`**（所有利器/钝器近战武器均强制附带该标志），而真正火焰持续灼烧（`CEntityFlame` / `CInferno`）始终携带 `DMG_BURN (0x08)`（例如 `0x10000008`）；此前 `IsFireDotDamage` 误检 `0x200008` 导致所有近战伤害均被错归类为燃烧 DOT（普感直接无飘字、特感/Tank 延迟或丢字、近战爆头被 `CanHeadshotDamage` 屏蔽）；
  - 现已同步修正 `aaa_dmg_hud.nut` 与 `aaa_hitmarker.nut` 中的 `IsFireDotDamage`（改判 `0x08`）与 `CanHeadshotDamage`（`0x10200048 → 0x10000048`），全部近战武器普攻/爆头均正常弹出真实伤害数字、血环与打击反馈，同时完整保留推人（`DMG_CLUB = 128`）与火焰持续灼烧的精准过滤。

### Changes (English)

#### Texture & Package Size Optimization
- **Upgraded all 107 VTF textures to custom Alpha²-weighted dual-mode BC3/DXT5 compression, cutting main VPK size by 73.5%**:
  - Main VPK shrank from `39.38 MB` (`37.55 MiB`) down to **`10.44 MB` (`9.96 MiB`, 3.77× smaller)**, cutting GPU VRAM footprint by 75%.
  - **100% preserves native `256×256` / `128×128` / `64×64` resolutions and full 120Hz frame counts (zero frames dropped)** with alpha²-weighted least-squares endpoint fitting, dual-mode BC4 alpha selection (exact `0` transparency), and visible-mean transparent edge padding so edges remain visually indistinguishable from uncompressed `BGRA8888`.

#### Local Co-op Multiplayer Fixes
- **Fixed remote human teammates' bottom triple-skull Kill HUD staying stuck at `0 / 0 / 0` in local co-op**:
  - Updated `SyncHudConVars` and `RestorePacked2IfDrifted` to sync `cl_ideal_spec_mode` and fractional `dsp_player` across all human survivors (while still respecting vanilla underwater/explosion DSP `>= 1` on the host).
  - Singleplayer continues showing personal kills 1:1; local co-op displays the aligned combined human squad total across the shared `HudScriptedMode` layout (zero leading-zero digit mismatch, while `!kills`, chapter stats, and campaign stats remain tracked individually per player).
  - Fixed late-joining / respawning human teammates temporarily resetting the host's HUD display to `0` on `player_spawn`, and ensured `Reset Match Stats` clears all human players' match counters cleanly.
- **Isolated per-player hitmarker queues, cooldowns, and `name2` decimal cleanup in local co-op**:
  - Refactored `aaa_hitmarker.nut` (`QueueTrigger`, `FlushTick`, `Dispatch`, `AllowHurtEvent`, and `CheckClearDecimal`) to store per-player state keyed by entity index (`_pState[entIdx]`), preventing simultaneous same-tick hits from multiple human players from overwriting or throttling each other, and ensuring every teammate's `name2` decimal resets cleanly after `0.85s` (`!hmtest`, startup priming, and `!hm` disable now target all human clients cleanly).

#### VScript Compatibility Fixes (ADS / LinGe Base & All-in-One / Left 4 Lib / VSLib)
- **Fixed silent runtime conflict with `Aim Down Sight Addon [VScript]` (`3576501343`)**:
  - Removed the redundant `scripts/vscripts/scriptedmode_addon.nut` entrypoint (loading strictly via `director_base_addon.nut`) and deferred `UserConsoleCommand` hook registration until after external frameworks finish initializing, eliminating the delegate `delete g_ModeScript["UserConsoleCommand"]` crash in `L4D2Lxc_HOOKS`.
- **Fixed `VSLib` compatibility (`LinGe Base 2819659703`, `LinGe All-in-One 2587952986`, `Admin System 214630948`) & hardened universal `UserConsoleCommand` chaining**:
  - Upgraded `InstallUserCmdHook()` with native hub integration (`HooksHub` -> `L4D2Lxc_HOOKS` -> `VSLib.EasyLogic.OnUserCommand`), plus a self-healing fallback that detects brute-force overwrites by wrapper reference and chains cleanly down `g_ModeScript -> g_MapScript -> getroottable()` with re-entrancy protection.
- **Zero-coupling generic `HUDPlace` recorder proxy + automatic Smart Auto-Yield for external ScriptedMode HUDs**:
  - Moved Crosshair Hitmarker X to **`Slot 11` (`HUD_SCORE_1` / `Elem11`)**, keeping **`Slot 0` (`HUD_LEFT_TOP` / `Elem00`)** 100% untouched vanilla (for single-box speedometers/timers) and placing the 13-slot Kill HUD on `Slots 1..10, 12..14`.
  - Removed alpha-0 `"fgcolor_override" "0 0 0 0"` from `Elem01Data..Elem14Data` in `hudscriptedmode.res` so external text HUDs (`HUD_FLAG_NOBG`) render crisp vanilla white text while our empty-string image slots stay clean.
  - Added a generic **`HUDPlace` coordinate recorder proxy** alongside **`HUDSetLayout`** (zero mod-specific hardcoding): when any external ScriptedMode HUD (LinGe leaderboard, Valve Mutation timer, or any custom scoreboard) actively uses our Kill HUD slots, our Bottom Kill HUD automatically yields (displaying `Yield` in `!dh` with a deferred chat notice after spawn) and replays the external mod's exact `HUDPlace` coordinates while keeping **3D Damage + HP Ring + 120Hz Hitmarker X (Slot 11) + SFX** active out-of-the-box — and automatically restores itself if the external HUD turns off, or permanently persists `hud_force=1` across restarts once the player explicitly toggles our Kill HUD ON via `!dh 7` or the popup menu.
  - Permanently eliminated ghost-image, missing-icon, and vertical/horizontal coordinate-drift bugs on no-intro maps and **rapid repeated ON/OFF mutual HUD swapping** (verified via `client.dll` `CHudScriptedMode` disassembly): `HUD_FLAG_NOBG (0x40)` is checked in exactly two instructions (`SetElemVisible` and `OffsetElemPos`), causing permanent `ElemXXData` vs `ElemXXIm` desync whenever external `NOBG` text HUDs move/resize slots; meanwhile vanilla `cl_ideal_spec_mode` natively defaults to `5` (`[4.0, 6.0]`), cleanly outside our active `[4.0000, 4.9999]` range. Replaced multi-tick flush timers with a **stateless Zero-NOBG + GPU Blank-Frame** design: appended 1 fully transparent RGBA(0,0,0,0) frame to each of the 4 Kill HUD VTFs (`+52 KB` total) selected by the VMT proxy whenever `cl_ideal_spec_mode >= 5.0` (OFF / auto-yielded / fresh load), and stripped `HUD_FLAG_NOBG` on our 13 slots (`1..10, 12..14`, leaving untouched vanilla `Slot 0` intact). Both `ElemXXData` and `ElemXXIm` now move and resize in permanent 100% lockstep with instant `0.00s` switching and zero possibility of coordinate drift, negative width, or ghost overlays; `Slot 0` headers are cleanly hidden/restored only when swapping over conflicting multi-slot HUDs without touching standalone `Slot 0` speedometers/timers or global `HUDManageTimers`.

#### New Features, Menu Redesign & Fixes
- **Redesigned `Custom Settings Menu v0.0.4` into a feature-first 4-pillar menu with native ON/OFF state colors**:
  - Reorganized settings around the 3 core modules + System (`1. 3D Damage [ON/OFF]`, `2. Bottom Kill HUD [ON/OFF]`, `3. Hitmarker & SFX [ON/OFF]`, `4. System / Language`), preserving strict `1–5` keys (`5` always = Back/Close) and reaching every common option in 2 keypresses.
  - Uses native `CHudMenu` `"Labels" "0"` color prefixes (`>>` crisp uniform white across the menu & `[● ON]` vs `//` grey `[○ OFF / 0%]`) with **zero `ClientScheme.res` conflict**.
  - Rebuilt the chat settings menu (`!dh`) into a clean **6-line color-coded sidebar layout** (`3D | Look | HUD | Hit | Sys`, sequential `!dh 1`–`14`, `!dh 0`, `!dh reset`, plus aliases like `!dh skull`) and removed the 30-second bare-number chat interceptor so co-op chat numbers never trigger unintended toggles.
- **Restored & expanded separate floating damage filters for Common Infected vs Special Infected / Bosses**:
  - Available under **`1. 3D Damage → 3. Targets`** (`[All / SI/Boss Only / Common Only]`, chat `!dh 3` / `!dh target`, persisted to disk) and chat commands `!dmg common` (`on|off`), `!dmg si` (`on|off`), `!dmg target all|si|common`; kill counters and `!kills` remain tracked regardless of filter.
- **Added 3D Floating Content Mode (`Dmg+Skulls` / `Kill +1` / `Skulls Only`)**:
  - Available under **`1. 3D Damage → 2. Content`** (`[Dmg+Skulls / Kill +1 / Skulls Only]`, chat `!dh 2` / `!dh skull`, persisted to disk).
  - **`Skulls Only` (`skull`)** hides all damage numbers and `+N` combo digits, floating pure color-coded 3D skulls (Green Common / Yellow SI / Pink Boss) centered directly above each kill; **`Kill +1` (`kill`)** hides damage numbers while keeping centered rolling kill combos.
  - Added chat commands `!dmg skull` (toggle `Skulls Only` <-> default), `!dmg mode all|kill|skull`, and `!dmg num on|off`.
- **Decoupled kill tracking & Bottom Kill HUD from the 3D Damage toggle**:
  - Turning OFF `3D Damage` (`CFG.enabled = false`) now stops only 3D sprite spawning while keeping the **Bottom Kill HUD**, `!kills`, and chapter/campaign summaries counting accurately in real time.
- **Upgraded universal indirect kill & damage attribution (Molotov / Pipe Bomb / Grenade Launcher / Propane Tank / Oxygen Tank / Gas Can / Firework Crate / Fuel Barrel / Chain Explosions)**:
  - Verified in `server.dll` (`Witch::Event_Killed`, `Infected::Event_Killed`, `entity_killed`, `break_prop`) that post-pool `CEntityFlame` burn deaths, explosive world props, and chain-reaction detonations frequently emit `attacker = 0 / -1`.
  - Built a unified attribution pipeline combining `break_prop` / `break_breakable` / `entity_killed` / `molotov_thrown` / `weapon_fire` (throwables & GL only) / `hegrenade_detonate` (with exact `(x, y, z)` detonation coordinates & `prop_fuel_barrel`/`molotov_projectile` fire binding) / `witch_harasser_set`, 10 real entity-owner NetProps (`m_hThrower`, `m_hAttacker`, `m_hBreaker`, `m_hPhysicsAttacker`, `m_hOwnerEntity`, `m_hEffectEntity`, etc.), per-target damage history (65s window covering Tank burn duration), and blast/fire proximity matching with chain-explosion inheritance, strict Survivor Bot kill-steal rejection, and 5s cross-event deduplication—restoring Kill HUD counts, 3D popups, `!kills` stats, and hitmarkers across all grenades and explosive/incendiary props.
- **Added automatic first-launch client language detection (`cn` / `en`)**:
  - When no saved manual preference exists, checks `english` (`FCVAR_USERINFO`, set by `client.dll` from the actual running L4D2 UI language via `-language` or Steam per-game language) first so English game clients always open in English even on a Chinese Steam client or with CJK nicknames; for non-English UIs (`english=0`), inspects `cl_language` (`schinese` / `tchinese` -> Chinese; other non-English locales -> English) with a UTF-8 Hanzi fallback for English-Steam + `-language schinese` setups;
  - Existing `aaa_dmg_hud_prefs.cfg` configs and any explicit language toggle (`!dh 14`, `!dh cn|en`, or popup menu language switch) are preserved and locked via `lang_manual=1` so existing preferences are never overwritten.
- **Fixed choppy 30-FPS stepping on 3D floating damage numbers, kill skulls, and HP rings on vanilla 30-Tick servers, plus synchronized fade-in & rapid-fire anti-overlap**:
  - Verified via `server.dll` & `client.dll` disassembly that VScript `ent.SetOrigin()` routes through `CBaseEntity::Teleport()` and forces `EF_NOINTERP (8)` on every call, wiping `C_Sprite`'s client-side `m_iv_vecOrigin` interpolation history every tick and locking 3D popups to raw 30 FPS on vanilla 30-Tick servers;
  - Restricted `ent.SetOrigin()` strictly to **Tick 0** (clean pool-reuse snap with same-tick guard so recycled sprites never streak, auto-cleared after snapshot by `PostClientMessagesSent`), and switched all **Tick 1+ rise motion, rapid-fire `PushDmgStack` nudges, and in-place `SpawnHpRing` tracking** to native **`ent.SetLocalOrigin()`**, unlocking full client-side cubic Hermite interpolation at the player's monitor refresh rate across 30 / 60 / 100 Tick;
  - Added crisp, synchronized full-FPS **fade-in (`115 -> 255` over `0.055s`, immediately legible on Tick 0 so popups stay tightly synced with gunfire & crosshair hitmarkers)** across all new 3D popups (damage numbers, crits, Green/Yellow/Pink kill skulls `+1`, pure skull mode, and initial HP ring) paired with smooth `0.22s` fade-out;
  - Replaced vertical spawn offsetting with a unified **3-lane horizontally disjoint monotonic layout** (canonical inner-right on single shots, cycling inner-right / outer-right / left-of-head during rapid sprays, reserving the left side for `k+1` on killing blows) with same-lane-only upward stacking and raised pool/concurrency budgets (`MAX_POOL 48 -> 96`, warm `36`, `MAX_PER_TARGET_DMG 4 -> 16`, `MAX_DMG_POPUPS 8 -> 20`), guaranteeing all 30 rounds of an SMG/M16/AK magazine into a Tank render cleanly with zero overlap collisions and zero premature fast-retire cutoffs;
  - Hardened `PreparePendingTick` + `flushSeq` so single-bullet weapons (SMG/rifle/pistol/sniper) never coalesce two hits on the same target even if two usercmds land in one 30-Tick frame, while preserving same-tick batching for shotguns (`DMG_BUCKSHOT`), melee cleaves (`DMG_MELEE`), blasts (`DMG_BLAST`), and hurt+death pairs;
  - Added an automatic 2-tick exact server tickrate probe plus per-player client `cl_interp` / `cl_interp_ratio` / `cl_updaterate` awareness to align lifetime padding and pool reuse cooldown without touching any client `cfg` or ConVars.
- **Fixed melee weapons showing zero 3D floating damage numbers and blocked melee headshots**:
  - Verified in `server.dll` that L4D2 repurposes Source SDK bit 21 (`0x200000`) as **`DMG_MELEE`** (unconditionally set on every sharp and blunt melee weapon), while genuine fire DOT (`CEntityFlame` / `CInferno`) always carries `DMG_BURN (0x08)` (e.g. `0x10000008`); checking `0x200008` in `IsFireDotDamage` misclassified every melee strike as fire DOT (dropping Common Infected popups, delaying/dropping SI/Tank melee popups, and blocking melee headshots in `CanHeadshotDamage`);
  - Fixed both `aaa_dmg_hud.nut` and `aaa_hitmarker.nut` (`0x200008 -> 0x08` and `0x10200048 -> 0x10000048`), restoring crisp instant melee damage popups, melee headshots, HP rings, and hitmarkers while keeping shove (`DMG_CLUB = 128`) and fire DOT filtering intact.

---

## v0.0.3 (2026-12-03) — 零回声音频修复 + 双音效 5 档无损调音量 + 燃烧 Tank 爆头污染修复 / Zero Audio Echo Fix + 5-Tier Lossless Volume + Burning Tank Fix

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

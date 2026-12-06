// Pure VPK + VScript 3D Floating Sprite Damage + Green Kill Combo + Circular HP Ring
// Uses single-frame per-glyph and per-step ring Sprite VMTs switched via entity.SetModel().
// Loaded via `[Script_Local]_00_VScript_Loader.vpk`.

if (!("AAA_DmgHud" in getroottable()))
{
	::AAA_DmgHud <- {
		VERSION = "v0.6.0",
		PREFS_FILE = "aaa_dmg_hud_prefs.cfg",
		MAX_POOL = 96,
		MAX_ACTIVE_POPUPS = 26,
		MAX_DMG_POPUPS = 20,
		MAX_PER_TARGET_DMG = 16,
		FIRE_DOT_WINDOW = 0.35,
		FIRE_DOT_BATCH = 0.09,
		DEG2RAD = 0.0174532925,
		MODELS = {
			["light"] = { ["0"] = "sprites/aaa_dmg_hud/gl0.vmt", ["1"] = "sprites/aaa_dmg_hud/gl1.vmt", ["2"] = "sprites/aaa_dmg_hud/gl2.vmt", ["3"] = "sprites/aaa_dmg_hud/gl3.vmt", ["4"] = "sprites/aaa_dmg_hud/gl4.vmt", ["5"] = "sprites/aaa_dmg_hud/gl5.vmt", ["6"] = "sprites/aaa_dmg_hud/gl6.vmt", ["7"] = "sprites/aaa_dmg_hud/gl7.vmt", ["8"] = "sprites/aaa_dmg_hud/gl8.vmt", ["9"] = "sprites/aaa_dmg_hud/gl9.vmt", ["-"] = "sprites/aaa_dmg_hud/glm.vmt", ["+"] = "sprites/aaa_dmg_hud/glp.vmt", ["k"] = "sprites/aaa_dmg_hud/glk.vmt" },
			["bold"] = { ["0"] = "sprites/aaa_dmg_hud/gb0.vmt", ["1"] = "sprites/aaa_dmg_hud/gb1.vmt", ["2"] = "sprites/aaa_dmg_hud/gb2.vmt", ["3"] = "sprites/aaa_dmg_hud/gb3.vmt", ["4"] = "sprites/aaa_dmg_hud/gb4.vmt", ["5"] = "sprites/aaa_dmg_hud/gb5.vmt", ["6"] = "sprites/aaa_dmg_hud/gb6.vmt", ["7"] = "sprites/aaa_dmg_hud/gb7.vmt", ["8"] = "sprites/aaa_dmg_hud/gb8.vmt", ["9"] = "sprites/aaa_dmg_hud/gb9.vmt", ["-"] = "sprites/aaa_dmg_hud/gbm.vmt", ["+"] = "sprites/aaa_dmg_hud/gbp.vmt", ["k"] = "sprites/aaa_dmg_hud/gbk.vmt" },
			["none"] = { ["0"] = "sprites/aaa_dmg_hud/gn0.vmt", ["1"] = "sprites/aaa_dmg_hud/gn1.vmt", ["2"] = "sprites/aaa_dmg_hud/gn2.vmt", ["3"] = "sprites/aaa_dmg_hud/gn3.vmt", ["4"] = "sprites/aaa_dmg_hud/gn4.vmt", ["5"] = "sprites/aaa_dmg_hud/gn5.vmt", ["6"] = "sprites/aaa_dmg_hud/gn6.vmt", ["7"] = "sprites/aaa_dmg_hud/gn7.vmt", ["8"] = "sprites/aaa_dmg_hud/gn8.vmt", ["9"] = "sprites/aaa_dmg_hud/gn9.vmt", ["-"] = "sprites/aaa_dmg_hud/gnm.vmt", ["+"] = "sprites/aaa_dmg_hud/gnp.vmt", ["k"] = "sprites/aaa_dmg_hud/gnk.vmt" }
		},
		ADV = {
			["light"] = { ["0"] = 0.4688, ["1"] = 0.3281, ["2"] = 0.4531, ["3"] = 0.4375, ["4"] = 0.5000, ["5"] = 0.4375, ["6"] = 0.4531, ["7"] = 0.4688, ["8"] = 0.4688, ["9"] = 0.4688, ["-"] = 0.3125, ["+"] = 0.4375, ["k"] = 0.7344 },
			["bold"] = { ["0"] = 0.5234, ["1"] = 0.3828, ["2"] = 0.4922, ["3"] = 0.4766, ["4"] = 0.5391, ["5"] = 0.4766, ["6"] = 0.5078, ["7"] = 0.5078, ["8"] = 0.5234, ["9"] = 0.5234, ["-"] = 0.3672, ["+"] = 0.4922, ["k"] = 0.7578 },
			["none"] = { ["0"] = 0.4609, ["1"] = 0.3203, ["2"] = 0.4297, ["3"] = 0.4141, ["4"] = 0.4609, ["5"] = 0.3984, ["6"] = 0.4453, ["7"] = 0.4453, ["8"] = 0.4609, ["9"] = 0.4453, ["-"] = 0.2891, ["+"] = 0.4297, ["k"] = 0.6953 }
		},
		MINI_MODELS = {
			["light"] = { ["0"] = "sprites/aaa_dmg_hud/mgl0.vmt", ["1"] = "sprites/aaa_dmg_hud/mgl1.vmt", ["2"] = "sprites/aaa_dmg_hud/mgl2.vmt", ["3"] = "sprites/aaa_dmg_hud/mgl3.vmt", ["4"] = "sprites/aaa_dmg_hud/mgl4.vmt", ["5"] = "sprites/aaa_dmg_hud/mgl5.vmt", ["6"] = "sprites/aaa_dmg_hud/mgl6.vmt", ["7"] = "sprites/aaa_dmg_hud/mgl7.vmt", ["8"] = "sprites/aaa_dmg_hud/mgl8.vmt", ["9"] = "sprites/aaa_dmg_hud/mgl9.vmt", ["-"] = "sprites/aaa_dmg_hud/mglm.vmt", ["+"] = "sprites/aaa_dmg_hud/mglp.vmt", ["k"] = "sprites/aaa_dmg_hud/mglk.vmt" },
			["bold"] = { ["0"] = "sprites/aaa_dmg_hud/mgb0.vmt", ["1"] = "sprites/aaa_dmg_hud/mgb1.vmt", ["2"] = "sprites/aaa_dmg_hud/mgb2.vmt", ["3"] = "sprites/aaa_dmg_hud/mgb3.vmt", ["4"] = "sprites/aaa_dmg_hud/mgb4.vmt", ["5"] = "sprites/aaa_dmg_hud/mgb5.vmt", ["6"] = "sprites/aaa_dmg_hud/mgb6.vmt", ["7"] = "sprites/aaa_dmg_hud/mgb7.vmt", ["8"] = "sprites/aaa_dmg_hud/mgb8.vmt", ["9"] = "sprites/aaa_dmg_hud/mgb9.vmt", ["-"] = "sprites/aaa_dmg_hud/mgbm.vmt", ["+"] = "sprites/aaa_dmg_hud/mgbp.vmt", ["k"] = "sprites/aaa_dmg_hud/mgbk.vmt" },
			["none"] = { ["0"] = "sprites/aaa_dmg_hud/mgn0.vmt", ["1"] = "sprites/aaa_dmg_hud/mgn1.vmt", ["2"] = "sprites/aaa_dmg_hud/mgn2.vmt", ["3"] = "sprites/aaa_dmg_hud/mgn3.vmt", ["4"] = "sprites/aaa_dmg_hud/mgn4.vmt", ["5"] = "sprites/aaa_dmg_hud/mgn5.vmt", ["6"] = "sprites/aaa_dmg_hud/mgn6.vmt", ["7"] = "sprites/aaa_dmg_hud/mgn7.vmt", ["8"] = "sprites/aaa_dmg_hud/mgn8.vmt", ["9"] = "sprites/aaa_dmg_hud/mgn9.vmt", ["-"] = "sprites/aaa_dmg_hud/mgnm.vmt", ["+"] = "sprites/aaa_dmg_hud/mgnp.vmt", ["k"] = "sprites/aaa_dmg_hud/mgnk.vmt" }
		},
		MINI_ADV = {
			["light"] = { ["0"] = 0.3538, ["1"] = 0.2600, ["2"] = 0.3381, ["3"] = 0.3225, ["4"] = 0.3694, ["5"] = 0.3225, ["6"] = 0.3538, ["7"] = 0.3538, ["8"] = 0.3538, ["9"] = 0.3538, ["-"] = 0.2444, ["+"] = 0.3538, ["k"] = 0.5413 },
			["bold"] = { ["0"] = 0.3897, ["1"] = 0.2959, ["2"] = 0.3741, ["3"] = 0.3584, ["4"] = 0.4053, ["5"] = 0.3584, ["6"] = 0.3897, ["7"] = 0.3897, ["8"] = 0.3897, ["9"] = 0.3897, ["-"] = 0.2803, ["+"] = 0.3897, ["k"] = 0.5459 },
			["none"] = { ["0"] = 0.3384, ["1"] = 0.2447, ["2"] = 0.3228, ["3"] = 0.3072, ["4"] = 0.3384, ["5"] = 0.3072, ["6"] = 0.3384, ["7"] = 0.3384, ["8"] = 0.3384, ["9"] = 0.3384, ["-"] = 0.2134, ["+"] = 0.3228, ["k"] = 0.4947 }
		},
		MICRO_MODELS = {
			["light"] = { ["0"] = "sprites/aaa_dmg_hud/ugl0.vmt", ["1"] = "sprites/aaa_dmg_hud/ugl1.vmt", ["2"] = "sprites/aaa_dmg_hud/ugl2.vmt", ["3"] = "sprites/aaa_dmg_hud/ugl3.vmt", ["4"] = "sprites/aaa_dmg_hud/ugl4.vmt", ["5"] = "sprites/aaa_dmg_hud/ugl5.vmt", ["6"] = "sprites/aaa_dmg_hud/ugl6.vmt", ["7"] = "sprites/aaa_dmg_hud/ugl7.vmt", ["8"] = "sprites/aaa_dmg_hud/ugl8.vmt", ["9"] = "sprites/aaa_dmg_hud/ugl9.vmt", ["-"] = "sprites/aaa_dmg_hud/uglm.vmt", ["+"] = "sprites/aaa_dmg_hud/uglp.vmt", ["k"] = "sprites/aaa_dmg_hud/uglk.vmt" },
			["bold"] = { ["0"] = "sprites/aaa_dmg_hud/ugb0.vmt", ["1"] = "sprites/aaa_dmg_hud/ugb1.vmt", ["2"] = "sprites/aaa_dmg_hud/ugb2.vmt", ["3"] = "sprites/aaa_dmg_hud/ugb3.vmt", ["4"] = "sprites/aaa_dmg_hud/ugb4.vmt", ["5"] = "sprites/aaa_dmg_hud/ugb5.vmt", ["6"] = "sprites/aaa_dmg_hud/ugb6.vmt", ["7"] = "sprites/aaa_dmg_hud/ugb7.vmt", ["8"] = "sprites/aaa_dmg_hud/ugb8.vmt", ["9"] = "sprites/aaa_dmg_hud/ugb9.vmt", ["-"] = "sprites/aaa_dmg_hud/ugbm.vmt", ["+"] = "sprites/aaa_dmg_hud/ugbp.vmt", ["k"] = "sprites/aaa_dmg_hud/ugbk.vmt" },
			["none"] = { ["0"] = "sprites/aaa_dmg_hud/ugn0.vmt", ["1"] = "sprites/aaa_dmg_hud/ugn1.vmt", ["2"] = "sprites/aaa_dmg_hud/ugn2.vmt", ["3"] = "sprites/aaa_dmg_hud/ugn3.vmt", ["4"] = "sprites/aaa_dmg_hud/ugn4.vmt", ["5"] = "sprites/aaa_dmg_hud/ugn5.vmt", ["6"] = "sprites/aaa_dmg_hud/ugn6.vmt", ["7"] = "sprites/aaa_dmg_hud/ugn7.vmt", ["8"] = "sprites/aaa_dmg_hud/ugn8.vmt", ["9"] = "sprites/aaa_dmg_hud/ugn9.vmt", ["-"] = "sprites/aaa_dmg_hud/ugnm.vmt", ["+"] = "sprites/aaa_dmg_hud/ugnp.vmt", ["k"] = "sprites/aaa_dmg_hud/ugnk.vmt" }
		},
		MICRO_ADV = {
			["light"] = { ["0"] = 0.5312, ["1"] = 0.4062, ["2"] = 0.5000, ["3"] = 0.5000, ["4"] = 0.5312, ["5"] = 0.4688, ["6"] = 0.5312, ["7"] = 0.5312, ["8"] = 0.5312, ["9"] = 0.5312, ["-"] = 0.3750, ["+"] = 0.5312, ["k"] = 0.7656 },
			["bold"] = { ["0"] = 0.5547, ["1"] = 0.4297, ["2"] = 0.5234, ["3"] = 0.5234, ["4"] = 0.5547, ["5"] = 0.4922, ["6"] = 0.5547, ["7"] = 0.5547, ["8"] = 0.5547, ["9"] = 0.5547, ["-"] = 0.4297, ["+"] = 0.5547, ["k"] = 0.7891 },
			["none"] = { ["0"] = 0.4922, ["1"] = 0.3984, ["2"] = 0.4922, ["3"] = 0.4922, ["4"] = 0.5547, ["5"] = 0.4922, ["6"] = 0.4922, ["7"] = 0.4922, ["8"] = 0.4922, ["9"] = 0.4922, ["-"] = 0.3672, ["+"] = 0.4922, ["k"] = 0.7266 }
		},
		RINGS = {
			["light"] = [ "sprites/aaa_dmg_hud/rl00.vmt", "sprites/aaa_dmg_hud/rl01.vmt", "sprites/aaa_dmg_hud/rl02.vmt", "sprites/aaa_dmg_hud/rl03.vmt", "sprites/aaa_dmg_hud/rl04.vmt", "sprites/aaa_dmg_hud/rl05.vmt", "sprites/aaa_dmg_hud/rl06.vmt", "sprites/aaa_dmg_hud/rl07.vmt", "sprites/aaa_dmg_hud/rl08.vmt", "sprites/aaa_dmg_hud/rl09.vmt", "sprites/aaa_dmg_hud/rl10.vmt", "sprites/aaa_dmg_hud/rl11.vmt", "sprites/aaa_dmg_hud/rl12.vmt", "sprites/aaa_dmg_hud/rl13.vmt", "sprites/aaa_dmg_hud/rl14.vmt", "sprites/aaa_dmg_hud/rl15.vmt", "sprites/aaa_dmg_hud/rl16.vmt", "sprites/aaa_dmg_hud/rl17.vmt", "sprites/aaa_dmg_hud/rl18.vmt", "sprites/aaa_dmg_hud/rl19.vmt", "sprites/aaa_dmg_hud/rl20.vmt" ],
			["bold"] = [ "sprites/aaa_dmg_hud/rb00.vmt", "sprites/aaa_dmg_hud/rb01.vmt", "sprites/aaa_dmg_hud/rb02.vmt", "sprites/aaa_dmg_hud/rb03.vmt", "sprites/aaa_dmg_hud/rb04.vmt", "sprites/aaa_dmg_hud/rb05.vmt", "sprites/aaa_dmg_hud/rb06.vmt", "sprites/aaa_dmg_hud/rb07.vmt", "sprites/aaa_dmg_hud/rb08.vmt", "sprites/aaa_dmg_hud/rb09.vmt", "sprites/aaa_dmg_hud/rb10.vmt", "sprites/aaa_dmg_hud/rb11.vmt", "sprites/aaa_dmg_hud/rb12.vmt", "sprites/aaa_dmg_hud/rb13.vmt", "sprites/aaa_dmg_hud/rb14.vmt", "sprites/aaa_dmg_hud/rb15.vmt", "sprites/aaa_dmg_hud/rb16.vmt", "sprites/aaa_dmg_hud/rb17.vmt", "sprites/aaa_dmg_hud/rb18.vmt", "sprites/aaa_dmg_hud/rb19.vmt", "sprites/aaa_dmg_hud/rb20.vmt" ],
			["none"] = [ "sprites/aaa_dmg_hud/rn00.vmt", "sprites/aaa_dmg_hud/rn01.vmt", "sprites/aaa_dmg_hud/rn02.vmt", "sprites/aaa_dmg_hud/rn03.vmt", "sprites/aaa_dmg_hud/rn04.vmt", "sprites/aaa_dmg_hud/rn05.vmt", "sprites/aaa_dmg_hud/rn06.vmt", "sprites/aaa_dmg_hud/rn07.vmt", "sprites/aaa_dmg_hud/rn08.vmt", "sprites/aaa_dmg_hud/rn09.vmt", "sprites/aaa_dmg_hud/rn10.vmt", "sprites/aaa_dmg_hud/rn11.vmt", "sprites/aaa_dmg_hud/rn12.vmt", "sprites/aaa_dmg_hud/rn13.vmt", "sprites/aaa_dmg_hud/rn14.vmt", "sprites/aaa_dmg_hud/rn15.vmt", "sprites/aaa_dmg_hud/rn16.vmt", "sprites/aaa_dmg_hud/rn17.vmt", "sprites/aaa_dmg_hud/rn18.vmt", "sprites/aaa_dmg_hud/rn19.vmt", "sprites/aaa_dmg_hud/rn20.vmt" ]
		},
		CFG = {
			enabled = true,
			popup_mode = "all",     // "all" (dmg + k+1) | "dmg" (dmg only, no 3D kill skulls) | "kill" (k+1 only) | "skull" (pure skull icon, no digits)
			show_common_dmg = true,
			show_si_dmg = true,
			show_target_hp = true,
			hp_ring_mode = "fade",  // "fade" (default: graceful fade-out) | "instant" (clear immediately on kill) | "off"
			hud_enabled = true,
			hud_force = false,      // true when user explicitly toggled Kill HUD ON over a conflicting external HUD
			hud_mode = "kills",     // "kills" = green💀 common + yellow💀 SI + pink💀 Tank/Witch
			hud_pos = "bot",        // "bot" | "low" | "top" | "tr" | "tl"
			hud_scale = "1080p",    // "720p" | "1080p" | "2k" | "4k"
			hud_off_x = 0,          // fine-tune X offset in 1080p-baseline px (-960..+960)
			hud_off_y = 0,          // fine-tune Y offset in 1080p-baseline px (-540..+540)
			hud_step = 6,           // nudge step size: 2 | 4 | 6 | 8 | 10 | 20 px
			round_report = true,
			ignore_fire_dot = false,
			ignore_shove = true,
			combo_window = 2.0,
			size_bias = 0,          // -1 = small, 0 = medium, +1 = large
			outline = "light",      // "light" (default) | "bold" | "none"
			dmg_anim = "apex",      // "apex" (Hybrid: SI/Boss warm-gold total + mini sparks, default) | "arc" (1:1 compact parabolic fountain)
			dmg_alpha = "auto",     // "auto" (default: 100% mid/far, 62% close-range) | "100" | "75" | "50"
			dmg_speed = "normal",   // "normal" (1.0x, default) | "fast" (1.35x) | "slow" (0.72x)
			menu_lang = "cn",       // "cn" | "en" (auto-detected on first launch; toggled in menu or via !dmghud cn|en)
			lang_manual = false,    // true once player explicitly sets/upgrades menu_lang
			hm_enabled = true,      // synced with AAA_Hitmarker.CFG.enabled & persisted to disk
			hm_sound = true,        // derived from hm_vol > 0 (kept synced for backward compatibility)
			hm_vol = 50,            // hitmarker SFX volume tier: 0 (OFF) | 25 | 50 (default) | 75 | 100
			ui_sfx = true,          // derived from ui_vol > 0 (kept synced for backward compatibility)
			ui_vol = 50,            // menu tactile UI button SFX volume tier: 0 (OFF) | 25 | 50 (default) | 75 | 100
			dur_dmg = 0.80,
			dur_kill = 1.15,
			dur_hp = 1.25,
			// Color roles: white damage, red headshot, green kills, yellow SI, pink Tank/Witch, amber/orange HP ring
			col_white = [252, 253, 255],
			col_gold = [255, 226, 102],
			col_red = [255, 112, 120],
			col_green = [104, 255, 156],
			col_yellow = [255, 224, 92],
			col_pink = [233, 155, 155],
			col_hp = [255, 194, 64],
			col_hp_low = [255, 132, 48],
			col_zero = [168, 178, 194],
		},
		_pool = [],
		_activePopups = [],
		_thinkEnt = null,
		_lastThinkTime = 0.0,
		_srvTickDt = 0.033333,
		_tickProbed = false,
		_wasProbeTick = false,
		_wasActiveTick = false,
		_interpCache = {},
		_pStats = {},
		_maxHpCache = {},
		_killedBosses = {},
		_killedBossHs = {},
		_bossLastAttacker = {},
		_propOwners = {},
		_killedMeta = {},
		_creditedKills = {},
		_recentBlastSources = [],
		_recentFireSources = [],
		_lastAnonBossTime = -99.0,
		_forcedChallenge = false,
		_hudLastText = "",
		_hudLastKey = "",
		_hudErr = "",
		_pointCmd = null,
		_cmdLastCi = -1,
		_cmdLastSi = -1,
		_cmdLastHi = -1,
		_hudPrimed = false,
		_hudPrimeTime = -99.0,
		_cmdSentCount = 0,
		_vmRestored = false,
		_chapterEntryStats = {},
		_precachedStyles = {},
		_spriteClassPrecached = false,
		_poolBuildScheduled = false,
		_fireBuckets = {},
		_fireLastFlush = {},
		_hasWitchCached = false,
		_witchScanTime = -99.0,
		_menuUntil = {},
		_menuLang = {},
		_langDetected = false,
		_guardScheduled = false,
		_inFinaleEscape = false,
		_hudSuppressed = false,
		_roundStartTime = 0.0,
		_uiSfxPrecached = false,
		_uiSfxPrecachedVols = {},
		_origHudSetLayout = null,
		_origHudPlace = null,
		_inInternalHudApply = false,
		_inInternalHudPlace = false,
		_ownHudFields = {},
		_ownActiveSlots = {},
		_extHudFields = {},
		_extHudPlace = {},
		_lastExtHudTime = -99.0,
		_hudBlanked = false,
		_extHasKillConflict = false,
		_autoYieldHud = false,
		_userForcedHud = false,
		_autoYieldNotified = false,
		_hudConflictNotified = false,
		_hudConflictSlot = -1,
		_hudConflictName = "",
		_lastPlaceCi = "",
		_lastPlaceSi = "",
		_lastPlaceHi = "",
		_lastPlaceHm = false,
		_ourUccFn = null,
		_inUccFallback = false,
		_lastUccTime = -99.0,
		_lastUccArg = "",
		_menuPollUntil = {},
		_lastMenuPoll = -99.0,
		_lastUccByPlayer = {},
		_convarAckWait = {},
		_convarSeenInit = {},
		_lastUiSfx = "nav",
		UI_SFX_FILES = {
			nav = "ui_nav.mp3",
			on = "ui_on.mp3",
			off = "ui_off.mp3",
			tick = "ui_tick.mp3",
			reset = "ui_reset.mp3",
		},
		UI_SFX = {
			nav = "ui/aaa_dmg_hud/ui_nav.mp3",
			on = "ui/aaa_dmg_hud/ui_on.mp3",
			off = "ui/aaa_dmg_hud/ui_off.mp3",
			tick = "ui/aaa_dmg_hud/ui_tick.mp3",
			reset = "ui/aaa_dmg_hud/ui_reset.mp3",
		},
	};
}
else
{
	::AAA_DmgHud.VERSION = "v0.6.0";
	::AAA_DmgHud.MAX_POOL = 96;
	::AAA_DmgHud.MAX_ACTIVE_POPUPS <- 26;
	::AAA_DmgHud.MAX_DMG_POPUPS <- 20;
	::AAA_DmgHud.MAX_PER_TARGET_DMG <- 16;
	::AAA_DmgHud.FIRE_DOT_WINDOW <- 0.35;
	::AAA_DmgHud.FIRE_DOT_BATCH <- 0.09;
	::AAA_DmgHud._thinkEnt = null;
	::AAA_DmgHud._lastThinkTime = 0.0;
	if (!("_srvTickDt" in ::AAA_DmgHud)) ::AAA_DmgHud._srvTickDt <- 0.033333;
	::AAA_DmgHud._tickProbed <- false;
	::AAA_DmgHud._wasProbeTick <- false;
	if (!("_wasActiveTick" in ::AAA_DmgHud)) ::AAA_DmgHud._wasActiveTick <- false;
	if (!("_interpCache" in ::AAA_DmgHud)) ::AAA_DmgHud._interpCache <- {};
	::AAA_DmgHud.MODELS = {
			["light"] = { ["0"] = "sprites/aaa_dmg_hud/gl0.vmt", ["1"] = "sprites/aaa_dmg_hud/gl1.vmt", ["2"] = "sprites/aaa_dmg_hud/gl2.vmt", ["3"] = "sprites/aaa_dmg_hud/gl3.vmt", ["4"] = "sprites/aaa_dmg_hud/gl4.vmt", ["5"] = "sprites/aaa_dmg_hud/gl5.vmt", ["6"] = "sprites/aaa_dmg_hud/gl6.vmt", ["7"] = "sprites/aaa_dmg_hud/gl7.vmt", ["8"] = "sprites/aaa_dmg_hud/gl8.vmt", ["9"] = "sprites/aaa_dmg_hud/gl9.vmt", ["-"] = "sprites/aaa_dmg_hud/glm.vmt", ["+"] = "sprites/aaa_dmg_hud/glp.vmt", ["k"] = "sprites/aaa_dmg_hud/glk.vmt" },
			["bold"] = { ["0"] = "sprites/aaa_dmg_hud/gb0.vmt", ["1"] = "sprites/aaa_dmg_hud/gb1.vmt", ["2"] = "sprites/aaa_dmg_hud/gb2.vmt", ["3"] = "sprites/aaa_dmg_hud/gb3.vmt", ["4"] = "sprites/aaa_dmg_hud/gb4.vmt", ["5"] = "sprites/aaa_dmg_hud/gb5.vmt", ["6"] = "sprites/aaa_dmg_hud/gb6.vmt", ["7"] = "sprites/aaa_dmg_hud/gb7.vmt", ["8"] = "sprites/aaa_dmg_hud/gb8.vmt", ["9"] = "sprites/aaa_dmg_hud/gb9.vmt", ["-"] = "sprites/aaa_dmg_hud/gbm.vmt", ["+"] = "sprites/aaa_dmg_hud/gbp.vmt", ["k"] = "sprites/aaa_dmg_hud/gbk.vmt" },
			["none"] = { ["0"] = "sprites/aaa_dmg_hud/gn0.vmt", ["1"] = "sprites/aaa_dmg_hud/gn1.vmt", ["2"] = "sprites/aaa_dmg_hud/gn2.vmt", ["3"] = "sprites/aaa_dmg_hud/gn3.vmt", ["4"] = "sprites/aaa_dmg_hud/gn4.vmt", ["5"] = "sprites/aaa_dmg_hud/gn5.vmt", ["6"] = "sprites/aaa_dmg_hud/gn6.vmt", ["7"] = "sprites/aaa_dmg_hud/gn7.vmt", ["8"] = "sprites/aaa_dmg_hud/gn8.vmt", ["9"] = "sprites/aaa_dmg_hud/gn9.vmt", ["-"] = "sprites/aaa_dmg_hud/gnm.vmt", ["+"] = "sprites/aaa_dmg_hud/gnp.vmt", ["k"] = "sprites/aaa_dmg_hud/gnk.vmt" }
	};
	::AAA_DmgHud.ADV = {
			["light"] = { ["0"] = 0.4688, ["1"] = 0.3281, ["2"] = 0.4531, ["3"] = 0.4375, ["4"] = 0.5000, ["5"] = 0.4375, ["6"] = 0.4531, ["7"] = 0.4688, ["8"] = 0.4688, ["9"] = 0.4688, ["-"] = 0.3125, ["+"] = 0.4375, ["k"] = 0.7344 },
			["bold"] = { ["0"] = 0.5234, ["1"] = 0.3828, ["2"] = 0.4922, ["3"] = 0.4766, ["4"] = 0.5391, ["5"] = 0.4766, ["6"] = 0.5078, ["7"] = 0.5078, ["8"] = 0.5234, ["9"] = 0.5234, ["-"] = 0.3672, ["+"] = 0.4922, ["k"] = 0.7578 },
			["none"] = { ["0"] = 0.4609, ["1"] = 0.3203, ["2"] = 0.4297, ["3"] = 0.4141, ["4"] = 0.4609, ["5"] = 0.3984, ["6"] = 0.4453, ["7"] = 0.4453, ["8"] = 0.4609, ["9"] = 0.4453, ["-"] = 0.2891, ["+"] = 0.4297, ["k"] = 0.6953 }
	};
	::AAA_DmgHud.MINI_MODELS <- {
			["light"] = { ["0"] = "sprites/aaa_dmg_hud/mgl0.vmt", ["1"] = "sprites/aaa_dmg_hud/mgl1.vmt", ["2"] = "sprites/aaa_dmg_hud/mgl2.vmt", ["3"] = "sprites/aaa_dmg_hud/mgl3.vmt", ["4"] = "sprites/aaa_dmg_hud/mgl4.vmt", ["5"] = "sprites/aaa_dmg_hud/mgl5.vmt", ["6"] = "sprites/aaa_dmg_hud/mgl6.vmt", ["7"] = "sprites/aaa_dmg_hud/mgl7.vmt", ["8"] = "sprites/aaa_dmg_hud/mgl8.vmt", ["9"] = "sprites/aaa_dmg_hud/mgl9.vmt", ["-"] = "sprites/aaa_dmg_hud/mglm.vmt", ["+"] = "sprites/aaa_dmg_hud/mglp.vmt", ["k"] = "sprites/aaa_dmg_hud/mglk.vmt" },
			["bold"] = { ["0"] = "sprites/aaa_dmg_hud/mgb0.vmt", ["1"] = "sprites/aaa_dmg_hud/mgb1.vmt", ["2"] = "sprites/aaa_dmg_hud/mgb2.vmt", ["3"] = "sprites/aaa_dmg_hud/mgb3.vmt", ["4"] = "sprites/aaa_dmg_hud/mgb4.vmt", ["5"] = "sprites/aaa_dmg_hud/mgb5.vmt", ["6"] = "sprites/aaa_dmg_hud/mgb6.vmt", ["7"] = "sprites/aaa_dmg_hud/mgb7.vmt", ["8"] = "sprites/aaa_dmg_hud/mgb8.vmt", ["9"] = "sprites/aaa_dmg_hud/mgb9.vmt", ["-"] = "sprites/aaa_dmg_hud/mgbm.vmt", ["+"] = "sprites/aaa_dmg_hud/mgbp.vmt", ["k"] = "sprites/aaa_dmg_hud/mgbk.vmt" },
			["none"] = { ["0"] = "sprites/aaa_dmg_hud/mgn0.vmt", ["1"] = "sprites/aaa_dmg_hud/mgn1.vmt", ["2"] = "sprites/aaa_dmg_hud/mgn2.vmt", ["3"] = "sprites/aaa_dmg_hud/mgn3.vmt", ["4"] = "sprites/aaa_dmg_hud/mgn4.vmt", ["5"] = "sprites/aaa_dmg_hud/mgn5.vmt", ["6"] = "sprites/aaa_dmg_hud/mgn6.vmt", ["7"] = "sprites/aaa_dmg_hud/mgn7.vmt", ["8"] = "sprites/aaa_dmg_hud/mgn8.vmt", ["9"] = "sprites/aaa_dmg_hud/mgn9.vmt", ["-"] = "sprites/aaa_dmg_hud/mgnm.vmt", ["+"] = "sprites/aaa_dmg_hud/mgnp.vmt", ["k"] = "sprites/aaa_dmg_hud/mgnk.vmt" }
	};
	::AAA_DmgHud.MINI_ADV <- {
			["light"] = { ["0"] = 0.3538, ["1"] = 0.2600, ["2"] = 0.3381, ["3"] = 0.3225, ["4"] = 0.3694, ["5"] = 0.3225, ["6"] = 0.3538, ["7"] = 0.3538, ["8"] = 0.3538, ["9"] = 0.3538, ["-"] = 0.2444, ["+"] = 0.3538, ["k"] = 0.5413 },
			["bold"] = { ["0"] = 0.3897, ["1"] = 0.2959, ["2"] = 0.3741, ["3"] = 0.3584, ["4"] = 0.4053, ["5"] = 0.3584, ["6"] = 0.3897, ["7"] = 0.3897, ["8"] = 0.3897, ["9"] = 0.3897, ["-"] = 0.2803, ["+"] = 0.3897, ["k"] = 0.5459 },
			["none"] = { ["0"] = 0.3384, ["1"] = 0.2447, ["2"] = 0.3228, ["3"] = 0.3072, ["4"] = 0.3384, ["5"] = 0.3072, ["6"] = 0.3384, ["7"] = 0.3384, ["8"] = 0.3384, ["9"] = 0.3384, ["-"] = 0.2134, ["+"] = 0.3228, ["k"] = 0.4947 }
	};
	::AAA_DmgHud.MICRO_MODELS <- {
			["light"] = { ["0"] = "sprites/aaa_dmg_hud/ugl0.vmt", ["1"] = "sprites/aaa_dmg_hud/ugl1.vmt", ["2"] = "sprites/aaa_dmg_hud/ugl2.vmt", ["3"] = "sprites/aaa_dmg_hud/ugl3.vmt", ["4"] = "sprites/aaa_dmg_hud/ugl4.vmt", ["5"] = "sprites/aaa_dmg_hud/ugl5.vmt", ["6"] = "sprites/aaa_dmg_hud/ugl6.vmt", ["7"] = "sprites/aaa_dmg_hud/ugl7.vmt", ["8"] = "sprites/aaa_dmg_hud/ugl8.vmt", ["9"] = "sprites/aaa_dmg_hud/ugl9.vmt", ["-"] = "sprites/aaa_dmg_hud/uglm.vmt", ["+"] = "sprites/aaa_dmg_hud/uglp.vmt", ["k"] = "sprites/aaa_dmg_hud/uglk.vmt" },
			["bold"] = { ["0"] = "sprites/aaa_dmg_hud/ugb0.vmt", ["1"] = "sprites/aaa_dmg_hud/ugb1.vmt", ["2"] = "sprites/aaa_dmg_hud/ugb2.vmt", ["3"] = "sprites/aaa_dmg_hud/ugb3.vmt", ["4"] = "sprites/aaa_dmg_hud/ugb4.vmt", ["5"] = "sprites/aaa_dmg_hud/ugb5.vmt", ["6"] = "sprites/aaa_dmg_hud/ugb6.vmt", ["7"] = "sprites/aaa_dmg_hud/ugb7.vmt", ["8"] = "sprites/aaa_dmg_hud/ugb8.vmt", ["9"] = "sprites/aaa_dmg_hud/ugb9.vmt", ["-"] = "sprites/aaa_dmg_hud/ugbm.vmt", ["+"] = "sprites/aaa_dmg_hud/ugbp.vmt", ["k"] = "sprites/aaa_dmg_hud/ugbk.vmt" },
			["none"] = { ["0"] = "sprites/aaa_dmg_hud/ugn0.vmt", ["1"] = "sprites/aaa_dmg_hud/ugn1.vmt", ["2"] = "sprites/aaa_dmg_hud/ugn2.vmt", ["3"] = "sprites/aaa_dmg_hud/ugn3.vmt", ["4"] = "sprites/aaa_dmg_hud/ugn4.vmt", ["5"] = "sprites/aaa_dmg_hud/ugn5.vmt", ["6"] = "sprites/aaa_dmg_hud/ugn6.vmt", ["7"] = "sprites/aaa_dmg_hud/ugn7.vmt", ["8"] = "sprites/aaa_dmg_hud/ugn8.vmt", ["9"] = "sprites/aaa_dmg_hud/ugn9.vmt", ["-"] = "sprites/aaa_dmg_hud/ugnm.vmt", ["+"] = "sprites/aaa_dmg_hud/ugnp.vmt", ["k"] = "sprites/aaa_dmg_hud/ugnk.vmt" }
	};
	::AAA_DmgHud.MICRO_ADV <- {
			["light"] = { ["0"] = 0.5312, ["1"] = 0.4062, ["2"] = 0.5000, ["3"] = 0.5000, ["4"] = 0.5312, ["5"] = 0.4688, ["6"] = 0.5312, ["7"] = 0.5312, ["8"] = 0.5312, ["9"] = 0.5312, ["-"] = 0.3750, ["+"] = 0.5312, ["k"] = 0.7656 },
			["bold"] = { ["0"] = 0.5547, ["1"] = 0.4297, ["2"] = 0.5234, ["3"] = 0.5234, ["4"] = 0.5547, ["5"] = 0.4922, ["6"] = 0.5547, ["7"] = 0.5547, ["8"] = 0.5547, ["9"] = 0.5547, ["-"] = 0.4297, ["+"] = 0.5547, ["k"] = 0.7891 },
			["none"] = { ["0"] = 0.4922, ["1"] = 0.3984, ["2"] = 0.4922, ["3"] = 0.4922, ["4"] = 0.5547, ["5"] = 0.4922, ["6"] = 0.4922, ["7"] = 0.4922, ["8"] = 0.4922, ["9"] = 0.4922, ["-"] = 0.3672, ["+"] = 0.4922, ["k"] = 0.7266 }
	};
	::AAA_DmgHud.RINGS = {
			["light"] = [ "sprites/aaa_dmg_hud/rl00.vmt", "sprites/aaa_dmg_hud/rl01.vmt", "sprites/aaa_dmg_hud/rl02.vmt", "sprites/aaa_dmg_hud/rl03.vmt", "sprites/aaa_dmg_hud/rl04.vmt", "sprites/aaa_dmg_hud/rl05.vmt", "sprites/aaa_dmg_hud/rl06.vmt", "sprites/aaa_dmg_hud/rl07.vmt", "sprites/aaa_dmg_hud/rl08.vmt", "sprites/aaa_dmg_hud/rl09.vmt", "sprites/aaa_dmg_hud/rl10.vmt", "sprites/aaa_dmg_hud/rl11.vmt", "sprites/aaa_dmg_hud/rl12.vmt", "sprites/aaa_dmg_hud/rl13.vmt", "sprites/aaa_dmg_hud/rl14.vmt", "sprites/aaa_dmg_hud/rl15.vmt", "sprites/aaa_dmg_hud/rl16.vmt", "sprites/aaa_dmg_hud/rl17.vmt", "sprites/aaa_dmg_hud/rl18.vmt", "sprites/aaa_dmg_hud/rl19.vmt", "sprites/aaa_dmg_hud/rl20.vmt" ],
			["bold"] = [ "sprites/aaa_dmg_hud/rb00.vmt", "sprites/aaa_dmg_hud/rb01.vmt", "sprites/aaa_dmg_hud/rb02.vmt", "sprites/aaa_dmg_hud/rb03.vmt", "sprites/aaa_dmg_hud/rb04.vmt", "sprites/aaa_dmg_hud/rb05.vmt", "sprites/aaa_dmg_hud/rb06.vmt", "sprites/aaa_dmg_hud/rb07.vmt", "sprites/aaa_dmg_hud/rb08.vmt", "sprites/aaa_dmg_hud/rb09.vmt", "sprites/aaa_dmg_hud/rb10.vmt", "sprites/aaa_dmg_hud/rb11.vmt", "sprites/aaa_dmg_hud/rb12.vmt", "sprites/aaa_dmg_hud/rb13.vmt", "sprites/aaa_dmg_hud/rb14.vmt", "sprites/aaa_dmg_hud/rb15.vmt", "sprites/aaa_dmg_hud/rb16.vmt", "sprites/aaa_dmg_hud/rb17.vmt", "sprites/aaa_dmg_hud/rb18.vmt", "sprites/aaa_dmg_hud/rb19.vmt", "sprites/aaa_dmg_hud/rb20.vmt" ],
			["none"] = [ "sprites/aaa_dmg_hud/rn00.vmt", "sprites/aaa_dmg_hud/rn01.vmt", "sprites/aaa_dmg_hud/rn02.vmt", "sprites/aaa_dmg_hud/rn03.vmt", "sprites/aaa_dmg_hud/rn04.vmt", "sprites/aaa_dmg_hud/rn05.vmt", "sprites/aaa_dmg_hud/rn06.vmt", "sprites/aaa_dmg_hud/rn07.vmt", "sprites/aaa_dmg_hud/rn08.vmt", "sprites/aaa_dmg_hud/rn09.vmt", "sprites/aaa_dmg_hud/rn10.vmt", "sprites/aaa_dmg_hud/rn11.vmt", "sprites/aaa_dmg_hud/rn12.vmt", "sprites/aaa_dmg_hud/rn13.vmt", "sprites/aaa_dmg_hud/rn14.vmt", "sprites/aaa_dmg_hud/rn15.vmt", "sprites/aaa_dmg_hud/rn16.vmt", "sprites/aaa_dmg_hud/rn17.vmt", "sprites/aaa_dmg_hud/rn18.vmt", "sprites/aaa_dmg_hud/rn19.vmt", "sprites/aaa_dmg_hud/rn20.vmt" ]
	};
	if (!("_maxHpCache" in ::AAA_DmgHud)) ::AAA_DmgHud._maxHpCache <- {};
	if (!("_killedBosses" in ::AAA_DmgHud)) ::AAA_DmgHud._killedBosses <- {};
	if (!("_killedBossHs" in ::AAA_DmgHud)) ::AAA_DmgHud._killedBossHs <- {};
	if (!("_bossLastAttacker" in ::AAA_DmgHud)) ::AAA_DmgHud._bossLastAttacker <- {};
	if (!("_propOwners" in ::AAA_DmgHud)) ::AAA_DmgHud._propOwners <- {};
	if (!("_killedMeta" in ::AAA_DmgHud)) ::AAA_DmgHud._killedMeta <- {};
	if (!("_creditedKills" in ::AAA_DmgHud)) ::AAA_DmgHud._creditedKills <- {};
	if (!("_recentBlastSources" in ::AAA_DmgHud)) ::AAA_DmgHud._recentBlastSources <- [];
	if (!("_recentFireSources" in ::AAA_DmgHud)) ::AAA_DmgHud._recentFireSources <- [];
	if (!("_lastAnonBossTime" in ::AAA_DmgHud)) ::AAA_DmgHud._lastAnonBossTime <- -99.0;
	if (!("_forcedChallenge" in ::AAA_DmgHud)) ::AAA_DmgHud._forcedChallenge <- false;
	if (!("_hudLastText" in ::AAA_DmgHud)) ::AAA_DmgHud._hudLastText <- "";
	if (!("_hudLastKey" in ::AAA_DmgHud)) ::AAA_DmgHud._hudLastKey <- "";
	if (!("_hudErr" in ::AAA_DmgHud)) ::AAA_DmgHud._hudErr <- "";
	if (!("_pointCmd" in ::AAA_DmgHud)) ::AAA_DmgHud._pointCmd <- null;
	if (!("_cmdLastCi" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdLastCi <- -1;
	if (!("_cmdLastSi" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdLastSi <- -1;
	if (!("_cmdLastHi" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdLastHi <- -1;
	if (!("_hudPrimed" in ::AAA_DmgHud)) ::AAA_DmgHud._hudPrimed <- false;
	if (!("_hudPrimeTime" in ::AAA_DmgHud)) ::AAA_DmgHud._hudPrimeTime <- -99.0;
	if (!("_cmdSentCount" in ::AAA_DmgHud)) ::AAA_DmgHud._cmdSentCount <- 0;
	if (!("_vmRestored" in ::AAA_DmgHud)) ::AAA_DmgHud._vmRestored <- false;
	if (!("_chapterEntryStats" in ::AAA_DmgHud)) ::AAA_DmgHud._chapterEntryStats <- {};
	if (!("_precachedStyles" in ::AAA_DmgHud)) ::AAA_DmgHud._precachedStyles <- {};
	if (!("_spriteClassPrecached" in ::AAA_DmgHud)) ::AAA_DmgHud._spriteClassPrecached <- false;
	if (!("_poolBuildScheduled" in ::AAA_DmgHud)) ::AAA_DmgHud._poolBuildScheduled <- false;
	if (!("_fireBuckets" in ::AAA_DmgHud)) ::AAA_DmgHud._fireBuckets <- {};
	if (!("_fireLastFlush" in ::AAA_DmgHud)) ::AAA_DmgHud._fireLastFlush <- {};
	if (!("_hasWitchCached" in ::AAA_DmgHud)) ::AAA_DmgHud._hasWitchCached <- false;
	if (!("_witchScanTime" in ::AAA_DmgHud)) ::AAA_DmgHud._witchScanTime <- -99.0;
	if (!("_menuUntil" in ::AAA_DmgHud)) ::AAA_DmgHud._menuUntil <- {};
	if (!("_menuLang" in ::AAA_DmgHud)) ::AAA_DmgHud._menuLang <- {};
	if (!("_langDetected" in ::AAA_DmgHud)) ::AAA_DmgHud._langDetected <- false;
	if (!("_guardScheduled" in ::AAA_DmgHud)) ::AAA_DmgHud._guardScheduled <- false;
	if (!("_inFinaleEscape" in ::AAA_DmgHud)) ::AAA_DmgHud._inFinaleEscape <- false;
	if (!("_hudSuppressed" in ::AAA_DmgHud)) ::AAA_DmgHud._hudSuppressed <- false;
	if (!("_roundStartTime" in ::AAA_DmgHud)) ::AAA_DmgHud._roundStartTime <- 0.0;
	if (!("_uiSfxPrecached" in ::AAA_DmgHud)) ::AAA_DmgHud._uiSfxPrecached <- false;
	if (!("_uiSfxPrecachedVols" in ::AAA_DmgHud)) ::AAA_DmgHud._uiSfxPrecachedVols <- {};
	if (!("_origHudSetLayout" in ::AAA_DmgHud)) ::AAA_DmgHud._origHudSetLayout <- null;
	if (!("_origHudPlace" in ::AAA_DmgHud)) ::AAA_DmgHud._origHudPlace <- null;
	if (!("_inInternalHudApply" in ::AAA_DmgHud)) ::AAA_DmgHud._inInternalHudApply <- false;
	if (!("_inInternalHudPlace" in ::AAA_DmgHud)) ::AAA_DmgHud._inInternalHudPlace <- false;
	if (!("_ownHudFields" in ::AAA_DmgHud)) ::AAA_DmgHud._ownHudFields <- {};
	if (!("_ownActiveSlots" in ::AAA_DmgHud)) ::AAA_DmgHud._ownActiveSlots <- {};
	if (!("_extHudFields" in ::AAA_DmgHud)) ::AAA_DmgHud._extHudFields <- {};
	if (!("_extHudPlace" in ::AAA_DmgHud)) ::AAA_DmgHud._extHudPlace <- {};
	if (!("_lastExtHudTime" in ::AAA_DmgHud)) ::AAA_DmgHud._lastExtHudTime <- -99.0;
	if (!("_hudBlanked" in ::AAA_DmgHud)) ::AAA_DmgHud._hudBlanked <- false;
	if (!("_extHasKillConflict" in ::AAA_DmgHud)) ::AAA_DmgHud._extHasKillConflict <- false;
	if (!("_autoYieldHud" in ::AAA_DmgHud)) ::AAA_DmgHud._autoYieldHud <- false;
	if (!("_userForcedHud" in ::AAA_DmgHud)) ::AAA_DmgHud._userForcedHud <- false;
	if (!("_autoYieldNotified" in ::AAA_DmgHud)) ::AAA_DmgHud._autoYieldNotified <- false;
	if (!("_hudConflictNotified" in ::AAA_DmgHud)) ::AAA_DmgHud._hudConflictNotified <- false;
	if (!("_hudConflictSlot" in ::AAA_DmgHud)) ::AAA_DmgHud._hudConflictSlot <- -1;
	if (!("_hudConflictName" in ::AAA_DmgHud)) ::AAA_DmgHud._hudConflictName <- "";
	if (!("_lastPlaceCi" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceCi <- "";
	if (!("_lastPlaceSi" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceSi <- "";
	if (!("_lastPlaceHi" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceHi <- "";
	if (!("_lastPlaceHm" in ::AAA_DmgHud)) ::AAA_DmgHud._lastPlaceHm <- false;
	if (!("_ourUccFn" in ::AAA_DmgHud)) ::AAA_DmgHud._ourUccFn <- null;
	if (!("_inUccFallback" in ::AAA_DmgHud)) ::AAA_DmgHud._inUccFallback <- false;
	if (!("_lastUccTime" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUccTime <- -99.0;
	if (!("_lastUccArg" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUccArg <- "";
	if (!("_menuPollUntil" in ::AAA_DmgHud)) ::AAA_DmgHud._menuPollUntil <- {};
	if (!("_lastMenuPoll" in ::AAA_DmgHud)) ::AAA_DmgHud._lastMenuPoll <- -99.0;
	if (!("_lastUccByPlayer" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUccByPlayer <- {};
	if (!("_convarAckWait" in ::AAA_DmgHud)) ::AAA_DmgHud._convarAckWait <- {};
	if (!("_convarSeenInit" in ::AAA_DmgHud)) ::AAA_DmgHud._convarSeenInit <- {};
	if (!("_lastUiSfx" in ::AAA_DmgHud)) ::AAA_DmgHud._lastUiSfx <- "nav";
	::AAA_DmgHud.UI_SFX_FILES <- {
		nav = "ui_nav.mp3",
		on = "ui_on.mp3",
		off = "ui_off.mp3",
		tick = "ui_tick.mp3",
		reset = "ui_reset.mp3",
	};
	::AAA_DmgHud.UI_SFX <- {
		nav = "ui/aaa_dmg_hud/ui_nav.mp3",
		on = "ui/aaa_dmg_hud/ui_on.mp3",
		off = "ui/aaa_dmg_hud/ui_off.mp3",
		tick = "ui/aaa_dmg_hud/ui_tick.mp3",
		reset = "ui/aaa_dmg_hud/ui_reset.mp3",
	};
	if (!("col_pink" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.col_pink <- [233, 155, 155];
	if (!("col_gold" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.col_gold <- [255, 226, 102];
	if (!("dmg_anim" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.dmg_anim <- "apex";
	if (!("dmg_alpha" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.dmg_alpha <- "auto";
	if (!("dmg_speed" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.dmg_speed <- "normal";
	if (!("hp_ring_mode" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hp_ring_mode <- ::AAA_DmgHud.CFG.show_target_hp ? "fade" : "off";
	if (!("hud_enabled" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_enabled <- true;
	if (!("hud_force" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_force <- false;
	if (!("hud_mode" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_mode <- "kills";
	if (!("hud_pos" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_pos <- "bot";
	if (!("hud_scale" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_scale <- "1080p";
	if (!("hud_off_x" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_off_x <- 0;
	if (!("hud_off_y" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_off_y <- 0;
	if (!("hud_step" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hud_step <- 6;
	if (!("popup_mode" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.popup_mode <- "all";
	if (!("menu_lang" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.menu_lang <- "cn";
	if (!("lang_manual" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.lang_manual <- false;
	if (!("hm_enabled" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hm_enabled <- true;
	if (!("hm_sound" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hm_sound <- true;
	if (!("hm_vol" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.hm_vol <- 50;
	if (!("ui_sfx" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.ui_sfx <- true;
	if (!("ui_vol" in ::AAA_DmgHud.CFG)) ::AAA_DmgHud.CFG.ui_vol <- 50;
	if (!("PREFS_FILE" in ::AAA_DmgHud)) ::AAA_DmgHud.PREFS_FILE <- "aaa_dmg_hud_prefs.cfg";
}

::AAA_DmgHud.ScheduleCode <- function(code, delay)
{
	local w = Entities.First();
	if (w != null && w.IsValid())
	{
		DoEntFire("!self", "RunScriptCode", code, delay, null, w);
	}
	else
	{
		EntFire("worldspawn", "RunScriptCode", code, delay);
	}
};

::AAA_DmgHud.GetStyle <- function()
{
	local self = ::AAA_DmgHud;
	local s = self.CFG.outline;
	if (s in self.MODELS) return s;
	return "light";
};

::AAA_DmgHud.PrecacheStyleAssets <- function(styleName)
{
	local self = ::AAA_DmgHud;
	if (!(styleName in self.MODELS) || (styleName in self._precachedStyles)) return;
	local didEnt = self._spriteClassPrecached;
	foreach (tbl in [self.MODELS[styleName], self.MINI_MODELS[styleName], self.MICRO_MODELS[styleName], self.RINGS[styleName]])
	{
		foreach (_, mPath in tbl)
		{
			try
			{
				if (!IsModelPrecached(mPath)) PrecacheModel(mPath);
			}
			catch (e)
			{
				try { PrecacheModel(mPath); } catch (e0) {}
			}
			if (!didEnt)
			{
				try { PrecacheEntityFromTable("env_sprite", { model = mPath }); didEnt = true; } catch (e2) {}
			}
		}
	}
	self._spriteClassPrecached = didEnt;
	self._precachedStyles[styleName] <- true;
};

::AAA_DmgHud.PrecacheAssets <- function()
{
	local self = ::AAA_DmgHud;
	self.PrecacheStyleAssets(self.GetStyle());
};

::AAA_DmgHud.IsHumanSurvivor <- function(ent)
{
	if (ent == null) return false;
	try
	{
		if (!ent.IsValid()) return false;
		if (!ent.IsPlayer()) return false;
		if (!ent.IsSurvivor()) return false;
		if (IsPlayerABot(ent)) return false;
		return true;
	}
	catch (e) {}
	return false;
};

::AAA_DmgHud.IsShoveDamage <- function(attacker, dmgType)
{
	if (dmgType != 128) return false;
	local aw = attacker.GetActiveWeapon();
	if (aw != null && aw.IsValid())
	{
		if (aw.GetClassname() == "weapon_melee" && NetProps.GetPropInt(aw, "m_bInMeleeSwing") > 0)
			return false;
	}
	return true;
};

::AAA_DmgHud.HasLiveWitch <- function()
{
	local self = ::AAA_DmgHud;
	local now = Time();
	if ((now - self._witchScanTime) < 0.45) return self._hasWitchCached;
	self._witchScanTime = now;
	self._hasWitchCached = (Entities.FindByClassname(null, "witch") != null);
	return self._hasWitchCached;
};

::AAA_DmgHud.GetEntityWorldAnchor <- function(ent)
{
	if (ent == null || !ent.IsValid()) return null;
	try
	{
		return ent.EyePosition() + Vector(0, 0, 4);
	}
	catch (e) {}
	return ent.GetOrigin() + Vector(0, 0, 56);
};

::AAA_DmgHud.GetCameraBasis <- function(player)
{
	local self = ::AAA_DmgHud;
	local ang = player.EyeAngles();
	local pitch = ang.x * self.DEG2RAD;
	local yaw = ang.y * self.DEG2RAD;
	local cp = cos(pitch);
	local sp = sin(pitch);
	local cy = cos(yaw);
	local sy = sin(yaw);
	return {
		fwd = Vector(cp * cy, cp * sy, -sp),
		right = Vector(sy, -cy, 0.0),
		up = Vector(sp * cy, sp * sy, cp),
	};
};

::AAA_DmgHud.CreatePooledSprite <- function(slotIdx, modelKey, modelPath)
{
	local ent = null;
	try
	{
		ent = SpawnEntityFromTable("env_sprite", {
			targetname = "_aaa_dmg_sp_" + slotIdx,
			model = modelPath,
			rendermode = "2",
			renderfx = "0",
			renderamt = "0",
			rendercolor = "255 255 255",
			framerate = "0",
			scale = "0.28",
			HDRColorScale = "1.0",
			GlowProxySize = "2.0",
			spawnflags = "0",
			origin = Vector(0, 0, -4096),
		});
	}
	catch (e)
	{
		return null;
	}
	if (ent == null || !ent.IsValid()) return null;
	NetProps.SetPropInt(ent, "m_nRenderMode", 2);
	NetProps.SetPropInt(ent, "m_nBrightness", 0);
	return {
		idx = slotIdx,
		ent = ent,
		modelKey = modelKey,
		colStr = "255 255 255",
		inUse = false,
		visible = false,
		hideAt = -10.0,
	};
};

::AAA_DmgHud.HideSlot <- function(slot, now)
{
	slot.inUse = false;
	local ent = slot.ent;
	if (ent == null || !ent.IsValid())
	{
		slot.visible = false;
		return;
	}
	if (!slot.visible) return;
	NetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.0);
	NetProps.SetPropFloat(ent, "m_flScaleTime", 0.0);
	NetProps.SetPropInt(ent, "m_nBrightness", 0);
	ent.__KeyValueFromInt("renderamt", 0);
	DoEntFire("!self", "HideSprite", "", 0.0, null, ent);
	slot.visible = false;
	slot.hideAt = now;
};

::AAA_DmgHud.PruneDeadPool <- function()
{
	local self = ::AAA_DmgHud;
	local kept = [];
	foreach (slot in self._pool)
	{
		if (slot.ent != null && slot.ent.IsValid())
		{
			kept.append(slot);
		}
	}
	self._pool = kept;
};

::AAA_DmgHud.EnsureWarmPool <- function(count = 16, maxPerTick = 6)
{
	local self = ::AAA_DmgHud;
	self.PrecacheAssets();
	self.PruneDeadPool();
	if (count > self.MAX_POOL) count = self.MAX_POOL;
	local st = self.GetStyle();
	local mapTbl = self.MODELS[st];
	local seedChars = ["-", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "+"];
	local created = 0;
	while (self._pool.len() < count && created < maxPerTick)
	{
		local ch = seedChars[self._pool.len() % seedChars.len()];
		local s = self.CreatePooledSprite(self._pool.len(), st + ":" + ch, mapTbl[ch]);
		if (s == null) break;
		self._pool.append(s);
		created += 1;
	}
	if (self._pool.len() < count && !self._poolBuildScheduled)
	{
		self._poolBuildScheduled = true;
		self.ScheduleCode("::AAA_DmgHud._ContinueWarmPool(" + count + ")", 0.06);
	}
};

::AAA_DmgHud._ContinueWarmPool <- function(targetCount)
{
	local self = ::AAA_DmgHud;
	self._poolBuildScheduled = false;
	self.EnsureWarmPool(targetCount, 6);
};

::AAA_DmgHud.AcquireSlots <- function(targetKeys, targetModels)
{
	local self = ::AAA_DmgHud;
	local needed = targetKeys.len();
	local now = Time();
	local result = array(needed, null);
	local remaining = needed;

	// Single-pass pool scan: match exact cached glyph models first, keep general/recent fallbacks, avoid closure/array churn
	local anyFree = [];
	local recentFree = [];
	local reuseCooldown = self._srvTickDt * 2.2;
	if (reuseCooldown < 0.04) reuseCooldown = 0.04;
	local hasDead = false;
	foreach (slot in self._pool)
	{
		local ent = slot.ent;
		if (ent == null || !ent.IsValid())
		{
			hasDead = true;
			continue;
		}
		if (slot.inUse) continue;
		if ((now - slot.hideAt) <= reuseCooldown)
		{
			recentFree.append(slot);
			continue;
		}

		local claimed = false;
		if (remaining > 0)
		{
			for (local i = 0; i < needed; i += 1)
			{
				if (result[i] == null && targetKeys[i] == slot.modelKey)
				{
					slot.inUse = true;
					result[i] = slot;
					remaining -= 1;
					claimed = true;
					break;
				}
			}
		}
		if (!claimed) anyFree.append(slot);
	}
	if (hasDead) self.PruneDeadPool();

	local anyIdx = 0;
	for (local i = 0; i < needed && anyIdx < anyFree.len(); i += 1)
	{
		if (result[i] != null) continue;
		local sl = anyFree[anyIdx];
		anyIdx += 1;
		sl.inUse = true;
		result[i] = sl;
		remaining -= 1;
	}

	if (remaining > 0)
	{
		for (local i = 0; i < needed && self._pool.len() < self.MAX_POOL; i += 1)
		{
			if (result[i] != null) continue;
			local ns = self.CreatePooledSprite(self._pool.len(), targetKeys[i], targetModels[i]);
			if (ns == null) break;
			ns.inUse = true;
			self._pool.append(ns);
			result[i] = ns;
			remaining -= 1;
		}
	}

	if (remaining > 0 && recentFree.len() > 0)
	{
		local recIdx = 0;
		for (local i = 0; i < needed && recIdx < recentFree.len(); i += 1)
		{
			if (result[i] != null) continue;
			local sl = recentFree[recIdx];
			recIdx += 1;
			sl.inUse = true;
			result[i] = sl;
			remaining -= 1;
		}
	}

	// Evict oldest active popups only if pool is completely saturated
	local nextNeed = 0;
	while (nextNeed < needed && self._activePopups.len() > 0)
	{
		while (nextNeed < needed && result[nextNeed] != null) nextNeed += 1;
		if (nextNeed >= needed) break;
		local old = self._activePopups[0];
		self._activePopups.remove(0);
		foreach (sItem in old.items)
		{
			local sl = sItem.slot;
			if (sl.ent == null || !sl.ent.IsValid()) continue;
			while (nextNeed < needed && result[nextNeed] != null) nextNeed += 1;
			if (nextNeed < needed)
			{
				sl.inUse = true;
				result[nextNeed] = sl;
				nextNeed += 1;
			}
			else
			{
				self.HideSlot(sl, now);
			}
		}
	}

	local out = [];
	foreach (sl in result)
	{
		if (sl != null) out.append(sl);
	}
	return out;
};

::AAA_DmgHud.RetirePopupAt <- function(idx, now)
{
	local self = ::AAA_DmgHud;
	local p = self._activePopups[idx];
	foreach (item in p.items)
	{
		self.HideSlot(item.slot, now);
	}
	self._activePopups.remove(idx);
};

::AAA_DmgHud.RetirePopupTag <- function(ownerIdx, tag)
{
	local self = ::AAA_DmgHud;
	local now = Time();
	for (local i = self._activePopups.len() - 1; i >= 0; i -= 1)
	{
		local p = self._activePopups[i];
		if (p.ownerIdx == ownerIdx && p.tag == tag)
		{
			self.RetirePopupAt(i, now);
		}
	}
};

::AAA_DmgHud.VecDot <- function(a, b)
{
	return a.x * b.x + a.y * b.y + a.z * b.z;
};

::AAA_DmgHud.StartFastRetire <- function(p, now, fadeDur = 0.11)
{
	local targetDie = now + fadeDur;
	if (p.retiring && p.dieAt <= targetDie) return;
	p.retiring = true;
	if (p.dieAt > targetDie) p.dieAt = targetDie;
	p.fadeStarted = true;
	foreach (item in p.items)
	{
		local ent = item.slot.ent;
		if (ent == null || !ent.IsValid()) continue;
		NetProps.SetPropFloat(ent, "m_flBrightnessTime", fadeDur);
		NetProps.SetPropInt(ent, "m_nBrightness", 0);
	}
};

::AAA_DmgHud.GetPlayerInterpPad <- function(ownerIdx, now)
{
	local self = ::AAA_DmgHud;
	if (ownerIdx in self._interpCache)
	{
		local ent = self._interpCache[ownerIdx];
		if ((now - ent.t) < 1.0) return ent.pad;
	}
	local tickDt = self._srvTickDt;
	local lerp = (tickDt > 0.020) ? 0.10 : 0.02;
	try
	{
		local sInterp = Convars.GetClientConvarValue("cl_interp", ownerIdx);
		local sRatio = Convars.GetClientConvarValue("cl_interp_ratio", ownerIdx);
		local sUp = Convars.GetClientConvarValue("cl_updaterate", ownerIdx);
		local ci = (sInterp != null && sInterp != "") ? sInterp.tofloat() : 0.1;
		local cr = (sRatio != null && sRatio != "") ? sRatio.tofloat() : 2.0;
		local cu = (sUp != null && sUp != "") ? sUp.tofloat() : 30.0;
		if (cu < 10.0) cu = 10.0;
		local ratioLerp = (cr > 0.0) ? (cr / cu) : 0.0;
		lerp = (ci > ratioLerp) ? ci : ratioLerp;
	}
	catch (e) {}
	if (lerp < 0.0) lerp = 0.0;
	else if (lerp > 0.25) lerp = 0.25;
	// client.dll GetInterpolationAmount ~= lerp + 1 tick; pad lifetime beyond ~25ms baseline
	// so full Hermite rise completes cleanly before HideSprite at any tickrate / cl_interp setting.
	local pad = (lerp + tickDt) - 0.025;
	if (pad < 0.0) pad = 0.0;
	else if (pad > 0.18) pad = 0.18;
	self._interpCache[ownerIdx] <- { t = now, pad = pad };
	return pad;
};

::AAA_DmgHud.EvalRiseT <- function(t, smoothLaunch = false)
{
	if (t <= 0.0) return 0.0;
	if (t >= 1.0) return 1.0;
	// Gentle monotonic ease-out (1.28 -> 0.72 velocity ratio): brisk immediate launch so rapid hits
	// clear the spawn zone cleanly even under 100ms 30-Tick lerp with zero top-of-arc catch-up.
	return t * (1.28 - 0.28 * t);
};

::AAA_DmgHud.ChooseDmgArcParams <- function(st, targetKey, hasKill, now, isMiniSpark = false)
{
	if (!("dmgArcSeq" in st)) st.dmgArcSeq <- 0;
	if (!("dmgArcTarget" in st)) st.dmgArcTarget <- 0;
	if (!("dmgArcTime" in st)) st.dmgArcTime <- -99.0;
	if (targetKey <= 0 || st.dmgArcTarget != targetKey || (now - st.dmgArcTime) > 0.65)
	{
		st.dmgArcSeq = 0;
	}
	local idx = st.dmgArcSeq;
	st.dmgArcSeq += 1;
	st.dmgArcTarget = targetKey;
	st.dmgArcTime = now;

	if (isMiniSpark)
	{
		// Compact 0.72x ember plume emerging right from behind warm-gold cumulative total (tight stacked overlap).
		local sVx = [1.85, 2.75, 1.35, 2.35, 3.05, 1.65];
		local sVy = [3.95, 3.25, 4.45, 3.60, 2.95, 4.20];
		local sDx = [ 0.04,  0.16, -0.10,  0.10,  0.20, -0.04];
		local sDy = [ 0.04, -0.06,  0.16,  0.00, -0.08,  0.12];
		local k = idx % 6;
		local j = (((idx * 37 + 13) % 100) / 100.0 - 0.5) * 0.22;
		return {
			vx = sVx[k] + j * 0.65,
			vy = sVy[k] + j * 0.55,
			grav = 8.4,
			dx = sDx[k] + j * 0.22,
			dy = sDy[k],
			dur = 0.48,
			align = 0,
		};
	}

	if (hasKill)
	{
		// Reserve left side strictly for k+N skull combo: compact 1:1 right-curving arcs.
		local kPat = [0.34, 0.84, 0.52, 0.96, 0.28, 0.68];
		local pVal = kPat[idx % kPat.len()];
		local j = (((idx * 43 + 11) % 100) / 100.0 - 0.5) * 0.16;
		local dir = pVal + j;
		if (dir < 0.22) dir = 0.22;
		return {
			vx = dir * 3.45 + 0.62,
			vy = 4.85 + ((idx * 29) % 36) * 0.030,
			grav = 9.95,
			dx = 0.46 + (dir - 0.22) * 0.25,
			dy = 0.50 + ((idx % 3) - 1) * 0.14,
			dur = 0.74,
			align = 1,
		};
	}

	// 1:1 HTML-calibrated compact parabolic fountain (scaled by real visible glyph cap-height):
	// bursts from a tight central cluster with natural newest-on-top layered overlap.
	local pat = [0.25, 0.85, -0.45, 0.55, -0.80, 0.10, 0.95, -0.25];
	local pVal = pat[idx % pat.len()];
	local j = (((idx * 53 + 17) % 100) / 100.0 - 0.5) * 0.24;
	local dir = pVal + j;
	return {
		vx = dir * 3.85 + 0.52,
		vy = 4.75 + ((idx * 29) % 42) * 0.030,
		grav = 9.95,
		dx = 0.44 + dir * 0.48,
		dy = 0.50 + ((idx % 3) - 1) * 0.15,
		dur = 0.74,
		align = 0,
	};
};

::AAA_DmgHud.BumpDmgDepthLayers <- function(ownerIdx, targetKey, maxDepth)
{
	local self = ::AAA_DmgHud;
	foreach (p in self._activePopups)
	{
		if (p.ownerIdx != ownerIdx || p.tag != "dmg") continue;
		if (targetKey > 0 && p.targetKey != targetKey) continue;
		if (p.depthLayers < maxDepth) p.depthLayers += 1;
	}
};

::AAA_DmgHud.TrimPerTargetDmg <- function(targetKey, maxKeep, now)
{
	local self = ::AAA_DmgHud;
	if (targetKey <= 0 || maxKeep <= 0) return;
	local live = [];
	foreach (p in self._activePopups)
	{
		if (p.tag == "dmg" && p.targetKey == targetKey && !p.retiring)
		{
			live.append(p);
		}
	}
	while (live.len() >= maxKeep)
	{
		self.StartFastRetire(live[0], now, 0.14);
		live.remove(0);
	}
};

::AAA_DmgHud.FindEvictIdx <- function(wantTag)
{
	local self = ::AAA_DmgHud;
	local firstAny = -1;
	local firstDmg = -1;
	for (local i = 0; i < self._activePopups.len(); i += 1)
	{
		local p = self._activePopups[i];
		if (wantTag != "" && p.tag != wantTag) continue;
		if (firstAny < 0) firstAny = i;
		if (wantTag == "" && p.tag == "dmg" && firstDmg < 0) firstDmg = i;
		if (p.retiring) return i;
	}
	if (wantTag == "" && firstDmg >= 0) return firstDmg;
	return firstAny;
};

::AAA_DmgHud.EnforcePopupBudget <- function(tag, now)
{
	local self = ::AAA_DmgHud;
	if (tag == "dmg")
	{
		local dmgCount = 0;
		foreach (p in self._activePopups)
		{
			if (p.tag == "dmg") dmgCount += 1;
		}
		while (dmgCount >= self.MAX_DMG_POPUPS)
		{
			local rmIdx = self.FindEvictIdx("dmg");
			if (rmIdx < 0) break;
			self.RetirePopupAt(rmIdx, now);
			dmgCount -= 1;
		}
	}
	while (self._activePopups.len() >= self.MAX_ACTIVE_POPUPS)
	{
		local rmIdx = self.FindEvictIdx("");
		if (rmIdx < 0) break;
		self.RetirePopupAt(rmIdx, now);
	}
};

::AAA_DmgHud.EnsureThinker <- function()
{
	local self = ::AAA_DmgHud;
	local now = Time();
	if (self._thinkEnt != null && self._thinkEnt.IsValid() && self._lastThinkTime > 0.0 && (now - self._lastThinkTime) < 0.4)
	{
		return self._thinkEnt;
	}

	local tname = "_aaa_dmg_thinker";
	local ent = Entities.FindByName(null, tname);
	if (ent == null || !ent.IsValid())
	{
		try
		{
			ent = SpawnEntityFromTable("info_target", { targetname = tname });
		}
		catch (e)
		{
			return null;
		}
	}
	if (ent != null && ent.IsValid())
	{
		ent.ValidateScriptScope();
		local sc = ent.GetScriptScope();
		sc.DmgHudThink <- function() {
			return ::AAA_DmgHud.TickPopups();
		};
		AddThinkToEnt(ent, "DmgHudThink");
		self._thinkEnt = ent;
		self._lastThinkTime = now;
	}
	return ent;
};

::AAA_DmgHud.TickPopups <- function()
{
	local self = ::AAA_DmgHud;
	local now = Time();
	local rawDt = (self._lastThinkTime > 0.0) ? (now - self._lastThinkTime) : self._srvTickDt;
	if (self._wasActiveTick && rawDt >= 0.005 && rawDt <= 0.045)
	{
		if (!self._tickProbed)
		{
			self._srvTickDt = rawDt;
			self._tickProbed = true;
		}
		else
		{
			self._srvTickDt = self._srvTickDt * 0.7 + rawDt * 0.3;
		}
	}
	local dt = rawDt;
	if (dt < 0.002) dt = 0.01;
	else if (dt > 0.05) dt = 0.05;
	local lowTick = (self._srvTickDt > 0.020);
	local pushAlpha = dt * 15.0;
	if (lowTick && pushAlpha > 0.45) pushAlpha = 0.45;
	else if (pushAlpha > 1.0) pushAlpha = 1.0;
	self._lastThinkTime = now;
	self.PollMenuConvarCommands(now);
	// Measure exact server interval_per_tick on first 2 idle ticks, then sleep light when idle;
	// when popups are active, run every server tick (30Hz @ 30-tick, 100Hz @ 100-tick) to feed uniform
	// samples into client-side CInterpolatedVar Hermite interpolation via SetLocalOrigin().
	if (self._activePopups.len() == 0)
	{
		self._wasActiveTick = false;
		if (!self._tickProbed)
		{
			if (!self._wasProbeTick)
			{
				self._wasProbeTick = true;
				return 0.001;
			}
			if (rawDt >= 0.005 && rawDt <= 0.045)
			{
				self._srvTickDt = rawDt;
				self._tickProbed = true;
			}
			self._wasProbeTick = false;
		}
		return 0.04;
	}
	self._wasActiveTick = true;

	local nextList = [];
	foreach (p in self._activePopups)
	{
		if (now >= p.dieAt)
		{
			foreach (item in p.items)
			{
				self.HideSlot(item.slot, now);
			}
			continue;
		}

		local motion = ("motion" in p) ? p.motion : "rise";
		if (motion == "cum")
		{
			// Style B (Apex Hybrid): anchored warm-gold rolling cumulative total with smooth target tracking,
			// crit red flash + 0.12s scale punch, per-digit Tick-0 snap safety, and gentle idle float-away.
			if (p.isCritCol && !p.retiring && now >= p.critUntil)
			{
				local goldStr = format("%d %d %d", self.CFG.col_gold[0], self.CFG.col_gold[1], self.CFG.col_gold[2]);
				foreach (item in p.items)
				{
					local sl = item.slot;
					if (sl.ent != null && sl.ent.IsValid() && sl.visible)
					{
						// KeyValue("rendercolor", "R G B") resets m_clrRender.a to 0 in server.dll; restore renderamt=255
						// (m_nBrightness already carries p.peakAlpha so renderamt stays 255 to avoid double-alpha dimming).
						sl.ent.__KeyValueFromString("rendercolor", goldStr);
						sl.ent.__KeyValueFromInt("renderamt", 255);
						sl.colStr <- goldStr;
					}
				}
				p.isCritCol = false;
			}

			local startFloatFade = false;
			local floatFadeDur = 0.34;
			if (!p.cumFloating && now >= p.floatAt)
			{
				p.cumFloating = true;
				p.floatStart = now;
				p.trackEnt = null;
				if (!p.fadeStarted)
				{
					startFloatFade = true;
					local remF = p.dieAt - now;
					floatFadeDur = (remF < 0.08) ? 0.08 : remF;
					p.fadeStarted = true;
				}
			}

			local drawOrigin = p.curOrigin;
			if (!p.cumFloating)
			{
				if (p.trackEnt != null && p.trackEnt.IsValid())
				{
					local alive = true;
					if (p.trackEnt.IsPlayer())
					{
						if (p.trackEnt.GetHealth() <= 0 || p.trackEnt.IsIncapacitated()) alive = false;
					}
					else
					{
						if (p.trackEnt.GetHealth() <= 0) alive = false;
					}
					if (!alive)
					{
						p.trackEnt = null;
						p.targetDead = true;
						local deadHold = 0.38 / self.GetDmgSpeedMult();
						if (p.floatAt > now + deadHold)
						{
							p.floatAt = now + deadHold;
							p.dieAt = p.floatAt + p.floatDur + p.interpPad;
						}
					}
					else
					{
						local liveRaw = self.GetEntityWorldAnchor(p.trackEnt);
						if (liveRaw != null)
						{
							local fOff = ("frontOffset" in p) ? p.frontOffset : 0.0;
							local ePull = ("eyePull" in p) ? p.eyePull : 16.0;
							local wantOrig = liveRaw + p.eyeDir * (ePull + fOff) + p.camRight * (0.46 * p.unit) + p.upDir * (0.58 * p.unit);
							local trackA = dt * 14.0;
							if (trackA > 0.65) trackA = 0.65;
							p.curOrigin = p.curOrigin + (wantOrig - p.curOrigin) * trackA;
							drawOrigin = p.curOrigin;
						}
					}
				}
			}
			else
			{
				local ft = (p.floatDur > 0.0) ? ((now - p.floatStart) / p.floatDur) : 1.0;
				if (ft < 0.0) ft = 0.0;
				else if (ft > 1.25) ft = 1.25;
				local easeF = ft * (1.28 - 0.28 * ft);
				drawOrigin = p.curOrigin + p.upDir * (1.45 * p.unit * easeF);
			}

			local doPunchRet = (p.needPunch && !p.punchSent && now > p.punchTick + 0.0001);
			foreach (item in p.items)
			{
				local ent = item.slot.ent;
				if (ent == null || !ent.IsValid()) continue;
				if (now <= item.spawnTick + 0.0001) continue;
				if (!item.noInterpCleared)
				{
					local fxC = NetProps.GetPropInt(ent, "m_fEffects");
					if ((fxC & 8) != 0) NetProps.SetPropInt(ent, "m_fEffects", fxC & (~8));
					item.noInterpCleared = true;
				}
				if (doPunchRet)
				{
					NetProps.SetPropFloat(ent, "m_flScaleTime", 0.12);
					NetProps.SetPropFloat(ent, "m_flSpriteScale", p.targetScale);
				}
				local tPos = drawOrigin + p.camRight * item.charOff;
				local lpC = item.lastPos;
				local movedC = (lpC == null);
				if (!movedC)
				{
					local dxC = tPos.x - lpC.x;
					local dyC = tPos.y - lpC.y;
					local dzC = tPos.z - lpC.z;
					if ((dxC * dxC + dyC * dyC + dzC * dzC) >= 0.000001) movedC = true;
				}
				if (movedC)
				{
					ent.SetLocalOrigin(tPos);
					item.lastPos = tPos;
				}
				if (startFloatFade)
				{
					NetProps.SetPropFloat(ent, "m_flBrightnessTime", floatFadeDur);
					NetProps.SetPropInt(ent, "m_nBrightness", 0);
				}
				else if (item.needFadeIn && !item.fadeInSent && !p.fadeStarted && !p.retiring)
				{
					local cumPeakFi = ("peakAlpha" in p) ? p.peakAlpha : 255;
					NetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.055);
					NetProps.SetPropInt(ent, "m_nBrightness", cumPeakFi);
					item.fadeInSent = true;
				}
			}
			if (doPunchRet)
			{
				p.punchSent = true;
				p.needPunch = false;
			}
			nextList.append(p);
			continue;
		}

		// Tick-0 guard: if TickPopups runs on the exact same server tick as SpawnSpriteList,
		// keep Tick-0's SetOrigin() (EF_NOINTERP) snapshot intact so recycled sprites never streak.
		if (now <= p.startTime + 0.0001)
		{
			nextList.append(p);
			continue;
		}

		local elapsed = now - p.startTime;
		local smoothLaunch = ("smoothLaunch" in p) ? p.smoothLaunch : false;
		local moveOff = null;
		if (motion == "arc")
		{
			local dtMove = elapsed;
			local maxMove = p.riseDur + 0.05;
			if (dtMove > maxMove) dtMove = maxMove;
			local dStep = ("depthStep" in p) ? p.depthStep : 2.6;
			moveOff = p.velVec * dtMove - p.upDir * (0.5 * p.gravAcc * dtMove * dtMove) + p.awayDir * (p.depthLayers * dStep);
		}
		else
		{
			local t = (p.riseDur > 0.0) ? (elapsed / p.riseDur) : 1.0;
			if (t < 0.0) t = 0.0;
			else if (t > 1.0) t = 1.0;
			local easeT = self.EvalRiseT(t, smoothLaunch);

			local pushDiff = p.targetPush - p.curPush;
			local absDiff = (pushDiff < 0.0) ? -pushDiff : pushDiff;
			if (absDiff > 0.015) p.curPush += pushDiff * pushAlpha;
			else p.curPush = p.targetPush;
			moveOff = p.riseVec * easeT + p.upDir * p.curPush + p.awayDir * (p.depthLayers * 2.5);
		}

		local clearNoInterp = !p.noInterpCleared;
		local doFadeIn = (!p.fadeInSent && ("needFadeIn" in p) && p.needFadeIn);
		local doPunch = (!p.punchSent && p.needPunch);
		local rem = p.dieAt - now;
		local fadeWin = ("fadeOutDur" in p) ? p.fadeOutDur : 0.22;
		local doFade = (!p.fadeStarted && rem <= fadeWin);
		local fadeDur = (rem < 0.08) ? 0.08 : rem;
		local peakAlpha = ("peakAlpha" in p) ? p.peakAlpha : 255;

		foreach (item in p.items)
		{
			local ent = item.slot.ent;
			if (ent == null || !ent.IsValid()) continue;
			if (clearNoInterp)
			{
				local fx = NetProps.GetPropInt(ent, "m_fEffects");
				if ((fx & 8) != 0)
				{
					NetProps.SetPropInt(ent, "m_fEffects", fx & (~8));
				}
			}
			if (doPunch)
			{
				NetProps.SetPropFloat(ent, "m_flScaleTime", smoothLaunch ? 0.13 : 0.11);
				NetProps.SetPropFloat(ent, "m_flSpriteScale", p.targetScale);
			}
			local targetPos = item.basePos + moveOff;
			local lp = ("lastPos" in item) ? item.lastPos : null;
			local moved = (lp == null);
			if (!moved)
			{
				local dx = targetPos.x - lp.x;
				local dy = targetPos.y - lp.y;
				local dz = targetPos.z - lp.z;
				if ((dx * dx + dy * dy + dz * dz) >= 0.000001) moved = true;
			}
			if (moved)
			{
				// SetLocalOrigin updates m_vecOrigin, m_cellX/Y/Z, m_flSimulationTime, and spatial partition
				// WITHOUT invoking Teleport/EF_NOINTERP, unlocking full display-FPS Hermite interpolation.
				ent.SetLocalOrigin(targetPos);
				item.lastPos = targetPos;
			}
			if (doFade)
			{
				NetProps.SetPropFloat(ent, "m_flBrightnessTime", fadeDur);
				NetProps.SetPropInt(ent, "m_nBrightness", 0);
			}
			else if (doFadeIn && !p.fadeStarted && !p.retiring)
			{
				NetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.055);
				NetProps.SetPropInt(ent, "m_nBrightness", peakAlpha);
			}
		}
		if (clearNoInterp) p.noInterpCleared = true;
		if (doFadeIn) p.fadeInSent = true;
		if (doPunch) p.punchSent = true;
		if (doFade) p.fadeStarted = true;
		nextList.append(p);
	}

	self._activePopups = nextList;
	return 0.01;
};

::AAA_DmgHud.ApplySlotVisual <- function(sl, chKey, modelPath, pos, now, scaleVal, colStr, resetInterp, initAlpha = 255)
{
	local ent = sl.ent;
	if (sl.modelKey != chKey)
	{
		ent.SetModel(modelPath);
		sl.modelKey = chKey;
	}
	if (resetInterp)
	{
		// Tick 0 snap: SetOrigin() invokes Teleport + EF_NOINTERP (auto-cleared after Tick-0 snapshot)
		ent.SetOrigin(pos);
	}
	else
	{
		// Continuous in-place update (e.g. active HP ring): preserve client Hermite interpolation
		ent.SetLocalOrigin(pos);
	}
	NetProps.SetPropFloat(ent, "m_flScaleTime", 0.0);
	NetProps.SetPropFloat(ent, "m_flSpriteScale", scaleVal);
	if (!("colStr" in sl) || sl.colStr != colStr)
	{
		ent.__KeyValueFromString("rendercolor", colStr);
		sl.colStr <- colStr;
	}
	NetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.0);
	NetProps.SetPropInt(ent, "m_nBrightness", initAlpha);
	ent.__KeyValueFromInt("renderamt", 255);
	if (!sl.visible)
	{
		DoEntFire("!self", "ShowSprite", "", 0.0, null, ent);
		sl.visible = true;
	}
};

::AAA_DmgHud.SpawnSpriteList <- function(ownerIdx, tag, targetKeys, targetModels, itemAdvs, totalAdv, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseVec, alignMode, isPunch, targetKey = 0, awayDir = null, unit = 16.06, lane = 0, initAlpha = 115, peakAlpha = 255)
{
	// alignMode: -1 = right-align ending at anchorPos, 0 = centered, +1 = left-align starting at anchorPos
	local self = ::AAA_DmgHud;
	local len = targetKeys.len();
	if (len <= 0) return;

	if (scaleIdx < 1) scaleIdx = 1;
	if (scaleIdx > 4) scaleIdx = 4;

	// CSprite m_flSpriteScale is 8-bit SPROP_ROUNDDOWN over [0..64] -> steps of 0.25098.
	local targetScale = scaleIdx * 0.25098 + 0.025;
	local needPunch = (isPunch && scaleIdx < 4);
	local initScale = needPunch ? ((scaleIdx + 1) * 0.25098 + 0.025) : targetScale;

	local now = Time();
	local interpPad = self.GetPlayerInterpPad(ownerIdx, now);
	local smoothLaunch = (interpPad >= 0.05);
	local awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
	self.EnforcePopupBudget(tag, now);

	local slots = self.AcquireSlots(targetKeys, targetModels);
	if (slots.len() < len)
	{
		foreach (sl in slots) self.HideSlot(sl, now);
		return;
	}

	local perItem = (typeof(rgbArr[0]) == "array");
	local cursor = -0.5 * totalAdv;
	if (alignMode > 0) cursor = 0.0;
	else if (alignMode < 0) cursor = -totalAdv;

	// Crisp in-sync 170-FPS fade-in for all new 3D popups (damage, crits, skull +1, pure skull, initial HP ring):
	// Tick 0 starts at alpha=115 (immediately legible with zero 100ms invisible lag),
	// then Tick 1 ramps 115 -> 255 smoothly over 0.055s in lockstep across all glyphs.
	local items = [];
	for (local i = 0; i < len; i += 1)
	{
		local sl = slots[i];
		local chKey = targetKeys[i];
		local centerOffset = cursor + 0.5 * itemAdvs[i];
		cursor += itemAdvs[i];
		local itemCol = perItem ? rgbArr[i] : rgbArr;
		local colStr = format("%d %d %d", itemCol[0], itemCol[1], itemCol[2]);
		local pos = anchorPos + camRight * centerOffset;
		self.ApplySlotVisual(sl, chKey, targetModels[i], pos, now, initScale, colStr, true, initAlpha);
		items.append({
			slot = sl,
			basePos = pos,
			lastPos = pos,
		});
	}

	local wasEmpty = (self._activePopups.len() == 0);
	self._activePopups.append({
		ownerIdx = ownerIdx,
		tag = tag,
		motion = "rise",
		targetKey = targetKey,
		lane = lane,
		startTime = now,
		riseDur = dur,
		dieAt = now + dur + interpPad,
		anchorPos = anchorPos,
		upDir = camUp,
		awayDir = awayVec,
		totalAdv = totalAdv,
		unit = unit,
		riseVec = riseVec,
		curPush = 0.0,
		targetPush = 0.0,
		depthLayers = 0,
		retiring = false,
		needPunch = needPunch,
		needFadeIn = true,
		fadeInSent = false,
		peakAlpha = peakAlpha,
		fadeOutDur = 0.22 / self.GetDmgSpeedMult(),
		smoothLaunch = smoothLaunch,
		noInterpCleared = false,
		punchSent = false,
		targetScale = targetScale,
		fadeStarted = false,
		items = items,
	});
	local tent = self.EnsureThinker();
	if (wasEmpty && tent != null && tent.IsValid())
	{
		AddThinkToEnt(tent, "DmgHudThink");
	}
};

::AAA_DmgHud.SpawnParabolicNumber <- function(ownerIdx, tag, text, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, velVec, gravAcc, alignMode, isPunch, targetKey, awayDir, baseDepth, depthStep = 2.6, initAlpha = 115, peakAlpha = 255, fadeOutDur = 0.22, maxPerTarget = 16, glyphTier = 0, maxDepth = 12)
{
	local self = ::AAA_DmgHud;
	local len = text.len();
	if (len <= 0) return;

	local sc = scaleIdx;
	if (sc < 1) sc = 1;
	if (sc > 4) sc = 4;
	local gTier = (glyphTier == true) ? 1 : ((glyphTier == false || glyphTier == null) ? 0 : glyphTier);
	local styleKey = self.GetStyle();
	local useMicro = (gTier >= 2 && ("MICRO_MODELS" in self) && (styleKey in self.MICRO_MODELS));
	local useMini = (!useMicro && gTier == 1 && (styleKey in self.MINI_MODELS));
	local quadSize = (useMicro ? 8.03 : 16.06) * sc;
	local targetScale = sc * 0.25098 + 0.025;
	local needPunch = (isPunch && sc < 4);
	local initScale = needPunch ? ((sc + 1) * 0.25098 + 0.025) : targetScale;

	local modelMap = useMicro ? self.MICRO_MODELS[styleKey] : (useMini ? self.MINI_MODELS[styleKey] : self.MODELS[styleKey]);
	local advMap = useMicro ? self.MICRO_ADV[styleKey] : (useMini ? self.MINI_ADV[styleKey] : self.ADV[styleKey]);
	local keyPfx = useMicro ? (styleKey + ":u:") : (useMini ? (styleKey + ":m:") : (styleKey + ":"));

	local targetKeys = [];
	local targetModels = [];
	local charAdvs = [];
	local totalAdv = 0.0;
	for (local i = 0; i < len; i += 1)
	{
		local ch = text.slice(i, i + 1);
		if (!(ch in modelMap)) ch = "0";
		local adv = ((ch in advMap) ? advMap[ch] : (useMini ? 0.32 : 0.45)) * quadSize;
		targetKeys.append(keyPfx + ch);
		targetModels.append(modelMap[ch]);
		charAdvs.append(adv);
		totalAdv += adv;
	}

	local now = Time();
	local interpPad = self.GetPlayerInterpPad(ownerIdx, now);
	local smoothLaunch = (interpPad >= 0.05);
	local awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
	self.TrimPerTargetDmg(targetKey, maxPerTarget, now);
	self.BumpDmgDepthLayers(ownerIdx, targetKey, maxDepth);
	self.EnforcePopupBudget(tag, now);

	local slots = self.AcquireSlots(targetKeys, targetModels);
	if (slots.len() < len)
	{
		foreach (sl in slots) self.HideSlot(sl, now);
		return;
	}

	local colStr = format("%d %d %d", rgbArr[0], rgbArr[1], rgbArr[2]);
	local cursor = -0.5 * totalAdv;
	if (alignMode > 0) cursor = 0.0;
	else if (alignMode < 0) cursor = -totalAdv;
	local depthBaseVec = awayVec * (baseDepth * depthStep);

	local items = [];
	for (local i = 0; i < len; i += 1)
	{
		local sl = slots[i];
		local centerOffset = cursor + 0.5 * charAdvs[i];
		cursor += charAdvs[i];
		local pos = anchorPos + depthBaseVec + camRight * centerOffset;
		self.ApplySlotVisual(sl, targetKeys[i], targetModels[i], pos, now, initScale, colStr, true, initAlpha);
		items.append({
			slot = sl,
			basePos = pos,
			lastPos = pos,
		});
	}

	local wasEmpty = (self._activePopups.len() == 0);
	self._activePopups.append({
		ownerIdx = ownerIdx,
		tag = tag,
		motion = "arc",
		targetKey = targetKey,
		startTime = now,
		riseDur = dur,
		dieAt = now + dur + interpPad,
		anchorPos = anchorPos,
		upDir = camUp,
		awayDir = awayVec,
		totalAdv = totalAdv,
		unit = quadSize,
		velVec = velVec,
		gravAcc = gravAcc,
		depthLayers = 0,
		depthStep = depthStep,
		retiring = false,
		needPunch = needPunch,
		needFadeIn = true,
		fadeInSent = false,
		peakAlpha = peakAlpha,
		fadeOutDur = fadeOutDur,
		smoothLaunch = smoothLaunch,
		noInterpCleared = false,
		punchSent = false,
		targetScale = targetScale,
		fadeStarted = false,
		items = items,
	});
	local tent = self.EnsureThinker();
	if (wasEmpty && tent != null && tent.IsValid())
	{
		AddThinkToEnt(tent, "DmgHudThink");
	}
};

::AAA_DmgHud.MarkCumulativeTargetDead <- function(ownerIdx, targetKey, now)
{
	local self = ::AAA_DmgHud;
	foreach (p in self._activePopups)
	{
		if (p.ownerIdx == ownerIdx && p.tag == "dmg_tot" && p.targetKey == targetKey && !p.retiring)
		{
			p.trackEnt = null;
			p.targetDead = true;
			local deadHold = 0.40 / self.GetDmgSpeedMult();
			if (!p.cumFloating && p.floatAt > now + deadHold)
			{
				p.floatAt = now + deadHold;
				p.dieAt = p.floatAt + p.floatDur + p.interpPad;
			}
		}
	}
};

::AAA_DmgHud.UpdateOrSpawnCumulativeTotal <- function(ownerIdx, targetEnt, targetKey, dmg, isHs, isKill, anchor, camRight, camUp, eyeDir, scaleIdx, awayDir, frontOffset, now, glyphTier = 0, peakAlpha = 255, allowPunch = true, eyePull = 16.0)
{
	local self = ::AAA_DmgHud;
	local sc = scaleIdx;
	if (sc < 1) sc = 1;
	if (sc > 4) sc = 4;
	local gTier = (glyphTier == true) ? 1 : ((glyphTier == false || glyphTier == null) ? 0 : glyphTier);
	local styleKey = self.GetStyle();
	local useMicro = (gTier >= 2 && ("MICRO_MODELS" in self) && (styleKey in self.MICRO_MODELS));
	local useMini = (!useMicro && gTier == 1 && (styleKey in self.MINI_MODELS));
	local quadSize = (useMicro ? 8.03 : 16.06) * sc;
	local targetScale = sc * 0.25098 + 0.025;
	local effUnit = useMicro ? quadSize : (quadSize * (useMini ? 0.72 : 1.0));
	local totPos = anchor + eyeDir * frontOffset + camRight * (0.46 * effUnit) + camUp * (0.58 * effUnit);
	local interpPad = self.GetPlayerInterpPad(ownerIdx, now);
	local spdMult = self.GetDmgSpeedMult();
	local holdDur = (isKill ? 0.42 : 0.88) / spdMult;
	local floatDur = 0.38 / spdMult;
	local mergeWin = (0.88 / spdMult) + 0.04;

	local found = null;
	foreach (p in self._activePopups)
	{
		if (p.ownerIdx == ownerIdx && p.tag == "dmg_tot" && p.targetKey == targetKey && !p.retiring && !p.cumFloating)
		{
			if ((now - p.lastHitTime) <= mergeWin)
			{
				found = p;
				break;
			}
		}
	}

	local newTotal = (found != null) ? (found.cumDmg + dmg) : dmg;
	local text = "-" + newTotal;
	local len = text.len();
	local modelMap = useMicro ? self.MICRO_MODELS[styleKey] : (useMini ? self.MINI_MODELS[styleKey] : self.MODELS[styleKey]);
	local advMap = useMicro ? self.MICRO_ADV[styleKey] : (useMini ? self.MINI_ADV[styleKey] : self.ADV[styleKey]);
	local keyPfx = useMicro ? (styleKey + ":u:") : (useMini ? (styleKey + ":m:") : (styleKey + ":"));

	local targetKeys = [];
	local targetModels = [];
	local charAdvs = [];
	local totalAdv = 0.0;
	for (local i = 0; i < len; i += 1)
	{
		local ch = text.slice(i, i + 1);
		if (!(ch in modelMap)) ch = "0";
		local adv = ((ch in advMap) ? advMap[ch] : (useMini ? 0.32 : 0.45)) * quadSize;
		targetKeys.append(keyPfx + ch);
		targetModels.append(modelMap[ch]);
		charAdvs.append(adv);
		totalAdv += adv;
	}

	local useRed = isHs || (found != null && now < found.critUntil);
	local critUntil = isHs ? (now + 0.24) : ((found != null && now < found.critUntil) ? found.critUntil : -1.0);
	local colArr = useRed ? self.CFG.col_red : self.CFG.col_gold;
	local colStr = format("%d %d %d", colArr[0], colArr[1], colArr[2]);
	local doPunchNow = (allowPunch && (isHs || isKill) && sc < 4);
	local applyScale = doPunchNow ? ((sc + 1) * 0.25098 + 0.025) : targetScale;
	local updNewAlpha = (peakAlpha < 160) ? peakAlpha : 160;
	local spawnInitAlpha = (peakAlpha * 0.52 + 0.5).tointeger();
	if (spawnInitAlpha < 75) spawnInitAlpha = 75;
	else if (spawnInitAlpha > 130) spawnInitAlpha = 130;

	if (found != null)
	{
		local oldLen = found.items.len();
		if (len > oldLen)
		{
			local extraKeys = [];
			local extraModels = [];
			for (local k = oldLen; k < len; k += 1)
			{
				extraKeys.append(targetKeys[k]);
				extraModels.append(targetModels[k]);
			}
			local extraSlots = self.AcquireSlots(extraKeys, extraModels);
			if (extraSlots.len() < extraKeys.len())
			{
				foreach (esl in extraSlots) self.HideSlot(esl, now);
				return { hitCount = found.hitCount, totalAdv = found.totalAdv, origin = found.curOrigin, frontOffset = found.frontOffset, unit = found.unit };
			}
			foreach (esl in extraSlots)
			{
				found.items.append({
					slot = esl,
					charOff = 0.0,
					basePos = totPos,
					lastPos = null,
					noInterpCleared = false,
					spawnTick = now,
					needFadeIn = true,
					fadeInSent = false,
				});
			}
		}
		else if (len < oldLen)
		{
			for (local r = oldLen - 1; r >= len; r -= 1)
			{
				self.HideSlot(found.items[r].slot, now);
				found.items.remove(r);
			}
		}

		local delta = totPos - found.curOrigin;
		if (delta.Length() > 140.0) found.curOrigin = totPos;
		else found.curOrigin = found.curOrigin + delta * 0.65;

		local cursor = 0.0;
		for (local i = 0; i < len; i += 1)
		{
			local item = found.items[i];
			local sl = item.slot;
			local centerOffset = cursor + 0.5 * charAdvs[i];
			cursor += charAdvs[i];
			local pos = found.curOrigin + camRight * centerOffset;
			local isNewDigit = (i >= oldLen);
			if (sl.ent != null && sl.ent.IsValid())
			{
				self.ApplySlotVisual(sl, targetKeys[i], targetModels[i], pos, now, applyScale, colStr, isNewDigit, isNewDigit ? updNewAlpha : peakAlpha);
			}
			item.charOff = centerOffset;
			item.basePos = pos;
			item.lastPos = pos;
		}

		found.cumDmg = newTotal;
		found.hitCount += 1;
		found.lastHitTime = now;
		found.floatAt = now + holdDur;
		found.floatDur = floatDur;
		found.interpPad = interpPad;
		found.dieAt = now + holdDur + floatDur + interpPad;
		found.camRight = camRight;
		found.upDir = camUp;
		found.eyeDir = eyeDir;
		found.frontOffset = frontOffset;
		found.eyePull <- eyePull;
		found.unit = effUnit;
		found.totalAdv = totalAdv;
		found.targetScale = targetScale;
		found.peakAlpha = peakAlpha;
		found.critUntil = critUntil;
		found.isCritCol = useRed;
		if (isKill)
		{
			found.trackEnt = null;
			found.targetDead = true;
		}
		else if (targetEnt != null && targetEnt.IsValid())
		{
			found.trackEnt = targetEnt;
		}
		if (doPunchNow)
		{
			found.needPunch = true;
			found.punchSent = false;
			found.punchTick = now;
		}
		return { hitCount = found.hitCount, totalAdv = totalAdv, origin = found.curOrigin, frontOffset = frontOffset, unit = effUnit };
	}

	self.EnforcePopupBudget("dmg_tot", now);
	local slots = self.AcquireSlots(targetKeys, targetModels);
	if (slots.len() < len)
	{
		foreach (sl in slots) self.HideSlot(sl, now);
		return { hitCount = 0, totalAdv = 0.0, origin = totPos, frontOffset = frontOffset, unit = effUnit };
	}

	local items = [];
	local cursor = 0.0;
	for (local i = 0; i < len; i += 1)
	{
		local sl = slots[i];
		local centerOffset = cursor + 0.5 * charAdvs[i];
		cursor += charAdvs[i];
		local pos = totPos + camRight * centerOffset;
		self.ApplySlotVisual(sl, targetKeys[i], targetModels[i], pos, now, applyScale, colStr, true, spawnInitAlpha);
		items.append({
			slot = sl,
			charOff = centerOffset,
			basePos = pos,
			lastPos = pos,
			noInterpCleared = false,
			spawnTick = now,
			needFadeIn = true,
			fadeInSent = false,
		});
	}

	local awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
	local wasEmpty = (self._activePopups.len() == 0);
	self._activePopups.append({
		ownerIdx = ownerIdx,
		tag = "dmg_tot",
		motion = "cum",
		targetKey = targetKey,
		cumDmg = newTotal,
		hitCount = 1,
		startTime = now,
		lastHitTime = now,
		floatAt = now + holdDur,
		floatDur = floatDur,
		interpPad = interpPad,
		cumFloating = false,
		floatStart = 0.0,
		dieAt = now + holdDur + floatDur + interpPad,
		curOrigin = totPos,
		camRight = camRight,
		upDir = camUp,
		eyeDir = eyeDir,
		frontOffset = frontOffset,
		eyePull = eyePull,
		awayDir = awayVec,
		unit = effUnit,
		totalAdv = totalAdv,
		trackEnt = isKill ? null : targetEnt,
		targetDead = isKill,
		critUntil = critUntil,
		isCritCol = useRed,
		needPunch = doPunchNow,
		punchSent = false,
		punchTick = now,
		targetScale = targetScale,
		peakAlpha = peakAlpha,
		fadeStarted = false,
		retiring = false,
		items = items,
	});
	local tent = self.EnsureThinker();
	if (wasEmpty && tent != null && tent.IsValid())
	{
		AddThinkToEnt(tent, "DmgHudThink");
	}
	return { hitCount = 1, totalAdv = totalAdv, origin = totPos, frontOffset = frontOffset, unit = effUnit };
};

::AAA_DmgHud.SpawnFloatingNumber <- function(ownerIdx, tag, text, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseDistOrVec, alignMode, isPunch, targetKey = 0, awayDir = null, lane = 0, glyphTier = 0, initAlpha = 115, peakAlpha = 255)
{
	local self = ::AAA_DmgHud;
	local len = text.len();
	if (len <= 0) return;

	local sc = scaleIdx;
	if (sc < 1) sc = 1;
	if (sc > 4) sc = 4;
	local gTier = (glyphTier == true) ? 1 : ((glyphTier == false || glyphTier == null) ? 0 : glyphTier);
	local styleKey = self.GetStyle();
	local useMicro = (gTier >= 2 && ("MICRO_MODELS" in self) && (styleKey in self.MICRO_MODELS));
	local useMini = (!useMicro && gTier == 1 && (styleKey in self.MINI_MODELS));
	local quadSize = (useMicro ? 8.03 : 16.06) * sc;

	local modelMap = useMicro ? self.MICRO_MODELS[styleKey] : (useMini ? self.MINI_MODELS[styleKey] : self.MODELS[styleKey]);
	local advMap = useMicro ? self.MICRO_ADV[styleKey] : (useMini ? self.MINI_ADV[styleKey] : self.ADV[styleKey]);
	local keyPfx = useMicro ? (styleKey + ":u:") : (useMini ? (styleKey + ":m:") : (styleKey + ":"));

	local targetKeys = [];
	local targetModels = [];
	local charAdvs = [];
	local totalAdv = 0.0;
	for (local i = 0; i < len; i += 1)
	{
		local ch = text.slice(i, i + 1);
		if (!(ch in modelMap)) ch = "0";
		local adv = ((ch in advMap) ? advMap[ch] : (useMini ? 0.32 : 0.45)) * quadSize;
		targetKeys.append(keyPfx + ch);
		targetModels.append(modelMap[ch]);
		charAdvs.append(adv);
		totalAdv += adv;
	}

	local riseVec = (typeof(riseDistOrVec) == "float" || typeof(riseDistOrVec) == "integer") ? (camUp * riseDistOrVec) : riseDistOrVec;
	self.SpawnSpriteList(ownerIdx, tag, targetKeys, targetModels, charAdvs, totalAdv, anchorPos, camRight, camUp, sc, rgbArr, dur, riseVec, alignMode, isPunch, targetKey, awayDir, quadSize, lane, initAlpha, peakAlpha);
};

::AAA_DmgHud.SpawnHpRing <- function(ownerIdx, step, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseDist, peakAlpha = 255)
{
	local self = ::AAA_DmgHud;
	local sc = scaleIdx;
	if (sc < 1) sc = 1;
	if (sc > 4) sc = 4;
	local styleKey = self.GetStyle();
	local ringArr = self.RINGS[styleKey];
	local sIdx = step;
	if (sIdx < 0) sIdx = 0;
	if (sIdx >= ringArr.len()) sIdx = ringArr.len() - 1;
	local chKey = styleKey + ":r" + sIdx;
	local modelPath = ringArr[sIdx];
	local initA = (peakAlpha * 0.48 + 0.5).tointeger();
	if (initA < 75) initA = 75;
	else if (initA > 115) initA = 115;

	// Reuse active HP ring sprite in-place to eliminate Hide/Show EntFire & SetModel thrash on continuous ticks
	foreach (p in self._activePopups)
	{
		if (p.ownerIdx == ownerIdx && p.tag == "hp" && !p.retiring && p.items.len() == 1)
		{
			local sl = p.items[0].slot;
			if (sl.ent != null && sl.ent.IsValid())
			{
				local now = Time();
				local interpPad = self.GetPlayerInterpPad(ownerIdx, now);
				local targetScale = sc * 0.25098 + 0.025;
				local colStr = format("%d %d %d", rgbArr[0], rgbArr[1], rgbArr[2]);
				self.ApplySlotVisual(sl, chKey, modelPath, anchorPos, now, targetScale, colStr, false, peakAlpha);
				local sameTick = (now <= p.startTime + 0.0001);
				p.startTime = now;
				p.riseDur = dur;
				p.dieAt = now + dur + interpPad;
				p.anchorPos = anchorPos;
				p.upDir = camUp;
				p.riseVec = camUp * riseDist;
				p.targetScale = targetScale;
				p.peakAlpha = peakAlpha;
				p.smoothLaunch = (interpPad >= 0.05);
				p.fadeStarted = false;
				p.fadeInSent = true;
				if (!sameTick) p.noInterpCleared = true;
				p.items[0].basePos = anchorPos;
				p.items[0].lastPos = anchorPos;
				return;
			}
		}
	}

	self.RetirePopupTag(ownerIdx, "hp");
	self.SpawnSpriteList(ownerIdx, "hp", [chKey], [modelPath], [0.0], 0.0, anchorPos, camRight, camUp, sc, rgbArr, dur, camUp * riseDist, 0, false, 0, null, 16.06 * sc, 0, initA, peakAlpha);
};

::AAA_DmgHud.GetPlayerState <- function(player)
{
	local self = ::AAA_DmgHud;
	local key = player.GetEntityIndex();
	if (!(key in self._pStats))
	{
		local pname = player.GetPlayerName();
		local saved = null;
		if (pname in self._chapterEntryStats)
		{
			saved = self._chapterEntryStats[pname];
		}
		else if ("__host" in self._chapterEntryStats)
		{
			local host = null;
			try { host = GetListenServerHost(); } catch (e) {}
			if (host == player) saved = self._chapterEntryStats["__host"];
		}

		self._pStats[key] <- {
			player = player,
			name = pname,
			kills = (saved != null && ("kills" in saved)) ? saved.kills : 0,
			ciKills = (saved != null && ("ciKills" in saved)) ? saved.ciKills : 0,
			siKills = (saved != null && ("siKills" in saved)) ? saved.siKills : 0,
			hiKills = (saved != null && ("hiKills" in saved)) ? saved.hiKills : 0,
			hs = (saved != null && ("hs" in saved)) ? saved.hs : 0,
			totalDmg = (saved != null && ("totalDmg" in saved)) ? saved.totalDmg : 0,
			comboCi = 0,
			lastCiKillTime = -999.0,
			comboSi = 0,
			lastSiKillTime = -999.0,
			comboHi = 0,
			lastHiKillTime = -999.0,
			dmgSeq = 0,
			dmgArcSeq = 0,
			dmgArcTarget = 0,
			dmgArcTime = -99.0,
			lastHitTime = -999.0,
			lastVictimPos = null,
			hsVictims = {},
			anonInfDeaths = [],
			witchPreCredit = [],
			flushScheduled = false,
			flushSeq = 0,
			pendingTime = -1.0,
			pendingDmg = 0,
			pendingHs = false,
			pendingSpecial = false,
			pendingCiKills = 0,
			pendingSiKills = 0,
			pendingHiKills = 0,
			pendingTarget = null,
			pendingTargetKey = 0,
			pendingTargetDead = false,
			pendingTargetPos = null,
			pendingShowHp = false,
			pendingHpPct = -1.0,
		};
	}
	local st = self._pStats[key];
	st.player = player;
	if (!("hiKills" in st)) st.hiKills <- 0;
	if (!("comboCi" in st)) st.comboCi <- 0;
	if (!("lastCiKillTime" in st)) st.lastCiKillTime <- -999.0;
	if (!("comboSi" in st)) st.comboSi <- 0;
	if (!("flushSeq" in st)) st.flushSeq <- 0;
	if (!("pendingTime" in st)) st.pendingTime <- -1.0;
	if (!("lastSiKillTime" in st)) st.lastSiKillTime <- -999.0;
	if (!("comboHi" in st)) st.comboHi <- 0;
	if (!("lastHiKillTime" in st)) st.lastHiKillTime <- -999.0;
	if (!("pendingCiKills" in st)) st.pendingCiKills <- 0;
	if (!("pendingSiKills" in st)) st.pendingSiKills <- 0;
	if (!("pendingHiKills" in st)) st.pendingHiKills <- 0;
	if (!("anonInfDeaths" in st)) st.anonInfDeaths <- [];
	if (!("witchPreCredit" in st)) st.witchPreCredit <- [];
	return st;
};

::AAA_DmgHud.EnsurePointCmd <- function()
{
	local self = ::AAA_DmgHud;
	if (self._pointCmd != null && self._pointCmd.IsValid()) return self._pointCmd;
	local tname = "_aaa_dmg_clientcmd";
	local ent = Entities.FindByName(null, tname);
	if (ent == null || !ent.IsValid())
	{
		try
		{
			ent = SpawnEntityFromTable("point_clientcommand", { targetname = tname });
		}
		catch (e)
		{
			self._hudErr = "pc_spawn:" + e;
			return null;
		}
	}
	self._pointCmd = ent;
	return ent;
};

::AAA_DmgHud.SendClientCmd <- function(player, cmd, delay = 0.0)
{
	local self = ::AAA_DmgHud;
	local pc = self.EnsurePointCmd();
	if (pc == null || !pc.IsValid()) return false;
	local target = (player != null && player.IsValid()) ? player : null;
	if (target == null)
	{
		try { target = GetListenServerHost(); } catch (e) {}
	}
	if (target == null || !target.IsValid()) return false;
	DoEntFire("!self", "Command", cmd, delay, target, pc);
	self._cmdSentCount += 1;
	return true;
};

::AAA_DmgHud.GetAllHumanSurvivors <- function()
{
	local self = ::AAA_DmgHud;
	local out = [];
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (self.IsHumanSurvivor(p)) out.append(p);
	}
	if (out.len() == 0)
	{
		local host = null;
		try { host = GetListenServerHost(); } catch (e) {}
		if (host != null && host.IsValid()) out.append(host);
	}
	return out;
};

::AAA_DmgHud.SyncHudHidden <- function(forceCmd = false)
{
	local self = ::AAA_DmgHud;
	if (!forceCmd && self._hudBlanked) return;
	local humans = self.GetAllHumanSurvivors();
	if (humans.len() == 0) return;
	local cmd = "cl_ideal_spec_mode 5;";
	foreach (p in humans)
	{
		self.SendClientCmd(p, cmd, 0.0);
	}
	self._hudBlanked = true;
	self._cmdLastCi = -1;
};

::AAA_DmgHud.SyncHudConVars <- function(ciVal, siVal, hiVal, forceCmd = false)
{
	local self = ::AAA_DmgHud;
	local c = (ciVal < 0 ? 0 : (ciVal > 9999 ? 9999 : ciVal)).tointeger();
	local s = (siVal < 0 ? 0 : (siVal > 999 ? 999 : siVal)).tointeger();
	local h = (hiVal < 0 ? 0 : (hiVal > 999 ? 999 : hiVal)).tointeger();
	local needCi = forceCmd || !self._hudPrimed || self._hudBlanked || c != self._cmdLastCi;
	local needSiHi = forceCmd || !self._hudPrimed || s != self._cmdLastSi || h != self._cmdLastHi;
	if (!needCi && !needSiHi) return true;
	local humans = self.GetAllHumanSurvivors();
	if (humans.len() == 0) return false;
	local host = null;
	try { host = GetListenServerHost(); } catch (e) {}
	local ciPart = needCi ? format("%s %d.%04d;", "cl_ideal_spec_mode", 4 + (c / 10000), c % 10000) : "";
	local siHiPart = needSiHi ? format("%s 0.%03d%03d;", "dsp_player", h, s) : "";
	local hostDspBusy = false;
	if (needSiHi && self._hudPrimed)
	{
		local curDsp = 0.0;
		try { curDsp = Convars.GetFloat("dsp_player"); } catch (eDsp) {}
		if (curDsp >= 1.0) hostDspBusy = true;
	}
	local attempted = false;
	local sentAny = false;
	foreach (p in humans)
	{
		local isHost = (host != null && host.IsValid() && p == host);
		local cmd = ciPart;
		if (siHiPart != "" && (!isHost || !hostDspBusy)) cmd += siHiPart;
		if (cmd != "")
		{
			attempted = true;
			if (self.SendClientCmd(p, cmd, 0.0)) sentAny = true;
		}
	}
	if (attempted && !sentAny) return false;
	self._hudBlanked = false;
	self._cmdLastCi = c;
	self._cmdLastSi = s;
	self._cmdLastHi = h;
	if (!self._hudPrimed)
	{
		self._hudPrimed = true;
		self._hudPrimeTime = Time();
	}
	self.EnsureHudGuard();
	return true;
};

::AAA_DmgHud.RestorePacked2IfDrifted <- function(force = false)
{
	local self = ::AAA_DmgHud;
	if (!self.CFG.hud_enabled || self._autoYieldHud || self._hudBlanked || !self._hudPrimed) return;
	if (self._cmdLastSi < 0 || self._cmdLastHi < 0) return;
	local expected = (self._cmdLastHi * 1000 + self._cmdLastSi).tofloat() / 1000000.0;
	local cur = -1.0;
	try { cur = Convars.GetFloat("dsp_player"); } catch (e) {}
	// Respect genuine vanilla integer DSP presets (e.g. underwater/explosion >= 1); VMT holds last valid count.
	local hostBusy = (cur >= 1.0);
	local hostDrifted = (!hostBusy) && (cur < 0.0 || (cur - expected) > 0.0000004 || (expected - cur) > 0.0000004);
	if (!force && !hostDrifted) return;
	local host = null;
	try { host = GetListenServerHost(); } catch (e2) {}
	local packedCmd = format("%s 0.%03d%03d;", "dsp_player", self._cmdLastHi, self._cmdLastSi);
	if (force)
	{
		local humans = self.GetAllHumanSurvivors();
		local ciCmd = (self._cmdLastCi >= 0)
			? format("%s %d.%04d;", "cl_ideal_spec_mode", 4 + (self._cmdLastCi / 10000), self._cmdLastCi % 10000)
			: "";
		foreach (p in humans)
		{
			local isHost = (host != null && host.IsValid() && p == host);
			local cmd = ciCmd;
			if (!isHost || !hostBusy) cmd += packedCmd;
			if (cmd != "") self.SendClientCmd(p, cmd, 0.0);
		}
	}
	else if (hostDrifted && host != null && host.IsValid())
	{
		self.SendClientCmd(host, packedCmd, 0.0);
	}
};

::AAA_DmgHud.GuardHudConVarsTick <- function()
{
	local self = ::AAA_DmgHud;
	self._guardScheduled = false;
	local introNow = self.IsIntroCameraActive();
	if (introNow != self._hudSuppressed)
	{
		self.UpdateScriptedHud(true);
	}
	if (!introNow)
	{
		self.RestorePacked2IfDrifted(false);
		self.CheckExternalHudOverwrite();
	}
	if (!self._guardScheduled)
	{
		self._guardScheduled = true;
		local earlyRound = (Time() - self._roundStartTime) < 20.0;
		local nextDelay = (introNow || self._hudSuppressed || earlyRound) ? 0.10 : 0.25;
		self.ScheduleCode("::AAA_DmgHud.GuardHudConVarsTick()", nextDelay);
	}
};

::AAA_DmgHud.EnsureHudGuard <- function()
{
	local self = ::AAA_DmgHud;
	if (!self._guardScheduled)
	{
		self._guardScheduled = true;
		self.ScheduleCode("::AAA_DmgHud.GuardHudConVarsTick()", 0.10);
	}
};

::AAA_DmgHud.GetHudZoom <- function()
{
	local self = ::AAA_DmgHud;
	local s = self.CFG.hud_scale;
	if (s == "720p" || s == "l") return 1.24;
	if (s == "2k" || s == "s") return 0.82;
	if (s == "4k" || s == "xs") return 0.68;
	return 1.00;
};

::AAA_DmgHud.GetHudSlotIds <- function()
{
	local self = ::AAA_DmgHud;
	// L4D2 server.dll enum order:
	//   0=HUD_LEFT_TOP (left 100% vanilla free for external single-box VScript HUDs)
	//   1..10, 12..14=Kill Counter HUD (13 slots)
	//   11=HUD_SCORE_1 (Crosshair 3-Tier Hitmarker X — unused across all 3 LinGe HUD layout modes!)
	return [
		self.ResolveHudConst("HUD_LEFT_BOT", 1),
		self.ResolveHudConst("HUD_MID_TOP", 2),
		self.ResolveHudConst("HUD_MID_BOT", 3),
		self.ResolveHudConst("HUD_RIGHT_TOP", 4),
		self.ResolveHudConst("HUD_RIGHT_BOT", 5),
		self.ResolveHudConst("HUD_TICKER", 6),
		self.ResolveHudConst("HUD_FAR_LEFT", 7),
		self.ResolveHudConst("HUD_FAR_RIGHT", 8),
		self.ResolveHudConst("HUD_MID_BOX", 9),
		self.ResolveHudConst("HUD_SCORE_TITLE", 10),
		self.ResolveHudConst("HUD_SCORE_2", 12),
		self.ResolveHudConst("HUD_SCORE_3", 13),
		self.ResolveHudConst("HUD_SCORE_4", 14),
	];
};

::AAA_DmgHud.PlaceHudGroup <- function(layout, skullArrIdx, endArrIdx, dLen, gLeft)
{
	local self = ::AAA_DmgHud;
	local boxSz = layout.boxSz;
	local boxY = layout.boxY;
	local boxW = layout.boxW;
	local boxH = layout.boxH;
	local slots = layout.slots;
	local skullCx = gLeft + layout.skVisW * 0.5;
	self.CallNativeHudPlace(slots[skullArrIdx], (skullCx - boxSz * 0.5 + 0.001) / 640.0, boxY, boxW, boxH);

	local firstCx = gLeft + layout.skVisW + layout.skGap + layout.digVisW * 0.5;
	local startArr = (endArrIdx + 1) - dLen;
	for (local idx = 0; idx < dLen; idx += 1)
	{
		local dCx = firstCx + idx * layout.digStep;
		self.CallNativeHudPlace(slots[startArr + idx], (dCx - boxSz * 0.5 + 0.001) / 640.0, boxY, boxW, boxH);
	}
};

::AAA_DmgHud.ApplyHudPositions <- function(ciStr, siStr, hiStr)
{
	local self = ::AAA_DmgHud;
	local zoom = self.GetHudZoom();
	local boxSz = 25.00 * zoom;
	local skVisW = 9.18 * zoom;
	local skGap = 4.40 * zoom;
	local digVisW = 5.30 * zoom;
	local digGap = 1.55 * zoom;
	local digStep = digVisW + digGap;
	local midGap = 16.00 * zoom;

	local ciLen = ciStr.len();
	local siLen = siStr.len();
	local hiLen = hiStr.len();
	local baseGroupW = skVisW + skGap - digGap;
	local ciGroupW = baseGroupW + ciLen * digStep;
	local siGroupW = baseGroupW + siLen * digStep;
	local hiGroupW = baseGroupW + hiLen * digStep;
	local totalW = ciGroupW + midGap + siGroupW + midGap + hiGroupW;

	local pos = self.CFG.hud_pos;
	local centerY = 424.0;
	local baseLeft = 320.0 - totalW * 0.5;
	if (pos == "low") centerY = 446.0;
	else if (pos == "top") centerY = 24.0;
	else if (pos == "tr") { centerY = 26.0; baseLeft = 622.0 - totalW; }
	else if (pos == "tl") { centerY = 26.0; baseLeft = 18.0; }

	baseLeft += self.CFG.hud_off_x.tofloat() / 3.0;
	centerY += self.CFG.hud_off_y.tofloat() / 2.25;
	if (baseLeft < 4.0) baseLeft = 4.0;
	if (baseLeft > 636.0 - totalW) baseLeft = 636.0 - totalW;
	if (centerY < 10.0) centerY = 10.0;
	if (centerY > 470.0) centerY = 470.0;

	local layout = {
		slots = self.GetHudSlotIds(),
		boxSz = boxSz,
		boxY = (centerY - boxSz * 0.656250 + 0.001) / 480.0,
		boxW = (boxSz + 0.001) / 640.0,
		boxH = (boxSz + 0.001) / 480.0,
		skVisW = skVisW,
		skGap = skGap,
		digVisW = digVisW,
		digStep = digStep
	};

	// Green Common (slots[0..4]), Yellow SI (slots[5..8]), Pink Tank/Witch Boss (slots[9..12])
	self.PlaceHudGroup(layout, 0, 4, ciLen, baseLeft);
	local siLeft = baseLeft + ciGroupW + midGap;
	self.PlaceHudGroup(layout, 5, 8, siLen, siLeft);
	local hiLeft = siLeft + siGroupW + midGap;
	self.PlaceHudGroup(layout, 9, 12, hiLen, hiLeft);
};

::AAA_DmgHud.ResolveHudConst <- function(name, fallbackVal)
{
	local rt = getroottable();
	if (name in rt) return rt[name];
	if ("DirectorScript" in rt && typeof rt.DirectorScript == "table" && name in rt.DirectorScript)
		return rt.DirectorScript[name];
	return fallbackVal;
};

::AAA_DmgHud.ReadChallengeFlag <- function(gr)
{
	if (gr == null || !gr.IsValid()) return -1;
	local v = -1;
	try { v = NetProps.GetPropInt(gr, "terror_gamerules_data.m_bChallengeModeActive"); } catch (e) {}
	if (v < 0)
	{
		try { v = NetProps.GetPropInt(gr, "m_bChallengeModeActive"); } catch (e2) {}
	}
	return v;
};

::AAA_DmgHud.WriteChallengeFlag <- function(gr, val)
{
	if (gr == null || !gr.IsValid()) return false;
	local self = ::AAA_DmgHud;
	try
	{
		NetProps.SetPropInt(gr, "terror_gamerules_data.m_bChallengeModeActive", val);
		if (self.ReadChallengeFlag(gr) == val) return true;
	}
	catch (e) { self._hudErr = "" + e; }
	try
	{
		NetProps.SetPropInt(gr, "m_bChallengeModeActive", val);
		return self.ReadChallengeFlag(gr) == val;
	}
	catch (e2) { self._hudErr = "" + e2; }
	return false;
};

::AAA_DmgHud.ReadIntroFlag <- function(gr)
{
	if (gr == null || !gr.IsValid()) return 0;
	local v = -1;
	try { v = NetProps.GetPropInt(gr, "terror_gamerules_data.m_bInIntro"); } catch (e) {}
	if (v < 0)
	{
		try { v = NetProps.GetPropInt(gr, "m_bInIntro"); } catch (e2) {}
	}
	return (v > 0) ? 1 : 0;
};

::AAA_DmgHud.IsIntroCameraActive <- function(gr = null)
{
	local self = ::AAA_DmgHud;
	if (self._inFinaleEscape) return false;
	local rules = gr;
	if (rules == null || !rules.IsValid())
	{
		rules = Entities.FindByClassname(null, "terror_gamerules");
	}
	if (self.ReadIntroFlag(rules) == 1) return true;
	local host = null;
	try { host = GetListenServerHost(); } catch (e) {}
	if (host != null && host.IsValid())
	{
		local ve = null;
		try { ve = NetProps.GetPropEntity(host, "m_hViewEntity"); } catch (e1) {}
		if (ve == null)
		{
			try { ve = NetProps.GetPropEntity(host, "localdata.m_hViewEntity"); } catch (e2) {}
		}
		if (ve != null && ve.IsValid() && ve != host)
		{
			local cn = "";
			try { cn = ve.GetClassname().tolower(); } catch (e3) {}
			if (cn.find("point_viewcontrol") != null) return true;
		}
		local hh = 0;
		try { hh = NetProps.GetPropInt(host, "m_Local.m_iHideHUD"); } catch (e4) {}
		if (hh == 0)
		{
			try { hh = NetProps.GetPropInt(host, "m_iHideHUD"); } catch (e5) {}
		}
		if ((hh & 4) != 0) return true;
	}
	return false;
};

::AAA_DmgHud.GetHudPrimaryState <- function()
{
	local self = ::AAA_DmgHud;
	// Ensure host state is initialized (loads campaign-saved kills in solo/co-op)
	local host = null;
	try { host = GetListenServerHost(); } catch (e) {}
	if (self.IsHumanSurvivor(host)) self.GetPlayerState(host);
	// Aggregate across all human survivors so solo == personal kills and local co-op displays
	// an aligned, identical squad total across every player's shared HudScriptedMode layout.
	local totCi = 0;
	local totSi = 0;
	local totHi = 0;
	local totK = 0;
	local any = false;
	foreach (_, st in self._pStats)
	{
		any = true;
		totCi += st.ciKills;
		totSi += st.siKills;
		totHi += ("hiKills" in st) ? st.hiKills : 0;
		totK += st.kills;
	}
	if (!any) return null;
	return {
		player = host,
		ciKills = totCi,
		siKills = totSi,
		hiKills = totHi,
		kills = totK,
	};
};

::AAA_DmgHud.ReadHudPropInt <- function(gr, propName, idx)
{
	if (gr == null || !gr.IsValid()) return -1;
	local v = -1;
	try { v = NetProps.GetPropIntArray(gr, "terror_gamerules_data." + propName, idx); } catch (e1) {}
	if (v < 0)
	{
		try { v = NetProps.GetPropIntArray(gr, propName, idx); } catch (e2) {}
	}
	return v;
};

::AAA_DmgHud.FormatCounterText <- function(st)
{
	local ci = (st != null) ? st.ciKills : 0;
	local si = (st != null) ? st.siKills : 0;
	local hi = (st != null && ("hiKills" in st)) ? st.hiKills : 0;
	return format("普感%d 特感%d 高危%d", ci, si, hi);
};

::AAA_DmgHud.ReportHudConflict <- function(slotId, extName = "")
{
	local self = ::AAA_DmgHud;
	self._hudConflictSlot = slotId;
	self._hudConflictName = extName;
	if (self._hudConflictNotified) return;
	self._hudConflictNotified = true;
	local isCn = (self.CFG.menu_lang == "cn");
	local msg = isCn
		? format("[伤害HUD] 检测到其他脚本 HUD 占用了冲突槽位 (slot %d); 如需与排行榜/计分板 HUD 共存，输入 !dh 关闭「底部三色计数栏」即可同时保留对方 HUD + 3D飘字 + 准星命中 X!", slotId)
		: format("[DmgHUD] Another VScript HUD uses slot %d. To coexist (keep their HUD + 3D Damage + Hitmarker X), type !dh and disable Bottom Kill HUD!", slotId);
	local humans = self.GetAllHumanSurvivors();
	foreach (p in humans)
	{
		ClientPrint(p, 5, msg);
	}
	printl("[AAA_DmgHud] HUDSetLayout conflict detected on slot " + slotId + " (" + extName + ")");
};

::AAA_DmgHud.ReportHudAutoYield <- function(slotId, extName = "")
{
	local self = ::AAA_DmgHud;
	self._hudConflictSlot = slotId;
	self._hudConflictName = extName;
	if (self._autoYieldNotified) return;
	local humans = self.GetAllHumanSurvivors();
	if (humans.len() == 0)
	{
		printl("[AAA_DmgHud] Auto-yielded Bottom Kill HUD for external HUD on slot " + slotId + " (" + extName + ") [deferred chat notice]");
		return;
	}
	self._autoYieldNotified = true;
	local isCn = (self.CFG.menu_lang == "cn");
	local cW = format("%c", 1);
	local cO = format("%c", 4);
	local msg = isCn
		? (cO + "[伤害HUD] " + cW + "检测到其他脚本 HUD，底部计数栏已自动让位以共存 (3D飘字/血环/准星X正常)；输入 " + cO + "!dh 7" + cW + " 可强制切回并永久保存。")
		: (cO + "[DmgHUD] " + cW + "External VScript HUD detected; Bottom Kill HUD auto-yielded (3D Damage / Hitmarker X stay active). Type " + cO + "!dh 7" + cW + " to switch back & save.");
	foreach (p in humans)
	{
		ClientPrint(p, 3, msg);
	}
	printl("[AAA_DmgHud] Auto-yielded Bottom Kill HUD for external HUD on slot " + slotId + " (" + extName + ")");
};

::AAA_DmgHud.CallNativeHudPlace <- function(slot, x, y, w, h)
{
	local self = ::AAA_DmgHud;
	self.EnsureHudProxyHook();
	local rt = getroottable();
	local fn = self._origHudPlace;
	if (fn == null && ("HUDPlace" in rt) && rt.HUDPlace != self.WrappedHudPlace)
	{
		fn = rt.HUDPlace;
	}
	if (fn == null) return false;
	self._inInternalHudPlace = true;
	local ok = false;
	try
	{
		fn.call(rt, slot, x, y, w, h);
		ok = true;
	}
	catch (e) {}
	self._inInternalHudPlace = false;
	return ok;
};

::AAA_DmgHud.WrappedHudPlace <- function(slot, x, y, w, h)
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	local orig = self._origHudPlace;
	if (orig == null) return;
	if (self._inInternalHudPlace) return orig.call(rt, slot, x, y, w, h);
	// Generic recorder: remember ANY external mod's slot coordinates so yielding restores them 100%
	self._extHudPlace[slot] <- [x, y, w, h];
	self._lastExtHudTime = Time();
	if (slot in self._ownActiveSlots) return;
	self._inInternalHudPlace = true;
	local res = null;
	try { res = orig.call(rt, slot, x, y, w, h); } catch (e0) {}
	self._inInternalHudPlace = false;
	return res;
};

::AAA_DmgHud.ClearOwnSlotTextNetProps <- function(gr, activeSlots)
{
	if (gr == null || !gr.IsValid()) return;
	foreach (s, _ in activeSlots)
	{
		if (s <= 0) continue;
		try { NetProps.SetPropStringArray(gr, "terror_gamerules_data.m_szScriptedHUDStringSet", "", s); } catch (e1) {}
	}
};

::AAA_DmgHud.StripNobgOnKillSlots <- function(fieldsTbl)
{
	local self = ::AAA_DmgHud;
	if (fieldsTbl == null || typeof(fieldsTbl) != "table") return;
	// Valve CHudScriptedMode::OffsetElemPos skips moving/resizing ElemXXIm whenever HUD_FLAG_NOBG
	// (0x40) is set, causing permanent ElemXXData vs ElemXXIm coordinate/width desync.
	// On our 13 slots (1..10, 12..14), ElemXXIm is GPU-blanked to a transparent frame when Kill HUD
	// is OFF (cl_ideal_spec_mode >= 5.0), so clearing 0x40 keeps ElemXXData & ElemXXIm in 100%
	// permanent lockstep while preserving untouched vanilla Slot 0 (Elem00) NOBG behavior.
	local flagNobg = self.ResolveHudConst("HUD_FLAG_NOBG", 0x40);
	local killSlotSet = {};
	foreach (ks in self.GetHudSlotIds()) killSlotSet[ks] <- true;
	foreach (_, f in fieldsTbl)
	{
		if (f == null || typeof(f) != "table" || !("slot" in f)) continue;
		if (!(f.slot in killSlotSet)) continue;
		if (("flags" in f) && (f.flags & flagNobg) != 0)
		{
			f.flags = f.flags & (~flagNobg);
		}
	}
};

::AAA_DmgHud.ReapplyExternalHudPlacements <- function()
{
	local self = ::AAA_DmgHud;
	foreach (s, coords in self._extHudPlace)
	{
		if (s in self._ownActiveSlots) continue;
		if (!(s in self._extHudFields)) continue;
		if (coords == null || coords.len() < 4) continue;
		self.CallNativeHudPlace(s, coords[0], coords[1], coords[2], coords[3]);
	}
};

::AAA_DmgHud.ReapplyOwnHudPlacement <- function()
{
	local self = ::AAA_DmgHud;
	if (self._hudSuppressed) return;
	local rt = getroottable();
	if (!("HUDPlace" in rt)) return;
	local slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
	if (self.CFG.hud_enabled && !self._autoYieldHud && self._lastPlaceCi != "")
	{
		try { self.ApplyHudPositions(self._lastPlaceCi, self._lastPlaceSi, self._lastPlaceHi); } catch (e1) {}
	}
	if (self._lastPlaceHm)
	{
		self.CallNativeHudPlace(slotHm, 277.001 / 640.0, 197.001 / 480.0, 86.001 / 640.0, 86.001 / 480.0);
	}
};

::AAA_DmgHud.BuildMergedHudFields <- function(ownFields, ownActiveSlots)
{
	local self = ::AAA_DmgHud;
	local merged = {};
	local claimedSlots = {};
	foreach (k, f in ownFields)
	{
		local s = ("slot" in f) ? f.slot : -1;
		if ((s in ownActiveSlots) || !(s in self._extHudFields))
		{
			merged[k] <- f;
			if (s >= 0) claimedSlots[s] <- true;
		}
	}
	foreach (s, rec in self._extHudFields)
	{
		if (s in ownActiveSlots) continue;
		if (s in claimedSlots) continue;
		local ek = rec.key;
		if (ek in merged) ek = "ext_s" + s;
		merged[ek] <- rec.field;
		claimedSlots[s] <- true;
	}
	self.StripNobgOnKillSlots(merged);
	return merged;
};

::AAA_DmgHud.CallNativeHudSetLayout <- function(fieldsTbl)
{
	local self = ::AAA_DmgHud;
	self.EnsureHudProxyHook();
	local rt = getroottable();
	local fn = self._origHudSetLayout;
	if (fn == null && ("HUDSetLayout" in rt) && rt.HUDSetLayout != self.WrappedHudSetLayout)
	{
		fn = rt.HUDSetLayout;
	}
	if (fn == null) return false;
	self._inInternalHudApply = true;
	local ok = false;
	try
	{
		fn.call(rt, { Fields = fieldsTbl });
		ok = true;
	}
	catch (e)
	{
		self._hudErr = "" + e;
	}
	self._inInternalHudApply = false;
	return ok;
};

::AAA_DmgHud.WrappedHudSetLayout <- function(tbl)
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	local orig = self._origHudSetLayout;
	if (orig == null) return;
	if (self._inInternalHudApply) return orig.call(rt, tbl);
	if (tbl == null || typeof(tbl) != "table" || !("Fields" in tbl) || typeof(tbl.Fields) != "table")
	{
		return orig.call(rt, tbl);
	}
	local extFields = tbl.Fields;
	self.StripNobgOnKillSlots(extFields);
	local newExt = {};
	local killSlotSet = {};
	foreach (ks in self.GetHudSlotIds()) killSlotSet[ks] <- true;
	local slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
	local flagNotVis = self.ResolveHudConst("HUD_FLAG_NOTVISIBLE", 0x4000);
	local killConflictCount = 0;
	local firstKillSlot = -1;
	local firstKillName = "";
	local hmConflict = false;
	local hmConflictName = "";
	foreach (k, f in extFields)
	{
		if (f == null || typeof(f) != "table" || !("slot" in f)) continue;
		local s = f.slot;
		local fFlags = ("flags" in f) ? f.flags : 0;
		local isHidden = ((fFlags & flagNotVis) != 0);
		local hasContent = ("datafunc" in f) || ("special" in f) || (("dataval" in f) && f.dataval != null && ("" + f.dataval) != "");
		if (!isHidden)
		{
			// Always preserve live external field refs so yielding restores them cleanly mid-game
			newExt[s] <- { key = ("" + k), field = f };
			if (s in killSlotSet)
			{
				killConflictCount += 1;
				if (firstKillSlot < 0)
				{
					firstKillSlot = s;
					firstKillName = ("name" in f && f.name != null) ? ("" + f.name) : ("" + k);
				}
			}
			else if (s == slotHm && hasContent)
			{
				hmConflict = true;
				hmConflictName = ("name" in f && f.name != null) ? ("" + f.name) : ("" + k);
			}
		}
	}
	local prevKillConflict = self._extHasKillConflict;
	self._extHudFields = newExt;
	self._extHasKillConflict = (killConflictCount > 0);
	self._lastExtHudTime = Time();

	// Smart Auto-Yield: if any external VScript HUD actively uses Kill HUD slots (1..10, 12..14),
	// automatically yield our Bottom Kill HUD (without modifying saved prefs!) so BOTH their HUD
	// and our 3D Damage + Hitmarker X (slot 11) + SFX work out-of-the-box with zero troubleshooting.
	// If the external HUD later clears/disables itself (killConflictCount == 0), auto-restore ours!
	local yieldChanged = false;
	if (killConflictCount > 0)
	{
		if (self.CFG.hud_enabled && !self._userForcedHud)
		{
			if (!self._autoYieldHud)
			{
				self._autoYieldHud = true;
				yieldChanged = true;
			}
			self.SyncHudHidden(true);
			self.ReportHudAutoYield(firstKillSlot, firstKillName);
		}
		else if (self.CFG.hud_enabled && self._userForcedHud && !self._autoYieldNotified && !self.CFG.hud_force)
		{
			self.ReportHudConflict(firstKillSlot, firstKillName);
		}
	}
	else if (self._autoYieldHud)
	{
		self._autoYieldHud = false;
		yieldChanged = true;
	}
	else if (prevKillConflict && self._userForcedHud)
	{
		yieldChanged = true;
	}

	if (hmConflict && (slotHm in self._ownActiveSlots))
	{
		self.ReportHudConflict(slotHm, hmConflictName);
	}

	if (self._ownHudFields.len() == 0)
	{
		self._inInternalHudApply = true;
		local res = null;
		try { res = orig.call(rt, tbl); } catch (e0) {}
		self._inInternalHudApply = false;
		return res;
	}
	if (yieldChanged)
	{
		self.UpdateScriptedHud(true);
		return;
	}
	local merged = self.BuildMergedHudFields(self._ownHudFields, self._ownActiveSlots);
	if (self.CallNativeHudSetLayout(merged))
	{
		self.ClearOwnSlotTextNetProps(Entities.FindByClassname(null, "terror_gamerules"), self._ownActiveSlots);
		self.ReapplyExternalHudPlacements();
		self.ReapplyOwnHudPlacement();
	}
};

::AAA_DmgHud.EnsureHudProxyHook <- function()
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	if (!("HUDSetLayout" in rt)) return false;
	if (rt.HUDSetLayout != self.WrappedHudSetLayout)
	{
		if (self._origHudSetLayout == null) self._origHudSetLayout = rt.HUDSetLayout;
		rt.HUDSetLayout <- self.WrappedHudSetLayout;
	}
	if ("HUDPlace" in rt && rt.HUDPlace != self.WrappedHudPlace)
	{
		if (self._origHudPlace == null) self._origHudPlace = rt.HUDPlace;
		rt.HUDPlace <- self.WrappedHudPlace;
	}
	if ("DirectorScript" in rt && typeof(rt.DirectorScript) == "table")
	{
		if (("HUDSetLayout" in rt.DirectorScript) && rt.DirectorScript.HUDSetLayout != self.WrappedHudSetLayout)
		{
			rt.DirectorScript.HUDSetLayout <- self.WrappedHudSetLayout;
		}
		if (("HUDPlace" in rt.DirectorScript) && rt.DirectorScript.HUDPlace != self.WrappedHudPlace)
		{
			rt.DirectorScript.HUDPlace <- self.WrappedHudPlace;
		}
	}
	return true;
};

::AAA_DmgHud.CheckExternalHudOverwrite <- function()
{
	local self = ::AAA_DmgHud;
	if (self._hudConflictNotified || self._hudSuppressed || !self._hudPrimed) return;
	if (self._hudLastKey == "" || self._hudLastKey == "intro" || self._hudLastKey == "off") return;
	if ((Time() - self._roundStartTime) < 3.5) return;
	local gr = Entities.FindByClassname(null, "terror_gamerules");
	if (gr == null || !gr.IsValid()) return;
	local flagNotVis = self.ResolveHudConst("HUD_FLAG_NOTVISIBLE", 0x4000);
	local flagTeamSurv = self.ResolveHudConst("HUD_FLAG_TEAM_SURVIVORS", 0x400);
	local rt = getroottable();
	local hmVis = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker) && rt.AAA_Hitmarker.CFG.enabled && rt.AAA_Hitmarker.CFG.enable_visual;
	local slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
	if (hmVis)
	{
		local fHm = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slotHm);
		if (fHm >= 0 && ((fHm & flagTeamSurv) == 0 || (fHm & flagNotVis) != 0))
		{
			self.ReportHudConflict(slotHm, "HudScriptedMode");
			return;
		}
	}
	if (self.CFG.hud_enabled && !self._autoYieldHud)
	{
		local slot1 = self.ResolveHudConst("HUD_LEFT_BOT", 1);
		local f1 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slot1);
		if (f1 >= 0 && ((f1 & flagTeamSurv) == 0 || (f1 & flagNotVis) != 0))
		{
			self.ReportHudConflict(slot1, "HudScriptedMode");
		}
	}
};

::AAA_DmgHud.UpdateScriptedHud <- function(forceApply = false)
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	if (!("HUDSetLayout" in rt) || !("HUDPlace" in rt))
	{
		self._hudErr = "missing_HUDSetLayout_or_HUDPlace";
		return;
	}
	self.EnsureHudProxyHook();

	// Server registers HUD_* constants in ::DirectorScript rather than root table ::
	local slots = self.GetHudSlotIds();
	local slot0 = self.ResolveHudConst("HUD_LEFT_TOP", 0);
	local slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
	local flagNotVis = self.ResolveHudConst("HUD_FLAG_NOTVISIBLE", 0x4000);
	local flagTeamSurv = self.ResolveHudConst("HUD_FLAG_TEAM_SURVIVORS", 0x400);
	local flagNobg = self.ResolveHudConst("HUD_FLAG_NOBG", 0x40);

	local gr = Entities.FindByClassname(null, "terror_gamerules");
	local introHide = self.IsIntroCameraActive(gr);
	local wasSuppressed = self._hudSuppressed;
	local effectiveHudOn = self.CFG.hud_enabled && !self._autoYieldHud;
	if (introHide)
	{
		self._hudSuppressed = true;
		if (forceApply || self._hudLastKey != "intro")
		{
			self.SyncHudHidden();
			local hideIntro = {};
			hideIntro["e11"] <- { slot = slotHm, dataval = "", flags = flagNotVis, name = "aaa_hm_e11" };
			for (local k = 0; k < 13; k += 1)
			{
				hideIntro[format("k%02d", k + 1)] <- { slot = slots[k], dataval = "", flags = flagNotVis, name = format("aaa_dmg_k%02d", k + 1) };
			}
			self._ownHudFields = hideIntro;
			self._ownActiveSlots = {};
			self._lastPlaceHm = false;
			local mergedIntro = self.BuildMergedHudFields(hideIntro, self._ownActiveSlots);
			self.CallNativeHudSetLayout(mergedIntro);
			self.ReapplyExternalHudPlacements();
			if (self._forcedChallenge && self._extHudFields.len() == 0 && gr != null && gr.IsValid())
			{
				self.WriteChallengeFlag(gr, 0);
				self._forcedChallenge = false;
			}
			self._hudLastText = "";
			self._hudLastKey = "intro";
		}
		return;
	}
	self._hudSuppressed = false;
	if (wasSuppressed) forceApply = true;
	local hmVis = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker) && rt.AAA_Hitmarker.CFG.enabled && rt.AAA_Hitmarker.CFG.enable_visual;
	if (!effectiveHudOn)
	{
		local offKey = (self._autoYieldHud ? "yield_" : "off_") + (hmVis ? "hm" : "0");
		if (forceApply || self._hudLastKey != offKey)
		{
			self.SyncHudHidden(forceApply);
			local hideFields = {};
			local activeOff = {};
			hideFields["e11"] <- { slot = slotHm, dataval = hmVis ? " " : "", flags = hmVis ? flagTeamSurv : flagNotVis, name = "aaa_hm_e11" };
			if (hmVis) activeOff[slotHm] <- true;
			for (local k = 0; k < 13; k += 1)
			{
				hideFields[format("k%02d", k + 1)] <- { slot = slots[k], dataval = "", flags = flagNotVis, name = format("aaa_dmg_k%02d", k + 1) };
			}
			self._ownHudFields = hideFields;
			self._ownActiveSlots = activeOff;
			self._lastPlaceCi = "";
			self._lastPlaceHm = hmVis;
			local mergedOff = self.BuildMergedHudFields(hideFields, activeOff);
			if (self.CallNativeHudSetLayout(mergedOff))
			{
				self.ClearOwnSlotTextNetProps(gr, activeOff);
				self.ReapplyExternalHudPlacements();
				if (hmVis)
				{
					self.CallNativeHudPlace(slotHm, 277.001 / 640.0, 197.001 / 480.0, 86.001 / 640.0, 86.001 / 480.0);
				}
			}
			if (hmVis || self._extHudFields.len() > 0)
			{
				if (gr != null && gr.IsValid() && self.ReadChallengeFlag(gr) == 0)
				{
					if (self.WriteChallengeFlag(gr, 1)) self._forcedChallenge = true;
				}
			}
			else if (self._forcedChallenge && self._extHudFields.len() == 0 && gr != null && gr.IsValid())
			{
				self.WriteChallengeFlag(gr, 0);
				self._forcedChallenge = false;
			}
			self._hudLastText = "";
			self._hudLastKey = offKey;
		}
		return;
	}

	local st = self.GetHudPrimaryState();
	local rawCi = (st != null) ? st.ciKills : 0;
	local rawSi = (st != null) ? st.siKills : 0;
	local rawHi = (st != null && ("hiKills" in st)) ? st.hiKills : 0;
	local ciVal = rawCi < 0 ? 0 : (rawCi > 9999 ? 9999 : rawCi);
	local siVal = rawSi < 0 ? 0 : (rawSi > 999 ? 999 : rawSi);
	local hiVal = rawHi < 0 ? 0 : (rawHi > 999 ? 999 : rawHi);
	local synced = self.SyncHudConVars(ciVal, siVal, hiVal, (forceApply && !self._hudPrimed) || self._hudBlanked || wasSuppressed);
	if (!synced) return;
	if ((self._hudLastKey == "" || self._hudLastKey == "intro") && (Time() - self._hudPrimeTime) < 0.08)
	{
		self.ScheduleCode("::AAA_DmgHud.UpdateScriptedHud(true);", 0.09);
		return;
	}

	if (gr != null && gr.IsValid())
	{
		local curChal = self.ReadChallengeFlag(gr);
		if (curChal == 0)
		{
			if (self.WriteChallengeFlag(gr, 1)) self._forcedChallenge = true;
		}
	}

	local ciStr = format("%d", ciVal);
	local siStr = format("%d", siVal);
	local hiStr = format("%d", hiVal);
	local ciLen = ciStr.len();
	local siLen = siStr.len();
	local hiLen = hiStr.len();
	local suppressExtAll = self._userForcedHud && self._extHasKillConflict;
	local lenKey = format("%s|%s|%d|%d|%d|%d|%d|1|%d|%d", self.CFG.hud_pos, self.CFG.hud_scale, self.CFG.hud_off_x, self.CFG.hud_off_y, ciLen, siLen, hiLen, hmVis ? 1 : 0, suppressExtAll ? 1 : 0);
	self._hudLastText = format("%d|%d|%d", ciVal, siVal, hiVal);
	if (!forceApply && lenKey == self._hudLastKey) return;

	local fields = {};
	local activeSlots = {};
	fields["e11"] <- { slot = slotHm, dataval = hmVis ? " " : "", flags = hmVis ? flagTeamSurv : flagNotVis, name = "aaa_hm_e11" };
	if (hmVis) activeSlots[slotHm] <- true;
	if (suppressExtAll)
	{
		// Clean mutual swap: hide Slot 0 title/header only when swapping over a conflicting multi-slot HUD
		// (non-conflicting Slot 0 speedometers/timers have _extHasKillConflict == false and stay untouched).
		fields["e00"] <- { slot = slot0, dataval = "", flags = flagNotVis, name = "aaa_dmg_e00_hide" };
		activeSlots[slot0] <- true;
	}
	local ciStartArr = 5 - ciLen;
	local siStartArr = 9 - siLen;
	local hiStartArr = 13 - hiLen;
	for (local k = 0; k < 13; k += 1)
	{
		local isVis = (k == 0) || (k >= ciStartArr && k <= 4)
			|| (k == 5) || (k >= siStartArr && k <= 8)
			|| (k == 9) || (k >= hiStartArr && k <= 12);
		activeSlots[slots[k]] <- true;
		fields[format("k%02d", k + 1)] <- {
			slot = slots[k],
			dataval = isVis ? " " : "",
			flags = isVis ? flagTeamSurv : flagNotVis,
			name = format("aaa_dmg_k%02d", k + 1),
		};
	}
	self._ownHudFields = fields;
	self._ownActiveSlots = activeSlots;
	self._lastPlaceCi = ciStr;
	self._lastPlaceSi = siStr;
	self._lastPlaceHi = hiStr;
	self._lastPlaceHm = hmVis;
	local merged = self.BuildMergedHudFields(fields, activeSlots);
	if (self.CallNativeHudSetLayout(merged))
	{
		self.ClearOwnSlotTextNetProps(gr, activeSlots);
		self.ReapplyExternalHudPlacements();
		self.ReapplyOwnHudPlacement();
		self._hudLastKey = lenKey;
		self._hudErr = "";
	}
};

::AAA_DmgHud.SyncHitmarkerToCfg <- function()
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	if (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
	{
		self.CFG.hm_enabled = rt.AAA_Hitmarker.CFG.enabled ? true : false;
		local hv = ("sound_volume" in rt.AAA_Hitmarker.CFG) ? self.NormalizeAudioVol(rt.AAA_Hitmarker.CFG.sound_volume, 50) : self.NormalizeAudioVol(self.CFG.hm_vol, 50);
		if (!rt.AAA_Hitmarker.CFG.enable_sound) hv = 0;
		self.CFG.hm_vol = hv;
		self.CFG.hm_sound = (hv > 0);
	}
};

::AAA_DmgHud.ApplyHitmarkerPrefs <- function()
{
	local self = ::AAA_DmgHud;
	local hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
	self.CFG.hm_vol = hv;
	self.CFG.hm_sound = (hv > 0);
	local uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
	self.CFG.ui_vol = uv;
	self.CFG.ui_sfx = (uv > 0);
	local rt = getroottable();
	if (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
	{
		local hm = rt.AAA_Hitmarker;
		hm.CFG.enabled = self.CFG.hm_enabled ? true : false;
		hm.CFG.sound_volume <- hv;
		hm.CFG.enable_sound = (hv > 0);
		hm.CFG.ignore_fire_dot = self.CFG.ignore_fire_dot ? true : false;
	}
};

::AAA_DmgHud.BuildPrefsPayload <- function()
{
	local self = ::AAA_DmgHud;
	self.SyncHitmarkerToCfg();
	local hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
	local uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
	return {
		v = 5,
		enabled = self.CFG.enabled,
		popup_mode = self.NormalizePopupMode(self.CFG.popup_mode),
		dmg_anim = self.NormalizeDmgAnim(self.CFG.dmg_anim),
		dmg_alpha = self.NormalizeDmgAlpha(self.CFG.dmg_alpha),
		dmg_speed = self.NormalizeDmgSpeed(self.CFG.dmg_speed),
		outline = self.CFG.outline,
		size_bias = self.CFG.size_bias,
		show_common_dmg = self.CFG.show_common_dmg,
		show_si_dmg = self.CFG.show_si_dmg,
		show_target_hp = (self.NormalizeHpRingMode(self.CFG.hp_ring_mode) != "off"),
		hp_ring_mode = self.NormalizeHpRingMode(self.CFG.hp_ring_mode),
		hud_enabled = self.CFG.hud_enabled,
		hud_force = self.CFG.hud_force,
		hud_mode = self.CFG.hud_mode,
		hud_pos = self.CFG.hud_pos,
		hud_scale = self.CFG.hud_scale,
		hud_off_x = self.CFG.hud_off_x,
		hud_off_y = self.CFG.hud_off_y,
		hud_step = self.NormalizeHudStep(self.CFG.hud_step),
		ignore_fire_dot = self.CFG.ignore_fire_dot,
		menu_lang = self.CFG.menu_lang,
		lang_manual = self.CFG.lang_manual,
		hm_enabled = self.CFG.hm_enabled,
		hm_sound = (hv > 0),
		hm_vol = hv,
		ui_sfx = (uv > 0),
		ui_vol = uv,
	};
};

::AAA_DmgHud.ApplyPrefs <- function(prefs)
{
	local self = ::AAA_DmgHud;
	if (typeof(prefs) != "table") return;
	local pv = ("v" in prefs) ? prefs.v.tointeger() : 3;
	if ("enabled" in prefs) self.CFG.enabled = prefs.enabled ? true : false;
	if ("popup_mode" in prefs) self.CFG.popup_mode = self.NormalizePopupMode(prefs.popup_mode);
	if ("dmg_anim" in prefs) self.CFG.dmg_anim = self.NormalizeDmgAnim(prefs.dmg_anim);
	if ("dmg_alpha" in prefs) self.CFG.dmg_alpha = self.NormalizeDmgAlpha(prefs.dmg_alpha);
	if ("dmg_speed" in prefs) self.CFG.dmg_speed = self.NormalizeDmgSpeed(prefs.dmg_speed);
	if (("outline" in prefs) && (prefs.outline in self.MODELS)) self.CFG.outline = prefs.outline;
	if ("size_bias" in prefs) self.CFG.size_bias = prefs.size_bias;
	if ("show_common_dmg" in prefs) self.CFG.show_common_dmg = prefs.show_common_dmg ? true : false;
	if ("show_si_dmg" in prefs) self.CFG.show_si_dmg = prefs.show_si_dmg ? true : false;
	if ("show_target_hp" in prefs) self.CFG.show_target_hp = prefs.show_target_hp ? true : false;
	if ("hp_ring_mode" in prefs)
	{
		self.CFG.hp_ring_mode = self.NormalizeHpRingMode(prefs.hp_ring_mode);
		self.CFG.show_target_hp = (self.CFG.hp_ring_mode != "off");
	}
	else if ("show_target_hp" in prefs)
	{
		self.CFG.hp_ring_mode = self.CFG.show_target_hp ? "fade" : "off";
	}
	if ("hud_enabled" in prefs) self.CFG.hud_enabled = prefs.hud_enabled ? true : false;
	if ("hud_force" in prefs) self.CFG.hud_force = prefs.hud_force ? true : false;
	self._userForcedHud = (self.CFG.hud_enabled && self.CFG.hud_force) ? true : false;
	if (self._userForcedHud) self._autoYieldHud = false;
	if (("hud_mode" in prefs) && prefs.hud_mode == "kills") self.CFG.hud_mode = "kills";
	if (("hud_pos" in prefs) && (prefs.hud_pos == "bot" || prefs.hud_pos == "low" || prefs.hud_pos == "top" || prefs.hud_pos == "tr" || prefs.hud_pos == "tl")) self.CFG.hud_pos = prefs.hud_pos;
	if (("hud_scale" in prefs) && (prefs.hud_scale == "720p" || prefs.hud_scale == "1080p" || prefs.hud_scale == "2k" || prefs.hud_scale == "4k" || prefs.hud_scale == "l" || prefs.hud_scale == "m" || prefs.hud_scale == "s" || prefs.hud_scale == "xs")) self.CFG.hud_scale = prefs.hud_scale;
	if ("hud_off_x" in prefs)
	{
		local ox = prefs.hud_off_x.tointeger();
		if (ox < -960) ox = -960;
		if (ox > 960) ox = 960;
		self.CFG.hud_off_x = ox;
	}
	if ("hud_off_y" in prefs)
	{
		local oy = prefs.hud_off_y.tointeger();
		if (oy < -540) oy = -540;
		if (oy > 540) oy = 540;
		self.CFG.hud_off_y = oy;
	}
	if ("hud_step" in prefs) self.CFG.hud_step = self.NormalizeHudStep(prefs.hud_step.tointeger());
	if ("ignore_fire_dot" in prefs) self.CFG.ignore_fire_dot = prefs.ignore_fire_dot ? true : false;
	if (("menu_lang" in prefs) && (prefs.menu_lang == "cn" || prefs.menu_lang == "en")) self.CFG.menu_lang = prefs.menu_lang;
	if ("lang_manual" in prefs) self.CFG.lang_manual = prefs.lang_manual ? true : false;
	if ("hm_enabled" in prefs) self.CFG.hm_enabled = prefs.hm_enabled ? true : false;
	if ("hm_vol" in prefs) self.CFG.hm_vol = self.NormalizeAudioVol(prefs.hm_vol, 50);
	if ("ui_vol" in prefs) self.CFG.ui_vol = self.NormalizeAudioVol(prefs.ui_vol, 50);
	if (pv < 4)
	{
		if (("hm_sound" in prefs) && !prefs.hm_sound) self.CFG.hm_vol = 0;
		else if (self.CFG.hm_vol == 100) self.CFG.hm_vol = 50;
		if (("ui_sfx" in prefs) && !prefs.ui_sfx) self.CFG.ui_vol = 0;
	}
	if (pv < 5)
	{
		self.CFG.dmg_anim = "apex";
	}
	self.CFG.hm_sound = (self.CFG.hm_vol > 0);
	self.CFG.ui_sfx = (self.CFG.ui_vol > 0);
	self.ApplyHitmarkerPrefs();
};

::AAA_DmgHud.SavePrefsToDisk <- function()
{
	local self = ::AAA_DmgHud;
	self.SyncHitmarkerToCfg();
	local hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
	local uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
	local data = format(
		"v=5;enabled=%d;popup_mode=%s;show_common_dmg=%d;show_si_dmg=%d;show_target_hp=%d;hud_enabled=%d;hud_force=%d;hud_pos=%s;hud_scale=%s;hud_off_x=%d;hud_off_y=%d;hud_step=%d;outline=%s;size_bias=%d;ignore_fire_dot=%d;menu_lang=%s;hm_enabled=%d;hm_sound=%d;hm_vol=%d;ui_sfx=%d;ui_vol=%d;",
		self.CFG.enabled ? 1 : 0,
		self.NormalizePopupMode(self.CFG.popup_mode),
		self.CFG.show_common_dmg ? 1 : 0,
		self.CFG.show_si_dmg ? 1 : 0,
		self.CFG.show_target_hp ? 1 : 0,
		self.CFG.hud_enabled ? 1 : 0,
		self.CFG.hud_force ? 1 : 0,
		self.CFG.hud_pos,
		self.NormalizeHudScale(self.CFG.hud_scale),
		self.CFG.hud_off_x,
		self.CFG.hud_off_y,
		self.NormalizeHudStep(self.CFG.hud_step),
		self.GetStyle(),
		self.CFG.size_bias,
		self.CFG.ignore_fire_dot ? 1 : 0,
		self.CFG.menu_lang,
		self.CFG.hm_enabled ? 1 : 0,
		(hv > 0) ? 1 : 0,
		hv,
		(uv > 0) ? 1 : 0,
		uv
	) + format("lang_manual=%d;dmg_anim=%s;hp_ring_mode=%s;dmg_alpha=%s;dmg_speed=%s;", self.CFG.lang_manual ? 1 : 0, self.NormalizeDmgAnim(self.CFG.dmg_anim), self.NormalizeHpRingMode(self.CFG.hp_ring_mode), self.NormalizeDmgAlpha(self.CFG.dmg_alpha), self.NormalizeDmgSpeed(self.CFG.dmg_speed));
	try { StringToFile(self.PREFS_FILE, data); } catch (e) {}
};

::AAA_DmgHud.LoadPrefsFromDisk <- function()
{
	local self = ::AAA_DmgHud;
	local raw = null;
	try { raw = FileToString(self.PREFS_FILE); } catch (e) {}
	if (raw == null || typeof(raw) != "string" || raw.len() == 0) return false;
	local prefs = {};
	local tokens = split(raw, ";");
	foreach (tok in tokens)
	{
		local clean = strip(tok);
		if (clean.len() == 0) continue;
		local eq = clean.find("=");
		if (eq == null || eq <= 0) continue;
		local k = strip(clean.slice(0, eq));
		local v = strip(clean.slice(eq + 1));
		if (k == "enabled" || k == "show_common_dmg" || k == "show_si_dmg" || k == "show_target_hp" || k == "hud_enabled" || k == "hud_force" || k == "ignore_fire_dot" || k == "hm_enabled" || k == "hm_sound" || k == "ui_sfx" || k == "lang_manual")
		{
			prefs[k] <- (v == "1" || v == "true");
		}
		else if (k == "size_bias")
		{
			local sb = 0;
			try { sb = v.tointeger(); } catch (e2) { sb = 0; }
			if (sb < -1) sb = -1;
			if (sb > 1) sb = 1;
			prefs[k] <- sb;
		}
		else if (k == "v" || k == "hud_off_x" || k == "hud_off_y" || k == "hud_step" || k == "hm_vol" || k == "ui_vol")
		{
			local iv = 0;
			try { iv = v.tointeger(); } catch (e3) { iv = 0; }
			prefs[k] <- iv;
		}
		else if (k == "hud_pos" || k == "hud_scale" || k == "outline" || k == "popup_mode" || k == "menu_lang" || k == "dmg_anim" || k == "hp_ring_mode" || k == "dmg_alpha" || k == "dmg_speed")
		{
			prefs[k] <- v;
		}
	}
	if (prefs.len() == 0) return false;
	local legacyLangPresent = (!("lang_manual" in prefs) && ("menu_lang" in prefs) && (prefs.menu_lang == "cn" || prefs.menu_lang == "en"));
	if (legacyLangPresent) prefs.lang_manual <- true;
	local needUpgradeSave = (!("v" in prefs) || prefs.v < 5 || legacyLangPresent);
	self.ApplyPrefs(prefs);
	if (needUpgradeSave) self.SavePrefsToDisk();
	return true;
};

::AAA_DmgHud.SaveCampaignState <- function(activeFlag)
{
	local self = ::AAA_DmgHud;
	local players = {};
	local host = null;
	try { host = GetListenServerHost(); } catch (e) {}
	foreach (_, st in self._pStats)
	{
		local rec = {
			kills = st.kills,
			ciKills = st.ciKills,
			siKills = st.siKills,
			hiKills = ("hiKills" in st) ? st.hiKills : 0,
			hs = st.hs,
			totalDmg = st.totalDmg,
		};
		players[st.name] <- rec;
		if (host != null && st.player == host)
		{
			players["__host"] <- rec;
		}
	}
	try
	{
		SaveTable("_aaa_dmg_hud_campaign", {
			active = activeFlag,
			players = players,
			prefs = self.BuildPrefsPayload(),
		});
	}
	catch (e2) {}
};

::AAA_DmgHud.InitCampaignFromSave <- function()
{
	local self = ::AAA_DmgHud;
	if (self._vmRestored) return;
	self._vmRestored = true;
	local rec = {};
	try { RestoreTable("_aaa_dmg_hud_campaign", rec); } catch (e) {}
	local loadedDisk = self.LoadPrefsFromDisk();
	if (!loadedDisk && ("prefs" in rec)) self.ApplyPrefs(rec.prefs);
	self.EnsureAutoLanguage(null);
	self.ApplyHitmarkerPrefs();
	if (("active" in rec) && rec.active == 1 && ("players" in rec) && typeof(rec.players) == "table")
	{
		self._chapterEntryStats = rec.players;
	}
	else
	{
		self._chapterEntryStats = {};
	}
	// Clear active carryover flag right away so chapter wipe or restart resets to 0/0 cleanly
	self.SaveCampaignState(0);
};

::AAA_DmgHud.ContainsCjkHanzi <- function(name)
{
	if (name == null || typeof(name) != "string") return false;
	local n = name.len();
	for (local i = 0; i + 2 < n; i++)
	{
		local b0 = name[i] & 0xFF;
		if (b0 < 0xE4 || b0 > 0xE9) continue;
		local b1 = name[i + 1] & 0xFF;
		local b2 = name[i + 2] & 0xFF;
		if (b1 < 0x80 || b1 > 0xBF || b2 < 0x80 || b2 > 0xBF) continue;
		if (b0 == 0xE4 && b1 < 0xB8) continue;
		return true;
	}
	return false;
};

::AAA_DmgHud.DetectClientLanguage <- function(player = null)
{
	local self = ::AAA_DmgHud;
	local target = null;
	try
	{
		local host = GetListenServerHost();
		if (self.IsHumanSurvivor(host)) target = host;
	}
	catch (e0) {}
	if (target == null && self.IsHumanSurvivor(player)) target = player;
	local entIdx = 0;
	if (target != null)
	{
		try { entIdx = target.GetEntityIndex(); } catch (e1) { entIdx = 0; }
	}

	// 1) Check `english` (FCVAR_USERINFO) FIRST: client.dll sets `english=1` strictly when the actual
	//    running L4D2 UI language (`-language` launch arg or Steam per-game language) is English,
	//    whereas `cl_language` reads the global Steam client registry (HKCU/Software/Valve/Steam/Language)
	//    and stays `schinese` even when the user explicitly sets L4D2 to English.
	local engFlag = "";
	if (entIdx > 0)
	{
		try
		{
			local ev = Convars.GetClientConvarValue("english", entIdx);
			if (ev != null && typeof(ev) == "string") engFlag = strip(ev).tolower();
		}
		catch (e5) {}
	}
	if (engFlag == "")
	{
		try
		{
			local sev = Convars.GetStr("english");
			if (sev != null && typeof(sev) == "string") engFlag = strip(sev).tolower();
		}
		catch (e6) {}
	}
	if (engFlag == "1" || engFlag == "true")
	{
		return "en";
	}

	// 2) Running a non-English game UI (`english=0`) or convar unavailable: inspect `cl_language`
	//    to separate Chinese (`schinese`/`tchinese`) from other non-English locales (`russian`, `japanese`, etc.).
	local clLang = "";
	if (entIdx > 0)
	{
		try
		{
			local cv = Convars.GetClientConvarValue("cl_language", entIdx);
			if (cv != null && typeof(cv) == "string") clLang = strip(cv).tolower();
		}
		catch (e2) {}
	}
	if (clLang == "")
	{
		try
		{
			local sv = Convars.GetStr("cl_language");
			if (sv != null && typeof(sv) == "string") clLang = strip(sv).tolower();
		}
		catch (e3) {}
	}

	if (clLang == "schinese" || clLang == "tchinese" || clLang == "simplified chinese" || clLang == "traditional chinese" || clLang == "chinese" || clLang == "zh" || clLang.find("chinese") != null)
	{
		return "cn";
	}
	if (clLang != "" && clLang != "english" && clLang != "unknown")
	{
		return "en";
	}

	// 3) Rare case: English Steam client (`cl_language=english` or empty) running a non-English game UI
	//    (`english=0`, e.g. `-language schinese`): disambiguate Chinese via UTF-8 Hanzi in player name.
	if (engFlag == "0" || engFlag == "false")
	{
		if (target != null)
		{
			local pname = "";
			try { pname = target.GetPlayerName(); } catch (e4) { pname = ""; }
			if (self.ContainsCjkHanzi(pname)) return "cn";
		}
	}
	return "en";
};

::AAA_DmgHud.EnsureAutoLanguage <- function(player = null)
{
	local self = ::AAA_DmgHud;
	if (self.CFG.lang_manual)
	{
		self._langDetected = true;
		return;
	}
	if (self._langDetected) return;
	local hasTarget = false;
	try
	{
		local host = GetListenServerHost();
		if (self.IsHumanSurvivor(host)) hasTarget = true;
	}
	catch (e) {}
	if (!hasTarget && self.IsHumanSurvivor(player)) hasTarget = true;
	self.CFG.menu_lang = self.DetectClientLanguage(player);
	if (hasTarget)
	{
		self._langDetected = true;
	}
};

::AAA_DmgHud.HydrateConnectedPlayers <- function()
{
	local self = ::AAA_DmgHud;
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (self.IsHumanSurvivor(p))
		{
			self.GetPlayerState(p);
			self.EnsureAutoLanguage(p);
		}
	}
};

::AAA_DmgHud.ComputeScaleForDistance <- function(dist)
{
	local self = ::AAA_DmgHud;
	local s = 1;
	if (dist > 1450.0) s = 4;
	else if (dist > 800.0) s = 3;
	else if (dist > 340.0) s = 2;
	s += self.CFG.size_bias;
	if (s < 1) s = 1;
	if (s > 4) s = 4;
	return s;
};

::AAA_DmgHud.EmitPopupBundle <- function(entIdx, player, st, dmg, isHs, isSpecialHit, killsCi, killsSi, killsHi, targetEnt, targetKey, targetDead, targetPos, showHp, hpPctOverride)
{
	local self = ::AAA_DmgHud;
	local anyKill = (killsCi > 0 || killsSi > 0 || killsHi > 0);
	if (!self.CFG.enabled)
	{
		if (anyKill) self.UpdateScriptedHud(false);
		return;
	}

	local pMode = self.NormalizePopupMode(self.CFG.popup_mode);
	local isSpecialKill = (killsSi > 0 || killsHi > 0);
	local now = Time();
	local basis = self.GetCameraBasis(player);
	local eyePos = player.EyePosition();

	local rawPos = targetPos;
	if (rawPos == null && targetEnt != null && targetEnt.IsValid())
	{
		rawPos = self.GetEntityWorldAnchor(targetEnt);
	}
	if (rawPos == null && st.lastVictimPos != null && (now - st.lastHitTime) <= 0.6)
	{
		rawPos = st.lastVictimPos;
	}
	if (rawPos == null)
	{
		rawPos = eyePos + basis.fwd * 155.0;
	}
	else
	{
		st.lastVictimPos = rawPos;
		st.lastHitTime = now;
	}

	local toEye = eyePos - rawPos;
	local dist = toEye.Length();
	if (dist < 42.0) dist = 42.0;
	local eyeDir = toEye * (1.0 / dist);
	// Do not pull sprites toward the player's eyeball at close range ($ignorez 1 already prevents clipping):
	// 0u pull under 110u, smoothly ramping to 16u above 220u -> avoids 1.5x point-blank perspective blow-up!
	local eyePull = (dist <= 110.0) ? 0.0 : ((dist >= 220.0) ? 16.0 : ((dist - 110.0) * (16.0 / 110.0)));
	local anchor = rawPos + eyeDir * eyePull;

	local scaleIdx = self.ComputeScaleForDistance(dist);
	local unit = 16.06 * scaleIdx;
	local depthStep = dist * 0.014;
	if (depthStep < 0.85) depthStep = 0.85;
	else if (depthStep > 4.0) depthStep = 4.0;

	// 3-tier close-range anti-occlusion (melee / point-blank shotgun) + player-selectable opacity (dmg_alpha):
	//   Sizing: >= 165u 1.0x full | 115..165u 0.68x mini | < 115u 0.48x 32x32 micro (no double-size punch)
	//   Opacity: "auto" (100% mid/far, smoothly softens to 62% <=55u) | "100" | "75" | "50"
	local alphaMode = self.NormalizeDmgAlpha(self.CFG.dmg_alpha);
	local spdMult = self.GetDmgSpeedMult();
	local spdSq = spdMult * spdMult;
	local closeAlpha = 1.0;
	if (alphaMode == "auto")
	{
		local closeT = (dist >= 155.0) ? 1.0 : ((dist <= 55.0) ? 0.0 : ((dist - 55.0) / 100.0));
		closeAlpha = 0.62 + 0.38 * closeT;
	}
	else if (alphaMode == "75") closeAlpha = 0.75;
	else if (alphaMode == "50") closeAlpha = 0.50;
	local allowClosePunch = (dist >= 115.0);
	local closeScaleIdx = scaleIdx;
	local closeTier = 0;
	if (dist < 115.0)
	{
		if (closeScaleIdx > 1)
		{
			closeScaleIdx -= 1;
			closeTier = 1;
		}
		else
		{
			closeTier = 2;
		}
	}
	else if (dist < 165.0)
	{
		if (closeScaleIdx > 1) closeScaleIdx -= 1;
		else closeTier = 1;
	}
	local closeUnit = (closeTier >= 2) ? (8.03 * closeScaleIdx) : (16.06 * closeScaleIdx * ((closeTier == 1) ? 0.72 : 1.0));
	local closePeak = (255.0 * closeAlpha + 0.5).tointeger();
	if (closePeak < 90) closePeak = 90;
	else if (closePeak > 255) closePeak = 255;
	local closeInit = (closePeak * 0.48 + 0.5).tointeger();
	if (closeInit < 50) closeInit = 50;
	else if (closeInit > 115) closeInit = 115;
	local statsDirty = false;

	// 1) Floating Damage (-dmg): shown in "all" and "dmg" modes, independently filterable for Common vs SI/Boss
	local isSpecialTarget = (isSpecialHit || isSpecialKill || killsSi > 0 || killsHi > 0);
	local showDmgNums = (pMode == "all" || pMode == "dmg");
	local showKillSkulls = (pMode != "dmg");
	if (dmg > 0 && showDmgNums)
	{
		local allowDmg = isSpecialTarget ? self.CFG.show_si_dmg : self.CFG.show_common_dmg;
		if (allowDmg)
		{
			local animMode = self.NormalizeDmgAnim(self.CFG.dmg_anim);
			local awayDir = eyeDir * -1.0;
			if (animMode == "apex" && isSpecialTarget && targetKey > 0)
			{
				// Style B (Apex Hybrid, default for SI/Tank/Witch): foreground warm-gold rolling total +
				// compact sparks emerging tightly from behind it in newest-on-top depth order.
				local frontOff = depthStep * 3.0;
				local cumTier = closeTier;
				local sparkTier = (closeTier == 0) ? 1 : 2;
				local cumPeak = (alphaMode == "auto" && closePeak < 178) ? 178 : closePeak;
				local totInfo = self.UpdateOrSpawnCumulativeTotal(entIdx, targetEnt, targetKey, dmg, isHs, (targetDead || isSpecialKill), anchor, basis.right, basis.up, eyeDir, closeScaleIdx, awayDir, frontOff, now, cumTier, cumPeak, allowClosePunch, eyePull);
				if (totInfo.hitCount >= 2)
				{
					local spArc = self.ChooseDmgArcParams(st, targetKey, true, now, true);
					local spUnit = totInfo.unit;
					local sparkRef = totInfo.origin - eyeDir * totInfo.frontOffset;
					local sparkBase = sparkRef + basis.right * (totInfo.totalAdv * 0.56 + spArc.dx * spUnit) + basis.up * (spArc.dy * spUnit);
					local sparkVel = (basis.right * (spArc.vx * spUnit) + basis.up * (spArc.vy * spUnit)) * spdMult;
					local sparkCol = isHs ? self.CFG.col_red : self.CFG.col_white;
					local baseSparkPeak = isHs ? 225.0 : 200.0;
					local sparkPeak = (baseSparkPeak * closeAlpha + 0.5).tointeger();
					if (sparkPeak < 85) sparkPeak = 85;
					local sparkInit = (sparkPeak * 0.54 + 0.5).tointeger();
					if (sparkInit < 48) sparkInit = 48;
					self.SpawnParabolicNumber(entIdx, "dmg", "-" + dmg, sparkBase, basis.right, basis.up, closeScaleIdx, sparkCol, spArc.dur / spdMult, sparkVel, spArc.grav * spUnit * spdSq, spArc.align, false, targetKey, awayDir, 2, depthStep, sparkInit, sparkPeak, 0.16 / spdMult, 8, sparkTier, 9);
				}
			}
			else
			{
				// Style A (1:1 HTML compact parabolic fountain, also used for Common Infected under Hybrid)
				local dmgCol = isHs ? self.CFG.col_red : self.CFG.col_white;
				local arc = self.ChooseDmgArcParams(st, targetKey, (anyKill && showKillSkulls), now, false);
				local dmgPos = anchor + basis.right * (arc.dx * closeUnit) + basis.up * (arc.dy * closeUnit);
				local dmgVel = (basis.right * (arc.vx * closeUnit) + basis.up * (arc.vy * closeUnit)) * spdMult;
				local isPunch = (allowClosePunch && (isHs || isSpecialKill));
				self.SpawnParabolicNumber(entIdx, "dmg", "-" + dmg, dmgPos, basis.right, basis.up, closeScaleIdx, dmgCol, arc.dur / spdMult, dmgVel, arc.grav * closeUnit * spdSq, arc.align, isPunch, targetKey, awayDir, 0, depthStep, closeInit, closePeak, 0.22 / spdMult, self.MAX_PER_TARGET_DMG, closeTier, 12);
			}
		}
	}
	else if ((targetDead || isSpecialKill) && targetKey > 0)
	{
		self.MarkCumulativeTargetDead(entIdx, targetKey, now);
	}

	// 2) Independent Per-Tier Kill Popups (zero cross-tier color or count pollution):
	//    Common Infected -> Green, Special Infected -> Yellow, Tank/Witch Boss -> Pink
	//    pMode: "all"/"kill" -> rolling "k+N", "skull" -> pure skull glyph "k" (zero digits), "dmg" -> suppressed (HUD still counts!)
	local killBatches = [];
	if (killsCi > 0)
	{
		st.comboCi = ((now - st.lastCiKillTime) <= self.CFG.combo_window) ? (st.comboCi + killsCi) : killsCi;
		st.lastCiKillTime = now;
		if (showKillSkulls && self.CFG.show_common_dmg)
		{
			killBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboCi), col = self.CFG.col_green, punch = false });
		}
		statsDirty = true;
	}
	if (killsSi > 0)
	{
		st.comboSi = ((now - st.lastSiKillTime) <= self.CFG.combo_window) ? (st.comboSi + killsSi) : killsSi;
		st.lastSiKillTime = now;
		if (showKillSkulls && self.CFG.show_si_dmg)
		{
			killBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboSi), col = self.CFG.col_yellow, punch = allowClosePunch });
		}
		statsDirty = true;
	}
	if (killsHi > 0)
	{
		st.comboHi = ((now - st.lastHiKillTime) <= self.CFG.combo_window) ? (st.comboHi + killsHi) : killsHi;
		st.lastHiKillTime = now;
		if (showKillSkulls && self.CFG.show_si_dmg)
		{
			killBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboHi), col = self.CFG.col_pink, punch = allowClosePunch });
		}
		statsDirty = true;
	}
	if (showKillSkulls && killBatches.len() > 0)
	{
		if (pMode != "skull") self.RetirePopupTag(entIdx, "combo");
		local kAlign = (pMode == "all") ? -1 : 0;
		for (local kIdx = 0; kIdx < killBatches.len(); kIdx += 1)
		{
			local kb = killBatches[kIdx];
			local killPos = (pMode == "all")
				? (anchor + eyeDir * (depthStep * 3.0) - basis.right * (0.42 * closeUnit) + basis.up * ((0.82 + kIdx * 0.92) * closeUnit))
				: (anchor + eyeDir * (depthStep * 3.0) + basis.up * ((0.72 + kIdx * 0.92) * closeUnit));
			self.SpawnFloatingNumber(entIdx, "combo", kb.text, killPos, basis.right, basis.up, closeScaleIdx, kb.col, self.CFG.dur_kill / spdMult, 2.35 * closeUnit, kAlign, kb.punch, 0, null, 0, closeTier, closeInit, closePeak);
		}
	}

	// 3) Circular Remaining HP Ring for SI / Tank / Witch below right lane (fade / instant-on-kill / off)
	local hpMode = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
	if (hpMode != "off" && showHp)
	{
		local hpStep = 0;
		if (hpPctOverride >= 0.0)
		{
			if (hpPctOverride > 0.0)
			{
				hpStep = (hpPctOverride * 20.0 + 0.5).tointeger();
				if (hpStep < 1) hpStep = 1;
				if (hpStep > 20) hpStep = 20;
			}
		}
		else if (!targetDead && targetEnt != null && targetEnt.IsValid())
		{
			local hpVal = 0;
			if (targetEnt.IsPlayer())
			{
				if (!targetEnt.IsIncapacitated()) hpVal = targetEnt.GetHealth();
			}
			else
			{
				hpVal = targetEnt.GetHealth();
			}
			if (hpVal > 0)
			{
				local tIdx = targetEnt.GetEntityIndex();
				local maxHp = 0;
				try { maxHp = targetEnt.GetMaxHealth(); } catch (e) {}
				if (maxHp <= 0)
				{
					try { maxHp = NetProps.GetPropInt(targetEnt, "m_iMaxHealth"); } catch (e2) {}
				}
				if ((tIdx in self._maxHpCache) && self._maxHpCache[tIdx] > maxHp)
				{
					maxHp = self._maxHpCache[tIdx];
				}
				if (hpVal > maxHp) maxHp = hpVal;
				if (maxHp > 0)
				{
					self._maxHpCache[tIdx] <- maxHp;
					if (self._maxHpCache.len() > 128) self._maxHpCache = {};
					hpStep = ((hpVal.tofloat() / maxHp.tofloat()) * 20.0 + 0.5).tointeger();
				}
				else
				{
					hpStep = 20;
				}
				if (hpStep < 1) hpStep = 1;
				if (hpStep > 20) hpStep = 20;
			}
		}

		if (hpStep <= 0 && hpMode == "instant")
		{
			self.RetirePopupTag(entIdx, "hp");
		}
		else
		{
			local hpCol = self.CFG.col_zero;
			if (hpStep > 7) hpCol = self.CFG.col_hp;
			else if (hpStep > 0) hpCol = self.CFG.col_hp_low;
			local hpDur = ((hpStep <= 0) ? 0.85 : self.CFG.dur_hp) / spdMult;
			local hpPos = anchor + basis.right * (0.62 * closeUnit) - basis.up * (0.78 * closeUnit);
			local hpPeak = (alphaMode == "auto" && closePeak < 170) ? 170 : closePeak;
			self.SpawnHpRing(entIdx, hpStep, hpPos, basis.right, basis.up, closeScaleIdx, hpCol, hpDur, 0.70 * closeUnit, hpPeak);
		}
	}

	if (statsDirty)
	{
		self.UpdateScriptedHud(false);
	}
};

::AAA_DmgHud.FlushPlayer <- function(entIdx, seq = -1)
{
	local self = ::AAA_DmgHud;
	if (!(entIdx in self._pStats)) return;
	local st = self._pStats[entIdx];
	if (seq >= 0 && ("flushSeq" in st) && seq != st.flushSeq) return;
	st.flushScheduled = false;
	st.pendingTime = -1.0;

	local player = st.player;
	if (!self.IsHumanSurvivor(player)) return;

	local dmg = st.pendingDmg;
	local isHs = st.pendingHs;
	local isSpecialHit = st.pendingSpecial;
	local killsCi = st.pendingCiKills;
	local killsSi = st.pendingSiKills;
	local killsHi = st.pendingHiKills;
	local targetEnt = st.pendingTarget;
	local targetKey = st.pendingTargetKey;
	local targetDead = st.pendingTargetDead;
	local targetPos = st.pendingTargetPos;
	local showHp = st.pendingShowHp;
	local hpPctOverride = st.pendingHpPct;

	st.pendingDmg = 0;
	st.pendingHs = false;
	st.pendingSpecial = false;
	st.pendingCiKills = 0;
	st.pendingSiKills = 0;
	st.pendingHiKills = 0;
	st.pendingTarget = null;
	st.pendingTargetKey = 0;
	st.pendingTargetDead = false;
	st.pendingTargetPos = null;
	st.pendingShowHp = false;
	st.pendingHpPct = -1.0;

	if (targetKey <= 0 && targetEnt != null && targetEnt.IsValid())
	{
		targetKey = targetEnt.GetEntityIndex();
	}

	self.EmitPopupBundle(entIdx, player, st, dmg, isHs, isSpecialHit, killsCi, killsSi, killsHi, targetEnt, targetKey, targetDead, targetPos, showHp, hpPctOverride);
};

::AAA_DmgHud.QueueFireDot <- function(attacker, victimEnt, vIdx, amt)
{
	local self = ::AAA_DmgHud;
	local aIdx = attacker.GetEntityIndex();
	local bKey = aIdx * 4096 + vIdx;
	if (self._fireBuckets.len() > 64) self._fireBuckets = {};
	if (self._fireLastFlush.len() > 128) self._fireLastFlush = {};

	local now = Time();
	if (!(bKey in self._fireBuckets))
	{
		self._fireBuckets[bKey] <- {
			aIdx = aIdx,
			vIdx = vIdx,
			attacker = attacker,
			victim = victimEnt,
			dmg = 0,
			scheduled = false,
		};
	}
	local b = self._fireBuckets[bKey];
	b.attacker = attacker;
	b.victim = victimEnt;
	b.dmg += amt;

	if (!b.scheduled)
	{
		local lastF = (vIdx in self._fireLastFlush) ? self._fireLastFlush[vIdx] : -99.0;
		local wait = self.FIRE_DOT_BATCH;
		if ((now - lastF) < self.FIRE_DOT_WINDOW)
		{
			local rem = (lastF + self.FIRE_DOT_WINDOW) - now;
			if (rem > wait) wait = rem;
		}
		b.scheduled = true;
		self.ScheduleCode("::AAA_DmgHud.FlushFireBucket(" + aIdx + "," + vIdx + ")", wait);
	}
};

::AAA_DmgHud.FlushFireBucket <- function(aIdx, vIdx)
{
	local self = ::AAA_DmgHud;
	local bKey = aIdx * 4096 + vIdx;
	if (!(bKey in self._fireBuckets)) return;
	local b = self._fireBuckets[bKey];
	delete self._fireBuckets[bKey];

	if (!self.CFG.enabled || b.dmg <= 0) return;
	if (!self.IsHumanSurvivor(b.attacker)) return;
	local v = b.victim;
	if (v == null || !v.IsValid()) return;
	if (v.IsPlayer() && (v.GetHealth() <= 0 || v.IsIncapacitated())) return;

	self._fireLastFlush[vIdx] <- Time();
	local st = self.GetPlayerState(b.attacker);
	self.EmitPopupBundle(aIdx, b.attacker, st, b.dmg, false, true, 0, 0, 0, v, vIdx, false, null, true, -1.0);
};

::AAA_DmgHud.PreparePendingTick <- function(player, st, now, targetKey = 0, allowSameTargetMerge = true)
{
	local self = ::AAA_DmgHud;
	// Never coalesce hits from different server ticks, and never merge consecutive single-bullet
	// hits on the same target (e.g. rapid SMG/rifle bursts landing 2 usercmds in one 30-Tick frame);
	// shotgun buckshot (0x20000000), melee cleaves (0x200000), blasts (0x40), and hurt+death still batch.
	local diffTick = (st.flushScheduled && ("pendingTime" in st) && st.pendingTime >= 0.0 && (now - st.pendingTime) > 0.001);
	local sameTgtSingle = (!allowSameTargetMerge && st.pendingDmg > 0 && targetKey > 0 && st.pendingTargetKey == targetKey);
	if (diffTick || sameTgtSingle)
	{
		self.FlushPlayer(player.GetEntityIndex(), -1);
	}
	if (!("pendingTime" in st) || st.pendingTime < 0.0) st.pendingTime <- now;
};

::AAA_DmgHud.ScheduleFlush <- function(player, st)
{
	local self = ::AAA_DmgHud;
	if (!st.flushScheduled)
	{
		st.flushScheduled = true;
		if (!("flushSeq" in st)) st.flushSeq <- 0;
		st.flushSeq += 1;
		local eid = player.GetEntityIndex();
		self.ScheduleCode("::AAA_DmgHud.FlushPlayer(" + eid + "," + st.flushSeq + ")", 0.0);
	}
};

::AAA_DmgHud.GetMenuLang <- function()
{
	return (::AAA_DmgHud.CFG.menu_lang == "en") ? "en" : "cn";
};

::AAA_DmgHud.PrintStatsSummary <- function(targetPlayer, titleTag, titleTagEn = null)
{
	local self = ::AAA_DmgHud;
	local isEn = (self.GetMenuLang() == "en");
	local tag = (isEn && titleTagEn != null) ? titleTagEn : titleTag;
	local rows = [];
	foreach (eid, st in self._pStats)
	{
		rows.append(st);
	}
	rows.sort(function(a, b) {
		if (a.kills != b.kills) return (a.kills > b.kills) ? -1 : 1;
		return (a.totalDmg > b.totalDmg) ? -1 : 1;
	});

	if (rows.len() == 0)
	{
		if (targetPlayer != null && targetPlayer.IsValid())
			ClientPrint(targetPlayer, 5, tag + (isEn ? " No kills or damage recorded yet" : " 暂无击杀或伤害记录"));
		return;
	}

	foreach (idx, st in rows)
	{
		local hiVal = ("hiKills" in st) ? st.hiKills : 0;
		local line = isEn
			? format("%s #%d %s: Kills %d (Common %d / SI %d / Boss %d / HS %d) | DMG %d",
				tag, idx + 1, st.name, st.kills, st.ciKills, st.siKills, hiVal, st.hs, st.totalDmg)
			: format("%s #%d %s: 击杀 %d (普感 %d / 特感 %d / Boss %d / 爆头 %d) | 伤害 %d",
				tag, idx + 1, st.name, st.kills, st.ciKills, st.siKills, hiVal, st.hs, st.totalDmg);
		if (targetPlayer != null && targetPlayer.IsValid())
			ClientPrint(targetPlayer, 5, line);
		else
			ClientPrint(null, 5, line);
	}
};

::AAA_DmgHud.OnGameEvent_round_start <- function(params)
{
	local self = ::AAA_DmgHud;
	self.InitCampaignFromSave();
	self._thinkEnt = null;
	self._lastThinkTime = 0.0;
	self._pool = [];
	self._activePopups = [];
	self._pStats = {};
	self._maxHpCache = {};
	self._killedBosses = {};
	self._killedBossHs = {};
	self._bossLastAttacker = {};
	self._propOwners = {};
	self._killedMeta = {};
	self._creditedKills = {};
	self._recentBlastSources = [];
	self._recentFireSources = [];
	self._lastAnonBossTime = -99.0;
	self._hudLastText = "";
	self._hudLastKey = "";
	self._pointCmd = null;
	self._cmdLastCi = -1;
	self._cmdLastSi = -1;
	self._cmdLastHi = -1;
	self._hudPrimed = false;
	self._hudPrimeTime = -99.0;
	self._precachedStyles = {};
	self._spriteClassPrecached = false;
	self._poolBuildScheduled = false;
	self._fireBuckets = {};
	self._fireLastFlush = {};
	self._hasWitchCached = false;
	self._witchScanTime = -99.0;
	self._guardScheduled = false;
	self._inFinaleEscape = false;
	self._hudSuppressed = false;
	self._roundStartTime = Time();
	self._uiSfxPrecached = false;
	self._uiSfxPrecachedVols = {};
	self._ownHudFields = {};
	self._ownActiveSlots = {};
	self._hudBlanked = false;
	// Preserve external HUD fields/placements if another mod's round_start fired earlier in this same tick!
	local keepRecentExt = ((Time() - self._lastExtHudTime) >= 0.0 && (Time() - self._lastExtHudTime) < 1.0);
	if (!keepRecentExt)
	{
		self._extHudFields = {};
		self._extHudPlace = {};
		self._extHasKillConflict = false;
		self._autoYieldHud = false;
		self._autoYieldNotified = false;
	}
	self._userForcedHud = (self.CFG.hud_enabled && self.CFG.hud_force) ? true : false;
	if (self._userForcedHud) self._autoYieldHud = false;
	self._hudConflictNotified = false;
	self._hudConflictSlot = -1;
	self._hudConflictName = "";
	self._lastPlaceCi = "";
	self._lastPlaceSi = "";
	self._lastPlaceHi = "";
	self._lastPlaceHm = false;
	self._menuPollUntil = {};
	self._lastMenuPoll = -99.0;
	self._lastUccByPlayer = {};
	self._convarAckWait = {};
	self._convarSeenInit = {};
	self.EnsureHudProxyHook();
	self.InstallUserCmdHook();
	self.PrecacheUiSfx();
	self.EnsureHitmarkerLoaded();
	self.ApplyHitmarkerPrefs();
	self.HydrateConnectedPlayers();
	// Blank GPU skull/digit frames immediately at round_start (prevents 1-frame stretched flash
	// across chapter transitions before external HUD auto-yield settles at 0.25s).
	self.SyncHudHidden(true);
	// Defer initial UpdateScriptedHud by 0.25s so every other mod's round_start HUDPlace/HUDSetLayout
	// runs cleanly first (prevents painting Elem01..14 before external HUD auto-yield is detected on no-intro maps).
	self.EnsureHudGuard();
	self.ScheduleCode("::AAA_DmgHud.EnsureHitmarkerLoaded(); ::AAA_DmgHud.EnsureThinker(); ::AAA_DmgHud.HydrateConnectedPlayers(); ::AAA_DmgHud.UpdateScriptedHud(true);", 0.25);
	self.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook();", 0.50);
	self.ScheduleCode("::AAA_DmgHud.EnsureWarmPool(36, 4);", 0.85);
	self.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook(); ::AAA_DmgHud.UpdateScriptedHud(true);", 1.60);
};

::AAA_DmgHud.OnGameEvent_round_start_post_nav <- function(params)
{
	local self = ::AAA_DmgHud;
	self.InitCampaignFromSave();
	self.HydrateConnectedPlayers();
	self.EnsureThinker();
	if ((Time() - self._roundStartTime) >= 0.22) self.UpdateScriptedHud(true);
};

::AAA_DmgHud.OnGameEvent_round_freeze_end <- function(params)
{
	local self = ::AAA_DmgHud;
	if ((Time() - self._roundStartTime) >= 0.22) self.UpdateScriptedHud(true);
};

::AAA_DmgHud.OnGameEvent_player_spawn <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("userid" in params)) return;
	local p = GetPlayerFromUserID(params.userid);
	if (!self.IsHumanSurvivor(p)) return;
	self.InitCampaignFromSave();
	self.GetPlayerState(p);
	self.EnsureAutoLanguage(p);
	self.EnsureThinker();
	if ((Time() - self._roundStartTime) >= 0.22)
	{
		if (self.CFG.hud_enabled && !self._autoYieldHud && !self._hudSuppressed)
		{
			local stHud = self.GetHudPrimaryState();
			local hudCi = (stHud != null) ? stHud.ciKills : 0;
			local hudSi = (stHud != null) ? stHud.siKills : 0;
			local hudHi = (stHud != null && ("hiKills" in stHud)) ? stHud.hiKills : 0;
			self.SyncHudConVars(hudCi, hudSi, hudHi, true);
		}
		else
		{
			self.SyncHudHidden();
		}
		self.UpdateScriptedHud(true);
	}
	if (self._pool.len() < 18)
	{
		self.ScheduleCode("::AAA_DmgHud.EnsureWarmPool(36, 4); ::AAA_DmgHud.UpdateScriptedHud(true);", 0.65);
	}
	if (self._autoYieldHud && !self._autoYieldNotified)
	{
		self.ScheduleCode("if (::AAA_DmgHud._autoYieldHud && !::AAA_DmgHud._autoYieldNotified) ::AAA_DmgHud.ReportHudAutoYield(::AAA_DmgHud._hudConflictSlot, ::AAA_DmgHud._hudConflictName);", 1.0);
	}
};

::AAA_DmgHud.IsFireDotDamage <- function(dmgType, weapon = "")
{
	// Note: In L4D2 server.dll, bit 21 (0x200000) is DMG_MELEE (NOT HL2 DMG_SLOWBURN).
	// Real CEntityFlame/CInferno fire DOT always carries DMG_BURN (0x08; e.g. 0x10000008).
	if ((dmgType & 0x20000002) != 0) return false;
	if ((dmgType & 0x08) != 0) return true;
	local w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
	return (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov");
};

::AAA_DmgHud.CanHeadshotDamage <- function(dmgType, weapon = "", amt = 1)
{
	local self = ::AAA_DmgHud;
	if (amt <= 0) return false;
	if (self.IsFireDotDamage(dmgType, weapon)) return false;
	local isBullet = ((dmgType & 0x20000002) != 0);
	// Block non-bullet fake headshots from DMG_DIRECT (0x10000000), DMG_BLAST (0x40), DMG_BURN (0x08);
	// allow DMG_MELEE (0x200000) headshots cleanly.
	if (!isBullet && (dmgType & 0x10000048) != 0) return false;
	local w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
	if (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov" || w == "pipe_bomb" || w == "propanecanister" || w == "oxygentank" || w == "gascan" || w == "grenade_launcher_projectile") return false;
	return true;
};

::AAA_DmgHud.IsAnySurvivor <- function(ent)
{
	return (ent != null && ent.IsValid() && ent.IsPlayer() && ent.IsSurvivor());
};

::AAA_DmgHud.ClassifyExplosiveProp <- function(ent)
{
	if (ent == null || !ent.IsValid()) return "";
	local cls = "";
	try { cls = ent.GetClassname().tolower(); } catch (e1) {}
	local mdl = "";
	try { mdl = NetProps.GetPropString(ent, "m_ModelName").tolower(); } catch (e2) {}
	if (cls == "prop_fuel_barrel" || cls == "weapon_gascan" || cls == "weapon_fireworkcrate"
		|| mdl.find("gascan") != null || mdl.find("gas_can") != null || mdl.find("firework") != null || mdl.find("fuel_barrel") != null)
	{
		return "fire_blast";
	}
	if (cls == "weapon_propanetank" || cls == "weapon_oxygentank"
		|| mdl.find("propane") != null || mdl.find("oxygen") != null || mdl.find("explosive") != null)
	{
		return "blast";
	}
	return "";
};

::AAA_DmgHud.PushIndirectSource <- function(list, player, isBot, pos, maxAge)
{
	if (player == null && !isBot) return;
	if (list.len() >= 8) list.remove(0);
	list.append({ player = player, isBot = isBot, pos = pos, t = Time(), maxAge = maxAge });
};

::AAA_DmgHud.MatchIndirectSource <- function(list, victimPos, maxDist)
{
	local self = ::AAA_DmgHud;
	local now = Time();
	local bestRec = null;
	local bestDist = 999999.0;
	for (local i = list.len() - 1; i >= 0; i -= 1)
	{
		local rec = list[i];
		if ((now - rec.t) > rec.maxAge)
		{
			list.remove(i);
			continue;
		}
		if (maxDist > 0.0 && victimPos != null && rec.pos != null)
		{
			local d = (victimPos - rec.pos).Length();
			if (d <= maxDist && d < bestDist)
			{
				bestDist = d;
				bestRec = rec;
			}
		}
		else if (bestRec == null)
		{
			bestRec = rec;
		}
	}
	if (bestRec == null) return null;
	if (bestRec.isBot) return "BOT";
	if (self.IsHumanSurvivor(bestRec.player)) return bestRec.player;
	return null;
};

::AAA_DmgHud.ResolveEntityOwner <- function(entIdx, depth = 0)
{
	local self = ::AAA_DmgHud;
	if (entIdx == null || entIdx <= 0 || depth > 2) return null;
	local now = Time();
	if (entIdx in self._propOwners)
	{
		local prec = self._propOwners[entIdx];
		if ((now - prec.t) <= 65.0)
		{
			if (prec.isBot) return "BOT";
			if (self.IsHumanSurvivor(prec.player)) return prec.player;
		}
	}
	local ent = EntIndexToHScript(entIdx);
	if (ent == null || !ent.IsValid()) return null;
	if (ent.IsPlayer())
	{
		if (self.IsHumanSurvivor(ent)) return ent;
		if (ent.IsSurvivor()) return "BOT";
		return null;
	}
	local props = ["m_hThrower", "m_hAttacker", "m_hBreaker", "m_hPhysicsAttacker", "m_hOwnerEntity", "m_hPlayerOwner", "m_hOwner", "m_hLastAttacker", "m_hActivator", "m_hKiller"];
	foreach (pName in props)
	{
		local cand = null;
		try { cand = NetProps.GetPropEntity(ent, pName); } catch (e1) {}
		if (cand == null || !cand.IsValid() || cand == ent) continue;
		if (self.IsHumanSurvivor(cand)) return cand;
		if (self.IsAnySurvivor(cand)) return "BOT";
		local sub = self.ResolveEntityOwner(cand.GetEntityIndex(), depth + 1);
		if (sub != null) return sub;
	}
	local own = null;
	try { own = ent.GetOwnerEntity(); } catch (e2) {}
	if (own != null && own.IsValid() && own != ent)
	{
		if (self.IsHumanSurvivor(own)) return own;
		if (self.IsAnySurvivor(own)) return "BOT";
		local sub2 = self.ResolveEntityOwner(own.GetEntityIndex(), depth + 1);
		if (sub2 != null) return sub2;
	}
	return null;
};

::AAA_DmgHud.RememberTargetAttacker <- function(entIdx, attacker, isFire = false)
{
	local self = ::AAA_DmgHud;
	if (entIdx <= 0 || !self.IsAnySurvivor(attacker)) return;
	if (self._bossLastAttacker.len() > 128) self._bossLastAttacker = {};
	self._bossLastAttacker[entIdx] <- { attacker = attacker, isBot = !self.IsHumanSurvivor(attacker), t = Time(), fire = isFire };
};

::AAA_DmgHud.RegisterPropOwner <- function(entIdx, ent, kind, rawPlayer)
{
	local self = ::AAA_DmgHud;
	if (entIdx <= 0 || kind == "") return;
	local pos = (ent != null && ent.IsValid()) ? ent.GetOrigin() : null;
	local owner = null;
	local isBot = false;
	if (self.IsHumanSurvivor(rawPlayer))
	{
		owner = rawPlayer;
	}
	else if (self.IsAnySurvivor(rawPlayer))
	{
		owner = rawPlayer;
		isBot = true;
	}
	else
	{
		local res = self.ResolveEntityOwner(entIdx, 0);
		if (res == "BOT") { isBot = true; }
		else if (self.IsHumanSurvivor(res)) { owner = res; }
		else
		{
			// Chain-reaction explosive prop triggered by nearby blast or fire
			local chain = self.MatchIndirectSource(self._recentBlastSources, pos, 540.0);
			if (chain == null) chain = self.MatchIndirectSource(self._recentFireSources, pos, 540.0);
			if (chain == "BOT") { isBot = true; }
			else if (self.IsHumanSurvivor(chain)) { owner = chain; }
		}
	}
	if (owner == null && !isBot) return;
	if (self._propOwners.len() > 64) self._propOwners = {};
	self._propOwners[entIdx] <- { player = owner, isBot = isBot, pos = pos, t = Time(), kind = kind };
	self.PushIndirectSource(self._recentBlastSources, owner, isBot, pos, 8.0);
	if (kind == "fire_blast")
	{
		self.PushIndirectSource(self._recentFireSources, owner, isBot, pos, 65.0);
	}
};

::AAA_DmgHud.ResolveIndirectKillAttacker <- function(rawAttacker, victimEnt, victimIdx, rawAtkEntIdx = 0, dmgType = 0, weapon = "", isBlast = false, isFire = false, isBoss = false)
{
	local self = ::AAA_DmgHud;
	if (self.IsHumanSurvivor(rawAttacker)) return rawAttacker;
	// Never steal a real killing blow landed by a Survivor Bot
	if (self.IsAnySurvivor(rawAttacker)) return null;

	if (rawAtkEntIdx > 0)
	{
		local r0 = self.ResolveEntityOwner(rawAtkEntIdx, 0);
		if (r0 == "BOT") return null;
		if (self.IsHumanSurvivor(r0)) return r0;
	}

	local now = Time();
	if (victimIdx > 0 && (victimIdx in self._killedMeta))
	{
		local km = self._killedMeta[victimIdx];
		if ((now - km.t) <= 0.25)
		{
			dmgType = dmgType | km.bits;
			if ((km.bits & 0x40) != 0) isBlast = true;
			if (self.IsFireDotDamage(km.bits, weapon)) isFire = true;
			local r1 = self.ResolveEntityOwner(km.atk, 0);
			if (r1 == "BOT") return null;
			if (self.IsHumanSurvivor(r1)) return r1;
			local r2 = self.ResolveEntityOwner(km.inf, 0);
			if (r2 == "BOT") return null;
			if (self.IsHumanSurvivor(r2)) return r2;
		}
	}

	if (victimIdx > 0 && (victimIdx in self._bossLastAttacker))
	{
		local rec = self._bossLastAttacker[victimIdx];
		local maxAge = (isBoss || rec.fire) ? 65.0 : 12.0;
		if ((now - rec.t) <= maxAge)
		{
			if (rec.isBot) return null;
			if (self.IsHumanSurvivor(rec.attacker)) return rec.attacker;
		}
	}

	// Inspect attached entityflame owner/attacker NetProps
	local flame = null;
	if (victimEnt != null && victimEnt.IsValid())
	{
		try { flame = NetProps.GetPropEntity(victimEnt, "m_hEffectEntity"); } catch (e1) {}
		if (flame != null && flame.IsValid())
		{
			isFire = true;
			local rf = self.ResolveEntityOwner(flame.GetEntityIndex(), 0);
			if (rf == "BOT") return null;
			if (self.IsHumanSurvivor(rf)) return rf;
		}
		if (!isFire)
		{
			try { if ((NetProps.GetPropInt(victimEnt, "m_fFlags") & 0x08000000) != 0) isFire = true; } catch (e2) {}
		}
	}

	local vPos = (victimEnt != null && victimEnt.IsValid()) ? victimEnt.GetOrigin() : null;
	if (isBlast || ((dmgType & 0x40) != 0))
	{
		local rb = self.MatchIndirectSource(self._recentBlastSources, vPos, 680.0);
		if (rb == "BOT") return null;
		if (self.IsHumanSurvivor(rb)) return rb;
	}
	if (isFire || self.IsFireDotDamage(dmgType, weapon))
	{
		local rf2 = self.MatchIndirectSource(self._recentFireSources, vPos, isBoss ? 0.0 : 900.0);
		if (rf2 == "BOT") return null;
		if (self.IsHumanSurvivor(rf2)) return rf2;
	}
	return null;
};

::AAA_DmgHud.OnGameEvent_break_prop <- function(params)
{
	local self = ::AAA_DmgHud;
	local entIdx = ("entindex" in params) ? params.entindex : -1;
	if (entIdx <= 0) return;
	local ent = EntIndexToHScript(entIdx);
	local kind = self.ClassifyExplosiveProp(ent);
	if (kind == "") return;
	local p = ("userid" in params && params.userid != null && params.userid > 0) ? GetPlayerFromUserID(params.userid) : null;
	self.RegisterPropOwner(entIdx, ent, kind, p);
};

::AAA_DmgHud.OnGameEvent_break_breakable <- function(params)
{
	::AAA_DmgHud.OnGameEvent_break_prop(params);
};

::AAA_DmgHud.OnGameEvent_weapon_fire <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("weapon" in params) || !("userid" in params)) return;
	local w = params.weapon;
	if (w != "pipe_bomb" && w != "molotov" && w != "grenade_launcher") return;
	local p = GetPlayerFromUserID(params.userid);
	if (!self.IsAnySurvivor(p)) return;
	local isBot = !self.IsHumanSurvivor(p);
	local pos = p.GetOrigin();
	if (w == "molotov")
	{
		self.PushIndirectSource(self._recentFireSources, p, isBot, pos, 65.0);
	}
	else if (w == "pipe_bomb")
	{
		self.PushIndirectSource(self._recentBlastSources, p, isBot, null, 12.0);
	}
	else if (w == "grenade_launcher")
	{
		self.PushIndirectSource(self._recentBlastSources, p, isBot, null, 6.0);
	}
};

::AAA_DmgHud.OnGameEvent_molotov_thrown <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("userid" in params)) return;
	local p = GetPlayerFromUserID(params.userid);
	if (!self.IsAnySurvivor(p)) return;
	self.PushIndirectSource(self._recentFireSources, p, !self.IsHumanSurvivor(p), p.GetOrigin(), 65.0);
};

::AAA_DmgHud.OnGameEvent_hegrenade_detonate <- function(params)
{
	local self = ::AAA_DmgHud;
	local detPos = ("x" in params && "y" in params && "z" in params) ? Vector(params.x, params.y, params.z) : null;
	local p = ("userid" in params && params.userid != null && params.userid > 0) ? GetPlayerFromUserID(params.userid) : null;
	local owner = null;
	local isBot = false;
	if (self.IsHumanSurvivor(p))
	{
		owner = p;
	}
	else if (self.IsAnySurvivor(p))
	{
		owner = p;
		isBot = true;
	}
	else if (detPos != null)
	{
		local chain = self.MatchIndirectSource(self._recentBlastSources, detPos, 540.0);
		if (chain == null) chain = self.MatchIndirectSource(self._recentFireSources, detPos, 540.0);
		if (chain == "BOT") { isBot = true; }
		else if (self.IsHumanSurvivor(chain)) { owner = chain; }
	}
	if (owner == null && !isBot) return;
	self.PushIndirectSource(self._recentBlastSources, owner, isBot, detPos, 6.0);
	if (detPos != null)
	{
		local isFireDet = (Entities.FindByClassnameWithin(null, "prop_fuel_barrel", detPos, 96.0) != null)
			|| (Entities.FindByClassnameWithin(null, "molotov_projectile", detPos, 96.0) != null)
			|| (Entities.FindByClassnameWithin(null, "inferno", detPos, 160.0) != null);
		if (isFireDet)
		{
			self.PushIndirectSource(self._recentFireSources, owner, isBot, detPos, 65.0);
		}
	}
};

::AAA_DmgHud.OnGameEvent_witch_harasser_set <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("userid" in params) || !("witchid" in params)) return;
	local p = GetPlayerFromUserID(params.userid);
	local wIdx = params.witchid;
	if (wIdx > 0 && self.IsAnySurvivor(p))
	{
		self._hasWitchCached = true;
		self._witchScanTime = Time();
		self.RememberTargetAttacker(wIdx, p, false);
	}
};

::AAA_DmgHud.MarkKillCredited <- function(eid)
{
	local self = ::AAA_DmgHud;
	if (eid <= 0) return;
	if (self._creditedKills.len() > 128) self._creditedKills = {};
	self._creditedKills[eid] <- Time();
};

::AAA_DmgHud.IsKillCredited <- function(eid, now)
{
	local self = ::AAA_DmgHud;
	return (eid > 0 && (eid in self._creditedKills) && (now - self._creditedKills[eid]) < 5.0);
};

::AAA_DmgHud.OnGameEvent_entity_killed <- function(params)
{
	local self = ::AAA_DmgHud;
	local kIdx = ("entindex_killed" in params) ? params.entindex_killed : -1;
	if (kIdx <= 0) return;
	local atkIdx = ("entindex_attacker" in params) ? params.entindex_attacker : 0;
	local infIdx = ("entindex_inflictor" in params) ? params.entindex_inflictor : 0;
	local bits = ("damagebits" in params) ? params.damagebits : 0;
	local killedEnt = EntIndexToHScript(kIdx);
	if (killedEnt == null || !killedEnt.IsValid()) return;

	// 1) Explosive/fire prop destroyed (handles direct shots & chain-reaction explosions)
	local propKind = self.ClassifyExplosiveProp(killedEnt);
	if (propKind != "")
	{
		local pOwner = (atkIdx > 0) ? EntIndexToHScript(atkIdx) : null;
		self.RegisterPropOwner(kIdx, killedEnt, propKind, pOwner);
		return;
	}

	local cls = "";
	try { cls = killedEnt.GetClassname(); } catch (e1) {}
	local isPlayerVictim = killedEnt.IsPlayer();
	if (isPlayerVictim && killedEnt.IsSurvivor()) return;
	if (!isPlayerVictim && cls != "infected" && cls != "witch") return;

	local now = Time();
	if (self._killedMeta.len() > 128) self._killedMeta = {};
	self._killedMeta[kIdx] <- { atk = atkIdx, inf = infIdx, bits = bits, t = now };

	// 2) Fallback credit ONLY for non-player killers (props / explosions / flames) when
	//    entity_killed fires AFTER infected_death / player_death / witch_killed missed it
	local atkEnt = (atkIdx > 0) ? EntIndexToHScript(atkIdx) : null;
	if (atkEnt != null && atkEnt.IsValid() && atkEnt.IsPlayer()) return;
	if (self.IsKillCredited(kIdx, now)) return;
	if ((kIdx in self._killedBosses) && (now - self._killedBosses[kIdx]) < 5.0) return;

	local isWitch = (cls == "witch");
	local isTank = (isPlayerVictim && killedEnt.GetZombieType() == 8);
	local isBoss = (isWitch || isTank);
	local isBlast = ((bits & 0x40) != 0);
	local isFire = self.IsFireDotDamage(bits, "");
	local attacker = self.ResolveIndirectKillAttacker(null, killedEnt, kIdx, atkIdx, bits, "", isBlast, isFire, isBoss);
	if (!self.IsHumanSurvivor(attacker)) return;

	if (isBoss)
	{
		self.RecordBossKill(attacker, killedEnt, kIdx, false, isWitch, true);
		return;
	}
	self.MarkKillCredited(kIdx);
	local st = self.GetPlayerState(attacker);
	self.PreparePendingTick(attacker, st, now);
	if (kIdx in self._bossLastAttacker) delete self._bossLastAttacker[kIdx];
	if (self.CFG.enabled)
	{
		local pos = self.GetEntityWorldAnchor(killedEnt);
		if (pos != null && st.pendingTargetPos == null) st.pendingTargetPos = pos;
		if (st.pendingTargetKey == 0) st.pendingTargetKey = kIdx;
	}
	if (isPlayerVictim)
	{
		st.kills += 1;
		st.siKills += 1;
		st.pendingSiKills += 1;
		st.pendingSpecial = true;
		st.pendingShowHp = true;
		st.pendingTargetDead = true;
		self.ScheduleFlush(attacker, st);
		local rt = getroottable();
		if ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
		{
			try { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.SI_KILL, false, true); } catch (eHmK) {}
		}
	}
	else
	{
		st.kills += 1;
		st.ciKills += 1;
		st.pendingCiKills += 1;
		self.ScheduleFlush(attacker, st);
	}
};

::AAA_DmgHud.OnGameEvent_infected_hurt <- function(params)
{
	local self = ::AAA_DmgHud;
	local dmgType = ("type" in params) ? params.type : 0;
	local weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
	local isFireDot = self.IsFireDotDamage(dmgType, weapon);
	local entIdx = ("entityid" in params) ? params.entityid : -1;
	local rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
	local attacker = rawAtk;
	local ent = null;
	local isWitch = false;
	if (self.IsAnySurvivor(rawAtk))
	{
		if (!isFireDot || self.HasLiveWitch())
		{
			ent = (entIdx > 0) ? EntIndexToHScript(entIdx) : null;
			isWitch = (ent != null && ent.IsValid() && ent.GetClassname() == "witch");
			if (isWitch)
			{
				self._hasWitchCached = true;
				self._witchScanTime = Time();
			}
		}
		if ((isWitch || isFireDot) && entIdx > 0)
		{
			self.RememberTargetAttacker(entIdx, rawAtk, isFireDot);
		}
		if (!self.IsHumanSurvivor(rawAtk)) return;
	}
	else
	{
		local isBlast = ((dmgType & 0x40) != 0);
		if (!isBlast && !(isFireDot && self.HasLiveWitch())) return;
		ent = (entIdx > 0) ? EntIndexToHScript(entIdx) : null;
		isWitch = (ent != null && ent.IsValid() && ent.GetClassname() == "witch");
		if (!isBlast && !isWitch) return;
		local atkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
		attacker = self.ResolveIndirectKillAttacker(null, ent, entIdx, atkEntIdx, dmgType, weapon, isBlast, isFireDot, isWitch);
		if (!self.IsHumanSurvivor(attacker)) return;
		if (isWitch)
		{
			self._hasWitchCached = true;
			self._witchScanTime = Time();
			self.RememberTargetAttacker(entIdx, attacker, isFireDot);
		}
	}
	if (self.CFG.ignore_fire_dot && isFireDot) return;
	if (self.CFG.ignore_shove && self.IsShoveDamage(attacker, dmgType)) return;

	local amt = ("amount" in params) ? params.amount : 0;
	if (amt <= 0) return;

	local st = self.GetPlayerState(attacker);
	if (isFireDot)
	{
		st.totalDmg += amt;
		if (self.CFG.enabled && isWitch)
		{
			self.QueueFireDot(attacker, ent, entIdx, amt);
		}
		return;
	}

	local hg = ("hitgroup" in params) ? params.hitgroup : 0;
	local isHs = (hg == 1) && self.CanHeadshotDamage(dmgType, weapon, amt);

	// Common Infected headshots skip z_non_head_damage_factor and emit un-multiplied bullet damage
	// before instant-kill decapitation (e.g. Pistol reports 36 instead of 4x headshot 144).
	// Witch does not take 4x headshot scaling in L4D2 (her non-head shots only take difficulty scaling).
	if (!isWitch && isHs && ((dmgType & 0x20000002) != 0))
	{
		amt = amt * 4;
	}

	if (isHs && entIdx > 0)
	{
		if (st.hsVictims.len() > 256) st.hsVictims = {};
		st.hsVictims[entIdx] <- true;
	}
	else if (entIdx > 0 && (entIdx in st.hsVictims))
	{
		delete st.hsVictims[entIdx];
	}
	st.totalDmg += amt;
	if (!self.IsHumanSurvivor(rawAtk))
	{
		local rt = getroottable();
		if ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
		{
			try { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.BODY, false, false); } catch (eHmI) {}
		}
	}
	if (!self.CFG.enabled) return;

	self.PreparePendingTick(attacker, st, Time(), entIdx, (dmgType & 0x20200040) != 0);
	if (entIdx > 0) st.pendingTargetKey = entIdx;

	if ((st.pendingTargetPos == null || isHs) && ent != null && ent.IsValid())
	{
		local pos = self.GetEntityWorldAnchor(ent);
		if (pos != null) st.pendingTargetPos = pos;
	}

	st.pendingDmg += amt;
	if (isHs) st.pendingHs = true;

	if (isWitch)
	{
		st.pendingSpecial = true;
		st.pendingShowHp = true;
		st.pendingTarget = ent;
	}

	self.ScheduleFlush(attacker, st);
};

::AAA_DmgHud.OnGameEvent_player_hurt <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("userid" in params)) return;
	local victim = GetPlayerFromUserID(params.userid);
	if (victim == null || !victim.IsValid() || victim.IsSurvivor()) return;
	if (victim.GetZombieType() == 8 && victim.IsIncapacitated()) return;

	local dmgType = ("type" in params) ? params.type : 0;
	local weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
	local isFireDot = self.IsFireDotDamage(dmgType, weapon);
	local vIdx = victim.GetEntityIndex();
	local rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
	if (self.IsAnySurvivor(rawAtk))
	{
		self.RememberTargetAttacker(vIdx, rawAtk, isFireDot);
	}
	local rawAtkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
	local isBlast = ((dmgType & 0x40) != 0);
	local isTank = (victim.GetZombieType() == 8);
	local attacker = self.IsHumanSurvivor(rawAtk)
		? rawAtk
		: self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, rawAtkEntIdx, dmgType, weapon, isBlast, isFireDot, isTank);
	if (!self.IsHumanSurvivor(attacker) || victim == attacker) return;
	if (!self.IsAnySurvivor(rawAtk)) self.RememberTargetAttacker(vIdx, attacker, isFireDot);
	if (self.CFG.ignore_fire_dot && isFireDot) return;
	if (self.CFG.ignore_shove && self.IsShoveDamage(attacker, dmgType)) return;

	local amt = ("dmg_health" in params) ? params.dmg_health : 0;
	if (amt <= 0) return;

	local st = self.GetPlayerState(attacker);
	if (isFireDot)
	{
		st.totalDmg += amt;
		if (self.CFG.enabled) self.QueueFireDot(attacker, victim, vIdx, amt);
		return;
	}

	local hg = ("hitgroup" in params) ? params.hitgroup : 0;
	local isHs = (hg == 1) && self.CanHeadshotDamage(dmgType, weapon, amt);
	if (isHs)
	{
		if (st.hsVictims.len() > 256) st.hsVictims = {};
		st.hsVictims[vIdx] <- true;
	}
	else if (vIdx in st.hsVictims)
	{
		delete st.hsVictims[vIdx];
	}
	st.totalDmg += amt;
	if (!self.IsHumanSurvivor(rawAtk))
	{
		local rt = getroottable();
		if ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
		{
			try { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.BODY, false, false); } catch (eHmI) {}
		}
	}
	if (!self.CFG.enabled) return;

	self.PreparePendingTick(attacker, st, Time(), vIdx, (dmgType & 0x20200040) != 0);
	local pos = self.GetEntityWorldAnchor(victim);
	if (pos != null) st.pendingTargetPos = pos;

	st.pendingDmg += amt;
	st.pendingSpecial = true;
	st.pendingShowHp = true;
	st.pendingTarget = victim;
	st.pendingTargetKey = vIdx;
	if (isHs) st.pendingHs = true;

	self.ScheduleFlush(attacker, st);
};

::AAA_DmgHud.TrackAnonInfDeath <- function(st, gender, isHs, now)
{
	if (gender != 2 && gender != 19 && gender != 0) return;
	if (!("anonInfDeaths" in st)) st.anonInfDeaths <- [];
	if (st.anonInfDeaths.len() >= 8) st.anonInfDeaths.remove(0);
	st.anonInfDeaths.append({ t = now, g = gender, hs = isHs });
};

::AAA_DmgHud.ConsumeWitchPreCredit <- function(st, now)
{
	if (!("witchPreCredit" in st)) return false;
	local arr = st.witchPreCredit;
	for (local i = arr.len() - 1; i >= 0; i -= 1)
	{
		local t = arr[i];
		if ((now - t) < 0.002)
		{
			arr.remove(i);
			return true;
		}
		if ((now - t) > 0.5) arr.remove(i);
	}
	return false;
};

::AAA_DmgHud.RefundWitchCommonDeath <- function(st, now)
{
	if (!("anonInfDeaths" in st)) return null;
	local arr = st.anonInfDeaths;
	for (local i = arr.len() - 1; i >= 0; i -= 1)
	{
		local entry = arr[i];
		if ((now - entry.t) < 0.002)
		{
			arr.remove(i);
			if (st.kills > 0) st.kills -= 1;
			if (st.ciKills > 0) st.ciKills -= 1;
			if (st.pendingCiKills > 0) st.pendingCiKills -= 1;
			if (entry.hs && st.hs > 0) st.hs -= 1;
			return entry;
		}
		if ((now - entry.t) > 0.5) arr.remove(i);
	}
	return null;
};

::AAA_DmgHud.OnGameEvent_infected_death <- function(params)
{
	local self = ::AAA_DmgHud;
	local now = Time();
	local eid = ("infected_id" in params) ? params.infected_id : (("entityid" in params) ? params.entityid : -1);
	if (eid > 0 && (eid in self._killedBosses) && (now - self._killedBosses[eid]) < 5.0) return;
	if (self.IsKillCredited(eid, now)) return;
	local ent = (eid > 0) ? EntIndexToHScript(eid) : null;
	if (ent != null && ent.IsValid() && ent.GetClassname() == "witch") return;

	local rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
	local attacker = rawAtk;
	if (!self.IsHumanSurvivor(rawAtk))
	{
		if (self.IsAnySurvivor(rawAtk))
		{
			self.MarkKillCredited(eid);
			return;
		}
		// Never run indirect fallback on anonymous eid<=0 infected_death (emitted by Witch before witch_killed)
		if (eid <= 0) return;
		local isBlast = ("blast" in params) && (params.blast == true || params.blast == 1);
		attacker = self.ResolveIndirectKillAttacker(null, ent, eid, 0, isBlast ? 0x40 : 0, "", isBlast, false, false);
		if (!self.IsHumanSurvivor(attacker)) return;
	}

	local st = self.GetPlayerState(attacker);
	// server.dll Witch::Event_Killed calls Infected::Event_Killed (emitting infected_death with infected_id=0 and gender=2/19) before witch_killed
	local gender = ("gender" in params) ? params.gender : 0;
	if (eid <= 0 && (gender == 2 || gender == 19 || gender == 0) && self.ConsumeWitchPreCredit(st, now)) return;
	self.MarkKillCredited(eid);
	self.PreparePendingTick(attacker, st, now);
	if (eid > 0 && (eid in self._bossLastAttacker)) delete self._bossLastAttacker[eid];
	if (self.CFG.enabled)
	{
		if (eid > 0 && st.pendingTargetKey == 0) st.pendingTargetKey = eid;
		if (eid > 0 && st.pendingTargetPos == null)
		{
			local pos = self.GetEntityWorldAnchor(ent);
			if (pos != null) st.pendingTargetPos = pos;
		}
	}

	local isHs = ("headshot" in params) && (params.headshot == true || params.headshot == 1);
	if (!isHs && eid > 0 && (eid in st.hsVictims))
	{
		isHs = true;
	}
	if (eid > 0 && (eid in st.hsVictims))
	{
		delete st.hsVictims[eid];
	}
	if (st.hsVictims.len() > 256)
	{
		st.hsVictims = {};
	}

	st.kills += 1;
	st.ciKills += 1;
	if (isHs) st.hs += 1;
	st.pendingCiKills += 1;
	if (eid <= 0) self.TrackAnonInfDeath(st, gender, isHs, now);
	self.ScheduleFlush(attacker, st);
};

::AAA_DmgHud.RecordBossKill <- function(attacker, victimEnt, vIdx, isHs, isWitch = false, triggerHmFallback = false)
{
	local self = ::AAA_DmgHud;
	local st = self.GetPlayerState(attacker);
	local now = Time();
	self.PreparePendingTick(attacker, st, now);
	local isWitchKill = isWitch || (victimEnt != null && victimEnt.IsValid() && victimEnt.GetClassname() == "witch");
	local pos = (victimEnt != null && victimEnt.IsValid()) ? self.GetEntityWorldAnchor(victimEnt) : null;
	if (pos != null) st.pendingTargetPos = pos;
	if (vIdx > 0 && !isHs && (vIdx in st.hsVictims)) isHs = true;
	if (vIdx > 0 && (vIdx in st.hsVictims)) delete st.hsVictims[vIdx];
	if (vIdx > 0 && (vIdx in self._maxHpCache)) delete self._maxHpCache[vIdx];
	if (vIdx > 0 && (vIdx in self._bossLastAttacker)) delete self._bossLastAttacker[vIdx];

	// Deduplicate Tank (player_incapacitated + player_death) and Witch (witch_killed + player_death)
	// across arbitrary event ordering or adjacent server frames so Boss kills NEVER double-count.
	if (vIdx > 0 && (vIdx in self._killedBosses) && (now - self._killedBosses[vIdx]) < 5.0)
	{
		if (isHs && !(vIdx in self._killedBossHs))
		{
			self._killedBossHs[vIdx] <- true;
			st.hs += 1;
		}
		if (!st.pendingSpecial)
		{
			st.pendingShowHp = true;
			st.pendingTargetDead = true;
			st.pendingTargetKey = vIdx;
			self.ScheduleFlush(attacker, st);
		}
		return;
	}
	if (vIdx <= 0 && (now - self._lastAnonBossTime) < 0.15)
	{
		return;
	}

	if (self._killedBosses.len() > 64)
	{
		self._killedBosses = {};
		self._killedBossHs = {};
	}
	self._lastAnonBossTime = now;
	if (vIdx > 0)
	{
		self._killedBosses[vIdx] <- now;
		if (isHs) self._killedBossHs[vIdx] <- true;
	}

	if (isWitchKill)
	{
		local refunded = self.RefundWitchCommonDeath(st, now);
		if (refunded != null)
		{
			if (refunded.hs) isHs = true;
		}
		else
		{
			if (!("witchPreCredit" in st)) st.witchPreCredit <- [];
			if (st.witchPreCredit.len() >= 8) st.witchPreCredit.remove(0);
			st.witchPreCredit.append(now);
		}
	}

	st.kills += 1;
	st.hiKills += 1;
	if (isHs) st.hs += 1;
	st.pendingHiKills += 1;
	st.pendingSpecial = true;
	st.pendingShowHp = true;
	st.pendingTargetDead = true;
	if (vIdx > 0) st.pendingTargetKey = vIdx;
	self.ScheduleFlush(attacker, st);
	if (triggerHmFallback)
	{
		local rt = getroottable();
		if ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
		{
			try { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.SI_KILL, isHs, true); } catch (eHm) {}
		}
	}
};

::AAA_DmgHud.OnGameEvent_player_incapacitated <- function(params)
{
	// Tank death in L4D2 fires player_incapacitated right before cleanup
	local self = ::AAA_DmgHud;
	if (!("userid" in params)) return;
	local victim = GetPlayerFromUserID(params.userid);
	if (victim == null || !victim.IsValid() || victim.GetZombieType() != 8) return;

	local vIdx = victim.GetEntityIndex();
	local weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
	local dmgType = ("type" in params) ? params.type : 0;
	local rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
	local rawAtkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
	local attacker = self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, rawAtkEntIdx, dmgType, weapon, (dmgType & 0x40) != 0, self.IsFireDotDamage(dmgType, weapon), true);
	if (!self.IsHumanSurvivor(attacker)) return;

	local st = self.GetPlayerState(attacker);
	local canHs = self.CanHeadshotDamage(dmgType, weapon, 1);
	local isHs = canHs && ((NetProps.GetPropInt(victim, "m_LastHitGroup") == 1) || (vIdx in st.hsVictims));
	self.RecordBossKill(attacker, victim, vIdx, isHs, false, !self.IsHumanSurvivor(rawAtk));
};

::AAA_DmgHud.OnGameEvent_player_death <- function(params)
{
	local self = ::AAA_DmgHud;
	local now = Time();
	local rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
	local rawAtkEntIdx = ("attackerentid" in params && params.attackerentid != null) ? params.attackerentid : 0;
	local weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
	local dmgType = ("type" in params) ? params.type : 0;
	local isBlast = ((dmgType & 0x40) != 0);
	local isFire = self.IsFireDotDamage(dmgType, weapon);
	local canHs = self.CanHeadshotDamage(dmgType, weapon, 1);
	local isHs = canHs && ("headshot" in params) && (params.headshot == true || params.headshot == 1);
	if ("userid" in params && params.userid != null && params.userid > 0)
	{
		local victim = GetPlayerFromUserID(params.userid);
		if (victim == null || !victim.IsValid() || victim.IsSurvivor()) return;
		local vIdx = victim.GetEntityIndex();
		local isTank = (victim.GetZombieType() == 8);
		if (!isTank && self.IsKillCredited(vIdx, now)) return;
		local attacker = self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, rawAtkEntIdx, dmgType, weapon, isBlast, isFire, isTank);
		if (!self.IsHumanSurvivor(attacker) || victim == attacker)
		{
			if (!isTank && self.IsAnySurvivor(rawAtk)) self.MarkKillCredited(vIdx);
			return;
		}
		if (isTank)
		{
			if (!isHs && canHs) isHs = (NetProps.GetPropInt(victim, "m_LastHitGroup") == 1);
			self.RecordBossKill(attacker, victim, vIdx, isHs, false, !self.IsHumanSurvivor(rawAtk));
			return;
		}

		self.MarkKillCredited(vIdx);
		local st = self.GetPlayerState(attacker);
		self.PreparePendingTick(attacker, st, now);
		local pos = self.GetEntityWorldAnchor(victim);
		if (pos != null) st.pendingTargetPos = pos;
		if (!isHs && canHs && vIdx > 0 && (vIdx in st.hsVictims)) isHs = true;
		if (vIdx > 0 && (vIdx in st.hsVictims)) delete st.hsVictims[vIdx];
		if (vIdx > 0 && (vIdx in self._maxHpCache)) delete self._maxHpCache[vIdx];
		if (vIdx > 0 && (vIdx in self._bossLastAttacker)) delete self._bossLastAttacker[vIdx];

		st.kills += 1;
		st.siKills += 1;
		if (isHs) st.hs += 1;
		st.pendingSiKills += 1;
		st.pendingSpecial = true;
		st.pendingShowHp = true;
		st.pendingTargetDead = true;
		if (vIdx > 0) st.pendingTargetKey = vIdx;
		self.ScheduleFlush(attacker, st);
		if (!self.IsHumanSurvivor(rawAtk))
		{
			local rt = getroottable();
			if ("AAA_Hitmarker" in rt && "CFG" in rt.AAA_Hitmarker && rt.AAA_Hitmarker.CFG.enabled && "QueueTrigger" in rt.AAA_Hitmarker)
			{
				try { rt.AAA_Hitmarker.QueueTrigger(attacker, rt.AAA_Hitmarker.TIERS.SI_KILL, isHs, true); } catch (eHm2) {}
			}
		}
	}
	else if ("entityid" in params)
	{
		local wIdx = params.entityid;
		local went = (wIdx > 0) ? EntIndexToHScript(wIdx) : null;
		if (went == null || !went.IsValid() || went.GetClassname() != "witch") return;
		local attacker = self.ResolveIndirectKillAttacker(rawAtk, went, wIdx, rawAtkEntIdx, dmgType, weapon, isBlast, isFire, true);
		if (!self.IsHumanSurvivor(attacker)) return;
		self.RecordBossKill(attacker, went, wIdx, isHs, true, !self.IsHumanSurvivor(rawAtk));
	}
};

::AAA_DmgHud.OnGameEvent_tank_killed <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("userid" in params)) return;
	local victim = GetPlayerFromUserID(params.userid);
	if (victim == null || !victim.IsValid() || victim.GetZombieType() != 8) return;
	local vIdx = victim.GetEntityIndex();
	local rawAtk = ("attacker" in params && params.attacker != null && params.attacker > 0) ? GetPlayerFromUserID(params.attacker) : null;
	local attacker = self.ResolveIndirectKillAttacker(rawAtk, victim, vIdx, 0, 0, "", false, false, true);
	if (!self.IsHumanSurvivor(attacker)) return;
	self.RecordBossKill(attacker, victim, vIdx, false, false, !self.IsHumanSurvivor(rawAtk));
};

::AAA_DmgHud.OnGameEvent_witch_spawn <- function(params)
{
	local self = ::AAA_DmgHud;
	self._hasWitchCached = true;
	self._witchScanTime = Time();
};

::AAA_DmgHud.OnGameEvent_witch_killed <- function(params)
{
	local self = ::AAA_DmgHud;
	local wIdx = ("witchid" in params) ? params.witchid : -1;
	local went = (wIdx > 0) ? EntIndexToHScript(wIdx) : null;
	local rawAtk = ("userid" in params && params.userid != null && params.userid > 0) ? GetPlayerFromUserID(params.userid) : null;
	local attacker = self.ResolveIndirectKillAttacker(rawAtk, went, wIdx, 0, 0, "", false, false, true);
	if (!self.IsHumanSurvivor(attacker)) return;
	local oneShot = ("oneshot" in params) && (params.oneshot == true || params.oneshot == 1);
	self.RecordBossKill(attacker, went, wIdx, oneShot, true, !self.IsHumanSurvivor(rawAtk));
};

::AAA_DmgHud.OnGameEvent_map_transition <- function(params)
{
	local self = ::AAA_DmgHud;
	self.SaveCampaignState(1);
	if ((self.CFG.enabled || self.CFG.hud_enabled) && self.CFG.round_report)
	{
		self.PrintStatsSummary(null, "[过关结算]", "[Chapter Stats]");
	}
};

::AAA_DmgHud.OnGameEvent_mission_lost <- function(params)
{
	local self = ::AAA_DmgHud;
	self._chapterEntryStats = {};
	self.SaveCampaignState(0);
};

::AAA_DmgHud.OnGameEvent_finale_vehicle_leaving <- function(params)
{
	local self = ::AAA_DmgHud;
	self._inFinaleEscape = true;
	if (self._hudSuppressed) self.UpdateScriptedHud(true);
	self.RestorePacked2IfDrifted(true);
	self.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.15);
	self.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.50);
	self.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 1.20);
	self.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 2.50);
};

::AAA_DmgHud.OnGameEvent_finale_win <- function(params)
{
	local self = ::AAA_DmgHud;
	self._inFinaleEscape = true;
	self._chapterEntryStats = {};
	self.SaveCampaignState(0);
	if (self._hudSuppressed) self.UpdateScriptedHud(true);
	self.RestorePacked2IfDrifted(true);
	self.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.20);
	self.ScheduleCode("::AAA_DmgHud.RestorePacked2IfDrifted(true);", 0.80);
	if ((self.CFG.enabled || self.CFG.hud_enabled) && self.CFG.round_report)
	{
		self.PrintStatsSummary(null, "[通关战绩]", "[Campaign Stats]");
	}
};

::AAA_DmgHud.DemoStep <- function(eid, stepIdx)
{
	local self = ::AAA_DmgHud;
	local p = EntIndexToHScript(eid);
	if (!self.IsHumanSurvivor(p)) return;
	local st = self.GetPlayerState(p);
	local basis = self.GetCameraBasis(p);
	local eyePos = p.EyePosition();
	local offsets = [-44.0, -22.0, 0.0, 22.0, 44.0];
	local pos = eyePos + basis.fwd * 155.0 + basis.right * offsets[stepIdx] - basis.up * 4.0;
	st.pendingTargetPos = pos;

	if (stepIdx == 0)
	{
		st.totalDmg += 36;
		st.pendingDmg = 36;
	}
	else if (stepIdx == 1)
	{
		st.totalDmg += 144;
		st.kills += 1;
		st.ciKills += 1;
		st.hs += 1;
		st.pendingDmg = 144;
		st.pendingHs = true;
		st.pendingCiKills = 1;
	}
	else if (stepIdx == 2)
	{
		st.totalDmg += 168;
		st.pendingDmg = 168;
		st.pendingSpecial = true;
		st.pendingTargetKey = 9001;
		st.pendingShowHp = true;
		st.pendingHpPct = 0.55;
	}
	else if (stepIdx == 3)
	{
		st.totalDmg += 180;
		st.kills += 1;
		st.siKills += 1;
		st.pendingDmg = 180;
		st.pendingSpecial = true;
		st.pendingTargetKey = 9001;
		st.pendingSiKills = 1;
		st.pendingShowHp = true;
		st.pendingTargetDead = true;
	}
	else
	{
		st.totalDmg += 320;
		st.kills += 1;
		st.hiKills += 1;
		st.pendingDmg = 320;
		st.pendingSpecial = true;
		st.pendingTargetKey = 9002;
		st.pendingHiKills = 1;
		st.pendingShowHp = true;
		st.pendingTargetDead = true;
	}
	self.FlushPlayer(eid);
};

::AAA_DmgHud.RunDemo <- function(player)
{
	local self = ::AAA_DmgHud;
	if (!self.IsHumanSurvivor(player)) return;
	self.EnsureWarmPool(16, 16);
	local eid = player.GetEntityIndex();
	self.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 0)", 0.05);
	self.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 1)", 0.40);
	self.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 2)", 0.75);
	self.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 3)", 1.10);
	self.ScheduleCode("::AAA_DmgHud.DemoStep(" + eid + ", 4)", 1.45);
};

::AAA_DmgHud.ResetPlayerStats <- function(p)
{
	local self = ::AAA_DmgHud;
	self.GetPlayerState(p);
	foreach (_, st in self._pStats)
	{
		st.kills = 0;
		st.ciKills = 0;
		st.siKills = 0;
		st.hiKills = 0;
		st.hs = 0;
		st.totalDmg = 0;
		st.comboCi = 0;
		st.comboSi = 0;
		st.comboHi = 0;
		st.lastCiKillTime = -99.0;
		st.lastSiKillTime = -99.0;
		st.lastHiKillTime = -99.0;
		st.hsVictims = {};
		st.anonInfDeaths = [];
		st.witchPreCredit = [];
	}
	self._killedBosses = {};
	self._killedBossHs = {};
	self._bossLastAttacker = {};
	self._propOwners = {};
	self._killedMeta = {};
	self._creditedKills = {};
	self._recentBlastSources = [];
	self._recentFireSources = [];
	self._chapterEntryStats = {};
	self.SaveCampaignState(0);
	if (self.CFG.hud_enabled && !self._autoYieldHud && !self._hudSuppressed)
	{
		self.SyncHudConVars(0, 0, 0, true);
	}
	self.UpdateScriptedHud(true);
};

::AAA_DmgHud.EnsureHitmarkerLoaded <- function()
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	if ("AAA_Hitmarker" in rt) return true;
	try
	{
		IncludeScript("aaa_hitmarker", rt);
	}
	catch (e) {}
	if ("AAA_Hitmarker" in rt)
	{
		self.ApplyHitmarkerPrefs();
		return true;
	}
	return false;
};

::AAA_DmgHud.NormalizeHudScale <- function(s)
{
	if (s == "720p" || s == "l") return "720p";
	if (s == "2k" || s == "s") return "2k";
	if (s == "4k" || s == "xs") return "4k";
	return "1080p";
};

::AAA_DmgHud.NormalizeHudStep <- function(v)
{
	if (v == 2 || v == 4 || v == 6 || v == 8 || v == 10 || v == 20) return v;
	return 6;
};

::AAA_DmgHud.NormalizeAudioVol <- function(v, fallback = 50)
{
	local iv = fallback;
	try { iv = v.tointeger(); } catch (e) { iv = fallback; }
	if (iv == 0 || iv == 25 || iv == 50 || iv == 75 || iv == 100) return iv;
	return fallback;
};

::AAA_DmgHud.NextAudioVol <- function(v, fallback = 50)
{
	local cur = ::AAA_DmgHud.NormalizeAudioVol(v, fallback);
	if (cur == 0) return 25;
	if (cur == 25) return 50;
	if (cur == 50) return 75;
	if (cur == 75) return 100;
	return 0;
};

::AAA_DmgHud.FormatVolLabel <- function(v, lang)
{
	local iv = ::AAA_DmgHud.NormalizeAudioVol(v, 50);
	if (iv <= 0) return (lang == "cn") ? "关(0%)" : "OFF(0%)";
	return format("%d%%", iv);
};

::AAA_DmgHud.GetPosLabel <- function(pos, lang)
{
	if (lang == "cn")
	{
		if (pos == "low") return "更靠下";
		if (pos == "top") return "顶部居中";
		if (pos == "tr") return "右上角";
		if (pos == "tl") return "左上角";
		return "中下";
	}
	if (pos == "low") return "Lower Bottom";
	if (pos == "top") return "Top Center";
	if (pos == "tr") return "Top Right";
	if (pos == "tl") return "Top Left";
	return "Bottom";
};

::AAA_DmgHud.GetOutlineLabel <- function(st, lang)
{
	if (lang == "cn")
	{
		if (st == "bold") return "粗描边";
		if (st == "none") return "无描边";
		return "轻描边";
	}
	if (st == "bold") return "Bold";
	if (st == "none") return "None";
	return "Light";
};

::AAA_DmgHud.GetSizeLabel <- function(bias, lang)
{
	if (lang == "cn")
	{
		if (bias < 0) return "小";
		if (bias > 0) return "大";
		return "中";
	}
	if (bias < 0) return "Small";
	if (bias > 0) return "Large";
	return "Medium";
};

::AAA_DmgHud.NormalizeHpRingMode <- function(mode)
{
	if (mode == "instant" || mode == "fast") return "instant";
	if (mode == "off" || mode == "none" || mode == "0") return "off";
	return "fade";
};

::AAA_DmgHud.GetHpRingLabel <- function(mode, lang)
{
	local m = ::AAA_DmgHud.NormalizeHpRingMode(mode);
	if (lang == "cn")
	{
		if (m == "instant") return "瞬消";
		if (m == "off") return "关";
		return "渐出";
	}
	if (m == "instant") return "Instant";
	if (m == "off") return "OFF";
	return "Fade";
};

::AAA_DmgHud.NormalizeDmgAnim <- function(mode)
{
	if (mode == "arc" || mode == "fountain") return "arc";
	return "apex";
};

::AAA_DmgHud.GetDmgAnimLabel <- function(mode, lang)
{
	local m = ::AAA_DmgHud.NormalizeDmgAnim(mode);
	if (lang == "cn")
	{
		if (m == "apex") return "累计混合";
		return "抛物线";
	}
	if (m == "apex") return "Hybrid";
	return "Fountain";
};

::AAA_DmgHud.NormalizeDmgAlpha <- function(val)
{
	local s = ("" + val).tolower();
	if (s == "100" || s == "full" || s == "opaque" || s == "1") return "100";
	if (s == "75" || s == "75%") return "75";
	if (s == "50" || s == "50%" || s == "half") return "50";
	return "auto";
};

::AAA_DmgHud.GetDmgAlphaLabel <- function(val, lang)
{
	local m = ::AAA_DmgHud.NormalizeDmgAlpha(val);
	if (m == "100") return "100%";
	if (m == "75") return "75%";
	if (m == "50") return "50%";
	return (lang == "cn") ? "自动(近淡)" : "Auto (Close)";
};

::AAA_DmgHud.GetDmgAlphaShortLabel <- function(val, lang)
{
	local m = ::AAA_DmgHud.NormalizeDmgAlpha(val);
	if (m == "auto") return (lang == "cn") ? "自动" : "Auto";
	return m + "%";
};

::AAA_DmgHud.NormalizeDmgSpeed <- function(val)
{
	local s = ("" + val).tolower();
	if (s == "fast" || s == "quick" || s == "high" || s == "1") return "fast";
	if (s == "slow" || s == "low" || s == "-1") return "slow";
	return "normal";
};

::AAA_DmgHud.GetDmgSpeedMult <- function(val = null)
{
	local m = ::AAA_DmgHud.NormalizeDmgSpeed((val == null) ? ::AAA_DmgHud.CFG.dmg_speed : val);
	if (m == "fast") return 1.35;
	if (m == "slow") return 0.72;
	return 1.0;
};

::AAA_DmgHud.GetDmgSpeedLabel <- function(val, lang)
{
	local m = ::AAA_DmgHud.NormalizeDmgSpeed(val);
	if (lang == "cn")
	{
		if (m == "fast") return "快";
		if (m == "slow") return "慢";
		return "标准";
	}
	if (m == "fast") return "Fast";
	if (m == "slow") return "Slow";
	return "Normal";
};

::AAA_DmgHud.GetDmgSpeedShortLabel <- function(val, lang)
{
	local m = ::AAA_DmgHud.NormalizeDmgSpeed(val);
	if (lang == "cn")
	{
		if (m == "fast") return "快";
		if (m == "slow") return "慢";
		return "标准";
	}
	if (m == "fast") return "Fast";
	if (m == "slow") return "Slow";
	return "Norm";
};

::AAA_DmgHud.NormalizePopupMode <- function(mode)
{
	if (mode == "dmg" || mode == "damage" || mode == "dmgonly" || mode == "damage_only" || mode == "noskull") return "dmg";
	if (mode == "kill" || mode == "skull") return mode;
	return "all";
};

::AAA_DmgHud.GetPopupModeLabel <- function(mode, lang)
{
	local m = ::AAA_DmgHud.NormalizePopupMode(mode);
	if (lang == "cn")
	{
		if (m == "dmg") return "仅伤害";
		if (m == "kill") return "仅击杀+1";
		if (m == "skull") return "纯骷髅";
		return "伤害+骷髅";
	}
	if (m == "dmg") return "Damage Only";
	if (m == "kill") return "Kill +1";
	if (m == "skull") return "Skulls Only";
	return "Dmg+Skulls";
};

::AAA_DmgHud.GetDmgTargetLabel <- function(lang = "cn")
{
	local self = ::AAA_DmgHud;
	local c = self.CFG.show_common_dmg;
	local s = self.CFG.show_si_dmg;
	if (lang == "cn")
	{
		if (c && s) return "全部";
		if (!c && s) return "仅特感/Boss";
		if (c && !s) return "仅普通感染者";
		return "全关";
	}
	if (c && s) return "All";
	if (!c && s) return "SI/Boss Only";
	if (c && !s) return "Common Only";
	return "None";
};

::AAA_DmgHud.ResolvePopupMenuName <- function(page, lang)
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	self.EnsureHitmarkerLoaded();
	local hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
	local tag = (lang == "cn") ? "CN" : "EN";
	if (page == "main" || page == "0")
	{
		local d = self.CFG.enabled ? 1 : 0;
		local h = (self.CFG.hud_enabled && !self._autoYieldHud) ? 1 : 0;
		local m = (hasHm && rt.AAA_Hitmarker.CFG.enabled) ? 1 : 0;
		return format("DmgHudMain_%s_%d%d%d", tag, d, h, m);
	}
	if (page == "dmg" || page == "sw" || page == "1" || page == "sw1" || page == "2" || page == "sw2")
	{
		local d = self.CFG.enabled ? 1 : 0;
		local pmRaw = self.NormalizePopupMode(self.CFG.popup_mode);
		local pm = (pmRaw == "dmg") ? "d" : ((pmRaw == "kill") ? "k" : ((pmRaw == "skull") ? "s" : "a"));
		local c = self.CFG.show_common_dmg ? 1 : 0;
		local s = self.CFG.show_si_dmg ? 1 : 0;
		return format("DmgHudDmg_%s_%d_%s_%d%d", tag, d, pm, c, s);
	}
	if (page == "dmg_style" || page == "text" || page == "style")
	{
		local hm = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
		local r = (hm == "off") ? 0 : ((hm == "instant") ? 2 : 1);
		local o = self.GetStyle();
		local sz = (self.CFG.size_bias < 0) ? "s" : ((self.CFG.size_bias > 0) ? "l" : "m");
		return format("DmgHudDmgSt_%s_%d_%s_%s", tag, r, o, sz);
	}
	if (page == "dmg_style2" || page == "style2" || page == "alpha" || page == "speed")
	{
		local a = self.NormalizeDmgAnim(self.CFG.dmg_anim);
		local al = self.NormalizeDmgAlpha(self.CFG.dmg_alpha);
		local sp = self.NormalizeDmgSpeed(self.CFG.dmg_speed);
		return format("DmgHudDmgSt2_%s_%s_%s_%s", tag, a, al, sp);
	}
	if (page == "hud")
	{
		local h = (self.CFG.hud_enabled && !self._autoYieldHud) ? 1 : 0;
		local pos = self.CFG.hud_pos;
		if (pos != "bot" && pos != "low" && pos != "top" && pos != "tr" && pos != "tl") pos = "bot";
		local sc = self.NormalizeHudScale(self.CFG.hud_scale);
		return format("DmgHudKill_%s_%d_%s_%s", tag, h, pos, sc);
	}
	if (page == "nudge")
	{
		return format("DmgHudNudge_%s_%d", tag, self.NormalizeHudStep(self.CFG.hud_step));
	}
	if (page == "nudge2")
	{
		return format("DmgHudNudgeOpt_%s_%d", tag, self.NormalizeHudStep(self.CFG.hud_step));
	}
	if (page == "hit" || page == "audio" || page == "sfx" || page == "vol")
	{
		local m = (hasHm && rt.AAA_Hitmarker.CFG.enabled) ? 1 : 0;
		local hv = self.NormalizeAudioVol((hasHm && ("sound_volume" in rt.AAA_Hitmarker.CFG)) ? rt.AAA_Hitmarker.CFG.sound_volume : self.CFG.hm_vol, 50);
		if (hasHm && !rt.AAA_Hitmarker.CFG.enable_sound) hv = 0;
		local f = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot)) ? 1 : 0;
		return format("DmgHudHit_%s_%d_%d_%d", tag, m, hv, f);
	}
	if (page == "sys")
	{
		local uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
		return format("DmgHudSys_%s_%d", tag, uv);
	}
	return page;
};

::AAA_DmgHud.OpenPopupPage <- function(p, page, lang, delay = 0.0)
{
	local self = ::AAA_DmgHud;
	local menuName = self.ResolvePopupMenuName(page, lang);
	if (menuName != "" && menuName != "none")
	{
		local eid = p.GetEntityIndex();
		self._menuPollUntil[eid] <- Time() + 45.0;
		self._convarSeenInit[eid] <- true;
		self.EnsureThinker();
		self.SendClientCmd(p, "setinfo aaa_dh_cmd _;show_menu " + menuName + ";", delay);
	}
};

::AAA_DmgHud.PrintMenu <- function(p, lang = "cn", notice = "")
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	self.EnsureHitmarkerLoaded();
	local hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
	local fireOn = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot));
	local hmVol = self.NormalizeAudioVol((hasHm && ("sound_volume" in rt.AAA_Hitmarker.CFG)) ? rt.AAA_Hitmarker.CFG.sound_volume : self.CFG.hm_vol, 50);
	if (hasHm && !rt.AAA_Hitmarker.CFG.enable_sound) hmVol = 0;
	local uiVol = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
	local cW = format("%c", 1);
	local cC = format("%c", 3);
	local cO = format("%c", 4);
	local cG = format("%c", 5);
	local stCol = function(v, cn)
	{
		if (v) return cG + (cn ? "开" : "ON") + cW;
		return cO + (cn ? "关" : "OFF") + cW;
	};
	local volCol = function(v, cn)
	{
		local lbl = ::AAA_DmgHud.FormatVolLabel(v, cn ? "cn" : "en");
		return ((v > 0) ? cG : cO) + lbl + cW;
	};
	if (lang == "cn")
	{
		local hmS = hasHm ? stCol(rt.AAA_Hitmarker.CFG.enabled, true) : (cO + "未加载" + cW);
		local hdr = (notice != "")
			? (cO + "[伤害HUD] " + cW + notice)
			: (cO + "[伤害HUD] " + cW + "输入 " + cO + "!dh 编号" + cW + " 切换 (例: !dh 1)");
		ClientPrint(p, 3, hdr);
		ClientPrint(p, 3, format("%s飘字 | %s1.%s开关:%s  %s2.%s内容:%s  %s3.%s目标:%s  %s16.%s透明:%s",
			cC,
			cO, cW, stCol(self.CFG.enabled, true),
			cO, cW, self.GetPopupModeLabel(self.CFG.popup_mode, "cn"),
			cO, cW, self.GetDmgTargetLabel("cn"),
			cO, cW, self.GetDmgAlphaShortLabel(self.CFG.dmg_alpha, "cn")));
		local hpM = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
		local hpColCn = ((hpM != "off") ? cG : cO) + self.GetHpRingLabel(hpM, "cn") + cW;
		ClientPrint(p, 3, format("%s外观 | %s4.%s血环:%s  %s5.%s描边:%s  %s6.%s字号:%s  %s15.%s样式:%s  %s17.%s速度:%s",
			cC,
			cO, cW, hpColCn,
			cO, cW, self.GetOutlineLabel(self.GetStyle(), "cn"),
			cO, cW, self.GetSizeLabel(self.CFG.size_bias, "cn"),
			cO, cW, self.GetDmgAnimLabel(self.CFG.dmg_anim, "cn"),
			cO, cW, self.GetDmgSpeedShortLabel(self.CFG.dmg_speed, "cn")));
		local hudLblCn = self._autoYieldHud ? (cO + "让位" + cW) : stCol(self.CFG.hud_enabled, true);
		ClientPrint(p, 3, format("%s计数 | %s7.%s计数栏:%s  %s8.%s位置:%s  %s9.%s大小:%s  %s0.%s清零",
			cC,
			cO, cW, hudLblCn,
			cO, cW, self.GetPosLabel(self.CFG.hud_pos, "cn"),
			cO, cW, self.NormalizeHudScale(self.CFG.hud_scale),
			cO, cW));
		ClientPrint(p, 3, format("%s打击 | %s10.%s打击X:%s  %s11.%s打击音:%s  %s12.%s火烧:%s",
			cC,
			cO, cW, hmS,
			cO, cW, volCol(hmVol, true),
			cO, cW, stCol(fireOn, true)));
		ClientPrint(p, 3, format("%s系统 | %s13.%s菜单音:%s  %s14.%sLanguage/语言:中文  %s重置:%s!dh reset",
			cC,
			cO, cW, volCol(uiVol, true),
			cO, cW,
			cO, cW));
		return;
	}
	local hmOn = hasHm ? stCol(rt.AAA_Hitmarker.CFG.enabled, false) : (cO + "N/A" + cW);
	local hdrEn = (notice != "")
		? (cO + "[DmgHUD] " + cW + notice)
		: (cO + "[DmgHUD] " + cW + "Type " + cO + "!dh #" + cW + " to toggle (e.g. !dh 1)");
	ClientPrint(p, 3, hdrEn);
	ClientPrint(p, 3, format("%s3D   | %s1.%sDmg:%s  %s2.%sMode:%s  %s3.%sTarget:%s  %s16.%sAlpha:%s",
		cC,
		cO, cW, stCol(self.CFG.enabled, false),
		cO, cW, self.GetPopupModeLabel(self.CFG.popup_mode, "en"),
		cO, cW, self.GetDmgTargetLabel("en"),
		cO, cW, self.GetDmgAlphaShortLabel(self.CFG.dmg_alpha, "en")));
	local hpMEn = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
	local hpColEn = ((hpMEn != "off") ? cG : cO) + self.GetHpRingLabel(hpMEn, "en") + cW;
	ClientPrint(p, 3, format("%sLook | %s4.%sRing:%s  %s5.%sOut:%s  %s6.%sSize:%s  %s15.%sStyle:%s  %s17.%sSpd:%s",
		cC,
		cO, cW, hpColEn,
		cO, cW, self.GetOutlineLabel(self.GetStyle(), "en"),
		cO, cW, self.GetSizeLabel(self.CFG.size_bias, "en"),
		cO, cW, self.GetDmgAnimLabel(self.CFG.dmg_anim, "en"),
		cO, cW, self.GetDmgSpeedShortLabel(self.CFG.dmg_speed, "en")));
	local hudLblEn = self._autoYieldHud ? (cO + "Yield" + cW) : stCol(self.CFG.hud_enabled, false);
	ClientPrint(p, 3, format("%sHUD  | %s7.%sKillHUD:%s  %s8.%sPos:%s  %s9.%sScale:%s  %s0.%sZero",
		cC,
		cO, cW, hudLblEn,
		cO, cW, self.GetPosLabel(self.CFG.hud_pos, "en"),
		cO, cW, self.NormalizeHudScale(self.CFG.hud_scale),
		cO, cW));
	ClientPrint(p, 3, format("%sHit  | %s10.%sHitX:%s  %s11.%sHitVol:%s  %s12.%sFire:%s",
		cC,
		cO, cW, hmOn,
		cO, cW, volCol(hmVol, false),
		cO, cW, stCol(fireOn, false)));
	ClientPrint(p, 3, format("%sSys  | %s13.%sUIVol:%s  %s14.%sLang/语言:EN  %sReset:%s!dh reset",
		cC,
		cO, cW, volCol(uiVol, false),
		cO, cW,
		cO, cW));
};

::AAA_DmgHud.ResolveUiSfxPath <- function(kind = "nav", volOverride = null)
{
	local self = ::AAA_DmgHud;
	local v = self.NormalizeAudioVol((volOverride != null) ? volOverride : self.CFG.ui_vol, 50);
	if (v <= 0) return null;
	local sub = (v == 100) ? "" : ("v" + v + "/");
	local fn = (kind in self.UI_SFX_FILES) ? self.UI_SFX_FILES[kind] : self.UI_SFX_FILES.nav;
	return "ui/aaa_dmg_hud/" + sub + fn;
};

::AAA_DmgHud.PrecacheUiSfx <- function(volOverride = null)
{
	local self = ::AAA_DmgHud;
	local v = self.NormalizeAudioVol((volOverride != null) ? volOverride : self.CFG.ui_vol, 50);
	if (v <= 0) return;
	local vKey = "" + v;
	if ((vKey in self._uiSfxPrecachedVols) && self._uiSfxPrecachedVols[vKey]) return;
	foreach (k, _ in self.UI_SFX_FILES)
	{
		local snd = self.ResolveUiSfxPath(k, v);
		if (snd == null) continue;
		try
		{
			if (!IsSoundPrecached(snd)) PrecacheSound(snd);
		}
		catch (e)
		{
			try { PrecacheSound(snd); } catch (e2) {}
		}
	}
	self._uiSfxPrecachedVols[vKey] <- true;
	self._uiSfxPrecached = true;
};

::AAA_DmgHud.PlayUiSfx <- function(p, kind = "nav")
{
	local self = ::AAA_DmgHud;
	if (kind == "none" || kind == "") return;
	if (kind == "hm_preview")
	{
		local hv = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
		if (hv <= 0) return;
		local rt = getroottable();
		self.EnsureHitmarkerLoaded();
		if (("AAA_Hitmarker" in rt) && ("BuildPlayCmd" in rt.AAA_Hitmarker))
		{
			local playCmd = rt.AAA_Hitmarker.BuildPlayCmd("body", hv);
			if (playCmd != "") self.SendClientCmd(p, playCmd, 0.0);
			return;
		}
		kind = "on";
	}
	local uv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
	if (uv <= 0) return;
	local effKind = (kind == "ui_preview") ? "tick" : kind;
	self.PrecacheUiSfx(uv);
	local snd = self.ResolveUiSfxPath(effKind, uv);
	if (snd != null) self.SendClientCmd(p, "playgamesound " + snd + ";", 0.0);
};

::AAA_DmgHud.ApplyMenuAction <- function(p, choice, lang = "cn")
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();
	local st = self.GetPlayerState(p);
	local isCn = (lang == "cn");
	local cW = format("%c", 1);
	local cO = format("%c", 4);
	local cG = format("%c", 5);
	local onOff = function(v, cn)
	{
		if (v) return cG + (cn ? "开" : "ON") + cW;
		return cO + (cn ? "关" : "OFF") + cW;
	};
	local notice = "";
	self._lastUiSfx = "nav";
	if (choice == "1")
	{
		self.CFG.enabled = !self.CFG.enabled;
		self._lastUiSfx = self.CFG.enabled ? "on" : "off";
		if (!self.CFG.enabled)
		{
			local now = Time();
			foreach (pPop in self._activePopups)
			{
				foreach (item in pPop.items) self.HideSlot(item.slot, now);
			}
			self._activePopups = [];
		}
		else
		{
			self.EnsureWarmPool(16, 6);
		}
		notice = (isCn ? "3D 伤害飘字 -> " : "3D Damage -> ") + onOff(self.CFG.enabled, isCn);
	}
	else if (choice == "2")
	{
		// Cycle: All (1,1) -> SI/Boss Only (0,1) -> Common Only (1,0) -> All (1,1)
		if (self.CFG.show_common_dmg && self.CFG.show_si_dmg)
		{
			self.CFG.show_common_dmg = false;
			self.CFG.show_si_dmg = true;
		}
		else if (!self.CFG.show_common_dmg && self.CFG.show_si_dmg)
		{
			self.CFG.show_common_dmg = true;
			self.CFG.show_si_dmg = false;
		}
		else
		{
			self.CFG.show_common_dmg = true;
			self.CFG.show_si_dmg = true;
		}
		self._lastUiSfx = "tick";
		notice = (isCn ? "飘字目标 -> " : "Dmg Targets -> ") + self.GetDmgTargetLabel(lang);
	}
	else if (choice == "3" || choice == "hp_fade" || choice == "hp_instant" || choice == "hp_off")
	{
		local curH = self.NormalizeHpRingMode(self.CFG.hp_ring_mode);
		local nxtH = "fade";
		if (choice == "hp_fade") nxtH = "fade";
		else if (choice == "hp_instant") nxtH = "instant";
		else if (choice == "hp_off") nxtH = "off";
		else nxtH = (curH == "fade") ? "instant" : ((curH == "instant") ? "off" : "fade");
		self.CFG.hp_ring_mode = nxtH;
		self.CFG.show_target_hp = (nxtH != "off");
		if (nxtH == "off") self.RetirePopupTag(p.GetEntityIndex(), "hp");
		self._lastUiSfx = (nxtH == "off") ? "off" : ((curH == "off") ? "on" : "tick");
		local lblH = ((nxtH != "off") ? cG : cO) + self.GetHpRingLabel(nxtH, lang) + cW;
		local extraH = "";
		if (nxtH == "instant") extraH = isCn ? " (击杀瞬间消失)" : " (Clear on Kill)";
		notice = (isCn ? "特感/Boss 血环 -> " : "HP Ring -> ") + lblH + extraH;
	}
	else if (choice == "4")
	{
		local effHud = self.CFG.hud_enabled && !self._autoYieldHud;
		if (!effHud)
		{
			self.CFG.hud_enabled = true;
			self._autoYieldHud = false;
			self._userForcedHud = true;
			if (self._extHasKillConflict) self.CFG.hud_force = true;
		}
		else
		{
			self.CFG.hud_enabled = false;
			self._autoYieldHud = false;
			self._userForcedHud = false;
			self.CFG.hud_force = false;
		}
		self._lastUiSfx = self.CFG.hud_enabled ? "on" : "off";
		self.UpdateScriptedHud(true);
		if (self._extHasKillConflict)
		{
			notice = self.CFG.hud_enabled
				? (isCn ? "底部三色计数栏 -> " + onOff(true, true) + " (已覆盖外部 HUD 并永久保存，再次关闭可随时切回)" : "Bottom Kill HUD -> " + onOff(true, false) + " (saved override over external HUD; toggle OFF to restore)")
				: (isCn ? "底部三色计数栏 -> " + onOff(false, true) + " (已自动切回外部 HUD 并永久保存)" : "Bottom Kill HUD -> " + onOff(false, false) + " (restored external HUD & saved)");
		}
		else
		{
			notice = (isCn ? "底部三色计数栏 -> " : "Bottom Kill HUD -> ") + onOff(self.CFG.hud_enabled, isCn);
		}
	}
	else if (choice == "5")
	{
		local cur = self.GetStyle();
		local nxt = (cur == "light") ? "bold" : ((cur == "bold") ? "none" : "light");
		self.CFG.outline = nxt;
		self.PrecacheStyleAssets(nxt);
		notice = (isCn ? "描边风格 -> " : "Outline -> ") + self.GetOutlineLabel(nxt, lang);
	}
	else if (choice == "outline_light" || choice == "outline_bold" || choice == "outline_none")
	{
		local nxt = choice.slice(8);
		self.CFG.outline = nxt;
		self.PrecacheStyleAssets(nxt);
		notice = (isCn ? "描边风格 -> " : "Outline -> ") + self.GetOutlineLabel(nxt, lang);
	}
	else if (choice == "6")
	{
		self.CFG.size_bias = (self.CFG.size_bias < 0) ? 0 : ((self.CFG.size_bias == 0) ? 1 : -1);
		notice = (isCn ? "飘字字号 -> " : "Text Size -> ") + self.GetSizeLabel(self.CFG.size_bias, lang);
	}
	else if (choice == "dmg_anim" || choice == "anim" || choice == "style" || choice == "anim_arc" || choice == "anim_apex")
	{
		local curA = self.NormalizeDmgAnim(self.CFG.dmg_anim);
		local nxtA = "arc";
		if (choice == "anim_arc") nxtA = "arc";
		else if (choice == "anim_apex") nxtA = "apex";
		else nxtA = (curA == "arc") ? "apex" : "arc";
		self.CFG.dmg_anim = nxtA;
		self._lastUiSfx = "tick";
		notice = (isCn ? "飘字样式 -> " : "Popup Style -> ") + self.GetDmgAnimLabel(nxtA, lang);
	}
	else if (choice == "dmg_alpha" || choice == "alpha" || choice == "opacity" || choice == "alpha_auto" || choice == "alpha_100" || choice == "alpha_75" || choice == "alpha_50")
	{
		local curAl = self.NormalizeDmgAlpha(self.CFG.dmg_alpha);
		local nxtAl = "auto";
		if (choice == "alpha_auto") nxtAl = "auto";
		else if (choice == "alpha_100") nxtAl = "100";
		else if (choice == "alpha_75") nxtAl = "75";
		else if (choice == "alpha_50") nxtAl = "50";
		else nxtAl = (curAl == "auto") ? "100" : ((curAl == "100") ? "75" : ((curAl == "75") ? "50" : "auto"));
		self.CFG.dmg_alpha = nxtAl;
		self._lastUiSfx = "tick";
		notice = (isCn ? "飘字不透明度 -> " : "Popup Opacity -> ") + self.GetDmgAlphaLabel(nxtAl, lang);
	}
	else if (choice == "dmg_speed" || choice == "speed" || choice == "spd" || choice == "speed_normal" || choice == "speed_fast" || choice == "speed_slow")
	{
		local curSp = self.NormalizeDmgSpeed(self.CFG.dmg_speed);
		local nxtSp = "normal";
		if (choice == "speed_normal") nxtSp = "normal";
		else if (choice == "speed_fast") nxtSp = "fast";
		else if (choice == "speed_slow") nxtSp = "slow";
		else nxtSp = (curSp == "normal") ? "fast" : ((curSp == "fast") ? "slow" : "normal");
		self.CFG.dmg_speed = nxtSp;
		self._lastUiSfx = "tick";
		notice = (isCn ? "飘字速度 -> " : "Popup Speed -> ") + self.GetDmgSpeedLabel(nxtSp, lang);
	}
	else if (choice == "11" || choice == "popup_mode" || choice == "mode" || choice == "content" || choice == "pm_all" || choice == "pm_dmg" || choice == "pm_kill" || choice == "pm_skull" || choice == "toggle_skull")
	{
		local curPm = self.NormalizePopupMode(self.CFG.popup_mode);
		local nxtPm = "all";
		if (choice == "pm_all" || choice == "pm_dmg" || choice == "pm_kill" || choice == "pm_skull")
		{
			nxtPm = choice.slice(3);
		}
		else if (choice == "toggle_skull")
		{
			nxtPm = (curPm == "skull") ? "all" : "skull";
		}
		else
		{
			nxtPm = (curPm == "all") ? "dmg" : ((curPm == "dmg") ? "kill" : ((curPm == "kill") ? "skull" : "all"));
		}
		self.CFG.popup_mode = nxtPm;
		self._lastUiSfx = "tick";
		notice = (isCn ? "3D 飘字内容 -> " : "3D Content -> ") + self.GetPopupModeLabel(nxtPm, lang);
	}
	else if (choice == "7")
	{
		local order = ["bot", "low", "top", "tr", "tl"];
		local idx = 0;
		for (local i = 0; i < order.len(); i += 1)
		{
			if (order[i] == self.CFG.hud_pos) { idx = (i + 1) % order.len(); break; }
		}
		self.CFG.hud_pos = order[idx];
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self.UpdateScriptedHud(true);
		notice = (isCn ? "计数栏位置 -> " : "HUD Position -> ") + self.GetPosLabel(self.CFG.hud_pos, lang);
	}
	else if (choice == "pos_bot" || choice == "pos_low" || choice == "pos_top" || choice == "pos_tr" || choice == "pos_tl")
	{
		self.CFG.hud_pos = choice.slice(4);
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self.UpdateScriptedHud(true);
		notice = (isCn ? "计数栏位置 -> " : "HUD Position -> ") + self.GetPosLabel(self.CFG.hud_pos, lang);
	}
	else if (choice == "8")
	{
		local curS = self.NormalizeHudScale(self.CFG.hud_scale);
		local nxtS = "1080p";
		if (curS == "720p") nxtS = "1080p";
		else if (curS == "1080p") nxtS = "2k";
		else if (curS == "2k") nxtS = "4k";
		else nxtS = "720p";
		self.CFG.hud_scale = nxtS;
		self.UpdateScriptedHud(true);
		notice = (isCn ? "计数栏大小 -> " : "HUD Scale -> ") + nxtS;
	}
	else if (choice == "scale_720p" || choice == "scale_1080p" || choice == "scale_2k" || choice == "scale_4k")
	{
		self.CFG.hud_scale = choice.slice(6);
		self.UpdateScriptedHud(true);
		notice = (isCn ? "计数栏大小 -> " : "HUD Scale -> ") + self.CFG.hud_scale;
	}
	else if (choice == "hud_default")
	{
		self.CFG.hud_pos = "bot";
		self.CFG.hud_scale = "1080p";
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self._lastUiSfx = "reset";
		self.UpdateScriptedHud(true);
		notice = isCn ? "计数栏已恢复默认 (中下 / 1080p / 偏移归零)" : "HUD layout reset to default (Bottom / 1080p / 0,0)";
	}
	else if (choice == "nudge_u" || choice == "up" || choice == "u" || choice == "nudge_d" || choice == "down" || choice == "d" || choice == "nudge_l" || choice == "left" || choice == "l" || choice == "nudge_r" || choice == "right" || choice == "r")
	{
		local step = self.NormalizeHudStep(self.CFG.hud_step);
		if (choice == "nudge_u" || choice == "up" || choice == "u") self.CFG.hud_off_y -= step;
		else if (choice == "nudge_d" || choice == "down" || choice == "d") self.CFG.hud_off_y += step;
		else if (choice == "nudge_l" || choice == "left" || choice == "l") self.CFG.hud_off_x -= step;
		else self.CFG.hud_off_x += step;
		if (self.CFG.hud_off_x < -960) self.CFG.hud_off_x = -960;
		if (self.CFG.hud_off_x > 960) self.CFG.hud_off_x = 960;
		if (self.CFG.hud_off_y < -540) self.CFG.hud_off_y = -540;
		if (self.CFG.hud_off_y > 540) self.CFG.hud_off_y = 540;
		self._lastUiSfx = "tick";
		self.UpdateScriptedHud(true);
		local sx = (self.CFG.hud_off_x > 0) ? ("+" + self.CFG.hud_off_x) : ("" + self.CFG.hud_off_x);
		local sy = (self.CFG.hud_off_y > 0) ? ("+" + self.CFG.hud_off_y) : ("" + self.CFG.hud_off_y);
		notice = isCn
			? format("计数栏微调 -> X:%spx  Y:%spx  (幅度:%dpx)", sx, sy, step)
			: format("HUD Offset -> X:%spx  Y:%spx  (Step:%dpx)", sx, sy, step);
	}
	else if (choice == "nudge_step" || choice == "step")
	{
		local steps = [2, 4, 6, 8, 10, 20];
		local curStep = self.NormalizeHudStep(self.CFG.hud_step);
		local nxtIdx = 0;
		for (local si = 0; si < steps.len(); si += 1)
		{
			if (steps[si] == curStep) { nxtIdx = (si + 1) % steps.len(); break; }
		}
		self.CFG.hud_step = steps[nxtIdx];
		self._lastUiSfx = "tick";
		notice = isCn
			? format("位置微调幅度 -> %dpx", self.CFG.hud_step)
			: format("Nudge Step -> %dpx", self.CFG.hud_step);
	}
	else if (choice == "nudge_reset" || choice == "zero")
	{
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self._lastUiSfx = "reset";
		self.UpdateScriptedHud(true);
		notice = isCn ? "计数栏微调偏移已归零 (0, 0)" : "HUD offset reset to (0, 0)";
	}
	else if (choice == "9")
	{
		self.EnsureHitmarkerLoaded();
		if (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
		{
			local hm = rt.AAA_Hitmarker;
			hm.CFG.enabled = !hm.CFG.enabled;
			self.CFG.hm_enabled = hm.CFG.enabled;
			self._lastUiSfx = hm.CFG.enabled ? "on" : "off";
			if (!hm.CFG.enabled)
			{
				hm._flushScheduled = false;
				hm._clearScheduled = false;
				hm._pendingPlayer = null;
				hm._pendingTier = 0;
				hm._pendingHeadshot = false;
				hm._pendingSiKill = false;
				hm.SendClientCmd(p, "name2 " + hm._markerCount + ";", 0.0);
			}
			self.UpdateScriptedHud(true);
			notice = (isCn ? "准星打击反馈 X -> " : "Hitmarker X -> ") + onOff(hm.CFG.enabled, isCn);
		}
		else
		{
			notice = isCn ? "打击反馈模块未加载" : "Hitmarker module not loaded";
		}
	}
	else if (choice == "13" || choice == "hmvol" || choice == "hmvol_0" || choice == "hmvol_25" || choice == "hmvol_50" || choice == "hmvol_75" || choice == "hmvol_100")
	{
		self.EnsureHitmarkerLoaded();
		local nxtV = (choice == "13" || choice == "hmvol") ? self.NextAudioVol(self.CFG.hm_vol, 50) : self.NormalizeAudioVol(choice.slice(6), 50);
		self.CFG.hm_vol = nxtV;
		self.CFG.hm_sound = (nxtV > 0);
		self.ApplyHitmarkerPrefs();
		self._lastUiSfx = (nxtV > 0) ? "hm_preview" : "none";
		notice = (isCn ? "打击音效音量 -> " : "Hitmarker Volume -> ") + self.FormatVolLabel(nxtV, lang);
	}
	else if (choice == "hmsfx" || choice == "sfx" || choice == "sound")
	{
		self.EnsureHitmarkerLoaded();
		local curV = self.NormalizeAudioVol(self.CFG.hm_vol, 50);
		local nxtV = (curV > 0) ? 0 : 50;
		self.CFG.hm_vol = nxtV;
		self.CFG.hm_sound = (nxtV > 0);
		self.ApplyHitmarkerPrefs();
		self._lastUiSfx = (nxtV > 0) ? "hm_preview" : "none";
		notice = (isCn ? "打击音效音量 -> " : "Hitmarker Volume -> ") + self.FormatVolLabel(nxtV, lang);
	}
	else if (choice == "14" || choice == "16" || choice == "uivol" || choice == "menuvol" || choice == "uivol_0" || choice == "uivol_25" || choice == "uivol_50" || choice == "uivol_75" || choice == "uivol_100")
	{
		local nxtUv = (choice == "14" || choice == "16" || choice == "uivol" || choice == "menuvol") ? self.NextAudioVol(self.CFG.ui_vol, 50) : self.NormalizeAudioVol(choice.slice(6), 50);
		self.CFG.ui_vol = nxtUv;
		self.CFG.ui_sfx = (nxtUv > 0);
		self._lastUiSfx = (nxtUv > 0) ? "ui_preview" : "none";
		notice = (isCn ? "菜单按键音量 -> " : "Menu UI Volume -> ") + self.FormatVolLabel(nxtUv, lang);
	}
	else if (choice == "15" || choice == "uisfx" || choice == "menusfx")
	{
		local curUv = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
		local nxtUv = (curUv > 0) ? 0 : 50;
		self.CFG.ui_vol = nxtUv;
		self.CFG.ui_sfx = (nxtUv > 0);
		self._lastUiSfx = (nxtUv > 0) ? "ui_preview" : "none";
		notice = (isCn ? "菜单按键音量 -> " : "Menu UI Volume -> ") + self.FormatVolLabel(nxtUv, lang);
	}
	else if (choice == "audio_default")
	{
		self.EnsureHitmarkerLoaded();
		self.CFG.hm_vol = 50;
		self.CFG.hm_sound = true;
		self.CFG.ui_vol = 50;
		self.CFG.ui_sfx = true;
		self.ApplyHitmarkerPrefs();
		self._lastUiSfx = "reset";
		notice = isCn ? "音效与音量已恢复默认 (打击 50% / 菜单 50%)" : "Audio & Volume reset to default (Hit 50% / Menu 50%)";
	}
	else if (choice == "10")
	{
		self.EnsureHitmarkerLoaded();
		local hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
		local curOn = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot));
		local nextIgnore = curOn;
		self.CFG.ignore_fire_dot = nextIgnore;
		if (hasHm) rt.AAA_Hitmarker.CFG.ignore_fire_dot = nextIgnore;
		self._lastUiSfx = (!nextIgnore) ? "on" : "off";
		notice = (isCn ? "燃烧瓶火烧反馈 -> " : "Fire DOT Feedback -> ") + onOff(!nextIgnore, isCn);
	}
	else if (choice == "dmg_default")
	{
		self.CFG.enabled = true;
		self.CFG.popup_mode = "all";
		self.CFG.dmg_anim = "apex";
		self.CFG.dmg_alpha = "auto";
		self.CFG.dmg_speed = "normal";
		self.CFG.show_common_dmg = true;
		self.CFG.show_si_dmg = true;
		self.CFG.show_target_hp = true;
		self.CFG.hp_ring_mode = "fade";
		self.CFG.outline = "light";
		self.CFG.size_bias = 0;
		self._lastUiSfx = "reset";
		self.PrecacheStyleAssets("light");
		self.EnsureWarmPool(16, 4);
		notice = isCn ? "3D 伤害飘字已全部恢复默认 (开 / 伤害+骷髅 / 累计混合 / 自动透明 / 标准速度 / 血环渐出 / 轻描边 / 中)" : "3D Damage settings reset to default";
	}
	else if (choice == "hit_default")
	{
		self.EnsureHitmarkerLoaded();
		self.CFG.hm_enabled = true;
		self.CFG.hm_vol = 50;
		self.CFG.hm_sound = true;
		self.CFG.ignore_fire_dot = false;
		self.ApplyHitmarkerPrefs();
		self._lastUiSfx = "reset";
		self.UpdateScriptedHud(true);
		notice = isCn ? "准星打击与音效已恢复默认 (打击X开 / 音量50% / 火烧开)" : "Hitmarker & SFX reset to default (X ON / 50% / Fire ON)";
	}
	else if (choice == "all_default")
	{
		self.EnsureHitmarkerLoaded();
		self.CFG.enabled = true;
		self.CFG.popup_mode = "all";
		self.CFG.dmg_anim = "apex";
		self.CFG.dmg_alpha = "auto";
		self.CFG.dmg_speed = "normal";
		self.CFG.show_common_dmg = true;
		self.CFG.show_si_dmg = true;
		self.CFG.show_target_hp = true;
		self.CFG.hp_ring_mode = "fade";
		self.CFG.outline = "light";
		self.CFG.size_bias = 0;
		self.CFG.hud_enabled = true;
		self.CFG.hud_force = false;
		self._autoYieldHud = false;
		self._userForcedHud = true;
		self.CFG.hud_pos = "bot";
		self.CFG.hud_scale = "1080p";
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self.CFG.hud_step = 6;
		self.CFG.ignore_fire_dot = false;
		self.CFG.hm_enabled = true;
		self.CFG.hm_sound = true;
		self.CFG.hm_vol = 50;
		self.CFG.ui_sfx = true;
		self.CFG.ui_vol = 50;
		self.ApplyHitmarkerPrefs();
		self.PrecacheStyleAssets("light");
		self._lastUiSfx = "reset";
		self.EnsureWarmPool(16, 6);
		self.UpdateScriptedHud(true);
		notice = isCn ? "全部设置已恢复默认 (已保留当前语言)" : "All settings reset to default (language preserved)";
	}
	else if (choice == "text_default")
	{
		self.CFG.outline = "light";
		self.CFG.size_bias = 0;
		self.CFG.popup_mode = "all";
		self.CFG.dmg_anim = "apex";
		self.CFG.dmg_alpha = "auto";
		self.CFG.dmg_speed = "normal";
		self._lastUiSfx = "reset";
		self.PrecacheStyleAssets("light");
		notice = isCn ? "飘字样式已恢复默认 (累计混合 / 自动透明 / 标准速度 / 轻描边 / 中 / 伤害+骷髅)" : "Floating text style reset to default (Hybrid / Auto Opacity / Normal Speed / Light / Medium / Dmg+Skulls)";
	}
	else if (choice == "style_default")
	{
		self.CFG.outline = "light";
		self.CFG.size_bias = 0;
		self.CFG.popup_mode = "all";
		self.CFG.dmg_anim = "apex";
		self.CFG.dmg_alpha = "auto";
		self.CFG.dmg_speed = "normal";
		self.CFG.hud_pos = "bot";
		self.CFG.hud_scale = "1080p";
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self._lastUiSfx = "reset";
		self.PrecacheStyleAssets("light");
		self.UpdateScriptedHud(true);
		notice = isCn ? "外观与布局已全部恢复默认" : "All style & HUD layout settings reset to default";
	}
	else if (choice == "core_default")
	{
		self.EnsureHitmarkerLoaded();
		self.CFG.enabled = true;
		self.CFG.hud_enabled = true;
		self.CFG.hud_force = false;
		self._autoYieldHud = false;
		self._userForcedHud = true;
		self.CFG.hm_enabled = true;
		if (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
		{
			rt.AAA_Hitmarker.CFG.enabled = true;
		}
		self._lastUiSfx = "reset";
		self.EnsureWarmPool(16, 6);
		self.UpdateScriptedHud(true);
		notice = isCn ? "核心开关已恢复默认 (飘字 / 计数栏 / 打击反馈 全开)" : "Core toggles reset to default (All ON)";
	}
	else if (choice == "detail_default")
	{
		self.EnsureHitmarkerLoaded();
		self.CFG.show_common_dmg = true;
		self.CFG.show_si_dmg = true;
		self.CFG.show_target_hp = true;
		self.CFG.hp_ring_mode = "fade";
		self.CFG.ignore_fire_dot = false;
		if (("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker))
		{
			rt.AAA_Hitmarker.CFG.ignore_fire_dot = false;
		}
		self._lastUiSfx = "reset";
		notice = isCn ? "细节开关已恢复默认 (飘字目标:全部 / 血环 / 火烧 全开)" : "Detail toggles reset to default (Targets:All / HP Ring / Fire ON)";
	}
	else if (choice == "toggles_default")
	{
		self.EnsureHitmarkerLoaded();
		self.CFG.enabled = true;
		self.CFG.show_common_dmg = true;
		self.CFG.show_si_dmg = true;
		self.CFG.show_target_hp = true;
		self.CFG.hp_ring_mode = "fade";
		self.CFG.hud_enabled = true;
		self.CFG.hud_force = false;
		self._autoYieldHud = false;
		self._userForcedHud = true;
		self.CFG.ignore_fire_dot = false;
		self.CFG.hm_enabled = true;
		self.CFG.hm_sound = true;
		self.CFG.hm_vol = 50;
		self.CFG.ui_sfx = true;
		self.CFG.ui_vol = 50;
		self.ApplyHitmarkerPrefs();
		self._lastUiSfx = "reset";
		self.EnsureWarmPool(16, 6);
		self.UpdateScriptedHud(true);
		notice = isCn ? "全部功能开关与音量已恢复默认 (全开 / 50%)" : "All toggles & volumes reset to default (All ON / 50%)";
	}
	else if (choice == "status")
	{
		self.EnsureHitmarkerLoaded();
		local hasHm = ("AAA_Hitmarker" in rt) && ("CFG" in rt.AAA_Hitmarker);
		local fireOn = (!self.CFG.ignore_fire_dot && (!hasHm || !rt.AAA_Hitmarker.CFG.ignore_fire_dot));
		local hmVol = self.NormalizeAudioVol((hasHm && ("sound_volume" in rt.AAA_Hitmarker.CFG)) ? rt.AAA_Hitmarker.CFG.sound_volume : self.CFG.hm_vol, 50);
		if (hasHm && !rt.AAA_Hitmarker.CFG.enable_sound) hmVol = 0;
		if (isCn)
		{
			notice = format("飘字:%s(%s/%s) 血环:%s 计数栏:%s(%s/%s) 描边:%s 字号:%s 打击反馈:%s 打击音量:%s 菜单音量:%s 火烧:%s | 本局击杀:%d",
				onOff(self.CFG.enabled, true),
				self.GetPopupModeLabel(self.CFG.popup_mode, "cn"),
				self.GetDmgAnimLabel(self.CFG.dmg_anim, "cn"),
				self.GetHpRingLabel(self.CFG.hp_ring_mode, "cn"),
				onOff(self.CFG.hud_enabled, true),
				self.GetPosLabel(self.CFG.hud_pos, "cn"),
				self.NormalizeHudScale(self.CFG.hud_scale),
				self.GetOutlineLabel(self.GetStyle(), "cn"),
				self.GetSizeLabel(self.CFG.size_bias, "cn"),
				hasHm ? onOff(rt.AAA_Hitmarker.CFG.enabled, true) : "未加载",
				self.FormatVolLabel(hmVol, "cn"),
				self.FormatVolLabel(self.CFG.ui_vol, "cn"),
				onOff(fireOn, true),
				st.kills);
		}
		else
		{
			notice = format("Dmg:%s(%s/%s) HP:%s HUD:%s(%s/%s) Out:%s Size:%s HM:%s HitVol:%s UIVol:%s Fire:%s | Kills:%d",
				onOff(self.CFG.enabled, false),
				self.GetPopupModeLabel(self.CFG.popup_mode, "en"),
				self.GetDmgAnimLabel(self.CFG.dmg_anim, "en"),
				self.GetHpRingLabel(self.CFG.hp_ring_mode, "en"),
				onOff(self.CFG.hud_enabled, false),
				self.GetPosLabel(self.CFG.hud_pos, "en"),
				self.NormalizeHudScale(self.CFG.hud_scale),
				self.GetOutlineLabel(self.GetStyle(), "en"),
				self.GetSizeLabel(self.CFG.size_bias, "en"),
				hasHm ? onOff(rt.AAA_Hitmarker.CFG.enabled, false) : "N/A",
				self.FormatVolLabel(hmVol, "en"),
				self.FormatVolLabel(self.CFG.ui_vol, "en"),
				onOff(fireOn, false),
				st.kills);
		}
	}
	else if (choice == "12" || choice == "toggle_lang" || choice == "lang")
	{
		self.CFG.menu_lang = (self.CFG.menu_lang == "cn") ? "en" : "cn";
		self.CFG.lang_manual = true;
		self._langDetected = true;
		self._menuLang[p.GetEntityIndex()] <- self.CFG.menu_lang;
		notice = (self.CFG.menu_lang == "cn") ? "已切换为中文菜单 (永久保存)" : "Switched to English menu (saved)";
	}
	else if (choice == "0")
	{
		self.ResetPlayerStats(p);
		self._lastUiSfx = "reset";
		notice = isCn ? "已清零本局击杀与伤害计数" : "Match kill & damage stats reset";
	}
	if (notice != "" && choice != "status" && choice != "0")
	{
		self.SavePrefsToDisk();
	}
	return notice;
};

::AAA_DmgHud.MapChatMenuChoice <- function(choice)
{
	if (choice == "1" || choice == "dmg") return "1";
	if (choice == "2" || choice == "mode" || choice == "content") return "popup_mode";
	if (choice == "dmgonly" || choice == "noskull" || choice == "damageonly") return "pm_dmg";
	if (choice == "skull" || choice == "skulls") return "toggle_skull";
	if (choice == "3" || choice == "target" || choice == "targets") return "2";
	if (choice == "4" || choice == "hp" || choice == "ring") return "3";
	if (choice == "5" || choice == "outline") return "5";
	if (choice == "6" || choice == "size") return "6";
	if (choice == "7" || choice == "hud") return "4";
	if (choice == "8" || choice == "pos") return "7";
	if (choice == "9" || choice == "scale") return "8";
	if (choice == "0" || choice == "zero" || choice == "clear") return "0";
	if (choice == "10" || choice == "hm" || choice == "hit" || choice == "hitmarker") return "9";
	if (choice == "11" || choice == "hmvol" || choice == "vol") return "hmvol";
	if (choice == "12" || choice == "fire") return "10";
	if (choice == "13" || choice == "uivol" || choice == "menuvol") return "uivol";
	if (choice == "14" || choice == "lang" || choice == "toggle_lang") return "toggle_lang";
	if (choice == "15" || choice == "style" || choice == "anim" || choice == "dmg_anim") return "dmg_anim";
	if (choice == "arc" || choice == "fountain") return "anim_arc";
	if (choice == "apex" || choice == "hybrid") return "anim_apex";
	if (choice == "16" || choice == "alpha" || choice == "opacity" || choice == "dmg_alpha") return "dmg_alpha";
	if (choice == "alpha_auto" || choice == "alpha_100" || choice == "alpha_75" || choice == "alpha_50") return choice;
	if (choice == "17" || choice == "speed" || choice == "spd" || choice == "dmg_speed") return "dmg_speed";
	if (choice == "speed_normal" || choice == "speed_fast" || choice == "speed_slow") return choice;
	if (choice == "reset" || choice == "default" || choice == "all_default") return "all_default";
	return choice;
};

::AAA_DmgHud.HandleMenuChoice <- function(p, choice, lang = "cn")
{
	local self = ::AAA_DmgHud;
	local mapped = self.MapChatMenuChoice(choice);
	local notice = self.ApplyMenuAction(p, mapped, lang);
	if (notice == "") return false;
	self.PlayUiSfx(p, self._lastUiSfx);
	local activeLang = (mapped == "toggle_lang") ? self.CFG.menu_lang : lang;
	self._menuLang[p.GetEntityIndex()] <- activeLang;
	self.PrintMenu(p, activeLang, notice);
	return true;
};

::AAA_DmgHud.PollMenuConvarCommands <- function(now)
{
	local self = ::AAA_DmgHud;
	local anyOpen = false;
	foreach (_, untilT in self._menuPollUntil)
	{
		if (untilT > now)
		{
			anyOpen = true;
			break;
		}
	}
	local minInterval = anyOpen ? 0.03 : 0.25;
	if ((now - self._lastMenuPoll) < minInterval) return;
	self._lastMenuPoll = now;

	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (!self.IsHumanSurvivor(p)) continue;
		local eid = p.GetEntityIndex();
		local rawVal = "";
		try { rawVal = Convars.GetClientConvarValue("aaa_dh_cmd", eid); } catch (eCv) { rawVal = ""; }
		local trimmed = (rawVal != null && typeof(rawVal) == "string") ? strip(rawVal) : "";
		if (!(eid in self._convarSeenInit))
		{
			self._convarSeenInit[eid] <- true;
			if (trimmed != "" && trimmed != "_")
			{
				self._convarAckWait[eid] <- { arg = trimmed, until = now + 1.0 };
				self.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.0);
			}
			continue;
		}
		if (trimmed == "" || trimmed == "_")
		{
			if (eid in self._convarAckWait) delete self._convarAckWait[eid];
			if (eid in self._lastUccByPlayer) delete self._lastUccByPlayer[eid];
			continue;
		}
		if (!(trimmed.len() >= 3 && trimmed.slice(0, 3).tolower() == "dh,")) continue;
		if (eid in self._lastUccByPlayer)
		{
			local u = self._lastUccByPlayer[eid];
			if (u.arg == trimmed && (now - u.t) < 2.50)
			{
				continue;
			}
		}
		if (eid in self._convarAckWait)
		{
			local w = self._convarAckWait[eid];
			if (w.arg == trimmed && now < w.until)
			{
				continue;
			}
		}
		self._convarAckWait[eid] <- { arg = trimmed, until = now + 0.60 };
		self.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.0);
		self.OnUserCmd(p, trimmed, true);
	}
};

::AAA_DmgHud.OnUserCmd <- function(player, rawArg, fromConvar = false)
{
	local self = ::AAA_DmgHud;
	local now = Time();
	local pEnt = player;
	if (pEnt != null)
	{
		try { if ("_ent" in pEnt) pEnt = pEnt._ent; } catch (eW1) {}
		if (pEnt == player)
		{
			try { if ("GetBaseEntity" in pEnt) pEnt = pEnt.GetBaseEntity(); } catch (eW2) {}
		}
	}
	local p = self.IsHumanSurvivor(pEnt) ? pEnt : null;
	if (p == null)
	{
		try { local h = GetListenServerHost(); if (self.IsHumanSurvivor(h)) p = h; } catch (e) {}
	}
	if (p == null) return;
	if (rawArg == self._lastUccArg && (now - self._lastUccTime) < 0.04) return;
	self._lastUccTime = now;
	self._lastUccArg = rawArg;
	local eid = p.GetEntityIndex();
	self._convarSeenInit[eid] <- true;
	if (!fromConvar)
	{
		self._lastUccByPlayer[eid] <- { arg = rawArg, t = now };
	}
	local parts = split(rawArg, ",");
	if (parts.len() < 2) return;
	local action = strip(parts[1].tolower());
	if (action == "close")
	{
		self.PlayUiSfx(p, "off");
		if (!fromConvar) self.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.05);
		return;
	}
	if (action == "open")
	{
		self.EnsureAutoLanguage(p);
		local openLang = self.CFG.menu_lang;
		if (parts.len() >= 3)
		{
			local reqL = strip(parts[2].tolower());
			if (reqL == "cn" || reqL == "en")
			{
				openLang = reqL;
				local changed = (!self.CFG.lang_manual || self.CFG.menu_lang != reqL);
				self.CFG.menu_lang = reqL;
				self.CFG.lang_manual = true;
				self._langDetected = true;
				if (changed) self.SavePrefsToDisk();
			}
		}
		self._menuLang[eid] <- openLang;
		self._menuPollUntil[eid] <- now + 45.0;
		self.EnsureThinker();
		local openMenu = self.ResolvePopupMenuName("main", openLang);
		local uvOpen = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
		local openDelay = fromConvar ? 0.0 : 0.05;
		if (uvOpen > 0)
		{
			self.PrecacheUiSfx(uvOpen);
			local openSnd = self.ResolveUiSfxPath("nav", uvOpen);
			self.SendClientCmd(p, "setinfo aaa_dh_cmd _;" + (openSnd != null ? ("playgamesound " + openSnd + ";") : "") + "show_menu " + openMenu + ";", openDelay);
		}
		else
		{
			self.SendClientCmd(p, "setinfo aaa_dh_cmd _;show_menu " + openMenu + ";", openDelay);
		}
		return;
	}
	if (action == "page")
	{
		local targetPage = (parts.len() >= 3) ? strip(parts[2].tolower()) : "1";
		local pageLang = (parts.len() >= 4 && (strip(parts[3].tolower()) == "cn" || strip(parts[3].tolower()) == "en")) ? strip(parts[3].tolower()) : self.CFG.menu_lang;
		self.PlayUiSfx(p, "nav");
		self.OpenPopupPage(p, targetPage, pageLang, 0.05);
		return;
	}
	local reopenTarget = (parts.len() >= 3) ? strip(parts[2]) : "";
	local lang = (parts.len() >= 4 && (strip(parts[3].tolower()) == "cn" || strip(parts[3].tolower()) == "en")) ? strip(parts[3].tolower()) : self.CFG.menu_lang;
	local notice = self.ApplyMenuAction(p, action, lang);
	local outLang = (action == "toggle_lang" || action == "12" || action == "lang") ? self.CFG.menu_lang : lang;
	if (notice != "")
	{
		self.PlayUiSfx(p, self._lastUiSfx);
		local cW = format("%c", 1);
		local cO = format("%c", 4);
		ClientPrint(p, 3, cO + ((outLang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + cW + notice);
	}
	if (reopenTarget != "" && reopenTarget != "none")
	{
		self.OpenPopupPage(p, reopenTarget, outLang, 0.05);
	}
	else if (!fromConvar)
	{
		self.SendClientCmd(p, "setinfo aaa_dh_cmd _;", 0.05);
	}
};

::AAA_DmgHud.HandleUserCmdRaw <- function(player, arg)
{
	if (arg == null || typeof(arg) != "string") return false;
	local trimmed = strip(arg);
	if (trimmed.len() >= 3 && trimmed.slice(0, 3).tolower() == "dh,")
	{
		if ("AAA_DmgHud" in getroottable() && "OnUserCmd" in ::AAA_DmgHud)
		{
			::AAA_DmgHud.OnUserCmd(player, trimmed, false);
			return true;
		}
	}
	return false;
};

::AAA_DmgHud.HandleUserCmdVslib <- function(vplayer, argArray, rawArg)
{
	local ent = vplayer;
	if (vplayer != null)
	{
		// VSLib.Entity overrides _typeof(), so never gate on typeof(vplayer) == "instance"!
		try { if ("_ent" in vplayer) ent = vplayer._ent; } catch (e1) {}
		if (ent == vplayer)
		{
			try { if ("GetBaseEntity" in vplayer) ent = vplayer.GetBaseEntity(); } catch (e2) {}
		}
	}
	::AAA_DmgHud.HandleUserCmdRaw(ent, rawArg);
};

::AAA_DmgHud.InstallUserCmdHook <- function()
{
	local self = ::AAA_DmgHud;
	local rt = getroottable();

	// 1) Left 4 Lib / Left 4 Bots 2 (HooksHub): native registration, zero monkey-patching
	if ("HooksHub" in rt && rt.HooksHub != null && "SetUserConsoleCommand" in rt.HooksHub)
	{
		try
		{
			rt.HooksHub.SetUserConsoleCommand("AAA_DmgHud", self.HandleUserCmdRaw);
			return;
		}
		catch (eHh) {}
	}

	// 2) Aim Down Sight Addon [VScript] (3576501343) / L4D2Lxc_HOOKS:
	//    Never pollute g_MapScript/g_ModeScript before L4D2Lxc_HOOKS initializes (prevents
	//    `delete g_ModeScript["UserConsoleCommand"]` delegate crash in L4D2Lxc_HOOKS).
	local hasLxc = ("L4D2Lxc_HOOKS" in rt && typeof(rt.L4D2Lxc_HOOKS) == "table" && "AddHooks" in rt.L4D2Lxc_HOOKS);
	if (hasLxc)
	{
		try { rt.L4D2Lxc_HOOKS.AddHooks("OTH", "cmd", "AAA_DmgHud", self.HandleUserCmdRaw); } catch (eLxc) {}
		if (("Initialized" in rt.L4D2Lxc_HOOKS) && rt.L4D2Lxc_HOOKS.Initialized)
		{
			return;
		}
	}

	// 3) VSLib (LinGe Base 2819659703, LinGe All-in-One 2587952986, Admin System):
	//    Register cleanly into ::VSLib.EasyLogic.OnUserCommand (prevents UserConsoleCommand recursion).
	if ("VSLib" in rt && typeof(rt.VSLib) == "table" && "EasyLogic" in rt.VSLib && typeof(rt.VSLib.EasyLogic) == "table" && "OnUserCommand" in rt.VSLib.EasyLogic)
	{
		try
		{
			rt.VSLib.EasyLogic.OnUserCommand.AAA_DmgHud <- self.HandleUserCmdVslib;
			return;
		}
		catch (eVs) {}
	}

	// If L4D2Lxc_HOOKS is loaded but still waiting for director_base load #2, stay hands-off
	if (hasLxc) return;

	// 4) Universal fallback: wrap ONLY the highest-priority scope, detect brute-force overwrites
	//    by comparing against our stored wrapper ref, and chain cleanly down g_MapScript -> root table
	//    so amateur mods defining ::UserConsoleCommand are never shadowed or broken.
	local targetTbl = null;
	local mapTbl = ("DirectorScript" in rt && typeof(rt.DirectorScript) == "table"
		&& "MapScript" in rt.DirectorScript && typeof(rt.DirectorScript.MapScript) == "table")
		? rt.DirectorScript.MapScript
		: null;
	if ("g_ModeScript" in rt && typeof(rt.g_ModeScript) == "table") targetTbl = rt.g_ModeScript;
	else if (mapTbl != null) targetTbl = mapTbl;
	else targetTbl = rt;

	if (targetTbl.rawin("UserConsoleCommand") && self._ourUccFn != null && targetTbl.rawget("UserConsoleCommand") == self._ourUccFn)
	{
		return;
	}
	local chainedPrev = (targetTbl.rawin("UserConsoleCommand") && typeof(targetTbl.rawget("UserConsoleCommand")) == "function")
		? targetTbl.rawget("UserConsoleCommand")
		: null;
	if (chainedPrev == self._ourUccFn) chainedPrev = null;
	local wrapperFn = function(player, arg)
	{
		if ("AAA_DmgHud" in getroottable() && ::AAA_DmgHud.HandleUserCmdRaw(player, arg))
		{
			return;
		}
		if (!("AAA_DmgHud" in getroottable()) || ::AAA_DmgHud._inUccFallback) return;
		local selfFn = ::AAA_DmgHud._ourUccFn;
		::AAA_DmgHud._inUccFallback = true;
		try
		{
			if (chainedPrev != null && chainedPrev != selfFn)
			{
				chainedPrev.call(this, player, arg);
			}
			else
			{
				local rtNow = getroottable();
				local msNow = ("DirectorScript" in rtNow && typeof(rtNow.DirectorScript) == "table"
					&& "MapScript" in rtNow.DirectorScript && typeof(rtNow.DirectorScript.MapScript) == "table")
					? rtNow.DirectorScript.MapScript
					: null;
				local lowerFn = null;
				local lowerEnv = this;
				if (msNow != null && msNow != targetTbl && msNow.rawin("UserConsoleCommand"))
				{
					local candMs = msNow.rawget("UserConsoleCommand");
					if (typeof(candMs) == "function" && candMs != selfFn) { lowerFn = candMs; lowerEnv = msNow; }
				}
				if (lowerFn == null && rtNow != targetTbl && rtNow.rawin("UserConsoleCommand"))
				{
					local candRt = rtNow.rawget("UserConsoleCommand");
					if (typeof(candRt) == "function" && candRt != selfFn) { lowerFn = candRt; lowerEnv = rtNow; }
				}
				if (lowerFn != null) lowerFn.call(lowerEnv, player, arg);
			}
		}
		catch (ePrev) {}
		::AAA_DmgHud._inUccFallback = false;
	};
	self._ourUccFn = wrapperFn;
	targetTbl.UserConsoleCommand <- wrapperFn;
};

::AAA_DmgHud.OnGameEvent_player_say <- function(params)
{
	local self = ::AAA_DmgHud;
	if (!("userid" in params) || !("text" in params)) return;
	local p = GetPlayerFromUserID(params.userid);
	if (!self.IsHumanSurvivor(p)) return;
	local txt = strip(params.text.tolower());
	local eid = p.GetEntityIndex();
	local st = self.GetPlayerState(p);

	if (txt == "!dmghud" || txt == "!dh")
	{
		self.EnsureHitmarkerLoaded();
		self.InstallUserCmdHook();
		self.EnsureAutoLanguage(p);
		local openLang = self.CFG.menu_lang;
		self._menuLang[eid] <- openLang;
		self.PlayUiSfx(p, "nav");
		self.OpenPopupPage(p, "main", openLang, 0.0);
		self.PrintMenu(p, openLang, "");
		return;
	}
	if (txt == "!dmghud cn" || txt == "!dmghud zh" || txt == "!dh cn" || txt == "!dh zh" || txt == "!dhcn" || txt == "!伤害" || txt == "!设置" || txt == "!cndmghud" || txt == "!chdmghud")
	{
		self.EnsureHitmarkerLoaded();
		self.InstallUserCmdHook();
		local changedCn = (!self.CFG.lang_manual || self.CFG.menu_lang != "cn");
		self.CFG.menu_lang = "cn";
		self.CFG.lang_manual = true;
		self._langDetected = true;
		if (changedCn) self.SavePrefsToDisk();
		self._menuLang[eid] <- "cn";
		self.PlayUiSfx(p, "nav");
		self.OpenPopupPage(p, "main", "cn", 0.0);
		self.PrintMenu(p, "cn", "");
		return;
	}
	if (txt == "!dmghud en" || txt == "!dh en" || txt == "!dhen" || txt == "!endmghud")
	{
		self.EnsureHitmarkerLoaded();
		self.InstallUserCmdHook();
		local changedEn = (!self.CFG.lang_manual || self.CFG.menu_lang != "en");
		self.CFG.menu_lang = "en";
		self.CFG.lang_manual = true;
		self._langDetected = true;
		if (changedEn) self.SavePrefsToDisk();
		self._menuLang[eid] <- "en";
		self.PlayUiSfx(p, "nav");
		self.OpenPopupPage(p, "main", "en", 0.0);
		self.PrintMenu(p, "en", "");
		return;
	}
	if (txt.len() > 4 && txt.slice(0, 4) == "!dh ")
	{
		local arg = strip(txt.slice(4));
		if (self.HandleMenuChoice(p, arg, self.CFG.menu_lang)) return;
	}
	if (txt.len() > 8 && txt.slice(0, 8) == "!dmghud ")
	{
		local arg = strip(txt.slice(8));
		if (self.HandleMenuChoice(p, arg, self.CFG.menu_lang)) return;
	}

	if (txt == "!hmvol" || txt == "!hmvol 100" || txt == "!hmvol 75" || txt == "!hmvol 50" || txt == "!hmvol 25" || txt == "!hmvol 0")
	{
		local actV = (txt == "!hmvol") ? "hmvol" : ("hmvol_" + strip(txt.slice(7)));
		local msgV = self.ApplyMenuAction(p, actV, self.CFG.menu_lang);
		if (msgV != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgV);
		}
		return;
	}
	if (txt == "!uisfx" || txt == "!menusfx")
	{
		local msgU = self.ApplyMenuAction(p, "uisfx", self.CFG.menu_lang);
		if (msgU != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgU);
		}
		return;
	}
	if (txt == "!uivol" || txt == "!menuvol" || txt == "!uivol 100" || txt == "!uivol 75" || txt == "!uivol 50" || txt == "!uivol 25" || txt == "!uivol 0" || txt == "!menuvol 100" || txt == "!menuvol 75" || txt == "!menuvol 50" || txt == "!menuvol 25" || txt == "!menuvol 0")
	{
		local actU = "uivol";
		if (txt.find(" 100") != null) actU = "uivol_100";
		else if (txt.find(" 75") != null) actU = "uivol_75";
		else if (txt.find(" 50") != null) actU = "uivol_50";
		else if (txt.find(" 25") != null) actU = "uivol_25";
		else if (txt.find(" 0") != null) actU = "uivol_0";
		local msgUv = self.ApplyMenuAction(p, actU, self.CFG.menu_lang);
		if (msgUv != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgUv);
		}
		return;
	}

	if (txt == "!kills" || txt == "!stats")
	{
		self.PrintStatsSummary(p, "[战绩]", "[Stats]");
	}
	else if (txt == "!dmg" || txt == "!dmg status")
	{
		ClientPrint(p, 5, format("[DmgHud %s] %s | mode=%s style=%s alpha=%s spd=%s outline=%s hud=%s(%s:%s@%s) size=%d common=%s si=%s hp=%s | 击杀=%d 特感=%d 高危=%d 爆头=%d | 设置菜单:!dh / !dmghud",
			self.VERSION,
			self.CFG.enabled ? "ON" : "OFF",
			self.NormalizePopupMode(self.CFG.popup_mode),
			self.NormalizeDmgAnim(self.CFG.dmg_anim),
			self.NormalizeDmgAlpha(self.CFG.dmg_alpha),
			self.NormalizeDmgSpeed(self.CFG.dmg_speed),
			self.GetStyle(),
			self.CFG.hud_enabled ? "ON" : "OFF",
			self.CFG.hud_mode,
			self.CFG.hud_pos,
			self.CFG.hud_scale,
			self.CFG.size_bias,
			self.CFG.show_common_dmg ? "ON" : "OFF",
			self.CFG.show_si_dmg ? "ON" : "OFF",
			self.NormalizeHpRingMode(self.CFG.hp_ring_mode),
			st.kills, st.siKills, st.hiKills, st.hs));
	}
	else if (txt == "!dmg skull" || txt == "!dmg skulls" || txt == "!dmg dmg" || txt == "!dmg noskull" || txt == "!dmg mode all" || txt == "!dmg mode dmg" || txt == "!dmg mode damage" || txt == "!dmg mode kill" || txt == "!dmg mode skull" || txt == "!dmg num on" || txt == "!dmg num off" || txt == "!dmg numbers on" || txt == "!dmg numbers off")
	{
		local nxtPm = self.NormalizePopupMode(self.CFG.popup_mode);
		if (txt == "!dmg mode all" || txt == "!dmg num on" || txt == "!dmg numbers on") nxtPm = "all";
		else if (txt == "!dmg mode dmg" || txt == "!dmg mode damage" || txt == "!dmg dmg" || txt == "!dmg noskull") nxtPm = "dmg";
		else if (txt == "!dmg mode kill") nxtPm = "kill";
		else if (txt == "!dmg mode skull" || txt == "!dmg num off" || txt == "!dmg numbers off") nxtPm = "skull";
		else nxtPm = (nxtPm == "skull") ? "all" : "skull";
		self.CFG.popup_mode = nxtPm;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, format("[DmgHud] 3D 飘字内容 -> %s (%s，已永久保存)",
			self.GetPopupModeLabel(nxtPm, "cn"),
			self.GetPopupModeLabel(nxtPm, "en")));
	}
	else if (txt == "!dmg common" || txt == "!dmg common on" || txt == "!dmg common off")
	{
		if (txt == "!dmg common on") self.CFG.show_common_dmg = true;
		else if (txt == "!dmg common off") self.CFG.show_common_dmg = false;
		else self.CFG.show_common_dmg = !self.CFG.show_common_dmg;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, format("[DmgHud] 普通感染者 3D 飘字 -> %s | 当前目标: %s (已永久保存)",
			self.CFG.show_common_dmg ? "开 (ON)" : "关 (OFF)",
			self.GetDmgTargetLabel(self.CFG.menu_lang)));
	}
	else if (txt == "!dmg si" || txt == "!dmg si on" || txt == "!dmg si off" || txt == "!dmg special" || txt == "!dmg special on" || txt == "!dmg special off")
	{
		if (txt.find(" on") != null) self.CFG.show_si_dmg = true;
		else if (txt.find(" off") != null) self.CFG.show_si_dmg = false;
		else self.CFG.show_si_dmg = !self.CFG.show_si_dmg;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, format("[DmgHud] 特感/Boss 3D 飘字 -> %s | 当前目标: %s (已永久保存)",
			self.CFG.show_si_dmg ? "开 (ON)" : "关 (OFF)",
			self.GetDmgTargetLabel(self.CFG.menu_lang)));
	}
	else if (txt == "!dmg target all" || txt == "!dmg target si" || txt == "!dmg target common")
	{
		if (txt == "!dmg target all") { self.CFG.show_common_dmg = true; self.CFG.show_si_dmg = true; }
		else if (txt == "!dmg target si") { self.CFG.show_common_dmg = false; self.CFG.show_si_dmg = true; }
		else { self.CFG.show_common_dmg = true; self.CFG.show_si_dmg = false; }
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 飘字目标 -> " + self.GetDmgTargetLabel(self.CFG.menu_lang) + " (已永久保存)");
	}
	else if (txt == "!dmg off")
	{
		self.CFG.enabled = false;
		local now = Time();
		foreach (pPop in self._activePopups)
		{
			foreach (item in pPop.items) self.HideSlot(item.slot, now);
		}
		self._activePopups = [];
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 已关闭 3D 伤害飘字 (底部计数栏仍正常计分，已永久保存)");
	}
	else if (txt == "!dmg on")
	{
		self.CFG.enabled = true;
		self.EnsureWarmPool(16, 6);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 已开启 3D 伤害与击杀飘字 (已永久保存)");
	}
	else if (txt == "!dmg hp" || txt == "!dmg hp on" || txt == "!dmg hp fade" || txt == "!dmg hp instant" || txt == "!dmg hp fast" || txt == "!dmg hp off")
	{
		local actH = "3";
		if (txt == "!dmg hp on" || txt == "!dmg hp fade") actH = "hp_fade";
		else if (txt == "!dmg hp instant" || txt == "!dmg hp fast") actH = "hp_instant";
		else if (txt == "!dmg hp off") actH = "hp_off";
		local msgH = self.ApplyMenuAction(p, actH, self.CFG.menu_lang);
		if (msgH != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgH);
		}
	}
	else if (txt == "!dmg hud on" || txt == "!dmg center on")
	{
		self.CFG.hud_enabled = true;
		self._autoYieldHud = false;
		self._userForcedHud = true;
		if (self._extHasKillConflict) self.CFG.hud_force = true;
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, self._extHasKillConflict
			? ("[DmgHud] 已开启常驻计数 HUD (已覆盖外部 HUD 并永久保存，输入 !dmg hud off 或 !dh 7 关闭即可切回 | " + self.FormatCounterText(st) + ")")
			: ("[DmgHud] 已开启常驻计数 HUD (" + self.FormatCounterText(st) + ")"));
	}
	else if (txt == "!dmg hud off" || txt == "!dmg center off")
	{
		self.CFG.hud_enabled = false;
		self._autoYieldHud = false;
		self._userForcedHud = false;
		self.CFG.hud_force = false;
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, self._extHasKillConflict
			? "[DmgHud] 已关闭常驻计数 HUD (已自动切回外部 HUD，已永久保存)"
			: "[DmgHud] 已关闭常驻计数 HUD (已永久保存)");
	}
	else if (txt == "!dmg hudmode kills" || txt == "!dmg hudmode hs" || txt == "!dmg hudmode head" || txt == "!dmg hudmode si" || txt == "!dmg hudmode special")
	{
		self.CFG.hud_mode = "kills";
		self.UpdateScriptedHud(true);
		ClientPrint(p, 5, "[DmgHud] 常驻 HUD 已统一为三色骷髅计数 (" + self.FormatCounterText(st) + ")");
	}
	else if (txt == "!dmg hudpos bot" || txt == "!dmg hudpos low" || txt == "!dmg hudpos top" || txt == "!dmg hudpos tr" || txt == "!dmg hudpos tl")
	{
		self.CFG.hud_pos = txt.slice(12);
		self.CFG.hud_off_x = 0;
		self.CFG.hud_off_y = 0;
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 计数 HUD 位置: " + self.CFG.hud_pos + " (已永久保存)");
	}
	else if (txt == "!dmg hudscale 720p" || txt == "!dmg hudscale 720" || txt == "!dmg hudscale l")
	{
		self.CFG.hud_scale = "720p";
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 大 (720p/l, 1.24x, 全分辨率自动 1:1 同比高)");
	}
	else if (txt == "!dmg hudscale 1080p" || txt == "!dmg hudscale 1080" || txt == "!dmg hudscale m")
	{
		self.CFG.hud_scale = "1080p";
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 默认 (1080p/m, 1.00x, 全分辨率自动 1:1 同比高)");
	}
	else if (txt == "!dmg hudscale 2k" || txt == "!dmg hudscale 1440p" || txt == "!dmg hudscale 1440" || txt == "!dmg hudscale s")
	{
		self.CFG.hud_scale = "2k";
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 紧凑 (2k/s, 0.82x, 全分辨率自动 1:1 同比高)");
	}
	else if (txt == "!dmg hudscale 4k" || txt == "!dmg hudscale 2160p" || txt == "!dmg hudscale 2160" || txt == "!dmg hudscale xs")
	{
		self.CFG.hud_scale = "4k";
		self.UpdateScriptedHud(true);
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 计数 HUD 缩放: 极小 (4k/xs, 0.68x, 全分辨率自动 1:1 同比高)");
	}
	else if (txt == "!dmg hudchk")
	{
		local rt = getroottable();
		local gr = Entities.FindByClassname(null, "terror_gamerules");
		local chBefore = self.ReadChallengeFlag(gr);
		local prevErr = self._hudErr;
		self.UpdateScriptedHud(true);
		local chAfter = self.ReadChallengeFlag(gr);
		local slots = self.GetHudSlotIds();
		local slotHm = self.ResolveHudConst("HUD_SCORE_1", 11);
		local f01 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slots[0]);
		local f06 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slots[5]);
		local f10 = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slots[9]);
		local fHm = self.ReadHudPropInt(gr, "m_iScriptedHUDFlags", slotHm);
		local cvStr = "?";
		local cv2Str = "?";
		try { cvStr = Convars.GetClientConvarValue("cl_ideal_spec_mode", p.GetEntityIndex()); } catch (e5) {}
		try { cv2Str = format("%.6f", Convars.GetFloat("dsp_player")); } catch (e6) {}
		ClientPrint(p, 5, format("[DmgHudChk %s %s] fn=%d/%d ch=%d->%d intro=%d primed=%d ci=%d si=%d hi=%d cmds=%d cv='%s/%s' s01=0x%X s06=0x%X s10=0x%X s11=0x%X ext=%d/%d yld=%d cfl=%d err='%s'",
			self.VERSION,
			self.CFG.hud_scale,
			("HUDSetLayout" in rt) ? 1 : 0,
			("HUDPlace" in rt) ? 1 : 0,
			chBefore, chAfter,
			self._hudSuppressed ? 1 : 0,
			self._hudPrimed ? 1 : 0,
			self._cmdLastCi, self._cmdLastSi, self._cmdLastHi, self._cmdSentCount, cvStr, cv2Str,
			f01, f06, f10, fHm, self._extHudFields.len(), self._extHudPlace.len(), self._autoYieldHud ? 1 : 0, self._hudConflictSlot,
			(self._hudErr != "" ? self._hudErr : prevErr)));
	}
	else if (txt == "!dmg size s")
	{
		self.CFG.size_bias = -1;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 飘字字号: 小 (s)");
	}
	else if (txt == "!dmg size m")
	{
		self.CFG.size_bias = 0;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 飘字字号: 默认 (m)");
	}
	else if (txt == "!dmg size l")
	{
		self.CFG.size_bias = 1;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 飘字字号: 大 (l)");
	}
	else if (txt == "!dmg outline light" || txt == "!dmg outline thin" || txt == "!dmg outline 1" || txt == "!dmg light")
	{
		self.CFG.outline = "light";
		self.PrecacheStyleAssets("light");
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 描边风格: 轻描边 (light，默认)");
	}
	else if (txt == "!dmg outline bold" || txt == "!dmg outline heavy" || txt == "!dmg outline thick" || txt == "!dmg outline 2" || txt == "!dmg bold")
	{
		self.CFG.outline = "bold";
		self.PrecacheStyleAssets("bold");
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 描边风格: 粗描边 (bold)");
	}
	else if (txt == "!dmg outline none" || txt == "!dmg outline off" || txt == "!dmg outline 0" || txt == "!dmg clean")
	{
		self.CFG.outline = "none";
		self.PrecacheStyleAssets("none");
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 描边风格: 无描边纯投影 (none)");
	}
	else if (txt == "!dmg style" || txt == "!dmg anim" || txt == "!dmg arc" || txt == "!dmg fountain" || txt == "!dmg apex" || txt == "!dmg hybrid")
	{
		local actA = "dmg_anim";
		if (txt == "!dmg arc" || txt == "!dmg fountain") actA = "anim_arc";
		else if (txt == "!dmg apex" || txt == "!dmg hybrid") actA = "anim_apex";
		local msgA = self.ApplyMenuAction(p, actA, self.CFG.menu_lang);
		if (msgA != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgA);
		}
	}
	else if (txt == "!dmg alpha" || txt == "!dmg opacity" || txt == "!dmg alpha auto" || txt == "!dmg alpha 100" || txt == "!dmg alpha 75" || txt == "!dmg alpha 50" || txt == "!dmg opacity auto" || txt == "!dmg opacity 100" || txt == "!dmg opacity 75" || txt == "!dmg opacity 50")
	{
		local actAl = "dmg_alpha";
		if (txt.find(" auto") != null) actAl = "alpha_auto";
		else if (txt.find(" 100") != null) actAl = "alpha_100";
		else if (txt.find(" 75") != null) actAl = "alpha_75";
		else if (txt.find(" 50") != null) actAl = "alpha_50";
		local msgAl = self.ApplyMenuAction(p, actAl, self.CFG.menu_lang);
		if (msgAl != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgAl);
		}
	}
	else if (txt == "!dmg speed" || txt == "!dmg spd" || txt == "!dmg speed normal" || txt == "!dmg speed fast" || txt == "!dmg speed slow" || txt == "!dmg spd normal" || txt == "!dmg spd fast" || txt == "!dmg spd slow" || txt == "!dmg fast" || txt == "!dmg slow")
	{
		local actSp = "dmg_speed";
		if (txt.find(" normal") != null) actSp = "speed_normal";
		else if (txt.find(" fast") != null) actSp = "speed_fast";
		else if (txt.find(" slow") != null) actSp = "speed_slow";
		local msgSp = self.ApplyMenuAction(p, actSp, self.CFG.menu_lang);
		if (msgSp != "")
		{
			self.PlayUiSfx(p, self._lastUiSfx);
			ClientPrint(p, 3, format("%c", 4) + ((self.CFG.menu_lang == "cn") ? "[伤害HUD] " : "[DmgHUD] ") + format("%c", 1) + msgSp);
		}
	}
	else if (txt == "!dmg reset")
	{
		self.ResetPlayerStats(p);
		ClientPrint(p, 5, "[DmgHud] 已清零整局计数统计");
	}
	else if (txt == "!dmgtest")
	{
		ClientPrint(p, 5, "[DmgHud 3D] 演示: 白(-36) -> 红爆头(-144)+绿骷髅+1(普感) -> 白(-168)+血环 -> 黄骷髅+1(特感) -> 粉骷髅+1(Boss)");
		self.RunDemo(p);
	}
};

::AAA_DmgHud.EnsureHooks <- function()
{
	local self = ::AAA_DmgHud;
	__CollectEventCallbacks(self, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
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

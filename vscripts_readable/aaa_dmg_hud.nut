// Pure VPK + VScript 3D Floating Sprite Damage + Green Kill Combo + Circular HP Ring
// Uses single-frame per-glyph and per-step ring Sprite VMTs switched via entity.SetModel().
// Loaded via `[Script_Local]_00_VScript_Loader.vpk`.

if (!("AAA_DmgHud" in getroottable()))
{
	::AAA_DmgHud <- {
		VERSION = "v0.5.0",
		PREFS_FILE = "aaa_dmg_hud_prefs.cfg",
		MAX_POOL = 48,
		MAX_ACTIVE_POPUPS = 12,
		MAX_DMG_POPUPS = 8,
		MAX_PER_TARGET_DMG = 4,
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
		RINGS = {
			["light"] = [ "sprites/aaa_dmg_hud/rl00.vmt", "sprites/aaa_dmg_hud/rl01.vmt", "sprites/aaa_dmg_hud/rl02.vmt", "sprites/aaa_dmg_hud/rl03.vmt", "sprites/aaa_dmg_hud/rl04.vmt", "sprites/aaa_dmg_hud/rl05.vmt", "sprites/aaa_dmg_hud/rl06.vmt", "sprites/aaa_dmg_hud/rl07.vmt", "sprites/aaa_dmg_hud/rl08.vmt", "sprites/aaa_dmg_hud/rl09.vmt", "sprites/aaa_dmg_hud/rl10.vmt", "sprites/aaa_dmg_hud/rl11.vmt", "sprites/aaa_dmg_hud/rl12.vmt", "sprites/aaa_dmg_hud/rl13.vmt", "sprites/aaa_dmg_hud/rl14.vmt", "sprites/aaa_dmg_hud/rl15.vmt", "sprites/aaa_dmg_hud/rl16.vmt", "sprites/aaa_dmg_hud/rl17.vmt", "sprites/aaa_dmg_hud/rl18.vmt", "sprites/aaa_dmg_hud/rl19.vmt", "sprites/aaa_dmg_hud/rl20.vmt" ],
			["bold"] = [ "sprites/aaa_dmg_hud/rb00.vmt", "sprites/aaa_dmg_hud/rb01.vmt", "sprites/aaa_dmg_hud/rb02.vmt", "sprites/aaa_dmg_hud/rb03.vmt", "sprites/aaa_dmg_hud/rb04.vmt", "sprites/aaa_dmg_hud/rb05.vmt", "sprites/aaa_dmg_hud/rb06.vmt", "sprites/aaa_dmg_hud/rb07.vmt", "sprites/aaa_dmg_hud/rb08.vmt", "sprites/aaa_dmg_hud/rb09.vmt", "sprites/aaa_dmg_hud/rb10.vmt", "sprites/aaa_dmg_hud/rb11.vmt", "sprites/aaa_dmg_hud/rb12.vmt", "sprites/aaa_dmg_hud/rb13.vmt", "sprites/aaa_dmg_hud/rb14.vmt", "sprites/aaa_dmg_hud/rb15.vmt", "sprites/aaa_dmg_hud/rb16.vmt", "sprites/aaa_dmg_hud/rb17.vmt", "sprites/aaa_dmg_hud/rb18.vmt", "sprites/aaa_dmg_hud/rb19.vmt", "sprites/aaa_dmg_hud/rb20.vmt" ],
			["none"] = [ "sprites/aaa_dmg_hud/rn00.vmt", "sprites/aaa_dmg_hud/rn01.vmt", "sprites/aaa_dmg_hud/rn02.vmt", "sprites/aaa_dmg_hud/rn03.vmt", "sprites/aaa_dmg_hud/rn04.vmt", "sprites/aaa_dmg_hud/rn05.vmt", "sprites/aaa_dmg_hud/rn06.vmt", "sprites/aaa_dmg_hud/rn07.vmt", "sprites/aaa_dmg_hud/rn08.vmt", "sprites/aaa_dmg_hud/rn09.vmt", "sprites/aaa_dmg_hud/rn10.vmt", "sprites/aaa_dmg_hud/rn11.vmt", "sprites/aaa_dmg_hud/rn12.vmt", "sprites/aaa_dmg_hud/rn13.vmt", "sprites/aaa_dmg_hud/rn14.vmt", "sprites/aaa_dmg_hud/rn15.vmt", "sprites/aaa_dmg_hud/rn16.vmt", "sprites/aaa_dmg_hud/rn17.vmt", "sprites/aaa_dmg_hud/rn18.vmt", "sprites/aaa_dmg_hud/rn19.vmt", "sprites/aaa_dmg_hud/rn20.vmt" ]
		},
		CFG = {
			enabled = true,
			popup_mode = "all",     // "all" (dmg + k+1) | "kill" (k+1 only) | "skull" (pure skull icon, no digits)
			show_common_dmg = true,
			show_si_dmg = true,
			show_target_hp = true,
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
			menu_lang = "cn",       // "cn" | "en" (toggled in menu or via !dmghud cn|en)
			hm_enabled = true,      // synced with AAA_Hitmarker.CFG.enabled & persisted to disk
			hm_sound = true,        // derived from hm_vol > 0 (kept synced for backward compatibility)
			hm_vol = 50,            // hitmarker SFX volume tier: 0 (OFF) | 25 | 50 (default) | 75 | 100
			ui_sfx = true,          // derived from ui_vol > 0 (kept synced for backward compatibility)
			ui_vol = 50,            // menu tactile UI button SFX volume tier: 0 (OFF) | 25 | 50 (default) | 75 | 100
			dur_dmg = 0.78,
			dur_kill = 1.15,
			dur_hp = 1.25,
			// Color roles: white damage, red headshot, green kills, yellow SI, pink Tank/Witch, amber/orange HP ring
			col_white = [252, 253, 255],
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
	::AAA_DmgHud.VERSION = "v0.5.0";
	::AAA_DmgHud.MAX_POOL = 48;
	::AAA_DmgHud.MAX_ACTIVE_POPUPS <- 12;
	::AAA_DmgHud.MAX_DMG_POPUPS <- 8;
	::AAA_DmgHud.MAX_PER_TARGET_DMG <- 4;
	::AAA_DmgHud.FIRE_DOT_WINDOW <- 0.35;
	::AAA_DmgHud.FIRE_DOT_BATCH <- 0.09;
	::AAA_DmgHud._thinkEnt = null;
	::AAA_DmgHud._lastThinkTime = 0.0;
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
	foreach (tbl in [self.MODELS[styleName], self.RINGS[styleName]])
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
	if (ent == null || !ent.IsValid()) return false;
	if (!ent.IsPlayer()) return false;
	if (!ent.IsSurvivor()) return false;
	if (IsPlayerABot(ent)) return false;
	return true;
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
		if ((now - slot.hideAt) <= 0.04)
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

::AAA_DmgHud.EvalRiseT <- function(t)
{
	if (t <= 0.0) return 0.0;
	if (t >= 1.0) return 1.0;
	return t * (1.80 - 0.80 * t);
};

::AAA_DmgHud.PushDmgStack <- function(ownerIdx, targetKey, newAnchor, camRight, upDir, eyeDir, newTotalAdv, unit, isPunch, scaleIdx, now)
{
	local self = ::AAA_DmgHud;
	local cand = [];
	foreach (p in self._activePopups)
	{
		if (p.tag != "dmg") continue;
		local t = (p.riseDur > 0.0) ? ((now - p.startTime) / p.riseDur) : 1.0;
		if (t < 0.0) t = 0.0;
		else if (t > 1.0) t = 1.0;
		local easeT = self.EvalRiseT(t);

		local sameTgt = (targetKey > 0 && p.targetKey == targetKey);
		local match = sameTgt;
		if (!match && p.ownerIdx == ownerIdx)
		{
			local curAnchor = p.anchorPos + p.riseVec * easeT + p.upDir * p.curPush + p.awayDir * (p.depthLayers * 2.5);
			local delta = curAnchor - newAnchor;
			local dz = self.VecDot(delta, eyeDir);
			if (dz < 0.0) dz = -dz;
			if (dz < 96.0)
			{
				local relLeft = self.VecDot(delta, camRight);
				local pad = 0.25 * unit;
				if (relLeft < (newTotalAdv + pad) && (relLeft + p.totalAdv) > -pad)
				{
					match = true;
				}
			}
		}
		if (!match) continue;

		local planned = p.anchorPos + p.riseVec * easeT + p.upDir * p.targetPush;
		cand.append({
			pop = p,
			t = t,
			sameTgt = sameTgt,
			dy = self.VecDot(planned - newAnchor, upDir),
		});
	}

	if (cand.len() == 0) return;

	local liveSame = [];
	for (local i = 0; i < cand.len(); i += 1)
	{
		if (cand[i].sameTgt && !cand[i].pop.retiring) liveSame.append(i);
	}
	while (liveSame.len() >= self.MAX_PER_TARGET_DMG)
	{
		self.StartFastRetire(cand[liveSame[0]].pop, now, 0.11);
		liveSame.remove(0);
	}

	if (cand.len() > 1)
	{
		cand.sort(function(a, b) {
			if (a.dy < b.dy) return -1;
			if (a.dy > b.dy) return 1;
			return 0;
		});
	}

	local baseGap = 0.84 * unit;
	local firstGap = (isPunch && scaleIdx < 4) ? (0.98 * unit) : baseGap;
	local prevTop = 0.0;
	local prevGap = firstGap;
	local hasFloor = false;
	for (local i = 0; i < cand.len(); i += 1)
	{
		local c = cand[i];
		local p = c.pop;
		local dy = c.dy;
		if (dy < -0.45 * unit) continue;

		local rowGap = prevGap;
		local minOther = 0.84 * p.unit;
		if (hasFloor && minOther > rowGap) rowGap = minOther;
		local floorDy = prevTop + rowGap;
		if (dy < floorDy)
		{
			local need = floorDy - dy;
			p.targetPush += need;
			dy = floorDy;
		}
		if (p.depthLayers < 6) p.depthLayers += 1;
		prevTop = dy;
		prevGap = baseGap;
		hasFloor = true;
	}
};

::AAA_DmgHud.FindEvictIdx <- function(wantTag)
{
	local self = ::AAA_DmgHud;
	local firstAny = -1;
	for (local i = 0; i < self._activePopups.len(); i += 1)
	{
		local p = self._activePopups[i];
		if (wantTag != "" && p.tag != wantTag) continue;
		if (firstAny < 0) firstAny = i;
		if (p.retiring) return i;
	}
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
	local dt = (self._lastThinkTime > 0.0) ? (now - self._lastThinkTime) : 0.01;
	if (dt < 0.002) dt = 0.01;
	else if (dt > 0.05) dt = 0.05;
	local pushAlpha = dt * 18.0;
	if (pushAlpha > 1.0) pushAlpha = 1.0;
	self._lastThinkTime = now;
	// Full server tickrate (100Hz @ 100-tick, 30Hz @ 30-tick) while active prevents 40ms EF_NOINTERP freeze & cl_interp stalls; sleep light when idle
	if (self._activePopups.len() == 0) return 0.04;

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

		local elapsed = now - p.startTime;
		local t = (p.riseDur > 0.0) ? (elapsed / p.riseDur) : 1.0;
		if (t < 0.0) t = 0.0;
		else if (t > 1.0) t = 1.0;
		local easeT = self.EvalRiseT(t);

		local pushDiff = p.targetPush - p.curPush;
		local absDiff = (pushDiff < 0.0) ? -pushDiff : pushDiff;
		if (absDiff > 0.015) p.curPush += pushDiff * pushAlpha;
		else p.curPush = p.targetPush;
		local moveOff = p.riseVec * easeT + p.upDir * p.curPush + p.awayDir * (p.depthLayers * 2.5);

		local clearNoInterp = !p.noInterpCleared;
		local doPunch = (!p.punchSent && p.needPunch);
		local rem = p.dieAt - now;
		local doFade = (!p.fadeStarted && rem <= 0.24);
		local fadeDur = (rem < 0.08) ? 0.08 : rem;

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
				NetProps.SetPropFloat(ent, "m_flScaleTime", 0.11);
				NetProps.SetPropFloat(ent, "m_flSpriteScale", p.targetScale);
			}
			ent.SetOrigin(item.basePos + moveOff);
			NetProps.SetPropFloat(ent, "m_flSimulationTime", now);
			if (doFade)
			{
				NetProps.SetPropFloat(ent, "m_flBrightnessTime", fadeDur);
				NetProps.SetPropInt(ent, "m_nBrightness", 0);
			}
		}
		if (clearNoInterp) p.noInterpCleared = true;
		if (doPunch) p.punchSent = true;
		if (doFade) p.fadeStarted = true;
		nextList.append(p);
	}

	self._activePopups = nextList;
	return 0.01;
};

::AAA_DmgHud.ApplySlotVisual <- function(sl, chKey, modelPath, pos, now, scaleVal, colStr, resetInterp)
{
	local ent = sl.ent;
	if (sl.modelKey != chKey)
	{
		ent.SetModel(modelPath);
		sl.modelKey = chKey;
	}
	ent.SetOrigin(pos);
	NetProps.SetPropFloat(ent, "m_flSimulationTime", now);
	if (resetInterp)
	{
		local fx = NetProps.GetPropInt(ent, "m_fEffects");
		NetProps.SetPropInt(ent, "m_fEffects", fx | 8); // EF_NOINTERP: snap cleanly on Tick 0
	}
	NetProps.SetPropFloat(ent, "m_flScaleTime", 0.0);
	NetProps.SetPropFloat(ent, "m_flSpriteScale", scaleVal);
	if (!("colStr" in sl) || sl.colStr != colStr)
	{
		ent.__KeyValueFromString("rendercolor", colStr);
		sl.colStr <- colStr;
	}
	NetProps.SetPropFloat(ent, "m_flBrightnessTime", 0.0);
	NetProps.SetPropInt(ent, "m_nBrightness", 255);
	ent.__KeyValueFromInt("renderamt", 255);
	if (!sl.visible)
	{
		DoEntFire("!self", "ShowSprite", "", 0.0, null, ent);
		sl.visible = true;
	}
};

::AAA_DmgHud.SpawnSpriteList <- function(ownerIdx, tag, targetKeys, targetModels, itemAdvs, totalAdv, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseVec, alignMode, isPunch, targetKey = 0, awayDir = null, unit = 16.06)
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
	local awayVec = (awayDir != null) ? awayDir : Vector(0, 0, 0);
	if (tag == "dmg")
	{
		local eyeVec = awayVec * -1.0;
		self.PushDmgStack(ownerIdx, targetKey, anchorPos, camRight, camUp, eyeVec, totalAdv, unit, needPunch, scaleIdx, now);
	}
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
		self.ApplySlotVisual(sl, chKey, targetModels[i], pos, now, initScale, colStr, true);
		items.append({
			slot = sl,
			basePos = pos,
		});
	}

	local wasEmpty = (self._activePopups.len() == 0);
	self._activePopups.append({
		ownerIdx = ownerIdx,
		tag = tag,
		targetKey = targetKey,
		startTime = now,
		riseDur = dur,
		dieAt = now + dur,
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

::AAA_DmgHud.SpawnFloatingNumber <- function(ownerIdx, tag, text, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseDistOrVec, alignMode, isPunch, targetKey = 0, awayDir = null)
{
	local self = ::AAA_DmgHud;
	local len = text.len();
	if (len <= 0) return;

	local sc = scaleIdx;
	if (sc < 1) sc = 1;
	if (sc > 4) sc = 4;
	local quadSize = 16.06 * sc;

	local styleKey = self.GetStyle();
	local modelMap = self.MODELS[styleKey];
	local advMap = self.ADV[styleKey];

	local targetKeys = [];
	local targetModels = [];
	local charAdvs = [];
	local totalAdv = 0.0;
	for (local i = 0; i < len; i += 1)
	{
		local ch = text.slice(i, i + 1);
		if (!(ch in modelMap)) ch = "0";
		local adv = ((ch in advMap) ? advMap[ch] : 0.45) * quadSize;
		targetKeys.append(styleKey + ":" + ch);
		targetModels.append(modelMap[ch]);
		charAdvs.append(adv);
		totalAdv += adv;
	}

	local riseVec = (typeof(riseDistOrVec) == "float" || typeof(riseDistOrVec) == "integer") ? (camUp * riseDistOrVec) : riseDistOrVec;
	self.SpawnSpriteList(ownerIdx, tag, targetKeys, targetModels, charAdvs, totalAdv, anchorPos, camRight, camUp, sc, rgbArr, dur, riseVec, alignMode, isPunch, targetKey, awayDir, quadSize);
};

::AAA_DmgHud.SpawnHpRing <- function(ownerIdx, step, anchorPos, camRight, camUp, scaleIdx, rgbArr, dur, riseDist)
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

	// Reuse active HP ring sprite in-place to eliminate Hide/Show EntFire & SetModel thrash on continuous ticks
	foreach (p in self._activePopups)
	{
		if (p.ownerIdx == ownerIdx && p.tag == "hp" && !p.retiring && p.items.len() == 1)
		{
			local sl = p.items[0].slot;
			if (sl.ent != null && sl.ent.IsValid())
			{
				local now = Time();
				local targetScale = sc * 0.25098 + 0.025;
				local colStr = format("%d %d %d", rgbArr[0], rgbArr[1], rgbArr[2]);
				self.ApplySlotVisual(sl, chKey, modelPath, anchorPos, now, targetScale, colStr, false);
				p.startTime = now;
				p.riseDur = dur;
				p.dieAt = now + dur;
				p.anchorPos = anchorPos;
				p.upDir = camUp;
				p.riseVec = camUp * riseDist;
				p.targetScale = targetScale;
				p.fadeStarted = false;
				p.noInterpCleared = true;
				p.items[0].basePos = anchorPos;
				return;
			}
		}
	}

	self.RetirePopupTag(ownerIdx, "hp");
	self.SpawnSpriteList(ownerIdx, "hp", [chKey], [modelPath], [0.0], 0.0, anchorPos, camRight, camUp, sc, rgbArr, dur, camUp * riseDist, 0, false, 0, null, 16.06 * sc);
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
			lastHitTime = -999.0,
			lastVictimPos = null,
			hsVictims = {},
			anonInfDeaths = [],
			witchPreCredit = [],
			flushScheduled = false,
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
		v = 4,
		enabled = self.CFG.enabled,
		popup_mode = self.NormalizePopupMode(self.CFG.popup_mode),
		outline = self.CFG.outline,
		size_bias = self.CFG.size_bias,
		show_common_dmg = self.CFG.show_common_dmg,
		show_si_dmg = self.CFG.show_si_dmg,
		show_target_hp = self.CFG.show_target_hp,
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
	if (("popup_mode" in prefs) && (prefs.popup_mode == "all" || prefs.popup_mode == "kill" || prefs.popup_mode == "skull")) self.CFG.popup_mode = prefs.popup_mode;
	if (("outline" in prefs) && (prefs.outline in self.MODELS)) self.CFG.outline = prefs.outline;
	if ("size_bias" in prefs) self.CFG.size_bias = prefs.size_bias;
	if ("show_common_dmg" in prefs) self.CFG.show_common_dmg = prefs.show_common_dmg ? true : false;
	if ("show_si_dmg" in prefs) self.CFG.show_si_dmg = prefs.show_si_dmg ? true : false;
	if ("show_target_hp" in prefs) self.CFG.show_target_hp = prefs.show_target_hp ? true : false;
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
	if ("hm_enabled" in prefs) self.CFG.hm_enabled = prefs.hm_enabled ? true : false;
	if ("hm_vol" in prefs) self.CFG.hm_vol = self.NormalizeAudioVol(prefs.hm_vol, 50);
	if ("ui_vol" in prefs) self.CFG.ui_vol = self.NormalizeAudioVol(prefs.ui_vol, 50);
	if (pv < 4)
	{
		if (("hm_sound" in prefs) && !prefs.hm_sound) self.CFG.hm_vol = 0;
		else if (self.CFG.hm_vol == 100) self.CFG.hm_vol = 50;
		if (("ui_sfx" in prefs) && !prefs.ui_sfx) self.CFG.ui_vol = 0;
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
		"v=4;enabled=%d;popup_mode=%s;show_common_dmg=%d;show_si_dmg=%d;show_target_hp=%d;hud_enabled=%d;hud_force=%d;hud_pos=%s;hud_scale=%s;hud_off_x=%d;hud_off_y=%d;hud_step=%d;outline=%s;size_bias=%d;ignore_fire_dot=%d;menu_lang=%s;hm_enabled=%d;hm_sound=%d;hm_vol=%d;ui_sfx=%d;ui_vol=%d;",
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
	);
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
		if (k == "enabled" || k == "show_common_dmg" || k == "show_si_dmg" || k == "show_target_hp" || k == "hud_enabled" || k == "hud_force" || k == "ignore_fire_dot" || k == "hm_enabled" || k == "hm_sound" || k == "ui_sfx")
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
		else if (k == "hud_pos" || k == "hud_scale" || k == "outline" || k == "popup_mode" || k == "menu_lang")
		{
			prefs[k] <- v;
		}
	}
	if (prefs.len() == 0) return false;
	local needUpgradeSave = (!("v" in prefs) || prefs.v < 4);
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

::AAA_DmgHud.HydrateConnectedPlayers <- function()
{
	local self = ::AAA_DmgHud;
	local p = null;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (self.IsHumanSurvivor(p))
		{
			self.GetPlayerState(p);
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
	local anchor = rawPos + eyeDir * 16.0;

	local scaleIdx = self.ComputeScaleForDistance(dist);
	local unit = 16.06 * scaleIdx;
	local statsDirty = false;

	// 1) Floating Damage (-dmg): shown in "all" mode, independently filterable for Common vs SI/Boss
	local isSpecialTarget = (isSpecialHit || isSpecialKill || killsSi > 0 || killsHi > 0);
	if (dmg > 0 && pMode == "all")
	{
		local allowDmg = isSpecialTarget ? self.CFG.show_si_dmg : self.CFG.show_common_dmg;
		if (allowDmg)
		{
			local dmgCol = isHs ? self.CFG.col_red : self.CFG.col_white;
			local dmgPos = anchor + basis.right * (0.46 * unit) + basis.up * (0.48 * unit);
			local dmgRise = basis.up * (2.65 * unit);
			local isPunch = (isHs || isSpecialKill);
			local awayDir = eyeDir * -1.0;
			self.SpawnFloatingNumber(entIdx, "dmg", "-" + dmg, dmgPos, basis.right, basis.up, scaleIdx, dmgCol, self.CFG.dur_dmg, dmgRise, 1, isPunch, targetKey, awayDir);
		}
	}

	// 2) Independent Per-Tier Kill Popups (zero cross-tier color or count pollution):
	//    Common Infected -> Green, Special Infected -> Yellow, Tank/Witch Boss -> Pink
	//    pMode: "all"/"kill" -> rolling "k+N", "skull" -> pure skull glyph "k" (zero digits)
	local killBatches = [];
	if (killsCi > 0)
	{
		st.comboCi = ((now - st.lastCiKillTime) <= self.CFG.combo_window) ? (st.comboCi + killsCi) : killsCi;
		st.lastCiKillTime = now;
		if (self.CFG.show_common_dmg)
		{
			killBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboCi), col = self.CFG.col_green, punch = false });
		}
		statsDirty = true;
	}
	if (killsSi > 0)
	{
		st.comboSi = ((now - st.lastSiKillTime) <= self.CFG.combo_window) ? (st.comboSi + killsSi) : killsSi;
		st.lastSiKillTime = now;
		if (self.CFG.show_si_dmg)
		{
			killBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboSi), col = self.CFG.col_yellow, punch = true });
		}
		statsDirty = true;
	}
	if (killsHi > 0)
	{
		st.comboHi = ((now - st.lastHiKillTime) <= self.CFG.combo_window) ? (st.comboHi + killsHi) : killsHi;
		st.lastHiKillTime = now;
		if (self.CFG.show_si_dmg)
		{
			killBatches.append({ text = (pMode == "skull") ? "k" : ("k+" + st.comboHi), col = self.CFG.col_pink, punch = true });
		}
		statsDirty = true;
	}
	if (killBatches.len() > 0)
	{
		if (pMode != "skull") self.RetirePopupTag(entIdx, "combo");
		local kAlign = (pMode == "all") ? -1 : 0;
		for (local kIdx = 0; kIdx < killBatches.len(); kIdx += 1)
		{
			local kb = killBatches[kIdx];
			local killPos = (pMode == "all")
				? (anchor - basis.right * (0.42 * unit) + basis.up * ((0.82 + kIdx * 0.92) * unit))
				: (anchor + basis.up * ((0.72 + kIdx * 0.92) * unit));
			self.SpawnFloatingNumber(entIdx, "combo", kb.text, killPos, basis.right, basis.up, scaleIdx, kb.col, self.CFG.dur_kill, 2.35 * unit, kAlign, kb.punch);
		}
	}

	// 3) Circular Remaining HP Ring for SI / Tank / Witch below right lane (updated in-place when active)
	if (self.CFG.show_target_hp && showHp)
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

		local hpCol = self.CFG.col_zero;
		if (hpStep > 7) hpCol = self.CFG.col_hp;
		else if (hpStep > 0) hpCol = self.CFG.col_hp_low;
		local hpDur = (hpStep <= 0) ? 0.85 : self.CFG.dur_hp;
		local hpPos = anchor + basis.right * (0.62 * unit) - basis.up * (0.78 * unit);
		self.SpawnHpRing(entIdx, hpStep, hpPos, basis.right, basis.up, scaleIdx, hpCol, hpDur, 0.70 * unit);
	}

	if (statsDirty)
	{
		self.UpdateScriptedHud(false);
	}
};

::AAA_DmgHud.FlushPlayer <- function(entIdx)
{
	local self = ::AAA_DmgHud;
	if (!(entIdx in self._pStats)) return;
	local st = self._pStats[entIdx];
	st.flushScheduled = false;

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

::AAA_DmgHud.ScheduleFlush <- function(player, st)
{
	local self = ::AAA_DmgHud;
	if (!st.flushScheduled)
	{
		st.flushScheduled = true;
		local eid = player.GetEntityIndex();
		self.ScheduleCode("::AAA_DmgHud.FlushPlayer(" + eid + ")", 0.0);
	}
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
	self.EnsureHudProxyHook();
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
	self.ScheduleCode("::AAA_DmgHud.EnsureHitmarkerLoaded(); ::AAA_DmgHud.EnsureThinker(); ::AAA_DmgHud.EnsureWarmPool(16, 6); ::AAA_DmgHud.HydrateConnectedPlayers(); ::AAA_DmgHud.UpdateScriptedHud(true);", 0.25);
	self.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook();", 0.50);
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
	if (self._pool.len() < 12)
	{
		self.ScheduleCode("::AAA_DmgHud.EnsureWarmPool(16, 6); ::AAA_DmgHud.UpdateScriptedHud(true);", 0.28);
	}
	if (self._autoYieldHud && !self._autoYieldNotified)
	{
		self.ScheduleCode("if (::AAA_DmgHud._autoYieldHud && !::AAA_DmgHud._autoYieldNotified) ::AAA_DmgHud.ReportHudAutoYield(::AAA_DmgHud._hudConflictSlot, ::AAA_DmgHud._hudConflictName);", 1.0);
	}
};

::AAA_DmgHud.IsFireDotDamage <- function(dmgType, weapon = "")
{
	if ((dmgType & 0x20000002) != 0) return false;
	if ((dmgType & 0x200008) != 0) return true;
	local w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
	return (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov");
};

::AAA_DmgHud.CanHeadshotDamage <- function(dmgType, weapon = "", amt = 1)
{
	local self = ::AAA_DmgHud;
	if (amt <= 0) return false;
	if (self.IsFireDotDamage(dmgType, weapon)) return false;
	local isBullet = ((dmgType & 0x20000002) != 0);
	if (!isBullet && (dmgType & 0x10200048) != 0) return false;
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

::AAA_DmgHud.NormalizePopupMode <- function(mode)
{
	if (mode == "kill" || mode == "skull") return mode;
	return "all";
};

::AAA_DmgHud.GetPopupModeLabel <- function(mode, lang)
{
	local m = ::AAA_DmgHud.NormalizePopupMode(mode);
	if (lang == "cn")
	{
		if (m == "kill") return "仅击杀+1";
		if (m == "skull") return "纯骷髅";
		return "伤害+骷髅";
	}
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
		local pm = (pmRaw == "kill") ? "k" : ((pmRaw == "skull") ? "s" : "a");
		local c = self.CFG.show_common_dmg ? 1 : 0;
		local s = self.CFG.show_si_dmg ? 1 : 0;
		return format("DmgHudDmg_%s_%d_%s_%d%d", tag, d, pm, c, s);
	}
	if (page == "dmg_style" || page == "text" || page == "style")
	{
		local r = self.CFG.show_target_hp ? 1 : 0;
		local o = self.GetStyle();
		local sz = (self.CFG.size_bias < 0) ? "s" : ((self.CFG.size_bias > 0) ? "l" : "m");
		return format("DmgHudDmgSt_%s_%d_%s_%s", tag, r, o, sz);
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
		self.SendClientCmd(p, "show_menu " + menuName + ";", delay);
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
		ClientPrint(p, 3, format("%s飘字 | %s1.%s开关:%s  %s2.%s内容:%s  %s3.%s目标:%s",
			cC,
			cO, cW, stCol(self.CFG.enabled, true),
			cO, cW, self.GetPopupModeLabel(self.CFG.popup_mode, "cn"),
			cO, cW, self.GetDmgTargetLabel("cn")));
		ClientPrint(p, 3, format("%s外观 | %s4.%s血环:%s  %s5.%s描边:%s  %s6.%s字号:%s",
			cC,
			cO, cW, stCol(self.CFG.show_target_hp, true),
			cO, cW, self.GetOutlineLabel(self.GetStyle(), "cn"),
			cO, cW, self.GetSizeLabel(self.CFG.size_bias, "cn")));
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
		ClientPrint(p, 3, format("%s系统 | %s13.%s菜单音:%s  %s14.%s语言:中文  %s重置:%s!dh reset",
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
	ClientPrint(p, 3, format("%s3D   | %s1.%sDmg:%s  %s2.%sMode:%s  %s3.%sTarget:%s",
		cC,
		cO, cW, stCol(self.CFG.enabled, false),
		cO, cW, self.GetPopupModeLabel(self.CFG.popup_mode, "en"),
		cO, cW, self.GetDmgTargetLabel("en")));
	ClientPrint(p, 3, format("%sLook | %s4.%sRing:%s  %s5.%sOut:%s  %s6.%sSize:%s",
		cC,
		cO, cW, stCol(self.CFG.show_target_hp, false),
		cO, cW, self.GetOutlineLabel(self.GetStyle(), "en"),
		cO, cW, self.GetSizeLabel(self.CFG.size_bias, "en")));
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
	ClientPrint(p, 3, format("%sSys  | %s13.%sUIVol:%s  %s14.%sLang:EN  %sReset:%s!dh reset",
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
	else if (choice == "3")
	{
		self.CFG.show_target_hp = !self.CFG.show_target_hp;
		self._lastUiSfx = self.CFG.show_target_hp ? "on" : "off";
		notice = (isCn ? "特感/Boss 血环 -> " : "HP Ring -> ") + onOff(self.CFG.show_target_hp, isCn);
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
	else if (choice == "11" || choice == "popup_mode" || choice == "mode" || choice == "content" || choice == "pm_all" || choice == "pm_kill" || choice == "pm_skull" || choice == "toggle_skull")
	{
		local curPm = self.NormalizePopupMode(self.CFG.popup_mode);
		local nxtPm = "all";
		if (choice == "pm_all" || choice == "pm_kill" || choice == "pm_skull")
		{
			nxtPm = choice.slice(3);
		}
		else if (choice == "toggle_skull")
		{
			nxtPm = (curPm == "skull") ? "all" : "skull";
		}
		else
		{
			nxtPm = (curPm == "all") ? "kill" : ((curPm == "kill") ? "skull" : "all");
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
		self.CFG.show_common_dmg = true;
		self.CFG.show_si_dmg = true;
		self.CFG.show_target_hp = true;
		self.CFG.outline = "light";
		self.CFG.size_bias = 0;
		self._lastUiSfx = "reset";
		self.PrecacheStyleAssets("light");
		self.EnsureWarmPool(16, 6);
		notice = isCn ? "3D 伤害飘字已全部恢复默认 (开 / 伤害+骷髅 / 全部 / 血环开 / 轻描边 / 中)" : "3D Damage settings reset to default";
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
		self.CFG.show_common_dmg = true;
		self.CFG.show_si_dmg = true;
		self.CFG.show_target_hp = true;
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
		self._lastUiSfx = "reset";
		self.PrecacheStyleAssets("light");
		notice = isCn ? "飘字样式已恢复默认 (轻描边 / 中 / 伤害+骷髅)" : "Floating text style reset to default (Light / Medium / Dmg+Skulls)";
	}
	else if (choice == "style_default")
	{
		self.CFG.outline = "light";
		self.CFG.size_bias = 0;
		self.CFG.popup_mode = "all";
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
			notice = format("飘字:%s(%s) 血环:%s 计数栏:%s(%s/%s) 描边:%s 字号:%s 打击反馈:%s 打击音量:%s 菜单音量:%s 火烧:%s | 本局击杀:%d",
				onOff(self.CFG.enabled, true),
				self.GetPopupModeLabel(self.CFG.popup_mode, "cn"),
				onOff(self.CFG.show_target_hp, true),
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
			notice = format("Dmg:%s(%s) HP:%s HUD:%s(%s/%s) Out:%s Size:%s HM:%s HitVol:%s UIVol:%s Fire:%s | Kills:%d",
				onOff(self.CFG.enabled, false),
				self.GetPopupModeLabel(self.CFG.popup_mode, "en"),
				onOff(self.CFG.show_target_hp, false),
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

::AAA_DmgHud.OnUserCmd <- function(player, rawArg)
{
	local self = ::AAA_DmgHud;
	local now = Time();
	if (rawArg == self._lastUccArg && (now - self._lastUccTime) < 0.04) return;
	self._lastUccTime = now;
	self._lastUccArg = rawArg;
	local p = self.IsHumanSurvivor(player) ? player : null;
	if (p == null)
	{
		try { local h = GetListenServerHost(); if (self.IsHumanSurvivor(h)) p = h; } catch (e) {}
	}
	if (p == null) return;
	local parts = split(rawArg, ",");
	if (parts.len() < 2) return;
	local action = strip(parts[1].tolower());
	if (action == "close")
	{
		self.PlayUiSfx(p, "off");
		return;
	}
	if (action == "open")
	{
		local openLang = self.CFG.menu_lang;
		if (parts.len() >= 3)
		{
			local reqL = strip(parts[2].tolower());
			if (reqL == "cn" || reqL == "en")
			{
				openLang = reqL;
				if (self.CFG.menu_lang != reqL)
				{
					self.CFG.menu_lang = reqL;
					self.SavePrefsToDisk();
				}
			}
		}
		self._menuLang[p.GetEntityIndex()] <- openLang;
		local openMenu = self.ResolvePopupMenuName("main", openLang);
		local uvOpen = self.NormalizeAudioVol(self.CFG.ui_vol, 50);
		if (uvOpen > 0)
		{
			self.PrecacheUiSfx(uvOpen);
			local openSnd = self.ResolveUiSfxPath("nav", uvOpen);
			self.SendClientCmd(p, (openSnd != null ? ("playgamesound " + openSnd + ";") : "") + "show_menu " + openMenu + ";", 0.0);
		}
		else
		{
			self.SendClientCmd(p, "show_menu " + openMenu + ";", 0.0);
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
};

::AAA_DmgHud.HandleUserCmdRaw <- function(player, arg)
{
	if (arg == null || typeof(arg) != "string") return false;
	local trimmed = strip(arg);
	if (trimmed.len() >= 3 && trimmed.slice(0, 3).tolower() == "dh,")
	{
		if ("AAA_DmgHud" in getroottable() && "OnUserCmd" in ::AAA_DmgHud)
		{
			::AAA_DmgHud.OnUserCmd(player, trimmed);
			return true;
		}
	}
	return false;
};

::AAA_DmgHud.HandleUserCmdVslib <- function(vplayer, argArray, rawArg)
{
	local ent = vplayer;
	if (vplayer != null && (typeof(vplayer) == "table" || typeof(vplayer) == "instance"))
	{
		try { if ("_ent" in vplayer) ent = vplayer._ent; } catch (e) {}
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
		if (self.CFG.menu_lang != "cn")
		{
			self.CFG.menu_lang = "cn";
			self.SavePrefsToDisk();
		}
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
		if (self.CFG.menu_lang != "en")
		{
			self.CFG.menu_lang = "en";
			self.SavePrefsToDisk();
		}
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
		ClientPrint(p, 5, format("[DmgHud %s] %s | mode=%s outline=%s hud=%s(%s:%s@%s) size=%d common=%s si=%s hp=%s | 击杀=%d 特感=%d 高危=%d 爆头=%d | 设置菜单:!dh / !dmghud",
			self.VERSION,
			self.CFG.enabled ? "ON" : "OFF",
			self.NormalizePopupMode(self.CFG.popup_mode),
			self.GetStyle(),
			self.CFG.hud_enabled ? "ON" : "OFF",
			self.CFG.hud_mode,
			self.CFG.hud_pos,
			self.CFG.hud_scale,
			self.CFG.size_bias,
			self.CFG.show_common_dmg ? "ON" : "OFF",
			self.CFG.show_si_dmg ? "ON" : "OFF",
			self.CFG.show_target_hp ? "ON" : "OFF",
			st.kills, st.siKills, st.hiKills, st.hs));
	}
	else if (txt == "!dmg skull" || txt == "!dmg skulls" || txt == "!dmg mode all" || txt == "!dmg mode kill" || txt == "!dmg mode skull" || txt == "!dmg num on" || txt == "!dmg num off" || txt == "!dmg numbers on" || txt == "!dmg numbers off")
	{
		local nxtPm = self.NormalizePopupMode(self.CFG.popup_mode);
		if (txt == "!dmg mode all" || txt == "!dmg num on" || txt == "!dmg numbers on") nxtPm = "all";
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
	else if (txt == "!dmg hp on")
	{
		self.CFG.show_target_hp = true;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 已开启特感/Tank 血量圆环 (已永久保存)");
	}
	else if (txt == "!dmg hp off")
	{
		self.CFG.show_target_hp = false;
		self.SavePrefsToDisk();
		ClientPrint(p, 5, "[DmgHud] 已关闭特感/Tank 血量圆环 (已永久保存)");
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
::AAA_DmgHud.EnsureHudProxyHook();
::AAA_DmgHud.EnsureThinker();
::AAA_DmgHud.EnsureHudGuard();
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.InitCampaignFromSave(); ::AAA_DmgHud.EnsureHitmarkerLoaded(); ::AAA_DmgHud.HydrateConnectedPlayers(); ::AAA_DmgHud.EnsureHooks(); ::AAA_DmgHud.EnsureThinker(); ::AAA_DmgHud.EnsureWarmPool(16, 6); ::AAA_DmgHud.UpdateScriptedHud(true); ::AAA_DmgHud.EnsureHudGuard();", 0.35);
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook();", 0.50);
::AAA_DmgHud.ScheduleCode("::AAA_DmgHud.InstallUserCmdHook(); ::AAA_DmgHud.UpdateScriptedHud(true);", 1.60);
printl("[AAA_DmgHud] Ready " + ::AAA_DmgHud.VERSION + " (120Hz 3D Sprite + 120Hz GPU Triple-Skull HUD)");

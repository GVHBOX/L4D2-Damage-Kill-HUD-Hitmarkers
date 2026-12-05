// COD MW19 3-Tier Fluid Hitmarker (White Hit / Red Headshot / Gold SI Kill) + 2D Audio
// Architecture v12 (120 FPS CurrentTime-delta + Phase Bias Proxy via hudlayout.res + name2):
//   - Type 1 (White Single X): ALL non-headshot hits (bullets, melee, fire burn, blasts, shove).
//   - Type 2 (Red Single X):   Headshot hits (CI / SI / Witch).
//   - Type 3 (Yellow Double):  Special Infected / Tank / Witch kills (overrides Red Headshot).
//   - Common Infected death events removed to keep horde spray rhythm clean.
// Chat commands: !hm (toggle), !hmtest (3-tier demo), !hmchk (inspect state)

if (!("AAA_Hitmarker" in getroottable()))
{
	::AAA_Hitmarker <- {
		CFG = {
			enabled = true,
			enable_visual = true,
			enable_sound = true,
			sound_volume = 50,
			ignore_fire_dot = false,
			fire_cooldown = 0.11,
			ignore_shove = false,
			sound_cooldown = 0.042,
			priority_hold = 0.05,
			snd_prefix = "loud/aaa_hitmarker",
			snd_body_files = [
				"hm_body_3.mp3",
				"hm_body_4.mp3",
				"hm_body_5.mp3",
				"hm_body_6.mp3",
				"hm_body_7.mp3",
				"hm_body_8.mp3",
				"hm_body_9.mp3",
				"hm_body_10.mp3",
			],
			snd_head_file = "hm_head.mp3",
			snd_si_kill_file = "hm_sikill.mp3",
			snd_body_pool = [
				"loud/aaa_hitmarker/hm_body_3.mp3",
				"loud/aaa_hitmarker/hm_body_4.mp3",
				"loud/aaa_hitmarker/hm_body_5.mp3",
				"loud/aaa_hitmarker/hm_body_6.mp3",
				"loud/aaa_hitmarker/hm_body_7.mp3",
				"loud/aaa_hitmarker/hm_body_8.mp3",
				"loud/aaa_hitmarker/hm_body_9.mp3",
				"loud/aaa_hitmarker/hm_body_10.mp3",
			],
			snd_head = "loud/aaa_hitmarker/hm_head.mp3",
			snd_si_kill = "loud/aaa_hitmarker/hm_sikill.mp3",
		},

		TIERS = {
			NONE = 0,
			BODY = 1,
			HEAD = 2,
			SI_KILL = 3,
		},

		_pointCmd = null,
		_sndIdx = { body = 0, head = 0, si = 0 },

		_pState = {},
		_markerCount = RandomInt(10, 800),
		_seq = 0,
		_lastBodySnd = 0.0,
		_lastHeadSnd = 0.0,
		_lastKillSnd = 0.0,
		_lastFireDot = -99.0,
		_lastTier = 0,
		_lastTierTime = 0.0,

		_flushScheduled = false,
		_pendingPlayer = null,
		_pendingTier = 0,
		_pendingHeadshot = false,
		_pendingSiKill = false,

		_dbgHits = 0,
		_dbgVis = 0,
		_dbgSnd = 0,
		_dbgInfHurt = 0,
		_dbgPlyHurt = 0,
		_dbgFirePassed = 0,
		_dbgFireBlocked = 0,
		_dbgLastNonFireType = 0,
		_dbgLastCmd = "",
		_precachedSounds = false,
		_precachedVols = {},
		_clearScheduled = false,
		_clearDeadline = 0.0,
	};
}
if (!("_pState" in ::AAA_Hitmarker)) ::AAA_Hitmarker._pState <- {};
if (!("_precachedSounds" in ::AAA_Hitmarker)) ::AAA_Hitmarker._precachedSounds <- false;
if (!("_precachedVols" in ::AAA_Hitmarker)) ::AAA_Hitmarker._precachedVols <- {};
if (!("_prevSoundVol" in ::AAA_Hitmarker)) ::AAA_Hitmarker._prevSoundVol <- 50;
if (!("sound_volume" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.sound_volume <- 50;
if (!("snd_prefix" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_prefix <- "loud/aaa_hitmarker";
if (!("snd_body_files" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_body_files <- [
				"hm_body_3.mp3",
				"hm_body_4.mp3",
				"hm_body_5.mp3",
				"hm_body_6.mp3",
				"hm_body_7.mp3",
				"hm_body_8.mp3",
				"hm_body_9.mp3",
				"hm_body_10.mp3",
];
if (!("snd_head_file" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_head_file <- "hm_head.mp3";
if (!("snd_si_kill_file" in ::AAA_Hitmarker.CFG)) ::AAA_Hitmarker.CFG.snd_si_kill_file <- "hm_sikill.mp3";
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

::AAA_Hitmarker.IsLocalHumanSurvivor <- function(ent)
{
	if (ent == null || !ent.IsValid()) return false;
	if (!ent.IsPlayer()) return false;
	if (!ent.IsSurvivor()) return false;
	if (IsPlayerABot(ent)) return false;
	return true;
};

::AAA_Hitmarker.EnsurePointCmd <- function()
{
	local self = ::AAA_Hitmarker;
	if (self._pointCmd != null && self._pointCmd.IsValid()) return self._pointCmd;
	local tname = "_aaa_hm_clientcmd";
	local ent = Entities.FindByName(null, tname);
	if (ent == null || !ent.IsValid())
	{
		try {
			ent = SpawnEntityFromTable("point_clientcommand", { targetname = tname });
		} catch (e) {
			printl("[AAA_Hitmarker] EnsurePointCmd ERR: " + e);
		}
	}
	self._pointCmd = ent;
	return ent;
};

::AAA_Hitmarker.SendClientCmd <- function(player, cmd, delay = 0.0)
{
	local self = ::AAA_Hitmarker;
	local pc = self.EnsurePointCmd();
	if (pc == null || !pc.IsValid()) return;
	local target = (player != null && player.IsValid()) ? player : GetListenServerHost();
	if (target == null || !target.IsValid()) return;
	DoEntFire("!self", "Command", cmd, delay, target, pc);
};

::AAA_Hitmarker.NormalizeVolume <- function(vol)
{
	local v = 50;
	try { v = vol.tointeger(); } catch (e) { v = 50; }
	if (v == 0 || v == 25 || v == 50 || v == 75 || v == 100) return v;
	return 50;
};

::AAA_Hitmarker.ResolveSoundPath <- function(fileName, volOverride = null)
{
	local self = ::AAA_Hitmarker;
	local v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
	if (v <= 0) return null;
	local sub = (v == 50 || v == 100) ? "" : ("v" + v + "/");
	return self.CFG.snd_prefix + "/" + sub + fileName;
};

::AAA_Hitmarker.NextSoundPath <- function(kind, volOverride = null)
{
	local self = ::AAA_Hitmarker;
	local v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
	if (v <= 0) return null;
	self.PrecacheAudio(v);
	if (kind == "si") return self.ResolveSoundPath(self.CFG.snd_si_kill_file, v);
	if (kind == "head") return self.ResolveSoundPath(self.CFG.snd_head_file, v);
	local arr = self.CFG.snd_body_files;
	local idx = self._sndIdx.body % arr.len();
	self._sndIdx.body = (idx + 1) % arr.len();
	return self.ResolveSoundPath(arr[idx], v);
};

::AAA_Hitmarker.BuildPlayCmd <- function(kind, volOverride = null)
{
	local self = ::AAA_Hitmarker;
	local v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
	if (v <= 0) return "";
	local sndPath = self.NextSoundPath(kind, v);
	if (sndPath == null) return "";
	if (v >= 75) return "playgamesound " + sndPath + ";playgamesound " + sndPath + ";";
	return "playgamesound " + sndPath + ";";
};

::AAA_Hitmarker.PrecacheAudio <- function(volOverride = null)
{
	local self = ::AAA_Hitmarker;
	local v = self.NormalizeVolume((volOverride != null) ? volOverride : self.CFG.sound_volume);
	if (v <= 0) return;
	local vKey = (v == 50 || v == 100) ? "base" : ("v" + v);
	if ((vKey in self._precachedVols) && self._precachedVols[vKey]) return;
	local files = clone self.CFG.snd_body_files;
	files.append(self.CFG.snd_head_file);
	files.append(self.CFG.snd_si_kill_file);
	foreach (fn in files)
	{
		local snd = self.ResolveSoundPath(fn, v);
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
	self._precachedVols[vKey] <- true;
	self._precachedSounds = true;
};

::AAA_Hitmarker.Init <- function()
{
	local self = ::AAA_Hitmarker;
	self.PrecacheAudio();
	self.EnsurePointCmd();
};

::AAA_Hitmarker.GetPlayerState <- function(player)
{
	local self = ::AAA_Hitmarker;
	if (player == null || !player.IsValid()) return null;
	local idx = player.GetEntityIndex();
	if (!(idx in self._pState))
	{
		self._pState[idx] <- {
			player = player,
			markerCount = RandomInt(10, 800),
			lastTier = 0,
			lastTierTime = 0.0,
			lastBodySnd = 0.0,
			lastHeadSnd = 0.0,
			lastKillSnd = 0.0,
			lastFireDot = -99.0,
			clearDeadline = 0.0,
			pendingTier = 0,
			pendingHeadshot = false,
			pendingSiKill = false,
		};
	}
	local st = self._pState[idx];
	st.player = player;
	return st;
};

::AAA_Hitmarker.CheckClearDecimal <- function()
{
	local self = ::AAA_Hitmarker;
	self._clearScheduled = false;
	if (!self.CFG.enabled || !self.CFG.enable_visual) return;
	local now = Time();
	local nextRem = -1.0;
	foreach (_, st in self._pState)
	{
		if (st.clearDeadline <= 0.0) continue;
		local rem = st.clearDeadline - now;
		if (rem > 0.02)
		{
			if (nextRem < 0.0 || rem < nextRem) nextRem = rem;
		}
		else
		{
			st.clearDeadline = 0.0;
			if (st.player != null && st.player.IsValid())
			{
				self.SendClientCmd(st.player, "name2 " + st.markerCount + ";", 0.0);
			}
		}
	}
	if (nextRem > 0.0)
	{
		self._clearScheduled = true;
		self.ScheduleCode("::AAA_Hitmarker.CheckClearDecimal()", nextRem + 0.02);
	}
};

::AAA_Hitmarker.Dispatch <- function(player, tier, isHeadshot, isSpecialKill)
{
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!self.IsLocalHumanSurvivor(player)) return;
	local st = self.GetPlayerState(player);
	if (st == null) return;

	self.Init();
	local now = Time();
	local cmd = "";

	if (self.CFG.enable_visual)
	{
		local allowVisual = (tier >= st.lastTier) || ((now - st.lastTierTime) >= self.CFG.priority_hold);
		if (allowVisual)
		{
			st.lastTier = tier;
			st.lastTierTime = now;
			self._lastTier = tier;
			self._lastTierTime = now;
			self._seq += 1;
			self._dbgVis += 1;
			st.markerCount = (st.markerCount % 899) + 1;
			self._markerCount = st.markerCount;
			local valStr = st.markerCount + "." + tier + "5";
			cmd += ("name2 " + valStr + ";");
			st.clearDeadline = now + 0.85;
			self._clearDeadline = st.clearDeadline;
			if (!self._clearScheduled)
			{
				self._clearScheduled = true;
				self.ScheduleCode("::AAA_Hitmarker.CheckClearDecimal()", 0.86);
			}
		}
	}

	local effVol = self.NormalizeVolume(self.CFG.sound_volume);
	if (self.CFG.enable_sound && effVol > 0)
	{
		local sndKind = null;
		if (tier == self.TIERS.SI_KILL || isSpecialKill)
		{
			if ((now - st.lastKillSnd) >= 0.055)
			{
				st.lastKillSnd = now;
				sndKind = "si";
			}
		}
		else if (tier == self.TIERS.HEAD || isHeadshot)
		{
			if ((now - st.lastHeadSnd) >= 0.045)
			{
				st.lastHeadSnd = now;
				sndKind = "head";
			}
		}
		else if ((now - st.lastBodySnd) >= self.CFG.sound_cooldown)
		{
			st.lastBodySnd = now;
			sndKind = "body";
		}
		if (sndKind != null)
		{
			local playCmd = self.BuildPlayCmd(sndKind, effVol);
			if (playCmd != "")
			{
				self._dbgSnd += 1;
				cmd += playCmd;
			}
		}
	}

	if (cmd != "")
	{
		self._dbgLastCmd = cmd;
		self.SendClientCmd(player, cmd, 0.0);
	}
};

::AAA_Hitmarker.DispatchByIndex <- function(entIdx, tier, isHeadshot, isSpecialKill)
{
	local self = ::AAA_Hitmarker;
	local p = null;
	try { p = EntIndexToHScript(entIdx); } catch (e) {}
	if (p == null || !p.IsValid())
	{
		try { p = GetListenServerHost(); } catch (e2) {}
	}
	if (p != null && p.IsValid()) self.Dispatch(p, tier, isHeadshot, isSpecialKill);
};

::AAA_Hitmarker.FlushTick <- function()
{
	local self = ::AAA_Hitmarker;
	self._flushScheduled = false;
	foreach (_, st in self._pState)
	{
		if (st.pendingTier <= 0) continue;
		local p = st.player;
		local t = st.pendingTier;
		local hs = st.pendingHeadshot;
		local si = st.pendingSiKill;
		st.pendingTier = 0;
		st.pendingHeadshot = false;
		st.pendingSiKill = false;
		if (p != null && p.IsValid() && t > 0)
		{
			self.Dispatch(p, t, hs, si);
		}
	}
};

::AAA_Hitmarker.QueueTrigger <- function(attacker, tier, isHeadshot = false, isSpecialKill = false)
{
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!self.IsLocalHumanSurvivor(attacker)) return;
	local st = self.GetPlayerState(attacker);
	if (st == null) return;

	self._dbgHits += 1;
	if (tier > st.pendingTier) st.pendingTier = tier;
	if (isHeadshot) st.pendingHeadshot = true;
	if (isSpecialKill) st.pendingSiKill = true;

	if (!self._flushScheduled)
	{
		self._flushScheduled = true;
		self.ScheduleCode("::AAA_Hitmarker.FlushTick()", 0.0);
	}
};

::AAA_Hitmarker.IsShoveDamage <- function(attacker, dmgType)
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

::AAA_Hitmarker.IsFireDotDamage <- function(dmgType, weapon = "")
{
	// Note: In L4D2 server.dll, bit 21 (0x200000) is DMG_MELEE (NOT HL2 DMG_SLOWBURN).
	// Real CEntityFlame/CInferno fire DOT always carries DMG_BURN (0x08; e.g. 0x10000008).
	if ((dmgType & 0x20000002) != 0) return false;
	if ((dmgType & 0x08) != 0) return true;
	local w = (weapon != null && typeof(weapon) == "string") ? weapon.tolower() : "";
	return (w == "entityflame" || w == "inferno" || w == "fire_cracker_blast" || w == "molotov");
};

::AAA_Hitmarker.CanHeadshotDamage <- function(dmgType, weapon = "", amt = 1)
{
	local self = ::AAA_Hitmarker;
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

::AAA_Hitmarker.AllowHurtEvent <- function(attacker, dmgType, weapon = "")
{
	local self = ::AAA_Hitmarker;
	if (self.CFG.ignore_shove && self.IsShoveDamage(attacker, dmgType)) return false;
	if (self.IsFireDotDamage(dmgType, weapon))
	{
		if (self.CFG.ignore_fire_dot)
		{
			self._dbgFireBlocked += 1;
			return false;
		}
		local now = Time();
		local st = self.GetPlayerState(attacker);
		local lastFd = (st != null) ? st.lastFireDot : self._lastFireDot;
		if ((now - lastFd) < self.CFG.fire_cooldown)
		{
			self._dbgFireBlocked += 1;
			return false;
		}
		if (st != null) st.lastFireDot = now;
		self._lastFireDot = now;
		self._dbgFirePassed += 1;
		return true;
	}
	self._dbgLastNonFireType = dmgType;
	return true;
};

::AAA_Hitmarker.TryTriggerHurt <- function(attacker, params, amtKey)
{
	local self = ::AAA_Hitmarker;
	local dmgType = ("type" in params) ? params.type : 0;
	local weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
	local amt = (amtKey in params) ? params[amtKey] : 1;
	// Allow shoves (DMG_CLUB 128) and CInferno fire ticks even when damage truncates to int 0
	if (amt <= 0 && (dmgType & 128) == 0 && !self.IsFireDotDamage(dmgType, weapon)) return;
	if (!self.AllowHurtEvent(attacker, dmgType, weapon)) return;

	local hg = ("hitgroup" in params) ? params.hitgroup : 0;
	local isHs = (hg == 1) && self.CanHeadshotDamage(dmgType, weapon, amt);
	self.QueueTrigger(attacker, isHs ? self.TIERS.HEAD : self.TIERS.BODY, isHs, false);
};

::AAA_Hitmarker.OnGameEvent_round_start <- function(params)
{
	local self = ::AAA_Hitmarker;
	self._pointCmd = null;
	self._pState = {};
	self._seq += 1;
	self._lastTier = 0;
	self._lastTierTime = 0.0;
	self._lastBodySnd = 0.0;
	self._lastHeadSnd = 0.0;
	self._lastKillSnd = 0.0;
	self._lastFireDot = -99.0;
	self._flushScheduled = false;
	self._pendingPlayer = null;
	self._pendingTier = 0;
	self._pendingHeadshot = false;
	self._pendingSiKill = false;
	self._dbgHits = 0;
	self._dbgVis = 0;
	self._dbgSnd = 0;
	self._dbgInfHurt = 0;
	self._dbgPlyHurt = 0;
	self._dbgFirePassed = 0;
	self._dbgFireBlocked = 0;
	self._dbgLastNonFireType = 0;
	self._dbgLastCmd = "";
	self._precachedSounds = false;
	self._precachedVols = {};
	self._clearScheduled = false;
	self._clearDeadline = 0.0;
	self.Init();
};

::AAA_Hitmarker.OnGameEvent_player_spawn <- function(params)
{
	local self = ::AAA_Hitmarker;
	if (!("userid" in params)) return;
	local p = GetPlayerFromUserID(params.userid);
	if (self.IsLocalHumanSurvivor(p))
	{
		self.Init();
		local st = self.GetPlayerState(p);
		local mc = (st != null) ? st.markerCount : self._markerCount;
		self.SendClientCmd(p, "name2 " + mc + ";", 0.15);
	}
};

::AAA_Hitmarker.OnGameEvent_infected_hurt <- function(params)
{
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!("attacker" in params)) return;
	local attacker = GetPlayerFromUserID(params.attacker);
	if (!self.IsLocalHumanSurvivor(attacker)) return;
	self._dbgInfHurt += 1;

	self.TryTriggerHurt(attacker, params, "amount");
};

::AAA_Hitmarker.OnGameEvent_player_hurt <- function(params)
{
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!("attacker" in params) || !("userid" in params)) return;
	local attacker = GetPlayerFromUserID(params.attacker);
	local victim = GetPlayerFromUserID(params.userid);
	if (!self.IsLocalHumanSurvivor(attacker)) return;
	if (victim == null || !victim.IsValid() || victim == attacker || victim.IsSurvivor()) return;
	if (victim.GetZombieType() == 8 && victim.IsIncapacitated()) return;
	self._dbgPlyHurt += 1;

	self.TryTriggerHurt(attacker, params, "dmg_health");
};

::AAA_Hitmarker.OnGameEvent_player_incapacitated <- function(params)
{
	// Tank death -> Tier 3 Gold Yellow SI Kill
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!("attacker" in params) || !("userid" in params)) return;
	local attacker = GetPlayerFromUserID(params.attacker);
	local victim = GetPlayerFromUserID(params.userid);
	if (!self.IsLocalHumanSurvivor(attacker)) return;
	if (victim == null || !victim.IsValid() || victim.GetZombieType() != 8) return;

	local weapon = ("weapon" in params && params.weapon != null) ? params.weapon : "";
	local dmgType = ("type" in params) ? params.type : 0;
	local isHs = self.CanHeadshotDamage(dmgType, weapon, 1) && (NetProps.GetPropInt(victim, "m_LastHitGroup") == 1);
	self.QueueTrigger(attacker, self.TIERS.SI_KILL, isHs, true);
};

::AAA_Hitmarker.OnGameEvent_player_death <- function(params)
{
	// ONLY Special Infected & Witch kills trigger Gold Yellow (CI deaths intentionally excluded!)
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!("attacker" in params)) return;
	local attacker = GetPlayerFromUserID(params.attacker);
	if (!self.IsLocalHumanSurvivor(attacker)) return;

	if ("userid" in params)
	{
		local victim = GetPlayerFromUserID(params.userid);
		if (victim == null || !victim.IsValid() || victim == attacker || victim.IsSurvivor()) return;
		if (victim.GetZombieType() == 8) return; // Tank handled in player_incapacitated
	}
	else if ("entityid" in params)
	{
		local ent = EntIndexToHScript(params.entityid);
		if (ent == null || !ent.IsValid() || ent.GetClassname() != "witch")
			return;
	}
	else
	{
		return;
	}

	local isHs = ("headshot" in params) && (params.headshot == true || params.headshot == 1);
	self.QueueTrigger(attacker, self.TIERS.SI_KILL, isHs, true);
};

::AAA_Hitmarker.OnGameEvent_witch_killed <- function(params)
{
	local self = ::AAA_Hitmarker;
	if (!self.CFG.enabled) return;
	if (!("userid" in params)) return;
	local attacker = GetPlayerFromUserID(params.userid);
	if (!self.IsLocalHumanSurvivor(attacker)) return;
	local oneShot = ("oneshot" in params) && (params.oneshot == true || params.oneshot == 1);
	self.QueueTrigger(attacker, self.TIERS.SI_KILL, oneShot, true);
};

::AAA_Hitmarker.RunQuickDemo <- function(p)
{
	local self = ::AAA_Hitmarker;
	if (!self.IsLocalHumanSurvivor(p)) return;
	local st = self.GetPlayerState(p);
	if (st != null) { st.lastTier = 0; st.lastTierTime = 0.0; }
	local idx = p.GetEntityIndex();
	self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 1, false, false)", 0.05);
	self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 2, true, false)", 0.40);
	self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 1, false, false)", 0.75);
	self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 3, false, true)", 1.45);
};

::AAA_Hitmarker.SyncPrefsToDmgHud <- function()
{
	local self = ::AAA_Hitmarker;
	local rt = getroottable();
	if ("AAA_DmgHud" in rt && typeof(rt.AAA_DmgHud) == "table")
	{
		local dh = rt.AAA_DmgHud;
		if ("CFG" in dh)
		{
			dh.CFG.hm_enabled <- self.CFG.enabled ? true : false;
			dh.CFG.hm_sound <- self.CFG.enable_sound ? true : false;
			dh.CFG.hm_vol <- self.NormalizeVolume(self.CFG.sound_volume);
		}
		if ("SavePrefsToDisk" in dh) dh.SavePrefsToDisk();
	}
};

::AAA_Hitmarker.OnGameEvent_player_say <- function(params)
{
	local self = ::AAA_Hitmarker;
	if (!("userid" in params) || !("text" in params)) return;
	local p = GetPlayerFromUserID(params.userid);
	if (!self.IsLocalHumanSurvivor(p)) return;
	local txt = strip(params.text.tolower());
	if (txt == "!hm")
	{
		self.CFG.enabled = !self.CFG.enabled;
		if (!self.CFG.enabled)
		{
			self._flushScheduled = false;
			self._clearScheduled = false;
			foreach (_, st in self._pState)
			{
				st.pendingTier = 0;
				st.pendingHeadshot = false;
				st.pendingSiKill = false;
				st.clearDeadline = 0.0;
				if (st.player != null && st.player.IsValid())
				{
					self.SendClientCmd(st.player, "name2 " + st.markerCount + ";", 0.0);
				}
			}
			local stP = self.GetPlayerState(p);
			self.SendClientCmd(p, "name2 " + ((stP != null) ? stP.markerCount : self._markerCount) + ";", 0.0);
		}
		self.SyncPrefsToDmgHud();
		if ("AAA_DmgHud" in getroottable() && "UpdateScriptedHud" in ::AAA_DmgHud) ::AAA_DmgHud.UpdateScriptedHud(true);
		ClientPrint(p, 5, self.CFG.enabled ? "[Hitmarker v0.2.1] Enabled (saved)" : "[Hitmarker v0.2.1] Disabled (saved)");
	}
	else if (txt == "!hmsfx" || txt == "!hmsound")
	{
		local curV = self.NormalizeVolume(self.CFG.sound_volume);
		if (self.CFG.enable_sound && curV > 0)
		{
			self._prevSoundVol <- curV;
			self.CFG.sound_volume = 0;
			self.CFG.enable_sound = false;
		}
		else
		{
			local restoreV = (("_prevSoundVol" in self) && self._prevSoundVol > 0) ? self.NormalizeVolume(self._prevSoundVol) : 50;
			if (restoreV <= 0) restoreV = 50;
			self.CFG.sound_volume = restoreV;
			self.CFG.enable_sound = true;
		}
		self.SyncPrefsToDmgHud();
		local vPct = self.NormalizeVolume(self.CFG.sound_volume);
		if (self.CFG.enable_sound && vPct > 0)
		{
			local pCmd = self.BuildPlayCmd("body", vPct);
			if (pCmd != "") self.SendClientCmd(p, pCmd, 0.0);
		}
		ClientPrint(p, 5, (self.CFG.enable_sound && vPct > 0) ? format("[Hitmarker v0.2.1] Hit SFX: ON (%d%%, saved)", vPct) : "[Hitmarker v0.2.1] Hit SFX: OFF (0%%, visual X kept, saved)");
	}
	else if (txt == "!hmfire")
	{
		self.CFG.ignore_fire_dot = !self.CFG.ignore_fire_dot;
		local rt = getroottable();
		if ("AAA_DmgHud" in rt && "CFG" in rt.AAA_DmgHud) rt.AAA_DmgHud.CFG.ignore_fire_dot = self.CFG.ignore_fire_dot;
		self.SyncPrefsToDmgHud();
		ClientPrint(p, 5, self.CFG.ignore_fire_dot ? "[Hitmarker v0.2.1] Fire DOT Hitmarker: OFF (saved)" : format("[Hitmarker v0.2.1] Fire DOT Hitmarker: ON (%.2fs, saved)", self.CFG.fire_cooldown));
	}
	else if (txt == "!hmchk")
	{
		local pc = (self._pointCmd != null && self._pointCmd.IsValid()) ? "OK" : "NULL";
		local n2 = Convars.GetClientConvarValue("name2", p.GetEntityIndex());
		ClientPrint(p, 5, "[HM v0.2.1] on=" + (self.CFG.enabled ? 1 : 0) + " sfx=" + (self.CFG.enable_sound ? 1 : 0) + " vol=" + self.NormalizeVolume(self.CFG.sound_volume) + "% pc=" + pc + " fire=" + (self.CFG.ignore_fire_dot ? 0 : 1) + " hits=" + self._dbgHits + " vis=" + self._dbgVis + " snd=" + self._dbgSnd + " n2=" + n2);
		ClientPrint(p, 5, "[HM v0.2.1] inf=" + self._dbgInfHurt + " ply=" + self._dbgPlyHurt + " fOk=" + self._dbgFirePassed + " fBlk=" + self._dbgFireBlocked + " nf=" + self._dbgLastNonFireType + " last=" + self._dbgLastCmd);
	}
	else if (txt == "!hmtest")
	{
		local nBody = self.CFG.snd_body_pool.len();
		ClientPrint(p, 5, "[Hitmarker v0.2.1] " + nBody + "-Way Drum Body -> Head MW Crunch -> SI Helmet Thump");
		local st = self.GetPlayerState(p);
		if (st != null) { st.lastTier = 0; st.lastTierTime = 0.0; }
		local idx = p.GetEntityIndex();
		for (local i = 0; i < nBody; i += 1)
		{
			local t = i * 0.22;
			if (i == 0) self.Dispatch(p, self.TIERS.BODY, false, false);
			else self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 1, false, false)", t);
		}
		self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 2, true, false)", nBody * 0.22 + 0.20);
		self.ScheduleCode("::AAA_Hitmarker.DispatchByIndex(" + idx + ", 3, false, true)", nBody * 0.22 + 0.62);
	}
};

::AAA_Hitmarker.PrimeHostConVar <- function()
{
	local self = ::AAA_Hitmarker;
	if (self._dbgHits > 0) return;
	self.Init();
	local p = null;
	local primedAny = false;
	while ((p = Entities.FindByClassname(p, "player")) != null)
	{
		if (self.IsLocalHumanSurvivor(p))
		{
			local st = self.GetPlayerState(p);
			self.SendClientCmd(p, "name2 " + ((st != null) ? st.markerCount : self._markerCount) + ";", 0.0);
			primedAny = true;
		}
	}
	if (!primedAny)
	{
		local host = null;
		try { host = GetListenServerHost(); } catch (e) {}
		if (self.IsLocalHumanSurvivor(host))
		{
			local stH = self.GetPlayerState(host);
			self.SendClientCmd(host, "name2 " + ((stH != null) ? stH.markerCount : self._markerCount) + ";", 0.0);
		}
	}
};

::AAA_Hitmarker.EnsureHooks <- function()
{
	local self = ::AAA_Hitmarker;
	__CollectEventCallbacks(self, "OnGameEvent_", "GameEventCallbacks", RegisterScriptGameEventListener);
};

::AAA_Hitmarker.EnsureHooks();
::AAA_Hitmarker.Init();
if ("AAA_DmgHud" in getroottable() && "ApplyHitmarkerPrefs" in ::AAA_DmgHud) ::AAA_DmgHud.ApplyHitmarkerPrefs();
::AAA_Hitmarker.ScheduleCode("::AAA_Hitmarker.EnsureHooks(); ::AAA_Hitmarker.PrimeHostConVar();", 0.35);
::AAA_Hitmarker.ScheduleCode("::AAA_Hitmarker.EnsureHooks()", 1.25);
printl("[AAA_Hitmarker] Ready v0.2.1 (8-way Drum Body SFX + Combat-Cut Mix)");

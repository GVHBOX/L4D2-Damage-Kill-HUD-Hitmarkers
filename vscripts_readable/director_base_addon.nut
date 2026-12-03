// Standalone Steam Workshop entrypoint (DamageHitmarkerHUD)
local mods = [
	"aaa_hitmarker",
	"aaa_dmg_hud",
];
foreach (modName in mods)
{
	try
	{
		IncludeScript(modName, getroottable());
	}
	catch (e)
	{
		printl("[DamageHitmarkerHUD/Director] Load failed (" + modName + "): " + e);
	}
}

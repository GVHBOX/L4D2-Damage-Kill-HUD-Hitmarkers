// Standalone Steam Workshop scriptedmode entrypoint (DamageHitmarkerHUD)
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
		printl("[DamageHitmarkerHUD/Mode] Load failed (" + modName + "): " + e);
	}
}

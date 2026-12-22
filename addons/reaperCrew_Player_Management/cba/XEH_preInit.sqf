[
	"reaperCrew_nvgEffect_enabled",
	"CHECKBOX",
	["Enhanced NVG Effect", "Applies a Modern Warfare style colour correction to NVGs"],
	["Reaper Crew - Player Management", "NVG"],
	true
] call cba_settings_fnc_init;

[
	"reaperCrew_radioSetup_disabled",
	"CHECKBOX",
	["Disable Radio Setup", "Stops Reaper Crew configuring radio presets, channels and PTT keys, so another framework can"],
	["Reaper Crew - Player Management", "Radio"],
	false,
	1
] call cba_settings_fnc_init;

// Purge Loadout arsenal button. Registered here so it also runs in Eden
call compileScript ["rc_assets_pack\addons\reaperCrew_Player_Management\functions\fn_initPurgeLoadout.sqf"];

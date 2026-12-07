/*
 * Author: Xeenenta
 * Configures the PRR based on the players group
 *
 * Arguments:
 * 0: 
 * 1: 
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call reapercrew_common_fnc_setPersonalACRESettingsServer
 *
 * Public: No
 */

// Only run this on a server
if (isServer) then {
	[{missionNamespace getVariable ["cba_settings_ready", false]}, {
		if (reaperCrew_radioSetup_disabled) exitWith {
			["Radio setup disabled by setting, skipping JIP ACRE auto-configuration"] call reapercrew_common_fnc_remoteLog;
		};

		["Starting JIP ACRE auto-configuration"] call reapercrew_common_fnc_remoteLog;
		[] remoteExec ["reapercrew_player_management_fnc_setPersonalACRESettingsLocal", 0, true];
	}] call CBA_fnc_waitUntilAndExecute;
};


/*
 * Author: Reaper Crew
 * Class init of the sentry turret (CBA extended init), on every machine, JIP included. Blocks the local player's UAV
 * terminal from connecting to it, starts its idle sweep and, on clients, drives its screens. On the server, adds the
 * destruction handler.
 *
 * Arguments:
 * 0: Turret <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_turret"];

[_turret] call reapercrew_sentryturret_fnc_sentryTurretIdle;

if (hasInterface) then {
	[_turret] call reapercrew_sentryturret_fnc_sentryTurretDisplay;
	[
		{ !isNull player },
		{
			params ["_turret"];
			player disableUAVConnectability [_turret, true];
		},
		[_turret]
	] call CBA_fnc_waitUntilAndExecute;
};

// MPKilled: ACE drag and carry move the turret's locality off the server, where a Killed handler would not fire.
if (isServer) then {
	_turret addMPEventHandler ["MPKilled", {
		params ["_turret"];
		if (!isServer) exitWith {};
		[reapercrew_sentryturret_fnc_sentryTurretKilled, [_turret]] call CBA_fnc_execNextFrame;
	}];
};

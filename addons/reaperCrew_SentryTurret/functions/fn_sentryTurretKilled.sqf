/*
 * Author: Reaper Crew
 * Replaces a destroyed sentry turret with its scrap pile on the surface below. The scrap is dead and handed to the
 * engine's remains collector, so the mission's wreck settings apply to it. Server only.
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
if (!isServer || { isNull _turret }) exitWith {};

private _start = getPosASL _turret;
private _dir = getDir _turret;
private _hits = lineIntersectsSurfaces [_start vectorAdd [0, 0, 0.5], _start vectorAdd [0, 0, -50], _turret, objNull, true, 1, "GEOM", "NONE"];
private _posASL = if (_hits isEqualTo []) then {
	[_start select 0, _start select 1, getTerrainHeightASL _start]
} else {
	(_hits select 0) select 0
};

{ _turret deleteVehicleCrew _x } forEach (crew _turret);
deleteVehicle _turret;

private _scrap = createVehicle ["reaperCrew_SentryTurret_Scrap", ASLToATL _posASL, [], 0, "CAN_COLLIDE"];
_scrap setDir _dir;
_scrap setPosASL _posASL;
_scrap setDamage 1;
addToRemainsCollector [_scrap];
diag_log format ["[RC Sentry] Turret destroyed at %1", _posASL];

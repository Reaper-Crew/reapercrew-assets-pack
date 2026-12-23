/*
 * Author: Reaper Crew
 * Drives the sentry turret's screens on this client: rounds remaining in amber, and status: SEARCH (green) while
 * sweeping, ENGAGE (red) after contact, EMPTY (amber) with no rounds. Redrawn twice a second when a value changes and
 * the player is within 50 m.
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

[{
	params ["_args", "_handle"];
	_args params ["_turret"];

	if (!alive _turret) exitWith { [_handle] call CBA_fnc_removePerFrameHandler; };
	if (isNull player || { player distance _turret > 50 }) exitWith {};

	private _rounds = 0;
	{
		if ((_x select 0) == "1000Rnd_762x51_Belt_T_Red") then { _rounds = _rounds + (_x select 2); };
	} forEach magazinesAllTurrets _turret;

	private _status = [_turret getVariable ["rc_sentry_status", "SEARCH"], "EMPTY"] select (_rounds == 0);
	private _count = str _rounds;
	while { count _count < 4 } do { _count = "0" + _count; };

	if ((_turret getVariable ["rc_sentry_shown", []]) isEqualTo [_count, _status]) exitWith {};
	_turret setVariable ["rc_sentry_shown", [_count, _status]];

	_turret setObjectTexture [0, format ['#(rgb,512,256,3)text(1,1,"EtelkaMonospacePro",0.45125,"#000000","#ffb000","%1")', _count]];
	private _colour = switch (_status) do {
		case "SEARCH": { "#30ff40" };
		case "ENGAGE": { "#ff2020" };
		default { "#ffb000" };
	};
	_turret setObjectTexture [1, format ['#(rgb,512,256,3)text(1,1,"EtelkaMonospacePro",0.315875,"#000000","%1","%2")', _colour, _status]];
}, 0.5, [_turret]] call CBA_fnc_addPerFrameHandler;

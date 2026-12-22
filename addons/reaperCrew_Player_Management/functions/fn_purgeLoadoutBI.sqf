/*
 * Author: Xeenenta
 * Asks for confirmation, then removes all gear, weapons and insignia from the
 * unit being edited in the BI arsenal and refreshes the arsenal.
 *
 * Arguments:
 * 0: BI arsenal display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] spawn reapercrew_player_management_fnc_purgeLoadoutBI
 *
 * Public: No
 */

params ["_display"];

private _confirmed = ["Remove all gear, weapons and insignia from this unit?", "Purge Loadout", true, true, _display] call BIS_fnc_guiMessage;
if (!_confirmed || {isNull _display}) exitWith {};

private _center = missionNamespace getVariable ["BIS_fnc_arsenal_center", player];

_center setUnitLoadout [[[], [], [], [], [], [], "", "", [], ["", "", "", "", "", ""]], false];

_center setVariable ["_fnc_setUnitInsignia_class", ""];
if (is3DEN) then {
	[_center, ""] call BIS_fnc_setUnitInsignia;
} else {
	[_center, ""] remoteExecCall ["BIS_fnc_setUnitInsignia", 0];
};

["ListSelectCurrent", [_display]] call BIS_fnc_arsenal;

diag_log format ["[RC Purge Loadout] Purged loadout of %1", _center];

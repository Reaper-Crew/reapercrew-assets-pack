/*
 * Author: Xeenenta
 * Asks for confirmation, then removes all gear, weapons and insignia from the
 * unit being edited in the ACE arsenal and refreshes the arsenal.
 *
 * Arguments:
 * 0: ACE arsenal display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] spawn reapercrew_player_management_fnc_purgeLoadoutAce
 *
 * Public: No
 */

params ["_display"];

private _confirmed = ["Remove all gear, weapons and insignia from this unit?", "Purge Loadout", true, true, _display] call BIS_fnc_guiMessage;
if (!_confirmed || {isNull _display}) exitWith {};

private _center = ace_arsenal_center;
private _oldItemCounts = call ace_arsenal_fnc_getLoadoutItemCounts;

_center setUnitLoadout [[[], [], [], [], [], [], "", "", [], ["", "", "", "", "", ""]], false];

if (is3DEN) then {
	[_center, ""] call BIS_fnc_setUnitInsignia;
} else {
	[_center, ""] remoteExecCall ["BIS_fnc_setUnitInsignia", 0];
};
ace_arsenal_currentInsignia = "";

[_display, -1, _oldItemCounts, call ace_arsenal_fnc_getLoadoutItemCounts] call ace_arsenal_fnc_fireItemsChangedEvent;
[true] call ace_arsenal_fnc_refresh;

diag_log format ["[RC Purge Loadout] Purged loadout of %1", _center];

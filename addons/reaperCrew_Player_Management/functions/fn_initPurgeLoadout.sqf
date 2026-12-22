/*
 * Author: Xeenenta
 * PreInit function. Adds a Purge Loadout button to the ACE and BI arsenals
 * when they are opened from Eden or Zeus.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call reapercrew_player_management_fnc_initPurgeLoadout
 *
 * Public: No
 */

if (!hasInterface) exitWith {};

diag_log format ["[RC Purge Loadout] Registering arsenal handlers (3DEN: %1)", is3DEN];

// ACE arsenal. ace_arsenal_moduleUsed is set by ZEN and the ACE Zeus module before the arsenal opens
["ace_arsenal_displayOpened", {
	params ["_display"];

	private _show = is3DEN || {!isNil "ace_arsenal_moduleUsed"};
	diag_log format ["[RC Purge Loadout] ACE arsenal opened. 3DEN: %1, Zeus module: %2, show button: %3", is3DEN, !isNil "ace_arsenal_moduleUsed", _show];
	if (!_show) exitWith {};

	private _menuBar = _display displayCtrl 10;
	(ctrlPosition _menuBar) params ["_x", "_y", "_w", "_h"];
	private _gap = _w / 100;
	private _gridH = _h / 7;

	private _button = _display ctrlCreate ["ctrlButton", -1];
	_button ctrlSetPosition [_x + _gap, _y - _h - _gridH, (_w - 7 * _gap) / 6, _h];
	_button ctrlSetText "Purge Loadout";
	_button ctrlSetTooltip "Remove all gear, weapons and insignia";
	_button ctrlSetBackgroundColor [0, 0, 0, 0.8];
	_button ctrlSetFontHeight (5 * _gridH);
	_button ctrlAddEventHandler ["ButtonClick", {
		[ctrlParent (_this select 0)] spawn (missionNamespace getVariable ["reapercrew_player_management_fnc_purgeLoadoutAce", compileScript ["rc_assets_pack\addons\reaperCrew_Player_Management\functions\fn_purgeLoadoutAce.sqf"]]);
	}];
	_button ctrlCommit 0;
}] call CBA_fnc_addEventHandler;

// BI arsenal. zen_common_arsenalCenter is set by ZEN when Zeus opens it
[missionNamespace, "arsenalOpened", {
	params ["_display"];

	private _show = is3DEN || {!isNull findDisplay 312} || {!isNil "zen_common_arsenalCenter"};
	diag_log format ["[RC Purge Loadout] BI arsenal opened. 3DEN: %1, curator display: %2, ZEN: %3, show button: %4", is3DEN, !isNull findDisplay 312, !isNil "zen_common_arsenalCenter", _show];
	if (!_show) exitWith {};

	private _importButton = _display displayCtrl 44149;
	(ctrlPosition _importButton) params ["_x", "_y", "_w", "_h"];

	// Created on the display, as the controls bar group clips anything above it
	private _group = ctrlParentControlsGroup _importButton;
	if (!isNull _group) then {
		(ctrlPosition _group) params ["_groupX", "_groupY"];
		_x = _x + _groupX;
		_y = _y + _groupY;
	};

	private _button = _display ctrlCreate ["RscButtonMenu", -1];
	_button ctrlSetPosition [_x, _y - _h - 0.005, _w, _h];
	_button ctrlSetText "PURGE LOADOUT";
	_button ctrlSetTooltip "Remove all gear, weapons and insignia";
	_button ctrlAddEventHandler ["ButtonClick", {
		[ctrlParent (_this select 0)] spawn (missionNamespace getVariable ["reapercrew_player_management_fnc_purgeLoadoutBI", compileScript ["rc_assets_pack\addons\reaperCrew_Player_Management\functions\fn_purgeLoadoutBI.sqf"]]);
	}];
	_button ctrlCommit 0;
}] call BIS_fnc_addScriptedEventHandler;

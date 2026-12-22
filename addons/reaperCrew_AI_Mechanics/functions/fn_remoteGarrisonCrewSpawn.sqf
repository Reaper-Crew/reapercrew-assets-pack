/*
* Author: Xeenenta
* Spawns a gunner in the main gunner seat of a static weapon or vehicle
*
* Arguments:
* 0: Vehicle <OBJECT>
* 1: Troop Arrays <ARRAY> - Array of [classnames, skill] pairs
* 2: Code to run on spawn <STRING>
* 3: Side of the spawned group <SIDE>
*
* Return Value:
* None
*
* Example:
* [_vehicle, [[["B_Soldier_GL_F"], 50]], "true", east] call reapercrew_ai_mechanics_fnc_remoteGarrisonCrewSpawn
*
* Public: No
*/

params ["_vehicle", "_troopArrays", "_codeOnSpawn", "_groupSide"];

// The seat may have been taken since dispatch
_hasFreeArmedGunner = (alive _vehicle) && {(fullCrew [_vehicle, "gunner", true]) findIf {
	_x params ["_unit", "", "", "_path"];
	isNull _unit && {((_vehicle weaponsTurret _path) findIf {
		!(_x isKindOf ["CarHorn", configFile >> "CfgWeapons"]) && {!(_x isKindOf ["SmokeLauncher", configFile >> "CfgWeapons"])}
	}) > -1}
} > -1};

if (!_hasFreeArmedGunner) exitWith {
	[format ["Garrison crew: %1 skipped, dead or no free armed gunner seat", typeOf _vehicle]] call reapercrew_common_fnc_remoteLog;
};

_selectedTroop = selectRandom _troopArrays;
_unitClass = selectRandom (_selectedTroop select 0);
_unitSkill = _selectedTroop select 1;

_group = createGroup [_groupSide, true];
// Local to this machine, so the engine deletes it once every member is dead
_group deleteGroupWhenEmpty true;
// Dynamic simulation is managed by the server, so enable it there. enableDynamicSimulation takes a global argument.
[_group, true] remoteExec ["enableDynamicSimulation", 2];

_unit = _group createUnit [_unitClass, getPosATL _vehicle, [], 0, "NONE"];
_unit setSkill (_unitSkill / 100);
_unit disableAI "RADIOPROTOCOL";
// Set on the server so the server stops treating this unit as an activator that wakes other groups
[_unit, false] remoteExec ["triggerDynamicSimulation", 2];
[_unit, "ACE_NoVoice"] remoteExec ["setSpeaker", 0, _unit];
_unit moveInGunner _vehicle;

[format ["Garrison crew: %1 crewed with %2", typeOf _vehicle, _unitClass]] call reapercrew_common_fnc_remoteLog;

// Run extra code
_codeCompile = compile format ['params ["_thisGroup"]; %1', _codeOnSpawn];
[_group] call _codeCompile;

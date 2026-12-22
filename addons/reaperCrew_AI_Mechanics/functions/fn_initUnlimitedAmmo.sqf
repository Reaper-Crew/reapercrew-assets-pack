/*
* Author: Xeenenta
* Applies unlimited ammo to all vehicles synchronised to this module.
*
* Arguments:
* 0: Logic <LOGIC>
* 1: Synchronised Units <ARRAY>
* 2: Activated <BOOL>
*
* Return Value:
* None
*
* Example:
* [_logic] call reapercrew_ai_mechanics_fnc_initUnlimitedAmmo
*
* Public: No
*/

_logic = param [0, objNull, [objNull]];
_units = param [1, [], [[]]];
_activated = param [2, true, [true]];

if (!isServer) exitWith {};

_syncedVehicles = synchronizedObjects _logic;

{
	if (_x isKindOf "AllVehicles" && !(_x isKindOf "Man")) then {
		[_x] call reapercrew_ai_mechanics_fnc_applyUnlimitedAmmo;
	};
} forEach _syncedVehicles;

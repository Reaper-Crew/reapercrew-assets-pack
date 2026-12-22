/*
* Author: Xeenenta
* Gives a vehicle unlimited ammo. The Fired EH runs where the vehicle is
* local and setVehicleAmmo has local effect, so the EH is added on all
* machines via remoteExec with JIP to handle locality transfers.
*
* Arguments:
* 0: Vehicle <OBJECT>
*
* Return Value:
* None
*
* Example:
* [_vehicle] call reapercrew_ai_mechanics_fnc_applyUnlimitedAmmo
*
* Public: No
*/

params [["_vehicle", objNull, [objNull]]];

if (!isServer || {isNull _vehicle}) exitWith {};

[_vehicle, {
	params ["_vehicle"];
	_vehicle addEventHandler ["Fired", {
		(_this select 0) setVehicleAmmo 1;
	}];
}] remoteExec ["call", 0, _vehicle];

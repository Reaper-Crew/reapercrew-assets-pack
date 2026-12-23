/*
 * Author: Reaper Crew
 * Deploys a carried sentry turret at a point, using the carried item with the most rounds.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Position <ARRAY> (ASL)
 * 2: Direction <NUMBER>
 *
 * Return Value:
 * Deployment requested <BOOL>
 *
 * Public: No
 */

params ["_player", "_posASL", "_dir"];
private _counts = ((magazinesAmmo _player) select { (_x select 0) == "reaperCrew_SentryTurret_Item" }) apply { _x select 1 };
if (_counts isEqualTo []) exitWith { false };

_counts sort false;
private _count = _counts deleteAt 0;
_player removeMagazines "reaperCrew_SentryTurret_Item";
{ _player addMagazine ["reaperCrew_SentryTurret_Item", _x] } forEach _counts;

["rc_sentry_placeRequest", [_player, _posASL, _dir, _count - 1]] call CBA_fnc_serverEvent;
true

/*
 * Author: Reaper Crew
 * Asks the server to pick up a placed sentry turret. The server deletes it and grants the inventory item with the
 * turret's remaining rounds.
 *
 * Arguments:
 * 0: Turret <OBJECT>
 * 1: Player <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [cursorObject, player] call reapercrew_sentryturret_fnc_sentryTurretPickUp
 *
 * Public: Yes
 */

params ["_turret", "_player"];
["rc_sentry_pickUpRequest", [_turret, _player]] call CBA_fnc_serverEvent;

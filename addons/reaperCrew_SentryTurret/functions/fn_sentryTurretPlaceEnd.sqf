/*
 * Author: Reaper Crew
 * Ends sentry turret placement and removes the preview. On confirm, the player places the turret at the previewed
 * point over a 5 second progress bar, which fails if the player moves more than 3 m away or loses the item.
 *
 * Arguments:
 * 0: Player <OBJECT>
 * 1: Confirm <BOOL>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_player", "_confirm"];
if (isNull (missionNamespace getVariable ["rc_sentry_preview", objNull])) exitWith {};

deleteVehicle rc_sentry_preview;
rc_sentry_preview = objNull;
[rc_sentry_placePFH] call CBA_fnc_removePerFrameHandler;
call ace_interaction_fnc_hideMouseHint;
[_player, "DefaultAction", rc_sentry_placeAction] call ace_common_fnc_removeActionEventHandler;
(findDisplay 46) displayRemoveEventHandler ["MouseButtonDown", rc_sentry_placeMouse];
(findDisplay 46) displayRemoveEventHandler ["MouseZChanged", rc_sentry_placeScroll];
[_player, "forceWalk", "rc_sentry", false] call ace_common_fnc_statusEffect_set;
[_player, "blockThrow", "rc_sentry", false] call ace_common_fnc_statusEffect_set;

if (!_confirm) exitWith {};

[
	5,
	[_player, rc_sentry_placePos, rc_sentry_placeDir],
	{
		(_this select 0) params ["_player", "_posASL", "_dir"];
		[_player, _posASL, _dir] call reapercrew_sentryturret_fnc_sentryTurretDeploy;
	},
	{},
	"Placing sentry turret...",
	{
		(_this select 0) params ["_player", "_posASL"];
		alive _player
			&& { _player distance2D (ASLToAGL _posASL) < 3 }
			&& { (magazinesAmmo _player) findIf { (_x select 0) == "reaperCrew_SentryTurret_Item" } > -1 }
	}
] call ace_common_fnc_progressBar;

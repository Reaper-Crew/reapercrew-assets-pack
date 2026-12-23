/*
 * Author: Reaper Crew
 * Starts placing a carried sentry turret: a local preview of the turret sits on the surface 1.5 m in front of the
 * player, facing the player's direction turned by the scroll wheel (5 degrees a step). Left click confirms and starts a
 * 5 second placement; right click cancels. The player walks while placing. The drop point is found by a ray down
 * through geometry.
 *
 * Arguments:
 * 0: Player <OBJECT>
 *
 * Return Value:
 * Placement started <BOOL>
 *
 * Example:
 * [player] call reapercrew_sentryturret_fnc_sentryTurretPlace
 *
 * Public: Yes
 */

params ["_player"];
if (!isNull (missionNamespace getVariable ["rc_sentry_preview", objNull])) exitWith { false };
if ((magazinesAmmo _player) findIf { (_x select 0) == "reaperCrew_SentryTurret_Item" } == -1) exitWith { false };

private _preview = createSimpleObject ["rc_assets_pack\addons\reaperCrew_SentryTurret\data\SentryTurret\SentryTurret_preview.p3d", [0, 0, 0], true];
rc_sentry_preview = _preview;
rc_sentry_placePos = getPosASL _player;
rc_sentry_placeDir = getDir _player;
rc_sentry_placeTurn = 0;

[_player, "forceWalk", "rc_sentry", true] call ace_common_fnc_statusEffect_set;
[_player, "blockThrow", "rc_sentry", true] call ace_common_fnc_statusEffect_set;

rc_sentry_placePFH = [{
	params ["_args", "_handle"];
	_args params ["_player", "_preview"];

	if (
		!alive _player
		|| { !isNull objectParent _player }
		|| { _player getVariable ["ACE_isUnconscious", false] }
		|| { (magazinesAmmo _player) findIf { (_x select 0) == "reaperCrew_SentryTurret_Item" } == -1 }
	) exitWith { [_player, false] call reapercrew_sentryturret_fnc_sentryTurretPlaceEnd; };

	private _front = AGLToASL (_player modelToWorld [0, 1.5, 0]);
	private _hits = lineIntersectsSurfaces [_front vectorAdd [0, 0, 1.5], _front vectorAdd [0, 0, -3], _player, _preview, true, 1, "GEOM", "NONE"];
	private _posASL = if (_hits isEqualTo []) then {
		[_front select 0, _front select 1, getTerrainHeightASL _front]
	} else {
		(_hits select 0) select 0
	};
	private _dir = getDir _player + rc_sentry_placeTurn;
	_preview setPosASL _posASL;
	_preview setDir (_dir + 180);		// vehicle models are reversed; a simple object of one faces back
	rc_sentry_placePos = _posASL;
	rc_sentry_placeDir = _dir;
}, 0, [_player, _preview]] call CBA_fnc_addPerFrameHandler;

["Place", "Cancel", "Rotate"] call ace_interaction_fnc_showMouseHint;

rc_sentry_placeAction = [_player, "DefaultAction", { !isNull rc_sentry_preview }, {
	[_this select 1, true] call reapercrew_sentryturret_fnc_sentryTurretPlaceEnd;
}] call ace_common_fnc_addActionEventHandler;

rc_sentry_placeMouse = (findDisplay 46) displayAddEventHandler ["MouseButtonDown", {
	if ((_this select 1) == 1) then { [ACE_player, false] call reapercrew_sentryturret_fnc_sentryTurretPlaceEnd; };
}];

rc_sentry_placeScroll = (findDisplay 46) displayAddEventHandler ["MouseZChanged", {
	rc_sentry_placeTurn = rc_sentry_placeTurn + (_this select 1) * 5;
	true
}];

true

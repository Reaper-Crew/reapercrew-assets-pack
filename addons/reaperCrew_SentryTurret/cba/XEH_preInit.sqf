// Sentry turret placement and pick-up. Server handles the create and delete; clients raise requests through CBA.
// Rounds passed between machines are the rounds in the turret; the item holds one more.

if (isServer) then {
	["rc_sentry_placeRequest", {
		params ["_player", "_posASL", "_dir", "_rounds"];
		private _class = switch (side group _player) do {
			case west: { "reaperCrew_SentryTurret_B" };
			case east: { "reaperCrew_SentryTurret_O" };
			case independent: { "reaperCrew_SentryTurret_I" };
			default { "" };
		};
		if (_class == "") exitWith {
			diag_log format ["[RC Sentry] Place refused: %1 is on side %2", name _player, side group _player];
			["rc_sentry_placeRefused", [_player, _rounds], _player] call CBA_fnc_targetEvent;
		};
		private _turret = createVehicle [_class, ASLToATL _posASL, [], 0, "CAN_COLLIDE"];
		_turret setDir _dir;
		_turret setPosASL _posASL;
		createVehicleCrew _turret;
		{ _x setSkill 1 } forEach (crew _turret);
		_turret setMagazineTurretAmmo ["1000Rnd_762x51_Belt_T_Red", _rounds, [0]];
		diag_log format ["[RC Sentry] %1 placed %2 at %3 with %4 rounds", name _player, _class, _posASL, _rounds];
	}] call CBA_fnc_addEventHandler;

	["rc_sentry_pickUpRequest", {
		params ["_turret", "_player"];
		if (isNull _turret || { !alive _turret } || { !isNull attachedTo _turret }) exitWith {};
		if (_turret getVariable ["rc_sentry_taken", false]) exitWith {};
		_turret setVariable ["rc_sentry_taken", true];
		private _rounds = (_turret magazineTurretAmmo ["1000Rnd_762x51_Belt_T_Red", [0]]) max 0;
		private _posASL = getPosASL _turret;
		private _dir = getDir _turret;
		{ _turret deleteVehicleCrew _x } forEach (crew _turret);
		deleteVehicle _turret;
		diag_log format ["[RC Sentry] %1 picked up a turret at %2 with %3 rounds", name _player, _posASL, _rounds];
		["rc_sentry_pickUpGrant", [_player, _rounds, _posASL, _dir], _player] call CBA_fnc_targetEvent;
	}] call CBA_fnc_addEventHandler;
};

if (hasInterface) then {
	["rc_sentry_pickUpGrant", {
		params ["_player", "_rounds", "_posASL", "_dir"];
		if (_player canAdd "reaperCrew_SentryTurret_Item") then {
			_player addMagazine ["reaperCrew_SentryTurret_Item", _rounds + 1];
		} else {
			["rc_sentry_placeRequest", [_player, _posASL, _dir, _rounds]] call CBA_fnc_serverEvent;
		};
	}] call CBA_fnc_addEventHandler;

	["rc_sentry_placeRefused", {
		params ["_player", "_rounds"];
		hint "Your side cannot deploy the sentry turret.";
		if (_player canAdd "reaperCrew_SentryTurret_Item") then {
			_player addMagazine ["reaperCrew_SentryTurret_Item", _rounds + 1];
		} else {
			private _holder = createVehicle ["GroundWeaponHolder", getPosATL _player, [], 0, "CAN_COLLIDE"];
			_holder addMagazineAmmoCargo ["reaperCrew_SentryTurret_Item", 1, _rounds + 1];
		};
	}] call CBA_fnc_addEventHandler;

	// A player's new unit (respawn or unit switch) is blocked from every live sentry turret.
	["unit", {
		params ["_unit"];
		{
			_unit disableUAVConnectability [_x, true];
		} forEach (vehicles select { _x isKindOf "reaperCrew_SentryTurret_base" });
	}] call CBA_fnc_addPlayerEventHandler;

	private _pickUp = [
		"rc_sentry_pickUp",
		"Pick up sentry turret",
		"",
		{ [_target, _player] call reapercrew_sentryturret_fnc_sentryTurretPickUp; },
		{ alive _target && { isNull attachedTo _target } && { _player canAdd "reaperCrew_SentryTurret_Item" } }
	] call ace_interact_menu_fnc_createAction;
	["reaperCrew_SentryTurret_base", 0, ["ACE_MainActions"], _pickUp, true] call ace_interact_menu_fnc_addActionToClass;

	private _place = [
		"rc_sentry_place",
		"Place sentry turret",
		"",
		{ [_player] call reapercrew_sentryturret_fnc_sentryTurretPlace; },
		{ isNull objectParent _player && { isNull (missionNamespace getVariable ["rc_sentry_preview", objNull]) } && { (magazinesAmmo _player) findIf { (_x select 0) == "reaperCrew_SentryTurret_Item" } > -1 } }
	] call ace_interact_menu_fnc_createAction;
	["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _place, true] call ace_interact_menu_fnc_addActionToClass;
};

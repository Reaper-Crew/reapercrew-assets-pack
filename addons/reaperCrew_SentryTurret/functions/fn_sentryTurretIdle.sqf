/*
 * Author: Reaper Crew
 * Idle sweep of the sentry turret, run on every machine and acting only where the gunner is local. Contact is firing, an
 * attack target or an enemy seen in the last 5 seconds. After 30 seconds without contact (and from placement), the gunner
 * sweeps 60 degrees either side of the turret's front at 15 degrees a second, and the turret beeps every 3 seconds.
 * Contact during a sweep plays the target acquired sound and sets the status ENGAGE; the sweep resuming after contact
 * plays the standby sound. Each sweep start sets the status SEARCH.
 *
 * Arguments:
 * 0: Turret <OBJECT>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params ["_turret"];

_turret addEventHandler ["Fired", { (_this select 0) setVariable ["rc_sentry_lastContact", time]; }];

[{
	params ["_args", "_handle"];
	_args params ["_turret"];

	if (!alive _turret) exitWith { [_handle] call CBA_fnc_removePerFrameHandler; };

	private _gunner = gunner _turret;
	if (!alive _gunner || { !local _gunner }) exitWith { _turret setVariable ["rc_sentry_sweeping", false]; };

	if (!isNull (getAttackTarget _gunner) || { (_gunner targets [true, 0, [], 5]) isNotEqualTo [] }) then {
		_turret setVariable ["rc_sentry_lastContact", time];
	};
	private _idle = time - (_turret getVariable ["rc_sentry_lastContact", -1e6]) >= 30;

	if (!_idle) exitWith {
		if (_turret getVariable ["rc_sentry_sweeping", false]) then {
			_turret setVariable ["rc_sentry_sweeping", false];
			_turret setVariable ["rc_sentry_engaged", true];
			_turret setVariable ["rc_sentry_status", "ENGAGE", true];
			_gunner doWatch objNull;
			playSound3D ["rc_assets_pack\addons\reaperCrew_SentryTurret\sounds\sentry_acquired.ogg", _turret, false, getPosASL _turret, 1.5, 1, 50];
		};
	};

	private _offset = _turret getVariable ["rc_sentry_sweepOffset", 0];
	private _step = _turret getVariable ["rc_sentry_sweepStep", 1.5];

	// Starting a sweep: continue from where the gun points, clamped to the arc.
	if !(_turret getVariable ["rc_sentry_sweeping", false]) then {
		_turret setVariable ["rc_sentry_sweeping", true];
		_turret setVariable ["rc_sentry_status", "SEARCH", true];
		private _weaponDir = _turret weaponDirection "reaperCrew_Sentry_Minigun";
		private _rel = ((_weaponDir select 0) atan2 (_weaponDir select 1)) - getDir _turret;
		_offset = (((_rel + 540) mod 360) - 180) max -60 min 60;
		if (_turret getVariable ["rc_sentry_engaged", false]) then {
			_turret setVariable ["rc_sentry_engaged", false];
			_turret setVariable ["rc_sentry_nextBeep", time + 1.5];
			playSound3D ["rc_assets_pack\addons\reaperCrew_SentryTurret\sounds\sentry_standby.ogg", _turret, false, getPosASL _turret, 1.5, 1, 50];
		};
	};

	_offset = _offset + _step;
	if (abs _offset >= 60) then {
		_offset = _offset max -60 min 60;
		_step = -_step;
	};
	_turret setVariable ["rc_sentry_sweepOffset", _offset];
	_turret setVariable ["rc_sentry_sweepStep", _step];

	private _dir = getDir _turret + _offset;
	_gunner doWatch ASLToAGL ((getPosASL _turret) vectorAdd [100 * sin _dir, 100 * cos _dir, 0.8]);

	if (time >= (_turret getVariable ["rc_sentry_nextBeep", 0])) then {
		_turret setVariable ["rc_sentry_nextBeep", time + 3];
		playSound3D ["rc_assets_pack\addons\reaperCrew_SentryTurret\sounds\sentry_search.ogg", _turret, false, getPosASL _turret, 1.5, 1, 50];
	};
}, 0.1, [_turret]] call CBA_fnc_addPerFrameHandler;

/*
 * Author: Xeenenta
 * Activates the suppress position module. Each synchronised gunner independently
 * selects random visible infantry players in the trigger zone and fires suppressive bursts at them.
 *
 * Arguments:
 * 0: Trigger Object <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [thisTrigger] call reapercrew_ai_mechanics_fnc_activateSuppressPosition
 *
 * Public: No
 */

params ["_triggerObject"];

["Activated position suppression mechanic"] call reapercrew_common_fnc_remoteLog;

_syncGunners = _triggerObject getVariable ["_syncGunners", []];

// Brief delay before suppression begins
sleep 10;

// Spawn an independent loop for each gunner
{
	[_triggerObject, _x] spawn {
		params ["_triggerObject", "_gunner"];

		while { triggerActivated _triggerObject && alive _gunner } do {
			// A synchronised static weapon or vehicle sees through its gunner
			_observer = [gunner _gunner, _gunner] select (_gunner isKindOf "CAManBase");
			_visiblePlayers = [];

			// Targets are infantry on the ground whose head or centre mass the gunner can see
			if (alive _observer) then {
				_eye = eyePos _observer;
				_gunnerVehicle = vehicle _observer;
				_visiblePlayers = (allPlayers inAreaArray _triggerObject) select {
					alive _x
					&& {isNull objectParent _x}
					&& {isTouchingGround _x}
					&& {
						([_gunnerVehicle, "VIEW", _x] checkVisibility [_eye, eyePos _x]) > 0.3
						|| {([_gunnerVehicle, "VIEW", _x] checkVisibility [_eye, aimPos _x]) > 0.3}
					}
				};
			};

			if (_visiblePlayers isNotEqualTo []) then {
				_randomPlayer = selectRandom _visiblePlayers;
				[_gunner, getPosATL _randomPlayer, ([1, 10] call BIS_fnc_randomInt), 5, unitPos _gunner] call zen_ai_fnc_suppressiveFire;
			};

			sleep ([1, 10] call BIS_fnc_randomInt);
		};
	};
} forEach _syncGunners;

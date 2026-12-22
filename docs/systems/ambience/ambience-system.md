# Ambience System

## Overview

The Ambience System adds ambient environmental effects that run automatically during play. It currently offers one module, **Ambient CAS** (Close Air Support), which generates recurring AI air strikes within a defined area to give the impression of an active battlefield without scripting.

Strikes use `BIS_fnc_moduleCAS` and run entirely on the server. The module supports proximity gating (strikes fire only when players are nearby), player avoidance (strikes land away from players as near misses) and configurable timing.

## Quick Start

1. Open Eden Editor and navigate to `Systems (F5) > Modules > Reaper Crew - Ambience`
2. Place an **Ambient CAS** module where strikes should occur
3. Resize the module's area to cover the strike zone (default 500m x 500m)
4. Configure attributes as needed (aircraft class, strike type, timing, etc.)
5. Preview or play the mission; strikes begin automatically when players enter the area

---

## Ambient CAS Module

| Editor Name | Classname |
|-------------|-----------|
| Ambient CAS | `reaperCrew_moduleAmbientCAS` |

The Ambient CAS module runs a repeating loop of AI air strikes within its area. It creates a trigger at its position matching its area size and shape. The loop starts when any player enters the trigger and stops when all players leave.

### Attributes

| Attribute | Type | Default | Description |
|-----------|------|---------|-------------|
| Aircraft Classname | String | `"B_Plane_CAS_01_F"` | Aircraft used for strikes. Any aircraft class valid for `BIS_fnc_moduleCAS` works. |
| Strike Type | Number | `1` | CAS type passed to `BIS_fnc_moduleCAS`. `0` = gun run, `1` = bomb run, `2` = rockets. |
| Strike Direction | Number | `0` | Direction of the attack run in degrees (0-360). |
| Proximity Check | Boolean | `true` | When enabled, strikes only execute while at least one player is within the proximity range. Saves performance when no one is nearby. |
| Proximity Range (m) | Number | `2000` | Players must be within this 2D distance of the module for strikes to fire. Only used with Proximity Check enabled. |
| Avoid Players | Boolean | `false` | When enabled, the system tries to place strikes away from players as near misses. |
| Avoid Radius (m) | Number | `500` | Minimum 2D distance from any player for a strike position. Only used with Avoid Players enabled. |
| Delay Min (s) | Number | `30` | Minimum seconds between strikes. |
| Delay Max (s) | Number | `180` | Maximum seconds between strikes. |

### Area Configuration

The module supports Eden's built-in area tools:

- Resizable area: drag the area handles in Eden to define the strike zone
- Shape selection: rectangle or ellipse
- Default size is 500m x 500m

Strike positions are picked at random within this area using `BIS_fnc_randomPosTrigger`.

### Behaviour

1. On mission start, the server reads module attributes and creates an activation trigger matching the module's area
2. When any player enters the trigger area, the strike loop activates
3. Each iteration:
   - If **Proximity Check** is enabled, the system checks that at least one player is within the proximity range. If not, it skips the strike and waits for the next delay interval
   - A random position within the trigger area is selected
   - If **Avoid Players** is enabled, the system makes up to 5 attempts to find a position at least **Avoid Radius** metres from all players. If none succeeds, it falls back to the last generated position
   - A temporary invisible laser target is created at the strike position with the configured aircraft class and strike type
   - `BIS_fnc_moduleCAS` is called to execute the strike
   - The laser target is removed after 10 seconds
4. The system waits a random duration between **Delay Min** and **Delay Max** before the next strike
5. When all players leave the trigger area, the loop exits and logs deactivation

### Eden Setup - Step by Step

1. Press **F5** to open the Systems panel
2. Expand **Reaper Crew - Ambience**
3. Double-click **Ambient CAS** to place the module
4. Drag the area handles to cover the strike zone
5. Double-click the module to open attributes:
   - Set **Aircraft Classname** to an aircraft suited to your scenario faction (e.g. `"O_Plane_CAS_01_F"` for OPFOR)
   - Choose a **Strike Type**: `0` for gun runs (strafing), `1` for bomb runs, `2` for rockets
   - Set **Strike Direction** to the expected approach direction
   - Enable **Proximity Check** if the strike zone is far from player spawn (recommended for performance)
   - Enable **Avoid Players** and set an **Avoid Radius** for near misses that don't kill players
   - Adjust **Delay Min/Max** to control intensity; shorter delays mean heavier bombardment

### Usage Scenarios

Battlefield ambience (safe for players):
- Enable **Avoid Players** with a 500m+ radius
- Set a large strike area (1000m+)
- Use moderate delays (60-180s)
- Gives the sound and sight of an active warzone without endangering players

Active CAS threat:
- Disable **Avoid Players**
- Use a smaller, focused area around an objective
- Use shorter delays (30-60s)
- Players must move through the area under fire

Background bombardment:
- Enable **Proximity Check** with a large range
- Place the module in a distant area visible from player positions
- Use bomb runs (type `1`) for dramatic explosions

---

## Worked Example: Shattered Frontline Approach

The players' route to the objective crosses an active frontline. Friendly and enemy air trade strikes in the distance as the players pass, without ever hitting them.

Eden setup:

1. Place an **Ambient CAS** module over the contested valley the players will skirt, and resize its area to roughly 1200m x 800m:
   - Aircraft Classname: `"O_Plane_CAS_02_F"` (match the enemy faction)
   - Strike Type: `1` (bomb runs read best at a distance)
   - Strike Direction: the bearing enemy air would realistically approach from
   - Avoid Players: ticked, Avoid Radius: `600`
   - Proximity Check: ticked, Proximity Range: `2500`
   - Delay Min / Max: `90` / `240`
2. Optionally place a second module further along the route with a friendly aircraft classname and the opposite strike direction, so both sides appear to trade blows

Result: once the players are within 2.5 km, bombs fall in the valley every couple of minutes, always at least 600 m from any player. Strikes continue for the whole transit and stop automatically once the players move on. Unlisted attributes stay at their defaults.

---

## Code Examples

### Scripted Activation

The module is meant for Eden placement, but its functions can be called from script:

```sqf
// Create a logic and manually call the init function
private _logic = "reaperCrew_moduleAmbientCAS" createVehicle [5000, 5000, 0];
_logic setVariable ["aircraftClass", "O_Plane_CAS_01_F"];
_logic setVariable ["strikeType", 0];
_logic setVariable ["strikeDir", 90];
_logic setVariable ["avoidPlayers", true];
_logic setVariable ["avoidRadius", 300];
_logic setVariable ["delayMin", 45];
_logic setVariable ["delayMax", 120];
_logic setVariable ["objectarea", [800, 800, 0, false, -1]];
[_logic] call reapercrew_ambience_fnc_initAmbientCAS;
```

---

## Important Notes

- Server only: all strike logic runs on the server. The module exits immediately on clients.
- `BIS_fnc_moduleCAS`: strikes use the vanilla CAS module function, so the aircraft class must be compatible with it. Most vanilla and modded fixed-wing aircraft work; helicopters may not behave as expected.
- Trigger-based activation: the module creates a real trigger in the mission. The strike loop runs only while the trigger is active (players inside the area). Strikes stop when players leave and resume when they return.
- Performance: enable **Proximity Check** for modules in areas players may not visit straight away. This avoids strike calculations when no one is nearby.
- Avoid Players fallback: the system makes at most 5 attempts to find a safe position. In small areas with many players, avoiding everyone may be impossible. A log message is written to RPT when the fallback is used.
- Laser target cleanup: each strike creates a temporary `LaserTargetCBase` object, deleted after 10 seconds. With very short delays, several targets may exist at once.

---

## Troubleshooting

### No Strikes Occurring

- Check module area: ensure the area is large enough and correctly positioned. Strikes are placed randomly within it; a very small area may cause issues.
- Check proximity: with Proximity Check enabled, verify players are within the proximity range.
- Check player presence: strikes only fire while players are inside the trigger area. Verify it covers where the players are.
- Check RPT logs: the system logs activation, deactivation and each strike to RPT via `reapercrew_common_fnc_remoteLog`. Look for "Ambient CAS active" and "Executing air strike" messages.

### Strikes Hitting Players When Avoid Players Is Enabled

- Increase avoid radius: the default 500m may not be enough for fast-moving players. Consider 750m or more.
- Increase area size: if the strike area is small relative to the avoid radius, there may not be room to place strikes away from players. The system falls back after 5 failed attempts.
- Check player spread: if players cover the entire area, avoidance is impossible. Increase the area or reduce the number of players in the zone.

### Aircraft Not Appearing

- Verify classname: ensure the aircraft classname is valid and its mod is loaded. An invalid classname makes `BIS_fnc_moduleCAS` fail silently.
- Check strike type: some aircraft don't support every strike type. Test with the vanilla `B_Plane_CAS_01_F` first to confirm the module works.

### Performance Issues

- Enable **Proximity Check** to prevent strikes when no players are nearby.
- Increase **Delay Min/Max** to reduce strike frequency.
- Avoid placing many Ambient CAS modules in overlapping areas.

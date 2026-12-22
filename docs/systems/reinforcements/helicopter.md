# Reinforcements: Infantry - Helicopter

| Editor Name | Classname |
|-------------|-----------|
| Reinforcements (Infantry - Helicopter) | `reaperCrew_moduleReinforcementsHeadlessInfantryHelicopter` |

Part of the [Reinforcements System](reinforcements-system.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - Reinforcements`.

## Overview

Helicopters carry infantry from an [Aircraft Spawnpoint](spawnpoints.md) to a landing zone, where they rush. There are three delivery modes: landing, fastroping, or a random choice per helicopter.

Best for rapid or long-range reinforcement and bypassing terrain. FASTROPE mode suits areas without flat landing zones.

## Attributes

Alongside the [common infantry module attributes](reinforcements-system.md#common-infantry-module-attributes):

| Attribute | Type | Default | Description |
|-----------|------|---------|-------------|
| Delivery Mode | Combo | LAND | LAND: helicopter lands and troops disembark. FASTROPE: helicopter hovers and troops fastrope down (requires ACE Fastroping). RANDOM: each helicopter picks land or fastrope at random |
| Direction Min | Number | 90 | Minimum approach direction (degrees) |
| Direction Max | Number | 180 | Maximum approach direction (degrees) |
| Distance Min | Number | 500 | Minimum landing distance (metres) |
| Distance Max | Number | 800 | Maximum landing distance (metres) |

The LZ is placed from the module centre on a random bearing between Direction Min and Max, at a random distance between Distance Min and Max.

## Behaviour

LAND mode:

1. A helipad is created at the landing position and deleted after 10 minutes
2. The helicopter spawns at the spawnpoint and flies at 250m altitude
3. An infantry group spawns in its cargo, sized to capacity
4. The helicopter flies any path waypoints
5. It performs a transport unload at the helipad
6. Infantry form up, then run `taskRush` with a radius of Distance Max plus 500 m, so the rush covers the ground from the furthest possible LZ back to the module area
7. The helicopter returns to spawn and is deleted

FASTROPE mode:

1. The helicopter spawns at the spawnpoint and flies at 250m altitude
2. An infantry group spawns in its cargo, sized to capacity
3. The helicopter flies any path waypoints
4. It approaches the waypoint position and descends to 25m AGL
5. It is moved directly over the waypoint using `setVelocityTransformation`
6. It is pinned in place while ACE `deployAI` deploys ropes and sends units down one by one
7. The helicopter is released once all units reach the ground
8. FRIES is stowed and the helicopter returns to spawn and is deleted
9. Infantry form up, then run `taskRush` with a radius of Distance Max plus 500 m

## Fastrope Requirements

- ACE Fastroping must be loaded
- The helicopter must have `ace_fastroping_enabled` in its config (vanilla and most major mod helicopters, such as RHS, CUP and 3CB, have this through ACE compat patches)
- Without ACE fastroping config, the waypoint completes immediately, troops stay aboard and a warning is logged to RPT

## Known Issues (Fastrope)

- Ropes may appear to hang slightly above the ground, though they are long enough (34.5m default against a 25m hover). This is a visual issue in ACE's rope physics
- In MP, other clients may see slight jitter on the helicopter during deployment. The position hold uses `setPosASL` (global effect), while `setVelocity` and `setVectorDirAndUp` are local-effect commands. The helicopter stays pinned

## Setup

1. Place an **Aircraft Spawnpoint** at the enemy airbase or staging area (up to 25 km away)
2. Place the **Reinforcements (Infantry - Helicopter)** module over the area to defend
3. Choose the Delivery Mode and set Direction/Distance to control where troops are put down
4. Optionally synchronise **Path Waypoint** modules to the spawnpoint to shape the flight route (for example, around known AA positions)

## Worked Example: Fastrope QRF onto a Hilltop Radar Site

A hilltop radar site with no easy landing ground responds to attack by fastroping troops onto the summit.

Eden setup:

1. Place an **Aircraft Spawnpoint** at an enemy airbase up to 25 km away, with default attributes
2. Place a **Reinforcements (Infantry - Helicopter)** module over the radar site:
   - Reinforcement Count: `24`
   - Zone Limit Mode: `Player Ratio / Ceiling`
   - Zone Ratio: `2`, Zone Ceiling: `30`
   - Delivery Mode: `FASTROPE`
   - Distance Min / Max: `100` / `250` (rope in close to the site)
   - Additional Condition: `radarAlarmRaised`
3. In a trigger around the radar site, set On Activation: `radarAlarmRaised = true; publicVariable "radarAlarmRaised";`

Result: nothing spawns until players trip the alarm trigger. Then helicopters lift from the airbase and fastrope troops close to the summit, scaled to two AI per player in the zone with a hard cap of 30. Unlisted attributes stay at their defaults. Make sure the transport helicopter classes set in AI Common support ACE fastroping.

## Troubleshooting

See the [general troubleshooting](reinforcements-system.md#general-troubleshooting) section. Helicopter specific checks:

- Check transport helicopter classnames are set in the AI Common CBA settings
- For FASTROPE, confirm the helicopter class supports ACE fastroping (see requirements above); check RPT for the warning if troops stay aboard
- Keep flight paths clear of mountains and tall structures, or shape them with Path Waypoints

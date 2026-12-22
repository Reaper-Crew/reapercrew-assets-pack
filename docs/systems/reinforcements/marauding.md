# Marauding Vehicles & Aircraft

| Editor Name | Classname |
|-------------|-----------|
| Marauding Vehicles | `reaperCrew_moduleReinforcementsHeadlessMaraudingVehicles` |
| Marauding Aircraft | `reaperCrew_moduleReinforcementsHeadlessMaraudingAircrafts` |

Part of the [Reinforcements System](reinforcements-system.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - Reinforcements`.

## Overview

Marauding modules send a steady flow of enemy vehicles or aircraft into an area, so fire support platforms such as CAS and MBTs always have contact without taking over the infantry's role. Like the rest of the reinforcements system, they are fully headless client compatible.

Marauding Vehicles uses the Vehicle Spawnpoint and Marauding Aircraft uses the Aircraft Spawnpoint (see [spawnpoint modules](spawnpoints.md)). All spawnpoint behaviour (outer activation zone, inner exclusion zone, the Capturable option and Debug Markers) works as it does for the infantry reinforcement modules.

## Behaviour

1. The module creates a trigger matching its drawn area and waits for players to enter it
2. Once players are detected, crewed vehicles or aircraft spawn at an available spawnpoint
3. Each vehicle gets a Search And Destroy waypoint on the player nearest the chosen spawnpoint, so vehicles head for the fight
4. Spawning repeats at a random interval between Frequency Min and Max until the count runs out or players leave the zone
5. The engine deletes each crew once every member is dead, so empty groups never build up towards the per-side group limit

## Marauding Vehicles Attributes

| Attribute | Type | Default | Description |
|-----------|------|---------|-------------|
| Vehicle Count | Number | 25 | Total vehicles to spawn |
| Frequency Min | Number | 180 | Minimum seconds between spawns |
| Frequency Max | Number | 240 | Maximum seconds between spawns |
| Heavy Armour | Checkbox | true | Include heavy armour (MBTs) |
| Light Armour | Checkbox | true | Include light armour (APCs/IFVs) |
| Technicals | Checkbox | true | Include technicals |
| Additional Condition | String | `"true"` | SQF condition added to the activation check. While it returns false the module stops spawning, even with players in the area |

Vehicle classes for each category are set in the AI Common CBA settings.

## Marauding Aircraft Attributes

| Attribute | Type | Default | Description |
|-----------|------|---------|-------------|
| Aircraft Count | Number | 25 | Total aircraft to spawn |
| Frequency Min | Number | 180 | Minimum seconds between spawns |
| Frequency Max | Number | 240 | Maximum seconds between spawns |
| Fixed Wing Bombers | Checkbox | true | Include bomber aircraft |
| Fixed Wing Fighters | Checkbox | true | Include fighter aircraft |
| Rotary CAS Heavy | Checkbox | true | Include attack helicopters |
| Rotary CAS Light | Checkbox | true | Include light helicopters |
| Additional Condition | String | `"true"` | SQF condition added to the activation check. While it returns false the module stops spawning, even with players in the area |

## Live Pausing

Pause marauding spawns mid-mission in the CBA settings under `Reaper Crew - AI Reinforcements > Live Mission Settings` (Pause Marauding Vehicles / Pause Marauding Aircraft). Toggle them as often as needed. For scripted control per module, use Additional Condition: while it returns false the module stops spawning, even with players still in the zone.

## Live Values

Change the remaining count and frequency range mid-mission on the module's trigger, held as `activationTrigger`. See [Runtime Control](reinforcements-system.md#runtime-control) for the variable names.

## Logging

The marauding modules always log spawn activity, remaining vehicle/aircraft counts and spawnpoint availability to the server log. There is no debug toggle.

## Worked Example: Armour Pressure for Fire Support Teams

A long overwatch phase gives an attached fire support team a steady supply of vehicle targets.

Eden setup:

1. Place a **Vehicle Spawnpoint** out of sight behind a ridge, 3 to 5 km from the overwatch position
2. Optionally place **Path Waypoint** modules along a valley road and synchronise them to the spawnpoint in travel order, so vehicles approach along a predictable axis
3. Place a **Marauding Vehicles** module over the engagement area:
   - Vehicle Count: `15`
   - Frequency Min / Max: `240` / `420`
   - Heavy Armour: unticked (light armour and technicals only, for a team with light launchers)

Result: while players watch the engagement area, a vehicle spawns behind the ridge every four to seven minutes, follows the valley road and hunts player positions with a Search And Destroy waypoint. Untick vehicle classes to match the players' anti-armour capability. Unlisted attributes stay at their defaults.

## Troubleshooting

See the [general troubleshooting](reinforcements-system.md#general-troubleshooting) section. Marauding specific checks:

- Place spawnpoints in clear areas away from obstacles; aircraft spawnpoints need altitude clearance
- Keep any path waypoints clear of obstacles, mountains and tall structures
- Check the vehicle/aircraft classnames for the ticked categories are set in the AI Common CBA settings
- Check the pause settings under Live Mission Settings are unticked

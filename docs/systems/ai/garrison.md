# Garrison Area Module

| Editor Name | Classname |
|-------------|-----------|
| Garrison Area | `reaperCrew_moduleGarrison` |

Part of the [AI Mechanics System](ai-mechanics.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - AI Mechanics`.

## Overview

The Garrison Area module spawns AI in the buildings in its area, one group per building. It can also put a gunner in static weapons and vehicles inside the area. Skill comes from the selected troop type, set in the CBA settings in [AI Common](ai-common.md).

## Quick Start

1. Place a **Garrison Area** module in Eden
2. Resize its area to cover the buildings to garrison
3. Configure the troop types and maximum unit count
4. (Optional) Synchronise a trigger to delay spawning until it activates
5. Preview or start the mission

## Attributes

| Attribute | Property | Type | Default | Description |
|-----------|----------|------|---------|-------------|
| Max Units | `MaxUnits` | Number | 50 | Maximum number of AI to spawn in the area |
| Regular Troops | `regularTroops` | Checkbox | true | Include regular troops from unit pool |
| Elite Troops | `eliteTroops` | Checkbox | false | Include elite troops from unit pool |
| Special Forces | `specialTroops` | Checkbox | false | Include special forces from unit pool |
| Min Units Per Building | `minUnitsPerBuilding` | Number | 4 | Buildings with fewer valid positions are skipped |
| Max Units Per Building | `maxUnitsPerBuilding` | Number | 10 | Caps the number of units placed in any single building |
| Min Position Distance | `minPositionDistance` | Number | 3 | Minimum distance (metres) between positions within a building |
| Crew Static Turrets | `crewStaticTurrets` | Checkbox | true | Put a gunner in each static weapon in the area with a free gunner seat |
| Crew Vehicles | `crewVehicles` | Checkbox | true | Put a gunner in the free main gunner seat of each armed vehicle in the area |
| Unlimited Ammo | `crewUnlimitedAmmo` | Checkbox | true | Give turrets and vehicles crewed by the module unlimited ammo |
| Code on Spawn | `codeOnSpawn` | String | `"true"` | SQF run when each building or gunner group spawns |

## Area Configuration

- Default area: 5m x 5m
- Resize and reshape the zone with the area tool
- Every building with positions inside the area counts, including at the ends and corners of long or rotated areas
- Static weapons and vehicles inside the area are crewed when the matching option is on

## How It Works

1. The module initialises on the server and waits for any synchronised trigger to activate
2. LAMBS finds all buildings that reach into the area
3. Keeps the positions inside the area that have a ceiling above them
4. Counts each position towards the building it belongs to
5. Positions in each building are filtered by minimum distance to prevent clustering
6. Per-building limits apply: buildings below the minimum are skipped and the rest are capped at the maximum
7. Max Units applies across all buildings
8. One group spawns per building, spread across headless clients and staggered one every 3 seconds, so a mid-mission activation doesn't spawn every group in one frame and cause jitter
9. Each unit gets a random stance (UP/MIDDLE) with pathfinding disabled
10. Skill comes from the troop type (Regular/Elite/SF) in the CBA settings
11. The engine deletes each group once every member is dead, so empty groups never build up towards the per-side group limit
12. With Crew Static Turrets or Crew Vehicles on, each static weapon or vehicle in the area gets one gunner in its main gunner seat, in its own group, dispatched after the buildings and staggered the same way. Only free seats are filled and vehicles with no armed gunner seat are left alone. Driver, commander and cargo seats stay empty
13. Turret gunners don't count towards Max Units and use the building garrison's troop type and skill
14. With Unlimited Ammo on, each crewed turret and vehicle replenishes its ammo after every shot, as the [Unlimited Ammo](unlimited-ammo.md) module does

## Deferred Spawning

Synchronise a trigger to the module to delay spawning until the trigger activates. Any trigger condition works, such as area presence, a scripted variable or a task state. Without one, the garrison spawns at mission start.

## Code Examples

Add custom equipment:
```sqf
{
    _x addItem "ACE_CableTie";
    _x addMagazine "SmokeShell";
} forEach (units _thisGroup);
```

## Worked Example: Defended Compound

Players assault a walled compound held by dug-in defenders. Unlisted attributes stay at their defaults.

Eden setup:

1. Place a **Garrison Area** module over the compound and resize the area to cover its buildings:
   - Max Units: `30`
   - Regular Troops: ticked
   - Min Units Per Building: `3` (occupies the smaller outbuildings too)
   - Max Units Per Building: `6` (spreads the defence across structures)

Result: every structure with three or more usable positions gets one group of defenders, and players clear the compound room by room. Skill comes from the AI Common CBA settings. To spawn the garrison later in the mission, see [Deferred Spawning](#deferred-spawning).

Use one Garrison Area per defended location. Don't layer garrison modules over the same buildings. For a stronger defence in one part of a town, draw areas that cover separate buildings.

## Tips

- Place empty static weapons and vehicles inside the area to have them crewed
- Turn off the three crew options to garrison buildings only
- Centre the module on dense buildings
- Keep Max Units reasonable (40-60) for performance
- Synchronise a trigger to delay spawning and reduce mission start load

## Troubleshooting

**Units not spawning:**
- Verify buildings exist in the module area
- Check that selected troop pools have valid classnames
- Ensure at least one troop type checkbox is enabled
- If a trigger is synchronised to the module, check that it has activated
- Buildings with fewer positions than Min Units Per Building are skipped
- Groups spawn one every 3 seconds, so large garrisons take time to fill

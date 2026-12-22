# Patrol Area Module

| Editor Name | Classname |
|-------------|-----------|
| Patrol Area | `reaperCrew_modulePatrol` |

Part of the [AI Mechanics System](ai-mechanics.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - AI Mechanics`.

## Overview

The Patrol Area module fills a zone with patrolling AI. It spawns groups of varying size up to a maximum unit count, drawn from the regular, elite and special forces troop pools set in the CBA settings in [AI Common](ai-common.md), and gives each group a LAMBS patrol confined to the module's area. Skill comes from the selected troop type.

## Quick Start

1. Place a **Patrol Area** module in Eden
2. Resize its area to cover the zone to patrol
3. Configure the troop types, group sizes and maximum unit count
4. (Optional) Synchronise a trigger to delay spawning until it activates
5. Preview or start the mission

## Attributes

| Attribute | Property | Type | Default | Description |
|-----------|----------|------|---------|-------------|
| Max Units | `maxCount` | Number | 50 | Maximum number of AI to spawn across all patrols |
| Regular Troops | `regularTroops` | Checkbox | true | Include regular troops from unit pool |
| Elite Troops | `eliteTroops` | Checkbox | false | Include elite troops from unit pool |
| Special Forces | `specialTroops` | Checkbox | false | Include special forces from unit pool |
| Min Group Size | `minGroupSize` | Number | 3 | Minimum number of units in each patrol group |
| Max Group Size | `maxGroupSize` | Number | 6 | Maximum number of units in each patrol group |
| Code on Spawn | `codeOnSpawn` | String | `"true"` | SQF run when each patrol group spawns |

## Area Configuration

- Default area: 100m x 100m
- Resize and reshape the zone with the area tool (rectangular or elliptical)
- Groups spawn at random positions in the area and patrol the whole zone
- Spawn positions on water are rejected

## How It Works

1. The module initialises on the server and waits for any synchronised trigger to activate
2. The troop pool is built from the enabled troop types
3. Groups of random size (between Min and Max Group Size) spawn until Max Units is reached, with the final group trimmed so the cap is never exceeded
4. Each group spawns at a random land position inside the area
5. Each group gets a LAMBS patrol confined to the zone. Groups are spread across headless clients and staggered one every 3 seconds, so a mid-mission activation doesn't spawn every group in one frame and cause jitter
6. Skill comes from the troop type (Regular/Elite/SF) in the CBA settings
7. The engine deletes each group once every member is dead, so empty groups never build up towards the per-side group limit

## Deferred Spawning

Synchronise a trigger to the module to delay spawning until the trigger activates. Any trigger condition works, such as area presence, a scripted variable or a task state. Without one, patrols spawn at mission start.

## Code Examples

Add custom equipment:
```sqf
{
    _x addItem "ACE_CableTie";
    _x addMagazine "SmokeShell";
} forEach (units _thisGroup);
```

## Worked Example: Security Belt Around an Objective

Players infiltrate a fuel depot at night. Roaming patrols cover the open ground around it, forcing a deliberate approach, and a smaller elite force patrols inside the fence.

Eden setup:

1. Place a **Patrol Area** module centred on the depot and resize its area to a 600m x 600m ellipse covering the surrounding ground:
   - Max Units: `24`
   - Min / Max Group Size: `3` / `4` (several small groups cover more ground than a few large ones)
2. Place a second **Patrol Area** module tightly over the depot itself (150m x 150m):
   - Max Units: `8`
   - Regular Troops: unticked, Elite Troops: ticked
   - Code on Spawn: `_thisGroup setSpeedMode "LIMITED";` (a slow walk suits sentries)

Result: six to eight small patrols roam the approaches and two elite patrols walk the depot interior. Unlisted attributes stay at their defaults. Skill for each pool comes from the AI Common CBA settings.

## Tips

- Keep Max Units reasonable for performance, especially on larger zones
- Larger areas with smaller groups spread the patrols out more
- Use Code on Spawn to apply custom behaviour, equipment or skill to each group (`_thisGroup` is the spawned group)

## Troubleshooting

**Units not spawning:**
- Ensure at least one troop type checkbox is enabled
- Check that selected troop pools have valid classnames
- Check the module area contains land (spawn positions on water are rejected)
- If a trigger is synchronised to the module, check that it has activated
- Groups spawn one every 3 seconds, so large patrol areas take time to fill

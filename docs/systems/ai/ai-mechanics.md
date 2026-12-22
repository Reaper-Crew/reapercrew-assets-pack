# AI Mechanics System

## Overview

The AI Mechanics system has six modules for AI behaviour in missions. Find them in Eden under `Systems (F5) > Modules > Reaper Crew - AI Mechanics`.

## Module Pages

| Module | Page | Purpose |
|--------|------|---------|
| Garrison Area | [garrison.md](garrison.md) | Populate buildings with AI units |
| Patrol Area | [patrol.md](patrol.md) | Spawn patrolling groups that roam a defined area |
| Suppress Area | [suppress-position.md](suppress-position.md) | Create coordinated suppressive fire positions |
| Convoy | [convoy.md](convoy.md) | Create vehicle convoys that respond to contact |
| Unlimited Ammo | [unlimited-ammo.md](unlimited-ammo.md) | Give synchronised vehicles infinite ammunition |
| Surrender Area | [surrender-area.md](surrender-area.md) | Force synchronised AI to surrender via ACE when players enter an area |

## Shared Concepts

### Troop Pools and Skill

The Garrison and Patrol modules draw units from the troop pools (Regular, Elite, Special Forces) set in the [AI Common](ai-common.md) CBA settings, which also set skill per troop type. Each module picks pools with its troop type checkboxes.

### Dynamic Simulation

Garrison and Patrol units use dynamic simulation for performance: groups sleep until a player comes near. Only players wake dynamically simulated units, so a garrison waking up never chain-activates the rest of the map.

### Headless Client Distribution

Spawning is spread across headless clients where available, one dispatch per group, staggered 3 seconds apart so a mid-mission activation doesn't spawn every group in one frame and cause jitter.

### Deferred Spawning

The Garrison and Patrol modules support deferred spawning: synchronise a trigger to the module and nothing spawns until it activates. Any trigger condition works, such as area presence, a scripted variable or task state. Without a synchronised trigger, units spawn at mission start.

### Code on Spawn

Modules with a Code on Spawn attribute run it for each spawned group, with the group as `_thisGroup`:

```sqf
{
    _x addItem "ACE_CableTie";
} forEach (units _thisGroup);
```

### Group Cleanup

Spawned groups are marked for engine auto-deletion once every member is dead, so empty groups never accumulate towards the per-side group limit.

## Dependencies

- CBA_A3: settings framework
- ACE3: captives (Surrender Area)
- LAMBS Danger: building search (Garrison), patrols (Patrol), task rush (Convoy)
- ZEN Enhanced: suppressive fire (Suppress Area)

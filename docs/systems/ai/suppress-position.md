# Suppress Position Module

| Editor Name | Classname |
|-------------|-----------|
| Suppress Area | `reaperCrew_moduleSuppressPosition` |

Part of the [AI Mechanics System](ai-mechanics.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - AI Mechanics`.

## Overview

The Suppress Position module creates a trigger area. Synchronised gunners lay suppressive fire on players who enter it.

## Quick Start

1. Place a **Suppress Area** module in Eden
2. Place one or more static weapons or vehicles with gunners
3. Synchronise the gunners to the module
4. Resize the trigger area as needed
5. Configure activation conditions if required

## Attributes

| Attribute | Property | Type | Default | Description |
|-----------|----------|------|---------|-------------|
| Activation Code | `ActivationCode` | String | `"true"` | Additional condition for trigger activation |

## Area Configuration

- Default area: 25m x 25m (with 20m height)
- The trigger activates when any player is in it and touching the ground
- Gunners fire at random players they can see in the trigger area

## Targeting

A gunner only fires at players who are:

- On foot and touching the ground. Players in vehicles, static weapons or the air are ignored
- Visible from the gunner's position. Buildings, terrain and objects block line of sight; foliage and smoke block it partially. A player counts as visible if their head or centre mass is at least 30% visible

A gunner with no visible targets holds fire and checks again next cycle, so players in full cover stop drawing fire.

## How It Works

1. The module creates a trigger at its position
2. Synchronised gunners are stored
3. When players enter, the trigger activates after a 10-second delay
4. Each gunner targets a random visible player in the zone, re-targeting every 1 to 10 seconds
5. Suppression uses ZEN's `zen_ai_fnc_suppressiveFire`
6. Gunners keep firing while the trigger is active

## Synchronization

Gunners must be synchronised to the module:
1. Place static weapons (e.g. HMGs, GMGs) with AI crew
2. Select the static weapon or gunner unit
3. Hold Alt and drag to the module to create a sync line
4. One module can take multiple gunners

## Custom Activation Conditions

By default, the module activates when any player is in the trigger area and on the ground. **Activation Code** adds conditions that must also be true before gunners fire.

Examples:

```sqf
// Only activate after a variable is set (e.g., by another trigger or script)
ambushTriggered

// Only activate after a task is complete
(taskState "task_1") == "SUCCEEDED"

// Only activate when another trigger is active
triggerActivated myCustomTrigger

// Default - always activate when players present
true
```

## Worked Example: Ambush Kill Zone on a Bridge

Players must cross a bridge on the mission route. Once the ambush has been sprung elsewhere, two machine gun positions on the far bank open up on anyone crossing.

Eden setup:

1. Place a **Suppress Area** module over the bridge and resize its area to cover the full span and the near bank approach
2. Place two HMG static weapons with AI gunners on the far bank, 200 to 400 m away, each with clear line of sight to the bridge from a different angle
3. Synchronise both gunners to the module
4. Set Activation Code to: `bridgeAmbushSprung`
5. In the trigger or script that starts the ambush, set: `bridgeAmbushSprung = true;`

Result: the gunners hold fire until the ambush variable is set and a player is in the bridge area. They then lay sustained suppressive fire on random players they can see in the zone, re-targeting every few seconds, pinning players in the kill zone. Pair with a [Foot Mobile reinforcement module](../reinforcements/foot-mobile.md) to close the trap.

## Tips

- Give gunners good line of sight to the trigger area
- Use multiple gunners for overlapping fields of fire
- Combine with the [Unlimited Ammo module](unlimited-ammo.md) so gunners never run dry

## Troubleshooting

**Gunners not firing:**
- Check ZEN Enhanced is loaded
- Check gunners are synchronised to the module
- Make sure Activation Code returns true
- Check players are inside the trigger area and on the ground
- Check the gunner has line of sight to the players. Gunners hold fire on players they can't see

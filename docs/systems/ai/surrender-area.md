# Surrender Area Module

| Editor Name | Classname |
|-------------|-----------|
| Surrender Area | `reaperCrew_moduleSurrenderArea` |

Part of the [AI Mechanics System](ai-mechanics.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - AI Mechanics`.

## Overview

The Surrender Area module makes synchronised AI surrender through ACE captives when players enter its area. Units surrender one at a time at a configurable interval, and can drop weapons and eject from vehicles.

## Quick Start

1. Place a **Surrender Area** module in Eden
2. Place the AI units that should surrender
3. Synchronise them to the module
4. Resize the trigger area as needed
5. Preview or start the mission. When players enter the area, the synced units surrender

## Attributes

| Attribute | Property | Type | Default | Description |
|-----------|----------|------|---------|-------------|
| Activation Code | `reaperCrew_moduleSurrenderArea_activationCode` | String | `"true"` | Additional condition for trigger activation |
| Surrender Delay | `reaperCrew_moduleSurrenderArea_surrenderDelay` | Number | 5 | Seconds after trigger activation before the first surrender |
| Surrender Stagger | `reaperCrew_moduleSurrenderArea_surrenderStagger` | Number | 1 | Seconds between each unit surrendering |
| Drop Weapons | `reaperCrew_moduleSurrenderArea_dropWeapons` | Checkbox | false | Units drop their primary weapon when surrendering |
| Eject From Vehicles | `reaperCrew_moduleSurrenderArea_ejectFromVehicles` | Checkbox | true | Units in vehicles are ejected before surrendering |

## How It Works

1. The module initialises on the server and collects all synchronised units
2. It creates a trigger matching its area
3. The trigger activates when any player on foot is in it and the activation condition is met
4. After the surrender delay, each synced unit is processed in order:
   - Dead units and non-infantry objects are skipped
   - Units already surrendering are skipped
   - If in a vehicle and eject is enabled, the unit is ejected (with a 15-second timeout)
   - AI movement, autocombat and FSM are disabled and behaviour is set to CARELESS
   - Primary weapon is removed if drop weapons is enabled
   - ACE surrender is triggered through a CBA target event for correct locality
   - The stagger delay runs before the next unit
5. Surrender happens once and does not repeat

## Worked Example: Broken Garrison After the Assault

Once players have fought through a village and broken its defence, the remaining rear echelon personnel give up.

Eden setup:

1. Place a handful of AI units (cooks, drivers, wounded stragglers) in the rear compound of the village
2. Place a **Surrender Area** module over the rear compound and synchronise those units to it:
   - Activation Code: `villageDefenceBroken`
   - Surrender Delay: `3`
   - Surrender Stagger: `2` (one man giving up after another)
   - Drop Weapons: ticked
3. In a trigger counting the main defence force, set On Activation to `villageDefenceBroken = true;` once the defenders are dead (for example with condition `{alive _x} count units defenceGroup < 3`)

Result: while the main defence holds, the rear personnel behave normally. Once it collapses and players push into the rear compound, the stragglers drop their weapons and surrender through ACE one after another. Players can then process them as captives.

## Tips

- Synchronise only infantry. Objects that aren't Man class are skipped
- Use Surrender Delay for a pause before units give up
- Increase Surrender Stagger for a slower cascade of surrenders
- Use Activation Code to script when surrender becomes possible (e.g. after a firefight)

## Troubleshooting

**Units not surrendering:**
- Check ACE3 is loaded (the module uses ACE captives)
- Check units are synchronised to the module
- Make sure Activation Code returns true
- Check players are inside the trigger area and on foot
- Check synced objects are infantry (Man class), not vehicles or modules

**Units stuck in vehicles:**
- Make sure **Eject From Vehicles** is enabled
- Ejection times out after 15 seconds; a unit that fails to eject is skipped with a log warning

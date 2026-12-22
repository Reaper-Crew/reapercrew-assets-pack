# Reinforcements System

## Overview

The Reinforcements System creates dynamic AI reinforcements without scripting. It is performance-friendly and fully headless client compatible, which suits large operations.

AI behaviour comes from the LAMBS Rush module, and the system works alongside tools such as Zeus Enhanced.

## Module Pages

| Page | Covers |
|------|--------|
| [Spawnpoints](spawnpoints.md) | All four spawnpoint types, zones, activation conditions, Capturable, Path Waypoint, Marine LZ, custom pathing |
| [Infantry - Foot Mobile](foot-mobile.md) | Infantry that spawn and rush on foot |
| [Infantry - Motorised](motorised.md) | Infantry delivered by transport vehicle |
| [Infantry - Helicopter](helicopter.md) | Infantry delivered by helicopter (land, fastrope or random) |
| [Infantry - Marine](marine.md) | Infantry delivered by boat to Marine LZs |
| [Infantry - Streamer](streamer.md) | One-shot trickle of individual infantry that rush players |
| [Marauding Vehicles & Aircraft](marauding.md) | Persistent vehicle and air pressure on an area |

## Quick Start

1. Configure AI Common settings (faction, unit pools) in CBA Settings
2. Place one or more [Spawnpoint](spawnpoints.md) modules where units should spawn
3. Place a reinforcement module in the area to defend
4. Synchronise the reinforcement module to specific spawnpoints (optional)
5. Configure module attributes as needed

## CBA Settings

### AI Common Settings

Configure under `Options > Addon Options > Reaper Crew - AI Common`:
- Opposition Faction (EAST/WEST/INDEPENDENT)
- Unit pools (Regular, Elite, Special Forces)
- Skill levels for each troop type
- Transport and fire support vehicle classes

See [AI Common Documentation](../ai/ai-common.md) for details.

### AI Reinforcements Settings

Configure under `Options > Addon Options > Reaper Crew - AI Reinforcements`:

**Live Mission Settings:**
| Setting | Variable | Description |
|---------|----------|-------------|
| Pause Infantry Reinforcements | `reaperCrew_pauseInfantryReinforcements` | Stop infantry spawning |
| Pause Marauding Vehicles | `reaperCrew_pauseVehicleReinforcements` | Stop vehicle spawning |
| Pause Marauding Aircraft | `reaperCrew_pauseAircraftReinforcements` | Stop aircraft spawning |

Logging:

The system always writes diagnostics (spawn activity, zone unit count breakdowns, waypoint searches, spawnpoint discovery and headless client distribution) to the server log. There are no debug toggles.

---

## Common Infantry Module Attributes

All four infantry reinforcement modules share these attributes:

| Attribute | Type | Default | Description |
|-----------|------|---------|-------------|
| Reinforcement Count | Number | 50 | Total units to spawn over time |
| Zone Limit Mode | Combo | CEILING | How the zone limit is calculated. **Ceiling**: fixed maximum total unit count. **Player Ratio / Ceiling**: scales with players, capped at the ceiling |
| Zone Ceiling | Number | 80 | Hard maximum units allowed in the zone (counts all humanoids, see [Zone Ceiling & Wave Mechanics](#zone-ceiling--wave-mechanics)) |
| Zone Ratio | Number | 3 | AI per player used to scale the ceiling in Player Ratio / Ceiling mode |
| Regular Troops | Checkbox | true | Include regular troops from unit pool |
| Elite Troops | Checkbox | false | Include elite troops from unit pool |
| Special Forces | Checkbox | false | Include special forces from unit pool |
| Rush Mode | Checkbox | false | AI push player positions aggressively regardless of contact |
| Wave Delay | Number | 60 | Seconds between spawn waves |
| Additional Condition | String | `"true"` | Custom spawn condition |
| Code on Spawn | String | `"true"` | SQF code executed when group spawns |

The motorised and helicopter modules add direction and distance attributes for placing dismount points and LZs, and the helicopter module adds a delivery mode. See the individual module pages.

---

## Zone Ceiling & Wave Mechanics

### Zone Ceiling

The zone ceiling prevents over-spawning. Each wave, the system counts units in the module's trigger area and compares the total with an effective ceiling. Spawning is held while the count is at or above the ceiling.

#### What counts toward the ceiling

The count measures total unit load in the zone, on every side. It includes:

- Every living humanoid inside the zone: players, civilians and enemies, including agent-based ambient civilians and anyone in a vehicle. A zone busy with players and civilians leaves less headroom for spawned AI.
- The module's own reinforcements that have spawned but not yet arrived. Vehicle-based types (airborne, motorised, marine) spawn troops outside the zone and move in. Each module tracks its spawned units and counts those still inbound, so it does not launch fresh waves while the first is en route. Units already inside the zone are counted once.

Inbound units stop counting once killed. Only deployed infantry counts: a helicopter's transport crew is excluded as it departs, while motorised and marine groups both drive and dismount, so they are counted.

The breakdown is logged each evaluation, for example: `Zone unit count: 50 in zone + 16 inbound (tracked) = 66 total`.

> **Note:** The trigger area has no height limit, so troops aboard a helicopter passing over the zone count as "in zone" instead of "inbound". The total stays correct; only the split shifts.

#### Ceiling modes

The **Zone Limit Mode** attribute sets how the effective ceiling is calculated:

**Ceiling Mode (default):**
The zone ceiling is a static maximum. Spawning pauses when the zone unit count reaches it.

**Player Ratio / Ceiling Mode:**
The zone ratio is multiplied by the number of players inside the zone, capped at the zone ceiling. AI density scales with player count up to a hard limit:

```
effectiveCeiling = min(ceil(zoneRatio * playerCount), zoneCeiling)
```

With no players in the zone, the effective ceiling is 0 and nothing spawns. With many players, the ceiling prevents runaway AI counts.

**Testing Override:**
In singleplayer or low player count testing, ratio modules barely spawn. To make all ratio modules behave as ceiling-only, add this to your mission's `init.sqf`:

```sqf
reaperCrew_debugOverrideRatio = true;
```

All ratio modules then use their ceiling value directly, and a log message is written each time the override applies. Remove this line before deploying the mission.

**Common behaviour:**
- Spawning pauses when the zone unit count (in zone plus inbound) reaches the effective ceiling
- Spawning resumes when the count drops below it (for example as units are killed or move off)
- Default ceiling value: 80
- Default ratio value: 3

### Wave Delay & Cooldowns

**Wave Delay:** Time between spawn attempts (default: 60 seconds)

**Spawnpoint Cooldown:**
- After spawning, the spawnpoint is temporarily disabled
- Cooldown duration: `waveDelay + 2` seconds
- Stops repeated spawns at the same location in quick succession

### Group Cleanup

Every group spawned by the reinforcement and marauding modules is marked for engine auto-deletion once all its members are dead. Empty groups never accumulate towards the per-side group limit, however many waves a long mission spawns.

### Spawn Conditions

Spawning needs ALL of these to be true:
1. Zone unit count (in zone plus inbound) < Zone ceiling
2. Reinforcements remaining > 0
3. Pause setting is OFF
4. At least one spawnpoint is available
5. Additional condition returns true

---

## Code Examples

### Custom Spawn Code

The `codeOnSpawn` parameter runs when a group spawns. The spawned group is available as `_thisGroup`.

Add equipment:
```sqf
{
    _x addItem "ACE_CableTie";
    _x addMagazine "SmokeShellGreen";
} forEach (units _thisGroup);
```

Set behaviour:
```sqf
_thisGroup setBehaviour "STEALTH";
_thisGroup setSpeedMode "LIMITED";
```

Disable fleeing:
```sqf
_thisGroup allowFleeing 0;
```

Custom skill:
```sqf
{ _x setSkill 0.95 } forEach (units _thisGroup);
```

### Additional Conditions

Variable check:
```sqf
townAttacked
```

Trigger activation:
```sqf
triggerActivated myTrigger
```

Time-based:
```sqf
time > 600
```

Player count:
```sqf
count allPlayers > 10
```

Combined conditions:
```sqf
(townAttacked) && (time > 300)
```

### Runtime Control

Pause reinforcements:
```sqf
// Pause all infantry
reaperCrew_pauseInfantryReinforcements = true;

// Resume
reaperCrew_pauseInfantryReinforcements = false;
```

Live values:

Every reinforcement and marauding module stores its zone trigger on the module as `activationTrigger`. The values below are read from that trigger on every pass of the spawn loop, so a mission script can change them mid-mission. A new delay applies once the current wait ends.

| Module | Pool | Delay |
|--------|------|-------|
| Foot Mobile, Motorised, Helicopter, Marine | `reinforcementCount` | `waveDelay` |
| Marauding Vehicles | `vehicleCount` | `vehicleFrequencyMin`, `vehicleFrequencyMax` |
| Marauding Aircraft | `AircraftCount` | `AircraftFrequencyMin`, `AircraftFrequencyMax` |

Each spawn is deducted from the pool as it stands at that moment, so units added mid-wave are kept.

```sqf
// Add 24 infantry to a module's pool
private _trigger = myReinforcementsModule getVariable ["activationTrigger", objNull];
_trigger setVariable ["reinforcementCount", (_trigger getVariable ["reinforcementCount", 0]) + 24];

// Slow a marauding vehicles module down
private _vehicleTrigger = myVehiclesModule getVariable ["activationTrigger", objNull];
_vehicleTrigger setVariable ["vehicleFrequencyMin", 300];
_vehicleTrigger setVariable ["vehicleFrequencyMax", 420];
```

Check active spawnpoints:
```sqf
// View active triggers in debug
diag_log format ["Active Infantry: %1", activeInfantryTriggers];
diag_log format ["Active Vehicle: %1", activeVehicleTriggers];
diag_log format ["Active Aircraft: %1", activeAircraftTriggers];
diag_log format ["Active Marine: %1", activeMarineTriggers];
```

---

## Synchronization

### Dedicated Spawnpoints

To restrict a reinforcement module to specific spawnpoints:
1. Place the reinforcement module
2. Place the spawnpoints
3. Synchronise spawnpoints → reinforcement module

Unsynchronised, the module uses ALL available spawnpoints of the matching type. See [Spawnpoints](spawnpoints.md#modes-of-operation).

### Marine LZ Synchronization

Marine spawnpoints need synchronised Marine LZ modules:
1. Place a Marine Spawnpoint
2. Place Marine LZ modules at beach landing locations
3. Synchronise Marine LZ modules → Marine Spawnpoint

---

## General Troubleshooting

### Units Not Spawning

- Check faction: `reaperCrew_reinforcements_side` is set correctly
- Check classnames: unit classnames in AI Common settings are valid and contain no spaces
- Check pause settings: pause checkboxes are unticked
- Check conditions: additional condition code returns true
- Check spawnpoints: spawnpoints are placed and within range

### Wrong Units Spawning

- Verify troop type checkboxes match the intended unit pools
- Check AI Common settings for correct classnames

### Performance Issues

- Reduce reinforcement count
- Increase wave delay
- Use fewer simultaneous modules

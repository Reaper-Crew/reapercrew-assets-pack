# Spawnpoint Modules

Spawnpoints set where reinforcement units can spawn. Every reinforcement and marauding module needs at least one compatible spawnpoint. All spawnpoints are in Eden Editor under `Systems (F5) > Modules > Reaper Crew - Reinforcements`.

Part of the [Reinforcements System](reinforcements-system.md).

## Spawnpoint Types

| Module | Classname | Default Outer Zone | Default Inner Zone | Best Used For |
|--------|-----------|--------------------|--------------------|---------------|
| Infantry Spawnpoint | `reaperCrew_moduleInfantrySpawn` | 2km | 1km | [Foot mobile infantry](foot-mobile.md) |
| Vehicle Spawnpoint | `reaperCrew_moduleVehicleSpawn` | 5km | 2.5km | [Motorised infantry](motorised.md), [marauding vehicles](marauding.md) |
| Aircraft Spawnpoint | `reaperCrew_moduleAircraftSpawn` | 25km | 12.5km | [Airborne infantry](helicopter.md), [marauding aircraft](marauding.md) |
| Marine Spawnpoint | `reaperCrew_moduleMarineSpawn` | 7.5km | 3.75km | [Marine/amphibious infantry](marine.md) |

## Spawnpoint Zones

Each spawnpoint has two concentric zones:

- **Outer zone**: the activation area. Players inside it can trigger reinforcements. It matches the module's area as drawn in Eden, including shape and rotation; the values above are the default radii for an untouched area.
- **Inner zone**: an exclusion radius around the spawnpoint. The spawnpoint will not activate while a player is inside it, so AI never spawn on top of players. It is capped at the outer zone's shorter side.

## Activation Conditions

A spawnpoint becomes active when ALL conditions are met:

1. Player proximity: at least one player is within the outer zone
2. Inner zone clear: no player is inside the inner exclusion zone
3. Line of sight: players cannot directly see the spawnpoint location
4. Ground contact: at least one player is on the ground (not in aircraft)
5. Not captured: the spawnpoint has not been captured (see Capturable below)
6. Additional condition: any custom condition returns true

## Capturable Spawnpoints

With **Capturable** ticked, the spawnpoint is permanently disabled the first time a player reaches its inner zone. This one-way latch lets you place spawnpoints inside objective areas so that taking the objective shuts off its reinforcements. The captured state is published to the `reaperCrew_spawnpointCaptured` variable on the module logic for mission scripting. Capturable is off by default.

## Attributes

All four spawnpoint types share these attributes:

| Attribute | Property | Type | Default | Description |
|-----------|----------|------|---------|-------------|
| Additional Condition | `additionalCondition` | String | `"true"` | Custom SQF condition appended to the activation check |
| Inner Zone | `innerZone` | Number | 1000 | Inner exclusion radius (metres); the spawnpoint is disabled while a player is within it |
| Capturable | `capturable` | Checkbox | false | If ticked, the spawnpoint is permanently disabled once a player reaches the inner zone |
| Debug Markers | `debugMarkers` | Checkbox | false | If ticked, draws map markers for the spawnpoint's centre, inner zone and outer zone |

> **Note:** Set the outer zone by resizing the module's area in Eden. Vehicle, aircraft and marine spawnpoints default their inner zone to half the outer zone; the Inner Zone attribute overrides it per spawnpoint.

## Placement Tips

- Hide infantry spawnpoints inside large buildings. Warehouses, hangars and large houses let you place reinforcements within an objective area while keeping the spawn location out of view. Units appearing out of thin air is game breaking, and the line of sight check only blocks spawning while a player can see the spawnpoint, so a concealed location keeps reinforcements flowing with players nearby
- Keep vehicle and aircraft spawnpoints behind terrain features (ridges, treelines) or well outside the expected engagement range
- Tick Debug Markers while testing to confirm the zones sit where you expect, and untick before the live mission

## Modes of Operation

Spawnpoints link to reinforcement modules in two ways:

**Automatic Mode (Unsynchronized)**
- Leave spawnpoints unsynchronised from reinforcement modules
- The reinforcement module uses the nearest active compatible spawnpoint
- Example: Foot Mobile module uses the nearest active Infantry Spawnpoint

**Manual Mode (Synchronized)**
- Synchronise specific spawnpoints to a reinforcement module
- The module uses only those spawnpoints
- They must still be active (meet activation conditions) to be used
- Useful for controlling exact spawn locations per objective

**Important:** Activation conditions apply in both modes. A synchronised spawnpoint that isn't active (players too far, line of sight blocked, custom condition false) will not be used.

## Supporting Modules

### Path Waypoint

**Path Waypoint** (`reaperCrew_modulePathWaypoint`)
- Makes vehicle-based reinforcements follow a set waypoint path to their destination
- Commonly used to route through difficult terrain
- Synchronise to spawnpoints in traversal order

### Marine LZ

**Marine LZ** (`reaperCrew_moduleMarineLZ`)
- Defines landing zones for marine reinforcements
- Required for marine spawnpoints to function
- Can be linked to multiple spawnpoints, all of which can then use that LZ
- Doesn't have to be 1:1

## Custom Pathing

### Path Waypoint Setup

1. Place Path Waypoint modules along the route
2. Select all waypoints and the spawnpoint
3. Synchronise waypoints to the spawnpoint in order (first synced = first waypoint)
4. The last waypoint becomes the final destination

**Important:** Synchronisation order determines traversal order.

### Position Drift

A random drift of up to 50m is applied to final positions to prevent:
- Multiple vehicles/helicopters landing at the same spot
- Collisions and explosions
- "Arma space program" incidents

## Worked Example: Capturable Objective Spawnpoint

Players must capture a communications compound, which feeds itself reinforcements until taken.

Eden setup:

1. Place an **Infantry Spawnpoint** just behind the compound, out of sight of the main approach:
   - Capturable: ticked
   - Inner Zone: `200` (small enough that only entering the compound captures it)
   - Debug Markers: ticked while testing, unticked for the live mission
2. Resize the outer zone to around 1.5 km so the spawnpoint activates as players approach
3. Place a [Foot Mobile](foot-mobile.md) reinforcement module over the compound and synchronise the spawnpoint to it

Result: reinforcements flow from behind the compound while players fight towards it. Once a player reaches the spawnpoint's inner zone, it is captured and stops permanently. Detect this in a trigger with:

```sqf
myspawnpointLogic getVariable ["reaperCrew_spawnpointCaptured", false]
```

(name the module logic `myspawnpointLogic` via its Variable Name field in Eden).

## Troubleshooting

Spawnpoint never activates:
- Tick Debug Markers to see the zones on the map and confirm players are inside the outer zone but outside the inner zone
- Check no player can see the spawnpoint (line of sight blocks activation)
- Check any Additional Condition returns true
- If Capturable is ticked, check it hasn't already been captured

AI spawn too close to players:
- Increase the Inner Zone radius
- The inner zone defaults to half the outer zone for vehicle, aircraft and marine spawnpoints, and a fixed 1 km for infantry spawnpoints

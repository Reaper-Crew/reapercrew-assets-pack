# Convoy Module

| Editor Name | Classname |
|-------------|-----------|
| Convoy | `reaperCrew_moduleAwesomeConvoy` |

Part of the [AI Mechanics System](ai-mechanics.md). Found in Eden under `Systems (F5) > Modules > Reaper Crew - AI Mechanics`.

## Overview

The Convoy module makes vehicles drive as a convoy, keeping their spacing and reacting to contact. Vehicles dismount crew when engaged, then task rush.

## Quick Start

1. Place a **Convoy** module in Eden
2. Place vehicles with crews (driver and passengers)
3. Synchronise vehicles to the module in order, lead vehicle first
4. Configure convoy behaviour and activation condition
5. Create a variable trigger or set activation code

## Attributes

| Attribute | Property | Type | Default | Description |
|-----------|----------|------|---------|-------------|
| Max Speed | `reaperCrew_moduleAwesomeConvoy_maxSpeed` | Number | 40 | Maximum convoy speed (km/h) |
| Convoy Separation | `reaperCrew_moduleAwesomeConvoy_convSeparation` | Number | 35 | Distance between vehicles (metres) |
| Stiffness Coefficient | `reaperCrew_moduleAwesomeConvoy_stiffnessCoeff` | Number | 0.2 | Lead vehicle braking for separation |
| Damping Coefficient | `reaperCrew_moduleAwesomeConvoy_dampingCoeff` | Number | 0.6 | Braking to minimise relative speed |
| Curvature Coefficient | `reaperCrew_moduleAwesomeConvoy_curvatureCoeff` | Number | 0.3 | Lead vehicle braking on curves |
| Link Stiffness | `reaperCrew_moduleAwesomeConvoy_stiffnessLinkCoeff` | Number | 0.1 | Follower acceleration/braking |
| Path Update Frequency | `reaperCrew_moduleAwesomeConvoy_pathFrequecy` | Number | 0.05 | How often path updates (seconds) |
| Speed Control Frequency | `reaperCrew_moduleAwesomeConvoy_speedFrequecy` | Number | 0.2 | How often speed adjusts (seconds) |
| Speed Mode | `reaperCrew_moduleAwesomeConvoy_speedMode` | Combo | NORMAL | Speed restriction mode |
| Behaviour | `reaperCrew_moduleAwesomeConvoy_behaviourConv` | Combo | pushThroughContact | Contact response behaviour |
| Debug Visualization | `reaperCrew_moduleAwesomeConvoy_debug` | Checkbox | false | Show path visualization |
| Activation Code | `ActivationCode` | String | `activateConvoy == true;` | Condition to start convoy |

## Speed Modes

- **UNCHANGED**: no speed restrictions
- **LIMITED**: restricted speed
- **NORMAL**: standard convoy speed
- **FULL**: maximum configured speed

## Behaviour Modes

- **AWARE**: standard aware behaviour
- **pushThroughContact**: try to push through when engaged

## How It Works

Setup phase:
1. Vehicles and crews start with simulation disabled
2. Hit event handlers are added to detect contact
3. The convoy waits for the activation condition

Activation phase:
1. Simulation is enabled on vehicles and drivers
2. The convoy moves off along its route

Contact phase:
1. A hit from an enemy dealing damage > 0.25 triggers contact
2. All vehicles stop (fuel depleted)
3. Crew other than gunners dismount and move to cover
4. Gunners stay in their vehicles

Post-contact phase:
1. The global CBA event `rc_convoy_contacted` is raised with `[module, vehicles]`
2. After 2 minutes, groups run LAMBS task rush 30 seconds apart, simulating the enemy retaking the initiative
3. After 30 minutes, vehicles are added to garbage collection

## Code Examples

Simple activation variable:
```sqf
// In init.sqf or trigger:
activateConvoy = true;
```

Custom contact response:
```sqf
// In init.sqf
["rc_convoy_contacted", {
    params ["_module", "_vehicles"];
    hint "Convoy under attack!";
}] call CBA_fnc_addEventHandler;
```

Trigger-based activation:
```sqf
// In the "Activation Code" field:
triggerActivated convoyStartTrigger
```

## Worked Example: Convoy Ambush Scenario

1. Place convoy vehicles along a road
2. Place and configure the Convoy module
3. Synchronise vehicles to the module in order (first synced is the lead)
4. Set Activation Code to a variable: `convoyStart`
5. Place a trigger near the ambush point that sets `convoyStart = true;`
6. Listen for `rc_convoy_contacted` for mission-specific responses

## Tips

- Synchronise vehicles in convoy order (lead vehicle first)
- Give the travel waypoint to the lead vehicle only
- Place vehicles on roads with clear paths
- Keep dismounted infantry in separate groups from the vehicle crews
- Adjust separation to vehicle size (trucks need more space). Vehicles too close together can have unintended effects

## Troubleshooting

**Convoy not starting:**
- Check activation condition syntax
- Check the activation variable is being set
- Make sure vehicles have crews assigned
- Give the convoy a decent lead time, as AI can misbehave and take a while to get into position

**Vehicles not following properly:**
- Move problematic vehicles ahead using Zeus
- **Never** remote control convoy units. Changing locality breaks the script entirely

**Vehicles colliding:**
- Increase Convoy Separation
- Reduce Max Speed for tight roads

**Crew not dismounting:**
- Contact detection requires damage > 0.25
- Enemy must be the damage source
- Gunners intentionally stay mounted

# Reaper Crew Assets Pack - Documentation

## Overview

The Reaper Crew Assets Pack is a collection of systems, modules and assets for Arma 3 mission making. This documentation covers setting them up in a mission.

## Requirements

### Required Addons
- CBA_A3: Community Base Addons
- ACE3: Advanced Combat Environment
- LAMBS Danger: AI Enhancement Framework
- ZEN: Zeus Enhanced
- ACRE2: Advanced Combat Radio Environment

## Documentation

### Getting Started

- [Quick Reference](docs/quick-reference.md): mission maker cheat sheet
- [Module Index](docs/modules.md): every Eden module with classnames and links
- [Credits](docs/credits.md): third-party images in the pack

### AI Systems

- [AI Common](docs/systems/ai/ai-common.md): faction, unit pools and skill configuration
- [AI Mechanics](docs/systems/ai/ai-mechanics.md): overview and shared concepts
  - [Garrison Area](docs/systems/ai/garrison.md): populate buildings with defenders
  - [Patrol Area](docs/systems/ai/patrol.md): roaming patrols in a zone
  - [Suppress Area](docs/systems/ai/suppress-position.md): suppressive fire positions
  - [Convoy](docs/systems/ai/convoy.md): vehicle convoys with contact behaviour
  - [Unlimited Ammo](docs/systems/ai/unlimited-ammo.md): infinite ammunition for synced vehicles
  - [Surrender Area](docs/systems/ai/surrender-area.md): scripted ACE surrenders

### Reinforcements

- [Reinforcements System](docs/systems/reinforcements/reinforcements-system.md): overview, CBA settings, zone ceiling and wave mechanics
  - [Spawnpoints](docs/systems/reinforcements/spawnpoints.md): spawn locations, zones, capturable objectives, pathing
  - [Infantry - Foot Mobile](docs/systems/reinforcements/foot-mobile.md): infantry that rush on foot
  - [Infantry - Motorised](docs/systems/reinforcements/motorised.md): vehicle-delivered infantry
  - [Infantry - Helicopter](docs/systems/reinforcements/helicopter.md): heli-delivered infantry (land or fastrope)
  - [Infantry - Marine](docs/systems/reinforcements/marine.md): boat-delivered infantry
  - [Infantry - Streamer](docs/systems/reinforcements/streamer.md): one-shot trickle of individual infantry
  - [Marauding Vehicles & Aircraft](docs/systems/reinforcements/marauding.md): persistent vehicle and air pressure

### Mission Systems

- [Mission Mechanics](docs/systems/mission-mechanics/mission-mechanics-system.md): Interaction Objectives and Timed Tasks
- [Ambience](docs/systems/ambience/ambience-system.md): Ambient CAS strikes

### Support Systems

- [Logistics](docs/systems/logistics/logistics-system.md): resupply points, vehicle delivery and respawn vehicles
- [Player Management](docs/systems/player/player-management.md): loadouts, ACRE and player utilities

### Development

- [Developer Guide](docs/developer-guide.md): addon development
- [Common Files Reference](docs/common-files.md): shared utilities and functions
- [Functions Reference](docs/functions.md): public function documentation

## CBA Settings Categories

All systems are configured in CBA Settings (`Options > Addon Options`) under these categories:

- **Reaper Crew - AI Common**: global AI configuration (faction, unit pools, skills)
- **Reaper Crew - AI Reinforcements**: reinforcement system settings and debugging
- **Reaper Crew - Logistics**: resupply crate contents and delivery settings

Save CBA settings in the **Mission** tab so they persist with the mission file.

## Module Categories in Eden Editor

Modules are under `Systems (F5) > Modules`:

- **Reaper Crew - AI Mechanics**: AI behaviour modules (Garrison, Patrol, Suppress, Convoy, Unlimited Ammo, Surrender Area)
- **Reaper Crew - Reinforcements**: spawnpoints and reinforcement modules
- **Reaper Crew - Ambience**: ambient effects modules (CAS strikes)
- **Reaper Crew - Mission Mechanics**: gameplay modules (Interaction Objective, Timed Task)
- **Reaper Crew - Logistics**: resupply and vehicle management
- **Reaper Crew - Player Management**: player utility modules

## Headless Client Support

All reinforcement and AI systems support headless clients (HC). AI spawning and management is distributed to any connected headless clients, reducing server load in multiplayer missions.

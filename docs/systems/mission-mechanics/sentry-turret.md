# Sentry Turret

## Overview

An AI sentry gun that engages enemies on its own with a six-barrel minigun. Players carry it as an inventory item and place it with ACE, and mission makers and Zeus can place it directly. It needs no modules or scripting.

| Object | Classname |
|--------|-----------|
| Sentry Turret (inventory item) | `reaperCrew_SentryTurret_Item` |
| Sentry Turret (BLUFOR) | `reaperCrew_SentryTurret_B` |
| Sentry Turret (OPFOR) | `reaperCrew_SentryTurret_O` |
| Sentry Turret (Independent) | `reaperCrew_SentryTurret_I` |

## Getting the item

The item is in the ACE arsenal under misc items. It weighs about 11 kg (mass 240), so it fits a Kitbag, Carryall or large Bergen but not an Assault Pack. Add it to loadouts or crates like any other item.

## Placing

1. ACE self interaction > Equipment > **Place sentry turret**.
2. A preview of the turret follows 1.5 m in front of the player, facing the way they face. The player walks while placing.
3. Scroll to rotate it. Left click to place, right click to cancel.
4. Placing takes 5 seconds. Moving more than 3 m away cancels it.

It fights for the placing player's side: BLUFOR, OPFOR or Independent. Players on any other side cannot place it and keep the item.

## Placing in Eden or Zeus

Each side's version is under that side's Turrets (for example NATO > Turrets), beside the vanilla autonomous turrets. It is placed with its AI crew and a full belt, and players can pick it up as above. Its crew skill follows the mission's settings; turrets placed from the item have full skill.

## Behaviour

- Engages enemies with an AI crew, as the vanilla autonomous turrets do. It fires most readily within about 1000 m and can reach out to 1500 m.
- Turns through 360 degrees and elevates from -20 to +35 degrees.
- When placed, and after 30 seconds without contact, it sweeps 60 degrees either side of the direction it was placed facing and gives a searching beep every few seconds.
- Sounds a target acquired tone when contact interrupts the sweep, and a standby tone when the sweep resumes.
- Screens on the back of its sensor unit show the rounds remaining in amber and its status: SEARCH (green) while sweeping, ENGAGE (red) after contact, EMPTY (amber) with no rounds.
- Carries a 1000-round belt of 7.62 mm tracer and stops firing when empty. Players can rearm it with ACE from a vehicle ammo source, such as the logistics Vehicle Ammo crate.
- UAV terminals cannot connect to it, so players cannot take control of it.

## Picking up

ACE interaction on the turret > **Pick up sentry turret**. Any player can pick up any sentry turret if their inventory has room. The item keeps the turret's remaining rounds, so placing it again, by anyone, continues from the same count. A new item from the arsenal holds a full belt.

Players can also drag and carry a placed turret with ACE. It stops firing while moved and resumes when dropped.

## Destruction

Sustained rifle fire, a heavy machine gun or explosives destroy it. A single rifle round does not. A destroyed turret leaves a pile of scrap metal, which the mission's wreck settings treat as a vehicle wreck. Set `wreckManagerMode` in `description.ext` if the scrap should be cleaned up.

## Events and logging

Placing, picking up and destruction are logged to the server RPT with the prefix `[RC Sentry]`.

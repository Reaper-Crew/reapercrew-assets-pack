# Logistical System

## Overview

The logistical system is our in-house system for spawning resupply crates and other resources during operations. Spawning crates only when needed reduces the number of objects on the map and keeps resupply crates out of the spawn area.

## Quick Start

Place an object to use as the resupply point. Any object works, but we prefer a single cargo container, since it looks the part and takes up little space.

Next, go to `Systems (F5) > Modules > Reaper Crew - Logistics > Resupply Point` and place the module next to the cargo container.

Then synchronise the module to the cargo container.

![](https://imgur.com/eO3Wqxb.png)

The resupply module's settings are in the addon settings under 'Reaper Crew - Logistics'. Add a comma-separated list of classnames for each category, or leave a category blank if you have no magazines of that type to add.

*Note: The Export function on the BI Virtual Arsenal is a simple way to get these classnames.*

![](https://imgur.com/5GlZ3tx.png)

Save these settings under the 'mission' settings, rather than the server or client settings.

Once spawned, all supply crates can be moved with ACE dragging, however heavy their contents. The medical crate can also be carried, so it can be lifted over obstacles.

## Vehicle Deliveries

The Vehicle Delivery system lets players replace vehicles lost during operations. It is most needed for assets that cannot be loaded into other vehicles, such as tanks, SPGs and some cars.

Once requested, the vehicle is driven by AI to the players' location. It is immune to all damage on the way, to stop the AI driver breaking it on trees and other objects. Immunity ends when the waypoint is reached, and the AI driver is deleted along with its temporary group, so repeated deliveries don't leave empty groups behind. Wait for the waypoint to complete fully, or the vehicle may stay immune to damage.

The settings for this system are under 'Reaper Crew - Logistics'.

* Deliverable Vehicles: a comma-separated list of vehicles that can be requested
* Permitted Groups: a comma-separated list of group callsigns that can request vehicles

Once configured, request vehicles with ACE Self Interact > Equipment > Select vehicle

![Imgur](https://imgur.com/1Le3H6U.png)
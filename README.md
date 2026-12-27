# KSP Shuttle GPC

A Space Shuttle flight computer for Kerbal Space Program, written in kOS. It flies the Orbiter from launch to wheels stop at the Shuttle Landing Facility and shows the original display formats: ascent trajectory, OMS maneuver, entry trajectory, VERT SIT, HORIZ SIT, and others.

![Final approach](docs/approach.jpg)

![CRT 1, keyboard, CRT 2, and flight control panel](docs/panel.png)

The [Crew Operations Manual](docs/Shuttle-GPC-Crew-Operations-Manual.pdf) covers the displays, the keyboard, all procedures, and fault messages.

```
Ships/Script/           kOS flight software and display images
Ships/VAB/              craft
GameData/ShuttleGPC/    ModuleManager patches
plugin/                 KSP plugin: head-up display
docs/                   Crew Operations Manual
```

## Requirements

| Mod | Version tested |
| --- | --- |
| KSP with Breaking Ground | 1.12.5 |
| kOS | 1.6.0.1 |
| ModuleManager | 4.2.3 |
| Kerbal Konstructs | 1.12.3 |
| B9PartSwitch | 2.21.0.4 |
| Habtech Robotics | 1.0.1 |
| VaporVent | 1.1.12.2 |

Also required: Sol at Quarter scale, Katniss's Cape Canaveral, Benjee10 Shuttle Orbiter, Benjee10 shared assets, Benjee10 Orion, ORANGES, Photon Corporation, and Modular Launch Pads.

## Install

1. Download the zip from the latest release and copy `Ships` and `GameData` into the KSP folder.
2. In the VAB, load the craft `SPACE SHUTTLE`.
3. On the pad, open the kOS terminal of the forward fuselage and enter `run shuttle.`

## First flight

| Step | Keys |
| --- | --- |
| Target orbit | `ITEM 10 +51.6 +250 +250 EXEC` |
| Launch | `EXEC` |
| OMS 2 | `ITEM 27 EXEC`, then `EXEC` within 15 seconds of ignition |
| Find a deorbit opportunity | `OPS 301 PRO` |
| Deorbit burn | `OPS 302 PRO`, `ITEM 27 EXEC`, then `EXEC` within 15 seconds of ignition |
| Entry and landing | automatic |

The head-up display appears during the approach, in the cockpit view and in the exterior view. `Alt+H` removes symbols step by step. `F2` does not hide it.

## Build the HUD plugin

From Git Bash with the .NET SDK installed:

```
KSP="/c/path/to/Kerbal Space Program" bash plugin/build.sh
```

## Licence

[CC BY-NC-ND 4.0](LICENSE). This is a fan project. It is not affiliated with NASA.

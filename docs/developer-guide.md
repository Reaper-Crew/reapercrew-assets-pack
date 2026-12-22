# Developer Guide

## Preface

This guide shows how to build a local copy of the Reaper Crew Assets pack for development. It assumes:

* You have Git & Mikero's tools installed
* You're happy to use the command line
* You have your P: drive configured
* You may need stub files for missing models before the PBOs will build.

Open a `Command Prompt` window, go to your P: drive and create the directories:

```powershell
P:
mkdir P:\RC_Assets_Pack P:\RC_Assets_Pack_CUP P:\RC_Assets_Pack_CUP_TERRAINS P:\RC_Assets_Pack_CWR3
mkdir P:\@ASSETS_PACK P:\@ASSETS_PACK_CUP P:\@ASSETS_PACK_CUP_TERRAINS P:\@ASSETS_PACK_CWR3
```

Clone the repositories into them:

```powershell
git clone https://github.com/Reaper-Crew/reapercrew-assets-pack.git P:\RC_Assets_Pack
git clone https://github.com/Reaper-Crew/reapercrew-assets-pack-cup.git P:\RC_Assets_Pack_CUP
git clone https://github.com/Reaper-Crew/reapercrew-assets-pack-cup-terrains.git P:\RC_Assets_Pack_CUP_TERRAINS
git clone https://github.com/Reaper-Crew/reapercrew-assets-pack-cwr3.git P:\RC_Assets_Pack_CWR3
```

The repository root contains `build_all.ps1`. It is optional, and converts `.tga` textures to `.paa` and builds all of the PBOs in one command. By default it builds only the main assets pack; the variables change this.

Open the file in a text editor and point these variables to the imageToPAA EXE (part of the A3 Tools set) and the PBOProject EXE (in your Mikero's tools install):

```powershell
$imageToPaa = '<imagetoPAA EXE>'
$pboProject = '<PBOProject EXE>'
```

Then run the script from the command line:

```powershell
.\build_all.ps1
```

or double-click it in Explorer.

## Code Conventions

To keep configuration consistent:

* Start classnames with `reaperCrew`, not `RC` or anything else
* Every folder needs a `$PBOPREFIX$.txt` file.
* Only inherit from or reference base game assets or the approved dependencies (below)

## Approved Dependencies

* CBA
* ACE3
* LAMBS AI

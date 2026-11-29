# Advanced Mythic Tracker

A World of Warcraft addon for Mythic+ players who want a customizable timer, objective tracking, run history, and a streamlined challenge dashboard.

![World of Warcraft](https://img.shields.io/badge/World%20of%20Warcraft-Addon-blue)
![Interface](https://img.shields.io/badge/Interface-12.1.5%20%7C%2012.1.7-lightgrey)
![Lua](https://img.shields.io/badge/Lua-Addon-orange)

## Features

- Customizable Mythic+ timer with key, enemy forces, objective, and death information
- Configurable layout, colors, styles, fonts, alignment, and element visibility
- Personal-best tracking and weekly run history
- Detailed run summaries with boss splits and enemy-forces completion
- Abandoned-run tracking
- Dungeon teleport data and keystone quality-of-life options
- Live Mythic+ dashboard for keys, dungeons, runs, party information, and Great Vault progress
- Animated or static preview mode for testing timer layouts
- Profiles for switching timer configurations
- Localization support
- Minimap and addon-compartment access
- Optional dashboard skinning for ElvUI, WindTools, Aurora, and EllesmereUI

## Compatibility

Retail:

- 12.1.5 (interface `120105`)
- 12.1.7 (interface `120107`)

Both versions are listed in `AdvancedMythicTracker.toc`, so neither client marks the addon out of date.

## Dashboard

Open the Tracker tab in Group Finder, or bind `AMT_DASHBOARD`. `/amt` opens options. The dashboard cannot be opened or closed in combat.

The dashboard includes:

- Party and dungeon information
- Recent and historical runs
- Great Vault progress
- Keystone details
- Available dungeon teleport shortcuts
- Localized realm information

## Timer

The timer is organized into configurable groups:

- Key information
- Timer
- Objectives
- Enemy forces
- Deaths and split information

You can enable or disable elements, reorder groups, adjust alignment and spacing, collapse elements, change styles, and nudge individual components.

### Preview commands

```text
/amt demo
/amt demo live
```

- `/amt demo` opens the static preview.
- `/amt demo live` opens the animated preview.

Exit preview mode with `/amt demo`.

## Commands

```text
/amt              Open Advanced Mythic Tracker options
/amt demo         Toggle static or animated demo preview
/amt style <name> Apply a timer style
/amt undo         Undo the previous style change
/amt version      Print the addon version
```

## Installation

### From a release

1. Download the latest packaged addon release.
2. Extract `AdvancedMythicTracker`.
3. Place the folder inside:

```text
World of Warcraft/_retail_/Interface/AddOns/
```

4. Restart or reload World of Warcraft.

### For development

Clone the repository directly into your World of Warcraft addon directory:

```bash
cd "World of Warcraft/_retail_/Interface/AddOns"
git clone https://github.com/Co2Noss/AdvancedMythicTracker.git
```

The libraries under `Libs/` are part of the addon. You do not install LibStub, CallbackHandler, AceComm, or the other libraries separately.

## Repository structure

```text
Core/          Addon bootstrap, database, events, communication, profiles
State/         Shared in-challenge and timer state
Providers/     Live Mythic+ data and synthetic demo data
Timer/         Timer frames, layout, rendering, tooltips, and styles
Modules/       Timer, analytics, deaths, forces, objectives, and QoL modules
Dashboard/     Mythic+ dashboard UI and data presentation
Options/       Addon options, widgets, pages, profiles, and bindings
Data/          Realm, season, and teleport data
Locales/       Localization
Media/         Fonts, frame textures, icons, and masks
Libs/          Bundled libraries (LibStub, CallbackHandler, AceComm, and the rest)
.github/       Automatic packaging and release workflow
```

## Architecture

The addon initializes through `Core/Bootstrap.lua`, loading the saved database and enabling registered modules after `PLAYER_LOGIN`. During a Mythic+ challenge, the live provider updates the shared state in `State/State.lua`, and the timer renderer redraws dirty groups.

Data is divided into clear responsibilities:

- `Providers/Live.lua` supplies live challenge data.
- `Providers/Demo.lua` supplies synthetic data for previews.
- `Modules/Analytics.lua` persists personal bests and run history.
- `Timer/Layout.lua` performs timer element layout and overflow management.
- `Dashboard/` presents keys, runs, party, dungeons, and vault information.
- `Options/` provides profile-aware configuration controls.

## Saved data

The addon stores profile settings and run records in:

```text
AdvancedMythicTrackerDB
```

The database includes:

- Profile selections and profile keys
- Timer and minimap settings
- Personal-best splits
- Run history
- Abandon counts
- Quality-of-life preferences

## Dependencies

These libraries are included under `Libs/` and loaded by `Libs/embeds.xml`. They do not need to be installed on their own:

- LibStub
- CallbackHandler
- LibSharedMedia
- LibDeflate
- AceComm and ChatThrottleLib
- LibKeystone
- LibSpecialization
- LibDataBroker
- LibDBIcon

## Releases

Pushing a Git tag triggers `.github/workflows/release.yml`. The workflow uses the BigWigsMods packager to package the addon and publish a release to GitHub and CurseForge.

CurseForge requires the `CF_API_KEY` repository secret. GitHub releases require the workflow-provided `GITHUB_TOKEN`.

## Contributing

1. Fork the repository.
2. Create a branch for your feature or fix.
3. Keep WoW API and Lua compatibility in mind.
4. Test changes in-game, using `/amt demo` for timer UI work.
5. Open a pull request with a clear description and screenshots for UI changes.

## License

No license file is currently included in this repository. All rights remain with the repository author unless a license is added.

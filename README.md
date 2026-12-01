# Advanced Mythic Tracker

[![Version](https://img.shields.io/github/v/release/Aeon234/AdvancedMythicTracker?style=for-the-badge&label=Version&color=538AED)](https://github.com/Aeon234/AdvancedMythicTracker/releases/latest)
[![Downloads](https://img.shields.io/curseforge/dt/1037826?style=for-the-badge&label=Downloads&logo=curseforge&logoColor=white&color=F16436)](https://www.curseforge.com/projects/1037826)

[![CurseForge](https://img.shields.io/badge/CurseForge-F16436?style=for-the-badge&logo=curseforge&logoColor=white)](https://www.curseforge.com/projects/1037826)
[![GitHub Release](https://img.shields.io/badge/GitHub%20Release-121013?style=for-the-badge&logo=github&logoColor=white)](https://github.com/Aeon234/AdvancedMythicTracker/releases)

Advanced Mythic Tracker is a Mythic+ addon for retail World of Warcraft. It adds a Tracker tab to the
Group Finder with your keystone, rating, season dungeons, weekly runs, Great Vault and your party's keys,
and replaces Blizzard's Mythic+ tracker with its own timer while you're in a key.

## Features

### Dashboard

Open the Group Finder (**I**) and click the **Tracker** tab. You can also bind a key to it under
Key Bindings → Advanced Mythic Tracker.

- **Top bar**: the key in your bags, your Mythic+ rating, your best run this week and this season, and the
  current affixes. Shift-click your rating to link it in chat, or right-click it to copy your Raider.IO link.
- **Season dungeons**: every dungeon this season sorted by score, with your best level and time. A time
  over the timer shows in red. Click a dungeon icon to teleport there. A grayed-out icon is on cooldown, and
  a faded one is a teleport you don't have yet; its tooltip tells you which key level to time.
- **This week's runs**: every key since the weekly reset, newest first, including depleted and abandoned
  ones. Hover a run to see its score and boss kill times against your personal best. Runs the addon
  recorded also show each player's spec.
- **Great Vault**: your dungeon row with its eight pips and three reward slots, plus the time until reset.
  Click a slot to open the vault. The track glows when you have rewards to collect.
- **Party keystones**: your group's keys, highest first. Hover a player for their rating and best level in
  each dungeon. Party members don't need this addon, since keys are also read from BigWigs, Details!,
  EnhanceQoL and other addons that share them.

The dashboard uses Blizzard's art. With ElvUI, Aurora or EllesmereUI installed, it uses their skin instead.

### Mythic+ timer

- Counts up or down, with the +1, +2 and +3 times marked. The bar changes color when you drop a tier.
- Enemy forces count and percentage.
- Boss kill times compared to your personal best.
- Deaths and the time they cost, with a tooltip of who died.
- Dungeon name, key level and affixes.

It comes with three styles: Minimal, Panel and Aeon. You can drag elements into a different order and set
the font, color and bar texture of each one, with LibSharedMedia support. Preview mode fills the timer
with sample data so you can set it up outside a key.

While the timer is up, Blizzard's objective tracker is hidden, and it comes back when the key ends.
Kaliel's Tracker is hidden the same way. If you'd rather keep your tracker, turn the timer off under
**Timer → General**. The dashboard keeps working without it.

### Other

- **Auto-slot keystone**: puts your key in the Font of Power for you.
- **Auto-gossip**: in a key, picks the NPC dialogue option when there's only one. Hold Ctrl to skip it.
- **Profiles**: per character, with import and export.

## Commands

Settings open with `/amt`, the minimap button or the addon compartment.

| Command                                 | What it does                |
| --------------------------------------- | --------------------------- |
| `/amt`                                  | Open or close the settings  |
| `/amt demo`                             | Toggle the timer preview    |
| `/amt demo live`                        | Toggle an animated preview  |
| `/amt style minimal`, `panel` or `aeon` | Switch the timer style      |
| `/amt undo`                             | Undo the last style switch  |
| `/amt version`                          | Print the installed version |

## Languages

English and Russian. Thanks to Hollicsh for the Russian translation.

If you want to add a language, copy `Locales/ruRU.lua`, change the locale check at the top, translate the
right-hand side of each line and add your file to `Locales/Locales.xml`. Anything you leave untranslated
shows in English.

## Bugs and suggestions

Use the [issue tracker](https://github.com/Aeon234/AdvancedMythicTracker/issues). If you got a Lua error,
include the full text. [BugSack](https://github.com/funkydude/BugSack) makes it easy to copy.

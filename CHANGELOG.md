# Advanced Mythic Tracker

## 3.1.2

- Updated the Russian translation, with shorter and clearer text. Thanks to Hollicsh.

## 3.1.1

Fixes:

- The timer hides Kaliel's Tracker during a key again. A recent Kaliel's Tracker update changed how other
  addons hide it, and the timer still used the old way, so both showed at once.

## 3.1.0

- Updated for patch 12.1.5.

Settings:

- Escape closes the settings window.

Fixes:

- The timer now hides Blizzard's objective tracker during a key without running Blizzard's tracker code, which
  could cause blocked-action errors when an action bar is snapped to the tracker in Edit Mode.
- Hiding or showing the objective tracker during combat now waits until combat ends. After a reload mid-pull, the
  tracker stays visible until then.

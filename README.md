# Target Beacon

**0.1.3-dev** — a small standalone World of Warcraft: Forever addon by Chuckle Warriors.

Automatically enables Blizzard's built-in minimap tracking for your selected target. It remembers your preference per character and restores it when entering the world. The client decides which targets and ranges can be displayed; no custom coordinates, raid markers, automation or extra tracking types.

## Install

1. Download and extract the versioned installation package. If using GitHub’s source ZIP, open its outer repository folder first; it is not the addon folder.
2. Copy the **TargetBeacon** folder into `World of Warcraft\_forever_\Interface\AddOns\`.
3. Completely restart WoW for a new addon, and enable Target Beacon in the AddOns list.
4. Select an NPC or creature near you and look for the native target marker on your minimap.

### Upgrading from 0.1.2-dev or earlier

1. Close WoW completely. Move the old `CWMinimapTarget` folder **out of AddOns** and install the new `TargetBeacon` folder; do not keep both installed.
2. Optional: to preserve the previous on/off preference, locate `_forever_/WTF/Account/<account>/<realm>/<character>/SavedVariables/CWMinimapTarget.lua` for each character. Copy it to `TargetBeacon.lua` in the same folder **only if that destination does not already exist**. Keep the original as a backup.
3. Restart WoW. Target Beacon migrates the copied legacy preference into its new SavedVariables table. Without a copied file, tracking defaults to enabled; you can change it from the settings page.

WoW's saved-variable filenames are tied to the addon name, so changing the folder cannot automatically load the old file. Do not copy the GitHub repository wrapper folder into AddOns.

To build the installation package from source, run `python3 scripts/package.py`. The output is a versioned ZIP in `dist/`, with only the installable addon folder inside.

## Settings

Open **Esc > Options > AddOns > Target Beacon** and tick or untick **Show current target on minimap**. Your choice is saved per character and applied immediately, or when combat ends. You can also use `/mtarget options` to open the page directly.

## Commands

- `/targetbeacon` or `/targetbeacon status` — report saved and observed tracking state.
- `/targetbeacon on` — enable tracking and remember the choice.
- `/targetbeacon off` — disable tracking and remember the choice.
- `/targetbeacon toggle` — switch the saved preference.
- `/targetbeacon options` — open the native AddOns settings page.

`/cwtarget` and `/mtarget` remain aliases. The saved addon preference is authoritative at loading screens; use the addon settings or these commands rather than the native tracking menu to change it permanently. If the interface does not expose the Target filter, try `/console minimapTrackingShowAll 1` and then `/cwtarget on`. This expands the native tracking menu and is not changed automatically by this addon.

## Compatibility and status

Target: WoW Forever 1.60.1, interface 16001. The first playable uses documented `C_Minimap` APIs and the native `Enum.MinimapTrackingFilter.Target` filter. It has no dependencies, no custom minimap overlay and no continuous polling. Changes defer during combat.

Local mock tests cover tracking lookup, safe changes, persistence, combat deferral, retry, unavailable APIs and the native settings adapter. Live-client verification is still required: NPC/hostile/player targets, clearing target, range, relogging, loading screens and the AddOns settings page.

See [ADDON_SPEC.md](ADDON_SPEC.md), [PRODUCTIONPLAN.md](PRODUCTIONPLAN.md), and [AGENTS.md](AGENTS.md).

See [CHANGELOG.md](CHANGELOG.md) for the development history. This is a development preview, not a verified public release.

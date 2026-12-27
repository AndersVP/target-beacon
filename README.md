# Minimap Target

**0.1.1-dev** — a small standalone World of Warcraft: Forever addon by Chuckle Warriors.

Automatically enables Blizzard's built-in minimap tracking for your selected target. It remembers your preference per character and restores it when entering the world. The client decides which targets and ranges can be displayed; no custom coordinates, raid markers, automation or extra tracking types.

## Install

1. Download the source ZIP from GitHub (or extract the install package).
2. Copy the **CWMinimapTarget** folder into `World of Warcraft\_forever_\Interface\AddOns\`.
3. Completely restart WoW for a new addon, and enable Minimap Target in the AddOns list.
4. Select an NPC or creature near you and look for the native target marker on your minimap.

## Settings

Open **Esc > Options > AddOns > Minimap Target** and tick or untick **Show current target on minimap**. Your choice is saved per character and applied immediately, or when combat ends. You can also use `/mtarget options` to open the page directly.

## Commands

- `/cwtarget` or `/cwtarget status` — report saved and observed tracking state.
- `/cwtarget on` — enable tracking and remember the choice.
- `/cwtarget off` — disable tracking and remember the choice.
- `/cwtarget toggle` — switch the saved preference.
- `/cwtarget options` — open the native AddOns settings page.

`/mtarget` is a short alias. The saved addon preference is authoritative at loading screens; use the addon settings or these commands rather than the native tracking menu to change it permanently. If the interface does not expose the Target filter, try `/console minimapTrackingShowAll 1` and then `/cwtarget on`. This expands the native tracking menu and is not changed automatically by this addon.

## Compatibility and status

Target: WoW Forever 1.60.1, interface 16001. The first playable uses documented `C_Minimap` APIs and the native `Enum.MinimapTrackingFilter.Target` filter. It has no dependencies, no custom minimap overlay and no continuous polling. Changes defer during combat.

Local mock tests cover tracking lookup, safe changes, persistence, combat deferral, retry, unavailable APIs and the native settings adapter. Live-client verification is still required: NPC/hostile/player targets, clearing target, range, relogging, loading screens and the AddOns settings page.

See [ADDON_SPEC.md](ADDON_SPEC.md), [PRODUCTIONPLAN.md](PRODUCTIONPLAN.md), and [AGENTS.md](AGENTS.md).

See [CHANGELOG.md](CHANGELOG.md) for the development history. This is a development preview, not a verified public release.

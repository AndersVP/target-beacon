# Changelog

## 0.1.3-dev
- Rename the installation folder and TOC to TargetBeacon.
- Update internal setting and slash command identifiers and the GitHub website URL.
- Retain /cwtarget and /mtarget aliases.
- Document how to copy an existing per-character settings file and migrate its legacy preference.

## 0.1.2-dev
- Rename the addon display name, options category and chat prefix to Target Beacon.
- Add /targetbeacon as an additional slash command alias.
- Provide a versioned, install-ready ZIP without the GitHub source wrapper.
- Preserve the existing internal addon folder and per-character saved preferences.

## 0.1.1-dev
- Added a native AddOns settings page with an immediate, per-character tracking toggle.
- Added /mtarget options and /cwtarget options to open the page.
- Kept the checkbox and slash commands synchronized with the same preference.
- Added AddOn list icon metadata and improved installation documentation.
- Tracking remains usable if the settings API is unavailable.

## 0.1.0-dev
- First playable with native minimap target tracking.
- Saved preferences, bounded retry after loading, combat deferral and status commands.
- Mocked local Lua tests. Live Forever validation pending.

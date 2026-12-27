# Minimap Target — Addon Specification

## Goal
When enabled, the active selected target appears on the minimap whenever the game's native target-tracking system can display it.

## First playable
- Native target tracking enabled by default on new character settings.
- Per-character preference persisted across sessions.
- Apply preference on PLAYER_ENTERING_WORLD, with at most one delayed retry if the API is not ready.
- Native Settings > AddOns > Minimap Target checkbox for the saved preference.
- Slash commands on/off/toggle/status/options; status shows the client's reported state separately from the saved preference; options opens the native settings page.
- Defer actual writes during combat.
- Other tracking filters, including Focus and resource tracking, remain untouched.
- If unavailable, explain the native full-menu CVar as a manual fallback; never alter it automatically.

## Non-goals
No arbitrary unit position extraction, radar, visibility extension, raid markers, custom target marker assets, automatic target selection, minimap replacement, focus tracking or profile-sharing. No claims that targets outside native range or in every instance will be visible.

## Architecture
- Core.lua: resolve the native Target enum to a runtime list index, read state, make idempotent change and verify returned state.
- Options.lua: standalone native Settings integration using a proxy setting bound to the existing preference.
- Main.lua: event adapter, SavedVariables, combat deferral, bounded retry and slash command interface.

## API evidence (2026-12-27)
- https://wowaddons.gg/forever-api/C_Minimap — client-derived Forever API documentation, including the tracking functions.
- https://wowaddons.gg/forever-api/MinimapConstants — Target filter enum.
- https://warcraft.wiki.gg/wiki/CVar_minimapTrackingShowAll — native advanced tracking menu switch.
- https://warcraft.wiki.gg/wiki/API_C_Minimap.GetTrackingInfo — current table return signature.
- https://www.curseforge.com/wow/addons/forever-minimap-target — independent evidence that native target tracking is possible on Forever; no third-party implementation code or assets used.
- https://github.com/ericosg/wow-forever-addons/blob/main/kb/research/modern-api-patterns.md — Forever Settings API signatures; no source implementation copied.

API availability, settings menu and visible marker behavior must still be verified in the live target build. The implementation uses original code and documented API names.

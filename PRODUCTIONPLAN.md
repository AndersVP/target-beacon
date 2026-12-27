# Production Plan — Minimap Target

Version: 0.1.1-dev

## M0 — feasibility and first playable
- [x] Research native Forever minimap API and Target filter.
- [x] Scaffold standalone addon and documentation.
- [x] Implement native tracking lookup and preference lifecycle.
- [x] Local Lua 5.4 mocked core/event adapter fixtures passed (2026-12-27).
- [ ] Verify runtime in actual WoW Forever build.

## M1 — settings and publication preparation
- [x] Add native Settings > AddOns category and target tracking checkbox.
- [x] Preserve one per-character preference shared with slash commands.
- [x] Add discoverable options command, metadata, icon reference and changelog.
- [x] Local Lua 5.4 settings adapter and existing core/event fixtures passed (2026-12-27).
- [ ] Verify category, checkbox and icon in the live client.
- [ ] Choose a distribution license before public distribution.
- [ ] Confirm publication approval.

## M2 — live acceptance gates
- [ ] Start WoW with interface 16001 addon installed; no Lua errors.
- [ ] Target a nearby NPC, hostile creature, and player where supported; confirm native target marker.
- [ ] Clear target; verify marker disappears.
- [ ] Use /cwtarget off and on, then relog and zone; state persists.
- [ ] Open Esc > Options > AddOns > Minimap Target, toggle the checkbox, and verify saved and client state.
- [ ] Change the setting through /cwtarget while the settings page is open; verify checkbox refresh.
- [ ] Open settings via /mtarget options; verify correct category and no duplicate entry.
- [ ] Test with herbs/mining or other tracking enabled; confirm those settings remain unchanged.
- [ ] Test in and out of combat; no blocked action errors, deferred preference applied.
- [ ] If Target filter is absent, verify behavior after /console minimapTrackingShowAll 1.
- [ ] Record client build and observed limitations.

Next: owner installs the first playable and runs live acceptance gates. Do not label the addon stable prior to live validation.

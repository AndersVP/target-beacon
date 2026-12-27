# AGENTS.md — Minimap Target

## Mission
Build a small, standalone WoW Forever quality-of-life addon for showing the player's selected target on the minimap. Keep the scope narrow and let Blizzard determine eligible targets and marker display.

## Read before working
- Read ADDON_SPEC.md, PRODUCTIONPLAN.md, existing implementation and tests.
- Inspect git status, branches and recent commits. Preserve unrelated work.
- The owner is the product/design authority. Ask before expanding functionality beyond approved scope.

## Development principles
- Target Forever 1.60.1 (interface 16001) first. Verify live API signatures and behavior before asserting support.
- Use native Lua, native tracking APIs and per-character SavedVariables. No external service, dependencies, custom map coordinate inference, or protected-action workarounds.
- Do not change other tracking types or silently modify unrelated UI settings.
- Prefer readable PascalCase function names, descriptive camelCase locals and explicit control flow. Summarize non-obvious decisions.
- Keep logic independently testable with mocked WoW globals/APIs. No per-frame polling.
- Record API evidence and source URLs. Do not copy other addons' code.

## Git workflow
- Bootstrap the first development baseline on main; thereafter use small reviewable feature branches and focused commits. Do not merge or publish releases without owner authorization.
- Run automated fixtures, record results and distinguish local mocks from live tests.
- Update PRODUCTIONPLAN.md with real status, blockers and next action.
- End work with changes, test results, limitations and the next step.

# CLAUDE.md — AutoDecipher

WoW addon for the Forever client (Interface 16001, retail 12.x engine): right-click an undeciphered scroll in the bags to cast Comprehend Scroll on it. Entry point for Claude Code agents; deeper reference in [`.claude-docs/`](.claude-docs/index.md).

## Documentation index
- [.claude-docs/index.md](.claude-docs/index.md) — routing table; start here when unsure
- [.claude-docs/gotchas.md](.claude-docs/gotchas.md) — non-obvious footguns (read before touching hooks, the overlay button or tooltips)
- [.claude-docs/architecture.md](.claude-docs/architecture.md) — files, how a click becomes a cast, scroll detection

## Commands
- No build step and no Lua compiler on the dev machine: changes are tested in game (`/reload`), the user reports screenshots and Lua errors.
- The addon has no slash commands and no saved variables. The spell is the constant `SPELL_ID` (1296017) in `AutoDecipher.lua`.
- UI source of the Forever client (branch `forever`): `E:\git\lua\wow-ui-source`. Check an API there before using it.
- Reference addons in `..\`: `TerrainWorldMap` (layout of docs and locales), `TooltipIcon` (tooltips, secret values).

## Boundaries
### MUST
- Verify a frame before calling `HookScript` / `SetScript` on it: it must be a bag slot button you resolved yourself (see gotchas).
- Pass item data through `issecretvalue` before using it.
- Keep code comments short and factual.
- Put new user-visible strings (`AD_*`) in all six `Locale/` files.
### MUST NOT
- Never call `Click()`, `CastSpellByName`, `UseContainerItem` or any protected function from addon code: the cast only works when the real mouse click lands on the secure overlay button.
- Never hook a mouse script (`OnEnter`, `OnLeave`, `OnMouseDown`, ...) on `UIParent`, `WorldFrame` or a frame you do not own without checking it: it enables mouse on that frame.
- Never register the slash command `/mt` (Blizzard's main tank command); use unique names.
- Never say a change works in game: it can't be run here. Say it is untested.

## Workflow
- Not a git repository. Only toc: `AutoDecipher.toc`; logic in `AutoDecipher.lua`; strings in `Locale/`; user changelog in `Docs/ChangeLog.txt`.
- Edit Lua via the Edit / Write tools. A `sed` replacement containing `\L` or `\A` in a path (`Locale\Locales.xml`) turned into case conversion and broke the toc once.

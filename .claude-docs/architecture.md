# Architecture

## Files
- `AutoDecipher.lua` — everything: the secure overlay button, scroll detection, the item tooltip post-call. No slash commands.
- `Locale/` — globals `AD_*`; enUS unconditional, the others wrapped in `if GetLocale() == ...`; loaded through `Locale/Locales.xml` before the Lua file. The "Use:" prefix of the tooltip line is the game's `ITEM_SPELL_TRIGGER_ONUSE`.
- `Docs/ChangeLog.txt` — user-visible changelog. `README.md` / `CURSEFORGE.md` — user-facing.
- No saved variables: the spell is the constant `SPELL_ID` (1296017, Comprehend Scroll), set once as the `spell` attribute of the overlay.

## How a click becomes a cast
1. `TooltipDataProcessor.AddTooltipPostCall(Item, ...)` runs for every item tooltip. It adds the "Use: Decipher the scroll" line for undeciphered scrolls (any tooltip) and, for `GameTooltip` only, shows or hides the overlay.
2. `ShowOverlay(owner, itemID)`: the tooltip owner must be a real bag slot button (`GetBagSlot`) whose slot holds that item (`C_Container.GetContainerItemID`). Only then the button gets `HookButton` (hides the overlay on `OnLeave` / `OnHide`) and the overlay is anchored over it.
3. The overlay is a `SecureActionButtonTemplate` button: `type=spell`, `spell=SPELL_ID`, `target-bag`, `target-slot`. The secure code casts the spell and then targets the slot itself (`OnActionButtonClick` in `SecureTemplates.lua`).
4. The overlay takes only `RightButtonUp`. `SetPassThroughButtons("LeftButton")` and `SetMouseMotionEnabled(false)` + `SetPropagateMouseMotion(true)` leave the left click (pick up, drag, link) and the hover (tooltip, `OnLeave`) to the bag button under it.
5. `PostClick` of the overlay calls `SpellStopTargeting()` when the cast left the game in targeting mode.
6. The overlay is not shown or hidden in combat (protected frame): the handlers return early under `InCombatLockdown()`. Effect (reported in game): an overlay already over a scroll when combat starts keeps working; a scroll hovered later in combat gets none.

## Player checks
`CanDecipher()` runs first in the tooltip post-call: `UnitClassBase("player") == "MAGE"` and `C_SpellBook.IsSpellKnown(SPELL_ID)`. Otherwise the post-call returns before adding the tooltip line or touching the overlay.

## Item windows
`IsItemWindowOpen()` (`C_PlayerInteractionManager.IsInteractingWithNpcOfType` for trade, bank (`Banker`, `CharacterBanker`, `AccountBanker`), guild bank, mail, merchant, auction house) is checked in the post-call before `ShowOverlay`: while one of these windows is open the overlay is hidden, so the normal right-click (move the item into the window) works. The tooltip line stays.

## Scroll detection
`IsUndecipheredScroll(itemID)`: `GetItemInfoInstant` class `Consumable` (0), subclass `Scroll` (4), and `C_Item.GetItemSpell(itemID)` is nil. Checked in game: Scroll of Intellect (4419) has a use spell → not matched; the mage scroll (213547) has none → matched. Buff scrolls keep working with a normal right-click.

## Bag button resolution (`GetBagSlot`)
Bagnon's item button has `GetBag()`; Blizzard's has `GetBagID()`; fallback is the parent's ID. Slot is `button:GetID()`. `UIParent`, `WorldFrame` and non-`Button` owners are rejected.

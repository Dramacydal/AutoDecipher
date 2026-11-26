# Gotchas

## Casting and taint
- `CastSpellByName` and the other spell/item functions are protected: addon code gets "AddOn tried to call the protected function 'CastSpellByName()'".
- Calling `secureButton:Click()` from addon code (for example from a `HookScript("PostClick")` on a bag button) does **not** work around it: the whole call chain is tainted, so the secure handler casts under taint and the game blocks it. This was the first version of the addon and it failed in game.
- What works: a `SecureActionButtonTemplate` button that the **real mouse click** lands on. The addon puts such a button over the hovered scroll (the overlay).
- The overlay's attributes (`spell`, `target-bag`, `target-slot`) and its show/hide can only be changed out of combat. Every handler that touches the overlay returns under `InCombatLockdown()`.
- `type=spell` with `target-bag` / `target-slot` replaces the macro `/cast X` + `/use bag slot`: after the cast, `SecureTemplates.lua` calls `UseContainerItem(bag, slot)` itself when `SpellCanTargetItem()`. A spell ID in `spell` works too (language independent).
- `useOnKeyDown` is set to `false` on the overlay and clicks to `RightButtonUp`: the action runs on release.

## Mouse stuck on UIParent
- Symptom (seen in game): after hovering an item link in the chat, the tooltip does not show and the camera, nameplates and every click on the world stop working; action buttons still work; `/reload` fixes it.
- Cause: the tooltip of a chat link is owned by `UIParent`. The addon hooked `OnLeave` / `OnHide` of **every** tooltip owner, and `HookScript` on a mouse script enables mouse on that frame. `UIParent` then swallowed all clicks.
- Diagnosis that found it: `/run for _,f in ipairs(GetMouseFoci()) do print(f:GetName() or tostring(f), f:GetObjectType(), f:IsShown()) end` over the open world prints `WorldFrame` normally and `UIParent` when stuck. A logger that polled `UIParent:IsMouseEnabled()` showed the flags turning true with no `EnableMouse` call in between (the implicit enabling).
- Rule: hook only after the owner is verified as a bag slot button (`GetBagSlot` + `GetContainerItemID == itemID`), never `UIParent`, `WorldFrame` or an unknown frame.
- ForeverFishing documents the same effect in `CameraAssist.lua`: configure mouse flags **after** the mouse scripts of a frame ("they can implicitly enable mouse motion"). The overlay sets `SetMouseMotionEnabled(false)`, `SetPropagateMouseMotion(true)` and `SetPassThroughButtons("LeftButton")` after its scripts for that reason.

## Overlay behaviour
- The overlay must not take mouse motion: with motion enabled it would own the hover, the bag button would get `OnLeave`, the tooltip would vanish and the overlay would hide itself. Checked in game with the default bags and with Bagnon; other bag addons are untested.
- The overlay is anchored over the hover target only; it does not stay on screen after `OnLeave` / `OnHide`. In combat it can stay where it was until combat ends.
- A cast that cannot target the scroll leaves the game in spell-targeting mode: `PostClick` calls `SpellStopTargeting()`.

## Item windows
- With a trade, bank, guild bank, mail, merchant or auction house window open the overlay must not appear: it would swallow the right-click that moves the item. The check runs on each tooltip rebuild (about every 0.2 s), so an overlay that was already shown is hidden shortly after the window opens.
- The bank window is registered under three types in `BankFrameTemplates.lua`: `Banker`, `CharacterBanker`, `AccountBanker`. Checking only `Banker` did not turn the overlay off at the bank (reported in game; mail worked); the other two are checked as well.
- Reported working in game: trade, bank, guild bank, mail, merchant and auction house.

## Tooltips
- `AddTooltipPostCall` callbacks run for every tooltip, including forbidden ones: check `tooltip:IsForbidden()` first.
- Item data can be secret (`C_Item.GetItemSpell` has `SecretArguments`): check `issecretvalue(data.id)` before using the ID. TooltipIcon (same client) documents that tooltip text, widths and colors are secret in combat; the addon reads only `data.id`.
- A tooltip is rebuilt about every 0.2 s (`ClearLines` + `ProcessInfo`), so the post-call runs again and again: the "Use:" line is added each time from fresh data; `ShowOverlay` must stay idempotent.
- `tooltip:GetOwner()` is any frame (a bag slot, `UIParent`, the chat frame, a loot row): never assume it is a bag button.
- The post-call line can end up before lines other addons add later; TooltipIcon hooks `ProcessInfo` instead to run after all post-calls. Not needed here.

## Scroll detection
- Class `Consumable` / subclass `Scroll` alone also matches buff scrolls (Scroll of Intellect), whose normal right-click must keep working: the missing use spell (`C_Item.GetItemSpell`) is what separates undeciphered scrolls. Verified in game on items 4419 and 213547; other scrolls are untested.
- The spell is the constant ID 1296017 (language independent, no setting). Whether `IsSpellKnown` is true for this spell in game is untested: a mage who knows the spell must see the "Use: Decipher the scroll" line on the scroll.
- Not a mage or no spell: no tooltip line and no overlay (`CanDecipher`).
- Combat (reported in game): the cast works in combat. Entering combat with the cursor over a scroll keeps the overlay there and the right-click still deciphers it; pointing at a scroll after combat started does nothing (the overlay cannot be re-aimed or shown in combat). Clicks on other things are not affected. Supporting combat for any scroll would need one pre-armed overlay per bag slot, prepared out of combat; not done.

## Naming and tooling
- `/mt` is Blizzard's slash command (main tank: "You are not a party leader"). A debug addon using it never ran; use unique command names.
- Scripts on the overlay itself are fine (the addon owns it), but order matters: set the mouse flags after the scripts.
- Temporary diagnostics (chat logging, a mouse-state logger addon) must be removed once the bug is found: the debug logging left on in the saved variables spammed the chat on every hover.
- A `sed` replacement with `\L` / `\A` in `Locale\Locales.xml` was read as case conversion and corrupted the toc. Use the Write / Edit tools for files with Windows paths.

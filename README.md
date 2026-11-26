# AutoDecipher

Right-click an undeciphered scroll in your bags and the addon casts **Comprehend Scroll** on it. No more
casting the spell, clicking the scroll and picking the item by hand.

Made for **WoW: Forever**.

## How it works

- Hover a scroll that has to be deciphered: its tooltip gets a green line **Use: Decipher the scroll**.
- Right-click it: Comprehend Scroll is cast and aimed at exactly that scroll.
- Left click, drag, shift-click and the tooltip work as usual.
- Works with the default bags and with Bagnon.

A scroll counts as undeciphered when it is a **Consumable → Scroll** item without a use spell of its own.
Scrolls that do something themselves (Scroll of Intellect, for example) are not touched: right-clicking
them works as before.

## Limits

- In combat the button cannot be moved: it keeps working on the scroll that was under the cursor when the
  combat started. A scroll you point at during combat is not deciphered by right-click.
- With a trade, bank, guild bank, mail, merchant or auction house window open the button is off, so the normal right-click moves
  the scroll into the window.
- The right-click is meant for your bags. In the bank, in the chat and in other windows the scroll only gets
  the tooltip line.
- Mages only, and only while Comprehend Scroll (spell 1296017) is in your spellbook: for other classes, or
  without the spell, the addon adds no tooltip line and no button.

## Installation

Copy the `AutoDecipher` folder to `Interface/AddOns`. The addon loads on WoW: Forever (Interface 16001).
The tooltip line is localized (enUS, ruRU, deDE, frFR, esES, zhCN).

## License

MIT, see `LICENSE`.

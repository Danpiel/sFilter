# sFilter changelog

## 10.6.2

- **Names in Russian on an English client.** A group or icon named in Russian came out as empty boxes: the game's
  western font file has no Cyrillic. Every text now has the letters of every alphabet.

Only existing files changed: `/reload` after updating is enough.

## 10.6.1

- **No more empty boxes in the settings.** The lists of icons and groups divided their parts with a dot the game's
  Russian font does not have, and showed an empty box for it. A slash stands there now.

Only existing files changed: `/reload` after updating is enough.

## 10.6.0

- **German and French.** The addon speaks both, besides English and Russian.
- **The settings window remembers its place.** `/daddons` opens where you left it, after `/reload` and on
  your other characters too, and has one size on every page.

The `.toc` changed: restart the game after updating, `/reload` is not enough.

## 10.5.2

- **Only your own damage over time.** Spells set to "Mine" (every DoT, curse, sting and judgement of the presets) showed the same spell cast by another player too: another warlock's Corruption or another priest's Shadow Word: Pain lit up your icon, in and out of combat. The game's "cast by a player" flag counts every player, not just you; sFilter now goes by the caster (you, your pet or your vehicle), and in combat Blizzard's aura container checks that itself. Spells set to "Anyone" are unchanged.

Only existing files changed: `/reload` after updating is enough.

## 10.5.1

- The shared settings window's library is now called LibDanpielUI (it was LibForeverUI). Nothing else
  changes; an addon still carrying the old copy shares the same window.

The `.toc` lists a new file, `LibDanpielUI.lua`: restart the game after updating, `/reload` is not enough.

## 10.5.0

- **Totem timers.** An icon can track totems: it shows while one of its totems stands, and its timer is the totem's remaining life, with the usual fade and expiry flash. Tick "Show while the totem stands (totem timer)" in the icon editor; a totem spell added to the icon list gets it by itself. Ranks are recognised by spell ID and by name.
- **Totems group for Forever shamans.** A "Totems" row above the defensives with one icon per element (fire, earth, water, air), each covering every totem of that element in all ranks, Decoy Totem included. Saved Forever shaman profiles get the group once, if there is room for another group.
- Where the game hides totem details (as it does for auras in combat), a totem seen before stays shown with its timer, and a totem placed meanwhile is recognised by your own cast. Totems already out at a `/reload` in that state show again once placed anew.
- **Settings in the shared settings window.** `/sf` and the addon compartment open sFilter's page in the settings window Danpiel's addons share (`/daddons`): Icons, Groups, Export / Import and Cooldown Manager as tabs, with the style menu and the unlock button under them. If you picked the EllesmereUI style, `/sf` still opens EllesmereUI's panel; in combat, where neither opens, sFilter's own window does. sFilter no longer adds an entry to the game's AddOns settings.

The `.toc` gained a file: restart the game after updating, `/reload` is not enough.

## 10.4.0

- **Lightning Shield for shamans.** The shaman buff group has a Lightning Shield icon. On Forever it covers every rank and the free shield from the Ten Storms set bonus; on retail, Lightning Shield. Saved shaman profiles get it once, in the first free buff slot. Only your own shield counts.

Only existing files changed: `/reload` after updating is enough.

## 10.3.0

- **Settings style switch.** A "Style:" menu next to the unlock button, in sFilter's window and on every sFilter tab in EllesmereUI, picks how the settings look:
  - **EllesmereUI**: sFilter's section inside EllesmereUI's settings panel, as before. The default when EllesmereUI is installed; greyed out without it.
  - **Flat UI**: sFilter's own window in EllesmereUI's flat look: dark flat panels, thin borders, a sidebar of pages. The default without EllesmereUI and ElvUI.
  - **Blizzard**: the game's stock buttons, fields and menus in a window with the classic dialog border, gold headers and the game font.
  - **ElvUI**: ElvUI's skins. Listed only while ElvUI is loaded; the default when ElvUI is loaded without EllesmereUI.
- The defaults keep the look you had before. The choice is saved for the whole account; a new style takes effect after a UI reload, which sFilter offers right away. If the addon behind a saved style is gone, the default is used.
- Aura icons keep ElvUI's look whenever ElvUI is loaded, whatever the settings style.

Only existing files changed: `/reload` after updating is enough.

## 10.2.0

- **Target debuffs: only yours.** The default target debuffs now show only your and your pet's auras for everything your rotation keeps up: damage over time, curses, stings, Hunter's Mark, judgements, Mortal Strike, Thunder Clap, Demoralizing Shout and Roar, Fire Vulnerability, Stormstrike (on retail also Winter's Chill). Other players' auras still show for armor debuffs (Sunder Armor, Expose Armor, Sebacious Poison, Faerie Fire) and for optional ones: stuns and other crowd control, slows, utility poisons.
- Saved profiles take the new defaults once; spells you added yourself keep their setting. Any spell can still be switched with the Mine / Anyone button in the icon editor.

Only existing files changed: `/reload` after updating is enough.

## 10.1.0

- **Whose auras count, per spell.** Every tracked spell has a Mine / Anyone switch in the icon editor. Defaults: damage over time and debuffs that only help you count only when they are yours; other target debuffs (armor, curses, marks, judgements, slows, stuns and other crowd control) count from anyone. Saved profiles take the new defaults once; spells you added yourself keep their setting.
- **EllesmereUI look.** Without ElvUI the settings window is drawn in EllesmereUI's style: flat dark panels, thin borders, a sidebar of pages and one accent color (bronze on Forever, teal on retail).
- **Settings inside EllesmereUI.** With EllesmereUI installed, sFilter gets its own "sFilter" section in the EllesmereUI settings panel (Icons, Groups, Export / Import, Cooldown Manager) and uses EllesmereUI's accent color and font. `/sf` opens it there; in combat, where EllesmereUI's panel does not open, sFilter's own window opens instead.

The `.toc` gained a file: restart the game after updating, `/reload` is not enough.

## 10.0.0

Full rewrite for **WoW: Forever** (Interface 16001) and retail **Midnight** (12.1).

- In-game options (`/sf`): icon groups, icon editor, move and lock, snap grid.
- Works in combat, boss fights, M+ and PvP through Blizzard's aura container (`CustomAuraContainer`) and the Cooldown Manager.
- Profile export/import (`!SF1!` strings).
- Forever spell presets for all classes with every rank and Season of Discovery runes.
- Timer, smooth fade before expiry, optional expiry flash.
- ElvUI skin, English and Russian locales.
- `settings.lua` is gone: old manual edits are not carried over.

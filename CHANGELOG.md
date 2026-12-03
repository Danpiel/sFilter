# sFilter changelog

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

# Gearhawk

## v0.12.20

- Changed: gear you could buy now takes its prices from the shared price scan through its price source, the same numbers every window uses, and shows them as "last scan" with how many were listed and how long ago it was scanned. Without a price scan, Gearhawk works as before.
- New: a health check, "price source answers".

## v0.12.19

- Fixed: the minimap button needed two clicks to open the window the first time. The first click built the window and then closed it again; now it opens straight away.

## v0.12.18

- New: the Enhancements tab now starts from a curated best-in-slot list for your class and spec (a leveling list below level 60, a raid list at 60): the best enchant, armor kit, shield spike or scope for each slot, in order. The first of each kind is "Best for your spec", the others "Next best". If you already wear the top pick, the slot says "already best".
- Anything the stat scoring finds that is not on the list still follows as "Also good". Picks that need a profession skill you do not have are shown too, with the skill they need, and their tooltip says they come from the curated list.
- Data: enchant lists from ForeverDB.net (build 71619), bundled as EnhPick.lua.

## v0.12.17

- Fixed: the Enhancements tab was barely advising anything. Most enchants, armor kits and spikes are described as "Stamina +4 and Armor +24", "Healing Spells +24, Damage Spells +8", "Weapon Damage +3" and the like, and that wording was not read, so they were scored as nothing and hidden. All of those forms are now read and scored for your class and spec.
- New: the top pick of each kind on every item is marked "Best for your spec", the rest "Also good".

## v0.12.16

- Changed: the Extras tab is now called Enhancements.
- New: hover any enchant, armor kit, shield spike, stone or oil in the Enhancements list to see the game's own tooltip for it, then its reagents (what you have of each, in green or red), what skill it needs and what it is worth for your spec.
- New: each item now shows its best pick for every kind: the best enchant, the best armor kit and the best shield spike, each scored for your class and spec against what is on the item now.
- Fixed: armor kits and shield spikes were often left out because their armor and damage text was not read. Both are now scored.

## v0.12.15

- New: items are now scored for Expertise, Haste, Dodge Rating and Parry Rating (and Hit and Critical Strike given as ratings). Before, those stat lines counted as zero, so a melee upgrade with Expertise could rank too low. Warriors, rogues, paladins, hunters, shamans, druids and tanks get Expertise; every spec gets Haste. The rating-to-percent numbers are level 60 estimates.
- Fixed: characters with two-part names (like Dr Flamel) are now handled in the update check, so you are never mistaken for someone else, and the issue report's Discord text shows your whole name.
- Fixed: your own character is no longer counted as another character's gear source when your name has two parts.

## v0.12.14

- Updated: best-in-slot lists, gear sources and enchant data refreshed from the latest ForeverDB data (build 71542, December 19).

## v0.12.13

- Fixed: the Gearhawk window no longer grows taller than the screen. When a list is long (Extras enchants, Upgrades), the window stops at about 85% of the screen height and the list scrolls with the mouse wheel or the scroll bar.

## v0.12.12

- Fixed: the built-in quest reward list no longer suggests quests that don't exist in WoW Forever (about 190 were removed), and quest minimum levels now match the game's.

## v0.12.11

- Updated: the Best in slot item lists and where each item comes from were refreshed from the latest ForeverDB data (December 17).

## v0.12.10

- New: Update check: each addon now tells you in chat, once, when a newer version is out. Players running it share their version with guildmates and group members, and anyone with an older copy is told. Nothing is sent to any website.

## v0.12.9

- Fixed: a long Gearhawk line made the item tooltip very wide. The line now wraps to the width of the rest of the tooltip.

## v0.12.8

- Fixed: the tooltip said "you can't use this" on a two-hander for a tank spec even though you can wield it. It now says you can wield it but your spec (a one-hander and a shield) would not use it, and to change the spec in Gearhawk to compare. Other "can't use" lines now give the reason.

## v0.12.7

- Updated data from ForeverDB (build 71346): quest, zone and gear lists refreshed.

## v0.12.6

- New: one welcome window and one What's new window for all of the add-ons (type /myaddons or /whatsnew to open them again), and a one-window health overview in the issue log
- New: every window now wears your faction's look out of the box (red for Horde, blue for Alliance, with the faction crest) with the plain X close button, and window looks are synced between windows by default
- New: much more artwork to pick from under Options and looks > Artwork: crests, dividers, banners and edge borders in fret, cloud, Celtic, scroll, flourish, geometric and circuit-board styles
- New: Options and looks sliders for extra window width and height (windows are a little roomier by default), and for how far the edge ornaments stop short of the corner pieces; they fade out toward their ends
- Fixed: windows no longer show through each other, the divider under the title no longer cuts through the controls below it, long option labels no longer run into the next row, and the docked Options and Look tabs no longer sit on the title banner

## v0.12.5

- Fixed: typing a color code in the color picker's box and pressing Apply gave an error on this client; it now sets the color
- New: 24 more corner pieces to choose from under Options and looks > Artwork > Corner pieces: Chinese fret, cloud and wave, Celtic knots, scrollwork, flourishes and geometric styles

## v0.12.4

- Fixed: a weapon your class picks up later (or trains at a different level) is now counted as usable once you have learned it, even if the class does not start with it. The tooltip says which weapon skill you still need to train (for example Two-Handed Axes), polearms show as learned at level 20, and the list updates as soon as you learn a skill

## v0.12.3

- Fixed: below level 40, Stamina and Armor now count for more (up to 1.6 times at level 1), so a point of Agility no longer outweighs a couple of Stamina and a few Armor by so much on low-level gear

- Simpler window: three tabs instead of seven. Upgrades lists what in your bags beats what you wear, where to get more, and what the auction house has, in one list with a heading for each. Extras holds Enchants and Professions. Best in slot is unchanged. A new Equipped box along the bottom adds what you are wearing, with a score for each slot

## v0.12.2

- New: Enchants tab. For each worn piece it lists the enchants, armor kits, shield spikes, weapon chains, scopes, stones and oils that would help your class and spec, with the profession and skill needed and the reagents. Effects are read from the game and scored with your spec's weights
- Faster: less work in the background and when the window opens. Source lists only look at items within 5 levels of yours and are grouped by level, the finished Enchants list is kept until your gear changes, gear from your other characters is listed once every two minutes, and bag arrows and upgrade alerts wait for bursts of bag and item data to finish

## v0.12.1

- New: the issue window (/issues) has a "Copy for Discord" button: it puts the issues in a message ready to paste into a Discord DM (add-ons cannot reach Discord themselves). Routine records such as a throttled auction house or a sound that played are filed under Notes, not counted as issues

## v0.12.0

- New: Best in slot tab (also `/hawk bis`). Pick any class, spec and level from 10 to 60 (or "My character") and see the best item for every slot: head to trinkets, both rings and trinkets, and the weapon sets (two-handed, main hand plus off hand, ranged: bows, guns, crossbows, thrown, wands). Every item the class can use at that level is ranked with the same spec weights and real tooltips as the rest of Gearhawk, with where it comes from (drop, vendor, quest, crafted). Faction aware: Horde never sees Alliance-only gear and the reverse. Rows are marked when you already wear or carry the item
- Data: item lists come from ForeverDB.net (https://foreverdb.net), see NOTICE.txt

## v0.11.18

- Fixed: rogues can use one-handed axes, so Gearhawk no longer marks them unusable or leaves them out of rogue builds. Two-handed axes still count as unusable for rogues, and anything the game itself shows in red is still flagged
- Fixed: dodge, parry, block, hit and crit lines worded "Increases your chance to..." (instead of "Improves") are now counted, so tanks and melee no longer lose those stats on gear that words them that way

## v0.11.17

- New: crests for the window watermark. Pick one from the watermark/emblem list in the Look options: the Horde and Alliance crests, the Alliance lion, Kirin Tor, a Horde symbol, and a crest for every race (Human, Dwarf, Night Elf, Gnome, Draenei, Worgen, Orc, Troll, Tauren, Forsaken, Blood Elf, Goblin, Pandaren). The race and faction crests always show in their own colors

## v0.11.16

- Fixed: items with 1,000 or more armor (like Aegis of the Scarlet Commander, 1,548 Armor) were scored as having no armor, so they were wrongly called worse than lower-armor gear. Numbers written with a thousands comma are now read correctly

## v0.11.15

- Fixed: the Professions tab listed every Bronze Bar (and other crafting materials) as gear giving +65 Mining, because a tooltip line from another add-on ("Mining: learned at skill 65") looked like a skill bonus. Lines saying "learned at skill" are now ignored, and crafting materials, reagents, recipes and gems are never listed as profession gear

## v0.11.14

- Fixed: the Auction tab showed the raw item string (item:11983:::::...) instead of a name for items the game had not loaded yet. It now asks the game for them, shows "Item 11983 (loading...)" and fills in the name as soon as it arrives

## v0.11.13

- Set bonuses now count both ways: a piece that completes a set tier gets credit for the bonus it unlocks, and swapping out a piece loses the bonus it was giving you. What was read about items is refreshed when you change your gear, because set counts change with it
- Fixed: swapping out a piece of a set you have bonuses from now counts the bonus you would lose. Bonuses you already have show in the game as plain "Set: ..." lines, which were being skipped, so an item could be called a big upgrade while it cost you a set bonus (for example +10 Intellect)

## v0.11.12

- The loot roll advice panel now only appears for gear. Gems, trade goods, potions, bags and other non-gear items are left alone

## v0.11.11

- The loot roll advice panel is easier to read: bigger item icons, the item name on one line and the advice on the next, a colored bar at the side that matches the advice, and more room around everything

## v0.11.10

- Weapons are now judged as whole loadouts instead of one weapon against one slot: one-hander and shield, two daggers, a staff on its own, a one-hander with a held off-hand, or a two-hander, whichever pair is best for you
- Class, spec and level decide what is allowed: dual wield only for specs that have learned it, no two-handers for shield roles (Protection warrior and paladin, shield healers), no held off-hands for tanks, and nothing you cannot wield
- What to get / bags: if two weapons are only an upgrade together (a sword and a shield that beat your two-hander), both are listed with "as a pair with ..." and the combined gain
- Weapons you could already wield from your bags count as yours when judging items you do not own yet, so the list does not suggest a weapon your bags already beat

## v0.11.9

- Windows can be closed in combat


## v0.11.8

- New Professions tab: lists everything you wear or carry that raises a profession skill or speeds it up (fishing hats and poles, mining, herbalism and skinning gear, and reusable items). Everyday consumables such as lures are left out unless they are rare or better. For gear in your bags it shows which slot it would take, what it replaces and the overall change to your stats, and clicking it wears it (out of combat)
- The window is a little wider to fit the fifth tab
- New loot roll helper: when a group loot roll opens, a small panel says whether the item is an upgrade for your spec and which button to press (Need for upgrades and empty slots, greed for the rest). It only advises and never rolls for you. Turn it off, or have it also say it in chat, in the settings (Alt-click the minimap button); its window look can be changed there too

## v0.11.7

- What to get: items with the same upgrade percentage (like several at +100%) now stay in one fixed order instead of swapping places each time the list refreshes

## v0.11.6

- Redrawn anarchy symbol with a hand-brushed, worn look
- What to get: the list no longer flickers or jumps in size while item data is still loading; rows are only added, never dropped and re-added
- Smoother, cleaner drawings of several background symbols, plus a calligraphic version of every symbol
- Saved data is found again when the game reports an empty realm name

## v0.11.5

- New background symbols: sword, crossed swords, shield, sun and paw print
- The background symbol can now be rotated and mirrored

## v0.11.4

- New background symbols: Celtic cross, anarchy, peace sign, skull and crossbones, radiation, atom, infinity, lightning bolt, anchor, Helm of Awe, valknut, Eye of Providence, triskele and fleur-de-lis
- The background symbol can now be moved left, right, up and down, and resized
- Picking a color for a piece of artwork now turns its own-color option on, so the color changes at once

## v0.11.3
- Every piece of artwork (corners, crest, edge pattern, title banner, divider, middle emblem) can now have its own color. New "Your file" emblem slots show your own faction, race and city images from the Media folder.

## v0.11.2
- More emblems: religious, Wiccan, Pagan, Druid, Satanic and occult symbols from many faiths, and the names are tidied.
- The artwork can have a color of its own (Artwork section): corners, crest, edges, banner, divider and the middle emblem.
- The close button in the top right can be restyled (the game's X, boxed, plain, red, filled or hidden) with its own size and color.
- The game-icon emblems (faction crests, race and city icons) are removed; looks that used them show your class emblem.
- Fixed the list preview staying open after a pick; the divider under the title no longer runs through the search row.

## v0.11.1
- Emblem list: Pinnacle star, Sunburst, Crown, Crossed swords, Flame and Compass rose; the game's own race sigils and city banners (Stormwind, Orgrimmar and the rest); religious symbols (cross, Celtic cross, Star of David, crescent and star, Wheel of Dharma, yin and yang, ankh, lotus, hamsa, triquetra, torii gate).
- Pointing at an entry in the emblem, corner, crest, edge, banner and divider lists shows a small preview of it.
- The Horde and Alliance crests use the game's round PvP emblem; the title banner is centered with the title.

## v0.11.0
- What to get: fixed the list flickering and the window jumping. Items the game never sends data for are now skipped after a few tries instead of re-checking forever.
- Gradients: pick both colors, each end's opacity, vertical, horizontal, diagonal, middle-out or center-to-borders, over or instead of the background texture; plus a theme with its own emblem, corners, crest and edge for every talent spec, and a "My spec" automatic theme.
- Look profiles: save your look under a name and switch between saved looks at any time; every character remembers which profile it wears (Look panel, top).
- World of Warcraft flavored art, all optional: nine class themes (Warrior to Druid) with an original emblem, corner pieces, crest and colors for each class, plus a "My class (automatic art)" theme that picks yours; Blue and gold kingdom, Red and iron war camp, Moonlit grove and Plaguelands themes; new spiked corners, horn, crescent and skull crests, and an iron spike edge. The emblem in the middle of the window can also show your class or your talent tree using the game's own icons. Find them in the window options under Colors > Theme and Artwork.
- More optional artwork for the window box: ornament strips along the edges (rope, chain, pearls, runes, vine), a banner behind the title (ribbon, riveted plaque, scroll, jeweled plate), a divider with an ornament under the title, and a faint emblem in the middle of the window (compass rose, shield, laurel wreath, star, runic rings). All in the new Artwork section of the window options; the eight art themes now use them, and the crest sits above the top edge.
- New optional artwork in the window look: seven textured backgrounds (wood planks, aged paper, arcane starfield, runed slate, riveted iron, damask tapestry, dragon scales), five carved corner pieces (filigree, vines, runes, iron plates, arcane sigil), four crests for the top edge (winged, jeweled, scrollwork, crown), and eight ready-made art themes (Arcane library, Dwarven forge, Elven glade, Old tome, Runestone, Royal court, Dragonscale, Oak lodge). Pick them in the window options (Colors > Theme, Background, Border > Corner artwork and Crest). Everything is off until you choose it and syncs between your add-ons like the rest of the look.
- Shares one Auction House scan with Profiteer when both are installed: Gearhawk never asks the game for a scan itself, skips reading the list when Profiteer already saved it, and uses Profiteer's prices when they are newer than its own.
- Works completely on its own. Extras that use another installed add-on's saved data (auction prices, gear your other characters carry or can craft) are used only when that add-on is loaded, and the Auction tab reads Gearhawk's own scan first. The wording no longer names other add-ons.
- Removed the add-on-to-add-on theming hooks and cross-add-on names from the window look code; the shared look sync between your add-ons works the same.
- The "Pulse the flair" option now also pulses the edge finish (soft, bevel, double line and glow), not just the corner studs.

## v0.10.6
- Look sync: the first time your add-ons meet, they now all take on the same look right away instead of waiting for you to change something.

## v0.10.5
- Your custom look is now shared with your other add-ons: change colors, background, border or opacity in one and the rest follow (the newest change wins). It is on by default; untick "Sync my look with my other add-ons" in the Look window to turn it off.

## v0.10.4
- Fixed "script ran too long" errors that could happen in combat. The "What to get" search now works in short slices, waits until combat ends, and the bag arrows and alerts are held until the fight is over.

## v0.10.3
- "What to get" no longer lists dungeons your faction can't get into: Hall of Thanes and the Stockade are hidden for Horde characters, and Ragefire Chasm and Ruins of Lordaeron are hidden for Alliance characters.

## v0.10.2
- Stat weights revisited for every class and spec: Warlocks now value Stamina and Spirit properly (Affliction and Demonology especially), and Intellect is no longer over-weighted for casters, healers and Balance druids. Feral cat druids value Strength above Agility, and Retribution paladins value a little more Intellect.

## v0.10.1
- Upgrade percentages are measured against a typical item you wear, so a trivial difference such as 3 armor against 7 armor on a cloak no longer shows as +133%.

## v0.10.0
- Renamed from Outfitter to Gearhawk, because another add-on already uses the name Outfitter and the two would clash. Commands are now `/hawk` and `/gearhawk`. Settings start fresh under the new name.

## v0.9.0
- Bags: the green upgrade arrow now shows in third-party bag windows, and upgrades also get a green frame and a faint green wash over the icon, so they stand out without hovering.
- Fonts: the font pack now ships inside this add-on (Fonts folder), so the separate Look Fonts add-on is no longer needed, and there are about 60 more fonts to pick from under Look > Font.

## v0.8.9
- What to get: the Quest, Dungeon, Battleground and Vendor boxes no longer cover the last item; the window is taller to make room for them.

## v0.8.8
- Quest rewards: cleaner marks. The best upgrade gets a green outline around its icon, and every real upgrade gets a small strip along the bottom of its icon with the percentage (or "new" for an empty slot). Nothing floats over the text above the buttons any more.

## v0.8.7
- New: green arrow on the best upgrades in your bags (Look settings); two-part character name fix; /issues log.

## v0.8.6
- What to get: tick boxes along the bottom (Quest, Dungeon, Battleground, Vendor) choose which kinds of gear each character sees. Saved per character; everything is on until you turn it off. Honor and mark vendors and the battleground bosses count as Battleground; crafted gear is always shown.
- What to get: Outfitter now remembers what each vendor really has for sale when you open their window. If you have visited every vendor listed for an item and none of them sells it (like Kelm Hargunth's empty window in The Barrens), the item drops to the bottom of the list with a red "You checked <vendor>: not for sale right now" line instead of a cost.

## v0.8.5
- Tooltip: a huge upgrade percentage (over 300%, like +1300% on a low-level cloak) now reads "big upgrade", the same as the window does.
- Checked every class and spec against every armor type, shield, weapon type, two-hander and relic: Libram, Idol and Totem now only count for Paladins, Druids and Shamans, and two-handed swords, axes and maces are flagged for the classes that can't use them (Rogues, Mages, Warlocks, Priests and so on).
- The upgrade alert for another character also says "a big upgrade" instead of a huge percentage.
- "Allows X% of your Mana regeneration to continue while casting" is now counted (healers value it most), along with "Increases your spell damage by up to N" wording.

## v0.8.4
- Healers on shield classes use a one-hander and shield; tanks are never offered a two-hander; gold trim window flair; alert for upgrades held by other characters; tooltip no longer guesses on grouped random-suffix auction entries.
- Warriors: a bow, gun or thrown weapon no longer scores like a main hand weapon (it is only for pulling), which was making ranged weapons look like huge upgrades. Protection weights rebalanced so armor, dodge, parry and block are worth what they are next to stamina.
- Characters window (shift-click the minimap button): delete a character's saved spec, and deleted characters are spotted and removed automatically.

## v0.8.3
- Tooltips now also show in Dialogue UI windows.
- Protection Paladin: shields, block and defense weigh properly, and the spec is detected by talent tree name, so Hammer vs Talonstrike style comparisons read right.
- Class audit: Hunters value melee weapons by their stats, and dual-wield classes get off-hand suggestions.
- Auction tab: when nothing shows, it now says why (too high a level, unusable, no better, not gear).

## v0.8.0
- Tabs renamed: Bag upgrades is now Inventory, What I wear is now Equipped, Where to get is now What to get.
- New: window customization. Alt-click the minimap button to restyle each window separately (or all together): background textures, colors with copy/paste, opacity sliders, border styles, fonts, scale and position lock. Over 50 fonts to pick from (install the LookFonts folder for the bundled ones; SharedMedia fonts show up too). Off until you tick "Use a custom look"; unticking restores the original. All of the add-on's options now live in that same window, on an Options tab, and the window itself wears the first window's look.

## v0.7.0
- Tooltips: hovering any item now adds an Outfitter line (green UPGRADE with the % over what you wear, red worse, grey same, or can't use). It uses the current client's tooltip hook, so it now actually appears; `/outfit tip` toggles it.
- Wands now score by their damage per second for casters (before, a wand was valued only for its stats, so wand upgrades never showed up).
- About 750 more boss drops added from AzerothCompendium (v0.7.10) loot tables, covering Forever-added gear in the classic dungeons and bosses that were missing (e.g. Azshir the Sleepless).
- Proofread the source data against AzerothCompendium's loot tables: removed Scourge Invasion event mobs (Balzaphon, Revanchion, Lord Blackwood, Sever, Lady Falther'ess) that were listed as dungeon bosses; fixed Staff of Dominance (Golemagg, Molten Core) and Rod of the Sleepwalker (Twilight Lord Kelris, Blackfathom Deeps); dropped an entry with no known source.
- Removed Scorn's Icy Choker's bogus source (Scorn is a Scourge Invasion event mob, not in Scarlet Monastery).
- Scoring fix: Warlocks were being offered healing gear. Pure healing items (healing power, no spell damage) now get half credit for specs that don't heal, and Warlock weights for Spirit, mana regen and Stamina were lowered (Life Tap makes them worth far less than spell damage).
- Dungeon and raid drops are now accurate: every item lists the actual bosses that drop it and the instance (up to three bosses, bosses only; ordinary monsters only when nothing else drops it). Before, the first monster in the quest database was shown, often a trash mob or the wrong place.
- WoW Forever's own dungeons are covered: The Hall of Thanes, Ruins of Lordaeron, Excavation Site: Wetlands and City of Dalaran, with their bosses and gear. Classic's database did not know these dungeons, so their drops were missing or unplaced.
- Gear that WoW Forever added to the original dungeons (for example new drops in Blackfathom Deeps, Gnomeregan, Maraudon and Dire Maul) is included, and named bosses such as Quartermaster Zigris are now recognised as bosses.
- Sources: the Classic loot database (CMaNGOS) for the original dungeons; WoW Forever loot tables compiled by the community (wowtbc.gg, AzerothCompendium) for the new ones. Loot in the newest Forever dungeons is still being discovered.

## v0.6.3
- Same as v0.6.2 (which was tagged on the wrong commit); first release listed on Wago Addons.

## v0.6.2
- Weapons whose skill you still have to learn from a trainer (for example one-handed swords for a Warlock) are no longer suggested; they show as "train Swords" in /outfit weapons.
- New `/outfit weapons` lists the weapons in your level range with their score against what you hold.
- Where to get rows are roomier so wrapped text and costs no longer crowd the next item.
- Where to get shows every result instead of cutting off with "+N more".
- Long source lines (several vendors, long zone names) now wrap inside the window instead of running off the edge.
- Vendor items show what they cost: gold, honor, arena points or trade items. Prices are remembered once you open that vendor (honor, tokens and reputation-discounted prices); until then it falls back to a bundled list of vendor gold prices (Classic database), and says unknown only if the item isn't on it.

## v0.6.1
- Quest rewards are back for every class: a bundled list of Classic quest rewards (armor and weapons, with each quest's level, race and class limits and zone) is combined with the Questie vendor and dungeon data. Quest rewards show as "Quest: name - zone".
- Items that would give you nothing (fishing hats and buckets, anything with no stats you use) are no longer suggested for empty slots.
- Off-hand pieces are not suggested while you are using a two-handed weapon.
- Where to get shows the real colored item names once the game knows them.

## v0.6.0
- Where to get now works for every class with real quest, vendor and dungeon sources. It reads the quest database that Questie installs (QuestieDB) and lists, for your class, race and level, armor and weapons from quest rewards ("Quest: name - zone"), vendors ("Vendor: name, zone") and dungeon bosses ("Drop: boss, dungeon"), each checked against what you wear. The built-in Mage/Warlock/Priest lists still add their own notes.
- The database is read once per session in small slices a few seconds after login, so there is no hitch; opening Where to get before it finishes shows "Loading..." and fills in by itself.
- Needs Questie (QuestieDB) installed; without it you still get the built-in lists and your other characters' gear and recipes.

## v0.5.7
- Where to get no longer offers gear you cannot actually get: bind-on-pickup crafts only show if your own character has the profession ("Leatherworking - you know the recipe"), and soulbound or bind-on-pickup gear sitting on another character is no longer offered (it cannot be passed on). Bind-on-equip crafts by your other characters still show.
- Auction tab rows now show the real colored item names instead of raw "item:1234:::..." text.
- Weapons your class cannot use at all (a Druid with a sword, a Mage with an axe, and so on) are no longer suggested.

## v0.5.6
- Read the "Increases healing done by up to X and damage done by up to Y for all magical spells and effects" line (it was ignored, so pieces carrying it were undervalued and swaps looked much bigger than they are, e.g. +114% instead of about +21%).
- More stat line forms understood: "+N Spell Damage/Power", "+N Healing Spells", "+N <school> Damage", "+N mana every 5 sec", "+N Attack Power", ranged attack power, and armor with a bonus. Bonuses that only apply "when fighting" something are no longer counted.
- Enchants and gems are not counted twice (the game already puts them in the stat lines).
- Swapping out a piece of an active set now counts the set bonus you would lose.
- New `/outfit unread` lists any stat lines on your worn gear that Outfitter does not understand.

## v0.5.5
- Single-school spell damage ("+10 Frost damage") is now only worth what your spec actually casts from that school: Frost pants are no longer an upgrade for an Affliction Warlock, but are for a Frost Mage. Each spec has its own school weights (Affliction: Shadow, some Fire; Destruction: Fire, some Shadow; and so on).
- "Restores N Mana per 5 sec" is now read (the game capitalizes Mana), so mana regeneration is counted. Before this, a gear piece with MP5 was under-valued and weak swaps looked like upgrades.

## v0.5.4
- Where to get now names the Scarlet Monastery wing (Graveyard, Library, Cathedral) and the Dire Maul wing for the drops that come from there, e.g. "Scarlet Monastery Graveyard - Bloodmage Thalnos".

## v0.5.3
- Gear you cannot use yet no longer gets suggested: level, profession rank ("Requires Blacksmithing (125)"), class ("Classes: ..."), and armor type your class cannot wear yet (plate/mail before level 40, shields for non-shield classes) are now checked from the item text itself, not only from the tooltip's red color. The item's minimum level from the game is used as a backup.

## v0.5.2
- Fixed the actual cause of the Auction tab freezing: the game rejected a level lookup (UnitLevel needs "player"), so no item was ever checked.
- The Auction tab can no longer get stuck on "Checking auction items... 0 of N": every batch is error-protected, a stalled check restarts itself, and new auction data replaces a check that was running on old data.
- `/outfit debug` now prints the auction state (saved listings, progress, errors) so a problem can be reported precisely.

## v0.5.1
- Auction tab no longer sticks at "Checking auction items... 0 of N". It now reads the live Auction House listing itself (every item with its real random suffix, e.g. "of Frozen Wrath"), so stats are scored correctly, and one unreadable item can no longer stop the whole check.
- Shows up to 12 buys instead of 8, and says how many items could not be read.
- Open the Auction House and let the scan finish (Profiteer's scan is picked up automatically), then open the Auction tab.

## v0.5.0
- Where to get now works for every class: it lists gear your other characters hold in their bags or bank ("Alt: in Barry's bags") and gear your characters know how to craft ("Crafted: Blacksmithing - Barry knows the recipe"), each checked against your class, level and what you wear. This reads the data Profiteer saves, so Profiteer must be installed.
- The built-in quest/dungeon/vendor lists are still Mage, Warlock and Priest only.

## v0.4.1
- Where to get now has early-game gear for Mages, Warlocks and Priests: 40 crafted cloth pieces (robes, pants, boots, gloves, belts, cloaks, hoods, shoulders) and two wands, read from the game's own tailoring and enchanting lists, so low-level characters (a level 10 Mage, for one) get suggestions instead of an empty list.
- The empty list now says how many items it checked and points to the Auction tab.

## v0.4.0
- New "Auction" tab, works for every class: reads the prices Profiteer saved from your last Auction House scan, scores every piece of gear in it against what you wear, and shows the best buy per slot with its price (red if you cannot afford it yet).
- Empty slots now rank by how good the item is, not just by price.
- Tabs renamed to fit four: Bag upgrades, What I wear, Where to get, Auction.

## v0.3.0
- Minimap button: left click opens the window, right click opens "Where to get", drag to move. `/outfit minimap` hides or shows it.
- Chat alert when a new upgrade lands in your bags (`/outfit alert` turns it off).
- `/outfit gain N` sets how much better (in %) an item must be to be suggested.

## v0.2.3
- One suggestion per slot: only the best item for each slot is listed (two for rings and trinkets), in both "Upgrades in bags" and "Where to get".

## v0.2.2
- Where to get: an empty slot always gets the best known item you can use, even if it scores low.
- Added necklaces and trinkets (levels 15-60) to the lists.

## v0.2.1
- Where to get only lists items you can use at your current level. Huge percentages show as "big upgrade".

## v0.2.0
- Where to get: lists known gear (quest, dungeon, vendor, crafted) for cloth casters (Mage, Warlock, Priest), levels 10-60, scored in game against what you wear.
- First list is small: only items confirmed on a web page are in it.

## v0.1.1
- Fixed: bags were not read and icons were missing (the game uses different item functions); added /outfit debug.
- Spec button is now a drop-down list of all specs for your class.
- Window height fits the list, so rows no longer spill out of the frame; text columns resized.

## v0.1.0
- First version: class and spec setup (guessed from your talents), item scoring from tooltips, upgrades in your bags, a tooltip line on every item, and a view of what you wear.

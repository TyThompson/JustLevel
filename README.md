# JustLevel

Minimalist WoW Forever leveling addon. QuestieDB supplies the quests. Built-in aims JustLevel's arrow at the next step, or EasyFind / Shortest Path Forever / PathLab / ZugZugGo when you pick those instead. WaypointUI, when loaded, styles the map pin for the active Route.

## Getting started

- Requires **QuestieDB**.
- Optional: **Questie**, **EasyFind**, **EasyFind_GPS** (EasyFind's GPS extension), **Shortest Path Forever**, **PathLab**, **ZugZugGo**, and **WaypointUI**. See `JustLevel.toc`.
- Without Questie, a mob tooltip adds the drop chance to Blizzard's existing quest item line, and an item tooltip lists the mobs that drop that quest item. A known drop chance uses Questie's grey `[N%]`. A loaded Questie keeps its own tooltip lines.
- Pick the route under Options or with `/jl path` (Built-in, EasyFind, Shortest Path Forever, PathLab, or ZugZugGo).
- The pane still lists steps if the one you picked is missing; it just does not draw the route. Built-in keeps JustLevel's arrow on the current step.
- `/jl` shows or hides the pane. `/jl options` opens Options.

## The dynamic path

The leveling pane opens on a **dynamic** path: every quest in your log, ordered by travel time.

- **Distance.** The client map places each pin in world yards, so the route matches the distance on the row. HereBeDragons places a pin the client does not know.
- **Travel.** A known flight, or an EasyFind boat when that addon is loaded, can beat the walk. Guides put that flight or boat on the list when it is the real way to the next pin.
- **Search.** A beam search, six to ten routes wide, looks three turn-ins ahead so handing one quest in can unlock the next stop before you leave. EasyFind then walks the closest step along the ground.
- **Quest order.** A quest is its start, its objectives, and its turn-in, and that order stays fixed.
- **Rescoring.** Walking rescores the quests and objectives within 200 yards. Accepting a quest puts its objectives on the pane immediately. The route score is queued with the other hand-ins and runs after the short wait, one slice at a time, including quests outside the nearby range.
- **Pickups.** A few quests you can still pick up are woven in where they add the least walking.
  - A dungeon quest, including the chain that leads to the door, is one of those only when that dungeon is checked and its giver is already nearby. The level window does not hide that pickup.
  - Opening that dungeon's guide is what walks you out to collect the chain.
- The distance to each one sits on the right of its row.
- When the next step is in another zone, the list shows that zone name on its own card in large letters. Later steps in the same zone do not repeat the card. Entering that zone flashes the card and fades it away like a finished quest.

## Guides and tabs

- Open guides sit in tabs along the top of the pane for this character, and you switch them the way you switch browser tabs.
- When you return to a guide, its saved steps appear while the route refreshes. The updated list replaces them when it's ready.
- Dungeon, class, Lockpicking, and other guides that are not Leveling or a profession show a step bar under the tabs. The bar fills as steps finish, including steps already done and prerequisite chains the Quest Pane is no longer listing. Hover it for the percent. The right side reads Step Progress with the completed count and the total.
- Class, dungeon, Extra, and Quest Turn In guides shade the Blizzard experience bar with the known turn-in XP of quests you already have from that guide. The shade starts after your current XP. If those turn-ins would level you, the shade runs to the end of the bar and a label to the right of the bar shows the landing level and how far into it those turn-ins go, such as +50% of level 22. Quests whose XP is unknown stay out of the shade.
- Drag a tab to reorder those guides. The order is kept for this character.
- **+** opens the guide window.
- Each section is a folder: `-` is open, `+` is closed, and a click toggles it.

### Leveling

- Lists every quest you have, on the best path, then a few pickups.
- A flight path this character has not learned is added when it is a short walk off that path.
- Opening a flight master remembers every path that map shows as known, and those stay off the route after that.
- **Quest Turn In** lists quests ready to hand in, nearest turn-in first from where you stand, and navigates to that turn-in. Unfinished objectives and new pickups stay off this guide. A quest log change rebuilds the list.

### Dungeons

- Holds a guide for each instance, in the bracket for the level you can enter: 1-19, 20-29, 30-39, 40-49, and 50-60.
- A dungeon guide gathers the chain that leads into that instance and that instance's quests, nearest first among the steps you can do now, and walks you to the entrance so you can go in and finish them.
- A donation of cloth is not a dungeon quest.
- A quest finished in the instance is gathered even when its starter drops somewhere else.
  - If that item is still in the world, the guide loots it before the door when it drops outside, and inside the instance when it only drops there.
  - A quest item already in your bags is used before the entrance, and the route stays outside until that quest is accepted.
  - The Underground Map is finished outside, before the Hall of Thanes door.
- After you finish the quests inside and leave, the same guide points at their turn-ins, and the entrance stays off the route when nothing is left to do inside.
- `/jl rfc` or `/jl deadmines` opens one.

### Extra

Holds toys, quest chains for bags of 14 slots or more, the Eluvi'tor Dawn Waker sword chain, the Mage melee swords Coldflame Saber and Wit's Edge, Linken's Sword of Mastery, and Blade of the Magram Clan. A far turn-in on these guides still starts with the flight or boat that makes the trip. A zone card names the destination when that trip leaves the zone you are in.

| Guide | Slots | Chain |
| --- | --- | --- |
| **Cozy Sleeping Bag** | toy | From the burned remains to the bag. |
| **Explorer's Knapsack** | 14 | Cortello's Riddle. |
| **Thawpelt Sack** | 14 | The Platinum Discs. |
| **Demon Hide Sack** | 16 | You Are Rakh'likh, Demon. |
| **Red Bag** | 16 | Beach Bot through Red Bag Blues. |
| **Hyjal Postal Satchel** | 18 | Top of the Post. |
| **Eluvi'tor** | sword | Dawn Waker for Warrior, Paladin, Rogue, Hunter. |
| **Coldflame Saber** | sword | Level 21 Mage sword from Blade of Silverlaine and Scroll of the Saber. |
| **Wit's Edge** | sword | Level 57 Mage sword from Witchblade and Scroll of Wit. |
| **Linken's Sword of Mastery** | sword | Level 47 chain from It's a Secret to Everybody through It's Dangerous to Go Alone. Choose the sword or Spirit of Aquementas. |
| **Blade of the Magram Clan** | sword | Level 35 Honored Magram chain from Valley of Bones through Proof of Concept. Choose the blade, Staff of Revelations, or Desperate Barrier. |

### Class

- Class chains are the quests restricted to your class.
- A warrior sees the warrior chains, a warlock the demon and mount chains, and the other classes stay out of the list.
- Each chain is one guide, from the breadcrumb through the turn-in.
- A rogue also sees **Lockpicking**: class trainer, the level 16 lock quest, then practice locks by skill. Starter lockboxes run to 80-100, then Zoram Strand through 150. A rogue already on the strand stays there. While that guide is open, lockboxes show as outlined circles on the minimap and the world map, colored by this rogue's current skill: red when the lock is too high, orange for a 100% skill-up, then yellow, green, and grey. A shore Waterlogged Footlocker is orange from 70 to 94, yellow from 95 to 119, green from 120 to 149, and grey at 150. World map lockbox icons are about 30% smaller than the minimap ones. A shore Waterlogged Footlocker opens at 70, and the deeper chest opens at 110. Each marker uses that chest's lock and this rogue's current skill. A tooltip that says Lockpicking 1 does not recolor a chest whose lock is higher. The pins come from QuestieDB and built-in Zoram Strand finds, and they stay on the ground as you walk. After this rogue loots a box, that marker hides until shortly before the chest should respawn, including when the pin is more than 12 yards from the chest and the chest was not hovered. A lockbox found away from a known pin is saved on that character and drawn, including when the tooltip name cannot be read and when the chest id and lock cannot be read. Closing the guide clears the markers. The skill banner and lock quests stay on that guide.
- Mage Frostfire quests sit in a **Tier 0.5** folder inside Mage.
- `/jl class` opens the lowest-level chain you have not finished.

### Keys

- Instance keys: Scholomance, Shadowforge (BRD), Crescent Key (Dire Maul), Seal of Ascension (UBRS), Key to the City (Stratholme), Workshop Key (Gnomeregan), Dalaran Sewer Key (City of Dalaran), and the Scepter of Celebras (Maraudon).
- Lower Blackrock Spire has no key; Upper uses the Seal of Ascension.
- Drop keys finish once the item is in your bags. Quest keys finish when the chain is turned in or the key is in your bags.
- The Dalaran Sewer Key guide follows your faction's chain and finishes once accepting Heart of Disruption gives you the key.
- `/jl shadowforge`, `/jl ubrs`, and `/jl scholo key` open them.

### Attunements

- Raid attunement chains.
- Onyxia runs through the Drakefire Amulet for your faction.
- Molten Core is Attunement to the Core.
- Naxxramas is The Dread Citadel - Naxxramas. Honored is the first standing that can finish it, and the Argent Dawn guide walks that standing.
- `/jl onyxia`, `/jl mc`, and `/jl naxx` open them.

### Reputations

- Reputation chains: Guardians of Hyjal, Brotherhood of the Horse, Timbermaw Hold, Shen'dralar, Magram Clan, Gelkis Clan, Nightclaw Druids, Hydraxian Waterlords, and Argent Dawn.
- Each guide lists the steps you can do now, nearest first: a pickup, the objective of a quest already in the log, or a ready turn-in. A step that still waits on an earlier one follows. Repeatable hand-ins wait until the unique quests that are open now are done. The Argent Dawn Commission stays first so Scourgestones can drop.
- Opening a reputation guide sets Show as Experience Bar to that faction. You can still change the bar afterward. Other guides leave the bar as it is. A faction this character cannot show stays off the bar.
- Brotherhood of the Horse is Alliance only. Magram and Gelkis spend the other clan's standing.
- The Magram Clan guide points to Blade of the Magram Clan after A Conqueror's Crown. Later Honored quests stay on the reputation guide and wait for Proof of Concept.
- Hydraxian Waterlords keeps the Silithus kills going until they stop paying standing. A turn-in waits until that quest is ready, then it is ordered with the other steps you can do now. The early turn-ins pay no Waterlords standing, and the Silithus kills stop one point short of Honored.
- `/jl timbermaw`, `/jl nightclaw`, `/jl hydraxian`, and `/jl argent` open those chains.

### Transmogs

- Spectral Magister's Commission is the Ghost Katana. The chain starts at the western Shen'dralar Pylon in Shen'dralas and ends when you choose that sword from Tempered Expectations.
- `/jl ghost katana` opens it.
- Quel'Shalla, the Perfect Darkness is the Barrow Deeps warglaive. Loot Sonya's Darkened Glaive from Sonya Darkhallow, show it to Maerion Thaelemaches and Lorekeeper Lydros, then empower it on Umbrinoth.
- `/jl quel'shalla` opens it.

### Legendary

- Taldramir, the Whispering Wood is the legendary healer staff for Druid, Priest, and Shaman. The chain starts with Twisted Bough of the World Tree from Nythus the Dreambound in Hyjal Summit.
- `/jl whispering wood` opens it.

### Professions

- Lists each profession this character has, by name, with the current skill under it.
- A profession at 300 leaves this folder for Completed.
- **Inactive** sits inside that folder, starts closed, and holds every other profession.
  - A learned profession the game has turned off is in there too, with its skill.
  - One that was never learned says "Learn it" and points at the closest viable trainer for your faction, then lists every rank through 300.
- Each rank uses that same rule: the closest trainer, book, or quest that can open it for your faction.
  - A rank that is not open yet still names that stop and the skill it opens at.
  - The arrow stays on the next rank.
- Cooking, Fishing, and First Aid buy a book for 150-225, then talk to the Artisan quest giver for 225-300. The Fishing guide lists Nat Pagle, Angler Extreme and each fish with its catch location. Clicking a location walks to that fish. The other professions train each rank.
- `/jl alchemy` opens that profession. `/jl prof` opens the list.

### Completed

- Lists a chain once its quests are turned in, and a profession once its skill cap is 300.
- That guide leaves Extra, its class, Keys, Attunements, Reputations, Transmogs, Legendary, or Professions.
- Every guide card names its section on the right, so a finished guide still shows where it came from.

## Options and filters

Options live under Options → AddOns → JustLevel, or `/jl options`. Scroll that page when the later sections sit below the window.

### Visible level range

- One track sets how many levels below you and how many above you are still offered, from -10 to +10.
- The line names that window, and the badge names the quest levels it covers.
- Quests you have not picked up are left out when they sit outside it.
- Quests already in your log stay, so a kill goal still shows its target row while you are in the area.

### Instances

- **Select All** and **Select None** set every dungeon and both attunements.
- Level brackets and **Attunements** start collapsed; expand one to unselect specific instances.
- A checked dungeon adds its quests, including the chain that leads to the door, when the giver is already next to you. The level window does not hide that pickup. Farther givers stay off that route.
- An unchecked dungeon stays off the leveling route.
- A checked attunement adds its pickup.
- A dungeon guide still gathers that instance's chain and quests, then walks you to the entrance.

### Avoid

- **Escort Quests** starts off.
- **Repeatable Quests**, **PvP Quests**, and **Elite and Group Quests** start on.
- A checked quest stays off the route, including one already in your log.
- Elite and group quests are the ones out in the world. A dungeon or raid quest stays with the instance list, and a dungeon guide still gathers that instance's quests.
- Repeatable quests include dailies and weeklies.

### Automation

- **Grab recommended quests**, **Complete recommended quests**, and **Share party quests automatically** start off.
- When JustLevel loads it turns off Questie **Auto Accept Quests** and **Auto Complete Quests**. JustLevel's Grab and Complete settings stay in charge. Other Questie settings, including **Protect breadcrumb and missable quests**, stay as you left them.
- Grab accepts a recommended pickup when its window opens. Level and avoid filters only skip that auto-accept — they do not disable Accept or drop a quest you take by hand. A dungeon or attune pickup that stays on the leveling route outside the level window still waits for Accept. A dungeon guide accepts the pickups it lists, including a lead-in outside the leveling window, even when the instance is unchecked. Gossip, QUEST_DETAIL, DialogueUI auto-accept, party share, and a quest item in your bags use that same rule.
- **Share party quests automatically** starts off. When it is on, in a party or raid, Leveling shares a pushable quest only when you are standing within 50 yards of that quest's current objective or its turn-in, and only outside an instance. An open dungeon guide shares only that guide's own quests, including while the party is inside that instance. Nearby grouped members still have to be within 10 yards. Sharing waits until you are out of combat. A missing pin does not share. Quest menu Share and the dungeon Share button still share when you click them.
- A quest item in your bags that starts a quest in the level window is used first, and that quest is accepted.
- When a giver offers more than one quest, remaining recommended pickups are accepted first, then ready quests turn in. Complete waits the Turn-in delay, which starts at 100 ms, then turns a ready quest in. A reward with more than one choice waits for you.
- **Accept delay** sits next to **Grab recommended quests** and starts at the current accept timing. **Turn-in delay** sits next to **Complete recommended quests** and starts at 100 ms.
- Ctrl, Shift, or Alt leaves that accept or complete for you.
- **Quest Complete announcements** starts off. **Quest Complete announcements in** chooses **Party Chat** or **Print Message**. Party Chat sends the format only while you are in a party. Print Message writes the same line in your chat frame, including solo. **Test** prints both formats with a random quest from your quest log. The default format is `completed -questlink- (JustLevel)`. `-questlink-` becomes the quest link, and you can edit the format. A blank format sends nothing. When an objective completes, **Objective format** is used. The default is `-objective- of -questlink- is complete (JustLevel)`. `-objective-` becomes the objective text. You can edit that format too, and a blank objective format sends nothing.

### Pathing

- One list: **Built-in**, **EasyFind**, **Shortest Path Forever**, **PathLab**, or **ZugZugGo**.
  - The order comes from world-yard travel time, not from a path search.
  - Built-in is the default: JustLevel's arrow under your character, aimed at the current step.
  - EasyFind walks the closest step. Shortest Path Forever, PathLab, and ZugZugGo draw the route when you pick them.
  - Picking EasyFind, Shortest Path Forever, PathLab, or ZugZugGo turns the Built-in arrow off.
  - `/jl path` cycles them. `/jl path builtin` sets one.
  - A disabled or missing pathing addon stays in the list greyed as `(not loaded)`.
  - **WaypointUI** is optional pin styling, not a Route choice: when loaded it names the active pathing pin (`PinLabel` / `Fly to <roost>`) with quiet arrival.
  - **TomTom** is optional, not a Route choice. When TomTom is loaded, JustLevel places a TomTom waypoint on the current route step and moves or clears it when that step changes. **TomTom waypoint on the current step** appears in Options → Pathing and starts on. Without TomTom, JustLevel keeps working and places no TomTom pin.
  - Options warns when EasyFind and Shortest Path Forever are both loaded and both guides are on. A missing or unloaded Shortest Path Forever does not show that warning.
  - **Clear Blizzard waypoint after EasyFind** (off by default) appears only when EasyFind is loaded. After EasyFind places its navigation pin, JustLevel clears Blizzard's map waypoint so the objective under that pin stays visible. EasyFind's route and GPS beacon stay.
- Each map pin is named for the work at that step, such as Kill 8 Boars or Turn in to Marshal McBride. The quest task sits on the pin tooltip, with its level when **Show quest level on tasks** is on.
- **Context switch** adds extra yards each time the route leaves one zone for another.
  - A cave counts as the zone around it.
  - It starts at 0, which adds nothing. The slider runs from 0 to 3000 in steps of 50.
  - `/jl tax N` sets it.
  - With Built-in selected, the arrow follows the quest log's current step, so a nearer pin in another zone does not pull the arrow off that step.

### Built-in arrow

- JustLevel draws a directional arrow under your character aimed at the current step when Route is **Built-in**.
- On by default. `/jl arrow` toggles Built-in (same as the Route list). `/jl arrow status` says what it is aiming at.
- Drag to move; right-click resets.

### UI

- **Theme** colors the open tab, its close mark, and the buttons at the top of the quest log.
  - Gold is the default.
  - Class colors (Warrior through Druid) are free picks; you are not locked to your own class.
  - Xmas / Snowy Xmas / Snowy add Santa, lights, gifts, or snowfall on the quest log. Solid transparency keeps those decorations visible.
- **Show quest level on tasks** appends the quest level in parentheses after each task name, like Gather Boar Meat (5). An elite quest adds a plus, like The Legend of Stalvan (19)+. On by default.
- **Transparency.** Quest log transparency and target window transparency fade each window from solid to clear. The text stays. Type a number next to **Both windows** to set both at once.
- **Gamepad.** With Forever's gamepad UI on, LT/RT can focus the quest log, Targets window, and guide picker.
  - The quest log and Targets stay out of the way until you focus them, so equip confirm popups keep their face buttons.
  - A selects the highlighted row or button, B backs out of focus, X cycles targets, and Y uses the first visible Items row.
  - Key Bindings → JustLevel still takes gamepad buttons for Recalculate route and Cycle targets.

## The quest window

- The window opens at a third of the screen.
- Drag the triangle in the bottom right to resize it, and scroll the list when it is longer than the window. The guide window uses that same scrollbar and corner grip.
- **Show version on Quest Pane** in Options → Debug starts off. When it is on, the TOC version sits in the bottom left of the Quest Pane so a screenshot can include it.
- The first row is the current step. The distance to the objective or the item sits on the right of the row.
- A quest item you have to use shows under Items in the Targets window. Click that row to use it.

### Row menu

- Left-click a held quest's title or its objective lines to select it and open the world map on that quest's zone through the client's map opener, so map pins stay untainted. A client with the classic quest log opens that log.
- Right-click a row and choose **Skip** to set that quest aside for this character until you choose **Unskip**. That choice is kept after a reload or logout.
- Skipped quests sit in a **Skipped quests** list at the bottom of the pane. Click a row there to put it back. Leveling lists the skips from the zone you are in. Other guides list every quest you skipped on that guide. The list stays hidden when there is nothing to restore.
- The **Skipped quests** tab in the options lists every quest you skipped on this character, plus quests hidden because they start in the other faction's capital. Each quest shows its level, where it starts, and its XP and money rewards. Quests are grouped by starting zone and sorted by level. Click a zone to expand it. **Unskip** brings a quest back, and that choice is saved for the character.
- The same menu shares a quest you have when the quest log will share it, abandons it, or opens its Wowhead URL so you can copy it.
- **Navigate** points the pathing arrow at that card instead of step 1. A quest that is not in the quest log walks to that quest's pickup location. A dungeon quest that starts from a drop with no map pin walks to that dungeon's entrance. The arrow returns to step 1 when that card's objective is done, when you choose Navigate on that same card again, or when you clear or replace the pathing waypoint. Navigate on a different card points the arrow there instead.

### Targets

- Targets live in their own window, separate from the quest list: drag it to move, right-click to reset.
- When every Targets row is disabled or unwired and there are no Items rows either, the window hides instead of sitting as a dead shell.
- Creature rows stay hidden until you are within 132 yards of a quest target on the current route — the GPS pin, any stored spawn, or a patrol point for that step (same yard math as step ranges) — or among those mobs by nameplate. A live Items row keeps the window up even when that target is far or the starter item has no pin. The arrow and map pin stay on the spawn.
- A talk step shows a target button. A turn-in shows one for the NPC you hand the quest to. Click it to target them and mark a friendly with a star.
- On a kill or collect-from-mob step, once you are in the objective area, that goal moves to the front and a target row shows the mob and how far the quest is (2/10). That count comes from the matching quest-log line. A creature or item that cannot be matched stays without a count.
- While you are outside an instance, Targets does not list creatures that can only be killed inside it. Outdoor targets for the current step still show. Those instance targets appear once you are inside.
- A rescue or locked-object quest that still needs a dropped key lists the mobs that drop that key. The Rescue shows Jailor Eston and Jailor Marlgen until Dull Iron Key and Burnished Gold Key are in bags or that rescue is done.
- Overlapping camps list every mob from every in-area quest you already have; a camp still waiting on its pickup stays off the Targets window.
- An Items section under those rows lists usable special/source tools for the active front step or in-area camps (icon, tooltip) — Empty Sampling Tube, Digging Claw, Crate of Ghost Magnets. Click an Items row to use that quest item. Collect objectives stay under Targets only. Collect-object / place tools still open the window when there are no creature rows, and still list when Forever reports bag count 0 while the card still has a live use item. No tools means no Items header.
- Click a row to target the nearest untapped one and mark it with a skull. Click again to take the next.
- Key Bindings → JustLevel → Cycle targets steps through those rows. The same name again takes the next mob.

## Commands

| Command | What it does |
| --- | --- |
| `/jl` | Shows or hides the pane. |
| `/jl options` | Opens Options. |
| `/jl dynamic`, `/jl prof`, `/jl alchemy`, `/jl class`, `/jl onyxia`, `/jl mc`, `/jl naxx`, `/jl rfc`, `/jl deadmines` | Open that guide or list. The other dungeon and profession names work too. |
| `/jl below N`, `/jl above N` | Set the level window (0–10). |
| `/jl path` | Cycles Built-in, EasyFind, Shortest Path Forever, PathLab, and ZugZugGo. |
| `/jl path builtin`, `/jl path easyfind`, `/jl path shortest`, `/jl path pathlab`, `/jl path zugzuggo` | Set one. |
| `/jl tax N`, `/jl context N` | Set the context switch tax in yards (0–3000, steps of 50). |
| `/jl tax` | Reports the current number. |
| `/jl arrow` | Toggles the Built-in arrow (same as Route → Built-in). |
| `/jl arrow status` | Says why it is hidden. |
| `/jl escort`, `/jl repeat`, `/jl pvp`, `/jl elite` | Toggle those quests. |
| `/jl group` | Toggles elite and group quests too. |
| `/jl dungeon` | Selects every instance or none. |
| `/jl attune` | Toggles attunement chains. |
| `/jl grab`, `/jl complete` | Toggle accepting and turning in recommended quests. |
| `/jl theme` | Lists the colors for the quest log and the Targets window. |
| `/jl theme horde` | Sets one. |
| `/jl fade N` | Sets both window transparencies (0–100). |
| `/jl recalc` | Scores the route now. |
| `/jl trace on`, `/jl trace copy`, `/jl trace off` | Record timing, open the report, or stop recording. `/jl trace clear` resets the session. |

Key bindings, under Key Bindings → JustLevel:

- **Recalculate route** does the same thing as `/jl recalc`.
- **Cycle targets** steps through the Targets window. The same name again takes the next mob.

### Measuring tab switches

Run `/jl trace on`, then `/jl trace clear`. Switch between the same open guides several times and run `/jl trace copy`. **Tab switch fitness** is the 95th percentile time in milliseconds from selecting a guide to its first complete list, including any wait between frames. Lower is better. The last 96 completed switches count; clicking the active tab, leaving before the list finishes, and empty scan previews do not. This is separate from the background route's frame budget.

From the repository root, `lua5.1 tests/tab_switch.lua` makes 96 switches among Leveling, Quest Turn In, Deadmines, and Alchemy. Add `long` for a 24-row Leveling list. The offline benchmark uses Lua CPU time, simulated 60 Hz frames, and fixed route results, not in-game rendering time. Compare runs on the same machine.

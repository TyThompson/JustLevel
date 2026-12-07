# JustLevel

Minimalist WoW Forever leveling addon. Questie supplies the quests. Shortest Path Forever walks the route, or EasyFind's GPS when you pick it.

The leveling pane opens on a **dynamic** path: every quest in your log, in the order the pathing addon scores. Shortest Path Forever reports the travel time (EasyFind draws the route and the score falls back to a straight line). A beam search, six to ten routes wide, looks three turn-ins ahead so handing one quest in can unlock the next stop before you leave. A quest is its start, its objectives, and its turn-in, and that order stays fixed. A few quests you can still pick up are woven in where they add the least walking. The distance to each one sits on the right of its row. Open guides sit in tabs along the top of the pane, and you switch them the way you switch browser tabs. **+** opens the guide window. Each section is a folder: `-` is open, `+` is closed, and a click toggles it.

- **Dynamic** lists every quest you have, on the route you picked, then a few pickups.
- **Dungeons** holds a guide for each instance, in the bracket for the level you can enter: 1-19, 20-29, 30-39, 40-49, and 50-60. A dungeon guide gathers that instance's quests, nearest first, then walks you to the entrance so you can go in and finish them. `/jl rfc` or `/jl deadmines` opens one.
- **Extra** holds toys and the quest chains for bags of 14 slots or more.
  - **Cozy Sleeping Bag** is the toy, from the burned remains to the bag.
  - **Explorer's Knapsack** (14) is Cortello's Riddle.
  - **Thawpelt Sack** (14) is The Platinum Discs.
  - **Demon Hide Sack** (16) is You Are Rakh'likh, Demon.
  - **Red Bag** (16) is Beach Bot through Red Bag Blues.
  - **Hyjal Postal Satchel** (18) is Top of the Post.
- **Class** chains are the quests restricted to your class. A warrior sees the warrior chains, a warlock the demon and mount chains, and the other classes stay out of the list. Each chain is one guide, from the breadcrumb through the turn-in. `/jl class` opens the lowest-level chain you have not finished.
- **Attune** is the key quests. Onyxia runs through the Drakefire Amulet for your faction, and Molten Core is Attunement to the Core. `/jl onyxia` and `/jl mc` open them.
- **Professions** lists each profession this character has, by name, with the current skill under it. A profession at 300 leaves this folder for Completed. **Inactive** sits inside that folder, starts closed, and holds every other profession. A learned profession the game has turned off is in there too, with its skill. One that was never learned says "Learn it" and points at the nearest trainer, then lists every rank through 300. A rank that is not open yet names its trainer, book, or quest and the skill it opens at. The arrow stays on the next rank. Cooking, Fishing, and First Aid buy a book for 150-225, then talk to the Artisan quest giver for 225-300. The other professions train each rank. `/jl alchemy` opens that profession. `/jl prof` opens the list.
- **Completed** lists a chain once its quests are turned in, and a profession once its skill cap is 300. That guide leaves Extra, its class, Attune, or Professions. Every guide card names its section on the right, so a finished guide still shows where it came from.

## Filters

Options live under Options → AddOns → JustLevel, or `/jl options`. Scroll that page when the pathing and transparency filters sit below the window.

- Route. **Best path** asks the pathing addon for travel time and beam-searches the order, including follow-ups up to three turn-ins ahead. **Finish the area** does the objectives where you are before a turn-in that would send you back. **One return** finishes the objectives for a turn-in, then hands them all in together. **On the way** takes the closest stop the quest is ready for. **Turn in first** hands in what's ready before the other goals. `/jl route` cycles them. `/jl route least` sets Best path.
- Pathing. **Shortest Path Forever** plans the route by default. **EasyFind** plans it through EasyFind's GPS extension. `/jl path` cycles them. `/jl path easyfind` sets one. The list still shows when the one you pick is not installed.
- Pathing arrow. JustLevel draws a directional arrow under your character from Shortest Path Forever's guidance or EasyFind's destination, and from the current step when those stay quiet. On by default. `/jl arrow` toggles it. `/jl arrow status` says what it is aiming at. Drag to move; right-click resets.
- Levels below you, and levels above you. Quests you have not picked up are left out when they sit outside that window. Quests already in your log stay, so a kill goal still shows its target row while you are in the area.
- Filter out escort quests.
- Pick up every dungeon quest in range. Givers in your level window are added to the dynamic route. A dungeon guide still gathers that instance's quests, then walks you to the entrance.
- Quest log transparency, from solid to clear. The background and border fade. The text stays.
- Target window transparency, from solid to clear. The Targets window background and border fade. The text stays.

The window opens at a third of the screen. Drag the triangle in the bottom right to resize it, and scroll the list when it is longer than the window. The guide window uses that same scrollbar and corner grip. The first row is the current step. The distance to the objective or the item sits on the right of the row. Right-click a row and choose **Skip** to shrink that step to one line until you choose **Unskip** or reload. The same menu shares a quest you have when the quest log will share it, or abandons it. Targets live in their own window, separate from the quest list: drag it to move, right-click to reset. A talk step shows a target button. A turn-in shows one for the NPC you hand the quest to. Click it to target them and mark a friendly with a star. On a kill or collect-from-mob step, once you are in the objective area, that goal moves to the front and a target row shows the mob and how far the quest is (2/10). Overlapping camps list every mob from every in-area quest. Click a row to target the nearest untapped one and mark it with a skull. Click again to take the next. A quest item you have to use shows beside the leveling pane.

## Commands

- `/jl` shows or hides the pane
- `/jl options`
- `/jl dynamic`, `/jl prof`, `/jl alchemy`, `/jl class`, `/jl onyxia`, `/jl mc`, `/jl rfc`, `/jl deadmines`, and the other dungeon and profession names
- `/jl below N` and `/jl above N` (0–20)
- `/jl route` cycles the route. `/jl route least` sets one.
- `/jl path` cycles the pathing addon. `/jl path easyfind` sets one. `/jl path shortest` sets Shortest Path Forever.
- `/jl arrow` toggles the pathing arrow. `/jl arrow status` says why it is hidden.
- `/jl escort` toggles escorts. `/jl dungeon` toggles picking up every dungeon quest in range.

Requires Questie (and QuestieDB). Shortest Path Forever, EasyFind, and EasyFind's GPS extension are optional. Pick the pathing addon under Options or with `/jl path`. The pane still lists steps if the one you picked is missing; it just does not draw the route. The pathing arrow still points at the current step.

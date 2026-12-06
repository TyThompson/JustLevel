# JustLevel

Minimalist WoW Forever leveling addon. Questie supplies the quests. Shortest Path Forever walks the route.

The leveling pane opens on a **dynamic** path: the next quests ordered for the most experience per hour, using quest XP and travel time. The **+** on the pane switches guides:

- **Dynamic** is the experience-per-hour path.
- **Dungeon quests** picks up every dungeon quest in your level range, nearest first.
- **Extra** holds toys and the quest chains for bags of 14 slots or more.
  - **Cozy Sleeping Bag** is the toy, from the burned remains to the bag.
  - **Explorer's Knapsack** (14) is Cortello's Riddle.
  - **Thawpelt Sack** (14) is The Platinum Discs.
  - **Demon Hide Sack** (16) is You Are Rakh'likh, Demon.
  - **Red Bag** (16) is Beach Bot through Red Bag Blues.
  - **Hyjal Postal Satchel** (18) is Top of the Post.

## Filters

Options live under Options → AddOns → JustLevel, or `/jl options`.

- Levels below you, and levels above you. Quests outside that window are left out.
- Filter out escort quests.
- Add dungeon quest pickups to the dynamic route. Givers in range are inserted when the detour is under 8 minutes. The Dungeon quests guide still lists all of them.

The first row is the current step. **Skip** drops it until you reload. A talk or kill step shows a target button. A quest item you have to use shows beside the pane.

## Commands

- `/jl` shows or hides the pane
- `/jl options`
- `/jl dynamic`, `/jl dungeon`
- `/jl bag`, `/jl knapsack`, `/jl discs`, `/jl demon`, `/jl redbag`, `/jl post`
- `/jl below N` and `/jl above N` (0–20)
- `/jl escort` and `/jl dungeonpickups`

Requires Questie (and QuestieDB) plus Shortest Path Forever. The pane still lists steps if Shortest Path is missing; it just does not draw the route.

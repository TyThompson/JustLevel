# JustLevel

Minimalist WoW Forever leveling addon. QuestieDB supplies the quests. EasyFind walks the next step, or Shortest Path Forever when you pick that instead.

## Getting started

- Requires **QuestieDB**.
- Optional: **Questie**, **EasyFind**, **EasyFind_GPS** (EasyFind's GPS extension), and **Shortest Path Forever**. See `JustLevel.toc`.
- Pick the pathing addon under Options or with `/jl path`.
- The pane still lists steps if the one you picked is missing; it just does not draw the route. The pathing arrow still points at the current step.
- `/jl` shows or hides the pane. `/jl options` opens Options.

## The dynamic path

The leveling pane opens on a **dynamic** path: every quest in your log, ordered by travel time.

- **Distance.** The client map places each pin in world yards, so the route matches the distance on the row. HereBeDragons places a pin the client does not know.
- **Travel.** A known flight, or an EasyFind boat when that addon is loaded, can beat the walk.
- **Search.** A beam search, six to ten routes wide, looks three turn-ins ahead so handing one quest in can unlock the next stop before you leave. EasyFind then walks the closest step along the ground.
- **Quest order.** A quest is its start, its objectives, and its turn-in, and that order stays fixed.
- **Rescoring.** Walking rescores the quests and objectives within 200 yards. Accepting a quest puts its objectives on the pane immediately. The route score is queued with the other hand-ins and runs after the short wait, one slice at a time, including quests outside the nearby range.
- **Pickups.** A few quests you can still pick up are woven in where they add the least walking.
  - A dungeon quest, including the chain that leads to the door, is one of those only when that dungeon is checked and its giver is already nearby. The level window does not hide that pickup.
  - Opening that dungeon's guide is what walks you out to collect the chain.
- The distance to each one sits on the right of its row.

## Guides and tabs

- Open guides sit in tabs along the top of the pane for this character, and you switch them the way you switch browser tabs.
- Drag a tab to reorder those guides. The order is kept for this character.
- **+** opens the guide window.
- Each section is a folder: `-` is open, `+` is closed, and a click toggles it.

### Leveling

- Lists every quest you have, on the best path, then a few pickups.
- A flight path this character has not learned is added when it is a short walk off that path.
- Opening a flight master remembers every path that map shows as known, and those stay off the route after that.

### Dungeons

- Holds a guide for each instance, in the bracket for the level you can enter: 1-19, 20-29, 30-39, 40-49, and 50-60.
- A dungeon guide gathers the chain that leads into that instance, then that instance's quests, nearest first, and walks you to the entrance so you can go in and finish them.
- A donation of cloth is not a dungeon quest.
- A quest finished in the instance is gathered even when its starter drops somewhere else.
  - If that item is still in the world, the guide loots it before the door when it drops outside, and inside the instance when it only drops there.
  - A quest item already in your bags is used before the entrance, and the route stays outside until that quest is accepted.
  - The Underground Map is finished outside, before the Hall of Thanes door.
- After you finish the quests inside and leave, the same guide points at their turn-ins, and the entrance stays off the route when nothing is left to do inside.
- `/jl rfc` or `/jl deadmines` opens one.

### Extra

Holds toys and the quest chains for bags of 14 slots or more.

| Guide | Slots | Chain |
| --- | --- | --- |
| **Cozy Sleeping Bag** | toy | From the burned remains to the bag. |
| **Explorer's Knapsack** | 14 | Cortello's Riddle. |
| **Thawpelt Sack** | 14 | The Platinum Discs. |
| **Demon Hide Sack** | 16 | You Are Rakh'likh, Demon. |
| **Red Bag** | 16 | Beach Bot through Red Bag Blues. |
| **Hyjal Postal Satchel** | 18 | Top of the Post. |

### Class

- Class chains are the quests restricted to your class.
- A warrior sees the warrior chains, a warlock the demon and mount chains, and the other classes stay out of the list.
- Each chain is one guide, from the breadcrumb through the turn-in.
- Mage Frostfire quests sit in a **Tier 0.5** folder inside Mage.
- `/jl class` opens the lowest-level chain you have not finished.

### Attune

- The key quests.
- Onyxia runs through the Drakefire Amulet for your faction.
- Molten Core is Attunement to the Core.
- `/jl onyxia` and `/jl mc` open them.

### Professions

- Lists each profession this character has, by name, with the current skill under it.
- A profession at 300 leaves this folder for Completed.
- **Inactive** sits inside that folder, starts closed, and holds every other profession.
  - A learned profession the game has turned off is in there too, with its skill.
  - One that was never learned says "Learn it" and points at the closest viable trainer for your faction, then lists every rank through 300.
- Each rank uses that same rule: the closest trainer, book, or quest that can open it for your faction.
  - A rank that is not open yet still names that stop and the skill it opens at.
  - The arrow stays on the next rank.
- Cooking, Fishing, and First Aid buy a book for 150-225, then talk to the Artisan quest giver for 225-300. The other professions train each rank.
- `/jl alchemy` opens that profession. `/jl prof` opens the list.

### Completed

- Lists a chain once its quests are turned in, and a profession once its skill cap is 300.
- That guide leaves Extra, its class, Attune, or Professions.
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

- **Grab recommended quests** and **Complete recommended quests** start off.
- Grab accepts a recommended pickup when its window opens. A quest item in your bags that starts a quest in the level window is used first, and that quest is accepted.
- Complete turns a recommended quest in once it is ready. A reward with more than one choice waits for you.
- Ctrl, Shift, or Alt leaves that accept or complete for you.

### Pathing

- One list: **EasyFind** or **Shortest Path Forever**.
  - The order comes from world-yard travel time, not from a path search.
  - EasyFind is the default and walks the closest step. Shortest Path Forever draws the route when you pick it.
  - `/jl path` cycles them. `/jl path easyfind` sets one.
  - The list still shows when the one you pick is not installed.
  - Options warns when both pathing addons are loaded at once.
- Each map pin is named for the work at that step, such as Kill 8 Boars or Turn in to Marshal McBride. The quest task sits on the pin tooltip, with its level when **Show quest level on tasks** is on.
- **Context switch** adds extra yards each time the route leaves one zone for another.
  - A cave counts as the zone around it.
  - It starts at 0, which adds nothing. The slider runs from 0 to 3000 in steps of 50.
  - `/jl tax N` sets it.
  - While it is set, the pathing arrow follows the quest log's current step, so a nearer pin in another zone does not pull the arrow off that step.

### Pathing arrow

- JustLevel draws a directional arrow under your character along the next bend of the path, from Shortest Path Forever or EasyFind, and from the current step when those stay quiet.
- On by default. `/jl arrow` toggles it. `/jl arrow status` says what it is aiming at.
- Drag to move; right-click resets.

### UI

- **Theme** colors the open tab, its close mark, and the buttons at the top of the quest log.
  - Gold is the default.
  - Class colors (Warrior through Druid) are free picks; you are not locked to your own class.
- **Show quest level on tasks** appends the quest level in parentheses after each task name, like Gather Boar Meat (5). An elite quest adds a plus, like The Legend of Stalvan (19)+. On by default.
- **Transparency.** Quest log transparency and target window transparency fade each window from solid to clear. The text stays. Type a number next to **Both windows** to set both at once.
- **Gamepad.** With Forever's gamepad UI on, LT/RT can focus the quest log, Targets window, and guide picker.
  - The quest log and Targets stay out of the way until you focus them, so equip confirm popups keep their face buttons.
  - A selects the highlighted row or button, B backs out of focus, X cycles targets, and Y uses the quest item when that button is up.
  - Key Bindings → JustLevel still takes gamepad buttons for Recalculate route and Cycle targets.

## The quest window

- The window opens at a third of the screen.
- Drag the triangle in the bottom right to resize it, and scroll the list when it is longer than the window. The guide window uses that same scrollbar and corner grip.
- The first row is the current step. The distance to the objective or the item sits on the right of the row.
- A quest item you have to use shows beside the leveling pane.

### Row menu

- Right-click a row and choose **Skip** to set that quest aside for this character until you choose **Unskip**. That choice is kept after a reload or logout.
- Skipped quests in the zone you are in sit in a **Skipped quests** list at the bottom of the pane. Click a row there to put it back. That list stays hidden when this zone has none.
- The same menu shares a quest you have when the quest log will share it, abandons it, or opens its Wowhead URL so you can copy it.
- **Navigate** points the pathing arrow at that card instead of step 1. The arrow returns to step 1 when that card's objective is done, when you choose Navigate on that same card again, or when you clear or replace the pathing waypoint. Navigate on a different card points the arrow there instead.

### Targets

- Targets live in their own window, separate from the quest list: drag it to move, right-click to reset.
- A talk step shows a target button. A turn-in shows one for the NPC you hand the quest to. Click it to target them and mark a friendly with a star.
- On a kill or collect-from-mob step, once you are in the objective area, that goal moves to the front and a target row shows the mob and how far the quest is (2/10).
- Overlapping camps list every mob from every in-area quest you already have; a camp still waiting on its pickup stays off the Targets window.
- Click a row to target the nearest untapped one and mark it with a skull. Click again to take the next.
- Key Bindings → JustLevel → Cycle targets steps through those rows. The same name again takes the next mob.

## Commands

| Command | What it does |
| --- | --- |
| `/jl` | Shows or hides the pane. |
| `/jl options` | Opens Options. |
| `/jl dynamic`, `/jl prof`, `/jl alchemy`, `/jl class`, `/jl onyxia`, `/jl mc`, `/jl rfc`, `/jl deadmines` | Open that guide or list. The other dungeon and profession names work too. |
| `/jl below N`, `/jl above N` | Set the level window (0–10). |
| `/jl path` | Cycles the pathing addon. |
| `/jl path easyfind`, `/jl path shortest` | Set EasyFind or Shortest Path Forever. |
| `/jl tax N`, `/jl context N` | Set the context switch tax in yards (0–3000, steps of 50). |
| `/jl tax` | Reports the current number. |
| `/jl arrow` | Toggles the pathing arrow. |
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

Key bindings, under Key Bindings → JustLevel:

- **Recalculate route** does the same thing as `/jl recalc`.
- **Cycle targets** steps through the Targets window. The same name again takes the next mob.

## CurseForge

### Logo

- `assets/curseforge-logo.png` is the project avatar. It is a 512×512 PNG.
- CurseForge asks for a square PNG of at least 400×400 and scales a larger file down.
- The same mark ships in the addon as `JustLevel.tga`. The addon list loads it from `## IconTexture`.

### Project

- The CurseForge project is `1860282`, set in `JustLevel.toc` as `## X-Curse-Project-ID`.
- Upload `assets/curseforge-logo.png` as the project avatar if that field is still empty.
- Generate an API token on the [author API tokens page](https://authors.curseforge.com/account/api-tokens) and add it to this repository as a secret named `CF_API_KEY` (or `CF_API_TOKEN`).

### Releasing

- Pushing a tag such as `1-0-0-release` runs the packager, the same shape TyGear and TooltipReclaimer use.
- It fills in `@project-version@` from the tag, zips the addon, attaches the zip to a GitHub release, and uploads that zip to CurseForge project 1860282 as WoW Forever 1.60.1.
- A tag with `alpha` or `beta` in the name is uploaded as that release type.
- CurseForge is skipped when the token is missing, and the GitHub release is still created.
- The same tag uploads to Wago when `WAGO_API_TOKEN` is set and `## X-Wago-ID:` is in the TOC.

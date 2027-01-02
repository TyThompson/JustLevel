# Changelog

All notable changes to JustLevel are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
JustLevel uses dotted TOC versions (`major.regular.minor`) and ships CurseForge tags as `N-N-N-release`.

Addon Gazette shows one combined note per CurseForge release. Per-version sections below are the development history.

## [Unreleased]

## [2.0.115] - 2027-01-02

headline: EasyFind conflict warning waits for Shortest Path

### Fixed

- Options warns that EasyFind and Shortest Path Forever conflict only when both addons are loaded and both guides are on. A missing or unloaded Shortest Path Forever no longer shows that warning.

## [2.0.114] - 2027-01-01

headline: TomTom pin stays on the current step

### Fixed

- A TomTom waypoint on the current route step stays until JustLevel moves or clears it. TomTom no longer removes that pin on arrival while a kill or collect step is still current, and JustLevel places the pin again if TomTom drops it mid-step.

## [2.0.113] - 2027-01-01

headline: TomTom waypoint on the current step

### Added

- When TomTom is loaded, JustLevel places a TomTom waypoint on the current route step and moves or clears it when that step changes. Options → Pathing shows **TomTom waypoint on the current step**, on by default. Without TomTom the addon keeps working and places no TomTom pin.

## [2.0.112] - 2027-01-01

headline: Shared mob pickup scoring stays stable

### Fixed

- Scoring the leveling route no longer errors when leftover shared-mob pickups are gathered for a camp. A farther shared quest is still picked up before farming that creature.

## [2.0.111] - 2027-01-01

headline: Shared mob kills one trip

### Changed

- Exp / Travel Time and Travel Time Saver fold in-log kill stops on the same creature into one route stop. A closer ready turn-in may come before the remaining farm; unready turn-ins and farther ready ones wait until every overlapping count on that mob is done.
- Before a shared kill camp, acceptable pickups that missed the sixteen closest givers or the weave cap can be inserted so both quests are in the log before farming.
- Targets shows the unfinished line while any camp on that mob is still short.

## [2.0.110] - 2027-01-01

headline: Options rows share a left edge

### Fixed

- Options line up section headers, labels, checkboxes, info buttons, and fields so matching rows share the same left edges. Hover notes stay on the info buttons.

## [2.0.109] - 2027-01-01

headline: Options describe settings on hover

### Changed

- Options puts a small info button to the right of each setting that used to print a description under the control. Hover shows a short note on what that option does.

## [2.0.108] - 2027-01-01

headline: Party quest share starts off

### Changed

- Options adds Share party quests automatically, stored as autoShare, and it starts off for new and existing settings. When it is on, the current nearby share rules still apply. Quest menu Share and the dungeon Share button still share when you click them.

## [2.0.107] - 2027-01-01

headline: Guide tab switches are faster

### Changed

- Guide tabs redraw faster on steps with many spawns. JustLevel reuses world positions and guide links, then finds the nearest spawn in one pass.

## [2.0.106] - 2026-12-31

headline: Quest Turn In shades turn-in XP

### Added

- Quest Turn In shades the Blizzard experience bar with the known turn-in XP of quests you already have from that guide, the same way class, dungeon, and Extra guides do. The shade starts after your current XP. If those turn-ins would level you, the shade runs to the end of the bar and a label to the right shows the landing level and percent, such as +50% of level 22.

## [2.0.105] - 2026-12-31

headline: Route Strategy hint matches nearest behavior

### Changed

- The Route Strategy options hint shortens the Nearest objective sentence so it only says it takes the closest stop.

## [2.0.104] - 2026-12-31

headline: Targets counts come from the quest log

### Fixed

- Targets reads kill and collect counts from the quest log. A creature or item that does not match a quest-log line stays without a count, including a clustered kill whose stop had no quest-log lines yet.

## [2.0.103] - 2026-12-31

headline: Targets counts follow each kill

### Fixed

- Nearby kills of one quest that share a stop now keep each creature's own quest-log count on Targets. A sibling kill such as Hatefury Shadowstalker at 1/2 no longer stays on the kept stop's other count.

## [2.0.102] - 2026-12-31

headline: Party share waits until you stand at the quest

### Changed

- On Leveling, party share offers a pushable quest only outside an instance and only when you are standing within 50 yards of that quest's current objective or its turn-in. An open dungeon guide shares only that guide's own quests, including while the party is inside that instance, and still waits until you are out of combat with a nearby member within 10 yards.

## [2.0.101] - 2026-12-31

headline: Quest item use stays on Targets Items

### Removed

- The leftover quest item button beside the leveling pane is gone. Click an Items row in the Targets window to use that quest item. Targets stays up while a live quest-use item exists, including a starter item with no pin. Closing the pane hides those rows so they cannot be used.

## [2.0.100] - 2026-12-31

headline: Quest counts update without a full pane redraw

### Fixed

- Objective ticks no longer walk the quest log on every watch, criteria, or unit quest-log event. The quest-log update, or the next-frame catch-up when that update does not follow, syncs once and redraws only the cards whose counts changed. Party and other-unit quest-log ticks do not rebuild a normal guide.

## [2.0.99] - 2026-12-31

headline: One centaur alliance skips the other

### Changed

- Completing the Gelkis alliance skips the Magram alliance quests, and completing the Magram alliance skips the Gelkis alliance quests, on Leveling and on the clan guides. A quest already in the log stays.

## [2.0.98] - 2026-12-31

headline: Flight path at the master stays recommended

### Fixed

- Standing at an unlearned flight master recommends that flight path, even when a nearby collect camp is inside 150 yards. Shadowprey Village no longer keeps Catch of the Day in front of Thalon.

## [2.0.97] - 2026-12-31

headline: Faster guide tab switches

### Fixed

- Switching guides no longer lets the saved list and the fresh route restart each other's row updates. Switching between visible tabs leaves the tab strip in place.

### Added

- `/jl trace copy` reports median, 95th percentile, and worst time to show the selected guide's list.

## [2.0.96] - 2026-12-31

headline: Turn-in waits 100 ms

### Changed

- Complete waits 100 ms before turning a quest in, including DialogueUI. Options has Accept delay next to Grab recommended quests and Turn-in delay next to Complete recommended quests. Accept delay starts at the current accept timing.

## [2.0.95] - 2026-12-31

headline: Party quest share prints Sharing in chat

### Added

- When JustLevel shares a quest with a nearby party member, your chat frame prints Sharing and that quest's clickable link, the same way dungeon Share does. The line stays on your chat frame and is not sent to party chat. The same share is still offered only once to each nearby member.

## [2.0.94] - 2026-12-31

headline: Hearth bind suggestion waits for a nearby innkeeper

### Fixed

- The questing-hub hearth suggestion prints only when an innkeeper who can set the hearth is nearby. A hub with no innkeeper in talk range does not get that line.

## [2.0.93] - 2026-12-31

headline: Party quests share once with a nearby member

### Added

- In a party or raid, JustLevel shares a quest the log says is pushable when a nearby grouped member does not have it. Sharing waits until you are out of combat and outside an instance. Each quest is offered once to each nearby member, and the same share is not pushed again on a timer. Nearby is 10 yards, because the client does not publish its quest-share distance.

## [2.0.92] - 2026-12-31

headline: Quest Turn In lists ready quests nearest first

### Added

- Leveling lists Quest Turn In. The guide shows quests ready to hand in, ordered by the nearest turn-in from where you stand, and points you at that turn-in. Unfinished objectives and new pickups stay off the list. A quest log change rebuilds it.

## [2.0.91] - 2026-12-31

headline: Guide tabs paint the saved list immediately

### Fixed

- Switching guides shows that guide's last saved list right away, then rebuilds it in the background. Finished quests, learned flight paths, and locked chain steps are pruned from the saved view before it paints. Pathing and the arrow wait for the fresh build. A prebuilt guide you leveled away from is releveled in place before paint when that is safe.

## [2.0.90] - 2026-12-31

headline: Nearby quests count their Questie XP before pickup

### Changed

- The leveling route uses Questie's XP for a nearby quest before you accept it. Exp / Travel Time can prefer and order those pickups from that reward. Travel Time Saver still walks to the nearer stop first.

## [2.0.89] - 2026-12-31

headline: The route hearths when that saves five minutes

### Changed

- The leveling route uses the hearthstone when that trip, including cooldown and a known bind, saves at least five minutes. A smaller saving keeps the walk, flight, or boat.
- Standing in a questing hub, JustLevel suggests binding the hearth there once. A questing hub is the town or camp the current route is working from.

## [2.0.88] - 2026-12-31

headline: Blade of the Magram Clan is its own Extra guide

### Added

- Extra lists Blade of the Magram Clan. The guide walks the Honored Valley of Bones chain from Valley of Bones through Proof of Concept. Choose Blade of the Magram Clan, Staff of Revelations, or Desperate Barrier.

### Changed

- The Magram Clan reputation guide points to Blade of the Magram Clan after A Conqueror's Crown. Later Honored quests stay on the reputation guide and wait for Proof of Concept.

## [2.0.87] - 2026-12-30

headline: Windows resize as soon as the mouse moves

### Fixed

- Dragging a JustLevel window corner follows the mouse immediately. The Quest Pane still keeps its top-left still and keeps the size and place you set.

## [2.0.86] - 2026-12-30

headline: Targets hide instance mobs until you enter

### Fixed

- While you are outside an instance, Targets does not list creatures that can only be killed inside it. Outdoor targets for the current step still show, and the instance targets appear once you are inside.

## [2.0.85] - 2026-12-30

headline: Quest Pane follows a resize drag

### Fixed

- Dragging the Quest Pane corner keeps the top-left where it is, so the pane follows the mouse and keeps the size and place you set.

## [2.0.84] - 2026-12-30

headline: Quest chains wait for the previous step

### Fixed

- Guides offer the next quest in a chain only after the previous quests are turned in. A later chain quest is not the current step and is not offered as available until those prerequisites are complete.

## [2.0.83] - 2026-12-30

headline: Dalaran Sewer Key finishes when the key is held

### Fixed

- Accepting Heart of Disruption gives the Dalaran Sewer Key. The guide finishes when that key is in your bags or on the keyring, and Step Progress then matches the finished chain.

## [2.0.82] - 2026-12-30

headline: Targets follow the kill still open

### Fixed

- Targets drops a finished kill and offers the creature still short on that quest, including when both camps share the same field. Leveling, dungeon, and prebuilt guides do this.

## [2.0.81] - 2026-12-30

headline: Selected guide tab is easier to see

### Changed

- The selected guide tab uses a brighter theme fill and a full theme-colored border, so the current guide stands out from the other open tabs.

## [2.0.80] - 2026-12-30

headline: City of Dalaran finishes Dalaran Patrols first

### Fixed

- The City of Dalaran guide has Horde players turn in Dalaran Patrols before Blood in the Streets. If Blood in the Streets is already accepted, its steps wait until Dalaran Patrols is turned in.

## [2.0.79] - 2026-12-30

headline: Targets omit collected drops

### Fixed

- Targets lists only the mobs that still drop a quest item you need. A creature that drops several items stays until every one of those items is collected.

## [2.0.78] - 2026-12-30

headline: One dungeon warning lists the locked quests

### Changed

- The dungeon level warning uses the highest level needed to grab the locked quests, then lists those quest names.

## [2.0.77] - 2026-12-30

headline: Level-locked dungeon quests stay listed

### Changed

- Dungeon guides list a quest even when your level is below its minimum. A warning at the top says the level needed to grab those quests.
- Auto-grab still waits until you can accept the quest. Accept stays available, and leveling up updates the warning without rebuilding the guide.

## [2.0.76] - 2026-12-29

headline: Targets opens along a patrol

### Changed

- The Targets window opens when you are within 132 yards of a roaming mob's patrol, not only its spawn. The arrow and map pin stay on the spawn.

## [2.0.75] - 2026-12-29

headline: Dalaran Sewer Key guide

### Added

- Keys lists the Dalaran Sewer Key for the City of Dalaran. Alliance players follow An Alarming Request from Southshore. Horde players do Prison Break In and Key to the City on one trip, then Dalaran Patrols and Blood in the Streets. Accepting Heart of Disruption from the Image of Archmage Modera gives the key and finishes the guide.

## [2.0.74] - 2026-12-29

headline: Extra guide for Linken's Sword of Mastery

### Added

- Extra lists Linken's Sword of Mastery, the level 47 Linken chain from It's a Secret to Everybody through It's Dangerous to Go Alone. The last quest is an elite group fight with Blazerunner. Choose the sword or Spirit of Aquementas; Linken's Boomerang is awarded either way.

## [2.0.73] - 2026-12-29

headline: Collapsible zones on the Skipped quests tab

### Changed

- Each zone on the Skipped quests tab starts collapsed and shows how many quests it holds. Click a zone to expand or collapse it.
- An expanded zone stays open after you unskip a quest in it, and rewards load only for expanded zones.

## [2.0.72] - 2026-12-29

headline: Skipped quests grouped by zone

### Changed

- The Skipped quests tab groups quests under the zone they start in, with zones in alphabetical order and quests with no known zone last.
- Within each zone, quests run from the lowest level to the highest, then by name.

## [2.0.71] - 2026-12-29

headline: Details on skipped quests

### Added

- Each quest on the Skipped quests tab shows its level, its giver and zone, and its XP and money rewards. A value the game and QuestieDB do not have is shown as unknown.

### Changed

- Quests you skipped no longer say "Skipped by you". Only quests hidden by the capital-city rule carry a marker.

## [2.0.70] - 2026-12-29

headline: Skipped quests tab in options

### Added

- The options page has a Skipped quests tab that lists quests you skipped and quests hidden by the capital-city rule. Each row has an Unskip button.
- Unskipping a capital-city quest is saved for that character and brings the quest back into guides. A restored quest stays on the list so it can be hidden again.

## [2.0.69] - 2026-12-29

headline: Quests from the other faction's capitals are hidden

### Fixed

- Quests whose givers all stand in the other faction's capital cities are left off the leveling route and dungeon guides. This hides In Search of Thaelrid and Important Heirlooms for Horde, and the opposite Darkmoon Faire errand for both factions.
- Lunar Festival quests and quests already in the log still show.

## [2.0.68] - 2026-12-29

headline: Prebuilt guides update in place on level-up

### Changed

- Leveling up updates profession, class, Lockpicking, reputation, key, attunement, transmog, legendary, and Extra guides in place. Level colors, XP, and level notes refresh, and a profession rank quest the new level unlocks is added.
- The weapon skill cap increase that comes with a level-up no longer rebuilds a prebuilt guide.

## [2.0.67] - 2026-12-29

headline: Dungeon guides keep their steps across instance portals

### Changed

- Entering or leaving an instance updates the dungeon guide right away, adding or removing the entrance step.

## [2.0.66] - 2026-12-29

headline: Dungeon guides keep their steps on level-up

### Changed

- Leveling up keeps the dungeon guide's prepared steps and adds any dungeon quest the new level unlocks.

## [2.0.65] - 2026-12-29

headline: Instant dungeon guide steps

### Changed

- Dungeon guides move to the next step as soon as you accept, progress, complete, or turn in a quest. The next steps are prepared ahead of time, so the arrow and list no longer wait for the guide to recalculate.

## [2.0.64] - 2026-12-28

headline: Excavation Site relic quests in order

### Fixed

- The Excavation Site: Wetlands guide lists Elder Knowledge as a quest found from the Relic Guardian's Titan Relic inside the instance, and lists Earthen Echo after it. Alliance gets the same order for Lost Relic Carry and Prehistoric Prism.

## [2.0.63] - 2026-12-28

headline: Dungeon guides find their quests again

### Fixed

- The Excavation Site: Wetlands, Blackmaw Hold, and Shaper's Terrace guides now list their dungeon quests. Those guides no longer say they are finished while quests such as Changing Tastes and Open the Maw are still in your log.

## [2.0.62] - 2026-12-28

headline: World map pins stay untainted

### Fixed

- Clicking a chat link no longer runs Blizzard's link handling under JustLevel, which could taint the world map and block `SetPropagateMouseClicks` on its pins. Debug copy links still open their dump.
- Left-clicking a held quest no longer opens the quest popup from JustLevel, which spread taint to the world map. The quest is selected and the client opens the map on the quest's zone.
- Abandon and Copy Wowhead URL now open a JustLevel dialog instead of Blizzard's shared popups. With the gamepad UI, those popups could block `SetPreferredGamepadInteractTarget`.
- Opening a reputation guide still sets the experience bar's faction, but no longer refreshes Blizzard's status bars from JustLevel. Shift-click links go straight into the chat box, and gamepad ignore marks wait until combat ends.

## [2.0.61] - 2026-12-28

headline: In Nightmares on Wailing Caverns and entrance-free step counts

### Added

- The Wailing Caverns guide lists In Nightmares after The Glowing Shard. Alliance turns it in to Mathrengyl Bearwalker in Darnassus, and Horde turns it in to Arch Druid Hamuul Runetotem in Thunder Bluff.

### Changed

- Entering an instance no longer counts toward a guide's step progress. The entrance step stays on the list.

## [2.0.60] - 2026-12-27

headline: Dungeon guide returns after reload

### Fixed

- Reloading the interface inside a dungeon keeps the open dungeon guide and lists the quests the character still has. The pane no longer drops those quests while the quest log is still loading.

## [2.0.59] - 2026-12-27

headline: Dungeon pickup splice stays in budget

### Fixed

- A quest-log refresh on a dungeon guide adds newly offered pickups from the cached follow-up quests. The client no longer drops the script while that refresh reads every Questie quest.

## [2.0.58] - 2026-12-27

headline: Dungeon progress refresh stays in budget

### Fixed

- A quest-log refresh on a dungeon guide recounts step progress from the cached dungeon quests. The client no longer drops the script while that refresh checks which quests belong to the instance.

## [2.0.57] - 2026-12-27

headline: Dungeon Share says when sharing finished

### Added

- After dungeon Share finishes sending the open dungeon's quests, your chat frame prints that sharing finished. Each shared quest still prints Sharing and its clickable link.

## [2.0.56] - 2026-12-27

headline: Turn-in XP label sits beside the bar

### Fixed

- The turn-in XP label sits to the right of the experience bar, clear of the action bars. When those turn-ins would level you, it shows the landing level and the percent into that level, such as +50% of level 22.

## [2.0.55] - 2026-12-27

headline: Turn-in XP shade starts after current XP

### Fixed

- The turn-in XP shade on class, dungeon, and Extra guides starts after the current experience fill. If those turn-ins would level you, the shade runs to the end of the bar and the label marks how many levels they cover.

## [2.0.54] - 2026-12-27

headline: Class, dungeon, and Extra guides shade turn-in XP

### Added

- Class, dungeon, and Extra guides shade the Blizzard experience bar with the known turn-in XP of quests you already have from that guide. If those turn-ins would level you, the overflow shows on the next level and the bar marks how many levels they cover.

## [2.0.53] - 2026-12-27

headline: Step progress counts the whole guide

### Fixed

- The step bar on dungeon, class, Lockpicking, and other non-profession guides counts finished steps, prerequisite chains, and steps the Quest Pane is not showing. The total stays with the whole guide.

## [2.0.52] - 2026-12-27

headline: Guides show step progress

### Added

- Dungeon, class, Lockpicking, and other guides that are not Leveling or a profession show a step bar under the tabs. The bar fills as steps finish, hover shows the percent, and the right side reads Step Progress with the completed and total counts.

## [2.0.51] - 2026-12-27

headline: Class guides list exclusive trainer quests once

### Fixed

- Priest class guides list each racial spell quest once, including Shadowguard, and send you to the closest trainer. Shaman Call of Air and matching paladin trainer breadcrumbs also list once.

## [2.0.50] - 2026-12-27

headline: Guides name the vendors for Unending Torment

### Changed

- The Ruins of Lordaeron guide and the leveling guide, when Unending Torment is in the log, tell you to buy Toxic Skullcap from Tawny Grisette and Essence of Agony from a poison vendor such as Ezekiel Graves. Faction, class, and level rules stay, and quest filters still only block auto-grab.

## [2.0.49] - 2026-12-27

headline: Guides list follow-up quests before the prior turn-in

### Changed

- Dungeon, class, and profession guides list a follow-up before the prior quest is turned in, including The New Plague on the Ruins of Lordaeron guide. Faction, class, and level rules stay, and quest filters still only block auto-grab.

## [2.0.48] - 2026-12-27

headline: Targeting pane keeps each collect count

### Fixed

- Each Targets row uses the Quest Pane count for the item that creature drops. Lake Creeper and Elder Lake Creeper show Lake Creeper Moss progress, and Lake Skullker Moss stays on its own count.

## [2.0.47] - 2026-12-27

headline: Targeting pane shortens every shared leading word

### Changed

- The targeting pane shortens every shared leading creature word, not only the first. Vile Fin rows show V. F. Shredder and V. F. Tidehunter; the last distinct word stays full.

## [2.0.46] - 2026-12-27

headline: Targeting pane matches Quest Pane progress

### Fixed

- The targeting pane uses the same objective counts the Quest Pane already shows. When a kill or collect reaches the required count, Targets updates and drops those click rows.

## [2.0.45] - 2026-12-27

headline: Ruins of Lordaeron lists its dungeon quests

### Fixed

- The Ruins of Lordaeron guide claims dungeon area 16611, so quests filed under that area appear as dungeon pickups. A Frightened Request stays Horde-only.

## [2.0.44] - 2026-12-27

headline: Dungeon guides show class steps only to that class

### Fixed

- A dungeon guide lists a class chain only for that class. A warrior does not see the Scarlet Monastery paladin steps, and a paladin does not see the warlock dreadsteed lead-in. Faction-only steps still follow the existing faction rules.

## [2.0.43] - 2026-12-27

headline: Dungeon guides list the class chains that finish inside

### Added

- Scarlet Monastery lists the Alliance paladin steps before finding Aeonas. Stratholme lists the paladin steps before Maleki the Pallid. Scholomance and Dire Maul list the warlock steps before Imp Delivery and the dreadsteed summon. The class guide lists those chains, including the cloak chain that stays outdoors.

## [2.0.42] - 2026-12-27

headline: Dungeon guides include class, key, and attunement steps

### Added

- Dungeon guides list the outdoor steps that unlock a dungeon objective, including class chains, the Onyxia attunement, and the Hydraxian lead-in. A dungeon step that is zoned outside the instance is claimed from the drop inside it.

## [2.0.41] - 2026-12-27

headline: Dungeon guide keeps its own quests

### Fixed

- With a dungeon guide open, accepting a quest that is not part of that guide no longer adds it to the Quest Pane. The pane still shows the guide's quests, including the outdoor lead-in chain.

## [2.0.40] - 2026-12-26

headline: Dungeon Share names the quest locally

### Changed

- After each dungeon quest is shared, JustLevel prints `Sharing` and that quest's clickable link in your chat frame. The line is local and is not sent to party, raid, or instance chat.

## [2.0.39] - 2026-12-26

headline: Objective complete announcements end with JustLevel

### Changed

- The default Objective format is `-objective- of -questlink- is complete (JustLevel)`. A saved copy of the previous default updates to that line unless the format was edited.

## [2.0.38] - 2026-12-26

headline: Quest announcements when an objective completes

### Added

- Quest Complete announcements also send a line when one quest objective becomes complete. The default Objective format is `-objective- of -questlink- is complete`, and Options can edit it. The same toggle, Party Chat or Print Message channel, and blank-format rule apply. Turning a quest in still uses the quest complete format.

## [2.0.37] - 2026-12-26

headline: Guide notes drop community and quest-page wording

### Changed

- Coldflame Saber and Wit's Edge notes say the weapon drops from the dungeon boss. Taldramir notes say the Alliance turn-in and the later staff steps are still unconfirmed.

## [2.0.36] - 2026-12-26

headline: Eluvi'tor notes drop the outside walkthrough line

### Changed

- Eluvi'tor guide notes no longer name an outside walkthrough. The steps, quest ids, and pins stay the same.

## [2.0.35] - 2026-12-26

headline: Dungeon guides finish each chain in one run

### Fixed

- Dungeon guides list the outdoor chain that unlocks each instance's quests, so one run can finish the dungeon steps.

## [2.0.34] - 2026-12-26

headline: The Drowned City recommends The Second Rebellion

### Fixed

- The Drowned City guide recommends The Second Rebellion, Bad Medicine, Kurzen's Mystery, Troll Witchery, and An Acquaintance in Southshore, then Take Two With Water and Magics of the Drowned City.

## [2.0.33] - 2026-12-26

headline: Dungeon Share skips quests the party already has

### Changed

- The dungeon Share button skips a held dungeon quest when the quest log shows every other party member already on it. Share stays party-only, shares one quest at a time with a 2 second wait, and still skips a quest for the rest of the session after a completed-quest or missing-prereq result.

## [2.0.32] - 2026-12-26

headline: Dungeon Share waits between quests

### Changed

- The dungeon Share button shares one held dungeon quest at a time, waits 2 seconds, then shares the next. A quest stays skipped for the rest of the session after the game reports that a party member has completed it or has not finished its prerequisites.

## [2.0.31] - 2026-12-26

headline: Dungeon Share uses the game quest share

### Changed

- The dungeon Share button shares each held dungeon quest with the party through the game's Share function. It no longer posts quest links to party chat.

## [2.0.30] - 2026-12-26

headline: Dungeon guides share party quests

### Added

- Dungeon guides show a Share button at the bottom of the quest pane while you are in a party. It posts that dungeon's quest links to party chat and leaves the rest of the quest log out.

## [2.0.29] - 2026-12-26

headline: Krol'dok Stronghold outdoor steps and Twilight Mementos

### Fixed

- Krol'dok Stronghold pins A Small Favor on the Twilight Thrall in Riverglades and No Soldier Left Behind on a Farholde Scout.
- Bring Me His Head stays recommended at Overlord Kilgar, including when the quest log shows the long objective sentence.
- After Bring Me His Head is turned in, the Krol'dok Stronghold guide auto-accepts Twilight Mementos.

## [2.0.28] - 2026-12-26

headline: Krol'dok Stronghold outdoor steps before Moulding

### Changed

- Outside Krol'dok Stronghold, the guide lists outdoor steps before the inside Krol'dok Moulding pickup.
- Key Ingredients notices 4 Thick Leather and 12 Iron Bars to gather before entering. The counts follow those items in the character's bags.

## [2.0.27] - 2026-12-26

headline: Mage melee swords Coldflame Saber and Wit's Edge

### Added

- Extra lists Coldflame Saber, the level 21 Mage sword. Decipher Scroll of the Saber with Comprehend Scroll, loot Blade of Silverlaine from Baron Silverlaine, then Imbue Blade.
- Extra lists Wit's Edge, the level 57 Mage sword. Decipher Scroll of Wit with Comprehend Scroll, loot Witchblade from Darkmaster Gandling, then Imbue Blade.
- Those scroll steps do not send the Mage to a librarian. Study and Bundle of Scrolls do not award either rare scroll.

## [2.0.26] - 2026-12-26

headline: Legendary guide for Taldramir, the Whispering Wood

### Added

- A Legendary folder lists Taldramir, the Whispering Wood, the healer staff for Druid, Priest, and Shaman.
- The guide starts with Twisted Bough of the World Tree from Nythus the Dreambound, then walks Saturated Power, the Stormrage Barrow Dens, Make a Deal, Delivering the News, the Prove Your Work letters, Undying Leaves, and the six ritual vessels. Steps after those vessels stay marked unconfirmed.

## [2.0.25] - 2026-12-26

headline: Transmogs guide for Quel'Shalla, the Perfect Darkness

### Added

- Transmogs lists Quel'Shalla, the Perfect Darkness, the Barrow Deeps warglaive from Sonya's Darkened Glaive.
- The guide loots the glaive from Sonya Darkhallow, walks Maerion Thaelemaches and Lorekeeper Lydros, then covers resurrecting Sonya, empowering the blade on Umbrinoth, and the turn-in.

## [2.0.24] - 2026-12-26

headline: Transmogs guide for Spectral Magister's Commission

### Added

- A Transmogs folder lists Spectral Magister's Commission, the Ghost Katana from Vindael's sword chain in Shen'dralas.
- The guide starts at the western Shen'dralar Pylon, walks Fragments of the Pylons through Meeting the Magister, then covers Phantasmal Problems, Spectral Iron Ore, and Tempered Expectations.

## [2.0.23] - 2026-12-25

headline: Fishing guide lists the Nat Pagle quest

### Added

- The Fishing guide for 225 to 300 lists Nat Pagle, Angler Extreme and each fish with its catch location.
- Clicking a fish location points the waypoint at that fish. The waypoint names the fish and the place, not the whole list.

## [2.0.22] - 2026-12-25

headline: Guide buy steps show vendor prices

### Changed

- Cooking, Fishing, and First Aid book steps name the vendor price. Expert Cookbook costs 1 gold from Shandrina or Wulan. Expert Fishing - The Bass and You and Expert First Aid - Under Wraps also cost 1 gold.
- Argent Dawn cauldron steps name the Arcane Quickener price of 50 silver. The Vitreous Focuser buy line is unchanged because that item has no listed vendor gold price.
- A guide buy price turns red when the character cannot afford it. Otherwise the price uses the gold or silver coin color.

## [2.0.21] - 2026-12-24

headline: Easy waypoint names the missing gather item

### Fixed

- The EasyFind waypoint for A Moon-Kissed Blade names the material still missing. It no longer prints a raw color code or lists items already in the bags.

## [2.0.20] - 2026-12-24

headline: Quest complete Format box shows the start of the line

### Fixed

- The Format box keeps the start of `completed -questlink- (JustLevel)` in view. It no longer scrolls to the far right and looks empty.

### Added

- **Test** in Quest Complete announcements prints the format with a random quest from your quest log.

## [2.0.19] - 2026-12-24

headline: Quest complete announcements can print in chat

### Added

- **Quest Complete announcements in** chooses Party Chat or Print Message. Print Message writes the format in your chat frame, so a turn-in can be checked without a group. Party Chat still sends only while you are in a party.

## [2.0.18] - 2026-12-24

headline: A blank saved party format starts with the default line

### Fixed

- A blank Party chat format saved from an earlier open is replaced with `completed -questlink- (JustLevel)`. Opening Options no longer stores that blank again unless the format is typed.

## [2.0.17] - 2026-12-24

headline: Party quest complete format starts with the default line

### Fixed

- The Party chat Format box starts with `completed -questlink- (JustLevel)`. An empty box from the first open is filled with that line again.

## [2.0.16] - 2026-12-24

headline: Collection and turn-in leave incomplete NPC quests closed

### Fixed

- Quest collection and turn-in no longer open an accepted quest that is still incomplete. Ready turn-ins still open, and offered quests can still be accepted.

## [2.0.15] - 2026-12-24

headline: Party chat can announce a completed quest

### Added

- Options can announce a completed quest in Party chat. The setting starts off. The default line is `completed -questlink- (JustLevel)`, and the format can be edited. A blank format sends nothing. Solo play and raids send nothing.

## [2.0.14] - 2026-12-24

headline: Multi-quest givers accept remaining offers before turn-in

### Fixed

- A quest giver with more than one quest no longer gets stuck when one of those quests is already accepted. Remaining offered pickups are accepted first, then ready quests turn in.

## [2.0.13] - 2026-12-23

headline: Opening the world map leaves Blizzard quest pins alone

### Fixed

- Opening the world map no longer throws a blocked SetPassThroughButtons error on Blizzard quest pins. Lockbox markers still show while the Lockpicking guide is open.

## [2.0.12] - 2026-12-23

headline: Targeting pane shortens shared creature prefixes

### Changed

- The targeting pane shortens a leading creature word when two or more visible rows share it. Satyr Horns shows X. Rogue and F. Satyr; a unique name stays full.

## [2.0.11] - 2026-12-23

headline: Collect targets name every drop creature

### Fixed

- Collect quests list every creature that drops the item on the targeting pane, including later Satyr Horns camps. Guide collect quests that only showed the turn-in now name those creatures while the items are still missing.

## [2.0.10] - 2026-12-23

headline: Moon-Kissed Blade card starts with the materials

### Changed

- A Moon-Kissed Blade lists each material as a plain objective line. The card no longer starts with "Gather these items:".

## [2.0.9] - 2026-12-23

headline: Moon-Kissed Blade lines match other objectives

### Changed

- A Moon-Kissed Blade lists each material as a plain line with the count in front. Only a finished material uses the completed color.

## [2.0.8] - 2026-12-23

headline: Old Fire-Eye includes Seeking the Kor Gem

### Changed

- The Old Fire-Eye guide lists Seeking the Kor Gem, with its pickup, objective, and turn-in, before A Moon-Kissed Blade can be turned in.

## [2.0.7] - 2026-12-23

headline: Moon-Kissed Blade lines show finished materials

### Changed

- Finished materials on the A Moon-Kissed Blade card turn the same green as other finished objective lines.

## [2.0.6] - 2026-12-23

headline: Moon-Kissed Blade card says Gather these items

### Changed

- The A Moon-Kissed Blade card starts with "Gather these items:".

## [2.0.5] - 2026-12-23

headline: Moon-Kissed Blade card shows the gather list

### Changed

- A Moon-Kissed Blade shows the gather list with the addon's middle-dot bullets. The pathing instruction stays off the quest card.
- The Deadmines guide lists only Whitestone Oak Lumber for A Moon-Kissed Blade. Shadowfang Keep lists only the Enchanted Silver Ingot.

## [2.0.4] - 2026-12-23

headline: Instance names in guide text open that guide

### Added

- Clicking a dungeon or raid name in guide text opens that instance guide in a new tab.

## [2.0.3] - 2026-12-23

headline: Moon-Kissed Blade lists each material

### Changed

- A Moon-Kissed Blade lists each material and where it comes from. The lumber line says the Trevan note needs to be in the bag.

## [2.0.2] - 2026-12-23

headline: Moon-Kissed Blade lists each material

### Changed

- A Moon-Kissed Blade lists each material and where it comes from. While that step is open, the guide paths to Seeking the Kor Gem, Shadowfang Keep, or the Deadmines for whatever is still missing.

## [2.0.1] - 2026-12-22

headline: Corpse loot is not a lockpicking node

### Fixed

- Looting a corpse or other world object no longer saves a lockpicking node or prints that a node was added. A new node is saved only when this rogue opens a lockbox.

## [2.0.0] - 2026-12-22

headline: Lockpicking, Krol'dok quests, Navigate, and dungeon Grab

### Added

- Rogues have a Lockpicking guide with the Rogue class guides. Profession and Lockpicking guides show a skill banner.
- While the Lockpicking guide is open, lockboxes show on the minimap and world map, colored by current skill. Hovering a pin shows the chest name.
- After loot a marker hides until the chest respawns. A lockbox found away from a known pin is saved, and practice-band titles suggest a character level.

### Fixed

- Dungeon and reputation guides take the nearest step you can do now. The Krol'dok guide lists the unlock chain and that faction's dungeon quests.
- Skipping a quest on the other guides uses the same Skipped quests list as Leveling.
- Navigate works on unaccepted quests, including Krol'dok Moulding. Right-clicking another Quest Pane quest switches the context menu.
- Flight-master and item tooltips stay up while hovered. Grab accepts pickups the open dungeon guide lists.

## [1.1.127] - 2026-12-22

headline: Dungeon guide Grab follows the listed quests

### Fixed

- Grab accepts a pickup the open dungeon guide lists, including Scraps of Knowledge when that lead-in sits outside the leveling window. Avoid filters still skip auto-accept, Accept stays available, and leveling still uses the level window and the instance checkbox.

## [1.1.126] - 2026-12-22

headline: Dungeon guide quests auto-accept

### Fixed

- Grab accepts a dungeon guide pickup such as Scraps of Knowledge when you talk to the giver, even if that instance is unchecked. Level and avoid filters still skip auto-accept, and Accept stays available. Leveling still waits for the instance checkbox.

## [1.1.125] - 2026-12-22

headline: Navigate works for Krol'dok Moulding

### Fixed

- Navigate on Krol'dok Moulding walks to the Krol'dok Stronghold entrance. The quest starts from a drop inside, and that drop has no map pin.

## [1.1.124] - 2026-12-22

headline: Navigate works for quests you have not accepted

### Fixed

- Navigate on a quest that is not in the quest log walks to that quest's pickup location.

## [1.1.123] - 2026-12-22

headline: Quest Pane right-click switches to another quest

### Fixed

- Right-clicking a different quest on the Quest Pane switches the context menu to that quest. A left-click away first is no longer needed.

## [1.1.122] - 2026-12-22

headline: Krol'dok lists Curios of Curiosity and Key Ingredients

### Fixed

- The Krol'dok Stronghold guide lists Saving Sunnyglade with the Curios of Curiosity chain, and shows Curios of Curiosity once that chain is done. Key Ingredients stays on the guide after Krol'dok Moulding.

## [1.1.121] - 2026-12-22

headline: Krol'dok Stronghold lists its dungeon quests

### Fixed

- The Krol'dok Stronghold guide lists the Riverglades chain that unlocks the dungeon quests, then the dungeon pickups for that faction. It no longer stops at the entrance when those quests are still locked.

## [1.1.120] - 2026-12-21

headline: Lockpicking guide levels follow area mobs

### Changed

- Lockpicking practice-band titles show a suggested character level from the mobs around those boxes, not the skill-cap level for that band. Angor Fortress shows about 38 for the Shadowforge dwarves there.

## [1.1.119] - 2026-12-21

headline: Flight and item tooltips stay while hovered

### Fixed

- Hovering a flight-master location or an item keeps that tooltip up while the cursor stays there. The Lockpicking world-map refresh no longer hides GameTooltip unless a lockbox pin owns it.

## [1.1.118] - 2026-12-21

headline: Built-in Zoram shore lockbox finds

### Added

- Ten shore Waterlogged Footlockers found on Zoram Strand are built-in lockbox pins. Every rogue sees them while the Lockpicking guide is open.

## [1.1.117] - 2026-12-21

headline: World map lockbox hover names

### Added

- Hovering a lockbox pin on the world map shows that chest's name. If the name cannot be read, the pin shows Lockbox.

## [1.1.116] - 2026-12-21

headline: Lockpicking bar, guide, and markers follow a skill-up

### Fixed

- The Lockpicking skill bar and the Lockpicking guide refresh when Lockpicking goes up, including when it reaches 150. Standing still at a lock no longer leaves the bar and the guide on the previous skill.
- Shore Waterlogged Footlocker markers turn grey at Lockpicking 150. A lockbox at or above its grey skill paints grey.
- Lockbox markers stay on the map while the Lockpicking guide is open, including after the guide moves past the lockpicking steps.

## [1.1.115] - 2026-12-21

headline: Footlocker respawn try at 8 minutes

### Changed

- Waterlogged, Battered, and Dented Footlockers hide for 8 minutes after loot, as a try. Practice Lockbox and Buccaneer's Strongbox stay at 10 seconds. The marker still returns 15 seconds before a footlocker respawn.

## [1.1.114] - 2026-12-21

headline: Chat says when a new lockpicking node is saved

### Added

- When this rogue finds and saves a new lockpicking node, chat says that a new lockpicking node was added. Updating or re-seeing a node that is already saved does not print that line.

## [1.1.113] - 2026-12-20

headline: Lockpicking colors, smaller world map icons, and skill bar fade

### Changed

- Shore Waterlogged Footlocker markers use orange 70–94, yellow 95–119, green 120–149, and grey at 150. Below 70 stays red. Other lockboxes use those same band widths unless that chest has its own published bands.
- World map lockbox icons are about 30% smaller. Minimap lockbox icons stay the same size.
- The Lockpicking skill banner fill is solid at the top and fades to transparent at the bottom.

## [1.1.112] - 2026-12-20

headline: Shorter Gazette notes since 1.1.90

### Changed

- The pending Addon Gazette story still describes the final behavior since 1.1.90. Each line is at most two sentences.

## [1.1.111] - 2026-12-20

headline: Lockbox markers keep each chest's lock

### Fixed

- Lockbox markers keep each chest's lock. A shore Waterlogged Footlocker opens at 70, and the deeper chest opens at 110. Battered Footlockers in the Wetlands, Hillsbrad, and Stonetalon open at 110. A tooltip that says Lockpicking 1 does not recolor a chest whose lock is higher. At skill 100, a lock 70 footlocker stays yellow.

## [1.1.110] - 2026-12-20

headline: Lockbox markers use each chest's lock and hide after loot

### Fixed

- Lockbox markers use this rogue's current Lockpicking skill and that chest's lock. A shore Waterlogged Footlocker opens at 70. The deeper chest opens at 110. The skill cap does not color the marker. When the tooltip reports the lock, the marker uses that lock.
- Interacting with or looting a lockbox whose location is not already a known spawn saves that location on this character. A tooltip name that cannot be read does not block the save. The saved find is drawn even when the chest id and lock cannot be read.
- After this rogue loots a lockbox, that marker hides on the minimap and the world map, including when the pin is more than 12 yards from the chest and the chest was not hovered. A Waterlogged Footlocker pays a little copper; that copper, or the loot window closing, is the chest being emptied. Copper from something else does not hide a marker.
- Lockbox markers show on the open Forever world map while the Lockpicking guide is open, including a parent map such as the continent.
- A secret lockbox tooltip name stays unreadable. Lockbox tracking does not index or compare that name, so the Lockpicking guide can finish drawing.

## [1.1.109] - 2026-12-20

headline: Lockpicking lists the next steps and zone banners

### Fixed

- The Lockpicking guide lists the next steps and the zone banners, the same way the other guides do. A secret lockbox tooltip or a lockpicking band id no longer stops that list from painting.

## [1.1.108] - 2026-12-20

headline: Lockpicking, skill banners, and closer guide steps

### Added

- Rogues have a Lockpicking guide, listed with the Rogue class guides. No Forever quest teaches Pick Lock; the guide starts at the class trainer, then walks the level 16 lockpicking class quest for that faction, then the practice locks for each skill band through 300. It reads this rogue's Lockpicking skill, and the trainer step leaves once Pick Lock is learned. Starter lockboxes run until 80-100, then the Waterlogged Footlockers on Zoram Strand through 150. The Zoram Strand step reads: Waterlogged Footlockers on the strand. Shore chests open at 70–80, deeper ones at 110. Mobs here average 18–22. Stay until 150. A rogue already on the strand stays there instead of traveling to the starter locks.
- While the Lockpicking guide is open, lockboxes show as outlined circles on the minimap and the world map, including a parent map such as the continent. Colors follow this rogue's skill: red when the lock is too high, orange for a 100% skill-up, then yellow, green, and grey as the lock falls behind. Pins come from QuestieDB and stay on the ground as the rogue walks. After this rogue loots a lockbox, that marker hides. Practice Lockbox and Buccaneer's Strongbox use a 10 second respawn. The Waterlogged, Battered, and Dented Footlockers use 5 minutes. The marker returns 2 seconds before a 10 second chest and 15 seconds before a 5 minute chest. A lockbox this rogue loots away from a known pin is saved on that character and drawn with the same markers. Closing the guide clears the markers.
- Every profession guide and the Lockpicking guide show a banner at the top with the current skill and max, such as 96 / 150. A skill that is not learned says Not learned. The banner uses the crafting page rank bar. The fill grows with current skill and stays empty after the marker. The Lockpicking bar uses the same yellow as the rogue energy bar. Profession bars keep the crafting fill texture.

### Fixed

- A dungeon guide lists outdoor steps you can do now by travel distance. A nearby dungeon quest is taken before a farther lead-in turn-in, so the Uldaman card collects Solution to Doom while you are beside the chest instead of sending you to hand in Murdaloc first. A held quest item is still used first, and the entrance still follows the outdoor steps. The Uldaman guide picks up Badlands Reagent Run while that quest is still open, including after it has fallen out of the level window. Uldaman Reagent Run waits until Badlands Reagent Run is turned in, unless it is already in the log.
- Reputation guides list the steps you can do now by travel distance. A ready turn-in beside you comes before a farther pickup, and a nearby pickup comes before a farther one. A step that still waits on an earlier one follows. The Argent Dawn Commission stays first.
- Skipping a quest on a dungeon, class, profession, Lockpicking, key, attunement, reputation, or Extra guide puts that quest in the same Skipped quests list at the bottom of the pane as Leveling. Click the row to unskip. Leveling still lists only the skips from the zone you are in.

## [1.1.107] - 2026-12-20

headline: Lockbox markers follow the chest respawn

### Changed

- After this rogue loots a lockbox, that marker hides on the minimap and the world map. Practice Lockbox and Buccaneer's Strongbox use a 10 second respawn. The Waterlogged, Battered, and Dented Footlockers use 5 minutes. The dot returns 2 seconds before a 10 second chest and 15 seconds before a 5 minute chest. Those lead times are JustLevel's. Skill colors and outlined circles stay. The markers still appear only while the Lockpicking guide is open.
- A lockbox this rogue loots away from a known pin is saved on that character and drawn with the same markers.

## [1.1.106] - 2026-12-20

headline: Lockpicking markers show on the world map

### Fixed

- Lockbox markers show on the open world map, including a parent map such as the continent. Each marker is an outlined circle. They still come from QuestieDB and still appear only while the Lockpicking guide is open.

## [1.1.105] - 2026-12-20

headline: Lockpicking markers stay on the ground

### Fixed

- Lockbox markers are circles, stay on the ground as the rogue walks, and show on the world map as well as the minimap. They still come from QuestieDB and still appear only while the Lockpicking guide is open.

## [1.1.104] - 2026-12-20

headline: Lockpicking draws skill-colored minimap dots

### Added

- While the Lockpicking guide is open, lockboxes show as minimap dots colored by this rogue's skill: red when the lock is too high, orange for a 100% skill-up, then yellow, green, and grey as the lock falls behind. Pins come from QuestieDB, so the dots show with QuestieDB alone. Closing the guide clears the dots.

### Changed

- Lockpicking no longer asks Questie to track those lockboxes. The old yellow map icons needed Questie; the minimap dots replace that tracking.

## [1.1.103] - 2026-12-20

headline: Zoram Strand lockpicking step is shorter

### Changed

- The Zoram Strand Lockpicking step now reads: Waterlogged Footlockers on the strand. Shore chests open at 70–80, deeper ones at 110. Mobs here average 18–22. Stay until 150.

## [1.1.102] - 2026-12-20

headline: Lockpicking tracks Zoram Strand footlockers

### Changed

- The Lockpicking guide trains on the faction starter lockboxes until 80-100, then sends rogues to the Waterlogged Footlockers on Zoram Strand through 150. Shore footlockers open at 70 to 80, deeper underwater chests need 110, and a rogue already on the strand stays there instead of traveling to the starter locks.
- While the Lockpicking guide is open, Questie tracks those lockboxes with larger icons in the rogue energy yellow.

## [1.1.101] - 2026-12-20

headline: Lockpicking bar matches the energy yellow

### Fixed

- The Lockpicking skill bar uses the same yellow as the rogue energy bar under the player health. Profession bars keep the crafting fill texture.

## [1.1.100] - 2026-12-20

headline: Skill bars empty past the current rank

### Fixed

- Profession skill bars fill to the current skill and stay empty after the marker, the same way the crafting page rank bar does.
- The Lockpicking skill bar uses a flat rogue yellow fill. Profession bars keep the crafting fill texture.

## [1.1.99] - 2026-12-20

headline: Other guides keep Unskip after a skip

### Fixed

- Skipping a quest on a dungeon, class, profession, Lockpicking, key, attunement, reputation, or Extra guide puts that quest in the same Skipped quests list at the bottom of the pane as Leveling. Click the row to unskip. Leveling still lists only the skips from the zone you are in.

## [1.1.98] - 2026-12-20

headline: Lockpicking sits with the Rogue class guides

### Changed

- The Lockpicking guide is listed with the Rogue class guides. It stays rogue-only and keeps its steps, skill banner, and lock quests.

## [1.1.97] - 2026-12-20

headline: Skill banners use the crafting rank bar

### Changed

- The profession and Lockpicking skill banners use the crafting page rank bar: the skill bar background, profession fill, mask, and frame. The fill grows with current skill against the max.

## [1.1.96] - 2026-12-20

headline: Skill banners use the professions window bar

### Changed

- The profession and Lockpicking skill banners use the professions window rank bar art. The fill grows with current skill against the max, and the bar still reads current / max.

## [1.1.95] - 2026-12-20

headline: Profession and Lockpicking guides show current skill

### Added

- Every profession guide and the Lockpicking guide show a banner at the top with the current skill and max, such as 96 / 150. A skill that is not learned says Not learned.

## [1.1.94] - 2026-12-20

headline: Lockpicking guide follows the rogue's skill

### Fixed

- The Lockpicking guide reads this rogue's Lockpicking skill. A skill of 96 suggests the Waterlogged Footlockers for that band, and the trainer step leaves once Pick Lock is learned.

## [1.1.93] - 2026-12-20

headline: Rogues get a Lockpicking guide

### Added

- Rogues have a Lockpicking guide. No Forever quest teaches Pick Lock; the guide starts at the class trainer, then walks the level 16 lockpicking class quest for that faction, then the practice locks for each skill band through 300.

## [1.1.92] - 2026-12-20

headline: Uldaman starts with Badlands Reagent Run

### Fixed

- The Uldaman guide picks up Badlands Reagent Run while that quest is still open, including after it has fallen out of the level window. Uldaman Reagent Run waits until Badlands Reagent Run is turned in, unless it is already in the log. Outdoor steps you can do now stay nearest first.

## [1.1.91] - 2026-12-20

headline: Dungeon guides take the nearest outdoor step

### Fixed

- A dungeon guide lists outdoor steps you can do now by travel distance. A nearby dungeon quest is taken before a farther lead-in turn-in, so the Uldaman card collects Solution to Doom while you are beside the chest instead of sending you to hand in Murdaloc first. A held quest item is still used first, and the entrance still follows the outdoor steps.
- Reputation guides list the steps you can do now by travel distance. A ready turn-in beside you comes before a farther pickup, and a nearby pickup comes before a farther one. A step that still waits on an earlier one follows. The Argent Dawn Commission stays first.

## [1.1.90] - 2026-12-20

headline: Reputation guides set Show as Experience Bar

### Added

- Opening a reputation guide sets Show as Experience Bar to that guide's faction, the same watch the Reputation window uses. Switching from one reputation guide to another updates the bar. Other guides leave the bar as it is. A faction this character cannot show stays off the bar.

## [1.1.89] - 2026-12-20

headline: Argent Dawn reputation and Naxxramas attunement

### Added

- Reputations now includes Argent Dawn. Take the Commission, finish the unique Plaguelands quests, then hand in Scourgestones, cauldron samples, and Healthy Dragon Scales. Those repeatable turn-ins wait until the unique quests that are open now are done.
- Attunements now includes Naxxramas. The Dread Citadel - Naxxramas attunes at Honored, Revered, or Exalted with the Argent Dawn. Forever's Honored text asks for 5 Arcane Crystals, 2 Nexus Crystals, 1 Righteous Orb, and 60 gold.

## [1.1.88] - 2026-12-20

headline: Hydraxian Waterlords reputation guide

### Added

- The Reputations folder has a Hydraxian Waterlords card. It picks up Poisoned Water and Stormers and Rumblers together, finishes the Silithus kills and the Plaguelands bracers, then turns those in. The early turn-ins pay no Waterlords standing, and the Silithus kills stop one point short of Honored, so the card keeps those kills ahead of the trip back. Eye of the Emberseer, The Molten Core, Agent of Hydraxis, Hands of the Enemy, and A Hero's Reward follow. A Hero's Reward is the turn-in that pays 200 Waterlords standing.

## [1.1.87] - 2026-12-20

headline: Reputation guides for seven Forever factions

### Added

- The guide list has a Reputations folder after Attunements. It holds Guardians of Hyjal, Brotherhood of the Horse, Timbermaw Hold, Shen'dralar, Magram Clan, Gelkis Clan, and Nightclaw Druids. Each card walks the quests that earn that standing: open quests are picked up and finished before the turn-ins, and a repeatable hand-in waits until the unique quests that are open now are done.

## [1.1.86] - 2026-12-20

headline: Targets Items rows use the quest item

### Fixed

- A click on an Items row in the Targets window uses that quest item the same way as the item button beside the leveling pane. The item button stays. Shift-click still inserts the item link while chat is open.

## [1.1.85] - 2026-12-20

headline: Boat and zeppelin guides board at the Forever docks

### Fixed

- Guide boat and zeppelin steps now point at the Forever boarding docks. The Auberdine boat to Menethil Harbor boards at Darkshore 32.3, 44.1, and the Menethil boat boards at Wetlands 4.5, 56.7. Every guide reads that shared dock table, including the other boat, ferry, and zeppelin docks that had been sitting on the nearby flight masters.

## [1.1.84] - 2026-12-20

headline: Dungeon guides mark the next flight on the taxi map

### Fixed

- A dungeon guide that lists a flight now draws the where-to-fly-next circle on the flight screen. The Fly-to row is pinned at the roost you leave from, so the map used to treat that roost as the destination and skip the hop. The circle now marks the landing, the same way an outdoor quest pin already does.

## [1.1.83] - 2026-12-20

headline: Debug can show the Quest Pane version

### Added

- Options → Debug has **Show version on Quest Pane**. It starts off. When it is on, the TOC version, such as `1.1.83`, is drawn in the bottom left of the Quest Pane so a screenshot can include it. When it is off, that corner stays empty. The choice is saved.

## [1.1.82] - 2026-12-20

headline: Scarlet Monastery still lists Mograine with Whitemane

### Fixed

- The Scarlet Monastery guide still listed Scarlet Commander Mograine as his own kill after In the Name of the Light used Forever's count-first slain lines. Questie stores those cathedral bosses with no map pin, so the nearby-kill merge never saw them as one room. Mograine stays on the Whitemane card, and that shared step stays until both cathedral bosses are dead.

## [1.1.81] - 2026-12-20

headline: Scarlet Monastery lists Mograine with Whitemane

### Fixed

- The Scarlet Monastery guide keeps Scarlet Commander Mograine on the same kill step as High Inquisitor Whitemane. The extra Mograine-only step is gone. In the Name of the Light still lists Mograine, and the shared step stays until both cathedral bosses are dead.

## [1.1.80] - 2026-12-20

headline: Settings and dumps say max run speed

### Changed

- Options Debug and the debug dumps list the player's maximum reachable ground speed as max run speed, such as `Max run speed: 200% Mount`, `Max run speed: 140% Travel Form`, or `Max run speed: 130% Cat Form, Feral Swiftness`.

## [1.1.79] - 2026-12-20

headline: Settings Debug shows max run speed

### Added

- Options → Debug lists the player's maximum reachable ground speed even when Recalculation timing is off. The line is the same one the debug dumps use, such as `Speed: 200% Mount`, `Speed: 140% Travel Form`, or `Speed: 130% Cat Form, Feral Swiftness`.

## [1.1.78] - 2026-12-20

headline: Mob tooltips put the drop chance on Blizzard's line

### Fixed

- When Questie is not loaded, a mob tooltip adds the drop chance to the end of Blizzard's existing quest item line. The check mark, complete color, and grey fade stay on that line. The quest title and item progress are not repeated. If the chance cannot be written onto Blizzard's line, that matching line is hidden and the objective is shown once.

## [1.1.77] - 2026-12-20

headline: Debug dumps show max run speed

### Added

- Recalculation, route, and Trace debug dumps list the player's maximum reachable ground speed as a paper-doll percent and the modifier that produces it. A level 60 character with Riding 150 reads `Speed: 200% Mount`. A level 39 druid with Travel Form reads `Speed: 140% Travel Form`. Each dump still starts with the TOC version.

### Changed

- Walk prices include Cat Form with Feral Swiftness through level 39. Rank 1 prices 8.05 yards per second and rank 2 prices 9.1, and only when Cat Form is trained. Travel Form stays the faster druid price once it is trained. A level 40 druid with a form but no riding stays at run speed.

## [1.1.76] - 2026-12-20

headline: Quest drop chances show without Questie

### Added

- When Questie is not loaded, a mob tooltip lists the logged quest items that mob drops, and an item tooltip lists the mobs that drop that quest item. A known rate appears as Questie's grey `[N%]`. An unknown rate leaves the name without a percent. QuestieDB supplies the drop lists and the correction, cmangos, and Wowhead rates. A loaded Questie keeps its own lines.

## [1.1.75] - 2026-12-20

headline: Shift-click links quests you have not accepted

### Fixed

- Shift-click a Talk to or Turn in card while chat is open inserts a quest link built from the quest id when that quest is not in the log. The card's quest name and level go on that link. A held quest still uses the quest log link. A closed chat box leaves the usual click.

## [1.1.74] - 2026-12-19

headline: Shift-click links quests and items in chat

### Added

- Shift-click a quest on the quest pane while chat is open inserts that quest's link. Shift-click an item on the Targets pane inserts the item link. Shift-click a mob or NPC types the name, because those cannot be linked. A closed chat box leaves the usual click in place.

## [1.1.73] - 2026-12-19

headline: JustLevel lists under Quests

### Changed

- The addon list groups JustLevel under Quests. Locale headers match Questie's Quests translations, so a French client shows Quêtes with the same group.

## [1.1.72] - 2026-12-19

headline: Walk prices use the fastest speed the character can reach

### Changed

- Route walks are priced at the player's maximum ground speed, including while standing still. Live `GetUnitSpeed` is not used, so a stopped character is no longer scored at 7 yards per second when they can move faster.
- From level 40, Riding skill 75 prices a level 40 mount at 11.2 yards per second, and Riding skill 150 prices a level 60 mount at 14. At level 39 and below, a trained Aspect of the Cheetah prices 9.1, and a trained Travel Form or Ghost Wolf prices 9.8. A paladin with Pursuit of Justice prices 7.56 at rank 1 and 8.05 at rank 2, unless a mount is already the faster speed, because that talent does not stack with other movement speed effects. Otherwise the walk stays at the 7 yard run.

## [1.1.71] - 2026-12-19

headline: JustLevel quest automation stays in charge of Questie

### Changed

- Loading JustLevel turns off Questie's Auto Accept Quests and Auto Complete Quests so JustLevel's Grab and Complete settings and extra logic decide accepts and turn-ins. Other Questie settings stay as they were. EasyFind, EasyFind_GPS, Shortest Path Forever, PathLab, ZugZugGo, and WaypointUI have no matching quest automation to turn off.

## [1.1.70] - 2026-12-19

headline: Cozy Sleeping Bag skips optional Rekindle

### Changed

- The Cozy Sleeping Bag guide lists the note, Stepping Stones, Scramble, Wet Job, Eagle's Fist, and This Must Be the Place. Optional Rekindle is not a guide step, even when it is in the quest log, so the route does not return to the Stonetalon camp for that fire.

## [1.1.69] - 2026-12-19

headline: Wet Job sends a Hillsbrad player to Loch Modan

### Fixed

- A Horde player in Hillsbrad on Wet Job is sent toward the Loch Modan turn-in. The list does not lead with Fly to Undercity, Zeppelin to Orgrimmar, and Fly to Sun Rock Retreat for the Stonetalon camp.
- Optional Rekindle stays on the Cozy Sleeping Bag list after the current chain turn-in once Wet Job is underway.
- Finishing a quest drops rides that belonged to that pin, so leftover Stonetalon flights do not stay in front of Wet Job.

## [1.1.68] - 2026-12-19

headline: Finished quest objectives leave with the card

### Fixed

- Completing a multi-objective quest such as Rekindle drops that card and its objective lines. Finished lines such as 1/1 Simple Wood and 1/1 Flint and Tinder no longer stay on the next zone card.

## [1.1.67] - 2026-12-19

headline: Guide lists show the zone name when the next step leaves

### Added

- The quest and guide list puts a zone card in front of the first step that takes you to another zone, with the zone name in large letters. Later steps that stay in that zone do not repeat the card. A Horde Cozy Sleeping Bag trip through Hillsbrad, Undercity, and Stonetalon names each new zone as the rides land.
- Entering that zone flashes the zone card and fades it away with the same animation a finished quest uses.

## [1.1.66] - 2026-12-19

headline: Guide rides drop after landing and list every remaining hop

### Fixed

- A finished ride no longer stays on the guide after landing. Arriving in Undercity drops Fly to Undercity.
- A trip that needs more than one ride lists each remaining flight, boat, or zeppelin in order, named by where that ride lands.
- A Horde player in Undercity heading to Stonetalon sees Zeppelin to Orgrimmar, then Fly to Sun Rock Retreat.

## [1.1.64] - 2026-12-19

headline: Boat and zeppelin cards use their own color

### Changed

- Boat and zeppelin guide cards paint teal, the same way the fly hop card paints gold on navy. Fly card colors are unchanged.

## [1.1.63] - 2026-12-19

headline: Guides suggest a flight or boat for long trips

### Fixed

- Every guide puts a flight or boat step in front of a far pin when that ride beats the walk. A Horde player in Hillsbrad on the Cozy Sleeping Bag sees Fly to Grom'gol before the Westfall turn-in, and a continent hop names the dock.

## [1.1.62] - 2026-12-19

headline: Rescue quests list the mobs that drop the keys

### Fixed

- The Rescue lists Jailor Eston and Jailor Marlgen on Targets while Dull Iron Key and Burnished Gold Key are still needed. The same collect shows other hidden key drops, including Saving Sharpbeak and Goblin Sponsorship. Keys stay off Target Pane Items.

## [1.1.61] - 2026-12-19

headline: Profession guides use the nearest needed trainer

### Fixed

- Profession guides pick the nearest trainer, book, or quest that can teach the rank the current skill needs. A Stormwind player stays with the city trainer instead of walking to Goldshire, and Expert still stays off later Artisan-only pins.

## [1.1.60] - 2026-12-18

headline: Target Pane Items lists quest tools only

### Fixed

- Target Pane Items lists usable quest tools (Empty Sampling Tube, Digging Claw, Ghost Magnets crate) and omits collect objectives that already appear under Targets (Cliffspring River Sample, Ghost-o-plasm, Silithid Eggs, kodo hides).

## [1.1.59] - 2026-12-18

headline: Profession Artisan trainers no longer steal Expert

### Fixed

- Artisan-only profession trainers (Blacksmithing Brikk, Enchanting Annora, Engineering Buzzek/Kaylaena, Leatherworking Drakk/Hahrana, Tailoring Timothy/Daryl) use `only=300` so Expert (past 150) stays on faction Expert trainers instead of the nearest Artisan pin.

## [1.1.58] - 2026-12-18

headline: Horde Alchemy Expert trainer

### Fixed

- Horde Alchemy Expert (past 150) routes to Doctor Herbert Halsey in the Undercity Apothecarium instead of Artisan trainers that only teach 225–300.

## [1.1.57] - 2026-12-17

headline: Ghost Magnets crate under Target Pane Items

### Fixed

- List Unique quest-use tools (Crate of Ghost Magnets, Digging Claw, Binding choker) under Target Pane Items whenever the Quest Pane use button has a live `step.item`, even when Forever reports bag count 0 and the special-item API is quiet.
- Digging Claw #359 only marked `held` when GetQuestLogSpecialItemInfo returned a texture; Questie spell/source stamps without that API signal still floated the use button while Items stayed empty.

## [1.1.56] - 2026-12-17

headline: Reliable clear of EasyFind Blizzard waypoint

### Fixed

- **Clear Blizzard waypoint after EasyFind** now clears after EasyFind_GPS's TrackStep places the pin (routeStarted fires first), drops a place still waiting for the world map to close, disowns EasyFind's pin before clear so MapSearch does not ClearAll, and re-clears on `USER_WAYPOINT_UPDATED` while JustLevel is leading the route.

## [1.1.55] - 2026-12-17

headline: Interactable gather objects on leveling routes

### Fixed

- Leveling routes place waypoints for interactable gather objects (chests, crates, corpses, campfires) the same way as kill/collect stops — including Forever object drop hashes and held click objectives.
- Highway Robbery Extinguished Campfire pickup and No Honor Among Thieves pouch/cache/rowboat use Forever community coords when Questie has no object spawns.

## [1.1.54] - 2026-12-17

headline: Clear EasyFind Blizzard waypoint option

### Added

- Options → Pathing: **Clear Blizzard waypoint after EasyFind** (off by default). When EasyFind is loaded, clear Blizzard's map pin after EasyFind places it so the objective under that pin stays visible. EasyFind's route and GPS beacon are unchanged. Hidden when EasyFind is not loaded.

## [1.1.53] - 2026-12-17

headline: Clear stuck last objective after quest complete

### Fixed

- Finish and drop the last kill/item card when every objective is done, even if Ready for turn-in lags one tick (Cleansing of the Infected stuck at 19/20).
- Slide cards that were marked done before Ready for turn-in, and finish stuck objective rows after the quest is already turned in.

## [1.1.52] - 2026-12-16

headline: Digging Claw icon under Target Pane Items

### Fixed

- Populate Digging Claw under Target Pane Items when Forever leaves bag count at 0 and only exposes a special-item texture (no parseable link).
- Skip a zero `C_Item.GetItemIconByID` file id so Digging Claw's Items row icon is not a blank square.

## [1.1.51] - 2026-12-16

headline: Patch notes in Addon Gazette

### Added

- Share player-facing patch notes through Addon Gazette API v1.1 (optional; JustLevel still loads without Gazette).
- Show Digging Claw under Target Pane Items when Egg Hunt lists it as a usable special item.

### Fixed

- Silithid Mound Egg Hunt rows no longer leave the Targets pane empty when Digging Claw is the only usable item.

[unreleased]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.28]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.27]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.26]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.25]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.24]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.23]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.22]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.21]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.20]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.19]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.18]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.17]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.16]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.15]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.14]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.13]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.12]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.11]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.10]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.9]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.8]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.7]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.6]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.5]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.4]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.3]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.2]: https://github.com/TyThompson/JustLevel/compare/2-0-1-release...HEAD
[2.0.1]: https://github.com/TyThompson/JustLevel/compare/2-0-0-release...2-0-1-release
[2.0.0]: https://github.com/TyThompson/JustLevel/releases/tag/2-0-0-release
[1.1.90]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-90-release
[1.1.75]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-75-release
[1.1.74]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-74-release
[1.1.73]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-73-release
[1.1.72]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-72-release
[1.1.71]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-71-release
[1.1.70]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-70-release
[1.1.69]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-69-release
[1.1.68]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-68-release
[1.1.67]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-67-release
[1.1.66]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-66-release
[1.1.64]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-64-release
[1.1.63]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-63-release
[1.1.62]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-62-release
[1.1.61]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-61-release
[1.1.60]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-60-release
[1.1.59]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-59-release
[1.1.58]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-58-release
[1.1.57]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-57-release
[1.1.56]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-56-release
[1.1.55]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-55-release
[1.1.54]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-54-release
[1.1.53]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-53-release
[1.1.52]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-52-release
[1.1.51]: https://github.com/TyThompson/JustLevel/releases/tag/1-1-51-release

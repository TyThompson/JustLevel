-- Addon Gazette generated provider v1.1 / SHA256 19cb33aa67e899eda9371f6b881c35af2c6cb99708cc6f5894eb44b1abbde0cd
local profile = {
    ["title"] = "JustLevel",
    ["category"] = "quests",
    ["description"] = "Leveling path for WoW Forever: dynamic XP/hour plus dungeon, class, key, reputation, and profession guides.",
    ["logo"] = "JustLevel.tga",
    ["author"] = "Ty",
    ["locale"] = "enUS",
}
local releases = {
    {
        ["changes"] = {
            {
                ["text"] = "Exp / Travel Time and Travel Time Saver fold in-log kills on the same creature into one stop. A closer ready turn-in may come before the remaining farm; unready turn-ins and farther ready ones wait until every overlapping count on that mob is done.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Before a shared kill camp, acceptable pickups that missed the sixteen closest givers or the weave cap can be inserted so both quests are in the log before you farm.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Targets shows the unfinished line while any camp on that mob is still short.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Scoring the leveling route no longer errors when leftover shared-mob pickups are gathered so both quests are in the log before you farm.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "When TomTom is loaded, JustLevel places a TomTom waypoint on the current route step and keeps it there until that step changes. Options → Pathing can turn that waypoint off.",
                ["type"] = "added",
            },
            {
                ["text"] = "Options warns that EasyFind and Shortest Path Forever conflict only when both addons are loaded and both guides are on. A missing or unloaded Shortest Path Forever no longer shows that warning.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2027-01-02",
        ["headline"] = "Shared mob kills one trip",
        ["id"] = 2000115,
        ["version"] = "2.0.115",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Options puts an info button beside each setting that used to print a description under the control. Hover the button for a short note on what that option does.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Options line up section headers, labels, checkboxes, info buttons, and fields so matching rows share the same left edges.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2027-01-01",
        ["headline"] = "Options line up settings and hover notes",
        ["id"] = 2000110,
        ["version"] = "2.0.110",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Options adds Share party quests automatically, and it starts off. Quest menu Share and the dungeon Share button still share when you click them.",
                ["type"] = "changed",
            },
            {
                ["text"] = "When that option is on, Leveling shares a pushable quest only outside an instance, only when you are within 50 yards of its current objective or turn-in, and only if a grouped member who lacks the quest is within 10 yards. A missing pin does not share.",
                ["type"] = "changed",
            },
            {
                ["text"] = "When that option is on, an open dungeon guide still shares only that guide's own quests, including inside that instance.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Guide tabs redraw faster on steps with many spawns. JustLevel reuses world positions and guide links, then finds the nearest spawn in one pass.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Quest Turn In shades the Blizzard experience bar with the known turn-in XP of quests you already have from that guide, the same way class, dungeon, and Extra guides do. If those turn-ins would level you, the shade runs to the end of the bar and a label to the right shows the landing level and percent, such as +50% of level 22.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Route Strategy options hint shortens the Nearest objective sentence so it only says it takes the closest stop.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2027-01-01",
        ["headline"] = "Party quest share starts off",
        ["id"] = 2000108,
        ["version"] = "2.0.108",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Targets reads kill and collect counts from the quest log. A creature or item that does not match a quest-log line stays without a count.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "On Leveling, party share offers a pushable quest only outside an instance and only when you are standing within 50 yards of that quest's current objective or its turn-in. An open dungeon guide shares only that guide's own quests, including while the party is inside that instance.",
                ["type"] = "changed",
            },
            {
                ["text"] = "The leftover quest item button beside the leveling pane is gone. Click an Items row in the Targets window to use that quest item; Targets stays up while a live quest-use item exists, including a starter item with no pin.",
                ["type"] = "removed",
            },
            {
                ["text"] = "Quest objective ticks redraw only the cards whose counts changed. Watch, criteria, and unit quest-log events do not rebuild the pane; a kill still updates on the next quest-log update or the next-frame catch-up.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Standing at an unlearned flight master recommends that flight path. A nearby collect inside the 150-yard camp no longer stays in front of it.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Completing Strange Alliance or Gelkis Alliance skips Brutal Politics, Magram Alliance, and the later Magram quests. Completing Brutal Politics or Magram Alliance skips the Gelkis alliance quests the same way, and a quest already in the log stays.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-31",
        ["headline"] = "Targets counts come from the quest log",
        ["id"] = 2000104,
        ["version"] = "2.0.104",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Switching tabs shows the guide's saved steps while the route refreshes. Long lists no longer stall when the fresh route arrives before the saved list finishes drawing.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "With Trace on, /jl trace copy reports how long it takes to show the selected guide's list.",
                ["type"] = "added",
            },
            {
                ["text"] = "Extra lists Blade of the Magram Clan. The guide walks Valley of Bones through Proof of Concept and offers the blade, Staff of Revelations, or Desperate Barrier.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Magram Clan reputation guide points to Blade of the Magram Clan after A Conqueror's Crown. Later Honored quests stay on the reputation guide and wait for Proof of Concept.",
                ["type"] = "changed",
            },
            {
                ["text"] = "The route uses the hearthstone when that trip saves at least five minutes, counting cooldown and a known bind. A smaller saving keeps the walk, flight, or boat.",
                ["type"] = "changed",
            },
            {
                ["text"] = "When you are in a questing hub near an innkeeper, JustLevel suggests binding the hearth there once. A questing hub is the town or camp the current route is working from.",
                ["type"] = "changed",
            },
            {
                ["text"] = "The leveling route uses Questie's XP for a nearby quest before you accept it. Exp / Travel Time can prefer and order those pickups from that reward.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Leveling lists Quest Turn In. The guide shows quests ready to hand in, nearest turn-in first, and leaves unfinished objectives and new pickups off the list.",
                ["type"] = "added",
            },
            {
                ["text"] = "In a party or raid, JustLevel shares a pushable quest with a nearby grouped member who does not have it, and your chat frame prints Sharing and that quest's clickable link. Sharing waits until you are out of combat and outside an instance, and each quest is offered once to each nearby member.",
                ["type"] = "added",
            },
            {
                ["text"] = "Complete waits 100 ms before a turn-in, including DialogueUI. Options can change Accept delay and Turn-in delay beside Grab and Complete.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-31",
        ["headline"] = "Faster guide tab switches",
        ["id"] = 2000097,
        ["version"] = "2.0.97",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Guides offer the next quest in a chain only after the previous quests are turned in. A later chain quest is not the current step and is not offered as available until those prerequisites are complete.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Dragging a JustLevel window corner resizes it as soon as the mouse moves. The Quest Pane keeps its top-left still and keeps the size and place you set.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "While you are outside an instance, Targets does not list creatures that can only be killed inside it. Outdoor targets for the current step still show, and those instance targets appear once you are inside.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-30",
        ["headline"] = "Windows resize as soon as the mouse moves",
        ["id"] = 2000087,
        ["version"] = "2.0.87",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Extra lists Linken's Sword of Mastery. The guide walks the level 47 Linken chain from It's a Secret to Everybody through It's Dangerous to Go Alone.",
                ["type"] = "added",
            },
            {
                ["text"] = "It's Dangerous to Go Alone is an elite group fight with Blazerunner. Choose Linken's Sword of Mastery or Spirit of Aquementas.",
                ["type"] = "added",
            },
            {
                ["text"] = "Keys lists the Dalaran Sewer Key for the City of Dalaran. Alliance players follow An Alarming Request from Southshore, and Horde players follow Prison Break In, Key to the City, Dalaran Patrols, and Blood in the Streets from Tarren Mill.",
                ["type"] = "added",
            },
            {
                ["text"] = "Accepting Heart of Disruption from the Image of Archmage Modera gives the Dalaran Sewer Key. The guide finishes when that key is in your bags or on the keyring, and Step Progress then matches the finished chain.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Targets window opens when you are within 132 yards of a roaming quest mob's patrol, such as Steelsnap, not only its spawn. The arrow and map pin stay on the spawn.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Dungeon guides list a quest even when your level is below its minimum. One warning at the top uses the highest level needed to grab the locked quests and lists those quest names.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Auto-grab still waits until you can accept the quest. Leveling up updates that warning without rebuilding the guide.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Targets lists only the mobs that still drop a quest item you need. A creature that drops several items stays until every one of those items is collected.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "The City of Dalaran guide has Horde players turn in Dalaran Patrols before Blood in the Streets. If Blood in the Streets is already accepted, its steps wait until Dalaran Patrols is turned in.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "The selected guide tab uses a brighter theme fill and a full theme-colored border, so the current guide stands out from the other open tabs.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Targets drops a finished kill and offers the creature still short on that quest, including when both camps share the same field. Leveling, dungeon, and prebuilt guides do this.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-30",
        ["headline"] = "Dalaran Sewer Key finishes when the key is held",
        ["id"] = 2000083,
        ["version"] = "2.0.83",
    },
    {
        ["changes"] = {
            {
                ["text"] = "A Skipped quests tab in the options lists the quests you skipped and the quests hidden for starting in the other faction's capital. Unskip any of them to bring it back, and that choice is saved for the character.",
                ["type"] = "added",
            },
            {
                ["text"] = "Each skipped quest shows its level, who gives it and in which zone, and its XP and money rewards. Quests hidden by the capital-city rule are marked.",
                ["type"] = "added",
            },
            {
                ["text"] = "Skipped quests are grouped under the zone they start in and sorted by level within each zone. Click a zone to expand or collapse it.",
                ["type"] = "added",
            },
            {
                ["text"] = "Quests given only in the other faction's capital cities, such as In Search of Thaelrid for Horde, are left off the leveling route and dungeon guides. Lunar Festival quests and any of these quests already in your log still show.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Dungeon guides move to the next step as soon as you accept, progress, complete, or turn in a quest. The next steps are prepared ahead of time, so the arrow and list no longer wait for the guide to recalculate.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Leveling up updates dungeon, profession, class, reputation, and other prebuilt guides in place. Level colors, XP, and level notes refresh, and any quest the new level unlocks is added.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Entering or leaving an instance updates the dungeon guide right away, adding or removing the entrance step.",
                ["type"] = "changed",
            },
            {
                ["text"] = "The Excavation Site: Wetlands guide lists Elder Knowledge as a quest found from the Relic Guardian's Titan Relic inside the instance, and lists Earthen Echo after it. Alliance gets the same order for Lost Relic Carry and Prehistoric Prism.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-29",
        ["headline"] = "Instant dungeon guide steps and Excavation Site relic quests",
        ["id"] = 2000073,
        ["version"] = "2.0.73",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Wailing Caverns guide lists In Nightmares after The Glowing Shard. Alliance turns it in to Mathrengyl Bearwalker in Darnassus, and Horde turns it in to Arch Druid Hamuul Runetotem in Thunder Bluff.",
                ["type"] = "added",
            },
            {
                ["text"] = "Entering an instance no longer counts toward a guide's step progress. The entrance step stays on the list.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Chat links and left-clicking a held quest no longer leave the world map's pins to throw a blocked-action error. Left-clicking a held quest selects it and opens the world map on that quest's zone.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Abandon, Copy Wowhead URL, and reputation guides no longer leave JustLevel's mark on Blizzard's windows and bars. With the gamepad UI, this stops blocked-action errors after those dialogs.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "The Excavation Site: Wetlands, Blackmaw Hold, and Shaper's Terrace guides now list their dungeon quests. Those guides no longer say they are finished while quests such as Changing Tastes and Open the Maw are still in your log.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-28",
        ["headline"] = "Missing dungeon quests, In Nightmares, step counts, and world map pins",
        ["id"] = 2000063,
        ["version"] = "2.0.63",
    },
    {
        ["changes"] = {
            {
                ["text"] = "After dungeon Share finishes sending the open dungeon's quests, your chat frame prints that sharing finished. Each shared quest still prints Sharing and that quest's clickable link, and those lines stay on your chat frame.",
                ["type"] = "added",
            },
            {
                ["text"] = "A quest-log refresh on a dungeon guide keeps the step bar current without stalling the client. The bar still counts finished steps and the chain that leads in.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "That same quest-log refresh still lists dungeon pickups that unlock after a turn-in. The client no longer stalls while the refresh reads every quest in the database.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Reloading the interface inside a dungeon brings the open dungeon guide back with the quests you still have. The step count stays with that list.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-27",
        ["headline"] = "Dungeon Share finish and quest refresh",
        ["id"] = 2000060,
        ["version"] = "2.0.60",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Class guides list each exclusive trainer quest once, and dungeon, class, Lockpicking, and other guides that are not Leveling or a profession show step progress for the whole guide, including finished steps and prerequisite chains. Hover the bar for the percent, and the right side shows Step Progress with the completed and total steps.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Class, dungeon, and Extra guides shade the experience bar after your current XP with the turn-in XP of quests you already have from that guide. If those turn-ins would level you, the shade runs to the end of the bar and a label to the right shows the landing level and percent, such as +50% of level 22.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-27",
        ["headline"] = "Guide progress and turn-in XP",
        ["id"] = 2000056,
        ["version"] = "2.0.56",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Dungeon, class, and profession guides list a follow-up quest before its prerequisite is turned in. Faction, class, and level rules stay, and auto-grab still waits until the quest can be accepted.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Each Targets row uses the Quest Pane count for the item that creature drops. Two collects on one quest, such as Lake Skullker Moss and Lake Creeper Moss, keep separate counts.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "When targeting-pane rows share more than one leading creature word, each shared word shortens to its first letter. Vile Fin rows show V. F. Shredder and V. F. Tidehunter, and the last distinct word stays full.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Unending Torment on the Ruins of Lordaeron guide, and on the leveling guide when that quest is in the log, tells you to buy Toxic Skullcap from Tawny Grisette and Essence of Agony from a poison vendor.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-27",
        ["headline"] = "Guide follow-ups and Unending Torment vendors",
        ["id"] = 2000050,
        ["version"] = "2.0.50",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Ruins of Lordaeron guide lists dungeon quests filed under the instance, including A Frightened Request for Horde.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Dungeon guides list the outdoor steps that open a dungeon objective, including class chains and attunement lead-ins. A dungeon step zoned outside the instance is claimed from the drop inside it.",
                ["type"] = "added",
            },
            {
                ["text"] = "Scarlet Monastery lists the Alliance paladin steps before finding Aeonas. Stratholme lists the paladin steps before Maleki the Pallid.",
                ["type"] = "added",
            },
            {
                ["text"] = "Scholomance and Dire Maul list the warlock steps before Imp Delivery and the dreadsteed summon. The class guide lists those chains.",
                ["type"] = "added",
            },
            {
                ["text"] = "A dungeon guide shows a class chain only to that class. Faction-only steps still follow the existing faction rules.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "After each dungeon quest is shared, your chat frame prints Sharing and that quest's clickable link. The line stays on your chat frame and is not sent to party chat.",
                ["type"] = "added",
            },
            {
                ["text"] = "With a dungeon guide open, accepting a quest that is not part of that guide leaves the Quest Pane on the guide's quests, including the outdoor lead-in.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-27",
        ["headline"] = "Dungeon guides include the steps that need the instance",
        ["id"] = 2000045,
        ["version"] = "2.0.45",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Fishing guide for 225 to 300 lists Nat Pagle, Angler Extreme and each fish with its catch location.",
                ["type"] = "added",
            },
            {
                ["text"] = "Clicking a fish location points the waypoint at that fish. The waypoint names the fish and the place, not the whole list.",
                ["type"] = "added",
            },
            {
                ["text"] = "A Transmogs folder lists Spectral Magister's Commission, the Ghost Katana from Vindael's sword chain in Shen'dralas.",
                ["type"] = "added",
            },
            {
                ["text"] = "The guide starts at the western Shen'dralar Pylon and walks the pylon chain through Meeting the Magister, then Vindael's sword, ore, and Tempered Expectations.",
                ["type"] = "added",
            },
            {
                ["text"] = "Transmogs also lists Quel'Shalla, the Perfect Darkness, the Barrow Deeps warglaive from Sonya's Darkened Glaive.",
                ["type"] = "added",
            },
            {
                ["text"] = "That guide loots the glaive from Sonya Darkhallow, walks Maerion Thaelemaches and Lorekeeper Lydros, then covers resurrecting Sonya and empowering the blade on Umbrinoth.",
                ["type"] = "added",
            },
            {
                ["text"] = "A Legendary folder lists Taldramir, the Whispering Wood, the healer staff for Druid, Priest, and Shaman.",
                ["type"] = "added",
            },
            {
                ["text"] = "The guide starts with Twisted Bough of the World Tree from Nythus the Dreambound, then walks Saturated Power, the Stormrage Barrow Dens, Make a Deal, the Prove Your Work letters, Undying Leaves, and the six ritual vessels.",
                ["type"] = "added",
            },
            {
                ["text"] = "Extra lists Coldflame Saber and Wit's Edge, the Mage melee swords. Each guide walks Comprehend Scroll for the imbue scroll, the dungeon weapon, and Imbue Blade. Study does not award those rare scrolls.",
                ["type"] = "added",
            },
            {
                ["text"] = "Outside Krol'dok Stronghold, the guide lists outdoor steps before the inside Krol'dok Moulding pickup.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Key Ingredients notices 4 Thick Leather and 12 Iron Bars to gather before entering. The counts follow those items in your bags.",
                ["type"] = "added",
            },
            {
                ["text"] = "Krol'dok Stronghold pins A Small Favor on the Twilight Thrall in Riverglades and No Soldier Left Behind on a Farholde Scout.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Bring Me His Head stays recommended at Overlord Kilgar, including when the quest log shows the long objective sentence.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "After Bring Me His Head is turned in, the Krol'dok Stronghold guide auto-accepts Twilight Mementos.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Dungeon guides show a Share button in a party and share held dungeon quests one at a time with a 2 second wait. Share skips a quest the whole party already has, and skips a quest for the rest of the session when a party member has completed it or has not finished its prerequisites.",
                ["type"] = "added",
            },
            {
                ["text"] = "Dungeon guides list the outdoor chain that unlocks each instance's quests, so one run can finish the dungeon steps.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Eluvi'tor guide notes no longer name an outside walkthrough. The steps stay the same.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Coldflame Saber and Wit's Edge notes say the weapon drops from the dungeon boss. Taldramir notes say the Alliance turn-in and the later staff steps are still unconfirmed.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Quest Complete announcements also send a line when one quest objective becomes complete. The default Objective format is -objective- of -questlink- is complete (JustLevel), and Options can edit it.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-26",
        ["headline"] = "Dungeon quest Share, Krol'dok Stronghold, and The Drowned City",
        ["id"] = 2000039,
        ["version"] = "2.0.39",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Cooking, Fishing, and First Aid guide steps name the vendor price of the expert book. Expert Cookbook costs 1 gold from Shandrina or Wulan.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Argent Dawn cauldron steps name the Arcane Quickener price of 50 silver from the camp alchemist.",
                ["type"] = "changed",
            },
            {
                ["text"] = "A guide buy price turns red when you cannot afford it. Otherwise the price uses the gold or silver coin color.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-25",
        ["headline"] = "Guide buy steps show vendor prices",
        ["id"] = 2000022,
        ["version"] = "2.0.22",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The EasyFind waypoint for A Moon-Kissed Blade names the material still missing. It no longer prints a raw color code or lists items already in the bags.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "A Moon-Kissed Blade lists each material as a plain objective line, with the count in front and no heading. A finished material turns green, an unfinished one stays the normal note color, and the Deadmines guide lists only the lumber while Shadowfang Keep lists only the ingot.",
                ["type"] = "changed",
            },
            {
                ["text"] = "The Old Fire-Eye guide lists Seeking the Kor Gem before A Moon-Kissed Blade can be turned in. While that blade is open, the guide still paths to the Deadmines, Shadowfang Keep, or Trevan for whatever is still missing.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Clicking a dungeon or raid name in guide text opens that instance guide in a new tab.",
                ["type"] = "added",
            },
            {
                ["text"] = "Collect quests list every drop creature on the targeting pane, including Satyr Horns. Guide collect quests that only showed the turn-in now name those creatures while the items are still missing.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "When two or more targeting-pane rows share a leading creature word, that word shortens to its first letter. Satyr Horns shows X. Rogue and F. Satyr, and a unique name stays full.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Opening the world map no longer errors on Blizzard quest pins. Lockbox markers still show while the Lockpicking guide is open.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "A quest giver with more than one quest accepts remaining offered pickups first, then turns ready quests in. The gossip no longer sticks when one of those quests is already accepted.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Options can announce a completed quest in Party chat. The setting starts off, the default line is completed -questlink- (JustLevel), and the format can be edited. A blank format, solo play, or a raid sends nothing.",
                ["type"] = "added",
            },
            {
                ["text"] = "Quest collection and turn-in leave an accepted incomplete quest closed on the NPC. Ready turn-ins still open, and offered quests can still be accepted.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "The Party chat Format box starts with completed -questlink- (JustLevel). A blank format saved from an earlier open is filled with that line again.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Quest Complete announcements in chooses Party Chat or Print Message. Print Message writes the format in your chat frame, and Party Chat still sends only while you are in a party.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Format box keeps the start of completed -questlink- (JustLevel) in view instead of scrolling to the far right.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Test in Quest Complete announcements prints the format with a random quest from your quest log.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-24",
        ["headline"] = "Collect targets, map pins, quest complete announcements, and incomplete quests",
        ["id"] = 2000021,
        ["version"] = "2.0.21",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Looting a corpse or other world object no longer saves a lockpicking node. A new node is saved only when this rogue opens a lockbox.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-22",
        ["headline"] = "Corpse loot is not a lockpicking node",
        ["id"] = 2000001,
        ["version"] = "2.0.1",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Rogues have a Lockpicking guide with the Rogue class guides. Profession and Lockpicking guides show a skill banner.",
                ["type"] = "added",
            },
            {
                ["text"] = "While the Lockpicking guide is open, lockboxes show on the minimap and world map, colored by current skill. Hovering a pin shows the chest name.",
                ["type"] = "added",
            },
            {
                ["text"] = "After loot a marker hides until the chest respawns. A lockbox found away from a known pin is saved, and practice-band titles suggest a character level.",
                ["type"] = "added",
            },
            {
                ["text"] = "Dungeon and reputation guides take the nearest step you can do now. The Krol'dok guide lists the unlock chain and that faction's dungeon quests.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Skipping a quest on the other guides uses the same Skipped quests list as Leveling.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Navigate works on unaccepted quests, including Krol'dok Moulding. Right-clicking another Quest Pane quest switches the context menu.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Flight-master and item tooltips stay up while hovered. Grab accepts pickups the open dungeon guide lists.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-22",
        ["headline"] = "Lockpicking, Krol'dok quests, Navigate, and dungeon Grab",
        ["id"] = 2000000,
        ["version"] = "2.0.0",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Opening a reputation guide sets Show as Experience Bar to that faction. Switching reputation guides updates the bar. Other guides leave the bar as it is.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Reputation guides set Show as Experience Bar",
        ["id"] = 1001090,
        ["version"] = "1.1.90",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Reputations now includes Argent Dawn. Take the Commission, finish the unique Plaguelands quests, then hand in Scourgestones, cauldron samples, and Healthy Dragon Scales. Those repeatable turn-ins wait until the unique quests that are open now are done.",
                ["type"] = "added",
            },
            {
                ["text"] = "Attunements now includes Naxxramas. The Dread Citadel - Naxxramas attunes at Honored, Revered, or Exalted with the Argent Dawn. Forever's Honored text asks for 5 Arcane Crystals, 2 Nexus Crystals, 1 Righteous Orb, and 60 gold.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Argent Dawn reputation and Naxxramas attunement",
        ["id"] = 1001089,
        ["version"] = "1.1.89",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Reputations folder has a Hydraxian Waterlords card. It finishes the Silithus kills and the Plaguelands bracers before those turn-ins, then walks Eye of the Emberseer, The Molten Core, Agent of Hydraxis, Hands of the Enemy, and A Hero's Reward.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Hydraxian Waterlords reputation guide",
        ["id"] = 1001088,
        ["version"] = "1.1.88",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The guide list has a Reputations folder with Guardians of Hyjal, Brotherhood of the Horse, Timbermaw Hold, Shen'dralar, Magram Clan, Gelkis Clan, and Nightclaw Druids. Open quests are picked up and finished before the turn-ins, and a repeatable hand-in waits until those unique quests are done.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Reputation guides for seven Forever factions",
        ["id"] = 1001087,
        ["version"] = "1.1.87",
    },
    {
        ["changes"] = {
            {
                ["text"] = "A click on an Items row in the Targets window uses that quest item the same way as the item button beside the leveling pane. The item button stays. Shift-click still inserts the item link while chat is open.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Targets Items rows use the quest item",
        ["id"] = 1001086,
        ["version"] = "1.1.86",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Guide boat and zeppelin steps now point at the Forever boarding docks. The Auberdine boat to Menethil Harbor boards at Darkshore 32.3, 44.1, and every guide reads that shared dock table.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Boat and zeppelin guides board at the Forever docks",
        ["id"] = 1001085,
        ["version"] = "1.1.85",
    },
    {
        ["changes"] = {
            {
                ["text"] = "A dungeon guide that lists a flight now draws the where-to-fly-next circle on the flight screen. The circle marks the landing, the same way an outdoor quest pin already does.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Dungeon guides mark the next flight on the taxi map",
        ["id"] = 1001084,
        ["version"] = "1.1.84",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Options Debug has Show version on Quest Pane. It starts off. When it is on, the TOC version is drawn in the bottom left of the Quest Pane so a screenshot can include it.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Debug can show the Quest Pane version",
        ["id"] = 1001083,
        ["version"] = "1.1.83",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Scarlet Monastery guide keeps Scarlet Commander Mograine on the Whitemane kill even when the quest log says \"0/1 Scarlet Commander Mograine slain\" and Questie has no pin for those bosses.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Scarlet Monastery still lists Mograine with Whitemane",
        ["id"] = 1001082,
        ["version"] = "1.1.82",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Scarlet Monastery guide keeps Scarlet Commander Mograine on the same kill step as High Inquisitor Whitemane. The extra Mograine-only step is gone, and Mograine stays on the quest.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Scarlet Monastery lists Mograine with Whitemane",
        ["id"] = 1001081,
        ["version"] = "1.1.81",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Options Debug and the debug dumps list the player's maximum reachable ground speed as max run speed, such as Mount, Travel Form, or Cat Form with Feral Swiftness.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Settings and dumps say max run speed",
        ["id"] = 1001080,
        ["version"] = "1.1.80",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Options Debug shows the player's maximum reachable speed even when Recalculation timing is off. The line matches the debug dumps, such as Mount, Travel Form, or Cat Form with Feral Swiftness.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Settings Debug shows max run speed",
        ["id"] = 1001079,
        ["version"] = "1.1.79",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Without Questie, a mob tooltip puts the drop chance on Blizzard's existing quest item line and keeps the check mark, complete color, and grey fade. The quest title and item progress are not repeated.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Mob tooltips put the drop chance on Blizzard's line",
        ["id"] = 1001078,
        ["version"] = "1.1.78",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Debug dumps list the player's maximum reachable speed as a percent and the modifier that produces it, such as Mount or Travel Form. Each dump still includes the TOC version.",
                ["type"] = "added",
            },
            {
                ["text"] = "Walk prices include Cat Form with Feral Swiftness through level 39, at 15 percent for rank 1 and 30 percent for rank 2. Travel Form stays the faster druid price once it is trained.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Debug dumps show max run speed",
        ["id"] = 1001077,
        ["version"] = "1.1.77",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Without Questie, mob and item tooltips show quest drop chances from QuestieDB. A known rate uses Questie's grey percent. A loaded Questie keeps its own lines.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Quest drop chances show without Questie",
        ["id"] = 1001076,
        ["version"] = "1.1.76",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Shift-click a Talk to or Turn in card while chat is open inserts a quest link built from the quest id. The card's name and level go on that link. A closed chat box leaves the usual click.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-20",
        ["headline"] = "Shift-click links quests you have not accepted",
        ["id"] = 1001075,
        ["version"] = "1.1.75",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Shift-click a quest or Targets item while chat is open inserts the link. Shift-click a mob or NPC types the name. A closed chat box leaves the usual click.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Shift-click links quests and items in chat",
        ["id"] = 1001074,
        ["version"] = "1.1.74",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The addon list groups JustLevel under Quests. Locale headers match Questie's Quests translations, so a French client shows Quêtes with the same group.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "JustLevel lists under Quests",
        ["id"] = 1001073,
        ["version"] = "1.1.73",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Route walks are priced at the player's maximum ground speed, including while standing still. Riding skill, class running skills, and a paladin's Pursuit of Justice ranks set that speed.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Walk prices use the fastest speed the character can reach",
        ["id"] = 1001072,
        ["version"] = "1.1.72",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Loading JustLevel turns off Questie's Auto Accept Quests and Auto Complete Quests so JustLevel's Grab and Complete settings decide accepts and turn-ins. Other Questie settings stay as they were.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "JustLevel quest automation stays in charge of Questie",
        ["id"] = 1001071,
        ["version"] = "1.1.71",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Cozy Sleeping Bag guide lists the note, Stepping Stones, Scramble, Wet Job, Eagle's Fist, and This Must Be the Place. Optional Rekindle is not a guide step, even when it is in the quest log.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Cozy Sleeping Bag skips optional Rekindle",
        ["id"] = 1001070,
        ["version"] = "1.1.70",
    },
    {
        ["changes"] = {
            {
                ["text"] = "A Horde player in Hillsbrad on Wet Job is sent toward the Loch Modan turn-in. The list does not lead with the Stonetalon rides for the previous camp.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Wet Job sends a Hillsbrad player to Loch Modan",
        ["id"] = 1001069,
        ["version"] = "1.1.69",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Completing a multi-objective quest such as Rekindle drops that card and its objective lines. Finished lines no longer stay on the next zone card.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Finished quest objectives leave with the card",
        ["id"] = 1001068,
        ["version"] = "1.1.68",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The quest and guide list shows a zone card with the zone name in large letters when the next step takes you to a new zone. Entering that zone flashes the card and fades it away like a finished quest.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Guide lists show the zone name when the next step leaves",
        ["id"] = 1001067,
        ["version"] = "1.1.67",
    },
    {
        ["changes"] = {
            {
                ["text"] = "A finished ride drops off the guide after landing. Remaining rides list in order. A Horde player in Undercity heading to Stonetalon sees Zeppelin to Orgrimmar, then Fly to Sun Rock Retreat.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Guide rides drop after landing and list every remaining hop",
        ["id"] = 1001066,
        ["version"] = "1.1.66",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Boat and zeppelin guide cards paint teal, the same way the fly hop card paints gold on navy. Fly card colors stay as they were.",
                ["type"] = "changed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Boat and zeppelin cards use their own color",
        ["id"] = 1001064,
        ["version"] = "1.1.64",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Every guide puts a flight or boat step in front of a far pin when that ride beats the walk. A Horde player in Hillsbrad on the Cozy Sleeping Bag sees Fly to Grom'gol before the Westfall turn-in, and a continent hop names the dock.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Guides suggest a flight or boat for long trips",
        ["id"] = 1001063,
        ["version"] = "1.1.63",
    },
    {
        ["changes"] = {
            {
                ["text"] = "The Rescue lists Jailor Eston and Jailor Marlgen on Targets while the cage keys are still needed. Other hidden key drops, including Saving Sharpbeak and Goblin Sponsorship, show the same way. Keys stay off Target Pane Items.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Rescue quests list the mobs that drop the keys",
        ["id"] = 1001062,
        ["version"] = "1.1.62",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Profession guides pick the nearest trainer, book, or quest that can teach the rank the current skill needs. A Stormwind player stays with the city trainer instead of walking to Goldshire, and Expert still stays off later Artisan-only pins.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-19",
        ["headline"] = "Profession guides use the nearest needed trainer",
        ["id"] = 1001061,
        ["version"] = "1.1.61",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Target Pane Items lists usable quest tools (Empty Sampling Tube, Digging Claw, Ghost Magnets crate) and omits collect objectives that already appear under Targets (Cliffspring River Sample, Ghost-o-plasm, Silithid Eggs, kodo hides).",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-18",
        ["headline"] = "Target Pane Items lists quest tools only",
        ["id"] = 1001060,
        ["version"] = "1.1.60",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Artisan-only profession trainers (Blacksmithing Brikk, Enchanting Annora, Engineering Buzzek/Kaylaena, Leatherworking Drakk/Hahrana, Tailoring Timothy/Daryl) no longer steal Expert (past 150); Expert stays on faction Expert trainers.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-18",
        ["headline"] = "Profession Artisan trainers no longer steal Expert",
        ["id"] = 1001059,
        ["version"] = "1.1.59",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Horde Alchemy Expert (past 150) routes to Doctor Herbert Halsey in the Undercity Apothecarium instead of Artisan trainers that only teach 225-300.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-18",
        ["headline"] = "Horde Alchemy Expert trainer",
        ["id"] = 1001058,
        ["version"] = "1.1.58",
    },
    {
        ["changes"] = {
            {
                ["text"] = "List Unique quest-use tools (Crate of Ghost Magnets, Digging Claw, Binding choker) under Target Pane Items whenever the Quest Pane use button has a live step.item, even when Forever reports bag count 0 and the special-item API is quiet.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Digging Claw heldFloor only fired when GetQuestLogSpecialItemInfo returned a texture; Questie spell/source stamps without that API signal still floated the use button while Items stayed empty.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-17",
        ["headline"] = "Ghost Magnets crate under Target Pane Items",
        ["id"] = 1001057,
        ["version"] = "1.1.57",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Clear Blizzard waypoint after EasyFind now clears after EasyFind_GPS TrackStep places the pin, drops a place waiting for the world map to close, disowns EasyFind's pin before clear, and re-clears on USER_WAYPOINT_UPDATED while JustLevel leads the route.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-17",
        ["headline"] = "Reliable clear of EasyFind Blizzard waypoint",
        ["id"] = 1001056,
        ["version"] = "1.1.56",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Leveling routes place waypoints for interactable gather objects (chests, crates, corpses, campfires) the same way as kill/collect stops — including Forever object drop hashes and held click objectives.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Highway Robbery Extinguished Campfire pickup and No Honor Among Thieves pouch/cache/rowboat use Forever community coords when Questie has no object spawns.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-17",
        ["headline"] = "Interactable gather objects on leveling routes",
        ["id"] = 1001055,
        ["version"] = "1.1.55",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Options → Pathing: Clear Blizzard waypoint after EasyFind (off by default). When EasyFind is loaded, clear Blizzard's map pin after EasyFind places it so the objective under that pin stays visible. EasyFind's route and GPS beacon are unchanged. Hidden when EasyFind is not loaded.",
                ["type"] = "added",
            },
        },
        ["date"] = "2026-12-17",
        ["headline"] = "Clear EasyFind Blizzard waypoint option",
        ["id"] = 1001054,
        ["version"] = "1.1.54",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Finish and drop the last kill/item card when every objective is done, even if Ready for turn-in lags one tick (Cleansing of the Infected stuck at 19/20).",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Slide cards that were marked done before Ready for turn-in, and finish stuck objective rows after the quest is already turned in.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-17",
        ["headline"] = "Clear stuck last objective after quest complete",
        ["id"] = 1001053,
        ["version"] = "1.1.53",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Populate Digging Claw under Target Pane Items when Forever leaves bag count at 0 and only exposes a special-item texture (no parseable link).",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Skip a zero C_Item.GetItemIconByID file id so Digging Claw's Items row icon is not a blank square.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-16",
        ["headline"] = "Digging Claw icon under Target Pane Items",
        ["id"] = 1001052,
        ["version"] = "1.1.52",
    },
    {
        ["changes"] = {
            {
                ["text"] = "Share player-facing patch notes through Addon Gazette API v1.1 (optional; JustLevel still loads without Gazette).",
                ["type"] = "added",
            },
            {
                ["text"] = "Show Digging Claw under Target Pane Items when Egg Hunt lists it as a usable special item.",
                ["type"] = "added",
            },
            {
                ["text"] = "Silithid Mound Egg Hunt rows no longer leave the Targets pane empty when Digging Claw is the only usable item.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-16",
        ["headline"] = "Patch notes in Addon Gazette",
        ["id"] = 1001051,
        ["version"] = "1.1.51",
    },
}

-- Addon Gazette API v1.1. The host addon also works without Gazette.
-- Structured changes follow Keep a Changelog 1.1.0 (https://keepachangelog.com/en/1.1.0/).
-- Use added, changed, deprecated, removed, fixed or security. Gazette also supports important.
local addonName = ...
local api = _G.AddonGazette
if api == nil and C_AddOns and C_AddOns.DoesAddOnExist then
    if not C_AddOns.DoesAddOnExist("AddonGazette") then return end
    if C_AddOns.GetAddOnEnableState and C_AddOns.GetAddOnEnableState("AddonGazette") == 0 then return end
end

local installed
-- A generator can prefill IDs of withdrawn releases outside the bundled history.
local yankedIds = {}
local count, last = 0, 0
for index, release in pairs(releases) do
    count = count + 1
    if type(index) ~= "number" or index < 1 or index % 1 ~= 0 then
        last = math.huge
    elseif index > last then
        last = index
    end
    if type(release) ~= "table" or type(release.id) ~= "number" then
        installed = nil
        break
    end
    if release.yanked then yankedIds[#yankedIds + 1] = release.id end
    if not installed or release.id > installed.id then installed = release end
end

-- Derive a plain text fallback only when the author did not supply one.
local function addFallback(release)
    if release.lines ~= nil then return end
    local items = release.changes or release.blocks
    local lines = {}
    if type(items) == "table" then
        for i, item in ipairs(items) do
            if type(item) == "table" then lines[i] = item.text end
        end
    elseif type(release.markdown) == "string" then
        for raw in release.markdown:gmatch("[^\r\n]+") do
            local line = raw:gsub("\t", " "):gsub("^#+ +", ""):gsub("%*%*([^*]+)%*%*", "%1")
            if line:find("%S") then lines[#lines+1] = line end
        end
    end
    release.lines = lines
end

local provider = {
    profile = profile,
    yankedIds = yankedIds,
    schemaVersion = 1.1,
    currentReleaseId = installed and installed.id,
    currentVersion = installed and installed.version,
    getReleases = function(after)
        -- Let Gazette report invalid array keys instead of truncating at a gap.
        if count ~= last then return releases end
        local result = {}
        for _, release in ipairs(releases) do
            if after == nil or release.id > after then
                addFallback(release)
                result[#result + 1] = release
            end
        end
        return result
    end,
}

if type(api) == "table" and api.apiVersion == 1 and (api.apiMinorVersion or 0) >= 1
    and type(api.Register) == "function" then
    return api.Register(addonName, provider)
elseif api == nil then
    local queue = _G.AddonGazettePendingV1
    if queue == nil then
        queue = {}
        _G.AddonGazettePendingV1 = queue
    end
    if type(queue) == "table" then queue[#queue + 1] = {addonName, provider} end
end

--[[
MIT License

Copyright (c) 2026 SimonJackNine

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]

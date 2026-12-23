-- Addon Gazette generated provider v1.1 / SHA256 21d46c359113a6772d4c2ed9f60addf975e945fa990c820a3724a962c66ced0d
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
                ["text"] = "Rogues have a Lockpicking guide, listed with the Rogue class guides. No Forever quest teaches Pick Lock.",
                ["type"] = "added",
            },
            {
                ["text"] = "The guide starts at the class trainer, then walks the level 16 lockpicking class quest for that faction. After that it walks the practice locks for each skill band through 300.",
                ["type"] = "added",
            },
            {
                ["text"] = "The guide reads this rogue's Lockpicking skill. The trainer step leaves once Pick Lock is learned.",
                ["type"] = "added",
            },
            {
                ["text"] = "Starter lockboxes run until 80-100, then the Waterlogged Footlockers on Zoram Strand through 150. A rogue already on the strand stays there instead of traveling to the starter locks.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Zoram Strand step names Waterlogged Footlockers on the strand and says to stay until 150. It also says shore chests open at 70–80, deeper ones at 110, and mobs here average 18–22.",
                ["type"] = "added",
            },
            {
                ["text"] = "While the Lockpicking guide is open, lockboxes show as outlined circles on the minimap and the world map. That includes a parent map such as the continent.",
                ["type"] = "added",
            },
            {
                ["text"] = "World map lockbox icons are about 30% smaller than before. Minimap lockbox icons stay the same size.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Colors follow this rogue's current Lockpicking skill, not the skill cap. Red means the lock is too high.",
                ["type"] = "added",
            },
            {
                ["text"] = "A shore Waterlogged Footlocker is orange from 70 to 94, yellow from 95 to 119, and green from 120 to 149. It turns grey at 150.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Other lockboxes use those same band widths unless that chest has its own published bands.",
                ["type"] = "changed",
            },
            {
                ["text"] = "A shore Waterlogged Footlocker opens at 70, and the deeper chest opens at 110. Battered Footlockers in the Wetlands, Hillsbrad Foothills, and Stonetalon Mountains open at 110.",
                ["type"] = "added",
            },
            {
                ["text"] = "Each marker uses that chest's lock and this rogue's current skill. A tooltip that says Lockpicking 1 does not recolor a chest whose lock is higher.",
                ["type"] = "added",
            },
            {
                ["text"] = "Pins come from QuestieDB and stay on the ground as the rogue walks. Closing the guide clears the markers.",
                ["type"] = "added",
            },
            {
                ["text"] = "Ten more shore Waterlogged Footlockers on Zoram Strand are built in. Every rogue sees them while the Lockpicking guide is open.",
                ["type"] = "added",
            },
            {
                ["text"] = "After this rogue loots a lockbox, that marker hides on the minimap and the world map. The hide still happens when the pin is more than 12 yards from the chest and the chest was not hovered.",
                ["type"] = "added",
            },
            {
                ["text"] = "A Waterlogged Footlocker pays a little copper, and that copper or the loot window closing counts as the chest being emptied. Copper from something else does not hide a marker.",
                ["type"] = "added",
            },
            {
                ["text"] = "Practice Lockbox and Buccaneer's Strongbox use a 10 second respawn. The Waterlogged, Battered, and Dented Footlockers use 8 minutes as a try.",
                ["type"] = "added",
            },
            {
                ["text"] = "The marker returns 2 seconds before a 10 second chest. It returns 15 seconds before an 8 minute chest.",
                ["type"] = "added",
            },
            {
                ["text"] = "A lockbox this rogue finds away from a known pin is saved on that character and drawn with the same markers. The save and draw still work when the tooltip name cannot be read, and when the chest id and lock cannot be read.",
                ["type"] = "added",
            },
            {
                ["text"] = "A secret tooltip name is left unread, so the Lockpicking guide can finish drawing.",
                ["type"] = "added",
            },
            {
                ["text"] = "Every profession guide and the Lockpicking guide show a banner at the top with the current skill and max, such as 96 / 150. A skill that is not learned says Not learned.",
                ["type"] = "added",
            },
            {
                ["text"] = "The banner uses the crafting page rank bar. The fill grows with current skill and stays empty after the marker.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Lockpicking bar uses the same yellow as the rogue energy bar. Profession bars keep the crafting fill texture.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Lockpicking fill is solid at the top and fades to transparent at the bottom.",
                ["type"] = "changed",
            },
            {
                ["text"] = "A dungeon guide lists outdoor steps you can do now by travel distance. A nearby dungeon quest is taken before a farther lead-in turn-in, so the Uldaman card collects Solution to Doom while you are beside the chest instead of sending you to hand in Murdaloc first.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "A held quest item is still used first, and the entrance still follows the outdoor steps. The Uldaman guide picks up Badlands Reagent Run while that quest is still open, including after it has fallen out of the level window.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Uldaman Reagent Run waits until Badlands Reagent Run is turned in, unless it is already in the log.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Reputation guides list the steps you can do now by travel distance. A ready turn-in beside you comes before a farther pickup, and a nearby pickup comes before a farther one.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "A step that still waits on an earlier one follows. The Argent Dawn Commission stays first.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Skipping a quest on a dungeon, class, profession, Lockpicking, key, attunement, reputation, or Extra guide puts that quest in the same Skipped quests list at the bottom of the pane as Leveling. Click the row to unskip.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Leveling still lists only the skips from the zone you are in.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "The Lockpicking guide lists the next steps and the zone banners, the same way the other guides do.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "When this rogue finds and saves a new lockpicking node, chat says that a new lockpicking node was added. Updating or re-seeing a saved node does not print that line.",
                ["type"] = "added",
            },
            {
                ["text"] = "The Lockpicking skill bar and the Lockpicking guide refresh when Lockpicking goes up, including at 150.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "A shore Waterlogged Footlocker marker turns grey at Lockpicking 150. Other lockboxes turn grey once skill reaches that chest's grey skill.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Lockbox markers stay on the map while the Lockpicking guide is open, including after the guide moves past the lockpicking steps.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Hovering a lockbox pin on the world map shows that chest's name. If the name cannot be read, the pin shows Lockbox.",
                ["type"] = "added",
            },
            {
                ["text"] = "Hovering a flight-master location or an item keeps that tooltip up while the cursor stays there.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Lockpicking practice-band titles show a suggested character level from the mobs around those boxes, not the skill-cap level for that band.",
                ["type"] = "changed",
            },
            {
                ["text"] = "Angor Fortress shows about 38 for the Shadowforge dwarves there. Other bands use the Forever mob levels at that practice spot.",
                ["type"] = "changed",
            },
            {
                ["text"] = "The Krol'dok Stronghold guide walks the Riverglades chain that unlocks the dungeon quests, then lists those dungeon pickups for this faction.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Alliance starts at Farholde Keep. Horde starts at Krom'rosh in Rog'mar. The guide no longer stops at the entrance while those quests are still locked.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Alliance Krol'dok lists Saving Sunnyglade with The Western Front, No Soldier Left Behind, Carving a Path, Bring Me His Head, Twilight Mementos, and Lingering Essence. Curios of Curiosity shows once that chain is done.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Key Ingredients stays on the Krol'dok guide after Krol'dok Moulding, including when it is already in the quest log.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Right-clicking a different quest on the Quest Pane switches the context menu to that quest. A left-click away first is no longer needed.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Navigate works on a quest that is not in the quest log. The arrow walks to that quest's pickup location.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Navigate on Krol'dok Moulding walks to the Krol'dok Stronghold entrance. The quest starts from a drop inside, and that drop has no map pin.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Grab accepts a dungeon guide pickup when you talk to the giver, including Scraps of Knowledge on the Krol'dok guide. That accept still happens when the instance is unchecked, and when the lead-in sits outside the leveling window.",
                ["type"] = "fixed",
            },
            {
                ["text"] = "Avoid filters still skip that auto-accept, and Accept stays available. Leveling still uses the level window and waits until that instance is checked.",
                ["type"] = "fixed",
            },
        },
        ["date"] = "2026-12-22",
        ["headline"] = "Lockpicking markers, Krol'dok quests, Navigate, and dungeon Grab",
        ["id"] = 1001127,
        ["version"] = "1.1.127",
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

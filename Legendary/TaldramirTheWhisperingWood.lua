-- Taldramir, the Whispering Wood. Legendary healer staff for Druid, Priest, and
-- Shaman. Quest ids, NPCs, items, and pins from Forever game files (thott.bot,
-- Wowhead Forever) and community walkthroughs, checked 2026-12-26. Map 2482 is
-- Mount Hyjal; 1450 is Moonglade; 1433 is Redridge; 1413 is the Barrens.
-- Horde Make a Deal is quest 95249 and ends at Jornah. Alliance uses the same
-- quest name at the Redridge camp; Wowhead labels 95249 Horde, and no separate
-- Alliance id was confirmed. Horde Prove Your Work ids are the Wowhead pages.
-- Alliance letter quest ids were not confirmed, so those rows use the letter
-- items and the camp vendors. Steps after the six vessels are still unconfirmed.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

local H = 2482
local M = 1450
local R = 1433
local B = 1413

local SUMMIT = pin(H, 0.896, 0.327, "Hyjal Summit")
local NORUU = pin(H, 0.688, 0.506, "Noruu", 258908)
local SEED = pin(H, 0.744, 0.364, "Seed of the World Tree")
local ELAREN = pin(M, 0.668, 0.596, "Elaren Stargrove", 258912)
local DEN = pin(M, 0.708, 0.567, "Stormrage Barrow Dens")
local DRUID_A = pin(M, 0.730, 0.491, "Slumbering Druid")
local DRUID_B = pin(M, 0.714, 0.503, "Slumbering Druid")
local DRUID_C = pin(M, 0.704, 0.481, "Slumbering Druid")
local DRUID_D = pin(M, 0.708, 0.542, "Slumbering Druid")
local DRUID_E = pin(M, 0.680, 0.578, "Slumbering Druid")
local ZAVIRAX = pin(M, 0.670, 0.648, "Zavirax", 259021)
local UMBER = pin(M, 0.449, 0.356, "Umber", 11939)
local UMBER_EAST = pin(M, 0.477, 0.396, "Umber", 11939)
local IMP = pin(M, 0.668, 0.620, "book thief")
local ACA = pin(R, 0.108, 0.724, "Azeroth Commerce Authority")
local JORNAH = pin(B, 0.499, 0.294, "Jornah", 256388)
local DURELLE = pin(B, 0.499, 0.295, "Apothecary Durelle", 248196)
local GORMAK = pin(B, 0.498, 0.297, "Gor'mak", 248197)
local BENERIS = pin(B, 0.497, 0.298, "Beneris", 248199)
local FIZZLEFUSE = pin(B, 0.498, 0.297, "Fizzlefuse", 248200)
local PAWANI = pin(B, 0.496, 0.297, "Pawani", 248201)
local JIMBEK = pin(B, 0.496, 0.295, "Jim'bek", 248202)
local NINA = pin(R, 0.108, 0.725, "Nina Surefire", 256729)
local STONDRY = pin(R, 0.103, 0.747, "Stondry Darkhammer", 256730)
local ALYNSIA = pin(R, 0.112, 0.715, "Alynsia", 256732)
local FRITZ = pin(R, 0.104, 0.743, "Fritz Fizzle", 256733)
local DANIEL = pin(R, 0.101, 0.726, "Daniel Stitchsong", 256734)
local MIVIN = pin(R, 0.101, 0.728, "Mivin Shadowweave", 256735)

publish({
    id = "taldramir",
    group = "Legendary",
    name = "Taldramir, the Whispering Wood",
    blurb = "Level 60 · Legendary staff · Druid, Priest, Shaman",
    search = "Taldramir Whispering Wood Twisted Bough of the World Tree Bough of the World Tree Nythus the Dreambound Saturated Power Seed of the World Tree Noruu Elaren Stargrove Stormrage Barrow Dens Communing with Dreamers The Book Thief Wisp Rituals and You Elaren's Ritual Notes Undying Leaves Necessary Preparations Blessed Moonwell Water Dark Iron Brazier Wisplight Lantern Moongazer's Lens Drums of Glory Shroud of Stars",
    aliases = {
        "taldramir", "whispering wood", "legendary staff",
        "twisted bough", "bough of the world tree", "world tree staff",
    },
    icon = "Interface\\Icons\\INV_Staff_16",
    item = 266153,
    itemFinishes = true,
    classes = { "DRUID", "PRIEST", "SHAMAN" },
    level = 60,
    source = "https://www.wowhead.com/forever/guide/raids/taldramir-the-whispering-wood-legendary-walkthrough",
    quests = {
        -- No start or end pin. This row is the raid drop, not a quest.
        quest(-266151, "Twisted Bough of the World Tree", 60, nil, nil, {
            step("kill", H, 0.896, 0.327, "Nythus the Dreambound",
                "Enter Hyjal Summit at 89.6, 32.7 and defeat Nythus the Dreambound. Loot Twisted Bough of the World Tree, then equip it before you leave.", 250078),
        }, {
            doneItem = 266151,
            closedBy = { 94859 },
            note = "Group and raid step. Equip Twisted Bough of the World Tree (item 266151, epic staff, iLvl 65) before Saturated Power.",
        }),
        quest(94859, "Saturated Power", 60, NORUU, NORUU, {
            step("object", H, 0.744, 0.364, "Seed of the World Tree",
                "With Twisted Bough of the World Tree equipped, dive into the lake beneath Nordrassil (Well of Eternity) at 74.4, 36.4 and collect Seed of the World Tree. Bring water breathing."),
        }, {
            after = { -266151 },
            note = "Noruu stands in the tree building by the inn at the Summit of Eternity. Saturated Power needs the staff equipped. Turn the seed in to Noruu.",
        }),
        quest(94862, "Whispers of Power", 60, NORUU, ELAREN, {
            step("talk", M, 0.668, 0.596, "Elaren Stargrove",
                "Take Seed of the World Tree to Elaren Stargrove beside the moonwell at the Stormrage Barrow Dens in Moonglade.", 258912),
        }, {
            after = { 94859 },
        }),
        quest(94874, "Communing with Dreamers", 60, ELAREN, ZAVIRAX, {
            step("use", M, 0.730, 0.491, "Slumbering Druid",
                "Enter the largest Stormrage Barrow Den at 70.8, 56.7. Target a Slumbering Druid and use Commune on Twisted Bough of the World Tree. Do not wake them."),
            step("use", M, 0.714, 0.503, "Slumbering Druid",
                "Commune with the second Slumbering Druid in the same den."),
            step("use", M, 0.704, 0.481, "Slumbering Druid",
                "Commune with the third Slumbering Druid in the same den."),
            step("use", M, 0.708, 0.542, "Slumbering Druid",
                "Commune with the fourth Slumbering Druid in the same den."),
            step("use", M, 0.680, 0.578, "Slumbering Druid",
                "Commune with the fifth Slumbering Druid, then turn in to Zavirax south of the dens."),
        }, {
            after = { 94862 },
            note = "Keep Twisted Bough of the World Tree equipped. Commune is the staff's use effect.",
        }),
        quest(95073, "The Cloud of Darkness", 60, ZAVIRAX, ZAVIRAX, {
            step("talk", M, 0.670, 0.648, "Zavirax",
                "Listen to Zavirax south of the Stormrage Barrow Dens.", 259021),
        }, {
            after = { 94874 },
        }),
        quest(94916, "Sharing Knowledge", 60, ZAVIRAX, ELAREN, {
            step("talk", M, 0.668, 0.596, "Elaren Stargrove",
                "Return to Elaren Stargrove at the Stormrage Barrow Dens.", 258912),
        }, {
            after = { 95073 },
        }),
        quest(94922, "The Bookworm", 60, ELAREN, UMBER, {
            step("talk", M, 0.449, 0.356, "Umber",
                "Find Umber in Nighthaven. He walks between the buildings around 44.8, 35.6 and 47.7, 39.6.", 11939),
            step("talk", M, 0.477, 0.396, "Umber",
                "Another Umber stop on his Nighthaven walk.", 11939),
        }, {
            after = { 94916 },
        }),
        quest(95013, "The Book Thief", 60, UMBER, ELAREN, {
            step("kill", M, 0.668, 0.620, "book thief",
                "The imp runs through colored spores south of the dens. Dispel the spores it touches to stun it: green is poison, orange is disease, purple is curse. You do not need every spore. Loot Wisp Rituals and You from the stunned imp and return it to Elaren Stargrove."),
        }, {
            after = { 94922 },
            item = { id = 267307, name = "Wisp Rituals and You" },
        }),
        quest(95249, "Make a Deal", 60, ELAREN, ACA, {
            step("talk", R, 0.108, 0.724, "Azeroth Commerce Authority",
                "Take Elaren's Ritual Notes to the Azeroth Commerce Authority at Three Corners in Redridge Mountains, about 10.8, 72.4. Turn Make a Deal in at the camp."),
        }, {
            after = { 95013 },
            faction = "Alliance",
            note = "Elaren gives Elaren's Ritual Notes (item 267309). Keep the notes until the camp turn-in. The Alliance end NPC is not named on the Forever quest page.",
        }),
        quest(95249, "Make a Deal", 60, ELAREN, JORNAH, {
            step("talk", B, 0.499, 0.294, "Jornah",
                "Take Elaren's Ritual Notes to Jornah at Durotar Supply and Logistics outside the Crossroads, 49.9, 29.4.", 256388),
        }, {
            after = { 95013 },
            faction = "Horde",
            note = "Elaren gives Elaren's Ritual Notes (item 267309). Make a Deal ends at Jornah. Keep the notes until that turn-in.",
        }),
        -- Start NPC is not listed. The objective is to return to Elaren.
        quest(100246, "Delivering the News", 60, nil, ELAREN, {
            step("talk", R, 0.108, 0.724, "Azeroth Commerce Authority",
                "Speak with the local craftsman at the Azeroth Commerce Authority before you leave."),
            step("talk", M, 0.668, 0.596, "Elaren Stargrove",
                "Return to Elaren Stargrove in Moonglade and tell her the camp will help.", 258912),
        }, {
            after = { 95249 },
            faction = "Alliance",
        }),
        quest(100246, "Delivering the News", 60, nil, ELAREN, {
            step("talk", B, 0.499, 0.294, "Durotar Supply and Logistics",
                "Speak with the local craftsman at Durotar Supply and Logistics before you leave."),
            step("talk", M, 0.668, 0.596, "Elaren Stargrove",
                "Return to Elaren Stargrove in Moonglade and tell her the camp will help.", 258912),
        }, {
            after = { 95249 },
            faction = "Horde",
        }),
        quest(95256, "Prove Your Work: Alchemy", 60, DURELLE, DURELLE, {
            step("talk", B, 0.499, 0.295, "Apothecary Durelle",
                "Bring 2 Elixir of Greater Agility, 3 Draught of Water Breathing, and 5 Major Mana Potion to Apothecary Durelle. She writes Letter of Recommendation: Alchemy.", 248196),
        }, {
            after = { 95249 },
            faction = "Horde",
            note = "The letter starts the Alchemy vessel quest for a crafter with Alchemy 300.",
        }),
        quest(95257, "Prove Your Work: Blacksmithing", 60, GORMAK, GORMAK, {
            step("talk", B, 0.498, 0.297, "Gor'mak",
                "Bring 1 Arcanite Rod, 10 Dense Grinding Stone, and 1 Big Black Mace to Gor'mak. He writes Letter of Recommendation: Blacksmithing.", 248197),
        }, {
            after = { 95249 },
            faction = "Horde",
        }),
        quest(95258, "Prove Your Work: Enchanting", 60, BENERIS, BENERIS, {
            step("talk", B, 0.497, 0.298, "Beneris",
                "Bring 8 Enchanted Thorium Bar and 8 Enchanted Leather to Beneris. He writes Letter of Recommendation: Enchanting.", 248199),
        }, {
            after = { 95249 },
            faction = "Horde",
        }),
        quest(95310, "Prove Your Work: Engineering", 60, FIZZLEFUSE, FIZZLEFUSE, {
            step("talk", B, 0.498, 0.297, "Fizzlefuse",
                "Bring 1 Salt Shaker, 3 Thorium Tube, and 5 Dense Dynamite to Fizzlefuse. He writes Letter of Recommendation: Engineering.", 248200),
        }, {
            after = { 95249 },
            faction = "Horde",
        }),
        quest(95311, "Prove Your Work: Leatherworking", 60, PAWANI, PAWANI, {
            step("talk", B, 0.496, 0.297, "Pawani",
                "Bring 4 Rugged Armor Kit, 1 Cured Rugged Hide, and 1 Nightscape Boots to Pawani. She writes Letter of Recommendation: Leatherworking.", 248201),
        }, {
            after = { 95249 },
            faction = "Horde",
        }),
        quest(95323, "Prove Your Work: Tailoring", 60, JIMBEK, JIMBEK, {
            step("talk", B, 0.496, 0.295, "Jim'bek",
                "Bring 10 Bolt of Runecloth, 1 Runecloth Belt, and 1 Dreamweave Circlet to Jim'bek. He writes Letter of Recommendation: Tailoring.", 248202),
        }, {
            after = { 95249 },
            faction = "Horde",
        }),
        quest(-268605, "Prove Your Work: Alchemy", 60, nil, nil, {
            step("talk", R, 0.108, 0.725, "Nina Surefire",
                "Bring 2 Elixir of Greater Agility, 3 Draught of Water Breathing, and 5 Major Mana Potion to Nina Surefire at the Azeroth Commerce Authority. The Alliance quest id is not confirmed. Check the quest log before you buy the goods. She writes Letter of Recommendation: Alchemy.", 256729),
        }, {
            after = { 95249 },
            faction = "Alliance",
            closedBy = { 95057 },
            note = "The letter starts the Alchemy vessel quest for a crafter with Alchemy 300.",
        }),
        quest(-268606, "Prove Your Work: Blacksmithing", 60, nil, nil, {
            step("talk", R, 0.103, 0.747, "Stondry Darkhammer",
                "Bring 1 Arcanite Rod, 10 Dense Grinding Stone, and 1 Big Black Mace to Stondry Darkhammer. The Alliance quest id is not confirmed. Check the quest log. He writes Letter of Recommendation: Blacksmithing.", 256730),
        }, {
            after = { 95249 },
            faction = "Alliance",
            closedBy = { 95057 },
        }),
        quest(-268607, "Prove Your Work: Enchanting", 60, nil, nil, {
            step("talk", R, 0.112, 0.715, "Alynsia",
                "Bring 8 Enchanted Thorium Bar and 8 Enchanted Leather to Alynsia. The Alliance quest id is not confirmed. Check the quest log. She writes Letter of Recommendation: Enchanting.", 256732),
        }, {
            after = { 95249 },
            faction = "Alliance",
            closedBy = { 95057 },
        }),
        quest(-268608, "Prove Your Work: Engineering", 60, nil, nil, {
            step("talk", R, 0.104, 0.743, "Fritz Fizzle",
                "Bring 1 Salt Shaker, 3 Thorium Tube, and 5 Dense Dynamite to Fritz Fizzle. The Alliance quest id is not confirmed. Check the quest log. He writes Letter of Recommendation: Engineering.", 256733),
        }, {
            after = { 95249 },
            faction = "Alliance",
            closedBy = { 95057 },
        }),
        quest(-268609, "Prove Your Work: Leatherworking", 60, nil, nil, {
            step("talk", R, 0.101, 0.726, "Daniel Stitchsong",
                "Bring 4 Rugged Armor Kit, 1 Cured Rugged Hide, and 1 Nightscape Boots to Daniel Stitchsong. The Alliance quest id is not confirmed. Check the quest log. He writes Letter of Recommendation: Leatherworking.", 256734),
        }, {
            after = { 95249 },
            faction = "Alliance",
            closedBy = { 95057 },
        }),
        quest(-268610, "Prove Your Work: Tailoring", 60, nil, nil, {
            step("talk", R, 0.101, 0.728, "Mivin Shadowweave",
                "Bring 10 Bolt of Runecloth, 1 Runecloth Belt, and 1 Dreamweave Circlet to Mivin Shadowweave. The Alliance quest id is not confirmed. Check the quest log. He writes Letter of Recommendation: Tailoring.", 256735),
        }, {
            after = { 95249 },
            faction = "Alliance",
            closedBy = { 95057 },
        }),
        quest(94915, "Undying Leaves", 60, ZAVIRAX, ZAVIRAX, {
            step("kill", H, 0.896, 0.327, "Hyjal Summit",
                "Collect 25 Undying Leaf from Hyjal Summit bosses and return them to Zavirax south of the Stormrage Barrow Dens. The leaves bind when picked up."),
        }, {
            after = { 95073 },
            note = "Pick this up before the next raid if Zavirax offers it. Guides disagree on whether it opens after The Cloud of Darkness or after The Book Thief. Turn the leaves in to Zavirax.",
        }),
        quest(95057, "Necessary Preparations", 60, ELAREN, ELAREN, {
            step("talk", M, 0.668, 0.596, "Elaren Stargrove",
                "Cleanse Twisted Bough of the World Tree into Bough of the World Tree, then bring all six ritual vessels to Elaren Stargrove: Blessed Moonwell Water (Alchemy 300), Dark Iron Brazier (Blacksmithing 300), Wisplight Lantern (Enchanting 300), Moongazer's Lens (Engineering 300), Drums of Glory (Leatherworking 300), and Shroud of Stars (Tailoring 300).", 258912),
        }, {
            after = { 100246, 94915 },
            note = "Necessary Preparations asks you to finish the bargain with Zavirax, cleanse the staff, and gather the six vessels. Each vessel needs a 300/300 crafter.",
        }),
        quest(-266153, "Taldramir, the Whispering Wood", 60, nil, nil, {
            step("talk", M, 0.668, 0.596, "Elaren Stargrove",
                "Unconfirmed WIP as of December 2026: after Undying Leaves and turning in the six vessels, the remaining steps are still open. That includes the solo encounter Archimonde's Fall and the final ritual tied to The Wild King. Keep the staff and vessels until those steps are known. This card finishes when Taldramir, the Whispering Wood is in your bags.", 258912),
        }, {
            after = { 95057 },
            doneItem = 266153,
            note = "Steps after Undying Leaves and turning in the six vessels, including Archimonde's Fall and the ritual tied to The Wild King, are still unconfirmed/WIP in the community as of December 2026.",
        }),
    },
})

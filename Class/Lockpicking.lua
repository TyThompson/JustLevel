-- Rogue Lockpicking. No Forever quest teaches Pick Lock; class trainers do.
-- The level 16 class jobs are the first locks. Later steps are the practice
-- locks for each skill band. Places and lock requirements are Forever
-- community data from thott.bot. Lockpicking has no rank trainers.

local pin = JustLevelAttune.Pin
local step = JustLevelAttune.Step
local quest = JustLevelAttune.Quest
local publish = JustLevelAttune.Define

local A = "A"
local H = "H"

local KERYN = pin(1429, 0.439, 0.659, "Keryn Sylvius", 917, A)
local HOGRAL = pin(1426, 0.476, 0.526, "Hogral Bakkan", 1234, A)
local HULFDAN = pin(1455, 0.520, 0.148, "Hulfdan Blackbeard", 5165, A)
local JANNOK = pin(1438, 0.564, 0.601, "Jannok Breezesong", 3599, A)
local ERION = pin(1457, 0.345, 0.259, "Erion Shadewhisper", 4214, A)
local RENZIK = pin(1453, 0.783, 0.711, "Renzik \"The Shiv\"", 6946, A)
local TONY = pin(1453, 0.803, 0.686, "Lord Tony Romano", 13283, A)
local LUCIUS = pin(1433, 0.230, 0.520, "Lucius", 6966, A)
local MILL = pin(1433, 0.470, 0.447, "Lucius's Lockbox", nil, A)
local EVERSTILL = pin(1433, 0.374, 0.580, "Waterlogged Footlocker", nil, A)

local KAPLAK = pin(1411, 0.520, 0.437, "Kaplak", 3170, H)
local MENNET = pin(1458, 0.835, 0.691, "Mennet Carkad", 6467, H)
local SHENTHUL = pin(1454, 0.430, 0.537, "Shenthul", 3401, H)
local ZANDO = pin(1454, 0.427, 0.530, "Zando'zan", 3402, H)
local WRENIX = pin(1413, 0.631, 0.363, "Wrenix the Wretched", 7161, H)
local RAZOR = pin(1413, 0.650, 0.454, "Buccaneer's Strongbox", nil, H)
local JEWEL = pin(1413, 0.650, 0.454, "The Jewel of the Southsea", nil, H)
local FENWICK = pin(1421, 0.596, 0.339, "Fenwick Thatros", 6570, H)
local AMBERMILL = pin(1421, 0.637, 0.652, "Ambermill Strongbox", nil, H)
local ZORAM = pin(1440, 0.136, 0.161, "Waterlogged Footlocker", nil, H)

local WETLANDS = pin(1437, 0.215, 0.337, "Battered Footlocker", nil, A)
local STONETALON = pin(1442, 0.639, 0.532, "Battered Footlocker", nil, H)
local HILLSBRAD = pin(1424, 0.789, 0.455, "Battered Footlocker", nil)
local ANGOR = pin(1418, 0.417, 0.286, "Battered Footlocker", nil)
local ANGOR_DENTED = pin(1418, 0.412, 0.281, "Dented Footlocker", nil)
local SLAG = pin(1427, 0.434, 0.310, "Dented Footlocker", nil)
local RIGGER = pin(1446, 0.736, 0.467, "Dented Footlocker", nil)

publish({
    id = "lockpicking",
    group = "Rogue",
    name = "Lockpicking",
    blurb = "Level 16 · Rogue · Pick Lock and skill bands",
    search = "Lockpicking Pick Lock Thieves' Tools Practice Lockbox Lucius Alther's Mill Buccaneer's Strongbox Zoram Strand Waterlogged Footlocker",
    aliases = { "lockpicking", "pick lock", "thieves tools", "practice lock", "zoram strand", "waterlogged footlocker" },
    icon = "Interface\\Icons\\Spell_Nature_MoonKey",
    class = "ROGUE",
    lockpick = true,
    level = 16,
    quests = {
        quest(-63301, "Pick Lock", 16, TONY, TONY, nil, {
            faction = "Alliance",
            needLearned = true,
            note = "No class quest teaches Lockpicking. Learn Pick Lock from Lord Tony Romano at SI:7, or from any rogue trainer. Carry Thieves' Tools.",
        }),
        quest(-63302, "Pick Lock", 16, SHENTHUL, SHENTHUL, nil, {
            faction = "Horde",
            needLearned = true,
            note = "No class quest teaches Lockpicking. Learn Pick Lock from Shenthul in the Cleft of Shadow, or from any rogue trainer. Carry Thieves' Tools.",
        }),
        quest(2300, "SI:7", 16, KERYN, RENZIK, nil, {
            faction = "Alliance",
            races = { "Human", "Skyborne" },
            closedBy = { 2281 },
            note = "Travel to Stormwind and seek out Renzik \"The Shiv.\"",
        }),
        quest(2299, "To Hulfdan!", 16, HOGRAL, HULFDAN, nil, {
            faction = "Alliance",
            races = { "Dwarf", "Gnome" },
            closedBy = { 2281 },
            note = "Travel to Ironforge and speak with Hulfdan Blackbeard.",
        }),
        quest(2298, "Kingly Shakedown", 16, HULFDAN, RENZIK, nil, {
            faction = "Alliance",
            races = { "Dwarf", "Gnome" },
            after = { 2299 },
            closedBy = { 2281 },
            note = "Travel to Stormwind and seek out Renzik \"The Shiv.\"",
        }),
        quest(2259, "Erion Shadewhisper", 16, JANNOK, ERION, nil, {
            faction = "Alliance",
            races = { "NightElf" },
            closedBy = { 2281 },
            note = "Contact Erion Shadewhisper in Darnassus.",
        }),
        quest(2260, "Erion's Behest", 16, ERION, RENZIK, nil, {
            faction = "Alliance",
            races = { "NightElf" },
            after = { 2259 },
            closedBy = { 2281 },
            note = "Travel to Stormwind and seek council with Renzik \"The Shiv.\"",
        }),
        quest(2281, "Redridge Rendezvous", 16, RENZIK, LUCIUS, nil, {
            faction = "Alliance",
            after = { 2300, 2298, 2260 },
            afterAny = true,
            note = "Venture forth to Lakeshire in the Redridge Mountains and speak with Lucius.",
        }),
        quest(2282, "Alther's Mill", 16, LUCIUS, LUCIUS, {
            step("object", 1433, 0.470, 0.447, "Lucius's Lockbox",
                "Pick the Practice Lockboxes in Alther's Mill until Lockpicking reaches 25, then open Lucius's Lockbox for the Token of Thievery."),
        }, {
            faction = "Alliance",
            questLevel = 20,
            after = { 2281 },
            note = "Open Lucius's Lockbox, recover the Token of Thievery and return it to Lucius in Lakeshire. Lucius's Lockbox needs Lockpicking 25.",
        }),
        quest(2380, "To Orgrimmar!", 16, KAPLAK, SHENTHUL, nil, {
            faction = "Horde",
            races = { "Orc", "Troll", "Skyborne" },
            closedBy = { 2379 },
            note = "Speak with Shenthul at the Cleft of Shadow in Orgrimmar.",
        }),
        quest(2378, "Find the Shattered Hand", 16, MENNET, SHENTHUL, nil, {
            faction = "Horde",
            races = { "Scourge" },
            closedBy = { 2379 },
            note = "Journey to Orgrimmar and speak with Shenthul at the Cleft of Shadow.",
        }),
        quest(2379, "Zando'zan", 16, SHENTHUL, ZANDO, nil, {
            faction = "Horde",
            after = { 2378, 2380 },
            afterAny = true,
            note = "Speak with Zando'zan at the Cleft of Shadow.",
        }),
        quest(2382, "Wrenix of Ratchet", 16, ZANDO, WRENIX, nil, {
            faction = "Horde",
            after = { 2379 },
            note = "Travel to Ratchet and speak with Wrenix the Wretched.",
        }),
        quest(2381, "Plundering the Plunderers", 16, WRENIX, WRENIX, {
            step("object", 1413, 0.650, 0.454, "Buccaneer's Strongbox",
                "Pick the Buccaneer's Strongboxes on the Tide Razor until Lockpicking reaches 25. Take Thieves' Tools and an E.C.A.C. from Wrenix's Gizmotronic Apparatus."),
            step("object", 1413, 0.650, 0.454, "The Jewel of the Southsea",
                "Open The Jewel of the Southsea. It needs Lockpicking 25. Use the E.C.A.C. on Polly and loot the Southsea Treasure."),
        }, {
            faction = "Horde",
            questLevel = 18,
            after = { 2382 },
            note = "Bring the Southsea Treasure back to Wrenix the Wretched in Ratchet.",
        }),
        quest(1998, "Fenwick Thatros", 16, MENNET, MENNET, {
            step("kill", 1421, 0.596, 0.339, "Fenwick Thatros",
                "Kill Fenwick Thatros on the old dock in Silverpine Forest and take his head."),
        }, {
            faction = "Horde",
            races = { "Scourge" },
            note = "Kill Fenwick Thatros and bring his head back to Mennet Carkad in the Rogues' Quarter of the Undercity.",
        }),
        quest(1999, "Tools of the Trade", 16, MENNET, MENNET, {
            step("object", 1421, 0.637, 0.652, "Ambermill Strongbox",
                "Open the Ambermill Strongbox upstairs in Ambermill. Any Lockpicking opens it. Carry Thieves' Tools."),
        }, {
            faction = "Horde",
            races = { "Scourge" },
            questLevel = 20,
            after = { 1998 },
            note = "Find the Dalaran Status Report and return it to Mennet Carkad.",
        }),
        -- Suggested levels are area mob levels around the boxes (Forever
        -- community data), not the skill-cap character level for that band.
        quest(-63310, "Lockpicking 1-100", 19, nil, nil, {
            step("object", 1433, 0.470, 0.447, "Practice Lockbox",
                "Pick the Practice Lockboxes in Alther's Mill, Redridge, until Lockpicking 80-100. Lucius's Lockbox needs 25. Most players finish these starter locks before Zoram Strand."),
        }, {
            faction = "Alliance",
            starterPractice = true,
            skillBelow = 100,
            note = "Lockpicking trains at level 16. Max skill is 5 times character level, so level 16 allows 80 and level 20 allows 100. Greater Tarantulas around Alther's Mill are about 18–20.",
        }),
        quest(-63320, "Lockpicking 1-100", 14, nil, nil, {
            step("object", 1413, 0.650, 0.454, "Buccaneer's Strongbox",
                "Pick the Buccaneer's Strongboxes on the Tide Razor south of Ratchet until Lockpicking 80-100. Most players finish these starter locks before Zoram Strand."),
        }, {
            faction = "Horde",
            starterPractice = true,
            skillBelow = 100,
            note = "Lockpicking trains at level 16. Max skill is 5 times character level, so level 16 allows 80 and level 20 allows 100. Southsea Freebooters on the Tide Razor are about 12–14.",
        }),
        quest(-63321, "Lockpicking on Zoram Strand", 20, nil, nil, {
            step("object", 1440, 0.136, 0.161, "Waterlogged Footlocker",
                "Waterlogged Footlockers on the strand. Shore chests open at 70–80, deeper ones at 110. Mobs here average 18–22. Stay until 150."),
        }, {
            zoramRoute = true,
            needSkill = 100,
            skillBelow = 150,
            note = "After the starter lockboxes, Zoram Strand carries Lockpicking from about 100 through 150. A rogue already on the strand stays there instead of traveling to the starter locks.",
        }),
        quest(-63311, "Lockpicking 70-110", 20, nil, nil, {
            step("object", 1433, 0.374, 0.580, "Waterlogged Footlocker",
                "Lake Everstill in Redridge also has Waterlogged Footlockers. They need Lockpicking 70. Murlocs around the lake are about 19–20."),
        }, {
            faction = "Alliance",
            awayPractice = true,
            needSkill = 100,
            skillBelow = 110,
        }),
        quest(-63312, "Lockpicking 110-150", 24, nil, nil, {
            step("object", 1437, 0.215, 0.337, "Battered Footlocker",
                "Pick Battered Footlockers in the Wetlands. They need Lockpicking 110. Bluegill murlocs there are about 20–25."),
            step("object", 1424, 0.789, 0.455, "Battered Footlocker",
                "Battered Footlockers in Hillsbrad Foothills also need Lockpicking 110. Syndicate around Durnholde are about 20–22."),
        }, {
            faction = "Alliance",
            awayPractice = true,
            needSkill = 110,
            skillBelow = 150,
        }),
        quest(-63322, "Lockpicking 110-150", 21, nil, nil, {
            step("object", 1442, 0.639, 0.532, "Battered Footlocker",
                "Pick Battered Footlockers in Stonetalon Mountains. They need Lockpicking 110. Venture Co. around Windshear Crag are about 19–20."),
            step("object", 1424, 0.789, 0.455, "Battered Footlocker",
                "Battered Footlockers in Hillsbrad Foothills also need Lockpicking 110. Syndicate around Durnholde are about 20–22."),
        }, {
            faction = "Horde",
            awayPractice = true,
            needSkill = 110,
            skillBelow = 150,
        }),
        quest(-63313, "Lockpicking 150-175", 38, nil, nil, {
            step("object", 1418, 0.417, 0.286, "Battered Footlocker",
                "Pick Battered Footlockers at Angor Fortress, Badlands. They need Lockpicking 150. Shadowforge dwarves there are about 37–39."),
        }, {
            needSkill = 150,
            skillBelow = 175,
        }),
        quest(-63314, "Lockpicking 175-200", 38, nil, nil, {
            step("object", 1418, 0.412, 0.281, "Dented Footlocker",
                "Pick Dented Footlockers at Angor Fortress, Badlands. They need Lockpicking 175. Shadowforge dwarves there are about 37–39."),
        }, {
            needSkill = 175,
            skillBelow = 200,
        }),
        quest(-63315, "Lockpicking 200-225", 45, nil, nil, {
            step("object", 1427, 0.425, 0.537, "Dented Footlocker",
                "Pick Dented Footlockers in Searing Gorge. The lower gorge boxes need Lockpicking 200. Dark Iron slavers there are about 45–46."),
        }, {
            needSkill = 200,
            skillBelow = 225,
        }),
        quest(-63316, "Lockpicking 225-300", 46, nil, nil, {
            step("object", 1427, 0.434, 0.310, "Dented Footlocker",
                "Pick Dented Footlockers at the Slag Pit, Searing Gorge. They need Lockpicking 225. Dark Iron there are about 45–48."),
            step("object", 1446, 0.736, 0.467, "Dented Footlocker",
                "Or pick Dented Footlockers at Lost Rigger Cove, Tanaris. They need Lockpicking 225. Southsea pirates there are about 44–45."),
        }, {
            needSkill = 225,
            skillBelow = 300,
        }),
    },
})

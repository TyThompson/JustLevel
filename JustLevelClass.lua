-- Class quest chains for the guide window.
-- Each chain is the classic quests restricted to one class. The window
-- shows the chains for the character's class, faction, and race.
-- Each chain carries that class's icon. The guide list and the tab draw it
-- on the left of the name, the same place a profession icon sits.
-- A quest that cannot be picked up until the previous one is turned in
-- shares that quest's card. A spell or item the chain hands out is drawn
-- to the right of the class icon.
-- A chain with a folder sits in that folder under its class section.

JustLevelGuides = JustLevelGuides or {}

JustLevelGuides.CLASS = {
    {
        name = "Simple Letter", class = "WARRIOR", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3100, name = "Simple Letter", level = 1,
                starts = { map = 1429, x = 0.489, y = 0.416, where = "Marshal McBride", npcId = 197 },
                ends = { map = 1429, x = 0.502, y = 0.423, where = "Llane Beshere", npcId = 911 },
                note = "Read the Simple Letter and speak to Llane Beshere in Northshire Abbey.",
            },
        },
    },
    {
        name = "Simple Memorandum", class = "WARRIOR", faction = "Alliance", races = { "Gnome" },
        quests = {
            {
                id = 3112, name = "Simple Memorandum", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.288, y = 0.672, where = "Thran Khorman", npcId = 912 },
                note = "Read the Simple Memorandum and speak to Thran Khorman in Coldridge Valley.",
            },
        },
    },
    {
        name = "Simple Note", class = "WARRIOR", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 3091, name = "Simple Note", level = 1,
                starts = { map = 1412, x = 0.449, y = 0.771, where = "Grull Hawkwind", npcId = 2980 },
                ends = { map = 1412, x = 0.440, y = 0.761, where = "Harutt Thunderhorn", npcId = 3059 },
                note = "Read the Simple Note and speak to Harutt Thunderhorn in Camp Narache.",
            },
        },
    },
    {
        name = "Simple Parchment", class = "WARRIOR", faction = "Horde", races = { "Orc" },
        quests = {
            {
                id = 2383, name = "Simple Parchment", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.429, y = 0.694, where = "Frang", npcId = 3153 },
                note = "Read the Simple Parchment and speak to Frang in the Valley of Trials.",
            },
        },
    },
    {
        name = "Simple Rune", class = "WARRIOR", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 3106, name = "Simple Rune", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.288, y = 0.672, where = "Thran Khorman", npcId = 912 },
                note = "Read the Simple Rune and speak to Thran Khorman in Coldridge Valley.",
            },
        },
    },
    {
        name = "Simple Scroll", class = "WARRIOR", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 3095, name = "Simple Scroll", level = 1,
                starts = { map = 1420, x = 0.308, y = 0.662, where = "Shadow Priest Sarvis", npcId = 1569 },
                ends = { map = 1420, x = 0.327, y = 0.656, where = "Dannal Stern", npcId = 2119 },
                note = "Read the Simple Scroll and speak to Dannal Stern in Deathknell.",
            },
        },
    },
    {
        name = "Simple Sigil", class = "WARRIOR", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 3116, name = "Simple Sigil", level = 1,
                starts = { map = 1438, x = 0.587, y = 0.443, where = "Conservator Ilthalaine", npcId = 2079 },
                ends = { map = 1438, x = 0.596, y = 0.384, where = "Alyissia", npcId = 3593 },
                note = "Read the Simple Sigil and speak to Alyissia in Shadowglen.",
            },
        },
    },
    {
        name = "Simple Tablet", class = "WARRIOR", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 3065, name = "Simple Tablet", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.429, y = 0.694, where = "Frang", npcId = 3153 },
                note = "Read the Simple Tablet and speak to Frang in the Valley of Trials.",
            },
        },
    },
    {
        name = "A Warrior's Training", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 1638, name = "A Warrior's Training", level = 10,
                starts = {
                    { map = 1429, x = 0.411, y = 0.658, where = "Lyria Du Lac", npcId = 913 },
                    { map = 1453, x = 0.785, y = 0.457, where = "Ilsa Corbin", npcId = 5480 },
                },
                ends = { map = 1453, x = 0.743, y = 0.373, where = "Harry Burlguard", npcId = 6089 },
                note = "Speak with Harry Burlguard.",
            },
        },
    },
    {
        name = "Dead-tooth Jack", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 1639, name = "Bartleby the Drunk", level = 10,
                starts = { map = 1453, x = 0.743, y = 0.373, where = "Harry Burlguard", npcId = 6089 },
                ends = { map = 1453, x = 0.738, y = 0.363, where = "Bartleby", npcId = 6090 },
                note = "Speak with Bartleby.",
            },
            {
                id = 1640, name = "Beat Bartleby", level = 10,
                starts = { map = 1453, x = 0.738, y = 0.363, where = "Bartleby", npcId = 6090 },
                ends = { map = 1453, x = 0.738, y = 0.363, where = "Bartleby", npcId = 6090 },
                note = "Beat Bartleby, then talk to him.",
            },
            {
                id = 1665, name = "Bartleby's Mug", level = 10,
                starts = { map = 1453, x = 0.738, y = 0.363, where = "Bartleby", npcId = 6090 },
                ends = { map = 1453, x = 0.743, y = 0.373, where = "Harry Burlguard", npcId = 6089 },
                note = "Bring Bartleby's Mug to Burlguard",
            },
            {
                id = 1666, name = "Marshal Haggard", level = 10,
                starts = { map = 1453, x = 0.743, y = 0.373, where = "Harry Burlguard", npcId = 6089 },
                ends = { map = 1429, x = 0.846, y = 0.694, where = "Marshal Haggard", npcId = 294 },
                note = "Speak with Marshal Haggard.",
            },
            {
                id = 1667, name = "Dead-tooth Jack", level = 10,
                starts = { map = 1429, x = 0.846, y = 0.694, where = "Marshal Haggard", npcId = 294 },
                ends = { map = 1429, x = 0.846, y = 0.694, where = "Marshal Haggard", npcId = 294 },
                note = "Retrieve Haggard's Badge from Dead-tooth Jack's camp, and return to Marshal Haggard.",
            },
        },
    },
    {
        name = "Elanaria", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 1684, name = "Elanaria", level = 10,
                starts = {
                    { map = 1438, x = 0.559, y = 0.588, where = "Moon Priestess Amara", npcId = 2151 },
                    { map = 1438, x = 0.562, y = 0.592, where = "Kyra Windblade", npcId = 3598 },
                    { map = 1439, x = 0.390, y = 0.436, where = "Sentinel Elissa Starbreeze", npcId = 3657 },
                },
                ends = {
                    { map = 1438, x = 0.291, y = 0.541, where = "Elanaria", npcId = 4088 },
                    { map = 1457, x = 0.573, y = 0.346, where = "Elanaria", npcId = 4088 },
                },
                note = "Speak with Elanaria.",
            },
        },
    },
    {
        name = "Forged Steel", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1498, name = "Path of Defense", level = 10,
                starts = { map = 1413, x = 0.614, y = 0.211, where = "Uzzek", npcId = 5810 },
                ends = { map = 1413, x = 0.614, y = 0.211, where = "Uzzek", npcId = 5810 },
                note = "Bring 5 Singed Scales to Uzzek at Far Watch Post in the Barrens.",
            },
            {
                id = 1502, name = "Thun'grim Firegaze", level = 10,
                starts = { map = 1413, x = 0.614, y = 0.211, where = "Uzzek", npcId = 5810 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                note = "Speak with Thun'grim Firegaze in the Barrens.",
            },
            {
                id = 1503, name = "Forged Steel", level = 10,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                note = "Bring the Forged Steel Bars to Thun'grim Firegaze in the Barrens.",
            },
        },
    },
    {
        name = "Grey Iron Weapons", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 1678, name = "Vejrek", level = 10, questLevel = 11,
                starts = { map = 1455, x = 0.708, y = 0.903, where = "Muren Stormpike", npcId = 6114 },
                ends = { map = 1455, x = 0.708, y = 0.903, where = "Muren Stormpike", npcId = 6114 },
                note = "Bring Vejrek's Head to Muren Stormpike in Ironforge.",
            },
            {
                id = 1680, name = "Tormus Deepforge", level = 10, questLevel = 11,
                starts = { map = 1455, x = 0.708, y = 0.903, where = "Muren Stormpike", npcId = 6114 },
                ends = { map = 1455, x = 0.486, y = 0.425, where = "Tormus Deepforge", npcId = 6031 },
                note = "Speak with Tormus Deepforge.",
            },
            {
                id = 1681, name = "Ironband's Compound", level = 10, questLevel = 11,
                starts = { map = 1455, x = 0.486, y = 0.425, where = "Tormus Deepforge", npcId = 6031 },
                ends = { map = 1455, x = 0.486, y = 0.425, where = "Tormus Deepforge", npcId = 6031 },
                note = "Bring a load of Umbral Ore to Tormus Deepforge in Ironforge.",
            },
            {
                id = 1682, name = "Grey Iron Weapons", level = 10,
                starts = { map = 1455, x = 0.486, y = 0.425, where = "Tormus Deepforge", npcId = 6031 },
                ends = { map = 1455, x = 0.486, y = 0.425, where = "Tormus Deepforge", npcId = 6031 },
            },
        },
    },
    {
        name = "Heirloom Weapon", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1819, name = "Ulag the Cleaver", level = 10,
                starts = { map = 1420, x = 0.582, y = 0.514, where = "Deathguard Dillinger", npcId = 1496 },
                ends = { map = 1420, x = 0.582, y = 0.514, where = "Deathguard Dillinger", npcId = 1496 },
                objectives = {
                    { kind = "kill", where = "Ulag the Cleaver", detail = "Kill Ulag the Cleaver, then speak with Deathguard Dillinger." },
                },
            },
            {
                id = 1820, name = "Speak with Coleman", level = 10,
                starts = { map = 1420, x = 0.582, y = 0.514, where = "Deathguard Dillinger", npcId = 1496 },
                ends = { map = 1420, x = 0.617, y = 0.523, where = "Coleman Farthing", npcId = 1500 },
                note = "Speak with Coleman Farthing.",
            },
            {
                id = 1821, name = "Agamand Heirlooms", level = 10, questLevel = 11,
                starts = { map = 1420, x = 0.617, y = 0.523, where = "Coleman Farthing", npcId = 1500 },
                ends = { map = 1420, x = 0.617, y = 0.523, where = "Coleman Farthing", npcId = 1500 },
            },
            {
                id = 1822, name = "Heirloom Weapon", level = 10, questLevel = 11,
                starts = { map = 1420, x = 0.617, y = 0.523, where = "Coleman Farthing", npcId = 1500 },
                ends = { map = 1420, x = 0.617, y = 0.523, where = "Coleman Farthing", npcId = 1500 },
            },
        },
    },
    {
        name = "Muren Stormpike", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 1679, name = "Muren Stormpike", level = 10,
                starts = { map = 1426, x = 0.474, y = 0.526, where = "Granis Swiftaxe", npcId = 1229 },
                ends = { map = 1455, x = 0.708, y = 0.903, where = "Muren Stormpike", npcId = 6114 },
                note = "Speak with Muren Stormpike.",
            },
        },
    },
    {
        name = "Speak with Dillinger", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1818, name = "Speak with Dillinger", level = 10,
                starts = { map = 1420, x = 0.619, y = 0.525, where = "Austil de Mon", npcId = 2131 },
                ends = { map = 1420, x = 0.582, y = 0.514, where = "Deathguard Dillinger", npcId = 1496 },
                note = "Speak with Deathguard Dillinger in Brill.",
            },
        },
    },
    {
        name = "Veteran Uzzek", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1505, name = "Veteran Uzzek", level = 10,
                starts = {
                    { map = 1412, x = 0.495, y = 0.606, where = "Krang Stonehoof", npcId = 3063 },
                    { map = 1411, x = 0.542, y = 0.425, where = "Tarshaw Jaggedscar", npcId = 3169 },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354 },
                },
                ends = { map = 1413, x = 0.614, y = 0.211, where = "Uzzek", npcId = 5810 },
                note = "Speak with Uzzek at Far Watch Post.",
            },
        },
    },
    {
        name = "Weapons of Elunite", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 1683, name = "Vorlus Vilehoof", level = 10,
                starts = {
                    { map = 1438, x = 0.291, y = 0.541, where = "Elanaria", npcId = 4088 },
                    { map = 1457, x = 0.573, y = 0.346, where = "Elanaria", npcId = 4088 },
                },
                ends = {
                    { map = 1438, x = 0.291, y = 0.541, where = "Elanaria", npcId = 4088 },
                    { map = 1457, x = 0.573, y = 0.346, where = "Elanaria", npcId = 4088 },
                },
                note = "Bring the Horn of Vorlus to Elanaria in Darnassus.",
            },
            {
                id = 1686, name = "The Shade of Elura", level = 10,
                starts = {
                    { map = 1438, x = 0.291, y = 0.541, where = "Elanaria", npcId = 4088 },
                    { map = 1457, x = 0.573, y = 0.346, where = "Elanaria", npcId = 4088 },
                },
                ends = {
                    { map = 1438, x = 0.291, y = 0.541, where = "Elanaria", npcId = 4088 },
                    { map = 1457, x = 0.573, y = 0.346, where = "Elanaria", npcId = 4088 },
                },
                note = "Bring 8 loads of Elunite Ore and the Medallion of Elura to Elanaria in Darnassus.",
            },
            {
                id = 1692, name = "Smith Mathiel", level = 10,
                starts = {
                    { map = 1438, x = 0.291, y = 0.541, where = "Elanaria", npcId = 4088 },
                    { map = 1457, x = 0.573, y = 0.346, where = "Elanaria", npcId = 4088 },
                },
                ends = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
                note = "Bring the Case of Elunite to Smith Mathiel.",
            },
            {
                id = 1693, name = "Weapons of Elunite", level = 10,
                starts = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
                ends = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
            },
        },
    },
    {
        name = "Brutal Gauntlets", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1823, name = "Speak with Ruga", level = 20,
                starts = {
                    { map = 1412, x = 0.414, y = 0.346, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1456, x = 0.572, y = 0.874, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354 },
                    { map = 1420, x = 0.579, y = 0.687, where = "Baltus Fowler", npcId = 4595 },
                    { map = 1458, x = 0.474, y = 0.173, where = "Baltus Fowler", npcId = 4595 },
                },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Speak with Ruga Ragetotem.",
            },
            {
                id = 1824, name = "Trial at the Field of Giants", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Bring 5 twitching antennae to Ruga Ragetotem at Camp Taurajo",
            },
            {
                id = 1825, name = "Speak with Thun'grim", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                note = "Speak with Thun'grim Firegaze in the Barrens.",
            },
            {
                id = 1838, name = "Brutal Armor", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
            },
            {
                id = 1839, name = "Ula'elek and the Brutal Gauntlets", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1411, x = 0.563, y = 0.743, where = "Ula'elek", npcId = 6408 },
                note = "Speak with Ula'elek in Durotar.",
            },
            {
                id = 1842, name = "Satyr Hooves", level = 20, questLevel = 30,
                starts = { map = 1411, x = 0.563, y = 0.743, where = "Ula'elek", npcId = 6408 },
                ends = { map = 1411, x = 0.563, y = 0.743, where = "Ula'elek", npcId = 6408 },
                note = "Bring 7 Uncloven Satyr Hooves to Ula'elek at Sen'jin Village in Durotar",
            },
            {
                id = 1843, name = "Brutal Gauntlets", level = 20, questLevel = 30,
                starts = { map = 1411, x = 0.563, y = 0.743, where = "Ula'elek", npcId = 6408 },
                ends = { map = 1411, x = 0.563, y = 0.743, where = "Ula'elek", npcId = 6408 },
            },
        },
    },
    {
        name = "Brutal Hauberk", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1823, name = "Speak with Ruga", level = 20,
                starts = {
                    { map = 1412, x = 0.414, y = 0.346, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1456, x = 0.572, y = 0.874, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354 },
                    { map = 1420, x = 0.579, y = 0.687, where = "Baltus Fowler", npcId = 4595 },
                    { map = 1458, x = 0.474, y = 0.173, where = "Baltus Fowler", npcId = 4595 },
                },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Speak with Ruga Ragetotem.",
            },
            {
                id = 1824, name = "Trial at the Field of Giants", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Bring 5 twitching antennae to Ruga Ragetotem at Camp Taurajo",
            },
            {
                id = 1825, name = "Speak with Thun'grim", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                note = "Speak with Thun'grim Firegaze in the Barrens.",
            },
            {
                id = 1838, name = "Brutal Armor", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
            },
            {
                id = 1848, name = "Brutal Hauberk", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
            },
        },
    },
    {
        name = "Brutal Helm", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1823, name = "Speak with Ruga", level = 20,
                starts = {
                    { map = 1412, x = 0.414, y = 0.346, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1456, x = 0.572, y = 0.874, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354 },
                    { map = 1420, x = 0.579, y = 0.687, where = "Baltus Fowler", npcId = 4595 },
                    { map = 1458, x = 0.474, y = 0.173, where = "Baltus Fowler", npcId = 4595 },
                },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Speak with Ruga Ragetotem.",
            },
            {
                id = 1824, name = "Trial at the Field of Giants", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Bring 5 twitching antennae to Ruga Ragetotem at Camp Taurajo",
            },
            {
                id = 1825, name = "Speak with Thun'grim", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                note = "Speak with Thun'grim Firegaze in the Barrens.",
            },
            {
                id = 1838, name = "Brutal Armor", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
            },
            {
                id = 1840, name = "Orm Stonehoof and the Brutal Helm", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = {
                    { map = 1412, x = 0.377, y = 0.282, where = "Orm Stonehoof", npcId = 6410 },
                    { map = 1456, x = 0.389, y = 0.560, where = "Orm Stonehoof", npcId = 6410 },
                },
                note = "Speak with Orm Stonehoof in Thunder Bluff.",
            },
            {
                id = 1844, name = "Chimaeric Horn", level = 20, questLevel = 30,
                starts = {
                    { map = 1412, x = 0.377, y = 0.282, where = "Orm Stonehoof", npcId = 6410 },
                    { map = 1456, x = 0.389, y = 0.560, where = "Orm Stonehoof", npcId = 6410 },
                },
                ends = {
                    { map = 1412, x = 0.377, y = 0.282, where = "Orm Stonehoof", npcId = 6410 },
                    { map = 1456, x = 0.389, y = 0.560, where = "Orm Stonehoof", npcId = 6410 },
                },
                note = "Bring a Galvanized Horn to Orm Stonehoof in Thunder Bluff.",
            },
            {
                id = 1845, name = "Brutal Helm", level = 20, questLevel = 30,
                starts = {
                    { map = 1412, x = 0.377, y = 0.282, where = "Orm Stonehoof", npcId = 6410 },
                    { map = 1456, x = 0.389, y = 0.560, where = "Orm Stonehoof", npcId = 6410 },
                },
                ends = {
                    { map = 1412, x = 0.377, y = 0.282, where = "Orm Stonehoof", npcId = 6410 },
                    { map = 1456, x = 0.389, y = 0.560, where = "Orm Stonehoof", npcId = 6410 },
                },
            },
        },
    },
    {
        name = "Brutal Legguards", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 1823, name = "Speak with Ruga", level = 20,
                starts = {
                    { map = 1412, x = 0.414, y = 0.346, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1456, x = 0.572, y = 0.874, where = "Torm Ragetotem", npcId = 3041 },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354 },
                    { map = 1420, x = 0.579, y = 0.687, where = "Baltus Fowler", npcId = 4595 },
                    { map = 1458, x = 0.474, y = 0.173, where = "Baltus Fowler", npcId = 4595 },
                },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Speak with Ruga Ragetotem.",
            },
            {
                id = 1824, name = "Trial at the Field of Giants", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                note = "Bring 5 twitching antennae to Ruga Ragetotem at Camp Taurajo",
            },
            {
                id = 1825, name = "Speak with Thun'grim", level = 20,
                starts = { map = 1413, x = 0.447, y = 0.594, where = "Ruga Ragetotem", npcId = 6394 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                note = "Speak with Thun'grim Firegaze in the Barrens.",
            },
            {
                id = 1838, name = "Brutal Armor", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
            },
            {
                id = 1841, name = "Velora Nitely and the Brutal Legguards", level = 20, questLevel = 30,
                starts = { map = 1413, x = 0.572, y = 0.303, where = "Thun'grim Firegaze", npcId = 5878 },
                ends = { map = 1458, x = 0.621, y = 0.391, where = "Velora Nitely", npcId = 6411 },
                note = "Speak with Velora Nitely in the Undercity.",
            },
            {
                id = 1846, name = "Dragonmaw Shinbones", level = 20, questLevel = 30,
                starts = { map = 1458, x = 0.621, y = 0.391, where = "Velora Nitely", npcId = 6411 },
                ends = { map = 1458, x = 0.621, y = 0.391, where = "Velora Nitely", npcId = 6411 },
                note = "Bring 8 Sturdy Dragonmaw Shinbones to Velora Nitely in the Undercity.",
            },
            {
                id = 1847, name = "Brutal Legguards", level = 20, questLevel = 30,
                starts = { map = 1458, x = 0.621, y = 0.391, where = "Velora Nitely", npcId = 6411 },
                ends = { map = 1458, x = 0.621, y = 0.391, where = "Velora Nitely", npcId = 6411 },
            },
        },
    },
    {
        name = "Grimand's Armor", class = "WARRIOR", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 1698, name = "Yorus Barleybrew", level = 20,
                starts = {
                    { map = 1453, x = 0.787, y = 0.458, where = "Wu Shen", npcId = 5479 },
                    { map = 1438, x = 0.295, y = 0.543, where = "Darnath Bladesinger", npcId = 7315 },
                    { map = 1457, x = 0.589, y = 0.353, where = "Darnath Bladesinger", npcId = 7315 },
                },
                ends = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                note = "Speak with Yorus Barleybrew.",
            },
            {
                id = 1699, name = "The Rethban Gauntlet", level = 20, questLevel = 22,
                starts = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                ends = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
            },
            {
                id = 1702, name = "The Shieldsmith", level = 20, questLevel = 22,
                starts = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                ends = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                note = "Bring the Cask of Scalder to Furen Longbeard.",
            },
            {
                id = 1701, name = "Fire Hardened Mail", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                ends = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                note = "Gather the materials Furen Longbeard requires, and bring them to him in Stormwind.",
            },
            {
                id = 1700, name = "Grimand Elmore", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                ends = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                note = "Bring Furen's Notes to Grimand Elmore.",
            },
            {
                id = 1705, name = "Burning Blood", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                ends = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                note = "Bring 20 vials of Burning Blood and 1 Burning Rock to Grimand Elmore in Stormwind.",
            },
            {
                id = 1706, name = "Grimand's Armor", level = 20, questLevel = 30,
                starts = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                ends = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
            },
        },
    },
    {
        name = "Klockmort's Creation", class = "WARRIOR", faction = "Alliance", races = { "Dwarf", "Gnome" },
        quests = {
            {
                id = 1698, name = "Yorus Barleybrew", level = 20,
                starts = {
                    { map = 1453, x = 0.787, y = 0.458, where = "Wu Shen", npcId = 5479 },
                    { map = 1438, x = 0.295, y = 0.543, where = "Darnath Bladesinger", npcId = 7315 },
                    { map = 1457, x = 0.589, y = 0.353, where = "Darnath Bladesinger", npcId = 7315 },
                },
                ends = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                note = "Speak with Yorus Barleybrew.",
            },
            {
                id = 1699, name = "The Rethban Gauntlet", level = 20, questLevel = 22,
                starts = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                ends = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
            },
            {
                id = 1702, name = "The Shieldsmith", level = 20, questLevel = 22,
                starts = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                ends = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                note = "Bring the Cask of Scalder to Furen Longbeard.",
            },
            {
                id = 1701, name = "Fire Hardened Mail", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                ends = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                note = "Gather the materials Furen Longbeard requires, and bring them to him in Stormwind.",
            },
            {
                id = 1704, name = "Klockmort Spannerspan", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                ends = { map = 1455, x = 0.679, y = 0.461, where = "Klockmort Spannerspan", npcId = 6169 },
                note = "Bring Furen's Notes to Klockmort Spannerspan.",
            },
            {
                id = 1708, name = "Iron Coral", level = 20, questLevel = 29,
                starts = { map = 1455, x = 0.679, y = 0.461, where = "Klockmort Spannerspan", npcId = 6169 },
                ends = { map = 1455, x = 0.679, y = 0.461, where = "Klockmort Spannerspan", npcId = 6169 },
                note = "Bring 20 loads of Searing Coral to Klockmort Spannerspan in Ironforge.",
            },
            {
                id = 1709, name = "Klockmort's Creation", level = 20, questLevel = 30,
                starts = { map = 1455, x = 0.679, y = 0.461, where = "Klockmort Spannerspan", npcId = 6169 },
                ends = { map = 1455, x = 0.679, y = 0.461, where = "Klockmort Spannerspan", npcId = 6169 },
            },
        },
    },
    {
        name = "Mathiel's Armor", class = "WARRIOR", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 1698, name = "Yorus Barleybrew", level = 20,
                starts = {
                    { map = 1453, x = 0.787, y = 0.458, where = "Wu Shen", npcId = 5479 },
                    { map = 1438, x = 0.295, y = 0.543, where = "Darnath Bladesinger", npcId = 7315 },
                    { map = 1457, x = 0.589, y = 0.353, where = "Darnath Bladesinger", npcId = 7315 },
                },
                ends = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                note = "Speak with Yorus Barleybrew.",
            },
            {
                id = 1699, name = "The Rethban Gauntlet", level = 20, questLevel = 22,
                starts = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                ends = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
            },
            {
                id = 1702, name = "The Shieldsmith", level = 20, questLevel = 22,
                starts = { map = 1433, x = 0.266, y = 0.447, where = "Yorus Barleybrew", npcId = 6166 },
                ends = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                note = "Bring the Cask of Scalder to Furen Longbeard.",
            },
            {
                id = 1701, name = "Fire Hardened Mail", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                ends = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                note = "Gather the materials Furen Longbeard requires, and bring them to him in Stormwind.",
            },
            {
                id = 1703, name = "Mathiel", level = 20, questLevel = 28,
                starts = { map = 1453, x = 0.581, y = 0.165, where = "Furen Longbeard", npcId = 5413 },
                ends = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
                note = "Bring Furen's Notes to Mathiel.",
            },
            {
                id = 1710, name = "Sunscorched Shells", level = 20, questLevel = 30,
                starts = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
                ends = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
                note = "Bring 20 Sunscorched Shells to Mathiel in Darnassus.",
            },
            {
                id = 1711, name = "Mathiel's Armor", level = 20, questLevel = 30,
                starts = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
                ends = {
                    { map = 1438, x = 0.296, y = 0.564, where = "Mathiel", npcId = 6142 },
                    { map = 1457, x = 0.595, y = 0.454, where = "Mathiel", npcId = 6142 },
                },
            },
        },
    },
    {
        name = "Essence of the Exile", class = "WARRIOR",
        quests = {
            {
                id = 1718, name = "The Islander", level = 30,
                starts = {
                    { map = 1412, x = 0.414, y = 0.346, where = "Torm Ragetotem", npcId = 3041, fac = "H" },
                    { map = 1456, x = 0.572, y = 0.874, where = "Torm Ragetotem", npcId = 3041, fac = "H" },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354, fac = "H" },
                    { map = 1420, x = 0.579, y = 0.687, where = "Baltus Fowler", npcId = 4595, fac = "H" },
                    { map = 1458, x = 0.474, y = 0.173, where = "Baltus Fowler", npcId = 4595, fac = "H" },
                    { map = 1455, x = 0.703, y = 0.907, where = "Kelv Sternhammer", npcId = 5113, fac = "A" },
                    { map = 1453, x = 0.787, y = 0.458, where = "Wu Shen", npcId = 5479, fac = "A" },
                },
                ends = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                note = "Speak with Klannoc Macleod.",
            },
            {
                id = 1719, name = "The Affray", level = 30,
                starts = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                ends = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                objectives = {
                    { kind = "kill", where = "Big Will", detail = "Kill Big Will, then speak to Klannoc Macleod on Fray Island." },
                },
            },
            {
                id = 1791, name = "The Windwatcher", level = 30,
                starts = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                note = "Speak with Bath'rah the Windwatcher.",
            },
            {
                id = 1712, name = "Cyclonian", level = 30, questLevel = 40,
                starts = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                note = "Bring the items on Bath'rah's Parchment to Bath'rah the Windwatcher in Alterac.",
            },
            {
                id = 1714, name = "Essence of the Exile", level = 30, questLevel = 37,
                starts = {
                    { map = 1416, x = 0.793, y = 0.668, where = "Bath'rah's Cauldron" },
                    { map = 1424, x = 0.783, y = 0.069, where = "Bath'rah's Cauldron" },
                },
                ends = {
                    { map = 1416, x = 0.793, y = 0.668, where = "Bath'rah's Cauldron" },
                    { map = 1424, x = 0.783, y = 0.069, where = "Bath'rah's Cauldron" },
                },
            },
        },
    },
    {
        name = "Whirlwind Weapon", class = "WARRIOR",
        quests = {
            {
                id = 1718, name = "The Islander", level = 30,
                starts = {
                    { map = 1412, x = 0.414, y = 0.346, where = "Torm Ragetotem", npcId = 3041, fac = "H" },
                    { map = 1456, x = 0.572, y = 0.874, where = "Torm Ragetotem", npcId = 3041, fac = "H" },
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354, fac = "H" },
                    { map = 1420, x = 0.579, y = 0.687, where = "Baltus Fowler", npcId = 4595, fac = "H" },
                    { map = 1458, x = 0.474, y = 0.173, where = "Baltus Fowler", npcId = 4595, fac = "H" },
                    { map = 1455, x = 0.703, y = 0.907, where = "Kelv Sternhammer", npcId = 5113, fac = "A" },
                    { map = 1453, x = 0.787, y = 0.458, where = "Wu Shen", npcId = 5479, fac = "A" },
                },
                ends = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                note = "Speak with Klannoc Macleod.",
            },
            {
                id = 1719, name = "The Affray", level = 30,
                starts = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                ends = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                objectives = {
                    { kind = "kill", where = "Big Will", detail = "Kill Big Will, then speak to Klannoc Macleod on Fray Island." },
                },
            },
            {
                id = 1791, name = "The Windwatcher", level = 30,
                starts = { map = 1413, x = 0.686, y = 0.492, where = "Klannoc Macleod", npcId = 6236 },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                note = "Speak with Bath'rah the Windwatcher.",
            },
            {
                id = 1712, name = "Cyclonian", level = 30, questLevel = 40,
                starts = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                note = "Bring the items on Bath'rah's Parchment to Bath'rah the Windwatcher in Alterac.",
            },
            {
                id = 1713, name = "The Summoning", level = 30, questLevel = 40,
                starts = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                note = "Bring the Whirlwind Heart to Bath'rah Windwatcher.",
            },
            {
                id = 1792, name = "Whirlwind Weapon", level = 30, questLevel = 40,
                starts = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176 },
                },
            },
        },
    },
    {
        name = "Voodoo Feathers", class = "WARRIOR",
        quests = {
            {
                id = 8417, name = "A Troubled Spirit", level = 50, questLevel = 52,
                starts = {
                    { map = 1454, x = 0.804, y = 0.324, where = "Sorek", npcId = 3354, fac = "H" },
                    { map = 1420, x = 0.578, y = 0.683, where = "Christoph Walker", npcId = 4593, fac = "H" },
                    { map = 1458, x = 0.469, y = 0.152, where = "Christoph Walker", npcId = 4593, fac = "H" },
                    { map = 1455, x = 0.703, y = 0.907, where = "Kelv Sternhammer", npcId = 5113, fac = "A" },
                    { map = 1453, x = 0.787, y = 0.458, where = "Wu Shen", npcId = 5479, fac = "A" },
                    { map = 1438, x = 0.295, y = 0.543, where = "Darnath Bladesinger", npcId = 7315, fac = "A" },
                    { map = 1457, x = 0.589, y = 0.353, where = "Darnath Bladesinger", npcId = 7315, fac = "A" },
                },
                ends = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
                note = "Speak with the Fallen Hero of the Horde at the entrance to the Blasted Lands.",
            },
            {
                id = 8423, name = "Warrior Kinship", level = 50, questLevel = 52,
                starts = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
                ends = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
                objectives = {
                    { kind = "kill", map = 1419, x = 0.550, y = 0.426, where = "Helboar", npcId = 5993, detail = "Kill 7 Helboar in the Blasted Lands and return to the Fallen Hero of the Horde." },
                },
            },
            {
                id = 8424, name = "War on the Shadowsworn", level = 50, questLevel = 52,
                starts = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
                ends = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
                objectives = {
                    { kind = "kill", map = 1419, x = 0.648, y = 0.337, where = "Shadowsworn Cultist", npcId = 6004, detail = "Kill Shadowsworn Cultist" },
                    { kind = "kill", map = 1419, x = 0.648, y = 0.337, where = "Shadowsworn Thug", npcId = 6005, detail = "Kill Shadowsworn Thug" },
                    { kind = "kill", map = 1419, x = 0.648, y = 0.337, where = "Shadowsworn Adept", npcId = 6006, detail = "Kill Shadowsworn Adept" },
                },
            },
            {
                id = 8425, name = "Voodoo Feathers", level = 50, questLevel = 52,
                starts = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
                ends = { map = 1435, x = 0.343, y = 0.661, where = "Fallen Hero of the Horde", npcId = 7572 },
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 8912, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8920-178", name = "An Earnest Proposition", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 8920, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8959-77", name = "Anthion's Parting Words", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 8959, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9022-178", name = "Anthion's Parting Words", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 9022, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Armaments of War", class = "WARRIOR",
        quests = {
            {
                id = 8316, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        name = "Just Compensation", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 8937, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Belt of Valor and a set of Gauntlets of Valor to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 8944, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Belt of Valor and a set of Gauntlets of Valor to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Paragons of Power: The Vindicator's Armguards", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8058, name = "Paragons of Power: The Vindicator's Armguards", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "WARRIOR", faction = "Alliance",
        quests = {
            {
                id = 9006, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Helm of Valor and Breastplate of Valor.",
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "WARRIOR", faction = "Horde",
        quests = {
            {
                id = 9013, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Helm of Valor and Breastplate of Valor.",
            },
        },
    },
    {
        name = "The Rage of Mugamba", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8041, name = "Strength of Mount Mugamba", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
            {
                id = 8042, name = "Strength of Mount Mugamba", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
            {
                id = 8043, name = "Strength of Mount Mugamba", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
            {
                id = 8044, name = "The Rage of Mugamba", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Drape of Unyielding Strength", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8557, name = "Drape of Unyielding Strength", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Dreadnaught Bracers", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9042, name = "Dreadnaught Bracers", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Breastplate", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9034, name = "Dreadnaught Breastplate", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Gauntlets", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9040, name = "Dreadnaught Gauntlets", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Helmet", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9037, name = "Dreadnaught Helmet", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Legplates", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9036, name = "Dreadnaught Legplates", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Pauldrons", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9038, name = "Dreadnaught Pauldrons", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Sabatons", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9039, name = "Dreadnaught Sabatons", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Dreadnaught Waistguard", class = "WARRIOR", folder = "Tier 0.5",
        quests = {
            {
                id = 9041, name = "Dreadnaught Waistguard", level = 60,
                starts = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
                ends = { map = 1423, x = 0.818, y = 0.581, where = "Korfax, Champion of the Light", npcId = 16112 },
            },
        },
    },
    {
        name = "Paragons of Power: The Vindicator's Belt", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8078, name = "Paragons of Power: The Vindicator's Belt", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Paragons of Power: The Vindicator's Breastplate", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8079, name = "Paragons of Power: The Vindicator's Breastplate", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Sickle of Unyielding Strength", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8558, name = "Sickle of Unyielding Strength", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Signet of Unyielding Strength", class = "WARRIOR", folder = "Tier 1.5",
        quests = {
            {
                id = 8556, name = "Signet of Unyielding Strength", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Consecrated Letter", class = "PALADIN", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3101, name = "Consecrated Letter", level = 1,
                starts = { map = 1429, x = 0.489, y = 0.416, where = "Marshal McBride", npcId = 197 },
                ends = { map = 1429, x = 0.504, y = 0.421, where = "Brother Sammuel", npcId = 925 },
                note = "Read the Consecrated Letter and speak to Brother Sammuel in Northshire Abbey.",
            },
        },
    },
    {
        name = "Consecrated Rune", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 3107, name = "Consecrated Rune", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.288, y = 0.683, where = "Bromos Grummner", npcId = 926 },
                note = "Read the Consecrated Rune and speak to Bromos Grummner in Coldridge Valley.",
            },
        },
    },
    {
        name = "A Difficult Path", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 98601, name = "A Difficult Path", level = 1,
                starts = { map = 1420, x = 0.308, y = 0.662, where = "Shadow Priest Sarvis", npcId = 1569 },
                ends = { map = 1420, x = 0.311, y = 0.664, where = "Aramis Hammerhand", npcId = 244808 },
                note = "Read the Consecrated Scroll and speak to Aramis Hammerhand in the Deathknell church.",
            },
        },
    },
    {
        name = "Continue Your Training", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 90902, name = "Rediscovering the Light", level = 2,
                starts = { map = 1420, x = 0.311, y = 0.664, where = "Aramis Hammerhand", npcId = 244808 },
                ends = { map = 1420, x = 0.311, y = 0.664, where = "Aramis Hammerhand", npcId = 244808 },
                note = "Heal 5 Injured Deathguard around Deathknell with Holy Light.",
                objectives = {
                    { kind = "kill", where = "Injured Deathguard", detail = "Heal Injured Deathguard", map = 1420, x = 0.316, y = 0.658 },
                },
            },
            {
                id = 91208, name = "Coming to Terms", level = 4,
                starts = { map = 1420, x = 0.311, y = 0.664, where = "Aramis Hammerhand", npcId = 244808 },
                ends = { map = 1420, x = 0.311, y = 0.664, where = "Aramis Hammerhand", npcId = 244808 },
                note = "Find the Frightened Paladin west of the Deathknell church, offer aid, then defeat her.",
                objectives = {
                    { kind = "kill", where = "Frightened Paladin", detail = "Talk to then defeat Frightened Paladin", map = 1420, x = 0.277, y = 0.638 },
                },
            },
            {
                id = 91209, name = "Continue Your Training", level = 4,
                starts = { map = 1420, x = 0.311, y = 0.664, where = "Aramis Hammerhand", npcId = 244808 },
                ends = { map = 1420, x = 0.602, y = 0.527, where = "Shari Stilwell", npcId = 246152 },
                note = "Follow the road east to Brill and report to Shari Stilwell.",
            },
        },
    },
    {
        name = "The Symbol of Life", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 1646, name = "The Tome of Divinity", level = 12,
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
            {
                id = 1647, name = "The Tome of Divinity", level = 12,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                note = "Search the outer ring of Ironforge for John Turner.",
            },
            {
                id = 1648, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                ends = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                note = "Bring 10 Linen Cloth to John Turner in Ironforge.",
            },
            {
                id = 1778, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
            {
                id = 1779, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.235, y = 0.083, where = "Muiredon Battleforge", npcId = 6178 },
                note = "Take the Symbol of Life and speak to Muiredon Battleforge in Ironforge.",
            },
            {
                id = 1783, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.235, y = 0.083, where = "Muiredon Battleforge", npcId = 6178 },
                ends = { map = 1426, x = 0.783, y = 0.581, where = "Narm Faulk", npcId = 6177, fac = false },
                note = "Take the Symbol of Life and resurrect Narm Faulk in Dun Morogh.",
            },
            {
                id = 1789, name = "The Symbol of Life", level = 12,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
            },
        },
    },
    {
        name = "The Symbol of Life", class = "PALADIN", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 1642, name = "The Tome of Divinity", level = 12,
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1643, name = "The Tome of Divinity", level = 12,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                note = "Search the Trade District of Stormwind for Stephanie Turner.",
            },
            {
                id = 1644, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                ends = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                note = "Bring 10 Linen Cloth to Stephanie Turner in Stormwind.",
            },
            {
                id = 1780, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1781, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.386, y = 0.266, where = "Gazin Tenorm", npcId = 6173 },
                note = "Take the Symbol of Life to Gazin Tenorm in Stormwind.",
            },
            {
                id = 1786, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.386, y = 0.266, where = "Gazin Tenorm", npcId = 6173 },
                ends = { map = 1429, x = 0.726, y = 0.514, where = "Henze Faulk", npcId = 6172 },
                note = "Take the Symbol of Life and resurrect Henze Faulk in Elwynn.",
            },
            {
                id = 1790, name = "The Symbol of Life", level = 12,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
            },
        },
    },
    {
        name = "The Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 1641, name = "The Tome of Divinity", level = 12,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
            },
        },
    },
    {
        name = "The Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 1645, name = "The Tome of Divinity", level = 12,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
            },
        },
    },
    {
        name = "The Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 1646, name = "The Tome of Divinity", level = 12,
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
            {
                id = 1647, name = "The Tome of Divinity", level = 12,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                note = "Search the outer ring of Ironforge for John Turner.",
            },
            {
                id = 1648, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                ends = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                note = "Bring 10 Linen Cloth to John Turner in Ironforge.",
            },
            {
                id = 1778, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.233, y = 0.619, where = "John Turner", npcId = 6175 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
            {
                id = 1779, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.235, y = 0.083, where = "Muiredon Battleforge", npcId = 6178 },
                note = "Take the Symbol of Life and speak to Muiredon Battleforge in Ironforge.",
            },
            {
                id = 1783, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.235, y = 0.083, where = "Muiredon Battleforge", npcId = 6178 },
                ends = { map = 1426, x = 0.783, y = 0.581, where = "Narm Faulk", npcId = 6177, fac = false },
                note = "Take the Symbol of Life and resurrect Narm Faulk in Dun Morogh.",
            },
            {
                id = 1784, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1426, x = 0.783, y = 0.581, where = "Narm Faulk", npcId = 6177, fac = false },
                ends = { map = 1455, x = 0.235, y = 0.083, where = "Muiredon Battleforge", npcId = 6178 },
            },
            {
                id = 1785, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1455, x = 0.235, y = 0.083, where = "Muiredon Battleforge", npcId = 6178 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
        },
    },
    {
        name = "The Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 1642, name = "The Tome of Divinity", level = 12,
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1643, name = "The Tome of Divinity", level = 12,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                note = "Search the Trade District of Stormwind for Stephanie Turner.",
            },
            {
                id = 1644, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                ends = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                note = "Bring 10 Linen Cloth to Stephanie Turner in Stormwind.",
            },
            {
                id = 1780, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.571, y = 0.617, where = "Stephanie Turner", npcId = 6174 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1781, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.386, y = 0.266, where = "Gazin Tenorm", npcId = 6173 },
                note = "Take the Symbol of Life to Gazin Tenorm in Stormwind.",
            },
            {
                id = 1786, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.386, y = 0.266, where = "Gazin Tenorm", npcId = 6173 },
                ends = { map = 1429, x = 0.726, y = 0.514, where = "Henze Faulk", npcId = 6172 },
                note = "Take the Symbol of Life and resurrect Henze Faulk in Elwynn.",
            },
            {
                id = 1787, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1429, x = 0.726, y = 0.514, where = "Henze Faulk", npcId = 6172 },
                ends = { map = 1453, x = 0.386, y = 0.266, where = "Gazin Tenorm", npcId = 6173 },
            },
            {
                id = 1788, name = "The Tome of Divinity", level = 12, questLevel = 13,
                starts = { map = 1453, x = 0.386, y = 0.266, where = "Gazin Tenorm", npcId = 6173 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
        },
    },
    {
        name = "Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 2997, name = "Tome of Divinity", level = 12,
                starts = { map = 1426, x = 0.476, y = 0.521, where = "Azar Stronghammer", npcId = 1232 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
        },
    },
    {
        name = "Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 2998, name = "Tome of Divinity", level = 12,
                starts = { map = 1429, x = 0.411, y = 0.660, where = "Brother Wilhelm", npcId = 927 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
        },
    },
    {
        name = "Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 2999, name = "Tome of Divinity", level = 12,
                starts = { map = 1455, x = 0.231, y = 0.061, where = "Brandur Ironhammer", npcId = 5149 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge",
            },
        },
    },
    {
        name = "Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 3000, name = "Tome of Divinity", level = 12,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                note = "Speak to Tiza Battleforge in Ironforge.",
            },
        },
    },
    {
        name = "Tome of Divinity", class = "PALADIN", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3681, name = "Tome of Divinity", level = 12,
                starts = { map = 1455, x = 0.231, y = 0.061, where = "Brandur Ironhammer", npcId = 5149 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak with Duthorian Rall in Stormwind.",
            },
        },
    },
    {
        name = "A Lesson in Divinity", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 94427, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1458, x = 0.655, y = 0.375, where = "Tanis Alderwood", npcId = 257648 },
                note = "Speak to Tanis Alderwood in the Undercity Trade Quarter.",
            },
            {
                id = 94434, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1458, x = 0.655, y = 0.375, where = "Tanis Alderwood", npcId = 257648 },
                ends = { map = 1458, x = 0.655, y = 0.375, where = "Tanis Alderwood", npcId = 257648 },
                note = "Bring 10 Linen Cloth to Tanis Alderwood in the Undercity.",
            },
            {
                id = 94435, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1458, x = 0.655, y = 0.375, where = "Tanis Alderwood", npcId = 257648 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Return to Danitha Morr at Bandarion Keep for the Symbol of Life.",
            },
            {
                id = 94436, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1420, x = 0.219, y = 0.445, where = "Deathguard Billmuth", npcId = 257655 },
                note = "Speak with Deathguard Billmuth downstairs in Bandarion Keep.",
            },
            {
                id = 94438, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1420, x = 0.219, y = 0.445, where = "Deathguard Billmuth", npcId = 257655 },
                ends = { map = 1420, x = 0.867, y = 0.477, where = "Deathguard Falgan", npcId = 257663, fac = false },
                note = "Take the Symbol of Life and resurrect Deathguard Falgan at Venomweb Vale.",
            },
            {
                id = 94440, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1420, x = 0.867, y = 0.477, where = "Deathguard Falgan", npcId = 257663, fac = false },
                ends = { map = 1420, x = 0.219, y = 0.445, where = "Deathguard Billmuth", npcId = 257655 },
                note = "Retrieve the Scarlet Crusade Attack Plans from Scarlet Crusaders at Venomweb Vale.",
            },
            {
                id = 94441, name = "A Lesson in Divinity", level = 12,
                starts = { map = 1420, x = 0.219, y = 0.445, where = "Deathguard Billmuth", npcId = 257655 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Speak with Danitha Morr upstairs in Bandarion Keep to learn Redemption.",
            },
        },
    },
    {
        name = "Old Fire-Eye", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 91858, name = "Diplomatic Incident", level = 18, questLevel = 22,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                note = "Speak with Trevan Rol in the Sepulcher about the missing Earthen Ring travelers.",
            },
            {
                id = 91859, name = "A Curious Pair", level = 18, questLevel = 22,
                starts = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                ends = { map = 1421, x = 0.458, y = 0.419, where = "Deathguard Baldren", npcId = 259611 },
                note = "Ask Deathguard Baldren about the Earthen Ring travelers.",
            },
            {
                id = 91860, name = "A Grim Fate", level = 18, questLevel = 22,
                starts = { map = 1421, x = 0.458, y = 0.419, where = "Deathguard Baldren", npcId = 259611 },
                ends = { map = 1421, x = 0.650, y = 0.341, where = "Charred Remains" },
                note = "Investigate the pyre on Fenris Isle and examine the Charred Remains.",
            },
            {
                id = 91861, name = "Into Fenris Keep", level = 18, questLevel = 22,
                starts = { map = 1421, x = 0.650, y = 0.341, where = "Charred Remains" },
                ends = { map = 1421, x = 0.655, y = 0.233, where = "Lumina Windsinger", npcId = 248755 },
                note = "Search Fenris Keep for the missing Earthen Ring traveler.",
            },
            {
                id = 91862, name = "Lumina Windsinger", level = 18, questLevel = 22,
                starts = { map = 1421, x = 0.655, y = 0.233, where = "Lumina Windsinger", npcId = 248755 },
                ends = { map = 1421, x = 0.655, y = 0.233, where = "Lumina Windsinger", npcId = 248755 },
                note = "Loot the Fenris Isle Key from Rot Hide gnolls, then free Lumina before starting the escort.",
                objectives = {
                    { kind = "kill", where = "Rot Hide gnoll", detail = "Loot Fenris Isle Key", map = 1421, x = 0.658, y = 0.240 },
                },
            },
            {
                id = 96204, name = "The Windshaper's Wrath", level = 18, questLevel = 22,
                starts = { map = 1421, x = 0.655, y = 0.233, where = "Lumina Windsinger", npcId = 248755 },
                ends = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                note = "Escort Lumina Windsinger out of Fenris Keep, then meet her in the Sepulcher.",
            },
            {
                id = 95034, name = "The Debt", level = 18, questLevel = 24,
                starts = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                ends = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                note = "Hear Lumina's story through to the end in the Sepulcher.",
            },
            {
                id = 95036, name = "A Moon-Kissed Blade", level = 20, questLevel = 25,
                starts = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                ends = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                note = "Whitestone Oak Lumber (Deadmines, drops from goblins; need Trevan note in bag)\nEnchanted Silver Ingot (Shadowfang Keep, next to Arugal)\nPurified Kor Gem (Quest: Seeking the Kor Gem)\nTrevan's Weapon Notes (Trevan dialogue)",
                -- While this quest is in the log, the step aims at the material
                -- or the Kor Gem quest that is still missing.
                gather = {
                    notes = 267454,
                    lumber = 6994,
                    ingot = 267361,
                    gem = 272448,
                    corrupted = 6995,
                    korQuest = 95042,
                    korPickup = { map = 1440, x = 0.118, y = 0.345, where = "Ulric Frostveil", npcId = 259649 },
                    korHunt = { map = 1440, x = 0.136, y = 0.121, where = "Blackfathom naga" },
                    lumberPlace = { map = 1436, x = 0.425, y = 0.717, where = "The Deadmines" },
                    ingotPlace = { map = 1421, x = 0.448, y = 0.678, where = "Shadowfang Keep" },
                    notesPlace = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                },
            },
            {
                -- Available only while A Moon-Kissed Blade is in the log. The
                -- purified gem is required before that blade can be turned in.
                id = 95042, name = "Seeking the Kor Gem", level = 20, questLevel = 25,
                starts = { map = 1440, x = 0.118, y = 0.345, where = "Ulric Frostveil", npcId = 259649 },
                ends = { map = 1440, x = 0.118, y = 0.345, where = "Ulric Frostveil", npcId = 259649 },
                note = "Bring a Corrupted Kor Gem from the naga near Blackfathom Deeps to Ulric Frostveil at Zoram'gar Outpost.",
                objectives = {
                    { kind = "item", where = "Blackfathom naga", npcId = 4802, detail = "Loot a Corrupted Kor Gem from the naga near Blackfathom Deeps", map = 1440, x = 0.136, y = 0.121 },
                },
            },
            {
                id = 95111, name = "An Underrated Talent", level = 20, questLevel = 25,
                starts = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                ends = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                note = "Take Trevan's Bundle of Blacksmithing Materials to Ott in Tarren Mill.",
            },
            {
                id = 95125, name = "Ott's Masterwork", level = 20, questLevel = 25,
                starts = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                ends = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                note = "Watch Ott forge the blade, then speak with him again.",
            },
            {
                id = 95126, name = "The Moonsilver Blade", level = 20, questLevel = 25,
                starts = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                ends = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                note = "Return Ott's Masterwork to Trevan Rol for the Moonsilver Blade.",
            },
            {
                id = 95140, name = "Old Fire-Eye", level = 20, questLevel = 26,
                starts = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                ends = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                note = "Equip the Moonsilver Blade, slay Old Fire-Eye south of the Sepulcher, then return for Wolfsbane.",
                objectives = {
                    { kind = "kill", where = "Old Fire-Eye", npcId = 259897, detail = "Kill Old Fire-Eye", map = 1421, x = 0.479, y = 0.853 },
                },
            },
        },
    },
    {
        name = "Seeking the Kor Gem", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 95036, name = "A Moon-Kissed Blade", level = 20, questLevel = 25,
                starts = { map = 1421, x = 0.434, y = 0.410, where = "Lumina Windsinger", npcId = 259620 },
                ends = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                note = "Gather the materials Trevan needs for the blade.",
                gather = {
                    notes = 267454,
                    lumber = 6994,
                    ingot = 267361,
                    gem = 272448,
                    corrupted = 6995,
                    korQuest = 95042,
                    korPickup = { map = 1440, x = 0.118, y = 0.345, where = "Ulric Frostveil", npcId = 259649 },
                    korHunt = { map = 1440, x = 0.136, y = 0.121, where = "Blackfathom naga" },
                    lumberPlace = { map = 1436, x = 0.425, y = 0.717, where = "The Deadmines" },
                    ingotPlace = { map = 1421, x = 0.448, y = 0.678, where = "Shadowfang Keep" },
                    notesPlace = { map = 1421, x = 0.434, y = 0.411, where = "Trevan Rol", npcId = 248840 },
                },
            },
            {
                id = 95042, name = "Seeking the Kor Gem", level = 20, questLevel = 25,
                starts = { map = 1440, x = 0.118, y = 0.345, where = "Ulric Frostveil", npcId = 259649 },
                ends = { map = 1440, x = 0.118, y = 0.345, where = "Ulric Frostveil", npcId = 259649 },
                note = "Bring a Corrupted Kor Gem from the naga near Blackfathom Deeps to Ulric Frostveil at Zoram'gar Outpost.",
                objectives = {
                    { kind = "item", where = "Blackfathom naga", npcId = 4802, detail = "Loot a Corrupted Kor Gem from the naga near Blackfathom Deeps", map = 1440, x = 0.136, y = 0.121 },
                },
            },
        },
    },
    {
        name = "Bailor's Ore Shipment", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 1649, name = "The Tome of Valor", level = 20,
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1650, name = "The Tome of Valor", level = 20, questLevel = 23,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                note = "Find Daphne Stilwell in Westfall.",
            },
            {
                id = 1651, name = "The Tome of Valor", level = 20, questLevel = 25,
                starts = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                ends = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
            },
            {
                id = 1652, name = "The Tome of Valor", level = 20, questLevel = 25,
                starts = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1653, name = "The Test of Righteousness", level = 20, questLevel = 21,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                note = "Speak to Jordan Stilwell in Ironforge",
            },
            {
                id = 1654, name = "The Test of Righteousness", level = 20, questLevel = 22,
                starts = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
            },
            {
                id = 1655, name = "Bailor's Ore Shipment", level = 20, questLevel = 22,
                starts = { map = 1432, x = 0.360, y = 0.449, where = "Bailor Stonehand", npcId = 6241 },
                ends = { map = 1432, x = 0.360, y = 0.449, where = "Bailor Stonehand", npcId = 6241 },
                note = "Bring Jordan's Ore Shipment to Bailor Stonehand in Loch Modan.",
            },
        },
    },
    {
        name = "Seeking the Kor Gem", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 1649, name = "The Tome of Valor", level = 20,
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1650, name = "The Tome of Valor", level = 20, questLevel = 23,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                note = "Find Daphne Stilwell in Westfall.",
            },
            {
                id = 1651, name = "The Tome of Valor", level = 20, questLevel = 25,
                starts = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                ends = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
            },
            {
                id = 1652, name = "The Tome of Valor", level = 20, questLevel = 25,
                starts = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1653, name = "The Test of Righteousness", level = 20, questLevel = 21,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                note = "Speak to Jordan Stilwell in Ironforge",
            },
            {
                id = 1654, name = "The Test of Righteousness", level = 20, questLevel = 22,
                starts = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
            },
            {
                id = 1442, name = "Seeking the Kor Gem", level = 20, questLevel = 22,
                starts = { map = 1439, x = 0.374, y = 0.401, where = "Thundris Windweaver", npcId = 3649 },
                ends = { map = 1439, x = 0.374, y = 0.401, where = "Thundris Windweaver", npcId = 3649 },
                note = "Bring a Kor Gem to Thundris Windweaver in Darkshore.",
            },
        },
    },
    {
        name = "The Test of Righteousness", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 1649, name = "The Tome of Valor", level = 20,
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1650, name = "The Tome of Valor", level = 20, questLevel = 23,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                note = "Find Daphne Stilwell in Westfall.",
            },
            {
                id = 1651, name = "The Tome of Valor", level = 20, questLevel = 25,
                starts = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                ends = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
            },
            {
                id = 1652, name = "The Tome of Valor", level = 20, questLevel = 25,
                starts = { map = 1436, x = 0.417, y = 0.892, where = "Daphne Stilwell", npcId = 6182 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
            {
                id = 1653, name = "The Test of Righteousness", level = 20, questLevel = 21,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                note = "Speak to Jordan Stilwell in Ironforge",
            },
            {
                id = 1654, name = "The Test of Righteousness", level = 20, questLevel = 22,
                starts = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
            },
            {
                id = 1806, name = "The Test of Righteousness", level = 20, questLevel = 22,
                starts = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                ends = { map = 1426, x = 0.525, y = 0.369, where = "Jordan Stilwell", npcId = 6181 },
                note = "Wait for Jordan Stilwell to finish forging a weapon for you.",
            },
        },
    },
    {
        name = "The Tome of Valor", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 1793, name = "The Tome of Valor", level = 20,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
            },
        },
    },
    {
        name = "The Tome of Valor", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 1794, name = "The Tome of Valor", level = 20,
                starts = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
                ends = { map = 1455, x = 0.276, y = 0.122, where = "Tiza Battleforge", npcId = 6179 },
            },
        },
    },
    {
        name = "The Tome of Nobility", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 1661, name = "The Tome of Nobility", level = 40,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
        },
    },
    {
        name = "The Tome of Nobility", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 4485, name = "The Tome of Nobility", level = 40,
                starts = { map = 1453, x = 0.387, y = 0.328, where = "Arthur the Faithful", npcId = 5491 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
        },
    },
    {
        name = "The Tome of Nobility", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 4486, name = "The Tome of Nobility", level = 40,
                starts = { map = 1455, x = 0.231, y = 0.061, where = "Brandur Ironhammer", npcId = 5149 },
                ends = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                note = "Speak to Duthorian Rall in Stormwind.",
            },
        },
    },
    {
        name = "Report to Danitha", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 97022, name = "Report to Danitha", level = 40,
                starts = {
                    { map = 1458, x = 0.475, y = 0.150, where = "Garen Largo", npcId = 260093 },
                    { map = 1456, x = 0.254, y = 0.146, where = "Alodan the Hopeful", npcId = 246344 },
                },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Speak with Danitha Morr at Bandarion Keep.",
            },
        },
    },
    {
        name = "A Paladin's Steed", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 94971, name = "A Paladin's Steed", level = 40,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Speak with Danitha Morr to learn Summon Warhorse.",
            },
        },
    },
    {
        name = "Forging the Mightstone", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 8415, name = "Chillwind Point", level = 50, questLevel = 52,
                starts = {
                    { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                    { map = 1455, x = 0.231, y = 0.061, where = "Brandur Ironhammer", npcId = 5149 },
                },
                ends = { map = 1422, x = 0.427, y = 0.840, where = "Commander Ashlam Valorfist", npcId = 10838 },
                note = "Speak to Commander Ashlam Valorfist at Chillwind Point.",
            },
            {
                id = 8414, name = "Dispelling Evil", level = 50, questLevel = 52,
                starts = { map = 1422, x = 0.427, y = 0.840, where = "Commander Ashlam Valorfist", npcId = 10838 },
                ends = { map = 1422, x = 0.521, y = 0.833, where = "High Priest Thel'danis", npcId = 1854 },
            },
            {
                id = 8416, name = "Inert Scourgestones", level = 50, questLevel = 52,
                starts = { map = 1422, x = 0.521, y = 0.833, where = "High Priest Thel'danis", npcId = 1854 },
                ends = { map = 1422, x = 0.427, y = 0.840, where = "Commander Ashlam Valorfist", npcId = 10838 },
                note = "Bring the Inert Scourgestone to Commander Ashlan Valorfist in Chillwind Point.",
            },
            {
                id = 8418, name = "Forging the Mightstone", level = 50, questLevel = 52,
                starts = { map = 1422, x = 0.427, y = 0.840, where = "Commander Ashlam Valorfist", npcId = 10838 },
                ends = { map = 1422, x = 0.427, y = 0.840, where = "Commander Ashlam Valorfist", npcId = 10838 },
                note = "Bring the voodoo feathers to Ashlam Valorfist.",
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 8908, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8954-77", name = "Anthion's Parting Words", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 8954, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        name = "Armaments of War", class = "PALADIN",
        quests = {
            {
                id = 8376, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        name = "Just Compensation", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 8933, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Lightforge Belt and a set of Lightforge Gauntlets to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Paragons of Power: The Freethinker's Armguards", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8053, name = "Paragons of Power: The Freethinker's Armguards", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Paragons of Power: The Freethinker's Belt", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8054, name = "Paragons of Power: The Freethinker's Belt", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Paragons of Power: The Freethinker's Breastplate", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8055, name = "Paragons of Power: The Freethinker's Breastplate", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        id = "class-9002-77", name = "Saving the Best for Last", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 9002, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Lightforge Helm and Lightforge Breastplate.",
            },
        },
    },
    {
        name = "The Hero's Brand", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8045, name = "The Heathen's Brand", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
            {
                id = 8046, name = "The Heathen's Brand", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
            {
                id = 8047, name = "The Heathen's Brand", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
            {
                id = 8048, name = "The Hero's Brand", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
                ends = { map = 1434, x = 0.153, y = 0.144, where = "Jin'rokh the Breaker", npcId = 14902 },
            },
        },
    },
    {
        name = "Again Into the Great Ossuary", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 7643, name = "Ancient Equine Spirit", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
            {
                id = 7644, name = "Blessed Arcanite Barding", level = 60,
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
            {
                id = 7646, name = "The Divination Scryer", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
            {
                id = 7647, name = "Judgment and Redemption", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
            {
                id = 7666, name = "Again Into the Great Ossuary", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
        },
    },
    {
        name = "Blade of Eternal Justice", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8711, name = "Blade of Eternal Justice", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Cape of Eternal Justice", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8695, name = "Cape of Eternal Justice", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Exorcising Terrordale", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 7637, name = "Emphasis on Sacrifice", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                ends = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
            },
            {
                id = 7639, name = "To Show Due Judgment", level = 60,
                starts = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
            {
                id = 7640, name = "Exorcising Terrordale", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                objectives = {
                    { kind = "kill", where = "Terrordale Spirit", detail = "Kill Terrordale Spirit" },
                },
            },
        },
    },
    {
        name = "Grimand's Finest Work", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 7641, name = "The Work of Grimand Elmore", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                ends = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                note = "Speak with Grimand Elmore in Stormwind's Dwarven District.",
            },
            {
                id = 7642, name = "Collection of Goods", level = 60,
                starts = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                ends = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
            },
            {
                id = 7648, name = "Grimand's Finest Work", level = 60,
                starts = { map = 1453, x = 0.518, y = 0.121, where = "Grimand Elmore", npcId = 1416 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
        },
    },
    {
        name = "Lord Grayson Shadowbreaker", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 7638, name = "Lord Grayson Shadowbreaker", level = 60,
                starts = { map = 1453, x = 0.398, y = 0.298, where = "Duthorian Rall", npcId = 6171 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                note = "Speak with Lord Grayson Shadowbreaker in Stormwind's Cathedral District.",
            },
        },
    },
    {
        name = "Lord Grayson Shadowbreaker", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 7670, name = "Lord Grayson Shadowbreaker", level = 60,
                starts = { map = 1455, x = 0.231, y = 0.061, where = "Brandur Ironhammer", npcId = 5149 },
                ends = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
                note = "Speak with Lord Grayson Shadowbreaker in Stormwind's Cathedral District.",
            },
        },
    },
    {
        name = "Manna-Enriched Horse Feed", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 7643, name = "Ancient Equine Spirit", level = 60,
                starts = { map = 1453, x = 0.372, y = 0.333, where = "Lord Grayson Shadowbreaker", npcId = 928 },
            },
            {
                id = 7645, name = "Manna-Enriched Horse Feed", level = 60,
                starts = { map = 1424, x = 0.522, y = 0.555, where = "Merideth Carlson", npcId = 2357 },
                ends = { map = 1424, x = 0.522, y = 0.555, where = "Merideth Carlson", npcId = 2357 },
            },
        },
    },
    {
        name = "A Worthy Endeavor", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 97174, name = "A Worthy Endeavor", level = 60,
                starts = {
                    { map = 1458, x = 0.475, y = 0.150, where = "Garen Largo", npcId = 260093 },
                    { map = 1420, x = 0.219, y = 0.452, where = "Breton Samuels", npcId = 246349 },
                    { map = 1456, x = 0.254, y = 0.146, where = "Alodan the Hopeful", npcId = 246344 },
                },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Speak with Danitha Morr at Bandarion Keep.",
            },
        },
    },
    {
        name = "Exorcising Terrordale", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 97175, name = "Due Sacrifice", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1454, x = 0.357, y = 0.869, where = "Zayus", npcId = 5994 },
                note = "Donate 150 gold to High Priest Zayus in Orgrimmar for his Exorcism Censer.",
            },
            {
                id = 97177, name = "Acts of Mercy", level = 60,
                starts = { map = 1454, x = 0.357, y = 0.869, where = "Zayus", npcId = 5994 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Return Zayus's Exorcism Censer to Danitha Morr.",
            },
            {
                id = 97176, name = "Exorcising Terrordale", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Use the Exorcism Censer to destroy 25 Terrordale Spirits.",
                objectives = {
                    { kind = "kill", where = "Terrordale Spirit", detail = "Kill Terrordale Spirit" },
                },
            },
        },
    },
    {
        name = "Ott's Finest Work", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 97178, name = "Ott of Tarren Mill", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                note = "Speak with Ott in Tarren Mill.",
            },
            {
                id = 97179, name = "Collection of Goods", level = 60,
                starts = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                ends = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                note = "Bring 40 Runecloth, 6 Arcanite Bars, 10 Arthas' Tears, 5 Stratholme Holy Water, and 150 gold to Ott.",
            },
            {
                id = 97180, name = "Ott's Finest Work", level = 60,
                starts = { map = 1424, x = 0.604, y = 0.262, where = "Ott", npcId = 3539 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Take the Arcanite Barding to Danitha Morr for inspection.",
            },
        },
    },
    {
        name = "Manna-Enriched Horse Feed", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 97182, name = "An Offering of Vengeance", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
            },
            {
                id = 97186, name = "Manna-Enriched Horse Feed", level = 60,
                starts = { map = 1423, x = 0.222, y = 0.635, where = "Nathanos Blightcaller", npcId = 11878 },
                ends = { map = 1423, x = 0.222, y = 0.635, where = "Nathanos Blightcaller", npcId = 11878 },
                note = "Bring 20 Enriched Manna Biscuits and 50 gold to Nathanos Blightcaller.",
            },
        },
    },
    {
        name = "Justice and Retribution", class = "PALADIN", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 97182, name = "An Offering of Vengeance", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
            },
            {
                id = 97183, name = "Blessed Arcanite Barding", level = 60,
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
            },
            {
                id = 97184, name = "The Divination Scryer", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                ends = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Bring an Azerothian Diamond and a Pristine Black Diamond to Danitha Morr.",
            },
            {
                id = 97185, name = "Justice and Retribution", level = 60,
                starts = { map = 1420, x = 0.221, y = 0.447, where = "Danitha Morr", npcId = 246378 },
                note = "Use the Divination Scryer in Scholomance's Great Ossuary, reclaim the charger's soul, and learn Summon Forsaken Charger.",
            },
        },
    },
    {
        name = "Cloak of the Divine Storm", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 78088, name = "A Strange Artifact", level = 22, questLevel = 30,
                starts = { map = 1439, x = 0.562, y = 0.264, where = "Strange Orb" },
                ends = { map = 1440, x = 0.262, y = 0.387, where = "Delgren the Purifier", npcId = 3663 },
                note = "Bring the Althalaxx Orb to Delgren the Purifier at Maestra's Post in Ashenvale.",
            },
            {
                id = 78089, name = "Advice From Stormwind", level = 22, questLevel = 30,
                starts = { map = 1440, x = 0.262, y = 0.387, where = "Delgren the Purifier", npcId = 3663 },
                ends = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                note = "Bring the Althalaxx Orb to Katherine the Pure in Stormwind.",
            },
            {
                id = 78090, name = "A Second Opinion", level = 22, questLevel = 30,
                starts = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                ends = { map = 1453, x = 0.399, y = 0.842, where = "Ursula Deline", npcId = 5495 },
                note = "Find the warlock sanctum in Stormwind and ask Ursula Deline about the orb.",
            },
            {
                id = 78091, name = "Earning Your Salt", level = 22, questLevel = 30,
                starts = { map = 1453, x = 0.399, y = 0.842, where = "Ursula Deline", npcId = 5495 },
                ends = { map = 1453, x = 0.399, y = 0.842, where = "Ursula Deline", npcId = 5495 },
                note = "Collect 14 Summoner's Salt from Blackrock Summoners in Redridge Mountains.",
                objectives = {
                    { kind = "item", where = "Blackrock Summoner", npcId = 4463, detail = "Collect Summoner's Salt in Redridge Mountains", map = 1433, x = 0.292, y = 0.134 },
                },
            },
            {
                id = 78092, name = "It Must Be Destroyed", level = 22, questLevel = 30,
                starts = { map = 1453, x = 0.399, y = 0.842, where = "Ursula Deline", npcId = 5495 },
                ends = { map = 1440, x = 0.895, y = 0.770, where = "Spear of Mannoroth" },
                note = "Collect 12 Motes of Mannoroth from demons in Ashenvale, then use the orb at the Spear of Mannoroth.",
            },
            {
                id = 78093, name = "Return to Delgren", level = 22, questLevel = 30,
                starts = { map = 1440, x = 0.894, y = 0.770, where = "Shattered Orb" },
                ends = { map = 1440, x = 0.262, y = 0.387, where = "Delgren the Purifier", npcId = 3663 },
                note = "Return the Orb Shards to Delgren the Purifier at Maestra's Post.",
            },
        },
    },
    {
        name = "A Brother In Need", class = "PALADIN", faction = "Alliance",
        quests = {
            {
                id = 96438, name = "Battle at the Mannoroc Coven", level = 35, questLevel = 40,
                starts = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                ends = { map = 1443, x = 0.527, y = 0.848, where = "Broken Warhammer" },
                note = "Investigate the battle at the Mannoroc Coven in Desolace.",
            },
            {
                id = 79939, name = "The Broken Hammer", level = 35, questLevel = 40,
                starts = { map = 1443, x = 0.527, y = 0.848, where = "Broken Warhammer" },
                ends = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                note = "Return the Broken Warhammer to Katherine the Pure in Stormwind.",
            },
            {
                id = 79940, name = "A Lost Brother", level = 35, questLevel = 40,
                starts = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                ends = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                note = "Speak with Katherine the Pure and learn more about the broken hammer.",
            },
            {
                id = 79945, name = "Orders from the Grand Crusader", level = 35, questLevel = 40,
                ends = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                note = "Bring the Orders from the Grand Crusader to Katherine the Pure in Stormwind.",
            },
            {
                id = 79946, name = "A Brother In Need", level = 35, questLevel = 40,
                starts = { map = 1453, x = 0.485, y = 0.491, where = "Katherine the Pure", npcId = 5492 },
                note = "Speak with Katherine, then find Aeonas in the Scarlet Monastery.",
            },
            {
                id = 79963, name = "By The Light's Grace", level = 35, questLevel = 40,
                note = "Heal Aeonas in the Scarlet Monastery.",
            },
        },
    },
    {
        name = "A Wee Bit O' Necromancy", class = "PALADIN",
        quests = {
            {
                id = 84318, name = "Oi!", level = 54, questLevel = 57,
                starts = { map = 1423, x = 0.534, y = 0.585, where = "Orthas", npcId = 228619 },
                ends = { map = 1423, x = 0.534, y = 0.585, where = "Orthas", npcId = 228619 },
                note = "Find Orthas' missing hammer in Corrin's Crossing.",
            },
            {
                id = 84319, name = "Oh No Ye Don't!", level = 54, questLevel = 58,
                starts = { map = 1423, x = 0.534, y = 0.585, where = "Orthas", npcId = 228619 },
                ends = { map = 1423, x = 0.534, y = 0.585, where = "Orthas", npcId = 228619 },
                note = "Recover Orthas' armor from an abomination in Plaguewood.",
            },
            {
                id = 84330, name = "A Wee Bit O' Necromancy", level = 54, questLevel = 59,
                starts = { map = 1423, x = 0.534, y = 0.585, where = "Orthas", npcId = 228619 },
                ends = { map = 1423, x = 0.231, y = 0.735, where = "Rotting Dwarf Corpse", npcId = 229018 },
                note = "Obtain a Necrotic Runestone from Maleki the Pallid in Stratholme, then find the Rotting Dwarf Corpse near the Undercroft.",
            },
        },
    },
    {
        name = "Redemption Boots", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9047, name = "Redemption Boots", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Girdle", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9049, name = "Redemption Girdle", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Handguards", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9048, name = "Redemption Handguards", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Headpiece", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9045, name = "Redemption Headpiece", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Legguards", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9044, name = "Redemption Legguards", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Spaulders", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9046, name = "Redemption Spaulders", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Tunic", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9043, name = "Redemption Tunic", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Redemption Wristguards", class = "PALADIN", folder = "Tier 0.5",
        quests = {
            {
                id = 9050, name = "Redemption Wristguards", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Commander Eligor Dawnbringer", npcId = 16115 },
            },
        },
    },
    {
        name = "Ring of Eternal Justice", class = "PALADIN", folder = "Tier 1.5",
        quests = {
            {
                id = 8703, name = "Ring of Eternal Justice", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Etched Note", class = "HUNTER", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 3092, name = "Etched Note", level = 1,
                starts = { map = 1412, x = 0.449, y = 0.771, where = "Grull Hawkwind", npcId = 2980 },
                ends = { map = 1412, x = 0.443, y = 0.757, where = "Lanka Farshot", npcId = 3061 },
                note = "Read the Etched Note and speak to Lanka Farshot in Red Cloud Mesa.",
            },
        },
    },
    {
        name = "Etched Parchment", class = "HUNTER", faction = "Horde", races = { "Orc" },
        quests = {
            {
                id = 3087, name = "Etched Parchment", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.428, y = 0.693, where = "Jen'shan", npcId = 3154 },
                note = "Read the Etched Parchment and speak to Jen'shan in the Valley of Trials.",
            },
        },
    },
    {
        name = "Etched Rune", class = "HUNTER", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 3108, name = "Etched Rune", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.292, y = 0.675, where = "Thorgas Grimson", npcId = 895 },
                note = "Read the Etched Rune and speak to Thorgas Grimson in Coldridge Valley.",
            },
        },
    },
    {
        name = "Etched Sigil", class = "HUNTER", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 3117, name = "Etched Sigil", level = 1,
                starts = { map = 1438, x = 0.587, y = 0.443, where = "Conservator Ilthalaine", npcId = 2079 },
                ends = { map = 1438, x = 0.587, y = 0.404, where = "Ayanna Everstride", npcId = 3596 },
            },
        },
    },
    {
        name = "Etched Tablet", class = "HUNTER", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 3082, name = "Etched Tablet", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.428, y = 0.693, where = "Jen'shan", npcId = 3154 },
                note = "Speak to Jen'shan in the Valley of Trials.",
            },
        },
    },
    {
        name = "Training the Beast", class = "HUNTER", faction = "Horde", races = { "Orc", "Troll" },
        quests = {
            {
                id = 6068, ids = { 6068, 6069, 6070 }, name = "The Hunter's Path", level = 10,
                starts = {
                    { map = 1456, x = 0.585, y = 0.883, where = "Kary Thunderhorn", npcId = 3038 },
                    { map = 1412, x = 0.417, y = 0.348, where = "Kary Thunderhorn", npcId = 3038 },
                    { map = 1454, x = 0.680, y = 0.178, where = "Sian'dur", npcId = 3407 },
                    { map = 1411, x = 0.561, y = 0.742, where = "Kali Remik", npcId = 11814 },
                },
                ends = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
                note = "Speak with Thotar at Razor Hill.",
            },
            {
                id = 6062, name = "Taming the Beast", level = 10,
                starts = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
                ends = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
            },
            {
                id = 6083, name = "Taming the Beast", level = 10,
                starts = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
                ends = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
            },
            {
                id = 6082, name = "Taming the Beast", level = 10,
                starts = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
                ends = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
            },
            {
                id = 6081, name = "Training the Beast", level = 10,
                starts = { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
                ends = { map = 1454, x = 0.660, y = 0.185, where = "Ormak Grimshot", npcId = 3352 },
                note = "Speak with Ormak Grimshot in Orgrimmar.",
            },
        },
    },
    {
        name = "Training the Beast", class = "HUNTER", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 6074, ids = { 6074, 6075, 6076 }, name = "The Hunter's Path", level = 10,
                starts = {
                    { map = 1455, x = 0.709, y = 0.836, where = "Olmin Burningbeard", npcId = 5116 },
                    { map = 1453, x = 0.616, y = 0.153, where = "Einris Brightspear", npcId = 5515 },
                    { map = 1426, x = 0.314, y = 0.444, where = "Tristane Shadowstone", npcId = 11807 },
                },
                ends = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
                note = "Speak with Grif Wildheart in Kharanos.",
            },
            {
                id = 6064, name = "Taming the Beast", level = 10,
                starts = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
                ends = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
            },
            {
                id = 6084, name = "Taming the Beast", level = 10,
                starts = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
                ends = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
            },
            {
                id = 6085, name = "Taming the Beast", level = 10,
                starts = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
                ends = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
            },
            {
                id = 6086, name = "Training the Beast", level = 10,
                starts = { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
                ends = { map = 1455, x = 0.709, y = 0.858, where = "Belia Thundergranite", npcId = 10090 },
                note = "Speak with Belia Thundergranite in Ironforge.",
            },
        },
    },
    {
        name = "Training the Beast", class = "HUNTER", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 6065, ids = { 6065, 6066, 6067 }, name = "The Hunter's Path", level = 10,
                starts = {
                    { map = 1412, x = 0.417, y = 0.348, where = "Kary Thunderhorn", npcId = 3038 },
                    { map = 1456, x = 0.585, y = 0.883, where = "Kary Thunderhorn", npcId = 3038 },
                    { map = 1412, x = 0.443, y = 0.757, where = "Lanka Farshot", npcId = 3061 },
                    { map = 1411, x = 0.518, y = 0.435, where = "Thotar", npcId = 3171 },
                },
                ends = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
                note = "Speak with Yaw Sharpmane in Bloodhoof Village.",
            },
            {
                id = 6061, name = "Taming the Beast", level = 10,
                starts = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
                ends = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
            },
            {
                id = 6087, name = "Taming the Beast", level = 10,
                starts = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
                ends = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
            },
            {
                id = 6088, name = "Taming the Beast", level = 10,
                starts = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
                ends = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
            },
            {
                id = 6089, name = "Training the Beast", level = 10,
                starts = { map = 1412, x = 0.478, y = 0.557, where = "Yaw Sharpmane", npcId = 3065 },
                ends = {
                    { map = 1412, x = 0.414, y = 0.351, where = "Holt Thunderhorn", npcId = 3039 },
                    { map = 1456, x = 0.573, y = 0.898, where = "Holt Thunderhorn", npcId = 3039 },
                },
                note = "Speak with Holt Thunderhorn on Hunter Rise in Thunder Bluff.",
            },
        },
    },
    {
        name = "Training the Beast", class = "HUNTER", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 6071, ids = { 6071, 6072, 6073, 6721, 6722 }, name = "The Hunter's Path", level = 10,
                starts = {
                    { map = 1426, x = 0.458, y = 0.530, where = "Grif Wildheart", npcId = 1231 },
                    { map = 1438, x = 0.587, y = 0.404, where = "Ayanna Everstride", npcId = 3596 },
                    { map = 1438, x = 0.256, y = 0.487, where = "Jocaste", npcId = 4146 },
                    { map = 1457, x = 0.404, y = 0.085, where = "Jocaste", npcId = 4146 },
                    { map = 1455, x = 0.699, y = 0.829, where = "Regnus Thundergranite", npcId = 5117 },
                    { map = 1453, x = 0.616, y = 0.153, where = "Einris Brightspear", npcId = 5515 },
                },
                ends = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
                note = "Speak with Dazalar in Dolanaar.",
            },
            {
                id = 6063, name = "Taming the Beast", level = 10,
                starts = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
                ends = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
            },
            {
                id = 6101, name = "Taming the Beast", level = 10,
                starts = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
                ends = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
            },
            {
                id = 6102, name = "Taming the Beast", level = 10,
                starts = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
                ends = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
            },
            {
                id = 6103, name = "Training the Beast", level = 10,
                starts = { map = 1438, x = 0.567, y = 0.595, where = "Dazalar", npcId = 3601 },
                ends = {
                    { map = 1438, x = 0.256, y = 0.487, where = "Jocaste", npcId = 4146 },
                    { map = 1457, x = 0.404, y = 0.085, where = "Jocaste", npcId = 4146 },
                },
                note = "Speak to Jocaste in the Cenarion Enclave, in Darnassus.",
            },
        },
    },
    {
        name = "The Green Drake", class = "HUNTER",
        quests = {
            {
                id = 8151, name = "The Hunter's Charm", level = 50, questLevel = 52,
                starts = {
                    { map = 1412, x = 0.414, y = 0.351, where = "Holt Thunderhorn", npcId = 3039, fac = "H" },
                    { map = 1456, x = 0.573, y = 0.898, where = "Holt Thunderhorn", npcId = 3039, fac = "H" },
                    { map = 1454, x = 0.660, y = 0.185, where = "Ormak Grimshot", npcId = 3352, fac = "H" },
                    { map = 1438, x = 0.260, y = 0.484, where = "Dorion", npcId = 4205, fac = "A" },
                    { map = 1457, x = 0.422, y = 0.073, where = "Dorion", npcId = 4205, fac = "A" },
                    { map = 1455, x = 0.709, y = 0.836, where = "Olmin Burningbeard", npcId = 5116, fac = "A" },
                    { map = 1453, x = 0.619, y = 0.147, where = "Ulfir Ironbeard", npcId = 5516, fac = "A" },
                },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                note = "Speak to Ogtinc in Azshara.",
            },
            {
                id = 8153, name = "Courser Antlers", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
            },
            {
                id = 8231, name = "Wavethrashing", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
            },
            {
                id = 8232, name = "The Green Drake", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "HUNTER", faction = "Alliance",
        quests = {
            {
                id = 8906, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8914-178", name = "An Earnest Proposition", class = "HUNTER", faction = "Horde",
        quests = {
            {
                id = 8914, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8952-77", name = "Anthion's Parting Words", class = "HUNTER", faction = "Alliance",
        quests = {
            {
                id = 8952, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9017-178", name = "Anthion's Parting Words", class = "HUNTER", faction = "Horde",
        quests = {
            {
                id = 9017, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Armaments of War", class = "HUNTER",
        quests = {
            {
                id = 8377, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        name = "Just Compensation", class = "HUNTER", faction = "Alliance",
        quests = {
            {
                id = 8931, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Beaststalker's Belt and a set of Beaststalker's Gloves to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "HUNTER", faction = "Horde",
        quests = {
            {
                id = 8938, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Beaststalker's Belt and a set of Beaststalker's Gloves to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Maelstrom's Wrath", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8145, name = "The Maelstrom's Tendril", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
            {
                id = 8146, name = "The Maelstrom's Tendril", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
            {
                id = 8147, name = "The Maelstrom's Tendril", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
            {
                id = 8148, name = "Maelstrom's Wrath", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Paragons of Power: The Predator's Bracers", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8062, name = "Paragons of Power: The Predator's Bracers", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "HUNTER", faction = "Alliance",
        quests = {
            {
                id = 9000, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Beaststalker's Cap and Beaststalker's Tunic.",
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "HUNTER", faction = "Horde",
        quests = {
            {
                id = 9008, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Beaststalker's Cap and Beaststalker's Tunic.",
            },
        },
    },
    {
        name = "Cloak of the Unseen Path", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8696, name = "Cloak of the Unseen Path", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Cryptstalker Boots", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9058, name = "Cryptstalker Boots", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Girdle", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9060, name = "Cryptstalker Girdle", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Handguards", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9059, name = "Cryptstalker Handguards", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Headpiece", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9056, name = "Cryptstalker Headpiece", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Legguards", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9055, name = "Cryptstalker Legguards", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Spaulders", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9057, name = "Cryptstalker Spaulders", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Tunic", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9054, name = "Cryptstalker Tunic", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Cryptstalker Wristguards", class = "HUNTER", folder = "Tier 0.5",
        quests = {
            {
                id = 9061, name = "Cryptstalker Wristguards", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
                ends = { map = 1423, x = 0.815, y = 0.586, where = "Huntsman Leopold", npcId = 16132 },
            },
        },
    },
    {
        name = "Paragons of Power: The Predator's Belt", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8066, name = "Paragons of Power: The Predator's Belt", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Paragons of Power: The Predator's Mantle", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8067, name = "Paragons of Power: The Predator's Mantle", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Scythe of the Unseen Path", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8712, name = "Scythe of the Unseen Path", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Signet of the Unseen Path", class = "HUNTER", folder = "Tier 1.5",
        quests = {
            {
                id = 8704, name = "Signet of the Unseen Path", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Encrypted Letter", class = "ROGUE", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3102, name = "Encrypted Letter", level = 1,
                starts = { map = 1429, x = 0.489, y = 0.416, where = "Marshal McBride", npcId = 197 },
                ends = { map = 1429, x = 0.503, y = 0.399, where = "Jorik Kerridan", npcId = 915 },
            },
        },
    },
    {
        name = "Encrypted Memorandum", class = "ROGUE", faction = "Alliance", races = { "Gnome" },
        quests = {
            {
                id = 3113, name = "Encrypted Memorandum", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.284, y = 0.675, where = "Solm Hargrin", npcId = 916 },
                note = "Read the Encrypted Memorandum and speak to Solm Hargrin in Coldridge Valley.",
            },
        },
    },
    {
        name = "Encrypted Parchment", class = "ROGUE", faction = "Horde", races = { "Orc" },
        quests = {
            {
                id = 3088, name = "Encrypted Parchment", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.413, y = 0.680, where = "Rwag", npcId = 3155 },
                note = "Read the Encrypted Parchment and speak to Rwag in the Valley of Trials.",
            },
        },
    },
    {
        name = "Encrypted Rune", class = "ROGUE", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 3109, name = "Encrypted Rune", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.284, y = 0.675, where = "Solm Hargrin", npcId = 916 },
                note = "Read the Encrypted Rune and speak to Solm Hargrin in Coldridge Valley.",
            },
        },
    },
    {
        name = "Encrypted Scroll", class = "ROGUE", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 3096, name = "Encrypted Scroll", level = 1,
                starts = { map = 1420, x = 0.308, y = 0.662, where = "Shadow Priest Sarvis", npcId = 1569 },
                ends = { map = 1420, x = 0.325, y = 0.657, where = "David Trias", npcId = 2122 },
                note = "Read the Encrypted Scroll and speak to David Trias in Deathknell.",
            },
        },
    },
    {
        name = "Encrypted Sigil", class = "ROGUE", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 3118, name = "Encrypted Sigil", level = 1,
                starts = { map = 1438, x = 0.587, y = 0.443, where = "Conservator Ilthalaine", npcId = 2079 },
                ends = { map = 1438, x = 0.596, y = 0.387, where = "Frahun Shadewhisper", npcId = 3594 },
                note = "Read the Encrypted Sigil and speak to Frahun Shadewhisper in Shadowglen.",
            },
        },
    },
    {
        name = "Encrypted Tablet", class = "ROGUE", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 3083, name = "Encrypted Tablet", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.413, y = 0.680, where = "Rwag", npcId = 3155 },
                note = "Read the Encrypted Tablet and speak to Rwag in the Valley of Trials.",
            },
        },
    },
    {
        id = "class-2242-77", name = "Destiny Calls", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2242, name = "Destiny Calls", level = 10,
                starts = {
                    { map = 1438, x = 0.249, y = 0.515, where = "Syurna", npcId = 4163 },
                    { map = 1457, x = 0.370, y = 0.219, where = "Syurna", npcId = 4163 },
                },
                ends = {
                    { map = 1438, x = 0.249, y = 0.515, where = "Syurna", npcId = 4163 },
                    { map = 1457, x = 0.370, y = 0.219, where = "Syurna", npcId = 4163 },
                },
                note = "Find Sethir the Ancient and bring back any clues that you may discover to Syurna.",
            },
        },
    },
    {
        name = "Mennet Carkad", class = "ROGUE", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 1885, name = "Mennet Carkad", level = 10,
                starts = { map = 1420, x = 0.618, y = 0.520, where = "Marion Call", npcId = 2130 },
                ends = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                note = "Speak with Mennet Carkad in the Rogues' Quarter of the Undercity.",
            },
        },
    },
    {
        id = "class-2239-77", name = "Onin's Report", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2238, name = "Simple Subterfugin'", level = 10,
                starts = { map = 1455, x = 0.520, y = 0.148, where = "Hulfdan Blackbeard", npcId = 5165 },
                ends = { map = 1426, x = 0.252, y = 0.445, where = "Onin MacHammar", npcId = 6886 },
                note = "Find Onin MacHammar by Gnomeregan.",
            },
            {
                id = 2239, name = "Onin's Report", level = 10,
                starts = { map = 1426, x = 0.252, y = 0.445, where = "Onin MacHammar", npcId = 6886 },
                ends = { map = 1455, x = 0.520, y = 0.148, where = "Hulfdan Blackbeard", npcId = 5165 },
                note = "Take Onin's Report back to Hulfdan in Ironforge.",
            },
        },
    },
    {
        id = "class-2218-77", name = "Road to Salvation", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2218, name = "Road to Salvation", level = 10,
                starts = { map = 1426, x = 0.476, y = 0.526, where = "Hogral Bakkan", npcId = 1234 },
                ends = { map = 1455, x = 0.520, y = 0.148, where = "Hulfdan Blackbeard", npcId = 5165 },
                note = "Speak with Hulfdan Blackbeard in Ironforge.",
            },
        },
    },
    {
        id = "class-2205-77", name = "Seek out SI: 7", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2205, name = "Seek out SI: 7", level = 10,
                starts = { map = 1429, x = 0.439, y = 0.659, where = "Keryn Sylvius", npcId = 917 },
                ends = { map = 1453, x = 0.758, y = 0.598, where = "Master Mathias Shaw", npcId = 332 },
                note = "Deliver Keryn Sylvius's package to Master Mathias Shaw at the Stormwind Barracks.",
            },
        },
    },
    {
        id = "class-2206-77", name = "Snatch and Grab", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2206, name = "Snatch and Grab", level = 10,
                starts = { map = 1453, x = 0.758, y = 0.598, where = "Master Mathias Shaw", npcId = 332 },
                ends = { map = 1453, x = 0.758, y = 0.598, where = "Master Mathias Shaw", npcId = 332 },
                note = "Find the Defias Dockmaster and recover the Shipping Schedule for Master Mathias Shaw.",
            },
        },
    },
    {
        id = "class-2241-77", name = "The Apple Falls", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2241, name = "The Apple Falls", level = 10,
                starts = { map = 1438, x = 0.564, y = 0.601, where = "Jannok Breezesong", npcId = 3599 },
                ends = {
                    { map = 1438, x = 0.249, y = 0.515, where = "Syurna", npcId = 4163 },
                    { map = 1457, x = 0.370, y = 0.219, where = "Syurna", npcId = 4163 },
                },
                note = "Take Jannok's Rose to Syurna in Darnassus.",
            },
        },
    },
    {
        name = "The Deathstalkers", class = "ROGUE", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 1886, name = "The Deathstalkers", level = 10, questLevel = 13,
                starts = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                ends = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                note = "Get Astor's Letter of Introduction and return it to Mennet Carkad in the Rogues' Quarter.",
            },
            {
                id = 1898, name = "The Deathstalkers", level = 10, questLevel = 13,
                starts = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                ends = { map = 1458, x = 0.548, y = 0.763, where = "Andron Gant", npcId = 6522 },
                note = "Speak with Andron Gant in the Undercity.",
            },
            {
                id = 1899, name = "The Deathstalkers", level = 10, questLevel = 13,
                starts = { map = 1458, x = 0.548, y = 0.763, where = "Andron Gant", npcId = 6522 },
                ends = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                note = "Bring Astor's Ledger to Mennet Carkad in the Rogues' Quarter of Undercity.",
            },
            {
                id = 1978, name = "The Deathstalkers", level = 10, questLevel = 13,
                starts = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                ends = {
                    { map = 1421, x = 0.742, y = 0.135, where = "Varimathras", npcId = 2425 },
                    { map = 1458, x = 0.563, y = 0.922, where = "Varimathras", npcId = 2425 },
                },
                note = "Deliver Andron's Ledger to Varimathras in the Hall of the Dark Lady in the Undercity.",
            },
        },
    },
    {
        name = "The Shattered Hand", class = "ROGUE", faction = "Horde", races = { "Orc", "Troll" },
        quests = {
            {
                id = 1963, name = "The Shattered Hand", level = 10, questLevel = 13,
                starts = { map = 1454, x = 0.427, y = 0.536, where = "Therzok", npcId = 6446 },
                ends = { map = 1454, x = 0.427, y = 0.536, where = "Therzok", npcId = 6446 },
                note = "Kill Tazan and bring his Satchel to Therzok in the Cleft of Shadow in Orgrimmar.",
            },
            {
                id = 1858, name = "The Shattered Hand", level = 10, questLevel = 13,
                starts = { map = 1454, x = 0.427, y = 0.536, where = "Therzok", npcId = 6446 },
                ends = { map = 1454, x = 0.427, y = 0.536, where = "Therzok", npcId = 6446 },
            },
        },
    },
    {
        name = "Therzok", class = "ROGUE", faction = "Horde", races = { "Orc", "Troll" },
        quests = {
            {
                id = 1859, name = "Therzok", level = 10,
                starts = { map = 1411, x = 0.520, y = 0.437, where = "Kaplak", npcId = 3170 },
                ends = { map = 1454, x = 0.427, y = 0.536, where = "Therzok", npcId = 6446 },
                note = "Speak with Therzok in the Cleft of Shadow in Orgrimmar.",
            },
        },
    },
    {
        id = "class-2358-77", name = "Horns of Nez'ra", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2259, name = "Erion Shadewhisper", level = 16,
                starts = { map = 1438, x = 0.564, y = 0.601, where = "Jannok Breezesong", npcId = 3599 },
                ends = {
                    { map = 1438, x = 0.244, y = 0.523, where = "Erion Shadewhisper", npcId = 4214 },
                    { map = 1457, x = 0.345, y = 0.259, where = "Erion Shadewhisper", npcId = 4214 },
                },
                note = "Contact Erion Shadewhisper in Darnassus.",
            },
            {
                id = 2260, name = "Erion's Behest", level = 16,
                starts = {
                    { map = 1438, x = 0.244, y = 0.523, where = "Erion Shadewhisper", npcId = 4214 },
                    { map = 1457, x = 0.345, y = 0.259, where = "Erion Shadewhisper", npcId = 4214 },
                },
                ends = { map = 1453, x = 0.758, y = 0.604, where = "Renzik \"The Shiv\"", npcId = 6946 },
                note = "Travel to Stormwind City and seek council with Renzik \"The Shiv.\"",
            },
            {
                id = 2281, name = "Redridge Rendezvous", level = 16,
                starts = { map = 1453, x = 0.758, y = 0.604, where = "Renzik \"The Shiv\"", npcId = 6946 },
                ends = { map = 1433, x = 0.281, y = 0.520, where = "Lucius", npcId = 6966 },
                note = "Venture forth to Lakeshire in the Redridge Mountains and speak with Lucius.",
            },
            {
                id = 2282, name = "Alther's Mill", level = 16, questLevel = 20,
                starts = { map = 1433, x = 0.281, y = 0.520, where = "Lucius", npcId = 6966 },
                ends = { map = 1433, x = 0.281, y = 0.520, where = "Lucius", npcId = 6966 },
                note = "Open Lucius's Lockbox, recover the Token of Thievery and return it to Lucius in Lakeshire.",
            },
            {
                id = 2358, name = "Horns of Nez'ra", level = 16, questLevel = 22,
                starts = { map = 1433, x = 0.281, y = 0.523, where = "Arantir", npcId = 7009 },
                ends = { map = 1433, x = 0.281, y = 0.523, where = "Arantir", npcId = 7009 },
                note = "Return the Horns of Nez'ra to Arantir's Shadow in Lakeshire.",
            },
        },
    },
    {
        id = "class-2381-178", name = "Plundering the Plunderers", class = "ROGUE", faction = "Horde",
        quests = {
            {
                id = 2378, ids = { 2378, 2380 }, name = "Find the Shattered Hand", level = 16,
                starts = {
                    { map = 1411, x = 0.520, y = 0.437, where = "Kaplak", npcId = 3170 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                },
                ends = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                note = "Journey to Orgrimmar and speak with Shenthul at the Cleft of Shadow.",
            },
            {
                id = 2379, name = "Zando'zan", level = 16,
                starts = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                ends = { map = 1454, x = 0.427, y = 0.530, where = "Zando'zan", npcId = 3402 },
                note = "Speak with Zando'zan at the Cleft of Shadow.",
            },
            {
                id = 2382, name = "Wrenix of Ratchet", level = 16,
                starts = { map = 1454, x = 0.427, y = 0.530, where = "Zando'zan", npcId = 3402 },
                ends = { map = 1413, x = 0.631, y = 0.363, where = "Wrenix the Wretched", npcId = 7161, fac = false },
                note = "Travel to Ratchet and speak with Wrenix the Wretched.",
            },
            {
                id = 2381, name = "Plundering the Plunderers", level = 16, questLevel = 18,
                starts = { map = 1413, x = 0.631, y = 0.363, where = "Wrenix the Wretched", npcId = 7161, fac = false },
                ends = { map = 1413, x = 0.631, y = 0.363, where = "Wrenix the Wretched", npcId = 7161, fac = false },
            },
        },
    },
    {
        name = "Tools of the Trade", class = "ROGUE", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 1998, name = "Fenwick Thatros", level = 16,
                starts = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                ends = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
            },
            {
                id = 1999, name = "Tools of the Trade", level = 16, questLevel = 20,
                starts = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
                ends = {
                    { map = 1422, x = 0.080, y = 0.674, where = "Mennet Carkad", npcId = 6467 },
                    { map = 1458, x = 0.835, y = 0.691, where = "Mennet Carkad", npcId = 6467 },
                },
            },
        },
    },
    {
        name = "Hinott's Assistance", class = "ROGUE", faction = "Horde",
        quests = {
            {
                id = 2460, name = "The Shattered Salute", level = 20,
                starts = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                ends = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                note = "Perform the Shattered Salute on Shenthul.",
            },
            {
                id = 2458, name = "Deep Cover", level = 20,
                starts = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                ends = { map = 1413, x = 0.554, y = 0.056, where = "Taskmaster Fizzule", npcId = 7233, fac = false },
            },
            {
                id = 2478, name = "Mission: Possible But Not Probable", level = 20, questLevel = 24,
                starts = { map = 1413, x = 0.554, y = 0.056, where = "Taskmaster Fizzule", npcId = 7233, fac = false },
                ends = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                objectives = {
                    { kind = "kill", map = 1413, x = 0.548, y = 0.058, where = "Venture Co. Lookout", npcId = 7307, detail = "Kill Venture Co. Lookout" },
                    { kind = "kill", map = 1413, x = 0.548, y = 0.056, where = "Venture Co. Patroller", npcId = 7308, detail = "Kill Venture Co. Patroller" },
                    { kind = "kill", map = 1413, x = 0.547, y = 0.057, where = "Mutated Venture Co. Drone", npcId = 7310, detail = "Kill Mutated Venture Co. Drone" },
                },
            },
            {
                id = 2479, name = "Hinott's Assistance", level = 20, questLevel = 26,
                starts = { map = 1454, x = 0.430, y = 0.537, where = "Shenthul", npcId = 3401 },
                ends = {
                    { map = 1416, x = 0.603, y = 0.809, where = "Serge Hinott", npcId = 2391 },
                    { map = 1424, x = 0.616, y = 0.192, where = "Serge Hinott", npcId = 2391 },
                },
            },
            {
                id = 2480, name = "Hinott's Assistance", level = 20,
                starts = {
                    { map = 1416, x = 0.603, y = 0.809, where = "Serge Hinott", npcId = 2391 },
                    { map = 1424, x = 0.616, y = 0.192, where = "Serge Hinott", npcId = 2391 },
                },
                ends = {
                    { map = 1416, x = 0.603, y = 0.809, where = "Serge Hinott", npcId = 2391 },
                    { map = 1424, x = 0.616, y = 0.192, where = "Serge Hinott", npcId = 2391 },
                },
                note = "Wait for Serge Hinott to complete the cure.",
            },
        },
    },
    {
        name = "The Touch of Zanzil", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 2360, name = "Mathias and the Defias", level = 20,
                starts = { map = 1453, x = 0.758, y = 0.598, where = "Master Mathias Shaw", npcId = 332 },
                ends = { map = 1436, x = 0.685, y = 0.701, where = "Agent Kearnen", npcId = 7024 },
                note = "Travel to Westfall and find Agent Kearnen for your debriefing.",
            },
            {
                id = 2359, name = "Klaven's Tower", level = 20, questLevel = 24,
                starts = { map = 1436, x = 0.685, y = 0.701, where = "Agent Kearnen", npcId = 7024 },
                ends = { map = 1453, x = 0.758, y = 0.598, where = "Master Mathias Shaw", npcId = 332 },
            },
            {
                id = 2607, name = "The Touch of Zanzil", level = 20,
                starts = { map = 1453, x = 0.758, y = 0.598, where = "Master Mathias Shaw", npcId = 332 },
                ends = { map = 1453, x = 0.780, y = 0.588, where = "Doc Mixilpixil", npcId = 7207 },
                note = "Speak with Doc Mixilpixil in the cellar of the Barracks.",
            },
            {
                id = 2608, name = "The Touch of Zanzil", level = 20,
                starts = { map = 1453, x = 0.780, y = 0.588, where = "Doc Mixilpixil", npcId = 7207 },
                ends = { map = 1453, x = 0.780, y = 0.588, where = "Doc Mixilpixil", npcId = 7207 },
            },
            {
                id = 2609, name = "The Touch of Zanzil", level = 20,
                starts = { map = 1453, x = 0.780, y = 0.588, where = "Doc Mixilpixil", npcId = 7207 },
                ends = { map = 1453, x = 0.780, y = 0.588, where = "Doc Mixilpixil", npcId = 7207 },
            },
        },
    },
    {
        name = "Syndicate Emblems", class = "ROGUE",
        quests = {
            {
                id = 6681, name = "The Manor, Ravenholdt", level = 24,
                ends = {
                    { map = 1416, x = 0.844, y = 0.803, where = "Fahrad", npcId = 6707 },
                    { map = 1424, x = 0.827, y = 0.187, where = "Fahrad", npcId = 6707 },
                },
                objectives = {
                    { kind = "kill", map = 1416, x = 0.813, y = 0.746, where = "Ravenholdt", npcId = 13936, detail = "Kill Ravenholdt" },
                },
            },
            {
                id = 6701, name = "Syndicate Emblems", level = 24, questLevel = 60,
                starts = {
                    { map = 1416, x = 0.820, y = 0.781, where = "Ravenholdt Guard", npcId = 6766 },
                    { map = 1424, x = 0.806, y = 0.168, where = "Ravenholdt Guard", npcId = 6766 },
                    { map = 1425, x = 0.010, y = 0.562, where = "Ravenholdt Guard", npcId = 6766 },
                },
                ends = {
                    { map = 1416, x = 0.820, y = 0.781, where = "Ravenholdt Guard", npcId = 6766 },
                    { map = 1424, x = 0.806, y = 0.168, where = "Ravenholdt Guard", npcId = 6766 },
                    { map = 1425, x = 0.010, y = 0.562, where = "Ravenholdt Guard", npcId = 6766 },
                },
            },
        },
    },
    {
        name = "The Azure Key", class = "ROGUE",
        quests = {
            {
                id = 8233, name = "A Simple Request", level = 50, questLevel = 52,
                starts = {
                    { map = 1453, x = 0.746, y = 0.528, where = "Osborne the Night Man", npcId = 918, fac = "A" },
                    { map = 1454, x = 0.439, y = 0.546, where = "Ormok", npcId = 3328, fac = "H" },
                    { map = 1438, x = 0.249, y = 0.515, where = "Syurna", npcId = 4163, fac = "A" },
                    { map = 1457, x = 0.370, y = 0.219, where = "Syurna", npcId = 4163, fac = "A" },
                    { map = 1458, x = 0.852, y = 0.716, where = "Miles Dexter", npcId = 4583, fac = "H" },
                    { map = 1455, x = 0.520, y = 0.148, where = "Hulfdan Blackbeard", npcId = 5165, fac = "A" },
                },
                ends = {
                    { map = 1416, x = 0.860, y = 0.789, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                    { map = 1424, x = 0.841, y = 0.175, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                    { map = 1425, x = 0.013, y = 0.561, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                },
                note = "Speak with Lord Jorach Ravenholdt in Ravenholdt Manor.",
            },
            {
                id = 8234, name = "Sealed Azure Bag", level = 50, questLevel = 52,
                starts = {
                    { map = 1416, x = 0.860, y = 0.789, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                    { map = 1424, x = 0.841, y = 0.175, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                    { map = 1425, x = 0.013, y = 0.561, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
            },
            {
                id = 8235, name = "Encoded Fragments", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                note = "Bring 10 Encoded Fragments to Archmage Xylem in Azshara.",
            },
            {
                id = 8236, name = "The Azure Key", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = {
                    { map = 1416, x = 0.860, y = 0.789, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                    { map = 1424, x = 0.841, y = 0.175, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                    { map = 1425, x = 0.013, y = 0.561, where = "Lord Jorach Ravenholdt", npcId = 6768 },
                },
                note = "Return the Azure Key to Lord Jorach Ravenholdt.",
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 8910, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8917-178", name = "An Earnest Proposition", class = "ROGUE", faction = "Horde",
        quests = {
            {
                id = 8917, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8956-77", name = "Anthion's Parting Words", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 8956, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9020-178", name = "Anthion's Parting Words", class = "ROGUE", faction = "Horde",
        quests = {
            {
                id = 9020, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Armaments of War", class = "ROGUE",
        quests = {
            {
                id = 8378, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        name = "Just Compensation", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 8935, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Shadowcraft Belt and a set of Shadowcraft Gloves to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "ROGUE", faction = "Horde",
        quests = {
            {
                id = 8941, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Shadowcraft Belt and a set of Shadowcraft Gloves to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Paragons of Power: The Madcap's Bracers", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8063, name = "Paragons of Power: The Madcap's Bracers", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "ROGUE", faction = "Alliance",
        quests = {
            {
                id = 9004, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Shadowcraft Cap and Shadowcraft Tunic.",
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "ROGUE", faction = "Horde",
        quests = {
            {
                id = 9010, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Shadowcraft Cap and Shadowcraft Tunic.",
            },
        },
    },
    {
        name = "Zandalarian Shadow Mastery Talisman", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8141, name = "Zandalarian Shadow Talisman", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
            {
                id = 8142, name = "Zandalarian Shadow Talisman", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
            {
                id = 8143, name = "Zandalarian Shadow Talisman", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
            {
                id = 8144, name = "Zandalarian Shadow Mastery Talisman", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Band of Veiled Shadows", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8701, name = "Band of Veiled Shadows", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Bonescythe Bracers", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9084, name = "Bonescythe Bracers", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Breastplate", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9077, name = "Bonescythe Breastplate", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Gauntlets", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9082, name = "Bonescythe Gauntlets", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Helmet", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9079, name = "Bonescythe Helmet", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Legplates", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9078, name = "Bonescythe Legplates", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Pauldrons", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9080, name = "Bonescythe Pauldrons", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Sabatons", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9081, name = "Bonescythe Sabatons", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Bonescythe Waistguard", class = "ROGUE", folder = "Tier 0.5",
        quests = {
            {
                id = 9083, name = "Bonescythe Waistguard", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
                ends = { map = 1423, x = 0.814, y = 0.585, where = "Rohan the Assassin", npcId = 16131 },
            },
        },
    },
    {
        name = "Cloak of Veiled Shadows", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8693, name = "Cloak of Veiled Shadows", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Dagger of Veiled Shadows", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8709, name = "Dagger of Veiled Shadows", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Paragons of Power: The Madcap's Mantle", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8072, name = "Paragons of Power: The Madcap's Mantle", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Paragons of Power: The Madcap's Tunic", class = "ROGUE", folder = "Tier 1.5",
        quests = {
            {
                id = 8073, name = "Paragons of Power: The Madcap's Tunic", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
                ends = { map = 1434, x = 0.141, y = 0.137, where = "Falthir the Sightless", npcId = 14905 },
            },
        },
    },
    {
        name = "Hallowed Letter", class = "PRIEST", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3103, name = "Hallowed Letter", level = 1,
                starts = { map = 1429, x = 0.489, y = 0.416, where = "Marshal McBride", npcId = 197 },
                ends = { map = 1429, x = 0.498, y = 0.395, where = "Priestess Anetta", npcId = 375 },
                note = "Read the Hallowed Letter and speak to Priestess Anetta in Northshire Abbey.",
            },
        },
    },
    {
        name = "Hallowed Rune", class = "PRIEST", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 3110, name = "Hallowed Rune", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.286, y = 0.664, where = "Branstock Khalder", npcId = 837 },
                note = "Read the Hallowed Rune and speak to Branstock Khalder in Anvilmar.",
            },
        },
    },
    {
        name = "Hallowed Scroll", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 3097, name = "Hallowed Scroll", level = 1,
                starts = { map = 1420, x = 0.308, y = 0.662, where = "Shadow Priest Sarvis", npcId = 1569 },
                ends = { map = 1420, x = 0.311, y = 0.660, where = "Dark Cleric Duesten", npcId = 2123 },
                note = "Read the Hallowed Scroll and speak to Dark Cleric Duesten in the church in Deathknell.",
            },
        },
    },
    {
        name = "Hallowed Sigil", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 3119, name = "Hallowed Sigil", level = 1,
                starts = { map = 1438, x = 0.587, y = 0.443, where = "Conservator Ilthalaine", npcId = 2079 },
                ends = { map = 1438, x = 0.592, y = 0.404, where = "Shanda", npcId = 3595 },
                note = "Read the Hallowed Sigil and speak to Shanda in Aldrassil.",
            },
        },
    },
    {
        name = "Hallowed Tablet", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 3085, name = "Hallowed Tablet", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.424, y = 0.688, where = "Ken'jai", npcId = 3707 },
                note = "Read the Hallowed Tablet and speak to Ken'jai outside the Den in the Valley of Trials.",
            },
        },
    },
    {
        name = "Garments of Darkness", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5651, name = "In Favor of Darkness", level = 5, questLevel = 4,
                starts = { map = 1420, x = 0.311, y = 0.660, where = "Dark Cleric Duesten", npcId = 2123 },
                ends = { map = 1420, x = 0.616, y = 0.522, where = "Dark Cleric Beryl", npcId = 2129 },
                note = "Speak to Dark Cleric Beryl in Tirisfal Glades.",
            },
            {
                id = 5650, name = "Garments of Darkness", level = 5, questLevel = 4,
                starts = { map = 1420, x = 0.616, y = 0.522, where = "Dark Cleric Beryl", npcId = 2129 },
                ends = { map = 1420, x = 0.616, y = 0.522, where = "Dark Cleric Beryl", npcId = 2129 },
                objectives = {
                    { kind = "kill", map = 1420, x = 0.592, y = 0.465, where = "Deathguard Kel", npcId = 12428, detail = "Kill Deathguard Kel" },
                },
            },
        },
    },
    {
        name = "Garments of Spirituality", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5649, name = "In Favor of Spirituality", level = 5, questLevel = 4,
                starts = { map = 1411, x = 0.424, y = 0.688, where = "Ken'jai", npcId = 3707 },
                ends = { map = 1411, x = 0.543, y = 0.429, where = "Tai'jin", npcId = 3706 },
                note = "Speak to Tai'jin in Durotar.",
            },
            {
                id = 5648, name = "Garments of Spirituality", level = 5, questLevel = 4,
                starts = { map = 1411, x = 0.543, y = 0.429, where = "Tai'jin", npcId = 3706 },
                ends = { map = 1411, x = 0.543, y = 0.429, where = "Tai'jin", npcId = 3706 },
                objectives = {
                    { kind = "kill", map = 1411, x = 0.531, y = 0.465, where = "Grunt Kor'ja", npcId = 12430, detail = "Kill Grunt Kor'ja" },
                },
            },
        },
    },
    {
        name = "Garments of the Light", class = "PRIEST", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 5623, name = "In Favor of the Light", level = 5, questLevel = 4,
                starts = { map = 1429, x = 0.498, y = 0.395, where = "Priestess Anetta", npcId = 375 },
                ends = { map = 1429, x = 0.433, y = 0.657, where = "Priestess Josetta", npcId = 377 },
                note = "Speak to Priestess Josetta in Elwynn Forest.",
            },
            {
                id = 5624, name = "Garments of the Light", level = 5, questLevel = 4,
                starts = { map = 1429, x = 0.433, y = 0.657, where = "Priestess Josetta", npcId = 377 },
                ends = { map = 1429, x = 0.433, y = 0.657, where = "Priestess Josetta", npcId = 377 },
                objectives = {
                    { kind = "kill", map = 1429, x = 0.481, y = 0.680, where = "Guard Roberts", npcId = 12423, detail = "Kill Guard Roberts" },
                },
            },
        },
    },
    {
        name = "Garments of the Light", class = "PRIEST", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 5626, name = "In Favor of the Light", level = 5, questLevel = 4,
                starts = { map = 1426, x = 0.286, y = 0.664, where = "Branstock Khalder", npcId = 837 },
                ends = { map = 1426, x = 0.473, y = 0.522, where = "Maxan Anvol", npcId = 1226 },
                note = "Speak to Maxan Anvol in Dun Morogh.",
            },
            {
                id = 5625, name = "Garments of the Light", level = 5, questLevel = 4,
                starts = { map = 1426, x = 0.473, y = 0.522, where = "Maxan Anvol", npcId = 1226 },
                ends = { map = 1426, x = 0.473, y = 0.522, where = "Maxan Anvol", npcId = 1226 },
                objectives = {
                    { kind = "kill", map = 1426, x = 0.458, y = 0.546, where = "Mountaineer Dolf", npcId = 12427, detail = "Kill Mountaineer Dolf" },
                },
            },
        },
    },
    {
        name = "Garments of the Moon", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5622, name = "In Favor of Elune", level = 5, questLevel = 4,
                starts = { map = 1438, x = 0.592, y = 0.404, where = "Shanda", npcId = 3595 },
                ends = { map = 1438, x = 0.556, y = 0.567, where = "Laurna Morninglight", npcId = 3600 },
                note = "Speak to Laurna Morninglight in Teldrassil.",
            },
            {
                id = 5621, name = "Garments of the Moon", level = 5, questLevel = 4,
                starts = { map = 1438, x = 0.556, y = 0.567, where = "Laurna Morninglight", npcId = 3600 },
                ends = { map = 1438, x = 0.556, y = 0.567, where = "Laurna Morninglight", npcId = 3600 },
                objectives = {
                    { kind = "kill", map = 1438, x = 0.572, y = 0.635, where = "Sentinel Shaya", npcId = 12429, detail = "Kill Sentinel Shaya" },
                },
            },
        },
    },
    {
        name = "Desperate Prayer", class = "PRIEST", faction = "Alliance", races = { "Human", "Dwarf" },
        quests = {
            {
                id = 5634, ids = { 5634, 5635, 5636, 5637, 5638, 5639, 5640 }, name = "Desperate Prayer", level = 10,
                starts = {
                    { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                    { map = 1429, x = 0.433, y = 0.657, where = "Priestess Josetta", npcId = 377 },
                    { map = 1438, x = 0.556, y = 0.567, where = "Laurna Morninglight", npcId = 3600 },
                    { map = 1426, x = 0.473, y = 0.522, where = "Maxan Anvol", npcId = 1226 },
                    { map = 1453, x = 0.207, y = 0.501, where = "Nara Meideros", npcId = 11397 },
                    { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                ends = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                note = "Speak to High Priestess Laurena in Stormwind.",
            },
        },
    },
    {
        name = "Hex of Weakness", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5652, name = "Hex of Weakness", level = 10,
                starts = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
            },
        },
    },
    {
        name = "Hex of Weakness", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5654, name = "Hex of Weakness", level = 10,
                starts = { map = 1411, x = 0.543, y = 0.429, where = "Tai'jin", npcId = 3706 },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                note = "Speak to Ur'kyo in Orgrimmar.",
            },
        },
    },
    {
        name = "Hex of Weakness", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5655, name = "Hex of Weakness", level = 10,
                starts = { map = 1412, x = 0.470, y = 0.588, where = "Var'jun", npcId = 11407 },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                note = "Speak to Ur'kyo in Orgrimmar.",
            },
        },
    },
    {
        name = "Hex of Weakness", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5656, name = "Hex of Weakness", level = 10,
                starts = {
                    { map = 1412, x = 0.349, y = 0.200, where = "Miles Welsh", npcId = 3044 },
                    { map = 1443, x = 0.885, y = 0.470, where = "Miles Welsh", npcId = 3044 },
                    { map = 1456, x = 0.253, y = 0.153, where = "Miles Welsh", npcId = 3044 },
                },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                note = "Speak to Ur'kyo in Orgrimmar.",
            },
        },
    },
    {
        name = "Hex of Weakness", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5657, name = "Hex of Weakness", level = 10,
                starts = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                note = "Speak to Ur'kyo in Orgrimmar.",
            },
        },
    },
    {
        name = "Returning Home", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5628, name = "Returning Home", level = 10,
                starts = { map = 1429, x = 0.433, y = 0.657, where = "Priestess Josetta", npcId = 377 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Returning Home", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5629, name = "Returning Home", level = 10,
                starts = { map = 1438, x = 0.556, y = 0.567, where = "Laurna Morninglight", npcId = 3600 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Returning Home", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5630, name = "Returning Home", level = 10,
                starts = { map = 1426, x = 0.473, y = 0.522, where = "Maxan Anvol", npcId = 1226 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Returning Home", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5631, name = "Returning Home", level = 10,
                starts = { map = 1453, x = 0.385, y = 0.269, where = "Brother Joshua", npcId = 5489 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Returning Home", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5632, name = "Returning Home", level = 10,
                starts = { map = 1453, x = 0.207, y = 0.501, where = "Nara Meideros", npcId = 11397 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Returning Home", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5633, name = "Returning Home", level = 10,
                starts = { map = 1455, x = 0.244, y = 0.092, where = "Braenna Flintcrag", npcId = 5142 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Stars of Elune", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5627, name = "Stars of Elune", level = 10,
                starts = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
            },
        },
    },
    {
        name = "Touch of Weakness", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5658, name = "Touch of Weakness", level = 10,
                starts = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
            },
        },
    },
    {
        name = "Touch of Weakness", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5660, name = "Touch of Weakness", level = 10,
                starts = { map = 1411, x = 0.543, y = 0.429, where = "Tai'jin", npcId = 3706 },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                note = "Speak to Aelthalyste in the Undercity.",
            },
        },
    },
    {
        name = "Touch of Weakness", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5661, name = "Touch of Weakness", level = 10,
                starts = { map = 1412, x = 0.470, y = 0.588, where = "Var'jun", npcId = 11407 },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                note = "Speak to Aelthalyste in the Undercity.",
            },
        },
    },
    {
        name = "Touch of Weakness", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5662, name = "Touch of Weakness", level = 10,
                starts = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                note = "Speak to Aelthalyste in the Undercity.",
            },
        },
    },
    {
        name = "Touch of Weakness", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5663, name = "Touch of Weakness", level = 10,
                starts = {
                    { map = 1412, x = 0.349, y = 0.200, where = "Miles Welsh", npcId = 3044 },
                    { map = 1443, x = 0.885, y = 0.470, where = "Miles Welsh", npcId = 3044 },
                    { map = 1456, x = 0.253, y = 0.153, where = "Miles Welsh", npcId = 3044 },
                },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                note = "Speak to Aelthalyste in the Undercity.",
            },
        },
    },
    {
        name = "A Lack of Fear", class = "PRIEST", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 5641, name = "A Lack of Fear", level = 20,
                starts = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                ends = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
            },
        },
    },
    {
        name = "A Lack of Fear", class = "PRIEST", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 5645, name = "A Lack of Fear", level = 20,
                starts = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                ends = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                note = "Speak to High Priest Rohan in Ironforge.",
            },
        },
    },
    {
        name = "A Lack of Fear", class = "PRIEST", faction = "Alliance", races = { "Dwarf" },
        quests = {
            {
                id = 5647, name = "A Lack of Fear", level = 20,
                starts = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                ends = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                note = "Speak to High Priest Rohan in Ironforge.",
            },
        },
    },
    {
        name = "Arcane Feedback", class = "PRIEST", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 5676, name = "Arcane Feedback", level = 20,
                starts = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                ends = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
            },
        },
    },
    {
        name = "Arcane Feedback", class = "PRIEST", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 5677, name = "Arcane Feedback", level = 20,
                starts = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                ends = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                note = "Speak to High Priestess Laurena in Stormwind.",
            },
        },
    },
    {
        name = "Arcane Feedback", class = "PRIEST", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 5678, name = "Arcane Feedback", level = 20,
                starts = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                ends = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                note = "Speak to High Priestess Laurena in Stormwind.",
            },
        },
    },
    {
        name = "Devouring Plague", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5644, name = "Devouring Plague", level = 20,
                starts = {
                    { map = 1412, x = 0.349, y = 0.200, where = "Miles Welsh", npcId = 3044 },
                    { map = 1443, x = 0.885, y = 0.470, where = "Miles Welsh", npcId = 3044 },
                    { map = 1456, x = 0.253, y = 0.153, where = "Miles Welsh", npcId = 3044 },
                },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                note = "Speak to Aelthalyste in the Undercity.",
            },
        },
    },
    {
        name = "Devouring Plague", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5646, name = "Devouring Plague", level = 20,
                starts = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                note = "Speak to Aelthalyste in the Undercity.",
            },
        },
    },
    {
        name = "Devouring Plague", class = "PRIEST", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 5679, name = "Devouring Plague", level = 20,
                starts = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                ends = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
            },
        },
    },
    {
        name = "Elune's Grace", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5672, name = "Elune's Grace", level = 20,
                starts = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
            },
        },
    },
    {
        name = "Elune's Grace", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5673, name = "Elune's Grace", level = 20,
                starts = { map = 1453, x = 0.386, y = 0.261, where = "High Priestess Laurena", npcId = 376 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Elune's Grace", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5674, name = "Elune's Grace", level = 20,
                starts = { map = 1438, x = 0.556, y = 0.567, where = "Laurna Morninglight", npcId = 3600 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Elune's Grace", class = "PRIEST", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5675, name = "Elune's Grace", level = 20,
                starts = { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406 },
                ends = {
                    { map = 1438, x = 0.254, y = 0.638, where = "Priestess Alathea", npcId = 11401 },
                    { map = 1457, x = 0.395, y = 0.812, where = "Priestess Alathea", npcId = 11401 },
                },
                note = "Speak to Priestess Alathea in Darnassus.",
            },
        },
    },
    {
        name = "Shadowguard", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5642, name = "Shadowguard", level = 20,
                starts = {
                    { map = 1412, x = 0.349, y = 0.200, where = "Miles Welsh", npcId = 3044 },
                    { map = 1443, x = 0.885, y = 0.470, where = "Miles Welsh", npcId = 3044 },
                    { map = 1456, x = 0.253, y = 0.153, where = "Miles Welsh", npcId = 3044 },
                },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                note = "Speak to Ur'kyo in Orgrimmar.",
            },
        },
    },
    {
        name = "Shadowguard", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5643, name = "Shadowguard", level = 20,
                starts = {
                    { map = 1420, x = 0.582, y = 0.689, where = "Aelthalyste", npcId = 4606 },
                    { map = 1458, x = 0.490, y = 0.183, where = "Aelthalyste", npcId = 4606 },
                },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                note = "Speak to Ur'kyo in Orgrimmar.",
            },
        },
    },
    {
        name = "Shadowguard", class = "PRIEST", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 5680, name = "Shadowguard", level = 20,
                starts = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
                ends = {
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018 },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018 },
                },
            },
        },
    },
    {
        name = "Blood of Morphaz", class = "PRIEST",
        quests = {
            {
                id = 8254, name = "Cenarion Aid", level = 50, questLevel = 52,
                starts = {
                    { map = 1453, x = 0.385, y = 0.269, where = "Brother Joshua", npcId = 5489, fac = "A" },
                    { map = 1411, x = 0.419, y = 0.101, where = "Ur'kyo", npcId = 6018, fac = "H" },
                    { map = 1454, x = 0.356, y = 0.878, where = "Ur'kyo", npcId = 6018, fac = "H" },
                    { map = 1455, x = 0.247, y = 0.082, where = "High Priest Rohan", npcId = 11406, fac = "A" },
                },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                note = "Seek out Ogtinc in Azshara.",
            },
            {
                id = 8255, name = "Of Coursers We Know", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
            },
            {
                id = 8256, name = "The Ichor of Undeath", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                ends = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
            },
            {
                id = 8257, name = "Blood of Morphaz", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.424, y = 0.426, where = "Ogtinc", npcId = 8405 },
                ends = { map = 1448, x = 0.512, y = 0.821, where = "Greta Mosshoof", npcId = 10922 },
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "PRIEST", faction = "Alliance",
        quests = {
            {
                id = 8909, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8916-178", name = "An Earnest Proposition", class = "PRIEST", faction = "Horde",
        quests = {
            {
                id = 8916, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8955-77", name = "Anthion's Parting Words", class = "PRIEST", faction = "Alliance",
        quests = {
            {
                id = 8955, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9019-178", name = "Anthion's Parting Words", class = "PRIEST", faction = "Horde",
        quests = {
            {
                id = 9019, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Return to Mokvar in Orgimmar with a set of Devout Sandals, Devout Skirt and Devout Mantle.",
            },
        },
    },
    {
        name = "Armaments of War", class = "PRIEST",
        quests = {
            {
                id = 8379, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        name = "Just Compensation", class = "PRIEST", faction = "Alliance",
        quests = {
            {
                id = 8934, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Devout Belt and a set of Devout Gloves to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "PRIEST", faction = "Horde",
        quests = {
            {
                id = 8940, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Devout Belt and a set of Devout Gloves to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Paragons of Power: The Confessor's Wraps", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8061, name = "Paragons of Power: The Confessor's Wraps", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        id = "class-9003-77", name = "Saving the Best for Last", class = "PRIEST", faction = "Alliance",
        quests = {
            {
                id = 9003, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Devout Crown and Devout Robe.",
            },
        },
    },
    {
        id = "class-9009-178", name = "Saving the Best for Last", class = "PRIEST", faction = "Horde",
        quests = {
            {
                id = 9009, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Devout Crown and Devout Robe.",
            },
        },
    },
    {
        name = "The All-Seeing Eye of Zuldazar", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8049, name = "The Eye of Zuldazar", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8050, name = "The Eye of Zuldazar", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8051, name = "The Eye of Zuldazar", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8052, name = "The All-Seeing Eye of Zuldazar", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Atiesh, Greatstaff of the Guardian", class = "PRIEST",
        quests = {
            {
                id = 9257, name = "Atiesh, Greatstaff of the Guardian", level = 60,
                starts = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                ends = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                objectives = {
                    { kind = "kill", where = "Atiesh", detail = "Kill Atiesh" },
                },
            },
        },
    },
    {
        name = "Belt of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9117, name = "Belt of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Bindings of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9118, name = "Bindings of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Circlet of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9113, name = "Circlet of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Gavel of Infinite Wisdom", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8705, name = "Gavel of Infinite Wisdom", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Gloves of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9116, name = "Gloves of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Leggings of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9112, name = "Leggings of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Paragons of Power: The Confessor's Bindings", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8070, name = "Paragons of Power: The Confessor's Bindings", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Paragons of Power: The Confessor's Mantle", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8071, name = "Paragons of Power: The Confessor's Mantle", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Ring of Infinite Wisdom", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8697, name = "Ring of Infinite Wisdom", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Robe of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9111, name = "Robe of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Sandals of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9115, name = "Sandals of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Shoulderpads of Faith", class = "PRIEST", folder = "Tier 0.5",
        quests = {
            {
                id = 9114, name = "Shoulderpads of Faith", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
                ends = { map = 1423, x = 0.815, y = 0.582, where = "Father Inigo Montoy", npcId = 16113 },
            },
        },
    },
    {
        name = "Shroud of Infinite Wisdom", class = "PRIEST", folder = "Tier 1.5",
        quests = {
            {
                id = 8689, name = "Shroud of Infinite Wisdom", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "The Balance of Light and Shadow", class = "PRIEST",
        quests = {
            {
                id = 7621, name = "A Warning", level = 60,
                starts = { map = 1423, x = 0.209, y = 0.184, where = "Eris Havenfire", npcId = 14494 },
                ends = { map = 1423, x = 0.209, y = 0.184, where = "Eris Havenfire", npcId = 14494 },
            },
            {
                id = 7622, name = "The Balance of Light and Shadow", level = 60,
                starts = { map = 1423, x = 0.209, y = 0.184, where = "Eris Havenfire", npcId = 14494 },
                ends = { map = 1423, x = 0.209, y = 0.184, where = "Eris Havenfire", npcId = 14494 },
            },
        },
    },
    {
        name = "Rune-Inscribed Note", class = "SHAMAN", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 3093, name = "Rune-Inscribed Note", level = 1,
                starts = { map = 1412, x = 0.449, y = 0.771, where = "Grull Hawkwind", npcId = 2980 },
                ends = { map = 1412, x = 0.450, y = 0.759, where = "Meela Dawnstrider", npcId = 3062 },
                note = "Read the Rune-Inscribed Note and speak to Meela Dawnstrider in Camp Narache.",
            },
        },
    },
    {
        name = "Rune-Inscribed Parchment", class = "SHAMAN", faction = "Horde", races = { "Orc" },
        quests = {
            {
                id = 3089, name = "Rune-Inscribed Parchment", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.424, y = 0.690, where = "Shikrik", npcId = 3157 },
                note = "Read the Rune-Inscribed Parchment and speak to Shikrik in the Valley of Trials.",
            },
        },
    },
    {
        name = "Rune-Inscribed Tablet", class = "SHAMAN", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 3084, name = "Rune-Inscribed Tablet", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.424, y = 0.690, where = "Shikrik", npcId = 3157 },
                note = "Speak to Shikrik in the Valley of Trials.",
            },
        },
    },
    {
        name = "Call of Earth", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1516, name = "Call of Earth", level = 4,
                starts = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                ends = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                note = "Bring 2 Felstalker Hooves to Canaga Earthcaller in the Valley of Trials.",
            },
            {
                id = 1517, name = "Call of Earth", level = 4,
                starts = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                ends = {
                    { map = 1411, x = 0.440, y = 0.762, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1412, x = 0.539, y = 0.805, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1413, x = 0.682, y = 0.369, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                },
                note = "Find Spirit Rock and drink the Earth Sapta.",
            },
            {
                id = 1518, name = "Call of Earth", level = 4,
                starts = {
                    { map = 1411, x = 0.440, y = 0.762, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1412, x = 0.539, y = 0.805, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1413, x = 0.682, y = 0.369, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                },
                ends = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                note = "Bring the Rough Quartz to Canaga Earthcaller in the Valley of Trials.",
            },
        },
    },
    {
        name = "Call of Earth", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1519, name = "Call of Earth", level = 4,
                starts = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                ends = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                note = "Bring 2 applications of Ritual Salve to Seer Ravenfeather in Camp Narache.",
            },
            {
                id = 1520, name = "Call of Earth", level = 4,
                starts = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                ends = {
                    { map = 1411, x = 0.440, y = 0.762, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1412, x = 0.539, y = 0.805, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1413, x = 0.682, y = 0.369, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                },
                note = "Find Kodo Rock and drink the Earth Sapta.",
            },
            {
                id = 1521, name = "Call of Earth", level = 4,
                starts = {
                    { map = 1411, x = 0.440, y = 0.762, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1412, x = 0.539, y = 0.805, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1413, x = 0.682, y = 0.369, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                },
                ends = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                note = "Bring the Rough Quartz to Seer Ravenfeather in Camp Narache.",
            },
        },
    },
    {
        name = "Earth Sapta", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1519, name = "Call of Earth", level = 4,
                starts = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                ends = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                note = "Bring 2 applications of Ritual Salve to Seer Ravenfeather in Camp Narache.",
            },
            {
                id = 1520, name = "Call of Earth", level = 4,
                starts = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                ends = {
                    { map = 1411, x = 0.440, y = 0.762, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1412, x = 0.539, y = 0.805, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1413, x = 0.682, y = 0.369, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                },
                note = "Find Kodo Rock and drink the Earth Sapta.",
            },
            {
                id = 1462, name = "Earth Sapta", level = 4,
                starts = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                ends = { map = 1412, x = 0.447, y = 0.762, where = "Seer Ravenfeather", npcId = 5888 },
                note = "Speak to Seer Ravenfeather for another Earth Sapta.",
            },
        },
    },
    {
        name = "Earth Sapta", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1516, name = "Call of Earth", level = 4,
                starts = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                ends = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                note = "Bring 2 Felstalker Hooves to Canaga Earthcaller in the Valley of Trials.",
            },
            {
                id = 1517, name = "Call of Earth", level = 4,
                starts = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                ends = {
                    { map = 1411, x = 0.440, y = 0.762, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1412, x = 0.539, y = 0.805, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                    { map = 1413, x = 0.682, y = 0.369, where = "Minor Manifestation of Earth", npcId = 5891, fac = false },
                },
                note = "Find Spirit Rock and drink the Earth Sapta.",
            },
            {
                id = 1463, name = "Earth Sapta", level = 4,
                starts = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                ends = { map = 1411, x = 0.424, y = 0.692, where = "Canaga Earthcaller", npcId = 5887 },
                note = "Speak to Canaga Earthcaller for another Earth Sapta.",
            },
        },
    },
    {
        name = "Call of Fire", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1522, ids = { 1522, 1523, 2983, 2984 }, name = "Call of Fire", level = 10,
                starts = {
                    { map = 1412, x = 0.484, y = 0.592, where = "Narm Skychaser", npcId = 3066 },
                    { map = 1411, x = 0.544, y = 0.426, where = "Swart", npcId = 3173 },
                    { map = 1454, x = 0.380, y = 0.377, where = "Searn Firewarder", npcId = 5892 },
                    { map = 1456, x = 0.252, y = 0.205, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1412, x = 0.349, y = 0.210, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1443, x = 0.885, y = 0.482, where = "Xanis Flameweaver", npcId = 5906 },
                },
                ends = { map = 1413, x = 0.559, y = 0.199, where = "Kranal Fiss", npcId = 5907 },
                note = "Find Kranal Fiss in the Barrens.",
            },
            {
                id = 1524, name = "Call of Fire", level = 10, questLevel = 11,
                starts = { map = 1413, x = 0.559, y = 0.199, where = "Kranal Fiss", npcId = 5907 },
                ends = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                note = "Bring the Torch of the Dormant Flame to Telf Joolam in Durotar.",
            },
            {
                id = 1525, name = "Call of Fire", level = 10, questLevel = 12,
                starts = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                ends = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                note = "Bring 1 Fire Tar and 1 Reagent Pouch to Telf Joolam in Durotar.",
            },
            {
                id = 1526, name = "Call of Fire", level = 10, questLevel = 13,
                starts = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                ends = { map = 1411, x = 0.390, y = 0.582, where = "Brazier of the Dormant Flame", fac = false },
            },
            {
                id = 1527, name = "Call of Fire", level = 10, questLevel = 13,
                starts = { map = 1411, x = 0.390, y = 0.582, where = "Brazier of the Dormant Flame", fac = false },
                ends = { map = 1413, x = 0.559, y = 0.199, where = "Kranal Fiss", npcId = 5907 },
                note = "Bring the Torch of Eternal Flame to Kranal Fiss in the Barrens.",
            },
        },
    },
    {
        name = "Fire Sapta", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1522, ids = { 1522, 1523, 2983, 2984 }, name = "Call of Fire", level = 10,
                starts = {
                    { map = 1412, x = 0.484, y = 0.592, where = "Narm Skychaser", npcId = 3066 },
                    { map = 1411, x = 0.544, y = 0.426, where = "Swart", npcId = 3173 },
                    { map = 1454, x = 0.380, y = 0.377, where = "Searn Firewarder", npcId = 5892 },
                    { map = 1456, x = 0.252, y = 0.205, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1412, x = 0.349, y = 0.210, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1443, x = 0.885, y = 0.482, where = "Xanis Flameweaver", npcId = 5906 },
                },
                ends = { map = 1413, x = 0.559, y = 0.199, where = "Kranal Fiss", npcId = 5907 },
                note = "Find Kranal Fiss in the Barrens.",
            },
            {
                id = 1524, name = "Call of Fire", level = 10, questLevel = 11,
                starts = { map = 1413, x = 0.559, y = 0.199, where = "Kranal Fiss", npcId = 5907 },
                ends = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                note = "Bring the Torch of the Dormant Flame to Telf Joolam in Durotar.",
            },
            {
                id = 1525, name = "Call of Fire", level = 10, questLevel = 12,
                starts = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                ends = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                note = "Bring 1 Fire Tar and 1 Reagent Pouch to Telf Joolam in Durotar.",
            },
            {
                id = 1526, name = "Call of Fire", level = 10, questLevel = 13,
                starts = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                ends = { map = 1411, x = 0.390, y = 0.582, where = "Brazier of the Dormant Flame", fac = false },
            },
            {
                id = 1464, name = "Fire Sapta", level = 10, questLevel = 13,
                starts = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                ends = {
                    { map = 1411, x = 0.386, y = 0.590, where = "Telf Joolam", npcId = 5900 },
                    { map = 1413, x = 0.654, y = 0.279, where = "Telf Joolam", npcId = 5900 },
                },
                note = "Speak to Telf Joolam for another Fire Sapta.",
            },
        },
    },
    {
        name = "Call of Water", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1528, ids = { 1528, 1529, 2985, 2986 }, name = "Call of Water", level = 20,
                starts = {
                    { map = 1454, x = 0.380, y = 0.377, where = "Searn Firewarder", npcId = 5892 },
                    { map = 1443, x = 0.885, y = 0.482, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1412, x = 0.349, y = 0.210, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1456, x = 0.252, y = 0.205, where = "Xanis Flameweaver", npcId = 5906 },
                },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Find Islen Waterseer in the Barrens.",
            },
            {
                id = 1530, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                note = "Find Brine in Southern Barrens.",
            },
            {
                id = 1535, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 1536, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 1534, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 220, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Bring the Vial of Purest Water to Islen Waterseer in the Barrens.",
            },
            {
                id = 63, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1421, x = 0.383, y = 0.446, where = "Brazier of Everfount", fac = false },
            },
            {
                id = 100, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1421, x = 0.383, y = 0.446, where = "Brazier of Everfount", fac = false },
                note = "Speak to the Minor Manifestation of Water in Silverpine Forest.",
            },
            {
                id = 1103, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1421, x = 0.373, y = 0.442, where = "Tiev Mordune", npcId = 7007 },
                ends = { map = 1421, x = 0.373, y = 0.442, where = "Tiev Mordune", npcId = 7007 },
            },
        },
    },
    {
        name = "Call of Water", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1528, ids = { 1528, 1529, 2985, 2986 }, name = "Call of Water", level = 20,
                starts = {
                    { map = 1454, x = 0.380, y = 0.377, where = "Searn Firewarder", npcId = 5892 },
                    { map = 1443, x = 0.885, y = 0.482, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1412, x = 0.349, y = 0.210, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1456, x = 0.252, y = 0.205, where = "Xanis Flameweaver", npcId = 5906 },
                },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Find Islen Waterseer in the Barrens.",
            },
            {
                id = 1530, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                note = "Find Brine in Southern Barrens.",
            },
            {
                id = 1535, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 1536, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 1534, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 220, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Bring the Vial of Purest Water to Islen Waterseer in the Barrens.",
            },
            {
                id = 63, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1421, x = 0.383, y = 0.446, where = "Brazier of Everfount", fac = false },
            },
            {
                id = 100, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1421, x = 0.383, y = 0.446, where = "Brazier of Everfount", fac = false },
                note = "Speak to the Minor Manifestation of Water in Silverpine Forest.",
            },
            {
                id = 96, name = "Call of Water", level = 20, questLevel = 23,
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Bring the Shard of Water to Islen Waterseer in the Barrens.",
            },
        },
    },
    {
        name = "Water Sapta", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1528, ids = { 1528, 1529, 2985, 2986 }, name = "Call of Water", level = 20,
                starts = {
                    { map = 1454, x = 0.380, y = 0.377, where = "Searn Firewarder", npcId = 5892 },
                    { map = 1443, x = 0.885, y = 0.482, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1412, x = 0.349, y = 0.210, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1456, x = 0.252, y = 0.205, where = "Xanis Flameweaver", npcId = 5906 },
                },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Find Islen Waterseer in the Barrens.",
            },
            {
                id = 1530, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                note = "Find Brine in Southern Barrens.",
            },
            {
                id = 1535, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 1536, name = "Call of Water", level = 20, questLevel = 22,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 1534, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
            },
            {
                id = 220, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.434, y = 0.774, where = "Brine", npcId = 5899 },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                note = "Bring the Vial of Purest Water to Islen Waterseer in the Barrens.",
            },
            {
                id = 63, name = "Call of Water", level = 20, questLevel = 23,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1421, x = 0.383, y = 0.446, where = "Brazier of Everfount", fac = false },
            },
            {
                id = 972, name = "Water Sapta", level = 20,
                starts = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
                ends = { map = 1413, x = 0.658, y = 0.438, where = "Islen Waterseer", npcId = 5901, fac = false },
            },
        },
    },
    {
        name = "Call of Air", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1531, name = "Call of Air", level = 30,
                starts = { map = 1454, x = 0.380, y = 0.377, where = "Searn Firewarder", npcId = 5892 },
                ends = { map = 1441, x = 0.535, y = 0.426, where = "Prate Cloudseer", npcId = 5905 },
                note = "Find Prate Cloudseer in Thousand Needles.",
            },
        },
    },
    {
        name = "Call of Air", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 1532, name = "Call of Air", level = 30,
                starts = {
                    { map = 1412, x = 0.349, y = 0.210, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1443, x = 0.885, y = 0.482, where = "Xanis Flameweaver", npcId = 5906 },
                    { map = 1456, x = 0.252, y = 0.205, where = "Xanis Flameweaver", npcId = 5906 },
                },
                ends = { map = 1441, x = 0.535, y = 0.426, where = "Prate Cloudseer", npcId = 5905 },
                note = "Find Prate Cloudseer in Thousand Needles.",
            },
        },
    },
    {
        name = "Da Voodoo", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 8410, ids = { 8410, 8411 }, name = "Elemental Mastery", level = 50, questLevel = 52,
                starts = {
                    { map = 1412, x = 0.343, y = 0.207, where = "Beram Skychaser", npcId = 3032 },
                    { map = 1443, x = 0.878, y = 0.478, where = "Beram Skychaser", npcId = 3032 },
                    { map = 1456, x = 0.220, y = 0.188, where = "Beram Skychaser", npcId = 3032 },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                },
                note = "Collect a sample of air, fire, earth and water for Bath'rah the Windwatcher.",
            },
            {
                id = 8412, name = "Spirit Totem", level = 50, questLevel = 52,
                starts = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                },
                note = "Bring the pieces for the spirit totem to Bath'rah the Windwatcher.",
            },
            {
                id = 8413, name = "Da Voodoo", level = 50, questLevel = 52,
                starts = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                },
                ends = {
                    { map = 1416, x = 0.805, y = 0.669, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                    { map = 1424, x = 0.793, y = 0.070, where = "Bath'rah the Windwatcher", npcId = 6176, fac = false },
                },
                note = "Bring the voodoo feathers to Bath'rah the Windwatcher.",
            },
        },
    },
    {
        name = "Again Into the Great Ossuary", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 7667, name = "Material Assistance", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
                ends = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
            },
            {
                id = 8258, name = "The Darkreaver Menace", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
                ends = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
            },
            {
                id = 7669, name = "Again Into the Great Ossuary", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
                ends = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
            },
        },
    },
    {
        id = "class-8918-178", name = "An Earnest Proposition", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 8918, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8957-178", name = "Anthion's Parting Words", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 8957, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Armaments of War", class = "SHAMAN",
        quests = {
            {
                id = 8380, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        id = "class-8942-178", name = "Just Compensation", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 8942, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Paragons of Power: The Augur's Bracers", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8056, name = "Paragons of Power: The Augur's Bracers", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 9011, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Coif of Elements and Vest of Elements.",
            },
        },
    },
    {
        name = "The Darkreaver Menace", class = "SHAMAN", faction = "Horde",
        quests = {
            {
                id = 7667, name = "Material Assistance", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
                ends = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
            },
            {
                id = 7668, name = "The Darkreaver Menace", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
                ends = { map = 1454, x = 0.387, y = 0.359, where = "Sagorne Creststrider", npcId = 13417 },
            },
        },
    },
    {
        name = "The Unmarred Vision of Voodress", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8116, name = "Vision of Voodress", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
            {
                id = 8117, name = "Vision of Voodress", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
            {
                id = 8118, name = "Vision of Voodress", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
            {
                id = 8119, name = "The Unmarred Vision of Voodress", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Cloak of the Gathering Storm", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8690, name = "Cloak of the Gathering Storm", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Earthshatter Boots", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9072, name = "Earthshatter Boots", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Girdle", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9074, name = "Earthshatter Girdle", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Handguards", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9073, name = "Earthshatter Handguards", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Headpiece", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9070, name = "Earthshatter Headpiece", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Legguards", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9069, name = "Earthshatter Legguards", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Spaulders", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9071, name = "Earthshatter Spaulders", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Tunic", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9068, name = "Earthshatter Tunic", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Earthshatter Wristguards", class = "SHAMAN", folder = "Tier 0.5",
        quests = {
            {
                id = 9075, name = "Earthshatter Wristguards", level = 60,
                starts = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
                ends = { map = 1423, x = 0.811, y = 0.590, where = "Rimblat Earthshatter", npcId = 16134 },
            },
        },
    },
    {
        name = "Hammer of the Gathering Storm", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8706, name = "Hammer of the Gathering Storm", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Paragons of Power: The Augur's Belt", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8074, name = "Paragons of Power: The Augur's Belt", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Paragons of Power: The Augur's Hauberk", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8075, name = "Paragons of Power: The Augur's Hauberk", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Ring of the Gathering Storm", class = "SHAMAN", folder = "Tier 1.5",
        quests = {
            {
                id = 8698, name = "Ring of the Gathering Storm", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Glyphic Letter", class = "MAGE", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3104, name = "Glyphic Letter", level = 1,
                starts = { map = 1429, x = 0.489, y = 0.416, where = "Marshal McBride", npcId = 197 },
                ends = { map = 1429, x = 0.497, y = 0.394, where = "Khelden Bremen", npcId = 198 },
                note = "Read the Glyphic Letter and speak to Khelden Bremen inside Northshire Abbey.",
            },
        },
    },
    {
        name = "Glyphic Memorandum", class = "MAGE", faction = "Alliance", races = { "Gnome" },
        quests = {
            {
                id = 3114, name = "Glyphic Memorandum", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.287, y = 0.664, where = "Marryk Nurribit", npcId = 944 },
            },
        },
    },
    {
        name = "Glyphic Scroll", class = "MAGE", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 3098, name = "Glyphic Scroll", level = 1,
                starts = { map = 1420, x = 0.308, y = 0.662, where = "Shadow Priest Sarvis", npcId = 1569 },
                ends = { map = 1420, x = 0.309, y = 0.661, where = "Isabella", npcId = 2124 },
                note = "Read the Glyphic Scroll and speak to Isabella in the church in Deathknell.",
            },
        },
    },
    {
        name = "Glyphic Tablet", class = "MAGE", faction = "Horde", races = { "Troll" },
        quests = {
            {
                id = 3086, name = "Glyphic Tablet", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.425, y = 0.690, where = "Mai'ah", npcId = 5884 },
            },
        },
    },
    {
        name = "Ju-Ju Heaps", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 1884, name = "Ju-Ju Heaps", level = 10,
                starts = { map = 1411, x = 0.563, y = 0.751, where = "Un'Thuwa", npcId = 5880 },
                ends = { map = 1411, x = 0.563, y = 0.751, where = "Un'Thuwa", npcId = 5880 },
                objectives = {
                    { kind = "object", map = 1411, x = 0.678, y = 0.834, where = "Ju-Ju Heap", detail = "Destroy 4 Ju-Ju Heaps, then return to Un'thuwa in Sen'jin Village." },
                },
            },
        },
    },
    {
        name = "Mage-tastic Gizmonitor", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 1880, name = "Mage-tastic Gizmonitor", level = 10,
                starts = { map = 1455, x = 0.272, y = 0.083, where = "Bink", npcId = 5144 },
                ends = { map = 1455, x = 0.272, y = 0.083, where = "Bink", npcId = 5144 },
                note = "Bring Bink her Mage-tastic Gizmonitor.",
            },
        },
    },
    {
        name = "Mirror Lake", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 1861, name = "Mirror Lake", level = 10,
                starts = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                ends = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                note = "Bring a Mirror Lake sample to Jennea Cannon in Stormwind.",
            },
        },
    },
    {
        name = "Speak with Anastasia", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 1881, name = "Speak with Anastasia", level = 10,
                starts = { map = 1420, x = 0.620, y = 0.525, where = "Cain Firesong", npcId = 2128 },
                ends = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                note = "Speak with Anastasia Hartwell.",
            },
        },
    },
    {
        name = "Speak with Bink", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 1879, name = "Speak with Bink", level = 10,
                starts = { map = 1426, x = 0.475, y = 0.521, where = "Magis Sparkmantle", npcId = 1228 },
                ends = { map = 1455, x = 0.272, y = 0.083, where = "Bink", npcId = 5144 },
                note = "Speak with Bink in Ironforge.",
            },
        },
    },
    {
        name = "Speak with Jennea", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 1860, name = "Speak with Jennea", level = 10,
                starts = { map = 1429, x = 0.432, y = 0.662, where = "Zaldimar Wefhellt", npcId = 328 },
                ends = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                note = "Speak with Jennea Cannon in Stormwind.",
            },
        },
    },
    {
        name = "Speak with Un'thuwa", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 1883, name = "Speak with Un'thuwa", level = 10,
                starts = {
                    { map = 1412, x = 0.349, y = 0.211, where = "Thurston Xane", npcId = 3049 },
                    { map = 1443, x = 0.885, y = 0.483, where = "Thurston Xane", npcId = 3049 },
                    { map = 1456, x = 0.252, y = 0.210, where = "Thurston Xane", npcId = 3049 },
                    { map = 1411, x = 0.429, y = 0.097, where = "Uthel'nay", npcId = 7311 },
                    { map = 1454, x = 0.392, y = 0.863, where = "Uthel'nay", npcId = 7311 },
                },
                ends = { map = 1411, x = 0.563, y = 0.751, where = "Un'Thuwa", npcId = 5880 },
                note = "Speak with Un'thuwa.",
            },
        },
    },
    {
        name = "The Balnir Farmstead", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 1882, name = "The Balnir Farmstead", level = 10,
                starts = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                ends = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                note = "Bring Balnir Snapdragons to Anastasia Hartwell in the Mage Quarter of the Undercity.",
            },
        },
    },
    {
        name = "Manaweave Robe", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 1919, name = "Report to Jennea", level = 15,
                starts = {
                    { map = 1429, x = 0.432, y = 0.662, where = "Zaldimar Wefhellt", npcId = 328 },
                    { map = 1426, x = 0.475, y = 0.521, where = "Magis Sparkmantle", npcId = 1228 },
                    { map = 1455, x = 0.272, y = 0.086, where = "Dink", npcId = 7312 },
                },
                ends = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                note = "Speak with Jennea Cannon in Stormwind.",
            },
            {
                id = 1920, name = "Investigate the Blue Recluse", level = 15, questLevel = 16,
                starts = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                ends = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
            },
            {
                id = 1921, name = "Gathering Materials", level = 15,
                starts = { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                ends = { map = 1453, x = 0.416, y = 0.763, where = "Wynne Larson", npcId = 1309 },
                note = "Bring 10 Linen and the 6 Charged Rift Gems to Wynne Larson in Stormwind.",
            },
            {
                id = 1941, name = "Manaweave Robe", level = 15,
                starts = { map = 1453, x = 0.416, y = 0.763, where = "Wynne Larson", npcId = 1309 },
                ends = { map = 1453, x = 0.416, y = 0.763, where = "Wynne Larson", npcId = 1309 },
            },
        },
    },
    {
        name = "Spellfire Robes", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 1959, name = "Report to Anastasia", level = 15,
                starts = {
                    { map = 1412, x = 0.349, y = 0.211, where = "Thurston Xane", npcId = 3049 },
                    { map = 1443, x = 0.885, y = 0.483, where = "Thurston Xane", npcId = 3049 },
                    { map = 1456, x = 0.252, y = 0.210, where = "Thurston Xane", npcId = 3049 },
                    { map = 1411, x = 0.429, y = 0.097, where = "Uthel'nay", npcId = 7311 },
                    { map = 1454, x = 0.392, y = 0.863, where = "Uthel'nay", npcId = 7311 },
                },
                ends = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                note = "Speak with Anastasia Hartwell.",
            },
            {
                id = 1960, name = "Investigate the Alchemist Shop", level = 15, questLevel = 16,
                starts = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                ends = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
            },
            {
                id = 1961, name = "Gathering Materials", level = 15,
                starts = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                ends = { map = 1458, x = 0.708, y = 0.307, where = "Josef Gregorian", npcId = 4576 },
                note = "Bring 10 Linen and 6 Dalaran Mana Gems to Josef Gregorian.",
            },
            {
                id = 1962, name = "Spellfire Robes", level = 15,
                starts = { map = 1458, x = 0.708, y = 0.307, where = "Josef Gregorian", npcId = 4576 },
                ends = { map = 1458, x = 0.708, y = 0.307, where = "Josef Gregorian", npcId = 4576 },
            },
        },
    },
    {
        name = "Astral Knot Garment", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 1939, name = "High Sorcerer Andromath", level = 26,
                starts = {
                    { map = 1455, x = 0.272, y = 0.083, where = "Bink", npcId = 5144 },
                    { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497 },
                },
                ends = { map = 1453, x = 0.375, y = 0.817, where = "High Sorcerer Andromath", npcId = 5694 },
                note = "Speak with High Sorcerer Andromath.",
            },
            {
                id = 1938, name = "Ur's Treatise on Shadow Magic", level = 26, questLevel = 28,
                starts = { map = 1453, x = 0.375, y = 0.817, where = "High Sorcerer Andromath", npcId = 5694 },
                ends = { map = 1453, x = 0.375, y = 0.817, where = "High Sorcerer Andromath", npcId = 5694 },
                note = "Bring Ur's Treatise on Shadow Magic to High Sorcerer Andromath in Stormwind.",
            },
            {
                id = 1940, name = "Pristine Spider Silk", level = 26,
                starts = { map = 1453, x = 0.375, y = 0.817, where = "High Sorcerer Andromath", npcId = 5694 },
                ends = { map = 1453, x = 0.416, y = 0.763, where = "Wynne Larson", npcId = 1309 },
                note = "Bring 8 Pristine Spider Silk to Wynne Larson in Stormwind.",
            },
            {
                id = 1942, name = "Astral Knot Garment", level = 26,
                starts = { map = 1453, x = 0.416, y = 0.763, where = "Wynne Larson", npcId = 1309 },
                ends = { map = 1453, x = 0.416, y = 0.763, where = "Wynne Larson", npcId = 1309 },
            },
        },
    },
    {
        name = "Nether-lace Garment", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 1943, name = "Speak with Deino", level = 26,
                starts = {
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568 },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568 },
                },
                ends = {
                    { map = 1411, x = 0.427, y = 0.096, where = "Deino", npcId = 5885 },
                    { map = 1454, x = 0.384, y = 0.861, where = "Deino", npcId = 5885 },
                },
                note = "Speak with Deino.",
            },
            {
                id = 1944, name = "Waters of Xavian", level = 26,
                starts = {
                    { map = 1411, x = 0.427, y = 0.096, where = "Deino", npcId = 5885 },
                    { map = 1454, x = 0.384, y = 0.861, where = "Deino", npcId = 5885 },
                },
                ends = {
                    { map = 1411, x = 0.427, y = 0.096, where = "Deino", npcId = 5885 },
                    { map = 1454, x = 0.384, y = 0.861, where = "Deino", npcId = 5885 },
                },
                note = "Bring the Xavian Water Sample to Deino in Orgrimmar.",
            },
            {
                id = 1945, name = "Laughing Sisters", level = 26,
                starts = {
                    { map = 1411, x = 0.427, y = 0.096, where = "Deino", npcId = 5885 },
                    { map = 1454, x = 0.384, y = 0.861, where = "Deino", npcId = 5885 },
                },
                ends = { map = 1413, x = 0.522, y = 0.317, where = "Kil'hala", npcId = 3484 },
                note = "Bring 12 Laughing Sister's Hairs to Kil'hala at the Crossroads.",
            },
            {
                id = 1946, name = "Nether-lace Garment", level = 26,
                starts = { map = 1413, x = 0.522, y = 0.317, where = "Kil'hala", npcId = 3484 },
                ends = { map = 1413, x = 0.522, y = 0.317, where = "Kil'hala", npcId = 3484 },
            },
        },
    },
    {
        name = "Mage's Wand", class = "MAGE",
        quests = {
            {
                id = 1947, name = "Journey to the Marsh", level = 30, questLevel = 38,
                starts = {
                    { map = 1412, x = 0.350, y = 0.197, where = "Ursyn Ghull", npcId = 3048, fac = "H" },
                    { map = 1443, x = 0.886, y = 0.467, where = "Ursyn Ghull", npcId = 3048, fac = "H" },
                    { map = 1456, x = 0.257, y = 0.142, where = "Ursyn Ghull", npcId = 3048, fac = "H" },
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568, fac = "H" },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568, fac = "H" },
                    { map = 1455, x = 0.272, y = 0.083, where = "Bink", npcId = 5144, fac = "A" },
                    { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497, fac = "A" },
                    { map = 1411, x = 0.427, y = 0.096, where = "Deino", npcId = 5885, fac = "H" },
                    { map = 1454, x = 0.384, y = 0.861, where = "Deino", npcId = 5885, fac = "H" },
                },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                note = "Speak with Tabetha.",
            },
            {
                id = 1949, name = "Hidden Secrets", level = 30, questLevel = 38,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1441, x = 0.783, y = 0.757, where = "Magus Tirth", npcId = 6548 },
                note = "Speak with Magus Tirth in the Shimmering Flats.",
            },
            {
                id = 1950, name = "Get the Scoop", level = 30,
                starts = { map = 1441, x = 0.783, y = 0.757, where = "Magus Tirth", npcId = 6548 },
                ends = { map = 1441, x = 0.783, y = 0.757, where = "Magus Tirth", npcId = 6548 },
                note = "Find the phrase to Tirth's strongbox, then return to Tirth.",
            },
            {
                id = 1951, name = "Rituals of Power", level = 30, questLevel = 40,
                starts = { map = 1441, x = 0.783, y = 0.757, where = "Magus Tirth", npcId = 6548 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                note = "Bring the book Rituals of Power to Tabetha in Dustwallow Marsh.",
            },
            {
                id = 1952, name = "Mage's Wand", level = 30, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                note = "Speak with Tabetha after her ritual.",
            },
        },
    },
    {
        name = "Celestial Power", class = "MAGE",
        quests = {
            {
                id = 1953, name = "Return to the Marsh", level = 35, questLevel = 40,
                starts = {
                    { map = 1412, x = 0.350, y = 0.197, where = "Ursyn Ghull", npcId = 3048, fac = "H" },
                    { map = 1443, x = 0.886, y = 0.467, where = "Ursyn Ghull", npcId = 3048, fac = "H" },
                    { map = 1456, x = 0.257, y = 0.142, where = "Ursyn Ghull", npcId = 3048, fac = "H" },
                    { map = 1420, x = 0.659, y = 0.672, where = "Anastasia Hartwell", npcId = 4568, fac = "H" },
                    { map = 1458, x = 0.851, y = 0.100, where = "Anastasia Hartwell", npcId = 4568, fac = "H" },
                    { map = 1455, x = 0.272, y = 0.083, where = "Bink", npcId = 5144, fac = "A" },
                    { map = 1453, x = 0.386, y = 0.793, where = "Jennea Cannon", npcId = 5497, fac = "A" },
                    { map = 1411, x = 0.427, y = 0.096, where = "Deino", npcId = 5885, fac = "H" },
                    { map = 1454, x = 0.384, y = 0.861, where = "Deino", npcId = 5885, fac = "H" },
                },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                note = "Speak with Tabetha.",
            },
            {
                id = 1954, name = "The Infernal Orb", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                note = "Bring an Infernal Orb to Tabetha in Dustwallow Marsh.",
            },
            {
                id = 1955, name = "The Exorcism", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                objectives = {
                    { kind = "kill", where = "Demon of the Orb", detail = "Kill the Demon of the Orb, then speak with Tabetha." },
                },
            },
            {
                id = 1956, name = "Power in Uldaman", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                note = "Retrieve an Obsidian Power Source and bring it to Tabetha in Dustwallow Marsh.",
            },
            {
                id = 1957, name = "Mana Surges", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                objectives = {
                    { kind = "kill", where = "Mana Surge", detail = "Kill 12 Mana Surges in the allowed time limit." },
                },
            },
            {
                id = 1958, name = "Celestial Power", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
            },
        },
    },
    {
        name = "Destroy Morphaz", class = "MAGE",
        quests = {
            {
                id = 8250, name = "Magecraft", level = 50, questLevel = 52,
                starts = {
                    { map = 1453, x = 0.382, y = 0.819, where = "Maginor Dumas", npcId = 331, fac = "A" },
                    { map = 1412, x = 0.344, y = 0.198, where = "Archmage Shymm", npcId = 3047, fac = "H" },
                    { map = 1443, x = 0.880, y = 0.468, where = "Archmage Shymm", npcId = 3047, fac = "H" },
                    { map = 1456, x = 0.228, y = 0.145, where = "Archmage Shymm", npcId = 3047, fac = "H" },
                    { map = 1420, x = 0.659, y = 0.679, where = "Pierce Shackleton", npcId = 4567, fac = "H" },
                    { map = 1458, x = 0.854, y = 0.135, where = "Pierce Shackleton", npcId = 4567, fac = "H" },
                    { map = 1411, x = 0.429, y = 0.097, where = "Uthel'nay", npcId = 7311, fac = "H" },
                    { map = 1454, x = 0.392, y = 0.863, where = "Uthel'nay", npcId = 7311, fac = "H" },
                    { map = 1455, x = 0.272, y = 0.086, where = "Dink", npcId = 7312, fac = "A" },
                },
                ends = { map = 1447, x = 0.281, y = 0.501, where = "Sanath Lim-yo", npcId = 8395 },
                note = "Seek out Sanath Lim-yo and gain passage to see Archmage Xylem.",
            },
            {
                id = 8251, name = "Magic Dust", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                note = "Bring 10 Glittering Dust to Archmage Xylem.",
            },
            {
                id = 8252, name = "The Siren's Coral", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                note = "Collect 6 Enchanted Coral and return them to Archmage Xylem.",
            },
            {
                id = 8253, name = "Destroy Morphaz", level = 50, questLevel = 52,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                note = "Retrieve the Arcane Shard from Morphaz and return to Archmage Xylem.",
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 8907, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8915-178", name = "An Earnest Proposition", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 8915, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8953-77", name = "Anthion's Parting Words", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 8953, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9018-178", name = "Anthion's Parting Words", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 9018, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Just Compensation", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 8932, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Magister's Belt and a set of Magister's Gloves to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 8939, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Magister's Belt and a set of Magister's Gloves to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Paragons of Power: The Illusionist's Wraps", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8060, name = "Paragons of Power: The Illusionist's Wraps", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "MAGE", faction = "Alliance",
        quests = {
            {
                id = 9001, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Magister's Crown and Magister's Robes.",
            },
        },
    },
    {
        id = "class-9014-178", name = "Saving the Best for Last", class = "MAGE", faction = "Horde",
        quests = {
            {
                id = 9014, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Magister's Crown and Magister's Robes.",
            },
        },
    },
    {
        name = "The Jewel of Kajaro", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8101, name = "The Pebble of Kajaro", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8102, name = "The Pebble of Kajaro", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8103, name = "The Pebble of Kajaro", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8104, name = "The Jewel of Kajaro", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Atiesh, Greatstaff of the Guardian", class = "MAGE",
        quests = {
            {
                id = 9270, name = "Atiesh, Greatstaff of the Guardian", level = 60,
                starts = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                ends = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                objectives = {
                    { kind = "kill", where = "Atiesh", detail = "Kill Atiesh" },
                },
            },
        },
    },
    {
        name = "Band of Vaulted Secrets", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8699, name = "Band of Vaulted Secrets", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Blade of Vaulted Secrets", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8707, name = "Blade of Vaulted Secrets", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Drape of Vaulted Secrets", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8691, name = "Drape of Vaulted Secrets", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Fragmented Magic", class = "MAGE",
        quests = {
            {
                id = 9362, name = "Warlord Krellian", level = 60,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
            },
            {
                id = 9364, name = "Fragmented Magic", level = 60,
                starts = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                ends = { map = 1447, x = 0.292, y = 0.402, where = "Archmage Xylem", npcId = 8379 },
                objectives = {
                    { kind = "kill", where = "Polymorph Clone", detail = "Kill Polymorph Clone" },
                },
            },
        },
    },
    {
        name = "Frostfire Belt", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9101, name = "Frostfire Belt", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Bindings", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9102, name = "Frostfire Bindings", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Circlet", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9097, name = "Frostfire Circlet", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Gloves", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9100, name = "Frostfire Gloves", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Leggings", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9096, name = "Frostfire Leggings", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Robe", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9095, name = "Frostfire Robe", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Sandals", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9099, name = "Frostfire Sandals", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Frostfire Shoulderpads", class = "MAGE", folder = "Tier 0.5",
        quests = {
            {
                id = 9098, name = "Frostfire Shoulderpads", level = 60,
                starts = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
                ends = { map = 1423, x = 0.815, y = 0.583, where = "Archmage Angela Dosantos", npcId = 16116 },
            },
        },
    },
    {
        name = "Paragons of Power: The Illusionist's Mantle", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8068, name = "Paragons of Power: The Illusionist's Mantle", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Paragons of Power: The Illusionist's Robes", class = "MAGE", folder = "Tier 1.5",
        quests = {
            {
                id = 8069, name = "Paragons of Power: The Illusionist's Robes", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        id = "class-1599-77", name = "Beginnings", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 1599, name = "Beginnings", level = 1, questLevel = 4,
                starts = { map = 1426, x = 0.286, y = 0.661, where = "Alamar Grimm", npcId = 460 },
                ends = { map = 1426, x = 0.286, y = 0.661, where = "Alamar Grimm", npcId = 460 },
                note = "Bring 3 Feather Charms to Alamar Grimm in Anvilmar.",
            },
        },
    },
    {
        name = "Piercing the Veil", class = "WARLOCK", faction = "Horde", races = { "Orc", "Scourge" },
        quests = {
            {
                id = 1470, name = "Piercing the Veil", level = 1, questLevel = 3,
                starts = { map = 1420, x = 0.310, y = 0.664, where = "Venya Marthand", npcId = 5667 },
                ends = { map = 1420, x = 0.310, y = 0.664, where = "Venya Marthand", npcId = 5667 },
                note = "Bring Venya Marthand 3 Rattlecage Skulls.",
            },
        },
    },
    {
        name = "Tainted Letter", class = "WARLOCK", faction = "Alliance", races = { "Human" },
        quests = {
            {
                id = 3105, name = "Tainted Letter", level = 1,
                starts = { map = 1429, x = 0.489, y = 0.416, where = "Marshal McBride", npcId = 197 },
                ends = { map = 1429, x = 0.499, y = 0.426, where = "Drusilla La Salle", npcId = 459 },
                note = "Read the Tainted Letter and speak to Drusilla La Salle next to Northshire Abbey.",
            },
        },
    },
    {
        name = "Tainted Memorandum", class = "WARLOCK", faction = "Alliance", races = { "Gnome" },
        quests = {
            {
                id = 3115, name = "Tainted Memorandum", level = 1,
                starts = { map = 1426, x = 0.299, y = 0.712, where = "Sten Stoutarm", npcId = 658 },
                ends = { map = 1426, x = 0.286, y = 0.661, where = "Alamar Grimm", npcId = 460 },
            },
        },
    },
    {
        name = "Tainted Parchment", class = "WARLOCK", faction = "Horde", races = { "Orc" },
        quests = {
            {
                id = 3090, name = "Tainted Parchment", level = 1,
                starts = { map = 1411, x = 0.421, y = 0.683, where = "Gornek", npcId = 3143 },
                ends = { map = 1411, x = 0.407, y = 0.685, where = "Nartok", npcId = 3156 },
                note = "Read the Tainted Parchment and speak to Nartok inside the Den in the Valley of Trials.",
            },
        },
    },
    {
        name = "Tainted Scroll", class = "WARLOCK", faction = "Horde", races = { "Scourge" },
        quests = {
            {
                id = 3099, name = "Tainted Scroll", level = 1,
                starts = { map = 1420, x = 0.308, y = 0.662, where = "Shadow Priest Sarvis", npcId = 1569 },
                ends = { map = 1420, x = 0.309, y = 0.663, where = "Maximillion", npcId = 2126 },
                note = "Read the Tainted Scroll and speak to Maximillion in Deathknell.",
            },
        },
    },
    {
        id = "class-1598-77", name = "The Stolen Tome", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 1598, name = "The Stolen Tome", level = 1, questLevel = 4,
                starts = { map = 1429, x = 0.499, y = 0.426, where = "Drusilla La Salle", npcId = 459 },
                ends = { map = 1429, x = 0.499, y = 0.426, where = "Drusilla La Salle", npcId = 459 },
                note = "Retrieve the Powers of the Void for Drusilla La Salle.",
            },
        },
    },
    {
        name = "Vile Familiars", class = "WARLOCK", faction = "Horde", races = { "Orc", "Scourge" },
        quests = {
            {
                id = 1485, name = "Vile Familiars", level = 1, questLevel = 4,
                starts = { map = 1411, x = 0.426, y = 0.690, where = "Ruzan", npcId = 5765 },
                ends = { map = 1411, x = 0.426, y = 0.690, where = "Ruzan", npcId = 5765 },
                note = "Bring 6 Vile Familiar Heads to Ruzan.",
            },
            {
                id = 1499, name = "Vile Familiars", level = 1, questLevel = 4,
                starts = { map = 1411, x = 0.426, y = 0.690, where = "Ruzan", npcId = 5765 },
                ends = { map = 1411, x = 0.428, y = 0.691, where = "Zureetha Fargaze", npcId = 3145 },
                note = "Speak with Zureetha Fargaze.",
            },
        },
    },
    {
        name = "Gan'rul's Summons", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 1506, name = "Gan'rul's Summons", level = 10,
                starts = { map = 1411, x = 0.544, y = 0.413, where = "Ophek", npcId = 3294 },
                ends = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                note = "Speak with Gan'rul Bloodeye in Orgrimmar.",
            },
        },
    },
    {
        name = "Halgar's Summons", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 1478, name = "Halgar's Summons", level = 10,
                starts = { map = 1420, x = 0.616, y = 0.527, where = "Ageron Kargal", npcId = 5724 },
                ends = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                note = "Speak with Carendin Halgar in the Undercity.",
            },
        },
    },
    {
        name = "The Binding", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 1473, name = "Creature of the Void", level = 10,
                starts = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                ends = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                note = "Recover Egalin's Grimoire and bring it to Carendin Halgar in the Temple of the Damned.",
            },
            {
                id = 1471, name = "The Binding", level = 10,
                starts = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                ends = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                item = { id = 6284, name = "Runes of Summoning" },
                objectives = {
                    { kind = "kill", map = 1458, x = 0.866, y = 0.271, where = "Summoned Voidwalker", npcId = 5676, detail = "Kill Summoned Voidwalker" },
                },
            },
        },
    },
    {
        name = "The Binding", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 1501, name = "Creature of the Void", level = 10, questLevel = 11,
                starts = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                ends = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                note = "Retrieve the Tablet of Verga for Gan'rul Bloodeye in Orgrimmar.",
            },
            {
                id = 1504, name = "The Binding", level = 10, questLevel = 11,
                starts = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                ends = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                item = { id = 7464, name = "Glyphs of Summoning" },
                objectives = {
                    { kind = "kill", map = 1454, x = 0.494, y = 0.500, where = "Summoned Voidwalker", npcId = 5676, detail = "Kill Summoned Voidwalker" },
                },
            },
        },
    },
    {
        name = "The Binding", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 1685, ids = { 1685, 1715 }, name = "Gakin's Summons", level = 10,
                starts = {
                    { map = 1455, x = 0.476, y = 0.093, where = "Lago Blackwrench", npcId = 6120 },
                    { map = 1429, x = 0.445, y = 0.663, where = "Remen Marcot", npcId = 6121 },
                },
                ends = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                note = "Report to Gakin the Darkbinder in the Mage Quarter of Stormwind.",
            },
            {
                id = 1688, name = "Surena Caledon", level = 10,
                starts = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                ends = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                note = "Retrieve Surena's Choker for Gakin the Darkbinder in Stormwind.",
            },
            {
                id = 1689, name = "The Binding", level = 10,
                starts = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                ends = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                item = { id = 6928, name = "Bloodstone Choker" },
                objectives = {
                    { kind = "kill", map = 1453, x = 0.391, y = 0.844, where = "Summoned Voidwalker", npcId = 5676, detail = "Kill Summoned Voidwalker" },
                },
            },
        },
    },
    {
        name = "The Binding", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 1472, name = "Devourer of Souls", level = 20,
                starts = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                ends = {
                    { map = 1420, x = 0.658, y = 0.682, where = "Godrick Farsan", npcId = 5693 },
                    { map = 1458, x = 0.848, y = 0.148, where = "Godrick Farsan", npcId = 5693 },
                },
                note = "Speak with Godrick Farsan in the Temple of the Damned.",
            },
            {
                id = 1476, name = "Hearts of the Pure", level = 20,
                starts = {
                    { map = 1420, x = 0.658, y = 0.682, where = "Godrick Farsan", npcId = 5693 },
                    { map = 1458, x = 0.848, y = 0.148, where = "Godrick Farsan", npcId = 5693 },
                },
                ends = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
            },
            {
                id = 1474, name = "The Binding", level = 20,
                starts = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                ends = { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                item = { id = 6286, name = "Pure Hearts" },
                objectives = {
                    { kind = "kill", map = 1458, x = 0.866, y = 0.271, where = "Summoned Succubus", npcId = 5677, detail = "Kill Summoned Succubus" },
                },
            },
        },
    },
    {
        name = "The Binding", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 1507, name = "Devourer of Souls", level = 20,
                starts = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                ends = { map = 1454, x = 0.471, y = 0.464, where = "Cazul", npcId = 5909 },
                note = "Speak with Cazul in the Cleft of Shadow.",
            },
            {
                id = 1508, name = "Blind Cazul", level = 20,
                starts = { map = 1454, x = 0.471, y = 0.464, where = "Cazul", npcId = 5909 },
                ends = { map = 1454, x = 0.370, y = 0.594, where = "Zankaja", npcId = 5910 },
                note = "Speak with Zankaja in Orgrimmar.",
            },
            {
                id = 1509, name = "News of Dogran", level = 20,
                starts = { map = 1454, x = 0.370, y = 0.594, where = "Zankaja", npcId = 5910 },
                ends = { map = 1413, x = 0.519, y = 0.303, where = "Gazrog", npcId = 3464 },
                note = "Speak with Gazrog at the Crossroads.",
            },
            {
                id = 1510, name = "News of Dogran", level = 20,
                starts = { map = 1413, x = 0.519, y = 0.303, where = "Gazrog", npcId = 3464 },
                ends = { map = 1442, x = 0.732, y = 0.951, where = "Ken'zigla", npcId = 4197 },
                note = "Speak with Ken'zigla at the Malaka'jin.",
            },
            {
                id = 1511, name = "Ken'zigla's Draught", level = 20,
                starts = { map = 1442, x = 0.732, y = 0.951, where = "Ken'zigla", npcId = 4197 },
                ends = { map = 1413, x = 0.446, y = 0.593, where = "Grunt Logmar", npcId = 5911 },
                note = "Bring Ken'zigla's Draught to Grunt Logmar at Camp Taurajo.",
            },
            {
                id = 1515, name = "Dogran's Captivity", level = 20,
                starts = { map = 1413, x = 0.446, y = 0.593, where = "Grunt Logmar", npcId = 5911 },
                ends = { map = 1413, x = 0.433, y = 0.479, where = "Grunt Dogran", npcId = 5908 },
                note = "Bring Ken'zigla's Draught to Dogran in the Barrens.",
            },
            {
                id = 1512, name = "Love's Gift", level = 20,
                starts = { map = 1413, x = 0.433, y = 0.479, where = "Grunt Dogran", npcId = 5908 },
                ends = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                note = "Bring the Dirt-caked Pendant to Gan'rul Bloodeye in Orgrimmar.",
            },
            {
                id = 1513, name = "The Binding", level = 20,
                starts = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                ends = { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                item = { id = 6626, name = "Dogran's Pendant" },
                objectives = {
                    { kind = "kill", map = 1454, x = 0.494, y = 0.500, where = "Summoned Succubus", npcId = 5677, detail = "Kill Summoned Succubus" },
                },
            },
        },
    },
    {
        name = "The Binding", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 1717, name = "Gakin's Summons", level = 20,
                starts = { map = 1455, x = 0.476, y = 0.093, where = "Lago Blackwrench", npcId = 6120 },
                ends = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                note = "Report to Gakin the Darkbinder in the Mage Quarter of Stormwind.",
            },
            {
                id = 1716, name = "Devourer of Souls", level = 20,
                starts = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                ends = { map = 1413, x = 0.493, y = 0.571, where = "Takar the Seer", npcId = 6244 },
                note = "Speak with Takar the Seer in the Barrens.",
            },
            {
                id = 1738, name = "Heartswood", level = 20,
                starts = { map = 1413, x = 0.493, y = 0.571, where = "Takar the Seer", npcId = 6244 },
                ends = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
            },
            {
                id = 1739, name = "The Binding", level = 20,
                starts = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                ends = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                item = { id = 6913, name = "Heartswood Core" },
                objectives = {
                    { kind = "kill", map = 1453, x = 0.391, y = 0.844, where = "Summoned Succubus", npcId = 5677, detail = "Kill Summoned Succubus" },
                },
            },
        },
    },
    {
        name = "The Orb of Soran'ruk", class = "WARLOCK",
        quests = {
            {
                id = 1740, name = "The Orb of Soran'ruk", level = 20, questLevel = 25,
                starts = { map = 1413, x = 0.493, y = 0.572, where = "Doan Karhan", npcId = 6247 },
                ends = { map = 1413, x = 0.493, y = 0.572, where = "Doan Karhan", npcId = 6247 },
            },
        },
    },
    {
        name = "You Have Served Us Well", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 397, name = "You Have Served Us Well", level = 25, questLevel = 30,
                starts = { map = 1453, x = 0.264, y = 0.786, where = "Zardeth of the Black Claw", npcId = 1435 },
                ends = { map = 1453, x = 0.265, y = 0.787, where = "Zggi", npcId = 1733 },
                note = "Speak with Zggi, the servant of Zardeth the Blackclaw, to claim your reward.",
            },
        },
    },
    {
        id = "class-1795-178", name = "The Binding", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 2996, ids = { 2996, 3001 }, name = "Seeking Strahad", level = 30,
                starts = {
                    { map = 1458, x = 0.851, y = 0.260, where = "Carendin Halgar", npcId = 5675 },
                    { map = 1454, x = 0.482, y = 0.453, where = "Gan'rul Bloodeye", npcId = 5875 },
                },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                note = "Speak to Strahad Farsan in Ratchet.",
            },
            {
                id = 1801, name = "Tome of the Cabal", level = 30,
                starts = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                ends = { map = 1458, x = 0.759, y = 0.379, where = "Jorah Annison", npcId = 6293 },
                note = "Speak with Jorah Annison in the Undercity.",
            },
            {
                id = 1803, name = "Tome of the Cabal", level = 30,
                starts = { map = 1458, x = 0.759, y = 0.379, where = "Jorah Annison", npcId = 6293 },
                ends = { map = 1458, x = 0.759, y = 0.379, where = "Jorah Annison", npcId = 6293 },
                note = "Retrieve the Moldy Tome and Tattered Manuscript for Jorah Annison in the Undercity.",
            },
            {
                id = 1805, name = "Tome of the Cabal", level = 30,
                starts = { map = 1458, x = 0.759, y = 0.379, where = "Jorah Annison", npcId = 6293 },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                note = "Bring the Reconstructed Tome and 3 Rods of Channeling to Strahad Farsan in Ratchet.",
            },
            {
                id = 1795, name = "The Binding", level = 30,
                starts = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                item = { id = 6999, name = "Tome of the Cabal" },
                objectives = {
                    { kind = "kill", map = 1413, x = 0.626, y = 0.353, where = "Summoned Felhunter", npcId = 6268, detail = "Kill Summoned Felhunter" },
                },
            },
        },
    },
    {
        id = "class-1795-77", name = "The Binding", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 1798, name = "Seeking Strahad", level = 30,
                starts = { map = 1453, x = 0.392, y = 0.852, where = "Gakin the Darkbinder", npcId = 6122 },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                note = "Speak with Strahad Farsan in the Barrens.",
            },
            {
                id = 1758, name = "Tome of the Cabal", level = 30,
                starts = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                ends = { map = 1455, x = 0.742, y = 0.094, where = "Krom Stoutarm", npcId = 6294 },
                note = "Speak with Krom Stoutarm in Ironforge.",
            },
            {
                id = 1802, name = "Tome of the Cabal", level = 30,
                starts = { map = 1455, x = 0.742, y = 0.094, where = "Krom Stoutarm", npcId = 6294 },
                ends = { map = 1455, x = 0.742, y = 0.094, where = "Krom Stoutarm", npcId = 6294 },
                note = "Retrieve the Moldy Tome and Tattered Manuscript for Krom Stoutarm in Ironforge.",
            },
            {
                id = 1804, name = "Tome of the Cabal", level = 30,
                starts = { map = 1455, x = 0.742, y = 0.094, where = "Krom Stoutarm", npcId = 6294 },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                note = "Bring the Reconstructed Tome and 3 Rods of Channeling to Strahad Farsan in Ratchet.",
            },
            {
                id = 1795, name = "The Binding", level = 30,
                starts = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251, fac = false },
                item = { id = 6999, name = "Tome of the Cabal" },
                objectives = {
                    { kind = "kill", map = 1413, x = 0.626, y = 0.353, where = "Summoned Felhunter", npcId = 6268, detail = "Kill Summoned Felhunter" },
                },
            },
        },
    },
    {
        name = "Fine Gold Thread", class = "WARLOCK",
        quests = {
            {
                id = 4736, ids = { 4736, 4737, 4738, 4739 }, name = "In Search of Menara Voidrender", level = 31,
                starts = {
                    { map = 1453, x = 0.253, y = 0.782, where = "Demisette Cloyce", npcId = 461, fac = "A" },
                    { map = 1454, x = 0.485, y = 0.454, where = "Zevrost", npcId = 3326, fac = "H" },
                    { map = 1420, x = 0.661, y = 0.684, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1458, x = 0.862, y = 0.159, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1455, x = 0.503, y = 0.057, where = "Briarthorn", npcId = 5172, fac = "A" },
                },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Speak to Menara Voidrender in the Barrens.",
            },
            {
                id = 1796, name = "Components for the Enchanted Gold Bloodrobe", level = 31,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Bring Robes of the Arcana to Menara Voidrender in the Barrens.",
            },
            {
                id = 4781, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 34,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1434, x = 0.287, y = 0.769, where = "Xizk Goodstitch", npcId = 2670 },
                note = "Bring a Gold Bar to Xizk Goodstitch in Stranglethorn Vale.",
            },
            {
                id = 4782, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 34,
                starts = { map = 1434, x = 0.287, y = 0.769, where = "Xizk Goodstitch", npcId = 2670 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Return to Menara Voidrender in the Barrens.",
            },
            {
                id = 4783, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 37,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
            },
            {
                id = 4784, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 37,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
            },
            {
                id = 4785, name = "Fine Gold Thread", level = 31, questLevel = 37,
                starts = { map = 1434, x = 0.287, y = 0.769, where = "Xizk Goodstitch", npcId = 2670 },
                ends = { map = 1434, x = 0.287, y = 0.769, where = "Xizk Goodstitch", npcId = 2670 },
            },
        },
    },
    {
        name = "The Completed Robe", class = "WARLOCK",
        quests = {
            {
                id = 4736, ids = { 4736, 4737, 4738, 4739 }, name = "In Search of Menara Voidrender", level = 31,
                starts = {
                    { map = 1453, x = 0.253, y = 0.782, where = "Demisette Cloyce", npcId = 461, fac = "A" },
                    { map = 1454, x = 0.485, y = 0.454, where = "Zevrost", npcId = 3326, fac = "H" },
                    { map = 1420, x = 0.661, y = 0.684, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1458, x = 0.862, y = 0.159, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1455, x = 0.503, y = 0.057, where = "Briarthorn", npcId = 5172, fac = "A" },
                },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Speak to Menara Voidrender in the Barrens.",
            },
            {
                id = 1796, name = "Components for the Enchanted Gold Bloodrobe", level = 31,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Bring Robes of the Arcana to Menara Voidrender in the Barrens.",
            },
            {
                id = 4781, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 34,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1434, x = 0.287, y = 0.769, where = "Xizk Goodstitch", npcId = 2670 },
                note = "Bring a Gold Bar to Xizk Goodstitch in Stranglethorn Vale.",
            },
            {
                id = 4782, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 34,
                starts = { map = 1434, x = 0.287, y = 0.769, where = "Xizk Goodstitch", npcId = 2670 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Return to Menara Voidrender in the Barrens.",
            },
            {
                id = 4783, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 37,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
            },
            {
                id = 4784, name = "Components for the Enchanted Gold Bloodrobe", level = 31, questLevel = 37,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
            },
            {
                id = 4786, name = "The Completed Robe", level = 31, questLevel = 38,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Wait for Menara Voidrender to complete your robe and then speak to her again.",
            },
        },
    },
    {
        name = "Returning the Cleansed Orb", class = "WARLOCK",
        quests = {
            {
                id = 4965, ids = { 4965, 4967, 4968, 4969 }, name = "Knowledge of the Orb of Orahil", level = 35,
                starts = {
                    { map = 1453, x = 0.253, y = 0.782, where = "Demisette Cloyce", npcId = 461, fac = "A" },
                    { map = 1454, x = 0.485, y = 0.454, where = "Zevrost", npcId = 3326, fac = "H" },
                    { map = 1420, x = 0.661, y = 0.684, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1458, x = 0.862, y = 0.159, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1455, x = 0.503, y = 0.057, where = "Briarthorn", npcId = 5172, fac = "A" },
                },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Speak to Menara Voidrender in the Barrens.",
            },
            {
                id = 1799, name = "Fragments of the Orb of Orahil", level = 35, questLevel = 40,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
            },
            {
                id = 4961, name = "Cleansing of the Orb of Orahil", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                objectives = {
                    { kind = "kill", where = "Demon of the Orb", detail = "Kill the Demon of the Orb, then speak with Tabetha." },
                },
            },
            {
                id = 4976, name = "Returning the Cleansed Orb", level = 35, questLevel = 40,
                starts = { map = 1445, x = 0.461, y = 0.571, where = "Tabetha", npcId = 6546 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Return the Cleansed Infernal Orb to Menara Voidrender in the Barrens.",
            },
        },
    },
    {
        name = "The Completed Orb of Dar'Orahil", class = "WARLOCK",
        quests = {
            {
                id = 4962, name = "Shard of a Felhound", level = 35, questLevel = 40,
                starts = { map = 1413, x = 0.626, y = 0.353, where = "Acolyte Wytula", npcId = 6254 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
            },
            {
                id = 4964, name = "The Completed Orb of Dar'Orahil", level = 35, questLevel = 40,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Wait for Menara Voidrender to complete the Orb of Dar'Orahil and then speak to her again.",
            },
        },
    },
    {
        name = "The Completed Orb of Noh'Orahil", class = "WARLOCK",
        quests = {
            {
                id = 4963, name = "Shard of an Infernal", level = 35, questLevel = 40,
                starts = { map = 1413, x = 0.626, y = 0.352, where = "Acolyte Magaz", npcId = 6252 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
            },
            {
                id = 4975, name = "The Completed Orb of Noh'Orahil", level = 35, questLevel = 40,
                starts = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                ends = { map = 1413, x = 0.625, y = 0.354, where = "Menara Voidrender", npcId = 6266 },
                note = "Wait for Menara Voidrender to complete the Orb of Noh'Orahil and then speak to her again.",
            },
        },
    },
    {
        name = "Summon Felsteed", class = "WARLOCK",
        quests = {
            {
                id = 3631, ids = { 3631, 4487, 4488, 4489 }, name = "Summon Felsteed", level = 40,
                starts = {
                    { map = 1453, x = 0.253, y = 0.782, where = "Demisette Cloyce", npcId = 461, fac = "A" },
                    { map = 1454, x = 0.485, y = 0.454, where = "Zevrost", npcId = 3326, fac = "H" },
                    { map = 1420, x = 0.661, y = 0.684, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1458, x = 0.862, y = 0.159, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1455, x = 0.503, y = 0.057, where = "Briarthorn", npcId = 5172, fac = "A" },
                },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251 },
                note = "Speak to Strahad Farsan in the Barrens.",
            },
            {
                id = 4490, name = "Summon Felsteed", level = 40,
                starts = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251 },
                ends = { map = 1413, x = 0.626, y = 0.355, where = "Strahad Farsan", npcId = 6251 },
                note = "Speak to Strahad Farsan in Ratchet to learn the ability to summon a Felsteed.",
            },
        },
    },
    {
        name = "Kroshius' Infernal Core", class = "WARLOCK",
        quests = {
            {
                id = 7601, name = "What Niby Commands", level = 50,
                starts = { map = 1448, x = 0.414, y = 0.449, where = "Niby the Almighty", npcId = 14469 },
                ends = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                note = "Speak with Impsy in Felwood.",
            },
            {
                id = 7602, name = "Flawless Fel Essence", level = 50, questLevel = 55,
                starts = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                ends = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
            },
            {
                id = 7603, name = "Kroshius' Infernal Core", level = 50, questLevel = 55,
                starts = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                ends = { map = 1448, x = 0.414, y = 0.449, where = "Niby the Almighty", npcId = 14469 },
            },
        },
    },
    {
        name = "Trolls of a Feather", class = "WARLOCK",
        quests = {
            {
                id = 8419, ids = { 8419, 8420 }, name = "An Imp's Request", level = 50, questLevel = 52,
                starts = {
                    { map = 1453, x = 0.253, y = 0.782, where = "Demisette Cloyce", npcId = 461, fac = "A" },
                    { map = 1454, x = 0.485, y = 0.454, where = "Zevrost", npcId = 3326, fac = "H" },
                    { map = 1458, x = 0.862, y = 0.159, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1420, x = 0.661, y = 0.684, where = "Kaal Soulreaper", npcId = 4563, fac = "H" },
                    { map = 1455, x = 0.503, y = 0.057, where = "Briarthorn", npcId = 5172, fac = "A" },
                    { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                },
                ends = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                note = "Bring a piece of felcloth to Impsy in Felwood.",
            },
            {
                id = 8421, name = "The Wrong Stuff", level = 50, questLevel = 52,
                starts = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                ends = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                note = "Bring 10 Rotting Wood and 4 Bloodvenom Essence to Impsy in Felwood.",
            },
            {
                id = 8422, name = "Trolls of a Feather", level = 50, questLevel = 52,
                starts = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                ends = { map = 1448, x = 0.414, y = 0.450, where = "Impsy", npcId = 14470 },
                note = "Bring a total of 6 Voodoo Feathers from the trolls in sunken temple.",
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 8911, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8919-178", name = "An Earnest Proposition", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 8919, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8958-77", name = "Anthion's Parting Words", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 8958, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9021-178", name = "Anthion's Parting Words", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 9021, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Just Compensation", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 8936, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Dreadmist Belt and a set of Dreadmist Wraps to Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 8943, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Dreadmist Belt and a set of Dreadmist Wraps to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Kezan's Unstoppable Taint", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8106, name = "Kezan's Taint", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8107, name = "Kezan's Taint", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8108, name = "Kezan's Taint", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
            {
                id = 8109, name = "Kezan's Unstoppable Taint", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Paragons of Power: The Demoniac's Wraps", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8059, name = "Paragons of Power: The Demoniac's Wraps", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        id = "class-9005-77", name = "Saving the Best for Last", class = "WARLOCK", faction = "Alliance",
        quests = {
            {
                id = 9005, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Dreadmist Mask and Dreadmist Robe.",
            },
        },
    },
    {
        name = "Saving the Best for Last", class = "WARLOCK", faction = "Horde",
        quests = {
            {
                id = 9012, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Dreadmist Mask and Dreadmist Robe.",
            },
        },
    },
    {
        name = "Atiesh, Greatstaff of the Guardian", class = "WARLOCK",
        quests = {
            {
                id = 9271, name = "Atiesh, Greatstaff of the Guardian", level = 60,
                starts = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                ends = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                objectives = {
                    { kind = "kill", where = "Atiesh", detail = "Kill Atiesh" },
                },
            },
        },
    },
    {
        name = "Dreadsteed of Xoroth", class = "WARLOCK",
        quests = {
            {
                id = 7562, name = "Mor'zul Bloodbringer", level = 60, questLevel = 58,
                starts = {
                    { map = 1453, x = 0.257, y = 0.776, where = "Spackle Thornberry", npcId = 5520, fac = "A" },
                    { map = 1420, x = 0.660, y = 0.685, where = "Martha Strain", npcId = 5753, fac = "H" },
                    { map = 1458, x = 0.857, y = 0.161, where = "Martha Strain", npcId = 5753, fac = "H" },
                    { map = 1454, x = 0.475, y = 0.467, where = "Kurgul", npcId = 5815, fac = "H" },
                    { map = 1455, x = 0.527, y = 0.061, where = "Jubahl Corpseseeker", npcId = 6382, fac = "A" },
                },
                ends = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                note = "Speak with Mor'zul Bloodbringer in the Burning Steppes.",
            },
            {
                id = 7563, name = "Rage of Blood", level = 60, questLevel = 58,
                starts = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                ends = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                note = "Bring 30 bottles of Raging Beast's Blood to Mor'zul Bloodbringer in the Burning Steppes.",
            },
            {
                id = 7564, name = "Wildeyes", level = 60, questLevel = 58,
                starts = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                note = "Bring the Case of Blood to Gorzeeki Wildeyes in the Burning Steppes.",
            },
            {
                id = 7623, name = "Lord Banehollow", level = 60, questLevel = 58,
                starts = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                ends = {
                    { map = 1439, x = 0.514, y = 0.665, where = "Lord Banehollow", npcId = 9516 },
                    { map = 1448, x = 0.359, y = 0.444, where = "Lord Banehollow", npcId = 9516 },
                },
            },
            {
                id = 7624, name = "Ulathek the Traitor", level = 60, questLevel = 58,
                starts = {
                    { map = 1439, x = 0.514, y = 0.665, where = "Lord Banehollow", npcId = 9516 },
                    { map = 1448, x = 0.359, y = 0.444, where = "Lord Banehollow", npcId = 9516 },
                },
                ends = {
                    { map = 1439, x = 0.514, y = 0.665, where = "Lord Banehollow", npcId = 9516 },
                    { map = 1448, x = 0.359, y = 0.444, where = "Lord Banehollow", npcId = 9516 },
                },
                note = "Confront Ulathek, then bring The Traitor's Heart to Lord Banehollow in Jaedenar.",
            },
            {
                id = 7625, name = "Xorothian Stardust", level = 60,
                starts = {
                    { map = 1439, x = 0.514, y = 0.665, where = "Lord Banehollow", npcId = 9516 },
                    { map = 1448, x = 0.359, y = 0.444, where = "Lord Banehollow", npcId = 9516 },
                },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
            },
            {
                id = 7626, name = "Bell of Dethmoora", level = 60,
                starts = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                note = "Bring 10 Elixirs of Shadow Power to Gorzeeki Wildeyes in the Burning Steppes.",
            },
            {
                id = 7627, name = "Wheel of the Black March", level = 60,
                starts = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                note = "Bring 6 Large Brilliant Shards and 25 Dark Iron Ore to Gorzeeki Wildeyes in the Burning Steppes.",
            },
            {
                id = 7628, name = "Doomsday Candle", level = 60,
                starts = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                note = "Bring 35 Black Dragonscales to Gorzeeki Wildeyes in the Burning Steppes.",
            },
            {
                id = 7630, name = "Arcanite", level = 60,
                starts = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                note = "Bring 3 Arcanite Bars to Gorzeeki Wildeyes in the Burning Steppes.",
            },
            {
                id = 7629, name = "Imp Delivery", level = 60,
                starts = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                ends = { map = 1428, x = 0.124, y = 0.316, where = "Gorzeeki Wildeyes", npcId = 14437 },
                objectives = {
                    { kind = "kill", where = "J'eevee", detail = "Kill J'eevee" },
                },
            },
            {
                id = 7631, name = "Dreadsteed of Xoroth", level = 60,
                starts = { map = 1428, x = 0.127, y = 0.316, where = "Mor'zul Bloodbringer", npcId = 14436 },
            },
        },
    },
    {
        name = "Kris of Unspoken Names", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8710, name = "Kris of Unspoken Names", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
    {
        name = "Paragons of Power: The Demoniac's Mantle", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8076, name = "Paragons of Power: The Demoniac's Mantle", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Paragons of Power: The Demoniac's Robes", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8077, name = "Paragons of Power: The Demoniac's Robes", level = 60, questLevel = 61,
                starts = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
                ends = { map = 1434, x = 0.153, y = 0.161, where = "Al'tabim the All-Seeing", npcId = 14903 },
            },
        },
    },
    {
        name = "Plagueheart Belt", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9109, name = "Plagueheart Belt", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Bindings", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9110, name = "Plagueheart Bindings", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Circlet", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9105, name = "Plagueheart Circlet", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Gloves", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9108, name = "Plagueheart Gloves", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Leggings", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9104, name = "Plagueheart Leggings", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Robe", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9103, name = "Plagueheart Robe", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Sandals", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9107, name = "Plagueheart Sandals", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Plagueheart Shoulderpads", class = "WARLOCK", folder = "Tier 0.5",
        quests = {
            {
                id = 9106, name = "Plagueheart Shoulderpads", level = 60,
                starts = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
                ends = { map = 1423, x = 0.814, y = 0.582, where = "Mataus the Wrathcaster", npcId = 16133 },
            },
        },
    },
    {
        name = "Ring of Unspoken Names", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8702, name = "Ring of Unspoken Names", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Shroud of Unspoken Names", class = "WARLOCK", folder = "Tier 1.5",
        quests = {
            {
                id = 8694, name = "Shroud of Unspoken Names", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Suppression", class = "WARLOCK",
        quests = {
            {
                id = 7581, ids = { 7581, 7582 }, name = "The Prison's Bindings", level = 60,
                starts = {
                    { map = 1419, x = 0.341, y = 0.501, where = "Daio the Decrepit", npcId = 14463 },
                    { map = 1434, x = 0.722, y = 0.122, where = "Daio the Decrepit", npcId = 14463 },
                },
                ends = {
                    { map = 1419, x = 0.341, y = 0.501, where = "Daio the Decrepit", npcId = 14463 },
                    { map = 1434, x = 0.722, y = 0.122, where = "Daio the Decrepit", npcId = 14463 },
                },
            },
            {
                id = 7583, name = "Suppression", level = 60,
                starts = {
                    { map = 1419, x = 0.341, y = 0.501, where = "Daio the Decrepit", npcId = 14463 },
                    { map = 1434, x = 0.722, y = 0.122, where = "Daio the Decrepit", npcId = 14463 },
                },
                ends = {
                    { map = 1419, x = 0.341, y = 0.501, where = "Daio the Decrepit", npcId = 14463 },
                    { map = 1434, x = 0.722, y = 0.122, where = "Daio the Decrepit", npcId = 14463 },
                },
            },
        },
    },
    {
        name = "Verdant Note", class = "DRUID", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 3094, name = "Verdant Note", level = 1,
                starts = { map = 1412, x = 0.449, y = 0.771, where = "Grull Hawkwind", npcId = 2980 },
                ends = { map = 1412, x = 0.451, y = 0.759, where = "Gart Mistrunner", npcId = 3060 },
                note = "Read the Verdant Note and speak to Gart Mistrunner in Camp Narache.",
            },
        },
    },
    {
        name = "Verdant Sigil", class = "DRUID", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 3120, name = "Verdant Sigil", level = 1,
                starts = { map = 1438, x = 0.587, y = 0.443, where = "Conservator Ilthalaine", npcId = 2079 },
                ends = { map = 1438, x = 0.586, y = 0.403, where = "Mardant Strongoak", npcId = 3597 },
            },
        },
    },
    {
        name = "Body and Heart", class = "DRUID", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 5923, ids = { 5923, 5924, 5925 }, name = "Heeding the Call", level = 10,
                starts = {
                    { map = 1438, x = 0.559, y = 0.616, where = "Kal", npcId = 3602 },
                    { map = 1457, x = 0.348, y = 0.074, where = "Denatharion", npcId = 4218 },
                    { map = 1438, x = 0.244, y = 0.485, where = "Denatharion", npcId = 4218 },
                    { map = 1453, x = 0.212, y = 0.516, where = "Theridran", npcId = 5505 },
                },
                ends = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                note = "Speak with Mathrengyl Bearwalker in the Cenarion Enclave, Darnassus.",
            },
            {
                id = 5921, name = "Moonglade", level = 10,
                starts = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
            },
            {
                id = 5929, name = "Great Bear Spirit", level = 10,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
            },
            {
                id = 5931, name = "Back to Darnassus", level = 10,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                note = "Return to Darnassus and speak with Mathrengyl Bearwalker in the Cenarion Enclave.",
            },
            {
                id = 6001, name = "Body and Heart", level = 10,
                starts = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                ends = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
            },
        },
    },
    {
        name = "Body and Heart", class = "DRUID", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 5926, ids = { 5926, 5927, 5928 }, name = "Heeding the Call", level = 10,
                starts = {
                    { map = 1412, x = 0.485, y = 0.596, where = "Gennia Runetotem", npcId = 3064 },
                    { map = 1456, x = 0.458, y = 0.647, where = "Innkeeper Pala", npcId = 6746 },
                    { map = 1412, x = 0.391, y = 0.300, where = "Innkeeper Pala", npcId = 6746 },
                },
                ends = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                note = "Speak with Turak Runetotem on the Elder Rise of Thunder Bluff.",
            },
            {
                id = 5922, name = "Moonglade", level = 10,
                starts = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
            },
            {
                id = 5930, name = "Great Bear Spirit", level = 10,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
            },
            {
                id = 5932, name = "Back to Thunder Bluff", level = 10,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                note = "Return to Thunder Bluff and speak with Turak Runetotem on the Elder Rise.",
            },
            {
                id = 6002, name = "Body and Heart", level = 10,
                starts = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                ends = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
            },
        },
    },
    {
        name = "Power over Poison", class = "DRUID", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 6121, name = "Lessons Anew", level = 14,
                starts = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                note = "Travel to Moonglade and speak with Dendrite Starblaze in the village of Nighthaven.",
            },
            {
                id = 6122, name = "The Principal Source", level = 14,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = { map = 1439, x = 0.377, y = 0.407, where = "Alanndarian Nightsong", npcId = 3702 },
            },
            {
                id = 6123, name = "Gathering the Cure", level = 14,
                starts = { map = 1439, x = 0.377, y = 0.407, where = "Alanndarian Nightsong", npcId = 3702 },
                ends = { map = 1439, x = 0.377, y = 0.407, where = "Alanndarian Nightsong", npcId = 3702 },
            },
            {
                id = 6124, name = "Curing the Sick", level = 14,
                starts = { map = 1439, x = 0.377, y = 0.407, where = "Alanndarian Nightsong", npcId = 3702 },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                objectives = {
                    { kind = "kill", where = "Cured Deer", detail = "Kill Cured Deer" },
                },
            },
            {
                id = 6125, name = "Power over Poison", level = 14,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                note = "Return to Mathrengyl Bearwalker in the Cenarion Enclave, Darnassus.",
            },
        },
    },
    {
        name = "Power over Poison", class = "DRUID", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 6126, name = "Lessons Anew", level = 14,
                starts = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                note = "Travel to Moonglade and speak with Dendrite Starblaze in the village of Nighthaven.",
            },
            {
                id = 6127, name = "The Principal Source", level = 14,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = { map = 1413, x = 0.523, y = 0.319, where = "Tonga Runetotem", npcId = 3448 },
            },
            {
                id = 6128, name = "Gathering the Cure", level = 14,
                starts = { map = 1413, x = 0.523, y = 0.319, where = "Tonga Runetotem", npcId = 3448 },
                ends = { map = 1413, x = 0.523, y = 0.319, where = "Tonga Runetotem", npcId = 3448 },
            },
            {
                id = 6129, name = "Curing the Sick", level = 14,
                starts = { map = 1413, x = 0.523, y = 0.319, where = "Tonga Runetotem", npcId = 3448 },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                objectives = {
                    { kind = "kill", where = "Cured Gazelle", detail = "Kill Cured Gazelle" },
                },
            },
            {
                id = 6130, name = "Power over Poison", level = 14,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                note = "Return to Turak Runetotem on the Elder Rise, Thunder Bluff.",
            },
        },
    },
    {
        name = "Aquatic Form", class = "DRUID", faction = "Horde", races = { "Tauren" },
        quests = {
            {
                id = 27, name = "A Lesson to Learn", level = 16,
                starts = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                note = "Speak with Dendrite Starblaze in the village of Nighthaven, Moonglade.",
            },
            {
                id = 28, name = "Trial of the Lake", level = 16,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = { map = 1450, x = 0.365, y = 0.401, where = "Tajarri", npcId = 11799, fac = false },
                objectives = {
                    { kind = "object", map = 1450, x = 0.360, y = 0.414, where = "Shrine of Remulos", detail = "Click Shrine of Remulos" },
                },
            },
            {
                id = 30, name = "Trial of the Sea Lion", level = 16,
                starts = { map = 1450, x = 0.365, y = 0.401, where = "Tajarri", npcId = 11799, fac = false },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
            },
            {
                id = 31, name = "Aquatic Form", level = 16,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033 },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033 },
                },
                note = "Return to Thunder Bluff and show Turak Runetotem the Pendant of the Sea Lion.",
            },
        },
    },
    {
        name = "Aquatic Form", class = "DRUID", faction = "Alliance", races = { "NightElf" },
        quests = {
            {
                id = 26, name = "A Lesson to Learn", level = 16,
                starts = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                note = "Speak with Dendrite Starblaze in the village of Nighthaven, Moonglade.",
            },
            {
                id = 29, name = "Trial of the Lake", level = 16,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = { map = 1450, x = 0.365, y = 0.401, where = "Tajarri", npcId = 11799, fac = false },
                objectives = {
                    { kind = "object", map = 1450, x = 0.360, y = 0.414, where = "Shrine of Remulos", detail = "Click Shrine of Remulos" },
                },
            },
            {
                id = 272, name = "Trial of the Sea Lion", level = 16,
                starts = { map = 1450, x = 0.365, y = 0.401, where = "Tajarri", npcId = 11799, fac = false },
                ends = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
            },
            {
                id = 5061, name = "Aquatic Form", level = 16,
                starts = { map = 1450, x = 0.562, y = 0.306, where = "Dendrite Starblaze", npcId = 11802, fac = false },
                ends = {
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217 },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217 },
                },
                note = "Return to Darnassus and show Mathrengyl Bearwalker the Pendant of the Sea Lion.",
            },
        },
    },
    {
        name = "A Better Ingredient", class = "DRUID",
        quests = {
            {
                id = 9063, name = "Torwa Pathfinder", level = 50, questLevel = 52,
                starts = {
                    { map = 1412, x = 0.453, y = 0.224, where = "Turak Runetotem", npcId = 3033, fac = "H" },
                    { map = 1456, x = 0.765, y = 0.272, where = "Turak Runetotem", npcId = 3033, fac = "H" },
                    { map = 1438, x = 0.246, y = 0.487, where = "Mathrengyl Bearwalker", npcId = 4217, fac = "A" },
                    { map = 1457, x = 0.354, y = 0.084, where = "Mathrengyl Bearwalker", npcId = 4217, fac = "A" },
                    { map = 1453, x = 0.212, y = 0.516, where = "Theridran", npcId = 5505, fac = "A" },
                    { map = 1450, x = 0.525, y = 0.406, where = "Loganaar", npcId = 12042 },
                },
                ends = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
                note = "Speak with Torwa Pathfinder in Un'Goro Crater.",
            },
            {
                id = 9052, name = "Bloodpetal Poison", level = 50, questLevel = 52,
                starts = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
                ends = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
                note = "Collect 8 Bloodcap and 8 Gorishi Stings, and return to Torwa Pathfinder in Un'Goro Crater.",
            },
            {
                id = 9051, name = "Toxic Test", level = 50, questLevel = 52,
                starts = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
                ends = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
            },
            {
                id = 9053, name = "A Better Ingredient", level = 50, questLevel = 52,
                starts = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
                ends = {
                    { map = 1446, x = 0.275, y = 0.427, where = "Torwa Pathfinder", npcId = 9619 },
                    { map = 1449, x = 0.716, y = 0.760, where = "Torwa Pathfinder", npcId = 9619 },
                },
            },
        },
    },
    {
        name = "An Earnest Proposition", class = "DRUID", faction = "Alliance",
        quests = {
            {
                id = 8905, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-8913-178", name = "An Earnest Proposition", class = "DRUID", faction = "Horde",
        quests = {
            {
                id = 8913, name = "An Earnest Proposition", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        id = "class-8951-77", name = "Anthion's Parting Words", class = "DRUID", faction = "Alliance",
        quests = {
            {
                id = 8951, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
            },
        },
    },
    {
        id = "class-9016-178", name = "Anthion's Parting Words", class = "DRUID", faction = "Horde",
        quests = {
            {
                id = 9016, name = "Anthion's Parting Words", level = 58, questLevel = 60,
                starts = { map = 1423, x = 0.309, y = 0.171, where = "Anthion Harmon", npcId = 16016, fac = false },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
            },
        },
    },
    {
        name = "Armaments of War", class = "DRUID",
        quests = {
            {
                id = 8382, name = "Armaments of War", level = 58, questLevel = 60,
                starts = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
                ends = { map = 1451, x = 0.497, y = 0.373, where = "Geologist Larksbane", npcId = 15183 },
            },
        },
    },
    {
        name = "Just Compensation", class = "DRUID", faction = "Alliance",
        quests = {
            {
                id = 8926, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Bring a Wildheart Belt and a set of Wildheart Gloves Deliana in Ironforge.",
            },
        },
    },
    {
        name = "Just Compensation", class = "DRUID", faction = "Horde",
        quests = {
            {
                id = 8927, name = "Just Compensation", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Bring a Wildheart Belt and a set of Wildheart Gloves to Mokvar in Orgrimmar.",
            },
        },
    },
    {
        name = "Paragons of Power: The Haruspex's Belt", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8064, name = "Paragons of Power: The Haruspex's Belt", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Paragons of Power: The Haruspex's Bracers", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8057, name = "Paragons of Power: The Haruspex's Bracers", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Paragons of Power: The Haruspex's Tunic", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8065, name = "Paragons of Power: The Haruspex's Tunic", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        name = "Pristine Enchanted South Seas Kelp", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8110, name = "Enchanted South Seas Kelp", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
            {
                id = 8111, name = "Enchanted South Seas Kelp", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
            {
                id = 8112, name = "Enchanted South Seas Kelp", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
            {
                id = 8113, name = "Pristine Enchanted South Seas Kelp", level = 58, questLevel = 60,
                starts = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
                ends = { map = 1434, x = 0.153, y = 0.160, where = "Maywiki of Zuldazar", npcId = 14904 },
            },
        },
    },
    {
        id = "class-8999-77", name = "Saving the Best for Last", class = "DRUID", faction = "Alliance",
        quests = {
            {
                id = 8999, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                ends = { map = 1455, x = 0.435, y = 0.526, where = "Deliana", npcId = 16013 },
                note = "Give Deliana your Wildheart Cowl and Wildheart Vest.",
            },
        },
    },
    {
        id = "class-9007-178", name = "Saving the Best for Last", class = "DRUID", faction = "Horde",
        quests = {
            {
                id = 9007, name = "Saving the Best for Last", level = 58, questLevel = 60,
                starts = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                ends = { map = 1454, x = 0.349, y = 0.383, where = "Mokvar", npcId = 16012 },
                note = "Give Mokvar your Wildheart Cowl and Wildheart Vest.",
            },
        },
    },
    {
        name = "Atiesh, Greatstaff of the Guardian", class = "DRUID",
        quests = {
            {
                id = 9269, name = "Atiesh, Greatstaff of the Guardian", level = 60,
                starts = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                ends = { map = 1446, x = 0.652, y = 0.500, where = "Anachronos", npcId = 15192 },
                objectives = {
                    { kind = "kill", where = "Atiesh", detail = "Kill Atiesh" },
                },
            },
        },
    },
    {
        name = "Band of Unending Life", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8700, name = "Band of Unending Life", level = 60,
                starts = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
                ends = { map = 1451, x = 0.520, y = 0.382, where = "Windcaller Yessendra", npcId = 15498 },
            },
        },
    },
    {
        name = "Cloak of Unending Life", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8692, name = "Cloak of Unending Life", level = 60,
                starts = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
                ends = { map = 1451, x = 0.518, y = 0.395, where = "Keyl Swiftclaw", npcId = 15500 },
            },
        },
    },
    {
        name = "Dreamwalker Boots", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9090, name = "Dreamwalker Boots", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Girdle", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9092, name = "Dreamwalker Girdle", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Handguards", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9091, name = "Dreamwalker Handguards", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Headpiece", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9088, name = "Dreamwalker Headpiece", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Legguards", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9087, name = "Dreamwalker Legguards", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Spaulders", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9089, name = "Dreamwalker Spaulders", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Tunic", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9086, name = "Dreamwalker Tunic", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Dreamwalker Wristguards", class = "DRUID", folder = "Tier 0.5",
        quests = {
            {
                id = 9093, name = "Dreamwalker Wristguards", level = 60,
                starts = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
                ends = { map = 1423, x = 0.812, y = 0.590, where = "Rayne", npcId = 16135 },
            },
        },
    },
    {
        name = "Mace of Unending Life", class = "DRUID", folder = "Tier 1.5",
        quests = {
            {
                id = 8708, name = "Mace of Unending Life", level = 60,
                starts = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
                ends = { map = 1451, x = 0.511, y = 0.389, where = "Warden Haro", npcId = 15499 },
            },
        },
    },
}

-- Fill in the fields the table above leaves out. The group comes from the
-- class. The level, search text, and blurb come from the quests and the
-- races or faction. The id is the last quest and the race mask, or "all".
-- A quest's questLevel is its level and a place's fac is the guide's
-- faction unless the entry spells it out. fac = false means none.
do
    local RACE_MASK = { Human = 1, Orc = 2, Dwarf = 4, NightElf = 8, Scourge = 16, Tauren = 32, Gnome = 64, Troll = 128 }
    local RACE_NAME = { NightElf = "Night elf", Scourge = "Undead" }
    local FACTION_TAG = { Alliance = "A", Horde = "H" }

    local function fillPlace(place, fac)
        if place.fac == nil then
            place.fac = fac
        elseif place.fac == false then
            place.fac = nil
        end
    end

    local function fillPlaces(places, fac)
        if type(places) ~= "table" then
            return
        end
        if places[1] then
            for n = 1, #places do
                fillPlace(places[n], fac)
            end
        else
            fillPlace(places, fac)
        end
    end

    for i = 1, #JustLevelGuides.CLASS do
        local guide = JustLevelGuides.CLASS[i]
        local quests = guide.quests
        local fac = FACTION_TAG[guide.faction]
        local names = {}
        for q = 1, #quests do
            local quest = quests[q]
            names[q] = quest.name
            if quest.questLevel == nil then
                quest.questLevel = quest.level
            end
            fillPlaces(quest.starts, fac)
            fillPlaces(quest.ends, fac)
        end
        local who = guide.faction
        local mask = "all"
        if guide.races then
            local races = {}
            mask = 0
            for n = 1, #guide.races do
                local race = guide.races[n]
                races[n] = RACE_NAME[race] or race
                mask = mask + RACE_MASK[race]
            end
            who = table.concat(races, ", ")
        end
        guide.id = guide.id or ("class-" .. quests[#quests].id .. "-" .. mask)
        guide.group = string.sub(guide.class, 1, 1) .. string.lower(string.sub(guide.class, 2))
        guide.level = quests[1].level
        guide.search = table.concat(names, " ")
        local blurb = "Level " .. guide.level
        if who then
            blurb = blurb .. " · " .. who
        end
        if #quests > 1 then
            blurb = blurb .. " · " .. quests[1].name
        end
        guide.blurb = blurb
    end
end

-- Spellbook class crests. Same slot as a profession icon: left of the name.
local CLASS_ICON = {
    WARRIOR = "Interface\\Icons\\ClassIcon_Warrior",
    PALADIN = "Interface\\Icons\\ClassIcon_Paladin",
    HUNTER = "Interface\\Icons\\ClassIcon_Hunter",
    ROGUE = "Interface\\Icons\\ClassIcon_Rogue",
    PRIEST = "Interface\\Icons\\ClassIcon_Priest",
    SHAMAN = "Interface\\Icons\\ClassIcon_Shaman",
    MAGE = "Interface\\Icons\\ClassIcon_Mage",
    WARLOCK = "Interface\\Icons\\ClassIcon_Warlock",
    DRUID = "Interface\\Icons\\ClassIcon_Druid",
}

function JustLevelGuides.ClassIcon(class)
    if type(class) ~= "string" then
        return nil
    end
    return CLASS_ICON[class]
end

local seenClass = {}
for i = 1, #JustLevelGuides.CLASS do
    local guide = JustLevelGuides.CLASS[i]
    local icon = JustLevelGuides.ClassIcon(guide.class)
    if type(icon) ~= "string" then
        error("JustLevel class chain " .. tostring(guide.id) .. " has no class icon")
    end
    guide.icon = icon
    seenClass[guide.class] = true
end
for class in pairs(CLASS_ICON) do
    if not seenClass[class] then
        error("JustLevel has an icon for an unused class " .. class)
    end
end

-- Quests that cannot start until an earlier class quest is turned in share
-- one card. The link is the 1.12 PrevQuestId: a positive id has to be
-- finished, a negative id only has to be in the log. A card that only
-- needs the parent in the log stays separate. Two rewards that exclude
-- each other each keep that lead-in instead of becoming one list.
do
local CHAIN_PREV = {
    [28] = 26,
    [29] = 27,
    [30] = 28,
    [31] = 30,
    [63] = 220,
    [96] = 100,
    [100] = 63,
    [220] = 1534,
    [272] = 29,
    [972] = -1103,
    [1103] = 100,
    [1442] = 1653,
    [1462] = -1520,
    [1463] = -1517,
    [1464] = -1526,
    [1471] = 1473,
    [1474] = 1476,
    [1476] = 1472,
    [1498] = 1505,
    [1499] = 1485,
    [1502] = 1498,
    [1503] = 1502,
    [1504] = 1501,
    [1508] = 1507,
    [1509] = 1508,
    [1510] = 1509,
    [1511] = 1510,
    [1512] = 1515,
    [1513] = 1512,
    [1515] = 1511,
    [1517] = 1516,
    [1518] = 1517,
    [1520] = 1519,
    [1521] = 1520,
    [1525] = 1524,
    [1526] = 1525,
    [1527] = 1526,
    [1534] = 1536,
    [1535] = 1530,
    [1536] = 1535,
    [1639] = 1638,
    [1640] = 1639,
    [1643] = 1642,
    [1644] = 1643,
    [1647] = 1646,
    [1648] = 1647,
    [1650] = 1649,
    [1651] = 1650,
    [1652] = 1651,
    [1653] = 1652,
    [1654] = 1653,
    [1665] = 1640,
    [1666] = 1665,
    [1667] = 1666,
    [1678] = 1679,
    [1680] = 1678,
    [1681] = 1680,
    [1682] = 1681,
    [1683] = 1684,
    [1686] = 1683,
    [1689] = 1688,
    [1692] = 1686,
    [1693] = 1692,
    [1700] = 1701,
    [1701] = 1702,
    [1702] = 1699,
    [1703] = 1701,
    [1704] = 1701,
    [1706] = 1705,
    [1709] = 1708,
    [1711] = 1710,
    [1712] = 1791,
    [1713] = 1712,
    [1714] = -1712,
    [1719] = 1718,
    [1738] = 1716,
    [1739] = 1738,
    [1778] = 1648,
    [1779] = 1778,
    [1780] = 1644,
    [1781] = 1780,
    [1783] = 1779,
    [1784] = 1783,
    [1785] = 1784,
    [1786] = 1781,
    [1787] = 1786,
    [1788] = 1787,
    [91208] = 90902,
    [91209] = 91208,
    [94434] = 94427,
    [94435] = 94434,
    [94436] = 94435,
    [94438] = 94436,
    [94440] = 94438,
    [94441] = 94440,
    [91859] = 91858,
    [91860] = 91859,
    [91861] = 91860,
    [91862] = 91861,
    [96204] = 91862,
    [95034] = 96204,
    [95036] = 95034,
    [95042] = -95036,
    [95111] = 95036,
    [95125] = 95111,
    [95126] = 95125,
    [95140] = 95126,
    [97177] = 97175,
    [97176] = 97177,
    [97178] = 97176,
    [97179] = 97178,
    [97180] = 97179,
    [97182] = 97180,
    [97183] = 97182,
    [97184] = 97183,
    [97185] = 97184,
    [97186] = -97182,
    [1791] = 1719,
    [1792] = 1713,
    [1795] = 1805,
    [1802] = 1758,
    [1803] = 1801,
    [1804] = 1802,
    [1805] = 1803,
    [1806] = 1654,
    [1819] = 1818,
    [1820] = 1819,
    [1821] = 1820,
    [1822] = 1821,
    [1825] = 1824,
    [1838] = 1825,
    [1839] = 1838,
    [1840] = 1838,
    [1841] = 1838,
    [1843] = 1842,
    [1845] = 1844,
    [1847] = 1846,
    [1848] = 1838,
    [1858] = 1963,
    [1861] = 1860,
    [1880] = 1879,
    [1886] = 1885,
    [1898] = 1886,
    [1899] = 1898,
    [1921] = 1920,
    [1940] = 1938,
    [1941] = 1921,
    [1942] = 1940,
    [1945] = 1944,
    [1946] = 1945,
    [1949] = 1947,
    [1950] = 1949,
    [1951] = 1950,
    [1952] = 1951,
    [1954] = 1953,
    [1955] = 1954,
    [1956] = 1955,
    [1957] = 1956,
    [1958] = 1957,
    [1961] = 1960,
    [1962] = 1961,
    [1963] = 1859,
    [1978] = 1899,
    [1999] = 1998,
    [2239] = 2238,
    [2282] = 2281,
    [2359] = 2360,
    [2381] = 2382,
    [2382] = 2379,
    [2458] = 2460,
    [2478] = 2458,
    [2479] = 2478,
    [2480] = 2479,
    [2607] = 2359,
    [2608] = 2607,
    [2609] = 2608,
    [4781] = 1796,
    [4782] = 4781,
    [4783] = 4782,
    [4784] = 4783,
    [4785] = 4783,
    [4786] = 4784,
    [4961] = 1799,
    [4962] = -1799,
    [4963] = -1799,
    [4964] = 4976,
    [4975] = 4976,
    [4976] = 4961,
    [5061] = 272,
    [5621] = 5622,
    [5624] = 5623,
    [5625] = 5626,
    [5648] = 5649,
    [5650] = 5651,
    [5929] = 5921,
    [5930] = 5922,
    [5931] = 5929,
    [5932] = 5930,
    [6001] = 5931,
    [6002] = 5932,
    [6081] = 6082,
    [6082] = 6083,
    [6083] = 6062,
    [6084] = 6064,
    [6085] = 6084,
    [6086] = 6085,
    [6087] = 6061,
    [6088] = 6087,
    [6089] = 6088,
    [6101] = 6063,
    [6102] = 6101,
    [6103] = 6102,
    [6122] = 6121,
    [6123] = 6122,
    [6124] = 6123,
    [6125] = 6124,
    [6127] = 6126,
    [6128] = 6127,
    [6129] = 6128,
    [6130] = 6129,
    [6701] = 6681,
    [7563] = 7562,
    [7564] = 7563,
    [7602] = 7601,
    [7603] = 7602,
    [7623] = 7564,
    [7624] = 7623,
    [7625] = 7624,
    [7626] = 7625,
    [7627] = 7625,
    [7628] = 7625,
    [7630] = 7628,
    [7629] = 7630,
    [7631] = 7629,
    [78089] = 78088,
    [78090] = 78089,
    [78091] = 78090,
    [78092] = 78091,
    [78093] = 78092,
    [79939] = 96438,
    [79940] = 79939,
    [79945] = 79940,
    [79946] = 79945,
    [79963] = 79946,
    [84319] = 84318,
    [84330] = 84319,
    [7639] = 7637,
    [7640] = 7639,
    [7641] = 7640,
    [7642] = 7641,
    [7643] = 7642,
    [7644] = 7643,
    [7645] = -7643,
    [7646] = 7644,
    [7647] = 7646,
    [7648] = 7642,
    [7666] = 7647,
    [8042] = 8041,
    [8043] = 8042,
    [8044] = 8043,
    [8046] = 8045,
    [8047] = 8046,
    [8048] = 8047,
    [8050] = 8049,
    [8051] = 8050,
    [8052] = 8051,
    [8102] = 8101,
    [8103] = 8102,
    [8104] = 8103,
    [8107] = 8106,
    [8108] = 8107,
    [8109] = 8108,
    [8111] = 8110,
    [8112] = 8111,
    [8113] = 8112,
    [8117] = 8116,
    [8118] = 8117,
    [8119] = 8118,
    [8142] = 8141,
    [8143] = 8142,
    [8144] = 8143,
    [8146] = 8145,
    [8147] = 8146,
    [8148] = 8147,
    [8153] = 8151,
    [8231] = 8153,
    [8232] = 8231,
    [8234] = 8233,
    [8235] = 8234,
    [8236] = 8235,
    [8251] = 8250,
    [8252] = 8251,
    [8253] = 8252,
    [8255] = 8254,
    [8256] = 8255,
    [8257] = 8256,
    [8258] = 7667,
    [8412] = 8410,
    [8413] = 8412,
    [8416] = 8414,
    [8418] = 8416,
    [8422] = 8421,
    [8424] = 8423,
    [8425] = 8424,
    [9051] = 9052,
    [9053] = 9051,
    [9364] = 9362,
}

local CHAIN_EXCL = {
    [96] = 96,
    [972] = 96,
    [1472] = 1472,
    [1478] = 1478,
    [1505] = 1505,
    [1506] = 1506,
    [1507] = 1472,
    [1522] = 1522,
    [1523] = 1522,
    [1528] = 1528,
    [1529] = 1528,
    [1531] = 1531,
    [1532] = 1531,
    [1638] = 1638,
    [1679] = 1638,
    [1684] = 1638,
    [1685] = 1715,
    [1715] = 1715,
    [1793] = 1793,
    [1794] = 1793,
    [1818] = 1505,
    [1859] = 1859,
    [1860] = 1860,
    [1879] = 1860,
    [1881] = 1881,
    [1883] = 1881,
    [1885] = 1859,
    [2205] = 2205,
    [2218] = 2205,
    [2241] = 2205,
    [2378] = 2378,
    [2380] = 2378,
    [2983] = 1522,
    [2984] = 1522,
    [2985] = 1528,
    [2986] = 1528,
    [2996] = 2996,
    [2997] = 2997,
    [2998] = 2998,
    [2999] = 2997,
    [3000] = 2997,
    [3001] = 2996,
    [3631] = 4487,
    [3681] = 2998,
    [4485] = 4485,
    [4486] = 4485,
    [4487] = 4487,
    [4488] = 4487,
    [4489] = 4487,
    [4736] = 4737,
    [4737] = 4737,
    [4738] = 4737,
    [4739] = 4737,
    [4962] = 4962,
    [4963] = 4962,
    [4964] = 4964,
    [4965] = 4965,
    [4967] = 4965,
    [4968] = 4965,
    [4969] = 4965,
    [4975] = 4964,
    [5628] = 5631,
    [5629] = 5631,
    [5630] = 5631,
    [5631] = 5631,
    [5632] = 5631,
    [5633] = 5631,
    [5634] = 5634,
    [5635] = 5634,
    [5636] = 5634,
    [5637] = 5634,
    [5638] = 5634,
    [5639] = 5634,
    [5640] = 5634,
    [5641] = 5641,
    [5642] = 5642,
    [5643] = 5642,
    [5644] = 5644,
    [5645] = 5641,
    [5646] = 5644,
    [5647] = 5641,
    [5652] = 5652,
    [5654] = 5652,
    [5655] = 5652,
    [5656] = 5652,
    [5657] = 5652,
    [5658] = 5658,
    [5660] = 5658,
    [5661] = 5658,
    [5662] = 5658,
    [5663] = 5658,
    [5672] = 5672,
    [5673] = 5672,
    [5674] = 5672,
    [5675] = 5672,
    [5676] = 5676,
    [5677] = 5676,
    [5679] = 5644,
    [5680] = 5642,
    [5923] = 5923,
    [5924] = 5923,
    [5925] = 5923,
    [5926] = 5926,
    [5927] = 5926,
    [5928] = 5926,
    [6065] = 6065,
    [6066] = 6065,
    [6067] = 6065,
    [6068] = 6068,
    [6069] = 6068,
    [6070] = 6068,
    [6071] = 6071,
    [6072] = 6071,
    [6073] = 6071,
    [6074] = 6074,
    [6075] = 6074,
    [6076] = 6074,
    [6721] = 6071,
    [6722] = 6071,
    [7638] = 7638,
    [97174] = 97174,
    [8419] = 8419,
    [8420] = 8419,
    [9257] = 9257,
    [9269] = 9257,
    [9270] = 9257,
    [9271] = 9257,
}

local CHAIN_REWARD = {
    [31] = { kind = "spell", id = 1066, icon = "Interface\\Icons\\ability_druid_aquaticform" },
    [96] = { kind = "spell", id = 5394, icon = "Interface\\Icons\\inv_spear_04" },
    [220] = { kind = "item", id = 6637, icon = "Interface\\Icons\\inv_potion_13" },
    [397] = { kind = "item", id = 3556, icon = "Interface\\Icons\\inv_helmet_14" },
    [972] = { kind = "item", id = 6637, icon = "Interface\\Icons\\inv_potion_13" },
    [1442] = { kind = "item", id = 7083, icon = "Interface\\Icons\\inv_misc_gem_sapphire_02" },
    [1462] = { kind = "item", id = 6635, icon = "Interface\\Icons\\inv_potion_12" },
    [1463] = { kind = "item", id = 6635, icon = "Interface\\Icons\\inv_potion_12" },
    [1464] = { kind = "item", id = 6636, icon = "Interface\\Icons\\inv_potion_11" },
    [1470] = { kind = "spell", id = 688, icon = "Interface\\Icons\\spell_shadow_summonimp" },
    [1471] = { kind = "spell", id = 697, icon = "Interface\\Icons\\spell_shadow_summonvoidwalker" },
    [1474] = { kind = "spell", id = 712, icon = "Interface\\Icons\\spell_shadow_summonsuccubus" },
    [1485] = { kind = "spell", id = 688, icon = "Interface\\Icons\\spell_shadow_summonimp" },
    [1503] = { kind = "spell", id = 71, icon = "Interface\\Icons\\ability_warrior_defensivestance" },
    [1504] = { kind = "spell", id = 697, icon = "Interface\\Icons\\spell_shadow_summonvoidwalker" },
    [1513] = { kind = "spell", id = 712, icon = "Interface\\Icons\\spell_shadow_summonsuccubus" },
    [1518] = { kind = "spell", id = 8071, icon = "Interface\\Icons\\spell_nature_stoneskintotem" },
    [1521] = { kind = "spell", id = 8071, icon = "Interface\\Icons\\spell_nature_stoneskintotem" },
    [1525] = { kind = "item", id = 6636, icon = "Interface\\Icons\\inv_potion_11" },
    [1526] = { kind = "item", id = 6654, icon = "Interface\\Icons\\inv_torch_lit" },
    [1527] = { kind = "spell", id = 3599, icon = "Interface\\Icons\\spell_fire_searingtotem" },
    [1531] = { kind = "item", id = 5178, icon = "Interface\\Icons\\spell_totem_wardofdraining" },
    [1532] = { kind = "item", id = 5178, icon = "Interface\\Icons\\spell_totem_wardofdraining" },
    [1598] = { kind = "spell", id = 688, icon = "Interface\\Icons\\spell_shadow_summonimp" },
    [1599] = { kind = "spell", id = 688, icon = "Interface\\Icons\\spell_shadow_summonimp" },
    [1641] = { kind = "item", id = 6775, icon = "Interface\\Icons\\inv_misc_book_07" },
    [1645] = { kind = "item", id = 6916, icon = "Interface\\Icons\\inv_misc_book_07" },
    [1652] = { kind = "spell", id = 5502, icon = "Interface\\Icons\\spell_holy_senseundead" },
    [1655] = { kind = "item", id = 6993, icon = "Interface\\Icons\\inv_crate_01" },
    [1661] = { kind = "spell", id = 13819, icon = "Interface\\Icons\\spell_nature_swiftness" },
    [1667] = { kind = "spell", id = 71, icon = "Interface\\Icons\\ability_warrior_defensivestance" },
    [1682] = { kind = "spell", id = 71, icon = "Interface\\Icons\\ability_warrior_defensivestance" },
    [1689] = { kind = "spell", id = 697, icon = "Interface\\Icons\\spell_shadow_summonvoidwalker" },
    [1693] = { kind = "spell", id = 71, icon = "Interface\\Icons\\ability_warrior_defensivestance" },
    [1702] = { kind = "item", id = 6970, icon = "Interface\\Icons\\inv_shield_05" },
    [1706] = { kind = "item", id = 6971, icon = "Interface\\Icons\\inv_helmet_39" },
    [1709] = { kind = "item", id = 6974, icon = "Interface\\Icons\\inv_gauntlets_04" },
    [1711] = { kind = "item", id = 6973, icon = "Interface\\Icons\\inv_pants_03" },
    [1714] = { kind = "item", id = 6851, icon = "Interface\\Icons\\inv_stone_01" },
    [1719] = { kind = "spell", id = 2458, icon = "Interface\\Icons\\ability_racial_avatar" },
    [1739] = { kind = "spell", id = 712, icon = "Interface\\Icons\\spell_shadow_summonsuccubus" },
    [1785] = { kind = "spell", id = 7328, icon = "Interface\\Icons\\spell_holy_resurrection" },
    [1788] = { kind = "spell", id = 7328, icon = "Interface\\Icons\\spell_holy_resurrection" },
    [94441] = { kind = "spell", id = 7328, icon = "Interface\\Icons\\spell_holy_resurrection" },
    [94971] = { kind = "spell", id = 1279399, icon = "Interface\\Icons\\spell_nature_swiftness" },
    [95126] = { kind = "item", id = 268484, icon = "Interface\\Icons\\inv_sword_27" },
    [95140] = { kind = "item", id = 267369, icon = "Interface\\Icons\\inv_sword_27" },
    [97185] = { kind = "spell", id = 1296534, icon = "Interface\\Icons\\spell_nature_swiftness" },
    [97186] = { kind = "item", id = 18775, icon = "Interface\\Icons\\inv_misc_food_wheat_01" },
    [1789] = { kind = "item", id = 6866, icon = "Interface\\Icons\\inv_jewelry_talisman_06" },
    [1790] = { kind = "item", id = 6866, icon = "Interface\\Icons\\inv_jewelry_talisman_06" },
    [1793] = { kind = "item", id = 6776, icon = "Interface\\Icons\\inv_misc_book_07" },
    [1794] = { kind = "item", id = 6776, icon = "Interface\\Icons\\inv_misc_book_07" },
    [1795] = { kind = "spell", id = 691, icon = "Interface\\Icons\\spell_shadow_summonfelhunter" },
    [1806] = { kind = "item", id = 6953, icon = "Interface\\Icons\\inv_hammer_05" },
    [1822] = { kind = "spell", id = 71, icon = "Interface\\Icons\\ability_warrior_defensivestance" },
    [1824] = { kind = "item", id = 7120, icon = "Interface\\Icons\\inv_shield_14" },
    [1843] = { kind = "item", id = 7129, icon = "Interface\\Icons\\inv_gauntlets_04" },
    [1845] = { kind = "item", id = 7130, icon = "Interface\\Icons\\inv_helmet_02" },
    [1847] = { kind = "item", id = 7132, icon = "Interface\\Icons\\inv_pants_03" },
    [1848] = { kind = "item", id = 7133, icon = "Interface\\Icons\\inv_chest_chain_07" },
    [1858] = { kind = "item", id = 7298, icon = "Interface\\Icons\\inv_weapon_shortblade_26" },
    [1941] = { kind = "item", id = 7509, icon = "Interface\\Icons\\inv_chest_cloth_36" },
    [1962] = { kind = "item", id = 7510, icon = "Interface\\Icons\\inv_chest_cloth_18" },
    [1978] = { kind = "item", id = 7298, icon = "Interface\\Icons\\inv_weapon_shortblade_26" },
    [2206] = { kind = "item", id = 7298, icon = "Interface\\Icons\\inv_weapon_shortblade_26" },
    [2239] = { kind = "item", id = 7298, icon = "Interface\\Icons\\inv_weapon_shortblade_26" },
    [2242] = { kind = "item", id = 7298, icon = "Interface\\Icons\\inv_weapon_shortblade_26" },
    [2282] = { kind = "item", id = 7907, icon = "Interface\\Icons\\inv_misc_note_02" },
    [2358] = { kind = "item", id = 7676, icon = "Interface\\Icons\\inv_drink_milk_05" },
    [2359] = { kind = "spell", id = 2842, icon = "Interface\\Icons\\trade_brewpoison" },
    [2381] = { kind = "item", id = 7676, icon = "Interface\\Icons\\inv_drink_milk_05" },
    [2458] = { kind = "item", id = 8066, icon = "Interface\\Icons\\inv_misc_pipe_01" },
    [2478] = { kind = "item", id = 18160, icon = "Interface\\Icons\\inv_scroll_03" },
    [2480] = { kind = "spell", id = 2842, icon = "Interface\\Icons\\trade_brewpoison" },
    [2609] = { kind = "item", id = 8432, icon = "Interface\\Icons\\inv_potion_27" },
    [4490] = { kind = "spell", id = 5784, icon = "Interface\\Icons\\spell_nature_swiftness" },
    [4785] = { kind = "item", id = 12293, icon = "Interface\\Icons\\inv_fabric_linen_02" },
    [4786] = { kind = "item", id = 6900, icon = "Interface\\Icons\\inv_chest_cloth_25" },
    [4961] = { kind = "item", id = 12642, icon = "Interface\\Icons\\inv_misc_orb_04" },
    [5061] = { kind = "spell", id = 1066, icon = "Interface\\Icons\\ability_druid_aquaticform" },
    [5621] = { kind = "item", id = 16604, icon = "Interface\\Icons\\inv_chest_cloth_36" },
    [5624] = { kind = "item", id = 16605, icon = "Interface\\Icons\\inv_chest_cloth_04" },
    [5625] = { kind = "item", id = 16605, icon = "Interface\\Icons\\inv_chest_cloth_04" },
    [5627] = { kind = "spell", id = 10797, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5628] = { kind = "spell", id = 19350, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5629] = { kind = "spell", id = 19350, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5630] = { kind = "spell", id = 19350, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5631] = { kind = "spell", id = 19350, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5632] = { kind = "spell", id = 19350, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5633] = { kind = "spell", id = 19350, icon = "Interface\\Icons\\spell_arcane_starfire" },
    [5634] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5635] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5636] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5637] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5638] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5639] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5640] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5641] = { kind = "spell", id = 19337, icon = "Interface\\Icons\\spell_holy_excorcism" },
    [5642] = { kind = "spell", id = 19331, icon = "Interface\\Icons\\spell_nature_lightningshield" },
    [5643] = { kind = "spell", id = 19331, icon = "Interface\\Icons\\spell_nature_lightningshield" },
    [5644] = { kind = "spell", id = 2946, icon = "Interface\\Icons\\spell_shadow_blackplague" },
    [5645] = { kind = "spell", id = 19337, icon = "Interface\\Icons\\spell_holy_excorcism" },
    [5646] = { kind = "spell", id = 2946, icon = "Interface\\Icons\\spell_shadow_blackplague" },
    [5647] = { kind = "spell", id = 19337, icon = "Interface\\Icons\\spell_holy_excorcism" },
    [5648] = { kind = "item", id = 16606, icon = "Interface\\Icons\\inv_chest_cloth_04" },
    [5650] = { kind = "item", id = 16607, icon = "Interface\\Icons\\inv_chest_cloth_19" },
    [5652] = { kind = "spell", id = 19325, icon = "Interface\\Icons\\spell_shadow_fingerofdeath" },
    [5654] = { kind = "spell", id = 19325, icon = "Interface\\Icons\\spell_shadow_fingerofdeath" },
    [5655] = { kind = "spell", id = 19325, icon = "Interface\\Icons\\spell_shadow_fingerofdeath" },
    [5656] = { kind = "spell", id = 19325, icon = "Interface\\Icons\\spell_shadow_fingerofdeath" },
    [5657] = { kind = "spell", id = 19325, icon = "Interface\\Icons\\spell_shadow_fingerofdeath" },
    [5658] = { kind = "spell", id = 19318, icon = "Interface\\Icons\\spell_shadow_animatedead" },
    [5660] = { kind = "spell", id = 19318, icon = "Interface\\Icons\\spell_shadow_animatedead" },
    [5661] = { kind = "spell", id = 19318, icon = "Interface\\Icons\\spell_shadow_animatedead" },
    [5662] = { kind = "spell", id = 19318, icon = "Interface\\Icons\\spell_shadow_animatedead" },
    [5663] = { kind = "spell", id = 19318, icon = "Interface\\Icons\\spell_shadow_animatedead" },
    [5672] = { kind = "spell", id = 19357, icon = "Interface\\Icons\\spell_holy_elunesgrace" },
    [5673] = { kind = "spell", id = 19357, icon = "Interface\\Icons\\spell_holy_elunesgrace" },
    [5674] = { kind = "spell", id = 19357, icon = "Interface\\Icons\\spell_holy_elunesgrace" },
    [5675] = { kind = "spell", id = 19357, icon = "Interface\\Icons\\spell_holy_elunesgrace" },
    [5676] = { kind = "spell", id = 19345, icon = "Interface\\Icons\\spell_shadow_ritualofsacrifice" },
    [5677] = { kind = "spell", id = 19338, icon = "Interface\\Icons\\spell_holy_restoration" },
    [5679] = { kind = "spell", id = 2946, icon = "Interface\\Icons\\spell_shadow_blackplague" },
    [5680] = { kind = "spell", id = 19331, icon = "Interface\\Icons\\spell_nature_lightningshield" },
    [6001] = { kind = "spell", id = 19179, icon = "Interface\\Icons\\ability_racial_bearform" },
    [6002] = { kind = "spell", id = 19179, icon = "Interface\\Icons\\ability_racial_bearform" },
    [6081] = { kind = "spell", id = 23357, icon = "Interface\\Icons\\ability_hunter_beastcall02" },
    [6082] = { kind = "spell", id = 23356, icon = "Interface\\Icons\\ability_hunter_beasttaming" },
    [6085] = { kind = "spell", id = 23356, icon = "Interface\\Icons\\ability_hunter_beasttaming" },
    [6086] = { kind = "spell", id = 23357, icon = "Interface\\Icons\\ability_hunter_beastcall02" },
    [6088] = { kind = "spell", id = 23356, icon = "Interface\\Icons\\ability_hunter_beasttaming" },
    [6089] = { kind = "spell", id = 23357, icon = "Interface\\Icons\\ability_hunter_beastcall02" },
    [6102] = { kind = "spell", id = 23356, icon = "Interface\\Icons\\ability_hunter_beasttaming" },
    [6103] = { kind = "spell", id = 23357, icon = "Interface\\Icons\\ability_hunter_beastcall02" },
    [6124] = { kind = "item", id = 15866, icon = "Interface\\Icons\\inv_misc_bag_10" },
    [6125] = { kind = "spell", id = 8946, icon = "Interface\\Icons\\spell_nature_nullifypoison" },
    [6129] = { kind = "item", id = 15866, icon = "Interface\\Icons\\inv_misc_bag_10" },
    [6130] = { kind = "spell", id = 8946, icon = "Interface\\Icons\\spell_nature_nullifypoison" },
    [7583] = { kind = "spell", id = 18540, icon = "Interface\\Icons\\spell_shadow_antimagicshell" },
    [7603] = { kind = "spell", id = 1122, icon = "Interface\\Icons\\spell_shadow_summoninfernal" },
    [7622] = { kind = "item", id = 18659, icon = "Interface\\Icons\\inv_staff_15" },
    [7631] = { kind = "spell", id = 23161, icon = "Interface\\Icons\\ability_mount_dreadsteed" },
    [78093] = { kind = "item", id = 277205, icon = "Interface\\Icons\\inv_misc_cape_18" },
    [7645] = { kind = "item", id = 18775, icon = "Interface\\Icons\\inv_misc_food_wheat_01" },
    [7647] = { kind = "spell", id = 23215, icon = "Interface\\Icons\\spell_nature_swiftness" },
    [7666] = { kind = "item", id = 18746, icon = "Interface\\Icons\\inv_misc_enggizmos_08" },
    [8041] = { kind = "item", id = 19574, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8042] = { kind = "item", id = 19575, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8043] = { kind = "item", id = 19576, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8044] = { kind = "item", id = 19577, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8045] = { kind = "item", id = 19579, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8046] = { kind = "item", id = 19585, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8047] = { kind = "item", id = 19586, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8048] = { kind = "item", id = 19588, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8049] = { kind = "item", id = 19591, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8050] = { kind = "item", id = 19592, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8051] = { kind = "item", id = 19593, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8052] = { kind = "item", id = 19594, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8053] = { kind = "item", id = 19827, icon = "Interface\\Icons\\inv_bracer_14" },
    [8054] = { kind = "item", id = 19826, icon = "Interface\\Icons\\inv_belt_32" },
    [8055] = { kind = "item", id = 19825, icon = "Interface\\Icons\\inv_chest_plate07" },
    [8056] = { kind = "item", id = 19830, icon = "Interface\\Icons\\inv_bracer_15" },
    [8057] = { kind = "item", id = 19840, icon = "Interface\\Icons\\inv_bracer_08" },
    [8058] = { kind = "item", id = 19824, icon = "Interface\\Icons\\inv_bracer_14" },
    [8059] = { kind = "item", id = 19848, icon = "Interface\\Icons\\inv_bracer_07" },
    [8060] = { kind = "item", id = 19846, icon = "Interface\\Icons\\inv_bracer_07" },
    [8061] = { kind = "item", id = 19843, icon = "Interface\\Icons\\inv_bracer_07" },
    [8062] = { kind = "item", id = 19833, icon = "Interface\\Icons\\inv_bracer_18" },
    [8063] = { kind = "item", id = 19836, icon = "Interface\\Icons\\inv_bracer_14" },
    [8064] = { kind = "item", id = 19839, icon = "Interface\\Icons\\inv_belt_01" },
    [8065] = { kind = "item", id = 19838, icon = "Interface\\Icons\\inv_chest_leather_06" },
    [8066] = { kind = "item", id = 19832, icon = "Interface\\Icons\\inv_belt_19" },
    [8067] = { kind = "item", id = 19831, icon = "Interface\\Icons\\inv_shoulder_22" },
    [8068] = { kind = "item", id = 19845, icon = "Interface\\Icons\\inv_shoulder_17" },
    [8069] = { kind = "item", id = 20034, icon = "Interface\\Icons\\inv_chest_cloth_12" },
    [8070] = { kind = "item", id = 19842, icon = "Interface\\Icons\\inv_belt_08" },
    [8071] = { kind = "item", id = 19841, icon = "Interface\\Icons\\inv_shoulder_01" },
    [8072] = { kind = "item", id = 19835, icon = "Interface\\Icons\\inv_shoulder_29" },
    [8073] = { kind = "item", id = 19834, icon = "Interface\\Icons\\inv_chest_leather_10" },
    [8074] = { kind = "item", id = 19829, icon = "Interface\\Icons\\inv_belt_19" },
    [8075] = { kind = "item", id = 19828, icon = "Interface\\Icons\\inv_chest_fur" },
    [8076] = { kind = "item", id = 19849, icon = "Interface\\Icons\\inv_shoulder_17" },
    [8077] = { kind = "item", id = 20033, icon = "Interface\\Icons\\inv_chest_cloth_12" },
    [8078] = { kind = "item", id = 19823, icon = "Interface\\Icons\\inv_belt_32" },
    [8079] = { kind = "item", id = 19822, icon = "Interface\\Icons\\inv_chest_plate07" },
    [8101] = { kind = "item", id = 19598, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8102] = { kind = "item", id = 19599, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8103] = { kind = "item", id = 19600, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8104] = { kind = "item", id = 19601, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8106] = { kind = "item", id = 19602, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8107] = { kind = "item", id = 19603, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8108] = { kind = "item", id = 19604, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8109] = { kind = "item", id = 19605, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8110] = { kind = "item", id = 19610, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8111] = { kind = "item", id = 19611, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8112] = { kind = "item", id = 19612, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8113] = { kind = "item", id = 19613, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8116] = { kind = "item", id = 19606, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8117] = { kind = "item", id = 19607, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8118] = { kind = "item", id = 19608, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8119] = { kind = "item", id = 19609, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8141] = { kind = "item", id = 19614, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8142] = { kind = "item", id = 19615, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8143] = { kind = "item", id = 19616, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8144] = { kind = "item", id = 19617, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8145] = { kind = "item", id = 19618, icon = "Interface\\Icons\\inv_jewelry_necklace_23" },
    [8146] = { kind = "item", id = 19619, icon = "Interface\\Icons\\inv_jewelry_necklace_24" },
    [8147] = { kind = "item", id = 19620, icon = "Interface\\Icons\\inv_jewelry_necklace_25" },
    [8148] = { kind = "item", id = 19621, icon = "Interface\\Icons\\inv_jewelry_necklace_26" },
    [8250] = { kind = "spell", id = 12510, icon = "Interface\\Icons\\spell_nature_earthbind" },
    [8258] = { kind = "item", id = 20134, icon = "Interface\\Icons\\inv_helmet_57" },
    [8556] = { kind = "item", id = 21393, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8557] = { kind = "item", id = 21394, icon = "Interface\\Icons\\inv_misc_cape_20" },
    [8558] = { kind = "item", id = 21392, icon = "Interface\\Icons\\inv_axe_15" },
    [8689] = { kind = "item", id = 21412, icon = "Interface\\Icons\\inv_misc_cape_16" },
    [8690] = { kind = "item", id = 21400, icon = "Interface\\Icons\\inv_misc_cape_16" },
    [8691] = { kind = "item", id = 21415, icon = "Interface\\Icons\\inv_misc_cape_19" },
    [8692] = { kind = "item", id = 21409, icon = "Interface\\Icons\\inv_misc_cape_15" },
    [8693] = { kind = "item", id = 21406, icon = "Interface\\Icons\\inv_misc_cape_19" },
    [8694] = { kind = "item", id = 21418, icon = "Interface\\Icons\\inv_misc_cape_20" },
    [8695] = { kind = "item", id = 21397, icon = "Interface\\Icons\\inv_misc_cape_14" },
    [8696] = { kind = "item", id = 21403, icon = "Interface\\Icons\\inv_misc_cape_15" },
    [8697] = { kind = "item", id = 21411, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8698] = { kind = "item", id = 21399, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8699] = { kind = "item", id = 21414, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8700] = { kind = "item", id = 21408, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8701] = { kind = "item", id = 21405, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8702] = { kind = "item", id = 21417, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8703] = { kind = "item", id = 21396, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8704] = { kind = "item", id = 21402, icon = "Interface\\Icons\\inv_jewelry_ring_ahnqiraj_03" },
    [8705] = { kind = "item", id = 21410, icon = "Interface\\Icons\\inv_mace22" },
    [8706] = { kind = "item", id = 21398, icon = "Interface\\Icons\\inv_mace22" },
    [8707] = { kind = "item", id = 21413, icon = "Interface\\Icons\\inv_sword_57" },
    [8708] = { kind = "item", id = 21407, icon = "Interface\\Icons\\inv_mace22" },
    [8709] = { kind = "item", id = 21404, icon = "Interface\\Icons\\inv_weapon_shortblade_27" },
    [8710] = { kind = "item", id = 21416, icon = "Interface\\Icons\\inv_weapon_shortblade_27" },
    [8711] = { kind = "item", id = 21395, icon = "Interface\\Icons\\inv_sword_57" },
    [8712] = { kind = "item", id = 21401, icon = "Interface\\Icons\\inv_axe_15" },
    [8905] = { kind = "item", id = 22108, icon = "Interface\\Icons\\inv_bracer_09" },
    [8906] = { kind = "item", id = 22011, icon = "Interface\\Icons\\inv_bracer_17" },
    [8907] = { kind = "item", id = 22063, icon = "Interface\\Icons\\inv_jewelry_ring_23" },
    [8908] = { kind = "item", id = 22088, icon = "Interface\\Icons\\inv_bracer_14" },
    [8909] = { kind = "item", id = 22079, icon = "Interface\\Icons\\inv_belt_31" },
    [8910] = { kind = "item", id = 22004, icon = "Interface\\Icons\\inv_bracer_07" },
    [8911] = { kind = "item", id = 22071, icon = "Interface\\Icons\\inv_bracer_13" },
    [8912] = { kind = "item", id = 21996, icon = "Interface\\Icons\\inv_bracer_18" },
    [8913] = { kind = "item", id = 22108, icon = "Interface\\Icons\\inv_bracer_09" },
    [8914] = { kind = "item", id = 22011, icon = "Interface\\Icons\\inv_bracer_17" },
    [8915] = { kind = "item", id = 22063, icon = "Interface\\Icons\\inv_jewelry_ring_23" },
    [8916] = { kind = "item", id = 22079, icon = "Interface\\Icons\\inv_belt_31" },
    [8917] = { kind = "item", id = 22004, icon = "Interface\\Icons\\inv_bracer_07" },
    [8918] = { kind = "item", id = 22095, icon = "Interface\\Icons\\inv_bracer_02" },
    [8919] = { kind = "item", id = 22071, icon = "Interface\\Icons\\inv_bracer_13" },
    [8920] = { kind = "item", id = 21996, icon = "Interface\\Icons\\inv_bracer_18" },
    [9034] = { kind = "item", id = 22416, icon = "Interface\\Icons\\inv_chest_plate02" },
    [9036] = { kind = "item", id = 22417, icon = "Interface\\Icons\\inv_pants_plate_05" },
    [9037] = { kind = "item", id = 22418, icon = "Interface\\Icons\\inv_helmet_58" },
    [9038] = { kind = "item", id = 22419, icon = "Interface\\Icons\\inv_shoulder_29" },
    [9039] = { kind = "item", id = 22420, icon = "Interface\\Icons\\inv_boots_plate_06" },
    [9040] = { kind = "item", id = 22421, icon = "Interface\\Icons\\inv_gauntlets_28" },
    [9041] = { kind = "item", id = 22422, icon = "Interface\\Icons\\inv_belt_27" },
    [9042] = { kind = "item", id = 22423, icon = "Interface\\Icons\\inv_bracer_15" },
    [9043] = { kind = "item", id = 22425, icon = "Interface\\Icons\\inv_chest_chain_15" },
    [9044] = { kind = "item", id = 22427, icon = "Interface\\Icons\\inv_pants_mail_15" },
    [9045] = { kind = "item", id = 22428, icon = "Interface\\Icons\\inv_helmet_15" },
    [9046] = { kind = "item", id = 22429, icon = "Interface\\Icons\\inv_shoulder_14" },
    [9047] = { kind = "item", id = 22430, icon = "Interface\\Icons\\inv_boots_chain_05" },
    [9048] = { kind = "item", id = 22426, icon = "Interface\\Icons\\inv_gauntlets_25" },
    [9049] = { kind = "item", id = 22431, icon = "Interface\\Icons\\inv_belt_22" },
    [9050] = { kind = "item", id = 22424, icon = "Interface\\Icons\\inv_bracer_02" },
    [9052] = { kind = "item", id = 13446, icon = "Interface\\Icons\\inv_potion_54" },
    [9054] = { kind = "item", id = 22436, icon = "Interface\\Icons\\inv_chest_chain_15" },
    [9055] = { kind = "item", id = 22437, icon = "Interface\\Icons\\inv_pants_mail_15" },
    [9056] = { kind = "item", id = 22438, icon = "Interface\\Icons\\inv_helmet_15" },
    [9057] = { kind = "item", id = 22439, icon = "Interface\\Icons\\inv_shoulder_14" },
    [9058] = { kind = "item", id = 22440, icon = "Interface\\Icons\\inv_boots_chain_05" },
    [9059] = { kind = "item", id = 22441, icon = "Interface\\Icons\\inv_gauntlets_25" },
    [9060] = { kind = "item", id = 22442, icon = "Interface\\Icons\\inv_belt_22" },
    [9061] = { kind = "item", id = 22443, icon = "Interface\\Icons\\inv_bracer_02" },
    [9068] = { kind = "item", id = 22464, icon = "Interface\\Icons\\inv_chest_chain_15" },
    [9069] = { kind = "item", id = 22465, icon = "Interface\\Icons\\inv_pants_mail_15" },
    [9070] = { kind = "item", id = 22466, icon = "Interface\\Icons\\inv_helmet_15" },
    [9071] = { kind = "item", id = 22467, icon = "Interface\\Icons\\inv_shoulder_14" },
    [9072] = { kind = "item", id = 22468, icon = "Interface\\Icons\\inv_boots_chain_05" },
    [9073] = { kind = "item", id = 22469, icon = "Interface\\Icons\\inv_gauntlets_25" },
    [9074] = { kind = "item", id = 22470, icon = "Interface\\Icons\\inv_belt_22" },
    [9075] = { kind = "item", id = 22471, icon = "Interface\\Icons\\inv_bracer_02" },
    [9077] = { kind = "item", id = 22476, icon = "Interface\\Icons\\inv_chest_plate02" },
    [9078] = { kind = "item", id = 22477, icon = "Interface\\Icons\\inv_pants_plate_05" },
    [9079] = { kind = "item", id = 22478, icon = "Interface\\Icons\\inv_helmet_58" },
    [9080] = { kind = "item", id = 22479, icon = "Interface\\Icons\\inv_shoulder_29" },
    [9081] = { kind = "item", id = 22480, icon = "Interface\\Icons\\inv_boots_plate_06" },
    [9082] = { kind = "item", id = 22481, icon = "Interface\\Icons\\inv_gauntlets_28" },
    [9083] = { kind = "item", id = 22482, icon = "Interface\\Icons\\inv_belt_27" },
    [9084] = { kind = "item", id = 22483, icon = "Interface\\Icons\\inv_bracer_15" },
    [9086] = { kind = "item", id = 22488, icon = "Interface\\Icons\\inv_chest_chain_15" },
    [9087] = { kind = "item", id = 22489, icon = "Interface\\Icons\\inv_pants_mail_15" },
    [9088] = { kind = "item", id = 22490, icon = "Interface\\Icons\\inv_helmet_15" },
    [9089] = { kind = "item", id = 22491, icon = "Interface\\Icons\\inv_shoulder_14" },
    [9090] = { kind = "item", id = 22492, icon = "Interface\\Icons\\inv_boots_chain_05" },
    [9091] = { kind = "item", id = 22493, icon = "Interface\\Icons\\inv_gauntlets_25" },
    [9092] = { kind = "item", id = 22494, icon = "Interface\\Icons\\inv_belt_22" },
    [9093] = { kind = "item", id = 22495, icon = "Interface\\Icons\\inv_bracer_02" },
    [9095] = { kind = "item", id = 22496, icon = "Interface\\Icons\\inv_chest_cloth_43" },
    [9096] = { kind = "item", id = 22497, icon = "Interface\\Icons\\inv_pants_cloth_05" },
    [9097] = { kind = "item", id = 22498, icon = "Interface\\Icons\\inv_crown_01" },
    [9098] = { kind = "item", id = 22499, icon = "Interface\\Icons\\inv_shoulder_25" },
    [9099] = { kind = "item", id = 22500, icon = "Interface\\Icons\\inv_boots_fabric_01" },
    [9100] = { kind = "item", id = 22501, icon = "Interface\\Icons\\inv_gauntlets_17" },
    [9101] = { kind = "item", id = 22502, icon = "Interface\\Icons\\inv_belt_03" },
    [9102] = { kind = "item", id = 22503, icon = "Interface\\Icons\\inv_bracer_13" },
    [9103] = { kind = "item", id = 22504, icon = "Interface\\Icons\\inv_chest_cloth_43" },
    [9104] = { kind = "item", id = 22505, icon = "Interface\\Icons\\inv_pants_cloth_05" },
    [9105] = { kind = "item", id = 22506, icon = "Interface\\Icons\\inv_crown_01" },
    [9106] = { kind = "item", id = 22507, icon = "Interface\\Icons\\inv_shoulder_25" },
    [9107] = { kind = "item", id = 22508, icon = "Interface\\Icons\\inv_boots_fabric_01" },
    [9108] = { kind = "item", id = 22509, icon = "Interface\\Icons\\inv_gauntlets_17" },
    [9109] = { kind = "item", id = 22510, icon = "Interface\\Icons\\inv_belt_03" },
    [9110] = { kind = "item", id = 22511, icon = "Interface\\Icons\\inv_bracer_13" },
    [9111] = { kind = "item", id = 22512, icon = "Interface\\Icons\\inv_chest_cloth_43" },
    [9112] = { kind = "item", id = 22513, icon = "Interface\\Icons\\inv_pants_cloth_05" },
    [9113] = { kind = "item", id = 22514, icon = "Interface\\Icons\\inv_crown_01" },
    [9114] = { kind = "item", id = 22515, icon = "Interface\\Icons\\inv_shoulder_25" },
    [9115] = { kind = "item", id = 22516, icon = "Interface\\Icons\\inv_boots_fabric_01" },
    [9116] = { kind = "item", id = 22517, icon = "Interface\\Icons\\inv_gauntlets_17" },
    [9117] = { kind = "item", id = 22518, icon = "Interface\\Icons\\inv_belt_08" },
    [9118] = { kind = "item", id = 22519, icon = "Interface\\Icons\\inv_bracer_13" },
    [9257] = { kind = "item", id = 22631, icon = "Interface\\Icons\\inv_staff_medivh" },
    [9269] = { kind = "item", id = 22632, icon = "Interface\\Icons\\inv_staff_medivh" },
    [9270] = { kind = "item", id = 22589, icon = "Interface\\Icons\\inv_staff_medivh" },
    [9271] = { kind = "item", id = 22630, icon = "Interface\\Icons\\inv_staff_medivh" },
    [9364] = { kind = "spell", id = 28272, icon = "Interface\\Icons\\spell_magic_polymorphpig" },
}
local function chainIdsOf(quest)
    if type(quest.ids) == "table" and quest.ids[1] then
        return quest.ids
    end
    return { quest.id }
end

local function indexQuests(guide)
    local set = {}
    local quests = guide.quests or {}
    for q = 1, #quests do
        local ids = chainIdsOf(quests[q])
        for n = 1, #ids do
            set[ids[n]] = true
        end
    end
    return set
end

local function racesOverlap(a, b)
    local left, right = a.races, b.races
    if type(left) ~= "table" or type(right) ~= "table" or #left == 0 or #right == 0 then
        return true
    end
    for i = 1, #left do
        for j = 1, #right do
            if left[i] == right[j] then
                return true
            end
        end
    end
    return false
end

local function sameAudience(a, b)
    if a.class ~= b.class then
        return false
    end
    if a.faction and b.faction and a.faction ~= b.faction then
        return false
    end
    return racesOverlap(a, b)
end

local function addSearch(guide, text)
    if type(text) ~= "string" or text == "" then
        return
    end
    local search = guide.search or ""
    if search == "" then
        guide.search = text
        return
    end
    if not string.find(search, text, 1, true) then
        guide.search = search .. " " .. text
    end
end

local function lowerLevel(guide, other)
    local level = other.level
    if type(level) == "number" and (type(guide.level) ~= "number" or level < guide.level) then
        guide.level = level
    end
end

-- A lead-in that names a race and a follow-up that names another race only
-- stays available to the races that can do both.
local function keepRaces(guide, other)
    local races, extra = guide.races, other.races
    local has = type(races) == "table" and #races > 0
    local hasExtra = type(extra) == "table" and #extra > 0
    if has and hasExtra then
        local keep = {}
        for i = 1, #races do
            for j = 1, #extra do
                if races[i] == extra[j] then
                    keep[#keep + 1] = races[i]
                end
            end
        end
        if #keep > 0 then
            guide.races = keep
        end
    elseif hasExtra then
        guide.races = extra
    end
end

local function keepFaction(guide, other)
    if not guide.faction and other.faction then
        guide.faction = other.faction
    end
end

local function absorb(guide, other)
    addSearch(guide, other.name)
    addSearch(guide, other.search)
    lowerLevel(guide, other)
    keepRaces(guide, other)
    keepFaction(guide, other)
end

local guides = JustLevelGuides.CLASS
local info = {}
for i = 1, #guides do
    info[i] = { guide = guides[i], set = indexQuests(guides[i]) }
end

local nextOf, prevOf = {}, {}
for i = 1, #info do
    nextOf[i] = {}
    prevOf[i] = {}
end
for i = 1, #info do
    local dest = info[i]
    for id in pairs(dest.set) do
        local prev = CHAIN_PREV[id]
        if type(prev) == "number" and prev > 0 and not dest.set[prev] then
            for j = 1, #info do
                if j ~= i and info[j].set[prev] and sameAudience(dest.guide, info[j].guide) then
                    nextOf[j][i] = true
                    prevOf[i][j] = true
                end
            end
        end
    end
end

local seen = {}
local function walk(index, bucket)
    if seen[index] then
        return
    end
    seen[index] = true
    bucket[#bucket + 1] = index
    for other in pairs(nextOf[index]) do
        walk(other, bucket)
    end
    for other in pairs(prevOf[index]) do
        walk(other, bucket)
    end
end

local components = {}
for i = 1, #info do
    if not seen[i] and (next(nextOf[i]) or next(prevOf[i])) then
        local bucket = {}
        walk(i, bucket)
        components[#components + 1] = bucket
    end
end

-- A card whose own quests only need the parent in the log is a side errand.
-- The parent guide can list that same errand. Shared quests do not fold the
-- side card into the parent, and a quest that has to be turned in first still
-- keeps the cards apart.
local function isSide(index, members)
    local sideQuest = false
    local onlySide = true
    for id in pairs(info[index].set) do
        local prev = CHAIN_PREV[id]
        if type(prev) == "number" and prev < 0 then
            sideQuest = true
        else
            local elsewhere = false
            for n = 1, #members do
                local other = members[n]
                if other ~= index and info[other].set[id] then
                    elsewhere = true
                    break
                end
            end
            if not elsewhere then
                onlySide = false
            end
        end
    end
    return sideQuest and onlySide
end

local function orderedQuests(indexes)
    local inSet = {}
    for n = 1, #indexes do
        inSet[indexes[n]] = true
    end
    local indeg, outgoing = {}, {}
    for n = 1, #indexes do
        local index = indexes[n]
        indeg[index] = 0
        outgoing[index] = {}
    end
    for n = 1, #indexes do
        local index = indexes[n]
        for other in pairs(nextOf[index]) do
            if inSet[other] then
                outgoing[index][#outgoing[index] + 1] = other
                indeg[other] = indeg[other] + 1
            end
        end
    end
    local ready = {}
    for n = 1, #indexes do
        local index = indexes[n]
        if indeg[index] == 0 then
            ready[#ready + 1] = index
        end
    end
    table.sort(ready)
    local order = {}
    while #ready > 0 do
        local index = table.remove(ready, 1)
        order[#order + 1] = index
        local outs = outgoing[index]
        table.sort(outs)
        for k = 1, #outs do
            local other = outs[k]
            indeg[other] = indeg[other] - 1
            if indeg[other] == 0 then
                ready[#ready + 1] = other
                table.sort(ready)
            end
        end
    end
    local cycled = #order < #indexes
    local seenOrder = {}
    for n = 1, #order do
        seenOrder[order[n]] = true
    end
    for n = 1, #indexes do
        if not seenOrder[indexes[n]] then
            order[#order + 1] = indexes[n]
        end
    end
    local quests, have = {}, {}
    for n = 1, #order do
        local list = info[order[n]].guide.quests or {}
        for q = 1, #list do
            local quest = list[q]
            if not have[quest.id] then
                have[quest.id] = true
                quests[#quests + 1] = quest
            end
        end
    end
    return quests, order[#order], cycled
end

-- A shard that has to be done while its parent is in the log sits immediately
-- after that parent. The reward quest stays at the end of the shared lead-in.
local function spliceAfter(prefix, extra)
    local have = {}
    for i = 1, #prefix do
        have[prefix[i].id] = true
    end
    local after, tail = {}, {}
    for i = 1, #extra do
        local quest = extra[i]
        if not have[quest.id] then
            have[quest.id] = true
            local prev = CHAIN_PREV[quest.id]
            if type(prev) == "number" and prev < 0 and have[-prev] then
                local parent = -prev
                local list = after[parent]
                if not list then
                    list = {}
                    after[parent] = list
                end
                list[#list + 1] = quest
            else
                tail[#tail + 1] = quest
            end
        end
    end
    local result = {}
    for i = 1, #prefix do
        local quest = prefix[i]
        result[#result + 1] = quest
        local list = after[quest.id]
        if list then
            for n = 1, #list do
                result[#result + 1] = list[n]
            end
        end
    end
    for i = 1, #tail do
        result[#result + 1] = tail[i]
    end
    return result
end

local function exclusiveBranches(members)
    local groups = {}
    for n = 1, #members do
        local index = members[n]
        for id in pairs(info[index].set) do
            local excl = CHAIN_EXCL[id]
            if type(excl) == "number" and excl > 0 then
                local bucket = groups[excl]
                if not bucket then
                    bucket = {}
                    groups[excl] = bucket
                end
                bucket[index] = true
            end
        end
    end
    local branchSet = {}
    for _, guidesIn in pairs(groups) do
        local count = 0
        for _ in pairs(guidesIn) do
            count = count + 1
        end
        if count >= 2 then
            for index in pairs(guidesIn) do
                branchSet[index] = true
            end
        end
    end
    local branches, shared = {}, {}
    for n = 1, #members do
        local index = members[n]
        if branchSet[index] then
            branches[#branches + 1] = index
        else
            shared[#shared + 1] = index
        end
    end
    return branches, shared
end

local removed, alias = {}, {}

local function mergeLinear(members)
    local quests, sink, cycled = orderedQuests(members)
    -- A loop means the template links disagree with each other. Leave those
    -- cards alone instead of forcing both endings into one list.
    if cycled or not sink then
        return
    end
    local survivor = info[sink].guide
    survivor.quests = quests
    for n = 1, #members do
        local index = members[n]
        if index ~= sink then
            absorb(survivor, info[index].guide)
            removed[index] = true
            alias[info[index].guide.id] = survivor.id
        end
    end
end

for c = 1, #components do
    local bucket = components[c]
    local members = {}
    for n = 1, #bucket do
        if not isSide(bucket[n], bucket) then
            members[#members + 1] = bucket[n]
        end
    end
    if #members >= 2 then
        local branches, shared = exclusiveBranches(members)
        if #branches >= 2 and #shared >= 1 then
            local prefix, _, sharedCycle = orderedQuests(shared)
            if not sharedCycle then
                table.sort(branches)
                local target = info[branches[1]].guide.id
                for n = 1, #branches do
                    local guide = info[branches[n]].guide
                    guide.quests = spliceAfter(prefix, guide.quests)
                    for s = 1, #shared do
                        absorb(guide, info[shared[s]].guide)
                    end
                end
                for s = 1, #shared do
                    local index = shared[s]
                    removed[index] = true
                    alias[info[index].guide.id] = target
                end
            end
        else
            mergeLinear(members)
        end
    end
end

local kept = {}
for i = 1, #guides do
    if not removed[i] then
        kept[#kept + 1] = guides[i]
    end
end
JustLevelGuides.CLASS = kept
JustLevelGuides.CLASS_ALIAS = alias

for i = 1, #JustLevelGuides.CLASS do
    local guide = JustLevelGuides.CLASS[i]
    local spell, item
    local list = guide.quests or {}
    for q = 1, #list do
        local ids = chainIdsOf(list[q])
        for n = 1, #ids do
            local reward = CHAIN_REWARD[ids[n]]
            if reward then
                if reward.kind == "spell" then
                    spell = reward
                else
                    item = reward
                end
            end
        end
    end
    guide.reward = spell or item
end
end

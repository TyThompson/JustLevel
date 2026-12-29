-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "excavation-site",
    name = "Excavation Site: Wetlands",
    aliases = { "excavation", "excavation site", "whelgar" },
    minLevel = 26,
    maxLevel = 31,
    -- 17732 is the Wetlands exterior. QuestieDB files the dungeon quests and
    -- the interior spawns under 16732. The others are rooms inside it.
    areas = { 16732, 17732, 16877, 16878, 16879, 16880 },
    outside = {
        -- Lost in the Thicket Things is finished inside.
        95663, 484, 469, 276, 277, 275, 463,
    },
    -- The Relic Guardian drops a Titan Relic inside that starts each faction's relic quest.
    insideFinds = {
        { quest = 95664, faction = "Horde", itemName = "Titan Relic", npcId = 260326, where = "Relic Guardian" },
        { quest = 95810, faction = "Alliance", itemName = "Titan Relic", npcId = 260326, where = "Relic Guardian" },
    },
    -- Earthen Echo follows Elder Knowledge. Prehistoric Prism follows Lost Relic Carry.
    followups = {
        {
            quest = 98823,
            after = 95664,
            faction = "Horde",
            npcId = 259118,
            map = 1412,
            x = 0.334,
            y = 0.2258,
            where = "Muln Earthfury",
        },
        {
            quest = 98824,
            after = 95810,
            faction = "Alliance",
            npcId = 5387,
            map = 1455,
            x = 0.6993,
            y = 0.1855,
            where = "High Explorer Magellas",
        },
    },
    entrances = {
        { map = 1437, x = 0.4779, y = 0.5616, where = "the hill above Whelgar's Excavation" },
    },
})

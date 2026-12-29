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
    entrances = {
        { map = 1437, x = 0.4779, y = 0.5616, where = "the hill above Whelgar's Excavation" },
    },
})

-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "brd",
    name = "Blackrock Depths",
    aliases = { "blackrock depths", "depths" },
    minLevel = 52,
    maxLevel = 60,
    areas = { 1584, 1585 },
    entrances = {
        { map = 1427, x = 0.348, y = 0.853, where = "Blackrock Mountain, Searing Gorge" },
        { map = 1428, x = 0.294, y = 0.383, where = "Blackrock Mountain, Burning Steppes" },
    },
})

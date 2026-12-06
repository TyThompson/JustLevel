-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfk",
    name = "Razorfen Kraul",
    aliases = { "razorfen kraul", "kraul" },
    minLevel = 29,
    maxLevel = 38,
    areas = { 491, 1717 },
    entrances = {
        { map = 1413, x = 0.429, y = 0.902, where = "the Southern Barrens" },
    },
})

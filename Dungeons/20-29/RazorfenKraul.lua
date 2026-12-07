-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfk",
    name = "Razorfen Kraul",
    aliases = { "razorfen kraul", "kraul" },
    minLevel = 29,
    maxLevel = 38,
    areas = { 491, 1717 },
    outside = {
        1100,
    },
    entrances = {
        { map = 1413, x = 0.429, y = 0.902, where = "the Southern Barrens" },
    },
})

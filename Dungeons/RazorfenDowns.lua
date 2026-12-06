-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfd",
    name = "Razorfen Downs",
    aliases = { "razorfen downs", "downs" },
    minLevel = 37,
    maxLevel = 46,
    areas = { 722 },
    entrances = {
        { map = 1413, x = 0.49, y = 0.939, where = "the Southern Barrens" },
    },
})

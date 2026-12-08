-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfd",
    name = "Razorfen Downs",
    aliases = { "razorfen downs", "downs" },
    minLevel = 37,
    maxLevel = 46,
    areas = { 722 },
    outside = {
        -- The scroll from Razorfen Kraul, turned in before this door. Scourge of the Downs starts inside.
        6522,
    },
    entrances = {
        { map = 1413, x = 0.49, y = 0.939, where = "the Southern Barrens" },
    },
})

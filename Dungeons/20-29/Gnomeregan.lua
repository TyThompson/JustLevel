-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "gnomeregan",
    name = "Gnomeregan",
    aliases = { "gnomeregan", "gnomer" },
    minLevel = 29,
    maxLevel = 38,
    areas = { 721, 133, 10030, 10031, 10032 },
    outside = {
        2923, 2927, 2925, 2931, 2842, 2947,
    },
    entrances = {
        { map = 1426, x = 0.243, y = 0.398, where = "the train depot" },
    },
})

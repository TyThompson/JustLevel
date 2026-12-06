-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "gnomeregan",
    name = "Gnomeregan",
    aliases = { "gnomeregan", "gnomer" },
    minLevel = 29,
    maxLevel = 38,
    areas = { 721, 133, 10030, 10031, 10032 },
    entrances = {
        { map = 1426, x = 0.243, y = 0.398, where = "the train depot" },
    },
})

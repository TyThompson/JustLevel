-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "stratholme",
    name = "Stratholme",
    aliases = { "stratholme", "strat" },
    minLevel = 58,
    maxLevel = 60,
    areas = { 2017, 10001 },
    entrances = {
        { map = 1423, x = 0.2652, y = 0.1036, where = "the living side" },
        { map = 1423, x = 0.4145, y = 0.1774, where = "the undead side" },
    },
})

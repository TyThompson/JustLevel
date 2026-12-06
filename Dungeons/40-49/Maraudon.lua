-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "maraudon",
    name = "Maraudon",
    aliases = { "maraudon", "mara", "mara purple", "mara orange", "princess" },
    minLevel = 45,
    maxLevel = 57,
    areas = { 2100, 10000 },
    entrances = {
        { map = 1443, x = 0.291, y = 0.625, where = "the Maraudon caverns" },
    },
})

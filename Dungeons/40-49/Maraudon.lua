-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "maraudon",
    name = "Maraudon",
    aliases = { "maraudon", "mara", "mara purple", "mara orange", "princess" },
    minLevel = 45,
    maxLevel = 57,
    areas = { 2100, 10000 },
    outside = {
        93594,
    },
    entrances = {
        { map = 1443, x = 0.291, y = 0.625, where = "the Maraudon caverns" },
    },
})

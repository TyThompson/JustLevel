-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "uldaman",
    name = "Uldaman",
    aliases = { "uldaman", "ulda", "uld" },
    minLevel = 41,
    maxLevel = 51,
    areas = { 1337, 1517, 10033 },
    entrances = {
        { map = 1418, x = 0.446, y = 0.121, where = "the front door" },
        { map = 1418, x = 0.652, y = 0.435, where = "the back door" },
    },
})

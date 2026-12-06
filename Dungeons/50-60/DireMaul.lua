-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "dire-maul",
    name = "Dire Maul",
    aliases = { "dire maul", "dire", "dme", "dmw", "dmn" },
    minLevel = 54,
    maxLevel = 60,
    areas = { 2557, 10022, 10023, 10024, 10025, 10026, 10027 },
    entrances = {
        { map = 1444, x = 0.592, y = 0.451, where = "the Warpwood" },
    },
})

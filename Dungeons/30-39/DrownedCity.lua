-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "drowned-city",
    name = "The Drowned City",
    aliases = { "drowned city", "drowned" },
    minLevel = 35,
    maxLevel = 40,
    areas = { 16550 },
    entrances = {
        { map = 1434, x = 0.2124, y = 0.2781, where = "the Vile Reef" },
    },
})

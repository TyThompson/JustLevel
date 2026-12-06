-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "bfd",
    name = "Blackfathom Deeps",
    aliases = { "blackfathom", "blackfathom deeps" },
    minLevel = 24,
    maxLevel = 32,
    areas = { 719, 10020, 10021 },
    entrances = {
        { map = 1440, x = 0.145, y = 0.142, where = "the Zoram Strand" },
    },
})

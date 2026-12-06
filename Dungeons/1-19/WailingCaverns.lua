-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "wc",
    name = "Wailing Caverns",
    aliases = { "wailing", "wailing caverns" },
    minLevel = 15,
    maxLevel = 24,
    areas = { 718 },
    entrances = {
        { map = 1413, x = 0.46, y = 0.365, where = "the Lushwater Oasis" },
    },
})

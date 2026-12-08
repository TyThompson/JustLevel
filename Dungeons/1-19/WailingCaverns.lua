-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "wc",
    name = "Wailing Caverns",
    aliases = { "wailing", "wailing caverns" },
    minLevel = 17,
    maxLevel = 24,
    areas = { 718 },
    outside = {
        865, 870, 877, 880, 1489, 1490, 886,
    },
    entrances = {
        { map = 1413, x = 0.46, y = 0.365, where = "the Lushwater Oasis" },
    },
})

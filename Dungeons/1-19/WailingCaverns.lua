-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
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
    -- In Nightmares follows The Glowing Shard. Falla Sagewind hands it out
    -- above the caverns, and each faction delivers the shard to its capital.
    followups = {
        {
            quest = 3370,
            after = 6981,
            faction = "Alliance",
            npcId = 4217,
            map = 1457,
            x = 0.354,
            y = 0.084,
            where = "Mathrengyl Bearwalker",
        },
        {
            quest = 3369,
            after = 6981,
            faction = "Horde",
            npcId = 5769,
            map = 1456,
            x = 0.786,
            y = 0.286,
            where = "Arch Druid Hamuul Runetotem",
        },
    },
    entrances = {
        { map = 1413, x = 0.46, y = 0.365, where = "the Lushwater Oasis" },
    },
})

-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "uldaman",
    name = "Uldaman",
    aliases = { "uldaman", "ulda", "uld" },
    minLevel = 41,
    maxLevel = 51,
    areas = { 1337, 1517, 10033 },
    outside = {
        720, 738, 739, 2500, 2258, 723, 724, 725,
        726, 762, 2198, 2199, 2318, 2338,
        -- Mage: the chain is quest level 40, below this band, and the power
        -- source is inside. The later outdoor steps stay off.
        1953, 1954, 1955, 1956,
    },
    entrances = {
        { map = 1418, x = 0.446, y = 0.121, where = "the front door" },
        { map = 1418, x = 0.652, y = 0.435, where = "the back door" },
    },
})

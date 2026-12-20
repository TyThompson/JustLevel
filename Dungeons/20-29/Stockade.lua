-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "stockade",
    name = "The Stockade",
    aliases = { "stockade", "stocks", "stockades" },
    faction = "Alliance",
    minLevel = 24,
    maxLevel = 32,
    areas = { 717 },
    outside = {
        303, 373, 389,
    },
    entrances = {
        { map = 1453, x = 0.5241, y = 0.7001, where = "the Stormwind canals" },
    },
})

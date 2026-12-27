-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "gnomeregan",
    name = "Gnomeregan",
    aliases = { "gnomeregan", "gnomer" },
    minLevel = 29,
    maxLevel = 38,
    areas = { 721, 133, 10030, 10031, 10032 },
    outside = {
        -- Gnogaine unlocks The Only Cure is More Green Glow. That follow-up
        -- stays a dungeon pickup, so one Gnomeregan run can finish it.
        2923, 2927, 2926, 2925, 2931, 2842, 2947, 2949,
    },
    entrances = {
        { map = 1426, x = 0.243, y = 0.398, where = "the train depot" },
    },
})

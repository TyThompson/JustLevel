-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfk",
    name = "Razorfen Kraul",
    aliases = { "razorfen kraul", "kraul" },
    minLevel = 29,
    maxLevel = 38,
    areas = { 491, 1717 },
    outside = {
        1100,
        -- Shaman: Call of Air unlocks Elemental Aid, which is finished inside.
        94789, 1531, 1532, 96136,
        96264, 79360,
    },
    entrances = {
        { map = 1413, x = 0.429, y = 0.902, where = "the Southern Barrens" },
    },
})

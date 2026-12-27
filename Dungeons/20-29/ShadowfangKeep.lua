-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sfk",
    name = "Shadowfang Keep",
    aliases = { "shadowfang", "shadowfang keep" },
    minLevel = 22,
    maxLevel = 30,
    areas = { 209, 10014, 10015, 10016, 10017, 10018, 10019 },
    outside = {
        -- Warlock: the large fragment is here. The small fragments are in Blackfathom Deeps.
        1740,
        -- Undead paladin: the enchanted silver ingot is next to Arugal.
        95036,
    },
    entrances = {
        { map = 1421, x = 0.448, y = 0.678, where = "Pyrewood Village" },
    },
})

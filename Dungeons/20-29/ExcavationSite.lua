-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "excavation-site",
    name = "Excavation Site: Wetlands",
    aliases = { "excavation", "excavation site", "whelgar" },
    minLevel = 26,
    maxLevel = 33,
    areas = { 16732 },
    outside = {
        95663, 484, 469, 276, 277, 275, 463, 95647,
    },
    entrances = {
        { map = 1437, x = 0.4779, y = 0.5616, where = "the hill above Whelgar's Excavation" },
    },
})

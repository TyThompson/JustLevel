-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "excavation-site",
    name = "Excavation Site: Wetlands",
    aliases = { "excavation", "excavation site", "whelgar" },
    minLevel = 26,
    maxLevel = 33,
    areas = { 16732 },
    entrances = {
        { map = 1437, x = 0.4779, y = 0.5616, where = "the hill above Whelgar's Excavation" },
    },
})

-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "scholomance",
    name = "Scholomance",
    aliases = { "scholomance", "scholo" },
    minLevel = 58,
    maxLevel = 60,
    areas = { 2057, 10011, 10012, 10013 },
    entrances = {
        { map = 1422, x = 0.697, y = 0.732, where = "Caer Darrow" },
    },
})

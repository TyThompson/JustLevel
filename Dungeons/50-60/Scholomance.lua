-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "scholomance",
    name = "Scholomance",
    aliases = { "scholomance", "scholo" },
    minLevel = 58,
    maxLevel = 60,
    areas = { 2057, 10011, 10012, 10013 },
    outside = {
        5461, 5462, 5463, 5464, 5465, 4726, 4808, 4809,
        4810, 4907, 4734, 4735, 5522, 5531,
    },
    entrances = {
        { map = 1422, x = 0.697, y = 0.732, where = "Caer Darrow" },
    },
})

-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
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
        -- Class chains whose last step is inside. Those dungeon steps stay pickups.
        7646, 97184, 7667, 97168,
        -- Warlock: outdoor steps, then the alchemy-lab parchment. Imp Delivery starts outside.
        7562, 7563, 7564, 7623, 7624, 7625, 7626, 7627, 7628, 7630, 7629,
    },
    entrances = {
        { map = 1422, x = 0.697, y = 0.732, where = "Caer Darrow" },
    },
})

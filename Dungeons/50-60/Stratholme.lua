-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "stratholme",
    name = "Stratholme",
    aliases = { "stratholme", "strat" },
    minLevel = 58,
    maxLevel = 60,
    areas = { 2017, 10001 },
    outside = {
        5542, 5543, 5544, 5742, 5781, 5845, 5846, 6133,
        6042, 6022, 6135, 6136,
        -- Find Egan in Eastern Plaguelands. Freeing the souls is finished inside.
        5281,
        -- Paladin: Orthas in Eastern Plaguelands, then the Maleki runestone inside.
        -- The corpse hand-in and the later outdoor steps stay off.
        84318, 84319, 84330,
    },
    entrances = {
        { map = 1423, x = 0.2652, y = 0.1036, where = "the living side" },
        { map = 1423, x = 0.4145, y = 0.1774, where = "the undead side" },
    },
})

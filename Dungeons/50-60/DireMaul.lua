-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "dire-maul",
    name = "Dire Maul",
    aliases = { "dire maul", "dire", "dme", "dmw", "dmn" },
    minLevel = 54,
    maxLevel = 60,
    areas = { 2557, 10022, 10023, 10024, 10025, 10026, 10027 },
    outside = {
        -- A Reliquary of Purity unlocks Shards of the Felvine, which is
        -- finished inside Dire Maul East. The Felvine shard stays a dungeon pickup.
        5527,
        -- Paladin charger: outdoor steps before the Dire Maul blessing.
        -- The blessing itself is finished inside.
        7638, 7670, 7637, 7639, 7640, 7641, 7642, 7648, 7645,
        97174, 97175, 97177, 97176, 97178, 97179, 97180, 97186,
        7643, 97182,
        -- Warlock: outdoor steps before the Dire Maul summon. The summon starts outside.
        7562, 7563, 7564, 7623, 7624, 7625, 7626, 7627, 7628, 7630, 7631,
    },
    entrances = {
        { map = 1444, x = 0.592, y = 0.451, where = "the Warpwood" },
    },
})

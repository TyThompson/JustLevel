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
    },
    entrances = {
        { map = 1444, x = 0.592, y = 0.451, where = "the Warpwood" },
    },
})

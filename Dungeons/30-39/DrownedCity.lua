-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "drowned-city",
    name = "The Drowned City",
    aliases = { "drowned city", "drowned" },
    minLevel = 35,
    maxLevel = 40,
    areas = { 16550 },
    outside = {
        -- Alliance: The Second Rebellion and Bad Medicine, then Kurzen's
        -- Mystery, Troll Witchery, and An Acquaintance in Southshore.
        -- Take Two With Water and Magics of the Drowned City stay dungeon
        -- pickups once that chain is done.
        203, 204, 207, 205, 95786,
        -- Horde: The Vile Reef, The Gurubashi Legends of Old, then
        -- Locating the Lost City and Enemies in the Water. The Drowned
        -- City tablets and The Only Good Brinescale stay dungeon pickups.
        629, 95748, 95770, 95773,
    },
    entrances = {
        { map = 1434, x = 0.2124, y = 0.2781, where = "the Vile Reef" },
    },
})

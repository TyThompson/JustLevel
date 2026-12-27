-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sunken-temple",
    name = "The Temple of Atal'Hakkar",
    aliases = { "sunken temple", "sunken", "atal'hakkar", "atalhakkar", "st" },
    minLevel = 50,
    maxLevel = 60,
    areas = { 1477, 1417 },
    outside = {
        1448, 1449, 1450, 1451, 1452, 1469, 1424, 1429,
        1444, 3380, 3445, 3444, 3520, 3527, 4787, 4141, 4142,
        -- Horde: Larion and Muigin, then Marvon's Workshop, unlock Zapper Fuel.
        -- Zapper Fuel and Haze of Evil stay dungeon pickups.
        4145, 4147,
        -- Class chains whose last step is inside the temple. Those dungeon
        -- steps stay pickups. QuestAcceptable hides a chain the player cannot take.
        8151, 8153, 8231,
        8250, 8251, 8252,
        8254, 8255, 8256,
        8233, 8234, 8235,
        8415, 8414, 8416,
        8419, 8421,
        8417, 8423, 8424,
        9063, 9052, 9051,
        8410, 8412,
    },
    entrances = {
        { map = 1435, x = 0.699, y = 0.535, where = "the Pool of Tears" },
    },
})

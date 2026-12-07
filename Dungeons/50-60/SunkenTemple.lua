-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sunken-temple",
    name = "The Temple of Atal'Hakkar",
    aliases = { "sunken temple", "sunken", "atal'hakkar", "atalhakkar", "st" },
    minLevel = 50,
    maxLevel = 60,
    areas = { 1477, 1417 },
    outside = {
        1448, 1449, 1450, 1451, 1452, 1469, 1424, 1429,
        1444, 3444, 3520, 3527, 4787, 4141, 4142,
    },
    entrances = {
        { map = 1435, x = 0.699, y = 0.535, where = "the Pool of Tears" },
    },
})

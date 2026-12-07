-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "brs",
    name = "Blackrock Spire",
    aliases = { "blackrock spire", "spire", "lbrs", "ubrs", "lower blackrock spire", "upper blackrock spire" },
    minLevel = 55,
    maxLevel = 60,
    areas = { 1583, 10003, 10004, 10005, 10006, 10007 },
    outside = {
        4981, 5002, 3520, 3527, 4787, 3528, 5065, 4726,
        4808, 4809, 4810, 4907, 4734,
    },
    entrances = {
        { map = 1427, x = 0.348, y = 0.853, where = "Blackrock Mountain, Searing Gorge" },
        { map = 1428, x = 0.294, y = 0.383, where = "Blackrock Mountain, Burning Steppes" },
    },
})

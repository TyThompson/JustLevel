-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "brd",
    name = "Blackrock Depths",
    aliases = { "blackrock depths", "depths" },
    minLevel = 52,
    maxLevel = 60,
    areas = { 1584, 1585 },
    outside = {
        3801, 4262, 3906, 3981, 4061, 4062, 4122, 4121,
        3702, 3701, 4341, 4342, 4361, 4001, 4002,
    },
    entrances = {
        { map = 1427, x = 0.348, y = 0.853, where = "Blackrock Mountain, Searing Gorge" },
        { map = 1428, x = 0.294, y = 0.383, where = "Blackrock Mountain, Burning Steppes" },
    },
})

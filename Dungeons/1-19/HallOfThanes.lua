-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "hall-of-thanes",
    name = "The Hall of Thanes",
    aliases = { "hall of thanes", "hall", "thanes" },
    minLevel = 13,
    maxLevel = 20,
    areas = { 16919 },
    entrances = {
        { map = 1455, x = 0.2763, y = 0.4783, where = "Old Ironforge" },
    },
})

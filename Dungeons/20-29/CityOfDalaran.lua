-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "dalaran",
    name = "City of Dalaran",
    aliases = { "dalaran", "city of dalaran" },
    minLevel = 28,
    maxLevel = 33,
    areas = { 16544 },
    entrances = {
        { map = 1416, x = 0.0846, y = 0.5921, where = "the Dalaran sewer gate" },
    },
})

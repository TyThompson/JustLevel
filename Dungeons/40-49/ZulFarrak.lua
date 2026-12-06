-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "zf",
    name = "Zul'Farrak",
    aliases = { "zulfarrak", "zul'farrak", "zul farrak" },
    minLevel = 44,
    maxLevel = 54,
    areas = { 1176, 978 },
    entrances = {
        { map = 1446, x = 0.387, y = 0.201, where = "the gates of Zul'Farrak" },
    },
})

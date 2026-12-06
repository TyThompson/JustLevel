-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "deadmines",
    name = "The Deadmines",
    aliases = { "deadmines", "vc", "vancleef" },
    faction = "Alliance",
    minLevel = 17,
    maxLevel = 26,
    areas = { 1581, 10029 },
    entrances = {
        { map = 1436, x = 0.425, y = 0.717, where = "Moonbrook" },
    },
})

-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "deadmines",
    name = "The Deadmines",
    aliases = { "deadmines", "vc", "vancleef" },
    faction = "Alliance",
    minLevel = 17,
    maxLevel = 26,
    areas = { 1581, 10029 },
    outside = {
        153, 65, 132, 135, 141, 142, 155, 92742,
        92744, 92745, 92747, 92748, 92749, 92750, 92751, 92752,
        2041,
    },
    entrances = {
        { map = 1436, x = 0.425, y = 0.717, where = "Moonbrook" },
    },
})

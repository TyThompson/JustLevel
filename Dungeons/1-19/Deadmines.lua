-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "deadmines",
    name = "The Deadmines",
    aliases = { "deadmines", "vc", "vancleef" },
    minLevel = 17,
    maxLevel = 26,
    areas = { 1581, 10029 },
    outside = {
        153, 65, 132, 135, 141, 142, 155, 92742,
        92744, 92745, 92747, 92748, 92749, 92750, 92751, 92752,
        2041,
        -- Undead paladin: Whitestone Oak Lumber drops from goblins inside.
        95036,
    },
    entrances = {
        { map = 1436, x = 0.425, y = 0.717, where = "Moonbrook" },
    },
})

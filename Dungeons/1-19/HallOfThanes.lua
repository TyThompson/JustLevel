-- The chain that leads in, including the Underground Map, is finished outside. The entrance comes after that.
JustLevelGuides.DefineDungeon({
    id = "hall-of-thanes",
    name = "The Hall of Thanes",
    aliases = { "hall of thanes", "hall", "thanes" },
    faction = "Alliance",
    minLevel = 13,
    maxLevel = 18,
    areas = { 16919 },
    outside = {
        -- Underground Map. A Visitor to Dun Morogh is a Dun Morogh quest, not this chain.
        -- Old Ironforge Incursion is finished inside.
        96391,
    },
    entrances = {
        { map = 1455, x = 0.2763, y = 0.4783, where = "Old Ironforge" },
    },
})

-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "maraudon",
    name = "Maraudon",
    aliases = { "maraudon", "mara", "mara purple", "mara orange", "princess" },
    minLevel = 45,
    maxLevel = 57,
    areas = { 2100, 10000 },
    outside = {
        -- Strange Pylons through Word of the Woods unlocks Rot and Regret,
        -- which is finished inside. Passing the Blame is outdoor after that.
        92914, 96010, 96018, 93016, 93394, 93341, 93594,
    },
    entrances = {
        { map = 1443, x = 0.291, y = 0.625, where = "the Maraudon caverns" },
    },
})

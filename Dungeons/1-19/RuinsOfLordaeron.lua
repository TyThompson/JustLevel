-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "ruins-of-lordaeron",
    name = "Ruins of Lordaeron",
    aliases = { "ruins", "lordaeron" },
    minLevel = 15,
    maxLevel = 20,
    -- 153 is Ruins of Lordaeron. The others are the rooms inside it.
    areas = { 153, 16612, 16614, 16615 },
    entrances = {
        { map = 1458, x = 0.7241, y = 0.1137, where = "the ruins above the Undercity" },
    },
})

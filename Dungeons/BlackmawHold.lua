-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "blackmaw",
    name = "Blackmaw Hold",
    aliases = { "blackmaw", "blackmaw hold" },
    minLevel = 55,
    maxLevel = 60,
    areas = { 16554 },
    entrances = {
        { map = 1447, x = 0.3858, y = 0.3322, where = "the furbolg gates in Azshara" },
    },
})

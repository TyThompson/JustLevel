-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sfk",
    name = "Shadowfang Keep",
    aliases = { "shadowfang", "shadowfang keep" },
    minLevel = 20,
    maxLevel = 30,
    areas = { 209, 10014, 10015, 10016, 10017, 10018, 10019 },
    entrances = {
        { map = 1421, x = 0.448, y = 0.678, where = "Pyrewood Village" },
    },
})

-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfc",
    name = "Ragefire Chasm",
    aliases = { "ragefire", "ragefire chasm" },
    faction = "Horde",
    minLevel = 13,
    maxLevel = 18,
    areas = { 2437 },
    entrances = {
        { map = 1454, x = 0.526, y = 0.49, where = "the Cleft of Shadow" },
    },
})

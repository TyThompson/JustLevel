-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "rfc",
    name = "Ragefire Chasm",
    aliases = { "ragefire", "ragefire chasm" },
    faction = "Horde",
    minLevel = 13,
    maxLevel = 18,
    areas = { 2437 },
    outside = {
        5726, 5727,
    },
    entrances = {
        { map = 1454, x = 0.526, y = 0.49, where = "the Cleft of Shadow" },
    },
})

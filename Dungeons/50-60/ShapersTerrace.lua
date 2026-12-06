-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "shapers-terrace",
    name = "The Shaper's Terrace",
    aliases = { "shaper's terrace", "shapers terrace", "shaper" },
    minLevel = 58,
    maxLevel = 60,
    areas = { 16667 },
    entrances = {
        { map = 1449, x = 0.48, y = 0.0603, where = "the hills above Marshal's Refuge" },
    },
})

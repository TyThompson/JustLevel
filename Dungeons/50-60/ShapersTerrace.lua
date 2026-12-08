-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "shapers-terrace",
    name = "The Shaper's Terrace",
    aliases = { "shaper's terrace", "shapers terrace", "shaper" },
    minLevel = 58,
    maxLevel = 60,
    -- 16985 is The Shaper's Terrace. 16619 is the instance. The rest are rooms inside the terrace.
    areas = { 16985, 16619, 16928, 16930, 16937 },
    entrances = {
        { map = 1449, x = 0.48, y = 0.0603, where = "the hills above Marshal's Refuge" },
    },
})

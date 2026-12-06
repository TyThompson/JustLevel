-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sunken-temple",
    name = "The Temple of Atal'Hakkar",
    aliases = { "sunken temple", "sunken", "atal'hakkar", "atalhakkar", "st" },
    minLevel = 50,
    maxLevel = 60,
    areas = { 1477, 1417 },
    entrances = {
        { map = 1435, x = 0.699, y = 0.535, where = "the Pool of Tears" },
    },
})

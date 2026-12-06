-- Pick up this dungeon's quests, then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "kroldok",
    name = "Krol'dok Stronghold",
    aliases = { "kroldok", "krol'dok", "krol dok", "stronghold" },
    minLevel = 40,
    maxLevel = 45,
    areas = { 16842 },
    entrances = {
        { map = 2548, x = 0.3745, y = 0.373, where = "the Riverglades" },
    },
})

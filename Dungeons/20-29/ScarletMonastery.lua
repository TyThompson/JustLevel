-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sm",
    name = "Scarlet Monastery",
    aliases = { "scarlet", "scarlet monastery", "sm gy", "sm library", "sm armory", "sm cathedral" },
    minLevel = 28,
    maxLevel = 45,
    areas = { 796, 6109, 6386, 10008, 10009, 10010 },
    outside = {
        261, 1052, 1109,
    },
    entrances = {
        { map = 1420, x = 0.826, y = 0.338, where = "the Scarlet Monastery" },
    },
})

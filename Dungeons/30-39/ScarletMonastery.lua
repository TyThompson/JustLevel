-- The chain that leads in is finished outside. Then pick up this dungeon's quests and go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "sm",
    name = "Scarlet Monastery",
    aliases = { "scarlet", "scarlet monastery", "sm gy", "sm library", "sm armory", "sm cathedral" },
    minLevel = 33,
    maxLevel = 41,
    areas = { 796, 6109, 6386, 10008, 10009, 10010 },
    outside = {
        -- Brother Anton, then both Down the Scarlet Path steps. In the Name of the Light is finished inside.
        6141, 261, 1052,
        1109,
    },
    entrances = {
        { map = 1420, x = 0.826, y = 0.338, where = "the Scarlet Monastery" },
    },
})

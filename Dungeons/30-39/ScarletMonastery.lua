-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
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
        -- Horde: Test of Faith through the Undercity hand-in unlocks the Library book.
        -- The book itself is finished inside. The Undercity questions after the book stay off.
        1149, 1150, 1151, 1152, 1154, 6627, 1159,
        -- Alliance paladin: Mannoroc through the Stormwind orders. Finding Aeonas
        -- is finished inside. Healing him starts inside. The Stormwind meeting after stays off.
        96438, 79939, 79940, 79945, 79946,
    },
    entrances = {
        { map = 1420, x = 0.826, y = 0.338, where = "the Scarlet Monastery" },
    },
})

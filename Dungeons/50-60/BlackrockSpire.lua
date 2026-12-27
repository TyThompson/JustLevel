-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "brs",
    name = "Blackrock Spire",
    aliases = { "blackrock spire", "spire", "lbrs", "ubrs", "lower blackrock spire", "upper blackrock spire" },
    minLevel = 55,
    maxLevel = 60,
    areas = { 1583, 10003, 10004, 10005, 10006, 10007 },
    outside = {
        4981, 5002, 3520, 3527, 4787, 3528, 5065, 4726,
        4808, 4809, 4810, 4907, 4734,
        -- Outdoor steps that unlock a Spire objective. The Spire kills stay dungeon pickups.
        -- Alliance: Stormwind, then The Dragon's Eye, before Drakefire Amulet.
        6402, 6403, 6501,
        -- Horde: Eitrigg, Rexxar, and the skull tests before the later Spire kills.
        4941, 6566, 6567, 6568, 6570, 6582, 6583, 6584, 6585, 6601,
        -- Hydraxian outdoor steps before the Emberseer eye.
        6804, 6805,
        -- Eye of the Emberseer is zoned Azshara. The eye drops inside.
        6821,
    },
    entrances = {
        { map = 1427, x = 0.348, y = 0.853, where = "Blackrock Mountain, Searing Gorge" },
        { map = 1428, x = 0.294, y = 0.383, where = "Blackrock Mountain, Burning Steppes" },
    },
})

-- Outdoor steps, including the chain that leads in, are nearest first. Then go to the entrance.
JustLevelGuides.DefineDungeon({
    id = "brd",
    name = "Blackrock Depths",
    aliases = { "blackrock depths", "depths" },
    minLevel = 52,
    maxLevel = 60,
    areas = { 1584, 1585 },
    outside = {
        3801, 4262, 3906, 3981, 4061, 4062, 4122, 4121,
        3702, 3701, 4341, 4342, 4361, 4001, 4002,
        -- Torch of Retribution, then the Burning Steppes hand-in, unlocks Bael'Gar.
        -- Bael'Gar stays a dungeon pickup. The molt skip without the torch stays off.
        3441, 3442, 3443, 3452, 3453, 3454, 3462, 3463, 3481, 4022,
        -- Alliance: the outdoor steps before Marshal Windsor, then the return
        -- that unlocks the note inside. The Depths steps stay dungeon pickups.
        4182, 4183, 4184, 4185, 4186, 4223, 4224, 4242,
        -- Attunement to the Core is zoned Molten Core. The fragment is inside.
        7848,
    },
    entrances = {
        { map = 1427, x = 0.348, y = 0.853, where = "Blackrock Mountain, Searing Gorge" },
        { map = 1428, x = 0.294, y = 0.383, where = "Blackrock Mountain, Burning Steppes" },
    },
})

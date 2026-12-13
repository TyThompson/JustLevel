local CORT_SCROLL = { map = 1434, x = 0.295, y = 0.895, where = "Cortello's Riddle" }
local SOGGY = { map = 1435, x = 0.229, y = 0.482, where = "A Soggy Scroll", target = false }
local MUSTY = { map = 1445, x = 0.311, y = 0.661, where = "Musty Scroll", target = false }
local TREASURE = { map = 1425, x = 0.808, y = 0.468, where = "Cortello's Treasure", target = false }

-- Cortello's Riddle. The scroll that starts it was picked up in southern Stranglethorn.
-- The riddle itself sends the second clue to the cave in southwest Dustwallow.
JustLevelGuides.Knapsack = JustLevelGuides.Chain("knapsack", 626, {
    { got = 624, "knapsack-read", 624, "Cortello's Riddle",
        "Read the scroll in southern Stranglethorn Vale", "object", CORT_SCROLL, 43, 3600 },
    { got = 625, "knapsack-soggy", 624, "Cortello's Riddle",
        "Turn it in under the bridge, at A Soggy Scroll", "turnin", SOGGY, 43, 3600 },
    { got = 626, "knapsack-musty", 625, "Cortello's Riddle",
        "Musty Scroll, in the southwest cave of Dustwallow Marsh", "turnin", MUSTY, 43, 3600 },
    { done = 626, "knapsack-treasure", 626, "Cortello's Riddle",
        "Cortello's Treasure, underwater at the base of the Hinterlands falls. Take the Explorer's Knapsack",
        "turnin", TREASURE, 51, 6100 },
})

JustLevelGuides.DefineExtra({
    id = "knapsack",
    name = "Explorer's Knapsack",
    -- Req 35 (thott/Questie). Quest levels 43→51; STV / Swamp / Dustwallow / Hinterlands.
    blurb = "Level 35–43 · 14-slot bag · Cortello's Riddle",
    icon = "Interface\\Icons\\INV_Misc_Bag_19",
    item = 11324,
    slots = 14,
    level = 35,
    anchor = { 624 },
    doneNote = "Explorer's Knapsack chain is finished.",
    early = JustLevelGuides.LevelNote(35),
    quests = { 624, 625, 626 },
})

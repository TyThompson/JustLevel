local CORT_SCROLL = { map = 1434, x = 0.295, y = 0.895, where = "Cortello's Riddle" }
local SOGGY = { map = 1435, x = 0.229, y = 0.482, where = "A Soggy Scroll", target = false }
local MUSTY = { map = 1445, x = 0.311, y = 0.661, where = "Musty Scroll", target = false }
local TREASURE = { map = 1425, x = 0.808, y = 0.468, where = "Cortello's Treasure", target = false }

-- Cortello's Riddle. The scroll that starts it was picked up in southern Stranglethorn.
-- The riddle itself sends the second clue to the cave in southwest Dustwallow.
function JustLevelGuides.Knapsack(faction, done, logged)
    done = done or {}
    logged = logged or {}
    if done[626] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(624) then
        add(JustLevelGuides.Place("knapsack", "knapsack-read", 624, "Cortello's Riddle",
            "Read the scroll in southern Stranglethorn Vale", "object", CORT_SCROLL, 43, 3600))
    end
    if not got(625) then
        add(JustLevelGuides.Place("knapsack", "knapsack-soggy", 624, "Cortello's Riddle",
            "Turn it in under the bridge, at A Soggy Scroll", "turnin", SOGGY, 43, 3600))
    end
    if not got(626) then
        add(JustLevelGuides.Place("knapsack", "knapsack-musty", 625, "Cortello's Riddle",
            "Musty Scroll, in the southwest cave of Dustwallow Marsh", "turnin", MUSTY, 43, 3600))
    end
    if not done[626] then
        add(JustLevelGuides.Place("knapsack", "knapsack-treasure", 626, "Cortello's Riddle",
            "Cortello's Treasure, underwater at the base of the Hinterlands falls. Take the Explorer's Knapsack",
            "turnin", TREASURE, 51, 6100))
    end
    return steps
end

JustLevelGuides.DefineExtra({
    id = "knapsack",
    name = "Explorer's Knapsack",
    blurb = "14-slot bag. Cortello's Riddle",
    icon = "Interface\\Icons\\INV_Misc_Bag_19",
    item = 11324,
    slots = 14,
    anchor = { 624 },
    doneNote = "Explorer's Knapsack chain is finished.",
    early = JustLevelGuides.LevelNote(35),
    quests = { 624, 625, 626 },
})

local BEACH = { map = 1446, x = 0.592, y = 0.915, where = "Half-Buried Mech" }
local RIG = { map = 1446, x = 0.592, y = 0.996, where = "South Seas rig", target = false }
local NAMI = { map = 1452, x = 0.612, y = 0.370, where = "Nami" }
local RED_BAG_SPOT = { map = 1428, x = 0.530, y = 0.242, where = "Red Bag", target = false }

-- Beach Bot through Red Bag Blues. The bag is the reward. The later puzzle is a different chain.
function JustLevelGuides.RedBag(faction, done, logged)
    done = done or {}
    logged = logged or {}
    if done[84146] then
        return {}
    end
    local steps = {}
    local function add(step)
        steps[#steps + 1] = step
    end
    local function got(questId)
        return done[questId] or logged[questId]
    end
    if not got(84137) then
        add(JustLevelGuides.Place("redbag", "red-beach", 84135, "Beach Bot",
            "Open the Half-Buried Mech and use the Guided Buoyancy Accelerant", "object", BEACH, 60, 180))
    end
    if not got(84138) then
        add(JustLevelGuides.Place("redbag", "red-rig", 84137, "Mechanical Romance",
            "Swim south to the rig and take Frosty Favors", "turnin", RIG, 60, 550))
    end
    if not got(84146) then
        add(JustLevelGuides.Place("redbag", "red-nami", 84138, "Frosty Favors",
            "Speak with Nami in Everlook and take Red Bag Blues", "turnin", NAMI, 60, 550))
    end
    if not done[84146] then
        add(JustLevelGuides.Place("redbag", "red-bag", 84146, "Red Bag Blues",
            "The Red Bag is at the poacher camp. Take it once. A second click starts a harder chain",
            "turnin", RED_BAG_SPOT, 60, 725))
    end
    return steps
end

JustLevelGuides.DefineExtra({
    id = "redbag",
    name = "Red Bag",
    blurb = "16-slot bag. Beach Bot through Red Bag Blues",
    icon = "Interface\\Icons\\INV_Misc_Bag_22",
    item = 226697,
    slots = 16,
    anchor = { 84135 },
    doneNote = "Red Bag chain is finished.",
    early = JustLevelGuides.LevelNote(55),
    quests = { 84135, 84137, 84138, 84146 },
})

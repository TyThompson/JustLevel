local BEACH = { map = 1446, x = 0.592, y = 0.915, where = "Half-Buried Mech" }
local RIG = { map = 1446, x = 0.592, y = 0.996, where = "South Seas rig", target = false }
local NAMI = { map = 1452, x = 0.612, y = 0.370, where = "Nami" }
local RED_BAG_SPOT = { map = 1428, x = 0.530, y = 0.242, where = "Red Bag", target = false }

-- Beach Bot through Red Bag Blues. The bag is the reward. The later puzzle is a different chain.
JustLevelGuides.RedBag = JustLevelGuides.Chain("redbag", 84146, {
    { got = 84137, "red-beach", 84135, "Beach Bot",
        "Open the Half-Buried Mech and use the Guided Buoyancy Accelerant", "object", BEACH, 60, 180 },
    { got = 84138, "red-rig", 84137, "Mechanical Romance",
        "Swim south to the rig and take Frosty Favors", "turnin", RIG, 60, 550 },
    { got = 84146, "red-nami", 84138, "Frosty Favors",
        "Speak with Nami in Everlook and take Red Bag Blues", "turnin", NAMI, 60, 550 },
    { done = 84146, "red-bag", 84146, "Red Bag Blues",
        "The Red Bag is at the poacher camp. Take it once. A second click starts a harder chain",
        "turnin", RED_BAG_SPOT, 60, 725 },
})

JustLevelGuides.DefineExtra({
    id = "redbag",
    name = "Red Bag",
    -- Req 55. Quest level 60; Tanaris beach → Everlook → Burning Steppes.
    blurb = "Level 55–60 · 16-slot bag · Beach Bot through Red Bag Blues",
    icon = "Interface\\Icons\\INV_Misc_Bag_22",
    item = 226697,
    slots = 16,
    level = 55,
    anchor = { 84135 },
    doneNote = "Red Bag chain is finished.",
    early = JustLevelGuides.LevelNote(55),
    quests = { 84135, 84137, 84138, 84146 },
})

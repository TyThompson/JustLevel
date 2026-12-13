-- Crescent Key. Drops from Pusillin in Dire Maul East. Opens Dire Maul West / North doors.

local step = JustLevelKeys.Step
local drop = JustLevelKeys.Drop
local publish = JustLevelKeys.Define

publish({
    id = "crescent-key",
    name = "Crescent Key",
    blurb = "Level 54 · Dire Maul",
    search = "Crescent Key Pusillin Dire Maul East West North",
    aliases = { "crescent", "dire maul key", "dm key", "pusillin" },
    icon = "Interface\\Icons\\INV_Misc_Key_10",
    item = 18249,
    level = 54,
    quests = {
        drop(18249, "Crescent Key", 54, {
            step("kill", 1444, 0.592, 0.451, "Pusillin",
                "Enter Dire Maul East from the Warpwood. Chase Pusillin through the instance and kill him for the Crescent Key.", 14354),
        }),
    },
})

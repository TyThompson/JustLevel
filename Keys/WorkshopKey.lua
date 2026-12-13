-- Workshop Key. Drops from Electrocutioner 6000. Opens the back door into Gnomeregan.

local step = JustLevelKeys.Step
local drop = JustLevelKeys.Drop
local publish = JustLevelKeys.Define

publish({
    id = "workshop-key",
    name = "Workshop Key",
    blurb = "Level 29 · Gnomeregan",
    search = "Workshop Key Electrocutioner Gnomeregan back door",
    aliases = { "workshop", "gnomeregan key", "gnomer key" },
    icon = "Interface\\Icons\\INV_Misc_Key_06",
    item = 6893,
    level = 29,
    quests = {
        drop(6893, "Workshop Key", 29, {
            step("kill", 1426, 0.243, 0.398, "Electrocutioner 6000",
                "Enter Gnomeregan and kill Electrocutioner 6000 for the Workshop Key. It opens the workshop back door in Dun Morogh.", 6235),
        }),
    },
})

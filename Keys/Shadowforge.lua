-- Shadowforge Key. Opens the locked gates inside Blackrock Depths.

local pin = JustLevelKeys.Pin
local quest = JustLevelKeys.Quest
local mountain = JustLevelKeys.Mountain
local publish = JustLevelKeys.Define

local FRANCLORN = pin(1428, 0.290, 0.289, "Franclorn Forgewright", 8888)

publish({
    id = "shadowforge",
    name = "Shadowforge Key",
    blurb = "Level 48 · Blackrock Depths",
    search = "Shadowforge Key Dark Iron Legacy Franclorn Fineous BRD",
    aliases = { "shadowforge", "brd key", "dark iron legacy" },
    icon = "Interface\\Icons\\INV_Misc_Key_08",
    item = 11000,
    level = 48,
    quests = {
        quest(3801, "Dark Iron Legacy", 52, FRANCLORN, FRANCLORN, nil, {
            note = "Die near Blackrock Mountain and speak with Franclorn Forgewright's ghost.",
        }),
        quest(3802, "Dark Iron Legacy", 52, FRANCLORN, FRANCLORN, {
            mountain("kill", "Fineous Darkvire",
                "In Blackrock Depths, kill Fineous Darkvire for Ironfel, then place it on Franclorn's monument in the Shrine of Thaurissan."),
        }),
    },
})

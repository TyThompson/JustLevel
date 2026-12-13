-- Scepter of Celebras. Portal into Earth Song Falls (inner Maraudon).

local pin = JustLevelKeys.Pin
local step = JustLevelKeys.Step
local quest = JustLevelKeys.Quest
local publish = JustLevelKeys.Define

local CAVINDRA = pin(1443, 0.319, 0.638, "Cavindra", 13697)
local CELEBRAS = pin(1443, 0.291, 0.625, "Celebras the Redeemed", 13716)

publish({
    id = "celebras",
    name = "Scepter of Celebras",
    blurb = "Level 41 · Maraudon",
    search = "Scepter of Celebras Maraudon Cavindra Noxxion Vyletongue",
    aliases = { "celebras", "maraudon key", "mara key", "scepter of celebras" },
    icon = "Interface\\Icons\\INV_Staff_16",
    item = 17191,
    level = 41,
    quests = {
        quest(7044, "Legends of Maraudon", 49, CAVINDRA, CELEBRAS, {
            step("kill", 1443, 0.291, 0.625, "Noxxion",
                "In Maraudon's orange wing, kill Noxxion for the Celebrian Rod."),
            step("kill", 1443, 0.291, 0.625, "Lord Vyletongue",
                "In Maraudon's purple wing, kill Lord Vyletongue for the Celebrian Diamond, then speak with Celebras the Redeemed."),
        }),
        quest(7046, "The Scepter of Celebras", 49, CELEBRAS, CELEBRAS, {
            step("talk", 1443, 0.291, 0.625, "Celebras the Redeemed",
                "Assist Celebras while he creates the Scepter of Celebras.", 13716),
        }),
    },
})

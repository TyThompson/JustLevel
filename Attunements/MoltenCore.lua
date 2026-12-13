-- Molten Core. Attunement to the Core. Questie treats 7487 as a duplicate of 7848.

local pin = JustLevelAttune.Pin
local quest = JustLevelAttune.Quest
local mountain = JustLevelAttune.Mountain
local publish = JustLevelAttune.Define

local LOTHOS = pin(1428, 0.264, 0.246, "Lothos Riftwaker", 14387)

publish({
    id = "moltencore",
    name = "Molten Core",
    blurb = "Level 55 · Attunement to the Core",
    search = "Molten Core attunement Lothos attune key Ragnaros",
    aliases = { "mc", "molten", "moltencore", "core" },
    level = 55,
    quests = {
        quest(7848, "Attunement to the Core", 60, LOTHOS, LOTHOS, {
            mountain("object", "Core Fragment",
                "Click the Core Fragment at the Molten Core portal inside Blackrock Depths, then return to Lothos Riftwaker."),
        }, {
            ids = { 7848, 7487 },
        }),
    },
})
